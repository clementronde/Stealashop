--!strict
-- Guard/Readable (serveur, Cantin 07/12, après sa vidéo : « je veux pouvoir comprendre trois choses en jouant : il vient
-- de me voir, j'ai cassé sa ligne de vue mais il me cherche encore, puis il a abandonné la recherche ») : module d'aide
-- de GuardService (sous-dossier : le Loader ne le démarre pas). Interrupteur Features.GuardStateReadable (PROD) /
-- GuardStateReadableDev (DEV et TEST), lu à chaque contrôle et à chaque pas (Guard/Switch, Config/LiveFeatures.Hot) ;
-- valeurs : Config/Guards.Readable. Vigile de ronde de jour, braquage sous surveillance (GuardAlert et StoreStealth).
-- Rien ici ne décide de la détection, de la jauge ni des vitesses : ce module lit ce que GuardService._AlertTick vient
-- de décider et le dit, PAR JOUEUR, sur le vigile (attributs de Shared/WitnessGauge.SignAttributes, sans donnée
-- sensible : un mot et un compteur) :
--   Seen       ce joueur est vu à ce contrôle (dans le cône, un rayon libre) : sa jauge monte ;
--   Searching  il n'est plus vu, et le vigile s'occupe encore de lui : pendant Notice.LoseTime s après son dernier
--              contrôle vu (le vigile reste tourné vers lui), puis tant que dure l'inspection du dernier endroit vu
--              (Guard/Inspect, hors bruit de vitrine) ; sa jauge redescend selon la règle de Guard/DayAlert, inchangée ;
--              Cantin 07/12 soir (Features.GuardNoticeTrot2x) : aussi tant que le vigile le suit hors de sa lampe (zone de
--              suivi de Guard/Notice, puis Trot2xLoseTime s après l'avoir perdu) ;
--   GaveUp     le vigile reprend sa ronde (inspection finie ou pas lancée) : posé Readable.FadeTime s (fondu du « ? »
--              chez le joueur), puis retiré ; la jauge qui reste continue de descendre comme avant ;
--   Chase      le vigile de jour poursuit ce joueur (« ! », états Wait et Chase) ; les autres joueurs : rien.
-- Deux joueurs dans le même magasin ont chacun leur état : l'un vu (Seen), l'autre caché (Searching ou rien).
-- Son de détection : à chaque passage à Seen, le compteur GuardCue_<UserId> monte (le joueur joue le son chez lui,
-- WitnessController), sauf si le dernier son de CE vigile pour CE joueur a moins de Readable.SoundRearm s.
-- Lampe (Readable.AimLamp) : Aim tourne la direction du vigile de asin(écart ÷ distance) pour que l'axe de la lentille
-- (Attachment du faisceau, à droite du corps : Guard/Flashlight) passe par le joueur, et non à côté de lui.
-- Interrupteur coupé : aucun attribut ; coupé en route : tout ce que ce module a posé est retiré.
--
-- API :
--   Readable.On() -> boolean
--   Readable.Config() -> table?
--   Readable.Control(guard, gauge, seen, notice, inspection, now, log)   à chaque contrôle de ronde (après Guard/Notice
--       et Guard/Inspect) ; seen : { [Player]: boolean } vus à ce contrôle ; notice, inspection : leurs enregistrements
--       (nil sans) ; log : Guard/NoticeLog allumé, sinon nil
--   Readable.Away(guard, state, now, log)        hors ronde, à chaque pas : Chase pour le joueur poursuivi, rien sinon
--   Readable.Clear(model)                         tout retirer (alerte coupée, braquage sous surveillance coupé)
--   Readable.Has(model) -> boolean
--   Readable.SignOf(model, player) -> string?    l'état posé pour ce joueur (relevé [GuardNotice])
--   Readable.Aim(root, toward, aim) -> (Vector3, Vector3)   direction et point visés pour que la lentille vise `aim`
--   Readable.Counts(model, player) -> (number, number)       sons joués, sons retenus par le réarmement (bancs)

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Shared = (ReplicatedStorage :: any).Shared
local Guards = require(Shared.Config.Guards) :: any
local WitnessGauge = require(Shared.WitnessGauge) :: any
local Switch = require(script.Parent.Switch) :: any

local SWITCH = "GuardStateReadable"
local NOTICE_SWITCH = "GuardNoticeTrot" -- Guard/Notice : le vigile reste tourné vers le joueur perdu Notice.LoseTime s
local BEAM_NAME = "GuardFlashlightBeam" -- Guard/Flashlight.BeamName : l'Attachment du faisceau (la lentille)
local FADE_SLACK = 0.4 -- l'état GaveUp reste posé ce temps de plus que le fondu (réplication), puis il est retiré (s)

export type Sign = "Seen" | "Searching" | "GaveUp" | "Chase"

type Entry = {
	sign: Sign?,
	since: number, -- os.clock du dernier changement d'état
	lastSeen: number, -- os.clock du dernier contrôle vu
	held: boolean, -- une inspection a couru pendant qu'il était cherché : sa fin vaut « ronde reprise »
	cueAt: number, -- os.clock du dernier son de détection
	cues: number, -- sons joués (compteur publié)
	rearms: number, -- sons retenus par le réarmement
}
type Record = { entries: { [Player]: Entry } }

local Readable = {}

local records: { [Model]: Record } = setmetatable({}, { __mode = "k" }) :: any

local function cfg(): any
	return (Guards :: any).Readable
end

function Readable.On(): boolean
	return cfg() ~= nil and Switch.On(SWITCH)
end

function Readable.Config(): any
	return cfg()
end

function Readable.Has(model: Model): boolean
	return records[model] ~= nil
end

function Readable.SignOf(model: Model, player: Player): string?
	local rec = records[model]
	local entry = if rec then rec.entries[player] else nil
	return if entry then entry.sign else nil
end

function Readable.Counts(model: Model, player: Player): (number, number)
	local rec = records[model]
	local entry = if rec then rec.entries[player] else nil
	if entry == nil then
		return 0, 0
	end
	return entry.cues, entry.rearms
end

local function newEntry(): Entry
	return { sign = nil, since = 0, lastSeen = -math.huge, held = false, cueAt = -math.huge, cues = 0, rearms = 0 }
end

-- Remplissage de la jauge de ce joueur à l'instant t (enregistrement de Guard/DayAlert ; 0 sans jauge).
local function fillOf(gauge: any, player: Player, t: number): number
	local slope = if gauge ~= nil and gauge.players ~= nil then gauge.players[player] else nil
	if slope == nil then
		return 0
	end
	return WitnessGauge.valueAt(slope.fill, slope.rate, slope.at, t)
end

local function serverNow(): number
	local ok, value = pcall(function(): number
		return Workspace:GetServerTimeNow()
	end)
	return if ok and type(value) == "number" then value else os.clock()
end

-- Pose l'état de ce joueur sur le vigile (nil : retiré) et l'écrit dans le relevé [GuardNotice] s'il est allumé.
local function set(model: Model, label: string, player: Player, entry: Entry, sign: Sign?, now: number, log: any, detail: string)
	if entry.sign == sign then
		return
	end
	entry.sign = sign
	entry.since = now
	local signName = WitnessGauge.SignAttributes(player.UserId)
	model:SetAttribute(signName, sign)
	if log ~= nil and type(log.State) == "function" then
		pcall(log.State, player, label, sign or "-", detail)
	end
end

-- Son de détection : le compteur monte, sauf pendant le réarmement. Rend le texte pour le relevé.
local function cue(model: Model, player: Player, entry: Entry, now: number, log: any): string
	local c = cfg()
	local rearm: number = if type(c.SoundRearm) == "number" then c.SoundRearm else 0
	local since = now - entry.cueAt
	if since < rearm then
		entry.rearms += 1
		if log ~= nil and type(log.Cue) == "function" then
			pcall(log.Cue, player, false)
		end
		return string.format("son non rejoué (réarmement : encore %.1f s)", rearm - since)
	end
	entry.cueAt = now
	entry.cues += 1
	local _, cueName = WitnessGauge.SignAttributes(player.UserId)
	model:SetAttribute(cueName, entry.cues)
	if log ~= nil and type(log.Cue) == "function" then
		pcall(log.Cue, player, true)
	end
	return "son de détection joué"
end

-- Entrées sans état dont le réarmement du son est fini, ou dont le joueur est parti : oubliées (attributs retirés).
local function prune(model: Model, rec: Record, now: number)
	local c = cfg()
	local rearm: number = if c ~= nil and type(c.SoundRearm) == "number" then c.SoundRearm else 0
	for player, entry in rec.entries do
		if player.Parent == nil or (entry.sign == nil and now - entry.cueAt >= rearm) then
			local signName, cueName = WitnessGauge.SignAttributes(player.UserId)
			model:SetAttribute(signName, nil)
			model:SetAttribute(cueName, nil)
			rec.entries[player] = nil
		end
	end
	if next(rec.entries) == nil then
		records[model] = nil
	end
end

function Readable.Clear(model: Model)
	local rec = records[model]
	if rec == nil then
		return
	end
	records[model] = nil
	for player in rec.entries do
		local signName, cueName = WitnessGauge.SignAttributes(player.UserId)
		model:SetAttribute(signName, nil)
		model:SetAttribute(cueName, nil)
	end
end

function Readable.Control(guard: any, gauge: any, seen: { [Player]: boolean }, notice: any, inspection: any, now: number, log: any)
	local model: Model = guard.model
	local known = records[model]
	if not Readable.On() then
		if known then
			Readable.Clear(model)
		end
		return
	end
	if known == nil and next(seen) == nil then
		return -- personne de vu, rien de posé : rien à faire
	end
	local rec: Record = known or { entries = {} }
	records[model] = rec
	local c = cfg()
	local label: string = guard.label
	local t = serverNow()
	-- Inspection du dernier endroit vu en cours (pas le regard vers une vitrine cassée : un bruit n'est pas un joueur cherché).
	local inspecting = inspection ~= nil and inspection.phase ~= "Idle" and inspection.noise ~= true
	local noticeCfg = (Guards :: any).Notice
	local loseTime: number = if notice ~= nil and noticeCfg ~= nil and Switch.On(NOTICE_SWITCH) then noticeCfg.LoseTime else 0
	for player in seen do
		local entry = rec.entries[player]
		if entry == nil then
			entry = newEntry()
			rec.entries[player] = entry
		end
		entry.lastSeen = now
		entry.held = false
		if entry.sign ~= "Seen" then
			local sound = cue(model, player, entry, now, log)
			set(model, label, player, entry, "Seen", now, log, string.format("vu, sa jauge monte (%.2f) ; %s", fillOf(gauge, player, t), sound))
		end
	end
	local fade: number = (if type(c.FadeTime) == "number" then c.FadeTime else 0) + FADE_SLACK
	for player, entry in rec.entries do
		if seen[player] then
			continue
		end
		local sign = entry.sign
		if sign == "Seen" or sign == "Searching" then
			local wanted: Sign
			local why: string
			if inspecting then
				entry.held = true
				wanted, why = "Searching", "ligne de vue cassée : jauge %.2f qui redescend, il va voir le dernier endroit vu"
			elseif entry.held then
				entry.held = false
				wanted, why = "GaveUp", "recherche finie, il reprend sa ronde : le « ? » s'efface (jauge restante %.2f)"
			elseif notice ~= nil and notice.fast == true and notice.phase ~= "Idle" and notice.target == player then
				-- Cantin 07/12 soir (Features.GuardNoticeTrot2x, Guard/Notice) : hors de la lampe, le vigile suit encore ce joueur
				-- (zone de suivi, ou Trot2xLoseTime s après l'avoir perdu) : pas « ronde reprise » tant qu'il ne l'a pas lâché.
				wanted, why = "Searching", "hors de la lampe : jauge %.2f qui redescend, il le suit encore"
			elseif now - entry.lastSeen < loseTime then
				wanted, why = "Searching", "ligne de vue cassée : jauge %.2f qui redescend, il reste tourné vers le dernier endroit vu"
			else
				wanted, why = "GaveUp", "pas d'inspection, il reprend sa ronde : le « ? » s'efface (jauge restante %.2f)"
			end
			if wanted ~= sign then
				set(model, label, player, entry, wanted, now, log, string.format(why, fillOf(gauge, player, t)))
			end
		elseif sign == "Chase" then
			set(model, label, player, entry, nil, now, log, "poursuite finie, ronde reprise")
		elseif sign == "GaveUp" and now - entry.since >= fade then
			set(model, label, player, entry, nil, now, nil, "")
		end
	end
	prune(model, rec, now)
end

function Readable.Away(guard: any, state: string, now: number, log: any)
	local model: Model = guard.model
	local known = records[model]
	local chasing = state == "Wait" or state == "Chase"
	if known == nil and not chasing then
		return
	end
	if not Readable.On() then
		if known then
			Readable.Clear(model)
		end
		return
	end
	local target: Player? = if chasing then guard.target else nil
	if known == nil and not target then
		return
	end
	local rec: Record = known or { entries = {} }
	records[model] = rec
	local label: string = guard.label
	if target then
		local entry = rec.entries[target]
		if entry == nil then
			entry = newEntry()
			rec.entries[target] = entry
		end
		entry.held = false
		set(model, label, target, entry, "Chase", now, log, "« ! » : il le poursuit")
	end
	for player, entry in rec.entries do
		if player ~= target and entry.sign ~= nil then
			entry.held = false
			set(model, label, player, entry, nil, now, log, if chasing then "le vigile part en poursuite d'un autre joueur" else "hors ronde (capture, retour…)")
		end
	end
	prune(model, rec, now)
end

-- La lentille est à `side` studs à droite du centre du vigile et son faisceau part droit devant lui : pour que son axe
-- passe par la cible à `distance` studs, le corps se tourne de asin(side ÷ distance) vers la gauche (lentille à droite).
-- Même longueur rendue (les distances du trot ne changent pas) ; cible trop près, ou pas de lampe en main : inchangé.
function Readable.Aim(root: BasePart, toward: Vector3, aim: Vector3): (Vector3, Vector3)
	local c = cfg()
	if c == nil or c.AimLamp ~= true or not Readable.On() then
		return toward, aim
	end
	local beam = root:FindFirstChild(BEAM_NAME)
	if beam == nil or not beam:IsA("Attachment") then
		return toward, aim
	end
	local side = beam.Position.X
	local flat = Vector3.new(toward.X, 0, toward.Z)
	local distance = flat.Magnitude
	if math.abs(side) < 1e-3 or distance <= math.abs(side) + 1e-3 then
		return toward, aim
	end
	-- Cap à plat : 0 vers −Z, positif vers la gauche (CFrame.Angles(0, cap, 0).LookVector = (−sin cap, 0, −cos cap)).
	local yaw = math.atan2(-flat.X, -flat.Z) + math.asin(side / distance)
	local turned = Vector3.new(-math.sin(yaw), 0, -math.cos(yaw)) * distance
	local position = root.Position
	return turned, Vector3.new(position.X + turned.X, aim.Y, position.Z + turned.Z)
end

Players.PlayerRemoving:Connect(function(player: Player)
	for model, rec in records do
		local entry = rec.entries[player]
		if entry ~= nil then
			rec.entries[player] = nil
			local signName, cueName = WitnessGauge.SignAttributes(player.UserId)
			pcall(function()
				model:SetAttribute(signName, nil)
				model:SetAttribute(cueName, nil)
			end)
		end
	end
end)

return Readable
