package mesh

import (
	"bufio"
	"context"
	"fmt"
	"os"
	"os/exec"
	"path/filepath"
	"sync"
	"testing"
	"time"
)

const fixtureID = "2a885cae-0f02-46c2-a338-f910dc135397"

func identityTestHome(t *testing.T) string {
	t.Helper()
	return t.TempDir()
}

func TestIdentityLeaseRecoversAfterProcessExit(t *testing.T) {
	const childHome = "FLUXORA_MESH_LOCK_TEST_HOME"
	if home := os.Getenv(childHome); home != "" {
		lease, err := AcquireIdentity(home, fixtureID)
		if err != nil {
			t.Fatal(err)
		}
		defer lease.Close()
		fmt.Println("identity-locked")
		_, _ = os.Stdin.Read(make([]byte, 1))
		return
	}
	home := t.TempDir()
	ctx, cancel := context.WithTimeout(context.Background(), 10*time.Second)
	defer cancel()
	child := exec.CommandContext(ctx, os.Args[0], "-test.run=^TestIdentityLeaseRecoversAfterProcessExit$")
	child.Env = append(os.Environ(), childHome+"="+home)
	stdout, err := child.StdoutPipe()
	if err != nil {
		t.Fatal(err)
	}
	stdin, err := child.StdinPipe()
	if err != nil {
		t.Fatal(err)
	}
	defer stdin.Close()
	if err = child.Start(); err != nil {
		t.Fatal(err)
	}
	defer func() {
		if child.ProcessState == nil {
			_ = child.Process.Kill()
			_ = child.Wait()
		}
	}()
	ready := make(chan string, 1)
	go func() {
		line, _ := bufio.NewReader(stdout).ReadString('\n')
		ready <- line
	}()
	select {
	case line := <-ready:
		if line != "identity-locked\n" {
			t.Fatalf("child did not acquire identity: %q", line)
		}
	case <-ctx.Done():
		t.Fatal("child identity lease timed out")
	}
	if duplicate, err := AcquireIdentity(home, fixtureID); err == nil {
		duplicate.Close()
		t.Fatal("another process acquired the active identity")
	}
	if err := RemoveIdentity(home, fixtureID); err == nil {
		t.Fatal("removed another process's active identity")
	}
	path, err := IdentityPath(home, fixtureID)
	if err != nil {
		t.Fatal(err)
	}
	sentinel := filepath.Join(path, "fixture-state")
	if err = os.WriteFile(sentinel, []byte("preserved"), 0600); err != nil {
		t.Fatal(err)
	}
	started := time.Now()
	if err = child.Process.Kill(); err != nil {
		t.Fatal(err)
	}
	_ = child.Wait() // Simulate a crash: the child cannot run its lease defer.
	next, err := AcquireIdentity(home, fixtureID)
	if err != nil {
		t.Fatal("crashed process retained identity lock", err)
	}
	defer next.Close()
	if data, err := os.ReadFile(sentinel); err != nil || string(data) != "preserved" {
		t.Fatal("identity state changed during crash recovery", err)
	}
	t.Logf("OS identity lease recovered after child exit in %s; state preserved", time.Since(started))
}

func TestIdentitySystemAncestorAlias(t *testing.T) {
	for _, missingHome := range []bool{false, true} {
		t.Run(map[bool]string{false: "existing-home", true: "new-home"}[missingHome], func(t *testing.T) {
			root := t.TempDir()
			physical := filepath.Join(root, "user", "0")
			if err := os.MkdirAll(physical, 0700); err != nil {
				t.Fatal(err)
			}
			alias := filepath.Join(root, "data")
			if err := os.Symlink(physical, alias); err != nil {
				t.Fatal(err)
			}
			home := filepath.Join(alias, "app", "files")
			if !missingHome {
				if err := os.MkdirAll(home, 0700); err != nil {
					t.Fatal(err)
				}
			}
			path, err := IdentityPath(home, fixtureID)
			if err != nil {
				t.Fatal(err)
			}
			if _, err := os.Stat(filepath.Join(home, "mesh")); !os.IsNotExist(err) {
				t.Fatal("candidate created mesh state", err)
			}
			owner, err := AcquireIdentity(home, fixtureID)
			if err != nil {
				t.Fatal(err)
			}
			defer owner.Close()
			physicalHome, err := filepath.EvalSymlinks(home)
			if err != nil {
				t.Fatal(err)
			}
			if path != filepath.Join(physicalHome, "mesh", "identities", fixtureID) {
				t.Fatal("identity path is not canonical", path)
			}
			if duplicate, err := AcquireIdentity(physicalHome, fixtureID); err == nil {
				duplicate.Close()
				t.Fatal("alias bypassed identity lease")
			}
			if err := RemoveIdentity(physicalHome, fixtureID); err == nil {
				t.Fatal("alias removed active identity")
			}
			if err := SaveAuthIntent(owner.Path, "test-key", true); err != nil {
				t.Fatal(err)
			}
			state, err := ReadAuthState(owner.Path)
			if err != nil || state.EffectiveKey("test-key") != "" {
				t.Fatal("logout intent lost", err)
			}
			if err := owner.Close(); err != nil {
				t.Fatal(err)
			}
			next, err := AcquireIdentity(physicalHome, fixtureID)
			if err != nil {
				t.Fatal(err)
			}
			if next.Path != path {
				t.Fatal("alias changed identity")
			}
			next.Close()
			if err := RemoveIdentity(home, fixtureID); err != nil {
				t.Fatal(err)
			}
			if _, err := os.Stat(path); !os.IsNotExist(err) {
				t.Fatal("identity was not removed", err)
			}
		})
	}
}

func TestIdentitySystemAliasRejectsInternalLinks(t *testing.T) {
	for _, target := range []string{"mesh", "mesh/locks", "mesh/locks/" + fixtureID + ".lock", "mesh/identities", "mesh/identities/" + fixtureID, "mesh/identities/" + fixtureID + "/auth-intent.json"} {
		t.Run(target, func(t *testing.T) {
			root := t.TempDir()
			physical := filepath.Join(root, "user", "0")
			if err := os.MkdirAll(filepath.Join(physical, "app"), 0700); err != nil {
				t.Fatal(err)
			}
			alias := filepath.Join(root, "data")
			if err := os.Symlink(physical, alias); err != nil {
				t.Fatal(err)
			}
			home := filepath.Join(alias, "app")
			outside := t.TempDir()
			sentinel := filepath.Join(outside, "sentinel")
			if err := os.WriteFile(sentinel, []byte("untouched"), 0600); err != nil {
				t.Fatal(err)
			}
			link := filepath.Join(home, filepath.FromSlash(target))
			if err := os.MkdirAll(filepath.Dir(link), 0700); err != nil {
				t.Fatal(err)
			}
			dest := outside
			if filepath.Ext(link) != "" {
				dest = sentinel
			}
			if err := os.Symlink(dest, link); err != nil {
				t.Fatal(err)
			}
			if owner, err := AcquireIdentity(home, fixtureID); err == nil {
				owner.Close()
				t.Fatal("accepted internal link")
			}
			if data, err := os.ReadFile(sentinel); err != nil || string(data) != "untouched" {
				t.Fatal("modified external state", err)
			}
			if err := os.Remove(link); err != nil {
				t.Fatal(err)
			}
			owner, err := AcquireIdentity(home, fixtureID)
			if err != nil {
				t.Fatal("retry did not recover", err)
			}
			owner.Close()
		})
	}
}

func TestIdentityValidationHasNoSideEffects(t *testing.T) {
	home := identityTestHome(t)
	path, err := IdentityPath(home, fixtureID)
	if err != nil {
		t.Fatal(err)
	}
	if _, err := os.Stat(path); !os.IsNotExist(err) {
		t.Fatal("validation created an identity")
	}
	for _, id := range []string{"../outside", "", fixtureID + "/..", "C:\\outside"} {
		if _, err := IdentityPath(home, id); err == nil {
			t.Fatalf("accepted %q", id)
		}
	}
}

func TestIdentityExclusiveLeaseAndRecovery(t *testing.T) {
	home := identityTestHome(t)
	owner, err := AcquireIdentity(home, fixtureID)
	if err != nil {
		t.Fatal(err)
	}
	var wg sync.WaitGroup
	for i := 0; i < 16; i++ {
		wg.Add(1)
		go func() {
			defer wg.Done()
			if duplicate, err := AcquireIdentity(home, fixtureID); err == nil {
				duplicate.Close()
				t.Error("duplicate runtime acquired identity")
			}
		}()
	}
	wg.Wait()
	if err = owner.Close(); err != nil {
		t.Fatal(err)
	}
	if err = owner.Close(); err != nil {
		t.Fatal(err)
	}
	next, err := AcquireIdentity(home, fixtureID)
	if err != nil {
		t.Fatal(err)
	}
	defer next.Close()
	if next.Path != owner.Path {
		t.Fatal("identity changed on restart")
	}
}

func TestIdentityRejectsLinkedState(t *testing.T) {
	home := identityTestHome(t)
	other := t.TempDir()
	if err := os.MkdirAll(filepath.Join(home, "mesh", "identities"), 0700); err != nil {
		t.Fatal(err)
	}
	link := filepath.Join(home, "mesh", "identities", fixtureID)
	if err := os.Symlink(other, link); err != nil {
		t.Fatal("cannot verify symlink boundary: ", err)
	}
	if _, err := AcquireIdentity(home, fixtureID); err == nil {
		t.Fatal("accepted linked identity")
	}
}

func TestIdentityRejectsUnmanagedAlias(t *testing.T) {
	home := identityTestHome(t)
	managed := filepath.Join(home, "mesh", "identities")
	if err := os.MkdirAll(managed, 0700); err != nil {
		t.Fatal(err)
	}
	alias := filepath.Join(home, "alias")
	if err := os.Symlink(managed, alias); err != nil {
		t.Fatal(err)
	}
	if err := RejectUnmanagedState(home, filepath.Join(alias, fixtureID)); err == nil {
		t.Fatal("unmanaged node can bypass identity lease through linked parent")
	}
	if err := RejectUnmanagedState(home, filepath.Join(home, "ordinary", "tailscale")); err != nil {
		t.Fatal("ordinary node outside managed storage was rejected", err)
	}
}

func TestIdentityRemovalWaitsForOwnerAndKeepsOtherIdentities(t *testing.T) {
	home := identityTestHome(t)
	owner, err := AcquireIdentity(home, fixtureID)
	if err != nil {
		t.Fatal(err)
	}
	otherID := "5f2c053e-9525-48f3-8f20-5104b8a8d002"
	other, err := AcquireIdentity(home, otherID)
	if err != nil {
		t.Fatal(err)
	}
	defer other.Close()
	if err := RemoveIdentity(home, fixtureID); err == nil {
		t.Fatal("removed active identity")
	}
	if err := owner.Close(); err != nil {
		t.Fatal(err)
	}
	if err := RemoveIdentity(home, fixtureID); err != nil {
		t.Fatal(err)
	}
	if _, err := os.Stat(owner.Path); !os.IsNotExist(err) {
		t.Fatal("identity still exists", err)
	}
	if _, err := os.Stat(other.Path); err != nil {
		t.Fatal("removed unrelated identity", err)
	}
	if err := RemoveIdentity(home, "../outside"); err == nil {
		t.Fatal("accepted traversal")
	}
	if err := RemoveIdentity(home, fixtureID); err != nil {
		t.Fatal("removal is not idempotent", err)
	}
}
