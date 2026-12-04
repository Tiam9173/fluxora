package main

import (
	"context"
	"crypto/ecdh"
	"crypto/rand"
	"encoding/base64"
	"encoding/json"
	"errors"
	"net"
	"net/http"
	"net/http/httptest"
	"runtime"
	"strings"
	"testing"
	"time"

	"github.com/metacubex/mihomo/adapter/outbound"
	"github.com/metacubex/mihomo/component/proxydialer"
)

func TestWarpProbeRequestFailureIsStageSpecificAndSafe(t *testing.T) {
	tests := []struct {
		name string
		ctx  context.Context
		err  error
		want string
	}{
		{name: "deadline", ctx: context.Background(), err: context.DeadlineExceeded, want: "WARP trace timed out"},
		{name: "canceled", ctx: context.Background(), err: context.Canceled, want: "WARP trace canceled"},
		{name: "network", ctx: context.Background(), err: errors.New("sensitive endpoint detail"), want: "WARP trace request failed"},
	}
	for _, tt := range tests {
		t.Run(tt.name, func(t *testing.T) {
			got := warpProbeRequestFailure(tt.ctx, "WARP trace", tt.err).Error()
			if got != tt.want || strings.Contains(got, "sensitive endpoint") {
				t.Fatalf("unsafe or inaccurate error: %q", got)
			}
		})
	}
}

func TestWarpProbeHTTPBoundaries(t *testing.T) {
	client, closeClient, err := warpProbeClient(proxydialer.New(outbound.NewDirect(), false))
	if err != nil {
		t.Fatal(err)
	}
	defer closeClient()
	server := httptest.NewServer(http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		switch r.URL.Path {
		case "/trace":
			w.Write([]byte("warp=on\nip=203.0.113.1\n"))
		case "/redirect":
			http.Redirect(w, r, "/trace", http.StatusFound)
		case "/large":
			w.Write([]byte(strings.Repeat("x", 16*1024+1)))
		case "/stall":
			<-r.Context().Done()
		}
	}))
	defer server.Close()
	ctx, cancel := context.WithTimeout(context.Background(), 2*time.Second)
	defer cancel()
	status, body, _, err := readWarpProbe(ctx, client, server.URL+"/trace")
	if err != nil || status != 200 || !strings.Contains(body, "warp=on") {
		t.Fatalf("trace: %d %v", status, err)
	}
	status, _, loc, err := readWarpProbe(ctx, client, server.URL+"/redirect")
	if err != nil || status != 302 || loc != "/trace" {
		t.Fatalf("redirect must not hide actual response: %d %v", status, err)
	}
	if _, _, _, err := readWarpProbe(ctx, client, server.URL+"/large"); err == nil {
		t.Fatal("accepted oversized response")
	}
	short, stop := context.WithTimeout(context.Background(), 60*time.Millisecond)
	defer stop()
	if _, _, _, err := readWarpProbe(short, client, server.URL+"/stall"); err == nil {
		t.Fatal("stall did not respect deadline")
	}
	tls := httptest.NewTLSServer(http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) { w.Write([]byte("warp=on")) }))
	defer tls.Close()
	if _, _, _, err := readWarpProbe(ctx, client, tls.URL); err == nil {
		t.Fatal("accepted untrusted certificate")
	}
}

func TestWarpProbeRejectsMissingOutboundAndInvalidConfig(t *testing.T) {
	for _, data := range []string{`{`, `{"name":"missing-warp"}`, `{"proxy":{"type":"direct"}}`, `{"proxy":{"type":"wireguard","private-key":"sensitive-invalid"}}`} {
		var result warpProbeResult
		if err := json.Unmarshal([]byte(handleProbeWarp(data)), &result); err != nil {
			t.Fatal(err)
		}
		if result.Error == "" || strings.Contains(result.Error, "sensitive-invalid") {
			t.Fatal("missing safe error")
		}
	}
	if len(warpProbeSlots) != 0 {
		t.Fatal("probe slot leaked")
	}
}

func TestWarpProbeUsesUDPAndClosesBlackholedTunnel(t *testing.T) {
	conn, err := net.ListenPacket("udp4", "127.0.0.1:0")
	if err != nil {
		t.Fatal(err)
	}
	defer conn.Close()
	received := make(chan []byte, 1)
	go func() {
		b := make([]byte, 2048)
		n, _, err := conn.ReadFrom(b)
		if err == nil {
			received <- b[:n]
		}
	}()
	key, err := ecdh.X25519().GenerateKey(rand.Reader)
	if err != nil {
		t.Fatal(err)
	}
	peer, err := ecdh.X25519().GenerateKey(rand.Reader)
	if err != nil {
		t.Fatal(err)
	}
	ctx, cancel := context.WithTimeout(context.Background(), 500*time.Millisecond)
	defer cancel()
	_, err = probeWarp(ctx, warpProbeParams{ProbeOnly: true, Proxy: map[string]any{
		"name": "warp-probe-test", "type": "wireguard", "server": "127.0.0.1",
		"port": conn.LocalAddr().(*net.UDPAddr).Port, "ip": "172.16.0.2/32",
		"private-key": base64.StdEncoding.EncodeToString(key.Bytes()),
		"public-key":  base64.StdEncoding.EncodeToString(peer.PublicKey().Bytes()),
		"reserved":    []int{201, 223, 144}, "mtu": 1280, "udp": true,
		"remote-dns-resolve": true, "dns": []string{"1.1.1.1"},
	}})
	if err == nil {
		t.Fatal("blackholed UDP tunnel reported success")
	}
	select {
	case packet := <-received:
		if len(packet) < 4 || packet[1] != 201 || packet[2] != 223 || packet[3] != 144 {
			t.Fatal("WARP reserved bytes were not sent")
		}
	case <-time.After(time.Second):
		t.Fatal("no WireGuard UDP handshake sent")
	}
}

func TestWarpProbeCompatibilityPreamble(t *testing.T) {
	// Make a first-packet race visible even on high-core-count CI runners.
	previous := runtime.GOMAXPROCS(1)
	defer runtime.GOMAXPROCS(previous)
	listener, err := net.ListenPacket("udp4", "127.0.0.1:0")
	if err != nil {
		t.Fatal(err)
	}
	defer listener.Close()
	key, _ := ecdh.X25519().GenerateKey(rand.Reader)
	peer, _ := ecdh.X25519().GenerateKey(rand.Reader)
	ctx, cancel := context.WithTimeout(context.Background(), 3*time.Second)
	defer cancel()
	done := make(chan struct{})
	go func() {
		defer close(done)
		probeWarp(ctx, warpProbeParams{ProbeOnly: true, Proxy: map[string]any{
			"name": "warp-compat-test", "type": "wireguard", "server": "127.0.0.1",
			"port": listener.LocalAddr().(*net.UDPAddr).Port, "ip": "172.16.0.2/32",
			"private-key": base64.StdEncoding.EncodeToString(key.Bytes()),
			"public-key":  base64.StdEncoding.EncodeToString(peer.PublicKey().Bytes()),
			"reserved":    []int{201, 223, 144}, "warp-compat": true, "mtu": 1280, "udp": true,
			"remote-dns-resolve": true, "dns": []string{"1.1.1.1"},
		}})
	}()
	t.Cleanup(func() {
		cancel()
		<-done
	})
	deadline, _ := ctx.Deadline()
	listener.SetReadDeadline(deadline)
	var source string
	for i := 0; i < 5; i++ {
		b := make([]byte, 2048)
		n, addr, err := listener.ReadFrom(b)
		if err != nil {
			t.Fatal(err)
		}
		if i == 0 {
			source = addr.String()
		}
		if addr.String() != source {
			t.Fatal("preamble did not use the tunnel socket")
		}
		if i < 4 {
			if n < 64 || n > 192 || b[0] <= 4 {
				t.Fatal("missing bounded pre-handshake noise")
			}
		} else if n != 148 || b[0] != 1 || b[1] != 201 || b[2] != 223 || b[3] != 144 {
			t.Fatal("standard WARP handshake or reserved bytes changed")
		}
	}
	cancel()
	<-done
}
