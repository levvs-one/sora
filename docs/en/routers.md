# Sora on a router

On a router, Sora takes the whole home network through the VPN: the TV, the console, your guests' phones. Nothing has to be installed on the devices themselves.

| Router | What to install |
| --- | --- |
| OpenWrt 22.03 and newer | [a package](#openwrt), set up in LuCI |
| Keenetic, Netcraze | [a package for Entware](#keenetic-and-netcraze) |
| ASUS with Asuswrt-Merlin | [a package for Entware](#asus-with-asuswrt-merlin) |
| MikroTik with RouterOS 7 | [a container](#mikrotik) |

You need an x86-64, ARM64, ARMv7 or MIPS processor, 256 MB of RAM and 100 MB of free storage. If the router has little storage of its own, a USB drive will do. MikroTik routers with MIPS run no containers.

Everything but MIPS and ARM was tested in virtual machines: OpenWrt 22.03, 23.05, 24.10 and 25.12, RouterOS 7.25.3, and for Keenetic and ASUS their network rules with Entware. Sora has not been tried on real routers yet.

## OpenWrt

An ordinary router with 16 MB of flash needs a USB drive with [extroot](https://openwrt.org/docs/guide-user/additional-software/extroot_configuration). Connect to the router over SSH and run:

```sh
wget -O /tmp/sora.sh https://github.com/levvs-one/sora/releases/latest/download/sora-router.sh && sh /tmp/sora.sh
```

The script finds out the processor, downloads the package, checks its hash and installs it with its dependencies. Open the router's page, then Services, Sora.

## Keenetic and Netcraze

1. Install Entware on a USB drive. The knowledge bases of [Keenetic](https://support.keenetic.com/) and [Netcraze](https://support.netcraze.ru/) have instructions for each model: look for the Entware repository on a USB drive.
2. On the router's page of updates and components, add "IPv6 Protocol", "Open Package System Support" and "Netfilter Subsystem Kernel Modules".
3. Connect to Entware over SSH and run:

```sh
opkg update && opkg install curl ca-bundle && curl -fLo /opt/tmp/sora.sh https://github.com/levvs-one/sora/releases/latest/download/sora-router.sh && sh /opt/tmp/sora.sh
```

The script prints the address of Sora's page, usually `http://192.168.1.1:5340`. Choose a password for it on the first visit.

## ASUS with Asuswrt-Merlin

1. On the router's page, Administration, System, turn on "Enable JFFS custom scripts and configs" and SSH.
2. Connect over SSH, run `amtm` and install Entware on a USB drive.
3. Run the same command as for Keenetic and open the address the script prints.

## MikroTik

You need RouterOS 7.25 or newer, an ARM64, ARMv7 or x86-64 processor, and an external disk if the router has little storage.

Install the `container` package from the [MikroTik site](https://mikrotik.com/download) and allow containers. RouterOS asks to confirm this with the button on the case or by switching the power off:

```
/system/device-mode/update container=yes
```

Download the `sora-mikrotik` file for your processor from the [releases page](https://github.com/levvs-one/sora/releases/latest), put it on the router as `sora.tar` and run:

```
/interface/veth/add name=sora address=172.31.53.2/24 gateway=172.31.53.1
/ip/address/add address=172.31.53.1/24 interface=sora
/container/mounts/add list=sora src=/sora/data dst=/data
/container/add file=sora.tar interface=sora root-dir=/sora/root mountlists=sora dns=9.9.9.9 start-on-boot=yes logging=yes name=sora
/container/start [find name=sora]
```

Then send the home network through Sora. Here `bridge` is its interface and `ether1` is the provider:

```
/routing/table/add name=sora fib
/ip/route/add gateway=172.31.53.2 routing-table=sora check-gateway=ping
/routing/rule/add action=lookup table=main min-prefix=0
/routing/rule/add interface=bridge action=lookup table=sora
/ip/dhcp-client/set [find interface=ether1] use-peer-dns=no
/ip/dns/set servers=1.1.1.1 allow-remote-requests=yes
/ip/route/add dst-address=1.1.1.1/32 gateway=172.31.53.2 check-gateway=ping
```

Sora's page opens at `http://172.31.53.2:5340`. If you stop the container, the internet goes past it. Which devices use the VPN is up to `/routing/rule`: put `src-address` there in place of `interface=bridge`.

## Settings

Paste a subscription or server link and press "Connect". The rest is on one page:

| Row | What it does |
| --- | --- |
| Server | the fastest one or the one you choose, with the latency of each |
| Through the VPN | the whole internet, all but the sites of a country, or only what you choose: sites blocked in Russia, services from the list and your own sites |
| Devices | which devices use the VPN and what to do with new ones |
| Block ads | ad domains open on none of the devices |
| No internet without the VPN | without a connection to the server the network has no internet |
| More | IPv6, the router's networks, such as the guest one, the log and the password of the page |

The router's page and the devices at home stay reachable at all times, with "No internet without the VPN" on as well.

With "Only chosen", devices have to ask the router for the addresses of sites. A browser with secure DNS of its own asks past the router, and the chosen sites open in it past the VPN. Turn off "Secure DNS" there, or turn on "DNS only through the router" under "More": the router then hides other DNS servers. A browser where secure DNS was chosen by hand opens no sites without it.

## Updating

Run the installation command again, the settings stay. On MikroTik stop and remove the container, put the new `sora.tar` in place and repeat `/container/add` and `/container/start`: the settings live apart, in `/sora/data`.

## If something does not work

OpenWrt:

```sh
sora-router status   # the state and the reason of the last error
sora-router log      # the log
```

Keenetic and ASUS:

```sh
/opt/etc/init.d/S99sora status
/opt/etc/init.d/S99sora log
/opt/etc/init.d/S99sora forget-password   # if you forgot the password of the page
```

olcRTC servers take no part in the choice of the fastest one. Choose such a server by hand, and the router downloads a separate program for it once.

## Removal

```sh
apk del sora       # OpenWrt 25.12
opkg remove sora   # OpenWrt up to 24.10, Keenetic and ASUS
```

The firewall rules and routes of Sora go with it. On OpenWrt the settings stay in `/etc/config/sora`.
