package engine

import (
	"context"
	"fmt"
	"net"
	"strings"
	"time"

	box "github.com/sagernet/sing-box"
	"github.com/sagernet/sing-box/common/urltest"
	M "github.com/sagernet/sing/common/metadata"

	"github.com/NoobforAl/wardkeep/core/logrec"
	"github.com/NoobforAl/wardkeep/core/netcheck"
	"github.com/NoobforAl/wardkeep/core/profile"
	"github.com/NoobforAl/wardkeep/core/singbox"
)

// FailoverEvent is reported in State when the engine switches profiles on its own.
type FailoverEvent struct {
	From   string `json:"from"`
	To     string `json:"to"`
	Reason string `json:"reason"`
	// Code is ErrDataLimit when the switch was made for a data limit; empty for a failure.
	Code string    `json:"code,omitempty"`
	At   time.Time `json:"at"`
}

const failThreshold = 2

// profileOrder lists profile IDs in the user's order. Skipped profiles have
// no outbound, so probing them simply fails and they are passed over.
func profileOrder(profiles []*profile.Profile) []string {
	order := make([]string, 0, len(profiles))
	for _, p := range profiles {
		order = append(order, p.ID)
	}
	return order
}

// failoverLoop health-checks the selected profile. After failThreshold
// consecutive failures it checks whether the device is online at all: if not,
// it reports NoNetwork and waits; if so, it switches to the next profile (in
// the user's order) that passes a probe.
func (e *Engine) failoverLoop(ctx context.Context, instance *box.Box, order []string, opts singbox.Options) {
	interval := opts.FailoverInterval
	if interval <= 0 {
		interval = 30 * time.Second
	}
	testURL := opts.TestURL
	if testURL == "" {
		testURL = "https://www.gstatic.com/generate_204"
	}
	// The first check runs soon after start to catch a dead profile quickly.
	timer := time.NewTimer(min(3*time.Second, interval))
	defer timer.Stop()
	failures := 0
	for {
		select {
		case <-ctx.Done():
			return
		case <-timer.C:
		}
		timer.Reset(interval)

		e.mu.Lock()
		if e.instance != instance {
			e.mu.Unlock()
			return
		}
		current := e.state.Selected
		e.mu.Unlock()
		if current == singbox.TagAuto || current == "" {
			continue // the urltest group already picks a working profile
		}

		err := e.probe(ctx, instance, current, testURL)
		if err == nil {
			if failures > 0 {
				e.updateState(instance, func(s *State) { s.NoNetwork = false })
			}
			failures = 0
			continue
		}
		failures++
		e.logWith(logrec.LevelWarn, logFields{profile: current, err: err}, "health check failed (%d/%d)", failures, failThreshold)
		if failures < failThreshold {
			// Confirm quickly instead of waiting a full interval.
			timer.Reset(min(5*time.Second, interval))
			continue
		}

		if nerr := e.netCheck(ctx, instance); nerr != nil {
			e.logWith(logrec.LevelWarn, logFields{code: ErrNoNetwork, err: nerr}, "no internet connection, not switching")
			e.updateState(instance, func(s *State) { s.NoNetwork = true })
			continue
		}
		e.updateState(instance, func(s *State) { s.NoNetwork = false })

		next := ""
		for _, tag := range rotateAfter(order, current) {
			if e.probe(ctx, instance, tag, testURL) == nil {
				next = tag
				break
			}
		}
		if next == "" {
			e.logWith(logrec.LevelError, logFields{err: err}, "all profiles are unreachable")
			e.updateState(instance, func(s *State) { s.Error = "all profiles are unreachable" })
			continue
		}
		e.mu.Lock()
		if e.instance == instance {
			e.logWith(logrec.LevelWarn, logFields{profile: current, err: err}, "failover: the profile stopped responding, switching to %s", next)
			_ = e.selectLocked(next, &FailoverEvent{From: current, To: next, Reason: err.Error(), At: time.Now()})
		}
		e.mu.Unlock()
		failures = 0
	}
}

// rotateAfter returns order starting after current, wrapping around, without current.
func rotateAfter(order []string, current string) []string {
	idx := -1
	for i, t := range order {
		if t == current {
			idx = i
			break
		}
	}
	out := make([]string, 0, len(order))
	for i := 1; i <= len(order); i++ {
		t := order[(idx+i+len(order))%len(order)]
		if t != current {
			out = append(out, t)
		}
	}
	return out
}

// updateState mutates the state if instance is still the running one.
func (e *Engine) updateState(instance *box.Box, mutate func(*State)) {
	e.mu.Lock()
	defer e.mu.Unlock()
	if e.instance != instance {
		return
	}
	s := e.state
	mutate(&s)
	e.setState(s)
}

// probe runs one URL test through the given profile's outbound.
func (e *Engine) probe(ctx context.Context, instance *box.Box, tag, testURL string) error {
	dialer, ok := lookupDialer(instance, tag)
	if !ok {
		return fmt.Errorf("profile %s is not running", tag)
	}
	// Endpoints that connect in the background (OpenVPN) refuse traffic until
	// their handshake finishes; wait for that instead of failing at once.
	readyBy := time.Now().Add(endpointReadyTimeout)
	// A mesh device first logs in to its control server.
	e.mu.Lock()
	meshID := e.meshID
	e.mu.Unlock()
	if meshID != "" && tag == meshID {
		if _, ts, _, err := e.meshEndpoint(); err == nil {
			if err := waitMeshRunning(ctx, ts, meshJoinTimeout); err != nil {
				return err
			}
		}
		readyBy = time.Now().Add(meshJoinTimeout)
	}
	// Tor builds circuits on the first connection, which takes a while.
	timeout := 8 * time.Second
	e.mu.Lock()
	viaTor := e.torRun != nil
	viaRVPN := e.rvpnRun != nil
	if viaTor || e.dnsttRun != nil || viaRVPN {
		timeout = 40 * time.Second
	}
	e.mu.Unlock()
	if viaTor {
		readyBy = time.Now().Add(torProbeBudget)
	}
	for attempt := 1; ; attempt++ {
		pctx, cancel := context.WithTimeout(ctx, timeout)
		_, err := urltest.URLTest(pctx, testURL, dialer)
		cancel()
		if err != nil && viaRVPN {
			// The helper knows why (the handshake, the certificate, the path); sing-box only saw a refused request.
			if why := e.rvpnFailure(ctx); why != nil {
				return why
			}
		}
		if err == nil || time.Now().After(readyBy) {
			return err
		}
		pause := 250 * time.Millisecond
		switch {
		case strings.Contains(err.Error(), "not ready"):
		case viaTor && attempt < torProbeAttempts && torStreamFailed(err):
			// Tor gave up on one stream (its exit or circuit was slow); the next one may take another circuit.
			e.logWith(logrec.LevelInfo, logFields{profile: tag, err: err}, "the test request through Tor failed; trying again (%d/%d)", attempt+1, torProbeAttempts)
			pause = time.Second
		default:
			return err
		}
		select {
		case <-ctx.Done():
			return err
		case <-time.After(pause):
		}
	}
}

// A test request through Tor is tried up to torProbeAttempts times within torProbeBudget: Arti answers a stream
// it could not open in about 10 s with a SOCKS failure, and the first streams of a new circuit often are that slow.
const (
	torProbeAttempts = 4
	torProbeBudget   = 90 * time.Second
)

// torStreamFailed reports a failure of one Tor stream (worth another try), as opposed to Tor being gone.
func torStreamFailed(err error) bool {
	text := err.Error()
	return strings.Contains(text, "socks5: request rejected") || strings.Contains(text, "TTL expired") ||
		strings.Contains(text, "deadline exceeded") || strings.Contains(text, "timeout")
}

// endpointReadyTimeout is how long a probe waits for an endpoint that is still connecting.
const endpointReadyTimeout = 15 * time.Second

// meshJoinTimeout is how long a mesh device may take to log in and learn its peers.
const meshJoinTimeout = 45 * time.Second

// netCheck tests internet access through the tunnel's direct outbound, which
// bypasses the VPN (protected socket on Android).
func (e *Engine) netCheck(ctx context.Context, instance *box.Box) error {
	dial := func(ctx context.Context, network, addr string) (net.Conn, error) {
		direct, ok := instance.Outbound().Outbound(singbox.TagDirect)
		if !ok {
			var d net.Dialer
			return d.DialContext(ctx, network, addr)
		}
		return direct.DialContext(ctx, network, M.ParseSocksaddr(addr))
	}
	check := e.cfg.NetCheck
	if check == nil {
		check = netcheck.OnlineDial
	}
	return check(ctx, dial)
}

// name returns a profile's display name; e.mu must be held.
func (e *Engine) name(tag string) string {
	if n, ok := e.names[tag]; ok {
		return n
	}
	return tag
}

// nameLocked is name for callers that do not hold e.mu.
func (e *Engine) nameLocked(tag string) string {
	e.mu.Lock()
	defer e.mu.Unlock()
	return e.name(tag)
}
