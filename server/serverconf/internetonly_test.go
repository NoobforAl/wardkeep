package serverconf

import (
	"context"
	"encoding/json"
	"net/netip"
	"testing"

	"github.com/sagernet/sing-box/adapter"
	"github.com/sagernet/sing-box/log"
	"github.com/sagernet/sing-box/option"
	"github.com/sagernet/sing-box/route/rule"
	sjson "github.com/sagernet/sing/common/json"
	M "github.com/sagernet/sing/common/metadata"
)

// The last rule of internetOnly refuses this host and its networks, and nothing on the internet.
func TestInternetOnlyRefusesPrivateAddressesOnly(t *testing.T) {
	st, _ := goldenState(t)
	rules := internetOnly(st)
	raw, err := json.Marshal(rules[len(rules)-1])
	if err != nil {
		t.Fatal(err)
	}
	ctx := context.Background()
	opts, err := sjson.UnmarshalExtendedContext[option.Rule](ctx, raw)
	if err != nil {
		t.Fatal(err)
	}
	reject, err := rule.NewRule(ctx, log.NewNOPFactory().Logger(), opts, false)
	if err != nil {
		t.Fatal(err)
	}
	for addr, refused := range map[string]bool{
		"127.0.0.1": true, "10.1.2.3": true, "172.16.0.1": true, "192.168.1.1": true, "169.254.169.254": true,
		"100.100.100.100": true, "0.0.0.0": true, "0.1.2.3": true, "::": true, "::1": true, "fd00::1": true, "fe80::1": true,
		"::ffff:127.0.0.1": true, "::ffff:10.0.0.1": true,
		"1.1.1.1": false, "198.18.0.10": false, "203.0.113.9": false, "2606:4700:4700::1111": false,
	} {
		ip := netip.MustParseAddr(addr)
		// By address, and as what a name resolved to.
		direct := &adapter.InboundContext{Destination: M.Socksaddr{Addr: ip, Port: 80}}
		named := &adapter.InboundContext{Destination: M.Socksaddr{Fqdn: "example.com", Port: 80}, DestinationAddresses: []netip.Addr{ip}}
		if got := reject.Match(direct); got != refused {
			t.Errorf("%s: refused = %v, want %v", addr, got, refused)
		}
		if got := reject.Match(named); got != refused {
			t.Errorf("a name for %s: refused = %v, want %v", addr, got, refused)
		}
	}
}
