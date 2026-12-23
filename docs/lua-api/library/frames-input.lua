---@meta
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
