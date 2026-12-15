//go:build !with_mesh_easytier || no_easytier

package outbound

import "testing"

func TestManagedEasyTierDisabled(t *testing.T) {
	if EasyTierSupported {
		t.Fatal("unexpected EasyTier mesh capability")
	}
	if _, err := NewManagedEasyTier(EasyTierOption{MeshID: "reserved"}); err == nil {
		t.Fatal("unsupported managed node accepted")
	}
}
