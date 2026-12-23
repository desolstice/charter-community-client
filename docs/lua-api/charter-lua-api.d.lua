---@meta
-- All groups of the Charter addon API in one file. 'Read with' names below are the next sections of this file.
-- Charter addon API: frames-core. Frame creation, parenting, show and hide, size, alpha, strata, scale, anchoring (SetPoint) and layout.
-- Generated from the client's source for client version 0.1.12-alpha. Do not edit by hand.
-- Unofficial community-made client, not affiliated with the game's developers.
-- Read with: frames-input, frames-drawing

---The widget kinds CreateFrame can make.
---@alias FrameType
---| "Frame"
---| "Button"
---| "CheckButton"
---| "StatusBar"
---| "ScrollFrame"
---| "EditBox"
---| "Slider"
---| "GameTooltip"

---The base widget: a rectangle that can be placed, shown, hidden, scaled, given a background, parented to other frames, and made to receive events and mouse input. Made with CreateFrame("Frame", name, parent). UIParent is the full-screen root Frame. The other frame kinds add methods to it.
---@class Frame
local Frame = {}

---A clickable Frame with a caption (SetText) and enable and disable. Made with CreateFrame("Button", name, parent). Takes the mouse by default and runs the OnClick script. Derives from Frame.
---@class Button : Frame
local Button = {}

---A Button that keeps a checked state (SetChecked, GetChecked). Made with CreateFrame("CheckButton", name, parent). The state toggles before OnClick runs. Derives from Button, so it also has every Frame method.
---@class CheckButton : Button
local CheckButton = {}

---A Frame that draws a fill from a minimum and maximum value, for health bars, progress and meters. Made with CreateFrame("StatusBar", name, parent). Methods: SetMinMaxValues, SetValue, SetStatusBarColor, SetOrientation. Derives from Frame.
---@class StatusBar : Frame
local StatusBar = {}

---A Frame that clips and scrolls one child frame (SetScrollChild). Made with CreateFrame("ScrollFrame", name, parent). The mouse wheel scrolls it unless OnMouseWheel is set. It can also become a pooled virtual list. Derives from Frame.
---@class ScrollFrame : Frame
local ScrollFrame = {}

---A text input Frame. Made with CreateFrame("EditBox", name, parent). It reads only its own text and has no access to chat. SetFocus only works inside a script the player caused (a click or slash command). Derives from Frame.
---@class EditBox : Frame
local EditBox = {}

---A Frame the player drags to choose a number between a minimum and maximum. Made with CreateFrame("Slider", name, parent). Fires OnValueChanged. Derives from Frame.
---@class Slider : Frame
local Slider = {}

---A hover card. Every addon already has a global GameTooltip; CreateFrame("GameTooltip", name, parent) makes more. Use SetOwner, AddLine and Show. The host places it beside its owner and keeps it on screen. Derives from Frame.
---@class GameTooltip : Frame
local GameTooltip = {}

---The base of things a frame draws: Texture and FontString. A Region belongs to one Frame, has a draw layer, an anchor point and a size, and cannot receive events or have children. You do not create a plain Region; you get a Texture or a FontString.
---@class Region
local Region = {}

---A Region that draws a colour or a game icon. Made with frame:CreateTexture(name, layer). Use SetColorTexture(r, g, b, a) for a solid colour, or SetTexture(iconName) for an icon the game itself shows. Derives from Region.
---@class Texture : Region
local Texture = {}

---A Region that draws text. Made with frame:CreateFontString(name, layer, template). Use SetText, SetTextColor, SetFont and SetJustifyH. Text is plain unless SetRichText is on. Derives from Region.
---@class FontString : Region
local FontString = {}


---An anchor point on a frame or region. Case-insensitive.
---@alias RegionAnchorPoint
---| "TOPLEFT"
---| "TOP"
---| "TOPRIGHT"
---| "LEFT"
---| "CENTER"
---| "RIGHT"
---| "BOTTOMLEFT"
---| "BOTTOM"
---| "BOTTOMRIGHT"

---An anchor point name. Case does not matter.
---@alias WidgetAnchorPoint
---| "TOPLEFT"
---| "TOP"
---| "TOPRIGHT"
---| "LEFT"
---| "CENTER"
---| "RIGHT"
---| "BOTTOMLEFT"
---| "BOTTOM"
---| "BOTTOMRIGHT"

---A frame strata, lowest to highest draw order. Case does not matter. The default is MEDIUM.
---@alias WidgetStrata
---| "BACKGROUND"
---| "LOW"
---| "MEDIUM"
---| "HIGH"
---| "DIALOG"
---| "FULLSCREEN"
---| "FULLSCREEN_DIALOG"
---| "TOOLTIP"

---The root frame that covers the whole screen. Create top-level frames as its children (CreateFrame(type, name, UIParent)) and anchor to it. Its size is the screen size in UI units and changes when the window is resized; read it with GetWidth and GetHeight. It cannot be moved, hidden, re-parented or have its strata changed (such calls raise an error). Each addon gets its own handle to the same root.
---@type Frame
UIParent = nil

---Creates a frame of the given kind and returns its handle. The new frame is shown, has no size and no anchor, and sits at MEDIUM strata under its parent.
---Frame kinds: Frame (plain), Button, CheckButton, StatusBar, ScrollFrame, EditBox, Slider, GameTooltip. Any other string raises an error. Methods that belong to one kind raise "is not available on a <kind>" on the others; all kinds share the same method set.
---name rules: letters, digits and underscore, must not start with a digit, 1 to 64 characters. An invalid name raises an error.
---A named frame is stored as a global in this addon's own Lua state under that name. If the name is already a global (or already names another frame of this addon) the call raises "global '<name>' already exists".
---A non-string name (nil, number) creates an unnamed frame. Unnamed frames cannot use SetUserPlaced to save a position.
---The call raises an error when the addon is at its per-addon frame cap, when the shared cap for all addons is reached, when the parent was destroyed, or when nesting would be too deep. Frames made internally by EnableVirtualList and EnableWorldLabels count against the same cap.
---Default look: no frame kind draws a background, border or skin of its own. A new Frame, Button, CheckButton, EditBox, Slider or ScrollFrame is fully transparent (and 0 by 0 in size) until you give it a size and something to draw: SetBackgroundColor, SetSkin, a Texture or a FontString. It exists for layout and mouse input only.
---Button and CheckButton: SetText draws the label (white, centered, filling the frame) without any skin. There is no hover or pressed look unless you call SetControlStyle("button") or draw your own. A CheckButton has no check mark: GetChecked changes, but nothing is drawn for it, so draw your own indicator (a texture or text) and update it in OnClick.
---StatusBar: range 0 to 1, value 0. The fill is a plain white rectangle that grows from the left (or from the bottom with VERTICAL); it is hidden while the fraction is 0, and it does not draw any track behind it. For a visible bar call SetStatusBarColor, SetValue and give the frame a size, and give it SetBackgroundColor if you want a track.
---Slider: range 0 to 100, value 0, no step (continuous). The frame itself is transparent; the only thing drawn is a thumb, a white strip at 0.85 alpha, 8 units wide and as tall as the frame (with VERTICAL, as wide as the frame and 8 units tall). Give the frame SetBackgroundColor for a visible track. Dragging with the left mouse button and the mouse wheel change the value.
---EditBox: a real text input with white text, size 13, 4 units of padding, and no background or border; set SetBackgroundColor or SetControlStyle("input") so the player can see where to click. Clicking it with the mouse focuses it. An EditBox, Button, CheckButton, Slider and ScrollFrame take the mouse by default; a plain Frame does not.
---Every addon already has a global GameTooltip frame (a GameTooltip kind). It is not counted against the frame cap and stays hidden until shown.
---UIParent is a ready-made global frame covering the screen. It is protected: it cannot be moved, hidden, resized or re-parented.
---@param frameType FrameType One of Frame, Button, CheckButton, StatusBar, ScrollFrame, EditBox, Slider, GameTooltip. Case matters.
---@param name? string? Global name for the frame. Ignored when it is not a string.
---@param parent? Frame|string? Parent frame handle, or the name string of one of this addon's named frames, or "UIParent". nil or absent means UIParent.
---@param template? string? Ignored. No templates exist; the argument is accepted so ported code does not fail.
---@return Frame frame Opaque handle (a table with a protected metatable). Call methods with a colon. A handle works only inside the addon that created it.
---@overload fun(frameType: "Frame", name?: string?, parent?: Frame|string?, template?: string?): Frame
---@overload fun(frameType: "Button", name?: string?, parent?: Frame|string?, template?: string?): Button
---@overload fun(frameType: "CheckButton", name?: string?, parent?: Frame|string?, template?: string?): CheckButton
---@overload fun(frameType: "StatusBar", name?: string?, parent?: Frame|string?, template?: string?): StatusBar
---@overload fun(frameType: "ScrollFrame", name?: string?, parent?: Frame|string?, template?: string?): ScrollFrame
---@overload fun(frameType: "EditBox", name?: string?, parent?: Frame|string?, template?: string?): EditBox
---@overload fun(frameType: "Slider", name?: string?, parent?: Frame|string?, template?: string?): Slider
---@overload fun(frameType: "GameTooltip", name?: string?, parent?: Frame|string?, template?: string?): GameTooltip
function CreateFrame(frameType, name, parent, template) end

-- methods of Frame
---Removes every anchor of the frame. A frame without anchors is centred in its parent and uses its own size.
---Error on UIParent: UIParent cannot be moved.
function Frame:ClearAllPoints() end

---Returns the frame's own alpha (0..1, default 1). Parent alpha is not included.
---@return number alpha 0..1.
function Frame:GetAlpha() end

---Returns the y of the frame's bottom edge in UIParent units (origin at the bottom left of the screen, y grows upward).
---Computed from anchors and size; works on hidden frames. The frame's own SetScale is not applied.
---@return number y Bottom edge.
function Frame:GetBottom() end

---Returns the x and y of the frame's centre in UIParent units (origin bottom left, y up).
---Computed from anchors and size; works on hidden frames. The frame's own SetScale is not applied.
---@return number x Centre x.
---@return number y Centre y.
function Frame:GetCenter() end

---Returns the frame level used to order frames of the same strata (default 1).
---@return number level 0 to 9999.
function Frame:GetFrameLevel() end

---Returns the frame strata name (default MEDIUM; a GameTooltip starts at TOOLTIP).
---@return string strata BACKGROUND, LOW, MEDIUM, HIGH, DIALOG, FULLSCREEN, FULLSCREEN_DIALOG or TOOLTIP.
function Frame:GetFrameStrata() end

---Returns the frame's height in UIParent units, resolved from its size and anchors.
---Two anchors on opposite sides give the height from the anchors. The frame's own SetScale is not applied.
---@return number height Height.
function Frame:GetHeight() end

---Returns the x of the frame's left edge in UIParent units (origin bottom left).
---Computed from anchors and size; works on hidden frames. The frame's own SetScale is not applied.
---@return number x Left edge.
function Frame:GetLeft() end

---Returns the frame's name, or nil for an unnamed frame. UIParent returns "UIParent".
---@return string? name Name given to CreateFrame.
function Frame:GetName() end

---Returns how many anchors the frame has (0 to 4).
---@return number count Anchor count.
function Frame:GetNumPoints() end

---Returns the frame kind the frame was created as.
---@return FrameType type Frame, Button, CheckButton, StatusBar, ScrollFrame, EditBox, Slider or GameTooltip.
function Frame:GetObjectType() end

---Returns the parent frame; UIParent for a frame created without a parent, nil for UIParent itself.
---@return Frame? parent The parent.
function Frame:GetParent() end

---Returns the anchor with the given index: the point on this frame, the frame (or texture/font string) it is anchored to, the point on that target, and the x and y offsets.
---Returns a single nil when the index is out of range or the frame has no anchors.
---SetPoint on an already used point replaces that anchor in place, so the order stays.
---@param index? number 1-based index into the anchors, in the order they were first set. Default 1.
---@return string point Point on this frame: TOPLEFT, TOP, TOPRIGHT, LEFT, CENTER, RIGHT, BOTTOMLEFT, BOTTOM or BOTTOMRIGHT.
---@return Frame|Region relativeTo The anchor target; the parent (UIParent handle for top-level frames) when SetPoint was given none.
---@return string relativePoint Point on the target (same names).
---@return number x Horizontal offset in UIParent units, positive to the right.
---@return number y Vertical offset in UIParent units, positive upward.
function Frame:GetPoint(index) end

---Returns the x of the frame's right edge in UIParent units (origin bottom left).
---Computed from anchors and size; works on hidden frames. The frame's own SetScale is not applied.
---@return number x Right edge (left plus width).
function Frame:GetRight() end

---Returns the frame's own scale (default 1; SetScale clamps to 0.1..8).
---@return number scale Scale.
function Frame:GetScale() end

---Returns width and height in UIParent units, resolved from size and anchors.
---The frame's own SetScale is not applied.
---@return number width Width.
---@return number height Height.
function Frame:GetSize() end

---Returns the y of the frame's top edge in UIParent units (origin bottom left, y up).
---Computed from anchors and size; works on hidden frames. The frame's own SetScale is not applied.
---@return number y Top edge (bottom plus height).
function Frame:GetTop() end

---Returns the frame's width in UIParent units, resolved from its size and anchors.
---Two anchors on opposite sides give the width from the anchors. The frame's own SetScale is not applied.
---@return number width Width.
function Frame:GetWidth() end

---Hides the frame and all its children. OnHide runs for the frame and for each child that was shown.
---Hidden frames cost nothing to draw. Hiding also releases mouse presses and keyboard focus inside the frame.
---Error on UIParent: UIParent is protected.
function Frame:Hide() end

---Returns whether the frame itself is marked shown (Show/Hide). Frames start shown, except a GameTooltip. Hidden ancestors are not considered; see IsVisible.
---@return boolean shown true when shown.
function Frame:IsShown() end

---Returns true when the frame and every ancestor are shown.
---@return boolean visible true when it can be drawn.
function Frame:IsVisible() end

---Removes all anchors and pins the top left and bottom right corners to another frame (or the parent), so this frame follows its size.
---Raises an error on UIParent or when the anchors would create a cycle.
---@param relativeTo? Frame|string? Frame handle or name. nil or absent means the parent.
function Frame:SetAllPoints(relativeTo) end

---Sets the opacity of the frame and everything drawn in it.
---Silently ignored on UIParent.
---Raises an error when alpha is not a number.
---@param alpha number 0 transparent to 1 opaque. Values outside are clamped.
function Frame:SetAlpha(alpha) end

---Sets whether moving the frame by dragging keeps it entirely on screen.
---Applies to StartMoving and to positions restored by SetUserPlaced. Without it a small part of the frame must stay visible so it cannot be lost.
---Raises an error on UIParent. Any value other than nil and false counts as true.
---@param clamped? boolean? true to keep the whole frame on screen; false, nil or absent to allow it partly off screen.
function Frame:SetClampedToScreen(clamped) end

---Sets the draw order inside the strata. Higher levels draw over lower ones.
---Raises an error on UIParent or when the argument is not a number.
---@param level number Whole number, clamped to 0..9999. Default 1.
function Frame:SetFrameLevel(level) end

---Sets the strata, the coarse draw order. Higher strata draw over lower ones regardless of frame level.
---Raises an error for an unknown name and on UIParent. Default MEDIUM.
---@param strata WidgetStrata Strata name.
function Frame:SetFrameStrata(strata) end

---Sets the height in UIParent units.
---Silently ignored on UIParent. Raises an error when the argument is not a number.
---@param height number Height, clamped to 0 up to a large fixed maximum.
function Frame:SetHeight(height) end

---Moves the frame (with its children) under another parent.
---Raises an error on UIParent, when the parent was destroyed, when the frame would become its own ancestor, or when nesting would be too deep.
---Fires OnShow or OnHide when the effective visibility changes.
---@param parent? Frame|string? New parent handle or frame name. nil means UIParent.
function Frame:SetParent(parent) end

---Adds an anchor that pins a point of this frame to a point of another frame or region, or replaces the anchor on the same point.
---Two call forms: SetPoint(point, relativeTo, relativePoint, x, y) and the short form SetPoint(point, x, y), which anchors to the parent at the same point.
---Anchors are keyed by point: a second call with the same point replaces the first. A frame holds at most 4 anchors; more raises an error. Two opposite anchors define the size.
---Raises an error when the frame would anchor to itself, when the anchor would create a cycle, when a region belongs to another frame, on UIParent, or when relativeTo is a string that is not a frame name of this addon.
---Offsets are clamped to a large fixed range. The origin is the bottom left of UIParent and y points up.
---@param point WidgetAnchorPoint The point of this frame to pin.
---@param relativeTo? Frame|Region|string|number? Frame handle, name of one of this addon's frames, or a Texture or FontString of this frame. nil means the parent. In the short form this argument is the x offset (a number).
---@param relativePoint? WidgetAnchorPoint|number? Point of relativeTo. Defaults to point. In the short form this argument is the y offset (a number).
---@param x? number Horizontal offset in UIParent units, positive is right. Default 0.
---@param y? number Vertical offset in UIParent units, positive is up. Default 0.
function Frame:SetPoint(point, relativeTo, relativePoint, x, y) end

---Sets the scale of the frame and its children.
---Silently ignored on UIParent. Raises an error when the argument is not a number.
---@param scale number Scale factor, clamped to 0.1..8. Default 1.
function Frame:SetScale(scale) end

---Sets width and height in UIParent units.
---Silently ignored on UIParent. Raises an error when an argument is not a number.
---When the frame has two opposite anchors, the anchors decide the size on that axis.
---@param width number Width, clamped to 0 up to a large fixed maximum.
---@param height number Height, clamped the same way.
function Frame:SetSize(width, height) end

---Sets the minimum number of seconds between calls of this frame's OnUpdate handler.
---OnUpdate runs only while the frame is effectively shown. Its second argument is the seconds accumulated since the last call.
---The host can lengthen the interval for an addon that is running slow.
---@param seconds number Interval in seconds, clamped to 0.033..5. Default 0.033 (about every frame).
function Frame:SetUpdateRate(seconds) end

---Marks the frame as user placed: its position after StartMoving and StopMovingOrSizing is saved per addon and restored the next time the addon creates a frame with the same name.
---Only named frames are saved. Raises an error on UIParent.
---Turning it on restores a saved position right away on the next update, replacing the frame's anchors with one bottom left anchor on UIParent.
---@param userPlaced? boolean? true to save and restore the position; false, nil or absent to stop.
function Frame:SetUserPlaced(userPlaced) end

---Sets the width in UIParent units.
---Silently ignored on UIParent. Raises an error when the argument is not a number.
---@param width number Width, clamped to 0 up to a large fixed maximum.
function Frame:SetWidth(width) end

---Shows the frame. It is drawn when it and all its ancestors are shown.
---Raises an error on UIParent. OnShow fires when the frame becomes visible.
function Frame:Show() end

-- methods of Region
---Removes all anchors of the region.
---The region then has no position until SetPoint or SetAllPoints is called.
function Region:ClearAllPoints() end

---Returns the region's own alpha.
---@return number alpha 0..1
function Region:GetAlpha() end

---Returns the region's resolved height.
---@return number height height in UIParent units, resolved from the size or the anchors
function Region:GetHeight() end

---Returns the region's name.
---@return string? name nil when the region was created without a name
function Region:GetName() end

---Returns the region type.
---@return "Texture"|"FontString" type the region type
function Region:GetObjectType() end

---Returns the frame that owns the region.
---@return Frame parent the owning frame (UIParent when the region belongs to the root)
function Region:GetParent() end

---Returns the region's resolved width.
---@return number width width in UIParent units, resolved from the size or the anchors
function Region:GetWidth() end

---Hides the region.
function Region:Hide() end

---Returns whether the region's own shown flag is set.
---@return boolean shown true unless Hide was called; does not check the parent
function Region:IsShown() end

---Anchors the region to fill a frame: top left to top left and bottom right to bottom right. Replaces all existing anchors.
---Only a frame is accepted, not another region.
---@param relativeTo? Frame? frame to fill; nil or omitted uses the region's parent
function Region:SetAllPoints(relativeTo) end

---Sets the region's alpha, multiplied with the frame's alpha.
---@param alpha number 0..1, clamped
function Region:SetAlpha(alpha) end

---Sets the region's height.
---@param height number UIParent units, clamped to 0 and the host's maximum size
function Region:SetHeight(height) end

---Anchors a point of the region to a point of a frame, a sibling region or the parent.
---A region has at most 2 anchors; setting a point that already exists replaces it. Setting a third distinct point raises an error.
---A region can only be anchored to a region of the same frame, not to itself; anything else raises an error. A frame may be any frame of the addon or UIParent.
---Offsets are clamped to +/-100000.
---Raises an error for an unknown point name.
---Accepted forms: SetPoint(point), SetPoint(point, x, y), SetPoint(point, relativeTo), SetPoint(point, relativeTo, relativePoint), SetPoint(point, relativeTo, relativePoint, x, y). With only point the region is pinned to the same point of its parent frame at offset 0, 0.
---With two opposite anchors the region takes its size from them; with one anchor it uses SetSize.
---@param point RegionAnchorPoint the region's anchor point
---@param relativeTo? Frame|Region|number? frame or region to anchor to; nil or omitted uses the parent frame. A number here is taken as the x offset (short form SetPoint(point, x, y))
---@param relativePoint RegionAnchorPoint|number in the full form, the point on relativeTo (defaults to point when nil). In the short form SetPoint(point, x, y) this slot holds the y offset. The call also works with only point or with point and relativeTo: the arguments are optional at run time (see the accepted forms in the notes)
---@param x? number horizontal offset, default 0, positive is right
---@param y? number vertical offset, default 0, positive is up
function Region:SetPoint(point, relativeTo, relativePoint, x, y) end

---Sets the region's width and height.
---@param width number UIParent units, clamped to 0 and the host's maximum size
---@param height number UIParent units, clamped likewise
function Region:SetSize(width, height) end

---Sets the region's width.
---@param width number UIParent units, clamped to 0 and the host's maximum size
function Region:SetWidth(width) end

---Shows the region.
function Region:Show() end

-- Charter addon API: frames-drawing. Textures, font strings, colours, gradients, skins, backdrops, blend modes, shadows, outlines, pie charts and bar trails.
-- Generated from the client's source for client version 0.1.12-alpha. Do not edit by hand.
-- Unofficial community-made client, not affiliated with the game's developers.
-- Read with: frames-core, constants

---A colour as an array {r, g, b, a}, each part 0..1. Alpha is optional and defaults to 1.
---@alias DrawingColorTable number[]

---The game's own control behaviour: "button" for a Button or CheckButton, "input" for an EditBox.
---@alias DrawingControlStyle
---| "button"
---| "input"

---How a filled frame is drawn by Frame:SetFilled.
---@alias DrawingFillMethod
---| "horizontal"
---| "vertical"
---| "radial"

---Where the fill starts. horizontal accepts left or right, vertical accepts bottom or top, radial accepts bottom, right, top or left.
---@alias DrawingFillOrigin
---| "left"
---| "right"
---| "bottom"
---| "top"

---A named font of the game's own font set. Matching is case-insensitive. A font file path is never accepted.
---@alias DrawingFontRole
---| "body"
---| "bodyMedium"
---| "bodyBold"
---| "extrabold"
---| "italic"
---| "display"
---| "displayBold"
---| "title"

---How a texture is combined with what is behind it. Case-insensitive.
---@alias RegionBlendMode
---| "BLEND"
---| "ADD"

---Draw layer of a texture or font string inside its frame, back to front. Case-insensitive.
---@alias RegionDrawLayer
---| "BACKGROUND"
---| "BORDER"
---| "ARTWORK"
---| "OVERLAY"
---| "HIGHLIGHT"

---Direction of a texture gradient. Case-insensitive.
---@alias RegionGradientOrientation
---| "VERTICAL"
---| "HORIZONTAL"

---Horizontal text alignment. Case-insensitive.
---@alias RegionJustifyH
---| "LEFT"
---| "CENTER"
---| "RIGHT"

---Vertical text alignment. Case-insensitive.
---@alias RegionJustifyV
---| "TOP"
---| "MIDDLE"
---| "BOTTOM"

---Table accepted by Frame:SetBackdrop. Only edgeSize is read; every other field (bgFile, edgeFile, tile, insets ...) is ignored.
---@class WidgetBackdrop
---@field edgeSize? number Border thickness in UIParent units, clamped to 0..16. Default 1. 0 hides the border.

---@class EditBox : Frame
local EditBox = {}

---EditBox only. Sets the text font role and size of the edit box.
---Raises an error for an unknown role (a file path is not a role) and on frames that are not an EditBox.
---Colour and insets set earlier with SetTextColor and SetTextInsets are kept.
---Raises an error on UIParent.
---@param role DrawingFontRole font role name
---@param size? number font size, default 13, clamped to 6..48
function EditBox:SetFont(role, size) end

---EditBox only. Sets the text colour of the edit box.
---Colours are clamped to 0..1.
---Raises an error on frames that are not an EditBox and on UIParent.
---@param r number red 0..1
---@param g number green 0..1
---@param b number blue 0..1
---@param a? number alpha 0..1, default 1
function EditBox:SetTextColor(r, g, b, a) end

---EditBox only. Sets the padding between the edit box border and its text.
---Order is left, right, top, bottom. Each value is clamped to 0..64.
---Raises an error on frames that are not an EditBox and on UIParent.
---@param left? number left inset in pixels, default 0
---@param right? number right inset in pixels, default 0
---@param top? number top inset in pixels, default 0
---@param bottom? number bottom inset in pixels, default 0
function EditBox:SetTextInsets(left, right, top, bottom) end

---@class FontString : Region
local FontString = {}

---Returns the height of the text at the width the region has.
---Only available on a FontString; raises an error on a Texture.
---@return number height pixels; wraps at the region width, or the width its two anchors give
function FontString:GetStringHeight() end

---Returns the width of the text on one line.
---Only available on a FontString; raises an error on a Texture.
---@return number width pixels
function FontString:GetStringWidth() end

---Returns the text of the font string.
---Only available on a FontString; raises an error on a Texture.
---@return string text the current text (after control characters were removed and the length cap applied)
function FontString:GetText() end

---Sets the font size and bold flag, or a font role and size. Three call forms: SetFont(role, size), SetFont(size [, flags]), SetFont(path, size [, flags]).
---Only available on a FontString; raises an error on a Texture.
---With a role and a size the role is used; otherwise the font is the game's body font, bold when flags contains "BOLD" (case-insensitive). A file path is never loaded: fonts come from the game's own set.
---Size is clamped to 6..48 and defaults to 13.
---A role name without a size is not recognised as a role (the size becomes 13 and the font stays the body font); use SetFontRole to set a role.
---@param fontOrSize? string|number a font role name (body, bodyMedium, bodyBold, extrabold, italic, display, displayBold, title) when followed by a size, or a size, or a file path (ignored)
---@param sizeOrFlags? number|string the size when the first argument is a role or a path; the flags string when the first argument is a size
---@param flags? string flags string; only used with the (path, size, flags) form
function FontString:SetFont(fontOrSize, sizeOrFlags, flags) end

---Sets the font to a named role of the game's font set and a size.
---Only available on a FontString; raises an error on a Texture.
---Raises an error for an unknown role name.
---@param role DrawingFontRole font role name
---@param size? number font size, default 13, clamped to 6..48
function FontString:SetFontRole(role, size) end

---Sets the horizontal text alignment.
---Only available on a FontString; raises an error on a Texture.
---Raises an error for any other value.
---@param justify RegionJustifyH LEFT, CENTER or RIGHT
function FontString:SetJustifyH(justify) end

---Sets the vertical text alignment.
---Only available on a FontString; raises an error on a Texture.
---Raises an error for any other value.
---@param justify RegionJustifyV TOP, MIDDLE or BOTTOM
function FontString:SetJustifyV(justify) end

---Sets where the text sits inside its rectangle. The game's stretched labels use the centre (0.5, 0.5), placed labels the top left (0, 1).
---Only available on a FontString; raises an error on a Texture.
---Values are clamped to 0..1.
---@param px number horizontal pivot 0..1, 0 is left
---@param py number vertical pivot 0..1, 0 is bottom, 1 is top
function FontString:SetPivot(px, py) end

---Allows a few formatting tags in the text.
---Only available on a FontString; raises an error on a Texture.
---Allowed tags: <b>, <i> and <color=#rrggbb>. Everything else is stripped from the text.
---The current text is sanitised when you turn it on, and later text set with SetText is sanitised too.
---@param enabled? boolean true to enable; false or omitted disables
function FontString:SetRichText(enabled) end

---Turns on a drop shadow behind the text, with a colour. Keeps the current shadow offset, or 1, -1 when none was set.
---Only available on a FontString; raises an error on a Texture.
---Components are clamped to 0..1.
---Remove the shadow with SetShadowOffset(0, 0).
---@param r number red 0..1
---@param g number green 0..1
---@param b number blue 0..1
---@param a? number alpha 0..1, default 1
function FontString:SetShadowColor(r, g, b, a) end

---Sets the shadow offset of the text. An offset of 0, 0 removes the shadow.
---Only available on a FontString; raises an error on a Texture.
---When a shadow is turned on by this call without a colour first, it is black with alpha 0.5; an existing colour is kept.
---@param x? number horizontal offset in pixels, default 0, clamped to -8..8
---@param y? number vertical offset in pixels, default 0, clamped to -8..8
function FontString:SetShadowOffset(x, y) end

---Sets the text of the font string.
---Only available on a FontString; raises an error on a Texture.
---Control characters are removed and the text is cut to the host's per-string limit; text longer than the limit is truncated, not rejected.
---Raises an error when all the addon's font strings together would exceed the host's total text limit, or when the argument is a table, function or boolean.
---With SetRichText on, tags other than <b>, <i> and <color=#rrggbb> are stripped.
---@param text string|number|nil text to show; a number is written with up to three decimals; nil gives empty text
function FontString:SetText(text) end

---Sets the text colour.
---Only available on a FontString; raises an error on a Texture.
---Components are clamped to 0..1.
---@param r number red 0..1
---@param g number green 0..1
---@param b number blue 0..1
---@param a? number alpha 0..1, default 1
function FontString:SetTextColor(r, g, b, a) end

---Draws an outline around the text. With no number as the first argument it removes the outline.
---Only available on a FontString; raises an error on a Texture.
---Calling fs:SetTextOutline() with no arguments removes the outline; r, g and b are then not read. Colours are clamped to 0..1.
---@param r number red 0..1
---@param g number green 0..1
---@param b number blue 0..1
---@param a? number alpha 0..1, default 1
---@param dx? number horizontal offset in pixels, default 1, clamped to -8..8
---@param dy? number vertical offset in pixels, default -1, clamped to -8..8
function FontString:SetTextOutline(r, g, b, a, dx, dy) end

---Sets whether lines that do not fit the region height are cut off.
---Only available on a FontString; raises an error on a Texture.
---@param truncate? boolean true cuts lines that do not fit (the game's own label behaviour); false or omitted draws them over the rest as the classic WoW fonts do
function FontString:SetTruncate(truncate) end

---Sets whether the text wraps at the region width.
---Only available on a FontString; raises an error on a Texture.
---Wrapping only has an effect when the region has a width.
---@param wrap? boolean true wraps; false or omitted does not wrap
function FontString:SetWordWrap(wrap) end

---@class Frame
local Frame = {}

---Creates a FontString (text region) owned by this frame and returns it.
---Raises an error on UIParent, on a bad layer name, or when the per-addon or total font string limit is reached.
---Without a template the text is white at the default size, and has no size or anchors: set anchors with SetPoint or the text is placed in the centre of the frame.
---@param name? string Optional name. Not stored as a global.
---@param layer? "BACKGROUND"|"BORDER"|"ARTWORK"|"OVERLAY"|"HIGHLIGHT" Draw layer, case-insensitive. Default OVERLAY.
---@param template? string Font template name: GameFontNormal, GameFontHighlight, GameFontNormalSmall, GameFontHighlightSmall, GameFontNormalLarge, GameFontHighlightLarge, GameFontDisable or GameFontDisableSmall. Sets size and colour; other names are ignored.
---@return FontString fontString The new region.
function Frame:CreateFontString(name, layer, template) end

---Creates a Texture region owned by this frame and returns it.
---Raises an error on UIParent, on a bad layer name, or when the per-addon or total texture limit is reached.
---A new texture draws nothing until SetColorTexture or SetTexture is called, and it needs a size or anchors.
---@param name? string Optional name. Not stored as a global.
---@param layer? "BACKGROUND"|"BORDER"|"ARTWORK"|"OVERLAY"|"HIGHLIGHT" Draw layer, case-insensitive. Default ARTWORK.
---@return Texture texture The new region.
function Frame:CreateTexture(name, layer) end

---Turns the frame into a pie chart. Required before any other pie method on the frame.
---Calling it again on a frame that already is a pie does nothing.
---Raises an error on UIParent.
---A pie frame fires the OnSliceEnter and OnSliceLeave scripts (arguments: self, sliceIndex) when the pointer moves between slices; the frame needs EnableMouse for hover to work.
---Slice indexes are 1-based. The pie is a circle centred in the frame and sized to fit it.
function Frame:EnablePie() end

---Returns the highlighted slice index set with SetPieHighlight.
---Raises an error when the frame has not called EnablePie.
---@return number index 1-based slice index, or 0 when no slice is highlighted
function Frame:GetPieHighlight() end

---Returns the slice currently under the pointer.
---Updated once per rendered frame, the same moment OnSliceEnter and OnSliceLeave fire.
---Raises an error when the frame has not called EnablePie.
---@return number index 1-based slice index, or 0 when the pointer is not over a slice or not over the frame
function Frame:GetPieHover() end

---Returns the value, share and colour of one slice.
---Partial: Returns only nil when the index has no slice; with a valid index it returns five values.
---Returns nil (one value) when the index is below 1 or above the current slice count; a missing or non-numeric index counts as 0.
---Raises an error when the frame has not called EnablePie.
---@param index number 1-based slice index
---@return number? value the slice value as set
---@return number? fraction share of the whole pie, 0..1
---@return number? r red, 0..1
---@return number? g green, 0..1
---@return number? b blue, 0..1
function Frame:GetPieSlice(index) end

---Returns the slice at a point given in the frame's own coordinates.
---A missing or non-numeric coordinate is treated as -1.
---Raises an error when the frame has not called EnablePie.
---@param x? number pixels from the frame's left edge (origin is the bottom-left corner)
---@param y? number pixels up from the frame's bottom edge
---@return number index 1-based slice index, or 0 when the point is outside the pie
function Frame:GetPieSliceAt(x, y) end

---Returns the number of slices of the pie.
---Raises an error when the frame has not called EnablePie.
---@return number count slice count, 0 to 24
function Frame:GetPieSliceCount() end

---Turns the frame's plain background and border on or off. Only the border thickness is read from the table.
---When the frame has no background colour yet, a dark one (0.05, 0.05, 0.05, 0.8) is set. Change it with SetBackdropColor.
---The border colour comes from SetBackdropBorderColor (default opaque white) and works in either call order.
---Raises an error on UIParent.
---@param backdrop? WidgetBackdrop|boolean? A table with edgeSize, or true for a one unit border. nil or false removes the border and the background.
function Frame:SetBackdrop(backdrop) end

---Sets the border colour used by SetBackdrop.
---The colour is remembered and applied when the border exists. Raises an error on UIParent or when r, g or b is not a number.
---@param r number Red 0..1.
---@param g number Green 0..1.
---@param b number Blue 0..1.
---@param a? number Alpha 0..1. Default 1.
function Frame:SetBackdropBorderColor(r, g, b, a) end

---Sets the background colour of the frame.
---Values are clamped to 0..1. Colours are 0..1, not 0..255. Raises an error on UIParent or when r, g or b is not a number.
---@param r number Red 0..1.
---@param g number Green 0..1.
---@param b number Blue 0..1.
---@param a? number Alpha 0..1. Default 1.
function Frame:SetBackdropColor(r, g, b, a) end

---Sets the background colour of the frame. Same effect as SetBackdropColor.
---Values are clamped to 0..1. Silently ignored on UIParent. Raises an error when r, g or b is not a number.
---@param r number Red 0..1.
---@param g number Green 0..1.
---@param b number Blue 0..1.
---@param a? number Alpha 0..1. Default 1 (also used when a is not a number).
function Frame:SetBackgroundColor(r, g, b, a) end

---Attaches a hover card in the game's own style that shows while the pointer is over the frame. With no arguments (or nil heading) it removes the card.
---The frame needs EnableMouse for the card to show.
---Heading is cut to 80 characters, text to 600 and compare to 400; control characters are removed; any rich tag other than <b>, <i> and <color=#rrggbb> is dropped from compare.
---Colours are clamped to 0..1.
---Raises an error on UIParent.
---@param heading string|number card title; call SetCard() or SetCard(nil) to remove the card
---@param r? number heading red 0..1, default 1
---@param g? number heading green 0..1, default 1
---@param b? number heading blue 0..1, default 1
---@param text string|number body text; pass "" for none
---@param compare string extra comparison lines, may use the tags <b>, <i> and <color=#rrggbb> (gain and loss lines); pass nil for none
function Frame:SetCard(heading, r, g, b, text, compare) end

---Clips the frame's children and textures to the frame's rectangle.
---Raises an error on UIParent.
---@param clips? boolean true to clip; false or omitted turns clipping off
function Frame:SetClipsChildren(clips) end

---Gives a Button, CheckButton or EditBox the game's own control look and behaviour: hover, pressed and disabled tints for "button", the game's input field for "input". With no argument it returns the frame to a plain frame.
---Raises an error when "button" is used on anything but a Button or CheckButton, when "input" is used on anything but an EditBox, or when the string is anything else. A non-string argument is treated as nil (resets).
---The control gets the game's colours and no keyboard navigation.
---Raises an error on UIParent.
---@param style? DrawingControlStyle "button" or "input"; nil or omitted resets
function Frame:SetControlStyle(style) end

---Sets how much of the frame's image is drawn when the frame is in filled mode (see SetFilled).
---The value is stored on any frame, but it only has a visible effect after SetFilled and with a skin image (see SetSkin).
---Raises an error on UIParent.
---@param amount number 0..1, clamped; 0 draws nothing, 1 draws the whole image
function Frame:SetFillAmount(amount) end

---Draws the frame's skin image as a filled shape, for cooldown sweeps and bars. SetFillAmount then moves the fill. With no arguments it turns filled mode off.
---Names are lowercase and matched exactly.
---Raises an error for an unknown method or an origin the method does not have (origin is required whenever method is given).
---Needs an image: set one with SetSkin first.
---Raises an error on UIParent.
---@param method DrawingFillMethod "horizontal", "vertical" or "radial"; call SetFilled() with no argument to turn filled mode off
---@param origin DrawingFillOrigin horizontal: "left" or "right"; vertical: "bottom" or "top"; radial: "bottom", "right", "top" or "left"
---@param clockwise? boolean radial direction, default true
function Frame:SetFilled(method, origin, clockwise) end

---Gives the frame a rounded gradient box with an optional edge as its background, nine-sliced. The backdrop colour tints it (white when none is set). SetSkin() or SetGradientSkin() with no argument removes it.
---Raises an error when top is not a table with numeric r, g, b in positions 1 to 3, when a given edge is not such a table, or when the radius is outside 1 to 16.
---Parts are 0..1; alpha defaults to 1 and is stored with 8 bits per channel.
---It replaces any skin set with SetSkin.
---Raises an error on UIParent.
---@param top? DrawingColorTable colour at the top {r, g, b, a} (0..1); nil or omitted removes the skin
---@param bottom? DrawingColorTable colour at the bottom; if omitted or not a colour table the top colour is used
---@param edge? DrawingColorTable? edge colour; nil or alpha 0 draws no edge
---@param radius? number corner radius in pixels, 1 to 16, default 3
function Frame:SetGradientSkin(top, bottom, edge, radius) end

---Draws an outline effect around the frame's backdrop colour. With no number as the first argument it removes the outline.
---Calling frame:SetOutline() with no arguments (or a non-number first argument) removes it. In that case r, g and b are not read.
---The outline alpha follows the frame's backdrop alpha.
---Colours are clamped to 0..1.
---Raises an error on UIParent.
---@param r number red 0..1
---@param g number green 0..1
---@param b number blue 0..1
---@param a? number alpha 0..1, default 1
---@param dx? number horizontal offset in pixels, default 1, clamped to -8..8
---@param dy? number vertical offset in pixels, default -1, clamped to -8..8
function Frame:SetOutline(r, g, b, a, dx, dy) end

---Makes the frame draw on its own render canvas, so only this frame is rebuilt when it changes. A performance hint for frames that change often.
---Has no visible effect on the picture. Raises an error on UIParent.
---@param enabled? boolean true to use an own canvas; false or omitted turns it off
function Frame:SetOwnCanvas(enabled) end

---Sets the number of slices of the pie. Slices beyond the new count are dropped from the drawing.
---A highlighted or hovered slice above the new count is cleared.
---Raises an error when the frame has not called EnablePie.
---@param count? number slice count, clamped to 0..24; missing or non-numeric counts as 0
function Frame:SetPieCount(count) end

---Highlights one slice of the pie.
---Raises an error when the frame has not called EnablePie.
---@param index? number 1-based slice index; 0, missing or out of range clears the highlight
function Frame:SetPieHighlight(index) end

---Sets the value and colour of one slice. The slice count grows to include the index.
---Colours omitted reset to white (1, 1, 1), not to the previous colour.
---Raises an error when the frame has not called EnablePie.
---@param index? number 1-based slice index, 1 to 24; any other index is ignored without error
---@param value? number slice weight; the pie size of each slice is its share of the total. Negative, NaN, infinite or missing counts as 0
---@param r? number red 0..1, default 1
---@param g? number green 0..1, default 1
---@param b? number blue 0..1, default 1
function Frame:SetPieSlice(index, value, r, g, b) end

---Sets all slices at once from an array of values and an optional array of colours. The slice count becomes the length of values.
---Raises an error when values is not a table, and when the frame has not called EnablePie.
---Unlike SetPieSlice, a missing colour keeps the old one.
---@param values number[] array of slice values; entries that are not numbers count as 0; entries past the 24th are ignored
---@param colors? number[][] array of {r, g, b} tables (0..1), index-aligned with values; a missing entry keeps that slice's previous colour
function Frame:SetPieSlices(values, colors) end

---Gives the frame one of the game's own pieces of box art as its background. The backdrop colour tints it (white when none is set). With no argument it removes the skin.
---Valid names: wood, parch, white, disc, ring, diamond, diamondFill, arrow; round:N (white box with rounded corners, N from 1 to 32, for example round:6); hideFrame, hidePage, hideFade, hideNeedle (box art of the hide window); icon:NAME with NAME one of report, config, file, reset, left, right, down, up, close, lock, graph, plus, minus, skull, pie, eraser, unlock, grip (small pixel icons that the backdrop colour tints).
---Names are case-sensitive. An unknown name raises an error.
---Replaces a skin set with SetGradientSkin.
---Raises an error on UIParent.
---@param name string skin name (see notes); call SetSkin() or SetSkin(nil) to remove the skin
function Frame:SetSkin(name) end

---@class Region
local Region = {}

---Measures the text as the game's text component sizes it at a given canvas scale.
---Only available on a FontString; raises an error on a Texture.
---Returns 0, 0 when the text is empty.
---Measures on demand (not cached); use it for one-off sizing, not every frame.
---@param scale number canvas scale, clamped to 0.25..8
---@return number width text width at that scale
---@return number height text height at that scale
function Region:GetStringSizeAtScale(scale) end

---Sets the draw layer of the region within its frame.
---Raises an error for any other name.
---Only the layer is read; a sub-level argument is ignored.
---@param layer RegionDrawLayer BACKGROUND, BORDER, ARTWORK, OVERLAY or HIGHLIGHT
function Region:SetDrawLayer(layer) end

---@class ScrollFrame : Frame
local ScrollFrame = {}

---ScrollFrame only. Switches the scroll frame to the game's own scroll view: mouse wheel steps, drag scrolling and inertia, clamped to the content. The scroll position is then owned by the game's view.
---The mouse wheel moves the content 25 pixels per step.
---While it is on, the host never moves the scroll child itself, so SetVerticalScroll will not control the position.
---Raises an error on frames that are not a ScrollFrame and on UIParent.
---@param enabled? boolean true to use the game's scroll view; false or omitted turns it off
function ScrollFrame:SetUiScroll(enabled) end

---@class StatusBar : Frame
local StatusBar = {}

---StatusBar only. Sets pixel insets of the bar fill from the bar's edges and draws the fill by scaling, as the game's own bars do.
---Each inset is clamped to 0..64.
---Order is left, top, right, bottom.
---Raises an error on frames that are not a StatusBar and on UIParent.
---@param left? number left inset in pixels, default 0
---@param top? number top inset in pixels, default 0
---@param right? number right inset in pixels, default 0
---@param bottom? number bottom inset in pixels, default 0
---@param mode string "grow" makes the fill grow from its right edge like the game's plain bars; anything else (pass nil) keeps a scaled inset rectangle
function StatusBar:SetFillInsets(left, top, right, bottom, mode) end

---@class Texture : Region
local Texture = {}

---Returns the icon name set with SetTexture.
---Only available on a Texture; raises an error on a FontString.
---@return string? icon the icon name, or nil when the texture is a plain colour or has none
function Texture:GetTexture() end

---Sets how the texture is drawn over what is behind it.
---Only available on a Texture; raises an error on a FontString.
---Raises an error for any other value.
---@param mode RegionBlendMode "BLEND" or "ADD"
function Texture:SetBlendMode(mode) end

---Fills the texture with a solid colour. Replaces any icon set with SetTexture.
---Only available on a Texture; raises an error on a FontString.
---Components are clamped to 0..1.
---@param r number red 0..1
---@param g number green 0..1
---@param b number blue 0..1
---@param a? number alpha 0..1, default 1
function Texture:SetColorTexture(r, g, b, a) end

---Draws a two colour gradient across the texture, multiplied with the texture's colour. With no argument it removes the gradient.
---Only available on a Texture; raises an error on a FontString.
---Components are clamped to 0..1.
---Raises an error for any orientation other than VERTICAL or HORIZONTAL (case-insensitive). When the orientation is given, the six colour parts r1 to b2 are required.
---This is the plain 9-number form, not the table-based form of other game clients.
---@param orientation RegionGradientOrientation "VERTICAL" (first colour on top) or "HORIZONTAL" (first colour on the left); call SetGradient() with no argument to remove the gradient
---@param r1 number first colour red 0..1
---@param g1 number first colour green 0..1
---@param b1 number first colour blue 0..1
---@param a1? number first colour alpha 0..1, default 1
---@param r2 number second colour red 0..1
---@param g2 number second colour green 0..1
---@param b2 number second colour blue 0..1
---@param a2? number second colour alpha 0..1, default 1
function Texture:SetGradient(orientation, r1, g1, b1, a1, r2, g2, b2, a2) end

---Selects the part of the texture image that is drawn.
---Only available on a Texture; raises an error on a FontString.
---Order is left, right, top, bottom, each clamped to 0..1. Only this 4-number form exists; the 8-number form is not supported.
---The default is 0, 1, 0, 1 (the whole image).
---@param left number 0..1
---@param right number 0..1
---@param top number 0..1
---@param bottom number 0..1
function Texture:SetTexCoord(left, right, top, bottom) end

---Sets what the texture shows: a game icon by name, a solid colour (number form) or nothing (nil).
---Only available on a Texture; raises an error on a FontString.
---Icon name: 1 to 64 characters, letters, digits, _ and - only. File paths, dots and slashes raise an error. The host does not know which names exist: an unknown (but well formed) name draws nothing. Names are the game's own item and ability icon ids.
---Number form: SetTexture(r, g, b, a) is the same as SetColorTexture. Components are clamped to 0..1; missing ones default to 1.
---SetTexture(nil) clears the image and leaves a fully transparent colour.
---Use SetTexCoord to crop and SetVertexColor to tint.
---@param textureOrR string|number|nil a game icon name, or the red component 0..1 of a solid colour, or nil to clear
---@param g? number green 0..1 (colour form), default 1
---@param b? number blue 0..1 (colour form), default 1
---@param a? number alpha 0..1 (colour form), default 1
function Texture:SetTexture(textureOrR, g, b, a) end

---Tints the texture by multiplying its colour.
---Only available on a Texture; raises an error on a FontString.
---Components are clamped to 0..1.
---Applies to both icons and solid colours.
---@param r number red 0..1
---@param g number green 0..1
---@param b number blue 0..1
---@param a? number alpha 0..1, default 1
function Texture:SetVertexColor(r, g, b, a) end

-- Charter addon API: frames-input. Scripts and handlers, mouse and drag, buttons, check buttons, edit boxes and sliders.
-- Generated from the client's source for client version 0.1.12-alpha. Do not edit by hand.
-- Unofficial community-made client, not affiliated with the game's developers.
-- Read with: frames-core, events

---The script names SetScript accepts.
---@alias ScriptType
---| "OnClick"
---| "OnDragStart"
---| "OnDragStop"
---| "OnEnter"
---| "OnEnterPressed"
---| "OnEscapePressed"
---| "OnEvent"
---| "OnHide"
---| "OnItemDropWorld"
---| "OnLabelBind"
---| "OnLabelUnbind"
---| "OnLabelUpdate"
---| "OnLeave"
---| "OnMouseDown"
---| "OnMouseUp"
---| "OnMouseWheel"
---| "OnReceiveDrag"
---| "OnShow"
---| "OnSizeChanged"
---| "OnSliceEnter"
---| "OnSliceLeave"
---| "OnTextChanged"
---| "OnUpdate"
---| "OnValueChanged"
---| "OnVirtualRow"

-- OnClick(self, button, down): After the pointer is released on a Button or CheckButton with the mouse enabled, or when Button:Click is called from Lua. A CheckButton has already toggled its checked state when the script runs. Does not run for a disabled button. Queued scripts run under a shared time budget per frame.
--   button: "LeftButton"|"RightButton"|"MiddleButton" Which mouse button.
--   down: boolean Always false. The host runs OnClick once per click, when the mouse button is released (WoW's default AnyUp). A press-time click (down = true) is never reported; use OnMouseDown to react on press.
-- OnDragStart(self, button): While a mouse button registered for dragging is held on the frame and the pointer has moved at least a few pixels from where it was pressed. Item slots that can carry an item start a drag with the left button without registration.
--   button: "LeftButton"|"RightButton"|"MiddleButton" The button that is held.
-- OnDragStop(self, button): When the mouse button is released after OnDragStart fired for the same press. Runs before OnMouseUp.
--   button: "LeftButton"|"RightButton"|"MiddleButton" The button that was released.
-- OnEnter(self): When the pointer enters the frame's area. Not sent when a window closes under the pointer.
-- OnEnterPressed(self): When the player presses Enter while the edit box has the keyboard focus. The edit box loses focus first.
-- OnEscapePressed(self): When the player presses Escape while the edit box has the keyboard focus. The edit box loses focus and cannot take focus again for a short time.
-- OnEvent(self, event, ...): When an event the frame registered with RegisterEvent is delivered from the event queue. Events are queued and delivered from the host tick under the per frame time budget, at most 512 per frame; the rest wait for the next frame. If the queue is full the oldest events are dropped. See the event list for each event.
--   event: EventName Name of the event, upper case.
--   ...: any The payload of that event, as listed for it (none for many events).
-- OnHide(self): When the frame or one of its parents is hidden so the frame stops being visible. Also runs for each child that is itself still shown. Runs at the start of the next host tick, before events.
-- OnItemDropWorld(self, kind, slot): When the mouse button is released after dragging an item from this slot and the pointer is over no interface element.
--   kind: "bag"|"equip" Where the dragged item came from.
--   slot: number|string Bag slot number (1-based) when kind is "bag"; equipment slot name such as "head" when kind is "equip".
-- OnLabelBind(self, label, info): When the host assigns one of the pooled label frames to a unit. If the update is still queued it reads the newest data when it runs.
--   label: Frame The pooled label frame to style and fill.
--   info: table Fields: key (number, opaque unit key), kind ("player"|"mob"|"npc"|"pet"|"object"), relation ("self"|"party"|"friendly"|"neutral"|"hostile"), name, title, level (number), hp (0..1 or nil), priority (number). The table is reused: copy values you need to keep.
-- OnLabelUnbind(self, label): When the host takes the label frame away from its unit (for example the unit is no longer shown); the label can be reused for another unit.
--   label: Frame The label frame that was released.
-- OnLabelUpdate(self, label, info): When the name, title, level, health or other fields of the unit behind a label changed. Position changes alone do not run it; the host moves the label.
--   label: Frame The label frame to refresh.
--   info: table Same fields as in OnLabelBind. The table is reused: copy values you need to keep.
-- OnLeave(self): When the pointer leaves the frame's area. Not sent when a window closes under the pointer.
-- OnMouseDown(self, button): When a mouse button goes down over a frame with the mouse enabled.
--   button: "LeftButton"|"RightButton"|"MiddleButton" The button that was pressed.
-- OnMouseUp(self, button): When the button pressed on the frame is released, wherever the pointer is by then. Runs after OnDragStop of the same press.
--   button: "LeftButton"|"RightButton"|"MiddleButton" The button that was released.
-- OnMouseWheel(self, delta): When the wheel moves while the pointer is over the frame. With no script set, a ScrollFrame scrolls and a Slider changes its value by itself; setting the script replaces that built-in behaviour.
--   delta: number Wheel movement; positive for scrolling up, negative for down.
-- OnReceiveDrag(self, kind, slot): When the mouse button is released over this slot after dragging an item from another slot of the same addon.
--   kind: "bag"|"equip" Where the dragged item came from.
--   slot: number|string Bag slot number (1-based) when kind is "bag"; equipment slot name such as "head" when kind is "equip".
-- OnShow(self): When the frame or one of its parents is shown so the frame becomes visible. Also runs for each child that is itself shown. Runs at the start of the next host tick, before events.
-- OnSizeChanged(self, width, height): When the laid out size of the frame differs after a layout pass (SetSize, a change of anchors, or a parent resize).
--   width: number New width in UIParent units.
--   height: number New height in UIParent units.
-- OnSliceEnter(self, slice): When the slice under the pointer of a hovered pie chart changes to a slice. Checked once per frame.
--   slice: number 1-based slice number now under the pointer.
-- OnSliceLeave(self, slice): When the slice under the pointer changes or the pointer leaves the chart. Runs before OnSliceEnter of the next slice. Checked once per frame.
--   slice: number 1-based number of the slice the pointer left.
-- OnTextChanged(self, userInput): When the text actually differs after the player typed or pasted, or after EditBox:SetText with a different text.
--   userInput: boolean True when the player typed or pasted the change; false when SetText caused it.
-- OnUpdate(self, elapsed): Repeatedly while the frame is effectively shown, no more often than its update rate (set with SetUpdateRate; default about 30 times per second). Does not run for hidden frames. When the host has no time left in a frame the call waits and the next frame continues round robin. An addon that uses too much CPU time is throttled to 10 calls per second.
--   elapsed: number Seconds since this frame's previous OnUpdate call (time spent hidden is not counted).
-- OnValueChanged(self, value): When the slider value really changes, by dragging, the mouse wheel or Slider:SetValue. Not sent when the new value is equal to the old one.
--   value: number The new value, after step rounding and clamping to the slider's range.
-- OnVirtualRow(self, row, index, isNew): When a pooled row of a virtual list is assigned to a different row index (scrolling, count change or resize). Only rows whose index changed are announced. Must fill the row frame from your own data.
--   row: Frame The pooled row frame to fill.
--   index: number 1-based list index the row now shows.
--   isNew: boolean True the first time this pooled row is bound, so you can create its children once.

---@class Button : Frame
local Button = {}

---Simulates a click with the left button: toggles a CheckButton, then runs the OnClick handler.
---Only on a Button or CheckButton; other kinds raise an error.
---Does nothing when the button is disabled.
---The handler is queued and runs later in the same frame update, not inside this call. It receives (self, "LeftButton", false).
---Not a player gesture: it cannot trigger protected actions.
function Button:Click() end

---Disables the button: Click() and pointer clicks no longer run OnClick, and the label is drawn at half alpha.
---Only on a Button or CheckButton; other kinds raise an error.
---With the game's control style the button shows disabled by tinting its background instead.
function Button:Disable() end

---Enables the button again (buttons are enabled when created).
---Only on a Button or CheckButton; other kinds raise an error.
function Button:Enable() end

---Returns the button's label FontString, creating an empty label when there is none.
---Only on a Button or CheckButton; other kinds raise an error.
---The label fills the whole button (anchored to all four sides). Use it to set colour or font; SetText on the button sets its text.
---@return FontString label The label.
function Button:GetFontString() end

---Returns the text of an edit box, or the label text of a button.
---Only on a Button, CheckButton or EditBox; other kinds raise an error.
---@return string text Text; "" for a button that has no label yet.
function Button:GetText() end

---Returns whether the button is enabled (buttons start enabled).
---Only on a Button or CheckButton; other kinds raise an error.
---@return boolean enabled true when enabled.
function Button:IsEnabled() end

---Sets the text of a Button, CheckButton or EditBox, or replaces the content of a GameTooltip with one line.
---Button and CheckButton: sets the label text. The text is cleaned of control characters and cut to the text length cap; it raises an error when the addon's total text cap would be exceeded.
---EditBox: sets the content, cut to SetMaxLetters, newlines turned into spaces unless SetMultiLine(true). Fires OnTextChanged when the content changed.
---GameTooltip: clears all lines, then adds one line. Call Show afterwards to display it.
---Other frame kinds raise "'SetText' is not available on a <kind>". Raises an error for an argument that is not a string, number or nil.
---@param text string|number? The text. A number is converted to text. nil or absent gives an empty string.
---@param r? number GameTooltip only: red 0..1 of the line. Default 1.
---@param g? number GameTooltip only: green 0..1. Default 1.
---@param b? number GameTooltip only: blue 0..1. Default 1.
function Button:SetText(text, r, g, b) end

---@class CheckButton : Button
local CheckButton = {}

---Returns whether the check button is checked.
---Only on a CheckButton; other kinds raise an error.
---Starts false. A click or Click() toggles it before OnClick runs.
---@return boolean checked true when checked.
function CheckButton:GetChecked() end

---Sets the checked state of a CheckButton.
---CheckButton only; other kinds raise an error. Does not fire OnClick.
---The checked state is only a flag: nothing is drawn for it. Draw your own check mark (for example a texture you show or hide, or a label text) after SetChecked and in OnClick.
---@param checked? boolean? true to check; false, nil or absent to uncheck.
function CheckButton:SetChecked(checked) end

---@class EditBox : Frame
local EditBox = {}

---Takes the keyboard focus away from the edit box.
---Only on an EditBox; other kinds raise an error.
function EditBox:ClearFocus() end

---Returns the edit box's character limit.
---Only on an EditBox; other kinds raise an error.
---@return number max The limit; a new edit box has a default limit.
function EditBox:GetMaxLetters() end

---Returns the text of an edit box, or the label text of a button.
---Only on a Button, CheckButton or EditBox; other kinds raise an error.
---@return string text Text; "" for a button that has no label yet.
function EditBox:GetText() end

---Returns whether the edit box has the keyboard focus.
---Only on an EditBox; other kinds raise an error.
---@return boolean focused true when focused.
function EditBox:HasFocus() end

---Gives keyboard focus to an EditBox.
---EditBox only; other kinds raise an error.
---Silently does nothing unless the call comes from a real click or key press of the player, the box is shown, large enough, and not nearly transparent. It does nothing right after the player pressed Escape.
---Call it from an OnClick or similar handler that the player's click or key press started. Called while loading, from a timer or from OnUpdate it does nothing.
---The player focuses an EditBox by clicking it; no call is needed. Enter fires OnEnterPressed and Escape fires OnEscapePressed; both release the focus.
---Check Frame:HasFocus afterwards if it matters.
function EditBox:SetFocus() end

---Sets the maximum text length of an EditBox.
---EditBox only. Existing text longer than the new value is cut.
---@param maxLetters number Whole number of characters. 0 or less, or a value above the host limit, selects the host limit. Default for a new box is 256.
function EditBox:SetMaxLetters(maxLetters) end

---Switches an EditBox between single line and multi line editing.
---EditBox only.
---@param multiLine? boolean? true for multi line; false, nil or absent for single line.
function EditBox:SetMultiLine(multiLine) end

---Sets the text of a Button, CheckButton or EditBox, or replaces the content of a GameTooltip with one line.
---Button and CheckButton: sets the label text. The text is cleaned of control characters and cut to the text length cap; it raises an error when the addon's total text cap would be exceeded.
---EditBox: sets the content, cut to SetMaxLetters, newlines turned into spaces unless SetMultiLine(true). Fires OnTextChanged when the content changed.
---GameTooltip: clears all lines, then adds one line. Call Show afterwards to display it.
---Other frame kinds raise "'SetText' is not available on a <kind>". Raises an error for an argument that is not a string, number or nil.
---@param text string|number? The text. A number is converted to text. nil or absent gives an empty string.
---@param r? number GameTooltip only: red 0..1 of the line. Default 1.
---@param g? number GameTooltip only: green 0..1. Default 1.
---@param b? number GameTooltip only: blue 0..1. Default 1.
function EditBox:SetText(text, r, g, b) end

---@class Frame
local Frame = {}

---Sets whether the frame receives pointer input (OnMouseDown, OnMouseUp, OnEnter, OnLeave, OnClick, drag, wheel).
---Button, CheckButton, Slider, EditBox and ScrollFrame start enabled; Frame, StatusBar and GameTooltip start disabled.
---A frame larger than half the screen only blocks the pointer while it is visible (background or texture, alpha above 0.1); an invisible full-screen frame never swallows clicks.
---Error on UIParent: UIParent is protected.
---@param enable? boolean true to enable. nil or false disables; calling with no argument DISABLES, unlike some other games.
function Frame:EnableMouse(enable) end

---Sets a flag for wheel use. The OnMouseWheel handler is delivered whenever the frame is mouse enabled and has that script.
---The flag is stored and not read by the wheel delivery: OnMouseWheel runs on any frame with EnableMouse(true) and an OnMouseWheel script. ScrollFrame starts with the flag true.
---Error on UIParent: UIParent is protected.
---@param enable? boolean true to enable. nil or false disables.
function Frame:EnableMouseWheel(enable) end

---Returns the function set with SetScript for the handler, or nil.
---Never raises an error for an unknown name; returns nil.
---@param scriptType ScriptType Handler name, for example OnClick or OnEvent.
---@return function? handler The handler, nil when none or the name is unknown.
function Frame:GetScript(scriptType) end

---Returns true when the handler name is one the frame API supports.
---The answer does not depend on the frame kind or on whether a handler is set: it is true for all supported names. To test whether a handler is set use GetScript(name) ~= nil.
---Returns false for an unknown name.
---@param scriptType ScriptType Handler name.
---@return boolean supported true for every supported handler name.
function Frame:HasScript(scriptType) end

---Returns whether the frame is clamped to the screen when moved with StartMoving.
---@return boolean clamped true when clamped.
function Frame:IsClampedToScreen() end

---Returns whether the frame is registered for the event.
---@param event EventName Event name.
---@return boolean registered true when registered; false for an unknown name.
function Frame:IsEventRegistered(event) end

---Returns whether the frame receives pointer input (see EnableMouse).
---@return boolean enabled true when enabled.
function Frame:IsMouseEnabled() end

---Returns whether SetMovable(true) was called. StartMoving only works on movable frames.
---@return boolean movable true when movable.
function Frame:IsMovable() end

---Returns whether the frame's position is saved between sessions (see SetUserPlaced).
---@return boolean userPlaced true when user placed.
function Frame:IsUserPlaced() end

---Registers the frame for a game event; the frame's OnEvent handler is then called with the event.
---Raises an error for an unknown event name or a non-string argument.
---Registering twice is harmless. Without an OnEvent script the event is dropped.
---@param event EventName Event name, for example PLAYER_LOGIN.
function Frame:RegisterEvent(event) end

---Sets which mouse buttons start a drag on the frame. The drag fires OnDragStart once the pointer has moved a few pixels with a registered button held, and OnDragStop on release.
---Replaces the previous registration; with no arguments it removes it. nil arguments are skipped. An unknown button name raises an error.
---The frame must be mouse enabled. It does not move the frame: call StartMoving in OnDragStart (the frame needs SetMovable(true)) and StopMovingOrSizing in OnDragStop.
---Error on UIParent: UIParent is protected.
---@param button1? "LeftButton"|"RightButton"|"MiddleButton" Button name, case-insensitive.
---@param button2? "LeftButton"|"RightButton"|"MiddleButton" Button name.
---@param button3? "LeftButton"|"RightButton"|"MiddleButton" Button name.
---@param button4? "LeftButton"|"RightButton"|"MiddleButton" Button name.
function Frame:RegisterForDrag(button1, button2, button3, button4) end

---Allows the frame to be moved with StartMoving.
---Raises an error on UIParent.
---@param movable? boolean? true to allow moving; false, nil or absent to forbid. Any value other than nil and false counts as true.
function Frame:SetMovable(movable) end

---Sets or clears the handler for a script type on this frame.
---Raises an error for an unknown script type, for a handler that is neither a function nor nil, and on UIParent.
---Handlers receive the frame as the first argument. OnUpdate also gets the seconds since its last call; see Frame:SetUpdateRate.
---Scripts used by widgets set here: OnReceiveDrag and OnItemDropWorld (item slots), OnVirtualRow (virtual lists), OnLabelBind, OnLabelUpdate and OnLabelUnbind (world labels).
---@param scriptType ScriptType Handler name, such as OnEvent, OnUpdate, OnShow, OnHide, OnClick, OnEnter, OnLeave, OnValueChanged. Case matters.
---@param handler? function? The function, or nil to remove the handler.
---@overload fun(self: Frame, scriptType: "OnClick", handler: (fun(self: Button, button: "LeftButton"|"RightButton"|"MiddleButton", down: boolean))?)
---@overload fun(self: Frame, scriptType: "OnDragStart", handler: (fun(self: Frame, button: "LeftButton"|"RightButton"|"MiddleButton"))?)
---@overload fun(self: Frame, scriptType: "OnDragStop", handler: (fun(self: Frame, button: "LeftButton"|"RightButton"|"MiddleButton"))?)
---@overload fun(self: Frame, scriptType: "OnEnter", handler: (fun(self: Frame))?)
---@overload fun(self: Frame, scriptType: "OnEnterPressed", handler: (fun(self: EditBox))?)
---@overload fun(self: Frame, scriptType: "OnEscapePressed", handler: (fun(self: EditBox))?)
---@overload fun(self: Frame, scriptType: "OnEvent", handler: (fun(self: Frame, event: EventName, ...: any))?)
---@overload fun(self: Frame, scriptType: "OnHide", handler: (fun(self: Frame))?)
---@overload fun(self: Frame, scriptType: "OnItemDropWorld", handler: (fun(self: Frame, kind: "bag"|"equip", slot: number|string))?)
---@overload fun(self: Frame, scriptType: "OnLabelBind", handler: (fun(self: Frame, label: Frame, info: table))?)
---@overload fun(self: Frame, scriptType: "OnLabelUnbind", handler: (fun(self: Frame, label: Frame))?)
---@overload fun(self: Frame, scriptType: "OnLabelUpdate", handler: (fun(self: Frame, label: Frame, info: table))?)
---@overload fun(self: Frame, scriptType: "OnLeave", handler: (fun(self: Frame))?)
---@overload fun(self: Frame, scriptType: "OnMouseDown", handler: (fun(self: Frame, button: "LeftButton"|"RightButton"|"MiddleButton"))?)
---@overload fun(self: Frame, scriptType: "OnMouseUp", handler: (fun(self: Frame, button: "LeftButton"|"RightButton"|"MiddleButton"))?)
---@overload fun(self: Frame, scriptType: "OnMouseWheel", handler: (fun(self: Frame, delta: number))?)
---@overload fun(self: Frame, scriptType: "OnReceiveDrag", handler: (fun(self: Frame, kind: "bag"|"equip", slot: number|string))?)
---@overload fun(self: Frame, scriptType: "OnShow", handler: (fun(self: Frame))?)
---@overload fun(self: Frame, scriptType: "OnSizeChanged", handler: (fun(self: Frame, width: number, height: number))?)
---@overload fun(self: Frame, scriptType: "OnSliceEnter", handler: (fun(self: Frame, slice: number))?)
---@overload fun(self: Frame, scriptType: "OnSliceLeave", handler: (fun(self: Frame, slice: number))?)
---@overload fun(self: Frame, scriptType: "OnTextChanged", handler: (fun(self: EditBox, userInput: boolean))?)
---@overload fun(self: Frame, scriptType: "OnUpdate", handler: (fun(self: Frame, elapsed: number))?)
---@overload fun(self: Frame, scriptType: "OnValueChanged", handler: (fun(self: Slider, value: number))?)
---@overload fun(self: Frame, scriptType: "OnVirtualRow", handler: (fun(self: ScrollFrame, row: Frame, index: number, isNew: boolean))?)
function Frame:SetScript(scriptType, handler) end

---Starts moving the frame with the pointer. The frame follows the pointer until StopMovingOrSizing is called or the mouse button is released.
---Raises an error when the frame is not movable (call SetMovable(true) first) and on UIParent.
---Starting a second move stops the first. The move replaces all anchors with one bottom left anchor on UIParent.
---Call it from OnMouseDown or OnDragStart.
function Frame:StartMoving() end

---Stops a move started by StartMoving.
---Does nothing when this frame is not being moved. Raises an error on UIParent.
---When SetUserPlaced(true) is on and the frame has a name, the position is saved for the addon.
function Frame:StopMovingOrSizing() end

---@class GameTooltip : Frame
local GameTooltip = {}

---Sets the text of a Button, CheckButton or EditBox, or replaces the content of a GameTooltip with one line.
---Button and CheckButton: sets the label text. The text is cleaned of control characters and cut to the text length cap; it raises an error when the addon's total text cap would be exceeded.
---EditBox: sets the content, cut to SetMaxLetters, newlines turned into spaces unless SetMultiLine(true). Fires OnTextChanged when the content changed.
---GameTooltip: clears all lines, then adds one line. Call Show afterwards to display it.
---Other frame kinds raise "'SetText' is not available on a <kind>". Raises an error for an argument that is not a string, number or nil.
---@param text string|number? The text. A number is converted to text. nil or absent gives an empty string.
---@param r? number GameTooltip only: red 0..1 of the line. Default 1.
---@param g? number GameTooltip only: green 0..1. Default 1.
---@param b? number GameTooltip only: blue 0..1. Default 1.
function GameTooltip:SetText(text, r, g, b) end

---@class Slider : Frame
local Slider = {}

---Sets the step a Slider rounds its value to.
---Slider only; other kinds raise an error. Steps count from the slider's minimum.
---The default is no step: the value is continuous when dragged. With no step, the mouse wheel moves the value by one twentieth of the range.
---@param step number Step size. 0 or less turns stepping off.
function Slider:SetValueStep(step) end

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

-- Charter addon API: timers. C_Timer.After, C_Timer.NewTicker and the ticker handle, plus GetTime and OnUpdate rate.
-- Generated from the client's source for client version 0.1.12-alpha. Do not edit by hand.
-- Unofficial community-made client, not affiliated with the game's developers.
-- Read with: limits-and-sandbox

---@class C_Timer
C_Timer = {}

---Calls a function once after a delay.
---The delay is clamped to the range 0.05 to 86400 seconds.
---At most 64 live timers per addon (tickers and one-shot timers together); more raises an error.
---Raises an error when seconds is not a number or callback is not a function.
---Returns no handle; a one-shot timer cannot be cancelled.
---May be called anywhere Lua runs: at file level while loading, and inside event handlers, OnUpdate, slash commands and other timer callbacks. The delay counts from the call.
---Timers run on the UI frame, so the actual delay is rounded up to the next frame. They stop when the addon is reloaded or disabled.
---@param seconds number delay in seconds
---@param callback function called with no arguments (a ticker callback, in contrast, receives the ticker handle)
function C_Timer.After(seconds, callback) end

---Calls a function repeatedly at a fixed interval and returns a handle to cancel it.
---The interval is clamped to 0.05 to 86400 seconds.
---iterations is clamped to 1 to 1000000.
---At most 64 live timers per addon; more raises an error.
---Raises an error when seconds is not a number, callback is not a function, or iterations is neither a number nor nil.
---The first call comes one full interval after NewTicker returns, not immediately. May be called anywhere Lua runs, including event handlers and other timer callbacks; a ticker counts toward the per-addon timer limit until it is cancelled or its iterations run out.
---A finite ticker is released just before its last call, so inside that last callback ticker:IsCancelled() already returns true.
---When the game falls behind, missed ticks are not replayed: the next tick is scheduled one interval after the current time.
---@param seconds number interval in seconds
---@param callback function called with the ticker handle as its only argument
---@param iterations? number number of calls, then the ticker ends; nil repeats until cancelled
---@return TimerHandle ticker handle with Cancel and IsCancelled methods
function C_Timer.NewTicker(seconds, callback, iterations) end

---Returns the current server time as a whole number of seconds.
---Use GetTime for frame-to-frame timing; this is wall-clock time.
---The value is Unix time: whole seconds since 1970-01-01 00:00:00 UTC. It follows the clock the game server sends with the world state (carried on between updates) and falls back to the UTC clock of the player's computer until the server has sent one, so it matches what the game itself shows (craft timers, raid countdowns) and has no time zone; there is no function for the local time zone.
---UTC time of day: local t = GetServerTime() % 86400; local text = string.format("%02d:%02d:%02d", math.floor(t / 3600), math.floor(t / 60) % 60, t % 60). string.format accepts numbers with an integral value for %d; wrap other values in math.floor first.
---@return number serverTime Unix time in whole seconds (UTC); 0 when unknown
function GetServerTime() end

---Returns the addon clock in seconds as a number with fractions.
---The clock only moves forward and is not tied to wall-clock time; use it for differences. Combat event times and CombatGetState use the same clock.
---The value is stable within one frame.
---@return number seconds seconds on the addon clock
function GetTime() end

---@class TimerHandle
local TimerHandle = {}

---Stops the ticker. Does nothing when it already ended or was cancelled.
function TimerHandle:Cancel() end

---Returns whether the ticker is no longer running.
---@return boolean cancelled true after Cancel or after the last iteration
function TimerHandle:IsCancelled() end

-- Charter addon API: messaging. Slash commands, the addon message bus, ExportAPI and ImportAPI, chat output.
-- Generated from the client's source for client version 0.1.12-alpha. Do not edit by hand.
-- Unofficial community-made client, not affiliated with the game's developers.
-- Read with: limits-and-sandbox

---Table of slash command handlers. To register a command, set SLASH_NAME1 = "/word" (and optionally SLASH_NAME2 and further aliases) as globals and SlashCmdList["NAME"] = function(msg) ... end, where NAME is any key of at most 40 chars. The handler receives the text after the command word (trailing whitespace trimmed, length-capped) or an empty string. Words are a slash followed by letters and digits only, case-insensitive, and must not be one of the reserved words (see slashReservedWords). The handler runs a moment later on the game tick, not inside the chat call, and counts as a player action. Only a limited number of commands and aliases per addon are read; the first loaded addon wins when two register the same word.
---@type table<string, fun(msg: string)>
SlashCmdList = nil

---Publishes a table of functions and values that other addons can fetch with ImportAPI.
---Each addon has one export; calling ExportAPI again replaces it.
---At most 64 string-keyed entries, key length 1 to 64; non-string keys and longer keys are skipped. Too many entries raises an error.
---Plain values are copied at the time of the call; later changes to the table are not seen. A value that is too large or too deep (more than 3 levels, 256 nodes) raises an error.
---Exported functions run inside the exporting addon under its own time budget.
---Raises an error when the argument is not a table.
---@param api table table with string keys; functions and plain values (booleans, numbers, strings, small tables)
function ExportAPI(api) end

---Returns the API another addon published with ExportAPI.
---Returns nil when the argument is not a string, the addon is not loaded, is yourself, or exports nothing.
---The returned table is read-only; assigning to it raises an error. pairs() on it finds no entries, read fields by name.
---Calling an imported function copies the arguments, runs the function in the other addon under its own time budget, and copies back at most 4 results. Arguments and results must be plain data; passing a function raises an error.
---At most 8 arguments; more raises an error. Nested imported calls are limited to 3 levels.
---A call raises an error when the other addon is no longer running or its function fails.
---Import after both addons have loaded (for example in PLAYER_LOGIN); load order is not guaranteed.
---@param addonId? string id of the other addon, case-insensitive
---@return table? api read-only proxy of the export, or nil
function ImportAPI(addonId) end

---Returns whether an addon is loaded and running.
---Returns false when the argument is not a string. Returns true for your own id.
---@param addonId? string addon id, case-insensitive
---@return boolean loaded true when running
function IsAddonLoaded(addonId) end

---Registers a handler for messages other addons send with a prefix.
---One handler per prefix per addon; registering again replaces it.
---At most 16 prefixes per addon.
---Raises an error for a bad prefix, too many prefixes, or a non-function handler.
---Messages are delivered on the UI frame, not inside SendAddonMessage. The sender does not receive its own message.
---The bus is local to this client; nothing is sent over the network.
---@param prefix string 1 to 16 characters from A-Z, a-z, 0-9, _ and -
---@param handler function called with the prefix, the payload copy and the sender addon id
function RegisterAddonMessage(prefix, handler) end

---Places text into the player's chat input box. It never sends the text; the player presses Enter.
---Works only while a player-caused script runs (slash command or click handler); otherwise returns false.
---At most one accepted call per 1 second per addon.
---Control characters and leading slashes, backslashes and spaces are removed; the text is cut to 200 characters. Empty text returns false.
---Returns false when the argument is not a string or no chat box is available.
---@param text? string text to place
---@return boolean placed true when the text was placed
function ReportToChatBox(text) end

---Sends a message to other addons registered for the prefix.
---The payload is copied. Strings up to 4096 characters; tables up to 3 levels and 256 nodes; functions inside tables are dropped.
---At most 100 sends per second per addon; the queue holds 256 messages.
---Raises an error for a bad prefix or a nil, function or userdata payload.
---Local only; nothing is sent over the network. The sender does not receive its own message.
---@param prefix string 1 to 16 characters from A-Z, a-z, 0-9, _ and -
---@param payload string|number|boolean|table data to send; tables may hold only booleans, numbers, strings and nested tables
---@return boolean ok true when queued
---@return string? reason failure reason: "rate limit", "payload too large or too deep" or "queue full"
function SendAddonMessage(prefix, payload) end

---Removes your handler for a message prefix.
---Does nothing when the argument is not a string or the prefix was not registered.
---@param prefix? string prefix to stop receiving
function UnregisterAddonMessage(prefix) end

-- Charter addon API: saved-variables-and-toc. The .toc manifest format, file layout, load order and saved variables.
-- Generated from the client's source for client version 0.1.12-alpha. Do not edit by hand.
-- Unofficial community-made client, not affiliated with the game's developers.
-- Read with: overview, limits-and-sandbox

-- TOC directives
--   ## author: Author name shown in the Addons window.
--   ## defaultenabled: Whether the addon is on before the player has chosen. Same meaning as DefaultState: 1 enabled, 0 disabled. Only addons shipped with the client honour it; addons the player installed are always off until the player turns them on.
--   ## defaultstate: Whether the addon is on before the player has chosen. Same meaning as DefaultEnabled. Only addons shipped with the client honour it; addons the player installed are always off until the player turns them on. If both lines are present they are separate keys and the later line wins.
--   ## dependencies: Addons that must load before this one. Same as RequiredDeps. If a listed addon is missing, disabled or fails to load, this addon is not loaded either and the Addons window shows the reason. If both Dependencies and RequiredDeps appear, they are separate keys and the later line wins.
--   ## interface: The addon API generation the addon was written for. Use 1. A missing or non numeric value is a toc error and the addon is not listed.
--   ## notes: One line description shown in the Addons window.
--   ## optionaldeps: Addons that this one can use but does not need. If present and loading they load first; if missing, disabled or failed, this addon still loads. Check for them at runtime (for example with IsAddonLoaded).
--   ## replaces: Component ids of the game's own interface that this addon is allowed to replace through Charter.UI.RegisterComponent or ReplaceComponent. A component not listed here cannot be registered. The ids are game defined and an unknown id fails at registration; locked components (sign-in, account, settings, addons manager, confirmation dialogs, trade, loading, layout editor, photo mode and similar) can never be replaced. Invalid ids are ignored with a warning.
--   ## replacescontract: The major version of the replacement contract the addon was written against. It must equal the contract version the game provides for each replaced component, otherwise registration is rejected with a needs-update message. A spec field contract passed to RegisterComponent overrides this value.
--   ## requestedactions: Protected action ids (for Charter.UI.Do) the addon intends to use. An action not listed here is refused with NOT_PERMITTED even from an allowed component. Unknown action ids are accepted by the toc parser and simply never match.
--   ## requireddeps: Addons that must load before this one. Same as Dependencies. If a listed addon is missing, disabled or fails to load, this addon is not loaded either and the Addons window shows the reason.
--   ## savedvariables: Names of global Lua variables saved for the account (shared by all characters) and restored at the next load. Before your files run, each listed variable that has saved data is set as a global; if nothing was saved the global is nil, so initialise it right at file level: MyDB = MyDB or {} (no need to wait for ADDON_LOADED). The current values are written on /reload, on quit, on a zone change (rate limited) and when the addon is disabled by errors, never on any other action, so a crash can lose recent changes. The names must be valid Lua identifiers and must not be host or library globals (CreateFrame, UIParent, string, table, anything starting with Charter, C_, Unit, Combat, GetNum or two underscores); a bad name is a toc error.
--   ## savedvariablespercharacter: Names of global Lua variables saved separately for each character and restored when that character plays (a character's own settings, bars, pins). Same rules, limits and write triggers as SavedVariables, but the data is kept in its own file per character; the file name uses an opaque hash, never the character name. The character is not known on the login screen, so a variable listed here is placed when the player enters the world, before PLAYER_LOGIN is delivered: files that run earlier see nil (or whatever they created, such as MyCharDB = MyCharDB or {}), and that value is replaced by the saved one only when the character has saved data. If the player switches character without restarting, the global is replaced by the other character's table: read the global each time instead of keeping the table in a local. A name also listed in SavedVariables stays account wide. A cyclic, too deep or too large table is not saved.
--   ## title: Display name shown in the Addons window.
--   ## version: Version text of the addon, shown in the Addons window. Free text, not interpreted. To state which addon API version the addon needs, use the X-ApiVersion field.
-- TOC layout
--   An addon is one folder. The folder name is the addon id: letters, digits, underscore and hyphen only, at most 64 characters, not a Windows device name such as CON or COM1. A folder with any other name is skipped and reported.
--   The folder must contain a manifest named exactly <FolderName>.toc (for the folder MyAddon, MyAddon/MyAddon.toc) and the Lua files it lists.
--   Toc line syntax: a line starting with ## is a directive written as '## Key: value'. Keys are case-insensitive and may not repeat (a repeated key is a toc error). A line starting with a single # is a comment. Blank lines are ignored. Any other line is a Lua file to load. Unknown keys produce a warning and are ignored; keys starting with X- are custom fields (up to 32) stored for tools and the Addons window and otherwise ignored.
--   Line details: lines end with LF or CRLF (a UTF-8 byte order mark at the start of the file is skipped). Leading and trailing spaces of a line are removed; blank lines are ignored. In a directive the text before the first colon is the key and the rest, trimmed, is the value; '##Title:x' and '## Title : x' also work. Key names are case-insensitive for known keys and for X- fields ('## interface: 1' equals '## Interface: 1'), and a key may appear only once. A '##' line without a colon is ignored with a warning, so write comments with a single #. A '#' comment must be on its own line; text after a value is part of the value.
--   X-ApiVersion: the addon API version the addon needs. Accepted format: major.minor or major.minor.patch, whole numbers without leading zeros (for example 1.1 or 1.1.0); a -prerelease or +build suffix is allowed. A single number such as 1 is unreadable. The client's own version is 1.1 (GetAPIVersion). The addon is compatible when its major number equals the client's and its version is not newer than the client's and not older than the oldest supported version. It only affects the label in the Addons window ('API x (compatible)' or '(NOT supported)'); it never stops the addon from loading. Without X-ApiVersion the window shows the Interface number and counts Interface: 1 as compatible.
--   X-Capabilities: a list of capability names such as content.read, inventory.read. The line is stored like any other X- field and nothing reads it. It does not request, grant or show anything; the host grants capabilities by policy (see capabilities). You may write it as documentation for readers of the toc. All other X- fields (up to 32, name letters, digits, underscore and hyphen after X-, total name length 3 to 48) are stored and otherwise ignored.
--   Minimal complete toc (save as MyAddon/MyAddon.toc; every line shown is valid):
--   ## Interface: 1
--   ## Title: My Addon
--   ## Notes: Shows a greeting.
--   ## Author: Jane
--   ## Version: 1.0.0
--   ## SavedVariables: MyAddonDB
--   # comment lines start with one #
--   
--   main.lua
--   ui/options.lua
--   Only '## Interface' and at least one .lua file line are required.
--   File lines are paths relative to the addon folder with forward slashes. Each segment may contain only letters, digits, underscore, hyphen and dot; no .. or . segments, no leading slash, no backslashes, no spaces or other characters, no segment ending in a dot; at most 4 segments and 128 characters; the name must end in .lua. Duplicates are an error. Files load in the order listed, at most 64 files. A listed file that is missing makes the whole addon fail to load.
--   Toc limits: 16384 characters in total, 512 per line, a NUL character is rejected, directive values must not contain control characters. A toc with errors makes the addon invisible to the game; it is reported as a problem.
--   Each Lua file is limited to 98304 characters and the files of one addon to 4194304 bytes in total. Files share one Lua environment per addon, so a global set in an earlier file is visible in later files. Every addon has its own environment; addons talk to each other only through the message bus and ExportAPI/ImportAPI.
--   Saved variables are written to the player's addon data folder, one file per addon, as JSON. They are loaded before your first Lua file runs, so a global listed in SavedVariables already holds its saved value (or nil when nothing was saved) at file level: initialise it right there with MyDB = MyDB or {}; waiting for ADDON_LOADED is not needed. The host writes the current value of each listed global at exactly these moments: on /reload (also when the player enables or disables an addon, which reloads), when the client quits, on a zone change (at most once every 30 seconds, counted from the previous save of any kind), and when the addon is disabled by errors. Nothing is written when the player drags or moves a frame, changes a setting or closes a window, and there is no save event and no way to force a save. If the client crashes or the process is killed, everything changed since the last of those moments is lost, so a long session without a zone change or reload is not on disk yet.
--   What can be saved: booleans, numbers, strings and tables of them, nested to a limited depth (12 levels) with limited nodes (200000), string length (65536), key length (256) and file size (2097152 bytes). Functions, userdata, threads, nil values, NaN and infinite numbers and table keys that are not strings or numbers are dropped silently. Tables with keys exactly 1..n are stored as arrays. Metatables are not saved. A variable that is too deep, cyclic, has a too long string or exceeds the caps makes the whole save fail: nothing is written, the previous file stays, and an error is logged for the addon.
--   A corrupt save file is moved aside and the previous backup is restored if there is one, otherwise the addon starts with nil variables and a log line says so.
--   Arguments must be a plain table with exactly the documented keys, with exact types (numbers are not read from strings, ints must be whole numbers). Any mistake returns INVALID_ARG.
--   Each refusal counts as a strike; 20 strikes within 60 seconds switch all of the addon's actions off for the session (SUSPENDED). Calls are also rate limited per action, per tier and in total (10 calls per second for all actions together); a call over a limit returns RATE_LIMITED.
-- TOC loadOrder
--   Only enabled addons load. Addons the player installed are off until the player enables them in the Addons window; addons shipped with the client follow their toc default. There is also a global switch that turns every addon off. Enable and disable changes take effect at the next /reload.
--   Addons load one per rendered frame, in dependency order. Required dependencies (Dependencies or RequiredDeps) always load first; optional dependencies load first when present and loading. Between addons with no ordering constraint, the addon id decides, compared case-insensitively, so the order never depends on the order of folders on disk.
--   A required dependency that is missing, disabled or failed to load stops the addon from loading, with the status MissingDependency, DisabledDependency or DependencyFailed shown in the Addons window. A missing optional dependency has no effect.
--   A cycle of required dependencies stops every addon in the cycle (status Cycle). A cycle that exists only through optional dependencies is broken and the addons still load.
--   If two folders have the same id, the one shipped with the client wins over the one the player installed; the other is ignored (status DuplicateShadowed).
--   Before an addon's files run, the host creates its environment and sets any saved variables as globals. The files then run top to bottom in toc order. ADDON_LOADED fires after the last file ran, with the addon id as first argument. PLAYER_LOGIN and then PLAYER_ENTERING_WORLD fire once every addon has loaded and the player is in the world.
--   If a file fails to load or run (a syntax error or an error at top level), the addon is marked load failed and torn down. At run time an addon that raises repeated errors in a short time, runs over its time budget repeatedly or uses too much CPU is disabled for the session; its frames and handlers are removed and its saved variables are written once.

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

-- Charter addon API: capabilities-and-actions. Capabilities an addon can request and the protected actions with their tiers.
-- Generated from the client's source for client version 0.1.12-alpha. Do not edit by hand.
-- Unofficial community-made client, not affiliated with the game's developers.
-- Read with: saved-variables-and-toc, ui-replacement

---Capabilities an addon can ask for with ## X-Capabilities.
---@alias Capability
---| "abilities.read" # Grants read access to your own ability cooldowns, action bars and cast state (C_Ability, C_ActionBar, C_Cast). Never exposes other players' cooldowns or casts. Functions return nil while it is missing. Granted by the host: automatically to every running addon. An X-Capabilities line in the toc is informational only and neither requests nor grants it.
---| "auras.read" # Grants read access to the buffs and debuffs on yourself, your target and your party members (C_Aura). Never exposes auras of anyone else. Granted by the host: automatically to every running addon. An X-Capabilities line in the toc is informational only and neither requests nor grants it.
---| "combat.thirdparty" # Grants delivery of COMBAT_EVENT entries where neither side is you, your pet or your group (strangers fighting nearby). Without it those events are silently dropped before they reach the addon; events involving you or your group are always delivered. Only meaningful for damage meters. Granted by the host: only to addons shipped with the client, not to addons the player installed. An X-Capabilities line in the toc is informational only and neither requests nor grants it.
---| "content.read" # Grants read access to game definitions: items, abilities, effects (auras) and quests, and their tooltip lines (C_Content, GetItemInfo, GetAbilityInfo, GetClassInfo). Exposes static game data only, never account or other players' data. Granted by the host: automatically to every running addon. An X-Capabilities line in the toc is informational only and neither requests nor grants it.
---| "housing.read" # Grants read access to your own housing lot and build mode state (C_Housing, C_Build). Never exposes other players' lots. Granted by the host: automatically to every running addon. An X-Capabilities line in the toc is informational only and neither requests nor grants it.
---| "input.read" # Grants read access to modifier key state and whether the pointer is over the game interface (C_Input). Never exposes typed text or other key presses. Granted by the host: automatically to every running addon. An X-Capabilities line in the toc is informational only and neither requests nor grants it.
---| "inventory.read" # Grants read access to your own bags, equipment, held tools and the container you currently have open (C_Container). Never exposes other players' inventories. Granted by the host: automatically to every running addon. An X-Capabilities line in the toc is informational only and neither requests nor grants it.
---| "locale.read" # Grants read access to the current locale, shared game strings, coin text and the font role list (C_Locale). Granted by the host: automatically to every running addon. An X-Capabilities line in the toc is informational only and neither requests nor grants it.
---| "map.read" # Grants read access to your own position band, points of interest and map pins (C_Map). Never exposes the positions of other players. Granted by the host: automatically to every running addon. An X-Capabilities line in the toc is informational only and neither requests nor grants it.
---| "party.read" # Grants read access to your party roster, leader and the unit data of party members (C_Party, party1 to party4 unit tokens). Granted by the host: automatically to every running addon. An X-Capabilities line in the toc is informational only and neither requests nor grants it.
---| "player.read" # Grants read access to your own experience, coin, stats, stamina, breath and power values (C_Player). Granted by the host: automatically to every running addon. An X-Capabilities line in the toc is informational only and neither requests nor grants it.
---| "quests.read" # Grants read access to your own quest log and the town quest state (C_Quest, C_TownQuest). Never exposes other players' quests. Granted by the host: automatically to every running addon. An X-Capabilities line in the toc is informational only and neither requests nor grants it.
---| "units.anchor" # Grants frames that follow the head of the player, target or a party member on screen (world labels and unit anchors). The addon never receives screen or world coordinates, only a frame that moves. Granted by the host: automatically to every running addon. An X-Capabilities line in the toc is informational only and neither requests nor grants it.

---Protected action ids for Charter.UI.Do and ## RequestedActions.
---@alias ProtectedAction
---| "bar.use" # Presses a slot of the action bar as if the player clicked it: casts the ability, uses the tool or consumes the item in that slot. Arguments: bar (1 main bar, 2 second bar, 3 consumables bar) and slot (1-based slot number on that bar). tier T2
---| "companions.dismiss" # Dismisses your companions, the same as the dismiss button of the default player frame. Takes no arguments. tier T2
---| "companions.heel" # Calls your companions to heel, the same as the heel button of the default player frame. Takes no arguments. tier T2
---| "equip.set" # Wears the item in a bag slot in the named equipment slot. Arguments: slot (0-based bag slot index of the item) and to (equipment slot name, see the actionEquipTargets constant). tier T2
---| "equip.unequip" # Takes off the item worn in an equipment slot (or puts away the held tool). Argument: slot (equipment slot name, see the actionUnequipSlots constant). tier T2
---| "item.drop" # Drops (or destroys, for unique items) the stack in a bag slot. Argument: slot (0-based bag slot index). The call does not drop anything itself: it makes the game open its own confirmation dialog describing the stack, and the item is dropped only if the player accepts that dialog. tier T3
---| "item.move" # Moves or splits a stack inside your bags, as a drag does. Arguments: from (0-based source slot), to (0-based destination slot) and optional count (how many to move; the whole stack when omitted). tier T2
---| "item.use" # Uses, equips, places or rides the stack in a bag slot, the same as clicking it in the default bag window. Argument: slot (0-based bag slot index). tier T2
---| "party.invite" # Invites your current target to your party, the same as the Invite button of the default target frame. Takes no arguments; the player to invite is whatever you currently target. tier T2
---| "target.clear" # Clears your current target. Takes no arguments. Succeeds even when nothing is targeted. tier T2
---| "target.set" # Targets your pet or a party member. Argument: unit (see the actionTargetUnits constant). tier T2
---| "unit.menu" # Opens the context menu of your current target (trade, inspect, follow, party) at the pointer, as a right click on the default unit frame does. Takes no arguments. tier T0
---| "window.toggle" # Opens or closes one of the game's own windows. Argument: id (window name, see the windowIds constant). tier T0

-- Charter addon API: limits-and-sandbox. Every numeric limit, the sandbox rules, available Lua libraries and error behaviour.
-- Generated from the client's source for client version 0.1.12-alpha. Do not edit by hand.
-- Unofficial community-made client, not affiliated with the game's developers.
-- Read with: overview

-- Numeric limits read from the client code
--   AbilityApi.MaxAuras = 40  Highest aura index a unit exposes to C_Aura. Index arguments above it return nil and the aura count is clamped to it.
--   AbilityApi.MaxBars = 12  Number of action bars visible to C_ActionBar. The bar count is clamped to it and bar indexes above it return nil.
--   AbilityApi.MaxKnown = 256  Number of known abilities (and ability cooldown entries) visible to C_Ability. The count is clamped to it and indexes above it return nil.
--   AbilityApi.MaxSlots = 16  Number of slots per action bar visible to C_ActionBar. The slot count is clamped to it and slot indexes above it return nil.
--   AddonDiscovery.MaxAddonsPerRoot = 256  Addon folders accepted from one addon location, taken in case-insensitive name order. Further folders are ignored and reported as a discovery problem.
--   AddonDiscovery.MaxFileBytes = 98304  Size of one .lua file of an addon. A larger file makes the whole addon fail discovery with a 'file too large' problem and it is not loaded. Catalog installs apply the same cap.
--   AddonDiscovery.MaxTotalBytes = 4194304  Total size of all .lua files of one addon. An addon over it fails discovery with an 'addon too large' problem and is not loaded.
--   AddonEventDispatcher.MaxEventsPerFrame = 512  Most queued events delivered to addons in one rendered frame. Events beyond it, or beyond the frame's Lua time budget, stay queued for the next frame.
--   AddonEventDispatcher.MaxTrackedUnits = 128  Distinct units tracked by the UNIT_HEALTH throttle. When the table is full, UNIT_HEALTH for a new unit is not delivered.
--   AddonEventDispatcher.UnitHealthMinInterval = 0.1  UNIT_HEALTH is delivered at most once per unit per this interval. Changes inside the interval are held and delivered once at its end, so the last change is never lost.
--   AddonEventQueue.MaxCapacity = 1048576  Upper bound of the host event queue size. The queue is a ring that drops its oldest event when full; the default queue is much smaller than this bound.
--   AddonFrame.MaxAnchors = 4  Anchor points one frame can hold, one per distinct anchor point name. SetPoint with a new point name beyond it raises 'too many anchors'; reusing a point name replaces that anchor.
--   AddonHost.CpuDisableMs = 6.0  Average Lua time per frame of one addon above which the addon is disabled for the session. Measured over 10 seconds.
--   AddonHost.CpuDisableSeconds = 10.0  Length of the window in which the average Lua time per frame is compared with the disable limit.
--   AddonHost.CpuThrottleMs = 1.5  Average Lua time per frame of one addon above which the addon is throttled: its OnUpdate handlers then run at most about 10 times a second. Measured over 3 seconds.
--   AddonHost.CpuThrottleSeconds = 3.0  Length of the window in which the average Lua time per frame is compared with the throttle limit.
--   AddonHost.LogCapacity = 200  Entries the host error log keeps. Older entries are dropped.
--   AddonHostConfig.ErrorWindowSeconds = 10.0  Length of the window in which errors are counted.
--   AddonHostConfig.FrameBudgetMs = 2.0  Total Lua time per rendered frame for all event handlers, OnUpdate, OnShow and OnHide calls together. Work beyond it waits for the next frame.
--   AddonHostConfig.MaxErrorsInWindow = 5  Errors within the error window that disable an addon for the rest of the session.
--   AddonIds.MaxIdLength = 64  Longest addon id (the addon folder name and toc name). An addon with a longer id is rejected at discovery. Allowed characters are letters, digits, underscore and hyphen.
--   AddonIds.MaxKeyLength = 48  Longest file-name-safe key the host derives from free text such as a character name for per-character saved variable files. Longer text is shortened and given a hash suffix.
--   AddonLimits.AllocWindowSeconds = 2.0  Length of the rolling window over which an addon's total allocation is counted against 67108864.
--   AddonLimits.CallBudgetMs = 5.0  Wall-clock time one callback (event handler, OnUpdate, script handler, timer, slash command, bus message) may run. Over budget the call is aborted, an error is logged and it counts toward 3. pcall cannot catch an abort.
--   AddonLimits.HookInstructionInterval = 100  The sandbox checks the time and memory budgets every this many Lua VM instructions. A tight loop is therefore stopped within a few instructions of the deadline.
--   AddonLimits.LoadBudgetMs = 250.0  Wall-clock time one addon file may run at load (its top-level chunk). Over budget the load is aborted, the addon fails to load and the rest of its files are not run.
--   AddonLimits.MaxAbortsBeforeDisable = 3  Budget aborts (time or memory) after which the addon is disabled for the rest of the session. The count is cumulative for the session and is not reset by time.
--   AddonLimits.MaxAllocBytesPerWindow = 67108864  Total managed memory an addon may allocate inside one 2 window, summed over all its calls. Exceeding it disables the addon for the session. Freed memory still counts: it measures allocation, not retained size.
--   AddonLimits.MaxCallDepth = 1000  Maximum Lua call depth. Deeper recursion raises a catchable stack overflow error.
--   AddonLimits.MaxMemoryDeltaBytes = 67108864  Memory one top-level call may allocate. Over it the call is aborted with 'script used too much memory' (not catchable by pcall) and counts toward 3.
--   AddonLimits.MaxPatternChars = 256  Longest pattern accepted by string.find, string.match, string.gmatch and string.gsub. A longer pattern raises 'pattern too long'.
--   AddonLimits.MaxPatternSteps = 4000000  Backtracking steps one pattern-matching call may take. Over it the call raises 'pattern too complex'. The wall-clock budget is checked during matching as well.
--   AddonLimits.MaxPrintChars = 1000  Longest line print() writes. Longer text is cut and ends with '...'. print output goes to the developer log, never to chat.
--   AddonLimits.MaxSortElements = 100000  Largest array table.sort accepts. A larger table raises 'table too large to sort'.
--   AddonLimits.MaxSourceChars = 98304  Longest source text of one Lua file. A longer file is not run: an error 'script too large' is logged and the addon fails to load.
--   AddonLimits.MaxStringChars = 1048576  Longest string string.rep, string.format, string.gsub and table.concat will build. A larger result raises 'resulting string too large'.
--   AddonLimits.MaxSubjectChars = 65536  Longest subject string accepted by string.find, string.match, string.gmatch and string.gsub. A longer string raises 'string too long for pattern matching'.
--   AddonLimits.MaxUnpackCount = 8000  table.unpack and unpack refuse to return this many values or more ('too many results to unpack'), so the usable maximum is one less.
--   AddonLimits.PrintBurst = 50.0  Size of the print() token bucket: lines that may be printed in a burst before the rate limit applies.
--   AddonLimits.PrintLinesPerSecond = 20.0  Sustained print() rate (token bucket refill). Lines over the rate are dropped, with one note '(print output suppressed...)' per burst. No error is raised.
--   AddonMessageBus.MaxCallArgs = 8  Arguments a call to a function imported with ImportAPI may pass. More arguments raise an error.
--   AddonMessageBus.MaxCallDepth = 3  Nesting depth of calls between addons through ImportAPI proxies. A deeper call raises 'imported calls nested too deeply'.
--   AddonMessageBus.MaxCallResults = 4  Return values passed back from an imported function call. Further return values are dropped without error.
--   AddonMessageBus.MaxExportEntries = 64  Entries one ExportAPI table may contain. More entries raise 'ExportAPI: too many entries'.
--   AddonMessageBus.MaxPayloadChars = 4096  Longest string inside a SendAddonMessage payload or an imported-call argument or result. Bus payloads are also limited to a nesting depth of 3 and 256 values. An oversized payload makes SendAddonMessage return false, 'payload too large or too deep'.
--   AddonMessageBus.MaxPrefixChars = 16  Longest message prefix (letters, digits, underscore, hyphen). A bad prefix raises an argument error in RegisterAddonMessage and SendAddonMessage.
--   AddonMessageBus.MaxPrefixesPerAddon = 16  Distinct prefixes one addon may register handlers for. Registering another raises 'too many message prefixes'. Re-registering an existing prefix replaces its handler.
--   AddonMessageBus.MaxQueue = 256  Messages waiting for delivery across all addons. SendAddonMessage returns false, 'queue full' while it is full.
--   AddonMessageBus.SendsPerSecond = 100  SendAddonMessage calls one addon may make per second (token bucket). Over the rate the call returns false, 'rate limit'.
--   AddonPrefs.MaxEntries = 1024  Addons the host remembers an enabled or disabled choice for. Choices for further addons are not stored.
--   AddonTimers.MaxInterval = 86400.0  Longest timer delay or ticker interval. A longer value is silently clamped to it.
--   AddonTimers.MaxIterations = 1000000  Most repetitions of a C_Timer.NewTicker. A larger count is silently clamped; nil means repeat until cancelled.
--   AddonTimers.MaxPerAddon = 64  Live timers and tickers one addon may hold. Creating another raises 'too many timers'. A finished timer frees its place.
--   AddonTimers.MinInterval = 0.05  Shortest timer delay or ticker interval. A shorter, zero or negative value is silently raised to it.
--   ChatBoxApi.MaxChars = 200  Longest text ReportToChatBox places in the chat input box. Longer text is cut. Control characters and leading slashes are removed.
--   ChatBoxApi.MinIntervalSeconds = 1.0  Minimum time between two accepted ReportToChatBox calls of one addon. A call inside the interval returns false and does nothing.
--   CombatApi.ArgSlots = 12  Size of the argument slot layout reserved for combat events. Not enforced by the combat code and not visible to addons.
--   CombatApi.MaxPerFrame = 256  COMBAT_EVENT deliveries into Lua per frame, summed over all addons. Events beyond it are dropped, not delayed.
--   CombatApi.MaxUnits = 512  Distinct combat units the host remembers names and classes for. When the table is full it is cleared and rebuilt from new events.
--   CombatFightTracker.Gap = 5.0  Seconds without a hostile combat event in the group scope after which a fight ends (COMBAT_FIGHT_END fires).
--   ContainerApi.MaxContainerSlots = 200  Slots of an open container (loot window or similar) visible to C_Container. The slot count is clamped to it and larger indexes return nil.
--   ContainerApi.MaxEquip = 24  Equipment slots visible to C_Container. The count is clamped to it.
--   ContainerApi.MaxSlots = 200  Bag slots visible to C_Container. The slot count is clamped to it and slot indexes above it return nil.
--   ContainerApi.MaxTools = 32  Tool entries visible to C_Container. The count is clamped to it.
--   ContentApi.MaxFields = 96  Fields C_Content.GetInfo writes into the result table. Fields beyond it are not written.
--   ContentApi.MaxIndex = 200000  Largest index C_Content.GetIdAt accepts and the largest count C_Content.GetCount reports. Larger indexes return nil.
--   ContentApi.MaxTipLines = 40  Tooltip lines C_Content returns for one entry. Further lines are cut.
--   DataApi.ApiMajor = 1  Major version of the addon API, the first value of GetAPIVersion. It changes when the API breaks compatibility.
--   DataApi.ApiMinor = 1  Minor version of the addon API, the second value of GetAPIVersion. It changes when the API gains functions.
--   DataApi.MaxNameChars = 64  Longest name or identifier string the data functions return (unit, class, ability and item names). Longer text is cut.
--   DataApi.MaxPartyOthers = 4  Highest party unit token index: party1 to party4 are valid, party5 and above are not valid unit tokens.
--   DataApi.MaxRaid = 40  Highest raid unit token index and the cap of GetNumGroupMembers: raid1 to raid40 are valid, raid41 and above are not valid unit tokens.
--   DataApi.MaxTextChars = 128  Longest zone or subzone text returned by GetZoneText and GetSubZoneText. Longer text is cut.
--   FrameLayoutStore.MaxEntries = 2048  Saved positions of user-moved addon frames. When full, positions of further frames are not remembered and those frames return to their default place after a reload.
--   FrameLimits.FloorFramesPerAddon = 64  Frames every addon may always create, regardless of what other addons use.
--   FrameLimits.FrameReserve = 512  Part of the total frame count kept back for addons that are still below their floor.
--   FrameLimits.MaxChildrenDepth = 32  Deepest parent chain a frame may have.
--   FrameLimits.MaxEditLetters = 1024  Largest value SetMaxLetters accepts for an edit box.
--   FrameLimits.MaxEditLettersDefault = 256  Letters an edit box accepts until SetMaxLetters is called.
--   FrameLimits.MaxFontStringsPerAddon = 512  Font strings one addon may create. CreateFontString raises an error beyond it.
--   FrameLimits.MaxFramesPerAddon = 512  Frames one addon may create. CreateFrame raises an error beyond it.
--   FrameLimits.MaxFramesTotal = 1536  Frames all addons together may create. An addon above its guaranteed floor can be refused when the total is reached.
--   FrameLimits.MaxOffset = 100000  Largest anchor offset in x or y. Larger values are clamped.
--   FrameLimits.MaxRegionsTotal = 4096  Textures and font strings all addons together may create.
--   FrameLimits.MaxSize = 16384  Largest width or height a frame may be given. Larger values are clamped.
--   FrameLimits.MaxTextCharsPerAddon = 65536  Total characters of text across all font strings of one addon.
--   FrameLimits.MaxTextLength = 1024  Longest text a single font string or button label keeps. Longer text is cut.
--   FrameLimits.MaxTexturesPerAddon = 512  Textures one addon may create. CreateTexture raises an error beyond it.
--   FrameLimits.MaxTooltipLines = 24  Lines a GameTooltip shows. Further AddLine calls are ignored.
--   FrameLimits.MaxTooltipTextLength = 200  Longest text of one tooltip line. Longer text is cut.
--   FrameTree.MaxBagSlot = 399  Highest bag slot index SetItemDrag accepts for a bag drag source. A larger index makes the call return false and the drag source is not set.
--   FrameTree.MaxUnitFramesPerAddon = 16  Frames one addon may bind to a unit with SetUnitFrame. Another raises 'SetUnitFrame: at most N unit frames per addon'.
--   FrameTree.ScriptBudgetMs = 1.5  Wall-clock time per frame for running queued input scripts (OnClick, OnMouseDown, OnValueChanged, OnTextChanged, virtual list and label scripts). At least one runs each frame; the rest wait for the next frame. At most 256 input scripts wait; further ones are dropped.
--   PartyApi.Max = 4  Party members other than the player that the party data polling tracks for events. Matches the highest party unit token index.
--   QuestApi.MaxLog = 64  Quest log entries visible to C_Quest. The count is clamped to it and larger indexes return nil.
--   QuestApi.MaxObjectives = 12  Objectives per quest visible to C_Quest. The count is clamped to it and larger objective indexes return nil.
--   QuestApi.MaxTownRows = 32  Town quest rows visible to C_TownQuest. The count is clamped to it and larger indexes return nil.
--   SlashCommands.MaxAliases = 4  Aliases per slash command: the SLASH_NAME1 to SLASH_NAMEn globals read for each SlashCmdList entry. Higher numbers are ignored.
--   SlashCommands.MaxArgChars = 1024  Longest argument text passed to a slash command handler. Longer text is cut and trailing spaces are removed.
--   SlashCommands.MaxCommandsPerAddon = 16  SlashCmdList entries read per addon. Entries beyond it are ignored and one note is written to the developer log.
--   SlashCommands.MaxNameChars = 20  Longest slash command name including the leading slash. Only letters and digits are allowed after the slash. An invalid alias is ignored and noted once in the developer log.
--   SlashCommands.MaxPending = 16  Typed slash commands waiting to run across all addons. Commands typed while the queue is full are swallowed without running.
--   SvLimits.MaxDepth = 12  Nesting depth of a saved variable table. A deeper or cyclic table makes the whole addon save fail: nothing is written and an error is logged.
--   SvLimits.MaxFileBytes = 2097152  Size of the saved variables file of one addon (all its saved variables as JSON). A larger result is not written, an error is logged and the previous file stays.
--   SvLimits.MaxKeyLength = 256  Longest string table key in a saved variable. A longer key makes the whole addon save fail with an error in the log.
--   SvLimits.MaxNodes = 200000  Values plus tables in all saved variables of one addon together. Over it the whole addon save fails with an error in the log.
--   SvLimits.MaxStringLength = 65536  Longest string value in a saved variable. A longer string makes the whole addon save fail with an error in the log.
--   TocParser.MaxActions = 24  Entries in the RequestedActions toc field. Extra entries are ignored with a warning.
--   TocParser.MaxCustomFields = 32  X- custom fields in one toc file. One more makes the toc invalid and the addon is not loaded.
--   TocParser.MaxDeps = 32  Entries in the Dependencies, RequiredDeps and OptionalDeps toc lines. More make the toc invalid and the addon is not loaded.
--   TocParser.MaxFiles = 64  Lua files listed in one toc. More make the toc invalid and the addon is not loaded.
--   TocParser.MaxLineChars = 512  Longest line of a toc file. A longer line makes the toc invalid and the addon is not loaded.
--   TocParser.MaxLuaIdentifier = 64  Longest saved variable name in SavedVariables and SavedVariablesPerCharacter. The name must be a valid Lua identifier and must not be a reserved global.
--   TocParser.MaxNotesChars = 512  Longest value of the Notes and Replaces toc fields. A longer value makes the toc invalid and the addon is not loaded.
--   TocParser.MaxPathChars = 128  Longest file path listed in a toc. A longer path makes the addon fail discovery.
--   TocParser.MaxPathDepth = 4  Folder depth of a file path in a toc, counting the file name. Deeper paths make the addon fail discovery.
--   TocParser.MaxReplaces = 8  Component ids in the Replaces toc field. Extra ids are ignored with a warning.
--   TocParser.MaxSavedVariables = 16  Names in each of the SavedVariables and SavedVariablesPerCharacter toc lines. More make the toc invalid and the addon is not loaded.
--   TocParser.MaxTocChars = 16384  Size of the toc file. A larger toc makes the addon invalid and it is not loaded.
--   TocParser.MaxValueChars = 256  Longest value of a toc field other than Notes and Replaces. A longer value makes the toc invalid and the addon is not loaded.
--   UiActionGate.ConfirmSeconds = 30.0  Time the player has to confirm a protected Charter.UI action that needs confirmation. After it the request expires and nothing happens.
--   UiActionGate.GestureSeconds = 0.25  How long after a real player input (click, key) a protected action is still accepted. Calls from timers, events or coroutines are never accepted.
--   UiActionGate.GlobalPerSecond = 10  Protected Charter.UI actions one addon may run per second in total. More are refused as RATE_LIMITED.
--   UiActionGate.StrikeLimit = 20  Refused protected actions inside 60 after which the addon's protected actions are switched off for the session.
--   UiActionGate.StrikeWindow = 60.0  Window in which refused protected actions are counted against 20.
--   UiActionGate.T2PerMinute = 120  Tier 2 protected actions one addon may run per minute. More are refused as RATE_LIMITED.
--   UiActionGate.T3PerMinute = 20  Tier 3 protected actions one addon may run per minute. More are refused as RATE_LIMITED.
--   UiActionGate.VioTotalWindow = 600.0  Window in which three permission violations (an action the component may not do) revoke the addon's right to replace windows, however far apart.
--   UiActionGate.ViolationWindow = 10.0  Two permission violations inside this window revoke the addon's right to replace windows for the session.
--   UnitAnchorApi.MaxPerAddon = 32  Frames one addon may anchor to units in the world. Anchoring another new frame returns false.
--   UnitAnchorApi.MaxTotal = 64  Frames anchored to units in the world across all addons. When reached, new anchors return false.
--   WorldApi.MaxPins = 64  Map pins visible to C_Map. The count is clamped to it and larger indexes return nil.
--   WorldApi.MaxPois = 256  Map points of interest visible to C_Map. The count is clamped to it and larger indexes return nil.
--   WorldLabelPool.MaxLabels = 64  World labels one pool shows at the same time. Labels beyond it are not drawn.

-- Sandbox: budgets
--   Call budget: every callback entered from the host (event handler, OnUpdate, script handler, timer, slash command, bus message) gets 5 ms of wall-clock time.
--   Load budget: each file of an addon gets 250 ms when it is run at load, and the source must be at most 98304 chars.
--   The budgets are checked by an instruction hook every 100 VM instructions and inside long-running library calls (pattern matching, string building).
--   An abort means the running call was stopped by the host because it ran over the time budget or the per-call memory limit (67108864 bytes). It is not catchable by pcall and it is logged as an error. The addon keeps running until the abort limit is reached.
--   After 3 aborts in a session the addon is disabled.
--   Frame budget: all Lua of one rendered frame (events, OnUpdate, show and hide scripts) shares 2 ms; slash commands, timers and bus messages take at most half of it. Work that does not fit waits for the next frame (events stay queued, OnUpdate is served round robin).
--   Throttled mode: when an addon's average Lua time stays above 1.5 ms per frame for 3 seconds, its OnUpdate scripts run at most 10 times per second. It leaves throttled mode when the average falls below half of that.
--   At most 512 events are delivered per frame; the event queue drops its oldest event when full.
--   Allocation: one top-level call may allocate 67108864 bytes; an addon may allocate 67108864 bytes in any 2 second window.

-- Sandbox: disableRules
--   An addon is disabled for the rest of the session (frames removed, handlers gone, no further Lua runs, saved variables written first) when any of these happens.
--   5 errors within 10 seconds (every error and every abort counts as an error).
--   3 aborted calls in the session (time or memory budget).
--   It allocates more than 67108864 bytes inside one 2 second window (reason 'used too much memory').
--   The host runs out of memory while it runs.
--   Its average Lua time stays above 6 ms per frame for 10 seconds.
--   It makes a second forbidden protected Charter.UI action within 10 seconds (or a third within 600 seconds): it loses the right to replace windows.
--   A disabled addon is not reloaded automatically. The player sees a notice and can restart it with /reload.

-- Sandbox: errorBehaviour
--   A Lua error inside a callback ends that callback only. The error is written to the host error list (text without file paths, with a short traceback) and the addon keeps running; the next event or OnUpdate calls the addon normally.
--   An error does not stop other handlers of the same event, other frames, or other addons.
--   An error in the top-level code of a file at load makes the addon fail to load ('error loading <file>'): the remaining files are not run and the addon is torn down.
--   Errors are not shown in chat. They go to the host error list and the developer log; when an addon is disabled the player gets a notice.
--   Host functions raise ordinary Lua errors (catchable with pcall) for bad arguments or exceeded per-addon limits. Lenient data getters return nil, false or 0 instead of raising.
--   An exception inside the host while it runs a host function becomes the Lua error "host function 'Name' failed" without details.
--   A function imported with ImportAPI that fails raises "call to addon.func failed" in the caller; the failure is charged to the caller, not to the addon that exported the function.

-- Sandbox: libraries
--   Each addon runs in its own Lua state with its own globals. Addons share nothing except through SendAddonMessage and ExportAPI/ImportAPI.
--   string.format with %d raises an error for a number that has a fractional part (for example 12.5 or x * 100): use math.floor or %.0f first. Whole-valued numbers are accepted.
--   Opened standard libraries: base, string, table, math, bit32, coroutine. The utf8 library is not available.
--   Removed globals: dofile, loadfile, load, loadstring, require, package, os, io, debug, module, setfenv, getfenv, newproxy. string.dump is removed.
--   print exists but writes to the developer log, never to chat: lines are cut to 1000 chars and rate limited to 20 lines per second with a burst of 50.
--   collectgarbage only answers collectgarbage('count') with the memory in KB; every other option does nothing and returns 0.
--   getmetatable('') returns a throwaway copy, so the string metatable cannot be changed. Tables with a __metatable field return that field.
--   math.random and math.randomseed are replaced (one private random generator per addon; random(m, n) errors with 'interval is empty' when m > n).
--   rawget returns nil for a nil or NaN key; rawset errors for a nil or NaN key. select supports '#' and negative indexes.
--   string.rep, string.format and table.concat error with 'resulting string too large' above 1048576 chars.
--   string.find, string.match, string.gmatch and string.gsub use a bounded pattern matcher: patterns up to 256 chars, subjects up to 65536 chars, at most 4000000 backtracking steps (error 'pattern too complex').
--   table.sort errors above 100000 elements. table.unpack and the global unpack error at 8000 results or more.
--   pcall and xpcall are replaced. They catch Lua errors but never catch a budget abort or an out-of-memory failure: those unwind the whole call.
--   coroutine.resume and coroutine.wrap are replaced the same way (an abort passes through them). Protected Charter.UI actions are refused inside a coroutine.
--   Error messages returned by pcall and coroutine.resume have file paths and host stack frames removed.

-- Sandbox: notAvailable
--   No file or network access (io, os, package, require, loadfile, dofile removed). Persistent data goes through toc SavedVariables.
--   No dynamic code: load, loadstring and string.dump are removed. Code can only come from the files listed in the toc.
--   No debug library, no setfenv or getfenv, no os.time or os.date. Use GetTime for relative seconds and GetServerTime for the clock.
--   print is not a chat message. To put text in the player's chat box use ReportToChatBox, which works only from a player-triggered script (click, key, slash command) and at most once per second per addon.
--   There is no sleep or wait. Use C_Timer.After or C_Timer.NewTicker, or an OnUpdate script.
--   Coroutines exist but a coroutine runs inside the budget of the call that resumes it. A coroutine cannot be left to run across frames on its own.
--   Addons cannot send chat messages or any text to the server; there is no send path in the API.
--   No access to other addons' globals or frames.

-- Errors an author meets
--   Calling a capability-gated function (C_Player, C_Ability, C_Container, C_Content, C_Map, C_Quest and similar) when the addon's toc does not grant the capability => No error. The call returns nil and the host counts a denial. Check the return value.
--   Passing the wrong argument type to a function that reads strict arguments (CreateFrame type, C_Timer.After, RegisterAddonMessage, RegisterEvent and most frame methods) => Raises a catchable Lua error such as "bad argument #1 to 'After' (number expected)". Lenient getters (unit, content and container reads) instead return nil, false or 0.
--   frame:RegisterEvent with an event name the client does not know => Raises "unknown event 'NAME'". UnregisterEvent with an unknown name does nothing.
--   CreateFrame with an unsupported frame type, an invalid name (letters, digits and underscore, at most 64), or a name that is already a global => Raises an error ("unsupported frame type", "invalid frame name" or "global 'X' already exists").
--   Creating more frames than allowed (512 per addon, 1536 in total across addons; textures 512 and font strings 512 per addon, 4096 regions in total; 65536 characters of text per addon) => CreateFrame, CreateTexture, CreateFontString or SetText raises "frame limit reached" or the matching texture, font string or text limit error.
--   Anchoring a frame with more than 4 distinct anchor points, anchoring to itself, or creating an anchor cycle => SetPoint raises 'too many anchors', 'cannot anchor a frame to itself' or 'anchor would create a cycle'.
--   A callback or file runs longer than 5 ms (call) or 250 ms (load) => The call is aborted with 'script ran too long', pcall cannot stop the abort, and the abort counts toward 3. A load abort makes the addon fail to load.
--   A call allocates more than 67108864 bytes => The call is aborted with 'script used too much memory' and counts as an abort.
--   A saved variable is too big, too deep, cyclic, has a too long string or key, or contains a function => The save for the whole addon is skipped and an error "saved variable 'X' is too deep, cyclic or too large: not saved" is logged. The previous file on disk stays. Nothing is raised in the addon.
--   A toc SavedVariables name that is not a Lua identifier or is a reserved global => The toc is invalid and the addon is not discovered.
--   A unit token that is not valid or not known (not player, target, party1 to party4, raid1 to raid40 and so on) => Unit functions are lenient: they return nil (or false or 0 for counts and booleans). No error is raised.
--   More timers than 64 live at once => C_Timer.After and C_Timer.NewTicker raise 'too many timers'. A delay outside the allowed range is silently clamped, no error.
--   A slash command name that is built in or invalid => The command is not registered and one note is written to the developer log. Reserved words include /reload, /addons and all chat channel and game commands. No error is raised in the addon.
--   SendAddonMessage payload too large or too deep, rate limit hit, or queue full => Returns false plus a reason string ('payload too large or too deep', 'rate limit', 'queue full'). A nil, function or userdata payload raises an argument error.
--   ReportToChatBox called outside a player-triggered script, twice within the minimum interval, or with empty text => Returns false and does nothing. It returns true when the text was placed in the chat input box.
--   A string library call whose result or input exceeds the limits (rep, format, gsub, concat, pattern too long, subject too long, too many unpack results, sort too large) => Raises a catchable Lua error such as 'resulting string too large' or 'pattern too complex'.
--   Using print, os, io, require or load => print works but goes to the developer log. os, io, require, load, loadstring and debug are nil, so calling them raises 'attempt to call a nil value'.

-- Charter addon API: events. Every event: when it fires, its payload, throttling, order, plus the load sequence and events that do not exist.
-- Generated from the client's source for client version 0.1.12-alpha. Do not edit by hand.
-- Unofficial community-made client, not affiliated with the game's developers.
-- Read with: frames-input, units

---Every event name RegisterEvent accepts. See the per-event description for the payload.
---@alias EventName
---| "ACTIONBAR_UPDATE" # () When the game's action bar layout differs from the previous poll: a slot gained, lost or swapped its ability, or the current bar number changed. Not sent for the first state seen.
---| "ADDON_LOADED" # (addonId: string) After every file in the addon's toc ran without a load error. It is sent only to frames that belong to the addon that just loaded, never to other addons.
---| "BAG_UPDATE" # (dirtySlotCount: number) When the item, count, star, gift or crafted flag or progress of at least one bag slot differs from the previous poll, or the number of bag slots changed (a bag was equipped or removed). Not sent for the first state seen.
---| "BUILD_MODE_CHANGED" # () When build mode switches between active and inactive. Changes of the selected piece, style or tool while build mode stays active do not send it. Not sent for the first state seen.
---| "COMBAT_EVENT" # (sourceGuid: string?, targetGuid: string?, kind: "damage"|"heal"|"absorb"|"miss"|"death", amount: number, abilityId: string?, crit: boolean, flags: number, time: number) For each combat event the game reports where the source or the target is you or a member of your group (including pets). Events that involve only strangers are delivered only when the user turned on the nearby setting and the addon holds the combat.thirdparty capability.
---| "COMBAT_FIGHT_END" # (fightId: number, duration: number) After no hostile event (damage or miss in your group scope) arrived for the fight gap of 5 seconds, or immediately when the zone changes while a fight is running.
---| "COMBAT_FIGHT_START" # (fightId: number, startTime: number) On the first hostile event (damage or miss) in your group scope when no fight is running, or when the previous fight went quiet for the fight gap of 5 seconds before it.
---| "CONTAINER_UPDATE" # () When a container window opens, closes, or the name, slot count or any slot of the open container differs from the previous poll. Not sent for the first state seen.
---| "GROUP_ROSTER_UPDATE" # () When the game receives a party update from the server (members joined, left, or the roster was refreshed). Not tied to a comparison, so it can also arrive when nothing visible changed.
---| "LOCALE_CHANGED" # () When the locale code reported by the game differs from the previous poll. Not sent for the first locale seen.
---| "LOT_CHANGED" # () When the id, claimed state or width of your own lot differs from the previous poll, including gaining or losing a lot. Not sent for the first state seen.
---| "MAP_UPDATE" # () When a map pin appeared, disappeared or moved by at least a tenth of a unit, a quest target pin changed, or your own corpse marker appeared, vanished or moved to another zone. Not sent for the first state seen.
---| "MODIFIER_STATE_CHANGED" # (key: "SHIFT"|"ALT"|"CTRL", isDown: number) When the pressed state of Shift, Alt or Ctrl differs from the previous frame. One event per key that changed. The state at the first poll is only recorded, no event is sent for it.
---| "PARTY_LEADER_CHANGED" # () When the leader of your group is someone else than at the previous poll, including you becoming or ceasing to be leader. Not sent for the first state seen.
---| "PLAYER_ALIVE" # () When the dead flag of your character changes from dead to alive. Not sent for the first state seen.
---| "PLAYER_DEAD" # () When the dead flag of your character changes from alive to dead. Not sent for the first state seen.
---| "PLAYER_ENTERING_WORLD" # () On the first world snapshot after login, once all enabled addons finished loading, and again after each reload while the player is in the world. It is not sent on zone changes.
---| "PLAYER_EQUIPMENT_CHANGED" # (slotName: string) When the item worn in an equipment slot differs from the previous poll, including equipping into an empty slot and removing an item. Not sent for the first state seen.
---| "PLAYER_LEVEL_UP" # (newLevel: number) When the level of your character is higher than at the previous poll. Not sent for the first state seen, so logging in at a new level sends nothing.
---| "PLAYER_LOGIN" # () Once the game reports that the player entered the world and all enabled addons have finished loading (events wait until the last addon is loaded). Sent again after each reload while the player is in the world.
---| "PLAYER_MONEY" # () When the coin of your character differs from the previous poll. Not sent for the first state seen.
---| "PLAYER_REGEN_DISABLED" # () When the game reports your character as in combat after it was not. The state is checked about 10 times per second.
---| "PLAYER_REGEN_ENABLED" # () When the game reports your character as no longer in combat after it was. The state is checked about 10 times per second.
---| "PLAYER_STATS_UPDATE" # () When strength, spirit, dexterity, armor, crit, crit multiplier, heal crit multiplier, haste, hit, dodge, parry, block, block value or maximum stamina differs from the previous poll. Not sent for the first state seen.
---| "PLAYER_TARGET_CHANGED" # () When the id of your target differs from the last check, including losing the target. The first target state seen after login sends nothing.
---| "PLAYER_XP_UPDATE" # () When experience, experience needed for the next level, rested experience or the level differs from the previous poll. Not sent for the first state seen.
---| "QUEST_LOG_UPDATE" # () When the number of log entries changed, or an entry changed its quest, complete flag, tracked flag or objective progress since the previous poll. Not sent for the first state seen.
---| "QUEST_PROGRESS" # (questId: string) When an existing log entry keeps its quest but its complete flag, tracked flag or objective progress changed. Accepting or abandoning a quest sends only QUEST_LOG_UPDATE. Not sent for the first state seen.
---| "SPELLS_CHANGED" # () When the set or order of known abilities differs from the previous poll (an ability was learned or lost). Not sent for the first state seen.
---| "SPELL_UPDATE_COOLDOWN" # () When the cooldown start or duration of any ability, or of the global cooldown, differs from the previous poll (started, finished early or changed length). Not sent for the first state seen.
---| "TOWN_QUEST_UPDATE" # () When the town quest started or ended, or its points, completed count, your points or the done state or progress of any listed quest differs from the previous poll. Not sent for the first state seen.
---| "UNIT_AURA" # (unit: UnitToken) When the list of auras on you, your target or a party member, or the stacks, expiry time or absorb value of one of them, differs from the previous poll. Not sent for the first state seen. Only these units are watched: player, target, party1 to party4.
---| "UNIT_HEALTH" # (unit: UnitToken) When the health value of you, your target or a party member differs from the previous check. Right after the target changes, the first health value of the new target also sends it.
---| "UNIT_POWER_UPDATE" # (unit: UnitToken) When the current power, maximum power or power type of you, or the current or maximum power of a party member, differs from the previous poll. Not sent for the first state seen. Not sent for the target.
---| "UNIT_SPELLCAST_START" # (unit: UnitToken) When a cast begins on you, your target or a party member, or when a different cast replaces the previous one. Not sent for the first state seen. Only these units are watched: player, target, party1 to party4.
---| "UNIT_SPELLCAST_STOP" # (unit: UnitToken) When the cast on you, your target or a party member ends for any reason (finished, interrupted or cancelled), or is replaced by another cast. The event does not tell which. Not sent for the first state seen.
---| "ZONE_CHANGED" # (zone: string) When the game receives a zone change message from the server. The addons' saved variables are written at the same time (at most once every 30 seconds), and a running combat fight is ended right after.

-- ACTIONBAR_UPDATE: When the game's action bar layout differs from the previous poll: a slot gained, lost or swapped its ability, or the current bar number changed. Not sent for the first state seen.
--   Frequency: on change; polled up to 10 times per second
--   Availability: all addons
--   Order: After SPELL_UPDATE_COOLDOWN and before SPELLS_CHANGED when several change in the same poll.
--   Read the new state with: C_ActionBar.GetNumBars, C_ActionBar.GetCurrentBar, C_ActionBar.GetBar, C_ActionBar.GetSlot
-- ADDON_LOADED: After every file in the addon's toc ran without a load error. It is sent only to frames that belong to the addon that just loaded, never to other addons.
--   Frequency: once per addon load (again after each reload)
--   Availability: all addons
--   Order: After the addon's saved variables are set as globals and all its files ran; before PLAYER_LOGIN. At most one addon is loaded per rendered frame, in dependency order.
--   arg addonId: string Id (folder name) of the addon that finished loading; equal to the id of the receiving addon.
--   Read the new state with: IsAddonLoaded
-- BAG_UPDATE: When the item, count, star, gift or crafted flag or progress of at least one bag slot differs from the previous poll, or the number of bag slots changed (a bag was equipped or removed). Not sent for the first state seen.
--   Frequency: on change; polled up to 10 times per second; at most one event per poll
--   Availability: all addons
--   Order: Before PLAYER_EQUIPMENT_CHANGED and CONTAINER_UPDATE when several change in the same poll.
--   arg dirtySlotCount: number How many slots changed in that poll. When several BAG_UPDATE events wait in the queue next to each other they merge and the newest count is delivered.
--   Read the new state with: C_Container.GetDirtySlots, C_Container.GetSlotInfo, C_Container.GetNumSlots
-- BUILD_MODE_CHANGED: When build mode switches between active and inactive. Changes of the selected piece, style or tool while build mode stays active do not send it. Not sent for the first state seen.
--   Frequency: on change; polled up to 4 times per second
--   Availability: all addons
--   Order: After MAP_UPDATE and before LOT_CHANGED when several change in the same poll.
--   Read the new state with: C_Build.GetState
-- COMBAT_EVENT: For each combat event the game reports where the source or the target is you or a member of your group (including pets). Events that involve only strangers are delivered only when the user turned on the nearby setting and the addon holds the combat.thirdparty capability.
--   Frequency: per combat event; at most 256 deliveries per rendered frame, the rest are dropped and counted (see CombatDroppedCount)
--   Availability: all addons
--   Order: For the hit that starts a fight, COMBAT_FIGHT_START is queued before the COMBAT_EVENT of that hit. Events keep the order the game reported them in.
--   Capability: combat.thirdparty
--   arg sourceGuid: string? GUID of the unit that caused the event; nil when the game named nobody. Pass it to CombatGetUnitInfo for name and class.
--   arg targetGuid: string? GUID of the unit that received the event; nil when the game named nobody.
--   arg kind: "damage"|"heal"|"absorb"|"miss"|"death" What happened. Other kinds are not delivered. The game server sends only damage, heal, absorb and miss combat events and no death event, so "death" is never delivered (a limitation of the game data, not a bug in the addon host): derive deaths from UnitIsDead or the PLAYER_DEAD and UNIT_HEALTH events. A miss has amount 0 and the avoidance reason in flags.
--   arg amount: number Points of damage, healing or absorb as sent by the game.
--   arg abilityId: string? Game id of the ability (an id, not a display name), for example "fireball"; nil for a plain attack, environment damage or an id longer than 64 characters. Get the display name with GetAbilityInfo(abilityId); cache the result.
--   arg crit: boolean True when the event was a critical hit or critical heal.
--   arg flags: number Bit mask: 1 source is you, 2 source is in your group, 4 source is a pet, 8 target is you, 16 target is in your group, 32 target is a pet, 64 neither side is you or your pet, 128 neither side is in your group (nearby setting), 256 dodge, 512 parry, 1024 resist, 2048 other avoid, 4096 interrupted (a cast was interrupted). Bit 1 and bit 2 are exclusive (you set bit 1 only); bit 4 is set for your own pet and for pets of group members, so to count only your own pet read CombatGetUnitInfo(sourceGuid) and compare ownerGuid with UnitGUID("player"). Damage you dealt, pets included: kind == "damage" and flags has bit 1 or bit 4 (test with bit32.band). Damage you take has bit 8. An event whose source and target are both you (flags 1 and 8) is delivered like any other, so compare the two guids to leave self damage out. Environment damage has a nil sourceGuid.
--   arg time: number Time of the event in seconds on the same clock as GetTime().
--   Read the new state with: CombatGetUnitInfo, CombatGetState, CombatGetScope, CombatDroppedCount
-- COMBAT_FIGHT_END: After no hostile event (damage or miss in your group scope) arrived for the fight gap of 5 seconds, or immediately when the zone changes while a fight is running.
--   Frequency: once per fight
--   Availability: all addons
--   Order: Delivered in queue order with COMBAT_EVENT; the last COMBAT_EVENT of the fight is delivered before it.
--   arg fightId: number Id of the fight that ended; ids count up from 1 for each fight in the session.
--   arg duration: number Length of the fight in seconds, from its first hostile event to its last event of any kind (damage, miss, heal or absorb). The quiet gap of 5 seconds that ended the fight is not included, so damage divided by this duration is the fight's DPS. While a fight is still running, CombatGetState returns the elapsed time so far in its fourth value.
--   Read the new state with: CombatGetState, CombatGetFightId
-- COMBAT_FIGHT_START: On the first hostile event (damage or miss) in your group scope when no fight is running, or when the previous fight went quiet for the fight gap of 5 seconds before it.
--   Frequency: once per fight
--   Availability: all addons
--   Order: Before the COMBAT_EVENT of the hit that started the fight.
--   arg fightId: number Id of the new fight; ids count up from 1 for each fight in the session.
--   arg startTime: number Start of the fight in seconds on the same clock as GetTime().
--   Read the new state with: CombatGetState, CombatGetFightId
-- CONTAINER_UPDATE: When a container window opens, closes, or the name, slot count or any slot of the open container differs from the previous poll. Not sent for the first state seen.
--   Frequency: on change; polled up to 10 times per second
--   Availability: all addons
--   Order: After BAG_UPDATE and PLAYER_EQUIPMENT_CHANGED when several change in the same poll.
--   Read the new state with: C_Container.GetOpenContainer, C_Container.GetOpenContainerSlot
-- GROUP_ROSTER_UPDATE: When the game receives a party update from the server (members joined, left, or the roster was refreshed). Not tied to a comparison, so it can also arrive when nothing visible changed.
--   Frequency: per party update message; identical neighbouring events in the queue merge into one
--   Availability: all addons
--   Order: Independent of PARTY_LEADER_CHANGED, which is detected separately.
--   Read the new state with: IsInGroup, GetNumGroupMembers, C_Party.GetNumMembers, C_Party.GetMemberInfo
-- LOCALE_CHANGED: When the locale code reported by the game differs from the previous poll. Not sent for the first locale seen.
--   Frequency: on change; polled up to 2 times per second
--   Availability: all addons
--   Order: No ordering with other events.
--   Read the new state with: GetLocale, C_Locale.GetLocale, C_Locale.GetString
-- LOT_CHANGED: When the id, claimed state or width of your own lot differs from the previous poll, including gaining or losing a lot. Not sent for the first state seen.
--   Frequency: on change; polled up to 4 times per second
--   Availability: all addons
--   Order: After MAP_UPDATE and BUILD_MODE_CHANGED when several change in the same poll.
--   Read the new state with: C_Housing.GetOwnLot
-- MAP_UPDATE: When a map pin appeared, disappeared or moved by at least a tenth of a unit, a quest target pin changed, or your own corpse marker appeared, vanished or moved to another zone. Not sent for the first state seen.
--   Frequency: on change; polled up to 4 times per second
--   Availability: all addons
--   Order: Before BUILD_MODE_CHANGED and LOT_CHANGED when several change in the same poll.
--   Read the new state with: C_Map.GetNumPins, C_Map.GetPin, C_Map.GetCorpse, C_Map.GetNumPOIs, C_Map.GetPOI
-- MODIFIER_STATE_CHANGED: When the pressed state of Shift, Alt or Ctrl differs from the previous frame. One event per key that changed. The state at the first poll is only recorded, no event is sent for it.
--   Frequency: on change; checked every rendered frame
--   Availability: all addons
--   Order: When several modifiers change in the same frame: SHIFT, then ALT, then CTRL. Neighbouring events for the same key in the queue merge and the newest state wins.
--   arg key: "SHIFT"|"ALT"|"CTRL" Which modifier changed.
--   arg isDown: number 1 when the key is now down, 0 when it was released. A number, not a boolean.
--   Read the new state with: C_Input.IsShiftKeyDown, C_Input.IsAltKeyDown, C_Input.IsControlKeyDown
-- PARTY_LEADER_CHANGED: When the leader of your group is someone else than at the previous poll, including you becoming or ceasing to be leader. Not sent for the first state seen.
--   Frequency: on change; polled up to 10 times per second
--   Availability: all addons
--   Order: After the UNIT_HEALTH and UNIT_POWER_UPDATE events of party members from the same poll.
--   Read the new state with: C_Party.GetLeader, C_Party.IsLeader
-- PLAYER_ALIVE: When the dead flag of your character changes from dead to alive. Not sent for the first state seen.
--   Frequency: on change; polled up to 10 times per second
--   Availability: all addons
--   Order: After PLAYER_MONEY and PLAYER_STATS_UPDATE, before UNIT_POWER_UPDATE when several change in the same poll.
--   Read the new state with: C_Player.IsDead, UnitIsDead
-- PLAYER_DEAD: When the dead flag of your character changes from alive to dead. Not sent for the first state seen.
--   Frequency: on change; polled up to 10 times per second
--   Availability: all addons
--   Order: After PLAYER_MONEY and PLAYER_STATS_UPDATE, before UNIT_POWER_UPDATE when several change in the same poll.
--   Read the new state with: C_Player.IsDead, UnitIsDead
-- PLAYER_ENTERING_WORLD: On the first world snapshot after login, once all enabled addons finished loading, and again after each reload while the player is in the world. It is not sent on zone changes.
--   Frequency: once per login or reload
--   Availability: all addons
--   Order: Directly after PLAYER_LOGIN.
--   Read the new state with: GetZoneText, UnitName, C_Player.GetLevel
-- PLAYER_EQUIPMENT_CHANGED: When the item worn in an equipment slot differs from the previous poll, including equipping into an empty slot and removing an item. Not sent for the first state seen.
--   Frequency: on change; polled up to 10 times per second; one event per changed slot
--   Availability: all addons
--   Order: After BAG_UPDATE and before CONTAINER_UPDATE when several change in the same poll. Neighbouring events for the same slot merge.
--   arg slotName: string Name of the equipment slot that changed, for example "head", "weapon" or "ring1".
--   Read the new state with: C_Container.GetEquippedItem, C_Container.GetEquipment
-- PLAYER_LEVEL_UP: When the level of your character is higher than at the previous poll. Not sent for the first state seen, so logging in at a new level sends nothing.
--   Frequency: on change; polled up to 10 times per second
--   Availability: all addons
--   Order: Before PLAYER_XP_UPDATE of the same poll.
--   arg newLevel: number The level the character has now.
--   Read the new state with: C_Player.GetLevel, C_Player.GetXP, C_Player.GetStats
-- PLAYER_LOGIN: Once the game reports that the player entered the world and all enabled addons have finished loading (events wait until the last addon is loaded). Sent again after each reload while the player is in the world.
--   Frequency: once per login or reload
--   Availability: all addons
--   Order: After ADDON_LOADED of every addon; directly before PLAYER_ENTERING_WORLD.
--   Read the new state with: UnitName, C_Player.GetLevel, GetZoneText
-- PLAYER_MONEY: When the coin of your character differs from the previous poll. Not sent for the first state seen.
--   Frequency: on change; polled up to 10 times per second
--   Availability: all addons
--   Order: After PLAYER_XP_UPDATE and before PLAYER_STATS_UPDATE when several change in the same poll.
--   Read the new state with: C_Player.GetMoney, C_Locale.GetCoinText
-- PLAYER_REGEN_DISABLED: When the game reports your character as in combat after it was not. The state is checked about 10 times per second.
--   Frequency: on change; at most about 10 per second
--   Availability: all addons
--   Order: Independent of COMBAT_FIGHT_START, which is based on combat events in your group.
--   Read the new state with: InCombat, UnitAffectingCombat
-- PLAYER_REGEN_ENABLED: When the game reports your character as no longer in combat after it was. The state is checked about 10 times per second.
--   Frequency: on change; at most about 10 per second
--   Availability: all addons
--   Order: Independent of COMBAT_FIGHT_END, which is based on combat events in your group.
--   Read the new state with: InCombat, UnitAffectingCombat
-- PLAYER_STATS_UPDATE: When strength, spirit, dexterity, armor, crit, crit multiplier, heal crit multiplier, haste, hit, dodge, parry, block, block value or maximum stamina differs from the previous poll. Not sent for the first state seen.
--   Frequency: on change; polled up to 10 times per second
--   Availability: all addons
--   Order: After PLAYER_MONEY and before PLAYER_DEAD / PLAYER_ALIVE when several change in the same poll.
--   Read the new state with: C_Player.GetStats, C_Player.GetStat
-- PLAYER_TARGET_CHANGED: When the id of your target differs from the last check, including losing the target. The first target state seen after login sends nothing.
--   Frequency: on change; checked about 10 times per second; identical neighbouring events in the queue merge into one
--   Availability: all addons
--   Order: A UNIT_HEALTH event for "target" follows when the new target has a health value.
--   Read the new state with: UnitExists, UnitName, UnitHealth, UnitHealthMax
-- PLAYER_XP_UPDATE: When experience, experience needed for the next level, rested experience or the level differs from the previous poll. Not sent for the first state seen.
--   Frequency: on change; polled up to 10 times per second
--   Availability: all addons
--   Order: After PLAYER_LEVEL_UP and before PLAYER_MONEY when several change in the same poll.
--   Read the new state with: C_Player.GetXP, C_Player.GetLevel
-- QUEST_LOG_UPDATE: When the number of log entries changed, or an entry changed its quest, complete flag, tracked flag or objective progress since the previous poll. Not sent for the first state seen.
--   Frequency: on change; polled up to 10 times per second; at most one event per poll
--   Availability: all addons
--   Order: After the QUEST_PROGRESS events of the same poll and before TOWN_QUEST_UPDATE.
--   Read the new state with: C_Quest.GetNumLogEntries, C_Quest.GetEntryInfo, C_Quest.GetObjective
-- QUEST_PROGRESS: When an existing log entry keeps its quest but its complete flag, tracked flag or objective progress changed. Accepting or abandoning a quest sends only QUEST_LOG_UPDATE. Not sent for the first state seen.
--   Frequency: on change; polled up to 10 times per second; one event per changed entry
--   Availability: all addons
--   Order: Before QUEST_LOG_UPDATE of the same poll.
--   arg questId: string Id of the quest that changed.
--   Read the new state with: C_Quest.GetEntryInfo, C_Quest.GetObjective, C_Quest.IsCompleted
-- SPELLS_CHANGED: When the set or order of known abilities differs from the previous poll (an ability was learned or lost). Not sent for the first state seen.
--   Frequency: on change; polled up to 10 times per second
--   Availability: all addons
--   Order: After ACTIONBAR_UPDATE and before UNIT_AURA when several change in the same poll.
--   Read the new state with: C_Ability.GetKnownCount, C_Ability.GetKnownAt, C_Ability.IsKnown
-- SPELL_UPDATE_COOLDOWN: When the cooldown start or duration of any ability, or of the global cooldown, differs from the previous poll (started, finished early or changed length). Not sent for the first state seen.
--   Frequency: on change; polled up to 10 times per second; at most one event per poll
--   Availability: all addons
--   Order: First of the ability events when several change in the same poll.
--   Read the new state with: C_Ability.GetCooldown, C_Ability.GetGlobalCooldown
-- TOWN_QUEST_UPDATE: When the town quest started or ended, or its points, completed count, your points or the done state or progress of any listed quest differs from the previous poll. Not sent for the first state seen.
--   Frequency: on change; polled up to 10 times per second
--   Availability: all addons
--   Order: After QUEST_LOG_UPDATE of the same poll.
--   Read the new state with: C_TownQuest.GetState, C_TownQuest.GetNumQuests, C_TownQuest.GetQuest
-- UNIT_AURA: When the list of auras on you, your target or a party member, or the stacks, expiry time or absorb value of one of them, differs from the previous poll. Not sent for the first state seen. Only these units are watched: player, target, party1 to party4.
--   Frequency: on change; polled up to 10 times per second; one event per changed unit
--   Availability: all addons
--   Order: After SPELLS_CHANGED. Units are processed in the order player, target, party1 to party4; for each unit UNIT_AURA comes before its cast events.
--   arg unit: UnitToken The unit whose auras changed: "player", "target" or "party1" to "party4". Neighbouring events for the same unit merge.
--   Read the new state with: C_Aura.GetCount, C_Aura.Get, C_Aura.GetInfo
-- UNIT_HEALTH: When the health value of you, your target or a party member differs from the previous check. Right after the target changes, the first health value of the new target also sends it.
--   Frequency: throttled to 1 per unit per 0.1 seconds; changes inside the interval are held and delivered once when the interval ends, so the last change is never lost; checked about 10 times per second
--   Availability: all addons
--   Order: No fixed order against UNIT_POWER_UPDATE. After PLAYER_TARGET_CHANGED when the target changed.
--   arg unit: UnitToken "player", "target" or "party1" to "party4". Neighbouring events for the same unit merge.
--   Read the new state with: UnitHealth, UnitHealthMax, UnitIsDead
-- UNIT_POWER_UPDATE: When the current power, maximum power or power type of you, or the current or maximum power of a party member, differs from the previous poll. Not sent for the first state seen. Not sent for the target.
--   Frequency: on change; polled up to 10 times per second; one event per changed unit
--   Availability: all addons
--   Order: After PLAYER_DEAD / PLAYER_ALIVE for yourself. Party members come from a separate poll.
--   arg unit: UnitToken "player" or "party1" to "party4". Neighbouring events for the same unit merge.
--   Read the new state with: UnitPower, UnitPowerMax, C_Player.GetPowerType
-- UNIT_SPELLCAST_START: When a cast begins on you, your target or a party member, or when a different cast replaces the previous one. Not sent for the first state seen. Only these units are watched: player, target, party1 to party4.
--   Frequency: on change; polled up to 10 times per second
--   Availability: all addons
--   Order: A cast that replaces another sends UNIT_SPELLCAST_STOP first, then UNIT_SPELLCAST_START, for the same unit.
--   arg unit: UnitToken "player", "target" or "party1" to "party4".
--   Read the new state with: C_Cast.GetInfo
-- UNIT_SPELLCAST_STOP: When the cast on you, your target or a party member ends for any reason (finished, interrupted or cancelled), or is replaced by another cast. The event does not tell which. Not sent for the first state seen.
--   Frequency: on change; polled up to 10 times per second
--   Availability: all addons
--   Order: Before UNIT_SPELLCAST_START when one cast replaces another.
--   arg unit: UnitToken "player", "target" or "party1" to "party4".
--   Read the new state with: C_Cast.GetInfo
-- ZONE_CHANGED: When the game receives a zone change message from the server. The addons' saved variables are written at the same time (at most once every 30 seconds), and a running combat fight is ended right after.
--   Frequency: per zone change; queued events merge and the newest zone name wins
--   Availability: all addons
--   Order: COMBAT_FIGHT_END of a running fight is queued right after the zone message is handled.
--   arg zone: string Name of the new zone; an empty string when the game has no name for it.
--   Read the new state with: GetZoneText, GetSubZoneText

-- Load sequence
--   1. Discovery: the host scans the folder of addons shipped with the client first, then the user addons folder. Each subfolder with a toc file is one addon; folders are processed in alphabetical order, ignoring case. Nothing of an addon runs yet.
--   2. Toc parse: each toc is parsed and checked (required Interface line, file list, dependencies, saved variable names, size limits). A toc or file that breaks a rule is reported as a problem and the addon is not loaded.
--   3. Enable check: addons shipped with the client follow the DefaultState line of their toc. Addons installed by the user are off until the user enables them in the Addons window. A global switch turns every addon off. Enable changes apply at the next reload.
--   4. Load order: the host orders the enabled addons so that required dependencies load first; optional dependencies only order addons when present; ties are broken by addon id. An addon whose required dependency is missing, disabled or failed is not loaded and gets a reason in the Addons list.
--   5. Loading is spread over frames: at most one addon is loaded per rendered frame, in load order. Events cannot be delivered to an addon before its own load finished.
--   6. For the addon being loaded: a fresh sandboxed Lua state is created, the API (frames, C_ namespaces, Unit functions, timers, messaging, Charter.UI) is installed, then the saved variables declared in the toc are read from disk and set as globals. A variable with no saved value stays nil. Only the SavedVariables list is loaded.
--   7. The files listed in the toc run in toc order, each as a separate chunk in the same Lua state, so globals and the shared addon table carry over from file to file. A load error in any file stops the addon (it is marked load failed) and later files do not run.
--   8. ADDON_LOADED(addonId) is queued after the last file ran and delivered to frames of that addon only. It is optional: saved variables already exist as globals while your files run, so you can create defaults at file level (MyDB = MyDB or {}). Use ADDON_LOADED only when you want code to run after all your files have loaded. Register for it with a frame in your first file.
--   9. When the game reports that the player is in the world (the player's own data has arrived) and every enabled addon has loaded, PLAYER_LOGIN is queued, then PLAYER_ENTERING_WORLD. Player data (UnitName, UnitHealth, C_Ability.GetKnownAt and the other own-character reads) is already readable in PLAYER_LOGIN. If the world is entered while addons are still loading, both wait until the last addon has loaded. Both are sent once per login.
--   10. Events and OnUpdate then run from the host tick under a shared per frame time budget. Game state events (PLAYER_XP_UPDATE, BAG_UPDATE and the like) are sent only for changes after the first state was seen, so read the current state yourself in PLAYER_ENTERING_WORLD.
--   11. ZONE_CHANGED(zone) is sent each time the game reports a zone change. PLAYER_ENTERING_WORLD is not sent again. Saved variables are written to disk on a zone change at most once every 30 seconds.
--   12. Combat, target and health events follow while playing. A COMBAT_FIGHT_END is sent when a fight times out or the zone changes.
--   13. An addon that errors five times within ten seconds, runs over its time budget too often, or uses too much CPU for too long is disabled for the session: its frames are removed, its event registrations are dropped, no more of its Lua runs, and its saved variables are written once.
--   14. Reload (/reload or the reload button): at the start of the next host tick all saved variables are written, every addon is torn down (frames destroyed, events and timers removed, Lua state discarded), then discovery and loading start again from step 1. After the reload PLAYER_LOGIN and PLAYER_ENTERING_WORLD are sent again once everything has loaded.
--   15. Quit: when the client closes, all saved variables are written to disk and every addon is torn down. There is no event for this and no Lua runs at that point; keep your saved variable tables up to date as you go.
--   16. Saved variables are written as a whole, with the values the globals hold at that moment, at exactly these times: reload, zone change (rate limited), quit, and when an addon is disabled by errors. Nothing else triggers a write, and a crash or a killed process loses whatever changed since the last write. A table that is too deep, cyclic or too large is not saved and an error is logged.

-- Events other games have that this client does not have
--   BAG_UPDATE_COOLDOWN: SPELL_UPDATE_COOLDOWN covers abilities. There is no separate item cooldown event.
--   CHAT_MSG_SAY: None. Addons cannot read chat messages. Use SendAddonMessage and RegisterAddonMessage to talk between addons.
--   COMBAT_LOG_EVENT_UNFILTERED: COMBAT_EVENT, together with COMBAT_FIGHT_START and COMBAT_FIGHT_END. It has a different, flatter argument list and covers your group by default.
--   GROUP_JOINED: GROUP_ROSTER_UPDATE covers joining, leaving and roster changes.
--   NAME_PLATE_UNIT_ADDED: None as an event. World labels (frame:EnableWorldLabels) with the OnLabelBind, OnLabelUpdate and OnLabelUnbind scripts serve the same purpose.
--   PLAYER_FLAGS_CHANGED: None. Poll C_Player.GetFlags (for example from a timer) when you need the flags.
--   PLAYER_FOCUS_CHANGED: None. There is no focus target in this client.
--   PLAYER_LOGOUT: None. No Lua runs at logout or quit; saved variables are written automatically, so keep them current while playing.
--   PLAYER_REGEN: None under that name. Use PLAYER_REGEN_DISABLED (entered combat) and PLAYER_REGEN_ENABLED (left combat).
--   UNIT_AURA_ADDED: None. UNIT_AURA(unit) is the only aura event and carries no change details; read C_Aura.GetCount and C_Aura.Get after it.
--   UNIT_DISPLAYPOWER: None. UNIT_POWER_UPDATE is also sent when your power type changes; read C_Player.GetPowerType.
--   UNIT_LEVEL: PLAYER_LEVEL_UP for your own level; there is no event for other units.
--   UNIT_MAXHEALTH: None. UNIT_HEALTH is sent for health changes; read UnitHealthMax in the handler.
--   UNIT_POWER_FREQUENT: UNIT_POWER_UPDATE. It is sent for you and party members only and is checked about 10 times per second.
--   UNIT_SPELLCAST_INTERRUPTED: None. A COMBAT_EVENT of kind "miss" with the interrupted flag marks an interrupted cast; UNIT_SPELLCAST_STOP also fires.
--   UNIT_SPELLCAST_SUCCEEDED: None. UNIT_SPELLCAST_STOP is sent when any cast ends, without telling whether it succeeded. Combat events with the ability id show what landed.
--   UPDATE_MOUSEOVER_UNIT: None. Use the OnEnter and OnLeave scripts of your own frames.
--   VARIABLES_LOADED: None. Saved variables are already set as globals when your first file runs; use ADDON_LOADED to initialise defaults.
--   ZONE_CHANGED_NEW_AREA: ZONE_CHANGED. There is only one zone event and no sub zone events; read GetSubZoneText yourself.

---@class Frame
local Frame = {}

---Stops this frame from receiving any event.
function Frame:UnregisterAllEvents() end

---Stops this frame from receiving an event.
---An unknown or unregistered event name does nothing. Raises an error when the argument is not a string.
---@param event EventName Event name.
function Frame:UnregisterEvent(event) end

-- Charter addon API: constants. Valid values: anchor points, strata, layers, fonts, class colours and other fixed lists.
-- Generated from the client's source for client version 0.1.12-alpha. Do not edit by hand.
-- Unofficial community-made client, not affiliated with the game's developers.
-- Read with: frames-core, frames-drawing

---Value type of RAID_CLASS_COLORS.
---@class ClassColor
---@field r number Red, 0 to 1.
---@field g number Green, 0 to 1.
---@field b number Blue, 0 to 1.
---@field colorStr string Hex colour "ffRRGGBB" in lower case, alpha first.

-- actionEquipTargets: Valid values of the "to" argument of the protected action equip.set: the slot a bag item is worn in. Matching is case-sensitive. The item must fit the slot (a ring fits ring1 or ring2, a weapon fits offhand only when dual wielding is allowed).
--   weapon, offhand, head, chest, hands, legs, feet, neck, back, ring1, ring2
-- actionTargetUnits: Valid values of the "unit" argument of the protected action target.set: your pet or a party member. Matching is case-sensitive.
--   pet, party1, party2, party3, party4
-- actionUnequipSlots: Valid values of the "slot" argument of the protected action equip.unequip: the slot to take off. Matching is case-sensitive. tool is the held tool.
--   weapon, offhand, head, chest, hands, legs, feet, neck, back, ring1, ring2, tool
-- anchorPoints: The nine anchor point names accepted by SetPoint (both the point on the frame and the point on the relative frame). Matching is case-insensitive, so "center" works, but upper case is the convention. An unknown name raises an error.
--   TOPLEFT, TOP, TOPRIGHT, LEFT, CENTER, RIGHT, BOTTOMLEFT, BOTTOM, BOTTOMRIGHT
-- contentKinds: Definition kinds of C_Content. Functions that take a kind accept item, ability, effect (alias aura) and quest, case-insensitive; the "contentKind" field of returned definition tables is one of these lower case names ("kind" is the same unless the definition has its own kind, such as a tool kind). The first entry (empty string) means no kind and is not accepted.
--   , item, ability, effect, quest
-- doResults: Reason strings returned as the second value of Charter.UI.Do when it returns false. Only the first twelve (OK to FAILED) are ever returned to Lua; the last three (DECLINED, EXPIRED, ESCALATED) appear only in the game's own audit log. Strings are upper case.
--   OK, NO_GESTURE, NOT_PERMITTED, RATE_LIMITED, INVALID_ARG, NEEDS_CONFIRM, UNKNOWN_ACTION, REVOKED, SUSPENDED, NOT_ACTIVE, BUSY, FAILED, DECLINED, EXPIRED, ESCALATED
-- drawLayers: Draw layers of textures and font strings inside one frame (CreateTexture, CreateFontString, SetDrawLayer), from lowest to highest. Matching is case-insensitive. A font string with no layer argument uses ARTWORK.
--   BACKGROUND, BORDER, ARTWORK, OVERLAY, HIGHLIGHT
-- equipSlots: Equipment slot names used by item slot frames (SetItemDrag("equip", name)) and delivered as the second argument of OnReceiveDrag and OnItemDropWorld when an equipped item was dragged. Matching is case-sensitive and lower case. tool is the held tool slot.
--   weapon, offhand, head, chest, hands, legs, feet, neck, back, ring1, ring2, tool
-- fontRoles: Font role names of the game's own font set. A role is a name, never a file path. Used by FontString:SetFont(role, size), FontString:SetFontRole(role, size), EditBox:SetFont(role, size) and returned by C_Locale.GetFontRoles. Matching is case-insensitive; an unknown role raises an error in SetFontRole and EditBox:SetFont. The font template names for CreateFontString(name, layer, template) are separate and are exactly: GameFontNormal, GameFontHighlight, GameFontNormalSmall, GameFontHighlightSmall, GameFontNormalLarge, GameFontHighlightLarge, GameFontDisable, GameFontDisableSmall (case-sensitive; an unknown template name is ignored and the font string keeps its default look). Normal templates are gold text, Highlight white, Disable grey; Small is size 11, the default size 14, Large size 18.
--   body, bodyMedium, bodyBold, extrabold, italic, display, displayBold, title
-- frameStrata: Frame strata for SetFrameStrata, from lowest to highest draw order. Matching is case-insensitive. An unknown name raises an error.
--   BACKGROUND, LOW, MEDIUM, HIGH, DIALOG, FULLSCREEN, FULLSCREEN_DIALOG, TOOLTIP
-- frameTypes: The frame types CreateFrame accepts as its first argument. Matching is case-sensitive; any other string raises an error.
--   Frame, Button, CheckButton, StatusBar, ScrollFrame, EditBox, Slider, GameTooltip
-- iconNames: Built-in pixel icons for buttons. Pass the name with the prefix "icon:" to SetSkin, for example frame:SetSkin("icon:report"). Matching is case-sensitive and lower case. The icons are small fixed glyphs tinted by the frame's backdrop colour.
--   report, config, file, reset, left, right, down, up, close, lock, graph, plus, minus, skull, pie, eraser, unlock, grip
-- mouseButtons: Mouse button names passed to OnClick, OnMouseDown, OnMouseUp and OnDragStart handlers, and accepted by RegisterForClicks and RegisterForDrag. The first entry (empty string) is not a real button and is never delivered. Matching of names you pass in is case-insensitive; names the host passes to your handlers are exactly LeftButton, RightButton and MiddleButton.
--   , LeftButton, RightButton, MiddleButton
-- partyTokens: The party member unit tokens (party1 to party4) as used by Unit functions, C_Party, C_Aura and events. party1 is the first other member of your group; you are always "player". Matching is case-sensitive and lower case.
--   party1, party2, party3, party4
-- scriptTypes: Script (handler) names for SetScript, GetScript and HookScript. Matching is case-sensitive (OnClick, not onclick). Which frame types raise which script is documented with each script in the events and frame files.
--   OnClick, OnMouseDown, OnMouseUp, OnEnter, OnLeave, OnDragStart, OnDragStop, OnValueChanged, OnTextChanged, OnEnterPressed, OnEscapePressed, OnMouseWheel, OnSizeChanged, OnSliceEnter, OnSliceLeave, OnReceiveDrag, OnItemDropWorld, OnVirtualRow, OnLabelBind, OnLabelUpdate, OnLabelUnbind
-- skinGradients: Extra box art names that SetSkin accepts (the hide window art). Matching is case-sensitive. Frame:SetGradientSkin(top, bottom, edge, radius) is the way to make a rounded gradient box from your own colours; these names are fixed art.
--   hideFrame, hidePage, hideFade, hideNeedle
-- skinIds: Names of the game's own box art for Frame:SetSkin(name). Besides these names, SetSkin also accepts "round:N" (a white box with rounded corners of radius N, N a whole number from 1 to the radius cap) and the icon names with the "icon:" prefix. Matching is case-sensitive. SetSkin() with no argument or nil removes the skin; an unknown name raises an error. The backdrop colour tints the skin.
--   wood, parch, white, disc, ring, diamond, diamondFill, arrow
-- slashReservedWords: Slash words an addon can never register (chat channels, social commands, movement and the game's own commands, plus /reload and /addons which the host handles itself). Compared lower case, so /Say is reserved too. Assigning one of these as SLASH_NAMEn does nothing and logs a message once. A word must be a slash followed by letters and digits only.
--   /reload, /reloadui, /addons, /addon, /rl, /safeui, /s, /say, /y, /yell, /sh, /shout, /z, /zone, /w, /world, /p, /party, /pt, /t, /town, /g, /guild, /gu, /o, /officer, /r, /reply, /whisper, /tell, /msg, /pm, /dm, /mp, /e, /em, /emote, /me, /c, /ch, /chan, /channel, /chat, /join, /leave, /raid, /ra, /rw, /bg, /i, /instance, /trade, /lfg, /general, /local, /global, /gc, /pc, /color, /colour, /1, /2, /3, /4, /5, /6, /7, /8, /9, /invite, /inv, /accept, /decline, /kick, /uninvite, /lead, /leader, /promote, /demote, /ginvite, /gkick, /gquit, /gpromote, /gdemote, /gleader, /gdisband, /gmotd, /ignore, /unignore, /block, /unblock, /friend, /friends, /addfriend, /removefriend, /mute, /unmute, /ban, /unban, /report, /gm, /ticket, /helpme, /mail, /send, /follow, /unfollow, /duel, /yield, /inspect, /played, /who, /whois, /summary, /withdraw, /deposit, /bank, /buy, /sell, /give, /gift, /heel, /dismiss, /stay, /petattack, /petfollow, /petstay, /stuck, /unstuck, /afk, /dnd, /away, /busy, /sit, /stand, /sleep, /dance, /camp, /quit, /exit, /logout, /logoff, /roll, /random, /rand, /dice, /target, /assist, /focus, /cast, /use, /equip, /attack, /stopattack, /run, /walk, /mount, /dismount, /loot, /release, /resurrect, /help, /h, /commands, /command, /cmd, /console, /dev, /admin, /server, /time, /date, /ping, /fps, /version, /settings, /options, /macro, /script, /run, /dump, /wave, /bow, /cheer, /laugh, /cry, /point, /salute, /sing, /clap, /hello, /bye, /thanks, /yes, /no
-- tooltipAnchors: Anchor names for GameTooltip:SetOwner(owner, anchor): the tooltip is placed relative to the owner frame (or at the cursor for ANCHOR_CURSOR). Matching is case-insensitive. With no anchor argument ANCHOR_RIGHT is used. ANCHOR_NONE leaves the tooltip where it is; an unknown name falls back to the first entry.
--   ANCHOR_NONE, ANCHOR_RIGHT, ANCHOR_LEFT, ANCHOR_TOP, ANCHOR_BOTTOM, ANCHOR_CURSOR, ANCHOR_TOPRIGHT, ANCHOR_TOPLEFT, ANCHOR_BOTTOMRIGHT, ANCHOR_BOTTOMLEFT
-- tooltipLineStyles: Style names returned by C_Content.GetTooltipLines in its second return value, one per line: normal body text, title (the heading line), gain (a bonus, shown green), loss (a penalty, shown red), dim (secondary text) and accent (highlighted text). Lower case. Colour them yourself; the style is only a hint.
--   normal, title, gain, loss, dim, accent
-- unitFrameTokens: Unit tokens accepted by Frame:SetUnitFrame(token) to make a frame a unit frame bound to that unit. Matching is case-sensitive and lower case; an unknown token raises an error.
--   player, target, pet, party1, party2, party3, party4
-- windowIds: Valid values of the "id" argument of the protected action window.toggle: the game's own windows that can be opened or closed. Matching is case-sensitive and lower case.
--   inventory, character, quests, skills, map, crafting, help
-- worldLabelKinds: Values of the "kind" field of the info table passed to OnLabelBind and OnLabelUpdate on a world label frame: what sort of entity the label belongs to. Lower case.
--   player, mob, npc, pet, object
-- worldLabelRelations: Values of the "relation" field of the info table passed to OnLabelBind and OnLabelUpdate on a world label frame: how the entity relates to the player. Lower case.
--   self, party, friendly, neutral, hostile

---Table mapping a class id to its colour. Keys are the class ids of the game's classes, the same strings returned as the second value of UnitClass(unit) (for example GetClassInfo lists them); iterate with pairs to see which exist. Each value is a table {r = number, g = number, b = number, colorStr = string} where r, g and b are 0 to 1 and colorStr is an "ffRRGGBB" hex string (alpha first, lower case) usable in colour escape text. A class without a colour in the game data gets grey. The table is a private copy per addon and is refreshed when the game's class data changes; if class data is not available yet it is empty, so look classes up with a fallback: local c = RAID_CLASS_COLORS[classId] or {r = 1, g = 1, b = 1}.
---@type table<string, ClassColor>
RAID_CLASS_COLORS = nil

-- Charter addon API: shared-types. Type names used by the other files (unit tokens, info tables).
-- Generated from the client's source for client version 0.1.12-alpha. Do not edit by hand.
-- Unofficial community-made client, not affiliated with the game's developers.

---An ability, item or quest id as the game names it: a string of 1 to 64 letters, digits and _ . : - or a whole number (converted to its text).
---@alias GameId string|number

---A unit token. Case does not matter. 'raidN' goes up to raid40.
---@alias UnitToken
---| "player"
---| "target"
---| "pet"
---| "party1"
---| "party2"
---| "party3"
---| "party4"
---| "raid1"
---| "raid2"
---| "raid3"
---| "raid4"
---| "raid5"
---| "raid6"
---| "raid7"
---| "raid8"
---| "raid9"
---| "raid10"
---| "raid11"
---| "raid12"
---| "raid13"
---| "raid14"
---| "raid15"
---| "raid16"
---| "raid17"
---| "raid18"
---| "raid19"
---| "raid20"
---| "raid21"
---| "raid22"
---| "raid23"
---| "raid24"
---| "raid25"
---| "raid26"
---| "raid27"
---| "raid28"
---| "raid29"
---| "raid30"
---| "raid31"
---| "raid32"
---| "raid33"
---| "raid34"
---| "raid35"
---| "raid36"
---| "raid37"
---| "raid38"
---| "raid39"
---| "raid40"
