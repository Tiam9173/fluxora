package dns

import (
	"context"
	"errors"
	"net"
	"net/url"
	"strconv"
	"strings"

	"github.com/metacubex/mihomo/component/resolver"
	D "github.com/miekg/dns"
)

var ErrDiagnosticServer = errors.New("invalid query server")

// ParseDiagnosticServer accepts one explicit resolver, without configuration
// fragments, credentials or transport overrides. It never changes the profile.
func ParseDiagnosticServer(server string) (NameServer, error) {
	server = strings.TrimSpace(server)
	if server == "" || len(server) > 2048 || strings.ContainsAny(server, "\r\n\t ") {
		return NameServer{}, ErrDiagnosticServer
	}
	if ip := net.ParseIP(server); ip != nil && strings.Contains(server, ":") {
		server = "[" + server + "]"
	}
	if !strings.Contains(server, "://") {
		server = "udp://" + server
	}
	u, err := url.Parse(server)
	if err != nil || u.Hostname() == "" || u.User != nil || u.RawQuery != "" || u.ForceQuery || u.Fragment != "" {
		return NameServer{}, ErrDiagnosticServer
	}
	switch u.Scheme {
	case "udp", "tcp", "tls", "quic":
		if u.Path != "" {
			return NameServer{}, ErrDiagnosticServer
		}
	case "https":
	default:
		return NameServer{}, ErrDiagnosticServer
	}
	if port := u.Port(); port != "" {
		n, err := strconv.Atoi(port)
		if err != nil || n < 1 || n > 65535 {
			return NameServer{}, ErrDiagnosticServer
		}
	}
	if ParseNameServer == nil {
		return NameServer{}, ErrDiagnosticServer
	}
	servers, err := ParseNameServer([]string{u.String()})
	if err != nil || len(servers) != 1 {
		return NameServer{}, ErrDiagnosticServer
	}
	return servers[0], nil
}

// ExchangeDiagnostic reuses core transports, but has no cache, retry-after-
// cancellation or persistent connections beyond this explicit lookup.
func ExchangeDiagnostic(ctx context.Context, msg *D.Msg, server NameServer) (*D.Msg, error) {
	if err := ctx.Err(); err != nil {
		return nil, err
	}
	client := transform([]NameServer{server}, resolver.SystemResolver)[0]
	defer client.ResetConnection()
	return client.ExchangeContext(ctx, msg)
}
