package adapter_test

import (
	"strings"
	"testing"

	"github.com/metacubex/mihomo/adapter"
)

func TestRemovedStandaloneProtocolsAreRejected(t *testing.T) {
	for _, kind := range []string{"tor", "psiphon", "aether-wg"} {
		t.Run(kind, func(t *testing.T) {
			node := map[string]any{"name": "removed", "type": kind}
			for _, options := range [][]adapter.ProxyOption{nil, {adapter.WithProviderName("subscription")}} {
				proxy, err := adapter.ParseProxy(node, options...)
				if proxy != nil || err == nil || !strings.Contains(err.Error(), "unsupport proxy type") {
					t.Fatalf("removed protocol was accepted: proxy=%v error=%v", proxy, err)
				}
			}
		})
	}
}
