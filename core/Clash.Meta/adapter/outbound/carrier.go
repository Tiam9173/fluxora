package outbound

import (
	"context"
	"errors"

	"github.com/metacubex/mihomo/component/carrier"
	C "github.com/metacubex/mihomo/constant"
)

type Carrier struct {
	*Base
	runtime    *carrier.Runtime
	identityID string
}

func NewCarrier(mapping map[string]any) (*Carrier, error) {
	options, err := carrier.Parse(mapping)
	if err != nil {
		return nil, err
	}
	kind := C.Psiphon
	switch mapping["type"] {
	case "tor":
		kind = C.Tor
	case "aether-wg":
		kind = C.AetherWG
	}
	identityID, _ := mapping["fluxora-id"].(string)
	return &Carrier{
		Base:       NewBase(BaseOption{Name: mapping["name"].(string), Type: kind}),
		runtime:    carrier.New(options),
		identityID: identityID,
	}, nil
}

func (c *Carrier) DialContext(ctx context.Context, md *C.Metadata) (C.Conn, error) {
	if md == nil || md.NetWork != C.TCP || !md.Valid() || md.DstPort == 0 || len(md.Host) > 255 {
		return nil, errors.New("carrier requires a valid TCP destination")
	}
	conn, err := c.runtime.Dial(ctx, md.RemoteAddress())
	if err != nil {
		return nil, err
	}
	return NewConn(conn, c), nil
}

func (c *Carrier) Close() error { return c.runtime.Close() }

func (c *Carrier) CarrierIdentityID() string { return c.identityID }

func (p *autoCloseProxyAdapter) SetCarrierRunning(ctx context.Context, running bool) error {
	if node, ok := p.ProxyAdapter.(*Carrier); ok {
		return node.runtime.SetRunning(ctx, running)
	}
	return C.ErrNotSupport
}

func (p *autoCloseProxyAdapter) CarrierIdentityID() string {
	if node, ok := p.ProxyAdapter.(*Carrier); ok {
		return node.CarrierIdentityID()
	}
	return ""
}
