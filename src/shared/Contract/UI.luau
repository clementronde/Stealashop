--!strict
-- Contrat UI (doc, section 2.2) : écrans et billboards de Clément lus par le code.
--
-- Element.Path part de l'écran, segments séparés par des points : "List.Template.Price".
-- Chaque segment est cherché parmi les descendants du précédent (règle : Contract/Find),
-- pour que Clément puisse ajouter des cadres décoratifs autour (2.2, « libre pour Clément »).
-- Un nom doit y être unique. Class n'est donnée que quand le doc la donne, sauf les
-- éléments en ...Button, qui doivent être des boutons (déduit du nom).

export type Element = {
	Path: string,
	Class: string?, -- IsA attendu
	Template: boolean?, -- élément modèle cloné par le code : Visible = false
	-- a125 : élément facultatif (le code ne fait rien sans lui) : absent, avertissement orange (Note dit le
	-- repli), jamais un problème ; présent, contrôlé comme les autres.
	Optional: boolean?,
	Note: string?,
}

export type Screen = {
	Name: string,
	Class: string, -- "ScreenGui" ou "BillboardGui"
	Elements: { Element },
	Optional: boolean?, -- écran de repli : absent, rien à dire ; présent, vérifié comme les autres
}

local BUTTON = "GuiButton" -- TextButton ou ImageButton

local UI = {}

-- Écrans du MVP, des ScreenGui directement dans StarterGui.
UI.Screens = {
	{
		Name = "UI_HUD",
		Class = "ScreenGui",
		Elements = {
			{ Path = "Cash", Class = "TextLabel" },
			{ Path = "Income", Class = "TextLabel" },
			{ Path = "Speed", Class = "TextLabel" },
			{ Path = "Strength", Class = "TextLabel" },
			{ Path = "Damage", Class = "TextLabel" },
			{ Path = "HeistTimer", Class = "TextLabel" },
			{ Path = "NightCountdown", Class = "TextLabel" },
			{ Path = "GuardMeter", Class = "Frame" },
			{ Path = "GuardMeter.Fill" },
			-- ReturnBaseButton : retiré le 2026-11-14 (vague 38, L-135 point 3, Clément : « le bouton BASE n'existe plus »).
			{ Path = "RobuxShopButton", Class = BUTTON }, -- caché jusqu'à la MAJ 1
			{ Path = "IndexButton", Class = BUTTON }, -- caché jusqu'à la MAJ 2 (L-026)
			{ Path = "RebirthButton", Class = BUTTON }, -- caché jusqu'à la MAJ 3 (L-026)
			-- Bouton « inviter un ami » de Clément, dans le cadre SocialRow (L-057, livré le
			-- 2026-11-07) : ouvre l'invitation de Roblox (InviteController). RewardsButton, à côté, ouvre
			-- UI_Rewards ; RewardsAlert = sa pastille rouge (RewardsController, DEV-101).
			{ Path = "InviteButton", Class = BUTTON },
			{ Path = "RewardsButton", Class = BUTTON },
			{ Path = "RewardsButton.RewardsAlert" },
			-- Bouton sac à dos de la colonne gauche (L-079) : sorti du contrat à la vague 59 (L-182 point 5, L-183 :
			-- inventaire archivé) ; encore là, une note (UI.Retired), et il ouvre toujours UI_Inventory (code en sommeil).
			-- Bouton engrenage de SocialRow (L-095 point 2, relevé de Studio du 2026-11-11) : visible dans Studio depuis le 2026-11-14 (L-159), caché par HudController sans
			-- Features.Settings, montré par SettingsController ; ouvre UI_Settings.
			{ Path = "SettingsButton", Class = BUTTON },
			-- Bouton « Upgrades » de la colonne gauche (vague 27, L-096 point 2) : visible dans Studio depuis le 2026-11-14 (L-159), montré
			-- par SkillTreeController ; ouvre UI_SkillTree. Un exemplaire dans LeftRail et un dans
			-- LeftRailTouch (UI.Twins).
			{ Path = "SkillTreeButton", Class = BUTTON },
		},
	},
	{
		Name = "UI_WeaponShop",
		Class = "ScreenGui",
		Elements = {
			{ Path = "CloseButton", Class = BUTTON },
			{ Path = "List", Class = "ScrollingFrame" },
			{ Path = "List.Template", Template = true },
			{ Path = "List.Template.Icon" },
			{ Path = "List.Template.ItemName" },
			{ Path = "List.Template.Power" },
			{ Path = "List.Template.Price" },
			{ Path = "List.Template.BuyButton", Class = BUTTON },
			{ Path = "List.Template.EquipButton", Class = BUTTON },
		},
	},
	{
		Name = "UI_AuraShop",
		Class = "ScreenGui",
		Elements = {
			{ Path = "CloseButton", Class = BUTTON },
			{ Path = "Tabs.AurasTab" },
			{ Path = "Tabs.TrailsTab" },
			{ Path = "List" },
			{ Path = "List.Template", Template = true },
			{ Path = "List.Template.Icon" },
			{ Path = "List.Template.ItemName" },
			{ Path = "List.Template.Bonus" },
			{ Path = "List.Template.Price" },
			{ Path = "List.Template.BuyButton", Class = BUTTON },
			{ Path = "List.Template.EquipButton", Class = BUTTON },
		},
	},
	-- Vague 52 (a170) : UI_Unbox (ouverture des colis en base) retiré du contrat ; Clément peut retirer l'écran.
	{
		Name = "UI_TheftAlert",
		Class = "ScreenGui",
		Elements = {
			{ Path = "Banner" },
			-- L-175 (Clément, 2026-11-15) : l'alerte n'est plus qu'un bandeau de texte ; ces trois éléments sont facultatifs.
			{ Path = "ThiefName", Optional = true, Note = "le pseudo du voleur n'est pas affiché (L-175)" },
			{ Path = "ItemName", Optional = true, Note = "le nom de l'objet n'est pas affiché (L-175)" },
			{ Path = "Arrow", Class = "ImageLabel", Optional = true, Note = "pas de flèche vers le voleur (L-175)" },
			-- L-898 (UI-021 v4, Features.TheftAlertV4) : l'objet volé, son revenu par seconde, le repère « HIT THEM! ».
			{ Path = "ItemChip", Optional = true, Note = "pas de pastille de l'objet volé (L-898)" },
			{ Path = "ItemIcon", Class = "ImageLabel", Optional = true, Note = "pas d'icône de l'objet volé (L-898)" },
			{ Path = "ItemViewport", Class = "ViewportFrame", Optional = true, Note = "pas d'objet volé en 3D (L-898)" },
			{ Path = "ItemRate", Class = "TextLabel", Optional = true, Note = "pas de revenu par seconde de l'objet volé (L-898)" },
			{ Path = "Hint", Optional = true, Note = "pas de repère « HIT THEM! » (L-898)" },
			{ Path = "Hint.HintLabel", Class = "TextLabel", Optional = true, Note = "pas de texte « HIT THEM! » (L-898)" },
			-- L-1050 (25/12, Features.RobbedCards) : nouvel écran « boutique braquée », le décompte du verrou dans le bandeau et une carte
			-- UI_Wanted par voleur dessous. TimerPlate est Visible = false au repos ; ThiefName, Arrow, Hint, ItemChip n'y sont plus.
			{ Path = "Banner.TimerPlate", Optional = true, Note = "l'écran d'avant : les noms des voleurs dans ThiefName, pas de cartes dessous (L-1050)" },
			{ Path = "Banner.TimerPlate.Timer", Class = "TextLabel", Optional = true, Note = "pas de décompte dans le bandeau (L-1050)" },
		},
	},
	{
		Name = "UI_Tutorial",
		Class = "ScreenGui",
		Elements = {
			{ Path = "Bubble" },
			{ Path = "Bubble.Label" },
			-- « Bubble avec Label, NextButton » : NextButton peut être dans la bulle ou à côté.
			{ Path = "NextButton", Class = BUTTON },
		},
	},
	{
		Name = "UI_Notify",
		Class = "ScreenGui",
		Elements = {
			{ Path = "Template", Template = true },
			{ Path = "Template.Icon" },
			{ Path = "Template.Label" },
		},
	},
	-- Boutique Robux : l'ancien écran UI_RobuxShop est retiré (a438, 24/11 ; UI.Retired) ; UI_RobuxShop_v2, plus bas.
	-- Écran de poursuite (liaison L-071, point 6 ; a42, en cours chez Clément : sirènes rouges et
	-- bleues, liseré rouge, avertissement). Ses noms internes ne sont pas fixés : le code n'allume et
	-- n'éteint que l'écran (ChaseController, pendant qu'un vigile poursuit le joueur local).
	{
		Name = "UI_Chase",
		Class = "ScreenGui",
		Elements = {
			{ Path = "RunBanner", Class = "GuiObject", Optional = true, Note = "RUN! ne compte pas dans l'ordre des bandeaux (L-1045)" },
		},
	},
} :: { Screen }

-- Renaissance (MAJ 3 ; Partie 2, 3.2) : écran UI_Rebirth de Clément (UI-120, noms validés par Ironix
-- en L-047), ouvert en aperçu par RebirthController (L-071). Hint, le texte sous le bouton, est un nom
-- de Clément relevé dans Studio le 2026-11-08 (le code y écrit « Coming soon »). Les colonnes Lose et
-- Keep sont du texte fixe, pas au contrat.
table.insert(UI.Screens, {
	Name = "UI_Rebirth",
	Class = "ScreenGui",
	Elements = {
		{ Path = "CloseButton", Class = BUTTON },
		{ Path = "Level" },
		{ Path = "CashRequirement" },
		{ Path = "CashRequirement.CashAmount" },
		{ Path = "CashRequirement.CashBar" },
		{ Path = "CashRequirement.CashBar.Fill" },
		{ Path = "CashRequirement.CashLabel" },
		{ Path = "ItemRequirement" },
		{ Path = "ItemRequirement.Icon" },
		{ Path = "ItemRequirement.ItemName" },
		{ Path = "ItemRequirement.Rarity" },
		{ Path = "ItemRequirement.Status" },
		{ Path = "GainList" },
		-- Bouton en 2 temps : un cadre par état (Disabled → Ready → Confirm), un seul visible à la fois.
		{ Path = "ConfirmButton", Class = BUTTON },
		{ Path = "ConfirmButton.Disabled" },
		{ Path = "ConfirmButton.Ready" },
		{ Path = "ConfirmButton.Confirm" },
		{ Path = "Hint" },
	},
})

-- Billboards modèles, des BillboardGui directement dans ReplicatedStorage/Assets/UI.
UI.Billboards = {
	{ Name = "BB_WindowHP", Class = "BillboardGui", Elements = { { Path = "Fill" }, { Path = "Label" } } },
	-- Barre de vie du camion de l'événement (nom proposé par Ironix en L-052, livré par Clément le
	-- 2026-11-07) : mêmes éléments que BB_WindowHP (TruckController ; sans elle, BB_WindowHP agrandie).
	{ Name = "BB_TruckHP", Class = "BillboardGui", Elements = { { Path = "Fill" }, { Path = "Label" } } },
	-- Vague 52 (a170) : BB_OpenTimer (minuteur du colis posé) retiré du contrat ; Clément peut le retirer.
	{
		Name = "BB_Item",
		Class = "BillboardGui",
		Elements = {
			{ Path = "ItemName" },
			{ Path = "Rarity" },
			{ Path = "Income" },
			-- Ligne Mutation (vague 34, L-127 point 5, a119) : « BIG GOLD », cachée sans mutation ; texte blanc sous le
			-- dégradé TextGradient du style (Assets/UI/MutationStyles/<Id>, contrat 10.4 : Contract/Models.MutationStyles),
			-- posé par MutationFxController. a312 : venue de la 2e entrée BB_Item (fusionnée ici, rien de plus ni moins strict).
			{ Path = "Mutation", Class = "TextLabel" },
		},
	},
	{
		Name = "BB_Carry",
		Class = "BillboardGui",
		Elements = { { Path = "ItemName" }, { Path = "Rarity" }, { Path = "Income" } },
	},
	-- Étiquette de chaque colis PNJ, dès le rayon (décision de Clément du 2026-11-07, L-031) :
	-- catégorie de l'objet, rareté, mutation (DEV-131 : « BIG · GOLD », cachée sans mutation). BB_Item et
	-- BB_Carry peuvent avoir un texte Mutation facultatif (nom proposé à Clément, hors contrat : sans lui, la
	-- mutation est écrite devant ItemName).
	{
		Name = "BB_Box",
		Class = "BillboardGui",
		Elements = { { Path = "Category" }, { Path = "Rarity" }, { Path = "Mutation" } },
	},
	-- Panneau d'approche au-dessus de la vitrine de chaque magasin PNJ (5.3, point 1 ; noms de L-044
	-- acceptés par Clément le 2026-11-07) : nom du magasin, PV de la vitrine, dégâts et vitesse
	-- conseillés. StoreInfoController écrit les 4 textes et colore Damage et Speed pour le joueur local.
	-- Revu par Clément (L-108 point 5, 2026-11-12) : StoreName, Stats > HP (caché), SpeedLine (Speed,
	-- SpeedIcon), DamageLine (Damage « Strength 1 », DamageIcon). Le code ne lit que ces 4 noms, cherchés
	-- parmi les descendants : l'ancien gabarit (sans Stats ni lignes) et le nouveau passent tous deux.
	{
		Name = "BB_StoreInfo",
		Class = "BillboardGui",
		Elements = {
			{ Path = "StoreName", Class = "TextLabel" },
			{ Path = "HP", Class = "TextLabel" },
			{ Path = "Damage", Class = "TextLabel" },
			{ Path = "Speed", Class = "TextLabel" },
		},
	},
	-- BB_ZoneGate (panneau des arches, L-071 point 9) : retiré par Clément le 2026-11-12 (L-110), remplacé
	-- par l'écran UI_ZoneBanner (en fin de fichier).
} :: { Screen }

-- Dossier des billboards, depuis ReplicatedStorage.
UI.BillboardFolder = { "Assets", "UI" }

-- Écrans connus hors MVP : acceptés, pas encore vérifiés (UI_RobuxShop y était jusqu'à DEV-100 : il
-- est maintenant dans UI.Screens).
UI.Later = {} :: { string }

-- Noms interdits pour un élément d'UI : ce sont aussi des propriétés Roblox (2.2).
UI.ReservedNames = { "Name", "Text", "Size", "Position", "Visible", "Parent" }

-- Index des objets (DEV-111, avancé avant la MAJ 2 : L-071 point 1 ; Partie 2, 3.4) : noms des calques
-- de la maquette de Clément (UI-111, relevé de Studio du 2026-11-08), branchés par IndexController.
-- Counter est dans CounterPill ; Rays et Glow (dans le cadre Clip de la carte) prennent la couleur de
-- la rareté ; Lock = cadenas d'un objet pas encore découvert.
-- Depuis UI_Index_v2 (L-083, 2026-11-10), l'ancien écran n'est plus qu'un repli d'IndexController :
-- facultatif (Optional), vérifié seulement s'il est encore dans StarterGui.
table.insert(UI.Screens, {
	Name = "UI_Index",
	Class = "ScreenGui",
	Optional = true,
	Elements = {
		{ Path = "CloseButton", Class = BUTTON },
		{ Path = "Counter" },
		{ Path = "Tabs.Zone1Tab" },
		{ Path = "Tabs.Zone2Tab" },
		{ Path = "Tabs.Zone3Tab" },
		{ Path = "Tabs.Zone4Tab" },
		{ Path = "Tabs.Zone5Tab" },
		{ Path = "Tabs.Zone6Tab" },
		{ Path = "Tabs.SecretsTab" },
		{ Path = "ZoneReward" },
		{ Path = "ZoneReward.ZoneName" },
		{ Path = "ZoneReward.ZoneBar" },
		{ Path = "ZoneReward.ZoneBar.Fill" },
		{ Path = "ZoneReward.ZoneCount" },
		{ Path = "ZoneReward.Reward" },
		{ Path = "ZoneReward.Reward.RewardLabel" },
		{ Path = "List", Class = "ScrollingFrame" },
		{ Path = "List.Template", Template = true },
		{ Path = "List.Template.Icon" },
		{ Path = "List.Template.Lock" },
		{ Path = "List.Template.ItemName" },
		{ Path = "List.Template.Rays" },
		{ Path = "List.Template.Glow" },
		{ Path = "List.Template.RarityBar.Rarity" }, -- nom de la rareté, écrit par le code (vu en Play le 2026-11-08)
	},
})

-- Index v2 (L-083, points 5 et 6 ; relevé de Studio du 2026-11-10, agents/wave20-studio.md) : une seule
-- liste qui défile, une section par zone (Zone1Section à Zone6Section, SecretsSection), plus d'onglets.
-- Les cartes clonées de List.Template vont dans le Cards (UIGridLayout) de leur section. ScrollTrack est
-- le curseur de défilement, déplacé et dimensionné par le code dans la piste que Clément a posée.
-- Reward n'est demandé que dans les sections de zone (caché dans SecretsSection, pas lu).
local indexV2Elements = {
	{ Path = "CloseButton", Class = BUTTON },
	{ Path = "Counter" },
	{ Path = "List", Class = "ScrollingFrame" },
	{ Path = "List.Template", Template = true },
	{ Path = "List.Template.Icon" },
	{ Path = "List.Template.Lock" },
	{ Path = "List.Template.ItemName" },
	{ Path = "List.Template.Rays" },
	{ Path = "List.Template.Glow" },
	{ Path = "List.Template.RarityBar.Rarity" },
	{ Path = "ScrollTrack" },
} :: { Element }
local indexSections = {}
for zone = 1, 6 do
	table.insert(indexSections, `Zone{zone}Section`)
end
table.insert(indexSections, "SecretsSection")
for _, section in indexSections do
	table.insert(indexV2Elements, { Path = section })
	table.insert(indexV2Elements, { Path = `{section}.ZoneName` })
	table.insert(indexV2Elements, { Path = `{section}.ZoneBar` })
	table.insert(indexV2Elements, { Path = `{section}.ZoneBar.Fill` })
	table.insert(indexV2Elements, { Path = `{section}.ZoneCount` })
	if section ~= "SecretsSection" then
		table.insert(indexV2Elements, { Path = `{section}.Reward` })
		table.insert(indexV2Elements, { Path = `{section}.Reward.RewardLabel` })
	end
	table.insert(indexV2Elements, { Path = `{section}.Cards` })
end
table.insert(UI.Screens, {
	Name = "UI_Index_v2",
	Class = "ScreenGui",
	Optional = true, -- depuis UI_Index_v3 (L-095 point 1) : repli d'IndexController, vérifié s'il est encore là
	Elements = indexV2Elements,
})

-- Récompenses quotidiennes et de temps de jeu (DEV-101 ; Partie 2, 3.3 ; L-057) : écran UI_Rewards de
-- Clément (relevé de Studio du 2026-11-09), branché par RewardsController. Les lignes d'exemple Preview_*
-- (à côté du Template) sont retirées par le code. DayLabel et RewardName des jours restent de Clément.
local rewardsElements = {
	{ Path = "CloseButton", Class = BUTTON },
	{ Path = "Tabs.DailyTab" },
	{ Path = "Tabs.DailyTab.Selected" },
	{ Path = "Tabs.PlaytimeTab" },
	{ Path = "Tabs.PlaytimeTab.Selected" },
	{ Path = "DailyPage" },
	{ Path = "DailyPage.DailyClaimButton", Class = BUTTON },
	{ Path = "DailyPage.DailyClaimButton.ClaimLabel" },
	{ Path = "PlaytimePage" },
	{ Path = "PlaytimePage.List", Class = "ScrollingFrame" },
	{ Path = "PlaytimePage.List.Template", Template = true },
	{ Path = "PlaytimePage.List.Template.Icon" },
	{ Path = "PlaytimePage.List.Template.RewardName" },
	{ Path = "PlaytimePage.List.Template.Timer" },
	{ Path = "PlaytimePage.List.Template.ClaimButton" }, -- classe pas relevée : bouton ou cadre, le code accepte les deux
	{ Path = "PlaytimePage.List.Template.Claimed" },
	-- a303 (21/11, demande de Cantin) : le gain du palier (« $1.2K cash », « Box from your best zone », « ×2 Cash for 10 min »),
	-- écrit par le code (Config/Rewards.Texts) ; sans lui, le gain va dans RewardName (« 5 min: 2 min of cash »).
	{ Path = "PlaytimePage.List.Template.RewardDesc", Optional = true, Note = "le gain du palier est écrit dans RewardName (a303)" },
	-- a303 : icône du type de récompense, image prise dans le Decal UI_Icon_Reward_Cash, _Box ou _Boost de
	-- ReplicatedStorage/Assets ; cachée tant que ce Decal n'est pas livré.
	{ Path = "PlaytimePage.List.Template.RewardIcon", Class = "ImageLabel", Optional = true, Note = "pas d'icône par type de récompense (a303)" },
	-- L-792 point 5 (UI-015, Features.PlaytimePolish) : barre de progression du temps de jeu, écrite par le code ; cachée tant
	-- qu'elle manque. NextLabel : « NEXT GIFT IN m:ss », « GIFT READY! », « ALL GIFTS UNLOCKED! » ; Track.Fill.Size = fromScale(ratio, 1).
	{ Path = "PlaytimePage.Progress", Optional = true, Note = "pas de barre de progression du temps de jeu (L-792)" },
	{ Path = "PlaytimePage.Progress.NextLabel", Optional = true, Note = "pas de texte « NEXT GIFT IN » (L-792)" },
	{ Path = "PlaytimePage.Progress.Track.Fill", Optional = true, Note = "pas de remplissage de la barre (L-792)" },
} :: { Element }
-- L-862 (Features.RewardsIcons) : repère de la case i sur la barre, ClaimedBadge visible quand la case i est prise (jamais sinon).
for rank = 1, 7 do
	table.insert(rewardsElements, { Path = `PlaytimePage.Progress.Marker_{rank}`, Optional = true, Note = "pas de repère de case sur la barre (L-862)" })
	table.insert(rewardsElements, { Path = `PlaytimePage.Progress.Track.Marker_{rank}.ClaimedBadge`, Optional = true, Note = "pas de coche sur le repère pris (L-862)" })
end
for day = 1, 7 do
	table.insert(rewardsElements, { Path = `DailyPage.Streak.Day{day}` })
	table.insert(rewardsElements, { Path = `DailyPage.Streak.Day{day}.Today` })
	table.insert(rewardsElements, { Path = `DailyPage.Streak.Day{day}.Claimed` })
end
-- Cantin (12/12, Features.GroupGiftClaim ; UI-013 de Clément) : onglet et page Free Gift, branchés par RewardsController,
-- tous FACULTATIFS (absents : orange). Le cadeau ne dépend que du groupe : DisabledShade visible tant que le joueur n'est
-- pas membre ; la carte LIKE n'est qu'une invitation (LikedLabel et Check s'allument au toucher, côté client). RewardLabel,
-- GroupName et ClaimHint écrits par le code. ClaimFx : effet montré un instant quand le cadeau est pris.
do
	local giftNote = "pas de page Free Gift : bouton gris de repli du code dans UI_Rewards (GiftFallback)"
	for _, path in {
		"Tabs.GiftTab", "Tabs.GiftTab.Selected", "Tabs.GiftTab.TabAlert",
		"GiftPage", "GiftPage.GiftTitle", "GiftPage.GiftIcon", "GiftPage.RewardLabel", "GiftPage.RewardNote",
		"GiftPage.LikeCard", "GiftPage.LikeCard.Title", "GiftPage.LikeCard.Hint", "GiftPage.LikeCard.LikeIcon",
		"GiftPage.LikeCard.LikedLabel", "GiftPage.LikeCard.Check",
		"GiftPage.GroupCard", "GiftPage.GroupCard.Title", "GiftPage.GroupCard.GroupName", "GiftPage.GroupCard.GroupIcon",
		"GiftPage.GroupCard.JoinedLabel", "GiftPage.GroupCard.Check",
		"GiftPage.ClaimHint", "GiftPage.ClaimButton.DisabledShade", "GiftPage.ClaimedPill", "GiftPage.ClaimFx",
		-- boutons : classe pas imposée (bouton ou cadre, le code accepte les deux)
		"GiftPage.LikeCard.LikeButton", "GiftPage.GroupCard.JoinButton", "GiftPage.ClaimButton",
	} do
		table.insert(rewardsElements, { Path = path, Optional = true, Note = giftNote })
	end
end
table.insert(UI.Screens, {
	Name = "UI_Rewards",
	Class = "ScreenGui",
	Elements = rewardsElements,
})

-- Inventaire (L-079, L-089, L-091 point 6 ; relevé de Studio du 2026-11-10, agents/wave21-studio.md) :
-- écran UI_Inventory de Clément, qui remplace toute la barre d'outils de Roblox, branché par
-- InventoryController. Trois onglets depuis la vague 52 (Tabs.<Nom>Tab, image Selected sur l'onglet choisi), une section
-- par onglet dans List (une seule visible). Les cartes clonées du Template de chaque section vont dans
-- son Cards (UIGridLayout). PotionsSection n'a pas de Template (pas de potions dans le jeu). Counter est
-- dans CounterPill, Displays dans DisplayPill ; Rays et Glow (dans le cadre Clip d'une carte) prennent
-- la couleur de la rareté ; HoverOutline = contour montré au survol d'une carte.
local inventoryElements = {
	{ Path = "CloseButton", Class = BUTTON },
	{ Path = "List", Class = "ScrollingFrame" },
	{ Path = "ScrollTrack" },
	{ Path = "Counter" },
	{ Path = "Displays" },
	{ Path = "EquipBestButton", Class = BUTTON },
	{ Path = "PotionsSection" },
} :: { Element }
-- Vague 52 (a170) : Tabs.BoxesTab et BoxesSection retirés du contrat (plus de colis dans l'inventaire) ; s'ils
-- sont encore là, InventoryController les cache. Clément peut les retirer.
for _, tab in { "Items", "Tools", "Potions" } do
	table.insert(inventoryElements, { Path = `Tabs.{tab}Tab`, Class = BUTTON })
	table.insert(inventoryElements, { Path = `Tabs.{tab}Tab.Selected` })
end
local inventoryCards: { [string]: { Element } } = {
	ItemsSection = {
		{ Path = "Icon" },
		{ Path = "ItemName" },
		{ Path = "RarityBar.Rarity" },
		{ Path = "Rays" },
		{ Path = "Glow" },
		{ Path = "MutationTag" },
		{ Path = "MutationTag.MutationLabel" },
		{ Path = "Income" },
		{ Path = "DisplayedBadge" },
		{ Path = "PlaceButton", Class = BUTTON },
		{ Path = "UnequipButton", Class = BUTTON },
		{ Path = "HoverOutline" },
		-- Vague 34 (L-127 points 3 et 4 de Clément) : voile de l'objet sous antivol, pastille « ! » qui bat.
		{ Path = "AntiTheft" },
		{ Path = "AntiTheft.LockLabel", Class = "TextLabel" },
		{ Path = "CardAlert" },
		{ Path = "CardAlert.Pulse", Class = "UIScale" },
	},
	ToolsSection = {
		{ Path = "Icon" },
		{ Path = "ToolName" },
		{ Path = "ToolStat" },
		{ Path = "Rays" },
		{ Path = "Glow" },
		{ Path = "EquipButton", Class = BUTTON },
		{ Path = "EquippedPill" },
		{ Path = "HoverOutline" },
	},
}
for _, section in { "ItemsSection", "ToolsSection" } do
	table.insert(inventoryElements, { Path = section })
	table.insert(inventoryElements, { Path = `{section}.SectionCount.CountLabel` })
	table.insert(inventoryElements, { Path = `{section}.Cards` })
	table.insert(inventoryElements, { Path = `{section}.Cards.Template`, Class = BUTTON, Template = true })
	for _, element in inventoryCards[section] do
		table.insert(inventoryElements, { Path = `{section}.Cards.Template.{element.Path}`, Class = element.Class })
	end
end
-- a478 (L-380, Clément 25/11) : l'inventaire revient (le bouton du sac UI_Hotbar.Bar.InventoryButton l'ouvre, avec
-- Features.InventoryScreen ou InventoryScreenDev). Nouveaux éléments : tenir en main, objet tenu, vendre avec une
-- confirmation (mêmes noms que Dock.Confirm d'UI_Displayed). Le nouvel écran est encore à dessiner : tous les éléments
-- d'UI_Inventory deviennent facultatifs (InventoryController ne fait rien sans chacun d'eux, avertissement orange).
for _, element in {
	{ Path = "ItemsSection.Cards.Template.HoldButton", Class = BUTTON, Note = "pas de « tenir en main » depuis l'inventaire (la barre du bas le fait)" },
	{ Path = "ItemsSection.Cards.Template.HeldPill", Note = "l'objet tenu en main n'est pas marqué" },
	{ Path = "ItemsSection.Cards.Template.SellButton", Class = BUTTON, Note = "pas de vente depuis l'inventaire" },
	{ Path = "Confirm", Class = "GuiObject", Note = "pas de vente depuis l'inventaire (SellButton caché)" },
	{ Path = "Confirm.ItemIcon", Class = "GuiObject", Note = "confirmation sans icône" },
	{ Path = "Confirm.ItemRarity", Note = "confirmation sans rareté" },
	{ Path = "Confirm.ItemName", Note = "confirmation sans nom" },
	{ Path = "Confirm.SellPrice", Note = "confirmation sans prix" },
	{ Path = "Confirm.YesButton", Class = BUTTON, Note = "la vente ne se confirme pas" },
	{ Path = "Confirm.NoButton", Class = BUTTON, Note = "la confirmation se ferme avec l'écran seulement" },
} :: { Element } do
	table.insert(inventoryElements, element)
end
for _, element in inventoryElements do
	if not element.Optional then
		element.Optional = true
		element.Note = element.Note or "élément pas branché (écran à venir, L-380)"
	end
end
table.insert(UI.Screens, {
	Name = "UI_Inventory",
	Class = "ScreenGui",
	-- Vague 59 (L-182 point 5) : inventaire archivé, Clément range l'écran hors de StarterGui ; absent, rien à dire.
	-- a478 (L-380) : l'écran revient (à dessiner) ; tant qu'il est absent, le bouton du sac ouvre UI_Displayed.
	Optional = true,
	Elements = inventoryElements,
})

-- Gains hors ligne (DEV-102, L-092 3f ; relevé de Studio du 2026-11-11, agents/wave22-studio.md) : écran
-- UI_Offline de Clément (groupe « Menu », sans CloseButton), branché par OfflineController. Amount = la
-- somme en attente ; ClaimButton la réclame ; DoubleButton (×2 contre des Robux) dit « Soon » tant que la
-- boutique Robux est coupée. EarnedLabel, PriceLabel, TwoXTag et Flyer restent de Clément.
table.insert(UI.Screens, {
	Name = "UI_Offline",
	Class = "ScreenGui",
	Elements = {
		{ Path = "Amount", Class = "TextLabel" },
		{ Path = "ClaimButton", Class = BUTTON },
		{ Path = "DoubleButton", Class = BUTTON },
	},
})

-- Vague 74 (a258, L-259 b ; UiMotionController, Config/UiMotion.Veil) : voile noir derrière les fenêtres centrales.
-- Écran éteint en Studio ; le code l'allume sous la fenêtre (DisplayOrder − 1), fond Veil de 1 à sa transparence de
-- Studio (0,62), puis l'éteint et remet les valeurs de Clément. Un clic sur Veil ferme la fenêtre. Absent : flou seul.
table.insert(UI.Screens, {
	Name = "UI_Veil",
	Class = "ScreenGui",
	Optional = true,
	Elements = {
		{ Path = "Veil", Class = "GuiObject" },
	},
})

-- Index v3 (L-095 point 1 ; noms de docs/claude/notes/ui-index-v3.md, prototype tools/clement/index_v3.luau,
-- relevé de Studio du 2026-11-11) : remplace UI_Index_v2. Une liste, une section par zone (cartes dans
-- Content.Cards, ZoneArt.ZoneName, Content.ZoneBar avec Fill, ZoneCount et ZoneItem), la fiche Detail de
-- l'objet cliqué, Rewards de la zone visible, Categories (NORMAL, SECRETS, MUTATIONS) et MutationTabs
-- (un onglet par effet de Config/Mutations). Branché par IndexController.
local indexV3Elements = {
	{ Path = "CloseButton", Class = BUTTON },
	{ Path = "Counter" },
	{ Path = "List", Class = "ScrollingFrame" },
	{ Path = "List.Template", Class = BUTTON, Template = true },
	{ Path = "List.Template.Clip" },
	{ Path = "List.Template.Clip.Glow" },
	{ Path = "List.Template.Clip.Rays" },
	{ Path = "List.Template.Icon" },
	{ Path = "List.Template.ItemName" },
	{ Path = "List.Template.Lock" },
	{ Path = "List.Template.HoverOutline" },
	{ Path = "Detail" },
	{ Path = "Detail.DetailIcon" },
	{ Path = "Detail.DetailName" },
	{ Path = "Detail.DetailRarity" },
	{ Path = "Detail.DetailIncome" },
	{ Path = "Rewards" },
	{ Path = "Rewards.SpeedReward", Optional = true, Note = "caché depuis L-192 (plus de vitesse), peut sortir de l'écran" },
	{ Path = "Rewards.CashReward", Optional = true, Note = "caché depuis L-192 (plus d'argent), peut sortir de l'écran" },
	{ Path = "Rewards.ClaimButton", Class = BUTTON },
	{ Path = "Rewards.ClaimButton.ClaimLabel" },
} :: { Element }
-- Vague 63 (a207, L-201) : retirés de l'écran refait, donc du contrat (IndexController les lit encore s'ils sont là,
-- sans eux rien ne manque) : MutationTabs et MutationCaption, Categories.SecretsButton, ZoneBar.ZoneItem.
for _, section in indexSections do
	for _, path in { "", ".ZoneName", ".ZoneBar", ".ZoneBar.Fill", ".ZoneBar.ZoneCount", ".Cards" } do
		table.insert(indexV3Elements, { Path = section .. path })
	end
end
for _, button in { "NormalButton", "MutationsButton" } do
	table.insert(indexV3Elements, { Path = `Categories.{button}`, Class = BUTTON })
	table.insert(indexV3Elements, { Path = `Categories.{button}.Selected` })
end
table.insert(UI.Screens, {
	Name = "UI_Index_v3",
	Class = "ScreenGui",
	Optional = true, -- L-910 : remplacé par UI_Index (Index validé) ; Clément pourra le ranger
	Elements = indexV3Elements,
})

-- Réglages (L-095 point 2 ; noms de docs/claude/notes/ui-settings.md, relevé de Studio du 2026-11-11,
-- agents/wave23-studio.md) : écran UI_Settings, branché par SettingsController.
local settingsElements = {
	{ Path = "CloseButton", Class = BUTTON },
	{ Path = "VfxRow.Toggle", Class = BUTTON },
	{ Path = "VfxRow.Toggle.OnFill" },
	{ Path = "VfxRow.Toggle.OffFill" },
	{ Path = "VfxRow.Toggle.ToggleKnob" },
	{ Path = "VfxRow.Toggle.ToggleLabel" },
	{ Path = "ClickRow.PrevButton", Class = BUTTON },
	{ Path = "ClickRow.NextButton", Class = BUTTON },
	{ Path = "ClickRow.ChoiceLabel" },
} :: { Element }
for _, row in { "MusicRow", "SoundRow" } do
	table.insert(settingsElements, { Path = `{row}.Slider.Track`, Class = BUTTON })
	table.insert(settingsElements, { Path = `{row}.Slider.Track.Fill` })
	table.insert(settingsElements, { Path = `{row}.Slider.Knob`, Class = BUTTON })
	table.insert(settingsElements, { Path = `{row}.ValueLabel` })
end
table.insert(UI.Screens, {
	Name = "UI_Settings",
	Class = "ScreenGui",
	Elements = settingsElements,
})

-- Barre du bas (L-095 point 6 ; noms de docs/claude/notes/ui-liste-pour-liaison.md, lignes 22 et 23,
-- relevé de Studio du 2026-11-11, agents/wave24-studio.md) : écran UI_Hotbar, branché par
-- HotbarController. Bar porte les attributs SlotCount et TouchSlotCount ; une case = une copie de
-- Bar.Template.
local hotbarElements = {
	{ Path = "Bar" },
	{ Path = "Bar.Template", Class = BUTTON, Template = true },
	{ Path = "Bar.PadPrev", Class = "GuiObject", Optional = true, Note = "L1 n'est pas montré à la manette (L-980)" },
	{ Path = "Bar.PadNext", Class = "GuiObject", Optional = true, Note = "R1 n'est pas montré à la manette (L-980)" },
} :: { Element }
-- Vague 34 (L-127 points 3 et 4 de Clément) : AntiTheft (voile, LockLabel caché ici), SlotAlert (pastille « ! »)
-- et son UIScale Pulse, en fin de liste.
for _, path in { "Clip", "Clip.Glow", "Icon", "KeyLabel", "ItemName", "Income", "Equipped", "HoverOutline", "AntiTheft", "SlotAlert", "SlotAlert.Pulse" } do
	table.insert(hotbarElements, { Path = `Bar.Template.{path}` })
end
table.insert(UI.Screens, {
	Name = "UI_Hotbar",
	Class = "ScreenGui",
	Elements = hotbarElements,
})

-- Messages du bas (L-095 point 3 ; note ui-feel2-horsligne-poursuite-barre.md, relevé de Studio du
-- 2026-11-11, agents/wave24-studio.md) : NotifyController clone Stack.Template ; sans cet écran, UI_Notify.
table.insert(UI.Screens, {
	Name = "UI_Toast",
	Class = "ScreenGui",
	Optional = true,
	Elements = {
		{ Path = "Stack" },
		{ Path = "Stack.Template", Class = "TextLabel", Template = true },
	} :: { Element },
})

-- Arrivée en zone safe avec un colis (L-095 point 4 ; contrat dans ui-L092-retours.md, section 2) :
-- UiFeelController.Escape.
table.insert(UI.Screens, {
	Name = "UI_Escape",
	Class = "ScreenGui",
	Optional = true,
	Elements = {
		{ Path = "Flash" },
		{ Path = "Banner" },
		{ Path = "Banner.Title", Class = "TextLabel" },
		{ Path = "Banner.Subtitle", Class = "TextLabel" },
		{ Path = "Banner.BoxIcon", Class = "ImageLabel" },
	} :: { Element },
})

-- Arbre de compétences (vague 27, L-096 point 2 ; note docs/claude/notes/ui-skilltree-pour-ironix.md, relevé de
-- Studio du 2026-11-11, agents/wave27-studio.md) : écran UI_SkillTree, branché par SkillTreeController. Les
-- tuiles sont posées à la main dans Tree (pas de Template) : une par compétence de Config/SkillTree (champ
-- Tile), plus RootTile (rien à acheter) et Tile_Next2 (jamais ouverte). Chaque tuile de compétence a ses
-- calques d'état Bought, Available et Locked, et Info (Level, TileName, PriceRow.Price, PriceRow.PriceNeed).
local skillTreeElements = {
	{ Path = "Tree" },
	{ Path = "Tree.SelectionGlow" },
	{ Path = "Tree.RootTile", Class = BUTTON },
	{ Path = "Tree.Tile_Next2", Class = BUTTON },
	{ Path = "CashPill.Cash", Class = "TextLabel" },
	{ Path = "InfoPanel.Header.NodeName" },
	{ Path = "InfoPanel.NodeIcon" },
	{ Path = "InfoPanel.NodeLevel" },
	{ Path = "InfoPanel.StatBox.NodeStat" },
	{ Path = "InfoPanel.StatBox.NodeEffect" },
	{ Path = "InfoPanel.PriceRow.NodePrice" },
	{ Path = "InfoPanel.BuyButton", Class = BUTTON },
	{ Path = "InfoPanel.NeedButton", Class = BUTTON },
	{ Path = "InfoPanel.NeedButton.NeedLabel" },
	{ Path = "CloseButton", Class = BUTTON },
} :: { Element }
-- Tile_ShopLevel : la tuile Walls (vague 29, L-105 point 3). Renommage en Tile_Walls proposé, pas encore annoncé :
-- le contrat garde l'ancien nom ; SkillTreeController accepte les deux (Config/SkillTree, OldTiles).
for _, tile in { "Tile_ShopLevel", "Tile_Glass", "Tile_GlassRegen", "Tile_Cameras", "Tile_Guards", "Tile_PotionLuck", "Tile_Curtain", "Tile_DoorGuard", "Tile_PotionTime", "Tile_Next1" } do
	table.insert(skillTreeElements, { Path = `Tree.{tile}`, Class = BUTTON })
	for _, part in { "Bought", "Available", "Locked", "Info", "Info.Level", "Info.TileName", "Info.PriceRow.Price", "Info.PriceRow.PriceNeed" } do
		table.insert(skillTreeElements, { Path = `Tree.{tile}.{part}` })
	end
end
table.insert(UI.Screens, {
	Name = "UI_SkillTree",
	Class = "ScreenGui",
	Elements = skillTreeElements,
})

-- Doublons voulus (L-099 point 1 ; décision de Clément du 2026-11-11, version B) : la colonne de gauche
-- existe deux fois dans UI_HUD, LeftRail (PC) et LeftRailTouch (téléphone), avec les mêmes boutons.
-- Le code branche chaque exemplaire ; le ContractChecker accepte un exemplaire par cadre de Containers.
UI.Twins = {
	UI_HUD = {
		-- a471 (L-364, Clément 24/11) : RightRail (PC) et RightRailTouch (téléphone), miroir de la colonne de gauche,
		-- portent chacun DisplayedButton, SpeedBoostButton et SleepButton.
		Containers = { "LeftRail", "LeftRailTouch", "RightRail", "RightRailTouch" },
		-- Vague 70 (a230, L-189 point 8) : InventoryButton retiré (inventaire archivé, UI.Retired).
		Names = {
			"RobuxShopButton",
			"IndexButton",
			"RebirthButton",
			"SkillTreeButton",
			"DisplayedButton",
			"SpeedBoostButton",
			"SleepButton",
		},
	},
} :: { [string]: { Containers: { string }, Names: { string } } }

-- Receleur (vague 29, DEV-034 ; L-106 point 4, L-107 point 2 ; note docs/claude/notes/ui-pawnshop.md, relevé de
-- Studio du 2026-11-12, agents/wave29-studio.md) : dialogue UI_PawnShop (ScreenGroup Menu) et bulle BB_PawnTalk du
-- vendeur, branchés par PawnShopController. DealButton et NoDealButton sont cachés par Clément, montrés par le code.
local pawnElements = { { Path = "Dialog" }, { Path = "Dialog.Choices" } } :: { Element }
local PAWN_PRICED: { [string]: boolean } = { SellHeldButton = true, SellAllButton = true, DealButton = true }
for _, button in { "SellHeldButton", "SellAllButton", "LeaveButton", "DealButton", "NoDealButton" } do
	local path = `Dialog.Choices.{button}`
	table.insert(pawnElements, { Path = path, Class = BUTTON })
	table.insert(pawnElements, { Path = `{path}.KeyLabel`, Class = "TextLabel" })
	table.insert(pawnElements, { Path = `{path}.ChoiceLabel`, Class = "TextLabel" })
	if PAWN_PRICED[button] then
		table.insert(pawnElements, { Path = `{path}.Price`, Class = "TextLabel" })
	end
end
table.insert(UI.Screens, {
	Name = "UI_PawnShop",
	Class = "ScreenGui",
	Elements = pawnElements,
})
table.insert(UI.Billboards, {
	Name = "BB_PawnTalk",
	Class = "BillboardGui",
	Elements = { { Path = "Line", Class = "TextLabel" } },
})
-- Panel admin (vague 29, L-108 point 4 ; note docs/claude/notes/ui-admin.md, relevé de Studio du 2026-11-12,
-- agents/wave29-studio.md) : écran UI_Admin, branché par AdminController. Facultatif : vérifié seulement s'il est
-- dans StarterGui. Chaque liste = un Template caché (EntryName, Selected) dans son ScrollingFrame.
local adminElements = {
	{ Path = "Root.StatusLabel", Class = "TextLabel" },
	{ Path = "Root.Header.CloseButton", Class = BUTTON },
	{ Path = "TargetSection.TargetLabel", Class = "TextLabel" },
	{ Path = "GiveSection.SearchRow.SearchBox", Class = "TextBox" },
	-- L-918 (Clément 15/12, admin v10 validé) : MutationTitle, MutationList, EventsSection.EventList, les cases et Set…Button de
	-- BaseSection et AuraKindButton passent facultatifs (absents de la maquette F2R v10 : MutationButton, EventList dans
	-- AdminAbuseSection, − / + et LevelLabel, auras retirées le 07/12) ; l'ancien écran qui les a est contrôlé comme avant.
	{ Path = "GiveSection.MutationTitle", Optional = true, Note = "absent de la maquette F2R v10 (L-918) : MutationButton" },
	{ Path = "GiveSection.GiveRow.GiveButton", Class = BUTTON },
	{ Path = "DangerSection.ResetRow.ResetProfileButton", Class = BUTTON },
} :: { Element }
local ADMIN_V10_GONE: { [string]: string } = {
	["GiveSection.MutationList"] = "absent de la maquette F2R v10 (L-918) : MutationButton",
	["EventsSection.EventList"] = "absent de la maquette F2R v10 (L-918) : EventList dans AdminAbuseSection",
}
for _, list in { "TargetSection.PlayerList", "GiveSection.ChoiceList", "GiveSection.MutationList", "EventsSection.EventList", "TeleportSection.ZoneList" } do
	local gone = ADMIN_V10_GONE[list]
	table.insert(adminElements, { Path = `{list}.Template`, Class = BUTTON, Template = true, Optional = if gone then true else nil, Note = gone })
	table.insert(adminElements, { Path = `{list}.Template.EntryName`, Optional = if gone then true else nil, Note = gone })
	table.insert(adminElements, { Path = `{list}.Template.Selected`, Optional = if gone then true else nil, Note = gone })
end
for _, row in { "Cash", "Speed" } do -- StrengthRow n'est plus au contrat (plus de Force, v2)
	table.insert(adminElements, { Path = `StatsSection.{row}Row.{row}Box`, Class = "TextBox" })
	table.insert(adminElements, { Path = `StatsSection.{row}Row.Give{row}Button`, Class = BUTTON })
end
for _, row in { "Treadmill", "ShopLevel", "Rayons" } do -- BenchRow n'est plus au contrat (plus de banc, v2)
	local gone = "absent de la maquette F2R v10 (L-918) : − / + et LevelLabel"
	table.insert(adminElements, { Path = `BaseSection.{row}Row.{row}Box`, Class = "TextBox", Optional = true, Note = gone })
	table.insert(adminElements, { Path = `BaseSection.{row}Row.Set{row}Button`, Class = BUTTON, Optional = true, Note = gone })
end
for _, kind in { "Item", "Box", "Aura", "Trail", "Potion", "Gamepass" } do
	local gone = if kind == "Aura" then "absent de la maquette F2R v10 (L-918) : auras retirées le 07/12" else nil
	table.insert(adminElements, { Path = `GiveSection.KindRow.{kind}KindButton`, Class = BUTTON, Optional = if gone then true else nil, Note = gone })
	table.insert(adminElements, { Path = `GiveSection.KindRow.{kind}KindButton.Selected`, Optional = if gone then true else nil, Note = gone })
end
-- a527 (Cantin, 28/11) : ForceSection (prochain colis de l'admin, commande ForceNextUnbox) ; facultative : absente,
-- AdminController la construit (version grise) sous GiveSection ; l'objet et la mutation sont ceux choisis dans GiveSection.
for _, entry in {
	{ Path = "ForceSection.WeightBox", Class = "TextBox" },
	{ Path = "ForceSection.ForceButton", Class = BUTTON },
	{ Path = "ForceSection.ClearButton", Class = BUTTON },
} do
	table.insert(adminElements, { Path = entry.Path, Class = entry.Class, Optional = true, Note = "ForceSection construite par le code (a527)" })
end
-- Cantin (10/12, Features.AdminProdSafety) : bandeau de contexte (environnement dit par le serveur, portée, cible et son
-- avatar), conseillé sous Root ; facultatif : absent, AdminController construit une version grise aux mêmes noms.
for _, entry in {
	{ Path = "ContextBar.EnvLabel", Class = "TextLabel" },
	{ Path = "ContextBar.ScopeLabel", Class = "TextLabel" },
	{ Path = "ContextBar.TargetNameLabel", Class = "TextLabel" },
	{ Path = "ContextBar.TargetAvatar", Class = "ImageLabel" },
} do
	table.insert(adminElements, { Path = entry.Path, Class = entry.Class, Optional = true, Note = "ContextBar construite par le code (10/12)" })
end
-- L-918 (Clément 15/12, admin v10 validé ; Features.AdminF2R / AdminF2RDev, Admin/PanelF2R) : noms de la maquette F2R lus par le
-- code. Facultatifs : l'ancien écran (encore en service en DEV et en PROD) ne les a pas, et le code fait sans eux (comportement d'avant).
-- Onglets : <X>Tab (bouton, page = section de Root.Body) et son Selected, allumé sur l'onglet choisi.
local ADMIN_V10 = "maquette F2R v10 : lu par le code (L-918)"
for _, entry in {
	{ Path = "ContextBar.EnvChip", Class = "TextLabel" },
	{ Path = "GiveSection.SearchRow.MutationButton", Class = BUTTON },
	{ Path = "GiveSection.KindRow.CashKindButton", Class = BUTTON },
	{ Path = "GiveSection.KindRow.SpeedKindButton", Class = BUTTON },
	{ Path = "GiveSection.KindRow.MegaKindButton", Class = BUTTON },
	{ Path = "GiveSection.KindRow.MegaKindButton.Selected" },
	{ Path = "StatsSection.CashRow.NowLabel", Class = "TextLabel" },
	{ Path = "StatsSection.SpeedRow.NowLabel", Class = "TextLabel" },
	{ Path = "TitlesSection.TitleOwnerButton", Class = BUTTON },
	{ Path = "TitlesSection.TitleOgButton", Class = BUTTON },
	{ Path = "TitlesSection.TitleTesterButton", Class = BUTTON },
	{ Path = "TitlesSection.TitleVipButton", Class = BUTTON },
	{ Path = "TitlesSection.GiveTitleButton", Class = BUTTON },
	{ Path = "TitlesSection.RemoveTitleButton", Class = BUTTON },
	{ Path = "AdminAbuseSection.LaunchEventButton", Class = BUTTON },
	{ Path = "AdminAbuseSection.EventList.Template", Class = BUTTON, Template = true },
	{ Path = "AdminAbuseSection.EventList.Template.EntryName", Class = "TextLabel" },
	{ Path = "AdminAbuseSection.EventList.Template.StateLabel", Class = "TextLabel" },
	{ Path = "AdminAbuseSection.EventList.Template.ActionLabel", Class = "TextLabel" },
	{ Path = "AdminAbuseSection.RunningList.Template.StateLabel", Class = "TextLabel" },
	{ Path = "AdminAbuseSection.ThemeList.Template.RowMinutesBox", Class = "TextBox" },
	{ Path = "AdminAbuseSection.ThemeList.Template.ThemeLabel", Class = "TextLabel" },
	{ Path = "PollsSection.PollLive", Class = "GuiObject" },
} :: { Element } do
	table.insert(adminElements, { Path = entry.Path, Class = entry.Class, Template = entry.Template, Optional = true, Note = ADMIN_V10 })
end
for _, tab in { "Players", "Give", "Titles", "Teleport", "Announce", "Polls", "Mail", "Log", "Stats", "Abuse", "Reset" } do
	table.insert(adminElements, { Path = `Tabs.{tab}Tab`, Class = BUTTON, Optional = true, Note = ADMIN_V10 })
	table.insert(adminElements, { Path = `Tabs.{tab}Tab.Selected`, Optional = true, Note = ADMIN_V10 })
end
table.insert(UI.Screens, {
	Name = "UI_Admin",
	Class = "ScreenGui",
	Optional = true,
	Elements = adminElements,
})
-- Bouton du HUD qui ouvre UI_Admin (caché par Clément, montré par AdminController aux seuls admins). Entrée à part,
-- facultative, pour ne pas changer la liste d'UI_HUD : vérifiée quand UI_HUD est là.
table.insert(UI.Screens, {
	Name = "UI_HUD",
	Class = "ScreenGui",
	Optional = true,
	Elements = {
		{ Path = "AdminButton", Class = BUTTON },
		{ Path = "AdminButton.AdminLabel" },
	} :: { Element },
})
-- Bandeau d'entrée de zone (vague 30, L-110 ; relevé de Studio du 2026-11-12, agents/wave30-studio.md) : écran
-- UI_ZoneBanner, éteint au repos, allumé quelques secondes par ZoneBannerController quand le joueur passe une arche.
-- ZoneName = ville de la zone ; Advice.Speed et Advice.Damage = textes et couleurs des panneaux des magasins ;
-- Difficulty = « Easy », « Medium » ou « Hard ». Advice.RecommendedLabel est un texte fixe de Clément (pas lu).
table.insert(UI.Screens, {
	Name = "UI_ZoneBanner",
	Class = "ScreenGui",
	Elements = {
		{ Path = "Banner.ZoneName", Class = "TextLabel" },
		{ Path = "Advice.Speed", Class = "TextLabel" },
		{ Path = "Advice.Damage", Class = "TextLabel" },
		{ Path = "Difficulty", Class = "TextLabel" },
		{ Path = "Banner.ZoneIcon", Class = "ImageLabel", Optional = true, Note = "pas d'emblème de zone (L-1045)" },
		{ Path = "Banner.Band.Body.UIGradient", Class = "UIGradient", Optional = true, Note = "pas de couleur de zone (L-1045)" },
		-- L-1053 (Features.TopAnnounceV4) : avec les attributs Name_Zone<n> (ColorSequence) de Banner, l'entrée de zone du 25/12.
		{ Path = "Banner.ZoneName.Look", Class = "UIGradient", Optional = true, Note = "l'entrée de zone d'avant (L-1053)" },
		{ Path = "Banner.ZoneShadow", Class = "TextLabel", Optional = true, Note = "le nom de la zone sans son ombre (L-1053)" },
	} :: { Element },
})
-- Bulle des témoins (vague 30, liaison L-111 ; relevé de Studio du 2026-11-12, agents/wave30-studio.md) :
-- BB_Witness, copiée sur chaque témoin par WitnessController. Mark = le « ? » (Fill : cadre qui coupe, dont le
-- code règle la hauteur ; FillMark : le « ? » coloré) ; Alert = le « ! » de l'appel, caché par Clément, avec
-- PhoneIcon qui sonne. Back et Bang ne sont pas lus par le code.
table.insert(UI.Billboards, {
	Name = "BB_Witness",
	Class = "BillboardGui",
	Elements = {
		{ Path = "Mark" },
		{ Path = "Mark.Fill" },
		{ Path = "Mark.Fill.FillMark", Class = "TextLabel" },
		{ Path = "Alert" },
		{ Path = "Alert.PhoneIcon" },
	} :: { Element },
})
-- Compteur de chance au-dessus d'un colis qui s'ouvre sur son rayon (vague 31, L-112 ; relevé de Studio du
-- 2026-11-12, agents/wave31-studio.md) : BB_ShelfOpen, copiée par ShelfOpenController. Row.Luck = « ×1.25 LUCK »
-- écrit par le code ; Row.LuckIcon = le trèfle, penché à chaque tic.
table.insert(UI.Billboards, {
	Name = "BB_ShelfOpen",
	Class = "BillboardGui",
	Elements = {
		{ Path = "Row" },
		{ Path = "Row.Luck", Class = "TextLabel" },
		{ Path = "Row.LuckIcon" },
	} :: { Element },
})
-- Ligne Mutation de BB_Item (vague 34, a119) : a312, dans la liste de BB_Item en tête de fichier (avant : une 2e entrée
-- BB_Item, où les boucles du poids mettaient Weight une 2e fois, d'où des avertissements comptés deux fois).

-- Claim All et pastilles « ! » (vague 34, L-127 points 2 et 3 ; script de Clément tools/clement/alerts_claimall_build.luau).
-- Pastilles cachées par Clément, montrées par le code quand le joueur a quelque chose à faire (UI/AlertBadge) ; leur
-- UIScale Pulse bat tant qu'elles sont visibles. Entrées à part, à la fin, pour ne pas changer les listes existantes.
-- UI_HUD : un exemplaire dans LeftRail et un dans LeftRailTouch (UI.Twins) ; RailAlertController et RewardsController.
local hudAlerts = {} :: { Element }
-- Vague 59 : InventoryButton.InventoryAlert sorti avec l'inventaire (UI.Retired).
for _, pair in { { "IndexButton", "IndexAlert" }, { "RebirthButton", "RebirthAlert" }, { "SkillTreeButton", "SkillTreeAlert" }, { "RewardsButton", "RewardsAlert" } } do
	-- a312 : RewardsButton.RewardsAlert est déjà dans la liste principale d'UI_HUD (exigée pareil) : pas une 2e fois.
	if pair[1] ~= "RewardsButton" then
		table.insert(hudAlerts, { Path = `{pair[1]}.{pair[2]}` })
	end
	table.insert(hudAlerts, { Path = `{pair[1]}.{pair[2]}.Pulse`, Class = "UIScale" })
end
table.insert(UI.Screens, {
	Name = "UI_HUD",
	Class = "ScreenGui",
	Optional = true,
	Elements = hudAlerts,
})
-- UI_Index_v3 (IndexController) : ClaimButton.ClaimAlert (la zone visible), ZoneAlert de chaque section, CategoryAlert
-- de NORMAL. Vague 72 (a242, L-213) : UnlockedBar.ClaimAllButton et son ClaimAllAlert sortis du contrat (retirés de
-- l'écran par Clément, UI.Retired) ; IndexController le branche encore s'il revient.
local indexAlerts = {
	{ Path = "Rewards.ClaimButton.ClaimAlert" },
	{ Path = "Rewards.ClaimButton.ClaimAlert.Pulse", Class = "UIScale" },
	{ Path = "Categories.NormalButton.CategoryAlert" },
	{ Path = "Categories.NormalButton.CategoryAlert.Pulse", Class = "UIScale" },
} :: { Element }
for _, section in { "Zone1Section", "Zone2Section", "Zone3Section", "Zone4Section", "Zone5Section", "Zone6Section", "SecretsSection" } do
	table.insert(indexAlerts, { Path = `{section}.ZoneArt.ZoneAlert` })
	table.insert(indexAlerts, { Path = `{section}.ZoneArt.ZoneAlert.Pulse`, Class = "UIScale" })
end
-- a312 : ajoutées à la seule définition d'UI_Index_v3 (indexV3Elements, plus haut) ; avant, une 2e entrée UI_Index_v3
-- (écran facultatif) où la boucle des nouveautés a207 remettait ses 16 éléments, comptés deux fois par le ContractChecker.
for _, element in indexAlerts do
	table.insert(indexV3Elements, element)
end
-- UI_Rewards (RewardsController) : TabAlert de chaque onglet (le jour à réclamer ; un palier atteint à réclamer).
-- a312 : dans la seule définition d'UI_Rewards (rewardsElements, plus haut) ; avant, une 2e entrée où la boucle du
-- coffre hebdomadaire remettait WeeklyChest et ses 8 éléments.
for _, element in {
	{ Path = "Tabs.DailyTab.TabAlert" },
	{ Path = "Tabs.DailyTab.TabAlert.Pulse", Class = "UIScale" },
	{ Path = "Tabs.PlaytimeTab.TabAlert" },
	{ Path = "Tabs.PlaytimeTab.TabAlert.Pulse", Class = "UIScale" },
} :: { Element } do
	table.insert(rewardsElements, element)
end
-- Cantin, 09/12 : étiquette « LOCK » au-dessus du bouton rouge PlotDoor/ShutterButton de sa boutique, copiée par
-- ShopLockController (Features.ShopLockButton / …Dev) sous PlayerGui, vue du propriétaire seul (Adornee = le bouton).
-- Texte dans un TextLabel `Label`. Facultative : sans elle, une étiquette V0 construite par le code.
table.insert(UI.Billboards, {
	Name = "BB_ShopLock",
	Class = "BillboardGui",
	Optional = true,
	Elements = {
		{ Path = "Label", Class = "TextLabel" },
	} :: { Element },
})
-- L-610 (Clément, 03/12, références « Casser et Voler ») : barre de vie de la porte des boutiques de joueurs, copiée par
-- WindowController (Features.GlassHealthBar / …Dev) à la place de BB_WindowHP sur les seules parcelles. Bar (fond),
-- Bar.Fill (largeur pleine = attribut FillWidth, de Fill, de Bar ou du billboard), Bar.Flash (blanc, caché : la part
-- perdue), Bar.Label (« 7/40 HP »). Facultative : sans elle, BB_WindowHP comme avant.
table.insert(UI.Billboards, {
	Name = "BB_GlassHealth",
	Class = "BillboardGui",
	Optional = true,
	Elements = {
		{ Path = "Bar", Class = "GuiObject" },
		{ Path = "Bar.Fill", Class = "GuiObject" },
		{ Path = "Bar.Label", Class = "TextLabel" },
		{ Path = "Bar.Flash", Class = "GuiObject", Optional = true, Note = "la part perdue ne flashe pas en blanc" },
	} :: { Element },
})
-- Barre de PV de la vitrine de la Fortune Tower (L-108 point 8, vague 37, a123 ; nom proposé à Clément) :
-- mêmes éléments que BB_TruckHP. Facultative : sans elle, FortuneTowerController prend BB_TruckHP telle quelle.
table.insert(UI.Billboards, {
	Name = "BB_FortuneHP",
	Class = "BillboardGui",
	Optional = true,
	Elements = { { Path = "Fill" }, { Path = "Label" } } :: { Element },
})
-- Ligne Mutation de BB_Carry (L-131 g, vague 38, a125 ; nom proposé à Clément, comme celle de BB_Item) :
-- facultative. Présente : CarryService y écrit la mutation (« BIG · GOLD ») et MutationFxController lui
-- donne le style de Assets/UI/MutationStyles/<Id>, comme à BB_Item et MutationTag. Absente : la mutation
-- reste écrite devant ItemName, sans style.
for _, billboard in UI.Billboards do
	if billboard.Name == "BB_Carry" then
		table.insert(billboard.Elements, {
			Path = "Mutation",
			Class = "TextLabel",
			Optional = true,
			Note = "la mutation reste écrite devant ItemName, sans style de mutation",
		})
	end
end
-- Panneau d'amélioration UpgradeSign (Model de Clément dans Assets/UI, L-082 ; UpgradeController) : vague 42
-- (L-157 point 2, accord de Clément), TextLabel facultatif Gain sous Level, « +16/s > +32/s » sur le panneau du
-- tapis. Seul Gain est vérifié ici (le reste du panneau est contrôlé par UpgradeController au démarrage).
table.insert(UI.Billboards, {
	Name = "UpgradeSign",
	Class = "Model",
	Optional = true,
	Elements = {
		{
			Path = "Gain",
			Class = "TextLabel",
			Optional = true,
			Note = "le gain du tapis (« +16/s > +32/s ») n'est pas affiché",
		},
	} :: { Element },
})
-- Multiplicateur du trail sur BB_Gain (vague 47, a155 ; nom proposé à Clément) : facultatif. Présent : le
-- code y écrit « ×2 » (trail équipé > 1) et le montre, sinon le cache. Absent : « ×2 » ajouté à Row.Amount
-- en texte enrichi (UiMotion.FloatGain.TrailMultiplierColor).
table.insert(UI.Billboards, {
	Name = "BB_Gain",
	Class = "BillboardGui",
	Optional = true,
	Elements = {
		{ Path = "Row.Multiplier", Class = "TextLabel", Optional = true, Note = "le « ×2 » du trail est ajouté à Row.Amount en texte enrichi" },
	} :: { Element },
})
-- Billboard du grand socle de l'objet le plus rare (vague 50, a161, L-165 point 5 ; noms proposés par Clément,
-- pas encore livré) : facultatif. VfxController en pose une copie sur RarestDisplay/LabelPoint de chaque boutique ;
-- absent : BB_Rarest à la place. Vague 60 (a196, T-096) : le code écrit « BEST ITEM » dans Header (Config/Vfx.Rarest.Title)
-- et le revenu/s de l'objet dans Income (nom proposé à Clément ; absent : dans Odds).
table.insert(UI.Billboards, {
	Name = "BB_RarestDisplay",
	Class = "BillboardGui",
	Optional = true,
	Elements = {
		{ Path = "Header", Class = "TextLabel", Optional = true, Note = "« BEST ITEM » n'est pas affiché" },
		{ Path = "Rarity", Class = "TextLabel", Optional = true, Note = "la rareté n'est pas affichée" },
		{ Path = "ItemName", Class = "TextLabel", Optional = true, Note = "le nom de l'objet n'est pas affiché" },
		{ Path = "Mutation", Class = "TextLabel", Optional = true, Note = "la mutation n'est pas affichée" },
		{ Path = "Odds", Class = "TextLabel", Optional = true, Note = "la chance (« 1 in 5,300,000,000 ») n'est pas affichée" },
		{ Path = "Income", Class = "TextLabel", Optional = true, Note = "le revenu/s de l'objet s'écrit dans Odds, à la place de la chance" },
	} :: { Element },
})

-- Code cadeau et compte à rebours de MAJ (MAJ 0, a162 ; noms proposés à Clément) : CodeController. Tous
-- facultatifs ; le code les cherche aussi dans UI_Rewards. a312 : dans la seule définition d'UI_Settings
-- (settingsElements, plus haut), au lieu d'une 2e entrée UI_Settings.
for _, element in {
	{ Path = "CodeBox", Class = "TextBox", Optional = true, Note = "pas de champ de code cadeau" },
	{ Path = "RedeemButton", Class = BUTTON, Optional = true, Note = "le code s'envoie avec Entrée seulement" },
	{ Path = "CodeStatus", Class = "TextLabel", Optional = true, Note = "la réponse arrive en Notify seulement" },
	{ Path = "UpdateCountdown", Class = "TextLabel", Optional = true, Note = "pas de compte à rebours de MAJ" },
} :: { Element } do
	table.insert(settingsElements, element)
end

-- SettingsFix (Cantin 06/12 ; rangées de la maquette du 22/11, L-432, relevées dans la place DEV le 06/12) : bascules
-- de confort et de performance (mêmes enfants que VfxRow.Toggle : OnFill, OffFill, ToggleKnob, ToggleLabel) et choix
-- de la taille du HUD (comme ClickRow). Toutes facultatives ; branchées par SettingsController (Config/Settings.Toggles).
for _, row in { "PerfRow", "OthersFxRow", "ShakeRow", "FovRow", "FlashRow" } do
	table.insert(settingsElements, { Path = `{row}.Toggle`, Class = BUTTON, Optional = true, Note = `réglage {row} absent de l'écran` })
end
for _, name in { "PrevButton", "NextButton" } do
	table.insert(settingsElements, { Path = `HudSizeRow.{name}`, Class = BUTTON, Optional = true, Note = "pas de choix de la taille du HUD" })
end
table.insert(settingsElements, { Path = "HudSizeRow.ChoiceLabel", Optional = true, Note = "la taille du HUD choisie n'est pas écrite" })

-- Étiquette des stands et des zones du hub (L-165 point 6, vague 50, a160 ; nom proposé par Clément, V0) : posée
-- par Clément au-dessus de chaque stand et de chaque zone (dans la map, pas seulement ici), avec l'attribut texte
-- LabelKey ; HubController écrit dans Label le texte anglais de Config/Hub.Labels. Facultative.
table.insert(UI.Billboards, {
	Name = "BB_ZoneLabel",
	Class = "BillboardGui",
	Optional = true,
	Elements = {
		{ Path = "Label", Class = "TextLabel", Optional = true, Note = "le texte de LabelKey n'est pas écrit" },
	} :: { Element },
})

-- Chrono de police (vague 51, a165 ; L-157, posé par Clément) : UIGradient éteint de HeistTimer.Box, allumé par
-- HudController pendant « POLICE IN » à la place de Box.UIGradient. Facultatif : sans lui, seul le texte change de
-- couleur (attribut HeistTimer@PoliceTextColor, sinon UiMotion.TimerTick.PoliceColor).
-- Rangé juste après HeistTimer (la fin de la liste du HUD reste SkillTreeButton). a312 : seulement dans l'entrée
-- UI_HUD qui a HeistTimer (avant : aussi au bout des entrées à part d'UI_Admin et des pastilles, compté 3 fois).
for _, screen in UI.Screens do
	local after: number? = nil
	if screen.Name == "UI_HUD" then
		for rank, element in screen.Elements do
			if element.Path == "HeistTimer" then
				after = rank
			end
		end
	end
	if after ~= nil then
		table.insert(screen.Elements, after + 1, {
			Path = "HeistTimer.Box.PoliceGradient",
			Class = "UIGradient",
			Optional = true,
			Note = "le fond du chrono de police reste orange",
		})
	end
end

-- Coffre hebdomadaire de UI_Rewards (agent a166, MAJ 1 ; noms proposés à Clément, tous facultatifs) :
-- RewardsController cache WeeklyChest tant que Features.WeeklyChest est coupé. Vague 80 (a267) : allumé en DEV ; sans
-- WeeklyChest.WeeklyClaimButton, les jours se comptent mais rien ne se montre ni ne se réclame (aucune pastille).
for _, screenDef in UI.Screens do
	if screenDef.Name == "UI_Rewards" then
		table.insert(screenDef.Elements, { Path = "WeeklyChest", Optional = true, Note = "pas de coffre hebdomadaire dans UI_Rewards (MAJ 1)" })
		table.insert(screenDef.Elements, { Path = "WeeklyChest.Progress", Class = "TextLabel", Optional = true, Note = "le compte « 3/5 » des jours n'est pas écrit" })
		for day = 1, 5 do
			table.insert(screenDef.Elements, { Path = `WeeklyChest.WeekDays.Day{day}.Done`, Optional = true, Note = "la jauge des 5 jours ne s'allume pas" })
		end
		table.insert(screenDef.Elements, { Path = "WeeklyChest.WeeklyClaimButton", Class = BUTTON, Optional = true, Note = "le coffre hebdomadaire ne se réclame pas" })
		table.insert(screenDef.Elements, { Path = "WeeklyChest.WeeklyClaimButton.ClaimLabel", Optional = true, Note = "le texte CLAIM / LOCKED / CLAIMED va dans le bouton" })
	end
end

-- Vague 52 (a170) : éléments sortis du contrat, que le code ne lit plus. Encore là chez Clément, le ContractChecker
-- les signale en note, jamais en problème : il peut les retirer quand il veut. Screens : chemin depuis StarterGui ;
-- Billboards : depuis le dossier BillboardFolder (Contract/Find, segments cherchés parmi les descendants).
local BOX_GONE = "colis porté et ouvert en base retirés (2026-11-15)"
UI.Retired = {
	Screens = {
		-- Vague 73 (a251, L-246) : UI_Unbox revient au contrat (le fondu des bords de la nouvelle ouverture, plus bas).
		["UI_Inventory.Tabs.BoxesTab"] = BOX_GONE,
		["UI_Inventory.BoxesSection"] = BOX_GONE,
		-- Vague 59 (a190, L-182 point 5, L-183) : inventaire archivé (InventoryController en sommeil).
		["UI_HUD.InventoryButton"] = "inventaire archivé (L-182 point 5), bouton retiré du nouveau HUD (L-183)",
		-- Vague 63 (a205, L-202 point 1, L-192 Q1) : plus de menu « More ».
		["UI_HUD.MenuButton"] = "menu « More » retiré (L-202), les boutons sont dans LeftRail et TopLeftRow",
		["UI_HUD.MenuPanel"] = "menu « More » retiré (L-202), les boutons sont dans LeftRail et TopLeftRow",
		["UI_HUD.MenuArea"] = "menu « More » retiré (L-202), les boutons sont dans LeftRail et TopLeftRow",
		-- Vague 72 (a242, L-213) : « Claim All » de l'index retiré de l'écran par Clément.
		["UI_Index_v3.UnlockedBar.ClaimAllButton"] = "« Claim All » de l'index retiré par Clément (L-213)",
		-- a438 (24/11, lot 5 du check-up a417) : l'ancienne boutique Robux, remplacée par UI_RobuxShop_v2 (vague 63).
		["UI_RobuxShop"] = "ancienne boutique Robux, remplacée par UI_RobuxShop_v2 (a438)",
	},
	Billboards = {
		BB_OpenTimer = BOX_GONE,
		-- Vague 74 (a257, L-253 point 3, L-254 point 2) : plus de mot au-dessus des coups de l'ouverture du colis.
		BB_UnboxWord = "plus de mot au-dessus des coups de l'ouverture du colis (L-253, L-254)",
	},
} :: { Screens: { [string]: string }, Billboards: { [string]: string } }

-- Bannière d'événement live (vague 51, a167, MAJ 0 ; noms proposés à Clément) : facultative. En bas ou au milieu
-- de l'écran, jamais en haut. EventBannerController l'allume (Enabled) pendant un événement de Config/LiveEvents :
-- Title (« ADMIN ABUSE »), Timer (« 29:59 »), Effect (effet en une ligne). Absente : aucun affichage, les effets
-- jouent quand même.
table.insert(UI.Screens, {
	Name = "UI_EventBanner",
	Class = "ScreenGui",
	Optional = true,
	Elements = {
		{ Path = "Title", Class = "TextLabel" },
		{ Path = "Timer", Class = "TextLabel" },
		{ Path = "Effect", Class = "TextLabel" },
	} :: { Element },
})

-- Vague 56 (a181, L-166 Q4) : icône de Damage dans UI_HUD, montrée avec Damage pendant la potion de force (HudController).
-- Rangée juste après Damage (SkillTreeButton reste le dernier élément du HUD). a312 : seulement dans l'entrée UI_HUD
-- qui a Damage (avant : aussi au bout des entrées à part, compté 3 fois).
for _, screenDef in UI.Screens do
	local after: number? = nil
	if screenDef.Name == "UI_HUD" then
		for rank, element in screenDef.Elements do
			if element.Path == "Damage" then
				after = rank
			end
		end
	end
	if after ~= nil then
		table.insert(screenDef.Elements, after + 1, { Path = "DamageIcon", Optional = true, Note = "Damage se montre sans son icône pendant la potion" })
	end
end

-- Cartes des boutiques par palier (vague 58, a186, L-176 ; Shared/ShopCardTier) : tout facultatif. Le fond de chaque
-- palier est dans Assets/UI/ShopCardBg (Contract/Models.ShopCardBg) ; TrailIconRotation est un attribut du Template
-- d'UI_AuraShop (trails couchés), pas un élément.
for _, screenDef in UI.Screens do
	if screenDef.Name == "UI_WeaponShop" or screenDef.Name == "UI_AuraShop" then
		table.insert(screenDef.Elements, { Path = "List.Template.Card", Optional = true, Note = "la carte garde le fond, la bordure et les studs du Template (L-176)" })
		table.insert(screenDef.Elements, { Path = "List.Template.RarityLabel", Class = "TextLabel", Optional = true, Note = "le nom du palier n'est pas écrit (L-176)" })
		table.insert(screenDef.Elements, { Path = "List.Template.IconArea", Optional = true, Note = "ni taille du visuel, ni ombre, ni rayons, lueur et étoiles (L-176)" })
		table.insert(screenDef.Elements, { Path = "List.Template.IconShadow", Class = "ImageLabel", Optional = true, Note = "le visuel n'a pas d'ombre (L-176)" })
	end
end

-- Panneau du voleur devant la boutique d'un autre joueur (L-169 Q6, livré par Clément le 2026-11-15) :
-- copié par PvPController. OwnerName (« Alice's Shop »), Income, HP (« 7/40 », dans HPLine avec HPIcon),
-- Status (pastille « LOCKED 23s », « OPEN », « ROB AGAIN IN 42s », cachée quand il n'y a rien à dire).
-- Panel, HPLine et HPIcon sont du décor. Facultatif : sans lui, un panneau V0 gris.
table.insert(UI.Billboards, {
	Name = "BB_ShopInfo",
	Class = "BillboardGui",
	Optional = true,
	Elements = {
		{ Path = "OwnerName", Class = "TextLabel" },
		{ Path = "Income", Class = "TextLabel" },
		{ Path = "HP", Class = "TextLabel" },
		{ Path = "Status", Class = "GuiObject" },
		-- Vague 72 (a245, L-216 point 3) : PvPController.
		{ Path = "OwnerAvatar", Class = "ImageLabel", Optional = true, Note = "pas de miniature du propriétaire" },
		{ Path = "BestItem", Class = "TextLabel", Optional = true, Note = "pas de nom du meilleur objet exposé" },
		-- a316 (L-296, Clément, 2026-11-23) : enfants de BestItem, cachés avec lui. BestIcon reçoit l'image ICON_ du
		-- meilleur objet (PvPController) ; BestLabel (« BEST ITEM ») est du décor, jamais écrit par le code.
		{ Path = "BestItem.BestIcon", Class = "ImageLabel", Optional = true, Note = "pas d'icône du meilleur objet exposé" },
		{ Path = "BestItem.BestLabel", Class = "TextLabel", Optional = true, Note = "pas de légende « BEST ITEM »" },
	} :: { Element },
})

-- Récompenses de renaissance (L-173 et L-168 Q2, vague 56, a183), tout est facultatif.
-- Tuiles à renaissance de l'arbre (les 4 tuiles de Config/SkillTree qui ont RequiresRebirth ; noms proposés par
-- Clément le 2026-11-15, adoptés) : calque RebirthLocked à côté de Bought, Available et Locked, avec LockedName
-- (« REBIRTH 1 ») et LockedLabel (« TO UNLOCK ») écrits par SkillTreeController.
for _, screenDef in UI.Screens do
	if screenDef.Name == "UI_SkillTree" then
		for _, tile in { "Tile_Curtain", "Tile_PotionTime", "Tile_DoorGuard", "Tile_Next1" } do
			table.insert(screenDef.Elements, { Path = `Tree.{tile}.RebirthLocked`, Optional = true, Note = "tuile à renaissance : le calque Locked est montré à la place" })
			table.insert(screenDef.Elements, { Path = `Tree.{tile}.RebirthLocked.LockedName`, Class = "TextLabel", Optional = true, Note = "« REBIRTH n » n'est pas écrit" })
			table.insert(screenDef.Elements, { Path = `Tree.{tile}.RebirthLocked.LockedLabel`, Class = "TextLabel", Optional = true, Note = "« TO UNLOCK » n'est pas écrit" })
		end
	end
end
-- Titre au-dessus du joueur (noms proposés à Clément, Config/Rebirths.Title) : RebirthTitleController en pose une
-- copie sur la tête de chaque joueur qui a fait une renaissance et écrit « REBIRTH n » dans TitleLabel.
table.insert(UI.Billboards, {
	Name = "BB_RebirthTitle",
	Class = "BillboardGui",
	Optional = true,
	Elements = {
		{ Path = "TitleLabel", Class = "TextLabel", Optional = true, Note = "« REBIRTH n » n'est pas écrit au-dessus du joueur" },
	} :: { Element },
})

-- Nouveau HUD (vague 59, a190 ; L-183 `UI_HUD`, noms de la page Figma « 30 HUD, tapis, poursuite », validés par
-- Clément ; docs/claude/notes/2026-11-15_figma-refonte-coordination.md). Pas encore construit dans Studio : tout est
-- facultatif, l'ancien HUD marche sans. Vague 63 (a205, L-202 point 1, L-192 Q1) : plus de menu « More » (MenuButton,
-- MenuAlert, MenuArea et MenuPanel sortis, UI.Retired) ; les petites icônes RewardsButton, InviteButton, SettingsButton
-- et RebirthButton sont dans TopLeftRow (attribut FollowTopbarInset : calé sur la barre de Roblox), mêmes noms, les
-- contrôleurs les cherchent partout dans l'écran.
-- RightRail porte DisplayedButton (ouvre UI_Displayed) et les boutons en situation de Config/Boosts, cachés par
-- Clément. Vague 72 (a242, L-219 point 4) : le bouton inventaire (dernier bouton du HUD) garde le nom DisplayedButton,
-- où qu'il soit dans UI_HUD (HudMenuController le cherche partout) ; InventoryButton reste l'inventaire archivé. CashSpent : « -$X » rouge après un achat. HudController et HudMenuController.
table.insert(UI.Screens, {
	Name = "UI_HUD",
	Class = "ScreenGui",
	Optional = true,
	Elements = {
		{ Path = "DisplayedButton", Class = BUTTON, Optional = true, Note = "UI_Displayed ne s'ouvre que par son propre bouton" },
		-- a319 (L-303) : SpeedBoostButton vend le gamepass ×2 Speed (DoubleSpeed) ; OnlyLabel, RobuxIcon et son Fill sont
		-- décoratifs, Hint n'est plus lu (retiré par Clément).
		{ Path = "SpeedBoostButton", Class = BUTTON, Optional = true, Note = "pas de bouton « x2 » sur le tapis" },
		{ Path = "SpeedBoostButton.Price.Amount", Class = "TextLabel", Optional = true, Note = "le prix Robux n'est pas écrit" },
		{ Path = "SleepButton", Class = BUTTON, Optional = true, Note = "pas de bouton « zZz » dans le couloir" },
		{ Path = "SleepButton.Price.Amount", Class = "TextLabel", Optional = true, Note = "le prix Robux n'est pas écrit" },
		{ Path = "SleepButton.Cooldown", Class = "TextLabel", Optional = true, Note = "la recharge n'est pas affichée" },
		{ Path = "CashSpent", Class = "TextLabel", Optional = true, Note = "l'argent décompte sans « -$X » à côté" },
		-- a471 (L-364) : colonne de droite du téléphone (miroir de LeftRailTouch), montrée à la place de RightRail.
		{ Path = "RightRailTouch", Optional = true, Note = "sur téléphone, la colonne de droite garde la taille du PC" },
		-- Vague 63 (a205, L-202 point 1) : cadre des petites icônes, dans la barre de Roblox.
		{ Path = "TopLeftRow", Optional = true, Note = "les petites icônes restent où Clément les a mises" },
	} :: { Element },
})

-- Capture, alerte et gains qui volent (vague 59, a192, L-184 et L-182 point 9 ; noms proposés à Clément), tout est
-- facultatif. UI_Caught : écran de la capture (CatchSceneController) : Title (« CAUGHT! », tamponné), ItemIcon (l'objet
-- qui repart vers son présentoir ou tombe), BarTop et BarBottom (bandes noires du renvoi à la base, la nuit : leur
-- taille de Clément = fermées, le code part de 0). Sans lui : un écran V0 du code, mêmes noms.
table.insert(UI.Screens, {
	Name = "UI_Caught",
	Class = "ScreenGui",
	Optional = true,
	Elements = {
		{ Path = "Title", Class = "GuiObject", Optional = true, Note = "pas de « CAUGHT! » tamponné" },
		{ Path = "ItemIcon", Class = "ImageLabel", Optional = true, Note = "l'objet ne repart pas à l'écran" },
		{ Path = "BarTop", Class = "GuiObject", Optional = true, Note = "pas de bande noire en haut au renvoi de nuit" },
		{ Path = "BarBottom", Class = "GuiObject", Optional = true, Note = "pas de bande noire en bas au renvoi de nuit" },
	} :: { Element },
})
for _, screenDef in UI.Screens do
	-- UI_Chase.HeistHint (palier 1 de l'alerte, ChaseController) n'est pas mis au contrat : UI_Chase n'a aucun nom imposé
	-- (L-071 point 6) ; sans lui, UI_Chase n'arrive qu'avec la poursuite, comme avant.
	if screenDef.Name == "UI_Escape" then
		-- « ITEM SECURED! » en carte (CatchSceneController).
		table.insert(screenDef.Elements, { Path = "Card", Optional = true, Note = "pas de carte d'objet" })
		table.insert(screenDef.Elements, { Path = "Card.ItemIcon", Class = "ImageLabel", Optional = true, Note = "pas d'objet en grand" })
		table.insert(screenDef.Elements, { Path = "Card.ItemName", Class = "TextLabel", Optional = true, Note = "pas de nom" })
		table.insert(screenDef.Elements, { Path = "Card.Rarity", Class = "TextLabel", Optional = true, Note = "pas de rareté" })
		table.insert(screenDef.Elements, { Path = "Card.Income", Class = "TextLabel", Optional = true, Note = "pas de revenu/s" })
		table.insert(screenDef.Elements, { Path = "Card.NewBadge", Class = "GuiObject", Optional = true, Note = "pas de « NEW! »" })
	elseif screenDef.Name == "UI_HUD" and screenDef.Elements[1] and screenDef.Elements[1].Path == "Cash" then
		-- Gains ponctuels qui volent (GainController) : le « +$X » du départ et le billet. Rangés juste après Cash (la
		-- fin de la liste du HUD reste SkillTreeButton).
		table.insert(screenDef.Elements, 2, { Path = "CashFly.Bill", Class = "GuiObject", Optional = true, Note = "CashFly.Template sert de billet" })
		table.insert(screenDef.Elements, 2, { Path = "CashFly.GainPop", Class = "TextLabel", Optional = true, Note = "CashFly.CounterPop sert au « +$X » du départ" })
		-- a524 (L-447) : l'icône de CashRow rebondit à l'arrivée des billets (Features.GainFlyToCounter).
		table.insert(screenDef.Elements, 2, { Path = "CashIcon", Class = "GuiObject", Optional = true, Note = "pas de rebond de l'icône à l'arrivée des billets (L-447)" })
	end
end

-- Écrans refaits de L-183 (vague 59, a191 ; noms de la page Figma « 20 Index et Exposés », pas encore dans
-- Studio) : facultatifs. UI_Index_v4 (IndexController) passe avant UI_Index_v3 quand il est là.
table.insert(UI.Screens, {
	Name = "UI_Index_v4",
	Class = "ScreenGui",
	Optional = true,
	Elements = {
		{ Path = "CloseButton", Class = BUTTON },
		{ Path = "UnlockedBar.Counter", Class = "TextLabel" },
		{ Path = "ZoneArt" },
		{ Path = "ZoneArt.ZoneName", Class = "TextLabel" },
		{ Path = "ZoneArt.ZoneTheme", Class = "TextLabel", Optional = true, Note = "les magasins de la zone ne sont pas écrits" },
		{ Path = "ZoneBar.Fill", Class = "GuiObject" },
		{ Path = "ZoneBar.ZoneCount", Class = "TextLabel" },
		{ Path = "Tabs.Zone1Tab", Class = BUTTON },
		{ Path = "Tabs.Zone2Tab", Class = BUTTON },
		{ Path = "Tabs.Zone3Tab", Class = BUTTON },
		{ Path = "Tabs.Zone4Tab", Class = BUTTON },
		{ Path = "Tabs.Zone5Tab", Class = BUTTON },
		{ Path = "Tabs.Zone6Tab", Class = BUTTON },
		{ Path = "Tabs.SecretsTab", Class = BUTTON, Optional = true, Note = "pas d'onglet des Secrets" },
		{ Path = "Cards", Class = "GuiObject" },
		{ Path = "Cards.Template", Template = true },
		{ Path = "Cards.Template.Clip", Class = "GuiObject" },
		{ Path = "Cards.Template.Icon", Class = "ImageLabel" },
		{ Path = "Cards.Template.ItemName", Class = "TextLabel" },
		{ Path = "Footer.Pager.PrevButton", Class = BUTTON },
		{ Path = "Footer.Pager.NextButton", Class = BUTTON },
		{ Path = "Footer.Pager.PageLabel", Class = "TextLabel", Optional = true, Note = "la page n'est pas écrite" },
		{ Path = "Footer.ClaimButton", Class = BUTTON },
		{ Path = "Footer.ClaimButton.RewardCaption", Class = "TextLabel", Optional = true, Note = "la récompense n'est pas écrite" },
		{ Path = "Footer.ClaimButton.RewardIcon", Class = "ImageLabel", Optional = true, Note = "pas d'icône de l'objet donné" },
		{ Path = "Footer.ClaimButton.ClaimAlert", Optional = true, Note = "pas de pastille « ! » sur la récompense" },
	} :: { Element },
})
-- UI_Displayed (DisplayedController ; nom gardé par Clément, L-192 Q4) : panneau des objets exposés, écran entier
-- allumé et éteint par UI_HUD.RightRail.DisplayedButton (vague 63 : plus d'OpenButton, L-202 point 4) ; sa réserve
-- (vague 63, a206, L-192 Q3, noms de L-202) : Panel.Reserve, facultative ; vague 73 (a255, L-241 point 4, décision de
-- Cantin du 18/11) : elle revient, titrée INVENTORY par Clément (Config/Displayed.ShowReserve = true), toujours montrée ;
-- l'écran s'ouvre aussi par UI_Hotbar.Bar.InventoryButton (en fin de fichier). La flèche de fermeture est CloseButton
-- (L-241 : même nom) : CloseArrowButton (vague 72) n'est plus au contrat, le code le branche encore s'il existe.
table.insert(UI.Screens, {
	Name = "UI_Displayed",
	Class = "ScreenGui",
	Optional = true,
	Elements = {
		{ Path = "Panel", Class = "GuiObject" },
		{ Path = "CloseButton", Class = BUTTON, Optional = true, Note = "le panneau se ferme par le bouton du HUD seulement" },
		{ Path = "DisplayCount.CountLabel", Class = "TextLabel", Optional = true, Note = "le compte « 3/8 » n'est pas écrit" },
		{ Path = "List.Template", Template = true },
		{ Path = "List.Template.Icon", Class = "ImageLabel" },
		{ Path = "List.Template.ItemName", Class = "TextLabel" },
		{ Path = "List.Template.Income", Class = "TextLabel" },
		{ Path = "List.Template.RarityChip.RarityLabel", Class = "TextLabel", Optional = true, Note = "la rareté n'est pas écrite" },
		{ Path = "List.Template.RemoveButton", Class = BUTTON, Optional = true, Note = "un objet ne se retire pas depuis le panneau" },
		{ Path = "DisplayBestButton", Class = BUTTON },
		{ Path = "Reserve", Class = "GuiObject", Optional = true, Note = "la réserve n'est pas montrée" },
		{ Path = "Reserve.ReserveCount.ReserveCountLabel", Class = "TextLabel", Optional = true, Note = "le nombre d'objets en réserve n'est pas écrit" },
		{ Path = "Reserve.ReserveList.Template", Template = true, Optional = true, Note = "la réserve reste vide" },
		{ Path = "Reserve.ReserveList.Template.Icon", Class = "ImageLabel", Optional = true, Note = "pas d'icône dans la réserve" },
		{ Path = "Reserve.ReserveList.Template.ItemName", Class = "TextLabel", Optional = true, Note = "pas de nom dans la réserve" },
		{ Path = "Reserve.ReserveList.Template.Income", Class = "TextLabel", Optional = true, Note = "pas de revenu/s dans la réserve" },
		{ Path = "Reserve.ReserveList.Template.DisplayButton", Class = BUTTON, Optional = true, Note = "un objet de la réserve ne se remet pas sur un présentoir" },
		-- Vague 66 (a219) : texte « PLACE » (Config/Displayed.LockedButtonText) sur un objet sous antivol à poser au sol.
		{ Path = "Reserve.ReserveList.Template.DisplayButton.DisplayLabel", Class = "TextLabel", Optional = true, Note = "un objet sous antivol garde « DISPLAY » sur son bouton" },
		-- a286 (Clément, 19/11, tools/clement/ui_displayed_une_liste.luau) : une seule liste. Panel.Reserve retiré,
		-- List.Template porte aussi DisplayButton (caché, montré par le code sur un objet de la réserve, RemoveButton
		-- sur un objet exposé) ; les objets exposés d'abord, la réserve en dessous ; Panel.ListEmpty montré quand il
		-- n'y a aucun objet. Les deux formes marchent : avec Panel.Reserve, la réserve reste à part.
		{ Path = "List.Template.DisplayButton", Class = BUTTON, Optional = true, Note = "liste unique pas encore là : la réserve reste dans Panel.Reserve" },
		{ Path = "List.Template.DisplayButton.DisplayLabel", Class = "TextLabel", Optional = true, Note = "liste unique : un objet sous antivol garde « DISPLAY » sur son bouton" },
		{ Path = "ListEmpty", Class = "GuiObject", Optional = true, Note = "liste unique : pas de texte quand il n'y a aucun objet" },
	} :: { Element },
})


-- Liste des tâches du tuto (vague 60, a197 ; noms proposés à Clément, tous facultatifs) : TutorialController clone
-- Tasks.Template par tâche montrée (LayoutOrder = numéro de la tâche), écrit Goal, montre Check sur une tâche faite,
-- Progress (ce qu'il faut faire, « Earn cash: $100 / $300 to buy the Wrench ») et Why sur la tâche en cours.
for _, screenDef in UI.Screens do
	if screenDef.Name == "UI_Tutorial" then
		table.insert(screenDef.Elements, { Path = "Tasks", Optional = true, Note = "pas de liste des tâches : l'étape et sa progression s'écrivent dans Bubble.Label, sous la bulle" })
		table.insert(screenDef.Elements, { Path = "Tasks.Template", Template = true, Optional = true, Note = "la liste des tâches n'est pas remplie" })
		table.insert(screenDef.Elements, { Path = "Tasks.Template.Goal", Class = "TextLabel", Optional = true, Note = "le but de la tâche n'est pas écrit" })
		table.insert(screenDef.Elements, { Path = "Tasks.Template.Check", Optional = true, Note = "une tâche faite n'est pas cochée" })
		table.insert(screenDef.Elements, { Path = "Tasks.Template.Progress", Class = "TextLabel", Optional = true, Note = "ce qu'il faut faire et la progression ne sont pas écrits" })
		table.insert(screenDef.Elements, { Path = "Tasks.Template.Why", Class = "TextLabel", Optional = true, Note = "la raison de la tâche n'est pas écrite" })
	end
end

-- Récompense de zone de l'index v4 : l'objet seul (vague 61, a201, décision de Clément L-192) ; Footer.ItemReward
-- remplace SpeedReward et CashReward (cachés par IndexController s'ils sont encore là). Facultatifs.
for _, screenDef in UI.Screens do
	if screenDef.Name == "UI_Index_v4" then
		table.insert(screenDef.Elements, { Path = "Footer.ItemReward", Optional = true, Note = "l'objet donné par la zone n'est montré que sur ClaimButton" })
		table.insert(screenDef.Elements, { Path = "Footer.ItemReward.RewardIcon", Class = "ImageLabel", Optional = true, Note = "pas d'image de l'objet donné" })
		table.insert(screenDef.Elements, { Path = "Footer.ItemReward.RewardCaption", Class = "TextLabel", Optional = true, Note = "le nom de l'objet donné n'est pas écrit" })
	end
end

-- Billboard de la cinématique d'ouverture (vague 62, a204, L-198 ; noms proposés à Clément) : facultatif. RevealController
-- en pose une copie au-dessus de l'objet qui sort du colis, au marqueur Reveal, et y écrit le nom, la rareté (à sa
-- couleur), le poids (« 1 250 kg ») et la mutation d'effet (cachée sans). Absent : un billboard V0 du code, mêmes noms.
table.insert(UI.Billboards, {
	Name = "BB_Reveal",
	Class = "BillboardGui",
	Optional = true,
	Elements = {
		{ Path = "ItemName", Class = "TextLabel" },
		{ Path = "Rarity", Class = "TextLabel" },
		{ Path = "Weight", Class = "TextLabel", Optional = true, Note = "le poids n'est pas écrit" },
		{ Path = "Mutation", Class = "TextLabel", Optional = true, Note = "la mutation n'est pas écrite" },
		-- a287 (2026-11-21) : la vraie cote « 1 IN N » (cachée sans plan) et le revenu « +$X/s » de l'objet révélé.
		{ Path = "Odds", Class = "TextLabel", Optional = true, Note = "la cote finale n'est pas écrite sous l'objet" },
		{ Path = "Income", Class = "TextLabel", Optional = true, Note = "le revenu de l'objet n'est pas écrit" },
		-- L-568 (Features.RevealCardV2) : « NEW! », montré seulement à la première obtention de l'objet (Index de l'ouvreur).
		{ Path = "NewBadge", Class = "TextLabel", Optional = true, Note = "pas de « NEW! » à la première obtention" },
		-- L-706 (VFX-005, Features.UnboxRevealGrow) : le mot de la classe de taille (« COLOSSAL! »), caché jusqu'au marqueur
		-- Top ; Clément l'habille.
		{ Path = "SizeClass", Class = "TextLabel", Optional = true, Note = "le mot de la classe de taille (« COLOSSAL! ») n'est pas écrit" },
	} :: { Element },
})
-- L-789 (Features.RevealOnCrate ; Config/Unbox.Crate.Board) : texte posé sur le colis pendant sa croissance, au-dessus de
-- BB_UnboxOdds (qui garde la luck) : Weight monte par étapes (couleurs et ressort de BB_Reveal.Weight, UIGradient
-- facultatif), SizeClass montré à la fin de la montée, Odds = « 1 IN X ». Facultatif : absent, une copie de BB_Reveal
-- (ou le billboard du code), dont les lignes de l'objet (ItemName, Rarity, Mutation, Income, NewBadge) sont cachées.
table.insert(UI.Billboards, {
	Name = "BB_RevealCrate",
	Class = "BillboardGui",
	Optional = true,
	Elements = {
		{ Path = "Weight", Class = "TextLabel", Optional = true, Note = "le poids n'est pas écrit sur le colis" },
		{ Path = "SizeClass", Class = "TextLabel", Optional = true, Note = "la classe de taille n'est pas écrite sur le colis" },
		{ Path = "Odds", Class = "TextLabel", Optional = true, Note = "le « 1 IN X » n'est pas écrit sur le colis" },
	} :: { Element },
})


-- Poids des objets (vague 62, a203 ; noms proposés à Clément, tous facultatifs) : « 1,250 kg » (Shared/ItemWeight.Format)
-- dans un texte Weight à côté du revenu/s, sur l'étiquette d'un objet exposé (BB_Item, DisplayService), d'un objet porté
-- (BB_Carry, CarryService), du grand socle « BEST ITEM » (BB_RarestDisplay, VfxController) et des cases de la barre du
-- bas (UI_Hotbar Bar.Template, HotbarController). Absent : le poids n'est pas affiché.
for _, billboardDef in UI.Billboards do
	if billboardDef.Name == "BB_Item" or billboardDef.Name == "BB_Carry" or billboardDef.Name == "BB_RarestDisplay" then
		table.insert(billboardDef.Elements, { Path = "Weight", Class = "TextLabel", Optional = true, Note = "le poids de l'objet n'est pas affiché" })
	end
end
-- L-1007 (CovetedFxController) : StolenLabel, rangé dans un Folder « Convoite » (tout ce qu'il contient est montré et caché
-- avec lui), et son enfant StolenFront (UIGradient « Degrade », UIStroke) : « x3 » dans les deux. Livré caché.
for _, billboardDef in UI.Billboards do
	if billboardDef.Name == "BB_Item" or billboardDef.Name == "BB_Carry" then
		table.insert(billboardDef.Elements, { Path = "StolenLabel", Class = "TextLabel", Optional = true, Note = "le nombre de vols n'est pas affiché (L-1007)" })
	end
end
for _, screenDef in UI.Screens do
	if screenDef.Name == "UI_Hotbar" then
		table.insert(screenDef.Elements, { Path = "Bar.Template.Weight", Class = "TextLabel", Optional = true, Note = "le poids de l'objet n'est pas affiché dans sa case" })
	end
end

-- Antivol d'un objet posé au sol ou tenu en main (vague 31, L-112 ; a178) : BB_AntiTheft de Clément, copié par
-- UnboxController (sinon un billboard V0 aux mêmes noms). Vague 63 (a205, L-202 point 3) : LockIcon, le cadenas doré,
-- caché quand TimeLabel passe à « UNLOCKED! » sur un objet posé au sol ; absent, rien ne casse.
table.insert(UI.Billboards, {
	Name = "BB_AntiTheft",
	Class = "BillboardGui",
	Optional = true,
	Elements = {
		{ Path = "ItemName", Class = "TextLabel" },
		{ Path = "TimeLabel", Class = "TextLabel" },
		{ Path = "LockIcon", Class = "GuiObject", Optional = true, Note = "pas de cadenas au-dessus du nom" },
	} :: { Element },
})

-- Index v4 de Figma construit sous le nom UI_Index_v3 (vague 63, a207, L-201) : nouveautés de Clément, facultatives
-- (IndexController marche sans elles, comme avec l'écran d'avant).
for _, screenDef in UI.Screens do
	if screenDef.Name == "UI_Index_v3" then
		for zone = 1, 6 do
			local section = `Zone{zone}Section`
			table.insert(screenDef.Elements, { Path = `{section}.ZoneTheme`, Class = "TextLabel", Optional = true, Note = "ZoneName garde les magasins de la zone, pas la ville" })
			table.insert(screenDef.Elements, { Path = `{section}.ZoneBar.RewardIcon`, Class = "ImageLabel", Optional = true, Note = "l'objet donné par la zone n'est pas montré au bout de la barre" })
		end
		table.insert(screenDef.Elements, { Path = "Rewards.ItemReward.RewardIcon", Class = "ImageLabel", Optional = true, Note = "pas d'image de l'objet donné" })
		table.insert(screenDef.Elements, { Path = "Rewards.ItemReward.RewardCaption", Class = "TextLabel", Optional = true, Note = "le nom de l'objet donné n'est pas écrit" })
		table.insert(screenDef.Elements, { Path = "Rewards.ClaimButton.ReadyGradient", Class = "UIGradient", Optional = true, Note = "ClaimButton ne passe pas au vert quand la récompense est prête" })
		table.insert(screenDef.Elements, { Path = "Categories.LimitedButton", Class = BUTTON, Optional = true, Note = "rien à cacher" })
	end
end

-- Boutique Robux v2 (vague 63, a208 ; L-200, noms v3 de L-204) : a438 (24/11) : le seul écran de la boutique Robux,
-- donc obligatoire (l'ancien UI_RobuxShop est retiré) : une seule liste List qui défile, les onglets y font défiler jusqu'à leur
-- section ; chaque section remplit sa Grid depuis son Template ; Featured = pack de départ ; Crate = caisse
-- exclusive (cachée tant que Features.RobuxCrate est à false).
do
	local elements: { Element } = {
		{ Path = "CloseButton", Class = BUTTON },
		{ Path = "Tabs.OffersTab", Optional = true, Note = "onglet absent de la boutique v26 de Clément, une seule page (L-890, L-910 point 8)" },
		{ Path = "Tabs.GamepassesTab", Optional = true, Note = "onglet absent de la boutique v26 de Clément, une seule page (L-890, L-910 point 8)" },
		{ Path = "Tabs.CashTab", Optional = true, Note = "onglet absent de la boutique v26 de Clément, une seule page (L-890, L-910 point 8)" },
		{ Path = "Tabs.BoostsTab", Optional = true, Note = "onglet absent de la boutique v26 de Clément, une seule page (L-890, L-910 point 8)" },
		{ Path = "List", Class = "ScrollingFrame" },
	}
	for _, section in { "GamepassesSection", "BoostsSection", "CashSection" } do
		table.insert(elements, { Path = `{section}.Grid`, Class = "GuiObject" })
		table.insert(elements, { Path = `{section}.Grid.Template`, Template = true })
		table.insert(elements, { Path = `{section}.Grid.Template.Icon` })
		table.insert(elements, { Path = `{section}.Grid.Template.ItemName` })
		table.insert(elements, { Path = `{section}.Grid.Template.Price` })
		table.insert(elements, { Path = `{section}.Grid.Template.BuyButton`, Class = BUTTON })
	end
	table.insert(elements, { Path = "GamepassesSection.Grid.Template.Owned", Optional = true, Note = "un gamepass possédé n'est pas montré" })
	-- L-617 (Features.TrainingTierPicker) : « View all tiers », montré sur la seule carte Training (caché ailleurs) ; nom
	-- proposé à Clément, pas encore livré.
	table.insert(elements, { Path = "GamepassesSection.Grid.Template.TiersButton", Class = BUTTON, Optional = true, Note = "un bouton gris du code « View all tiers » sur la carte Training (L-617)" })
	-- L-583 (Features.ChanceDetailsView) : « Odds », montré sur les offres au hasard seulement (×2, ×4, ×8 Server Luck, ×3 Luck
	-- dans BoostsSection ; caché ailleurs) et sur la caisse exclusive ; nom proposé à Clément, pas encore livré.
	for _, section in { "GamepassesSection", "BoostsSection", "CashSection" } do
		table.insert(elements, { Path = `{section}.Grid.Template.ChancesButton`, Class = BUTTON, Optional = true, Note = "un bouton gris du code « Odds » sur les cartes au hasard (L-583)" })
	end
	table.insert(elements, { Path = "Crate.ChancesButton", Class = BUTTON, Optional = true, Note = "un bouton gris du code « Odds » en haut à droite de la caisse (L-583)" })
	-- L-807 (Features.SpeedPacks) : section BUY SPEED des packs de Speed, sous CashSection, même gabarit de carte ; nom proposé
	-- à Clément, pas encore livré.
	table.insert(elements, { Path = "SpeedSection", Class = "GuiObject", Optional = true, Note = "une copie de CashSection faite par le code, titre « BUY SPEED » (L-807)" })
	table.insert(elements, { Path = "SpeedSection.Grid.Template", Optional = true, Template = true, Note = "une copie de CashSection faite par le code (L-807)" })
	-- L-981 (écran v38 de Clément) : une carte par durée du bouclier de base, montrée quand il est en vente ; Duration n'est pas lue.
	table.insert(elements, { Path = "ShieldSection", Class = "GuiObject", Optional = true, Note = "les durées du bouclier de base vont dans BoostsSection (L-981)" })
	for _, key in { "BaseShield1h", "BaseShield24h", "BaseShield72h" } do
		table.insert(elements, { Path = `ShieldSection.Grid.Template_{key}`, Class = "GuiObject", Optional = true, Template = true, Note = "avec ShieldSection, cette durée n'est pas montrée (L-981)" })
		table.insert(elements, { Path = `ShieldSection.Grid.Template_{key}.BuyButton`, Class = BUTTON, Optional = true, Note = "avec sa carte, cette durée ne s'achète pas (L-981)" })
	end
	-- L-1008 (écran v38) : les deux échelles permanentes, une carte chacune au palier suivant. Les autres sections de la v38 ont aussi
	-- un Template_<Clé> par offre (facultatif : sans lui, Template avec l'icône et les textes de la Config).
	-- L-1035 : de même la Luck permanente. Chaque palier peut avoir sa carte (Template_CashTier4…, Template_LuckTier4 à LuckTier64) ;
	-- sans elle, la carte ×2 de son échelle. Cartes à GainArrow : MaxGain (« 64x ») et DisabledVeil au dernier palier, cachés.
	table.insert(elements, { Path = "DealsSection", Class = "GuiObject", Optional = true, Note = "les cartes ×N Cash, ×N Speed et ×N Luck vont dans GamepassesSection (L-1008, L-1035)" })
	for _, key in { "DoubleCash", "DoubleSpeed", "DoubleLuck" } do
		table.insert(elements, { Path = `DealsSection.Grid.Template_{key}`, Class = "GuiObject", Optional = true, Template = true, Note = "avec DealsSection, cette échelle va dans GamepassesSection (L-1008, L-1035)" })
	end
	table.insert(elements, { Path = "Featured", Class = "GuiObject", Optional = true, Note = "pas de pack de départ dans la v2" })
	table.insert(elements, { Path = "Featured.BuyButton", Class = BUTTON, Optional = true, Note = "le pack de départ ne s'achète pas" })
	table.insert(elements, { Path = "Featured.Timer", Optional = true, Note = "le temps restant du pack de départ n'est pas écrit" })
	table.insert(elements, { Path = "Crate", Class = "GuiObject", Optional = true, Note = "pas de caisse exclusive dans la v2" })
	for index = 1, 3 do
		table.insert(elements, { Path = `Crate.BuyRow.BuyButton{index}`, Class = BUTTON, Optional = true, Note = "ce lot de caisses ne s'achète pas" })
	end
	for index = 1, 6 do
		-- L-985 : Odd_6 n'existe plus dans l'écran à 5 cases (v33), lu avec Features.ExclusiveCrateFive ; à retirer d'ici quand
		-- l'ancien écran aura disparu. Un nombre de cases différent du nombre d'objets : caisse pas vendue (RobuxShopController).
		local note = if index == 6
			then "normal avec l'écran à 5 cases (L-985, ExclusiveCrateFive) ; avec la caisse à 6 objets, la caisse n'est pas vendue"
			else "la chance de cette case n'est pas écrite"
		table.insert(elements, { Path = `Crate.Odd_{index}.Chance`, Optional = true, Note = note })
	end
	table.insert(UI.Screens, {
		Name = "UI_RobuxShop_v2",
		Class = "ScreenGui",
		Elements = elements,
	})
end


-- Animations des boutiques (vague 63, a209, L-204 points 1 à 3), tout est facultatif. Caisse exclusive de
-- UI_RobuxShop_v2 (Controllers/UI/CrateLoop, boucle de 4 s ; L-203 pour les noms) ; lueur d'un achat Robux
-- (Controllers/UI/PurchaseGlow, UI_PurchaseGlow construit par Clément) ; solde de diamants de UI_DiamondShop
-- (Controllers/UI/DiamondBalance). Un élément absent n'est simplement pas animé. Star et RarityGlow (plusieurs du même
-- nom dans Odds, voulu) ne sont pas listés : le ContractChecker en ferait des problèmes.
-- fusion57 : UI_RobuxShop_v2 est déjà déclaré par a208 (plus haut) ; ses éléments d'animation s'y ajoutent.
for _, screenDef in UI.Screens do
	if screenDef.Name == "UI_RobuxShop_v2" then
		for _, element in {
			{ Path = "Crate.Backdrop.Rays", Optional = true, Note = "les rayons de la caisse ne tournent pas" },
			{ Path = "Crate.Backdrop.Rays.Fade", Class = "UIGradient", Optional = true, Note = "le bord fondu des rayons tourne avec eux" },
			{ Path = "Crate.Backdrop.Glow", Optional = true, Note = "la lueur de la caisse ne respire pas" },
			{ Path = "Crate.Backdrop.Shadow", Optional = true, Note = "l'ombre de la caisse ne suit pas son mouvement" },
			{ Path = "Crate.Odds", Optional = true, Note = "les cases de la caisse ne bougent pas" },
			{ Path = "Crate.Odds.Odd_1", Optional = true, Note = "les cases entrent dans l'ordre commun de la Cascade" },
			{ Path = "Crate.NewBadge", Optional = true, Note = "pas de badge NEW! qui saute" },
			{ Path = "Decor", Optional = true, Note = "pas de décor suspendu (caché sur téléphone)" },
			-- Vague 73 (a253, L-242 point 3, L-247) : RobuxShopController.
			-- a285 (21/11) : « Crate.Preview » (dans Crate.Icon) et non « Crate.Icon.Preview » : chaque segment se cherche
			-- dans tous les descendants, et « Icon » sous Crate désigne aussi les 6 Odds.Odd_n.Icon (doublon signalé).
			{ Path = "Crate.Preview", Class = "ViewportFrame", Optional = true, Note = "pas de caisse 3D (l'image d'Icon reste)" },
			{ Path = "Featured.OldPrice", Optional = true, Note = "pas d'ancien prix du pack de départ" },
			{ Path = "Featured.DiscountTag.DiscountLabel", Optional = true, Note = "pas d'étiquette de remise du pack de départ" },
		} :: { Element } do
			table.insert(screenDef.Elements, element)
		end
	end
end
table.insert(UI.Screens, {
	Name = "UI_PurchaseGlow",
	Class = "ScreenGui",
	Optional = true,
	Elements = {
		{ Path = "RainbowBorder", Class = "GuiObject", Optional = true, Note = "pas de lueur arc-en-ciel pendant un achat Robux" },
	} :: { Element },
})
table.insert(UI.Screens, {
	Name = "UI_DiamondShop",
	Class = "ScreenGui",
	Optional = true,
	Elements = {
		{ Path = "Balance.Amount", Class = "TextLabel", Optional = true, Note = "le solde de diamants n'est pas écrit" },
		{ Path = "Balance.Spent", Class = "TextLabel", Optional = true, Note = "le solde décompte sans « -X » à côté" },
	} :: { Element },
})
-- Vague 64 (a212, Config/UiMotion.HudAway et Appear.Blocks) : rien de nouveau à livrer, tout est facultatif.
--   - UI_Hotbar.Bar (déjà au contrat) descend sous le bord du bas par sa Position tant qu'une boutique d'achat est
--     ouverte, puis revient exactement à la Position de Clément. Un autre écran plein peut faire de même s'il porte
--     l'attribut HudAway = true (booléen, sur le ScreenGui).
--   - Dans un écran qui s'ouvre, les éléments Appear = Pop ou Stamp posés dans un cadre animé (titre, onglets, lignes,
--     objet, bouton) entrent l'un après l'autre, de haut en bas puis de gauche à droite : un bloc = un élément à part.

-- Vague 64 (a213) : modèle facultatif du « +X » du tapis qui vole jusqu'au nombre Speed (GainController,
-- Config/Hud.TrainGainFly ; nom proposé à Clément). Absent : une copie de BB_Gain.Row dans un cadre fait par le code.
-- Entrée à part, facultative, comme le bouton d'UI_Admin : la liste d'UI_HUD ne change pas (SkillTreeButton reste le dernier).
table.insert(UI.Screens, {
	Name = "UI_HUD",
	Class = "ScreenGui",
	Optional = true,
	Elements = {
		{ Path = "TrainGainFly.Template", Class = "GuiObject", Optional = true, Note = "le gain du tapis vole dans une copie de BB_Gain.Row" },
		{ Path = "TrainGainFly.Template.Amount", Class = "TextLabel", Optional = true, Note = "le « +X Speed/s » qui vole n'a pas de texte" },
	} :: { Element },
})

-- Bulles ×N du tapis (vague 64, a214 ; noms proposés à Clément, pas encore livré) : facultatif. BubbleController en pose
-- une copie autour du joueur sur son tapis ; Button reçoit le clic (son UIScale PopScale est animé, créé s'il manque),
-- MultiplierLabel reçoit « ×N », Shine n'est visible qu'à partir de Config/Bubbles.Client.ShineFrom. Absent ou sans
-- Button : bulle de repli construite par le code.
table.insert(UI.Billboards, {
	Name = "BB_TrainBubble",
	Class = "BillboardGui",
	Optional = true,
	Elements = {
		{ Path = "Button", Class = BUTTON },
		{ Path = "MultiplierLabel", Class = "TextLabel", Optional = true, Note = "la bulle n'affiche pas son « ×N »" },
		{ Path = "Shine", Class = "GuiObject", Optional = true, Note = "les grosses valeurs n'ont pas d'éclat à elles" },
	} :: { Element },
})

-- Vague 66 (a222, L-210 points 6 et 9 ; Config/UiMotion.ScrollReveal et HoverFit) : rien de nouveau à livrer.
--   - Dans une liste qui défile (ScrollingFrame) d'une boutique, de l'index, d'UI_Displayed, d'UI_Inventory ou
--     d'UI_Rewards, les cartes hors de la zone visible entrent quand elles y arrivent en défilant (une fois chacune par
--     ouverture). Un autre écran fait de même s'il porte l'attribut ScrollReveal = true (booléen, sur le ScreenGui) ;
--     false le coupe. Une carte = un enfant de la liste ; une section plus haute que la moitié de la liste (zone de
--     l'index) fait entrer ses propres enfants un par un.
--   - Un bouton dans une carte de liste grossit (survol, rebond, réussite) au plus jusqu'au bord de sa carte (le
--     premier parent qui dessine un cadre : fond, UIStroke ou image).

-- Vague 70 (a230, L-189 points 2 et 6) : bonus de BottomRow (HudMenuController, Config/Hud.BottomRow), tout facultatif.
-- NightCountdown lit aussi ses attributs PhonePosition et PhoneAnchorPoint sur téléphone (pas des éléments).
-- L-1005 (UI/HudDevice) : BottomLeft et DropButton les lisent aussi, sur téléphone et tablette. PhonePosition sur BottomLeft
-- dit que la pose du 22/12 est faite : sans lui, le HUD reste comme avant, sur tous les appareils. Le code trouve encore, sans
-- les exiger : CashRow.Income, NightCountdown.Band et MoonIcon, et les UISizeConstraint et UIListLayout de UI_Hotbar.Bar.
-- Entrée à part, facultative, comme TrainGainFly : la liste d'UI_HUD ne change pas.
do
	local elements: { Element } = {}
	for _, pill in { "FriendBoost", "VipBoost", "CashBoost", "TrainingBoost" } do
		table.insert(elements, { Path = pill, Class = "GuiObject", Optional = true, Note = "ce bonus n'est pas montré dans BottomRow" })
		table.insert(elements, { Path = `{pill}.Amount`, Class = "TextLabel", Optional = true, Note = "la valeur du bonus n'est pas écrite" })
	end
	table.insert(elements, { Path = "CashBoost.Timer", Class = "TextLabel", Optional = true, Note = "le temps restant du boost ×2 argent n'est pas écrit (nom proposé à Clément)" })
	table.insert(UI.Screens, { Name = "UI_HUD", Class = "ScreenGui", Optional = true, Elements = elements })
end

-- Vague 70 (a230, L-189) : revenu de l'objet tenu en main (HeldIncomeController, Config/Hud.HeldIncome). Facultatif :
-- absent, un billboard de repli aux mêmes noms.
table.insert(UI.Billboards, {
	Name = "BB_HeldIncome",
	Class = "BillboardGui",
	Optional = true,
	Elements = {
		{ Path = "Income", Class = "TextLabel" },
	} :: { Element },
})

-- Vague 73 (a256, L-242 points 5 et 6) : écrans de Clément du 2026-11-17, facultatifs.
-- UI_TutorialFocus (TutorialController, Config/Tutorial.Focus) : Focus posé sur le bouton à cliquer, Pointer montré
-- quand le joueur hésite. UI_HelpInvite (HelpInviteController, Config/HelpInvite) : conseil après une capture.
table.insert(UI.Screens, {
	Name = "UI_TutorialFocus",
	Class = "ScreenGui",
	Optional = true,
	Elements = {
		{ Path = "Focus", Class = "GuiObject", Optional = true, Note = "le bouton à cliquer du tuto n'est pas mis en avant" },
		{ Path = "Focus.Pointer", Class = "GuiObject", Optional = true, Note = "pas de flèche quand le joueur hésite" },
		-- L-603 (Features.TutorialV2) : le voile (UIStroke épais, environ 40 % dans l'écran du chef UI du 30/11), allumé
		-- autour du bouton ou de la cible du monde ; lu depuis la vague 75, ajouté au contrat ici.
		{ Path = "Focus.Veil", Class = "UIStroke", Optional = true, Note = "pas de voile autour de la cible du tuto" },
	} :: { Element },
})
table.insert(UI.Screens, {
	Name = "UI_HelpInvite",
	Class = "ScreenGui",
	Optional = true,
	Elements = {
		{ Path = "Card.Message", Class = "TextLabel", Optional = true, Note = "le conseil garde le texte posé par Clément" },
		{ Path = "Card.InviteButton", Class = BUTTON, Optional = true, Note = "pas d'invitation depuis le conseil" },
		{ Path = "Card.CloseButton", Class = BUTTON, Optional = true, Note = "le conseil s'éteint seul (HelpInvite.Duration)" },
		-- L-977 point 7 (Clément 24/12) : offre du palier Speed suivant (Features.SpeedOfferNextTier). SpeedOffer remplace Icon et
		-- Message le temps de l'offre ; le code écrit OfferIcon, OfferLine et Amount, jamais OfferTitle.
		{ Path = "Card.Icon", Class = "ImageLabel", Optional = true },
		{ Path = "Card.SpeedButton", Class = BUTTON, Optional = true, Note = "l'offre de Speed ouvre la boutique Robux" },
		{ Path = "Card.SpeedButton.Price", Class = "GuiObject", Optional = true, Note = "prix de l'offre pas affiché" },
		{ Path = "Card.SpeedButton.Price.Amount", Class = "TextLabel", Optional = true, Note = "prix de l'offre pas affiché" },
		{ Path = "Card.SpeedOffer", Class = "Frame", Optional = true, Note = "l'offre s'écrit dans Message" },
		{ Path = "Card.SpeedOffer.OfferIcon", Class = "ImageLabel", Optional = true, Note = "pas d'icône du palier" },
		{ Path = "Card.SpeedOffer.OfferTitle", Class = "TextLabel", Optional = true, Note = "texte de Clément, le code ne l'écrit pas" },
		{ Path = "Card.SpeedOffer.OfferLine", Class = "TextLabel", Optional = true, Note = "le palier de l'offre n'est pas écrit" },
	} :: { Element },
})
-- Vague 73 (a255, L-241 point 4, L-248 ; décision de Cantin du 18/11) : l'inventaire est la réserve d'UI_Displayed, sous
-- les objets exposés (DisplayedController). Noms de Clément, tous facultatifs.
for _, screenDef in UI.Screens do
	if screenDef.Name == "UI_Hotbar" then
		table.insert(screenDef.Elements, { Path = "Bar.InventoryButton", Class = BUTTON, Optional = true, Note = "l'écran des objets exposés et de l'inventaire ne s'ouvre que par le HUD" })
		table.insert(screenDef.Elements, { Path = "Bar.InventoryButton.InventoryAlert", Class = "GuiObject", Optional = true, Note = "pas de pastille pour un objet entré dans l'inventaire" })
	elseif screenDef.Name == "UI_Displayed" then
		table.insert(screenDef.Elements, { Path = "Reserve.ReserveEmpty", Class = "GuiObject", Optional = true, Note = "inventaire vide : rien ne le dit" })
	end
end
-- a314 (L-292, L-271 ; maquette de Clément, tools/clement/ui_displayed_v2.luau) : vendre un objet depuis sa ligne, avec
-- une confirmation YES / NO (DisplayedController ; prix du serveur, PawnShopService). Tous facultatifs. SellButton est
-- rangé dans Template.Buttons chez Clément (les noms sont cherchés parmi les descendants).
for _, screenDef in UI.Screens do
	if screenDef.Name == "UI_Displayed" then
		local function add(path: string, class: string?, note: string)
			table.insert(screenDef.Elements, { Path = path, Class = class, Optional = true, Note = note })
		end
		add("List.Template.SellButton", BUTTON, "un objet ne se vend pas depuis le panneau")
		add("List.Template.SellButton.SellLabel", "TextLabel", "le bouton de vente garde le texte de Clément")
		add("Confirm", "GuiObject", "un objet ne se vend pas depuis le panneau (pas de confirmation)")
		add("Confirm.Header.Title", "TextLabel", "texte de Clément, le code ne l'écrit pas")
		add("Confirm.ItemIcon", "ImageLabel", "pas d'icône dans la confirmation de vente")
		add("Confirm.ItemRarity", "TextLabel", "la rareté n'est pas écrite dans la confirmation de vente")
		add("Confirm.ItemName", "TextLabel", "le nom n'est pas écrit dans la confirmation de vente")
		add("Confirm.SellPrice", "TextLabel", "le prix de vente n'est pas écrit dans la confirmation")
		add("Confirm.YesButton", BUTTON, "la confirmation de vente ne vend pas")
		add("Confirm.YesButton.YesLabel", "TextLabel", "YES garde le texte de Clément")
		add("Confirm.NoButton", BUTTON, "la confirmation ne se ferme que par la croix")
		add("Confirm.NoButton.NoLabel", "TextLabel", "NO garde le texte de Clément")
		break
	end
end
-- Vague 73 (a254, L-240 point 3) : annonces à tout le serveur (AnnounceController, Config/Announce). Facultatif :
-- absent, chaque annonce part en Notify (sans balises). Le code touche Enabled de l'écran, le texte de Message et de
-- Detail et l'image d'Icon ; Banner entre par son Appear (Pop) de Clément.
table.insert(UI.Screens, {
	Name = "UI_Announce",
	Class = "ScreenGui",
	Optional = true,
	Elements = {
		{ Path = "Banner", Class = "GuiObject" },
		{ Path = "Banner.Icon", Class = "ImageLabel", Optional = true, Note = "pas d'icône dans l'annonce" },
		{ Path = "Banner.Message", Class = "TextLabel" },
		{ Path = "Banner.Detail", Class = "TextLabel", Optional = true, Note = "pas de petite ligne sous le message" },
		-- a543 (L-495) : carte d'une annonce venue d'un autre serveur (AnnounceController.PushBig).
		{ Path = "BigAnnounce", Class = "GuiObject", Optional = true, Note = "annonce entre serveurs dans Banner" },
		{ Path = "BigAnnounce.RarityBack", Class = "ImageLabel", Optional = true, Note = "fond de la grande annonce sans couleur de rareté (L-1008)" },
		-- L-1013 (Clément 23/12 ; Features.BoxAnnounceCard) : carte des annonces de colis Légendaire, Mythique et Secret. Le code
		-- écrit Message, Detail, Image de Fond et d'Icon, Enabled de Gold ; un élément absent : Banner, comme avant.
		{ Path = "BoxCard", Class = "GuiObject", Optional = true, Note = "annonce des caisses rares dans Banner (L-1013)" },
		{ Path = "BoxCard.Fond", Class = "ImageLabel", Optional = true, Note = "annonce des caisses rares dans Banner (L-1013)" },
		{ Path = "BoxCard.Icon", Class = "ImageLabel", Optional = true, Note = "annonce des caisses rares dans Banner (L-1013)" },
		{ Path = "BoxCard.Message", Class = "TextLabel", Optional = true, Note = "annonce des caisses rares dans Banner (L-1013)" },
		{ Path = "BoxCard.Detail", Class = "TextLabel", Optional = true, Note = "annonce des caisses rares dans Banner (L-1013)" },
		{ Path = "BoxCard.Detail.Gold", Class = "UIGradient", Optional = true, Note = "annonce des caisses rares dans Banner (L-1013)" },
	} :: { Element },
})
-- Nouvelle ouverture du colis (vague 73, a251 ; Clément, L-236 et L-246 ; Config/Unbox.New ; Controllers/Reveal/Unbox).
-- Tout est facultatif.
--   UI_Unbox.EdgeGlow : le fondu des bords de l'écran chez l'ouvreur (ImageLabel plein écran, ImageTransparency 1 au
--   repos) ; le code allume l'écran pendant l'ouverture, règle ImageColor3 (couleur de la rareté) et ImageTransparency.
--   BB_UnboxOdds : au-dessus du colis, puis des silhouettes. Odds = la cote « 1 IN 37 » ; Rarity = le nom de la rareté
--   montrée, à sa couleur ; Upgrade (« UPGRADE! ») montré le temps d'une amélioration. Absent : un billboard du code.
--   BB_UnboxWord : retiré en vague 74 (a257, L-253, L-254 : plus de mot au-dessus des coups ; UI.Retired).
--   BB_UnboxMark : au-dessus de la tête de l'ouvreur pendant l'inspection à la loupe ; Mark = « ? » puis « ! ».
table.insert(UI.Screens, {
	Name = "UI_Unbox",
	Class = "ScreenGui",
	Optional = true,
	Elements = {
		{ Path = "EdgeGlow", Class = "ImageLabel", Optional = true, Note = "pas de fondu des bords pendant l'ouverture du colis, L-246" },
		-- L-768 (VFX-005, essai 4 ; Features.UnboxCamera, Reveal/UnboxCinema) : flash plein écran teinté (le code règle
		-- BackgroundColor3 et BackgroundTransparency) et barres noires du haut et du bas (le code règle leur épaisseur, leur
		-- roulis et Visible). Active = false conseillé. Absents : dessinés par le code (Frames) juste au-dessus de UI_Unbox.
		{ Path = "Flash", Class = "GuiObject", Optional = true, Note = "flash d'écran de l'ouverture dessiné par le code, L-768" },
		{ Path = "BarTop", Class = "GuiObject", Optional = true, Note = "barre noire du haut dessinée par le code, L-768" },
		{ Path = "BarBottom", Class = "GuiObject", Optional = true, Note = "barre noire du bas dessinée par le code, L-768" },
	} :: { Element },
})
table.insert(UI.Billboards, {
	Name = "BB_UnboxOdds",
	Class = "BillboardGui",
	Optional = true,
	Elements = {
		{ Path = "Odds", Class = "TextLabel" },
		{ Path = "Rarity", Class = "TextLabel", Optional = true, Note = "le nom de la rareté n'est pas écrit sous la cote" },
		{ Path = "Upgrade", Class = "GuiObject", Optional = true, Note = "« UPGRADE! » n'est pas montré" },
		-- L-567 (Features.UnboxCounterV2) : le trèfle collé au début du compteur « ×N LUCK » (Halo et Rays compris).
		{ Path = "Odds.LuckIcon", Class = "GuiObject", Optional = true, Note = "pas de trèfle devant le compteur de luck (L-567)" },
		-- Cantin 09/12 (Features.UnboxRollOdds ; Config/Unbox.RollOdds) : « 1 IN N » de chaque objet du défilement d'objets
		-- (le code écrit Text et Visible ; caché hors du défilement). Absent : un texte V0 construit par le code.
		{ Path = "RollOdds", Class = "TextLabel", Optional = true, Note = "le « 1 IN N » du défilement est un texte V0 du code" },
	} :: { Element },
})
-- L-567 point 1 (Features.RarityVeil ; Controllers/Reveal/RarityVeil) : voile de rareté à l'éclatement du colis, chez
-- l'ouvreur. Veil : ImageLabel plein écran (ImageTransparency 1 au repos) dont le code règle ImageColor3 et
-- ImageTransparency ; l'écran est allumé le temps du voile. Attribut facultatif VeilFrom de l'écran (nom d'une rareté) :
-- le voile joue à partir de celle-ci (sinon Config/Unbox.New.RarityVeil.From). Facultatif : absent, aucun voile.
table.insert(UI.Screens, {
	Name = "UI_RarityVeil",
	Class = "ScreenGui",
	Optional = true,
	Elements = {
		{ Path = "Veil", Class = "ImageLabel" },
	} :: { Element },
})
table.insert(UI.Billboards, {
	Name = "BB_UnboxMark",
	Class = "BillboardGui",
	Optional = true,
	Elements = {
		{ Path = "Mark", Class = "TextLabel" },
	} :: { Element },
})

-- Vague 80 (a266) : quêtes quotidiennes (DEV-132, UI-130 ; QuestController, Config/Quests) et roue de la fortune (DEV-141 ;
-- WheelController, Config/Wheel). Tout est facultatif : écran ou élément absent, rien ne s'affiche, aucune erreur.
-- UI_Quests (noms proposés à Clément, version grise d'abord) : une ligne par quête du jour, clonée depuis List.Template
-- (nommée Quest_<place>). Le code touche Enabled de l'écran, les textes, Visible des lignes, de ClaimButton et de
-- Claimed, la taille X (Scale) de Bar.Fill et l'image d'Icon (Decal ICON_QUEST_<Id> livré par Clément, sinon celle du
-- Template).
table.insert(UI.Screens, {
	Name = "UI_Quests",
	Class = "ScreenGui",
	Optional = true,
	Elements = {
		{ Path = "CloseButton", Class = BUTTON },
		{ Path = "List" },
		{ Path = "List.Template", Template = true },
		{ Path = "List.Template.QuestName", Class = "TextLabel" },
		{ Path = "List.Template.ProgressLabel", Class = "TextLabel", Optional = true, Note = "la progression « 2/3 » n'est pas écrite" },
		{ Path = "List.Template.Bar", Optional = true, Note = "pas de barre de progression" },
		{ Path = "List.Template.Bar.Fill", Optional = true, Note = "pas de barre de progression" },
		{ Path = "List.Template.RewardLabel", Class = "TextLabel", Optional = true, Note = "la récompense n'est pas écrite" },
		{ Path = "List.Template.Icon", Class = "ImageLabel", Optional = true, Note = "pas d'icône de quête" },
		{ Path = "List.Template.ClaimButton", Class = BUTTON },
		{ Path = "List.Template.ClaimButton.ClaimLabel", Class = "TextLabel", Optional = true, Note = "texte de ClaimButton laissé tel quel" },
		{ Path = "List.Template.Claimed", Optional = true, Note = "rien ne montre une quête réclamée, sauf ClaimLabel « DONE »" },
		{ Path = "Timer", Class = "TextLabel", Optional = true, Note = "le temps avant les nouvelles quêtes n'est pas écrit" },
	} :: { Element },
})
-- UI_Wheel (L-165 (d), version grise et habillée de Clément du 2026-11-14 ; WheelController) : Wheel tourne (sa Rotation),
-- Pointer et Rim restent fixes. Segment_01 à Segment_08 dans l'ordre de Config/Wheel.Sectors : Amount reçoit le texte du
-- lot, Icon l'image du Decal ICON_<Sectors[n].Icon> s'il est livré. Chance (pourcentage), BuySpinButton et PriceLabel
-- (tours en plus en Robux, « Soon » tant qu'aucun produit n'existe) : noms proposés à Clément, facultatifs.
local wheelElements = {
	{ Path = "CloseButton", Class = BUTTON },
	{ Path = "Wheel", Class = "GuiObject" },
	{ Path = "Pointer", Class = "GuiObject", Optional = true, Note = "le secteur gagnant est amené en haut de la roue" },
	{ Path = "Result", Optional = true, Note = "le lot gagné part en notification" },
	{ Path = "SpinButton", Class = BUTTON },
	{ Path = "SpinButton.SpinLabel", Optional = true, Note = "texte de SpinButton laissé tel quel" },
	{ Path = "Timer", Optional = true, Note = "le temps avant le prochain tour gratuit n'est pas écrit" },
	{ Path = "BuySpinButton", Class = BUTTON, Optional = true, Note = "pas de tour en plus en Robux (pas encore en vente)" },
	{ Path = "BuySpinButton.PriceLabel", Class = "TextLabel", Optional = true, Note = "prix du tour en plus pas écrit" },
} :: { Element }
for n = 1, 8 do
	local segment = string.format("Wheel.Segment_%02d", n)
	table.insert(wheelElements, { Path = segment, Class = "GuiObject" })
	table.insert(wheelElements, { Path = `{segment}.Amount` })
	table.insert(wheelElements, { Path = `{segment}.Icon`, Class = "ImageLabel", Optional = true, Note = "l'icône d'exemple de Clément reste" })
	table.insert(wheelElements, { Path = `{segment}.Chance`, Class = "TextLabel", Optional = true, Note = "la chance du lot n'est pas écrite" })
	table.insert(wheelElements, { Path = `{segment}.WinGlow`, Class = "GuiObject", Optional = true, Note = "la part gagnante ne clignote pas (L-350)" })
end
table.insert(UI.Screens, {
	Name = "UI_Wheel",
	Class = "ScreenGui",
	Optional = true,
	Elements = wheelElements,
})
-- Boutons du HUD (noms proposés à Clément, facultatifs ; dans LeftRail et LeftRailTouch s'il y a deux exemplaires, tous
-- branchés) : QuestsButton ouvre UI_Quests, sa pastille QuestsAlert s'allume quand une quête finie attend d'être
-- réclamée ; WheelButton ouvre UI_Wheel, WheelAlert s'allume quand le tour gratuit du jour attend. Cachés par
-- HudController quand Features.Quests ou Features.Wheel est coupé.
table.insert(UI.Screens, {
	Name = "UI_HUD",
	Class = "ScreenGui",
	Optional = true,
	Elements = {
		{ Path = "QuestsButton", Class = BUTTON, Optional = true, Note = "les quêtes ne s'ouvrent pas depuis le HUD" },
		{ Path = "QuestsButton.QuestsAlert", Optional = true, Note = "pas de pastille pour une quête finie" },
		{ Path = "WheelButton", Class = BUTTON, Optional = true, Note = "la roue ne s'ouvre que par sa zone du hub (WheelZone)" },
		{ Path = "WheelButton.WheelAlert", Optional = true, Note = "pas de pastille pour le tour gratuit" },
	} :: { Element },
})

-- Cantin 21/12 (Features.TopItems, Features.UpdateLogTab) : gros objets (TopItemsController) et mises à jour (UpdateLogController).
table.insert(UI.Screens, {
	Name = "UI_TopItems",
	Class = "ScreenGui",
	Optional = true,
	Elements = {
		{ Path = "CloseButton", Class = BUTTON },
		{ Path = "Tabs.ServerTab", Class = BUTTON },
		{ Path = "Tabs.ServerTab.Selected" },
		{ Path = "Tabs.WorldTab", Class = BUTTON },
		{ Path = "Tabs.WorldTab.Selected" },
		{ Path = "List", Class = "ScrollingFrame" },
		{ Path = "List.Template", Template = true },
		{ Path = "List.Template.RankLabel", Class = "TextLabel" },
		{ Path = "List.Template.PlayerName", Class = "TextLabel" },
		{ Path = "List.Template.ItemName", Class = "TextLabel" },
		{ Path = "List.Template.ValueLabel", Class = "TextLabel" },
		{ Path = "List.Template.WhereLabel", Class = "TextLabel", Optional = true, Note = "on ne dit pas où est l'objet" },
		{ Path = "List.Template.RarityLabel", Class = "TextLabel", Optional = true, Note = "pas de rareté" },
		{ Path = "List.Template.WeightLabel", Class = "TextLabel", Optional = true, Note = "pas de poids" },
		{ Path = "List.Template.Avatar", Class = "ImageLabel", Optional = true, Note = "pas de portrait" },
		{ Path = "List.Template.Icon", Class = "ImageLabel", Optional = true, Note = "pas d'icône d'objet" },
		{ Path = "List.Template.You", Optional = true, Note = "sa propre ligne n'est pas marquée" },
		{ Path = "EmptyLabel", Class = "TextLabel", Optional = true, Note = "liste vide sans texte" },
	} :: { Element },
})
table.insert(UI.Screens, {
	Name = "UI_UpdateLog",
	Class = "ScreenGui",
	Optional = true,
	Elements = {
		{ Path = "CloseButton", Class = BUTTON },
		{ Path = "List", Class = "ScrollingFrame" },
		{ Path = "List.Template", Template = true },
		{ Path = "List.Template.UpdateTitle", Class = "TextLabel" },
		{ Path = "List.Template.LinesLabel", Class = "TextLabel" },
		{ Path = "List.Template.NumberLabel", Class = "TextLabel", Optional = true, Note = "pas de numéro" },
		{ Path = "List.Template.Latest", Optional = true, Note = "la plus récente n'est pas marquée" },
	} :: { Element },
})
table.insert(UI.Screens, {
	Name = "UI_HUD",
	Class = "ScreenGui",
	Optional = true,
	Elements = {
		{ Path = "TopItemsButton", Class = BUTTON, Optional = true, Note = "les gros objets ne s'ouvrent pas" },
		{ Path = "UpdatesButton", Class = BUTTON, Optional = true, Note = "les mises à jour ne s'ouvrent pas depuis le HUD" },
	} :: { Element },
})
-- a317 (L-299, Clément, 2026-11-23 ; tools/clement/cash_flash_build.luau) : voile vert sur les bords de l'écran à chaque
-- plaque CollectPad_xx vidée par le joueur local (GainController, Config/CashFlash). Enabled = false au repos ; la
-- BackgroundTransparency posée de chaque bande est le voile à son plus fort. Facultatif : sans lui, pas de voile.
table.insert(UI.Screens, {
	Name = "UI_CashFlash",
	Class = "ScreenGui",
	Optional = true,
	Elements = {
		{ Path = "EdgeGlow", Class = "GuiObject", Optional = true, Note = "pas de voile à l'encaissement d'une plaque" },
		{ Path = "EdgeGlow.Top", Class = "GuiObject", Optional = true, Note = "pas de voile en haut de l'écran" },
		{ Path = "EdgeGlow.Bottom", Class = "GuiObject", Optional = true, Note = "pas de voile en bas de l'écran" },
		{ Path = "EdgeGlow.Left", Class = "GuiObject", Optional = true, Note = "pas de voile à gauche de l'écran" },
		{ Path = "EdgeGlow.Right", Class = "GuiObject", Optional = true, Note = "pas de voile à droite de l'écran" },
	} :: { Element },
})

-- Vague GC6 (a410, MAJ 7, Partie 2 section 3.4) : colonnes de mutations de l'index, noms proposés à Clément, facultatifs
-- (IndexController ; sans eux : « 2/7 » construit par le code sur la carte et la liste dans DetailIncome, en MUTATIONS).
for _, screenDef in UI.Screens do
	if screenDef.Name == "UI_Index_v3" then
		table.insert(screenDef.Elements, { Path = "List.Template.MutationRow", Optional = true, Note = "repli : « 2/7 » sur la carte en MUTATIONS" })
		table.insert(screenDef.Elements, { Path = "List.Template.MutationRow.Template", Template = true, Optional = true, Note = "repli : « 2/7 » sur la carte en MUTATIONS" })
		table.insert(screenDef.Elements, { Path = "List.Template.MutationRow.Template.MutationLabel", Class = "TextLabel", Optional = true, Note = "le nom de l'effet n'est pas écrit" })
		table.insert(screenDef.Elements, { Path = "Detail.DetailMutations", Class = "TextLabel", Optional = true, Note = "repli : les effets obtenus dans DetailIncome, en MUTATIONS" })
	end
end
-- Cabine d'essayage (a411, vague GC6, L-113 ; noms proposés à Clément, pas encore livrés) : tout est facultatif.
-- UI_FittingRoom : choix de la zone du déguisement, ouvert par l'invite de la cabine (DisguiseController). ZoneList.Template
-- (bouton caché) est copié une fois par zone (Zone_1 à Zone_6) : ZoneName reçoit « ZONE n · Thème », Locked est montré
-- tant que la zone demande une renaissance de plus (LockedLabel = « REBIRTH n »). UnlockButton (tuile FittingRoom pas
-- encore achetée) achète la compétence (remote BuySkill), UnlockButton.PriceLabel reçoit son prix. Absent : liste de
-- repli construite par le code. UI_Disguise : chrono du déguisement (Timer = « UNDERCOVER 0:42 ») ; absent : texte de
-- repli en bas de l'écran. Tile_FittingRoom : la tuile de l'arbre (mêmes calques que les autres tuiles) ; absente,
-- l'achat passe par UnlockButton ou par l'écran de repli.
table.insert(UI.Screens, {
	Name = "UI_FittingRoom",
	Class = "ScreenGui",
	Optional = true,
	Elements = {
		{ Path = "CloseButton", Class = BUTTON },
		{ Path = "ZoneList", Class = "GuiObject" },
		{ Path = "ZoneList.Template", Class = BUTTON, Template = true },
		{ Path = "ZoneList.Template.ZoneName", Class = "TextLabel" },
		{ Path = "ZoneList.Template.Locked", Class = "GuiObject", Optional = true, Note = "une zone fermée garde l'aspect d'une zone ouverte" },
		{ Path = "ZoneList.Template.Locked.LockedLabel", Class = "TextLabel", Optional = true, Note = "« REBIRTH n » n'est pas écrit" },
		{ Path = "UnlockButton", Class = BUTTON, Optional = true, Note = "la cabine ne s'achète que par la tuile de l'arbre" },
		{ Path = "UnlockButton.PriceLabel", Class = "TextLabel", Optional = true, Note = "le prix de la cabine n'est pas écrit" },
	} :: { Element },
})
table.insert(UI.Screens, {
	Name = "UI_Disguise",
	Class = "ScreenGui",
	Optional = true,
	Elements = {
		{ Path = "Timer", Class = "TextLabel" },
	} :: { Element },
})
-- Mini-jeu du verrou (Cantin 17/12, Features.LockTrapGame / …Dev ; LockTrapController, Config/LockTrap) : compteur sous les
-- annonces du haut de l'écran. Message reçoit la phrase (« You have 30 s to hit the thieves in your shop! », « Locked in!
-- Escape in 30 s », « Smash through a window to escape! », « They're escaping! », et depuis le 21/12 « Jump through a window to
-- chase them! », « Escape through the window! » avec Features.LockChase), Timer les secondes (« 30s », vide sans
-- décompte). Le code n'écrit que Enabled de l'écran et ces deux textes. Noms proposés à Clément, pas encore livrés ;
-- absent : une ligne de texte de repli (signalée, FallbackSignal « LockTrap »).
table.insert(UI.Screens, {
	Name = "UI_LockTrap",
	Class = "ScreenGui",
	Optional = true,
	Elements = {
		{ Path = "Message", Class = "TextLabel" },
		{ Path = "Timer", Class = "TextLabel", Optional = true, Note = "les secondes ne sont écrites que dans la phrase" },
		-- L-1036 (Clément 26/12) : carte à droite, à la place de Banner ; attributs lus : Message.EscapeText et EscapingText,
		-- Timer.OwnerPosition et ThiefPosition, Thieves.MaxHeads.
		{ Path = "Counter", Class = "GuiObject", Optional = true, Note = "le chrono du verrou reste en haut de l'écran (L-1036)" },
		{ Path = "Counter.Red", Class = "GuiObject", Optional = true },
		{ Path = "Counter.Green", Class = "GuiObject", Optional = true },
		{ Path = "Counter.LockIcon", Class = "GuiObject", Optional = true },
		{ Path = "Counter.Thieves", Class = "GuiObject", Optional = true },
		{ Path = "Counter.Thieves.Template", Class = "GuiObject", Optional = true },
	} :: { Element },
})
-- La tuile va dans l'entrée UI_SkillTree qui existe (a312 : une seule entrée par écran).
for _, screenDef in UI.Screens do
	if screenDef.Name == "UI_SkillTree" then
		table.insert(screenDef.Elements, { Path = "Tree.Tile_FittingRoom", Class = BUTTON, Optional = true, Note = "la cabine d'essayage s'achète par l'écran de la cabine" })
		-- a481 (Cantin, 25/11) : tuiles des nœuds hors ligne (Config/SkillTree OfflineTime1 et OfflineTime2, +30 min chacun),
		-- mêmes calques que les autres tuiles ; noms proposés à Clément, pas encore livrés : facultatives.
		for _, tile in { "Tile_OfflineTime1", "Tile_OfflineTime2" } do
			table.insert(screenDef.Elements, { Path = `Tree.{tile}`, Class = BUTTON, Optional = true, Note = "ce nœud hors ligne ne s'achète pas" })
		end
	end
end
-- a431 (L-332, Cantin, 24/11) : phrase de la compétence choisie (Description de Config/SkillTree), sous Header ; nom
-- proposé à Clément, pas encore livré : facultatif.
for _, screenDef in UI.Screens do
	if screenDef.Name == "UI_SkillTree" then
		table.insert(screenDef.Elements, { Path = "InfoPanel.NodeDesc", Class = "TextLabel", Optional = true, Note = "la phrase de la compétence n'est pas écrite" })
	end
end
-- Cantin (09/12, Features.SkillTreeReadable) : HelpLabel (« Drag to move, scroll to zoom »), écrit selon le mode d'entrée
-- (souris, tactile, manette) ; et lignes du détail de la compétence choisie, noms proposés à Clément, pas encore livrés :
-- InfoPanel.Breakdown, une ligne par valeur (BaseRow « Base », BonusRow « Upgrade bonus », TotalRow « Total », NextRow
-- « Next level », cachée au maximum), chacune avec Label (le mot) et Value (la valeur), écrits par SkillTreeController.
-- Absentes : Base et Upgrade bonus dans NodeStat, Total et le niveau suivant dans NodeEffect. Facultatifs.
for _, screenDef in UI.Screens do
	if screenDef.Name == "UI_SkillTree" then
		table.insert(screenDef.Elements, { Path = "HelpLabel", Class = "TextLabel", Optional = true, Note = "l'aide de déplacement n'est pas adaptée à la souris, au tactile ni à la manette" })
		table.insert(screenDef.Elements, { Path = "InfoPanel.Breakdown", Optional = true, Note = "Base, Upgrade bonus, Total et le niveau suivant sont écrits dans NodeStat et NodeEffect" })
		for _, row in { "BaseRow", "BonusRow", "TotalRow", "NextRow" } do
			table.insert(screenDef.Elements, { Path = `InfoPanel.Breakdown.{row}`, Optional = true, Note = "cette ligne du détail n'est pas montrée" })
			table.insert(screenDef.Elements, { Path = `InfoPanel.Breakdown.{row}.Label`, Class = "TextLabel", Optional = true, Note = "le mot de la ligne n'est pas écrit" })
			table.insert(screenDef.Elements, { Path = `InfoPanel.Breakdown.{row}.Value`, Class = "TextLabel", Optional = true, Note = "la valeur de la ligne n'est pas écrite" })
		end
	end
end
-- a476 (L-374, 25/11) : tuile de la compétence BoxLuck (Config/SkillTree, chance des colis ouverts), mêmes calques que les
-- autres tuiles ; nom proposé à Clément, pas encore livré : facultatif (absente, la compétence ne s'achète pas).
for _, screenDef in UI.Screens do
	if screenDef.Name == "UI_SkillTree" then
		table.insert(screenDef.Elements, { Path = "Tree.Tile_BoxLuck", Class = BUTTON, Optional = true, Note = "la compétence Box Luck ne s'achète pas" })
		-- Cantin 09/12 (Features.DoorBreaker) : tuile Door Breaker, en face de Tile_Glass (Reinforced Door) ; pas encore livrée.
		table.insert(screenDef.Elements, { Path = "Tree.Tile_DoorBreaker", Class = BUTTON, Optional = true, Note = "la compétence Door Breaker ne s'achète pas" })
	end
end
-- a508 (L-474 point 1) : dégradé gris d'un bouton de récompense réclamée (Features.RewardsClaimedGrey), posé caché
-- (Enabled = false) par le chef UI n'importe où dans le bouton, par exemple Face.ClaimedGradient ; pas encore livré :
-- facultatif (absent, le bouton garde son dégradé).
for _, screenDef in UI.Screens do
	if screenDef.Name == "UI_Rewards" then
		table.insert(screenDef.Elements, { Path = "DailyPage.DailyClaimButton.ClaimedGradient", Class = "UIGradient", Optional = true, Note = "le jour réclamé garde le dégradé du bouton" })
		table.insert(screenDef.Elements, { Path = "WeeklyChest.WeeklyClaimButton.ClaimedGradient", Class = "UIGradient", Optional = true, Note = "le coffre réclamé garde le dégradé du bouton" })
	end
end
-- a508 (L-475 point 1, Clément 26/11) : UI_Index et UI_Index_v2 ne sont plus lus (IndexController : UI_Index_v3 seul) ;
-- encore livrés, une note (rangés par le chef UI dans ServerStorage/_OLD_UI).
for index = #UI.Screens, 1, -1 do
	local name = UI.Screens[index].Name
	if name == "UI_Index" or name == "UI_Index_v2" then
		table.remove(UI.Screens, index)
	end
end
-- L-910 point 8 (Features.IndexF2R, 15/12) : UI_Index redevient lu : c'est l'Index validé de Clément (UI_Index_F2R renommé).
-- Facultatif tant que le renommage n'est pas fait ; présent, ses éléments sont vérifiés.
-- L-917 (Index v18c, proposition de Clément, note docs/claude/notes/2026-12-15_index_v18c_pour_ironix.md, section 4) :
-- toutes les zones dans List (une copie de List.ZoneSection par zone, faite par le code ; Find.path trouve le modèle en
-- premier, premier enfant de List) ; ZonePanel.* devient ZoneSection.ZoneHeader.* ; Cards est un Frame par zone ; plus
-- de Zone2Tab.
-- L-930 (Index v19, 16/12) : ZonePanel (frère d'ItemPanel dans Body) reçoit le prix de zone (ZonePrizeLabel, PrizeIcon.Icon,
-- ZonePrizeName, ClaimButton), un seul bloc pour tout l'écran ; ZoneHeader = ZoneIcon, ZoneName, ZoneCount (racine) : plus
-- de ZoneBar.* ni de ClaimButton dans l'en-tête ; ItemPanel sans Rarity ni ClaimedLabel. L-931 point 2 : ZoneIcon.Icon =
-- UI_Icon_Zone<n> (Decals d'Assets/Icons, posés par Clément).
table.insert(UI.Screens, {
	Name = "UI_Index",
	Class = "ScreenGui",
	Optional = true,
	Elements = {
		{ Path = "CloseButton", Class = BUTTON },
		{ Path = "Tabs.WorldTab", Class = BUTTON },
		{ Path = "List", Class = "ScrollingFrame" },
		{ Path = "List.ZoneSection" },
		{ Path = "Cards", Class = "Frame" },
		{ Path = "Cards.Template", Class = BUTTON },
		{ Path = "Cards.Template.Icon" },
		{ Path = "Cards.Template.ItemName" },
		{ Path = "Cards.Template.Rarity" },
		{ Path = "ItemPanel" },
		{ Path = "ItemPanel.BigIcon.Icon" },
		{ Path = "ItemPanel.ItemName" },
		{ Path = "ItemPanel.EarnsValue" },
		{ Path = "ZonePanel.ClaimButton", Class = BUTTON },
		{ Path = "ZonePanel.ClaimButton.Label" },
		{ Path = "ZonePanel.ZonePrizeName" },
		{ Path = "UnlockedBar.Counter" },
		{ Path = "Cards.Template.Silhouette", Optional = true },
		{ Path = "Cards.Template.Selected", Optional = true },
		{ Path = "Tabs.LimitedTab", Optional = true },
		{ Path = "Tabs.WorldTab.Alert", Optional = true },
		{ Path = "Tabs.MutationsTab", Optional = true },
		{ Path = "ZoneHeader.ZoneName", Optional = true },
		{ Path = "ZoneHeader.ZoneIcon.Icon", Optional = true },
		{ Path = "ZoneHeader.ZoneIcon.Silhouette", Optional = true },
		{ Path = "ZoneHeader.ZoneCount", Optional = true },
		{ Path = "ZonePanel.PrizeIcon.Icon", Optional = true },
		{ Path = "ZonePanel.ZonePrizeLabel", Optional = true },
		{ Path = "ZonePanel.ClaimButton.Dim", Optional = true },
		{ Path = "ZonePanel.ClaimButton.PrizeLock", Optional = true },
		{ Path = "ItemPanel.EarnsLabel", Optional = true },
		{ Path = "ItemPanel.NotFoundLabel", Optional = true },
		{ Path = "ItemPanel.DetailMutations", Optional = true },
		{ Path = "UnlockedBar.Fill", Optional = true },
		{ Path = "ClaimAllButton", Optional = true },
		{ Path = "ClaimAllButton.Label", Optional = true },
		{ Path = "ScrollTrack.ScrollThumb", Optional = true },
	},
})
UI.Retired.Screens["UI_Index_v2"] = "ancien index v2, plus lu : UI_Index_v3 seul (a508, L-475)"
-- a521 (L-405, 28/11) : carte ITEM SECURED. Card.Weight (poids de l'objet, toujours) ; le reste est lu par
-- Controllers/Escape/SecuredCard (Features.SecuredCardV2). Livrés par le chef UI (25 et 26/11), tous facultatifs.
for _, screenDef in UI.Screens do
	if screenDef.Name == "UI_Escape" then
		table.insert(screenDef.Elements, { Path = "Card.Weight", Class = "TextLabel", Optional = true, Note = "le poids de l'objet n'est pas écrit" })
		table.insert(screenDef.Elements, { Path = "Card.Preview", Class = "ViewportFrame", Optional = true, Note = "pas d'objet en 3D (ItemIcon reste)" })
		table.insert(screenDef.Elements, { Path = "Card.Rays", Class = "ImageLabel", Optional = true, Note = "pas de sunburst" })
		table.insert(screenDef.Elements, { Path = "Card.RaysBack", Class = "ImageLabel", Optional = true, Note = "pas de 2e sunburst (Légendaire et plus)" })
		table.insert(screenDef.Elements, { Path = "Card.Burst", Class = "ImageLabel", Optional = true, Note = "pas d'éclat à l'arrivée (Légendaire et plus)" })
		table.insert(screenDef.Elements, { Path = "Card.TierScale", Class = "UIScale", Optional = true, Note = "la carte ne grandit pas au grand palier" })
		table.insert(screenDef.Elements, { Path = "Card.RarityTag", Class = "TextLabel", Optional = true, Note = "pas de « MYTHIC! » ni de « LUCKY! »" })
		table.insert(screenDef.Elements, { Path = "SecuredFx.Rain.Template", Class = "ImageLabel", Optional = true, Template = true, Note = "pas de pluie d'étoiles au grand palier" })
	end
end

-- a517 (demande de Cantin, 27/11 ; Shared/BoxZoneTag) : étiquette « ZONE N » d'un colis d'une zone plus haute que l'endroit
-- (ou, colis offert, que la meilleure zone du joueur). ZoneTag : un TextLabel, ou un GuiObject qui contient un TextLabel
-- Label ; le code écrit « ZONE 3 » et le montre, ou le cache. Nom proposé à Clément, pas encore livré : facultatif (absent :
-- une pastille du code au-dessus du billboard).
for _, billboard in UI.Billboards do
	if billboard.Name == "BB_Box" or billboard.Name == "BB_UnboxOdds" then
		table.insert(billboard.Elements, { Path = "ZoneTag", Class = "GuiObject", Optional = true, Note = "« ZONE N » écrit par le repli du code (a517)" })
	end
end

-- a523 (L-462, Features.UnboxHitLuck) : gain des coups de l'ouverture d'un colis, au-dessus du compteur « ×N LUCK » ; noms
-- proposés (Figma page 44), pas encore livrés : facultatif (absent, un billboard du code aux mêmes noms).
--   Amount (« +0.2 LUCK »), Streak (« x2 STREAK », caché sauf en série), SuperLuck (Frame cachée : Label « SUPER LUCK! »,
--   Gain « +2.0 », Total « ×3.40 »).
table.insert(UI.Billboards, {
	Name = "BB_UnboxLuckGain",
	Class = "BillboardGui",
	Optional = true,
	Elements = {
		{ Path = "Amount", Class = "TextLabel" },
		{ Path = "Streak", Class = "TextLabel", Optional = true, Note = "pas de « x2 STREAK » affiché" },
		{ Path = "SuperLuck", Class = "Frame", Optional = true, Note = "pas de cadre SUPER LUCK! (le gain seul)" },
		{ Path = "SuperLuck.Label", Class = "TextLabel", Optional = true },
		{ Path = "SuperLuck.Gain", Class = "TextLabel", Optional = true },
		{ Path = "SuperLuck.Total", Class = "TextLabel", Optional = true },
	} :: { Element },
})

-- L-604 (Features.Lockpick / LockpickDev ; LockpickController) : roue du crochetage. Noms proposés à Clément, pas encore
-- livrés : écran facultatif (absent, une version grise construite par le code aux mêmes noms). Le code montre et cache
-- l'écran (Enabled). Dial : la roue. Needle et Zone : de la taille de Dial et centrées sur lui, dessinées « vers le haut » ;
-- le code règle leur Rotation (aiguille qui tourne ; zone tournée sur son centre). L'arc de Zone fait Config/Lockpick.
-- WindowDegrees degrés. PressButton : l'appui au doigt (au moins 44 px de haut sur téléphone), en plus de la touche E.
-- L-604, suite (07/12, décision de Clément ; Features.LockpickOnOpen / LockpickOnOpenDev) : le même écran, aux mêmes noms,
-- s'affiche PENDANT l'ouverture d'un colis de rayon de magasin PNJ, par-dessus la cinématique (le colis, le perso et le
-- compteur « ×N LUCK » sont au milieu de l'écran : la roue se place plutôt en bas ou sur un côté). StepLabel : « 2/4 » ;
-- ResultLabel : le bonus gagné, « +1.5 LUCK », puis « Missed! +3 LUCK kept. ». L'arc de Zone garde une largeur fixe
-- (Config/Lockpick.OnOpen.WindowDegrees, 46° comme au-dessus) : la difficulté monte par la vitesse de l'aiguille.
table.insert(UI.Screens, {
	Name = "UI_Lockpick",
	Class = "ScreenGui",
	Optional = true,
	Elements = {
		{ Path = "Dial", Class = "GuiObject" },
		{ Path = "Dial.Needle", Class = "GuiObject" },
		{ Path = "Dial.Zone", Class = "GuiObject" },
		{ Path = "PressButton", Class = BUTTON },
		{ Path = "StepLabel", Class = "TextLabel", Optional = true, Note = "l'étape (« 1/3 ») n'est pas écrite" },
		{ Path = "ResultLabel", Class = "TextLabel", Optional = true, Note = "le résultat part en notification" },
	} :: { Element },
})

-- L-617 (Features.TrainingTierPicker / TrainingTierPickerDev ; RobuxShopController, Controllers/RobuxShop/TrainingTiers) :
-- vue de tous les paliers de l'entraînement, ouverte par « View all tiers » de la carte Training. Noms proposés à Clément,
-- pas encore livrés : écran facultatif (absent ou incomplet, une version grise construite par le code aux mêmes noms). Le
-- code montre et cache l'écran (Enabled), écrit Rule, clone List.Template en une ligne par palier (Tier_<Clé>) et y écrit
-- TierName (« ×8 Speed », L-644), Status (« Owned », « Owned · active », « Included ») et le prix (BuyButton.Price).
table.insert(UI.Screens, {
	Name = "UI_TrainingTiers",
	Class = "ScreenGui",
	Optional = true,
	Elements = {
		{ Path = "Root", Class = "GuiObject" },
		{ Path = "Root.Title", Class = "TextLabel", Optional = true, Note = "pas de titre (le code ne l'écrit pas)" },
		{ Path = "Root.Rule", Class = "TextLabel", Optional = true, Note = "la règle « Your highest tier applies » n'est pas montrée" },
		{ Path = "Root.List", Class = "GuiObject" },
		{ Path = "Root.List.Template", Class = "GuiObject", Template = true },
		{ Path = "Root.List.Template.TierName", Class = "TextLabel" },
		{ Path = "Root.List.Template.Status", Class = "TextLabel", Optional = true, Note = "ni « Owned » ni « Included » : la ligne n'a que son bouton, caché" },
		{ Path = "Root.List.Template.BuyButton", Class = BUTTON },
		{ Path = "Root.List.Template.BuyButton.Price", Class = "TextLabel", Optional = true, Note = "le prix s'écrit sur BuyButton (TextButton)" },
		{ Path = "Root.CloseButton", Class = BUTTON, Optional = true, Note = "la vue se ferme avec la boutique seulement" },
	} :: { Element },
})

-- Cantin 18/12 (Features.RobuxGift / RobuxGiftDev ; GiftController, ouvert par le GiftButton d'une carte de la boutique Robux) :
-- choix du joueur à qui offrir l'offre. Écran facultatif (absent ou incomplet : aucun bouton cadeau montré, Cantin 23/12), au-dessus
-- de UI_RobuxShop (DisplayOrder). Le code montre et cache l'écran (Enabled), écrit Title (« Gift ×2 Cash to… »), clone List.Template en une ligne
-- par autre joueur du serveur (Player_<UserId>) et y écrit PlayerName, l'image d'Avatar (portrait Roblox) et la visibilité
-- d'Owned (« Already owned » : ce joueur a déjà l'offre, sa ligne ne se clique pas). Le clic se fait sur la ligne entière.
table.insert(UI.Screens, {
	Name = "UI_GiftPicker",
	Class = "ScreenGui",
	Optional = true,
	Elements = {
		{ Path = "Root", Class = "GuiObject" },
		{ Path = "Root.Title", Class = "TextLabel", Optional = true, Note = "pas de titre « Gift <offre> to… »" },
		{ Path = "Root.CloseButton", Class = BUTTON },
		{ Path = "Root.List", Class = "GuiObject" },
		{ Path = "Root.List.Template", Class = "GuiObject", Template = true },
		{ Path = "Root.List.Template.PlayerName", Class = "TextLabel" },
		{ Path = "Root.Empty", Class = "GuiObject", Optional = true, Note = "« No other player on this server » écrit dans le titre" },
		{ Path = "Root.List.Template.Avatar", Class = "GuiObject", Optional = true, Note = "pas de portrait du joueur" },
		{ Path = "Root.List.Template.Owned", Class = "GuiObject", Optional = true, Note = "« Already owned » pas montré (le serveur refuse quand même)" },
	} :: { Element },
})

-- L-583 (Features.ChanceDetailsView / ChanceDetailsViewDev ; RobuxShopController, Controllers/RobuxShop/ChanceView ; plan de
-- sortie section 6) : vue « Détails des chances » d'une offre au hasard, ouverte par « Odds » (ChancesButton) AVANT l'achat.
-- Noms proposés à Clément en L-583 (Root.Title, BoxTabs, Shelf, Rarities, Items, Close), plus Note, ZoneBar, Columns,
-- Heading et WhenActive : écran facultatif (absent ou incomplet, une version grise construite par le code aux mêmes noms). Le
-- code montre et cache l'écran (Enabled) et les éléments, écrit tous les textes (chances en %, de Shared/ChanceDetails),
-- clone chaque Template (Box_<Rareté>, Shelf_<Rareté>, Rarity_<Rareté>, Item_<ItemId>) et pose l'attribut Selected sur
-- l'onglet de la caisse montrée. L-970 : PickTabs (onglets « Lockpick 0/4 » à « 4/4 », Pick_<n>, une rangée côte à côte) et
-- Mutations (mutations et classes de poids, Mutation_<Id>), mêmes enfants que BoxTabs.Template et Rarities.Template.
table.insert(UI.Screens, {
	Name = "UI_ChanceDetails",
	Class = "ScreenGui",
	Optional = true,
	Elements = {
		{ Path = "Root", Class = "GuiObject" },
		{ Path = "Root.Title", Class = "TextLabel", Optional = true, Note = "pas de titre « Real chances (%) · <offre> »" },
		{ Path = "Root.Note", Class = "TextLabel", Optional = true, Note = "ni la file de la Server Luck (« takes over next », « is queued ») ni la durée" },
		{ Path = "Root.ZoneBar", Class = "GuiObject", Optional = true, Note = "pas de choix de zone : la zone du joueur, sinon la zone 1" },
		{ Path = "Root.ZoneBar.PrevButton", Class = BUTTON, Optional = true, Note = "pas de zone précédente" },
		{ Path = "Root.ZoneBar.NextButton", Class = BUTTON, Optional = true, Note = "pas de zone suivante" },
		{ Path = "Root.ZoneBar.ZoneName", Class = "TextLabel", Optional = true, Note = "la zone montrée n'est pas écrite" },
		{ Path = "Root.Columns", Class = "GuiObject", Optional = true, Note = "pas de titres de colonnes" },
		{ Path = "Root.Columns.Now", Class = "TextLabel", Optional = true, Note = "pas de titre « Now »" },
		{ Path = "Root.Columns.After", Class = "TextLabel", Optional = true, Note = "pas de titre « After buying »" },
		{ Path = "Root.Columns.WhenActive", Class = "TextLabel", Optional = true, Note = "pas de titre « When your ×N is active »" },
		{ Path = "Root.BoxTabs", Class = "GuiObject", Optional = true, Note = "une seule caisse montrée (la plus fréquente en rayon)" },
		{ Path = "Root.BoxTabs.Template", Class = BUTTON, Template = true, Optional = true, Note = "une seule caisse montrée" },
		{ Path = "Root.BoxTabs.Template.BoxName", Class = "TextLabel", Optional = true, Note = "le nom s'écrit sur le bouton (TextButton)" },
		{ Path = "Root.PickTabs", Class = "GuiObject", Optional = true, Note = "les onglets de crochetage restent à la suite des caisses, dans BoxTabs" },
		{ Path = "Root.PickTabs.Template", Class = BUTTON, Template = true, Optional = true, Note = "les onglets de crochetage restent dans BoxTabs" },
		{ Path = "Root.PickTabs.Template.BoxName", Class = "TextLabel", Optional = true, Note = "« Lockpick 0/4 » s'écrit sur le bouton (TextButton)" },
		{ Path = "Root.Shelf", Class = "GuiObject", Optional = true, Note = "pas de ligne « Rayons » sur les fiches Server Luck" },
		{ Path = "Root.Shelf.Heading", Class = "TextLabel", Optional = true, Note = "pas de mention « les colis déjà en rayon gardent leur rareté »" },
		{ Path = "Root.Shelf.Template", Class = "GuiObject", Template = true, Optional = true, Note = "pas de ligne « Rayons »" },
		{ Path = "Root.Shelf.Template.BoxName", Class = "TextLabel", Optional = true, Note = "pas de ligne « Rayons »" },
		{ Path = "Root.Shelf.Template.Now", Class = "TextLabel", Optional = true, Note = "pas de ligne « Rayons »" },
		{ Path = "Root.Shelf.Template.After", Class = "TextLabel", Optional = true, Note = "pas de colonne « après l'achat »" },
		{ Path = "Root.Shelf.Template.WhenActive", Class = "TextLabel", Optional = true, Note = "pas de colonne « quand il sera actif »" },
		{ Path = "Root.Rarities", Class = "GuiObject" },
		{ Path = "Root.Rarities.Heading", Class = "TextLabel", Optional = true, Note = "la caisse montrée n'est pas nommée" },
		{ Path = "Root.Rarities.ColNow", Class = "TextLabel", Optional = true, Note = "pas de titre « WITHOUT » (sauf Heading.NowTitle)" },
		{ Path = "Root.Rarities.ColAfter", Class = "TextLabel", Optional = true, Note = "pas de titre « WITH » (sauf Heading.AfterTitle)" },
		{ Path = "Root.Rarities.ColWhenActive", Class = "TextLabel", Optional = true, Note = "pas de titre « When your ×N is active » (sauf Heading.WhenActiveTitle)" },
		{ Path = "Root.Rarities.Template", Class = "GuiObject", Template = true },
		{ Path = "Root.Rarities.Template.RarityName", Class = "TextLabel" },
		{ Path = "Root.Rarities.Template.Now", Class = "TextLabel" },
		{ Path = "Root.Rarities.Template.After", Class = "TextLabel", Optional = true, Note = "pas de colonne « après l'achat »" },
		{ Path = "Root.Rarities.Template.WhenActive", Class = "TextLabel", Optional = true, Note = "pas de colonne « quand il sera actif »" },
		{ Path = "Root.Mutations", Class = "GuiObject", Optional = true, Note = "les mutations et les poids restent sous les raretés, dans Rarities" },
		{ Path = "Root.Mutations.Template", Class = "GuiObject", Template = true, Optional = true, Note = "les mutations et les poids restent sous les raretés" },
		{ Path = "Root.Mutations.Template.RarityName", Class = "TextLabel", Optional = true, Note = "les mutations et les poids restent sous les raretés" },
		{ Path = "Root.Mutations.Template.Now", Class = "TextLabel", Optional = true, Note = "les mutations et les poids restent sous les raretés" },
		{ Path = "Root.Mutations.Template.After", Class = "TextLabel", Optional = true, Note = "pas de colonne « après l'achat »" },
		{ Path = "Root.Mutations.Template.WhenActive", Class = "TextLabel", Optional = true, Note = "pas de colonne « quand il sera actif »" },
		{ Path = "Root.Items", Class = "GuiObject" },
		{ Path = "Root.Items.Heading", Class = "TextLabel", Optional = true, Note = "la caisse montrée n'est pas nommée" },
		{ Path = "Root.Items.Template", Class = "GuiObject", Template = true },
		{ Path = "Root.Items.Template.ItemName", Class = "TextLabel" },
		{ Path = "Root.Items.Template.Now", Class = "TextLabel" },
		{ Path = "Root.Items.Template.After", Class = "TextLabel", Optional = true, Note = "pas de colonne « après l'achat »" },
		{ Path = "Root.Items.Template.WhenActive", Class = "TextLabel", Optional = true, Note = "pas de colonne « quand il sera actif »" },
		{ Path = "Root.Close", Class = BUTTON, Optional = true, Note = "la vue se ferme avec la boutique seulement" },
	} :: { Element },
})

-- L-745 / L-749 (Features.LockpickSkin / LockpickSkinDev ; Controllers/UI/LockpickSkin) : habillage du crochetage livré par
-- Clément (DEV v2179, tools/clement/ui_lockpick_build.luau). Ombres <Nom>Shadow (le code y recopie Text et Visible),
-- dégradés GradientGood / GradientBad de ResultLabel (allumés au lieu de TextColor3), PressButton.Label et LabelShadow
-- (« PRESS E » / « TAP! »), Dial.Track et Dial.Zone.Fill (Color de leur UIGradient recolorée selon le résultat).
-- Tous facultatifs : absent, rien n'est fait.
for _, screenDef in UI.Screens do
	if screenDef.Name == "UI_Lockpick" then
		table.insert(screenDef.Elements, { Path = "StepLabelShadow", Class = "TextLabel", Optional = true, Note = "pas d'ombre sous l'étape" })
		table.insert(screenDef.Elements, { Path = "ResultLabelShadow", Class = "TextLabel", Optional = true, Note = "pas d'ombre sous le résultat" })
		table.insert(screenDef.Elements, { Path = "ResultLabel.GradientGood", Class = "UIGradient", Optional = true, Note = "le résultat se colore par TextColor3, comme avant" })
		table.insert(screenDef.Elements, { Path = "ResultLabel.GradientBad", Class = "UIGradient", Optional = true, Note = "le résultat se colore par TextColor3, comme avant" })
		table.insert(screenDef.Elements, { Path = "PressButton.Label", Class = "TextLabel", Optional = true, Note = "le texte du bouton reste celui posé par Clément" })
		table.insert(screenDef.Elements, { Path = "PressButton.LabelShadow", Class = "TextLabel", Optional = true, Note = "pas d'ombre sous le texte du bouton" })
		table.insert(screenDef.Elements, { Path = "Dial.Track", Class = "GuiObject", Optional = true, Note = "l'anneau ne change pas de couleur" })
		table.insert(screenDef.Elements, { Path = "Dial.Zone.Fill", Class = "GuiObject", Optional = true, Note = "la zone ne change pas de couleur" })
	end
end
for _, billboard in UI.Billboards do
	if billboard.Name == "BB_UnboxLuckGain" then
		table.insert(billboard.Elements, { Path = "AmountShadow", Class = "TextLabel", Optional = true, Note = "pas d'ombre sous le gain" })
		table.insert(billboard.Elements, { Path = "StreakShadow", Class = "TextLabel", Optional = true, Note = "pas d'ombre sous « x2 STREAK »" })
		table.insert(billboard.Elements, { Path = "SuperLuck.LabelShadow", Class = "TextLabel", Optional = true, Note = "pas d'ombre sous « SUPER LUCK! »" })
		table.insert(billboard.Elements, { Path = "SuperLuck.GainShadow", Class = "TextLabel", Optional = true, Note = "pas d'ombre sous le gain du SUPER LUCK!" })
		table.insert(billboard.Elements, { Path = "SuperLuck.TotalShadow", Class = "TextLabel", Optional = true, Note = "pas d'ombre sous le total" })
	end
end
-- L-394 / L-741 (Features.PlayerTitles ; Config/Titles) : nom et titre au-dessus de la tête (PlayerTitleController) et
-- choix du titre dans l'inventaire (InventoryController). Tout est facultatif : sans BB_PlayerTag, le nom de Roblox reste
-- et aucun titre n'est montré ; sans l'onglet, le titre ne se choisit pas.
table.insert(UI.Billboards, {
	Name = "BB_PlayerTag",
	Class = "BillboardGui",
	Optional = true,
	Elements = {
		{ Path = "Tag.NameLabel", Class = "TextLabel", Optional = true, Note = "le nom n'est pas écrit (texte de Clément)" },
		{ Path = "Tag.TitleLabel", Class = "TextLabel", Optional = true, Note = "pas de titre au-dessus des joueurs" },
		{ Path = "TitleStyles", Class = "Folder", Optional = true, Note = "titres sans style (texte seul, dégradé de Clément)" },
		{ Path = "TitleStyles.Owner", Class = "Folder", Optional = true, Note = "OWNER sans style" },
		{ Path = "TitleStyles.OG", Class = "Folder", Optional = true, Note = "OG sans style" },
		{ Path = "TitleStyles.Tester", Class = "Folder", Optional = true, Note = "TESTER sans style" },
		-- L-804 (Features.VIPPass) : style du titre VIP (ECO-001 section 9 : dégradé or, contour violet, reflet « Shine »).
		{ Path = "TitleStyles.VIP", Class = "Folder", Optional = true, Note = "VIP sans style (texte « VIP » seul)" },
	} :: { Element },
})
for _, screenDef in UI.Screens do
	if screenDef.Name == "UI_Inventory" then
		for _, element in {
			{ Path = "Tabs.TitlesTab", Class = BUTTON, Optional = true, Note = "l'onglet des titres ne s'ouvre pas" },
			{ Path = "TitlesSection", Optional = true, Note = "pas de choix du titre" },
			{ Path = "TitlesSection.SectionCount", Optional = true, Note = "le nombre de titres n'est pas écrit" },
			{ Path = "TitlesSection.Cards", Optional = true, Note = "pas de choix du titre" },
			{ Path = "TitlesSection.Cards.Template", Class = BUTTON, Template = true, Optional = true, Note = "pas de choix du titre" },
			{ Path = "TitlesSection.Cards.Template.TitleName", Optional = true, Note = "le titre n'est pas écrit sur la carte" },
			{ Path = "TitlesSection.Cards.Template.TitleDesc", Optional = true, Note = "pas de description du titre" },
			{ Path = "TitlesSection.Cards.Template.EquipButton", Class = BUTTON, Optional = true, Note = "le titre se choisit d'un clic sur la carte" },
			{ Path = "TitlesSection.Cards.Template.EquippedPill", Optional = true, Note = "le titre montré n'est pas marqué" },
		} :: { Element } do
			table.insert(screenDef.Elements, element)
		end
	end
end

-- Cantin (11/12, Features.FeedbackBox / FeedbackBoxDev ; FeedbackController, Config/Feedback) : écran de la boîte aux lettres du
-- hub, ouvert par le prompt « Send feedback » de l'objet taggé FeedbackBox. Noms proposés à Clément, pas encore livrés : écran
-- facultatif (absent, une version grise construite par le code aux mêmes noms). Le code montre et cache l'écran (Enabled),
-- écrit CharCount (« 12/300 ») et Status (la réponse du serveur), borne MessageBox à 300 caractères, envoie le texte au clic de
-- SendButton (le serveur le nettoie, le filtre et décide) et ferme avec CloseButton.
table.insert(UI.Screens, {
	Name = "UI_Feedback",
	Class = "ScreenGui",
	Optional = true,
	Elements = {
		{ Path = "Window", Class = "GuiObject" },
		{ Path = "Window.Title", Class = "TextLabel", Optional = true, Note = "pas de titre (le code ne l'écrit pas)" },
		{ Path = "Window.MessageBox", Class = "TextBox" },
		{ Path = "Window.SendButton", Class = BUTTON },
		{ Path = "Window.CloseButton", Class = BUTTON, Optional = true, Note = "l'écran ne se ferme qu'avec l'envoi" },
		{ Path = "Window.CharCount", Class = "TextLabel", Optional = true, Note = "le nombre de caractères n'est pas écrit" },
		{ Path = "Window.Status", Class = "TextLabel", Optional = true, Note = "la réponse du serveur ne s'écrit qu'en notification" },
	} :: { Element },
})

-- 11/12 (Clément et Cantin, Features.AdminAbuse ; Config/AdminAbuse) : onglet ADMIN ABUSE du panneau admin, section
-- AdminAbuseSection de Root.Body et son onglet (bouton de Root.Tabs d'attribut Page = « AdminAbuseSection »). Tout est
-- facultatif : absent, AdminController construit un repli au style du panneau (copies d'EventList.Template, CashBox,
-- GiveButton, ResetProfileButton). Bannière à part UI_AdminAbuseBanner, facultative : absente, le boost passe dans
-- UI_EventBanner (Title, Timer, Effect). En bas ou au milieu de l'écran, jamais en haut.
for _, screenDef in UI.Screens do
	if screenDef.Name == "UI_Admin" then
		for _, element in {
			{ Path = "AdminAbuseSection.BoostList.Template", Class = BUTTON, Template = true },
			{ Path = "AdminAbuseSection.BoostList.Template.EntryName", Class = "TextLabel" },
			{ Path = "AdminAbuseSection.BoostList.Template.Selected" },
			{ Path = "AdminAbuseSection.FactorList.Template", Class = BUTTON, Template = true },
			{ Path = "AdminAbuseSection.FactorList.Template.EntryName", Class = "TextLabel" },
			{ Path = "AdminAbuseSection.FactorList.Template.Selected" },
			{ Path = "AdminAbuseSection.FactorBox", Class = "TextBox" },
			{ Path = "AdminAbuseSection.MinutesBox", Class = "TextBox" },
			{ Path = "AdminAbuseSection.LaunchAllButton", Class = BUTTON },
			{ Path = "AdminAbuseSection.StopAllButton", Class = BUTTON },
			{ Path = "AdminAbuseSection.AbuseStatus", Class = "TextLabel" },
			-- 12/12 (Cantin : plusieurs boosts à la fois) : boosts en cours, un rang par boost, un STOP chacun.
			{ Path = "AdminAbuseSection.RunningList.Template", Class = "GuiObject", Template = true },
			{ Path = "AdminAbuseSection.RunningList.Template.EntryName", Class = "TextLabel" },
			{ Path = "AdminAbuseSection.RunningList.Template.StopButton", Class = BUTTON },
			-- L-791 (Features.AdminAbuseThemes) : un bouton par thème (Config/AdminAbuse.Themes : « CLOVERFALL (×2 LUCK) ») ;
			-- un clic lance le thème avec la durée de MinutesBox. Le thème en cours a aussi son rang dans RunningList (STOP).
			{ Path = "AdminAbuseSection.ThemeList.Template", Class = BUTTON, Template = true },
			{ Path = "AdminAbuseSection.ThemeList.Template.EntryName", Class = "TextLabel" },
		} :: { Element } do
			table.insert(screenDef.Elements, { Path = element.Path, Class = element.Class, Template = element.Template, Optional = true, Note = "AdminAbuseSection construite par le code (11/12)" })
		end
	end
end
table.insert(UI.Screens, {
	Name = "UI_AdminAbuseBanner",
	Class = "ScreenGui",
	Optional = true,
	Elements = {
		{ Path = "Title", Class = "TextLabel" },
		{ Path = "Boost", Class = "TextLabel" },
		{ Path = "Timer", Class = "TextLabel" },
		{ Path = "Effect", Class = "TextLabel" },
		-- 12/12 (Cantin : plusieurs boosts à la fois) : un rang par boost quand il y en a plusieurs (Boost montre alors
		-- « 3 BOOSTS », Effect et Timer vides). Absent : le code dessine son repli (AdminAbuseRows) collé au cadre de Boost.
		{ Path = "List.Template", Class = "GuiObject", Template = true, Optional = true, Note = "repli du code : rangs gris AdminAbuseRows" },
		{ Path = "List.Template.RowBoost", Class = "TextLabel", Optional = true, Note = "« ×3 LUCK »" },
		{ Path = "List.Template.RowTimer", Class = "TextLabel", Optional = true, Note = "absent : le temps va dans RowBoost (« ×3 LUCK  12:34 »)" },
	} :: { Element },
})

-- L-797 (Clément, 12/12, vidéos ; Features.AdminTargetBoosts ; Config/AdminTarget) : onglet TARGET BOOSTS du panneau admin,
-- section TargetBoostSection de Root.Body et son onglet (bouton de Root.Tabs d'attribut Page = « TargetBoostSection »). Boosts
-- du joueur choisi dans TargetSection.PlayerList (la ligne « joueur ciblé » existe déjà : TargetLabel et la pastille
-- d'en-tête TargetChipLabel). Tout est facultatif : absent, Controllers/Admin/TargetBoosts construit un repli gris au style
-- du panneau (copies de CashBox, GiveButton, ResetProfileButton, EventList.Template) et un onglet copié du premier de
-- Root.Tabs.
for _, screenDef in UI.Screens do
	if screenDef.Name == "UI_Admin" then
		for _, element in {
			{ Path = "TargetBoostSection.BoostStatus", Class = "TextLabel" },
			{ Path = "TargetBoostSection.MegaLuckBox", Class = "TextBox" },
			{ Path = "TargetBoostSection.MegaLuckButton", Class = BUTTON },
			{ Path = "TargetBoostSection.MegaLockBox", Class = "TextBox" },
			{ Path = "TargetBoostSection.MegaLockButton", Class = BUTTON },
			{ Path = "TargetBoostSection.MegaForceBox", Class = "TextBox" },
			{ Path = "TargetBoostSection.MegaForceButton", Class = BUTTON },
			{ Path = "TargetBoostSection.ClearBoostsButton", Class = BUTTON },
			{ Path = "TargetBoostSection.TitleList.Template", Class = BUTTON, Template = true },
			{ Path = "TargetBoostSection.TitleList.Template.EntryName", Class = "TextLabel" },
			{ Path = "TargetBoostSection.TitleList.Template.Selected" },
			{ Path = "TargetBoostSection.GiveTitleButton", Class = BUTTON },
			{ Path = "TargetBoostSection.RemoveTitleButton", Class = BUTTON },
		} :: { Element } do
			table.insert(screenDef.Elements, { Path = element.Path, Class = element.Class, Template = element.Template, Optional = true, Note = "TargetBoostSection construite par le code (L-797)" })
		end
	end
end

-- 11/12 (Cantin, Features.AdminAnnounce ; Config/AdminAnnounce) : onglet ANNOUNCE du panneau admin, section AnnounceSection
-- de Root.Body et son onglet (bouton de Root.Tabs d'attribut Page = « AnnounceSection »). Tout est facultatif : absent,
-- AdminController construit un repli au style du panneau (copies de CashBox, GiveButton). Bandeau à part UI_Announcement,
-- facultatif : absent, AdminAnnouncementController construit le sien. En HAUT de l'écran (sous la barre Roblox),
-- au-dessus de toutes les UI : le code pose son DisplayOrder (Config/AdminAnnounce.DisplayOrder, ou plus) et l'allume.
for _, screenDef in UI.Screens do
	if screenDef.Name == "UI_Admin" then
		for _, element in {
			{ Path = "AnnounceSection.AnnounceBox", Class = "TextBox" },
			{ Path = "AnnounceSection.SecondsBox", Class = "TextBox" },
			{ Path = "AnnounceSection.SendAllButton", Class = BUTTON },
			{ Path = "AnnounceSection.AnnounceCount", Class = "TextLabel" },
		} :: { Element } do
			table.insert(screenDef.Elements, { Path = element.Path, Class = element.Class, Optional = true, Note = "AnnounceSection construite par le code (11/12)" })
		end
		-- Cantin 17/12 tard (Features.AdminAnnounceClear / …Dev) : bouton « retirer mon annonce » (remote AdminAnnounceClear).
		-- Nom V0 du code, facultatif : absent, AdminController pose une copie de SendAllButton (repli signalé, FallbackSignal).
		table.insert(screenDef.Elements, { Path = "AnnounceSection.ClearAnnounceButton", Class = BUTTON, Optional = true, Note = "retrait de l'annonce en cours (17/12), repli du code si absent" })
	end
end
-- L-856 (Clément, UI-019 v5 validée le 13/12 ; Features.AdminPanelV5 / …Dev) : panneau admin v5. Tout est facultatif : absent,
-- AdminController construit un repli gris aux mêmes noms (ou garde le comportement d'avant). Noms de la liste « Liaison » d'UI-019
-- (script tools/clement/ui_admin_v5_gris.luau) ; ScopeThisButton / ScopeAllButton de AdminAbuseSection, les − / + et LevelLabel
-- de BaseSection, StateLabel et ActionLabel des cartes d'EventList : noms proposés par le code (V0).
for _, screenDef in UI.Screens do
	if screenDef.Name == "UI_Admin" then
		local v5: { Element } = {
			{ Path = "AdminAbuseSection.BoostList.Template.RowFactorBox", Class = "TextBox" },
			{ Path = "AdminAbuseSection.BoostList.Template.RowMinutesBox", Class = "TextBox" },
			{ Path = "AdminAbuseSection.ScopeThisButton", Class = BUTTON },
			{ Path = "AdminAbuseSection.ScopeAllButton", Class = BUTTON },
			{ Path = "ThemesSection.ThemeList.Template", Class = "GuiObject", Template = true },
			{ Path = "ThemesSection.ThemeList.Template.EntryName", Class = "TextLabel" },
			{ Path = "ThemesSection.ScopeThisButton", Class = BUTTON },
			{ Path = "ThemesSection.ScopeAllButton", Class = BUTTON },
			{ Path = "AnnounceSection.ScopeThisButton", Class = BUTTON },
			{ Path = "AnnounceSection.ScopeAllButton", Class = BUTTON },
			{ Path = "EventsSection.EventList.Template.StateLabel", Class = "TextLabel" },
			{ Path = "EventsSection.EventList.Template.ActionLabel", Class = "TextLabel" },
			{ Path = "DangerSection.ResetList.Template", Class = "GuiObject", Template = true },
			{ Path = "DangerSection.ResetList.Template.EntryName", Class = "TextLabel" },
			{ Path = "DangerSection.ResetList.Template.ResetItemButton", Class = BUTTON },
			{ Path = "ResetConfirm", Class = "GuiObject" },
			{ Path = "ResetConfirm.ConfirmText", Class = "TextLabel" },
			{ Path = "ResetConfirm.ConfirmBox", Class = "TextBox" },
			{ Path = "ResetConfirm.ConfirmButton", Class = BUTTON },
			{ Path = "ResetConfirm.CancelButton", Class = BUTTON },
		}
		for _, row in { "Treadmill", "ShopLevel", "Rayons" } do
			table.insert(v5, { Path = `BaseSection.{row}Row.{row}MinusButton`, Class = BUTTON })
			table.insert(v5, { Path = `BaseSection.{row}Row.{row}PlusButton`, Class = BUTTON })
			table.insert(v5, { Path = `BaseSection.{row}Row.{row}LevelLabel`, Class = "TextLabel" })
		end
		for _, element in v5 do
			table.insert(screenDef.Elements, { Path = element.Path, Class = element.Class, Template = element.Template, Optional = true, Note = "panneau v5 : repli du code (L-856)" })
		end
	end
end
-- L-892 (Clément 13/12 ; panneau Admin v6, L-857) : noms facultatifs lus par le code. Absents : repli gris du code (ou comportement
-- d'avant). ScopeRow (L-880 point 2, Features.AdminScopeRows) : ligne vide de la maquette qui reçoit THIS SERVER / ALL SERVERS.
for _, screenDef in UI.Screens do
	if screenDef.Name == "UI_Admin" then
		local v6: { Element } = {
			{ Path = "AdminAbuseSection.ScopeRow", Class = "GuiObject" },
			{ Path = "ThemesSection.ScopeRow", Class = "GuiObject" },
			-- LOG (Features.AdminLogTab ; onglet d'attribut Page = « LogSection ») : filtres locaux, une copie du Template par ligne.
			{ Path = "LogSection", Class = "GuiObject" },
			{ Path = "LogSection.FilterAll", Class = BUTTON },
			{ Path = "LogSection.FilterMe", Class = BUTTON },
			{ Path = "LogSection.FilterBans", Class = BUTTON },
			{ Path = "LogSection.FilterEvents", Class = BUTTON },
			{ Path = "LogSection.LogList.Template", Class = "GuiObject", Template = true },
			{ Path = "LogSection.LogList.Template.Time", Class = "TextLabel" },
			{ Path = "LogSection.LogList.Template.Who", Class = "TextLabel" },
			{ Path = "LogSection.LogList.Template.Action", Class = "TextLabel" },
			{ Path = "LogSection.LogList.Template.Server", Class = "TextLabel" },
			-- MAIL (Features.AdminMailTab ; Page = « MailSection ») : un jour par copie de DayList.Template, un message par copie de MailList.
			{ Path = "MailSection", Class = "GuiObject" },
			{ Path = "MailSection.DayList.Template", Class = "GuiObject", Template = true },
			{ Path = "MailSection.DayList.Template.DayButton", Class = BUTTON },
			{ Path = "MailSection.CountLabel", Class = "TextLabel" },
			{ Path = "MailSection.MailList.Template", Class = "GuiObject", Template = true },
			{ Path = "MailSection.MailList.Template.SenderName", Class = "TextLabel" },
			{ Path = "MailSection.MailList.Template.When", Class = "TextLabel" },
			{ Path = "MailSection.MailList.Template.MessageText", Class = "TextLabel" },
			{ Path = "MailSection.MailList.Template.Avatar", Class = "ImageLabel" },
			-- Préréglages de l'onglet ABUSE (Features.AdminAbusePresets) : une copie de Template par préréglage ; SAVE caché pour l'instant.
			{ Path = "AdminAbuseSection.PresetRow", Class = "GuiObject" },
			{ Path = "AdminAbuseSection.PresetRow.Template", Class = "GuiObject", Template = true },
			{ Path = "AdminAbuseSection.PresetRow.Template.PresetButton", Class = BUTTON },
			{ Path = "AdminAbuseSection.SavePresetButton", Class = BUTTON },
			-- SWITCHES (Features.AdminSwitchesTab ; Page = « SwitchesSection ») : une copie de Template par interrupteur de Hot.
			{ Path = "SwitchesSection", Class = "GuiObject" },
			{ Path = "SwitchesSection.ScopeThisButton", Class = BUTTON },
			{ Path = "SwitchesSection.ScopeAllButton", Class = BUTTON },
			{ Path = "SwitchesSection.SwitchSearchBox", Class = "TextBox" },
			{ Path = "SwitchesSection.SwitchList.Template", Class = "GuiObject", Template = true },
			{ Path = "SwitchesSection.SwitchList.Template.EntryName", Class = "TextLabel" },
			{ Path = "SwitchesSection.SwitchList.Template.State", Class = "TextLabel" },
			{ Path = "SwitchesSection.SwitchList.Template.ToggleButton", Class = BUTTON },
			-- Confirmation d'une action sur ALL SERVERS (maquette v6 passe 2) : voile et fenêtre cachés par défaut.
			{ Path = "ConfirmScrim", Class = "GuiObject" },
			{ Path = "ConfirmDialog", Class = "GuiObject" },
			{ Path = "ConfirmDialog.DialogTitle", Class = "TextLabel" },
			{ Path = "ConfirmDialog.DialogText", Class = "TextLabel" },
			{ Path = "ConfirmDialog.DialogYesButton", Class = BUTTON },
			{ Path = "ConfirmDialog.DialogNoButton", Class = BUTTON },
		}
		for _, element in v6 do
			table.insert(screenDef.Elements, { Path = element.Path, Class = element.Class, Template = element.Template, Optional = true, Note = "panneau v6 : repli du code (L-892)" })
		end
	end
end
-- L-901 point 1 (Clément 13/12 ; Features.AdminEventsTab, Admin/PanelV7) : onglet unique des boosts et des événements, à la place
-- d'ABUSE, EVENTS et THEMES. Noms proposés par le code (V0), tous facultatifs : sans BoostEventsSection, les onglets d'aujourd'hui.
-- Onglet : bouton de Root.Tabs d'attribut Page = « BoostEventsSection ». Portée : ScopeRow (ligne vide) ou ScopeThisButton /
-- ScopeAllButton de la section.
for _, screenDef in UI.Screens do
	if screenDef.Name == "UI_Admin" then
		local v7: { Element } = {
			{ Path = "BoostEventsSection", Class = "GuiObject" },
			{ Path = "BoostEventsSection.ScopeRow", Class = "GuiObject" },
			{ Path = "BoostEventsSection.BoostRows.Template", Class = "GuiObject", Template = true },
			{ Path = "BoostEventsSection.BoostRows.Template.EntryName", Class = "TextLabel" },
			{ Path = "BoostEventsSection.BoostRows.Template.RowFactorBox", Class = "TextBox" },
			{ Path = "BoostEventsSection.BoostRows.Template.RowMinutesBox", Class = "TextBox" },
			{ Path = "BoostEventsSection.BoostRows.Template.StateLabel", Class = "TextLabel" },
			{ Path = "BoostEventsSection.BoostRows.Template.LaunchButton", Class = BUTTON },
			{ Path = "BoostEventsSection.BoostRows.Template.StopButton", Class = BUTTON },
			{ Path = "BoostEventsSection.EventRows.Template", Class = "GuiObject", Template = true },
			{ Path = "BoostEventsSection.EventRows.Template.EntryName", Class = "TextLabel" },
			{ Path = "BoostEventsSection.EventRows.Template.StateLabel", Class = "TextLabel" },
			{ Path = "BoostEventsSection.EventRows.Template.LaunchButton", Class = BUTTON },
			{ Path = "BoostEventsSection.EventRows.Template.StopButton", Class = BUTTON },
			{ Path = "BoostEventsSection.StopAllBoostsButton", Class = BUTTON },
			{ Path = "BoostEventsSection.BoostStatus", Class = "TextLabel" },
		}
		for _, element in v7 do
			table.insert(screenDef.Elements, { Path = element.Path, Class = element.Class, Template = element.Template, Optional = true, Note = "onglet unique BOOSTS & EVENTS (L-901), lu par Admin/PanelV7" })
		end
	end
end
-- L-856 : annonces façon chat (AdminAnnouncementController, Config/AdminAnnounce.ChatScreen) ; facultatif : absent, repli gris.
table.insert(UI.Screens, {
	Name = "UI_AnnounceChat",
	Class = "ScreenGui",
	Optional = true,
	Elements = {
		{ Path = "Root", Class = "GuiObject" },
		{ Path = "Root.Line", Class = "GuiObject", Template = true },
		{ Path = "Root.Line.Avatar", Class = "ImageLabel" },
		{ Path = "Root.Line.AuthorLabel", Class = "TextLabel" },
		{ Path = "Root.Line.MessageLabel", Class = "TextLabel" },
	} :: { Element },
})
table.insert(UI.Screens, {
	Name = "UI_Announcement",
	Class = "ScreenGui",
	Optional = true,
	Elements = {
		{ Path = "Banner", Class = "GuiObject" },
		{ Path = "Banner.Message", Class = "TextLabel" },
	} :: { Element },
})
-- L-770 partie 3 a (UI-013, Clément, 12/12 ; validé par Cantin) : BB_TreadmillGoal, copiée par TreadmillGoalController
-- (Features.TreadmillGoalBoard / …Dev) au-dessus du Board de l'UpgradeSign du tapis de la boutique du joueur. Le code écrit
-- Title (« NEXT ZONE »), Panel.Goal (« 3K SPEED »), Panel.Progress.Fill (Size X = ratio), Panel.Hint (tout ouvert : compte
-- à rebours ou « SOON ») ; BandNext / BandOpen = variante A seulement. Billboard facultatif : absent, rien n'apparaît.
table.insert(UI.Billboards, {
	Name = "BB_TreadmillGoal",
	Class = "BillboardGui",
	Optional = true,
	Elements = {
		{ Path = "Title", Class = "TextLabel" },
		{ Path = "Panel.Goal", Class = "TextLabel" },
		{ Path = "Panel.Hint", Class = "TextLabel" },
		{ Path = "Panel.Progress", Class = "GuiObject" },
		{ Path = "Panel.Progress.Fill", Class = "GuiObject" },
		{ Path = "BandNext", Class = "GuiObject", Optional = true, Note = "variante A seulement" },
		{ Path = "BandOpen", Class = "GuiObject", Optional = true, Note = "variante A seulement" },
		-- L-1016 (barre v8, Features.NextZoneBarV8) : Panel.Current reconnaît ce modèle ; PlayerHead va de ses attributs MinX à MaxX.
		{ Path = "Panel.Current", Class = "TextLabel", Optional = true, Note = "barre v8 : sans lui, le panneau d'avant" },
		{ Path = "Panel.GoalRow.RowScale", Class = "UIScale", Optional = true, Note = "barre v8 : les grands nombres peuvent déborder" },
		{ Path = "Panel.Progress.PlayerHead", Class = "ImageLabel", Optional = true, Note = "barre v8 : pas de tête du joueur" },
		-- L-1005 (barre version 2, Features.ZoneGoalV9) : attribut Design = "v9" sur BB_TreadmillGoal ; attribut Theme (ColorSequence) sur
		-- Monuments.Zone2 à Zone12 ; Art et OpenArt : un UIGradient enfant. PlayerHead n'y est plus.
		{ Path = "Panel.Progress.Fill.Art", Class = "GuiObject", Optional = true, Note = "barre version 2 : couleurs du modèle dans toutes les zones" },
		{ Path = "BandOpen.OpenBar.OpenArt", Class = "GuiObject", Optional = true, Note = "barre version 2 : fête aux couleurs du modèle" },
		{ Path = "BandOpen.OpenFull", Class = "TextLabel", Optional = true, Note = "barre version 2 : « ZONE 2 » et « UNLOCKED! » côte à côte" },
		{ Path = "Flash", Class = "GuiObject", Optional = true, Note = "barre version 2 : pas de flash" },
		{ Path = "Star", Class = "ImageLabel", Optional = true, Note = "barre version 2 : ni étoiles ni éclat" },
		{ Path = "GainFly", Class = "GuiObject", Optional = true, Note = "barre version 2 : les « + » restent autour du joueur" },
		{ Path = "GainFly.Amount", Class = "TextLabel", Optional = true, Note = "barre version 2 : « + » sans nombre" },
		{ Path = "Monuments", Class = "GuiObject", Optional = true, Note = "barre v8 : Zone2 à Zone12, pas de monument sans lui" },
	} :: { Element },
})
-- 12/12 (décision de Cantin, demande de Clément ; Features.BubblesPaid) : bulle payante du tapis (×10 et plus), facultative.
-- BubbleController en pose une copie comme BB_TrainBubble ; Button reçoit le clic (le serveur ouvre la fenêtre d'achat),
-- MultiplierLabel reçoit « ×N », PriceLabel reçoit « R$ N » (Config/Bubbles.Client.PriceText), Shine visible à partir de
-- Config/Bubbles.Client.ShineFrom ; l'icône Robux est dans le modèle (aucun nom lu). Absente ou sans Button : repli
-- construit par le code (doré, liseré, prix).
table.insert(UI.Billboards, {
	Name = "BB_TrainBubblePaid",
	Class = "BillboardGui",
	Optional = true,
	Elements = {
		{ Path = "Button", Class = BUTTON },
		{ Path = "MultiplierLabel", Class = "TextLabel", Optional = true, Note = "la bulle payante n'affiche pas son « ×N »" },
		{ Path = "PriceLabel", Class = "TextLabel", Optional = true, Note = "la bulle payante n'affiche pas son prix" },
		{ Path = "Shine", Class = "GuiObject", Optional = true, Note = "pas d'éclat à elle" },
	} :: { Element },
})
-- L-801 (Clément 12/12, UPG-001 ; Features.UpgradesList) : liste des améliorations en 3 onglets, écran UI_Upgrades, branché
-- par UpgradesListController. Facultatif tant qu'il n'est pas livré : sans lui, repli gris construit par le code
-- (UI_UpgradesFallback, mêmes noms). Noms proposés par l'équipe de Clément (UPG-001, section « Écran »), gardés tels quels.
-- Une seule liste, filtrée par onglet (Category de Config/SkillTree) ; Template caché, cloné par le code.
local upgradesElements = {
	{ Path = "Window.CloseButton", Class = BUTTON },
	{ Path = "Window.List", Class = "ScrollingFrame" },
	{ Path = "Window.List.Template", Template = true },
	{ Path = "Window.List.Template.SkillName", Class = "TextLabel" },
	{ Path = "Window.List.Template.LevelLabel", Class = "TextLabel" },
	{ Path = "Window.List.Template.ValueLabel", Class = "TextLabel" },
	{ Path = "Window.List.Template.BuyButton", Class = BUTTON },
	{ Path = "Window.List.Template.BuyButton.PriceLabel", Class = "TextLabel" },
	{ Path = "Window.List.Template.BuyButton.Shade", Optional = true, Note = "le bouton ne s'assombrit pas quand l'argent manque" },
	{ Path = "Window.List.Template.IconTile.Icon", Class = "ImageLabel", Optional = true, Note = "pas d'icône sur la ligne" },
	{ Path = "Window.List.Template.Pips", Optional = true, Note = "pas de pastilles de niveau (LevelLabel seul)" },
	{ Path = "Window.List.Template.MaxBadge", Optional = true, Note = "au niveau max, la ligne n'a plus de bouton ni de plaque" },
	{ Path = "Window.List.Template.MaxBadge.MaxLabel", Class = "TextLabel", Optional = true, Note = "« MAX » pas écrit par le code" },
	-- L-1001 (Features.UpgradesBoardLook) : les lignes d'ATTACK et de MONEY prennent la couleur de ces exemples de Clément.
	{ Path = "Window.List.AttackPreview.Preview_DoorBreaker.UIGradient", Class = "UIGradient", Optional = true, Note = "les lignes d'ATTACK gardent la couleur du Template" },
	{ Path = "Window.List.MoneyPreview.Preview_BoxLuck.UIGradient", Class = "UIGradient", Optional = true, Note = "les lignes de MONEY gardent la couleur du Template" },
	-- L-801 v4 : ComingSoon, cadre « MORE UPGRADES COMING SOON » des onglets courts.
	{ Path = "Window.List.ComingSoon", Optional = true, Note = "pas de cadre « MORE UPGRADES COMING SOON »" },
	{ Path = "Window.List.ComingSoon.ComingSoonLabel", Class = "TextLabel", Optional = true, Note = "texte du cadre (non écrit par le code)" },
	{ Path = "Window.List.Template.LockedBadge", Optional = true, Note = "une ligne fermée n'a ni cadenas ni motif" },
	{ Path = "Window.List.Template.LockedBadge.LockedLabel", Class = "TextLabel", Optional = true, Note = "le motif d'une ligne fermée n'est pas écrit" },
} :: { Element }
for index = 1, 5 do
	table.insert(upgradesElements, { Path = `Window.List.Template.Pips.Pip_{index}`, Optional = true, Note = `pastille {index} absente` })
	table.insert(upgradesElements, { Path = `Window.List.Template.Pips.Pip_{index}.Fill`, Optional = true, Note = `pastille {index} jamais remplie` })
end
for _, name in { "DefenseTab", "AttackTab", "MoneyTab" } do
	table.insert(upgradesElements, { Path = `Tabs.{name}`, Class = BUTTON })
	table.insert(upgradesElements, { Path = `Tabs.{name}.Selected`, Optional = true, Note = "l'onglet choisi n'est pas marqué" })
	table.insert(upgradesElements, { Path = `Tabs.{name}.TabAlert`, Optional = true, Note = "pas de pastille « ! » sur l'onglet" })
end
table.insert(UI.Screens, {
	Name = "UI_Upgrades",
	Class = "ScreenGui",
	Optional = true,
	Elements = upgradesElements,
})
-- L-827 (Clément 12/12 ; Features.TutorialSmashHint) : repère « SMASH! » posé sur la vitrine visée par le tuto (étapes 1 et
-- 2), dans ReplicatedStorage/Assets/UI. TutorialGuideController en pose une copie sur la vitre (Adornee) et la fait rebondir
-- (StudsOffsetWorldSpace, autour de celui de Clément) ; il n'y écrit rien. Facultatif : sans lui, repli V0 écrit par le code.
table.insert(UI.Billboards, {
	Name = "BB_SmashHint",
	Class = "BillboardGui",
	Optional = true,
	Elements = {} :: { Element },
})
-- L-826 (décision de Clément 12/12 ; Features.TutorialPlaceGuide) : grosse invite de la pose au sol (tuto, objet sous antivol,
-- joueur dans sa boutique). TutorialGuideController allume l'écran (Enabled) et écrit Title (« Put it down to unlock it! ») et
-- Gesture (le geste : touche sur PC, case de la barre sur téléphone). Facultatif : sans lui, repli gris TutorialPlaceHintV0.
table.insert(UI.Screens, {
	Name = "UI_PlaceHint",
	Class = "ScreenGui",
	Optional = true,
	Elements = {
		{ Path = "Title", Class = "TextLabel" },
		{ Path = "Gesture", Class = "TextLabel" },
	} :: { Element },
})
-- Tuto v4 (Cantin 14/12, Features.TutorialV4 ; L-878, demande à Clément) : écrans et billboards lus par TutorialV4Controller,
-- tous facultatifs : sans eux, un repli gris fait par le code (sauf BB_TutorialLock : le temps reste sur l'objet, BB_AntiTheft).
-- Seuls Enabled, les textes, Visible, Position (Root du geste, EdgeArrow), Rotation (EdgeArrow) et la taille X des Fill sont
-- touchés ; billboards : copie posée sur la cible (Adornee), Size en studs suivant la cible (BB_TutorialTarget). L-883 : en
-- plus, la transparence des textes et des images (transitions, main qui s'efface, cadenas qui s'ouvre), Image (cadenas
-- ouvert), un UIScale dans la copie de la main pendant la tape.
table.insert(UI.Screens, {
	Name = "UI_TutorialObjective",
	Class = "ScreenGui",
	Optional = true,
	Elements = {
		{ Path = "Root" },
		{ Path = "Root.ObjectiveLabel", Class = "TextLabel" }, -- la consigne unique (verbe + cible, 6 mots au plus)
		{ Path = "SubLabel", Class = "TextLabel", Optional = true, Note = "pas de ligne secondaire (distance, $ prêts, délai)" },
		{ Path = "CheckIcon", Optional = true, Note = "pas de coche à l'étape passée" },
		{ Path = "EdgeArrow", Optional = true, Note = "pas d'indicateur de bord (cible hors du champ)" },
		{ Path = "ProgressBar", Optional = true, Note = "pas de barre (tapis, antivol)" },
		{ Path = "ProgressBar.Fill", Optional = true, Note = "pas de remplissage de la barre" },
		-- L-1040 (24/12) : l'attente de l'antivol (TutoWaitBar).
		{ Path = "ProgressBar.LockIcon", Class = "GuiObject", Optional = true, Note = "pas de cadenas pendant l'antivol" },
		{ Path = "ProgressBar.LockOpenIcon", Class = "GuiObject", Optional = true, Note = "pas de cadenas ouvert à « UNLOCKED! »" },
	} :: { Element },
})
-- L-1040 (24/12) : phrase courte de la batte et de la vitrine (Controllers/UI/Explain).
table.insert(UI.Screens, {
	Name = "UI_Explain",
	Class = "ScreenGui",
	Optional = true,
	Elements = {
		{ Path = "Card.Message", Class = "TextLabel", Optional = true, Note = "petit message du bas à la place" },
	} :: { Element },
})
-- Jauge vers l'arme (tools/clement/tut002_guidage.luau) : billboard posé au-dessus de la cible (plaque, tapis, comptoir).
table.insert(UI.Billboards, {
	Name = "BB_TutorialGoal",
	Class = "BillboardGui",
	Optional = true,
	Elements = {
		{ Path = "Card", Optional = true, Note = "jauge sans fond" },
		{ Path = "ToolIcon", Optional = true, Note = "jauge sans icône de l'arme" },
		{ Path = "AmountLabel", Class = "TextLabel" }, -- RichText : « <font color=\"#8DFF2A\">$65</font> / $110 »
		{ Path = "ProgressBar.Fill", Optional = true, Note = "jauge sans remplissage" },
		{ Path = "NextLabel", Class = "TextLabel", Optional = true, Note = "jauge sans « NEXT • PLUNGER »" },
	} :: { Element },
})
table.insert(UI.Screens, {
	Name = "UI_TutorialGesture",
	Class = "ScreenGui",
	Optional = true,
	Elements = {
		{ Path = "Root" },
		-- L-883 : Hand (tactile) et Cursor (souris) sont la même main, bout du doigt à leur AnchorPoint (le code pose Position sur
		-- le point visé, l'enfonce de quelques px et règle un UIScale de la copie pendant la tape).
		{ Path = "Hand", Optional = true, Note = "pas de main (tactile)" },
		{ Path = "Cursor", Optional = true, Note = "pas de curseur (souris)" },
		-- L-883 : la main au contact (140 ms de chaque tape), à la place de Hand ou Cursor.
		{ Path = "HandClick", Optional = true, Note = "la main ne change pas d'image au contact" },
		{ Path = "HoldRing", Optional = true, Note = "pas d'anneau de maintien" },
		-- Progression du maintien (0 à 1), L-883 : de midi dans le sens horaire ; Fill (ImageLabel) caché dans la copie du joueur et
		-- remplacé par deux copies de son image découpées par moitié, masquées par un UIGradient tourné par le code ; ou la taille
		-- X d'un Frame.
		{ Path = "HoldRing.Fill", Optional = true, Note = "anneau de maintien sans progression" },
		{ Path = "Steps", Optional = true, Note = "pas de pas (marcher)" },
		-- Tranche 2 (décision 5, ITEM SECURED) : vignette qui vole de l'objet porté à sa case (barre ou sac), invisible : le code
		-- en fait une copie, y met l'image de l'objet (celle de sa case) et ne change que Position et Visible.
		{ Path = "FlyIcon", Class = "ImageLabel", Optional = true, Note = "vignette du repli gris du code" },
	} :: { Element },
})
table.insert(UI.Billboards, {
	Name = "BB_TutorialTarget",
	Class = "BillboardGui",
	Optional = true,
	Elements = {
		{ Path = "CornerTL" },
		{ Path = "CornerTR" },
		{ Path = "CornerBL" },
		{ Path = "CornerBR" },
	} :: { Element },
})
table.insert(UI.Billboards, {
	Name = "BB_TutorialLock",
	Class = "BillboardGui",
	Optional = true,
	Elements = {
		{ Path = "LockIcon", Optional = true, Note = "cadenas sans icône" },
		-- Le cadenas ouvert (image LockOpen), caché ; L-883 : à la fin de l'antivol, fondu de LockIcon vers lui en
		-- V4.LockOpenTurn s, puis V4.LockOpenHold s. Absent (DEV v2368) : le code en fait une copie de LockIcon avec
		-- V4.LockOpenImage.
		{ Path = "LockOpenIcon", Optional = true, Note = "copie de LockIcon avec l'image LockOpen (code)" },
		{ Path = "TimerLabel", Class = "TextLabel" },
	} :: { Element },
})
table.insert(UI.Billboards, {
	Name = "BB_YourShop",
	Class = "BillboardGui",
	Optional = true,
	Elements = {
		{ Path = "Title", Class = "TextLabel" },
	} :: { Element },
})
-- L-894 (Features.UnboxChestV5 ; Reveal/Chest, Config/RevealChest.Screen) : écran modèle facultatif des textes de
-- l'ouverture v5 (style de l'essai 4 du LAB), un ScreenGui dans Assets/UI, cloné chez l'ouvreur (renommé ChestOpenText,
-- hors HudMask). Chaque ligne est un cadre (Luck, OneIn, Number, ItemName, Rarity, SizeClass, Weight, Income) qui contient
-- un TextLabel Fill (son UIGradient : les couleurs posées par le code) et, s'il veut une ombre, un TextLabel Shadow ; le
-- code écrit les textes, la taille (UIScale) et la place de la pile. Clover : l'ImageLabel du trèfle unique. Absent (ou
-- une ligne absente) : les textes construits par le code (Config/RevealChest.Text, recopiés de la démo).
do
	local chestElements: { Element } = {}
	for _, name in { "Luck", "OneIn", "Number", "ItemName", "Rarity", "SizeClass", "Weight", "Income" } do
		table.insert(chestElements, { Path = name, Class = "GuiObject", Optional = true, Note = `ligne {name} construite par le code (L-894)` })
	end
	table.insert(chestElements, { Path = "Clover", Class = "ImageLabel", Optional = true, Note = "trèfle unique du code (texture de FX_Clover_Single ou de la pluie de trèfles)" })
	table.insert(UI.Billboards, {
		Name = "UI_ChestOpen",
		Class = "ScreenGui",
		Optional = true,
		Elements = chestElements,
	})
end
-- L-905 (UI-018 v7.4, Clément 13/12 ; Features.UnlockBannerAction) : bandeau « tu peux acheter », branché par
-- UnlockBannerController. Le code pose les attributs Kind et ItemId de Banner, montre Style<Kind>, écrit Title, ItemName,
-- Price et l'image de Icon, place PriceIcon et Price après le nom, anime Banner.Position et TimerBar.Fill. Facultatif :
-- absent, aucun bandeau.
table.insert(UI.Screens, {
	Name = "UI_NextPurchase",
	Class = "ScreenGui",
	Optional = true,
	Elements = {
		{ Path = "Banner", Class = "GuiObject" },
		{ Path = "Banner.Title", Class = "TextLabel" },
		{ Path = "Banner.ItemName", Class = "TextLabel" },
		{ Path = "Banner.Price", Class = "TextLabel" },
		{ Path = "Banner.PriceIcon", Class = "GuiObject", Optional = true, Note = "le prix reste à la place de Clément" },
		{ Path = "Banner.Icon", Class = "ImageLabel", Optional = true, Note = "pas d'icône de l'article" },
		{ Path = "Banner.BuyButton", Class = BUTTON },
		-- 24/12 (WeaponOfferOnFail) : vitrine trop dure, l'arme proposée s'achète aussi directement en Robux.
		{ Path = "Banner.RobuxBuyButton", Class = BUTTON, Optional = true, Note = "pas d'achat direct en Robux de l'arme proposée" },
		{ Path = "Banner.RobuxBuyButton.Content.RobuxPrice", Class = "TextLabel", Optional = true, Note = "sans prix écrit, le bouton reste caché" },
		{ Path = "Banner.CloseButton", Class = BUTTON },
		{ Path = "Banner.TimerBar.Fill", Class = "GuiObject", Optional = true, Note = "pas de barre de temps" },
		{ Path = "Banner.StyleTrail", Class = "GuiObject", Optional = true, Note = "pas de ruban du trail" },
		{ Path = "Banner.StyleWeapon", Class = "GuiObject", Optional = true, Note = "pas de ruban de l'arme" },
		{ Path = "Banner.StyleUpgrade", Class = "GuiObject", Optional = true, Note = "pas de ruban de l'amélioration" },
		-- L-1014 (cartes v5, Clément 23/12 ; Features.UnlockCardsV5). Attributs de ValueRow : Gap (nombre), IconSpeed et
		-- IconStrength (images) ; de StyleTrail : Back_<Id> et Text_<Id> (ColorSequence), une paire par trail.
		{ Path = "Banner.ValueRow", Class = "GuiObject", Optional = true, Note = "valeurs avant et après pas montrées" },
		{ Path = "Banner.ValueRow.ValueIcon", Class = "ImageLabel", Optional = true, Note = "valeurs avant et après pas montrées" },
		{ Path = "Banner.ValueRow.ValueBefore", Class = "TextLabel", Optional = true, Note = "valeurs avant et après pas montrées" },
		{ Path = "Banner.ValueRow.Arrow", Class = "GuiObject", Optional = true, Note = "valeurs avant et après pas montrées" },
		{ Path = "Banner.ValueRow.ValueAfter", Class = "TextLabel", Optional = true, Note = "valeurs avant et après pas montrées" },
		{ Path = "Banner.ValueRow.ValueOnly", Class = "TextLabel", Optional = true, Note = "valeurs avant et après pas montrées" },
		{ Path = "Banner.Owned", Class = "GuiObject", Optional = true, Note = "pas de « OWNED! » après l'achat" },
	} :: { Element },
})

-- L-1036 (24/12, Features.LockDuelIntro / …Dev ; LockDuelController, UI/DuelBandes, Config/LockTrap.Duel) : écran de duel du verrou.
-- Éteint au repos ; le code en joue une copie et n'écrit rien dans l'original. Absent : pas d'écran, le compteur tout de suite.
do
	local elements: { Element } = {
		{ Path = "Dim" },
		{ Path = "Stage.Fit", Class = "UIScale" },
		{ Path = "Stage.Versus", Class = "ImageLabel" },
		{ Path = "Stage.Versus.VersusText", Class = "TextLabel" },
		{ Path = "Stage.Bands.OwnerBand.Speed" },
		{ Path = "Stage.Bands.OwnerBand.Owner.Portrait", Class = "ViewportFrame" },
		{ Path = "Stage.Bands.OwnerBand.Owner_Text.PlayerName", Class = "TextLabel" },
		{ Path = "Stage.Bands.OwnerBand.Owner_Text.PlayerNameShadow", Class = "TextLabel" },
		{ Path = "Stage.Bands.ThiefBand.Speed" },
		{ Path = "Stage.Bands.ThiefBand.Thief_1_Text.Role", Class = "TextLabel" },
		{ Path = "Stage.Bands.ThiefBand.Thief_1_Text.RoleShadow", Class = "TextLabel" },
	}
	for index = 1, 5 do
		local band = `Stage.Bands.ThiefBand.Thief_{index}`
		table.insert(elements, { Path = `{band}.Portrait`, Class = "ViewportFrame" })
		table.insert(elements, { Path = `{band}_Text.PlayerName`, Class = "TextLabel" })
		table.insert(elements, { Path = `{band}_Text.PlayerNameShadow`, Class = "TextLabel" })
	end
	table.insert(UI.Screens, { Name = "UI_LockDuel", Class = "ScreenGui", Optional = true, Elements = elements })
end

-- L-856 (Clément, L-892 point 8 ; maquette UI-019 v7) : POLLS et titres de la semaine du panneau admin (Admin/PanelV6b ;
-- Features.AdminPollsTab, AdminTitlesTab). Tout est facultatif : absent, repli gris du code aux mêmes noms. WeeklyList est
-- cherchée à toute profondeur (TitlesSection de la v7, TargetBoostSection de la v5).
for _, screenDef in UI.Screens do
	if screenDef.Name == "UI_Admin" then
		local v6b: { Element } = {
			{ Path = "PollsSection", Class = "GuiObject" },
			{ Path = "PollsSection.PollQuestionBox", Class = "TextBox" },
			{ Path = "PollsSection.AnswerBox1", Class = "TextBox" },
			{ Path = "PollsSection.AnswerBox2", Class = "TextBox" },
			{ Path = "PollsSection.AnswerBox3", Class = "TextBox" },
			{ Path = "PollsSection.AnswerBox4", Class = "TextBox" },
			{ Path = "PollsSection.PollDurationList.Template", Class = "GuiObject", Template = true },
			{ Path = "PollsSection.LaunchPollButton", Class = BUTTON },
			{ Path = "PollsSection.EndPollButton", Class = BUTTON },
			{ Path = "PollsSection.PollStatus", Class = "TextLabel" },
			{ Path = "PollsSection.PollResultList.Template", Class = "GuiObject", Template = true },
			{ Path = "PollsSection.PollResultList.Template.EntryName", Class = "TextLabel" },
			{ Path = "PollsSection.PollResultList.Template.BarFill", Class = "GuiObject" },
			{ Path = "PollsSection.PollResultList.Template.PercentLabel", Class = "TextLabel" },
			{ Path = "WeeklyList.Template", Class = "GuiObject", Template = true },
			{ Path = "WeeklyList.Template.EntryName", Class = "TextLabel" },
			{ Path = "WeeklyList.Template.HolderLabel", Class = "TextLabel" },
			{ Path = "WeeklyList.Template.ValueLabel", Class = "TextLabel" },
			{ Path = "WeeklyList.Template.Avatar", Class = "ImageLabel" },
			{ Path = "WeeklyList.Template.AwardButton", Class = BUTTON },
		}
		for _, element in v6b do
			table.insert(screenDef.Elements, { Path = element.Path, Class = element.Class, Template = element.Template, Optional = true, Note = "POLLS et titres de la semaine : repli du code (L-856)" })
		end
	end
end

-- L-856 : sondage chez les joueurs (PollController ; maquette UI-019 v7, « Sondage chez les joueurs »). Facultatif : absent, le
-- sondage n'est pas montré aux joueurs (aucun repli). Choix : ChoiceButton1 à ChoiceButton4 (ou quatre ChoiceButton).
table.insert(UI.Screens, {
	Name = "UI_Poll",
	Class = "ScreenGui",
	Optional = true,
	Elements = {
		{ Path = "Root", Class = "GuiObject" },
		{ Path = "Root.QuestionLabel", Class = "TextLabel" },
		{ Path = "Root.ChoiceButton1", Class = BUTTON, Optional = true, Note = "choix lus aussi sous le nom ChoiceButton" },
		{ Path = "Root.ChoiceButton1.AnswerLabel", Class = "TextLabel", Optional = true },
		{ Path = "Root.ChoiceButton1.PercentLabel", Class = "TextLabel", Optional = true },
		{ Path = "Root.ChoiceButton1.BarFill", Class = "GuiObject", Optional = true },
		{ Path = "Root.ChoiceButton1.YourVoteMark", Class = "GuiObject", Optional = true },
		{ Path = "Root.TimerLabel", Class = "TextLabel", Optional = true },
		{ Path = "Root.VotesLabel", Class = "TextLabel", Optional = true },
		{ Path = "Root.CloseButton", Class = BUTTON, Optional = true },
	} :: { Element },
})

-- L-911 (Clément, 15/12 ; Features.TreadmillAd) : carte de la pub récompensée du tapis (TreadmillAdController), posée dans le DEV
-- v2578 sous le nom UI_TreadmillAd_F2R (Enabled = false, le code l'allume). Facultatif : absente, aucune pub n'est proposée
-- (aucun repli). AdButton ouvre la pub ; pendant le boost, Timer est montré et AdButton caché. Hors tactile, AdCard va dans
-- F2R_RailPC avec ses attributs PcPosition et PcSize (demande de Clément) ; F2R_RailAnchor est le rail du téléphone.
table.insert(UI.Screens, {
	Name = "UI_TreadmillAd_F2R",
	Class = "ScreenGui",
	Optional = true,
	Elements = {
		{ Path = "AdCard", Class = "GuiObject" },
		{ Path = "AdCard.AdButton", Class = BUTTON },
		{ Path = "AdCard.AdButton.Label", Class = "TextLabel", Optional = true },
		{ Path = "AdCard.Timer", Class = "TextLabel" },
		{ Path = "AdCard.CloseButton", Class = BUTTON, Optional = true },
		{ Path = "AdCard.Title", Class = "TextLabel", Optional = true },
		{ Path = "AdCard.Icon", Class = "ImageLabel", Optional = true },
		{ Path = "AdCard.IconX2", Class = "TextLabel", Optional = true },
		{ Path = "AdCard.Duration", Class = "TextLabel", Optional = true },
		{ Path = "F2R_RailPC", Class = "GuiObject", Optional = true, Note = "rail du PC : AdCard y va hors tactile" },
	} :: { Element },
})

-- « WANTED » (Cantin 21/12 ; Features.WantedList, WantedController) : une copie de List.Template par intrus présent dans la
-- boutique du joueur. Enabled = false au repos, le code l'allume. Écran de Clément (DEV v2849 à v2854), facultatif (absent :
-- rien, aucun repli). Holding (il porte un de mes objets) et Cross (croix rouge, il est sorti) : cachés au repos. Attributs de
-- Clément : Template NormalSize et WideSize, éléments NormalPosition et WidePosition (affiche large quand Holding est montré).
table.insert(UI.Screens, {
	Name = "UI_Wanted",
	Class = "ScreenGui",
	Optional = true,
	Elements = {
		{ Path = "List", Class = "GuiObject" },
		{ Path = "List.Template", Class = "GuiObject", Template = true },
		{ Path = "List.Template.Avatar", Class = "ImageLabel" },
		{ Path = "List.Template.PlayerName", Class = "TextLabel" },
		{ Path = "List.Template.Holding", Class = "GuiObject" },
		{ Path = "List.Template.Cross", Class = "GuiObject" },
		{ Path = "List.Template.Holding.ItemIcon", Class = "ImageLabel", Optional = true, Note = "l'objet volé n'est pas montré" },
		{ Path = "List.Template.Holding.ItemRate", Class = "TextLabel", Optional = true, Note = "son $/s n'est pas écrit" },
		{ Path = "List.More", Class = "GuiObject", Optional = true, Note = "pas de « +N » quand toutes les affiches ne tiennent pas" },
		{ Path = "List.More.Label", Class = "TextLabel", Optional = true },
	} :: { Element },
})

-- L-1002 (Clément 22/12 ; Features.Revenge et StealWin ; TheftScreensController) : écrans d'un vol réussi entre joueurs, chez la
-- victime et chez le voleur. Facultatifs : absents, le message et la carte ITEM SECURED d'avant. Enabled = false au repos ;
-- attributs de l'écran SideGap et SmallScreenTop. Chaque texte a son ombre F2R_Shadow_<Nom>, écrite avec lui.
do
	local function theftScreen(name: string, who: string, buttons: { string }, texts: { string })
		local elements: { Element } = {
			{ Path = "Panel", Class = "GuiObject" },
			{ Path = `Panel.{who}View`, Class = "ViewportFrame", Optional = true, Note = "le portrait 2D à la place de l'avatar" },
			{ Path = `Panel.{who}Portrait`, Class = "ImageLabel", Optional = true, Note = "pas de portrait sans avatar 3D" },
			{ Path = `Panel.{who}Name`, Class = "TextLabel" },
			{ Path = "Panel.ItemIcon", Class = "ImageLabel" },
		}
		for _, text in texts do
			table.insert(elements, { Path = `Panel.{text}`, Class = "TextLabel" })
		end
		for _, button in buttons do
			table.insert(elements, { Path = `Panel.{button}`, Class = BUTTON })
		end
		table.insert(UI.Screens, { Name = name, Class = "ScreenGui", Optional = true, Elements = elements })
	end
	theftScreen("UI_Revenge", "Thief", { "Hit_GetBack", "Hit_Close" }, { "ItemName", "ItemRarity", "ItemRate", "CopyLabel", "ActionLabel", "GetBackButton.PriceText" })
	-- L-1052 (Clément 25/12 ; Features.RevengeList) : la bande des deux autres voleurs, éteinte au repos (Visible = false). Les noms de
	-- ses lignes existent aussi dans le panneau : à chercher depuis la ligne.
	local revengeElements = UI.Screens[#UI.Screens].Elements
	local alone = "un voleur à la fois"
	table.insert(revengeElements, { Path = "Panel.Others", Class = "GuiObject", Optional = true, Note = alone })
	for index = 2, 3 do
		local row = `Panel.Others.Row_{index}`
		table.insert(revengeElements, { Path = row, Class = "GuiObject", Optional = true, Note = alone })
		for _, name in { "ThiefName", "ItemRate", "GetBackButton.PriceText" } do
			table.insert(revengeElements, { Path = `{row}.{name}`, Class = "TextLabel", Optional = true, Note = alone })
		end
		table.insert(revengeElements, { Path = `{row}.ItemName`, Class = "TextLabel", Optional = true, Note = "ligne sans le nom de l'objet" })
		table.insert(revengeElements, { Path = `{row}.ItemIcon`, Class = "ImageLabel", Optional = true, Note = "ligne sans icône" })
		table.insert(revengeElements, { Path = `{row}.Hit_GetBack`, Class = BUTTON, Optional = true, Note = alone })
	end
	theftScreen("UI_StealWin", "Victim", { "Hit_Skip" }, { "ItemName", "ItemRarity", "ItemRate" })
end

-- « Roi de la colline » (Cantin 21/12 ; Features.HillEvent, HillController) : classement de la manche, une copie de List.Template
-- par joueur qui a marqué. Écran demandé à Clément, pas encore livré : facultatif (absent : rien). Enabled = false au repos.
table.insert(UI.Screens, {
	Name = "UI_Hill",
	Class = "ScreenGui",
	Optional = true,
	Elements = {
		{ Path = "Timer", Class = "TextLabel" },
		{ Path = "Status", Class = "TextLabel" },
		{ Path = "List", Class = "GuiObject" },
		{ Path = "List.Template", Class = "GuiObject", Template = true },
		{ Path = "List.Template.Rank", Class = "TextLabel" },
		{ Path = "List.Template.Avatar", Class = "ImageLabel" },
		{ Path = "List.Template.PlayerName", Class = "TextLabel" },
		{ Path = "List.Template.Score", Class = "TextLabel" },
		{ Path = "List.Template.Crown", Class = "GuiObject" },
		{ Path = "List.Template.You", Class = "GuiObject" },
	} :: { Element },
})

-- L-467 (Robux au bon moment, 15/12, Cantin) : éléments facultatifs de Clément, lus par le code quand ils sont posés.
-- UI_Displayed.Dock.Panel.MoreSlots : « +1 DISPLAY » en argent quand tous les présentoirs sont pris (DisplayedController,
-- DisplaySlotOffer) ; BB_AntiTheft.OpenNowPrice : prix Open Now du palier (UnboxController, OpenNowPriceTag).
for _, screenDef in UI.Screens do
	if screenDef.Name == "UI_Displayed" then
		table.insert(screenDef.Elements, { Path = "Dock.Panel.MoreSlots", Class = "GuiObject", Optional = true, Note = "pas d'offre « +1 DISPLAY » (L-467)" })
		table.insert(screenDef.Elements, { Path = "Dock.Panel.MoreSlots.Title", Class = "TextLabel", Optional = true, Note = "titre de l'offre « +1 DISPLAY »" })
		table.insert(screenDef.Elements, { Path = "Dock.Panel.MoreSlots.CashButton", Class = BUTTON, Optional = true, Note = "achat du présentoir suivant en argent" })
		table.insert(screenDef.Elements, { Path = "Dock.Panel.MoreSlots.CashButton.Price.Amount", Class = "TextLabel", Optional = true, Note = "prix en argent du présentoir suivant" })
	end
end
for _, billboardDef in UI.Billboards do
	if billboardDef.Name == "BB_AntiTheft" then
		table.insert(billboardDef.Elements, { Path = "OpenNowPrice", Class = "TextLabel", Optional = true, Note = "prix Open Now du palier, écrit par UnboxController (OpenNowPriceTag)" })
		table.insert(billboardDef.Elements, { Path = "RewardLabel", Class = "TextLabel", Optional = true, Note = "pas de « Your reward » au-dessus du cadeau du tuto (posé caché ; TutoGiftShown)" })
	end
end

-- L-467 (6, 7 ; 15/12) : offre du Starter Pack ouverte seule (StarterPackOfferController, StarterPackAuto) ; absent : la
-- boutique Robux sert d'écran. Clément le pose avec Enabled = false et l'attribut ScreenGroup de ses autres fenêtres.
table.insert(UI.Screens, {
	Name = "UI_StarterPack",
	Class = "ScreenGui",
	Optional = true,
	Elements = {
		{ Path = "Card" },
		{ Path = "Card.BuyButton", Class = BUTTON },
		{ Path = "Card.BuyButton.Price.Amount", Class = "TextLabel" },
		{ Path = "Card.Timer", Class = "TextLabel" },
		{ Path = "NoThanksButton", Class = BUTTON },
	} :: { Element },
})

-- L-934 (tuto v7, 16/12 ; Features.TutorialV7) : « +$X » posé sur la plaque au premier encaissement, facultatif (Clément).
for _, screenDef in UI.Screens do
	if screenDef.Name == "UI_TutorialObjective" then
		table.insert(screenDef.Elements, { Path = "ObjectiveBonus", Class = "TextLabel", Optional = true, Note = "pas de « +$X » sur la plaque au premier encaissement (tuto v7)" })
	end
end

-- L-1003 (Clément, écran validé ; Features.TutoRewardScreen) : cadeau du tuto, lu par Controllers/UI/TutoReward ; noms de
-- docs/claude/notes/2026-12-22_ecran_cadeau_tuto.md. Le code écrit textes, images et mouvements, puis remet tout à la fermeture.
-- Item et ItemShadow : attributs <ItemId> (image) et Scale_<ItemId> (leur UIScale) ; Tiles : attribut StepScale. Facultatif : sans
-- lui, ou sans l'un des éléments « message en ligne », le message d'avant.
do
	local online = "message en ligne à la place de l'écran"
	table.insert(UI.Screens, {
		Name = "UI_TutoReward",
		Class = "ScreenGui",
		Optional = true,
		Elements = {
			{ Path = "Stage", Class = "GuiObject", Optional = true, Note = online },
			{ Path = "Stage.Title", Class = "TextLabel", Optional = true, Note = online },
			{ Path = "Stage.ItemName", Class = "TextLabel", Optional = true, Note = online },
			{ Path = "Stage.Gain", Class = "TextLabel", Optional = true, Note = online },
			{ Path = "Stage.Item", Class = "ImageLabel", Optional = true, Note = online },
			{ Path = "Stage.ItemShadow", Class = "ImageLabel", Optional = true, Note = online },
			{ Path = "Stage.LockTag.Time", Class = "TextLabel", Optional = true, Note = "le temps de l'antivol n'est pas écrit" },
			{ Path = "Stage.RewardLabel", Class = "TextLabel", Optional = true, Note = "l'écran ne dit pas que c'est une récompense (TutoGiftShown)" },
			{ Path = "Stage.UnlockHint", Class = "TextLabel", Optional = true, Note = "l'écran ne dit pas quand l'objet s'ouvre (TutoGiftShown)" },
			{ Path = "Stage.OkButton", Class = BUTTON, Optional = true, Note = "le seul bouton de l'écran, sinon fermeture au bout de 8 s" },
			{ Path = "Stage.Band", Class = "GuiObject", Optional = true, Note = "le parent de BandRays s'ouvre à sa place" },
			{ Path = "Stage.BandRays", Class = "GuiObject", Optional = true, Note = "pas de rayons qui tournent dans la bande" },
			{ Path = "Stage.ObjectRays", Class = "GuiObject", Optional = true, Note = "pas de rayons qui tournent derrière l'objet" },
			{ Path = "Stage.FilmTop.Tiles", Class = "GuiObject", Optional = true, Note = "le film du haut ne défile pas" },
			{ Path = "Stage.FilmBottom.Tiles", Class = "GuiObject", Optional = true, Note = "le film du bas ne défile pas" },
			{ Path = "Stage.Separator", Class = "GuiObject", Optional = true, Note = "bonus jamais montré" },
			{ Path = "Stage.BonusLabel", Class = "GuiObject", Optional = true, Note = "bonus jamais montré" },
			{ Path = "Stage.CashPill", Class = "GuiObject", Optional = true, Note = "bonus jamais montré" },
			{ Path = "Stage.SpeedPill", Class = "GuiObject", Optional = true, Note = "bonus jamais montré" },
		} :: { Element },
	})
end

-- L-931 / L-933 (16/12 ; Features.GuardNoTurnOnGlass) : « ? » au-dessus du vigile qui a entendu la vitrine, facultatif (Clément).
table.insert(UI.Billboards, { Name = "BB_GuardSuspicious", Class = "BillboardGui", Optional = true, Elements = {} :: { Element } })

-- Protocole « Du visuel au jeu » (Cantin 16/12, docs/claude/protocole-livraison/PROTOCOLE.md, sections 2 et 3) : fiches
-- techniques des écrans pilotes, lues seulement par Contract/Controle (contrôle commun en lecture seule, en Edit ;
-- tools/ironix/contrat/). Ni le jeu ni le ContractChecker ne les lisent : une fiche n'éteint ni n'allume rien.
-- Profils d'une règle : « service » (le jeu en service en dépend : un écart bloque la livraison de ce composant),
-- « candidat » (exigé de la prochaine pose ; bloquant seulement quand le contrôle tourne en profil candidat), « propose »
-- (piste, jamais bloquante). Une règle porte sur un chemin du contrat (Path, règle Find : chaque segment parmi les
-- descendants du précédent) ou sur une famille (Under + Pattern : descendants de Under dont le nom suit le motif Lua ;
-- Child : un descendant nommé ainsi dans chacun). Un écart ne se corrige jamais en rendant un champ facultatif.
export type FicheRule = {
	Path: string?,
	Under: string?,
	Pattern: string?,
	Child: string?,
	Min: number?, -- famille : nombre minimal de cibles (0 : la famille peut manquer)
	Class: string?,
	Action: boolean?, -- vrai bouton : GuiButton, Active et Interactable vrais
	ForbiddenWords: { string }?, -- mots d'état interdits au repos dans le texte (READY…), comparés mot à mot en majuscules
	Hidden: boolean?, -- doit démarrer caché (Visible = false)
	Layout: boolean?, -- contient un UIGridLayout ou UIListLayout (UIGridStyleLayout) : cartes clonées pas superposées
	Distinct: { string }?, -- enfants (règle Find) à positions distinctes, sauf si Path contient un UIGridStyleLayout
	Profile: string, -- "service" | "candidat" | "propose"
	Owner: string, -- responsable probable d'un écart : "Clément" ou "code"
	Why: string,
}
export type FicheDynamic = { Path: string, Property: string, Writer: string, When: string, Initial: string, Source: string, Reset: string }
export type FicheAction = { Path: string, Does: string, Disabled: string }
export type FicheState = { Info: string, Shows: string, Action: string }
export type Fiche = {
	Id: string, -- ligne L- de référence (liaison)
	Screen: string, -- écran du contrat (UI.Screens), racine StarterGui/<Screen>, unique et seul actif
	Title: string,
	Reference: string, -- référence visuelle (production validée de Clément) et décision en vigueur
	Tests: string, -- parcours T- qui joue ce que l'Edit ne mesure pas
	Rules: { FicheRule },
	Dynamic: { FicheDynamic },
	Actions: { FicheAction },
	States: { FicheState },
	NotMeasured: { string },
}

local READY_WORDS = { "READY", "CLAIMED", "CLAIM" }
UI.Fiches = {
	{
		Id = "L-945",
		Screen = "UI_Rewards",
		Title = "Récompense de temps de jeu (onglet Playtime)",
		Reference = "UI_Rewards v16 de Clément (DEV) ; décisions L-904 (cases v23), L-945 et T-889 (READY! seulement quand le serveur accepte, RewardsReadyLabel)",
		Tests = "T-889 (parcours récompenses)",
		Rules = {
			{ Path = "PlaytimePage.List", Class = "ScrollingFrame", Profile = "service", Owner = "Clément", Why = "liste des cases du temps de jeu" },
			{ Path = "PlaytimePage.List.Template", Profile = "service", Owner = "Clément", Why = "modèle caché cloné par le code (une case Tier_<minutes> par palier)" },
			{ Path = "PlaytimePage.List.Template.RewardName", Profile = "service", Owner = "Clément", Why = "titre de la case, écrit par le code" },
			{ Path = "PlaytimePage.List.Template.Timer", Profile = "service", Owner = "Clément", Why = "temps restant, puis « READY! » écrit par le code" },
			{ Path = "PlaytimePage.List.Template.Claimed", Profile = "service", Owner = "Clément", Why = "coche de la case prise, montrée par le code" },
			-- L-945 : le code relit le RewardName des cases d'exemple Preview_<rang> comme titre de la case : un mot d'état y
			-- trompe le joueur (« READY! » permanent sur 15 min, 16/12). Texte de repos attendu : « 15 MIN ».
			{ Under = "PlaytimePage.List", Pattern = "^Preview_%d+$", Child = "RewardName", Min = 0, ForbiddenWords = READY_WORDS, Profile = "service", Owner = "Clément", Why = "titre relu par le code : texte de l'état de repos, jamais un état (L-945)" },
			{ Path = "PlaytimePage.List.Template.RewardName", ForbiddenWords = READY_WORDS, Profile = "candidat", Owner = "Clément", Why = "texte du modèle cloné : état de repos" },
			-- Action : le code accepte aujourd'hui un cadre (clic par InputBegan) ; un vrai bouton est demandé à la prochaine pose.
			{ Path = "PlaytimePage.List.Template.ClaimButton", Action = true, Profile = "candidat", Owner = "Clément", Why = "zone de prise d'une case prête : un vrai bouton (protocole, section 4.1)" },
			{ Under = "PlaytimePage", Pattern = "^Today_Preview_%d+$", Min = 0, Hidden = true, Profile = "candidat", Owner = "Clément", Why = "contour de la case prête : caché au repos, montré par le code" },
			{ Under = "DailyPage.Streak", Pattern = "^Day%d+$", Child = "Claimed", Min = 0, Hidden = true, Profile = "propose", Owner = "Clément", Why = "coche du jour pris : cachée au repos, montrée par le code" },
		},
		Dynamic = {
			{ Path = "PlaytimePage.List.Tier_<minutes>", Property = "(clone de Template)", Writer = "code (RewardsController)", When = "au branchement de l'écran", Initial = "aucune case : les Preview_<rang> sont retirées par le code", Source = "Config/Rewards.Playtime", Reset = "nouveau branchement : cases Tier_ reprises" },
			{ Path = "Tier_<minutes>.RewardName", Property = "Text", Writer = "code (setRowName)", When = "branchement et chaque peinture", Initial = "titre de Preview_<rang>.RewardName s'il n'est pas un état, sinon « 15 MIN » (Rewards.Texts.CardLabel)", Source = "état du serveur (attributs de RewardService)", Reset = "case prise : titre d'origine" },
			{ Path = "Tier_<minutes>.Timer", Property = "Text, Visible", Writer = "code", When = "chaque peinture", Initial = "m:ss restant ; visible seulement sur la case prête (UiMatchMockups)", Source = "temps de jeu du serveur", Reset = "case prise : vide" },
			{ Path = "Tier_<minutes>.ClaimButton / Claimed", Property = "Visible", Writer = "code", When = "chaque peinture", Initial = "cachés", Source = "état du serveur (prête, prise)", Reset = "minuit UTC : nouveau cycle" },
			{ Path = "Today_Preview_<rang>", Property = "Visible", Writer = "code (RewardsCardsV23)", When = "chaque peinture", Initial = "caché", Source = "case prête", Reset = "case prise" },
			{ Path = "F2R_Shadow_RewardName", Property = "Text", Writer = "code", When = "avec RewardName", Initial = "= RewardName", Source = "RewardName", Reset = "avec RewardName" },
		},
		Actions = {
			{ Path = "Tier_<minutes>.ClaimButton", Does = "demande au serveur la case de ce palier (RewardService décide et verse une seule fois)", Disabled = "caché hors état prêt ; refus du serveur : état relu" },
		},
		States = {
			{ Info = "profil en chargement, erreur ou donnée périmée", Shows = "état neutre, sans READY", Action = "indisponible" },
			{ Info = "délai en cours", Shows = "temps restant réel (Timer)", Action = "indisponible" },
			{ Info = "temps local à zéro, réponse attendue", Shows = "attente discrète", Action = "actualiser sans promettre" },
			{ Info = "éligibilité confirmée par le serveur", Shows = "« READY! » (Timer, contour Today_Preview)", Action = "une demande possible" },
			{ Info = "demande en cours", Shows = "état d'attente", Action = "double appui bloqué" },
			{ Info = "réclamation confirmée", Shows = "case prise (Claimed), titre d'origine", Action = "aucune seconde attribution" },
			{ Info = "refus ou réponse tardive", Shows = "état courant relu", Action = "réactivé seulement si éligible" },
		},
		NotMeasured = { "clic réel sur ClaimButton", "rendu et ombres", "téléphone (taille des cases)", "transitions du tableau des états (Play T-889)" },
	},
	{
		Id = "L-943",
		Screen = "UI_RobuxShop_v2",
		Title = "Exclusive Crate de la boutique v26 (et disposition des cartes clonées)",
		Reference = "boutique v26 de Clément (DEV, L-890, L-915) ; L-943 (boutons d'achat de la caisse) ; prix 99, 249, 799 R$ (Config/Monetization.Crate)",
		Tests = "parcours boutique (L-943 : survol puis clic sur Buy x1, x3, x10, sans finaliser)",
		Rules = {
			{ Path = "Crate", Class = "GuiObject", Profile = "service", Owner = "Clément", Why = "carte de la caisse exclusive (montrée par le code)" },
			{ Path = "Crate.BuyRow.BuyButton1", Action = true, Profile = "service", Owner = "Clément", Why = "Buy x1 : produit Crate1 (1 caisse, 99 R$)" },
			{ Path = "Crate.BuyRow.BuyButton2", Action = true, Profile = "service", Owner = "Clément", Why = "Buy x3 : produit Crate3 (3 caisses, 249 R$)" },
			{ Path = "Crate.BuyRow.BuyButton3", Action = true, Profile = "service", Owner = "Clément", Why = "Buy x10 : produit Crate10 (10 caisses, 799 R$)" },
			{ Path = "Crate.BuyRow", Distinct = { "BuyButton1", "BuyButton2", "BuyButton3" }, Profile = "service", Owner = "Clément", Why = "trois cibles distinctes, jamais superposées" },
			{ Path = "GamepassesSection.Grid", Layout = true, Profile = "service", Owner = "Clément", Why = "cartes clonées rangées (L-915 : sans layout, toutes au même endroit)" },
			{ Path = "BoostsSection.Grid", Layout = true, Profile = "service", Owner = "Clément", Why = "cartes clonées rangées (L-915)" },
			{ Path = "CashSection.Grid", Layout = true, Profile = "service", Owner = "Clément", Why = "cartes clonées rangées (L-915)" },
			{ Under = "List", Pattern = "^GridLarge$", Min = 0, Layout = true, Profile = "service", Owner = "Clément", Why = "grille v26 des grandes cartes (L-915)" },
			{ Under = "List", Pattern = "^GridWide$", Min = 0, Layout = true, Profile = "service", Owner = "Clément", Why = "grille v26 de la carte large (L-915)" },
		},
		Dynamic = {
			{ Path = "Crate", Property = "Visible", Writer = "code (RobuxShopController)", When = "branchement (caché), puis chaque ouverture", Initial = "caché jusqu'à l'ouverture", Source = "interrupteur RobuxCrate / RobuxCrateDev, chances décidées, PolicyService du serveur (PaidRandomItems)", Reset = "fermeture" },
			{ Path = "Crate.BuyRow.BuyButton<n>.Price", Property = "Text", Writer = "code", When = "ouverture et toutes les secondes écran ouvert", Initial = "texte de la maquette", Source = "prix lu chez Roblox (sinon Config/Monetization)", Reset = "aucun" },
			{ Path = "Crate.BuyRow.BuyButton<n>.Count / OldPrice", Property = "Text, Visible (OldPrice)", Writer = "code (refreshExtras)", When = "avec Price", Initial = "texte de la maquette", Source = "Monetization.Crate (Count, UnitPrice × Count)", Reset = "aucun" },
			{ Path = "Crate.Odd_<n>.Chance", Property = "Text", Writer = "code", When = "ouverture", Initial = "texte de la maquette", Source = "Monetization.Crate.Odds", Reset = "aucun" },
			{ Path = "<Section>.Grid / GridLarge / GridWide", Property = "(clones de Template)", Writer = "code", When = "ouverture", Initial = "Template caché, Preview_* d'exemple", Source = "Config/Monetization", Reset = "liste refaite si les offres changent" },
		},
		Actions = {
			{ Path = "Crate.BuyRow.BuyButton1", Does = "fenêtre d'achat Roblox du produit Crate1 (99 R$)", Disabled = "jeu TEST ou achats fermés : « Not available in test », aucune fenêtre" },
			{ Path = "Crate.BuyRow.BuyButton2", Does = "fenêtre d'achat Roblox du produit Crate3 (249 R$)", Disabled = "idem" },
			{ Path = "Crate.BuyRow.BuyButton3", Does = "fenêtre d'achat Roblox du produit Crate10 (799 R$)", Disabled = "idem" },
		},
		States = {
			{ Info = "caisse non permise (pays, interrupteur, chances absentes)", Shows = "carte cachée", Action = "aucune" },
			{ Info = "boutique ouverte, caisse permise", Shows = "trois offres distinctes avec leur prix", Action = "un appui = une fenêtre du bon produit" },
			{ Info = "boutique fermée puis rouverte", Shows = "mêmes offres", Action = "toujours une seule fenêtre par appui (aucun double branchement)" },
		},
		NotMeasured = { "clic réel et fenêtre d'achat (Play, sans finaliser)", "survol", "rendu", "téléphone (cibles de 44 px, 844 × 390)" },
	},
} :: { Fiche }

-- Clément et Cantin 22/12 (Features.PromptDynamic) : BB_Prompt, le dessin des invites E du jeu, copié par
-- PromptDynamicController (PromptDynamic/Look). Noms de Clément (L-425, tools/clement/uifx/uifx_prompt et uifx_hold). Taille
-- du billboard en Offset = sa taille au contact (Roblox : 72 px de haut) ; contenu en Scale. Le code écrit les textes, KeyIcon
-- (bouton de manette, doigt, touche spéciale), la largeur de HoldFill (0 à 1), la taille et l'opacité ; un élément caché ne
-- bouge pas le reste. Facultatif : sans lui (ou sans Action), l'aspect des invites de Roblox.
table.insert(UI.Billboards, {
	Name = "BB_Prompt",
	Class = "BillboardGui",
	Optional = true,
	Elements = {
		{ Path = "Card.Action", Class = "TextLabel" },
		{ Path = "Card.Object", Class = "TextLabel", Optional = true, Note = "le nom de l'objet n'est pas écrit" },
		{ Path = "Card.Key", Class = "TextLabel", Optional = true, Note = "la touche du clavier n'est pas écrite" },
		{ Path = "Card.KeyIcon", Class = "ImageLabel", Optional = true, Note = "ni doigt ni bouton de manette" },
		{ Path = "Card.HoldBar.HoldFill", Class = "GuiObject", Optional = true, Note = "le maintien ne se voit pas" },
	} :: { Element },
})

-- L-999 (Clément 22/12, note docs/claude/notes/2026-12-22_bandeau_objet_vole.md) : le bandeau d'un objet ramené d'un magasin
-- PNJ (UI_Escape, facultatif : sans lui, Card et Banner) et la carte d'un pack d'argent acheté (sans elle, le message).
for _, screen in UI.Screens do
	if screen.Name == "UI_Escape" then
		local note = "sans lui, l'ancien écran « ITEM SECURED »"
		table.insert(screen.Elements, { Path = "SecuredBanner", Class = "GuiObject", Optional = true, Note = note })
		for _, name in { "StyleCommon", "StyleUncommon", "StyleRare", "StyleEpic", "StyleLegendary", "StyleMythic", "StyleSecret", "Glow", "ItemIcon" } do
			table.insert(screen.Elements, { Path = `SecuredBanner.{name}`, Class = "ImageLabel", Optional = true })
		end
		for _, name in { "ItemName", "Rarity", "Income" } do
			table.insert(screen.Elements, { Path = `SecuredBanner.{name}`, Class = "TextLabel", Optional = true })
		end
	end
end
table.insert(UI.Screens, {
	Name = "UI_Obtained",
	Class = "ScreenGui",
	Optional = true,
	Elements = {
		{ Path = "Dim", Class = "GuiObject", Optional = true, Note = "la carte ne se ferme que par OkButton" },
		{ Path = "Card.Icon", Class = "ImageLabel", Optional = true, Note = "pas d'image du pack" },
		{ Path = "Card.Tag", Class = "TextLabel", Optional = true, Note = "« CASH PACK » n'est pas écrit" },
		{ Path = "Card.ItemName", Class = "TextLabel", Optional = true, Note = "le nom du pack n'est pas écrit" },
		{ Path = "Card.GainIcon", Class = "GuiObject", Optional = true, Note = "le montant est seul" },
		{ Path = "Card.Gain", Class = "TextLabel" },
		{ Path = "Card.OkButton", Class = BUTTON },
	} :: { Element },
})

-- L-1039, L-977 point 7 (Clément et Cantin 25/12 ; Controllers/UI/PackShop) : les deux petites boutiques, facultatives. Window.Packs<n> :
-- une disposition par nombre de packs, un cadre par pack, du nom de sa clé. Éteintes dans StarterGui ; aucun script.
for _, screen in {
	{ name = "UI_CashShop", keys = { "Cash720", "Cash60", "Cash10" } },
	{ name = "UI_SpeedShop", keys = { "Speed480", "Speed60", "Speed10" } },
} do
	local spec = screen.keys
	local elements: { Element } = {}
	for count = 1, #spec do
		local root = `Window.Packs{count}`
		table.insert(elements, { Path = root, Class = "GuiObject" })
		table.insert(elements, { Path = `{root}.CloseButton`, Class = BUTTON })
		table.insert(elements, { Path = `{root}.Header`, Class = "GuiObject", Optional = true, Note = "ni ce qui manque, ni pourquoi" })
		table.insert(elements, { Path = `{root}.Header.TargetImage`, Class = "ImageLabel", Optional = true, Note = "pas d'image de ce qu'il voulait" })
		for _, label in { "Need", "TargetName" } do
			table.insert(elements, { Path = `{root}.Header.{label}`, Class = "TextLabel", Optional = true, Note = "ce texte n'est pas écrit" })
		end
		for index = 1, count do
			local pack = `{root}.{spec[index]}`
			table.insert(elements, { Path = `{pack}.Effect`, Class = "TextLabel", Optional = true, Note = "le montant du pack n'est pas écrit" })
			table.insert(elements, { Path = `{pack}.BuyButton`, Class = BUTTON })
			table.insert(elements, { Path = `{pack}.BuyButton.Content.Price`, Class = "TextLabel", Optional = true, Note = "le prix en Robux n'est pas écrit" })
		end
	end
	table.insert(UI.Screens, { Name = screen.name, Class = "ScreenGui", Optional = true, Elements = elements })
end

-- L-1030 (Clément et Cantin 23/12, Features.EventTop) : événements, boosts, camion et coffre en haut au centre (EventTopController).
-- Éteint et tout caché dans StarterGui. Écran absent : les pastilles d'avant. Attributs de l'écran : ScalePhone, ScaleLarge, ScaleFull,
-- TopSmall, TopPhone, TopLarge, TopTv, MaxWidthSmall, MaxWidthPhone (nombres). Looks.<Id> (Theme_<Id>, Boost_<Id>, Truck, Van, Vault,
-- facultatif Event_<Id>) : Face, Title (UIGradient), Icon, attributs Title, Effect, WidthFull, WidthNoMutation, TitleWidth, MutationTag.
do
	local elements: { Element } = {
		{ Path = "Row", Class = "Frame" },
		{ Path = "Row.DeviceScale", Class = "UIScale" },
		{ Path = "RowHit", Class = "GuiButton" },
		{ Path = "Looks", Class = "Folder" },
	}
	local function add(root: string, class: string, names: { string })
		for _, name in names do
			table.insert(elements, { Path = `{root}.{name}`, Class = class })
		end
	end
	for _, name in { "CardFull", "CardShort", "Tile", "CardMore", "CardTarget", "StartEvent", "StartBoosts2", "StartBoosts3", "StartBoosts4", "StartBoosts5", "Recap", "LastSeconds", "ListPanel" } do
		table.insert(elements, { Path = name, Class = "Frame", Template = true })
		add(name, "UIScale", { "Pop.PopScale" })
	end
	for _, name in { "CardFull", "CardShort", "Tile", "CardTarget" } do
		add(name, "UIGradient", { "Pop.Face.Look" })
		add(name, "Frame", { "Pop.RedEdge", "Pop.RedFace" })
	end
	add("CardFull.Pop.Body", "TextLabel", { "EventTitle", "EffectText", "EventTimer", "BoostList.Template.Pop.FactorLabel" })
	add("CardFull.Pop.Body", "ImageLabel", { "EventIcon", "BoostList.Template.Pop.Icon" })
	add("CardFull.Pop.Mutation", "TextLabel", { "MutationTag", "MutationFactor" })
	add("CardShort.Pop", "TextLabel", { "FactorLabel", "EventTitle", "EventTimer" })
	add("CardShort.Pop", "ImageLabel", { "EventIcon" })
	add("Tile.Pop", "TextLabel", { "EventTimer" })
	add("Tile.Pop", "ImageLabel", { "EventIcon" })
	add("CardMore.Pop", "TextLabel", { "MoreLabel" })
	add("CardTarget.Pop", "TextLabel", { "TitleRow.EventTitle", "TitleRow.ZoneLabel", "EventTimer", "HPBar.HPText" })
	add("CardTarget.Pop", "ImageLabel", { "EventIcon" })
	add("CardTarget.Pop", "Frame", { "HPBar.Fill" })
	add("StartEvent.Pop", "TextLabel", { "EventTitle", "EventTimer", "BoostList.Template.Pop.FactorLabel", "MutationRow.EffectText", "MutationRow.MutationFactor" })
	add("StartEvent.Pop", "ImageLabel", { "EventIcon", "BoostList.Template.Pop.Icon" })
	add("StartEvent.Pop", "UIScale", { "EventIcon.PopScale", "EventTitle.PopScale", "EventTimer.PopScale", "MutationRow.PopScale", "BoostList.Template.Pop.PopScale" })
	-- L-1053 (Features.TopAnnounceV4) : annonces du 25/12, dès qu'un Looks.<Id> porte AnnounceTitle ; ses autres attributs, facultatifs :
	-- Action (« %d » = la zone), BoostLeft, AnnounceWidth ; son dégradé Announce.
	table.insert(elements, { Path = "StartEvent.Pop.TitleShadow", Class = "TextLabel", Optional = true, Note = "le titre de l'annonce sans son ombre (L-1053)" })
	table.insert(elements, { Path = "StartEvent.Pop.ActionText", Class = "TextLabel", Optional = true, Note = "l'annonce ne dit pas quoi faire (L-1053)" })
	-- Features.TutoGiftShown : Gift_<ItemId> du cadeau du tuto ; Icon et Lock (ImageLabel, sa place en parts de la case), attributs d'une
	-- annonce et LineWidth (largeur du gain).
	table.insert(elements, { Path = "Looks.Gift_Z3_Hoverboard", Class = "Folder", Optional = true, Note = "ni case ni annonce pour le cadeau du tuto (TutoGiftShown)" })
	add("StartBoosts2.Pop", "TextLabel", { "EventTitleSide" })
	for count = 2, 5 do
		local root = `StartBoosts{count}.Pop`
		add(root, "TextLabel", { "EventTitle", "EventTimer" })
		add(root, "UIScale", { "EventTitle.PopScale", "EventTimer.PopScale", "BoostList.Template.Pop.PopScale" })
		local kinds: { string } = if count <= 3 then { "SameTime", "OwnTime", "SameTimeLong", "OwnTimeLong" } else { "SameTime", "OwnTime" }
		for _, kind in kinds do
			add(`{root}.BoostList.Template.Pop.{kind}`, "TextLabel", { "FactorLabel", "BoostName" })
			add(`{root}.BoostList.Template.Pop.{kind}`, "ImageLabel", { "Icon" })
		end
	end
	add("Recap.Pop", "TextLabel", { "EventTitle", "CashGained.AmountLabel", "ItemsGained.AmountLabel" })
	add("Recap.Pop", "ImageLabel", { "EventIcon", "ItemsGained.Icon" })
	add("LastSeconds.Pop", "TextLabel", { "EventTitle", "EventNumber" })
	add("LastSeconds.Pop", "UIScale", { "EventNumber.PopScale" })
	add("ListPanel.Pop.List.Template", "TextLabel", { "BoostName", "SourceText", "EventTimer" })
	add("ListPanel.Pop.List.Template", "ImageLabel", { "Icon" })
	table.insert(UI.Screens, { Name = "UI_EventTop", Class = "ScreenGui", Optional = true, Elements = elements })
end

-- L-1029 (Clément 23/12, Features.TruckCutscene et TruckGuide) : la scène d'arrivée du camion et le repère ensuite. Facultatif :
-- sans lui, la scène se joue sans texte et la fumée reste ; le code ne construit aucun écran de remplacement.
table.insert(UI.Screens, {
	Name = "UI_TruckGuide",
	Class = "ScreenGui",
	Optional = true,
	Elements = {
		{ Path = "Scene", Class = "GuiObject" },
		{ Path = "Scene.SkipHit", Class = BUTTON },
		{ Path = "Scene.SkipLabel", Class = "TextLabel" },
		{ Path = "Scene.Banner", Class = "GuiObject" },
		{ Path = "Scene.Banner.DeviceScale", Class = "UIScale" },
		{ Path = "Scene.Banner.Pop.PopScale", Class = "UIScale" },
		{ Path = "Scene.Banner.FaceIncoming", Class = "GuiObject" },
		{ Path = "Scene.Banner.FaceCrash", Class = "GuiObject" },
		{ Path = "Scene.Banner.EventTitle", Class = "TextLabel" },
		{ Path = "Scene.Banner.EventText", Class = "TextLabel" },
		{ Path = "Scene.Prompt", Class = "GuiObject" },
		{ Path = "Scene.Prompt.DeviceScale", Class = "UIScale" },
		{ Path = "Scene.Prompt.Pop.PopScale", Class = "UIScale" },
		{ Path = "Scene.Prompt.CratesText", Class = "TextLabel" },
		{ Path = "Scene.Prompt.HitText", Class = "TextLabel" },
		{ Path = "Scene.Bat", Class = "GuiObject" },
		{ Path = "Scene.Bat.DeviceScale", Class = "UIScale" },
		{ Path = "Scene.Bat.Swing", Class = "GuiObject" },
		{ Path = "Marker", Class = "GuiObject" },
		{ Path = "Marker.DeviceScale", Class = "UIScale" },
		{ Path = "Marker.EventIcon", Class = "ImageLabel" },
		{ Path = "Marker.ZoneLabel", Class = "TextLabel" },
		{ Path = "Marker.DistanceLabel", Class = "TextLabel" },
		{ Path = "Marker.ArrowDown", Class = "ImageLabel" },
		{ Path = "Marker.ArrowSide", Class = "ImageLabel" },
	} :: { Element },
})

-- L-1004 (Clément et Cantin 22/12, Features.LoadingBreak) : la vitre de l'écran de chargement. UI_Loading vit dans
-- ReplicatedFirst (src/first/LoadingScreen), pas dans StarterGui : le ContractChecker ne la lit pas, cette fiche dit seulement
-- les noms attendus par src/first/LoadingBreak. Tout est facultatif : sans elle, l'écran se ferme sans casse.
UI.First = {
	{
		Name = "UI_Loading",
		Elements = {
			{ Path = "Root.Shards", Class = "Frame", Optional = true, Note = "pas de casse (attribut Impact : Vector2, parts du cadre)" },
			{ Path = "Root.Shards.Shard_01", Class = "ImageLabel", Optional = true, Note = "01 à 74 ; attributs Coup (1 à 3), Saisi (0 à 3), Fissure (1 ou 2)" },
			{ Path = "Root.Shards.Shard_01.Edge", Class = "GuiObject", Optional = true, Note = "pas de trait de fissure sur ce morceau" },
		} :: { Element },
	},
}

-- L-1043 (Features.NightQuests) : alarme en panne, NightQuestController ; tout est facultatif.
do
	local function screen(name: string, moments: { [string]: { string } })
		local elements: { Element } = {}
		for moment, texts in moments do
			table.insert(elements, { Path = moment, Class = "GuiObject", Optional = true, Note = `{moment} ne se montre pas` })
			for _, text in texts do
				table.insert(elements, { Path = `{moment}.{text}`, Class = "TextLabel", Optional = true, Note = `{moment} : {text} pas écrit` })
			end
		end
		table.insert(UI.Screens, { Name = name, Class = "ScreenGui", Optional = true, Elements = elements })
	end
	screen("UI_AlarmBands", { Broken = { "RewardText" }, DawnWon = { "NightText" }, DawnLost = { "KeepText", "KeepCount" } })
	screen("UI_AlarmTop", { Reminder = { "DawnTimer" }, Announce = { "OwnerLabel" }, Marker = { "OwnerLabel", "DistanceLabel" } })
	table.insert(UI.Billboards, { Name = "BB_OutOfOrder", Class = "BillboardGui", Optional = true, Elements = { { Path = "Panel.Siren", Class = "ImageLabel", Optional = true, Note = "la sirène ne clignote pas" } } })
end

-- L-980 (Features.PadFixes2412) : « B : fermer » à la manette, tant qu'une fenêtre que B ferme est ouverte (GamepadController).
table.insert(UI.Screens, {
	Name = "UI_PadHints",
	Class = "ScreenGui",
	Optional = true,
	Elements = {
		{ Path = "PadBack", Class = "GuiObject", Optional = true, Note = "« B : fermer » n'est pas montré à la manette (L-980)" },
		{ Path = "PadBack.KeyIcon", Class = "ImageLabel", Optional = true, Note = "l'image de la touche B n'est pas écrite" },
	} :: { Element },
})

-- L-1055 (Clément 22/12, validé ; docs/claude/notes/2026-12-25_admin_v16.md ; Features.AdminV16 / AdminV16Dev, Admin/PanelV16) : le
-- panneau admin v16, ordinateur et téléphone. AdminV16Needed : ce qu'il faut pour ouvrir chaque écran (Admin/PanelV16 lit cette liste) ;
-- un seul élément absent ou d'une autre classe = le panneau d'aujourd'hui. Le reste (soft) : la commande manque, l'écran s'ouvre.
UI.AdminV16Needed = {} :: { [string]: { Element } }
do
	local function element(path: string, class: string?): Element
		return { Path = path, Class = class or (if string.match(path, "Button$") then BUTTON else "GuiObject") }
	end
	local both = {
		element("StatusLabel", "TextLabel"),
		element("Header.CloseButton"),
		element("Body"),
		element("GiveSection.KindRow.ItemKindButton"),
		element("GiveSection.ChoiceList.Template", BUTTON),
		element("GiveSection.ChoiceList.Template.EntryName"),
		element("AdminAbuseSection.EventList.Template", BUTTON),
		element("AdminAbuseSection.EventList.Template.EntryName", "TextLabel"),
		element("AdminAbuseSection.EventList.Template.Selected"),
		element("AdminAbuseSection.LaunchEventButton"),
		element("AdminAbuseSection.StopEventButton"),
		element("AdminAbuseSection.ClearButton"),
		element("AdminAbuseSection.MinutesBox", "TextBox"),
		element("StatsSection.CashBox", "TextBox"),
		element("StatsSection.GiveCashButton"),
		element("StatsSection.SpeedBox", "TextBox"),
		element("StatsSection.GiveSpeedButton"),
		element("TeleportSection.ZoneList.Template", BUTTON),
		element("TitlesSection.GiveTitleButton"),
		element("TitlesSection.RemoveTitleButton"),
		element("AnnounceSection.AnnounceBox", "TextBox"),
		element("AnnounceSection.SecondsBox", "TextBox"),
		element("AnnounceSection.SendAllButton"),
		element("PollsSection.PollQuestionBox", "TextBox"),
		element("PollsSection.AnswerBox1", "TextBox"),
		element("PollsSection.AnswerBox2", "TextBox"),
		element("PollsSection.PollDurationList.Template"),
		element("PollsSection.LaunchPollButton"),
		element("MailSection.DayList.Template"),
		element("MailSection.MailList.Template"),
		element("LogSection.LogList.Template"),
		element("DangerSection.ResetList.Template"),
		element("DangerSection.ResetProfileButton"),
		element("ResetConfirm.ConfirmBox", "TextBox"),
		element("ResetConfirm.ConfirmButton"),
		element("ResetConfirm.CancelButton"),
		element("ConfirmDialog.DialogText", "TextLabel"),
		element("ConfirmDialog.DialogYesButton"),
		element("ConfirmDialog.DialogNoButton"),
	}
	for _, tab in { "Give", "Abuse", "Stats", "Announce", "Polls", "Mail", "Log", "Reset" } do
		table.insert(both, element(`Tabs.{tab}Tab`, "GuiObject"))
	end
	for _, row in { "Treadmill", "ShopLevel", "Rayons" } do
		table.insert(both, element(`BaseSection.{row}Row.{row}MinusButton`))
		table.insert(both, element(`BaseSection.{row}Row.{row}PlusButton`))
	end
	local own: { [string]: { Element } } = {
		UI_Admin_V16 = {
			element("TargetSection.PlayerList.Template", BUTTON),
			element("AdminAbuseSection.SelectAllButton"),
			element("AdminAbuseSection.FactorList.Template", BUTTON),
			element("AdminAbuseSection.FactorBox", "TextBox"),
			element("AdminAbuseSection.ScopeThisButton"),
			element("AdminAbuseSection.ScopeAllButton"),
			element("AdminAbuseSection.RunningList.Template"),
			element("AdminAbuseSection.RunningList.Template.StopButton"),
			element("AdminAbuseSection.StopAllButton"),
		},
		UI_Admin_V16_Phone = {
			element("Header.PlayerMenuButton"),
			element("Header.LiveMenuButton"),
			element("PlayerMenu.PlayerList.Template", BUTTON),
			element("LiveMenu.RunningList.Template"),
			element("LiveMenu.RunningList.Template.StopButton"),
			element("LiveMenu.StopAllButton"),
			element("PlayerMenu.PlayerSearchBox", "TextBox"),
			element("SearchRow.KindMenuButton"),
			element("PowerMenuButton"),
			element("ScopeMenuButton"),
			element("PlayerSubTabs.SubMoneyButton"),
			element("PlayerSubTabs.SubTeleportButton"),
			element("PlayerSubTabs.SubTitlesButton"),
			element("PlayerSubTabs.SubBaseButton"),
		},
	}
	local soft: { Element } = {
		element("ConfirmScrim"),
		element("ConfirmDialog.DialogTitle", "TextLabel"),
		element("ContextBar.EnvChip", "TextLabel"),
		element("PlayerList.Template.EntryName", "TextLabel"),
		element("PlayerList.Template.Selected"),
		element("GiveSection.SearchBox", "TextBox"),
		element("GiveSection.MutationButton"),
		element("GiveSection.ChoiceList.Template.ItemIcon"),
		element("GiveSection.KindRow.BoxKindButton"),
		element("GiveSection.KindRow.TrailKindButton"),
		element("GiveSection.KindRow.WeaponKindButton"),
		element("GiveSection.KindRow.GamepassKindButton"),
		element("GiveSection.KindRow.MegaKindButton"),
		element("ForceSection.ForceButton"),
		element("AdminAbuseSection.EventList.Template.StateLabel", "TextLabel"),
		element("AdminAbuseSection.EventList.Template.RowIcon", "ImageLabel"),
		element("RunningList.Template.EntryName", "TextLabel"),
		element("RunningList.Template.StateLabel", "TextLabel"),
		element("RunningList.Template.Icon", "ImageLabel"),
		element("AnnounceSection.AnnounceCount", "TextLabel"),
		element("AnnounceSection.ClearAnnounceButton"),
		element("PollsSection.PollLive.EndPollButton"),
		-- Pièces ajoutées par Clément le 25/12 au soir.
		element("PlayerList.Template.UserLabel", "TextLabel"),
		element("PlayerList.Template.Avatar", "ImageLabel"),
		element("AnnounceSection.ScopeThisButton"),
		element("AnnounceSection.ScopeThisButton.Selected"),
		element("AnnounceSection.ScopeAllButton"),
		element("AnnounceSection.ScopeAllButton.Selected"),
		element("AnnounceSection.SendAllButton.Label", "TextLabel"),
		element("GiveSection.TargetBoostSection"),
		element("GiveSection.TargetBoostSection.MegaLuckBox", "TextBox"),
		element("GiveSection.TargetBoostSection.MegaLuckButton"),
		element("GiveSection.TargetBoostSection.MegaLockBox", "TextBox"),
		element("GiveSection.TargetBoostSection.MegaLockButton"),
		element("GiveSection.TargetBoostSection.MegaForceBox", "TextBox"),
		element("GiveSection.TargetBoostSection.MegaForceButton"),
		element("GiveSection.TargetBoostSection.ClearBoostsButton"),
		element("GiveSection.TargetBoostSection.BoostStatus", "TextLabel"),
		element("WeeklyList.Template"),
		element("WeeklyList.Template.EntryName", "TextLabel"),
		element("WeeklyList.Template.HolderLabel", "TextLabel"),
		element("WeeklyList.Template.ValueLabel", "TextLabel"),
		element("WeeklyList.Template.Avatar", "ImageLabel"),
		element("WeeklyList.Template.AwardButton"),
	}
	-- Ce qu'un seul des deux écrans a (relevé du DEV v3043 : tools/ironix/bancs/adminv16-banc/place-v3043.txt).
	local ownSoft: { [string]: { Element } } = {
		UI_Admin_V16 = {
			element("AdminAbuseSection.AbuseStatus", "TextLabel"),
			element("ForceSection.WeightBox", "TextBox"),
			element("PollsSection.PollStatus", "TextLabel"),
			element("PollsSection.PollLive.PollResultList.Template"),
			element("MailSection.CountLabel", "TextLabel"),
			element("Header.RoleChip", BUTTON),
			element("TargetSection.PlayerSearchBox", "TextBox"),
			element("TitlesSection.WeeklyList"),
			element("PlayerSubTabs.SubMoneyButton"),
			element("PlayerSubTabs.SubTeleportButton"),
			element("PlayerSubTabs.SubTitlesButton"),
			element("PlayerSubTabs.SubBaseButton"),
		},
		UI_Admin_V16_Phone = {
			element("PlayerMenuButton.TargetChipLabel", "TextLabel"),
			element("PlayerMenu.WeeklyPanel.WeeklyList"),
		},
	}
	for name, elements in own do
		local needed = table.clone(both)
		table.move(elements, 1, #elements, #needed + 1, needed)
		UI.AdminV16Needed[name] = needed
		local all: { Element } = {}
		for note, list in {
			["écran v16 incomplet : le panneau d'aujourd'hui s'ouvre (L-1055)"] = needed,
			["la v16 s'ouvre sans lui (L-1055)"] = soft,
			["cet écran s'ouvre sans lui (L-1055)"] = ownSoft[name],
		} :: { [string]: { Element } } do
			for _, entry in list do
				local template = if string.match(entry.Path, "%.Template$") then true else nil
				table.insert(all, { Path = entry.Path, Class = entry.Class, Template = template, Optional = true, Note = note })
			end
		end
		table.insert(UI.Screens, { Name = name, Class = "ScreenGui", Optional = true, Elements = all })
	end
end

return UI
