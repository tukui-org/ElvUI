local E, L, V, P, G = unpack(ElvUI)
local S = E:GetModule('Skins')

local _G = _G
local next = next
local hooksecurefunc = hooksecurefunc

local ShouldAurasBeSecret = C_Secrets.ShouldAurasBeSecret
local ShouldCooldownsBeSecret = C_Secrets.ShouldCooldownsBeSecret

local data = S:AddCallbackForAddon('Blizzard_CooldownViewer', nil, nil, nil, nil, nil, 'cooldownManager')
data.eventFrame = CreateFrame('Frame')

function data:HandleHeaders(header)
	header.HighlightMiddle:SetAlpha(0)
	header.HighlightLeft:SetAlpha(0)
	header.HighlightRight:SetAlpha(0)
	header.Middle:Hide()
	header.Left:Hide()
	header.Right:Hide()

	S:HandleButton(header)

	header.IsSkinned = true
end

function data:HandleSettingItem(item)
	if item.IsSkinned then return end

	item.Highlight:SetColorTexture(1, 1, 1, .25)
	item.Highlight:SetAllPoints(item.Icon)
	S:HandleIcon(item.Icon, true)

	item.IsSkinned = true
end

function data:HandleSettingItemPool()
	for frame in self:EnumerateActive() do
		data:HandleSettingItem(frame)
	end
end

function data:CountText(text)
	local db = E.db.general.cooldownManager
	text:SetIgnoreParentScale(true)
	text:ClearAllPoints()
	text:Point(db.countPosition, db.countxOffset, db.countyOffset)
	text:FontTemplate(db.countFont, db.countFontSize, db.countFontOutline)

	local color = db.countFontColor
	if color then
		text:SetTextColor(color.r, color.g, color.b)
	end
end

function data:UpdateTextContainer(container)
	local applications = container.Applications -- a frame holding the text on icon items, the text itself on bar items
	if applications then
		data:CountText(applications.Applications or applications)
	end

	local chargeText = container.ChargeCount and container.ChargeCount.Current
	if chargeText then
		data:CountText(chargeText)
	end
end

function data:UpdateTextBar(bar)
	local db = E.db.general.cooldownManager
	bar.Name:ClearAllPoints()
	bar.Name:Point(db.namePosition, db.namexOffset, db.nameyOffset)
	bar.Name:FontTemplate(db.nameFont, db.nameFontSize, db.nameFontOutline)

	local color = db.nameFontColor
	if color then
		bar.Name:SetTextColor(color.r, color.g, color.b)
	end

	bar.Duration:ClearAllPoints()
	bar.Duration:Point(db.durationPosition, db.durationxOffset, db.durationyOffset)
	bar.Duration:FontTemplate(db.durationFont, db.durationFontSize, db.durationFontOutline)

	color = db.durationFontColor
	if color then
		bar.Duration:SetTextColor(color.r, color.g, color.b)
	end
end

function data:HandleIcon(container, icon)
	data:UpdateTextContainer(container)
	S:HandleIcon(icon, true)

	for _, region in next, { container:GetRegions() } do
		if region:IsObjectType('Texture') then
			local texture = region:GetTexture()
			local atlas = region:GetAtlas()

			if E:NotSecretValue(texture) and texture == 6707800 then
				region:SetTexture(E.media.blankTex)
			elseif E:NotSecretValue(atlas) and atlas == 'UI-HUD-CoolDownManager-IconOverlay' then -- 6704514
				region:SetAlpha(0)
			end
		end
	end
end

function data:HandleBar(frame, bar)
	data:UpdateTextBar(bar)

	local icon = frame.Icon
	bar:Point('LEFT', icon, 'RIGHT', 3, 0)
	data:HandleIcon(icon, icon.Icon)

	local statusBarTex = bar:GetStatusBarTexture()
	statusBarTex:SetTexture(E.media.normTex)
	statusBarTex:ClearTextureSlice()
	statusBarTex:SetTextureSliceMode(0)

	for _, region in next, { bar:GetRegions() } do
		if region:IsObjectType('Texture') then
			local atlas = region:GetAtlas()

			if atlas == 'UI-HUD-CoolDownManager-Bar' then
				region:Point('TOPLEFT', 1, 0)
				region:Point('BOTTOMLEFT', -1, 0)
			elseif atlas == 'UI-HUD-CoolDownManager-Bar-BG' and not region.backdrop then
				region:StripTextures()
				region:CreateBackdrop('Transparent', nil, true)
				region.backdrop:SetOutside()
			end
		end
	end
end

function data:HandleItemFrame(frame)
	if frame.Cooldown then
		E:RegisterCooldown(frame.Cooldown, 'cdmanager')
	end

	if frame.Bar then
		data:HandleBar(frame, frame.Bar)
	elseif frame.Icon then
		data:HandleIcon(frame, frame.Icon)
	end
end

function data:AcquireItemFrame(frame)
	if ShouldCooldownsBeSecret() or ShouldAurasBeSecret() then
		data.pending = true
	else
		data:HandleItemFrame(frame)
	end
end

function data:HandleViewer(element)
	for frame in element.itemFramePool:EnumerateActive() do
		data:HandleItemFrame(frame)
	end
end

function data:HookViewer(element)
	hooksecurefunc(element, 'OnAcquireItemFrame', data.AcquireItemFrame)

	if ShouldCooldownsBeSecret() or ShouldAurasBeSecret() then
		data.pending = true
	else
		data:HandleViewer(element)
	end
end

function data:RestrictionChanged()
	if not data.pending or ShouldCooldownsBeSecret() or ShouldAurasBeSecret() then return end

	data.pending = nil

	data:HandleViewer(_G.UtilityCooldownViewer)
	data:HandleViewer(_G.BuffBarCooldownViewer)
	data:HandleViewer(_G.BuffIconCooldownViewer)
	data:HandleViewer(_G.EssentialCooldownViewer)
end

function data:UpdateViewer(element)
	for frame in element.itemFramePool:EnumerateActive() do
		if frame.Bar then
			data:UpdateTextBar(frame.Bar)
			data:UpdateTextContainer(frame.Icon)
		elseif frame.Icon then
			data:UpdateTextContainer(frame)
		end
	end
end

function S:CooldownManager_UpdateViewers()
	if ShouldCooldownsBeSecret() or ShouldAurasBeSecret() then
		data.pending = true
		return
	end

	data:UpdateViewer(_G.UtilityCooldownViewer)
	data:UpdateViewer(_G.BuffBarCooldownViewer)
	data:UpdateViewer(_G.BuffIconCooldownViewer)
	data:UpdateViewer(_G.EssentialCooldownViewer)
end

do
	local hookedItemPools = {}

	local function RefreshContent(content)
		for _, child in next, { content:GetChildren() } do
			local header = child.Header
			if header and not header.IsSkinned then
				data:HandleHeaders(child.Header)
			end

			local itemPool = child.itemPool
			if itemPool and not hookedItemPools[itemPool] then
				hookedItemPools[itemPool] = true

				data.HandleSettingItemPool(itemPool)

				hooksecurefunc(itemPool, 'Acquire', data.HandleSettingItemPool)
			end
		end
	end

	function data:RefreshLayout()
		local CooldownViewer = _G.CooldownViewerSettings
		RefreshContent(CooldownViewer.CooldownScroll.Content)
		RefreshContent(CooldownViewer.GroupBuffFilter.Scroll.Content)
	end
end

function data:HandleAbilityTabs(viewer)
	for _, tab in next, viewer.TabButtons do
		S:HandleLargeSideTab(tab)
	end

	S:LayoutLargeSideTabs(viewer, viewer.TabButtons)
end

function data:HookSettings(viewer)
	S:HandlePortraitFrame(viewer)
	S:HandleEditBox(viewer.SearchBox)
	S:HandleTrimScrollBar(viewer.CooldownScroll.ScrollBar)
	S:HandleTrimScrollBar(viewer.GroupBuffFilter.Scroll.ScrollBar)
	S:HandleButton(viewer.UndoButton)
	S:HandleDropDownBox(viewer.LayoutDropdown)

	data:HandleAbilityTabs(viewer)
	data:RefreshLayout()

	hooksecurefunc(viewer, 'RefreshLayout', data.RefreshLayout)
end

function S:Blizzard_CooldownViewer()
	local db = E.db.general.cooldownManager
	E:UpdateClassColor(db.nameFontColor)
	E:UpdateClassColor(db.durationFontColor)
	E:UpdateClassColor(db.countFontColor)

	data:HookViewer(_G.UtilityCooldownViewer)
	data:HookViewer(_G.BuffBarCooldownViewer)
	data:HookViewer(_G.BuffIconCooldownViewer)
	data:HookViewer(_G.EssentialCooldownViewer)
	data:HookSettings(_G.CooldownViewerSettings)

	data.eventFrame:RegisterEvent('ADDON_RESTRICTION_STATE_CHANGED')
	data.eventFrame:SetScript('OnEvent', data.RestrictionChanged)

	local ImportLayoutDialog = _G.CooldownViewerImportLayoutDialog
	ImportLayoutDialog.Border:Hide()
	ImportLayoutDialog:SetTemplate('Transparent')

	S:HandleButton(ImportLayoutDialog.AcceptButton)
	S:HandleButton(ImportLayoutDialog.CancelButton)
	S:HandleEditBox(ImportLayoutDialog.ImportBox)
	S:HandleEditBox(ImportLayoutDialog.LayoutNameEditBox)
	ImportLayoutDialog.LayoutNameEditBox.backdrop:NudgePoint(0, -3, nil, 'TOPLEFT')
	ImportLayoutDialog.LayoutNameEditBox.backdrop:NudgePoint(10, 3, nil, 'BOTTOMRIGHT')

	local LayoutDialog = _G.CooldownViewerLayoutDialog
	LayoutDialog.Border:Hide()
	LayoutDialog:SetTemplate('Transparent')

	S:HandleButton(LayoutDialog.AcceptButton)
	S:HandleButton(LayoutDialog.CancelButton)
	S:HandleEditBox(LayoutDialog.LayoutNameEditBox)
	LayoutDialog.LayoutNameEditBox.backdrop:NudgePoint(0, -3, nil, 'TOPLEFT')
	LayoutDialog.LayoutNameEditBox.backdrop:NudgePoint(0, 3, nil, 'BOTTOMRIGHT')
end
