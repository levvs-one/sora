# Servers and subscriptions

## What you can add

| What | How |
| --- | --- |
| Subscription | an `https://` link from your provider. Sora updates it by itself |
| One server | a `vless://`, `vmess://`, `trojan://`, `ss://`, `hysteria2://`, `tuic://`, `wireguard://` or other link, [full list](providers.md#what-sora-understands-in-a-subscription) |
| Your own server | a form with the address, port, protocol and keys |
| Config | JSON or YAML text from Xray, sing-box or Clash, or a WireGuard or AmneziaWG configuration |
| QR code | a picture with the code, and on Android the camera too |

The buttons for Happ, v2rayN, Clash, Hiddify and sing-box on provider sites open Sora as well, if the system assigns such links to it. Only Happ can read encrypted `happ://crypt...` links: ask your provider for a plain one.

A subscription link works like a password. Whoever has it uses your plan. The QR code contains the same thing.

## Choosing a server

Press the server row. If the VPN is on, Sora reconnects by itself. Until you choose one, Sora takes the server with the lowest delay.

Servers of one subscription with the same name are shown as one row, and Sora chooses among them. How a provider sets this up is described [separately](providers.md#groups-through-server-names).

## Ping

The number to the right of a server is its response time. If the test failed, you see “n/a” or “no answer” instead, and the reason is in the server menu. Sora does not ping servers by itself: the “Ping” button tests all of them, and an item in a subscription's menu tests that one.

Change the method in Settings, “Advanced”, “Ping”:

| Method | What it tests |
| --- | --- |
| Auto | through the engine, or a plain connection where that is impossible |
| Through the engine | a real request through the server. Shows that the VPN actually works |
| Connection only | whether the server port is reachable |
| TLS handshake | the connection and the start of encryption |
| ICMP (ping) | an ordinary ping. Some working servers do not answer it |

A low delay with “Connection only” does not yet mean that the server passes traffic.

## If a server stops working

There are two settings, and they do different things:

- **Switch on failure.** For server groups: when the current server does not answer, the connection moves to the next one in the same group. On by default.
- **Auto-switch on degradation.** Once a minute checks the server that carries your traffic and leaves a server that does not answer for the best one, at most once every 10 minutes. This also applies to a server you chose by hand. Off by default.

## Server menu

Hold the server row, or right-click it on a computer.

| Item | What it does |
| --- | --- |
| Error reason | why the test failed. Visible only after an error |
| Server details | the protocol, address and latency |
| Server config | the settings Sora connects with. You can edit and save them right there |
| Edit | a form with fields or the config text |
| Copy link | a link to this server |
| Share via QR | the same link as a picture |
| Duplicate | a copy in “My servers” |
| Restore from subscription | undoes your changes |
| Delete | your own server is deleted, a subscription server is hidden |

An edited subscription server goes to “My servers” and the original is hidden, so a subscription update does not erase your change. Bring a hidden server back in the subscription settings.

A full config from a subscription opens for editing too, it works as a whole, with the provider's servers and routes. Xray profiles, mieru, NaiveProxy and HTTP proxies have no link, because their settings do not fit into one.

## Subscription settings

Open Settings, “Subscriptions”, or the menu next to the subscription name.

- **Name.**
- **Update automatically** and **How often.** You can leave the interval your provider asks for. Subscriptions update with the window closed too.
- **Full provider config.** Appears if the provider offers both plain links and ready configs with its own routes. Sora takes the configs by itself, even if the link was made for another client. Turn it off to keep plain servers and your own routes.
- **User-Agent.** Some panels give different formats to different clients. If there are no servers, try `Happ/2.0` or `v2rayN/7.0`.
- **Device identifier.** Sora sends the provider a HWID so that the device limit works. What exactly is sent is described [for providers](providers.md#device-identifier-hwid).
- **My edits.** Renamed and hidden servers. They are stored on your device and survive a subscription update.

Traffic used, the expiry date and the announcement are shown if the provider sends them. Two lines of the announcement are visible, press it to read the whole text. Sora warns you when fewer than three days or less than 10% of the traffic is left.

## Proxy chains

A chain passes traffic through two or three servers in order: the first sees your address, the last sees the sites. Create it in Settings, “Proxy chains”, and choose it in the server list.

- Every server in the chain adds delay.
- Xray profiles cannot be part of a chain.
