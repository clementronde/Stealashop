--!strict
-- Guard/Sleep (serveur, 13/12 ; Cantin : « la carte zZz Sleeping Guards, il faudrait que ça soit disponible ») : module
-- d'aide de GuardService et de MonetizationService (sous-dossier : le Loader ne le démarre pas). État du boost Robux
-- « Sleeping Guards 60s » (Config/Boosts, clé SleepGuards), vendu avec Features.SleepGuardsBoost (SleepGuardsBoostDev dans
-- le jeu DEV), lus au chargement de Config/Boosts (Ready). Interrupteur coupé : Start n'est jamais appelé (aucun reçu
-- livré), tout le reste répond « éveillé » : exactement comme avant.
--
-- Règle (Config/Boosts ; Cantin 13/12) : à l'achat, les vigiles de jour, les vigiles de nuit et les policiers du serveur
-- dorment Duration s (60) ; tout le serveur en profite. Aucune recharge : n'importe qui rachète à tout moment, même
-- pendant le sommeil, et un rachat remet la fin à Duration s depuis ce rachat (pas de cumul). Pendant le sommeil :
--   - Hold (GuardService.update, chaque image) : une poursuite en cours s'arrête (giveUp, comme un abandon), le vigile
--     s'arrête net sur place, Run et Walk coupés, et plus rien ne bouge : ni pas, ni repérage, ni jauge, ni capture ;
--     une capture en cours (Catch) se termine en retour (relecture du 13/12 : ni objet tombé suivi, ni départ pour qui le
--     ramasse, au réveil il reprend sa ronde) ;
--     un vigile qui s'efface (Fade) finit de s'effacer. À la fin, il reprend où il en était (ronde, retour), ses
--     minuteurs décalés du temps dormi, comme le gel de la cinématique d'ouverture (vague 62), sa marche relancée ;
--   - Blocks (GuardService.spawnGuard, retarget) : aucun vigile ne sort pour un voleur, aucun ne fait demi-tour ;
--   - RefusesDriver (GuardService.StartDriverChase) : aucun policier n'est envoyé ; le témoin qui appelle garde son appel
--     en cours et la police part à son réveil (WitnessService, GuardService.IsAsleep) ;
--   - Blocks (GuardService.IsInGuardLight) : la lampe n'éclaire personne.
-- Policier : poursuite de StartDriverChase marquée Police = true (WitnessService). Les conducteurs du camion ne dorment
-- pas (V0 : ni vigiles ni policiers).
-- Attribut du Workspace : EndsAtAttribute (GuardsSleepEndsAt, heure serveur de fin du sommeil ; aucun « Zzz » n'existe
-- pour un vigile : rien ne le lit encore). Aucune recharge posée (SleepCooldownEndsAt jamais écrit : le bouton du HUD
-- reste cliquable). État perdu si le serveur s'arrête (V0).
--
-- API :
--   Sleep.Config -> Boost?                         l'entrée SleepGuards de Config/Boosts (nil : absente)
--   Sleep.Bind(service, giveUp, stop, releaseFollow, startReturn)   GuardService.Start : ses fonctions
--   Sleep.Bound() -> boolean                       liées (sinon MonetizationService refuse le reçu, NotProcessedYet)
--   Sleep.Asleep(now?) -> boolean                  sommeil en cours (now : os.clock)
--   Sleep.Start() -> (boolean, string)             endort tout, ou remet la fin à Duration s (rachat) ; false seulement
--                                                  sans Config (entrée absente, Duration illisible)
--   Sleep.Affects(guard) -> boolean                vigile de jour ou de nuit, ou policier
--   Sleep.Blocks(guard?) -> boolean                sommeil en cours, et ce vigile concerné (sans argument : tout vigile)
--   Sleep.RefusesDriver(chase) -> boolean          policier demandé pendant le sommeil
--   Sleep.Hold(guard, now) -> boolean              GuardService.update : true = rien d'autre ce tour

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Boosts = require((ReplicatedStorage :: any).Shared.Config.Boosts) :: any

local KEY = "SleepGuards"
local REASON = "endormi (Sleeping Guards)"
-- États où le vigile poursuit (ou garde un objet tombé, prêt à repartir) : abandonnés à l'endormissement.
local PURSUIT = { Wait = true, Chase = true, Follow = true }
-- Allures relancées au réveil si elles jouaient à l'endormissement.
local GAITS = { "Run", "Sprint", "Walk" }

local Sleep = {}

Sleep.Config = (function(): any
	for _, boost in Boosts.List do
		if boost.Key == KEY then
			return boost
		end
	end
	return nil
end)()

local state = {
	untilClock = 0, -- os.clock de fin du sommeil
	service = nil :: any,
	giveUp = nil :: ((any, string) -> ())?,
	stop = nil :: ((any) -> ())?,
	releaseFollow = nil :: ((any) -> ())?,
	startReturn = nil :: ((any, number) -> ())?,
}
-- [guard] = { at = os.clock de l'endormissement, gaits = { [nom] = vitesse de lecture } }
local frozen: { [any]: any } = setmetatable({}, { __mode = "k" }) :: any

local function positive(value: any): number
	return if type(value) == "number" and value == value and value > 0 and value < math.huge then value else 0
end

function Sleep.Bind(service: any, giveUp: (any, string) -> (), stop: (any) -> (), releaseFollow: (any) -> (), startReturn: (any, number) -> ())
	state.service = service
	state.giveUp = giveUp
	state.stop = stop
	state.releaseFollow = releaseFollow
	state.startReturn = startReturn
end

-- Relecture du 13/12 : GuardService.Start a lié ses fonctions (sinon un sommeil n'aurait qu'une partie de son effet :
-- MonetizationService refuse alors le reçu).
function Sleep.Bound(): boolean
	return state.giveUp ~= nil and state.stop ~= nil and state.releaseFollow ~= nil and state.startReturn ~= nil
end

function Sleep.Asleep(now: number?): boolean
	return (now or os.clock()) < state.untilClock
end

function Sleep.Start(): (boolean, string)
	local cfg = Sleep.Config
	if cfg == nil then
		return false, `Config/Boosts sans {KEY}`
	end
	local duration = positive(cfg.Duration)
	if duration <= 0 then
		return false, `{KEY}.Duration illisible`
	end
	local clock = os.clock()
	local again = clock < state.untilClock
	-- Un rachat pendant le sommeil remet la fin à `duration` s d'ici (pas de cumul) ; les vigiles déjà endormis le restent.
	state.untilClock = clock + duration
	if type(cfg.EndsAtAttribute) == "string" then
		Workspace:SetAttribute(cfg.EndsAtAttribute, Workspace:GetServerTimeNow() + (state.untilClock - clock)) -- même fin
	end
	return true, `vigiles et policiers endormis {duration} s{if again then ` (rachat : fin remise à {duration} s d'ici)` else ""}`
end

-- Policier : poursuite de StartDriverChase marquée Police (WitnessService) ; le conducteur du camion ne l'est pas.
local function isPolice(chase: any): boolean
	return type(chase) == "table" and chase.Police == true
end

function Sleep.Affects(guard: any): boolean
	local kind = guard.kind
	if kind == "Day" or kind == "Night" then
		return true
	end
	return kind == "Driver" and isPolice(guard.driver)
end

function Sleep.Blocks(guard: any?): boolean
	return Sleep.Asleep() and (guard == nil or Sleep.Affects(guard))
end

function Sleep.RefusesDriver(chase: any): boolean
	return Sleep.Asleep() and isPolice(chase)
end

-- Arrêt net : allures coupées (vitesse de lecture gardée dans `gaits` si donné, pour le réveil), élan à l'horizontale coupé.
local function halt(guard: any, gaits: { [string]: number }?)
	for _, name in GAITS do
		if guard.anims:IsPlaying(name) then
			if gaits then
				local track: any = guard.anims:GetTrack(name)
				local speed = if track ~= nil then track.Speed else nil
				gaits[name] = if type(speed) == "number" and speed > 0 then speed else 1
			end
			guard.anims:Stop(name)
		end
	end
	local root = guard.root
	local velocity = root.AssemblyLinearVelocity
	root.AssemblyLinearVelocity = Vector3.new(0, velocity.Y, 0);
	(state.stop :: (any) -> ())(guard)
end

-- L'endormissement : poursuite abandonnée, capture en cours finie (il rentrera, sans suivre l'objet ni repartir pour qui
-- le ramasse), arrêt net, inspection et repérage oubliés, allures coupées (gardées pour le réveil).
local function fallAsleep(guard: any, now: number)
	if PURSUIT[guard.state] then
		(state.giveUp :: (any, string) -> ())(guard, REASON)
	elseif guard.state == "Catch" then
		-- Relecture du 13/12 (règle de Cantin : au réveil il reprend sa ronde) : sans ça, la fin de Catch le relance sur
		-- celui qui a ramassé l'objet (retargetLinked) ou vers l'objet tombé (followAfterCatch).
		(state.releaseFollow :: (any) -> ())(guard)
		guard.thrown = nil;
		(state.startReturn :: (any, number) -> ())(guard, now)
	end
	local gaits = {}
	halt(guard, gaits)
	frozen[guard] = { at = now, gaits = gaits }
	local service = state.service
	for _, reset in { service._NoticeReset, service._InspectReset } do
		if type(reset) == "function" then
			local ok, err = pcall(reset, guard)
			if not ok then
				warn(`[Guard/Sleep] {guard.label} : {err}`)
			end
		end
	end
end

-- Le réveil : minuteurs décalés du temps dormi (rien n'est « en retard » ni « coincé »), chemin recalculé, allures relancées.
local function wakeUp(guard: any, rec: any, now: number)
	frozen[guard] = nil
	local paused = now - rec.at
	guard.stateEndsAt += paused
	guard.returnedAt += paused
	guard.progressAt += paused
	guard.nextScanAt += paused
	if guard.pauseUntil > 0 then
		guard.pauseUntil += paused
	end
	if guard.noPathSince > 0 then
		guard.noPathSince += paused
	end
	if guard.intruderUntil then
		guard.intruderUntil += paused
	end
	if guard.patrolStepAt then
		guard.patrolStepAt += paused
	end
	guard.progressPos = guard.root.Position
	guard.nextSteerAt = now
	guard.nextPathAt = now
	guard.waypoints = nil
	guard.pathGoal = nil
	guard.pathToken += 1
	if guard.state ~= "Fade" then
		for name, speed in rec.gaits do
			guard.anims:Play(name, nil, nil, speed)
		end
	end
end

function Sleep.Hold(guard: any, now: number): boolean
	if not Sleep.Bound() or not Sleep.Affects(guard) then
		return false
	end
	local rec = frozen[guard]
	if now < state.untilClock then
		if guard.state == "Fade" then
			return false -- il finit de s'effacer
		end
		if rec == nil then
			fallAsleep(guard, now)
		elseif PURSUIT[guard.state] then
			(state.giveUp :: (any, string) -> ())(guard, REASON) -- remis en poursuite par un autre chemin : abandonnée aussi
			halt(guard, nil) -- relecture du 13/12 : et arrêté net (pas de Walk sur place)
		end
		return true
	end
	if rec ~= nil then
		wakeUp(guard, rec, now)
	end
	return false
end

return Sleep
