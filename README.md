# Charter Community Client (unofficial)

**This is a COMMUNITY-MADE, UNOFFICIAL client. It is not an official product of the game's developers. It is made by a fan.**

"Charter" is the name of a game and belongs to its developers. This repository contains only release builds. No game assets are included: models, textures, animations and audio are downloaded at runtime from the game's servers and cached locally in your user profile (under Unity's persistent data path for this app: `AppData\LocalLow\<company>\<product>` on Windows).

## Download

Get the latest build from the [Releases page](../../releases).

## Requirements

- Windows 10 or 11, 64-bit
- A DirectX 12 capable GPU

## How to run

1. Extract the whole zip to a folder.
2. Run `charter.exe`.

## Login

- You log in with your own Charter account. The client never stores your password.
- The optional "Remember me" is DPAPI-encrypted and stays on your machine.
- Device registration: the game server limits registered devices per account, and a new install registers a device. Avoid reinstalling repeatedly.

## Controls basics

- WASD: move
- E: interact
- Esc: menu
- F3: performance overlay
- Key rebinding: Settings > Controls

## Known issues / status

Early build, unfinished. Some UI and effects are incomplete. Please report problems via GitHub Issues.

## Community

Join the Discord server for support, feedback and updates: https://discord.gg/z9FRMTMhXu

## Privacy

The client talks only to the game's own servers. Diagnostics toggles in Settings write local text files only. Nothing is sent to the client author.

## Disclaimer

Provided as is, with no warranty. Use at your own risk. The author is not affiliated with or endorsed by the game's developers unless stated otherwise. If the developers ask for removal, it will be removed.

## Not affiliated

Unofficial community client. Not affiliated with the developers of Charter.

## Lua addon API

Documentation for writing Lua addons for this client: [docs/lua-api/](docs/lua-api/README.md).
