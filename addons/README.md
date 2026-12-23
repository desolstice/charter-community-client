# Community addon catalog

Addons for the unofficial Charter community client. Unofficial community-made client, not affiliated with the game's developers.

The client reads `index.json` from this folder (Settings > Interface > Addons > Available), shows what is listed and downloads an addon only when the player presses Download. A downloaded addon lands in the player's local `addons` folder, switched Off, and runs under the same limits as every addon.

| Folder or file | What it is |
|---|---|
| `index.json` | The catalog: one entry per addon with name, version, description, permissions, size, SHA-256 and the download path. |
| `zips/<id>-<version>.zip` | What the client downloads. The client checks size and SHA-256 against `index.json` before it opens the zip. |
| `<id>/` | The addon's source files, for reading. The zip contains the same files. |

Addons in the catalog:

| Addon | Version | About |
|---|---|---|
| [Damage Meter (Recount style)](recount/README.md) | 1.0.0 | An independent Recount-style group damage meter written for this client against the Charter addon API. |

Publishing is done by a script (`tools/publish-addon` in the maintainer's repository), not by hand: it validates the addon, builds the zip, writes the index and refuses to publish anything that looks like private data. Zips of published versions never change; a new version is a new zip.
