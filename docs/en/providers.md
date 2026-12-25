# For providers

Sora opens the same subscriptions as Happ, v2rayN, Hiddify and other clients. You do not need a separate format.

## What Sora understands in a subscription

- a list of links, one per line, or the same list in base64;
- `vless://`, `vmess://`, `trojan://`, `ss://`, `hysteria2://` (`hy2://`), `tuic://`, `wireguard://` (`wg://`), `socks://`, `http://` and `https://` links;
- WireGuard and AmneziaWG configurations in `.conf` format (with the `[Interface]` and `[Peer]` sections);
- SIP008 (Shadowsocks JSON);
- Xray JSON subscriptions, including those from Remnawave. Every configuration object becomes a separate server and works as a whole: with the provider's balancers, observatory and routes. Sora adds its own inbound, DNS, ad blocking and the routes the user chose.

From an Xray JSON configuration Sora removes what gives the provider access to the user's machine or files: the `reverse` block, all `inbounds` and keys with file paths (`masterKeyLog`, `certificateFile`, `keyFile`). Certificates passed inside the config work.

## Response headers

Sora reads the same headers as other clients. If you cannot send headers, put the same lines at the start of the subscription body, one per line, within the first ten lines.

| Header | What Sora shows |
| --- | --- |
| `profile-title` | the subscription name, up to 128 characters. Can be base64 with the `base64:` prefix |
| `subscription-userinfo` | `upload=...; download=...; total=...; expire=...`: traffic used and the expiry date |
| `profile-update-interval` | how often to update, in hours |
| `profile-web-page-url` | the “Provider website” link |
| `support-url` | the “Support” link, can be `https://` or `tg://` |
| `announce` | an announcement, up to 2048 characters, can be `base64:`. Links and `@names` in it are clickable |
| `routing` | the provider's routes, see below |
| `fallback-url` | a backup address of the subscription. Sora uses it when the main address does not answer or returns something that is not a subscription |
| `new-url` | the new address of the subscription. Sora replaces the old one, which stays as the backup until the new one answers |
| `new-domain` | the same, but only the domain changes |
| `Content-Disposition` | the name, if there is no `profile-title` |

Sora requests a subscription with the header `User-Agent: sora-core/1 (+https://github.com/levvs-one/sora)`. If your panel chooses the format by User-Agent, give Sora the same answer as Happ or v2rayN. The user can set their own User-Agent in the subscription settings.

Limits: only `https://`, at most five redirects, a body of up to 16 MB, a download of up to 30 seconds. A redirect from an internet address to one on the local network is not followed.

The addresses in `fallback-url` and `new-url` must start with `https://` and lead to the internet, not to a local network. Send `fallback-url` in advance: Sora remembers it while the main address works. A backup address does not get around a device limit.

Three days before `expire`, and when less than 10% of the traffic in `total` is left, Sora warns the user by itself.

## Routes

Sora reads a Happ routing profile: a `happ://routing/add/{base64}` or `happ://routing/onadd/{base64}` link in the `routing` header or on its own line in the subscription body. The profile appears in “Routes” next to the built-in ones. The user turns it on; it never turns on by itself, not even with `onadd`. A profile in use updates with the subscription, and new rules apply from the next connection.

| Field | How it works |
| --- | --- |
| `Name` | the profile name |
| `BlockSites`, `BlockIp` | block |
| `ProxySites`, `ProxyIp` | through the VPN |
| `DirectSites`, `DirectIp` | direct |
| `RouteOrder` | the order of the lists, `block-proxy-direct` by default |

Site lists accept `domain:`, `full:`, a domain without a prefix and `geosite:`. Address lists accept IP addresses, subnets and `geoip:`. The `geosite:` and `geoip:` lists that work are the ones Sora ships:

- `geosite:`: `category-ads-all`, `category-gov-ru`, `category-bank-ru`, `category-ru`, `tld-ru`, `yandex`, `vk`, `mailru`, `category-ir`, `category-tm`, `cn`;
- `geoip:`: `private`, `ru`, `by`, `kz`, `ua`, `uz`, `tm`, `tr`, `ir`, `cn`.

Other entries, including `regexp:` and `keyword:`, are skipped. The DNS fields, `Geoipurl`, `Geositeurl` and `DomainStrategy` are not applied: the user chooses the DNS. Sora does not show a profile with `GlobalProxy: false`. At most 2000 rules are read.

## Device identifier (HWID)

Sora requests saved subscriptions with the headers `x-hwid`, `x-device-os` (`Windows`, `Linux` or `Android`), `x-ver-os` (the system version) and `x-device-model` (the computer or phone model, or `PC` or `Android phone` if it is unknown), like Happ and v2RayTun, so the Remnawave device limit works with Sora. `x-hwid` is 32 hexadecimal characters: a hash of the system's identifier with Sora's key. The provider gets neither the identifier itself nor the computer name. Every provider gets its own value, so it cannot link one person across services. Subscriptions added before 1.7.1 keep the old one, so they do not take another place in the device limit. The value does not change when Sora is reinstalled; “Reset identifier” replaces it with a random one. The headers are sent on every redirect of the subscription, but not in device sync, update checks, speed tests or extension requests. The user can turn them off for one subscription or for all with the “Device identifier” switch in the subscriptions section. Sora shows a Remnawave answer with `x-hwid-max-devices-reached` or `x-hwid-not-supported` as the reason the update failed and keeps the previous list of servers.

## Groups through server names

Sora shows servers of one subscription with the same name as one row. Traffic goes through the fastest of them, and a server that did not answer the test is not chosen.

If the name ends with a role, the main server is used first and the backup turns on when the main one does not answer.

| Name in the subscription | How it works |
| --- | --- |
| `Netherlands (main)` | the “Netherlands” row, traffic goes here |
| `Netherlands (backup)` | turns on when the main one does not answer |
| `Germany`, `Germany` | the “Germany” row, the faster of the two |
| `Whitelists main`, `Whitelists backup` | the “Whitelists” row, ordered by role |

Words for the main server: `основной`, `главный`, `main`, `primary`. For the backup: `запасной`, `резерв`, `резервный`, `backup`, `reserve`, `fallback`. Case does not matter. The role can be in brackets or separated by a space, hyphen, colon or comma. In a group with roles, a server without one counts as a backup.

The mihomo engine does the ordering by role, and Sora chooses it for such groups by itself. If the user pinned sing-box or Xray by hand, only the main servers are used, the fastest of them. For Xray JSON subscriptions the app switches by itself: if the current profile did not start, the next one is started.

Other clients show these servers separately under the same names, so one link suits everyone.

## “Add to Sora” button

Links that open adding a subscription to Sora:

```
sora://add/https://panel.example.com/sub/TOKEN
sora://add?url=https%3A%2F%2Fpanel.example.com%2Fsub%2FTOKEN&name=Example
```

Sora also understands the links of other clients: `happ://add/...`, `v2rayn://install-config?url=...`, `clash://install-config?url=...&name=...`, `hiddify://import/...#name`, `sing-box://import-remote-profile?url=...#name`. So an “Add to Happ” button on a provider's site opens Sora too, if Happ is not installed on the computer.

Sora does not read encrypted `happ://crypt...` links. If they are all your site has, put an ordinary subscription link next to them.

A subscription is added only after the user presses “Add” in the Sora window.
