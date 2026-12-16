package carrier

import (
	"crypto/sha256"
	"encoding/hex"
	"errors"
	"io"
	"os"
	"os/exec"
	"path/filepath"
	"runtime"
	"strings"
	"time"

	"github.com/metacubex/mihomo/component/mesh"
	C "github.com/metacubex/mihomo/constant"
)

func verified(dir, name, want string) (string, error) {
	if len(want) != sha256.Size*2 {
		return "", errors.New(name + " is not bundled for this platform")
	}
	file := name
	switch runtime.GOOS {
	case "windows":
		file += ".exe"
	case "android":
		file = "lib" + name + ".so"
	}
	path := filepath.Join(dir, file)
	info, err := os.Lstat(path)
	if err != nil || !info.Mode().IsRegular() || (runtime.GOOS != "windows" && info.Mode().Perm()&0111 == 0) {
		return "", errors.New(name + " is missing or not executable")
	}
	f, err := os.Open(path)
	if err != nil {
		return "", errors.New(name + " cannot be opened")
	}
	defer f.Close()
	h := sha256.New()
	if _, err := io.Copy(h, f); err != nil || hex.EncodeToString(h.Sum(nil)) != want {
		return "", errors.New(name + " integrity check failed")
	}
	return path, nil
}

func tempRoot() (string, error) {
	if runtime.GOOS == "android" {
		// The Flutter application support directory is Context.filesDir.
		home := filepath.Clean(C.Path.HomeDir())
		if !filepath.IsAbs(home) || filepath.Base(home) != "files" {
			return "", errors.New("carrier app cache unavailable")
		}
		return filepath.Join(filepath.Dir(home), "cache"), nil
	}
	return os.TempDir(), nil
}

func command(o Options, work string) (*exec.Cmd, error) {
	if privileged() {
		return nil, errors.New("Aether carriers require an unprivileged Core")
	}
	dir, err := executableDir()
	if err != nil {
		return nil, err
	}
	if runtime.GOOS == "darwin" && filepath.Base(dir) == "MacOS" {
		dir = filepath.Join(filepath.Dir(dir), "Resources")
	}
	if runtime.GOOS != "android" {
		dir = filepath.Join(dir, "carrier")
	}
	return bundledCommand(o, work, dir, digests())
}

func bundledCommand(o Options, work, dir string, sums map[string]string) (*exec.Cmd, error) {
	if !filepath.IsAbs(dir) || strings.ContainsAny(dir, ";\r\n") {
		return nil, errors.New("invalid carrier directory")
	}
	fi, err := os.Lstat(dir)
	if err != nil || !fi.IsDir() {
		return nil, errors.New("carrier bundle is missing")
	}
	bin, err := verified(dir, "aether", sums["aether"])
	if err != nil {
		return nil, err
	}
	cmd := exec.Command(bin, o.args()...)
	cmd.Dir = work
	cmd.WaitDelay = time.Second
	// Inherited proxy, configuration, log and plugin variables must not
	// redirect the standalone client or persist state in the user's home.
	cmd.Env = []string{
		"HOME=" + work, "USERPROFILE=" + work, "APPDATA=" + work, "LOCALAPPDATA=" + work,
		"TMPDIR=" + work, "TEMP=" + work, "TMP=" + work,
		"AETHER_CONFIG=" + filepath.Join(work, "config"), "AETHER_LOG_LEVEL=info",
		"AETHER_TOR_DIR=" + filepath.Join(work, "tor"), "AETHER_PSIPHON_DIR=" + filepath.Join(work, "psiphon"),
	}
	if o.kind == "aether-wg" {
		identityPath, err := mesh.IdentityPath(C.Path.HomeDir(), o.identityID)
		if err != nil {
			return nil, errors.New("Aether WireGuard identity is unavailable")
		}
		cmd.Env = append(cmd.Env, "AETHER_WG_CONFIG="+filepath.Join(identityPath, "aether-wg.toml"))
	}
	if runtime.GOOS == "android" {
		cmd.Env = append(cmd.Env, "AETHER_NATIVE_LIB_DIR="+dir, "SSL_CERT_DIR=/apex/com.android.conscrypt/cacerts:/system/etc/security/cacerts")
	}
	switch o.kind {
	case "aether-wg":
		// The stable identity is stored below the locked Fluxora identity path.
	case "psiphon":
		client, err := verified(dir, "psiphon-tunnel-core", sums["psiphon-tunnel-core"])
		if err != nil {
			return nil, err
		}
		cmd.Env = append(cmd.Env, "AETHER_PSIPHON_BIN="+client)
	case "tor":
		if o.bridges != "never" {
			pt, err := verified(dir, "lyrebird", sums["lyrebird"])
			if err != nil {
				return nil, err
			}
			var transports []string
			for _, protocol := range []string{"obfs4", "snowflake", "webtunnel", "meek_lite", "obfs3", "scramblesuit"} {
				transports = append(transports, protocol+"="+pt)
			}
			cmd.Env = append(cmd.Env, "AETHER_TOR_PT="+strings.Join(transports, ";"))
		}
	default:
		return nil, errors.New("unknown carrier")
	}
	return cmd, nil
}
