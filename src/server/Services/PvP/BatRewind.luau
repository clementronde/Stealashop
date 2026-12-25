--!strict
-- PvP/BatRewind (Cantin 21/12, « coups de batte entre joueurs imprécis ») : le coup jugé comme le frappeur l'a vu, sous
-- Features.BatServerRewind / BatServerRewindDev (lu à chaque appel : Config/LiveFeatures.Hot). Module d'aide de BatService,
-- dans un sous-dossier de Services : le Loader ne le charge pas. Absent (faux arbre d'un banc) ou coupé : la batte d'avant.
--
-- Cause de l'imprécision : quand le coup arrive, le serveur tient deux copies en retard. Le frappeur est là où il était
-- Bat.Rewind.UpSeconds plus tôt (tampon de la physique), et sa cible est déjà plus loin que l'image qu'il a frappée
-- (aller-retour du réseau + Bat.Rewind.ViewSeconds d'affichage). À 60 studs/s et 100 ms de ping, deux joueurs vus à 5 studs
-- l'un de l'autre sont à 31 studs sur le serveur : hors de portée, même avec la marge de BatReachV2 (6 studs au plus).
--
-- Ici, tout vient du serveur : la place de chaque joueur est relevée à chaque Heartbeat, la cible est jugée là où elle était
-- à l'instant que le frappeur voyait (retour en arrière borné par MaxSeconds, ping mesuré par Roblox), et le frappeur là où
-- il en était, d'après le chemin que le serveur l'a vu faire (jamais la vitesse que son client déclare ; au plus sa WalkSpeed,
-- jamais à travers un mur). Le client n'envoie rien de plus : SwingBat reste sans argument. Une téléportation (saut trop
-- long pour sa WalkSpeed) vide le relevé : on ne frappe pas quelqu'un là d'où il a été téléporté.
-- Les règles (zone safe, bouclier, boutique, objet porté…) restent jugées par BatService sur la place présente.
--
-- 25/12 (Features.BatSeenHit / …Dev, Bat.SeenHit) : les deux tampons ne sont connus qu'à 0,1 s près, soit 14 studs à 140 studs/s,
-- et un frappeur qui vient de tourner n'est pas là où son chemin le menait : un coup vu sur deux restait refusé à cette vitesse.
-- Allumé, l'image de la cible est cherchée un peu plus largement, et BatService garde un coup refusé le temps que la vraie place
-- du frappeur à son clic arrive au serveur (Later), au lieu de la deviner. Les deux places comparées sont donc toujours réelles.
--
-- API (serveur, sans yield) :
--   BatRewind.On() -> boolean
--   BatRewind.Wide() -> boolean               BatSeenHit allumé
--   BatRewind.Record(now)                     relève tous les joueurs (Heartbeat ; ne fait rien si coupé)
--   BatRewind.ViewOf(hitter, root, now, params) -> View       la scène vue par le frappeur
--   BatRewind.Later(view, root, waited) -> View   la même image de la cible, le frappeur là où le serveur le reçoit `waited` s après
--   BatRewind.Seen(view, target, root, minDot, now) -> (Vector3?, string)     place de la cible où le coup touche, ou le refus
--   BatRewind.Clear(view, at, params, pass?) -> boolean  rien entre le frappeur et cette place (droit, ou « en L », CatchReach) ;
--       `pass` (L-1044) : pièces que la ligne traverse (CatchReach.Pass)
--   BatRewind.Forget(player)

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage.Shared
local Bat = require(Shared.Config.Bat)
local CatchReach = require(Shared.CatchReach)
local Features = require(Shared.Config.Features)
local ProductIds = require(Shared.Config.ProductIds)

export type View = {
	From: Vector3, -- place du frappeur au moment du coup
	Look: Vector3, -- son regard, à plat
	At: number, -- instant (os.clock) de l'image qu'il voyait
	Slip: number, -- studs déjà pris sur Bat.SeenHit.MaxStuds (Later)
	Missed: boolean, -- posé par Seen : un joueur a été refusé pour sa place sur cette scène
}

-- Relevé d'un joueur : anneau de SIZE places. Avec BatSeenHit, une par Heartbeat et aucune de plus, quel que soit le nombre de coups
-- jugés : 0,9 s à 60 Hz, pour 0,82 s à relire au plus (0,4 s de retour, 0,34 s d'attente d'un coup gardé, ViewSlack).
type Track = {
	Root: BasePart,
	Times: { number },
	Places: { Vector3 },
	Last: number, -- indice de la plus récente
	Count: number,
	MovedAt: number, -- dernière place différente de la précédente
}

local SIZE = 54
-- Instants essayés autour de l'image estimée, en parts de Bat.Rewind.WindowSeconds (ou SeenHit.ViewSlack), le plus probable d'abord.
local OFFSETS = { 0, -0.5, 0.5, -1, 1 }
local TINY = 1e-3

local tracks: { [Player]: Track } = {}

local BatRewind = {}

function BatRewind.On(): boolean
	return Features.BatServerRewind == true or (Features.BatServerRewindDev == true and ProductIds.IsDev == true)
end

function BatRewind.Wide(): boolean
	return Features.BatSeenHit == true or (Features.BatSeenHitDev == true and ProductIds.IsDev == true)
end

local function flat(v: Vector3): Vector3
	return Vector3.new(v.X, 0, v.Z)
end

local function walkSpeedOf(root: BasePart): number
	local character = root.Parent
	local humanoid = if character then character:FindFirstChildOfClass("Humanoid") else nil
	return if humanoid then humanoid.WalkSpeed else 0
end

-- `keep` false : la place présente n'est pas ajoutée au relevé (sauf s'il commence), elle dit seulement s'il a été téléporté.
local function record(player: Player, root: BasePart, now: number, keep: boolean): Track
	local place = root.Position
	local track = tracks[player]
	if track ~= nil and track.Root == root then
		local moved = flat(place - track.Places[track.Last]).Magnitude
		if moved > Bat.Rewind.JumpStuds + 1.5 * walkSpeedOf(root) * math.min(now - track.MovedAt, Bat.Rewind.StallSeconds) then
			track = nil :: any -- téléporté
		elseif not keep then
			return track
		elseif moved > TINY then
			track.MovedAt = now
		end
	else
		track = nil :: any
	end
	if track == nil then
		track = { Root = root, Times = {}, Places = {}, Last = 0, Count = 0, MovedAt = now }
		tracks[player] = track
	end
	if track.Count == 0 or now > track.Times[track.Last] then
		track.Last = track.Last % SIZE + 1
		track.Count = math.min(track.Count + 1, SIZE)
	end
	track.Times[track.Last] = now
	track.Places[track.Last] = place
	return track
end

-- Place relevée à l'instant `at` (entre deux relevés : entre les deux places) ; plus vieux que le relevé : la plus ancienne, et false.
local function placeAt(track: Track, at: number): (Vector3, boolean)
	local index = track.Last
	local newer = index
	for _ = 1, track.Count do
		local t = track.Times[index]
		if t <= at then
			if index == newer then
				return track.Places[index], true
			end
			local span = track.Times[newer] - t
			return track.Places[index]:Lerp(track.Places[newer], (at - t) / span), true
		end
		newer = index
		index = (index - 2) % SIZE + 1
	end
	return track.Places[newer], false
end

function BatRewind.Record(now: number)
	if not BatRewind.On() then
		if next(tracks) ~= nil then
			table.clear(tracks)
		end
		return
	end
	for _, player in Players:GetPlayers() do
		local character = player.Character
		local root = if character then character:FindFirstChild("HumanoidRootPart") else nil
		if root and root:IsA("BasePart") then
			record(player, root, now, true)
		else
			tracks[player] = nil
		end
	end
end

function BatRewind.Forget(player: Player)
	tracks[player] = nil
end

function BatRewind.ViewOf(hitter: Player, root: BasePart, now: number, params: RaycastParams): View
	local rules = Bat.Rewind
	local track = record(hitter, root, now, not BatRewind.Wide())
	local from = root.Position
	-- Son allure, d'après le chemin relevé sur PaceSeconds.
	local oldest = track.Times[if track.Count < SIZE then 1 else track.Last % SIZE + 1]
	local span = math.min(now - oldest, rules.PaceSeconds)
	if span > TINY then
		local pace = flat(from - placeAt(track, now - span)) / span
		local speed = math.min(pace.Magnitude, walkSpeedOf(root))
		if speed > 1 then
			local lead = pace.Unit * (speed * rules.UpSeconds)
			local wall = Workspace:Raycast(from, lead, params)
			if wall then
				lead = lead.Unit * math.max(flat(wall.Position - from).Magnitude - 1, 0)
			end
			from += lead
		end
	end
	local ok, ping = pcall(function(): number
		return hitter:GetNetworkPing()
	end)
	local network = if ok and type(ping) == "number" and ping > 0 then ping else 0
	return {
		From = from,
		Look = flat(root.CFrame.LookVector),
		At = now - math.min(network + rules.ViewSeconds, rules.MaxSeconds),
		Slip = 0,
		Missed = false,
	}
end

function BatRewind.Later(view: View, root: BasePart, waited: number): View
	local slip = walkSpeedOf(root) * math.abs(waited - Bat.Rewind.UpSeconds)
	return { From = root.Position, Look = flat(root.CFrame.LookVector), At = view.At, Slip = slip, Missed = false }
end

function BatRewind.Seen(view: View, target: Player, root: BasePart, minDot: number, now: number): (Vector3?, string)
	local wide = BatRewind.Wide()
	local track = record(target, root, now, not wide)
	local reason = ""
	local window = if wide then Bat.SeenHit.ViewSlack else Bat.Rewind.WindowSeconds
	local center, known = placeAt(track, view.At)
	if wide and not known then
		return nil, "aucun relevé à cet instant" -- arrivé ou téléporté depuis : jamais jugé sur une place qu'il n'avait pas
	end
	for index, offset in OFFSETS do
		local place, covered = placeAt(track, view.At + offset * window)
		local away = flat(place - view.From)
		local refusal: string? = nil
		if wide and (not covered or (place - center).Magnitude + view.Slip > Bat.SeenHit.MaxStuds) then
			refusal = "trop d'écart avec l'image estimée"
		elseif not CatchReach.InRange(view.From, place, Bat.Range) then
			refusal = `trop loin, vu à {math.round(away.Magnitude * 10) / 10} studs`
		elseif away.Magnitude >= Bat.PointBlankRange and view.Look.Magnitude > TINY and away.Unit:Dot(view.Look.Unit) < minDot then
			refusal = "pas devant le frappeur"
		end
		if refusal == nil then
			return place, ""
		elseif index == 1 then
			reason = refusal
		end
	end
	view.Missed = true
	return nil, reason
end

local function free(from: Vector3, to: Vector3, params: RaycastParams, pass: CatchReach.Pass?): boolean
	if pass ~= nil then
		return CatchReach.Clear(from, to, params, pass)
	end
	local ray = to - from
	return ray.Magnitude < TINY or Workspace:Raycast(from, ray, params) == nil
end

function BatRewind.Clear(view: View, at: Vector3, params: RaycastParams, pass: CatchReach.Pass?): boolean
	if free(view.From, at, params, pass) then
		return true
	end
	local corner = Vector3.new(view.From.X, at.Y, view.From.Z)
	return free(view.From, corner, params, pass) and free(corner, at, params, pass)
end

return BatRewind
