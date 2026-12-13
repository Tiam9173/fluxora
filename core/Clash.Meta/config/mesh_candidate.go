package config

import (
	"errors"
	"github.com/metacubex/mihomo/component/mesh"
	C "github.com/metacubex/mihomo/constant"
	P "github.com/metacubex/mihomo/constant/provider"
)

func (c *Config) validateMeshIdentities() error {
	count := 0
	for _, p := range c.Proxies {
		if managed, ok := p.Adapter().(mesh.Managed); ok && managed.MeshID() != "" {
			count++
		}
	}
	if count > 1 {
		return errors.New("only one active managed Tailnet is supported")
	}
	return nil
}

// CloseMeshCandidates releases uncommitted adapters without publishing or
// starting them. Only call on configurations that are not the live config.
func (c *Config) CloseMeshCandidates() {
	if c != nil {
		closeMeshCandidates(c.Proxies, c.Providers)
	}
}

func closeMeshCandidates(proxies map[string]C.Proxy, providers map[string]P.ProxyProvider) {
	closeNode := func(p C.Proxy) {
		if p.Type() == C.Tailscale || p.Type() == C.EasyTier || p.Type() == C.ZeroTier {
			_ = p.Close()
		}
	}
	for _, p := range proxies {
		closeNode(p)
	}
	for _, provider := range providers {
		for _, p := range provider.Proxies() {
			closeNode(p)
		}
	}
}
