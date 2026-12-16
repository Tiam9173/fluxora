//go:build !android

package main

import "github.com/metacubex/mihomo/config"

func meshServiceReady() bool { return isRunning }

func carrierTunnelActive(cfg *config.Config) bool { return cfg.General.Tun.Enable }
