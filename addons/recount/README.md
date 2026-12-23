# Damage Meter (Recount style)

A group damage and healing meter for the Charter community client, written entirely in Lua against the public addon API. It is also the reference example addon: a real, complete addon of about 3,500 lines that shows how to build windows, bars, tooltips, menus, charts, saved settings and slash commands without any special access.

It is an independent addon written for this client. It is not the World of Warcraft addon of the same style and not affiliated with it.

> Unofficial community-made client, not affiliated with the game's developers.

## Install

Client releases up to 0.1.12-alpha ship this meter inside the client and do not list it in the catalog. In newer releases: open Settings > Interface > Addons, choose the **Available** tab and press **Download** next to *Damage Meter (Recount style)*. It lands in your local `addons` folder, installed **Off**. Turn it **On** in the **Installed** tab. It then replaces the built-in damage meter window; turning it Off brings the built-in one back.

By hand: copy the `recount` folder (the files next to this README) into your `addons` folder so that you have `addons\recount\recount.toc`, then press Reload addons in the Addons window or type `/reload`.

What it does: damage, DPS, healing, HPS, damage taken, healing received, absorbs, interrupts and deaths per fight; ranked, class-coloured bars; ability and target breakdowns with a pie chart; an activity graph; a death log; Current, Last and Overall fights. Typing `/recount` toggles the window; any other word after `/recount` prints the list of commands. It only reads what the game shows about you and your party. It never sends anything and never plays for you. Not available because the game gives no data for it: overhealing, dispels, threat.

## Files

| File | What it is |
|---|---|
| `recount.toc` | The manifest. Name, version, the saved variable `RecountDB`, the permissions line `X-Capabilities`, the interface component it replaces (`Replaces: damagemeter`) and the load order of the Lua files. |
| `core.lua` | The data model. Fights and the overall set, actors, categories, per-ability and per-target records, pets, absorbs, deaths. No frames. After warm-up an event allocates nothing: records are pooled. |
| `ui.lua` | The main window and everything built from the widget API: title bar with tooltips, mode and fight menus, ranked bars, the breakdown window with its pie chart, the report dialog, the configuration window, scaling, locking and the resize grip. |
| `windows.lua` | The smaller windows: the death log, the graph window and the live 10 second graph. |
| `main.lua` | The glue. Registers the combat events, drives the death poll, defines the slash commands and registers the main window as the replacement of the built-in `damagemeter` interface component. |
| `addon.json` | Catalog metadata used by the publishing script (licence, API version, permissions, changelog). The game does not read it. |

Load order is the order of the lines in the `.toc`: `core.lua`, `ui.lua`, `windows.lua`, `main.lua`. All files share one private Lua environment, so `core.lua` creates the global table `Recount` and the others add to it.

## How it uses the API

Read these pages next to the code: the API reference and widget reference in the public documentation.

- **Manifest** (`recount.toc`): `## Title`, `## Notes`, `## Version`, `## Interface: 1`, `## SavedVariables: RecountDB`, `## X-Capabilities: input.read, ui.chart` (informational: lists what the Addons window shows to the player), `## Replaces: damagemeter`, `## DefaultState: DISABLED` (a downloaded addon starts Off).
- **Saved variables**: `RecountDB` is a plain table created at load time (`core.lua`) when missing and filled with defaults. The host saves it at logout, on `/reload` and every 30 seconds.
- **Events** (`main.lua`): `COMBAT_EVENT` (one event per hit, heal, miss or absorb involving you or your group), `COMBAT_FIGHT_START`, `COMBAT_FIGHT_END` and `PLAYER_LOGIN`. A frame is created with `CreateFrame`, events are registered with `RegisterEvent` and handled in `SetScript("OnEvent", ...)`.
- **Timers and updates**: an `OnUpdate` script with `SetUpdateRate(0.25)` polls for deaths four times a second; the window refresh is throttled and only redraws when the data changed.
- **Widgets** (`ui.lua`, `windows.lua`): frames, textures, font strings, status bars, buttons, scroll through the mouse wheel, drag handles, a resize grip, and the host's pie chart widget (`ui.chart`).
- **Tooltips**: `GameTooltip:SetOwner`, `SetText`, `AddLine` and `Show` on `OnEnter`, `Hide` on `OnLeave`. Tooltip placement near the screen edges is handled by the host.
- **Slash commands**: `SLASH_RECOUNT1 = "/recount"`, `SLASH_RECOUNT2 = "/rc"` and `SlashCmdList["RECOUNT"]`.
- **Game data** (read only): `CombatGetState`, `CombatGetUnitInfo` (names, classes, group membership, pets), `GetNumGroupMembers` and `GetTime`.
- **Replacing an interface part**: the main window is registered with `Charter.UI.RegisterComponent("damagemeter", { frame = ..., contract = 1 })` followed by `comp:Ready()`. A client without that function skips the block and the window simply stays an ordinary addon window.

## Safety

Third-party code runs at your own risk, as the Addons window says. This addon uses no file, network, clipboard or credential access (none exists for addons). It stays inside the limits every addon has: small time slices per frame, memory caps and an automatic stop after repeated errors. It has no automation: it does not target, move, cast or chat. The old "report to chat" button was removed on purpose.

## Change it

Copy the folder under another name (the folder name and the `.toc` file name must be identical), edit and press `/reload`. The licence is MIT: reuse anything. The public documentation has the full API.
