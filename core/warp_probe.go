package main

import (
	"context"
	"encoding/json"
	"errors"
	"fmt"
	"io"
	"strings"
	"time"

	"github.com/metacubex/http"
	"github.com/metacubex/mihomo/adapter"
	"github.com/metacubex/mihomo/component/ca"
	"github.com/metacubex/mihomo/component/proxydialer"
	C "github.com/metacubex/mihomo/constant"
	"github.com/metacubex/mihomo/tunnel"
)

var warpProbeSlots = make(chan struct{}, 4)

type warpProbeParams struct {
	Proxy     map[string]any `json:"proxy"`
	Name      string         `json:"name"`
	ProbeOnly bool           `json:"probeOnly"`
}

type warpProbeResult struct {
	Trace        string `json:"trace"`
	LatencyMs    int64  `json:"latencyMs"`
	GoogleOK     bool   `json:"googleOk"`
	GoogleStatus string `json:"googleStatus"`
	Error        string `json:"error,omitempty"`
}

func warpProbeRequestFailure(ctx context.Context, stage string, err error) error {
	switch {
	case errors.Is(err, context.Canceled) || errors.Is(ctx.Err(), context.Canceled):
		return fmt.Errorf("%s canceled", stage)
	case errors.Is(err, context.DeadlineExceeded) || errors.Is(ctx.Err(), context.DeadlineExceeded):
		return fmt.Errorf("%s timed out", stage)
	default:
		// The underlying transport error can contain endpoint details; return
		// only the failed phase so diagnostics stay useful and credential-free.
		return fmt.Errorf("%s request failed", stage)
	}
}

func warpProbeClient(dialer C.Dialer) (*http.Client, func(), error) {
	tlsConfig, err := ca.GetTLSConfig(ca.Option{})
	if err != nil {
		return nil, nil, err
	}
	transport := &http.Transport{DialContext: dialer.DialContext, TLSClientConfig: tlsConfig,
		DisableKeepAlives: true, TLSHandshakeTimeout: 5 * time.Second}
	return &http.Client{Transport: transport, CheckRedirect: func(*http.Request, []*http.Request) error { return http.ErrUseLastResponse }},
		transport.CloseIdleConnections, nil
}

func readWarpProbe(ctx context.Context, client *http.Client, url string) (int, string, string, error) {
	req, err := http.NewRequestWithContext(ctx, http.MethodGet, url, nil)
	if err != nil {
		return 0, "", "", err
	}
	resp, err := client.Do(req)
	if err != nil {
		return 0, "", "", err
	}
	defer resp.Body.Close()
	body, err := io.ReadAll(io.LimitReader(resp.Body, 16*1024+1))
	if err != nil {
		return 0, "", "", err
	}
	if len(body) > 16*1024 {
		return 0, "", "", errors.New("WARP probe response too large")
	}
	return resp.StatusCode, string(body), resp.Header.Get("Location"), nil
}

func probeWarp(ctx context.Context, params warpProbeParams) (warpProbeResult, error) {
	var proxy C.Proxy
	if params.Proxy != nil {
		if params.Proxy["type"] != "wireguard" {
			return warpProbeResult{}, errors.New("WARP probe requires WireGuard")
		}
		var err error
		proxy, err = adapter.ParseProxy(params.Proxy)
		if err != nil {
			return warpProbeResult{}, errors.New("invalid WARP configuration")
		}
		// Candidate probes own a temporary outbound and never alter the active selection.
		defer proxy.Close()
	} else {
		proxy = tunnel.Proxies()[params.Name]
		if proxy == nil || proxy.Type() != C.WireGuard {
			return warpProbeResult{}, errors.New("WARP outbound is not running")
		}
	}
	client, closeClient, err := warpProbeClient(proxydialer.New(proxy, false))
	if err != nil {
		return warpProbeResult{}, err
	}
	defer closeClient()
	start := time.Now()
	status, trace, _, err := readWarpProbe(ctx, client, "https://www.cloudflare.com/cdn-cgi/trace")
	if err != nil {
		return warpProbeResult{}, warpProbeRequestFailure(ctx, "WARP trace", err)
	}
	if status != http.StatusOK {
		return warpProbeResult{}, fmt.Errorf("WARP trace HTTP %d", status)
	}
	result := warpProbeResult{Trace: trace, LatencyMs: time.Since(start).Milliseconds(), GoogleStatus: "未测试"}
	if params.ProbeOnly {
		return result, nil
	}
	status, _, location, err := readWarpProbe(ctx, client, "https://www.google.com/generate_204")
	switch {
	case err != nil:
		result.GoogleStatus = warpProbeRequestFailure(ctx, "Google connectivity check", err).Error()
	case status == http.StatusNoContent:
		result.GoogleOK = true
		result.GoogleStatus = "连接正常"
	case status >= 300 && status < 400:
		result.GoogleStatus = "Google 返回重定向"
		if strings.Contains(location, ".hk") || strings.Contains(location, ".cn") {
			result.GoogleStatus = "Google 返回区域重定向"
		}
	default:
		result.GoogleStatus = fmt.Sprintf("Google HTTP %d", status)
	}
	return result, nil
}

func handleProbeWarp(data string) string {
	result := warpProbeResult{}
	select {
	case warpProbeSlots <- struct{}{}:
		defer func() { <-warpProbeSlots }()
		var params warpProbeParams
		if err := json.Unmarshal([]byte(data), &params); err != nil {
			result.Error = "invalid WARP probe"
			break
		}
		timeout := 15 * time.Second
		if params.ProbeOnly {
			timeout = 6 * time.Second
		}
		ctx, cancel := context.WithTimeout(context.Background(), timeout)
		defer cancel()
		var err error
		result, err = probeWarp(ctx, params)
		if err != nil {
			result.Error = err.Error()
		}
	default:
		result.Error = "WARP probe is busy"
	}
	encoded, _ := json.Marshal(result)
	return string(encoded)
}
