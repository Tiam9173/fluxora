//go:build !no_zerotier

package outbound

import (
	"context"
	"crypto/aes"
	"crypto/cipher"
	"crypto/rand"
	"encoding/base64"
	"errors"
	"fmt"
	"io"
	"os"
	"path/filepath"

	"github.com/metacubex/mihomo/component/mesh"
	C "github.com/metacubex/mihomo/constant"
	ZT "github.com/metacubex/zerotier-go"
)

// The candidate only describes this proxy. It cannot open a network or read a
// device identity until a matching explicit command has acquired the lease.
type zeroTierCandidate struct {
	*Base
	front string
}

func (c *zeroTierCandidate) IsL3Protocol(*C.Metadata) bool { return true }
func (c *zeroTierCandidate) ProxyInfo() C.ProxyInfo {
	info := c.Base.ProxyInfo()
	info.DialerProxy = c.front
	return info
}

func NewManagedZeroTier(option ZeroTierOption) (ProxyAdapter, error) {
	if option.MeshID == "" {
		return NewZeroTier(option)
	}
	if option.Name != "mesh:"+option.MeshID || option.ProviderName != "" || option.StateDir != "" || option.IdentitySecret != "" {
		return nil, errors.New("managed ZeroTier requires a unique top-level identity")
	}
	if !mesh.ValidCredentialRef(option.MeshCredentialRef) {
		return nil, errors.New("managed ZeroTier requires a local credential reference")
	}
	id, err := ZT.ParseNetworkID(option.Network)
	if err != nil || ZT.IsAdHocNetworkID(id) {
		return nil, errors.New("managed ZeroTier requires a valid controller network ID")
	}
	if option.Planet != "" || len(option.Orbit) != 0 || option.RemoteTraceTarget != "" || option.RemoteTraceLevel != 0 ||
		option.RemoteDnsResolve || len(option.Dns) > 0 || option.TCPFallbackRelay != "" ||
		(option.TCPFallbackMode != "" && option.TCPFallbackMode != "disable") ||
		(option.DialerProxy != "" && option.DialerForAPI != nil) {
		return nil, errors.New("managed ZeroTier does not accept transport, trace or DNS overrides")
	}
	option.TCPFallbackMode = "disable"
	base := &zeroTierCandidate{
		Base:  NewBase(BaseOption{Name: option.Name, Addr: option.Network, Type: C.ZeroTier, UDP: option.UDP}),
		front: option.DialerProxy,
	}
	adapter, err := newManagedMesh(base, option.MeshID, C.Path.HomeDir(), nil)
	if err != nil {
		return nil, err
	}
	m := adapter.(*managedMesh)
	m.credentialRef = option.MeshCredentialRef
	m.requiresStart = true
	m.createWithCredential = func(path, credential string) (ProxyAdapter, error) {
		runtimeOption := option
		runtimeOption.StateDir = path
		return newZeroTier(runtimeOption, func() (ZT.Identity, error) {
			return managedZeroTierIdentity(path, option.MeshID, credential)
		})
	}
	return m, nil
}

const zeroTierIdentityFile = "zerotier.identity.gcm"

var errZeroTierIdentity = mesh.ErrCredential

// The wrapping key is supplied by the local vault. Bind the ciphertext to the
// device UUID, not the editable network ID. Never replace unreadable state.
func managedZeroTierIdentity(path, id, credential string) (ZT.Identity, error) {
	key, err := base64.StdEncoding.Strict().DecodeString(credential)
	if err != nil || len(key) != 32 {
		return ZT.Identity{}, errZeroTierIdentity
	}
	block, err := aes.NewCipher(key)
	if err != nil {
		return ZT.Identity{}, errZeroTierIdentity
	}
	gcm, err := cipher.NewGCM(block)
	if err != nil {
		return ZT.Identity{}, errZeroTierIdentity
	}
	aad := []byte("fluxora/zerotier/v1/" + id)
	file := filepath.Join(path, zeroTierIdentityFile)
	in, err := os.Open(file)
	if err == nil {
		defer in.Close()
		sealed, err := io.ReadAll(io.LimitReader(in, 512))
		n := gcm.NonceSize()
		if err != nil || len(sealed) <= n || len(sealed) == 512 {
			return ZT.Identity{}, errZeroTierIdentity
		}
		raw, err := gcm.Open(nil, sealed[:n], sealed[n:], aad)
		if err != nil {
			return ZT.Identity{}, errZeroTierIdentity
		}
		identity, consumed, err := ZT.ParseIdentityBinary(raw)
		if err != nil || !identity.HasPrivate() || consumed != len(raw) {
			return ZT.Identity{}, errZeroTierIdentity
		}
		// NewNode validates the complete proof of work before joining.
		return identity, nil
	}
	if !os.IsNotExist(err) {
		return ZT.Identity{}, errZeroTierIdentity
	}
	identity, err := ZT.GenerateIdentity()
	if err != nil {
		return ZT.Identity{}, errZeroTierIdentity
	}
	if err := saveZeroTierIdentity(file, gcm, aad, identity); err != nil {
		return ZT.Identity{}, err
	}
	return identity, nil
}

func saveZeroTierIdentity(file string, gcm cipher.AEAD, aad []byte, identity ZT.Identity) error {
	nonce := make([]byte, gcm.NonceSize())
	if _, err := rand.Read(nonce); err != nil {
		return errZeroTierIdentity
	}
	sealed := gcm.Seal(nonce, nonce, identity.AppendBinary(nil, true), aad)
	tmp, err := os.CreateTemp(filepath.Dir(file), ".zerotier-*.tmp")
	if err != nil {
		return errZeroTierIdentity
	}
	defer os.Remove(tmp.Name())
	if _, err = tmp.Write(sealed); err == nil {
		err = tmp.Sync()
	}
	if closeErr := tmp.Close(); err != nil || closeErr != nil {
		return errZeroTierIdentity
	}
	if err = os.Rename(tmp.Name(), file); err != nil {
		return errZeroTierIdentity
	}
	return nil
}

func (z *ZeroTier) Cancel() { z.cancel() }

func (z *ZeroTier) MeshCommand(ctx context.Context, op string) (mesh.Status, error) {
	if z.option.MeshID == "" || (op != "start" && op != "status") {
		return mesh.Status{}, C.ErrNotSupport
	}
	if err := ctx.Err(); err != nil {
		return mesh.Status{}, err
	}
	if op == "start" {
		if err := z.start(ctx); err != nil {
			return mesh.Status{}, err
		}
	}
	z.stateMu.RLock()
	current, networkErr := z.runtime, z.networkErr
	z.stateMu.RUnlock()
	status := mesh.Status{Protocol: "zerotier", Network: fmt.Sprintf("%016x", z.networkID), State: "disconnected"}
	if current == nil {
		if networkErr != nil {
			status.State = "failed"
		}
		return status, nil
	}
	node := current.node
	network, joined := node.Network(z.networkID)
	online := node.Online()
	z.stateMu.RLock()
	if z.runtime != current || z.ctx.Err() != nil {
		z.stateMu.RUnlock()
		return mesh.Status{}, context.Canceled
	}
	stackReady := z.tunDevice != nil && z.config.NetworkID == z.networkID && z.config.Equal(network.Config)
	failed := z.networkErr != nil
	z.stateMu.RUnlock()
	status.Name = current.nodeAddress.String()
	status.RuntimeReady = true
	if !joined {
		status.State = "failed"
		return status, nil
	}
	applyZeroTierStatus(&status, network, stackReady, online, failed)
	if status.State == "connected" {
		for _, peer := range node.Peers() {
			if peer.Role != ZT.PeerRoleLeaf || peer.Address == ZT.Controller(z.networkID) {
				continue
			}
			id := peer.Address.String()
			device := mesh.Device{ID: id, Name: id}
			for _, path := range peer.Paths {
				device.Online = device.Online || path.Active
			}
			status.Devices = append(status.Devices, device)
		}
	}
	return status, ctx.Err()
}

func applyZeroTierStatus(status *mesh.Status, network ZT.Network, stackReady, online, failed bool) {
	switch network.Status {
	case ZT.NetworkStatusAccessDenied:
		status.State = "denied"
	case ZT.NetworkStatusAuthenticationRequired:
		status.State = "needsApproval"
	case ZT.NetworkStatusRequestingConfiguration:
		status.State = "connecting"
	case ZT.NetworkStatusOK:
		switch {
		case failed:
			status.State = "failed"
		case !online || !stackReady || len(network.Config.Assigned) == 0:
			status.State = "connecting"
		default:
			status.State = "connected"
			for _, prefix := range network.Config.Assigned {
				status.IPs = append(status.IPs, prefix.Addr().String())
			}
			for _, route := range network.Config.Routes {
				status.Routes = append(status.Routes, route.Target.String())
			}
		}
	default:
		status.State = "failed"
	}
}
