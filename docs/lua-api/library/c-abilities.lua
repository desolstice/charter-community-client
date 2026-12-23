---@meta
-- Charter addon API: c-abilities. C_Ability, C_ActionBar, C_Aura and C_Cast: cooldowns, action bars, auras and casts.
-- Generated from the client's source for client version 0.1.12-alpha. Do not edit by hand.
-- Unofficial community-made client, not affiliated with the game's developers.
-- Read with: units, events

---One buff or debuff as returned by C_Aura.GetInfo. All fields are always present after the call.
---@class AuraInfo
---@field id string Aura id (at most 64 characters).
---@field stacks number Stack count, at least 1.
---@field expirationTime number GetTime() clock value (seconds) at which the aura ends; 0 for a permanent aura.
---@field duration number Total duration in seconds.
---@field isHarmful boolean True for a debuff.
---@field isMine boolean True when you applied it.
---@field isPassive boolean True for a passive aura.
---@field absorb number Remaining absorb amount of a shield; 0 for other auras.

---@class C_Ability
C_Ability = {}

---Returns the cooldown of one of your abilities as start time, duration and an enabled flag.
---Needs capability 'abilities.read'; without it the call returns nil.
---Remaining time is start + duration - GetTime().
---Returns nil (a single value) when the id is invalid or the addon lacks the capability. An unknown or ready ability returns 0, 0, true.
---@param ability? GameId Ability id.
---@return number start GetTime() clock value (seconds) at which the cooldown started; 0 when the ability is ready.
---@return number duration Cooldown length in seconds; 0 when the ability is ready.
---@return boolean enabled Always true.
function C_Ability.GetCooldown(ability) end

---Returns the global cooldown as start time and duration.
---Needs capability 'abilities.read'; without it the call returns nil.
---Returns 0, 0 when no data is available. Returns nil when the addon lacks the capability.
---@return number start GetTime() clock value (seconds) at which the global cooldown started; 0 when none.
---@return number duration Length in seconds; 0 when none.
function C_Ability.GetGlobalCooldown() end

---Returns the id of the known ability at a position in the list of known abilities.
---Needs capability 'abilities.read'; without it the call returns nil.
---Returns nil for a missing, non-numeric or out-of-range index, and when the addon lacks the capability.
---The list is valid from PLAYER_LOGIN on. While your files load, before the player is in the world, it is empty (GetKnownCount returns 0 and this returns nil). It changes when abilities are learned: see SPELLS_CHANGED.
---@param index? number 1-based position, 1 to 256.
---@return string? abilityId Ability id (at most 64 characters), or nil.
function C_Ability.GetKnownAt(index) end

---Returns how many abilities you know.
---Needs capability 'abilities.read'; without it the call returns nil.
---Returns nil when the addon lacks the capability.
---@return number count Number of known abilities, capped at 256.
function C_Ability.GetKnownCount() end

---Returns whether you know an ability.
---Needs capability 'abilities.read'; without it the call returns nil.
---Returns false for an invalid id. Only the first 256 known abilities are searched. Returns nil when the addon lacks the capability.
---@param ability? GameId Ability id.
---@return boolean known True when the ability is in your known list.
function C_Ability.IsKnown(ability) end

---Returns whether one of your abilities can be used right now, and why not.
---Needs capability 'abilities.read'; without it the call returns nil.
---An unknown or unavailable ability returns false, false, false.
---An invalid id returns a single false. Returns nil when the addon lacks the capability.
---@param ability? GameId Ability id.
---@return boolean usable True when the ability can be used.
---@return boolean noResource True when you lack the resource.
---@return boolean outOfRange True when the target is out of range.
function C_Ability.IsUsable(ability) end

---@class C_ActionBar
C_ActionBar = {}

---Returns the ability ids of all slots of one action bar as a list.
---Needs capability 'abilities.read'; without it the call returns nil.
---Returns nil for an invalid bar or when the addon lacks the capability.
---The bar number is limited to 12, the slot count to 16.
---@param bar? number 1-based bar number.
---@param out? table Table to reuse. It is cleared and refilled, which avoids creating garbage.
---@return (string|boolean)[]? slots List indexed 1 to the slots per bar; each entry is an ability id or false for an empty slot. This is out when given, otherwise a new table.
function C_ActionBar.GetBar(bar, out) end

---Returns the number of the currently shown action bar.
---Needs capability 'abilities.read'; without it the call returns nil.
---Returns nil when the addon lacks the capability.
---@return number bar 1-based bar number; 0 when no data is available.
function C_ActionBar.GetCurrentBar() end

---Returns the number of action bars.
---Needs capability 'abilities.read'; without it the call returns nil.
---Returns nil when the addon lacks the capability.
---@return number count Bar count, capped at 12.
function C_ActionBar.GetNumBars() end

---Returns the ability id placed in one action bar slot.
---Needs capability 'abilities.read'; without it the call returns nil.
---Returns nil for an out-of-range bar or slot, non-numeric arguments, or when the addon lacks the capability. Limits: 12 bars, 16 slots.
---@param bar? number 1-based bar number.
---@param slot? number 1-based slot number.
---@return string? abilityId Ability id (at most 64 characters), or nil for an empty slot.
function C_ActionBar.GetSlot(bar, slot) end

---Returns the number of slots on each action bar.
---Needs capability 'abilities.read'; without it the call returns nil.
---Returns nil when the addon lacks the capability.
---@return number count Slots per bar, capped at 16.
function C_ActionBar.GetSlotsPerBar() end

---@class C_Aura
C_Aura = {}

---Returns the main values of one buff or debuff on a unit as separate return values.
---Needs capability 'auras.read'; without it the call returns nil.
---Returns nil past the last aura, for an invalid index, or for an unsupported unit. Loop from 1 until the first nil.
---Only player, target and the party members are supported; pet and raid tokens return nil. Party tokens also need the party capability.
---Use C_Aura.GetInfo for passive and absorb data.
---@param unit UnitToken "player", "target" or "party1" to "party4".
---@param index? number 1-based aura position, 1 to 40.
---@return string id Aura id (at most 64 characters).
---@return number stacks Stack count, at least 1.
---@return number expirationTime GetTime() clock value (seconds) at which the aura ends; 0 for a permanent aura.
---@return number duration Total duration in seconds.
---@return boolean isHarmful True for a debuff.
---@return boolean isMine True when you applied it.
function C_Aura.Get(unit, index) end

---Returns how many auras a unit has.
---Needs capability 'auras.read'; without it the call returns nil.
---Pet and raid tokens return 0. Party tokens also need the party capability.
---Returns nil when the addon lacks the auras capability.
---@param unit UnitToken "player", "target" or "party1" to "party4".
---@return number count Aura count, capped at 40; 0 for an invalid or unsupported unit.
function C_Aura.GetCount(unit) end

---Returns one buff or debuff on a unit as a table.
---Needs capability 'auras.read'; without it the call returns nil.
---Returns nil past the last aura, for an invalid index, or for an unsupported unit (pet and raid tokens).
---Party tokens also need the party capability.
---@param unit UnitToken "player", "target" or "party1" to "party4".
---@param index? number 1-based aura position, 1 to 40.
---@param out? table Table to reuse. Its fields are overwritten and other keys are kept, which avoids creating garbage.
---@return AuraInfo? aura The aura, or nil. This is out when given, otherwise a new table.
function C_Aura.GetInfo(unit, index, out) end

---@class C_Cast
C_Cast = {}

---Returns the spell cast or channel that a unit is currently performing.
---Needs capability 'abilities.read'; without it the call returns nil.
---Returns nil when the unit is not casting, the unit is invalid or unsupported (pet and raid tokens), or the addon lacks the capability.
---Party tokens also need the party capability.
---@param unit UnitToken "player", "target" or "party1" to "party4".
---@return string ability Ability id being cast (at most 64 characters).
---@return number startTime GetTime() clock value (seconds) at which the cast started.
---@return number endTime GetTime() clock value (seconds) at which the cast ends.
---@return boolean isChannel True for a channelled cast.
function C_Cast.GetInfo(unit) end
