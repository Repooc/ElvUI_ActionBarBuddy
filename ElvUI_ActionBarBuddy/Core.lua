local E, _, _, P = unpack(ElvUI)
local EP = LibStub('LibElvUIPlugin-1.0')
local AB = E.ActionBars
local AddOnName, Engine = ...

local HasOverrideActionBar = (C_ActionBar and C_ActionBar.HasOverrideActionBar) or HasOverrideActionBar
local GetOverrideBarIndex = (C_ActionBar and C_ActionBar.GetOverrideBarIndex) or GetOverrideBarIndex
local GetVehicleBarIndex = (C_ActionBar and C_ActionBar.GetVehicleBarIndex) or GetVehicleBarIndex
local GetTempShapeshiftBarIndex = (C_ActionBar and C_ActionBar.GetTempShapeshiftBarIndex) or GetTempShapeshiftBarIndex
local UnitCastingInfo, UnitChannelInfo = UnitCastingInfo, UnitChannelInfo
local UnitExists, UnitAffectingCombat = UnitExists, UnitAffectingCombat
local UnitHealth, UnitHealthMax = UnitHealth, UnitHealthMax
local C_PlayerInfo_GetGlidingInfo = C_PlayerInfo and C_PlayerInfo.GetGlidingInfo
local NUM_STANCE_SLOTS = NUM_STANCE_SLOTS or 10
local NUM_PET_ACTION_SLOTS = NUM_PET_ACTION_SLOTS or 10

local ABB = E:NewModule(AddOnName, 'AceHook-3.0', 'AceEvent-3.0')
_G[AddOnName] = Engine

local GetAddOnMetadata = C_AddOns.GetAddOnMetadata

ABB.Title = GetAddOnMetadata(AddOnName, 'Title')

ABB.Configs = {}

function ABB:Print(...)
	(E.db and _G[E.db.general.messageRedirect] or _G.DEFAULT_CHAT_FRAME):AddMessage(strjoin('', E.media.hexvaluecolor or '|cff00b3ff', 'ActionBar Buddy:|r ', ...)) -- I put DEFAULT_CHAT_FRAME as a fail safe.
end

function ABB:ParseVersionString()
	local version = GetAddOnMetadata(AddOnName, 'Version')
	local prevVersion = GetAddOnMetadata(AddOnName, 'X-PreviousVersion')
	if strfind(version, 'project%-version') then
		return prevVersion, prevVersion..'-git', nil, true
	else
		local release, extra = strmatch(version, '^v?([%d.]+)(.*)')
		return tonumber(release), release..extra, extra ~= ''
	end
end

ABB.version, ABB.versionString, ABB.versionDev, ABB.versionGit = ABB:ParseVersionString()

local function GetOptions()
	for _, func in pairs(ABB.Configs) do
		func()
	end
end

ABB.fadeParentTable = {}
ABB.hoveredFlyoutBarName = nil

local specialBars = {
	'barPet',
	'stanceBar',
}
function ABB:UpdateDragonRiding()
	local fullConditions = format('[overridebar] %d; [vehicleui][possessbar] %d;', GetOverrideBarIndex(), GetVehicleBarIndex()) or ''
	if E.db.abb.removeDragonOverride then
		AB.barDefaults.bar1.conditions = fullConditions..format('[shapeshift] %d; [bar:2] 2; [bar:3] 3; [bar:4] 4; [bar:5] 5; [bar:6] 6;', GetTempShapeshiftBarIndex())
	else
		AB.barDefaults.bar1.conditions = fullConditions..format('[bonusbar:5] 11; [shapeshift] %d; [bar:2] 2; [bar:3] 3; [bar:4] 4; [bar:5] 5; [bar:6] 6;', GetTempShapeshiftBarIndex())
	end
	AB:PositionAndSizeBar('bar1')
end

function ABB:ToggleFade(barName)
	if not barName then return end
	local isPet = barName == 'barPet'
	local isStance = barName == 'stanceBar'

	local bar = (isPet and _G.ElvUI_BarPet) or (isStance and _G.ElvUI_StanceBar) or AB.handledBars[barName]
	local numButtons = (isPet and NUM_PET_ACTION_SLOTS) or (isStance and NUM_STANCE_SLOTS) or 12

	if bar then
		local db = E.db.abb[barName]
		if db.inheritGlobalFade then
			AB:Unhook(bar, 'OnEnter')
			AB:Unhook(bar, 'OnLeave')
			if not isPet and not ABB:IsHooked(bar, 'OnEnter') then
				ABB:HookScript(bar, 'OnEnter', 'Bar_OnEnter')
			end
			if not isPet and not ABB:IsHooked(bar, 'OnLeave') then
				ABB:HookScript(bar, 'OnLeave', 'Bar_OnLeave')
			end
			for x = 1, numButtons do
				AB:Unhook(bar.buttons[x], 'OnEnter')
				AB:Unhook(bar.buttons[x], 'OnLeave')
				if not ABB:IsHooked(bar.buttons[x], 'OnEnter') then
					ABB:HookScript(bar.buttons[x], 'OnEnter', 'Button_OnEnter')
				end
				if not ABB:IsHooked(bar.buttons[x], 'OnLeave') then
					ABB:HookScript(bar.buttons[x], 'OnLeave', 'Button_OnLeave')
				end
			end
			if isPet then
				AB:PositionAndSizeBarPet()
			elseif isStance then
				AB:PositionAndSizeBarShapeShift()
			else
				AB:PositionAndSizeBar(barName)
			end
		elseif not db.inheritGlobalFade then
			if not AB:IsHooked(bar, 'OnEnter') then
				AB:HookScript(bar, 'OnEnter', 'Bar_OnEnter')
			end
			if not AB:IsHooked(bar, 'OnLeave') then
				AB:HookScript(bar, 'OnLeave', 'Bar_OnLeave')
			end
			if ABB:IsHooked(bar, 'OnEnter') then
				ABB:Unhook(bar, 'OnEnter')
			end
			if ABB:IsHooked(bar, 'OnLeave') then
				ABB:Unhook(bar, 'OnLeave')
			end
			for x = 1, numButtons do
				if not AB:IsHooked(bar.buttons[x], 'OnEnter') then
					AB:HookScript(bar.buttons[x], 'OnEnter', 'Button_OnEnter')
				end
				if not AB:IsHooked(bar.buttons[x], 'OnLeave') then
					AB:HookScript(bar.buttons[x], 'OnLeave', 'Button_OnLeave')
				end
				if ABB:IsHooked(bar.buttons[x], 'OnEnter') then
					ABB:Unhook(bar.buttons[x], 'OnEnter')
				end
				if ABB:IsHooked(bar.buttons[x], 'OnLeave') then
					ABB:Unhook(bar.buttons[x], 'OnLeave')
				end
			end
			if isPet then
				AB:PositionAndSizeBarPet()
			elseif isStance then
				AB:PositionAndSizeBarShapeShift()
			else
				AB:PositionAndSizeBar(barName)
			end
		end
	end
end

function ABB:UpdateOptions()
	for i = 1, 10 do
		local barName = 'bar'..i
		ABB:ToggleFade(barName)
	end

	for i = 13, 15 do
		local barName = 'bar'..i
		ABB:ToggleFade(barName)
	end

	for _, barName in ipairs(specialBars) do
		ABB:ToggleFade(barName)
	end

	if E.Retail then
		ABB:UpdateDragonRiding()
	end

	ABB:RefreshAllFadeParents('UPDATING_OPTIONS')
end

local function ForEachManagedBarName(callback)
	for barName in pairs(AB.handledBars) do
		callback(barName)
	end

	for _, barName in ipairs(specialBars) do
		callback(barName)
	end
end

function ABB:GetManagedBar(barName)
	if barName == 'barPet' then
		return _G.ElvUI_BarPet
	elseif barName == 'stanceBar' then
		return _G.ElvUI_StanceBar
	end

	return AB.handledBars[barName]
end

function ABB:GetTriggerDB(barName)
	local db = E.db.abb and E.db.abb[barName]
	if not db then return end

	return db.customTriggers and db or E.db.abb.global
end

function ABB:GetShownAlpha(barName)
	local db = E.db.abb and E.db.abb[barName]
	local bar = ABB:GetManagedBar(barName)
	if db and db.followBarAlpha and bar and bar.db and bar.db.alpha then
		return bar.db.alpha
	end

	return 1
end

function ABB:GetHiddenAlpha()
	return 1 - ((E.db.abb and E.db.abb.global.globalFadeAlpha) or 0)
end

function ABB:FadeBarBlings(bar, alpha)
	if E.db.cooldown.actionbar.hideBling or not bar or not bar.buttons then return end

	for _, button in ipairs(bar.buttons) do
		if button and button.cooldown then
			E:CooldownBling(button.cooldown, alpha)
		end
	end
end

function ABB:FadeManagedBarBlings(barName, alpha)
	ABB:FadeBarBlings(ABB:GetManagedBar(barName), alpha)
end

local function spellFlyoutAnchor(frame)
	local _, anchorButton = frame:GetPoint()
	if not AB.handledbuttons[anchorButton] then return end

	return anchorButton:GetParent()
end

function ABB:GetHoveredFlyoutBarName()
	local spellFlyout = _G.SpellFlyout
	if spellFlyout and spellFlyout:IsShown() and spellFlyout:IsMouseOver() then
		local anchor = spellFlyoutAnchor(spellFlyout)
		if anchor and anchor:GetParent() then
			return anchor:GetParent().bar
		end
	end

	local handler = _G.LABFlyoutHandlerFrame
	if handler and handler:IsShown() and handler:IsMouseOver() then
		return ABB.hoveredFlyoutBarName
	end

	ABB.hoveredFlyoutBarName = nil
end

function ABB:IsBarHovered(barName)
	local frame = ABB.fadeParentTable[barName]
	local bar = ABB:GetManagedBar(barName)
	if not frame or not bar or bar:GetParent() ~= frame or not bar:IsVisible() then return false end

	if bar:IsMouseOver() then
		return true
	end

	if bar.buttons then
		for _, button in ipairs(bar.buttons) do
			if button and button:IsShown() and button:IsMouseOver() then
				return true
			end
		end
	end

	return ABB:GetHoveredFlyoutBarName() == barName
end

function ABB:IsGroupedMouseoverActive()
	local active = false

	ForEachManagedBarName(function(barName)
		if active then return end

		local barDB = E.db.abb and E.db.abb[barName]
		local triggerDB = ABB:GetTriggerDB(barName)
		if barDB and barDB.inheritGlobalFade and triggerDB and triggerDB.displayTriggers.mouseover and ABB:IsBarHovered(barName) then
			active = true
		end
	end)

	return active
end

function ABB:ApplyFadeState(barName, shouldShow)
	local frame = ABB.fadeParentTable[barName]
	local barDB = E.db.abb and E.db.abb[barName]
	if not frame or not barDB or not barDB.inheritGlobalFade then return end

	local alpha = shouldShow and ABB:GetShownAlpha(barName) or ABB:GetHiddenAlpha()
	frame.mouseLock = shouldShow and true or false

	-- Repeated events must not restart an animation already heading to this alpha.
	if frame.fadeTargetAlpha ~= alpha then
		frame.fadeTargetAlpha = alpha
		if shouldShow then
			E:UIFrameFadeIn(frame, 0.2, frame:GetAlpha(), alpha)
		else
			E:UIFrameFadeOut(frame, 0.2, frame:GetAlpha(), alpha)
		end
	end

	-- ElvUI can reset cooldown blings during layout updates without changing our target.
	ABB:FadeManagedBarBlings(barName, alpha)
end

function ABB:RefreshFadeParent(barName, reason, arg1, groupedMouseover)
	local barDB = E.db.abb and E.db.abb[barName]
	if not barDB or not barDB.inheritGlobalFade then return end

	ABB:ApplyFadeState(barName, ABB:ShouldShowFadeParent(barName, reason, arg1, groupedMouseover))
end

function ABB:RefreshAllFadeParents(reason, arg1)
	if not E.db.abb then return end

	local groupedMouseover = ABB:IsGroupedMouseoverActive()
	ForEachManagedBarName(function(barName)
		ABB:RefreshFadeParent(barName, reason, arg1, groupedMouseover)
	end)
end

local function flyoutButtonAnchor(frame)
	local parent = frame:GetParent()
	local _, parentAnchorButton = parent:GetPoint()

	if not AB.handledbuttons[parentAnchorButton] then return end

	return parentAnchorButton:GetParent()
end

function ABB:FlyoutButton_OnEnter()
	local anchor = flyoutButtonAnchor(self)
	if anchor then
		local currentBarName = anchor:GetParent().bar
		if currentBarName and not E.db.abb[currentBarName].inheritGlobalFade then return end
		ABB.hoveredFlyoutBarName = currentBarName
		ABB:RefreshAllFadeParents('FLYOUT_ENTER')
	end
end

function ABB:FlyoutButton_OnLeave()
	local anchor = flyoutButtonAnchor(self)
	if anchor then
		local currentBarName = anchor:GetParent().bar
		if currentBarName and not E.db.abb[currentBarName].inheritGlobalFade then return end
		if ABB.hoveredFlyoutBarName == currentBarName then
			ABB.hoveredFlyoutBarName = nil
		end
		ABB:RefreshAllFadeParents('FLYOUT_LEAVE')
	end
end

function ABB:Bar_OnEnter(bar, isFlyout)
	local currentBarName = bar:GetParent().bar
	if not currentBarName then return end
	if not E.db.abb[currentBarName].inheritGlobalFade then return end

	ABB:RefreshAllFadeParents(isFlyout and 'FLYOUT_ENTER' or 'BAR_ENTER')
end

function ABB:Bar_OnLeave(bar, isFlyout)
	local currentBarName = bar:GetParent().bar
	if not currentBarName then return end
	if not E.db.abb[currentBarName].inheritGlobalFade then return end

	ABB:RefreshAllFadeParents(isFlyout and 'FLYOUT_LEAVE' or 'BAR_LEAVE')
end

function ABB:Button_OnEnter(button)
	local bar = button:GetParent()
	local currentBarName = bar:GetParent().bar
	if not currentBarName or not E.db.abb[currentBarName].inheritGlobalFade then return end

	ABB:RefreshAllFadeParents('BUTTON_ENTER')
end

function ABB:Button_OnLeave(button)
	local bar = button:GetParent()
	local currentBarName = bar:GetParent().bar
	if not currentBarName or not E.db.abb[currentBarName].inheritGlobalFade then return end

	ABB:RefreshAllFadeParents('BUTTON_LEAVE')
end

do
	local function IsTalentTabOpen()
		if _G.PlayerSpellsFrame and _G.PlayerSpellsFrame.TalentsFrame then
			return _G.PlayerSpellsFrame.TalentsFrame:IsVisible()
		end

		if _G.PlayerTalentFrame then
			return _G.PlayerTalentFrame:IsVisible()
		end

		return false
	end

	local function IsSpecTabOpen()
		if _G.PlayerSpellsFrame and _G.PlayerSpellsFrame.SpecFrame then
			return _G.PlayerSpellsFrame.SpecFrame:IsVisible()
		end
		return false
	end

	local function IsSpellBookOpen()
		if _G.PlayerSpellsFrame then
			if PlayerSpellsFrame.SpellBookFrame then
				return PlayerSpellsFrame.SpellBookFrame:IsVisible()
			end
		end

		if _G.SpellBookFrame then
			if _G.SpellBookProfessionFrame and _G.SpellBookProfessionFrame:IsShown() then
				return false
			elseif _G.SpellBookFrame:IsShown() then
				return true
			end
		end
		return false
	end

	local function IsPassenger()
		if UnitInVehicle('player') and not UnitInVehicleControlSeat('player') then
			return true
		else
			return false
		end
	end

	local function CanGlide(event)
		local isGliding, canGlide = C_PlayerInfo_GetGlidingInfo()
		local dragonbar = SecureCmdOptionParse('[bonusbar:5] 1; 0')

		if event == 'UPDATE_OVERRIDE_ACTIONBAR' or event == 'UNIT_EXITED_VEHICLE' or event == 'UNIT_ENTERED_VEHICLE' then
			if (canGlide and (dragonbar == '0')) or (not canGlide and (dragonbar == '1')) then
				canGlide = false
			end
		end

		return isGliding or canGlide
	end

	local canGlide = false
	function ABB:ShouldShowFadeParent(barName, event, arg1, groupedMouseover)
		if not E.db.abb then return false end

		local barDB = E.db.abb[barName]
		if not barDB or not barDB.inheritGlobalFade then return false end

		if event == 'PLAYER_CAN_GLIDE_CHANGED' then
			local dragonbar = SecureCmdOptionParse('[bonusbar:5] 1; 0')
			if (arg1 and (dragonbar == '0')) or (not arg1 and (dragonbar == '1')) then
				arg1 = false
			end

			canGlide = arg1 and not IsPassenger()
		end

		if event == 'LOADING_SCREEN_DISABLED' or event == 'TAXIMAP_OPENED' or event == 'TAXIMAP_CLOSED' then
			canGlide = false
		end

		local db = ABB:GetTriggerDB(barName)
		local possessbar = SecureCmdOptionParse('[possessbar] 1; 0')
		local _, instanceType = GetInstanceInfo()
		local inInstance = instanceType ~= 'none'
		local inNone = instanceType == 'none'
		local inDungeon = instanceType == 'party'
		local inRaid = instanceType == 'raid'
		local inPvP = (instanceType == 'pvp' or instanceType == 'arena')
		local inScenario = instanceType == 'scenario'
		local inInstanceMods = (db.displayTriggers.inDungeon and db.displayTriggers.inPvP and db.displayTriggers.inRaid and db.displayTriggers.inScenario and db.displayTriggers.inNone) or (not db.displayTriggers.inDungeon and not db.displayTriggers.inPvP and not db.displayTriggers.inRaid and not db.displayTriggers.inScenario and not db.displayTriggers.inNone) and inInstance
		local spellBookMods = (db.displayTriggers.isSpellsBookOpen and db.displayTriggers.isSpecTabOpen and db.displayTriggers.isTalentTabOpen) or (not db.displayTriggers.isSpellsBookOpen and not db.displayTriggers.isSpecTabOpen and not db.displayTriggers.isTalentTabOpen) and (IsSpellBookOpen() or IsSpecTabOpen() or IsTalentTabOpen())
		local mouseover = false
		if db.displayTriggers.mouseover then
			if groupedMouseover == nil then
				groupedMouseover = ABB:IsGroupedMouseoverActive()
			end
			mouseover = groupedMouseover
		end

		return mouseover or ElvUI_KeyBinder and ElvUI_KeyBinder.active
		or (((db.displayTriggers.inInstance and (inInstanceMods or db.displayTriggers.inDungeon))) and inDungeon)
		or (((db.displayTriggers.inInstance and (inInstanceMods or db.displayTriggers.inNone))) and inNone)
		or (((db.displayTriggers.inInstance and (inInstanceMods or db.displayTriggers.inPvP))) and inPvP)
		or (((db.displayTriggers.inInstance and (inInstanceMods or db.displayTriggers.inRaid))) and inRaid)
		or (((db.displayTriggers.inInstance and (inInstanceMods or db.displayTriggers.inScenario))) and inScenario)

		or (E.Retail and (db.displayTriggers.isPlayerSpellsFrameOpen and (spellBookMods or db.displayTriggers.isSpellsBookOpen) and IsSpellBookOpen()))
		or (E.Retail and (db.displayTriggers.isPlayerSpellsFrameOpen and (spellBookMods or db.displayTriggers.isSpecTabOpen) and IsSpecTabOpen()))
		or (E.Retail and (db.displayTriggers.isPlayerSpellsFrameOpen and (spellBookMods or db.displayTriggers.isTalentTabOpen) and IsTalentTabOpen()))
		or (E.Retail and (db.displayTriggers.isProfessionBookOpen and ProfessionsBookFrame and ProfessionsBookFrame:IsShown()))

		or (not E.Retail and (db.displayTriggers.isSpellsBookOpen and IsSpellBookOpen()))
		or (not E.Retail and (db.displayTriggers.isTalentTabOpen and IsTalentTabOpen()))
		or (not E.Retail and (db.displayTriggers.isProfessionBookOpen and _G.SpellBookProfessionFrame and _G.SpellBookProfessionFrame:IsVisible()))

		or (db.displayTriggers.playerCasting and (UnitCastingInfo('player') or UnitChannelInfo('player')))
		or (db.displayTriggers.hasTarget and UnitExists('target'))
		or (db.displayTriggers.hasFocus and UnitExists('focus'))
		or (db.displayTriggers.isPossessed and possessbar == '1')
		or (db.displayTriggers.hasOverridebar and HasOverrideActionBar())
		or ((db.displayTriggers.inCombat == 2 and UnitAffectingCombat('player')) or (db.displayTriggers.inCombat == 1 and not UnitAffectingCombat('player')))
		or (not E.Modern and (db.displayTriggers.notMaxHealth and (UnitHealth('player') ~= UnitHealthMax('player'))))
		or ((db.displayTriggers.onTaxi == 2 and UnitOnTaxi('player')) or (db.displayTriggers.onTaxi == 1 and not UnitOnTaxi('player')))
		or (E.Retail and (db.displayTriggers.isDragonRiding and not IsPassenger() and (canGlide or CanGlide(event))))
		or (not E.Classic and (db.displayTriggers.inVehicle and UnitExists('vehicle') and (not db.displayTriggers.hideAsPassenger or db.displayTriggers.hideAsPassenger and not IsPassenger())))
	end

	function ABB:FadeParent_OnEvent(event, arg1)
		if self == ABB or not self.bar then
			-- Per-bar options can change whether a hovered bar contributes to the group.
			ABB:RefreshAllFadeParents(event, arg1)

			return
		end

		ABB:RefreshFadeParent(self.bar, event, arg1)
	end
end

local function CreateFadeParents(barNum)
	if not barNum then return end
	local barName = type(barNum) == 'string' and barNum or 'bar'..barNum

	local frame = CreateFrame('Frame', 'ABB_FadeParent_'..barName, UIParent)
	ABB.fadeParentTable[barName] = frame
	frame:SetAlpha(1 - (E.db.abb.global.globalFadeAlpha or 0))
	frame:RegisterEvent('PLAYER_REGEN_DISABLED')
	frame:RegisterEvent('PLAYER_REGEN_ENABLED')
	frame:RegisterEvent('PLAYER_TARGET_CHANGED')
	frame:RegisterEvent('LOADING_SCREEN_DISABLED')
	frame:RegisterEvent('TAXIMAP_OPENED')
	frame:RegisterEvent('TAXIMAP_CLOSED')
	frame:RegisterUnitEvent('UNIT_SPELLCAST_START', 'player')
	frame:RegisterUnitEvent('UNIT_SPELLCAST_STOP', 'player')
	frame:RegisterUnitEvent('UNIT_SPELLCAST_CHANNEL_START', 'player')
	frame:RegisterUnitEvent('UNIT_SPELLCAST_CHANNEL_STOP', 'player')
	frame:RegisterUnitEvent('UNIT_HEALTH', 'player')

	if not E.Classic then
		frame:RegisterEvent('PLAYER_FOCUS_CHANGED')
	end

	if E.Retail then
		frame:RegisterUnitEvent('UNIT_SPELLCAST_EMPOWER_START', 'player')
		frame:RegisterUnitEvent('UNIT_SPELLCAST_EMPOWER_STOP', 'player')
		frame:RegisterUnitEvent('UNIT_SPELLCAST_SUCCEEDED', 'player')
		frame:RegisterEvent('PLAYER_MOUNT_DISPLAY_CHANGED')
		frame:RegisterEvent('UPDATE_OVERRIDE_ACTIONBAR')
		frame:RegisterEvent('UPDATE_POSSESS_BAR')
		frame:RegisterEvent('PLAYER_CAN_GLIDE_CHANGED')
	end

	if E.Retail or E.Mists or E.Wrath then
		frame:RegisterEvent('VEHICLE_UPDATE')
		frame:RegisterUnitEvent('UNIT_ENTERED_VEHICLE', 'player')
		frame:RegisterUnitEvent('UNIT_EXITED_VEHICLE', 'player')
	end

	frame:RegisterEvent('UPDATE_VEHICLE_ACTIONBAR')
	frame:RegisterEvent('ZONE_CHANGED_NEW_AREA')

	frame.bar = barName

	frame:SetScript('OnEvent', ABB.FadeParent_OnEvent)
end
local function SetupFadeParents()
	for i = 1, 10 do CreateFadeParents(i) end
	for i = 13, 15 do CreateFadeParents(i) end
	for _, barName in ipairs(specialBars) do CreateFadeParents(barName) end
end

function ABB:PositionAndSizeBar(barNum)
	if not barNum then return end
	local db = E.db.abb[barNum]
	if not db or not db.inheritGlobalFade then return end

	local bar = AB.handledBars[barNum]
	if not bar or not db then return end
	bar:SetParent((db.inheritGlobalFade and ABB.fadeParentTable[barNum]) or E.UIParent)
	bar:SetAlpha(1)

	bar:SetFrameStrata(AB.db[barNum].frameStrata or 'LOW')
	bar:SetFrameLevel(AB.db[barNum].frameLevel)
	bar.backdrop:SetFrameStrata(AB.db[barNum].frameStrata or 'LOW')
	bar.backdrop:SetFrameLevel(AB.db[barNum].frameLevel - 1)
	ABB:RefreshFadeParent(barNum, 'UPDATING_OPTIONS')
end

function ABB:PositionAndSizeBarPet()
	local db = E.db.abb.barPet
	local barDB = AB.db.barPet
	if not db or not barDB or not db.inheritGlobalFade then return end

	local bar = _G.ElvUI_BarPet
	if not bar then return end
	bar:SetParent((db.inheritGlobalFade and ABB.fadeParentTable.barPet) or E.UIParent)
	bar:SetAlpha(1)
	ABB:RefreshFadeParent('barPet', 'UPDATING_OPTIONS')
end

function ABB:PositionAndSizeBarShapeShift()
	local db = E.db.abb.stanceBar
	local barDB = AB.db.stanceBar
	if not db or not barDB or not db.inheritGlobalFade then return end

	local bar = _G.ElvUI_StanceBar
	if not bar then return end
	bar:SetParent((db.inheritGlobalFade and ABB.fadeParentTable.stanceBar) or E.UIParent)
	bar:SetAlpha(1)
	ABB:RefreshFadeParent('stanceBar', 'UPDATING_OPTIONS')
end

local function RefreshWindowTriggers()
	ABB:RefreshAllFadeParents('UPDATING_OPTIONS')
end

local function HookWindowVisibility(frame)
	if not frame then return end

	if not ABB:IsHooked(frame, 'OnShow') then
		ABB:SecureHookScript(frame, 'OnShow', RefreshWindowTriggers)
	end
	if not ABB:IsHooked(frame, 'OnHide') then
		ABB:SecureHookScript(frame, 'OnHide', RefreshWindowTriggers)
	end
end

function ABB:HookBlizzardWindows(event, addon)
	if addon and addon ~= 'Blizzard_PlayerSpells' and addon ~= 'Blizzard_ProfessionsBook'
		and addon ~= 'Blizzard_TalentUI' and addon ~= 'Blizzard_UIPanels_Game' then return end

	HookWindowVisibility(_G.PlayerTalentFrame)
	HookWindowVisibility(_G.SpellBookFrame)
	HookWindowVisibility(_G.SpellBookProfessionFrame)
	HookWindowVisibility(_G.ProfessionsBookFrame)

	local playerSpells = _G.PlayerSpellsFrame
	HookWindowVisibility(playerSpells)
	if playerSpells then
		HookWindowVisibility(playerSpells.TalentsFrame)
		HookWindowVisibility(playerSpells.SpecFrame)
		HookWindowVisibility(playerSpells.SpellBookFrame)
	end

	RefreshWindowTriggers()
end

local function CheckDB()
	for i = 1, 10 do if type(E.db.abb['bar'..i].displayTriggers.inInstance) ~= 'boolean' then E.db.abb['bar'..i].displayTriggers.inInstance = P.abb['bar'..i].displayTriggers.inInstance end end
	for i = 13, 15 do if type(E.db.abb['bar'..i].displayTriggers.inInstance) ~= 'boolean' then E.db.abb['bar'..i].displayTriggers.inInstance = P.abb['bar'..i].displayTriggers.inInstance end end
	for _, barName in ipairs(specialBars) do if type(E.db.abb[barName].displayTriggers.inInstance) ~= 'boolean' then E.db.abb[barName].displayTriggers.inInstance = P.abb[barName].displayTriggers.inInstance end end
end

function ABB:Initialize()
	EP:RegisterPlugin(AddOnName, GetOptions, nil, ABB.versionString)
	if not AB.Initialized then return end

	CheckDB()

	SetupFadeParents()

	ABB:SecureHook(AB, 'PositionAndSizeBar', ABB.PositionAndSizeBar)
	ABB:SecureHook(AB, 'PositionAndSizeBarPet', ABB.PositionAndSizeBarPet)
	ABB:SecureHook(AB, 'PositionAndSizeBarShapeShift', ABB.PositionAndSizeBarShapeShift)

	ABB:RegisterEvent('ADDON_LOADED', 'HookBlizzardWindows')
	ABB:HookBlizzardWindows()

	for barName in pairs(AB.handledBars) do
		AB:PositionAndSizeBar(barName)
	end
	AB:PositionAndSizeBarPet()
	AB:PositionAndSizeBarShapeShift()

	hooksecurefunc(E, 'UpdateDB', ABB.UpdateOptions)
	ABB:UpdateOptions()

	ABB:SecureHookScript(_G.ElvUIBindPopupWindow, 'OnShow', RefreshWindowTriggers)
	ABB:SecureHook(AB, 'ActivateBindMode', RefreshWindowTriggers)
	ABB:SecureHook(AB, 'DeactivateBindMode', RefreshWindowTriggers)

	if not ABBDB then
		_G.ABBDB = {}
	end
end

function ABB:SpellFlyout_OnEnter()
	local anchor = spellFlyoutAnchor(self)
	if not anchor then return end

	local currentBarName = anchor:GetParent().bar
	if currentBarName and not E.db.abb[currentBarName].inheritGlobalFade then return end

	ABB.hoveredFlyoutBarName = currentBarName
	ABB:RefreshAllFadeParents('SPELL_FLYOUT_ENTER')
end

function ABB:SpellFlyout_OnLeave()
	local anchor = spellFlyoutAnchor(self)
	if not anchor then return end

	local currentBarName = anchor:GetParent().bar
	if currentBarName and not E.db.abb[currentBarName].inheritGlobalFade then return end

	if ABB.hoveredFlyoutBarName == currentBarName then
		ABB.hoveredFlyoutBarName = nil
	end

	ABB:RefreshAllFadeParents('SPELL_FLYOUT_LEAVE')
end

ABB:SecureHook(AB, 'FlyoutButton_OnEnter', ABB.FlyoutButton_OnEnter)
ABB:SecureHook(AB, 'FlyoutButton_OnLeave', ABB.FlyoutButton_OnLeave)
ABB:SecureHook(AB, 'SpellFlyout_OnEnter', ABB.SpellFlyout_OnEnter)
ABB:SecureHook(AB, 'SpellFlyout_OnLeave', ABB.SpellFlyout_OnLeave)

E.Libs.EP:HookInitialize(ABB, ABB.Initialize)
