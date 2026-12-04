package main

import (
	b "bytes"
	"encoding/json"
	"errors"
	"github.com/metacubex/mihomo/adapter"
	"github.com/metacubex/mihomo/adapter/inbound"
	"github.com/metacubex/mihomo/adapter/outboundgroup"
	"github.com/metacubex/mihomo/adapter/provider"
	"github.com/metacubex/mihomo/component/dialer"
	"github.com/metacubex/mihomo/component/resolver"
	"github.com/metacubex/mihomo/config"
	"github.com/metacubex/mihomo/constant"
	"github.com/metacubex/mihomo/constant/features"
	cp "github.com/metacubex/mihomo/constant/provider"
	"github.com/metacubex/mihomo/hub"
	"github.com/metacubex/mihomo/hub/executor"
	"github.com/metacubex/mihomo/hub/route"
	"github.com/metacubex/mihomo/listener"
	"github.com/metacubex/mihomo/log"
	rp "github.com/metacubex/mihomo/rules/provider"
	"github.com/metacubex/mihomo/tunnel"
	"os"
	"path/filepath"
	"reflect"
	"runtime/debug"
	"sync"
	"time"
)

var (
	currentConfig    *config.Config
	currentRawConfig *config.RawConfig
	version          = 0
	isRunning        = false
	runLock          sync.Mutex
)

type ExternalProviders []ExternalProvider

func (a ExternalProviders) Len() int           { return len(a) }
func (a ExternalProviders) Less(i, j int) bool { return a[i].Name < a[j].Name }
func (a ExternalProviders) Swap(i, j int)      { a[i], a[j] = a[j], a[i] }

func getExternalProvidersRaw() map[string]cp.Provider {
	eps := make(map[string]cp.Provider)
	for n, p := range tunnel.Providers() {
		eps[n] = p
	}
	for n, p := range tunnel.RuleProviders() {
		eps[n] = p
	}
	return eps
}

func toExternalProvider(p cp.Provider) (*ExternalProvider, error) {
	switch p.(type) {
	case *provider.ProxySetProvider:
		psp := p.(*provider.ProxySetProvider)
		return &ExternalProvider{
			Name:             psp.Name(),
			Type:             psp.Type().String(),
			VehicleType:      psp.VehicleType().String(),
			Count:            psp.Count(),
			UpdateAt:         psp.UpdatedAt(),
			Path:             psp.Vehicle().Path(),
			SubscriptionInfo: psp.GetSubscriptionInfo(),
			Proxies:          psp.Proxies(),
		}, nil
	case *provider.InlineProvider:
		ip := p.(*provider.InlineProvider)
		return &ExternalProvider{
			Name:             ip.Name(),
			Type:             ip.Type().String(),
			VehicleType:      ip.VehicleType().String(),
			Count:            ip.Count(),
			UpdateAt:         time.Now(),
			Path:             "",
			SubscriptionInfo: nil,
			Proxies:          ip.Proxies(),
		}, nil
	case *rp.RuleSetProvider:
		rsp := p.(*rp.RuleSetProvider)
		return &ExternalProvider{
			Name:        rsp.Name(),
			Type:        rsp.Type().String(),
			VehicleType: rsp.VehicleType().String(),
			Count:       rsp.Count(),
			UpdateAt:    rsp.UpdatedAt(),
			Path:        rsp.Vehicle().Path(),
		}, nil
	default:
		return nil, errors.New("not external provider")
	}
}

func sideUpdateExternalProvider(p cp.Provider, bytes []byte) error {
	switch p.(type) {
	case *provider.ProxySetProvider:
		psp := p.(*provider.ProxySetProvider)
		_, _, err := psp.SideUpdate(bytes)
		if err == nil {
			return err
		}
		return nil
	case *provider.InlineProvider:
		return nil
	case rp.RuleSetProvider:
		rsp := p.(*rp.RuleSetProvider)
		_, _, err := rsp.SideUpdate(bytes)
		if err == nil {
			return err
		}
		return nil
	default:
		return errors.New("not external provider")
	}
}

func updateListeners() error {
	if !isRunning {
		return nil
	}
	if currentConfig == nil {
		return nil
	}
	listeners := currentConfig.Listeners
	general := currentConfig.General
	listener.PatchInboundListeners(listeners, tunnel.Tunnel, true)
	listener.SetAllowLan(general.AllowLan)
	inbound.SetSkipAuthPrefixes(general.SkipAuthPrefixes)
	inbound.SetAllowedIPs(general.LanAllowedIPs)
	inbound.SetDisAllowedIPs(general.LanDisAllowedIPs)
	listener.SetBindAddress(general.BindAddress)
	listener.ReCreateHTTP(general.Port, tunnel.Tunnel)
	listener.ReCreateSocks(general.SocksPort, tunnel.Tunnel)
	listener.ReCreateRedir(general.RedirPort, tunnel.Tunnel)
	listener.ReCreateTProxy(general.TProxyPort, tunnel.Tunnel)
	mixedErr := listener.ReCreateMixed(general.MixedPort, tunnel.Tunnel)
	listener.ReCreateShadowSocks(general.ShadowSocksConfig, tunnel.Tunnel)
	listener.ReCreateVmess(general.VmessConfig, tunnel.Tunnel)
	listener.ReCreateTuic(general.TuicServer, tunnel.Tunnel)
	if !features.Android {
		listener.ReCreateTun(general.Tun, tunnel.Tunnel)
	}
	return mixedErr
}

func stopListeners() {
	listener.StopListener()
}

func patchSelectGroup(mapping map[string]string) {
	for name, proxy := range tunnel.Proxies() {
		outbound, ok := proxy.(*adapter.Proxy)
		if !ok {
			continue
		}

		selector, ok := outbound.ProxyAdapter.(outboundgroup.SelectAble)
		if !ok {
			continue
		}

		selected, exist := mapping[name]
		if !exist {
			continue
		}

		selector.ForceSet(selected)
	}
}

func defaultSetupParams() *SetupParams {
	return &SetupParams{
		TestURL:     "https://g.cn/generate_204",
		SelectedMap: map[string]string{},
	}
}

func readFile(path string) ([]byte, error) {
	return os.ReadFile(path)
}

func updateConfig(params *UpdateParams) error {
	runLock.Lock()
	defer runLock.Unlock()
	if currentConfig == nil {
		log.Infoln("[APP] updateConfig called before setupConfig")
		return errors.New("updateConfig called before setupConfig")
	}
	general := currentConfig.General
	previousMixedPort := general.MixedPort
	wasDebug := general.LogLevel == log.DEBUG
	controller, tls := currentConfig.Controller, currentConfig.TLS
	var nextExternalController string
	if controller != nil {
		nextExternalController = controller.ExternalController
	}
	if params.ExternalController != nil {
		if controller == nil {
			return errors.New("external controller configuration is unavailable")
		}
		nextExternalController = *params.ExternalController
	}
	nextDebug := wasDebug
	if params.LogLevel != nil {
		nextDebug = *params.LogLevel == log.DEBUG
	}
	needRecreateServer := controller != nil &&
		(nextExternalController != controller.ExternalController || nextDebug != wasDebug)
	if needRecreateServer && tls == nil {
		return errors.New("external controller TLS configuration is unavailable")
	}

	if params.MixedPort != nil && isRunning {
		if err := listener.ReCreateMixed(*params.MixedPort, tunnel.Tunnel); err != nil {
			return err
		}
	}
	if needRecreateServer {
		if err := route.ReCreateServer(&route.Config{
			Addr:           nextExternalController,
			TLSAddr:        controller.ExternalControllerTLS,
			UnixAddr:       controller.ExternalControllerUnix,
			PipeAddr:       controller.ExternalControllerPipe,
			RoutingMark:    controller.ExternalControllerRoutingMark,
			Secret:         controller.Secret,
			Certificate:    tls.Certificate,
			PrivateKey:     tls.PrivateKey,
			ClientAuthType: tls.ClientAuthType,
			ClientAuthCert: tls.ClientAuthCert,
			EchKey:         tls.EchKey,
			DohServer:      controller.ExternalDohServer,
			IsDebug:        nextDebug,
			Cors: route.Cors{
				AllowOrigins:        controller.Cors.AllowOrigins,
				AllowPrivateNetwork: controller.Cors.AllowPrivateNetwork,
			},
		}); err != nil {
			if params.MixedPort != nil && isRunning {
				return errors.Join(err, listener.ReCreateMixed(previousMixedPort, tunnel.Tunnel))
			}
			return err
		}
	}
	if params.MixedPort != nil {
		general.MixedPort = *params.MixedPort
	}
	if params.Sniffing != nil {
		general.Sniffing = *params.Sniffing
		tunnel.SetSniffing(general.Sniffing)
	}
	if params.FindProcessMode != nil {
		general.FindProcessMode = *params.FindProcessMode
		tunnel.SetFindProcessMode(general.FindProcessMode)
	}
	if params.TCPConcurrent != nil {
		general.TCPConcurrent = *params.TCPConcurrent
		dialer.SetTcpConcurrent(general.TCPConcurrent)
	}
	if params.Interface != nil {
		general.Interface = *params.Interface
		dialer.DefaultInterface.Store(general.Interface)
	}
	if params.UnifiedDelay != nil {
		general.UnifiedDelay = *params.UnifiedDelay
		adapter.UnifiedDelay.Store(general.UnifiedDelay)
	}
	if params.Mode != nil {
		general.Mode = *params.Mode
		tunnel.SetMode(general.Mode)
	}
	if params.LogLevel != nil {
		general.LogLevel = *params.LogLevel
		log.SetLevel(general.LogLevel)
	}
	if params.IPv6 != nil {
		general.IPv6 = *params.IPv6
		resolver.DisableIPv6.Store(!general.IPv6)
	}
	if params.ExternalController != nil {
		controller.ExternalController = *params.ExternalController
	}

	if params.Tun != nil {
		general.Tun.Enable = params.Tun.Enable
		general.Tun.AutoRoute = *params.Tun.AutoRoute
		if params.Tun.AutoRedirect != nil {
			general.Tun.AutoRedirect = *params.Tun.AutoRedirect
		}
		general.Tun.Device = *params.Tun.Device
		general.Tun.RouteAddress = *params.Tun.RouteAddress
		if params.Tun.RouteExcludeAddress != nil {
			general.Tun.RouteExcludeAddress = *params.Tun.RouteExcludeAddress
		}
		if params.Tun.StrictRoute != nil {
			general.Tun.StrictRoute = *params.Tun.StrictRoute
		}
		general.Tun.DNSHijack = *params.Tun.DNSHijack
		general.Tun.Stack = *params.Tun.Stack
		general.Tun.DisableICMPForwarding = *params.Tun.DisableICMPForwarding
	}

	if err := updateListeners(); err != nil {
		general.MixedPort = previousMixedPort
		return err
	}
	return nil
}

func setupConfig(params *SetupParams) error {
	setupStarted := time.Now()
	defer func() {
		log.Infoln("[APP] setupConfig duration: %dms", time.Since(setupStarted).Milliseconds())
	}()
	runLock.Lock()
	defer runLock.Unlock()

	constant.DefaultTestURL = params.TestURL

	buf, err := readFile(filepath.Join(constant.Path.HomeDir(), constant.Path.Config()))
	if err != nil {
		return err
	}
	rawCfg, err := config.UnmarshalRawConfig(buf)
	if err != nil {
		return err
	}

	if params.OverrideTestUrl && rawCfg.ProxyGroup != nil {
		for _, group := range rawCfg.ProxyGroup {
			group["url"] = params.TestURL
		}
	}

	// The fake-IP ranges also feed TUN configuration, so those changes need a full apply.
	if isRunning && currentRawConfig != nil && currentConfig != nil &&
		currentRawConfig.DNS.FakeIPRange == rawCfg.DNS.FakeIPRange &&
		currentRawConfig.DNS.FakeIPRange6 == rawCfg.DNS.FakeIPRange6 &&
		!reflect.DeepEqual(currentRawConfig.DNS, rawCfg.DNS) {
		previous := *currentRawConfig
		previous.DNS = rawCfg.DNS
		if reflect.DeepEqual(&previous, rawCfg) {
			dnsConfig, err := config.ParseDNS(rawCfg, currentConfig.RuleProviders)
			if err != nil {
				return err
			}
			executor.ReloadDNS(dnsConfig, currentConfig.General.IPv6)
			currentConfig.DNS = dnsConfig
			currentRawConfig = rawCfg
			patchSelectGroup(params.SelectedMap)
			return nil
		}
	}

	// Starting the VPN again with an unchanged generated config does not need
	// to parse and apply the same Mihomo config again. Keep its runtime objects
	// and restore the app's selected groups.
	if currentConfig != nil && currentRawConfig != nil &&
		reflect.DeepEqual(currentRawConfig, rawCfg) {
		patchSelectGroup(params.SelectedMap)
		log.Infoln("[APP] Reusing unchanged configuration and provider state")
		return nil
	}

	// Full parsing normalizes IPv6 fields in place. Keep the input for later comparisons.
	parseInput := *rawCfg
	nextConfig, err := config.ParseRawConfig(&parseInput)
	if err != nil {
		return err
	}
	if isRunning {
		finishReload := tunnel.BeginConfigReload()
		defer finishReload()
	}
	if err := hub.ApplyConfig(nextConfig); err != nil {
		return err
	}
	currentConfig = nextConfig
	currentRawConfig = rawCfg
	patchSelectGroup(params.SelectedMap)
	err = updateListeners()
	debug.FreeOSMemory()
	return err
}

func UnmarshalJson(data []byte, v any) error {
	decoder := json.NewDecoder(b.NewReader(data))
	decoder.UseNumber()
	err := decoder.Decode(v)
	return err
}
