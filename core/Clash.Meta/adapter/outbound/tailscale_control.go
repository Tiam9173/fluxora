//go:build with_gvisor && !no_tailscale

package outbound

import (
	"context"
	"errors"
	"github.com/metacubex/mihomo/common/contextutils"
	"github.com/metacubex/mihomo/component/mesh"
	"github.com/metacubex/tailscale/ipn/ipnstate"
	"net"
	"net/netip"
	"net/url"
	"sort"
	"time"
)

const TailscaleSupported = true

// A reusable UDP association can carry destinations beyond its first packet.
type meshPacketConn struct {
	net.PacketConn
	allowed func(netip.Addr) bool
}

func (c *meshPacketConn) WriteTo(p []byte, addr net.Addr) (int, error) {
	dst, err := netip.ParseAddrPort(addr.String())
	if err != nil || !c.allowed(dst.Addr()) {
		return 0, errors.New("destination is outside the selected Tailnet routes")
	}
	return c.PacketConn.WriteTo(p, addr)
}

func (t *Tailscale) meshDestinationAllowed(ip netip.Addr) bool {
	if t.option.MeshID == "" || t.option.ExitNode != "" {
		return true
	}
	ip = ip.Unmap()
	if tailnetV4.Contains(ip) || tailnetV6.Contains(ip) {
		return true
	}
	if t.option.AcceptRoutes != nil && *t.option.AcceptRoutes {
		for _, prefix := range t.meshSubnets {
			if prefix.Contains(ip) {
				return true
			}
		}
	}
	return false
}

type tailnetLocalClient interface {
	Status(context.Context) (*ipnstate.Status, error)
	StartLoginInteractive(context.Context) error
	Logout(context.Context) error
}

func (t *Tailscale) MeshCommand(parent context.Context, op string) (mesh.Status, error) {
	ctx, cancel := context.WithTimeout(parent, 25*time.Second)
	defer cancel()
	stop := contextutils.AfterFunc(t.ctx, cancel)
	defer stop()
	if op == "status" {
		return t.meshStatus(ctx)
	}
	t.controlMu.Lock()
	defer t.controlMu.Unlock()
	if err := ctx.Err(); err != nil {
		return mesh.Status{}, err
	}
	if op == "logout" {
		if !t.serverStarted.Load() {
			return mesh.Status{State: "disconnected"}, errors.New("Tailscale has not started")
		}
		if err := mesh.SaveAuthIntent(t.option.StateDir, t.option.AuthKey, true); err != nil {
			return mesh.Status{}, err
		}
		t.meshLoggedOut.Store(true)
		t.meshReady.Store(false)
		lc, err := t.controlClient()
		if err != nil {
			return mesh.Status{}, err
		}
		if err = lc.Logout(ctx); err != nil {
			return mesh.Status{}, err
		}
		return mesh.Status{State: "needsLogin"}, nil
	}
	if op != "start" && op != "login" {
		return mesh.Status{}, errors.New("unsupported mesh command")
	}
	if err := mesh.SaveAuthIntent(t.option.StateDir, "", false); err != nil {
		return mesh.Status{}, err
	}
	t.meshLoggedOut.Store(false)
	// Cancel the runtime's startup/dials if this explicit operation times out.
	stopStartup := contextutils.AfterFunc(ctx, t.cancel)
	if err := t.start(); err != nil {
		stopStartup()
		return mesh.Status{}, errors.Join(errTailnetStartup, err)
	}
	stopStartup()
	lc, err := t.controlClient()
	if err != nil {
		return mesh.Status{}, err
	}
	if op == "login" {
		if err = lc.StartLoginInteractive(ctx); err != nil {
			return mesh.Status{}, err
		}
	}
	ticker := time.NewTicker(200 * time.Millisecond)
	defer ticker.Stop()
	for {
		state, err := t.meshStatus(ctx)
		if err != nil {
			return state, err
		}
		if op == "start" || state.LoginURL != "" || state.State == "connected" || state.State == "needsApproval" || state.State == "failed" {
			return state, nil
		}
		select {
		case <-ticker.C:
		case <-ctx.Done():
			return mesh.Status{}, ctx.Err()
		}
	}
}

func (t *Tailscale) meshStatus(ctx context.Context) (mesh.Status, error) {
	if !t.serverStarted.Load() {
		return mesh.Status{State: "disconnected"}, nil
	}
	lc, err := t.controlClient()
	if err != nil {
		return mesh.Status{}, err
	}
	status, err := lc.Status(ctx)
	if err != nil {
		return mesh.Status{}, err
	}
	state := tailnetStatus(status)
	if t.option.ExitNode != "" && state.State == "connected" {
		matches := status.ExitNodeStatus != nil && string(status.ExitNodeStatus.ID) == t.option.ExitNode
		if status.ExitNodeStatus != nil {
			for _, ip := range status.ExitNodeStatus.TailscaleIPs {
				if ip.Addr().String() == t.option.ExitNode {
					matches = true
				}
			}
		}
		if status.ExitNodeStatus == nil || !status.ExitNodeStatus.Online || !matches {
			state.State = "failed"
			state.Error = "exitUnavailable"
		}
		state.ExitNode = t.option.ExitNode
	}
	return state, nil
}

func tailnetStatus(status *ipnstate.Status) mesh.Status {
	state := mesh.Status{State: "connecting", IPs: []string{}, Devices: []mesh.Device{}}
	switch status.BackendState {
	case "NeedsLogin":
		state.State = "needsLogin"
	case "NeedsMachineAuth":
		state.State = "needsApproval"
	case "Running":
		if len(status.TailscaleIPs) > 0 {
			state.State = "connected"
		}
	case "Stopped":
		state.State = "disconnected"
	case "NoState", "Starting":
	default:
		state.State = "failed"
		state.Error = "unavailable"
	}
	if status.CurrentTailnet != nil {
		state.Network = status.CurrentTailnet.Name
	}
	if status.Self != nil {
		state.Name = status.Self.HostName
	}
	for _, ip := range status.TailscaleIPs {
		state.IPs = append(state.IPs, ip.String())
	}
	// Return only an HTTPS URL supplied by this real instance, never a log URL.
	if u, err := url.Parse(status.AuthURL); err == nil && u.Scheme == "https" && u.Host != "" && u.User == nil {
		state.LoginURL = u.String()
	}
	for _, peer := range status.Peer {
		device := mesh.Device{ID: string(peer.ID), Name: peer.HostName, Online: peer.Online, ExitNode: peer.ExitNodeOption, IPs: []string{}}
		for _, ip := range peer.TailscaleIPs {
			device.IPs = append(device.IPs, ip.String())
		}
		state.Devices = append(state.Devices, device)
	}
	sort.Slice(state.Devices, func(i, j int) bool {
		a, b := state.Devices[i], state.Devices[j]
		if a.Online != b.Online {
			return a.Online
		}
		if a.Name != b.Name {
			return a.Name < b.Name
		}
		return a.ID < b.ID
	})
	return state
}
