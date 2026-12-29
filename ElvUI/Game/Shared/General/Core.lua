local E, _, V, P, G = unpack(ElvUI)
local L = E.Libs.ACL:GetLocale('ElvUI', E:GetLocale())
ElvUI[2] = L -- Locale doesn't exist yet, make it exist

local _G = _G
local rawset, setmetatable = rawset, setmetatable
local tonumber, next, unpack, tostring = tonumber, next, unpack, tostring
local wipe, sort, tinsert, tremove, tContains = wipe, sort, tinsert, tremove, tContains
local format, strfind, strrep, strlen, sub, gsub = format, strfind, strrep, strlen, strsub, gsub
local assert, type, pcall, xpcall, print = assert, type, pcall, xpcall, print
local co_yield, co_resume, co_create, co_status = coroutine.yield, coroutine.resume, coroutine.create, coroutine.status

local Mixin = Mixin
local ColorMixin = ColorMixin
local CreateFrame = CreateFrame
local GetBindingKey = GetBindingKey
local GetCurrentBindingSet = GetCurrentBindingSet
local GetNumGroupMembers = GetNumGroupMembers
local InCombatLockdown = InCombatLockdown
local IsInGroup = IsInGroup
local IsInGuild = IsInGuild
local IsInRaid = IsInRaid
local ReloadUI = ReloadUI
local SaveBindings = SaveBindings
local SetBinding = SetBinding
local UIParent = UIParent
local UnitFactionGroup = UnitFactionGroup
local C_Timer_NewTicker = C_Timer.NewTicker

local GetSpecialization = C_SpecializationInfo.GetSpecialization
local PlayerGetTimerunningSeasonID = PlayerGetTimerunningSeasonID

local ShouldShowKeyring = C_ActionBar.ShouldShowKeyring
local DisableAddOn = C_AddOns.DisableAddOn
local GetCVarBool = C_CVar.GetCVarBool

local LE_PARTY_CATEGORY_HOME = LE_PARTY_CATEGORY_HOME
local LE_PARTY_CATEGORY_INSTANCE = LE_PARTY_CATEGORY_INSTANCE
local C_ChatInfo_SendAddonMessage = C_ChatInfo.SendAddonMessage

-- GLOBALS: ElvCharacterDB

--Modules
local ActionBars = E:GetModule('ActionBars')
local AFK = E:GetModule('AFK')
local Auras = E:GetModule('Auras')
local Bags = E:GetModule('Bags')
local Chat = E:GetModule('Chat')
local DataBars = E:GetModule('DataBars')
local DataTexts = E:GetModule('DataTexts')
local Layout = E:GetModule('Layout')
local Minimap = E:GetModule('Minimap')
local NamePlates = E:GetModule('NamePlates')
local Tooltip = E:GetModule('Tooltip')
local TotemTracker = E:GetModule('TotemTracker')
local UnitFrames = E:GetModule('UnitFrames')
local LSM = E.Libs.LSM

--Constants
E.noop = function() end
E.title = format('%s%s|r', E.InfoColor, 'ElvUI')
E.version, E.versionString, E.versionDev, E.versionGit = E:ParseVersionString('ElvUI')
E.myfaction, E.myLocalizedFaction = UnitFactionGroup('player')
E.myLocalizedClass, E.myclass, E.myClassID = UnitClass('player')
E.myLocalizedRace, E.myrace, E.myRaceID = UnitRace('player')
E.mygender = UnitSex('player')
E.mylevel = UnitLevel('player')
E.myname = UnitName('player')
E.myrealm = GetRealmName()
E.playerName, E.playerRealm = UnitNameUnmodified('player')
E.mynameFull = format((E.Forever and E.playerRealm) and '%s %s' or '%s', E.playerName, E.playerRealm) -- forever "First Last" otherwise "First"
E.mynameRealm = format((E.Forever and (E.playerRealm and '%s %s' or '%s')) or '%s - %s', E.playerName, E.playerRealm or E.myrealm) -- contains spaces/dashes in realm (for profile keys)
E.myrealmString = E:ShortenRealm(E.myrealm) -- used in chat and addon comms
E.mynameString = format(E.Forever and '%s' or '%s-%s', E.mynameFull, E.Forever and '' or E.myrealmString) -- used in chat and addon comms
E.myRuleset = (E.IsGameRuleRP and E.IsGameRulePVP and 'RPPvP') or (E.IsGameRulePVP and 'PvP') or (E.IsGameRuleRP and 'RP') or (E.IsGameRuleHardcore and 'HC') or 'PvE'
E.expansionLevel = GetExpansionLevel()
E.expansionLevelMax = GetMaxLevelForExpansionLevel(E.expansionLevel)
E.wowbuild = tonumber(E.wowbuild)
E.physicalWidth, E.physicalHeight = GetPhysicalScreenSize()
E.screenWidth, E.screenHeight = GetScreenWidth(), GetScreenHeight()
E.resolution = format('%dx%d', E.physicalWidth, E.physicalHeight)
E.perfect = 768 / E.physicalHeight
E.allowRoles = E.Modern or E.TBC or E.Wrath or E.Mists or E.ClassicAnniv or E.ClassicAnnivHC or E.ClassicSOD
E.allowTotemBar = (E.Wrath --[[or E.Forever]]) and (E.myclass == 'SHAMAN')
E.allowKeyring = E.Classic or E.TBC or E.Wrath or (ShouldShowKeyring and ShouldShowKeyring())
E.NewSign = [[|TInterface\OptionsFrame\UI-OptionsFrame-NewFeatureIcon:14:14|t]]
E.NewSignNoWhatsNew = [[|TInterface\OptionsFrame\UI-OptionsFrame-NewFeatureIcon:14:14:0:0|t]]
E.TexturePath = [[Interface\AddOns\ElvUI\Media\Textures\]] -- for plugins?
E.ClearTexture = 0 -- used to clear: Set (Normal, Disabled, Checked, Pushed, Highlight) Texture
E.Abbreviate = {}
E.UserList = {}

-- oUF Defines
E.oUF.Tags.Vars.E = E
E.oUF.Tags.Vars.L = L

--Tables
E.media = {}
E.frames = {}
E.unitFrameElements = {}
E.statusBars = {}
E.texts = {}
E.snapBars = {}
E.RegisteredModules = {}
E.RegisteredInitialModules = {}
E.FrameLocks = {}
E.VehicleLocks = {}
E.CreditsList = {}
E.ReverseTimer = {} -- Spells that we want to show the duration backwards (oUF_RaidDebuffs, ???)
E.TexCoords = {0, 1, 0, 1}
E.CenterPoint = {
	BOTTOM = 'CENTER',
	TOP = 'CENTER'
}

E.InversePoints = {
	BOTTOM = 'TOP',
	BOTTOMLEFT = 'TOPLEFT',
	BOTTOMRIGHT = 'TOPRIGHT',
	CENTER = 'CENTER',
	LEFT = 'RIGHT',
	RIGHT = 'LEFT',
	TOP = 'BOTTOM',
	TOPLEFT = 'BOTTOMLEFT',
	TOPRIGHT = 'BOTTOMRIGHT'
}

E.InverseAnchors = {
	BOTTOM = 'TOP',
	BOTTOMLEFT = 'TOPRIGHT',
	BOTTOMRIGHT = 'TOPLEFT',
	CENTER = 'CENTER',
	LEFT = 'RIGHT',
	RIGHT = 'LEFT',
	TOP = 'BOTTOM',
	TOPLEFT = 'BOTTOMRIGHT',
	TOPRIGHT = 'BOTTOMLEFT'
}

-- Workaround for people wanting to use white and it reverting to their class color.
E.PriestColors = { r = 0.99, g = 0.99, b = 0.99, colorStr = 'fffcfcfc' }

-- Socket Type info from 11.2.0 (63003): Interface\AddOns\Blizzard_ItemSocketing\Blizzard_ItemSocketingUI.lua
E.GemTypeInfo = {
	Yellow			= { r = 0.97, g = 0.82, b = 0.29, a = 1 },
	Red				= { r = 1.00, g = 0.47, b = 0.47, a = 1 },
	Blue			= { r = 0.47, g = 0.67, b = 1.00, a = 1 },
	Hydraulic		= { r = 1.00, g = 1.00, b = 1.00, a = 1 },
	Cogwheel		= { r = 1.00, g = 1.00, b = 1.00, a = 1 },
	Meta			= { r = 1.00, g = 1.00, b = 1.00, a = 1 },
	Prismatic		= { r = 1.00, g = 1.00, b = 1.00, a = 1 },
	PunchcardRed	= { r = 1.00, g = 0.47, b = 0.47, a = 1 },
	PunchcardYellow	= { r = 0.97, g = 0.82, b = 0.29, a = 1 },
	PunchcardBlue	= { r = 0.47, g = 0.67, b = 1.00, a = 1 },
	Domination		= { r = 0.24, g = 0.50, b = 0.70, a = 1 },
	Cypher			= { r = 1.00, g = 0.80, b = 0.00, a = 1 },
	Tinker			= { r = 1.00, g = 0.47, b = 0.47, a = 1 },
	Primordial		= { r = 1.00, g = 0.00, b = 1.00, a = 1 },
	Fragrance		= { r = 1.00, g = 1.00, b = 1.00, a = 1 },
	SingingThunder	= { r = 0.97, g = 0.82, b = 0.29, a = 1 },
	SingingSea		= { r = 0.47, g = 0.67, b = 1.00, a = 1 },
	SingingWind		= { r = 1.00, g = 0.47, b = 0.47, a = 1 },
	Fiber			= { r = 0.90, g = 0.80, b = 0.50, a = 1 },
}

E.Curves = { -- Midnight Color Curves (nil values created later)
	Duration = nil, -- duration object for SetTimeFromStart
	Float = {
		Alpha = nil, -- float for hiding at Zero
		Desaturate = nil, -- float curve for SetDesaturation
		Percent = nil, -- float to hide at 0 and 100, example: TruncateWhenZero(UnitPowerPercent(unit, nil, true, Float.Percent))
	},
	Color = {
		Default = nil, -- simple red, yellow, green curve for various places
		Dispel = nil, -- color curve for IsDispellableByMe; updated by ListUpdated in LibDispel
		Auras = { -- color curves created and updated by UpdateAuraCurves
			auras = false,		-- these all
			buffs = false,		-- stay false
			debuffs = false,	-- on classics only
			highlight = false	-- not on modern
		}
	}
}

do
	local function newIndex(_, key, value)
		if type(key) == 'function' then return end

		rawset(E.valueColorUpdateFuncs, key, value)
	end

	E.valueColorUpdateFuncs = setmetatable({}, { __newindex = newIndex })
end

-- This frame everything in ElvUI should be anchored to for Eyefinity support.
E.UIParent = CreateFrame('Frame', 'ElvUIParent', UIParent)
E.UIParent:SetFrameLevel(UIParent:GetFrameLevel())
E.UIParent:SetSize(E.screenWidth, E.screenHeight)
E.UIParent:SetPoint('BOTTOM')
E.UIParent.origHeight = E.UIParent:GetHeight()
tinsert(E.snapBars, E.UIParent)

E.UFParent = _G.ElvUF_UFParentFrameHider -- created in oUF
E.UFParent:SetParent(E.UIParent)
E.UFParent:SetFrameStrata('LOW')

E.HiddenFrame = CreateFrame('Frame', nil, UIParent)
E.HiddenFrame:SetPoint('BOTTOM')
E.HiddenFrame:SetSize(1,1)
E.HiddenFrame:Hide()
E.HiddenFrame.Layout = E.noop -- MiniMapMailFrameMixin > UPDATE_PENDING_MAIL will lead to a GetParent and trigger Layout

do
	E.DEFAULT_FILTER = {} -- used in options
	for filter, tbl in next, G.unitframe.aurafilters do
		E.DEFAULT_FILTER[filter] = tbl.type
	end

	-- strip my realm, ShortenRealm is in Initialize.lua
	local a1, a3 = '', format('%%-%s', E.myrealmString)
	function E:StripMyRealm(name)
		return gsub(name, a3, a1)
	end
end

function E:GetNameRealm(name, realm)
	if E.Forever then
		return format(realm and '%s %s' or '%s', name, realm)
	elseif realm and realm ~= '' then
		return format('%s-%s', name, realm)
	else
		return name
	end
end

function E:SetColorPickerRGB(r, g, b)
	local frame = _G.ColorPickerFrame
	local content = frame.Content
	local picker = content and content.ColorPicker
	if picker then
		picker:SetColorRGB(r, g, b)
	else
		frame:SetColorRGB(r, g, b)
	end
end

function E:GrabColorPickerValues(r, g, b)
	-- we must block the execution path to `ColorCallback` in `AceGUIWidget-ColorPicker-ElvUI`
	-- in order to prevent an infinite loop from `OnValueChanged` when passing into `E.UpdateMedia` which eventually leads here again.
	_G.ColorPickerFrame.noColorCallback = true

	local cr, cg, cb = _G.ColorPickerFrame:GetColorRGB() -- grab old values
	E:SetColorPickerRGB(r or 1, g or 1, b or 1) -- set and define the new values

	local sr, sg, sb = _G.ColorPickerFrame:GetColorRGB() -- grab new values
	if cr then E:SetColorPickerRGB(cr, cg, cb) end -- swap back to the old values

	_G.ColorPickerFrame.noColorCallback = nil -- free it up

	return sr, sg, sb
end

-- another class color is being used on a class that
-- doesnt match, if a match is found then return true
function E:CheckClassColor(r, g, b)
	local sr, sg, sb = E:GrabColorPickerValues(r, g, b)

	for classToken in next, _G.RAID_CLASS_COLORS do
		if classToken ~= E.myclass then
			local color = E:ClassColor(classToken, true)
			local cr, cg, cb = E:GrabColorPickerValues(color.r, color.g, color.b)
			if cr == sr and cg == sg and cb == sb then
				return true
			end
		end
	end
end

function E:UpdateClassColor(db)
	if E:CheckClassColor(db.r, db.g, db.b) then
		local color = E.myClassColor
		if color then
			db.r, db.g, db.b = color.r, color.g, color.b
		end
	end

	return db
end

function E:VerifyColorTable(color, shouldMixin, shouldIndex)
	-- we just need to verify all the values exist or assume they are meant to be one
	if not color.r or (color.r > 1 or color.r < 0) then color.r = 1 end
	if not color.g or (color.g > 1 or color.g < 0) then color.g = 1 end
	if not color.b or (color.b > 1 or color.b < 0) then color.b = 1 end
	if not color.a or (color.a > 1 or color.a < 0) then color.a = 1 end

	-- this is old compatibility. we should use RGBA instead
	-- note: several places still unpack the color table
	if shouldIndex then
		if color[1] ~= color.r then color[1] = color.r end
		if color[2] ~= color.g then color[2] = color.g end
		if color[3] ~= color.b then color[3] = color.b end
		if color[4] ~= color.a then color[4] = color.a end
	end

	-- verify if we need the object to be mixed
	if shouldMixin and not color.GetRGB then
		Mixin(color, ColorMixin)
	end

	return color
end

function E:SetColorTable(color, data) -- this function does update the color to a mixin
	return E:UpdateColorTable(type(color) == 'table' and color or {}, data)
end

function E:NewColorTable(r, g, b, a) -- this function doesnt update the color to a mixin
	return E:VerifyColorTable({ r = r, g = g, b = b, a = a })
end

function E:UpdateColorTable(color, data)
	local r, g, b, a

	if data then
		r, g, b, a = data.r, data.g, data.b, data.a
	end

	if r or g or b or a then
		color.r, color.g, color.b, color.a = r, g, b, a
	end

	return E:VerifyColorTable(color, true, true)
end

function E:ForceBorderColor(frame, r, g, b, a)
	local colors = frame.forcedBorderColors

	if r then
		if not colors then
			colors = {}
		end

		colors[1], colors[2], colors[3], colors[4] = r, g, b, a
	else
		colors = nil
	end

	-- refrence when changed
	if frame.forcedBorderColors ~= colors then
		frame.forcedBorderColors = colors
	end
end

function E:UpdateMedia() -- late LSM data can trigger updates to fonts and bars: LSM_Update
	if not E.db.general or not E.private.general then return end

	E.media.normFont = LSM:Fetch('font', E.db.general.font)
	E.media.combatFont = LSM:Fetch('font', E.private.general.dmgfont)
	E.media.blankTex = LSM:Fetch('background', 'ElvUI Blank')
	E.media.normTex = LSM:Fetch('statusbar', E.private.general.normTex)
	E.media.glossTex = LSM:Fetch('statusbar', E.private.general.glossTex)

	-- Colors
	E.media.bordercolor = E:SetColorTable(E.media.bordercolor, E:UpdateClassColor(E.db.general.bordercolor))
	E.media.unitframeBorderColor = E:SetColorTable(E.media.unitframeBorderColor, E:UpdateClassColor(E.db.unitframe.colors.borderColor))
	E.media.backdropcolor = E:SetColorTable(E.media.backdropcolor, E:UpdateClassColor(E.db.general.backdropcolor))
	E.media.backdropfadecolor = E:SetColorTable(E.media.backdropfadecolor, E:UpdateClassColor(E.db.general.backdropfadecolor))

	-- Custom Glow Color
	E.media.customGlowColor = E:SetColorTable(E.media.customGlowColor, E:UpdateClassColor(E.db.general.customGlow.color))

	local value = E:UpdateClassColor(E.db.general.valuecolor)
	E.media.rgbvaluecolor = E:SetColorTable(E.media.rgbvaluecolor, value)
	E.media.hexvaluecolor = E:RGBToHex(value.r, value.g, value.b)

	if not E.data then return end -- ignore the rest before Initialize

	if E.db.cooldown.enable then
		for key in next, P.cooldown do
			local db = E.db.cooldown[key]
			if type(db) == 'table' and db.colors then
				E:UpdateClassColor(db.colors.text)
				E:UpdateClassColor(db.colors.edge)
				E:UpdateClassColor(db.colors.edgeCharge)
				E:UpdateClassColor(db.colors.swipe)
				E:UpdateClassColor(db.colors.swipeCharge)
				E:UpdateClassColor(db.colors.swipeLOC)
			end
		end
	end

	if E.private.nameplates.enable then
		-- Colors for Target Indicator
		E:UpdateClassColor(E.db.nameplates.colors.glowColor)
		E:UpdateClassColor(E.db.nameplates.colors.lowHealthColor)
		E:UpdateClassColor(E.db.nameplates.colors.lowHealthHalf)
	end

	if E.private.chat.enable then
		-- Chat Tab Selector Color
		E:UpdateClassColor(E.db.chat.tabSelectorColor)
		E:UpdateClassColor(E.db.chat.tabSelectedTextColor)

		Layout:UpdatePanelTextures()
	end

	E:ValueFuncCall()
end

function E:GeneralMedia_ApplyToAll()
	local font = E.db.general.font
	local fontSize = E.db.general.fontSize

	E.db.bags.itemLevelFont = font
	E.db.bags.itemLevelFontSize = fontSize
	E.db.bags.countFont = font
	E.db.bags.countFontSize = fontSize
	E.db.nameplates.font = font
	E.db.actionbar.font = font
	E.db.auras.buffs.countFont = font
	E.db.auras.buffs.countFontSize = fontSize
	E.db.auras.buffs.timeFont = font
	E.db.auras.buffs.timeFontSize = fontSize
	E.db.auras.debuffs.countFont = font
	E.db.auras.debuffs.countFontSize = fontSize
	E.db.auras.debuffs.timeFont = font
	E.db.auras.debuffs.timeFontSize = fontSize
	E.db.chat.font = font
	E.db.chat.fontSize = fontSize
	E.db.chat.tabFont = font
	E.db.chat.tabFontSize = fontSize
	E.db.datatexts.font = font
	E.db.datatexts.fontSize = fontSize
	E.db.general.minimap.locationFont = font
	E.db.tooltip.font = font
	E.db.tooltip.fontSize = fontSize
	E.db.tooltip.headerFont = font
	E.db.tooltip.headerFontSize = fontSize
	E.db.tooltip.textFontSize = fontSize
	E.db.tooltip.smallTextFontSize = fontSize
	E.db.tooltip.healthBar.font = font
	E.db.unitframe.font = font
	E.db.unitframe.units.party.rdebuffs.font = font
	E.db.unitframe.units.raid1.rdebuffs.font = font
	E.db.unitframe.units.raid2.rdebuffs.font = font
	E.db.unitframe.units.raid3.rdebuffs.font = font

	E:UpdateAll()
end

do	-- i guess we finally need it ~Simpy
	local funcs, callbacks, tickers = {}, {}, {}
	function E:Coroutine_Continue(info)
		local resumed, err = co_resume(info.routine)
		if not resumed and err then -- it broke, throw the error
			E.ErrorHandler(err)
		end
	end

	function E:Coroutine_Generate(info)
		local loop = function()
			if info.cancel then
				return
			end

			for key, value in next, info.obj do
				info.func(key, value, info.data)

				local cbs = callbacks[info.func]
				if cbs then
					for callback in next, cbs do
						callback(key, value, info.data)
					end
				end

				if info.count < info.limit then
					info.count = info.count + 1
				else
					info.count = 0

					co_yield()

					if info.cancel then
						return
					end
				end
			end
		end

		local process = function()
			if info.cancel or (co_status(info.routine) == 'dead') then
				info.ticker:Cancel() -- cant continue

				funcs[info.func] = nil
				tickers[info.func] = nil

				if info.finish then
					info.finish(info)
				end
			elseif not InCombatLockdown() then -- resume is a protected function, wait until after combat
				E:Coroutine_Continue(info)
			end
		end

		return loop, process
	end

	-- these two functions are meant to be called
	function E:CoroutineUpdate(func, obj, data, finish, limit, delay)
		local exists = funcs[func] -- exists is the info
		if exists then
			exists.cancel = true

			-- dont try to continue one that yields before it reaches here
			if not InCombatLockdown() and (co_status(exists.routine) ~= 'dead') then
				E:Coroutine_Continue(exists)
			end
		end

		local info = { count = 0, limit = (limit or 100) - 1, data = data, obj = obj, func = func, finish = finish }
		local loop, process = E:Coroutine_Generate(info)
		info.routine = co_create(loop)
		funcs[func] = info

		if not tickers[func] then
			local ticker = C_Timer_NewTicker(delay or 0.1, process)
			info.ticker = ticker
		end
	end

	-- this is so plugins can call after during the coroutine update
	function E:CoroutineCallback(func, callback, remove)
		local cbs = callbacks[func]
		if not cbs then
			cbs = {}
			callbacks[func] = cbs
		end

		if remove then
			cbs[callback] = nil

			if not next(cbs) then
				callbacks[func] = nil
			end
		else
			cbs[callback] = true
		end
	end
end

function E:ValueFunc(func, data)
	func(self, data.hex, data.r, data.g, data.b, data.a)
end

do
	local data = {}
	function E:ValueFuncCall()
		data.hex = E.media.hexvaluecolor
		data.r, data.g, data.b, data.a = unpack(E.media.rgbvaluecolor)

		E:CoroutineUpdate(E.ValueFunc, E.valueColorUpdateFuncs, data)
	end
end

function E:UpdateFrameTemplate()
	if self.template and not self:IsForbidden() then
		if not (self.ignoreUpdates or self.ignoreFrameTemplates) then
			self:SetTemplate(self.template, self.glossTex, nil, self.forcePixelMode)
		end
	else
		E.frames[self] = nil
	end
end

function E:UpdateUnitframeTemplate()
	if self.template and not self:IsForbidden() then
		if not (self.ignoreUpdates or self.ignoreFrameTemplates) then
			self:SetTemplate(self.template, self.glossTex, nil, self.forcePixelMode, self.isUnitFrameElement)
		end
	else
		E.unitFrameElements[self] = nil
	end
end

function E:UpdateFrameTemplates()
	E:CoroutineUpdate(E.UpdateFrameTemplate, E.frames)
end

function E:UpdateBorderColor(_, data)
	if self.template and not self:IsForbidden() then
		if not (self.ignoreUpdates or self.forcedBorderColors) and (self.template == 'Default' or self.template == 'Transparent') then
			self:SetBackdropBorderColor(data.r, data.g, data.b)
		end
	else
		E.frames[self] = nil
	end
end

function E:UpdateUnitframeBorderColor(_, data)
	if self.template and not self:IsForbidden() then
		if not (self.ignoreUpdates or self.forcedBorderColors) and (self.template == 'Default' or self.template == 'Transparent') then
			self:SetBackdropBorderColor(data.r, data.g, data.b)
		end
	else
		E.unitFrameElements[self] = nil
	end
end

do
	local info = { frames = {}, unitframes = {} }
	function E:UpdateBorderColors()
		info.frames.r, info.frames.g, info.frames.b = unpack(E.media.bordercolor)
		E:CoroutineUpdate(E.UpdateBorderColor, E.frames, info.frames)

		info.unitframes.r, info.unitframes.g, info.unitframes.b = unpack(E.media.unitframeBorderColor)
		E:CoroutineUpdate(E.UpdateUnitframeBorderColor, E.unitFrameElements, info.unitframes)

		if E.Modern and Tooltip.isStyled then
			Tooltip:SetAuraButtonTooltipStyle()
		end
	end
end

function E:UpdateBackdropColor(_, data)
	if self.template and not self:IsForbidden() then
		if not self.ignoreUpdates then
			if self.callbackBackdropColor then
				self:callbackBackdropColor()
			elseif self.template == 'Default' then
				self:SetBackdropColor(data.r, data.g, data.b, self.customBackdropAlpha or data.a)
			elseif self.template == 'Transparent' then
				self:SetBackdropColor(data.transparent.r, data.transparent.g, data.transparent.b, self.customBackdropAlpha or data.transparent.a)
			end
		end
	else
		E.frames[self] = nil
	end
end

function E:UpdateUnitframeBackdropColor(_, data)
	if self.template and not self:IsForbidden() then
		if not self.ignoreUpdates then
			if self.callbackBackdropColor then
				self:callbackBackdropColor()
			elseif self.template == 'Default' then
				self:SetBackdropColor(data.r, data.g, data.b, self.customBackdropAlpha or data.a)
			elseif self.template == 'Transparent' then
				self:SetBackdropColor(data.transparent.r, data.transparent.g, data.transparent.b, self.customBackdropAlpha or data.transparent.a)
			end
		end
	else
		E.unitFrameElements[self] = nil
	end
end

do
	local info = { transparent = {} }
	function E:UpdateBackdropColors()
		info.r, info.g, info.b, info.a = unpack(E.media.backdropcolor)
		info.transparent.r, info.transparent.g, info.transparent.b, info.transparent.a = unpack(E.media.backdropfadecolor)

		E:CoroutineUpdate(E.UpdateBackdropColor, E.frames, info)
		E:CoroutineUpdate(E.UpdateUnitframeBackdropColor, E.unitFrameElements, info)

		if E.Modern and Tooltip.isStyled then
			Tooltip:SetAuraButtonTooltipStyle()
		end
	end
end

function E:UpdateFontTemplate(info)
	self:FontTemplate(info.fontName, info.fontSize, info.fontStyle, true)
end

function E:UpdateFontTemplates()
	E:CoroutineUpdate(E.UpdateFontTemplate, E.texts)
end

function E:RegisterStatusBar(statusBar)
	E.statusBars[statusBar] = true
end

function E:UnregisterStatusBar(statusBar)
	E.statusBars[statusBar] = nil
end

function E:UpdateStatusBars()
	for statusBar in next, E.statusBars do
		if statusBar and statusBar:IsObjectType('StatusBar') then
			statusBar:SetStatusBarTexture(E.media.normTex)
		elseif statusBar and statusBar:IsObjectType('Texture') then
			statusBar:SetTexture(E.media.normTex)
		end
	end
end

do
	local cancel = function(popup)
		DisableAddOn(popup.addon, E.myguid)
		ReloadUI()
	end

	function E:IncompatibleAddOn(addon, module, info)
		local popup = E.PopupDialogs.INCOMPATIBLE_ADDON
		popup.button2 = info.name or module
		popup.button1 = addon
		popup.module = module
		popup.addon = addon
		popup.accept = info.accept
		popup.cancel = info.cancel or cancel

		E:StaticPopup_Show('INCOMPATIBLE_ADDON', popup.button1, popup.button2)
	end
end

function E:IsIncompatible(module, addons)
	for _, addon in next, addons do
		if type(addon) == 'string' then
			local incompatible
			if addon == 'Leatrix_Plus' then
				local db = _G.LeaPlusDB
				incompatible = db and db.MinimapMod == 'On'
			else
				incompatible = E:IsAddOnEnabled(addon)
			end

			if incompatible then
				E:IncompatibleAddOn(addon, module, addons.info)
				return true
			end
		end
	end
end

do
	local ADDONS = {
		ActionBar = {
			info = {
				enabled = function() return E.private.actionbar.enable and not E.IsGamepadActive end,
				accept = function() E.private.actionbar.enable = false; ReloadUI() end,
				name = 'ElvUI ActionBars'
			},
			'Bartender4',
			'Dominos'
		},
		Bags = {
			info = {
				enabled = function() return E.private.bags.enable end,
				accept = function() E.private.bags.enable = false; ReloadUI() end,
				name = 'ElvUI Bags'
			},
			'AdiBags',
			'ArkInventory',
			'Baganator',
			'Bagnon',
			'BetterBags',
			'Sorted'
		},
		Chat = {
			info = {
				enabled = function() return E.private.chat.enable end,
				accept = function() E.private.chat.enable = false; ReloadUI() end,
				name = 'ElvUI Chat'
			},
			'Prat-3.0',
			'Chatter',
			'Chattynator',
			'Glass'
		},
		Cooldown = {
			info = {
				enabled = function() return E.db.cooldown.enable end,
				accept = function() E.db.cooldown.enable = false; ReloadUI() end,
				name = 'ElvUI Cooldown Text'
			},
			'OmniCC'
		},
		NamePlates = {
			info = {
				enabled = function() return E.private.nameplates.enable end,
				accept = function() E.private.nameplates.enable = false; ReloadUI() end,
				name = 'ElvUI NamePlates'
			},
			'TidyPlates',
			'TidyPlates_ThreatPlates',
			'Healers-Have-To-Die',
			'Kui_Nameplates',
			'Plater',
			'Aloft',
			'Platynator'
		},
		Minimap = {
			info = {
				enabled = function() return E.private.general.minimap.enable end,
				accept = function() E.private.general.minimap.enable = false; ReloadUI() end,
				name = 'ElvUI Minimap',
			},
			'Leatrix_Plus', -- has custom check in IsIncompatible
			'SexyMap'
		},
	}

	E.INCOMPATIBLE_ADDONS = ADDONS -- let addons have the ability to alter this list to trigger our popup if they want
	function E:AddIncompatible(module, addonName)
		if ADDONS[module] then
			tinsert(ADDONS[module], addonName)
		else
			print(module, 'is not in the incompatibility list.')
		end
	end

	function E:CheckIncompatible()
		if E.global.ignoreIncompatible then return end

		for module, addons in next, ADDONS do
			local active = addons.info and addons.info.enabled()
			if active and E:IsIncompatible(module, addons) then
				break
			end
		end
	end
end

function E:RemoveEmptySubTables(tbl)
	if type(tbl) ~= 'table' then
		E:Print('Bad argument #1 to \'RemoveEmptySubTables\' (table expected)')
		return
	end

	for k, v in next, tbl do
		if type(v) == 'table' then
			if next(v) == nil then
				tbl[k] = nil
			else
				E:RemoveEmptySubTables(v)
			end
		end
	end
end

--Compare 2 tables and remove duplicate key/value pairs
--param cleanTable : table you want cleaned
--param checkTable : table you want to check against.
--param generatedKeys : table defined in `Distributor.lua` to allow user generated tables to be exported (customTexts, customCurrencies, etc).
--return : a copy of cleanTable with duplicate key/value pairs removed
function E:RemoveTableDuplicates(cleanTable, checkTable, generatedKeys)
	if type(cleanTable) ~= 'table' then
		E:Print('Bad argument #1 to \'RemoveTableDuplicates\' (table expected)')
		return
	end
	if type(checkTable) ~= 'table' then
		E:Print('Bad argument #2 to \'RemoveTableDuplicates\' (table expected)')
		return
	end

	local rtdCleaned = {}
	local keyed = type(generatedKeys) == 'table'
	for option, value in next, cleanTable do
		local default, genTable, genOption = checkTable[option]
		if keyed then genTable = generatedKeys[option] else genOption = generatedKeys end

		-- we only want to add settings which are existing in the default table, unless it's allowed by generatedKeys
		if default ~= nil or (genTable or genOption ~= nil) then
			if type(value) == 'table' and type(default) == 'table' then
				if genOption ~= nil then
					rtdCleaned[option] = E:RemoveTableDuplicates(value, default, genOption)
				else
					rtdCleaned[option] = E:RemoveTableDuplicates(value, default, genTable or nil)
				end
			elseif cleanTable[option] ~= default then
				-- add unique data to our clean table
				rtdCleaned[option] = value
			end
		end
	end

	--Clean out empty sub-tables
	E:RemoveEmptySubTables(rtdCleaned)

	return rtdCleaned
end

--Compare 2 tables and remove blacklisted key/value pairs
--param cleanTable : table you want cleaned
--param blacklistTable : table you want to check against.
--return : a copy of cleanTable with blacklisted key/value pairs removed
function E:FilterTableFromBlacklist(cleanTable, blacklistTable)
	if type(cleanTable) ~= 'table' then
		E:Print('Bad argument #1 to \'FilterTableFromBlacklist\' (table expected)')
		return
	end
	if type(blacklistTable) ~= 'table' then
		E:Print('Bad argument #2 to \'FilterTableFromBlacklist\' (table expected)')
		return
	end

	local tfbCleaned = {}
	for option, value in next, cleanTable do
		if type(value) == 'table' and blacklistTable[option] and type(blacklistTable[option]) == 'table' then
			tfbCleaned[option] = E:FilterTableFromBlacklist(value, blacklistTable[option])
		else
			-- Filter out blacklisted keys
			if blacklistTable[option] ~= true then
				tfbCleaned[option] = value
			end
		end
	end

	--Clean out empty sub-tables
	E:RemoveEmptySubTables(tfbCleaned)

	return tfbCleaned
end

local function KeySort(a, b)
	local A, B = type(a), type(b)

	if A == B then
		if A == 'number' or A == 'string' then
			return a < b
		elseif A == 'boolean' then
			return (a and 1 or 0) > (b and 1 or 0)
		end
	end

	return A < B
end

do	--The code in this function is from WeakAuras, credit goes to Mirrored and the WeakAuras Team
	--Code slightly modified by Simpy, sorting from @sighol
	local function Recurse(tbl, level, ret)
		local tkeys = {}
		for i in next, tbl do tinsert(tkeys, i) end
		sort(tkeys, KeySort)

		for _, i in next, tkeys do
			local v = tbl[i]

			ret = ret..strrep('    ', level)..'['
			if type(i) == 'string' then ret = ret..'"'..i..'"' else ret = ret..i end
			ret = ret..'] = '

			if type(v) == 'number' then
				ret = ret..v..',\n'
			elseif type(v) == 'string' then
				ret = ret..'"'..v:gsub('\\', '\\\\'):gsub('\n', '\\n'):gsub('"', '\\"'):gsub('\124', '\124\124')..'",\n'
			elseif type(v) == 'boolean' then
				if v then ret = ret..'true,\n' else ret = ret..'false,\n' end
			elseif type(v) == 'table' then
				ret = ret..'{\n'
				ret = Recurse(v, level + 1, ret)
				ret = ret..strrep('    ', level)..'},\n'
			else
				ret = ret..'"'..tostring(v)..'",\n'
			end
		end

		return ret
	end

	function E:TableToLuaString(inTable)
		if type(inTable) ~= 'table' then
			E:Print('Invalid argument #1 to E:TableToLuaString (table expected)')
			return
		end

		local ret = '{\n'
		if inTable then ret = Recurse(inTable, 1, ret) end
		ret = ret..'}'

		return ret
	end
end

do	--The code in this function is from WeakAuras, credit goes to Mirrored and the WeakAuras Team
	--Code slightly modified by Simpy, sorting from @sighol
	local lineStructureTable, profileFormat = {}, {
		profile = 'E.db',
		private = 'E.private',
		global = 'E.global',
		filters = 'E.global'
	}

	local function BuildLineStructure(str) -- str is profileText
		for _, v in next, lineStructureTable do
			if type(v) == 'string' then
				str = str..'["'..v..'"]'
			else
				str = str..'['..v..']'
			end
		end

		return str
	end

	local sameLine
	local function Recurse(tbl, ret, profileText)
		local tkeys = {}
		for i in next, tbl do tinsert(tkeys, i) end
		sort(tkeys, KeySort)

		local lineStructure = BuildLineStructure(profileText)
		for _, k in next, tkeys do
			local v = tbl[k]

			if not sameLine then
				ret = ret..lineStructure
			end

			ret = ret..'['

			if type(k) == 'string' then
				ret = ret..'"'..k..'"'
			else
				ret = ret..k
			end

			if type(v) == 'table' then
				tinsert(lineStructureTable, k)
				sameLine = true
				ret = ret..']'
				ret = Recurse(v, ret, profileText)
			else
				sameLine = false
				ret = ret..'] = '

				if type(v) == 'number' then
					ret = ret..v..'\n'
				elseif type(v) == 'string' then
					ret = ret..'"'..v:gsub('\\', '\\\\'):gsub('\n', '\\n'):gsub('"', '\\"'):gsub('\124', '\124\124')..'"\n'
				elseif type(v) == 'boolean' then
					if v then
						ret = ret..'true\n'
					else
						ret = ret..'false\n'
					end
				else
					ret = ret..'"'..tostring(v)..'"\n'
				end
			end
		end

		tremove(lineStructureTable)

		return ret
	end

	function E:ProfileTableToPluginFormat(inTable, profileType)
		local profileText = profileFormat[profileType]
		if not profileText then return end

		wipe(lineStructureTable)

		local ret = ''
		if inTable and profileType then
			sameLine = false
			ret = Recurse(inTable, ret, profileText)
		end

		return ret
	end
end

do	--Split string by multi-character delimiter (the strsplit / string.split function provided by WoW doesn't allow multi-character delimiter)
	local splitTable = {}
	function E:SplitString(str, delim)
		assert(type (delim) == 'string' and strlen(delim) > 0, 'bad delimiter')

		local start = 1
		wipe(splitTable) -- results table

		-- find each instance of a string followed by the delimiter
		while true do
			local pos = strfind(str, delim, start, true) -- plain find
			if not pos then break end

			tinsert(splitTable, sub(str, start, pos - 1))
			start = pos + strlen(delim)
		end -- while

		-- insert final one (after last delimiter)
		tinsert(splitTable, sub(str, start))

		return unpack(splitTable)
	end
end

do
	local SendMessageWaiting -- only allow 1 delay at a time regardless of eventing
	function E:SendMessage()
		if IsInRaid() then
			C_ChatInfo_SendAddonMessage('ELVUI_VERSIONCHK', E.version, (not IsInRaid(LE_PARTY_CATEGORY_HOME) and IsInRaid(LE_PARTY_CATEGORY_INSTANCE)) and 'INSTANCE_CHAT' or 'RAID')
		elseif IsInGroup() then
			C_ChatInfo_SendAddonMessage('ELVUI_VERSIONCHK', E.version, (not IsInGroup(LE_PARTY_CATEGORY_HOME) and IsInGroup(LE_PARTY_CATEGORY_INSTANCE)) and 'INSTANCE_CHAT' or 'PARTY')
		elseif IsInGuild() then
			C_ChatInfo_SendAddonMessage('ELVUI_VERSIONCHK', E.version, 'GUILD')
		end

		SendMessageWaiting = nil
	end

	local SendRecieveGroupSize = 0
	local function SendRecieve(_, event, prefix, message, _, senderOne, senderTwo)
		if event == 'CHAT_MSG_ADDON' then
			if prefix == 'ELVUI_VERSIONCHK' and not E.recievedOutOfDateMessage then
				local sender = (E.Forever or strfind(senderOne, '-', 1, true)) and senderOne or senderTwo
				if not sender or sender == E.mynameString then return end

				local ver, msg = E.version, tonumber(message)

				E.UserList[E:StripMyRealm(sender)] = msg

				if msg and (msg > ver) then -- you're outdated D:
					E:Print(L["ElvUI is out of date. You can download the newest version from tukui.org."])

					if msg and ((msg - ver) >= 0.05) and not InCombatLockdown() then
						E.PopupDialogs.ELVUI_UPDATE_AVAILABLE.text = L["ElvUI is five or more revisions out of date. You can download the newest version from tukui.org."]..format('\n\nSender %s : Version %s', sender, msg)

						E:StaticPopup_Show('ELVUI_UPDATE_AVAILABLE')
					end

					E.recievedOutOfDateMessage = true
				end
			end
		elseif event == 'GROUP_ROSTER_UPDATE' then
			local num = GetNumGroupMembers()
			if num ~= SendRecieveGroupSize then
				if num > 1 and num > SendRecieveGroupSize then
					if not SendMessageWaiting then -- read UpdateAll about why E is packed
						SendMessageWaiting = E:Delay(10, E.SendMessage, E)
					end
				end
				SendRecieveGroupSize = num
			end
		elseif event == 'PLAYER_ENTERING_WORLD' then
			if not SendMessageWaiting then -- read UpdateAll about why E is packed
				SendMessageWaiting = E:Delay(10, E.SendMessage, E)
			end
		end
	end

	_G.C_ChatInfo.RegisterAddonMessagePrefix('ELVUI_VERSIONCHK')

	local f = CreateFrame('Frame')
	f:SetScript('OnEvent', SendRecieve)
	f:RegisterEvent('CHAT_MSG_ADDON')
	f:RegisterEvent('GROUP_ROSTER_UPDATE')
	f:RegisterEvent('PLAYER_ENTERING_WORLD')
end

function E:UpdateStart(skipUpdateDB)
	if not skipUpdateDB then
		E:UpdateDB()
	end

	E:UpdateMoverPositions()
	E:UpdateMedia()
	E:UpdateMediaItems()
	E:UpdateAuraCurves()
	E:UpdateDispelColors()
	E:UpdateCustomClassColors()
	E:UpdateBlizzardFonts()
end

do -- BFA Convert, deprecated..
	local function ConvertAurawatch(spell)
		if spell.sizeOverride then spell.sizeOverride = nil end
		if spell.size then spell.size = nil end

		if not spell.sizeOffset then
			spell.sizeOffset = 0
		end

		if spell.styleOverride then
			spell.style = spell.styleOverride
			spell.styleOverride = nil
		elseif not spell.style then
			spell.style = 'coloredIcon'
		end
	end

	local ttModSwap
	do -- tooltip convert
		local swap = {ALL = 'HIDE',NONE = 'SHOW'}
		ttModSwap = function(val) return swap[val] end
	end

	function E:DBConvertBFA()
		--Fix issue where UIScale was incorrectly stored as string
		E.global.general.UIScale = tonumber(E.global.general.UIScale)

		--Not sure how this one happens, but prevent it in any case
		if E.global.general.UIScale <= 0 then
			E.global.general.UIScale = G.general.UIScale
		end

		--Combat & Resting Icon options update
		if E.db.unitframe.units.player.combatIcon ~= nil then
			E.db.unitframe.units.player.CombatIcon.enable = E.db.unitframe.units.player.combatIcon
			E.db.unitframe.units.player.combatIcon = nil
		end
		if E.db.unitframe.units.player.restIcon ~= nil then
			E.db.unitframe.units.player.RestIcon.enable = E.db.unitframe.units.player.restIcon
			E.db.unitframe.units.player.restIcon = nil
		end

		-- [Fader] Combat Fade options for Player
		if E.db.unitframe.units.player.combatfade ~= nil then
			local enabled = E.db.unitframe.units.player.combatfade
			E.db.unitframe.units.player.fader.enable = enabled

			if enabled then -- use the old min alpha too
				E.db.unitframe.units.player.fader.minAlpha = 0
			end

			E.db.unitframe.units.player.combatfade = nil
		end

		-- [Fader] Range check options for Units
		do
			local outsideAlpha
			if E.db.unitframe.OORAlpha ~= nil then
				outsideAlpha = E.db.unitframe.OORAlpha
				E.db.unitframe.OORAlpha = nil
			end

			for _, unit in next, {'target','targettarget','targettargettarget','focus','focustarget','pet','pettarget','boss','arena','party','raid1','raid2','raid3','raidpet','tank','assist'} do
				if E.db.unitframe.units[unit].rangeCheck ~= nil then
					local enabled = E.db.unitframe.units[unit].rangeCheck
					E.db.unitframe.units[unit].fader.enable = enabled
					E.db.unitframe.units[unit].fader.range = enabled

					if outsideAlpha then
						E.db.unitframe.units[unit].fader.minAlpha = outsideAlpha
					end

					E.db.unitframe.units[unit].rangeCheck = nil
				end
			end
		end

		if E.db.nameplates.lowHealthThreshold > 0.8 then
			E.db.nameplates.lowHealthThreshold = 0.8
		end

		--Removed additional table in nameplate filters cause it was basically useless
		for _, unit in next, {'PLAYER','FRIENDLY_PLAYER','ENEMY_PLAYER','FRIENDLY_NPC','ENEMY_NPC'} do
			if E.db.nameplates.units[unit].buffs and E.db.nameplates.units[unit].buffs.filters ~= nil then
				E.db.nameplates.units[unit].buffs.minDuration = E.db.nameplates.units[unit].buffs.filters.minDuration or P.nameplates.units[unit].buffs.minDuration
				E.db.nameplates.units[unit].buffs.maxDuration = E.db.nameplates.units[unit].buffs.filters.maxDuration or P.nameplates.units[unit].buffs.maxDuration
				E.db.nameplates.units[unit].buffs.priority = E.db.nameplates.units[unit].buffs.filters.priority or P.nameplates.units[unit].buffs.priority
				E.db.nameplates.units[unit].buffs.filters = nil
			end
			if E.db.nameplates.units[unit].debuffs and E.db.nameplates.units[unit].debuffs.filters ~= nil then
				E.db.nameplates.units[unit].debuffs.minDuration = E.db.nameplates.units[unit].debuffs.filters.minDuration or P.nameplates.units[unit].debuffs.minDuration
				E.db.nameplates.units[unit].debuffs.maxDuration = E.db.nameplates.units[unit].debuffs.filters.maxDuration or P.nameplates.units[unit].debuffs.maxDuration
				E.db.nameplates.units[unit].debuffs.priority = E.db.nameplates.units[unit].debuffs.filters.priority or P.nameplates.units[unit].debuffs.priority
				E.db.nameplates.units[unit].debuffs.filters = nil
			end
		end

		--Convert cropIcon to tristate
		local cropIcon = E.db.general.cropIcon
		if type(cropIcon) == 'boolean' then
			E.db.general.cropIcon = (cropIcon and 2) or 0
		end

		--Vendor Greys option is now in bags table
		if E.db.general.vendorGrays ~= nil then
			E.db.bags.vendorGrays.enable = E.db.general.vendorGrays
			E.db.general.vendorGraysDetails = nil
			E.db.general.vendorGrays = nil
		end

		--Heal Prediction is now a table instead of a bool
		for _, unit in next, {'player','target','focus','pet','arena','party','raid1','raid2','raid3','raidpet'} do
			if type(E.db.unitframe.units[unit].healPrediction) ~= 'table' then
				local enabled = E.db.unitframe.units[unit].healPrediction
				E.db.unitframe.units[unit].healPrediction = {}
				E.db.unitframe.units[unit].healPrediction.enable = enabled
			else
				local healPrediction = E.db.unitframe.units[unit].healPrediction
				if healPrediction.reversedAbsorbs ~= nil then -- convert the newer setting if it existed
					healPrediction.reversedAbsorbs = nil
					healPrediction.absorbStyle = 'REVERSED'

					-- clear extras
					healPrediction.showAbsorbAmount = nil
					healPrediction.showOverAbsorbs = nil
				elseif healPrediction.showAbsorbAmount ~= nil then -- convert the old setting into the new wrapped setting
					healPrediction.showAbsorbAmount = nil
					healPrediction.absorbStyle = 'WRAPPED'

					-- clear extras
					healPrediction.showOverAbsorbs = nil
				elseif healPrediction.showOverAbsorbs ~= nil then -- convert the over absorb toggle into the new setting
					healPrediction.absorbStyle = 'NORMAL'
					healPrediction.showOverAbsorbs = nil
				end
			end
		end

		--Tooltip FactionColors Setting
		for i = 1, 8 do
			local oldTable = E.db.tooltip.factionColors[''..i]
			if oldTable then
				local newTable = E:CopyTable({}, P.tooltip.factionColors[i]) -- import full table
				E.db.tooltip.factionColors[i] = E:CopyTable(newTable, oldTable)
				E.db.tooltip.factionColors[''..i] = nil
			end
		end

		-- Wipe some old variables off profiles
		if E.global.uiScaleInformed then E.global.uiScaleInformed = nil end
		if E.global.nameplatesResetInformed then E.global.nameplatesResetInformed = nil end
		if E.global.userInformedNewChanges1 then E.global.userInformedNewChanges1 = nil end

		-- cvar nameplate visibility stuff
		if E.db.nameplates.visibility.nameplateShowAll ~= nil then
			E.db.nameplates.visibility.showAll = E.db.nameplates.visibility.nameplateShowAll
			E.db.nameplates.visibility.nameplateShowAll = nil
		end
		if E.db.nameplates.units.FRIENDLY_NPC.showAlways ~= nil then
			E.db.nameplates.visibility.friendly.npcs = E.db.nameplates.units.FRIENDLY_NPC.showAlways
			E.db.nameplates.units.FRIENDLY_NPC.showAlways = nil
		end
		if E.db.nameplates.units.FRIENDLY_PLAYER.minions ~= nil then
			E.db.nameplates.visibility.friendly.minions = E.db.nameplates.units.FRIENDLY_PLAYER.minions
			E.db.nameplates.units.FRIENDLY_PLAYER.minions = nil
		end
		if E.db.nameplates.units.ENEMY_NPC.minors ~= nil then
			E.db.nameplates.visibility.enemy.minus = E.db.nameplates.units.ENEMY_NPC.minors
			E.db.nameplates.units.ENEMY_NPC.minors = nil
		end
		if E.db.nameplates.units.ENEMY_PLAYER.minions ~= nil or E.db.nameplates.units.ENEMY_NPC.minions ~= nil then
			E.db.nameplates.visibility.enemy.minions = E.db.nameplates.units.ENEMY_PLAYER.minions or E.db.nameplates.units.ENEMY_NPC.minions
			E.db.nameplates.units.ENEMY_PLAYER.minions = nil
			E.db.nameplates.units.ENEMY_NPC.minions = nil
		end

		-- removed override stuff from aurawatch
		if E.global.unitframe.buffwatch then
			for _, spells in next, E.global.unitframe.buffwatch do
				for _, spell in next, spells do
					ConvertAurawatch(spell)
				end
			end
		end

		if E.db.unitframe.filters.buffwatch then
			for _, spell in next, E.db.unitframe.filters.buffwatch do
				ConvertAurawatch(spell)
			end
		end

		-- fix aurabars colors
		local auraBarColors = E.global.unitframe.AuraBarColors
		for spell, info in next, auraBarColors do
			if type(spell) == 'string' then
				local _, _, _, _, _, _, spellID = E:GetSpellInfo(spell)
				if spellID and not auraBarColors[spellID] then
					auraBarColors[spellID] = info
					auraBarColors[spell] = nil
					spell = spellID
				end
			end

			if type(info) == 'boolean' then
				auraBarColors[spell] = { color = { r = 1, g = 1, b = 1, a = 1 }, enable = info }
			elseif type(info) == 'table' then
				if info.r or info.g or info.b then
					auraBarColors[spell] = { color = { r = info.r or 1, g = info.g or 1, b = info.b or 1 }, enable = true }
				elseif info.color then -- azil created a void hole, delete it -x-
					if info.color.color then info.color.color = nil end
					if info.color.enable then info.color.enable = nil end
					if info.color.a then info.color.a = nil end -- alpha isnt supported by this
				end
			end
		end

		if E.db.unitframe.colors.debuffHighlight.blendMode == 'MOD' then
			E.db.unitframe.colors.debuffHighlight.blendMode = P.unitframe.colors.debuffHighlight.blendMode
		end

		do -- tooltip modifier code was dumb, change it but keep the past setting
			local swap = ttModSwap(E.db.tooltip.modifierID)
			if swap then E.db.tooltip.modifierID = swap end

			swap = ttModSwap(E.db.tooltip.visibility.bags)
			if swap then E.db.tooltip.visibility.bags = swap end

			swap = ttModSwap(E.db.tooltip.visibility.unitFrames)
			if swap then E.db.tooltip.visibility.unitFrames = swap end

			swap = ttModSwap(E.db.tooltip.visibility.actionbars)
			if swap then E.db.tooltip.visibility.actionbars = swap end

			swap = ttModSwap(E.db.tooltip.visibility.combatOverride)
			if swap then E.db.tooltip.visibility.combatOverride = swap end

			-- remove the old combat variable and just use the mod since it supports show/hide states
			local hideInCombat = E.db.tooltip.visibility.combat
			if hideInCombat ~= nil then
				E.db.tooltip.visibility.combat = nil

				local override = E.db.tooltip.visibility.combatOverride
				if hideInCombat and (override ~= 'SHIFT' and override ~= 'CTRL' and override ~= 'ALT') then -- wouldve been NONE but now it would be HIDE
					E.db.tooltip.visibility.combatOverride = 'HIDE'
				end
			end
		end
	end
end

function E:DBConvertSL()
	if E.private.skins.cleanBossButton ~= nil then
		E.db.actionbar.extraActionButton.clean = E.private.skins.cleanBossButton
		E.private.skins.cleanBossButton = nil
	end

	if E.global.nameplate then
		E:CopyTable(E.global.nameplates, E.global.nameplate)
		E.global.nameplate = nil
	end

	if E.global.unitframe.DebuffHighlightColors then
		E:CopyTable(E.global.unitframe.AuraHighlightColors, E.global.unitframe.DebuffHighlightColors)
		E.global.unitframe.DebuffHighlightColors = nil
	end

	if E.db.unitframe.filters.buffwatch then
		E.db.unitframe.filters.aurawatch = E:CopyTable({}, E.db.unitframe.filters.buffwatch)
		E.db.unitframe.filters.buffwatch = nil
	end

	if E.global.unitframe.buffwatch then
		E:CopyTable(E.global.unitframe.aurawatch, E.global.unitframe.buffwatch)
		E.global.unitframe.buffwatch = nil
	end

	-- ActionBar 12.18 changes
	for i = 1, 10 do
		local bar = E.db.actionbar['bar'..i]
		if bar.buttonsize then
			bar.buttonSize = bar.buttonsize
			bar.buttonsize = nil
		end
		if bar.buttonspacing then
			bar.buttonSpacing = bar.buttonspacing
			bar.buttonspacing = nil
		end
	end
	if E.db.actionbar.barPet.buttonsize then
		E.db.actionbar.barPet.buttonSize = E.db.actionbar.barPet.buttonsize
		E.db.actionbar.barPet.buttonsize = nil
	end
	if E.db.actionbar.stanceBar.buttonsize then
		E.db.actionbar.stanceBar.buttonSize = E.db.actionbar.stanceBar.buttonsize
		E.db.actionbar.stanceBar.buttonsize = nil
	end
	if E.db.actionbar.barPet.buttonspacing then
		E.db.actionbar.barPet.buttonSpacing = E.db.actionbar.barPet.buttonspacing
		E.db.actionbar.barPet.buttonspacing = nil
	end
	if E.db.actionbar.stanceBar.buttonspacing then
		E.db.actionbar.stanceBar.buttonSpacing = E.db.actionbar.stanceBar.buttonspacing
		E.db.actionbar.stanceBar.buttonspacing = nil
	end

	-- Convert Pages
	if E.db.actionbar.convertPages then
		E.db.convertPages = E.db.actionbar.convertPages
		E.db.actionbar.convertPages = nil
	end

	if not E.db.convertPages then
		local bar2, bar3, bar5, bar6 = E.db.actionbar.bar2, E.db.actionbar.bar3, E.db.actionbar.bar5, E.db.actionbar.bar6
		E.db.actionbar.bar2, E.db.actionbar.bar3, E.db.actionbar.bar5, E.db.actionbar.bar6 = E:CopyTable({}, bar6), E:CopyTable({}, bar5), E:CopyTable({}, bar2), E:CopyTable({}, bar3)

		if E.db.movers then
			local bar2mover, bar3mover, bar5mover, bar6mover = E.db.movers.ElvAB_2, E.db.movers.ElvAB_3, E.db.movers.ElvAB_5, E.db.movers.ElvAB_6
			if bar6mover == 'BOTTOM,ElvUI_Bar2,TOP,0,2' then bar6mover = ActionBars.barDefaults.bar2.position end
			E.db.movers.ElvAB_2, E.db.movers.ElvAB_3, E.db.movers.ElvAB_5, E.db.movers.ElvAB_6 = bar6mover, bar5mover, bar2mover, bar3mover
		end

		E.db.convertPages = true
	end

	-- UnitFrame
	if E.db.unitframe.units.party.groupBy == 'ROLE2' or E.db.unitframe.units.party.groupBy == 'CLASSROLE' then
		E.db.unitframe.units.party.groupBy = 'ROLE'
	end
	if E.db.unitframe.units.raid and (E.db.unitframe.units.raid.groupBy == 'ROLE2' or E.db.unitframe.units.raid.groupBy == 'CLASSROLE') then
		E.db.unitframe.units.raid.groupBy = 'ROLE'
	end
	if E.db.unitframe.units.raid40 and (E.db.unitframe.units.raid40.groupBy == 'ROLE2' or E.db.unitframe.units.raid40.groupBy == 'CLASSROLE') then
		E.db.unitframe.units.raid40.groupBy = 'ROLE'
	end
	if E.db.unitframe.units.raidpet.groupBy == 'ROLE2' or E.db.unitframe.units.raidpet.groupBy == 'CLASSROLE' then
		E.db.unitframe.units.raidpet.groupBy = 'ROLE'
	end

	for name, infoTable in next, G.unitframe.aurafilters do -- cause people change things they aren't supposed to.
		if E.global.unitframe.aurafilters[name] and E.global.unitframe.aurafilters[name].type ~= infoTable.type then
			E.global.unitframe.aurafilters[name].type = infoTable.type
		end
	end

	-- rune convert
	for _, data in next, {E.db.unitframe.colors.classResources.DEATHKNIGHT, E.db.nameplates.colors.classResources.DEATHKNIGHT} do
		if data.r or data.g or data.b then
			data[0].r, data[0].g, data[0].b = data.r, data.g, data.b
			data.r, data.g, data.b = nil, nil, nil
		end
	end

	-- raid 1-3 converts
	E.db.unitframe.smartRaidFilter = nil

	if E.db.unitframe.units.raid then
		E.db.unitframe.units.raid.visibility = nil
		E.db.unitframe.units.raid.enable = nil
		E:CopyTable(E.db.unitframe.units.raid1, E.db.unitframe.units.raid)
		E.db.unitframe.units.raid = nil
	end

	if E.db.unitframe.units.raid40 then
		E.db.unitframe.units.raid40.visibility = nil
		E.db.unitframe.units.raid40.enable = nil
		E:CopyTable(E.db.unitframe.units.raid3, E.db.unitframe.units.raid40)
		E.db.unitframe.units.raid40 = nil
	end

	if E.db.movers and E.db.movers.ElvUF_RaidMover then
		E.db.movers.ElvUF_Raid1Mover = E.db.movers.ElvUF_RaidMover
		E.db.movers.ElvUF_RaidMover = nil
	end
	if E.db.movers and E.db.movers.ElvUF_Raid40Mover then
		E.db.movers.ElvUF_Raid3Mover = E.db.movers.ElvUF_Raid40Mover
		E.db.movers.ElvUF_Raid40Mover = nil
	end

	-- new multiple ranks aura indicator
	local auraConvert = E.global.unitframe.aurawatch[E.myclass]
	if auraConvert then
		for auraID in next, auraConvert do
			if E.Filters.Included[auraID] then
				auraConvert[auraID] = nil
			end
		end
	end
end

function E:DBConvertDF()
	local currency = E.global.datatexts.customCurrencies
	if currency then
		for id, data in next, E.global.datatexts.customCurrencies do
			local info = {
				name = data.NAME or nil,
				showMax = data.SHOW_MAX or nil,
				currencyTooltip = data.DISPLAY_IN_MAIN_TOOLTIP or nil,
				nameStyle = data.DISPLAY_STYLE and (strfind(data.DISPLAY_STYLE, 'ABBR') and 'abbr' or strfind(data.DISPLAY_STYLE, 'TEXT') and 'full' or 'none') or nil
			}

			if next(info) then
				E.global.datatexts.customCurrencies[id] = info
			end
		end
	end

	if E.private.general.gameMenuScale ~= nil then
		E.db.general.gameMenuScale = E.private.general.gameMenuScale
		E.private.general.gameMenuScale = nil
	end
end

function E:DBConvertTWW()
	-- tooltip item count to be more optional
	local itemCount = E.db.tooltip.itemCount
	if type(itemCount) == 'string' then
		local db = E:CopyTable({}, P.tooltip.itemCount)
		if itemCount == 'BAGS_ONLY' then
			db.bags = true
			db.bank = false
		elseif itemCount == 'BANK_ONLY' then
			db.bags = false
			db.bank = true
		elseif itemCount == 'BOTH' then
			db.bags = true
			db.bank = true
		elseif itemCount == 'NONE' then
			db.bags = false
			db.bank = false
		end

		E.db.tooltip.itemCount = db
	end

	local healthBreak = E.db.unitframe.colors.healthBreak
	local onlyLow = healthBreak.onlyLow
	if onlyLow ~= nil then
		healthBreak.onlyLow = nil

		if onlyLow then
			healthBreak.threshold.bad = true
			healthBreak.threshold.neutral = false
			healthBreak.threshold.good = false
		end
	end

	-- soulshard convert
	for _, data in next, { E.db.unitframe.colors.classResources.WARLOCK, E.db.nameplates.colors.classResources.WARLOCK } do
		if data.r or data.g or data.b then
			data.SOUL_SHARDS.r, data.SOUL_SHARDS.g, data.SOUL_SHARDS.b = data.r, data.g, data.b
			data.r, data.g, data.b = nil, nil, nil
		end
	end

	-- mage resource convert
	for _, data in next, { E.db.unitframe.colors.classResources.MAGE, E.db.nameplates.colors.classResources.MAGE } do
		if data.r or data.g or data.b then
			data.ARCANE_CHARGES.r, data.ARCANE_CHARGES.g, data.ARCANE_CHARGES.b = data.r, data.g, data.b
			data.r, data.g, data.b = nil, nil, nil
		end
	end

	-- hide text -> hide name & hide time
	for _, unit in next, {'player','target','focus','pet','boss','arena','party'} do
		local db = E.db.unitframe.units[unit].castbar
		local previous = db.hidetext
		if previous ~= nil then
			db.hideName = previous
			db.hideTime = previous

			db.hidetext = nil
		end
	end
end

function E:DBConvertMN()
	local split = E.db.bags.split
	if split then -- warband index was moved from 12-16 to 15-19
		local db = E.db.bags.splitContainer

		for id = 12, 16 do
			local oldKey = 'warband'..id
			local oldValue = split[oldKey]
			if oldValue ~= nil then
				db['warband'..(id + 3)] = oldValue -- convert to new ID
				split[oldKey] = nil -- remove the old entry
			end
		end

		E:CopyTable(db, split)

		E.db.bags.split = nil
	end
end

function E:DBConvertDev()
	if not ElvCharacterDB.ConvertKeybindings then
		E:ConvertActionBarKeybinds()
		ElvCharacterDB.ConvertKeybindings = true
	end
end

function E:UpdateDB()
	E.private = E.charSettings.profile -- E.privateVars.profile / V
	E.global = E.data.global -- E.DF.global / G
	E.db = E.data.profile -- E.DF.profile / P

	E:DBConversions()
	E:SetupDB()

	-- default the non thing pixel border color to 191919, otherwise its 000000
	if not E.PixelMode then P.general.bordercolor = { r = 0.1, g = 0.1, b = 0.1, a = 1 } end
	if not E.db.unitframe.thinBorders then P.unitframe.colors.borderColor = { r = 0.1, g = 0.1, b = 0.1, a = 1 } end
end

function E:UpdateMoverPositions()
	--The mover is positioned before it is resized, which causes issues for unitframes
	--Allow movers to be 'pushed' outside the screen, when they are resized they should be back in the screen area.
	--We set movers to be clamped again at the bottom of this function.
	E:SetMoversClampedToScreen(false)
	E:SetMoversPositions()
end

function E:UpdateUnitFrames()
	UnitFrames:Update_AllFrames()
end

function E:UpdateMediaItems()
	E:UpdateFrameTemplates()
	E:UpdateStatusBars()
end

function E:UpdateLayout()
	Layout:ToggleChatPanels()
	Layout:UpdateBottomPanel()
	Layout:UpdateTopPanel()
	Layout:SetDataPanelStyle()
end

function E:UpdateActionBars()
	ActionBars:ToggleCooldownOptions()
	ActionBars:UpdateButtonSettings()
	ActionBars:UpdateMicroButtons()

	if E.Retail or E.Mists then
		ActionBars:UpdateExtraButtons()
	end
end

function E:UpdateNamePlates()
	NamePlates:ConfigureAll()
end

function E:UpdateTooltip()
	Tooltip:SetTooltipFonts()
end

function E:UpdateBags()
	Bags:SizeAndPositionBagBar()
	Bags:UpdateItemDisplay()
	Bags:UpdateLayouts()
end

function E:UpdateChat()
	Chat:SetupChat()
	Chat:UpdateEditboxAnchors()
end

function E:UpdateDataBars()
	DataBars:ToggleAll()
	DataBars:UpdateAll()
end

function E:UpdateDataTexts()
	DataTexts:LoadDataTexts()
end

function E:UpdateMinimap()
	Minimap:UpdateSettings()
end

function E:UpdateAuras()
	if Auras.BuffFrame then Auras:UpdateHeader(Auras.BuffFrame) end
	if Auras.DebuffFrame then Auras:UpdateHeader(Auras.DebuffFrame) end
end

function E:UpdateMisc()
	AFK:Toggle()

	if E.Modern then
		TotemTracker:PositionAndSize()
	elseif E.Wrath then
		ActionBars:PositionAndSizeTotemBar()
	end
end

function E:UpdateEnd()
	if E.RefreshGUI then
		E:RefreshGUI()
	end

	E:SetMoversClampedToScreen(true) -- Go back to using clamp after resizing has taken place.

	if not E.private.install_complete then
		E:Install()
	end
end

function E:UpdateAll()
	E:UpdateStart()

	-- pack E for two reasons:
	-- 1) incase self needs to be E
	-- 2) SecureHook can cause failure (for plugins)

	E:Delay(0.02, E.UpdateLayout, E)
	E:Delay(0.04, E.UpdateDataBars, E)
	E:Delay(0.06, E.UpdateDataTexts, E)

	if Auras.BuffFrame or Auras.DebuffFrame then
		E:Delay(0.08, E.UpdateAuras, E)
	end

	if ActionBars.Initialized then
		E:Delay(0.10, E.UpdateActionBars, E)
	end

	if NamePlates.Initialized then
		E:Delay(0.12, E.UpdateNamePlates, E)
	end

	if Bags.Initialized then
		E:Delay(0.14, E.UpdateBags, E)
	end

	if Chat.Initialized then
		E:Delay(0.16, E.UpdateChat, E)
	end

	if Tooltip.Initialized then
		E:Delay(0.18, E.UpdateTooltip, E)
	end

	if Minimap.Initialized then
		E:Delay(0.20, E.UpdateMinimap, E)
	end

	if UnitFrames.Initialized then
		E:Delay(0.22, E.UpdateUnitFrames, E)
	end

	E:Delay(0.24, E.UpdateMisc, E)
	E:Delay(0.26, E.UpdateEnd, E)
end

function E:CreateFonts()
	local big = E:GenerateFontFamily('ElvUIFontBig', E.Media.Fonts.Expressway, 15)
	local normal = E:GenerateFontFamily('ElvUIFontNormal', E.Media.Fonts.Expressway, 13)
	local small = E:GenerateFontFamily('ElvUIFontSmall', E.Media.Fonts.Expressway, 11)

	local style = '' -- empty string is alpha 1
	E:SetFontShadow(big, style, true)
	E:SetFontShadow(normal, style, true)
	E:SetFontShadow(small, style, true)
end

do
	E.ObjectEventTable, E.ObjectEventFrame = {}, CreateFrame('Frame')
	local eventFrame, eventTable = E.ObjectEventFrame, E.ObjectEventTable

	eventFrame:SetScript('OnEvent', function(_, event, ...)
		local objs = eventTable[event]
		if objs then
			for object, funcs in next, objs do
				for _, func in next, funcs do
					func(object, event, ...)
				end
			end
		end
	end)

	function E:HasFunctionForObject(event, object, func)
		if not (event and object and func) then
			E:Print('Error. Usage: HasFunctionForObject(event, object, func)')
			return
		end

		local objs = eventTable[event]
		local funcs = objs and objs[object]
		return funcs and tContains(funcs, func)
	end

	function E:IsEventRegisteredForObject(event, object)
		if not (event and object) then
			E:Print('Error. Usage: IsEventRegisteredForObject(event, object)')
			return
		end

		local objs = eventTable[event]
		local funcs = objs and objs[object]
		return funcs ~= nil, funcs
	end

	--- Registers specified event and adds specified func to be called for the specified object.
	-- Unless all parameters are supplied it will not register.
	-- If the specified object has already been registered for the specified event
	-- then it will just add the specified func to a table of functions that should be called.
	-- When a registered event is triggered, then the registered function is called with
	-- the object as first parameter, then event, and then all the parameters for the event itself.
	-- @param event The event you want to register.
	-- @param object The object you want to register the event for.
	-- @param func The function you want executed for this object.
	function E:RegisterEventForObject(event, object, func)
		if not (event and object and func) then
			E:Print('Error. Usage: RegisterEventForObject(event, object, func)')
			return
		end

		local objs = eventTable[event]
		if not objs then
			objs = {}
			eventTable[event] = objs
			pcall(eventFrame.RegisterEvent, eventFrame, event)
		end

		local funcs = objs[object]
		if not funcs then
			objs[object] = {func}
		elseif not tContains(funcs, func) then
			tinsert(funcs, func)
		end
	end

	--- Unregisters specified function for the specified object on the specified event.
	-- Unless all parameters are supplied it will not unregister.
	-- @param event The event you want to unregister an object from.
	-- @param object The object you want to unregister a func from.
	-- @param func The function you want unregistered for the object.
	function E:UnregisterEventForObject(event, object, func)
		if not (event and object and func) then
			E:Print('Error. Usage: UnregisterEventForObject(event, object, func)')
			return
		end

		local objs = eventTable[event]
		local funcs = objs and objs[object]
		if funcs then
			for index, fnc in next, funcs do
				if func == fnc then
					tremove(funcs, index)
					break
				end
			end

			if #funcs == 0 then
				objs[object] = nil
			end

			if not next(objs) then
				eventFrame:UnregisterEvent(event)
				eventTable[event] = nil
			end
		end
	end

	function E:UnregisterAllEventsForObject(object, func)
		if not (object and func) then
			E:Print('Error. Usage: UnregisterAllEventsForObject(object, func)')
			return
		end

		for event in next, eventTable do
			if E:IsEventRegisteredForObject(event, object) then
				E:UnregisterEventForObject(event, object, func)
			end
		end
	end
end

function E:ResetUI(...)
	if E:AlertCombat() then return end

	if ... == '' or ... == ' ' or ... == nil then
		E:StaticPopup_Show('RESETUI_CHECK')
		return
	end

	E:ResetMovers(...)
end

do
	function E:ErrorHandler()
		local handler = _G.geterrorhandler()
		if handler then
			return handler(self)
		end
	end

	function E:CallLoadFunc(func, ...)
		return xpcall(func, E.ErrorHandler, ...)
	end
end

function E:CallLoadedModule(obj, silent, object, index)
	local name, func = obj.name, obj.func

	local module = name and E:GetModule(name, silent)
	if not module then return end

	if func and type(func) == 'string' then
		E:CallLoadFunc(module[func], module)
	elseif func and type(func) == 'function' then
		E:CallLoadFunc(func, module)
	elseif module.Initialize then
		E:CallLoadFunc(module.Initialize, module)
	end

	if object and index then
		object[index] = nil
	end
end

function E:RegisterInitialModule(name, func)
	tinsert(E.RegisteredInitialModules, { name = name, func = func })
end

do
	local loaded = {}
	function E:RegisterModule(name, func)
		if E.Initialized then
			loaded.name = name
			loaded.func = func

			E:CallLoadedModule(loaded)
		else
			tinsert(E.RegisteredModules, { name = name, func = func })
		end
	end
end

function E:InitializeInitialModules()
	for index, object in next, E.RegisteredInitialModules do
		E:CallLoadedModule(object, true, E.RegisteredInitialModules, index)
	end
end

function E:InitializeModules()
	for index, object in next, E.RegisteredModules do
		E:CallLoadedModule(object, true, E.RegisteredModules, index)
	end
end

function E:DBConversions()
	-- release converts, only one call per version
	if E.db.dbConverted ~= E.version then
		E.db.dbConverted = E.version

		E:DBConvertBFA()
		E:DBConvertSL()
		E:DBConvertDF()
		E:DBConvertTWW()
		E:DBConvertMN()
	end

	-- development convert always
	E:DBConvertDev()
end

function E:ConvertActionBarKeybinds()
	for oldcmd, newcmd in next, { ELVUIBAR6BUTTON = 'ELVUIBAR2BUTTON', EXTRABAR7BUTTON = 'ELVUIBAR7BUTTON', EXTRABAR8BUTTON = 'ELVUIBAR8BUTTON', EXTRABAR9BUTTON = 'ELVUIBAR9BUTTON', EXTRABAR10BUTTON = 'ELVUIBAR10BUTTON' } do
		for i = 1, 12 do
			local oldkey, newkey = format('%s%d', oldcmd, i), format('%s%d', newcmd, i)
			for _, key in next, { GetBindingKey(oldkey) } do
				SetBinding(key, newkey)
			end
		end
	end

	local cur = GetCurrentBindingSet()
	if cur and cur > 0 then
		SaveBindings(cur)
	end
end

function E:OnEnable()
	E:Initialize()
end

function E:Initialize()
	E:InitDB()

	E.myspec = GetSpecialization()
	E.TimerunningID = PlayerGetTimerunningSeasonID and PlayerGetTimerunningSeasonID()

	E:CreateFonts()
	E:UIScale()
	E:LoadStaticPopups()

	if not E.Classic or (E.ClassicSOD or E.ClassicAnniv or E.ClassicAnnivHC) then
		E.Libs.DualSpec:EnhanceDatabase(E.data, 'ElvUI')
	end

	if E.OtherAddons.Tukui then
		E:StaticPopup_Show('TUKUI_ELVUI_INCOMPATIBLE')
	else
		E:UpdateMedia()
		E:UpdateAuraCurves()
		E:UpdateDispelColors()
		E:UpdateCustomClassColors()
		E:UpdateBlizzardFonts()
		E:UpdateCurves()
		E:BuildPrefixValues()
		E:BuildAbbreviateConfigs()
		E:LoadAPI()
		E:LoadCommands()
		E:InitializeModules()
		E:LoadMovers()

		E.Initialized = true

		if E.Modern then
			E:Tutorials()
		end

		if E.db.general.tagUpdateRate then
			E:TagUpdateRate(E.db.general.tagUpdateRate)
		end

		if E.db.general.smoothingAmount then
			E:SetSmoothingAmount(E.db.general.smoothingAmount)
		end

		if not E.private.install_complete then
			E:Install()
		end

		if E.version ~= E.Libs.version then
			E.updateRequestTriggered = true
			E:StaticPopup_Show('UPDATE_REQUEST')
		end

		if GetCVarBool('taintLog') then
			E:StaticPopup_Show('TAINT_LOG')
		elseif GetCVarBool('scriptProfile') and not E.OtherAddons.ElvUI_CPU then
			E:StaticPopup_Show('SCRIPT_PROFILE')
		end

		if E.db.general.loginmessage then
			local msg, _ = format(L["LOGIN_MSG"], E.versionString)

			if Chat.Initialized then -- setup the link
				_, msg = Chat:FindURL('CHAT_MSG_DUMMY', msg)
			end

			print(msg)
			print(L["LOGIN_MSG_HELP"])
		end
	end
end
