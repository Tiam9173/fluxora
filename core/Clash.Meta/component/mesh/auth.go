package mesh

import (
	"crypto/sha256"
	"encoding/hex"
	"encoding/json"
	"errors"
	"os"
	"path/filepath"
)

// Retired is an authentication-key fingerprint, never a reusable credential.
// It prevents a saved old YAML/Auth Key from undoing explicit logout.
type AuthState struct {
	Retired   []string `json:"retired"`
	LoggedOut bool     `json:"loggedOut"`
}

func keyFingerprint(key string) string {
	sum := sha256.Sum256([]byte(key))
	return hex.EncodeToString(sum[:])
}
func ReadAuthState(path string) (AuthState, error) {
	var state AuthState
	file := filepath.Join(path, "auth-intent.json")
	if err := checkPath(file); err != nil {
		return state, err
	}
	data, err := os.ReadFile(file)
	if os.IsNotExist(err) {
		return state, nil
	}
	if err != nil {
		return state, err
	}
	return state, json.Unmarshal(data, &state)
}
func (s AuthState) EffectiveKey(key string) string {
	for _, retired := range s.Retired {
		if retired == keyFingerprint(key) {
			return ""
		}
	}
	return key
}
func SaveAuthIntent(path, key string, logout bool) error {
	state, err := ReadAuthState(path)
	if err != nil {
		return err
	}
	state.LoggedOut = logout
	if logout && key != "" && state.EffectiveKey(key) != "" {
		state.Retired = append(state.Retired, keyFingerprint(key))
	}
	data, err := json.Marshal(state)
	if err != nil {
		return err
	}
	// The identity lease is held by the caller. Atomic sibling replacement
	// preserves logout intent if the process exits during the write.
	file := filepath.Join(path, "auth-intent.json")
	if err := checkPath(file); err != nil {
		return err
	}
	f, err := os.CreateTemp(path, ".auth-intent-*")
	if err != nil {
		return err
	}
	defer os.Remove(f.Name())
	if err = f.Chmod(0600); err == nil {
		_, err = f.Write(data)
	}
	if err == nil {
		err = f.Sync()
	}
	err = errors.Join(err, f.Close())
	if err != nil {
		return err
	}
	return os.Rename(f.Name(), file)
}
