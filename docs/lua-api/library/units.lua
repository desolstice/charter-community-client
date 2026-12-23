---@meta
-- Charter addon API: units. Unit* functions, group queries and unit tokens.
-- Generated from the client's source for client version 0.1.12-alpha. Do not edit by hand.
-- Unofficial community-made client, not affiliated with the game's developers.
-- Read with: events, shared-types

---Returns the number of members in your group.
---The result is limited to 40.
---@return number count group size including you; 0 when not in a group
function GetNumGroupMembers() end

---Returns whether the player is in combat.
---@return boolean inCombat true while in combat
function InCombat() end

---Returns whether you are in a group.
---@return boolean inGroup true when the group has members
function IsInGroup() end

---Returns whether your group is a raid.
---@return boolean inRaid true in a raid group
function IsInRaid() end

---Returns whether the unit is in combat.
---Returns false for an invalid token or a unit that does not exist.
---@param unit UnitToken unit token
---@return boolean inCombat true when in combat
function UnitAffectingCombat(unit) end

---Returns the class name and class id of a unit.
---Returns nil, nil for an invalid token, a missing unit or a unit without a class (for example most creatures).
---If the class id is not in the class list, className equals classId.
---@param unit UnitToken unit token
---@return string? className class display name
---@return string? classId class id, key of RAID_CLASS_COLORS
function UnitClass(unit) end

---Returns whether the unit token refers to an existing unit.
---Returns false for an invalid token. Only the tokens listed in UnitToken are accepted; party tokens go up to party4 and raid tokens up to raid40.
---@param unit UnitToken unit token
---@return boolean exists true when the unit exists
function UnitExists(unit) end

---Returns an opaque id for the unit, usable to compare units and with CombatGetUnitInfo.
---Returns nil for an invalid token or a missing unit.
---The ids are random per session: they are stable within a session but must not be saved or sent to other players.
---@param unit UnitToken unit token
---@return string? guid id of the form "Unit-" followed by 16 hex digits, or nil
function UnitGUID(unit) end

---Returns the current health of the unit.
---@param unit UnitToken unit token
---@return number health current health; 0 when the unit is unknown
function UnitHealth(unit) end

---Returns the maximum health of the unit.
---@param unit UnitToken unit token
---@return number healthMax maximum health; 0 when the unit is unknown
function UnitHealthMax(unit) end

---Returns whether the unit is dead.
---@param unit UnitToken unit token
---@return boolean isDead true when dead; false for an unknown unit
function UnitIsDead(unit) end

---Returns whether the unit is friendly to you.
---@param unit UnitToken unit token
---@return boolean isFriend true when friendly; false for an unknown unit
function UnitIsFriend(unit) end

---Returns whether the unit is a player character.
---@param unit UnitToken unit token
---@return boolean isPlayer true for a player; false otherwise or when unknown
function UnitIsPlayer(unit) end

---Returns whether two unit tokens refer to the same unit.
---Returns false when either token is invalid or the unit does not exist.
---@param unit1 UnitToken first unit token
---@param unit2 UnitToken second unit token
---@return boolean same true when both exist and are the same unit
function UnitIsUnit(unit1, unit2) end

---Returns the level of the unit.
---@param unit UnitToken unit token
---@return number level unit level; 0 when the unit is unknown
function UnitLevel(unit) end

---Returns the name of the unit.
---Returns nil for an invalid token, a missing unit or an unnamed unit. Cut to 64 characters.
---UnitName("player") is valid from PLAYER_LOGIN on; while your files load, before the player is in the world, it can still be nil.
---@param unit UnitToken unit token
---@return string? name unit name, or nil
function UnitName(unit) end

---Returns the current power (resource) of the unit.
---Every class has one resource in this game, so a powerType other than that resource (or a value that is not a string) returns 0. Only your own character's resource id is known to addons: with a powerType, party, target and pet units always read 0; without one they return what the game shows. Stamina and breath are not powers here: use C_Player.
---@param unit UnitToken unit token
---@param powerType? string Resource id, for example the first value of C_Player.GetPowerType(). Case does not matter. Omit (or nil) for the unit's own resource.
---@return number power current power; 0 when the unit is unknown, or when powerType is not the unit's resource
function UnitPower(unit, powerType) end

---Returns the maximum power (resource) of the unit.
---Same rules as UnitPower for the powerType argument.
---@param unit UnitToken unit token
---@param powerType? string Resource id as for UnitPower; omit for the unit's own resource.
---@return number powerMax maximum power; 0 when the unit is unknown, or when powerType is not the unit's resource
function UnitPowerMax(unit, powerType) end
