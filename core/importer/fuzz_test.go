package importer_test

import (
	"testing"

	"github.com/NoobforAl/wardkeep/core/importer"
	"github.com/NoobforAl/wardkeep/core/links"
	"github.com/NoobforAl/wardkeep/core/profile"
	"github.com/NoobforAl/wardkeep/core/singbox"
)

// Links, subscriptions and config files come from strangers: whatever the text is, importing it, warning about it,
// exporting it and building a config from it must not panic. Run it for longer with
// `go test ./core/importer -fuzz FuzzImport` (and the Makefile's tags).
func FuzzImport(f *testing.F) {
	for _, seed := range []string{
		"vless://b831381d-6324-4d53-ad4f-8cda48b30811@example.com:443?security=reality&pbk=x&sid=ab&type=grpc&serviceName=s#n",
		"vmess://eyJhZGQiOiJleGFtcGxlLmNvbSIsInBvcnQiOiI0NDMiLCJpZCI6ImI4MzEzODFkLTYzMjQtNGQ1My1hZDRmLThjZGE0OGIzMDgxMSIsIm5ldCI6IndzIn0=",
		"ss://YWVzLTEyOC1nY206cHc=@192.0.2.1:8388/?plugin=shadow-tls%3Bhost%3Da%3Bpassword%3Db%3Bversion%3D3#n",
		"trojan://pw@[2001:db8::1]:443?sni=a&allowInsecure=1", "hysteria2://pw@example.com:443,5000-6000?obfs=salamander&obfs-password=x",
		"tuic://b831381d-6324-4d53-ad4f-8cda48b30811:pw@example.com:443", "anytls://pw@example.com:443", "tor://?bridge=obfs4",
		"wireguard://key@192.0.2.1:51820?publickey=x&address=10.0.0.2/32", "ssh://u:p@example.com:22", "rvpn://x", "dnstt://t.example.com?pubkey=ab",
		"[Interface]\nPrivateKey = a\nAddress = 10.0.0.2/32\nJc = 5\n[Peer]\nPublicKey = b\nEndpoint = [::1]:1\nAllowedIPs = 0.0.0.0/0\n",
		"client\ndev tun\nremote example.com 1194 udp\n<ca>\nx\n</ca>\n<tls-crypt>\n</tls-crypt>\nauth-user-pass\n",
		`{"outbounds":[{"type":"trojan","server":"a","server_port":1,"password":"p","tls":{"enabled":true}}],"endpoints":[{"type":"wireguard"}]}`,
		`{"outbounds":[{"protocol":"vless","settings":{"vnext":[{"address":"a","port":1,"users":[{"id":"x"}]}]},"streamSettings":{"network":"xhttp"}}]}`,
		`{"version":1,"servers":[{"server":"a","server_port":1,"method":"none","password":""}]}`,
		"proxies:\n  - {name: a, type: ss, server: b, port: 1, cipher: none, password: c, plugin: obfs, plugin-opts: {mode: tls}}\n",
	} {
		f.Add(seed)
	}
	f.Fuzz(func(t *testing.T, text string) {
		res, err := importer.Import(text)
		if err != nil {
			return
		}
		for _, p := range res.Profiles {
			_ = profile.WarningsFor(p)
			_ = p.Validate()
			_, _ = links.Export(p)
			_, _, _, _ = singbox.Outbound(p, "tag")
		}
	})
}
