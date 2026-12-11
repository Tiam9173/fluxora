package common

import "strings"

// lowercaseDomain avoids Unicode case conversion on the common ASCII DNS path.
// Unicode and mixed-case ASCII hosts retain strings.ToLower behavior.
func lowercaseDomain(domain string) string {
	for i := 0; i < len(domain); i++ {
		b := domain[i]
		if b >= 0x80 || b >= 'A' && b <= 'Z' {
			return strings.ToLower(domain)
		}
	}
	return domain
}

func domainSuffixMatches(domain, suffix string) bool {
	if domain == suffix {
		return true
	}
	if len(domain) > len(suffix) {
		start := len(domain) - len(suffix)
		if domain[start-1] == '.' && domain[start:] == suffix {
			return true
		}
	}

	if isASCII(domain) && isASCII(suffix) {
		if len(domain) == len(suffix) {
			return asciiEqualFold(domain, suffix)
		}
		if len(domain) > len(suffix) {
			start := len(domain) - len(suffix)
			return domain[start-1] == '.' && asciiEqualFold(domain[start:], suffix)
		}
		return false
	}

	domain = strings.ToLower(domain)
	return domain == suffix || strings.HasSuffix(domain, "."+suffix)
}

func domainKeywordMatches(domain, keyword string) bool {
	if strings.Contains(domain, keyword) {
		return true
	}
	if isASCII(domain) && isASCII(keyword) {
		if len(keyword) == 0 {
			return true
		}
		for start := 0; start+len(keyword) <= len(domain); start++ {
			if asciiEqualFold(domain[start:start+len(keyword)], keyword) {
				return true
			}
		}
		return false
	}
	return strings.Contains(strings.ToLower(domain), keyword)
}

func isASCII(s string) bool {
	for i := 0; i < len(s); i++ {
		if s[i] >= 0x80 {
			return false
		}
	}
	return true
}

func asciiEqualFold(a, b string) bool {
	if len(a) != len(b) {
		return false
	}
	for i := 0; i < len(a); i++ {
		x, y := a[i], b[i]
		if x >= 'A' && x <= 'Z' {
			x += 'a' - 'A'
		}
		if y >= 'A' && y <= 'Z' {
			y += 'a' - 'A'
		}
		if x != y {
			return false
		}
	}
	return true
}
