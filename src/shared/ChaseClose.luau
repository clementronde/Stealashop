--!strict
-- ChaseClose (partagé, Cantin 07/12 soir : « je veux qu'il cherche systématiquement à me couper la route dès que je
-- tourne, quelle que soit la largeur de mon virage. Si je passe, c'est parce que j'ai réussi à garder assez d'avance pour
-- franchir le point d'interception avant lui. Aucun type de crochet ne doit garantir l'esquive ») : la poursuite
-- d'interception à courte distance du vigile de magasin de jour (poursuite V3). Interrupteur
-- Features.ChaseCloseIntercept (PROD) / ChaseCloseInterceptDev (DEV et TEST), lu à chaque appel (Shared/LiveFeatures) ;
-- valeurs et règle complète : Config/Chase.Close (V0 Cantin 07/12 soir). Allumé, il remplace Features.ChaseIntercept
-- (Shared/ChaseIntercept, le pas de côté plafonné du 07/12 après-midi), qui reste la base de repli.
--
-- Le serveur n'apprend un virage qu'un retard plus tard, et le joueur ne voit la réponse du vrai vigile qu'un retard
-- après : à courte distance, le vrai vigile visait une position estimée en ligne droite, dehors de la courbe, et tournait
-- autour du joueur sans jamais le toucher. Ici, le vigile que le joueur poursuivi VOIT est un « fantôme » : une place
-- qui poursuit le joueur avec les moyens du vigile (sa vitesse du duel, une accélération bornée : il ne tourne ni ne
-- repart d'un coup), vers le point d'interception du joueur tel qu'il court maintenant (cap, vitesse, rotation). Le même
-- calcul des deux côtés, sur les mêmes données :
--   - client du joueur poursuivi (GuardViewController) : sa position et sa course à lui, image par image ; le fantôme
--     est l'image de son vigile (affichage seulement, rien n'est envoyé au serveur) ;
--   - serveur (Guard/Close, GuardService) : la position et la course REÇUES du voleur, donc la même suite un retard
--     montant plus tard ; le fantôme rejoué est la place que jugent les règles de capture. Le serveur décide seul.
-- Le vrai vigile, lui, court vers la place où son fantôme sera (Forecast) : les deux se rejoignent dès que le joueur
-- garde sa course un retard durant, et les autres joueurs voient le vrai vigile.
-- Le fantôme ne quitte le vrai vigile (l'« ancre » : sa place répliquée chez le client, sa place d'il y a tout le retard
-- compensé sur le serveur) que quand le joueur est à portée (Range), ne fuit plus tout droit (EngageAway) et que rien
-- ne les sépare ; jamais à travers un mur ni un rayon (block), jamais plus loin de l'ancre qu'OffsetMin (ou
-- OffsetSeconds de sa course), jamais dans le joueur (StandOff). Dès que le joueur refuit tout droit, il revient sur
-- l'ancre (ReturnSpeed) et la loi V3 en ligne droite reprend la main, inchangée.
-- Calculs seulement (nombres à plat) ; aucun service Roblox.
--
-- API :
--   ChaseClose.On() -> boolean
--   ChaseClose.Config() -> table?
--   ChaseClose.New() -> State
--   ChaseClose.Range(cfg, walk) -> number                      portée de l'interception pour un voleur de marche `walk`
--   ChaseClose.Worth(state, cfg, thief, anchor, walk) -> boolean   assez près pour tester la ligne entre eux (rayons)
--   ChaseClose.Predict(cfg, px, pz, vx, vz, omega, t) -> (x, z, vx, vz)
--       où sera le voleur dans t s s'il garde sa vitesse et sa rotation (arc de TurnHorizon s au plus, puis tout droit)
--   ChaseClose.Meet(cfg, gx, gz, speed, px, pz, vx, vz, omega, reach) -> (x, z, tGuard, tThief, reachable)
--       point d'interception : le plus tôt où un vigile parti de (gx, gz) à `speed` studs/s touche (à `reach` studs) le
--       voleur sur sa course prévue ; sans solution avant MeetSeconds : le point de sa course où il manque le moins, et
--       reachable = false (tGuard > tThief : le voleur y passe le premier)
--   ChaseClose.Step(state, cfg, now, dt, input) -> (Vector3, boolean, string?)
--       un pas : place du fantôme, engagé ou non, événement ("Engaged", "Released" ou nil)
--   ChaseClose.Forecast(state, cfg, seconds, input) -> (Vector3, Vector3)
--       place et vitesse du fantôme dans `seconds` s si le voleur garde sa course (le point que vise le vrai vigile)
--   ChaseClose.Eta(state, cfg, thief, reach, speed) -> number  temps qu'il faut au fantôme pour être à `reach` studs
--   ChaseClose.Committed(cfg, stillFor, eta, lag) -> boolean   voleur à l'arrêt : sa capture est-elle déjà jouée ?
--   ChaseClose.Touch(before, after, front, side) -> (boolean, number)   Shared/ChaseIntercept.Touch (corps balayé)
--   ChaseClose.SideReach(half, front) -> number                portée d'épaule (Config/Chase.Intercept : corps mesurés)
--   ChaseClose.HalfWidth(model) -> number
--   ChaseClose.Lag(ping) -> number                             retard compensé (Guard/ClientView.Lag)

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = (ReplicatedStorage :: any).Shared
local Chase = require(Shared.Config.Chase) :: any
local LiveFeatures = require(Shared.LiveFeatures) :: any
local ChaseIntercept = require(Shared.ChaseIntercept) :: any

local SWITCH = "ChaseCloseIntercept"
local SMOOTH_SWITCH = "ChaseCloseSmooth" -- Cantin 08/12 : petits écarts sans engagement (Config/Chase.Close.Smooth)

local MAX_STEP = 0.1 -- pas compté au plus (s) : image longue
local TINY = 1e-6

export type Input = {
	thief: Vector3, -- place du voleur (chez le client : la sienne ; sur le serveur : celle qu'il reçoit)
	velocity: Vector3, -- sa course à plat, bornée à sa marche
	walk: number, -- sa marche (Humanoid.WalkSpeed, posée par le serveur)
	anchor: Vector3, -- place vue du vrai vigile
	speed: number, -- vitesse du vigile dans le duel (studs/s)
	chasing: boolean, -- poursuite V3 de ce joueur en cours
	clear: boolean, -- rien entre l'ancre et le voleur (ni mur, ni rayon, ni meuble bas)
	block: ((from: Vector3, to: Vector3) -> number?)?, -- part libre d'un segment avant un mur (nil : libre)
	hold: boolean?, -- client : le joueur vient d'être attrapé, le fantôme reste où il est (le vrai vigile vient à lui)
	-- Cantin 11/12 (Features.ChaseCatchHoldFix, client seulement) : après une capture, l'écart qui fond ne va jamais plus vite
	-- que ceci (studs/s) ; nil : max(ReturnSpeed, écart × ReturnRate), comme avant (le serveur ne le donne jamais).
	returnMax: number?,
}

export type State = {
	engaged: boolean,
	wantSince: number?, -- pas engagé : conditions réunies depuis (os.clock)
	lostSince: number?, -- engagé : conditions perdues depuis
	engagedAt: number,
	gx: number, -- place du fantôme
	gz: number,
	vx: number, -- sa vitesse
	vz: number,
	offX: number, -- fantôme − ancre
	offZ: number,
	ax: number, -- ancre au pas d'avant, et sa vitesse lissée
	az: number,
	avx: number,
	avz: number,
	anchored: boolean,
	heading: number?, -- dernier cap du voleur (rad)
	turned: number, -- cap déroulé (rad)
	straight: number, -- cap déroulé de référence : le dernier où il courait droit (rad)
	turns: { { at: number, angle: number } }, -- caps relevés sur TurnWindow s
	omega: number, -- rotation de sa course (rad/s, signée)
	jumpAt: number?, -- dernier changement de cap d'un coup (plus de TurnJump degrés)
	-- Cantin 08/12 (Features.ChaseCloseSmooth) :
	calmSince: number?, -- sa course ne tourne plus (rotation sous TurnMin) depuis
	devSince: number?, -- sa course est à EngageTurn degrés au moins de son cap de référence depuis (même côté)
	devSign: number, -- ce côté (+1, −1)
	heldBack: boolean?, -- à ce pas : un écart qui aurait engagé avant ne tient pas encore (relevé)
	stillSince: number?, -- voleur à l'arrêt depuis
	-- relevé du dernier pas (journal, bancs, retenue)
	aimX: number,
	aimZ: number,
	tGuard: number,
	tThief: number,
	reachable: boolean,
	contact: boolean, -- le fantôme est au contact du voleur (StandOff)
	holding: boolean, -- client : capture en cours, le fantôme reste au contact (Input.hold)
	share: number, -- part de sa marche avec laquelle le voleur s'éloigne du fantôme (−1 à 1)
	range: number,
}

local ChaseClose = {}

local function positive(value: any): boolean
	return type(value) == "number" and value > 0 and value < math.huge
end

function ChaseClose.Config(): any
	return Chase.Close
end

function ChaseClose.On(): boolean
	return type(Chase.Close) == "table" and LiveFeatures.On(SWITCH) == true
end

-- Cantin 08/12 (Features.ChaseCloseSmooth / ChaseCloseSmoothDev, Config/Chase.Close.Smooth) : lu à chaque pas.
function ChaseClose.SmoothOn(): boolean
	return type(Chase.Close) == "table" and type(Chase.Close.Smooth) == "table" and LiveFeatures.On(SMOOTH_SWITCH) == true
end

function ChaseClose.New(): State
	return {
		engaged = false,
		engagedAt = 0,
		gx = 0,
		gz = 0,
		vx = 0,
		vz = 0,
		offX = 0,
		offZ = 0,
		ax = 0,
		az = 0,
		avx = 0,
		avz = 0,
		anchored = false,
		turned = 0,
		straight = 0,
		turns = {},
		omega = 0,
		devSign = 0,
		aimX = 0,
		aimZ = 0,
		tGuard = 0,
		tThief = 0,
		reachable = false,
		contact = false,
		holding = false,
		share = 1,
		range = 0,
	}
end

ChaseClose.Touch = ChaseIntercept.Touch
ChaseClose.Lag = ChaseIntercept.Lag

function ChaseClose.SideReach(half: number, front: number): number
	return ChaseIntercept.SideReach(Chase.Intercept, half, front)
end

function ChaseClose.HalfWidth(model: Instance): number
	return ChaseIntercept.HalfWidth(model, Chase.Intercept)
end

-- Portée de l'interception : RangeFactor × la distance de croisière de la loi V3 (Guard/ChaseLaw.Distance).
function ChaseClose.Range(cfg: any, walk: number): number
	local v3 = Chase.V3
	local hold = if positive(v3.HoldDistance) then v3.HoldDistance else 0
	local seconds = if positive(v3.HoldSeconds) then v3.HoldSeconds else 0
	return cfg.RangeFactor * math.max(hold, seconds * (if positive(walk) then walk else 0))
end

-- Le voleur est-il assez près pour que la ligne entre le vrai vigile et lui vaille d'être testée (rayons du client et du
-- serveur) ? Fantôme engagé : toujours ; sinon à portée d'engagement de la place où il est vu.
function ChaseClose.Worth(state: State, cfg: any, thief: Vector3, anchor: Vector3, walk: number): boolean
	if state.engaged then
		return true
	end
	local dx, dz = thief.X - (anchor.X + state.offX), thief.Z - (anchor.Z + state.offZ)
	return dx * dx + dz * dz <= ChaseClose.Range(cfg, walk) ^ 2
end

-- Distance de non-entrée autour du voleur : Close.StandOff, sinon l'écart de l'image freinée (ClientView.Display.MinGap).
local function standOff(cfg: any): number
	if positive(cfg.StandOff) then
		return cfg.StandOff
	end
	local display = Chase.ClientView.Display
	return if type(display) == "table" and positive(display.MinGap) then display.MinGap else 2
end

local function stillSpeed(): number
	local limit = Chase.ClientView.StillSpeed
	return if positive(limit) then limit else 0
end

-- Portée de contact du serveur (Chase.ClientView.ContactReach ; sans elle, la portée du vigile de jour, 4 studs).
local function frontReach(): number
	local reach = Chase.ClientView.ContactReach
	return if positive(reach) then reach else 4
end

function ChaseClose.Predict(cfg: any, px: number, pz: number, vx: number, vz: number, omega: number, t: number): (number, number, number, number)
	if math.abs(omega) < 1e-3 or t <= 0 then
		return px + vx * t, pz + vz * t, vx, vz
	end
	local arc = math.min(t, cfg.TurnHorizon)
	local theta = omega * arc
	local sin, cos = math.sin(theta), math.cos(theta)
	local x = px + (vx * sin - vz * (1 - cos)) / omega
	local z = pz + (vx * (1 - cos) + vz * sin) / omega
	local ex, ez = vx * cos - vz * sin, vx * sin + vz * cos
	local rest = t - arc
	return x + ex * rest, z + ez * rest, ex, ez
end

function ChaseClose.Meet(
	cfg: any,
	gx: number,
	gz: number,
	speed: number,
	px: number,
	pz: number,
	vx: number,
	vz: number,
	omega: number,
	reach: number
): (number, number, number, number, boolean)
	local dx, dz = px - gx, pz - gz
	local distance = math.sqrt(dx * dx + dz * dz)
	local own = if positive(speed) then speed else 0
	if distance <= reach then
		return px, pz, 0, 0, true -- déjà au contact
	end
	if vx * vx + vz * vz < stillSpeed() ^ 2 or own <= 0 then
		-- Voleur à l'arrêt : droit sur lui.
		return px, pz, if own > 0 then (distance - reach) / own else math.huge, 0, own > 0
	end
	local step = cfg.MeetStep
	local last = cfg.MeetSeconds
	local bestMiss, bestT = distance - reach, 0
	local previousT = 0
	local t = step
	while t <= last + TINY do
		local qx, qz = ChaseClose.Predict(cfg, px, pz, vx, vz, omega, t)
		local ex, ez = qx - gx, qz - gz
		local miss = math.sqrt(ex * ex + ez * ez) - reach - own * t
		if miss <= 0 then
			-- Entre le pas d'avant et celui-ci : le moment où il le touche tout juste (par moitiés).
			local low, high = previousT, t
			for _ = 1, 4 do
				local middle = (low + high) / 2
				local mx, mz = ChaseClose.Predict(cfg, px, pz, vx, vz, omega, middle)
				local fx, fz = mx - gx, mz - gz
				if math.sqrt(fx * fx + fz * fz) - reach - own * middle <= 0 then
					high = middle
				else
					low = middle
				end
			end
			local hx, hz = ChaseClose.Predict(cfg, px, pz, vx, vz, omega, high)
			return hx, hz, high, high, true
		end
		-- Le point où il manque le moins ; à égalité, le plus loin sur sa course (il coupe au lieu de suivre).
		if miss <= bestMiss + 1e-3 then
			bestMiss, bestT = miss, t
		end
		previousT = t
		t += step
	end
	-- Pas de rencontre possible (voleur aussi rapide qui s'éloigne) : il vise le point de sa course où il manque le
	-- moins, LeadSeconds s devant le voleur au plus (plus loin, un simple changement de côté l'enverrait courir de
	-- travers au lieu de gagner du terrain).
	local lead = math.min(bestT, cfg.LeadSeconds)
	local bestX, bestZ = ChaseClose.Predict(cfg, px, pz, vx, vz, omega, lead)
	local fx, fz = bestX - gx, bestZ - gz
	return bestX, bestZ, math.max(math.sqrt(fx * fx + fz * fz) - reach, 0) / own, lead, false
end

-- Cap et rotation du voleur : sa course tourne de `omega` rad/s (relevée sur TurnWindow s). Un changement de cap de plus
-- de TurnJump degrés d'un pas à l'autre est un demi-tour, pas un virage : la rotation repart de zéro.
local function track(state: State, cfg: any, now: number, vx: number, vz: number)
	local turns = state.turns
	if vx * vx + vz * vz < stillSpeed() ^ 2 then
		state.heading = nil
		state.omega = 0
		table.clear(turns)
		if state.stillSince == nil then
			state.stillSince = now
		end
		return
	end
	state.stillSince = nil
	local angle = math.atan2(vz, vx)
	local before = state.heading
	state.heading = angle
	if before == nil then
		state.turned = 0
		state.straight = 0
		table.clear(turns)
		table.insert(turns, { at = now, angle = 0 })
		state.omega = 0
		return
	end
	local delta = (angle - before + math.pi) % (2 * math.pi) - math.pi
	if math.abs(delta) > math.rad(cfg.TurnJump) then
		state.turned = 0
		state.straight = 0
		table.clear(turns)
		table.insert(turns, { at = now, angle = 0 })
		state.omega = 0
		state.jumpAt = now
		return
	end
	state.turned += delta
	table.insert(turns, { at = now, angle = state.turned })
	while #turns > 2 and turns[2].at <= now - cfg.TurnWindow do
		table.remove(turns, 1)
	end
	local first = turns[1]
	local span = now - first.at
	local omega = if span >= cfg.TurnMinSpan then (state.turned - first.angle) / span else 0
	state.omega = math.clamp(omega, -cfg.TurnMax, cfg.TurnMax)
	if math.abs(state.omega) < cfg.TurnMin then
		-- Cantin 08/12 (Features.ChaseCloseSmooth) : le cap de référence ne suit qu'après Smooth.StraightSeconds s de course
		-- droite (un écart bref ne devient pas tout de suite sa nouvelle référence, ni l'inverse).
		local smooth = if ChaseClose.SmoothOn() then cfg.Smooth else nil
		if smooth == nil then
			state.straight = state.turned -- il court droit : son cap de référence
		else
			local calm = state.calmSince
			if calm == nil then
				state.calmSince = now
				calm = now
			end
			if now - (calm :: number) >= smooth.StraightSeconds then
				state.straight = state.turned
			end
		end
	else
		state.calmSince = nil
	end
end

-- Un pas du fantôme engagé : il accélère (au plus speed ÷ AccelSeconds) vers le point d'interception, à `speed` studs/s
-- au plus, et n'entre pas de lui-même à moins de `gap` studs du voleur (il s'y arrête net : le contact).
local function pursue(
	cfg: any,
	gx: number,
	gz: number,
	vx: number,
	vz: number,
	speed: number,
	dt: number,
	px: number,
	pz: number,
	pvx: number,
	pvz: number,
	omega: number,
	gap: number
): (number, number, number, number, boolean, number, number, number, number, boolean)
	local aimX, aimZ, tGuard, tThief, reachable = ChaseClose.Meet(cfg, gx, gz, speed, px, pz, pvx, pvz, omega, gap)
	local dx, dz = aimX - gx, aimZ - gz
	local far = math.sqrt(dx * dx + dz * dz)
	local wantX, wantZ = 0, 0
	if far > 1e-3 then
		wantX, wantZ = dx / far * speed, dz / far * speed
	end
	-- Accélération bornée (speed ÷ AccelSeconds) : dans un virage (le cap voulu fait moins de 90° avec sa course), il
	-- tourne sans ralentir (sa course pivote d'au plus accélération ÷ vitesse rad/s) et finit de prendre sa vitesse ; pour
	-- un demi-tour ou un pas en travers (plus de 90°), il freine et repart (changement de vitesse en ligne droite).
	local most = speed / math.max(cfg.AccelSeconds, 1e-3) * dt
	local run = math.sqrt(vx * vx + vz * vz)
	if far <= 1e-3 then
		-- Rien à viser (déjà dessus) : il freine.
		if run <= most or run < TINY then
			vx, vz = 0, 0
		else
			vx, vz = vx * (run - most) / run, vz * (run - most) / run
		end
	elseif run < TINY then
		local start = math.min(most, speed)
		vx, vz = wantX / speed * start, wantZ / speed * start
	else
		local dot = (vx * wantX + vz * wantZ) / (run * speed)
		if dot >= 0 then
			local angle = math.acos(math.clamp(dot, -1, 1))
			local turn = math.min(angle, most / math.max(run, 0.25 * speed))
			if vx * wantZ - vz * wantX < 0 then
				turn = -turn
			end
			local cos, sin = math.cos(turn), math.sin(turn)
			local faster = math.min(run + most, speed)
			vx, vz = (vx * cos - vz * sin) / run * faster, (vx * sin + vz * cos) / run * faster
		else
			local cx, cz = wantX - vx, wantZ - vz
			local change = math.sqrt(cx * cx + cz * cz)
			if change <= most or change < TINY then
				vx, vz = wantX, wantZ
			else
				vx, vz = vx + cx / change * most, vz + cz / change * most
			end
		end
	end
	local fast = math.sqrt(vx * vx + vz * vz)
	if fast > speed and fast > TINY then
		vx, vz = vx / fast * speed, vz / fast * speed
	end
	local nx, nz = gx + vx * dt, gz + vz * dt
	-- Jamais dans le voleur par son propre mouvement.
	local ox, oz = gx - px, gz - pz
	local d0 = math.sqrt(ox * ox + oz * oz)
	local ex, ez = nx - px, nz - pz
	local d1 = math.sqrt(ex * ex + ez * ez)
	local contact = false
	if d0 <= gap + 1e-3 then
		contact = true
		if d1 < d0 then
			nx, nz, vx, vz = gx, gz, 0, 0 -- le voleur est venu sur lui : il ne s'approche pas plus
		end
	elseif d1 < gap then
		-- Le trajet entre dans le cercle : arrêt net au bord.
		local mx, mz = nx - gx, nz - gz
		local length2 = mx * mx + mz * mz
		local along = ox * mx + oz * mz
		local inside = along * along - length2 * (d0 * d0 - gap * gap)
		local share = if inside > 0 and length2 > TINY then math.clamp((-along - math.sqrt(inside)) / length2, 0, 1) else 0
		nx, nz, vx, vz = gx + mx * share, gz + mz * share, 0, 0
		contact = true
	end
	return nx, nz, vx, vz, contact, aimX, aimZ, tGuard, tThief, reachable
end

function ChaseClose.Step(state: State, cfg: any, now: number, dt: number, input: Input): (Vector3, boolean, string?)
	local step = math.clamp(dt, 0, MAX_STEP)
	local anchor = input.anchor
	local ax, az = anchor.X, anchor.Z
	-- Vitesse de l'ancre (le vrai vigile tel qu'il est vu), lissée : celle du fantôme à l'engagement.
	if state.anchored and step > 1e-4 then
		local rx, rz = (ax - state.ax) / step, (az - state.az) / step
		state.avx += (rx - state.avx) * 0.5
		state.avz += (rz - state.avz) * 0.5
	elseif not state.anchored then
		state.avx, state.avz = 0, 0
	end
	state.ax, state.az, state.anchored = ax, az, true

	local thief = input.thief
	local px, pz = thief.X, thief.Z
	local pvx, pvz = input.velocity.X, input.velocity.Z
	local walk = if positive(input.walk) then input.walk else 0
	track(state, cfg, now, pvx, pvz)

	-- Place de référence : le fantôme (ancre + écart en cours).
	local gx, gz = ax + state.offX, az + state.offZ
	local dx, dz = px - gx, pz - gz
	local distance = math.sqrt(dx * dx + dz * dz)
	local share = 0
	if state.stillSince == nil and distance > 1e-3 and walk > 0 then
		share = math.clamp((pvx * dx + pvz * dz) / (distance * walk), -1, 1)
	end
	state.share = share
	local range = ChaseClose.Range(cfg, walk)
	state.range = range
	local near = distance <= range * (if state.engaged then cfg.RangeRelease else 1)
	-- Pour s'engager : il ne s'éloigne presque plus (il court de travers, revient, s'arrête : part sous EngageSide), ou
	-- il vient de tourner : sa course a changé de plus de TurnJump degrés d'un coup il y a TurnMemory s au plus, ou elle a
	-- tourné d'au moins EngageTurn degrés depuis qu'il ne court plus droit (rotation d'au moins TurnMin rad/s). Ce test
	-- ne dépend que de SA course : un voleur qui court tout droit sans tourner reste à la loi V3, même si le vigile n'est
	-- pas pile derrière lui.
	-- Pour rester engagé : il tourne encore, ou ne fuit pas droit devant le fantôme, ou il est contre lui (un voleur qui
	-- tourne en rond avec le fantôme dans son dos « fuit droit devant lui » à chaque instant : c'est sa rotation qui compte).
	state.heldBack = nil
	local jumpAt = state.jumpAt
	local jumped = jumpAt ~= nil and now - jumpAt <= cfg.TurnMemory
	local rotating = math.abs(state.omega) >= cfg.TurnMin or jumped
	local turning: boolean
	if state.engaged then
		turning = rotating or share < cfg.EngageAway or distance <= standOff(cfg) + cfg.HoldSlack
	else
		local deviation = state.turned - state.straight
		local turned = math.abs(deviation) >= math.rad(cfg.EngageTurn)
		local smooth = if ChaseClose.SmoothOn() then cfg.Smooth else nil
		if smooth ~= nil then
			-- Cantin 08/12 (Features.ChaseCloseSmooth : « un petit écart entraîne une correction fluide ») : l'écart de cap doit
			-- tenir Smooth.HoldSeconds s du même côté (un écart bref gauche-droite n'engage pas) ; le retour vers lui (part sous
			-- EngageSide) et le demi-tour (TurnJump) engagent tout de suite, comme avant.
			local side = if deviation >= 0 then 1 else -1
			if turned and (state.devSince == nil or state.devSign ~= side) then
				state.devSince, state.devSign = now, side
			elseif not turned then
				state.devSince, state.devSign = nil, 0
			end
			local held = turned
			local since = state.devSince
			turned = since ~= nil and now - (since :: number) >= smooth.HoldSeconds
			state.heldBack = held and not turned -- relevé : l'écart aurait engagé avant (Guard/Close l'écrit)
		end
		turning = share < cfg.EngageSide or jumped or turned
	end
	local want = input.chasing and input.clear and near and turning and positive(input.speed)
	local event: string? = nil
	if state.engaged then
		if want then
			state.lostSince = nil
		else
			local since = state.lostSince
			if since == nil then
				state.lostSince = now
				since = now
			end
			if not input.chasing or now - (since :: number) >= cfg.ReleaseSeconds then
				state.engaged = false
				state.lostSince = nil
				state.wantSince = nil
				state.contact = false
				event = "Released"
				state.devSince, state.devSign = nil, 0 -- Cantin 08/12 (ChaseCloseSmooth) : un nouvel écart doit de nouveau tenir
			end
		end
	elseif want then
		local since = state.wantSince
		if since == nil then
			state.wantSince = now
			since = now
		end
		if now - (since :: number) >= cfg.ConfirmSeconds then
			state.engaged = true
			state.engagedAt = now
			state.wantSince = nil
			state.lostSince = nil
			-- Il part de la place où il est vu, avec l'élan du vrai vigile.
			state.gx, state.gz = gx, gz
			state.vx, state.vz = state.avx, state.avz
			event = "Engaged"
			state.devSince, state.devSign = nil, 0
		end
	else
		state.wantSince = nil
	end

	-- Capture en cours (`hold`, chez le joueur attrapé) : le fantôme, s'il était écarté du vrai vigile, finit sa charge sur le
	-- joueur immobilisé et reste au contact tant que `hold` dure ; c'est le vrai vigile qui vient à lui (Guard/Close.
	-- Settle). Quand `hold` cesse, ce qui reste d'écart fond comme d'habitude.
	local holding = false
	if input.hold == true and not state.engaged and positive(input.speed) then
		holding = state.holding or state.offX ~= 0 or state.offZ ~= 0
	end
	state.holding = holding

	if state.engaged or holding then
		local speed = input.speed
		local fx, fz = state.gx, state.gz
		if holding then
			pvx, pvz = 0, 0
		end
		local nx, nz, vx, vz, contact, aimX, aimZ, tGuard, tThief, reachable =
			pursue(cfg, fx, fz, state.vx, state.vz, speed, step, px, pz, pvx, pvz, if holding then 0 else state.omega, standOff(cfg))
		state.aimX, state.aimZ, state.tGuard, state.tThief, state.reachable = aimX, aimZ, tGuard, tThief, reachable
		local block = input.block
		local y = thief.Y
		if block ~= nil then
			-- Jamais à travers un mur ni un rayon : le pas s'arrête WallMargin avant (le rayon est prolongé d'autant au-delà du
			-- pas : sinon un pas qui finit juste avant le mur le laissait à moins de WallMargin, corps dans le mur).
			local mx, mz = nx - fx, nz - fz
			local length = math.sqrt(mx * mx + mz * mz)
			if length > 1e-3 then
				local reach = length + cfg.WallMargin
				local ux, uz = mx / length, mz / length
				local free = block(Vector3.new(fx, y, fz), Vector3.new(fx + ux * reach, y, fz + uz * reach))
				if free ~= nil then
					local kept = math.clamp(free * reach - cfg.WallMargin, 0, length)
					nx, nz, vx, vz = fx + ux * kept, fz + uz * kept, 0, 0
				end
			end
		end
		-- Jamais plus loin du vrai vigile qu'OffsetMin (ou OffsetSeconds de sa course), ni de l'autre côté d'un mur vu de lui.
		local ox, oz = nx - ax, nz - az
		local off = math.sqrt(ox * ox + oz * oz)
		local most = math.max(cfg.OffsetMin, cfg.OffsetSeconds * speed)
		if off > most and not holding then
			-- Ramené vers le vrai vigile, mais jamais à travers le joueur : si ce retour coupe son cercle (fantôme au contact,
			-- vrai vigile parti de l'autre côté de lui), il reste où il est, au contact (la capture vient de là).
			local cx, cz = ax + ox / off * most, az + oz / off * most
			local mx, mz = cx - nx, cz - nz
			local length2 = mx * mx + mz * mz
			local t = if length2 > TINY then math.clamp(((px - nx) * mx + (pz - nz) * mz) / length2, 0, 1) else 0
			local qx, qz = nx + mx * t - px, nz + mz * t - pz
			if qx * qx + qz * qz >= (standOff(cfg) - 1e-6) ^ 2 then
				ox, oz = cx - ax, cz - az
				off = most
			end
		end
		if block ~= nil and off > 1e-3 and not holding then
			local free = block(Vector3.new(ax, y, az), Vector3.new(ax + ox, y, az + oz))
			if free ~= nil then
				local kept = math.max(free * off - cfg.WallMargin, 0) / off
				ox, oz = ox * kept, oz * kept
				vx, vz = 0, 0
			end
		end
		state.gx, state.gz = ax + ox, az + oz
		state.vx, state.vz = vx, vz
		state.offX, state.offZ = ox, oz
		state.contact = contact
	else
		-- Pas engagé : l'écart fond, le fantôme rejoint le vrai vigile sans saut.
		local ox, oz = state.offX, state.offZ
		local off = math.sqrt(ox * ox + oz * oz)
		if off > 0 then
			local melt = math.max(cfg.ReturnSpeed, off * cfg.ReturnRate) * step
			local fastest = input.returnMax
			if fastest ~= nil and positive(fastest) then
				melt = math.min(melt, fastest * step) -- Cantin 11/12 (ChaseCatchHoldFix) : rejointe à une vitesse de course
			end
			if melt >= off then
				ox, oz = 0, 0
			else
				ox, oz = ox * (off - melt) / off, oz * (off - melt) / off
			end
		end
		state.offX, state.offZ = ox, oz
		state.gx, state.gz = ax + ox, az + oz
		state.vx, state.vz = state.avx, state.avz
		state.contact = false
		state.reachable = false
	end
	return Vector3.new(state.gx, anchor.Y, state.gz), state.engaged, event
end

function ChaseClose.Forecast(state: State, cfg: any, seconds: number, input: Input): (Vector3, Vector3)
	local anchor = input.anchor
	local gx, gz, vx, vz = state.gx, state.gz, state.vx, state.vz
	if not state.engaged or seconds <= 0 then
		return Vector3.new(gx, anchor.Y, gz), Vector3.new(vx, 0, vz)
	end
	local px, pz = input.thief.X, input.thief.Z
	local pvx, pvz = input.velocity.X, input.velocity.Z
	if state.stillSince ~= nil then
		pvx, pvz = 0, 0
	end
	local omega = state.omega
	local gap = standOff(cfg)
	local touch = frontReach() + cfg.HoldSlack
	local step = cfg.ForecastStep
	local t = 0
	-- Le voleur suit sa course prévue jusqu'au contact du fantôme ; là, son client retient sa marche : il n'en bouge plus
	-- (sans cela, la place prévue du fantôme partirait à sa suite, bien au-delà de l'endroit où la capture a lieu).
	local heldX: number?, heldZ: number? = nil, nil
	while t < seconds - TINY do
		local h = math.min(step, seconds - t)
		local qx, qz, qvx, qvz = px, pz, 0, 0
		local turn = 0
		if heldX ~= nil and heldZ ~= nil then
			qx, qz = heldX, heldZ
		else
			qx, qz, qvx, qvz = ChaseClose.Predict(cfg, px, pz, pvx, pvz, omega, t)
			turn = if t < cfg.TurnHorizon then omega else 0
		end
		local nx, nz, nvx, nvz = pursue(cfg, gx, gz, vx, vz, input.speed, h, qx, qz, qvx, qvz, turn, gap)
		gx, gz, vx, vz = nx, nz, nvx, nvz
		if heldX == nil then
			local dx, dz = qx - gx, qz - gz
			if dx * dx + dz * dz <= touch * touch then
				heldX, heldZ = qx, qz
			end
		end
		t += h
	end
	return Vector3.new(gx, anchor.Y, gz), Vector3.new(vx, 0, vz)
end

function ChaseClose.Eta(state: State, cfg: any, thief: Vector3, reach: number, speed: number): number
	local dx, dz = thief.X - state.gx, thief.Z - state.gz
	local distance = math.sqrt(dx * dx + dz * dz)
	local left = distance - reach
	if left <= 0 then
		return 0
	end
	if not positive(speed) then
		return math.huge
	end
	local toward = if distance > 1e-3 then math.clamp((state.vx * dx + state.vz * dz) / distance, 0, speed) else 0
	local accel = speed / math.max(cfg.AccelSeconds, 1e-3)
	local rampTime = (speed - toward) / accel
	local rampLength = (speed + toward) / 2 * rampTime
	if left <= rampLength then
		return (-toward + math.sqrt(toward * toward + 2 * accel * left)) / accel
	end
	return rampTime + (left - rampLength) / speed
end

-- Voleur à l'arrêt depuis `stillFor` s, fantôme qui sera au contact dans `eta` s : sa capture est-elle déjà jouée ? Le
-- serveur la décide `lag` s (le retard compensé) avant qu'elle arrive chez le joueur : décidée quand le fantôme est à
-- `lag` s du contact, elle arrive au contact visible. Chez le joueur (GuardViewController), sa marche est retenue dès ce
-- moment : repartir plus tôt reste une vraie fuite, repartir dans ce dernier instant ne sauve plus.
function ChaseClose.Committed(cfg: any, stillFor: number, eta: number, lag: number): boolean
	return stillFor >= cfg.StillSeconds and eta <= math.max(lag, 0)
end

return ChaseClose
