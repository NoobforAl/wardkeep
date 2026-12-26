package profile

import (
	"slices"
	"strings"
)

// Warning levels. A "risk" warning means the choice weakens privacy or is easy
// for a network to recognise; an "info" warning is a side effect worth knowing.
const (
	WarnRisk = "risk"
	WarnInfo = "info"
)

// Warning tells the user about a weakness of a protocol or an option. Code is
// stable (apps translate by it); Text is the English fallback.
type Warning struct {
	Code  string `json:"code"`
	Level string `json:"level" enum:"risk,info"`
	Text  string `json:"text"`
}

// Warning codes.
const (
	WarnTLSInsecure   = "TLS_INSECURE"
	WarnNoTLS         = "NO_TLS"
	WarnVMessLegacy   = "VMESS_LEGACY"
	WarnSSPlain       = "SS_PLAIN"
	WarnHysteria1     = "HYSTERIA1"
	WarnDPIVisible    = "DPI_VISIBLE"
	WarnSSHVisible    = "SSH_VISIBLE"
	WarnSSHNoHostKey  = "SSH_NO_HOST_KEY"
	WarnOVPNNoCheck   = "OVPN_NO_SERVER_CHECK"
	WarnNoEncryption  = "NO_ENCRYPTION"
	WarnDNSTTSlow     = "DNSTT_SLOW"
	WarnDNSTTOpen     = "DNSTT_OPEN"
	WarnRVPNTCPOnly   = "RVPN_TCP_ONLY"
	WarnMuxLossy      = "MUX_LOSSY"
	WarnFragmentSide  = "FRAGMENT_SIDE"
	WarnECHServer     = "ECH_SERVER"
	WarnWGChain       = "WG_CHAIN"
	WarnSubUnsigned   = "SUB_UNSIGNED"
	warnTextInsecure  = "The server's certificate is not checked. Anyone on the path can read or change your traffic."
	warnTextNoTLS     = "Traffic is not wrapped in TLS. It is easy to recognise and may be read on the way."
	warnTextVMess     = "VMess is an older protocol and is easy to recognise. VLESS with Reality is a better choice."
	warnTextSSPlain   = "Without a plugin such as shadow-tls the traffic looks like random bytes, and some networks block that pattern."
	warnTextHysteria1 = "Hysteria 1 is deprecated. Use Hysteria 2 when the server supports it."
	warnTextDPI       = "This protocol is easy to identify and is often blocked on strict networks."
	warnTextSSH       = "SSH tunnels are easy to identify."
	warnTextSSHKey    = "No host key is set, so any server is accepted. Someone on the path can pose as yours and get your password and traffic."
	warnTextOVPNCheck = "The config does not check that the certificate belongs to a server. Another user of the same VPN could pose as the server."
	warnTextNoCrypt   = "This profile does not encrypt. Anyone on the path can read and change your traffic."
	warnTextDNSTTSlow = "Slow (usually well under 1 Mbit/s) and TCP only. It sends many DNS queries that the network can see. Use it when nothing else works."
	warnTextDNSTTOpen = "No username or password: anyone with this link can use the server."
	warnTextRVPNTCP   = "TCP only: apps that need UDP (calls, some games) do not work through it. Anyone with this link can use the server."
	warnTextMux       = "Multiplexing puts many connections on one. A bad link can slow all of them."
	warnTextFragment  = "Fragmenting the handshake helps against some filters, may break on others, and adds delay."
	warnTextECH       = "Needs a server that supports ECH. Otherwise the connection fails."
	warnTextWGChain   = "WireGuard inside a proxy: if the proxy is slow, the tunnel can stall. The proxy must carry UDP."
	warnTextUnsigned  = "This list is not signed, so a changed list cannot be detected."
)

var (
	wInsecure    = Warning{WarnTLSInsecure, WarnRisk, warnTextInsecure}
	wNoTLS       = Warning{WarnNoTLS, WarnRisk, warnTextNoTLS}
	wVMess       = Warning{WarnVMessLegacy, WarnRisk, warnTextVMess}
	wSSPlain     = Warning{WarnSSPlain, WarnRisk, warnTextSSPlain}
	wHysteria1   = Warning{WarnHysteria1, WarnRisk, warnTextHysteria1}
	wDPI         = Warning{WarnDPIVisible, WarnRisk, warnTextDPI}
	wSSH         = Warning{WarnSSHVisible, WarnRisk, warnTextSSH}
	wSSHKey      = Warning{WarnSSHNoHostKey, WarnRisk, warnTextSSHKey}
	wOVPNCheck   = Warning{WarnOVPNNoCheck, WarnRisk, warnTextOVPNCheck}
	wNoCrypt     = Warning{WarnNoEncryption, WarnRisk, warnTextNoCrypt}
	wDNSTTSlow   = Warning{WarnDNSTTSlow, WarnRisk, warnTextDNSTTSlow}
	wDNSTTOpen   = Warning{WarnDNSTTOpen, WarnRisk, warnTextDNSTTOpen}
	wRVPNTCP     = Warning{WarnRVPNTCPOnly, WarnInfo, warnTextRVPNTCP}
	wMux         = Warning{WarnMuxLossy, WarnInfo, warnTextMux}
	wFragment    = Warning{WarnFragmentSide, WarnInfo, warnTextFragment}
	wECH         = Warning{WarnECHServer, WarnRisk, warnTextECH}
	wWGChain     = Warning{WarnWGChain, WarnInfo, warnTextWGChain}
	wUnsignedSub = Warning{WarnSubUnsigned, WarnInfo, warnTextUnsigned}
)

// SubscriptionUnsigned is the note shown for a subscription with no signing key.
func SubscriptionUnsigned() Warning { return wUnsignedSub }

// WarningsForProtocol lists what is true of a protocol whatever its settings
// are. The editor shows these above the fields.
func WarningsForProtocol(protocol string) []Warning {
	switch protocol {
	case VMess:
		return []Warning{wVMess}
	case Shadowsocks:
		return []Warning{wSSPlain}
	case Hysteria:
		return []Warning{wHysteria1}
	case WireGuard, OpenVPN:
		return []Warning{wDPI}
	case SSH:
		return []Warning{wSSH}
	case DNSTT:
		return []Warning{wDNSTTSlow}
	case RVPN:
		return []Warning{wRVPNTCP}
	}
	return nil
}

// WarningsFor lists the warnings of a saved profile: the protocol's own plus
// the ones its settings cause. Later settings (multiplexing, fragmenting, ECH,
// a proxy under WireGuard, a DNS tunnel) add theirs in warningsFromOptions.
func WarningsFor(profile *Profile) []Warning {
	if profile == nil {
		return nil
	}
	out := slices.Clone(WarningsForProtocol(profile.Protocol))
	if profile.Protocol == Shadowsocks && profile.Plugin != "" {
		out = slices.DeleteFunc(out, func(w Warning) bool { return w.Code == WarnSSPlain })
	}
	add := func(w Warning) {
		if !slices.ContainsFunc(out, func(o Warning) bool { return o.Code == w.Code }) {
			out = append(out, w)
		}
	}
	switch profile.Protocol {
	case VLESS, VMess, Trojan:
		if profile.TLS == nil || !profile.TLS.Enabled {
			add(wNoTLS)
		}
	}
	if profile.TLS != nil && profile.TLS.Insecure {
		add(wInsecure)
	}
	if profile.Protocol == Shadowsocks && strings.EqualFold(profile.Method, "none") {
		// "Looks like random bytes" would be wrong here: it is plain text.
		out = slices.DeleteFunc(out, func(w Warning) bool { return w.Code == WarnSSPlain })
		add(wNoCrypt)
	}
	if profile.Protocol == SSH && (profile.SSH == nil || len(profile.SSH.HostKey) == 0) {
		add(wSSHKey)
	}
	if o := profile.OpenVPN; o != nil && o.RemoteCertTLS != "server" && o.VerifyX509Name == "" {
		add(wOVPNCheck)
	}
	warningsFromOptions(profile, add)
	return out
}

// warningsFromOptions is where the optional settings report themselves.
func warningsFromOptions(profile *Profile, add func(Warning)) {
	if profile.Multiplex.Enabled() {
		add(wMux)
	}
	if profile.Protocol == DNSTT && profile.Username == "" && profile.Password == "" {
		add(wDNSTTOpen)
	}
	if w := profile.WireGuard; w != nil && w.Via != "" {
		add(wWGChain)
	}
	if tlsOpts := profile.TLS; tlsOpts != nil {
		if tlsOpts.Fragment || tlsOpts.RecordFragment {
			add(wFragment)
		}
		if tlsOpts.ECH.On() {
			add(wECH)
		}
	}
}
