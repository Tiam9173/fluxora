package main

import (
	"context"
	"encoding/json"
	"errors"
	"github.com/metacubex/mihomo/adapter/outbound"
	"github.com/metacubex/mihomo/component/mesh"
	C "github.com/metacubex/mihomo/constant"
	"github.com/metacubex/mihomo/tunnel"
	"time"
)

type meshRequest struct {
	Op       string `json:"op"`
	ID       string `json:"id"`
	Revision string `json:"revision"`
}

func handleMeshControl(data string) string {
	response := mesh.Status{Supported: outbound.TailscaleSupported, State: "disconnected"}
	encode := func() string { b, _ := json.Marshal(response); return string(b) }
	var request meshRequest
	if json.Unmarshal([]byte(data), &request) != nil {
		response.Error = "invalid"
		return encode()
	}
	if request.Op == "capabilities" {
		return encode()
	}
	if request.Op != "status" && request.Op != "start" && request.Op != "login" && request.Op != "logout" && request.Op != "cancel" && request.Op != "forget" {
		response.Error = "invalid"
		return encode()
	}
	// Status polling must not queue behind a long configuration reload. Commands
	// use the same gate and report contention without waking the core.
	if !runLock.TryLock() {
		response.Error = "busy"
		return encode()
	}
	proxy := tunnel.LookupProxy("mesh:" + request.ID)
	if request.Op == "forget" {
		defer runLock.Unlock()
		if proxy != nil {
			response.Error = "inUse"
			return encode()
		}
		if err := mesh.RemoveIdentity(C.Path.HomeDir(), request.ID); err != nil {
			response.Error = "unavailable"
		}
		return encode()
	}
	if proxy == nil {
		runLock.Unlock()
		response.ID = request.ID
		response.Error = "notBound"
		return encode()
	}
	node, ok := proxy.Adapter().(mesh.Managed)
	if !ok || node.MeshID() != request.ID {
		runLock.Unlock()
		response.Error = "invalid"
		return encode()
	}
	response.ID, response.Revision = request.ID, node.MeshRevision()
	if request.Op != "status" && (!meshServiceReady() || request.Revision != node.MeshRevision()) {
		if !meshServiceReady() {
			response.Error = "serviceStopped"
		} else {
			response.Error = "stale"
		}
		runLock.Unlock()
		return encode()
	}
	if request.Op == "start" || request.Op == "login" {
		if err := node.SetMeshRunning(context.Background(), true); err != nil {
			runLock.Unlock()
			response.Error = "closing"
			return encode()
		}
	}
	runLock.Unlock()
	deadline := 25 * time.Second
	if request.Op == "status" {
		deadline = 3 * time.Second
	}
	if request.Op == "cancel" {
		deadline = 8 * time.Second
	}
	ctx, cancel := context.WithTimeout(context.Background(), deadline)
	defer cancel()
	var state mesh.Status
	var err error
	if request.Op == "cancel" {
		err = node.SetMeshRunning(ctx, false)
	} else {
		state, err = node.MeshCommand(ctx, request.Op)
	}
	if ctx.Err() != nil {
		err = errors.Join(err, ctx.Err())
	}
	if request.Op == "logout" || (request.Op != "status" && (ctx.Err() != nil || errors.Is(err, context.DeadlineExceeded))) {
		closeCtx, finish := context.WithTimeout(context.Background(), 8*time.Second)
		err = errors.Join(err, node.SetMeshRunning(closeCtx, false))
		finish()
	}
	if !runLock.TryLock() {
		response.Error = "busy"
		return encode()
	}
	defer runLock.Unlock()
	if tunnel.LookupProxy("mesh:"+request.ID) != proxy {
		response.Error = "stale"
		return encode()
	}
	if err != nil {
		response.State = "failed"
		if errors.Is(err, context.DeadlineExceeded) {
			response.Error = "timeout"
		} else if errors.Is(err, context.Canceled) {
			response.Error = "cancelled"
		} else {
			response.Error = "unavailable"
		}
		return encode()
	}
	state.ID, state.Revision, state.Supported = request.ID, node.MeshRevision(), outbound.TailscaleSupported
	if request.Op == "cancel" {
		state.State = "disconnected"
	}
	response = state
	return encode()
}
