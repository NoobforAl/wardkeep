// Package testport picks ports for the servers that tests start.
package testport

import (
	"math/rand/v2"
	"net"
	"strconv"
	"sync"
	"testing"
)

// taken are the ports handed out so far, so that no two servers of a test get the same one.
var taken sync.Map

// Free returns a port free for both TCP and UDP. It stays below the ports the system gives to outgoing connections
// (from 32768 on Linux, 49152 on Windows): one of those can be taken by any connection between this check and the
// start of the server, or lie in a range that Windows has reserved for only one of the two protocols.
func Free(t testing.TB) int {
	t.Helper()
	for range 200 {
		port := 20000 + rand.IntN(12000) //nolint:gosec // G404: a port to try, not a secret
		if _, used := taken.LoadOrStore(port, true); used {
			continue
		}
		addr := net.JoinHostPort("0.0.0.0", strconv.Itoa(port))
		l, err := net.Listen("tcp", addr)
		if err != nil {
			continue
		}
		c, err := net.ListenPacket("udp", addr)
		_ = l.Close()
		if err == nil {
			_ = c.Close()
			return port
		}
	}
	t.Fatal("no free port")
	return 0
}
