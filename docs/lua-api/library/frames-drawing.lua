---@meta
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
