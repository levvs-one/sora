# When something does not work

Start with the “Logs” section. It has the records of the service and all engines. For a detailed log set “What to record” to “Everything” and repeat the action. How to save the log to a file is described in [diagnostics](checks.md#log). Subscription links and keys are hidden; site domains are recorded by default, and you can turn this off in the log settings. Before you publish the file, check which addresses are in it.

## The network does not work

Open Settings, “Fix the network”. Sora walks the whole way from the computer to the server: the network card, the router, the internet, site addresses, the clock, the server itself. It shows where the way breaks off and repairs what a program can repair:

- a network card and network services that are turned off;
- an address the router did not give;
- routes, DNS rules and proxies left behind by other VPNs;
- a DNS server that was set by hand and does not answer;
- old entries in the `hosts` file;
- a wrong clock.

Sora adds no settings of its own: it only removes what is broken or brings back what the system should have. After each repair it checks the network again. If that did not help, the previous setting returns by itself. What was repaired can be undone with “Put it back”.

If the router, the provider or the server is at fault, Sora says which one. Linux asks for the administrator's password. On Android programs cannot change the network, so there Sora only finds the cause.

## “The Sora service is not responding”

The app cannot connect to the service.

Linux:

```sh
systemctl status sora-core
journalctl -u sora-core -e
sudo systemctl restart sora-core
```

If there is no such service, the `sora-core` package is not installed.

Windows: open Services (`services.msc`) and check that the Sora core service (`SoraCore`) is running. The service writes the reason it stopped to the Windows log: Event Viewer, Windows Logs, Application, source `SoraCore`. From PowerShell:

```powershell
sc.exe query SoraCore
Get-WinEvent -FilterHashtable @{ LogName = 'Application'; ProviderName = 'SoraCore' } -MaxEvents 5
```

Installing Sora over the existing copy helps: the installer updates the service.

## “Access to the Sora service was denied”

Linux lets in whoever is sitting at the computer: polkit checks this. It does not let you in over SSH or from an inactive session. On a machine without polkit, add yourself to the `sora` group and sign in again:

```sh
sudo usermod -aG sora $USER
```

Windows lets in the user of the active session and administrators. A second user who signed in to the same computer through user switching cannot control the first user's VPN.

## “The Sora app and service have different versions”

The app and the service come from different releases. On Linux update both packages, `sora` and `sora-core`. On Windows run the installer of the latest version.

## A subscription cannot be added

- “Unsupported subscription link scheme”: a subscription must start with `https://`. If you have an `http://` link, ask the provider for a secure one.
- “The subscription could not be downloaded”: the provider's site is unavailable. If it is blocked, connect through another subscription or the Zapret mode and add it again.
- “The subscription has no servers”: the provider gave an empty answer or a format for another client. In the subscription settings try the User-Agent of the client the subscription was made for, such as `Happ/2.0` or `v2rayN/7.0`.
- “The subscription format was not recognized”: the site gave something other than a subscription, such as a sign-in page. Check the link in a browser.
- “Device limit reached”: the provider counts devices. Remove an old one in your account or through support.

## The connection does not start

- “The server did not respond in time” and “The connection to the server did not open or was cut off”: the server cannot be reached from your network. Choose another one. If your internet provider is blocking it, turn on “TLS fragmentation”.
- “The engine for this server is missing”: the settings pin an engine that cannot handle this server. Set the engine to “Auto”.
- “The selected engine does not support this profile or settings”: choose “Auto”. TLS fragmentation does not work with mihomo.
- “Server certificate rejected”: the server's certificate is wrong or expired. Write to the provider, and check the date and time on your device.
- A message that the chosen engine didn't start and Sora switched back to the previous one: the connection works. The reason is in the log.
- “This VPN mode is unavailable”: the service cannot create the adapter. On Linux check that the `sora-core` service is running, not a core started by hand. On Windows reinstall Sora.
- “Internet access outside the VPN could not be blocked”: the kill switch did not turn on. Linux needs the `nftables` package.

## An antivirus removed an engine

Antivirus programs sometimes take the engines and zapret for malware. Restore the file from quarantine, add the Sora folder to the exclusions and install Sora again on top. Download it only from the [releases page](https://github.com/levvs-one/sora/releases).

## Another VPN gets in the way

Two VPNs at once fight over routes and DNS. Turn off the other client and its autostart, then connect in Sora again.

## Linux without systemd

The packages install a systemd service. On systems with OpenRC, runit and others it does not start by itself, and running without it has not been tested.

## Connected, but nothing loads

“Connected” means that the tunnel is up, not that traffic passes through it. Open the leak test and run it: “Tunnel connectivity” opens a TCP connection through the tunnel, “Tunnel DNS” sends a request through the tunnel's DNS. If they fail, the row gives the real reason, such as a timeout, not a general error text.

What to try:

- change the server: a server may accept the handshake but not pass traffic;
- turn on “TLS fragmentation”: your provider may be cutting traffic after the connection;
- check that VPN mode is on: in Proxy mode these two tests are skipped, because a direct connection would go outside the tunnel;
- if only “Tunnel DNS” fails, check the DNS preset in the settings.

## The internet does not work after Sora

If Sora was closed abnormally, its settings may have stayed behind.

The kill switch on Linux:

```sh
sudo nft delete table inet sora
```

On Windows the kill switch rules disappear by themselves when the service stops.

The system proxy: open Sora, and on start it restores the previous proxy. Or turn it off by hand: on Windows in Settings, Network & internet, Proxy; on GNOME in Settings, Network, Network Proxy.

## No tray icon

On Linux the icon needs a panel with StatusNotifierItem support. GNOME needs the AppIndicator extension for this. In Waybar add the `tray` module. If the panel starts after Sora, the icon appears when the panel does.

## A site does not open through the VPN

Check “Routes”: with “Russia direct” Russian sites go directly. Check “Custom rules”. The “Connections” section shows where a connection went. Rules are described in full in [routes](routing.md).

## The VPN turns itself off on Android

Allow Sora unrestricted background use and check the manufacturer's battery saving. More on the [Sora on Android](android.md#keeping-the-vpn-on-in-the-background) page.

## Android apps have no internet while the VPN is on

If “Block connections without VPN” is on in the system, apps that you took out of the VPN may be left without a network. Turn the system blocking off or return them to the VPN.

## Checking the service from a terminal

```sh
sora-core -version
sudo -u sora sora-core -check -data-dir /var/lib/sora -engines-dir /usr/lib/sora/engines
```

`-check` verifies that the engines are in place and start, and says what is missing.

## If nothing helped

In “About” press “Report a problem”: an [issue](https://github.com/levvs-one/sora/issues/new?template=01_bug_report.yml) form opens with your Sora version filled in. Describe your system, what you did and what you saw, and attach the log. First turn off “Record site addresses” in the log settings and repeat the action, or the file will list the sites you opened. Do not attach your subscription link.
