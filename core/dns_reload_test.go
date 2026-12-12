package main

import (
	"fmt"
	"net"
	"net/http"
	"net/http/httptest"
	"os"
	"path/filepath"
	"strings"
	"sync/atomic"
	"testing"
	"time"

	"github.com/metacubex/mihomo/component/resolver"
	"github.com/metacubex/mihomo/config"
	"github.com/metacubex/mihomo/constant"
	"github.com/metacubex/mihomo/hub/executor"
	"github.com/metacubex/mihomo/tunnel"
	D "github.com/miekg/dns"
)

// Real UDP/TCP DNS on loopback, with isolated config and no TUN/system changes.
func TestDNSEditorRuntimeReloadAndReject(t *testing.T) {
	previous, raw, running, home := currentConfig, currentRawConfig, isRunning, constant.Path.HomeDir()
	constant.SetHomeDir(t.TempDir())
	isRunning = false
	t.Cleanup(func() {
		executor.ReloadDNS(&config.DNS{}, false)
		currentConfig, currentRawConfig, isRunning = previous, raw, running
		constant.SetHomeDir(home)
	})
	upstream := func(ip string) string {
		conn, err := net.ListenPacket("udp4", "127.0.0.1:0")
		if err != nil {
			t.Fatal(err)
		}
		ready := make(chan struct{})
		srv := &D.Server{PacketConn: conn, NotifyStartedFunc: func() { close(ready) }, Handler: D.HandlerFunc(func(w D.ResponseWriter, request *D.Msg) {
			reply := new(D.Msg).SetReply(request)
			reply.Answer = []D.RR{&D.A{Hdr: D.RR_Header{Name: request.Question[0].Name, Rrtype: D.TypeA, Class: D.ClassINET, Ttl: 30}, A: net.ParseIP(ip)}}
			_ = w.WriteMsg(reply)
		})}
		go srv.ActivateAndServe()
		<-ready
		t.Cleanup(func() { srv.Shutdown() })
		return conn.LocalAddr().String()
	}
	a, b := upstream("192.0.2.11"), upstream("192.0.2.22")
	port, reserved := reserveConfigTestPort(t)
	reserved.Close()
	listen := fmt.Sprintf("127.0.0.1:%d", port)
	write := func(addr, ns string) {
		t.Helper()
		content := fmt.Sprintf(`profile: {store-selected: false}
ntp: {enable: false}
rules: ['MATCH,DIRECT']
dns:
  enable: true
  listen: %s
  enhanced-mode: redir-host
  use-hosts: false
  use-system-hosts: false
  nameserver: [%s]
  default-nameserver: [%s]
  cache-max-size: 64
  ipv6-timeout: 120
`, addr, ns, ns)
		if err := os.WriteFile(filepath.Join(constant.Path.HomeDir(), constant.Path.Config()), []byte(content), 0600); err != nil {
			t.Fatal(err)
		}
	}
	query := func(want string) {
		t.Helper()
		for _, transport := range []string{"udp", "tcp"} {
			client := &D.Client{Net: transport, Timeout: time.Second}
			reply, _, err := client.Exchange(new(D.Msg).SetQuestion("edit.example.test.", D.TypeA), listen)
			if err != nil {
				t.Fatal(err)
			}
			if len(reply.Answer) != 1 || reply.Answer[0].(*D.A).A.String() != want {
				t.Fatalf("%s: stale DNS reply %v", transport, reply)
			}
		}
	}
	write(listen, a)
	if err := setupConfig(defaultSetupParams()); err != nil {
		t.Fatal(err)
	}
	query("192.0.2.11")
	isRunning = true // exercise DNS-only path without starting proxy/TUN listeners
	write(listen, b)
	if err := setupConfig(defaultSetupParams()); err != nil {
		t.Fatal(err)
	}
	query("192.0.2.22")
	_, occupied := reserveConfigTestPort(t)
	write(occupied.Addr().String(), a)
	if err := setupConfig(defaultSetupParams()); err == nil {
		t.Fatal("DNS save acknowledged an occupied TCP listener")
	}
	query("192.0.2.22")
	// A full apply must reject the listener before publishing routes/resolvers,
	// even when no proxy service is running.
	isRunning = false
	beforeConfig, beforeRaw := currentConfig, currentRawConfig
	if err := setupConfig(defaultSetupParams()); err == nil {
		t.Fatal("full configuration acknowledged an occupied DNS listener")
	}
	if currentConfig != beforeConfig || currentRawConfig != beforeRaw {
		t.Fatal("rejected full DNS update replaced the active configuration")
	}
	query("192.0.2.22")
}

func TestDNSOnlyReloadKeepsRuleProvider(t *testing.T) {
	for _, androidMetadata := range []bool{false, true} {
		t.Run(fmt.Sprintf("android-source=%t", androidMetadata), func(t *testing.T) {
			testDNSOnlyReloadKeepsRuleProvider(t, androidMetadata)
		})
	}
}

func testDNSOnlyReloadKeepsRuleProvider(t *testing.T, androidMetadata bool) {
	previousConfig, previousRaw, previousRunning := currentConfig, currentRawConfig, isRunning
	previousHome := constant.Path.HomeDir()
	previousTestURL := constant.DefaultTestURL
	home := t.TempDir()
	constant.SetHomeDir(home)
	isRunning = false
	t.Cleanup(func() {
		if currentConfig != nil {
			if provider := currentConfig.RuleProviders["fixture"]; provider != nil {
				_ = provider.(interface{ Close() error }).Close()
			}
		}
		var previousDNS config.DNS
		var ipv6 bool
		if previousConfig != nil && previousConfig.DNS != nil {
			previousDNS, ipv6 = *previousConfig.DNS, previousConfig.General.IPv6
		}
		executor.ReloadDNS(&previousDNS, ipv6)
		currentConfig, currentRawConfig, isRunning = previousConfig, previousRaw, previousRunning
		constant.SetHomeDir(previousHome)
		constant.DefaultTestURL = previousTestURL
	})

	var downloads int32
	server := httptest.NewServer(http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		atomic.AddInt32(&downloads, 1)
		_, _ = fmt.Fprintln(w, "payload: ['example.org']")
	}))
	defer server.Close()
	writeConfig := func(nameserver string, ipv6 bool) {
		t.Helper()
		data := fmt.Sprintf(`
ipv6: %t
etag-support: false
profile: {store-selected: false}
proxies:
  - {name: node-a, type: ss, server: 127.0.0.1, port: 443, cipher: aes-128-gcm, password: fixture}
proxy-groups:
  - {name: SELECT, type: select, proxies: [node-a, DIRECT]}
dns:
  enable: true
  enhanced-mode: redir-host
  nameserver: %s
rule-providers:
  fixture:
    type: http
    behavior: domain
    url: %s
    path: ./fixture.yaml
    proxy: DIRECT
rules: ['RULE-SET,fixture,DIRECT']
`, ipv6, nameserver, server.URL)
		if androidMetadata {
			data += fmt.Sprintf("\nfluxora-android-private-dns:\n  server-name: ''\n  dns: {enable: true, nameserver: %s}\n  rules: ['RULE-SET,fixture,DIRECT']\n", nameserver)
		}
		if err := os.WriteFile(filepath.Join(home, constant.Path.Config()), []byte(data), 0600); err != nil {
			t.Fatal(err)
		}
	}

	writeConfig("[127.0.0.1:15301]", true)
	if err := setupConfig(defaultSetupParams()); err != nil {
		t.Fatal(err)
	}
	provider := currentConfig.RuleProviders["fixture"]
	originalResolver := resolver.DefaultResolver
	if atomic.LoadInt32(&downloads) != 1 {
		t.Fatal("initial setup did not download the fixture")
	}
	fixturePath := filepath.Join(home, "fixture.yaml")
	staleTime := time.Now().Add(-48 * time.Hour)
	if err := os.Chtimes(fixturePath, staleTime, staleTime); err != nil {
		t.Fatal(err)
	}
	params := defaultSetupParams()
	params.SelectedMap["SELECT"] = "DIRECT"
	unchangedLAN := currentConfig.General.AllowLan
	if err := updateConfig(&UpdateParams{AllowLan: &unchangedLAN}); err != nil {
		t.Fatal(err)
	}
	if err := setupConfig(params); err != nil {
		t.Fatal(err)
	}
	if currentConfig.RuleProviders["fixture"] != provider {
		t.Fatal("reapplying an unchanged config rebuilt the rule provider")
	}
	selector, ok := tunnel.Proxies()["SELECT"].Adapter().(interface{ Now() string })
	if !ok || selector.Now() != "DIRECT" {
		t.Fatal("reapplying an unchanged config did not restore selected groups")
	}
	if err := os.Remove(filepath.Join(home, "fixture.yaml")); err != nil {
		t.Fatal(err)
	}
	isRunning = true

	writeConfig("[]", true)
	if err := setupConfig(defaultSetupParams()); err == nil || resolver.DefaultResolver != originalResolver {
		t.Fatalf("invalid DNS changed the live resolver: %v", err)
	}
	writeConfig("[127.0.0.1:15302]", true)
	if err := setupConfig(defaultSetupParams()); err != nil {
		t.Fatal(err)
	}
	if currentConfig.RuleProviders["fixture"] != provider || atomic.LoadInt32(&downloads) != 1 {
		t.Fatal("DNS-only reload rebuilt or downloaded the rule provider")
	}
	if resolver.DefaultResolver == originalResolver || currentConfig.DNS.NameServer[0].Addr != "127.0.0.1:15302" {
		t.Fatal("DNS-only reload did not install the new resolver")
	}
	if androidMetadata {
		configPath := filepath.Join(home, constant.Path.Config())
		data, err := os.ReadFile(configPath)
		if err != nil {
			t.Fatal(err)
		}
		data = []byte(strings.Replace(string(data),
			"dns: {enable: true, nameserver: [127.0.0.1:15302]}",
			"dns: {enable: true, nameserver: [127.0.0.1:15304]}", 1))
		if err := os.WriteFile(configPath, data, 0600); err != nil {
			t.Fatal(err)
		}
		liveResolver := resolver.DefaultResolver
		if err := setupConfig(defaultSetupParams()); err != nil {
			t.Fatal(err)
		}
		if currentConfig.RuleProviders["fixture"] != provider || resolver.DefaultResolver != liveResolver || atomic.LoadInt32(&downloads) != 1 {
			t.Fatal("updating only Android's saved DNS rebuilt active providers or resolver")
		}
	}

	writeConfig("[127.0.0.1:15303]", false)
	if err := setupConfig(defaultSetupParams()); err != nil {
		t.Fatal(err)
	}
	if currentConfig.General.IPv6 || currentConfig.RuleProviders["fixture"] == provider || atomic.LoadInt32(&downloads) != 2 {
		t.Fatal("an IPv6 change must apply the entire configuration")
	}
	// A hot update changes runtime state without rewriting the source YAML.
	// Reapplying that YAML must restore its values, not hit the unchanged fast path.
	isRunning = false
	enabled := true
	if err := updateConfig(&UpdateParams{AllowLan: &enabled}); err != nil {
		t.Fatal(err)
	}
	if err := setupConfig(defaultSetupParams()); err != nil {
		t.Fatal(err)
	}
	if currentConfig.General.AllowLan {
		t.Fatal("setup reused stale state after a hot update")
	}
	if androidMetadata {
		if err := updateConfig(&UpdateParams{AllowLan: &enabled}); err != nil {
			t.Fatal(err)
		}
		if err := updateAndroidPrivateDNS("private.example"); err != nil {
			t.Fatal(err)
		}
		if !currentConfig.DNS.AndroidPrivateDNS || currentConfig.DNS.NameServer[0].Addr != "private.example:853" {
			t.Fatal("Private DNS change after a runtime update was acknowledged but not applied")
		}
		if err := updateAndroidPrivateDNS(""); err != nil {
			t.Fatal(err)
		}
		if err := setupConfig(defaultSetupParams()); err != nil {
			t.Fatal(err)
		}
		if currentConfig.General.AllowLan {
			t.Fatal("Private DNS refresh made stale runtime settings reusable")
		}
	}
}
