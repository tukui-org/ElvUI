local E, L, V, P, G = unpack(ElvUI)
local DT = E:GetModule('DataTexts')

local strjoin = strjoin
local UnitDefense = UnitDefense or UnitDefenseSkill

local DEFENSE = DEFENSE
local STAT_CATEGORY_DEFENSE = STAT_CATEGORY_DEFENSE

local displayString, db = ''
local defenseStale

local function OnEvent(panel)
	local baseDefense, armorDefense = UnitDefense('player')
	local defense

	if E:IsSecretValue(baseDefense) or E:IsSecretValue(armorDefense) then
		defense = '|cFF888888'..(defenseStale or baseDefense)..'|r'
	else
		defense = (baseDefense or 0) + (armorDefense or 0)
		defenseStale = defense
	end

	if db.NoLabel then
		panel.text:SetFormattedText(displayString, defense)
	else
		panel.text:SetFormattedText(displayString, db.Label ~= '' and db.Label or DEFENSE..': ', defense)
	end
end

local function ApplySettings(panel, hex)
	if not db then
		db = E.global.datatexts.settings[panel.name]
	end

	displayString = strjoin('', db.NoLabel and '' or '%s', hex, '%s|r')
end

DT:RegisterDatatext('Defense', STAT_CATEGORY_DEFENSE, { 'UNIT_STATS', 'UNIT_AURA', 'SKILL_LINES_CHANGED' }, OnEvent, nil, nil, nil, nil, DEFENSE, nil, ApplySettings)
