package dns

import (
	"math"
	"net"
	"testing"

	D "github.com/miekg/dns"
)

func cacheTTLTestA(name string, ttl uint32) *D.A {
	return &D.A{
		Hdr: D.RR_Header{
			Name:   D.Fqdn(name),
			Rrtype: D.TypeA,
			Class:  D.ClassINET,
			Ttl:    ttl,
		},
		A: net.IPv4(192, 0, 2, 1),
	}
}

func cacheTTLTestOPT(do bool) *D.OPT {
	opt := &D.OPT{Hdr: D.RR_Header{Name: ".", Rrtype: D.TypeOPT}}
	opt.SetUDPSize(1232)
	if do {
		opt.SetDo()
	}
	return opt
}

func TestUpdateTTLDoesNotModifyOPTOrUnderflow(t *testing.T) {
	t.Run("preserves EDNS flags and adjusts real TTLs", func(t *testing.T) {
		answer := cacheTTLTestA("example.com", 300)
		opt := cacheTTLTestOPT(true)
		originalOPT := opt.Header().Ttl

		updateTTL([]D.RR{answer, opt}, 50)

		if answer.Header().Ttl != 50 {
			t.Fatalf("answer TTL = %d, want 50", answer.Header().Ttl)
		}
		if opt.Header().Ttl != originalOPT || !opt.Do() {
			t.Fatalf("OPT flags changed: before=%#x after=%#x", originalOPT, opt.Header().Ttl)
		}
	})

	t.Run("target above minimum TTL does not wrap uint32", func(t *testing.T) {
		short := cacheTTLTestA("short.example.com", 2)
		long := cacheTTLTestA("long.example.com", math.MaxUint32)

		updateTTL([]D.RR{short, long}, 10)

		if short.Header().Ttl != 2 || long.Header().Ttl != math.MaxUint32 {
			t.Fatalf("TTLs changed unexpectedly: short=%d long=%d", short.Header().Ttl, long.Header().Ttl)
		}
	})
}
