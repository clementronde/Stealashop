--!strict
-- FreeGiftAutoOpen (Clément 14/12 : « Apres 10 min de jeu montrer la fentre free gift » ; Features.FreeGiftAutoOpen /
-- FreeGiftAutoOpenDev ; durée : Config/Rewards.GroupGift.AutoOpenSeconds). Règle lue par RewardsController (client) : la
-- page Free Gift de UI_Rewards s'ouvre seule, une fois par séance, après AutoOpenSeconds s de jeu dans la séance. Jamais
-- pendant le tuto, ni par-dessus une autre fenêtre (UI_Rewards compris) ou un masque du HUD (ouverture de colis, poursuite,
-- cinématique) : on attend qu'ils se ferment. Jamais si le cadeau du groupe est pris, ni tant que son état n'est pas connu.
-- Module sans état ni service Roblox (banc clement1412).
--
-- API :
--   FreeGiftAutoOpen.Due(state) -> boolean   faut-il ouvrir maintenant ? state : voir le type State
--   FreeGiftAutoOpen.OtherWindow(playerGui, except) -> boolean
--       une fenêtre est allumée : un ScreenGui de playerGui, autre que `except`, Enabled, avec un attribut ScreenGroup non
--       vide (le groupe des fenêtres de Clément, Controllers/UI/Motion)

local GROUP_ATTRIBUTE = "ScreenGroup" -- même nom que Controllers/UI/Motion

export type State = {
	On: boolean, -- interrupteur allumé
	Done: boolean, -- déjà ouverte seule dans cette séance
	GiftOn: boolean, -- le cadeau du groupe existe (RewardsController giftOn)
	Claimed: any, -- attribut Rewards.GroupGift.Claim.ClaimedAttribute du Player (false : pas pris ; nil : pas encore connu)
	PlayedSeconds: number, -- secondes de jeu depuis le début de la séance
	AfterSeconds: number, -- Rewards.GroupGift.AutoOpenSeconds
	TutorialStep: any, -- attribut TutorialStep du Player (> 0 : tuto en cours)
	RewardsOpen: boolean, -- UI_Rewards déjà ouvert
	OtherWindow: boolean, -- une autre fenêtre allumée (OtherWindow)
	Masked: boolean, -- un masque du HUD est posé (Controllers/UI/HudMask.IsActive())
}

local FreeGiftAutoOpen = {}

function FreeGiftAutoOpen.Due(state: State): boolean
	if state.On ~= true or state.Done == true or state.GiftOn ~= true or state.Claimed ~= false then
		return false
	end
	if type(state.PlayedSeconds) ~= "number" or type(state.AfterSeconds) ~= "number" or state.PlayedSeconds < state.AfterSeconds then
		return false
	end
	if type(state.TutorialStep) == "number" and state.TutorialStep > 0 then
		return false
	end
	return not (state.RewardsOpen or state.OtherWindow or state.Masked)
end

function FreeGiftAutoOpen.OtherWindow(playerGui: Instance?, except: Instance?): boolean
	if playerGui == nil then
		return false
	end
	for _, child in playerGui:GetChildren() do
		if child ~= except and child:IsA("ScreenGui") and (child :: ScreenGui).Enabled then
			local group = child:GetAttribute(GROUP_ATTRIBUTE)
			if type(group) == "string" and group ~= "" then
				return true
			end
		end
	end
	return false
end

return FreeGiftAutoOpen
