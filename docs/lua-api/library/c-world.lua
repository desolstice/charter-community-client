---@meta
-- Charter addon API: c-world. C_Map, C_Quest, C_TownQuest, C_Housing and C_Build: map, quests, housing and build mode.
-- Generated from the client's source for client version 0.1.12-alpha. Do not edit by hand.
-- Unofficial community-made client, not affiliated with the game's developers.
-- Read with: events

---State of build mode. Only isActive, snap and isValid are always present; the others are nil when build mode is not active (why is also nil while the placement is valid).
---@class BuildState
---@field isActive boolean True while build mode is active.
---@field piece? string Selected building piece id.
---@field style? string Selected style id.
---@field tool? string Active build tool.
---@field snap boolean True when snapping is on; false when build mode is not active.
---@field isValid boolean True when the current placement is valid; false when build mode is not active.
---@field why? string Reason text when the placement is invalid.

---Your own housing lot. All fields are always present.
---@class HousingLot
---@field id string Lot id.
---@field name string The lot name from the zone data; the lot id when the zone data has no row for it.
---@field isClaimed boolean True when the lot is claimed.
---@field width number Width of the lot rectangle in game units; 0 when the zone data has no row for it.
---@field depth number Depth of the lot rectangle in game units; 0 when the zone data has no row for it.

---Information about the current zone. All fields are always present.
---@class MapInfo
---@field zone string Zone id.
---@field name string Zone display name; the zone id when the zone has no name.
---@field size number Zone size as the world data states it (world units); 0 when unknown.
---@field isIndoor boolean True when the zone is an indoor zone.

---One of your own map pins. All fields are always present.
---@class MapPin
---@field id string Pin id; the 0-based position as text when the pin has no id.
---@field kind string Pin kind; empty string when unknown.
---@field name string Pin label; empty string when unnamed.
---@field x number World x position.
---@field z number World z position.

---One quest log entry. All fields are always present.
---@class QuestEntryInfo
---@field id string Quest id.
---@field name string Quest name; the id when the definition has no name.
---@field level number Quest level; 0 when unknown.
---@field isComplete boolean True when the quest is done and ready to hand in.
---@field isTracked boolean True when the quest is tracked. Currently always false.
---@field numObjectives number Number of objectives, at most 12.

---Summary of the active town quest. All fields are always present.
---@class TownQuestState
---@field town string Town label; empty string when unknown.
---@field pointsHave number Points collected by the town.
---@field pointsNeed number Points the town needs.
---@field questCount number Number of quests in the town quest.
---@field questsDone number Number of those quests that are done.
---@field yourPoints number Your own points; 0 when you are not on the top list.
---@field yourRank number Your rank on the town board, 1 is first; 0 when you are not ranked (not on the top list).

---@class C_Build
C_Build = {}

---Returns the state of build mode.
---Stub: The game does not yet provide build mode state to addons, so isActive is always false.
---Needs capability 'housing.read'; without it the call returns nil.
---Returns a table even when build mode is off (isActive false, piece, style, tool and why nil). Currently build mode always reads as off. Returns nil when the housing.read capability is not granted. The BUILD_MODE_CHANGED event is therefore not expected to fire.
---@param state? BuildState A table to reuse; its fields are overwritten and it is returned (it is not cleared first).
---@return BuildState state Build mode state; always a table.
function C_Build.GetState(state) end

---@class C_Housing
C_Housing = {}

---Returns information about your own housing lot.
---Needs capability 'housing.read'; without it the call returns nil.
---Other players' lots and owners are never exposed. Returns nil when the housing.read capability is not granted. The LOT_CHANGED event fires when the lot changes.
---@param info? HousingLot A table to reuse; its fields are overwritten and it is returned (it is not cleared first).
---@return HousingLot? lot Your lot, or nil when you have none.
function C_Housing.GetOwnLot(info) end

---@class C_Map
C_Map = {}

---Returns the direction and distance to your own corpse.
---Stub: The game does not yet provide corpse data to addons, so this always returns nil.
---Needs capability 'map.read'; without it the call returns nil.
---Designed to return nil when you have no corpse. Currently always returns nil.
---@return number? bearing Bearing in radians, relative to north.
---@return number? distance Distance in metres.
---@return string? zone Zone name of the corpse.
function C_Map.GetCorpse() end

---Returns information about the current zone.
---Needs capability 'map.read'; without it the call returns nil.
---Returns nil when the map.read capability is not granted.
---@param info? MapInfo A table to reuse; its fields are overwritten and it is returned (it is not cleared first).
---@return MapInfo? info Zone information, or nil when no zone data is loaded.
function C_Map.GetMapInfo(info) end

---Returns the number of public points of interest (landmarks) in the current zone.
---Needs capability 'map.read'; without it the call returns nil.
---Returns 0 when no zone data is loaded. Returns nil when the map.read capability is not granted.
---@return number count 0 to 256.
function C_Map.GetNumPOIs() end

---Returns the number of your own map pins.
---Needs capability 'map.read'; without it the call returns nil.
---Returns 0 when there are no pins. Returns nil when the map.read capability is not granted.
---@return number count 0 to 64.
function C_Map.GetNumPins() end

---Returns one public point of interest of the current zone.
---Needs capability 'map.read'; without it the call returns nil.
---The radius of a POI is not returned. Returns a single nil for an index out of range, a non-number index or when the map.read capability is not granted. Only public landmarks are included.
---@param index number Position, 1-based, up to 256.
---@return string kind POI kind; empty string when unknown.
---@return string name POI name; empty string when unnamed.
---@return number x World x position.
---@return number z World z position.
function C_Map.GetPOI(index) end

---Returns one of your own map pins.
---Needs capability 'map.read'; without it the call returns nil.
---Returns nil for a non-number index or when the map.read capability is not granted. The MAP_UPDATE event fires when pins change.
---@param index number Position, 1-based, up to 64.
---@param info? MapPin A table to reuse; its fields are overwritten and it is returned (it is not cleared first).
---@return MapPin? pin The pin, or nil when the index is out of range.
function C_Map.GetPin(index, info) end

---Returns the direction you are facing.
---Needs capability 'map.read'; without it the call returns nil.
---Returns nil when the map.read capability is not granted.
---@return number? facing Facing in radians, or nil when you are not in the world.
function C_Map.GetPlayerFacing() end

---Returns your own world position and facing.
---Needs capability 'map.read'; without it the call returns nil.
---Only your own position is available. There is no event for movement; call it from an OnUpdate handler. Returns a single nil when you are not in the world or the map.read capability is not granted.
---@return number x World x position.
---@return number z World z position.
---@return number facing Facing in radians.
function C_Map.GetPlayerPosition() end

---@class C_Quest
C_Quest = {}

---Returns how many quests you have completed.
---Needs capability 'quests.read'; without it the call returns nil.
---Returns nil when the quests.read capability is not granted.
---@return number count Number of completed quests.
function C_Quest.GetCompletedCount() end

---Returns one entry of your quest log.
---Partial: isTracked is always false because the tracked set is not available to addons.
---Needs capability 'quests.read'; without it the call returns nil.
---Returns nil for a non-number index or when the quests.read capability is not granted. The QUEST_LOG_UPDATE and QUEST_PROGRESS events tell you when to re-read.
---@param index number Log position, 1-based, up to 64.
---@param info? QuestEntryInfo A table to reuse; its fields are overwritten and it is returned (it is not cleared first).
---@return QuestEntryInfo? entry The log entry, or nil when the index is out of range.
function C_Quest.GetEntryInfo(index, info) end

---Returns the number of quests in your quest log.
---Needs capability 'quests.read'; without it the call returns nil.
---Returns nil when the quests.read capability is not granted.
---@return number count 0 to 64.
function C_Quest.GetNumLogEntries() end

---Returns the progress of one objective of a quest in your log.
---Needs capability 'quests.read'; without it the call returns nil.
---The objective kind is not returned. Returns a single nil for an index out of range, a non-number argument or when the quests.read capability is not granted.
---@param questIndex number Log position, 1-based, up to 64.
---@param objectiveIndex number Objective position, 1-based, up to 12.
---@return string text Objective label.
---@return number have Progress so far.
---@return number need Amount required, at least 1.
---@return boolean done True when have is at least need.
function C_Quest.GetObjective(questIndex, objectiveIndex) end

---Tells whether you have completed a quest.
---Needs capability 'quests.read'; without it the call returns nil.
---The list of completed quests is never exposed; ask per id or use GetCompletedCount. Returns false for an invalid id. Returns nil when the quests.read capability is not granted.
---@param questId GameId Quest id.
---@return boolean completed True when the quest is in your completed list.
function C_Quest.IsCompleted(questId) end

---@class C_TownQuest
C_TownQuest = {}

---Returns the number of quests listed on the town board.
---Needs capability 'quests.read'; without it the call returns nil.
---Returns 0 when there is no active town quest. Returns nil when the quests.read capability is not granted.
---@return number count 0 to 32.
function C_TownQuest.GetNumQuests() end

---Returns one quest of the town board.
---Needs capability 'quests.read'; without it the call returns nil.
---Returns a single nil for an index out of range, a non-number index or when the quests.read capability is not granted.
---@param index number Position, 1-based, up to 32.
---@return string name Quest name.
---@return boolean isDone True when the quest is done.
---@return number have Progress summed over the quest's objectives.
---@return number need Required amount summed over the quest's objectives.
function C_TownQuest.GetQuest(index) end

---Returns the progress summary of the active town quest.
---Needs capability 'quests.read'; without it the call returns nil.
---Contributor names and ids of other players are never exposed. Returns nil when the quests.read capability is not granted. The TOWN_QUEST_UPDATE event fires when progress changes.
---@param state? TownQuestState A table to reuse; its fields are overwritten and it is returned (it is not cleared first).
---@return TownQuestState? state The summary, or nil when there is no active town quest.
function C_TownQuest.GetState(state) end
