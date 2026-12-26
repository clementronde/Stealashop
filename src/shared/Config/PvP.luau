--!strict
-- Vol entre joueurs et règles anti-frustration (Partie 1, sections 6, 6.1, 6.2 et 6.4).
-- Régénération de la vitrine : Balance.Window ; vitesse fixe du voleur qui porte l'objet :
-- Balance.Carry.StolenItemWalkSpeed ; batte : Bat. Règles de jeu : PvPService (serveur) et
-- PvPController (client).

local DeepFreeze = require(script.Parent.DeepFreeze)

-- Cantin (09/12, Features.DoorBreaker / DoorBreakerDev) : porte de 30 PV au lieu de 40 (voir DoorHits). Config/Features et
-- Config/ProductIds chargés s'ils sont là (bancs à liste de modules fixe, comme dans Config/SkillTree) ; sans eux : coupé.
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
local DOOR_BREAKER: boolean = (function(): boolean
	local features, productIds = optional("Features"), optional("ProductIds")
	return features.DoorBreaker == true or (features.DoorBreakerDev == true and productIds.IsDev == true)
end)()

-- Clément, Cantin (14/12, Features.StealHoldLonger / StealHoldLongerDev) : voler un joueur demande un appui deux fois plus long.
local STEAL_HOLD_LONGER: boolean = (function(): boolean
	local features, productIds = optional("Features"), optional("ProductIds")
	return features.StealHoldLonger == true or (features.StealHoldLongerDev == true and productIds.IsDev == true)
end)()

local PvP = {
	-- 6 : PV de la vitrine (porte) d'un joueur. Vague 29 (Clément, L-106 point 3 et L-098) : ils ne
	-- viennent plus des dégâts du propriétaire mais d'une base fixe par niveau de boutique (attribut
	-- StageLevel, ShopStageService), que l'arbre multiplie (Glass, Walls). V0 proposé, absent du doc :
	-- base = 50 × les dégâts conseillés de la zone du même rang (Zones[niveau].AdvisedDamage), soit
	-- 50, 500, 4 000, 30 000, 250 000 (Formulas.PlayerWindowHP) : sans arbre, un joueur du même rang
	-- la casse en 9 s environ, comme l'ancienne règle « 50 × ».
	-- Plus lu pour les portes depuis L-163 (a159, ci-dessous) : reste pour Formulas.PlayerWindowHP.
	PlayerWindowHPPerDamage = 50,
	-- L-163 (décision de Clément, 2026-11-14 au soir, avec sa correction « 40 coups ») : n'importe qui peut braquer
	-- n'importe qui. La porte d'une boutique (joueur ou bot) se casse en NOMBRE DE COUPS, le même pour tous :
	-- un coup validé = 1, quelle que soit la force du voleur ou du propriétaire (arme, aura, potion). La force ne
	-- sert plus qu'aux vitrines des magasins PNJ et aux événements. Reinforced Door (GlassThickness) ajoute des
	-- coups (Config/SkillTree). V0 à valider par Cantin :
	-- Cantin (09/12, Features.DoorBreaker) : 30 PV ; un coup compté retire les dégâts Door Breaker du frappeur (1 de base,
	-- jusqu'à 2 ; Config/SkillTree, WindowService.GetDoorDamage) ; Reinforced Door +2 par niveau (40 au plus, Cantin 21/12). Coupé : 40, comme avant.
	DoorHits = if DOOR_BREAKER then 30 else 40, -- coups de base : 8 s seul à Balance.Hit.MaxHitsPerSecond (5), hors réparation
	-- La porte encaisse au plus ce nombre de coups par seconde, tous voleurs confondus (un coup compté au plus
	-- toutes les 1/8 s) : à deux ou plus, 40 coups en 5 s environ (hors réparation). Les coups en trop sont ignorés.
	DoorMaxHitsPerSecond = 8,
	-- L-163 (Clément : la porte regagne des coups « quand personne ne frappe ») : la porte d'une boutique ne se
	-- répare (Door Repair, même pourcentage du maximum par seconde) qu'après ce délai sans aucun coup compté ;
	-- un coup l'arrête aussitôt. Un voleur seul qui frappe sans pause casse donc toujours la porte. V0 :
	DoorRepairDelay = 3,
	-- Vague 55 (a177, Cantin, 2026-11-15) : celui qui casse la porte se frappe à la batte, dehors devant elle, comme
	-- un intrus (même interdiction de KickRobCooldown s ; WindowService.IsBreaking). Casseur = un coup compté sur la
	-- porte il y a au plus BreakerMemory s, et encore à Balance.Hit.ServerMaxDistance + BreakerMargin studs au plus de
	-- la vitre. V0 :
	BreakerMemory = 3,
	BreakerMargin = 2,
	-- a177 : panneau de repérage (PvPController) posé devant la porte, côté rue, à ce nombre de studs du plan de la
	-- vitre (avant : dans le plan de la porte, donc dans le linteau). V0 :
	-- Cantin 29/11 (« les UI devant le magasin sont trop collées, on ne les voit pas bien ») : 3 → 6, V0 à juger par Clément.
	ShopPanelForward = 6,

	-- 6.1 : voler un joueur
	-- Cantin 26/12 (Features.RobberyAlertFirst) : l'alerte d'un intrus reste au moins ce temps chez le propriétaire, même s'il s'éloigne
	-- aussitôt. V0 : la durée de la sirène (8,17 s).
	AlertMinTime = 8,
	ScoutDistance = 15, -- panneau propriétaire, valeur exposée, PV de la vitrine
	-- Vague 33 (Cantin, 2026-11-13) : plus de chrono pour voler un joueur ; ne sert plus qu'au délai de
	-- reconstruction de sa porte (StealDuration + Balance.Window.RebuildDelay après la casse, au plus tôt,
	-- et pas tant qu'un intrus est dedans : WindowService, PvPService).
	StealDuration = 10,
	StealGrabTime = if STEAL_HOLD_LONGER then 2.0 else 1.0, -- 14/12 : 2 s allumé (PvPController, UnboxController, PvPService)
	StealMaxDistance = 8, -- V0 proposé, absent du doc : comme GrabItem (9.4), du voleur au présentoir

	-- 6.2, usage 1 : défense de sa boutique
	AdrenalineSpeedBonus = 0.25, -- +25 % de vitesse pour la victime jusqu'à la fin de la poursuite
	AutoEquipBatOnAlert = true,
	-- Alerte de la victime (DEV-042) : serveur TheftAlertService (Adrénaline, défenses comptées),
	-- client TheftAlertController (bannière, sirène, flèche, voleur surligné).
	AlertSirenSound = "TheftAlert_Siren", -- V0 proposé, absent du doc : Sound de Clément dans ReplicatedStorage/Assets/Sounds (DEV-051), pas encore livré

	-- 6.4 : règles anti-frustration. Décision de Cantin (2026-11-12) : plus aucune protection des
	-- boutiques, tout le monde peut voler tout le monde (ni bouclier débutant sur la boutique, ni
	-- immunité après un vol subi, ni anti-racket ; plus de coffre-fort depuis le 2026-11-15). Restent : les 3 s d'immunité aux
	-- coups de batte (Bat.HitImmunity) et le bouclier débutant sur le colis PNJ porté.
	BeginnerShieldDuration = 10 * 60, -- 10 premières minutes de jeu cumulées : son colis PNJ ne tombe pas à la batte
	-- Cantin 21/12 (Features.BeginnerRobShield / …Dev, PvPService) : 15 premières minutes de jeu cumulées : porte incassable
	-- et objets non volables, sauf s'il a déjà cassé la porte d'un autre joueur (profil, BrokePlayerDoor).
	BeginnerRobShieldDuration = 15 * 60,
	-- Défense par le propriétaire (Cantin, 2026-11-12) : un joueur frappé à la batte par le propriétaire
	-- dans sa boutique (ou en fuite avec un de ses objets), ou mort dans la boutique d'un autre, est sorti
	-- et ne peut plus voler CETTE boutique pendant ce nombre de secondes (porte et objets).
	KickRobCooldown = 60,
	-- L-605 (Clément, 03/12 : « qu'il ne puisse plus rentrer dedans pendant 30 secondes » ; Features.ShopDefenseMark /
	-- …Dev, PvPService) : durée de cette interdiction quand l'interrupteur est allumé (au lieu de KickRobCooldown).
	DefenseKickCooldown = 30,
	-- L-605 : qui frappe la porte d'une boutique est marqué sur elle (contour rouge à travers les murs chez le
	-- propriétaire, batte du propriétaire partout) pendant ce nombre de secondes après son dernier coup compté, prolongé
	-- tant qu'il est dans la boutique. V0 (même durée que le surlignage des caméras, ShopDefense / SkillTree) :
	DefenseMarkDuration = 30,
	-- L-800 a (Features.ShopAttackerMark, Services/PvP/ShopAttack) : durée de la marque (s après le dernier coup compté sur
	-- la porte, prolongée tant qu'il est dans la boutique), à la place de DefenseMarkDuration. V0 :
	-- Cantin 21/12 : 10 s (avant 20) ; toujours prolongée tant qu'il est dans la boutique (braquage en cours).
	AttackerMarkDuration = 10,
	-- L-800 b (Features.ShopDefenseFling, BatService.Fling) : projection en ragdoll de l'attaquant frappé par le propriétaire,
	-- vers l'extérieur de la parcelle. Distance = studs à plat visés (vol + glissade, freinés par Shared/RagdollCap) ;
	-- AirTime = s en l'air sur sol plat (montée de Workspace.Gravity × AirTime ÷ 2, 58,9 studs/s à 0,6 s, sous le plafond
	-- RagdollCap.MaxVerticalSpeed 60). V0 :
	DefenseFling = {
		Distance = 60,
		AirTime = 0.6,
	},
	-- Cantin 18/12 (Features.ShopHiddenWhileLoading / …Dev, Services/PvP/LoadingShield) : la boutique d'un joueur qui charge est
	-- cachée et intouchable. MinSeconds : un signal de fin de chargement (remote LoadingFinished) reçu moins de MinSeconds s après
	-- l'arrivée est refusé (V0) ; AfterSeconds : après ce signal (100 %), la boutique se voit mais reste intouchable, le temps que
	-- l'écran parte (LoadingConfig.Break : l'avatar le casse en 4,6 s ; Cantin 25/12) ; MaxSeconds : sans signal, la protection tombe
	-- ce nombre de s après que l'appareil a chargé le jeu et fini sa pub (Player.Presence Connected ; l'écran de chargement dure 45 s
	-- au plus, LoadingConfig.MaxWait) ; MaxTotalSeconds : jamais Connected, au plus tard ce nombre de s après l'arrivée (V0).
	LoadingShield = {
		MinSeconds = 3,
		AfterSeconds = 6,
		MaxSeconds = 60,
		MaxTotalSeconds = 180,
	},
}

export type PvP = typeof(PvP)

return DeepFreeze(PvP)
