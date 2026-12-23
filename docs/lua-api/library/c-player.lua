---@meta
-- Charter addon API: c-player. C_Player, C_Party and C_Input: own character, party roster and modifier keys.
-- Generated from the client's source for client version 0.1.12-alpha. Do not edit by hand.
-- Unofficial community-made client, not affiliated with the game's developers.
-- Read with: units, events

---One other party member as returned by C_Party.GetMemberInfo. All fields are always present after the call.
---@class PartyMemberInfo
---@field name string Display name (control characters stripped, at most 64 characters).
---@field class string Class id (at most 32 characters).
---@field level number Level, 0 or more.
---@field isOnline boolean The member is online.
---@field isLeader boolean The member is the party leader.
---@field isDead boolean The member is dead.
---@field health number Current health.
---@field healthMax number Maximum health.
---@field power number Current resource amount.
---@field powerMax number Maximum resource amount.
---@field powerType string Resource id such as "mana" or "rage" (at most 24 characters).

---Own preference flags as returned by C_Player.GetFlags. All fields are always present after the call.
---@class PlayerFlags
---@field noAutoPickup boolean Automatic pickup is off.
---@field targetAttackers boolean Automatically target attackers.
---@field oneClickBuild boolean One-click build is on.
---@field instantLoot boolean Instant loot is on.
---@field mineGameOff boolean The mining mini game is off.
---@field hideOnMap boolean The character is hidden on the map.

---Own character stats as returned by C_Player.GetStats. All fields are always present after the call.
---@class PlayerStats
---@field strength number Strength.
---@field spirit number Spirit.
---@field dexterity number Dexterity.
---@field armor number Armor.
---@field crit number Crit value.
---@field critMult number Crit damage multiplier.
---@field healCritMult number Crit multiplier for heals.
---@field haste number Haste value.
---@field hit number Hit value.
---@field dodge number Dodge value.
---@field parry number Parry value.
---@field block number Block value (chance).
---@field blockValue number Amount absorbed by a block.
---@field resist table<string, number> Resistance per school, keyed by school id. Holds at most 16 schools; schools without a name are skipped.

---@class C_Input
C_Input = {}

---Returns whether the Alt key is held.
---Needs capability 'input.read'; without it the call returns nil.
---Returns nil when the addon lacks the capability.
---@return boolean down True while Alt is held.
function C_Input.IsAltKeyDown() end

---Returns whether the Control key is held.
---Needs capability 'input.read'; without it the call returns nil.
---Returns nil when the addon lacks the capability.
---@return boolean down True while Control is held.
function C_Input.IsControlKeyDown() end

---Returns whether the mouse is locked to the camera.
---Needs capability 'input.read'; without it the call returns nil.
---Returns nil when the addon lacks the capability.
---@return boolean locked True while the mouse is locked to the camera.
function C_Input.IsMouseLocked() end

---Returns whether photo mode is active.
---Needs capability 'input.read'; without it the call returns nil.
---Returns nil when the addon lacks the capability.
---@return boolean active True while photo mode is on.
function C_Input.IsPhotoModeActive() end

---Returns whether the pointer is over a UI element.
---Needs capability 'input.read'; without it the call returns nil.
---Returns nil when the addon lacks the capability.
---@return boolean over True while the pointer is over a UI element.
function C_Input.IsPointerOverUI() end

---Returns whether the Shift key is held.
---Needs capability 'input.read'; without it the call returns nil.
---Returns nil when the addon lacks the capability. There is no function that reports other keys.
---@return boolean down True while Shift is held.
function C_Input.IsShiftKeyDown() end

---Returns whether the player is typing into a text field.
---Needs capability 'input.read'; without it the call returns nil.
---Returns nil when the addon lacks the capability.
---@return boolean typing True while a text field has keyboard focus.
function C_Input.IsTypingText() end

---@class C_Party
C_Party = {}

---Returns who leads the party.
---Needs capability 'party.read'; without it the call returns nil.
---Also returns nil when the addon lacks the capability.
---@return number? leader 0 when you lead, 1 to 4 for the member party1 to party4, nil when not in a party or unknown.
function C_Party.GetLeader() end

---Returns data about one other party member as a table.
---Needs capability 'party.read'; without it the call returns nil.
---Returns nil for an index outside the current member count, a non-numeric index, or when the addon lacks the capability.
---@param index? number 1 to 4; 1 is party1. You are not in the list.
---@param out? table Table to reuse. Its fields are overwritten and other keys are kept, which avoids creating garbage.
---@return PartyMemberInfo? member The member, or nil. This is out when given, otherwise a new table.
function C_Party.GetMemberInfo(index, out) end

---Returns how many other members the party has (you are not counted).
---Needs capability 'party.read'; without it the call returns nil.
---Returns nil when the addon lacks the capability.
---@return number count 0 to 4.
function C_Party.GetNumMembers() end

---Returns whether you are the party leader.
---Needs capability 'party.read'; without it the call returns nil.
---Returns nil when the addon lacks the capability.
---@return boolean isLeader True when you lead the party.
function C_Party.IsLeader() end

---@class C_Player
C_Player = {}

---Returns the remaining breath while underwater.
---Needs capability 'player.read'; without it the call returns nil.
---Returns nil when there is no character in the world or the addon lacks the capability. There is no event for breath; poll it.
---@return number breath Seconds of breath left.
---@return number breathMax Maximum breath in seconds.
---@return boolean underwater True while the character is underwater.
function C_Player.GetBreath() end

---Returns your own preference flags as a table.
---Needs capability 'player.read'; without it the call returns nil.
---Returns nil when there is no character in the world or the addon lacks the capability.
---@param out? table Table to reuse. Its fields are overwritten and other keys are kept, which avoids creating garbage.
---@return PlayerFlags? flags The flags. This is out when given, otherwise a new table.
function C_Player.GetFlags(out) end

---Returns the character's grace value as reported by the game.
---Needs capability 'player.read'; without it the call returns nil.
---Returns nil when the addon lacks the capability.
---@return number grace Grace value; 0 when there is no character in the world.
function C_Player.GetGrace() end

---Returns your character level.
---Needs capability 'player.read'; without it the call returns nil.
---Returns nil when the addon lacks the capability.
---@return number level Level; 0 when there is no character in the world.
function C_Player.GetLevel() end

---Returns your coin in copper.
---Needs capability 'player.read'; without it the call returns nil.
---Returns nil when the addon lacks the capability.
---@return number copper Whole copper, 0 or more; 0 when there is no character in the world.
function C_Player.GetMoney() end

---Returns your resource type (mana, rage and so on) with its display colour.
---Needs capability 'player.read'; without it the call returns nil.
---Returns nil when there is no character, no resource type, or the addon lacks the capability.
---Returns only the type and colour, not the current or maximum amount.
---@return string typeId Resource id such as "mana" or "rage" (at most 24 characters).
---@return string name Display name (at most 32 characters).
---@return number r Red, 0..1.
---@return number g Green, 0..1.
---@return number b Blue, 0..1.
function C_Player.GetPowerType() end

---Returns your stamina (the sprint resource).
---Needs capability 'player.read'; without it the call returns nil.
---Returns nil when there is no character in the world or the addon lacks the capability. There is no event for stamina; poll it.
---@return number value Current stamina.
---@return number max Maximum stamina.
---@return boolean winded True while the character is winded.
function C_Player.GetStamina() end

---Returns one stat of your character by name.
---Needs capability 'player.read'; without it the call returns nil.
---Returns nil for an unknown name, a non-string argument, when there is no character in the world, or when the addon lacks the capability. Resistances are only available through C_Player.GetStats.
---@param name? "strength"|"spirit"|"dexterity"|"armor"|"crit"|"critMult"|"healCritMult"|"haste"|"hit"|"dodge"|"parry"|"block"|"blockValue" Stat name; case does not matter.
---@return number? value The stat value.
function C_Player.GetStat(name) end

---Returns all your stats, including resistances, as a table.
---Needs capability 'player.read'; without it the call returns nil.
---Returns nil when there is no character in the world or the addon lacks the capability.
---If out already holds a table in the resist field, that table is cleared and refilled.
---@param out? table Table to reuse. Its fields are overwritten and other keys are kept, which avoids creating garbage.
---@return PlayerStats? stats The stats. This is out when given, otherwise a new table.
function C_Player.GetStats(out) end

---Returns your active title.
---Needs capability 'player.read'; without it the call returns nil.
---Returns nil when no title is set, there is no character in the world, or the addon lacks the capability.
---@return string titleId Title id (at most 48 characters).
---@return string titleName Display name (at most 64 characters); the id when no name is known.
function C_Player.GetTitle() end

---Returns your experience values.
---Needs capability 'player.read'; without it the call returns nil.
---Returns nil when there is no character in the world or the addon lacks the capability.
---@return number xp Current experience.
---@return number xpToNextLevel Experience needed for the next level.
---@return number restedXp Rested experience.
function C_Player.GetXP() end

---Returns whether your character is dead and how long until it may rise.
---Needs capability 'player.read'; without it the call returns nil.
---Returns a single false when there is no character in the world. Returns nil when the addon lacks the capability.
---@return boolean dead True while dead.
---@return number secondsUntilRise Seconds until the character may rise; 0 when not waiting.
function C_Player.IsDead() end
