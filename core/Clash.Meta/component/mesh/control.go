package mesh

import "context"

type Device struct {
	ID       string   `json:"id"`
	Name     string   `json:"name"`
	IPs      []string `json:"ips"`
	Online   bool     `json:"online"`
	ExitNode bool     `json:"exitNode"`
}
type Status struct {
	Supported  bool     `json:"supported"`
	Revision   string   `json:"revision"`
	ID         string   `json:"id"`
	Generation uint64   `json:"generation"`
	State      string   `json:"state"`
	Network    string   `json:"network"`
	Name       string   `json:"name"`
	IPs        []string `json:"ips"`
	LoginURL   string   `json:"loginUrl,omitempty"`
	Devices    []Device `json:"devices"`
	ExitNode   string   `json:"exitNode"`
	Error      string   `json:"error,omitempty"`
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
