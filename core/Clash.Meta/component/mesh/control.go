package mesh

import (
	"context"
	"errors"
)

var ErrCredential = errors.New("local mesh credential unavailable")

// Credentials travel only with an explicit start/login command. They are not
// part of the proxy options, status snapshots or persisted configuration.
type credentialKey struct{}

func ValidCredentialRef(ref string) bool { return validID.MatchString(ref) }

func WithCredential(ctx context.Context, credential string) context.Context {
	return context.WithValue(ctx, credentialKey{}, credential)
}

func Credential(ctx context.Context) string {
	value, _ := ctx.Value(credentialKey{}).(string)
	return value
}

type Device struct {
	ID       string   `json:"id"`
	Name     string   `json:"name"`
	IPs      []string `json:"ips"`
	Online   bool     `json:"online"`
	ExitNode bool     `json:"exitNode"`
}
type Status struct {
	Supported    bool     `json:"supported"`
	Revision     string   `json:"revision"`
	ID           string   `json:"id"`
	Generation   uint64   `json:"generation"`
	State        string   `json:"state"`
	Network      string   `json:"network"`
	Name         string   `json:"name"`
	IPs          []string `json:"ips"`
	Routes       []string `json:"routes,omitempty"`
	LoginURL     string   `json:"loginUrl,omitempty"`
	Devices      []Device `json:"devices"`
	ExitNode     string   `json:"exitNode"`
	Error        string   `json:"error,omitempty"`
	Protocol     string   `json:"protocol,omitempty"`
	Protocols    []string `json:"protocols,omitempty"`
	RuntimeReady bool     `json:"runtimeReady,omitempty"`
}
type Control interface {
	MeshCommand(context.Context, string) (Status, error)
}
type Managed interface {
	Control
	MeshID() string
	MeshRevision() string
	SetMeshRunning(context.Context, bool) error
}
