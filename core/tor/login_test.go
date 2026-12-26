package tor

import (
	"context"
	"io"
	"net"
	"slices"
	"strings"
	"testing"
)

// The helper gets its login in the environment, and an earlier run's is not left in it.
func TestSocksLoginInTheEnvironment(t *testing.T) {
	t.Setenv(envSocksUser, "old")
	t.Setenv(envSocksPass, "old")
	env := socksEnv("new-user", "new-pass")
	for _, want := range []string{envSocksUser + "=new-user", envSocksPass + "=new-pass"} {
		if !slices.Contains(env, want) {
			t.Errorf("%s is missing", want)
		}
	}
	if slices.Contains(env, envSocksUser+"=old") || slices.Contains(env, envSocksPass+"=old") {
		t.Error("an earlier run's login is still there")
	}
}

// CheckCircuit logs in, and says so when the port refuses.
func TestCheckCircuitLogsIn(t *testing.T) {
	ln, err := net.Listen("tcp", "127.0.0.1:0")
	if err != nil {
		t.Fatal(err)
	}
	defer ln.Close()
	go func() {
		for {
			conn, err := ln.Accept()
			if err != nil {
				return
			}
			go func() {
				defer conn.Close()
				head := make([]byte, 3)
				if _, err := io.ReadFull(conn, head); err != nil || head[2] != 2 {
					return
				}
				_, _ = conn.Write([]byte{5, 2})
				login := make([]byte, 3+len("user")+len("pass"))
				if _, err := io.ReadFull(conn, login); err != nil {
					return
				}
				if string(login) != "\x01\x04user\x04pass" {
					_, _ = conn.Write([]byte{1, 1})
					return
				}
				_, _ = conn.Write([]byte{1, 0})
				req := make([]byte, 5+len("check.torproject.org")+2)
				if _, err := io.ReadFull(conn, req); err != nil {
					return
				}
				_, _ = conn.Write([]byte{5, 0, 0, 1, 0, 0, 0, 0, 0, 0})
			}()
		}
	}()
	if err := CheckCircuit(context.Background(), ln.Addr().String(), "user", "pass"); err != nil {
		t.Error(err)
	}
	if err := CheckCircuit(context.Background(), ln.Addr().String(), "user", "nope"); err == nil {
		t.Error("a refused login passed")
	}
}

// A login that does not fit the one-byte lengths is refused, not sent with a wrong length.
func TestLogInRefusesTooLong(t *testing.T) {
	long := strings.Repeat("x", 256)
	for _, login := range [][2]string{{long, "pass"}, {"user", long}} {
		client, server := net.Pipe()
		go func() {
			defer server.Close()
			_, _ = io.ReadFull(server, make([]byte, 3))
			_, _ = server.Write([]byte{5, 2})
			if n, _ := server.Read(make([]byte, 1)); n != 0 {
				t.Error("a login was sent")
			}
		}()
		if err := logIn(client, login[0], login[1]); err == nil {
			t.Error("a login over 255 bytes was accepted")
		}
		client.Close()
	}
}
