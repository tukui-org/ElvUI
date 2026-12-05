local E, L, V, P, G = unpack(ElvUI)
local TT = E:GetModule('Tooltip')
local DT = E:GetModule('DataTexts')
local AB = E:GetModule('ActionBars')
local S = E:GetModule('Skins')
local B = E:GetModule('Bags')

local ElvUF = E.oUF
local AuraInfo = ElvUF.AuraInfo
local AuraFiltered = ElvUF.AuraFiltered

local _G = _G
local unpack, ipairs, next = unpack, ipairs, next
local tonumber, strlower, floor = tonumber, strlower, floor
local strfind, format, strmatch, gmatch, gsub = strfind, format, strmatch, gmatch, gsub

local CanInspect = CanInspect
local CheckInteractDistance = CheckInteractDistance
local CreateFrame = CreateFrame
local GetCraftReagentItemLink = GetCraftReagentItemLink
local GetCraftSelectionIndex = GetCraftSelectionIndex
local GetGuildInfo = GetGuildInfo
local GetNumGroupMembers = GetNumGroupMembers
local GetRelativeDifficultyColor = GetRelativeDifficultyColor
local GetTime = GetTime
local InCombatLockdown = InCombatLockdown
local IsAltKeyDown = IsAltKeyDown
local IsControlKeyDown = IsControlKeyDown
local IsInGroup = IsInGroup
local IsInRaid = IsInRaid
local IsModifierKeyDown = IsModifierKeyDown
local IsShiftKeyDown = IsShiftKeyDown
local NotifyInspect = NotifyInspect
local UIParent = UIParent
local UnitBattlePetLevel = UnitBattlePetLevel
local UnitBattlePetType = UnitBattlePetType
local UnitClass = UnitClass
local UnitClassification = UnitClassification
local UnitCreatureType = UnitCreatureType
local UnitExists = UnitExists
local UnitGroupRolesAssigned = UnitGroupRolesAssigned
local UnitGUID = UnitGUID
local UnitHasVehicleUI = UnitHasVehicleUI
local UnitHealth = UnitHealth
local UnitHealthMax = UnitHealthMax
local UnitHealthPercent = UnitHealthPercent
local UnitInParty = UnitInParty
local UnitInRaid = UnitInRaid
local UnitIsBattlePetCompanion = UnitIsBattlePetCompanion
local UnitIsDeadOrGhost = UnitIsDeadOrGhost
local UnitIsPlayer = UnitIsPlayer
local UnitIsPVP = UnitIsPVP
local UnitIsTapDenied = UnitIsTapDenied
local UnitIsWildBattlePet = UnitIsWildBattlePet
local UnitLevel = UnitLevel
local UnitName = UnitName
local UnitPVPName = UnitPVPName
local UnitRace = UnitRace
local UnitReaction = UnitReaction
local UnitRealmRelationship = UnitRealmRelationship
local UnitTokenFromGUID = UnitTokenFromGUID
local UnitSex = UnitSex

local TooltipDataType = Enum.TooltipDataType
local ScaleTo100 = CurveConstants.ScaleTo100
local AddLinePreCall = TooltipDataProcessor and TooltipDataProcessor.AddLinePreCall
local AddTooltipPostCall = TooltipDataProcessor and TooltipDataProcessor.AddTooltipPostCall
local GetDisplayedItem = TooltipUtil and TooltipUtil.GetDisplayedItem

local GetItemQualityByID = C_Item.GetItemQualityByID
local GetItemCount = C_Item.GetItemCount
local GetItemInfo = C_Item.GetItemInfo

local GameTooltip, GameTooltipStatusBar = GameTooltip, GameTooltipStatusBar
local C_QuestLog_GetQuestIDForLogIndex = C_QuestLog.GetQuestIDForLogIndex
local C_ChallengeMode_GetDungeonScoreRarityColor = C_ChallengeMode and C_ChallengeMode.GetDungeonScoreRarityColor
local C_CurrencyInfo_GetCurrencyListLink = C_CurrencyInfo.GetCurrencyListLink
local C_CurrencyInfo_GetBackpackCurrencyInfo = C_CurrencyInfo.GetBackpackCurrencyInfo
local C_PetJournal_GetPetTeamAverageLevel = C_PetJournal.GetPetTeamAverageLevel
local C_PetBattles_IsInBattle = C_PetBattles.IsInBattle
local C_PlayerInfo_GetPlayerMythicPlusRatingSummary = C_PlayerInfo.GetPlayerMythicPlusRatingSummary
local C_ClassColor_GetClassColor = C_ClassColor.GetClassColor
local GetCoinTextureString = C_CurrencyInfo.GetCoinTextureString
local GetAuraDataByIndex = C_UnitAuras.GetAuraDataByIndex

local TooltipDataLineType = Enum.TooltipDataLineType
local LINETYPE_SELLPRICE = TooltipDataLineType.SellPrice

local HIGHLIGHT_FONT_COLOR = HIGHLIGHT_FONT_COLOR
local PRIEST_COLOR = RAID_CLASS_COLORS.PRIEST
local UNKNOWN = UNKNOWN

-- Custom to find LEVEL string on tooltip
local LEVEL1 = strlower(_G.TOOLTIP_UNIT_LEVEL:gsub('%s?%%s%s?%-?',''))
local LEVEL2 = strlower((_G.TOOLTIP_UNIT_LEVEL_RACE or _G.TOOLTIP_UNIT_LEVEL_CLASS):gsub('^%%2$s%s?(.-)%s?%%1$s','%1'):gsub('^%-?г?о?%s?',''):gsub('%s?%%s%s?%-?',''))
local TAPPED_COLOR = { r=0.6, g=0.6, b=0.6 }
local IDNumber = '|cFFCA3C3C%s:|r %d'
local IDString = '|cFFCA3C3C%s:|r %s'
local AFK_LABEL = ' |cffFFFFFF[|r|cffFF9900'..L["AFK"]..'|r|cffFFFFFF]|r'
local DND_LABEL = ' |cffFFFFFF[|r|cffFF3333'..L["DND"]..'|r|cffFFFFFF]|r'
local genderTable = { _G.UNKNOWN..' ', _G.MALE..' ', _G.FEMALE..' ' }
local blanchyFix = '|n%s*|n' -- thanks blizz -x- lol
local whiteRGB = { r = 1, g = 1, b = 1, a = 1 }
local FACTION_CUSTOM = Mixin({}, ColorMixin)

local englishRaces = {
	Pandaren = true,
	Dracthyr = true,
	EarthenDwarf = true,
	Harronir = true
}

function TT:IsModKeyDown(db)
	local k = db or TT.db.modifierID -- defaulted to 'HIDE' unless otherwise specified
	return k == 'SHOW' or ((k == 'SHIFT' and IsShiftKeyDown()) or (k == 'CTRL' and IsControlKeyDown()) or (k == 'ALT' and IsAltKeyDown()))
end

function TT:UpdateAuraSpellIDCVar()
	if not E.Modern then return end

	-- Blizzard resets tooltipShowAuraSpellIDs to 0 between sessions
	E:SetCVar('tooltipShowAuraSpellIDs', TT:IsModKeyDown())
end

function TT:SetCompareItems(tt, value)
	if E.Modern or tt ~= GameTooltip then return end

	tt.supportsItemComparison = value
end

function TT:GameTooltip_SetDefaultAnchor(tt, parent) -- Gamepad radial passes a plain frame without GetAnchorType
	if not E.private.tooltip.enable or not TT.db.visibility or (tt:IsForbidden() or not tt.GetAnchorType or tt:GetAnchorType() ~= 'ANCHOR_NONE') then
		return
	elseif (InCombatLockdown() and not TT:IsModKeyDown(TT.db.visibility.combatOverride)) or (not AB.KeyBinder.active and not TT:IsModKeyDown(TT.db.visibility.actionbars) and AB.handledbuttons[tt:GetOwner()]) then
		TT:SetCompareItems(tt, nil)

		tt:Hide() -- during kb mode this will trigger AB.ShowBinds
		return
	end

	TT:SetCompareItems(tt, true)

	if GameTooltipStatusBar then
		local spacing = E.Spacing * 3
		local position = TT.db.healthBar.statusPosition
		GameTooltipStatusBar:SetAlpha(position == 'DISABLED' and 0 or 1)

		if position == 'BOTTOM' then
			GameTooltipStatusBar:ClearAllPoints()
			GameTooltipStatusBar:Point('TOPLEFT', tt, 'BOTTOMLEFT', E.Border, -spacing)
			GameTooltipStatusBar:Point('TOPRIGHT', tt, 'BOTTOMRIGHT', -E.Border, -spacing)
		elseif position == 'TOP' then
			GameTooltipStatusBar:ClearAllPoints()
			GameTooltipStatusBar:Point('BOTTOMLEFT', tt, 'TOPLEFT', E.Border, spacing)
			GameTooltipStatusBar:Point('BOTTOMRIGHT', tt, 'TOPRIGHT', -E.Border, spacing)
		end
	end

	if parent and not parent:IsForbidden() then
		if TT.db.cursorAnchor then
			tt:SetOwner(parent, TT.db.cursorAnchorType, TT.db.cursorAnchorX, TT.db.cursorAnchorY)
			return
		else
			tt:SetOwner(parent, 'ANCHOR_NONE')
		end
	end

	local _, anchor = tt:GetPoint()
	local TooltipMover = _G.TooltipMover
	local RightChatPanel = _G.RightChatPanel

	if anchor == nil or anchor == B.BagFrame or anchor == RightChatPanel or anchor == TooltipMover or anchor == _G.GameTooltipDefaultContainer or anchor == UIParent or anchor == E.UIParent then
		tt:ClearAllPoints()

		local anchorBags = TT.db.anchorToBags
		local anchorFrame = anchorBags ~= 'DISABLED' and ((B.BagFrame and B.BagFrame:IsShown() and B.BagFrame) or (not E:HasMoverBeenMoved('TooltipMover') and RightChatPanel:GetAlpha() == 1 and RightChatPanel:IsShown() and RightChatPanel))
		if anchorFrame then
			tt:Point(E.InversePoints[anchorBags], anchorFrame, anchorBags, TT.db.xOffset, TT.db.yOffset)
			return -- dont fallback to the mover
		end

		local point = E:GetScreenQuadrant(TooltipMover)
		if point == 'LEFT' then
			point = 'BOTTOMLEFT'
		elseif point == 'RIGHT' or point == 'CENTER' then
			point = 'BOTTOMRIGHT'
		end

		tt:Point(point, TooltipMover, E.InversePoints[point], TT.db.xOffset, TT.db.yOffset)
	end
end

function TT:RemoveTrashLines(tt)
	if tt:IsForbidden() then return end

	local info = tt:GetTooltipData()
	if not (info and info.lines[3]) then return end

	local allowPVP = TT.db.allowTagPVP
	local allowFaction = TT.db.allowTagFaction
	for i, line in next, info.lines, 3 do
		local text = line and line.leftText
		if E:NotSecretValue(text) then -- are only some lines secret?
			if not text or text == '' then
				break
			elseif (not allowPVP and text == _G.PVP) or (not allowFaction and (text == _G.FACTION_ALLIANCE or text == _G.FACTION_HORDE)) then
				local left = _G['GameTooltipTextLeft'..i]
				left:SetText('')
				left:Hide()
			end
		end
	end
end

function TT:GetLevelLine(tt, offset, raw)
	if tt:IsForbidden() then return end

	local info = tt:GetTooltipData()
	if not (info and info.lines[offset]) then return end

	for i, line in next, info.lines, offset do
		local text = line and line.leftText
		if E:NotSecretValue(text) then -- are only some lines secret?
			if not text or text == '' then return end

			local lower = strlower(text)
			if lower and (strfind(lower, LEVEL1) or strfind(lower, LEVEL2)) then
				if raw then
					return line, info.lines[i+1]
				else
					return _G['GameTooltipTextLeft'..i], _G['GameTooltipTextLeft'..i+1]
				end
			end
		end
	end
end

function TT:SetUnitText(tt, unit, isPlayerUnit)
	local name, realm = UnitName(unit)

	if isPlayerUnit and E:NotSecretUnit(unit) then
		local localeClass, className = UnitClass(unit)
		if not localeClass or not className then return end

		local nameColor = E:ClassColor(className) or PRIEST_COLOR
		local guildName, guildRankName, _, guildRealm = GetGuildInfo(unit)
		if E:IsSecretValue(guildName) then
			guildName, guildRankName, guildRealm = nil, nil, nil
		end

		local pvpName, gender = UnitPVPName(unit), UnitSex(unit)
		local relationship = UnitRealmRelationship(unit)
		local isShiftKeyDown = IsShiftKeyDown()

		local displayName = TT.db.playerTitles and (pvpName and pvpName ~= '') and pvpName or nil
		if E.Forever then
			if realm and not displayName then -- title adds LastName
				displayName = format('%s %s', name, realm)
			end
		elseif realm and realm ~= '' then
			if isShiftKeyDown or TT.db.alwaysShowRealm then
				displayName = format('%s-%s', name, realm)
			elseif relationship == _G.LE_REALM_RELATION_COALESCED then
				displayName = format('%s%s', name, _G.FOREIGN_SERVER_LABEL)
			elseif relationship == _G.LE_REALM_RELATION_VIRTUAL then
				displayName = format('%s%s', name, _G.INTERACTIVE_SERVER_LABEL)
			end
		end

		local awayText = E:UnitIsAFK(unit) and AFK_LABEL or E:UnitIsDND(unit) and DND_LABEL or ''
		_G.GameTooltipTextLeft1:SetFormattedText('%s%s', nameColor:WrapTextInColorCode(displayName or name or UNKNOWN), awayText)

		local levelLine, specLine = TT:GetLevelLine(tt, (guildName and not E.Classic and 2) or 1)
		if guildName then
			if not E.Forever and (guildRealm and isShiftKeyDown) then
				guildName = guildName..'-'..guildRealm
			end

			local text = TT.db.guildRanks and format('<|cff00ff10%s|r> [|cff00ff10%s|r]', guildName, guildRankName) or format('<|cff00ff10%s|r>', guildName)
			if levelLine == _G.GameTooltipTextLeft2 then
				tt:AddLine(text, 1, 1, 1)
			else
				_G.GameTooltipTextLeft2:SetText(text)
			end
		end

		if levelLine then
			local race, englishRace = UnitRace(unit)
			if E:IsSecretValue(race) or E:IsSecretValue(englishRace) then
				race, englishRace = nil, nil
			end

			local _, localizedFaction = E:GetUnitBattlefieldFaction(unit)
			if localizedFaction and englishRaces[englishRace] then
				race = format('%s %s', localizedFaction, race)
			end

			local levelText
			local realLevel = UnitLevel(unit)
			local effectiveLevel = E:UnitEffectiveLevel(unit)
			local diffColor = E:GetCreatureDifficultyColor(effectiveLevel)
			local shownLevel = effectiveLevel > 0 and effectiveLevel or '??'
			local unitGender = TT.db.gender and (E:NotSecretValue(gender) and genderTable[gender]) or ''
			local hexColor = E:RGBToHex(diffColor.r, diffColor.g, diffColor.b)
			if effectiveLevel < realLevel then
				levelText = format('%s%s|r |cffFFFFFF(%s)|r %s%s', hexColor, shownLevel, realLevel, unitGender, race or '')
			else
				levelText = format('%s%s|r %s%s', hexColor, shownLevel, unitGender, race or '')
			end

			if E.Modern then
				local specText = specLine and specLine:GetText()
				if specText then -- this might explode because of guildName
					specLine:SetText(nameColor:WrapTextInColorCode(specText))
				end
			else -- put the class in classic
				levelText = format('%s %s', levelText, nameColor:WrapTextInColorCode(localeClass))
			end

			levelLine:SetText(levelText)
		end

		if TT.db.showElvUIUsers then
			local nameRealm = E:GetNameRealm(name, realm)
			local userVersion = E.UserList[nameRealm]
			if userVersion then
				local same = userVersion == E.version
				tt:AddDoubleLine(L["ElvUI Version:"], format('%.2f', userVersion), nil, nil, nil, same and 0.2 or 1, same and 1 or 0.2, 0.2)
			end
		end

		return nameColor
	else
		local isPetCompanion = not E.Classic and UnitIsBattlePetCompanion(unit)
		local levelLine, classLine = TT:GetLevelLine(tt, 1)
		if levelLine then
			local pvpFlag, classificationString, diffColor, level = '', ''
			local creatureClassification = UnitClassification(unit)
			local creatureType = UnitCreatureType(unit)

			if isPetCompanion or (not E.Classic and UnitIsWildBattlePet(unit)) then
				level = UnitBattlePetLevel(unit)

				local petType = UnitBattlePetType(unit)
				local petClass = _G['BATTLE_PET_NAME_'..petType]
				if creatureType then
					creatureType = format('%s %s', creatureType, petClass)
				else
					creatureType = petClass
				end

				local teamLevel = C_PetJournal_GetPetTeamAverageLevel()
				if teamLevel then
					diffColor = GetRelativeDifficultyColor(teamLevel, level)
				else
					diffColor = E:GetCreatureDifficultyColor(level)
				end
			else
				level = E:UnitEffectiveLevel(unit)
				diffColor = E:GetCreatureDifficultyColor(level)
			end

			local unitPVP = UnitIsPVP(unit)
			if E:NotSecretValue(unitPVP) and unitPVP then
				pvpFlag = format(' (%s)', _G.PVP_ENABLED)
			end

			if creatureClassification == 'rare' or creatureClassification == 'elite' or creatureClassification == 'rareelite' or creatureClassification == 'worldboss' then
				classificationString = format('%s %s|r', E:CallTag('classificationcolor', unit), E:CallTag('classification', unit))
			end

			levelLine:SetFormattedText('|cff%02x%02x%02x%s|r%s %s%s', diffColor.r * 255, diffColor.g * 255, diffColor.b * 255, level > 0 and level or '??', classificationString, creatureType or '', pvpFlag)

			if classLine then
				local classText = classLine:GetText()
				if E:NotSecretValue(classText) and (classText == creatureType) then
					classLine:SetText('') -- so just hide this one, we put it on the level line
					classLine:Hide()
				end
			end
		end

		local unitReaction = UnitReaction(unit, 'player')
		local factionColor = TT.db.useCustomFactionColors and TT.db.factionColors[unitReaction]
		if factionColor then
			FACTION_CUSTOM:SetRGB(factionColor.r, factionColor.g, factionColor.b)
		end

		local nameColor = unitReaction and ((factionColor and FACTION_CUSTOM) or ElvUF.colors.reaction[unitReaction]) or PRIEST_COLOR
		if not isPetCompanion then
			_G.GameTooltipTextLeft1:SetText(nameColor:WrapTextInColorCode(name or UNKNOWN))
		end

		return (UnitIsTapDenied(unit) and TAPPED_COLOR) or nameColor
	end
end

local inspectGUIDCache = {}
function TT:PopulateInspectGUIDCache(unitGUID, itemLevel)
	if itemLevel then
		local inspectCache = inspectGUIDCache[unitGUID]
		if inspectCache then
			inspectCache.time = GetTime()
			inspectCache.itemLevel = itemLevel
		end

		GameTooltip.ItemLevelShown = true
		GameTooltip:AddDoubleLine(L["Item Level:"], itemLevel, nil, nil, nil, 1, 1, 1)
		GameTooltip:Show()
	end
end

function TT:INSPECT_READY(event, unitGUID)
	if (unitGUID and E:NotSecretValue(unitGUID)) and (E:UnitExists('mouseover') and UnitGUID('mouseover') == unitGUID) then
		local itemLevel, retryUnit, retryTable, iLevelDB = E:GetUnitItemLevel('mouseover')
		if itemLevel == 'tooSoon' then
			E:Delay(0.05, function()
				local canUpdate = true
				for _, x in ipairs(retryTable) do
					local slotInfo = E:GetGearSlotInfo(retryUnit, x)
					if slotInfo == 'tooSoon' then
						canUpdate = false
					else
						iLevelDB[x] = slotInfo.iLvl
					end
				end

				if canUpdate then
					local calculateItemLevel = E:CalculateAverageItemLevel(iLevelDB, retryUnit)
					TT:PopulateInspectGUIDCache(unitGUID, calculateItemLevel)
				end
			end)
		else
			TT:PopulateInspectGUIDCache(unitGUID, itemLevel)
		end
	end

	if event then
		TT:UnregisterEvent(event)
	end
end

local lastGUID
function TT:AddInspectInfo(tt, unit, numTries, r, g, b)
	if tt.ItemLevelShown or (not unit) or (numTries > 3) or not UnitIsPlayer(unit) or not CanInspect(unit) or ((E.Wrath or E.Mists) and not CheckInteractDistance(unit, 4)) then return end

	local unitGUID = UnitGUID(unit)
	if not unitGUID or E:IsSecretValue(unitGUID) then return end

	local cache = inspectGUIDCache[unitGUID]
	if unitGUID == E.myguid then
		tt.ItemLevelShown = true
		tt:AddDoubleLine(L["Item Level:"], E:GetUnitItemLevel(unit), nil, nil, nil, 1, 1, 1)
	elseif cache and cache.time then
		local itemLevel = cache.itemLevel
		if not itemLevel or (GetTime() - cache.time > 120) then
			cache.time, cache.itemLevel = nil, nil
			return E:Delay(0.33, TT.AddInspectInfo, TT, tt, unit, numTries + 1, r, g, b)
		end

		tt.ItemLevelShown = true
		tt:AddDoubleLine(L["Item Level:"], itemLevel, nil, nil, nil, 1, 1, 1)
	elseif unitGUID then
		if not inspectGUIDCache[unitGUID] then
			inspectGUIDCache[unitGUID] = { unitColor = {r, g, b} }
		end

		if lastGUID ~= unitGUID then
			lastGUID = unitGUID

			NotifyInspect(unit)

			TT:RegisterEvent('INSPECT_READY')
		else
			TT:INSPECT_READY(nil, unitGUID)
		end
	end
end

function TT:CheckMountInfo(tt, aura)
	local mountID = E.MountIDs[aura.spellId]
	if not mountID then return end

	tt:AddDoubleLine(format('%s:', _G.MOUNT), aura.name, nil, nil, nil, 1, 1, 1)

	local sourceText = IsControlKeyDown() and E.MountText[mountID]
	local mountText = sourceText and gsub(sourceText, blanchyFix, '|n')
	if mountText then
		local sourceModified = gsub(mountText, '|n', '\10')
		for x in gmatch(sourceModified, '[^\10]+\10?') do
			local left, right = strmatch(x, '(.-|r)%s?([^\10]+)\10?')
			if left and right then
				tt:AddDoubleLine(left, right, nil, nil, nil, 1, 1, 1)
			else
				tt:AddDoubleLine(_G.FROM, gsub(mountText, '|c%x%x%x%x%x%x%x%x',''), nil, nil, nil, 1, 1, 1)
			end
		end
	end

	return true
end

function TT:AddMountModernInfo(tt, unit)
	local index = 1
	local aura = GetAuraDataByIndex(unit, index, 'HELPFUL')
	while aura do
		if E:IsSecretValue(aura.spellId) or TT:CheckMountInfo(tt, aura) then
			break
		end

		index = index + 1
		aura = GetAuraDataByIndex(unit, index, 'HELPFUL')
	end
end

function TT:AddMountLegacyInfo(tt, unit)
	if ElvUF:ShouldSkipAuraUpdate(tt, 'ADD_MOUNT_INFO', unit) then return end

	local unitAuraFiltered = AuraFiltered.HELPFUL[unit]
	local auraInstanceID, aura = next(unitAuraFiltered)
	while aura do
		if E:IsSecretValue(aura.spellId) or TT:CheckMountInfo(tt, aura) then
			break
		end

		auraInstanceID, aura = next(unitAuraFiltered, auraInstanceID)
	end
end

function TT:AddTargetInfo(tt, unit)
	local unitTarget = unit..'target'
	if unit ~= 'player' and UnitExists(unitTarget) then
		local targetColor
		if E:IsSecretUnit(unitTarget) then
			local _, className = UnitClass(unitTarget)
			targetColor = C_ClassColor_GetClassColor(className) or PRIEST_COLOR
		elseif UnitIsPlayer(unitTarget) and (not (E.Retail or E.Wrath or E.Mists) or not UnitHasVehicleUI(unitTarget)) then
			local _, className = UnitClass(unitTarget)
			targetColor = E:ClassColor(className) or PRIEST_COLOR
		else
			local unitReaction = UnitReaction(unitTarget, 'player')
			local factionColor = TT.db.useCustomFactionColors and TT.db.factionColors[unitReaction]
			if factionColor then
				FACTION_CUSTOM:SetRGB(factionColor.r, factionColor.g, factionColor.b)
			end

			targetColor = (factionColor and FACTION_CUSTOM) or ElvUF.colors.reaction[unitReaction] or PRIEST_COLOR
		end

		local targetName = E:GetUnitNameFull(unitTarget) or UNKNOWN
		tt:AddDoubleLine(format('%s:', _G.TARGET), targetColor:WrapTextInColorCode(targetName))
	end

	-- even though technically this would work on retail it
	-- we stop it because unitFound is always secret when we need it
	if E.Modern or not IsInGroup() then return end

	local text, count = '', 0
	local isInRaid = IsInRaid()
	for i = 1, GetNumGroupMembers() do
		local groupUnit = (isInRaid and 'raid' or 'party')..i
		local unitFound = E:UnitNotUnit(groupUnit, 'player') and E:UnitIsUnit(groupUnit..'target', unit)
		if E:NotSecretValue(unitFound) and unitFound then
			local _, className = UnitClass(groupUnit)
			local classColor
			if E:IsSecretUnit(groupUnit) then
				classColor = C_ClassColor_GetClassColor(className) or PRIEST_COLOR
			else
				classColor = E:ClassColor(className) or PRIEST_COLOR
			end

			local unitName = E:GetUnitNameFull(groupUnit) or UNKNOWN
			text = format('%s, %s', text, classColor:WrapTextInColorCode(unitName))
			count = count + 1
		end
	end

	if count > 0 then
		tt:AddLine(format('%s (|cffffffff%d|r): %s', L["Targeted By:"], count, text), nil, nil, nil, true)
	end
end

function TT:AddRoleInfo(tt, unit)
	if not IsInGroup() then return end

	local unitRaid, unitParty = UnitInRaid(unit), UnitInParty(unit)
	local unitSecret = E:IsSecretValue(unitRaid) or E:IsSecretValue(unitParty)
	if unitSecret or not (unitRaid or unitParty) then return end

	local role = UnitGroupRolesAssigned(unit)
	if E:IsSecretValue(role) or (not role or role == 'NONE') then return end

	local r, g, b
	if role == 'HEALER' then
		role, r, g, b = L["Healer"], 0, 1, .59
	elseif role == 'TANK' then
		role, r, g, b = L["Tank"], .16, .31, .61
	elseif role == 'DAMAGER' then
		role, r, g, b = L["DPS"], .77, .12, .24
	end

	tt:AddDoubleLine(format('%s:', _G.ROLE), role, nil, nil, nil, r or 1, g or 1, b or 1)
end

function TT:AddMythicInfo(tt, unit)
	local info = C_PlayerInfo_GetPlayerMythicPlusRatingSummary(unit)
	local score = info and info.currentSeasonScore
	if score and score > 0 then
		local color = (TT.db.dungeonScoreColor and C_ChallengeMode_GetDungeonScoreRarityColor(score)) or whiteRGB

		if TT.db.dungeonScore then
			tt:AddDoubleLine(L["Mythic+ Score:"], score, nil, nil, nil, color.r, color.g, color.b)
		end

		if TT.db.mythicBestRun then
			local bestRun = 0
			for _, run in next, info.runs do
				if run.finishedSuccess and run.bestRunLevel > bestRun then
					bestRun = run.bestRunLevel
				end
			end

			if bestRun > 0 then
				tt:AddDoubleLine(L["Mythic+ Best Run:"], bestRun, nil, nil, nil, color.r, color.g, color.b)
			end
		end
	end
end

function TT:SetUnitInfo(tt, unit, data)
	local isShiftKeyDown = IsShiftKeyDown()
	local isControlKeyDown = IsControlKeyDown()
	local isInCombat = InCombatLockdown()

	TT:RemoveTrashLines(tt) -- text here can be a secret

	local isPlayerUnit = UnitIsPlayer(unit)
	local color = TT:SetUnitText(tt, unit, isPlayerUnit)

	if TT.db.targetInfo and not isShiftKeyDown and not isControlKeyDown then
		TT:AddTargetInfo(tt, unit)
	end

	if TT.db.role and E.allowRoles then
		TT:AddRoleInfo(tt, unit)
	end

	if not isInCombat and not isShiftKeyDown and (isPlayerUnit and unit ~= 'player') and TT.db.showMount then
		if not E.Modern then
			TT:AddMountLegacyInfo(tt, unit)
		elseif not E:IsRestrictedAuras() then
			TT:AddMountModernInfo(tt, unit)
		end
	end

	if E.Retail and not isInCombat then
		if TT.db.mythicDataEnable then
			TT:AddMythicInfo(tt, unit)
		end
	end

	if (E.Modern or E.Wrath or E.Mists) and not isInCombat and isShiftKeyDown and isPlayerUnit and TT.db.inspectDataEnable and not tt.ItemLevelShown then
		if color then
			TT:AddInspectInfo(tt, unit, 0, color.r, color.g, color.b)
		else
			TT:AddInspectInfo(tt, unit, 0, 0.9, 0.9, 0.9)
		end
	end

	if not isPlayerUnit and TT:IsModKeyDown() and not ((E.Retail or E.Mists) and C_PetBattles_IsInBattle()) then
		local guid = (data and data.guid) or UnitGUID(unit) or ''
		local id = E:NotSecretValue(guid) and tonumber(strmatch(guid, '%-(%d-)%-%x-$'), 10)
		if id then -- NPC ID's
			tt:AddLine(format(IDNumber, _G.ID, id))
		end
	end

	return color
end

function TT:GetDisplayedUnit(tt)
	if not tt.GetPrimaryTooltipData then
		local _, unit = tt:GetUnit()
		return unit
	end

	if not tt:IsTooltipType(TooltipDataType.Unit) then
		return -- tooltip not a unit
	end

	local data = tt:GetPrimaryTooltipData()
	if not data or not data.guid then return end

	return UnitTokenFromGUID(data.guid)
end

function TT:GetUnitToken(tt)
	if not tt or tt:IsForbidden() then return end

	local mouseover = UnitExists('mouseover') and 'mouseover'
	local unit = TT:GetDisplayedUnit(tt)
	if unit then
		return (E:NotSecretValue(unit) and UnitExists(unit) and unit) or mouseover or nil
	end

	local focus = E:GetMouseFocus()
	local focusUnit = focus and focus.GetAttribute and focus:GetAttribute('unit')
	if focusUnit then
		return (E:NotSecretValue(focusUnit) and UnitExists(focusUnit) and focusUnit) or mouseover or nil
	end
end

function TT:GameTooltip_OnTooltipSetUnit(data)
	if self:IsForbidden() or (self ~= GameTooltip) or not TT.db.visibility then return end

	if (self:GetOwner() ~= UIParent) and not TT:IsModKeyDown(TT.db.visibility.unitFrames) then
		self:Hide()

		return
	end

	local unit = TT:GetUnitToken(self)
	local color = unit and TT:SetUnitInfo(self, unit, data)
	if color then
		GameTooltipStatusBar:SetStatusBarColor(color.r, color.g, color.b)
	else
		GameTooltipStatusBar:SetStatusBarColor(0.6, 0.6, 0.6)
	end
end

function TT:GameTooltipStatusBar_UpdateUnitHealth(bar)
	local statusText = bar.Text
	if not statusText or not TT.db.healthBar.text then return end

	local now = GetTime() -- blizzard calls this from the bars OnUpdate every frame
	if bar.textNeedsUpdate and (now - bar.textNeedsUpdate) < 0.1 then return end
	bar.textNeedsUpdate = now

	local tt = bar:GetParent()
	local unit = TT:GetUnitToken(tt)

	if unit and TT.db.healthBar.short then
		local current = UnitHealth(unit)
		local maximum = UnitHealthMax(unit)
		if current and maximum then
			local currentAbbrev = E:AbbreviateNumbers(current, E.Abbreviate.short)
			local maximumAbbrev = E:AbbreviateNumbers(maximum, E.Abbreviate.short)
			statusText:SetFormattedText('%s / %s', currentAbbrev, maximumAbbrev)

			return
		end
	end

	-- fallback to percent if possible
	local perc = unit and UnitHealthPercent(unit, true, ScaleTo100)
	if perc then
		statusText:SetFormattedText('%d%%', perc)
	else
		statusText:SetText('')
	end
end

function TT:GameTooltipStatusBar_OnValueChanged(bar, current)
	local statusText = bar.Text
	if not statusText or not current or not TT.db.healthBar.text then return end

	local tt = bar:GetParent()
	local unit = TT:GetUnitToken(tt)

	-- check if dead
	if current == 0 or (unit and UnitIsDeadOrGhost(unit)) then
		statusText:SetText(_G.DEAD)
	else
		local maximum, _
		if unit then -- try to get the real health values if possible
			current, maximum = UnitHealth(unit), UnitHealthMax(unit)
		else
			_, maximum = bar:GetMinMaxValues()
		end

		-- return what we got
		if current > 0 and maximum == 1 then
			statusText:SetFormattedText('%d%%', floor(current * 100))
		else
			local currentShort = E:ShortValue(current)
			local maximumShort = E:ShortValue(maximum)
			statusText:SetFormattedText('%s / %s', currentShort, maximumShort)
		end
	end
end

function TT:GameTooltip_OnTooltipCleared(tt)
	if tt:IsForbidden() then return end

	if tt.qualityChanged then
		tt.qualityChanged = nil

		local r, g, b = 1, 1, 1
		if E.private.skins.blizzard.enable and E.private.skins.blizzard.tooltip then
			r, g, b = unpack(E.media.bordercolor)
		end

		tt:SetBackdropBorderColor(r, g, b)
	end

	tt.ItemLevelShown = nil

	if tt.ItemTooltip then
		tt.ItemTooltip:Hide()
	end
end

function TT:EmbeddedItemTooltip_ID(tt, id)
	if tt:IsForbidden() then return end
	if tt.Tooltip:IsShown() and TT:IsModKeyDown() then
		tt.Tooltip:AddLine(format(IDNumber, _G.ID, id))
		tt.Tooltip:Show()
	end
end

function TT:EmbeddedItemTooltip_QuestReward(tt)
	if tt:IsForbidden() then return end
	if tt.Tooltip:IsShown() and TT:IsModKeyDown() then
		tt.Tooltip:AddLine(format(IDNumber, _G.ID, tt.itemID or tt.spellID))
		tt.Tooltip:Show()
	end
end

function TT:GameTooltip_OnTooltipSetItem(data)
	if (self ~= GameTooltip and self ~= _G.ShoppingTooltip1 and self ~= _G.ShoppingTooltip2) or self:IsForbidden() or not TT.db.visibility then return end

	local owner = self:GetOwner()
	local ownerName = owner and owner.GetName and owner:GetName()
	if ownerName and (strfind(ownerName, 'ElvUI_Container') or strfind(ownerName, 'ElvUI_BankContainer')) and not TT:IsModKeyDown(TT.db.visibility.bags) then
		self:Hide()
		return
	end

	local itemID, bagCount, bankCount, stackSize
	local modKey = TT:IsModKeyDown()

	local GetItem = GetDisplayedItem or self.GetItem
	if GetItem then
		local name, link = GetItem(self)

		if not E.Modern and name == '' and _G.CraftFrame and _G.CraftFrame:IsShown() then
			local reagentIndex = ownerName and tonumber(strmatch(ownerName, 'Reagent(%d+)'))
			if reagentIndex then link = GetCraftReagentItemLink(GetCraftSelectionIndex(), reagentIndex) end
		end

		if not link then return end

		local quality = (self.SetBackdropBorderColor and TT.db.itemQuality) and GetItemQualityByID(link)
		if quality and quality > 1 then
			local r, g, b = E:GetItemQualityColor(quality)

			self:SetBackdropBorderColor(r, g, b)

			self.qualityChanged = true
		end

		if modKey then
			itemID = format(IDString, _G.ID, (data and data.id) or strmatch(link, ':(%w+)'))
		end

		if not TT.db.modifierCount or modKey then
			local count = GetItemCount(link)
			local itemCount = TT.db.itemCount
			if itemCount.bags then
				bagCount = format(IDNumber, L["Bags"], count)
			end

			if itemCount.bank then
				local bank = GetItemCount(link, true, nil, TT.db.includeReagents, TT.db.includeWarband)
				local amount = bank and (bank - count)
				if amount and amount > 0 then
					bankCount = format(IDNumber, L["Bank"], amount)
				end
			end

			if itemCount.stack then
				local _, _, _, _, _, _, _, stack = GetItemInfo(link)
				if stack and stack > 1 then
					stackSize = format(IDNumber, L["Stack Size"], stack)
				end
			end
		end
	elseif modKey then
		local id = data and data.id
		if id then
			itemID = format(IDString, _G.ID, id)
		end
	end

	if itemID or bagCount or bankCount or stackSize then
		self:AddLine(' ')
		self:AddDoubleLine(itemID or ' ', bagCount or bankCount or stackSize or ' ')
	end

	if (bagCount and bankCount) then
		self:AddDoubleLine(' ', bankCount)
	end

	if (bagCount or bankCount) and stackSize then
		self:AddDoubleLine(' ', stackSize)
	end
end

function TT:GameTooltip_AddQuestRewardsToTooltip(tt, questID)
	if not (tt and questID and tt.progressBar) or tt:IsForbidden() then return end

	local _, max = tt.progressBar:GetMinMaxValues()
	S:StatusBarColorGradient(tt.progressBar, tt.progressBar:GetValue(), max)
end

function TT:GameTooltip_ClearProgressBars(tt)
	tt.progressBar = nil
end

function TT:GameTooltip_ShowProgressBar(tt)
	if not tt or not tt.progressBarPool or tt:IsForbidden() then return end

	local sb = tt.progressBarPool:GetNextActive()
	if not sb or not sb.Bar then return end

	tt.progressBar = sb.Bar

	if not sb.Bar.backdrop then
		sb.Bar:StripTextures()
		sb.Bar:CreateBackdrop('Transparent', nil, true)
		sb.Bar:SetStatusBarTexture(E.media.normTex)
	end
end

function TT:GameTooltip_ShowStatusBar(tt)
	if not tt or not tt.statusBarPool or tt:IsForbidden() then return end

	local sb = tt.statusBarPool:GetNextActive()
	if not sb or sb.backdrop then return end

	sb:StripTextures()
	sb:CreateBackdrop(nil, nil, true, true)
	sb:SetStatusBarTexture(E.media.normTex)
end

function TT:SetStyle(tt, _, isEmbedded)
	if not tt or (tt == E.ScanTooltip or isEmbedded or tt.IsEmbedded) or tt:IsForbidden() then return end

	if tt.Delimiter1 then tt.Delimiter1:SetTexture() end
	if tt.Delimiter2 then tt.Delimiter2:SetTexture() end
	if tt.NineSlice then tt.NineSlice:SetAlpha(0) end

	-- blizzard calls this from GameTooltip_OnHide on every hide, which is not required
	if tt.template == 'Transparent' and tt.customBackdropAlpha == TT.db.colorAlpha then return end

	-- Blizzard_MoneyFrame/Mainline/MoneyFrame.lua: secrets cause `MoneyFrame_Update` to crash out via `GameTooltip:SetLootItem(id)`
	-- Blizzard_SharedXML/Tooltip/TooltipComparisonManager.lua: secrets cause comparison system to crash out.  use `alwaysCompareItems 0`
	if E:NotSecretValue(tt:GetWidth()) then
		tt.customBackdropAlpha = TT.db.colorAlpha
		tt:SetTemplate('Transparent')
	end
end

function TT:PLAYER_ENTERING_WORLD(_, initLogin, isReload)
	if initLogin or isReload then
		TT:UpdateAuraSpellIDCVar()
	end
end

do
	local info = {}
	local backdrop = { backdropInfo = info }
	function TT:SetAuraButtonTooltipStyle()
		if not (E.private.skins.blizzard.enable and E.private.skins.blizzard.tooltip) then return end

		local inbound = _G.AuraContainerInbound
		if not inbound or not inbound.SetTooltipBackdrop then return end

		info.bgFile = E.media.blankTex
		info.edgeFile = E.media.blankTex
		info.edgeSize = E:Scale(E.twoPixelsPlease and 2 or 1) -- match SetTemplate edgeSize
		info.borderColor = E:SetColorTable(info.borderColor, E.media.bordercolor)
		info.centerColor = E:SetColorTable(info.centerColor, E.media.backdropfadecolor)
		info.centerColor.a = TT.db.colorAlpha -- override the alpha channel

		backdrop.borderColor = info.borderColor
		backdrop.centerColor = info.centerColor

		inbound.SetTooltipBackdrop(backdrop)
	end
end

function TT:MODIFIER_STATE_CHANGED()
	TT:UpdateAuraSpellIDCVar()

	if not GameTooltip:IsForbidden() and GameTooltip:IsShown() then
		local owner = GameTooltip:GetOwner()
		if owner == UIParent then
			if E:UnitExists('mouseover') then
				if E.Modern then
					if E:NotSecretUnit('mouseover') then
						GameTooltip:RefreshData()
					end
				else
					GameTooltip:SetUnit('mouseover')
				end
			end
		else
			local parent = owner and owner:GetParent()
			if parent then
				if parent.slotIndex then
					AB.SpellButtonOnEnter(parent, nil, GameTooltip)
				elseif parent == _G.SpellBookSpellIconsFrame then
					AB.SpellButtonOnEnter(owner, nil, GameTooltip)
				end
			end
		end
	elseif E.SpellBookTooltip:IsShown() then
		AB:UpdateSpellBookTooltip()
	end
end

function TT:ShowAuraInfo(tt, source, spellID, aura)
	local mountID, mountText = E:NotSecretValue(spellID) and E.MountIDs[spellID]
	if mountID then
		local sourceText = E.MountText[mountID]
		mountText = sourceText and gsub(sourceText, blanchyFix, '|n')

		if mountText then
			tt:AddLine(' ')
			tt:AddLine(mountText, 1, 1, 1)
		end
	end

	if TT:IsModKeyDown() then
		if mountText then
			tt:AddLine(' ')
		end

		if aura and aura.unitClassFilename then
			local color = E:ClassColor(aura.unitClassFilename) or PRIEST_COLOR
			tt:AddDoubleLine(format(IDNumber, _G.ID, spellID), color:WrapTextInColorCode(aura.unitName or UNKNOWN))
		elseif source and E:NotSecretValue(source) then
			local _, className = UnitClass(source)
			local color = E:ClassColor(className) or PRIEST_COLOR
			tt:AddDoubleLine(format(IDNumber, _G.ID, spellID), color:WrapTextInColorCode(UnitName(source) or UNKNOWN))
		else
			tt:AddLine(format(IDNumber, _G.ID, spellID))
		end
	end

	tt:Show()
end

function TT:SetUnitAuraByAuraInstanceID(tt, unit, auraInstanceID)
	if not tt or tt:IsForbidden() or tt:NumLines() < 1 then return end

	local unitAuraInfo = AuraInfo[unit]
	local aura = unitAuraInfo and unitAuraInfo[auraInstanceID]
	if not aura then return end

	TT:ShowAuraInfo(tt, aura.sourceUnit, aura.spellId, aura)
end

function TT:SetUnitAura(tt, unit, index, filter)
	if not tt or tt:IsForbidden() or tt:NumLines() < 1 then return end

	local name, _, _, _, _, _, source, _, _, spellID = E:GetAuraData(unit, index, filter)
	if not name then return end

	TT:ShowAuraInfo(tt, source, spellID)
end

function TT:GameTooltip_OnTooltipSetSpell(data)
	if (self ~= GameTooltip and self ~= E.SpellBookTooltip) or self:IsForbidden() or not TT:IsModKeyDown() then return end

	local spellID, _
	if E.Modern then
		if data and data.type then
			if data.type == TooltipDataType.Spell then
				spellID = data.id
			elseif data.type == TooltipDataType.Macro then
				local info = self:GetTooltipData()
				local line = info and info.lines[1]
				spellID = line and line.tooltipID
			end
		end
	else
		_, spellID = self:GetSpell()
	end

	if spellID then
		self:AddLine(format(IDNumber, _G.ID, spellID))
		self:Show()
	end
end

function TT:SetItemRef(link)
	if IsModifierKeyDown() or not (link and strfind(link, '^spell:')) then return end

	_G.ItemRefTooltip:AddLine(format(IDNumber, _G.ID, strmatch(link, ':(%d+)')))
	_G.ItemRefTooltip:Show()
end

function TT:SetToyByItemID(tt, id)
	if tt:IsForbidden() then return end
	if id and TT:IsModKeyDown() then
		tt:AddLine(' ')
		tt:AddLine(format(IDNumber, _G.ID, id))
		tt:Show()
	end
end

function TT:SetCurrencyToken(tt, index)
	if tt:IsForbidden() or not TT:IsModKeyDown() then return end

	local link = index and C_CurrencyInfo_GetCurrencyListLink(index)
	local id = E:GetCurrencyIDFromLink(link)
	if not id then return end

	tt:AddLine(' ')
	tt:AddLine(format(IDNumber, _G.ID, id))
	tt:Show()
end

function TT:SetCurrencyByID(tt, id)
	if tt:IsForbidden() then return end

	if id and TT:IsModKeyDown() then
		tt:AddLine(' ')
		tt:AddLine(format(IDNumber, _G.ID, id))
		tt:Show()
	end
end

function TT:AddBattlePetID()
	local tt = _G.BattlePetTooltip
	if not tt or not tt.speciesID or not TT:IsModKeyDown() then return end

	tt:AddLine(' ')
	tt:AddLine(format(IDNumber, _G.ID, tt.speciesID))
	tt:Show()
end

function TT:AddQuestID(frame)
	if GameTooltip:IsForbidden() then return end

	local questID = TT:IsModKeyDown() and (frame.questLogIndex and C_QuestLog_GetQuestIDForLogIndex(frame.questLogIndex) or frame.questID)
	if not questID then return end

	GameTooltip:AddLine(format(IDNumber, _G.ID, questID))

	if GameTooltip.ItemTooltip:IsShown() then
		GameTooltip:AddLine(' ')
	end

	GameTooltip:Show()
end

function TT:SetBackpackToken(tt, id)
	if tt:IsForbidden() then return end
	if id and TT:IsModKeyDown() then
		local info = C_CurrencyInfo_GetBackpackCurrencyInfo(id)
		if info and info.currencyTypesID then
			tt:AddLine(format(IDNumber, _G.ID, info.currencyTypesID))
			tt:Show()
		end
	end
end

function TT:SetStatusBarFont()
	local statusText = GameTooltipStatusBar.Text
	if not statusText then return end

	statusText:FontTemplate(TT.db.healthBar.font, TT.db.healthBar.fontSize, TT.db.healthBar.fontOutline)
end

function TT:SetTooltipFonts()
	local font, fontSize, fontOutline = TT.db.font, TT.db.textFontSize, TT.db.fontOutline
	_G.GameTooltipText:FontTemplate(font, fontSize, fontOutline)

	if GameTooltip.hasMoney then
		for i = 1, GameTooltip.numMoneyFrames do
			_G['GameTooltipMoneyFrame'..i..'PrefixText']:FontTemplate(font, fontSize, fontOutline)
			_G['GameTooltipMoneyFrame'..i..'SuffixText']:FontTemplate(font, fontSize, fontOutline)
			_G['GameTooltipMoneyFrame'..i..'GoldButtonText']:FontTemplate(font, fontSize, fontOutline)
			_G['GameTooltipMoneyFrame'..i..'SilverButtonText']:FontTemplate(font, fontSize, fontOutline)
			_G['GameTooltipMoneyFrame'..i..'CopperButtonText']:FontTemplate(font, fontSize, fontOutline)
		end
	end

	DT:UpdateTooltipFonts()

	-- Header has its own font settings
	_G.GameTooltipHeaderText:FontTemplate(TT.db.headerFont, TT.db.headerFontSize, TT.db.headerFontOutline)

	-- Comparison Tooltips has its own size setting
	local smallSize = TT.db.smallTextFontSize
	_G.GameTooltipTextSmall:FontTemplate(font, smallSize, fontOutline)

	for _, tt in ipairs(GameTooltip.shoppingTooltips) do
		for _, region in next, { tt:GetRegions() } do
			if region:IsObjectType('FontString') then
				region:FontTemplate(font, smallSize, fontOutline)
			end
		end
	end
end

function TT:GameTooltip_Hide()
	if GameTooltip:IsForbidden() then return end

	if GameTooltipStatusBar:IsShown() then
		GameTooltipStatusBar:Hide()
	end
end

function TT:WorldCursorTooltipUpdate(_, state)
	if GameTooltip:IsForbidden() or TT.db.cursorAnchor then return end

	-- recall this, something called Show and stopped it (now with refade option)
	-- cursor anchor is always hidden right away regardless
	if state == 0 then
		if TT.db.fadeOut then
			GameTooltip:FadeOut()
		else
			GameTooltip:Hide()
		end
	end
end

function TT:AddMoneyInfo(lineData)
	if self:IsForbidden() or self.isShopping or (lineData.type ~= LINETYPE_SELLPRICE) or not TT.db.moneyLines then return end

	if TT.db.moneyHide then return true end

	local price = lineData.price
	if not price then return end

	local r, g, b = HIGHLIGHT_FONT_COLOR:GetRGB()
	local maxPrice = lineData.maxPrice
	if maxPrice and maxPrice >= 1 then
		self:AddLine(format('%s', _G.SELL_PRICE), r, g, b)
		self:AddLine(format('    %s: %s', _G.MINIMUM, GetCoinTextureString(price)), r, g, b)
		self:AddLine(format('    %s: %s', _G.MAXIMUM, GetCoinTextureString(maxPrice)), r, g, b)
	else
		self:AddLine(format('%s: %s', _G.SELL_PRICE, GetCoinTextureString(price)), r, g, b)
	end

	return true
end

function TT:Initialize()
	if not E.private.tooltip.enable then return end
	TT.Initialized = true

	local statusText = GameTooltipStatusBar:CreateFontString(nil, 'OVERLAY')
	statusText:Point('CENTER', GameTooltipStatusBar)

	GameTooltipStatusBar.Text = statusText
	GameTooltipStatusBar:Height(TT.db.healthBar.height)
	GameTooltipStatusBar:SetScript('OnValueChanged', nil) -- keeps the health bar from flickering

	TT:SetTooltipFonts()
	TT:SetStatusBarFont()

	local TooltipAnchor = CreateFrame('Frame', 'ElvUI_TooltipAnchor', E.UIParent)
	if TooltipAnchor then
		TooltipAnchor:Point('BOTTOMRIGHT', _G.RightChatToggleButton, 'BOTTOMRIGHT')
		TooltipAnchor:Size(130, 20)
		TooltipAnchor:OffsetFrameLevel(400)

		E:CreateMover(TooltipAnchor, 'TooltipMover', L["Tooltip"], nil, nil, nil, nil, nil, 'tooltip')
	end

	TT:UpdateAuraSpellIDCVar()
	TT:RegisterEvent('MODIFIER_STATE_CHANGED')
	TT:RegisterEvent('PLAYER_ENTERING_WORLD')

	TT:SecureHook('SetItemRef')
	TT:SecureHook('GameTooltip_SetDefaultAnchor')
	TT:SecureHook('EmbeddedItemTooltip_SetItemByID', 'EmbeddedItemTooltip_ID')
	TT:SecureHook('EmbeddedItemTooltip_SetCurrencyByID', 'EmbeddedItemTooltip_ID')
	TT:SecureHook('EmbeddedItemTooltip_SetItemByQuestReward', 'EmbeddedItemTooltip_QuestReward')
	TT:SecureHookScript(GameTooltip, 'OnTooltipCleared', 'GameTooltip_OnTooltipCleared')

	if AddTooltipPostCall and not (E.TBC or E.Wrath or E.Mists) then -- exists but doesnt work atm on Cata
		AddTooltipPostCall(TooltipDataType.Spell, TT.GameTooltip_OnTooltipSetSpell)
		AddTooltipPostCall(TooltipDataType.Macro, TT.GameTooltip_OnTooltipSetSpell)
		AddTooltipPostCall(TooltipDataType.Item, TT.GameTooltip_OnTooltipSetItem)
		AddTooltipPostCall(TooltipDataType.Unit, TT.GameTooltip_OnTooltipSetUnit)

		if E.Modern then -- MoneyFrame will error otherwise
			AddLinePreCall(LINETYPE_SELLPRICE, TT.AddMoneyInfo)
		end

		TT:SecureHook(GameTooltip, 'Hide', 'GameTooltip_Hide') -- dont use OnHide use Hide directly
	else
		TT:SecureHookScript(GameTooltip, 'OnTooltipSetSpell', TT.GameTooltip_OnTooltipSetSpell)
		TT:SecureHookScript(GameTooltip, 'OnTooltipSetItem', TT.GameTooltip_OnTooltipSetItem)
		TT:SecureHookScript(GameTooltip, 'OnTooltipSetUnit', TT.GameTooltip_OnTooltipSetUnit)
		TT:SecureHookScript(E.SpellBookTooltip, 'OnTooltipSetSpell', TT.GameTooltip_OnTooltipSetSpell)
	end

	if E.Retail or E.Mists then
		TT:SecureHook('BattlePetToolTip_Show', 'AddBattlePetID')
	end

	if E.Modern then
		TT:RegisterEvent('WORLD_CURSOR_TOOLTIP_UPDATE', 'WorldCursorTooltipUpdate')

		TT:SecureHook('EmbeddedItemTooltip_SetSpellWithTextureByID', 'EmbeddedItemTooltip_ID')
		TT:SecureHook('EmbeddedItemTooltip_SetSpellByQuestReward', 'EmbeddedItemTooltip_QuestReward')
		TT:SecureHook(GameTooltipStatusBar, 'UpdateUnitHealth', 'GameTooltipStatusBar_UpdateUnitHealth')

		TT:SecureHook(GameTooltip, 'SetCurrencyByID')
		TT:SecureHook(GameTooltip, 'SetToyByItemID')
		TT:SecureHook(GameTooltip, 'SetCurrencyToken')
		TT:SecureHook(GameTooltip, 'SetBackpackToken')
		TT:SecureHook('QuestMapLogTitleButton_OnEnter', 'AddQuestID')
		TT:SecureHook('TaskPOI_OnEnter', 'AddQuestID')
	else
		TT:SecureHook(GameTooltip, 'SetUnitAura')
		TT:SecureHook(GameTooltip, 'SetUnitBuff', 'SetUnitAura')
		TT:SecureHook(GameTooltip, 'SetUnitDebuff', 'SetUnitAura')

		if GameTooltip.SetUnitBuffByAuraInstanceID then -- not yet on Era or Mists
			TT:SecureHook(GameTooltip, 'SetUnitBuffByAuraInstanceID', 'SetUnitAuraByAuraInstanceID')
			TT:SecureHook(GameTooltip, 'SetUnitDebuffByAuraInstanceID', 'SetUnitAuraByAuraInstanceID')
		end

		TT:SecureHookScript(GameTooltipStatusBar, 'OnValueChanged', 'GameTooltipStatusBar_OnValueChanged')
	end
end

E:RegisterModule(TT:GetName())
