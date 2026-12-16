package carrier

/*
#cgo LDFLAGS: -ldl
#include <android/api-level.h>
#include <dlfcn.h>

// The Android executable is app_process. Locate the loaded libclash.so instead.
static const char *carrier_library_path(void) {
	Dl_info info;
	return dladdr((const void *)&carrier_library_path, &info) ? info.dli_fname : NULL;
}
*/
import "C"

import (
	"errors"
	"path/filepath"
)

func executableDir() (string, error) {
	if C.android_get_device_api_level() < 29 {
		return "", errors.New("carrier requires Android 10 or later")
	}
	path := C.GoString(C.carrier_library_path())
	if !filepath.IsAbs(path) || filepath.Base(path) != "libclash.so" {
		return "", errors.New("carrier native library directory unavailable")
	}
	return filepath.Dir(path), nil
}
