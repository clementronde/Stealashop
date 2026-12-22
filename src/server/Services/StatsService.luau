--!strict
-- StatsService (DEV-011) : Vitesse et WalkSpeed, calculés et appliqués par le serveur
-- (Partie 1, sections 5.1, 5.6, 6.2, 7.1 et 9.6).
-- Rééquilibrage v2 (Cantin, 2026-11-14) : plus de Force (plus de banc) : Stats.Strength reste dans les
-- profils, sans effet, et n'est plus lu ; la marche suit la Speed affichée en log (Formulas.WalkSpeed).
--
-- Rôle : lit Stats.Speed du profil (DataService), calcule le WalkSpeed et
-- l'applique au Humanoid du joueur à chaque apparition et à chaque changement. C'est le seul
-- code qui écrit Humanoid.WalkSpeed : une écriture faite ailleurs côté serveur est aussitôt
-- annulée (avertissement en Studio). Aucun remote : rien ne vient du client.
--
-- WalkSpeed appliqué au Humanoid, calculé dans cet ordre :
--   1. formule v2 : min(70, 16 + 4 × log10(1 + Vitesse × M trail / 100)), par Formulas.WalkSpeed, avec
--      M trail = StatsService.GetTrailMultiplier(player) ;
--   2. × chaque modificateur posé par SetSpeedModifier ; ils se multiplient entre eux
--      (colis PNJ 0,9 et Adrénaline 1,25 donnent × 1,125) ;
--   3. de nouveau plafonné à 70 ;
--   4. × les modificateurs posés « au-dessus du plafond » (aboveCap) : plus aucun depuis le retrait de la
--      potion de vitesse (Cantin, 2026-11-14) ; le mécanisme reste pour un futur bonus.
--   Conséquences : au plafond, le malus de portage se sent quand même (70 → 63 avec un colis
--   PNJ) ; l'Adrénaline ne fait jamais dépasser 70.
--   Vague 61 (a198) : les nombres ci-dessus sont à l'échelle 1 ; la formule et le plafond sont multipliés par
--   Balance.Stats.RealSpeedScale (16 → 32, 70 → 140 à × 2 ; Formulas.WalkSpeed et Formulas.MaxWalkSpeed).
--   Vitesse fixe (SetFixedSpeed, objet volé à un joueur, Cantin 2026-11-13) : remplace les étapes 1 à 4 ;
--   seul un modificateur à 0 (étourdi, entraînement) compte encore et immobilise.
--   Zone safe (a426, L-319, Clément 23/11 ; Features.SafeZoneSpeed, Balance.SafeZoneSpeed) : quand le HumanoidRootPart
--   est dans une zone `SafeZone` (Shared/SafeZone, regardé toutes les CheckInterval s), l'étape 1 donne
--   Balance.SafeZoneSpeed.WalkSpeed (la même pour tous) au lieu de la formule ; les étapes 2 à 4 suivent. La vitesse
--   fixe y devient sa valeur « zone safe » (SetFixedSpeed, 3e argument : objet volé = WalkSpeed × StolenItemMultiplier).
--   Ordre : zone safe (étape 1), modificateurs et plafond, puis vitesse fixe du porteur, puis un modificateur à 0.
--   L'attribut WalkSpeed garde la formule (vitesse conseillée des zones). AntiCheatService suit Humanoid.WalkSpeed
--   et garde la plus haute des SpeedMemory dernières s : entrer ou sortir de la zone n'est jamais pris pour de la triche.
--   Magasin PNJ (Cantin 09/12 ; Features.StoreSpeedCap / StoreSpeedCapDev, Shared/StoreZone) : dans le volume Bounds d'un
--   magasin, exactement comme dans une zone safe (étape 1 = SafeZoneSpeed.WalkSpeed, puis 2 à 4, vitesse fixe « zone
--   safe »), au même contrôle ; StatsService.InStore(player) le dit à GuardService (course du vigile, Guard/StoreSpeed).
--
-- Attributs du Player (écrits seulement ici, posés quand le profil est chargé) :
--   Speed      Vitesse (stat entraînée au tapis)
--   ShownSpeed Speed affichée = Vitesse × M trail (Formulas.ShownSpeed) : c'est elle que le HUD écrit et que
--              les panneaux comparent à Zones[n].SpeedRequired (v2)
--   WalkSpeed  résultat de l'étape 1, sans les modificateurs temporaires : c'est la valeur à
--              comparer à la vitesse conseillée d'une zone (5.3). La vitesse réellement
--              appliquée est Humanoid.WalkSpeed (répliquée à tous les clients).
--
-- API (côté serveur) :
--   StatsService.GetSpeed(player) -> number      Vitesse du profil, 0 s'il n'est pas chargé
--   StatsService.AddSpeed(player, n) -> number?
--       Ajoute n (nombre fini ≥ 0) à la Vitesse, met à jour les attributs et le Humanoid.
--       Renvoie la nouvelle valeur, ou nil si le profil n'est pas chargé ou si n est invalide.
--       Correctifs du 14/12 (Features.SpeedAddSafe / SpeedAddSafeDev) : une erreur du rafraîchissement n'annule plus
--       l'ajout (avertissement, valeur renvoyée) ; au-delà de 2^53, reste gardé en mémoire comme l'argent (BigMoneySafe) ;
--       un ajout qui rendrait la Vitesse infinie est refusé (nil). Coupé : comme avant.
--   StatsService.SetSpeedModifier(player, key, multiplier?, aboveCap?)
--       Pose le multiplicateur de vitesse nommé `key` (nombre fini ≥ 0 ; 0 immobilise), ou le
--       retire avec nil, puis recalcule. aboveCap = true : appliqué après le plafond (étape 4).
--       Clés prévues : "Carry" (Balance.Carry : 0,9 colis PNJ,
--       0,75 objet volé), "Adrenaline" (1 + PvP.AdrenalineSpeedBonus), "Training" (0, posé
--       par TrainingService), "GuardStun" (0, joueur rattrapé par un vigile, GuardService),
--       "BatStun" (0, étourdi Bat.StunDuration s par un coup de batte, BatService). Le service
--       qui pose une clé la retire lui-même, à la mort comme au départ : un modificateur survit
--       à la réapparition. Plus aucune clé n'est posée avec aboveCap (potion de vitesse retirée).
--   StatsService.SetFixedSpeed(player, walkSpeed?, safeZoneWalkSpeed?)
--       Pose une vitesse fixe (nombre fini ≥ 0) qui remplace tout le calcul, sauf un modificateur à 0, ou la
--       retire avec nil, puis recalcule. Posée et retirée par CarryService (objet volé à un joueur).
--       safeZoneWalkSpeed (a426) : la valeur utilisée à sa place dans une zone safe (sans elle : walkSpeed).
--   StatsService.SetCarryLoad(player, factor?, floor?)
--       Cantin 21/12 (Features.CarryWeightPhysics) : ralentissement par le poids porté, posé et retiré (nil) par CarryService.
--       La vitesse calculée (fixe comprise) × factor ; hors zone safe et magasin, jamais ramenée sous `floor` studs/s
--       (une vitesse déjà plus basse reste telle quelle).
--   StatsService.SetJumpFactor(player, humanoid, key, factor?)
--       Cantin 22/12 : hauteur de saut du Humanoid × le produit des facteurs posés (poids porté : CarryService ; ressorts :
--       GearService), retiré avec nil. La hauteur d'avant est gardée au premier facteur et rendue au dernier : l'ordre de
--       pose et de retrait ne change rien.
--   StatsService.InStore(player) -> boolean
--       Cantin 09/12 (Features.StoreSpeedCap) : dans un magasin PNJ au dernier contrôle (faux, interrupteur coupé).
--   StatsService.GetSpeedBoost(player) -> number
--       Produit des modificateurs posés au-dessus du plafond, 1 sans eux.
--   StatsService.Refresh(player)
--       Recalcule et applique tout. À appeler quand le multiplicateur de trail change.
--   StatsService.GetTrailMultiplier(player) -> number
--       Point d'accroche du trail : renvoie 1 ici. CosmeticService le remplace
--       (StatsService.GetTrailMultiplier = function(player) ... end), puis appelle Refresh
--       à chaque changement de trail. Une valeur invalide ou une erreur compte pour 1.
--
-- Exemple (CarryService) :
--   StatsService.SetSpeedModifier(player, "Carry", Balance.Carry.NPCBoxSpeedMultiplier)
--   ...
--   StatsService.SetSpeedModifier(player, "Carry", nil)

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Balance = require(ReplicatedStorage.Shared.Config.Balance)
local Formulas = require(ReplicatedStorage.Shared.Config.Formulas)
local DataService = require(script.Parent.DataService)

local IS_STUDIO = RunService:IsStudio()

-- Écart toléré entre Humanoid.WalkSpeed et la valeur calculée : la propriété est stockée en
-- simple précision, la relecture ne redonne pas exactement le nombre écrit.
local TOLERANCE = 1e-3
-- V0 proposé, absent du doc : attente maximale du Humanoid d'un perso qui apparaît.
local HUMANOID_WAIT = 10

local StatsService = {}
StatsService.Priority = 10 -- juste après DataService, avant les services de jeu

local tracked: { [Player]: boolean } = {}
local modifiers: { [Player]: { [string]: number } } = {}
local aboveCapKeys: { [Player]: { [string]: boolean } } = {} -- clés appliquées après le plafond (aucune aujourd'hui)
local fixedSpeeds: { [Player]: number? } = {} -- vitesse fixe (SetFixedSpeed)
local fixedSafeSpeeds: { [Player]: number? } = {} -- a426 : sa valeur dans une zone safe
local carryLoads: { [Player]: { factor: number, floor: number }? } = {} -- Cantin 21/12 : poids porté (SetCarryLoad)
local jumpStates: { [Player]: { humanoid: Humanoid, height: number, power: number, factors: { [string]: number } } } = {} -- SetJumpFactor
local applied: { [Player]: number } = {} -- dernière vitesse calculée pour le Humanoid
local guards: { [Player]: RBXScriptConnection } = {}
local inSafeZone: { [Player]: boolean } = {} -- a426 : dans une zone safe au dernier contrôle

-- Correctifs du 14/12 (Features.SpeedAddSafe / SpeedAddSafeDev, Shared/LiveFeatures.On lu à chaque AddSpeed ; module absent
-- ou en erreur, faux arbres des bancs : coupé, comme avant). Au-delà de 2^53, la part d'un ajout que Stats.Speed ne peut
-- plus écrire est gardée ici (reste de la somme exacte, le mécanisme de DataService pour l'argent, BigMoneySafe), avec la
-- Speed qu'il complète ; jamais sauvegardée (au plus un demi-écart de la Speed, sous la précision du profil).
local SPEED_EXACT_UNTIL = 2 ^ 53 -- dernier entier exact d'un double
local speedCarry: { [Player]: { at: number, rest: number } } = {}
local liveFeatures: any = nil
local function speedAddSafe(): boolean
	local ok, on = pcall(function(): boolean
		if liveFeatures == nil then
			local Shared = ReplicatedStorage:FindFirstChild("Shared")
			local module = if Shared then Shared:FindFirstChild("LiveFeatures") else nil
			liveFeatures = if module ~= nil then (require :: any)(module) else false
		end
		return liveFeatures ~= false and liveFeatures.On("SpeedAddSafe") == true
	end)
	return ok and on == true
end
-- Somme exacte de Knuth : s = a + b arrondi, et ce que l'arrondi a laissé de côté (a + b = s + e exactement).
local function twoSum(a: number, b: number): (number, number)
	local s = a + b
	local bb = s - a
	return s, (a - (s - bb)) + (b - bb)
end

local function isFiniteNonNegative(n: any): boolean
	return type(n) == "number" and n == n and n >= 0 and n < math.huge
end

-- a426 (L-319) : réglages de la zone safe, ou nil si la règle est coupée (Features.SafeZoneSpeed) ou si
-- Shared/SafeZone, Config/Features ou Balance.SafeZoneSpeed manquent (require protégés : faux arbres des bancs).
type SafeZoneRule = { walkSpeed: number, interval: number, contains: (Player) -> boolean }
local function loadSafeZoneRule(): SafeZoneRule?
	local ok, rule = pcall(function(): SafeZoneRule?
		local Shared = ReplicatedStorage:FindFirstChild("Shared")
		local config = if Shared then Shared:FindFirstChild("Config") else nil
		local featuresModule = if config then config:FindFirstChild("Features") else nil
		local zoneModule = if Shared then Shared:FindFirstChild("SafeZone") else nil
		if featuresModule == nil or zoneModule == nil then
			return nil
		end
		local features = (require :: any)(featuresModule)
		local settings = (Balance :: any).SafeZoneSpeed
		if features.SafeZoneSpeed ~= true or type(settings) ~= "table" then
			return nil
		end
		if not isFiniteNonNegative(settings.WalkSpeed) or not isFiniteNonNegative(settings.CheckInterval) then
			return nil
		end
		local zone = (require :: any)(zoneModule)
		return { walkSpeed = settings.WalkSpeed, interval = settings.CheckInterval, contains = zone.ContainsPlayer }
	end)
	return if ok then rule else nil
end
local safeRule: SafeZoneRule? = nil -- posé par Init

-- Cantin 09/12 (Features.StoreSpeedCap / StoreSpeedCapDev, Balance.StoreSpeedCap) : dans un magasin PNJ (Shared/StoreZone),
-- la vitesse de la zone safe (Balance.SafeZoneSpeed.WalkSpeed) à la place de la formule, puis les modificateurs, comme
-- dans la zone safe (même calcul, Refresh). Interrupteur lu à chaque contrôle : coupé, plus personne n'est « dans un
-- magasin » au contrôle suivant (vitesse rendue). nil : Shared/StoreZone, Config/Features ou les réglages manquent
-- (require protégés : faux arbres des bancs), comme avant.
-- L-755 point 2 (Cantin 11/12, Features.StoreSpeedEase) : easeOn lit l'interrupteur, easeSeconds = Balance.StoreSpeedCap.EaseSeconds (0 : pas de rampe).
type StoreRule = {
	walkSpeed: number,
	interval: number,
	contains: (Player) -> boolean,
	on: () -> boolean,
	easeOn: () -> boolean,
	easeSeconds: number,
}
local function loadStoreRule(): StoreRule?
	local ok, rule = pcall(function(): StoreRule?
		local Shared = ReplicatedStorage:FindFirstChild("Shared")
		local config = if Shared then Shared:FindFirstChild("Config") else nil
		local featuresModule = if config then config:FindFirstChild("Features") else nil
		local zoneModule = if Shared then Shared:FindFirstChild("StoreZone") else nil
		if featuresModule == nil or zoneModule == nil then
			return nil
		end
		local features = (require :: any)(featuresModule)
		local settings = (Balance :: any).SafeZoneSpeed
		if type(settings) ~= "table" or type((Balance :: any).StoreSpeedCap) ~= "table" then
			return nil
		end
		if not isFiniteNonNegative(settings.WalkSpeed) or not isFiniteNonNegative(settings.CheckInterval) then
			return nil
		end
		-- Config/ProductIds.IsDev (jeu DEV, TEST, LAB), comme Guard/Switch ; sans le module : faux (PROD).
		local idsModule = if config then config:FindFirstChild("ProductIds") else nil
		local isDev = false
		if idsModule ~= nil then
			local loaded, ids = pcall(require, idsModule :: any)
			isDev = loaded and type(ids) == "table" and (ids :: any).IsDev == true
		end
		local zone = (require :: any)(zoneModule)
		return {
			walkSpeed = settings.WalkSpeed,
			interval = settings.CheckInterval,
			contains = zone.ContainsPlayer,
			on = function(): boolean
				return features.StoreSpeedCap == true or (isDev and features.StoreSpeedCapDev == true)
			end,
			easeOn = function(): boolean
				return features.StoreSpeedEase == true or (isDev and features.StoreSpeedEaseDev == true)
			end,
			easeSeconds = if isFiniteNonNegative((Balance :: any).StoreSpeedCap.EaseSeconds)
				then (Balance :: any).StoreSpeedCap.EaseSeconds
				else 0,
		}
	end)
	return if ok then rule else nil
end
local storeRule: StoreRule? = nil -- posé par Init
local inStore: { [Player]: boolean } = {} -- dans un magasin PNJ au dernier contrôle (interrupteur allumé)
-- L-755 point 2 (Features.StoreSpeedEase) : rampe de la vitesse à l'entrée ou à la sortie d'un magasin PNJ : de la vitesse
-- d'avant (from) à la cible, sur duration s (elapsed, en s de Heartbeat). Seul le passage du magasin la lance.
local easing: { [Player]: { from: number, elapsed: number, duration: number } } = {}

function StatsService.GetTrailMultiplier(_player: Player): number
	return 1
end

local function trailMultiplier(player: Player): number
	local ok, value = pcall(StatsService.GetTrailMultiplier, player)
	if ok and isFiniteNonNegative(value) and value > 0 then
		return value
	end
	warn(`[StatsService] GetTrailMultiplier({player.Name}) invalide ({value}) : 1 utilisé`)
	return 1
end

function StatsService.GetSpeed(player: Player): number
	local data = DataService.Get(player)
	return if data then data.Stats.Speed else 0
end

local function applyTo(humanoid: Humanoid, value: number)
	if math.abs(humanoid.WalkSpeed - value) > TOLERANCE then
		humanoid.WalkSpeed = value
	end
end

-- Produit des modificateurs posés au-dessus du plafond (1 sans eux).
function StatsService.GetSpeedBoost(player: Player): number
	local list = modifiers[player]
	local above = aboveCapKeys[player]
	local boost = 1
	if list and above then
		for key in above do
			boost *= list[key] or 1
		end
	end
	return boost
end

function StatsService.Refresh(player: Player)
	if not tracked[player] then
		return
	end
	local data = DataService.Get(player)
	-- Étape 1 : formule v2 (déjà plafonnée à 70).
	local trail = trailMultiplier(player)
	local base = Formulas.WalkSpeed(if data then data.Stats.Speed else 0, trail)
	-- a426 : dans une zone safe, la même vitesse pour tous à la place de la formule.
	local safe = safeRule ~= nil and inSafeZone[player] == true
	-- Cantin 09/12 (Features.StoreSpeedCap) : dans un magasin PNJ, la même vitesse que dans la zone safe (la suite aussi).
	local store = not safe and storeRule ~= nil and inStore[player] == true
	-- Étapes 2 et 3 : modificateurs, puis plafond ; étape 4 : modificateurs posés au-dessus du plafond.
	local value = if safe and safeRule then safeRule.walkSpeed elseif store and storeRule then storeRule.walkSpeed else base
	local list = modifiers[player]
	local above = aboveCapKeys[player]
	if list then
		for key, multiplier in list do
			if not (above and above[key]) then
				value *= multiplier
			end
		end
	end
	value = math.min(value, Formulas.MaxWalkSpeed()) -- vague 61 : 70 × RealSpeedScale
	value *= StatsService.GetSpeedBoost(player)
	local fixed = fixedSpeeds[player]
	if fixed ~= nil then
		value = if safe or store then fixedSafeSpeeds[player] or fixed else fixed
		if list then
			for _, multiplier in list do
				if multiplier == 0 then
					value = 0 -- étourdi ou à l'entraînement : immobile quand même
				end
			end
		end
	end
	-- Cantin 21/12 (Features.CarryWeightPhysics) : poids porté ; le plancher ne vaut que dans le couloir (la poursuite).
	local load = carryLoads[player]
	if load ~= nil then
		local slowed = value * load.factor
		value = if safe or store then slowed else math.max(slowed, math.min(value, load.floor))
	end
	-- L-755 point 2 : rampe en cours (entrée ou sortie d'un magasin) ; un joueur immobilisé (étourdi, tapis) n'est jamais ralenti en douceur.
	local ramp = easing[player]
	if ramp ~= nil then
		local t = if ramp.duration > 0 then math.min(1, ramp.elapsed / ramp.duration) else 1
		if t >= 1 then
			easing[player] = nil
		elseif value > 0 then
			value = ramp.from + (value - ramp.from) * t
		end
	end
	applied[player] = value

	if data then
		player:SetAttribute("Speed", data.Stats.Speed)
		player:SetAttribute("ShownSpeed", Formulas.ShownSpeed(data.Stats.Speed, trail))
		player:SetAttribute("WalkSpeed", base)
		-- Vague 47 (a155) : multiplicateur du trail équipé, lu par GainController (« ×2 » du tapis).
		player:SetAttribute("TrailMultiplier", trail)
	end
	local character = player.Character
	local humanoid = if character then character:FindFirstChildOfClass("Humanoid") else nil
	if humanoid then
		applyTo(humanoid, value)
	end
end

function StatsService.AddSpeed(player: Player, amount: number): number?
	local data = DataService.Get(player)
	if data == nil or not isFiniteNonNegative(amount) then
		return nil
	end
	if speedAddSafe() then
		-- Correctifs du 14/12 (Features.SpeedAddSafe) : somme exacte et reste, comme DataService.AddCash (BigMoneySafe) ; le
		-- reste ne vaut que pour la Speed qu'il complète (une remise à 0 ailleurs, renaissance ou admin, l'oublie).
		local speed = data.Stats.Speed
		local kept = speedCarry[player]
		local carry = if kept ~= nil and kept.at == speed then kept.rest else 0
		local s, e = twoSum(speed, amount)
		local total, rest = twoSum(s, e + carry)
		if total ~= total or total == math.huge then
			return nil -- un profil à l'infini ne se sauvegarderait plus
		end
		data.Stats.Speed = total
		speedCarry[player] = (if total >= SPEED_EXACT_UNTIL and rest ~= 0 then { at = total, rest = rest } else nil) :: any
		-- La Speed est ajoutée : une erreur du rafraîchissement n'est qu'un avertissement (un don payé n'est jamais refait).
		local ok, err = pcall(function()
			StatsService.Refresh(player)
		end)
		if not ok then
			warn(`[StatsService] {player.Name} : Speed ajoutée (+{amount}), rafraîchissement en erreur : {err}`)
		end
		return total
	end
	data.Stats.Speed += amount
	StatsService.Refresh(player)
	return data.Stats.Speed
end

function StatsService.SetSpeedModifier(player: Player, key: string, multiplier: number?, aboveCap: boolean?)
	if type(key) ~= "string" or key == "" then
		warn(debug.traceback(`[StatsService] SetSpeedModifier : clé invalide ({key})`, 2))
		return
	end
	if multiplier ~= nil and not isFiniteNonNegative(multiplier) then
		warn(debug.traceback(`[StatsService] SetSpeedModifier « {key} » : multiplicateur invalide ({multiplier})`, 2))
		return
	end
	if not tracked[player] then
		return -- joueur parti
	end
	local list = modifiers[player]
	local above = aboveCapKeys[player]
	if multiplier == nil then
		if list == nil or list[key] == nil then
			return -- rien à retirer
		end
		list[key] = nil
		if above then
			above[key] = nil
		end
	else
		if list == nil then
			list = {}
			modifiers[player] = list
		end
		list[key] = multiplier
		if aboveCap then
			if above == nil then
				above = {}
				aboveCapKeys[player] = above
			end
			above[key] = true
		elseif above then
			above[key] = nil
		end
	end
	StatsService.Refresh(player)
end

function StatsService.SetFixedSpeed(player: Player, walkSpeed: number?, safeZoneWalkSpeed: number?)
	if walkSpeed ~= nil and not isFiniteNonNegative(walkSpeed) then
		warn(debug.traceback(`[StatsService] SetFixedSpeed : vitesse invalide ({walkSpeed})`, 2))
		return
	end
	if safeZoneWalkSpeed ~= nil and not isFiniteNonNegative(safeZoneWalkSpeed) then
		warn(debug.traceback(`[StatsService] SetFixedSpeed : vitesse de zone safe invalide ({safeZoneWalkSpeed})`, 2))
		safeZoneWalkSpeed = nil
	end
	local safeValue = if walkSpeed == nil then nil else safeZoneWalkSpeed
	if not tracked[player] or (fixedSpeeds[player] == walkSpeed and fixedSafeSpeeds[player] == safeValue) then
		return -- joueur parti, ou rien ne change
	end
	fixedSpeeds[player] = walkSpeed
	fixedSafeSpeeds[player] = safeValue
	StatsService.Refresh(player)
end

-- Cantin 21/12 : voir l'API.
function StatsService.SetCarryLoad(player: Player, factor: number?, floor: number?)
	if not tracked[player] or (factor ~= nil and not isFiniteNonNegative(factor)) then
		return
	end
	carryLoads[player] = if factor ~= nil then { factor = factor, floor = if isFiniteNonNegative(floor) then floor :: number else 0 } else nil
	StatsService.Refresh(player)
end

-- Cantin 22/12 : voir l'API. JumpPower est une vitesse : la hauteur suit son carré.
function StatsService.SetJumpFactor(player: Player, humanoid: Humanoid, key: string, factor: number?)
	local state = jumpStates[player]
	if state == nil or state.humanoid ~= humanoid then
		if factor == nil or not tracked[player] then
			return -- rien à retirer (personnage remplacé), ou joueur parti
		end
		state = { humanoid = humanoid, height = humanoid.JumpHeight, power = humanoid.JumpPower, factors = {} }
		jumpStates[player] = state
	end
	state.factors[key] = factor :: number
	local product = 1
	for _, value in state.factors do
		product *= value
	end
	humanoid.JumpHeight = state.height * product
	humanoid.JumpPower = state.power * math.sqrt(product)
	if next(state.factors) == nil then
		jumpStates[player] = nil
	end
end

-- a426 : qui est dans une zone safe ? Recalcule ceux qui y entrent ou en sortent (mort = dehors).
-- Cantin 09/12 (Features.StoreSpeedCap) : et qui est dans un magasin PNJ (interrupteur lu ici, à chaque contrôle).
local function checkSafeZones()
	local rule = safeRule
	local shop = storeRule
	local shopOn = false
	if shop then
		local ok, on = pcall(shop.on)
		shopOn = ok and on == true
	end
	for player in tracked do
		local changed = false
		if rule then
			local ok, inside = pcall(rule.contains, player)
			local now = ok and inside == true
			if (inSafeZone[player] == true) ~= now then
				if now then
					inSafeZone[player] = true
				else
					inSafeZone[player] = nil
				end
				changed = true
			end
		end
		if shop then
			local now = false
			if shopOn then
				local ok, inside = pcall(shop.contains, player)
				now = ok and inside == true
			end
			if (inStore[player] == true) ~= now then
				-- L-755 point 2 : la vitesse d'avant sert de départ à la rampe (pas si la zone safe change aussi : saut net).
				if not changed and shop.easeSeconds > 0 then
					local okEase, easeOn = pcall(shop.easeOn)
					local before = applied[player]
					if okEase and easeOn == true and before ~= nil then
						easing[player] = { from = before, elapsed = 0, duration = shop.easeSeconds }
					end
				end
				if now then
					inStore[player] = true
				else
					inStore[player] = nil
				end
				changed = true
			end
		end
		if changed then
			StatsService.Refresh(player)
		end
	end
end

-- Cantin 09/12 (Features.StoreSpeedCap) : le joueur était-il dans un magasin PNJ au dernier contrôle (interrupteur allumé) ?
-- Lu par GuardService (Guard/StoreSpeed) : la course du vigile de jour suit la même règle que la vitesse du joueur.
function StatsService.InStore(player: Player): boolean
	return storeRule ~= nil and inStore[player] == true
end

-- À chaque apparition : applique la vitesse et annule toute écriture de Humanoid.WalkSpeed
-- faite ailleurs côté serveur.
local function watchCharacter(player: Player, character: Model)
	local found = character:FindFirstChildOfClass("Humanoid") or character:WaitForChild("Humanoid", HUMANOID_WAIT)
	if found == nil or not found:IsA("Humanoid") or player.Character ~= character or not tracked[player] then
		return
	end
	local humanoid: Humanoid = found
	local old = guards[player]
	if old then
		old:Disconnect()
	end
	guards[player] = humanoid:GetPropertyChangedSignal("WalkSpeed"):Connect(function()
		local expected = applied[player]
		if expected == nil or math.abs(humanoid.WalkSpeed - expected) <= TOLERANCE then
			return
		end
		if IS_STUDIO then
			warn(
				`[StatsService] WalkSpeed de {player.Name} écrit hors de StatsService ({humanoid.WalkSpeed}) : remis à {expected}. Passer par StatsService.SetSpeedModifier.`
			)
		end
		humanoid.WalkSpeed = expected
	end)
	StatsService.Refresh(player)
end

local function onPlayerAdded(player: Player)
	if tracked[player] then
		return
	end
	tracked[player] = true
	player.CharacterAdded:Connect(function(character: Model)
		watchCharacter(player, character)
	end)
	local character = player.Character
	if character then
		task.spawn(watchCharacter, player, character)
	end
end

local function onPlayerRemoving(player: Player)
	tracked[player] = nil
	modifiers[player] = nil
	aboveCapKeys[player] = nil
	fixedSpeeds[player] = nil
	fixedSafeSpeeds[player] = nil
	carryLoads[player] = nil
	jumpStates[player] = nil
	inSafeZone[player] = nil
	inStore[player] = nil
	easing[player] = nil
	applied[player] = nil
	speedCarry[player] = nil -- correctifs du 14/12 : reste repart de 0 au prochain serveur
	local guard = guards[player]
	if guard then
		guard:Disconnect()
		guards[player] = nil
	end
end

function StatsService.Init()
	Players.PlayerAdded:Connect(onPlayerAdded)
	Players.PlayerRemoving:Connect(onPlayerRemoving)
	for _, player in Players:GetPlayers() do
		onPlayerAdded(player)
	end

	-- a426 (L-319) : vitesse de la zone safe, contrôlée toutes les CheckInterval s (protégé : faux RunService des bancs).
	safeRule = loadSafeZoneRule()
	storeRule = loadStoreRule() -- Cantin 09/12 (Features.StoreSpeedCap) : même contrôle, même rythme
	local rule = safeRule
	local shop = storeRule
	local interval = if rule then rule.interval elseif shop then shop.interval else nil
	if interval then
		local elapsed = 0
		pcall(function()
			RunService.Heartbeat:Connect(function(dt: number)
				elapsed += dt
				if elapsed >= interval then
					elapsed = 0
					checkSafeZones()
				end
			end)
		end)
	end

	-- L-755 point 2 : la rampe avance à chaque image (protégé : faux RunService des bancs).
	pcall(function()
		RunService.Heartbeat:Connect(function(dt: number)
			for player, ramp in easing do
				ramp.elapsed += dt
				StatsService.Refresh(player)
			end
		end)
	end)

	DataService.OnProfileLoaded(function(player: Player)
		local data = DataService.Get(player)
		if data == nil or not tracked[player] then
			return
		end
		StatsService.Refresh(player) -- Speed, ShownSpeed, WalkSpeed et Humanoid
		if IS_STUDIO then
			print(
				`[StatsService] {player.Name} : Vitesse {data.Stats.Speed}, Speed affichée {player:GetAttribute("ShownSpeed")}, WalkSpeed {player:GetAttribute("WalkSpeed")}`
			)
		end
	end)
end

return StatsService
