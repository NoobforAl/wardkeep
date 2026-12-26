//go:build with_quic && with_utls && with_wireguard && with_gvisor

package engine

import (
	"fmt"
	"io"
	"net"
	"net/http"
	"net/url"
	"strconv"
	"strings"
	"testing"
	"time"

	"github.com/NoobforAl/wardkeep/core/importer"
	"github.com/NoobforAl/wardkeep/core/profile"
	"github.com/NoobforAl/wardkeep/core/singbox"
	"github.com/NoobforAl/wardkeep/core/usage"
)

const limitBody = 200_000

// limitRig is an engine with two real servers and a web page of limitBody bytes on each of two addresses.
type limitRig struct {
	e        *Engine
	profiles []*profile.Profile
	opts     singbox.Options
	web      string
	around   string // the same page, on the bypass list
}

func newLimitRig(t *testing.T) *limitRig {
	t.Helper()
	page := func(host string) string {
		ln, err := net.Listen("tcp", net.JoinHostPort(host, "0"))
		if err != nil {
			t.Skipf("cannot listen on %s: %v", host, err)
		}
		srv := &http.Server{Handler: http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
			if r.URL.Path == "/data" {
				io.WriteString(w, strings.Repeat("x", limitBody))
			}
		})}
		go srv.Serve(ln)
		t.Cleanup(func() { srv.Close() })
		return ln.Addr().String()
	}
	r := &limitRig{web: page("127.0.0.1"), around: page("127.0.0.2")}
	var links []string
	for _, name := range []string{"one", "two"} {
		port := freePort(t)
		startServer(t, map[string]any{
			"type": "shadowsocks", "listen": "127.0.0.1", "listen_port": port,
			"method": "aes-128-gcm", "password": "pw", "network": "tcp",
		})
		links = append(links, fmt.Sprintf("ss://aes-128-gcm:pw@127.0.0.1:%d#%s", port, name))
	}
	res, err := importer.Import(strings.Join(links, "\n"))
	if err != nil {
		t.Fatal(err)
	}
	r.profiles = res.Profiles
	bypass, _ := singbox.ParseBypassList("127.0.0.2")
	r.opts = singbox.Options{
		ListenPort: freePort(t), LogLevel: "error", Selected: r.profiles[0].ID,
		TestURL: "http://" + r.web + "/probe", ProxyPrivate: true, Bypass: bypass,
	}
	r.e = New(Config{DataDir: tempDir(t), CertificateStore: "mozilla"})
	t.Cleanup(func() { r.e.Stop() })
	return r
}

func (r *limitRig) get(t *testing.T, addr string) error {
	t.Helper()
	proxy, _ := url.Parse("socks5://127.0.0.1:" + strconv.Itoa(r.opts.ListenPort))
	client := &http.Client{Transport: &http.Transport{Proxy: http.ProxyURL(proxy), DisableKeepAlives: true}, Timeout: 10 * time.Second}
	resp, err := client.Get("http://" + addr + "/data")
	if err != nil {
		return err
	}
	defer resp.Body.Close()
	_, err = io.Copy(io.Discard, resp.Body)
	return err
}

func (r *limitRig) wait(t *testing.T, what string, ok func(State) bool) State {
	t.Helper()
	for end := time.Now().Add(15 * time.Second); time.Now().Before(end); time.Sleep(50 * time.Millisecond) {
		if s := r.e.State(); ok(s) {
			return s
		}
	}
	t.Fatalf("%s: still %+v", what, r.e.State())
	return State{}
}

func running(s State) bool { return s.Status == StatusRunning }

func (r *limitRig) limit(t *testing.T, bytes int64, action usage.Action, servers ...int) {
	t.Helper()
	limits := map[string]usage.Limit{}
	for _, i := range servers {
		limits[r.profiles[i].ID] = usage.Limit{Bytes: bytes, Period: usage.Day, Action: action}
	}
	if err := r.e.Usage().SetLimits(limits); err != nil {
		t.Fatal(err)
	}
}

// What goes through the server is counted for it, under "auto" too; what goes around the VPN is not.
func TestUsageIsCountedPerServer(t *testing.T) {
	r := newLimitRig(t)
	one := r.profiles[0].ID
	if err := r.e.Start(r.profiles[:1], r.opts); err != nil {
		t.Fatal(err)
	}
	r.wait(t, "connect", running)
	if err := r.get(t, r.around); err != nil {
		t.Fatal(err)
	}
	time.Sleep(1500 * time.Millisecond)
	if n := r.e.Usage().Now(one); n.Total.Total() > 5000 {
		t.Fatalf("traffic around the VPN was counted: %+v", n)
	}
	for i, tag := range []string{one, singbox.TagAuto} {
		if err := r.e.Select(tag); err != nil {
			t.Fatal(err)
		}
		if err := r.get(t, r.web); err != nil {
			t.Fatal(err)
		}
		want := int64(limitBody * (i + 1))
		s := r.wait(t, "count for "+tag, func(s State) bool { return s.Usage != nil && s.Usage.Today.Down >= want })
		if s.Usage.ID != one || s.Usage.Today.Down > want+20_000 || s.Usage.Today.Up <= 0 || s.Usage.Month != s.Usage.Today {
			t.Fatalf("%s: %+v", tag, s.Usage)
		}
	}
}

// Without another server the VPN stops, and does not start again until the limit allows it.
func TestLimitStopsTheTunnel(t *testing.T) {
	r := newLimitRig(t)
	r.opts.Failover = true
	r.limit(t, limitBody/2, usage.Stop, 0)
	if err := r.e.Start(r.profiles[:1], r.opts); err != nil {
		t.Fatal(err)
	}
	r.wait(t, "connect", running)
	_ = r.get(t, r.web)
	s := r.wait(t, "stop", func(s State) bool { return s.Status == StatusError })
	if s.ErrorCode != ErrDataLimit || s.Selected != r.profiles[0].ID {
		t.Fatalf("state = %+v", s)
	}
	if err := r.get(t, r.web); err == nil {
		t.Fatal("the tunnel still carries traffic")
	}
	for _, selected := range []string{r.profiles[0].ID, singbox.TagAuto} {
		r.opts.Selected = selected
		if err := r.e.Start(r.profiles[:1], r.opts); err == nil {
			t.Fatalf("%s: connected over the limit", selected)
		}
		if s := r.e.State(); s.Status != StatusError || s.ErrorCode != ErrDataLimit {
			t.Fatalf("%s: %+v", selected, s)
		}
	}
	r.limit(t, limitBody*10, usage.Stop, 0)
	if err := r.e.Start(r.profiles[:1], r.opts); err != nil {
		t.Fatal(err)
	}
	r.wait(t, "connect with a higher limit", running)
}

// With failover the next server takes over; one that only warns goes on.
func TestLimitMovesToTheNextServer(t *testing.T) {
	r := newLimitRig(t)
	one, two := r.profiles[0].ID, r.profiles[1].ID
	r.opts.Failover = true
	r.limit(t, limitBody/2, usage.Stop, 0)
	if err := r.e.Start(r.profiles, r.opts); err != nil {
		t.Fatal(err)
	}
	r.wait(t, "connect", running)
	_ = r.get(t, r.web)
	s := r.wait(t, "switch", func(s State) bool { return running(s) && s.Selected == two })
	if s.Failover == nil || s.Failover.From != one || s.Failover.To != two || s.Failover.Code != ErrDataLimit {
		t.Fatalf("failover = %+v", s.Failover)
	}
	if err := r.e.Select(one); err == nil {
		t.Fatal("went back to a server over its limit")
	}
	r.limit(t, limitBody/2, usage.Warn, 1)
	if err := r.get(t, r.web); err != nil {
		t.Fatal(err)
	}
	r.wait(t, "count", func(s State) bool { return s.Usage != nil && s.Usage.ID == two && s.Usage.Today.Down >= limitBody })
	time.Sleep(1200 * time.Millisecond)
	if s := r.e.State(); !running(s) || s.Selected != two {
		t.Fatalf("a limit that only warns ended the connection: %+v", s)
	}
}
