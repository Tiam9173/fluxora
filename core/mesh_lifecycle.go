package main

import (
	"context"
	"errors"
	"time"

	"github.com/metacubex/mihomo/component/mesh"
	"github.com/metacubex/mihomo/config"
)

// Caller holds runLock. This gate follows the existing service state and does
// not start a runtime until the user selects it or explicitly requests login.
func setMeshRunning(cfg *config.Config, running bool) error {
	if cfg == nil {
		return nil
	}
	ctx, cancel := context.WithTimeout(context.Background(), 8*time.Second)
	defer cancel()
	var result error
	for _, p := range cfg.Proxies {
		if node, ok := p.Adapter().(mesh.Managed); ok && node.MeshID() != "" {
			result = errors.Join(result, node.SetMeshRunning(ctx, running))
		}
	}
	return result
}
