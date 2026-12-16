//go:build !android

package carrier

import (
	"errors"
	"io"
	"os"
	"os/exec"
	"path/filepath"
	"sync"
	"testing"
	"time"
)

// A real grandchild inherits the pipe, so the reader won't see EOF merely
// because Aether's stand-in exited. Stop even if the harness is interrupted.
func TestCarrierProcessHelper(t *testing.T) {
	mode := os.Getenv("FLUXORA_CARRIER_PROCESS_TEST")
	switch mode {
	case "transport":
		_, _ = os.Stdout.Write([]byte{1})
	case "running", "crash":
		child := exec.Command(os.Args[0], "-test.run=^TestCarrierProcessHelper$")
		child.Env = []string{"FLUXORA_CARRIER_PROCESS_TEST=transport"}
		child.Stdout = os.Stdout
		if child.Start() != nil {
			os.Exit(22)
		}
		if mode == "crash" {
			os.Exit(23)
		}
	default:
		return
	}
	time.Sleep(20 * time.Second)
	os.Exit(24)
}

func TestCarrierProcessTree(t *testing.T) {
	for _, mode := range []string{"running", "crash"} {
		t.Run(mode, func(t *testing.T) {
			r, w, err := os.Pipe()
			if err != nil {
				t.Fatal(err)
			}
			defer r.Close()
			cmd := exec.Command(os.Args[0], "-test.run=^TestCarrierProcessHelper$")
			cmd.Env = []string{"FLUXORA_CARRIER_PROCESS_TEST=" + mode}
			cmd.Stdout = w
			kill, err := startProcess(cmd)
			w.Close()
			if err != nil {
				t.Fatal(err)
			}
			defer kill()
			waited := make(chan error, 1)
			go func() { waited <- cmd.Wait() }()
			ready := make(chan error, 1)
			eof := make(chan error, 1)
			go func() {
				var b [1]byte
				_, err := io.ReadFull(r, b[:])
				ready <- err
				_, err = r.Read(b[:])
				eof <- err
			}()
			receive := func(c <-chan error) error {
				t.Helper()
				select {
				case err := <-c:
					return err
				case <-time.After(6 * time.Second):
					t.Fatal("timed out waiting for carrier process")
					return nil
				}
			}
			if err := receive(ready); err != nil {
				t.Fatal(err)
			}
			if mode == "crash" {
				err := receive(waited)
				var exit *exec.ExitError
				if !errors.As(err, &exit) || exit.ExitCode() != 23 {
					t.Fatalf("unexpected early exit: %v", err)
				}
			}
			var wg sync.WaitGroup
			for i := 0; i < 2; i++ {
				wg.Add(1)
				go func() { defer wg.Done(); kill() }()
			}
			wg.Wait()
			if mode == "running" && receive(waited) == nil {
				t.Fatal("expected process termination")
			}
			if err := receive(eof); err != io.EOF {
				t.Fatalf("transport pipe still open: %v", err)
			}
		})
	}
}

func TestCarrierProcessMissingBinary(t *testing.T) {
	cmd := exec.Command(filepath.Join(t.TempDir(), "no-such-carrier"))
	if kill, err := startProcess(cmd); err == nil || kill != nil || cmd.Process != nil {
		t.Fatal("missing executable was accepted")
	}
}

func TestCarrierExecutableDir(t *testing.T) {
	dir, err := executableDir()
	if err != nil || !filepath.IsAbs(dir) {
		t.Fatalf("locating executable: %q %v", dir, err)
	}
	path, err := os.Executable()
	if err != nil {
		t.Fatal(err)
	}
	self, err := os.Stat(path)
	if err != nil {
		t.Fatal(err)
	}
	exe, err := os.Stat(filepath.Join(dir, filepath.Base(path)))
	if err != nil || !os.SameFile(self, exe) {
		t.Fatalf("wrong executable directory: %v", err)
	}
}
