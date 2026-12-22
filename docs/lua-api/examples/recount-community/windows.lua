-- Recount (Charter port): the smaller windows: the death log, the graph window, the live 10 second graph.
-- Built only from the public widget API, once at load (their first draw is also run in the load warm-up). Every window redraws in its own
-- OnUpdate callback only when something changed (flags set by ui.lua); text and graph writes are change-only, series tables are reused.

local R = Recount
local opts = R.opts
local UI = R.ui
local floor, max, min, abs = math.floor, math.max, math.min, math.abs
local GetTime = GetTime
local makeButton, shade, actorColor = UI.makeButton, UI.shade, UI.actorColor
local drawGraph, makeGraph = UI.drawGraph, UI.makeGraph
local GOLD, BG, BORDER, TITLE_BG = UI.GOLD, UI.BG, UI.BORDER, UI.TITLE_BG
local MODE_CAT, MODE_RATE = R.MODE_CAT, R.MODE_RATE
local BW = 14
local DEATH_N, DEATH_WINDOW = R.DEATH_N, R.DEATH_WINDOW
local COLS = UI.GRAPH_COLS

-- a movable window with a title bar (title text, close button); returns the frame, the title text and the title bar
local function makeWindow(name, w, h, x, y)
  local f = CreateFrame("Frame", name, UIParent)
  f:SetFrameStrata("HIGH")
  f:SetMovable(true)
  f:SetClampedToScreen(true)
  f:EnableMouse(true)
  f:SetSize(w, h)
  f:SetPoint("CENTER", UIParent, "CENTER", x, y)
  f:SetBackdrop({ edgeSize = 1 })
  f:SetBackdropColor(BG[1], BG[2], BG[3], 0.95)
  f:SetBackdropBorderColor(BORDER[1], BORDER[2], BORDER[3], BORDER[4])
  f:RegisterForDrag("LeftButton")
  f:SetScript("OnDragStart", function() f:StartMoving() end)
  f:SetScript("OnDragStop", function() f:StopMovingOrSizing() end)
  f:Hide()
  local bar = CreateFrame("Frame", nil, f)
  bar:SetPoint("TOPLEFT", f, "TOPLEFT", 1, -1)
  bar:SetPoint("TOPRIGHT", f, "TOPRIGHT", -1, -1)
  bar:SetHeight(17)
  bar:SetBackgroundColor(TITLE_BG[1], TITLE_BG[2], TITLE_BG[3], TITLE_BG[4])
  bar:EnableMouse(true)
  bar:RegisterForDrag("LeftButton")
  bar:SetScript("OnDragStart", function() f:StartMoving() end)
  bar:SetScript("OnDragStop", function() f:StopMovingOrSizing() end)
  local title = bar:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
  title:SetPoint("LEFT", bar, "LEFT", 6, 0)
  title:SetWidth(w - 80)
  title:SetJustifyH("LEFT")
  title:SetWordWrap(false)
  local close = makeButton(bar, "x", BW, 14, function() f:Hide() end, "Close", "Left-click: close this window.", "close")
  close:SetPoint("RIGHT", bar, "RIGHT", -1, 0)
  UI.setIconBase(close, { 1, 0.45, 0.4 })
  return f, title, bar, close
end

local function text(parent, justify, w, template)
  local fs = parent:CreateFontString(nil, "OVERLAY", template or "GameFontHighlightSmall")
  fs:SetJustifyH(justify or "LEFT"); fs:SetWordWrap(false)
  if w then fs:SetWidth(w) end
  return fs
end

-- the graphs of a player are charted for damage (modes 1, 5 and the others) or healing (2, 6)
local function graphCat(c) if c <= 4 then return c end return 1 end
local function graphColour(c)
  if c == 2 or c == 4 then return 0.35, 0.9, 0.45 end
  return 0.95, 0.55, 0.3
end

-- ------------------------------------------------------------------ death log
-- Clicking a row of the Deaths mode: the last DEATH_N actions before the death (at most DEATH_WINDOW seconds), oldest first, with the time relative to the
-- death, the signed amount, the source and the ability, and a health trace under it. The trace is the health sampled four times a second while the fight
-- ran; when there are no samples it is rebuilt from the damage and heals seen (and labelled so). Only damage and heals taken are logged: absorbs, buffs and
-- everything else the game does not send to this client are not in the log.
local D_W, D_ROW = 392, 12
local D_ROWS_Y = 52
local death, dTitle, dBar, dClose = makeWindow("RecountDeath", D_W, D_ROWS_Y + DEATH_N * D_ROW + 84, -150, 10)
UI.death = death
local dInfo = text(death, "LEFT", D_W - 12)
dInfo:SetPoint("TOPLEFT", death, "TOPLEFT", 6, -21)
local dHead = CreateFrame("Frame", nil, death)
dHead:SetPoint("TOPLEFT", death, "TOPLEFT", 4, -(D_ROWS_Y - 14))
dHead:SetSize(D_W - 8, 13)
local DCOL = { { "Time", 0, 46, "RIGHT" }, { "Amount", 52, 50, "RIGHT" }, { "Source", 112, 120, "LEFT" }, { "Ability", 236, 140, "LEFT" } }
for i = 1, #DCOL do
  local fs = text(dHead, DCOL[i][4], DCOL[i][3], "GameFontDisableSmall")
  fs:SetPoint("LEFT", dHead, "LEFT", DCOL[i][2], 0)
  fs:SetText(DCOL[i][1])
end
local deathRows = {}
for i = 1, DEATH_N do
  local row = CreateFrame("Frame", nil, death)
  row:SetPoint("TOPLEFT", death, "TOPLEFT", 4, -(D_ROWS_Y + (i - 1) * D_ROW))
  row:SetSize(D_W - 8, D_ROW - 1)
  row:SetBackgroundColor(0.1, 0.1, 0.1, i % 2 == 0 and 0.25 or 0.45)
  row.cols = {}
  for c = 1, #DCOL do
    local fs = text(row, DCOL[c][4], DCOL[c][3])
    fs:SetPoint("LEFT", row, "LEFT", DCOL[c][2], 0)
    shade(fs)
    row.cols[c] = fs
  end
  row:Hide()
  deathRows[i] = row
end
UI.deathRows = deathRows
local dGraph = makeGraph(death, "RecountDeathGraph", 7, 66)
dGraph.frame:SetPoint("BOTTOMLEFT", death, "BOTTOMLEFT", 4, 4)
dGraph.fixedPeak = 1
UI.deathGraph = dGraph
local dSeries = {}
for i = 1, COLS do dSeries[i] = 0 end
local dNote = text(death, "LEFT", D_W - 12, "GameFontDisableSmall")
dNote:SetPoint("BOTTOMLEFT", death, "BOTTOMLEFT", 6, 72)
UI.deathIdx = 1

local function rel(x)
  if x > -0.05 and x < 0.05 then return "0.0s" end
  return string.format("%.1fs", x)
end

-- the health trace into dSeries (COLS columns over the window ending at the death). Returns true when it is sampled health.
local est = {}
local function traceInto(rec)
  local t0 = rec.t - DEATH_WINDOW
  local bw = DEATH_WINDOW / COLS
  if rec.hn >= 2 then
    local k = 1
    for i = 1, COLS do
      local ti = t0 + (i - 0.5) * bw
      while k < rec.hn and rec.ht[k + 1] <= ti do k = k + 1 end
      dSeries[i] = rec.hf[k]
    end
    return true
  end
  -- estimated: health at the death is 0; walking back each damage adds to it and each heal takes from it
  local n = rec.n
  if n == 0 then for i = 1, COLS do dSeries[i] = 0 end return false end
  local after = 0
  local m = 0
  for k = n, 1, -1 do
    est[k] = after                                  -- health right after event k
    local before = after - rec.ea[k]
    if before < 0 then before = 0 end
    after = before
    if before > m then m = before end
  end
  est[0] = after                                    -- health before the first event
  if after > m then m = after end
  if m <= 0 then m = 1 end
  local k = 0
  for i = 1, COLS do
    local ti = t0 + (i - 0.5) * bw
    while k < n and rec.et[k + 1] <= ti do k = k + 1 end
    dSeries[i] = est[k] / m
  end
  return false
end

local function refreshDeath()
  local set, guid = UI.deathSet, UI.deathGuid
  local a = set and not set.dead and set.actors[guid]
  if not a then death:Hide() UI.deathSet = nil return end
  local deaths = a.deaths
  local nd = deaths and #deaths or 0
  local r, g, b = actorColor(a)
  dTitle:SetTextColor(r, g, b)
  if nd == 0 then
    dTitle:SetText(a.name .. " - Deaths (" .. UI.fightTitle(UI.fightSel or opts.fight) .. ")")
    dInfo:SetText("No death log in this set: the deaths of an earlier session or of a set that was cleared are not kept.")
    for i = 1, DEATH_N do deathRows[i]:Hide() end
    drawGraph(dGraph, nil, 1, 1, "No health trace")
    dNote:SetText("")
    return
  end
  if UI.deathIdx > nd then UI.deathIdx = nd elseif UI.deathIdx < 1 then UI.deathIdx = 1 end
  local rec = deaths[UI.deathIdx]
  dTitle:SetText(a.name .. " - Death " .. UI.deathIdx .. " of " .. nd .. " (" .. UI.fightTitle(UI.fightSel or opts.fight) .. ")")
  local info
  if rec.ab == R.UNKNOWN then info = "Killing blow: unknown (no damage in the last 5 seconds)"
  else info = "Killing blow: " .. R.abilityName(rec.ab) .. " from " .. rec.who end
  if info ~= UI.deathInfo then UI.deathInfo = info; dInfo:SetText(info) end
  for i = 1, DEATH_N do
    local row = deathRows[i]
    if i <= rec.n then
      local cs = row.cols
      local amt = rec.ea[i]
      local rl = rel(rec.et[i] - rec.t)
      if row.cT ~= rl then row.cT = rl; cs[1]:SetText(rl) end
      local at = (amt < 0 and "-" or "+") .. FormatNumber(floor(abs(amt)))
      if row.cA ~= at then row.cA = at; cs[2]:SetText(at) end
      local sign = amt < 0 and 1 or 2
      if row.cSign ~= sign then
        row.cSign = sign
        if sign == 1 then cs[2]:SetTextColor(1, 0.45, 0.4) else cs[2]:SetTextColor(0.5, 1, 0.55) end
      end
      if row.cS ~= rec.es[i] then row.cS = rec.es[i]; cs[3]:SetText(rec.es[i]) end
      if row.cB ~= rec.eb[i] then row.cB = rec.eb[i]; cs[4]:SetText(R.abilityName(rec.eb[i])) end
      row:Show()
    else
      row:Hide()
    end
  end
  local sampled = traceInto(rec)
  dGraph.fixedPeak = 1
  drawGraph(dGraph, dSeries, COLS, DEATH_WINDOW / COLS, sampled and "Health (sampled, 15 s before the death)" or "Health, estimated from the events seen (no samples)", 0.55, 0.85, 0.45, true)
  local note = rec.n == 0 and "No damage or healing was seen on this player before the death." or ("Last " .. rec.n .. " actions within " .. DEATH_WINDOW .. " s. Only damage and healing taken are logged.")
  if note ~= UI.deathNote then UI.deathNote = note; dNote:SetText(note) end
end
UI.refreshDeath = refreshDeath

local function deathStep(delta)
  UI.deathIdx = UI.deathIdx + delta
  UI.deathDirty = true
end
local dNext = makeButton(dBar, ">", BW, 14, function() deathStep(1) end, "Newer death", "Left-click: the next death of this player in this set.", "right")
dNext:SetPoint("RIGHT", dClose, "LEFT", -1, 0)
local dPrev = makeButton(dBar, "<", BW, 14, function() deathStep(-1) end, "Earlier death", "Left-click: the previous death of this player in this set.", "left")
dPrev:SetPoint("RIGHT", dNext, "LEFT", -1, 0)
local dKill = makeButton(dBar, "K", BW, 14, function() if UI.deathSet then UI.openDetail(UI.deathSet, UI.deathGuid) end end, "Killers", { "Left-click: open the breakdown of who killed this player and with what, over all his deaths." }, "skull")
dKill:SetPoint("RIGHT", dPrev, "LEFT", -1, 0)
UI.deathButtons = { prev = dPrev, next = dNext, close = dClose, killers = dKill }
dClose:SetScript("OnClick", function() UI.closeDeath() end)

function UI.openDeath(set, guid)
  UI.deathSet, UI.deathGuid = set, guid
  local a = set and set.actors[guid]
  UI.deathIdx = a and a.deaths and #a.deaths or 1
  UI.deathInfo, UI.deathNote = nil, nil
  death:Show()
  UI.deathDirty = true
end
function UI.closeDeath()
  UI.deathSet, UI.deathGuid = nil, nil
  death:Hide()
end
death:SetScript("OnUpdate", function() if UI.deathDirty then UI.deathDirty = false; refreshDeath() end end)
death:SetUpdateRate(0.1)

-- ------------------------------------------------------------------ graph window (Shift-click a row)
local G_W = COLS * 8 + 8 + 12
local gwin, gTitle = makeWindow("RecountGraphWindow", G_W, 17 + 8 + 110 + 6 + 14 + 6, 130, -120)
UI.graphWin = gwin
local gGraph = makeGraph(gwin, "RecountGraphWindowPlot", 8, 110)
gGraph.frame:SetPoint("TOPLEFT", gwin, "TOPLEFT", 6, -24)
UI.graphPlot = gGraph
local gNote = text(gwin, "LEFT", G_W - 12, "GameFontDisableSmall")
gNote:SetPoint("BOTTOMLEFT", gwin, "BOTTOMLEFT", 6, 6)

local function refreshGraphWin()
  local set, guid = UI.graphSet, UI.graphGuid
  local a = set and not set.dead and set.actors[guid]
  if not a then gwin:Hide() UI.graphSet = nil return end
  local c = graphCat(MODE_CAT[opts.mode])
  local r, g, b = graphColour(c)
  local title = a.name .. " - " .. R.MODE_NAMES[c] .. " per second (" .. UI.fightTitle(UI.fightSel or opts.fight) .. ")"
  if title ~= UI.graphTitle then UI.graphTitle = title; gTitle:SetText(title) end
  local cr, cg, cb = actorColor(a)
  gTitle:SetTextColor(cr, cg, cb)
  local note
  if set.gs and a.gs then
    drawGraph(gGraph, a.gs[c], set.gmax, set.gbw, a.name, r, g, b)
    note = "Amount per second over the fight, " .. (set.gbw > 1 and ("every " .. set.gbw .. " s (the fight outgrew one second slots)") or "one second slots") .. ". Alt-click compare is not available."
  elseif set.gs then
    drawGraph(gGraph, nil, 1, 1, "No graph for this player (only the first " .. R.MAX_SERIES .. " are charted)")
    note = ""
  else
    drawGraph(gGraph, nil, 1, 1, "No graph for the Overall set: choose a fight")
    note = ""
  end
  if note ~= UI.graphNote then UI.graphNote = note; gNote:SetText(note) end
end
UI.refreshGraphWin = refreshGraphWin

function UI.openGraph(set, guid)
  UI.graphSet, UI.graphGuid = set, guid
  UI.graphTitle, UI.graphNote = nil, nil
  gwin:Show()
  UI.graphDirty = true
end
gwin:SetScript("OnUpdate", function()
  if UI.graphDirty then UI.graphDirty = false; refreshGraphWin() end
end)
gwin:SetUpdateRate(0.25)
gwin:SetScript("OnHide", function() UI.graphSet = nil end)

-- ------------------------------------------------------------------ live graph (Ctrl-click a row of a rate mode)
-- The last ten complete seconds of the player's damage (DPS mode) or healing (HPS mode) per second. The host feeds a ring of one-second slots
-- (R.liveOn) only while this window is open; it is filled from the fight's own series when it opens, when those are one second wide.
local LIVE_COLS = 40
local lwin, lTitle = makeWindow("RecountLiveGraph", COLS * 6 + 8 + 12, 17 + 6 + 70 + 6, 150, 160)
UI.liveWin = lwin
local lGraph = makeGraph(lwin, "RecountLivePlot", 6, 70)
lGraph.frame:SetPoint("TOPLEFT", lwin, "TOPLEFT", 6, -24)
UI.livePlot = lGraph
local lSeries = {}
for i = 1, COLS do lSeries[i] = 0 end

local function refreshLive()
  local set, guid = UI.liveSet, UI.liveGuid
  local a = set and not set.dead and set.actors[guid]
  if not a then lwin:Hide() return end
  local c = UI.liveC
  local r, g, b = graphColour(c)
  local cr, cg, cb = actorColor(a)
  local title = a.name .. " - " .. (c == 1 and "DPS" or "HPS") .. ", last 10 s"
  if title ~= UI.liveTitle then UI.liveTitle = title; lTitle:SetText(title) end
  lTitle:SetTextColor(cr, cg, cb)
  if set ~= R.curr then
    drawGraph(lGraph, nil, 1, 1, "Only the running fight can be watched live")
    return
  end
  local cat = a.cat[c]
  local ls, lv = cat.ls, cat.lv
  local now = floor(GetTime())
  local n = R.LIVE_N
  for k = 1, 10 do
    local sec = now - 11 + k                    -- the last ten complete seconds
    local slot = sec % n + 1
    local v = ls[slot] == sec and lv[slot] or 0
    local base = (k - 1) * 4
    for j = 1, 4 do lSeries[base + j] = v * 0.25 end
  end
  drawGraph(lGraph, lSeries, LIVE_COLS, 0.25, a.name .. "  " .. (c == 1 and "DPS" or "HPS"), r, g, b)
end
UI.refreshLive = refreshLive

function UI.openLive(set, guid)
  local mode = opts.mode
  UI.liveSet, UI.liveGuid, UI.liveC = set, guid, MODE_CAT[mode] <= 2 and MODE_CAT[mode] or 1
  UI.liveTitle = nil
  local a = set and set.actors[guid]
  -- fill the ring from the fight's one second series (a fight outgrown them: spread over the wider slots)
  if a and set == R.curr and set.gs and a.gs then
    local cat = a.cat[UI.liveC]
    local ser, bw = a.gs[UI.liveC], set.gbw
    local now = floor(GetTime())
    for sec = now - 11, now do
      local idx = floor((sec - set.start) / bw) + 1
      if idx >= 1 and idx <= R.GRAPH_BUCKETS then
        local slot = sec % R.LIVE_N + 1
        cat.ls[slot] = sec; cat.lv[slot] = ser[idx] / bw
      end
    end
  end
  R.liveOn = true
  lwin:Show()
  UI.liveDirty = true
end
lwin:SetScript("OnUpdate", function() refreshLive() end)
lwin:SetUpdateRate(0.25)
lwin:SetScript("OnHide", function() R.liveOn = false; UI.liveSet = nil end)

-- ------------------------------------------------------------------ reset question
do
-- The Reset button asks first (Yes / No); Alt-click on the button resets at once. The wording is our own.
local cwin, cTitle = makeWindow("RecountConfirm", 250, 70, 0, 40)
UI.confirmWin = cwin
cTitle:SetText("Reset Data")
cTitle:SetTextColor(GOLD[1], GOLD[2], GOLD[3])
local cMsg = text(cwin, "LEFT", 234)
cMsg:SetPoint("TOPLEFT", cwin, "TOPLEFT", 8, -24)
cMsg:SetText("Clear all fights and the Overall data?")
local cYes = makeButton(cwin, "Yes", 70, 14, function() cwin:Hide(); UI.resetNow() end, "Yes",
  { "Left-click: clear every fight and the Overall data.", "Alt-click on the Reset button skips this question." })
cYes:SetPoint("BOTTOMLEFT", cwin, "BOTTOMLEFT", 38, 8)
local cNo = makeButton(cwin, "No", 70, 14, function() cwin:Hide() end, "No", "Left-click: keep the data and close this question.")
cNo:SetPoint("BOTTOMRIGHT", cwin, "BOTTOMRIGHT", -38, 8)
UI.confirmButtons = { yes = cYes, no = cNo }
cwin:SetScript("OnHide", function() GameTooltip:Hide() end)
function UI.openConfirm() UI.hideMenus(); cwin:Show() end

end

do
-- ------------------------------------------------------------------ configuration window
-- Recount's configuration is a tabbed window. Ours has the options this client can implement, under General, Appearance and Data.
-- A row is a switch (On / Off) or a stepper (- value +). The page is a table of descriptions; the rows are pooled and rewritten only when shown or changed.
local K_W, K_ROWS = 300, 7
local kwin, kTitle, kBar = makeWindow("RecountConfig", K_W, 34 + K_ROWS * 20 + 26, 0, 20)
UI.configWin = kwin
kTitle:SetText("Recount Configuration")
kTitle:SetTextColor(GOLD[1], GOLD[2], GOLD[3])

local function applyLayout() UI.applyLayout() end
local function stepper(key, lo, hi, step, fmt)
  return { kind = "step", key = key, lo = lo, hi = hi, step = step, fmt = fmt, apply = applyLayout }
end
local PAGES = {
  { name = "General", tip = "Window behaviour: lock, total bar, activity graph.", rows = {
    { label = "Lock Window", kind = "switch", get = function() return opts.locked end, set = function(v) UI.setLocked(v) end,
      tip = "A locked window can be neither moved nor resized. Same as /recount lock." },
    { label = "Show Total Bar", kind = "switch", get = function() return opts.totalBar end, set = function(v) opts.totalBar = v; UI.applyLayout() end,
      tip = "A pinned first row with the group total of the selected mode." },
    { label = "Activity Graph", kind = "switch", get = function() return opts.graph end, set = function(v) UI.setGraph(v) end,
      tip = "A line graph under the window: damage or healing per second over the fight." },
    { label = "Damage + Healing Columns", kind = "switch", get = function() return opts.columns end, set = function(v) opts.columns = v; UI.applyLayout() end,
      tip = "Our addition: damage and healing side by side in every row (needs a window 300 wide or more)." },
  } },
  { name = "Appearance", tip = "Size and look of the window.", rows = {
    { label = "Rows", kind = "step", key = "rows", lo = 3, hi = 30, step = 1, apply = applyLayout, tip = "How many bars fit in the window (you can also drag the corner grip)." },
    { label = "Bar Height", kind = "step", key = "barH", lo = 10, hi = 32, step = 1, apply = applyLayout, tip = "The height of each bar in pixels." },
    { label = "Window Width", kind = "step", key = "width", lo = 250, hi = 600, step = 10, apply = applyLayout, tip = "The width of the window in pixels." },
    { label = "Show Total", kind = "switch", get = function() return opts.showTotal end, set = function(v) opts.showTotal = v; UI.valueOpt("showTotal") end,
      tip = "Show each player's total (damage or healing done) in the rows, as 12.3k." },
    { label = "Show Per Second", kind = "switch", get = function() return opts.showRate end, set = function(v) opts.showRate = v; UI.valueOpt("showRate") end,
      tip = "Show DPS / HPS (per second) in the rows, as 410/s. Active time or fight time: see Data." },
    { label = "Show Percent", kind = "switch", get = function() return opts.showPercent end, set = function(v) opts.showPercent = v; UI.valueOpt("showPercent") end,
      tip = "Show each player's share of the group in the rows, as 45%. A narrow window drops it first, then the per second value." },
    { label = "Scale", kind = "step", key = "scale", lo = 0.5, hi = 2, step = 0.1, apply = applyLayout, fmt = "%.1f", tip = "Scales the whole window (0.5 to 2)." },
  } },
  { name = "Data", tip = "What is recorded and how it is counted.", rows = {
    { label = "Merge Pets w/ Owners", kind = "switch", get = function() return opts.merge end, set = function(v) opts.merge = v; UI.flash("Pets " .. (v and "fold in" or "separate") .. " (new events)") end,
      tip = "A pet's damage and healing count for its owner (on) or the pet gets its own bar (off). Applies to new events." },
    { label = "Per Second: Active Time", kind = "switch", get = function() return opts.activeTime end, set = function(v) opts.activeTime = v; R.dirty = true end,
      tip = "DPS and HPS divide by the seconds the player acted (on, as Recount does) or by the fight length (off)." },
  } },
}
local kPage = 1
local kTabs, kRows = {}, {}
local K_TOP = 24

local function stepValue(d)
  local v = opts[d.key]
  if d.step < 1 then v = floor(v * 10 + 0.5) / 10 end
  return v
end
local function refreshConfig()
  local page = PAGES[kPage]
  for i = 1, K_ROWS do
    local r, d = kRows[i], page.rows[i]
    if not d then
      if r.shown then r.shown = false; r.frame:Hide() end
    else
      if not r.shown then r.shown = true; r.frame:Show() end
      if r.d ~= d then
        r.d = d
        r.label:SetText(d.label)
        r.sw.tipTitle, r.sw.tipLines = d.label, d.tip
        r.minus.tipTitle, r.minus.tipLines = d.label .. ": less", d.tip
        r.plus.tipTitle, r.plus.tipLines = d.label .. ": more", d.tip
        if d.kind == "switch" then r.sw:Show(); r.minus:Hide(); r.plus:Hide(); r.val:Hide()
        else r.sw:Hide(); r.minus:Show(); r.plus:Show(); r.val:Show() end
      end
      if d.kind == "switch" then
        local on = d.get() and true or false
        if r.on ~= on then
          r.on = on
          r.sw.label:SetText(on and "On" or "Off")
          if on then r.sw.label:SetTextColor(0.5, 1, 0.5) else r.sw.label:SetTextColor(0.75, 0.75, 0.75) end
        end
      else
        local txt = string.format(d.fmt or "%d", stepValue(d))
        if r.txt ~= txt then r.txt = txt; r.val:SetText(txt) end
      end
    end
  end
  for i = 1, #kTabs do
    local t = kTabs[i]
    local sel = i == kPage
    if t.sel ~= sel then
      t.sel = sel
      if sel then t:SetBackgroundColor(0.32, 0.30, 0.18, 0.95); t.label:SetTextColor(GOLD[1], GOLD[2], GOLD[3])
      else t:SetBackgroundColor(0.2, 0.2, 0.2, 0.85); t.label:SetTextColor(0.8, 0.8, 0.8) end
    end
  end
end
UI.refreshConfig = refreshConfig

for i = 1, #PAGES do
  local t = makeButton(kwin, PAGES[i].name, 86, 14, function() kPage = i; refreshConfig() end, PAGES[i].name, { "Left-click: show this tab.", PAGES[i].tip })
  t:SetPoint("TOPLEFT", kwin, "TOPLEFT", 8 + (i - 1) * 90, -K_TOP)
  kTabs[i] = t
end
for i = 1, K_ROWS do
  local f = CreateFrame("Frame", nil, kwin)
  f:SetSize(K_W - 12, 18)
  f:SetPoint("TOPLEFT", kwin, "TOPLEFT", 6, -(K_TOP + 20 + (i - 1) * 20))
  local r = { frame = f, shown = true }
  r.label = text(f, "LEFT", 168)
  r.label:SetPoint("LEFT", f, "LEFT", 2, 0)
  local function stepBy(dir)
    local d = r.d
    if not d then return end
    local v = opts[d.key] + dir * d.step
    if d.step < 1 then v = floor(v * 10 + 0.5) / 10 end
    opts[d.key] = min(d.hi, max(d.lo, v))
    if d.apply then d.apply() end
    refreshConfig()
  end
  r.sw = makeButton(f, "Off", 44, 14, function()
    local d = r.d
    if d then d.set(not d.get()); refreshConfig() end
  end, "", "")
  r.sw:SetPoint("RIGHT", f, "RIGHT", -2, 0)
  r.plus = makeButton(f, "+", 16, 14, function() stepBy(1) end, "", "", "plus")
  r.plus:SetPoint("RIGHT", f, "RIGHT", -2, 0)
  r.val = text(f, "CENTER", 40)
  r.val:SetPoint("RIGHT", f, "RIGHT", -20, 0)
  r.minus = makeButton(f, "-", 16, 14, function() stepBy(-1) end, "", "", "minus")
  r.minus:SetPoint("RIGHT", f, "RIGHT", -62, 0)
  kRows[i] = r
end
local kNote = text(kwin, "LEFT", K_W - 16, "GameFontDisableSmall")
kNote:SetPoint("BOTTOMLEFT", kwin, "BOTTOMLEFT", 8, 8)
kNote:SetText("Right-click the Configure button for the quick list.")
kwin:SetScript("OnHide", function() GameTooltip:Hide() end)
function UI.openConfig()
  UI.hideMenus()
  refreshConfig()
  kwin:Show()
end

end

-- ------------------------------------------------------------------ hooks used by ui.lua
-- called from every main window redraw: the open windows follow the data
function UI.followData()
  if UI.deathSet then UI.deathDirty = true end
  if UI.graphSet then UI.graphDirty = true end
  if UI.configWin:IsShown() then UI.refreshConfig() end
end
function UI.hideAux()
  death:Hide(); gwin:Hide(); lwin:Hide(); UI.confirmWin:Hide(); UI.configWin:Hide()
end
