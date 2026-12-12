package dns

import (
	"context"
	"fmt"
	"net"
	"reflect"
	"sync"

	"github.com/metacubex/mihomo/common/atomic"
	"github.com/metacubex/mihomo/common/sockopt"
	"github.com/metacubex/mihomo/component/resolver"
	C "github.com/metacubex/mihomo/constant"
	"github.com/metacubex/mihomo/log"

	D "github.com/miekg/dns"
)

var (
	serverMu sync.Mutex
	address  string
	server   = &Server{}

	dnsDefaultTTL uint32 = 600
)

type Server struct {
	service      atomic.TypedValue[resolver.Service]
	listenConfig C.InboundListenConfig
	tcpServer    *D.Server
	udpServer    *D.Server
}

type serverHandler struct {
	*Server
	isUDP bool
}

// ServeDNS implement D.Handler ServeDNS
func (s serverHandler) ServeDNS(w D.ResponseWriter, r *D.Msg) {
	msg, err := s.service.Load().ServeMsg(context.Background(), r)
	if err != nil {
		m := new(D.Msg)
		m.SetRcode(r, D.RcodeServerFailure)
		// does not matter if this write fails
		w.WriteMsg(m)
		return
	}
	if s.isUDP {
		// RFC 6891: fit the reply into the client's advertised buffer size,
		// setting the TC bit if records must be dropped; 512 when no OPT present
		msg.Truncate(resolver.RequestUDPSize(r))
	}
	msg.Compress = true
	w.WriteMsg(msg)
}

func (s *Server) UDPHandler() D.Handler {
	return serverHandler{Server: s, isUDP: true}
}

func (s *Server) TCPHandler() D.Handler {
	return serverHandler{Server: s, isUDP: false}
}

func (s *Server) SetService(service resolver.Service) {
	s.service.Store(service)
}

// ReCreateServerChecked binds both transports before retiring a working server.
// Configuration transactions must not acknowledge a partially bound listener.
func ReCreateServerChecked(addr string, lc C.InboundListenConfig, service resolver.Service) error {
	serverMu.Lock()
	defer serverMu.Unlock()
	stop := func(s *Server) {
		if s.tcpServer != nil {
			_ = s.tcpServer.Shutdown()
		}
		if s.udpServer != nil {
			_ = s.udpServer.Shutdown()
		}
	}
	if addr == "" || lc == nil || service == nil {
		stop(server)
		address, server = "", &Server{}
		return nil
	}
	_, port, err := net.SplitHostPort(addr)
	if err != nil {
		return fmt.Errorf("DNS listener: %w", err)
	}
	if port == "0" || port == "" {
		stop(server)
		address, server = "", &Server{}
		return nil
	}
	if addr == address && server.udpServer != nil && server.tcpServer != nil && reflect.DeepEqual(server.listenConfig, lc) {
		server.SetService(service)
		return nil
	}
	old, oldAddress := server, address
	_, oldPort, _ := net.SplitHostPort(oldAddress)
	// A narrower/wider bind on the same port (or a routing-mark edit) needs
	// to release our own socket first. Restore it if the replacement fails.
	retired := oldPort == port && old.listenConfig != nil
	if retired {
		stop(old)
	}
	next, err := bindCheckedServer(addr, lc, service)
	if err != nil {
		if retired {
			restored, restoreErr := bindCheckedServer(oldAddress, old.listenConfig, old.service.Load())
			if restoreErr != nil {
				address, server = "", &Server{}
				return fmt.Errorf("%w; DNS listener rollback: %v", err, restoreErr)
			}
			server = restored
		}
		return err
	}
	if !retired {
		stop(old)
	}
	address, server = addr, next
	return nil
}

func bindCheckedServer(addr string, lc C.InboundListenConfig, service resolver.Service) (*Server, error) {
	next := &Server{listenConfig: lc}
	next.SetService(service)
	udp, err := lc.ListenPacket(context.Background(), "udp", addr)
	if err != nil {
		return nil, fmt.Errorf("DNS UDP listener: %w", err)
	}
	tcp, err := lc.Listen(context.Background(), "tcp", addr)
	if err != nil {
		_ = udp.Close()
		return nil, fmt.Errorf("DNS TCP listener: %w", err)
	}
	_ = sockopt.UDPReuseaddr(udp)
	next.udpServer = &D.Server{Addr: addr, PacketConn: udp, Handler: next.UDPHandler()}
	next.tcpServer = &D.Server{Addr: addr, Listener: tcp, Handler: next.TCPHandler()}
	if !activateDNSListener(next.udpServer, "UDP", udp.LocalAddr()) {
		_ = udp.Close()
		_ = tcp.Close()
		return nil, fmt.Errorf("DNS UDP listener failed to start")
	}
	if !activateDNSListener(next.tcpServer, "TCP", tcp.Addr()) {
		_ = next.udpServer.Shutdown()
		_ = tcp.Close()
		return nil, fmt.Errorf("DNS TCP listener failed to start")
	}
	return next, nil
}

func ReCreateServer(addr string, lc C.InboundListenConfig, service resolver.Service) {
	serverMu.Lock()
	defer serverMu.Unlock()

	if addr != address || lc == nil || service == nil {
		if server.tcpServer != nil {
			_ = server.tcpServer.Shutdown()
		}
		if server.udpServer != nil {
			_ = server.udpServer.Shutdown()
		}
		address = ""
		server = &Server{}
	}

	if addr == "" || lc == nil || service == nil {
		return
	}

	_, port, err := net.SplitHostPort(addr)
	if err != nil {
		log.Errorln("Start DNS server error: %s", err)
		return
	}
	if port == "0" || port == "" {
		return
	}

	address = addr
	server.listenConfig = lc
	server.SetService(service)
	if server.udpServer == nil {
		p, err := lc.ListenPacket(context.Background(), "udp", addr)
		if err != nil {
			log.Errorln("Start DNS server(UDP) error: %s", err)
		} else {
			if err := sockopt.UDPReuseaddr(p); err != nil {
				log.Warnln("Failed to Reuse UDP Address: %s", err)
			}
			udp := &D.Server{Addr: addr, PacketConn: p, Handler: server.UDPHandler()}
			if activateDNSListener(udp, "UDP", p.LocalAddr()) {
				server.udpServer = udp
			} else {
				_ = p.Close()
			}
		}
	}

	if server.tcpServer == nil {
		l, err := lc.Listen(context.Background(), "tcp", addr)
		if err != nil {
			log.Errorln("Start DNS server(TCP) error: %s", err)
		} else {
			tcp := &D.Server{Addr: addr, Listener: l, Handler: server.TCPHandler()}
			if activateDNSListener(tcp, "TCP", l.Addr()) {
				server.tcpServer = tcp
			} else {
				_ = l.Close()
			}
		}
	}
}

func activateDNSListener(s *D.Server, protocol string, addr net.Addr) bool {
	ready := make(chan struct{})
	done := make(chan error, 1)
	s.NotifyStartedFunc = func() { close(ready) }
	go func() { done <- s.ActivateAndServe() }()
	select {
	case <-ready:
		log.Infoln("DNS server(%s) listening at: %s", protocol, addr)
		return true
	case err := <-done:
		log.Errorln("Start DNS server(%s) error: %s", protocol, err)
		return false
	}
}
