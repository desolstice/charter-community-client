---@meta
-- Charter addon API: ui-replacement. Charter.UI: replacing parts of the game interface (addons with ## Replaces only).
-- Generated from the client's source for client version 0.1.12-alpha. Do not edit by hand.
-- Unofficial community-made client, not affiliated with the game's developers.
-- Read with: capabilities-and-actions, frames-core

---Argument table of Charter.UI.RegisterComponent (and the options of ReplaceComponent, where frame is not used).
---@class ComponentSpec
---@field frame Frame Your own top-level frame, a direct child of UIParent. Required by RegisterComponent. The host shows and hides it with the component.
---@field contract? number Contract major version the addon targets (whole number). Default: the version in the toc. Must equal the version the game provides.
---@field onActivated? fun(comp: Component) Your frame now replaces the default. Fires after Ready when the player has selected your addon.
---@field onDeactivated? fun(comp: Component, reason: string) The default is back. reason is a short text such as "switched", "safe mode", "frame destroyed", a timeout text or an error text. Not called for comp:Release().
---@field onOpen? fun(comp: Component, reason: string) Window-like components: the window was requested open (reason as given to Charter.UI.Open, or "addon").
---@field onClose? fun(comp: Component, reason: string) Window-like components: the window was requested closed (reason such as "escape" or "addon").
---@field onData? fun(comp: Component, data: table) New component data is available. Called at most once per host tick, only while the component is pending or active, and only when a value changed since the last delivery. The first delivery happens after registration even when data is empty. data is one reused table; keys that vanish are set to nil.

---Argument table of Charter.UI.Do. Pass only the keys the action defines; any other key gives INVALID_ARG.
---@class UiActionArgs
---@field id? "inventory"|"character"|"quests"|"skills"|"map"|"crafting"|"help" window.toggle: the window to toggle.
---@field unit? "pet"|"party1"|"party2"|"party3"|"party4" target.set: the unit to target.
---@field bar? number bar.use: action bar number, 1 to 3.
---@field slot? number|string bar.use: slot 1 to 12. item.use, item.drop, equip.set: bag slot index 0 to 399. equip.unequip: an equipment slot name ("weapon", "offhand", "head", "chest", "hands", "legs", "feet", "neck", "back", "ring1", "ring2", "tool").
---@field from? number item.move: source bag slot 0 to 399.
---@field to? number|string item.move: target bag slot 0 to 399. equip.set: equipment slot name ("weapon", "offhand", "head", "chest", "hands", "legs", "feet", "neck", "back", "ring1", "ring2").
---@field count? number item.move: how many to move, 1 to 9999. Default: the whole stack.

---Id of a protected action for Charter.UI.Do and CanDo.
---@alias UiActionId
---| "window.toggle"
---| "target.set"
---| "target.clear"
---| "companions.heel"
---| "companions.dismiss"
---| "party.invite"
---| "unit.menu"
---| "bar.use"
---| "item.use"
---| "item.move"
---| "equip.set"
---| "equip.unequip"
---| "item.drop"

---Result name returned by Charter.UI.Do when the action was not performed.
---@alias UiActionResult
---| "NO_GESTURE"
---| "NOT_PERMITTED"
---| "RATE_LIMITED"
---| "INVALID_ARG"
---| "NEEDS_CONFIRM"
---| "UNKNOWN_ACTION"
---| "REVOKED"
---| "SUSPENDED"
---| "NOT_ACTIVE"
---| "BUSY"
---| "FAILED"

---Parameters of Charter.UI.GetBarTickSteps.
---@class UiBarTickConfig
---@field segments number Target number of small segments across the bar (above 0).
---@field radix number Base of the step scale, usually 10 (above 1).
---@field steps? number[] Allowed step multipliers in ascending order, for example {1, 2, 5}. Without it the radix itself is used.

---Overall state of a component, from Charter.UI.GetComponentState.
---@alias UiComponentOverallState
---| "default"
---| "pending"
---| "active"
---| "failed"
---| "unknown"

---State of your own registration, from Component:GetState.
---@alias UiComponentState
---| "pending"
---| "active"
---| "standby"
---| "failed"

---Data for component "breath" (class HudBar), delivered to onData.
---@class UiDataBreath
---@field shown boolean The bar should be visible.
---@field now number Current breath.
---@field max number Maximum breath.
---@field drowning boolean Breath is empty and the player takes damage.
---@field label string Text to show on the bar.

---Data for component "crosshair" (class Overlay).
---@class UiDataCrosshair
---@field shown boolean The crosshair should be visible (mouse look is locked and photo mode is off).

---Data for component "damagemeter" (class Meter). The game puts no keys in it: onData is delivered once with an empty table. Read the numbers with the Combat functions instead.
---@alias UiDataDamageMeter any

---Data for component "help" (class WindowInfo, has open/close state). The lists are rebuilt when key bindings change.
---@class UiDataHelp
---@field tabs string[] Tab titles.
---@field lines string[] Help text lines.
---@field search string[] Search text per line, same order as lines.
---@field bindsVersion number Increases when key bindings changed.

---Data for component "hurt" (class Overlay), the damage flash.
---@class UiDataHurt
---@field alpha number Flash strength, 0 (none) to 1 (full).

---Data for component "playerframe" (class UnitFrame). When shown is false only shown, art, badge and companions are present.
---@class UiDataPlayerFrame
---@field shown boolean The player exists and the frame should be visible.
---@field art number Count of loaded art entries (changes when the art finished loading).
---@field badge boolean A badge text is shown.
---@field badgeText? string Badge text.
---@field badgeNote? string Tooltip text of the badge.
---@field companions boolean The player has companions (heel and dismiss make sense).
---@field name? string Character name.
---@field cls? string Class id.
---@field level? string Level as text, empty when unknown.
---@field hp? number Current health.
---@field max? number Maximum health.
---@field hpText? string Health text, "hp / max".
---@field low? boolean Health is below a quarter.
---@field dead? boolean Health is 0.
---@field hpMinor? number Minor tick step for the health bar (0 for none), see Charter.UI.GetBarTickSteps.
---@field hpMajor? number Major tick step for the health bar (0 for none).
---@field hasRes? boolean The class has a resource bar.
---@field res? number Current resource.
---@field maxRes? number Maximum resource.
---@field resText? string Resource text, for example "Mana 40 / 100".
---@field resR? number Resource colour red, 0 to 1.
---@field resG? number Resource colour green, 0 to 1.
---@field resB? number Resource colour blue, 0 to 1.
---@field resMinor? number Minor tick step for the resource bar (0 for none).
---@field classTip? string Class name for the tooltip.
---@field hint? string Hint text, empty when none.

---Data for component "raidbanner" (class Notify), the town raid banner. Only shown is guaranteed while no raid runs; the other keys are present while shown is true.
---@class UiDataRaidBanner
---@field shown boolean A town raid is announced or running.
---@field title? string Banner title.
---@field target? string Raid target text.
---@field progress? string Progress text.
---@field flanks? string Flank text.
---@field hasBar? boolean An integrity bar should be drawn.
---@field plateW? number Suggested plate width in canvas units.
---@field canvasW? number Width of the game canvas in canvas units.
---@field integrity? number Integrity value (0 without a bar).
---@field percent? number Integrity in percent (0 without a bar).
---@field barLabel? string Text for the bar, for example "Integrity 80%".

---Data for component "targetframe" (class UnitFrame). When shown is false only shown, art and cast are present. Keys set earlier may keep their last value, so read the others only while shown is true and the cast keys only while cast is true.
---@class UiDataTargetFrame
---@field shown boolean A mob or player is targeted.
---@field art number Count of loaded art entries.
---@field cast boolean The target is casting.
---@field castT? number Cast time elapsed, in the same unit as castD.
---@field castD? number Total cast time.
---@field castLabel? string Name of the ability being cast.
---@field brk? number Break (stagger) progress of a mob, 0 to 1.
---@field icon? string Icon id.
---@field tip? string Tooltip text.
---@field ranked? boolean The target is an elite or ranked creature.
---@field boss? boolean The target is a boss.
---@field level? string Level as text.
---@field levelCol? string Level colour, hex text.
---@field name? string Target name.
---@field nameCol? string Name colour, hex text.
---@field rank? string Rank text, empty when none.
---@field hp? number Current health.
---@field max? number Maximum health.
---@field hpText? string Health text.
---@field hpCol? string Health bar colour, hex text.
---@field hpMinor? number Minor tick step for the health bar (0 for none).
---@field hpMajor? number Major tick step for the health bar (0 for none).
---@field dead? boolean The target is dead.
---@field state? string State text of the target.
---@field you? boolean The target is the player.
---@field tot? boolean The target has a target of its own.
---@field totHp? number Current health of the target's target.
---@field totMax? number Maximum health of the target's target.
---@field invite? string Party invite hint text, empty when no invite is possible.
---@field more? boolean A menu with more actions is available (see the unit.menu action).

---Data for component "xpbar" (class HudBar), the experience bar. Only shown is guaranteed when no experience data exists.
---@class UiDataXpBar
---@field shown boolean The bar should be visible.
---@field have? number Experience in the current level (1 at max level).
---@field next? number Experience needed for the next level (1 at max level).
---@field rested? boolean Rested bonus is active.
---@field label? string Text for the bar.

---Read-only game UI state from Charter.UI.GetState.
---@class UiGlobalState
---@field barLift number Offset the game applies to its bottom-pinned bars while windows are open.
---@field openWindows number Number of open game windows.
---@field anyBlockingWindow boolean A window that blocks the world is open.
---@field cursorOverUi boolean The mouse cursor is over game UI.
---@field photoMode boolean Photo mode is on.
---@field chatFocused boolean The chat input has keyboard focus.

---@class Charter
Charter = {}

---@class Charter_UI
Charter.UI = {}

---Returns whether Charter.UI.Do would currently be allowed for this action from one of your active components. Has no side effects and uses no rate-limit budget.
---Does not look at the gesture requirement or the rate limits, so a true result does not guarantee that Do succeeds.
---Returns false for unknown ids and non-string arguments.
---@param actionId UiActionId Protected action id.
---@return boolean allowed True when the action exists, the addon was not revoked or suspended, the toc lists the action in '## RequestedActions' and the addon has an active component whose class may use it.
function Charter.UI.CanDo(actionId) end

---Asks for a window-like component to be closed. Does nothing for unknown ids and for components without open/close state.
---If a replacement is active, its onClose(comp, reason) callback is queued and the host hides the replacement's layer even if the addon ignores the callback.
---@param componentId string Component id.
---@param reason? string Free text passed to the onClose callback and the ui.closed event. Cleaned and cut to 40 characters. Default "addon".
function Charter.UI.Close(componentId, reason) end

---Closes a window by name. Works for any window, not only registry components. Does nothing for an unknown name.
---@param id string Window name or component id.
---@param reason? string Free text passed to the onClose callback.
function Charter.UI.CloseWindow(id, reason) end

---Performs a protected game action on behalf of the player (use an action bar slot, set the target, move an item ...). Only works from a script handler that was caused by a real mouse click or key press on your component's frames. Returns ok, resultName and an optional reason.
---Actions (id, tier, component classes that may use it, arguments): window.toggle (T0; any window-like class; id = "inventory"|"character"|"quests"|"skills"|"map"|"crafting"|"help"); target.set (T2; UnitFrame, WorldLabel; unit = "pet"|"party1".."party4"); target.clear (T2; UnitFrame, WorldLabel); companions.heel and companions.dismiss (T2; UnitFrame); party.invite (T2; UnitFrame); unit.menu (T0; UnitFrame); bar.use (T2; HudBar; bar 1..3, slot 1..12); item.use (T2; Inventory, HudBar; slot 0..399); item.move (T2; Inventory; from 0..399, to 0..399, count 1..9999 optional); equip.set (T2; Inventory; slot 0..399, to = "weapon"|"offhand"|"head"|"chest"|"hands"|"legs"|"feet"|"neck"|"back"|"ring1"|"ring2"); equip.unequip (T2; Inventory; slot = the same names plus "tool"); item.drop (T3; Inventory; slot 0..399). Classes HudBar, UnitFrame, Chat, Inventory, WindowInfo, WindowAction, Map, Tracker, Meter may use window.toggle. Overlay and Notify components can use no action.
---Gesture rule: every call needs a fresh real input. The call must run synchronously inside a handler (OnClick, OnMouseDown, OnMouseUp, key handlers) of one of your component's frames, within 0.25 seconds of the input, and not inside a coroutine. One physical press buys exactly one action, even if the call is then refused. Timers, events and queued callbacks never have a gesture and get "NO_GESTURE".
---Permission rule: the action must be listed in the toc '## RequestedActions' and the calling component's class must be allowed for it. Otherwise "NOT_PERMITTED" is returned and the player is told. A second violation within 10 seconds (or a third within 600 seconds) revokes the addon for the session: all its components fall back to the game defaults, "REVOKED" is returned from then on and RegisterComponent is refused.
---Refusals strike the addon: 20 refusals within 60 seconds suspend its actions for the session ("SUSPENDED").
---Tiers: T0 opens local UI only. T1 changes safe server preferences. T2 is gameplay (target, cast, use, move). T3 is irreversible (item.drop): the call returns false, "NEEDS_CONFIRM" and the game draws its own confirmation dialog, which only the player can answer; it expires after 30 seconds and only one can be open (otherwise "BUSY").
---Rate limits: at most 10 actions per second per addon, 120 T2 actions per minute and 20 T3 actions per minute, plus a per-action minimum spacing and per-second cap. Exceeding gives "RATE_LIMITED".
---Argument rule: a plain table (no metatable) with exactly the action's keys. Values must have the exact type (no string to number conversion); numbers must be whole and in range; strings must be one of the allowed words. A missing required key, a wrong value or an extra key gives "INVALID_ARG". Omitting args is accepted only for actions without arguments.
---Result names: "NO_GESTURE", "NOT_PERMITTED", "RATE_LIMITED", "INVALID_ARG", "NEEDS_CONFIRM", "UNKNOWN_ACTION", "REVOKED", "SUSPENDED", "NOT_ACTIVE" (the calling component is not an active component of your addon), "BUSY", "FAILED" (the game could not do it, see reason). A non-string actionId gives "INVALID_ARG".
---Never throws on bad input; use the result name.
---@param actionId UiActionId Id of the action.
---@param args? UiActionArgs Argument table. May be omitted for actions without arguments.
---@return boolean ok True only when the action was performed.
---@return UiActionResult? result Result name when ok is false. nil when ok is true.
---@return string? reason Short text from the game, only given together with "FAILED" (cut to 80 characters).
function Charter.UI.Do(actionId, args) end

---Returns how many protected actions of this addon were performed and how many were refused in this session.
---Counters are kept for the session and are not cleared by a reload.
---@return number performed Actions that returned ok, plus T3 actions that reached the confirmation dialog.
---@return number refused Calls that were refused or failed.
function Charter.UI.GetActionStats() end

---Returns the game's rule for how far apart the tick marks of a bar are: a minor step and a major step in bar units.
---Returns nil (no values) when max is not a number, config is not a table, segments or radix is not a number, max is not above 0, segments is not above 0 or radix is not above 1.
---Rule: n = max(1, max / segments); r = radix ^ floor(log_radix(n)); minor = r times the first entry of steps whose value times r is at least n (radix when none fits); major = radix ^ (floor(log_radix(minor)) + 1).
---Only the first 16 entries of steps are read; a non-number entry counts as 0.
---@param max number Maximum value of the bar. Must be above 0.
---@param config UiBarTickConfig Rule parameters: segments, radix and steps.
---@return number? minor Distance between small ticks.
---@return number? major Distance between large ticks (a power of radix above minor).
function Charter.UI.GetBarTickSteps(max, config) end

---Gives the label of a key binding as the player sees it, for example "B", "Ctrl+Shift+K" or "Unbound". Nil for an id that is not a binding. There is no function that reports pressed keys.
---@param actionId string Binding id, for example "bags".
---@param slot? number 1 or 2 (primary or secondary binding). Default 1.
---@return string? # The label, or nil.
function Charter.UI.GetBindingText(actionId, slot) end

---A number that changes whenever any binding changes. Read the labels again when it differs from the value you last saw.
---@return number # The current version.
function Charter.UI.GetBindingsVersion() end

---Gives your addon's saved table for the character that is playing. The same table is returned on every call. The host saves it when it changed, at most every 15 seconds, when the character changes, on /reload and at quit, under the same caps as saved variables (2 MB, depth 12). The file name uses a salted hash, never the character's name or id. Never keep passwords, tokens or anything secret in it.
---@return table? # The table, or nil before a character is chosen.
---@return string? # The reason when the table is nil.
function Charter.UI.GetCharacterData() end

---Tells which HUD piece a component sits in.
---@param componentId string Component id, for example "zoneinfo".
---@return string? # The HUD piece id, or nil for windows and overlays.
function Charter.UI.GetComponentPiece(componentId) end

---Returns the overall provider state of a component, whichever addon provides it.
---Use comp:GetState() to learn about your own registration.
---@param componentId string Component id.
---@return UiComponentOverallState state "default" (the game panel is shown), "pending" (a replacement registered and is not ready yet), "active", "failed" (the replacement failed and the default is back) or "unknown" (no such component or a non-string id).
function Charter.UI.GetComponentState(componentId) end

---Gives where one HUD piece sits right now, in HUD units from the top left.
---@param pieceId string A piece id from GetHudPieces, for example "map".
---@return table? # { shown, x, y, w, h, scale, placed }, or nil for an unknown piece or when there is no screen yet. One table per addon, reused on every call.
function Charter.UI.GetHudPiece(pieceId) end

---Lists the 16 pieces of the layout editor (Edit HUD) in the editor's order.
---@return table # Array of { id, label, leader, topOnly, keepWhole }. Read only; the list never changes.
function Charter.UI.GetHudPieces() end

---Reads one display setting that the built-in panels read. Read only. Nil for any other name.
---@param name string One of ui.scale, ui.minimapSquare, ui.nameplates, ui.combatText, ui.damageMeter, ui.questMarks, ui.hoverTip, ui.contextCursors, ui.reducedMotion, ui.reducedFlashes, ui.actionScheme (see the Lua API reference for the full list).
---@return any # The setting's value (boolean, number or string), or nil.
function Charter.UI.GetSetting(name) end

---A number that changes whenever a setting readable with GetSetting changes.
---@return number # The current version.
function Charter.UI.GetSettingsVersion() end

---Returns a read-only table of the game UI state that replacements need for layout.
---Writing to the table or to Charter or Charter.UI throws 'Charter API tables are read-only'.
---The values are set by the game UI; read them again after a change instead of caching them.
---@return UiGlobalState state Read-only table. The same table is returned every call, refreshed when the state changed.
function Charter.UI.GetState() end

---Hit test: returns the unit token of the unit frame under a point, and the frame itself when it is yours.
---Returns nil when x or y is not a number or no registered unit frame is under the point.
---The token is returned for any addon's frame (it is what the player sees there); the frame handle is never returned for another addon's frame.
---@param x number Horizontal position in UIParent units, 0 at the left edge.
---@param y number Vertical position in UIParent units, 0 at the bottom edge (y grows upward).
---@return UnitToken? unit Unit token of the frame registered at the point (see Frame:SetUnitFrame).
---@return Frame? frame The frame, only when it belongs to your addon.
function Charter.UI.GetUnitFrameAt(x, y) end

---Returns whether a window-like component is open.
---Reports the replacement's open flag while a replacement is active, otherwise the default panel's state.
---@param componentId string Component id.
---@return boolean open True when open. False for unknown ids and for components without open/close state.
function Charter.UI.IsOpen(componentId) end

---Tells whether a game window is open. Works for any window by component id or legacy name, not only for registry components.
---@param id string Window name or component id.
---@return boolean # True while the window is open; false for an unknown name.
function Charter.UI.IsWindowOpen(id) end

---Toggles one window the way a menu button does. Quests, town board, town jobs, residents, skills and settings are one group: opening one closes the others.
---@param id string Window name or component id.
---@param reason? string Free text passed to the callbacks. Default "menu".
---@return boolean # True when the window is open after the call; false for an unknown name.
function Charter.UI.MenuToggleWindow(id, reason) end

---Asks for a window-like component to be opened. Does nothing for unknown ids and for components without open/close state (currently only "help").
---If a replacement is active for the component, its onOpen(comp, reason) callback is queued and the host shows the replacement's layer; otherwise the default game panel opens.
---Does nothing when the component is already in the requested state. A non-string id is ignored without error.
---@param componentId string Component id.
---@param reason? string Free text passed to the onOpen callback and the ui.opened event. Cleaned and cut to 40 characters. Default "addon".
function Charter.UI.Open(componentId, reason) end

---Opens a window by name. Works for any window, not only registry components. Does nothing for an unknown name.
---@param id string Window name or component id.
---@param reason? string Free text passed to the onOpen callback.
function Charter.UI.OpenWindow(id, reason) end

---Plays one of the interface cues the web plays, at the web's volumes, through the game's per-cue gate (45 ms per cue). Any other name does nothing.
---@param cue string "ui.click", "ui.open", "ui.close" or "ui.toggle".
---@return boolean # True when the cue was accepted. Limited to 20 per second per addon.
function Charter.UI.PlaySound(cue) end

---Registers one of your top-level frames as the replacement for a built-in game UI component. Returns a Component handle, or nil and an error text. The component only goes live after comp:Ready() is called and only when the player has chosen your addon as its provider.
---Errors are returned, not thrown. Refusals: spec is not a table; id is not a string, is invalid, is on the never-replaceable list, or is unknown to the client; the id is not declared in '## Replaces'; the addon already registered this id; the addon lost the right to replace windows this session; spec.frame is not one of your own live frames, is UIParent, is not a direct child of UIParent, or already is the root of another component; the contract does not match the one the game provides.
---Component ids are lowercase letters, digits and dots, at most 48 characters. Ids that never can be replaced: sign-in and account screens (front.*), the addons manager (addons.*), settings (settings.*), confirm, trade, booth, obolshop, mail.send, menu.core, loading, hudedit, photo, capture, crash, safemode, trustbadge, connection, versionnotice, account, logout.
---Components the client currently offers: damagemeter (class Meter), breath (HudBar), help (WindowInfo, has open/close state), crosshair (Overlay), hurt (Overlay), raidbanner (Notify), xpbar (HudBar), playerframe (UnitFrame), targetframe (UnitFrame).
---A successful call can still leave the component on standby: when the player has not selected your addon, the default game panel stays and comp:GetState() is "standby".
---spec.contract defaults to the contract major version in the toc. A different number than the game provides is refused.
---The callbacks in spec are queued and run later from the host tick under the normal error accounting, never inside this call. If the queue is full the oldest queued callback is dropped. Non-function callback values are ignored.
---Only available to addons whose toc has a '## Replaces' line; other addons have no Charter global.
---@param componentId string Id of the component to replace, lowercase, for example "damagemeter". Must be listed in the toc line '## Replaces'.
---@param spec ComponentSpec Table with the root frame and the lifecycle callbacks.
---@return Component? component The handle, or nil when the registration was refused.
---@return string? error Why it was refused (only when component is nil).
function Charter.UI.RegisterComponent(componentId, spec) end

---Shortcut for RegisterComponent followed by comp:Ready(). Takes the frame directly and an optional table of callbacks.
---Same refusals as RegisterComponent. If the registration works but marking it ready fails, nil and the reason are returned.
---A non-table options argument is treated as no options.
---The component is marked ready immediately, so build the whole frame before calling this.
---@param componentId string Id of the component to replace.
---@param frame Frame Your top-level frame (a direct child of UIParent) that becomes the replacement.
---@param options? ComponentSpec Callbacks and contract, same fields as RegisterComponent's spec. The frame field is ignored here.
---@return Component? component The handle, or nil when refused.
---@return string? error Why it was refused (only when component is nil).
function Charter.UI.ReplaceComponent(componentId, frame, options) end

---Writes the character data now, for example when a window closes. The same caps apply.
---@return boolean # True when the data was written.
function Charter.UI.SaveCharacterData() end

---Shows the game's one-line toast. The official defaults show plain text; any other addon's toast carries its name so it cannot pass for a game message.
---@param text string Up to 120 characters.
---@param seconds? number 1 to 8.
---@return boolean # True when the toast was shown. Limited to 4 per 10 seconds per addon.
function Charter.UI.Toast(text, seconds) end

---Toggles one window the way its hotkey does: no other window closes.
---@param id string Window name or component id.
---@param reason? string Free text passed to the onOpen or onClose callback. Cleaned and cut to 40 characters.
---@return boolean # True when the window is open after the call; false for an unknown name.
function Charter.UI.ToggleWindow(id, reason) end

---@class Component
local Component = {}

---Returns the data table the game last delivered to onData for this component.
---The table is reused and updated in place; copy values you need to keep.
---@return table? data The same table that onData receives (see the UiData* types for the fields per component). nil before the first delivery.
function Component:GetData() end

---Returns the component id this handle was registered for, lowercase.
---All Component methods throw when called without the handle (use comp:Method(), not comp.Method()).
---@return string id Component id.
function Component:GetId() end

---Returns the state of your registration.
---A pending component that is not made ready in time fails and the default returns.
---@return UiComponentState state "pending" (registered, selected by the player, waiting for Ready), "active" (your frame replaces the default), "standby" (registered but the player has not selected your addon, or another provider is active), "failed" (your replacement failed and the default is back, or the handle is dead).
function Component:GetState() end

---Returns whether your frame currently replaces the default component.
---@return boolean active True when GetState() is "active".
function Component:IsActive() end

---Returns whether the component is open (window-like components only).
---@return boolean open True when open. Always false for components without open/close state and for dead handles.
function Component:IsOpen() end

---Tells the game your frame is built and may replace the default. If the player selected your addon, the default panel is hidden and onActivated is queued.
---Safe to call on standby: the readiness is remembered and used when the player selects your addon.
---A component left pending too long after the world was entered fails and the default returns.
---@return boolean ok True when accepted.
---@return string? error Reason when ok is false: "component is gone", "frame destroyed" or a registry message.
function Component:Ready() end

---Gives the component back to the game: the default panel returns and your registration stays. Does nothing when the component is not active or pending for your addon.
---No onDeactivated callback is sent for a voluntary release. Call comp:Ready() again to take the component back.
function Component:Release() end

---Asks the game to close the component's window (for a close button in your frame). Does nothing when the component is not active or not open.
---The game hides the replacement layer and publishes ui.closed.<id>; your onClose callback is queued with reason "addon".
function Component:RequestClose() end
