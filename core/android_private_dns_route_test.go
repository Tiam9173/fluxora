package main

import (
	"context"
	"crypto/ecdsa"
	"crypto/elliptic"
	"crypto/rand"
	"crypto/tls"
	"crypto/x509"
	"errors"
	"math/big"
	"net"
	"net/netip"
	"testing"
	"time"

	"github.com/metacubex/mihomo/adapter"
	"github.com/metacubex/mihomo/adapter/outbound"
	"github.com/metacubex/mihomo/component/process"
	"github.com/metacubex/mihomo/component/sniffer"
	"github.com/metacubex/mihomo/config"
	C "github.com/metacubex/mihomo/constant"
	"github.com/metacubex/mihomo/hub/executor"
	"github.com/metacubex/mihomo/tunnel"
	D "github.com/miekg/dns"
)

// This adapter terminates only the test server's end of an in-memory pipe.
// The production tunnel must forward the original TLS bytes to it unchanged.
type privateDNSTestProxy struct {
	C.Proxy
	server *tls.Config
}

func (p *privateDNSTestProxy) DialContext(_ context.Context, _ *C.Metadata) (C.Conn, error) {
	client, server := net.Pipe()
	go func() {
		defer server.Close()
		_ = server.SetDeadline(time.Now().Add(3 * time.Second))
		s := tls.Server(server, p.server)
		if s.Handshake() == nil {
			dnsConn := &D.Conn{Conn: s}
			if query, err := dnsConn.ReadMsg(); err == nil {
				reply := new(D.Msg).SetReply(query)
				reply.Answer = []D.RR{&D.A{
					Hdr: D.RR_Header{Name: query.Question[0].Name, Rrtype: D.TypeA, Class: D.ClassINET, Ttl: 60},
					A:   net.ParseIP("192.0.2.80"),
				}}
				_ = dnsConn.WriteMsg(reply)
			}
		}
	}()
	return outbound.NewConn(client, p.Proxy), nil
}

func TestAndroidPrivateDNSValidationThroughTUN(t *testing.T) {
	const host = "private.example"
	key, err := ecdsa.GenerateKey(elliptic.P256(), rand.Reader)
	if err != nil {
		t.Fatal(err)
	}
	certificate := &x509.Certificate{
		SerialNumber: big.NewInt(1), DNSNames: []string{host},
		NotBefore: time.Now().Add(-time.Hour), NotAfter: time.Now().Add(time.Hour),
		KeyUsage: x509.KeyUsageDigitalSignature, ExtKeyUsage: []x509.ExtKeyUsage{x509.ExtKeyUsageServerAuth},
	}
	der, err := x509.CreateCertificate(rand.Reader, certificate, certificate, &key.PublicKey, key)
	if err != nil {
		t.Fatal(err)
	}
	cert, err := x509.ParseCertificate(der)
	if err != nil {
		t.Fatal(err)
	}
	roots := x509.NewCertPool()
	roots.AddCert(cert)
	direct := &privateDNSTestProxy{
		Proxy:  adapter.NewProxy(outbound.NewDirect()),
		server: &tls.Config{Certificates: []tls.Certificate{{Certificate: [][]byte{der}, PrivateKey: key}}},
	}
	oldProxies, oldProviders, oldMode := tunnel.Proxies(), tunnel.Providers(), tunnel.Mode()
	oldRules, oldRuleProviders := tunnel.Rules(), tunnel.RuleProviders()
	var oldSubRules map[string][]C.Rule
	if currentConfig != nil {
		oldSubRules = currentConfig.SubRules
	}
	oldProcessMode, oldStatus := tunnel.FindProcessMode(), tunnel.Status()
	oldSniffing := tunnel.IsSniffing()
	t.Cleanup(func() {
		dnsConfig := &config.DNS{}
		sniffConfig := &sniffer.Config{}
		if currentConfig != nil {
			if currentConfig.DNS != nil {
				dnsConfig = currentConfig.DNS
			}
			if currentConfig.Sniffer != nil {
				sniffConfig = currentConfig.Sniffer
			}
		}
		executor.ReloadDNS(dnsConfig, false)
		dispatcher, err := sniffer.NewDispatcher(sniffConfig)
		if err != nil {
			t.Error(err)
		} else {
			tunnel.UpdateSniffer(dispatcher)
			tunnel.SetSniffing(oldSniffing)
		}
		tunnel.UpdateProxies(oldProxies, oldProviders)
		tunnel.UpdateRules(oldRules, oldSubRules, oldRuleProviders)
		tunnel.SetMode(oldMode)
		tunnel.SetFindProcessMode(oldProcessMode)
		if oldStatus == tunnel.Running {
			tunnel.OnRunning()
		} else if oldStatus == tunnel.Inner {
			tunnel.OnInnerLoading()
		} else {
			tunnel.OnSuspend()
		}
	})
	raw := privateDNSFixture(t)
	raw.AndroidPrivateDNS.Rules = []string{"MATCH,REJECT"}
	raw, err = withAndroidPrivateDNS(raw, host)
	if err != nil {
		t.Fatal(err)
	}
	parsed, err := config.ParseRawConfig(raw)
	if err != nil {
		t.Fatal(err)
	}
	executor.ReloadDNS(parsed.DNS, false)
	dispatcher, err := sniffer.NewDispatcher(parsed.Sniffer)
	if err != nil {
		t.Fatal(err)
	}
	tunnel.UpdateSniffer(dispatcher)
	tunnel.UpdateProxies(map[string]C.Proxy{
		"DIRECT": direct, "REJECT": adapter.NewProxy(outbound.NewReject()),
		"GLOBAL": adapter.NewProxy(outbound.NewReject()),
	}, nil)
	tunnel.UpdateRules(parsed.Rules, parsed.SubRules, parsed.RuleProviders)
	tunnel.SetFindProcessMode(process.FindProcessOff)
	tunnel.OnRunning()
	for _, tc := range []struct {
		name                      string
		mode                      tunnel.TunnelMode
		sni                       string
		provider                  string
		kind                      C.Type
		port                      uint16
		ip                        string
		untrusted                 bool
		wantTLS, wantPrivateRoute bool
	}{
		{"rule", tunnel.Rule, host, host, C.TUN, 853, "192.0.2.53", false, true, true},
		{"global", tunnel.Global, host, host, C.TUN, 853, "192.0.2.53", false, true, true},
		{"direct", tunnel.Direct, host, host, C.TUN, 853, "192.0.2.53", false, true, true},
		{"IPv6", tunnel.Global, host, host, C.TUN, 853, "2001:db8::53", false, true, true},
		{"other-provider", tunnel.Global, "other.example", host, C.TUN, 853, "192.0.2.53", false, false, false},
		{"other-port", tunnel.Global, host, host, C.TUN, 443, "192.0.2.53", false, false, false},
		{"other-inbound", tunnel.Global, host, host, C.SOCKS5, 853, "192.0.2.53", false, false, false},
		{"provider-changed", tunnel.Global, host, "next.example", C.TUN, 853, "192.0.2.53", false, false, false},
		{"automatic-or-off", tunnel.Global, host, "", C.TUN, 853, "192.0.2.53", false, false, false},
		{"strict-restored", tunnel.Global, host, host, C.TUN, 853, "192.0.2.53", false, true, true},
		{"untrusted-certificate", tunnel.Global, host, host, C.TUN, 853, "192.0.2.53", true, false, true},
	} {
		t.Run(tc.name, func(t *testing.T) {
			next, err := withAndroidPrivateDNS(raw, tc.provider)
			if err != nil {
				t.Fatal(err)
			}
			dnsConfig, err := config.ParseDNS(next, nil)
			if err != nil {
				t.Fatal(err)
			}
			executor.ReloadDNS(dnsConfig, false)
			tunnel.SetMode(tc.mode)
			client, incoming := net.Pipe()
			defer client.Close()
			_ = client.SetDeadline(time.Now().Add(3 * time.Second))
			done := make(chan struct{})
			metadata := &C.Metadata{
				Type: tc.kind, NetWork: C.TCP, DstPort: tc.port,
				DstIP: netip.MustParseAddr(tc.ip),
			}
			go func() {
				defer close(done)
				tunnel.Tunnel.HandleTCPConn(incoming, metadata)
			}()
			trusted := roots
			if tc.untrusted {
				trusted = x509.NewCertPool()
			}
			c := tls.Client(client, &tls.Config{ServerName: tc.sni, RootCAs: trusted})
			err = c.Handshake()
			if tc.untrusted {
				var certError x509.UnknownAuthorityError
				if !errors.As(err, &certError) {
					t.Errorf("expected certificate validation error, got %v", err)
				}
			}
			if (err == nil) != tc.wantTLS {
				t.Errorf("strict Private DNS TLS validation failed: %v", err)
			} else if err == nil {
				dnsConn := &D.Conn{Conn: c}
				query := new(D.Msg).SetQuestion("www.example.org.", D.TypeA)
				if err := dnsConn.WriteMsg(query); err != nil {
					t.Fatal(err)
				}
				response, err := dnsConn.ReadMsg()
				if err != nil {
					t.Error(err)
				} else if response.Id != query.Id || len(response.Answer) != 1 {
					t.Errorf("unexpected DoT response: %v", response)
				} else if answer, ok := response.Answer[0].(*D.A); !ok || answer.A.String() != "192.0.2.80" {
					t.Errorf("DoT answer changed: %v", response.Answer)
				}
			}
			_ = client.Close()
			select {
			case <-done:
				if (metadata.SpecialProxy == "DIRECT") != tc.wantPrivateRoute {
					t.Errorf("unexpected Private DNS route: %q", metadata.SpecialProxy)
				}
				if metadata.DstIP.String() != tc.ip || metadata.Host != "" {
					t.Error("Private DNS routing changed the original destination")
				}
			case <-time.After(3 * time.Second):
				t.Error("tunnel connection did not finish")
			}
		})
	}
	if tunnel.IsSniffing() {
		t.Error("Private DNS routing enabled the user's general sniffer")
	}
}
