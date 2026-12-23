---@meta
-- Charter addon API: combat. Combat events and the Combat* functions for damage meters and fight tracking.
-- Generated from the client's source for client version 0.1.12-alpha. Do not edit by hand.
-- Unofficial community-made client, not affiliated with the game's developers.
-- Read with: events, units

---Returns how many combat events were lost since the session started: over the per-frame delivery cap or pushed out of a full event queue.
---At most 256 COMBAT_EVENT deliveries into Lua per frame; the rest are dropped and counted here.
---The counter is shared by all addons and is not per addon.
---@return number count total dropped events
function CombatDroppedCount() end

---Returns the id of the current fight, or of the last fight while none is running.
---The same id is passed to COMBAT_FIGHT_START and COMBAT_FIGHT_END.
---@return number fightId fight id; 0 before any fight happened (the first fight uses the next id)
function CombatGetFightId() end

---Returns which combat events are delivered: only your group, or also units nearby.
---The scope is a player setting that addons cannot change.
---With "group", only events where you, your pet or a group member is source or target are delivered. With "nearby", events between other units are delivered too, marked by the Nearby flag.
---COMBAT_EVENT payload, in order after self and the event name: srcGuid (string?), dstGuid (string?), kind ("damage", "heal", "absorb", "miss" or "death"), amount (number), ability (string?, the ability id, not its name; use GetAbilityInfo(ability) for the name), crit (boolean), flags (number, bit mask), time (number, seconds, same clock as GetTime).
---flags bits: 1 source is you, 2 source is a group member, 4 source is a pet, 8 target is you, 16 target is a group member, 32 target is a pet, 64 neither side is you or your pet, 128 neither side is in your group (nearby scope only), 256 dodge, 512 parry, 1024 resist, 2048 other avoidance, 4096 interrupted.
---srcGuid and dstGuid are nil when the client does not know the unit. Use CombatGetUnitInfo(guid) to look up a name and class.
---@return "group"|"nearby" scope "group" (default) or "nearby"
function CombatGetScope() end

---Returns the state of the current combat fight.
---A fight starts on the first damage or miss event in scope and ends after a quiet period or a zone change. Heals and absorbs alone do not start a fight.
---While a fight runs, duration is the time from its first hostile event to now (it still counts the quiet seconds before the fight is declared over). After the fight, duration is the last fight's length, the same value COMBAT_FIGHT_END delivers, which ends at the last event and excludes the quiet gap. For DPS of a finished fight divide by that value.
---@return boolean inFight true while a fight is running
---@return number fightId current fight id, or the last fight's id while none runs
---@return number startTime fight start time in seconds (same clock as GetTime); 0 when no fight is running
---@return number duration seconds since the fight started, or the last fight's duration while none runs
function CombatGetState() end

---Looks up what the client learned about a unit from combat events.
---Returns nil when guid is not a string or the unit was never seen in a combat event.
---At most 512 units are remembered; when the table fills it is cleared and rebuilt from new events.
---@param guid? string unit id as received in COMBAT_EVENT or from UnitGUID
---@return string? name unit name
---@return string? classId class id, see GetClassInfo
---@return boolean isPlayer true for player characters
---@return boolean isGroupMember true for you and your group members; false for pets
---@return boolean isPet true for pets
---@return string? ownerGuid unit id of the owner when known
function CombatGetUnitInfo(guid) end
