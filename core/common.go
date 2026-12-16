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
	return applyListeners(currentConfig)
}

func applyListeners(cfg *config.Config) error {
	if !isRunning || cfg == nil {
		return nil
	}
	general := cfg.General
	inbound.SetSkipAuthPrefixes(general.SkipAuthPrefixes)
	inbound.SetAllowedIPs(general.LanAllowedIPs)
	inbound.SetDisAllowedIPs(general.LanDisAllowedIPs)
	listener.SetAllowLan(general.AllowLan)
	listener.SetBindAddress(general.BindAddress)
	if err := listener.ReCreateMixed(general.MixedPort, tunnel.Tunnel); err != nil {
		return err
	}
	listener.PatchInboundListeners(cfg.Listeners, tunnel.Tunnel, true)
	listener.ReCreateHTTP(general.Port, tunnel.Tunnel)
	listener.ReCreateSocks(general.SocksPort, tunnel.Tunnel)
	listener.ReCreateRedir(general.RedirPort, tunnel.Tunnel)
	listener.ReCreateTProxy(general.TProxyPort, tunnel.Tunnel)
	listener.ReCreateShadowSocks(general.ShadowSocksConfig, tunnel.Tunnel)
	listener.ReCreateVmess(general.VmessConfig, tunnel.Tunnel)
	listener.ReCreateTuic(general.TuicServer, tunnel.Tunnel)
	if !features.Android {
		listener.ReCreateTun(general.Tun, tunnel.Tunnel)
		if general.Tun.Enable && !listener.GetTunConf().Enable {
			return errors.New("TUN listener did not start")
		}
	}
	return nil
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
	previous := currentConfig.General
	nextGeneral := *previous
	general := &nextGeneral
	wasDebug := previous.LogLevel == log.DEBUG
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

	if params.MixedPort != nil {
		general.MixedPort = *params.MixedPort
	}
	if params.AllowLan != nil {
		general.AllowLan = *params.AllowLan
	}
	if params.Sniffing != nil {
		general.Sniffing = *params.Sniffing
	}
	if params.FindProcessMode != nil {
		general.FindProcessMode = *params.FindProcessMode
	}
	if params.TCPConcurrent != nil {
		general.TCPConcurrent = *params.TCPConcurrent
	}
	if params.Interface != nil {
		general.Interface = *params.Interface
	}
	if params.UnifiedDelay != nil {
		general.UnifiedDelay = *params.UnifiedDelay
	}
	if params.Mode != nil {
		general.Mode = *params.Mode
	}
	if params.LogLevel != nil {
		general.LogLevel = *params.LogLevel
	}
	if params.IPv6 != nil {
		general.IPv6 = *params.IPv6
	}

	if params.Tun != nil {
		general.Tun.Enable = params.Tun.Enable
		if params.Tun.AutoRoute != nil {
			general.Tun.AutoRoute = *params.Tun.AutoRoute
		}
		if params.Tun.AutoRedirect != nil {
			general.Tun.AutoRedirect = *params.Tun.AutoRedirect
		}
		if params.Tun.Device != nil {
			general.Tun.Device = *params.Tun.Device
		}
		if params.Tun.RouteAddress != nil {
			general.Tun.RouteAddress = *params.Tun.RouteAddress
		}
		if params.Tun.RouteExcludeAddress != nil {
			general.Tun.RouteExcludeAddress = *params.Tun.RouteExcludeAddress
		}
		if params.Tun.StrictRoute != nil {
			general.Tun.StrictRoute = *params.Tun.StrictRoute
		}
		if params.Tun.DNSHijack != nil {
			general.Tun.DNSHijack = *params.Tun.DNSHijack
		}
		if params.Tun.Stack != nil {
			general.Tun.Stack = *params.Tun.Stack
		}
		if params.Tun.DisableICMPForwarding != nil {
			general.Tun.DisableICMPForwarding = *params.Tun.DisableICMPForwarding
		}
	}

	// TUN creation uses these runtime settings. Restore them along with the
	// listeners if any bind fails; only publish the candidate after acceptance.
	applyRuntime := func(g *config.General) {
		if params.Sniffing != nil {
			tunnel.SetSniffing(g.Sniffing)
		}
		if params.FindProcessMode != nil {
			tunnel.SetFindProcessMode(g.FindProcessMode)
		}
		if params.TCPConcurrent != nil {
			dialer.SetTcpConcurrent(g.TCPConcurrent)
		}
		if params.Interface != nil {
			dialer.DefaultInterface.Store(g.Interface)
		}
		if params.UnifiedDelay != nil {
			adapter.UnifiedDelay.Store(g.UnifiedDelay)
		}
		if params.Mode != nil {
			tunnel.SetMode(g.Mode)
		}
		if params.LogLevel != nil {
			log.SetLevel(g.LogLevel)
		}
		if params.IPv6 != nil {
			resolver.DisableIPv6.Store(!g.IPv6)
		}
	}
	rollback := func(err error) error {
		applyRuntime(previous)
		if restoreErr := updateListeners(); restoreErr != nil {
			return errors.Join(err, errors.New("listener rollback failed"), restoreErr)
		}
		return errors.Join(err, setCarriers(currentConfig, meshServiceReady()))
	}
	if params.Tun != nil && general.Tun.Enable && !features.Android {
		if err := stopCarriersBeforeTun(currentConfig); err != nil {
			return err
		}
	}
	applyRuntime(general)
	candidate := *currentConfig
	candidate.General = general
	if err := applyListeners(&candidate); err != nil {
		return rollback(err)
	}
	if needRecreateServer {
		if err := route.ReCreateServer(&route.Config{
			Addr:           nextExternalController,
			ExternalUI:     controller.ExternalUI,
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
			return rollback(err)
		}
	}
	// Keep unchanged-config/DNS-only reuse for no-op updates, but never reuse
	// source YAML that predates an actual runtime change.
	if needRecreateServer || !reflect.DeepEqual(*previous, nextGeneral) {
		currentRawConfig = nil
	}
	*previous = nextGeneral
	if params.ExternalController != nil {
		controller.ExternalController = nextExternalController
	}
	if params.Tun != nil && !features.Android {
		return setCarriers(currentConfig, meshServiceReady())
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
	retireDelayProbes()

	constant.DefaultTestURL = params.TestURL

	buf, err := readFile(filepath.Join(constant.Path.HomeDir(), constant.Path.Config()))
	if err != nil {
		return err
	}
	rawCfg, err := config.UnmarshalRawConfig(buf)
	if err != nil {
		return err
	}
	if params.AndroidPrivateDNS != nil {
		rawCfg, err = withAndroidPrivateDNS(rawCfg, *params.AndroidPrivateDNS)
		if err != nil {
			return err
		}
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
		(!reflect.DeepEqual(currentRawConfig.DNS, rawCfg.DNS) ||
			!reflect.DeepEqual(currentRawConfig.AndroidPrivateDNS, rawCfg.AndroidPrivateDNS)) {
		previous := *currentRawConfig
		previous.DNS = rawCfg.DNS
		// The Android source snapshot follows DNS edits but does not itself
		// require rebuilding providers. Runtime rules are still compared below.
		previous.AndroidPrivateDNS = rawCfg.AndroidPrivateDNS
		if reflect.DeepEqual(&previous, rawCfg) {
			dnsConfig, err := config.ParseDNS(rawCfg, currentConfig.RuleProviders)
			if err != nil {
				return err
			}
			if !reflect.DeepEqual(currentRawConfig.DNS, rawCfg.DNS) ||
				currentConfig.DNS.AndroidPrivateDNS != dnsConfig.AndroidPrivateDNS {
				if err := executor.ReloadDNS(dnsConfig, currentConfig.General.IPv6); err != nil {
					return err
				}
				currentConfig.DNS = dnsConfig
			}
			currentConfig.AndroidPrivateDNS = rawCfg.AndroidPrivateDNS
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
	defer func() {
		if currentConfig != nextConfig {
			nextConfig.CloseMeshCandidates()
		}
	}()
	if isRunning {
		finishReload := tunnel.BeginConfigReload()
		defer finishReload()
	}
	// Bind the mixed listener before publishing routes/providers. A rejected
	// port must not leave the old listener serving the new profile's routes.
	previousAllowLan, previousAddress := listener.AllowLan(), listener.BindAddress()
	previousMixedPort := listener.GetPorts().MixedPort
	restoreMixed := func() error {
		listener.SetAllowLan(previousAllowLan)
		listener.SetBindAddress(previousAddress)
		if isRunning {
			return listener.ReCreateMixed(previousMixedPort, tunnel.Tunnel)
		}
		return nil
	}
	if isRunning {
		listener.SetAllowLan(nextConfig.General.AllowLan)
		listener.SetBindAddress(nextConfig.General.BindAddress)
		if err := listener.ReCreateMixed(nextConfig.General.MixedPort, tunnel.Tunnel); err != nil {
			return errors.Join(err, restoreMixed())
		}
	}
	// Like updateConfig, accept listeners before publishing candidate adapters.
	// A rejected TUN must not displace a running mesh identity/DNS owner.
	restoreListeners := func() error {
		if currentConfig == nil {
			stopListeners()
			return restoreMixed()
		}
		return errors.Join(applyListeners(currentConfig), restoreMixed())
	}
	previousConfig := currentConfig
	meshTransitioned := false
	if err := hub.ApplyConfigWithCommit(nextConfig, previousConfig, func() error {
		if carrierBlocked(nextConfig) {
			if err := setCarriers(previousConfig, false); err != nil {
				return err
			}
		}
		if err := applyListeners(nextConfig); err != nil {
			return err
		}
		meshTransitioned = true
		return setMeshRunning(previousConfig, false)
	}); err != nil {
		err = errors.Join(err, restoreListeners())
		if meshTransitioned {
			err = errors.Join(err, setMeshRunning(previousConfig, meshServiceReady()))
		} else if carrierBlocked(nextConfig) && !listener.GetTunConf().Enable {
			err = errors.Join(err, setCarriers(previousConfig, meshServiceReady()))
		}
		return err
	}
	currentConfig = nextConfig
	currentRawConfig = rawCfg
	patchSelectGroup(params.SelectedMap)
	if err := setMeshRunning(nextConfig, meshServiceReady()); err != nil {
		return err
	}
	debug.FreeOSMemory()
	return nil
}

func UnmarshalJson(data []byte, v any) error {
	decoder := json.NewDecoder(b.NewReader(data))
	decoder.UseNumber()
	err := decoder.Decode(v)
	return err
}
