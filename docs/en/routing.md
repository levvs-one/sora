# Routes, rules and DNS

Routes decide what goes through the VPN and what goes directly. They are a list of rules: Sora checks them from top to bottom and the first match decides. Anything that matches none of them goes where the “Other traffic” row sends it.

Settings, “Routes”.

## Ready routes

Rules live in profiles. Change the profile in the “Profile” row; the default is “Everything through VPN”. In any profile the local network goes directly unless your own rule sends it elsewhere.

| Profile | What is in it |
| --- | --- |
| Everything through VPN | only the local network goes directly |
| Only the chosen through VPN | everything else goes directly, and what you add goes through the VPN |
| Russia direct | Russian domains, government services, banks, Yandex, VK, Mail.ru and Russian IP addresses |
| Iran, China, Turkmenistan direct | sites from the country's list and its IP addresses |
| Belarus, Kazakhstan, Ukraine, Uzbekistan, Turkey direct | the country's domains, such as `.by` or `.kz`, and its IP addresses |

You can change a ready profile in place. “Reset” in the menu next to it brings it back to its original state. The same menu has a duplicate and “Copy link”. The plus at the top makes a new profile or takes one from the clipboard.

Directly means that the site sees your real address and your internet provider sees where you go. Many Russian services let you in only this way.

## Custom rules

The plus on the “Routes” screen makes a rule. It says where to send the traffic: through the VPN, directly, block it or, where Zapret is available, through Zapret. A rule through the VPN can have a server of its own.

Then come the conditions. If there are several, all of them must match.

- “Sites and addresses”: services such as YouTube and Telegram, countries, torrents, ready categories, a list by link or whatever you type. You can paste many lines at once.
- “Programs”: running and installed ones, on a computer only.
- “Ports”: `443`, `8000-9000` or several separated by commas.
- “Protocol”: TCP or UDP.

| What to enter | Example | What matches |
| --- | --- | --- |
| Site | `example.com` | the site and all its subdomains |
| This address only | `full:example.com` | the site without subdomains |
| A word in the address | `keyword:track` | every site with this word |
| Regular expression | `regexp:^img[0-9]+\.` | the sites it matches |
| IP or network | `203.0.113.5`, `10.0.0.0/8` | the address or the whole network |
| Ready category | `geosite:category-games`, `geoip:de` | the sites of a category or the addresses of a country |

A new rule takes its place by itself: the narrower it is, the higher it stands. Drag the dots at the end of a row to change the order. A rule that is off stays in the list and does nothing.

You can also create a rule from a connection in the “Connections” section. Rules apply after a short pause, and the VPN reconnects by itself.

On Android apps are chosen not by rules but in a [separate list](android.md#which-apps-use-the-vpn). With Xray in VPN mode, program rules can only use “Direct” and “Block”. sing-box and Xray recognise torrents; mihomo does not tell them apart.

### List by link

Any plain text behind an `https://` link will do, with one site or address on a line. Sora understands lists of domains and networks, hosts files, filters such as `||example.com^`, Clash rules and the v2fly domain list. It refreshes the list when you connect, at most once a day, and the fresh one takes effect from the next connection. If the link does not open, the previous copy keeps working.

### Rules from other programs

Copy the routes from Happ, v2rayN, Xray, sing-box, Clash, Surge or Shadowrocket, open “Profile”, the plus, “Paste from clipboard”. Sora shows the rules before adding them and says how many did not fit. The routes of your provider are in the same place and never turn on by themselves.

“Copy link” gives a `sora://routes/` link with all the rules of the profile. It holds no servers.

## Check an address

“Routes”, “Check an address”. Type a site or an IP, or paste a link. Sora shows where such a connection would go and which rule sends it there. Press the rule to open it. On a computer you can name a program. The check does not connect to the site; Sora only looks up its address when a rule asks for it.

## Ad blocking

“Block ads” closes known advertising and tracking domains. It is on by default and stands in the list like any other rule, so you can move it too. Ads that come from the same address as the content itself, as in YouTube videos, cannot be removed this way. If blocking broke a site, add your own rule for it: it will stand higher.

## DNS

DNS turns a site name into an address. Settings, “DNS”.

| Preset | Servers |
| --- | --- |
| Auto | Cloudflare `1.1.1.1` and Google `8.8.8.8` over HTTPS |
| Cloudflare | `1.1.1.1`, `1.0.0.1` over HTTPS |
| Google | `8.8.8.8`, `8.8.4.4` over HTTPS |
| Quad9 | `dns.quad9.net` over HTTPS |
| AdGuard | `dns.adguard-dns.com` over HTTPS |
| Custom | your addresses, separated by commas |

Your own list can contain a plain IP or an address with a scheme: `https://` (DoH), `h3://` (DoH over HTTP/3), `tls://` (DoT), `quic://` (DoQ), `tcp://`.

The service you choose sees which names you look up. If it is unavailable, sites do not open: choose another.

## IPv6

Off by default, and Sora works over IPv4. Turn it on if you are sure that your VPN server supports IPv6, otherwise sites may open with a delay.

## Network profiles

A profile remembers the settings for a particular network: one server at home, another at work.

1. Open Settings, “Network profiles”, and turn on “Use profiles”.
2. Press “Add profile”, give it a name and at least one sign of the network: the Wi-Fi name, the router address or the provider's AS number.
3. “Remember current settings” saves the mode, engine, route, DNS and server in the profile.
4. With “Apply automatically” the profile turns on by itself, otherwise Sora asks first.

While “Use profiles” is off, profiles change nothing. On Android the Wi-Fi name needs the location permission; without it the network is recognised by its router.
