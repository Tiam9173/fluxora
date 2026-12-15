package outbound

import (
	"errors"
	"github.com/metacubex/mihomo/component/mesh"
	C "github.com/metacubex/mihomo/constant"
	"net/netip"
	"net/url"
	"os"
	"strings"
)

var tailnetV4 = netip.MustParsePrefix("100.64.0.0/10")
var tailnetV6 = netip.MustParsePrefix("fd7a:115c:a1e0::/48")

func NewManagedTailscale(option TailscaleOption) (ProxyAdapter, error) {
	if option.MeshID == "" {
		return NewTailscale(option)
	}
	if option.Name != "mesh:"+option.MeshID {
		return nil, errors.New("managed Tailscale name must match its identity")
	}
	if option.ExitNode != "" {
		ip, err := netip.ParseAddr(option.ExitNode)
		if err != nil || !(tailnetV4.Contains(ip.Unmap()) || tailnetV6.Contains(ip)) {
			return nil, errors.New("managed Tailscale requires a fixed Tailnet exit IP")
		}
	}
	if option.ProviderName != "" || option.StateDir != "" || option.Ephemeral || strings.HasPrefix(option.ExitNode, "auto:") {
		return nil, errors.New("managed Tailscale requires a unique top-level identity and fixed exit")
	}
	for _, key := range []string{"TS_AUTHKEY", "TS_AUTH_KEY", "TS_CLIENT_SECRET", "TS_CLIENT_ID", "TS_ID_TOKEN"} {
		if os.Getenv(key) != "" {
			return nil, errors.New("managed Tailscale does not inherit environment credentials")
		}
	}
	if option.MeshCredentialRef != "" && (!mesh.ValidCredentialRef(option.MeshCredentialRef) || option.AuthKey != "") {
		return nil, errors.New("invalid managed Tailscale credential source")
	}
	if strings.HasPrefix(option.AuthKey, "file:") || strings.ContainsAny(option.AuthKey, "\r\n") {
		return nil, errors.New("invalid Tailscale authentication key")
	}
	if option.ControlURL == "" {
		option.ControlURL = "https://controlplane.tailscale.com"
	}
	control, err := url.Parse(option.ControlURL)
	if err != nil || control.Scheme != "https" || control.Host == "" || control.User != nil || control.RawQuery != "" || control.Fragment != "" {
		return nil, errors.New("Tailscale control URL must use HTTPS")
	}
	home, err := mesh.ResolveHome(C.Path.HomeDir())
	if err != nil {
		return nil, err
	}
	path, err := mesh.IdentityPath(home, option.MeshID)
	if err != nil {
		return nil, err
	}
	option.StateDir = path
	if option.AcceptRoutes == nil {
		disabled := false
		option.AcceptRoutes = &disabled
	}
	if *option.AcceptRoutes && len(option.MeshSubnets) == 0 {
		return nil, errors.New("managed Tailscale requires explicit subnets")
	}
	base, err := NewTailscale(option)
	if err != nil {
		return nil, err
	}
	create := func(path, key string) (ProxyAdapter, error) {
		if strings.HasPrefix(key, "file:") || strings.ContainsAny(key, "\r\n") || (option.MeshCredentialRef != "" && key == "") {
			return nil, errors.New("invalid Tailscale authentication key")
		}
		runtimeOption := option
		runtimeOption.StateDir = path
		auth, err := mesh.ReadAuthState(path)
		if err != nil {
			return nil, err
		}
		runtimeOption.AuthKey = auth.EffectiveKey(key)
		return NewTailscale(runtimeOption)
	}
	result, err := newManagedMesh(base, option.MeshID, home, func(path string) (ProxyAdapter, error) {
		return create(path, option.AuthKey)
	})
	if err != nil {
		base.Close()
		return nil, err
	}
	if option.MeshCredentialRef != "" {
		m := result.(*managedMesh)
		m.createWithCredential, m.requiresStart, m.credentialRef = create, true, option.MeshCredentialRef
	}
	return result, nil
}
