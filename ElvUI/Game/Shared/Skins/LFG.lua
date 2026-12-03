local E, L, V, P, G = unpack(ElvUI)
local S = E:GetModule('Skins')
local TT = E:GetModule('Tooltip')
local LCG = E.Libs.CustomGlow

local _G = _G
local unpack, ipairs, pairs, next = unpack, ipairs, pairs, next
local hooksecurefunc = hooksecurefunc

local UnitIsGroupLeader = UnitIsGroupLeader
local GetItemInfo = C_Item.GetItemInfo
local C_LFGList_GetAvailableRoles = C_LFGList.GetAvailableRoles

-- only the Mainline challenges skin reads these, classic clients may lack the namespaces
local C_ChallengeMode_GetAffixInfo = C_ChallengeMode and C_ChallengeMode.GetAffixInfo
local C_ChallengeMode_GetMapUIInfo = C_ChallengeMode and C_ChallengeMode.GetMapUIInfo
local C_ChallengeMode_GetSlottedKeystoneInfo = C_ChallengeMode and C_ChallengeMode.GetSlottedKeystoneInfo
local C_MythicPlus_GetCurrentAffixes = C_MythicPlus and C_MythicPlus.GetCurrentAffixes

local LE_PARTY_CATEGORY_HOME = LE_PARTY_CATEGORY_HOME

if E.Retail or E.Mists or E.Wrath then -- tbc and vanilla load a Blizzard_GroupFinder without PVEFrame
	S:AddCallbackForAddon('Blizzard_GroupFinder', 'LookingForGroupFrames', nil, nil, nil, nil, 'lfg')
else -- LookingForGroupFrames skins the role poll popup on the flavors above
	S:AddCallbackForAddon('Blizzard_GroupFinder_VanillaStyle', nil, nil, nil, nil, nil, 'lfg')
	S:AddCallbackForAddon('Blizzard_FrameXML', 'RolePollPopup', nil, nil, nil, nil, 'lfg')
end

if E.Retail or E.Mists or E.Wrath or E.TBC then -- vanilla and Forever don't load LFGReadyCheck
	S:AddCallbackForAddon('Blizzard_GroupFinder', 'LFGReadyCheckPopup', nil, nil, nil, nil, 'lfg')
end

if E.Forever then
	S:AddCallbackForAddon('Blizzard_LFGUtil', nil, nil, nil, nil, nil, 'lfg')
end

if E.Retail or E.Mists then
	S:AddCallbackForAddon('Blizzard_ChallengesUI', nil, nil, nil, nil, nil, 'lfg')
end

local function LFDQueueFrameRoleButtonIconOnShow(frame)
	local parent = frame:GetParent()
	if parent then
		LCG.ShowOverlayGlow(parent.checkButton)
	end
end

local function LFDQueueFrameRoleButtonIconOnHide(frame)
	local parent = frame:GetParent()
	if parent then
		LCG.HideOverlayGlow(parent.checkButton)
	end
end

local function HandleGoldIcon(button)
	local Button = _G[button]
	local count = _G[button..'Count']
	local nameFrame = _G[button..'NameFrame']
	local iconTexture = _G[button..'IconTexture']

	Button:CreateBackdrop()
	Button.backdrop:ClearAllPoints()
	Button.backdrop:Point('LEFT', 1, 0)
	Button.backdrop:Size(42)

	iconTexture:SetTexCoords()
	iconTexture:SetDrawLayer('OVERLAY')
	iconTexture:SetParent(Button.backdrop)
	iconTexture:SetInside()

	count:SetParent(Button.backdrop)
	count:SetDrawLayer('OVERLAY')

	nameFrame:SetTexture()
	nameFrame:Size(118, 39)
end

local function SkinItemButton(frame, _, index)
	local parentName = frame:GetName()
	local item = _G[parentName..'Item'..index]
	if not item.backdrop then
		item:CreateBackdrop()
		item.backdrop:ClearAllPoints()
		item.backdrop:Point('LEFT', 1, 0)
		item.backdrop:Size(42)

		item.Icon:SetTexCoords()
		item.Icon:SetDrawLayer('OVERLAY')
		item.Icon:SetParent(item.backdrop)
		item.Icon:SetInside()

		item.Count:SetDrawLayer('OVERLAY')
		item.Count:SetParent(item.backdrop)

		item.NameFrame:SetTexture()
		item.NameFrame:Size(118, 39)

		item.shortageBorder:SetTexture()

		item.roleIcon1:SetParent(item.backdrop)
		item.roleIcon2:SetParent(item.backdrop)

		S:HandleIconBorder(item.IconBorder)
	end
end

local function HandleAffixIcons(child)
	local mapID, _, powerLevel = C_ChallengeMode_GetSlottedKeystoneInfo()
	if mapID and child.DungeonName then -- WeeklyInfo.Child has no DungeonName or PowerLevel
		local name = C_ChallengeMode_GetMapUIInfo(mapID)
		if name and powerLevel then
			child.DungeonName:SetFormattedText('%s |cffffffff-|r (%s)', name, powerLevel)
		end

		child.PowerLevel:SetText('')
	end

	local list = (child.AffixesContainer and child.AffixesContainer.Affixes) or child.Affixes
	if not list then return end

	for _, frame in ipairs(list) do
		frame.Border:SetTexture()
		frame.Portrait:SetTexture()
		frame.CircleMask:Hide()

		if frame.info then
			frame.Portrait:SetTexture(_G.CHALLENGE_MODE_EXTRA_AFFIX_INFO[frame.info.key].texture)
		elseif frame.affixID then
			local _, _, filedataid = C_ChallengeMode_GetAffixInfo(frame.affixID)
			frame.Portrait:SetTexture(filedataid)
		end

		S:HandleIcon(frame.Portrait, true)

		frame.Percent:FontTemplate(nil, 16, 'OUTLINE')
	end
end

local function LFDCheckboxMini_SetTexture(region, texture)
	if texture ~= E.Media.Textures.Melli then
		region:SetTexture(E.Media.Textures.Melli)
	end
end

local hookedMiniCheckbox = {}
local function LFDCheckboxMini_HookTexture(_, region)
	if region:GetTexture() == 130751 then
		if E.private.skins.checkBoxSkin then
			region:SetTexture(E.Media.Textures.Melli) -- set the initial texture

			if hookedMiniCheckbox[region] then return end -- dont rehook

			hooksecurefunc(region, 'SetTexture', LFDCheckboxMini_SetTexture)
			hookedMiniCheckbox[region] = true
		end
	else
		region:SetTexture()
	end
end

local function LFDQueueFrameSpecificUpdateChild(child)
	S:ForEachCheckboxTextureRegion(child.enableButton, LFDCheckboxMini_HookTexture)

	if not child.IsSkinned then
		S:HandleCheckBox(child.enableButton)

		child.IsSkinned = true
	end
end

local function LFDQueueFrameSpecificUpdate(frame)
	frame:ForEachFrame(LFDQueueFrameSpecificUpdateChild)
end

local function HandleCheckButtonIsRadio(button)
	if button.IsSkinned then return end

	S:HandleCheckBox(button)
end

local function ApplicationDialogUpdateRoles(dialog)
	local availTank, availHealer, availDPS = C_LFGList_GetAvailableRoles()

	local avail1, avail2
	if availTank then
		avail1 = dialog.TankButton
	end
	if availHealer then
		if avail1 then
			avail2 = dialog.HealerButton
		else
			avail1 = dialog.HealerButton
		end
	end
	if availDPS then
		if avail1 then
			avail2 = dialog.DamagerButton
		else
			avail1 = dialog.DamagerButton
		end
	end

	if avail2 then
		avail1:ClearAllPoints()
		avail1:Point('TOPRIGHT', dialog, 'TOP', -40, -35)
		avail2:ClearAllPoints()
		avail2:Point('TOPLEFT', dialog, 'TOP', 40, -35)
	elseif avail1 then
		avail1:ClearAllPoints()
		avail1:Point('TOP', dialog, 'TOP', 0, -35)
	end
end

local function DisableRoleButton(button)
	button.checkButton:SetAlpha(button.checkButton:GetChecked() and 1 or 0)

	if button.background then
		button.background:Show()
	end
end

local function EnableRoleButton(button)
	button.checkButton:SetAlpha(1)
end

local function PermanentlyDisableRoleButton(button)
	if button.background then
		button.background:Show()
		button.background:SetDesaturated(true)
	end
end

local function DungeonListSetDungeon(button)
	if not button.expandOrCollapseButton:IsShown() then return end

	button.expandOrCollapseButton:SetNormalTexture(button.isCollapsed and E.Media.Textures.PlusButton or E.Media.Textures.MinusButton)
end

local function ListSearchUpdateAutoComplete(panel)
	local autoComplete = panel.AutoCompleteFrame
	for _, child in next, { autoComplete:GetChildren() } do
		if not child.IsSkinned and child:IsObjectType('Button') then
			S:HandleButton(child)

			child.IsSkinned = true
		end
	end

	if not autoComplete:IsShown() then return end

	local results = autoComplete.Results
	local numResults = 0
	for i, button in next, results do
		if button:IsShown() then
			numResults = i
		end

		if i > 1 and not button.moved then
			local previous = results[i-1]
			button:Point('TOPLEFT', previous, 'BOTTOMLEFT', 0, -2)
			button:Point('TOPRIGHT', previous, 'BOTTOMRIGHT', 0, -2)
			button.moved = true
		end
	end

	autoComplete:Height(numResults * (results[1]:GetHeight() + 3.5) + 8)
end

local function ListApplicationUpdateApplicant(button)
	if not button.DeclineButton.template then
		S:HandleButton(button.DeclineButton, nil, true)
	end

	if not button.InviteButton.template then
		S:HandleButton(button.InviteButton)
	end

	if not button.InviteButtonSmall.template then
		S:HandleButton(button.InviteButtonSmall)
	end
end

local function ListSearchEntryUpdate(button)
	if not button.CancelButton.template then
		S:HandleButton(button.CancelButton, nil, true)
	end
end

local function ListApplicationUpdateInfo(frame)
	frame.RemoveEntryButton:ClearAllPoints()

	if UnitIsGroupLeader('player', LE_PARTY_CATEGORY_HOME) then
		frame.RemoveEntryButton:Point('RIGHT', frame.EditButton, 'LEFT', -2, 0)
	else
		frame.RemoveEntryButton:Point('BOTTOMLEFT', -1, 3)
	end
end

local function ListCategoryAddButton(btn, btnIndex, categoryID, filters)
	local button = btn.CategoryButtons[btnIndex]
	if not button then return end

	if not button.IsSkinned then
		button:SetTemplate()
		button.Icon:SetDrawLayer('BACKGROUND', 2)
		button.Icon:SetTexCoords()
		button.Icon:SetInside()
		button.Cover:Hide()
		button.HighlightTexture:SetColorTexture(1, 1, 1, 0.1)
		button.HighlightTexture:SetInside()

		-- Fix issue with labels not following changes to GameFontNormal as they should
		button.Label:SetFontObject('GameFontNormal')
		button.IsSkinned = true
	end

	button.SelectedTexture:Hide()

	if btn.selectedCategory == categoryID and btn.selectedFilters == filters then
		button:SetBackdropBorderColor(1, 1, 0)
	else
		button:SetBackdropBorderColor(unpack(E.media.bordercolor))
	end
end

local function GroupFinderFrameOnShow(frame) -- scenarios take the second button while they are enabled
	local groupButton = _G.PVEFrame:ScenariosEnabled() and frame.groupButton3 or frame.groupButton2
	groupButton.icon:SetTexture(133074) -- interface\icons\inv_helmet_06.blp
end

function S:LookingForGroupFrames()
	local PVEFrame = _G.PVEFrame
	S:HandlePortraitFrame(PVEFrame)

	_G.PVEFrameBg:Hide()
	PVEFrame.shadows:Kill() -- We need to kill it, because if you switch to Mythic Dungeon Tab and back, it shows back up.

	S:HandleButton(_G.LFDQueueFramePartyBackfillBackfillButton)
	S:HandleButton(_G.LFDQueueFramePartyBackfillNoBackfillButton)

	_G.LFGDungeonReadyStatus:StripTextures()
	_G.LFGDungeonReadyStatus:SetTemplate('Transparent')

	S:HandleCloseButton(_G.LFGDungeonReadyDialogCloseButton)
	S:SkinReadyDialog(_G.LFGDungeonReadyDialog)

	-- Brawl & Solo Shuffle
	local ReadyStatus = _G.ReadyStatus
	if ReadyStatus then -- not in the classic group finder
		ReadyStatus:StripTextures()
		ReadyStatus:SetTemplate('Transparent')
		S:HandleCloseButton(ReadyStatus.CloseButton)
	end

	_G.LFDQueueFrame:StripTextures(true)
	_G.LFDQueueFrameRoleButtonTankIncentiveIcon:SetAlpha(0)
	_G.LFDQueueFrameRoleButtonHealerIncentiveIcon:SetAlpha(0)
	_G.LFDQueueFrameRoleButtonDPSIncentiveIcon:SetAlpha(0)
	_G.LFDQueueFrameRoleButtonTankIncentiveIcon:HookScript('OnShow', LFDQueueFrameRoleButtonIconOnShow)
	_G.LFDQueueFrameRoleButtonHealerIncentiveIcon:HookScript('OnShow', LFDQueueFrameRoleButtonIconOnShow)
	_G.LFDQueueFrameRoleButtonDPSIncentiveIcon:HookScript('OnShow', LFDQueueFrameRoleButtonIconOnShow)
	_G.LFDQueueFrameRoleButtonTankIncentiveIcon:HookScript('OnHide', LFDQueueFrameRoleButtonIconOnHide)
	_G.LFDQueueFrameRoleButtonHealerIncentiveIcon:HookScript('OnHide', LFDQueueFrameRoleButtonIconOnHide)
	_G.LFDQueueFrameRoleButtonDPSIncentiveIcon:HookScript('OnHide', LFDQueueFrameRoleButtonIconOnHide)
	_G.LFDQueueFrameRoleButtonTank.shortageBorder:Kill()
	_G.LFDQueueFrameRoleButtonDPS.shortageBorder:Kill()
	_G.LFDQueueFrameRoleButtonHealer.shortageBorder:Kill()
	S:HandleCloseButton(_G.LFGDungeonReadyStatusCloseButton)

	-- Role check popup
	S:HandleFrame(_G.RolePollPopup)
	S:HandleButton(_G.RolePollPopupAcceptButton)

	for _, roleButton in pairs({
		_G.LFDQueueFrameRoleButtonHealer,
		_G.LFDQueueFrameRoleButtonDPS,
		_G.LFDQueueFrameRoleButtonLeader,
		_G.LFDQueueFrameRoleButtonTank,
		_G.RaidFinderQueueFrameRoleButtonHealer,
		_G.RaidFinderQueueFrameRoleButtonDPS,
		_G.RaidFinderQueueFrameRoleButtonLeader,
		_G.RaidFinderQueueFrameRoleButtonTank,
		_G.LFGInvitePopupRoleButtonTank,
		_G.LFGInvitePopupRoleButtonHealer,
		_G.LFGInvitePopupRoleButtonDPS,
		_G.LFGListApplicationDialog.TankButton,
		_G.LFGListApplicationDialog.HealerButton,
		_G.LFGListApplicationDialog.DamagerButton,

		-- these three arent scaled to 0.7
		_G.RolePollPopupRoleButtonTank,
		_G.RolePollPopupRoleButtonHealer,
		_G.RolePollPopupRoleButtonDPS,
	}) do
		local checkButton = roleButton.checkButton or roleButton.CheckButton
		if checkButton:GetScale() ~= 1 then
			checkButton:SetScale(1)
		end

		S:HandleCheckBox(checkButton, nil, nil, true)

		checkButton.backdrop:SetInside()
		checkButton:Size(18)
	end

	hooksecurefunc('SetCheckButtonIsRadio', HandleCheckButtonIsRadio)

	for _, checkButton in pairs({ -- Fix issue with role buttons overlapping each other (Blizzard bug)
		_G.LFGListApplicationDialog.TankButton.CheckButton,
		_G.LFGListApplicationDialog.HealerButton.CheckButton,
		_G.LFGListApplicationDialog.DamagerButton.CheckButton,
	}) do
		checkButton:ClearAllPoints()
		checkButton:Point('BOTTOMLEFT', 0, 0)
	end

	hooksecurefunc('LFG_EnableRoleButton', EnableRoleButton)
	hooksecurefunc('LFG_DisableRoleButton', DisableRoleButton)
	hooksecurefunc('LFG_PermanentlyDisableRoleButton', PermanentlyDisableRoleButton)
	hooksecurefunc('LFGListApplicationDialog_UpdateRoles', ApplicationDialogUpdateRoles) -- Copy from Blizzard, we just fix position

	do
		local GroupFinderFrame = _G.GroupFinderFrame
		local index = 1
		local button = GroupFinderFrame['groupButton'..index]
		while button do
			button.ring:Hide()
			button.CircleMask:Hide()
			button.bg:Kill()

			S:HandleButton(button)

			button.icon:Size(45)
			button.icon:ClearAllPoints()
			button.icon:Point('LEFT', 10, 0)
			S:HandleIcon(button.icon, true)

			index = index + 1
			button = GroupFinderFrame['groupButton'..index]
		end

		if E.Modern then -- the raid finder icon is a round portrait - Modern sets the icons again on every show
			GroupFinderFrame:HookScript('OnShow', GroupFinderFrameOnShow)
		else
			GroupFinderFrame.groupButton2.icon:SetTexture(133074) -- interface\icons\inv_helmet_06.blp
		end
	end

	for i = 1, 3 do
		S:HandleTab(_G['PVEFrameTab'..i])
	end

	-- Reposition Tabs
	_G.PVEFrameTab1:ClearAllPoints()
	_G.PVEFrameTab2:ClearAllPoints()
	_G.PVEFrameTab3:ClearAllPoints()
	_G.PVEFrameTab1:Point('BOTTOMLEFT', PVEFrame, 'BOTTOMLEFT', E.Modern and -3 or -10, -32)
	_G.PVEFrameTab2:Point('TOPLEFT', _G.PVEFrameTab1, 'TOPRIGHT', E.Modern and -5 or -19, 0)
	_G.PVEFrameTab3:Point('TOPLEFT', _G.PVEFrameTab2, 'TOPRIGHT', E.Modern and -5 or -19, 0)

	-- Scenario Tab
	_G.ScenarioQueueFrame:StripTextures()
	_G.ScenarioFinderFrameInset:StripTextures()
	_G.ScenarioQueueFrameBackground:SetAlpha(0)
	S:HandleDropDownBox(_G.ScenarioQueueFrameTypeDropdown, 190)
	S:HandleTrimScrollBar(_G.ScenarioQueueFrameRandomScrollFrame.ScrollBar)
	S:HandleTrimScrollBar(_G.ScenarioQueueFrameSpecific.ScrollBar)
	S:HandleButton(_G.ScenarioQueueFrameFindGroupButton)
	_G.ScenarioQueueFrameSpecificScrollFrame:StripTextures()
	_G.ScenarioQueueFrameRandomScrollFrameChildFrameMoneyRewardNameFrame:StripTextures()

	hooksecurefunc(_G.ScenarioQueueFrameSpecificScrollFrame, 'Update', LFDQueueFrameSpecificUpdate)

	-- Dungeon finder
	S:HandleButton(_G.LFDQueueFrameFindGroupButton)
	S:HandleTrimScrollBar(_G.LFDQueueFrameRandomScrollFrame.ScrollBar)

	_G.LFDParentFrame:StripTextures()
	_G.LFDParentFrameInset:StripTextures()

	HandleGoldIcon('LFDQueueFrameRandomScrollFrameChildFrameMoneyReward')

	hooksecurefunc('LFGDungeonListButton_SetDungeon', DungeonListSetDungeon)

	S:HandleDropDownBox(_G.LFDQueueFrameTypeDropdown, 200)

	-- Raid Finder
	_G.RaidFinderFrame:StripTextures()
	_G.RaidFinderFrameRoleInset:StripTextures()
	_G.RaidFinderQueueFrame:StripTextures(true)

	S:HandleDropDownBox(_G.RaidFinderQueueFrameSelectionDropdown, 200)

	S:HandleTrimScrollBar(_G.RaidFinderQueueFrameScrollFrame.ScrollBar)
	HandleGoldIcon('RaidFinderQueueFrameScrollFrameChildFrameMoneyReward')

	_G.RaidFinderFrameFindRaidButton:StripTextures()
	S:HandleButton(_G.RaidFinderFrameFindRaidButton)

	-- Skin Reward Items (This works for all frames, LFD, Raid, Scenario)
	hooksecurefunc('LFGRewardsFrame_SetItemButton', SkinItemButton)

	_G.LFGInvitePopup:StripTextures()
	_G.LFGInvitePopup:SetTemplate('Transparent')
	S:HandleButton(_G.LFGInvitePopupAcceptButton)
	S:HandleButton(_G.LFGInvitePopupDeclineButton)

	S:HandleButton(_G[_G.RaidFinderQueueFrame.PartyBackfill:GetName()..'BackfillButton'])
	S:HandleButton(_G[_G.RaidFinderQueueFrame.PartyBackfill:GetName()..'NoBackfillButton'])
	S:HandleTrimScrollBar(_G.LFDQueueFrameSpecific.ScrollBar)

	hooksecurefunc(_G.LFDQueueFrameSpecific.ScrollBox, 'Update', LFDQueueFrameSpecificUpdate)

	local LFGListFrame = _G.LFGListFrame
	LFGListFrame.CategorySelection.Inset:StripTextures()
	S:HandleButton(LFGListFrame.CategorySelection.StartGroupButton)
	LFGListFrame.CategorySelection.StartGroupButton:ClearAllPoints()
	LFGListFrame.CategorySelection.StartGroupButton:Point('BOTTOMLEFT', -1, 3)
	S:HandleButton(LFGListFrame.CategorySelection.FindGroupButton)
	LFGListFrame.CategorySelection.FindGroupButton:ClearAllPoints()
	LFGListFrame.CategorySelection.FindGroupButton:Point('BOTTOMRIGHT', -6, 3)

	LFGListFrame.NothingAvailable.Inset:StripTextures()

	local EntryCreation = LFGListFrame.EntryCreation
	EntryCreation.Inset:StripTextures()
	S:HandleButton(EntryCreation.CancelButton)
	S:HandleButton(EntryCreation.ListGroupButton)
	EntryCreation.CancelButton:ClearAllPoints()
	EntryCreation.CancelButton:Point('BOTTOMLEFT', -1, 3)
	EntryCreation.ListGroupButton:ClearAllPoints()
	EntryCreation.ListGroupButton:Point('BOTTOMRIGHT', -6, 3)
	S:HandleEditBox(EntryCreation.Description)

	S:HandleDropDownBox(EntryCreation.GroupDropdown)
	S:HandleDropDownBox(EntryCreation.ActivityDropdown, 120)
	S:HandleDropDownBox(EntryCreation.PlayStyleDropdown)

	S:HandleEditBox(EntryCreation.ItemLevel.EditBox)
	S:HandleEditBox(EntryCreation.MythicPlusRating.EditBox)
	S:HandleEditBox(EntryCreation.PVPRating.EditBox)
	S:HandleEditBox(EntryCreation.PvpItemLevel.EditBox)
	S:HandleEditBox(EntryCreation.Name)

	if E.Retail then
		S:HandleDropDownBox(EntryCreation.VoiceChat.Dropdown, 195)
	else
		S:HandleEditBox(EntryCreation.VoiceChat.EditBox)
	end

	S:HandleCheckBox(EntryCreation.ItemLevel.CheckButton)
	S:HandleCheckBox(EntryCreation.MythicPlusRating.CheckButton)
	S:HandleCheckBox(EntryCreation.PrivateGroup.CheckButton)
	S:HandleCheckBox(EntryCreation.PvpItemLevel.CheckButton)
	S:HandleCheckBox(EntryCreation.PVPRating.CheckButton)
	S:HandleCheckBox(EntryCreation.VoiceChat.CheckButton)
	S:HandleCheckBox(EntryCreation.CrossFactionGroup.CheckButton)

	EntryCreation.ActivityFinder.Dialog:StripTextures()
	EntryCreation.ActivityFinder.Dialog:SetTemplate('Transparent')
	EntryCreation.ActivityFinder.Dialog.BorderFrame:StripTextures()
	EntryCreation.ActivityFinder.Dialog.BorderFrame:SetTemplate('Transparent')

	S:HandleEditBox(EntryCreation.ActivityFinder.Dialog.EntryBox)
	S:HandleButton(EntryCreation.ActivityFinder.Dialog.SelectButton)
	S:HandleButton(EntryCreation.ActivityFinder.Dialog.CancelButton)

	_G.LFGListApplicationDialog:StripTextures()
	_G.LFGListApplicationDialog:SetTemplate('Transparent')
	S:HandleButton(_G.LFGListApplicationDialog.SignUpButton)
	S:HandleButton(_G.LFGListApplicationDialog.CancelButton)
	S:HandleEditBox(_G.LFGListApplicationDialogDescription)

	_G.LFGListInviteDialog:StripTextures()
	_G.LFGListInviteDialog:SetTemplate('Transparent')
	S:HandleButton(_G.LFGListInviteDialog.AcknowledgeButton)
	S:HandleButton(_G.LFGListInviteDialog.AcceptButton)
	S:HandleButton(_G.LFGListInviteDialog.DeclineButton)

	local SearchPanel = LFGListFrame.SearchPanel
	S:HandleEditBox(SearchPanel.SearchBox)
	S:HandleButton(SearchPanel.BackButton)
	S:HandleButton(SearchPanel.SignUpButton)

	S:OverlayButton(SearchPanel.ScrollBox.StartGroupButton, 'StartGroupButton', 135, 22, _G.START_A_GROUP, nil, nil, 'HIGH')

	SearchPanel.BackButton:ClearAllPoints()
	SearchPanel.BackButton:Point('BOTTOMLEFT', -1, 3)
	SearchPanel.BackToGroupButton:ClearAllPoints()
	SearchPanel.BackToGroupButton:Point('BOTTOMLEFT', -1, 3)
	SearchPanel.SignUpButton:ClearAllPoints()
	SearchPanel.SignUpButton:Point('BOTTOMRIGHT', -6, 3)
	SearchPanel.ResultsInset:StripTextures()
	S:HandleTrimScrollBar(SearchPanel.ScrollBar)

	if not E.Modern then -- classic MagicButton_OnLoad adds border separators to the bottom buttons
		LFGListFrame.CategorySelection.StartGroupButton.RightSeparator:Hide()
		LFGListFrame.CategorySelection.FindGroupButton.LeftSeparator:Hide()
		EntryCreation.CancelButton.RightSeparator:Hide()
		EntryCreation.ListGroupButton.LeftSeparator:Hide()
		SearchPanel.BackButton.RightSeparator:Hide()
		SearchPanel.BackToGroupButton.RightSeparator:Hide()
		SearchPanel.SignUpButton.LeftSeparator:Hide()
	end

	S:HandleButton(SearchPanel.FilterButton)
	S:HandleButton(SearchPanel.RefreshButton)
	S:HandleButton(SearchPanel.BackToGroupButton)

	SearchPanel.RefreshButton:Size(24)
	SearchPanel.RefreshButton.Icon:Point('CENTER')

	if E.Modern then -- the refresh button follows the search box, on classic it is the filter button
		SearchPanel.RefreshButton:ClearAllPoints()
		SearchPanel.RefreshButton:Point('LEFT', SearchPanel.SearchBox, 'RIGHT', 5, 0)
	else
		SearchPanel.FilterButton:Point('LEFT', SearchPanel.SearchBox, 'RIGHT', 5, 0)
	end

	S:HandleCloseButton(SearchPanel.FilterButton.ResetButton)

	local AutoCompleteFrame = SearchPanel.AutoCompleteFrame
	AutoCompleteFrame:StripTextures()
	AutoCompleteFrame:CreateBackdrop('Transparent')
	AutoCompleteFrame.backdrop:Point('TOPLEFT', AutoCompleteFrame, 'TOPLEFT', 0, 3)
	AutoCompleteFrame.backdrop:Point('BOTTOMRIGHT', AutoCompleteFrame, 'BOTTOMRIGHT', 6, 3)

	AutoCompleteFrame:Point('TOPLEFT', SearchPanel.SearchBox, 'BOTTOMLEFT', -2, -8)
	AutoCompleteFrame:Point('TOPRIGHT', SearchPanel.SearchBox, 'BOTTOMRIGHT', -4, -8)

	hooksecurefunc('LFGListSearchEntry_Update', ListSearchEntryUpdate)
	hooksecurefunc('LFGListSearchPanel_UpdateAutoComplete', ListSearchUpdateAutoComplete)
	hooksecurefunc('LFGListApplicationViewer_UpdateApplicant', ListApplicationUpdateApplicant)

	-- ApplicationViewer (Custom Groups)
	local ApplicationViewer = LFGListFrame.ApplicationViewer
	ApplicationViewer.InfoBackground:Hide() -- even the ugly borders are now an atlas on the texutre? wtf????
	ApplicationViewer.InfoBackground:CreateBackdrop('Transparent')
	ApplicationViewer.EntryName:FontTemplate()
	S:HandleCheckBox(ApplicationViewer.AutoAcceptButton)

	ApplicationViewer.Inset:StripTextures()
	ApplicationViewer.Inset:SetTemplate('Transparent')

	S:HandleButton(ApplicationViewer.NameColumnHeader)
	S:HandleButton(ApplicationViewer.RoleColumnHeader)
	S:HandleButton(ApplicationViewer.ItemLevelColumnHeader)
	S:HandleButton(ApplicationViewer.RatingColumnHeader)
	ApplicationViewer.NameColumnHeader:ClearAllPoints()
	ApplicationViewer.NameColumnHeader:Point('BOTTOMLEFT', ApplicationViewer.Inset, 'TOPLEFT', 0, 1)
	ApplicationViewer.NameColumnHeader.Label:FontTemplate()
	ApplicationViewer.RoleColumnHeader:ClearAllPoints()
	ApplicationViewer.RoleColumnHeader:Point('LEFT', ApplicationViewer.NameColumnHeader, 'RIGHT', 1, 0)
	ApplicationViewer.RoleColumnHeader.Label:FontTemplate()
	ApplicationViewer.ItemLevelColumnHeader:ClearAllPoints()
	ApplicationViewer.ItemLevelColumnHeader:Point('LEFT', ApplicationViewer.RoleColumnHeader, 'RIGHT', 1, 0)
	ApplicationViewer.ItemLevelColumnHeader.Label:FontTemplate()
	ApplicationViewer.RatingColumnHeader:ClearAllPoints()
	ApplicationViewer.RatingColumnHeader:Point('LEFT', ApplicationViewer.ItemLevelColumnHeader, 'RIGHT', 1, 0)
	ApplicationViewer.RatingColumnHeader.Label:FontTemplate()
	ApplicationViewer.PrivateGroup:FontTemplate()

	S:HandleButton(ApplicationViewer.RefreshButton)
	ApplicationViewer.RefreshButton:Size(24)
	ApplicationViewer.RefreshButton:ClearAllPoints()
	ApplicationViewer.RefreshButton:Point('BOTTOMRIGHT', ApplicationViewer.Inset, 'TOPRIGHT', 16, 4)

	S:HandleButton(ApplicationViewer.RemoveEntryButton)
	S:HandleButton(ApplicationViewer.EditButton)
	S:HandleButton(ApplicationViewer.BrowseGroupsButton)
	ApplicationViewer.EditButton:ClearAllPoints()
	ApplicationViewer.EditButton:Point('BOTTOMRIGHT', -6, 3)
	ApplicationViewer.BrowseGroupsButton:ClearAllPoints()
	ApplicationViewer.BrowseGroupsButton:Point('BOTTOMLEFT', -1, 3)
	ApplicationViewer.BrowseGroupsButton:Size(120, 22)

	S:HandleTrimScrollBar(ApplicationViewer.ScrollBar)

	hooksecurefunc('LFGListApplicationViewer_UpdateInfo', ListApplicationUpdateInfo)
	hooksecurefunc('LFGListCategorySelection_AddButton', ListCategoryAddButton)

	if E.Modern then
		hooksecurefunc(_G.LFDQueueFrameFollower.ScrollBox, 'Update', LFDQueueFrameSpecificUpdate) -- Follower Dungeons
	end
end

local function KeystoneReset(frame)
	frame:GetRegions():SetAlpha(0)
	frame.InstructionBackground:SetAlpha(0)
	frame.KeystoneSlotGlow:Hide()
	frame.SlotBG:Hide()
	frame.KeystoneFrame:Hide()
	frame.Divider:Hide()
end

local function ChallengesUpdate(frame)
	for _, child in ipairs(frame.DungeonIcons) do
		if not child.template then
			child:GetRegions():SetAlpha(0)
			child:SetTemplate()
			child.Icon:SetInside()
			S:HandleIcon(child.Icon)
		end

		child.Center:SetDrawLayer('BACKGROUND', -1)
	end
end

local function ChallengesWeeklySetup(info)
	if C_MythicPlus_GetCurrentAffixes() then
		HandleAffixIcons(info.Child)
	end
end

local function NoticeAffixSetup(affix, affixID)
	local _, _, texture = C_ChallengeMode_GetAffixInfo(affixID)
	if texture then
		affix.Portrait:SetTexture(texture)
	end
end

local function HandleChallengeDetails(frame)
	local _, region2, _, _, _, _, _, _, region9, region10, region11 = frame:GetRegions()
	region2:Hide()
	region9:Hide()
	region10:Hide()
	region11:Hide()

	frame.bg:Hide()

	frame.MapName:ClearAllPoints()
	frame.MapName:Point('TOP', 0, -20)
end

local function Kestone_OnEvent(frame, event, itemID)
	if event ~= 'CHALLENGE_MODE_KEYSTONE_SLOTTED' then return end

	local _, _, _, _, _, _, _, _, _, texture = GetItemInfo(itemID)
	if texture then
		frame.Texture:SetTexture(texture)
	end
end

function S:Blizzard_ChallengesUI()
	local ChallengesFrame = _G.ChallengesFrame
	if E.Modern then -- Mythic+ frame, Mists loads its own challenge mode frame
		ChallengesFrame:DisableDrawLayer('BACKGROUND')
		_G.ChallengesFrameInset:StripTextures()

		-- Mythic+ KeyStoneFrame
		local KeyStoneFrame = _G.ChallengesKeystoneFrame
		KeyStoneFrame:SetTemplate('Transparent')
		KeyStoneFrame.DungeonName:FontTemplate(nil, 26, 'OUTLINE')
		KeyStoneFrame.TimeLimit:FontTemplate(nil, 20, 'OUTLINE')

		S:HandleButton(KeyStoneFrame.StartButton)
		S:HandleCloseButton(KeyStoneFrame.CloseButton)
		S:HandleIcon(KeyStoneFrame.KeystoneSlot.Texture, true)

		KeyStoneFrame.KeystoneSlot:HookScript('OnEvent', Kestone_OnEvent)

		hooksecurefunc(KeyStoneFrame, 'OnKeystoneSlotted', HandleAffixIcons)
		hooksecurefunc(KeyStoneFrame, 'Reset', KeystoneReset)
		hooksecurefunc(ChallengesFrame, 'Update', ChallengesUpdate)
		hooksecurefunc(_G.ChallengesFrameWeeklyInfoMixin, 'SetUp', ChallengesWeeklySetup)

		local seasonalRewards = ChallengesFrame.SeasonalRewardsFrame
		if seasonalRewards then
			seasonalRewards.CircleMask:Hide()
			seasonalRewards.Border:SetAlpha(0)

			S:HandleIcon(seasonalRewards.Icon, true)
		end

		local NoticeFrame = _G.ChallengesFrame.SeasonChangeNoticeFrame
		S:HandleButton(NoticeFrame.Leave)

		NoticeFrame:StripTextures()
		NoticeFrame:SetTemplate()
		NoticeFrame.Center:SetInside()
		NoticeFrame.Center:SetDrawLayer('ARTWORK', 2)
		NoticeFrame.NewSeason:SetTextColor(1, .8, 0)
		NoticeFrame.NewSeason:SetShadowOffset(1, -1)
		NoticeFrame.SeasonDescription:SetTextColor(1, 1, 1)
		NoticeFrame.SeasonDescription:SetShadowOffset(1, -1)
		NoticeFrame.SeasonDescription2:SetTextColor(1, 1, 1)
		NoticeFrame.SeasonDescription2:SetShadowOffset(1, -1)
		NoticeFrame.SeasonDescription3:SetTextColor(1, .8, 0)
		NoticeFrame.SeasonDescription3:SetShadowOffset(1, -1)

		local affix = NoticeFrame.Affix
		affix.AffixBorder:Hide()
		affix.Portrait:SetTexCoords()

		hooksecurefunc(affix, 'SetUp', NoticeAffixSetup)
	else
		_G.ChallengesFrameInset:StripTextures(true)

		HandleChallengeDetails(_G.ChallengesFrameDetails)

		for i = 1, 9 do
			if i < 6 then -- bronze, silver, gold, platinum, diamond
				local rewardsRow = ChallengesFrame['RewardRow'..i]
				rewardsRow.Bg:SetTexture(E.Media.Textures.Highlight)

				if i == 1 then
					rewardsRow.Bg:SetVertexColor(0.859, 0.545, 0.204, 0.3)
				elseif i == 2 then
					rewardsRow.Bg:SetVertexColor(0.780, 0.722, 0.741, 0.3)
				elseif i == 3 then
					rewardsRow.Bg:SetVertexColor(0.945, 0.882, 0.337, 0.3)
				elseif i == 4 then
					local r, g, b = _G.CHALLENGE_PLATINUM_MEDAL_COLOR:GetRGB()
					rewardsRow.Bg:SetVertexColor(r, g, b, 0.3)
				else
					local diamond = _G.CHALLENGE_DIAMOND_MEDAL_COLOR -- Blizzard guards this one in ChallengesFrame_OnLoad
					if diamond then
						local r, g, b = diamond:GetRGB()
						rewardsRow.Bg:SetVertexColor(r, g, b, 0.3)
					else
						rewardsRow.Bg:SetVertexColor(0.224, 1, 0.988, 0.3)
					end
				end

				for j = 1, 2 do
					local button = rewardsRow['Reward'..j]

					button:CreateBackdrop()

					button.Icon:SetTexCoords()
				end
			end

			local button = ChallengesFrame['button'..i]
			if button then
				button:CreateBackdrop('Transparent')

				if i == 1 then
					button:Point('TOPLEFT', ChallengesFrame, 6, -40)
				else
					button:Point('TOP', ChallengesFrame['button'..i - 1], 'BOTTOM', 0, -8)
				end

				button.selectedTex:SetTexture(E.Media.Textures.Highlight)
				button.selectedTex:SetVertexColor(0, 0.7, 1, 0.35)
				button.selectedTex:SetAllPoints()

				local highlight = button:GetHighlightTexture()
				if highlight then
					highlight:SetTexture(E.Media.Textures.Highlight)
					highlight:SetVertexColor(1, 1, 1, 0.35)
					highlight:SetAllPoints()
				end
			end
		end
	end
end

-- /run GroupFinderVanillaStyle_LoadUI() _G.LFGParentFrame:Show()

local function LFGTabs()
	_G.LFGParentFrameTab1:ClearAllPoints()
	_G.LFGParentFrameTab1:Point('TOPLEFT', _G.LFGParentFrame, 'BOTTOMLEFT', 1, 72)

	_G.LFGParentFrameTab2:ClearAllPoints()
	_G.LFGParentFrameTab2:Point('LEFT', _G.LFGParentFrameTab1, 'RIGHT', -19, 0)
end

local function InitActivityCheckButton(button)
	local checkButton = button.CheckButton
	if checkButton.IsSkinned then return end

	-- Blizzard sets them again on refresh
	local checked = checkButton:GetCheckedTexture():GetTexture()
	local disabled = checkButton:GetDisabledCheckedTexture():GetTexture()

	S:HandleCheckBox(checkButton, nil, true)

	if E.Forever then -- Forever rows use 30px check buttons
		checkButton:Size(28)
	end

	checkButton:SetCheckedTexture(checked)
	checkButton:SetDisabledCheckedTexture(disabled)
end

local function InitActivityGroupButton(button)
	S:HandleCollapseTexture(button.ExpandOrCollapseButton)
	InitActivityCheckButton(button)
end

local function CategorySelectionAddButton(frame, btnIndex)
	local button = frame.CategoryButtons[btnIndex] -- nil when the category has no activities
	if not button or button.IsSkinned then return end

	button:SetTemplate()
	button.Icon:SetDrawLayer('BACKGROUND', 2)
	button.Icon:SetTexCoords()
	button.Icon:SetInside()
	button.HighlightTexture:SetColorTexture(1, 1, 1, 0.1)

	if E.Forever then -- Forever template: ResizeLayoutFrame (layout skips hidden regions), pushed art, GameFontNormalLarge label
		button:SetPushedTexture(E.ClearTexture)
		button.Cover:SetAlpha(0)
	else
		button.Cover:Hide()
		button.HighlightTexture:SetInside()
		button.Label:SetFontObject('GameFontNormal') -- Fix issue with labels not following changes to GameFontNormal as they should
	end

	button.IsSkinned = true
end

-- Who List rows (LFGWhoListButtonTemplate)
local function HandleWhoButton(button)
	if button.IsSkinned then return end

	button.Background:SetAlpha(0)
	button:CreateBackdrop('Transparent')
	button.backdrop:SetInside(button, 0, 1)

	local r, g, b = unpack(E.media.rgbvaluecolor)
	button.Selected:SetColorTexture(r, g, b, .25)
	button.Selected:SetInside(button.backdrop)

	local highlight = button:GetHighlightTexture()
	highlight:SetColorTexture(1, 1, 1, .25)
	highlight:SetInside(button.backdrop)

	S:HandleButton(button.InviteButton)

	button.IsSkinned = true
end

local function LFGWhoList_Update(frame)
	frame:ForEachFrame(HandleWhoButton)
end

-- Browse rows (LFGBrowseSearchEntryTemplate, LFGBrowseNestedSearchEntryTemplate, LFGBrowseSearchEntryGroupingTemplate)
local function HandleBrowseButton(button)
	if button.IsSkinned then return end

	local background = button.ResultBG
	background:SetAlpha(0)

	local selected = button.Selected -- grouping headers have no Selected or DataDisplay
	button:CreateBackdrop(selected and 'Transparent')
	button.backdrop:SetAllPoints(background)

	local highlight = button.Highlight
	highlight:SetColorTexture(1, 1, 1, .25)
	highlight:SetInside(button.backdrop)

	if selected then
		local r, g, b = unpack(E.media.rgbvaluecolor)
		selected:SetColorTexture(r, g, b, .25)
		selected:SetInside(button.backdrop)

		S:HandleButton(button.DataDisplay.DelistButton)
	end

	button.IsSkinned = true
end

local function LFGBrowse_Update(frame)
	frame:ForEachFrame(HandleBrowseButton)
end

function S:Blizzard_GroupFinder_VanillaStyle()
	if E.private.skins.blizzard.tooltip then
		TT:SetStyle(_G.LFGBrowseSearchEntryTooltip)
	end

	local LFGListingFrame = _G.LFGListingFrame
	local LFGBrowseFrame = _G.LFGBrowseFrame
	if E.Forever then -- Forever redesign: side tabs, portrait sub frames and a who list
		local LFGParentFrame = _G.LFGParentFrame
		S:HandleCloseButton(_G.LFGParentFrameCloseButton)
		_G.LFGParentFramePortrait:Kill() -- Top left eye button, shows on every OnShow

		S:HandleLargeSideTab(LFGParentFrame.ListingTab)
		S:HandleLargeSideTab(LFGParentFrame.BrowsingTab)
		S:HandleLargeSideTab(LFGParentFrame.WhoListingTab)

		S:LayoutLargeSideTabs(LFGParentFrame, { LFGParentFrame.ListingTab, LFGParentFrame.BrowsingTab, LFGParentFrame.WhoListingTab })

		-- "Old" bottom tabs are hidden by LFGVANILLA_SETTING_MODERN_STYLE

		-- Listing
		S:HandlePortraitFrame(LFGListingFrame)
		LFGListingFrame.RolesSection:StripTextures()
		LFGListingFrame.DividerFrame:Hide()

		S:HandleButton(LFGListingFrame.BackButton)
		S:HandleButton(LFGListingFrame.PostButton)
		S:HandleButton(LFGListingFrame.GroupRoleButtons.RolePollButton)
		S:HandleDropDownBox(LFGListingFrame.GroupRoleButtons.RoleDropdown, 180)
		local ListingComment = _G.LFGListingComment
		S:HandleEditBox(ListingComment)
		ListingComment.backdrop:Point('TOPLEFT', -6, 2)
		ListingComment.backdrop:Point('BOTTOMRIGHT', 6, -2)

		local ActivityView = LFGListingFrame.ActivityView
		S:HandleTrimScrollBar(ActivityView.ScrollBar)
		S:HandleCheckBox(ActivityView.LevelRangesCheckbox.Checkbox)
		ActivityView.BarTop:SetAlpha(0)
		ActivityView.BarMiddle:SetAlpha(0)

		local PlayStyleDropdown = ActivityView.PlayStyleDropdown
		if PlayStyleDropdown then
			S:HandleDropDownBox(PlayStyleDropdown, 230)
		end

		-- 220 is the width Blizzard sets in LFGListingMixin:OnLoad
		S:HandleDropDownBox(ActivityView.VoiceChatDropdown, 220)

		-- Browse
		S:HandlePortraitFrame(LFGBrowseFrame)
		S:HandleTrimScrollBar(LFGBrowseFrame.ScrollBar)
		hooksecurefunc(LFGBrowseFrame.ScrollBox, 'Update', LFGBrowse_Update)

		S:HandleButton(LFGBrowseFrame.SendMessageButton)
		S:HandleButton(LFGBrowseFrame.GroupInviteButton)
		S:HandleDropDownBox(LFGBrowseFrame.CategoryDropdown, 140)

		local ActivityDropdown = LFGBrowseFrame.ActivityDropdown
		S:HandleDropDownBox(ActivityDropdown, 180)
		S:HandleCloseButton(ActivityDropdown.ResetButton)

		local RefreshButton = LFGBrowseFrame.RefreshButton
		S:HandleButton(RefreshButton)
		RefreshButton:Size(21) -- dropdown height minus the backdrop insets
		RefreshButton:ClearAllPoints()
		RefreshButton:Point('LEFT', ActivityDropdown.backdrop, 'RIGHT', 3, 0)
		RefreshButton.Icon:Point('CENTER')

		LFGBrowseFrame.OptionsButton:ClearAllPoints()
		LFGBrowseFrame.OptionsButton:Point('LEFT', RefreshButton, 'RIGHT', 4, 0)

		-- Who List
		local LFGWhoListFrame = _G.LFGWhoListFrame
		S:HandlePortraitFrame(LFGWhoListFrame)
		S:HandleTrimScrollBar(LFGWhoListFrame.ScrollBar)
		hooksecurefunc(LFGWhoListFrame.ScrollBox, 'Update', LFGWhoList_Update)

		local EditBox = LFGWhoListFrame.EditBox
		EditBox:CreateBackdrop()
		EditBox.Left:SetAlpha(0)
		EditBox.Middle:SetAlpha(0)
		EditBox.Right:SetAlpha(0)

		local WhoSearch = LFGWhoListFrame.WhoSearch
		S:HandleButton(WhoSearch)
		WhoSearch:ClearAllPoints()
		WhoSearch:Point('TOPLEFT', EditBox.backdrop, 'TOPRIGHT', 1, 0)
		WhoSearch:Point('BOTTOMLEFT', EditBox.backdrop, 'BOTTOMRIGHT', 1, 0)
		WhoSearch:Width(36)

		local FilterDropdown = LFGWhoListFrame.FilterDropdown
		S:HandleButton(FilterDropdown)

		local ResetButton = FilterDropdown.ResetButton
		S:HandleCloseButton(ResetButton)
		ResetButton:ClearAllPoints()
		ResetButton:Point('CENTER', FilterDropdown, 'TOPRIGHT', 0, 0)
	else
		-- Main Frame and both Tabs
		_G.LFGParentFramePortrait:Kill()
		_G.LFGListingFrameActivityViewBarLeft:StripTextures()
		_G.LFGListingFrameActivityViewBarMiddle:StripTextures()
		_G.LFGListingFrameActivityViewBarRight:StripTextures()
		-- S:HandleTrimScrollBar(_G.LFGListingFrameActivityViewScrollBar) -- confirmed to taint

		S:HandleFrame(LFGListingFrame, true, nil, 11, -12, -30, 72)
		LFGListingFrame:HookScript('OnShow', LFGTabs)

		S:HandleTrimScrollBar(_G.LFGBrowseFrameScrollBar)
		S:HandleFrame(LFGBrowseFrame, true, nil, 11, -12, -30, 72)
		LFGBrowseFrame:HookScript('OnShow', LFGTabs)

		-- Buttons
		for _, button in next, { _G.LFGListingFrameBackButton, _G.LFGListingFramePostButton, _G.LFGBrowseFrameSendMessageButton, _G.LFGBrowseFrameGroupInviteButton } do
			S:HandleButton(button)
		end

		_G.LFGListingFrameBackButton:ClearAllPoints()
		_G.LFGListingFrameBackButton:Point('TOPLEFT', _G.LFGParentFrameTab1, 'TOPLEFT', 14, 24)
		_G.LFGBrowseFrameSendMessageButton:ClearAllPoints()
		_G.LFGBrowseFrameSendMessageButton:Point('TOPLEFT', _G.LFGParentFrameTab1, 'TOPLEFT', 14, 24)

		_G.LFGListingFramePostButton:Point('BOTTOMRIGHT', LFGListingFrame, 'BOTTOMRIGHT', -40, 76)
		_G.LFGBrowseFrameGroupInviteButton:Point('BOTTOMRIGHT', LFGBrowseFrame, 'BOTTOMRIGHT', -40, 76)

		_G.LFGBrowseFrameActivityDropdown.ResetButton:ClearAllPoints()
		_G.LFGBrowseFrameActivityDropdown.ResetButton:Point('TOPRIGHT', _G.LFGBrowseFrameActivityDropdown, 'TOPRIGHT', 0, 16)

		S:HandleButton(_G.LFGListingFrameGroupRoleButtonsInitiateRolePoll)
		S:HandleEditBox(_G.LFGListingComment)

		-- DropDowns
		S:HandleDropDownBox(_G.LFGListingFrameGroupRoleButtonsRoleDropdown, 180)
		S:HandleDropDownBox(_G.LFGBrowseFrameActivityDropdown, 180)
		S:HandleDropDownBox(_G.LFGBrowseFrameCategoryDropdown, 140)

		_G.LFGBrowseFrameCategoryDropdown:ClearAllPoints()
		_G.LFGBrowseFrameCategoryDropdown:Point('TOPLEFT', _G.LFGParentFrame, 'TOPLEFT', 22, -90)
		_G.LFGBrowseFrameActivityDropdown:ClearAllPoints()
		_G.LFGBrowseFrameActivityDropdown:Point('LEFT', _G.LFGBrowseFrameCategoryDropdown, 'RIGHT', 4, 0)

		-- Refresh
		S:HandleButton(_G.LFGBrowseFrameRefreshButton)
		_G.LFGBrowseFrameRefreshButton:Size(22, 22)
		_G.LFGBrowseFrameRefreshButton:ClearAllPoints()
		_G.LFGBrowseFrameRefreshButton:Point('BOTTOM', _G.LFGBrowseFrame.backdrop.Center, 'BOTTOM', 0, 4)

		S:HandleTab(_G.LFGParentFrameTab1)
		S:HandleTab(_G.LFGParentFrameTab2)

		local closeButton = _G.LFGParentFrame:GetChildren() -- unnamed UIPanelCloseButton
		S:HandleCloseButton(closeButton)
		closeButton:ClearAllPoints()
		closeButton:Point('TOPRIGHT', -26, -6)
	end

	-- CheckBoxes
	for _, roleButton in next, LFGListingFrame.SoloRoleButtons.RoleButtons do
		S:HandleCheckBox(roleButton.CheckButton, nil, nil, true)
	end

	S:HandleCheckBox(LFGListingFrame.NewPlayerFriendlyButton.CheckButton, nil, nil, true)

	hooksecurefunc('LFGListingCategorySelection_AddButton', CategorySelectionAddButton)
	hooksecurefunc('LFGListingActivityView_InitActivityButton', InitActivityCheckButton)
	hooksecurefunc('LFGListingActivityView_InitActivityGroupButton', InitActivityGroupButton)
end

function S:RolePollPopup()
	S:HandleFrame(_G.RolePollPopup)
	S:HandleButton(_G.RolePollPopupAcceptButton)

	for _, roleButton in next, { _G.RolePollPopupRoleButtonTank, _G.RolePollPopupRoleButtonHealer, _G.RolePollPopupRoleButtonDPS } do
		local checkButton = roleButton.checkButton
		S:HandleCheckBox(checkButton, nil, nil, true)
		checkButton.backdrop:SetInside()
		checkButton:Size(18)
	end
end

function S:LFGReadyCheckPopup()
	local LFGReadyCheckPopup = _G.LFGReadyCheckPopup
	LFGReadyCheckPopup:SetTemplate('Transparent')
	LFGReadyCheckPopup.Border:Hide()

	S:HandleButton(LFGReadyCheckPopup.YesButton)
	S:HandleButton(LFGReadyCheckPopup.NoButton)
end

-- Forever loads these from Blizzard_LFGUtil, without the PVEFrame group finder that skins them on Retail
function S:Blizzard_LFGUtil()
	local LFGInvitePopup = _G.LFGInvitePopup
	LFGInvitePopup:StripTextures()
	LFGInvitePopup:SetTemplate('Transparent')
	S:HandleButton(_G.LFGInvitePopupAcceptButton)
	S:HandleButton(_G.LFGInvitePopupDeclineButton)

	for _, roleButton in next, { _G.LFGInvitePopupRoleButtonTank, _G.LFGInvitePopupRoleButtonHealer, _G.LFGInvitePopupRoleButtonDPS } do
		local checkButton = roleButton.checkButton
		if checkButton:GetScale() ~= 1 then
			checkButton:SetScale(1)
		end

		S:HandleCheckBox(checkButton, nil, nil, true)
		checkButton.backdrop:SetInside()
		checkButton:Size(18)
	end

	hooksecurefunc('LFG_EnableRoleButton', EnableRoleButton)
	hooksecurefunc('LFG_DisableRoleButton', DisableRoleButton)
	hooksecurefunc('LFG_PermanentlyDisableRoleButton', PermanentlyDisableRoleButton)

	-- Brawl & Solo Shuffle
	local ReadyStatus = _G.ReadyStatus
	ReadyStatus:StripTextures()
	ReadyStatus:SetTemplate('Transparent')
	S:HandleCloseButton(ReadyStatus.CloseButton)
end
