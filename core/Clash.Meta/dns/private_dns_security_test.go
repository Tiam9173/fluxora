package dns

import (
	"context"
	"crypto/ecdsa"
	"crypto/elliptic"
	"crypto/rand"
	stdtls "crypto/tls"
	"crypto/x509"
	"crypto/x509/pkix"
	"errors"
	"math/big"
	"net"
	"strconv"
	"sync/atomic"
	"testing"
	"time"

	"github.com/metacubex/mihomo/component/ca"
	D "github.com/miekg/dns"
)

type privateDNSBootstrap struct{}

func (privateDNSBootstrap) Address() string  { return "fixture" }
func (privateDNSBootstrap) ResetConnection() {}
func (privateDNSBootstrap) ExchangeContext(_ context.Context, req *D.Msg) (*D.Msg, error) {
	reply := new(D.Msg).SetReply(req)
	if req.Question[0].Qtype == D.TypeA {
		reply.Answer = []D.RR{&D.A{Hdr: D.RR_Header{Name: req.Question[0].Name, Rrtype: D.TypeA, Class: D.ClassINET, Ttl: 60}, A: net.IPv4(127, 0, 0, 1)}}
	}
	return reply, nil
}

func TestPrivateDNSAuthenticatesProviderAndNeverFallsBack(t *testing.T) {
	key, err := ecdsa.GenerateKey(elliptic.P256(), rand.Reader)
	if err != nil {
		t.Fatal(err)
	}
	cert := &x509.Certificate{SerialNumber: big.NewInt(1), Subject: pkix.Name{CommonName: "Private DNS fixture"},
		DNSNames: []string{"private.example"}, NotBefore: time.Now().Add(-time.Hour), NotAfter: time.Now().Add(time.Hour),
		KeyUsage: x509.KeyUsageDigitalSignature | x509.KeyUsageCertSign, ExtKeyUsage: []x509.ExtKeyUsage{x509.ExtKeyUsageServerAuth},
		IsCA: true, BasicConstraintsValid: true}
	der, err := x509.CreateCertificate(rand.Reader, cert, cert, &key.PublicKey, key)
	if err != nil {
		t.Fatal(err)
	}
	leaf, err := x509.ParseCertificate(der)
	if err != nil {
		t.Fatal(err)
	}
	pool := x509.NewCertPool()
	pool.AddCert(leaf)
	previous := ca.GetCertPool()
	ca.SetCertPool(pool)
	t.Cleanup(func() { ca.SetCertPool(previous) })
	var sni atomic.Value
	listener, err := stdtls.Listen("tcp4", "127.0.0.1:0", &stdtls.Config{
		Certificates: []stdtls.Certificate{{Certificate: [][]byte{der}, PrivateKey: key}},
		GetConfigForClient: func(info *stdtls.ClientHelloInfo) (*stdtls.Config, error) {
			sni.Store(info.ServerName)
			return nil, nil
		},
	})
	if err != nil {
		t.Fatal(err)
	}
	var queries atomic.Int64
	server := &D.Server{Listener: listener, Handler: D.HandlerFunc(func(w D.ResponseWriter, req *D.Msg) {
		queries.Add(1)
		reply, _ := (privateDNSBootstrap{}).ExchangeContext(context.Background(), req)
		_ = w.WriteMsg(reply)
	})}
	ready := make(chan struct{})
	server.NotifyStartedFunc = func() { close(ready) }
	go func() { _ = server.ActivateAndServe() }()
	<-ready
	t.Cleanup(func() { _ = server.Shutdown() })
	port := strconv.Itoa(listener.Addr().(*net.TCPAddr).Port)
	bootstrap := NewResolverFromClient(privateDNSBootstrap{})
	client := newDoTClient(net.JoinHostPort("private.example", port), bootstrap, nil, nil, "")
	t.Cleanup(func() { _ = client.Close() })
	ctx, cancel := context.WithTimeout(context.Background(), 5*time.Second)
	defer cancel()
	if _, err := client.ExchangeContext(ctx, new(D.Msg).SetQuestion("query.example.", D.TypeA)); err != nil {
		t.Fatal(err)
	}
	if sni.Load() != "private.example" || queries.Load() != 1 {
		t.Fatal("provider SNI or DNS exchange was lost")
	}
	wrong := newDoTClient(net.JoinHostPort("wrong.example", port), bootstrap, nil, nil, "")
	t.Cleanup(func() { _ = wrong.Close() })
	if _, err := wrong.ExchangeContext(ctx, new(D.Msg).SetQuestion("secret.example.", D.TypeA)); err == nil {
		t.Fatal("mismatched certificate accepted")
	}
	if queries.Load() != 1 {
		t.Fatal("application query was sent before authentication")
	}
	ca.SetCertPool(x509.NewCertPool())
	untrusted := newDoTClient(net.JoinHostPort("private.example", port), bootstrap, nil, nil, "")
	t.Cleanup(func() { _ = untrusted.Close() })
	if _, err := untrusted.ExchangeContext(ctx, new(D.Msg).SetQuestion("secret.example.", D.TypeA)); err == nil {
		t.Fatal("untrusted provider certificate accepted")
	}
	if queries.Load() != 1 {
		t.Fatal("application query was sent to an untrusted provider")
	}
}

type failingPrivateDNS struct{}

func (failingPrivateDNS) Address() string  { return "tls://failed.private.example:853" }
func (failingPrivateDNS) ResetConnection() {}
func (failingPrivateDNS) ExchangeContext(context.Context, *D.Msg) (*D.Msg, error) {
	return nil, errors.New("TLS verification failed")
}

func TestPrivateDNSLazyFallbackIsStillAnAlternateQuery(t *testing.T) {
	addr, calls := startTestDNS(t, nil)
	fallback := newClient(addr, nil, "udp", nil, nil, "")
	legacy := &Resolver{main: []dnsClient{failingPrivateDNS{}}, fallback: []dnsClient{fallback}, fallbackLazyQuery: true}
	ctx, cancel := context.WithTimeout(context.Background(), time.Second)
	defer cancel()
	question := new(D.Msg).SetQuestion("private-query.example.", D.TypeA)
	if _, err := legacy.ipExchange(ctx, question); err != nil {
		t.Fatal(err)
	}
	if calls.Load() != 1 {
		t.Fatal("expected proof of alternate query with lazy fallback")
	}
	strict := &Resolver{main: []dnsClient{failingPrivateDNS{}}}
	if _, err := strict.ipExchange(ctx, question); err == nil {
		t.Fatal("strict failure was concealed")
	}
	if calls.Load() != 1 {
		t.Fatal("strict failure leaked another query")
	}
}
