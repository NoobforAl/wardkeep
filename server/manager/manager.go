// Package manager is the one place that knows how to administer an Wardkeep
// server: initialise it, switch protocols, manage users, produce share links.
// The CLI, the TUI and the web API are thin front ends over it, so they all
// behave the same and return the same data (the types here are JSON-ready).
package manager

import (
	"errors"
	"fmt"
	"slices"
	"strings"
	"time"
	"unicode"

	"github.com/NoobforAl/wardkeep/core/protocols"
	"github.com/NoobforAl/wardkeep/server/logs"
	"github.com/NoobforAl/wardkeep/server/serverconf"
	"github.com/NoobforAl/wardkeep/server/stats"
	"github.com/NoobforAl/wardkeep/server/store"
)

// Error kinds, so front ends can pick an exit code or HTTP status.
var (
	ErrNotFound = errors.New("not found")
	ErrInvalid  = errors.New("invalid input")
	ErrConflict = errors.New("already exists")
)

func notFound(format string, a ...any) error {
	return fmt.Errorf("%w: %s", ErrNotFound, fmt.Sprintf(format, a...))
}

func invalid(format string, a ...any) error {
	return fmt.Errorf("%w: %s", ErrInvalid, fmt.Sprintf(format, a...))
}

// Manager administers the server whose state lives in Store.
type Manager struct {
	Store *store.Store
	// Now is the clock (tests replace it).
	Now func() time.Time
}

// New returns a manager for s.
func New(s *store.Store) *Manager { return &Manager{Store: s, Now: time.Now} }

// ServerInfo describes the server.
type ServerInfo struct {
	Name        string `json:"name" doc:"Server name shown in clients"`
	PublicHost  string `json:"public_host" doc:"IP or domain clients connect to"`
	Users       int    `json:"users"`
	ActiveUsers int    `json:"active_users"`
	// SubscriptionPort is 0 when the subscription endpoint is disabled.
	SubscriptionPort int  `json:"subscription_port"`
	SelfSigned       bool `json:"self_signed_certificate"`
	Protocols        int  `json:"enabled_protocols"`
	// Running is true while `run` is serving (it writes stats every few seconds).
	Running bool `json:"running"`
	// Connections is the number of live client connections.
	Connections int `json:"connections"`
	// StartedAt is when the running server started.
	StartedAt *time.Time `json:"started_at,omitempty"`
	// IPv6 is true when users get an IPv6 address inside WireGuard, AmneziaWG
	// and OpenVPN tunnels.
	IPv6 bool `json:"ipv6"`
	// LANAccess: users may reach this host's own services and private networks.
	LANAccess bool `json:"lan_access" doc:"Users may reach the server's own services and private networks (off: the internet only)"`
}

// Usage is a user's traffic. Bytes are from the server's point of view:
// "up" is sent by the client, "down" is sent to it.
type Usage struct {
	MonthBytes  int64      `json:"month_bytes" doc:"Traffic this calendar month (UTC); counted against the quota"`
	MonthUp     int64      `json:"month_up_bytes"`
	MonthDown   int64      `json:"month_down_bytes"`
	TotalBytes  int64      `json:"total_bytes" doc:"All traffic since the user was created"`
	Connections int        `json:"connections" doc:"Live connections"`
	UpBps       int64      `json:"up_bps"`
	DownBps     int64      `json:"down_bps"`
	LastSeen    *time.Time `json:"last_seen,omitempty"`
}

// ProtocolInfo is one protocol's settings.
type ProtocolInfo struct {
	Key         string `json:"key" doc:"Protocol key, e.g. vless-reality"`
	Name        string `json:"name" doc:"Display name"`
	Description string `json:"description"`
	Port        int    `json:"port"`
	DefaultPort int    `json:"default_port"`
	Enabled     bool   `json:"enabled"`
	Transport   string `json:"transport" enum:"tcp,udp,tcp+udp"`
	// NeedsCertificate is true for protocols that use the server's TLS certificate.
	NeedsCertificate bool `json:"needs_certificate"`
	// ShareLink is false for protocols that travel as a config file (OpenVPN).
	ShareLink bool `json:"share_link"`
	// Host marks protocols served outside sing-box (AmneziaWG, the DNSCrypt
	// resolver); AmneziaWG needs Linux and CAP_NET_ADMIN.
	Host bool `json:"host,omitempty"`
	// AmneziaWGVersion is "2.0" or "1.x" for the amneziawg protocol, empty for the others.
	AmneziaWGVersion string `json:"amneziawg_version,omitempty" enum:"1.x,2.0"`
	// Traffic through this protocol's inbound, all users together. Live
	// connections are 0 while the server is stopped.
	MonthBytes  int64 `json:"month_bytes"`
	TotalBytes  int64 `json:"total_bytes"`
	Connections int   `json:"connections"`
}

// UserInfo is one account without its secrets.
type UserInfo struct {
	Name      string     `json:"name"`
	Status    string     `json:"status" enum:"active,disabled,expired,over-quota"`
	Enabled   bool       `json:"enabled"`
	ExpiresAt *time.Time `json:"expires_at,omitempty"`
	QuotaGB   float64    `json:"quota_gb" doc:"Data cap in GB, 0 = unlimited"`
	Note      string     `json:"note,omitempty"`
	CreatedAt time.Time  `json:"created_at"`
	Usage     Usage      `json:"usage"`
}

// Link is a share link for one protocol.
type Link struct {
	Protocol string `json:"protocol"`
	URL      string `json:"url"`
}

// LinkSet is everything a user needs to connect.
type LinkSet struct {
	User string `json:"user"`
	// Subscription is the auto-updating URL for all protocols (empty if disabled).
	Subscription string `json:"subscription,omitempty"`
	Links        []Link `json:"links"`
	// OVPN lists OpenVPN config files: protocol key to download URL (empty
	// when subscriptions are off; use OVPN to get the file itself).
	OVPN map[string]string `json:"ovpn,omitempty"`
	// Files lists every downloadable config file (OpenVPN .ovpn, WireGuard
	// .conf): protocol key to download URL (empty when subscriptions are off;
	// use File to get the content itself).
	Files map[string]string `json:"files,omitempty"`
}

// InitOptions configures a new server.
type InitOptions = store.InitOptions

// Init creates a new server in the data directory.
func (m *Manager) Init(opts InitOptions) (*ServerInfo, error) {
	if opts.PublicHost == "" {
		return nil, invalid("a public host (IP or domain) is required")
	}
	if m.Store.Exists() {
		return nil, fmt.Errorf("%w: already initialized in %s", ErrConflict, m.Store.Dir)
	}
	// Check the choices before anything is written.
	if _, err := store.ParseAWGVersion(opts.AmneziaWGVersion); err != nil {
		return nil, invalid("%v", err)
	}
	if slices.Contains(opts.Enabled, store.DNSCryptKey) {
		// It needs an address to listen on, which a new server does not have yet.
		return nil, invalid("%v (init the server without dnscrypt, then set the address and run: proto enable dnscrypt)", store.ErrDNSCryptListen)
	}
	if slices.Contains(opts.Enabled, store.DNSTTKey) {
		// It needs a domain delegated to the server, which a new server does not have yet.
		return nil, invalid("the DNS tunnel needs its domain first (init the server without dnstt, then run: dnstt domain <name>; proto enable dnstt)")
	}
	probe := &store.State{Server: store.Server{Protocols: map[string]*store.Proto{}}}
	for _, key := range append(append([]string{}, opts.Enabled...), mapKeys(opts.Ports)...) {
		if !slices.Contains(store.AllProtocols, key) {
			return nil, invalid("unknown protocol %q (have: %s)", key, strings.Join(store.AllProtocols, ", "))
		}
	}
	for _, key := range store.AllProtocols {
		port := store.DefaultPorts[key]
		if v, ok := opts.Ports[key]; ok {
			if v < 1 || v > 65535 {
				return nil, invalid("port %d for %s is out of range", v, key)
			}
			port = v
		}
		probe.Server.Protocols[key] = &store.Proto{Enabled: store.EnabledAtInit(key, opts.Enabled), Port: port}
	}
	if err := portConflict(probe); err != nil {
		return nil, err
	}
	st, err := store.Init(m.Store, opts)
	if err != nil {
		return nil, err
	}
	return m.serverInfo(st), nil
}

// snapshot reads the traffic numbers written by the running server (empty
// when it never ran).
func (m *Manager) snapshot() stats.Snapshot {
	snap, err := stats.Read(m.Store.Dir)
	if err != nil {
		return stats.Snapshot{Users: map[string]*stats.User{}}
	}
	return snap
}

func (m *Manager) serverInfo(st *store.State) *ServerInfo {
	snap := m.snapshot()
	info := &ServerInfo{
		Running:     snap.Running(m.Now()),
		Name:        st.Server.Name,
		PublicHost:  st.Server.PublicHost,
		Users:       len(st.Users),
		ActiveUsers: len(st.ActiveUsers(m.Now())),
		SelfSigned:  st.Server.SelfSigned && !st.Server.ACMEActive(),
		IPv6:        st.Server.IPv6,
		LANAccess:   st.Server.LANAccess,
	}
	if st.Server.Subscription.Enabled {
		info.SubscriptionPort = st.Server.Subscription.Port
	}
	if info.Running {
		started := snap.StartedAt
		info.StartedAt = &started
		for _, u := range snap.Users {
			info.Connections += u.Connections
		}
	}
	// Only protocols the server has count: a state written by an older version
	// can still name one that was removed.
	for _, key := range store.AllProtocols {
		if p := st.Server.Protocols[key]; p != nil && p.Enabled {
			info.Protocols++
		}
	}
	return info
}

// SetLANAccess lets users reach the host's own services and private networks, or (the default) the internet only.
func (m *Manager) SetLANAccess(on bool) (*ServerInfo, error) {
	var out *ServerInfo
	err := m.Store.Update(func(st *store.State) error {
		st.Server.LANAccess = on
		out = m.serverInfo(st)
		return nil
	})
	if err != nil {
		return nil, err
	}
	return out, nil
}

// SetIPv6 switches IPv6 inside the tunnels on or off. Users' WireGuard,
// AmneziaWG and OpenVPN configs and links change with it (an extra address), so
// they import them again; a running server applies it within seconds.
func (m *Manager) SetIPv6(on bool) (*ServerInfo, error) {
	var out *ServerInfo
	err := m.Store.Update(func(st *store.State) error {
		st.Server.IPv6 = on
		out = m.serverInfo(st)
		return nil
	})
	if err != nil {
		return nil, err
	}
	return out, nil
}

// Server returns the server's summary.
func (m *Manager) Server() (*ServerInfo, error) {
	st, err := m.Store.Load()
	if err != nil {
		return nil, err
	}
	return m.serverInfo(st), nil
}

func protocolInfo(st *store.State, key string, snap stats.Snapshot, running bool) ProtocolInfo {
	p := st.Server.Protocols[key]
	info := ProtocolInfo{Key: key, Name: key, Port: p.Port, Enabled: p.Enabled, Transport: "tcp"}
	if key == store.AmneziaWGKey {
		info.AmneziaWGVersion = st.Server.AmneziaWG.Version()
	}
	if proto, ok := protocols.Get(key); ok {
		s := proto.Spec()
		info.Name, info.Description, info.DefaultPort = s.Name, s.Description, s.DefaultPort
		info.Transport, info.NeedsCertificate, info.ShareLink, info.Host = s.Transport, s.NeedsCertificate, s.ShareLink, s.Host
	}
	if t := snap.Protocols[key]; t != nil {
		info.MonthBytes, info.TotalBytes = t.MonthTotal(), t.Up+t.Down
		if running {
			info.Connections = t.Connections
		}
	}
	return info
}

// Protocols lists every protocol in display order.
func (m *Manager) Protocols() ([]ProtocolInfo, error) {
	st, err := m.Store.Load()
	if err != nil {
		return nil, err
	}
	snap := m.snapshot()
	out := make([]ProtocolInfo, 0, len(store.AllProtocols))
	for _, k := range store.AllProtocols {
		out = append(out, protocolInfo(st, k, snap, snap.Running(m.Now())))
	}
	return out, nil
}

// ProtocolPatch changes a protocol; nil fields are left alone.
type ProtocolPatch struct {
	Enabled *bool `json:"enabled,omitempty"`
	Port    *int  `json:"port,omitempty" minimum:"1" maximum:"65535"`
	// AmneziaWGVersion ("2.0" or "1.x") makes new obfuscation parameters of that
	// version for the amneziawg protocol. Every user's AmneziaWG config and link
	// changes with them, so their devices have to import it again. Setting the
	// version the server already has changes nothing.
	AmneziaWGVersion *string `json:"amneziawg_version,omitempty" enum:"1.x,2.0"`
}

// portUses lists every (port, transport) a protocol listens on.
func portUses(key string, port int) []protocols.PortUse {
	proto, ok := protocols.Get(key)
	if !ok {
		return []protocols.PortUse{{Port: port, Proto: "tcp"}}
	}
	switch proto.Spec().Transport {
	case "udp":
		return []protocols.PortUse{{Port: port, Proto: "udp"}}
	case "tcp+udp":
		return []protocols.PortUse{{Port: port, Proto: "tcp"}, {Port: port, Proto: "udp"}}
	}
	return []protocols.PortUse{{Port: port, Proto: "tcp"}}
}

// portConflict returns an error when two enabled protocols would listen on
// the same port with the same transport (TCP+UDP counts as both).
func portConflict(st *store.State) error {
	type bind struct {
		port  int
		proto string
	}
	owner := map[bind]string{}
	for _, key := range store.AllProtocols {
		p := st.Server.Protocols[key]
		if p == nil || !p.Enabled {
			continue
		}
		for _, u := range portUses(key, p.Port) {
			b := bind{u.Port, u.Proto}
			if other, taken := owner[b]; taken && other != key {
				return fmt.Errorf("%w: %s and %s would both listen on %s port %d", ErrConflict, other, key, strings.ToUpper(u.Proto), u.Port)
			}
			owner[b] = key
		}
	}
	return nil
}

// SetProtocol applies a patch to one protocol.
func (m *Manager) SetProtocol(key string, patch ProtocolPatch) (*ProtocolInfo, error) {
	if !slices.Contains(store.AllProtocols, key) {
		return nil, notFound("unknown protocol %q (have: %s)", key, strings.Join(store.AllProtocols, ", "))
	}
	if patch.Port != nil && (*patch.Port < 1 || *patch.Port > 65535) {
		return nil, invalid("port %d is out of range", *patch.Port)
	}
	awgVersion := ""
	if patch.AmneziaWGVersion != nil {
		if key != store.AmneziaWGKey {
			return nil, invalid("amneziawg_version only applies to %s", store.AmneziaWGKey)
		}
		v, err := store.ParseAWGVersion(*patch.AmneziaWGVersion)
		if err != nil {
			return nil, invalid("%v", err)
		}
		awgVersion = v
	}
	var out ProtocolInfo
	err := m.Store.Update(func(st *store.State) error {
		proto := st.Server.Protocols[key]
		if awgVersion != "" && st.Server.AmneziaWG.Version() != awgVersion {
			params, err := store.NewAWGParams(awgVersion)
			if err != nil {
				return err
			}
			st.Server.AmneziaWG.Params = params
		}
		if patch.Enabled != nil {
			if *patch.Enabled && key == store.DNSCryptKey {
				if _, err := store.ParseDNSCryptListen(st.Server.DNSCrypt.Listen); err != nil {
					return invalid("%v", store.ErrDNSCryptListen)
				}
			}
			if *patch.Enabled && key == store.DNSTTKey && st.Server.DNSTT.Domain == "" {
				return invalid("the DNS tunnel needs its domain first (wardkeep-server dnstt domain <name>)")
			}
			proto.Enabled = *patch.Enabled
		}
		if patch.Port != nil {
			proto.Port = *patch.Port
		}
		if err := portConflict(st); err != nil {
			return err
		}
		out = protocolInfo(st, key, m.snapshot(), false)
		return nil
	})
	if err != nil {
		return nil, err
	}
	return &out, nil
}

func userInfo(u *store.User, now time.Time, snap stats.Snapshot) UserInfo {
	info := UserInfo{
		Name: u.Name, Status: u.Status(now), Enabled: u.Enabled, ExpiresAt: u.ExpiresAt,
		QuotaGB: u.QuotaGB, Note: u.Note, CreatedAt: u.CreatedAt,
	}
	if s := snap.Users[u.Name]; s != nil {
		info.Usage = Usage{
			MonthBytes: s.MonthTotal(), MonthUp: s.MonthUp, MonthDown: s.MonthDown,
			TotalBytes: s.Up + s.Down, Connections: s.Connections, UpBps: s.UpBps, DownBps: s.DownBps,
		}
		if !s.LastSeen.IsZero() {
			seen := s.LastSeen
			info.Usage.LastSeen = &seen
		}
		if !snap.Running(now) { // numbers of a stopped server are not live
			info.Usage.Connections, info.Usage.UpBps, info.Usage.DownBps = 0, 0, 0
		}
	}
	return info
}

// Users lists all accounts.
func (m *Manager) Users() ([]UserInfo, error) {
	st, err := m.Store.Load()
	if err != nil {
		return nil, err
	}
	snap := m.snapshot()
	out := make([]UserInfo, 0, len(st.Users))
	for _, u := range st.Users {
		out = append(out, userInfo(u, m.Now(), snap))
	}
	return out, nil
}

// User returns one account.
func (m *Manager) User(name string) (*UserInfo, error) {
	st, err := m.Store.Load()
	if err != nil {
		return nil, err
	}
	u := st.User(name)
	if u == nil {
		return nil, notFound("no user %q", name)
	}
	info := userInfo(u, m.Now(), m.snapshot())
	return &info, nil
}

// NewUser describes an account to create.
type NewUser struct {
	Name    string  `json:"name" minLength:"1" maxLength:"32" pattern:"^[A-Za-z0-9._-]+$"`
	Days    int     `json:"days,omitempty" minimum:"0" doc:"Lifetime in days, 0 = never expires"`
	QuotaGB float64 `json:"quota_gb,omitempty" minimum:"0"`
	Note    string  `json:"note,omitempty" maxLength:"200"`
}

// AddUser creates an account with fresh credentials for every protocol.
func (m *Manager) AddUser(newUser NewUser) (*UserInfo, error) {
	if newUser.Days < 0 || newUser.QuotaGB < 0 {
		return nil, invalid("days and quota cannot be negative")
	}
	var out UserInfo
	err := m.Store.Update(func(st *store.State) error {
		if st.User(newUser.Name) != nil {
			return fmt.Errorf("%w: user %q", ErrConflict, newUser.Name)
		}
		user, err := store.AddUser(st, newUser.Name)
		if err != nil {
			return fmt.Errorf("%w: %v", ErrInvalid, err)
		}
		if newUser.Days > 0 {
			t := m.Now().AddDate(0, 0, newUser.Days).UTC()
			user.ExpiresAt = &t
		}
		user.QuotaGB, user.Note = newUser.QuotaGB, plainText(newUser.Note)
		out = userInfo(user, m.Now(), stats.Snapshot{})
		return nil
	})
	if err != nil {
		return nil, err
	}
	return &out, nil
}

// UserPatch changes an account; nil fields are left alone.
type UserPatch struct {
	Enabled *bool `json:"enabled,omitempty"`
	// ExpireDays sets the expiry to now plus this many days; 0 removes the expiry.
	ExpireDays *int     `json:"expire_days,omitempty" minimum:"0"`
	QuotaGB    *float64 `json:"quota_gb,omitempty" minimum:"0"`
	Note       *string  `json:"note,omitempty" maxLength:"200"`
}

// UpdateUser applies a patch to an account.
func (m *Manager) UpdateUser(name string, patch UserPatch) (*UserInfo, error) {
	if (patch.ExpireDays != nil && *patch.ExpireDays < 0) || (patch.QuotaGB != nil && *patch.QuotaGB < 0) {
		return nil, invalid("days and quota cannot be negative")
	}
	var out UserInfo
	snap := m.snapshot()
	err := m.Store.Update(func(st *store.State) error {
		user := st.User(name)
		if user == nil {
			return notFound("no user %q", name)
		}
		if patch.Enabled != nil {
			user.Enabled = *patch.Enabled
		}
		if patch.ExpireDays != nil {
			if *patch.ExpireDays == 0 {
				user.ExpiresAt = nil
			} else {
				t := m.Now().AddDate(0, 0, *patch.ExpireDays).UTC()
				user.ExpiresAt = &t
			}
		}
		if patch.QuotaGB != nil {
			user.QuotaGB = *patch.QuotaGB
			// Apply the new cap at once; the running server re-checks it too.
			used := float64(monthTotal(snap, user.Name))
			user.QuotaExceeded = user.QuotaGB > 0 && used >= user.QuotaGB*stats.GiB
		}
		if patch.Note != nil {
			user.Note = plainText(*patch.Note)
		}
		out = userInfo(user, m.Now(), snap)
		return nil
	})
	if err != nil {
		return nil, err
	}
	return &out, nil
}

// DeleteUser removes an account.
func (m *Manager) DeleteUser(name string) error {
	return m.Store.Update(func(st *store.State) error {
		if err := store.DeleteUser(st, name); err != nil {
			return notFound("no user %q", name)
		}
		return nil
	})
}

// ResetUser issues new credentials; the old links stop working.
func (m *Manager) ResetUser(name string) (*UserInfo, error) {
	var out UserInfo
	err := m.Store.Update(func(st *store.State) error {
		u := st.User(name)
		if u == nil {
			return notFound("no user %q", name)
		}
		store.ResetCredentials(u)
		out = userInfo(u, m.Now(), m.snapshot())
		return nil
	})
	if err != nil {
		return nil, err
	}
	return &out, nil
}

// ResetUsage restarts a user's count for this month (lifetime totals stay)
// and lets them back in if they were blocked for exceeding the quota. A
// running server applies it within seconds.
func (m *Manager) ResetUsage(name string) (*UserInfo, error) {
	var out UserInfo
	err := m.Store.Update(func(st *store.State) error {
		user := st.User(name)
		if user == nil {
			return notFound("no user %q", name)
		}
		now := m.Now().UTC()
		user.UsageResetAt = &now
		user.QuotaExceeded = false
		out = userInfo(user, m.Now(), m.snapshot())
		out.Usage.MonthBytes, out.Usage.MonthUp, out.Usage.MonthDown = 0, 0, 0
		return nil
	})
	if err != nil {
		return nil, err
	}
	return &out, nil
}

// Links returns the user's share links.
func (m *Manager) Links(name string) (*LinkSet, error) {
	st, err := m.Store.Load()
	if err != nil {
		return nil, err
	}
	user := st.User(name)
	if user == nil {
		return nil, notFound("no user %q", name)
	}
	set := &LinkSet{User: user.Name, Subscription: serverconf.SubscriptionLink(st, user), Links: []Link{}}
	for _, l := range serverconf.Links(st, m.Store, user) {
		set.Links = append(set.Links, Link{Protocol: l.Protocol, URL: l.URL})
	}
	for _, spec := range protocols.Specs() {
		if p := st.Server.Protocols[spec.Key]; spec.FileExt == "" || p == nil || !p.Enabled {
			continue
		}
		if set.Files == nil {
			set.Files = map[string]string{}
		}
		set.Files[spec.Key] = serverconf.FileURL(st, user, spec.Key)
		if store.IsOpenVPN(spec.Key) {
			if set.OVPN == nil {
				set.OVPN = map[string]string{}
			}
			set.OVPN[spec.Key] = set.Files[spec.Key]
		}
	}
	return set, nil
}

// File returns a user's config file for a protocol: its suggested name and
// content. proto is a protocol key ("wireguard", "openvpn-udp"); "udp" and
// "tcp" mean the OpenVPN variants.
func (m *Manager) File(name, proto string) (filename, content string, err error) {
	st, err := m.Store.Load()
	if err != nil {
		return "", "", err
	}
	user := st.User(name)
	if user == nil {
		return "", "", notFound("no user %q", name)
	}
	if proto == "udp" || proto == "tcp" {
		proto = "openvpn-" + proto
	}
	if p, ok := protocols.Get(proto); !ok {
		return "", "", notFound("unknown protocol %q", proto)
	} else if p.Spec().FileExt == "" {
		return "", "", invalid("%s has no config file; use its share link", proto)
	}
	filename, content, err = serverconf.File(st, user, proto)
	if err != nil {
		return "", "", invalid("%v", err)
	}
	return filename, content, nil
}

// OVPN returns the user's OpenVPN config file for proto ("openvpn-udp" or
// "openvpn-tcp"; "udp" and "tcp" are accepted).
func (m *Manager) OVPN(name, proto string) (string, error) {
	st, err := m.Store.Load()
	if err != nil {
		return "", err
	}
	user := st.User(name)
	if user == nil {
		return "", notFound("no user %q", name)
	}
	proto = "openvpn-" + strings.TrimPrefix(proto, "openvpn-")
	if !store.IsOpenVPN(proto) {
		return "", invalid("protocol must be udp or tcp")
	}
	text, err := serverconf.OVPN(st, user, proto)
	if err != nil {
		return "", invalid("%v", err)
	}
	return text, nil
}

// API returns the web API settings, token included.
func (m *Manager) API() (store.API, error) {
	st, err := m.Store.Load()
	if err != nil {
		return store.API{}, err
	}
	return st.Server.API, nil
}

// APIPatch changes the web API settings; nil fields are left alone.
type APIPatch struct {
	Enabled *bool
	Listen  *string
	Port    *int
	// TLS serves the API over HTTPS with the server's certificate.
	TLS *bool
	// NewToken issues a fresh token.
	NewToken bool
}

// SetAPI updates the web API settings.
func (m *Manager) SetAPI(patch APIPatch) (store.API, error) {
	var out store.API
	err := m.Store.Update(func(st *store.State) error {
		api := &st.Server.API
		if patch.Enabled != nil {
			api.Enabled = *patch.Enabled
		}
		if patch.Listen != nil {
			api.Listen = *patch.Listen
		}
		if patch.Port != nil {
			if *patch.Port < 1 || *patch.Port > 65535 {
				return invalid("port %d is out of range", *patch.Port)
			}
			api.Port = *patch.Port
		}
		if patch.TLS != nil {
			api.TLS = *patch.TLS
		}
		if patch.NewToken {
			api.Token = store.RandomHex(24)
		}
		out = *api
		return nil
	})
	return out, err
}

func monthTotal(snap stats.Snapshot, name string) int64 {
	if u := snap.Users[name]; u != nil {
		return u.MonthTotal()
	}
	return 0
}

func mapKeys[V any](m map[string]V) []string {
	keys := make([]string, 0, len(m))
	for k := range m {
		keys = append(keys, k)
	}
	return keys
}

// Logs returns the last records of the server log (oldest first) as text
// lines (logs.Record.Text). It holds what the server and sing-box reported:
// starts, reloads, quota blocks, warnings and errors.
func (m *Manager) Logs(lines int) ([]string, error) {
	if lines <= 0 || lines > MaxLogRecords {
		return nil, invalid("lines must be between 1 and %d", MaxLogRecords)
	}
	records, err := logs.Tail(m.Store.Dir, lines)
	if err != nil {
		return nil, err
	}
	text := make([]string, len(records))
	for i, rec := range records {
		text[i] = rec.Text()
	}
	return text, nil
}

// plainText drops control and invisible formatting characters from free text
// that the CLI and the TUI print later (a note cannot move the terminal's
// cursor or hide itself); line breaks and tabs become spaces.
func plainText(s string) string {
	var out strings.Builder
	for _, r := range s {
		switch {
		case r == '\n' || r == '\r' || r == '\t':
			out.WriteByte(' ')
		case unicode.IsControl(r) || unicode.Is(unicode.Cf, r):
		default:
			out.WriteRune(r)
		}
	}
	return strings.TrimSpace(out.String())
}
