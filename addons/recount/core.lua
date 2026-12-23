-- Recount (Charter port): data model.
-- An independent Recount-style meter written for this client against the Charter addon API. It is NOT the World of Warcraft addon.
--
-- Everything is numeric/string-keyed and pooled: after warm-up an event allocates nothing (no tables, no string building).
--   set   = one fight (or the overall set): actors keyed by unit id, totals per category
--   actor = one friendly unit (player, group member, or a pet when pets are not merged), 4 categories
--   cat   = Damage(1), Healing(2), Damage Taken(3), Healing Received(4), Absorbed(5), Interrupts(6), Deaths(7): total, hits, crits,
--           misses, active time, per-ability records and per-target records (for categories 3, 4 and 5 the "target" is the SOURCE
--           of the damage/heal/shield; for Deaths the ability is the killing blow and the "target" the killer)
--   rec   = one ability or one target: total, hits, crits, min, max, miss/dodge/parry/resist
-- Display modes (R.MODE_*) are views on categories: DPS and HPS are the damage and healing categories ranked by per-second rate.
-- Absorbs: a shield that soaks damage arrives as "absorb". They are counted as HEALING (a design decision of this addon):
--   Healing Received of the shielded unit always; Healing (done) of the source only when the source is friendly too
--   (a friend casting a shield). The server does not say who owns a shield, so a hostile source is the attacker and gets no credit.
--   The Absorbs mode (category 5) lists the damage each shielded unit had soaked, nothing more.
-- Interrupts: a "miss" event with the interrupted flag (4096): credited to a friendly source that interrupted a non-friendly unit.
-- Deaths are DERIVED (UnitIsDead of player and party members flipping to dead while a fight runs); the killer is the last damage taken
--   within 5 seconds. The server sends no death event.
-- NOT available from the API (not faked here): overheal, dispels, threat.

Recount = Recount or {}
local R = Recount

local GetTime, CombatGetUnitInfo = GetTime, CombatGetUnitInfo
local pairs, ipairs, type, tostring = pairs, ipairs, type, tostring
local floor = math.floor
local tinsert, tremove, tsort = table.insert, table.remove, table.sort

-- Display modes. 1-9 are the earlier ones (saved variables stay valid); each maps to a category and may rank by per-second rate.
-- Categories 8 (Friendly Fire) and 9 (Interrupted) are recorded like the others. Category 10 (Activity) stores SECONDS: its total is the time the
-- actor spent acting (any damage or healing of his own, gaps over ACTIVE_GAP excluded); it has no ability or target records.
R.MODE_NAMES = { "Damage", "Healing", "Damage Taken", "Healing Received", "DPS", "HPS", "Absorbs", "Interrupts", "Deaths", "Interrupted", "Activity", "Friendly Fire" }
R.MODE_SHORT = { "damage", "healing", "taken", "received", "dps", "hps", "absorbs", "interrupts", "deaths", "interrupted", "activity", "friendlyfire" }
R.MODE_CAT   = { 1, 2, 3, 4, 1, 2, 5, 6, 7, 9, 10, 8 }
R.MODE_RATE  = { false, false, false, false, true, true, false, false, false, false, false, false }
-- how the numbers of a category read: "dmg" and "heal" are amounts (with a per-second rate), "count" are events, "time" is seconds
R.CAT_KIND   = { "dmg", "heal", "dmg", "heal", "heal", "count", "count", "dmg", "count", "time" }
R.NMODES = 12
R.NCAT = 10
local NCAT = 10
local MODE_CAT, MODE_RATE = R.MODE_CAT, R.MODE_RATE

-- caps (memory): kept small so a long session stays cheap
R.MAX_ACTORS = 64      -- per set; more are counted in set.over and not shown
R.MAX_AB = 32          -- abilities per category per actor; the rest fall into "Other"
R.MAX_TG = 16          -- targets (or sources) per category per actor; the rest fall into "Other"
R.MAX_HISTORY = 10     -- finished fights kept (the newest is "Last")
R.MAX_UNITS = 512      -- cached unit infos
R.ACTIVE_GAP = 3.0     -- seconds: a pause longer than this is not "active time"
R.GRAPH_BUCKETS = 120  -- activity graph: buckets per fight (the bucket width doubles when a fight outgrows them)
R.MAX_SERIES = 12      -- players per fight that get their own activity series
R.MIN_W, R.MAX_W = 250, 600   -- window width limits (resize)
R.MAX_SUB = 8          -- abilities kept per target record (the "Damaged Who" lower half); the rest fall into "Other"
R.LOG_N = 32           -- combat log ring per player: the last events taken or received (death log source)
R.HP_N = 64            -- health samples per player (4 a second while a fight runs)
R.DEATH_N, R.DEATH_WINDOW, R.MAX_DEATHS = 25, 15, 5   -- death log: last 25 actions, at most 15 s before the death, 5 deaths kept per player and set
R.LIVE_N = 12          -- one-second slots of the live (10 s) graph ring

local MAX_ACTORS, MAX_AB, MAX_TG, MAX_HISTORY, MAX_UNITS, ACTIVE_GAP = R.MAX_ACTORS, R.MAX_AB, R.MAX_TG, R.MAX_HISTORY, R.MAX_UNITS, R.ACTIVE_GAP
local NB, MAX_SERIES = R.GRAPH_BUCKETS, R.MAX_SERIES
local OTHER, ATTACK, UNKNOWN = "~other", "attack", "~unknown"
R.OTHER, R.ATTACK, R.UNKNOWN = OTHER, ATTACK, UNKNOWN

-- ------------------------------------------------------------------ options (saved variables)
local DEFAULTS = {
  mode = 1, fight = "current", merge = true, columns = true, locked = false, shown = true,
  scale = 1, barH = 14, rows = 10, activeTime = true, graph = false, width = 320, totalBar = true, moveHint = false,
  showTotal = true, showRate = true, showPercent = true,
}
local function applyDefaults(db)
  for k, v in pairs(DEFAULTS) do if db[k] == nil then db[k] = v end end
  if type(db.mode) ~= "number" or db.mode < 1 or db.mode > R.NMODES then db.mode = 1 end
  if type(db.width) ~= "number" or db.width < R.MIN_W or db.width > R.MAX_W then db.width = 320 end
  db.width = floor(db.width)
  db.graph = db.graph == true
  db.columns = db.columns ~= false
  db.mode = floor(db.mode)
  if db.fight ~= "current" and db.fight ~= "last" and db.fight ~= "overall" then db.fight = "current" end
  if type(db.scale) ~= "number" or db.scale < 0.5 or db.scale > 2 then db.scale = 1 end
  if type(db.barH) ~= "number" or db.barH < 10 or db.barH > 32 then db.barH = 14 end
  if type(db.rows) ~= "number" or db.rows < 3 or db.rows > 30 then db.rows = 10 end
  db.rows = floor(db.rows); db.barH = floor(db.barH)
  db.totalBar = db.totalBar ~= false
  db.showTotal = db.showTotal ~= false; db.showRate = db.showRate ~= false; db.showPercent = db.showPercent ~= false
  if not (db.showTotal or db.showRate or db.showPercent) then db.showTotal = true end   -- a row always shows something
  return db
end
RecountDB = applyDefaults(type(RecountDB) == "table" and RecountDB or {})
R.opts = RecountDB
local opts = RecountDB

-- ------------------------------------------------------------------ pools
R.created = { actors = 0, recs = 0 }     -- objects ever built (a steady state builds none: tests assert this stops growing)
local created = R.created
local recPool, recN = {}, 0
local function takeRec()
  if recN > 0 then
    local r = recPool[recN]; recPool[recN] = nil; recN = recN - 1
    return r
  end
  created.recs = created.recs + 1
  return { key = nil, total = 0, hits = 0, crits = 0, critTotal = 0, min = 0, max = 0, hmin = 0, hmax = 0, cmin = 0, cmax = 0,
           miss = 0, dodge = 0, parry = 0, resist = 0, act = 0, sub = nil, subN = 0 }
end
local function freeRec(r)
  r.key = nil; r.total = 0; r.hits = 0; r.crits = 0; r.critTotal = 0; r.min = 0; r.max = 0
  r.hmin = 0; r.hmax = 0; r.cmin = 0; r.cmax = 0
  r.miss = 0; r.dodge = 0; r.parry = 0; r.resist = 0; r.act = 0
  local sub = r.sub
  if sub then
    for k, s in pairs(sub) do                      -- the abilities of a target record (kept with the record: pooled together)
      s.key = nil; s.total = 0; s.hits = 0; s.crits = 0; s.min = 0; s.max = 0; s.act = 0
      recN = recN + 1; recPool[recN] = s; sub[k] = nil
    end
    r.subN = 0
  end
  recN = recN + 1; recPool[recN] = r
end

local actorPool, actorN = {}, 0
local LIVE_N = R.LIVE_N
local function newCat(live)
  local c = { total = 0, hits = 0, crits = 0, miss = 0, dodge = 0, parry = 0, resist = 0, active = 0, last = 0, first = 0,
              ab = {}, abN = 0, tg = {}, tgN = 0 }
  if live then      -- damage and healing keep a ring of one-second slots for the live graph (ls = the second a slot holds, lv = its amount)
    c.ls, c.lv = {}, {}
    for i = 1, LIVE_N do c.ls[i] = 0; c.lv[i] = 0 end
  end
  return c
end
local function takeActor()
  if actorN > 0 then
    local a = actorPool[actorN]; actorPool[actorN] = nil; actorN = actorN - 1
    return a
  end
  created.actors = created.actors + 1
  return { guid = nil, name = nil, class = nil, player = false, v = 0, lhT = nil, lhAb = nil, lhSrc = nil, gs = nil, deaths = nil,
           cat = { newCat(true), newCat(true), newCat(), newCat(), newCat(), newCat(), newCat(), newCat(), newCat(), newCat() } }
end
local function freeActor(a)
  for c = 1, NCAT do
    local cat = a.cat[c]
    for k, r in pairs(cat.ab) do freeRec(r); cat.ab[k] = nil end
    for k, r in pairs(cat.tg) do freeRec(r); cat.tg[k] = nil end
    cat.total = 0; cat.hits = 0; cat.crits = 0; cat.miss = 0; cat.dodge = 0; cat.parry = 0; cat.resist = 0
    cat.active = 0; cat.last = 0; cat.first = 0; cat.abN = 0; cat.tgN = 0
    if cat.ls then for i = 1, LIVE_N do cat.ls[i] = 0; cat.lv[i] = 0 end end
  end
  a.guid = nil; a.name = nil; a.class = nil; a.player = false; a.v = 0
  a.lhT = nil; a.lhAb = nil; a.lhSrc = nil; a.gs = nil; a.deaths = nil
  actorN = actorN + 1; actorPool[actorN] = a
end

-- ------------------------------------------------------------------ sets
local function newSeries()
  local s = {}
  for i = 1, NB do s[i] = 0 end
  return s
end

-- A fight carries an activity graph: per-second buckets (gs[c], c = 1..4) of the whole group, and one series per player for the first
-- MAX_SERIES players. The overall set has none. The bucket width (gbw seconds) doubles when a fight is longer than NB buckets.
-- The first enemy of a fight, as the fight list names it: a long name is cut with an ellipsis (ASCII "..." so every font has it)
local ENEMY_MAX = 24
local function clipName(name)
  if #name > ENEMY_MAX then return name:sub(1, ENEMY_MAX - 3) .. "..." end
  return name
end
R.ENEMY_MAX = ENEMY_MAX

local function newSet(id, startTime, kind)
  if kind ~= "overall" then R.onCombat = R.scanCombat end    -- until the fight knows its first enemy every event goes through the scanner (see R.scanCombat)
  local s = { id = id, start = startTime or 0, lastT = startTime or 0, dur = 0, kind = kind or "fight", dead = false,
              actors = {}, list = {}, n = 0, over = 0, tot = { 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }, sub = kind ~= "overall",
              gs = nil, gbw = 1, gmax = 1, nSeries = 0, gi = 1, gt0 = 0, gt1 = 0,
              -- the first enemy (the first creature we hit or that hit us): enemy = full name, ename = clipped for labels; the scanner stays on until a NAME is known
              enemy = nil, ename = nil }
  if s.kind ~= "overall" then s.gs = { newSeries(), newSeries(), newSeries(), newSeries() } end
  return s
end

local function halve(s)
  local h = NB / 2
  for i = 1, h do s[i] = s[2 * i - 1] + s[2 * i] end
  for i = h + 1, NB do s[i] = 0 end
end
local function rebin(set)
  for c = 1, 4 do halve(set.gs[c]) end
  for i = 1, set.n do
    local g = set.list[i].gs
    if g then for c = 1, 4 do halve(g[c]) end end
  end
  set.gbw = set.gbw * 2
  set.gmax = floor((set.gmax + 1) / 2)
end

-- Index of the bucket of time t. The current bucket's time span is cached in the set (gt0 <= t < gt1 -> gi) so most events skip this.
local function bucketIdx(set, t)
  local bw = set.gbw
  local idx = floor((t - set.start) / bw) + 1
  if idx < 1 then idx = 1 end
  while idx > NB do rebin(set); bw = set.gbw; idx = floor((t - set.start) / bw) + 1 end
  if idx > set.gmax then set.gmax = idx end
  set.gi = idx
  set.gt0 = set.start + (idx - 1) * bw
  set.gt1 = set.gt0 + bw
  return idx
end

local function releaseSet(set)
  if set == nil or set.dead then return end
  set.dead = true
  for i = 1, set.n do freeActor(set.list[i]); set.list[i] = nil end
  for k in pairs(set.actors) do set.actors[k] = nil end
  set.n = 0
end
R.releaseSet = releaseSet
R.newSet = newSet

R.curr = nil                      -- the live fight, or nil
R.overall = newSet(0, 0, "overall")
R.history = {}                    -- finished fights, newest first (history[1] is "Last")
R.dirty = true                    -- the UI redraws when this is set (at most 4 times a second)
R.dropped = 0
R.liveOn = false                  -- a live graph window is open: the one-second ring is fed
R.ffSeen = false                  -- a friend-on-friend damage event was recorded (the Friendly Fire mode is listed only then)

-- ------------------------------------------------------------------ units
local units, unitN = {}, 0
local petKey = {}
R.units = units

local function unitOf(guid)
  if guid == nil then return nil end
  local u = units[guid]
  if u then return u end
  local name, class, isPlayer, isGroup, isPet, owner = CombatGetUnitInfo(guid)
  if not name then return nil end
  if unitN >= MAX_UNITS then for k in pairs(units) do units[k] = nil end unitN = 0 end
  u = { name = name, class = class, player = isPlayer and true or false, group = isGroup and true or false,
        pet = isPet and true or false, owner = owner, friend = (isPlayer or isGroup or isPet) and true or false }
  units[guid] = u; unitN = unitN + 1
  return u
end

-- Returns the key to account on, the unit info of the account holder, and whether a pet was folded into its owner.
local function resolve(guid)
  local u = unitOf(guid)
  if u == nil then return nil, nil, false end
  if u.pet and opts.merge and u.owner then
    local ou = unitOf(u.owner)
    if ou then return u.owner, ou, true end
  end
  return guid, u, false
end

-- ------------------------------------------------------------------ accounting (hot path: no allocation after warm-up)
local function getActor(set, key, u)
  local a = set.actors[key]
  if a then return a end
  if set.n >= MAX_ACTORS then set.over = set.over + 1; return nil end
  a = takeActor()
  a.guid = key; a.name = u.name; a.class = u.class; a.player = u.player
  set.n = set.n + 1; set.list[set.n] = a; set.actors[key] = a
  if set.gs and set.nSeries < MAX_SERIES then
    set.nSeries = set.nSeries + 1
    a.gs = { newSeries(), newSeries(), newSeries(), newSeries() }
  end
  return a
end

local function getRec(map, countKey, cat, cap, key)
  local r = map[key]
  if r then return r end
  if cat[countKey] >= cap then
    r = map[OTHER]
    if r then return r end
    key = OTHER
  end
  r = takeRec()
  r.key = key
  map[key] = r
  cat[countKey] = cat[countKey] + 1
  return r
end

-- the abilities under one target record (the lower half of "Damaged Who"): capped, the rest in "Other"
local MAX_SUB = R.MAX_SUB
local function subRec(r, abKey)
  local sub = r.sub
  if not sub then sub = {}; r.sub = sub end
  local s = sub[abKey]
  if s then return s end
  if r.subN >= MAX_SUB then
    s = sub[OTHER]
    if s then return s end
    abKey = OTHER
  end
  s = takeRec()
  s.key = abKey
  sub[abKey] = s
  r.subN = r.subN + 1
  return s
end

local function addTo(cat, abKey, tgKey, amount, crit, t, withSub)
  cat.total = cat.total + amount
  cat.hits = cat.hits + 1
  if crit then cat.crits = cat.crits + 1 end
  local d = 0
  local last = cat.last
  if last > 0 then
    d = t - last
    if d > 0 and d <= ACTIVE_GAP then cat.active = cat.active + d else d = 0 end
  else
    cat.first = t
  end
  cat.last = t
  local r = cat.ab[abKey] or getRec(cat.ab, "abN", cat, MAX_AB, abKey)
  if r.hits == 0 or amount < r.min then r.min = amount end
  if amount > r.max then r.max = amount end
  r.total = r.total + amount; r.hits = r.hits + 1
  if crit then
    r.crits = r.crits + 1; r.critTotal = r.critTotal + amount
    if r.crits == 1 or amount < r.cmin then r.cmin = amount end
    if amount > r.cmax then r.cmax = amount end
  else
    if r.hits - r.crits == 1 or amount < r.hmin then r.hmin = amount end     -- normal hits only (the outcome table of the detail window)
    if amount > r.hmax then r.hmax = amount end
  end
  r = cat.tg[tgKey] or getRec(cat.tg, "tgN", cat, MAX_TG, tgKey)
  r.total = r.total + amount; r.hits = r.hits + 1
  if crit then r.crits = r.crits + 1 end
  if d > 0 then r.act = r.act + d end                       -- time spent on this target: the seconds since the previous hit, booked on the target hit now
  if withSub then
    local sub = r.sub
    local s = sub and sub[abKey] or subRec(r, abKey)
    if s.hits == 0 or amount < s.min then s.min = amount end
    if amount > s.max then s.max = amount end
    s.total = s.total + amount; s.hits = s.hits + 1
    if crit then s.crits = s.crits + 1 end
  end
end

local function addMiss(cat, abKey, tgKey, dodge, parry, resist)
  cat.miss = cat.miss + 1
  if dodge then cat.dodge = cat.dodge + 1 end
  if parry then cat.parry = cat.parry + 1 end
  if resist then cat.resist = cat.resist + 1 end
  local r = getRec(cat.ab, "abN", cat, MAX_AB, abKey)
  r.miss = r.miss + 1
  if dodge then r.dodge = r.dodge + 1 end
  if parry then r.parry = r.parry + 1 end
  if resist then r.resist = r.resist + 1 end
end

local function account(set, key, u, c, abKey, tgKey, amount, crit, t)
  local a = set.actors[key] or getActor(set, key, u)
  if not a then return end
  local cats = a.cat
  local cat = cats[c]
  addTo(cat, abKey, tgKey, amount, crit, t, set.sub and c <= 4)
  set.tot[c] = set.tot[c] + amount
  if c <= 4 then
    local gs = set.gs
    if gs then
      local idx
      if t >= set.gt0 and t < set.gt1 then idx = set.gi else idx = bucketIdx(set, t) end
      local s = gs[c]
      s[idx] = s[idx] + amount
      local g = a.gs
      if g then s = g[c]; s[idx] = s[idx] + amount end
    end
    if c <= 2 then
      -- activity (seconds acting, damage and healing together) and the one-second ring of the live graph (fights only)
      local k = cats[10]
      local l = k.last
      if l > 0 then
        local d = t - l
        if d > 0 and d <= ACTIVE_GAP then k.total = k.total + d end
      end
      k.last = t
      if R.liveOn then      -- only while a live (10 s) graph window is open: nothing else reads the ring
        local sec = floor(t)
        local i = sec % LIVE_N + 1
        local ls = cat.ls
        if ls[i] ~= sec then ls[i] = sec; cat.lv[i] = 0 end
        cat.lv[i] = cat.lv[i] + amount
      end
    elseif c == 3 then a.lhT = t; a.lhAb = abKey; a.lhSrc = tgKey end   -- the last damage taken: the killing blow if the unit dies now
  end
  if t > set.lastT then set.lastT = t end
end

-- the Overall set: totals, activity and the ability / target records only (no graph series, live ring, per-target abilities or last-hit memory)
local function accountO(set, key, u, c, abKey, tgKey, amount, crit, t)
  local a = set.actors[key] or getActor(set, key, u)
  if not a then return end
  local cats = a.cat
  addTo(cats[c], abKey, tgKey, amount, crit, t, false)
  set.tot[c] = set.tot[c] + amount
  if c <= 2 then
    local k = cats[10]
    local l = k.last
    if l > 0 then
      local d = t - l
      if d > 0 and d <= ACTIVE_GAP then k.total = k.total + d end
    end
    k.last = t
  end
end

local function accountMiss(set, key, u, c, abKey, tgKey, dodge, parry, resist, t)
  local a = set.actors[key] or getActor(set, key, u)
  if not a then return end
  addMiss(a.cat[c], abKey, tgKey, dodge, parry, resist)
  if t > set.lastT then set.lastT = t end
end

-- ------------------------------------------------------------------ combat log ring and health samples (the death log)
-- One ring per player (you and your party; at most 8): the last LOG_N damage and heal events he took or received, and HP_N health samples.
-- They are fixed arrays made once. A death copies the last DEATH_N entries of the last DEATH_WINDOW seconds into a record (made at the death only).
local LOG_N, HP_N = R.LOG_N, R.HP_N
local logs, logCount = {}, 0
R.logs = logs
function R.clearLogs() for k in pairs(logs) do logs[k] = nil end logCount = 0 end
local function logFor(key)
  local lg = logs[key]
  if lg then return lg end
  if logCount >= 8 then for k in pairs(logs) do logs[k] = nil end logCount = 0 end
  lg = { n = 0, t = {}, a = {}, s = {}, b = {}, hn = 0, ht = {}, hf = {} }
  for i = 1, LOG_N do lg.t[i] = 0; lg.a[i] = 0; lg.s[i] = ""; lg.b[i] = "" end
  for i = 1, HP_N do lg.ht[i] = 0; lg.hf[i] = 1 end
  logs[key] = lg; logCount = logCount + 1
  return lg
end

local function petAbKey(ab)
  local k = petKey[ab]
  if not k then k = "pet:" .. ab; petKey[ab] = k end
  return k
end

-- One COMBAT_EVENT. Arguments are the event's own (see API.md in the Lua API docs). Flag bits: 1/2/4 source is you / a party member / a pet, 8/16/32 the same for the destination,
-- 64 = third party, 128 = neither side is in your party (never recorded, only counted).
local band = bit32.band
local nSelf, seenOther = 0, false   -- events that involve only you / your pets, and whether any event with a group member or a third party on either side was seen
local fc = {}      -- events by flag value: who they involve (the Developer-style counters of /recount debug)
function R.resetHint() nSelf, seenOther = 0, false; for k in pairs(fc) do fc[k] = nil end end
-- events that involve you or your pets, party members, and other players (never recorded): summed from the flag counts
function R.counts()
  local s, p, o = 0, 0, 0
  for f, n in pairs(fc) do
    if f % 256 >= 128 then o = o + n elseif f % 2 == 1 or f % 16 >= 8 then s = s + n else p = p + n end
  end
  return s, p, o
end
function R.hintCounts() return nSelf, seenOther end
local function onCombat(src, dst, kind, amount, ability, crit, flags, t)
  if not seenOther then    -- once any group-member / third-party event has been seen the hint is off for good: nothing more to count
    if band(flags, 18) ~= 0 then seenOther = true else nSelf = nSelf + 1 end   -- 18 = party member src (2) | party member dst (16)
  end
  -- Party scope. The host marks, per event and from the CURRENT party, which side is you (1 / 8), a party member (2 / 16) or a pet of
  -- either (4 / 32), so a member who joins mid-fight is recorded from that moment and one who leaves is not recorded any more (the row
  -- he already has stays until reset). Everybody else is never recorded: flag 128 (neither side in your party) is dropped here whatever
  -- the Developer setting says, and a non-party player on one side is only a name label on the other side's damage-taken list.
  fc[flags] = (fc[flags] or 0) + 1                                        -- event counts by flag value (summed by R.counts for /recount debug)
  if flags >= 128 and flags % 256 >= 128 then return end
  local curr = R.curr
  if curr == nil then return end
  local sk, su, spet = src, units[src], false
  if su == nil or (su.pet and opts.merge and su.owner) then sk, su, spet = resolve(src) end
  local dk, du = dst, units[dst]
  if du == nil or (du.pet and opts.merge and du.owner) then dk, du = resolve(dst) end
  local srcF = su ~= nil and flags % 8 ~= 0
  local dstF = du ~= nil and flags % 64 >= 8
  if not srcF and not dstF then return end
  local ab = ability or ATTACK
  local abKey = spet and petAbKey(ab) or ab
  local overall = R.overall
  if kind == "damage" then
    if srcF then
      local dn = du and du.name or "?"
      account(curr, sk, su, 1, abKey, dn, amount, crit, t); accountO(overall, sk, su, 1, abKey, dn, amount, crit, t)
    end
    if dstF then
      local sn = su and su.name or "?"
      account(curr, dk, du, 3, ab, sn, amount, crit, t); accountO(overall, dk, du, 3, ab, sn, amount, crit, t)
      if du.player then
        local lg = logs[dk] or logFor(dk)
        local n = lg.n
        local i = n % LOG_N + 1
        lg.n = n + 1
        lg.t[i] = t; lg.a[i] = -amount; lg.s[i] = sn; lg.b[i] = ab
      end
      if srcF and sk ~= dk then       -- a friend hurt a friend (a duel, a stray area effect): the Friendly Fire mode, on top of the damage above
        account(curr, sk, su, 8, abKey, du.name, amount, crit, t); accountO(overall, sk, su, 8, abKey, du.name, amount, crit, t)
        R.ffSeen = true
      end
    end
  elseif kind == "heal" then
    if srcF then
      local dn = du and du.name or "?"
      account(curr, sk, su, 2, abKey, dn, amount, crit, t); accountO(overall, sk, su, 2, abKey, dn, amount, crit, t)
    end
    if dstF then
      local sn = su and su.name or "?"
      account(curr, dk, du, 4, ab, sn, amount, crit, t); accountO(overall, dk, du, 4, ab, sn, amount, crit, t)
      if du.player then
        local lg = logs[dk] or logFor(dk)
        local n = lg.n
        local i = n % LOG_N + 1
        lg.n = n + 1
        lg.t[i] = t; lg.a[i] = amount; lg.s[i] = sn; lg.b[i] = ab
      end
    end
  elseif kind == "absorb" then
    if dstF then
      local sn = su and su.name or "?"
      account(curr, dk, du, 5, ab, sn, amount, false, t); accountO(overall, dk, du, 5, ab, sn, amount, false, t)
      account(curr, dk, du, 4, ab, sn, amount, false, t); accountO(overall, dk, du, 4, ab, sn, amount, false, t)
      if srcF then
        account(curr, sk, su, 2, abKey, du.name, amount, false, t); accountO(overall, sk, su, 2, abKey, du.name, amount, false, t)
      end
    end
  elseif kind == "miss" and (flags % 8192) >= 4096 then
    -- interrupted (avoid "interrupted"): credited to a friendly source that interrupted somebody who is not a friend (Interrupts);
    -- a friend who was interrupted by somebody who is not a friend is booked in Interrupted (who interrupted what)
    if srcF and not dstF then
      local dn = du and du.name or "?"
      account(curr, sk, su, 6, abKey, dn, 1, false, t); accountO(overall, sk, su, 6, abKey, dn, 1, false, t)
    elseif dstF and not srcF then
      local sn = su and su.name or "?"
      account(curr, dk, du, 9, ab, sn, 1, false, t); accountO(overall, dk, du, 9, ab, sn, 1, false, t)
    else
      return
    end
  elseif kind == "miss" then
    local dodge = (flags % 512) >= 256
    local parry = (flags % 1024) >= 512
    local resist = (flags % 2048) >= 1024
    if srcF then
      local dn = du and du.name or "?"
      accountMiss(curr, sk, su, 1, abKey, dn, dodge, parry, resist, t); accountMiss(overall, sk, su, 1, abKey, dn, dodge, parry, resist, t)
    end
    if dstF then
      local sn = su and su.name or "?"
      accountMiss(curr, dk, du, 3, ab, sn, dodge, parry, resist, t); accountMiss(overall, dk, du, 3, ab, sn, dodge, parry, resist, t)
    end
  else
    return
  end
  R.dirty = true
end
-- The first enemy of a fight: the other side of the first damage or miss event that has exactly one side in our group (a party member's hit,
-- our hit, or a hit on us; heals and friend-on-friend hits name nobody). A unit the client cannot name yet gives "Unknown" until a later
-- event names it. This wrapper is R.onCombat only from the start of a fight until the enemy has a name, so the steady state pays nothing.
local function scanCombat(src, dst, kind, amount, ability, crit, flags, t)
  onCombat(src, dst, kind, amount, ability, crit, flags, t)
  local curr = R.curr
  if curr == nil then return end
  if kind ~= "damage" and kind ~= "miss" then return end
  if flags >= 128 and flags % 256 >= 128 then return end
  local su, du = units[src], units[dst]
  local srcF = su ~= nil and flags % 8 ~= 0
  local dstF = du ~= nil and flags % 64 >= 8
  if srcF == dstF then return end
  local eu
  if srcF then eu = du else eu = su end
  local nm = eu and eu.name
  if nm then
    curr.enemy = nm; curr.ename = clipName(nm); R.onCombat = onCombat; R.dirty = true
  elseif curr.enemy == nil then
    curr.enemy = "Unknown"; curr.ename = "Unknown"; R.dirty = true
  end
end
R.scanCombat = scanCombat
R.onCombat = onCombat

-- ------------------------------------------------------------------ deaths (derived: there is no death event)
-- A death record (made once per death, never per event): when, the killing blow and who, and the last DEATH_N log entries of the last
-- DEATH_WINDOW seconds (oldest first: et = time, ea = signed amount (damage negative), es = source, eb = ability) plus the health samples of the same
-- window (ht = time, hf = fraction of maximum health). Times are on the GetTime clock; the window shows them relative to the death.
local DEATH_N, DEATH_WINDOW, MAX_DEATHS = R.DEATH_N, R.DEATH_WINDOW, R.MAX_DEATHS
local function makeDeath(guid, t, ab, who)
  local rec = { t = t, ab = ab, who = who, n = 0, et = {}, ea = {}, es = {}, eb = {}, hn = 0, ht = {}, hf = {} }
  local lg = logs[guid]
  if lg then
    local total = lg.n < LOG_N and lg.n or LOG_N
    local cnt = 0
    for k = 0, total - 1 do
      local i = (lg.n - 1 - k) % LOG_N + 1
      if lg.t[i] < t - DEATH_WINDOW then break end
      cnt = cnt + 1
      if cnt >= DEATH_N then break end
    end
    for j = cnt, 1, -1 do
      local i = (lg.n - j) % LOG_N + 1
      local n = rec.n + 1
      rec.n = n
      rec.et[n], rec.ea[n], rec.es[n], rec.eb[n] = lg.t[i], lg.a[i], lg.s[i], lg.b[i]
    end
    local hn = lg.hn < HP_N and lg.hn or HP_N
    local first = lg.hn - hn
    for j = 1, hn do
      local i = (first + j - 1) % HP_N + 1
      if lg.ht[i] >= t - DEATH_WINDOW then
        local n = rec.hn + 1
        rec.hn = n
        rec.ht[n], rec.hf[n] = lg.ht[i], lg.hf[i]
      end
    end
  end
  return rec
end

local function attachDeath(set, guid, rec)
  local a = set.actors[guid]
  if not a then return end
  local list = a.deaths
  if not list then list = {}; a.deaths = list end
  list[#list + 1] = rec
  if #list > MAX_DEATHS then tremove(list, 1) end
end

function R.onDeath(guid, t)
  local curr = R.curr
  if not curr then return end
  local u = unitOf(guid)
  if not u or not u.player then return end
  local ab, who = UNKNOWN, "Unknown"
  local a = curr.actors[guid]
  if a and a.lhT and t - a.lhT <= 5 and a.lhAb then ab = a.lhAb; who = a.lhSrc end
  account(curr, guid, u, 7, ab, who, 1, false, t)
  accountO(R.overall, guid, u, 7, ab, who, 1, false, t)
  local rec = makeDeath(guid, t, ab, who)
  attachDeath(curr, guid, rec)
  attachDeath(R.overall, guid, rec)
  R.dirty = true
end

-- Deaths are DERIVED. The poll looks at the unit tokens of you and your party: a death is a flip from "seen alive" to dead while a fight runs; the first
-- sighting of a unit never counts (it may have been dead for a while). The killer is the last damage the unit took within 5 seconds.
-- While a fight runs the same poll samples the health of those players (the health trace of the death log).
local TOKENS = { "player", "party1", "party2", "party3", "party4" }
local deadState, deadN = {}, 0
R.deadState = deadState
function R.clearDeadState() for k in pairs(deadState) do deadState[k] = nil end deadN = 0 end
function R.pollDeaths(t)
  local fighting = R.curr ~= nil
  for i = 1, #TOKENS do
    local tk = TOKENS[i]
    if UnitExists(tk) then
      local guid = UnitGUID(tk)
      if guid then
        local dead = UnitIsDead(tk) and true or false
        local prev = deadState[guid]
        if prev == nil then
          if deadN >= 64 then for k in pairs(deadState) do deadState[k] = nil end deadN = 0 end
          deadN = deadN + 1
        end
        deadState[guid] = dead
        if fighting then
          local lg = logs[guid] or logFor(guid)
          local n = lg.hn
          local j = n % HP_N + 1
          lg.hn = n + 1
          lg.ht[j] = t
          local mx = UnitHealthMax(tk)
          if mx and mx > 0 then lg.hf[j] = (dead and 0 or (UnitHealth(tk) or mx)) / mx else lg.hf[j] = dead and 0 or 1 end
        end
        if dead and prev == false then R.onDeath(guid, t) end
      end
    end
  end
end

-- ------------------------------------------------------------------ fights
function R.startFight(id, startTime)
  if R.curr then R.endFight(R.curr.id, R.curr.lastT - R.curr.start) end
  R.curr = newSet(id, startTime, "fight")
  R.dirty = true
end

function R.endFight(id, duration)
  local c = R.curr
  if not c then return end
  R.curr = nil
  if c.n == 0 then releaseSet(c); R.dirty = true; return end    -- a fight that recorded nothing of ours is not a fight: it must not replace the last one
  c.dur = duration or 0
  R.overall.dur = R.overall.dur + c.dur
  tinsert(R.history, 1, c)
  while #R.history > MAX_HISTORY do releaseSet(tremove(R.history)) end
  R.dirty = true
end

-- Seconds of a set: the fight length (first to last event, as the host reports it), live while the fight runs. Overall = sum of fights.
function R.setDuration(set)
  if set == nil then return 0 end
  if set.kind == "overall" then
    local d = set.dur
    local c = R.curr
    if c then d = d + (c.lastT - c.start) end
    return d
  end
  if set == R.curr then return set.lastT - set.start end
  return set.dur
end

-- Position (1 = newest finished) of a set in the history, or nil. Fight labels number the finished fights by it.
function R.historyIndex(set)
  local h = R.history
  for i = 1, #h do if h[i] == set then return i end end
  return nil
end

-- The selection that keeps pointing at one fight while newer fights push it down the list: -(fight id + 1).
function R.fightKey(set) return -(set.id + 1) end

-- sel: "current" (the live fight, else the newest finished one), "last" (newest finished), "overall", a history index (2..MAX_HISTORY),
-- or a negative fight key (R.fightKey: one finished fight by identity; nil once it has dropped out of the history)
function R.getSet(sel)
  if sel == "overall" then return R.overall end
  if sel == "last" then return R.history[1] end
  if type(sel) == "number" then
    if sel < 0 then
      local id, h = -sel - 1, R.history
      for i = 1, #h do if h[i].id == id then return h[i] end end
      return nil
    end
    return R.history[sel]
  end
  return R.currentSet()
end

-- "Current Fight": the running fight once it has recorded something, otherwise the newest finished one. A fight that has just begun (or whose
-- first events the meter ignores: not your group) is still empty, and the last fight stays on screen until the new one has data.
function R.currentSet()
  local c = R.curr
  if c and (c.n > 0 or R.history[1] == nil) then return c end
  return R.history[1] or c
end

-- true while "Current Fight" is the running fight (false: it shows the finished one)
function R.currentLive()
  return R.curr ~= nil and R.currentSet() == R.curr
end

function R.selectionLabel(sel)
  if sel == "overall" then return "Overall" end
  if sel == "last" then return "Last" end
  if type(sel) == "number" then
    if sel < 0 then local set = R.getSet(sel); local i = set and R.historyIndex(set); return i and ("#" .. i) or "gone" end
    return "#" .. sel
  end
  return R.currentLive() and "Current" or "Current (last)"
end

function R.reset()
  for i = #R.history, 1, -1 do releaseSet(tremove(R.history)) end
  releaseSet(R.overall)
  R.overall = newSet(0, 0, "overall")
  local c = R.curr
  if c then
    releaseSet(c)
    R.curr = newSet(c.id, c.start, "fight")
    R.curr.lastT = c.lastT
  end
  for k in pairs(units) do units[k] = nil end
  unitN = 0
  R.clearLogs()
  R.ffSeen = false
  R.dirty = true
end

-- ------------------------------------------------------------------ rates and views
-- Per-second value of one category of an actor: total / active time (Recount style) or / fight time (option "activeTime" off).
function R.rate(set, cat)
  if cat.total <= 0 then return 0 end
  local d
  if opts.activeTime then d = cat.active else d = R.setDuration(set) end
  if d < 1 then d = 1 end
  return cat.total / d
end

-- Group per-second value of category `c` (1 damage, 2 healing, ...): the SUM of the members' R.rate values, so both use one basis
-- (each member's active time, or the fight time for all when "activeTime" is off). It is therefore never below a member's rate and
-- equals it with a single member. (Dividing the group total by the fight time instead mixed two bases: a lone player acting 1 s of a
-- 3 s fight showed 600/s on the row and 200/s on the Total bar.) No allocation; an empty or nil set gives 0.
function R.groupRate(set, c)
  if set == nil then return 0 end
  local sum = 0
  local list = set.list
  for i = 1, set.n do
    local a = list[i]
    sum = sum + R.rate(set, a.cat[c])
  end
  return sum
end

local view, viewN = {}, 0
R.view = view
local function byValue(a, b)
  local ta, tb = a.v, b.v
  if ta ~= tb then return ta > tb end
  return a.guid < b.guid
end

-- Fills R.view (reused array) with the actors that have a value in the category of display mode `mode`, highest first, and sets
-- actor.v to the ranked value (the total, or the per-second rate for the DPS and HPS modes). Returns count, total of the ranked values.
function R.buildView(set, mode, also)
  local c = MODE_CAT[mode] or 1
  local byRate = MODE_RATE[mode]
  local n, sum = 0, 0
  if set then
    local list = set.list
    for i = 1, set.n do
      local a = list[i]
      local cat = a.cat[c]
      if cat.total > 0 or (also and a.cat[also].total > 0) then
        n = n + 1; view[n] = a
        local v = cat.total
        if cat.total <= 0 then v = 0 elseif byRate then v = R.rate(set, cat) end
        a.v = v; sum = sum + v
      end
    end
  end
  for i = n + 1, viewN do view[i] = nil end
  viewN = n
  if n > 1 then tsort(view, byValue) end
  return n, sum
end

-- Fills `out` with the records of one map ("ab" or "tg") of a category, highest total first (also records with only misses). Returns count.
local function recByTotal(a, b)
  if a.total ~= b.total then return a.total > b.total end
  return a.key < b.key
end
local function recByAct(a, b)
  if a.act ~= b.act then return a.act > b.act end
  return a.key < b.key
end
-- byAct: sort by the seconds spent on the record (the "Time Spent Attacking / Healing" views) instead of by amount
function R.listRecs(out, cat, which, byAct)
  local n = 0
  for _, r in pairs(cat[which]) do n = n + 1; out[n] = r end
  for i = n + 1, #out do out[i] = nil end
  if n > 1 then tsort(out, byAct and recByAct or recByTotal) end
  return n
end
-- the same for a plain map of records (the abilities under one target record)
function R.listMap(out, map)
  local n = 0
  if map then for _, r in pairs(map) do n = n + 1; out[n] = r end end
  for i = n + 1, #out do out[i] = nil end
  if n > 1 then tsort(out, recByTotal) end
  return n
end

-- the modes that are listed (the dropdown and the arrows skip the others): Friendly Fire only once a friend-on-friend damage event was recorded
function R.modeAvailable(m)
  return m ~= 12 or R.ffSeen == true
end

-- ability display name from its id: names are cached (one GetAbilityInfo per id)
local abNames = {}
function R.abilityName(key)
  local n = abNames[key]
  if n then return n end
  if key == OTHER then n = "Other"
  elseif key == ATTACK then n = "Attack"
  elseif key == UNKNOWN then n = "Unknown"
  elseif key:sub(1, 4) == "pet:" then
    local inner = key:sub(5)
    local pn = inner == ATTACK and "Attack" or GetAbilityInfo(inner)
    n = "Pet: " .. (pn or inner)
  else
    n = GetAbilityInfo(key) or key
  end
  abNames[key] = n
  return n
end

R.abNames = abNames

-- ------------------------------------------------------------------ text helpers
function R.clock(s)
  s = floor((s or 0) + 0.5)
  if s < 0 then s = 0 end
  return SecondsToTime(s)
end

local DEFAULT_COLOR = { 0.62, 0.62, 0.66 }
function R.classColor(class)
  local c = class and RAID_CLASS_COLORS and RAID_CLASS_COLORS[class]
  if c then return c.r, c.g, c.b end
  return DEFAULT_COLOR[1], DEFAULT_COLOR[2], DEFAULT_COLOR[3]
end

function R.percent(part, whole)
  if whole <= 0 then return 0 end
  return floor(part * 100 / whole + 0.5)
end

-- True when you are in a group, a real fight has been seen (15+ events) and not one of them involved a group member or a third party:
-- the server may not be sending other players' combat events to this client (the Developer-tab counters tell for sure).
function R.groupHint()
  return nSelf >= 15 and not seenOther and GetNumGroupMembers() > 1
end

