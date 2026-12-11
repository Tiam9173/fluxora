package vmess

import (
	"testing"

	http "github.com/metacubex/http"
)

type validationResponseWriter struct {
	header     http.Header
	statusCode int
}

func (w *validationResponseWriter) Header() http.Header {
	if w.header == nil {
		w.header = make(http.Header)
	}
	return w.header
}

func (w *validationResponseWriter) Write(p []byte) (int, error) {
	return len(p), nil
}

func (w *validationResponseWriter) WriteHeader(statusCode int) {
	w.statusCode = statusCode
}

func TestIsWebSocketUpgradeCaseInsensitive(t *testing.T) {
	request := &http.Request{Header: http.Header{"Upgrade": []string{"WebSocket"}}}
	if !IsWebSocketUpgrade(request) {
		t.Fatal("IsWebSocketUpgrade() rejected a case-insensitive upgrade value")
	}
}

func TestStreamUpgradedWebsocketConnRejectsInvalidUpgradeBeforeSwitching(t *testing.T) {
	writer := &validationResponseWriter{}
	request := &http.Request{Header: make(http.Header)}

	conn, err := StreamUpgradedWebsocketConn(writer, request)
	if conn != nil || err == nil {
		t.Fatalf("StreamUpgradedWebsocketConn() = (%v, %v), want (nil, error)", conn, err)
	}
	if writer.statusCode == http.StatusSwitchingProtocols {
		t.Fatal("invalid upgrade request received 101 Switching Protocols")
	}
}

func TestStreamUpgradedWebsocketConnChecksHijackerBeforeSwitching(t *testing.T) {
	writer := &validationResponseWriter{}
	request := &http.Request{Header: http.Header{"Upgrade": []string{"websocket"}}}

	conn, err := StreamUpgradedWebsocketConn(writer, request)
	if conn != nil || err == nil {
		t.Fatalf("StreamUpgradedWebsocketConn() = (%v, %v), want (nil, error)", conn, err)
	}
	if writer.statusCode == http.StatusSwitchingProtocols {
		t.Fatal("non-hijackable response writer received 101 Switching Protocols")
	}
}
