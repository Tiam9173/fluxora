package config_test

import (
	"bufio"
	"context"
	"encoding/json"
	"io"
	"net"
	"net/http"
	"net/http/httptest"
	"net/netip"
	"os"
	"path/filepath"
	"strconv"
	"sync/atomic"
	"testing"
	"time"

	"github.com/metacubex/mihomo/adapter/outboundgroup"
	"github.com/metacubex/mihomo/config"
	C "github.com/metacubex/mihomo/constant"
	"github.com/metacubex/mihomo/tunnel"
)

// Parse and refresh isolated providers only: no executor.ApplyConfig, listener,
// system proxy, tunnel or external connection is involved.
func TestFixedProviderRoute(t *testing.T) {
	oldHome := C.Path.HomeDir()
	C.SetHomeDir(t.TempDir())
	t.Cleanup(func() { C.SetHomeDir(oldHome) })
	name := "HK [1]+`.*"
	path := filepath.Join(C.Path.HomeDir(), "nodes.json")
	write := func(nodes ...map[string]any) {
		t.Helper()
		data, err := json.Marshal(map[string]any{"proxies": nodes})
		if err != nil {
			t.Fatal(err)
		}
		if err := os.WriteFile(path, data, 0600); err != nil {
			t.Fatal(err)
		}
	}
	node := func(name, server string) map[string]any {
		return map[string]any{"name": name, "type": "socks5", "server": server, "port": 1080}
	}
	write(node(name, "127.0.0.1"), node("HK [1]+`.* suffix", "127.0.0.2"))
	raw, _ := json.Marshal(map[string]any{
		"proxies":         []any{map[string]any{"name": "exit", "type": "socks5", "server": "127.0.0.3", "port": 1080, "dialer-proxy": name}},
		"proxy-providers": map[string]any{"remote": map[string]any{"type": "file", "path": path}},
		"proxy-groups":    []any{map[string]any{"name": name, "type": "select", "hidden": true, "use": []string{"remote"}, "filter": `\AHK \[1\]\+\x60\.\*\z`, "empty-fallback": "REJECT"}},
		"rules":           []string{"MATCH,exit"},
	})
	cfg, err := config.Parse(raw)
	if err != nil {
		t.Fatal(err)
	}
	for _, pd := range cfg.Providers {
		if closer, ok := pd.(io.Closer); ok {
			t.Cleanup(func() { _ = closer.Close() })
		}
	}
	pd := cfg.Providers["remote"]
	if err := pd.Update(); err != nil {
		t.Fatal(err)
	}
	group := cfg.Proxies[name].Adapter().(*outboundgroup.Selector)
	if group.Now() != name || len(group.GetProxies(false)) != 1 {
		t.Fatal("fixed route did not select exactly the requested provider node")
	}
	write(node(name, "127.0.0.4"))
	if err := pd.Update(); err != nil {
		t.Fatal(err)
	}
	if group.Unwrap(nil, false).Addr() != "127.0.0.4:1080" {
		t.Fatal("fixed route stopped following provider updates")
	}
	write(node("unrelated", "127.0.0.5"))
	if err := pd.Update(); err != nil {
		t.Fatal(err)
	}
	if group.Now() != "REJECT" {
		t.Fatal("removed node must not select another node or DIRECT")
	}
}

// Route traffic through the Flutter-generated two-hop binding using loopback
// CONNECT servers. This checks named-dialer execution, not just YAML parsing.
func TestGeneratedProviderRouteLoopback(t *testing.T) {
	dir := os.Getenv("FLUXORA_PROVIDER_ROUTE_FIXTURES")
	if dir == "" {
		t.Skip("requires generated provider fixtures")
	}
	var entryHits, exitHits atomic.Int32
	connect := func(hits *atomic.Int32) *httptest.Server {
		server := httptest.NewServer(http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
			host, _, err := net.SplitHostPort(r.Host)
			if r.Method != http.MethodConnect || err != nil || !net.ParseIP(host).IsLoopback() {
				http.Error(w, "only loopback CONNECT allowed", http.StatusForbidden)
				return
			}
			upstream, err := net.DialTimeout("tcp", r.Host, time.Second)
			if err != nil {
				http.Error(w, err.Error(), http.StatusBadGateway)
				return
			}
			defer upstream.Close()
			client, buffered, err := w.(http.Hijacker).Hijack()
			if err != nil {
				return
			}
			defer client.Close()
			_ = client.SetDeadline(time.Now().Add(3 * time.Second))
			_ = upstream.SetDeadline(time.Now().Add(3 * time.Second))
			_, _ = buffered.WriteString("HTTP/1.1 200 Connection Established\r\n\r\n")
			_ = buffered.Flush()
			hits.Add(1)
			go func() { _, _ = io.Copy(upstream, buffered); _ = upstream.Close() }()
			_, _ = io.Copy(client, upstream)
		}))
		t.Cleanup(server.Close)
		return server
	}
	entry, exit := connect(&entryHits), connect(&exitHits)
	target := httptest.NewServer(http.HandlerFunc(func(w http.ResponseWriter, _ *http.Request) { _, _ = w.Write([]byte("selected-chain-ok")) }))
	t.Cleanup(target.Close)
	raw, err := os.ReadFile(filepath.Join(dir, "two-hop.json"))
	if err != nil {
		t.Fatal(err)
	}
	var input map[string]any
	if err := json.Unmarshal(raw, &input); err != nil {
		t.Fatal(err)
	}
	for _, item := range input["proxy-providers"].(map[string]any) {
		for _, leaf := range item.(map[string]any)["payload"].([]any) {
			node := leaf.(map[string]any)
			server := entry
			if node["name"] == "Exit" {
				server = exit
			}
			host, port, _ := net.SplitHostPort(server.Listener.Addr().String())
			node["type"], node["server"] = "http", host
			node["port"], _ = strconv.Atoi(port)
		}
	}
	raw, err = json.Marshal(input)
	if err != nil {
		t.Fatal(err)
	}
	cfg, err := config.Parse(raw)
	if err != nil {
		t.Fatal(err)
	}
	for _, pd := range cfg.Providers {
		if closer, ok := pd.(io.Closer); ok {
			t.Cleanup(func() { _ = closer.Close() })
		}
	}
	oldProxies, oldProviders := tunnel.Proxies(), tunnel.Providers()
	tunnel.UpdateProxies(cfg.Proxies, cfg.Providers)
	t.Cleanup(func() { tunnel.UpdateProxies(oldProxies, oldProviders) })
	host, port, _ := net.SplitHostPort(target.Listener.Addr().String())
	portNumber, _ := strconv.Atoi(port)
	ctx, cancel := context.WithTimeout(context.Background(), 3*time.Second)
	defer cancel()
	conn, err := cfg.Proxies["🔗出口·Exit"].DialContext(ctx, &C.Metadata{DstIP: netip.MustParseAddr(host), DstPort: uint16(portNumber)})
	if err != nil {
		t.Fatal(err)
	}
	defer conn.Close()
	_ = conn.SetDeadline(time.Now().Add(3 * time.Second))
	_, err = io.WriteString(conn, "GET / HTTP/1.1\r\nHost: fixture.test\r\nConnection: close\r\n\r\n")
	if err != nil {
		t.Fatal(err)
	}
	response, err := http.ReadResponse(bufio.NewReader(conn), nil)
	if err != nil {
		t.Fatal(err)
	}
	defer response.Body.Close()
	body, err := io.ReadAll(response.Body)
	if err != nil || string(body) != "selected-chain-ok" || entryHits.Load() != 1 || exitHits.Load() != 1 {
		t.Fatalf("unexpected path: body=%q entry=%d exit=%d err=%v", body, entryHits.Load(), exitHits.Load(), err)
	}
}

func TestGeneratedProviderRoutes(t *testing.T) {
	dir := os.Getenv("FLUXORA_PROVIDER_ROUTE_FIXTURES")
	if dir == "" {
		t.Skip("set FLUXORA_PROVIDER_ROUTE_FIXTURES to Flutter-generated isolated fixtures")
	}
	files, err := filepath.Glob(filepath.Join(dir, "*.json"))
	if err != nil || len(files) == 0 {
		t.Fatalf("no generated fixtures: %v", err)
	}
	for _, path := range files {
		t.Run(filepath.Base(path), func(t *testing.T) {
			raw, err := os.ReadFile(path)
			if err != nil {
				t.Fatal(err)
			}
			cfg, err := config.Parse(raw)
			if err != nil {
				t.Fatal(err)
			}
			for _, pd := range cfg.Providers {
				if closer, ok := pd.(io.Closer); ok {
					t.Cleanup(func() { _ = closer.Close() })
				}
			}
			var input map[string]any
			if err := json.Unmarshal(raw, &input); err != nil {
				t.Fatal(err)
			}
			for _, item := range input["proxy-groups"].([]any) {
				g := item.(map[string]any)
				if g["x-fluxora-fixed-provider-node"] != true {
					continue
				}
				group := cfg.Proxies[g["name"].(string)].Adapter().(*outboundgroup.Selector)
				if ps := group.GetProxies(false); len(ps) != 1 || ps[0].Name() == "REJECT" {
					t.Fatalf("fixed group %s failed to resolve its selected node", g["name"])
				}
			}
			// Follow the actual parsed selector / provider leaf / named dialer
			// objects. A same-named leaf is not the group object itself.
			var walk func(C.Proxy, map[C.Proxy]bool)
			walk = func(p C.Proxy, visiting map[C.Proxy]bool) {
				if visiting[p] {
					t.Fatalf("runtime route cycle at %s", p.Name())
				}
				visiting[p] = true
				defer delete(visiting, p)
				if child := p.Unwrap(nil, false); child != nil {
					walk(child, visiting)
				} else if dialer := p.ProxyInfo().DialerProxy; dialer != "" {
					next := cfg.Proxies[dialer]
					if next == nil {
						t.Fatalf("unresolved dialer %s for %s", dialer, p.Name())
					}
					walk(next, visiting)
				}
			}
			for _, proxy := range cfg.Proxies {
				walk(proxy, map[C.Proxy]bool{})
			}
			for name, pd := range cfg.Providers {
				for _, proxy := range pd.Proxies() {
					walk(proxy, map[C.Proxy]bool{})
					if source, ok := input["proxy-providers"].(map[string]any)[name].(map[string]any); ok {
						if overrides, ok := source["override"].(map[string]any); ok {
							if expected, ok := overrides["dialer-proxy"].(string); ok && proxy.ProxyInfo().DialerProxy != expected {
								t.Fatalf("provider %s changed the requested chain dialer", name)
							}
						}
					}
					if filepath.Base(path) == "proxy-over-warp.json" && name == "remote" {
						expected := "🛡️ Cloudflare WARP"
						if proxy.Name() == "Exit" {
							expected = "DIRECT"
						}
						if proxy.ProxyInfo().DialerProxy != expected {
							t.Fatalf("WARP provider dialer = %q, want %q", proxy.ProxyInfo().DialerProxy, expected)
						}
					}
				}
			}
		})
	}
}
