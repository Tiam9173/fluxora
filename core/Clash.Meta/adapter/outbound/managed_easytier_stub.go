//go:build !with_mesh_easytier || no_easytier

package outbound

import "errors"

const EasyTierSupported = false

func NewManagedEasyTier(option EasyTierOption) (ProxyAdapter, error) {
	if option.MeshID != "" {
		return nil, errors.New("managed EasyTier is unavailable in this build")
	}
	return NewEasyTier(option)
}
