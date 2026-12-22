# Charter addon API contract

> **Unofficial community-made client, not affiliated with the game's developers.**
>
> Client version 0.1.12-alpha. API contract 1.1.0. Generated: 2026-12-22.

Contract version: 1.1.0

This is the public, versioned description of what a Lua addon may call in the Charter community client. It is derived from the references [API.md](API.md) and [widgets.md](widgets.md) and is the document an addon author can rely on. **This is an unofficial community-made client. It is not affiliated with, endorsed by or supported by the game's developers.**

The client reports the contract through `GetAPIVersion()` as `major, minor` (currently `1, 1`). An addon catalog entry carries the same value as `contractVersion` as `major.minor.patch`, and every catalogued addon states the lowest version it needs as `apiVersion`.

## Stability promises

- **Same major version: nothing is removed or changed in a breaking way.** A function, event, argument order, return value, widget method or limit that works in 1.x keeps working in every later 1.y.z, with one exception: limits may be made stricter only to fix a security or stability problem, and such a change is announced in the release notes.
- **Minor versions add.** New functions, events, event arguments (added at the end), widget types and methods, new permission names. Code written for 1.1 runs on 1.2. Test for a new feature with `if SomeNewFunction then ... end` or `GetAPIVersion()`, not by the client version.
- **Patch versions are documentation and bug fixes only.**
- A new **major** version (2.0) may break things. Addons declare `apiVersion`; the client refuses to offer an addon whose `apiVersion` is newer than the client's contract, and the index may mark old addons with `maxClient`.
- The sandbox rules (what an addon can not do, see below) only ever get tighter, never looser, within a major version. Any new data an addon can read is added in a minor version and is listed in the release notes.

## Deprecation policy

1. A function or event to be removed is marked **deprecated** in this document and in the release notes of a minor release. It keeps working.
2. It keeps working for at least **two further minor releases and 90 days**, whichever is longer.
3. Removal happens only in the next major version. A deprecated name never changes meaning.
4. If a security problem forces an earlier change, the release notes say so and the addon index may be updated to hide affected addon versions (`maxClient`).

## What is NOT exposed

By design, and not to be requested as feature work:

- **No server messages.** No function sends chat, whispers, commands or any other message to the server. A line starting with an addon slash command is handled locally and is never sent. `ReportToChatBox(text)` only fills the player's chat box; the player has to press Enter.
- **No gameplay automation.** Nothing moves the character, targets, casts, uses items, trades, loots, accepts or answers dialogs, presses keys, or clicks the game's own buttons. `Button:Click()` only runs your own frame's handler.
- **No network, files, clipboard, processes, reflection or C# objects.** The only file an addon owns is its saved variables.
- **No identity data.** No account, character or entity ids, tokens, device ids, positions of other units. `UnitGUID` is a random per-session value.
- **No private chat.** No reading chat, whispers, friends or other players' inventories. Edit boxes can read only their own text.
- **No drawing above the game's windows, dialogs, login or loading screens.**
- No `io`, `os`, `debug`, `package`, `require`, `load`, `loadstring`, `dofile`, `loadfile`.
- No overheal, dispels, threat or deaths in the combat data (the server does not provide them). Interrupts arrive as a `"miss"` with the interrupted flag (4096).

## The contract

The complete function-by-function reference is kept in two files that are part of this contract. They are published next to this one:

- **Core API** (Lua environment, events, core functions, slash commands, timers, local message bus, game data, `ReportToChatBox`, saved variables, combat data, safety limits, `.toc` format): [../API.md](API.md)
- **Widgets** (`CreateFrame` and every frame, texture, font string, button, status bar, slider, scroll frame, edit box and tooltip method): [../widgets.md](widgets.md)

Where the reference documents and this contract disagree, the version number above decides: the reference documents describe the version in the heading of `API.md`.

### Summary of the 1.1 surface

| Area | Names |
|---|---|
| Events | `ADDON_LOADED PLAYER_LOGIN PLAYER_ENTERING_WORLD ZONE_CHANGED PLAYER_TARGET_CHANGED GROUP_ROSTER_UPDATE PLAYER_REGEN_DISABLED PLAYER_REGEN_ENABLED UNIT_HEALTH COMBAT_EVENT COMBAT_FIGHT_START COMBAT_FIGHT_END` |
| Core | `GetTime GetServerTime GetAPIVersion CreateFrame UIParent print FormatNumber AbbreviateNumber SecondsToTime InCombat IsAddonLoaded` |
| Slash commands | `SLASH_NAME1..4`, `SlashCmdList[NAME]` |
| Timers | `C_Timer.After C_Timer.NewTicker ticker:Cancel ticker:IsCancelled` |
| Local bus | `RegisterAddonMessage UnregisterAddonMessage SendAddonMessage ExportAPI ImportAPI` |
| Units (read only) | `UnitExists UnitName UnitClass UnitLevel UnitHealth UnitHealthMax UnitPower UnitPowerMax UnitIsDead UnitIsPlayer UnitIsFriend UnitAffectingCombat UnitGUID UnitIsUnit GetNumGroupMembers IsInGroup IsInRaid` |
| World data | `GetZoneText GetSubZoneText GetAbilityInfo GetItemInfo GetClassInfo RAID_CLASS_COLORS` |
| Combat (read only) | `CombatGetUnitInfo CombatGetState CombatGetFightId CombatDroppedCount CombatGetScope` |
| Chat box | `ReportToChatBox` (fills the box, never sends) |
| Widgets | `Frame Button CheckButton StatusBar ScrollFrame EditBox Slider GameTooltip`, textures, font strings |
| Saved variables | `## SavedVariables`, `## SavedVariablesPerCharacter` in the `.toc` |

`COMBAT_EVENT` `flags` is a bit mask: 1 source is you, 2 source is a group member, 4 source is a pet, 8 destination is you, 16 destination is a group member, 32 destination is a pet, 64 third-party (unverified), 128 nearby, 256 dodge, 512 parry, 1024 resist, 2048 other miss, 4096 interrupted (a cast was interrupted by the source; set instead of 2048, on a `"miss"`). The full definition is in `API.md`.

Combat events between other players are **unverified** against the live server (see "Combat data" in `API.md`); events that involve you are expected to be reliable.

## Limits that are part of the contract

Per call 5 ms (250 ms for file loading), 2 ms per frame for all addons together, memory per call 64 MB, 64 files per addon in the `.toc`, 96 KB per `.lua` file, 4 MB per addon, 512 frames per addon, 64 timers per addon, 100 bus messages per second. Exceeding the time or memory limits disables the addon for the session. The exact numbers are in `API.md`; they can only get stricter for security reasons (see stability promises).

## Permissions (informational)

The index and `addon.json` list `permissions` so a player can see before downloading which areas an addon touches. They do not grant anything: the sandbox is identical for all addons.

| Permission | Means the code uses |
|---|---|
| `ui` | frames, textures, font strings, widgets |
| `combat` | `COMBAT_*` events and the `Combat*` functions |
| `party` | group functions and `party1..4` tokens |
| `unit` | `Unit*` functions for the player, target or pet |
| `zone` | zone functions and events |
| `data` | `GetAbilityInfo`, `GetItemInfo`, `GetClassInfo`, `RAID_CLASS_COLORS` |
| `chat-box` | `ReportToChatBox` |
| `bus` | the addon message bus, `ExportAPI` / `ImportAPI` |
| `timers` | `C_Timer` |
| `saved-variables` | saved variables |

A catalog review refuses an addon whose code uses `combat`, `chat-box`, `bus`, `timers` or saved variables without declaring them.

## Changes to this contract

| Version | Change |
|---|---|
| 1.1.0 | Combat data (`COMBAT_*`, `Combat*`), `ReportToChatBox`, `RegisterAddonMessage` / `ExportAPI` additions as documented in `API.md` 1.1. First public contract. |
| 1.1.0 (documentation) | `COMBAT_EVENT` flag 4096 (interrupted) added to the 1.1 surface before any public release; no version bump. |
