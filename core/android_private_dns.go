package main

import (
	"errors"
	"net/netip"
	"regexp"
	"strings"

	"github.com/metacubex/mihomo/common/orderedmap"
	"github.com/metacubex/mihomo/config"
	C "github.com/metacubex/mihomo/constant"
	"github.com/metacubex/mihomo/hub/executor"
	"github.com/metacubex/mihomo/tunnel"
)

var privateDNSLabel = regexp.MustCompile(`^[a-z0-9](?:[a-z0-9-]{0,61}[a-z0-9])?$`)

func canonicalPrivateDNSHost(value string) (string, error) {
	host := strings.TrimSuffix(strings.ToLower(strings.TrimSpace(value)), ".")
	if strings.TrimSpace(value) == "" {
		return "", nil // Android automatic/off: restore the compiled source DNS.
	}
	_, ipErr := netip.ParseAddr(host)
	if len(host) > 253 || !strings.Contains(host, ".") || ipErr == nil {
		return "", errors.New("invalid Android Private DNS hostname")
	}
	for _, label := range strings.Split(host, ".") {
		if !privateDNSLabel.MatchString(label) {
			return "", errors.New("invalid Android Private DNS hostname")
		}
	}
	return host, nil
}

// Work on a value copy. Invalid input must not damage the accepted runtime or
// the source snapshot used when the user returns to automatic/off mode.
func withAndroidPrivateDNS(raw *config.RawConfig, value string) (*config.RawConfig, error) {
	host, err := canonicalPrivateDNSHost(value)
	if err != nil {
		return nil, err
	}
	if raw == nil || raw.AndroidPrivateDNS == nil {
		return nil, errors.New("Android DNS source snapshot unavailable; reload the profile")
	}
	next := *raw
	source := *raw.AndroidPrivateDNS
	source.ServerName = host
	next.AndroidPrivateDNS = &source
	next.DNS = source.DNS
	next.Rule = append(source.Rules[:0:0], source.Rules...)
	if host == "" {
		return &next, nil
	}
	primary := []string{"tls://" + host + ":853#DIRECT"}
	policy := orderedmap.New[string, any]()
	policy.Set(host, []string{"system"})
	next.DNS.Enable = true
	next.DNS.NameServer = primary
	next.DNS.Fallback = nil
	next.DNS.FallbackFilter = config.RawFallbackFilter{}
	next.DNS.FallbackLazyQuery = false
	next.DNS.RespectRules = false
	next.DNS.DefaultNameserver = []string{"system"}
	next.DNS.NameServerPolicy = policy
	next.DNS.ProxyServerNameserver = primary
	next.DNS.ProxyServerNameserverPolicy = policy
	next.DNS.DirectNameServer = primary
	next.DNS.DirectNameServerFollowPolicy = true
	if next.DNS.EnhancedMode == C.DNSFakeIP {
		next.DNS.FakeIPFilterBypass = append(next.DNS.FakeIPFilterBypass[:0:0], next.DNS.FakeIPFilterBypass...)
		hasHost := false
		for _, entry := range next.DNS.FakeIPFilterBypass {
			if entry == host {
				hasHost = true
				break
			}
		}
		if !hasHost {
			next.DNS.FakeIPFilterBypass = append(next.DNS.FakeIPFilterBypass, host)
		}
	}
	rule := "AND,((DOMAIN," + host + "),(NETWORK,TCP),(DST-PORT,853)),DIRECT"
	rules := make([]string, 0, len(next.Rule)+1)
	rules = append(rules, rule)
	for _, v := range next.Rule {
		if v != rule {
			rules = append(rules, v)
		}
	}
	next.Rule = rules
	return &next, nil
}

func updateAndroidPrivateDNS(value string) error {
	runLock.Lock()
	defer runLock.Unlock()
	// Network notifications also arrive before setup and after a user stop.
	// This operation never starts proxy listeners or VPN; it only updates DNS
	// and the rule table in an already configured core.
	if currentConfig == nil {
		return nil
	}
	host, err := canonicalPrivateDNSHost(value)
	if err != nil {
		return err
	}
	raw := currentRawConfig
	if raw == nil {
		if currentConfig.AndroidPrivateDNS == nil || currentConfig.General == nil {
			return errors.New("Android DNS source snapshot unavailable; reload the profile")
		}
		raw = config.DefaultRawConfig()
		raw.AndroidPrivateDNS = currentConfig.AndroidPrivateDNS
		raw.IPv6 = currentConfig.General.IPv6
		if currentConfig.Profile != nil {
			raw.Profile.StoreFakeIP = currentConfig.Profile.StoreFakeIP
		}
	}
	if raw.AndroidPrivateDNS != nil && raw.AndroidPrivateDNS.ServerName == host {
		return nil
	}
	next, err := withAndroidPrivateDNS(raw, host)
	if err != nil {
		return err
	}
	dnsConfig, err := config.ParseDNS(next, currentConfig.RuleProviders)
	if err != nil {
		return err
	}
	rules, err := config.ParseRuntimeRules(next.Rule, currentConfig)
	if err != nil {
		return err
	}
	// All validation precedes publication. Keep proxies, providers and selected
	// nodes intact; DNS pools/caches are replaced by the existing reload path.
	finishReload := tunnel.BeginConfigReload()
	defer finishReload()
	if err := executor.ReloadDNS(dnsConfig, currentConfig.General.IPv6); err != nil {
		return err
	}
	tunnel.UpdateRules(rules, currentConfig.SubRules, currentConfig.RuleProviders)
	currentConfig.DNS = dnsConfig
	currentConfig.Rules = rules
	currentConfig.AndroidPrivateDNS = next.AndroidPrivateDNS
	// Do not make an invalidated reuse cache valid with a DNS-only snapshot:
	// a later full apply must still restore the user's other runtime settings.
	if currentRawConfig != nil {
		currentRawConfig = next
	}
	return nil
}
