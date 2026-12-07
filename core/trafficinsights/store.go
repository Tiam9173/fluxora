package trafficinsights

import (
	"encoding/json"
	"errors"
	"fmt"
	"io"
	"os"
	"path/filepath"
	"time"
)

const MaxStoreBytes = 16 << 20

// Store holds an OS advisory lock for its lifetime. A second Core may read the
// checkpoint, but cannot become another writer or overwrite a newer schema.
type Store struct {
	dir  string
	lock *os.File
}

func Open(dir string, now time.Time) (*Store, *Ledger, error) {
	if err := os.MkdirAll(dir, 0700); err != nil {
		return nil, nil, err
	}
	f, err := os.OpenFile(filepath.Join(dir, "writer.lock"), os.O_CREATE|os.O_RDWR, 0600)
	if err != nil {
		return nil, nil, err
	}
	if err = lockFile(f); err != nil {
		f.Close()
		return nil, nil, fmt.Errorf("statistics writer unavailable: %w", err)
	}
	s := &Store{dir: dir, lock: f}
	l, err := readLedger(filepath.Join(dir, "history.json"))
	if errors.Is(err, os.ErrNotExist) {
		if _, backupErr := os.Stat(filepath.Join(dir, "history.bak.json")); errors.Is(backupErr, os.ErrNotExist) {
			return s, New(now), nil
		}
	}
	if errors.Is(err, errVersion) {
		s.Close()
		return nil, nil, err
	}
	if err != nil {
		l, err = readLedger(filepath.Join(dir, "history.bak.json"))
		if err != nil {
			s.Close()
			return nil, nil, fmt.Errorf("statistics recovery unavailable: %w", err)
		}
		l.Warning = "recovered_checkpoint"
		l.Global.Partial = true
		l.AppsPartial = true
	}
	l.connections = map[string]cursor{}
	l.Global.Partial = true // unflushed tail and offline interval are not recoverable
	l.AppsPartial = true
	l.Prune(now)
	return s, l, nil
}

var errVersion = errors.New("unsupported statistics schema")

func readLedger(path string) (*Ledger, error) {
	f, err := os.Open(path)
	if err != nil {
		return nil, err
	}
	defer f.Close()
	data, err := io.ReadAll(io.LimitReader(f, MaxStoreBytes+1))
	if err != nil {
		return nil, err
	}
	if len(data) > MaxStoreBytes {
		return nil, errors.New("statistics size limit exceeded")
	}
	var l Ledger
	if err = json.Unmarshal(data, &l); err != nil {
		return nil, err
	}
	if l.Version != Version {
		return nil, errVersion
	}
	if l.Global.Days == nil || l.Global.Hours == nil || l.Global.Months == nil || l.Apps == nil || !l.Global.Total.valid() || !l.Session.valid() || l.Since.IsZero() {
		return nil, errors.New("invalid statistics checkpoint")
	}
	validate := func(h History) bool {
		if !h.Total.valid() || !h.Unassigned.valid() || h.Days == nil || h.Months == nil {
			return false
		}
		for _, m := range []map[string]*Bucket{h.Days, h.Hours, h.Months} {
			for _, b := range m {
				if b == nil || !b.Bytes.valid() {
					return false
				}
			}
		}
		return true
	}
	if !validate(l.Global) || len(l.Apps) > MaxApps {
		return nil, errors.New("invalid statistics history")
	}
	for _, a := range l.Apps {
		if a == nil || !validate(a.History) || !a.Session.valid() {
			return nil, errors.New("invalid application history")
		}
	}
	return &l, nil
}
func (s *Store) Save(l *Ledger) error {
	data, err := json.Marshal(l)
	if err != nil {
		return err
	}
	if len(data) > MaxStoreBytes {
		return errors.New("statistics size limit exceeded")
	}
	// Both files receive the same checkpoint. Recovery cannot resurrect records
	// removed by a successful privacy operation.
	if err = atomicWrite(filepath.Join(s.dir, "history.bak.json"), data); err != nil {
		return err
	}
	return atomicWrite(filepath.Join(s.dir, "history.json"), data)
}
func atomicWrite(path string, data []byte) error {
	f, err := os.CreateTemp(filepath.Dir(path), ".traffic-*")
	if err != nil {
		return err
	}
	name := f.Name()
	defer os.Remove(name)
	if err = f.Chmod(0600); err == nil {
		_, err = f.Write(data)
	}
	if err == nil {
		err = f.Sync()
	}
	closeErr := f.Close()
	if err == nil {
		err = closeErr
	}
	if err != nil {
		return err
	}
	return replaceFile(name, path)
}
func (s *Store) Close() error {
	if s == nil || s.lock == nil {
		return nil
	}
	err := s.lock.Close()
	s.lock = nil
	return err
}
