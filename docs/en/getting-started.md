# Getting started

Sora connects your computer or phone to a VPN server. Sora has no servers of its own, a VPN service provides them. After you pay, it gives you a subscription link: Sora uses it to get the list of servers and keep it up to date. Look for the link in your account with the service, in its bot or in an email. The details of your own server work too. Without a server only the [block bypass](bypass.md) works.

## First connection

1. [Install Sora](install.md) and open it. On the first start a five-step guide shows the essentials. To see it again, open Settings, “Show guide again”.
2. Press the plus above the server list and choose what to add: a subscription, your own server, a ready config or a QR code. A copied subscription link is filled in for you.
3. Choose a server.
4. Press the round button. Android asks for permission to use a VPN once.
5. Open any site that shows your IP address. It should show the address of the VPN server, not yours.

Press the button again to turn the VPN off.

## Home screen

The big Sora mark is the button. Its two halves are apart while the VPN is off, colour runs along them while it connects, and they lock together into one line when it is on. Next to the button you see the connection time and the download and upload speed. The mode and the current server are here too.

With the Xray engine the speed is sometimes missing: it does not count traffic in every connection.

## Sections

| Section | What is inside |
| --- | --- |
| Home | connection, servers and subscriptions |
| Speed | speed test sites in the built-in browser |
| Extensions | the catalog and installed extensions |
| Connections | which programs are connected where right now |
| Notifications | the last 100 events |
| Rules | your own rules for sites, addresses and programs |
| Logs | the log of the service and the engines |
| Settings | everything else, [full list](settings.md) |
| About | versions, updates, licences |

On a computer the sections are in the side panel. Android has four tabs at the bottom: Home, Speed, Extensions and Settings. The other sections open from Settings.

## Window, tray and background

On a computer a background service runs the VPN, separately from the window. You can close the window and the connection stays. The “Keep in the tray when closed” setting decides what the close button does. From the tray menu you can connect, choose a server and quit. Quitting Sora turns the VPN off.

Sora never turns the VPN on by itself, only when you press the button. The exception on Android is “Always-on VPN” in the system settings.

On Android the VPN keeps working after you close the app. You can control it from the notification, the quick settings tile and the widget.

## Keys

| Key | Action |
| --- | --- |
| Enter on Home | connect or disconnect |
| Ctrl+, | settings |
| Ctrl+1 … Ctrl+9 | sections in the order of the table above |
| Ctrl+B | expand the side panel, or open the menu in a narrow window |
| Esc | close the dialog or go back |

You can change these and add your own for other actions: [hotkeys](settings.md#hotkeys).

## What next

- Some sites should open without the VPN: [routes and rules](routing.md).
- Block the internet while the VPN is off: [kill switch](modes.md#kill-switch).
- A phone app should work without the VPN: [apps outside the VPN](android.md#which-apps-use-the-vpn).
- You need the subscription on both the phone and the computer: [sync](devices.md).
- Something does not connect: [troubleshooting](troubleshooting.md).
