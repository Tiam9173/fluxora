package route

import (
	"io"
	"net"
	stdhttp "net/http"
	"testing"
	"time"

	"os"
	"path/filepath"

	"github.com/metacubex/http"
	"github.com/metacubex/http/httptest"
)

func TestControllerAuthentication(t *testing.T) {
	for _, path := range []string{"/version", "/debug/pprof/"} {
		for _, tc := range []struct {
			name, secret, header string
			status               int
		}{
			{"no secret", "", "", http.StatusOK},
			{"missing token", "local-test", "", http.StatusUnauthorized},
			{"wrong token", "local-test", "Bearer wrong", http.StatusUnauthorized},
			{"valid token", "local-test", "Bearer local-test", http.StatusOK},
		} {
			t.Run(path+"/"+tc.name, func(t *testing.T) {
				req := httptest.NewRequest(http.MethodGet, path, nil)
				req.Header.Set("Authorization", tc.header)
				response := httptest.NewRecorder()
				router(true, tc.secret, "", Cors{}).ServeHTTP(response, req)
				if response.Code != tc.status {
					t.Fatalf("status = %d, want %d", response.Code, tc.status)
				}
			})
		}
	}
}

func freeTCPAddr(t *testing.T, host string) string {
	t.Helper()
	listener, err := net.Listen("tcp", net.JoinHostPort(host, "0"))
	if err != nil {
		t.Fatal(err)
	}
	addr := listener.Addr().String()
	if err := listener.Close(); err != nil {
		t.Fatal(err)
	}
	return addr
}

func waitController(t *testing.T, addr string) int {
	t.Helper()
	client := stdhttp.Client{
		Timeout: 250 * time.Millisecond,
		Transport: &stdhttp.Transport{
			Proxy: nil,
		},
	}
	deadline := time.Now().Add(2 * time.Second)
	for time.Now().Before(deadline) {
		response, err := client.Get("http://" + addr + "/version")
		if err == nil {
			_ = response.Body.Close()
			return response.StatusCode
		}
		time.Sleep(10 * time.Millisecond)
	}
	t.Fatalf("controller at %s did not become reachable", addr)
	return 0
}

func TestReCreateServerRestoresHTTPListenerWhenSamePortRebindFails(t *testing.T) {
	previousUIPath := externalUIPath()
	t.Cleanup(func() { setExternalUIPath(previousUIPath) })
	oldUI := t.TempDir()
	if err := os.WriteFile(filepath.Join(oldUI, "index.html"), []byte("old UI"), 0600); err != nil {
		t.Fatal(err)
	}
	newUI := t.TempDir()
	if err := os.WriteFile(filepath.Join(newUI, "index.html"), []byte("new UI"), 0600); err != nil {
		t.Fatal(err)
	}

	if err := ReCreateServer(&Config{}); err != nil {
		t.Fatal(err)
	}
	t.Cleanup(func() { _ = ReCreateServer(&Config{}) })

	oldAddr := freeTCPAddr(t, "127.0.0.1")
	if err := ReCreateServer(&Config{Addr: oldAddr, ExternalUI: oldUI}); err != nil {
		t.Fatal(err)
	}
	if status := waitController(t, oldAddr); status != stdhttp.StatusOK {
		t.Fatalf("old controller returned %d", status)
	}
	assertExternalUI(t, oldAddr, "old UI")

	_, port, err := net.SplitHostPort(oldAddr)
	if err != nil {
		t.Fatal(err)
	}
	blocker, err := net.Listen("tcp", net.JoinHostPort("127.0.0.2", port))
	if err != nil {
		t.Fatal(err)
	}
	targetAddr := blocker.Addr().String()
	if err := ReCreateServer(&Config{Addr: targetAddr, ExternalUI: newUI}); err == nil {
		_ = blocker.Close()
		t.Fatal("rebinding to an occupied address succeeded")
	}
	if externalUIPath() != oldUI {
		_ = blocker.Close()
		t.Fatalf("external UI path changed after the failed rebind: %q", externalUIPath())
	}
	if status := waitController(t, oldAddr); status != stdhttp.StatusOK {
		_ = blocker.Close()
		t.Fatalf("old controller stopped after rebind failure: status %d", status)
	}
	assertExternalUI(t, oldAddr, "old UI")
	if err := blocker.Close(); err != nil {
		t.Fatal(err)
	}
	if err := ReCreateServer(&Config{Addr: targetAddr, ExternalUI: newUI}); err != nil {
		t.Fatalf("retry after the address became available: %v", err)
	}
	if status := waitController(t, targetAddr); status != stdhttp.StatusOK {
		t.Fatalf("new controller returned %d", status)
	}
	assertExternalUI(t, targetAddr, "new UI")
}

func assertExternalUI(t *testing.T, addr, expected string) {
	t.Helper()
	client := stdhttp.Client{Timeout: time.Second, Transport: &stdhttp.Transport{Proxy: nil}}
	response, err := client.Get("http://" + addr + "/ui/index.html")
	if err != nil {
		t.Fatalf("fetch external UI: %v", err)
	}
	defer response.Body.Close()
	body, err := io.ReadAll(response.Body)
	if err != nil {
		t.Fatal(err)
	}
	if response.StatusCode != stdhttp.StatusOK || string(body) != expected {
		t.Fatalf("external UI returned status %d and body %q, want status %d and body %q", response.StatusCode, body, stdhttp.StatusOK, expected)
	}
}
