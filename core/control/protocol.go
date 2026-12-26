// Package control is the UI <-> core protocol: newline-delimited JSON over a
// loopback TCP connection, authenticated with a shared token.
//
// Client -> server:  {"id":1,"method":"start","params":{...}}
// Server -> client:  {"id":1,"result":{...}}  or  {"id":1,"error":{"code":"...","message":"..."}}
// Server push:       {"event":"state","data":{...}}  /  {"event":"log","data":{...}}
//
// The first request on a connection must be "hello" with the token.
//
// A "log" event's data is one record of docs/logging.md (LogEntry):
//
//	{"time":"2026-10-29T01:02:03.456Z","level":"error","source":"tor","msg":"...","op":"connect","conn":"7f3a2c",
//	 "profile":"p_19","code":"TOR_EXITED","err":"...","notify":true,"message":"..."}
//
// "message" repeats "msg" for apps that predate the record (one release). notify:true means nothing handled
// the failure and the user should be told; the same conn and code notify once.
//
// Log level: "logging.get" -> LoggingSettings {"level","default","mode","until"}; "logging.set" with
// LoggingParams {"level","until"} -> LoggingSettings (level "" = the default; until, RFC 3339, returns to the
// default then).
//
// Data limits: "usage.get" -> usage.Report, what each server carried per day; "usage.limits" with
// UsageLimitsParams replaces all limits; "usage.reset" with UsageResetParams starts the count of servers again.
// The core counts and enforces by itself, with no UI connected too (core/usage). A server over its limit is
// passed over, or "start" fails with DATA_LIMIT.
package control

import (
	"encoding/json"

	"github.com/NoobforAl/wardkeep/core/profile"
	"github.com/NoobforAl/wardkeep/core/singbox"
	"github.com/NoobforAl/wardkeep/core/usage"
)

// Version of the control protocol.
const Version = 1

// Request from the UI.
type Request struct {
	ID     int64           `json:"id"`
	Method string          `json:"method"`
	Params json.RawMessage `json:"params,omitempty"`
}

// Response to a request.
type Response struct {
	ID     int64  `json:"id"`
	Result any    `json:"result,omitempty"`
	Error  *Error `json:"error,omitempty"`
}

// Event pushed by the server.
type Event struct {
	Event string `json:"event"`
	Data  any    `json:"data"`
}

// Error codes shown to the user through translated messages.
const (
	CodeUnauthorized       = "UNAUTHORIZED"
	CodeBadRequest         = "BAD_REQUEST"
	CodeScanConnected      = "SCAN_CONNECTED" // a resolver scan needs the network as it is, not through the VPN
	CodeUnknownMethod      = "UNKNOWN_METHOD"
	CodeImportFailed       = "IMPORT_FAILED"
	CodeStartFailed        = "START_FAILED"
	CodeNoNetwork          = "NO_NETWORK"
	CodeNotRunning         = "NOT_RUNNING"
	CodeSubscriptionFailed = "SUBSCRIPTION_FAILED"
	CodeAuthFailed         = "AUTH_FAILED"
	CodeLookupFailed       = "LOOKUP_FAILED"
	CodeMeshFailed         = "MESH_FAILED" // a mesh call failed (the device is offline, does not offer an exit, ...)
	CodeInternal           = "INTERNAL"    // the method panicked (a bug; the log has a fatal record with the stack)

	// Specific failures of import and subscriptions (the Message is English;
	// see Error.Args for the numbers a translation needs).
	CodeImportUnsupported     = "IMPORT_UNSUPPORTED" // args: scheme, when the text was a link
	CodeImportNothing         = "IMPORT_NOTHING"     // no valid server in the text
	CodeImportXrayServer      = "IMPORT_XRAY_SERVER"
	CodeImportRVPNNeedsServer = "IMPORT_RVPN_NEEDS_SERVER" // an rVPN prekey bundle without the server's address
	CodeImportJSONSyntax      = "IMPORT_JSON_SYNTAX"       // not valid JSON; args: line, column, found (the character, quoted)
	CodeImportJSONEnd         = "IMPORT_JSON_END"          // JSON that stops too early; args: line, column
	CodeImportJSONNoServer    = "IMPORT_JSON_NO_SERVER"    // valid JSON without a proxy server; args: found (what it holds), maybe empty
	CodeImportTooLarge        = "IMPORT_TOO_LARGE"         // args: limit (megabytes)
	CodeSubHTTP               = "SUB_HTTP"                 // args: status
	CodeSubTooLarge           = "SUB_TOO_LARGE"
	CodeSubBadURL             = "SUB_BAD_URL"
	CodeSubUnsigned           = "SUB_UNSIGNED"          // a signing key is set and the answer is not signed
	CodeSubBadSignature       = "SUB_BAD_SIGNATURE"     // the signature does not fit the answer and the key
	CodeSubInsecureRedirect   = "SUB_INSECURE_REDIRECT" // an https link that redirects to plain http
	CodeSubStale              = "SUB_STALE"             // a signed answer older than the last one accepted (a replay)
	CodeSubBadKey             = "SUB_BAD_KEY"           // the signing key is not a valid public key
)

// Error is a typed failure.
type Error struct {
	Code    string `json:"code"`
	Message string `json:"message"`
	// Args are the values a translated message needs (a label, a status).
	Args map[string]string `json:"args,omitempty"`
}

func (e *Error) Error() string { return e.Code + ": " + e.Message }

// HelloParams authenticates a connection.
type HelloParams struct {
	Token string `json:"token"`
}

// ImportParams carries text to parse.
type ImportParams struct {
	Text string `json:"text"`
}

// BuildProfileParams creates a profile from an editor's values, or edits
// Profile when it is given (fields the editor does not show are kept).
type BuildProfileParams struct {
	Protocol string            `json:"protocol,omitempty"`
	Values   map[string]string `json:"values"`
	Profile  *profile.Profile  `json:"profile,omitempty"`
}

// DNSTTScanParams asks which resolvers work for a DNS tunnel: the domain and server key say which tunnel, and
// Resolvers are the candidates (none: a list of well-known ones).
type DNSTTScanParams struct {
	Domain    string   `json:"domain"`
	PubKey    string   `json:"pubkey"`
	Resolvers []string `json:"resolvers,omitempty"`
}

// ProfileParams names one profile (for its editor values or share link).
type ProfileParams struct {
	Profile *profile.Profile `json:"profile"`
}

// StartParams starts the tunnel.
type StartParams struct {
	Profiles     []*profile.Profile `json:"profiles"`
	Mode         string             `json:"mode,omitempty"` // "proxy" or "tun"
	ListenPort   int                `json:"listen_port,omitempty"`
	Selected     string             `json:"selected,omitempty"` // profile ID or "auto"
	ProxyPrivate bool               `json:"proxy_private,omitempty"`
	SystemProxy  bool               `json:"system_proxy,omitempty"`
	MTU          int                `json:"mtu,omitempty"`       // TUN packet size; 0 = default, see singbox.CheckMTU
	NoIPv6       bool               `json:"no_ipv6,omitempty"`   // keep IPv6 out of the VPN (refused, not leaked)
	DNS          string             `json:"dns,omitempty"`       // remote resolver URL or DNS stamp, see singbox.Options.DNS
	DNSRelay     string             `json:"dns_relay,omitempty"` // relay of Anonymized DNSCrypt: a relay stamp or ip:port
	// Failover switches to the next working profile (in list order) when the selected one fails.
	Failover bool   `json:"failover,omitempty"`
	TestURL  string `json:"test_url,omitempty"`
	// Android per-app split tunneling (package names); include wins over exclude.
	IncludePackages []string `json:"include_packages,omitempty"`
	ExcludePackages []string `json:"exclude_packages,omitempty"`
	// Bypass is the text of the user's bypass lists (one entry per line, see
	// singbox.BypassList): these destinations go around the VPN, or with
	// BypassOnly they are the only ones that use it.
	Bypass     string `json:"bypass,omitempty"`
	BypassOnly bool   `json:"bypass_only,omitempty"`
	// KillSwitch (Windows service, TUN mode) blocks all traffic outside the
	// tunnel while connected; KillSwitchEarly also while connecting.
	KillSwitch      bool `json:"kill_switch,omitempty"`
	KillSwitchEarly bool `json:"kill_switch_early,omitempty"`
}

// UsageLimitsParams replaces all data limits ("usage.limits"), by profile ID.
type UsageLimitsParams struct {
	Limits map[string]usage.Limit `json:"limits"`
}

// UsageResetParams names the servers whose count starts again ("usage.reset").
type UsageResetParams struct {
	IDs []string `json:"ids"`
}

// BypassParams is a bypass list to check.
type BypassParams struct {
	Text string `json:"text"`
}

// BypassReport says what a bypass list holds and which lines cannot be used.
type BypassReport struct {
	Entries int                   `json:"entries"`
	Domains int                   `json:"domains"`
	Ranges  int                   `json:"ranges"`
	Issues  []singbox.BypassIssue `json:"issues,omitempty"`
}

// SelectParams switches the active profile.
type SelectParams struct {
	ID string `json:"id"`
}

// TestParams measures latency of profiles.
type TestParams struct {
	Profiles []*profile.Profile `json:"profiles"`
	URL      string             `json:"url,omitempty"`
}

// ControlFile is written by the daemon so clients can find and authenticate to it.
type ControlFile struct {
	Addr  string `json:"addr"`
	Token string `json:"token"`
	PID   int    `json:"pid"`
}
