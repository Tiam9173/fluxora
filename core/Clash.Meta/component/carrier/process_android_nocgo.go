//go:build android && !cgo

package carrier

import "errors"

func executableDir() (string, error) {
	return "", errors.New("carrier requires the Android native library")
}
