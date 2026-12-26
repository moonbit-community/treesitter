package sample

import (
	"crypto/md5"
	"crypto/sha256"
	"crypto/tls"
	"fmt"
	"os/exec"
)

func tlsConfigs() (*tls.Config, *tls.Config) {
	// ruleid: tls-skip-verify
	bad := &tls.Config{MinVersion: tls.VersionTLS12, InsecureSkipVerify: true}
	// ok: tls-skip-verify
	good := &tls.Config{MinVersion: tls.VersionTLS12, InsecureSkipVerify: false}
	return bad, good
}

func hashes(data []byte) {
	// ruleid: weak-hash-md5
	_ = md5.New()
	// ruleid: weak-hash-md5
	_ = md5.Sum(data)
	// ok: weak-hash-md5
	_ = sha256.Sum256(data)
}

func comparisons(a, b int) (bool, bool, bool) {
	// ruleid: self-comparison
	same := a == a
	// ok: self-comparison
	diff := a == b
	// ok: self-comparison
	always := 1 == 1
	return same, diff, always
}

func formatting(name string) (string, string) {
	// ruleid: sprint-redundant
	s1 := fmt.Sprintf("%s", name)
	// ok: sprint-redundant
	s2 := fmt.Sprintf("hello %s", name)
	return s1, s2
}

func commands(arg string) {
	// ruleid: exec-shell-command
	_ = exec.Command("sh", "-c", arg)
	// ruleid: exec-shell-command
	_ = exec.Command("bash", "-c", arg)
	// ok: exec-shell-command
	_ = exec.Command("ls", "-la", arg)
}

func checkErr(err error) {
	// ruleid: empty-error-branch
	if err != nil {}
	// ok: empty-error-branch
	if err != nil {
		fmt.Println(err)
	}
}
