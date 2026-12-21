package tunnel

import (
	"testing"

	C "github.com/metacubex/mihomo/constant"
)

func BenchmarkAndroidPrivateDNSUnrelatedRouting(b *testing.B) {
	previous := androidPrivateDNS.Load()
	b.Cleanup(func() { androidPrivateDNS.Store(previous) })
	for _, host := range []string{"", "private.example"} {
		name := "disabled"
		if host != "" {
			name = "strict"
		}
		b.Run(name, func(b *testing.B) {
			UpdateAndroidPrivateDNS(host)
			metadata := &C.Metadata{Type: C.TUN, NetWork: C.TCP, DstPort: 443}
			b.ReportAllocs()
			for i := 0; i < b.N; i++ {
				if routeAndroidPrivateDNS(nil, metadata) {
					b.Fatal("unrelated connection was routed as Private DNS")
				}
			}
		})
	}
}
