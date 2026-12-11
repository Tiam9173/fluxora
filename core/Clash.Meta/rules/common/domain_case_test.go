package common

import (
	"testing"

	C "github.com/metacubex/mihomo/constant"
)

func TestDomainRulesMatchCaseInsensitively(t *testing.T) {
	metadata := &C.Metadata{Host: "WWW.Example.COM"}
	cases := []struct {
		name  string
		match func() bool
	}{
		{name: "domain", match: func() bool {
			matched, _ := NewDomain("www.example.com", "DIRECT").Match(metadata, C.RuleMatchHelper{})
			return matched
		}},
		{name: "keyword", match: func() bool {
			matched, _ := NewDomainKeyword("example", "DIRECT").Match(metadata, C.RuleMatchHelper{})
			return matched
		}},
		{name: "suffix", match: func() bool {
			matched, _ := NewDomainSuffix("example.com", "DIRECT").Match(metadata, C.RuleMatchHelper{})
			return matched
		}},
		{name: "wildcard", match: func() bool {
			rule, err := NewDomainWildcard("*.example.com", "DIRECT")
			if err != nil {
				return false
			}
			matched, _ := rule.Match(metadata, C.RuleMatchHelper{})
			return matched
		}},
	}

	for _, tc := range cases {
		t.Run(tc.name, func(t *testing.T) {
			if !tc.match() {
				t.Fatalf("rule did not match mixed-case host %q", metadata.Host)
			}
		})
	}
}

func TestDomainRulesPreserveUnicodeCaseMapping(t *testing.T) {
	metadata := &C.Metadata{Host: "WWW.K.Example"}
	domain, _ := NewDomain("www.k.example", "DIRECT").Match(metadata, C.RuleMatchHelper{})
	keyword, _ := NewDomainKeyword("k.example", "DIRECT").Match(metadata, C.RuleMatchHelper{})
	suffix, _ := NewDomainSuffix("k.example", "DIRECT").Match(metadata, C.RuleMatchHelper{})
	wildcardRule, err := NewDomainWildcard("*.k.example", "DIRECT")
	if err != nil {
		t.Fatal(err)
	}
	wildcardMatch, _ := wildcardRule.Match(metadata, C.RuleMatchHelper{})
	if !domain || !keyword || !suffix || !wildcardMatch {
		t.Fatalf("Unicode case mapping mismatch: domain=%v keyword=%v suffix=%v wildcard=%v", domain, keyword, suffix, wildcardMatch)
	}
}

func TestSimpleDomainMatchersDoNotAllocateForMixedCaseHosts(t *testing.T) {
	metadata := &C.Metadata{Host: "WWW.Example.COM"}
	helper := C.RuleMatchHelper{}
	domainRule := NewDomain("www.example.com", "DIRECT")
	keywordRule := NewDomainKeyword("example", "DIRECT")
	suffixRule := NewDomainSuffix("example.com", "DIRECT")
	tests := []struct {
		name  string
		match func() bool
	}{
		{name: "domain", match: func() bool { matched, _ := domainRule.Match(metadata, helper); return matched }},
		{name: "keyword", match: func() bool { matched, _ := keywordRule.Match(metadata, helper); return matched }},
		{name: "suffix", match: func() bool { matched, _ := suffixRule.Match(metadata, helper); return matched }},
	}
	for _, tc := range tests {
		t.Run(tc.name, func(t *testing.T) {
			if allocs := testing.AllocsPerRun(1000, func() {
				if !tc.match() {
					t.Fatal("rule did not match")
				}
			}); allocs != 0 {
				t.Fatalf("mixed-case match allocated %.2f objects per call", allocs)
			}
		})
	}
}

func BenchmarkDomainSuffixMatch(b *testing.B) {
	for _, tc := range []struct {
		name string
		host string
	}{
		{name: "lowercase", host: "www.example.com"},
		{name: "mixed-case", host: "WWW.Example.COM"},
	} {
		b.Run(tc.name, func(b *testing.B) {
			rule := NewDomainSuffix("example.com", "DIRECT")
			metadata := &C.Metadata{Host: tc.host}
			helper := C.RuleMatchHelper{}
			b.ReportAllocs()
			b.ResetTimer()
			for i := 0; i < b.N; i++ {
				rule.Match(metadata, helper)
			}
		})
	}
}

func TestDomainRegexPreservesExplicitCaseSensitiveGroup(t *testing.T) {
	rule, err := NewDomainRegex(`^(?-i:WWW)\.example\.com$`, "DIRECT")
	if err != nil {
		t.Fatal(err)
	}
	for _, tc := range []struct {
		host string
		want bool
	}{
		{"WWW.example.com", true},
		{"www.example.com", false},
	} {
		got, _ := rule.Match(&C.Metadata{Host: tc.host}, C.RuleMatchHelper{})
		if got != tc.want {
			t.Fatalf("regex match %q = %v, want %v", tc.host, got, tc.want)
		}
	}
}
