//go:build with_gvisor && !no_tailscale

package route

import (
	"bytes"
	"context"
	"encoding/json"
	"os"
	"path/filepath"
	"strings"
	"testing"

	"github.com/metacubex/http"
	"github.com/metacubex/http/httptest"
	"github.com/metacubex/mihomo/component/mesh"
	"github.com/metacubex/mihomo/component/resolver"
	"github.com/metacubex/mihomo/config"
	C "github.com/metacubex/mihomo/constant"
	"github.com/metacubex/mihomo/tunnel"
)

func TestHTTPConfigReloadPreservesManagedMesh(t *testing.T) {
	oldHome, oldEmbed := C.Path.HomeDir(), embedMode
	oldProxies, oldProviders := tunnel.Proxies(), tunnel.Providers()
	// Use the physical temp root rather than macOS's system /var symlink.
	home, err := filepath.EvalSymlinks(t.TempDir())
	if err != nil {
		t.Fatal(err)
	}
	C.SetHomeDir(home)
	embedMode = false
	defer func() {
		C.SetHomeDir(oldHome)
		embedMode = oldEmbed
		tunnel.UpdateProxies(oldProxies, oldProviders)
	}()
	const id = "2a885cae-0f02-46c2-a338-f910dc135397"
	const ordinary = `{"rules":["MATCH,DIRECT"],"dns":{"enable":false},"profile":{"store-selected":false,"store-fake-ip":false}}`
	const managed = `{"proxies":[{"name":"mesh:` + id + `","type":"tailscale","mesh-id":"` + id + `"}],"rules":["MATCH,DIRECT"],"dns":{"enable":false},"profile":{"store-selected":false,"store-fake-ip":false}}`
	live, err := config.Parse([]byte(managed))
	if err != nil {
		t.Fatal(err)
	}
	defer live.CloseMeshCandidates()
	for _, owner := range []string{"live", "candidate"} {
		t.Run(owner, func(t *testing.T) {
			payload := managed
			tunnel.UpdateProxies(map[string]C.Proxy{}, nil)
			if owner == "live" {
				payload = ordinary
				tunnel.UpdateProxies(live.Proxies, live.Providers)
			}
			body, err := json.Marshal(map[string]string{"payload": payload})
			if err != nil {
				t.Fatal(err)
			}
			previousDNS := resolver.DefaultResolver
			request := httptest.NewRequest(http.MethodPut, "/configs?force=true", bytes.NewReader(body))
			request.Header.Set("Content-Type", "application/json")
			request.Header.Set("Authorization", "Bearer fixture-secret")
			response := httptest.NewRecorder()
			router(false, "fixture-secret", "", Cors{}).ServeHTTP(response, request)
			if response.Code != http.StatusBadRequest || !strings.Contains(response.Body.String(), "Fluxora lifecycle transaction") {
				t.Fatalf("response %d: %s", response.Code, response.Body)
			}
			if resolver.DefaultResolver != previousDNS {
				t.Fatal("rejected reload replaced live DNS")
			}
			if owner == "live" {
				if tunnel.LookupProxy("mesh:"+id) != live.Proxies["mesh:"+id] {
					t.Fatal("rejected reload replaced live mesh")
				}
				node := live.Proxies["mesh:"+id].Adapter().(mesh.Managed)
				if err := node.SetMeshRunning(context.Background(), true); err != nil {
					t.Fatal("rejected candidate retired live instance", err)
				}
				if err := node.SetMeshRunning(context.Background(), false); err != nil {
					t.Fatal(err)
				}
			} else if tunnel.LookupProxy("mesh:"+id) != nil {
				t.Fatal("unowned candidate was published")
			}
			if _, err := os.Stat(filepath.Join(C.Path.HomeDir(), "mesh")); !os.IsNotExist(err) {
				t.Fatal("HTTP candidate created persistent state", err)
			}
		})
	}
}
