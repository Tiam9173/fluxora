package main

import (
	"context"
	"errors"
	"time"

	"github.com/metacubex/mihomo/component/mesh"
	"github.com/metacubex/mihomo/config"
	"github.com/metacubex/mihomo/listener/inbound"
)

// Child transports do not inherit socket protection or interface binding.
// Stop them before switching to a tunnel, even when only listeners change.
func carrierBlocked(cfg *config.Config) bool {
	if cfg == nil || cfg.General == nil || carrierTunnelActive(cfg) {
		return true
	}
	for _, l := range cfg.Listeners {
		if _, ok := l.(*inbound.Tun); ok {
			return true
		}
	}
	return false
}

func setCarriers(cfg *config.Config, running bool) error {
	if cfg == nil {
		return nil
	}
	var result error
	for _, p := range cfg.Proxies {
		if !p.Type().IsCarrier() {
			continue
		}
		if node, ok := p.Adapter().(interface {
			SetCarrierRunning(context.Context, bool) error
		}); ok {
			ctx, cancel := context.WithTimeout(context.Background(), 5*time.Second)
			result = errors.Join(result, node.SetCarrierRunning(ctx, running && !carrierBlocked(cfg)))
			cancel()
		}
	}
	return result
}

// If a TUN transition cannot stop the child transports, leave the old
// non-TUN configuration usable. The caller must abort the transition.
func stopCarriersBeforeTun(cfg *config.Config) error {
	if err := setCarriers(cfg, false); err != nil {
		return errors.Join(err, setCarriers(cfg, meshServiceReady()))
	}
	return nil
}

// Caller holds runLock. This gate follows the existing service state and does
// not start a runtime until the user selects it or explicitly requests login.
func setMeshRunning(cfg *config.Config, running bool) error {
	if cfg == nil {
		return nil
	}
	ctx, cancel := context.WithTimeout(context.Background(), 8*time.Second)
	defer cancel()
	var result error
	for _, p := range cfg.Proxies {
		if node, ok := p.Adapter().(mesh.Managed); ok && node.MeshID() != "" {
			result = errors.Join(result, node.SetMeshRunning(ctx, running))
		}
	}
	return errors.Join(result, setCarriers(cfg, running && result == nil))
}
