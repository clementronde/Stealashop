--!strict
-- TreadmillRhythm (Cantin, 08/12 ; Features.TreadmillRhythm / TreadmillRhythmDev, Config/TreadmillFX.Rhythm) : logique
-- pure du rythme du tapis. Aucun service Roblox : testable hors Studio sur une horloge simulée (bancs tapisrythme et
-- bullerythme). Affichage : TreadmillRhythmController et GainController.RhythmPop.
--
-- Principe (revu le 09/12, Cantin : « une bulle ×2 doit rapporter ×2, une bulle ×20 doit rapporter ×20 » ; « s'il y avait
-- 5 pops de 1, maintenant il y en a 10 quand il y a un ×2 » ; aucun nombre décimal ; pops « un peu de partout » et
-- nombreux, comme le 08/12) :
--   - le serveur crédite le tapis une fois par seconde (TrainingService, TREADMILL_TICK) ; une bulle ×N multiplie par N
--     des crédits entiers et publie, juste avant chacun, son multiplicateur (attribut TreadmillMultiplier du Player).
--     Le pass et les paliers grossissent le crédit, pas la cadence. Le client ne calcule jamais un gain : il découpe
--     chaque montant accordé (la hausse de Speed, en Speed finale) en apparitions ;
--   - un crédit ×N (multiplicateur annoncé quand il arrive) donne N fois les apparitions d'un crédit normal :
--     Rate(N) = BasePerSecond × N par seconde, au plus le plafond PC ou téléphone ; chacune vaut un pop normal (le
--     découpage entier de N × c en N × p morceaux donne N fois ceux de c en p) ; au plafond, regroupées (plus
--     grosses), toujours entières ;
--   - découpage entier (Split) : morceaux entiers dès que le montant atteint 1, moins de morceaux plutôt qu'un morceau
--     décimal ; seule la part non entière d'un montant non entier va sur le dernier ;
--   - les apparitions d'un crédit sont réparties régulièrement sur Period s (une seconde) à partir de son premier
--     battement : la cadence change exactement au crédit suivant, sans retard qui s'accumule (la grille suit l'heure,
--     pas l'arrivée de chaque crédit) ;
--   - un battement sans rien à montrer (gain du serveur un peu en retard) attend au plus HoldMax s, puis passe ; plus
--     rien après IdleAfter s : la grille s'arrête, le prochain crédit la relance ;
--   - au-delà de LaneRate apparitions par seconde, les apparitions se répartissent en colonnes côte à côte (Lane), au
--     plus MaxLanes (MaxLanesPhone au téléphone) : la disposition du 08/12, « un peu de partout ».
--
-- API :
--   TreadmillRhythm.Rate(spec, multiplier, phone) -> number      apparitions par seconde d'un crédit × multiplier
--   TreadmillRhythm.Stride(spec, multiplier) -> number           vitesse de lecture de TreadmillRun (1 à ×1)
--   TreadmillRhythm.Split(total, count, minPiece) -> { number }  `count` morceaux au plus, entiers, même somme exacte
--   TreadmillRhythm.Lanes(spec, rate, phone?) -> number          colonnes pour cette cadence
--   TreadmillRhythm.LaneOffset(spec, index, lanes) -> number     décalage latéral (studs) de l'apparition n° index
--   TreadmillRhythm.Pose(spec, age) -> (scale, rise, transparency)   état d'une apparition à `age` s (rise en studs)
--   TreadmillRhythm.new(spec, phone) -> Clock
--     clock:SetMultiplier(multiplier, now)   multiplicateur annoncé par le serveur : celui des crédits qui arrivent
--     clock:Deliver(amount, now)             montant accordé par le serveur, à faire défiler
--     clock:Step(now) -> { Emit }            apparitions dues à `now` ({ value, lane, at, multiplier })
--     clock:State() -> State                 pour les bancs et la sortie de Studio

local TreadmillRhythm = {}

export type Spec = {
	BasePerSecond: number,
	MaxPerSecond: number,
	MaxPerSecondPhone: number,
	LaneRate: number,
	LaneGap: number,
	MaxLanes: number?,
	MaxLanesPhone: number?,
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

export type Emit = { value: number, lane: number, at: number, multiplier: number } -- multiplier : celui de son crédit

export type State = {
	Rate: number, -- apparitions par seconde du crédit en cours
	Multiplier: number, -- multiplicateur du crédit en cours (celui des foulées)
	Announced: number, -- multiplicateur annoncé par le serveur (celui du prochain crédit)
	Pending: number?, -- Announced s'il diffère de Multiplier
	Stride: number, -- vitesse de lecture de TreadmillRun en vigueur
	NextBeat: number?, -- heure du prochain battement (nil : à l'arrêt)
	Queued: number, -- montant pas encore montré
	Pieces: number, -- apparitions prévues
	Emitted: number, -- apparitions sorties depuis la création
	Shown: number, -- montant total montré depuis la création
}

type Piece = { value: number, gap: number, multiplier: number }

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

-- Cantin (09/12 : aucun nombre décimal) : `count` morceaux au plus, entiers dès que total ≥ 1 (le reste réparti, un de
-- plus sur les premiers) : moins de morceaux plutôt qu'un morceau décimal ; seule la part non entière d'un total non
-- entier va sur le dernier. Sous 1 (ou sous minPiece) : un seul morceau. Somme exacte.
function TreadmillRhythm.Split(total: number, count: number, minPiece: number): { number }
	if not finite(total) or total <= 0 then
		return {}
	end
	local unit = math.max(1, minPiece)
	local units = math.floor(total / unit + 1e-9)
	if units < 1 then
		return { total }
	end
	local wanted = math.min(math.max(1, math.floor(count)), units)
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

function TreadmillRhythm.Lanes(spec: Spec, rate: number, phone: boolean?): number
	local lanes = math.max(1, math.ceil(rate / math.max(spec.LaneRate, 1e-6) - 1e-9))
	local cap = if phone then spec.MaxLanesPhone else spec.MaxLanes
	return if cap ~= nil then math.min(lanes, math.max(1, math.floor(cap))) else lanes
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
	local announced = 1 -- multiplicateur annoncé par le serveur (crédits qui arrivent)
	local multiplier = 1 -- multiplicateur du crédit dont les apparitions défilent (foulées)
	local rate = TreadmillRhythm.Rate(spec, 1, isPhone) -- leur cadence
	local nextBeat: number? = nil
	local expectedAt = -math.huge -- crédit du serveur attendu
	local plan: { Piece } = {}
	local emitted = 0
	local shown = 0

	local function planSum(): number
		local sum = 0
		for _, piece in plan do
			sum += piece.value
		end
		return sum
	end

	local function planTime(): number
		local sum = 0
		for _, piece in plan do
			sum += piece.gap
		end
		return sum
	end

	-- Morceaux d'un montant au multiplicateur n, répartis régulièrement sur Period s.
	local function pieces(total: number, n: number): { Piece }
		local count = math.max(1, math.floor(TreadmillRhythm.Rate(spec, n, isPhone) * spec.Period + 0.5))
		local values = TreadmillRhythm.Split(total, count, spec.MinPiece)
		local gap = spec.Period / math.max(1, #values)
		local out: { Piece } = {}
		for _, value in values do
			table.insert(out, { value = value, gap = gap, multiplier = n })
		end
		return out
	end

	local clock = {} :: any

	function clock.SetPhone(_self: Clock, value: boolean)
		isPhone = value -- pris au prochain crédit
	end

	function clock.SetMultiplier(_self: Clock, value: number, _now: number)
		announced = if finite(value) and value > 1 then value else 1
	end

	function clock.Deliver(_self: Clock, amount: number, now: number)
		if not finite(amount) or amount <= 0 then
			return
		end
		local n = announced
		for _, piece in pieces(amount, n) do
			table.insert(plan, piece)
		end
		if planTime() > 2 * spec.Period + 1e-9 then
			-- Jamais plus d'une seconde de retard sur le serveur : le tout regroupé sur une seconde (entier).
			plan = pieces(planSum(), n)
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
			if #plan == 0 then
				if now - beatAt < spec.HoldMax then
					break -- le gain du serveur peut arriver : le battement attend
				end
				if now > expectedAt + spec.IdleAfter then
					-- Plus rien n'arrive (descendu du tapis) : la grille s'arrête, le prochain gain la relance.
					nextBeat = nil
					multiplier = 1
					rate = TreadmillRhythm.Rate(spec, 1, isPhone)
					break
				end
				nextBeat = beatAt + 1 / rate -- battement sauté, la grille garde sa phase
			else
				local piece = table.remove(plan, 1) :: Piece
				multiplier = piece.multiplier
				rate = 1 / piece.gap
				local lanes = TreadmillRhythm.Lanes(spec, rate, isPhone)
				table.insert(out, { value = piece.value, lane = TreadmillRhythm.LaneOffset(spec, emitted, lanes), at = now, multiplier = piece.multiplier })
				emitted += 1
				shown += piece.value
				nextBeat = beatAt + piece.gap
			end
		end
		return out
	end

	function clock.State(_self: Clock): State
		return {
			Rate = rate,
			Multiplier = multiplier,
			Announced = announced,
			Pending = if announced ~= multiplier then announced else nil,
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
