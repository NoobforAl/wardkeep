//go:build with_quic && with_utls && with_wireguard && with_gvisor

package runtime

import (
	"io"
	"net"
	"net/http"
	"net/http/httptest"
	"net/url"
	"strconv"
	"sync/atomic"
	"testing"
	"time"

	"github.com/NoobforAl/wardkeep/core/engine"
	"github.com/NoobforAl/wardkeep/core/importer"
	"github.com/NoobforAl/wardkeep/core/singbox"
	"github.com/NoobforAl/wardkeep/server/serverconf"
	"github.com/NoobforAl/wardkeep/server/store"
)

// A user gets the internet through the server, not the server's own services and networks: not by address, not in
// IPv6 spelling, and not by a name that points there. With LAN access on, all of them work (which also shows that
// the refusals are not just a broken connection).
func TestUsersReachOnlyTheInternet(t *testing.T) {
	s, srv := setup(t)
	var hits atomic.Int32
	web := httptest.NewUnstartedServer(http.HandlerFunc(func(w http.ResponseWriter, _ *http.Request) {
		hits.Add(1)
		_, _ = io.WriteString(w, "secret")
	}))
	web.Listener.Close()
	var err error
	if web.Listener, err = net.Listen("tcp4", "0.0.0.0:0"); err != nil {
		t.Fatal(err)
	}
	web.Start()
	defer web.Close()
	port := strconv.Itoa(web.Listener.Addr().(*net.TCPAddr).Port)
	hosts := []string{"127.0.0.1", lanIPv4(t), "localhost", "::ffff:127.0.0.1"}

	st, err := s.Load()
	if err != nil {
		t.Fatal(err)
	}
	body, err := serverconf.SingBoxSubscription(st, s, st.User("alice"))
	if err != nil {
		t.Fatal(err)
	}
	res, err := importer.Import(string(body))
	if err != nil {
		t.Fatal(err)
	}

	for _, open := range []bool{true, false} {
		if err := s.Update(func(st *store.State) error { st.Server.LANAccess = open; return nil }); err != nil {
			t.Fatal(err)
		}
		if err := srv.Reload(); err != nil {
			t.Fatal(err)
		}
		tried := 0
		for _, p := range res.Profiles {
			if p.Protocol != "shadowsocks" && p.Protocol != "trojan" && p.Protocol != "hysteria2" && p.Protocol != "vless" {
				continue // one route table serves them all; these cover TCP, TLS, QUIC and Reality
			}
			tried++
			proxyPort := freeTCP(t)
			e := engine.New(engine.Config{DataDir: tempDir(t), SkipHandshake: true})
			if err := e.Start(p.AsSlice(), singbox.Options{ListenPort: proxyPort, LogLevel: "error", ProxyPrivate: true, Selected: p.ID}); err != nil {
				t.Fatal(err)
			}
			proxy, _ := url.Parse("socks5://127.0.0.1:" + strconv.Itoa(proxyPort))
			client := &http.Client{Transport: &http.Transport{Proxy: http.ProxyURL(proxy), DisableKeepAlives: true}, Timeout: 5 * time.Second}
			for _, host := range hosts {
				before := hits.Load()
				resp, err := client.Get("http://" + net.JoinHostPort(host, port) + "/")
				if err == nil {
					resp.Body.Close()
				}
				if reached := hits.Load() != before; reached != open {
					t.Errorf("%s to %s with LAN access %v: reached = %v (%v)", p.Name, host, open, reached, err)
				}
			}
			_ = e.Stop()
		}
		if tried < 4 {
			t.Fatalf("only %d protocols tried", tried)
		}
	}
}
