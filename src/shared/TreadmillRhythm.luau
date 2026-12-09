--!strict
-- TreadmillRhythm (Cantin, 08/12 ; Features.TreadmillRhythm / TreadmillRhythmDev, Config/TreadmillFX.Rhythm) : logique
-- pure du rythme du tapis. Le multiplicateur du tapis se voit dans la cadence des gains et des foulées. Aucun service
-- Roblox : testable hors Studio sur une horloge simulée (banc tapisrythme). Affichage : TreadmillRhythmController et
-- GainController.RhythmPop.
--
-- Principe (revu le 09/12, Cantin : « le seul truc qui accélère, c'est quand on appuie sur une bulle ») :
--   - le serveur crédite le tapis une fois par seconde (TrainingService, TREADMILL_TICK) et publie le multiplicateur de
--     la bulle en cours (attribut TreadmillMultiplier du Player, 1 sans bulle) ; le pass et les paliers grossissent le
--     crédit, pas la cadence. Le client ne calcule jamais un gain : il répartit chaque montant accordé (la hausse de
--     Speed, en Speed finale) en apparitions régulières ;
--   - grille de base : BasePerSecond apparitions par seconde, chaque crédit coupé en autant de morceaux de base ;
--   - bulle ×N (multiplicateur > 1) : de la grille de base, m = Rate(N) / BasePerSecond battements par intervalle de base
--     (N sans plafond ; au plafond PC ou téléphone, moins). Le 1er de chaque groupe est un battement de base (son morceau
--     de base) ; les autres sont des battements « bonus ». Toutes les apparitions valent U = base × N / (m ×
--     morceaux par crédit) : sans plafond, exactement la valeur d'une apparition normale (pops plus serrés, même
--     valeur) ; au plafond, regroupées (plus grosses). La part bonus de chaque crédit (celle que les bonus vus couvrent
--     sur sa seconde, BoostExtra) va dans une réserve où puisent les battements bonus ; la réserve peut avancer sur un
--     crédit pas encore arrivé (au plus ce que le bonus a couru depuis le dernier crédit), puis revient à zéro ;
--   - un changement de multiplicateur prend effet AU BATTEMENT DE BASE SUIVANT (le battement déjà prévu garde son
--     délai) : ainsi une bulle de D s montre exactement D × BasePerSecond groupes, soit la part bonus créditée, et la
--     grille de base ne bouge pas (rien en retard ni en avance après) ; foulées au même battement ;
--   - un battement de base sans rien à montrer (gain du serveur un peu en retard) attend au plus HoldMax s, puis passe ;
--     un reste de réserve (bonus fini, plus de crédit attendu) est rendu à la grille de base : total exact ;
--   - au-delà de LaneRate apparitions par seconde, les apparitions se répartissent en colonnes côte à côte (Lane).
--
-- API :
--   TreadmillRhythm.Rate(spec, multiplier, phone) -> number      apparitions par seconde
--   TreadmillRhythm.Stride(spec, multiplier) -> number           vitesse de lecture de TreadmillRun (1 à ×1)
--   TreadmillRhythm.Split(total, count, minPiece) -> { number }  `count` morceaux au plus, même somme exacte
--   TreadmillRhythm.Lanes(spec, rate) -> number                  colonnes pour cette cadence
--   TreadmillRhythm.LaneOffset(spec, index, lanes) -> number     décalage latéral (studs) de l'apparition n° index
--   TreadmillRhythm.Pose(spec, age) -> (scale, rise, transparency)   état d'une apparition à `age` s (rise en studs)
--   TreadmillRhythm.BoostExtra(segments, from, to) -> number      Σ (N − 1) × durée commune des bonus { From, To?,
--                                                                 Multiplier } et de [from, to] (To nil : pas fini)
--   TreadmillRhythm.new(spec, phone) -> Clock
--     clock:SetMultiplier(multiplier, now)   multiplicateur de la bulle (pris au battement de base suivant ; tout de
--                                            suite à l'arrêt) ; ouvre ou ferme un bonus à `now`
--     clock:Deliver(amount, now)             montant accordé par le serveur, à faire défiler
--     clock:Step(now) -> { Emit }            apparitions dues à `now` ({ value, lane, at })
--     clock:State() -> State                 pour les bancs et la sortie de Studio

local TreadmillRhythm = {}

export type Spec = {
	BasePerSecond: number,
	MaxPerSecond: number,
	MaxPerSecondPhone: number,
	LaneRate: number,
	LaneGap: number,
	Period: number,
	HoldMax: number,
	IdleAfter: number,
	MinPiece: number,
	Life: number,
	PopTime: number,
	PopPeak: number,
	SettleAt: number,
	RiseDelay: number,
	RiseTime: number,
	Rise: number,
	FadeAt: number,
	FadeTime: number,
	Strides: { First: number, Step: number, Max: number },
}

export type Emit = { value: number, lane: number, at: number }

export type State = {
	Rate: number, -- apparitions par seconde en vigueur
	Multiplier: number, -- multiplicateur en vigueur (celui des foulées)
	Pending: number?, -- multiplicateur annoncé, pris au prochain battement
	Stride: number, -- vitesse de lecture de TreadmillRun en vigueur
	NextBeat: number?, -- heure du prochain battement (nil : à l'arrêt)
	Queued: number, -- montant de base pas encore montré
	Pieces: number, -- apparitions de base prévues
	Reserve: number, -- part bonus reçue moins montrée (négative : montrée d'avance)
	Beats: number, -- battements par intervalle de base (m)
	Emitted: number, -- apparitions sorties depuis la création
	Shown: number, -- montant total montré depuis la création
}

export type Segment = { From: number, To: number?, Multiplier: number }

local function finite(value: any): boolean
	return type(value) == "number" and value == value and value > -math.huge and value < math.huge
end

function TreadmillRhythm.Rate(spec: Spec, multiplier: number, phone: boolean): number
	local n = if finite(multiplier) and multiplier > 1 then multiplier else 1
	local cap = math.max(1, math.floor(if phone then spec.MaxPerSecondPhone else spec.MaxPerSecond))
	return math.clamp(math.floor(spec.BasePerSecond * n + 0.5), 1, cap)
end

-- Croissante en log2 du multiplicateur, bornée : ×1 = 1, ×2 = First, + Step par doublement, au plus Max.
function TreadmillRhythm.Stride(spec: Spec, multiplier: number): number
	if not finite(multiplier) or multiplier <= 1 then
		return 1
	end
	local strides = spec.Strides
	local value = strides.First + strides.Step * (math.log(multiplier, 2) - 1)
	return math.clamp(value, 1, strides.Max)
end

-- Comme Shared/GainPops.Split : morceaux entiers dès que total ≥ count (le reste en plus sur les premiers, la fraction
-- sur le dernier), sinon des dixièmes ; jamais un morceau sous minPiece (moins de morceaux à la place). Somme exacte.
function TreadmillRhythm.Split(total: number, count: number, minPiece: number): { number }
	if not finite(total) or total <= 0 then
		return {}
	end
	local wanted = math.max(1, math.floor(count))
	local unit = math.max(if total >= wanted then 1 else 0.1, minPiece)
	local units = math.floor(total / unit + 1e-9)
	if units < 1 then
		return { total }
	end
	wanted = math.min(wanted, units)
	local base = units // wanted
	local extra = units % wanted
	local pieces: { number } = {}
	local sum = 0
	for rank = 1, wanted do
		local value = (base + (if rank <= extra then 1 else 0)) * unit
		table.insert(pieces, value)
		sum += value
	end
	pieces[wanted] += total - sum
	return pieces
end

function TreadmillRhythm.Lanes(spec: Spec, rate: number): number
	return math.max(1, math.ceil(rate / math.max(spec.LaneRate, 1e-6) - 1e-9))
end

function TreadmillRhythm.LaneOffset(spec: Spec, index: number, lanes: number): number
	if lanes <= 1 then
		return 0
	end
	return ((index % lanes) - (lanes - 1) / 2) * spec.LaneGap
end

-- Vidéo de référence : grossit de 0 à PopPeak en PopTime s, revient à 1 à SettleAt s ; monte de Rise studs en RiseTime
-- s à partir de RiseDelay s (Quad Out) ; opaque jusqu'à FadeAt s, puis fondu linéaire en FadeTime s.
function TreadmillRhythm.Pose(spec: Spec, age: number): (number, number, number)
	local t = math.max(0, age)
	local scale: number
	if t < spec.PopTime then
		local u = t / spec.PopTime
		scale = spec.PopPeak * (1 - (1 - u) * (1 - u)) -- Quad Out
	elseif t < spec.SettleAt then
		local u = (t - spec.PopTime) / math.max(spec.SettleAt - spec.PopTime, 1e-6)
		scale = spec.PopPeak + (1 - spec.PopPeak) * u
	else
		scale = 1
	end
	local r = math.clamp((t - spec.RiseDelay) / math.max(spec.RiseTime, 1e-6), 0, 1)
	local rise = spec.Rise * (1 - (1 - r) * (1 - r)) -- Quad Out
	local fade = math.clamp((t - spec.FadeAt) / math.max(spec.FadeTime, 1e-6), 0, 1)
	return scale, rise, fade
end

function TreadmillRhythm.BoostExtra(segments: { Segment }, from: number, to: number): number
	local extra = 0
	for _, segment in segments do
		local a = math.max(segment.From, from)
		local b = math.min(segment.To or to, to)
		if b > a and segment.Multiplier > 1 then
			extra += (segment.Multiplier - 1) * (b - a)
		end
	end
	return extra
end

export type Clock = {
	SetMultiplier: (self: Clock, multiplier: number, now: number) -> (),
	Deliver: (self: Clock, amount: number, now: number) -> (),
	Step: (self: Clock, now: number) -> { Emit },
	State: (self: Clock) -> State,
	SetPhone: (self: Clock, phone: boolean) -> (),
}

function TreadmillRhythm.new(spec: Spec, phone: boolean?): Clock
	local isPhone = phone == true
	local multiplier = 1 -- multiplicateur montré (cadence, foulées)
	local pending: number? = nil -- multiplicateur annoncé, pris au battement de base suivant
	local beats = 1 -- battements par intervalle de base (m)
	local index = 0 -- rang du battement dans son groupe (0 : battement de base)
	local nextBeat: number? = nil
	local expectedAt = -math.huge -- crédit du serveur attendu
	local lastAt = -math.huge -- dernier crédit reçu
	local base = 0 -- part sans bonus du dernier crédit
	local plan: { number } = {} -- morceaux de base à montrer
	local reserve = 0 -- part bonus reçue moins montrée
	local segments: { Segment } = {} -- bonus vus (multiplicateur annoncé > 1)
	local emitted = 0
	local shown = 0

	local function baseRate(): number
		return TreadmillRhythm.Rate(spec, 1, isPhone)
	end

	local function beatsFor(n: number): number
		return math.max(1, math.floor(TreadmillRhythm.Rate(spec, n, isPhone) / baseRate() + 1e-9))
	end

	-- Morceaux de base d'un crédit (une apparition de base par battement de base de sa seconde).
	local function perPeriod(): number
		return math.max(1, math.floor(baseRate() * spec.Period + 0.5))
	end

	local function planSum(): number
		local sum = 0
		for _, value in plan do
			sum += value
		end
		return sum
	end

	local function append(total: number)
		for _, value in TreadmillRhythm.Split(total, perPeriod(), spec.MinPiece) do
			table.insert(plan, value)
		end
	end

	local function openSegment(): Segment?
		local last = segments[#segments]
		return if last ~= nil and last.To == nil then last else nil
	end

	-- Un battement bonus peut-il montrer `amount` ? Oui sur la réserve ; au-delà, seulement d'avance sur un crédit encore
	-- attendu, au plus ce que les bonus ont couru depuis le dernier crédit (jusqu'à la fin de ce battement).
	local function canDraw(amount: number, at: number): boolean
		if reserve - amount >= -1e-9 * math.max(1, amount) then
			return true
		end
		if at > expectedAt + spec.HoldMax then
			return false
		end
		local owed = base / math.max(spec.Period, 1e-6)
			* TreadmillRhythm.BoostExtra(segments, lastAt, at + 1 / (baseRate() * beats))
		return amount - reserve <= owed + 0.5 * amount
	end

	local clock = {} :: any

	function clock.SetPhone(_self: Clock, value: boolean)
		if value ~= isPhone then
			isPhone = value
			beats = beatsFor(multiplier)
			index = 0
		end
	end

	function clock.SetMultiplier(_self: Clock, value: number, now: number)
		local n = if finite(value) and value > 1 then value else 1
		local open = openSegment()
		if open == nil or open.Multiplier ~= n then
			if open ~= nil then
				open.To = math.max(open.From, now)
			end
			if n > 1 then
				table.insert(segments, { From = now, To = nil, Multiplier = n })
			end
		end
		if nextBeat == nil then
			-- À l'arrêt : rien à caler sur un battement.
			pending = nil
			multiplier = n
			beats = beatsFor(n)
			index = 0
		elseif n == multiplier then
			pending = nil
		else
			pending = n
		end
	end

	function clock.Deliver(_self: Clock, amount: number, now: number)
		if not finite(amount) or amount <= 0 then
			return
		end
		local from = now - spec.Period
		-- Part bonus : celle que les bonus vus couvrent sur la seconde de ce crédit (même calcul que le serveur).
		local x = TreadmillRhythm.BoostExtra(segments, from, now) / math.max(spec.Period, 1e-6)
		local own = amount / (1 + x)
		reserve += amount - own
		base = own
		lastAt = now
		for i = #segments, 1, -1 do
			local to = segments[i].To
			if to ~= nil and to <= from then
				table.remove(segments, i) -- plus aucun crédit ne le contient
			end
		end
		if #segments == 0 and multiplier == 1 and pending == nil and reserve ~= 0 then
			-- Bonus fini et crédité : le reste (écart de prévision) rejoint la grille de base, total exact.
			own += reserve
			reserve = 0
			if own < 0 then
				reserve = own
				own = 0
			end
		end
		if own > 0 then
			append(own)
			local count = perPeriod()
			if #plan > 2 * count then
				-- Jamais plus d'une seconde de retard sur le serveur.
				local total = planSum()
				plan = TreadmillRhythm.Split(total, count, spec.MinPiece)
			end
		end
		expectedAt = now + spec.Period
		if nextBeat == nil then
			nextBeat = now -- première apparition tout de suite, la grille part d'ici
			index = 0
		end
	end

	function clock.Step(_self: Clock, now: number): { Emit }
		local out: { Emit } = {}
		local guard = 0
		while nextBeat ~= nil and now >= (nextBeat :: number) and guard < 1000 do
			guard += 1
			local beatAt = nextBeat :: number
			local isBase = index % beats == 0
			if isBase and pending ~= nil then
				-- Changement au battement de base suivant : ce battement est le premier du nouveau rythme.
				multiplier = pending :: number
				pending = nil
				beats = beatsFor(multiplier)
				index = 0
			end
			local piece = 0
			if isBase then
				if #plan == 0 then
					if now - beatAt < spec.HoldMax then
						break -- le gain du serveur peut arriver : le battement attend
					end
					if now > expectedAt + spec.IdleAfter then
						if reserve > 1e-9 then
							append(reserve) -- reste du bonus : montré au rythme de base
							reserve = 0
							continue
						end
						-- Plus rien n'arrive (descendu du tapis) : la grille s'arrête, le prochain gain la relance.
						nextBeat = nil
						if pending ~= nil then
							multiplier = pending :: number
							pending = nil
						end
						beats = beatsFor(multiplier)
						index = 0
						reserve = 0
						for i = #segments, 1, -1 do
							if segments[i].To ~= nil then
								table.remove(segments, i)
							end
						end
						break
					end
				else
					piece = table.remove(plan, 1) :: number
				end
			end
			local share = 0
			if multiplier > 1 and base > 0 then
				local value = base * multiplier / (perPeriod() * beats)
				share = if isBase then value - base / perPeriod() else value
				if share <= 0 or not canDraw(share, beatAt) then
					share = 0
				end
			end
			local rate = baseRate() * beats
			local value = piece + share
			if value > 0 then
				reserve -= share
				local lanes = TreadmillRhythm.Lanes(spec, rate)
				table.insert(out, { value = value, lane = TreadmillRhythm.LaneOffset(spec, emitted, lanes), at = now })
				emitted += 1
				shown += value
			end
			index += 1
			nextBeat = beatAt + 1 / rate
		end
		return out
	end

	function clock.State(_self: Clock): State
		return {
			Rate = baseRate() * beats,
			Multiplier = multiplier,
			Pending = pending,
			Stride = TreadmillRhythm.Stride(spec, multiplier),
			NextBeat = nextBeat,
			Queued = planSum(),
			Pieces = #plan,
			Reserve = reserve,
			Beats = beats,
			Emitted = emitted,
			Shown = shown,
		}
	end

	return clock :: Clock
end

return TreadmillRhythm
