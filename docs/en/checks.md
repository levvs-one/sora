# Checks and diagnostics

## Leak test

Shows whether anything goes outside the VPN. Connect, open Settings, “DNS”, “Leak test” and press “Run test”.

| Test | What a failure means |
| --- | --- |
| Tunnel connectivity | the VPN is on, but traffic does not pass through the server |
| Tunnel DNS | DNS inside the VPN does not work |
| Direct DNS | a DNS request can go outside the VPN |
| System resolvers | the system may use DNS outside the tunnel |
| IPv6 | IPv6 traffic can go outside the VPN |
| ICMP echo | ping can go outside the VPN |

“Skipped” means that the test does not apply to the current mode. If a row has “Fix”, Sora turns on the kill switch. Run the test again after that.

## Speed

In the “Speed” section the test sites open inside Sora. The result belongs to the path the site itself takes: if a route sends it directly, you measure the speed of your internet provider. Test with and without the VPN to compare.

## Connections

You see which program is connected where, through which server or directly, by which rule and how much was transferred. You can close a connection, copy its address or turn it into a rule. Many connections are easier to view “By process”.

Xray does not report the program, rule and traffic of a single connection, so with it this data is missing.

## Log

The log lives in the memory of the service and disappears when the service restarts.

1. Open Settings, “Advanced”, and set “What to record” to “Everything”.
2. Repeat the action that does not work.
3. Save the log to a file from the “Logs” section.

Passwords, keys and subscription links are always hidden. Site addresses are recorded by default; “Record site addresses” turns this off. Look through the file before you send it.

The formats are LOG, TXT, JSON, JSONL, CSV, XML, ZIP and GZIP. ZIP adds a service report. When you are done, set the level back to “Usual”.

## More on a computer

- **HTTP diagnostics**: requests of the built-in browser in HAR format, without response contents and cookies.
- **Packet capture**: 10 seconds of the Sora adapter's traffic in PCAPNG format. Needs TUN mode.
- **Windows events**: records of the Sora service for the last day.
