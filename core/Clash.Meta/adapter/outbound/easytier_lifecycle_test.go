//go:build !no_easytier

package outbound

import (
	"context"
	"errors"
	"net/netip"
	"path/filepath"
	"testing"
	"time"

	corehost "github.com/easytier/easytier/easytier-go"
	"github.com/metacubex/mihomo/component/resolver"
	C "github.com/metacubex/mihomo/constant"
)

func isolatedEasyTier(t *testing.T) *EasyTier {
	t.Helper()
	home := C.Path.HomeDir()
	C.SetHomeDir(t.TempDir())
	t.Cleanup(func() { C.SetHomeDir(home) })
	e, err := NewEasyTier(EasyTierOption{
		Name: "isolated", NetworkName: "fluxora-test-only", NetworkSecret: "synthetic-test-secret",
		IPv4: "10.99.0.1/24", Peers: []string{"tcp://127.0.0.1:1"},
		StateDir: filepath.Join(C.Path.HomeDir(), "isolated"),
	})
	if err != nil {
		t.Fatal(err)
	}
	t.Cleanup(func() {
		if err := e.Close(); err != nil {
			t.Error(err)
		}
	})
	return e
}

func TestEasyTierDestinationHonorsStrictPrivateDNS(t *testing.T) {
	e := isolatedEasyTier(t)
	previous, strict := resolver.DefaultResolver, resolver.AndroidPrivateDNS.Load()
	t.Cleanup(func() { resolver.DefaultResolver = previous; resolver.AndroidPrivateDNS.Store(strict) })
	provider := &privateDNSFixtureResolver{ip: netip.MustParseAddr("192.0.2.53")}
	resolver.DefaultResolver = provider
	resolver.AndroidPrivateDNS.Store(true)
	ip, err := e.resolveIPv4(context.Background(), "private-provider.example")
	if err != nil || ip != provider.ip || provider.calls != 1 {
		t.Fatalf("strict provider bypassed: ip=%v calls=%d err=%v", ip, provider.calls, err)
	}
	if _, err := e.resolveIPv4(context.Background(), "10.99.0.2"); err != nil || provider.calls != 1 {
		t.Fatal("IP literal should not query DNS", err)
	}
	resolver.DefaultResolver = nil
	if _, err := e.resolveIPv4(context.Background(), "missing.invalid"); err == nil {
		t.Fatal("strict DNS must fail closed")
	}
}

func TestEasyTierCloseWaitsForInitialization(t *testing.T) {
	e := isolatedEasyTier(t)
	entered, release := make(chan struct{}), make(chan struct{})
	e.newHost = func(ctx context.Context, _ corehost.Options) (*corehost.Host, error) {
		close(entered)
		<-release
		return nil, ctx.Err()
	}
	start := make(chan error, 1)
	go func() { start <- e.ensureStarted(context.Background()) }()
	select {
	case <-entered:
	case <-time.After(5 * time.Second):
		t.Fatal("initialization did not enter")
	}
	closed := make(chan error, 1)
	go func() { closed <- e.Close() }()
	select {
	case err := <-closed:
		close(release)
		t.Fatalf("Close returned before initialization drained: %v", err)
	case <-time.After(50 * time.Millisecond):
	}
	close(release)
	select {
	case err := <-closed:
		if err != nil {
			t.Fatal(err)
		}
	case <-time.After(5 * time.Second):
		t.Fatal("Close did not drain")
	}
	if err := <-start; !errors.Is(err, errEasyTierClosed) {
		t.Fatalf("start = %v", err)
	}
}

func TestEasyTierCancelledRequestDoesNotInitialize(t *testing.T) {
	e := isolatedEasyTier(t)
	e.newHost = func(context.Context, corehost.Options) (*corehost.Host, error) {
		t.Error("cancelled request started a host")
		return nil, errors.New("unexpected start")
	}
	ctx, cancel := context.WithCancel(context.Background())
	cancel()
	if err := e.ensureStarted(ctx); !errors.Is(err, context.Canceled) {
		t.Fatal(err)
	}
	if err := e.Close(); err != nil {
		t.Fatal(err)
	}
	if err := e.ensureStarted(context.Background()); !errors.Is(err, errEasyTierClosed) {
		t.Fatal(err)
	}
}
