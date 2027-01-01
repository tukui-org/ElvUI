local E, L, V, P, G = unpack(ElvUI)
local S = E:GetModule('Skins')
local TT = E:GetModule('Tooltip')

local _G = _G
local next = next
local hooksecurefunc = hooksecurefunc

local ITEMQUALITY_ARTIFACT = Enum.ItemQuality.Artifact
local CurrencyContainerUtil_GetCurrencyContainerInfo = CurrencyContainerUtil.GetCurrencyContainerInfo
local C_CurrencyInfo_GetCurrencyInfo = C_CurrencyInfo.GetCurrencyInfo
local GetItemInfo = C_Item.GetItemInfo

local categoryButtonIcons = {
	236396, -- interface\icons\achievement_bg_winwsg
	236368, -- interface\icons\achievement_bg_killxenemies_generalsroom
	464820, -- interface\icons\achievement_general_stayclassy
	236179, -- interface\icons\ability_hunter_focusedaim
}

local classicCategoryButtonIcons = {
	236396, -- interface\icons\achievement_bg_winwsg
	236368, -- interface\icons\achievement_bg_killxenemies_generalsroom
	132349, -- interface\icons\ability_warrior_offensivestance
	464820, -- interface\icons\achievement_general_stayclassy
}

if E.Forever then
	S:AddCallbackForAddon('Blizzard_LFGUtil', 'PVPReadyDialog', nil, nil, nil, nil, 'pvp')
else
	S:AddCallbackForAddon('Blizzard_GroupFinder', 'PVPReadyDialog', nil, nil, nil, nil, 'pvp')
end

S:AddCallbackForAddon('Blizzard_PVPUI', nil, nil, nil, nil, nil, 'pvp')

local function HandleRoleButton(button)
	local checkbox = button.checkButton
	checkbox:OffsetFrameLevel(1)
	S:HandleCheckBox(checkbox)

	button:Size(40)

	if E.Modern then
		button.IconPulse:Size(40)
		button.EdgePulse:Size(40)
		button.shortageBorder:Size(40)
	end
end

local function HandleHonorDropdown(dropdown)
	dropdown.Left:Kill()
	dropdown.Middle:Kill()
	dropdown.Right:Kill()

	dropdown:CreateBackdrop()
	dropdown.backdrop:Point('TOPLEFT', 14, -2)
	dropdown.backdrop:Point('BOTTOMRIGHT', -6, 10)

	dropdown:Width(220)
	dropdown:ClearAllPoints()
	dropdown:Point('TOPRIGHT', _G.HonorQueueFrame.RoleInset, 'TOPRIGHT', 6, -72)

	dropdown.Button:SetHitRectInsets(-150, 1, 1, 1) -- stupid but ok
	S:HandleNextPrevButton(dropdown.Button, 'down')
end

local function SpecificScrollUpdateChild(bu)
	if not bu.IsSkinned then

		bu:StripTextures()
		bu:SetTemplate()
		bu:StyleButton(nil, true)

		bu.SelectedTexture:SetInside(bu.backdrop)
		bu.SelectedTexture:SetColorTexture(1, 1, 0, 0.1)

		bu.Icon:SetTexCoords()
		bu.Icon:Point('TOPLEFT', 5, -3)

		bu.IsSkinned = true
	end
end

local function SpecificScrollUpdate(frame)
	frame:ForEachFrame(SpecificScrollUpdateChild)
end

local function HandleCategoryButtons(name, icons)
	local index = 1
	local button = _G.PVPQueueFrame[name..index]
	while button do
		button.Ring:Hide()
		button.CircleMask:Hide()
		button.Background:Kill()

		S:HandleButton(button)

		local icon = button.Icon
		local texture = icons[index]
		if texture then
			icon:SetTexture(texture)
		end

		icon:Size(45)
		icon:ClearAllPoints()
		icon:Point('LEFT', 10, 0)

		S:HandleIcon(icon, true)

		index = index + 1
		button = _G.PVPQueueFrame[name..index]
	end
end

local function ConfigureRewardFrame(rewardFrame, _, _, itemRewards, currencyRewards)
	local rewardTexture, rewardQuaility, _ = nil, 1

	if currencyRewards then
		for _, reward in next, currencyRewards do
			local info = C_CurrencyInfo_GetCurrencyInfo(reward.id)
			if info and info.quality == ITEMQUALITY_ARTIFACT then
				_, rewardTexture, _, rewardQuaility = CurrencyContainerUtil_GetCurrencyContainerInfo(reward.id, reward.quantity, info.name, info.iconFileID, info.quality)
			end
		end
	end

	if not rewardTexture and itemRewards then
		local reward = itemRewards[1]
		if reward then
			_, _, rewardQuaility, _, _, _, _, _, _, rewardTexture = GetItemInfo(reward.id)
		end
	end

	if rewardTexture then
		rewardFrame.Icon:SetTexture(rewardTexture)

		if rewardFrame.Icon.backdrop then
			local r, g, b = E:GetItemQualityColor(rewardQuaility)
			rewardFrame.Icon.backdrop:SetBackdropBorderColor(r, g, b)
		end
	end
end

local function NewSeasonOnShow(popup)
	for _, text in next, popup.SeasonDescriptions do -- created in the popup's own OnShow
		text:SetTextColor(1, 1, 1)
		text:SetShadowOffset(1, -1)
	end
end

function S:Blizzard_PVPUI()
	if E.Modern then
		_G.PVPUIFrame:StripTextures()

		local PVPQueueFrame = _G.PVPQueueFrame
		local HonorInset = PVPQueueFrame.HonorInset
		HonorInset:SetTemplate('Transparent')
		HonorInset.Background:Hide()
		HonorInset.NineSlice:Hide()

		-- Plunderstorm
		_G.PlunderstormFrame.Inset:StripTextures()
		S:HandleButton(_G.PlunderstormFrame.StartQueue)
		S:HandleButton(HonorInset.PlunderstormPanel.PlunderstoreButton)

		HandleCategoryButtons('CategoryButton', categoryButtonIcons)

		local SeasonReward = HonorInset.RatedPanel.SeasonRewardFrame
		if SeasonReward then
			SeasonReward:CreateBackdrop()
			SeasonReward.Icon:SetInside(SeasonReward.backdrop)
			SeasonReward.Icon:SetTexCoords()
			SeasonReward.CircleMask:Hide()
			SeasonReward.Ring:Hide()
		end

		for _, panel in next, HonorInset.InsetPanels do
			local journey = panel.SeasonJourneyDisplay
			if journey then
				S:HandleButton(journey.ViewJourneyButton)
			end
		end

		-- Honor Frame
		local HonorFrame = _G.HonorFrame
		HonorFrame:StripTextures()

		S:HandleTrimScrollBar(_G.HonorFrame.SpecificScrollBar)
		S:HandleDropDownBox(_G.HonorFrameTypeDropdown, 230)
		S:HandleButton(_G.HonorFrameQueueButton)

		local BonusFrame = HonorFrame.BonusFrame
		BonusFrame:StripTextures()
		BonusFrame.ShadowOverlay:Hide()
		BonusFrame.WorldBattlesTexture:Hide()

		for _, bonusButton in next, {'RandomBGButton', 'Arena1Button', 'RandomEpicBGButton', 'BrawlButton', 'BrawlButton2'} do
			local bu = BonusFrame[bonusButton]
			local reward = bu.Reward
			S:HandleButton(bu)

			bu.SelectedTexture:SetInside()
			bu.SelectedTexture:SetColorTexture(1, 1, 0, 0.1)

			reward.Border:Hide()
			reward.CircleMask:Hide()

			S:HandleIcon(reward.Icon, true)

			reward.EnlistmentBonus:StripTextures()
			reward.EnlistmentBonus:SetTemplate()
			reward.EnlistmentBonus:Size(20)
			reward.EnlistmentBonus:Point('TOPRIGHT', 2, 2)

			local EnlistmentBonusIcon = reward.EnlistmentBonus:CreateTexture()
			EnlistmentBonusIcon:Point('TOPLEFT', reward.EnlistmentBonus, 'TOPLEFT', 2, -2)
			EnlistmentBonusIcon:Point('BOTTOMRIGHT', reward.EnlistmentBonus, 'BOTTOMRIGHT', -2, 2)
			EnlistmentBonusIcon:SetTexture([[Interface\Icons\achievement_guildperk_honorablemention_rank2]])
			EnlistmentBonusIcon:SetTexCoord(0.1, 0.9, 0.1, 0.9)
		end

		-- Honor Frame Specific Buttons
		hooksecurefunc(HonorFrame.SpecificScrollBox, 'Update', SpecificScrollUpdate)

		HandleRoleButton(HonorFrame.RoleList.TankIcon)
		HandleRoleButton(HonorFrame.RoleList.HealerIcon)
		HandleRoleButton(HonorFrame.RoleList.DPSIcon)

		-- Conquest Frame
		local ConquestFrame = _G.ConquestFrame
		ConquestFrame:StripTextures()
		ConquestFrame.ShadowOverlay:Hide()

		S:HandleButton(_G.ConquestJoinButton)

		HandleRoleButton(ConquestFrame.RoleList.TankIcon)
		HandleRoleButton(ConquestFrame.RoleList.HealerIcon)
		HandleRoleButton(ConquestFrame.RoleList.DPSIcon)

		for _, bu in next, {ConquestFrame.RatedSoloShuffle, ConquestFrame.RatedBGBlitz, ConquestFrame.Arena2v2, ConquestFrame.Arena3v3, ConquestFrame.RatedBG} do
			local reward = bu.Reward
			S:HandleButton(bu)

			bu.SelectedTexture:SetInside()
			bu.SelectedTexture:SetColorTexture(1, 1, 0, 0.1)

			reward.Border:Hide()
			reward.CircleMask:Hide()

			S:HandleIcon(reward.Icon, true)
		end

		ConquestFrame.Arena3v3:Point('TOP', ConquestFrame.Arena2v2, 'BOTTOM', 0, -2)

		-- Item Borders for HonorFrame & ConquestFrame
		hooksecurefunc('PVPUIFrame_ConfigureRewardFrame', ConfigureRewardFrame)

		if E.private.skins.blizzard.tooltip then
			TT:SetStyle(_G.ConquestTooltip)
		end

		-- New Season Frame
		local NewSeasonPopup = _G.PVPQueueFrame.NewSeasonPopup
		S:HandleButton(NewSeasonPopup.Leave)

		NewSeasonPopup:StripTextures()
		NewSeasonPopup:SetTemplate()
		NewSeasonPopup:SetFrameLevel(5)
		NewSeasonPopup:HookScript('OnShow', NewSeasonOnShow)

		local RewardFrame = NewSeasonPopup.SeasonRewardFrame
		if RewardFrame then
			RewardFrame:CreateBackdrop()
			RewardFrame.CircleMask:Hide()
			RewardFrame.Ring:Hide()
			RewardFrame.Icon:SetTexCoords()
			RewardFrame.backdrop:SetOutside(RewardFrame.Icon)
		end

		NewSeasonPopup.NewSeason:SetTextColor(1, .8, 0)
		NewSeasonPopup.NewSeason:SetShadowOffset(1, -1)
		NewSeasonPopup.SeasonDescriptionHeader:SetTextColor(1, 1, 1)
		NewSeasonPopup.SeasonDescriptionHeader:SetShadowOffset(1, -1)

		local FirstReward = NewSeasonPopup.SeasonJourneyFirstReward
		if FirstReward then
			FirstReward.IconBorder:SetAlpha(0)
			S:HandleIcon(FirstReward.Icon, true)
		end

		local RewardText = NewSeasonPopup.SeasonRewardText or NewSeasonPopup.SeasonJourneyRewardLabel
		if RewardText then
			RewardText:SetTextColor(1, 0.8, 0)
			RewardText:SetShadowOffset(1, -1)
		end

		local JourneyText = NewSeasonPopup.SeasonJourneyDescription
		if JourneyText then
			JourneyText:SetTextColor(1, 1, 1)
			JourneyText:SetShadowOffset(1, -1)
		end

		-- Training Grounds Frame
		local TrainingGroundsFrame = _G.TrainingGroundsFrame
		TrainingGroundsFrame:StripTextures()

		S:HandleDropDownBox(TrainingGroundsFrame.TypeDropdown, 230)
		S:HandleButton(TrainingGroundsFrame.QueueButton)

		local BonusTrainingGroundList = TrainingGroundsFrame.BonusTrainingGroundList
		BonusTrainingGroundList:StripTextures()
		BonusTrainingGroundList.ShadowOverlay:Hide()
		BonusTrainingGroundList.WorldBattlesTexture:Hide()

		for _, bu in next, BonusTrainingGroundList.BonusTrainingGroundButtons do
			local reward = bu.Reward
			S:HandleButton(bu)

			bu.SelectedTexture:SetInside()
			bu.SelectedTexture:SetColorTexture(1, 1, 0, 0.1)

			reward.Border:Hide()
			reward.CircleMask:Hide()

			S:HandleIcon(reward.Icon, true)

			reward.EnlistmentBonus:StripTextures()
			reward.EnlistmentBonus:SetTemplate()
			reward.EnlistmentBonus:Size(20)
			reward.EnlistmentBonus:Point('TOPRIGHT', 2, 2)

			local EnlistmentBonusIcon = reward.EnlistmentBonus:CreateTexture()
			EnlistmentBonusIcon:Point('TOPLEFT', reward.EnlistmentBonus, 'TOPLEFT', 2, -2)
			EnlistmentBonusIcon:Point('BOTTOMRIGHT', reward.EnlistmentBonus, 'BOTTOMRIGHT', -2, 2)
			EnlistmentBonusIcon:SetTexture([[Interface\Icons\achievement_guildperk_honorablemention_rank2]])
			EnlistmentBonusIcon:SetTexCoord(0.1, 0.9, 0.1, 0.9)
		end

		HandleRoleButton(TrainingGroundsFrame.RoleList.TankIcon)
		HandleRoleButton(TrainingGroundsFrame.RoleList.HealerIcon)
		HandleRoleButton(TrainingGroundsFrame.RoleList.DPSIcon)

		S:HandleTrimScrollBar(TrainingGroundsFrame.SpecificTrainingGroundList.ScrollBar)

		-- Training Grounds Specific Buttons
		hooksecurefunc(TrainingGroundsFrame.SpecificTrainingGroundList.ScrollBox, 'Update', SpecificScrollUpdate)

		-- PvP StatusBars
		for _, Frame in next, { HonorFrame, ConquestFrame, TrainingGroundsFrame } do
			Frame.ConquestBar.Border:Hide()
			Frame.ConquestBar.Background:Hide()
			Frame.ConquestBar.Reward.Ring:Hide()
			Frame.ConquestBar.Reward.CircleMask:Hide()
			Frame.ConquestBar:SetTemplate('Transparent')

			Frame.ConquestBar.Reward:ClearAllPoints()
			Frame.ConquestBar.Reward:Point('LEFT', Frame.ConquestBar, 'RIGHT', 0, 0)

			S:HandleIcon(Frame.ConquestBar.Reward.Icon, true)
		end
	else
		HandleCategoryButtons('CategoryButton', classicCategoryButtonIcons)

		-- Casual Tab
		local HonorFrame = _G.HonorQueueFrame
		HonorFrame:StripTextures()

		_G.HonorQueueFrame.RoleInset.Background:Kill()
		_G.HonorQueueFrame.RoleInset.NineSlice:StripTextures()

		S:HandleScrollBar(_G.HonorQueueFrameSpecificFrameScrollBar)

		local BonusFrame = HonorFrame.BonusFrame
		BonusFrame:StripTextures()
		BonusFrame.ShadowOverlay:Hide()
		BonusFrame.WorldBattlesTexture:Hide()

		HandleHonorDropdown(_G.HonorQueueFrameTypeDropDown)

		for _, bu in next, { BonusFrame.RandomBGButton, BonusFrame.CallToArmsButton, BonusFrame.WorldPVP1Button, BonusFrame.WorldPVP2Button } do
			S:HandleButton(bu)

			bu.SelectedTexture:SetInside()
			bu.SelectedTexture:SetColorTexture(1, 1, 0, 0.1)
		end

		S:HandleButton(HonorFrame.SoloQueueButton)
		S:HandleButton(HonorFrame.GroupQueueButton)

		HandleRoleButton(HonorFrame.RoleInset.TankIcon)
		HandleRoleButton(HonorFrame.RoleInset.HealerIcon)
		HandleRoleButton(HonorFrame.RoleInset.DPSIcon)

		-- Rated Tab
		local ConquestFrame = _G.ConquestQueueFrame
		ConquestFrame:StripTextures()
		ConquestFrame.ShadowOverlay:Hide()

		S:HandleButton(_G.ConquestJoinButton)

		for _, bu in next, { ConquestFrame.Arena2v2, ConquestFrame.Arena3v3, ConquestFrame.Arena5v5, ConquestFrame.RatedBG } do
			S:HandleButton(bu)

			bu.SelectedTexture:SetInside()
			bu.SelectedTexture:SetColorTexture(1, 1, 0, 0.1)
		end

		ConquestFrame.Arena3v3:Point('TOP', ConquestFrame.Arena2v2, 'BOTTOM', 0, -2)
		ConquestFrame.Arena5v5:Point('TOP', ConquestFrame.Arena3v3, 'BOTTOM', 0, -2)

		if E.private.skins.blizzard.tooltip then
			TT:SetStyle(_G.ConquestTooltip)
		end

		-- War Games Tab
		local WarGamesQueueFrame = _G.WarGamesQueueFrame
		WarGamesQueueFrame:StripTextures()
		WarGamesQueueFrame.HorizontalBar:Kill()

		_G.WarGamesQueueFrameDescription:SetTextColor(1, 1, 1)

		S:HandleScrollBar(_G.WarGamesQueueFrameScrollFrameScrollBar)
		S:HandleScrollBar(_G.WarGamesQueueFrameInfoScrollFrameScrollBar)
		S:HandleButton(_G.WarGameStartButton)
	end
end

local function DialogDisplay(dialog, _, _, isRated, queueType)
	dialog.enterButton:ClearAllPoints()

	if dialog.leaveButton:IsShown() then
		dialog.enterButton:Point('BOTTOMRIGHT', dialog, 'BOTTOM', -7, 16)

		dialog.leaveButton:ClearAllPoints()
		dialog.leaveButton:Point('BOTTOMLEFT', dialog, 'BOTTOM', 7, 16)
	else
		dialog.enterButton:Point('BOTTOM', 0, 16)
	end

	if queueType == 'BATTLEGROUND' and not isRated then
		dialog.background:SetTexCoord(0, 1, 0.01, 1)
	end
end

function S:PVPReadyDialog()
	if E.Modern then
		S:HandleCloseButton(_G.PVPReadyDialogCloseButton)
		S:SkinReadyDialog(_G.PVPReadyDialog, 54)

		hooksecurefunc('PVPReadyDialog_Display', DialogDisplay)
	else
		_G.PVPReadyDialog:StripTextures()
		_G.PVPReadyDialog:SetTemplate('Transparent')

		S:HandleButton(_G.PVPReadyDialogEnterBattleButton)
		S:HandleButton(_G.PVPReadyDialogHideButton)
	end
end
