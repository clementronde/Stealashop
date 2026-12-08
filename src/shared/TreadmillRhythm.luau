--!strict
-- TreadmillRhythm (Cantin, 08/12 ; Features.TreadmillRhythm / TreadmillRhythmDev, Config/TreadmillFX.Rhythm) : logique
-- pure du rythme du tapis. Le multiplicateur du tapis se voit dans la cadence des gains et des foulées. Aucun service
-- Roblox : testable hors Studio sur une horloge simulée (banc tapisrythme). Affichage : TreadmillRhythmController et
-- GainController.RhythmPop.
--
-- Principe :
--   - le serveur crédite le tapis une fois par seconde (TrainingService, TREADMILL_TICK) et publie le multiplicateur
--     courant (attribut TreadmillMultiplier du Player) ; le client ne calcule jamais un gain : il répartit chaque
--     montant accordé (la hausse de Speed, en Speed finale) en apparitions régulières jusqu'à la mise à jour suivante ;
--   - cadence = BasePerSecond × multiplicateur, bornée au plafond de lisibilité (PC ou téléphone) : au-delà, chaque
--     apparition regroupe plusieurs gains, le total reste exact (Split) ;
--   - battements sur une grille régulière : un changement de multiplicateur prend effet AU BATTEMENT SUIVANT (pas à
--     mi-intervalle) : ce battement-là, sur l'ancienne grille, est le premier du nouveau rythme (foulées comprises),
--     l'intervalle suivant est le nouveau ; le reste du montant en cours est réparti sur les battements qui restent
--     jusqu'à la mise à jour attendue (pas de trou, même total) ;
--   - un battement sans rien à montrer (gain du serveur un peu en retard) attend au plus HoldMax s, puis passe ;
--   - au-delà de LaneRate apparitions par seconde, les apparitions se répartissent en colonnes côte à côte (Lane).
--
-- API :
--   TreadmillRhythm.Rate(spec, multiplier, phone) -> number      apparitions par seconde
--   TreadmillRhythm.Stride(spec, multiplier) -> number           vitesse de lecture de TreadmillRun (1 à ×1)
--   TreadmillRhythm.Split(total, count, minPiece) -> { number }  `count` morceaux au plus, même somme exacte
--   TreadmillRhythm.Lanes(spec, rate) -> number                  colonnes pour cette cadence
--   TreadmillRhythm.LaneOffset(spec, index, lanes) -> number     décalage latéral (studs) de l'apparition n° index
--   TreadmillRhythm.Pose(spec, age) -> (scale, rise, transparency)   état d'une apparition à `age` s (rise en studs)
--   TreadmillRhythm.new(spec, phone) -> Clock
--     clock:SetMultiplier(multiplier, now)   nouveau multiplicateur (pris au battement suivant ; tout de suite à l'arrêt)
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
	Queued: number, -- montant pas encore montré
	Pieces: number, -- apparitions prévues
	Emitted: number, -- apparitions sorties depuis la création
	Shown: number, -- montant total montré depuis la création
}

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

export type Clock = {
	SetMultiplier: (self: Clock, multiplier: number, now: number) -> (),
	Deliver: (self: Clock, amount: number, now: number) -> (),
	Step: (self: Clock, now: number) -> { Emit },
	State: (self: Clock) -> State,
	SetPhone: (self: Clock, phone: boolean) -> (),
}

function TreadmillRhythm.new(spec: Spec, phone: boolean?): Clock
	local isPhone = phone == true
	local multiplier = 1
	local rate = TreadmillRhythm.Rate(spec, 1, isPhone)
	local pending: number? = nil -- multiplicateur annoncé, pris au prochain battement
	local nextBeat: number? = nil
	local expectedAt = -math.huge -- mise à jour du serveur attendue
	local plan: { number } = {}
	local emitted = 0
	local shown = 0

	local function planSum(): number
		local sum = 0
		for _, value in plan do
			sum += value
		end
		return sum
	end

	local function resplit(count: number)
		local total = planSum()
		plan = if total > 0 then TreadmillRhythm.Split(total, count, spec.MinPiece) else {}
	end

	local function perPeriod(r: number): number
		return math.max(1, math.floor(r * spec.Period + 0.5))
	end

	-- Battement de `beatAt` : un multiplicateur annoncé y prend effet (ce battement compris ; l'intervalle suivant est le
	-- nouveau) ; le reste du montant en cours est réparti sur les battements de `beatAt` (compris) à la mise à jour
	-- attendue du serveur : pas de trou dans la nouvelle cadence, total inchangé.
	local function applyPending(beatAt: number)
		local wanted = pending
		if wanted == nil then
			return
		end
		pending = nil
		multiplier = wanted
		rate = TreadmillRhythm.Rate(spec, wanted, isPhone)
		if #plan > 0 then
			resplit(math.max(1, math.floor((expectedAt - beatAt) * rate + 0.5)))
		end
	end

	local clock = {} :: any

	function clock.SetPhone(_self: Clock, value: boolean)
		if value ~= isPhone then
			isPhone = value
			rate = TreadmillRhythm.Rate(spec, multiplier, isPhone)
		end
	end

	function clock.SetMultiplier(_self: Clock, value: number, _now: number)
		local n = if finite(value) and value > 0 then value else 1
		if nextBeat == nil then
			-- À l'arrêt : rien à caler sur un battement.
			pending = nil
			multiplier = n
			rate = TreadmillRhythm.Rate(spec, n, isPhone)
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
		local future = TreadmillRhythm.Rate(spec, pending or multiplier, isPhone)
		local count = perPeriod(future)
		for _, value in TreadmillRhythm.Split(amount, count, spec.MinPiece) do
			table.insert(plan, value)
		end
		if #plan > 2 * count then
			resplit(count) -- jamais plus d'une seconde de retard sur le serveur
		end
		expectedAt = now + spec.Period
		if nextBeat == nil then
			nextBeat = now -- première apparition tout de suite, la grille part d'ici
		end
	end

	function clock.Step(_self: Clock, now: number): { Emit }
		local out: { Emit } = {}
		local guard = 0
		while nextBeat ~= nil and now >= (nextBeat :: number) and guard < 1000 do
			guard += 1
			local beatAt = nextBeat :: number
			applyPending(beatAt)
			if #plan == 0 then
				if now - beatAt < spec.HoldMax then
					break -- le gain du serveur peut arriver : le battement attend
				end
				if now > expectedAt + spec.IdleAfter then
					-- Plus rien n'arrive (descendu du tapis) : la grille s'arrête, le prochain gain la relance.
					nextBeat = nil
					if pending ~= nil then
						multiplier = pending :: number
						pending = nil
					end
					rate = TreadmillRhythm.Rate(spec, multiplier, isPhone)
					break
				end
				nextBeat = beatAt + 1 / rate -- battement sauté
			else
				local value = table.remove(plan, 1) :: number
				local lanes = TreadmillRhythm.Lanes(spec, rate)
				table.insert(out, { value = value, lane = TreadmillRhythm.LaneOffset(spec, emitted, lanes), at = now })
				emitted += 1
				shown += value
				nextBeat = beatAt + 1 / rate
			end
		end
		return out
	end

	function clock.State(_self: Clock): State
		return {
			Rate = rate,
			Multiplier = multiplier,
			Pending = pending,
			Stride = TreadmillRhythm.Stride(spec, multiplier),
			NextBeat = nextBeat,
			Queued = planSum(),
			Pieces = #plan,
			Emitted = emitted,
			Shown = shown,
		}
	end

	return clock :: Clock
end

return TreadmillRhythm
