# Security

What Sora stores, what it encrypts and what it does not do. Device sync is analysed in detail in the [threat model](../sync-threat-model.md).

## Storage

Subscriptions, servers and keys are kept in the encrypted storage of the service: **AES-256-GCM** with a separate nonce for every record. On Windows the storage key is protected by DPAPI (bound to the account), on Linux it is in a file only the `sora` user can read; the owner and permissions are checked every time it is opened. The data folder is `/var/lib/sora` on Linux and `C:\ProgramData\Sora` on Windows, where the service closes it to everyone except LocalSystem.

App settings (the chosen server, mode, theme) are in the user profile in plain text; there are no secrets there. The app does not store subscriptions and keys at all: it gets from the service only what it has to show.

## Log

The service keeps the log **only in memory** and does not write it to disk. Messages are masked before they are recorded:

- **secrets always.** UUIDs, passwords, subscription links and other credentials are replaced;
- **addresses and domains, by a switch.** By default visited hosts and IPs are recorded in plain text; “Record site addresses” in the log settings (on by default) turns this off, and then only `[destination]` is left in the log.

Exporting the log (LOG, TXT, JSON, ZIP and other formats) applies the same masking. Check the file before you publish it all the same.

## Network boundaries

- Subscriptions are downloaded **only over `https://`**, with at most five redirects and a body of at most 16 MB. A redirect from an external address to a local one is not followed.
- From Xray JSON subscriptions the service removes everything that gives the provider access to your machine: the `reverse` block, all `inbounds` and keys with file paths. The rest works as the provider wrote it.
- Device sync (sora-sync) works without a cloud: devices are paired by a QR code, and the channel is Noise_XX. Threats and trust boundaries are detailed in [sync-threat-model.md](../sync-threat-model.md).

## Kill switch

With “Internet only through VPN” on, the service first sets the firewall rules and only then starts the engine, so nothing goes outside the tunnel even during the start. On Linux this is an nftables table, on Windows WFP filters in a separate sublayer. If the engine crashed and could not be restarted, the kill switch stays on until you lift it or disconnect. If the service itself crashed, the rules stay as well, and Sora reconnects once it is running again. A restart of the computer lifts the ordinary kill switch, the strict one outlasts it.

The kill switch closes outgoing traffic. It does not filter incoming connections: that is the job of the system firewall. Loopback, the tunnel interface and the addresses of the VPN servers stay available. The local network is available by default too: printers, Chromecast, network folders and other devices on your LAN keep working. On Linux the rules cover forwarded traffic as well: Docker containers, virtual machines and a shared connection cannot leave past the tunnel either.

**Captive portals (hotel and airport Wi-Fi).** With the kill switch on, the network's sign-in page does not open: DNS requests outside the tunnel are dropped and traffic outside the VPN is blocked, so the portal simply does not load. This is a known limit, not an error: turn off the kill switch (or the connection), sign in on the portal, then turn it on again.

**VPN server addresses in strict mode.** The service looks them up before connecting and hands them to the engine, which does not ask DNS for them itself. If the system DNS does not answer, the service asks Cloudflare, Google and Yandex over DoH and then falls back to the last known addresses.

## Build verification

Sora requires a `SHA256SUMS.minisig` signature made with the pinned team key and the role of the chosen version, then checks the package hashes. The check applies in the installation scripts, the updater and Linux rollback; the privileged helper repeats it on a private snapshot of the files. A replaced package with an unsigned SHA256SUMS is not accepted. The first signed release is 1.1.3; this mechanism does not accept the unsigned 1.1.2. The first installation with one command trusts the HTTPS download of the script: a downloaded program cannot authenticate itself. Details, limits and the transition are in [release signatures](../security/release-signatures.md).

## What Sora does not do

- **No telemetry.** The code has no analytics and sends no statistics to the developers, neither hidden nor optional. This is the position of the project, not a temporary state.
- **The service does not see the contents of your traffic.** It sets up the tunnel and routes, but does not decrypt or record what goes inside the VPN.
- **Network requests of the app: updates and the extension catalog.** On start and every 12 hours (“Check for updates” in the settings, on by default) the app asks `api.github.com` about the latest release: `GET https://api.github.com/repos/levvs-one/sora/releases/latest` with the header `User-Agent: Sora/<version>`. GitHub sees your IP address and the app version, as on any visit to a site. The app also downloads the release files itself, from the addresses of the same release. Subscriptions and their scheduled updates are handled by the service; the app talks to it only over a local socket or pipe. The service sends the subscription provider a device identifier: a hash of the system's identifier with Sora's key, the type and version of the system, and the device model. You can turn it off, see the [section for providers](providers.md#device-identifier-hwid). The app's second request: when you open the extension store, it downloads the catalog and the list of revoked extensions, which are the `extensions/` files of this repository on `raw.githubusercontent.com`, and checks their signature with the Sora team key built into the app. GitHub sees your IP address, as on an ordinary visit to a site.
- **Only local control of the service.** Processes of the active local session get full control over the service (on Linux through polkit with `allow_active=yes` or the `sora` group, on Windows any process of the active session). This is a deliberate boundary: whoever sits at the computer controls the VPN, as with other VPN clients. Remote and inactive sessions are not let in.

Limits worth knowing: your VPN provider's server can technically see where your connections go, so Sora protects the traffic from everyone else but not from the provider; DNS requests go to public resolvers (Cloudflare, Google) by default, see the [guide](routing.md#dns). If you found a vulnerability, the steps are in `SECURITY.md` at the root of the repository.
