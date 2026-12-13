package dns

import (
	"context"
	C "github.com/metacubex/mihomo/constant"
	D "github.com/miekg/dns"
)

type tailscaleDNSClient struct{ name string }

var _ dnsClient = (*tailscaleDNSClient)(nil)

func newTailscaleClient(name string) *tailscaleDNSClient { return &tailscaleDNSClient{name: name} }
func (c *tailscaleDNSClient) Address() string            { return "tailscale://" + c.name }
func (c *tailscaleDNSClient) ExchangeContext(ctx context.Context, msg *D.Msg) (*D.Msg, error) {
	return ExchangeProxyDNS(ctx, C.Tailscale, c.name, msg)
}
func (c *tailscaleDNSClient) ResetConnection() {}
