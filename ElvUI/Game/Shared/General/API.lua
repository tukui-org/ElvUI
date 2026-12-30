------------------------------------------------------------------------
-- Collection of functions that can be used in multiple places
------------------------------------------------------------------------
local E, L, V, P, G = unpack(ElvUI)
local TT = E:GetModule('Tooltip')
local ElvUF = E.oUF

local _G = _G
local setmetatable = setmetatable
local hooksecurefunc = hooksecurefunc
local wipe, max, next, date, time = wipe, max, next, date, time
local type, pairs, unpack, strmatch = type, pairs, unpack, strmatch
local pcall, strlen, tonumber, format = pcall, strlen, tonumber, format

local CreateFrame = CreateFrame
local GetBattlefieldArenaFaction = GetBattlefieldArenaFaction
local GetGameTime = GetGameTime
local GetNumGroupMembers = GetNumGroupMembers
local GetNumSubgroupMembers = GetNumSubgroupMembers
local GetPartyAssignment = GetPartyAssignment
local GetServerTime = GetServerTime
local GetSpecializationInfoByID = GetSpecializationInfoByID
local GetSpecializationInfoForSpecID = GetSpecializationInfoForSpecID
local HideUIPanel = HideUIPanel
local InCombatLockdown = InCombatLockdown
local IsInGroup = IsInGroup
local IsInInstance = IsInInstance
local IsInRaid = IsInRaid
local IsLevelAtEffectiveMaxLevel = IsLevelAtEffectiveMaxLevel
local IsRestrictedAccount = IsRestrictedAccount
local IsTrialAccount = IsTrialAccount
local IsVeteranTrialAccount = IsVeteranTrialAccount
local IsWargame = IsWargame
local IsXPUserDisabled = IsXPUserDisabled
local RequestBattlefieldScoreData = RequestBattlefieldScoreData
local ToggleFrame = ToggleFrame
local UIParent = UIParent
local UnitHasPowerType = UnitHasPowerType
local UnitClassification = UnitClassification
local UnitFactionGroup = UnitFactionGroup
local UnitGroupRolesAssigned = UnitGroupRolesAssigned
local UnitHasEffectivelyTankAura = UnitHasEffectivelyTankAura
local UnitHasVehicleUI = UnitHasVehicleUI
local UnitIsAFK = UnitIsAFK
local UnitIsDND = UnitIsDND
local UnitIsMercenary = UnitIsMercenary
local UnitIsPlayer = UnitIsPlayer
local UnitSex = UnitSex
local UnitThreatSituation = UnitThreatSituation
local UnitSelectionType = UnitSelectionType
local UnitNameUnmodified = UnitNameUnmodified

local WorldFrame = WorldFrame
local GetWatchedFactionInfo = GetWatchedFactionInfo
local GetWatchedFactionData = C_Reputation.GetWatchedFactionData

local IsPlayerAtEffectiveMaxLevel = IsPlayerAtEffectiveMaxLevel
local UnregisterInternalEvent = GameEvent and GameEvent.UnregisterInternalEvent
local GameRulesUtil_IsPlayerAtEffectiveMaxLevel = GameRulesUtil and GameRulesUtil.IsPlayerAtEffectiveMaxLevel
local GameRulesUtil_GetEffectiveMaxLevelForPlayer = GameRulesUtil and GameRulesUtil.GetEffectiveMaxLevelForPlayer
local GetAddOnRestrictionState = C_RestrictedActions and C_RestrictedActions.GetAddOnRestrictionState
local CreateDuration = C_DurationUtil.CreateDuration
local CreateCurve = C_CurveUtil.CreateCurve
local CreateColorCurve = C_CurveUtil.CreateColorCurve
local GetColorDataForItemQuality = ColorManager and ColorManager.GetColorDataForItemQuality
local GetAuraDataByIndex = C_UnitAuras.GetAuraDataByIndex

local GetTrackedHouseGuid = C_Housing and C_Housing.GetTrackedHouseGuid
local GetCurrentHouseLevelFavor = C_Housing and C_Housing.GetCurrentHouseLevelFavor
local GetHouseLevelFavorForLevel = C_Housing and C_Housing.GetHouseLevelFavorForLevel

local GetSpecialization = C_SpecializationInfo.GetSpecialization
local GetSpecializationInfo = C_SpecializationInfo.GetSpecializationInfo

local GetCVarBool = C_CVar.GetCVarBool
local IsAddOnLoaded = C_AddOns.IsAddOnLoaded
local OpenWorldMap = C_Map.OpenWorldMap
local GetClassInfo = C_CreatureInfo.GetClassInfo
local C_TooltipInfo_GetUnit = C_TooltipInfo and C_TooltipInfo.GetUnit
local C_TooltipInfo_GetHyperlink = C_TooltipInfo and C_TooltipInfo.GetHyperlink
local C_TooltipInfo_GetInventoryItem = C_TooltipInfo and C_TooltipInfo.GetInventoryItem
local C_MountJournal_GetMountIDs = C_MountJournal.GetMountIDs
local C_MountJournal_GetMountInfoByID = C_MountJournal.GetMountInfoByID
local C_MountJournal_GetMountInfoExtraByID = C_MountJournal.GetMountInfoExtraByID
local C_PetBattles_IsInBattle = C_PetBattles.IsInBattle
local C_PvP_IsRatedBattleground = C_PvP.IsRatedBattleground
local C_Spell_GetSpellCharges = C_Spell.GetSpellCharges
local C_Spell_GetSpellInfo = C_Spell.GetSpellInfo

local INPUT_TYPES = Enum.InputDeviceInterfaceType
local POWERTYPE_MANA = Enum.PowerType.Mana or 0
local AddOnRestrictionType = Enum.AddOnRestrictionType or {}
local LuaCurveTypeLinear = Enum.LuaCurveType and Enum.LuaCurveType.Linear
local LuaCurveTypeStep = Enum.LuaCurveType and Enum.LuaCurveType.Step
local SecretCapability = Enum.SecretCapability
local ERR_NOT_IN_COMBAT = ERR_NOT_IN_COMBAT
local FACTION_ALLIANCE = FACTION_ALLIANCE
local FACTION_HORDE = FACTION_HORDE
local PLAYER_FACTION_GROUP = PLAYER_FACTION_GROUP
local CLASS_SORT_ORDER = CLASS_SORT_ORDER

local GameMenuFrame = GameMenuFrame

-- GLOBALS: ElvDB

local DebuffColors = E.Libs.Dispel:GetDebuffTypeColor()
local DispelTypes = E.Libs.Dispel:GetMyDispelTypes()
local DispelIndexes = ElvUF.Enum.DispelType

E.MountIDs = {}
E.MountText = {}
E.GroupRoles = {}
E.GroupUnitsByRole = {
	TANK = {},
	HEALER = {},
	DAMAGER = {},
	NONE = {}
}

E.SpecInfoBySpecClass = {} -- ['Protection Warrior'] = specInfo (table)
E.SpecInfoBySpecID = {} -- [250] = specInfo (table)

E.ThreatPets = {
	[61146] = true,		-- Monk's Black Ox Statue
	[103822] = true,	-- Druid's Force of Nature Treants
	[95072] = true,		-- Shaman's Earth Elemental
	[61056] = true,		-- Primal Earth Elemental
}

E.SpecByClass = {
	DEATHKNIGHT	= { 250, 251, 252 },
	DEMONHUNTER	= { 577, 581, 1480 },
	DRUID		= { 102, 103, 104, 105 },
	EVOKER		= { 1467, 1468, 1473},
	HUNTER		= { 253, 254, 255 },
	MAGE		= { 62, 63, 64 },
	MONK		= { 268, 270, 269 },
	PALADIN		= { 65, 66, 70 },
	PRIEST		= { 256, 257, 258 },
	ROGUE		= { 259, 260, 261 },
	SHAMAN		= { 262, 263, 264 },
	WARLOCK		= { 265, 266, 267 },
	WARRIOR		= { 71, 72, 73 },
}

E.ClassName = { -- english locale
	DEATHKNIGHT	= 'Death Knight',
	DEMONHUNTER	= 'Demon Hunter',
	DRUID		= 'Druid',
	EVOKER		= 'Evoker',
	HUNTER		= 'Hunter',
	MAGE		= 'Mage',
	MONK		= 'Monk',
	PALADIN		= 'Paladin',
	PRIEST		= 'Priest',
	ROGUE		= 'Rogue',
	SHAMAN		= 'Shaman',
	WARLOCK		= 'Warlock',
	WARRIOR		= 'Warrior',
}

E.SpecName = { -- english locale
	-- Death Knight
	[250]	= 'Blood',
	[251]	= 'Frost',
	[252]	= 'Unholy',
	-- Demon Hunter
	[577]	= 'Havoc',
	[581]	= 'Vengeance',
	[1480]	= 'Devourer',
	-- Druids
	[102]	= 'Balance',
	[103]	= 'Feral',
	[104]	= 'Guardian',
	[105]	= 'Restoration',
	-- Evoker
	[1467]	= 'Devastation',
	[1468]	= 'Preservation',
	[1473]	= 'Augmentation',
	-- Hunter
	[253]	= 'Beast Mastery',
	[254]	= 'Marksmanship',
	[255]	= 'Survival',
	-- Mage
	[62]	= 'Arcane',
	[63]	= 'Fire',
	[64]	= 'Frost',
	-- Monk
	[268]	= 'Brewmaster',
	[270]	= 'Mistweaver',
	[269]	= 'Windwalker',
	-- Paladin
	[65]	= 'Holy',
	[66]	= 'Protection',
	[70]	= 'Retribution',
	-- Priest
	[256]	= 'Discipline',
	[257]	= 'Holy',
	[258]	= 'Shadow',
	-- Rogue
	[259]	= 'Assassination',
	[260]	= 'Combat',
	[261]	= 'Subtlety',
	-- Shaman
	[262]	= 'Elemental',
	[263]	= 'Enhancement',
	[264]	= 'Restoration',
	-- Walock
	[265]	= 'Affliction',
	[266]	= 'Demonology',
	[267]	= 'Destruction',
	-- Warrior
	[71]	= 'Arms',
	[72]	= 'Fury',
	[73]	= 'Protection',
}

E.ManaType = { powerName = 'MANA', powerType = 0 }
E.AltPowerInfo = _G.ALT_POWER_BAR_PAIR_DISPLAY_INFO and E:CopyTable({}, _G.ALT_POWER_BAR_PAIR_DISPLAY_INFO) or {
	DRUID = { [8] = E:CopyTable({}, E.ManaType) },		-- LunarPower
	SHAMAN = { [11] = E:CopyTable({}, E.ManaType) },	-- Maelstrom
	PRIEST = { [13] = E:CopyTable({}, E.ManaType) }		-- Insanity
}

E.AltManaTypes = {
	Rage = 1,
	Energy = 3,
	LunarPower = (E.Retail or E.Mists) and 8 or nil,
	Maelstrom = E.Retail and 11 or nil,
	Insanity = E.Retail and 13 or nil
}

do	-- credit: oUF/private.lua
	local selectionTypes = {[0]=0,[1]=1,[2]=2,[3]=3,[4]=4,[5]=5,[6]=6,[7]=7,[8]=8,[9]=9,[13]=13}
	-- 10 and 11 are unavailable to players, 12 is inconsistent due to bugs and its reliance on cvars

	function E:UnitSelectionType(unit, considerHostile)
		if considerHostile and UnitThreatSituation('player', unit) then
			return 0
		elseif E.Modern then
			return selectionTypes[UnitSelectionType(unit, true)]
		end
	end
end

-- the secure header is different on retail because of evokers
-- if both are registered on non-retail, it will fire on down and up
function E:RegisterClicks(frame)
	frame:RegisterForClicks('AnyDown', 'AnyUp')
end

function E:GetCurrencyIDFromLink(link)
	return link and tonumber(strmatch(link, 'currency:(%d+)'))
end

function E:GetDateTime(localTime, unix)
	if not localTime then -- try to properly handle realm time
		local dateTable = date('*t', GetServerTime())

		local hours, minutes = GetGameTime() -- realm time since it doesnt match ServerTimeLocal
		dateTable.hour = hours
		dateTable.min = minutes

		if unix then
			return time(dateTable)
		else
			return dateTable
		end
	elseif unix then
		return GetServerTime()
	else
		return date('*t', GetServerTime())
	end
end

function E:ClassColor(classToken, usePriestColor)
	if not classToken then return end

	local custom = _G.CUSTOM_CLASS_COLORS and _G.CUSTOM_CLASS_COLORS[classToken]
	if custom then -- make sure the custom table is using ColorMixin
		E:VerifyColorTable(custom, true)
	end

	local color = custom or _G.RAID_CLASS_COLORS[classToken]
	if type(color) ~= 'table' then return end

	if not color.colorStr then
		color.colorStr = E:RGBToHex(color.r, color.g, color.b, 'ff')
	elseif strlen(color.colorStr) == 6 then
		color.colorStr = 'ff'..color.colorStr
	end

	if (usePriestColor and classToken == 'PRIEST') and (tonumber(color.colorStr, 16) > tonumber(E.PriestColors.colorStr, 16)) then
		return E.PriestColors
	else
		return color
	end
end

function E:GetQualityColor(quality)
	if GetColorDataForItemQuality then
		return GetColorDataForItemQuality(quality)
	else
		return _G.ITEM_QUALITY_COLORS[quality]
	end
end

function E:GetItemQualityColor(quality)
	if quality == -1 then
		return 0, 0, 0
	end

	local color = quality and E:GetQualityColor(quality)
	if color then
		return color.r, color.g, color.b
	else
		return unpack(E.media.bordercolor)
	end
end

function E:InverseClassColor(class, usePriestColor, forceCap)
	local color = E:CopyTable({}, E:ClassColor(class, usePriestColor))
	local capColor = class == 'PRIEST' or forceCap

	color.r = capColor and max(1-color.r,0.35) or (1-color.r)
	color.g = capColor and max(1-color.g,0.35) or (1-color.g)
	color.b = capColor and max(1-color.b,0.35) or (1-color.b)
	color.colorStr = E:RGBToHex(color.r, color.g, color.b, 'ff')

	return color
end

do
	local classByID, namesByID = {}, {}
	local classByFile, namesByFile = {}, {}
	local classExists = {} -- use this to verify the class is on the client

	for index, name in next, CLASS_SORT_ORDER do
		classExists[name] = index
	end

	for index = 1, 13 do -- really blizzard, whats up with this?
		local info = GetClassInfo(index) -- SHAMAN is 6 but 7 on anniversary; 14 is Adventurer on Retail
		local classFile = info and info.classFile
		if classExists[classFile] then
			local classID, className = info.classID, info.className
			classByID[classID] = info
			namesByID[classID] = className
			classByFile[classFile] = info
			namesByFile[classFile] = className
		end
	end

	E.ClassInfoByID = classByID
	E.ClassNamesByID = namesByID
	E.ClassInfoByFile = classByFile
	E.ClassNamesByFile = namesByFile

	E.numClasses = #CLASS_SORT_ORDER

	function E:GetClassInfo(value) -- classFile or classID
		return classByFile[value] or classByID[value]
	end
end

do -- other non-english locales require this
	E.UnlocalizedClasses = {}

	local classMale = _G.LOCALIZED_CLASS_NAMES_MALE
	local classFemale = _G.LOCALIZED_CLASS_NAMES_FEMALE

	for k, v in pairs(classMale) do E.UnlocalizedClasses[v] = k end
	for k, v in pairs(classFemale) do E.UnlocalizedClasses[v] = k end

	function E:UnlocalizedClassName(className)
		return E.UnlocalizedClasses[className]
	end

	function E:LocalizedClassName(className, unit)
		local unitSex = UnitSex(unit)
		local gender = (type(unit) == 'number' and unit) or (not unit and E.mygender) or (E:NotSecretValue(unitSex) and unitSex)
		return (gender == 3 and classFemale[className]) or classMale[className]
	end
end

function E:GetUnitSpecInfo(unit)
	if not UnitIsPlayer(unit) then return end

	E.ScanTooltip:SetOwner(WorldFrame, 'ANCHOR_NONE')
	E.ScanTooltip:SetUnit(unit)

	local _, specLine = TT:GetLevelLine(E.ScanTooltip, 1, true)

	local specText = specLine and specLine.leftText
	if specText then
		return E.SpecInfoBySpecClass[specText]
	end
end

function E:GetUnitNameFull(unit) -- same format as E.mynameFull
	local first, last = UnitNameUnmodified(unit)
	if not first then return end

	return format((E.Forever and last) and '%s %s' or '%s', first, last)
end

function E:PopulateSpecInfo()
	wipe(E.SpecInfoBySpecID)
	wipe(E.SpecInfoBySpecClass)

	for classFile, specID in next, E.SpecByClass do
		local info = E.ClassInfoByFile[classFile]
		if info then -- exclude evoker on mists
			local classMale, classFemale = E:LocalizedClassName(classFile, 2), E:LocalizedClassName(classFile, 3)
			for index, id in next, specID do
				local data = {
					id = id,
					index = index,
					classFile = classFile,
					className = info.className,
					classMale = classMale,
					classFemale = classFemale,
					englishName = E.SpecName[id]
				}

				E.SpecInfoBySpecID[id] = data

				for x = 3, 1, -1 do
					local _, name, desc, icon, role = GetSpecializationInfoForSpecID(id, x)
					if name then
						if x == 1 then -- SpecInfoBySpecID
							data.name = name
							data.desc = desc
							data.icon = icon
							data.role = role

							local specClass = name..' '..info.className
							E.SpecInfoBySpecClass[specClass] = data
						else
							local copy = E:CopyTable({}, data)
							copy.name = name
							copy.desc = desc
							copy.icon = icon
							copy.role = role

							local localized = (x == 3 and classFemale) or classMale
							copy.className = localized

							if localized then
								local specClassLocalized = name..' '..localized
								E.SpecInfoBySpecClass[specClassLocalized] = copy
							end
						end
					end
				end

				-- fallback for mop
				local _, name, desc, icon, role = GetSpecializationInfoByID(id)
				if name then
					local specClass = name..' '..info.className
					if not E.SpecInfoBySpecClass[specClass] then
						data.name = name
						data.desc = desc
						data.icon = icon
						data.role = role

						E.SpecInfoBySpecClass[specClass] = data
					end
				end
			end
		end
	end
end

do
	local essenceTextureID = 2975691
	function E:ScanTooltipTextures()
		local tt = E.ScanTooltip

		if not tt.gems then
			tt.gems = {}
		else
			wipe(tt.gems)
		end

		if not tt.essences then
			tt.essences = {}
		else
			for _, essences in pairs(tt.essences) do
				wipe(essences)
			end
		end

		local step = 1
		for i = 1, 10 do
			local tex = _G['ElvUI_ScanTooltipTexture'..i]
			local texture = tex and tex:IsShown() and tex:GetTexture()
			if texture then
				if texture == essenceTextureID then
					local selected = (tt.gems[i-1] ~= essenceTextureID and tt.gems[i-1]) or nil
					if not tt.essences[step] then tt.essences[step] = {} end

					tt.essences[step][1] = selected			--essence texture if selected or nil
					tt.essences[step][2] = tex:GetAtlas()	--atlas place 'tooltip-heartofazerothessence-major' or 'tooltip-heartofazerothessence-minor'
					tt.essences[step][3] = texture			--border texture placed by the atlas
					--`CollectEssenceInfo` will add 4 (hex quality color) and 5 (essence name)

					step = step + 1

					if selected then
						tt.gems[i-1] = nil
					end
				else
					tt.gems[i] = texture
				end
			end
		end

		return tt.gems, tt.essences
	end
end

do
	function E:GetSpellInfo(spellID)
		local info = spellID and C_Spell_GetSpellInfo(spellID)
		if not info then return end

		return info.name, nil, info.iconID, info.castTime, info.minRange, info.maxRange, info.spellID, info.originalIconID
	end

	function E:GetSpellCharges(spellID)
		local info = spellID and C_Spell_GetSpellCharges(spellID)
		if not info then return end

		return info.currentCharges, info.maxCharges, info.cooldownStartTime, info.cooldownDuration, info.chargeModRate
	end

	local GetSpellCooldown = GetSpellCooldown
	local C_Spell_GetSpellCooldown = C_Spell.GetSpellCooldown
	function E:GetSpellCooldown(spellID)
		if not spellID then return end

		if GetSpellCooldown then
			return GetSpellCooldown(spellID)
		else
			local info = C_Spell_GetSpellCooldown(spellID)
			if info then
				return info.startTime, info.duration, info.isEnabled, info.modRate
			end
		end
	end
end

do
	function E:GetAuraData(unitToken, index, filter)
		local data = GetAuraDataByIndex(unitToken, index, filter)
		if not data then return end

		return ElvUF:UnpackAuraData(data)
	end

	local function FindAura(key, value, unit, index, filter, ...)
		local name, _, _, _, _, _, _, _, _, spellID = ...

		local spell = (E:NotSecretValue(spellID) and E:NotSecretValue(name) and name) or nil
		if not spell then
			return
		elseif key == 'name' and value == name then
			return ...
		elseif key == 'spellID' and value == spellID then
			return ...
		else
			index = index + 1
			return FindAura(key, value, unit, index, filter, E:GetAuraData(unit, index, filter))
		end
	end

	function E:GetAuraByID(unit, spellID, filter)
		return FindAura('spellID', spellID, unit, 1, filter, E:GetAuraData(unit, 1, filter))
	end

	function E:GetAuraByName(unit, name, filter)
		return FindAura('name', name, unit, 1, filter, E:GetAuraData(unit, 1, filter))
	end
end

function E:GetThreatStatusColor(status, nothreat)
	local color = ElvUF.colors.threat[status]
	if color then
		return color.r, color.g, color.b, color.a or 1
	elseif nothreat then
		if status == -1 then -- how or why?
			return 1, 1, 1, 1
		else
			return .7, .7, .7, 1
		end
	end
end

function E:GetPlayerRole()
	local role = E.allowRoles and UnitGroupRolesAssigned('player') or 'NONE'
	return E:NotSecretValue(role) and (role ~= 'NONE' and role) or E.myspecRole or 'NONE'
end

function E:CheckRole()
	E.myspec = GetSpecialization()

	if E.myspec then
		E.myspecID, E.myspecName, E.myspecDesc, E.myspecIcon, E.myspecRole = GetSpecializationInfo(E.myspec)
	end

	E.myrole = E:GetPlayerRole()
end

function E:CreateCurve(which)
	local curve = CreateCurve()
	curve:SetType(which)

	return curve
end

function E:CreateColorCurve(which)
	local curve = CreateColorCurve()
	curve:SetType(which)

	return curve
end

-- The curve clamps above limit - set a limit which cannot be reached
function E:CurveMultiplier(mult, limit, curve)
	if not SecretCapability then return end -- Nil before 12.2

	if curve then
		curve:ClearPoints()
	else
		curve = E:CreateCurve(LuaCurveTypeLinear)
	end

	curve:AddPoint(0, 0)
	curve:AddPoint(limit, limit * mult)

	return curve
end

do
	local RED = { r = 1, g = 0.3, b = 0.3, a = 1 }
	local YELLOW = { r = 1, g = 1, b = 0.3, a = 1 }
	local GREEN = { r = 0.3, g = 1, b = 0, a = 1 }
	function E:UpdateCurves() -- this is for the standard curves
		if not E.Modern then return end -- it does not include all the curves

		local color = E.Curves.Color
		if color then
			local default = color.Default
			if not default then
				default = E:CreateColorCurve(LuaCurveTypeLinear)
				default:AddPoint(0.2, RED)
				default:AddPoint(0.6, YELLOW)
				default:AddPoint(0.8, GREEN)

				color.Default = default
			end
		end

		local duration = E.Curves.Duration
		if not duration then
			duration = CreateDuration()

			E.Curves.Duration = duration
		end

		local float = E.Curves.Float
		if float then
			if not float.Percent then
				local percent = E:CreateCurve(LuaCurveTypeStep)

				for i = 0, 99 do
					percent:AddPoint(i * 0.01, i)
				end

				percent:AddPoint(1, 0)

				float.Percent = percent
			end

			if not float.Alpha then
				local alpha = E:CreateCurve(LuaCurveTypeStep)
				alpha:AddPoint(0, 0)
				alpha:AddPoint(0.001, 1)

				float.Alpha = alpha
			end

			if not float.Desaturate then
				local desaturate = E:CreateCurve(LuaCurveTypeStep)
				desaturate:AddPoint(0, 0)
				desaturate:AddPoint(0.001, 1)

				float.Desaturate = desaturate
			end
		end
	end
end

function E:UpdateAuraCurve(which, data)
	if not data then return end

	local hl = which == 'highlight'
	local colors = (hl and ElvUF.colors.DebuffHighlight) or ElvUF.colors.dispel
	for key, index in next, DispelIndexes do
		if hl then
			local color = colors[key]
			if color then
				data:AddPoint(index, color)
			end
		else
			data:AddPoint(index, (which == 'debuffs' or key ~= 'None') and colors[key] or E.media.bordercolor)
		end
	end
end

do
	local fallback = { r = 0, g = 0, b = 0, a = 0 }
	function E:UpdateDispelCurves()
		local curves = E.Curves.Color.Dispel
		if not curves then
			curves = E:CreateColorCurve(LuaCurveTypeStep)

			E.Curves.Color.Dispel = curves
		else -- empty the list
			curves:ClearPoints()
		end

		local colors = ElvUF.colors.dispel
		for key, index in next, DispelIndexes do
			curves:AddPoint(index, E:IsDispellableByMe(key) and colors[key] or fallback)
		end
	end
end

function E:UpdateAuraCurves()
	if not E.Modern then return end

	local curves = E.Curves.Color.Auras
	for which, data in next, curves do
		if not data then
			data = E:CreateColorCurve(LuaCurveTypeStep)

			curves[which] = data
		else -- empty the list
			data:ClearPoints()
		end

		E:UpdateAuraCurve(which, data)

		if which == 'highlight' then
			E.AuraHighlight.customDispelColorCurve = data
		end
	end
end

function E:IsDispellableByMe(debuffType)
	return DispelTypes[debuffType]
end

function E:UpdateDispelColor(debuffType, r, g, b, a)
	local color = DebuffColors[debuffType]
	if color then
		color:SetRGBA(r, g, b, a)
	end

	local db = E.db.general.debuffColors[debuffType]
	if db then
		db.r, db.g, db.b, db.a = r, g, b, a
	end
end

function E:UpdateDispelColors()
	local colors = E.db.general.debuffColors
	for debuffType, db in next, colors do
		local color = DebuffColors[debuffType]
		if color then
			E:UpdateClassColor(db)

			color:SetRGBA(db.r, db.g, db.b, db.a)

			if E.Modern then
				E.AuraDispel.customDispelColorMap[debuffType] = color
			end
		end
	end
end

do
	local callbacks = {}
	function E:CustomClassColorUpdate()
		for func in next, callbacks do
			func()
		end
	end

	function E:CustomClassColorRegister(func)
		callbacks[func] = true
	end

	function E:CustomClassColorUnregister(func)
		callbacks[func] = nil
	end

	function E:CustomClassColorNotify()
		local changed = E:UpdateCustomClassColors()
		if changed then
			E:CustomClassColorUpdate()
		end
	end

	function E:CustomClassColorClassToken(className)
		return E:UnlocalizedClassName(className)
	end

	local meta = {
		__index = {
			RegisterCallback = E.CustomClassColorRegister,
			UnregisterCallback = E.CustomClassColorUnregister,
			NotifyChanges = E.CustomClassColorNotify,
			GetClassToken = E.CustomClassColorClassToken
		}
	}

	function E:SetupCustomClassColors()
		local object = E:CopyTable({}, _G.RAID_CLASS_COLORS)

		_G.CUSTOM_CLASS_COLORS = setmetatable(object, meta)

		return object
	end

	function E:UpdateCustomClassColor(classTag, r, g, b)
		local colors = _G.CUSTOM_CLASS_COLORS
		local color = colors and colors[classTag]
		if color then
			color.r, color.g, color.b = r, g, b
			color.colorStr = E:RGBToHex(r, g, b, 'ff')
		end

		if classTag == E.myclass then
			E.myClassColor = E:ClassColor(E.myclass, true)
		end

		local db = E.db.general.classColors[classTag]
		if db then
			db.r, db.g, db.b = r, g, b
		end

		E:CustomClassColorNotify()
	end

	function E:UpdateCustomClassColors()
		if not E.private.general.classColors then return end

		local custom = _G.CUSTOM_CLASS_COLORS or E:SetupCustomClassColors()
		local colors, changed = E.db.general.classColors

		for classTag, db in next, colors do
			local color, r, g, b = custom[classTag], db.r, db.g, db.b
			if color and (color.r ~= r or color.g ~= g or color.b ~= b) then
				color.r, color.g, color.b = r, g, b
				color.colorStr = E:RGBToHex(r, g, b, 'ff')

				if classTag == E.myclass then
					E.myClassColor = E:ClassColor(E.myclass, true)
				end

				changed = true
			end
		end

		return changed
	end
end

do
	local Masque = E.Libs.Masque
	local MasqueGroupState = {}
	local MasqueGroupToTableElement = {
		['ActionBars'] = {'actionbar', 'actionbars'},
		['Pet Bar'] = {'actionbar', 'petBar'},
		['Stance Bar'] = {'actionbar', 'stanceBar'},
		['Buffs'] = {'auras', 'buffs'},
		['Debuffs'] = {'auras', 'debuffs'},
	}

	function E:MasqueCallback(Group, _, _, _, _, Disabled)
		if not E.private then return end
		local element = MasqueGroupToTableElement[Group]
		if element then
			if Disabled then
				if E.private[element[1]].masque[element[2]] and MasqueGroupState[Group] == 'enabled' then
					E.private[element[1]].masque[element[2]] = false
					E:StaticPopup_Show('CONFIG_RL')
				end
				MasqueGroupState[Group] = 'disabled'
			else
				MasqueGroupState[Group] = 'enabled'
			end
		end
	end

	if Masque then
		Masque:Register('ElvUI', E.MasqueCallback)
	end
end

function E:AddNonPetBattleFrames()
	if InCombatLockdown() then
		E:UnregisterEventForObject('PLAYER_REGEN_DISABLED', E.AddNonPetBattleFrames, E.AddNonPetBattleFrames)
		return
	elseif E:IsEventRegisteredForObject('PLAYER_REGEN_DISABLED', E.AddNonPetBattleFrames) then
		E:UnregisterEventForObject('PLAYER_REGEN_DISABLED', E.AddNonPetBattleFrames, E.AddNonPetBattleFrames)
	end

	for object, data in pairs(E.FrameLocks) do
		local parent, strata
		if type(data) == 'table' then
			parent, strata = data.parent, data.strata
		elseif data == true then
			parent = E.UIParent
		end

		local obj = _G[object] or object
		obj:SetParent(parent)

		if strata then
			obj:SetFrameStrata(strata)
		end
	end
end

function E:RemoveNonPetBattleFrames()
	if InCombatLockdown() then
		E:RegisterEventForObject('PLAYER_REGEN_DISABLED', E.RemoveNonPetBattleFrames, E.RemoveNonPetBattleFrames)
		return
	elseif E:IsEventRegisteredForObject('PLAYER_REGEN_DISABLED', E.RemoveNonPetBattleFrames) then
		E:UnregisterEventForObject('PLAYER_REGEN_DISABLED', E.RemoveNonPetBattleFrames, E.RemoveNonPetBattleFrames)
	end

	for object in pairs(E.FrameLocks) do
		local obj = _G[object] or object
		obj:SetParent(E.HiddenFrame)
	end
end

function E:RegisterPetBattleHideFrames(object, originalParent, originalStrata)
	if not object or not originalParent then
		E:Print('Error. Usage: RegisterPetBattleHideFrames(object, originalParent, originalStrata)')
		return
	end

	object = _G[object] or object

	--If already doing pokemon
	if (E.Retail or E.Mists) and C_PetBattles_IsInBattle() then
		object:SetParent(E.HiddenFrame)
	end

	E.FrameLocks[object] = {
		parent = originalParent,
		strata = originalStrata or nil,
	}
end

function E:UnregisterPetBattleHideFrames(object)
	if not object then
		E:Print('Error. Usage: UnregisterPetBattleHideFrames(object)')
		return
	end

	object = _G[object] or object

	--Check if object was registered to begin with
	if not E.FrameLocks[object] then return end

	--Change parent of object back to original parent
	local originalParent = E.FrameLocks[object].parent
	if originalParent then
		object:SetParent(originalParent)
	end

	--Change strata of object back to original
	local originalStrata = E.FrameLocks[object].strata
	if originalStrata then
		object:SetFrameStrata(originalStrata)
	end

	--Remove object from table
	E.FrameLocks[object] = nil
end

function E:RegisterObjectForVehicleLock(object, originalParent)
	if not object or not originalParent then
		E:Print('Error. Usage: RegisterObjectForVehicleLock(object, originalParent)')
		return
	end

	object = _G[object] or object
	--Entering/Exiting vehicles will often happen in combat.
	--For this reason we cannot allow protected objects.
	if object.IsProtected and object:IsProtected() then
		E:Print('Error. Object is protected and cannot be changed in combat.')
		return
	end

	--Check if we are already in a vehicles
	if (E.Retail or E.Wrath or E.Mists) and UnitHasVehicleUI('player') then
		object:SetParent(E.HiddenFrame)
	end

	--Add object to table
	E.VehicleLocks[object] = originalParent
end

function E:UnregisterObjectForVehicleLock(object)
	if not object then
		E:Print('Error. Usage: UnregisterObjectForVehicleLock(object)')
		return
	end

	object = _G[object] or object
	--Check if object was registered to begin with
	if not E.VehicleLocks[object] then
		return
	end

	--Change parent of object back to original parent
	local originalParent = E.VehicleLocks[object]
	if originalParent then
		object:SetParent(originalParent)
	end

	--Remove object from table
	E.VehicleLocks[object] = nil
end

function E:EnterVehicleHideFrames(_, unit)
	if unit ~= 'player' then return end
	for object in pairs(E.VehicleLocks) do
		object:SetParent(E.HiddenFrame)
	end
end

function E:ExitVehicleShowFrames(_, unit)
	if unit ~= 'player' then return end
	for object, originalParent in pairs(E.VehicleLocks) do
		object:SetParent(originalParent)
	end
end

function E:RequestBGInfo()
	RequestBattlefieldScoreData()
end

do
	local watchedInfo = {}
	function E:GetWatchedFactionInfo()
		if GetWatchedFactionInfo then
			watchedInfo.name, watchedInfo.reaction, watchedInfo.currentReactionThreshold, watchedInfo.nextReactionThreshold, watchedInfo.currentStanding, watchedInfo.factionID = GetWatchedFactionInfo()
			return watchedInfo
		else
			return GetWatchedFactionData()
		end
	end
end

function E:PLAYER_ENTERING_WORLD(_, initLogin, isReload)
	E:CheckRole()

	if initLogin or not ElvDB.DisabledAddOns then
		ElvDB.DisabledAddOns = {}
	end

	if initLogin or isReload then
		E:CheckIncompatible()

		-- Blizzard will set this value to int(60/CVar cameraDistanceMax)+1 at logout if it is manually set higher than that
		if not E.Modern and E.db.general.lockCameraDistanceMax then
			E:SetCVar('cameraDistanceMaxZoomFactor', E.db.general.cameraDistanceMax)
		end
	end

	local _, instanceType = IsInInstance()
	if instanceType == 'pvp' then
		if not E.BGTimer then
			E.BGTimer = E:ScheduleRepeatingTimer('RequestBGInfo', 5)
		end

		E:RequestBGInfo()
	elseif E.BGTimer then
		E:CancelTimer(E.BGTimer)
		E.BGTimer = nil
	end
end

function E:PLAYER_REGEN_ENABLED()
	if E.ShowOptions then
		E:ToggleOptions()

		E.ShowOptions = nil
	end
end

do
	local function NoCombat()
		_G.UIErrorsFrame:AddMessage(ERR_NOT_IN_COMBAT, 1.0, 0.2, 0.2, 1.0)
	end

	function E:PLAYER_REGEN_DISABLED()
		local wasShown

		if IsAddOnLoaded('ElvUI_Options') then
			local ACD = E.Libs.AceConfigDialog
			if ACD and ACD.OpenFrames and ACD.OpenFrames.ElvUI then
				ACD:Close('ElvUI')
				wasShown = true
			end
		end

		for _, frame in next, E.CreatedMovers do
			if frame.mover and frame.mover:IsShown() then
				frame.mover:Hide()
				wasShown = true
			end
		end

		if wasShown then
			NoCombat()
		end
	end

	function E:AlertCombat()
		local combat = InCombatLockdown()
		if combat then NoCombat() end
		return combat
	end
end

function E:ToggleWorldMap()
	if E:AlertCombat() then return end

	local WorldMapFrame = _G.WorldMapFrame
	if OpenWorldMap and not WorldMapFrame:IsShown() then
		OpenWorldMap()
	else
		ToggleFrame(WorldMapFrame)
	end
end

function E:XPIsTrialMax()
	return (IsRestrictedAccount() or IsTrialAccount() or IsVeteranTrialAccount()) and (E.mylevel == 20)
end

function E:IsLevelAtEffectiveMaxLevel(level)
	if GameRulesUtil_GetEffectiveMaxLevelForPlayer then
		return level >= GameRulesUtil_GetEffectiveMaxLevelForPlayer()
	elseif IsLevelAtEffectiveMaxLevel then
		return IsLevelAtEffectiveMaxLevel(level)
	end
end

function E:XPIsLevelMax()
	return (GameRulesUtil_IsPlayerAtEffectiveMaxLevel and GameRulesUtil_IsPlayerAtEffectiveMaxLevel())
	or (IsPlayerAtEffectiveMaxLevel and IsPlayerAtEffectiveMaxLevel())
	or E:IsLevelAtEffectiveMaxLevel(E.mylevel)
	or IsXPUserDisabled()
	or E:XPIsTrialMax()
end

function E:GetUnitBattlefieldFaction(unit)
	local englishFaction, localizedFaction = UnitFactionGroup(unit)

	-- this might be a rated BG or wargame and if so the player's faction might be altered
	-- should also apply if `player` is a mercenary.
	if unit == 'player' and E.Modern then
		if C_PvP_IsRatedBattleground() or IsWargame() then
			englishFaction = PLAYER_FACTION_GROUP[GetBattlefieldArenaFaction()]
			localizedFaction = (englishFaction == 'Alliance' and FACTION_ALLIANCE) or FACTION_HORDE
		elseif UnitIsMercenary(unit) then
			if englishFaction == 'Alliance' then
				englishFaction, localizedFaction = 'Horde', FACTION_HORDE
			else
				englishFaction, localizedFaction = 'Alliance', FACTION_ALLIANCE
			end
		end
	end

	return englishFaction, localizedFaction
end

function E:NEUTRAL_FACTION_SELECT_RESULT()
	E.myfaction, E.myLocalizedFaction = UnitFactionGroup('player')
end

function E:PLAYER_LEVEL_UP(_, level)
	E.mylevel = level
end

function E:INPUT_DEVICE_INTERFACE_TRANSITION(_, newMode)
	if (newMode == INPUT_TYPES.Gamepad) ~= E.IsGamepadActive then
		E:StaticPopup_Show('CONFIG_RL')
	end
end

function E:PositionGameMenuButton()
	if E.private.skins.blizzard.enable and E.private.skins.blizzard.misc then
		GameMenuFrame.Header.Text:SetTextColor(unpack(E.media.rgbvaluecolor))
	end

	GameMenuFrame:Height(GameMenuFrame:GetHeight() + 10)

	for button in GameMenuFrame.buttonPool:EnumerateActive() do
		local text = button:GetText()

		if text and (text == _G.LOGOUT or text == _G.LOG_OUT or text == _G.EXIT_GAME or text == _G.RETURN_TO_GAME) then
			button:NudgePoint(nil, E.Modern and -25 or -20)
		else
			if text == _G.MACROS then
				GameMenuFrame.ElvUI:Point('TOPLEFT', button, 'BOTTOMLEFT')
			end

			if E.Modern then
				button:NudgePoint(nil, 10)
			end
		end
	end

	if GameMenuFrame.ElvUI then
		GameMenuFrame.ElvUI:SetFormattedText('%sElvUI|r', E.media.hexvaluecolor)
	end
end

function E:ClickGameMenu()
	E:ToggleOptions() -- we already prevent it from opening in combat

	if not InCombatLockdown() then
		HideUIPanel(GameMenuFrame)
	end
end

function E:ScaleGameMenu()
	GameMenuFrame:SetScale(E.db.general.gameMenuScale or 1)
end

function E:SetupGameMenu()
	if GameMenuFrame.ElvUI then return end

	local button = CreateFrame('Button', 'ElvUI_GameMenuButton', GameMenuFrame, 'MainMenuFrameButtonTemplate')
	button:SetScript('OnClick', E.ClickGameMenu)

	if E.Modern then
		button:Size(200, 35)
	else
		button:Size(144, 21)
	end

	GameMenuFrame.ElvUI = button
	GameMenuFrame.MenuButtons = {}

	if E.Modern then
		E:ScaleGameMenu()
	end

	hooksecurefunc(GameMenuFrame, 'Layout', E.PositionGameMenuButton)
end

function E:CompatibleTooltip(tt) -- knock off compatibility
	if tt.GetTooltipData then return end -- real support exists

	local info, pool = { lines = {}, name = tt:GetName() }, {}

	tt.GetTooltipData = function()
		wipe(info.lines)

		for i = 1, tt:NumLines() do
			local left = info.name and _G[info.name..'TextLeft'..i]
			local leftText = left and left:GetText() or nil

			local right = info.name and _G[info.name..'TextRight'..i]
			local rightText = right and right:GetText() or nil

			local line = pool[i] -- reuse the line tables
			if not line then
				line = { lineIndex = i }
				pool[i] = line
			end

			line.leftText, line.rightText = leftText, rightText
			info.lines[i] = line
		end

		return info
	end
end

function E:GetClassCoords(classFile, crop, get)
	local t = _G.CLASS_ICON_TCOORDS[classFile]
	if not t then return 0, 1, 0, 1 end

	if get then
		return t
	elseif type(crop) == 'number' then
		return t[1] + crop, t[2] - crop, t[3] + crop, t[4] - crop
	elseif crop then
		return t[1] + 0.022, t[2] - 0.025, t[3] + 0.022, t[4] - 0.025
	else
		return t[1], t[2], t[3], t[4]
	end
end

function E:CropRatio(width, height, mult, left, right, top, bottom, factor)
	if not mult then mult = 0.5 end

	if not (left and right and top and bottom) then
		left, right, top, bottom = E:GetTexCoords()
	end

	local ratio = width / height
	if ratio > 1 then
		local split = 1 / ratio
		local range = factor and (right - left) or 1
		local trim = range * (1 - split) * mult

		top, bottom = top + trim, bottom - trim
	else
		local split = 1 - ratio
		local range = factor and (bottom - top) or 1
		local trim = range * split * mult

		left, right = left + trim, right - trim
	end

	return left, right, top, bottom
end

function E:UpdateHouseFavor(data, event, info)
	if event == 'TRACKED_HOUSE_CHANGED' or event == 'ELVUI_FORCE_UPDATE' then
		local houseGUID = GetTrackedHouseGuid()
		if houseGUID then
			data.houseGUID = houseGUID
			GetCurrentHouseLevelFavor(houseGUID) -- trigger HOUSE_LEVEL_FAVOR_UPDATED
		else
			wipe(data) -- clear when we stop tracking
		end
	elseif event == 'HOUSE_LEVEL_FAVOR_UPDATED' then
		if data.houseGUID == info.houseGUID then
			local actualLevel = info.houseLevel
			local displayLevel = actualLevel + 1

			data.actualLevel = actualLevel
			data.displayLevel = displayLevel

			local minXP = GetHouseLevelFavorForLevel(actualLevel)
			local maxXP = GetHouseLevelFavorForLevel(displayLevel)

			local houseXP = info.houseFavor
			local sectionCurrent = houseXP - minXP
			local sectionLevel = maxXP - minXP
			local sectionPercent = (sectionCurrent / sectionLevel) * 100

			data.houseFavor = houseXP
			data.minBar = minXP
			data.maxBar = maxXP
			data.remainLevel = maxXP - houseXP
			data.sectionCurrent = sectionCurrent
			data.sectionLevel = sectionLevel
			data.sectionPercent = sectionPercent
		end
	end

	return data.houseFavor, data.sectionPercent
end

function E:ScanTooltip_UnitInfo(unit)
	if C_TooltipInfo_GetUnit then
		return C_TooltipInfo_GetUnit(unit)
	else
		E.ScanTooltip:SetOwner(WorldFrame, 'ANCHOR_NONE')
		E.ScanTooltip:SetUnit(unit)

		return E.ScanTooltip:GetTooltipData()
	end
end

function E:ScanTooltip_InventoryInfo(unit, slot)
	if C_TooltipInfo_GetInventoryItem then
		return C_TooltipInfo_GetInventoryItem(unit, slot)
	else
		E.ScanTooltip:SetOwner(WorldFrame, 'ANCHOR_NONE')
		E.ScanTooltip:SetInventoryItem(unit, slot)

		return E.ScanTooltip:GetTooltipData()
	end
end

function E:ScanTooltip_HyperlinkInfo(link)
	if C_TooltipInfo_GetHyperlink then
		return C_TooltipInfo_GetHyperlink(link)
	else
		E.ScanTooltip:SetOwner(WorldFrame, 'ANCHOR_NONE')
		E.ScanTooltip:SetHyperlink(link)

		return E.ScanTooltip:GetTooltipData()
	end
end

do -- complicated backwards compatible menu
	local HandleMenuList
	HandleMenuList = function(root, menuList, submenu, depth)
		if submenu then root = submenu end

		for _, list in next, menuList do
			local previous
			if list.isTitle then
				root:CreateTitle(list.text)
			elseif list.func or list.hasArrow then
				local name = list.text or ('test'..depth)

				local func = (list.arg1 or list.arg2) and (function() list.func(nil, list.arg1, list.arg2) end) or list.func
				local checked = list.checked and (not list.notCheckable and function() return list.checked(list) end or E.noop)
				if checked then
					previous = root:CreateCheckbox(list.text or name, checked, func)
				else
					previous = root:CreateButton(list.text or name, func)
				end
			end

			if list.menuList then -- loop it
				HandleMenuList(root, list.menuList, list.hasArrow and previous, depth + 1)
			end
		end
	end

	function E:ComplicatedMenu(menuList, menuFrame, anchor, x, y, displayMode, autoHideDelay)
		if _G.EasyMenu then
			_G.EasyMenu(menuList, menuFrame, anchor, x, y, displayMode, autoHideDelay)
		else
			_G.MenuUtil.CreateContextMenu(menuFrame, function(_, root) HandleMenuList(root, menuList, nil, 1) end)
		end
	end
end

function E:UnitHasTankAura(unit)
	if not UnitHasEffectivelyTankAura then return end

	local tankAura = UnitHasEffectivelyTankAura(unit)

	if E:NotSecretValue(tankAura) then
		return tankAura
	end
end

function E:UnitTankedByGroup(unit)
	local tanks = E.GroupUnitsByRole.TANK
	for unitToken in next, UnitHasEffectivelyTankAura and E.GroupRoles or tanks do
		if unitToken ~= 'player' and (tanks[unitToken] or E:UnitHasTankAura(unitToken)) then
			local status = E:GetThreatSituation(unit, unitToken)
			if E:NotSecretValue(status) and (status and status >= 2) then
				return unitToken -- satus 2 is still tanking, another unit just has more threat
			end
		end
	end
end

function E:GROUP_ROSTER_UPDATE()
	local isInRaid = IsInRaid()
	E.IsInGroup = isInRaid or IsInGroup()

	E:CheckRole()

	wipe(E.GroupRoles)

	for _, units in next, E.GroupUnitsByRole do
		wipe(units)
	end

	if not E.IsInGroup then return end

	local group = isInRaid and 'raid' or 'party'
	for i = 1, (isInRaid and GetNumGroupMembers()) or GetNumSubgroupMembers() do
		local unit = group..i
		local role = not E.allowRoles and (GetPartyAssignment('MAINTANK', unit) and 'TANK' or 'NONE') or UnitGroupRolesAssigned(unit)
		if E:NotSecretValue(role) and role then
			if E:UnitIsUnit(unit, 'player') then
				unit = 'player'
			end

			E.GroupRoles[unit] = role
			E.GroupUnitsByRole[role][unit] = true
		end
	end
end

function E:GROUP_LEFT()
	E.IsInGroup = IsInRaid() or IsInGroup()

	wipe(E.GroupRoles)
end

function E:UnitEffectiveLevel(unit)
	if E.Modern or E.TBC or E.Wrath or E.Mists then
		return _G.UnitEffectiveLevel(unit)
	else
		return _G.UnitLevel(unit)
	end
end

function E:GetClassificationType(unit)
	if UnitIsPlayer(unit) then return end

	local _, instanceType = IsInInstance()
	local hasMana = UnitHasPowerType(unit, POWERTYPE_MANA)
	if instanceType == 'party' and hasMana then
		return 'caster' -- In dungeons, check caster first so elite casters aren't missed
	end

	local classification = UnitClassification(unit)
	if classification == 'worldboss' or classification == 'rareelite' or classification == 'rare' then
		return classification
	elseif classification == 'elite' then
		local maxLevel = E.expansionLevelMax
		local unitLevel = E:UnitEffectiveLevel(unit)
		if unitLevel >= (maxLevel + 2) then
			return 'eliteBoss'
		elseif unitLevel >= (maxLevel + 1) then
			return 'eliteMini'
		end
	end

	if hasMana then
		return 'caster'
	end
end

function E:UnitIsAFK(unit)
	local afk = UnitIsAFK(unit)

	return E:NotSecretValue(afk) and afk or nil
end

function E:UnitIsDND(unit)
	local dnd = UnitIsDND(unit)

	return E:NotSecretValue(dnd) and dnd or nil
end

function E:CheckRestrictionState(which)
	local ok, state = pcall(GetAddOnRestrictionState, AddOnRestrictionType[which] or which)
	if not ok then return 0 end

	return state
end

function E:IsInRestrictionState(which)
	return E:CheckRestrictionState(which) > 1
end

function E:IsRestrictedCombat() -- enum 0
	return GetCVarBool('addonCombatRestrictionsForced') or E:IsInRestrictionState('Combat')
end

function E:IsRestrictedEncounter() -- enum 1
	return GetCVarBool('addonEncounterRestrictionsForced') or E:IsInRestrictionState('Encounter')
end

function E:IsRestrictedChallengeMode() -- enum 2
	return GetCVarBool('addonChallengeModeRestrictionsForced') or E:IsInRestrictionState('ChallengeMode')
end

function E:IsRestrictedPvPMatch() -- enum 3
	return GetCVarBool('addonPvPMatchRestrictionsForced') or E:IsInRestrictionState('PvPMatch')
end

function E:IsRestrictedMap() -- enum 4
	return GetCVarBool('addonMapRestrictionsForced') or E:IsInRestrictionState('Map')
end

function E:IsRestrictedChat() -- enum 5
	return GetCVarBool('addonChatRestrictionsForced') or E:IsInRestrictionState('Chat')
end

function E:IsRestrictedInstance() -- restrictions during mythic+
	return E:IsRestrictedChallengeMode() or E:IsRestrictedEncounter()
end

function E:IsRestrictedAuras() -- restrictions that block aura container updates
	return E:IsRestrictedChallengeMode() or E:IsRestrictedEncounter() or E:IsRestrictedCombat() or E:IsRestrictedPvPMatch()
end

function E:UnregisterGameEvent(event)
	if UnregisterInternalEvent then
		UnregisterInternalEvent(event)
	else
		UIParent:UnregisterEvent(event)
	end
end

function E:LoadAPI()
	E:RegisterEvent('GROUP_LEFT')
	E:RegisterEvent('GROUP_ROSTER_UPDATE')
	E:RegisterEvent('PLAYER_LEVEL_UP')
	E:RegisterEvent('PLAYER_ENTERING_WORLD')
	E:RegisterEvent('PLAYER_REGEN_ENABLED')
	E:RegisterEvent('PLAYER_REGEN_DISABLED')
	E:RegisterEvent('PLAYER_ROLES_ASSIGNED', 'CheckRole')
	E:RegisterEvent('UI_SCALE_CHANGED', 'PixelScaleChanged')

	E:GROUP_ROSTER_UPDATE()
	E:SetupGameMenu()
	E:UpdateTexCoords()

	if E.Modern or E.Mists then
		E:PopulateSpecInfo()
	end

	if not E.Modern then
		E:CompatibleTooltip(E.ScanTooltip)
		E:CompatibleTooltip(E.ConfigTooltip)
		E:CompatibleTooltip(E.SpellBookTooltip)
		E:CompatibleTooltip(_G.GameTooltip)
	end

	E.ScanTooltip.GetUnitInfo = E.ScanTooltip_UnitInfo
	E.ScanTooltip.GetHyperlinkInfo = E.ScanTooltip_HyperlinkInfo
	E.ScanTooltip.GetInventoryInfo = E.ScanTooltip_InventoryInfo

	if C_MountJournal_GetMountIDs then
		for _, mountID in next, C_MountJournal_GetMountIDs() do
			local _, _, sourceText = C_MountJournal_GetMountInfoExtraByID(mountID)
			local _, spellID = C_MountJournal_GetMountInfoByID(mountID)
			E.MountIDs[spellID] = mountID
			E.MountText[mountID] = sourceText
		end
	end

	if E.Retail or E.Wrath or E.Mists then
		E:RegisterEvent('UNIT_ENTERED_VEHICLE', 'EnterVehicleHideFrames')
		E:RegisterEvent('UNIT_EXITED_VEHICLE', 'ExitVehicleShowFrames')
	end

	if E.Modern or E.Mists then
		E:RegisterEvent('NEUTRAL_FACTION_SELECT_RESULT')
		E:RegisterEvent('PLAYER_SPECIALIZATION_CHANGED', 'CheckRole')
	else
		E:RegisterEvent('CHARACTER_POINTS_CHANGED', 'CheckRole')
	end

	if E.Retail or E.Mists then
		E:RegisterEvent('PET_BATTLE_CLOSE', 'AddNonPetBattleFrames')
		E:RegisterEvent('PET_BATTLE_OPENING_START', 'RemoveNonPetBattleFrames')
	end

	if E.Modern then
		E:RegisterEvent('INPUT_DEVICE_INTERFACE_TRANSITION')
	end
end
