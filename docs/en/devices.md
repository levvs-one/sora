# Several devices and backup

| | Sync | Backup |
| --- | --- | --- |
| What for | the same subscriptions on your devices | moving and restoring |
| Subscriptions and settings | yes | yes |
| Servers added by hand | no | yes |
| Both devices needed at once | yes, on one network | no |

## Sync

Data goes between the devices directly and encrypted, without a server or an account.

1. Connect both devices to the same Wi-Fi network, not a guest one.
2. On both, open Settings, “Device sync”.
3. Press “Show my code” on the first and “Scan a code” on the second. The code lives for 5 minutes. On a computer without a camera you can copy and paste it.
4. To exchange changes later, press “Sync now” next to the device.

The device that scans receives the settings of the other one.

Subscriptions are merged. If you changed rules, settings, profiles or chains on both devices, the newer version stays, so the clocks of the devices must be right. Deleting a subscription does not carry over to the other device.

If a device is lost, press “Revoke” next to it, and it can no longer sync. The subscriptions already on it stay there, so ask your provider for a new link.

### The devices do not see each other

- Keep the sync screen open on both.
- On Windows the network must be private: Settings, Network & internet, the network's properties.
- The router may have client isolation turned on. Turn it off.

How the exchange is protected is described in the [threat model](../sync-threat-model.md).

## Backup

Settings, “Save backup”. Choose a password of at least 8 characters. Without it the copy cannot be opened, and the password cannot be recovered.

The `.sorabackup` file contains subscriptions with their links, your own servers with their keys and the app settings. All of it is encrypted with the password.

To get the data back, press “Restore from backup”, choose the file and enter the password. Sora first shows what will be replaced. Current data is replaced, not added to. An older Sora cannot open a copy made by a newer version.
