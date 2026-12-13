package dns

import (
	"context"
	C "github.com/metacubex/mihomo/constant"
	D "github.com/miekg/dns"
)

type easyTierDNSClient struct{ name string }

var _ dnsClient = (*easyTierDNSClient)(nil)

func newEasyTierClient(name string) *easyTierDNSClient { return &easyTierDNSClient{name: name} }
func (c *easyTierDNSClient) Address() string           { return "easytier://" + c.name }
func (c *easyTierDNSClient) ExchangeContext(ctx context.Context, msg *D.Msg) (*D.Msg, error) {
	return ExchangeProxyDNS(ctx, C.EasyTier, c.name, msg)
}
func (c *easyTierDNSClient) ResetConnection() {}
