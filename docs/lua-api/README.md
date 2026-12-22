# Charter community client: Lua addon API

> **Unofficial community-made client, not affiliated with the game's developers.**
>
> Client version 0.1.12-alpha. API contract 1.1.0. Generated: 2026-12-22.

Documentation for writing Lua addons for the Charter community client. Addons read what the game shows and draw their own frames; they never send messages to the server and never play for you.

## Pages

- [getting-started.md](getting-started.md): Install an addon, write your first one, safety notes.
- [API-CONTRACT.md](API-CONTRACT.md): The versioned contract: stability promises, what is not exposed, limits, permissions.
- [API.md](API.md): The API reference: events, core functions, slash commands, timers, message bus, game data, combat, .toc format, replacing interface parts.
- [widgets.md](widgets.md): Frames, textures, font strings, buttons, bars, tooltips and the styling helpers.
- [api-index.md](api-index.md): generated index of function, method and event names, taken from the client code.

## Examples

- [examples/hello-world](examples/hello-world/): A tiny complete addon.
- [examples/recount-community](examples/recount-community/): A full damage meter, to read as a real-world addon.

## Notes

- Addons are third-party code and run at your own risk, inside a sandbox. See [getting-started.md](getting-started.md).
- This documentation is regenerated from the client sources; the client version above is the one it describes.
