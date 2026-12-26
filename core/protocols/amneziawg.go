package protocols

import (
	"errors"
	"fmt"
	"maps"
	"net/netip"
	"sort"
	"strings"

	"github.com/NoobforAl/wardkeep/core/profile"
)

// AmneziaWG network: the server is .1 and users get their WireGuard address
// moved from 10.30.0.0/16 into it.
const (
	AWGPool          = "10.31.0.0/16"
	awgServerAddress = "10.31.0.1/16"
)

// AmneziaWG is the server's AmneziaWG identity and obfuscation parameters.
type AmneziaWG struct {
	PrivateKey, PublicKey string
	// Params are jc, jmin, jmax, s1, s2, h1-h4 (lower-case keys, decimal values).
	Params map[string]string
}

// AWGServerAddress is the server's address inside the tunnel.
func AWGServerAddress() string { return awgServerAddress }

// AWGAddress maps a user's WireGuard address (10.30.a.b/32) to their
// AmneziaWG address (10.31.a.b/32).
func AWGAddress(wgAddress string) (string, error) {
	prefix, err := netip.ParsePrefix(wgAddress)
	if err != nil || !prefix.Addr().Is4() {
		return "", fmt.Errorf("%q is not an IPv4 tunnel address", wgAddress)
	}
	b := prefix.Addr().As4()
	b[1] = 31
	return netip.PrefixFrom(netip.AddrFrom4(b), 32).String(), nil
}

type amneziawg struct{ hostBase }

func (amneziawg) Spec() Spec {
	return Spec{
		Key: "amneziawg", Name: "AmneziaWG", Label: "AmneziaWG", Profile: profile.AmneziaWG,
		Description: "WireGuard with junk packets and changed headers, to get past DPI that blocks plain WireGuard. Uses each user's WireGuard key. Needs Linux and root/CAP_NET_ADMIN. UDP only.",
		Transport:   "udp", DefaultPort: 51821, ShareLink: true, FileExt: ".conf",
		Host: true, DefaultOff: true,
	}
}

func (a amneziawg) Profile(env Env, port int, acct Account) (*profile.Profile, error) {
	if acct.WGPrivateKey == "" || acct.WGAddress == "" {
		return nil, fmt.Errorf("user %s has no WireGuard key or address", acct.Name)
	}
	if env.AWG.PublicKey == "" || len(env.AWG.Params) == 0 {
		return nil, errors.New("the server has no AmneziaWG identity")
	}
	addr, err := AWGAddress(acct.WGAddress)
	if err != nil {
		return nil, err
	}
	address := []string{addr}
	if env.IPv6 {
		a6, err := AWGAddress6(acct.WGAddress)
		if err != nil {
			return nil, err
		}
		address = append(address, a6)
	}
	params := make(map[string]string, len(env.AWG.Params))
	maps.Copy(params, env.AWG.Params)
	return &profile.Profile{
		Name: profileName(env, a.Spec()), Protocol: profile.AmneziaWG, Server: env.Host, Port: port,
		WireGuard: &profile.WG{
			PrivateKey: acct.WGPrivateKey, PeerPublicKey: env.AWG.PublicKey,
			Address: address, AllowedIPs: []string{"0.0.0.0/0", "::/0"},
			DNS: []string{"1.1.1.1", "8.8.8.8"}, MTU: wireguardMTU, Keepalive: 25, Amnezia: params,
		},
	}, nil
}

// File is the user's AmneziaWG .conf (WireGuard's format plus the obfuscation
// parameters), importable by the AmneziaWG and Amnezia VPN apps.
func (a amneziawg) File(env Env, port int, acct Account) (string, string, error) {
	prof, err := a.Profile(env, port, acct)
	if err != nil {
		return "", "", err
	}
	wgOpts := prof.WireGuard
	var sb strings.Builder
	fmt.Fprintf(&sb, "# %s (AmneziaWG) for %s\n[Interface]\nPrivateKey = %s\nAddress = %s\nDNS = %s\nMTU = %d\n",
		env.Name, acct.Name, wgOpts.PrivateKey, strings.Join(wgOpts.Address, ", "), strings.Join(wgOpts.DNS, ", "), wgOpts.MTU)
	keys := make([]string, 0, len(wgOpts.Amnezia))
	for k := range wgOpts.Amnezia {
		keys = append(keys, k)
	}
	sort.Strings(keys)
	for _, k := range keys {
		// Config files spell them Jc, Jmin, ... S1, H1.
		fmt.Fprintf(&sb, "%s = %s\n", strings.ToUpper(k[:1])+k[1:], wgOpts.Amnezia[k])
	}
	fmt.Fprintf(&sb, "\n[Peer]\nPublicKey = %s\nAllowedIPs = %s\nEndpoint = %s:%d\nPersistentKeepalive = %d\n",
		wgOpts.PeerPublicKey, strings.Join(wgOpts.AllowedIPs, ", "), endpointHost(env.Host), port, wgOpts.Keepalive)
	return env.Name + "-amneziawg.conf", sb.String(), nil
}
