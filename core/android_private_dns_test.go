package main

import (
	"os"
	"path/filepath"
	"reflect"
	"testing"

	"github.com/metacubex/mihomo/component/resolver"
	"github.com/metacubex/mihomo/config"
	C "github.com/metacubex/mihomo/constant"
	"github.com/metacubex/mihomo/hub/executor"
	"github.com/metacubex/mihomo/tunnel"
)

func privateDNSFixture(t *testing.T) *config.RawConfig {
	t.Helper()
	previousHome := C.Path.HomeDir()
	C.SetHomeDir(t.TempDir())
	t.Cleanup(func() { C.SetHomeDir(previousHome) })
	raw, err := config.UnmarshalRawConfig([]byte(`
profile: {store-selected: false}
rules: ['MATCH,DIRECT']
dns: {enable: true, enhanced-mode: fake-ip, nameserver: ['192.0.2.53']}
fluxora-android-private-dns:
  server-name: ''
  dns:
    enable: true
    enhanced-mode: fake-ip
    nameserver: ['192.0.2.53']
    fallback: ['198.51.100.53']
    fallback-filter: {geoip: false}
    nameserver-policy: {'+.example': ['192.0.2.54']}
    proxy-server-nameserver: ['192.0.2.55']
    direct-nameserver: ['192.0.2.56']
  rules: ['MATCH,DIRECT']
`))
	if err != nil {
		t.Fatal(err)
	}
	return raw
}

func TestAndroidPrivateDNSOverlayRestoresSourceWithoutMutatingIt(t *testing.T) {
	raw := privateDNSFixture(t)
	first, err := withAndroidPrivateDNS(raw, "Private.Example.")
	if err != nil {
		t.Fatal(err)
	}
	if first.AndroidPrivateDNS.ServerName != "private.example" ||
		len(first.DNS.Fallback) != 0 || first.DNS.NameServerPolicy.Len() != 1 ||
		first.DNS.DefaultNameserver[0] != "system" || first.DNS.RespectRules ||
		first.DNS.NameServer[0] != "tls://private.example:853#DIRECT" ||
		!reflect.DeepEqual(first.DNS.NameServer, first.DNS.ProxyServerNameserver) ||
		!reflect.DeepEqual(first.DNS.NameServer, first.DNS.DirectNameServer) ||
		!reflect.DeepEqual(first.Rule, []string{
			"AND,((DOMAIN,private.example),(NETWORK,TCP),(DST-PORT,853)),DIRECT",
			"MATCH,DIRECT",
		}) {
		t.Fatalf("strict overlay is incomplete: %+v", first.DNS)
	}
	second, err := withAndroidPrivateDNS(first, "next.example")
	if err != nil {
		t.Fatal(err)
	}
	if !reflect.DeepEqual(second.Rule, []string{
		"AND,((DOMAIN,next.example),(NETWORK,TCP),(DST-PORT,853)),DIRECT",
		"MATCH,DIRECT",
	}) ||
		len(second.DNS.FakeIPFilterBypass) != 1 ||
		second.DNS.FakeIPFilterBypass[0] != "next.example" {
		t.Fatal("previous provider leaked into the next overlay")
	}
	restored, err := withAndroidPrivateDNS(second, "")
	if err != nil {
		t.Fatal(err)
	}
	if !reflect.DeepEqual(restored.DNS, raw.AndroidPrivateDNS.DNS) || !reflect.DeepEqual(restored.Rule, raw.Rule) {
		t.Fatal("off/automatic mode did not restore original compiled DNS and rules")
	}
	if raw.AndroidPrivateDNS.ServerName != "" || raw.AndroidPrivateDNS.DNS.NameServer[0] != "192.0.2.53" {
		t.Fatal("source snapshot was mutated")
	}
	if first.DNS.FakeIPRange == "" {
		t.Fatal("nested source lost core DNS defaults")
	}
}

func TestAndroidPrivateDNSRejectsInvalidHost(t *testing.T) {
	for _, value := range []string{"..", "a..example", "-a.example", "a-.example", "host.example..", "192.0.2.1", "host.example#skip-cert-verify=true"} {
		if _, err := withAndroidPrivateDNS(privateDNSFixture(t), value); err == nil {
			t.Fatalf("accepted %q", value)
		}
	}
}

func TestAndroidPrivateDNSRuntimeKeepsProxyStateAndRollsBackFailure(t *testing.T) {
	previous, previousRaw := currentConfig, currentRawConfig
	raw := privateDNSFixture(t)
	raw.DNS = raw.AndroidPrivateDNS.DNS
	parsed, err := config.ParseRawConfig(raw)
	if err != nil {
		t.Fatal(err)
	}
	currentConfig, currentRawConfig = parsed, raw
	t.Cleanup(func() {
		var dns config.DNS
		if previous != nil && previous.DNS != nil {
			dns = *previous.DNS
		}
		executor.ReloadDNS(&dns, false)
		currentConfig, currentRawConfig = previous, previousRaw
		if previous != nil {
			tunnel.UpdateRules(previous.Rules, previous.SubRules, previous.RuleProviders)
		}
	})
	proxies, providers := currentConfig.Proxies, currentConfig.Providers
	if err := updateAndroidPrivateDNS("private.example"); err != nil {
		t.Fatal(err)
	}
	accepted, acceptedResolver := currentRawConfig, resolver.DefaultResolver
	if !resolver.AndroidPrivateDNS.Load() {
		t.Fatal("adapter DNS restriction was not published")
	}
	if currentConfig.DNS.AndroidPrivateDNSHost != "private.example" {
		t.Fatal("DoT validation route did not receive the strict provider")
	}
	if err := updateAndroidPrivateDNS("private.example"); err != nil {
		t.Fatal(err)
	}
	if resolver.DefaultResolver != acceptedResolver {
		t.Fatal("duplicate notification reloaded DNS")
	}
	if err := updateAndroidPrivateDNS("bad..example"); err == nil {
		t.Fatal("expected invalid host failure")
	}
	if currentRawConfig != accepted || resolver.DefaultResolver != acceptedResolver {
		t.Fatal("failure damaged live DNS")
	}
	originalRules := accepted.AndroidPrivateDNS.Rules
	accepted.AndroidPrivateDNS.Rules = []string{"MATCH,MISSING_PROXY"}
	if err := updateAndroidPrivateDNS("next.example"); err == nil {
		t.Fatal("invalid rules were published")
	}
	if currentRawConfig != accepted || resolver.DefaultResolver != acceptedResolver {
		t.Fatal("rule validation failure damaged live DNS")
	}
	accepted.AndroidPrivateDNS.Rules = originalRules
	if !reflect.DeepEqual(proxies, currentConfig.Proxies) || !reflect.DeepEqual(providers, currentConfig.Providers) {
		t.Fatal("DNS refresh replaced proxies/providers")
	}
	if err := updateAndroidPrivateDNS(""); err != nil {
		t.Fatal(err)
	}
	if !reflect.DeepEqual(currentRawConfig.DNS, raw.AndroidPrivateDNS.DNS) {
		t.Fatal("failed to restore source")
	}
	if resolver.AndroidPrivateDNS.Load() {
		t.Fatal("adapter DNS restriction was not restored")
	}
	if currentConfig.DNS.AndroidPrivateDNSHost != "" {
		t.Fatal("DoT validation route retained the old provider")
	}
	if isRunning {
		t.Fatal("DNS refresh started listeners")
	}
}

func TestAndroidPrivateDNSNotificationBeforeSetupDoesNotStartCore(t *testing.T) {
	previous, previousRaw := currentConfig, currentRawConfig
	currentConfig, currentRawConfig = nil, nil
	t.Cleanup(func() { currentConfig, currentRawConfig = previous, previousRaw })
	if err := updateAndroidPrivateDNS("private.example"); err != nil {
		t.Fatal(err)
	}
	if currentConfig != nil || currentRawConfig != nil || isRunning {
		t.Fatal("notification started Core")
	}
}

func BenchmarkAndroidPrivateDNSUnchangedNotification(b *testing.B) {
	previous, previousRaw := currentConfig, currentRawConfig
	currentConfig = &config.Config{}
	currentRawConfig = &config.RawConfig{AndroidPrivateDNS: &config.RawAndroidPrivateDNS{ServerName: "private.example"}}
	b.Cleanup(func() { currentConfig, currentRawConfig = previous, previousRaw })
	b.ReportAllocs()
	for b.Loop() {
		if err := updateAndroidPrivateDNS("private.example"); err != nil {
			b.Fatal(err)
		}
	}
}

func TestAndroidPrivateDNSFlutterConfigParity(t *testing.T) {
	dir := os.Getenv("FLUXORA_PRIVATE_DNS_FIXTURES")
	if dir == "" {
		t.Skip("set FLUXORA_PRIVATE_DNS_FIXTURES to Flutter-generated fixtures")
	}
	buf, err := os.ReadFile(filepath.Join(dir, "strict.json"))
	if err != nil {
		t.Fatal(err)
	}
	raw, err := config.UnmarshalRawConfig(buf)
	if err != nil {
		t.Fatal(err)
	}
	next, err := withAndroidPrivateDNS(raw, "private.example")
	if err != nil {
		t.Fatal(err)
	}
	// Parsing is the actual Core X configuration contract, including defaults.
	want, err := config.ParseDNS(raw, nil)
	if err != nil {
		t.Fatal(err)
	}
	got, err := config.ParseDNS(next, nil)
	if err != nil {
		t.Fatal(err)
	}
	if !reflect.DeepEqual(want, got) || !reflect.DeepEqual(raw.Rule, next.Rule) {
		t.Fatalf("Flutter and service overlays disagree: want=%+v got=%+v", want, got)
	}
	if next.DNS.EnhancedMode != C.DNSFakeIP {
		t.Fatal("overlay changed DNS mode")
	}
}
