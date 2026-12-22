# Getting started with Lua addons

> **Unofficial community-made client, not affiliated with the game's developers.**
>
> Client version 0.1.12-alpha. API contract 1.1.0. Generated: 2026-12-22.

Addons add small extra features to the client: a clock, a damage meter, unit frame tweaks. They are Lua programs that read what the game's own windows already show and draw their own frames. They never send messages for you and never play for you.

> **Warning: addons are third-party code. You run them at your own risk.**
> They are written by other people, not by the game's developers, and the client cannot check that an addon is well made. An addon can read what the game shows (names, health, zone, party) and draw on your screen. The client does not give addons your account, passwords, tokens, files or the network, and does not let them send chat or act for you, but a badly made addon can still waste your frame rate or crash itself. Only install addons from people you trust.
> **This is an unofficial community-made client. It is not affiliated with the game's developers.** Do not report addon problems to them.

## What a third-party addon can and cannot do

- It **cannot** read your account, passwords, tokens, saved logins, files, clipboard or network, and it cannot chat, move, cast or target for you. The sandbox has no path to any of these.
- It **can** still hurt your client: freeze or slow the game for moments, draw fake windows that imitate the game (never type a password or gold into an addon window), put text into your chat box for you to send by pressing Enter (only after you click or type one of its commands, once per second), or cover the screen. Addons are shut off automatically when they run too long, use too much memory or CPU, or raise repeated errors.
- Third-party addons are off until you turn them on in the Addons window. Use **Disable all addons** in that window, or start the client with `-noaddons`, if anything is wrong.

## Installing an addon by hand

1. Find the **user addons folder**: `%USERPROFILE%\AppData\LocalLow\<company>\<product>\Addons` on Windows (the same place the client keeps its cache; the folder is created the first time the client starts). Settings > Interface > Addons... shows the status, and `/addons` opens the Addons window.
2. Copy the addon's **folder** into it, so the layout is `Addons\MyAddon\MyAddon.toc` and `Addons\MyAddon\main.lua`. The folder name must equal the `.toc` file name without the extension.
3. Start the client, or type `/reload` in chat. Open the Addons window (`/addons`). A new addon is listed as **Third party** and **Off**: nothing of it has run yet.
4. Read its notes, turn it **On**.

To remove an addon, turn it off (or delete its folder) and reload. Its saved settings stay in the `AddonData` folder next to `Addons` until you delete them.

The examples in this documentation ([examples/hello-world](examples/hello-world), [examples/recount-community](examples/recount-community)) are complete addons you can copy into the folder to try.

## Writing an addon

Make a folder with a `.toc` and Lua files:

```
MyAddon\MyAddon.toc
MyAddon\main.lua
```

```
## Title: My Addon
## Notes: Says hello
## Author: me
## Version: 1.0.0
## Interface: 1
main.lua
```

```lua
local f = CreateFrame("Frame")
f:RegisterEvent("PLAYER_LOGIN")
f:SetScript("OnEvent", function() print("hello", UnitName("player")) end)

SLASH_MYADDON1 = "/myaddon"
SlashCmdList["MYADDON"] = function(msg) print("you typed", msg) end
```

Everything available is in [API.md](API.md) (events, slash commands, timers, the message bus, game data, combat) and [widgets.md](widgets.md) (frames, textures, text, buttons, bars). `print` goes to the addon log, not to chat. Use `/reload` after every change. Keep handlers short: a callback that runs longer than 5 ms is aborted, and an addon that averages more than 1.5 ms of Lua per frame has `OnUpdate` slowed to 10 Hz. Source files are at most 96 KB each. `ReportToChatBox` and `EditBox:SetFocus` only work right after something the player did (a click or slash command).

Rules for addon authors: read and display only. Do not try to automate gameplay or work around the limits of the API; addons that do are not welcome.

## If a replacement interface gets in your way

Some addons replace parts of the game's interface. If one ever gets in your way, go back to the standard interface at once: type `/safeui`, press **Ctrl+Shift+Alt+F12** (works even if a replacement covers everything), hold Shift while the game starts, or start the client with `-safeui`. Leave safe mode with the button on the banner. The full description is in [API.md](API.md) ("Interface tab and safe mode").

## Where to go next

- [API-CONTRACT.md](API-CONTRACT.md): the versioned contract and stability promises.
- [API.md](API.md): events, core functions, slash commands, timers, bus, game data, combat, protected actions.
- [widgets.md](widgets.md): every frame, texture, font string and widget method.
- [api-index.md](api-index.md): an index of function, method and event names generated from the client code.
