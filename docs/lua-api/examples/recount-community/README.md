# Recount (Community)

> **Unofficial community-made client, not affiliated with the game's developers.**
>
> Client version 0.1.12-alpha. API contract 1.1.0. Generated: 2026-12-22.

A complete, real addon for the community client: an independent Recount-style group damage meter written against the Lua addon API. It is published so addon authors can read a full addon (events, saved variables, windows, bars, tooltips, the combat data API) and so players can install or compare it. It is not the World of Warcraft addon of a similar name.

It is a copy of the damage meter that ships inside the community client, with these differences:

- The id is `recount-community` (folder name and `recount-community.toc`), not `recount`, so it never replaces or updates the built-in one.
- `## Title` is `Recount (Community)`, and the author line says it is a community client addon.
- It does not ask to replace the built-in damage meter window (no `## Replaces`, no `Charter.UI` call at the end of `main.lua`).
- A few comments that pointed into project-internal documents were reworded.

The code does not mention its own id anywhere. The saved variable `RecountDB` comes from `## SavedVariables` in the `.toc` and is stored under the addon id, so this copy keeps its own settings and is independent of the built-in one. Both use the slash commands `/recount` and `/rc` (frame names are private to each addon). If both are enabled at once, the built-in addon is loaded first and wins the slash words; enable only one.

Like every third-party addon it starts off after you install it. It uses the areas: ui, combat, party, unit, zone, data, timers and saved variables.
