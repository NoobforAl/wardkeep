package engine

import (
	"context"
	"errors"
	"net"
	"path/filepath"
	"slices"
	"sync/atomic"
	"time"

	"github.com/sagernet/sing-box/adapter"
	"github.com/sagernet/sing-tun"
	"github.com/sagernet/sing/common/bufio"
	N "github.com/sagernet/sing/common/network"

	"github.com/NoobforAl/wardkeep/core/logrec"
	"github.com/NoobforAl/wardkeep/core/profile"
	"github.com/NoobforAl/wardkeep/core/singbox"
	"github.com/NoobforAl/wardkeep/core/usage"
)

// msgDataLimit is the sentence of ErrDataLimit.
const msgDataLimit = "the data limit you set for this server is reached"

var errDataLimit = errors.New(msgDataLimit)

// Usage is the saved count of the data each server carried, with the user's limits.
func (e *Engine) Usage() *usage.Ledger {
	e.usageOnce.Do(func() {
		var err error
		e.usage, err = usage.Open(filepath.Join(e.dataDir(), "usage.json"), e.cfg.Now)
		if err != nil {
			e.logWith(logrec.LevelWarn, logFields{err: err}, "the saved data usage cannot be read; counting starts again")
		}
	})
	return e.usage
}

// usageTracker counts the traffic of every server in a sing-box instance, one pair of counters each. What goes
// around the VPN (bypass lists, local networks) and DNS that sing-box answers itself belong to no server.
type usageTracker struct {
	servers map[string]*usageCounter
}

type usageCounter struct {
	up, down atomic.Int64
	// last is what was already taken; only take uses it.
	last usage.Amount
}

func (c *usageCounter) take() usage.Amount {
	now := usage.Amount{Up: c.up.Load(), Down: c.down.Load()}
	d := usage.Amount{Up: now.Up - c.last.Up, Down: now.Down - c.last.Down}
	c.last = now
	return d
}

func newUsageTracker(profiles []*profile.Profile) *usageTracker {
	t := &usageTracker{servers: make(map[string]*usageCounter, len(profiles))}
	for _, p := range profiles {
		t.servers[p.ID] = &usageCounter{}
	}
	return t
}

// counter finds the server a connection leaves through: the groups in front of it ("auto", the selector) are in
// the chain too.
func (t *usageTracker) counter(metadata adapter.InboundContext, matched adapter.Outbound) *usageCounter {
	for _, v := range slices.Backward(metadata.OutboundChain) {
		if c := t.servers[v.Tag()]; c != nil {
			return c
		}
	}
	if matched != nil {
		return t.servers[matched.Tag()]
	}
	return nil
}

func (t *usageTracker) RoutedConnection(_ context.Context, conn net.Conn, metadata adapter.InboundContext, _ adapter.Rule, matched adapter.Outbound) net.Conn {
	c := t.counter(metadata, matched)
	if c == nil {
		return conn
	}
	return bufio.NewInt64CounterConn(conn, []*atomic.Int64{&c.up}, []*atomic.Int64{&c.down})
}

func (t *usageTracker) RoutedPacketConnection(_ context.Context, conn N.PacketConn, metadata adapter.InboundContext, _ adapter.Rule, matched adapter.Outbound) N.PacketConn {
	c := t.counter(metadata, matched)
	if c == nil {
		return conn
	}
	return bufio.NewInt64CounterPacketConn(conn, []*atomic.Int64{&c.up}, nil, []*atomic.Int64{&c.down}, nil)
}

func (t *usageTracker) RoutedFlow(_ context.Context, metadata adapter.InboundContext, _ adapter.Rule, matched adapter.Outbound) tun.FlowTracker {
	c := t.counter(metadata, matched)
	if c == nil {
		c = &usageCounter{} // counted for nobody
	}
	return usageFlow{c}
}

type usageFlow struct{ c *usageCounter }

func (f usageFlow) AttachFlow(tun.FlowHandle)     {}
func (f usageFlow) CountForward(n int)            { f.c.up.Add(int64(n)) }
func (f usageFlow) CountReverse(n int)            { f.c.down.Add(int64(n)) }
func (f usageFlow) FlowEstablished()              {}
func (f usageFlow) CloseFlow(tun.FlowCloseReason) {}

// countLocked saves what the servers carried since the last call, puts the use of the current one into state and
// says whether a server in use has reached its limit. e.mu must be held.
func (e *Engine) countLocked(state *State, carried map[string]usage.Amount) (over bool) {
	ledger := e.Usage()
	busiest := e.usageOf
	var most int64
	for id, a := range carried {
		if a.Total() == 0 {
			continue
		}
		if err := ledger.Add(id, a); err != nil {
			e.logWith(logrec.LevelWarn, logFields{err: err}, "the data usage could not be saved")
		}
		if a.Total() > most {
			busiest, most = id, a.Total()
		}
		over = over || ledger.Blocked(id)
	}
	// "auto" picks the server itself: show the one the traffic goes through.
	e.usageOf = busiest
	id := state.Selected
	if id == singbox.TagAuto || id == "" {
		id = busiest
	}
	if id != "" {
		now := ledger.Now(id)
		state.Usage = &now
	}
	return over
}

// limitReachedLocked ends the use of a server that has reached its limit while connected: startLocked goes on
// without it, or reports the error when there is no other. e.mu must be held.
func (e *Engine) limitReachedLocked() {
	opts := e.opts
	opts.Selected = e.state.Selected
	_ = e.startLocked(e.profiles, opts)
}

// admitLocked leaves out the servers whose data limit is reached. When that is the selected one, the next in the
// user's order takes its place if failover is on, so the traffic stays in a tunnel; otherwise it is an error.
func (e *Engine) admitLocked(profiles []*profile.Profile, opts singbox.Options) ([]*profile.Profile, singbox.Options, error) {
	ledger := e.Usage()
	free := make([]*profile.Profile, 0, len(profiles))
	for _, p := range profiles {
		if !ledger.Blocked(p.ID) {
			free = append(free, p)
		}
	}
	if len(free) == len(profiles) {
		return profiles, opts, nil
	}
	if len(free) == 0 {
		return nil, opts, errDataLimit
	}
	if opts.Selected == "" || opts.Selected == singbox.TagAuto || findProfile(free, opts.Selected) != nil {
		return free, opts, nil
	}
	if !opts.Failover {
		return nil, opts, errDataLimit
	}
	for _, id := range rotateAfter(profileOrder(profiles), opts.Selected) {
		p := findProfile(free, id)
		// Tor, a DNS tunnel and a mesh only run when the user picks them.
		if p == nil || p.Protocol == profile.Tor || p.Protocol == profile.DNSTT || p.Protocol == profile.Tailscale {
			continue
		}
		e.logWith(logrec.LevelWarn, logFields{profile: opts.Selected, code: ErrDataLimit}, "data limit reached, using the next profile (%s)", id)
		e.carryFailover = &FailoverEvent{From: opts.Selected, To: id, Reason: msgDataLimit, Code: ErrDataLimit, At: time.Now()}
		opts.Selected = id
		return free, opts, nil
	}
	return nil, opts, errDataLimit
}
