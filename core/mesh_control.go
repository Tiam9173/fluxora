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
	Op            string `json:"op"`
	ID            string `json:"id"`
	Revision      string `json:"revision"`
	Credential    string `json:"credential,omitempty"`
	CredentialRef string `json:"credentialRef,omitempty"`
	Protocol      string `json:"protocol,omitempty"`
}

func handleMeshControl(data string) string {
	response := mesh.Status{Supported: outbound.TailscaleSupported, State: "disconnected"}
	encode := func() string { b, _ := json.Marshal(response); return string(b) }
	var request meshRequest
	if json.Unmarshal([]byte(data), &request) != nil || len(request.Credential) > 16384 ||
		(request.Credential != "" && request.Op != "start" && request.Op != "login") {
		response.Error = "invalid"
		return encode()
	}
	if request.Op == "capabilities" {
		if outbound.TailscaleSupported {
			response.Protocols = append(response.Protocols, "tailscale")
		}
		if outbound.EasyTierSupported {
			response.Protocols = append(response.Protocols, "easytier")
		}
		if outbound.ZeroTierSupported {
			response.Protocols = append(response.Protocols, "zerotier")
		}
		return encode()
	}
	if request.Op != "status" && request.Op != "start" && request.Op != "login" && request.Op != "logout" && request.Op != "cancel" && request.Op != "forget" && request.Op != "forgetCarrier" {
		response.Error = "invalid"
		return encode()
	}
	// Status polling must not queue behind a long configuration reload. Commands
	// use the same gate and report contention without waking the core.
	if !runLock.TryLock() {
		response.Error = "busy"
		return encode()
	}
	if request.Op == "forgetCarrier" {
		defer runLock.Unlock()
		if request.Revision != "" || request.CredentialRef != "" ||
			request.Protocol != "" || request.Credential != "" {
			response.Error = "invalid"
			return encode()
		}
		if tunnel.HasCarrierIdentity(request.ID) {
			response.Error = "inUse"
			return encode()
		}
		if err := mesh.RemoveIdentity(C.Path.HomeDir(), request.ID); err != nil {
			response.Error = "unavailable"
			return encode()
		}
		response.ID = request.ID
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
	response.Protocol = "tailscale"
	if proxy.Type() == C.EasyTier || proxy.Type() == C.ZeroTier {
		if proxy.Type() == C.ZeroTier {
			response.Protocol, response.Supported = "zerotier", outbound.ZeroTierSupported
		} else {
			response.Protocol, response.Supported = "easytier", outbound.EasyTierSupported
		}
		if request.Op == "login" || request.Op == "logout" {
			runLock.Unlock()
			response.Error = "unsupported"
			return encode()
		}
	}
	if request.Protocol != "" && request.Protocol != response.Protocol {
		runLock.Unlock()
		response.Error = "stale"
		return encode()
	}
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
		var ref string
		if owner, ok := node.(interface{ MeshCredentialRef() string }); ok {
			ref = owner.MeshCredentialRef()
		}
		if request.CredentialRef != ref || (request.Credential != "" && (!mesh.ValidCredentialRef(ref) || request.Protocol == "")) {
			runLock.Unlock()
			response.Error = "stale"
			return encode()
		}
		if ref != "" && request.Credential == "" {
			runLock.Unlock()
			response.Error = "credential"
			return encode()
		}
		if proxy.Type() == C.ZeroTier && !zeroTierFrontReady(proxy.ProxyInfo().DialerProxy) {
			runLock.Unlock()
			response.Error = "notBound"
			return encode()
		}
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
	if request.Credential != "" {
		ctx = mesh.WithCredential(ctx, request.Credential)
	}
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
		} else if errors.Is(err, mesh.ErrCredential) {
			response.Error = "credential"
		} else {
			response.Error = "unavailable"
		}
		return encode()
	}
	state.ID, state.Revision, state.Supported = request.ID, node.MeshRevision(), response.Supported
	if response.Protocol != "" {
		state.Protocol = response.Protocol
	}
	if request.Op == "cancel" {
		state.State = "disconnected"
	}
	response = state
	return encode()
}

// A manual selector can lose its selected provider node on refresh. Never
// start a joining runtime on an empty selector or a TCP-only front.
func zeroTierFrontReady(name string) bool {
	if name == "" {
		return true
	}
	front := tunnel.LookupProxy(name)
	if front == nil || !front.SupportUDP() {
		return false
	}
	for front != nil && front.Type() == C.Selector {
		front = front.Unwrap(nil, false)
	}
	return front != nil && front.Type() != C.Reject && front.Type() != C.RejectDrop && front.Type() != C.Pass
}
