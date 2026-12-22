--!strict
-- Plan de la nouvelle ouverture du colis (vague 73, a251 ; liaison L-236 ; valeurs : Config/Unbox.New), commun au
-- serveur et au client, sans Roblox :
--   - le serveur (StoreHeistService.startReveal) tire le plan avec UnboxPlan.draw, une fois la rareté gagnée tirée
--     par les règles de la caisse, et l'envoie à tous dans RevealStarted (argument plan) ; rien ne vient du client ;
--   - le client (RevealController, Controllers/Reveal/Unbox) le relit avec UnboxPlan.parse et le joue ;
--   - les deux calculent les mêmes durées (plafond du serveur, plafond du client).
-- Texte du plan : « Saw:Common,Kick:Uncommon,Drill:Uncommon,Search:Rare,Hammer:Rare|37 » = une action et la rareté
-- montrée sur le colis après son moment fort, dans l'ordre, puis la cote finale « 1 IN 37 ».

local Config = script.Parent:WaitForChild("Config")
local Unbox = require(Config:WaitForChild("Unbox"))
local Rarities = require(Config:WaitForChild("Rarities"))
local Reveal = require(Config:WaitForChild("Reveal"))
local Formulas = require(Config:WaitForChild("Formulas"))
-- 11/12 (Cantin : « 1/1 ça n'existe pas, une chance sur 2 minimum ») : plancher d'AFFICHAGE de toute cote « 1 IN N » (le tirage ne change pas).
local MIN_ONE_IN = 2

local New = Unbox.New

local UnboxPlan = {}

export type Action = Unbox.Action
export type Step = { Action: Action, Rarity: string }
export type Plan = { Steps: { Step }, Odds: number, Luck: number?, Hits: { string }? } -- Luck : a462 (L-376) ; Hits : a523 (L-462)
export type Move = { Action: Action, Place: string, Teleport: boolean } -- vague 74 (a257, L-258)
export type Scale = { Zone: number, Bought: number } -- L-538 : échelle d'affichage par zone (UnboxPlan.scaleOf)

UnboxPlan.MaxSteps = 12
UnboxPlan.MaxLength = 256 -- longueur du texte (Net/Definitions, RevealStarted.plan)

local actionsById: { [string]: Action } = {}
for _, action in New.Actions do
	actionsById[action.Id] = action
end

local function orderOf(rarity: string): number
	local info = Rarities.ById[rarity]
	return if info then info.Order else 0
end

local function rangeOf(rarity: string): (number, number)
	local range = New.OddsRanges[rarity]
	local lo = if range and type(range[1]) == "number" then range[1] else 2
	local hi = if range and type(range[2]) == "number" then range[2] else lo
	lo = math.max(lo, 1)
	return lo, math.max(hi, lo)
end

local function speed(): number
	return math.max(New.ActionSpeed, 0.1)
end

-- a462 (L-356 Q4, Clément 24/11) : interrupteur Features.UnboxBoxClimb (partout) ou UnboxBoxClimbDev (jeu DEV seulement,
-- Config/ProductIds.IsDev) : le colis de la caisse exclusive monte d'une rareté à chaque action jusqu'à celle tirée
-- (MonetizationService), et le colis montré prend le modèle BOX_<Rareté> de la rareté montrée (Controllers/Reveal/Unbox).
local function featureOn(name: string): boolean
	local ok, on = pcall(function(): boolean
		local Features = require(Config:WaitForChild("Features")) :: any
		if Features[name] == true then
			return true
		end
		if Features[name .. "Dev"] ~= true then
			return false
		end
		local ProductIds = require(Config:WaitForChild("ProductIds")) :: any
		return ProductIds.IsDev == true
	end)
	return ok and on == true
end

-- a593 (Cantin 02/12 ; L-553, L-573 point 2) : interrupteur Features.UnboxV5 (partout) ou UnboxV5Dev (jeu DEV
-- seulement) : ouverture v5, sans bond sur le couvercle, masse jouée en entier puis charge selon la rareté (New.V5).
function UnboxPlan.v5(): boolean
	return featureOn("UnboxV5")
end

-- a593 (L-573) : l'action `action` avec le repli codé de l'ouverture v5 (New.V5.Actions : Duration et Impacts) ; les
-- autres actions telles quelles. Copies faites une fois, comparées par identité comme New.Actions.
local v5Actions: { [Action]: Action } = {}
for _, action in New.Actions do
	local over = New.V5.Actions[action.Id]
	if over then
		local copy = table.clone(action) :: Action
		copy.Duration = over.Duration
		copy.Impacts = table.clone(over.Impacts)
		v5Actions[action] = copy
	end
end
function UnboxPlan.v5Action(action: Action): Action
	return v5Actions[action] or action
end

-- a593 (L-553) : durée (s) de la charge de l'ouverture v5 pour la rareté gagnée `rarity` (New.V5.Charge ; inconnue : la
-- plus courte de la table), et la plus longue de la table (plafonds du serveur et du client).
function UnboxPlan.chargeTime(rarity: string): number
	local charge = New.V5.Charge
	local value = charge[rarity]
	if type(value) ~= "number" then
		value = math.huge
		for _, other in charge do
			value = math.min(value, other)
		end
		if value == math.huge then
			value = 0
		end
	end
	return math.max(value, 0) / speed()
end

function UnboxPlan.chargeMax(): number
	local best = 0
	for _, value in New.V5.Charge do
		best = math.max(best, value)
	end
	return best / speed()
end

-- L-725 (Clément 10/12, V0 validée par Cantin le 10/12 au soir) : interrupteur Features.UnboxOpenSequence (partout) ou
-- UnboxOpenSequenceDev (jeu DEV seulement) : la séquence d'ouverture de Clément (Config/Unbox.New.OpenSequence) : une
-- seule action, Unbox_Open, puis le colis grandit par étapes (une rareté du plan par étape) jusqu'à sa taille annoncée,
-- puis l'éclatement et la suite d'avant. Le plan du serveur ne change pas (mêmes raretés, même luck, même cote).
function UnboxPlan.openSequence(): boolean
	return featureOn("UnboxOpenSequence")
end

-- L-725 : la seule action de la séquence (Unbox_Open ; Duration et Impacts : repli codé).
function UnboxPlan.openAction(): Action
	return New.OpenSequence.Action
end

-- L-725 : nombre d'étapes de croissance d'un plan de `count` actions : une par action, au plus Unbox.RevealVfx.Steps
-- (le nombre d'étapes de VFX-005), au moins 1.
function UnboxPlan.swellStages(count: number): number
	local cap = math.max(math.floor(Unbox.RevealVfx.Steps), 1)
	return math.clamp(math.floor(count), 1, cap)
end

-- L-725 : écart (s) entre deux étapes de croissance (Unbox.RevealVfx.StepGap, la durée d'un ressort de VFX-005).
function UnboxPlan.swellGap(): number
	return math.max(Unbox.RevealVfx.StepGap, 0) / speed()
end

-- L-725 : action du plan dont la rareté est montrée à l'étape `stage` (sur `stages`) : les actions sont réparties sur les
-- étapes, la dernière étape montre la dernière action (la rareté où le colis finit, celle d'avant le coup final).
function UnboxPlan.swellStep(plan: Plan, stage: number, stages: number): number
	local n = math.max(#plan.Steps, 1)
	return math.clamp(math.ceil(math.clamp(stage, 0, stages) * n / math.max(stages, 1) - 1e-9), 1, n)
end

-- L-725 : améliorations du plan (la rareté montrée change d'une action à la suivante) : la taille annoncée du colis en
-- compte une UpgradeGrow chacune, comme avant.
function UnboxPlan.swellUpgrades(plan: Plan): number
	local first = plan.Steps[1]
	local previous = if first then first.Rarity else nil
	local n = 0
	for _, step in plan.Steps do
		if step.Rarity ~= previous then
			n += 1
			previous = step.Rarity
		end
	end
	return n
end

-- L-725 : luck réelle montrée après l'étape `stage` (sur `stages`) : de ×1 (sans gains des coups) ou de la base (avec) à
-- la même arrivée qu'avant, atteinte à la dernière étape : plan.Luck, ou base × (1 + tous les gains des coups).
function UnboxPlan.swellLuck(plan: Plan, stage: number, stages: number): number
	local n = math.max(stages, 1)
	local s = math.clamp(stage, 0, n)
	local base = plan.Luck or 1
	local hits = plan.Hits
	if hits ~= nil then
		return UnboxPlan.hitsFinal(base, hits, UnboxPlan.hitsUpTo(#hits, s, n))
	end
	return base ^ (s / n)
end

-- L-725 : échelle du colis `t` s après le début de la croissance (étape i de (i − 1) × gap à i × gap, `stages` étapes) :
-- chaque étape monte d'un cran (en logarithme) de 1 vers `target`, jusqu'à cran × `bounce` à mi-étape, puis revient sur
-- le cran ; avant : 1 ; après la dernière : `target`.
function UnboxPlan.swellScale(target: number, t: number, stages: number, gap: number, bounce: number): number
	local n = math.max(math.floor(stages), 1)
	local goal = math.max(target, 1e-3)
	if t < 0 then
		return 1
	end
	if gap <= 0 or t >= n * gap then
		return goal
	end
	local function notch(i: number): number
		return goal ^ (math.clamp(i, 0, n) / n)
	end
	local function ease(x: number): number
		local c = math.clamp(x, 0, 1)
		return (1 - math.cos(math.pi * c)) / 2
	end
	local i = math.clamp(math.floor(t / gap) + 1, 1, n)
	local u = (t - (i - 1) * gap) / gap
	local from, to = notch(i - 1), notch(i)
	local peak = to * math.max(bounce, 1)
	if u < 0.5 then
		return from + (peak - from) * ease(u * 2)
	end
	return peak + (to - peak) * ease(u * 2 - 1)
end

-- L-789 (Clément 12/12 ; Features.RevealOnCrate / RevealOnCrateDev ; valeurs : Config/Unbox.Crate) : c'est la caisse qui
-- grandit, pas l'objet (la montée du poids de L-706 se joue sur le colis pendant sa croissance de L-725). Calculs purs,
-- communs au client (Reveal/Unbox) et aux plafonds (longest). Réglages absents : coupé.
local function crateConfig(): any
	local crate = (Unbox :: any).Crate
	return if type(crate) == "table" then crate else nil
end

function UnboxPlan.revealOnCrate(): boolean
	return crateConfig() ~= nil and featureOn("RevealOnCrate")
end

local function finiteNumber(x: any): boolean
	return type(x) == "number" and x == x and x > -math.huge and x < math.huge
end

-- Taille visée du colis (× sa hauteur de départ `boxHeight`) pour un objet dont le plus grand côté à sa taille finale
-- est `side` studs : side × Ratio / boxHeight, entre 1 et MaxScale ; puis vrai si l'objet est tout petit (side sous
-- TinySide, ou illisible) : sa montée est coupée (crateWindow, crateHold).
function UnboxPlan.crateTarget(side: number, boxHeight: number): (number, boolean)
	local C = crateConfig()
	if C == nil then
		return 1, false
	end
	local readable = finiteNumber(side) and side > 0
	local tiny = not readable or side < C.TinySide
	if not readable or not finiteNumber(boxHeight) or boxHeight <= 0 then
		return 1, tiny
	end
	return math.clamp(side * C.Ratio / boxHeight, 1, math.max(C.MaxScale, 1)), tiny
end

-- Durée (s) de la montée sur le colis : Cut pour un tout petit objet ; sinon Min + (Max − Min) × (Mix.Weight × w +
-- Mix.Size × s + Mix.Rarity × r), w = log10(poids) / log10(HeavyKg), s = (taille visée sans plafond − 1) / (MaxScale − 1),
-- r = rang de la rareté (Commun 0, la plus haute 1), chacun ramené entre 0 et 1.
function UnboxPlan.crateWindow(weight: number, side: number, boxHeight: number, rarity: string): number
	local C = crateConfig()
	if C == nil then
		return 0
	end
	local _, tiny = UnboxPlan.crateTarget(side, boxHeight)
	if tiny then
		return math.max(C.Cut, 0)
	end
	local heavy = math.log10(math.max(C.HeavyKg, 10))
	local w = if finiteNumber(weight) and weight > 1 then math.clamp(math.log10(weight) / heavy, 0, 1) else 0
	local raw = if finiteNumber(boxHeight) and boxHeight > 0 then side * C.Ratio / boxHeight else 1
	local span = math.max(C.MaxScale, 1) - 1
	local s = if span > 0 then math.clamp((raw - 1) / span, 0, 1) else 0
	local top = 1
	for _, info in Rarities.List do
		top = math.max(top, info.Order)
	end
	local r = if top > 1 then math.clamp((orderOf(rarity) - 1) / (top - 1), 0, 1) else 0
	local mix = C.Mix
	local f = math.clamp(mix.Weight * w + mix.Size * s + mix.Rarity * r, 0, 1)
	return math.max(C.Min + (C.Max - C.Min) * f, 0)
end

-- Tenue (s) de la classe de taille sur le colis avant l'éclatement : 0 pour un tout petit objet (montée coupée), TopHold
-- avec une classe de taille (« COLOSSAL! »), sinon PlainHold.
function UnboxPlan.crateHold(tiny: boolean, word: boolean): number
	local C = crateConfig()
	if C == nil or tiny then
		return 0
	end
	return math.max(if word then C.TopHold else C.PlainHold, 0)
end

-- Plus longue montée sur le colis, tenue comprise (plafonds du serveur et du client).
function UnboxPlan.crateMax(): number
	local C = crateConfig()
	if C == nil then
		return 0
	end
	return math.max(C.Max, C.Cut, C.Min, 0) + math.max(C.TopHold, C.PlainHold, 0)
end

-- Opacité du blanchiment du colis : White.Base × `progress` (0 à 1, avancement de la montée) + White.Pulse effacé en
-- White.PulseTime s après la dernière étape du poids (`sinceStep` s ; nil : aucune), au plus White.Max.
function UnboxPlan.crateWhite(progress: number, sinceStep: number?): number
	local C = crateConfig()
	if C == nil then
		return 0
	end
	local W = C.White
	local o = W.Base * math.clamp(if finiteNumber(progress) then progress else 0, 0, 1)
	if sinceStep and finiteNumber(sinceStep) and sinceStep >= 0 and W.PulseTime > 0 and sinceStep < W.PulseTime then
		o += W.Pulse * (1 - sinceStep / W.PulseTime)
	end
	return math.clamp(o, 0, W.Max)
end

function UnboxPlan.boxClimbs(): boolean
	return featureOn("UnboxBoxClimb")
end

-- a462 (L-376, Clément 25/11 : « quand notre joueur tape sur le colis, ça doit être la luck qui doit augmenter et pas
-- une chance sur deux ») : interrupteur Features.UnboxLuckClimb (partout) ou UnboxLuckClimbDev (jeu DEV seulement).
-- Allumé : le serveur ajoute sa chance (luck) au plan (draw, `luck`) ; pendant les coups, BB_UnboxOdds.Odds montre
-- « ×N LUCK » qui monte de ×1 à cette chance (luckHit) ; le « 1 IN N » n'apparaît qu'à l'éclatement et monte sur les
-- silhouettes seules (HitsShare compté 0) jusqu'à la vraie cote. Coupé : la cote monte pendant les coups (a287).
function UnboxPlan.luckClimbs(): boolean
	return featureOn("UnboxLuckClimb")
end

-- a523 (L-462, Clément 26/11 : « chaque coup de l'animation fait monter la luck ») : interrupteur Features.UnboxHitLuck
-- (partout) ou UnboxHitLuckDev (jeu DEV seulement). Allumé : le serveur tire d'avance les gains des coups (hitsDraw),
-- a526 : visuel, le tirage garde la chance de base (Cantin 28/11) : tirés après l'objet, qui garde la chance de base ;
-- la chance montrée à la fin des coups (hitsFinal) n'est qu'un affichage.
-- Le plan porte la chance tirée (la base) et les gains en 4e partie (« |1.50|112S10 ») ; le client les montre aux
-- Impacts (hitsUpTo). Coupé : la chance d'avant (luckClimbs, L-376).
function UnboxPlan.hitLuck(): boolean
	return featureOn("UnboxHitLuck")
end

local HIT = Unbox.New.HitLuck

-- Gain d'un coup, en part de la base : « 0 » rien (plafond atteint), « 1 » à « 9 » le niveau de série × Step,
-- « S » le SUPER LUCK! (SuperGain).
function UnboxPlan.hitFactor(kind: string): number
	if kind == "S" then
		return HIT.SuperGain
	end
	local level = tonumber(kind)
	return if level then level * HIT.Step else 0
end

-- Tire les HitLuck.Hits gains d'une ouverture (le Random du serveur : `roll()` dans [0, 1[). Chaque coup : un SUPER LUCK!
-- (SuperChance, un seul par ouverture), sinon un gain au niveau de série (1 au premier coup ; + 1 avec StreakChance,
-- jusqu'à StreakMax, sinon retour à 1). Le total reste sous MaxBonus : un gain qui le dépasserait est ramené au
-- niveau qui tient, ou « 0 ».
function UnboxPlan.hitsDraw(roll: () -> number): { string }
	local out: { string } = {}
	local level = 0
	local super = false
	local total = 0
	local maxLevel = math.clamp(math.floor(HIT.StreakMax), 1, 9)
	for index = 1, math.clamp(math.floor(HIT.Hits), 0, UnboxPlan.MaxSteps * 4) do
		local kind: string
		if not super and roll() < HIT.SuperChance then
			super = true
			kind = "S"
			level = 0
		else
			level = if level >= 1 and roll() < HIT.StreakChance then math.min(level + 1, maxLevel) else 1
			kind = tostring(level)
		end
		local gain = UnboxPlan.hitFactor(kind)
		if total + gain > HIT.MaxBonus + 1e-9 then
			-- Plafond : le plus haut niveau qui tient encore, sinon rien.
			local fits = math.floor((HIT.MaxBonus - total) / math.max(HIT.Step, 1e-6) + 1e-9)
			kind = tostring(math.clamp(fits, 0, maxLevel))
			gain = UnboxPlan.hitFactor(kind)
		end
		total += gain
		out[index] = kind
	end
	return out
end

-- Somme des gains des `count` premiers coups (tous par défaut), en part de la base.
function UnboxPlan.hitsBonus(hits: { string }, count: number?): number
	local n = math.min(count or #hits, #hits)
	local sum = 0
	for index = 1, n do
		sum += UnboxPlan.hitFactor(hits[index])
	end
	return sum
end

-- Chance de base telle que le plan l'écrit (2 décimales) : le client affiche la même que le serveur, au centième près
-- (a526 : le serveur tire l'objet avec la chance de base non arrondie, comme sans gains).
function UnboxPlan.planLuck(luck: number): number
	return tonumber(string.format("%.2f", luck)) or luck
end

-- Chance après les `count` premiers coups : base × (1 + gains) ; sans `count`, la chance finale affichée (a526 : visuel, le tirage garde la chance de base, Cantin 28/11).
function UnboxPlan.hitsFinal(base: number, hits: { string }, count: number?): number
	return base * (1 + UnboxPlan.hitsBonus(hits, count))
end

-- Nombre de gains montrés une fois passé l'Impact `impact` (compté de 1 sur toute la scène) sur `impacts` Impacts avant
-- le coup final : les gains sont répartis à intervalles égaux, plusieurs sur un Impact s'il y en a moins que de gains.
function UnboxPlan.hitsUpTo(hitCount: number, impact: number, impacts: number): number
	if impacts <= 0 then
		return hitCount
	end
	return math.clamp(math.floor(math.clamp(impact, 0, impacts) * hitCount / impacts + 1e-9), 0, hitCount)
end

-- a462 (décision de Cantin, 25/11 : montées visuelles cohérentes avec l'objet) : interrupteur
-- Features.UnboxClimbMatchesItem (partout) ou UnboxClimbMatchesItemDev (jeu DEV seulement).
function UnboxPlan.climbMatchesItem(): boolean
	return featureOn("UnboxClimbMatchesItem")
end

-- a462 : montée d'un colis de rayon (StoreHeistService.startReveal), rendue avec le drapeau `everyAction` de draw.
-- Interrupteur allumé : autant de crans que de raretés entre le colis `boxRarity` et l'objet `finalRarity` (0 si l'objet
-- est de même rareté ou en dessous), une rareté par action juste avant le coup final : le colis finit exactement à la
-- rareté de l'objet. Coupé : `drawn` (UnboxPlan.upgrades, tiré à part de l'objet) et aucun drapeau, comme avant.
function UnboxPlan.shelfClimb(boxRarity: string, finalRarity: string, drawn: number): (number, boolean?)
	if not UnboxPlan.climbMatchesItem() then
		return drawn, nil
	end
	local from, to = orderOf(boxRarity), orderOf(finalRarity)
	if from < 1 or to < 1 then
		return 0, true
	end
	return math.max(to - from, 0), true
end

function UnboxPlan.action(id: string): Action?
	return actionsById[id]
end

-- Vague 74 (a257, L-253) : nombre d'actions selon le résultat (la dernière comprise, 1 à MaxSteps) : ActionsByRarity
-- de la rareté gagnée, plus ActionsPerUpgrade par amélioration ; une amélioration tombe au moment fort d'une action
-- qui n'est ni la première ni la dernière, d'où 2 + améliorations au moins.
function UnboxPlan.count(finalRarity: string, upgrades: number?): number
	local u = math.max(math.floor(upgrades or 0), 0)
	local base = New.ActionsByRarity[finalRarity]
	if type(base) ~= "number" then
		base = math.max(orderOf(finalRarity), 1)
	end
	local n = math.floor(base) + u * math.max(New.ActionsPerUpgrade, 0)
	if u > 0 then
		n = math.max(n, u + 2)
	end
	return math.clamp(n, 1, UnboxPlan.MaxSteps)
end

-- Vague 74 (a257, L-253 point 2) : améliorations du colis, tirées à part de l'objet avec les probabilités de l'ouverture
-- v2 (Config/Unbox : UpgradeChance × `luck` par cran, UpgradeMax crans), depuis la rareté du colis `startRarity`,
-- jamais jusqu'à Secret (comme UnboxService). `roll()` rend un nombre de [0, 1[ (le Random du serveur).
-- Vague 76 : `maxRarity` (la plus haute rareté de la zone, ShelfBoxes.ZoneRarities) : jamais au-dessus.
local SECRET_ORDER = orderOf("Secret")
function UnboxPlan.upgrades(startRarity: string, luck: number, roll: () -> number, maxRarity: string?): number
	local cap = if maxRarity then orderOf(maxRarity) else 0
	local chance = Unbox.UpgradeChance * luck
	chance = if chance == chance then math.clamp(chance, 0, 1) else 0
	local order = orderOf(startRarity)
	if chance <= 0 or order < 1 then
		return 0
	end
	local done = 0
	for _ = 1, Unbox.UpgradeMax do
		local nextRarity = Rarities.List[order + done + 1]
		if nextRarity == nil or (SECRET_ORDER > 0 and nextRarity.Order >= SECRET_ORDER) or (cap > 0 and nextRarity.Order > cap) or roll() >= chance then
			break
		end
		done += 1
	end
	return done
end

-- Tire le plan d'un colis dont l'objet est de rareté `finalRarity`. `pick(n)` rend un entier de 1 à n (le Random du
-- serveur). Vague 74 : la rareté montrée part de `startRarity` (le colis du rayon ; StartRarity si absente ou
-- inconnue) et monte d'un cran par amélioration (`upgrades`, UnboxPlan.upgrades), sans lien avec `finalRarity`.
-- nil si la Config ne permet aucun plan (FinalAction inconnue, rareté inconnue, aucune autre action).
-- Vague 75 (a259, L-262 point 1) : `odds` (la vraie chance de l'objet, Formulas.UnboxOdds, calculée par le serveur) est
-- la cote finale ; absente ou illisible : tirée dans la plage de `finalRarity`, comme avant.
-- a462 (L-356 Q4, Clément 24/11 : « le colis change de rareté à chaque coup, jusqu'à celle tirée, pour le suspense ») :
-- `everyAction` = les améliorations tombent aux `upgrades` actions juste avant le coup final, à la suite (une rareté de
-- plus à chaque action, la rareté tirée atteinte à l'avant-dernière) au lieu d'actions tirées au hasard ; sans tirage
-- de plus (mêmes actions, même cote).
function UnboxPlan.draw(finalRarity: string, pick: (n: number) -> number, startRarity: string?, upgrades: number?, odds: number?, everyAction: boolean?, luck: number?, hits: { string }?): string?
	local final = Rarities.ById[finalRarity]
	local finalAction = actionsById[New.FinalAction]
	if final == nil or finalAction == nil then
		return nil
	end
	local pool: { Action } = {}
	for _, action in New.Actions do
		if action ~= finalAction then
			table.insert(pool, action)
		end
	end
	if #pool == 0 then
		return nil
	end
	local function choose(n: number): number
		return math.clamp(math.floor(pick(n)), 1, n)
	end
	local startOrder = orderOf(startRarity or "")
	if startOrder < 1 then
		startOrder = math.max(orderOf(New.StartRarity), 1)
	end
	local u = math.clamp(math.floor(upgrades or 0), 0, #Rarities.List - startOrder)
	-- Actions : au hasard, jamais deux fois la même de suite, la dernière imposée.
	local count = UnboxPlan.count(finalRarity, u)
	u = math.min(u, math.max(count - 2, 0))
	local ids: { string } = {}
	local previous: Action? = nil
	for index = 1, count - 1 do
		local candidates: { Action } = {}
		for _, action in pool do
			if action ~= previous or #pool == 1 then
				table.insert(candidates, action)
			end
		end
		local chosen = candidates[choose(#candidates)]
		ids[index] = chosen.Id
		previous = chosen
	end
	ids[count] = finalAction.Id
	-- Améliorations : aux moments forts de `u` actions tirées parmi 2 à count − 1, un cran chacune.
	local slots: { number } = {}
	for index = 2, count - 1 do
		table.insert(slots, index)
	end
	while #slots > u do
		table.remove(slots, if everyAction == true then 1 else choose(#slots))
	end
	local parts: { string } = {}
	local done = 0
	for index = 1, count do
		if slots[done + 1] == index then
			done += 1
		end
		parts[index] = `{ids[index]}:{Rarities.List[startOrder + done].Id}`
	end
	local cote: number
	if type(odds) == "number" and odds >= 1 and odds < 1e15 then -- vague 76 : 1e15 (au lieu de 1e9), cotes réelles des mutations rares
		cote = math.floor(odds)
	else
		local lo, hi = rangeOf(finalRarity)
		lo, hi = math.floor(lo), math.floor(hi)
		cote = lo + choose(hi - lo + 1) - 1
	end
	-- a462 (L-376) : la chance de l'ouvreur (luck), en 3e partie « |1.50 », quand elle est donnée.
	if type(luck) == "number" and luck >= 1 and luck < 1e6 then
		-- a523 (L-462) : les gains des coups en 4e partie « |112S10 » (un caractère par coup, UnboxPlan.hitFactor).
		if hits and #hits > 0 and #hits <= UnboxPlan.MaxSteps * 4 then
			return `{table.concat(parts, ",")}|{cote}|{string.format("%.2f", luck)}|{table.concat(hits)}`
		end
		return `{table.concat(parts, ",")}|{cote}|{string.format("%.2f", luck)}`
	end
	return `{table.concat(parts, ",")}|{cote}`
end

-- L-604 (Features.LockpickOnOpen ; StoreHeistService.Pick, remote RevealPick) : plan de la scène de crochetage, jouée
-- pendant la série de tests AVANT le tirage de l'objet. Rien de l'objet n'y est (il n'est pas encore tiré) : MaxSteps − 1
-- gestes au hasard (jamais deux fois le même de suite), tous à la rareté `rarity` du colis (StartRarity si elle est
-- inconnue), puis FinalAction, que la scène ne joue jamais (elle s'arrête avant : le vrai plan prend la suite) ; cote
-- « 2 » (jamais montrée) ; `luck` (la luck de base de l'ouverture) en 3e partie comme draw. Même forme que draw : parse
-- le relit. `pick(n)` rend un entier de 1 à n (le Random du serveur). nil si la Config ne permet aucun plan.
function UnboxPlan.pickPlan(rarity: string, pick: (n: number) -> number, luck: number?): string?
	local finalAction = actionsById[New.FinalAction]
	if finalAction == nil then
		return nil
	end
	local pool: { Action } = {}
	for _, action in New.Actions do
		if action ~= finalAction then
			table.insert(pool, action)
		end
	end
	if #pool == 0 then
		return nil
	end
	local shown = if orderOf(rarity) >= 1 then rarity else New.StartRarity
	if orderOf(shown) < 1 then
		return nil
	end
	local parts: { string } = {}
	local previous: Action? = nil
	for index = 1, UnboxPlan.MaxSteps - 1 do
		local candidates: { Action } = {}
		for _, action in pool do
			if action ~= previous or #pool == 1 then
				table.insert(candidates, action)
			end
		end
		local chosen = candidates[math.clamp(math.floor(pick(#candidates)), 1, #candidates)]
		parts[index] = `{chosen.Id}:{shown}`
		previous = chosen
	end
	table.insert(parts, `{finalAction.Id}:{shown}`)
	if type(luck) == "number" and luck >= 1 and luck < 1e6 then
		return `{table.concat(parts, ",")}|2|{string.format("%.2f", luck)}`
	end
	return `{table.concat(parts, ",")}|2`
end

-- Relit le texte d'un plan. nil s'il est inutilisable (action ou rareté inconnue, rareté qui redescend, trop long).
function UnboxPlan.parse(text: any): Plan?
	if type(text) ~= "string" or #text == 0 or #text > UnboxPlan.MaxLength then
		return nil
	end
	local body, oddsText = string.match(text, "^([^|]+)|(%d+)$")
	local luckText: string? = nil
	if body == nil then
		-- a462 (L-376) : chance de l'ouvreur en 3e partie.
		body, oddsText, luckText = string.match(text, "^([^|]+)|(%d+)|(%d+%.%d+)$")
	end
	local hitsText: string? = nil
	if body == nil then
		-- a523 (L-462) : gains des coups en 4e partie.
		body, oddsText, luckText, hitsText = string.match(text, "^([^|]+)|(%d+)|(%d+%.%d+)|([0-9S]+)$")
	end
	local odds = if oddsText then tonumber(oddsText) else nil
	if body == nil or odds == nil or odds < 1 or odds >= math.huge then
		return nil
	end
	local luck = if luckText then tonumber(luckText) else nil
	if luck and (luck < 1 or luck >= 1e6) then
		return nil
	end
	local hits: { string }? = nil
	if hitsText then
		if #hitsText > UnboxPlan.MaxSteps * 4 then
			return nil
		end
		local list: { string } = {}
		for kind in string.gmatch(hitsText, ".") do
			table.insert(list, kind)
		end
		hits = list
	end
	local steps: { Step } = {}
	local lastOrder = 0
	for part in string.gmatch(body, "[^,]+") do
		local id, rarity = string.match(part, "^(%w+):(%w+)$")
		local action = if id then actionsById[id] else nil
		local order = if rarity then orderOf(rarity) else 0
		if action == nil or rarity == nil or order < 1 or order < lastOrder or #steps >= UnboxPlan.MaxSteps then
			return nil
		end
		lastOrder = order
		table.insert(steps, { Action = action, Rarity = rarity })
	end
	if #steps == 0 then
		return nil
	end
	return { Steps = steps, Odds = odds, Luck = luck, Hits = hits }
end

-- Cote montrée avant la première action (index 0), puis au moment fort de l'action `index` : un nombre de la plage
-- de la rareté montrée, toujours plus haut d'une action à l'autre ; dans la dernière rareté, il reste sous la cote
-- finale du plan (affichée à la révélation).
function UnboxPlan.oddsAt(plan: Plan, index: number): number
	local steps = plan.Steps
	if index <= 0 then
		return (rangeOf(steps[1].Rarity))
	end
	index = math.min(index, #steps)
	local rarity = steps[index].Rarity
	local first, last = index, index
	while first > 1 and steps[first - 1].Rarity == rarity do
		first -= 1
	end
	while last < #steps and steps[last + 1].Rarity == rarity do
		last += 1
	end
	local size = last - first + 1
	local rank = index - first + 1
	local lo, hi = rangeOf(rarity)
	if last == #steps and plan.Odds >= lo and plan.Odds <= hi then
		return lo * (plan.Odds / lo) ^ (rank / (size + 1))
	end
	return lo * (hi / lo) ^ ((rank - 0.5) / size)
end

-- a287 (2026-11-21, Cantin ; Config/Unbox.New.OddsClimb) : la cote monte d'un bout à l'autre, jamais vers le bas. Une
-- seule courbe de Start (la vraie cote si elle est plus basse) à la vraie cote du plan, géométrique selon `f` (0 à 1) :
-- les coups des actions en font HitsShare (climbHit), les silhouettes le reste (climbSilhouette), la révélation finit
-- sur plan.Odds.
function UnboxPlan.climbs(): boolean
	return New.OddsClimb.Enabled == true
end

local function share(): number
	if UnboxPlan.luckClimbs() or UnboxPlan.hitLuck() then
		return 0 -- a462 (L-376) : les coups font monter la chance, la cote monte sur les silhouettes seules
	end
	local value = New.OddsClimb.HitsShare
	return if value == value then math.clamp(value, 0, 1) else 0.5
end

-- Courbe géométrique décalée de Offset : une petite vraie cote monte presque d'un pas égal à chaque fois (2, 5, 8…
-- vers 10, comme Cantin l'a décrit), une grande monte d'un facteur égal (1 IN 2 à 1 IN 4,8M).
function UnboxPlan.climb(plan: Plan, f: number): number
	local final = math.max(plan.Odds, 1)
	local start = New.OddsClimb.Start
	start = if start == start then math.clamp(start, 1, final) else 1
	local offset = New.OddsClimb.Offset
	offset = if offset == offset then math.max(offset, 0) else 0
	local x = if f == f then math.clamp(f, 0, 1) else 0
	return (start + offset) * ((final + offset) / (start + offset)) ^ x - offset
end

-- Cote après le coup `hit` (sur `hits` attendus) de l'action `index` : l'action entière (hit = hits) de la dernière
-- action (l'éclatement) = HitsShare de la montée.
function UnboxPlan.climbHit(plan: Plan, index: number, hit: number, hits: number): number
	local n = math.max(#plan.Steps, 1)
	local part = if hits > 0 then math.clamp(hit / hits, 0, 1) else 1
	local done = (math.clamp(index, 1, n) - 1 + part) / n
	return UnboxPlan.climb(plan, share() * done)
end

-- Cote de la silhouette `index` sur `count` : entre HitsShare et la vraie cote, qui reste pour la révélation.
function UnboxPlan.climbSilhouette(plan: Plan, index: number, count: number): number
	local c = math.max(count, 1)
	local s = share()
	return UnboxPlan.climb(plan, s + (1 - s) * math.clamp(index, 0, c) / (c + 1))
end

-- a462 (L-376) : chance (luck) montrée après le coup `hit` (sur `hits` attendus) de l'action `index` : de ×1 à la chance
-- du plan (plan.Luck ; ×1 sans elle), d'un facteur égal à chaque coup ; atteinte au moment fort de l'avant-dernière
-- action (au coup final, le colis éclate et la cote prend la place de la chance).
function UnboxPlan.luckHit(plan: Plan, index: number, hit: number, hits: number): number
	local n = math.max(#plan.Steps - 1, 1)
	local part = if hits > 0 then math.clamp(hit / hits, 0, 1) else 1
	local done = (math.clamp(index, 1, n) - 1 + part) / n
	local luck = plan.Luck or 1
	return luck ^ math.clamp(done, 0, 1)
end

-- L-567 (Features.UnboxCounterV2) : la montée de la chance pendant les coups, telle que la scène la fait pas à pas
-- (Controllers/Reveal/Unbox : onImpact, momentFort, showHits), aux durées de repli. Rend la chance réelle d'arrivée (la
-- plus haute atteinte avant le coup qui fait éclater le colis ; `start` s'il n'y a aucune montée), puis les instants de
-- sa première et de sa dernière montée (s depuis la fin de l'intro ; nil sans montée). `start` : la chance montrée au
-- départ ; `hitImpacts` : Impacts attendus avant le coup final (gains des coups, hitsUpTo). Le compteur v2 monte d'un
-- trait jusqu'à cette même arrivée : la valeur finale montrée ne change pas (décision de Cantin du 01/12 gardée).
function UnboxPlan.luckClimb(plan: Plan, moves: { Move }, start: number, hitImpacts: number): (number, number?, number?)
	local hits = plan.Hits
	local best = start
	local first: number? = nil
	local last: number? = nil
	local clock = 0
	local offset = 0
	for index, move in moves do
		local action = move.Action
		if move.Teleport or index > 1 then
			clock += UnboxPlan.transition(move.Teleport)
		end
		local duration = UnboxPlan.actionTime(action)
		local count = #action.Impacts
		for hit = 1, count do
			local strong = hit >= count
			if strong and index >= #plan.Steps then
				break -- le coup qui fait éclater le colis : la cote prend la place de la chance
			end
			local target: number
			if hits ~= nil then
				target = UnboxPlan.hitsFinal(plan.Luck or 1, hits, UnboxPlan.hitsUpTo(#hits, offset + hit, hitImpacts))
			elseif strong then
				target = UnboxPlan.luckHit(plan, index, 1, 1)
			else
				target = UnboxPlan.luckHit(plan, index, hit, count)
			end
			if target > best + 1e-6 then
				local at = clock + duration * action.Impacts[hit]
				best = target
				first = first or at
				last = at
			end
		end
		offset += count
		clock += duration
	end
	return best, first, last
end

-- L-599 (Clément 02/12 : « pas continu, mais à des moments cruciaux ») : interrupteur Features.UnboxCounterSteps
-- (partout) ou UnboxCounterStepsDev (jeu DEV seulement) : le compteur v2 monte par paliers, avec des arrêts.
function UnboxPlan.counterSteps(): boolean
	return featureOn("UnboxCounterSteps")
end

-- L-599 : arrêts (chances montrées, croissantes, la dernière = `to`) d'une montée du compteur de `from` à `to`. Les
-- seuils `mins` (MinLuck des Tier_NN) strictement entre les deux d'abord ; trop : gardés à intervalles réguliers (le
-- plus haut compris) jusqu'à Max − 1 ; trop peu : l'écart le plus grand (en rapport) coupé en deux, à mi-chemin
-- géométrique, jusqu'à Min arrêts. Montée vide (to ≤ from ou from ≤ 0) : { to }.
function UnboxPlan.counterStops(from: number, to: number, mins: { number }?): { number }
	local cfg = New.CounterSteps
	if not (from > 0 and to > from) then
		return { to }
	end
	local inner: { number } = {}
	local given: { number } = mins or {}
	for _, min in given do
		if min > from * (1 + 1e-6) and min < to * (1 - 1e-6) then
			table.insert(inner, min)
		end
	end
	table.sort(inner)
	local keep = math.max(math.floor(cfg.Max) - 1, 0)
	local stops: { number } = {}
	if #inner > keep then
		for i = 1, keep do
			table.insert(stops, inner[math.ceil(i * #inner / keep)])
		end
	else
		stops = inner
	end
	table.insert(stops, to)
	while #stops < math.floor(cfg.Min) do
		local best, bestGap, previous = 1, -1, from
		for index, stop in stops do
			local gap = stop / previous
			if gap > bestGap then
				best, bestGap = index, gap
			end
			previous = stop
		end
		local low = if best == 1 then from else stops[best - 1]
		table.insert(stops, best, math.sqrt(low * stops[best]))
	end
	return stops
end

-- L-599 : chance montrée à l'avancement `p` (0 à 1) de la montée de `from` aux arrêts `stops` (counterStops) : parts
-- égales, chacune monte (Quad Out, à rapport constant) sur (1 − Hold) de sa part puis reste à l'arrêt ; `stops` en
-- entier à p = 1. Rend aussi le nombre d'arrêts atteints (pour la bulle à chaque arrêt).
function UnboxPlan.counterStepped(p: number, from: number, stops: { number }): (number, number)
	local n = #stops
	if n == 0 then
		return from, 0
	end
	local hold = math.clamp(New.CounterSteps.Hold, 0, 0.95)
	local x = math.clamp(p, 0, 1) * n
	local index = math.min(math.floor(x) + 1, n)
	local c = math.clamp((x - (index - 1)) / (1 - hold), 0, 1)
	local low = if index == 1 then from else stops[index - 1]
	local high = stops[index]
	local eased = 1 - (1 - c) * (1 - c)
	local value = if c >= 1 or low <= 0 or high <= low then high else low * (high / low) ^ eased
	return value, if c >= 1 then index else index - 1
end

-- L-600 (Clément 02/12, décisions de Cantin du 05/12) : interrupteur Features.UnboxSilhouettesPrevZone (partout) ou
-- UnboxSilhouettesPrevZoneDev (jeu DEV seulement) : en zone N ≥ 2, les silhouettes sont tous les objets de la zone N − 1,
-- du plus courant au plus rare, chacun avec son « 1 IN » (sans mutation), puis l'objet gagné (sa vraie cote).
function UnboxPlan.prevZone(): boolean
	return featureOn("UnboxSilhouettesPrevZone")
end

export type Shadow = { Id: string, OneIn: number? }

-- L-600 : les objets du défilé dans l'ordre de leur chance, du plus courant (petit « 1 IN ») au plus rare ; ceux sans
-- cote d'abord (le compteur n'y bouge pas), puis à égalité par Id. Copie, la liste donnée n'est pas touchée.
function UnboxPlan.prevZoneOrder(list: { Shadow }): { Shadow }
	local out = table.clone(list)
	table.sort(out, function(a: Shadow, b: Shadow): boolean
		local x, y = a.OneIn, b.OneIn
		if x == nil or y == nil then
			if (x == nil) ~= (y == nil) then
				return x == nil
			end
			return a.Id < b.Id
		end
		if x ~= y then
			return x < y
		end
		return a.Id < b.Id
	end)
	return out
end

-- L-600 : durée (s) d'une silhouette du défilé de `count` silhouettes (objets de la zone d'avant + l'objet gagné) :
-- New.SilhouetteStep, raccourci pour que les count − 1 pas tiennent en New.PrevZone.MaxSpan au plus.
function UnboxPlan.prevZoneStep(count: number): number
	local steps = math.max(math.floor(count) - 1, 1)
	return math.min(New.SilhouetteStep, New.PrevZone.MaxSpan / steps)
end

-- Cantin 06/12 (suite de L-600, aperçu DEV) : interrupteur Features.UnboxItemRoll (partout) ou UnboxItemRollDev (jeu DEV
-- seulement) : à l'ouverture d'un colis de rayon de magasin PNJ, un défilement d'objets des zones d'avant remplace le
-- passage des silhouettes (Config/Unbox.New.ItemRoll, Controllers/Reveal/Unbox). Décoratif : le résultat vient du serveur.
function UnboxPlan.itemRoll(): boolean
	return featureOn("UnboxItemRoll")
end

-- Défilement : l'instant (s depuis le début de la phase) où chaque objet apparaît, dans l'ordre, et sa sorte : « Roll »
-- (un objet du défilement), « Feint » (l'objet qui se pose, sons coupés), « After » (un objet rapide après le
-- sursaut), « Real » (l'objet gagné, toujours le dernier). Window : durée de la phase (celle des silhouettes ; règle
-- Slow du 07/12 : allongée de Extra quand elle ne suffit pas, Squeeze = part gardée de la courbe, 1 = entière) ;
-- l'objet gagné apparaît à RealAt et reste Land × Factor, jusqu'à Window pile. Count : objets du défilement principal
-- (le dernier : l'objet gagné, ou celui de la feinte) ; Factor ≤ 1 : tout accéléré pour tenir, sauf la pause de la
-- feinte ; Pause : durée de cette pause (0 sans feinte) ; Lead : temps avant le premier objet ; FirstHold : temps en
-- plus du premier objet ; FeintAt, CutAt, JoltAt : pose de l'objet de la feinte, coupure des sons, fin de la pause
-- (nil sans feinte). Retour de Cantin (06/12, animation de base) : le colis a disparu à l'éclatement, c'est l'objet
-- posé qui sursaute, à la fin de sa pause (Reveal/Unbox : de JoltAt − JoltTime à JoltAt), puis les objets rapides.
export type Roll = {
	Window: number,
	Feint: boolean,
	Pause: number,
	Count: number,
	After: number,
	Factor: number,
	Extra: number,
	Squeeze: number,
	Lead: number,
	FirstHold: number,
	Times: { number },
	Kinds: { string },
	RealAt: number,
	FeintAt: number?,
	CutAt: number?,
	JoltAt: number?,
}

-- Durée de la phase des silhouettes de `count` silhouettes au pas `step` (Reveal/Unbox, phase « Silhouettes » : count − 1
-- pas, puis Suspense sur la dernière) : le temps que le défilement occupe à sa place.
function UnboxPlan.rollWindow(count: number, step: number?): number
	return math.max(math.floor(count) - 1, 0) * (step or New.SilhouetteStep) + New.Suspense
end

-- V0 Cantin 07/12 (« on ne voit pas bien tous les items qui pop, c'est trop rapide » ; choix B) : règle de durée du
-- défilement, New.ItemRoll.Slow.Enabled (sous l'interrupteur UnboxItemRoll). Allumée : toujours Count objets, le premier
-- au moins Slow.FirstInterval, chaque autre au moins Slow.MinInterval, et la phase s'allonge quand le temps des
-- silhouettes ne suffit pas (UnboxPlan.roll : Window, Extra). Coupée : le défilement d'avant, exactement.
function UnboxPlan.rollSlow(): boolean
	local slow: any = (New.ItemRoll :: any).Slow
	return type(slow) == "table" and slow.Enabled == true
end

-- Les count − 1 intervalles (s) du défilement de `count` objets, de FirstInterval à LastInterval : progression
-- géométrique (Curve = 1, la vitesse monte régulièrement) ; Curve > 1 : les premiers restent lents plus longtemps.
-- Règle Slow (07/12) : de Slow.FirstInterval à Slow.MinInterval, même courbe (la courbe entière, avant resserrement).
function UnboxPlan.rollIntervals(count: number): { number }
	local R = New.ItemRoll
	local first = math.max(R.FirstInterval, 1e-3)
	local last = math.max(R.LastInterval, 1e-3)
	if UnboxPlan.rollSlow() then
		last = math.max(R.Slow.MinInterval, 1e-3)
		first = math.max(R.Slow.FirstInterval, last)
	end
	local curve = math.max(R.Curve, 0.05)
	local m = math.max(math.floor(count) - 1, 0)
	local out: { number } = {}
	for k = 1, m do
		local p = if m <= 1 then 0 else (k - 1) / (m - 1)
		out[k] = first * (last / first) ^ (p ^ curve)
	end
	return out
end

local function sum(list: { number }): number
	local total = 0
	for _, value in list do
		total += value
	end
	return total
end

-- Règle Slow (V0 Cantin 07/12) : le plan de UnboxPlan.roll, décrit là-bas.
local function slowRoll(window: number, feint: boolean, after: number?): Roll
	local R = New.ItemRoll
	local S = R.Slow
	local count = math.max(math.floor(R.Count), 2)
	local lo, hi = R.FeintAfter[1], R.FeintAfter[2]
	local extra = if feint then math.clamp(math.floor(after or lo), math.min(lo, hi), math.max(lo, hi)) else 0
	local land = math.max(R.Land, 0)
	local pause = if feint then math.max(R.FeintPause, 0) else 0
	local floor = math.max(S.MinInterval, 1e-3)
	local first = math.max(S.FirstInterval, floor)
	local intervals = UnboxPlan.rollIntervals(count) -- la courbe entière, de `first` à `floor`
	local fixed = pause + extra * floor + land
	local whole = sum(intervals)
	local least = first + (count - 2) * floor -- tous les intervalles au minimum
	local squeeze = 1
	if S.Squeeze == true and whole > least then
		squeeze = math.clamp((window - fixed - least) / (whole - least), 0, 1)
	end
	for k = 1, #intervals do
		local min = if k == 1 then first else floor
		intervals[k] = min + math.max(intervals[k] - min, 0) * squeeze
	end
	local need = sum(intervals) + fixed
	local phase = math.max(window, need)
	local spare = math.max(phase - need, 0)
	local hold = math.min(spare, math.max(R.FirstHoldMax, 0))
	local lead = spare - hold
	local times: { number } = {}
	local kinds: { string } = {}
	local t = lead
	for k = 1, count do
		times[k] = t
		kinds[k] = "Roll"
		if k < count then
			t += intervals[k] + (if k == 1 then hold else 0)
		end
	end
	local roll: Roll = {
		Window = phase,
		Feint = feint,
		Pause = pause,
		Count = count,
		After = extra,
		Factor = 1,
		Extra = phase - window,
		Squeeze = squeeze,
		Lead = lead,
		FirstHold = hold,
		Times = times,
		Kinds = kinds,
		RealAt = t,
		FeintAt = nil,
		CutAt = nil,
		JoltAt = nil,
	}
	if feint then
		kinds[count] = "Feint"
		roll.FeintAt = t
		roll.CutAt = t + math.clamp(R.FeintCutDelay, 0, pause)
		t += pause
		roll.JoltAt = t
		for _ = 1, extra do
			table.insert(times, t)
			table.insert(kinds, "After")
			t += floor
		end
		table.insert(times, t)
		table.insert(kinds, "Real")
	else
		kinds[count] = "Real"
	end
	roll.RealAt = t
	return roll
end

-- Plan du défilement dans `window` s ; `feint` : avec feinte, `after` objets rapides après le sursaut (borné à
-- FeintAfter). Trop long : des objets sont retirés jusqu'à MinCount (les intervalles vont toujours de FirstInterval à
-- LastInterval), puis tout est accéléré d'autant (Factor), sauf la pause de la feinte (Pause). Trop court : le premier objet reste jusqu'à FirstHoldMax de
-- plus, le reste du temps passe avant lui (Lead). Dans tous les cas, l'objet gagné finit à `window` pile.
-- Règle Slow (V0 Cantin 07/12, UnboxPlan.rollSlow) : rien n'est retiré ni accéléré. Les Count − 1 intervalles vont de
-- Slow.FirstInterval à Slow.MinInterval ; `window` plus court que cette courbe : avec Slow.Squeeze, chaque intervalle se
-- resserre vers son minimum (le premier : FirstInterval, les autres : MinInterval) de la même part (Squeeze, 1 = courbe
-- entière, 0 = tous au minimum) ; la pause de la feinte (FeintPause), ses objets rapides (MinInterval chacun) et la pose
-- de l'objet gagné (Land) gardent leur durée. La phase dure max(window, ce total) : Window, et Extra = Window − window ;
-- l'objet gagné finit à Window (à l'arrondi près), et tout ce qui suit la phase est décalé de Extra (Reveal/Unbox).
function UnboxPlan.roll(window: number, feint: boolean, after: number?): Roll
	local R = New.ItemRoll
	window = math.max(window, 0)
	if UnboxPlan.rollSlow() then
		return slowRoll(window, feint, after)
	end
	local count = math.max(math.floor(R.Count), 2)
	local minCount = math.clamp(math.floor(R.MinCount), 2, count)
	local lo, hi = R.FeintAfter[1], R.FeintAfter[2]
	local extra = if feint then math.clamp(math.floor(after or lo), math.min(lo, hi), math.max(lo, hi)) else 0
	local land = math.max(R.Land, 0)
	local pause = if feint then math.max(R.FeintPause, 0) else 0
	local last = math.max(R.LastInterval, 1e-3)
	local function length(c: number): number
		return sum(UnboxPlan.rollIntervals(c)) + pause + extra * last + land
	end
	while count > minCount and length(count) > window + 1e-9 do
		count -= 1
	end
	local natural = length(count)
	local factor = if natural > window and natural > 0 then window / natural else 1
	-- Retour de Cantin (06/12, « la feinte ne marche pas ») : accélérée comme le reste, la pause de la feinte tombait à
	-- 0,16 s en Commun (0,27 s en Peu commun), aussi courte que la pose de l'objet gagné : rien ne se voyait. Elle garde
	-- sa durée (FeintPause, au plus la moitié de la fenêtre) ; le reste est accéléré d'autant, la fin ne bouge pas.
	local held = pause * factor
	if feint and factor < 1 then
		held = math.max(math.min(pause, window / 2), held)
		local rest = natural - pause
		factor = if rest > 0 then math.max(window - held, 0) / rest else factor
	end
	local spare = math.max(window - (natural - pause) * factor - held, 0)
	local hold = math.min(spare, math.max(R.FirstHoldMax, 0))
	local lead = spare - hold
	local times: { number } = {}
	local kinds: { string } = {}
	local t = lead
	local intervals = UnboxPlan.rollIntervals(count)
	for k = 1, count do
		times[k] = t
		kinds[k] = "Roll"
		if k < count then
			t += intervals[k] * factor + (if k == 1 then hold else 0)
		end
	end
	local roll: Roll = {
		Window = window,
		Feint = feint,
		Pause = held,
		Count = count,
		After = extra,
		Factor = factor,
		Extra = 0,
		Squeeze = 1,
		Lead = lead,
		FirstHold = hold,
		Times = times,
		Kinds = kinds,
		RealAt = t,
		FeintAt = nil,
		CutAt = nil,
		JoltAt = nil,
	}
	if feint then
		kinds[count] = "Feint"
		roll.FeintAt = t
		roll.CutAt = t + math.clamp(R.FeintCutDelay, 0, pause) * (if pause > 0 then held / pause else 0)
		t += held
		roll.JoltAt = t
		for _ = 1, extra do
			table.insert(times, t)
			table.insert(kinds, "After")
			t += last * factor
		end
		table.insert(times, t)
		table.insert(kinds, "Real")
	else
		kinds[count] = "Real"
	end
	roll.RealAt = t
	return roll
end

-- Règle Slow (V0 Cantin 07/12) : temps (s) ajouté à la phase du défilement quand le temps des silhouettes `window` ne
-- suffit pas (0 : défilement ou règle coupés, ou temps suffisant) ; `feint`, `after` : comme UnboxPlan.roll.
function UnboxPlan.rollExtra(window: number, feint: boolean?, after: number?): number
	if not (UnboxPlan.itemRoll() and UnboxPlan.rollSlow()) then
		return 0
	end
	return UnboxPlan.roll(window, feint == true, after).Extra
end

-- Règle Slow : le plus long allongement pour `window` (feinte, le plus d'objets rapides) : plafonds du serveur et du
-- client (afterBurst, `bound`).
function UnboxPlan.rollExtraMax(window: number): number
	local feintAfter = New.ItemRoll.FeintAfter
	return UnboxPlan.rollExtra(window, true, math.max(feintAfter[1], feintAfter[2]))
end

-- Nombre de 0 (compris) à 1 (exclu) tiré du texte `text` (FNV-1a 32 bits) : le même chez tous les clients pour une même
-- ouverture (tirages décoratifs du défilement, jamais le résultat).
function UnboxPlan.rollHash(text: string): number
	local h = 2166136261
	for i = 1, #text do
		h = bit32.bxor(h, string.byte(text, i))
		h = (bit32.lshift(h, 24) + h * 403) % 4294967296 -- × 16777619 (2^24 + 403) sans dépasser 2^53
	end
	return h / 4294967296
end

-- Feinte ou non, et le nombre d'objets après elle : `forced` (réglage de l'admin, « Normal » ou « Feint ») d'abord ;
-- sinon tirage décoratif de FeintChance sur `seed` (le même chez tous les clients).
function UnboxPlan.rollFeint(seed: string, forced: string?): (boolean, number)
	local R = New.ItemRoll
	local lo, hi = math.min(R.FeintAfter[1], R.FeintAfter[2]), math.max(R.FeintAfter[1], R.FeintAfter[2])
	local after = lo + math.min(math.floor(UnboxPlan.rollHash(seed .. "|after") * (hi - lo + 1)), hi - lo)
	local feint = if forced == "Feint" then true
		elseif forced == "Normal" then false
		else UnboxPlan.rollHash(seed .. "|feint") < R.FeintChance
	return feint, after
end

-- `n` objets du défilement pris dans `pool` (Ids, sans l'objet gagné), mélangés à partir de `seed` : tous différents
-- tant que le pool suffit, puis le mélange recommence, jamais deux fois le même de suite. Pool vide : liste vide.
function UnboxPlan.rollPick(pool: { string }, n: number, seed: string): { string }
	local out: { string } = {}
	if #pool == 0 then
		return out
	end
	local round = 0
	while #out < n do
		round += 1
		local deck = table.clone(pool)
		for i = #deck, 2, -1 do
			local j = 1 + math.floor(UnboxPlan.rollHash(`{seed}|{round}|{i}`) * i)
			deck[i], deck[j] = deck[j], deck[i]
		end
		if #deck > 1 and deck[1] == out[#out] then
			deck[1], deck[#deck] = deck[#deck], deck[1]
		end
		for _, id in deck do
			if #out >= n then
				break
			end
			table.insert(out, id)
		end
	end
	return out
end

-- Cantin 09/12 (V0 validée) : interrupteur Features.UnboxRollOdds (partout) ou UnboxRollOddsDev (jeu DEV seulement),
-- sous UnboxItemRoll : chaque objet du défilement montre son « 1 IN N » (le calcul de la carte de révélation), et ils
-- défilent du plus courant au plus rare jusqu'à l'objet gagné ; la feinte, plus rare que lui, reste l'exception. Jamais
-- le nom de la rareté avant la révélation. Décoratif et local. Coupé : le défilement d'avant, exactement.
function UnboxPlan.rollOdds(): boolean
	return featureOn("UnboxRollOdds")
end

-- Un objet montrable du défilement : son Id et sa cote montrée avant arrondi (Value : ce que la carte de révélation
-- passerait à UnboxPlan.oddsText si c'était l'objet gagné).
export type RollEntry = { Id: string, Value: number }

-- Cantin 09/12 (UnboxRollOdds) : les objets des places de `kinds` (UnboxPlan.roll), sauf la dernière (l'objet gagné),
-- tirés de `pool` à partir de `seed`. `won` : la cote montrée de l'objet gagné (Value), `wonId` : son Id. Comparaisons
-- sur le nombre écrit (UnboxPlan.oddsShown). Places « Roll » et « After » : des objets de cote ≤ celle de l'objet
-- gagné, mélangés (rollPick : doublons quand il en manque), puis rangés du plus courant au plus rare sur toute la série
-- (les objets rapides d'après la feinte sont donc les plus rares, toujours ≤ l'objet gagné). Aucun objet éligible :
-- l'objet gagné lui-même à ces places (sa cote). Place « Feint » : un objet de cote > celle de l'objet gagné ; aucun :
-- nil (le client refait le plan sans feinte).
function UnboxPlan.rollRise(pool: { RollEntry }, kinds: { string }, won: number, wonId: string, seed: string): { RollEntry }?
	local limit = UnboxPlan.oddsShown(won)
	local low: { RollEntry } = {}
	local high: { RollEntry } = {}
	local byId: { [string]: RollEntry } = {}
	for _, entry in pool do
		if entry.Id ~= wonId and byId[entry.Id] == nil and entry.Value == entry.Value then
			byId[entry.Id] = entry
			table.insert(if UnboxPlan.oddsShown(entry.Value) <= limit then low else high, entry)
		end
	end
	local slots = 0
	local feintAt: number? = nil
	for index = 1, #kinds - 1 do
		if kinds[index] == "Feint" then
			feintAt = index
		else
			slots += 1
		end
	end
	local feintEntry: RollEntry? = nil
	if feintAt then
		if #high == 0 then
			return nil
		end
		table.sort(high, function(a: RollEntry, b: RollEntry): boolean
			return a.Id < b.Id
		end)
		feintEntry = high[1 + math.min(math.floor(UnboxPlan.rollHash(seed .. "|feintItem") * #high), #high - 1)]
	end
	local ids: { string } = {}
	for _, entry in low do
		table.insert(ids, entry.Id)
	end
	table.sort(ids)
	local picked: { RollEntry } = {}
	for _, id in UnboxPlan.rollPick(ids, slots, seed) do
		table.insert(picked, byId[id])
	end
	while #picked < slots do
		table.insert(picked, { Id = wonId, Value = won })
	end
	table.sort(picked, function(a: RollEntry, b: RollEntry): boolean
		local x, y = UnboxPlan.oddsShown(a.Value), UnboxPlan.oddsShown(b.Value)
		if x ~= y then
			return x < y
		end
		return a.Id < b.Id
	end)
	local out: { RollEntry } = {}
	local next = 1
	for index = 1, #kinds - 1 do
		if index == feintAt then
			out[index] = feintEntry :: RollEntry
		else
			out[index] = picked[next]
			next += 1
		end
	end
	return out
end

-- L-755 point 1 (Clément 11/12, validé par Cantin le 11/12) : interrupteur Features.UnboxOddsCountUp (partout) ou
-- UnboxOddsCountUpDev (jeu DEV seulement), avec les cotes du défilement (UnboxRollOdds) : le « 1 IN N » devient un
-- compteur qui monte en continu jusqu'à la cote de l'objet gagné (countAnchors, countAt). Décoratif et local. Coupé :
-- la cote de chaque objet, exactement comme avant.
function UnboxPlan.oddsCountUp(): boolean
	return featureOn("UnboxOddsCountUp")
end

-- Échelle du compteur : les nombres que UnboxPlan.oddsText écrit tels quels (Formulas.UnboxOdds : 1 à 99, puis 2
-- chiffres significatifs : 100, 110… 990, 1 000, 1 100…), tous écrits différemment (« 99 », « 1.1K », « 11K », « 1.1M »).
local function ladderStep(value: number): number
	if value < 100 then
		return 1
	end
	return 10 ^ (math.floor(math.log10(value) + 1e-12) - 1)
end

-- Le plus grand nombre de l'échelle ≤ `value` (au moins MIN_ONE_IN : « 1 IN 1 » n'existe pas, Cantin 11/12).
local function ladderFloor(value: number): number
	if not (value >= MIN_ONE_IN) then
		return MIN_ONE_IN
	end
	if value == math.huge then
		return value
	end
	local step = ladderStep(value)
	return math.max(math.floor(value / step * (1 + 1e-12)) * step, MIN_ONE_IN)
end

-- Le cran suivant et le cran d'avant d'un nombre de l'échelle (le cran d'avant de 1 : 1).
function UnboxPlan.countNext(value: number): number
	return ladderFloor(value) + ladderStep(ladderFloor(value))
end

function UnboxPlan.countPrev(value: number): number
	return ladderFloor(ladderFloor(value) * (1 - 1e-9))
end

UnboxPlan.countFloor = ladderFloor

-- Cote montrée par le compteur à l'apparition de chaque objet du défilement (`times` : roll.Times, la dernière entrée
-- = l'objet gagné). `start` : la cote de l'objet le plus courant du défilement ; `won` : la cote de l'objet gagné (ce
-- que la carte passe à oddsText). La dernière = oddsShown(won), le nombre exact de la carte ; les autres suivent la
-- courbe 1 − (1 − u)^Ease (u : part du temps, de la 1re apparition à celle de l'objet gagné) en échelle logarithmique,
-- arrondies vers le bas sur l'échelle, puis écartées d'un cran au moins d'un objet au suivant (vers le haut, puis sous
-- la cote gagnée) : jamais deux fois la même à la suite, sauf si l'échelle n'a pas assez de crans entre 1 et la cote
-- gagnée (colis très courant), où les premiers objets partagent alors le plus petit (jamais une baisse).
function UnboxPlan.countAnchors(times: { number }, start: number, won: number): { number }
	local n = #times
	local target = ladderFloor(UnboxPlan.oddsShown(won))
	local low = math.min(ladderFloor(start), target)
	local ease = Unbox.RollOdds.CountUp.Ease
	ease = if ease == ease and ease > 0 then ease else 1
	local first, last = times[1] or 0, times[n] or 0
	local span = last - first
	local ratio = if target < math.huge then math.log(target / low) else 0
	local anchors: { number } = {}
	for i = 1, n do
		local u = if span > 1e-9 then math.clamp((times[i] - first) / span, 0, 1) elseif n > 1 then (i - 1) / (n - 1) else 1
		local shaped = 1 - (1 - u) ^ ease
		anchors[i] = math.min(ladderFloor(low * math.exp(ratio * shaped)), target)
	end
	if n == 0 then
		return anchors
	end
	anchors[n] = target
	for i = 2, n - 1 do
		anchors[i] = math.max(anchors[i], UnboxPlan.countNext(anchors[i - 1]))
	end
	for i = n - 1, 1, -1 do
		anchors[i] = math.min(anchors[i], UnboxPlan.countPrev(anchors[i + 1]))
	end
	return anchors
end

-- Cote du compteur à l'instant `t` de la phase (même temps que roll.Times) : de l'objet `i` au suivant, elle monte en
-- continu (échelle logarithmique, arrondie vers le bas) de anchors[i] jusqu'au cran sous anchors[i + 1], qui n'apparaît
-- qu'avec l'objet suivant ; à partir de l'objet gagné : sa cote exacte. Jamais une baisse quand `t` avance.
function UnboxPlan.countAt(times: { number }, anchors: { number }, t: number): number
	local n = math.min(#times, #anchors)
	if n == 0 then
		return MIN_ONE_IN
	end
	if t >= times[n] - 1e-9 then
		return anchors[n]
	end
	local i = 1
	while i < n - 1 and t >= times[i + 1] - 1e-9 do
		i += 1
	end
	local a, b = anchors[i], anchors[i + 1]
	local dt = times[i + 1] - times[i]
	if b <= a or dt <= 1e-9 or t <= times[i] then
		return a
	end
	local f = math.clamp((t - times[i]) / dt, 0, 1)
	return math.clamp(ladderFloor(a * (b / a) ^ f), a, math.max(UnboxPlan.countPrev(b), a))
end

-- Texte « 1 IN N » d'un nombre du compteur (au format de la carte : UnboxPlan.oddsText).
function UnboxPlan.countText(value: number): string
	return string.format(New.OddsText, UnboxPlan.formatOdds(ladderFloor(value)))
end

-- Texte « ×1.50 LUCK » (New.LuckText, comme BB_ShelfOpen.Row.Luck).
-- a523 (L-442, Features.LuckTiers) : allumé, au format de Shared/LuckTiers (×9.99, ×99.9, ×999, ×1.5K…), le même
-- sous ×10. Module absent (faux arbres des bancs) : le format d'avant.
local luckTiers: any = (function(): any
	local found, module = pcall(function(): any
		return script.Parent:FindFirstChild("LuckTiers")
	end)
	if not found or module == nil then
		return nil
	end
	local ok, result = pcall(require, module :: any)
	return if ok and type(result) == "table" then result else nil
end)()

function UnboxPlan.luckText(value: number): string
	if luckTiers and luckTiers.on() then
		return luckTiers.text(value)
	end
	return string.format(New.LuckText, value)
end

-- a523 : le nombre seul (« 3.40 », « 1.5K » avec les paliers), pour le Total du SUPER LUCK!.
function UnboxPlan.luckNumber(value: number): string
	if luckTiers and luckTiers.on() then
		return luckTiers.format(value)
	end
	return string.format("%.2f", value)
end

-- a523 (L-462) : un gain des coups (« 0.2 », « 0.25 », « 2.0 », « 15.5 », puis « 1.5K » avec les paliers) : deux
-- décimales au plus, sans zéro inutile après la première, pour que le gain montré soit celui qui s'ajoute.
function UnboxPlan.gainText(amount: number): string
	if amount >= 99.95 and luckTiers then
		return luckTiers.format(amount)
	end
	local text = string.format("%.2f", amount)
	return if string.sub(text, -1) == "0" then string.sub(text, 1, -2) else text
end

-- Cote montrée au départ (avant la première action).
function UnboxPlan.startOdds(plan: Plan): number
	return if UnboxPlan.climbs() then UnboxPlan.climb(plan, 0) else UnboxPlan.oddsAt(plan, 0)
end

-- L-441, L-538 (Cantin 28/11, variante B ; Shared/ZoneLuckScale, Config/ShelfOpen.ZoneDisplay) : échelle d'affichage par
-- zone, seulement pour un colis de rayon de magasin PNJ (RevealStarted.scaleZone, posé par StoreHeistService.startReveal
-- seul). Purement visuel : `value` reste la valeur réelle que la scène fait défiler (Controllers/Reveal/Unbox, state.odds),
-- seul le nombre montré change. Module absent (faux arbres des bancs) ou interrupteur coupé : aucune échelle.
local zoneScale: any = (function(): any
	local found, module = pcall(function(): any
		return script.Parent:FindFirstChild("ZoneLuckScale")
	end)
	if not found or module == nil then
		return nil
	end
	local ok, result = pcall(require, module :: any)
	return if ok and type(result) == "table" then result else nil
end)()

-- Échelle d'une scène : la zone envoyée par le serveur (1 à 6) et la luck achetée de l'ouvreur (OpenLuck.Bought, ×1
-- sans achat), si Features.ZoneLuckScale (ou ZoneLuckScaleDev en DEV) est allumé ; nil sinon (caisse exclusive, roue,
-- cadeaux : aucune zone envoyée), l'affichage d'avant.
function UnboxPlan.scaleOf(zone: any, bought: any): Scale?
	if zoneScale == nil or not zoneScale.on() then
		return nil
	end
	local z = zoneScale.zone(zone)
	if z == nil then
		return nil
	end
	local b = if type(bought) == "number" and bought == bought and bought >= 1 and bought < math.huge then bought else 1
	return { Zone = z, Bought = b }
end

-- Luck montrée pour la luck réelle `value` de la montée : de ×1 (départ) à luck(zone, plan.Luck) (fin). 01/12 (Cantin :
-- « à zone identique, une meilleure luck réellement appliquée par le serveur donne toujours un meilleur score final ») :
-- le point d'arrivée ne dépend que de la zone et de la vraie luck du plan (plan.Luck : la chance que le serveur a
-- appliquée au tirage, luck achetée et événement compris) ; les gains des coups (plan.Hits) ne règlent plus que les
-- étapes et le rythme de la montée (part de la montée = gains montrés ÷ gains tirés). Avant, l'arrivée suivait la luck
-- gonflée par les gains (jusqu'à ×4, tirés au hasard) : une vraie ×2 pouvait finir au-dessus d'une vraie ×6. Sans gains,
-- part de la montée en rapport de ×1 à plan.Luck (L-376). Sans `scale` : `value`.
function UnboxPlan.scaledLuck(plan: Plan, value: number, scale: Scale?): number
	if scale == nil or zoneScale == nil then
		return value
	end
	local hits = plan.Hits
	local real = math.max(plan.Luck or 1, 1)
	local from = if hits ~= nil then real else 1
	local to = if hits ~= nil then UnboxPlan.hitsFinal(from, hits) else real
	local t = zoneScale.progress(value, from, to, hits ~= nil)
	local final = zoneScale.luck(scale.Zone, real, 1)
	return zoneScale.rise(scale.Zone, "Luck", final, t)
end

-- L-604 (Features.LockpickOnOpen) : luck montrée pour la vraie luck `value` d'une ouverture avec crochetage, pendant la
-- série (elle monte à chaque test réussi) puis pendant la cinématique (la luck finale, base + crochetage, sans gain
-- visuel des coups) : la vraie valeur, ou, avec l'échelle de la zone (`scale`), la luck de cette zone pour cette vraie
-- luck (Shared/ZoneLuckScale.luck : la valeur sur laquelle scaledLuck finit pour plan.Luck = value). Croissante.
function UnboxPlan.pickLuckShown(value: number, scale: Scale?): number
	if scale == nil or zoneScale == nil then
		return value
	end
	return zoneScale.luck(scale.Zone, math.max(value, 1), 1)
end

-- Cote montrée pour la cote réelle `value` de la montée : du bas de la zone (départ, UnboxPlan.startOdds) à
-- odds(zone, plan.Odds) (révélation). Avec New.OddsClimb, la part de la montée est celle de UnboxPlan.climb (Offset
-- compris). Sans `scale` : `value`.
function UnboxPlan.scaledOdds(plan: Plan, value: number, scale: Scale?): number
	if scale == nil or zoneScale == nil then
		return value
	end
	local offset = 0
	if UnboxPlan.climbs() then
		local o = New.OddsClimb.Offset
		offset = if o == o then math.max(o, 0) else 0
	end
	local t = zoneScale.progress(value + offset, UnboxPlan.startOdds(plan) + offset, math.max(plan.Odds, 1) + offset, false)
	return zoneScale.rise(scale.Zone, "Odds", zoneScale.odds(scale.Zone, plan.Odds), t)
end

-- L-600 : « 1 IN » montré pour la cote `oneIn` d'un objet de la zone `zone` (silhouette du défilé de la zone d'avant) : à
-- l'échelle de cette zone (Shared/ZoneLuckScale.odds) si la scène a une échelle (`scale`), sinon la vraie cote.
function UnboxPlan.itemOddsShown(zone: number, oneIn: number, scale: Scale?): number
	if scale == nil or zoneScale == nil then
		return oneIn
	end
	return zoneScale.odds(zone, oneIn)
end

local function trim(text: string): string
	return (string.gsub(text, "%.0$", ""))
end

-- Zones 8 à 12 : au-delà de « 999T ».
local ODDS_STEPS: { { Size: number, Letter: string } } =
	{ { Size = 1e24, Letter = "Sp" }, { Size = 1e21, Letter = "Sx" }, { Size = 1e18, Letter = "Qi" }, { Size = 1e15, Letter = "Qa" } }

-- « 2.4 », « 37 », « 1.2K », « 60K », « 1.5M ». Vague 76 : « 23B » au-delà du milliard. L-538 (variante B) : « 1.2T » au-delà
-- du millier de milliards (cotes à l'échelle de la zone, Shared/ZoneLuckScale).
function UnboxPlan.formatOdds(value: number): string
	for _, step in ODDS_STEPS do
		if value >= step.Size * 0.9995 then
			return trim(string.format("%.1f", value / step.Size)) .. step.Letter
		end
	end
	if value >= 999_500_000_000 then
		return trim(string.format("%.1f", value / 1_000_000_000_000)) .. "T"
	elseif value >= 999_500_000 then
		return trim(string.format("%.1f", value / 1_000_000_000)) .. "B"
	elseif value >= 999_500 then
		return trim(string.format("%.1f", value / 1_000_000)) .. "M"
	elseif value >= 9_950 then
		return string.format("%d", math.floor(value / 1000 + 0.5)) .. "K"
	elseif value >= 999.5 then
		return trim(string.format("%.1f", value / 1000)) .. "K"
	elseif value >= 9.95 then
		return string.format("%d", math.floor(value + 0.5))
	end
	return trim(string.format("%.1f", value))
end

-- Texte de BB_UnboxOdds.Odds : « 1 IN 37 ». Vague 77 (a263) : la cote qui défile passe par le même arrondi que la
-- cote finale (Formulas.UnboxOdds : entier sous 100, 2 chiffres significatifs au-delà), jamais « 1 IN 8.4 ».
function UnboxPlan.oddsText(value: number): string
	return string.format(New.OddsText, UnboxPlan.formatOdds(UnboxPlan.oddsShown(value)))
end

-- Nombre que UnboxPlan.oddsText écrit pour `value` (le même arrondi) : Cantin 09/12 (UnboxRollOdds), les cotes du
-- défilement sont comparées sur ce que le joueur lit.
function UnboxPlan.oddsShown(value: number): number
	local rounded = if value >= 1 then Formulas.UnboxOdds(1 / value) else nil
	return math.max(rounded or value, MIN_ONE_IN)
end

-- a287 (2026-11-21) : texte de BB_Reveal.Odds, la cote finale du plan envoyé par le serveur (« 1 IN 37 ») ; nil sans
-- plan lisible (la ligne est cachée). L-538 : avec `scale` (UnboxPlan.scaleOf), la cote finale à l'échelle de la zone,
-- la même que la dernière de BB_UnboxOdds (UnboxPlan.scaledOdds) ; sans : la vraie cote.
function UnboxPlan.finalOddsText(text: any, scale: Scale?): string?
	local plan = UnboxPlan.parse(text)
	return if plan then UnboxPlan.oddsText(UnboxPlan.scaledOdds(plan, plan.Odds, scale)) else nil
end

-- Durée d'une action en repli codé, et la pause entre deux actions.
function UnboxPlan.actionTime(action: Action): number
	return action.Duration / speed()
end

function UnboxPlan.actionLimit(action: Action): number
	return action.Duration * New.ActionMaxFactor / speed()
end

function UnboxPlan.gap(): number
	return New.ActionGap / speed()
end

-- Du coup final à la révélation : éclat, une silhouette par rareté jusqu'à `rarity`, suspense, surexposition.
-- L-600 (`bound`, plafonds seulement) : avec le défilé des objets de la zone d'avant (UnboxPlan.prevZone), le défilé
-- peut durer jusqu'à New.PrevZone.MaxSpan, quelle que soit la rareté.
-- Règle Slow du défilement d'objets (V0 Cantin 07/12 ; `bound`, plafonds seulement) : la phase du défilement peut durer
-- plus que celle des silhouettes (UnboxPlan.rollExtraMax : 0 quand le défilement ou la règle sont coupés).
local function afterBurst(rarity: string, bound: boolean?): number
	local silhouettes = math.max(orderOf(rarity), 1)
	local span = (silhouettes - 1) * New.SilhouetteStep
	if bound and featureOn("UnboxSilhouettesPrevZone") then
		span = math.max(span, New.PrevZone.MaxSpan)
	end
	if bound then
		span += UnboxPlan.rollExtraMax(span + New.Suspense)
	end
	return New.BurstHold + span + New.Suspense + New.Overexpose
end

-- Vague 74 (a257, L-258) : place de chaque action ("Side" = celle de L-236, "Other" = de l'autre côté du colis,
-- "Top" = debout sur le couvercle), d'après New.Places.Cycle, la dernière toujours sur le colis. `stomp`, `slam` :
-- les animations Unbox_Stomp et Unbox_Slam existent ; sans elles, le tour du dessus se fait à côté (Side ou Other
-- selon l'action). Places coupées : toujours Side.
function UnboxPlan.places(count: number, stomp: boolean, slam: boolean): { string }
	local config = New.Places
	local cycle = config.Cycle
	local out: { string } = {}
	for index = 1, count do
		local place = "Side"
		if config.Enabled == true and #cycle > 0 then
			place = if index == count then "Top" else cycle[(index - 1) % #cycle + 1]
			if place == "Top" and not (if index == count then slam else stomp) then
				place = if index % 2 == 1 then "Side" else "Other"
			end
		end
		out[index] = place
	end
	return out
end

-- Ce que le perso joue à chaque action : sa place, l'action (Stomp ou Slam sur le colis, sinon celle du plan) et s'il
-- se téléporte avant (place différente de la précédente ; le perso commence à la place Side).
-- a593 (L-573) : `v5` (ouverture v5) : jamais sur le colis (ni Stomp ni Slam, même livrées) et le repli codé de New.V5.
function UnboxPlan.moves(plan: Plan, stomp: boolean, slam: boolean, v5: boolean?): { Move }
	local steps = plan.Steps
	if v5 == true then
		stomp, slam = false, false
	end
	local places = UnboxPlan.places(#steps, stomp, slam)
	local out: { Move } = {}
	local previous = "Side"
	for index, step in steps do
		local place = places[index]
		local action = step.Action
		if place == "Top" then
			action = if index == #steps then New.Places.Slam else New.Places.Stomp
		elseif v5 == true then
			action = UnboxPlan.v5Action(action)
		end
		out[index] = { Action = action, Place = place, Teleport = place ~= previous }
		previous = place
	end
	return out
end

-- Temps avant une action : téléportation (L-258) ou pause à la même place.
function UnboxPlan.transition(teleport: boolean): number
	return if teleport then New.Places.Teleport / speed() else UnboxPlan.gap()
end

-- De la fin de l'intro au moment fort de la dernière action, aux durées de repli ; `whole` (a593, ouverture v5) : à la
-- fin de la dernière action (la masse est jouée en entier avant la charge).
local function actionsTime(moves: { Move }, whole: boolean?): number
	local t = 0
	for index, move in moves do
		if move.Teleport or index > 1 then
			t += UnboxPlan.transition(move.Teleport)
		end
		local duration = UnboxPlan.actionTime(move.Action)
		if index < #moves or whole == true then
			t += duration
		else
			local impacts = move.Action.Impacts
			t += duration * (impacts[#impacts] or 1)
		end
	end
	return t
end

-- a593 (L-573) : de la fin de l'intro à la fin de la dernière action, aux durées de repli (le début de la charge v5).
function UnboxPlan.movesTime(moves: { Move }): number
	return actionsTime(moves, true)
end

-- Instant de la révélation (s depuis RevealStarted) d'un plan joué aux durées de repli ; `top` : Unbox_Stomp et
-- Unbox_Slam livrées. a593 : ouverture v5 allumée, la masse en entier puis la charge de `rarity` avant l'éclatement.
function UnboxPlan.revealAt(plan: Plan, rarity: string, top: boolean?): number
	if UnboxPlan.v5() then
		local moves = UnboxPlan.moves(plan, false, false, true)
		return New.Intro + actionsTime(moves, true) + UnboxPlan.chargeTime(rarity) + afterBurst(rarity)
	end
	return New.Intro + actionsTime(UnboxPlan.moves(plan, top == true, top == true)) + afterBurst(rarity)
end

-- De la révélation à la fin (Land), en repli codé : croissance et tenue de Config/Reveal.
function UnboxPlan.tailTime(sizeClass: string): number
	local fallback: any = Reveal.Fallback
	local grow: number = fallback.GrowTime[sizeClass] or fallback.GrowTime.Small
	local land: number = fallback.LandHold[sizeClass] or fallback.LandHold.Small
	return New.AfterReveal + grow + land
end

-- Durée la plus longue possible d'une scène de `count` actions (par défaut : la plus longue pour `rarity`, toutes
-- les améliorations comprises), sans marge : chaque action à la plus longue (Stomp compris), coupée à
-- ActionMaxFactor, chaque transition à la plus longue (téléportation comprise), puis la fin au budget qu'avait déjà la
-- croissance (Reveal.MaxSeconds − Fallback.OpenEnd : une animation Grow<Classe> du rig de Clément peut durer plus
-- que le repli).
-- a593 (L-573, ouverture v5 allumée) : ni Stomp ni Slam ; chaque action à son repli v5 (New.V5.Actions), la masse en
-- entier (coupée à ActionMaxFactor), puis la charge la plus longue de New.V5.Charge (quelle que soit la rareté).
function UnboxPlan.longest(rarity: string, sizeClass: string, count: number?): number
	local finalAction = actionsById[New.FinalAction]
	local v5 = UnboxPlan.v5()
	local places = New.Places.Enabled == true
	local step = if places and not v5 then UnboxPlan.actionLimit(New.Places.Stomp) else 0
	for _, action in New.Actions do
		if action ~= finalAction then
			step = math.max(step, UnboxPlan.actionLimit(if v5 then UnboxPlan.v5Action(action) else action))
		end
	end
	local move = math.max(UnboxPlan.gap(), if places then UnboxPlan.transition(true) else 0)
	local n = math.clamp(math.floor(count or UnboxPlan.count(rarity, Unbox.UpgradeMax)), 1, UnboxPlan.MaxSteps)
	local final: number
	if v5 then
		final = (if finalAction then UnboxPlan.actionLimit(UnboxPlan.v5Action(finalAction)) else 0) + UnboxPlan.chargeMax()
	else
		final = math.max(if finalAction then UnboxPlan.actionLimit(finalAction) else 0, if places then UnboxPlan.actionLimit(New.Places.Slam) else 0)
	end
	local maxSeconds: any = Reveal.MaxSeconds
	local budget: number = (maxSeconds[sizeClass] or maxSeconds.Small) - Reveal.Fallback.OpenEnd
	local tail = New.AfterReveal + math.max(budget, UnboxPlan.tailTime(sizeClass) - New.AfterReveal)
	local total = New.Intro + (n - 1) * (step + move) + move + final + afterBurst(rarity, true) + tail
	if UnboxPlan.openSequence() then
		-- L-725 : la séquence (Unbox_Open coupée à ActionMaxFactor, puis les étapes de croissance) ; le plus long des deux,
		-- pour qu'un client dont l'animation manque (l'ouverture d'avant) tienne aussi dans le plafond.
		local open = UnboxPlan.actionLimit(UnboxPlan.openAction())
		local swell = UnboxPlan.swellStages(n) * UnboxPlan.swellGap()
		if UnboxPlan.revealOnCrate() then
			swell = math.max(swell, UnboxPlan.crateMax()) -- L-789 : la montée sur le colis (tenue comprise) ; la fin d'avant gardée
		end
		total = math.max(total, New.Intro + open + swell + afterBurst(rarity, true) + tail)
	end
	return total
end

-- L-725 : instant de la révélation (s depuis RevealStarted) d'un plan joué par la séquence aux durées de repli : Intro,
-- Unbox_Open jusqu'à son Impact, les étapes de croissance, puis l'éclatement et la suite d'avant.
function UnboxPlan.sequenceRevealAt(plan: Plan, rarity: string): number
	local open = UnboxPlan.openAction()
	local impacts = open.Impacts
	return New.Intro + UnboxPlan.actionTime(open) * (impacts[1] or 1) + UnboxPlan.swellStages(#plan.Steps) * UnboxPlan.swellGap() + afterBurst(rarity)
end

-- Plafond du serveur (fin de la phase sans RevealDone) et plafond du client (la scène saute à sa fin), pour une
-- scène de `count` actions (le plan tiré ; par défaut la plus longue possible pour `rarity`).
-- L-935 (chef code 16/12, point h ; Features.UnboxV22Fixes et UnboxCinemaV22, Config/Lockpick.OnOpen.V22Fixes) : quand la
-- cinématique v22b est allumée, le plafond ne coupe jamais son film le plus long : au moins FilmSeconds + SoundSeconds +
-- CapMargin (24,7 + 6 + 8 s). Coupé, ou réglages absents : le plafond d'avant.
function UnboxPlan.serverMaxSeconds(rarity: string, sizeClass: string, count: number?): number
	local cap = UnboxPlan.longest(rarity, sizeClass, count) + New.ServerMargin
	if featureOn("UnboxV22Fixes") and featureOn("UnboxCinemaV22") then
		local ok, film = pcall(function(): number?
			local module = Config:FindFirstChild("Lockpick")
			local fixes = if module then (require(module :: any) :: any).OnOpen.V22Fixes else nil
			if type(fixes) ~= "table" then
				return nil
			end
			local total = fixes.FilmSeconds + fixes.SoundSeconds + fixes.CapMargin
			return if type(total) == "number" and total == total and total > 0 and total < 600 then total else nil
		end)
		if ok and type(film) == "number" and film > cap then
			cap = film
		end
	end
	return cap
end

function UnboxPlan.clientMaxSeconds(rarity: string, sizeClass: string, count: number?): number
	return UnboxPlan.longest(rarity, sizeClass, count) + New.ClientMargin
end

-- Durées typiques (actions de durée moyenne, repli codé) d'un objet `rarity` sorti d'un colis amélioré `upgrades`
-- fois (0 par défaut), `top` : Unbox_Stomp et Unbox_Slam livrées. Rend l'instant de la révélation, puis la durée
-- totale jusqu'à Land.
function UnboxPlan.typical(rarity: string, sizeClass: string, upgrades: number?, top: boolean?): (number, number)
	local finalAction = actionsById[New.FinalAction]
	local v5 = UnboxPlan.v5() -- a593 : le repli v5 (New.V5.Actions)
	local sum, n = 0, 0
	for _, action in New.Actions do
		if action ~= finalAction then
			sum += (if v5 then UnboxPlan.v5Action(action) else action).Duration
			n += 1
		end
	end
	local mean: Action = { Id = "Mean", Anim = "", React = "Jump", Duration = if n > 0 then sum / n else 0, Impacts = { 1 } }
	local count = UnboxPlan.count(rarity, upgrades)
	local steps: { Step } = {}
	for index = 1, count do
		steps[index] = { Action = if index == count and finalAction then finalAction else mean, Rarity = rarity }
	end
	local reveal = UnboxPlan.revealAt({ Steps = steps, Odds = 1 }, rarity, top)
	return reveal, reveal + UnboxPlan.tailTime(sizeClass)
end

return UnboxPlan
