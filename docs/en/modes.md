# Modes, protection and engines

Switch the mode on the home screen, under the connect button. The engine and protection are in “Modes”: open it with the sliders button next to the switch.

## Modes

| Mode | What goes through the VPN | When to choose it |
| --- | --- | --- |
| TUN, “VPN” on Android | all traffic of the device, subject to routes and rules | the default. Needed for games, calls and Telegram |
| Proxy | programs that take the proxy from the system settings | when a browser is enough or TUN gets in the way of another program. Not available on Android |
| Mixed | the same as in TUN, with a local proxy open beside it | one program or game works better through TUN, another through the proxy. Not available on Android |
| Zapret | nothing, this bypasses blocks without a VPN | when you have no server, [more](bypass.md) |

In Proxy mode a program may ignore the system proxy and connect directly. Calls and games usually need TUN. The proxy has no password: any program on the computer can use it and learn the address of the VPN server through it. TUN opens no such port, Mixed does. Sora restores your previous proxy settings when you disconnect.

On Windows, GNOME and KDE Sora sets the system proxy itself. On Hyprland, Sway and XFCE copy “Proxy address” from the settings and enter it in the program you need.

In Mixed mode Sora leaves the system proxy alone. Give the program that needs it the “Proxy address” from the settings, the others go through TUN by themselves.

## Hotspot

Settings, “Hotspot”. The computer or phone shares Wi-Fi, and everything that joins it reaches the internet through the VPN. That gives the VPN to a TV, a console and guests, with no Sora installed on them.

- Sora makes up the network name and password, and you can change them. A QR code hands the password to a phone.
- Band: 2.4, 5 or 6 GHz. Higher is faster, 2.4 GHz reaches farther.
- Security: WPA2, WPA3 or both at once. Old devices do not know WPA3.
- It needs TUN mode and a Wi-Fi adapter. If the internet comes over this same Wi-Fi, plug in a cable or a second adapter.
- If the VPN drops, the internet of the joined devices stops.

Only the bands and security your system can do are offered: before Windows 11 there is no WPA3. On Android the device joins the phone's network, and in the settings of that network it needs the proxy Sora shows. There is no hotspot on a Mac.

## Kill switch

If a VPN drops, programs usually carry on directly, and your internet provider sees the real traffic. A kill switch prevents that.

| Setting | When it blocks | Where |
| --- | --- | --- |
| Internet only through VPN | while the VPN is on or recovering. Once you disconnect, the internet is back | Windows, Linux |
| Strict kill switch | always, even after you quit Sora or restart | Windows, Linux |
| System blocking | always, while it is on in the phone settings | [Android](android.md#kill-switch) |

“Internet only through VPN” is on from the start in TUN mode, the strict mode is off. On Linux containers, virtual machines and a shared connection are covered too. With the ordinary kill switch the local network, such as your router and printer, stays available. The strict one blocks it too.

The strict mode leaves the computer without internet until the VPN is connected. To get the internet back, open Sora and turn the switch off. This works after a restart as well: the app talks to the service inside the computer and needs no network for it.

In hotels and airports a kill switch does not let the Wi-Fi sign-in page open. Turn it off, sign in to the network and turn it on again.

## Engines

An engine is the program inside Sora that connects to the server. Leave it on “Auto”: Sora takes the one that can do everything your connection needs.

Change the engine if a server does not connect or is unstable. If your choice does not start, Sora returns to the one that worked and tells you.

| Feature | sing-box | Xray | mihomo |
| --- | --- | --- | --- |
| VLESS, VMess, Trojan, Shadowsocks, Hysteria2 | yes | yes | yes |
| XHTTP, VLESS Encryption | yes | yes | yes |
| WireGuard | yes | yes | yes |
| AmneziaWG 1.x and 2.x | yes | no | yes |
| TUIC, AnyTLS | yes | no | yes |
| mieru | no | no | yes |
| NaiveProxy | yes | no | no |
| olcrtc | yes | yes | yes |
| Full provider config | yes, if it knows all of its servers | yes | yes, if it knows all of its servers |
| TLS fragmentation | yes | yes | no |
| Backup server in a group | no | no | yes |

The table describes the engines installed with Sora on a computer. The program for olcrtc is downloaded separately once you choose such a server. The details of mieru, NaiveProxy and olcrtc are in a [separate document](protocols.md).

If you choose sing-box by hand on a computer, Sora asks for consent: it needs a local control port protected by a password. Other programs on the computer can notice that the port is open.

## TUN stack

Decides who processes the packets of the virtual network card. The setting is in Settings, “Advanced”, and appears in TUN mode if you chose mihomo by hand, and on Linux also for Xray.

| Stack | What is special |
| --- | --- |
| Mixed | TCP through the system, UDP through gVisor |
| System | the network stack of the OS itself |
| gVisor | processing inside the engine, gets along better with firewalls |
| MIPS | mihomo's own stack |

If everything works, leave it alone. Another stack is worth trying when sites open badly, or games and calls lag.

## TLS fragmentation

Splits the start of the connection to the VPN server into pieces, so that your internet provider's filter cannot read the server name. Turn it on if a server does not connect for you but works on another network. It does not work with the mihomo engine.

Leave the other fragmentation settings as they are.
