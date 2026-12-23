--!strict
-- Arbre de compétences (liaison L-085 et L-096 point 2 ; note de Clément docs/claude/notes/ui-skilltree-pour-ironix.md ;
-- écran StarterGui/UI_SkillTree). Décision de Clément (2026-11-11) : il sort au lancement du MVP.
-- Prix et effets : Partie 2, section 2 (V0 du doc). Ce qui est marqué « V0 proposé, absent du doc » est à valider.
--
-- Contrat partagé entre le serveur (SkillTreeService) et le client (SkillTreeController) :
--   - sauvegarde : un niveau par Id (champ SkillTree du profil, comme Upgrades) ;
--   - le serveur pose sur le joueur l'attribut `Skill_<Id>` = niveau (0 si rien acheté), pour chaque Id ;
--   - remote BuySkill(id) (client -> serveur) : achète le niveau suivant de `id` ;
--   - une tuile est ouverte si OpensWhen est nil (les 6 autour de la tuile centrale) ou si la compétence
--     OpensWhen.Id a au moins le niveau OpensWhen.Level ;
--   - Coded = nombre de niveaux achetables aujourd'hui (effet codé) ; 0 = « Soon » : la tuile se voit, rien ne
--     s'achète. Un niveau au-delà de Coded est refusé par le serveur, même ouvert ;
--   - RequiresRebirth = n (L-173, vague 56, a183 ; V0, Clément valide) : tuile de l'anneau extérieur fermée tant
--     que le joueur n'a pas fait n renaissances (attribut `Rebirths` du Player, posé par RebirthService ; absent :
--     renaissance coupée, la tuile reste fermée). Règle commune au serveur et au client : SkillTree.NeedsRebirth.
--     Une tuile déjà achetée (niveau ≥ 1) n'est jamais refermée. Tableau proposé (List) : Curtain 1,
--     PotionTime 2, DoorGuard 3, Traps 4.
-- Labels[n] = texte de l'effet au niveau n (n = 0 possible : effet offert sans achat), pour Info.TileName
-- (« Glass ×2 ») et StatBox.NodeEffect (« ×2 ▶ ×3 »). Textes du jeu en anglais.
-- a431 (L-332, Cantin, 24/11) : chaque compétence a des Labels chiffrés à chaque niveau, tirés des vraies valeurs (Effects
-- et Config cités sur chaque ligne ; plus de « I, II » ni de « — »), et une Description (une phrase : à quoi elle sert,
-- d'après le vrai effet en jeu), écrite dans InfoPanel.NodeDesc (facultatif). Un Label n'est jamais un mot en
-- capitale (sinon il remplacerait le nom de la tuile, voir SkillTreeController.isWord). Niveau 0 sans Labels[0] :
-- « None » dans NodeEffect, le nom seul sur la tuile.

local DeepFreeze = require(script.Parent.DeepFreeze)
local Features = require(script.Parent.Features)
-- Cantin (05/12) : déguisement retiré du jeu TEST (Config/Disguise.RemovedHere ; absent d'un faux arbre de banc : non) ;
-- Cantin (10/12) : retiré aussi là où la fonction est éteinte pour ce serveur (PROD).
local DISGUISE_REMOVED: boolean = (function(): boolean
	local ok, removed = pcall(function(): boolean
		if script.Parent:FindFirstChild("Disguise") == nil then
			return false
		end
		return (require(script.Parent.Disguise) :: any).RemovedHere == true
	end)
	return ok and removed == true
end)()

-- a486 : table de l'économie à appliquer par-dessus les nombres de ce fichier (Config/Economy.Override : la table 2
-- quand elle est active). nil avec la table 1, ou sans le module (bancs à liste de modules fixe, comme dans
-- Config/Items) : les nombres écrits dans ce fichier, qui SONT la table 1, ne sont jamais remplacés.
local ECO: any = (function(): any
	local found, module = pcall(function(): any
		return script.Parent:FindFirstChild("Economy")
	end)
	if found and module ~= nil then
		local ok, result = pcall(require, module :: any)
		if ok and type(result) == "table" and type(result.Override) == "table" and type(result.Override.Version) == "number" then
			return result.Override
		end
	end
	return nil
end)()

-- a467 (L-163, A2 ; décision C2 de Cantin, 24/11) : Config/ProductIds chargé s'il est là (bancs à liste de modules
-- fixe, comme dans Config/Items) ; sans lui, IsDev faux (PROD). Lu aussi par a476 (L-374, BoxLuck).
local ProductIds: any = (function(): any
	local found, module = pcall(function(): any
		return script.Parent:FindFirstChild("ProductIds")
	end)
	if found and module ~= nil then
		local ok, result = pcall(require, module :: any)
		if ok and type(result) == "table" then
			return result
		end
	end
	return {}
end)()
-- a476 (L-374) : tuile BoxLuck achetable partout (Features.SkillBoxLuck) ou dans le jeu DEV seulement (SkillBoxLuckDev).
local BOX_LUCK: boolean = Features.SkillBoxLuck == true or (Features.SkillBoxLuckDev == true and ProductIds.IsDev == true)
-- Cantin (09/12) : porte de 30 PV, Reinforced Door +4 par niveau et tuile Door Breaker (Features.DoorBreaker, ou
-- DoorBreakerDev dans le jeu DEV ; voir le bloc après les prix). Coupé : l'arbre d'avant, tel quel.
local DOOR_BREAKER: boolean = Features.DoorBreaker == true or (Features.DoorBreakerDev == true and ProductIds.IsDev == true)
-- Cantin (10/12) : cabine d'essayage éteinte en PROD (Features.FittingRoom), allumée dans le jeu DEV (FittingRoomDev) ;
-- même lecture que Config/Disguise.On (valeur en vigueur, profil compris). Retirée de ce serveur : tuile cachée (HiddenHere).
local FITTING_ROOM: boolean = not DISGUISE_REMOVED
	and (Features.FittingRoom == true or (Features.FittingRoomDev == true and ProductIds.IsDev == true))
-- L-738 (Clément « Potion retiré du v1 », Cantin 10/12) : potions retirées de ce serveur (Config/Potions.On = false, valeur
-- en vigueur de Features.Potions ; module absent d'un faux arbre de banc : potions allumées, comme avant). Voir le bloc
-- après Door Breaker.
local POTIONS_REMOVED: boolean = (function(): boolean
	local ok, off = pcall(function(): boolean
		local module = script.Parent:FindFirstChild("Potions")
		return module ~= nil and (require(module :: any) :: any).On == false
	end)
	return ok and off == true
end)()

-- a467 (L-163, A2 ; L-373, Cameras) : les défenses de la boutique, chacune allumée partout (Features.<nom>) ou dans le
-- jeu DEV seulement (Features.<nom>Dev et Config/ProductIds.IsDev), comme ItemsV3 / ItemsV3Dev. Seule lecture de ces
-- interrupteurs : SkillTree (Coded) ; SkillTreeService, ShopDefenseService, TrapService et CameraAlertController passent
-- par SkillTree.DefenseOn.
export type DefenseSwitch = "Traps" | "Bodyguards" | "DoorGuard" | "CameraRadar" | "Cameras"

local function defenseOn(name: DefenseSwitch): boolean
	local features: any = Features
	return features[name] == true or (features[name .. "Dev"] == true and ProductIds.IsDev == true)
end

export type SkillId =
	"Walls"
	| "GlassThickness"
	| "GlassRegen"
	| "OfflineTime1" -- a481 (bloc à part, après Removed)
	| "OfflineTime2" -- a481
	| "OfflineTime" -- Cantin 09/12 (Features.SkillTreeV2) : OfflineTime1 et OfflineTime2 fusionnés
	| "Cameras"
	| "Bodyguards"
	| "PotionLuck"
	| "Curtain"
	| "DoorGuard"
	| "PotionTime"
	| "Traps"
	| "FittingRoom"
	| "BoxLuck"
	| "DoorBreaker" -- Cantin 09/12 (Features.DoorBreaker)
	| "DisplayGlass" -- Cantin 21/12 (Features.DisplayGlass)

export type Opens = { Id: SkillId, Level: number }

export type Skill = {
	Id: SkillId,
	Tile: string, -- tuile de UI_SkillTree.Tree
	HiddenHere: boolean?, -- Cantin (05/12) : tuile cachée sur ce serveur (déguisement retiré du jeu TEST)
	OldTiles: { string }?, -- anciens noms de la même tuile, acceptés pendant un renommage annoncé (contrat 2.2)
	DisplayName: string, -- début de Info.TileName et de InfoPanel.Header.NodeName (en majuscules)
	Stat: string, -- InfoPanel.StatBox.NodeStat (V0 proposé, absent du doc)
	Description: string, -- InfoPanel.NodeDesc (a431, L-332 ; V0 proposé, Cantin, 24/11)
	MaxLevel: number,
	Prices: { number }, -- Prices[n] = prix du niveau n ; vide = pas encore décidé
	Effects: { number }, -- Effects[n] = valeur au niveau n (voir chaque ligne)
	Labels: { [number]: string },
	Coded: number,
	OpensWhen: Opens?,
	RequiresRebirth: number?, -- renaissances faites pour ouvrir la tuile (L-173, V0) ; nil : aucune
	Icon: string?, -- rbxassetid de la note de Clément (l'image est déjà posée sur la tuile dans Studio)
	-- a411 : tuile pas encore livrée par Clément ; tant qu'elle manque dans UI_SkillTree, la pastille SkillTreeAlert ne
	-- s'allume pas pour cette compétence (RailAlertController).
	TileOptional: boolean?,
	-- Cantin (08/12, Features.SkillTreeBonusText) : unité du bonus écrit dans Info.Gain de la tuile ; Bonus[n] = ce texte
	-- au niveau n (0 compris), tiré d'Effects et des valeurs de base de Config (voir BONUS plus bas). Rempli à la fin du
	-- fichier, pour chaque compétence.
	BonusKind: BonusKind?,
	Bonus: { [number]: string }?,
	-- L-801 (Features.UpgradesList) : onglet de la liste UI_Upgrades, « Defense », « Attack » ou « Money » ; nil : pas
	-- dans la liste (et toujours nil coupé).
	Category: string?,
}

-- Unités du bonus (Cantin, 08/12 : « le bonus actuel de ce qu'on a acheté », dans l'unité du nœud ; niveau 0 = rien
-- d'ajouté). Voir buildBonus à la fin du fichier.
--   Hits     : coups ajoutés à la porte, Effects[n] (« +8 hits ») ;
--   Regen    : réparation ajoutée, Effects[n] − Balance.Window.RegenPerSecond, en points de % par seconde (« +1%/s ») ;
--   Seconds  : durée ajoutée au verrou offert, Effects[n] − Lock.BaseDuration (« +15s ») ;
--   Spawn    : potions plus fréquentes, 1 / Effects[n] − 1 (délai × Effects[n]) (« +25% potions ») ;
--   Duration : durée des potions, Effects[n] − 1 (« +25% time ») ;
--   Factor   : facteur de chance des colis, Effects[n] (« ×1.1 luck », comme « ×N LUCK » ailleurs dans le jeu) ;
--   Count    : pièges posés, Effects[n] (« +1 trap ») ;
--   Minutes  : temps hors ligne ajouté, Effects[n] heures (« +30 min ») ;
--   Label    : effet qui n'est pas un nombre (alerte, gardes, cabine, mur) : Labels[n], « off » au niveau 0 ;
--   Damage   : dégâts ajoutés à un coup sur la porte d'une autre boutique, Effects[n] − 1 (« +0.2 dmg » ; Door Breaker).
export type BonusKind = "Hits" | "Regen" | "Seconds" | "Spawn" | "Duration" | "Factor" | "Count" | "Minutes" | "Label" | "Damage"

local List: { Skill } = {
	{
		-- Murs de la boutique (décision de Clément du 2026-11-12, L-105 point 3 et L-106 point 2) : l'ancienne tuile
		-- ShopLevel (Partie 2 : Stand, Boutique…) devient Walls ; la boutique grandit toujours avec ses présentoirs
		-- (ShopStageService). L-163 (a159, 2026-11-14) : Walls ne touche plus aux coups de la porte (décor : la
		-- porte reste le seul passage) ; aucun effet en jeu, Effects vide. Prix : ceux de l'ancienne tuile Shop Level
		-- (Partie 2). Mur visible par niveau : ShopWallsService (attributs ShowFromWalls / HideFromWalls). Tuile
		-- d'UI : Tile_Walls, ou Tile_ShopLevel tant que Clément ne l'a pas renommée (OldTiles).
		Id = "Walls",
		BonusKind = "Label", -- Cantin 08/12 (SkillTreeBonusText)
		Tile = "Tile_Walls",
		OldTiles = { "Tile_ShopLevel" },
		DisplayName = "Walls",
		Stat = "Shop walls", -- V0 (L-163)
		-- a431 (L-332), V0 proposé (Cantin, 24/11) : décor seul (ShopWallsService), le mur n sur 4.
		Description = "Builds walls around your shop. Each level shows a new wall. Looks only.",
		MaxLevel = 4,
		Prices = { 1_300, 8_300, 120_000, 1_600_000 }, -- V0 proposé (Cantin, 20/11), avant : { 10_000, 250_000, 6_250_000, 156_000_000 }
		Effects = {},
		Labels = { "wall 1/4", "wall 2/4", "wall 3/4", "wall 4/4" }, -- a431 : avant « I » à « IV »
		Coded = 4,
		Icon = "rbxassetid://89598496809365",
	},
	{
		-- « Reinforced Door » (L-163, correction de Clément du 2026-11-14 au soir ; V0) : Effects[n] = coups ajoutés
		-- à la porte de la boutique (PvP.DoorHits = 40), +8 par niveau, 80 coups au plus (16 s seul, 10 s en groupe,
		-- hors réparation). Avant : PV × 1,5 à × 8 (Partie 2).
		Id = "GlassThickness",
		BonusKind = "Hits", -- Cantin 08/12 (SkillTreeBonusText)
		Tile = "Tile_Glass",
		DisplayName = "Reinforced Door",
		Stat = "Door hits",
		-- a431 (L-332), V0 proposé (Cantin, 24/11) : PvP.DoorHits (40) + Effects[n].
		Description = "Your shop door takes more hits before it breaks.",
		MaxLevel = 5,
		Prices = { 1_900, 9_600, 88_000, 630_000, 6_000_000 }, -- V0 proposé (Cantin, 20/11), avant : { 25_000, 300_000, 4_000_000, 50_000_000, 600_000_000 }
		Effects = { 8, 16, 24, 32, 40 },
		Labels = { [0] = "40 hits", "48 hits", "56 hits", "64 hits", "72 hits", "80 hits" }, -- a431 : unité ajoutée
		Coded = 5,
		Icon = "rbxassetid://76731488222083", -- L-1001 : icône de la planche de Clément (22/12)
	},
	{
		-- Effects[n] = réparation de la porte en part de son maximum par seconde (Partie 2 : base 3 %, +1 % par
		-- niveau). L-163 : comptée en coups (8 % de 80 = 6,4 coups par seconde), et
		-- seulement quand personne ne frappe depuis PvP.DoorRepairDelay (3) s (WindowService).
		Id = "GlassRegen",
		BonusKind = "Regen", -- Cantin 08/12 (SkillTreeBonusText)
		Tile = "Tile_GlassRegen",
		DisplayName = "Door Repair", -- V0 (L-163)
		Stat = "Door repair",
		-- a431 (L-332), V0 proposé (Cantin, 24/11) : Effects[n] du maximum par seconde, après PvP.DoorRepairDelay (3) s.
		Description = "Your door repairs itself faster once nobody has hit it for 3s.",
		MaxLevel = 5,
		Prices = { 2_600, 15_000, 100_000, 630_000, 5_000_000 }, -- V0 proposé (Cantin, 20/11), avant : { 50_000, 500_000, 5_000_000, 50_000_000, 500_000_000 }
		Effects = { 0.04, 0.05, 0.06, 0.07, 0.08 },
		Labels = { [0] = "3%/s", "4%/s", "5%/s", "6%/s", "7%/s", "8%/s" },
		Coded = 5,
		Icon = "rbxassetid://120997592155023", -- L-1001 (Clément, 22/12)
	},
	{
		-- Partie 2 : N1 alerte dès le 1er coup sur la vitrine ; N2 voleur surligné à travers les murs 30 s ;
		-- N3 flèche, distance et son jusqu'au voleur. Effects[n] = durée du surlignage (s). a408 (vague GC6, L-163, V0 de
		-- L-175 : plus aucune flèche) : N3 = voleur surligné en rouge vif et son de radar qui accélère en approchant
		-- (CameraAlertController, Config/ShopDefense.CameraRadar), relancé quand il prend un objet (ShopDefenseService) ;
		-- achetable avec Features.CameraRadar, ou CameraRadarDev en DEV (sinon 2 niveaux).
		-- a467 (L-373, Clément 25/11 : défenses reportées) : toute la tuile avec Features.Cameras, ou CamerasDev en DEV
		-- (sinon « Soon », 0 niveau).
		Id = "Cameras",
		BonusKind = "Label", -- Cantin 08/12 (SkillTreeBonusText)
		Tile = "Tile_Cameras",
		DisplayName = "Cameras",
		Stat = "Security",
		-- a431 (L-332), V0 proposé (Cantin, 24/11) : N1 alerte au 1er coup, N2 voleur surligné Effects[2] s, N3 surligné
		-- en rouge et radar (CameraAlertController).
		Description = "Warns you when someone hits your door. Level 2 shows the thief through walls, level 3 adds a radar.",
		MaxLevel = 3,
		Prices = { 980, 5_300, 100_000 }, -- V0 proposé (Cantin, 20/11), avant : { 5_000, 150_000, 5_000_000 }
		Effects = { 0, 30, 30 },
		Labels = { "hit alert", "30s x-ray", "30s radar" }, -- a431 : avant « I » à « III »
		Coded = if not defenseOn("Cameras") then 0 elseif defenseOn("CameraRadar") then 3 else 2,
		Icon = "rbxassetid://130895616275969",
	},
	{
		-- Partie 2 (MAJ 3) : agent PNJ dans la boutique ; Effects[n] = sa vitesse (à l'échelle 1). a408 (vague GC6) :
		-- ShopDefenseService, Config/ShopDefense.Bodyguard ; achetable avec Features.Bodyguards,
		-- ou BodyguardsDev en DEV (sinon « Soon »).
		Id = "Bodyguards",
		BonusKind = "Label", -- Cantin 08/12 (SkillTreeBonusText)
		Tile = "Tile_Guards",
		DisplayName = "Guards",
		Stat = "Bodyguard speed",
		-- a431 (L-332), V0 proposé (Cantin, 24/11) : un agent (ShopDefense.Bodyguard), vitesse Effects[n].
		Description = "A guard stands in your shop and chases anyone who steals from it. Each level makes him faster.",
		MaxLevel = 5,
		Prices = { 3_800, 49_000, 530_000, 7_900_000, 160_000_000 }, -- V0 proposé (Cantin, 20/11), avant : { 100_000, 2_000_000, 40_000_000, 800_000_000, 16_000_000_000 }
		Effects = { 20, 28, 36, 44, 52 },
		Labels = { "speed 20", "speed 28", "speed 36", "speed 44", "speed 52" }, -- a431 : Effects ; avant « I » à « V »
		Coded = if defenseOn("Bodyguards") then 5 else 0,
		Icon = "rbxassetid://133701105676131",
	},
	{
		-- Potions (L-085, vague 28, PotionService). Effects[n] = facteur du délai entre deux apparitions de potions
		-- (Config/Potions.SpawnEvery × Effects[n]). Prix et effets : V0 proposés, absents du doc.
		Id = "PotionLuck",
		BonusKind = "Spawn", -- Cantin 08/12 (SkillTreeBonusText)
		Tile = "Tile_PotionLuck",
		DisplayName = "Potion Luck",
		Stat = "Potion luck",
		-- a431 (L-332), V0 proposé (Cantin, 24/11) : potions 1 / Effects[n] fois plus souvent (1/0,8 = +25 %,
		-- 1/0,65 = +54 %, 1/0,5 = +100 %), arrondi à l'unité.
		Description = "Potions show up more often for you on the street.",
		MaxLevel = 3,
		Prices = { 1_700, 12_000, 150_000 }, -- V0 proposé (Cantin, 20/11), avant : { 20_000, 400_000, 8_000_000 }
		Effects = { 0.8, 0.65, 0.5 },
		Labels = { "+25% potions", "+54% potions", "+100% potions" }, -- a431 : avant « I » à « III »
		Coded = 3,
		Icon = "rbxassetid://82423065290603",
	},
	{
		-- L-163 (a159) : le rideau devient un verrou à la Brainrot (SkillTreeService, remote LockShop) : le
		-- propriétaire ferme sa boutique Lock.BaseDuration (30) s offertes, puis Effects[n] s ; ensuite
		-- Lock.Cooldown s de recharge. V0. Prix : ceux du rideau (Partie 2). Avant : rideau 30, 60, 90 s.
		Id = "Curtain",
		BonusKind = "Seconds", -- Cantin 08/12 (SkillTreeBonusText)
		Tile = "Tile_Curtain",
		DisplayName = "Lock",
		Stat = "Lock time",
		-- a431 (L-332), V0 proposé (Cantin, 24/11) : Lock.BaseDuration puis Effects[n] s, Lock.Cooldown (120) s de recharge.
		Description = "Lock your shop door so nobody can hit it. Recharges in 120s.",
		MaxLevel = 2,
		Prices = { 2_600, 27_000 }, -- V0 proposé (Cantin, 20/11), avant : { 50_000, 1_000_000 }
		Effects = { 45, 60 },
		Labels = { [0] = "30s", "45s", "60s" },
		Coded = 2,
		OpensWhen = { Id = "GlassThickness", Level = 1 },
		RequiresRebirth = 1, -- V0 (L-173) : les 30 s offertes restent sans renaissance
		Icon = "rbxassetid://135651071720087", -- L-1001 (Clément, 22/12)
	},
	{
		-- L-163 : « un garde à la porte qui repousse le voleur toutes les X s ». a408 (vague GC6) : Effects[1] = X (s) ;
		-- ShopDefenseService, Config/ShopDefense.DoorGuard ; achetable avec Features.DoorGuard,
		-- ou DoorGuardDev en DEV (sinon « Soon »).
		Id = "DoorGuard",
		BonusKind = "Label", -- Cantin 08/12 (SkillTreeBonusText)
		Tile = "Tile_DoorGuard",
		DisplayName = "Door Guard",
		Stat = "Push every", -- V0 proposé (Cantin, 23/11)
		-- a431 (L-332), V0 proposé (Cantin, 24/11) : ShopDefense.DoorGuard, une poussée toutes les Effects[1] s au plus.
		Description = "A guard outside your door pushes back anyone who attacks it.",
		MaxLevel = 1,
		Prices = { 530_000 }, -- V0 proposé (Cantin, 23/11) : le prix du niveau 3 de Guards
		Effects = { 4 }, -- V0 proposé (Cantin, 23/11) : une poussée toutes les 4 s au plus
		Labels = { "push/4s" }, -- a431 : avant « 4s »
		Coded = if defenseOn("DoorGuard") then 1 else 0,
		OpensWhen = { Id = "Bodyguards", Level = 1 },
		RequiresRebirth = 3, -- V0 (L-173)
		Icon = "rbxassetid://133701105676131",
	},
	{
		-- Potions (vague 28, PotionService). Effects[n] = facteur de la durée d'un effet de potion
		-- (Config/Potions, Duration × Effects[n]). Prix et effets : V0 proposés, absents du doc.
		Id = "PotionTime",
		BonusKind = "Duration", -- Cantin 08/12 (SkillTreeBonusText)
		Tile = "Tile_PotionTime",
		DisplayName = "Potion Time",
		Stat = "Potion time",
		-- a431 (L-332), V0 proposé (Cantin, 24/11) : Duration × Effects[n] (PotionService).
		Description = "Your potion effects last longer.",
		MaxLevel = 2,
		Prices = { 3_800, 49_000 }, -- V0 proposé (Cantin, 20/11), avant : { 100_000, 2_000_000 }
		Effects = { 1.25, 1.5 },
		Labels = { [0] = "×1", "×1.25", "×1.5" }, -- a431 : ×1 sans achat (PotionService)
		Coded = 2,
		OpensWhen = { Id = "PotionLuck", Level = 1 },
		RequiresRebirth = 2, -- V0 (L-173)
		Icon = "rbxassetid://102799696275335",
	},
	{
		-- Partie 2 (MAJ 4) : pièges derrière la vitrine. Ouvre à Walls 2 (Shop Level 2 du prototype de Clément).
		-- Vague 72 (a243, L-218 ; V0 à valider par Clément) : Effects[n] = pièges posés sur TrapSlot_01 à _0n
		-- (TrapService, genres de Config/Traps.SlotLayout) ; achetable avec Features.Traps,
		-- ou TrapsDev en DEV (sinon « Soon »).
		Id = "Traps",
		BonusKind = "Count", -- Cantin 08/12 (SkillTreeBonusText)
		Tile = "Tile_Next1",
		DisplayName = "Traps",
		Stat = "Trap slots",
		-- a431 (L-332), V0 proposé (Cantin, 24/11) : Effects[n] pièges posés (TrapService).
		Description = "Sets traps in your shop that stop thieves. One more trap each level.",
		MaxLevel = 4,
		Prices = { 27_000, 180_000, 1_100_000, 9_900_000 }, -- V0 proposé (Cantin, 20/11), avant : { 1_000_000, 10_000_000, 100_000_000, 1_000_000_000 }
		Effects = { 1, 2, 3, 4 },
		Labels = { [0] = "0 traps", "1 trap", "2 traps", "3 traps", "4 traps" }, -- a431 : unité ajoutée
		Coded = if defenseOn("Traps") then 4 else 0,
		OpensWhen = { Id = "Walls", Level = 2 },
		RequiresRebirth = 4, -- V0 (L-173)
	},
	{
		-- a476 (L-374, Clément, session de test du 25/11 : « amélioration de luck ») : chance des ouvertures de colis du
		-- joueur. Effects[n] = facteur de la chance de chaque colis qu'il ouvre (Shared/OpenLuck, StoreHeistService :
		-- Table × Event × Server × Skill), rayons de magasin et d'événement. Branche « chance » : s'ouvre après Potion Luck 1,
		-- sans renaissance. Tuile Tile_BoxLuck proposée à Clément, facultative tant qu'elle n'est pas livrée.
		-- Achetable seulement avec Features.SkillBoxLuck (ou SkillBoxLuckDev dans le jeu DEV) ; sinon « Soon », aucun effet.
		Id = "BoxLuck",
		BonusKind = "Factor", -- Cantin 08/12 (SkillTreeBonusText)
		Tile = "Tile_BoxLuck",
		TileOptional = true,
		DisplayName = "Box Luck",
		Stat = "Box luck", -- V0 proposé le 25/11 (a476)
		Description = "Boxes you open give rarer items more often.", -- V0 proposé le 25/11 (a476)
		MaxLevel = 5, -- V0 proposé le 25/11 (a476)
		Prices = { 6_000, 50_000, 450_000, 4_000_000, 35_000_000 }, -- V0 proposé le 25/11 (a476)
		Effects = { 1.1, 1.2, 1.3, 1.4, 1.5 }, -- V0 proposé le 25/11 (a476)
		Labels = { [0] = "×1", "×1.1", "×1.2", "×1.3", "×1.4", "×1.5" },
		Coded = if BOX_LUCK then 5 else 0,
		OpensWhen = { Id = "PotionLuck", Level = 1 }, -- V0 proposé le 25/11 (a476)
		Icon = "rbxassetid://136054647571033", -- L-864 : ICON_SKILL_BoxLuck publiée par Clément
		-- Placée avant FittingRoom : la cabine reste la dernière de la liste (banc a411).
	},
	{
		-- a411 (vague GC6, L-113, feuille de route MAJ 4) : cabine d'essayage. Niveau 1 = la cabine de sa boutique est
		-- débloquée (Config/Disguise, DisguiseService) ; les zones s'ouvrent ensuite avec les renaissances (zone n avec
		-- n − 1 renaissances), la tuile elle-même n'en demande aucune. Tuile Tile_FittingRoom proposée à Clément,
		-- facultative : sans elle, l'achat passe par l'écran de la cabine (DisguiseController, remote BuySkill).
		-- Achetable seulement avec Features.FittingRoom (sinon « Soon »).
		Id = "FittingRoom",
		BonusKind = "Label", -- Cantin 08/12 (SkillTreeBonusText)
		Tile = "Tile_FittingRoom",
		TileOptional = true,
		DisplayName = "Fitting Room",
		Stat = "Disguise", -- V0 proposé (Cantin, 23/11)
		-- a431 (L-332), V0 proposé (Cantin, 24/11) : Config/Disguise (Duration 60 s, dénonciation).
		Description = "Unlocks your fitting room: go undercover in a zone and report a store to the police.",
		MaxLevel = 1,
		Prices = { 50_000 }, -- V0 proposé (Cantin, 23/11), absent du doc
		Effects = { 60 }, -- s de déguisement (Config/Disguise.Duration fait foi)
		Labels = { "60s disguise" }, -- a431 : avant « 60s »
		Coded = if FITTING_ROOM then 1 else 0,
		-- Cantin (05/12) : pas de tuile dans le jeu TEST ; Cantin (10/12) : ni en PROD, ni dans un profil qui l'éteint.
		HiddenHere = DISGUISE_REMOVED,
	},
}

local ById: { [string]: Skill } = {}
for _, skill in List do
	ById[skill.Id] = skill
end

-- Anciens Id sauvegardés dans des profils, relus sous le nouvel Id au chargement (SkillTreeService ; migration
-- douce, sans changer la version du profil).
local Renamed: { [string]: SkillId } = {
	ShopLevel = "Walls", -- L-105 point 3 (2026-11-12)
}

-- Compétences retirées (vague 54, a176) : [ancien Id] = son ancienne tuile. Un niveau sauvegardé sous cet Id est
-- ignoré sans avertissement au chargement (SkillTreeService, pas de remboursement) ; la tuile, si elle est encore
-- dans UI_SkillTree, est cachée par SkillTreeController. Safe : le coffre-fort n'existe plus (Cantin, 2026-11-15).
local Removed: { [string]: string } = {
	Safe = "Tile_Next4",
}

-- a481 (Cantin, 25/11) : branche « hors ligne », 2 nœuds à +30 min de gains hors ligne chacun (4 h de base, 5 h au
-- plus ; a515 : 2 h et 3 h avec la table 2 de l'économie). Bloc à part, ajouté à la fin de List. Effects[1] = heures ajoutées au plafond (Config/Offline.SkillBonusHours) ;
-- le plafond est calculé et appliqué par le serveur seul (Config/Offline.CapHours, OfflineService), d'après le profil.
-- Achetables avec Features.SkillOfflineTime, ou SkillOfflineTimeDev dans le jeu DEV (Config/Offline.SkillsEnabled) ;
-- sinon « Soon », aucun effet. Tuiles Tile_OfflineTime1 et Tile_OfflineTime2 proposées à Clément, facultatives tant
-- qu'elles ne sont pas livrées. Prix et place : V0 proposé le 25/11 (a481), à revoir avec l'économie d'a479.
do
	-- Config/Offline chargé s'il est là (bancs à liste de modules fixe, comme ProductIds dans Config/Items) ; sans lui,
	-- les deux nœuds restent « Soon ».
	local found, module = pcall(function(): any
		return script.Parent:FindFirstChild("Offline")
	end)
	local ok, Offline: any = false, nil
	if found and module ~= nil then
		ok, Offline = pcall(require, module :: any)
	end
	local enabled = ok and type(Offline) == "table" and Offline.SkillsEnabled == true
	local bonus: number = if ok and type(Offline) == "table" and type(Offline.SkillBonusHours) == "number"
		then Offline.SkillBonusHours
		else 0.5
	-- a515 (Cantin, 27/11) : étiquettes tirées du plafond de base (Config/Offline.MaxHours : 4 h, 2 h avec la table 2 de
	-- l'économie) : « 2h max », « 2h30 max », « 3h max ».
	local base: number = if ok and type(Offline) == "table" and type(Offline.MaxHours) == "number" then Offline.MaxHours else 4
	local function hoursLabel(hours: number): string
		local whole = math.floor(hours)
		local minutes = math.floor((hours - whole) * 60 + 0.5)
		return if minutes > 0 then string.format("%dh%02d max", whole, minutes) else string.format("%dh max", whole)
	end
	local offlineSkills: { Skill } = {
		{
			Id = "OfflineTime1",
			BonusKind = "Minutes", -- Cantin 08/12 (SkillTreeBonusText)
			Tile = "Tile_OfflineTime1",
			TileOptional = true,
			DisplayName = "Offline Time", -- V0 proposé le 25/11 (a481)
			Stat = "Offline cash", -- V0 proposé le 25/11 (a481)
			Description = "Your shop keeps earning 30 more minutes while you are offline.", -- V0 proposé le 25/11 (a481)
			MaxLevel = 1,
			Prices = { 250_000 }, -- V0 proposé le 25/11 (a481)
			Effects = { bonus },
			Labels = { [0] = hoursLabel(base), hoursLabel(base + bonus) },
			Coded = if enabled then 1 else 0,
			OpensWhen = { Id = "GlassRegen", Level = 1 }, -- V0 proposé le 25/11 (a481) : tuile voisine (ancienne place de Tile_Next4)
		},
		{
			Id = "OfflineTime2",
			BonusKind = "Minutes", -- Cantin 08/12 (SkillTreeBonusText)
			Tile = "Tile_OfflineTime2",
			TileOptional = true,
			DisplayName = "Offline Time 2", -- V0 proposé le 25/11 (a481)
			Stat = "Offline cash", -- V0 proposé le 25/11 (a481)
			Description = "Your shop keeps earning 30 more minutes while you are offline.", -- V0 proposé le 25/11 (a481)
			MaxLevel = 1,
			Prices = { 2_500_000 }, -- V0 proposé le 25/11 (a481)
			Effects = { bonus },
			Labels = { [0] = hoursLabel(base + bonus), hoursLabel(base + 2 * bonus) },
			Coded = if enabled then 1 else 0,
			OpensWhen = { Id = "OfflineTime1", Level = 1 }, -- V0 proposé le 25/11 (a481)
		},
	}
	for _, skill in offlineSkills do
		table.insert(List, skill)
		ById[skill.Id] = skill
	end
end

-- a486 : prix de chaque compétence pris dans la table active de l'économie (Config/Economy, SkillPrices ; table 2 :
-- un prix garde sa valeur comptée en armes). Une compétence sans prix (Prices vide) n'y est pas.
if ECO ~= nil then
	for _, skill in List do
		if #skill.Prices > 0 then
			local prices = ECO.SkillPrices[skill.Id]
			assert(type(prices) == "table" and #prices == #skill.Prices, `Config/SkillTree : prix de {skill.Id} absents de Config/Economy`)
			skill.Prices = prices
		end
	end
end

-- Cantin (09/12, Features.DoorBreaker / DoorBreakerDev) : tuile d'attaque contre la porte des boutiques des autres joueurs.
--   - porte d'une boutique : Config/PvP.DoorHits = 30 PV (au lieu de 40) ; Reinforced Door (GlassThickness) +2 par niveau,
--     32 / 34 / 36 / 38 / 40 (Cantin 21/12), écrit en « HP » (tuile « 40 HP », détail « 30 base + 10 from upgrades »,
--     Shared/SkillTreeReadable) ; prix inchangés ; un niveau déjà acheté garde son rang, sans remboursement ;
--   - Door Breaker (Tile_DoorBreaker, facultative tant que Clément ne l'a pas livrée ; en face de Reinforced Door) :
--     5 niveaux aux prix de Reinforced Door (table active), ouverte dès le début, sans renaissance. Effects[n] = dégâts
--     d'un coup compté sur la porte d'une autre boutique (1 sans achat), quelle que soit l'arme
--     (SkillTreeService → WindowService.GetDoorDamage) ; plafond de coups par seconde de la porte inchangé.
-- Placée juste après Reinforced Door dans List, avant l'arbre révisé (qui la garde).
if DOOR_BREAKER then
	local door = ById.GlassThickness
	door.Effects = { 2, 4, 6, 8, 10 } -- Cantin 21/12 : 40 PV au plus (avant +4 par niveau, 50 au plus)
	door.Labels = { [0] = "30 HP", "32 HP", "34 HP", "36 HP", "38 HP", "40 HP" } -- unité « HP » (Cantin 09/12)
	door.Stat = "Door HP"
	-- Cantin (10/12, essai des fiches UI) : en PV, jamais en coups (avec Door Breaker, un coup retire 1 à 2 PV).
	door.Description = "Your shop door gets more HP before it breaks."
	local breaker: Skill = {
		Id = "DoorBreaker",
		BonusKind = "Damage",
		Tile = "Tile_DoorBreaker",
		TileOptional = true,
		DisplayName = "Door Breaker", -- V0 (Cantin, 09/12)
		Stat = "Door damage", -- V0 (Cantin, 09/12)
		Description = "Hit other shops' doors harder.", -- V0 (Cantin, 09/12)
		MaxLevel = 5,
		Prices = table.clone(door.Prices), -- les prix de Reinforced Door (table active)
		Effects = { 1.2, 1.4, 1.6, 1.8, 2 },
		Labels = { [0] = "1 dmg", "1.2 dmg", "1.4 dmg", "1.6 dmg", "1.8 dmg", "2 dmg" },
		Coded = 5,
		Icon = "rbxassetid://113262613203600", -- L-1001 (Clément, 22/12) : sans elle, la ligne gardait le cadenas
	}
	table.insert(List, (table.find(List, door) :: number) + 1, breaker)
	ById.DoorBreaker = breaker
end

-- Cantin 21/12 (Features.DisplayGlass, ou DisplayGlassDev dans le jeu DEV) : vitre à casser sur les objets exposés qui
-- rapportent le plus (DisplayGlassService). Niveaux et textes : Config/DisplayGlass ; prix V0 : ceux de Reinforced Door (table
-- active), comme Door Breaker. Coupé : la compétence n'existe pas.
if Features.DisplayGlass == true or (Features.DisplayGlassDev == true and ProductIds.IsDev == true) then
	local Glass = require(script.Parent.DisplayGlass)
	local door = ById.GlassThickness
	local glass: Skill = {
		Id = "DisplayGlass",
		BonusKind = "Label",
		Tile = "Tile_DisplayGlass",
		TileOptional = true,
		DisplayName = "Display Glass", -- V0
		Stat = "Protected", -- V0
		Description = "Glass covers your best items: thieves must break it first.", -- V0
		MaxLevel = #Glass.Levels,
		Prices = table.clone(door.Prices),
		Effects = table.clone(Glass.Effects),
		Labels = table.clone(Glass.Labels),
		Coded = #Glass.Levels,
	}
	table.insert(List, (table.find(List, door) :: number) + 1, glass)
	ById.DisplayGlass = glass
end

-- L-738 (Clément « Potion retiré du v1 », Cantin 10/12 ; Features.Potions) : potions retirées de ce serveur. Les tuiles
-- PotionLuck et PotionTime restent dans List (prix de Config/Economy, niveaux sauvegardés gardés sans effet) mais sont
-- cachées (HiddenHere, comme la cabine d'essayage) et jamais achetables (Coded = 0). Box Luck s'ouvrait après Potion Luck 1 :
-- elle s'ouvre alors dès le début, comme Potion Luck (une des tuiles autour du centre, OpensWhen nil). Allumées : rien ne change.
if POTIONS_REMOVED then
	for _, id in { "PotionLuck", "PotionTime" } do
		local skill = ById[id]
		skill.Coded = 0
		skill.HiddenHere = true
	end
	local boxLuck = ById.BoxLuck
	if boxLuck.OpensWhen ~= nil and boxLuck.OpensWhen.Id == "PotionLuck" then
		boxLuck.OpensWhen = ById.PotionLuck.OpensWhen
	end
end

-- Cantin (11/12, Features.ShopLock) : le verrou de la boutique, allumé sauf ShopLock = false (fichier ou
-- surcharge sans republier). Relu à chaque appel. Éteint au chargement : tuile Curtain (« Lock ») cachée et jamais
-- achetable, comme Potion Time sans potions (niveau sauvegardé gardé, sans effet) ; aucune tuile ne s'ouvre après elle.
local function lockOn(): boolean
	return (Features :: any).ShopLock ~= false
end
if not lockOn() then
	local curtain = ById.Curtain
	curtain.Coded = 0
	curtain.HiddenHere = true
end

-- L-786 point 1 (Clément 12/12 ; Features.LockNoCooldown partout, ou LockNoCooldownDev dans le jeu DEV) : plus de recharge
-- de Lock.Cooldown s après le verrou, seulement le trou de LOCK_GAP (30) s (V0) après sa fin. Relu à chaque verrou
-- (SkillTree.LockCooldown) ; la fiche Lock perd son « Recharges in 120s » au chargement.
local function lockNoCooldownOn(): boolean
	local features: any = Features
	return features.LockNoCooldown == true or (features.LockNoCooldownDev == true and ProductIds.IsDev == true)
end
if lockNoCooldownOn() then
	ById.Curtain.Description = "Lock your shop door so nobody can hit it."
end

-- Cantin (09/12, « pour l'arbre de compétences, on retire, ok » ; audit docs/claude/notes/2026-12-08_arbre-competences-audit.md,
-- sections 3 et 4, V0 en entier) : arbre révisé, allumé partout (Features.SkillTreeV2) ou dans le jeu DEV seulement
-- (SkillTreeV2Dev et ProductIds.IsDev). Coupé : l'arbre d'au-dessus, tel quel. Allumé :
--   - Walls et Cameras sortent de List (Removed : tuiles cachées) ; Refunded[Id] = leurs prix de la table active, pour le
--     remboursement unique de leurs acheteurs (SkillTreeService, au chargement du profil) ;
--   - Bodyguards et DoorGuard (jamais achetables : « Soon » partout) sortent de List, sans remboursement (Removed) ;
--   - OfflineTime1 et OfflineTime2 deviennent OfflineTime, 2 niveaux, mêmes prix (Merged : niveau = somme des anciens
--     niveaux, SkillTreeService) ; tuile Tile_OfflineTime, ou Tile_OfflineTime1 tant que Clément ne l'a pas renommée ;
--   - Traps s'ouvre après Reinforced Door (GlassThickness) 2 ; un Traps déjà acheté reste ouvert (une tuile achetée
--     n'est jamais refermée : son niveau sauvegardé est gardé tel quel) ;
--   - PlotVisuals vidé (plus bas) : décor des caméras (Stage_5/Cameras, Security, Alarm) et Stage_3/Walls suivent le
--     seul niveau de la boutique, comme le reste de son décor.
-- Les 3 places libérées au centre restent vides (aucun nœud nouveau).
local SKILL_TREE_V2: boolean = Features.SkillTreeV2 == true or (Features.SkillTreeV2Dev == true and ProductIds.IsDev == true)
local Refunded: { [string]: { number } } = {}
local Merged: { [string]: { string } } = {}
if SKILL_TREE_V2 then
	local old1, old2 = ById.OfflineTime1, ById.OfflineTime2
	local merged: Skill = {
		Id = "OfflineTime",
		BonusKind = "Minutes",
		Tile = "Tile_OfflineTime",
		OldTiles = { "Tile_OfflineTime1" }, -- tant que Clément n'a pas renommé la tuile
		TileOptional = true,
		DisplayName = "Offline Time",
		Stat = "Offline cash",
		Description = "Your shop keeps earning 30 more minutes while you are offline, per level.", -- V0 (09/12)
		MaxLevel = 2,
		Prices = { old1.Prices[1], old2.Prices[1] }, -- les prix des deux anciens nœuds (table active)
		Effects = { old1.Effects[1], old1.Effects[1] + old2.Effects[1] }, -- heures ajoutées au plafond
		Labels = { [0] = old1.Labels[0], old1.Labels[1], old2.Labels[1] },
		Coded = if old1.Coded > 0 then 2 else 0,
		OpensWhen = old1.OpensWhen,
		Icon = "rbxassetid://87205372288170", -- L-864 : ICON_SKILL_OfflineTime publiée par Clément
	}
	Merged.OfflineTime = { "OfflineTime1", "OfflineTime2" }
	for _, id in { "Walls", "Cameras" } do
		Refunded[id] = table.clone(ById[id].Prices)
	end
	local dropped = { Walls = true, Cameras = true, Bodyguards = true, DoorGuard = true, OfflineTime1 = true, OfflineTime2 = true }
	local kept: { Skill } = {}
	for _, skill in List do
		if skill.Id == "OfflineTime1" then
			table.insert(kept, merged)
		elseif not dropped[skill.Id] then
			table.insert(kept, skill)
		end
	end
	ById.Traps.OpensWhen = { Id = "GlassThickness", Level = 2 }
	table.clear(List)
	table.clear(ById)
	for _, skill in kept do
		table.insert(List, skill)
		ById[skill.Id] = skill
	end
	-- Tuiles cachées par SkillTreeController ; Id effacés par SkillTreeService après la migration (remboursement, fusion).
	Removed.Walls = "Tile_Walls"
	Removed.ShopLevel = "Tile_ShopLevel"
	Removed.Cameras = "Tile_Cameras"
	Removed.Bodyguards = "Tile_Guards"
	Removed.DoorGuard = "Tile_DoorGuard"
	Removed.OfflineTime2 = "Tile_OfflineTime2"
end

-- L-801 (Clément 12/12, UPG-001 : « une liste en 3 onglets remplace l'arbre » ; Features.UpgradesList partout, ou
-- UpgradesListDev dans le jeu DEV ; lu au chargement). Allumé (avec l'arbre révisé, SkillTreeV2) :
--   - Category par nœud de la liste (écran UI_Upgrades, UpgradesListController) : Defense (Reinforced Door, Door Repair,
--     Lock), Attack (Door Breaker), Money (Box Luck, Offline Time) ; un nœud sans Category n'est pas dans la liste ;
--   - Lock (Curtain) : 4 niveaux, 60, 90, 120 et 150 s (+30 s par niveau, 30 s offertes), sans renaissance ; prix des
--     niveaux 1 et 2 inchangés, 3 et 4 = niveaux 4 et 5 de Reinforced Door (fin de la « marche P » d'UPG-001), V0 ;
--   - Offline Time : 4 niveaux, +30 min chacun (Config/Offline.CapHours) ; prix V0 : l'ancien niveau 1, la moyenne
--     géométrique des deux anciens, l'ancien niveau 2, puis la même marche encore (arrondis à 2 chiffres) ;
--   - premières marches adoucies (L-770) de Reinforced Door, Door Breaker, Door Repair et Box Luck : niveau 2 ÷ 4,
--     niveau 3 ÷ 2 (V0, la ligne L-801 ne donne pas de facteur ; sim-v1 du 12/12, joueur moyen : 5 min de revenu =
--     28K à 5 min de jeu, 104K à 10 min, 2,6M à 30 min).
-- Coupé : l'arbre d'au-dessus, tel quel. Un niveau déjà acheté garde son rang (rien n'est remboursé).
local UPGRADES_LIST: boolean = Features.UpgradesList == true or (Features.UpgradesListDev == true and ProductIds.IsDev == true)
if UPGRADES_LIST then
	-- 2 chiffres significatifs (1.85e6 → 1.9e6).
	local function round2(value: number): number
		if value <= 0 then
			return value
		end
		local scale = 10 ^ (math.floor(math.log10(value)) - 1)
		return math.floor(value / scale + 0.5) * scale
	end
	local categories: { [string]: string } = {
		GlassThickness = "Defense",
		GlassRegen = "Defense",
		Curtain = "Defense",
		DisplayGlass = "Defense", -- Cantin 21/12 (absente si Features.DisplayGlass est coupé)
		DoorBreaker = "Attack",
		BoxLuck = "Money",
		OfflineTime = "Money",
	}
	-- 22/12 (lot defenses, Cantin : « on peut commencer à faire les défenses ») : les pièges, dans l'onglet Defense.
	local traps = ById.Traps
	if traps and defenseOn("Traps") then
		categories.Traps = "Defense"
		traps.RequiresRebirth = nil
		if Features.TrapsThiefOnly == true or (Features.TrapsThiefOnlyDev == true and ProductIds.IsDev == true) then
			traps.MaxLevel = 3 -- trois pièges (Config/Traps.SlotLayoutThief) ; un ancien niveau 4 est lu 3
			traps.Coded = 3
		end
		traps.Description = "Traps behind your door stop thieves for a moment. One more trap each level."
	end
	for id, category in categories do
		local skill = ById[id]
		if skill then
			skill.Category = category
		end
	end
	for _, id in { "GlassThickness", "DoorBreaker", "GlassRegen", "BoxLuck", "DisplayGlass" } do
		local skill = ById[id]
		if skill and #skill.Prices >= 3 then
			local prices = table.clone(skill.Prices) -- la table de Config/Economy n'est jamais changée
			prices[2] = round2(prices[2] / 4)
			prices[3] = round2(prices[3] / 2)
			skill.Prices = prices
		end
	end
	local curtain, door = ById.Curtain, ById.GlassThickness
	if curtain and door and #curtain.Prices >= 2 and #door.Prices >= 5 then
		curtain.MaxLevel = 4
		curtain.Effects = { 60, 90, 120, 150 }
		curtain.Labels = { [0] = "30s", "60s", "90s", "120s", "150s" }
		-- Niveaux 4 et 5 de Reinforced Door : l'adoucissement ci-dessus ne les touche pas.
		curtain.Prices = { curtain.Prices[1], curtain.Prices[2], door.Prices[4], door.Prices[5] }
		curtain.RequiresRebirth = nil
		if curtain.Coded > 0 then
			curtain.Coded = 4 -- verrou éteint (Features.ShopLock = false) : reste 0 et caché
		end
	end
	local offline = ById.OfflineTime
	if offline and #offline.Prices == 2 then
		local found, module = pcall(function(): any
			return script.Parent:FindFirstChild("Offline")
		end)
		local ok, settings: any = false, nil
		if found and module ~= nil then
			ok, settings = pcall(require, module :: any)
		end
		local base: number = if ok and type(settings) == "table" and type(settings.MaxHours) == "number" then settings.MaxHours else 4
		local step: number = if ok and type(settings) == "table" and type(settings.SkillBonusHours) == "number"
			then settings.SkillBonusHours
			else 0.5
		local function hoursLabel(hours: number): string
			local whole = math.floor(hours)
			local minutes = math.floor((hours - whole) * 60 + 0.5)
			return if minutes > 0 then string.format("%dh%02d max", whole, minutes) else string.format("%dh max", whole)
		end
		local p1, p2 = offline.Prices[1], offline.Prices[2]
		-- 23/12 : les niveaux 2 et 4 se déduisent du niveau 1 d'AVANT les prix du début (Economy.BeforeEarly) : L-802 ne baisse que
		-- le niveau 1 ; sinon le niveau 4 passait de 290 Qa à 890 Qa.
		local first: number = p1
		local got, before = pcall(function(): any
			return (require(script.Parent:FindFirstChild("Economy") :: any) :: any).BeforeEarly.SkillPrices.OfflineTime1[1]
		end)
		if got and type(before) == "number" then
			first = before
		end
		local middle = round2(math.sqrt(first * p2))
		offline.MaxLevel = 4
		offline.Prices = { p1, middle, p2, round2(p2 * p2 / middle) }
		offline.Effects = { step, 2 * step, 3 * step, 4 * step }
		offline.Labels = { [0] = hoursLabel(base) }
		for level = 1, 4 do
			offline.Labels[level] = hoursLabel(base + level * step)
		end
		if offline.Coded > 0 then
			offline.Coded = 4
		end
	end
end

-- Visuels de la boutique liés à une compétence (règle de Cantin du 2026-11-13) : cachés tant que le propriétaire
-- n'a pas Level dans Id, quel que soit le niveau de la boutique (ShopWallsService). Reconnus par le nom de la pièce
-- (n'importe où dans la parcelle, copies Stage_j comprises) ; une pièce peut aussi porter l'attribut
-- ShowFromSkill = "<Id>" ou "<Id> <niveau>" (ex. "Cameras", "Cameras 2"), qui passe avant son nom.
--   Cameras : Stage_5/Cameras du gabarit PLOT_Shop (5 caméras de Clément, décor du niveau 5 avant l'arbre).
--   Security et Alarm : Stage_5/Security (le digicode) et Stage_5/Alarm (le gyrophare), avec Cameras 1 comme les
--     caméras (Clément, 2026-11-14, L-137 point 1).
--   Walls : Stage_3/Walls (murs pleins et vitrines de façade), avec Walls 1 (Clément, 2026-11-14, L-137 point 3 :
--     les murs suivent la tuile Walls, pas le niveau de la boutique).
-- EveryStage = true : la pièce ne dépend pas du niveau de la boutique. Tant que la boutique est sous le niveau du
-- Stage_j qui la contient dans le gabarit, ShopStageService en pose une copie à part (dossier SkillVisuals de la
-- boutique), cachée ou montrée par ShopWallsService comme les autres ; à partir de ce niveau, c'est celle du
-- Stage_j copié.
export type PlotVisual = { Id: SkillId, Level: number, EveryStage: boolean? }
local PlotVisuals: { [string]: PlotVisual } = {
	Cameras = { Id = "Cameras", Level = 1 },
	Security = { Id = "Cameras", Level = 1 },
	Alarm = { Id = "Cameras", Level = 1 },
	-- Vague 42 (L-150 point 5, réponse (c) de Clément) : plus d'EveryStage, les murs ne se voient qu'à partir du
	-- niveau 3 de la boutique (avec Stage_3) ; Walls n'a plus d'effet en jeu sur la porte depuis L-163. EveryStage reste prêt pour des murs à la taille des niveaux 1 et 2 (réponse (a), plus tard).
	Walls = { Id = "Walls", Level = 1 },
}
if SKILL_TREE_V2 then
	table.clear(PlotVisuals) -- Cantin 09/12 (Features.SkillTreeV2) : Walls et Cameras retirés, leur décor toujours visible
end

-- Renaissances faites, lues dans l'attribut `Rebirths` du Player : entier ≥ 0, ou nil (attribut absent ou
-- illisible : renaissance coupée).
local function rebirthsOf(value: any): number?
	if type(value) ~= "number" or value ~= value or value < 0 or value == math.huge then
		return nil
	end
	return math.floor(value)
end

-- La renaissance qui ferme encore la tuile (L-173), ou nil si aucune ne la ferme. `level` = niveau acheté,
-- `rebirths` = renaissances faites (nil : renaissance coupée, toute tuile à renaissance est fermée). Une tuile
-- déjà achetée (niveau ≥ 1) reste ouverte : rien de ce qu'un joueur a acheté n'est retiré.
local function needsRebirth(skill: Skill, level: number, rebirths: number?): number?
	local needed = skill.RequiresRebirth
	if needed == nil or level >= 1 or (rebirths ~= nil and rebirths >= needed) then
		return nil
	end
	return needed
end

-- Les compétences que la renaissance numéro `rebirth` ouvre, dans l'ordre de List (L-738 : sauf une tuile cachée sur ce
-- serveur, comme Potion Time sans potions : la renaissance ne la promet pas).
local function unlockedBy(rebirth: number): { Skill }
	local list: { Skill } = {}
	for _, skill in List do
		if skill.RequiresRebirth == rebirth and skill.HiddenHere ~= true then
			table.insert(list, skill)
		end
	end
	return list
end

-- Verrou de la boutique (tuile Curtain, L-163, V0) : durée offerte sans achat, recharge après la fin du verrou,
-- et attribut de la parcelle (heure serveur de la fin du verrou ; absent = ouverte) lu par les clients.
local LOCK = {
	BaseDuration = 30,
	Cooldown = 120,
	UntilAttribute = "LockedUntil",
	ReadyAttribute = "LockReadyAt", -- attribut du Player : heure serveur où le verrou se recharge
}
-- L-786 (Features.LockNoCooldown) : trou sans verrou possible après la fin d'un verrou, à la place de Lock.Cooldown (s).
-- V0 (à confirmer par Cantin) : sans lui, un verrou relancé aussitôt rendrait la boutique imprenable. Hors de la table
-- Lock : coupé, le module reste exactement celui d'avant (banc a486) ; lu par SkillTree.LockCooldown.
local LOCK_GAP = 30
-- L-901 point 2 (Clément 14/12 ; Features.LockNoGap partout, ou LockNoGapDev dans le jeu DEV ; relu à chaque verrou) :
-- LOCK_GAP passe à 0, le verrou se relance dès sa fin, toujours à la main (SkillTreeService : invite, ou bouton au sol
-- seulement pour un personnage qui bouge).
local function lockNoGapOn(): boolean
	local features: any = Features
	return features.LockNoGap == true or (features.LockNoGapDev == true and ProductIds.IsDev == true)
end
-- L-901 point 1 (Clément 14/12, Long Lock ; Features.LongLockFactor partout, ou LongLockFactorDev dans le jeu DEV ; relu à
-- chaque appel) : facteur de la durée du verrou pour le propriétaire du gamepass FastOpen (SkillTree.LongLockFactor).
local LOCK_FACTOR = 2
-- Audit du 15/12 (Features.LockShopServerRange partout, ou LockShopServerRangeDev dans le jeu DEV ; relu à chaque demande) :
-- le serveur n'arme le verrou que pour un personnage vivant dont le HumanoidRootPart est à au plus LOCK_SERVER_RANGE studs
-- de la porte de SA boutique (Window ou ShutterButton, comme l'invite) ou d'un de ses LockButton (SkillTree.LockServerRange).
-- V0 : 20 = 12 (portée la plus large de l'invite, ShutterButton ; Window : 10) + 8 de marge pour la latence (0,2 s à 40
-- studs/s, Balance.SafeZoneSpeed dans le hub).
local LOCK_SERVER_RANGE = 20

-- Clément, précisé par Cantin (14/12) : « chaque amélioration du Lock donne plus 5 secondes ». Features.LockPlusFive partout,
-- ou LockPlusFiveDev dans le jeu DEV ; lu au chargement. Allumé : Effects[n] = Lock.BaseDuration + 5 n (35, 40 s ; la liste
-- en 4 niveaux de L-801 : 35 à 50 s) et Labels en suivent (« 35s »), donc aussi le bonus « +5s » de la tuile. Prix, recharge,
-- VIP et bouton au sol ne changent pas. Coupé : le nœud reste exactement celui d'avant (45 et 60 s).
if Features.LockPlusFive == true or (Features.LockPlusFiveDev == true and ProductIds.IsDev == true) then
	local curtain = ById.Curtain
	if curtain ~= nil then
		local effects: { number } = {}
		local labels: { [number]: string } = { [0] = `{LOCK.BaseDuration}s` }
		for level = 1, curtain.MaxLevel do
			effects[level] = LOCK.BaseDuration + 5 * level
			labels[level] = `{effects[level]}s`
		end
		curtain.Effects = effects
		curtain.Labels = labels
	end
end

-- L-941 (Cantin 16/12, lot L ; Features.LockpickSkill partout, ou LockpickSkillDev dans le jeu DEV ; lu au chargement) : la
-- tuile Box Luck devient le crochetage de l'ouverture. Même Id (BoxLuck), même tuile (Tile_BoxLuck), mêmes prix, même
-- icône (ICON_SKILL_Lockpick pas encore posée par Clément), même niveau sauvegardé : niveau 0 = pas de crochetage, niveaux 1 à
-- 5 = zones vertes de Config/Lockpick.OnOpen.SkillWindows (Reveal/OpenPick lit le niveau, côté serveur). Shared/OpenLuck.
-- SkillFactor vaut 1 (plus aucun bonus de chance) tant que LockpickOnOpen est en vigueur ; LockpickOnOpen coupé (PROD, ou
-- coupé à chaud), Box Luck s'applique comme avant : Effects (×1,1 à ×1,5) gardés, seuls nom et textes changent jusqu'au
-- prochain serveur. Nom, description et textes : V0 en anglais (agent L, 16/12). Coupé : Box Luck exactement comme avant,
-- SkillTree.LockpickSkill nil.
local LOCKPICK_SKILL: boolean = Features.LockpickSkill == true or (Features.LockpickSkillDev == true and ProductIds.IsDev == true)
local lockpickTile: Skill? = ById.BoxLuck
if LOCKPICK_SKILL and lockpickTile ~= nil then
	local pick: Skill = lockpickTile
	pick.BonusKind = "Label"
	-- Cantin (17/12, séance de tests) : « le nom est faux, faut que ça soit marqué Luck Pick dans l'upgrade ».
	pick.DisplayName = "Luck Pick"
	pick.Stat = "Luck pick"
	pick.Description = "Unlocks lock picking when you open a box: hit the green zones for more luck. Wider zones each level."
	-- Zone verte la plus étroite de la série (dernier test) à chaque niveau, lue dans Config/Lockpick (« zone 25° ») ;
	-- minuscule : jamais prise pour le nom de la tuile. Config/Lockpick absent (faux arbre d'un banc) : « level n ».
	local windows: any = (function(): any
		local found, module = pcall(function(): any
			return script.Parent:FindFirstChild("Lockpick")
		end)
		if not found or module == nil then
			return nil
		end
		local ok, result = pcall(require, module :: any)
		local list = if ok and type(result) == "table" and type(result.OnOpen) == "table" then result.OnOpen.SkillWindows else nil
		return if type(list) == "table" then list else nil
	end)()
	-- Cantin (17/12, séance de tests : « tu mets des stats réelles, les gens comprennent pas ; au 1er achat, un truc du
	-- style déverrouille, puis zone agrandie, zone encore plus agrandie… ») : textes sans chiffres, V0 en anglais (la ligne
	-- montre « avant → après » : « Locked → Unlocked », « Unlocked → Bigger zone »…). Les largeurs réelles restent dans
	-- Config/Lockpick.OnOpen.SkillWindows (lues par le serveur) ; `windows` ne sert plus qu'à vérifier qu'elles existent.
	local _ = windows
	local words: { string } = { "Unlocked", "Bigger zone", "Even bigger zone", "Huge zone", "Max zone" }
	local labels: { [number]: string } = { [0] = "Locked" }
	for level = 1, pick.MaxLevel do
		labels[level] = words[math.min(level, #words)]
	end
	pick.Labels = labels
end

-- Base sans achat : réparation Balance (RegenPerSecond, 3 %).
local SkillTree = {
	-- L-941 (Features.LockpickSkill, lu au chargement) : true = la tuile Box Luck est le crochetage ; nil coupé (module
	-- exactement celui d'avant). Lu par Shared/OpenLuck (SkillFactor à 1), SkillTreeReadable et Reveal/OpenPick.
	LockpickSkill = (if LOCKPICK_SKILL then true else nil) :: boolean?,
	List = List,
	ById = ById,
	Renamed = Renamed,
	Removed = Removed,
	-- Cantin 09/12 (Features.SkillTreeV2) : arbre révisé allumé sur ce serveur ; Refunded[Id] = prix de chaque niveau d'une
	-- compétence retirée et remboursée (Walls, Cameras) ; Merged[Id] = anciens Id fusionnés dans Id (OfflineTime). Absents
	-- (nil) quand l'interrupteur est coupé : le module est alors exactement celui d'avant (banc a486).
	V2 = (if SKILL_TREE_V2 then true else nil) :: boolean?,
	Refunded = (if SKILL_TREE_V2 then Refunded else nil) :: { [string]: { number } }?,
	Merged = (if SKILL_TREE_V2 then Merged else nil) :: { [string]: { string } }?,
	-- L-801 (Features.UpgradesList, lu au chargement) : la liste UI_Upgrades remplace l'arbre sur ce serveur ; nil coupé.
	-- ListTabs = ordre des onglets (Category de chaque nœud). Coupé, les deux sont nil : module exactement celui d'avant (a486).
	UpgradesList = (if UPGRADES_LIST then true else nil) :: boolean?,
	ListTabs = (if UPGRADES_LIST then { "Defense", "Attack", "Money" } else nil) :: { string }?,
	-- Mur visible de la boutique (ShopWallsService) : attribut de la parcelle et attributs des pièces de Clément.
	WallsLevelAttribute = "WallsLevel",
	ShowFromWalls = "ShowFromWalls",
	HideFromWalls = "HideFromWalls",
	ShowFromSkill = "ShowFromSkill", -- attribut d'une pièce de la parcelle (voir PlotVisuals)
	-- a280 (L-294 Q3) : borne haute, même écriture, exclue (« GlassThickness 2 » : cachée dès le niveau 2) ; Look_0 à Look_5.
	HideFromSkill = "HideFromSkill",
	PlotVisuals = PlotVisuals,
	SkillVisualsFolder = "SkillVisuals", -- dossier de la boutique : copies EveryStage (V0 proposé, absent du doc)
	AttributePrefix = "Skill_", -- attribut Skill_<Id> du joueur, posé par le serveur
	Lock = LOCK, -- voir LOCK, plus haut
	RootTile = "RootTile", -- tuile centrale « UPGRADES » : rien ne s'y achète
	NeverTile = "Tile_Next2", -- « ??? » qui ne s'ouvre jamais (maquette de Clément)
	-- Tuiles à renaissance (L-173, a183 ; noms proposés par Clément le 2026-11-15, adoptés ; facultatifs).
	RebirthsAttribute = "Rebirths", -- attribut du Player (RebirthService) : renaissances faites ; absent = coupée
	RequiresRebirthAttribute = "RequiresRebirth", -- attribut de la tuile, posé en jeu par SkillTreeController (Config fait foi)
	RebirthLayer = "RebirthLocked", -- calque de la tuile, à côté de Bought, Available et Locked
	RebirthLockedName = "LockedName", -- dans RebirthLocked : RebirthNameText (« REBIRTH 1 »)
	RebirthLockedLabel = "LockedLabel", -- dans RebirthLocked : RebirthLabelText (« TO UNLOCK »)
	RebirthNameText = "REBIRTH %d", -- maquette de Clément
	RebirthLabelText = "TO UNLOCK",
	-- Renaissance coupée (Features.Rebirth = false, lancement) : true, les tuiles à renaissance sont cachées
	-- (aucune promesse que le joueur ne peut pas tenir) ; false, montrées verrouillées. V0, à valider par Cantin.
	HideWhenRebirthOff = true,
	RebirthsOf = rebirthsOf,
	NeedsRebirth = needsRebirth,
	UnlockedBy = unlockedBy,
	-- a467 (L-163, A2 ; L-373) : une défense allumée ici (Features.<nom>, ou <nom>Dev dans le jeu DEV).
	-- Lue par SkillTreeService, ShopDefenseService, TrapService et CameraAlertController.
	DefenseOn = defenseOn,
	-- Cantin (11/12) : verrou de la boutique allumé (Features.ShopLock, relu à chaque appel). Lu par SkillTreeService,
	-- ShopLockController (Config/Tutorial lit Features.ShopLock lui-même).
	LockOn = lockOn,
	-- L-786 : secondes entre la fin d'un verrou et le suivant (LOCK_GAP avec Features.LockNoCooldown, sinon Lock.Cooldown),
	-- relu à chaque appel. Lu par SkillTreeService (attribut LockReadyAt).
	LockCooldown = function(): number
		if lockNoCooldownOn() then
			return if lockNoGapOn() then 0 else LOCK_GAP -- L-901 (Features.LockNoGap)
		end
		return LOCK.Cooldown
	end,
	-- L-901 (Features.LongLockFactor) : facteur de la durée du verrou du propriétaire de FastOpen (Long Lock) ; 1 coupé.
	-- Relu à chaque appel. Lu par SkillTreeService (durée) et ShopLockController (texte de l'invite).
	LongLockFactor = function(): number
		local features: any = Features
		local on = features.LongLockFactor == true or (features.LongLockFactorDev == true and ProductIds.IsDev == true)
		return if on then LOCK_FACTOR else 1
	end,
	-- Audit 15/12 (Features.LockShopServerRange) : portée serveur du verrou (studs), nil coupé (aucun contrôle de position).
	-- Relu à chaque appel. Lu par SkillTreeService (onLockShop : invite et bouton au sol ; pas LockFor, l'achat).
	LockServerRange = function(): number?
		local features: any = Features
		local on = features.LockShopServerRange == true or (features.LockShopServerRangeDev == true and ProductIds.IsDev == true)
		return if on then LOCK_SERVER_RANGE else nil
	end,
	-- L-800 d (Clément 12/12 ; Features.LockBrokenDoor partout, ou LockBrokenDoorDev dans le jeu DEV) : verrou accepté porte
	-- cassée, la porte se referme (SkillTreeService). Relu à chaque appel.
	LockBrokenDoorOn = function(): boolean
		local features: any = Features
		return features.LockBrokenDoor == true or (features.LockBrokenDoorDev == true and ProductIds.IsDev == true)
	end,
}

-- Cantin (08/12, Features.SkillTreeBonusText ; SkillTreeController écrit Bonus[niveau] dans Info.Gain de la tuile) : le
-- bonus de ce que le joueur a acheté, dans l'unité du nœud (BonusKind, plus haut). Les nombres sont ceux que le serveur
-- applique : Effects[n] (SkillTreeService.GetEffect) et les bases sans achat de Config (PvP.DoorHits n'entre pas dans un
-- ajout ; Balance.Window.RegenPerSecond pour la réparation, Lock.BaseDuration pour le verrou). Niveau 0 : rien d'ajouté,
-- « +0 » dans l'unité (« ×1 luck » pour un facteur, « off » pour un effet qui n'est pas un nombre).
do
	local regenBase: number? = (function(): number?
		local found, module = pcall(function(): any
			return script.Parent:FindFirstChild("Balance")
		end)
		if found and module ~= nil then
			local ok, result = pcall(require, module :: any)
			local window = if ok and type(result) == "table" then (result :: any).Window else nil
			if type(window) == "table" and type(window.RegenPerSecond) == "number" then
				return window.RegenPerSecond
			end
		end
		return nil
	end)()
	-- Nombre lisible : 2 décimales au plus, zéros de fin retirés (1.1, 25, 0.5).
	local function num(value: number): string
		local text = string.format("%.2f", value)
		text = string.gsub(text, "0+$", "")
		text = string.gsub(text, "%.$", "")
		return if text == "-0" then "0" else text
	end
	local function plural(count: number, word: string): string
		return if count == 1 then `+1 {word}` else `+{num(count)} {word}s`
	end
	local function bonusOf(skill: Skill, level: number): string
		local kind = skill.BonusKind or "Label"
		local effect: number? = if level >= 1 then skill.Effects[level] else nil
		if kind == "Regen" and regenBase == nil then
			kind = "Label" -- Balance absent (banc à liste de modules fixe) : la valeur écrite dans Labels
		end
		if kind == "Label" then
			local label = if level >= 1 then skill.Labels[level] else nil
			return label or "off"
		elseif kind == "Hits" then
			return `+{num(effect or 0)} {if DOOR_BREAKER then "HP" else "hits"}`
		elseif kind == "Regen" then
			return `+{num(if effect then (effect - (regenBase :: number)) * 100 else 0)}%/s`
		elseif kind == "Seconds" then
			return `+{num(if effect then effect - SkillTree.Lock.BaseDuration else 0)}s`
		elseif kind == "Spawn" then
			return `+{num(if effect and effect > 0 then math.round((1 / effect - 1) * 100) else 0)}% potions`
		elseif kind == "Duration" then
			return `+{num(if effect then math.round((effect - 1) * 100) else 0)}% time`
		elseif kind == "Factor" then
			return `×{num(effect or 1)} luck`
		elseif kind == "Damage" then
			return `+{num(if effect then effect - 1 else 0)} dmg`
		elseif kind == "Count" then
			return plural(effect or 0, "trap")
		else -- Minutes
			return `+{num(math.round((effect or 0) * 60))} min`
		end
	end
	for _, skill in List do
		local texts: { [number]: string } = {}
		for level = 0, skill.MaxLevel do
			texts[level] = bonusOf(skill, level)
		end
		skill.Bonus = texts
	end
end

export type SkillTree = typeof(SkillTree)

return DeepFreeze(SkillTree)
