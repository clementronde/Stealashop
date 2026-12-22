--!strict
-- Réglages des invites E dynamiques (Cantin et Clément 22/12 ; Features.PromptDynamic / PromptDynamicDev,
-- PromptDynamicController). Distances, tailles, opacités et durées : celles de la barre de PV des vitres
-- (Config/Shatter.OnGlass, L-889), ramenées à la portée de chaque invite. Ici, seulement ce qui est propre aux invites.

local DeepFreeze = require(script.Parent.DeepFreeze)

local PromptDynamic = {
	Asset = "BB_Prompt", -- modèle facultatif de Clément (Contract/UI), dans ReplicatedStorage/Assets/UI
	MinHeightPx = 44, -- jamais plus petite, au doigt comme au clavier : utilisable jusqu'au bout de sa portée
	MinTextPx = 11, -- plus petit texte (skill sas-ui)
	MaxObjectSide = 24, -- V0 : studs ; objet plus grand (façade, trou noir…) : l'invite reste à son point d'origine
	BoxRefresh = 0.25, -- V0 : s entre deux lectures de la boîte d'un modèle (comme Shared/BigItemPrompt)
	ShelfMatchDistance = 4, -- V0 : studs entre le ShelfSlot_xx de l'invite et son colis (comme Config/Outlines.FocusMatchDistance)
	ScreenMargin = 12, -- V0 : px gardés entre l'invite et les bords de l'écran
	TutorialGap = 8, -- V0 : px entre l'invite et l'anneau « HOLD » du tuto (clavier et manette)
}

return DeepFreeze(PromptDynamic)
