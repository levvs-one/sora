# All settings

Roughly in the same order as in the app. “Reset settings” at the bottom of the screen restores the defaults.

## Main

| Setting | What it does | Default |
| --- | --- | --- |
| Apps (Android) | [which apps go through the VPN](android.md#which-apps-use-the-vpn) | all |
| Subscriptions | [settings of each subscription](servers.md#subscription-settings) | |
| Routes | [what goes directly](routing.md#ready-routes) | Everything through VPN |
| Proxy address | the address for setting up programs by hand. Visible while connected in Proxy mode | |
| Block ads | [closes advertising domains](routing.md#ad-blocking) | on |

## Start and notifications

| Setting | What it does | Default |
| --- | --- | --- |
| Check for updates | on start and every 12 hours | on |
| Start with the system | Sora starts when you sign in | off |
| Keep in the tray when closed | the close button hides the window | on |
| Desktop notifications | shown when the window is not in focus | on |
| Speed in the notification (Android) | the speed under the server name | on |
| Background use is restricted (Android) | lifts the battery restriction. Visible while there is one | |

## Look

| Setting | What it does | Default |
| --- | --- | --- |
| Appearance | theme, accent, background picture, text size. You can save your own looks and share them as a file or a code | theme follows the system |
| Language | 32 options | follows the system |
| Animations | transitions and smooth scrolling | on |
| Protocol line | the protocol under the server name | off |
| Show guide again | five steps for a newcomer | |

## Game mode

The joystick in the corner of Home opens the game mode menu. A long press or the right mouse button turns the mode on and off at once.

In the menu you choose what changes for the time of the game. A line shows the value that will be in force during a game. If it differs from the usual one, a round arrow beside it brings the usual one back. On a computer the icons of your games stand under the graph: “All games” holds the common settings, and each game can have its own, which go over the common ones while that game runs. When the mode is turned off, everything goes back to what it was. A setting you change by hand during a game keeps its new value.

| Setting | What it does |
| --- | --- |
| Graph, ping and jitter | the delay to the check address once a second and how much it jumps, while the menu is open. A red bar had no answer |
| Game traffic (computer) | where the traffic of the chosen game goes: as usual, directly, through the VPN or through another server |
| Turn on with a game (computer) | the mode turns on when a game from the list runs and off when it ends |
| Server, mode, engine, TUN stack, routes, DNS, IPv6, ads, fragmentation | the values for the time of the game |
| Stay on one server | Sora does not move to another server by itself |
| VPN when it turns on | connect or disconnect together with the mode. It returns to what it was afterwards |
| Notifications | keep all, only those about the connection, or none |
| Hold updates back | Sora neither checks for updates nor installs them while the mode is on |
| Hide the Sora window (computer) | the window goes to the tray |
| Engine priority (Windows) | the engine gets the processor before other programs |

## Hotkeys

On a computer any action can have keys: the connection, servers, modes, engines, switches, routes, sections. A single server can have its own too.

Press a line, then the keys you want, then “Save”. “Everywhere” works while another program or a game is open, “Only in Sora” works in its window. An action can have several combinations, and one combination can do several actions in a row.

If another program holds a combination, the line turns red. On Wayland the desktop gives out the “Everywhere” keys and asks you first. If the desktop cannot do that, the keys work only in the Sora window. On a Mac they also work only in the window for now.

## Sync and backup

| Setting | What it does | Default |
| --- | --- | --- |
| Device sync | [exchange between your devices](devices.md) | |
| Save backup | [a file with a password](devices.md#backup) | |
| Restore from backup | replaces the current data | |

## Network repair

“Fix the network” finds out why the internet does not work and repairs it. What exactly it repairs is in [the network section](troubleshooting.md#the-network-does-not-work).

## Advanced

The finer settings are on a screen of their own: Settings, “Advanced”.

### Connection

| Setting | What it does | Default |
| --- | --- | --- |
| Custom rules | [sites, addresses and programs](routing.md#custom-rules) | empty |
| Switch on failure | [the backup server in a group](servers.md#if-a-server-stops-working) | on |
| IPv6 | [lets IPv6 through the VPN](routing.md#ipv6) | off |
| DNS | [who answers name lookups](routing.md#dns), the leak test is here too | Auto |
| TUN stack | [who processes the packets](modes.md#tun-stack). Visible if you chose mihomo by hand, and on Linux also for Xray | up to Sora |
| Network profiles | [settings for a particular network](routing.md#network-profiles) | empty |
| Proxy chains | [several servers in a row](servers.md#proxy-chains) | empty |
| TLS fragmentation | [hides the VPN server name from a filter](modes.md#tls-fragmentation) | off |

### Zapret

[How blocks are bypassed](bypass.md#adjusting-the-method): split positions, order of the pieces, TLS record splitting, Host case.

### Ping

| Setting | What it does | Default |
| --- | --- | --- |
| Method | [how to measure](servers.md#ping) | Auto |
| Test address | the site opened through the server | `www.gstatic.com` |
| Timeout | how long to wait for an answer: 2, 5 or 10 seconds | up to Sora |
| Leave a bad server | [leaves a server that does not answer](servers.md#if-a-server-stops-working) | off |

### Diagnostics

| Setting | What it does | Default |
| --- | --- | --- |
| What to record | [how detailed the log is](checks.md#log) | Usual |
| Record site addresses | site addresses in the log | on |
