---@meta
-- Charter addon API: c-content. C_Content, C_Locale and the item, ability and class info functions: game definitions, strings and fonts.
-- Generated from the client's source for client version 0.1.12-alpha. Do not edit by hand.
-- Unofficial community-made client, not affiliated with the game's developers.
-- Read with: constants

---Ability definition returned by C_Content.GetInfo("ability", id). Fields marked optional are missing when the definition has no value.
---@class ContentAbilityInfo
---@field id string The id that was asked for.
---@field kind string Always "ability".
---@field contentKind string Always "ability": the definition kind that was asked for.
---@field name string Display name; the id when the definition has no name.
---@field icon string Icon id.
---@field isGround boolean True for ground targeted abilities.
---@field isPassive boolean True for passive abilities.
---@field onGcd boolean True when the ability triggers the global cooldown.
---@field description? string Description text.
---@field school? string Damage school id (see C_Locale.GetString school keys).
---@field target? string Target type from the definition.
---@field class? string Class id the ability belongs to.
---@field level? number Level required.
---@field cost? number Resource cost.
---@field staminaCost? number Stamina cost.
---@field cooldown? number Cooldown in seconds.
---@field castTime? number Cast time in seconds.
---@field range? number Range from the definition.

---Effect (buff or debuff) definition returned by C_Content.GetInfo("effect", id). Fields marked optional are missing when the definition has no value.
---@class ContentEffectInfo
---@field id string The id that was asked for.
---@field kind string Always "effect", also when the kind was passed as "aura".
---@field contentKind string Always "effect": the definition kind that was asked for.
---@field name string Display name; the id when the definition has no name.
---@field icon string Icon id; equal to the effect id.
---@field description? string Description text.
---@field category? string Effect category from the definition.
---@field harmful? boolean True for debuffs.
---@field hideIcon? boolean True when the default UI hides the icon.
---@field duration? number Duration in seconds.
---@field stack? number Maximum stacks.

---Item definition returned by C_Content.GetInfo("item", id). Fields marked optional are missing when the definition has no value.
---@class ContentItemInfo
---@field id string The id that was asked for.
---@field kind string The item's own kind from its definition (for example a tool kind) when it has one, otherwise "item".
---@field contentKind string Always "item": the definition kind that was asked for.
---@field name string Display name.
---@field rarity string Rarity id, "common" when the definition has none. Rarity labels are available as C_Locale.GetString("rarity.<id>").
---@field icon string Icon id; equal to the item id.
---@field description? string Description text.
---@field stack? number Maximum stack size.
---@field unique? boolean True when the character can hold only one.
---@field bound? boolean True when the item binds.
---@field questItem? boolean True for quest items.
---@field tier? number Tool or item tier.
---@field power? number Item power value from the definition.
---@field slot? ContainerEquipSlot Equipment slot; only for equippable items.
---@field level? number Required level; only for equippable items.
---@field weapon? ContentWeaponInfo Weapon data; only for equippable weapons.
---@field stats? table<string, number> Stat bonuses by stat name (for example strength); only for equippable items. Only numeric entries are copied.
---@field use? ContentUseInfo Use effects; only for usable items.

---Kind of a content definition. Case does not matter; "aura" is accepted as another name for "effect".
---@alias ContentKind
---| "item"
---| "ability"
---| "effect"
---| "aura"
---| "quest"

---Quest definition returned by C_Content.GetInfo("quest", id). Fields marked optional are missing when the definition has no value.
---@class ContentQuestInfo
---@field id string The id that was asked for.
---@field kind string Always "quest".
---@field contentKind string Always "quest": the definition kind that was asked for.
---@field name? string Display name.
---@field description? string Quest text.
---@field level? number Quest level.
---@field scope? string Quest scope from the definition.
---@field timing? string Quest timing from the definition.
---@field rewards? ContentQuestRewards Rewards.
---@field objectives? string[] Objective labels in order (1-based list), at most 12 entries.

---The rewards table of a quest definition. Every field is missing when the definition has no value.
---@class ContentQuestRewards
---@field xp? number Experience reward.
---@field coin? number Coin reward in copper.
---@field townPoints? number Town quest points reward.

---Style of one tooltip line returned by C_Content.GetTooltipLines.
---@alias ContentTooltipStyle
---| "normal"
---| "title"
---| "gain"
---| "loss"
---| "dim"
---| "accent"

---The use table of an item definition (sub table 'use'). Present only for usable items. Every field is missing when the definition has no value.
---@class ContentUseInfo
---@field food? number Health restored over time by eating.
---@field heal? number Instant healing.
---@field mana? number Mana restored.
---@field cooldown? number Use cooldown in seconds.

---The weapon table of an item definition (sub table 'weapon'). Present only for weapon items. Every field is missing when the definition has no value.
---@class ContentWeaponInfo
---@field kind? string Weapon kind.
---@field min? number Minimum damage.
---@field max? number Maximum damage.
---@field speed? number Attack speed value from the definition.
---@field range? number Attack range from the definition.

---Named font role of the game's font set, as returned by C_Locale.GetFontRoles. Case does not matter when a role is passed to a font function.
---@alias LocaleFontRole
---| "body"
---| "bodyMedium"
---| "bodyBold"
---| "extrabold"
---| "italic"
---| "display"
---| "displayBold"
---| "title"

---Formats a number with a K, M, B or T suffix, e.g. 1500 becomes "1.5K".
---Below 1000 the result is the rounded integer without suffix.
---K from 1000, M from 1e6, B from 1e9, T from 1e12. One decimal place is kept, none when the scaled value is 100 or more.
---Negative numbers keep their sign. Output does not depend on the locale.
---@param value? number number to format; anything else counts as 0
---@return string text abbreviated text
function AbbreviateNumber(value) end

---@class C_Content
C_Content = {}

---Returns how many definitions of a kind exist.
---Needs capability 'content.read'; without it the call returns nil.
---Returns 0 for an unknown kind or when no content is loaded. Returns nil when the capability is not granted. For items the count includes tool definitions.
---@param kind ContentKind Definition kind.
---@return number count Number of definitions, 0 to 200000.
function C_Content.GetCount(kind) end

---Returns the id of the definition at a position in the stable list of a kind. Use with GetCount to iterate.
---Needs capability 'content.read'; without it the call returns nil.
---Returns nil for an unknown kind, an index below 1 or above the limit, an index past the end, a non-number index or a missing capability. The order stays the same while GetVersion(kind) does not change.
---@param kind ContentKind Definition kind.
---@param index number Position, 1-based, up to 200000.
---@return string? id Definition id, or nil when out of range.
function C_Content.GetIdAt(kind, index) end

---Returns the definition of an item, ability, effect or quest as a table of whitelisted fields.
---Needs capability 'content.read'; without it the call returns nil.
---Returns nil for an unknown kind, an invalid id, an unknown definition or when the capability is not granted. When the definition is unknown the reuse table has still been cleared.
---kind field of the result is the canonical kind: item, ability, effect or quest. The item's own 'kind' value from its definition is overwritten, so it is not available.
---A result has at most 96 fields. Long text is cut and control characters are removed. Fields without a value in the definition are missing, not false or 0.
---@param kind ContentKind Which definition table to read; case does not matter. "aura" is the same as "effect".
---@param id GameId Definition id.
---@param info? table A table to reuse; it is cleared (sub tables are recycled) and refilled and returned.
---@return ContentItemInfo|ContentAbilityInfo|ContentEffectInfo|ContentQuestInfo? info The definition; the type depends on kind. Always has id and kind.
function C_Content.GetInfo(kind, id, info) end

---Returns the colour the default UI uses for an item quality.
---Needs capability 'content.read'; without it the call returns nil.
---Colours: poor grey, common near white, uncommon green, rare blue, epic purple, legendary orange. Returns a single nil when the capability is not granted.
---@param quality? number 0 poor, 1 common, 2 uncommon, 3 rare, 4 epic, 5 legendary. Clamped to 0..5; defaults to 1 when missing or not a number.
---@return number r Red, 0..1.
---@return number g Green, 0..1.
---@return number b Blue, 0..1.
function C_Content.GetQualityColor(quality) end

---Returns the text lines the default hover card shows for a definition, with a style per line.
---Needs capability 'content.read'; without it the call returns nil.
---Returns a single nil for an unknown kind, an invalid id, an unknown definition or when the capability is not granted. The reuse tables are not touched in that case.
---Currently the first line has style "title" and every other line has style "normal"; the other styles are defined but not produced yet.
---Line text is plain text without color codes.
---@param kind ContentKind Definition kind.
---@param id GameId Definition id.
---@param lines? string[] A table to reuse for the text lines; cleared and refilled.
---@param styles? ContentTooltipStyle[] A table to reuse for the line styles; cleared and refilled.
---@return string[]? lines Text lines, 1-based; the first line is the name. At most 40.
---@return ContentTooltipStyle[]? styles Style of each line, same indexes as lines.
function C_Content.GetTooltipLines(kind, id, lines, styles) end

---Returns a number that changes when the definition table of a kind is replaced (for example by new zone content).
---Needs capability 'content.read'; without it the call returns nil.
---Use it to know when cached results of GetInfo, GetCount and GetIdAt are stale. Returns nil when the capability is not granted.
---@param kind ContentKind Definition kind.
---@return number version Opaque version number; compare for equality only. 0 when unknown or no content is loaded.
function C_Content.GetVersion(kind) end

---@class C_Locale
C_Locale = {}

---Formats an amount of coin as text.
---Needs capability 'locale.read'; without it the call returns nil.
---The game shows coin as plain copper with thousands separators. Returns nil when the argument is not a number or the locale.read capability is not granted.
---@param copper number Amount in copper. Negative values count as 0; fractions are rounded down.
---@return string? text For example "1,234 copper".
function C_Locale.GetCoinText(copper) end

---Returns the names of the font roles of the game's font set.
---Needs capability 'locale.read'; without it the call returns nil.
---A role is a name, never a file path; font functions that take a font accept these names. Returns nil when the locale.read capability is not granted.
---@param roles? LocaleFontRole[] A table to reuse; it is cleared and filled and returned.
---@return LocaleFontRole[] roles 1-based list: body, bodyMedium, bodyBold, extrabold, italic, display, displayBold, title.
function C_Locale.GetFontRoles(roles) end

---Returns the game's locale code.
---Needs capability 'locale.read'; without it the call returns nil.
---Always "enUS": the game has no language setting and is English only, so this is the real locale, not a placeholder. Returns nil when the locale.read capability is not granted. The LOCALE_CHANGED event fires when the locale changes.
---@return string locale Locale code such as "enUS".
function C_Locale.GetLocale() end

---Returns a shared label of the game by key.
---Needs capability 'locale.read'; without it the call returns nil.
---Currently every label is English (for example slot.ring1 and slot.ring2 both give "Ring", ui.coin gives "copper"). Returns nil for an empty or too long key, a non-string argument, an unknown key or when the locale.read capability is not granted.
---@param key string Label key, 1 to 64 characters. Known keys: rarity.poor, rarity.common, rarity.uncommon, rarity.rare, rarity.epic, rarity.legendary; slot.weapon, slot.offhand, slot.head, slot.chest, slot.hands, slot.legs, slot.feet, slot.neck, slot.back, slot.ring1, slot.ring2, slot.tool; stat.strength, stat.spirit, stat.dexterity, stat.armor, stat.crit, stat.haste, stat.hit, stat.dodge, stat.parry, stat.block; school.physical, school.fire, school.frost, school.nature, school.arcane, school.shadow, school.holy; ui.coin, ui.level, ui.cooldown, ui.cast, ui.range.
---@return string? text English label, or nil for an unknown key.
function C_Locale.GetString(key) end

---Formats a number rounded to an integer with comma thousands separators, e.g. 1234567 becomes "1,234,567".
---Values of 1e15 or more are written in exponent form.
---Output does not depend on the locale.
---@param value? number number to format; anything else counts as 0
---@return string text formatted text
function FormatNumber(value) end

---Returns the version of the addon API.
---@return number major major version 1; changes when something breaks
---@return number minor minor version 1; changes when something is added
function GetAPIVersion() end

---Returns display data for an ability by id.
---Returns nil for an invalid id (see GameId) or an unknown ability.
---Name and icon are cut to 64 characters, school to 32.
---@param abilityId GameId ability id
---@return string name ability name
---@return string icon icon id; pass it to Texture:SetTexture
---@return string school damage school name
function GetAbilityInfo(abilityId) end

---Returns name, colour and id of a class, selected by 1-based index or by class id.
---Returns nil for an out-of-range index, an unknown id or any other argument type.
---Loops index 1 up to the class count to list all classes.
---@param classIndexOrId? number|string 1-based class index, or a class id (case-insensitive)
---@return string name class display name
---@return number r red, 0..1
---@return number g green, 0..1
---@return number b blue, 0..1
---@return string classId class id as used by UnitClass and RAID_CLASS_COLORS
function GetClassInfo(classIndexOrId) end

---Returns display data for an item by id.
---Returns nil for an invalid id (see GameId) or an unknown item.
---Name and icon are cut to 64 characters, itemType to 32.
---@param itemId GameId item id
---@return string name item name
---@return string icon icon id; pass it to Texture:SetTexture
---@return number quality quality number as the game defines it
---@return string itemType item type name
function GetItemInfo(itemId) end

---Returns the game's locale code. Same as C_Locale.GetLocale.
---Needs capability 'locale.read'; without it the call returns nil.
---Always "enUS": the game has no language setting and is English only, so this is the real locale, not a placeholder. Returns nil when the locale.read capability is not granted.
---@return string locale Locale code such as "enUS".
function GetLocale() end

---Returns the name of the sub-area you are in.
---Cut to 128 characters.
---Computed from your position and the points of interest of the zone, so it can change without any event while you move; poll it (for example from a ticker). Empty string before the world data is available, including while your files load.
---@return string subZone sub-zone name; empty string when none
function GetSubZoneText() end

---Returns the name of the zone you are in.
---Cut to 128 characters.
---Returns an empty string until the game has told the client the current zone, which includes the time while your files load. Normally it has a value at PLAYER_LOGIN; do not assume it, and refresh on ZONE_CHANGED.
---@return string zone zone name; empty string when unknown
function GetZoneText() end

---Formats a number of seconds as M:SS, or H:MM:SS from one hour.
---Negative values become 0; values above 359999 are clamped to 99:59:59. Fractions are truncated.
---@param seconds? number seconds; anything else counts as 0
---@return string text formatted time, e.g. "1:05" or "1:02:03"
function SecondsToTime(seconds) end
