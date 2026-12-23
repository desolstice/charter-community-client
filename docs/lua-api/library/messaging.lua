---@meta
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
