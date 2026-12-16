package tunnel

import (
	"errors"
	"testing"

	"github.com/metacubex/mihomo/component/carrier"
	C "github.com/metacubex/mihomo/constant"
	"github.com/stretchr/testify/require"
)

type carrierFixtureProxy struct {
	C.Proxy
	kind  C.AdapterType
	child C.Proxy
}

func (p carrierFixtureProxy) Type() C.AdapterType              { return p.kind }
func (p carrierFixtureProxy) Unwrap(*C.Metadata, bool) C.Proxy { return p.child }
func (p carrierFixtureProxy) SupportUDP() bool                 { return false }

type carrierFixtureRule struct {
	C.Rule
	target string
}

func (r carrierFixtureRule) Match(*C.Metadata, C.RuleMatchHelper) (bool, string) {
	return true, r.target
}

func TestCarrierRuleNeverFallsThrough(t *testing.T) {
	for _, kind := range []C.AdapterType{C.Tor, C.Psiphon, C.AetherWG} {
		t.Run(kind.String(), func(t *testing.T) {
			leaf := carrierFixtureProxy{kind: kind}
			group := carrierFixtureProxy{kind: C.Selector, child: leaf}
			old, providers := UpdateProxies(map[string]C.Proxy{"manual": group, "leaf": leaf, "DIRECT": carrierFixtureProxy{kind: C.Direct}}, nil)
			defer UpdateProxies(old, providers)
			require.True(t, HasCarrier())
			for _, name := range []string{"manual", "leaf"} {
				r, s, rp := UpdateRules([]C.Rule{carrierFixtureRule{target: name}, carrierFixtureRule{target: "DIRECT"}}, nil, nil)
				func() {
					defer UpdateRules(r, s, rp)
					md := &C.Metadata{NetWork: C.UDP, Host: "sentinel.invalid", DstPort: 443}
					selected, _, err := match(md, C.RuleMatchHelper{})
					require.ErrorContains(t, err, "requires TCP")
					require.Nil(t, selected)
					md.NetWork = C.TCP
					selected, _, err = match(md, C.RuleMatchHelper{})
					require.NoError(t, err)
					require.Equal(t, proxies[name].Type(), selected.Type())
					require.True(t, shouldStopRetry(errors.Join(carrier.ErrUnavailable, errors.New("fixture"))))
				}()
			}
		})
	}
}
