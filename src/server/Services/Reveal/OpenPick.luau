--!strict
-- Reveal/OpenPick (L-604, suite ; serveur ; Features.LockpickOnOpen / LockpickOnOpenDev ; décision de Clément du 07/12 :
-- « Lock pick, ce sont lors de l'ouverture du colis pour avoir plus de chance lors de l'ouverture, pas après avoir
-- l'item » ; valeurs de Cantin du 07/12, Config/Lockpick.OnOpen) : la série de tests de précision jouée pendant
-- l'ouverture d'un colis de rayon de magasin PNJ, AVANT le tirage de l'objet. Module d'aide (sous-dossier : le Loader ne
-- le démarre pas) : StoreHeistService (StoreHeistService.Pick) appelle Init, lance une série par ouverture, appelle Step
-- à chaque tick et tire l'objet à la fin.
-- Règle pure : Shared/Lockpick (New, Press, Expired avec OpenSettings ; OpenBonus, OpenText). Client : LockpickController
-- (la roue de L-604, les mêmes remotes : LockpickRound vers le seul ouvreur, LockpickPress en retour).
--
-- Le serveur décide de tout :
--   - Start(player, callbacks) : une série par joueur. Il tire chaque test ici (départ de l'aiguille, vitesse du rang du
--     test, zone posée devant elle) et l'envoie : LockpickRound("Step", …).
--   - LockpickPress(step, pressTime) : seul l'appui du test en cours compte (un autre, ou un 2e, est ignoré) ; l'heure
--     annoncée est bornée à [réception − MaxLag, réception] et jamais avant le début du test (Shared/Lockpick.Press).
--     Dans la zone : une réussite de plus (callbacks.Hit), test suivant plus dur ("Step", message = bonus gagné), ou
--     série finie au dernier ("Picked"). Hors de la zone, ou aucun appui avant la limite du test (Step, vu à chaque
--     tick) : la série s'arrête ("Fail"), les réussites restent.
--   - Fin de la série : callbacks.Done(réussites, raison), une seule fois. Stop(player) l'arrête sans rappel (joueur
--     parti ou mort, colis retiré) et rend ses réussites.
-- L-935 point 1 (Clément 16/12 ; Features.UnboxV22Fixes, Config/Lockpick.OnOpen.V22Fixes.KeepGoing) : un test raté ou
-- trop lent avant le dernier ne finit plus la série : LockpickRound("Retry", test suivant…, « Missed! » ou « Too slow! »),
-- sans gain ; la série finit après le dernier test (Done avec les réussites gagnées). Coupé : comme avant.
-- Rien de sensible ne vient du client : il n'envoie que le rang du test et l'heure de son appui ; le bonus de luck est
-- compté ici et ajouté par StoreHeistService.
--
-- API (sans yield) :
--   OpenPick.On() -> boolean                          l'interrupteur, lu maintenant (Shared/LiveFeatures)
--   OpenPick.Init()                                   branche LockpickPress (une fois)
--   OpenPick.Start(player, callbacks) -> boolean      false : une série court déjà pour lui
--   OpenPick.Stop(player, message?) -> number?        arrête sa série sans rappel ; ses réussites, nil sans série
--   OpenPick.Hits(player) -> number?                  réussites de sa série en cours
--   OpenPick.Step()                                   tests restés sans appui au-delà de leur limite : "Fail", Done
--   OpenPick.GetSession(player) -> Session?           bancs : le test en cours
--
-- L-941 (Cantin 16/12, lot L ; Features.LockpickSkill / LockpickSkillDev, lu au chargement par Config/SkillTree) : le
-- crochetage se débloque et s'améliore dans l'arbre (tuile Box Luck). Le niveau est lu ICI, côté serveur, dans l'attribut
-- Skill_BoxLuck du Player (écrit par SkillTreeService seul ; jamais envoyé par le client), borné à Coded et MaxLevel :
--   OpenPick.Windows(player) -> ({ number }?, boolean)   largeurs des zones de sa série (Shared/Lockpick.SkillWindows) et
--                                                     s'il a droit au crochetage ; coupé : (nil, true), les réglages d'avant
--   OpenPick.Allowed(player) -> boolean               false au niveau 0 (interrupteur allumé) : aucune série
-- Start prend les largeurs du niveau au lancement de la série (gardées pour toute la série). Coupé : comme avant.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage.Shared
local Config = require(Shared.Config.Lockpick)
local Lockpick = require(Shared.Lockpick)
local LiveFeatures = require(Shared.LiveFeatures)
local Net = require(Shared.Net.Net)

-- L-941 : Config/SkillTree (LockpickSkill, BoxLuck, AttributePrefix) ; absent (faux arbre d'un banc) : interrupteur coupé.
local SkillTree: any = (function(): any
	local found, module = pcall(function(): any
		return Shared.Config:FindFirstChild("SkillTree")
	end)
	if not found or module == nil then
		return nil
	end
	local ok, result = pcall(require, module :: any)
	return if ok and type(result) == "table" then result else nil
end)()

type Session = Lockpick.Session

export type Callbacks = {
	Hit: ((hits: number) -> ())?, -- à chaque test réussi, le dernier compris (avant Done)
	Done: (hits: number, reason: string) -> (), -- "Picked" (tous réussis), "Miss" (raté) ou "Late" (trop lent)
	-- L-912 : zone d'affichage du colis (Shared/ZoneLuckScale) : les textes de la roue disent le gain à l'échelle de la
	-- zone (« +1.5M LUCK », Shared/Lockpick.OpenText) ; nil : le gain sur la vraie luck (« +1.5 LUCK »).
	Zone: number?,
}

type Run = {
	session: Session,
	hits: number,
	callbacks: Callbacks,
	settings: any?, -- L-941 : réglages de la série aux largeurs du niveau (nil : Lockpick.OpenSettings(), comme avant)
}

local FEATURE = "LockpickOnOpen"

local runs: { [Player]: Run } = {}
local random = Random.new()
local connected = false

local OpenPick = {}

local function now(): number
	return Workspace:GetServerTimeNow()
end

local function rng(): number
	return random:NextNumber()
end

function OpenPick.On(): boolean
	local ok, value = pcall(LiveFeatures.On, FEATURE)
	return ok and value == true
end

local function send(player: Player, kind: string, session: Session, message: string)
	local ok, err = pcall(function()
		Net.Server.LockpickRound:Fire(
			player,
			kind,
			session.Step,
			session.Steps,
			math.max(session.Origin, 0),
			session.Turn,
			session.Center,
			session.Half,
			math.max(session.Deadline, 0),
			message
		)
	end)
	if not ok then
		warn(`[OpenPick] LockpickRound({player.Name}, {kind}) : {err}`)
	end
end

-- Texte d'un test raté ou trop lent, avec ce qui est gardé (« Missed! +3 LUCK kept. »).
local function failText(base: string, hits: number, zone: number?): string
	local kept = Lockpick.OpenText(hits, nil, zone)
	if kept == "" then
		return base
	end
	return base .. string.format(Config.OnOpen.Texts.Kept, kept)
end

-- Fin de la série, une seule fois : dernier message à la roue, puis le rappel (le tirage de l'objet).
local function finish(player: Player, run: Run, kind: string, message: string, reason: string)
	if runs[player] ~= run then
		return
	end
	runs[player] = nil
	send(player, kind, run.session, message)
	run.callbacks.Done(run.hits, reason)
end

-- Cantin 18/12 (mesure LockpickSeries, StoreHeistService.Pick.Measure) : dernier appareil annoncé par le client avec un
-- appui (3e argument facultatif de LockpickPress, entier de 1 à 3 borné par Net/Definitions). Sert à la mesure seulement.
local DEVICES = { "Touch", "KeyboardMouse", "Gamepad" }
local devices: { [Player]: string } = setmetatable({}, { __mode = "k" }) :: any

function OpenPick.Device(player: Player): string
	return devices[player] or "Unknown"
end

local function onPress(player: Player, step: number, pressTime: number, device: number?)
	local run = runs[player]
	if run == nil then
		return
	end
	if device ~= nil and DEVICES[device] ~= nil then
		devices[player] = DEVICES[device]
	end
	local verdict = Lockpick.Press(run.session, step, pressTime, now(), rng, run.settings or Lockpick.OpenSettings())
	if verdict == "Hit" or verdict == "Picked" then
		run.hits += 1
		local hit = run.callbacks.Hit
		if hit then
			hit(run.hits)
		end
		if runs[player] ~= run then
			return -- arrêtée pendant le rappel
		end
		local zone = run.callbacks.Zone
		if verdict == "Picked" then
			finish(player, run, "Picked", Lockpick.OpenText(run.hits, nil, zone), "Picked")
		else
			send(player, "Step", run.session, Lockpick.OpenText(run.hits, nil, zone))
		end
	elseif verdict == "Miss" then
		finish(player, run, "Fail", failText(Config.OnOpen.Texts.Miss, run.hits, run.callbacks.Zone), "Miss")
	elseif verdict == "Late" then
		finish(player, run, "Fail", failText(Config.OnOpen.Texts.Late, run.hits, run.callbacks.Zone), "Late")
	elseif verdict == "Missed" or verdict == "Slow" then
		-- L-935 : test perdu, la série continue (le test suivant est déjà posé par Shared/Lockpick.Press).
		send(player, "Retry", run.session, if verdict == "Missed" then Config.OnOpen.Texts.Miss else Config.OnOpen.Texts.Late)
	end
	-- "Stale" et "Closed" : appui en trop, ignoré.
end

-- L-941 : niveau de la tuile Box Luck lu côté serveur (attribut Skill_BoxLuck, posé par SkillTreeService), borné.
function OpenPick.Windows(player: Player): ({ number }?, boolean)
	if SkillTree == nil or SkillTree.LockpickSkill ~= true then
		return nil, true
	end
	local skill = SkillTree.ById.BoxLuck
	if skill == nil then
		return nil, false
	end
	local ok, level = pcall(function(): any
		return player:GetAttribute(SkillTree.AttributePrefix .. skill.Id)
	end)
	if not ok or type(level) ~= "number" or level ~= level then
		return nil, false
	end
	local windows = Lockpick.SkillWindows(math.min(level, skill.Coded, skill.MaxLevel))
	return windows, windows ~= nil
end

function OpenPick.Allowed(player: Player): boolean
	local _, allowed = OpenPick.Windows(player)
	return allowed
end

function OpenPick.Start(player: Player, callbacks: Callbacks): boolean
	if runs[player] ~= nil then
		return false
	end
	local windows = OpenPick.Windows(player)
	local settings = if windows then Lockpick.OpenSettings(nil, nil, windows) else nil
	local session = Lockpick.New(now(), rng, settings or Lockpick.OpenSettings())
	runs[player] = { session = session, hits = 0, callbacks = callbacks, settings = settings }
	send(player, "Step", session, "")
	return true
end

function OpenPick.Stop(player: Player, message: string?): number?
	local run = runs[player]
	if run == nil then
		return nil
	end
	runs[player] = nil
	send(player, "Fail", run.session, message or "")
	return run.hits
end

function OpenPick.Hits(player: Player): number?
	local run = runs[player]
	return if run then run.hits else nil
end

function OpenPick.GetSession(player: Player): Session?
	local run = runs[player]
	return if run then run.session else nil
end

function OpenPick.Step()
	if next(runs) == nil then
		return
	end
	local t = now()
	local common = Lockpick.OpenSettings()
	for player, run in table.clone(runs) do
		local settings = run.settings or common -- L-941 : la série aux largeurs du niveau
		if runs[player] == run and Lockpick.Expired(run.session, t, settings) then
			if settings.KeepGoing == true and Lockpick.Skip(run.session, t, rng, settings) then
				send(player, "Retry", run.session, Config.OnOpen.Texts.Late) -- L-935 : trop lent, test suivant
			else
				finish(player, run, "Fail", failText(Config.OnOpen.Texts.Late, run.hits, run.callbacks.Zone), "Late")
			end
		end
	end
end

function OpenPick.Init()
	if connected then
		return
	end
	connected = true
	Net.Server.LockpickPress:Connect(onPress)
end

return OpenPick
