--!strict
-- Objet tenu en main (demande de Cantin du 2026-11-14, agent a142) : un objet de l'inventaire choisi dans la
-- barre du bas UI_Hotbar va dans la main du joueur, comme un outil, à la taille qu'il a sur un présentoir
-- (HeldItemService, serveur ; HotbarController et InventoryController, client).
--
-- Toutes les valeurs sont des V0 proposés, absents du doc. Unités : studs, degrés, secondes.
--
-- Prise en main (Tool.Grip) : repère de la main droite pendant la pose « outil en main » de Roblox (bras
-- tendu devant) : X vers la droite du joueur, Y vers le haut, -Z devant lui. Boîte de l'objet = boîte de
-- ses pièces dans le repère de son pivot, sans la pièce du halo (RarityHalo), mutation de taille comprise.
--   - petit objet (plus grand côté ≤ LargeSize) : tenu au bout de la main, son centre à la hauteur de la
--     main, sa face arrière à Forward studs devant elle ;
--   - gros objet (plus grand côté > LargeSize : souvent Big, Huge, Colossal) : tenu par-dessous, devant le
--     corps : son bas à LargeBelowHand studs sous la main, décalé de LargeCenterShift studs vers la gauche
--     (la main droite est à environ 1,5 stud du milieu du corps d'un R15), sa face arrière à Forward studs
--     devant la main. Il monte au-dessus de la main au lieu de traîner par terre et reste centré devant
--     le joueur, lisible pour les autres.
-- Yaw : rotation de l'objet autour de la verticale (0 = sa face avant -Z regarde devant le joueur, comme
-- s'il le montrait ; 180 = tournée vers lui). Seuls 0 et 180 gardent la règle de la face arrière.

local DeepFreeze = require(script.Parent.DeepFreeze)

-- a469 : module de Config chargé s'il est là (bancs à liste de modules fixe), comme Config/Outlines.
local function optional(name: string): any
	local found, module = pcall(function(): any
		return script.Parent:FindFirstChild(name)
	end)
	if found and module ~= nil then
		local ok, result = pcall(require, module :: any)
		if ok and type(result) == "table" then
			return result
		end
	end
	return {}
end
local Features: any = optional("Features")
local ProductIds: any = optional("ProductIds")

local HeldItem = {
	Forward = 0.1, -- V0 proposé, absent du doc : studs entre la main et la face arrière de l'objet
	-- V0 proposé, absent du doc : plus grand côté (studs) au-delà duquel l'objet est « gros ». a418 (décision de Cantin
	-- 23/11, variante A2) : 5 (avant 2,5), sinon l'objet de base (3,2 studs) serait tenu par-dessous devant le torse.
	LargeSize = 5,
	LargeBelowHand = 0.6, -- V0 proposé, absent du doc : studs entre le bas d'un gros objet et la main
	LargeCenterShift = 1.5, -- V0 proposé, absent du doc : studs vers la gauche (gros objet centré devant le corps)
	Yaw = 0, -- V0 proposé, absent du doc : degrés
	-- a531 (L-500, Cantin 28/11 : « tous les objets tenus en main sont penchés ») : inclinaison qui redresse l'objet
	-- tenu, en degrés. La pose « outil en main » de Roblox (animation toolnone du script Animate R15) tient la main un
	-- peu plus bas que l'horizontale : l'objet, posé droit dans le repère de la main, penche avec elle. Il reste à la
	-- même place devant la main (Forward, LargeBelowHand, LargeCenterShift inchangés) et tourne sur son centre.
	--   Pitch : autour de l'axe X de la main (gauche-droite). Haut de l'objet penché vers l'avant (loin du joueur) :
	--           augmenter Pitch ; penché vers l'arrière (vers le joueur) : le baisser (négatif permis).
	--   Roll  : autour de l'axe avant de la main (-Z). Haut de l'objet penché vers la gauche du joueur : augmenter
	--           Roll ; penché vers sa droite : le baisser (négatif permis).
	-- Régler par pas de 2 à 5 degrés. Pitch = Roll = 0 : l'objet tenu comme avant. Lu seulement si Level est vrai
	-- (Features.HeldItemLevel partout, ou HeldItemLevelDev dans le jeu DEV) ; coupé : Tool.Grip exactement comme avant.
	-- Mesuré le 09/12 sans Play (Cantin : « le meilleur truc possible ») : poses des animations (KeyframeSequenceProvider)
	-- posées sur les articulations d'un clone hors jeu de ServerStorage/AnimRigs/Rig_Player (R15), repère de la main =
	-- RightHand * RightGripAttachment, inclinaison de son axe Y par rapport au HumanoidRootPart, sur toutes les images clés,
	-- torse neutre puis torse de l'idle R15 de Roblox (507766388). Résultats (haut de l'objet, sans correction) :
	--   ToolIdle_Item (objet à une main, ToolIdle allumé) : 2,0° vers l'avant torse neutre, 2,2 à 3,3° (moyenne 2,8°)
	--     avec l'idle ; 0,5° vers la droite en moyenne avec l'idle. D'où Pitch = 3 et Roll = -1.
	--   HoldItem (objet à deux mains, AnimationController.NeedsTwoHands) : 3,0 à 4,5° vers l'arrière (moyenne 3,7°), 0° de
	--     côté. D'où HoldPitch = -4 et HoldRoll = 0.
	--   toolnone de Roblox (ToolIdle coupé, PROD au 09/12) : 2,0° vers l'arrière (Pitch serait -2) ; pas réglé à part : à
	--     revoir si Level est allumé en PROD sans ToolIdle.
	Pitch = 3, -- V0 mesuré le 09/12 sur ToolIdle_Item (voir plus haut), absent du doc : degrés
	Roll = -1, -- V0 mesuré le 09/12 sur ToolIdle_Item avec l'idle R15 (voir plus haut), absent du doc : degrés
	-- Objet tenu à deux mains (même règle qu'AnimationController.NeedsTwoHands : attribut Weight du modèle ≥
	-- Config/Weight.TwoHandsFrom, sinon taille Big, Huge, Colossal, Titan ou Cosmic) : la pose HoldItem remplace celle de
	-- ToolIdle_Item, ces deux valeurs remplacent Pitch et Roll. Mêmes sens.
	HoldPitch = -4, -- V0 mesuré le 09/12 sur HoldItem (voir plus haut), absent du doc : degrés
	HoldRoll = 0, -- V0 mesuré le 09/12 sur HoldItem, absent du doc : degrés
	-- Revérification de l'objet tenu (encore à lui, pas exposé, pas vendu, pas au coffre-fort, pas posé au sol).
	-- Chaque changement de l'inventaire la fait aussi tout de suite.
	CheckInterval = 0.25, -- V0 proposé, absent du doc : secondes
	-- Vague 44 (a152, réponse de Cantin du 2026-11-14 : « oui en main ») : un objet volé ramené à sa boutique
	-- (PvPService, dépôt) va dans la main du voleur s'il a les mains libres, sinon dans la barre du bas ou
	-- l'inventaire, jamais tout seul sur un présentoir (inventaire plein : le vol échoue, l'objet revient).
	-- false : l'ancien déroulé (présentoir libre le plus proche, sinon l'inventaire).
	DepositToHand = true,
	-- Noms posés par HeldItemService (lus par InventoryController et HotbarController) :
	ToolAttribute = "HeldItemUid", -- sur le Tool de l'objet tenu : son uid
	PlayerAttribute = "HeldItem", -- sur le Player : uid de l'objet tenu, absent sinon
	ModelName = "HeldItem", -- le modèle de l'objet, dans le Tool
	CarriedTag = "CarriedItem", -- tag de code de CarryService : MutationFxController y montre l'effet de la mutation
	-- a178 : objet tenu encore sous antivol (profil AntiTheft) ; UnboxController y pose BB_AntiTheft. UnlockAt =
	-- heure serveur de la fin (absent : antivol pas encore lancé, verrou montré sans minuteur).
	LockedAttribute = "AntiTheft",
	UnlockAtAttribute = "UnlockAt",
	-- a469 (Cantin, 25/11 : « il y a que moi qui le vois, faudrait que tous les joueurs le voient ») : le revenu de
	-- l'objet tenu ($/s, mutation et poids compris, sans bonus : la règle d'InventoryService) est posé par le serveur
	-- sur le Tool (HeldItemService) et HeldIncomeController montre BB_HeldIncome au-dessus de l'objet tenu par chaque
	-- joueur, pas seulement le sien. Allumé partout (Features.HeldIncomeAll) ou dans le jeu DEV seulement
	-- (Features.HeldIncomeAllDev et ProductIds.IsDev) ; coupé : rien n'est posé, le porteur seul le voit (comme avant).
	IncomeForAll = Features.HeldIncomeAll == true or (Features.HeldIncomeAllDev == true and ProductIds.IsDev == true),
	IncomeAttribute = "HeldIncome", -- sur le Tool : $/s de l'objet (nombre), écrit par le serveur seul
	-- a531 : inclinaison Pitch et Roll appliquée (Features.HeldItemLevel partout, HeldItemLevelDev dans le jeu DEV).
	Level = Features.HeldItemLevel == true or (Features.HeldItemLevelDev == true and ProductIds.IsDev == true),
	-- Cantin 28/11 (objet qui flotte devant la main) : la main prend un petit objet (plus grand côté ≤ LargeSize) par le
	-- bas au lieu de le poser devant elle. Allumé partout (Features.HeldItemHandGrip) ou dans le jeu DEV seulement
	-- (HeldItemHandGripDev et ProductIds.IsDev) ; coupé : Forward et la boîte de toutes les pièces, comme avant.
	-- Allumé, la boîte de l'objet ignore aussi ses pièces invisibles (Transparency = 1 : socle, zone de clic…), sauf si
	-- toutes le sont. Gros objets inchangés (LargeBelowHand, LargeCenterShift, Forward).
	HandGrip = Features.HeldItemHandGrip == true or (Features.HeldItemHandGripDev == true and ProductIds.IsDev == true),
	-- Cantin 17/12 soir (Features.HeldItemInfo partout, HeldItemInfoDev dans le jeu DEV) : l'objet tenu porte BB_Item (nom,
	-- rareté, $/s, mutation, poids) comme un objet exposé (HeldItemService) et HeldIncomeController cache BB_HeldIncome pour
	-- lui, sauf sous antivol. Coupé : pas de BB_Item en main, BB_HeldIncome seul (comme avant).
	Info = Features.HeldItemInfo == true or (Features.HeldItemInfoDev == true and ProductIds.IsDev == true),
	ItemBillboard = "BB_Item", -- billboard de Clément posé par DisplayService (contrat UI 2.2)
	-- Hauteur de la main dans l'objet, en part de sa hauteur depuis son bas (0 = bas, 0,5 = milieu).
	GripHeight = 0.2, -- V0 proposé (Cantin 28/11 : « vers 20 % de la hauteur »), absent du doc
	-- Profondeur de la main dans l'objet, en part de sa profondeur depuis sa face arrière (0 = face arrière, 0,5 = centre).
	GripDepth = 0.25, -- V0 proposé (entre l'arrière et le centre), absent du doc
}

export type HeldItem = typeof(HeldItem)

return DeepFreeze(HeldItem)
