local E, L, V, P, G = unpack(ElvUI)
local B = E:GetModule('Bags')
local AB = E:GetModule('ActionBars')
local S = E:GetModule('Skins')

local _G = _G
local gsub = gsub
local ipairs = ipairs
local tinsert = tinsert
local hooksecurefunc = hooksecurefunc

local CreateFrame = CreateFrame
local GameTooltip = GameTooltip
local GetKeyRingSize = GetKeyRingSize
local IsKeyRingEnabled = C_ActionBar.ShouldShowKeyring or IsKeyRingEnabled
local IsModifiedClick = IsModifiedClick
local PutItemInBackpack = PutItemInBackpack
local InCombatLockdown = InCombatLockdown
local RegisterStateDriver = RegisterStateDriver
local CalculateTotalNumberOfFreeBagSlots = C_Container.CalculateTotalNumberOfFreeBagSlots

local NUM_BAG_FRAMES = NUM_BAG_FRAMES or 4
local KEYRING_CONTAINER = Enum.BagIndex.Keyring
local BACKPACK_CONTAINER = Enum.BagIndex.Backpack

local commandNames = {
	[-1] = 'TOGGLEBACKPACK',
	[0] = 'TOGGLEBAG4',
	'TOGGLEBAG3',	-- 1
	'TOGGLEBAG2',	-- 2
	'TOGGLEBAG1'	-- 3
}

function B:BagBar_OnEnter()
	return E.db.bags.bagBar.mouseover and E:UIFrameFadeIn(B.BagBar, 0.2, B.BagBar:GetAlpha(), 1)
end

function B:BagBar_OnLeave()
	return E.db.bags.bagBar.mouseover and E:UIFrameFadeOut(B.BagBar, 0.2, B.BagBar:GetAlpha(), 0)
end

function B:BagButton_OnEnter()
	-- bag keybind support from actionbar module
	if E.private.actionbar.enable then
		AB:BindUpdate(self)
	end

	if not E.db.bags.bagBar.justBackpack and B.BagFrame and B:IsBagShown(self.BagID) then
		B:SetSlotAlphaForBag(B.BagFrame, self.BagID)
	end

	B:BagBar_OnEnter()
end

function B:BagButton_OnLeave()
	if not E.db.bags.bagBar.justBackpack and B.BagFrame then
		B:ResetSlotAlphaForBags(B.BagFrame)
	end

	B:BagBar_OnLeave()
end

function B:KeyRing_OnEnter()
	if not GameTooltip:IsForbidden() then
		GameTooltip:SetOwner(self, 'ANCHOR_LEFT')
		GameTooltip:AddLine(_G.KEYRING, 1, 1, 1)
		GameTooltip:Show()
	end

	if B.BagFrame and B:IsBagShown(self.BagID) then
		B:SetSlotAlphaForBag(B.BagFrame, self.BagID)
	end

	B:BagBar_OnEnter()
end

function B:BagBar_OnEvent(event)
	B:BagBar_UpdateVisibility()
	B.BagBar:UnregisterEvent(event)
end

function B:KeyRing_OnLeave()
	if not GameTooltip:IsForbidden() then
		GameTooltip:Hide()
	end

	if B.BagFrame then
		B:ResetSlotAlphaForBags(B.BagFrame)
	end

	B:BagBar_OnEnter()
end

-- Normal texture back to the slot atlas on bag updates (See KeyRingMixin:OnBagUpdate())
function B:KeyRing_UpdateTextures()
	B:SetButtonTexture(self, 134237) -- Interface\ICONS\INV_Misc_Key_03

	local highlight = self:GetHighlightTexture()
	if highlight then
		highlight:SetAlpha(0)
	end

	self.icon = self:GetNormalTexture()
end

function B:SkinBag(bag, clear)
	local icon = bag.icon or _G[bag:GetName()..'IconTexture']
	bag.oldTex = icon and icon:GetTexture()

	bag:StripTextures()
	bag:SetTemplate()
	bag:StyleButton(true)

	if not clear then
		bag:GetNormalTexture():SetAlpha(0)
		bag:GetHighlightTexture():SetAlpha(0)
	end

	if bag.SlotHighlightTexture then
		bag.SlotHighlightTexture:SetInside()
	end

	if bag.searchOverlay then
		bag.searchOverlay:SetColorTexture(0, 0, 0, 0.6)
	end

	if bag.FreeSlots then
		bag.FreeSlots:SetAlpha(0)
	end

	local mask = bag.CircleMask or bag.SquareMask -- Forever: SquareBagSlotButtonTemplate
	if mask then
		mask:Hide()
	end

	if icon then
		local texture = B:BagButton_GetTexture(bag)
		icon:SetTexture(texture)
		icon:SetTexCoords()
		icon:SetInside()
	end
end

function B:BagButton_GetTexture(bag)
	return (not bag.oldTex or bag.oldTex == 1721259) and E.Media.Textures.Backpack or bag.oldTex
end

function B:BagBar_UpdateVisibility()
	local db = E.db.bags.bagBar
	if not db then return end

	local visibility = gsub(db.visibility, '[\n\r]', '')
	RegisterStateDriver(B.BagBar, 'visibility', visibility)
end

function B:SizeAndPositionBagBar()
	if not B.BagBar then return end

	local db = E.db.bags.bagBar
	local bagBarSize = db.size
	local buttonSpacing = db.spacing
	local growthDirection = db.growthDirection
	local sortDirection = db.sortDirection
	local showBackdrop = db.showBackdrop
	local justBackpack = db.justBackpack
	local backdropSpacing = not showBackdrop and 0 or db.backdropSpacing

	if InCombatLockdown() then
		B.BagBar:RegisterEvent('PLAYER_REGEN_ENABLED')
	else
		B:BagBar_UpdateVisibility()
	end

	B:PositionButtons(B.BagFrame) -- show the bag button again

	B.BagBar:SetAlpha(db.mouseover and 0 or 1)

	_G.MainMenuBarBackpackButtonCount:FontTemplate(db.font, db.fontSize, db.fontOutline)

	local firstButton, lastButton
	for i, button in ipairs(B.BagBar.buttons) do
		if E.Modern then
			button.filterIcon.FilterBackdrop:Size(bagBarSize * 0.5)
		end

		button:Size(bagBarSize)
		button:ClearAllPoints()

		if button.BagID == KEYRING_CONTAINER then
			button:SetShown(not justBackpack and IsKeyRingEnabled() and GetKeyRingSize() > 0)
		else
			button:SetShown(not justBackpack or i == 1)
		end

		if button.checked then
			button.checked:SetAlpha(0)
		end

		if sortDirection == 'ASCENDING'then
			if i == 1 then firstButton = button else lastButton = button end
		else
			if i == 1 then lastButton = button else firstButton = button end
		end

		local prevButton = B.BagBar.buttons[i-1]
		if growthDirection == 'HORIZONTAL' and sortDirection == 'ASCENDING' then
			if i == 1 then
				button:Point('LEFT', B.BagBar, 'LEFT', backdropSpacing, 0)
			elseif prevButton then
				button:Point('LEFT', prevButton, 'RIGHT', buttonSpacing, 0)
			end
		elseif growthDirection == 'VERTICAL' and sortDirection == 'ASCENDING' then
			if i == 1 then
				button:Point('TOP', B.BagBar, 'TOP', 0, -backdropSpacing)
			elseif prevButton then
				button:Point('TOP', prevButton, 'BOTTOM', 0, -buttonSpacing)
			end
		elseif growthDirection == 'HORIZONTAL' and sortDirection == 'DESCENDING' then
			if i == 1 then
				button:Point('RIGHT', B.BagBar, 'RIGHT', -backdropSpacing, 0)
			elseif prevButton then
				button:Point('RIGHT', prevButton, 'LEFT', -buttonSpacing, 0)
			end
		else
			if i == 1 then
				button:Point('BOTTOM', B.BagBar, 'BOTTOM', 0, backdropSpacing)
			elseif prevButton then
				button:Point('BOTTOM', prevButton, 'TOP', 0, buttonSpacing)
			end
		end

		if button.BagID ~= KEYRING_CONTAINER then
			B:GetBagAssignedInfo(button)
		end
	end

	local btnSize = bagBarSize * (NUM_BAG_FRAMES + 1)
	local btnSpace = buttonSpacing * NUM_BAG_FRAMES
	local bdpDoubled = backdropSpacing * 2

	B.BagBar.backdrop:ClearAllPoints()
	B.BagBar.backdrop:Point('TOPLEFT', firstButton, 'TOPLEFT', -backdropSpacing, backdropSpacing)
	B.BagBar.backdrop:Point('BOTTOMRIGHT', justBackpack and firstButton or lastButton, 'BOTTOMRIGHT', backdropSpacing, -backdropSpacing)
	B.BagBar.backdrop:SetShown(showBackdrop)

	if growthDirection == 'HORIZONTAL' then
		B.BagBar:Size(btnSize + btnSpace + bdpDoubled, bagBarSize + bdpDoubled)
	else
		B.BagBar:Size(bagBarSize + bdpDoubled, btnSize + btnSpace + bdpDoubled)
	end

	B.BagBar.mover:SetSize(B.BagBar.backdrop:GetSize())
	B:UpdateMainButtonCount()
end

function B:UpdateMainButtonCount()
	local mainCount = B.BagBar.buttons[1].Count
	mainCount:SetShown(E.db.bags.bagBar.showCount)
	mainCount:SetText(CalculateTotalNumberOfFreeBagSlots())
end

function B:BackpackButton_OnClick()
	if IsModifiedClick('OPENALLBAGS') then
		_G.ToggleAllBags() -- dont cache, see below
	elseif not PutItemInBackpack() then
		_G.ToggleBag(self.BagID) -- dont cache, bag module hooks
	end
end

function B:BagButton_OnClick(key)
	if E.Modern and key == 'RightButton' then
		B:OpenBagFlagsMenu(self)
	end
end

function B:BagButton_UpdateTextures()
	if E.Retail and self == _G.MainMenuBarBackpackButton then
		local texture = B:BagButton_GetTexture(self)
		self:SetNormalTexture(texture)
		self:SetPushedTexture(texture)
	else
		self:SetPushedTexture(E.media.blankTex)
	end

	local pushed = self:GetPushedTexture()
	pushed:SetInside()
	pushed:SetTexCoords()
	pushed:SetVertexColor(0.9, 0.8, 0.1, 0.3)

	if self.SlotHighlightTexture then
		self.SlotHighlightTexture:SetColorTexture(1, 1, 1, 0.3) -- blizzard never re-anchors this one, SetInside is done once in SkinBag
	end
end

do
	local hooked = {}
	function B:BagButton_HookTextures(bag, i)
		B.BagButton_UpdateTextures(bag)
		S:HandleItemButtonCrop(bag)

		if E.Modern and not hooked[bag] then
			hooked[bag] = true

			hooksecurefunc(bag, 'UpdateTextures', B.BagButton_UpdateTextures)
		end

		local bindstring = commandNames[i]
		if bindstring then
			bag.commandName = bindstring
		end
	end
end

function B:BagBar_UpdateDesaturated(inactive)
	if inactive == nil then -- Determine if we are in a "partial" state (not all bags shown, but not zero either)
		inactive = B:AnyBagsShown() and not B:AllBagsShown()
	end

	-- Now, apply the appearance to each button
	for _, button in ipairs(B.BagBar.buttons) do
		local shown = B:IsBagShown(button.BagID)
		local desaturate = inactive and not shown

		local icon = button.icon or _G[button:GetName()..'IconTexture']
		if icon then
			icon:SetDesaturated(desaturate)
		end

		if button.searchOverlay then
			button.searchOverlay:SetShown(desaturate)
		end
	end
end

function B:LoadBagBar()
	local enabled = E.private.bags.bagBar
	if AB.Initialized or enabled then
		_G.BagsBar:SetParent(E.HiddenFrame)
		_G.BagsBar:UnregisterAllEvents()

		if _G.MainMenuBarBagManager.OnCursorChanged then
			_G.EventRegistry:UnregisterFrameEventAndCallback('CURSOR_CHANGED', _G.MainMenuBarBagManager)
		end
	end

	if not enabled then return end

	B.BagBar = CreateFrame('Frame', 'ElvUIBagBar', E.UIParent)
	B.BagBar:Point('TOPRIGHT', _G.RightChatPanel, 'TOPLEFT', -4, 0)
	B.BagBar:CreateBackdrop(E.db.bags.transparent and 'Transparent', nil, nil, nil, nil, nil, nil, true)
	B.BagBar:SetScript('OnEnter', B.BagBar_OnEnter)
	B.BagBar:SetScript('OnLeave', B.BagBar_OnLeave)
	B.BagBar:SetScript('OnEvent', B.BagBar_OnEvent)
	B.BagBar:EnableMouse(true)
	B.BagBar.buttons = {}

	-- keep these regardless of Actionbars
	hooksecurefunc(_G.BagsBar, 'Layout', B.SizeAndPositionBagBar)
	hooksecurefunc(_G.MainMenuBarBagManager, 'OnExpandBarChanged', B.SizeAndPositionBagBar)

	local blizzardExpand = _G.BagBarExpandToggle
	if blizzardExpand then
		blizzardExpand:Kill()
	end

	local blizzardBag = _G.MainMenuBarBackpackButton
	blizzardBag:SetParent(B.BagBar)
	blizzardBag:ClearAllPoints()
	blizzardBag:HookScript('OnEnter', B.BagButton_OnEnter)
	blizzardBag:HookScript('OnLeave', B.BagButton_OnLeave)

	local blizzardCount = _G.MainMenuBarBackpackButtonCount
	blizzardCount:ClearAllPoints()
	blizzardCount:Point('BOTTOMRIGHT', blizzardBag, 0, 1)
	blizzardCount:FontTemplate(E.db.bags.bagBar.font, E.db.bags.bagBar.fontSize, E.db.bags.bagBar.fontOutline)

	tinsert(B.BagBar.buttons, blizzardBag)

	B:SkinBag(blizzardBag, E.Retail)
	B:BagButton_HookTextures(blizzardBag)

	for i = 0, NUM_BAG_FRAMES-1 do
		local slot = _G['CharacterBag'..i..'Slot']
		slot:HookScript('OnEnter', B.BagButton_OnEnter)
		slot:HookScript('OnLeave', B.BagButton_OnLeave)
		slot:SetParent(B.BagBar)

		B:SkinBag(slot)
		B:BagButton_HookTextures(slot, i)

		tinsert(B.BagBar.buttons, slot)
	end

	local ReagentSlot = _G.CharacterReagentBag0Slot
	if ReagentSlot then
		ReagentSlot:SetParent(B.BagBar)
		ReagentSlot:HookScript('OnEnter', B.BagButton_OnEnter)
		ReagentSlot:HookScript('OnLeave', B.BagButton_OnLeave)

		B:SkinBag(ReagentSlot)
		B:BagButton_HookTextures(ReagentSlot)

		tinsert(B.BagBar.buttons, ReagentSlot)

		hooksecurefunc(ReagentSlot, 'SetBarExpanded', B.SizeAndPositionBagBar)
	end

	local KeyRing = _G.KeyRingButton
	if KeyRing then
		KeyRing:SetScript('OnEnter', B.KeyRing_OnEnter)
		KeyRing:SetScript('OnLeave', B.KeyRing_OnLeave)
		KeyRing:SetScript('OnShow', nil)
		KeyRing:SetParent(B.BagBar)

		KeyRing:StripTextures()
		KeyRing:SetTemplate(nil, true)
		KeyRing:StyleButton(true)

		B:SetButtonTexture(KeyRing, [[Interface\ICONS\INV_Misc_Key_03]])
		S:HandleItemButtonCrop(KeyRing)

		KeyRing.icon = KeyRing:GetNormalTexture()

		if not KeyRing.searchOverlay then
			KeyRing.searchOverlay = KeyRing:CreateTexture(nil, 'OVERLAY', nil, 1)
			KeyRing.searchOverlay:SetInside()
			KeyRing.searchOverlay:Hide()
		end

		KeyRing.searchOverlay:SetColorTexture(0, 0, 0, 0.6)

		if E.Forever then
			B.KeyRing_UpdateTextures(KeyRing)

			hooksecurefunc(KeyRing, 'UpdateTextures', B.KeyRing_UpdateTextures)
		end

		tinsert(B.BagBar.buttons, KeyRing)
	end

	for i, button in ipairs(B.BagBar.buttons) do
		if button == KeyRing then
			button.BagID = KEYRING_CONTAINER
		else
			local bagID = i - 1
			button.BagID = bagID

			if not E.Modern and button.BagID == BACKPACK_CONTAINER then
				button:SetScript('OnClick', B.BackpackButton_OnClick)
			end

			button:HookScript('OnClick', B.BagButton_OnClick)
		end

		if E.Modern then -- Item Assignment
			B:CreateFilterIcon(button)
		end
	end

	E:CreateMover(B.BagBar, 'BagsMover', L["Bag Bar"], nil, nil, nil, nil, nil, 'bags,general')

	B.BagBar:SetPoint('BOTTOMLEFT', B.BagBar.mover)

	B:RegisterEvent('BAG_SLOT_FLAGS_UPDATED', 'SizeAndPositionBagBar')
	B:RegisterEvent('BAG_UPDATE_DELAYED', 'UpdateMainButtonCount')
	B:SizeAndPositionBagBar()
end
