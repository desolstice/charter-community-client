-- Recount (Charter port): windows, restyled after the classic Recount look. Built only from the public widget API (solid colours, no art files).
-- Performance rules: the window is redrawn only when R.dirty is set (data changed or the user clicked something) and at most 4 times a second
-- (OnUpdate with SetUpdateRate(0.25)); rows, menu items and graph columns are pooled and created once; text/colour/bar writes happen only when
-- the value changed.
--
-- Look: dark translucent window with a slim grey border; a title bar with the mode and fight ("Damage Done - Current Fight") and small flat
-- buttons (mode, fight, reset, graph, config, lock, close); thin bars with a rank number and name on the left and "total (per second,
-- percent%)" on the right; click the title for the mode menu; the config button opens a small settings menu; the wheel scrolls; a click on a bar
-- opens the detail window (share strip over the ability list); the activity graph is a movable line-graph window.
-- Bar colours: a known class uses the class colour; a player of unknown class is blue-grey; a pet or non-player group unit is olive green.

local R = Recount
local opts = R.opts
local floor, max, min = math.floor, math.max, math.min
local GetTime = GetTime

local UI = {}
R.ui = UI

local TITLE_ROW, HB = 16, 22                      -- header: the title row (16) with the icon row under it (22 px buttons wearing 20 px icons = the 10 x 10 art at 2x, crisp)
local TITLE_H, FOOT_H, HINT_H, HEAD_H = TITLE_ROW + HB + 2, 13, 12, 11   -- the window width is opts.width (resizable), the height follows opts.rows
local TOP = TITLE_H + 2 + HEAD_H                     -- y of the first row below the top edge (title bar, column header strip); the Total bar pushes the list down one row
local function topY() return TOP + (opts.totalBar and opts.barH or 0) end
local MAXROWS = 30
local DETAIL_ROWS = 10
local DETAIL_W = 440
local GRAPH_COLS, GRAPH_H = 48, 60              -- activity line graph: 48 columns
local MODE_CAT, MODE_RATE, NMODES = R.MODE_CAT, R.MODE_RATE, R.NMODES
local BG = { 0.05, 0.05, 0.05, 0.78 }
local BORDER = { 0.42, 0.42, 0.42, 1 }
local TITLE_BG = { 0.13, 0.13, 0.13, 0.95 }
local GOLD = { 1, 0.82, 0.2 }
local MODE_TITLES = { "Damage Done", "Healing Done", "Damage Taken", "Healing Received", "DPS", "HPS", "Absorbs", "Interrupts", "Deaths", "Interrupted", "Activity", "Friendly Fire" }
local CAT_KIND = R.CAT_KIND
local PALETTE = {                               -- detail window: one colour per rank, shared by the share strip and the bars
  { 0.89, 0.45, 0.20 }, { 0.35, 0.65, 0.90 }, { 0.55, 0.80, 0.35 }, { 0.90, 0.75, 0.25 },
  { 0.70, 0.45, 0.85 }, { 0.35, 0.80, 0.75 }, { 0.90, 0.45, 0.55 }, { 0.55, 0.55, 0.58 },
}
UI.MODE_TITLES = MODE_TITLES
UI.PALETTE = PALETTE

local COL1_W, COL2_W, COLS_MIN_W = 113, 113, 300   -- at-a-glance columns: damage, healing (widths follow the window width, see applyGeom); below COLS_MIN_W wide the window shows the selected value only
local LEFT_MIN, CHAR_W = 84, 5.5                   -- the name column keeps at least LEFT_MIN pixels; CHAR_W: pixels per character of the small font (decides how much of a value fits)
local colFit, rightFit = 20, 28                    -- characters that fit a column / the single value column
local DMG_COLOR, HEAL_COLOR, DIM_COLOR = { 1, 0.86, 0.6 }, { 0.68, 1, 0.74 }, { 0.62, 0.62, 0.62 }
UI.scroll = 0                  -- rows scrolled off the top
UI.hover = nil                 -- the row under the pointer (for the tooltip)
UI.flashText, UI.flashUntil = nil, 0
UI.movedAt = 0                 -- GetTime() when a drag last started: a click right after a drag is not a click

-- the fight as the title bar names it
-- Named after the first enemy of the fight when it is known ("Current Fight - Grey Wolf", "Last Fight #2 - Grey Wolf"). The string is cached:
-- it is rebuilt only when the selection, the fight, its enemy, the position in the history, the live state or the width class changed.
local ftSel, ftSet, ftName, ftShort, ftN, ftLive, ftVal
local function fightTitle(sel)
  local short = opts.width < 300      -- a narrow window drops the word "Fight" so the title does not run into the buttons
  if sel == "overall" then return short and "Overall" or "Overall Data" end
  local live = R.currentLive()
  local set = R.getSet(sel)
  if set == R.overall then set = nil end
  local n = nil
  if sel ~= "current" and set then n = R.historyIndex(set) end
  local name = set and set.ename
  if ftVal and ftSel == sel and ftSet == set and ftName == name and ftShort == short and ftN == n and ftLive == live then return ftVal end
  local base
  if sel == "current" then base = short and "Current" or (live and "Current Fight" or "Current Fight (ended)")
  elseif n then base = (short and "Fight #" or "Last Fight #") .. n
  else base = short and "Last" or "Last Fight" end
  ftSel, ftSet, ftName, ftShort, ftN, ftLive = sel, set, name, short, n, live
  ftVal = name and (base .. " - " .. name) or base
  return ftVal
end
UI.fightTitle = fightTitle

-- bar colour of an actor (class colour; otherwise by kind)
-- a soft black shadow under bar text (clients without the style API draw plain text)
-- One value cell: the total, the per second rate and the share, as the options (opts.showTotal / showRate / showPercent) allow:
-- "12.3k (410/s, 45%)". The rate modes (DPS, HPS) lead with the rate: "410/s (12.3k, 45%)". When the cell is too narrow (`fit` characters) the
-- percent goes first, then everything but the leading value. `pct` nil: no share (the Total bar). Strings are built only when a value changed.
local vFirst, vRest
local function vAdd(str)
  if vFirst == nil then vFirst = str elseif vRest == nil then vRest = str else vRest = vRest .. ", " .. str end
end
local function composeValue(tot, rate, pct, byRate, level)
  vFirst, vRest = nil, nil
  local sT = opts.showTotal and AbbreviateNumber(tot) or nil
  local sR = opts.showRate and (AbbreviateNumber(rate) .. "/s") or nil
  local sP = (opts.showPercent and pct ~= nil) and (pct .. "%") or nil
  if byRate then
    if sR then vAdd(sR) end
    if sT and level >= 2 then vAdd(sT) end
  else
    if sT then vAdd(sT) end
    if sR and (level >= 2 or vFirst == nil) then vAdd(sR) end
  end
  if sP and (level >= 3 or vFirst == nil) then vAdd(sP) end
  if vFirst == nil then vAdd(AbbreviateNumber(tot)) end
  if vRest then return vFirst .. " (" .. vRest .. ")" end
  return vFirst
end
local function valueText(tot, rate, pct, byRate, fit)
  local s = composeValue(tot, rate, pct, byRate, 3)
  if #s <= fit then return s end
  s = composeValue(tot, rate, pct, byRate, 2)
  if #s <= fit then return s end
  return composeValue(tot, rate, pct, byRate, 1)
end
UI.valueText = valueText

local function shade(fs)
  if fs.SetShadowColor then fs:SetShadowColor(0, 0, 0, 0.9); fs:SetShadowOffset(1, -1) end
end

local function actorColor(a)
  if a.class and RAID_CLASS_COLORS and RAID_CLASS_COLORS[a.class] then return R.classColor(a.class) end
  if a.player then return 0.50, 0.60, 0.80 end
  return 0.60, 0.75, 0.40
end

-- ------------------------------------------------------------------ small widgets
-- Icons: our own pixel artwork, made by the host from the names below (frame:SetSkin("icon:NAME"), capability ui.style): a child frame wears the icon and its
-- backdrop colour tints it (normal, hover, pressed). A client without the icon skins keeps the text label.
local ICON_COL, ICON_HOT, ICON_DOWN = { 0.82, 0.82, 0.82 }, { 1, 0.9, 0.45 }, { 0.6, 0.6, 0.6 }
UI.clickables = {}          -- every interactive widget of the addon: the tests check that each shows a tooltip

local function tintIcon(b, c)
  if b.cTint == c then return end
  b.cTint = c
  b.ic:SetBackdropColor(c[1], c[2], c[3], 1)
end

local function buildIcon(b, name, w, h)
  local ic = CreateFrame("Frame", nil, b)
  ic:SetSize(10, 10)
  ic:SetPoint("CENTER", b, "CENTER", 0, 0)
  local ok, r = pcall(ic.SetSkin, ic, "icon:" .. name)
  if not ok or r == false then ic:Hide() return false end
  ic:SetBackdropColor(ICON_COL[1], ICON_COL[2], ICON_COL[3], 1)
  b.ic = ic
  b.cTint = ICON_COL
  return true
end

-- a hover card line does not wrap by itself: long text is cut into lines of at most 52 characters at word borders
local function addWrapped(text, r, g, b)
  local line = ""
  for word in text:gmatch("%S+") do
    if line ~= "" and #line + #word + 1 > 52 then GameTooltip:AddLine(line, r, g, b); line = word
    elseif line == "" then line = word
    else line = line .. " " .. word end
  end
  if line ~= "" then GameTooltip:AddLine(line, r, g, b) end
end
UI.addWrapped = addWrapped

-- the hover card of a button: a title and the lines (what a click does, what the click variants do)
local function showButtonTip(self)
  local t = self.tipTitle
  if not t then return end
  GameTooltip:SetOwner(self, self.tipAnchor or "ANCHOR_BOTTOM")
  GameTooltip:SetText(t, GOLD[1], GOLD[2], GOLD[3])
  local l = self.tipLines
  if type(l) == "table" then
    for i = 1, #l do addWrapped(l[i], 0.85, 0.85, 0.85) end
  elseif l then
    addWrapped(l, 0.85, 0.85, 0.85)
  end
  GameTooltip:Show()
end
UI.showButtonTip = showButtonTip

-- label: text of a text button; icon: the name of a pixel icon (then the label stays hidden, kept only as a carrier of the old text state)
local function makeButton(parent, label, w, h, onClick, tipTitle, tipText, icon)
  local b = CreateFrame("Button", nil, parent)
  b:SetSize(w, h)
  b:SetBackgroundColor(0.2, 0.2, 0.2, 0.85)
  local fs = b:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
  fs:SetPoint("CENTER", b, "CENTER", 0, 0)
  fs:SetText(label)
  b.label = fs
  b.tipTitle, b.tipLines = tipTitle, tipText
  if icon and buildIcon(b, icon, w, h) then fs:Hide(); b.px = true end
  b:SetScript("OnClick", onClick)
  b:SetScript("OnEnter", function(self)
    self:SetBackgroundColor(0.38, 0.38, 0.38, 0.95)
    if self.px then tintIcon(self, ICON_HOT) end
    showButtonTip(self)
  end)
  b:SetScript("OnLeave", function(self)
    self:SetBackgroundColor(0.2, 0.2, 0.2, 0.85)
    if self.px then tintIcon(self, self.baseTint or ICON_COL) end
    GameTooltip:Hide()
  end)
  b:SetScript("OnMouseDown", function(self)
    self:SetBackgroundColor(0.1, 0.1, 0.1, 1)
    if self.px then tintIcon(self, ICON_DOWN) end
  end)
  b:SetScript("OnMouseUp", function(self)
    self:SetBackgroundColor(0.38, 0.38, 0.38, 0.95)
    if self.px then tintIcon(self, ICON_HOT) end
  end)
  UI.clickables[#UI.clickables + 1] = b
  return b
end
-- a base colour for an icon button (the close button is red, the armed reset button too)
local function setIconBase(b, c) b.baseTint = c; if b.px then tintIcon(b, c) end end
UI.setIconBase = setIconBase

local function flash(text)
  UI.flashText = text
  UI.flashUntil = GetTime() + 3
  R.dirty = true
end
UI.flash = flash

-- modifier keys (capability input.read, toc line X-Capabilities): "shift", "alt" or "ctrl". An older client or a revoked capability reads as "not held".
local function mod(which)
  local ci = C_Input
  if not ci then return false end
  if which == "shift" then return ci.IsShiftKeyDown() == true end
  if which == "alt" then return ci.IsAltKeyDown() == true end
  return ci.IsControlKeyDown() == true
end
UI.mod = mod
UI.makeButton, UI.shade, UI.actorColor = makeButton, shade, actorColor
UI.GOLD, UI.BG, UI.BORDER, UI.TITLE_BG = GOLD, BG, BORDER, TITLE_BG

-- ------------------------------------------------------------------ main window
local main = CreateFrame("Frame", "RecountMain", UIParent)
UI.main = main
main:SetFrameStrata("MEDIUM")
main:SetMovable(true)
main:SetClampedToScreen(true)
main:EnableMouse(true)
main:EnableMouseWheel(true)
main:SetBackdrop({ edgeSize = 1 })
main:SetBackdropColor(BG[1], BG[2], BG[3], BG[4])
main:SetBackdropBorderColor(BORDER[1], BORDER[2], BORDER[3], BORDER[4])
main:SetScale(opts.scale)
if type(opts.x) == "number" and type(opts.y) == "number" then
  main:SetPoint("BOTTOMLEFT", UIParent, "BOTTOMLEFT", opts.x, opts.y)
else
  main:SetPoint("BOTTOMRIGHT", UIParent, "BOTTOMRIGHT", -24, 190)
end

local function savePosition()
  local x, y = main:GetLeft(), main:GetBottom()
  if x and y then opts.x = floor(x + 0.5); opts.y = floor(y + 0.5) end
end

local function startDrag(self)
  if opts.locked then return end
  UI.movedAt = GetTime()
  main:StartMoving()
end
local function stopDrag(self)
  main:StopMovingOrSizing()
  savePosition()
end
local function wheel(self, delta)
  if mod("alt") then UI.cycleMode(delta > 0 and -1 or 1) return end      -- Alt + wheel anywhere over the window pages the modes (plain wheel scrolls the list)
  UI.scroll = UI.scroll - delta
  R.dirty = true
end
local function dragHooks(f)
  f:RegisterForDrag("LeftButton")
  f:SetScript("OnDragStart", startDrag)
  f:SetScript("OnDragStop", stopDrag)
  f:SetScript("OnMouseWheel", wheel)
end
dragHooks(main)

-- title bar (a button: a click on it opens the mode menu; dragging it moves the window)
local titleBar = CreateFrame("Button", nil, main)
titleBar:SetPoint("TOPLEFT", main, "TOPLEFT", 1, -1)
titleBar:SetPoint("TOPRIGHT", main, "TOPRIGHT", -1, -1)
titleBar:SetHeight(TITLE_H)
titleBar:SetBackgroundColor(TITLE_BG[1], TITLE_BG[2], TITLE_BG[3], TITLE_BG[4])
titleBar:EnableMouse(true)
dragHooks(titleBar)
local titleText = titleBar:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
titleText:SetPoint("LEFT", titleBar, "TOPLEFT", 6, -(TITLE_ROW / 2 + 1))
titleText:SetWidth(opts.width - 16)
titleText:SetJustifyH("LEFT")
titleText:SetWordWrap(false)
UI.titleText = titleText
UI.titleBar = titleBar

-- rows (pooled; only opts.rows are shown)
UI.rows = {}
local function showTip(row)
  local set, mode = UI.set, opts.mode
  local a = set and row.guid and set.actors[row.guid]
  if not a then GameTooltip:Hide() return end
  local c = MODE_CAT[mode]
  local cat = a.cat[c]
  local kind = CAT_KIND[c]
  GameTooltip:SetOwner(row, "ANCHOR_LEFT")
  local r, g, b = actorColor(a)
  GameTooltip:SetText(a.name, r, g, b)
  if kind == "time" then
    local dur = R.setDuration(set)
    GameTooltip:AddDoubleLine("Active", R.clock(cat.total) .. " of " .. R.clock(dur) .. "  (" .. R.percent(cat.total, dur) .. "%)", GOLD[1], GOLD[2], GOLD[3], 1, 1, 1)
    GameTooltip:AddDoubleLine("Attacking", R.clock(a.cat[1].active), 0.8, 0.8, 0.8, 1, 1, 1)
    GameTooltip:AddDoubleLine("Healing", R.clock(a.cat[2].active), 0.8, 0.8, 0.8, 1, 1, 1)
  else
    GameTooltip:AddDoubleLine(R.MODE_NAMES[mode], FormatNumber(floor(cat.total)) .. "  (" .. R.percent(cat.total, set.tot[c]) .. "%)", GOLD[1], GOLD[2], GOLD[3], 1, 1, 1)
    if kind == "dmg" or kind == "heal" then
      GameTooltip:AddDoubleLine(kind == "heal" and "HPS" or "DPS", AbbreviateNumber(R.rate(set, cat)) .. "/s", 0.8, 0.8, 0.8, 1, 1, 1)
      if opts.activeTime then
        GameTooltip:AddDoubleLine("Active time", R.clock(cat.active) .. " of " .. R.clock(R.setDuration(set)), 0.8, 0.8, 0.8, 1, 1, 1)
      else
        GameTooltip:AddDoubleLine("Fight time", R.clock(R.setDuration(set)), 0.8, 0.8, 0.8, 1, 1, 1)
      end
      addWrapped("Rows read: total (per second, share of the group). The per second value divides by " .. (opts.activeTime and "the seconds this player acted" or "the whole fight") .. "; change it in Configure.", 0.6, 0.6, 0.6)
      if cat.hits > 0 then
        GameTooltip:AddDoubleLine("Hits / crit", cat.hits .. " / " .. R.percent(cat.crits, cat.hits) .. "%", 0.8, 0.8, 0.8, 1, 1, 1)
      end
    end
    local n = R.listRecs(UI.tipList, cat, "ab")
    if n > 0 and UI.tipList[1].total > 0 then GameTooltip:AddLine("Top abilities", GOLD[1], GOLD[2], GOLD[3]) end
    for i = 1, min(n, 3) do
      local rec = UI.tipList[i]
      if rec.total > 0 then
        GameTooltip:AddDoubleLine(R.abilityName(rec.key), AbbreviateNumber(rec.total) .. " " .. R.percent(rec.total, cat.total) .. "%", 0.9, 0.9, 0.9, 0.9, 0.9, 0.9)
      end
    end
    n = R.listRecs(UI.tipList, cat, "tg")
    if n > 0 and UI.tipList[1].total > 0 then
      GameTooltip:AddLine((c == 3 or c == 4 or c == 5 or c == 7 or c == 9) and "Top sources" or "Top targets", GOLD[1], GOLD[2], GOLD[3])
    end
    for i = 1, min(n, 3) do
      local rec = UI.tipList[i]
      if rec.total > 0 then
        GameTooltip:AddDoubleLine(rec.key == R.OTHER and "Other" or rec.key, AbbreviateNumber(rec.total) .. " " .. R.percent(rec.total, cat.total) .. "%", 0.9, 0.9, 0.9, 0.9, 0.9, 0.9)
      end
    end
  end
  if c == 7 then
    addWrapped("Click: what happened before each death. Shift-click: graph.", 0.6, 0.6, 0.6)
  elseif MODE_RATE[mode] then
    addWrapped("Click: details. Shift-click: graph. Ctrl-click: live 10 s graph.", 0.6, 0.6, 0.6)
  else
    addWrapped("Click: details. Shift-click: graph. Drag to move.", 0.6, 0.6, 0.6)
  end
  GameTooltip:Show()
end
UI.tipList = {}

-- a click on a player row: Shift opens the graph, Ctrl on a rate mode (DPS, HPS) the live 10 second graph, the Deaths mode the death log, anything else the breakdown
function UI.rowClick(set, guid)
  local mode = opts.mode
  if mod("shift") and UI.openGraph then UI.openGraph(set, guid) return end
  if mod("ctrl") and MODE_RATE[mode] and UI.openLive then UI.openLive(set, guid) return end
  if MODE_CAT[mode] == 7 and UI.openDeath then UI.openDeath(set, guid) return end
  UI.openDetail(set, guid)
end

local function makeRow(i)
  local row = CreateFrame("Button", nil, main)
  row:SetBackgroundColor(0.1, 0.1, 0.1, 0.5)
  row:RegisterForDrag("LeftButton")
  row:SetScript("OnDragStart", startDrag)
  row:SetScript("OnDragStop", stopDrag)
  row:SetScript("OnMouseWheel", wheel)
  local bar = CreateFrame("StatusBar", nil, row)
  bar:SetAllPoints(row)
  bar:SetFrameLevel(1)
  bar:SetMinMaxValues(0, 1)
  bar:SetValue(0)
  row.bar = bar
  local txt = CreateFrame("Frame", nil, row)
  txt:SetAllPoints(row)
  txt:SetFrameLevel(2)
  row.txt = txt
  row.left = txt:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
  row.left:SetPoint("LEFT", txt, "LEFT", 3, 0)
  row.left:SetJustifyH("LEFT")
  row.left:SetWordWrap(false)
  row.left:SetWidth(112)
  shade(row.left)
  row.right = txt:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
  row.right:SetPoint("RIGHT", txt, "RIGHT", -3, 0)
  row.right:SetJustifyH("RIGHT")
  row.right:SetWordWrap(false)
  row.right:SetWidth(132)
  shade(row.right)
  -- the at-a-glance columns (damage done and healing done side by side); shown instead of `right` for the damage and healing modes
  row.c1 = txt:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
  row.c1:SetJustifyH("RIGHT"); row.c1:SetWordWrap(false); row.c1:SetWidth(COL1_W); shade(row.c1)
  row.c1:SetPoint("RIGHT", txt, "RIGHT", -3 - COL2_W, 0)
  row.c2 = txt:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
  row.c2:SetJustifyH("RIGHT"); row.c2:SetWordWrap(false); row.c2:SetWidth(COL2_W); shade(row.c2)
  row.c2:SetPoint("RIGHT", txt, "RIGHT", -3, 0)
  row.c1:Hide(); row.c2:Hide()
  row.index = i
  UI.clickables[#UI.clickables + 1] = row
  row:SetScript("OnEnter", function(self) UI.hover = self; showTip(self) end)
  row:SetScript("OnLeave", function(self) if UI.hover == self then UI.hover = nil end GameTooltip:Hide() end)
  row:SetScript("OnClick", function(self, button)
    if GetTime() - UI.movedAt < 0.35 then return end   -- the press that ended a drag is not a click
    if button == "RightButton" then
      if self.guid and UI.set then UI.openRowMenu(self) else UI.closeDetail() end
      return
    end
    if self.guid and UI.set then UI.rowClick(UI.set, self.guid) end
  end)
  return row
end

UI.hintOn = false
local function windowHeight()
  return 1 + topY() + opts.rows * opts.barH + FOOT_H + (UI.hintOn and HINT_H or 0)
end

-- footer and the "no group events" hint line above it
local footer = main:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
footer:SetPoint("BOTTOMLEFT", main, "BOTTOMLEFT", 5, 3)
footer:SetWidth(opts.width - 24)
footer:SetJustifyH("LEFT")
footer:SetWordWrap(false)
local hint = main:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
hint:SetPoint("BOTTOMLEFT", main, "BOTTOMLEFT", 5, FOOT_H)
hint:SetWidth(opts.width - 8)
hint:SetJustifyH("LEFT")
hint:SetWordWrap(false)
hint:SetTextColor(1, 0.75, 0.3)
hint:SetText("No events from group members: see Settings > Developer")
hint:Hide()

-- scroll indicator: a thin thumb on the right edge, shown only while there are more rows than fit
local thumb = main:CreateTexture(nil, "OVERLAY")
thumb:SetColorTexture(0.7, 0.7, 0.7, 0.55)
thumb:SetSize(2, 10)
thumb:Hide()
UI.thumb = thumb

-- the Total bar: a pinned first row with the group totals of the selected mode (damage and healing side by side when the columns are on)
local totalRow = CreateFrame("Frame", "RecountTotal", main)
totalRow:SetBackgroundColor(0.1, 0.1, 0.1, 0.5)
do
  local tb = CreateFrame("StatusBar", nil, totalRow)
  tb:SetAllPoints(totalRow); tb:SetFrameLevel(1); tb:SetMinMaxValues(0, 1); tb:SetValue(1)
  tb:SetStatusBarColor(0.26, 0.28, 0.34, 0.95)
  totalRow.bar = tb
  local txt = CreateFrame("Frame", nil, totalRow)
  txt:SetAllPoints(totalRow); txt:SetFrameLevel(2)
  totalRow.txt = txt
  totalRow.left = txt:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
  totalRow.left:SetPoint("LEFT", txt, "LEFT", 3, 0); totalRow.left:SetJustifyH("LEFT"); totalRow.left:SetWordWrap(false); totalRow.left:SetWidth(112)
  totalRow.left:SetText("Total"); shade(totalRow.left)
  totalRow.right = txt:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
  totalRow.right:SetPoint("RIGHT", txt, "RIGHT", -3, 0); totalRow.right:SetJustifyH("RIGHT"); totalRow.right:SetWordWrap(false); totalRow.right:SetWidth(132); shade(totalRow.right)
  totalRow.c1 = txt:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
  totalRow.c1:SetJustifyH("RIGHT"); totalRow.c1:SetWordWrap(false); totalRow.c1:SetWidth(COL1_W); shade(totalRow.c1)
  totalRow.c1:SetPoint("RIGHT", txt, "RIGHT", -3 - COL2_W, 0); totalRow.c1:SetTextColor(DMG_COLOR[1], DMG_COLOR[2], DMG_COLOR[3])
  totalRow.c2 = txt:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
  totalRow.c2:SetJustifyH("RIGHT"); totalRow.c2:SetWordWrap(false); totalRow.c2:SetWidth(COL2_W); shade(totalRow.c2)
  totalRow.c2:SetPoint("RIGHT", txt, "RIGHT", -3, 0); totalRow.c2:SetTextColor(HEAL_COLOR[1], HEAL_COLOR[2], HEAL_COLOR[3])
  totalRow.c1:Hide(); totalRow.c2:Hide()
end
UI.total = totalRow
totalRow:EnableMouse(true)
totalRow.tipTitle = "Total"
totalRow.tipLines = { "The group total of the selected mode: damage and healing side by side, or the selected value with its per second rate (the whole group over the fight time).", "Which values show (total, per second, share) is set in Configure, Appearance. A narrow window drops the share first, then the rate.", "Hide it in the settings menu (Total bar)." }
totalRow:SetScript("OnEnter", function(self) showButtonTip(self) end)
totalRow:SetScript("OnLeave", function() GameTooltip:Hide() end)

local function layoutRows()
  local barH, w = opts.barH, opts.width
  totalRow:ClearAllPoints()
  totalRow:SetPoint("TOPLEFT", main, "TOPLEFT", 2, -TOP)
  totalRow:SetSize(w - 4, barH - 1)
  if opts.totalBar then totalRow:Show() else totalRow:Hide() end
  for i = 1, MAXROWS do
    local row = UI.rows[i]
    if i <= opts.rows then
      if not row then row = makeRow(i); UI.rows[i] = row end
      row:ClearAllPoints()
      row:SetPoint("TOPLEFT", main, "TOPLEFT", 2, -(topY() + (i - 1) * barH))
      row:SetSize(w - 4, barH - 1)
    elseif row then
      row:Hide()
    end
  end
  main:SetSize(w, windowHeight())
  main:SetScale(opts.scale)
  titleText:SetWidth(w - 16)
  footer:SetWidth(w - 24)
  hint:SetWidth(w - 8)
  UI.thumbKey = nil
  UI.colsKey = nil
  UI.totalKey = nil
  UI.geomKey = nil
  UI.applyGeom()
end
local empty = main:CreateFontString(nil, "OVERLAY", "GameFontDisable")
empty:SetPoint("CENTER", main, "CENTER", 0, 0)

-- column header strip under the title bar: the name column, then the damage and healing columns (or the selected mode's own value)
local function headerText(parent, justify)
  local fs = parent:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
  fs:SetJustifyH(justify); fs:SetWordWrap(false)
  return fs
end
local hName = headerText(main, "LEFT")
hName:SetPoint("TOPLEFT", main, "TOPLEFT", 6, -(TITLE_H + 3)); hName:SetWidth(100); hName:SetText("Player")
local hOne = headerText(main, "RIGHT")
hOne:SetPoint("TOPRIGHT", main, "TOPRIGHT", -5, -(TITLE_H + 3)); hOne:SetWidth(150)
local hDmg = headerText(main, "RIGHT")
hDmg:SetPoint("TOPRIGHT", main, "TOPRIGHT", -5 - COL2_W, -(TITLE_H + 3)); hDmg:SetWidth(COL1_W); hDmg:SetText("Damage"); hDmg:SetTextColor(DMG_COLOR[1], DMG_COLOR[2], DMG_COLOR[3])
local hHeal = headerText(main, "RIGHT")
hHeal:SetPoint("TOPRIGHT", main, "TOPRIGHT", -5, -(TITLE_H + 3)); hHeal:SetWidth(COL2_W); hHeal:SetText("Healing"); hHeal:SetTextColor(HEAL_COLOR[1], HEAL_COLOR[2], HEAL_COLOR[3])
hDmg:Hide(); hHeal:Hide()
-- the header strip explains the value columns
headBtn = CreateFrame("Button", nil, main)
headBtn:SetPoint("TOPLEFT", main, "TOPLEFT", 1, -(TITLE_H + 2))
headBtn:SetSize(opts.width - 2, HEAD_H)
headBtn:EnableMouse(true)
headBtn:SetFrameLevel(3)
dragHooks(headBtn)
headBtn.tipTitle = "Value columns"
headBtn.tipLines = { "Each value reads: total (per second, share of the group), for example 12.3k (410/s, 45%).", "Damage and Healing are totals done; DPS and HPS lead with the rate. The rate divides by the seconds the player acted (or the whole fight: Configure, Data).", "Choose which of total, per second and share show in Configure, Appearance. A narrow window drops the share first, then the rate." }
headBtn:SetScript("OnEnter", function(self) showButtonTip(self) end)
headBtn:SetScript("OnLeave", function() GameTooltip:Hide() end)
UI.clickables[#UI.clickables + 1] = headBtn
UI.headBtn = headBtn
local function colsFor(mode) return opts.columns and opts.width >= COLS_MIN_W and (mode == 1 or mode == 2 or mode == 5 or mode == 6) end
UI.colsFor = colsFor

-- Widths of the right side follow the window width: two value columns (or the single one) share what the name column does not need.
-- Re-done when the width or the column layout changes; the rows then rewrite their text.
local headBtn
function UI.applyGeom()
  local w = opts.width
  local cw = floor((w - 10 - LEFT_MIN) / 2)
  if cw < 60 then cw = 60 elseif cw > 130 then cw = 130 end
  local rw = w - 10 - LEFT_MIN
  if rw < 100 then rw = 100 elseif rw > 170 then rw = 170 end
  local on = UI.colsOn and true or false
  local key = cw * 100000 + rw * 10 + (on and 1 or 0)
  if key == UI.geomKey then return end
  UI.geomKey = key
  COL1_W, COL2_W = cw, cw
  colFit, rightFit = floor(cw / CHAR_W), floor(rw / CHAR_W)
  local leftW = w - 4 - 6 - (on and 2 * cw or rw)
  for i = 0, MAXROWS do
    local row = i == 0 and totalRow or UI.rows[i]
    if row then
      row.left:SetWidth(leftW)
      row.right:SetWidth(rw)
      row.c1:SetWidth(cw); row.c2:SetWidth(cw)
      row.c1:ClearAllPoints(); row.c1:SetPoint("RIGHT", row.txt, "RIGHT", -3 - cw, 0)
      row.cTot = nil
    end
  end
  hOne:SetWidth(rw)
  hDmg:ClearAllPoints(); hDmg:SetPoint("TOPRIGHT", main, "TOPRIGHT", -5 - cw, -(TITLE_H + 3)); hDmg:SetWidth(cw)
  hHeal:SetWidth(cw)
  UI.totalKey = nil
  if headBtn then headBtn:SetSize(w - 2, HEAD_H) end
end

-- ------------------------------------------------------------------ popup menus (mode menu and config menu share one pooled popup)
local menu = CreateFrame("Frame", "RecountMenu", main)
menu:SetFrameStrata("DIALOG")
menu:SetBackdrop({ edgeSize = 1 })
menu:SetBackdropColor(0.06, 0.06, 0.06, 0.97)
menu:SetBackdropBorderColor(BORDER[1], BORDER[2], BORDER[3], BORDER[4])
menu:EnableMouse(true)
menu:Hide()
UI.menu = menu
menu.items = {}
local MENU_W, MENU_ITEMS = 156, 16
for i = 1, MENU_ITEMS do
  local b = makeButton(menu, "", MENU_W - 6, 14, function(self) local fn = self.fn; menu:Hide(); if fn then fn() end end)
  b:SetPoint("TOPLEFT", menu, "TOPLEFT", 3, -3 - (i - 1) * 15)
  b.label:ClearAllPoints()
  b.label:SetPoint("LEFT", b, "LEFT", 4, 0)
  b.label:SetJustifyH("LEFT")
  b.label:SetWidth(MENU_W - 16)
  b.label:SetWordWrap(false)
  b:Hide()
  menu.items[i] = b
end

local pop   -- the fight list (below)
local function openMenu(kind)
  if menu:IsShown() and UI.menuKind == kind then menu:Hide() return end
  if pop then pop:Hide() end
  UI.menuKind = kind
  UI.fillMenu(kind)
  menu:Show()
end
UI.openMenu = openMenu
function UI.hideMenus() menu:Hide(); if pop then pop:Hide() end end

-- ------------------------------------------------------------------ title bar buttons
local btnMode, btnPrev, btnDrop, btnFight, btnReset, btnLock, btnClose, btnGraph, btnConfig
local function cycleMode(delta)
  local m = opts.mode
  for _ = 1, NMODES do                                   -- the arrows skip a mode that has nothing to show (Friendly Fire before the first friend-on-friend hit)
    m = m + delta
    if m > NMODES then m = 1 elseif m < 1 then m = NMODES end
    if R.modeAvailable(m) then break end
  end
  opts.mode = m
  UI.scroll = 0
  R.dirty = true
end
UI.cycleMode = cycleMode

local function setMode(m)
  opts.mode = m
  UI.scroll = 0
  R.dirty = true
end
UI.setMode = setMode

local function resetNow()
  R.reset()
  UI.closeDetail()
  UI.scroll = 0
  flash("Data reset")
end
UI.resetNow = resetNow
-- like Recount: a question first (Yes / No); Alt-click on the button skips it
local function doReset()
  if mod("alt") or not UI.openConfirm then resetNow() else UI.openConfirm() end
end
UI.requestReset = doReset

local LOCK_ON, LOCK_OFF = { 1, 0.82, 0.3 }, { 0.82, 0.82, 0.82 }
local function paintLock()
  btnLock.label:SetText(opts.locked and "L" or "U")
  if btnLock.ic then pcall(btnLock.ic.SetSkin, btnLock.ic, opts.locked and "icon:lock" or "icon:unlock") end
  setIconBase(btnLock, opts.locked and LOCK_ON or LOCK_OFF)
  btnLock.tipTitle = opts.locked and "Unlock window position" or "Lock window position"
  if UI.grip then if opts.locked then UI.grip:Hide() else UI.grip:Show() end end
end
UI.paintLock = paintLock
local function setLocked(v)
  opts.locked = v and true or false
  paintLock()
  flash(opts.locked and "Window locked" or "Window unlocked")
end
UI.setLocked = setLocked

local BW = 14
-- The title bar, left to right as in Recount: [mode list] title ... Settings, Data (fights), Reset, previous / next mode, Close.
btnClose = makeButton(titleBar, "x", BW, 14, function() UI.setShown(false) end, "Close",
  { "Left-click: hide the window.", "Type /recount to show it again." }, "close")
btnClose:SetPoint("RIGHT", titleBar, "RIGHT", -1, 0)
setIconBase(btnClose, { 1, 0.45, 0.4 })
btnMode = makeButton(titleBar, ">", BW, 14, function(self, button) cycleMode(button == "RightButton" and -1 or 1) end, "Next mode",
  { "Left-click: the next mode (Damage Done, DPS, Damage Taken, Healing ...).", "Right-click: the previous mode.", "Mouse wheel over the title, or Alt + mouse wheel anywhere over the window, pages the modes." }, "right")
btnMode:SetPoint("RIGHT", btnClose, "LEFT", -1, 0)
btnPrev = makeButton(titleBar, "<", BW, 14, function() cycleMode(-1) end, "Previous mode",
  { "Left-click: the previous mode.", "Mouse wheel over the title, or Alt + mouse wheel anywhere over the window, pages the modes." }, "left")
btnPrev:SetPoint("RIGHT", btnMode, "LEFT", -1, 0)
btnReset = makeButton(titleBar, "X", BW, 14, doReset, "Reset Data",
  { "Left-click: ask to clear every fight and the Overall data (the list, the death logs, the graphs).", "Alt-click: clear at once, without the question." }, "reset")
btnReset:SetPoint("RIGHT", btnPrev, "LEFT", -1, 0)
btnFight = makeButton(titleBar, "F", BW, 14, function() UI.toggleFightList() end, "Fights",
  { "Left-click: choose which data the list shows.", "Overall Data (everything since the last reset), Current Fight (starts fresh at every pull), then the finished fights newest first: Last Fight #1, #2 and so on, each named after the first enemy.", "A selected fight stays selected when newer fights push it down the list." }, "file")
btnFight:SetPoint("RIGHT", btnReset, "LEFT", -1, 0)
btnConfig = makeButton(titleBar, "C", BW, 14, function(self, button) if button == "RightButton" or not UI.openConfig then openMenu("config") else UI.openConfig() end end, "Configure",
  { "Left-click: open the configuration window (General, Appearance, Data tabs).", "Right-click: the quick settings list." }, "config")
btnConfig:SetPoint("RIGHT", btnFight, "LEFT", -1, 0)
btnDrop = makeButton(titleBar, "v", BW, 14, function() openMenu("mode") end, "Mode list",
  { "Left-click: choose what the list shows.", "Damage, Healing, Other (absorbs, interrupts, deaths, activity ...). The same list opens when you click the title." }, "down")
btnDrop:SetPoint("LEFT", titleBar, "LEFT", 1, 0)
-- the padlock: closed = locked (neither moves nor resizes), open = free; it is also a switch in the configuration window
btnLock = makeButton(titleBar, opts.locked and "L" or "U", BW, 14, function() setLocked(not opts.locked) end, "Lock window position",
  { "Left-click: lock the window where it is (no moving, no resizing), or unlock it.", "Also in the configuration window and /recount lock." }, opts.locked and "lock" or "unlock")
btnLock:SetPoint("LEFT", titleBar, "LEFT", 16, 0)
paintLock()
btnGraph = makeButton(titleBar, "G", BW, 14, function() UI.setGraph(not opts.graph) end, "Activity graph",
  { "Left-click: show or hide the graph under the window.", "Damage or healing per second over the fight (current mode)." }, "graph")
btnGraph:SetPoint("RIGHT", btnConfig, "LEFT", -1, 0)
btnGraph:Hide()
setIconBase(btnClose, { 1, 0.45, 0.4 })

-- Header layout: the title alone on row 1, every icon on row 2 under it (bigger buttons, 20 px icons). Single row: nine icons of HB + 1 fit the minimum
-- window width (R.MIN_W = 250), so no wrapping is needed. The anchors above are replaced here (one place) and nil buttons are skipped.
do
  local function seat(b, point, rel, relPoint, x, y)
    b:SetSize(HB, HB)
    if b.ic then b.ic:SetSize(HB - 2, HB - 2) end
    b:ClearAllPoints()
    b:SetPoint(point, rel, relPoint, x, y)
  end
  local left = { btnDrop, btnLock }
  local prev
  for i = 1, #left do
    local b = left[i]
    if prev then seat(b, "TOPLEFT", prev, "TOPRIGHT", 1, 0) else seat(b, "TOPLEFT", titleBar, "TOPLEFT", 1, -(TITLE_ROW + 1)) end
    prev = b
  end
  local right = { btnClose, btnMode, btnPrev, btnReset, btnFight, btnConfig }
  prev = nil
  for i = 1, #right do
    local b = right[i]
    if prev then seat(b, "TOPRIGHT", prev, "TOPLEFT", -1, 0) else seat(b, "TOPRIGHT", titleBar, "TOPRIGHT", -1, -(TITLE_ROW + 1)) end
    prev = b
  end
  btnGraph:SetSize(HB, HB)
  if btnGraph.ic then btnGraph.ic:SetSize(HB - 2, HB - 2) end
  btnGraph:ClearAllPoints(); btnGraph:SetPoint("TOPRIGHT", prev, "TOPLEFT", -1, 0)
end

titleBar:SetScript("OnMouseWheel", function(self, delta) cycleMode(delta > 0 and -1 or 1) end)   -- the wheel over the title pages through the modes
UI.buttons = { mode = btnMode, prev = btnPrev, drop = btnDrop, fight = btnFight, reset = btnReset, lock = btnLock, close = btnClose, graph = btnGraph, config = btnConfig }

titleBar:SetScript("OnClick", function(self, button)
  if GetTime() - UI.movedAt < 0.35 then return end
  openMenu("mode")
end)
titleBar.tipTitle = "Recount"
titleBar.tipLines = { "Drag to move. Right-click for menu.", "Left-click: open the mode list.", "Mouse wheel (or Alt + wheel anywhere over the window): page the modes." }
titleBar:SetScript("OnEnter", function(self)
  self:SetBackgroundColor(TITLE_BG[1] + 0.1, TITLE_BG[2] + 0.1, TITLE_BG[3] + 0.1, TITLE_BG[4])
  showButtonTip(self)
end)
titleBar:SetScript("OnLeave", function(self)
  self:SetBackgroundColor(TITLE_BG[1], TITLE_BG[2], TITLE_BG[3], TITLE_BG[4])
  GameTooltip:Hide()
end)
UI.clickables[#UI.clickables + 1] = titleBar

-- menu contents
local function mark(on) return on and "[x] " or "[ ] " end
local MODE_TIPS = {
  { "Total damage done by each player, with the share of the group.", "Left-click: show this mode." },
  { "Total healing done (gross: the game does not send the effective amount, so overhealing is not separated).", "Left-click: show this mode." },
  { "Damage each player took, and from whom.", "Left-click: show this mode." },
  { "Healing each player received, and from whom.", "Left-click: show this mode." },
  { "Damage per second of active time (the seconds the player acted).", "Left-click: show this mode. Ctrl-click a row for the live 10 s graph." },
  { "Healing per second of active time.", "Left-click: show this mode. Ctrl-click a row for the live 10 s graph." },
  { "Damage soaked by shields, per shielded player.", "Left-click: show this mode." },
  { "Interrupts done, and what was interrupted.", "Left-click: show this mode." },
  { "Deaths per player. Click a row for the last 25 actions before each death.", "Left-click: show this mode." },
  { "Who was interrupted, by whom and with what.", "Left-click: show this mode." },
  { "Time spent acting (damage or healing) against idle time, per player.", "Left-click: show this mode." },
  { "Damage a friend did to a friend (a duel, a stray area effect). Listed only once it happened.", "Left-click: show this mode." },
}
local GROUP_TIPS = { Damage = "Damage done, DPS, damage taken, friendly fire.", Healing = "Healing done, HPS, healing received.", Other = "Absorbs, interrupts, deaths, interrupted, activity." }
local CFG_TIPS = {
  { "Lock window", "Left-click: lock or unlock. A locked window can be neither moved nor resized." },
  { "Activity graph", "Left-click: show or hide the graph under the window." },
  { "Pets fold into owner", "Left-click: pets count for their owner (on) or get their own rows (off). Applies to new events." },
  { "Per second: active time", "Left-click: DPS and HPS divide by the seconds the player acted (on) or by the fight length (off)." },
  { "Rows: more", "Left-click: one more row in the list (up to 30). You can also drag the corner grip." },
  { "Rows: fewer", "Left-click: one row fewer (down to 3)." },
  { "Bar height: taller", "Left-click: taller bars (up to 32)." },
  { "Bar height: thinner", "Left-click: thinner bars (down to 10)." },
  { "Scale: larger", "Left-click: scale the whole window up (up to 2)." },
  { "Scale: smaller", "Left-click: scale the whole window down (down to 0.5)." },
  { "Damage + healing columns", "Left-click: show damage and healing side by side in every row (needs a window 300 wide or more)." },
  { "Total bar", "Left-click: show or hide the group total row at the top of the list." },
}
local function setItem(i, text, fn)
  local b = menu.items[i]
  b:Show(); b.fn = fn
  b.label:SetText(text); b.label:SetTextColor(1, 1, 1)
end
local function finishMenu(n)
  for i = n + 1, MENU_ITEMS do menu.items[i]:Hide(); menu.items[i].fn = nil end
  menu:SetSize(MENU_W, 6 + n * 15)
  menu:ClearAllPoints()
  if UI.menuKind == "mode" then menu:SetPoint("TOPLEFT", titleBar, "BOTTOMLEFT", 0, -1)
  elseif UI.menuKind == "row" and UI.menuRow then menu:SetPoint("TOPLEFT", UI.menuRow, "BOTTOMLEFT", 24, 0)
  else menu:SetPoint("TOPRIGHT", titleBar, "BOTTOMRIGHT", 0, -1) end
end
local MODE_GROUPS = { { "Damage", 1, 5, 3, 12 }, { "Healing", 2, 6, 4 }, { "Other", 7, 8, 9, 10, 11 } }   -- the dropdown groups the modes (the numbers stay the saved mode ids); 12 is listed only when it has data
local modeFns = {}
for m = 1, NMODES do modeFns[m] = function() setMode(m) end end
local function fillConfig()
  setItem(1, mark(opts.locked) .. "Lock window", function() setLocked(not opts.locked) end)
  setItem(2, mark(opts.graph) .. "Activity graph", function() UI.setGraph(not opts.graph) end)
  setItem(3, mark(opts.merge) .. "Pets fold into owner", function() opts.merge = not opts.merge; flash("Pets " .. (opts.merge and "fold in" or "separate") .. " (new events)") end)
  setItem(4, mark(opts.activeTime) .. "Per second: active time", function() opts.activeTime = not opts.activeTime; R.dirty = true end)
  setItem(5, "Rows: more (" .. opts.rows .. ")", function() opts.rows = min(MAXROWS, opts.rows + 1); UI.applyLayout() end)
  setItem(6, "Rows: fewer", function() opts.rows = max(3, opts.rows - 1); UI.applyLayout() end)
  setItem(7, "Bar height: taller (" .. opts.barH .. ")", function() opts.barH = min(32, opts.barH + 1); UI.applyLayout() end)
  setItem(8, "Bar height: thinner", function() opts.barH = max(10, opts.barH - 1); UI.applyLayout() end)
  setItem(9, "Scale: larger", function() opts.scale = min(2, floor(opts.scale * 10 + 1.5) / 10); UI.applyLayout() end)
  setItem(10, "Scale: smaller", function() opts.scale = max(0.5, floor(opts.scale * 10 - 0.5) / 10); UI.applyLayout() end)
  setItem(11, mark(opts.columns) .. "Damage + healing columns", function() opts.columns = not opts.columns; UI.applyLayout() end)
  setItem(12, mark(opts.totalBar) .. "Total bar", function() opts.totalBar = not opts.totalBar; UI.applyLayout() end)
  for i = 1, 12 do menu.items[i].tipTitle, menu.items[i].tipLines = CFG_TIPS[i][1], CFG_TIPS[i][2]; menu.items[i].tipAnchor = "ANCHOR_LEFT" end
  finishMenu(12)
end
-- the right-click menu of a player row (Recount: per-player actions)
local ROW_TIPS = {
  { "Show Details", "Left-click: open the breakdown of this player (abilities, targets, outcome table)." },
  { "Graph", "Left-click: open the line graph of this player over the fight (the same as Shift-click)." },
  { "Live Graph", "Left-click: the live 10 second graph (DPS and HPS modes only; the same as Ctrl-click)." },
  { "Close Breakdown", "Left-click: close the open breakdown window." },
}
local rowFns = {}
local function rowGuidSet() return UI.set, UI.menuGuid end
rowFns[1] = function() local set, g = rowGuidSet(); if set and set.actors[g] then UI.openDetail(set, g) end end
rowFns[2] = function() local set, g = rowGuidSet(); if set and set.actors[g] and UI.openGraph then UI.openGraph(set, g) end end
rowFns[3] = function() local set, g = rowGuidSet(); if set and set.actors[g] and UI.openLive then UI.openLive(set, g) end end
rowFns[4] = function() UI.closeDetail() end
local function fillRow()
  local n = 0
  local function add(i, text)
    n = n + 1; setItem(n, text, rowFns[i])
    menu.items[n].tipTitle, menu.items[n].tipLines, menu.items[n].tipAnchor = ROW_TIPS[i][1], ROW_TIPS[i][2], "ANCHOR_RIGHT"
  end
  add(1, "Show Details")
  add(2, "Graph")
  if MODE_RATE[opts.mode] then add(3, "Live Graph") end
  if UI.dSet then add(4, "Close Breakdown") end
  finishMenu(n)
end
function UI.openRowMenu(row)
  UI.menuRow, UI.menuGuid = row, row.guid
  if pop then pop:Hide() end
  UI.menuKind = "row"
  fillRow()
  menu:Show()
end
function UI.fillMenu(kind)
  if kind == "config" then fillConfig() return end
  if kind == "row" then fillRow() return end
  local n = 0
  for g = 1, #MODE_GROUPS do
    local grp = MODE_GROUPS[g]
    n = n + 1; setItem(n, grp[1], nil); menu.items[n].label:SetTextColor(GOLD[1], GOLD[2], GOLD[3])     -- group heading
    menu.items[n].tipTitle, menu.items[n].tipLines, menu.items[n].tipAnchor = grp[1], GROUP_TIPS[grp[1]], "ANCHOR_RIGHT"
    for k = 2, #grp do
      local m = grp[k]
      if R.modeAvailable(m) or opts.mode == m then
        n = n + 1; setItem(n, (opts.mode == m and "> " or "   ") .. MODE_TITLES[m], modeFns[m]); menu.items[n].label:SetTextColor(1, 1, 1)
        menu.items[n].tipTitle, menu.items[n].tipLines, menu.items[n].tipAnchor = MODE_TITLES[m], MODE_TIPS[m], "ANCHOR_RIGHT"
      end
    end
  end
  finishMenu(n)
end

-- ------------------------------------------------------------------ fight list (popup)
pop = CreateFrame("Frame", "RecountFightList", main)
pop:SetFrameStrata("DIALOG")
pop:SetPoint("TOPRIGHT", titleBar, "BOTTOMRIGHT", 0, -1)
pop:SetSize(250, 8 + (R.MAX_HISTORY + 2) * 16)
pop:SetBackdrop({ edgeSize = 1 })
pop:SetBackdropColor(0.06, 0.06, 0.06, 0.97)
pop:SetBackdropBorderColor(BORDER[1], BORDER[2], BORDER[3], BORDER[4])
pop:EnableMouse(true)
pop:Hide()
UI.pop = pop
pop.items = {}

local function chooseFight(sel)
  if type(sel) == "number" and sel > 0 then                  -- a list position becomes the fight itself: it stays selected when newer fights push it down
    local set = R.history[sel]
    if set then sel = R.fightKey(set) end
  end
  if type(sel) == "number" and sel < 0 and R.history[1] and sel == R.fightKey(R.history[1]) then opts.fight = "last" end   -- saved as "newest finished fight"
  opts.fight = (sel == "current" or sel == "last" or sel == "overall") and sel or opts.fight
  UI.fightSel = sel
  UI.scroll = 0
  pop:Hide()
  R.dirty = true
end
UI.chooseFight = chooseFight

for i = 1, R.MAX_HISTORY + 2 do
  local b = makeButton(pop, "", 242, 15, function(self) if self.sel then chooseFight(self.sel) end end)
  b:SetPoint("TOPLEFT", pop, "TOPLEFT", 4, -4 - (i - 1) * 16)
  b.label:ClearAllPoints()
  b.label:SetPoint("LEFT", b, "LEFT", 4, 0)
  b.label:SetJustifyH("LEFT")
  pop.items[i] = b
end

local function fightLabel(base, set)
  local e = set and set.ename
  if e then return base .. " - " .. e end
  return base
end
local function fightTip(set, lines)
  -- what the hover card of a list entry says: the first enemy, the length, when it started
  lines[1] = "Left-click: show this fight in the list."
  lines[2] = "Current Fight restarts at every pull; Overall Data accumulates until you reset. #1 is the newest finished fight; newer fights push the others down, a selected fight stays selected."
  lines[3] = nil; lines[4] = nil; lines[5] = nil
  if set then
    lines[3] = "First enemy: " .. (set.enemy or "not known yet")
    lines[4] = "Length: " .. R.clock(R.setDuration(set))
    local ago = GetTime() - set.start
    if set.start > 0 and ago >= 0 and ago < 86400 then lines[5] = "Started " .. R.clock(ago) .. " ago" end
  end
end
UI.fightLabel = fightLabel
local FIGHT_TIPS = {}
for i = 1, R.MAX_HISTORY + 2 do FIGHT_TIPS[i] = {} end
-- Overall first, then the running fight, then the finished fights newest first. Built when the list opens (never per frame).
function UI.refreshFightList()
  local items = pop.items
  local n = 0
  local function add(sel, text, set)
    n = n + 1; items[n]:Show(); items[n].sel = sel; items[n].label:SetText(text)
    local tl = FIGHT_TIPS[n]
    fightTip(set, tl)
    items[n].tipTitle, items[n].tipLines, items[n].tipAnchor = text, tl, "ANCHOR_LEFT"
  end
  add("overall", "Overall Data  " .. R.clock(R.setDuration(R.overall)), nil)
  local cur = R.currentSet()
  add("current", cur and fightLabel(R.currentLive() and "Current Fight" or "Current Fight (ended)", cur) or "Current Fight (none)", cur)
  for i = 1, #R.history do
    local set = R.history[i]
    add(R.fightKey(set), fightLabel("Last Fight #" .. i, set), set)
  end
  for i = n + 1, #items do items[i]:Hide(); items[i].sel = nil end
  pop:SetHeight(8 + n * 16)
end

function UI.toggleFightList()
  if pop:IsShown() then pop:Hide() else menu:Hide(); UI.refreshFightList(); pop:Show() end
end

-- ------------------------------------------------------------------ activity graph (line graph)
-- 48 columns. Each column has a flat segment at its value and a vertical connector to the previous column, so the line reads like Recount's graph
-- (textures made once, moved and resized only when a point changed). A series is R.GRAPH_BUCKETS buckets of amount per bucket of `bw` seconds; each
-- column sums k buckets so the used part of the series fills the graph. The value shown is amount per second. Three grid lines (0, 50, 100%).
local function makeGraph(parent, name, colw, height)
  height = height or GRAPH_H
  local g = { hs = {}, hp = {}, peak = -1, info = "", colw = colw, hseg = {}, vseg = {}, height = height }
  local f = CreateFrame("Frame", name, parent)
  f:SetSize(GRAPH_COLS * colw + 8, height)
  f:SetBackdrop({ edgeSize = 1 })
  f:SetBackdropColor(0.05, 0.05, 0.05, 0.85)
  f:SetBackdropBorderColor(BORDER[1], BORDER[2], BORDER[3], BORDER[4])
  g.frame = f
  for k = 0, 2 do
    local gl = f:CreateTexture(nil, "BACKGROUND")
    gl:SetColorTexture(0.35, 0.35, 0.35, 0.35)
    gl:SetPoint("BOTTOMLEFT", f, "BOTTOMLEFT", 4, 4 + floor(k * (height - 18) / 2))
    gl:SetSize(GRAPH_COLS * colw, 1)
  end
  for i = 1, GRAPH_COLS do
    local hseg = f:CreateTexture(nil, "ARTWORK")
    hseg:SetColorTexture(0.95, 0.55, 0.3, 0.95)
    hseg:SetPoint("BOTTOMLEFT", f, "BOTTOMLEFT", 4 + (i - 1) * colw, 4)
    hseg:SetSize(colw, 2)
    hseg:Hide()
    local vseg = f:CreateTexture(nil, "ARTWORK")
    vseg:SetColorTexture(0.95, 0.55, 0.3, 0.95)
    vseg:SetPoint("BOTTOMLEFT", f, "BOTTOMLEFT", 4 + (i - 1) * colw, 4)
    vseg:SetSize(2, 2)
    vseg:Hide()
    g.hseg[i], g.vseg[i] = hseg, vseg
    g.hs[i] = -1
    g.hp[i] = -1
  end
  g.label = f:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
  g.label:SetPoint("TOPLEFT", f, "TOPLEFT", 5, -2)
  g.label:SetWidth(GRAPH_COLS * colw - 4)
  g.label:SetJustifyH("LEFT")
  g.label:SetWordWrap(false)
  return g
end

local function clearGraph(g)
  for i = 1, GRAPH_COLS do
    if g.hs[i] ~= -1 then g.hs[i] = -1; g.hp[i] = -1; g.hseg[i]:Hide(); g.vseg[i]:Hide() end
  end
end

-- series: array of buckets or nil; used: highest bucket in use; bw: seconds per bucket; r, gr, b: colour; plain: the label is `text` alone (no peak and length)
local function drawGraph(g, series, used, bw, text, r, gr, b, plain)
  if not series then
    clearGraph(g)
    if g.info ~= text then g.info = text; g.label:SetText(text) end
    return
  end
  if used < 1 then used = 1 end
  local k = floor((used + GRAPH_COLS - 1) / GRAPH_COLS)
  if k < 1 then k = 1 end
  local ncols = floor((used + k - 1) / k)
  local peak = 0
  for i = 1, ncols do
    local s = 0
    local base = (i - 1) * k
    for j = 1, k do s = s + (series[base + j] or 0) end
    if s > peak then peak = s end
  end
  if g.fixedPeak then peak = g.fixedPeak end          -- a graph with an absolute scale (the health trace: top = full health)
  local usable = g.height - 18
  local hs, hp, hseg, vseg = g.hs, g.hp, g.hseg, g.vseg
  local colw = g.colw
  local prev = 0
  for i = 1, GRAPH_COLS do
    if i <= ncols then
      local h = 0
      if peak > 0 then
        local s = 0
        local base = (i - 1) * k
        for j = 1, k do s = s + (series[base + j] or 0) end
        h = floor(s / peak * usable + 0.5)
      end
      local from = i == 1 and h or prev
      if hs[i] ~= h or hp[i] ~= from then
        hs[i], hp[i] = h, from
        hseg[i]:SetPoint("BOTTOMLEFT", g.frame, "BOTTOMLEFT", 4 + (i - 1) * colw, 4 + h)
        hseg[i]:Show()
        local lo, hi = min(h, from), max(h, from)
        if hi > lo then
          vseg[i]:SetPoint("BOTTOMLEFT", g.frame, "BOTTOMLEFT", 4 + (i - 1) * colw, 4 + lo)
          vseg[i]:SetHeight(hi - lo + 2)
          vseg[i]:Show()
        else
          vseg[i]:Hide()
        end
      end
      prev = h
    elseif hs[i] ~= -1 then
      hs[i] = -1; hp[i] = -1; hseg[i]:Hide(); vseg[i]:Hide()
    end
  end
  local per = peak / (k * bw)
  local info = plain and text or (text .. "  peak " .. AbbreviateNumber(per) .. "/s  " .. R.clock(used * bw))
  if g.info ~= info then g.info = info; g.label:SetText(info) end
  if g.cr ~= r then
    g.cr = r
    for i = 1, GRAPH_COLS do hseg[i]:SetColorTexture(r, gr, b, 0.95); vseg[i]:SetColorTexture(r, gr, b, 0.95) end
  end
end

UI.makeGraph, UI.drawGraph, UI.clearGraph = makeGraph, drawGraph, clearGraph
UI.GRAPH_COLS, UI.GRAPH_H = GRAPH_COLS, GRAPH_H

-- the graph window: movable, with its own close button; it starts under the main window
local mainGraph = makeGraph(main, "RecountGraph", 5)
mainGraph.frame:SetPoint("TOPLEFT", main, "BOTTOMLEFT", 0, -2)
mainGraph.frame:SetMovable(true)
mainGraph.frame:SetClampedToScreen(true)
mainGraph.frame:EnableMouse(true)
mainGraph.frame:RegisterForDrag("LeftButton")
mainGraph.frame:SetScript("OnDragStart", function(self)
  local l, t = self:GetLeft(), self:GetTop()
  if l and t then self:ClearAllPoints(); self:SetPoint("TOPLEFT", UIParent, "BOTTOMLEFT", l, t) end
  self:StartMoving()
end)
mainGraph.frame:SetScript("OnDragStop", function(self)
  self:StopMovingOrSizing()
  local l, t = self:GetLeft(), self:GetTop()
  if l and t then opts.gx = floor(l + 0.5); opts.gy = floor(t + 0.5) end
end)
mainGraph.frame:Hide()
UI.mainGraph = mainGraph
local function seatGraph()
  if type(opts.gx) == "number" and type(opts.gy) == "number" then
    mainGraph.frame:ClearAllPoints()
    mainGraph.frame:SetPoint("TOPLEFT", UIParent, "BOTTOMLEFT", opts.gx, opts.gy)
  end
end
seatGraph()
local gClose = makeButton(mainGraph.frame, "x", BW, 14, function() UI.setGraph(false) end, "Close graph", "Left-click: hide the graph (it can be shown again from the settings menu).", "close")
gClose:SetPoint("TOPRIGHT", mainGraph.frame, "TOPRIGHT", -2, -2)
setIconBase(gClose, { 1, 0.45, 0.4 })

function UI.setGraph(v)
  opts.graph = v and true or false
  if opts.graph and main:IsShown() then mainGraph.frame:Show() else mainGraph.frame:Hide() end
  btnGraph.label:SetText(opts.graph and "g" or "G")
  R.dirty = true
end

-- ------------------------------------------------------------------ detail window
-- Recount's detail window: a pie chart of the ability (or target) shares on the left, the list on its right (swatch in the slice colour, count,
-- total, percent), and below it the lower half: for the Abilities view the outcome table of the selected ability (hit, crit, miss, dodge, parry,
-- resist with count, percent, min, avg, max), for the target views ("Damaged Who", "Healed Who", sources) the abilities used on the selected target.
-- Hovering a slice lights its row and hovering a row lights its slice. The arrows in the title bar cycle the views of the mode:
--   damage / healing: Abilities, Damaged Who (Healed Who), Time Spent Attacking (Healing); the other modes: Abilities and their targets or sources;
--   Activity: the split of the fight into attacking, healing and idle time.
-- Healing is GROSS: the heal events carry no effective amount, so the window says so and there is no overheal view.
local STRIP_SEGS = 8             -- pie slices: the top 7 entries and everything else
local PIE_SIZE, LIST_X, LW = 124, 138, DETAIL_W - 142
local OUT_Y = 186
local DETAIL_H = 24 + 14 + DETAIL_ROWS * 14 + 8 + 14 + 13 + 6 * 13 + 6 + 14 + GRAPH_H + 8
local detail = CreateFrame("Frame", "RecountDetail", UIParent)
UI.detail = detail
detail:SetFrameStrata("HIGH")
detail:SetMovable(true)
detail:SetClampedToScreen(true)
detail:EnableMouse(true)
detail:SetSize(DETAIL_W, DETAIL_H)
detail:SetPoint("CENTER", UIParent, "CENTER", 120, 40)
detail:SetBackdrop({ edgeSize = 1 })
detail:SetBackdropColor(BG[1], BG[2], BG[3], 0.95)
detail:SetBackdropBorderColor(BORDER[1], BORDER[2], BORDER[3], BORDER[4])
detail:RegisterForDrag("LeftButton")
detail:SetScript("OnDragStart", function() detail:StartMoving() end)
detail:SetScript("OnDragStop", function() detail:StopMovingOrSizing() end)
detail:EnableMouseWheel(true)
detail:SetScript("OnMouseWheel", function(self, delta) UI.detailScroll = (UI.detailScroll or 0) - delta; R.dirty = true; UI.detailDirty = true end)
detail:Hide()
UI.detailScroll = 0
UI.detailTab = "ab"
UI.dSel = nil                 -- key of the ability whose outcome table is shown (nil: the top one)
UI.dSelT = nil                -- key of the target (or source) whose abilities are shown in the target views (nil: the top one)

-- the views of a category (first one is the default) and their names
local VIEWS_DEFAULT = { "ab", "tg" }
local VIEWS = { [1] = { "ab", "tg", "time" }, [2] = { "ab", "tg", "time" }, [10] = { "act" } }
local VIEW_TITLE = {
  [1] = { ab = "Abilities", tg = "Damaged Who", time = "Time Spent Attacking" },
  [2] = { ab = "Abilities", tg = "Healed Who", time = "Time Spent Healing" },
  [3] = { ab = "Hostile Attacks", tg = "Sources" }, [4] = { ab = "Abilities", tg = "Healed By" }, [5] = { ab = "Abilities", tg = "Sources" },
  [6] = { ab = "Spells", tg = "Interrupted" }, [7] = { ab = "Killed by", tg = "Killers" }, [8] = { ab = "Abilities", tg = "Victims" },
  [9] = { ab = "Interrupted By", tg = "Interrupters" }, [10] = { act = "Time Spent" },
}
local HEAD_NAME = {
  [1] = { ab = "Ability", tg = "Target", time = "Target" }, [2] = { ab = "Ability", tg = "Target", time = "Target" },
  [3] = { ab = "Ability", tg = "From" }, [4] = { ab = "Ability", tg = "From" }, [5] = { ab = "Ability", tg = "From" },
  [6] = { ab = "Spell", tg = "Target" }, [7] = { ab = "Killing blow", tg = "Killer" }, [8] = { ab = "Ability", tg = "Target" },
  [9] = { ab = "Ability", tg = "By" }, [10] = { act = "Activity" },
}
UI.VIEWS, UI.VIEW_TITLE = VIEWS, VIEW_TITLE
local function viewsOf(c) return VIEWS[c] or VIEWS_DEFAULT end

local dTitleBar = CreateFrame("Frame", nil, detail)
dTitleBar:SetPoint("TOPLEFT", detail, "TOPLEFT", 1, -1)
dTitleBar:SetPoint("TOPRIGHT", detail, "TOPRIGHT", -1, -1)
dTitleBar:SetHeight(17)
dTitleBar:SetBackgroundColor(TITLE_BG[1], TITLE_BG[2], TITLE_BG[3], TITLE_BG[4])
dTitleBar:EnableMouse(true)
dTitleBar:RegisterForDrag("LeftButton")
dTitleBar:SetScript("OnDragStart", function() detail:StartMoving() end)
dTitleBar:SetScript("OnDragStop", function() detail:StopMovingOrSizing() end)
local dTitle = dTitleBar:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
dTitle:SetPoint("LEFT", dTitleBar, "LEFT", 6, 0)
dTitle:SetWidth(DETAIL_W - 80)
dTitle:SetJustifyH("LEFT")
dTitle:SetWordWrap(false)
local dClose = makeButton(dTitleBar, "x", BW, 14, function() UI.closeDetail() end, "Close", { "Left-click: close the breakdown and go back to the player list.", "Right-click on a row of the list does the same." }, "close")
dClose:SetPoint("RIGHT", dTitleBar, "RIGHT", -1, 0)
setIconBase(dClose, { 1, 0.45, 0.4 })
local function switchView(delta)
  local views = viewsOf(MODE_CAT[opts.mode])
  local at = 1
  for i = 1, #views do if views[i] == UI.detailTab then at = i end end
  at = at + delta
  if at > #views then at = 1 elseif at < 1 then at = #views end
  UI.detailTab = views[at]
  UI.detailScroll = 0; R.dirty = true; UI.detailDirty = true
end
UI.switchView = switchView
local DETAIL_VIEW_TIP = { "Left-click: switch the view of this breakdown.", "Abilities, who was hit or healed (with the abilities used on each), and the time spent on each." }
local dNext = makeButton(dTitleBar, ">", BW, 14, function() switchView(1) end, "Next view", DETAIL_VIEW_TIP, "right")
dNext:SetPoint("RIGHT", dClose, "LEFT", -1, 0)
local dPrev = makeButton(dTitleBar, "<", BW, 14, function() switchView(-1) end, "Previous view", DETAIL_VIEW_TIP, "left")
dPrev:SetPoint("RIGHT", dNext, "LEFT", -1, 0)
UI.dButtons = { prev = dPrev, next = dNext, close = dClose }
-- kept for the old tab names (tests and /recount scripts): the tabs are the views
UI.tabAb, UI.tabTg = dPrev, dNext

-- the pie (host widget, capability ui.chart); older clients without it simply have no pie
local pieF = CreateFrame("Frame", "RecountPie", detail)
pieF:SetSize(PIE_SIZE, PIE_SIZE)
pieF:SetPoint("TOPLEFT", detail, "TOPLEFT", 6, -26)
pieF:SetBackgroundColor(0.09, 0.09, 0.09, 0.6)
UI.pie = pieF
local hasPie = pieF.EnablePie ~= nil
UI.hasPie = hasPie
if hasPie then pieF:EnablePie(); pieF:EnableMouse(true) end
UI.pieCount = 0

-- list header
local head = CreateFrame("Frame", nil, detail)
head:SetPoint("TOPLEFT", detail, "TOPLEFT", LIST_X, -24)
head:SetSize(LW, 13)
local hNameD = head:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
hNameD:SetPoint("LEFT", head, "LEFT", 13, 0)
hNameD:SetText("Ability")
UI.dHeadName = hNameD
local DCOLS = { { "Count", 156, 34 }, { "Total", 192, 50 }, { "%", 246, 46 } }
local dHeadCols = {}
for i = 1, #DCOLS do
  local fs = head:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
  fs:SetPoint("LEFT", head, "LEFT", DCOLS[i][2], 0)
  fs:SetWidth(DCOLS[i][3])
  fs:SetJustifyH("RIGHT")
  fs:SetText(DCOLS[i][1])
  dHeadCols[i] = fs
end

local NORMAL_BG, HOVER_BG, SELECT_BG = { 0.1, 0.1, 0.1, 0.5 }, { 0.36, 0.36, 0.36, 0.9 }, { 0.2, 0.22, 0.3, 0.85 }
local hlRank = 0                  -- display rank (1..8; 8 stands for "all the rest") under the pointer, in the list or in the pie
local function selKey() if UI.detailTab == "tg" then return UI.dSelT end return UI.detailTab == "ab" and UI.dSel or nil end
local function paintRows()
  local sk = selKey()
  for i = 1, DETAIL_ROWS do
    local row = UI.drows[i]
    local rank = UI.detailScroll + i
    local hl = rank == hlRank or (hlRank == STRIP_SEGS and rank >= STRIP_SEGS)
    local state = hl and 2 or (row.key ~= nil and row.key == sk and 1 or 0)
    if row.cState ~= state then
      row.cState = state
      local c = state == 2 and HOVER_BG or (state == 1 and SELECT_BG or NORMAL_BG)
      row:SetBackgroundColor(c[1], c[2], c[3], c[4])
    end
  end
end
local function setHighlight(rank)
  if hlRank == rank then return end
  hlRank = rank
  if hasPie then pieF:SetPieHighlight(rank) end
  paintRows()
end
UI.setHighlight = setHighlight
function UI.highlightRank() return hlRank end

UI.drows = {}
for i = 1, DETAIL_ROWS do
  local row = CreateFrame("Button", nil, detail)
  row:SetPoint("TOPLEFT", detail, "TOPLEFT", LIST_X, -38 - (i - 1) * 14)
  row:SetSize(LW, 13)
  row:SetBackgroundColor(NORMAL_BG[1], NORMAL_BG[2], NORMAL_BG[3], NORMAL_BG[4])
  row:EnableMouseWheel(true)
  row:SetScript("OnMouseWheel", function(self, delta) UI.detailScroll = (UI.detailScroll or 0) - delta; R.dirty = true; UI.detailDirty = true end)
  local bar = CreateFrame("StatusBar", nil, row)
  bar:SetAllPoints(row)
  bar:SetFrameLevel(1)
  bar:SetMinMaxValues(0, 1)
  bar:SetStatusBarColor(0.25, 0.35, 0.5, 0.45)
  row.bar = bar
  local txt = CreateFrame("Frame", nil, row)
  txt:SetAllPoints(row)
  txt:SetFrameLevel(2)
  row.sw = txt:CreateTexture(nil, "OVERLAY")        -- the colour of the slice
  row.sw:SetColorTexture(PALETTE[1][1], PALETTE[1][2], PALETTE[1][3], 1)
  row.sw:SetPoint("LEFT", txt, "LEFT", 2, 0)
  row.sw:SetSize(8, 9)
  row.name = txt:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
  row.name:SetPoint("LEFT", txt, "LEFT", 13, 0)
  row.name:SetWidth(138)
  shade(row.name)
  row.name:SetJustifyH("LEFT")
  row.name:SetWordWrap(false)
  row.cols = {}
  for c = 1, #DCOLS do
    local fs = txt:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    fs:SetPoint("LEFT", txt, "LEFT", DCOLS[c][2], 0)
    fs:SetWidth(DCOLS[c][3])
    fs:SetJustifyH("RIGHT")
    fs:SetWordWrap(false)
    shade(fs)
    row.cols[c] = fs
  end
  row.index = i
  UI.clickables[#UI.clickables + 1] = row
  row:SetScript("OnEnter", function(self)
    if self.key == nil then return end
    local rank = UI.detailScroll + self.index
    setHighlight(rank < STRIP_SEGS and rank or STRIP_SEGS)
    GameTooltip:SetOwner(self, "ANCHOR_LEFT")
    GameTooltip:SetText(self.name:GetText() or "", GOLD[1], GOLD[2], GOLD[3])
    GameTooltip:AddLine(self.cols[2]:GetText() .. "  " .. self.cols[3]:GetText(), 1, 1, 1)
    if UI.detailTab == "ab" then addWrapped("Left-click: show its outcome table (hit, crit, miss ...) below.", 0.85, 0.85, 0.85)
    elseif UI.detailTab == "tg" then addWrapped("Left-click: show the abilities used on it below.", 0.85, 0.85, 0.85) end
    addWrapped("Mouse wheel: scroll. Right-click: close. The colour is its slice of the pie.", 0.6, 0.6, 0.6)
    GameTooltip:Show()
  end)
  row:SetScript("OnLeave", function(self) setHighlight(0); GameTooltip:Hide() end)
  row:SetScript("OnClick", function(self, button)
    if button == "RightButton" then UI.closeDetail() return end
    if self.key == nil then return end
    if UI.detailTab == "ab" then UI.dSel = self.key; R.dirty = true; UI.detailDirty = true
    elseif UI.detailTab == "tg" then UI.dSelT = self.key; R.dirty = true; UI.detailDirty = true end
  end)
  UI.drows[i] = row
end
UI.dList = {}
UI.subList = {}
UI.actRecs = { { key = "Attacking", total = 0, hits = 0, crits = 0, act = 0 }, { key = "Healing (only)", total = 0, hits = 0, crits = 0, act = 0 }, { key = "Idle", total = 0, hits = 0, crits = 0, act = 0 } }
UI.dVal = "total"             -- the field of a record the current view ranks by ("act" in the time views)

local function secs(x)
  if x >= 60 then return R.clock(x) end
  return (floor(x * 10 + 0.5) / 10) .. "s"
end
UI.secs = secs
local function recName(rec)
  if UI.detailTab == "ab" then return R.abilityName(rec.key) end
  if rec.key == R.OTHER then return "Other" end
  return rec.key
end

-- pie hover: the slice lights its row; a tooltip names the slice
if hasPie then
  pieF:SetScript("OnSliceEnter", function(self, i)
    setHighlight(i)
    local rec = UI.dList[i]
    GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
    local pal = PALETTE[i < STRIP_SEGS and i or STRIP_SEGS]
    local timed = UI.dVal == "act"
    local val = rec and rec[UI.dVal] or 0
    if i < STRIP_SEGS and rec then
      GameTooltip:SetText(recName(rec), pal[1], pal[2], pal[3])
      GameTooltip:AddDoubleLine(timed and "Time" or "Total", (timed and secs(val) or AbbreviateNumber(val)) .. "  (" .. R.percent(val, UI.dTotal or 1) .. "%)", 0.8, 0.8, 0.8, 1, 1, 1)
      if rec.hits > 0 then
        GameTooltip:AddDoubleLine("Count", rec.hits .. "  crit " .. R.percent(rec.crits, rec.hits) .. "%", 0.8, 0.8, 0.8, 1, 1, 1)
        if not timed then GameTooltip:AddDoubleLine("Average", AbbreviateNumber(rec.total / rec.hits), 0.8, 0.8, 0.8, 1, 1, 1) end
      end
    else
      GameTooltip:SetText("Everything else", pal[1], pal[2], pal[3])
      local rest = UI.dRest or 0
      GameTooltip:AddDoubleLine(timed and "Time" or "Total", (timed and secs(rest) or AbbreviateNumber(rest)) .. "  (" .. R.percent(rest, UI.dTotal or 1) .. "%)", 0.8, 0.8, 0.8, 1, 1, 1)
    end
    GameTooltip:Show()
  end)
  pieF:SetScript("OnSliceLeave", function(self, i)
    if hlRank == i then setHighlight(0) end
    GameTooltip:Hide()
  end)
end

-- the lower half: the outcome table of the selected ability, or the abilities used on the selected target
local outHead = detail:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
outHead:SetPoint("TOPLEFT", detail, "TOPLEFT", 6, -OUT_Y)
outHead:SetWidth(DETAIL_W - 12)
outHead:SetJustifyH("LEFT")
outHead:SetWordWrap(false)
local OCOLS = { { "Outcome", 4, 80 }, { "Count", 90, 40 }, { "%", 134, 36 }, { "Min", 176, 60 }, { "Avg", 242, 60 }, { "Max", 308, 60 } }
local ohead = CreateFrame("Frame", nil, detail)
ohead:SetPoint("TOPLEFT", detail, "TOPLEFT", 4, -(OUT_Y + 14))
ohead:SetSize(DETAIL_W - 8, 13)
local ohCols = {}
for i = 1, #OCOLS do
  local fs = ohead:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
  fs:SetPoint("LEFT", ohead, "LEFT", OCOLS[i][2], 0)
  fs:SetWidth(OCOLS[i][3])
  fs:SetJustifyH(i == 1 and "LEFT" or "RIGHT")
  fs:SetText(OCOLS[i][1])
  ohCols[i] = fs
end
local OUTCOMES = { { "Hit", 0.55, 1, 0.55 }, { "Crit", 1, 0.5, 0.45 }, { "Miss", 0.8, 0.8, 0.8 }, { "Dodge", 0.8, 0.8, 0.8 }, { "Parry", 0.8, 0.8, 0.8 }, { "Resist", 0.8, 0.8, 0.8 } }
UI.orows = {}
for i = 1, #OUTCOMES do
  local row = CreateFrame("Frame", nil, detail)
  row:SetPoint("TOPLEFT", detail, "TOPLEFT", 4, -(OUT_Y + 27) - (i - 1) * 13)
  row:SetSize(DETAIL_W - 8, 12)
  row:SetBackgroundColor(0.1, 0.1, 0.1, 0.4)
  row.cols = {}
  for c = 1, #OCOLS do
    local fs = row:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    fs:SetPoint("LEFT", row, "LEFT", OCOLS[c][2], 0)
    fs:SetWidth(OCOLS[c][3])
    fs:SetJustifyH(c == 1 and "LEFT" or "RIGHT")
    fs:SetWordWrap(false)
    fs:SetTextColor(OUTCOMES[i][2], OUTCOMES[i][3], OUTCOMES[i][4])
    row.cols[c] = fs
  end
  row.cols[1]:SetText(OUTCOMES[i][1])
  row.cLabel, row.cTint = OUTCOMES[i][1], i
  UI.orows[i] = row
end
local dSummary = detail:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
dSummary:SetPoint("TOPLEFT", detail, "TOPLEFT", 6, -(OUT_Y + 27 + 6 * 13 + 3))
dSummary:SetWidth(DETAIL_W - 12)
dSummary:SetJustifyH("LEFT")
dSummary:SetWordWrap(false)
UI.dSummary = dSummary

local dGraph = makeGraph(detail, "RecountDetailGraph", 8)
dGraph.frame:SetPoint("BOTTOMLEFT", detail, "BOTTOMLEFT", 4, 3)
UI.detailGraph = dGraph

function UI.openDetail(set, guid)
  UI.dSet, UI.dGuid = set, guid
  UI.detailScroll = 0
  UI.dSel, UI.dSelT = nil, nil
  detail:Show()
  R.dirty = true; UI.detailDirty = true
end
function UI.closeDetail()
  UI.dSet, UI.dGuid = nil, nil
  hlRank = 0
  if hasPie then pieF:SetPieHighlight(0) end
  UI.clearDetailView()
  detail:Hide()
end

-- one row of the lower half. style 1..6: the outcome table (its own colours); 0: an ability row (plain)
local function lowRow(i, label, style, count, pct, mn, av, mx)
  local row = UI.orows[i]
  local cs = row.cols
  if row.cLabel ~= label then row.cLabel = label; cs[1]:SetText(label) end
  if row.cTint ~= style then
    row.cTint = style
    local col = style == 0 and OUTCOMES[3] or OUTCOMES[style]
    for c = 1, #OCOLS do
      if style == 0 then cs[c]:SetTextColor(0.92, 0.92, 0.92) else cs[c]:SetTextColor(col[2], col[3], col[4]) end
    end
  end
  cs[2]:SetText(count); cs[3]:SetText(pct)
  if mn then cs[4]:SetText(AbbreviateNumber(mn)); cs[5]:SetText(AbbreviateNumber(av)); cs[6]:SetText(AbbreviateNumber(mx))
  else cs[4]:SetText(""); cs[5]:SetText(""); cs[6]:SetText("") end
  row:Show()
end
local function outcomeRow(i, count, whole, mn, av, mx)
  if count > 0 or i <= 2 then
    lowRow(i, OUTCOMES[i][1], i, count, whole > 0 and (R.percent(count, whole) .. "%") or "-", mn, av, mx)
  else
    UI.orows[i]:Hide()
  end
end
local function hideLow()
  for i = 1, #OUTCOMES do UI.orows[i]:Hide() end
  for i = 1, #OCOLS do ohCols[i]:Hide() end
  UI.lowOn = false
end
-- Closing the detail window leaves nothing of the player it showed: the next open redraws in its own callback (up to 0.1 s later), and until then the
-- window must not show the previous rows (the load warm-up draws it for a throw-away player, so those rows would otherwise read "warm").
function UI.clearDetailView()
  for i = 1, DETAIL_ROWS do
    local row = UI.drows[i]
    row:Hide(); row.key = nil
    if row.name:GetText() ~= "" then row.name:SetText("") end
    for c = 1, #row.cols do if row.cols[c]:GetText() ~= "" then row.cols[c]:SetText("") end end
    row.bar:SetValue(0)
  end
  hideLow()
  outHead:SetText("")
  dTitle:SetText(""); dSummary:SetText(""); UI.dStat = nil
  drawGraph(dGraph, nil, 1, 1, "")
  if hasPie then for i = 1, STRIP_SEGS do pieF:SetPieSlice(i, 0, PALETTE[i][1], PALETTE[i][2], PALETTE[i][3]) end end
  UI.dTotal, UI.dRest = nil, nil
end

local function showLowHead(first)
  if not UI.lowOn then for i = 1, #OCOLS do ohCols[i]:Show() end; UI.lowOn = true end
  if ohCols[1]:GetText() ~= first then ohCols[1]:SetText(first) end
end

local function refreshDetail()
  local set, guid = UI.dSet, UI.dGuid
  local a = set and not set.dead and set.actors[guid]
  if not a then UI.closeDetail() return end
  local mode = opts.mode
  local c = MODE_CAT[mode]
  local cat = a.cat[c]
  local kind = CAT_KIND[c]
  local r, g, b = actorColor(a)
  dTitle:SetText(a.name .. " - " .. MODE_TITLES[mode] .. " (" .. fightTitle(UI.fightSel or opts.fight) .. ")")
  dTitle:SetTextColor(r, g, b)
  local which = UI.detailTab
  local views = viewsOf(c)
  local known = false
  for i = 1, #views do if views[i] == which then known = true end end
  if not known then which = views[1]; UI.detailTab = which end
  local viewName = VIEW_TITLE[c][which]
  local isTime = which == "time" or which == "act"
  hNameD:SetText(HEAD_NAME[c][which])
  UI.dVal = isTime and "act" or "total"
  local valF = UI.dVal
  dHeadCols[1]:SetText(isTime and (which == "act" and "" or "Hits") or "Count")
  dHeadCols[2]:SetText(isTime and "Time" or ((c == 2 or c == 4) and "Healing" or (c == 3 and "Taken" or (kind == "count" and "Count" or "Damage"))))
  if c <= 4 and set.gs and a.gs then
    local clr = (c == 2 or c == 4) and 0.35 or 0.95
    drawGraph(dGraph, a.gs[c], set.gmax, set.gbw, R.MODE_NAMES[c], clr, (c == 2 or c == 4) and 0.9 or 0.55, (c == 2 or c == 4) and 0.45 or 0.3)
  elseif c <= 4 and set.gs then
    drawGraph(dGraph, nil, 1, 1, "No graph for this player (only the first " .. R.MAX_SERIES .. " are charted)")
  else
    drawGraph(dGraph, nil, 1, 1, "No graph for this mode or set")
  end
  -- the list of the view
  local list = UI.dList
  local n, total
  if which == "ab" or which == "tg" then
    n = R.listRecs(list, cat, which); total = cat.total
  elseif which == "time" then
    n = R.listRecs(list, cat, "tg", true); total = cat.active
  else
    -- Activity: the fight split into time spent attacking, time spent only healing, and idle time (they add up to the fight length)
    local dur = R.setDuration(set)
    local act = cat.total
    local atk = a.cat[1].active
    if atk > act then atk = act end
    local recs = UI.actRecs
    recs[1].act = atk; recs[2].act = act - atk
    local idle = dur - act
    recs[3].act = idle > 0 and idle or 0
    for i = 1, 3 do list[i] = recs[i] end
    for i = 4, #list do list[i] = nil end
    n = 3; total = recs[1].act + recs[2].act + recs[3].act
  end
  -- the summary line under the lower half
  local stat
  if which == "act" then
    stat = viewName .. "   Active " .. R.clock(cat.total) .. " of " .. R.clock(R.setDuration(set))
  elseif which == "time" then
    stat = viewName .. "   Active " .. secs(cat.active) .. "   booked on the target of each hit (gaps over " .. R.ACTIVE_GAP .. " s do not count)"
  else
    stat = viewName .. "   Hits " .. cat.hits .. "  Crits " .. cat.crits
    if cat.hits > 0 then stat = stat .. " (" .. R.percent(cat.crits, cat.hits) .. "%)" end
    if cat.miss > 0 then stat = stat .. "  Miss " .. cat.miss end
    if c == 2 or c == 4 then stat = stat .. "  (gross healing)" end
  end
  if stat ~= UI.dStat then UI.dStat = stat; dSummary:SetText(stat) end
  local top = max(0, n - DETAIL_ROWS)
  if UI.detailScroll > top then UI.detailScroll = top end
  if UI.detailScroll < 0 then UI.detailScroll = 0 end
  UI.dTotal = total
  local topVal = (list[1] and list[1][valF]) or 1
  if topVal <= 0 then topVal = 1 end
  -- the pie: the first 7 entries by rank, then everything else in the last slice
  local rest = total
  for i = 1, STRIP_SEGS - 1 do
    local rec = list[i]
    local v = rec and rec[valF] or 0
    rest = rest - v
    if hasPie then pieF:SetPieSlice(i, v, PALETTE[i][1], PALETTE[i][2], PALETTE[i][3]) end
  end
  if rest < 0.5 then rest = 0 end
  UI.dRest = rest
  if hasPie then
    pieF:SetPieSlice(STRIP_SEGS, rest, PALETTE[STRIP_SEGS][1], PALETTE[STRIP_SEGS][2], PALETTE[STRIP_SEGS][3])
  end
  -- the selected record (the lower half)
  local sel
  if which == "ab" or which == "tg" then
    local want = which == "ab" and UI.dSel or UI.dSelT
    if want ~= nil then for i = 1, n do if list[i].key == want then sel = list[i] break end end end
    if not sel then
      sel = list[1]
      if which == "ab" then UI.dSel = sel and sel.key or nil else UI.dSelT = sel and sel.key or nil end
    end
  end
  for i = 1, DETAIL_ROWS do
    local row = UI.drows[i]
    local rank = UI.detailScroll + i
    local rec = list[rank]
    if rec and rank <= n then
      row:Show()
      row.key = rec.key
      row.name:SetText(which == "act" and rec.key or recName(rec))
      local val = rec[valF]
      row.bar:SetMinMaxValues(0, topVal)
      row.bar:SetValue(val)
      local pal = PALETTE[rank < STRIP_SEGS and rank or STRIP_SEGS]
      if row.cPal ~= pal then row.cPal = pal; row.sw:SetColorTexture(pal[1], pal[2], pal[3], 1); row.bar:SetStatusBarColor(pal[1] * 0.5, pal[2] * 0.5, pal[3] * 0.5, 0.55) end
      local cs = row.cols
      cs[1]:SetText(which == "act" and "" or rec.hits)
      cs[2]:SetText(isTime and secs(val) or AbbreviateNumber(val))
      cs[3]:SetText(R.percent(val, total) .. "%")
    else
      row:Hide()
      row.key = nil
    end
  end
  paintRows()
  if sel and which == "ab" then
    showLowHead("Outcome")
    outHead:SetText(R.abilityName(sel.key) .. " (" .. sel.hits .. " hits)")
    local nHit = sel.hits - sel.crits
    local whole = sel.hits + sel.miss
    outcomeRow(1, nHit, whole, nHit > 0 and sel.hmin or nil, nHit > 0 and (sel.total - sel.critTotal) / nHit or nil, nHit > 0 and sel.hmax or nil)
    outcomeRow(2, sel.crits, whole, sel.crits > 0 and sel.cmin or nil, sel.crits > 0 and sel.critTotal / sel.crits or nil, sel.crits > 0 and sel.cmax or nil)
    outcomeRow(3, sel.miss - sel.dodge - sel.parry - sel.resist, whole, nil, nil, nil)
    outcomeRow(4, sel.dodge, whole, nil, nil, nil)
    outcomeRow(5, sel.parry, whole, nil, nil, nil)
    outcomeRow(6, sel.resist, whole, nil, nil, nil)
  elseif sel and which == "tg" then
    -- "Damaged Who": the abilities used on the selected target (kept per target in fights; the Overall set does not keep them)
    showLowHead("Ability")
    local ns = R.listMap(UI.subList, sel.sub)
    outHead:SetText(recName(sel) .. ": " .. (ns > 0 and ("abilities used (" .. sel.hits .. " hits)") or "no ability breakdown in this set"))
    for i = 1, 6 do
      local s = UI.subList[i]
      if s and i <= ns then
        lowRow(i, R.abilityName(s.key), 0, s.hits, R.percent(s.total, sel.total) .. "%", s.hits > 0 and s.min or nil, s.hits > 0 and s.total / s.hits or nil, s.hits > 0 and s.max or nil)
      else
        UI.orows[i]:Hide()
      end
    end
  else
    outHead:SetText(which == "ab" and "" or "")
    hideLow()
  end
end

UI.refreshDetail = refreshDetail
detail:SetScript("OnUpdate", function() if UI.detailDirty then UI.detailDirty = false; refreshDetail() end end)
detail:SetUpdateRate(0.1)

-- ------------------------------------------------------------------ refresh
local EMPTY_MSG = { "No damage recorded", "No healing recorded", "No damage taken", "No healing received", "No damage recorded", "No healing recorded",
                    "No absorbs recorded", "No interrupts recorded", "No deaths recorded", "Nobody was interrupted", "No activity recorded", "No friendly fire recorded" }
local lastTitle
function UI.refresh()
  R.dirty = false
  UI.refreshing = true         -- stays set when the callback is aborted (a slow frame): the next tick draws again
  local sel = UI.fightSel
  if sel == nil then sel = opts.fight end
  local set = R.getSet(sel)
  if set == nil and type(sel) == "number" and sel < 0 then    -- the selected fight dropped out of the history: back to the current fight
    UI.fightSel = "current"; sel = "current"; set = R.getSet(sel)
  end
  if set and set.dead then set = nil end
  UI.set = set
  local mode = opts.mode
  local c = MODE_CAT[mode]
  local byRate = MODE_RATE[mode]
  local cols = colsFor(mode)
  local kind = CAT_KIND[c]
  local count, total = R.buildView(set, mode, cols and (c == 1 and 2 or 1) or nil)
  local dur = set and R.setDuration(set) or 0
  if cols ~= UI.colsOn then       -- the layout of the right side of the rows changed (mode, width or option)
    UI.colsOn = cols
    UI.geomKey = nil
    UI.applyGeom()
    for i = 1, MAXROWS do
      local row = UI.rows[i]
      if row then
        if cols then row.right:Hide(); row.c1:Show(); row.c2:Show() else row.right:Show(); row.c1:Hide(); row.c2:Hide() end
        row.cTot = nil
      end
    end
    if cols then hDmg:Show(); hHeal:Show(); hOne:Hide() else hDmg:Hide(); hHeal:Hide(); hOne:Show() end
    if cols then totalRow.right:Hide(); totalRow.c1:Show(); totalRow.c2:Show() else totalRow.right:Show(); totalRow.c1:Hide(); totalRow.c2:Hide() end
    UI.totalKey = nil
  end
  local optKey = (opts.showTotal and 1 or 0) + (opts.showRate and 2 or 0) + (opts.showPercent and 4 or 0)
  -- the Total bar: group totals of the mode (damage and healing columns, or the selected value)
  if opts.totalBar then
    local v1 = set and floor(set.tot[cols and 1 or c]) or 0
    local v2 = (cols and set) and floor(set.tot[2]) or 0
    local dd = floor(dur)
    -- the group rate is the sum of the member rates (R.groupRate), the same basis as the rows: never below a member, equal with one member
    local r1 = set and floor(R.groupRate(set, cols and 1 or c) + 0.5) or 0
    local r2 = (cols and set) and floor(R.groupRate(set, 2) + 0.5) or 0
    if UI.tkV1 ~= v1 or UI.tkV2 ~= v2 or UI.tkD ~= dd or UI.tkR1 ~= r1 or UI.tkR2 ~= r2 or UI.totalKey ~= mode or UI.tkO ~= optKey then
      UI.tkV1, UI.tkV2, UI.tkD, UI.tkR1, UI.tkR2, UI.totalKey, UI.tkO = v1, v2, dd, r1, r2, mode, optKey
      if cols then
        totalRow.c1:SetText(valueText(v1, r1, nil, byRate, colFit)); totalRow.c2:SetText(valueText(v2, r2, nil, byRate, colFit))
      elseif kind == "time" then
        totalRow.right:SetText("Fight " .. R.clock(dur))
      elseif kind == "count" then
        totalRow.right:SetText(tostring(v1))
      else
        totalRow.right:SetText(valueText(v1, r1, nil, byRate, rightFit))
      end
    end
  end
  if not cols then
    local label = MODE_TITLES[mode]
    if label ~= UI.hOneText then UI.hOneText = label; hOne:SetText(label) end
  end
  local rows = opts.rows
  local top = max(0, count - rows)
  if UI.scroll > top then UI.scroll = top end
  if UI.scroll < 0 then UI.scroll = 0 end
  local view = R.view
  local topVal = count > 0 and view[1].v or 1
  if topVal <= 0 then topVal = 1 end
  local me = UnitGUID("player")
  for i = 1, rows do
    local row = UI.rows[i]
    if row then
      local a = view[UI.scroll + i]
      if a then
        local cat = a.cat[c]
        row:Show()
        row.guid = a.guid
        local rank = UI.scroll + i
        local rate = floor(R.rate(set, cat) + 0.5)
        local pct = R.percent(a.v, kind == "time" and dur or total)
        local tot = floor(cat.total)
        if row.cRank ~= rank or row.cName ~= a.name then
          row.cRank, row.cName = rank, a.name
          row.left:SetText(rank .. ". " .. a.name)
        end
        local dmgCat, healCat = a.cat[1], a.cat[2]
        local dTot, hTot = floor(dmgCat.total), floor(healCat.total)
        local dRate = cols and floor(R.rate(set, dmgCat) + 0.5) or 0
        local hRate = cols and floor(R.rate(set, healCat) + 0.5) or 0
        local extra = cols and (dTot + hTot * 4096 + dRate * 7 + hRate * 13) or 0
        if row.cTot ~= tot or row.cRate ~= rate or row.cPct ~= pct or row.cMode ~= mode or row.cExtra ~= extra or row.cOpt ~= optKey then
          row.cTot, row.cRate, row.cPct, row.cMode, row.cExtra, row.cOpt = tot, rate, pct, mode, extra, optKey
          if cols then
            -- damage and healing side by side: total, per second and share of the group (the rate modes lead with the rate)
            if dTot > 0 then
              row.c1:SetText(valueText(dTot, dRate, R.percent(dmgCat.total, set.tot[1]), byRate, colFit))
              if row.cD ~= true then row.cD = true; row.c1:SetTextColor(DMG_COLOR[1], DMG_COLOR[2], DMG_COLOR[3]) end
            else
              row.c1:SetText("-")
              if row.cD ~= false then row.cD = false; row.c1:SetTextColor(DIM_COLOR[1], DIM_COLOR[2], DIM_COLOR[3]) end
            end
            if hTot > 0 then
              row.c2:SetText(valueText(hTot, hRate, R.percent(healCat.total, set.tot[2]), byRate, colFit))
              if row.cH ~= true then row.cH = true; row.c2:SetTextColor(HEAL_COLOR[1], HEAL_COLOR[2], HEAL_COLOR[3]) end
            else
              row.c2:SetText("-")
              if row.cH ~= false then row.cH = false; row.c2:SetTextColor(DIM_COLOR[1], DIM_COLOR[2], DIM_COLOR[3]) end
            end
          elseif kind == "count" then
            row.right:SetText(tot .. " (" .. pct .. "%)")
          elseif kind == "time" then
            row.right:SetText(R.clock(cat.total) .. " (" .. pct .. "%)")
          else
            row.right:SetText(valueText(tot, rate, pct, byRate, rightFit))
          end
        end
        if row.cTop ~= topVal then row.cTop = topVal; row.bar:SetMinMaxValues(0, topVal) end
        row.bar:SetValue(a.v)
        if row.cClass ~= a.class or row.cPlayer ~= a.player then
          row.cClass, row.cPlayer = a.class, a.player
          local r, g, b = actorColor(a)
          local k = 0.85                                 -- pale classes are darkened so the white text on them stays readable
          local lum = 0.3 * r + 0.59 * g + 0.11 * b
          if lum * k > 0.42 then k = 0.42 / lum end
          row.bar:SetStatusBarColor(r * k, g * k, b * k, 0.95)
        end
        local mine = a.guid == me
        if row.cMine ~= mine then
          row.cMine = mine
          if mine then row.left:SetTextColor(1, 0.9, 0.4) else row.left:SetTextColor(1, 1, 1) end
        end
      else
        row.guid = nil
        if row.cName ~= nil then row.cRank, row.cName = nil, nil; row.left:SetText("") end      -- a hidden bar keeps no name of the player it showed
        row:Hide()
      end
    end
  end
  -- scroll thumb
  local tkey = count > rows and (rows * 1000 + count * 10 + UI.scroll) or 0
  if tkey ~= UI.thumbKey then
    UI.thumbKey = tkey
    if tkey == 0 then
      thumb:Hide()
    else
      local trackH = rows * opts.barH
      local th = max(8, floor(trackH * rows / count))
      local off = floor((trackH - th) * UI.scroll / (count - rows))
      thumb:ClearAllPoints()
      thumb:SetPoint("TOPRIGHT", main, "TOPRIGHT", -2, -(topY() + off))
      thumb:SetSize(2, th)
      thumb:Show()
    end
  end
  -- title and footer
  local title
  if UI.flashText and GetTime() < UI.flashUntil then
    title = UI.flashText
  else
    UI.flashText = nil
    title = MODE_TITLES[mode] .. " - " .. fightTitle(sel)
    local maxc = floor((opts.width - 20) / 4.6)      -- the title ends at the buttons: a longer one is cut with an ellipsis (the hover card of the title has the whole name)
    if #title > maxc then title = title:sub(1, maxc - 3) .. "..." end
  end
  if title ~= lastTitle then lastTitle = title; titleText:SetText(title) end
  local dropped = CombatDroppedCount()
  local foot = "No fight yet"
  if set then
    local totTxt = kind == "count" and ("Total " .. floor(total)) or (kind == "time" and "Activity" or ("Total " .. AbbreviateNumber(total) .. (byRate and "/s" or "")))
    foot = totTxt .. "  " .. count .. " shown  " .. R.clock(dur)
  end
  if set and set.over > 0 then foot = foot .. "  (+" .. set.over .. " not tracked)" end
  if (c == 2 or c == 4) and set then foot = foot .. "  gross healing" end   -- heal events carry no effective amount: overheal cannot be separated
  if dropped > 0 then foot = foot .. "  dropped " .. dropped end
  if foot ~= UI.lastFoot then UI.lastFoot = foot; footer:SetText(foot) end
  if count == 0 then
    empty:SetText(EMPTY_MSG[mode]); empty:Show()
  else
    empty:Hide()
  end
  -- hint: other players' events do not seem to arrive (the window grows by one line)
  local hintOn = R.groupHint()
  if hintOn ~= UI.hintOn then
    UI.hintOn = hintOn
    if hintOn then hint:Show() else hint:Hide() end
    layoutRows()
  end
  -- activity graph window (damage or healing of the current mode; other modes have none)
  if opts.graph then
    if not mainGraph.frame:IsShown() then mainGraph.frame:Show() end
    if set and set.gs and c <= 4 then
      local heal = c == 2 or c == 4
      drawGraph(mainGraph, set.gs[c], set.gmax, set.gbw, R.MODE_NAMES[c], heal and 0.35 or 0.95, heal and 0.9 or 0.55, heal and 0.45 or 0.3)
    elseif set and set.kind == "overall" then
      drawGraph(mainGraph, nil, 1, 1, "No graph for the Overall set")
    else
      drawGraph(mainGraph, nil, 1, 1, c <= 4 and "No fight yet" or "No graph for this mode")
    end
  end
  if pop:IsShown() then UI.refreshFightList() end
  if menu:IsShown() then UI.fillMenu(UI.menuKind) end
  if UI.dSet then UI.detailDirty = true end      -- the detail window redraws in its own callback (its own time budget)
  if UI.followData then UI.followData() end      -- so do the death log, and graph windows (windows.lua)
  if UI.hover and UI.hover.guid then showTip(UI.hover) end
  UI.refreshing = false
end

main:SetScript("OnUpdate", function()
  if R.dirty or UI.refreshing then UI.refresh() end
end)
main:SetUpdateRate(0.25)
main:SetScript("OnShow", function() R.dirty = true end)

function UI.setShown(v)
  opts.shown = v and true or false
  if v then
    main:Show(); R.dirty = true
    if opts.graph then mainGraph.frame:Show() end
  else
    main:Hide(); detail:Hide(); pop:Hide(); menu:Hide(); mainGraph.frame:Hide(); GameTooltip:Hide()
    if UI.hideAux then UI.hideAux() end
  end
end

-- a value column option changed (opts.showTotal / showRate / showPercent): at least one stays on, the rows redraw
function UI.valueOpt(key)
  if not (opts.showTotal or opts.showRate or opts.showPercent) then opts[key == "showTotal" and "showRate" or "showTotal"] = true end
  R.dirty = true
end

function UI.applyLayout()
  layoutRows()
  R.dirty = true
end

-- ------------------------------------------------------------------ resize grip (bottom right corner)
-- The widget API has no sizing call, so the grip is a small MOVABLE frame: while the player drags it (StartMoving captures the pointer until the
-- button is released) the window size follows its position: width from the grip's right edge, rows from its bottom edge. The window keeps its
-- top-left corner. Both are saved (opts.width, opts.rows).
local grip = CreateFrame("Button", "RecountGrip", main)
grip:SetSize(10, 10)
grip:SetFrameLevel(8)
grip:SetBackgroundColor(0, 0, 0, 0)
do
  local gi = CreateFrame("Frame", nil, grip)
  gi:SetSize(10, 10)
  gi:SetPoint("CENTER", grip, "CENTER", 0, 0)
  if pcall(gi.SetSkin, gi, "icon:grip") then gi:SetBackgroundColor(0.7, 0.7, 0.7, 0.9); grip.ic = gi else gi:Hide(); grip:SetBackgroundColor(0.45, 0.45, 0.45, 0.7) end
end
grip:SetMovable(true)
grip:SetClampedToScreen(true)
grip:EnableMouse(true)
grip:RegisterForDrag("LeftButton")
UI.grip = grip
local function seatGrip()
  grip:ClearAllPoints()
  grip:SetPoint("BOTTOMRIGHT", main, "BOTTOMRIGHT", -1, 1)
end
seatGrip()

local function followGrip()
  local l, t = main:GetLeft(), main:GetTop()
  local gr, gb = grip:GetRight(), grip:GetBottom()
  if not (l and t and gr and gb) then return end
  local s = opts.scale
  local w = floor((gr - l) / s + 1.5)     -- the grip sits 1 unit inside the corner
  local rows = floor(((t - gb + 1) / s - topY() - 1 - FOOT_H - (UI.hintOn and HINT_H or 0)) / opts.barH)
  if w < R.MIN_W then w = R.MIN_W elseif w > R.MAX_W then w = R.MAX_W end
  if rows < 3 then rows = 3 elseif rows > MAXROWS then rows = MAXROWS end
  if w ~= opts.width or rows ~= opts.rows then
    opts.width, opts.rows = w, rows
    layoutRows()
    R.dirty = true
  end
end
UI.followGrip = followGrip

grip:SetScript("OnDragStart", function(self)
  if opts.locked then return end
  UI.movedAt = GetTime()
  local l, t = main:GetLeft(), main:GetTop()
  if not (l and t) then return end
  main:ClearAllPoints()
  main:SetPoint("TOPLEFT", UIParent, "BOTTOMLEFT", l, t)    -- the top-left corner stays put while the size changes
  grip:StartMoving()
  grip:SetScript("OnUpdate", followGrip)
  grip:SetUpdateRate(0.05)
end)
grip:SetScript("OnDragStop", function(self)
  grip:StopMovingOrSizing()
  grip:SetScript("OnUpdate", nil)
  followGrip()
  seatGrip()
  savePosition()
  R.dirty = true
end)
grip:SetScript("OnEnter", function(self)
  GameTooltip:SetOwner(self, "ANCHOR_TOPLEFT")
  if grip.ic then grip.ic:SetBackgroundColor(1, 0.9, 0.45, 1) end
  GameTooltip:SetText("Drag to resize", GOLD[1], GOLD[2], GOLD[3])
  GameTooltip:AddLine("Changes the width and the number of rows. Locked windows have no grip.", 0.85, 0.85, 0.85)
  GameTooltip:Show()
end)
grip:SetScript("OnLeave", function() if grip.ic then grip.ic:SetBackgroundColor(0.7, 0.7, 0.7, 0.9) end GameTooltip:Hide() end)
grip:SetScript("OnClick", function() end)
UI.clickables[#UI.clickables + 1] = grip

paintLock()
if not opts.moveHint and opts.shown then opts.moveHint = true; flash("Drag the title bar to move this window") end
UI.fightSel = (opts.fight == "last" or opts.fight == "overall") and opts.fight or "current"
layoutRows()
if opts.shown then main:Show() else main:Hide() end
if opts.graph then mainGraph.frame:Show(); btnGraph.label:SetText("g") end
