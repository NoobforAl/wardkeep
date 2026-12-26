package tor

import (
	"errors"
	"net"
	"strings"
	"testing"
	"time"

	"golang.org/x/net/proxy"
)

// dialThroughTransport does what Arti does: it asks a transport's port for a bridge, with the bridge's arguments as the
// SOCKS login.
func dialThroughTransport(t *testing.T, port, target, args string) {
	t.Helper()
	d, err := proxy.SOCKS5("tcp", port, &proxy.Auth{User: args[:len(args)/2], Password: args[len(args)/2:]}, proxy.Direct)
	if err != nil {
		t.Fatal(err)
	}
	if conn, err := d.Dial("tcp", target); err == nil {
		conn.Close()
	}
}

// Every app on the device can reach the transports' ports, and what they dial goes around the VPN: they may only ever
// connect to the user's own bridges, or an app could tell its own server the real address.
func TestTransportsOnlyDialTheBridges(t *testing.T) {
	const (
		addr     = "192.0.2.10:443"
		stranger = "192.0.2.66:443"
		cert     = "ssH+9rP8dG2NLDN2XuFw63hIO/9MNNinLmxQDpVa+7kTOa9/m+tGWT1SmSYpQ9uTBGa6Hw"
		other    = "sT+NEb0rBtuzVDzBXcrBlGNFVMd7dKJBE8bkkQAZQJP0NmqEFsPOPJxHrAlhS1cjKJxQVw"
	)
	bridge := "obfs4 " + addr + " 0123456789ABCDEF0123456789ABCDEF01234567 cert=" + cert + " iat-mode=0"
	dialed := make(chan string, 8)
	dial := func(_, address string) (net.Conn, error) {
		dialed <- address
		return nil, errors.New("not in a test")
	}
	pts, err := StartTransports(t.TempDir(), []string{"obfs4"}, []string{bridge}, dial)
	if err != nil {
		t.Fatal(err)
	}
	defer pts.Close()
	args := func(cert string) string { return strings.Join([]string{"cert=" + cert, "iat-mode=0"}, ";") }
	for _, c := range []struct {
		name, target, args string
		want               bool
	}{
		{"the user's bridge", addr, args(cert), true},
		{"another server", stranger, args(cert), false},
		{"the bridge's address with other keys", addr, args(other), false},
	} {
		dialThroughTransport(t, pts.Addrs["obfs4"], c.target, c.args)
		select {
		case got := <-dialed:
			if !c.want {
				t.Errorf("%s: the transport connected to %s", c.name, got)
			}
		case <-time.After(300 * time.Millisecond):
			if c.want {
				t.Errorf("%s: the transport did not connect", c.name)
			}
		}
	}
}
