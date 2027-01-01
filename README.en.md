<div align="center">

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="docs/images/mark-dark.svg">
  <img src="docs/images/mark-light.svg" width="72" alt="">
</picture>

# Sora

A VPN client for Windows, Mac, Linux, Android and routers.<br>Paste a subscription link and press the sign.

[**Download**](https://sora.it.com/en/download/) &nbsp;&nbsp; [Docs](https://sora.it.com/en/docs/) &nbsp;&nbsp; [Changelog](CHANGELOG.md) &nbsp;&nbsp; [Donate](https://sora.it.com/en/support/) &nbsp;&nbsp; [Русский](README.md)

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="docs/images/sora-dark-en.png">
  <img src="docs/images/sora-light-en.png" alt="Sora on a computer and on a phone">
</picture>

</div>

## Install

**64-bit Windows 10 and 11.** Download the [installer](https://github.com/levvs-one/sora/releases/latest) or run this in PowerShell:

```powershell
irm https://github.com/levvs-one/sora/releases/latest/download/install.ps1 | iex
```

**Linux.** Debian, Ubuntu, Fedora, openSUSE and Arch, x64 and ARM64:

```sh
curl -fsSL https://github.com/levvs-one/sora/releases/latest/download/install.sh | sh
```

**A Mac with macOS 13 or newer,** Apple and Intel processors. Run this in Terminal:

```sh
curl -fsSL https://github.com/levvs-one/sora/releases/latest/download/install.sh | sh
```

**Android 8 and newer.** Download the `arm64.apk` file from the [releases page](https://github.com/levvs-one/sora/releases/latest) and open it on the phone.

**A router with OpenWrt, Keenetic, ASUS or MikroTik.** Sora for the whole home network [installs separately](docs/en/routers.md).

**Windows 7, 8, 8.1, Android 7 and 32-bit phones** have an app of their own, [Sora Legacy](https://legacy.sora.it.com/en/).

The Windows installer has no certificate yet, so SmartScreen may warn about an unknown publisher. The Mac app has no Apple signature yet either. [Installation](docs/en/install.md) explains how to check the signature of the files.

## What it does

- **Servers.** Subscriptions, single links, QR codes and Xray JSON. Remaining traffic and the end date are in plain sight.
- **Protocols.** VLESS, VMess, Trojan, Shadowsocks, Hysteria2, TUIC, WireGuard and AmneziaWG, with REALITY and XHTTP.
- **Modes.** VPN, proxy, both at once, or Zapret without a server. Zapret also works together with the VPN.
- **Kill switch.** When the VPN drops, nothing goes around it. Strict mode on Windows, Mac and Linux holds even after you quit Sora and restart.
- **Routes.** Sites, addresses and programs: through the VPN, directly or blocked.
- **Games.** A server, DNS and path of its own for every game, and no needless notifications. It can turn on together with the game.
- **Hotkeys.** For any action and any server, over every window.
- **Checks.** Speed, DNS and IPv6 leaks, connections by program.
- **Devices.** Subscriptions and settings move between your computers over the local network, without an account.
- **Extensions.** A catalog of signed extensions, each asks only for the permissions it needs.

32 languages, light and dark themes.

## Privacy

There is no telemetry. Sora itself contacts only GitHub, for updates and the extension catalog. Every release is signed, and the app checks the signature before installing. More in [security](docs/en/security.md).

## Documentation

[Getting started](docs/en/getting-started.md), [troubleshooting](docs/en/troubleshooting.md), [FAQ](docs/en/faq.md), [for providers](docs/en/providers.md), [for extension authors](docs/extensions-quickstart.md). Everything else is on [sora.it.com](https://sora.it.com/en/docs/).

Found a bug or missing something? Open an [issue](https://github.com/levvs-one/sora/issues). Report vulnerabilities as described in [SECURITY.md](SECURITY.md).

## License

This repository holds releases, documentation and the extension catalog. [Terms of use](LICENSE), [third-party components](THIRD-PARTY-NOTICES.md), [engine builds and patches](engine-build). Versions up to and including 1.1.9 are under [GPL-3.0](LICENSE-GPL-3.0), with the source in [release 1.1.9](https://github.com/levvs-one/sora/releases/tag/v1.1.9).
