# Widgets

> **Unofficial community-made client, not affiliated with the game's developers.**
>
> Client version 0.1.12-alpha. API contract 1.1.0. Generated: 2026-12-22.

WoW-style frames for the Charter addon API. Lua only ever holds opaque handles; every call is validated by the host. All frames are children of `UIParent` (or of another of your frames) and live in the ADDONS layer, which is drawn above the HUD and below the game's windows, dialogs and the loading/login screens. Nothing an addon does can draw above those.

Units are the game's UI units (UIParent is the screen in canvas units), origin bottom-left, y up.

## CreateFrame

`CreateFrame(type, name, parent)`: `type` is one of `Frame`, `Button`, `CheckButton`, `StatusBar`, `ScrollFrame`, `EditBox`, `Slider`, `GameTooltip`. `name` becomes a global of YOUR addon only (letters, digits, `_`). Limits: 512 frames per addon, 1536 in total (every addon always keeps a floor of 64 frames; frames beyond that share what is left), nesting depth 32. A frame is never drawn or hit-tested larger than the screen, and a mouse-enabled frame that covers more than half the screen only takes clicks while it is visibly drawn (visible background or texture, alpha above 0.1). Text from addons has control, bidirectional-override and zero-width characters removed.

## Every frame

| Method | Notes |
|---|---|
| `SetPoint(point, [relativeTo], [relPoint], [x], [y])` | Up to 4 anchors; the same point replaces. `relativeTo` is a frame, a frame name, or one of the frame's own textures/font strings. Two anchors that differ in x (or y) set the width (height). Cycles are errors. |
| `ClearAllPoints()`, `SetAllPoints([frame])`, `GetPoint(i)`, `GetNumPoints()` | |
| `SetSize/SetWidth/SetHeight`, `GetSize/GetWidth/GetHeight` | Getters return the resolved size. |
| `GetLeft/GetRight/GetTop/GetBottom/GetCenter` | UIParent space. |
| `Show/Hide/IsShown/IsVisible`, `SetAlpha/GetAlpha`, `SetScale/GetScale`, `SetParent/GetParent` | Hidden frames have no view and cost nothing. |
| `SetFrameStrata(s)`, `SetFrameLevel(n)` | `BACKGROUND LOW MEDIUM HIGH DIALOG FULLSCREEN FULLSCREEN_DIALOG TOOLTIP`; orders frames inside the addon layer only. |
| `EnableMouse(bool)`, `EnableMouseWheel(bool)` | Frames are click-through until `EnableMouse(true)`. Buttons, edit boxes, sliders and scroll frames are mouse enabled by default. |
| `SetMovable(bool)`, `RegisterForDrag("LeftButton", ...)`, `StartMoving()`, `StopMovingOrSizing()` | `StartMoving` follows the pointer, captured until the mouse button is released; part of the frame always stays on screen. |
| `SetClampedToScreen(bool)` | The whole frame stays on screen while moving. |
| `SetUserPlaced(bool)` | Named frames remember where the player dropped them (saved by the host in `addon-layout.json`, restored when the addon sets it). |
| `SetBackdrop({edgeSize=1})`, `SetBackdropColor(r,g,b,a)`, `SetBackdropBorderColor(r,g,b,a)`, `SetBackgroundColor(r,g,b,a)` | `SetBackdrop(nil)` removes it. No files. |
| `CreateTexture(name, layer)`, `CreateFontString(name, layer, template)` | Layers `BACKGROUND BORDER ARTWORK OVERLAY HIGHLIGHT`. 512 textures and 512 font strings per addon. |
| `SetScript(name, fn)`, `GetScript`, `HasScript` | `OnEvent OnUpdate OnShow OnHide OnClick OnMouseDown OnMouseUp OnEnter OnLeave OnDragStart OnDragStop OnValueChanged OnTextChanged OnEnterPressed OnEscapePressed OnMouseWheel OnSizeChanged`. Handlers get `self` first. |
| `RegisterEvent`, `UnregisterEvent`, `UnregisterAllEvents`, `IsEventRegistered`, `SetUpdateRate` | As before. |

Handler arguments: `OnClick(self, "LeftButton", false)`, `OnMouseDown/Up(self, button)`, `OnDragStart(self, button)`, `OnValueChanged(self, value)`, `OnTextChanged(self, userInput)`, `OnMouseWheel(self, delta)`, `OnSizeChanged(self, w, h)`.

## Textures and font strings

Texture: `SetColorTexture(r,g,b,a)`, `SetTexture(iconId)`, `SetTexCoord(l,r,t,b)`, `SetVertexColor(r,g,b,a)`, `SetBlendMode("BLEND"|"ADD")` (ADD is stored, not drawn), `SetAllPoints/SetPoint/SetSize`, `Show/Hide`, `SetAlpha`, `SetDrawLayer`.
`SetTexture` takes only the name of an icon the game itself shows (letters, digits, `_`, `-`). Paths are rejected with an error; an unknown name draws nothing. The unit frames' marks are named `class_<classId>` and `creature_<creatureId>` (for example `class_warrior`, `creature_wolf`); the art arrives late, so call `SetTexture` again (after `SetTexture(nil)`) when the component data's `art` counter changes.

FontString: `SetText(string|number)`, `GetText`, `SetFont([path,] size [, "BOLD"])` (the path is ignored: fonts come from the game's own set; size 6 to 48), `SetTextColor`, `SetJustifyH("LEFT"|"CENTER"|"RIGHT")`, `SetJustifyV("TOP"|"MIDDLE"|"BOTTOM")`, `SetWordWrap(bool)`, `GetStringWidth`, `GetStringHeight`, plus the region methods above. Text is plain (never markup), control characters are removed, a string is cut at 1024 characters and one addon holds at most 65536 characters in total. Templates: `GameFontNormal`, `GameFontHighlight`, `GameFontNormalSmall`, `GameFontHighlightSmall`, `GameFontNormalLarge`, `GameFontHighlightLarge`, `GameFontDisable`, `GameFontDisableSmall`. A font string without a size is as large as its text.

## Button, CheckButton

`SetText`, `GetText`, `GetFontString()`, `Enable`, `Disable`, `IsEnabled`, `Click()` (runs this frame's own OnClick), CheckButton also `SetChecked`, `GetChecked` (toggles before OnClick). Draw the look with textures/backdrop; hover with `OnEnter`/`OnLeave`.

## StatusBar

`SetMinMaxValues`, `GetMinMaxValues`, `SetValue`, `GetValue`, `SetStatusBarColor(r,g,b,a)`, `SetOrientation("HORIZONTAL"|"VERTICAL")`. One filled quad, updated only when the value changes.

## Slider

`SetMinMaxValues`, `SetValue` (fires OnValueChanged), `GetValue`, `SetValueStep`, `SetOrientation`. The player drags it with the mouse; a small thumb is drawn.

## ScrollFrame

`SetScrollChild(frame)`, `GetScrollChild`, `SetVerticalScroll`, `GetVerticalScroll`, `GetVerticalScrollRange`, horizontal equivalents. Content is clipped. The mouse wheel scrolls it unless you set `OnMouseWheel`.

## EditBox

`SetText`, `GetText`, `SetMaxLetters(n)` (default 256, max 1024), `SetMultiLine(bool)`, `SetFocus()`, `ClearFocus()`, `HasFocus()`. `SetFocus()` only takes the keyboard inside a script the player caused (a click, a mouse press, Enter in an edit box, a slash command), never from `OnUpdate`, timers or events, never within 2 s after the player pressed Escape in it, and never for a box smaller than 24x12 or almost transparent. Clicking an edit box focuses it as usual. Plain text only. While an edit box is focused the game's movement and hotkeys do not run; Enter fires `OnEnterPressed`, Escape fires `OnEscapePressed`, clicking elsewhere ends focus. An edit box can read nothing but its own text: there is no access to chat or the game's input fields.

## GameTooltip

Every addon gets a global `GameTooltip` (and `CreateFrame("GameTooltip", ...)` makes more). `SetOwner(frame, anchor)` (`ANCHOR_RIGHT`, `LEFT`, `TOP`, `BOTTOM`, `CURSOR`, `TOPRIGHT`, `TOPLEFT`, `BOTTOMRIGHT`, `BOTTOMLEFT`, `NONE`), `AddLine(text, r, g, b)`, `AddDoubleLine(left, right, lr, lg, lb, rr, rg, rb)`, `SetText(text, r, g, b)`, `ClearLines`, `NumLines`, `IsOwned`, `GetOwner`, `Show`, `Hide`. At most 24 lines of 200 characters; the tooltip stays on screen. Placement is the host's, the same for every addon: the card sits directly beside the owner as it is drawn (scale of the owner and its parents included) with a 4 unit gap, centred on the owner across the other axis (`TOPRIGHT`/`TOPLEFT`/`BOTTOMRIGHT`/`BOTTOMLEFT` sit above or below, flush with the owner's right or left edge), flips to the opposite side when it would leave the screen, is clamped to the screen, and follows the owner when it moves, is dragged, is scaled or the window size changes. `SetOwner(frame)` with no anchor means `ANCHOR_RIGHT`; `ANCHOR_NONE` leaves the position to `SetPoint`. "As it is drawn" is read from the drawn view, so a window the player moved or resized in the HUD layout (a replacement component's piece) gets its card beside it where it really is. The card goes down with its owner: when the owner (or a parent) is hidden or destroyed, or its component is switched off, the host hides the card in the same frame; closing a window sends no `OnLeave` to the widgets in it, so an addon never has to hide the card itself on close.

## Mouse and camera

A press on a mouse-enabled frame belongs to the interface until the button is released: the camera does not start a drag from it and does not rotate while it is held, however far the pointer travels. Mouse-disabled frames never take a click.

## What addons cannot do

No frame call sends a message, casts, moves, targets or injects input; `Click()` only runs your own frame's handler; there is no access to credentials, files (except your saved variables), the network, the clipboard or other addons' frames.


## Parity styling (ui.style)

Look features the game's own widgets use, so a Lua component can draw the same pixels. All are change-only and allocate nothing per frame.

| Call | On | Effect |
|---|---|---|
| `frame:SetOutline(r, g, b, a, dx, dy)` / `frame:SetOutline()` | any frame with a backdrop colour | the UI outline effect (four offset copies of the backdrop, alpha follows the backdrop) |
| `bar:SetFillInsets(l, t, r, b [, "grow"])` | StatusBar | fill rect inset in pixels; the fill is drawn by scaling an inset full rect from its edge, exactly like the game's smooth bars. With `"grow"` the fill is the game's plain bar instead: its near edge sits at the inset and its far edge at the filled share of the whole width (inset only when full), which is what the unit frames' health bars do |
| `frame:SetOwnCanvas(true)` | any frame | the frame draws on its own canvas (cheap per-frame changes) |
| `fs:SetShadowColor(r, g, b, a)`, `fs:SetShadowOffset(x, y)` | FontString | the UI shadow effect (game labels: black, 0.5 alpha, offset 1,-1); offset 0,0 removes it |
| `fs:SetTextOutline(r, g, b, a, dx, dy)` / `fs:SetTextOutline()` | FontString | the UI outline effect on text |
| `fs:SetFont(role, size)` or `fs:SetFontRole(role, size)` | FontString | a named font role: `body`, `bodyMedium`, `bodyBold`, `extrabold`, `italic`, `display`, `displayBold`, `title`; the same font and style the C# labels pick. Paths are refused |

Text regions are drawn with a centre pivot like the game's labels (this fixes sub-pixel glyph placement at every UI scale).

### Exact rebuilds of the game's own widgets (ui.style, continued)

| Call | On | Effect |
|---|---|---|
| `frame:SetSkin(name)` / `frame:SetSkin()` | any frame | the game's own box art as the frame's background, by NAME (no textures from addons): `wood`, `parch` (the nine-sliced window frames), `white`, `disc`, `ring`, `diamond`, `diamondFill`, `arrow`, `round:N` (a white box with corners of radius N, 1 to 32), and the pixel icons `icon:report`, `icon:config`, `icon:file`, `icon:reset`, `icon:left`, `icon:right`, `icon:down`, `icon:up`, `icon:close`, `icon:lock`, `icon:graph`, `icon:plus`, `icon:minus`, `icon:skull`, `icon:pie`, `icon:eraser`, `icon:unlock`, `icon:grip` (10 x 10 cells drawn for this game; a 10 x 10 frame wearing one is a crisp button glyph, tinted by the backdrop colour for hover and pressed states). Tinted by the backdrop colour, white without one. Unknown names and paths are errors |
| `button:SetControlStyle("button")` | Button, CheckButton | the game's button behaviour: hover tint (brighter), pressed tint, disabled tint (the background only, the caption keeps its alpha), no keyboard navigation, left unselected after a click. The look (fill, outline, caption) is yours: `SetBackdropColor`, `SetOutline`, a bold shadowed caption |
| `editBox:SetControlStyle("input")` | EditBox | the game's input field: the default hover and press tints on its background |
| `editBox:SetFont(role, size)`, `SetTextColor(r,g,b,a)`, `SetTextInsets(left, right, top, bottom)` | EditBox | the typed text's look (defaults: body 13, white, insets 4/4/2/2) |
| `scrollFrame:SetUiScroll(true)` | ScrollFrame | the game's scroll view: vertical, clamped, wheel step 25, drag to scroll, inertia. The position is owned by the view; `SetVerticalScroll` and `GetVerticalScroll` still work, scrolling causes no layout pass |
| `fs:SetPivot(px, py)` | FontString | where the text sits in its rect (default 0.5, 0.5). The game's stretched labels use the centre, placed labels the top left (0, 1); glyph rounding depends on it |
| `fs:SetRichText(true)` | FontString | the text may carry `<b>`, `<i>` and `<color=#rrggbb>` (or `#rrggbbaa`) tags and their closing tags. Every other `<` is removed, so no size, material, quad or link tag exists |
| `fs:SetTruncate(true)` | FontString | lines that do not fit the height are cut (the game's default label); the default draws them over, like WoW |
| `frame:SetClipsChildren(true)` | any frame | children and textures are clipped to the frame's rect (the game's rect mask) |
| `frame:SetFilled(method, origin [, clockwise])`, `frame:SetFillAmount(0..1)`, `frame:SetFilled()` | any frame | the frame's image drawn as a filled shape, for cooldown sweeps and meters: `horizontal` (origin `left`, `right`), `vertical` (`bottom`, `top`), `radial` (`bottom`, `right`, `top`, `left`, clockwise or not). Uses the `white` skin unless you set another (`disc` for a round sweep); colour and alpha come from the backdrop colour, e.g. `SetBackdropColor(0, 0, 0, 0.72)` with `SetFilled("radial", "top", false)` is the action bar cooldown |
| `frame:SetCard(heading, r, g, b, text [, compare])`, `frame:SetCard()` | any mouse-enabled frame | a hover card drawn by the game in its own tooltip style (placement, flipping, delay and the F3 hover line are the game's). Plain words; `compare` may carry the safe rich tags for gain and loss lines |
| `texture:SetGradient("VERTICAL" or "HORIZONTAL", r1,g1,b1,a1, r2,g2,b2,a2)`, `texture:SetGradient()` | Texture | vertex colours across the texture (first colour on top or left), multiplied with the texture colour |

Text metrics are exact: `GetStringWidth()` and `GetStringHeight()` ask the game's own text component (font role, size, rich tags) for its preferred size, wrapped at the region's width (or at the width two anchors give). The result is cached until the text, font or width changes.

`fontString:GetStringSizeAtScale(scale)` returns `width, height` as the game's text component measures the text at that canvas scale (0.25 to 8; not cached). The game's own panels that size things while they build (the help window's tab captions) measure before the canvas has its final scale, so an exact rebuild asks for scale 1. Wrapped text is wrapped at the region's width, in layout units.

Unicode: write the glyphs the game fonts have (`✕`, `…`, `•`, `·`) as literal UTF-8 characters in the Lua file; a Lua `"\226\128\166"` escape is three separate characters, not one.

## Pie charts (ui.chart)

Capability name `ui.chart`; no permission needed (it only changes how the addon's own frames look). Any plain Frame can become a pie: the host draws filled wedges in one pooled child graphic whose mesh is rebuilt only when a slice value, a colour, the count or the highlight changes, and hit-tests the pointer against the wedges itself, so slice hover needs no cursor-position call.

| Call | Effect |
|---|---|
| `frame:EnablePie()` | turns the frame into a pie (up to 24 slices, clockwise from 12 o'clock; the circle fills the shorter side minus a 3 px margin). Turn mouse on with `EnableMouse(true)` to get slice events. |
| `frame:SetPieSlice(i, value, r, g, b)` | slice `i` (1 based): its value (zero, negative or NaN count as 0 and take no angle) and colour. Writes of unchanged values cost nothing and redraw nothing. The slice count grows to include `i`. |
| `frame:SetPieSlices(values, colors)` | the same for tables: `values = { 5, 3, 2 }`, `colors = { {r,g,b}, ... }` (colours optional); the count follows `#values`. Convenient but the table reads are the only per call cost: keep the tables and reuse them. |
| `frame:SetPieCount(n)` | cuts the pie to `n` slices. |
| `frame:SetPieHighlight(i)` / `frame:GetPieHighlight()` | the slice drawn raised and brighter (0 none). Set by the addon, so a list row can light its slice. |
| `frame:GetPieSliceAt(x, y)` | the slice at a point in the frame's own space (origin bottom left): 1 based, 0 outside the pie. Pure arithmetic. |
| `frame:GetPieHover()` | the slice under the pointer now (0 none), as the host last found it. |
| `frame:GetPieSlice(i)` | `value, fraction, r, g, b` of slice `i`, or nil. |
| `frame:GetPieSliceCount()` | the number of slices. |
| scripts `OnSliceEnter(self, i)`, `OnSliceLeave(self, i)` | run when the pointer moves onto or off a slice of a hovered pie (`SetScript` accepts both). Leaving the frame runs `OnSliceLeave` for the last slice. |

Cost: the hit test runs once per frame only for a pie that is under the pointer; steady state allocates nothing (tested). The pie is drawn in the frame's view above its backdrop colour.

Used by the bundled Recount for its breakdown window: slice 1 to 7 are the top abilities and slice 8 is everything else; the list rows and the slices light each other.

## Unit frames (ui.unitframe)

Capability name `ui.unitframe`; no permission needed (it only says what a frame stands for, it cannot target anything). A frame that is a party, pet, player or target frame says so, so the game can find "the unit frame under the pointer" (click casting and the smart target look at the party frames of the game; registered Lua frames count too) and the addon can ask the same question.

| Call | Effect |
|---|---|
| `frame:SetUnitFrame(token)` | registers the frame. Tokens: `player`, `target`, `pet`, `party1` to `party4`. An unknown token or UIParent is an error; at most 16 registered frames per addon. Calling it again with the same token costs nothing; another token replaces the first. |
| `frame:SetUnitFrame()` or `frame:ClearUnitFrame()` | unregisters it. A destroyed frame (and every frame of a removed addon) is dropped by the host. |
| `frame:GetUnitFrame()` | the token, or nil. |
| `Charter.UI.GetUnitFrameAt(x, y)` | for replacement addons: `token, frame` for the registered frame under a point of UIParent (origin bottom left, y up; the topmost shown one wins), or nil. The frame is returned only when it is one of your own; for another addon's frame you get the token alone. |

A hidden frame (its own flag or an ancestor's) is never hit. Clicking is still the addon's own `OnClick` calling the protected action `target.set` (`unit` = `pet` or `party1` to `party4`; see API.md "Protected actions"); the registry never sends anything. The game's hover rules for casting a hovered ability on a party member (hold the ability key over the frame) read the registered frames through the same list as its own party frames, so a Lua party frame keeps working with the action bar.

## Bar trail and tick marks (ui.bar)

Capability name `ui.bar`; no permission needed (it only changes how the addon's own StatusBar looks). These are the two decorations the game's health bars have besides the fill: the pale trail that stays behind after a hit and sinks, and the tick marks.

| Call | Effect |
|---|---|
| `bar:SetTrail(true)` | the game's trail: cream (`ffe9c0`, alpha 0.55), held 0.25 s after the fill drops, then sinking at 0.8 of the bar per second. It sits behind the fill, is drawn only while it is above the fill (more than 0.2 %), and follows the fill up at once when the bar rises. |
| `bar:SetTrail(r, g, b, a [, hold, fall])` | the same with your colour, hold seconds (0 to 10) and fall speed (bar fractions per second, 0.01 to 20) |
| `bar:SetTrail()` / `SetTrail(false)` | removes it |
| `bar:GetTrail()` | the fraction the trail has sunk to (nil without a trail) |
| `bar:SetTicks(minor, major [, minor r,g,b,a [, major r,g,b,a]])` | tick marks every `minor` units of the bar's value range (from its minimum), the bigger ones where a mark is a multiple of `major` (0 or nil: no big ones); at most 40; colours default to black at 0.4 and 0.75. A minor mark is 1 unit wide, a major mark 2, both inset 1 unit from the top and bottom of the bar. Drawn above the fill and below the bar's own textures and font strings. |
| `bar:SetTicks()` | removes them |
| `Charter.UI.GetBarTickSteps(max, { segments = n, radix = r, steps = { ... } })` | `minor, major` by the game's rule (the minor step is the first "nice" step that gives no more than `segments` marks, the major step the next power of the radix above it), or nil. The game's own numbers live in its content settings (`tuning.barTicks`); they are not readable from Lua yet, so pass the same constants. Call it when the maximum changes, not every frame (it allocates the steps list). |

The trail sinks by the frame time the host is ticked with (the game's own unscaled delta, the clock its C# bars use). Cost: the trail runs once per frame in the host for shown bars that have one (no Lua); the renderer is told only when the trail moved, appeared or vanished, and marks are rebuilt only when the maximum or a step changes. A resting bar and the same calls repeated every frame allocate nothing (tested). The trail starts at the fill the first frame the bar is shown.

## Gradient skins with an edge (ui.style)

The game's rounded gradient pills (the C# `HideSkin.Gradient` and `HideSkin.Flat`: the teal title bar, timber tabs, the ghost and info buttons, the track, the compass button) as a frame background, nine-sliced with corners of the given radius.

| Call | Effect |
|---|---|
| `frame:SetGradientSkin(top, bottom, edge, radius)` | `top`, `bottom` and `edge` are `{r, g, b, a}` tables (alpha defaults to 1); `bottom` defaults to `top` (a flat pill), `edge` nil or alpha 0 means no edge; radius 1 to 16 (default 3). The backdrop colour tints it (white without one), like every skin. A shade runs from the top colour to the bottom colour across the frame's height; the edge is 1 unit inside the rounded outline. Same colours again cost nothing. |
| `frame:SetGradientSkin()` | removes the skin |
| `frame:SetSkin("hideFrame")` | the hide window frame (also `hidePage`, `hideFade`, `hideNeedle`): the brown timber frame with 16 unit corners, the parchment page, the dark fade for the permit card and the white compass needle (to tint) |

Examples (the quest log's parts): teal bar `SetGradientSkin({0.259,0.435,0.478}, {0.196,0.349,0.384}, {0.157,0.102,0.075}, 3)`; a flat pill with an edge `SetGradientSkin(fill, fill, edge, 3)`. The numbers are the bytes of the C# hex colours divided by 255; they are rounded back to bytes, so the same hex gives the same sprite.

## Item slots (ui.item)

Capability name `ui.item`; no permission needed for the drawing (moving, using and dropping go through `Charter.UI.Do` and the gate). `frame:EnableItemSlot()` turns a frame (a Button, so it clicks) into the game's item slot as one unit: the same pieces and numbers as the C# `Slot`, made once and written only when something changes.

| Call | Effect |
|---|---|
| `frame:EnableItemSlot()` | the frame gets the slot's dark brown backdrop (`1d140c`, unless it already has one), turns mouse on and draws, under any textures and font strings of its own: the icon (inset 12 % of the width, aspect kept), the item's name in small dim text where there is no art, the count (bold 12, lower right, shown from 2, thousands separated), a corner text (bold 11, upper left), the border (the UI outline effect, 2 units, in the rarity colour, plain brown `5a4630` when empty) and a cooldown sweep. |
| `frame:SetItem(itemId, count)` / `SetItem()` | the item by its content id (the id `C_Container.GetSlotInfo` returns) and the stack size; no argument empties the slot. Icon art, name and rarity colour come from the game, so they are what the game's slots show. A slot whose icon art arrives late is drawn again by itself. |
| `frame:GetItem()` | `itemId, count` or nil |
| `frame:SetItemCorner(text)` | the corner text (16 characters) |
| `frame:SetItemBorder(r, g, b [, a])` / `SetItemBorder()` | a border colour of your own (for example the gold of a held item), or back to the rarity colour |
| `frame:SetItemCooldown(remaining)` | 0 to 1: the dark radial sweep (black at 0.72, from the top, counter clockwise) over the whole slot; 0 hides it |
| `frame:SetItemTip(on [, compare, progress, craftedBy])` | the game's own item hover card (default on): description, stats, use and food effects, recipe already known, crafting progress, "Crafted by", set card, and with `compare` the comparison with what you wear. Do not also call `SetCard` on the same frame. |
| `frame:SetItemDrag("bag", slot)` / `SetItemDrag("equip", name)` / `SetItemDrag()` | what dragging this slot carries: a bag slot (0 to 399) or an equipment slot (`weapon`, `offhand`, `head`, `chest`, `hands`, `legs`, `feet`, `neck`, `back`, `ring1`, `ring2`, `tool`); `GetItemDrag()` reads it back. Only a filled slot can be dragged, with the left button, after 3 units of movement. |
| `frame:EnableItemDrop(true)` | this slot takes drops of another slot of the same addon |
| script `OnReceiveDrag(self, kind, slot)` | on the target when a drag ends over it: `kind` is `"bag"` (slot a number) or `"equip"` (slot a name) of the SOURCE; the payload is set by the host from the source's `SetItemDrag`, an addon cannot invent one for a drag that did not happen |
| script `OnItemDropWorld(self, kind, slot)` | on the source when the drag ends over nothing at all of the game's interface (the C# drag watch's "dropped into the world") |

A drag shows a ghost (dark box at 0.85 with the icon, or the name) above everything while the button is held. The drop scripts run with the player's real input, so the handler can call exactly one protected action: `Charter.UI.Do("item.move", { from = slot, to = mySlot })` for a bag drop (class Inventory), `equip.set` / `equip.unequip` for the equipment slots, `item.drop` for `OnItemDropWorld` (the game asks the player first, `NEEDS_CONFIRM`). Click, shift and right click handling is your own `OnClick` (`item.use`, ...). Frames without the real input (a script or timer) get `NO_GESTURE` as always.

Cost: no per frame work for a resting slot; a drag in flight allocates nothing per frame (tested). Slots count as frames (512 per addon), not as extra regions.

## Pooled lists (ui.list)

Capability name `ui.list`; no permission needed. A list of hundreds of rows with a few frames: the host owns the scroll content frame and a small pool of row frames, moves them while the list scrolls and calls you only for rows that changed index.

| Call | Effect |
|---|---|
| `scrollFrame:EnableVirtualList(rowHeight [, gap])` | the ScrollFrame becomes a pooled list (row height 4 to 512). The host creates the scroll child (full width of the list, `count * step - gap` high) and the row frames (plain Frames, children of the scroll child, sized `width x rowHeight`). Combine with `SetUiScroll(true)` for the game's scroll view. |
| `scrollFrame:SetVirtualCount(n)` | how many rows the list has; returns the count that was accepted. The frame size limit (16384 units) caps it: `floor((16384 + gap) / (rowHeight + gap))`, 819 rows of 20 units. A bigger data set needs paging. |
| `scrollFrame:GetVirtualCount()` | the accepted count |
| script `OnVirtualRow(self, row, index, isNew)` | the row frame `row` now shows item `index` (1 based): fill its texts, textures and children. `isNew` is true the first time this row frame is ever bound: create its children then and keep them in a table keyed by `row`. Rows that scroll out of the window are hidden by the host and not called. |
| `scrollFrame:RefreshVirtualRows([index])` | the data changed: call `OnVirtualRow` again for every bound row, or only the row showing `index` |
| `scrollFrame:GetVirtualRow(index)` | the row frame showing `index` right now, or nil (for a hover highlight, for example) |
| `scrollFrame:GetVirtualRange()` | `first, last` of the bound window (a row of buffer on each side of what is visible) |
| `scrollFrame:ScrollToIndex(index)` | scrolls so that `index` is at the top |

Rows are assigned in a ring (`slot = (index - 1) mod pool`), so scrolling by one row rebinds one row. The pass runs only when the scroll offset, the count, the row height or the list size changed; rows move only when their index changed; a resting list and scrolling inside one row cost nothing and allocate nothing (tested, with the game's scroll view owning the position; a plain scroll frame relayouts the whole tree on every step like any scroll frame). Rows are frames of your addon and count against its 512 frames; the pool is at most 96 rows. Row binds run as queued scripts under the same 1.5 ms script budget as clicks, so a long fill of one row is yours to keep short. The row frames are yours to anchor children to, enable mouse on, and restyle; do not move, resize, hide or reparent them.

## Pooled world labels (ui.worldlabel)

Capability name `ui.worldlabel`; no permission needed. For nameplates, speech bubbles and combat text: you style labels and the game decides which units get one, where it sits and when it goes. You never learn where a unit is in the world, only that a label sits at a point of the screen.

| Call | Effect |
|---|---|
| `frame:EnableWorldLabels({ max, width, height, offsetX, offsetY })` | turns a frame into a label pool: up to `max` (1 to 64) label frames of `width x height`, children of that frame, created on demand and recycled. One pool per addon. A label sits with its bottom centre at the unit's head point plus the offset (units of the addon layer). The pool frame itself can stay empty; hiding it stops the labels (the game is not asked while it is hidden). |
| `frame:DisableWorldLabels()` | removes the pool (labels are hidden) |
| `frame:GetWorldLabelStats()` | `live, binds, updates, unbinds` |
| script `OnLabelBind(self, label, info)` | a unit got `label`: build and fill it (first call per label frame: create your children, keep them in a table keyed by `label`) |
| script `OnLabelUpdate(self, label, info)` | a field of the bound unit changed |
| script `OnLabelUnbind(self, label)` | the unit lost its label (the host has hidden it; do not show it again) |

`info` is ONE table reused for every call (copy what you need): `key` (opaque number, stable for the unit while it has a label), `kind` (`player`, `mob`, `npc`, `pet`, `object`), `relation` (`self`, `party`, `friendly`, `neutral`, `hostile`), `name`, `title`, `level`, `hp` (0 to 1, nil when the thing has no health), `priority` (lower is more important). These are exactly the fields the game's nameplates show. The host moves labels itself (change only, half a unit), so a moving unit costs no Lua at all; only a bind, a changed field or an unbind calls you. A bind or update that has not run yet is not queued twice; with no handler set nothing is queued.

Which units: the source is the game's. Today it lists your target, party, pet and yourself (the units the addon API already shows). Clicking a label to target its unit is not available yet; `target.set` takes only `pet` and `party1` to `party4`.
