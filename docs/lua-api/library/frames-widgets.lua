---@meta
-- Charter addon API: frames-widgets. Status bars, scroll frames, item slots, virtual lists, unit frames and world labels.
-- Generated from the client's source for client version 0.1.12-alpha. Do not edit by hand.
-- Unofficial community-made client, not affiliated with the game's developers.
-- Read with: frames-core, frames-drawing

---An equipment slot name, as used by Frame:SetItemDrag and returned by Frame:GetItemDrag. Case matters.
---@alias WidgetEquipSlot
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

---Fill direction of a StatusBar or Slider. Case does not matter.
---@alias WidgetOrientation
---| "HORIZONTAL"
---| "VERTICAL"

---Which point of a unit Frame:SetPointToUnit follows. Case does not matter. head puts the bottom of the frame at the unit's head, feet puts the top of the frame at the unit's feet, center puts the middle of the frame at the unit's centre.
---@alias WidgetUnitAnchorPart
---| "head"
---| "feet"
---| "center"

---A unit token accepted by Frame:SetUnitFrame and Frame:SetPointToUnit. Raid tokens are not accepted.
---@alias WidgetUnitFrameToken
---| "player"
---| "target"
---| "pet"
---| "party1"
---| "party2"
---| "party3"
---| "party4"

---The info table passed to OnLabelBind and OnLabelUpdate. One table is reused for every call of that frame: read it inside the callback and copy what you need.
---@class WorldLabelInfo
---@field key number Opaque number that identifies the unit behind the label. Stable while the unit keeps its label.
---@field kind "player"|"mob"|"npc"|"pet"|"object" What the unit is.
---@field relation "self"|"party"|"friendly"|"neutral"|"hostile" How the unit relates to the player.
---@field name string Display name, empty string when none.
---@field title string Title or guild line, empty string when none.
---@field level number Unit level.
---@field hp number? Health as a fraction 0..1, nil when the unit has no health.
---@field priority number Lower is more important. Labels are chosen most important first.

---Settings table for Frame:EnableWorldLabels. Numbers are cut to whole numbers.
---@class WorldLabelSpec
---@field max? number Largest number of labels shown at once, 1 to 64. Default 32.
---@field width? number Label frame width in UIParent units, 1 to 1024. Default 100.
---@field height? number Label frame height in UIParent units, 1 to 1024. Default 24.
---@field offsetX? number Horizontal offset added to the label position. Default 0.
---@field offsetY? number Vertical offset added to the label position (y is up). Default 0.

---@class Frame
local Frame = {}

---Stops the frame following a unit.
---Does nothing when the frame is not anchored to a unit. Shows the frame again if the host had hidden it. The frame keeps its last position anchor.
function Frame:ClearUnitAnchor() end

---Removes the unit registration set by SetUnitFrame.
---Does nothing when the frame is not registered.
function Frame:ClearUnitFrame() end

---Turns off the world label pool of this frame and hides its labels.
---Does nothing when no pool is enabled. No OnLabelUnbind is sent. The label frames stay in the addon's frame count.
function Frame:DisableWorldLabels() end

---Allows other item slots of this addon to be dropped on this slot.
---Drops call this frame's OnReceiveDrag(self, kind, slot). Only slots of the same addon count. Raises an error when EnableItemSlot was not called.
---@param enabled? boolean? true to accept drops; false, nil or absent to refuse.
function Frame:EnableItemDrop(enabled) end

---Turns the frame into an item slot (icon, count, rarity border, cooldown sweep, hover card). Required before the other item methods.
---Enables the mouse on the frame and gives it the slot's dark brown background when it has none. Items are drawn only; moving, using and dropping items for real go through the protected actions.
---Calling it again on a slot does nothing. Raises an error on UIParent.
function Frame:EnableItemSlot() end

---Makes this frame the pool owner of world labels: small frames that the host places over units in the world (like name plates) and recycles. You style and fill them.
---Raises an error when spec is not a table, a value is out of range, the frame is UIParent, or this addon already has a pool on another frame (one pool per addon). Calling again on the same frame changes the settings.
---The host chooses which units get a label (the game's name plate selection, most important first) and where. You never learn a world position. Labels are plain Frames created under the pool frame, anchored bottom centre above the unit's head plus the offset; they count against the frame cap.
---Set these scripts on the pool frame: OnLabelBind(self, label, info) when a unit gets a label, OnLabelUpdate(self, label, info) when its fields changed, OnLabelUnbind(self, label) when it loses it. label is the label frame, info is a WorldLabelInfo table (reused, do not keep it).
---Labels show only while the pool frame is effectively shown. Create the label's contents in OnLabelBind (the label is reused for other units, so set all text and colours there).
---Frame:GetWorldLabelStats returns counters.
---@param spec WorldLabelSpec Settings table: max, width, height, offsetX, offsetY.
function Frame:EnableWorldLabels(spec) end

---Returns the item shown in the slot.
---Raises an error when EnableItemSlot was not called.
---@return string? itemId Item id, or nil when the slot is empty.
---@return number? count Stack size. Not returned when the slot is empty.
function Frame:GetItem() end

---Returns what the slot carries when dragged.
---Raises an error when EnableItemSlot was not called.
---@return "bag"|"equip"? kind bag or equip, or nil when dragging is off.
---@return number|WidgetEquipSlot slot Bag slot number or equipment slot name. Not returned when kind is nil.
function Frame:GetItemDrag() end

---Returns the level the trail has sunk to, as a fraction of the bar.
---StatusBar only; other kinds raise an error.
---@return number? fraction 0..1 fill fraction of the trail, or nil when there is no trail or it has not been measured yet (the bar was never shown).
function Frame:GetTrail() end

---Returns the unit token set by SetUnitFrame.
---@return WidgetUnitFrameToken? unit The token, or nil when the frame is not registered.
function Frame:GetUnitFrame() end

---Returns the number of rows in the virtual list.
---Raises an error when EnableVirtualList was not called.
---@return number count Current row count.
function Frame:GetVirtualCount() end

---Returns the first and last row index that are bound, including a row of buffer on each side of the visible area.
---Raises an error when EnableVirtualList was not called. Values update on the host's next pass after scrolling or a count change.
---@return number first First bound index, 0 when none.
---@return number last Last bound index, 0 when none.
function Frame:GetVirtualRange() end

---Returns the row frame currently showing an index.
---Raises an error when EnableVirtualList was not called.
---@param index? number Row index, 1 based.
---@return Frame? row The row frame, or nil when that index is out of range or not bound right now.
function Frame:GetVirtualRow(index) end

---Returns how many labels are bound now and the totals since the pool was enabled.
---@return number? live Labels bound now. nil when no pool is enabled on this frame (then nothing else is returned).
---@return number binds Total OnLabelBind events.
---@return number updates Total updates.
---@return number unbinds Total unbinds.
function Frame:GetWorldLabelStats() end

---Asks for rows to be filled again because your data changed: OnVirtualRow is called again (isNew false) for every bound row, or only for one index.
---Only rows currently bound are refreshed; others are filled when they scroll in. Raises an error when EnableVirtualList was not called.
---@param index? number Row index (1 based) to refresh. 0 or absent refreshes all bound rows.
function Frame:RefreshVirtualRows(index) end

---Scrolls the list so a row is at the top.
---The scroll offset is limited like SetVerticalScroll, so the last rows cannot be scrolled to the very top. Raises an error when EnableVirtualList was not called.
---@param index? number Row index, 1 based. Clamped to 1..count. Default 1.
function Frame:ScrollToIndex(index) end

---Shows an item in the slot, or empties it.
---The slot shows the item's icon, or its name where there is no icon. The count is drawn from 2 up. The border takes the item's rarity colour unless SetItemBorder is set.
---Empties the slot (and sets count 0) when itemId is nil. Raises an error when itemId is a string of the wrong shape, or when EnableItemSlot was not called.
---@param itemId? string? Item id as the game names it (letters, digits, _ and -). nil or absent empties the slot.
---@param count? number Stack size, whole number clamped to 0..999999999. Default 1.
function Frame:SetItem(itemId, count) end

---Overrides the slot border colour. Without it the border shows the item's rarity.
---Values are clamped to 0..1. Raises an error when EnableItemSlot was not called.
---@param r number? Red 0..1. nil or absent removes the override.
---@param g number Green 0..1. Required with r.
---@param b number Blue 0..1. Required with r.
---@param a? number Alpha 0..1. Default 1.
function Frame:SetItemBorder(r, g, b, a) end

---Draws a dark clock sweep over the slot for a cooldown.
---The addon updates the value itself; the sweep does not run on its own. Raises an error when EnableItemSlot was not called.
---@param remaining? number? Fraction of the cooldown still to run: 1 just started, 0 or nil none. Clamped to 0..1.
function Frame:SetItemCooldown(remaining) end

---Sets the small text in the top left corner of the slot (a key number, a mark).
---Raises an error for a value that is not a string, number or nil, or when EnableItemSlot was not called.
---@param text string|number? Text, cut to 16 characters. nil or absent clears it.
function Frame:SetItemCorner(text) end

---Sets what the slot carries when the player drags it: a bag slot or an equipment slot. The item shown is only a picture; the payload is what is dropped.
---kind is case sensitive. Raises an error for another kind, a bag slot that is not a whole number in range, or an unknown equipment name.
---Only a slot that shows an item and is shown can be dragged. Dropping on another slot of this addon that has EnableItemDrop(true) calls its OnReceiveDrag(self, kind, slot); releasing over empty world calls this slot's OnItemDropWorld(self, kind, slot). slot is a number for bag and the name for equip.
---Raises an error when EnableItemSlot was not called.
---@param kind? "bag"|"equip"? bag or equip. nil or absent turns dragging off.
---@param slot? number|WidgetEquipSlot? For bag: a whole bag slot number 0..399. For equip: an equipment slot name.
function Frame:SetItemDrag(kind, slot) end

---Turns the game's item hover card for the slot on or off, and sets what the card adds.
---Raises an error when EnableItemSlot was not called.
---@param enabled? boolean? true to show the game's item card while the pointer is over the slot. false, nil or absent turns it off (a slot starts with it on).
---@param compare? boolean? true to add the comparison with the equipped item.
---@param progress? number A progress amount for the card. Negative, NaN or absent counts as 0.
---@param craftedBy? string? Crafter name for the card, cut to 40 characters. Empty or nil for none.
function Frame:SetItemTip(enabled, compare, progress, craftedBy) end

---Glues the frame to a unit on screen. The host moves the frame every update and hides it while the unit is off screen or gone.
---Requires the units.anchor capability. Without it the call returns false.
---Returns false (no error) for an unknown or raid token, an unknown part, UIParent, or when the addon has 32 anchored frames or all addons together have 64.
---Calling it again on the same frame changes unit, part and offsets.
---The host writes a position anchor on the frame (bottom of the frame for head, top for feet, centre for center, to UIParent's bottom left). Call ClearAllPoints first if the frame has other anchors you do not want, and give it a size.
---The host hides the frame when the unit cannot be placed and shows it again when it can, only if the host hid it. The position is rewritten only when it moved by half a unit.
---You never learn a world position or distance, only where the frame is.
---@param unit WidgetUnitFrameToken player, target, pet, party1 to party4. Raid tokens are not accepted.
---@param part? WidgetUnitAnchorPart head (default), feet or center.
---@param offsetX? number Horizontal offset in UIParent units added to the unit's screen position. Default 0.
---@param offsetY? number Vertical offset, y up. Default 0.
---@return boolean accepted true when the anchor was set, false when it was refused.
function Frame:SetPointToUnit(unit, part, offsetX, offsetY) end

---Draws tick marks across a StatusBar at regular value steps, with larger marks at multiples of a bigger step.
---Marks sit at minor, 2*minor, ... counted from the bar's minimum, only inside the range. They are rebuilt when the min/max range or steps change. A fixed maximum number of marks is drawn.
---StatusBar only; other kinds raise an error.
---@param minor number? Value step between small marks. nil, 0 or less removes all marks.
---@param major? number Value step for large marks. Large marks replace small ones at multiples of it. 0 or absent for none.
---@param minorR? number Small mark red 0..1. Default 0.
---@param minorG? number Small mark green 0..1. Default 0.
---@param minorB? number Small mark blue 0..1. Default 0.
---@param minorA? number Small mark alpha 0..1. Default 0.4.
---@param majorR? number Large mark red 0..1. Default 0.
---@param majorG? number Large mark green 0..1. Default 0.
---@param majorB? number Large mark blue 0..1. Default 0.
---@param majorA? number Large mark alpha 0..1. Default 0.75.
function Frame:SetTicks(minor, major, minorR, minorG, minorB, minorA, majorR, majorG, majorB, majorA) end

---Adds a trail to a StatusBar: when the value drops, a coloured strip stays at the old level for a moment, then sinks to the new level.
---SetTrail(true) uses cream (1, 0.91, 0.75) at alpha 0.55 with the default hold and fall. SetTrail() and SetTrail(false) remove the trail.
---StatusBar only; raises an error on other kinds, and when r is a number but g or b is missing.
---The trail is drawn only while it is above the fill.
---@param r number|boolean? Red 0..1, or true for the game's default look, or false/nil to remove the trail.
---@param g number Green 0..1. Required with a numeric r.
---@param b number Blue 0..1. Required with a numeric r.
---@param a? number Alpha 0..1. Default 1.
---@param hold? number Seconds the strip stays before sinking, clamped to 0..10. Default 0.25.
---@param fall? number Fraction of the bar range it sinks per second, clamped to 0.01..20. Default 0.8.
function Frame:SetTrail(r, g, b, a, hold, fall) end

---Declares that this frame stands for a unit, so the game can find the unit frame under the pointer (click casting, smart targeting, Charter.UI.GetUnitFrameAt).
---This only labels the frame; it does not target, draw or update anything. Targeting from a click is done by your OnClick through a protected action.
---Raises an error for an unknown token, a value that is neither a string nor nil, UIParent, or when the addon already has 16 unit frames.
---Registering a frame again with another token changes its unit. A destroyed frame drops out.
---@param unit? WidgetUnitFrameToken? player, target, pet, party1 to party4. Case matters. nil or absent unregisters the frame.
function Frame:SetUnitFrame(unit) end

---Sets the number of rows in the virtual list.
---Raises an error when EnableVirtualList was not called. Rows are bound on the next update, not during this call.
---@param count? number? Number of rows, whole, 0 or more. nil or absent means 0.
---@return number count The count in effect after clamping to what fits in the maximum frame size.
function Frame:SetVirtualCount(count) end

---@class ScrollFrame : Frame
local ScrollFrame = {}

---Turns a ScrollFrame into a virtual list: the host keeps a small pool of row frames, moves them as the list scrolls and calls OnVirtualRow only for rows whose index changed.
---ScrollFrame only. Raises an error when rowHeight is out of range or a frame cap is hit.
---Creates its own content frame as the scroll child, so do not call SetScrollChild on this frame. Rows are plain Frames created on demand under the content, sized to the list width and rowHeight, shown and hidden by the host. Create your row contents in OnVirtualRow when isNew is true.
---Set the OnVirtualRow script on the ScrollFrame: function(self, row, index, isNew). index is 1 based. isNew is true the first time that row frame is bound. Fill the row from your data using index.
---Calling it again on the same list changes rowHeight and gap.
---Rows are counted against the addon's frame cap. The list can hold only as many rows as fit in the maximum frame size.
---@param rowHeight number Row height in UIParent units, 4 to 512.
---@param gap? number Space between rows, 0 to 64. Default 0; a value out of range becomes 0.
function ScrollFrame:EnableVirtualList(rowHeight, gap) end

---Returns the horizontal scroll offset of the scroll frame.
---Only on a ScrollFrame; other kinds raise an error.
---@return number offset 0 up to GetHorizontalScrollRange().
function ScrollFrame:GetHorizontalScroll() end

---Returns how far the scroll child can scroll horizontally: scroll child width minus the scroll frame width, never below 0.
---Only on a ScrollFrame; other kinds raise an error.
---0 when no scroll child is set.
---@return number range 0 or more.
function ScrollFrame:GetHorizontalScrollRange() end

---Returns the scroll frame's scroll child, or nil.
---Only on a ScrollFrame; other kinds raise an error.
---@return Frame? child The scroll child.
function ScrollFrame:GetScrollChild() end

---Returns the vertical scroll offset of the scroll frame.
---Only on a ScrollFrame; other kinds raise an error.
---@return number offset 0 up to GetVerticalScrollRange().
function ScrollFrame:GetVerticalScroll() end

---Returns how far the scroll child can scroll vertically: scroll child height minus the scroll frame height, never below 0.
---Only on a ScrollFrame; other kinds raise an error.
---0 when no scroll child is set.
---@return number range 0 or more.
function ScrollFrame:GetVerticalScrollRange() end

---Scrolls a ScrollFrame horizontally.
---ScrollFrame only. With no scroll child the range is 0.
---@param offset number Distance in UIParent units from the left; 0 is the left edge. Clamped to 0..GetHorizontalScrollRange().
function ScrollFrame:SetHorizontalScroll(offset) end

---Sets the frame that a ScrollFrame scrolls. The child is re-parented to the scroll frame.
---ScrollFrame only. UIParent cannot be a scroll child. Re-parenting errors of Frame:SetParent apply.
---The scrollable range is the child's size minus the scroll frame's size, so give the child an explicit size.
---@param child? Frame|string? The content frame, or nil to clear.
function ScrollFrame:SetScrollChild(child) end

---Scrolls a ScrollFrame vertically.
---ScrollFrame only. With no scroll child the range is 0.
---@param offset number Distance in UIParent units from the top; 0 is the top. Clamped to 0..GetVerticalScrollRange().
function ScrollFrame:SetVerticalScroll(offset) end

---@class Slider : Frame
local Slider = {}

---Returns the minimum and maximum of the status bar or slider (a slider starts at 0 and 100).
---Only on a StatusBar or Slider; other kinds raise an error.
---@return number min Minimum.
---@return number max Maximum.
function Slider:GetMinMaxValues() end

---Returns the current value of the status bar or slider.
---Only on a StatusBar or Slider; other kinds raise an error.
---@return number value Current value, between min and max.
function Slider:GetValue() end

---Sets the value range of a StatusBar or Slider.
---The default range is 0 to 1 for a StatusBar and 0 to 100 for a Slider. The current value is pulled inside the new range. This does not queue OnValueChanged.
---StatusBar and Slider only; other kinds raise an error.
---@param min number Lowest value.
---@param max number Highest value. If it is below min it is set equal to min.
function Slider:SetMinMaxValues(min, max) end

---Sets the fill direction of a StatusBar or Slider.
---Case does not matter. Any other string raises an error. StatusBar and Slider only.
---@param orientation WidgetOrientation HORIZONTAL (fills left to right, default) or VERTICAL (fills bottom to top).
function Slider:SetOrientation(orientation) end

---Sets the value of a StatusBar (the fill) or Slider (the thumb).
---A Slider also rounds to its step (SetValueStep) and queues OnValueChanged(self, value) when the value actually changes, whether the change came from this call or from the player. The handler does not run inside SetValue: it runs later in the same frame update (or the next one when the script time budget is used up), so a handler that calls SetValue on the same slider with a different value runs again. Setting the value the slider already has fires nothing. A StatusBar fires no script.
---The fill fraction is (value - min) / (max - min).
---StatusBar and Slider only; other kinds raise an error.
---@param value number New value, clamped to the min and max range.
function Slider:SetValue(value) end

---@class StatusBar : Frame
local StatusBar = {}

---Returns the minimum and maximum of the status bar or slider (a slider starts at 0 and 100).
---Only on a StatusBar or Slider; other kinds raise an error.
---@return number min Minimum.
---@return number max Maximum.
function StatusBar:GetMinMaxValues() end

---Returns the current value of the status bar or slider.
---Only on a StatusBar or Slider; other kinds raise an error.
---@return number value Current value, between min and max.
function StatusBar:GetValue() end

---Sets the value range of a StatusBar or Slider.
---The default range is 0 to 1 for a StatusBar and 0 to 100 for a Slider. The current value is pulled inside the new range. This does not queue OnValueChanged.
---StatusBar and Slider only; other kinds raise an error.
---@param min number Lowest value.
---@param max number Highest value. If it is below min it is set equal to min.
function StatusBar:SetMinMaxValues(min, max) end

---Sets the fill direction of a StatusBar or Slider.
---Case does not matter. Any other string raises an error. StatusBar and Slider only.
---@param orientation WidgetOrientation HORIZONTAL (fills left to right, default) or VERTICAL (fills bottom to top).
function StatusBar:SetOrientation(orientation) end

---Sets the fill colour of a StatusBar.
---Values are clamped to 0..1. StatusBar only; other kinds raise an error.
---Default fill colour is opaque white (1, 1, 1, 1).
---@param r number Red 0..1.
---@param g number Green 0..1.
---@param b number Blue 0..1.
---@param a? number Alpha 0..1. Default 1.
function StatusBar:SetStatusBarColor(r, g, b, a) end

---Sets the value of a StatusBar (the fill) or Slider (the thumb).
---A Slider also rounds to its step (SetValueStep) and queues OnValueChanged(self, value) when the value actually changes, whether the change came from this call or from the player. The handler does not run inside SetValue: it runs later in the same frame update (or the next one when the script time budget is used up), so a handler that calls SetValue on the same slider with a different value runs again. Setting the value the slider already has fires nothing. A StatusBar fires no script.
---The fill fraction is (value - min) / (max - min).
---StatusBar and Slider only; other kinds raise an error.
---@param value number New value, clamped to the min and max range.
function StatusBar:SetValue(value) end
