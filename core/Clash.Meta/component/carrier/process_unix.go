//go:build unix

package carrier

import (
	"os"
	"os/exec"
	"sync"
	"syscall"
)

func privileged() bool {
	return os.Geteuid() == 0 || os.Getuid() != os.Geteuid() || os.Getgid() != os.Getegid()
}

func startProcess(cmd *exec.Cmd) (func(), error) {
	cmd.SysProcAttr = &syscall.SysProcAttr{Setpgid: true}
	if err := cmd.Start(); err != nil {
		return nil, err
	}
	// A transport may outlive Aether. Signal its group even if Wait already
	// reaped the group leader, and never signal the same PGID twice.
	group := -cmd.Process.Pid
	var once sync.Once
	return func() {
		once.Do(func() { _ = syscall.Kill(group, syscall.SIGKILL) })
	}, nil
}
