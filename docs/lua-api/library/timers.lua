---@meta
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
