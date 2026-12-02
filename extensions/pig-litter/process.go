package piglitter

import (
	"context"
	"crypto/sha256"
	"encoding/hex"
	"errors"
	"io"
	"os"
	"time"
)

type contextReader struct {
	ctx context.Context
	r   io.Reader
}

func (reader contextReader) Read(data []byte) (int, error) {
	if err := reader.ctx.Err(); err != nil {
		return 0, err
	}
	return reader.r.Read(data)
}

func executableDigest(ctx context.Context, path string) (string, error) {
	before, err := os.Lstat(path)
	if err != nil || !before.Mode().IsRegular() {
		return "", errors.New("native executable is not a regular file")
	}
	file, err := os.Open(path)
	if err != nil {
		return "", err
	}
	defer file.Close()
	opened, err := file.Stat()
	if err != nil || !os.SameFile(before, opened) {
		return "", errors.New("native executable changed while opening")
	}
	hash := sha256.New()
	if _, err := io.Copy(hash, contextReader{ctx: ctx, r: file}); err != nil {
		return "", err
	}
	after, err := os.Lstat(path)
	if err != nil || !after.Mode().IsRegular() || !os.SameFile(before, after) || before.Size() != after.Size() || !before.ModTime().Equal(after.ModTime()) {
		return "", errors.New("native executable changed during hashing")
	}
	return hex.EncodeToString(hash.Sum(nil)), nil
}

func verifyProcessExecutable(ctx context.Context, pid int, birth, executable, expected string) error {
	ctx, cancel := context.WithTimeout(ctx, 3*time.Second)
	defer cancel()
	ticker := time.NewTicker(20 * time.Millisecond)
	defer ticker.Stop()
	for {
		matches, err := processMatchesExecutable(pid, birth, executable)
		if err == nil && matches {
			digest, err := processDigest(ctx, pid, birth)
			if err == nil && digest == expected {
				return nil
			}
		}
		select {
		case <-ctx.Done():
			return errors.Join(errors.New("process executable identity did not match its launch"), ctx.Err())
		case <-ticker.C:
		}
	}
}
