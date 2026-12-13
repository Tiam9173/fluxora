//go:build linux || android || darwin || freebsd || openbsd || netbsd

package mesh

import (
	"golang.org/x/sys/unix"
	"os"
)

func redirected(os.FileInfo) bool { return false }
func lockIdentity(path string) (*os.File, error) {
	fd, err := unix.Open(path, unix.O_CREAT|unix.O_RDWR|unix.O_CLOEXEC|unix.O_NOFOLLOW, 0600)
	if err != nil {
		return nil, err
	}
	if err = unix.Flock(fd, unix.LOCK_EX|unix.LOCK_NB); err != nil {
		unix.Close(fd)
		return nil, err
	}
	return os.NewFile(uintptr(fd), path), nil
}
