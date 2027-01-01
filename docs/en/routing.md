# Routes, rules and DNS

Routes decide what goes through the VPN and what goes directly. Sora checks them in order: [custom rules](#custom-rules), ad blocking, the chosen route. Everything else goes through the VPN.

## Ready routes

Settings, “Routes”. Choose the main thing at the top: “Everything through VPN”, “A country direct” or “Only the chosen through VPN”. The default is “Everything through VPN”. With any route the local network goes directly.

“Only the chosen through VPN” sends what you marked through the VPN and the rest directly. The country lists are behind the “A country direct” row:

| Route | What goes directly |
| --- | --- |
| Everything through VPN | only the local network |
| Russia direct | Russian domains, government services, banks, Yandex, VK, Mail.ru and Russian IP addresses |
| Iran, China, Turkmenistan direct | sites from the country's list and its IP addresses |
| Belarus, Kazakhstan, Ukraine, Uzbekistan, Turkey direct | the country's domains, such as `.by` or `.kz`, and its IP addresses |

The button at the end of the row shows what is inside. When you change a ready route, Sora makes your own copy and leaves the ready one as it was. “Restore official list” returns the copy to its original state.

Directly means that the site sees your real address and your internet provider sees where you go. Many Russian services let you in only this way.

## Custom rules

The same screen has three lists: “Through VPN”, “Direct” and “Blocked”. Press the plus of the one you need and mark services such as Telegram, YouTube or Steam, installed programs, or enter your own:

| What to enter | Example | What matches |
| --- | --- | --- |
| Site | `example.com` | the site and all its subdomains |
| This address only | `full:example.com` | the site without subdomains |
| IP or network | `203.0.113.5`, `10.0.0.0/8` | the address or the whole network |
| Program | `Telegram.exe`, `telegram-desktop` | all traffic of the program |

Press a row to move it to another list, delete it or send it through another server. You can also create a rule from a connection in the “Connections” section.

Rules apply after a short pause, and the VPN reconnects by itself.

On Android apps are chosen not by rules but in a [separate list](android.md#which-apps-use-the-vpn). With Xray in VPN mode, program rules can only use “Direct” and “Block”.

## Ad blocking

“Block ads” closes known advertising and tracking domains. It is on by default. Ads that come from the same address as the content itself, as in YouTube videos, cannot be removed this way. If blocking broke a site, add your own rule for it: your rule wins.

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
