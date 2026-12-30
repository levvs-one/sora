# Community protocols

| Protocol | sing-box-lx | Xray | mihomo |
| --- | --- | --- | --- |
| mieru | No | No | Yes, 1.19.32 |
| NaiveProxy HTTPS / QUIC | Yes, 1.14.3-lx.14 | No | No |
| olcrtc | Yes, through olcrtc | Yes, through olcrtc | Yes, through olcrtc |

## mieru

Sora imports [official mieru links](https://github.com/enfein/mieru/blob/v3.38.1/docs/client-install.md): `mierus://user:password@host?profile=Name&port=443&protocol=TCP` and the full protobuf config `mieru://base64`. Both can be pasted when adding a subscription or read from a QR code. The app keeps the base64 case of the full config. HTTPS subscriptions accept plain and base64 lists, and Clash YAML accepts `type: mieru`.

Supported are TCP and UDP, `port` or `port-range`, `username`, `password`, `multiplexing`, `handshake-mode`, `traffic-pattern` and the separate Clash flag for `udp` forwarding. The parameters were checked against the [mihomo 1.19.32 adapter](https://github.com/MetaCubeX/mihomo/blob/v1.19.32/adapter/outbound/mieru.go). `port` and `protocol` pairs in `mierus://` can repeat. Every binding and server of the full config becomes a separate server in Sora; TCP and UDP on one port are not duplicates. Local listener and management settings of the full client config are not imported.

The pinned mihomo adapter uses the standard MTU of 1400. Links with an explicit `mtu=1400` and full profiles with this value are imported; another MTU and the built-in dialer of the official client are not available in the adapter and are rejected. Unknown parameters, wrong ranges, a mismatched number of ports and transports and wrong multiplexing values are rejected. Names and passwords are URL-decoded once. Sora starts no extra mieru process.

## NaiveProxy

Accepted are `naive+https://user:password@host:443/#Name`, `naive+quic://user:password@host:443/#Name` and sing-box JSON with `type: naive`. The credential format follows [v2rayN NaiveFmt](https://github.com/2dust/v2rayN/blob/master/v2rayN/ServiceLib/Handler/Fmt/NaiveFmt.cs), the CRLF headers follow [NaiveProxy USAGE](https://github.com/klzgrad/naiveproxy/blob/master/USAGE.txt). A single pasted link, a QR code and plain or base64 subscriptions all work. The default port is 443. `pass@host` sets only the password, `user:@host` only the name.

Username/password, SNI, QUIC, `extra-headers` and `insecure-concurrency` are kept. JSON uses `extra_headers`, `insecure_concurrency`, `tls.enabled`, `tls.server_name` and `tls.certificate`. Extra headers are kept in the secret storage and masked in logs. Cronet verifies TLS. This outbound does not support `insecure`, an arbitrary ALPN, uTLS, REALITY or TLS fragmentation, and they are rejected. The `padding` link parameter has no counterpart in sing-box and is rejected too; Cronet negotiates the padding of the wire protocol itself. Other advanced sing-box parameters that the Sora plan cannot express are not silently ignored on import.

The [pinned sing-box-lx 1.14.3-lx.14](https://github.com/Leadaxe/sing-box-lx/releases/tag/v1.14.3-lx.14) is used. On Linux amd64/arm64 Cronet is already linked statically with musl. Windows amd64 gets `libcronet.dll` from the same archive, checked by SHA-256 in `engines.lock`; the library is installed next to `sing-box.exe`. The engine and library versions are updated together. Purego builds of sing-box on Linux look for `libcronet.so` next to the executable, in `LD_LIBRARY_PATH`, `/usr/local/lib` and `/usr/lib`; Sora does not pass `LD_LIBRARY_PATH` to the child engine. Windows looks for the DLL next to the executable and in `PATH`. A preliminary check of a real Naive configuration proves that the library loads when engines are detected. Windows 7/386 has no Cronet and does not get this feature.

### Updating Cronet in the packages

The original sing-box 1.14.2 and the shipped fork pin the `cronet-go` bindings at `0d28acc44093` and the platform libraries at `c10c03c318db`. This is checked against the [go.mod of sing-box 1.14.2](https://github.com/SagerNet/sing-box/blob/v1.14.2/go.mod) and the [go.mod of sing-box-lx](https://github.com/Leadaxe/sing-box-lx/blob/v1.14.3-lx.14/go.mod). A matching file name is not enough for compatibility: the loader registers a particular set of Cronet and NaiveProxy symbols. When updating, take the library from the same verified engine archive, then repeat the native check and the cross-protocol tests.

In the pinned Windows package `libcronet.dll` takes 9529344 bytes, SHA-256 `3217c6260fbca5f16072e0b79735742f40109a63bb0ff88fd6b96dd6b54a2928`. The installer already includes every file of the engines folder. Linux needs no extra libraries or package entries: both shipped architectures use a static ELF. This keeps the existing XHTTP and AmneziaWG without a second NaiveProxy binary.

## Engine choice and protection

Auto chooses mihomo for mieru and sing-box with a working Cronet for NaiveProxy. An incompatible manual choice is rejected before the current connection stops. One plan that mixes mieru and NaiveProxy is rejected: no engine supports both. Errors use the existing `core.plan.*` and `core.subscription.*` keys. The protocol and transport are passed in existing protobuf fields, the other parameters stay behind the credential reference in the core.

The firewall guard binaries do not change. mihomo creates mieru traffic, while NaiveProxy and Cronet work inside sing-box. Strict recovery takes into account every port of the mieru range and the real outer transport: TCP/UDP for mieru, TCP for Naive HTTPS and UDP for Naive QUIC. The permissions of other processes are not widened. The policy is limited to 65536 endpoint entries; going over is rejected before the protection is applied.

## Testing the new protocols locally

`core/engine/interop/community-servers.sh <folder>` downloads only the Linux amd64 test servers: the official mita 3.38.1 and Caddy 2.11.7-naive from the releases of the NaiveProxy author. SHA-256 is pinned in the script. They are not part of the app.

```sh
cd core
bash engine/interop/community-servers.sh /tmp/sora-community-servers
SORA_ENGINES_DIR=/path/to/packaged/engines SORA_COMMUNITY_SERVERS_DIR=/tmp/sora-community-servers \
  unshare -Urn bash -c 'ip link set lo up; go test -v ./engine/interop -run TestCommunityServersCarryRealTraffic -count=1'
```

This tests HTTP through real mieru TCP/UDP and Naive HTTPS/QUIC, rejection of wrong passwords and the absence of secrets in logs. The TLS certificate of the test Caddy is created for the test and explicitly trusted by Cronet; certificate checks are not turned off. It tests the proxy path, not packet capture through TUN. Real Windows and Linux arm64 were not run here.

## Other engine builds

The extensions section offers other builds of sing-box, Xray and mihomo. Sora checks the signature of the file, starts the program once and puts it in place of the built-in one. The next connection uses it.

If a build stops running, Sora connects with the built-in engine. Remove the build to go back to the built-in one. On Android there are builds of Xray, each installed as an app of its own.

## olcrtc

The olcrtc program is not part of Sora. The app offers to download it when you choose such a server, or you can install it beforehand in Extensions. Before installing, the service checks the signature of the Sora team. On Android it is a separate app signed with the same key as Sora, and on a [router](openwrt.md) everything happens by itself. Sora Legacy for Windows already has the program inside. There is no olcrtc on the iPhone: iOS forbids downloading programs.

Sora supports client URIs v1 from the [upstream documentation](https://github.com/openlibrecommunity/olcrtc/blob/f3ad8fb7c0d0fa981423f83269526fa94077c23d/docs/uri.md). Paste a single link into the field for adding a subscription or import a QR code. HTTPS subscriptions accept plain and base64 text. The comment after `$` becomes the server name; `##name:` from the [subscription format v1](https://github.com/openlibrecommunity/olcrtc/blob/f3ad8fb7c0d0fa981423f83269526fa94077c23d/docs/sub.md) overrides it.

Supported are Jitsi, Yandex Telemost and WB Stream, and the datachannel, vp8channel, seichannel and videochannel transports. The `<key=value&...>` parameters follow URI v1. Fields may be percent-encoded, and `+` is kept. The old `video-bitrate` and `video-hw` are ignored, as upstream does. Unknown parameters and invalid keys are rejected.

Jitsi needs an HTTPS room URL, including self-hosted instances. datachannel and seichannel do not work with Telemost, and datachannel does not work with WB Stream in guest mode. Sora rejects these combinations before it replaces the current session. Room names and addresses must match the server.

`#name:`, `#refresh:`, `#used:` and `#available:` are read from the subscription metadata. Volumes use decimal kb/mb/gb/tb. The parser accepts an interval from 5 seconds to 365 days; the Sora scheduler caps it at 30 days. A manual interval keeps Sora's usual limits. `##name:` applies only to the previous successfully parsed URI. Colours, icons, the provider's update time, separate node quotas and `##ip:` do not change how Sora looks or routes. The `##ip:` field does not replace the SFU address. A single link is stored as a local subscription with automatic updates off.

### Connection

Auto chooses an installed compatible sing-box, Xray or mihomo. A manual choice is checked before the current connection stops. Every olcrtc outbound in use starts a separate process, at most 32 rooms per session. The main engine connects to a random SOCKS5 port on 127.0.0.1 with a separate random login and password. Readiness is checked through SOCKS5 authentication. The key, room and transport are kept behind a secret reference in the core; no protobuf fields were added.

The system proxy and TUN both work. Upstream olcrtc carries only TCP: TUN does not add UDP, so games and voice calls may not work through this protocol. UDP is not sent directly when olcrtc fails. Other routes you set explicitly are kept.

The configuration is written to `client.yaml` with permissions 0600 in a separate 0700 folder inside the private home of the session. On Windows the files inherit the private DACL of the service folder, like Sora's secret storage. After a stop the process ends and the file is deleted. Upstream can read Linux `/dev/stdin`, but a path common to Linux and Windows is used for uniform cleanup. The process gets only the file path. The key and local passwords are masked in the output.

Errors are passed through the existing `core.engine.*` and `core.plan.*`. The process has a limited restart budget. A failed restart does not count as a recovered connection. In local testing of the upstream datachannel, after the client was killed a new handshake in the same room sometimes timed out. In that case you have to reconnect; leak protection stays on until you disconnect explicitly.

### Network protection

The SFU and ICE choose addresses after entering the room. In strict mode Windows allows dynamic destinations only to the `olcrtc.exe` installed by the service, under its account. On Linux nftables uses the existing boundary of the service's dedicated UID: for an olcrtc session outgoing traffic of this UID is allowed, including the core and its other processes. Traffic of other UIDs stays blocked. So the strict mode of olcrtc on Linux does not limit the service UID to fixed server addresses. The exception is removed when you move to another protocol. On Windows, for strict mode the binary from `SORA_OLCRTC_BIN` must be in the installed engines folder under the name `olcrtc.exe`.

### Build and compatibility

The unmodified [upstream f3ad8fb7c0d0fa981423f83269526fa94077c23d](https://github.com/openlibrecommunity/olcrtc/tree/f3ad8fb7c0d0fa981423f83269526fa94077c23d) is used: OLC2, smux v2, OLVC v5 for video transports. Old encryption formats are not supported. Both ends must use compatible builds. The project is archived, has no releases and uses the WTFPL licence; its README announces end of life and moves development to snolc. Upstream promises no fixes.

`packaging/plugins/olcrtc.sh` checks the SHA-256 of the source archive and builds the plugin for Linux, Windows, macOS, Android and OpenWrt with Go 1.27.3, `-mod=readonly`, `-trimpath`, `CGO_ENABLED=0` and no VCS metadata. Dependencies are checked against the upstream `go.sum` and the standard Go sumdb, including a module from Codeberg. If a source is unavailable, the build fails. A JSON file with the revision and SHA-256 ships next to the binary so that it can be detected without running it: upstream has no version command. The Windows 7 build inside Sora Legacy is made by `packaging/engines/fetch.sh`.

### Repeating the local test

`core/engine/olcrtc/live_test.go` uses real olcrtc and LiveKit. The direct upstream mode `auth.provider: none`, `engine.name: livekit` avoids the external token system and runs a local SFU. This is a test parameter, not an extension of URI v1.

Set `SORA_OLCRTC_BIN` with the JSON manifest next to it, `SORA_ENGINES_DIR`, `SORA_LIVEKIT_BIN`, `SORA_LIVEKIT_CONFIG` and `SORA_LIVEKIT_TOKENS`. The last file has two JWT lines issued by the official `github.com/livekit/protocol/auth` for the server and client identities in one room. The LiveKit configuration uses port 17880 and an IP available in the isolated network. ICE needs an address that is not on loopback, such as a dummy interface with 10.202.0.1/24 in `unshare -Urn`.

```sh
cd core
unshare -Urn bash -c 'ip link set lo up; ip link add olc-test type dummy; ip addr add 10.202.0.1/24 dev olc-test; ip link set olc-test up; go test -v ./engine/olcrtc -run "TestReal|TestLocal" -count=1'
```

This tests HTTP through every main engine and a real local WebRTC, SOCKS authentication, file permissions, the message about a stopped process and removal of the configuration. It does not test external Jitsi, Telemost and WB Stream.
