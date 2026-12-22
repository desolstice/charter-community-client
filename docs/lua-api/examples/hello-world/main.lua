-- Hello World: a minimal, complete example for the Charter addon API.
-- It only reads and displays. It never sends anything to the server.

-- HelloWorldDB comes from "## SavedVariables" in the toc: nil on the very first run.
HelloWorldDB = HelloWorldDB or { logins = 0 }

local panel = CreateFrame("Frame", "HelloWorldPanel", UIParent)
panel:SetSize(190, 44)
panel:SetPoint("TOP", UIParent, "TOP", 0, -120)
panel:SetBackgroundColor(0.05, 0.08, 0.12, 0.75)
panel:SetMovable(true)
panel:EnableMouse(true)
panel:RegisterForDrag("LeftButton")
panel:SetClampedToScreen(true)
panel:SetScript("OnDragStart", function(self) self:StartMoving() end)
panel:SetScript("OnDragStop", function(self) self:StopMovingOrSizing() end)

local title = panel:CreateFontString(nil, "OVERLAY", "GameFontNormal")
title:SetPoint("TOPLEFT", panel, "TOPLEFT", 6, -5)
title:SetText("Hello World")

local line = panel:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
line:SetPoint("TOPLEFT", panel, "TOPLEFT", 6, -22)

local function refresh()
  local name = UnitName("player") or "?"
  local zone = GetZoneText()
  if zone == "" then zone = "somewhere" end
  line:SetText(name .. " in " .. zone .. "  (login #" .. FormatNumber(HelloWorldDB.logins) .. ")")
end

local events = CreateFrame("Frame")
events:RegisterEvent("PLAYER_LOGIN")
events:RegisterEvent("ZONE_CHANGED")
events:SetScript("OnEvent", function(self, event)
  if event == "PLAYER_LOGIN" then
    HelloWorldDB.logins = HelloWorldDB.logins + 1
    print("Hello World: welcome, " .. (UnitName("player") or "?") .. " (API " .. table.concat({ GetAPIVersion() }, ".") .. ")")
  end
  refresh()
end)

-- Refresh once a second, for example if the name was not known yet at load time.
C_Timer.NewTicker(1, refresh)

SLASH_HELLOWORLD1 = "/helloworld"
SLASH_HELLOWORLD2 = "/hw"
SlashCmdList["HELLOWORLD"] = function(msg)
  if msg == "hide" then panel:Hide()
  elseif msg == "show" then panel:Show()
  else print("Hello World: use /helloworld show or /helloworld hide") end
end

refresh()
