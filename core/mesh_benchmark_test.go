//go:build with_gvisor && !no_tailscale

package main

import (
	"fmt"
	"github.com/metacubex/mihomo/config"
	C "github.com/metacubex/mihomo/constant"
	"github.com/metacubex/mihomo/log"
	"testing"
)

// Only parsing and candidate teardown: no controller, TUN or Tailnet traffic.
func BenchmarkMeshCandidate(b *testing.B) {
	oldHome := C.Path.HomeDir()
	C.SetHomeDir(b.TempDir())
	defer C.SetHomeDir(oldHome)
	previousLog := log.Level()
	log.SetLevel(log.SILENT)
	defer log.SetLevel(previousLog)
	for _, managed := range []bool{false, true} {
		name := "disabled"
		proxies := "[]"
		if managed {
			name = "managed"
			proxies = `[{"name":"mesh:2a885cae-0f02-46c2-a338-f910dc135397","type":"tailscale","mesh-id":"2a885cae-0f02-46c2-a338-f910dc135397"}]`
		}
		raw := []byte(fmt.Sprintf(`{"proxies":%s,"rules":["MATCH,DIRECT"],"dns":{"enable":false}}`, proxies))
		b.Run(name, func(b *testing.B) {
			b.ReportAllocs()
			for i := 0; i < b.N; i++ {
				cfg, err := config.Parse(raw)
				if err != nil {
					b.Fatal(err)
				}
				for _, p := range cfg.Proxies {
					if p.Type() == C.Tailscale {
						if err := p.Close(); err != nil {
							b.Fatal(err)
						}
					}
				}
			}
		})
	}
}
