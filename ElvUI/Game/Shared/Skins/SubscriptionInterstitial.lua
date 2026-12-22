local E, L, V, P, G = unpack(ElvUI)
local S = E:GetModule('Skins')

local _G = _G

S:AddCallbackForAddon('Blizzard_SubscriptionInterstitialUI', nil, nil, nil, nil, nil, 'subscriptionInterstitial')

-- /run SubscriptionInterstitial_LoadUI(); _G.SubscriptionInterstitialFrame:Show()
function S:Blizzard_SubscriptionInterstitialUI()
	local SubscriptionInterstitial = _G.SubscriptionInterstitialFrame

	SubscriptionInterstitial:StripTextures()
	SubscriptionInterstitial:SetTemplate('Transparent')

	if SubscriptionInterstitial.ShadowOverlay then
		SubscriptionInterstitial.ShadowOverlay:Hide()
	end

	S:HandleCloseButton(SubscriptionInterstitial.CloseButton)
	S:HandleButton(SubscriptionInterstitial.ClosePanelButton)
end
