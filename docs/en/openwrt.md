# Sora on an OpenWrt router

On a router, Sora takes the whole home network through the VPN: the TV, the console, your guests' phones. Nothing has to be installed on the devices themselves.

## What you need

- OpenWrt 24.10 or 25.12.
- An x86-64, ARM64, ARMv7 or little-endian MIPS (`mipsel`) processor.
- 100 MB of free storage. An ordinary router with 16 MB of flash needs a USB drive with [extroot](https://openwrt.org/docs/guide-user/additional-software/extroot_configuration).
- 256 MB of RAM.

Tested on OpenWrt 24.10.8 and 25.12.7 for x86-64 in a virtual machine. The ARM and MIPS packages are built but have not been tried on real routers yet.

## Installation

Connect to the router over SSH and run:

```sh
wget -O /tmp/sora.sh https://github.com/levvs-one/sora/releases/latest/download/sora-openwrt.sh && sh /tmp/sora.sh
```

The script finds out the processor, downloads the package, checks its hash and installs it with its dependencies. The same command updates Sora and keeps the settings.

## Settings

Open the router's page, then Services, Sora.

| Field | What it does |
| --- | --- |
| On | turns the VPN on for the whole network; it comes back by itself after a restart of the router |
| Subscriptions and servers | a subscription link or a link of one server, as many as you like |
| Server | the fastest one, or the one you choose |
| Direct sites | sites of the chosen country open without the VPN |
| Block ads | ad domains open on none of the devices |
| Kill switch | without a connection to the server the network has no internet |
| IPv6 | takes IPv6 through the VPN too |

The router's page and the devices at home stay reachable at all times, with the kill switch on as well.

The same from the console:

```sh
uci set sora.main.enabled=1
uci add_list sora.main.link='https://example.com/subscription'
uci commit sora
reload_config
```

## If something does not work

```sh
sora-router status   # the state and the reason of the last error
sora-router probe    # latency of every server, ms
logread -e sora      # the log
```

olcRTC servers take no part in the choice of the fastest one. Choose such a server by hand, and the router downloads a separate program for it once.

## Removal

```sh
apk del sora       # OpenWrt 25.12
opkg remove sora   # OpenWrt 24.10
```

The firewall rules and routes of Sora go with it. The settings stay in `/etc/config/sora`.
