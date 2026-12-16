//go:build !android

package main

import (
	"context"
	"errors"
	"os"
	"path/filepath"
	"testing"
	"time"

	"github.com/metacubex/mihomo/component/carrier"
	"github.com/metacubex/mihomo/config"
	C "github.com/metacubex/mihomo/constant"
	"github.com/metacubex/mihomo/listener/inbound"
)

func TestCarrierConfigLifecycle(t *testing.T) {
	old := C.Path.HomeDir()
	C.SetHomeDir(t.TempDir())
	defer C.SetHomeDir(old)
	cfg, err := config.Parse([]byte(`proxies:
  - {name: T, type: tor, bridges: never, relays: auto}
  - {name: P, type: psiphon, mode: cdn, region: DE}
  - {name: A, type: aether-wg, fluxora-id: 123e4567-e89b-42d3-a456-426614174000}
proxy-groups:
  - {name: Select, type: select, proxies: [T, P, A]}
rules: ["MATCH,Select"]
`))
	if err != nil {
		t.Fatal(err)
	}
	if _, err := os.Stat(filepath.Join(C.Path.HomeDir(), "mesh")); !os.IsNotExist(err) {
		t.Fatalf("candidate parsing created mesh identity state: %v", err)
	}
	for _, name := range []string{"T", "P", "A"} {
		n := cfg.Proxies[name]
		defer n.Close()
		if !n.Type().IsCarrier() || n.SupportUDP() {
			t.Fatal("wrong proxy type")
		}
		// These dials must never leave the stopped/candidate gate.
		checkStopped := func() {
			ctx, cancel := context.WithTimeout(context.Background(), time.Second)
			defer cancel()
			_, err := n.DialContext(ctx, &C.Metadata{Host: "sentinel.invalid", DstPort: 443})
			if !errors.Is(err, carrier.ErrUnavailable) || err.Error() != "carrier unavailable: requires a running proxy service without TUN or VPN" {
				t.Fatalf("unprotected dial: %v", err)
			}
		}
		checkStopped()
		cfg.General.Tun.Enable = true
		if err = setMeshRunning(cfg, true); err != nil {
			t.Fatal(err)
		}
		checkStopped()
		cfg.General.Tun.Enable = false
		cfg.Listeners = map[string]C.InboundListener{"other": &inbound.Tun{}}
		if err = setMeshRunning(cfg, true); err != nil {
			t.Fatal(err)
		}
		checkStopped()
		cfg.Listeners = nil
		if err = setMeshRunning(cfg, true); err != nil {
			t.Fatal(err)
		}
		if err = setMeshRunning(cfg, false); err != nil {
			t.Fatal(err)
		}
		checkStopped()
	}
}

type carrierControlAdapter struct {
	C.ProxyAdapter
	calls      []bool
	stopErr    error
	restoreErr error
}

func (a *carrierControlAdapter) SetCarrierRunning(_ context.Context, running bool) error {
	a.calls = append(a.calls, running)
	if running {
		return a.restoreErr
	}
	return a.stopErr
}

type carrierControlProxy struct {
	C.Proxy
	adapter C.ProxyAdapter
}

func (p carrierControlProxy) Adapter() C.ProxyAdapter { return p.adapter }

func TestStopCarriersBeforeTunRestoresOldRuntimeOnStopFailure(t *testing.T) {
	oldRunning := isRunning
	isRunning = true
	defer func() { isRunning = oldRunning }()

	cfg, err := config.Parse([]byte(`proxies:
  - {name: T, type: tor, bridges: never}
rules: ["MATCH,T"]
`))
	if err != nil {
		t.Fatal(err)
	}
	defer cfg.Proxies["T"].Close()
	stopErr := errors.New("stop timed out")
	control := &carrierControlAdapter{stopErr: stopErr}
	cfg.Proxies["T"] = carrierControlProxy{Proxy: cfg.Proxies["T"], adapter: control}

	err = stopCarriersBeforeTun(cfg)
	if !errors.Is(err, stopErr) {
		t.Fatalf("expected stop error, got %v", err)
	}
	if len(control.calls) != 2 || control.calls[0] || !control.calls[1] {
		t.Fatalf("expected stop then restore calls, got %v", control.calls)
	}
}

func TestStopCarriersBeforeTunJoinsRestoreFailure(t *testing.T) {
	oldRunning := isRunning
	isRunning = true
	defer func() { isRunning = oldRunning }()

	cfg, err := config.Parse([]byte(`proxies:
  - {name: T, type: tor, bridges: never}
rules: ["MATCH,T"]
`))
	if err != nil {
		t.Fatal(err)
	}
	defer cfg.Proxies["T"].Close()
	stopErr := errors.New("stop timed out")
	restoreErr := errors.New("restore failed")
	control := &carrierControlAdapter{stopErr: stopErr, restoreErr: restoreErr}
	cfg.Proxies["T"] = carrierControlProxy{Proxy: cfg.Proxies["T"], adapter: control}

	err = stopCarriersBeforeTun(cfg)
	if !errors.Is(err, stopErr) || !errors.Is(err, restoreErr) {
		t.Fatalf("expected both errors, got %v", err)
	}
	if len(control.calls) != 2 || control.calls[0] || !control.calls[1] {
		t.Fatalf("expected stop then restore calls, got %v", control.calls)
	}
}
