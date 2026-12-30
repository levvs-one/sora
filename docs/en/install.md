# Install, update and remove

Installing with one command trusts the HTTPS download of the script itself. If OpenSSL 3 or minisign is available, the script also checks the manifest signature against the pinned key of the Sora team. Without them it says plainly that it relies on HTTPS and checksums. The installed verifier, app updates and rollback always require signed metadata. Details are in the [signature contract](../security/release-signatures.md#initial-installation).

## Windows

You need 64-bit Windows. For Windows 10 version 1809 and newer and Windows 11, use the command below. Windows 7 SP1, 8 and 8.1 have an app of their own, [Sora Legacy](https://legacy.sora.it.com/en/).

The drivers of the TUN and Zapret modes in Sora Legacy are signed with SHA-2, which Windows 7 accepts only with updates from Microsoft. If they are missing, the installer offers KB4490628 and KB4474419: it downloads them from Microsoft's server, checks the hash and asks for a restart. Without them the Proxy mode works. On the first TUN connection Windows 7 asks once what kind of network it is; choose Public network.

PowerShell:

```powershell
irm https://github.com/levvs-one/sora/releases/latest/download/install.ps1 | iex
```

The script checks the manifest with whatever tool is available, then downloads the installer and checks its hash and size. Any error stops the installation before the UAC prompt. If everything is fine, Windows asks for administrator rights to install the service.

For a manual installation, first authenticate the installer through an independent trusted channel, or with a previously authenticated verifier and the signed manifest, as described in the [signature contract](../security/release-signatures.md#initial-installation). Downloading the installer and its hash from the [releases](https://github.com/levvs-one/sora/releases) page alone does not prove who made it. The installer speaks Russian on a Russian Windows and English otherwise. On one page it asks for the folder, desktop and Start menu shortcuts, starting with Windows (only on the first installation, later it is an app setting) and `happ://` links. The last option appears only if nothing opens Happ links yet, so Sora never touches an installed Happ. An update asks nothing and starts at once; the question appears only when the version is older than the installed one.

For administrators:

| Parameter | What it does |
| --- | --- |
| `/SILENT`, `/VERYSILENT` | no wizard; with `/VERYSILENT` no progress window either. Sora opens after a silent installation |
| `/SUPPRESSMSGBOXES` | no questions or messages, default answers |
| `/NORESTART` | do not restart |
| `/DIR="C:\Programs\Sora"` | the folder; an update keeps the previous one |
| `/TASKS="desktopicon,startmenuicon,autostart"` | chosen options: `desktopicon`, `startmenuicon`, `autostart`, `happlinks`, and `driverupdates` in Sora Legacy; those not listed are off |
| `/LANG=ru`, `/LANG=en` | wizard language |
| `/LOG="C:\sora-setup.log"` | installation log |

Exit codes: `0` is success, `10` means Sora is installed but the service did not start (the core's error is in the log), the other Inno Setup codes are described in [its help](https://jrsoftware.org/ishelp/index.php?topic=setupexitcodes). Example: `Sora-Setup-1.2.7-x64.exe /VERYSILENT /SUPPRESSMSGBOXES /NORESTART /TASKS="startmenuicon"`.

What is installed:

| Where | What |
| --- | --- |
| `C:\Program Files\Sora` | the app |
| `C:\Program Files\Sora\core` | the `sora-core.exe` service and the sing-box, Xray and mihomo engines |
| `C:\ProgramData\Sora` | service data: subscriptions and keys, encrypted |
| the `SoraCore` service | starts with Windows, restarts after a failure |

The installer has no Authenticode signature, so SmartScreen may show a warning: press “More info”, then “Run anyway”. `Get-FileHash` alone checks integrity against the expected hash from `SHA256SUMS`, but does not prove who made the file:

```powershell
Get-FileHash .\Sora-Setup-*-x64.exe
```

To update, run an authenticated installer of the new version over the old one, or repeat the command from the start of this section. The installer closes Sora and stops the service; subscriptions and settings stay. If the version is older than the installed one, the wizard says so in its title.

To remove Sora, open Settings, Apps, Sora. This removes the service, the firewall rule for sync and the strict kill switch if it was on. The engines close the Sora adapter themselves when the service stops. The uninstaller asks whether to keep settings and servers (`C:\ProgramData\Sora`, `%APPDATA%\Sora`); a silent removal keeps them, and `unins000.exe /VERYSILENT /DELETEDATA` deletes them too.

## Linux

Packages are built for Debian and Ubuntu (.deb), Fedora and openSUSE (.rpm) and Arch (.pkg.tar.zst).

```sh
curl -fsSL https://github.com/levvs-one/sora/releases/latest/download/install.sh | sh
```

You need curl 8.4 or newer. The script detects the distribution, architecture and package manager (apt, dnf, zypper or pacman), checks the signature with an available system tool, then downloads both packages, compares the hashes and installs them through `sudo`. If an available verifier rejects the files, the installation stops. The commands below assume that the packages are already authenticated.

You need both packages:

- `sora-core`: the service, the sing-box, Xray and mihomo engines, zapret;
- `sora`: the app, which depends on `sora-core` of the same version.

Since version 1.1.3 every release has both pairs, for amd64 and for ARM64, and the script picks the pair for your architecture. 32-bit ARM is not supported.

By hand, for example on Arch:

```sh
sha256sum -c SHA256SUMS --ignore-missing
sudo pacman -U sora-core-1.7.1-1-x86_64.pkg.tar.zst sora-1.7.1-1-x86_64.pkg.tar.zst
```

On Debian and Ubuntu:

```sh
sudo apt install ./sora-core_1.7.1_amd64.deb ./sora_1.7.1_amd64.deb
```

On Fedora:

```sh
sudo dnf install ./sora-core-1.7.1-1.x86_64.rpm ./sora-1.7.1-1.x86_64.rpm
```

On openSUSE:

```sh
sudo zypper install --allow-unsigned-rpm ./sora-core-1.7.1-1.x86_64.rpm ./sora-1.7.1-1.x86_64.rpm
```

What is installed:

| Where | What |
| --- | --- |
| `/usr/bin/sora` | the app (its files are in `/usr/lib/sora/app`) |
| `/usr/bin/sora-core` | the service |
| `/usr/lib/sora/engines` | engines and the geoip and geosite databases |
| `/usr/lib/systemd/system/sora-core.service` | the systemd service |
| `/var/lib/sora` | service data |
| `/run/sora/core.sock` | the socket the app uses to talk to the service |

After installation the package creates the `sora` user and starts the service. The app connects to it without a password if you are sitting at the computer (polkit checks this). On a machine without polkit, add yourself to the `sora` group:

```sh
sudo usermod -aG sora $USER
```

To update, repeat the installation command or install the new packages. To remove: `curl -fsSL https://github.com/levvs-one/sora/releases/latest/download/install.sh | sh -s -- --uninstall`, or `sudo apt remove sora sora-core`, `sudo dnf remove sora sora-core`, `sudo pacman -R sora sora-core`. Settings in your home folder stay.

The tray icon appears on panels that support StatusNotifierItem: KDE, GNOME with the AppIndicator extension, Waybar with the `tray` module, XFCE and others. Without a tray, closing the window closes only the interface, and the connection keeps running in the service.

## Mac

You need macOS 13 or newer, on an Apple or an Intel processor. Open Terminal and run:

```sh
curl -fsSL https://github.com/levvs-one/sora/releases/latest/download/install.sh | sh
```

The script picks the package for your processor, checks its hash, and its signature when minisign is available, and asks for the password of the Mac: Sora installs a service that carries all traffic. The app opens by itself afterwards.

You can also download `Sora-*-macos-arm64.pkg` (Apple processor) or `Sora-*-macos-amd64.pkg` (Intel) from the [releases page](https://github.com/levvs-one/sora/releases), from the newest release that has them. The package has no Apple signature yet, so macOS stops a double click. Open System Settings, Privacy & Security and press Open Anyway next to the name of the package. The command above needs no such step.

What is installed:

| Where | What |
| --- | --- |
| `/Applications/Sora.app` | the app |
| `/Library/Application Support/Sora/core` | the service and the sing-box, Xray, mihomo and ByeDPI engines |
| `/Library/Application Support/Sora/data` | service data: subscriptions and keys, encrypted |
| `/Library/LaunchDaemons/io.github.levvs-one.sora.core.plist` | the service, starts with the Mac |
| `/Library/Logs/Sora` | the log of the service |

A closed window leaves Sora in the menu bar. Updates come in the app itself: it checks the signature of the package and opens the installer of macOS.

To remove Sora:

```sh
curl -fsSL https://github.com/levvs-one/sora/releases/latest/download/install.sh | sh -s -- --uninstall
```

Subscriptions and settings stay. To delete them too, run `sudo "/Library/Application Support/Sora/uninstall.sh" --data`.

A Mac does not yet have the network repair and packet capture. The Zapret mode works through ByeDPI, as on a phone.

## Android

You need Android 8 or newer and a 64-bit ARM processor. Android 7 and 32-bit phones have an app of their own, [Sora Legacy](https://legacy.sora.it.com/en/).

Download the file from the [releases page](https://github.com/levvs-one/sora/releases/latest), open the file on the phone and allow installation from this source. If the phone does not ask, open its settings, Apps, Special app access, Install unknown apps and allow it for your browser or file manager. The names differ a little between manufacturers. On the first connection Android asks for permission to use a VPN.

Updates arrive in the app itself: it checks the package signature and hands the package to the system installer. Remove it like any other app; its subscriptions and settings go with it.
