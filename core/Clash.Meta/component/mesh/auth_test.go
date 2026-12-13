package mesh

import (
	"os"
	"path/filepath"
	"strings"
	"testing"
)

func TestLogoutRetiresCredentialsAcrossReload(t *testing.T) {
	home := identityTestHome(t)
	lease, err := AcquireIdentity(home, fixtureID)
	if err != nil {
		t.Fatal(err)
	}
	defer lease.Close()
	for _, key := range []string{"fixture-key-a", "fixture-key-b", ""} {
		if err := SaveAuthIntent(lease.Path, key, true); err != nil {
			t.Fatal(err)
		}
	}
	state, err := ReadAuthState(lease.Path)
	if err != nil {
		t.Fatal(err)
	}
	if !state.LoggedOut || state.EffectiveKey("fixture-key-a") != "" || state.EffectiveKey("fixture-key-b") != "" || state.EffectiveKey("new-key") != "new-key" {
		t.Fatal(state)
	}
	if err := SaveAuthIntent(lease.Path, "", false); err != nil {
		t.Fatal(err)
	}
	state, err = ReadAuthState(lease.Path)
	if err != nil || state.LoggedOut || state.EffectiveKey("fixture-key-a") != "" {
		t.Fatal(state, err)
	}
	data, _ := os.ReadFile(filepath.Join(lease.Path, "auth-intent.json"))
	if strings.Contains(string(data), "fixture-key") {
		t.Fatal("credential persisted in auth intent")
	}
}
