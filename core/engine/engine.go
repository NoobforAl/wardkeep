// Package engine runs a tunnel built from profiles and reports its state.
package engine

import (
	"context"
	"encoding/json"
	"errors"
	"fmt"
	"net"
	"path/filepath"
	"regexp"
	"strings"
	"sync"
	"sync/atomic"
	"time"

	box "github.com/sagernet/sing-box"
	"github.com/sagernet/sing-box/adapter"
	"github.com/sagernet/sing-box/common/trafficcontrol"
	"github.com/sagernet/sing-box/common/urltest"
	"github.com/sagernet/sing-box/include"
	"github.com/sagernet/sing-box/log"
	"github.com/sagernet/sing-box/option"
	sjson "github.com/sagernet/sing/common/json"
	M "github.com/sagernet/sing/common/metadata"
	"github.com/sagernet/sing/service"

	"github.com/NoobforAl/wardkeep/core/logrec"
	"github.com/NoobforAl/wardkeep/core/netcheck"
	"github.com/NoobforAl/wardkeep/core/profile"
	"github.com/NoobforAl/wardkeep/core/singbox"
	"github.com/NoobforAl/wardkeep/core/usage"
)

// Status of the engine.
type Status string

const (
	StatusStopped  Status = "disconnected"
	StatusStarting Status = "connecting"
	StatusRunning  Status = "connected"
	StatusError    Status = "error"
)

// State is a snapshot reported to the UI.
type State struct {
	Status Status    `json:"status"`
	Since  time.Time `json:"since,omitzero"`
	Error  string    `json:"error,omitempty"`
	// ErrorCode is the kind of failure Error describes (ErrTimeout, ErrAuth, ...),
	// for apps that word it in their own language; empty for something unusual.
	ErrorCode string   `json:"error_code,omitempty"`
	Skipped   []string `json:"skipped,omitempty"`
	// Selected is the active profile ID, or "auto".
	Selected  string `json:"selected,omitempty"`
	UpBps     int64  `json:"up_bps"`
	DownBps   int64  `json:"down_bps"`
	UpTotal   int64  `json:"up_total"`
	DownTotal int64  `json:"down_total"`
	// NoNetwork is set while connected but the device has no internet at all.
	NoNetwork bool `json:"no_network,omitempty"`
	// Failover describes the most recent automatic switch, if any.
	Failover *FailoverEvent `json:"failover,omitempty"`
	// Progress is the current (or, on error, the failed) connection stage.
	Progress *Progress `json:"progress,omitempty"`
	// ProfileName is the display name of Selected ("auto" for the auto group).
	ProfileName string `json:"profile_name,omitempty"`
	// TorPath is the Tor circuit the traffic rides, relay by relay (bridge or guard, middle, exit), once
	// known; empty for anything but a running Tor profile.
	TorPath []TorHop `json:"tor_path,omitempty"`
	// Usage is what the current server has carried today, this month and in all (while connected).
	Usage *usage.Now `json:"usage,omitempty"`
}

// TorHop is one relay of the Tor circuit: its role and, when known, the country it is in.
type TorHop struct {
	Role    string `json:"role"`
	Country string `json:"country,omitempty"`
}

// Config sets up an engine.
type Config struct {
	// DataDir holds the sing-box cache file. Defaults to the OS temp dir.
	DataDir string
	// OnState is called on every state change and once per second with traffic while running.
	OnState func(State)
	// OnLog receives the engine's log records (its own, sing-box's and its helpers': Tor, the DNS tunnel,
	// DNSCrypt), already gated by the level (core/logrec) and scrubbed of addresses.
	OnLog func(logrec.Record)
	// Platform provides TUN, socket protection and interface monitoring on
	// mobile OSes (see core/mobile). Nil on desktop.
	Platform adapter.PlatformInterface
	// CertificateStore overrides sing-box's CA store ("system", "mozilla", "chrome").
	// Android needs "mozilla": Go cannot read the system store there.
	CertificateStore string
	// NetCheck reports whether the device is online, dialing through dial
	// (the tunnel's direct outbound). Nil uses netcheck.OnlineDial.
	NetCheck func(ctx context.Context, dial netcheck.DialFunc) error
	// SkipHandshake reports "connected" as soon as the tunnel is up, without
	// first reaching a server through it (tests with unreachable servers).
	SkipHandshake bool
	// Tun opens TUN devices for engines other than sing-box (AmneziaWG).
	// Provided on Android by core/mobile; nil elsewhere.
	Tun TunProvider
	// Now is the device's clock in its own time zone, for data limits per day and month. Nil uses time.Now;
	// Android provides it, because Go only knows UTC there.
	Now func() time.Time
}

// TunRequest describes the VPN interface to open (JSON sent to the platform).
type TunRequest struct {
	MTU               uint32   `json:"mtu"`
	Inet4Address      []string `json:"inet4_address"`
	Inet6Address      []string `json:"inet6_address"`
	DNSServers        []string `json:"dns_servers"`
	AutoRoute         bool     `json:"auto_route"`
	Inet4RouteRange   []string `json:"inet4_route_range"`
	Inet6RouteRange   []string `json:"inet6_route_range"`
	Inet4RouteExclude []string `json:"inet4_route_exclude"`
	Inet6RouteExclude []string `json:"inet6_route_exclude"`
	IncludePackage    []string `json:"include_package"`
	ExcludePackage    []string `json:"exclude_package"`
	// ExcludeSelf keeps this app's own traffic out of the VPN (engines whose
	// sockets can't be protected one by one).
	ExcludeSelf bool `json:"exclude_self,omitempty"`
	HTTPProxy   *struct {
		Server       string   `json:"server"`
		Port         uint16   `json:"port"`
		BypassDomain []string `json:"bypass_domain"`
	} `json:"http_proxy,omitempty"`
}

// TunProvider opens an OS VPN interface and protects sockets from it.
type TunProvider interface {
	OpenTun(req TunRequest) (fd int, err error)
	Protect(fd int) error
}

// Engine owns at most one running sing-box instance.
type Engine struct {
	cfg Config

	mu       sync.Mutex
	instance *box.Box
	cancel   context.CancelFunc
	state    State
	// awgRun is the running AmneziaWG tunnel when the selected profile uses it.
	awgRun *awgRun
	// torRun is the Tor client behind a selected Tor profile.
	torRun *torRun
	// dnsttRun is the DNS tunnel behind a selected DNS tunnel profile.
	dnsttRun *dnsttRun
	// rvpnRun is the rVPN helper behind a selected rVPN profile.
	rvpnRun *rvpnRun
	// dnsRun is the DNSCrypt forwarder when the resolver setting is a DNSCrypt stamp.
	dnsRun *dnsCryptRun
	// meshID is the ID of the mesh (Tailscale) profile whose endpoint is in the
	// running sing-box config, "" when there is none.
	meshID string
	// carryFailover is reported once the next connection succeeds (a failover
	// that had to restart the engine, e.g. from AmneziaWG to sing-box).
	carryFailover *FailoverEvent
	// profiles and opts are what the current tunnel was started with, for
	// restarts when switching to or from an AmneziaWG profile.
	profiles []*profile.Profile
	opts     singbox.Options
	// names maps profile IDs to display names for the state.
	names map[string]string
	// attempt is the current connect attempt, whose conn id and profile its log records carry.
	attempt atomic.Pointer[attempt]
	// dropReported is set while a failure that already logged its notify record moves the state to error, so
	// setState does not report it a second time. Guarded by mu.
	dropReported bool
	// steps follows the current connect attempt for the log (steps.go). Guarded by mu.
	steps stepLog
	// usage is opened by Usage(), which is the way to it.
	usage     *usage.Ledger
	usageOnce sync.Once
	// usageOf is the server the traffic went through last. Guarded by mu.
	usageOf string
}

// New returns an idle engine.
func New(cfg Config) *Engine {
	return &Engine{cfg: cfg, state: State{Status: StatusStopped}}
}

// State returns the current state.
func (e *Engine) State() State {
	e.mu.Lock()
	defer e.mu.Unlock()
	return e.state
}

// setState must be called with e.mu held.
func (e *Engine) setState(state State) {
	if state.Selected != "" {
		state.ProfileName = e.name(state.Selected)
	} else {
		state.ProfileName = ""
	}
	if e.carryFailover != nil && (state.Status == StatusRunning || state.Failover != nil) {
		if state.Failover == nil {
			state.Failover = e.carryFailover
		} else {
			// Later hops failed too: report the switch from the profile the user picked.
			f := *state.Failover
			f.From, f.Reason, f.Code = e.carryFailover.From, e.carryFailover.Reason, e.carryFailover.Code
			state.Failover = &f
		}
		e.carryFailover = nil
	}
	// The Tor circuit belongs to the running Tor profile, whichever code replaces the state.
	if state.Status == StatusRunning && e.torRun != nil && len(state.TorPath) == 0 {
		state.TorPath = e.torRun.path
	}
	state.ErrorCode = ""
	if state.Status == StatusError {
		state.ErrorCode = errorCode(state.Error)
	}
	prev := e.state.Status
	e.state = state
	e.notifyDropLocked(prev, state)
	e.logStepLocked(state)
	if e.cfg.OnState != nil {
		e.cfg.OnState(state)
	}
}

// systemDNS names the operating system's resolver for sing-box's "local" DNS
// when Go cannot find it alone (Android); "" keeps sing-box's own lookup.
func (e *Engine) systemDNS() string {
	p, ok := e.cfg.Platform.(interface{ SystemDNS() []string })
	if !ok {
		return ""
	}
	servers := p.SystemDNS()
	if len(servers) == 0 {
		// Never leave a phone with the resolver that cannot work (it asks [::1]:53 and every
		// server name fails): a public one is better than none.
		e.logf("warn", "the network reports no DNS server; using a public resolver for server names")
		return fallbackLocalDNS
	}
	if strings.Contains(servers[0], ":") {
		return "udp://[" + servers[0] + "]"
	}
	return "udp://" + servers[0]
}

// fallbackLocalDNS resolves server names on a phone whose network names no DNS server.
const fallbackLocalDNS = "udp://1.1.1.1"

// CheckConfig validates a generated config against sing-box's schema without starting it.
func CheckConfig(cfg map[string]any) error {
	_, err := parseOptions(include.Context(context.Background()), cfg)
	return err
}

func parseOptions(ctx context.Context, cfg map[string]any) (option.Options, error) {
	raw, err := json.Marshal(cfg)
	if err != nil {
		return option.Options{}, err
	}
	return sjson.UnmarshalExtendedContext[option.Options](ctx, raw)
}

type logWriter struct{ e *Engine }

// ansiEscape matches terminal color codes, which sing-box adds to log lines.
var ansiEscape = regexp.MustCompile(`\x1b\[[0-9;]*m`)

func (w logWriter) WriteMessage(level log.Level, message string) {
	// sing-box hands the platform writer every level, including per-connection info and debug lines (which name
	// destinations: the record is scrubbed); the gate keeps what the chosen level asks for.
	recLevel := singboxLevel(level)
	fatal := recLevel == logrec.LevelFatal
	if w.e.cfg.OnLog == nil || (!fatal && !logrec.Enabled(recLevel)) {
		return
	}
	target, text := splitSingboxLine(ansiEscape.ReplaceAllString(message, ""))
	rec := logrec.Record{Time: time.Now(), Level: recLevel, Source: logrec.SourceSingBox, Target: target, Msg: text}
	if fatal {
		// sing-box stops on a fatal error, and nothing else reports why.
		rec.Code, rec.Notify = ErrEngineFatal, true
	}
	w.e.deliver(rec, false)
}

func (e *Engine) dataDir() string {
	if e.cfg.DataDir != "" {
		return e.cfg.DataDir
	}
	// Old project name, kept so the cache already there is reused.
	return filepath.Join(osTempDir(), "omnitun")
}

// newBox builds and creates (but does not start) a sing-box instance.
func (e *Engine) newBox(cfg map[string]any) (*box.Box, context.Context, context.CancelFunc, error) {
	if e.cfg.CertificateStore != "" {
		cfg["certificate"] = map[string]any{"store": e.cfg.CertificateStore}
	}
	cfg["experimental"] = map[string]any{
		"cache_file": map[string]any{"enabled": true, "path": filepath.Join(e.dataDir(), "cache.db")},
	}
	if err := ensureDir(e.dataDir()); err != nil {
		return nil, nil, nil, err
	}
	ctx, cancel := context.WithCancel(include.Context(context.Background()))
	if e.cfg.Platform != nil {
		service.MustRegister[adapter.PlatformInterface](ctx, e.cfg.Platform)
	}
	options, err := parseOptions(ctx, cfg)
	if err != nil {
		cancel()
		return nil, nil, nil, err
	}
	instance, err := box.New(box.Options{Context: ctx, Options: options, PlatformLogWriter: logWriter{e}})
	if err != nil {
		cancel()
		return nil, nil, nil, err
	}
	return instance, ctx, cancel, nil
}

// Start builds a config for profiles and starts the tunnel. A running tunnel is stopped first.
func (e *Engine) Start(profiles []*profile.Profile, opts singbox.Options) error {
	e.mu.Lock()
	defer e.mu.Unlock()
	e.carryFailover = nil
	selected := opts.Selected
	if selected == "" {
		selected = singbox.TagAuto
	}
	e.beginAttemptLocked(selected)
	return e.startLocked(profiles, opts)
}

// startLocked replaces whatever is running. e.mu must be held. It doesn't
// report "disconnected" in between, which on Android would stop the VPN service.
func (e *Engine) startLocked(profiles []*profile.Profile, opts singbox.Options) error {
	_ = e.teardownLocked()
	e.profiles, e.opts = profiles, opts

	selected := opts.Selected
	if selected == "" {
		selected = singbox.TagAuto
	}
	e.names = map[string]string{singbox.TagAuto: "auto"}
	for _, p := range profiles {
		p.EnsureID()
		e.names[p.ID] = p.DisplayName()
	}
	e.usageOf = ""
	fail := func(stage string, err error) error { return e.failLocked(stage, err) }
	// e.profiles keeps the ones over their limit: it is a new day or month some time.
	profiles, opts, err := e.admitLocked(profiles, opts)
	if err != nil {
		e.logWith(logrec.LevelWarn, logFields{profile: selected, code: ErrDataLimit}, "not connecting: %v", err)
		state := State{Status: StatusError, Error: msgDataLimit}
		if selected != singbox.TagAuto {
			state.Selected = selected
		}
		e.setState(state)
		return err
	}
	if opts.Selected != "" {
		selected = opts.Selected
	}
	e.setState(State{Status: StatusStarting, Selected: selected, Progress: progress(StagePrepare, "")})
	if sel := findProfile(profiles, selected); sel != nil && sel.Protocol == profile.Tor {
		return e.startTorLocked(sel, profiles, opts)
	}
	if sel := findProfile(profiles, selected); sel != nil && sel.Protocol == profile.DNSTT {
		return e.startDNSTTLocked(sel, profiles, opts)
	}
	if sel := findProfile(profiles, selected); sel != nil && sel.Protocol == profile.RVPN {
		return e.startRVPNLocked(sel, profiles, opts)
	}
	// AmneziaWG has its own engine (sing-box doesn't support it).
	if sel := findProfile(profiles, selected); sel != nil && sel.Protocol == profile.AmneziaWG {
		if opts.Mode != singbox.ModeTUN || e.cfg.Tun == nil {
			return fail(StagePrepare, errors.New("AmneziaWG works in VPN mode on Android (desktop support comes later)"))
		}
		return e.startAWGLocked(sel, profiles, opts)
	}
	return e.startSingboxLocked(profiles, opts, selected)
}

// failLocked reports a failure at a connection stage. e.mu must be held.
func (e *Engine) failLocked(stage string, err error) error {
	message := fmt.Sprintf("%s failed: %s", stageLabel[stage], plainError(err))
	e.logWith(logrec.LevelError, logFields{code: errorCode(message), err: err}, "%s failed", stageLabel[stage])
	e.setState(State{Status: StatusError, Error: message, Progress: progress(stage, "")})
	return fmt.Errorf("%s failed: %w", stageLabel[stage], err)
}

// startSingboxLocked builds and starts the sing-box tunnel. e.mu must be held.
func (e *Engine) startSingboxLocked(profiles []*profile.Profile, opts singbox.Options, selected string) error {
	fail := func(stage string, err error) error { return e.failLocked(stage, err) }
	if opts.TorSocks == "" {
		// Tor profiles only run when selected (Tor must bootstrap first).
		profiles = withoutTor(profiles)
	}
	// So do DNS tunnels and rVPN (their helper must run).
	profiles = withoutHelpers(profiles, opts.Helpers)
	// A mesh device is online only while its profile is the selected one.
	profiles = withoutIdleMesh(profiles, selected)
	if opts.StateDir == "" {
		opts.StateDir = e.meshStateDir()
	}
	if opts.LocalDNS == "" {
		opts.LocalDNS = e.systemDNS()
	}
	if opts.LogLevel == "" {
		// A level changed with logging.set reaches sing-box here, at its next start.
		opts.LogLevel = singboxLogLevel()
	}
	if err := e.startDNSCryptLocked(&opts); err != nil {
		return fail(StagePrepare, err)
	}
	cfg, skipped, err := singbox.Build(profiles, opts)
	if err != nil {
		e.stopDNSCryptLocked()
		return fail(StagePrepare, err)
	}
	var skippedMsgs []string
	for _, s := range skipped {
		skippedMsgs = append(skippedMsgs, s.Error())
		e.logWith(logrec.LevelWarn, logFields{op: "connect", err: s}, "skipped a profile")
	}
	e.logBypassLocked(profiles, opts, true)
	e.logf("info", "starting %d profile(s) in %s mode", len(profiles)-len(skipped), orMode(opts.Mode))

	e.setState(State{Status: StatusStarting, Skipped: skippedMsgs, Selected: selected, Progress: progress(StageEngineStart, "")})
	instance, ctx, cancel, err := e.newBox(cfg)
	if err != nil {
		e.stopDNSCryptLocked()
		return fail(StageEngineStart, err)
	}
	tracker := newUsageTracker(profiles)
	instance.Router().AppendTracker(tracker)
	// instance.Start opens the TUN / listening port, so failures here belong to the tunnel stage.
	if err = instance.Start(); err != nil {
		instance.Close()
		cancel()
		e.stopDNSCryptLocked()
		return fail(StageTunnelUp, err)
	}
	e.instance, e.cancel = instance, cancel
	e.bindDNSCryptLocked(instance)
	e.bindDNSTTLocked(instance)
	e.meshID = ""
	if m := selectedMesh(profiles, selected); m != nil {
		e.meshID = m.ID
	}
	// sing-box's cache file restores the selector's last choice from a previous
	// run, which would silently override the profile chosen now.
	if err := e.applySelectionLocked(selected); err != nil {
		_ = e.stopLocked()
		return fail(StageTunnelUp, err)
	}
	go func() {
		defer e.recoverLoop("connect")
		e.trafficLoop(ctx, instance, tracker)
	}()

	if e.cfg.SkipHandshake {
		e.setState(State{Status: StatusRunning, Since: time.Now(), Skipped: skippedMsgs, Selected: selected, Progress: progress(StageConnected, "")})
		if opts.Failover {
			go func() {
				defer e.recoverLoop("connect")
				e.failoverLoop(ctx, instance, profileOrder(profiles), opts)
			}()
		}
		return nil
	}
	e.setState(State{Status: StatusStarting, Skipped: skippedMsgs, Selected: selected, Progress: progress(StageTunnelUp, "")})
	go func() {
		defer e.recoverLoop("connect")
		e.handshake(ctx, instance, profileOrder(profiles), selected, opts)
	}()
	return nil
}

func orMode(m singbox.Mode) singbox.Mode {
	if m == "" {
		return singbox.ModeProxy
	}
	return m
}

// trafficLoop publishes per-second traffic rates until ctx is cancelled.
func (e *Engine) trafficLoop(ctx context.Context, instance *box.Box, tracker *usageTracker) {
	manager := service.PtrFromContext[trafficcontrol.Manager](ctx)
	if manager == nil {
		return
	}
	ticker := time.NewTicker(time.Second)
	defer ticker.Stop()
	var lastUp, lastDown int64
	for {
		select {
		case <-ctx.Done():
			return
		case <-ticker.C:
		}
		up, down := manager.Total()
		e.mu.Lock()
		if e.instance != instance {
			e.mu.Unlock()
			return
		}
		s := e.state
		s.UpBps, s.DownBps = up-lastUp, down-lastDown
		s.UpTotal, s.DownTotal = up, down
		carried := make(map[string]usage.Amount)
		for id, c := range tracker.servers {
			carried[id] = c.take()
		}
		over := e.countLocked(&s, carried)
		e.setState(s)
		if over {
			e.limitReachedLocked()
			e.mu.Unlock()
			return
		}
		e.mu.Unlock()
		lastUp, lastDown = up, down
	}
}

// Select switches the running tunnel to a profile ID (or "auto") without reconnecting.
func (e *Engine) Select(tag string) error {
	e.mu.Lock()
	defer e.mu.Unlock()
	// AmneziaWG runs outside sing-box, so switching to or from it restarts the tunnel.
	target := findProfile(e.profiles, tag)
	if target != nil && e.Usage().Blocked(tag) {
		return errDataLimit
	}
	// A mesh profile joins its network only while it is selected, so switching to or from one restarts.
	if e.awgRun != nil || e.torRun != nil || e.dnsttRun != nil || e.rvpnRun != nil ||
		(e.instance != nil && (e.meshID != "" || (target != nil && target.Protocol == profile.Tailscale)) && tag != e.meshID) ||
		(e.instance != nil && target != nil && (target.Protocol == profile.Tor || target.Protocol == profile.DNSTT || target.Protocol == profile.RVPN || target.Protocol == profile.AmneziaWG)) {
		if tag != singbox.TagAuto && target == nil {
			return fmt.Errorf("unknown profile %q", tag)
		}
		opts := e.opts
		opts.Selected = tag
		e.carryFailover = nil
		e.beginAttemptLocked(tag)
		return e.startLocked(e.profiles, opts)
	}
	return e.selectLocked(tag, nil)
}

// applySelectionLocked points the selector at tag without touching the state.
func (e *Engine) applySelectionLocked(tag string) error {
	out, ok := e.instance.Outbound().Outbound(singbox.TagSelect)
	if !ok {
		return errors.New("selector not found")
	}
	sel, ok := out.(interface{ SelectOutbound(string) bool })
	if !ok || !sel.SelectOutbound(tag) {
		return fmt.Errorf("cannot select profile %q", tag)
	}
	return nil
}

// Selected returns the profile tag the selector is actually routing through.
func (e *Engine) Selected() string {
	e.mu.Lock()
	defer e.mu.Unlock()
	if e.awgRun != nil {
		return e.awgRun.profile.ID
	}
	if e.torRun != nil && e.instance == nil {
		return e.torRun.profile.ID
	}
	if e.instance == nil {
		return ""
	}
	out, ok := e.instance.Outbound().Outbound(singbox.TagSelect)
	if !ok {
		return ""
	}
	// sing-box 1.14.4 dropped Selector.Now(); OutboundGroup.Selected is its replacement. A selector that has
	// not chosen yet routes through its first member, as Now() reported.
	group, ok := out.(adapter.OutboundGroup)
	if !ok {
		return ""
	}
	if selected := group.Selected("tcp"); selected != nil {
		return selected.Tag()
	}
	if members := group.All(); len(members) > 0 {
		return members[0]
	}
	return ""
}

// selectLocked switches the selector; failover, when set, is recorded in the state.
func (e *Engine) selectLocked(tag string, failover *FailoverEvent) error {
	if e.instance == nil {
		return errors.New("not running")
	}
	out, ok := e.instance.Outbound().Outbound(singbox.TagSelect)
	if !ok {
		return errors.New("selector not found")
	}
	sel, ok := out.(interface{ SelectOutbound(string) bool })
	if !ok || !sel.SelectOutbound(tag) {
		return fmt.Errorf("unknown profile %q", tag)
	}
	state := e.state
	state.Selected = tag
	state.Error, state.NoNetwork = "", false
	if failover != nil {
		state.Failover = failover
	}
	e.setState(state)
	e.logWith(logrec.LevelInfo, logFields{profile: tag}, "switched profile")
	return nil
}

// Stop tears down the tunnel. It is safe to call when nothing is running.
func (e *Engine) Stop() error {
	e.mu.Lock()
	defer e.mu.Unlock()
	e.carryFailover = nil
	return e.stopLocked()
}

func (e *Engine) stopLocked() error {
	if e.instance == nil && e.awgRun == nil && e.torRun == nil {
		return nil
	}
	err := e.teardownLocked()
	e.setState(State{Status: StatusStopped})
	e.logf("info", "stopped")
	e.attempt.Store(nil)
	return err
}

// teardownLocked closes the running tunnel without reporting a state.
func (e *Engine) teardownLocked() error {
	if err := e.Usage().Flush(); err != nil {
		e.logWith(logrec.LevelWarn, logFields{err: err}, "the data usage could not be saved")
	}
	e.stopDNSCryptLocked()
	if run := e.torRun; run != nil {
		e.torRun = nil
		defer run.stop()
	}
	if run := e.dnsttRun; run != nil {
		e.dnsttRun = nil
		defer run.stop()
	}
	if run := e.rvpnRun; run != nil {
		e.rvpnRun = nil
		defer run.stop()
	}
	if e.awgRun != nil {
		e.awgRun.stop()
		e.awgRun = nil
	}
	if e.instance == nil {
		return nil
	}
	err := e.instance.Close()
	e.cancel()
	e.instance, e.cancel, e.meshID = nil, nil, ""
	if err != nil && !errors.Is(err, context.Canceled) {
		return err
	}
	return nil
}

// LatencyResult is the outcome of testing one profile.
type LatencyResult struct {
	ID    string `json:"id"`
	Ms    int    `json:"ms"` // -1 when unreachable
	Error string `json:"error,omitempty"`
}

// TestLatency measures an HTTP round trip through each profile with a
// temporary sing-box instance that has no inbounds, so it works whether or
// not a tunnel is running.
func (e *Engine) TestLatency(ctx context.Context, profiles []*profile.Profile, testURL string) ([]LatencyResult, error) {
	cfg, skipped, err := singbox.Build(profiles, singbox.Options{TestURL: testURL, LogLevel: "error", LocalDNS: e.systemDNS()})
	if err != nil {
		return nil, err
	}
	delete(cfg, "inbounds")
	// The servers' names still have to be resolved, so the DNS section stays.
	cfg["route"] = map[string]any{"default_domain_resolver": "local"}
	tmp := New(Config{
		DataDir:          filepath.Join(e.dataDir(), "latency"),
		Platform:         e.cfg.Platform,
		CertificateStore: e.cfg.CertificateStore,
	})
	instance, boxCtx, cancel, err := tmp.newBox(cfg)
	if err != nil {
		return nil, err
	}
	defer cancel()
	if err := instance.Start(); err != nil {
		instance.Close()
		return nil, err
	}
	defer instance.Close()

	results := make([]LatencyResult, len(profiles))
	var wg sync.WaitGroup
	for i, p := range profiles {
		results[i] = LatencyResult{ID: p.ID, Ms: -1}
		dialer, ok := lookupDialer(instance, p.ID)
		if !ok {
			results[i].Error = "not supported by engine"
			continue
		}
		wg.Add(1)
		go func(res *LatencyResult) {
			defer wg.Done()
			// Derive from the box context: urltest reads the configured root CA pool from it.
			tctx, tcancel := context.WithTimeout(boxCtx, 8*time.Second)
			stop := context.AfterFunc(ctx, tcancel)
			defer stop()
			defer tcancel()
			ms, err := urltest.URLTest(tctx, testURL, dialer)
			if err != nil {
				res.Error = err.Error()
				return
			}
			res.Ms = int(ms)
		}(&results[i])
	}
	wg.Wait()
	for _, r := range results {
		if r.Error != "" {
			e.logWith(logrec.LevelWarn, logFields{op: "test", profile: r.ID, err: errors.New(r.Error), detached: true}, "latency test failed")
		}
	}
	for _, s := range skipped {
		e.logWith(logrec.LevelWarn, logFields{op: "test", err: s, detached: true}, "latency test skipped a profile")
	}
	return results, nil
}

// ErrNoTunnel is returned when no running tunnel can carry the app's own requests.
var ErrNoTunnel = errors.New("the VPN is not connected, or this connection type cannot carry the app's own requests")

// TunnelDialer opens connections through the running tunnel's selected
// outbound, for requests that must not go around the VPN (a subscription whose
// provider is blocked here). Only sing-box based tunnels can do this.
func (e *Engine) TunnelDialer() (func(ctx context.Context, network, addr string) (net.Conn, error), error) {
	e.mu.Lock()
	instance, status := e.instance, e.state.Status
	e.mu.Unlock()
	if instance == nil || status != StatusRunning {
		return nil, ErrNoTunnel
	}
	out, ok := lookupDialer(instance, singbox.TagSelect)
	if !ok {
		return nil, ErrNoTunnel
	}
	return func(ctx context.Context, network, addr string) (net.Conn, error) {
		return out.DialContext(ctx, network, M.ParseSocksaddr(addr))
	}, nil
}

func lookupDialer(instance *box.Box, tag string) (adapter.Outbound, bool) {
	if out, ok := instance.Outbound().Outbound(tag); ok {
		return out, true
	}
	if ep, ok := instance.Endpoint().Get(tag); ok {
		return ep, true
	}
	return nil, false
}
