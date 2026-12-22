# Charter addon API (version 1.1)

> **Unofficial community-made client, not affiliated with the game's developers.**
>
> Client version 0.1.12-alpha. API contract 1.1.0. Generated: 2026-12-22.

This is the reference for what a Lua addon can call. Widget (frame, texture, font string, button, status bar ...) methods are in [widgets.md](widgets.md); this file does not repeat them.

## Read this first

- **Addons are third-party code, run at the player's own risk.** An addon is a program somebody else wrote. The client limits it (see "Safety model" below), but you should only install addons you trust.
- **The API reads and displays. It does not play the game for you.** There is no function that sends a chat message or any other message to the server, moves the character, targets, casts, uses items, trades, loots, accepts or answers dialogs, presses keys or clicks buttons for the player. The one exception is an addon that replaces a built-in window: it may ask for the same few actions that window offers, only from a real click or key of the player on its own control, one action per click, through `Charter.UI.Do` (see "Protected actions" below). Nothing in this API may be used or extended to automate gameplay, and addons that try to work around that are not welcome.
- **This is an unofficial, community-made client. It is not affiliated with, endorsed by or supported by the game's developers.** Do not ask them for help with addons.

## The Lua environment

Each addon runs in its **own** Lua state (Lua 5.2 semantics, Lua-CSharp). Globals are private to the addon; nothing is shared with other addons except through the message bus and `ExportAPI`/`ImportAPI` below.

Available standard names: `assert bit32 collectgarbage("count") coroutine error getmetatable ipairs math next pairs pcall print rawequal rawget rawlen rawset select setmetatable string table tonumber tostring type unpack xpcall _G _VERSION`.
`print(...)` writes to the addon log (Unity console / Addons window log), never to chat; it is rate limited (20 lines per second, burst 50, the rest is dropped with one note). `math.random` / `math.randomseed` are the sandbox's own (no state is visible as a global). There is no `io`, `os`, `debug`, `package`, `require`, `load`, `loadstring`, `dofile`, `loadfile`, network, file, clipboard or process access. `string.rep`, `string.format`, patterns, `table.concat`, `unpack` are size- and time-limited (a result is at most 1,048,576 characters); `table.sort` refuses tables above 100,000 elements; `rawget`/`rawset`/`select` raise normal Lua errors for odd arguments.

Files of an addon are listed in its `.toc` and run in that order, once, when the addon loads (one addon is loaded per frame).

## Events

Register on a frame: `f:RegisterEvent("NAME")`, `f:SetScript("OnEvent", function(self, event, ...) end)`, `f:UnregisterEvent("NAME")`, `f:UnregisterAllEvents()`, `f:IsEventRegistered("NAME")`. Names are upper case; an unknown name is a Lua error.

| Event | Arguments after `self, event` | Fires when |
|---|---|---|
| `ADDON_LOADED` | `addonName` | all files of THAT addon have run (only its own addon receives it) |
| `PLAYER_LOGIN` | none | the player is in the world and every addon has loaded (once per session, again after `/reload`) |
| `PLAYER_ENTERING_WORLD` | none | right after `PLAYER_LOGIN` |
| `ZONE_CHANGED` | `zoneName` | the player changed zone |
| `PLAYER_TARGET_CHANGED` | none | the target changed (read it with `UnitName("target")`) |
| `GROUP_ROSTER_UPDATE` | none | the party changed |
| `PLAYER_REGEN_DISABLED` | none | combat started |
| `PLAYER_REGEN_ENABLED` | none | combat ended (about 6 seconds after the last hit that involved you) |
| `UNIT_HEALTH` | `unitToken` | the health of `player` or `target` changed (at most 10 per second per unit; the last change is never lost) |

Events are queued and delivered from the UI tick. Per frame all addon Lua shares a time budget (2 ms by default); what does not fit is delivered next frame.
`OnUpdate` is `f:SetScript("OnUpdate", function(self, elapsed) end)`; it runs at most every 33 ms and never for hidden frames; slow it down with `f:SetUpdateRate(seconds)`.

## Core functions

| Function | Description |
|---|---|
| `GetTime()` | seconds since the client started (fractional), same clock for every addon |
| `GetServerTime()` | whole seconds since 1970 (UTC) as the game knows them |
| `GetAPIVersion()` | `major, minor` (currently `1, 1`). Minor additions stay compatible |
| `CreateFrame(type, name, parent)` and all frame methods | see [widgets.md](widgets.md) |
| `UIParent` | the full-screen root frame |

## Slash commands

```lua
SLASH_HELLO1 = "/hello"        -- up to 4 aliases: SLASH_HELLO2 = "/hi"
SlashCmdList["HELLO"] = function(msg) print("hello", msg) end
```

- Names are `/` plus 1 to 19 letters or digits (not case sensitive). Anything else is ignored and logged once.
- The text typed after the command is passed as `msg` (trimmed, at most 1024 characters).
- The chat input hands every line to the addon router first. If the line starts with a registered slash word, the addon handles it and **the line is never sent to the server or shown in chat**. Every other line, including unknown `/commands`, goes on exactly as before.
- Built-in and server commands always win. The reserved list (`SlashCommands.ReservedWords`) holds every chat channel, whisper (`/whisper /tell /msg /pm /r /reply`; note `/w` is the client's own **World channel**, short for `/world`, not a whisper), group, guild, friend/ignore, trade, duel, mail, movement, pet and emote word the client or server handles, plus the host's `/reload`, `/addons`, so an addon can never read or swallow a chat line or a whisper. If two addons register the same word, the one loaded first wins.
- At most 16 commands per addon are looked at. The handler is queued and runs on the next UI tick under the frame budget (at most 16 queued at once). A handler that errors counts toward the addon's error limit like any callback.
- Host commands: `/reload` (also `/reloadui`) saves variables and reloads every addon; `/addons` opens the Addons window.

## Timers

| Function | Description |
|---|---|
| `C_Timer.After(seconds, fn)` | calls `fn()` once |
| `C_Timer.NewTicker(seconds, fn, iterations)` | calls `fn(ticker)` every `seconds`; `iterations` nil = forever; returns the ticker |
| `ticker:Cancel()` | stop it (safe to call inside its own callback or twice) |
| `ticker:IsCancelled()` | true after `Cancel()` or after the last iteration |

Limits: interval 0.05 s to 24 h (smaller values become 0.05), 64 live timers per addon (the 65th is a Lua error), iterations up to 1,000,000. A ticker fires at most once per frame, with no catch-up bursts after a stall. Timers run on the UI tick under the frame budget, in due-time order, and stop when the addon is disabled, errors out or is reloaded.

## Local message bus

Between addons loaded in this client only. Nothing here touches the network.

| Function | Description |
|---|---|
| `RegisterAddonMessage(prefix, fn)` | `fn(prefix, payload, senderAddonId)` is called for messages with that prefix (16 prefixes per addon, re-registering replaces) |
| `UnregisterAddonMessage(prefix)` | |
| `ok [, reason] = SendAddonMessage(prefix, payload)` | queues the message; the sender does not receive its own. `ok` is false with a reason when rate limited, too large or the queue is full |
| `IsAddonLoaded(id)` | true when that addon (or the caller) is loaded |

Prefix: 1 to 16 of `A-Z a-z 0-9 _ -`. Payload: string (up to 4096 characters), number, boolean, or a table of those (depth 3, 256 values; functions inside are dropped). **Every receiver gets its own copy**; tables are never shared. 100 sends per second per addon, 256 queued messages in total. Messages are delivered on the next ticks under the frame budget.

### Sharing functions: ExportAPI / ImportAPI

```lua
-- in addon "Lib"
ExportAPI({ Add = function(a, b) return a + b end, Version = 3 })
-- in addon "User" (list Lib under ## OptionalDeps so it loads first)
local lib = ImportAPI("Lib")        -- nil when Lib is not loaded or exports nothing
if lib then print(lib.Add(2, 3), lib.Version) end
```

- Each addon has one export (calling `ExportAPI` again replaces it, up to 64 entries). Plain values are copied at export time; functions are called through the host.
- A call copies the arguments (at most 8, no functions), runs the exporting addon's function in ITS state under its own time budget, and copies back at most 4 results (functions come back as nil). Errors in the exported function are charged to the exporting addon; the caller gets a plain error.
- The imported table is read-only (writes raise an error) and cannot be enumerated with `pairs`. Calls nested through three exports deep stop with an error.

## Game data (read-only)

Data is what the default UI already shows. Every returned string is a copy, control characters are removed, names are cut at 64 characters; numbers are finite. Wrong argument types return nil/0/false instead of an error.

Unit tokens: `"player"`, `"target"`, `"pet"`, `"party1"` to `"party4"` (the other party members, in roster order), `"raid1"` to `"raid40"` (reserved: the game has no raids yet, so they never exist). Not case sensitive.

| Function | Returns |
|---|---|
| `UnitExists(unit)` | boolean |
| `UnitName(unit)` | name or nil |
| `UnitClass(unit)` | `className, classId` (for example `"Mage", "mage"`) or nil |
| `UnitLevel(unit)` | number (0 when unknown) |
| `UnitHealth(unit)`, `UnitHealthMax(unit)` | numbers (0 when unknown) |
| `UnitPower(unit)`, `UnitPowerMax(unit)` | the class resource (mana, rage, ...) shown on the frame; 0 when not shown |
| `UnitIsDead(unit)`, `UnitIsPlayer(unit)`, `UnitIsFriend(unit)`, `UnitAffectingCombat(unit)` | booleans |
| `UnitGUID(unit)` | an opaque string such as `"Unit-1f3a..."`, stable for one unit during this session and different next session. It is derived with a random per-session salt: it is not an entity id, character id or account id and cannot be turned into one |
| `UnitIsUnit(a, b)` | boolean |
| `GetNumGroupMembers()` | 0 when alone, otherwise the party size including you |
| `IsInGroup()`, `IsInRaid()` | booleans |
| `GetZoneText()`, `GetSubZoneText()` | strings (empty when unknown) |
| `InCombat()` | boolean |
| `GetAbilityInfo(id)` | `name, iconKey, school` or nil. `id` is the game's own string id (`"fireball"`); a whole number is converted to its text |
| `GetItemInfo(id)` | `name, iconKey, quality, itemType` or nil. Quality 0 poor, 1 common, 2 uncommon, 3 rare, 4 epic, 5 legendary |
| `GetClassInfo(idOrIndex)` | `name, r, g, b, id` or nil (index starts at 1) |
| `RAID_CLASS_COLORS` | table: class id to `{ r=, g=, b=, colorStr="ffrrggbb" }`, the game's own class colours. Your own copy: editing it affects only your addon |

Locale-free helpers (the same output on every PC): `FormatNumber(n)` gives `1,234,567`; `AbbreviateNumber(n)` gives `999`, `1.2K`, `15.5K`, `2.5M`, `3.2B`; `SecondsToTime(s)` gives `1:05` or `1:02:05`.

Deliberately not available: chat or whispers, friends, other players' inventories, positions of other units, account or character ids, tokens, device ids, files, the network.

## Report text into the chat box

`ok = ReportToChatBox(text)` puts `text` into the local player's chat input box and focuses it. **It never sends anything**: the player reads it and presses Enter (or clears it). Control characters are removed, leading `/`, `\` and spaces are dropped (an addon cannot prepare a command), and the text is cut to 200 characters. Returns false when the text is empty or not a string, or when no chat box is available. It only works inside a script the PLAYER caused (a real click on one of your buttons, or a slash command of yours) and at most once per second per addon; from `OnUpdate`, timers or events it returns false. It is the only way an addon touches the chat box, and it only writes the text of the box, it cannot read it.

## Saved variables

Names in `## SavedVariables: A, B` become globals before your first file runs (nil when never saved) and are saved on `/reload`, zone change (at most every 30 s) and quit, as JSON next to your addon's name in the client's `AddonData` folder. Values: booleans, numbers, strings and tables of those, depth up to 12, 2 MB per addon; a cyclic or oversized table is refused and an error is logged.

## Safety model

- One Lua state per addon; no access to files, network, processes, clipboard, reflection or C# objects.
- Every call into Lua has a wall-clock limit (5 ms per callback, 250 ms per file load) and a memory limit (at most 64 MB of allocation per call, checked every 100 VM instructions and after every string-building library call, and at most 64 MB per 2 seconds per addon, which disables the addon; running out of memory disables it at once); an addon that keeps running over time is disabled for the session after 3 aborts. An addon whose Lua time averages more than 1.5 ms per frame for 3 s has its `OnUpdate` slowed to 10 Hz; more than 6 ms for 10 s disables it. 5 errors within 10 seconds also disable the addon for the session. Its frames, handlers, timers and commands are removed.
- The per-frame budget for all addons together is 2 ms (slash handlers, timers and bus messages get at most half of it).
- Third-party addons (installed by hand into the user addons folder) are **off until you turn them on**. A master switch and a "Disable all addons" button are always in the Addons window; start the game with `-noaddons` to run without any.
- The data API reads game state only through one narrow, read-only adapter; the host never gives addons a path, a token or an id that identifies an account.

## Addon manifest (.toc)

```
## Title: My Addon
## Notes: What it does
## Author: Me
## Version: 1.0.0
## Interface: 1
## SavedVariables: MyAddonDB
## Dependencies: OtherAddon        (must be loaded first; missing or disabled: this addon does not load)
## OptionalDeps: Another           (only changes the order)
## DefaultEnabled: 0               (bundled addons only; user addons always start off; "## DefaultState: DISABLED" means the same)
main.lua
sub/other.lua
```

Names: letters, digits, `_` and `-`. Up to 64 files, forward slashes only, `.lua` only, 96 KB per file and 4 MB per addon (the compiler cannot be interrupted, so big sources are refused).

## Replacing UI components (`Charter.UI`)

Only addons whose toc declares `## Replaces: <component ids>` get a global `Charter` table with `Charter.UI`. Ordinary addons see no `Charter` at all. Additional toc fields: `## ReplacesContract: breath@1` (or `1`; the contract major, default 1), `## ReplacesMode: window|part|skin` (default window), `## RequiredServices: a, b` (informational). Pilot components in this release: `damagemeter`, `breath`, `help`. Locked ids (sign-in and account screens `front.*`, `addons.*`, `settings.*`, `confirm`, `trade`, `booth`, `obolshop`, `mail.send`, `menu.core`, `loading`, `hudedit`, `photo`, `capture`, `crash`, `safemode`, `trustbadge`, `connection`, `versionnotice`, `account`, `logout`) can never be replaced: `RegisterComponent` returns `nil, "<reason>"`.

The player chooses the provider per component in Settings (Interface components): Default (the built-in C# panel), Bundled Lua (the official Lua default) or Addon. Installing an addon never swaps anything by itself.

```lua
local comp, err = Charter.UI.RegisterComponent("breath", {
  frame = myRootFrame,      -- a top-level frame (child of UIParent) of this addon
  contract = 1,
  onActivated   = function(comp) end,
  onDeactivated = function(comp, reason) end,   -- the host has already hidden your frames
  onOpen  = function(comp, reason) end,         -- windows: "hotkey" | "menu" | "request" | "escape"
  onClose = function(comp, reason) end,
  onData  = function(comp, data) end,           -- data: a reused read-only table, change-only
})
comp:Ready()    -- true, or false + reason. Until then the built-in panel stays visible (make before break).
```

- `comp:Release()`, `:IsActive()`, `:IsOpen()`, `:RequestClose()`, `:GetState()` ("standby" | "pending" | "active" | "failed"), `:GetData()`, `:GetId()`.
- `Charter.UI.ReplaceComponent(id, frame, options)` is Register plus Ready. `Charter.UI.Open/Close/IsOpen(id)`, `Charter.UI.GetComponentState(id)`, `Charter.UI.GetState()` (read-only: `barLift`, `openWindows`, `anyBlockingWindow`, `cursorOverUi`, `photoMode`, `chatFocused`).
- The host owns showing and hiding: a replacement window's whole layer is shown only while the component is open; Escape and the hotkey are routed by the host in the original panel's input position; a replacement cannot trap the player. The component draws in the same layer as the original, and the root frame is wrapped by a slot the player can move and scale with the HUD layout editor (same layout id as the original).
- Fallback: when the addon errors out (5 errors in 10 s), is disabled by the CPU budget, is unloaded or reloaded, is switched away, or does not call `Ready()` within 5 s of entering the world, the built-in panel is restored in the same frame and a toast says why. The player re-selects the provider to try again. `-safeui` on the command line or `/safeui` in chat restores every built-in component at once.
- Component data (what the host gives `onData`): `breath`: `shown`, `now`, `max`, `drowning`, `label`. `xpbar`: `shown`, `have`, `next` (1 at the maximum level), `rested`, `label` (the game's wording, "Level 5 · 120 / 400 XP · Rested"). `help`: `tabs` ("id|Label"), `lines` ("tabId|plain text", key names already resolved), `bindsVersion`. `damagemeter`: none (use the combat API). `playerframe`: `shown`, `name`, `cls`, `level` ("" none), `hp`, `max`, `hpText`, `low` (below a quarter), `dead`, `hpMinor`, `hpMajor` (tick steps by the game's rule), `hasRes`, `res`, `maxRes`, `resText`, `resR`, `resG`, `resB`, `resMinor`, `classTip`, `hint`, `badge`, `badgeText`, `badgeNote` (the Protected badge, counted down by the game), `companions`, `art`. `targetframe`: `shown`, `art`, `icon` (`class_x` or `creature_x`), `tip`, `ranked`, `boss`, `level`, `levelCol`, `name`, `nameCol`, `rank`, `hp`, `max`, `hpText`, `hpCol` (colours are six hex digits), `hpMinor`, `hpMajor`, `dead`, `state`, `you`, `tot`, `totHp`, `totMax` (the target of target bar), `invite` (`""`, `invite`, `invited`), `more`, `brk`, `cast`, `castT`, `castD`, `castLabel`. `raidbanner`: `shown`, `title`, `target`, `progress`, `flanks` (the sentences, "" when absent; the game builds them), `hasBar`, `integrity` (0..1), `percent`, `barLabel` ("Integrity 45%"), `plateW` (plate width for this screen), `canvasW`.
- Bundled Lua defaults run in the same sandbox with the same budgets as any addon (no trust tier); they are labelled Official and their files are hash pinned (a changed file is refused: "bundled files were modified").
- Protected actions: see the section after the next one. The trust badge, UI sets and the emergency key chord are described in "Interface tab and safe mode" below.
- Unit frames: `frame:SetUnitFrame("party1")` registers a frame as a unit frame and `Charter.UI.GetUnitFrameAt(x, y)` finds the registered frame under a point (see `widgets.md`, "Unit frames"). Click to target is your own `OnClick` calling `Charter.UI.Do("target.set", { unit = "party1" })`.
- Bars: `bar:SetTrail(...)`, `bar:SetTicks(...)` and `Charter.UI.GetBarTickSteps(max, cfg)` (see `widgets.md`, "Bar trail and tick marks").
- Skins: `frame:SetGradientSkin(top, bottom, edge, radius)` and the `hide*` names of `frame:SetSkin` (see `widgets.md`, "Gradient skins with an edge").
- Item slots: `frame:EnableItemSlot()`, `SetItem`, `SetItemDrag`, `EnableItemDrop` and the drop scripts (see `widgets.md`, "Item slots"); the drop calls `Charter.UI.Do("item.move", ...)` inside `OnReceiveDrag`.
- Pooled lists: `scrollFrame:EnableVirtualList(rowHeight)`, `SetVirtualCount(n)` and the `OnVirtualRow(self, row, index, isNew)` script (see `widgets.md`, "Pooled lists").
- World labels: `frame:EnableWorldLabels({ max, width, height })` and the `OnLabelBind`, `OnLabelUpdate`, `OnLabelUnbind` scripts (see `widgets.md`, "Pooled world labels").

## Interface tab and safe mode

The player controls what draws the interface in the Addons window (`/addons`, or Settings > Interface components > "Interface tab..."). Everything on this tab, and the badge, banner and confirmation described here, is drawn by the game in C#. An addon cannot draw, edit, hide, cover or move any of it.

**How to try it.** Open `/addons`, then the third tab, Interface. Each component has three buttons: Default (built in), Official (bundled Lua, where the game ships one) and Addon (click to cycle through the installed addons that declare `## Replaces: <id>`). A choice is applied in the same frame and saved (the same setting as Settings > Interface components). Installing an addon never switches anything by itself.

**Status per component.** Active (who provides it, Official or addon), waiting for Ready (the built-in one stays visible), Failed with the reason (the built-in one is shown; pick the provider again to retry), or Default. If two addons claim one component only the chosen one runs, the other is on standby, and if the chosen one is removed or fails the built-in component returns, never the other addon. Components that are locked (sign-in, account, settings, the addons window, confirmations, trade, loading, layout editor, photo, crash and safe mode notices...) are listed at the bottom with the reason.

**Trust badge.** Over every visible replacement the game draws a small badge at its top right corner: "Official" (a hash-pinned bundled default) or "A  Third party", with a hover card naming the addon and its author. It is always shown for inventory, action windows and chat. A third-party HUD bar or unit frame shows it too unless you turn off "Badge on HUD bars" on the tab; an official default on a HUD bar shows none. Other third-party replacements show it.

**UI sets.** The tab saves the current choices under a name (up to 16, 24 characters), applies one atomically (all swaps in one frame) and deletes it. A set holds only the kind of provider per component and the addon id, never code. A set that names an addon you have not installed leaves that component on the default and says so. Sets are stored under a salted hash key in the local settings (no account name, e-mail or character name is written).

**Safe mode** puts every component back to the default in the same frame; addons keep running but cannot replace anything until you leave it, and a banner with "Leave safe mode" and "Addons" is drawn over everything. Ways in:

- the launch option `-safeui` (this launch only);
- holding Shift while the game starts (the first three seconds; this launch only);
- the chat command `/safeui` (remembered until you leave it);
- the emergency chord **Ctrl+Shift+Alt+F12**, which cannot be rebound and is read straight from the keyboard before any panel, text box or addon sees input, so it works even under a replacement that covers the screen (remembered until you leave it).

Leave it with the banner button or the button at the top of the Interface tab. Your saved choices are untouched, so they come back exactly as they were. `-noaddons` still loads nothing at all.

**Automatic fallback** (each one shows a toast and a reason on the tab; the counters on the tab are local and nothing is sent): the addon errors out (5 errors in 10 s) or is stopped by the CPU or memory budget (default back in the same call), it is unloaded or switched away, it does not call `Ready()` within 5 s of entering the world, it asks for an action it may not do twice within 10 s, or its window stops answering the mouse (five presses within ten seconds, over its own canvas, none of which runs any script, fail it with "stopped responding to the mouse").

**Actions and audit.** The second view of the tab shows, per addon, the actions its toc declares (`## RequestedActions`), how many were done and refused, any action it tried without declaring, whether its replacement rights were removed, and a "Restore replacement rights" button. Below it the last 200 protected-action attempts of the session (newest first, with the result and the window). It is memory only and is never sent anywhere.

## Protected actions (`Charter.UI.Do`)

A replacement window has to do what the built-in one does: use an item, move it, wear it, target a unit, press an action bar slot, open a window. It does that with exactly one function, and only with the player's real input.

```lua
local ok, reason = Charter.UI.Do("item.use", { slot = 3 })
```

`ok` is `true` or `false`; `reason` is one of a fixed set of names and nothing else. The call never throws for a bad request. There is no `Send`, no raw message, no way to build a message: you name an action from a closed list and give its arguments, the game does the rest with its own checks.

**A call only works inside the handler of a real click or key of the player on one of YOUR frames that belongs to the component** (OnMouseDown, OnMouseUp, OnClick, OnDragStart/Stop, or OnEnterPressed of an edit box that really had the keyboard focus). The press, release and click of one physical click count as ONE input and buy ONE action in total. Calls from `OnUpdate`, `OnEvent`, timers, message bus handlers, slash handlers, `ImportAPI`/`ExportAPI` functions called by another addon, inside a coroutine, after the handler returned, from `Button:Click()`, or by calling a script by hand all return `false, "NO_GESTURE"`. A click only counts when the button is shown, not faint (alpha above 0.1 including its parents), at least 16 by 16 pixels, drawing something visible itself or through a direct child (background, colour, icon or text; scale counts for the size), on screen, not an invisible frame covering most of the screen, and inside the component's own frame tree. The component it belongs to is decided when the player clicks, not when your handler runs, so moving a frame to another window during the click changes nothing. The gesture is also stale after 250 ms.

Reason names: `NO_GESTURE`, `NOT_PERMITTED`, `RATE_LIMITED`, `INVALID_ARG`, `UNKNOWN_ACTION`, `NOT_ACTIVE` (your component is not the active provider: standby, pending, released, failed, safe mode), `NEEDS_CONFIRM`, `BUSY`, `REVOKED`, `SUSPENDED`, `FAILED` (the game refused: a third value gives a short text, for example "that slot is empty").

### Which actions, who may ask

Declare what you need in the toc: `## RequestedActions: item.use, item.move, equip.set`. A call for an action you did not declare, or one that your component's class may not do, returns `NOT_PERMITTED`. The first time per session the player sees a toast from the game ("<addon> tried item.use from an info window. Blocked."). A second such attempt within 10 seconds sends your component back to the built-in window in the same frame and your addon loses the right to replace windows until the player restores it (a reload does not restore it). Calls that are refused for any reason count: 20 refusals in a minute switch your actions off for the session. Nothing reads or lists these counters except you (`Charter.UI.GetActionStats()` returns your own accepted and refused counts); the game keeps the last 200 actions in an audit list that only the C# addons manager can read.

| Action | Arguments | Tier | Classes that may ask |
|---|---|---|---|
| `window.toggle` | `id`: `inventory`, `character`, `quests`, `skills`, `map`, `crafting`, `help` | T0 (local only) | any replaceable window or HUD class |
| `target.set` | `unit`: `pet`, `party1` to `party4` | T2 | unit frames, world labels |
| `target.clear` | none | T2 | unit frames, world labels |
| `companions.heel`, `companions.dismiss` | none (your own summoned companions; refused when you have none) | T2 | unit frames |
| `party.invite` | none (invites the player you have targeted, only where the game's Invite button would be shown) | T2 | unit frames |
| `unit.menu` | none (opens the game's menu of your target at the pointer: trade, inspect, follow, party) | T0 | unit frames |
| `bar.use` | `bar` 1 to 3 (main, second, consumables), `slot` 1 to 12 | T2 | HUD bars |
| `item.use` | `slot` 0 to 399 (your bags) | T2 | inventory, HUD bars |
| `item.move` | `from`, `to`, optional `count` 1 to 9999 | T2 | inventory |
| `equip.set` | `slot`, `to`: weapon, offhand, head, chest, hands, legs, feet, neck, back, ring1, ring2 | T2 | inventory |
| `equip.unequip` | `slot`: an equipment slot or `tool` | T2 | inventory |
| `item.drop` | `slot` | T3 (the game asks the player first) | inventory |

Tiers (every action needs the real input, T0 included, one action per input): T0 local only; T2 gameplay; T3 moves or destroys items: after the gesture the game draws its OWN confirmation with text it builds from the real stack, default button Cancel, buttons dead for a moment so the original press cannot answer it, Escape cancels, it expires after 30 s. Your call returns `false, "NEEDS_CONFIRM"`; you cannot answer it, close it or see the answer. Only one confirmation is open at a time (`BUSY`). There are no actions for sign-in, account, logout, quit, settings, the addons manager, safe mode, photo mode, trading, mail or sending chat: those ids do not exist (`UNKNOWN_ACTION`). Sending chat stays what it is: `ReportToChatBox` fills the box and the player presses Enter.

### Arguments are strict

`args` must be a plain table (no metatable, no array part) holding exactly the listed keys: required keys present, optional ones may be omitted, nothing else. Numbers must be whole and in range (no strings such as `"3"`, no NaN or infinity), enum values must match exactly (case sensitive), nothing is coerced. Anything else is `INVALID_ARG` and nothing is sent.

### Limits

Per action: a minimum spacing and a per-second cap (for example 0.1 s and 5 per second for `item.use`). Three class violations within 10 minutes, however far apart, also revoke. Per addon: 10 actions per second, 120 per minute for T2, 20 per minute for T3. `Charter.UI.CanDo(actionId)` tells whether the call could work now (declared, class allowed, component active, rights intact) without using anything up.

## Combat data (read-only)

**Flagged: untested against the real server.** Events that involve you (you hit something, something hits you or your pet, your heals) come from the same `combat` messages the built-in damage meter uses and are expected to be reliable. Events between OTHER units (a group member fighting a mob, a heal between two group members) are wired in the same place but nothing has verified that the server sends them to every client: treat them as unverified. `flags` marks them (`ThirdParty`). The Developer tab has counters that show whether they arrive at all.

Not available: overheal, dispels, threat, and deaths (the server sends no death combat event; `kind == "death"` is never produced yet: derive deaths from `UnitIsDead` of `"player"` and `"party1"` to `"party4"`). Interrupts arrive as a `"miss"` with the interrupted flag (4096). Absorbs arrive as `"absorb"` with the absorbed amount.

Register with `frame:RegisterEvent("COMBAT_EVENT")` (also `COMBAT_FIGHT_START`, `COMBAT_FIGHT_END`). Handler: `function(self, event, src, dst, kind, amount, ability, crit, flags, time)`.

| Event | Arguments |
|---|---|
| `COMBAT_EVENT` | `src`, `dst`: opaque unit ids (the same strings `UnitGUID(token)` returns for the same unit; nil when the event names nobody the client knows). `kind`: `"damage"`, `"heal"`, `"absorb"` or `"miss"`. `amount`: number (0 for a miss). `ability`: the game's ability id (use `GetAbilityInfo(ability)` for the name and icon) or nil for the plain attack. `crit`: boolean. `flags`: bit mask, see below. `time`: `GetTime()` clock at arrival (not at delivery). |
| `COMBAT_FIGHT_START` | `fightId` (1, 2, ...), `startTime` |
| `COMBAT_FIGHT_END` | `fightId`, `duration` in seconds (first to last event) |

A fight starts with the first damage or miss in your group's scope and ends after 5 seconds without one (the same rule as the built-in meter), or on a zone change. Heals and absorbs only ride along inside a fight.

`flags` (add up, test with `bit32.band(flags, 64) ~= 0`): 1 source is you, 2 source is a group member, 4 source is a pet (yours or a group member's), 8 destination is you, 16 destination is a group member, 32 destination is a pet, 64 third-party (neither side is you or your pet; unverified), 128 nearby (neither side is in your group scope; only with the "nearby" setting), 256 dodge, 512 parry, 1024 resist, 2048 other miss, 4096 interrupted (a cast was interrupted by the source; set instead of 2048).

Scope: by default you only get events where at least one side is you, a group member, or a pet of either. The Developer setting "Addons also see combat of nearby players" (off by default) adds the rest. `CombatGetScope()` tells which is active.

| Function | Returns |
|---|---|
| `CombatGetUnitInfo(guid)` | `name, classId, isPlayer, isGroupMember, isPet, ownerGuid`, or nil when the unit has not appeared in a combat event yet. Cache names from here: the unit may be gone from the world right after the event. |
| `CombatGetState()` | `inFight, fightId, startTime, duration` (the id and length of the last fight while none runs) |
| `CombatGetFightId()` | the current fight id, or the last one |
| `CombatDroppedCount()` | events lost since the game started: over the per-frame cap, or pushed out of a full queue |
| `CombatGetScope()` | `"group"` or `"nearby"` |

Limits: at most 256 `COMBAT_EVENT` deliveries into Lua per frame (the rest are dropped and counted in `CombatDroppedCount()`; show it in your UI), unit info for up to 512 units, ability ids up to 64 characters. Delivery allocates nothing on the host side. All of this is read-only: there is no way to send, cast or target anything from it.

Settings in the game (Settings): "Damage meter source: Built-in | Addon (Recount)" and, in the Developer tab, the nearby switch and the combat event counters (counts only: no names, text, ids or positions; off by default; reset on demand; nothing is saved, written or sent). If the setting is Addon and the Recount addon is off, missing, failed or disabled after errors, or addons are off, the built-in meter shows again by itself and the Addons window says why in one line.

## Game data domains (read-only)

These functions expose your OWN character and what the default UI already shows about your target and party. They only read: there is no function here that moves, casts, targets, uses, buys, trades or sends. Nothing identifying is exposed: no character, account or device id, no token, no admin flag, no position of anyone but yourself, no other player's inventory, quest log, traits or cooldowns. Every table returned is yours to keep; strings are copies with control characters removed.

### Capabilities

Each function belongs to a capability. Addons may list what they need in the toc (`## X-Capabilities: content.read, inventory.read`) so the Addons window can show it; the host grants by policy. A function whose capability is not held returns `nil` (counted, never an error).

| Capability | Granted by default | Covers |
|---|---|---|
| `content.read` | yes | `C_Content` |
| `locale.read` | yes | `GetLocale`, `C_Locale` |
| `player.read` | yes | `C_Player` |
| `inventory.read` | yes | `C_Container` |
| `abilities.read` | yes | `C_Ability`, `C_ActionBar`, `C_Cast` |
| `auras.read` | yes | `C_Aura` (party tokens also need `party.read`) |
| `quests.read` | yes | `C_Quest`, `C_TownQuest` |
| `map.read` | yes | `C_Map` |
| `housing.read` | yes | `C_Housing`, `C_Build` |
| `party.read` | yes | `C_Party` |
| `input.read` | yes | `C_Input` |
| `units.anchor` | yes | `frame:SetPointToUnit` |
| `combat.thirdparty` | **no (opt-in)** | `COMBAT_EVENT` rows with flag 128 (neither side in your group). Bundled addons hold it; an addon you installed does not unless the host policy grants it |


### Conventions

- Lists are 1-based. A missing thing is `nil` (functions returning one value) or `false` (booleans); wrong argument types never raise an error.
- Pass your own table as the last argument to reuse it: it is cleared (or its fixed keys overwritten) and returned, so a polling addon allocates nothing. Without it a new table is returned.
- Times are absolute on the `GetTime()` clock (`start`, `expirationTime`, `endTime`); count down yourself from `GetTime()`.
- Events are "something changed, pull the details". They are change-only, coalesced when identical neighbours are queued, and cost nothing while nobody listens. Delivery follows the usual frame budget.
- Item, ability, aura and quest ids are the game's own string ids (letters, digits, `_ . : -`, up to 64 characters).

### Content definitions and tooltips (`C_Content`, `content.read`)

| Function | Returns |
|---|---|
| `C_Content.GetInfo(kind, id [, table])` | table of whitelisted fields or `nil`. `kind` is `"item"`, `"ability"`, `"effect"` (alias `"aura"`) or `"quest"`. Always has `id`, `kind`, `name`, `icon` where known. Item: `rarity`, `description`, `stack`, `unique`, `bound`, `slot`, `level`, `weapon{kind,min,max,speed,range}`, `stats{strength=..}`, `use{food,heal,mana,cooldown}`, `kind`, `tier`, `power`. Ability: `description`, `school`, `target`, `class`, `level`, `cost`, `staminaCost`, `cooldown`, `castTime`, `range`, `isGround`, `isPassive`, `onGcd`. Effect: `description`, `category`, `harmful`, `hideIcon`, `duration`, `stack`. Quest: `description`, `level`, `scope`, `timing`, `rewards{xp,coin,townPoints}`, `objectives{"text", ...}`. At most 96 fields, one level of sub tables |
| `C_Content.GetCount(kind)` | number of definitions |
| `C_Content.GetIdAt(kind, i)` | id at position `i` (stable order) or `nil`; iterate with a numeric loop, never copy the whole table |
| `C_Content.GetVersion(kind)` | number that changes when the table is replaced (new zone content) |
| `C_Content.GetTooltipLines(kind, id [, linesTable [, stylesTable]])` | `lines, styles`: the words of the default hover card (title first). `styles[i]` is `"normal"`, `"title"`, `"gain"`, `"loss"`, `"dim"` or `"accent"`. Lines are cut at 200 characters, at most 40 |
| `C_Content.GetQualityColor(quality)` | `r, g, b` of an item quality 0 (poor) to 5 (legendary) |

The old `GetItemInfo`, `GetAbilityInfo`, `GetClassInfo` remain.

### Localisation and fonts (`C_Locale`, `locale.read`)

| Function | Returns |
|---|---|
| `GetLocale()` / `C_Locale.GetLocale()` | `"enUS"` (the client is not localised yet) |
| `C_Locale.GetString(key)` | a shared label (`"rarity.rare"`, `"slot.head"`, `"stat.strength"`, `"school.fire"`, `"ui.coin"` ...) or `nil`. Use it for words the game already owns; keep your own strings in your own `L` table keyed by locale |
| `C_Locale.GetCoinText(copper)` | `"1,234 copper"` |
| `C_Locale.GetFontRoles([table])` | the named font roles: `body`, `bodyMedium`, `bodyBold`, `extrabold`, `italic`, `display`, `displayBold`, `title`. A font is always a NAME, never a path |

Event `LOCALE_CHANGED` when the locale changes.

### Own character (`C_Player`, `player.read`)

| Function | Returns |
|---|---|
| `C_Player.GetLevel()` | level |
| `C_Player.GetXP()` | `xp, xpToNextLevel, restedXp` |
| `C_Player.GetMoney()` | coin in copper |
| `C_Player.GetStat(name)` | `strength spirit dexterity armor crit critMult healCritMult haste hit dodge parry block blockValue`; unknown names give `nil` |
| `C_Player.GetStats([table])` | all of the above plus `resist = { fire = n, ... }` |
| `C_Player.GetStamina()` | `value, max, winded` |
| `C_Player.GetBreath()` | `secondsLeft, max, underwater` |
| `C_Player.GetGrace()` | seconds |
| `C_Player.GetPowerType()` | `typeId, name, r, g, b` of the class resource (`"rage"`, `"mana"` ...) |
| `C_Player.IsDead()` | `dead, secondsUntilRise` |
| `C_Player.GetTitle()` | `titleId, titleName` or `nil` |
| `C_Player.GetFlags([table])` | `noAutoPickup, targetAttackers, oneClickBuild, instantLoot, mineGameOff, hideOnMap` booleans |

Events: `PLAYER_XP_UPDATE`, `PLAYER_MONEY`, `PLAYER_STATS_UPDATE`, `PLAYER_LEVEL_UP(level)`, `PLAYER_DEAD`, `PLAYER_ALIVE`, `UNIT_POWER_UPDATE("player")` (also `"party1"`..`"party4"`). Stamina and breath move continuously and have no event: read them from `OnUpdate`. The state is read at most once per frame however many calls are made.

**Unit-bound anchors (`units.anchor`).** `frame:SetPointToUnit(unit, part, offsetX, offsetY)` keeps a frame glued to `"player"`, `"target"`, `"pet"` or `"party1"`..`"party4"`; `part` is `"head"` (default, the frame's bottom centre sits above the head), `"feet"` or `"center"`. Returns `true` when accepted (`false` for a bad token, bad part, a denied capability or the cap: 32 anchored frames per addon, 64 in total). The frame is hidden while the unit is off screen or gone and shown again when it is back; a frame you hid yourself stays hidden. You never see a coordinate, a distance or a depth. `frame:ClearUnitAnchor()` lets go.

### Bags, equipment, containers (`C_Container`, `inventory.read`)

| Function | Returns |
|---|---|
| `C_Container.GetNumSlots()` | bag size |
| `C_Container.GetSlotInfo(slot [, table])` | `{itemId, count, isStarred, isGift, isCrafted, progress}` or `nil` for an empty slot. `isCrafted` is a flag: the crafter's name is never given |
| `C_Container.GetSlotItemID(slot)` | `itemId, count` |
| `C_Container.GetItemCount(itemId)` | total across the bags |
| `C_Container.GetNumFreeSlots()` | number |
| `C_Container.GetDirtySlots([table])` | `count, slots`: the slots changed since YOUR last call (the first call returns every filled slot). Works with or without registering `BAG_UPDATE` |
| `C_Container.GetEquippedItem(slotName)` | item id worn in `weapon offhand head chest hands legs feet neck back ring1 ring2 tool` or `nil` |
| `C_Container.GetEquipment([table])` | `{ weapon = "id", ... }` for filled slots |
| `C_Container.GetTools([table])` | `{ axe = tier, ... }` |
| `C_Container.GetOpenContainer([table])` / `GetOpenContainerSlot(i [, table])` | the container the default UI shows: `{name, numSlots, isLoot}` and its slots. Chests of other players are never shown |

Events: `BAG_UPDATE(dirtyCount)`, `PLAYER_EQUIPMENT_CHANGED(slotName)`, `CONTAINER_UPDATE`. Coin is `C_Player.GetMoney()` with `PLAYER_MONEY`.

### Abilities, action bars, auras, casts

| Function | Returns |
|---|---|
| `C_Ability.GetKnownCount()`, `GetKnownAt(i)`, `IsKnown(id)` | known abilities |
| `C_Ability.GetCooldown(id)` | `start, duration, enabled` (both 0 when ready) |
| `C_Ability.GetGlobalCooldown()` | `start, duration` |
| `C_Ability.IsUsable(id)` | `usable, noResource, outOfRange` |
| `C_ActionBar.GetNumBars()`, `GetSlotsPerBar()`, `GetCurrentBar()` | bar 1 is the main bar, the rest are the second bars |
| `C_ActionBar.GetSlot(bar, slot)` | ability id or `nil` |
| `C_ActionBar.GetBar(bar [, table])` | ids per slot, `false` for an empty slot |
| `C_Aura.GetCount(unit)` | up to 40 |
| `C_Aura.Get(unit, i)` | `id, stacks, expirationTime, duration, isHarmful, isMine` (`expirationTime` 0 = permanent) |
| `C_Aura.GetInfo(unit, i [, table])` | the same as a table plus `isPassive`, `absorb` |
| `C_Cast.GetInfo(unit)` | `ability, startTime, endTime, isChannel` or `nil` |

`unit` is `"player"`, `"target"` or `"party1"`..`"party4"` (party needs `party.read`); `pet` and `raidN` give nothing. Events: `SPELL_UPDATE_COOLDOWN`, `ACTIONBAR_UPDATE`, `SPELLS_CHANGED`, `UNIT_AURA(unit)`, `UNIT_SPELLCAST_START(unit)`, `UNIT_SPELLCAST_STOP(unit)`. Other players' cooldowns and known lists do not exist. Range is not reported for abilities yet (`outOfRange` is false unless the host knows).

### Quests (`C_Quest`, `C_TownQuest`, `quests.read`)

| Function | Returns |
|---|---|
| `C_Quest.GetNumLogEntries()` | number |
| `C_Quest.GetEntryInfo(i [, table])` | `{id, name, level, isComplete, isTracked, numObjectives}` |
| `C_Quest.GetObjective(i, k)` | `text, have, need, done` |
| `C_Quest.IsCompleted(id)`, `C_Quest.GetCompletedCount()` | the completed list is never sent |
| `C_TownQuest.GetState([table])` | `{town, pointsHave, pointsNeed, questCount, questsDone, yourPoints, yourRank}` or `nil`. No contributor name or id |
| `C_TownQuest.GetNumQuests()`, `GetQuest(i)` | `name, isDone, have, need` |

Events: `QUEST_LOG_UPDATE`, `QUEST_PROGRESS(questId)` (an objective of that quest moved), `TOWN_QUEST_UPDATE`. `isTracked` is always `false` for now (the tracked set is a local preference of the default tracker).

### Map, housing, build

| Function | Returns |
|---|---|
| `C_Map.GetPlayerPosition()` | `x, z, facing` of YOU only (no event: read it from `OnUpdate`) |
| `C_Map.GetPlayerFacing()` | radians |
| `C_Map.GetMapInfo([table])` | `{zone, name, size, isIndoor}` |
| `C_Map.GetNumPOIs()`, `GetPOI(i)` | `kind, name, x, z` of public landmarks |
| `C_Map.GetNumPins()`, `GetPin(i [, table])` | your own pins `{id, kind, name, x, z}` |
| `C_Map.GetCorpse()` | `bearing, distance, zone` of your own body or `nil` (not wired yet: `nil`) |
| `C_Housing.GetOwnLot([table])` | `{id, name, isClaimed, width, depth}` or `nil`. Never an owner or another lot |
| `C_Build.GetState([table])` | `{isActive, piece, style, tool, snap, isValid, why}`; the validity engine stays native, only its reason text is given (not wired yet: `isActive` is false) |

Events: `MAP_UPDATE`, `BUILD_MODE_CHANGED`, `LOT_CHANGED`.

### Party (`C_Party`, `party.read`)

| Function | Returns |
|---|---|
| `C_Party.GetNumMembers()` | other members, 0 to 4 |
| `C_Party.GetMemberInfo(i [, table])` | `{name, class, level, isOnline, isLeader, isDead, health, healthMax, power, powerMax, powerType}` for `party1`..`party4`; no id, zone or position |
| `C_Party.GetLeader()`, `C_Party.IsLeader()` | `0` = you, `1`-`4` = partyN, `nil` unknown |

Events: `PARTY_LEADER_CHANGED`, `UNIT_HEALTH("partyN")` (same 10 per second rule, the last change is never lost), `UNIT_POWER_UPDATE("partyN")`; `GROUP_ROSTER_UPDATE` is unchanged. Unit functions (`UnitHealth("party1")` ...) already work for party tokens. Nothing about players outside your party is exposed.

### Input (`C_Input`, `input.read`)

`C_Input.IsShiftKeyDown()`, `IsAltKeyDown()`, `IsControlKeyDown()`, `IsPointerOverUI()`, `IsMouseLocked()`, `IsPhotoModeActive()`, `IsTypingText()` return booleans. `MODIFIER_STATE_CHANGED(key, down)` with `key` `"SHIFT"`, `"ALT"` or `"CTRL"` and `down` 1 or 0. There is no raw key query.


### Parity styling (capability name `ui.style`, no permission needed)

`frame:SetOutline`, `bar:SetFillInsets`, `frame:SetOwnCanvas`, `fontString:SetShadowColor`, `SetShadowOffset`, `SetTextOutline`, `SetFontRole` and `SetFont(roleName, size)` reproduce the game's own widget look. Also `frame:SetSkin(name)` (the game's box art by name), `button:SetControlStyle("button")` / `editBox:SetControlStyle("input")`, `scrollFrame:SetUiScroll(true)`, `fontString:SetPivot`, `SetRichText` (b, i and color tags only), `SetTruncate`, `frame:SetClipsChildren`, `SetFilled`/`SetFillAmount`, `SetCard`, `texture:SetGradient`, and exact `GetStringWidth/GetStringHeight`. See `widgets.md`, sections "Parity styling" and "Exact rebuilds of the game's own widgets".

### Pie charts (capability name `ui.chart`, no permission needed)

`frame:EnablePie()` turns a frame into a pie chart; `frame:SetPieSlice(i, value, r, g, b)`, `SetPieSlices(values, colors)`, `SetPieCount(n)`, `SetPieHighlight(i)`, `GetPieHighlight()`, `GetPieSliceAt(x, y)`, `GetPieHover()`, `GetPieSlice(i)`, `GetPieSliceCount()`; scripts `OnSliceEnter(self, i)` and `OnSliceLeave(self, i)` (1 based slice numbers). The host draws the wedges (mesh rebuilt only when a value, colour, count or the highlight changes) and finds the slice under the pointer itself; no per frame allocation. Full table in `widgets.md`.
