// Package serverconf turns the server state into a sing-box server config and
// into per-user share links and client profiles. The protocols themselves are
// defined in core/protocols; this package only feeds them the server's keys
// and users.
package serverconf

import (
	"crypto/ed25519"
	"encoding/base64"
	"errors"
	"fmt"
	"net"
	"os"
	"strconv"
	"time"

	"github.com/NoobforAl/wardkeep/core/links"
	"github.com/NoobforAl/wardkeep/core/profile"
	"github.com/NoobforAl/wardkeep/core/protocols"
	"github.com/NoobforAl/wardkeep/server/store"
)

type obj = map[string]any

// Env is the server as the protocol registry sees it. s resolves the
// certificate paths against the data directory; the certificate's content is
// read for clients that pin it.
func Env(st *store.State, s *store.Store) protocols.Env {
	srv := st.Server
	env := protocols.Env{
		Name: srv.Name, Host: srv.PublicHost,
		CertPath: s.Path(srv.CertFile), KeyPath: s.Path(srv.KeyFile),
		SelfSigned: srv.SelfSigned,
		Reality: protocols.Reality{
			PrivateKey: srv.Reality.PrivateKey, PublicKey: srv.Reality.PublicKey,
			ShortID: srv.Reality.ShortID, Handshake: srv.Reality.Handshake,
		},
		SSServerKey: srv.SSServerKey,
		OpenVPN: protocols.OpenVPN{
			CA: srv.OpenVPN.CA, ServerCert: srv.OpenVPN.ServerCert,
			ServerKey: srv.OpenVPN.ServerKey, TLSCrypt: srv.OpenVPN.TLSCrypt,
		},
		WireGuard: wireGuardEnv(srv),
		AWG:       awgEnv(srv),
		DNSCrypt:  dnsCryptEnv(srv),
		DNSTT:     protocols.DNSTT{Domain: srv.DNSTT.Domain, PublicKey: srv.DNSTT.PublicKey, PrivateKey: srv.DNSTT.PrivateKey, UpstreamPort: srv.DNSTT.UpstreamPort},
		IPv6:      srv.IPv6,
	}
	if data, err := os.ReadFile(env.CertPath); err == nil {
		env.CertPEM = string(data)
	}
	if srv.ACMEActive() {
		// A real certificate: clients verify it normally and nothing is pinned.
		env.CertProvider, env.SelfSigned, env.CertPEM = ACMETag, false, ""
	}
	return env
}

// ACMETag is the tag of the ACME certificate provider in the sing-box config.
const ACMETag = "acme"

// ACMEProvider is the sing-box certificate provider that obtains and renews
// the domain's certificate; its data (account, certificates) lives in the
// data directory's "acme" folder.
func ACMEProvider(st *store.State, s *store.Store) obj {
	acme := st.Server.ACME
	provider := obj{
		"type": "acme", "tag": ACMETag, "domain": []string{acme.Domain}, "default_server_name": acme.Domain,
		"data_directory": ACMEDir(s),
	}
	if acme.Email != "" {
		provider["email"] = acme.Email
	}
	if acme.Provider != "" && acme.Provider != "letsencrypt" {
		provider["provider"] = acme.Provider
	}
	if acme.HTTPPort > 0 {
		provider["alternative_http_port"] = acme.HTTPPort
	}
	switch acme.DNSProvider {
	case "cloudflare":
		provider["dns01_challenge"] = obj{"provider": "cloudflare", "api_token": acme.DNSToken}
	case "alidns":
		provider["dns01_challenge"] = obj{"provider": "alidns", "access_key_id": acme.DNSToken, "access_key_secret": acme.DNSSecret}
	}
	return provider
}

// ACMEDir is where the ACME account and certificates are kept.
func ACMEDir(s *store.Store) string { return s.Path("acme") }

// Account maps a user to the credentials the protocols use.
func Account(u *store.User) protocols.Account {
	return protocols.Account{
		Name: u.Name, UUID: u.UUID, Password: u.Password, SSKey: u.SSKey,
		WGPrivateKey: u.WGPrivateKey, WGPublicKey: u.WGPublicKey, WGAddress: u.WGAddress,
	}
}

func awgEnv(srv store.Server) protocols.AmneziaWG {
	return protocols.AmneziaWG{PrivateKey: srv.AmneziaWG.PrivateKey, PublicKey: srv.AmneziaWG.PublicKey, Params: srv.AmneziaWG.Params}
}

func wireGuardEnv(srv store.Server) protocols.WireGuard {
	return protocols.WireGuard{
		PrivateKey: srv.WireGuard.PrivateKey, PublicKey: srv.WireGuard.PublicKey, Address: store.WireGuardServerAddress(),
	}
}

// Accounts maps users to the credentials the protocols use.
func Accounts(users []*store.User) []protocols.Account {
	out := make([]protocols.Account, len(users))
	for i, u := range users {
		out[i] = Account(u)
	}
	return out
}

// Build returns the sing-box config for the active users. Paths are
// resolved against s.Dir. Protocols with no active users are left out
// (sing-box needs at least one user per inbound).
func Build(st *store.State, stateStore *store.Store, now time.Time) obj {
	users := st.ActiveUsers(now)
	env := Env(st, stateStore)
	var inbounds, endpoints []any
	for _, key := range store.AllProtocols {
		protoState := st.Server.Protocols[key]
		proto, ok := protocols.Get(key)
		if protoState == nil || !protoState.Enabled || len(users) == 0 || !ok {
			continue
		}
		cfg := proto.Inbounds(env, protoState.Port, Accounts(users))
		for _, in := range cfg.Inbounds {
			inbounds = append(inbounds, in)
		}
		for _, ep := range cfg.Endpoints {
			endpoints = append(endpoints, ep)
		}
	}
	cfg := obj{
		"log":       obj{"level": "warn", "timestamp": true},
		"inbounds":  inbounds,
		"outbounds": []any{obj{"type": "direct", "tag": "direct"}},
	}
	if !st.Server.LANAccess {
		cfg["route"] = obj{"rules": internetOnly(st), "final": "direct"}
	}
	if env.CertProvider != "" && usesCertificate(st) {
		cfg["certificate_providers"] = []any{ACMEProvider(st, stateStore)}
	}
	if len(endpoints) > 0 {
		cfg["endpoints"] = endpoints
	}
	return cfg
}

// notInternet are the ranges sing-box's ip_is_private leaves out: "this network", carrier-grade NAT (also Tailscale's
// addresses) and IPv4 addresses written as IPv6 ones, which would name a private address in another way.
var notInternet = []string{"0.0.0.0/8", "100.64.0.0/10", "::ffff:0:0/96"}

// internetOnly are the route rules that keep users out of this host and its networks: without them the direct
// outbound connects to whatever a user names, 127.0.0.1 (the web API, databases), the LAN and a cloud's metadata
// address included. AmneziaWG has the same policy in the firewall (hostproto.EnableNAT).
//
// Names are resolved first and the connection then uses the addresses that were checked, so a name that points to a
// private address is refused as well, and cannot change between the check and the connection.
func internetOnly(st *store.State) []any {
	rules := []any{obj{"action": "resolve"}}
	if p := st.Server.Protocols[store.DNSCryptKey]; p != nil && p.Enabled && st.Server.DNSCrypt.Listen != "" {
		// The server's own DNSCrypt resolver is meant to be used from inside the tunnels. sing-box turns the
		// server's tunnel address into loopback, so both are let through, on that port only.
		rules = append(rules, obj{"ip_cidr": []string{st.Server.DNSCrypt.Listen, "127.0.0.1"}, "port": p.Port, "outbound": "direct"})
	}
	return append(rules, obj{"ip_is_private": true, "ip_cidr": notInternet, "action": "reject"})
}

// usesCertificate reports whether an enabled protocol needs the TLS certificate.
func usesCertificate(st *store.State) bool {
	for _, key := range store.AllProtocols {
		p, ok := protocols.Get(key)
		if ok && st.Server.Protocols[key] != nil && st.Server.Protocols[key].Enabled && p.Spec().NeedsCertificate {
			return true
		}
	}
	return false
}

// File returns the config file a user can download for a protocol (the
// OpenVPN .ovpn, the WireGuard .conf): its name and content.
func File(st *store.State, user *store.User, key string) (name, content string, err error) {
	proto := st.Server.Protocols[key]
	pr, ok := protocols.Get(key)
	if proto == nil || !ok {
		return "", "", fmt.Errorf("unknown protocol %q", key)
	}
	fp, ok := pr.(protocols.FileProtocol)
	if !ok {
		return "", "", fmt.Errorf("%s has no config file", key)
	}
	if !proto.Enabled {
		return "", "", fmt.Errorf("%s is disabled (enable it with: proto enable %s)", key, key)
	}
	env := protocols.Env{
		Name: st.Server.Name, Host: st.Server.PublicHost,
		OpenVPN:   protocols.OpenVPN{CA: st.Server.OpenVPN.CA, TLSCrypt: st.Server.OpenVPN.TLSCrypt},
		WireGuard: wireGuardEnv(st.Server),
		AWG:       awgEnv(st.Server),
		IPv6:      st.Server.IPv6,
	}
	return fp.File(env, proto.Port, Account(user))
}

// OVPN returns a user's OpenVPN client config (proto is store.OpenVPNUDP or
// store.OpenVPNTCP), credentials inline (OpenVPN 2.6+, Wardkeep).
func OVPN(st *store.State, u *store.User, proto string) (string, error) {
	if !store.IsOpenVPN(proto) {
		return "", fmt.Errorf("unknown OpenVPN protocol %q", proto)
	}
	_, content, err := File(st, u, proto)
	return content, err
}

// Profiles returns the client profiles of every enabled protocol for the
// user, in failover order (including OpenVPN, which has no share link).
func Profiles(st *store.State, s *store.Store, user *store.User) ([]*profile.Profile, error) {
	env := Env(st, s)
	var out []*profile.Profile
	for _, key := range store.AllProtocols {
		protoState := st.Server.Protocols[key]
		proto, ok := protocols.Get(key)
		if protoState == nil || !protoState.Enabled || !ok {
			continue
		}
		if proto.Spec().Service {
			continue // the DNSCrypt resolver is not a way to connect
		}
		prof, err := proto.Profile(env, protoState.Port, Account(user))
		if errors.Is(err, protocols.ErrNoDNSTTDomain) {
			continue // enabled by hand without a domain: nothing to hand out, and no reason to fail the rest
		}
		if err != nil {
			return nil, fmt.Errorf("%s: %w", key, err)
		}
		out = append(out, prof)
	}
	return out, nil
}

// Link is one share link for a user.
type Link struct {
	Protocol string `json:"protocol"`
	URL      string `json:"url"`
}

// Links returns the user's share links for every enabled protocol, in
// failover-friendly order (Reality first, UDP protocols last). Protocols
// without a share link (OpenVPN) are left out; see OVPN and OVPNURL.
func Links(st *store.State, s *store.Store, user *store.User) []Link {
	env := Env(st, s)
	var out []Link
	for _, key := range store.AllProtocols {
		protoState := st.Server.Protocols[key]
		proto, ok := protocols.Get(key)
		if protoState == nil || !protoState.Enabled || !ok || !proto.Spec().ShareLink {
			continue
		}
		prof, err := proto.Profile(env, protoState.Port, Account(user))
		if err != nil {
			continue
		}
		link, err := links.Export(prof)
		if err != nil {
			continue
		}
		out = append(out, Link{Protocol: key, URL: link})
	}
	return out
}

// FileURL is where the user downloads a protocol's config file, or "" if
// subscriptions are disabled or the protocol has no file.
func FileURL(st *store.State, u *store.User, key string) string {
	pr, ok := protocols.Get(key)
	sub := SubscriptionURL(st, u)
	if !ok || sub == "" || pr.Spec().FileExt == "" {
		return ""
	}
	return sub + "/" + key + pr.Spec().FileExt
}

// OVPNURL is where the user downloads the .ovpn file for proto.
func OVPNURL(st *store.State, u *store.User, proto string) string { return FileURL(st, u, proto) }

// SubscriptionLink is the subscription URL to hand to a user: the URL plus the public signing key in the fragment
// (#pk=...), which is never sent to the server and which Wardkeep reads to check every answer's signature.
func SubscriptionLink(st *store.State, u *store.User) string {
	link := SubscriptionURL(st, u)
	if priv, ok := st.Server.Subscription.SigningPrivate(); ok && link != "" {
		// URL-safe base64 without padding: nothing in it needs escaping in a fragment.
		link += "#pk=" + base64.RawURLEncoding.EncodeToString(priv.Public().(ed25519.PublicKey))
	}
	return link
}

// SubscriptionURL is the user's subscription link, or "" if disabled.
func SubscriptionURL(st *store.State, user *store.User) string {
	sub := st.Server.Subscription
	if !sub.Enabled {
		return ""
	}
	scheme := "http"
	if st.Server.ACMEActive() {
		scheme = "https" // the subscription endpoint serves the real certificate too
	}
	return fmt.Sprintf("%s://%s/%s/%s", scheme, net.JoinHostPort(st.Server.PublicHost, strconv.Itoa(sub.Port)), sub.Path, user.SubToken)
}
