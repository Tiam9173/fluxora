package trafficinsights

import (
	"crypto/sha256"
	"encoding/hex"
	"encoding/json"
)

// The legacy routing name stays separate from the optional statistics identity.
// Plain strings from an older Android bridge remain valid routing results.
func AndroidIdentity(raw string) (string, Identity) {
	if len(raw) == 0 || raw[0] != '{' {
		return raw, Identity{}
	}
	var value struct {
		Process string `json:"process"`
		Key     string `json:"key"`
		Name    string `json:"name"`
		Status  string `json:"status"`
	}
	if len(raw) > 4096 || json.Unmarshal([]byte(raw), &value) != nil {
		return "", Identity{}
	}
	if value.Key == "" || (value.Status != "package" && value.Status != "shared") || len(value.Name) > 256 {
		return value.Process, Identity{}
	}
	hash := sha256.Sum256([]byte("android\x00" + value.Key))
	return value.Process, Identity{Key: hex.EncodeToString(hash[:]), Name: value.Name, Status: value.Status}
}
