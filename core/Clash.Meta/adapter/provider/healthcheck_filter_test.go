package provider

import (
	"testing"

	"github.com/metacubex/mihomo/adapter"
	"github.com/metacubex/mihomo/adapter/outbound"
	C "github.com/metacubex/mihomo/constant"
)

func TestHealthCheckInvalidExtraFilterDoesNotPanic(t *testing.T) {
	healthCheck := NewHealthCheck(
		[]C.Proxy{adapter.NewProxy(outbound.NewDirect())},
		"",
		1000,
		0,
		false,
		nil,
	)
	defer healthCheck.close()

	healthCheck.registerHealthCheckTask("https://example.invalid/extra", nil, "[", 60)

	defer func() {
		if recovered := recover(); recovered != nil {
			t.Fatalf("invalid provider filter panicked health check: %v", recovered)
		}
	}()
	healthCheck.check()
}
