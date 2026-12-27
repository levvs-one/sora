// Joins sing-box's router when packaging/android/natives.sh builds it. Lookups
// to the adapter's own resolver are answered before any rule is read, so an app
// the VPN must not carry is sent on to the rules, where the first one refuses it.
package route

import (
	"context"

	"github.com/sagernet/sing-box/adapter"
)

// deniedOwner is what the platform file answers for such an app.
const deniedOwner = 2147483647

func (r *Router) ownerDenied(ctx context.Context, metadata *adapter.InboundContext) bool {
	r.searchProcessInfo(ctx, metadata)
	return metadata.ProcessInfo != nil && metadata.ProcessInfo.UserId == deniedOwner
}
