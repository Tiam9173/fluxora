package config

import (
	"errors"
	"github.com/metacubex/mihomo/adapter/outboundgroup"
	"github.com/metacubex/mihomo/component/mesh"
	C "github.com/metacubex/mihomo/constant"
	P "github.com/metacubex/mihomo/constant/provider"
)

func (c *Config) validateMeshIdentities() error {
	count := 0
	for _, p := range c.Proxies {
		if managed, ok := p.Adapter().(mesh.Managed); ok && managed.MeshID() != "" {
			count++
			if err := c.validateMeshFront(p); err != nil {
				return err
			}
		}
	}
	if count > 1 {
		return errors.New("only one active managed mesh network is supported")
	}
	return nil
}

// A selector can indirectly depend on this node even when its dialer chain
// alone is acyclic. Follow references without touching provider health checks.
func (c *Config) validateMeshFront(node C.Proxy) error {
	name := node.ProxyInfo().DialerProxy
	if name == "" {
		return nil
	}
	seen := make(map[C.Proxy]bool)
	pending := []C.Proxy{c.Proxies[name]}
	for len(pending) > 0 {
		next := pending[len(pending)-1]
		pending = pending[:len(pending)-1]
		if next == nil {
			return errors.New("managed mesh front is missing")
		}
		if next == node {
			return errors.New("managed mesh front creates a dependency cycle")
		}
		if seen[next] {
			continue
		}
		seen[next] = true
		if group, ok := next.Adapter().(outboundgroup.ProxyGroup); ok {
			strict := node.Type() == C.EasyTier || node.Type() == C.ZeroTier
			if next.Type() != C.Selector && (next == c.Proxies[name] || strict) {
				return errors.New("managed mesh front must be a manual selector or a node")
			}
			if strict {
				selector, ok := group.(*outboundgroup.Selector)
				if !ok || (selector.EmptyFallback().Type() != C.Reject && !selector.HasFixedMembers()) {
					return errors.New("managed mesh selector front requires REJECT when empty")
				}
			}
			pending = append(pending, group.Proxies()...)
		}
		if dialer := next.ProxyInfo().DialerProxy; dialer != "" {
			pending = append(pending, c.Proxies[dialer])
		}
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
