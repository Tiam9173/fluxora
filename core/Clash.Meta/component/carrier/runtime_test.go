//go:build !android

package carrier

import (
	"context"
	"crypto/sha256"
	"errors"
	"fmt"
	"io"
	"net"
	"os"
	"os/exec"
	"path/filepath"
	"runtime"
	"strings"
	"sync"
	"sync/atomic"
	"testing"
	"time"

	"github.com/metacubex/mihomo/component/mesh"
	C "github.com/metacubex/mihomo/constant"
	"github.com/metacubex/mihomo/transport/socks5"
	"github.com/stretchr/testify/require"
)

const testAetherIdentity = "123e4567-e89b-42d3-a456-426614174000"

func TestCarrierConfig(t *testing.T) {
	oldHome := C.Path.HomeDir()
	home := t.TempDir()
	C.SetHomeDir(home)
	t.Cleanup(func() { C.SetHomeDir(oldHome) })
	for _, tc := range []struct {
		m    map[string]any
		args string
	}{
		{map[string]any{"name": "A", "type": "psiphon", "region": "DE", "mode": "cdn"}, "--psiphon-only --psiphon-mode cdn --psiphon-region DE"},
		{map[string]any{"name": "B", "type": "tor", "bridges": "first", "relays": "only"}, "--tor-only --tor-relays only --tor-bridges"},
		{map[string]any{"name": "C", "type": "tor", "bridges": "never"}, "--tor-only --tor-relays auto --no-tor-bridges"},
		{map[string]any{"name": "D", "type": "tor"}, "--tor-only --tor-relays auto"},
		{map[string]any{"name": "E", "type": "aether-wg", "fluxora-id": testAetherIdentity}, "--wg --balanced -4"},
	} {
		o, err := Parse(tc.m)
		require.NoError(t, err)
		require.Equal(t, "--bind 127.0.0.1:0 "+tc.args, strings.Join(o.args(), " "))
	}
	for _, tc := range []map[string]any{
		{"type": "psiphon", "region": "xY"}, {"type": "psiphon", "region": "--config"}, {"type": "psiphon", "mode": "off"},
		{"type": "tor", "relays": "x"}, {"type": "tor", "bridges": "manual"}, {"type": "tor", "region": "US"},
		{"type": "tor", "udp": true}, {"type": "tor", "listen": 8080}, {"type": "tor", "command": "x"},
		{"type": "psiphon", "dialer-proxy": "A"}, {"type": "tor", "smux": map[string]any{"enabled": true}},
		{"type": "aether-wg"}, {"type": "aether-wg", "fluxora-id": "invalid"},
		{"type": "aether-wg", "fluxora-id": testAetherIdentity, "private-key": "not-accepted"},
	} {
		tc["name"] = "Invalid"
		_, err := Parse(tc)
		require.Error(t, err)
	}
	require.NoDirExists(t, filepath.Join(home, "mesh"))
}

func TestCarrierBundleIntegrityAndEnvironment(t *testing.T) {
	t.Setenv("AETHER_UPSTREAM", "must-not-inherit")
	t.Setenv("AETHER_PSIPHON_CONFIG", "must-not-inherit")
	t.Setenv("HTTPS_PROXY", "must-not-inherit")
	t.Setenv("AETHER_TOR_BRIDGE_FILE", "must-not-inherit")
	dir, work := t.TempDir(), t.TempDir()
	sums := make(map[string]string)
	for _, name := range []string{"aether", "psiphon-tunnel-core", "lyrebird"} {
		file := name
		if runtime.GOOS == "windows" {
			file += ".exe"
		}
		require.NoError(t, os.WriteFile(filepath.Join(dir, file), []byte(name), 0700))
		sums[name] = fmt.Sprintf("%x", sha256.Sum256([]byte(name)))
	}
	for _, kind := range []string{"tor", "psiphon"} {
		o, err := Parse(map[string]any{"type": kind, "name": "test"})
		require.NoError(t, err)
		cmd, err := bundledCommand(o, work, dir, sums)
		require.NoError(t, err)
		require.Equal(t, dir, filepath.Dir(cmd.Path))
		require.NotContains(t, strings.Join(cmd.Env, " "), "must-not-inherit")
		require.Contains(t, cmd.Env, "HOME="+work)
		key := "lyrebird"
		if kind == "psiphon" {
			key = "psiphon-tunnel-core"
		}
		orig := sums[key]
		sums[key] = strings.Repeat("0", 64)
		_, err = bundledCommand(o, work, dir, sums)
		require.ErrorContains(t, err, "integrity")
		sums[key] = orig
	}
}

func TestAetherWGCommandUsesPersistentIdentityConfig(t *testing.T) {
	oldHome := C.Path.HomeDir()
	C.SetHomeDir(t.TempDir())
	t.Cleanup(func() { C.SetHomeDir(oldHome) })
	options, err := Parse(map[string]any{"name": "WG", "type": "aether-wg", "fluxora-id": testAetherIdentity})
	require.NoError(t, err)
	lease, err := mesh.AcquireIdentity(C.Path.HomeDir(), testAetherIdentity)
	require.NoError(t, err)
	defer lease.Close()

	dir, work := t.TempDir(), t.TempDir()
	aetherName := "aether"
	if runtime.GOOS == "windows" {
		aetherName += ".exe"
	}
	aether := filepath.Join(dir, aetherName)
	require.NoError(t, os.WriteFile(aether, []byte("aether"), 0700))
	sums := map[string]string{"aether": fmt.Sprintf("%x", sha256.Sum256([]byte("aether")))}
	cmd, err := bundledCommand(options, work, dir, sums)
	require.NoError(t, err)
	require.Equal(t, []string{"--bind", "127.0.0.1:0", "--wg", "--balanced", "-4"}, cmd.Args[1:])
	require.Contains(t, cmd.Env, "AETHER_WG_CONFIG="+filepath.Join(lease.Path, "aether-wg.toml"))
	require.Contains(t, cmd.Env, "AETHER_CONFIG="+filepath.Join(work, "config"))
}

// Only this test executable is spawned. It echoes a sentinel domain without
// resolving it and deliberately rejects every other destination.
func TestCarrierSOCKSFixture(t *testing.T) {
	kind := os.Getenv("FLUXORA_FIXTURE_CARRIER")
	if kind == "" {
		return
	}
	if kind == "exit" {
		fmt.Fprintln(os.Stderr, "diagnostic-must-not-escape")
		os.Exit(7)
	}
	if kind == "hang" {
		time.Sleep(25 * time.Second)
		os.Exit(8)
	}
	l, err := net.Listen("tcp4", "127.0.0.1:0")
	if err != nil {
		os.Exit(12)
	}
	target := kind
	if kind == "tor" {
		target += "::with_tor"
	}
	if kind == "aether-wg" {
		fmt.Fprintf(os.Stderr, "[+] socks5 server listening on %s\n", l.Addr())
	} else {
		fmt.Fprintf(os.Stderr, "[2026-01-01T00:00:00.000Z INFO  aether::%s] [+] %s is ready; %s leaves through %s\n", target, kind, l.Addr(), kind)
	}
	for {
		c, err := l.Accept()
		if err != nil {
			return
		}
		go func() {
			defer c.Close()
			_ = c.SetDeadline(time.Now().Add(15 * time.Second))
			var head [3]byte
			if _, err := io.ReadFull(c, head[:]); err != nil || head != [3]byte{5, 1, 0} {
				return
			}
			_, _ = c.Write([]byte{5, 0})
			if _, err := io.ReadFull(c, head[:]); err != nil || head != [3]byte{5, 1, 0} {
				return
			}
			addr, err := socks5.ReadAddr(c, make([]byte, socks5.MaxAddrLen))
			if err != nil {
				return
			}
			if addr.String() == "stalled.invalid:443" {
				_, _ = io.Copy(io.Discard, c)
				return
			}
			if addr[0] != socks5.AtypDomainName || addr.String() != "sentinel.invalid:443" {
				_, _ = c.Write([]byte{5, 5, 0, 1, 0, 0, 0, 0, 0, 0})
				return
			}
			_, _ = c.Write([]byte{5, 0, 0, 1, 127, 0, 0, 1, 0, 1})
			_, _ = io.Copy(c, c)
		}()
	}
}

func TestAetherWGIdentityLeaseSurvivesRestartAndExcludesConcurrentRuntime(t *testing.T) {
	oldHome := C.Path.HomeDir()
	C.SetHomeDir(t.TempDir())
	t.Cleanup(func() { C.SetHomeDir(oldHome) })
	ctx, cancel := context.WithTimeout(context.Background(), 15*time.Second)
	defer cancel()

	r, starts, _ := fixture(t, "aether-wg")
	r.options.identityID = testAetherIdentity
	require.NoError(t, r.SetRunning(ctx, true))
	conn, err := r.Dial(ctx, "sentinel.invalid:443")
	require.NoError(t, err)
	defer conn.Close()
	identityPath, err := mesh.IdentityPath(C.Path.HomeDir(), testAetherIdentity)
	require.NoError(t, err)
	require.DirExists(t, identityPath)

	competing, competingStarts, _ := fixture(t, "aether-wg")
	competing.options.identityID = testAetherIdentity
	require.NoError(t, competing.SetRunning(ctx, true))
	_, err = competing.Dial(ctx, "sentinel.invalid:443")
	require.ErrorIs(t, err, ErrUnavailable)
	require.Zero(t, competingStarts.Load())
	require.NoError(t, competing.Close())

	require.NoError(t, r.SetRunning(ctx, false))
	reopened, err := mesh.AcquireIdentity(C.Path.HomeDir(), testAetherIdentity)
	require.NoError(t, err)
	require.Equal(t, identityPath, reopened.Path)
	require.NoError(t, reopened.Close())

	require.NoError(t, r.SetRunning(ctx, true))
	conn, err = r.Dial(ctx, "sentinel.invalid:443")
	require.NoError(t, err)
	require.Equal(t, int32(2), starts.Load())
	require.NoError(t, conn.Close())
	require.NoError(t, r.SetRunning(ctx, false))
	require.DirExists(t, identityPath)
}

func fixture(t *testing.T, kind string) (*Runtime, *atomic.Int32, chan string) {
	t.Helper()
	n := new(atomic.Int32)
	created := make(chan string, 4)
	r := New(Options{kind: kind})
	r.build = func(o Options, work string) (*exec.Cmd, error) {
		n.Add(1)
		created <- work
		cmd := exec.Command(os.Args[0], "-test.run=^TestCarrierSOCKSFixture$")
		cmd.Dir = work
		cmd.Env = []string{"FLUXORA_FIXTURE_CARRIER=" + kind}
		cmd.WaitDelay = time.Second
		return cmd, nil
	}
	t.Cleanup(func() { require.NoError(t, r.Close()) })
	return r, n, created
}

type observedDoneContext struct {
	context.Context
	done     chan struct{}
	observed chan struct{}
	once     sync.Once
}

func (c *observedDoneContext) Done() <-chan struct{} {
	c.once.Do(func() { close(c.observed) })
	return c.done
}

func TestCarrierAcquireWaitsForStoppingSession(t *testing.T) {
	r, starts, _ := fixture(t, "tor")
	require.NoError(t, r.SetRunning(context.Background(), true))

	stoppingCtx, cancelStopping := context.WithCancel(context.Background())
	cancelStopping()
	old := &session{ctx: stoppingCtx, done: make(chan struct{})}
	r.mu.Lock()
	r.current = old
	r.mu.Unlock()

	var finishOld sync.Once
	finish := func() {
		finishOld.Do(func() {
			r.mu.Lock()
			if r.current == old {
				r.current = nil
			}
			close(old.done)
			r.mu.Unlock()
		})
	}
	defer finish()

	ctx := &observedDoneContext{
		Context:  context.Background(),
		done:     make(chan struct{}),
		observed: make(chan struct{}),
	}
	result := make(chan error, 1)
	go func() {
		conn, err := r.Dial(ctx, "sentinel.invalid:443")
		if conn != nil {
			err = errors.Join(err, conn.Close())
		}
		result <- err
	}()

	select {
	case <-ctx.observed:
	case err := <-result:
		t.Fatalf("dial did not wait for the stopping session: %v", err)
	case <-time.After(2 * time.Second):
		t.Fatal("dial did not reach the stopping-session wait")
	}
	finish()

	select {
	case err := <-result:
		require.NoError(t, err)
	case <-time.After(5 * time.Second):
		t.Fatal("dial did not start after the old session was reaped")
	}
	require.Equal(t, int32(1), starts.Load())
}

func TestCarrierSession(t *testing.T) {
	for _, kind := range []string{"psiphon", "tor"} {
		t.Run(kind, func(t *testing.T) {
			r, starts, created := fixture(t, kind)
			ctx, cancel := context.WithTimeout(context.Background(), 15*time.Second)
			defer cancel()
			const target = "sentinel.invalid:443"
			_, err := r.Dial(ctx, target)
			require.ErrorIs(t, err, ErrUnavailable)
			require.NoError(t, r.SetRunning(ctx, true))
			_, err = r.Dial(BackgroundCheck(ctx), target)
			require.ErrorIs(t, err, context.Canceled)
			require.Zero(t, starts.Load())
			var wg sync.WaitGroup
			for i := 0; i < 10; i++ {
				wg.Add(1)
				go func() {
					defer wg.Done()
					c, err := r.Dial(ctx, target)
					if err != nil {
						t.Error(err)
						return
					}
					defer c.Close()
					_ = c.SetDeadline(time.Now().Add(3 * time.Second))
					_, err = c.Write([]byte("data"))
					if err != nil {
						t.Error(err)
						return
					}
					b := make([]byte, 4)
					if _, err = io.ReadFull(c, b); err != nil || string(b) != "data" {
						t.Errorf("echo: %v", err)
					}
				}()
			}
			wg.Wait()
			require.Equal(t, int32(1), starts.Load())
			_, err = r.Dial(ctx, "refused.invalid:443")
			require.ErrorIs(t, err, ErrUnavailable)
			short, cancelShort := context.WithTimeout(ctx, 120*time.Millisecond)
			defer cancelShort()
			_, err = r.Dial(short, "stalled.invalid:443")
			require.ErrorIs(t, err, context.DeadlineExceeded)
			c, err := r.Dial(ctx, target)
			require.NoError(t, err)
			require.NoError(t, r.SetRunning(ctx, false))
			_ = c.SetReadDeadline(time.Now().Add(time.Second))
			_, err = c.Read(make([]byte, 1))
			require.Error(t, err)
			var timeout net.Error
			require.False(t, errors.As(err, &timeout) && timeout.Timeout())
			_ = c.Close()
			require.NoDirExists(t, <-created)
			require.NoError(t, r.SetRunning(ctx, true))
			c, err = r.Dial(ctx, target)
			require.NoError(t, err)
			require.Equal(t, int32(2), starts.Load())
			_ = c.Close()
			require.NoError(t, r.Close())
			require.Error(t, r.SetRunning(ctx, true))
		})
	}
}

func TestCarrierBootstrapCancellation(t *testing.T) {
	for _, kind := range []string{"hang", "exit"} {
		r, n, created := fixture(t, kind)
		ctx, cancel := context.WithTimeout(context.Background(), 8*time.Second)
		defer cancel()
		require.NoError(t, r.SetRunning(ctx, true))
		request, stop := context.WithCancel(ctx)
		done := make(chan error, 1)
		go func() { _, err := r.Dial(request, "sentinel.invalid:443"); done <- err }()
		select {
		case <-created:
		case <-ctx.Done():
			t.Fatal("no transport started")
		}
		if kind == "hang" {
			stop()
			require.ErrorIs(t, <-done, context.Canceled)
			go func() { _, err := r.Dial(ctx, "sentinel.invalid:443"); done <- err }()
			require.NoError(t, r.SetRunning(ctx, false))
		}
		err := <-done
		require.ErrorIs(t, err, ErrUnavailable)
		require.NotContains(t, err.Error(), "diagnostic-must-not-escape")
		stop()
		require.Equal(t, int32(1), n.Load())
	}
}

func TestCarrierReadyLine(t *testing.T) {
	w := readyWriter{kind: "tor", address: make(chan string, 1)}
	for _, bad := range []string{
		"[+] tor is ready; 0.0.0.0:12 leaves through tor",
		"[+] psiphon is ready; 127.0.0.1:12 leaves through psiphon",
		"[+] tor is ready; 127.0.0.1:0 leaves through tor",
		"[+] tor is ready; 127.0.0.1:65536 leaves through tor",
		"[+] tor is ready; 127.0.0.1:12 leaves through tor, carried by the tunnel",
		strings.Repeat("x", 1024) + "[+] tor is ready; 127.0.0.1:12 leaves through tor",
	} {
		_, _ = w.Write([]byte(bad + "\n"))
		require.Empty(t, w.address)
	}
	w = readyWriter{kind: "tor", address: make(chan string, 1)}
	_, _ = w.Write([]byte("[2026-12-16T12:34:56.789 INFO  aether::tor   ] [+] tor is ready; 127.0.0.1:4567 leaves through tor\n"))
	require.Equal(t, "127.0.0.1:4567", <-w.address)

	w = readyWriter{kind: "psiphon", address: make(chan string, 1)}
	_, _ = w.Write([]byte("[2026-12-16T12:34:56.789 INFO  aether::psiphon] [+] psiphon is ready; 127.0.0.1:4568 leaves through psiphon\n"))
	require.Equal(t, "127.0.0.1:4568", <-w.address)

	w = readyWriter{kind: "aether-wg", address: make(chan string, 1)}
	for _, bad := range []string{
		"socks5 server listening on 0.0.0.0:1234",
		"socks5 server listening on 127.0.0.1:0",
		"socks5 server listening on 127.0.0.1:65536",
	} {
		_, _ = w.Write([]byte(bad + "\n"))
		require.Empty(t, w.address)
	}
	w = readyWriter{kind: "aether-wg", address: make(chan string, 1)}
	_, _ = w.Write([]byte("[2026-12-16T12:34:56.789 INFO  aether::socks] [+] socks5 server listening on 127.0.0.1:4569\n"))
	require.Equal(t, "127.0.0.1:4569", <-w.address)

	w = readyWriter{kind: "tor", address: make(chan string, 1)}
	for _, b := range []byte("[+] tor is ready; 127.0.0.1:4567 leaves through tor\r\n") {
		_, _ = w.Write([]byte{b})
	}
	require.Len(t, w.address, 1)
	require.Equal(t, "127.0.0.1:4567", <-w.address)
}
