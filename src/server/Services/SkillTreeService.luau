--!strict
-- SkillTreeService (vague 27, liaison L-096 point 2 ; décision de Clément du 2026-11-11 : l'arbre sort au
-- lancement) : arbre de compétences côté serveur. Contrat partagé avec le client (SkillTreeController,
-- écran UI_SkillTree) : en-tête de Config/SkillTree. Valeurs : Partie 2, section 2 (V0 du doc).
--
-- Sauvegarde : champ facultatif SkillTree du profil, [Id] = niveau acheté (Types/Profile, sans changement
-- de version). Au chargement, nettoyé : ancien Id de SkillTree.Renamed relu sous son nouvel Id (ShopLevel →
-- Walls, vague 29 ; le plus haut niveau gagne), Id retiré de SkillTree.Removed (Safe, vague 54 : le coffre-fort
-- n'existe plus) effacé sans avertissement ni remboursement, Id inconnu retiré, niveau entier borné à MaxLevel, niveau ≤ 0
-- retiré (table vide : champ retiré). Puis l'attribut `Skill_<Id>` (SkillTree.AttributePrefix) = niveau,
-- 0 compris, est posé sur le Player pour chaque Id de Config/SkillTree ; republié à chaque achat.
-- Cantin 09/12 (Features.SkillTreeV2) : avant ce nettoyage, fusion OfflineTime et remboursement unique de Walls et
-- Cameras (migrateTree, plus bas).
--
-- Remote BuySkill(id) (Net/Definitions ; Net a déjà contrôlé la forme et le débit) : achète le niveau
-- suivant. Le serveur décide tout, dans cet ordre :
--   - Id inconnu ou profil pas chargé : envoi malhonnête, ignoré sans message (une ligne en Studio) ;
--   - tuile à renaissance (L-173, a183 : RequiresRebirth de Config/SkillTree) pas encore ouverte : refus honnête
--     « Reach Rebirth n first. ». Renaissances faites = attribut `Rebirths` du Player, posé par RebirthService
--     (le serveur seul l'écrit) ; absent (renaissance coupée) : toujours refusé. Une tuile déjà achetée
--     (niveau ≥ 1) n'est pas refermée (SkillTree.NeedsRebirth) ;
--   - tuile fermée (OpensWhen : la compétence voisine n'a pas le niveau demandé), niveau maximum
--     atteint, niveau suivant au-delà de Coded ou sans prix (« Soon »), argent insuffisant au prix
--     Prices[niveau suivant] : refus honnête, Notify « Warning » en anglais ;
--   - accepté : DataService.SpendCash, niveau + 1 dans le profil, attribut republié, Notify « Success »,
--     télémétrie (genre Defense de Config/Telemetry, SKU = Id, champ « Level - n », et l'événement
--     DefenseBought), puis OnChanged. Débit et octroi dans la même exécution, sans yield.
-- Aucun lieu imposé : l'écran s'ouvre de partout (bouton du HUD).
--
-- Effets codés (Coded > 0), sur la boutique du joueur, par les points d'accroche de WindowService
-- (remplacés à l'Init, comme PvPService remplace WindowService.CanBeHit) :
--   GlassThickness  « Reinforced Door » (L-163, a159) : coups de la porte de sa boutique (PlotDoor/Window) =
--                   PvP.DoorHits (40) + Effects[niveau] (+8 par niveau, 80 au plus ; WindowService.GetPlotDoorHits).
--                   Relu à chaque tick de WindowService : l'achat compte dans les 0,1 s, à fraction égale.
--   Walls           (vague 29, L-105 point 3) le mur visible par niveau : ShopWallsService (attribut WallsLevel
--                   de la parcelle). L-163 : plus aucun effet sur la porte.
--   DoorBreaker     (Cantin 09/12, Features.DoorBreaker) dégâts de chaque coup du joueur sur la porte d'une AUTRE boutique
--                   = Effects[niveau] (1,2 à 2), 1 sans achat (WindowService.GetDoorDamage), quelle que soit l'arme. Avec
--                   l'interrupteur, GlassThickness = PvP.DoorHits (30) + Effects (+4 par niveau, 50 au plus). Coupé : un
--                   niveau sauvegardé est gardé tel quel, sans effet.
--   GlassRegen      réparation de Effects[niveau] du maximum de coups par seconde au lieu de
--                   Balance.Window.RegenPerSecond (WindowService.GetPlotRegen), en coups, quand personne ne frappe (PvP.DoorRepairDelay).
--   Curtain         verrou de la boutique (L-163, V0) : remote LockShop (sans argument, ShopLockController) ; le
--                   serveur vérifie que le joueur a une boutique, que sa porte est intacte, qu'elle n'est pas déjà
--                   verrouillée et que la recharge est finie (refus honnête : Notify « Warning »). Accepté : la
--                   porte ignore tout coup pendant Lock.BaseDuration (30) s, ou Effects[niveau] (45, 60 s ; 35, 40 s avec Features.LockPlusFive) s
--                   (WindowService.AddHitGate ; au voleur, un Notify au plus toutes les LOCK_NOTICE_INTERVAL s),
--                   attribut LockedUntil de la parcelle = fin (heure serveur), puis Lock.Cooldown (120) s de
--                   recharge après la fin (attribut LockReadyAt du Player). Verrou levé si la boutique est libérée.
--                   L-786 (Features.LockNoCooldown / …Dev) : plus de recharge, seulement LOCK_GAP (30, V0) s après la fin
--                   (SkillTree.LockCooldown, relu à chaque verrou).
--                   L-800 d (Features.LockBrokenDoor / …Dev) : accepté porte cassée ; la porte est alors refaite
--                   (WindowService.Rebuild) juste après la pose du verrou : fenêtre de vol fermée, intrus sortis (PvPService).
--                   Clément 14/12 (Features.ShopLockFloorButton / …Dev, relu à chaque contact) : le propriétaire qui touche
--                   une pièce LockButton de sa parcelle (taggée PlayerPlot, Contract/Models) fait la même demande, sans
--                   remote (onLockShop : mêmes règles) ; un autre joueur ne fait rien ; au plus une demande par joueur
--                   toutes les FLOOR_TOUCH_INTERVAL s (un pas déclenche plusieurs contacts).
--                   L-901 (Features.LongLockFactor / …Dev) : propriétaire du gamepass FastOpen (Long Lock,
--                   MonetizationService.HasPass) : durée (bonus VIP compris) × SkillTree.LongLockFactor (2).
--                   L-1043 (Features.NightQuests / …Dev) : alarme en panne (attribut AlarmBroken de la parcelle, posé la nuit
--                   par NightQuestService) : verrou gratuit refusé jusqu'à l'aube, celui qui court est levé (StopFreeLock) ; un
--                   verrou acheté (LockFor) ou posé par un admin garde son effet. Attribut absent : comme avant.
--                   L-901 (Features.LockNoGap / …Dev, avec LockNoCooldown) : trou de 0 s, verrou relancé dès sa fin, mais
--                   toujours à la main : au bouton au sol, seul un personnage qui bouge (≥ FLOOR_MIN_SPEED) compte.
--                   Audit 15/12 (Features.LockShopServerRange / …Dev) : invite et bouton au sol refusés en silence sans
--                   personnage vivant à SkillTree.LockServerRange (20) studs de la porte ou d'un LockButton (LockFor : non).
--   Cameras         (a467, L-373 : seulement avec SkillTree.DefenseOn("Cameras"), sinon aucun effet)
--                   sur chaque coup compté sur la vitrine de sa boutique (WindowService.OnHit, coups refusés
--                   par les protections exclus) : niveau 1, le propriétaire est alerté dès le 1er coup, une
--                   fois par attaque (Notify « Warning », comme l'alarme de la casse de PvPService) ; une
--                   attaque = les coups d'un même joueur sur cette vitrine à moins de ATTACK_GAP s d'écart.
--                   Niveau 2 et plus : à la même alerte, CameraSpotted(attaquant, fin) au seul propriétaire,
--                   fin = heure serveur + Effects[niveau] s (30) : CameraAlertController (client) le surligne
--                   à travers les murs. Niveau 3 (a408 ; SkillTree.DefenseOn("CameraRadar"), a467) : rouge vif et radar
--                   chez le client (CameraAlertController), CameraSpotted relancé à la prise d'un objet (ShopDefenseService).
--   Bodyguards et DoorGuard (a408) : agents de la boutique, ShopDefenseService (Config/ShopDefense).
--   PotionLuck et PotionTime (vague 28) : lus par PotionService avec GetEffect (délai entre deux potions
--                   × Effects[niveau], durée d'un effet × Effects[niveau]) ; rien à brancher ici.
--   BoxLuck         (a476, L-374 ; Features.SkillBoxLuck / SkillBoxLuckDev) : chance de chaque colis que le joueur ouvre
--                   × Effects[niveau], lue par StoreHeistService dans l'attribut Skill_BoxLuck (Shared/OpenLuck) ; rien ici.
--                   L-941 (Features.LockpickSkill / …Dev) : la même tuile devient le crochetage de l'ouverture ; le même
--                   attribut Skill_BoxLuck est lu par Reveal/OpenPick (zones vertes du niveau, 0 = pas de crochetage) ;
--                   rien ici non plus (aucune écriture nouvelle, même profil).
-- Les compétences « Soon » (Coded = 0) n'ont aucun effet.
--
-- API (serveur) :
--   SkillTreeService.GetLevel(player, id) -> number      niveau acheté (0 sans profil ou Id inconnu)
--   SkillTreeService.GetEffect(player, id) -> number?    Effects[niveau] ; nil au niveau 0
--   SkillTreeService.OnChanged(listener) -> déconnexion
--       listener(player, id, level) après chaque achat accepté (niveau atteint), attribut déjà publié.
--
-- Tester dans Studio (barre de commande serveur ; hors de Studio, l'attribut n'est pas écouté) :
--   workspace:SetAttribute("SkillTest", "<joueur> cash 1000000")   ajoute de l'argent (joueur = nom ou UserId)
--   workspace:SetAttribute("SkillTest", "<joueur> Cameras 2")      met une compétence à ce niveau (borné)
--   workspace:SetAttribute("SkillTest", "<joueur> reset")          remet tout l'arbre à 0

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage.Shared
local Balance = require(Shared.Config.Balance)
local PvP = require(Shared.Config.PvP)
local SkillTree = require(Shared.Config.SkillTree)
local Format = require(Shared.Format)
local CashShort = require(Shared.CashShort) -- Cantin 24/12 (Features.CashShortOffer)
local Net = require(Shared.Net.Net)
local ProfileTypes = require(Shared.Types.Profile)
local LiveFeatures = require(Shared.LiveFeatures) -- Features.ShopLockFloorButton (bouton au sol du verrou)

local DataService = require(script.Parent.DataService)
local PlotService = require(script.Parent.PlotService)
local TelemetryService = require(script.Parent.TelemetryService)
local WindowService = require(script.Parent.WindowService)

type Data = ProfileTypes.Data
type Skill = SkillTree.Skill
type ChangedListener = (player: Player, id: string, level: number) -> ()

-- Une attaque en cours sur la vitrine d'un propriétaire, par attaquant (Cameras).
type Attack = {
	LastHit: number, -- os.clock() du dernier coup compté
}

-- V0 proposé, absent du doc : deux coups du même joueur à plus de ATTACK_GAP s d'écart = deux attaques
-- (une vitrine se répare entièrement en 33 s au plus, à 3 %/s).
local ATTACK_GAP = 30
local OWNER_ATTRIBUTE = "OwnerUserId" -- posé par PlotService sur la parcelle (lu aussi par WindowService)
local PLOT_TAG = "PlayerPlot" -- bouton au sol du verrou (Contract/Tags)
local TEST_ATTRIBUTE = "SkillTest"
-- Genre et événement de télémétrie (Config/Telemetry) : les compétences codées sont des défenses de boutique.
local TELEMETRY_KIND = "Defense"
local TELEMETRY_EVENT = "DefenseBought"

-- Messages lus par le joueur (Notify), en anglais (L-036). V0 proposés, absents du doc.
local MESSAGES = {
	Locked = "Locked: get %s level %d first.",
	RebirthLocked = "Locked: reach Rebirth %d first.", -- L-173, V0
	Max = "%s is already at max level.",
	Soon = "%s: coming soon!",
	NotEnoughCash = "Not enough cash: %s needed.",
	Bought = "%s upgraded: %s!",
	CameraAlert = "Your cameras spotted %s hitting your shop door!",
	-- Verrou (L-163, V0)
	LockDone = "Shop locked for %ds!",
	LockNoShop = "You need a shop to lock it.",
	LockBroken = "Your door is broken: you can't lock it now!",
	LockActive = "Your shop is already locked.",
	LockCooldown = "Lock recharging: %ds left.",
	LockAlarm = "Your alarm is broken: no lock until dawn!", -- L-1043, V0
	LockedDoor = "This shop is locked! Opens in %ds.",
}
-- V0 : au plus un message « shop locked » par voleur toutes les LOCK_NOTICE_INTERVAL s.
local LOCK_NOTICE_INTERVAL = 2

local IS_STUDIO = RunService:IsStudio()

local SkillTreeService = {}

local changedListeners: { ChangedListener } = {}
local attacks: { [Player]: { [Player]: Attack } } = {} -- [propriétaire][attaquant]
local lockNoticeAt: { [Player]: number } = {} -- verrou : os.clock() du dernier message à ce voleur
local lockTokens: { [Model]: number } = {} -- verrou : change à chaque verrou ou levée (périme l'ancien délai)

local function log(message: string)
	if IS_STUDIO then
		print(`[SkillTreeService] {message}`)
	end
end

-- Refus d'un envoi malhonnête : rien pour le joueur, une ligne en Studio.
local function reject(player: Player, id: string, reason: string)
	if IS_STUDIO then
		warn(`[SkillTreeService] {player.Name} → BuySkill(« {id} ») refusé : {reason}`)
	end
end

local function notify(player: Player, message: string, kind: string)
	local ok, err = pcall(function()
		Net.Server.Notify:Fire(player, message, kind)
	end)
	if not ok then
		warn(`[SkillTreeService] Notify vers {player.Name} : {err}`)
	end
end

------------------------------------------------------------------------------
-- Niveaux
------------------------------------------------------------------------------

-- Niveau sauvegardé, borné (0 si absent ou illisible).
local function levelIn(data: Data, skill: Skill): number
	local tree = data.SkillTree
	local value = if tree then tree[skill.Id] else nil
	if type(value) ~= "number" or value ~= value then
		return 0
	end
	return math.clamp(math.floor(value), 0, skill.MaxLevel)
end

local function isOpen(data: Data, skill: Skill): boolean
	local opens = skill.OpensWhen
	if opens == nil then
		return true
	end
	local neighbour = SkillTree.ById[opens.Id]
	return neighbour ~= nil and levelIn(data, neighbour) >= opens.Level
end

local function publish(player: Player, data: Data)
	for _, skill in SkillTree.List do
		local name = SkillTree.AttributePrefix .. skill.Id
		local level = levelIn(data, skill)
		if player:GetAttribute(name) ~= level then
			player:SetAttribute(name, level)
		end
	end
end

------------------------------------------------------------------------------
-- Arbre révisé (Cantin 09/12, Features.SkillTreeV2 ; audit docs/claude/notes/2026-12-08_arbre-competences-audit.md,
-- section 4), au chargement du profil, avant le nettoyage (sanitize) :
--   - fusion (SkillTree.Merged) : OfflineTime = OfflineTime1 + OfflineTime2 (0 ou 1 chacun), borné à 2, sans perte ;
--     si OfflineTime est déjà là, le plus haut gagne ; les anciens Id sont effacés. Rien à rembourser ;
--   - remboursement unique (SkillTree.Refunded : Walls, Cameras ; ShopLevel relu comme Walls, SkillTree.Renamed) :
--     somme des Prices[1..niveau] de la table active (celle du profil : DataService l'y a mis avant les écouteurs du
--     chargement), puis les Id sont effacés et l'argent versé dans la même exécution, sans yield : une sauvegarde voit
--     les deux ou aucun, et un Id effacé ne rembourse plus jamais. DataService.AddCash refusé : les Id sont remis,
--     sanitize les garde, nouvel essai au chargement suivant. Notify « Refund: $X for removed upgrades »
--     (REFUND_NOTICE_DELAY s plus tard, le temps que le client écoute), télémétrie SkillRefund (SKU = Id, une par Id) ;
--   - Bodyguards, DoorGuard (jamais achetables) : SkillTree.Removed, effacés par sanitize sans remboursement.
-- Coupé : rien, sauf un retour arrière (OfflineTime d'un profil passé par l'arbre révisé → OfflineTime1, OfflineTime2,
-- sans perte ; un profil d'aujourd'hui n'a pas ce champ).
------------------------------------------------------------------------------

local REFUND_NOTICE_DELAY = 5 -- V0 (09/12) : comme Config/Offline.OpenDelay, le temps que le personnage et le HUD arrivent
local REFUND_MESSAGE = "Refund: %s for removed upgrades" -- V0 de l'audit (texte du jeu en anglais)
local REFUND_TELEMETRY = "SkillRefund" -- Config/Telemetry.Economy
-- Absents de Config/SkillTree quand l'interrupteur est coupé : vides ici.
local REFUNDED: { [string]: { number } } = SkillTree.Refunded or {}
local MERGED: { [string]: { string } } = SkillTree.Merged or {}
local TREE_V2: boolean = SkillTree.V2 == true
-- Cantin 09/12 (Features.DoorBreaker) : Id gardé au chargement même quand la compétence est coupée (voir sanitize).
local DORMANT_DOOR_BREAKER = "DoorBreaker"
local DORMANT_DISPLAY_GLASS = "DisplayGlass" -- Cantin 21/12 (Features.DisplayGlass) : pareil

-- Niveau entier sauvegardé, borné à [0, max] (0 si illisible).
local function savedLevel(value: any, max: number): number
	if type(value) ~= "number" or value ~= value then
		return 0
	end
	return math.clamp(math.floor(value), 0, max)
end

-- Id de compétence remboursée (SkillTree.Refunded) que `key` désigne (lui-même, ou ancien Id de SkillTree.Renamed), ou nil.
local function refundedId(key: string): string?
	if REFUNDED[key] ~= nil then
		return key
	end
	local renamed = SkillTree.Renamed[key]
	return if renamed ~= nil and REFUNDED[renamed] ~= nil then renamed else nil
end

local function migrateTree(player: Player, data: Data)
	local tree: any = data.SkillTree
	if type(tree) ~= "table" then
		return
	end
	if not TREE_V2 then
		local merged = tree.OfflineTime
		if merged ~= nil then
			local level = savedLevel(merged, 2)
			tree.OfflineTime = nil
			if level >= 1 then
				tree.OfflineTime1 = 1
			end
			if level >= 2 then
				tree.OfflineTime2 = 1
			end
			print(`[SkillTreeService] {player.Name} : OfflineTime niveau {level} relu en OfflineTime1 et OfflineTime2 (arbre révisé coupé)`)
		end
		return
	end
	for id, oldIds in MERGED do
		local skill = SkillTree.ById[id]
		if skill == nil then
			continue
		end
		local sum, found = 0, false
		for _, oldId in oldIds do
			if tree[oldId] ~= nil then
				found = true
				sum += savedLevel(tree[oldId], 1)
				tree[oldId] = nil
			end
		end
		if found then
			local level = math.min(skill.MaxLevel, math.max(sum, savedLevel(tree[id], skill.MaxLevel)))
			tree[id] = if level > 0 then level else nil
			print(`[SkillTreeService] {player.Name} : {table.concat(oldIds, " + ")} → {id} niveau {level}`)
		end
	end
	-- Remboursement : Id effacés d'abord, puis l'argent ; rien entre les deux ne cède la main.
	local removed: { [string]: any } = {}
	local parts: { { Id: string, Level: number, Amount: number } } = {}
	local total = 0
	for key, value in table.clone(tree) do
		local id = if type(key) == "string" then refundedId(key :: string) else nil
		if id ~= nil then
			removed[key :: string] = value
			tree[key] = nil
		end
	end
	for id, prices in REFUNDED do
		local level = 0
		for key, value in removed do
			if refundedId(key) == id then
				level = math.max(level, savedLevel(value, #prices))
			end
		end
		if level > 0 then
			local amount = 0
			for n = 1, level do
				amount += prices[n]
			end
			total += amount
			table.insert(parts, { Id = id, Level = level, Amount = amount })
		end
	end
	if total > 0 and DataService.AddCash(player, total) == nil then
		for key, value in removed do
			tree[key] = value
		end
		warn(`[SkillTreeService] {player.Name} : remboursement de {Format.money(total)} refusé par DataService.AddCash, retenté au prochain chargement`)
		return
	end
	if next(tree) == nil then
		data.SkillTree = nil
	end
	if total <= 0 then
		return
	end
	for _, part in parts do
		print(`[SkillTreeService] {player.Name} : {part.Id} niveau {part.Level} retiré, remboursé {Format.money(part.Amount)}`)
		TelemetryService.LogEconomy(player, REFUND_TELEMETRY, part.Amount, part.Id, { `Level - {part.Level}` })
	end
	task.delay(REFUND_NOTICE_DELAY, function()
		if player.Parent == Players then
			notify(player, string.format(REFUND_MESSAGE, Format.money(total)), "Success")
		end
	end)
end

-- Nettoyage du chargement (voir l'en-tête). Renvoie le nombre d'entrées retirées ou corrigées.
local function sanitize(data: Data): number
	local raw: any = data.SkillTree
	if raw == nil then
		return 0
	end
	if type(raw) ~= "table" then
		data.SkillTree = nil
		return 1
	end
	local clean: { [string]: number } = {}
	local fixed = 0
	local count = 0
	for key, value in raw do
		-- Cantin 09/12 (Features.SkillTreeV2) : compétence retirée pas encore remboursée (DataService.AddCash refusé au
		-- chargement, voir migrateTree) : gardée telle quelle, le remboursement sera retenté au chargement suivant.
		if type(key) == "string" and type(value) == "number" and refundedId(key :: string) ~= nil then
			clean[key :: string] = value
			count += 1
			continue
		end
		-- Cantin 09/12 : Door Breaker acheté sur le DEV, interrupteur coupé ici (Features.DoorBreaker) : gardé tel quel dans le
		-- profil, sans attribut ni effet (aucune perte quand l'interrupteur se rallume).
		if (key == DORMANT_DOOR_BREAKER or key == DORMANT_DISPLAY_GLASS) and SkillTree.ById[key] == nil and type(value) == "number" then
			clean[key :: string] = value
			count += 1
			continue
		end
		-- Ancien Id (SkillTree.Renamed, ex. ShopLevel → Walls) : relu sous le nouveau, sans perte ni avertissement ;
		-- si les deux sont là, le plus haut niveau gagne.
		if type(key) == "string" and SkillTree.Removed[key] ~= nil then
			log(`profil : {key} retiré (compétence qui n'existe plus), niveau ignoré`)
			continue
		end
		local renamed = if type(key) == "string" then SkillTree.Renamed[key] else nil
		local skill = if renamed then SkillTree.ById[renamed] elseif type(key) == "string" then SkillTree.ById[key] else nil
		if skill == nil or type(value) ~= "number" or value ~= value then
			fixed += 1
			continue
		end
		-- L-801 : Lock ou Offline Time acheté au-delà du niveau 2 avec la liste (Features.UpgradesList), interrupteur coupé
		-- ici : niveau gardé tel quel dans le profil (son effet est borné à MaxLevel à la lecture, levelIn), aucune perte
		-- quand l'interrupteur se rallume.
		if not renamed and (skill.Id == "Curtain" or skill.Id == "OfflineTime") and value > skill.MaxLevel and value <= 4 and value == math.floor(value) then
			if clean[skill.Id] == nil then
				count += 1
			end
			clean[skill.Id] = value
			continue
		end
		local level = math.clamp(math.floor(value), 0, skill.MaxLevel)
		if level ~= value then
			fixed += 1
		end
		if renamed then
			log(`profil : {key} niveau {level} relu comme {skill.Id}`)
		end
		if level > 0 and level > (clean[skill.Id] or 0) then
			if clean[skill.Id] == nil then
				count += 1
			end
			clean[skill.Id] = level
		end
	end
	data.SkillTree = if count > 0 then clean else nil
	return fixed
end

local function setLevel(player: Player, data: Data, skill: Skill, level: number)
	local tree = data.SkillTree or {}
	tree[skill.Id] = if level > 0 then level else nil
	data.SkillTree = if next(tree) ~= nil then tree else nil
	publish(player, data)
end

local function emitChanged(player: Player, id: string, level: number)
	for _, listener in table.clone(changedListeners) do
		task.spawn(listener, player, id, level)
	end
end

------------------------------------------------------------------------------
-- Achat
------------------------------------------------------------------------------

local function onBuySkill(player: Player, id: string)
	local skill = SkillTree.ById[id]
	if skill == nil then
		reject(player, id, "Id inconnu")
		return
	end
	local data = DataService.Get(player)
	if data == nil then
		reject(player, id, "profil pas chargé")
		return
	end
	local rebirths = SkillTree.RebirthsOf(player:GetAttribute(SkillTree.RebirthsAttribute))
	local rebirthNeeded = SkillTree.NeedsRebirth(skill, levelIn(data, skill), rebirths)
	if rebirthNeeded ~= nil then
		notify(player, string.format(MESSAGES.RebirthLocked, rebirthNeeded), "Warning")
		return
	end
	if not isOpen(data, skill) then
		local opens = skill.OpensWhen :: SkillTree.Opens
		local neighbour = SkillTree.ById[opens.Id]
		notify(player, string.format(MESSAGES.Locked, if neighbour then neighbour.DisplayName else opens.Id, opens.Level), "Warning")
		return
	end
	local level = levelIn(data, skill)
	if level >= skill.MaxLevel then
		notify(player, string.format(MESSAGES.Max, skill.DisplayName), "Warning")
		return
	end
	local nextLevel = level + 1
	local price = skill.Prices[nextLevel]
	if nextLevel > skill.Coded or type(price) ~= "number" then
		notify(player, string.format(MESSAGES.Soon, skill.DisplayName), "Warning")
		return
	end
	if not DataService.SpendCash(player, price) then
		notify(player, string.format(MESSAGES.NotEnoughCash, Format.money(price)), "Warning")
		CashShort.Refuse(player, price, skill.DisplayName, nil, skill.Icon)
		return
	end
	setLevel(player, data, skill, nextLevel)
	local label = skill.Labels[nextLevel] or `level {nextLevel}`
	notify(player, string.format(MESSAGES.Bought, skill.DisplayName, label), "Success")
	log(`{player.Name} : {skill.Id} niveau {level} → {nextLevel} pour {Format.money(price)}`)
	TelemetryService.LogEconomy(player, TELEMETRY_KIND, price, skill.Id, { `Level - {nextLevel}` })
	TelemetryService.LogEvent(player, TELEMETRY_EVENT, { `Defense - {skill.Id}`, `Level - {nextLevel}` })
	emitChanged(player, skill.Id, nextLevel)
end

------------------------------------------------------------------------------
-- Effets
------------------------------------------------------------------------------

function SkillTreeService.GetLevel(player: Player, id: string): number
	local skill = SkillTree.ById[id]
	local data = DataService.Get(player)
	if skill == nil or data == nil then
		return 0
	end
	return levelIn(data, skill)
end

-- a506 : met la compétence `id` au niveau `level` (borné), comme « <Id> <niveau> » du crochet ; pour AdminService
-- (SetSkill en ligne sur DEV et TEST : le crochet n'y est pas écouté). false : Id inconnu ou profil pas chargé.
function SkillTreeService.AdminSetLevel(player: Player, id: string, level: number): boolean
	local skill = SkillTree.ById[id]
	local data = DataService.Get(player)
	if skill == nil or data == nil then
		return false
	end
	local clamped = math.clamp(math.floor(level), 0, skill.MaxLevel)
	setLevel(player, data, skill, clamped)
	emitChanged(player, skill.Id, clamped)
	print(`[SkillTreeService] admin : {player.Name} {skill.Id} au niveau {clamped}`)
	return true
end

function SkillTreeService.GetEffect(player: Player, id: string): number?
	local skill = SkillTree.ById[id]
	local level = SkillTreeService.GetLevel(player, id)
	if skill == nil or level <= 0 then
		return nil
	end
	return skill.Effects[level]
end

-- Caméras (voir l'en-tête).
local function onWindowHit(attacker: Player, _windowId: string, kind: string, model: Model, _damage: number)
	if kind ~= "Plot" then
		return
	end
	local ownerId = model:GetAttribute(OWNER_ATTRIBUTE)
	local owner = if type(ownerId) == "number" and ownerId ~= 0 then Players:GetPlayerByUserId(ownerId) else nil
	if owner == nil or owner == attacker or owner.Parent ~= Players then
		return
	end
	local level = SkillTreeService.GetLevel(owner, "Cameras")
	-- a467 (L-373) : caméras coupées (Features.Cameras, ou CamerasDev dans le jeu DEV) : aucun effet, même à un
	-- niveau posé.
	if level < 1 or not SkillTree.DefenseOn("Cameras") then
		return
	end
	local byAttacker = attacks[owner]
	if byAttacker == nil then
		byAttacker = {}
		attacks[owner] = byAttacker
	end
	local now = os.clock()
	local attack = byAttacker[attacker]
	local isNew = attack == nil or now - attack.LastHit > ATTACK_GAP
	byAttacker[attacker] = { LastHit = now }
	if not isNew then
		return
	end
	notify(owner, string.format(MESSAGES.CameraAlert, attacker.DisplayName), "Alert")
	local duration = SkillTreeService.GetEffect(owner, "Cameras")
	if level >= 2 and duration and duration > 0 then
		local ok, err = pcall(function()
			Net.Server.CameraSpotted:Fire(owner, attacker, Workspace:GetServerTimeNow() + duration)
		end)
		if not ok then
			warn(`[SkillTreeService] CameraSpotted vers {owner.Name} : {err}`)
		end
	end
	log(`{owner.Name} : caméras niveau {level}, {attacker.Name} frappe sa vitrine`)
end

------------------------------------------------------------------------------
-- Verrou de la boutique (Curtain, L-163 ; voir l'en-tête)
------------------------------------------------------------------------------

local Lock = SkillTree.Lock
local ALARM_ATTRIBUTE = "AlarmBroken" -- L-1043 : Config/NightQuests.PlotAttribute
-- L-1043 : fin (attribut LockedUntil) du dernier verrou gratuit de chaque parcelle ; un verrou en cours qui finit à une autre
-- heure vient d'un achat ou d'un admin.
local freeLockEnd: { [Instance]: number } = setmetatable({}, { __mode = "k" }) :: any

local function lockedFor(plot: Instance): number
	local untilAt = plot:GetAttribute(Lock.UntilAttribute)
	if type(untilAt) ~= "number" then
		return 0
	end
	return math.max(0, untilAt - Workspace:GetServerTimeNow())
end

local function unlock(plot: Model)
	lockTokens[plot] = (lockTokens[plot] or 0) + 1
	plot:SetAttribute(Lock.UntilAttribute, nil)
end

-- L-804 : point d'accroche, secondes ajoutées au verrou de `player` (0 par défaut ; MonetizationService le remplace, en
-- gardant celui d'avant, pour le gamepass VIP). Ne doit pas yield.
function SkillTreeService.GetLockBonus(_player: Player): number
	return 0
end

-- L-901 (Features.LongLockFactor) : gamepass FastOpen (Long Lock) possédé ? MonetizationService cherché au premier besoin
-- (pas de require croisé au chargement : il accroche ce service ; absent d'un banc ou en erreur : jamais).
local monetizationModule: any = nil
local function ownsLongLock(player: Player): boolean
	if monetizationModule == nil then
		local ok, result = pcall(function(): any
			local module = script.Parent:FindFirstChild("MonetizationService")
			return if module ~= nil then (require :: any)(module) else nil
		end)
		monetizationModule = if ok and type(result) == "table" then result else false
	end
	if not monetizationModule then
		return false
	end
	local ok, owns = pcall(monetizationModule.HasPass, player, "FastOpen")
	return ok and owns == true
end

-- Pose le verrou de `plot` jusqu'à `endAt` (heure serveur) et le lève à l'échéance ; un verrou posé entre-temps garde la main.
local function armLock(plot: Model, endAt: number, delay: number)
	unlock(plot)
	local token = lockTokens[plot]
	plot:SetAttribute(Lock.UntilAttribute, endAt)
	task.delay(delay, function()
		if lockTokens[plot] == token then
			unlock(plot)
		end
	end)
end

-- L-1043 (NightQuestService) : verrou en cours sur `plot` acheté ou posé par un admin (jamais levé par la panne).
function SkillTreeService.HasPaidLock(plot: Model): boolean
	return lockedFor(plot) > 0 and plot:GetAttribute(Lock.UntilAttribute) ~= freeLockEnd[plot]
end

-- L-1043 : lève le verrou gratuit en cours sur `plot`, et lui seul.
function SkillTreeService.StopFreeLock(plot: Model)
	if lockedFor(plot) > 0 and not SkillTreeService.HasPaidLock(plot) then
		unlock(plot)
	end
end

-- Audit 15/12 (Features.LockShopServerRange) : personnage de `player` vivant, HumanoidRootPart à au plus `range` studs de la
-- porte de `plot` (PlotDoor/Window ou ShutterButton, les pièces de l'invite de ShopLockController) ou d'une pièce LockButton.
local function nearLockSpot(player: Player, plot: Model, range: number): boolean
	local character = player.Character
	local humanoid = if character then character:FindFirstChildOfClass("Humanoid") else nil
	local root = if character then character:FindFirstChild("HumanoidRootPart") else nil
	if humanoid == nil or humanoid.Health <= 0 or root == nil or not root:IsA("BasePart") then
		return false
	end
	local position = (root :: BasePart).Position
	-- Distance au point le plus proche de la boîte de `spot` (pièce, ou boîte englobante d'un Model) : la pièce qui porte
	-- l'invite (première pièce de Window, ordre des enfants pas garanti entre client et serveur) y est toujours, et un
	-- contact sur le bord d'un grand LockButton compte.
	local function near(spot: Instance?): boolean
		local part = if spot == nil or spot:IsA("BasePart") then spot else spot:FindFirstChildWhichIsA("BasePart", true)
		if part == nil then
			return false
		end
		local frame: CFrame, size: Vector3 = (part :: BasePart).CFrame, (part :: BasePart).Size
		if spot ~= nil and spot:IsA("Model") then
			frame, size = spot:GetBoundingBox()
		end
		local localPoint = frame:PointToObjectSpace(position)
		local outside = Vector3.new(
			math.max(math.abs(localPoint.X) - size.X / 2, 0),
			math.max(math.abs(localPoint.Y) - size.Y / 2, 0),
			math.max(math.abs(localPoint.Z) - size.Z / 2, 0)
		)
		return outside.Magnitude <= range
	end
	local door = plot:FindFirstChild("PlotDoor")
	if door ~= nil and (near(door:FindFirstChild("Window")) or near(door:FindFirstChild("ShutterButton", true))) then
		return true
	end
	-- Bouton au sol : seulement quand la porte est loin (parcours de la parcelle, au plus 2 demandes par seconde).
	for _, descendant in plot:GetDescendants() do
		if descendant.Name == "LockButton" and descendant:IsA("BasePart") and near(descendant) then
			return true
		end
	end
	return false
end

local function onLockShop(player: Player)
	-- Cantin (11/12, Features.ShopLock) : verrou éteint (V1 candidate, sortie qui en part) : demande ignorée, sans réponse.
	if not SkillTree.LockOn() then
		return
	end
	local plot = PlotService.GetPlot(player)
	local windowId = if plot then WindowService.GetWindowId(plot) else nil
	if plot == nil or windowId == nil then
		notify(player, MESSAGES.LockNoShop, "Warning")
		return
	end
	-- Audit 15/12 (Features.LockShopServerRange / …Dev, relu à chaque demande) : loin de sa porte et de son bouton au sol, ou
	-- mort : demande ignorée, sans message (l'invite n'existe qu'à 10-12 studs ; un script la relancerait du couloir).
	local range = SkillTree.LockServerRange()
	if range ~= nil and not nearLockSpot(player, plot :: Model, range) then
		return
	end
	if lockedFor(plot) > 0 then
		notify(player, MESSAGES.LockActive, "Warning")
		return
	end
	if plot:GetAttribute(ALARM_ATTRIBUTE) == true then -- L-1043
		notify(player, MESSAGES.LockAlarm, "Warning")
		return
	end
	local now = Workspace:GetServerTimeNow()
	local readyAt = player:GetAttribute(Lock.ReadyAttribute)
	if type(readyAt) == "number" and readyAt > now then
		notify(player, string.format(MESSAGES.LockCooldown, math.ceil(readyAt - now)), "Warning")
		return
	end
	-- L-800 d (Features.LockBrokenDoor) : accepté porte cassée ; la porte se referme juste après la pose du verrou (plus bas).
	local broken = WindowService.IsBroken(windowId :: string)
	if broken and not SkillTree.LockBrokenDoorOn() then
		notify(player, MESSAGES.LockBroken, "Warning")
		return
	end
	local duration = SkillTreeService.GetEffect(player, "Curtain") or Lock.BaseDuration
	-- L-804 (Features.VIPPass) : secondes de plus (gamepass VIP : CurtainBonus), par l'accroche GetLockBonus ; une erreur ou
	-- une valeur pas finie ≥ 0 compte pour 0.
	local okBonus, bonus = pcall(SkillTreeService.GetLockBonus, player)
	if okBonus and type(bonus) == "number" and bonus > 0 and bonus < math.huge then
		duration += bonus
	end
	-- L-901 (Features.LongLockFactor) : Long Lock (gamepass FastOpen) multiplie la durée, bonus VIP compris ; la recharge
	-- après la fin n'est pas multipliée.
	local factor = SkillTree.LongLockFactor()
	if factor ~= 1 and ownsLongLock(player) then
		duration *= factor
	end
	freeLockEnd[plot] = now + duration
	armLock(plot, now + duration, duration)
	-- L-786 (Features.LockNoCooldown) : 30 s (LOCK_GAP) après la fin au lieu de Lock.Cooldown (SkillTree.LockCooldown).
	player:SetAttribute(Lock.ReadyAttribute, now + duration + SkillTree.LockCooldown())
	-- L-800 d : verrou posé d'abord, puis la porte refaite (PV max) : à cette reconstruction, la boutique verrouillée ferme sa
	-- fenêtre de vol et en sort les non-propriétaires (PvPService.onRebuilt : la vitre ne se traverse pas sous la grille).
	if broken and WindowService.Rebuild(windowId :: string) then
		log(`{player.Name} verrouille sa boutique porte cassée : porte refaite`)
	end
	notify(player, string.format(MESSAGES.LockDone, duration), "Success")
	log(`{player.Name} verrouille sa boutique {duration} s`)
end

-- L-901 (produit Robux « Lock 10 min », reçu d'achat) : ajoute `seconds` au verrou de la boutique de `player`. Fin = max(maintenant,
-- fin du verrou en cours) + seconds ; aucune recharge ajoutée, ni Long Lock ni bonus VIP sur ces secondes ; mêmes attributs et
-- même affichage qu'un verrou normal. Porte cassée : refaite, comme onLockShop. Ne yield pas. Renvoie (false, raison) sans
-- parcelle ou verrou éteint (Features.ShopLock).
function SkillTreeService.LockFor(player: Player, seconds: number): (boolean, string?)
	if not SkillTree.LockOn() then
		return false, "lock disabled"
	end
	if type(seconds) ~= "number" or seconds ~= seconds or seconds <= 0 or seconds == math.huge then
		return false, "bad duration"
	end
	local plot = PlotService.GetPlot(player)
	local windowId = if plot then WindowService.GetWindowId(plot) else nil
	if plot == nil or windowId == nil then
		return false, "no shop"
	end
	local now = Workspace:GetServerTimeNow()
	local endAt = now + math.max(lockedFor(plot), 0) + seconds
	armLock(plot, endAt, endAt - now)
	if WindowService.IsBroken(windowId :: string) and WindowService.Rebuild(windowId :: string) then
		log(`{player.Name} verrouille sa boutique porte cassée : porte refaite`)
	end
	notify(player, string.format(MESSAGES.LockDone, math.ceil(endAt - now)), "Success")
	log(`{player.Name} : +{seconds} s de verrou (achat), fin dans {endAt - now} s`)
	return true, nil
end

-- Clément (14/12, Features.ShopLockFloorButton) : bouton au sol du verrou (voir l'en-tête). Seul le personnage du
-- propriétaire de la parcelle compte ; la demande passe par onLockShop, comme l'invite.
local FLOOR_BUTTON_NAME = "LockButton"
local FLOOR_TOUCH_INTERVAL = 2 -- V0 : s entre deux demandes d'un même joueur au bouton
local FLOOR_MIN_SPEED = 2 -- L-901, V0 : studs/s du personnage pour qu'un contact compte sans trou après le verrou
local floorTouchAt: { [Player]: number } = setmetatable({}, { __mode = "k" }) :: any
local floorWatched: { [Instance]: boolean } = setmetatable({}, { __mode = "k" }) :: any

local function onFloorButtonTouched(plot: Model, hit: BasePart)
	if not LiveFeatures.On("ShopLockFloorButton") then
		return
	end
	local owner = PlotService.GetOwner(plot)
	local character = if owner then owner.Character else nil
	if owner == nil or character == nil or not hit:IsDescendantOf(character) then
		return
	end
	-- L-901 (Features.LockNoGap : verrou relançable dès sa fin) : le contact ne compte que d'un personnage qui bouge, pour
	-- qu'un joueur AFK posé sur le bouton ne relance jamais son verrou (les contacts se répètent sous un personnage immobile).
	if SkillTree.LockCooldown() <= 0 then
		local root = character:FindFirstChild("HumanoidRootPart")
		if root == nil or not root:IsA("BasePart") or root.AssemblyLinearVelocity.Magnitude < FLOOR_MIN_SPEED then
			return
		end
	end
	local now = os.clock()
	if now - (floorTouchAt[owner] or -math.huge) < FLOOR_TOUCH_INTERVAL then
		return
	end
	floorTouchAt[owner] = now
	onLockShop(owner)
end

local function watchFloorButton(plot: Model, inst: Instance)
	if inst.Name ~= FLOOR_BUTTON_NAME or not inst:IsA("BasePart") or floorWatched[inst] then
		return
	end
	floorWatched[inst] = true
	(inst :: BasePart).Touched:Connect(function(hit: BasePart)
		onFloorButtonTouched(plot, hit)
	end)
end

local function watchPlotFloorButton(plot: Instance)
	if not plot:IsA("Model") then
		return
	end
	for _, descendant in plot:GetDescendants() do
		watchFloorButton(plot :: Model, descendant)
	end
	plot.DescendantAdded:Connect(function(descendant: Instance)
		watchFloorButton(plot :: Model, descendant)
	end)
end

-- Point d'accroche de WindowService : un coup sur la porte d'une boutique verrouillée est ignoré.
local function lockGate(player: Player, _windowId: string, kind: string, model: Model): boolean
	if kind ~= "Plot" or not SkillTree.LockOn() then -- Features.ShopLock éteint : aucun coup ignoré
		return true
	end
	local left = lockedFor(model)
	if left <= 0 then
		return true
	end
	local now = os.clock()
	if now - (lockNoticeAt[player] or -math.huge) >= LOCK_NOTICE_INTERVAL then
		lockNoticeAt[player] = now
		notify(player, string.format(MESSAGES.LockedDoor, math.ceil(left)), "Alert")
	end
	pcall(function() (require(Shared.Friction) :: any).Blocked(player, "Lock") end) -- L-1048
	return false
end

local function installEffects()
	WindowService.GetPlotDoorHits = function(owner: Player): number
		return PvP.DoorHits + (SkillTreeService.GetEffect(owner, "GlassThickness") or 0)
	end
	-- Cantin 09/12 (Features.DoorBreaker) : dégâts d'un coup de `attacker` sur la porte d'une autre boutique = Door Breaker
	-- (Effects[niveau]), 1 sans achat ; interrupteur coupé (pas de compétence DoorBreaker) : toujours 1, comme avant.
	WindowService.GetDoorDamage = function(attacker: Player): number
		return SkillTreeService.GetEffect(attacker, "DoorBreaker") or 1
	end
	WindowService.AddHitGate(lockGate)
	WindowService.GetPlotRegen = function(owner: Player): number
		return SkillTreeService.GetEffect(owner, "GlassRegen") or Balance.Window.RegenPerSecond
	end
	WindowService.OnHit(onWindowHit)
end

------------------------------------------------------------------------------
-- Chargement, départ, crochet de test
------------------------------------------------------------------------------

local function onProfileLoaded(player: Player)
	local data = DataService.Get(player)
	if data == nil or player.Parent == nil then
		return
	end
	-- Cantin 09/12 (Features.SkillTreeV2) : fusion et remboursement de l'arbre révisé, avant le nettoyage.
	local migrated, problem = pcall(migrateTree :: any, player, data) -- :: any : sinon l'ancien solveur croit que pcall ne renvoie qu'une valeur
	if not migrated then
		-- Sans nettoyage : il effacerait les anciens Id pas encore migrés (OfflineTime1 et 2, Walls, Cameras).
		warn(`[SkillTreeService] {player.Name} : migration de l'arbre révisé impossible ({problem}), arbre gardé tel quel`)
		publish(player, data)
		return
	end
	local fixed = sanitize(data)
	if fixed > 0 then
		warn(`[SkillTreeService] {player.Name} : {fixed} entrée(s) de SkillTree corrigée(s) ou retirée(s) au chargement`)
	end
	publish(player, data)
end

local function onPlayerRemoving(player: Player)
	attacks[player] = nil
	lockNoticeAt[player] = nil
	for _, byAttacker in attacks do
		byAttacker[player] = nil
	end
end

local function findPlayer(who: string): Player?
	local userId = tonumber(who)
	for _, player in Players:GetPlayers() do
		if player.Name == who or (userId ~= nil and player.UserId == userId) then
			return player
		end
	end
	return nil
end

local function onTestAttribute()
	local value = Workspace:GetAttribute(TEST_ATTRIBUTE)
	if value == nil then
		return
	end
	Workspace:SetAttribute(TEST_ATTRIBUTE, nil)
	local words: { string } = {}
	for word in string.gmatch(tostring(value), "%S+") do
		table.insert(words, word)
	end
	local player = if words[1] then findPlayer(words[1]) else nil
	local data = if player then DataService.Get(player) else nil
	if player == nil or data == nil then
		warn(`[SkillTreeService] test « {value} » : joueur introuvable ou profil pas chargé`)
		return
	end
	local command = words[2]
	local amount = tonumber(words[3])
	if command == "cash" and amount and amount > 0 then
		DataService.AddCash(player, amount)
		print(`[SkillTreeService] test : {player.Name} reçoit {Format.money(amount)}`)
	elseif command == "reset" then
		data.SkillTree = nil
		publish(player, data)
		print(`[SkillTreeService] test : arbre de {player.Name} remis à 0`)
	elseif command and SkillTree.ById[command] and amount then
		local skill = SkillTree.ById[command]
		local level = math.clamp(math.floor(amount), 0, skill.MaxLevel)
		setLevel(player, data, skill, level)
		emitChanged(player, skill.Id, level)
		print(`[SkillTreeService] test : {player.Name} {skill.Id} au niveau {level}`)
	else
		warn(`[SkillTreeService] test « {value} » : commande inconnue (cash <n>, reset, <Id> <niveau>)`)
	end
end

function SkillTreeService.OnChanged(listener: ChangedListener): () -> ()
	table.insert(changedListeners, listener)
	return function()
		local index = table.find(changedListeners, listener)
		if index then
			table.remove(changedListeners, index)
		end
	end
end

function SkillTreeService.Init()
	installEffects()
	Net.Server.BuySkill:Connect(onBuySkill)
	Net.Server.LockShop:Connect(onLockShop)
	-- Bouton au sol du verrou (Features.ShopLockFloorButton, relu à chaque contact) : parcelles par leur tag.
	for _, plot in CollectionService:GetTagged(PLOT_TAG) do
		watchPlotFloorButton(plot)
	end
	CollectionService:GetInstanceAddedSignal(PLOT_TAG):Connect(watchPlotFloorButton)
	PlotService.OnPlotReleased(function(_player: Player, plot: Model)
		unlock(plot)
		lockTokens[plot] = nil
	end)
	DataService.OnProfileLoaded(onProfileLoaded)
	Players.PlayerRemoving:Connect(onPlayerRemoving)
	if IS_STUDIO then
		Workspace:GetAttributeChangedSignal(TEST_ATTRIBUTE):Connect(onTestAttribute)
	end
	local coded: { string } = {}
	for _, skill in SkillTree.List do
		if skill.Coded > 0 then
			table.insert(coded, `{skill.Id} {skill.Coded}/{skill.MaxLevel}`)
		end
	end
	log(`{#SkillTree.List} compétences, codées : {table.concat(coded, ", ")}`)
end

return SkillTreeService
