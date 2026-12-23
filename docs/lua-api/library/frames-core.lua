---@meta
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
