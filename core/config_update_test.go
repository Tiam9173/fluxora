package main

import (
	"fmt"
	"net"
	"os"
	"path/filepath"
	"strconv"
	"testing"
	"time"

	"github.com/metacubex/mihomo/config"
	"github.com/metacubex/mihomo/constant"
	"github.com/metacubex/mihomo/hub/route"
	"github.com/metacubex/mihomo/listener"
	LC "github.com/metacubex/mihomo/listener/config"
	"github.com/metacubex/mihomo/tunnel"
)

// Mixed ports need TCP and UDP. Avoid Windows' reserved ephemeral UDP ranges.
func reserveConfigTestPort(t *testing.T) (int, net.Listener) {
	t.Helper()
	start := int(time.Now().UnixNano() % 10000)
	for i := 0; i < 10000; i++ {
		port := 20000 + (start+i)%10000
		address := net.JoinHostPort("127.0.0.1", strconv.Itoa(port))
		tcp, err := net.Listen("tcp4", address)
		if err != nil {
			continue
		}
		udp, err := net.ListenPacket("udp4", address)
		if err != nil {
			tcp.Close()
			continue
		}
		udp.Close()
		t.Cleanup(func() { tcp.Close() })
		return port, tcp
	}
	t.Fatal("no free TCP/UDP loopback port")
	return 0, nil
}

func prepareConfigUpdateTest(t *testing.T) {
	t.Helper()
	previous, raw, running := currentConfig, currentRawConfig, isRunning
	allowLan, bindAddress := listener.AllowLan(), listener.BindAddress()
	tun := listener.GetTunConf()
	t.Cleanup(func() {
		stopListeners()
		listener.LastTunConf = tun
		listener.SetAllowLan(allowLan)
		listener.SetBindAddress(bindAddress)
		currentConfig, currentRawConfig, isRunning = previous, raw, running
	})
	isRunning = false
	currentConfig = &config.Config{General: &config.General{
		Inbound: config.Inbound{BindAddress: "127.0.0.1"},
	}}
}

func TestUpdateConfigAppliesAllowLan(t *testing.T) {
	prepareConfigUpdateTest(t)
	for _, enabled := range []bool{true, false} {
		if err := updateConfig(&UpdateParams{AllowLan: &enabled}); err != nil {
			t.Fatal(err)
		}
		if currentConfig.General.AllowLan != enabled {
			t.Fatalf("acknowledged allow-lan=%v without applying it", enabled)
		}
	}
}

func TestUpdateConfigRebindsAllowLanAndRestoresOnConflict(t *testing.T) {
	prepareConfigUpdateTest(t)
	port, reservation := reserveConfigTestPort(t)
	reservation.Close()
	currentConfig.General.MixedPort = port
	// allow-lan=false forces IPv4 loopback; enabling it uses the configured
	// address. Both addresses here are loopback, never the machine's LAN.
	currentConfig.General.BindAddress = "::1"
	isRunning = true
	if err := updateListeners(); err != nil {
		t.Fatal(err)
	}
	address := net.JoinHostPort("::1", strconv.Itoa(port))
	blocker, err := net.ListenPacket("udp6", address)
	if err != nil {
		t.Fatal(err)
	}
	defer blocker.Close()
	enabled := true
	if err := updateConfig(&UpdateParams{AllowLan: &enabled}); err == nil {
		t.Fatal("acknowledged a LAN bind blocked on UDP")
	}
	if listener.AllowLan() || currentConfig.General.AllowLan {
		t.Fatal("failed LAN update retained the candidate value")
	}
	blocker.Close()
	if err := updateConfig(&UpdateParams{AllowLan: &enabled}); err != nil {
		t.Fatal(err)
	}
	conn, err := net.DialTimeout("tcp6", address, time.Second)
	if err != nil {
		t.Fatalf("LAN setting did not rebind the actual listener: %v", err)
	}
	conn.Close()
	enabled = false
	if err := updateConfig(&UpdateParams{AllowLan: &enabled}); err != nil {
		t.Fatal(err)
	}
	conn, err = net.DialTimeout("tcp4", net.JoinHostPort("127.0.0.1", strconv.Itoa(port)), time.Second)
	if err != nil {
		t.Fatalf("disabling LAN did not restore local binding: %v", err)
	}
	conn.Close()
}

func TestUpdateConfigRestoresMixedPortAfterControllerFailure(t *testing.T) {
	prepareConfigUpdateTest(t)
	port, reservation := reserveConfigTestPort(t)
	reservation.Close()
	currentConfig.General.MixedPort = port
	currentConfig.Controller = &config.Controller{}
	currentConfig.TLS = &config.TLS{}
	isRunning = true
	if err := updateListeners(); err != nil {
		t.Fatal(err)
	}
	nextPort, nextReservation := reserveConfigTestPort(t)
	_, controllerBlocker := reserveConfigTestPort(t)
	nextReservation.Close()
	address := controllerBlocker.Addr().String()
	enabled := true
	if err := updateConfig(&UpdateParams{MixedPort: &nextPort, AllowLan: &enabled, ExternalController: &address}); err == nil {
		t.Fatal("acknowledged an occupied controller port")
	}
	if listener.GetPorts().MixedPort != port || currentConfig.General.MixedPort != port || listener.AllowLan() || currentConfig.Controller.ExternalController != "" {
		t.Fatal("controller failure did not restore the previous settings/listener")
	}
}

func TestUpdateConfigRestoresListenersAfterTunFailure(t *testing.T) {
	prepareConfigUpdateTest(t)
	port, reservation := reserveConfigTestPort(t)
	reservation.Close()
	currentConfig.General.MixedPort = port
	// Invalid UID ranges are rejected before sing-tun opens a native device.
	// This fixture never creates a TUN, installs routes or modifies system DNS.
	currentConfig.General.Tun = LC.Tun{Device: "fluxora-test", IncludeUIDRange: []string{"invalid"}}
	isRunning = true
	if err := updateListeners(); err != nil {
		t.Fatal(err)
	}
	nextPort, nextReservation := reserveConfigTestPort(t)
	nextReservation.Close()
	tun := currentConfig.General.Tun
	enabled := true
	err := updateConfig(&UpdateParams{
		MixedPort: &nextPort, AllowLan: &enabled,
		Tun: &tunSchema{
			Enable: true, Device: &tun.Device, AutoRoute: &tun.AutoRoute,
			RouteAddress: &tun.RouteAddress, DNSHijack: &tun.DNSHijack,
			Stack: &tun.Stack, DisableICMPForwarding: &tun.DisableICMPForwarding,
		},
	})
	if err == nil {
		t.Fatal("acknowledged an update whose TUN could not start")
	}
	if currentConfig.General.MixedPort != port || listener.GetPorts().MixedPort != port {
		t.Fatalf("failed update displaced active port %d: config=%d listener=%d", port,
			currentConfig.General.MixedPort, listener.GetPorts().MixedPort)
	}
	if currentConfig.General.AllowLan || listener.AllowLan() || currentConfig.General.Tun.Enable || listener.GetTunConf().Enable {
		t.Fatal("failed update retained candidate LAN/TUN settings")
	}
	conn, err := net.DialTimeout("tcp4", net.JoinHostPort("127.0.0.1", strconv.Itoa(port)), time.Second)
	if err != nil {
		t.Fatalf("old listener is unavailable after rollback: %v", err)
	}
	conn.Close()
	if conn, err := net.DialTimeout("tcp4", net.JoinHostPort("127.0.0.1", strconv.Itoa(nextPort)), time.Second); err == nil {
		conn.Close()
		t.Fatal("failed update left its new port listening")
	}
	// Retrying the same port without TUN should succeed, including the LAN flag.
	if err := updateConfig(&UpdateParams{MixedPort: &nextPort, AllowLan: &enabled}); err != nil {
		t.Fatal(err)
	}
	if currentConfig.General.MixedPort != nextPort || listener.GetPorts().MixedPort != nextPort || !listener.AllowLan() {
		t.Fatal("retry did not apply the requested port and LAN settings")
	}
}

func TestSetupConfigKeepsAcceptedConfigOnListenerFailure(t *testing.T) {
	prepareConfigUpdateTest(t)
	previousHome, previousURL := constant.Path.HomeDir(), constant.DefaultTestURL
	constant.SetHomeDir(t.TempDir())
	t.Cleanup(func() {
		_ = route.ReCreateServer(&route.Config{})
		constant.SetHomeDir(previousHome)
		constant.DefaultTestURL = previousURL
	})
	currentConfig, currentRawConfig = nil, nil
	port, reservation := reserveConfigTestPort(t)
	reservation.Close()
	write := func(port int, controller string, node string) {
		t.Helper()
		content := fmt.Sprintf(`mixed-port: %d
bind-address: 127.0.0.1
external-controller: %q
profile: {store-selected: false}
proxies:
  - {name: %s, type: ss, server: 127.0.0.1, port: 443, cipher: aes-128-gcm, password: fixture}
proxy-groups:
  - {name: SELECT, type: select, proxies: [%s, DIRECT]}
rules: ['MATCH,SELECT']
`, port, controller, node, node)
		if err := os.WriteFile(filepath.Join(constant.Path.HomeDir(), constant.Path.Config()), []byte(content), 0600); err != nil {
			t.Fatal(err)
		}
	}
	write(port, "", "node-a")
	if err := setupConfig(defaultSetupParams()); err != nil {
		t.Fatal(err)
	}
	if !handleStartListener() {
		t.Fatal("fixture listener did not start")
	}
	accepted, raw, selector := currentConfig, currentRawConfig, tunnel.Proxies()["SELECT"]
	assertAccepted := func() {
		t.Helper()
		if currentConfig != accepted || currentRawConfig != raw || tunnel.Proxies()["SELECT"] != selector {
			t.Fatal("a rejected setup displaced the accepted config, cache or selection")
		}
		if listener.GetPorts().MixedPort != port {
			t.Fatal("a rejected setup displaced the accepted mixed listener")
		}
		conn, err := net.DialTimeout("tcp4", net.JoinHostPort("127.0.0.1", strconv.Itoa(port)), time.Second)
		if err != nil {
			t.Fatalf("accepted listener is unavailable: %v", err)
		}
		conn.Close()
	}
	nextPort, occupied := reserveConfigTestPort(t)
	write(nextPort, "", "node-b")
	for i := 0; i < 2; i++ {
		if err := setupConfig(defaultSetupParams()); err == nil {
			t.Fatal("occupied mixed port was accepted (including a cached retry)")
		}
		assertAccepted()
	}
	occupied.Close()
	_, blockedController := reserveConfigTestPort(t)
	write(nextPort, blockedController.Addr().String(), "node-b")
	if err := setupConfig(defaultSetupParams()); err == nil {
		t.Fatal("occupied controller was accepted")
	}
	assertAccepted()
	write(nextPort, "", "node-b")
	if err := setupConfig(defaultSetupParams()); err != nil {
		t.Fatal(err)
	}
	if currentConfig.General.MixedPort != nextPort || listener.GetPorts().MixedPort != nextPort || tunnel.Proxies()["node-b"] == nil {
		t.Fatal("retry did not apply the new configuration")
	}
}

func TestSetupConfigFailedTunIsNotCached(t *testing.T) {
	prepareConfigUpdateTest(t)
	previousHome, previousURL := constant.Path.HomeDir(), constant.DefaultTestURL
	constant.SetHomeDir(t.TempDir())
	t.Cleanup(func() {
		constant.SetHomeDir(previousHome)
		constant.DefaultTestURL = previousURL
	})
	currentConfig, currentRawConfig = nil, nil
	// Invalid UID ranges fail before any native TUN, route or DNS operation.
	content := []byte(`profile: {store-selected: false}
dns: {enable: false}
tun: {enable: true, device: fluxora-test, auto-route: false, include-uid-range: [invalid]}
rules: ['MATCH,DIRECT']
`)
	if err := os.WriteFile(filepath.Join(constant.Path.HomeDir(), constant.Path.Config()), content, 0600); err != nil {
		t.Fatal(err)
	}
	isRunning = true
	for attempt := 0; attempt < 2; attempt++ {
		if err := setupConfig(defaultSetupParams()); err == nil {
			t.Fatalf("attempt %d accepted a configuration whose TUN cannot start", attempt+1)
		}
	}
}
