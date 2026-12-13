package mesh

import (
	"errors"
	"os"
	"path/filepath"
	"regexp"
	"strings"
	"sync"
)

var validID = regexp.MustCompile(`^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$`)

func RejectUnmanagedState(home, path string) error {
	root, err := existingPath(filepath.Join(home, "mesh"))
	if err != nil {
		return err
	}
	resolved, err := existingPath(path)
	if err != nil {
		return err
	}
	rel, err := filepath.Rel(root, resolved)
	if err == nil && rel != ".." && !strings.HasPrefix(rel, ".."+string(filepath.Separator)) {
		return errors.New("local mesh storage is reserved for managed identities")
	}
	return nil
}

// Resolve the nearest existing ancestor without creating candidate state. A
// linked parent must not alias managed storage and bypass its identity lease.
func existingPath(path string) (string, error) {
	absolute, err := filepath.Abs(path)
	if err != nil {
		return "", err
	}
	for parent := absolute; ; parent = filepath.Dir(parent) {
		if _, err := os.Lstat(parent); err == nil {
			resolved, err := filepath.EvalSymlinks(parent)
			if err != nil {
				return "", err
			}
			rel, err := filepath.Rel(parent, absolute)
			return filepath.Join(resolved, rel), err
		} else if !os.IsNotExist(err) {
			return "", err
		}
		if filepath.Dir(parent) == parent {
			return "", errors.New("mesh storage root is inaccessible")
		}
	}
}

// ResolveHome accepts system-owned ancestor aliases, such as Android /data/data
// and macOS /var. The application root itself must remain a real directory.
// Resolve only this trusted boundary, never mesh children, whose links must be
// rejected. Missing roots are resolved without creating candidate state.
func ResolveHome(home string) (string, error) {
	home, err := filepath.Abs(home)
	if err != nil {
		return "", err
	}
	info, err := os.Lstat(home)
	if err != nil && !os.IsNotExist(err) {
		return "", err
	}
	if err == nil && (!info.IsDir() || info.Mode()&os.ModeSymlink != 0 || redirected(info)) {
		return "", errors.New("mesh storage root is not a regular directory")
	}
	return existingPath(home)
}

// IdentityPath only validates; candidates must never create persistent state.
func IdentityPath(home, id string) (string, error) {
	if !validID.MatchString(id) {
		return "", errors.New("invalid mesh identity")
	}
	root, err := ResolveHome(home)
	if err != nil {
		return "", err
	}
	path := filepath.Join(root, "mesh", "identities", id)
	if err := checkPath(path); err != nil {
		return "", err
	}
	return path, nil
}

func checkPath(path string) error {
	for current := path; ; current = filepath.Dir(current) {
		info, err := os.Lstat(current)
		if err != nil && !os.IsNotExist(err) {
			return err
		}
		if err == nil {
			if info.Mode()&os.ModeSymlink != 0 || redirected(info) {
				return errors.New("mesh path is redirected")
			}
			if current != path && !info.IsDir() {
				return errors.New("mesh parent is not a directory")
			}
		}
		if filepath.Dir(current) == current {
			return nil
		}
	}
}

type IdentityLease struct {
	Path string
	file *os.File
	once sync.Once
	err  error
}

// The OS lock also excludes another Core process. It is released only after
// the caller has closed its runtime, and is automatically released on a crash.
func AcquireIdentity(home, id string) (*IdentityLease, error) {
	home, err := ResolveHome(home)
	if err != nil {
		return nil, err
	}
	path, err := IdentityPath(home, id)
	if err != nil {
		return nil, err
	}
	f, err := lockIdentityControl(home, id)
	if err != nil {
		return nil, err
	}
	accepted := false
	defer func() {
		if !accepted {
			f.Close()
		}
	}()
	if err = os.MkdirAll(path, 0700); err != nil {
		return nil, err
	}
	if err = checkPath(path); err != nil {
		return nil, err
	}
	// tsnet opens its own state files. Reject pre-existing links anywhere in
	// this private directory before handing it to the runtime.
	err = filepath.WalkDir(path, func(name string, entry os.DirEntry, walkErr error) error {
		if walkErr != nil {
			return walkErr
		}
		return checkPath(name)
	})
	if err != nil {
		return nil, err
	}
	accepted = true
	return &IdentityLease{Path: path, file: f}, nil
}

// The lease file stays outside the identity directory, so deleting a stopped
// identity cannot race with another process opening the same directory.
func lockIdentityControl(home, id string) (*os.File, error) {
	path := filepath.Join(home, "mesh", "locks", id+".lock")
	if err := checkPath(path); err != nil {
		return nil, err
	}
	if err := os.MkdirAll(filepath.Dir(path), 0700); err != nil {
		return nil, err
	}
	if err := checkPath(path); err != nil {
		return nil, err
	}
	f, err := lockIdentity(path)
	if err != nil {
		return nil, errors.New("mesh identity is in use or inaccessible")
	}
	return f, nil
}

// RemoveIdentity accepts only a UUID below the controlled root and refuses
// links or an active lease. It never starts a network runtime.
func RemoveIdentity(home, id string) error {
	home, err := ResolveHome(home)
	if err != nil {
		return err
	}
	path, err := IdentityPath(home, id)
	if err != nil {
		return err
	}
	if _, err = os.Lstat(path); os.IsNotExist(err) {
		return nil
	} else if err != nil {
		return err
	}
	f, err := lockIdentityControl(home, id)
	if err != nil {
		return err
	}
	defer f.Close()
	if err = filepath.WalkDir(path, func(name string, _ os.DirEntry, walkErr error) error {
		if walkErr != nil {
			return walkErr
		}
		return checkPath(name)
	}); err != nil {
		return err
	}
	return os.RemoveAll(path)
}

func (l *IdentityLease) Close() error {
	l.once.Do(func() { l.err = l.file.Close() })
	return l.err
}
