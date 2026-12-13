--!strict
-- Reveal/ChestPlan (client, L-894 ; VFX-011 v5 d'Astra validée par Clément le 13/12 ; Features.UnboxChestV5 /
-- UnboxChestV5Dev ; valeurs : Config/RevealChest, Config/Unbox, Config/ShelfOpen) : la partition de l'ouverture v5, en
-- calculs purs (sans Roblox), recopiée de la démo tools/clement/colis_ouverture_v11_demo.luau (mêmes formules, mêmes
-- réglages lus dans Config). Module d'aide (sous-dossier : le Loader ne le démarre pas) ; joué par Reveal/Chest.
-- Rien n'est tiré ici : la rareté, l'objet, la luck (plan.Luck, plan.Hits), la cote finale (plan.Odds) et le poids
-- viennent du serveur (RevealStarted) ; les silhouettes, appâts et paliers 99 / 999 de la cote sont des images du
-- compteur, jamais une nouvelle chance.
--
-- Déroulé (s depuis le début de la scène) :
--   0 … Intro          le colis glisse et se pose ;
--   Hits[1] … F        un coup par palier de luck (Hits), le capot saute (LidHopBase + LidHopStep × coup degrés) et
--                      retombe ; la luck « ×N » monte par paliers (Steps) avec des pauses (Pauses) ;
--   F … B              feinte (rareté forte seulement) ;
--   Lift … Open        le capot entier s'ouvre (LidOpen, LidBack, LidRest) ;
--   Open … White       une silhouette noire à la fois (Shapes), la cote « 1 IN N » monte et se bloque sur les appâts
--                      (99 pendant Milestones[1].Hold, 999 pendant Milestones[2].Hold si la cible les dépasse) ;
--   Burst              rupture de la caisse (Color − Overexpose − React.Time : 0,38 s avant la couleur), invisible à
--                      Burst + React.Time / 2, fragments et fumée éteints à White ;
--   White … Color      la silhouette gagnante blanchit ;
--   Color … Turn       la couleur ; nom, rareté et poids entrent Overexpose s après ;
--   Turn … Pose        l'objet grandit, tourne et se pose ; Pose : revenu ; End : fin de la scène.
--
-- API :
--   ChestPlan.Build(input) -> (Partition?, string?)   nil et la raison si la partition est impossible
--   ChestPlan.Luck(p, t) -> (value, reached, progress)   luck réelle montrée (avant l'échelle de zone)
--   ChestPlan.Hop(p, j) -> number                        durée du saut du capot au coup j
--   ChestPlan.Hit(p, t) -> (tier, last, delta, bond)     coups passés, instant du dernier, temps depuis, rebond 0 à 1
--   ChestPlan.Lid(p, t) -> number                        angle du capot (degrés)
--   ChestPlan.Shape(p, t) -> (index, value)              silhouette montrée et nombre du « 1 IN N »
--   ChestPlan.Kg(p, t) -> number                         poids montré
--   ChestPlan.Pool(entries, target) -> { Entry }         candidats de l'index (croissants, sous la cible)
--   ChestPlan.Catalogue(itemId, rarity, target, oneIn, shown) -> { Entry }   candidats de la zone du gagnant
--   ChestPlan.LuckRange(plan) -> (from, to, mins?)        montée de la luck tirée du plan du serveur
--   ChestPlan.Target(plan, scale?) -> number             « 1 IN N » final montré (cote du plan)
--   ChestPlan.Cues(p, lengths) -> { Cue }                sons, un à la fois (chacun coupé au départ du suivant)

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = Shared:WaitForChild("Config")
local UnboxConfig = require(Config:WaitForChild("Unbox")) :: any
local ShelfOpen = require(Config:WaitForChild("ShelfOpen")) :: any
local Rarities = require(Config:WaitForChild("Rarities")) :: any
local Chest = require(Config:WaitForChild("RevealChest")) :: any
local UnboxPlan = require(Shared:WaitForChild("UnboxPlan")) :: any
local Items = require(Config:WaitForChild("Items")) :: any
local ShelfBoxes = require(Config:WaitForChild("ShelfBoxes")) :: any

local New = UnboxConfig.New
local Vfx = UnboxConfig.RevealVfx
local Crate = UnboxConfig.Crate
local Roll = New.ItemRoll

local ChestPlan = {}

export type Entry = { Id: string, Order: number, Value: number, Rank: number? }

export type Input = {
	Rarity: string, -- rareté gagnée
	Kg: number, -- poids du serveur
	Side: number, -- plus grand côté de l'objet à sa taille finale (studs)
	BoxHeight: number, -- hauteur du colis montré (studs)
	LuckFrom: number, -- luck réelle au départ du compteur
	LuckTo: number, -- luck réelle d'arrivée
	LuckMins: { number }?, -- arrêts imposés (gains des coups), sinon ceux de UnboxPlan.counterStops
	Target: number, -- « 1 IN N » final montré (cote du serveur, à l'échelle de la zone s'il y en a une)
	Pool: { Entry }, -- candidats de l'index (ChestPlan.Pool), sans le gagnant
	WinnerId: string,
	Word: boolean, -- mot de la classe de taille montré (COLOSSAL!)
}

export type Shape = {
	id: string,
	value: number,
	bait: boolean,
	milestone: any?,
	hold: number,
	start: number,
	top: number, -- le chiffre atteint sa valeur (tenue d'un appât)
	stop: number,
}

export type KgPhase = { start: number, from: number, to: number, reach: number, resume: number, milestone: any? }

export type Partition = {
	rarity: string,
	rank: number, -- 1 à 7 (tables de Config/RevealChest)
	order: number, -- Order de la rareté (Rarities)
	strong: boolean,
	tiny: boolean,
	grow: number, -- taille visée du colis (UnboxPlan.crateTarget)
	milestone: any, -- palier fort ou faible (écrasement avant un coup)
	intro: number,
	luckFrom: number,
	steps: { number }, -- paliers de luck (réels)
	hits: { number }, -- instants des coups (#steps + 1)
	departs: { number }, -- départ de la montée de chaque palier
	pauses: { number },
	feint: number, -- F
	open: number, -- B (dernier coup fort : ouverture)
	lift: number, -- levée du capot
	course: number, -- durée de la levée
	shapesAt: number, -- H : première silhouette
	burst: number, -- P : rupture
	white: number, -- blanc
	color: number, -- T : couleur
	turn: number, -- D : l'objet grandit et tourne
	pose: number, -- L : pose, revenu
	finish: number, -- fin de la scène
	shapes: { Shape },
	baits: number,
	stack: number, -- début de la pile de textes
	kgPhases: { KgPhase },
	kg: number,
	word: boolean,
	wordAt: number,
	target: number,
}

export type Cue = { at: number, sound: string, volume: number, length: number }

local function sat(x: number): number
	return math.clamp(x, 0, 1)
end

local function rankOf(rarity: string): (number, number)
	local info = Rarities.ById[rarity]
	local order = if info then info.Order else 1
	return math.clamp(order, 1, #Chest.Shapes), order
end

local function orderOf(rarity: string): number
	local info = Rarities.ById[rarity]
	return if info then info.Order else math.huge
end

-- Candidats de l'index (démo : choix) : sous la cible, triés par rareté, cote puis rang du catalogue, et chacun plus rare
-- que le précédent (cote strictement croissante).
function ChestPlan.Pool(entries: { Entry }, target: number): { Entry }
	local list: { Entry } = {}
	for _, entry in entries do
		if entry.Value == entry.Value and entry.Value < target then
			table.insert(list, entry)
		end
	end
	table.sort(list, function(a: Entry, b: Entry): boolean
		if a.Order ~= b.Order then
			return a.Order < b.Order
		end
		if a.Value ~= b.Value then
			return a.Value < b.Value
		end
		return (a.Rank or 0) < (b.Rank or 0)
	end)
	local out: { Entry } = {}
	for _, entry in list do
		if #out == 0 or entry.Value > out[#out].Value then
			table.insert(out, entry)
		end
	end
	return out
end

-- Candidats de l'index de l'objet gagné `itemId` (démo : catalogue) : objets de sa zone (sans zone, comme un objet de
-- la caisse exclusive : la première zone qui tire sa rareté), de rareté au plus la sienne, hors exclusifs, tuto et hors
-- tirage, tirés dans cette zone ; `oneIn(id)` = leur cote de rayon (Shared/ItemOdds.OneIn), `shown(zone, oneIn)` = le
-- nombre montré (échelle de zone, arrondi) ; puis ChestPlan.Pool sous `target`. Aucune zone : {} (le gagnant seul).
function ChestPlan.Catalogue(itemId: string, rarity: string, target: number, oneIn: (string) -> number?, shown: (number, number) -> number): { Entry }
	local def = Items.ById[itemId]
	local zoneOdds = ShelfBoxes.ZoneOdds
	if def == nil or type(zoneOdds) ~= "table" then
		return {}
	end
	local order = orderOf(rarity)
	local zone = def.Zone
	if zone == nil then
		for z, odds in zoneOdds do
			if ((odds :: any)[rarity] or 0) > 0 and (zone == nil or z < zone) then
				zone = z
			end
		end
	end
	local odds = if zone ~= nil then zoneOdds[zone] else nil
	if odds == nil then
		return {}
	end
	local entries: { Entry } = {}
	for _, item in Items.List do
		local info = Rarities.ById[item.Rarity]
		if item.Zone == zone and not item.Exclusive and not item.TutorialOnly and not item.OutOfDraw and (odds[item.Rarity] or 0) > 0
			and info and info.Order <= order
		then
			local okOdds, value = pcall(oneIn, item.Id)
			if okOdds and type(value) == "number" then
				table.insert(entries, { Id = item.Id, Order = info.Order, Value = shown(zone, value), Rank = item.Rank })
			end
		end
	end
	return ChestPlan.Pool(entries, target)
end

-- Montée de la luck selon le plan du serveur (démo : paliers) : avec les gains des coups (plan.Hits), de la base
-- (plan.Luck) à base × (1 + gains), arrêts aux gains montrés après chacun des CounterSteps.Min − 1 premiers tiers des
-- coups ; sans gains, de ×1 à plan.Luck (L-376). Valeurs réelles : l'échelle de zone s'applique à l'affichage.
function ChestPlan.LuckRange(plan: any): (number, number, { number }?)
	local luck = math.max(if type(plan.Luck) == "number" then plan.Luck else 1, 1)
	local hits = plan.Hits
	if type(hits) == "table" and #hits > 0 then
		local count = math.floor(New.CounterSteps.Min)
		local mins: { number } = {}
		for j = 1, count - 1 do
			mins[j] = UnboxPlan.hitsFinal(luck, hits, UnboxPlan.hitsUpTo(#hits, j, count))
		end
		return luck, UnboxPlan.hitsFinal(luck, hits), mins
	end
	return 1, luck, nil
end

-- « 1 IN N » final montré : la cote du plan du serveur, à l'échelle de la zone s'il y en a une, arrondie comme la carte.
function ChestPlan.Target(plan: any, scale: any?): number
	local odds = math.max(if type(plan.Odds) == "number" then plan.Odds else 1, 1)
	return UnboxPlan.oddsShown(UnboxPlan.scaledOdds(plan, odds, scale))
end

function ChestPlan.Build(input: Input): (Partition?, string?)
	local rank, order = rankOf(input.Rarity)
	local tempo = Chest.Tempo[rank]
	local intro = math.min(Chest.IntroMax, New.Intro)
	local first = Chest.FirstHit
	local grow, tiny = UnboxPlan.crateTarget(input.Side, input.BoxHeight)
	local charge = math.min(UnboxPlan.crateWindow(input.Kg, input.Side, input.BoxHeight, input.Rarity), New.V5.Charge[input.Rarity] or math.huge)
	local strong = order >= orderOf(Chest.StrongFrom) and not tiny
	local milestone = Vfx.Milestones[if strong then 2 else 1]
	local pop = New.LuckPop.Time
	local hold = New.CounterSteps.Hold

	-- Luck : paliers (démo : paliers), un coup par palier, pauses.
	local luckFrom = input.LuckFrom
	local steps = UnboxPlan.counterStops(luckFrom, input.LuckTo, input.LuckMins)
	local slice = math.min(charge / #steps, tempo.Slice)
	local hits: { number } = { first }
	local departs: { number } = { first + pop }
	local pauses: { number } = {}
	for j = 1, #steps do
		local gap = slice * (1 + (j - (#steps + 1) / 2) / 7)
		hits[j + 1] = hits[j] + gap
		if j > 1 then
			pauses[j - 1] = gap * hold
			departs[j] = hits[j] + pauses[j - 1]
		end
	end
	pauses[#steps] = math.min(slice * hold, Vfx.Milestones[1].Show)
	local feint = hits[#hits] + pauses[#steps]
	local open = feint + (if strong then Roll.FeintPause else 0)

	-- Index : fin des silhouettes (blanc) et rupture.
	local white = open + ShelfOpen.FlapsTime + math.min(Roll.Land, tempo.Land)
	for _, slow in tempo.Slows do
		white += math.min(Roll.Slow.MinInterval, slow)
	end
	local color = white + New.Overexpose
	local burst = white - New.React.Time
	local turn = color + tempo.Color + New.React.Time
	local lift = open + pop
	local course = math.min(ShelfOpen.FlapsTime, 2 * pop)
	local shapesAt = lift + course

	-- Série : une forme par candidat retenu, la dernière est le gagnant.
	local pool = input.Pool
	local count = math.min(Chest.Shapes[rank], #pool + 1)
	local shapes: { Shape } = {}
	for j = 1, count - 1 do
		local ix = 1 + math.floor((#pool - 1) * (j - 1) / math.max(1, count - 2) + 0.5)
		shapes[j] = { id = pool[ix].Id, value = pool[ix].Value, bait = false, milestone = nil, hold = 0, start = 0, top = 0, stop = 0 }
	end
	shapes[count] = { id = input.WinnerId, value = input.Target, bait = false, milestone = nil, hold = 0, start = 0, top = 0, stop = 0 }
	local baits = math.min(Chest.Baits[rank], math.floor((count - 1) / 2))
	local reached: { any } = {}
	for _, m in Vfx.Milestones do
		if input.Target >= m.At then
			table.insert(reached, m)
		end
	end
	local held = 0
	for j = 1, baits do
		local shape = shapes[count - 1 - 2 * (baits - j)]
		local m = reached[j - (baits - #reached)]
		shape.bait = true
		shape.milestone = m
		shape.hold = if m then m.Hold else pop
		-- 99 et 999 : des valeurs du compteur, jamais la chance d'un autre objet. La fin reste celle du gagnant.
		if m then
			shape.value = m.At - 1
		end
		held += shape.hold
	end
	-- La cote repart entre deux blocages (Secret : 99 puis 999).
	for j = 2, count - 1 do
		local shape = shapes[j]
		if shape.value <= shapes[j - 1].value then
			shape.value = math.floor(math.sqrt(shapes[j - 1].value * shapes[j + 1].value))
		end
	end
	local weights = Chest.ShapeWeight
	local total = 0
	local relative: { number } = {}
	for j, shape in shapes do
		relative[j] = if j == count then weights.Winner elseif shape.bait then weights.Bait else 1 + weights.Step * (j - 1)
		total += relative[j]
	end
	local unit = (white - shapesAt - held) / total
	if not (unit > 0) then
		return nil, "durée insuffisante pour les paliers de la cote"
	end
	local at = shapesAt
	for j, shape in shapes do
		shape.start = at
		shape.top = at + unit * relative[j] * (if shape.bait then 1 else weights.Rise)
		at += unit * relative[j] + shape.hold
		shape.stop = at
	end

	-- Poids : deux compteurs séparés (la cote ci-dessus, le poids ici), blocages à 99 et 999 kg.
	local pose = turn + Crate.ItemGrow
	local finish = pose + (if order >= orderOf("Legendary") then Crate.TopHold * 0.9 else Crate.PlainHold)
	local stack = color + New.Overexpose
	local kg = input.Kg
	local phases: { KgPhase } = {}
	local nextAt = stack
	local from = Vfx.StartWeight
	local function phase(to: number, length: number, m: any?)
		local reach = nextAt + length
		local resume = reach + (if m then m.Hold else 0)
		table.insert(phases, { start = nextAt, from = from, to = to, reach = reach, resume = resume, milestone = m })
		from = if m then m.At else to
		nextAt = resume
	end
	for _, m in Vfx.Milestones do
		if kg >= m.At then
			phase(m.At - 1, pop, m)
		end
	end
	if from < kg then
		phase(kg, if #phases == 0 then math.min(0.45, Crate.ItemGrow) else pop, nil)
	end
	local spring = Vfx.WeightSpring
	local wordAt = math.max(nextAt, stack + spring[#spring][1])

	return {
		rarity = input.Rarity,
		rank = rank,
		order = order,
		strong = strong,
		tiny = tiny,
		grow = grow,
		milestone = milestone,
		intro = intro,
		luckFrom = luckFrom,
		steps = steps,
		hits = hits,
		departs = departs,
		pauses = pauses,
		feint = feint,
		open = open,
		lift = lift,
		course = course,
		shapesAt = shapesAt,
		burst = burst,
		white = white,
		color = color,
		turn = turn,
		pose = pose,
		finish = finish,
		shapes = shapes,
		baits = baits,
		stack = stack,
		kgPhases = phases,
		kg = kg,
		word = input.Word,
		wordAt = wordAt,
		target = input.Target,
	},
		nil
end

function ChestPlan.Hop(p: Partition, j: number): number
	local pop = New.LuckPop.Time
	if j <= 1 then
		return pop
	end
	local margin = if j == #p.hits and not p.strong then 0.044 else 0
	return math.min(p.pauses[j - 1] - margin, pop + (j - 1) * 0.025)
end

function ChestPlan.Luck(p: Partition, t: number): (number, number, number)
	local steps = p.steps
	for j, stop in steps do
		if t < p.hits[j + 1] then
			local q = sat((t - p.departs[j]) / (p.hits[j + 1] - p.departs[j]))
			local value = UnboxPlan.counterStepped(q * (1 - New.CounterSteps.Hold), steps[j - 1] or p.luckFrom, { stop })
			return value, j - 1, q
		end
	end
	return steps[#steps], #steps, 1
end

local function out(x: number): number
	return 1 - (1 - sat(x)) ^ 3
end

local function smooth(x: number): number
	x = sat(x)
	return x * x * (3 - 2 * x)
end

ChestPlan.out = out
ChestPlan.smooth = smooth
ChestPlan.sat = sat

-- Coups passés à `t`, instant du dernier (le premier contact avant lui), temps depuis, et rebond du capot (0 à 1).
function ChestPlan.Hit(p: Partition, t: number): (number, number, number, number)
	local tier, last = 0, p.hits[1]
	for j, at in p.hits do
		if t >= at then
			tier, last = j, at
		end
	end
	local delta = t - last
	local rel = sat(delta / ChestPlan.Hop(p, math.max(1, tier)))
	local bond = if tier == 0 or rel >= 1 or t >= p.open then 0 elseif rel < 0.43 then out(rel / 0.43) else 1 - ((rel - 0.43) / 0.57) ^ 2
	return tier, last, delta, bond
end

function ChestPlan.Lid(p: Partition, t: number): number
	if t < p.open then
		local tier, _, _, bond = ChestPlan.Hit(p, t)
		return (Chest.LidHopBase + Chest.LidHopStep * tier) * bond
	end
	local o = sat((t - p.lift) / p.course)
	if o < Chest.OpenRise then
		return Chest.LidOpen * smooth(o / Chest.OpenRise)
	elseif o < Chest.OpenBack then
		return Chest.LidOpen - (Chest.LidOpen - Chest.LidBack) * smooth((o - Chest.OpenRise) / (Chest.OpenBack - Chest.OpenRise))
	end
	return Chest.LidBack + (Chest.LidRest - Chest.LidBack) * smooth((o - Chest.OpenBack) / (1 - Chest.OpenBack))
end

function ChestPlan.Shape(p: Partition, t: number): (number, number)
	local index = 1
	for k, shape in p.shapes do
		if t >= shape.start then
			index = k
		end
	end
	local shape = p.shapes[index]
	local from = if index == 1 then shape.value else p.shapes[index - 1].value
	local q = sat((t - shape.start) / (shape.top - shape.start))
	local value = if q >= 1 then shape.value else math.floor(from + (shape.value - from) * q)
	return index, value
end

function ChestPlan.Kg(p: Partition, t: number): number
	for _, ph in p.kgPhases do
		if t < ph.reach then
			local q = (1 - math.cos(math.pi * sat((t - ph.start) / (ph.reach - ph.start)))) * 0.5
			return math.min(ph.to - 1, math.round(math.exp(math.log(ph.from) + (math.log(ph.to) - math.log(ph.from)) * q)))
		elseif t < ph.resume then
			return ph.to
		end
	end
	return p.kg
end

-- Sons de la scène (démo : feuille de conduite) : départ, son, volume, durée ; `lengths[nom]` = durée jouable du fichier
-- (TimeLength ÷ PlaybackSpeed ; absent : Config/RevealChest.Sounds.*.Source). Triés ; chacun coupé au départ du suivant
-- (un seul son à la fois) et à la fin de la scène.
function ChestPlan.Cues(p: Partition, lengths: { [string]: number }?): { Cue }
	local S = Chest.Sounds
	local function len(entry: any): number
		local given = if lengths then lengths[entry.Name] else nil
		return if type(given) == "number" and given > 0 then given else entry.Source
	end
	local cues: { Cue } = {}
	local function add(at: number, entry: any, volume: number, length: number)
		table.insert(cues, { at = at, sound = entry.Name, volume = volume, length = length })
	end
	local pop = New.LuckPop.Time
	local tick = len(S.Tick)
	add(0, S.Slide, S.Slide.Volume, p.intro)
	for j, at in p.hits do
		add(at, S.Kick, S.Kick.Volumes[j] or S.Kick.Volumes[#S.Kick.Volumes], math.min(ChestPlan.Hop(p, j), if j == 1 then S.Kick.First else pop))
		if p.rank > 1 then
			add(at + ChestPlan.Hop(p, j), S.Tick, S.Tick.Volume, tick)
		end
	end
	for j = 1, #p.steps do
		local start = math.max(p.departs[j], p.hits[j] + ChestPlan.Hop(p, j) + tick + 0.025)
		local span = p.hits[j + 1] - start
		local n = if p.rank == 1 then 0 else math.clamp(math.floor(span / New.OddsTick), 0, S.Odds.MaxPerStep)
		for i = 0, n - 1 do
			local q = i / n
			local at = start + span * (1.34 * q - 0.34 * q * q)
			if p.hits[j + 1] - at >= 0.06 and (ChestPlan.Luck(p, at + 0.02)) > (ChestPlan.Luck(p, at)) then
				add(at, S.Odds, S.Odds.Base + S.Odds.PerStep * j, S.Odds.Length)
			end
		end
	end
	add(p.open, S.Kick, S.Kick.Open, pop)
	add(p.lift, S.Creak, S.Creak.Volume, S.Creak.Lengths[p.rank])
	for _, shape in p.shapes do
		add(shape.start, S.Odds, S.Odds.Shape, S.Odds.ShapeLength)
		if shape.bait then
			add(shape.top, S.Suspense, S.Suspense.Volume, math.min(shape.hold, S.Suspense.Max))
		end
	end
	-- Fumée : première place libre après le début de la rupture ; le noir final laisse le silence avant la couleur.
	table.sort(cues, function(a: Cue, b: Cue): boolean
		return a.at < b.at
	end)
	local air = p.burst
	for _, cue in cues do
		if cue.at <= air + 0.018 and cue.at + math.min(0.018, cue.length) > air then
			air = cue.at + 0.018
		end
	end
	if air < p.white - 0.10 then
		add(air, S.Smoke, S.Smoke.Volume, math.min(S.Smoke.Max, p.white - 0.08 - air))
	end
	add(p.color, S.Reveal, S.Reveal.Volume + S.Reveal.PerRank * (p.rank - 1), Chest.Tempo[p.rank].Color)
	if p.rank > 2 then
		add(p.turn, S.Slide, S.Slide.Turn, S.Slide.TurnLength)
	end
	for _, ph in p.kgPhases do
		if ph.milestone then
			add(ph.resume, S.Tick, S.Tick.Volume, tick)
		end
	end
	if p.word then
		add(p.wordAt, S.Kick, S.Kick.Class, pop)
	end
	add(p.pose, S.Cash, S.Cash.Volume, if p.rank < 5 then S.Cash.Short else S.Cash.Long)
	table.sort(cues, function(a: Cue, b: Cue): boolean
		return a.at < b.at
	end)
	local sources: { [string]: number } = {}
	for _, entry in S do
		sources[entry.Name] = len(entry)
	end
	for i, cue in cues do
		local nextCue = cues[i + 1]
		local cut = if nextCue then nextCue.at else p.finish
		cue.length = math.max(math.min(cue.length, cut - cue.at, sources[cue.sound] or cue.length), 0)
	end
	return cues
end

return ChestPlan
