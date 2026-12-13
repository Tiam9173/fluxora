package dns

import (
	"context"
	"fmt"

	C "github.com/metacubex/mihomo/constant"
	"github.com/metacubex/mihomo/tunnel"
	D "github.com/miekg/dns"
)

// ExchangeProxyDNS resolves against the committed top-level proxy table. Parsing
// candidates (including provider payloads) must never publish DNS ownership.
func ExchangeProxyDNS(ctx context.Context, kind C.AdapterType, name string, msg *D.Msg) (*D.Msg, error) {
	if err := ctx.Err(); err != nil {
		return nil, err
	}
	proxy := tunnel.LookupProxy(name)
	if proxy == nil || proxy.Type() != kind {
		return nil, fmt.Errorf("proxy %q does not provide %s DNS", name, kind)
	}
	client, ok := proxy.Adapter().(interface {
		ExchangeDNS(context.Context, *D.Msg) (*D.Msg, error)
	})
	if !ok {
		return nil, fmt.Errorf("proxy %q has no DNS client", name)
	}
	return client.ExchangeDNS(ctx, msg)
}
