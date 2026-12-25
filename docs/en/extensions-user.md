# Extensions

Extensions add panels, themes, routes and ways to bypass blocks. How to write your own is explained [for developers](../extensions-quickstart.md).

## Installing

Open “Extensions”, “Catalog”, choose an extension and press “Install”. Before installing, Sora shows which permissions it asks for.

Sora checks the signatures of the catalog and of the file itself. If the check fails, the extension is not installed.

You can also install an extension from a `.soraext` file or an `https://` link. If it is signed by its author rather than by the Sora team, you see the “Self-signed key” warning first. Install such extensions only if you trust the author.

## Permissions

Every permission has a level: “Normal”, “Sensitive” or “High risk”. The higher it is, the more the extension can see or change. Network access is limited to a list of addresses, which you see before installing.

## Updating and removing

Extensions update by themselves; “Update automatically” turns this off. If a new version needs more permissions, Sora asks first. An update signed with a different author key is not installed. If a new version is worse, the extension page lets you roll back.

Removing an extension erases its settings too. If you do not want to lose them, turn it off instead.

If two extensions change the same thing, such as the theme, Sora shows the conflict and whose change applies.

If a version turns out to be dangerous or broken, the Sora team can revoke it. The extension is then turned off and the app shows a warning.
