# Lua API index

> **Unofficial community-made client, not affiliated with the game's developers.**
>
> Client version 0.1.12-alpha. API contract 1.1.0. Generated: 2026-12-22.

A generated list of the names the client registers for addons, taken straight from the client code, with the page that documents each one. Only names that are also documented are listed here. The pages are the reference; this page cannot drift from the code.

## Global functions and namespaced functions (120)

Callable from any addon. `C_*` functions need the capability named in [API.md](API.md).

| Name | Documented in |
|---|---|
| `AbbreviateNumber` | [API-CONTRACT.md](API-CONTRACT.md), [API.md](API.md) |
| `C_Ability.GetCooldown` | [API.md](API.md) |
| `C_Ability.GetGlobalCooldown` | [API.md](API.md) |
| `C_Ability.GetKnownAt` | [API.md](API.md) |
| `C_Ability.GetKnownCount` | [API.md](API.md) |
| `C_Ability.IsKnown` | [API.md](API.md) |
| `C_Ability.IsUsable` | [API.md](API.md) |
| `C_ActionBar.GetBar` | [API.md](API.md) |
| `C_ActionBar.GetCurrentBar` | [API.md](API.md) |
| `C_ActionBar.GetNumBars` | [API.md](API.md) |
| `C_ActionBar.GetSlot` | [API.md](API.md) |
| `C_ActionBar.GetSlotsPerBar` | [API.md](API.md) |
| `C_Aura.Get` | [API.md](API.md) |
| `C_Aura.GetCount` | [API.md](API.md) |
| `C_Aura.GetInfo` | [API.md](API.md) |
| `C_Build.GetState` | [API.md](API.md) |
| `C_Cast.GetInfo` | [API.md](API.md) |
| `C_Container.GetDirtySlots` | [API.md](API.md) |
| `C_Container.GetEquipment` | [API.md](API.md) |
| `C_Container.GetEquippedItem` | [API.md](API.md) |
| `C_Container.GetItemCount` | [API.md](API.md) |
| `C_Container.GetNumFreeSlots` | [API.md](API.md) |
| `C_Container.GetNumSlots` | [API.md](API.md) |
| `C_Container.GetOpenContainer` | [API.md](API.md) |
| `C_Container.GetOpenContainerSlot` | [API.md](API.md) |
| `C_Container.GetSlotInfo` | [API.md](API.md), [widgets.md](widgets.md) |
| `C_Container.GetSlotItemID` | [API.md](API.md) |
| `C_Container.GetTools` | [API.md](API.md) |
| `C_Content.GetCount` | [API.md](API.md) |
| `C_Content.GetIdAt` | [API.md](API.md) |
| `C_Content.GetInfo` | [API.md](API.md) |
| `C_Content.GetQualityColor` | [API.md](API.md) |
| `C_Content.GetTooltipLines` | [API.md](API.md) |
| `C_Content.GetVersion` | [API.md](API.md) |
| `C_Housing.GetOwnLot` | [API.md](API.md) |
| `C_Input.IsAltKeyDown` | [API.md](API.md) |
| `C_Input.IsControlKeyDown` | [API.md](API.md) |
| `C_Input.IsMouseLocked` | [API.md](API.md) |
| `C_Input.IsPhotoModeActive` | [API.md](API.md) |
| `C_Input.IsPointerOverUI` | [API.md](API.md) |
| `C_Input.IsShiftKeyDown` | [API.md](API.md) |
| `C_Input.IsTypingText` | [API.md](API.md) |
| `C_Locale.GetCoinText` | [API.md](API.md) |
| `C_Locale.GetFontRoles` | [API.md](API.md) |
| `C_Locale.GetLocale` | [API.md](API.md) |
| `C_Locale.GetString` | [API.md](API.md) |
| `C_Map.GetCorpse` | [API.md](API.md) |
| `C_Map.GetMapInfo` | [API.md](API.md) |
| `C_Map.GetNumPOIs` | [API.md](API.md) |
| `C_Map.GetNumPins` | [API.md](API.md) |
| `C_Map.GetPOI` | [API.md](API.md) |
| `C_Map.GetPin` | [API.md](API.md) |
| `C_Map.GetPlayerFacing` | [API.md](API.md) |
| `C_Map.GetPlayerPosition` | [API.md](API.md) |
| `C_Party.GetLeader` | [API.md](API.md) |
| `C_Party.GetMemberInfo` | [API.md](API.md) |
| `C_Party.GetNumMembers` | [API.md](API.md) |
| `C_Party.IsLeader` | [API.md](API.md) |
| `C_Player.GetBreath` | [API.md](API.md) |
| `C_Player.GetFlags` | [API.md](API.md) |
| `C_Player.GetGrace` | [API.md](API.md) |
| `C_Player.GetLevel` | [API.md](API.md) |
| `C_Player.GetMoney` | [API.md](API.md) |
| `C_Player.GetPowerType` | [API.md](API.md) |
| `C_Player.GetStamina` | [API.md](API.md) |
| `C_Player.GetStat` | [API.md](API.md) |
| `C_Player.GetStats` | [API.md](API.md) |
| `C_Player.GetTitle` | [API.md](API.md) |
| `C_Player.GetXP` | [API.md](API.md) |
| `C_Player.IsDead` | [API.md](API.md) |
| `C_Quest.GetCompletedCount` | [API.md](API.md) |
| `C_Quest.GetEntryInfo` | [API.md](API.md) |
| `C_Quest.GetNumLogEntries` | [API.md](API.md) |
| `C_Quest.GetObjective` | [API.md](API.md) |
| `C_Quest.IsCompleted` | [API.md](API.md) |
| `C_TownQuest.GetNumQuests` | [API.md](API.md) |
| `C_TownQuest.GetQuest` | [API.md](API.md) |
| `C_TownQuest.GetState` | [API.md](API.md) |
| `CombatDroppedCount` | [API-CONTRACT.md](API-CONTRACT.md), [API.md](API.md) |
| `CombatGetFightId` | [API-CONTRACT.md](API-CONTRACT.md), [API.md](API.md) |
| `CombatGetScope` | [API-CONTRACT.md](API-CONTRACT.md), [API.md](API.md) |
| `CombatGetState` | [API-CONTRACT.md](API-CONTRACT.md), [API.md](API.md) |
| `CombatGetUnitInfo` | [API-CONTRACT.md](API-CONTRACT.md), [API.md](API.md) |
| `CreateFrame` | [getting-started.md](getting-started.md), [API-CONTRACT.md](API-CONTRACT.md), [API.md](API.md), [widgets.md](widgets.md) |
| `ExportAPI` | [API-CONTRACT.md](API-CONTRACT.md), [API.md](API.md) |
| `FormatNumber` | [API-CONTRACT.md](API-CONTRACT.md), [API.md](API.md) |
| `GetAPIVersion` | [API-CONTRACT.md](API-CONTRACT.md), [API.md](API.md) |
| `GetAbilityInfo` | [API-CONTRACT.md](API-CONTRACT.md), [API.md](API.md) |
| `GetClassInfo` | [API-CONTRACT.md](API-CONTRACT.md), [API.md](API.md) |
| `GetItemInfo` | [API-CONTRACT.md](API-CONTRACT.md), [API.md](API.md) |
| `GetLocale` | [API.md](API.md) |
| `GetNumGroupMembers` | [API-CONTRACT.md](API-CONTRACT.md), [API.md](API.md) |
| `GetServerTime` | [API-CONTRACT.md](API-CONTRACT.md), [API.md](API.md) |
| `GetSubZoneText` | [API-CONTRACT.md](API-CONTRACT.md), [API.md](API.md) |
| `GetTime` | [API-CONTRACT.md](API-CONTRACT.md), [API.md](API.md) |
| `GetZoneText` | [API-CONTRACT.md](API-CONTRACT.md), [API.md](API.md) |
| `ImportAPI` | [API-CONTRACT.md](API-CONTRACT.md), [API.md](API.md) |
| `InCombat` | [API-CONTRACT.md](API-CONTRACT.md), [API.md](API.md) |
| `IsAddonLoaded` | [API-CONTRACT.md](API-CONTRACT.md), [API.md](API.md) |
| `IsInGroup` | [API-CONTRACT.md](API-CONTRACT.md), [API.md](API.md) |
| `IsInRaid` | [API-CONTRACT.md](API-CONTRACT.md), [API.md](API.md) |
| `RegisterAddonMessage` | [API-CONTRACT.md](API-CONTRACT.md), [API.md](API.md) |
| `ReportToChatBox` | [getting-started.md](getting-started.md), [API-CONTRACT.md](API-CONTRACT.md), [API.md](API.md) |
| `SecondsToTime` | [API-CONTRACT.md](API-CONTRACT.md), [API.md](API.md) |
| `SendAddonMessage` | [API-CONTRACT.md](API-CONTRACT.md), [API.md](API.md) |
| `UnitAffectingCombat` | [API-CONTRACT.md](API-CONTRACT.md), [API.md](API.md) |
| `UnitClass` | [API-CONTRACT.md](API-CONTRACT.md), [API.md](API.md) |
| `UnitExists` | [API-CONTRACT.md](API-CONTRACT.md), [API.md](API.md) |
| `UnitGUID` | [API-CONTRACT.md](API-CONTRACT.md), [API.md](API.md) |
| `UnitHealth` | [API-CONTRACT.md](API-CONTRACT.md), [API.md](API.md) |
| `UnitHealthMax` | [API-CONTRACT.md](API-CONTRACT.md), [API.md](API.md) |
| `UnitIsDead` | [API-CONTRACT.md](API-CONTRACT.md), [API.md](API.md) |
| `UnitIsFriend` | [API-CONTRACT.md](API-CONTRACT.md), [API.md](API.md) |
| `UnitIsPlayer` | [API-CONTRACT.md](API-CONTRACT.md), [API.md](API.md) |
| `UnitIsUnit` | [API-CONTRACT.md](API-CONTRACT.md), [API.md](API.md) |
| `UnitLevel` | [API-CONTRACT.md](API-CONTRACT.md), [API.md](API.md) |
| `UnitName` | [getting-started.md](getting-started.md), [API-CONTRACT.md](API-CONTRACT.md), [API.md](API.md) |
| `UnitPower` | [API-CONTRACT.md](API-CONTRACT.md), [API.md](API.md) |
| `UnitPowerMax` | [API-CONTRACT.md](API-CONTRACT.md), [API.md](API.md) |
| `UnregisterAddonMessage` | [API-CONTRACT.md](API-CONTRACT.md), [API.md](API.md) |

## Timer functions and ticker methods (4)

`C_Timer.After`, `C_Timer.NewTicker` and the methods of the ticker they return.

| Name | Documented in |
|---|---|
| `After` | [API-CONTRACT.md](API-CONTRACT.md), [API.md](API.md) |
| `Cancel` | [API-CONTRACT.md](API-CONTRACT.md), [API.md](API.md) |
| `IsCancelled` | [API-CONTRACT.md](API-CONTRACT.md), [API.md](API.md) |
| `NewTicker` | [API-CONTRACT.md](API-CONTRACT.md), [API.md](API.md) |

## `Charter.UI` functions (12)

Only for addons that replace an interface part (`## Replaces`).

| Name | Documented in |
|---|---|
| `CanDo` | [API.md](API.md) |
| `Close` | [API.md](API.md) |
| `Do` | [getting-started.md](getting-started.md), [API.md](API.md), [widgets.md](widgets.md) |
| `GetActionStats` | [API.md](API.md) |
| `GetBarTickSteps` | [API.md](API.md), [widgets.md](widgets.md) |
| `GetComponentState` | [API.md](API.md) |
| `GetState` | [API.md](API.md) |
| `GetUnitFrameAt` | [API.md](API.md), [widgets.md](widgets.md) |
| `IsOpen` | [API.md](API.md) |
| `Open` | [getting-started.md](getting-started.md), [API.md](API.md) |
| `RegisterComponent` | [API.md](API.md) |
| `ReplaceComponent` | [API.md](API.md) |

## Component object methods (8)

Methods of the object returned by `Charter.UI.RegisterComponent`.

| Name | Documented in |
|---|---|
| `GetData` | [API.md](API.md) |
| `GetId` | [API.md](API.md) |
| `GetState` | [API.md](API.md) |
| `IsActive` | [API.md](API.md) |
| `IsOpen` | [API.md](API.md) |
| `Ready` | [API.md](API.md) |
| `Release` | [API.md](API.md) |
| `RequestClose` | [API.md](API.md) |

## Frame, widget and font string methods (145)

Called with `:` on a frame or other widget. Which widget types accept a method is in [widgets.md](widgets.md).

| Name | Documented in |
|---|---|
| `AddDoubleLine` | [widgets.md](widgets.md) |
| `AddLine` | [widgets.md](widgets.md) |
| `ClearAllPoints` | [widgets.md](widgets.md) |
| `ClearFocus` | [widgets.md](widgets.md) |
| `ClearLines` | [widgets.md](widgets.md) |
| `ClearUnitFrame` | [widgets.md](widgets.md) |
| `Click` | [API-CONTRACT.md](API-CONTRACT.md), [API.md](API.md), [widgets.md](widgets.md) |
| `CreateFontString` | [widgets.md](widgets.md) |
| `CreateTexture` | [widgets.md](widgets.md) |
| `Disable` | [getting-started.md](getting-started.md), [API.md](API.md), [widgets.md](widgets.md) |
| `DisableWorldLabels` | [widgets.md](widgets.md) |
| `Enable` | [widgets.md](widgets.md) |
| `EnableItemDrop` | [API.md](API.md), [widgets.md](widgets.md) |
| `EnableItemSlot` | [API.md](API.md), [widgets.md](widgets.md) |
| `EnableMouse` | [widgets.md](widgets.md) |
| `EnableMouseWheel` | [widgets.md](widgets.md) |
| `EnablePie` | [API.md](API.md), [widgets.md](widgets.md) |
| `EnableVirtualList` | [API.md](API.md), [widgets.md](widgets.md) |
| `EnableWorldLabels` | [API.md](API.md), [widgets.md](widgets.md) |
| `GetAlpha` | [widgets.md](widgets.md) |
| `GetBottom` | [widgets.md](widgets.md) |
| `GetCenter` | [widgets.md](widgets.md) |
| `GetChecked` | [widgets.md](widgets.md) |
| `GetFontString` | [widgets.md](widgets.md) |
| `GetHeight` | [widgets.md](widgets.md) |
| `GetItem` | [widgets.md](widgets.md) |
| `GetItemDrag` | [widgets.md](widgets.md) |
| `GetLeft` | [widgets.md](widgets.md) |
| `GetMinMaxValues` | [widgets.md](widgets.md) |
| `GetNumPoints` | [widgets.md](widgets.md) |
| `GetOwner` | [widgets.md](widgets.md) |
| `GetParent` | [widgets.md](widgets.md) |
| `GetPieHighlight` | [API.md](API.md), [widgets.md](widgets.md) |
| `GetPieHover` | [API.md](API.md), [widgets.md](widgets.md) |
| `GetPieSlice` | [API.md](API.md), [widgets.md](widgets.md) |
| `GetPieSliceAt` | [API.md](API.md), [widgets.md](widgets.md) |
| `GetPieSliceCount` | [API.md](API.md), [widgets.md](widgets.md) |
| `GetPoint` | [widgets.md](widgets.md) |
| `GetRight` | [widgets.md](widgets.md) |
| `GetScale` | [widgets.md](widgets.md) |
| `GetScript` | [widgets.md](widgets.md) |
| `GetScrollChild` | [widgets.md](widgets.md) |
| `GetSize` | [widgets.md](widgets.md) |
| `GetStringHeight` | [API.md](API.md), [widgets.md](widgets.md) |
| `GetStringSizeAtScale` | [widgets.md](widgets.md) |
| `GetStringWidth` | [API.md](API.md), [widgets.md](widgets.md) |
| `GetText` | [widgets.md](widgets.md) |
| `GetTop` | [widgets.md](widgets.md) |
| `GetTrail` | [widgets.md](widgets.md) |
| `GetUnitFrame` | [widgets.md](widgets.md) |
| `GetValue` | [widgets.md](widgets.md) |
| `GetVerticalScroll` | [widgets.md](widgets.md) |
| `GetVerticalScrollRange` | [widgets.md](widgets.md) |
| `GetVirtualCount` | [widgets.md](widgets.md) |
| `GetVirtualRange` | [widgets.md](widgets.md) |
| `GetVirtualRow` | [widgets.md](widgets.md) |
| `GetWidth` | [widgets.md](widgets.md) |
| `GetWorldLabelStats` | [widgets.md](widgets.md) |
| `HasFocus` | [widgets.md](widgets.md) |
| `HasScript` | [widgets.md](widgets.md) |
| `Hide` | [widgets.md](widgets.md) |
| `IsEnabled` | [widgets.md](widgets.md) |
| `IsEventRegistered` | [API.md](API.md), [widgets.md](widgets.md) |
| `IsOwned` | [widgets.md](widgets.md) |
| `IsShown` | [widgets.md](widgets.md) |
| `IsVisible` | [widgets.md](widgets.md) |
| `NumLines` | [widgets.md](widgets.md) |
| `RefreshVirtualRows` | [widgets.md](widgets.md) |
| `RegisterEvent` | [getting-started.md](getting-started.md), [API.md](API.md), [widgets.md](widgets.md) |
| `RegisterForDrag` | [widgets.md](widgets.md) |
| `ScrollToIndex` | [widgets.md](widgets.md) |
| `SetAllPoints` | [widgets.md](widgets.md) |
| `SetAlpha` | [widgets.md](widgets.md) |
| `SetBackdrop` | [widgets.md](widgets.md) |
| `SetBackdropBorderColor` | [widgets.md](widgets.md) |
| `SetBackdropColor` | [widgets.md](widgets.md) |
| `SetBackgroundColor` | [widgets.md](widgets.md) |
| `SetBlendMode` | [widgets.md](widgets.md) |
| `SetCard` | [API.md](API.md), [widgets.md](widgets.md) |
| `SetChecked` | [widgets.md](widgets.md) |
| `SetClampedToScreen` | [widgets.md](widgets.md) |
| `SetClipsChildren` | [API.md](API.md), [widgets.md](widgets.md) |
| `SetColorTexture` | [widgets.md](widgets.md) |
| `SetControlStyle` | [API.md](API.md), [widgets.md](widgets.md) |
| `SetDrawLayer` | [widgets.md](widgets.md) |
| `SetFillAmount` | [API.md](API.md), [widgets.md](widgets.md) |
| `SetFillInsets` | [API.md](API.md), [widgets.md](widgets.md) |
| `SetFilled` | [API.md](API.md), [widgets.md](widgets.md) |
| `SetFocus` | [getting-started.md](getting-started.md), [widgets.md](widgets.md) |
| `SetFont` | [API.md](API.md), [widgets.md](widgets.md) |
| `SetFrameLevel` | [widgets.md](widgets.md) |
| `SetFrameStrata` | [widgets.md](widgets.md) |
| `SetGradientSkin` | [API.md](API.md), [widgets.md](widgets.md) |
| `SetHeight` | [widgets.md](widgets.md) |
| `SetItem` | [API.md](API.md), [widgets.md](widgets.md) |
| `SetItemBorder` | [widgets.md](widgets.md) |
| `SetItemCooldown` | [widgets.md](widgets.md) |
| `SetItemCorner` | [widgets.md](widgets.md) |
| `SetItemDrag` | [API.md](API.md), [widgets.md](widgets.md) |
| `SetItemTip` | [widgets.md](widgets.md) |
| `SetJustifyH` | [widgets.md](widgets.md) |
| `SetJustifyV` | [widgets.md](widgets.md) |
| `SetMaxLetters` | [widgets.md](widgets.md) |
| `SetMinMaxValues` | [widgets.md](widgets.md) |
| `SetMovable` | [widgets.md](widgets.md) |
| `SetMultiLine` | [widgets.md](widgets.md) |
| `SetOrientation` | [widgets.md](widgets.md) |
| `SetOutline` | [API.md](API.md), [widgets.md](widgets.md) |
| `SetOwnCanvas` | [API.md](API.md), [widgets.md](widgets.md) |
| `SetOwner` | [widgets.md](widgets.md) |
| `SetParent` | [widgets.md](widgets.md) |
| `SetPieCount` | [API.md](API.md), [widgets.md](widgets.md) |
| `SetPieHighlight` | [API.md](API.md), [widgets.md](widgets.md) |
| `SetPieSlice` | [API.md](API.md), [widgets.md](widgets.md) |
| `SetPieSlices` | [API.md](API.md), [widgets.md](widgets.md) |
| `SetPoint` | [widgets.md](widgets.md) |
| `SetScale` | [widgets.md](widgets.md) |
| `SetScript` | [getting-started.md](getting-started.md), [API.md](API.md), [widgets.md](widgets.md) |
| `SetScrollChild` | [widgets.md](widgets.md) |
| `SetSize` | [widgets.md](widgets.md) |
| `SetSkin` | [API.md](API.md), [widgets.md](widgets.md) |
| `SetStatusBarColor` | [widgets.md](widgets.md) |
| `SetTexCoord` | [widgets.md](widgets.md) |
| `SetText` | [widgets.md](widgets.md) |
| `SetTextColor` | [widgets.md](widgets.md) |
| `SetTextInsets` | [widgets.md](widgets.md) |
| `SetTexture` | [widgets.md](widgets.md) |
| `SetTicks` | [API.md](API.md), [widgets.md](widgets.md) |
| `SetTrail` | [API.md](API.md), [widgets.md](widgets.md) |
| `SetUiScroll` | [API.md](API.md), [widgets.md](widgets.md) |
| `SetUnitFrame` | [API.md](API.md), [widgets.md](widgets.md) |
| `SetUpdateRate` | [API.md](API.md), [widgets.md](widgets.md) |
| `SetUserPlaced` | [widgets.md](widgets.md) |
| `SetValue` | [widgets.md](widgets.md) |
| `SetValueStep` | [widgets.md](widgets.md) |
| `SetVertexColor` | [widgets.md](widgets.md) |
| `SetVerticalScroll` | [widgets.md](widgets.md) |
| `SetVirtualCount` | [API.md](API.md), [widgets.md](widgets.md) |
| `SetWidth` | [widgets.md](widgets.md) |
| `SetWordWrap` | [widgets.md](widgets.md) |
| `Show` | [widgets.md](widgets.md) |
| `StartMoving` | [widgets.md](widgets.md) |
| `StopMovingOrSizing` | [widgets.md](widgets.md) |
| `UnregisterAllEvents` | [API.md](API.md), [widgets.md](widgets.md) |
| `UnregisterEvent` | [API.md](API.md), [widgets.md](widgets.md) |

## Events (37)

Register with `frame:RegisterEvent("NAME")`.

| Name | Documented in |
|---|---|
| `ACTIONBAR_UPDATE` | [API.md](API.md) |
| `ADDON_LOADED` | [API-CONTRACT.md](API-CONTRACT.md), [API.md](API.md) |
| `BAG_UPDATE` | [API.md](API.md) |
| `BUILD_MODE_CHANGED` | [API.md](API.md) |
| `COMBAT_EVENT` | [API-CONTRACT.md](API-CONTRACT.md), [API.md](API.md) |
| `COMBAT_FIGHT_END` | [API-CONTRACT.md](API-CONTRACT.md), [API.md](API.md) |
| `COMBAT_FIGHT_START` | [API-CONTRACT.md](API-CONTRACT.md), [API.md](API.md) |
| `CONTAINER_UPDATE` | [API.md](API.md) |
| `GROUP_ROSTER_UPDATE` | [API-CONTRACT.md](API-CONTRACT.md), [API.md](API.md) |
| `LOCALE_CHANGED` | [API.md](API.md) |
| `LOT_CHANGED` | [API.md](API.md) |
| `MAP_UPDATE` | [API.md](API.md) |
| `MODIFIER_STATE_CHANGED` | [API.md](API.md) |
| `PARTY_LEADER_CHANGED` | [API.md](API.md) |
| `PLAYER_ALIVE` | [API.md](API.md) |
| `PLAYER_DEAD` | [API.md](API.md) |
| `PLAYER_ENTERING_WORLD` | [API-CONTRACT.md](API-CONTRACT.md), [API.md](API.md) |
| `PLAYER_EQUIPMENT_CHANGED` | [API.md](API.md) |
| `PLAYER_LEVEL_UP` | [API.md](API.md) |
| `PLAYER_LOGIN` | [getting-started.md](getting-started.md), [API-CONTRACT.md](API-CONTRACT.md), [API.md](API.md) |
| `PLAYER_MONEY` | [API.md](API.md) |
| `PLAYER_REGEN_DISABLED` | [API-CONTRACT.md](API-CONTRACT.md), [API.md](API.md) |
| `PLAYER_REGEN_ENABLED` | [API-CONTRACT.md](API-CONTRACT.md), [API.md](API.md) |
| `PLAYER_STATS_UPDATE` | [API.md](API.md) |
| `PLAYER_TARGET_CHANGED` | [API-CONTRACT.md](API-CONTRACT.md), [API.md](API.md) |
| `PLAYER_XP_UPDATE` | [API.md](API.md) |
| `QUEST_LOG_UPDATE` | [API.md](API.md) |
| `QUEST_PROGRESS` | [API.md](API.md) |
| `SPELLS_CHANGED` | [API.md](API.md) |
| `SPELL_UPDATE_COOLDOWN` | [API.md](API.md) |
| `TOWN_QUEST_UPDATE` | [API.md](API.md) |
| `UNIT_AURA` | [API.md](API.md) |
| `UNIT_HEALTH` | [API-CONTRACT.md](API-CONTRACT.md), [API.md](API.md) |
| `UNIT_POWER_UPDATE` | [API.md](API.md) |
| `UNIT_SPELLCAST_START` | [API.md](API.md) |
| `UNIT_SPELLCAST_STOP` | [API.md](API.md) |
| `ZONE_CHANGED` | [API-CONTRACT.md](API-CONTRACT.md), [API.md](API.md) |
