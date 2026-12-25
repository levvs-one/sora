# Bypassing blocks without a VPN

Internet providers block some sites by reading the start of the connection. Sora can change that start so that the filter does not recognise the site. No server is needed.

## How it differs from a VPN

| | Bypass | VPN |
| --- | --- | --- |
| Needs a server | no | yes |
| Hides your address from sites | no | yes |
| Opens what is blocked by IP | no | yes |

The result depends on the provider: what works with one may not work with another.

## How to turn it on

Open the modes on the home screen, choose “Zapret” and press the connect button. If a method does not work, Sora tries the next one by itself.

Each system uses its own tool inside: tpws from the zapret project on Linux, ByeDPI on Windows and Android. Discord voice, Telegram calls and other UDP traffic cannot be fixed this way, they need a VPN.

## Together with a VPN

Linux and Android have the “DPI bypass for direct traffic” switch. It passes through the bypass only what your [routes](routing.md) send outside the VPN. If all traffic goes through the VPN, it makes no difference.

## Adjusting the method

The “Zapret” section in the settings. Change it only if the ordinary mode did not help.

| Setting | What it does | Default |
| --- | --- | --- |
| Split positions | where to cut the first packet: a byte number, and on Linux also a marker such as `midsld` | `1`, on Linux `1, midsld` |
| Reorder pieces | sends the second piece first | on |
| Split the TLS record | hides the site name from filters that read only the first record | no |
| Change Host case | helps with old filters on sites without HTTPS | on |

On Android there is also “Bypass diagnostics”. It opens sites in different ways and shows which one worked on your network. Turn off the VPN and strict blocking before you run it.

## The Zapret and ByeDPI extensions

The extension catalog has Zapret and ByeDPI for Windows and Linux. They add a panel with ready profiles that are easy to switch between.

Zapret on Windows changes the TCP traffic of all apps at once and asks for consent. It needs an x64 processor and the “Wireless LAN Service” component, which Windows Server may not have.
