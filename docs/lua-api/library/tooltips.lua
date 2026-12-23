---@meta
-- Charter addon API: tooltips. The GameTooltip frame: owner, lines and anchoring.
-- Generated from the client's source for client version 0.1.12-alpha. Do not edit by hand.
-- Unofficial community-made client, not affiliated with the game's developers.
-- Read with: frames-core

---Where a GameTooltip is placed relative to its owner. Case does not matter. ANCHOR_NONE leaves placement to the addon (use SetPoint); ANCHOR_CURSOR places it at the pointer.
---@alias WidgetTooltipAnchor
---| "ANCHOR_NONE"
---| "ANCHOR_RIGHT"
---| "ANCHOR_LEFT"
---| "ANCHOR_TOP"
---| "ANCHOR_BOTTOM"
---| "ANCHOR_CURSOR"
---| "ANCHOR_TOPRIGHT"
---| "ANCHOR_TOPLEFT"
---| "ANCHOR_BOTTOMRIGHT"
---| "ANCHOR_BOTTOMLEFT"

---A shared tooltip frame created for each addon at load. It is a real frame of type GameTooltip, hidden until you call SetOwner and add lines. It does not count against your frame limits. It is private to your addon: other addons have their own. Use it like any tooltip: GameTooltip:SetOwner(frame, "ANCHOR_RIGHT"), GameTooltip:AddLine(text), GameTooltip:Show(). CreateFrame("GameTooltip") makes additional tooltips.
---@type GameTooltip
GameTooltip = nil

---@class GameTooltip : Frame
local GameTooltip = {}

---Appends a line with a left text and a right text (right aligned) to the tooltip.
---Only on a GameTooltip frame; any other frame kind raises an error.
---Colours are clamped to 0..1.
---Each text is cut to the tooltip text length limit. When the tooltip already holds its maximum number of lines the call is ignored without error.
---@param left string Left text; numbers are converted to text, nil is empty.
---@param right string Right text.
---@param leftR? number Left text red, 0..1. Default 1.
---@param leftG? number Left text green, 0..1. Default 1.
---@param leftB? number Left text blue, 0..1. Default 1.
---@param rightR? number Right text red, 0..1. Default 1.
---@param rightG? number Right text green, 0..1. Default 1.
---@param rightB? number Right text blue, 0..1. Default 1.
function GameTooltip:AddDoubleLine(left, right, leftR, leftG, leftB, rightR, rightG, rightB) end

---Appends one line of text to the tooltip.
---Only on a GameTooltip frame; any other frame kind raises an error.
---Colours are clamped to 0..1.
---The text is cut to the tooltip text length limit. When the tooltip already holds its maximum number of lines the call is ignored without error.
---@param text string Line text; numbers are converted to text, nil is empty.
---@param r? number Red, 0..1. Default 1.
---@param g? number Green, 0..1. Default 1.
---@param b? number Blue, 0..1. Default 1.
function GameTooltip:AddLine(text, r, g, b) end

---Removes all lines from the tooltip.
---Only on a GameTooltip frame; any other frame kind raises an error.
function GameTooltip:ClearLines() end

---Returns the frame the tooltip is attached to (set by SetOwner), or nil when none.
---Only on a GameTooltip frame; any other frame kind raises an error.
---@return Frame? owner The owner frame.
function GameTooltip:GetOwner() end

---Returns true when the tooltip's owner is the given frame.
---Only on a GameTooltip frame; any other frame kind raises an error.
---@param frame? Frame The frame to compare, as a handle or the name of one of this addon's frames.
---@return boolean owned false when frame is nil or the tooltip has another or no owner.
function GameTooltip:IsOwned(frame) end

---Returns the number of lines currently in the tooltip.
---Only on a GameTooltip frame; any other frame kind raises an error.
---@return number count Line count.
function GameTooltip:NumLines() end

---Sets the frame a GameTooltip belongs to and where it appears relative to it. Clears the tooltip's lines.
---GameTooltip only; other kinds raise an error. Raises an error for an unknown anchor.
---Does not show the tooltip: add lines, then call Show.
---While shown, the tooltip follows its owner when the owner moves, and the host hides it when the owner goes off screen. With ANCHOR_NONE or no owner it is not placed for you.
---@param owner? Frame|string? The frame the tooltip describes, as a handle or a frame name. nil for none.
---@param anchor? WidgetTooltipAnchor Placement. Default ANCHOR_RIGHT.
function GameTooltip:SetOwner(owner, anchor) end
