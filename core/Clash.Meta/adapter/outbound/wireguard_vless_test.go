package outbound

import (
	"context"
	"fmt"
	"net"
	"sync"
	"sync/atomic"
	"testing"
	"time"

	"github.com/metacubex/mihomo/component/proxydialer"
	C "github.com/metacubex/mihomo/constant"
	"github.com/metacubex/mihomo/listener/sing"
	"github.com/metacubex/mihomo/listener/sing_vless"
	"github.com/metacubex/sing-vmess/packetaddr"
	"github.com/metacubex/sing/common/bufio"
	M "github.com/metacubex/sing/common/metadata"
	N "github.com/metacubex/sing/common/network"
)

// Exercises the real VLESS framing and proxydialer PacketConn with a loopback
// WireGuard peer. It does not validate a Cloudflare account or a public relay.
func coreXVlessDialer(t *testing.T, peerPort int, encoding string) (C.Dialer, func()) {
	t.Helper()
	listener, err := net.Listen("tcp4", "127.0.0.1:0")
	if err != nil {
		t.Fatal(err)
	}
	ctx, cancel := context.WithCancel(context.Background())
	var workers sync.WaitGroup
	var sent, received atomic.Uint64
	errors := make(chan error, 8)
	recordError := func(err error) {
		if err == nil || ctx.Err() != nil {
			return
		}
		select {
		case errors <- err:
		default:
		}
	}
	peer := &net.UDPAddr{IP: net.IPv4(127, 0, 0, 1), Port: peerPort}
	const userID = "7562cd8f-1e51-4a50-b57a-669d5169a307"
	service := sing_vless.NewService[string](sing.FnHandler{
		NewErrorFn: func(_ context.Context, err error) { recordError(err) },
		NewConnectionFn: func(_ context.Context, conn net.Conn, _ M.Metadata) error {
			defer conn.Close()
			return fmt.Errorf("fixture accepts only UDP forwarding")
		},
		NewPacketConnectionFn: func(_ context.Context, conn N.PacketConn, metadata M.Metadata) error {
			if metadata.Destination.Fqdn == packetaddr.SeqPacketMagicAddress {
				conn = packetaddr.NewConn(bufio.NewNetPacketConn(conn), M.Socksaddr{})
			}
			incoming := bufio.NewNetPacketConn(conn)
			defer incoming.Close()
			upstream, err := net.ListenUDP("udp4", &net.UDPAddr{IP: net.IPv4(127, 0, 0, 1)})
			if err != nil {
				return err
			}
			defer upstream.Close()
			stop := context.AfterFunc(ctx, func() {
				incoming.Close()
				upstream.Close()
			})
			defer stop()
			repliesDone := make(chan struct{})
			go func() {
				defer close(repliesDone)
				defer incoming.Close()
				packet := make([]byte, 65535)
				for {
					n, from, err := upstream.ReadFromUDP(packet)
					if err != nil {
						return
					}
					if !from.IP.Equal(peer.IP) || from.Port != peer.Port {
						continue
					}
					if _, err := incoming.WriteTo(packet[:n], from); err != nil {
						return
					}
					received.Add(1)
				}
			}()
			defer func() {
				upstream.Close()
				<-repliesDone
			}()
			packet := make([]byte, 65535)
			for {
				n, destination, err := incoming.ReadFrom(packet)
				if err != nil {
					return err
				}
				addr := M.SocksaddrFromNet(destination).UDPAddr()
				if !addr.IP.Equal(peer.IP) || addr.Port != peer.Port {
					return fmt.Errorf("fixture rejected a non-peer destination")
				}
				if _, err := upstream.WriteToUDP(packet[:n], peer); err != nil {
					return err
				}
				sent.Add(1)
			}
		},
	})
	service.UpdateUsers([]string{"fixture"}, []string{userID}, []string{""})
	acceptDone := make(chan struct{})
	go func() {
		defer close(acceptDone)
		for {
			conn, err := listener.Accept()
			if err != nil {
				return
			}
			workers.Add(1)
			go func() {
				defer workers.Done()
				defer conn.Close()
				stop := context.AfterFunc(ctx, func() { conn.Close() })
				defer stop()
				conn.SetDeadline(time.Now().Add(10 * time.Second))
				recordError(service.NewConnection(ctx, conn, M.Metadata{}))
			}()
		}
	}()
	t.Cleanup(func() {
		cancel()
		listener.Close()
		<-acceptDone
		workers.Wait()
		if t.Failed() {
			for {
				select {
				case err := <-errors:
					t.Logf("local VLESS relay: %v", err)
				default:
					return
				}
			}
		}
	})
	proxy, err := NewVless(VlessOption{
		Name: "loopback-vless", Server: "127.0.0.1",
		Port: listener.Addr().(*net.TCPAddr).Port, UUID: userID,
		UDP: true, PacketEncoding: encoding,
	})
	if err != nil {
		t.Fatal(err)
	}
	t.Cleanup(func() { proxy.Close() })
	return proxydialer.New(proxy, false), func() {
		t.Helper()
		if sent.Load() == 0 || received.Load() == 0 {
			t.Fatal("WireGuard exchange did not traverse the VLESS UDP relay in both directions")
		}
	}
}
