# FAQ

If something is broken, see [troubleshooting](troubleshooting.md).

## How does TUN mode differ from the system proxy?

TUN sends all traffic of the device through the VPN, subject to routes and rules. The system proxy works only for programs that read it from the system settings. When to choose which is described in [modes](modes.md#modes).

## What does my VPN provider see?

The server that carries your connection can technically see where your connections go. Sora does not hide traffic from the VPN provider. It protects the traffic from your internet provider, the local network and anyone between you and the server. So the server has to be one you trust; more in [security](security.md).

## Does Sora support HWID?

Yes, since version 1.1.4. Subscriptions are requested with the `x-hwid` header, so the device limit in Remnawave and other panels counts Sora as a separate device. What exactly is sent and how to turn it off is in the [section for providers](providers.md#device-identifier-hwid).

## Does the Zapret mode hide my IP?

No. Traffic goes directly, and only the start of the connection changes so that your provider's filter does not recognise the site. This does not get around blocking by IP. More in [bypassing blocks](bypass.md).

## Is Sora free?

Yes. You pay only for servers, if your provider charges for them.

## Where do I get servers?

Sora does not sell or give them out. You need a subscription link from a VPN provider or [your own server](servers.md).

## Is there Sora for macOS, iPhone or TV?

Not yet. There are Windows, Linux and Android versions.

## How do I remove Sora completely?

On Windows remove it in Settings, Apps and agree to delete the settings and servers. Commands for Linux and the rest are in [installation and removal](install.md).

## Does Sora collect telemetry or statistics?

No. The code has no analytics and sends no statistics to the developers. The service log lives only in memory and is not sent anywhere; secrets in it are always masked, and site addresses are recorded until you turn off “Record site addresses” in the log settings. On its own Sora updates your subscriptions on schedule and checks for a new version. Details are in [security](security.md).

## What does Sora send when it checks for updates?

On start and every 12 hours (“Check for updates” in the settings turns this off) the app asks `api.github.com` about the latest release with the header `User-Agent: Sora/<version>`. GitHub sees your IP address and the app version, as on any visit to a site. This is not telemetry for the developers: the request goes to GitHub, not to us, and serves only to tell you about a new version. Details are in [security](security.md).

## Why does Windows show a SmartScreen warning?

Sora installers have no Authenticode signature. Press “More info”, then “Run anyway”. The warning itself proves neither that the file is harmful nor that it is safe. SHA256SUMS from the same release alone does not prove who made it. An installed client requires signed metadata; the first installation with one command trusts the HTTPS script and also checks Minisign with an available system tool. A trusted Windows signature and SmartScreen reputation are separate requirements. More in the [installation guide](install.md#windows).

## Why does the Sora service run all the time?

The `sora-core` service keeps the VPN alive independently of the app window: it stores and updates subscriptions on schedule, starts and restarts engines, turns on the kill switch and reports the state to the app. You can close the window and the connection keeps working.

## How does Sora differ from Sora Legacy?

[Sora Legacy](https://github.com/levvs-one/sora-legacy/blob/legacy/README.en.md) is a separate app for Windows 7 SP1, 8, 8.1, Android 7 and 32-bit phones. The features are the same, the releases and updates are not shared: Sora never updates to Sora Legacy, nor the other way round.

## What is a kill switch and why do I need it?

It stops programs from going online outside the VPN if the connection drops. The ordinary one is lifted when you turn the VPN off yourself, the strict one always holds. On Android the system controls the blocking. More in [modes and protection](modes.md#kill-switch).

## Are my keys and passwords stored in plain text?

No. Subscriptions, servers and keys are in the encrypted storage of the service (AES-256-GCM). On Windows the storage key is protected by DPAPI, on Linux it is in a file only the `sora` user can read. Details are in [security](security.md#storage).

## Why does the installation ask for administrator rights?

They are needed once, to install the service into the system: the service creates the virtual adapter and manages routes, and that takes system privileges. The app itself runs as your user and needs no extra rights.

## Why are addresses in the log replaced with `[destination]`?

So that the log is safe to show to someone, but only if recording addresses is off. By default the domains and IP addresses of servers are recorded in plain text; “Record site addresses” in the log settings turns this off, and then only `[destination]` is left in the log. Secrets, UUIDs, passwords and subscription links are always masked and do not get even into an export. See [security](security.md#log) and [troubleshooting](troubleshooting.md).

## Who can see my subscription link?

A subscription link is a password: whoever has it can use your plan. Sora keeps it in the encrypted storage of the service and shows it neither in lists nor in the log; the app does not save it. Still, be careful when you publish logs and screenshots, and check that secrets are masked.

## Is there a Sora app for Linux ARM64?

Both packages, `sora-core` and the `sora` app, are built for Linux ARM64. The one-command installation picks the native pair; 32-bit ARM is not supported.

## Is there an Android app?

Yes, for Android 8 and newer on 64-bit ARM. Older phones have [Sora Legacy](https://github.com/levvs-one/sora-legacy/blob/legacy/README.en.md). Its features and differences from a computer are on a [separate page](android.md).

## Why does Sora have three engines: sing-box, Xray and mihomo?

They can do different things: the sets of protocols, groups and ways around blocks differ. On “Auto” Sora takes the one that can do everything your connection needs. Compare them in the [engine table](modes.md#engines).

## Why does a site show my real address although the VPN is on?

Most likely the site goes directly because of a route, such as “Russia direct”, or your own rule. The “Connections” section shows where a connection went. In Proxy mode the program may also have ignored the system proxy.

## Why does my bank's app not work with the VPN?

The bank may not let in a foreign address. On a computer the “Russia direct” route helps with Russian banks, and on Android there is also the [“Russian apps”](android.md#which-apps-use-the-vpn) switch. If the app checks whether a VPN is on at all, only turning it off helps.

## How do I move everything to another device?

With a [backup](devices.md#backup): it also carries the servers you added by hand. For constant exchange between your own devices there is [sync](devices.md#sync).

## Do I have to keep the window open?

No. The VPN runs in a background service, both on a computer and on Android. The connect button, or quitting Sora from the tray menu, turns the VPN off.
