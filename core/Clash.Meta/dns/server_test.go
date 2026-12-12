package dns

import (
	"context"
	"errors"
	"net"
	"testing"
	"time"

	D "github.com/miekg/dns"
)

type testDNSListenerService struct{}

func (testDNSListenerService) ServeMsg(_ context.Context, msg *D.Msg) (*D.Msg, error) {
	return new(D.Msg).SetReply(msg), nil
}

type rejectTCPListenConfig struct{ net.ListenConfig }

func (*rejectTCPListenConfig) Listen(context.Context, string, string) (net.Listener, error) {
	return nil, errors.New("fixture TCP bind rejected")
}

func TestCheckedDNSListenerRestoresSamePortAndRetries(t *testing.T) {
	reservation, err := net.Listen("tcp4", "127.0.0.1:0")
	if err != nil {
		t.Fatal(err)
	}
	addr := reservation.Addr().String()
	reservation.Close()
	t.Cleanup(func() { ReCreateServer("", nil, nil) })
	service := testDNSListenerService{}
	if err := ReCreateServerChecked(addr, &net.ListenConfig{}, service); err != nil {
		t.Fatal(err)
	}
	if err := ReCreateServerChecked(addr, &rejectTCPListenConfig{}, service); err == nil {
		t.Fatal("rejected TCP bind acknowledged")
	}
	for _, transport := range []string{"udp", "tcp"} {
		client := &D.Client{Net: transport, Timeout: time.Second}
		if _, _, err := client.Exchange(new(D.Msg).SetQuestion("rollback.test.", D.TypeA), addr); err != nil {
			t.Fatalf("%s rollback: %v", transport, err)
		}
	}
	if err := ReCreateServerChecked(addr, &net.ListenConfig{}, service); err != nil {
		t.Fatal(err)
	}
}

func TestDNSListenerRetriesMissingProtocol(t *testing.T) {
	occupied, err := net.Listen("tcp4", "127.0.0.1:0")
	if err != nil {
		t.Fatal(err)
	}
	defer occupied.Close()
	t.Cleanup(func() { ReCreateServer("", nil, nil) })

	addr := occupied.Addr().String()
	lc := &net.ListenConfig{}
	service := testDNSListenerService{}
	ReCreateServer(addr, lc, service)
	msg := new(D.Msg).SetQuestion("listener.test.", D.TypeA)

	query := func(network string) {
		t.Helper()
		client := &D.Client{Net: network, Timeout: time.Second}
		reply, _, err := client.Exchange(msg, addr)
		if err != nil {
			t.Fatalf("%s: %v", network, err)
		}
		if !reply.Response || reply.Id != msg.Id {
			t.Fatalf("%s: unexpected reply %v", network, reply)
		}
	}

	query("udp")
	if err := occupied.Close(); err != nil {
		t.Fatal(err)
	}
	ReCreateServer(addr, lc, service)
	query("tcp")
	query("udp")
}
