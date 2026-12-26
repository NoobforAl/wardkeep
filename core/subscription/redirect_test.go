package subscription

import (
	"context"
	"crypto/x509"
	"errors"
	"net"
	"net/http"
	"net/http/httptest"
	"testing"
)

// dialTo sends the listed addresses elsewhere; the rest as usual.
func dialTo(hosts map[string]string) Dialer {
	return func(ctx context.Context, network, addr string) (net.Conn, error) {
		if to, ok := hosts[addr]; ok {
			addr = to
		}
		var d net.Dialer
		return d.DialContext(ctx, network, addr)
	}
}

// redirectTo is a subscription server that sends everyone on to target.
func redirectTo(t *testing.T, target string) *httptest.Server {
	t.Helper()
	srv := httptest.NewTLSServer(http.RedirectHandler(target, http.StatusFound))
	t.Cleanup(srv.Close)
	return srv
}

func trust(servers ...*httptest.Server) *x509.CertPool {
	pool := x509.NewCertPool()
	for _, srv := range servers {
		if cert := srv.Certificate(); cert != nil {
			pool.AddCert(cert)
		}
	}
	return pool
}

// The token of a custom header belongs to the provider's host: a redirect to another one must not carry it there
// (net/http does this by itself for Authorization and cookies only).
func TestRedirectKeepsTheCustomHeaderHome(t *testing.T) {
	var got string
	reached := false
	other := httptest.NewUnstartedServer(http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		got, reached = r.Header.Get("X-Api-Key"), true
		_, _ = w.Write([]byte(links))
	}))
	other.StartTLS()
	t.Cleanup(other.Close)
	// The same listener under another name of the test certificate: another host to the client.
	first := redirectTo(t, "https://example.com/list")
	dial := dialTo(map[string]string{"example.com:443": other.Listener.Addr().String()})

	req := Request{URL: first.URL, Auth: Auth{Type: AuthHeader, Header: "X-Api-Key", Token: "secret"}}
	if _, err := FetchVia(context.Background(), req, trust(first, other), dial); err != nil {
		t.Fatal(err)
	}
	if !reached || got != "" {
		t.Fatalf("the other host was reached: %v, and got the token %q", reached, got)
	}
}

// A redirect on the provider's own host still carries it.
func TestRedirectOnTheSameHostKeepsTheHeader(t *testing.T) {
	srv := httptest.NewTLSServer(http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		if r.URL.Path != "/list" {
			http.Redirect(w, r, "/list", http.StatusFound)
			return
		}
		if r.Header.Get("X-Api-Key") != "secret" {
			w.WriteHeader(http.StatusUnauthorized)
			return
		}
		_, _ = w.Write([]byte(links))
	}))
	t.Cleanup(srv.Close)
	req := Request{URL: srv.URL, Auth: Auth{Type: AuthHeader, Header: "X-Api-Key", Token: "secret"}}
	if _, err := Fetch(context.Background(), req, trust(srv)); err != nil {
		t.Fatal(err)
	}
}

// From https to http, anyone on the path could read the request and replace the servers in the answer.
func TestRedirectToPlainHTTPIsRefused(t *testing.T) {
	reached := false
	plain := httptest.NewServer(http.HandlerFunc(func(w http.ResponseWriter, _ *http.Request) {
		reached = true
		_, _ = w.Write([]byte(links))
	}))
	t.Cleanup(plain.Close)
	first := redirectTo(t, plain.URL)
	req := Request{URL: first.URL, Auth: Auth{Type: AuthBearer, Token: "secret"}}
	_, err := Fetch(context.Background(), req, trust(first))
	if !errors.Is(err, ErrInsecureRedirect) || reached {
		t.Fatalf("err = %v, plain server reached: %v", err, reached)
	}
}
