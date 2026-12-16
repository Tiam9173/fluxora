// Package carrier runs only the bundled Aether standalone transports.
// A subscription never supplies a command, path, listener or environment.
package carrier

import (
	"errors"
	"strings"
	"unicode"

	"github.com/metacubex/mihomo/component/mesh"
	C "github.com/metacubex/mihomo/constant"
)

type Options struct {
	kind, region, mode, bridges, relays, identityID string
}

func Parse(m map[string]any) (Options, error) {
	var o Options
	name, _ := m["name"].(string)
	if strings.TrimSpace(name) == "" || strings.IndexFunc(name, unicode.IsControl) >= 0 {
		return o, errors.New("invalid carrier name")
	}
	o.kind, _ = m["type"].(string)
	if o.kind != "tor" && o.kind != "psiphon" && o.kind != "aether-wg" {
		return o, errors.New("unknown carrier type")
	}
	if o.kind == "aether-wg" {
		o.identityID, _ = m["fluxora-id"].(string)
		if _, err := mesh.IdentityPath(C.Path.HomeDir(), o.identityID); err != nil {
			return o, errors.New("invalid Aether WireGuard identity")
		}
	}
	o.bridges, o.relays, o.mode = "auto", "auto", "auto"
	for key, raw := range m {
		value, ok := raw.(string)
		if !ok {
			return o, errors.New("carrier options must be strings")
		}
		switch {
		case key == "name" || key == "type":
		case o.kind == "aether-wg" && key == "fluxora-id":
		case o.kind == "psiphon" && key == "region":
			if value != "" && (len(value) != 2 || value[0] < 'A' || value[0] > 'Z' || value[1] < 'A' || value[1] > 'Z') {
				return o, errors.New("invalid Psiphon region")
			}
			o.region = value
		case o.kind == "psiphon" && key == "mode" && (value == "auto" || value == "cdn" || value == "direct"):
			o.mode = value
		case o.kind == "tor" && key == "bridges" && (value == "auto" || value == "first" || value == "never"):
			o.bridges = value
		case o.kind == "tor" && key == "relays" && (value == "auto" || value == "only" || value == "off"):
			o.relays = value
		default:
			return o, errors.New("unsupported carrier option")
		}
	}
	return o, nil
}

func (o Options) args() []string {
	args := []string{"--bind", "127.0.0.1:0"}
	if o.kind == "aether-wg" {
		// Aether prompts when these choices are unset. Managed child processes
		// have no interactive terminal, so pin its deterministic IPv4 scan mode.
		args = append(args, "--wg", "--balanced", "-4")
	} else if o.kind == "tor" {
		args = append(args, "--tor-only", "--tor-relays", o.relays)
		switch o.bridges {
		case "first":
			args = append(args, "--tor-bridges")
		case "never":
			args = append(args, "--no-tor-bridges")
		}
	} else {
		args = append(args, "--psiphon-only", "--psiphon-mode", o.mode)
		if o.region != "" {
			args = append(args, "--psiphon-region", o.region)
		}
	}
	return args
}
