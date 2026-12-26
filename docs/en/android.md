# Sora on Android

You need Android 8 or newer and a 64-bit ARM processor. Installation is described [separately](install.md#android).

## Which apps use the VPN

Settings, “Apps”, “Through the VPN”:

| Option | What happens |
| --- | --- |
| All apps | every app goes through the VPN, this is the default |
| Only the chosen ones | only the selected apps go through the VPN |
| All but the chosen ones | the selected apps work directly |

“All but the chosen ones” has the “Russian apps” switch. It selects at once the installed apps of Russian banks, shops, government services and other services Sora knows. Look through the list and select what is missing. The switch is visible only if you have such apps.

An app outside the VPN goes online with your real address. It can still learn from the system that a VPN is on. If an app refuses to work for that very reason, only turning the VPN off helps.

Android does not stop an app outside the VPN from opening a connection through the tunnel on its own and learning the address of the VPN server that way. Ordinary apps do not do this, but Sora has no protection against it yet.

## Kill switch

On Android the system itself does the blocking. Press “Internet only through VPN” in the modes, and the phone's VPN settings open. Press the gear next to Sora and turn on:

- “Always-on VPN”: the system keeps Sora on, including after a restart;
- “Block connections without VPN”: there is no internet without the VPN.

The names differ slightly between manufacturers. With this blocking on, apps that you took out of the VPN may be left without internet.

## Keeping the VPN on in the background

If the settings have the “Background use is restricted” row, press it and allow unrestricted use. Some manufacturers have their own battery saving as well, so check that too: the system may stop Sora while the phone lies idle.

## Notification, tile and widget

- The notification shows the server and the time, and lets you disconnect. “Speed in the notification” turns the speed off.
- Add the tile by editing the quick settings panel.
- The widget connects and disconnects the VPN from the home screen.

## Private DNS

If the phone has private DNS with a server address, the Sora settings show a “Private DNS” row. Requests go inside the VPN, but rules based on site names do not see them. For the rules to work fully, choose “Automatic” in the phone's network settings.

## How it differs from a computer

- There is no Proxy mode and no strict kill switch.
- When the VPN does not cover every app, ping does not work through it: Android does not tell which app sent it.
- Sync works only while its screen is open.
- A QR code can be scanned with the camera.
