package provider

import (
	"github.com/metacubex/mihomo/adapter"
	C "github.com/metacubex/mihomo/constant"
	"github.com/stretchr/testify/require"
	"testing"
)

func TestCarrierAutomaticHealthCheckPreservesHistory(t *testing.T) {
	for _, kind := range []string{"psiphon", "tor", "aether-wg"} {
		mapping := map[string]any{"type": kind, "name": "fixture"}
		if kind == "aether-wg" {
			mapping["fluxora-id"] = "123e4567-e89b-42d3-a456-426614174000"
		}
		node, err := adapter.ParseProxy(mapping)
		require.NoError(t, err)
		defer node.Close()
		providerNode, err := adapter.ParseProxy(mapping, adapter.WithProviderName("fixture-provider"))
		require.Error(t, err)
		require.Nil(t, providerNode)
		hc := NewHealthCheck([]C.Proxy{node}, "http://sentinel.invalid", 3000, 0, false, nil)
		hc.check()
		hc.close()
		require.Empty(t, node.DelayHistory())
	}
}
