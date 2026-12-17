--!strict
-- Boutons Robux en situation du HUD (vague 59, a190 ; liaison L-182 point 7, L-183 `RightRail`) : « zZz » dans le
-- couloir. TOUT EST UNE PROPOSITION (V0 proposé, absent du doc) : règles, prix, durées et recharge sont à valider par
-- Clément avant d'être codés côté serveur.
-- a319 (23/11, L-303, décision de Cantin) : le boost « x2 vitesse » de 10 min à 29 R$ (SpeedBoost) est retiré. Le
-- bouton SpeedBoostButton vend maintenant le gamepass permanent DoubleSpeed (Config/Monetization, HudButton). Ce
-- produit n'a jamais été vendu (Id = 0 et Ready = false en DEV comme en PROD, jamais créé sur le Creator Hub) :
-- aucun reçu ni aucun temps de boost à garder.
--
-- État aujourd'hui : les boutons se montrent selon leur règle (HudMenuController), écrivent leur prix dans
-- Price.Amount, mais n'achètent rien : Ready = false (l'effet n'est pas codé côté serveur) et Features.RobuxShop
-- = false. Un clic montre seulement « Soon » (même mot que la vitrine de la boutique Robux). Quand l'effet sera
-- codé : produit développeur créé AU NOM DU GROUPE (Id), Ready = true, reçu traité par MonetizationService
-- (achat idempotent, PurchaseId stocké), et ces deux offres pourront rejoindre Config/Monetization.Products.
--
-- ShowWhen (règle d'affichage, lue par le client) :
--   "OnTreadmill"   attribut TrainingMachine du Player = "Treadmill" (TrainingService) ;
--   "InCorridor"    zone du joueur (ZoneGateController.GetZone) au moins MinZone (1 = première zone du couloir).
-- CooldownAttribute : heure serveur (workspace:GetServerTimeNow) de fin de recharge, posée par le serveur sur
-- CooldownHolder (« Workspace » pour une recharge de tout le serveur, « Player » pour celle du joueur). Rien ne la
-- pose encore : Cooldown reste caché.
-- a285 (21/11, L-067) : Id = produit de PROD ; dans le jeu DEV, Config/ProductIds le remplace par celui de DEV
-- (clé = Key ; 0 tant qu'il n'y est pas créé), avant le gel du module.
-- Cantin, 13/12 (Features.SleepGuardsBoost / SleepGuardsBoostDev) : « zZz » (SleepGuards) est codé. Ready = cet
-- interrupteur, lu au chargement de ce module (pris au prochain serveur). Effet : Guard/Sleep (GuardService) ; reçu :
-- MonetizationService.SleepGuards (idempotent, PurchaseId) ; sans recharge (Cantin 13/12) : un rachat remet les 60 s.
-- Produits créés au nom du groupe : PROD ici, DEV dans Config/ProductIds.

local DeepFreeze = require(script.Parent.DeepFreeze)
-- 13/12 : Config/Features chargé s'il est là (bancs à liste de modules fixe) ; sans lui, rien n'est prêt.
local Features: any = (function(): any
	local module = script.Parent:FindFirstChild("Features")
	if module ~= nil then
		local ok, result = pcall(require, module :: any)
		if ok and type(result) == "table" then
			return result
		end
	end
	return {}
end)()
-- a285 : Config/ProductIds chargé s'il est là (bancs d'essai à liste de modules fixe) ; sans lui, les Ids de PROD.
local ProductIds: { Pick: (key: string, prodId: number) -> number, IsDev: boolean? } = (function(): any
	local module = script.Parent:FindFirstChild("ProductIds")
	if module ~= nil then
		local ok, result = pcall(require, module :: any)
		if ok and type(result) == "table" then
			return result
		end
	end
	return {
		Pick = function(_: string, prodId: number): number
			return prodId
		end,
	}
end)()

export type Boost = {
	Key: string,
	Button: string, -- bouton de UI_HUD (RightRail), caché par Clément, montré par la règle
	ShowWhen: string,
	MinZone: number?,
	Id: number, -- produit développeur (0 = pas encore créé)
	Price: number, -- Robux
	Ready: boolean, -- effet codé côté serveur
	Duration: number, -- s
	CooldownAttribute: string?,
	CooldownHolder: string?,
	[string]: any,
}

-- 13/12 : interrupteur de ce jeu, lu au chargement (X partout, ou XDev dans le jeu DEV, TEST, LAB), comme Config/Monetization.
local function switchOn(name: string): boolean
	return Features[name] == true or (Features[name .. "Dev"] == true and ProductIds.IsDev == true)
end

-- L-832 : produit de PROD d'Invisible (0 = pas encore créé, au nom du groupe, hors vente jusqu'à l'allumage). Un seul
-- littéral : l'Id de l'entrée et son Ready le lisent tous deux.
local INVISIBLE_ID = 0

local Boosts = {
	SoonText = "Soon",
	List = {
		-- a319 : « x2 vitesse » (SpeedBoost) retiré, devenu le gamepass DoubleSpeed (Config/Monetization).
		-- « zZz » : endort tous les vigiles et policiers du serveur pendant 60 s ;
		-- tout le serveur en profite (moment partagé, « X a endormi les vigiles ! »). Règle de Cantin (13/12) : sans
		-- recharge, un rachat remet les 60 s à partir de l'achat.
		-- 13/12 : codé (Guard/Sleep) avec la règle « tout le serveur » ; conducteurs du camion exclus (ni vigiles ni
		-- policiers). Aucun « Zzz » n'existe pour un vigile (seul FX_AfkZzz, prototype du joueur AFK hors du jeu) :
		-- aucun visuel ; EndsAtAttribute, heure serveur de fin du sommeil, pour en brancher un plus tard.
		{
			Key = "SleepGuards",
			Button = "SleepButton",
			ShowWhen = "InCorridor",
			MinZone = 1,
			Id = 3744353548, -- 13/12 : produit de PROD, au nom du groupe (hors vente jusqu'à l'allumage)
			Price = 79,
			Ready = switchOn("SleepGuardsBoost"), -- 13/12 (Features.SleepGuardsBoost / SleepGuardsBoostDev)
			Duration = 60,
			Scope = "Server",
			Targets = { "Guards", "NightGuards", "Police" },
			-- Cantin 13/12 : plus de recharge. N'importe qui rachète à tout moment, même pendant le sommeil ; un rachat
			-- remet le sommeil à Duration s depuis l'achat (pas de cumul). Ni Cooldown ni CooldownAttribute : le bouton du
			-- HUD reste cliquable (avant : 300 s sur Workspace.SleepCooldownEndsAt, jamais vendu).
			Cooldown = 0,
			EndsAtAttribute = "GuardsSleepEndsAt", -- 13/12 : Workspace, heure serveur de fin du sommeil (Guard/Sleep)
			Announce = "%s put the guards to sleep!", -- 13/12 : V0 (anglais, L-036), annoncé à tous ; %s = DisplayName
			WakeAnnounce = "The guards woke up!", -- Cantin 17/12 (Features.SleepWakeAnnounce) : V0, annoncé à tous au réveil
		},
		-- L-832 (décision de Cantin, 13/12 ; Features.InvisibleBoost / InvisibleBoostDev) : « Invisible », gardé en plus de
		-- Sleeping Guards. Le joueur qui achète est invisible pour les AUTRES joueurs Duration s (avatar, nom et titre cachés
		-- chez eux, InvisibleController) ; il redevient visible tant qu'il tient un objet (attributs HeldItem ou Carrying du
		-- Player) ; le contour rouge d'attaquant (ShopMarkController) le montre quand il frappe une boutique ; pour lui-même il
		-- reste en transparence. Cantin 14/12 : invisible AUSSI pour les vigiles, policiers et conducteurs tant qu'il ne tient
		-- ni ne porte d'objet (Guard/Invisible) ; achat par la carte « Invisible 2min » de l'onglet Boosts de la boutique Robux
		-- seulement (Config/Monetization.ShopBoosts) : AUCUN bouton à l'écran (ShowWhen = "Never" : HudMenuController ne
		-- connaît que OnTreadmill et InCorridor, le bouton reste caché). Sans recharge : un rachat remet la fin à Duration s
		-- depuis l'achat (pas de cumul). Reçu : MonetizationService.Invisible ; effet : InvisibleService (EndsAtAttribute sur le
		-- Player). Prix calé sur Sleeping Guards (79 R$, Cantin 13/12).
		-- Live = l'interrupteur de ce jeu ; Ready = Live ET produit créé dans ce jeu (Id ≠ 0) : Id à 0, ni carte ni vente ; le
		-- crochet de test Studio (MonetizationTest) suit Live, même Id à 0.
		{
			Key = "Invisible",
			Button = "InvisibleButton", -- aucun élément de ce nom dans l'UI (Cantin 14/12 : pas de bouton à l'écran)
			ShowWhen = "Never", -- Cantin 14/12 : jamais montré dans le HUD, achat par la boutique Robux seulement
			Id = INVISIBLE_ID,
			Price = 79,
			Live = switchOn("InvisibleBoost"),
			Ready = switchOn("InvisibleBoost") and ProductIds.Pick("Invisible", INVISIBLE_ID) > 0,
			Duration = 120,
			Scope = "Player",
			Cooldown = 0,
			EndsAtAttribute = "InvisibleEndsAt", -- Player : heure serveur de fin (InvisibleService), lue par les clients
			DisplayName = "Invisible 2min", -- V0 (anglais), nom du produit et des messages
			Effect = "No one sees you for 2 min", -- V0 (anglais) ; Cantin 14/12 : ni joueurs ni vigiles
			Icon = "UI_Icon_Invisible", -- L-832 : à dessiner par Clément (fantôme ou œil barré)
			StartText = "You're invisible!", -- Clément 12/12 (L-832), avec le compte à rebours
			EndText = "You're visible again!", -- Clément 12/12 (L-832)
		},
	} :: { Boost },
}

for _, boost in Boosts.List do
	boost.Id = ProductIds.Pick(boost.Key, boost.Id)
end

export type Boosts = typeof(Boosts)

return DeepFreeze(Boosts)
