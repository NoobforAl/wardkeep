// Package mobile is the gomobile-bound entry point for Android (and later iOS).
//
// It runs the same control server as wardkeep-svc inside the app process, so
// the Flutter UI talks to it exactly like on desktop, and plugs the OS VPN
// API into sing-box through Platform.
package mobile

import (
	"encoding/json"
	"errors"
	"os"
	"sync"
	"sync/atomic"
	"time"

	"github.com/NoobforAl/wardkeep/core/control"
	"github.com/NoobforAl/wardkeep/core/engine"
	"github.com/NoobforAl/wardkeep/core/logrec"
)

// Platform is implemented natively (Kotlin VpnService on Android).
// gomobile restricts signatures to basic types, so structured data is JSON.
type Platform interface {
	// OpenTun establishes the VPN interface described by tunJSON (see tunConfig)
	// and returns its file descriptor. The caller keeps ownership of the fd.
	OpenTun(tunJSON string) (int32, error)
	// Protect makes a socket bypass the VPN (VpnService.protect).
	Protect(fd int32) error
	// Interfaces returns the device's network interfaces as JSON (see netInterface).
	Interfaces() (string, error)
	// StartMonitor begins reporting default-network changes to listener.
	StartMonitor(listener DefaultNetworkListener) error
	// CloseMonitor stops reporting.
	CloseMonitor() error
	// StateChanged reports the engine state as JSON (see notifyState): status is
	// "connecting", "connected", "disconnected" or "error"; it is called about once
	// a second while connected, with traffic, so the notification can show speed.
	// The native side stops its VPN service on "disconnected" and "error"; on
	// "error" it also tells the user the connection was lost, with error_code and
	// error (scrubbed of addresses) saying why.
	StateChanged(stateJSON string)
	// UtcOffset is how many seconds the device's time zone is ahead of UTC at a moment (seconds since 1970). Go only
	// knows UTC on Android, and a data limit per day starts at the user's midnight.
	UtcOffset(seconds int64) int32
}

// DefaultNetworkListener receives default-network updates from the platform.
// index is -1 when there is no network.
type DefaultNetworkListener interface {
	UpdateDefaultInterface(name string, index int32, expensive bool, constrained bool)
}

var (
	mu   sync.Mutex
	srv  *control.Server
	info string
)

// Start launches the in-process control server (idempotent) and returns
// {"addr":"127.0.0.1:port","token":"..."} for the UI to connect to.
func Start(dataDir string, platform Platform) (string, error) {
	mu.Lock()
	defer mu.Unlock()
	if srv != nil {
		return info, nil
	}
	wrapper := newPlatformWrapper(platform)
	installResolver(wrapper)
	server, err := control.NewServer(control.ServerConfig{
		DataDir: dataDir,
		// Android pauses apps in the background, so a quiet UI connection means
		// nothing; the VPN service stops the tunnel when the task is removed.
		Grace:    -1,
		Platform: wrapper,
		Tun:      tunProvider{platform},
		// Go cannot read the Android system CA store; use the embedded Mozilla bundle.
		CertificateStore: "mozilla",
		Now: func() time.Time {
			now := time.Now()
			return now.In(time.FixedZone("", int(platform.UtcOffset(now.Unix()))))
		},
		OnState: func(st engine.State) {
			b, _ := json.Marshal(newNotifyState(st))
			platform.StateChanged(string(b))
		},
	})
	if err != nil {
		return "", err
	}
	addr, err := server.Listen("127.0.0.1:0")
	if err != nil {
		return "", err
	}
	go func() { _ = server.Serve() }()
	b, _ := json.Marshal(map[string]string{"addr": addr.String(), "token": server.Token()})
	srv, info = server, string(b)
	return info, nil
}

// SetTorBinary tells the core where the Tor client executable is (the app's
// native library directory, where Android allows executing it). Go does not
// see environment variables set natively after startup, hence this call.
func SetTorBinary(path string) { os.Setenv("WARDKEEP_TOR_BIN", path) }

// SetRvpnBinary tells the core where the rVPN helper executable (wardkeep-rvpn) is, like SetTorBinary.
func SetRvpnBinary(path string) { os.Setenv("WARDKEEP_RVPN_BIN", path) }

// StopTunnel stops the running tunnel but keeps the server (e.g. VPN revoked by the OS).
func StopTunnel() {
	mu.Lock()
	s := srv
	mu.Unlock()
	if s != nil {
		_ = s.Engine().Stop()
	}
}

// StartTunnelFromJSON starts the tunnel from a "start" request saved by the UI
// (control.StartParams as JSON). Android's always-on VPN calls it when the
// system starts the VPN service with no UI around. It does nothing when a
// tunnel is already running or starting.
func StartTunnelFromJSON(request string) error {
	mu.Lock()
	server := srv
	mu.Unlock()
	if server == nil {
		return errors.New("the core is not running")
	}
	switch server.Engine().State().Status {
	case engine.StatusRunning, engine.StatusStarting:
		return nil
	}
	_, err := server.Call("start", json.RawMessage(request))
	return err
}

// restarting is set while RestartTunnelFromJSON runs, so a second tap on Reconnect does not start another attempt.
var restarting atomic.Bool

// RestartTunnelFromJSON connects again with a "start" request saved by the UI
// (control.StartParams as JSON), whatever the tunnel is doing: running, still
// connecting, failed or stopped. It is the notification's Reconnect. A running
// tunnel is replaced without a "disconnected" state in between (engine.Start), so
// the VPN interface stays up and no traffic leaks while it reconnects. It returns
// at once, doing nothing, while another restart is in progress. Safe to call from
// any thread; it blocks until the attempt has succeeded or failed.
func RestartTunnelFromJSON(request string) error {
	mu.Lock()
	server := srv
	mu.Unlock()
	if server == nil {
		return errors.New("the core is not running")
	}
	return restartWith(server.Call, request)
}

// restartWith is RestartTunnelFromJSON with the control call to make (a test passes a fake one).
func restartWith(call func(method string, params json.RawMessage) (any, error), request string) error {
	if request == "" {
		return errors.New("no saved connection to reconnect with")
	}
	if !restarting.CompareAndSwap(false, true) {
		return nil
	}
	defer restarting.Store(false)
	_, err := call("start", json.RawMessage(request))
	return err
}

// Stop shuts everything down.
func Stop() {
	mu.Lock()
	defer mu.Unlock()
	if srv != nil {
		srv.Close()
		srv, info = nil, ""
	}
}

// notifyState is the JSON passed to Platform.StateChanged.
type notifyState struct {
	Status  string `json:"status"`
	Profile string `json:"profile,omitempty"`
	UpBps   int64  `json:"up_bps"`
	DownBps int64  `json:"down_bps"`
	// Error says why the connection failed ("error" only), scrubbed of addresses: the
	// system notification shows it, where anyone looking at the phone can read it.
	Error string `json:"error,omitempty"`
	// ErrorCode is the engine's code for that failure (engine.ErrTimeout, ...), or empty.
	ErrorCode string `json:"error_code,omitempty"`
}

func newNotifyState(st engine.State) notifyState {
	n := notifyState{Status: string(st.Status), Profile: st.ProfileName, UpBps: st.UpBps, DownBps: st.DownBps}
	if st.Status == engine.StatusError {
		n.Error, n.ErrorCode = logrec.Scrub(st.Error), st.ErrorCode
	}
	return n
}

// tunProvider opens the VPN interface for engines other than sing-box (AmneziaWG).
type tunProvider struct{ p Platform }

func (t tunProvider) OpenTun(req engine.TunRequest) (int, error) {
	raw, err := json.Marshal(req)
	if err != nil {
		return -1, err
	}
	fd, err := t.p.OpenTun(string(raw))
	return int(fd), err
}

func (t tunProvider) Protect(fd int) error { return t.p.Protect(int32(fd)) } //nolint:gosec // G115: file descriptors fit in int32 (gomobile has no int)
