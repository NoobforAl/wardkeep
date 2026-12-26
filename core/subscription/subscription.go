// Package subscription downloads and parses provider subscription links:
// a URL (optionally authenticated) that returns a list of share links,
// usually base64-encoded, plus usage/expiry headers.
package subscription

import (
	"context"
	"crypto/tls"
	"crypto/x509"
	"encoding/base64"
	"errors"
	"fmt"
	"io"
	"net"
	"net/http"
	"net/url"
	"strconv"
	"strings"
	"time"

	"github.com/NoobforAl/wardkeep/core/importer"
	"github.com/NoobforAl/wardkeep/core/nordlynx"
)

// DefaultUserAgent asks panels for the plain share-link list most of them
// serve to v2rayN-compatible clients.
const DefaultUserAgent = "Wardkeep/0.1 v2rayN/7.0"

const maxBody = 10 << 20

// Auth types.
const (
	AuthNone   = "none"
	AuthBasic  = "basic"
	AuthBearer = "bearer"
	AuthHeader = "header" // custom header name + value
	AuthQuery  = "query"  // token added as a URL query parameter
)

// Auth describes how to authenticate the request.
type Auth struct {
	Type     string `json:"type"`
	Username string `json:"username,omitempty"`
	Password string `json:"password,omitempty"`
	Token    string `json:"token,omitempty"`
	Header   string `json:"header,omitempty"` // header name for AuthHeader
	QueryKey string `json:"query_key,omitempty"`
}

// How a subscription is fetched (Request.Via).
const (
	ViaDirect = ""       // straight from this device
	ViaAuto   = "auto"   // directly; through the VPN when that fails and the VPN is up
	ViaTunnel = "tunnel" // always through the running VPN (for providers blocked here)
)

// Request is one subscription to fetch.
type Request struct {
	URL       string `json:"url"`
	Auth      Auth   `json:"auth"`
	UserAgent string `json:"user_agent,omitempty"`
	// Via says whether to go through the VPN: ViaDirect, ViaAuto or ViaTunnel.
	Via string `json:"via,omitempty"`
	// FallbackURLs are other addresses of the same subscription, tried in order when the first cannot be
	// reached (a blocked name, a moved server). They face the same signature check.
	FallbackURLs []string `json:"fallback_urls,omitempty"`
	// PublicKey is the provider's signing key (base64 Ed25519). When it is set the answer must carry a valid
	// signature (see signature.go), or the fetch fails: a list that was changed on the way is not used.
	PublicKey string `json:"public_key,omitempty"`
	// NotBefore is when the last answer the client accepted was signed (Info.SignedAt). An answer signed earlier is
	// refused (ErrStale): an old list that someone kept and plays back. Zero accepts any.
	NotBefore int64 `json:"not_before,omitempty"`
}

// Dialer opens a connection; Fetch's default is the system's.
type Dialer func(ctx context.Context, network, addr string) (net.Conn, error)

// Info is metadata from the provider's response headers.
type Info struct {
	Upload   int64 `json:"upload,omitempty"`   // bytes
	Download int64 `json:"download,omitempty"` // bytes
	Total    int64 `json:"total,omitempty"`    // bytes, 0 = unlimited/unknown
	// Expire is a Unix timestamp, 0 = never/unknown.
	Expire int64 `json:"expire,omitempty"`
	// UpdateIntervalHours is the provider's suggested refresh interval.
	UpdateIntervalHours int    `json:"update_interval_hours,omitempty"`
	Title               string `json:"title,omitempty"`
	// Verified is set when the answer's signature was checked against the request's key.
	Verified bool `json:"verified,omitempty"`
	// SignedAt is when the verified answer was signed (Unix seconds); 0 when it was not verified.
	SignedAt int64 `json:"signed_at,omitempty"`
	// ProtocolOrder is the order the provider asks protocols to be tried in: the default under "", and each
	// country under its code. It is read only from a verified answer, so it cannot be changed on the way.
	ProtocolOrder map[string][]string `json:"protocol_order,omitempty"`
}

// Result of a fetch.
type Result struct {
	importer.Result
	Info      Info      `json:"info"`
	FetchedAt time.Time `json:"fetched_at"`
}

// ErrAuth is returned for 401/403 responses.
var ErrAuth = errors.New("subscription authentication failed")

// ErrTooLarge is returned for an answer over the size limit.
var ErrTooLarge = errors.New("subscription is larger than 10 MB")

// ErrInsecureRedirect is returned when an https subscription answers with a redirect to plain http.
var ErrInsecureRedirect = errors.New("the subscription server redirects from https to plain http")

// maxRedirects is net/http's own limit, which a CheckRedirect function replaces.
const maxRedirects = 10

// ErrBadURL is returned for an address that is not an http(s) URL.
var ErrBadURL = errors.New("invalid subscription URL")

// HTTPError is an answer other than 200 (401 and 403 are ErrAuth).
type HTTPError struct{ Status int }

func (e *HTTPError) Error() string {
	return fmt.Sprintf("subscription server returned HTTP %d", e.Status)
}

// Fetch downloads and parses a subscription. rootCAs may be nil to use the
// system pool (Android needs an explicit pool, see engine.Config.CertificateStore).
func Fetch(ctx context.Context, req Request, rootCAs *x509.CertPool) (*Result, error) {
	return FetchVia(ctx, req, rootCAs, nil)
}

// transportFor is the HTTP transport for a fetch; dial nil means the system's.
func transportFor(rootCAs *x509.CertPool, dial Dialer) *http.Transport {
	transport := http.DefaultTransport.(*http.Transport).Clone()
	if rootCAs != nil {
		transport.TLSClientConfig = &tls.Config{RootCAs: rootCAs}
	}
	if dial != nil {
		transport.Proxy = nil
		transport.DialContext = dial
	}
	return transport
}

// FetchVia is Fetch with connections opened by dial (for example through the
// running VPN); nil dials directly.
func FetchVia(ctx context.Context, req Request, rootCAs *x509.CertPool, dial Dialer) (*Result, error) {
	uri, err := url.Parse(strings.TrimSpace(req.URL))
	if err == nil && uri.Scheme == "nordvpn" {
		return fetchNordVPN(ctx, uri, req, rootCAs, dial)
	}
	if err != nil || (uri.Scheme != "http" && uri.Scheme != "https") || uri.Host == "" {
		return nil, fmt.Errorf("%w %q", ErrBadURL, req.URL)
	}
	if req.Auth.Type == AuthQuery {
		key := req.Auth.QueryKey
		if key == "" {
			key = "token"
		}
		q := uri.Query()
		q.Set(key, req.Auth.Token)
		uri.RawQuery = q.Encode()
	}
	httpReq, err := http.NewRequestWithContext(ctx, http.MethodGet, uri.String(), nil)
	if err != nil {
		return nil, err
	}
	ua := req.UserAgent
	if ua == "" {
		ua = DefaultUserAgent
	}
	httpReq.Header.Set("User-Agent", ua)
	switch req.Auth.Type {
	case "", AuthNone, AuthQuery:
	case AuthBasic:
		httpReq.SetBasicAuth(req.Auth.Username, req.Auth.Password)
	case AuthBearer:
		httpReq.Header.Set("Authorization", "Bearer "+req.Auth.Token)
	case AuthHeader:
		if req.Auth.Header == "" {
			return nil, errors.New("custom header auth needs a header name")
		}
		httpReq.Header.Set(req.Auth.Header, req.Auth.Token)
	default:
		return nil, fmt.Errorf("unknown auth type %q", req.Auth.Type)
	}

	client := &http.Client{Transport: transportFor(rootCAs, dial), Timeout: 30 * time.Second}
	client.CheckRedirect = func(next *http.Request, via []*http.Request) error {
		return checkRedirect(next, via, req.Auth)
	}
	if req.PublicKey != "" {
		// A signed answer is checked against the address that was asked; one reached through a redirect was made
		// for another address (another user's, say) and must not pass for this one.
		client.CheckRedirect = func(*http.Request, []*http.Request) error { return http.ErrUseLastResponse }
	}
	defer client.CloseIdleConnections()
	resp, err := client.Do(httpReq)
	if err != nil {
		return nil, fmt.Errorf("download subscription: %w", err)
	}
	defer resp.Body.Close()
	switch {
	case resp.StatusCode == http.StatusUnauthorized || resp.StatusCode == http.StatusForbidden:
		return nil, fmt.Errorf("%w (HTTP %d)", ErrAuth, resp.StatusCode)
	case resp.StatusCode != http.StatusOK:
		return nil, &HTTPError{Status: resp.StatusCode}
	}
	body, err := io.ReadAll(io.LimitReader(resp.Body, maxBody+1))
	if err != nil {
		return nil, fmt.Errorf("read subscription: %w", err)
	}
	if len(body) > maxBody {
		return nil, ErrTooLarge
	}

	info := parseInfo(resp.Header)
	if req.PublicKey != "" {
		key, err := ParseKey(req.PublicKey)
		if err != nil {
			return nil, err
		}
		// What the client asked for, with the query it sent (the token of a query-authenticated subscription is in it).
		signedAt, err := Verify(key, body, resp.Header, httpReq.URL.RequestURI())
		if err != nil {
			return nil, err
		}
		if signedAt < req.NotBefore {
			return nil, ErrStale
		}
		info.Verified, info.SignedAt = true, signedAt
	} else {
		info.ProtocolOrder = nil // an unsigned answer cannot ask for a reordering
	}

	parsed, err := importer.Import(string(body))
	if err != nil {
		return nil, fmt.Errorf("parse subscription: %w", err)
	}
	return &Result{Result: *parsed, Info: info, FetchedAt: time.Now()}, nil
}

// checkRedirect says whether a redirect may be followed, and keeps the login with the provider. net/http drops
// Authorization and cookies when the host changes, but a custom header (AuthHeader) it would send to any host the
// answer names. A step from https down to http is refused: it shows the request (a token in its address too) to
// everyone on the path and lets them replace the servers in the answer.
func checkRedirect(next *http.Request, via []*http.Request, auth Auth) error {
	if len(via) >= maxRedirects {
		return fmt.Errorf("stopped after %d redirects", maxRedirects)
	}
	if next.URL.Scheme != "https" && via[len(via)-1].URL.Scheme == "https" {
		return ErrInsecureRedirect
	}
	if auth.Type == AuthHeader && !sameOrSubdomain(next.URL.Hostname(), via[0].URL.Hostname()) {
		next.Header.Del(auth.Header)
	}
	return nil
}

// sameOrSubdomain is net/http's rule for the headers it guards itself: the host that was asked, or one below it.
func sameOrSubdomain(host, parent string) bool {
	host, parent = strings.ToLower(host), strings.ToLower(parent)
	return host == parent || (net.ParseIP(host) == nil && strings.HasSuffix(host, "."+parent))
}

// parseInfo reads the de-facto standard headers:
// subscription-userinfo: upload=1; download=2; total=3; expire=4
// profile-update-interval: 24
// profile-title: name or base64:bmFtZQ==
func parseInfo(header http.Header) Info {
	var info Info
	for part := range strings.SplitSeq(header.Get("Subscription-Userinfo"), ";") {
		k, v, ok := strings.Cut(strings.TrimSpace(part), "=")
		if !ok {
			continue
		}
		num, err := strconv.ParseInt(strings.TrimSpace(v), 10, 64)
		if err != nil {
			continue
		}
		switch strings.ToLower(k) {
		case "upload":
			info.Upload = num
		case "download":
			info.Download = num
		case "total":
			info.Total = num
		case "expire":
			info.Expire = num
		}
	}
	if n, err := strconv.Atoi(strings.TrimSpace(header.Get("Profile-Update-Interval"))); err == nil && n > 0 {
		info.UpdateIntervalHours = n
	}
	title := strings.TrimSpace(header.Get("Profile-Title"))
	if b64, ok := strings.CutPrefix(title, "base64:"); ok {
		if dec, err := base64.StdEncoding.DecodeString(b64); err == nil {
			title = string(dec)
		}
	}
	info.Title = title
	info.ProtocolOrder = protocolOrders(header)
	return info
}

// fetchNordVPN handles nordvpn://<access token>?country=DE&limit=10: NordLynx
// (WireGuard) profiles from NordVPN's API. The token may also be given as
// bearer/basic auth instead of in the URL.
func fetchNordVPN(ctx context.Context, uri *url.URL, req Request, rootCAs *x509.CertPool, dial Dialer) (*Result, error) {
	token := firstNonEmptyStr(uri.Host, uri.User.Username(), req.Auth.Token, req.Auth.Password)
	limit, _ := strconv.Atoi(uri.Query().Get("limit"))
	client := &http.Client{Transport: transportFor(rootCAs, dial), Timeout: 30 * time.Second}
	defer client.CloseIdleConnections()
	profiles, err := nordlynx.Profiles(ctx, client, token, uri.Query().Get("country"), limit)
	if errors.Is(err, nordlynx.ErrAuth) {
		return nil, fmt.Errorf("%w: %v", ErrAuth, err)
	}
	if err != nil {
		return nil, err
	}
	return &Result{
		Profiles:  profiles,
		Info:      Info{Title: "NordVPN", UpdateIntervalHours: 24},
		FetchedAt: time.Now(),
	}, nil
}

func firstNonEmptyStr(vals ...string) string {
	for _, v := range vals {
		if v != "" {
			return v
		}
	}
	return ""
}
