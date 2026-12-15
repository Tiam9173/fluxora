//go:build with_mesh_easytier && !no_easytier

package outbound

import (
	"errors"
	"net/netip"
	"strings"

	"github.com/metacubex/mihomo/component/mesh"
	C "github.com/metacubex/mihomo/constant"
)

const EasyTierSupported = true

// The first managed bridge is an encrypted, peer-only userspace client.
// Listener, route advertisement, DNS takeover and exit-node UI remain gated.
func NewManagedEasyTier(option EasyTierOption) (ProxyAdapter, error) {
	if option.MeshID == "" {
		return NewEasyTier(option)
	}
	if option.Name != "mesh:"+option.MeshID || option.ProviderName != "" || option.StateDir != "" || option.InstanceName != "" {
		return nil, errors.New("managed EasyTier requires a unique top-level identity")
	}
	vault := option.MeshCredentialRef != ""
	if vault && (!mesh.ValidCredentialRef(option.MeshCredentialRef) || option.NetworkSecret != "") {
		return nil, errors.New("invalid managed EasyTier credential source")
	}
	if !vault && strings.TrimSpace(option.NetworkSecret) == "" || len(option.Peers) == 0 {
		return nil, errors.New("managed EasyTier requires explicit peers and a network secret")
	}
	if len(option.Listeners) > 0 || len(option.MappedListeners) > 0 || len(option.ExitNodes) > 0 || len(option.ProxyNetworks) > 0 ||
		option.NoListener != nil && !*option.NoListener || option.AcceptDNS != nil && *option.AcceptDNS ||
		option.EnableExitNode != nil && *option.EnableExitNode || option.EnableEncryption != nil && !*option.EnableEncryption ||
		option.PrivateMode != nil && !*option.PrivateMode || option.DisableP2P != nil && !*option.DisableP2P ||
		option.EnableKCPProxy != nil && *option.EnableKCPProxy || option.EnableQUICProxy != nil && *option.EnableQUICProxy {
		return nil, errors.New("managed EasyTier supports encrypted peer-only networking")
	}
	// Only the fixed, private TCP transport is supported by the managed bridge.
	if option.EncryptionAlgorithm != "" || option.SecureMode != nil && *option.SecureMode || option.LocalPrivateKey != "" || option.LocalPublicKey != "" {
		return nil, errors.New("managed EasyTier requires the default encryption and network secret")
	}
	if len(option.Peers) != 1 || !strings.HasPrefix(option.Peers[0], "tcp://") {
		return nil, errors.New("managed EasyTier requires one explicit TCP peer")
	}
	peer, err := netip.ParseAddrPort(strings.TrimPrefix(option.Peers[0], "tcp://"))
	if err != nil || peer.Port() == 0 || !peer.Addr().Is4() || !(peer.Addr().IsGlobalUnicast() || peer.Addr().IsLoopback()) {
		return nil, errors.New("managed EasyTier requires a fixed IPv4 peer and port")
	}
	if option.DialerForAPI != nil && option.DialerProxy != "" {
		return nil, errors.New("managed EasyTier has conflicting dialers")
	}
	home, err := mesh.ResolveHome(C.Path.HomeDir())
	if err != nil {
		return nil, err
	}
	path, err := mesh.IdentityPath(home, option.MeshID)
	if err != nil {
		return nil, err
	}
	on, off := true, false
	option.NoListener, option.DisableP2P, option.PrivateMode, option.EnableEncryption = &on, &on, &on, &on
	option.AcceptDNS, option.EnableExitNode, option.DisableKCPInput, option.DisableQUICInput = &off, &off, &on, &on
	option.StateDir, option.InstanceName = path, option.MeshID
	option.Peers = []string{"tcp://" + peer.String()}
	option.EnableKCPProxy, option.EnableQUICProxy, option.SecureMode = &off, &off, &off
	if option.LatencyFirst != nil {
		latency := *option.LatencyFirst
		option.LatencyFirst = &latency
	}
	base, err := newEasyTier(option)
	if err != nil {
		return nil, err
	}
	create := func(path, secret string) (ProxyAdapter, error) {
		if strings.TrimSpace(secret) == "" {
			return nil, errors.New("missing EasyTier credential")
		}
		runtimeOption := option
		runtimeOption.NetworkSecret = secret
		runtimeOption.StateDir = path
		e, err := newEasyTier(runtimeOption)
		if err != nil {
			return nil, err
		}
		e.services = peerServices(e.dialer, peer)
		return e, nil
	}
	result, err := newManagedMesh(base, option.MeshID, home, func(path string) (ProxyAdapter, error) {
		return create(path, option.NetworkSecret)
	})
	if err != nil {
		base.Close()
		return nil, err
	}
	if vault {
		m := result.(*managedMesh)
		m.createWithCredential, m.requiresStart, m.credentialRef = create, true, option.MeshCredentialRef
	}
	return result, nil
}
