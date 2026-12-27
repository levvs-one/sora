// Joins mihomo's TUN listener when packaging/android/natives.sh builds it, for
// what sing-box-platform.go does in sing-box: an app left out of the VPN can
// still bind a socket to the adapter, and only the app that owns the VPN can
// tell whose socket a connection is.
package sing_tun

import (
	"encoding/json"
	"errors"
	"net"
	"net/netip"
	"os"
	"sync"
	"syscall"
	"time"

	"github.com/metacubex/mihomo/common/lru"
	M "github.com/metacubex/sing/common/metadata"
)

const (
	hostTimeout = 2 * time.Second
	// A UDP flow asks once, not for every packet.
	packetOwners       = 4096
	packetOwnerSeconds = 60
)

var errOwnerDenied = errors.New("the VPN must not carry this app")

type hostAnswer struct {
	Guarded bool `json:"guarded"`
	Allowed bool `json:"allowed"`
}

type packetFlow struct{ source, destination netip.AddrPort }

var (
	appRules = sync.OnceValue(func() bool {
		if os.Getenv("SORA_VPN_HOST") == "" {
			return false
		}
		answer, err := askHost(map[string]any{"op": "rules"})
		return err != nil || answer.Guarded
	})
	packetAnswers = lru.New[packetFlow, bool](lru.WithSize[packetFlow, bool](packetOwners), lru.WithAge[packetFlow, bool](packetOwnerSeconds))
)

func ownerDenied(protocol int, metadata M.Metadata) bool {
	if !appRules() {
		return false
	}
	source, destination := metadata.Source.AddrPort(), metadata.Destination.AddrPort()
	answer, err := askHost(map[string]any{
		"op": "owner", "protocol": protocol,
		"source": source.Addr().Unmap().String(), "sourcePort": source.Port(),
		"destination": destination.Addr().Unmap().String(), "destinationPort": destination.Port(),
	})
	return err != nil || !answer.Allowed
}

func packetOwnerDenied(metadata M.Metadata) bool {
	if !appRules() {
		return false
	}
	flow := packetFlow{metadata.Source.AddrPort(), metadata.Destination.AddrPort()}
	denied, known := packetAnswers.Get(flow)
	if !known {
		denied = ownerDenied(syscall.IPPROTO_UDP, metadata)
		packetAnswers.Set(flow, denied)
	}
	return denied
}

func askHost(request map[string]any) (hostAnswer, error) {
	var answer hostAnswer
	conn, err := net.DialTimeout("unix", "@"+os.Getenv("SORA_VPN_HOST"), hostTimeout)
	if err != nil {
		return answer, err
	}
	defer conn.Close()
	_ = conn.SetDeadline(time.Now().Add(hostTimeout))
	if err := json.NewEncoder(conn).Encode(request); err != nil {
		return answer, err
	}
	return answer, json.NewDecoder(conn).Decode(&answer)
}
