//go:build darwin

package piglitter

import (
	"context"
	"errors"
	"fmt"
	"os"
	"strings"

	"github.com/google/uuid"
	"golang.org/x/sys/unix"
)

func processBirth(pid int) (string, error) {
	process, err := unix.SysctlKinfoProc("kern.proc.pid", pid)
	if err != nil {
		if errors.Is(unix.Kill(pid, 0), unix.ESRCH) {
			return "", os.ErrNotExist
		}
		return "", err
	}
	start := process.Proc.P_starttime
	if int(process.Proc.P_pid) != pid || start.Sec <= 0 || start.Usec < 0 || start.Usec >= 1000000 {
		return "", errors.New("native process start time is invalid")
	}
	return fmt.Sprintf("darwin:%d:%d", start.Sec, start.Usec), nil
}

func processScope(pid int) (string, error) {
	before, err := processBirth(pid)
	if err != nil {
		return "", err
	}
	boot, err := unix.Sysctl("kern.bootsessionuuid")
	if err != nil {
		return "", err
	}
	bootID, err := uuid.Parse(strings.TrimSpace(boot))
	if err != nil || bootID == uuid.Nil {
		return "", errors.New("native process boot identity is invalid")
	}
	after, err := processBirth(pid)
	if err != nil || before != after {
		return "", errors.New("native process identity changed")
	}
	return "darwin:" + bootID.String(), nil
}

func processMatchesExecutable(pid int, birth, executable string) (bool, error) {
	path, err := processPath(pid, birth)
	if err != nil {
		return false, err
	}
	wanted, err := os.Stat(executable)
	if err != nil {
		return false, err
	}
	actual, err := os.Stat(path)
	if err != nil {
		return false, err
	}
	after, err := processBirth(pid)
	if err != nil || after != birth {
		return false, errors.New("native process identity changed")
	}
	return os.SameFile(wanted, actual), nil
}

func processDigest(ctx context.Context, pid int, birth string) (string, error) {
	path, err := processPath(pid, birth)
	if err != nil {
		return "", err
	}
	digest, err := executableDigest(ctx, path)
	if err != nil {
		return "", err
	}
	after, err := processBirth(pid)
	if err != nil || after != birth {
		return "", errors.New("native process identity changed during hashing")
	}
	return digest, nil
}
