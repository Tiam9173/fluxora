//go:build with_mesh_easytier && !no_easytier

package outbound

import (
	"context"
	"sort"
	"strconv"

	corehost "github.com/easytier/easytier/easytier-go"
	"github.com/metacubex/mihomo/component/easytier"
	"github.com/metacubex/mihomo/component/mesh"
	C "github.com/metacubex/mihomo/constant"
)

func (e *EasyTier) MeshCommand(ctx context.Context, op string) (mesh.Status, error) {
	s := mesh.Status{Protocol: "easytier", State: "disconnected", Network: e.option.NetworkName, Name: e.option.Hostname}
	if op != "status" && op != "start" {
		return s, C.ErrNotSupport
	}
	if op == "start" {
		if err := e.ensureStarted(ctx); err != nil {
			return s, err
		}
	}
	select {
	case <-e.loopDone:
		if e.runErr != nil || e.closeErr != nil {
			s.State, s.Error = "failed", "unavailable"
		}
		return s, nil
	default:
	}
	e.mu.Lock()
	instance := e.instance
	e.mu.Unlock()
	if instance == nil {
		s.State = "connecting"
		return s, nil
	}
	if instance.State() != corehost.StateRunning {
		s.State = "connecting"
		return s, nil
	}
	s.RuntimeReady = true
	s.State = "connecting" // A running WASM is not proof of joining the private network.
	info, err := instance.ShowNodeInfo(ctx)
	if err != nil {
		return s, err
	}
	s.Name = info.GetHostname()
	if ip, err := easytier.ParseNodeIPv4(info.GetIpv4Addr()); err == nil {
		s.IPs = []string{ip.String()}
	}
	peers, err := instance.ListPeer(ctx)
	if err != nil {
		return s, err
	}
	online := onlineEasyTierPeers(peers, e.option.NetworkName)
	routes, err := instance.ListRoute(ctx)
	if err != nil {
		return s, err
	}
	for _, route := range routes {
		if route == nil {
			continue
		}
		d := mesh.Device{ID: strconv.FormatUint(uint64(route.GetPeerId()), 10), Name: route.GetHostname(), Online: online[route.GetPeerId()]}
		// A transport may be visible before the peer joins the network.
		if d.Online {
			s.State = "connected"
		}
		if addr := route.GetIpv4Addr().GetAddress(); addr != nil {
			d.IPs = []string{easytier.IPv4FromUint32(addr.GetAddr()).String()}
		}
		s.Devices = append(s.Devices, d)
	}
	sort.Slice(s.Devices, func(i, j int) bool { return s.Devices[i].ID < s.Devices[j].ID })
	return s, nil
}

func onlineEasyTierPeers(peers []*corehost.PeerInfo, name string) map[uint32]bool {
	online := map[uint32]bool{}
	for _, peer := range peers {
		for _, connection := range peer.GetConns() {
			if !connection.GetIsClosed() && connection.GetNetworkName() == name {
				online[peer.GetPeerId()] = true
			}
		}
	}
	return online
}
