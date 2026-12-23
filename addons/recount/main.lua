-- Recount (Charter port): events and slash commands.
-- Reads combat events (COMBAT_EVENT, COMBAT_FIGHT_START/END) and draws windows. It never sends anything.

local R = Recount
local opts = R.opts
local UI = R.ui
local onCombat = R.onCombat

local ev = CreateFrame("Frame", "RecountEvents")
ev:RegisterEvent("COMBAT_EVENT")
ev:RegisterEvent("COMBAT_FIGHT_START")
ev:RegisterEvent("COMBAT_FIGHT_END")
ev:RegisterEvent("PLAYER_LOGIN")
ev:SetScript("OnEvent", function(self, event, a, b, c, d, e, f, g, h)
  if event == "COMBAT_EVENT" then
    R.onCombat(a, b, c, d, e, f, g, h)      -- through R: the first-enemy scanner replaces it from the start of each fight until the enemy has a name
  elseif event == "COMBAT_FIGHT_START" then
    R.startFight(a, b)
  elseif event == "COMBAT_FIGHT_END" then
    R.endFight(a, b)
  else
    -- PLAYER_LOGIN (also after /reload): join a fight that is already running; its earlier part is not known
    local inFight, id, startTime = CombatGetState()
    if inFight and not R.curr then R.startFight(id, startTime) end
    R.dirty = true
  end
end)

-- Deaths are derived from unit state (the server sends no death event): 4 checks a second while a fight runs, once a second otherwise
-- (so the "alive" state is known when a fight starts).
local poll = CreateFrame("Frame", "RecountDeathPoll")
local pollTick = 0
poll:SetScript("OnUpdate", function()
  pollTick = pollTick + 1
  if R.curr or pollTick >= 4 then
    pollTick = 0
    R.pollDeaths(GetTime())
  end
end)
poll:SetUpdateRate(0.25)

-- ------------------------------------------------------------------ slash commands
local HELP = {
  "Recount (Charter port): /recount [show|hide]  toggles the window",
  "  /recount reset         clears all data",
  "  /recount mode [damage|healing|taken|received|dps|hps|absorbs|interrupts|deaths|interrupted|activity|ff]   (no argument: next mode)",
  "  /recount graph [on|off]      activity graph under the window",
  "  /recount fight [current|last|overall|n]",
  "  /recount lock | unlock",
  "  /recount pets [on|off]       fold pets into their owners",
  "  /recount columns [on|off]    damage and healing side by side in every row (default on)",
  "  /recount debug              how many combat events came from you, your party and other players",
  "  /recount time [active|fight] per-second basis",
  "  /recount scale <0.5-2>  |  rows <3-30>  |  bar <10-32>  |  width <250-600>   (or drag the corner grip)",
}

local function onoff(arg, current)
  if arg == "on" or arg == "1" or arg == "yes" then return true end
  if arg == "off" or arg == "0" or arg == "no" then return false end
  return not current
end

local function say(text) print("Recount: " .. text) end

local MODE_ALIAS = { damage = 1, dmg = 1, dps = 5, healing = 2, heal = 2, hps = 6, taken = 3, ["damage taken"] = 3, received = 4, ["healing received"] = 4,
                     absorbs = 7, absorb = 7, absorbed = 7, interrupts = 8, interrupt = 8, kicks = 8, deaths = 9, death = 9,
                     interrupted = 10, activity = 11, ff = 12, friendlyfire = 12, ["friendly fire"] = 12 }

local function handle(msg)
  msg = (msg or ""):lower()
  local cmd, arg = msg:match("^(%S*)%s*(.-)%s*$")
  if cmd == "" then
    UI.setShown(not opts.shown)
  elseif cmd == "show" then UI.setShown(true)
  elseif cmd == "hide" then UI.setShown(false)
  elseif cmd == "reset" then
    R.reset(); UI.closeDetail(); UI.scroll = 0; UI.flash("Data reset"); say("data reset")
  elseif cmd == "mode" then
    local m = MODE_ALIAS[arg] or tonumber(arg)
    if m and m >= 1 and m <= R.NMODES then opts.mode = math.floor(m); R.dirty = true else UI.cycleMode(1) end
    UI.scroll = 0
    say("mode: " .. R.MODE_NAMES[opts.mode])
  elseif cmd == "fight" then
    local n = tonumber(arg)
    if n and n >= 2 and n <= R.MAX_HISTORY then UI.chooseFight(math.floor(n))
    elseif arg == "current" or arg == "last" or arg == "overall" then UI.chooseFight(arg)
    else say("fight: current, last, overall or a number 2-" .. R.MAX_HISTORY) end
  elseif cmd == "lock" then UI.setLocked(true)
  elseif cmd == "unlock" then UI.setLocked(false)
  elseif cmd == "pets" then
    opts.merge = onoff(arg, opts.merge); say("pets are " .. (opts.merge and "folded into their owners" or "shown as their own bars") .. " (applies to new events)")
  elseif cmd == "debug" then
    local cs, cp, co = R.counts()
    say("combat events: you/your pets " .. cs .. ", party members " .. cp .. ", other players (never recorded) " .. co .. ", dropped by the host " .. CombatDroppedCount())
  elseif cmd == "columns" then
    opts.columns = onoff(arg, opts.columns); UI.applyLayout(); say("damage and healing columns: " .. (opts.columns and "on" or "off"))
  elseif cmd == "time" then
    if arg == "fight" then opts.activeTime = false elseif arg == "active" then opts.activeTime = true else opts.activeTime = not opts.activeTime end
    R.dirty = true
    say("per-second basis: " .. (opts.activeTime and "active time" or "fight time"))
  elseif cmd == "scale" then
    local v = tonumber(arg)
    if v and v >= 0.5 and v <= 2 then opts.scale = v; UI.applyLayout() else say("scale needs a number from 0.5 to 2") end
  elseif cmd == "rows" then
    local v = tonumber(arg)
    if v and v >= 3 and v <= 30 then opts.rows = math.floor(v); UI.applyLayout() else say("rows needs a number from 3 to 30") end
  elseif cmd == "bar" then
    local v = tonumber(arg)
    if v and v >= 10 and v <= 32 then opts.barH = math.floor(v); UI.applyLayout() else say("bar needs a number from 10 to 32") end
  elseif cmd == "width" then
    local v = tonumber(arg)
    if v and v >= R.MIN_W and v <= R.MAX_W then opts.width = math.floor(v); UI.applyLayout() else say("width needs a number from " .. R.MIN_W .. " to " .. R.MAX_W) end
  elseif cmd == "graph" then
    UI.setGraph(onoff(arg, opts.graph))
  else
    for i = 1, #HELP do print(HELP[i]) end
  end
end
R.slash = handle

SLASH_RECOUNT1 = "/recount"
SLASH_RECOUNT2 = "/rc"
SlashCmdList["RECOUNT"] = handle

R.dirty = true

-- Warm-up while the (generous) load budget applies: the first calls of a cold runtime are slow, and a callback has only a few milliseconds.
-- Draws the empty window once and runs every branch of the event path on throw-away units and sets; nothing of it is kept.
do
  UI.refresh()
  local savedCurr, savedOverall, savedMerge, savedMode = R.curr, R.overall, opts.merge, opts.mode
  R.curr = R.newSet(0, 0, "fight")
  R.overall = R.newSet(0, 0, "overall")
  local units = R.units
  units["warm-a"] = { name = "Warm A", class = "mage", player = true, group = true, pet = false, friend = true }
  units["warm-b"] = { name = "Warm B", class = "warrior", player = true, group = true, pet = false, friend = true }
  units["warm-p"] = { name = "Warm P", pet = true, owner = "warm-a", player = false, group = true, friend = true }
  units["warm-m"] = { name = "Warm M", player = false, group = false, pet = false, friend = false }
  for round = 1, 2 do
    opts.merge = round == 1
    pcall(onCombat, "warm-a", "warm-m", "damage", 5, "warm", true, 1, round)
    pcall(onCombat, "warm-p", "warm-m", "damage", 5, nil, false, 4, round)
    pcall(onCombat, "warm-m", "warm-b", "damage", 5, "warm", false, 8, round)
    pcall(onCombat, "warm-a", "warm-b", "heal", 5, "warm", true, 18, round)
    pcall(onCombat, "warm-m", "warm-b", "absorb", 5, "warm", false, 8, round)
    pcall(onCombat, "warm-a", "warm-b", "absorb", 5, "warm", false, 18, round)
    pcall(onCombat, "warm-m", "warm-b", "miss", 0, "warm", false, 8 + 256, round)
    pcall(onCombat, "warm-b", "warm-m", "miss", 0, "warm", false, 1 + 1024 + 512, round)
    pcall(onCombat, "warm-a", "warm-m", "miss", 0, "warm", false, 1 + 4096, round)
    pcall(onCombat, "warm-m", "warm-b", "miss", 0, "warm", false, 8 + 4096, round)      -- Interrupted
    pcall(onCombat, "warm-a", "warm-b", "damage", 5, "warm", false, 18, round)          -- friendly fire
    pcall(onCombat, "warm-m", "warm-b", "damage", 7, "warm", false, 8, round + 0.5)     -- taken: the death log
    pcall(onCombat, "warm-a", "warm-b", "heal", 3, "warm", false, 18, round + 0.6)
    pcall(R.onDeath, "warm-b", round)
  end
  pcall(R.pollDeaths, GetTime())       -- the death poll (health samples go into throw-away logs)
  R.buildView(R.curr, 5)
  R.buildView(R.curr, 1)
  -- the first draw of the graph, the menus, the fight list and the detail window is the slowest (cold code): do it here, while the load budget applies
  local graphWas = opts.graph
  opts.graph = true
  pcall(UI.refresh)
  opts.graph = graphWas
  if not graphWas then UI.mainGraph.frame:Hide() end
  pcall(UI.fillMenu, "mode"); pcall(UI.fillMenu, "config"); pcall(UI.refreshFightList)
  UI.dSet, UI.dGuid = R.curr, "warm-a"
  pcall(UI.refreshDetail)
  UI.detailTab = "tg"; pcall(UI.refreshDetail)
  UI.detailTab = "time"; pcall(UI.refreshDetail)
  opts.mode = 11; UI.detailTab = "act"; pcall(UI.refreshDetail)         -- Activity
  opts.mode = savedMode; UI.detailTab = "ab"; pcall(UI.refreshDetail)
  pcall(UI.mod, "shift")
  pcall(function()      -- the death log, the graph window and the live graph (windows.lua)
    UI.deathSet, UI.deathGuid, UI.deathIdx = R.curr, "warm-b", 1
    UI.refreshDeath(); UI.closeDeath()
    UI.graphSet, UI.graphGuid = R.curr, "warm-a"
    UI.refreshGraphWin(); UI.graphWin:Hide()
    R.liveOn = true
    UI.liveSet, UI.liveGuid, UI.liveC = R.curr, "warm-a", 1
    UI.refreshLive(); R.liveOn = false
    UI.refreshConfig()
  end)
  pcall(function()      -- the first hover of a row, a slice and the tooltip are cold code too
    UI.setHighlight(1); UI.setHighlight(0)
    local p = UI.pie
    local enter, leave = p:GetScript("OnSliceEnter"), p:GetScript("OnSliceLeave")
    if enter then enter(p, 1); enter(p, 8) end
    if leave then leave(p, 8) end
    GameTooltip:Hide()
  end)
  UI.closeDetail()
  R.listRecs({}, R.curr.list[1].cat[1], "ab")
  R.releaseSet(R.curr); R.releaseSet(R.overall)
  R.curr, R.overall, opts.merge, opts.mode = savedCurr, savedOverall, savedMerge, savedMode
  R.clearLogs(); R.clearDeadState(); R.ffSeen = false
  UI.dSel, UI.dSelT, UI.deathSet, UI.graphSet, UI.liveSet = nil, nil, nil, nil, nil
  units["warm-a"], units["warm-b"], units["warm-p"], units["warm-m"] = nil, nil, nil, nil
  R.resetHint()
  UI.refresh()
  R.dirty = true
end

-- UI component replacement (clients that have it): this addon's main window is the damage meter component. Older clients skip this.
if Charter and Charter.UI and Charter.UI.RegisterComponent then
  local comp = Charter.UI.RegisterComponent("damagemeter", { frame = UI.main, contract = 1 })
  if comp then comp:Ready() end
end
