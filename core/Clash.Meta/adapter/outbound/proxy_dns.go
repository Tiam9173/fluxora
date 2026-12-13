package outbound

import (
	"context"

	C "github.com/metacubex/mihomo/constant"
	D "github.com/miekg/dns"
)

func exchangeProxyDNS(ctx context.Context, proxy ProxyAdapter, msg *D.Msg) (*D.Msg, error) {
	if client, ok := proxy.(interface {
		ExchangeDNS(context.Context, *D.Msg) (*D.Msg, error)
	}); ok {
		return client.ExchangeDNS(ctx, msg)
	}
	return nil, C.ErrNotSupport
}

func (p *autoCloseProxyAdapter) ExchangeDNS(ctx context.Context, msg *D.Msg) (*D.Msg, error) {
	return exchangeProxyDNS(ctx, p.ProxyAdapter, msg)
}

func (p *SingMux) ExchangeDNS(ctx context.Context, msg *D.Msg) (*D.Msg, error) {
	return exchangeProxyDNS(ctx, p.ProxyAdapter, msg)
}
