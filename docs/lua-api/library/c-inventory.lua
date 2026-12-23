---@meta
-- Charter addon API: c-inventory. C_Container: bags, equipment, tools and open containers.
-- Generated from the client's source for client version 0.1.12-alpha. Do not edit by hand.
-- Unofficial community-made client, not affiliated with the game's developers.
-- Read with: events, shared-types

---Name of an equipment slot, as used by C_Container.GetEquippedItem and as keys of C_Container.GetEquipment.
---@alias ContainerEquipSlot
---| "weapon"
---| "offhand"
---| "head"
---| "chest"
---| "hands"
---| "legs"
---| "feet"
---| "neck"
---| "back"
---| "ring1"
---| "ring2"
---| "tool"

---The container currently open in the default UI (a chest, a corpse's loot). All fields are always present.
---@class ContainerOpenInfo
---@field name string Display name of the container.
---@field numSlots number Number of slots, capped at 200.
---@field isLoot boolean True when the container is loot rather than a chest.

---One filled bag or container slot. All fields are always present.
---@class ContainerSlotInfo
---@field itemId string Item id in the slot.
---@field count number Stack size, at least 0 (normally 1 or more).
---@field isStarred boolean True when the stack is marked with a star.
---@field isGift boolean True when the stack is a gift.
---@field isCrafted boolean True when the stack was crafted by someone. The crafter is never exposed.
---@field progress number 0 to 1 for items that progress over time (growing, cooking); 0 for all other items.

---@class C_Container
C_Container = {}

---Returns which bag slots changed since this addon last called this function. The first call returns every filled slot.
---Needs capability 'inventory.read'; without it the call returns nil.
---Each addon has its own 'since last call' mark, so use this inside a BAG_UPDATE handler (its argument is the number of changed slots). When the bag size changes, every slot counts as changed. A slot that becomes empty is also reported. Returns a single nil when the capability is not granted.
---@param slots? number[] A table to reuse; it is cleared and filled and returned.
---@return number count Number of changed slots.
---@return number[] slots List of changed 1-based slot numbers in ascending order.
function C_Container.GetDirtySlots(slots) end

---Returns all worn items as a table from slot name to item id. Empty slots are left out.
---Needs capability 'inventory.read'; without it the call returns nil.
---Returns an empty table when no inventory data is available. Returns nil when the capability is not granted (the reuse table is not touched).
---@param equipment? table<ContainerEquipSlot, string> A table to reuse; it is cleared and filled and returned.
---@return table<ContainerEquipSlot, string> equipment For example {weapon = "bronze_sword", head = "leather_cap"}.
function C_Container.GetEquipment(equipment) end

---Returns the item id worn in one equipment slot.
---Needs capability 'inventory.read'; without it the call returns nil.
---Returns nil for an unknown slot name, a non-string argument or a missing capability.
---@param slotName ContainerEquipSlot Equipment slot name; case does not matter.
---@return string? itemId Item id, or nil when the slot is empty or unknown.
function C_Container.GetEquippedItem(slotName) end

---Returns the total number of an item across all bag slots.
---Needs capability 'inventory.read'; without it the call returns nil.
---Returns 0 for an invalid id or when no inventory data is available. Counts bags only, not worn equipment. Returns nil when the capability is not granted.
---@param itemId GameId Item id; compared exactly (case sensitive).
---@return number count Sum of the stack sizes; 0 when none.
function C_Container.GetItemCount(itemId) end

---Returns the number of empty bag slots.
---Needs capability 'inventory.read'; without it the call returns nil.
---Returns 0 when no inventory data is available. Returns nil when the capability is not granted.
---@return number free Number of empty slots.
function C_Container.GetNumFreeSlots() end

---Returns the number of bag slots you have.
---Needs capability 'inventory.read'; without it the call returns nil.
---Returns 0 when no inventory data is available. Returns nil when the addon lacks the inventory.read capability.
---@return number numSlots Slot count, 0 to 200.
function C_Container.GetNumSlots() end

---Returns information about the container the default UI currently has open (a chest, a corpse's loot).
---Stub: Not provided: the client can have several chests open, including other players' shared chests, which must never reach addons, and there is no source limited to your own containers yet. Always returns nil.
---Needs capability 'inventory.read'; without it the call returns nil.
---Other players' chests, trade and booth contents are never exposed. Currently always returns nil. The CONTAINER_UPDATE event is therefore not expected to fire.
---@param info? ContainerOpenInfo A table to reuse; it is cleared and filled and returned.
---@return ContainerOpenInfo? info The open container, or nil when none is open.
function C_Container.GetOpenContainer(info) end

---Returns the contents of one slot of the open container.
---Stub: Not provided: the client can have several chests open, including other players' shared chests, which must never reach addons, and there is no source limited to your own containers yet. Always returns nil.
---Needs capability 'inventory.read'; without it the call returns nil.
---Currently always returns nil.
---@param slot number Slot number, 1-based, up to 200.
---@param info? ContainerSlotInfo A table to reuse; it is cleared and filled and returned.
---@return ContainerSlotInfo? info The slot contents, or nil for an empty slot or when no container is open.
function C_Container.GetOpenContainerSlot(slot, info) end

---Returns the contents of one bag slot.
---Needs capability 'inventory.read'; without it the call returns nil.
---Returns nil (no error) for an empty slot, a slot below 1 or above 200, a non-number argument or when the capability is not granted. The reuse table is only touched when the slot is filled.
---@param slot number Slot number, 1-based.
---@param info? ContainerSlotInfo A table to reuse; it is cleared and filled and returned.
---@return ContainerSlotInfo? info The slot contents, or nil for an empty slot.
function C_Container.GetSlotInfo(slot, info) end

---Returns the item id and stack size of one bag slot.
---Needs capability 'inventory.read'; without it the call returns nil.
---Returns a single nil for an empty slot, a slot out of range 1 to 200, a non-number argument or a missing capability.
---@param slot number Slot number, 1-based.
---@return string? itemId Item id, or nil for an empty or invalid slot.
---@return number? count Stack size; nil when itemId is nil.
function C_Container.GetSlotItemID(slot) end

---Returns the tools you own as a table from tool kind to tier.
---Needs capability 'inventory.read'; without it the call returns nil.
---Returns an empty table when no inventory data is available. Returns nil when the capability is not granted.
---@param tools? table<string, number> A table to reuse; it is cleared and filled and returned.
---@return table<string, number> tools For example {axe = 2, pickaxe = 1}. At most 32 entries.
function C_Container.GetTools(tools) end
