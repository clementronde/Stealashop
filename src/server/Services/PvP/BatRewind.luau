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
-- 25/12 (Features.BatSeenHit / …Dev, Bat.SeenHit) : les deux tampons ne sont connus qu'à ± 0,1 s, soit ± 14 studs à 140 studs/s :
-- 4 coups vus sur 10 étaient encore refusés à cette vitesse. Allumé, si l'image estimée ne touche pas, les instants voisins sont
-- essayés, le plus probable d'abord : le frappeur plus ou moins avancé sur son chemin (jamais à travers un mur), la cible à
-- une autre place où le serveur l'a vraiment vue. L'écart total est plafonné en studs, nul entre deux joueurs arrêtés. Un frappeur
-- qui vient de tourner ou de faire demi-tour n'est pas là où son chemin le menait : BatService garde alors le coup, le temps que
-- sa vraie place arrive (Later).
--
-- API (serveur, sans yield) :
--   BatRewind.On() -> boolean
--   BatRewind.Wide() -> boolean               BatSeenHit allumé
--   BatRewind.Record(now)                     relève tous les joueurs (Heartbeat ; ne fait rien si coupé)
--   BatRewind.ViewOf(hitter, root, now, params) -> View       la scène vue par le frappeur
--   BatRewind.Later(view, root, waited) -> View   la même image, le frappeur à la place reçue `waited` s après (coup gardé, BatSeenHit)
--   BatRewind.Seen(view, target, root, minDot, now) -> (Vector3?, string, View, number)     place de la cible où le coup touche, ou
--       le refus ; la scène retenue ; le doute (0 : l'image estimée ; plus : un instant ou un angle moins probable)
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
	Place: Vector3, -- le frappeur, tel que le serveur l'a reçu
	Pace: Vector3, -- son allure (studs/s, à plat)
	Far: number, -- studs qu'il a pu faire depuis Place avant un mur
	Slip: number, -- studs déjà pris sur Bat.SeenHit.MaxStuds (coup gardé : reçu plus tôt ou plus tard que prévu)
}

-- Relevé d'un joueur : anneau de SIZE places (0,8 s à 60 Hz ; un coup gardé regarde 0,84 s en arrière au plus).
type Track = {
	Root: BasePart,
	Times: { number },
	Places: { Vector3 },
	Last: number, -- indice de la plus récente
	Count: number,
	MovedAt: number, -- dernière place différente de la précédente
}

local SIZE = 60
-- Instants essayés autour de l'image estimée, en parts de Bat.Rewind.WindowSeconds, le plus probable d'abord.
local OFFSETS = { 0, -0.5, 0.5, -1, 1 }
local TINY = 1e-3
-- BatSeenHit : écarts essayés (X : part de UpSlack ; Y : part de ViewSlack ; Z : le doute), le moins de doute d'abord.
local TRIES: { Vector3 } = {}
for doubt = 0, 4 do
	for _, up in OFFSETS do
		for _, view in OFFSETS do
			if (math.abs(up) + math.abs(view)) * 2 == doubt then
				table.insert(TRIES, Vector3.new(up, view, doubt / 2))
			end
		end
	end
end
local WIDE_DOUBT = 3 -- doute ajouté hors du cône normal : plus que tous les écarts de temps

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

local function record(player: Player, root: BasePart, now: number): Track
	local place = root.Position
	local track = tracks[player]
	if track ~= nil and track.Root == root then
		local moved = flat(place - track.Places[track.Last]).Magnitude
		if moved > Bat.Rewind.JumpStuds + 1.5 * walkSpeedOf(root) * math.min(now - track.MovedAt, Bat.Rewind.StallSeconds) then
			track = nil :: any -- téléporté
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

-- Place relevée à l'instant `at` (entre deux relevés : entre les deux places) ; plus vieux que le relevé : la plus ancienne.
local function placeAt(track: Track, at: number): Vector3
	local index = track.Last
	local newer = index
	for _ = 1, track.Count do
		local t = track.Times[index]
		if t <= at then
			if index == newer then
				return track.Places[index]
			end
			local span = track.Times[newer] - t
			return track.Places[index]:Lerp(track.Places[newer], (at - t) / span)
		end
		newer = index
		index = (index - 2) % SIZE + 1
	end
	return track.Places[newer]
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
			record(player, root, now)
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
	local track = record(hitter, root, now)
	local from = root.Position
	-- Son allure, d'après le chemin relevé sur PaceSeconds.
	local oldest = track.Times[if track.Count < SIZE then 1 else track.Last % SIZE + 1]
	local span = math.min(now - oldest, rules.PaceSeconds)
	local velocity, far = Vector3.zero, 0
	if span > TINY then
		local pace = flat(from - placeAt(track, now - span)) / span
		local speed = math.min(pace.Magnitude, walkSpeedOf(root))
		if speed > 1 then
			velocity = pace.Unit * speed
			far = speed * (rules.UpSeconds + if BatRewind.Wide() then Bat.SeenHit.UpSlack else 0)
			local wall = Workspace:Raycast(from, pace.Unit * far, params)
			if wall then
				far = math.max(flat(wall.Position - from).Magnitude - 1, 0)
			end
			from += pace.Unit * math.min(speed * rules.UpSeconds, far)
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
		Place = root.Position,
		Pace = velocity,
		Far = far,
		Slip = 0,
	}
end

function BatRewind.Later(view: View, root: BasePart, waited: number): View
	return {
		From = root.Position,
		Look = flat(root.CFrame.LookVector),
		At = view.At,
		Place = root.Position,
		Pace = Vector3.zero,
		Far = 0,
		Slip = walkSpeedOf(root) * math.abs(waited - Bat.Rewind.UpSeconds),
	}
end

-- BatSeenHit : le premier des écarts de TRIES où le coup touche, dans le cône `minDot`, sinon dans celui de LookHalfAngle.
local function nearby(view: View, track: Track, minDot: number): (Vector3?, View, number)
	local rules = Bat.SeenHit
	local speed = view.Pace.Magnitude
	local center = placeAt(track, view.At)
	for pass, dot in { minDot, math.cos(math.rad(rules.LookHalfAngle)) } do
		for _, try in TRIES do
			local from = view.From
			if speed > TINY then
				from = view.Place + view.Pace.Unit * math.min(speed * (Bat.Rewind.UpSeconds + try.X * rules.UpSlack), view.Far)
			end
			local place = placeAt(track, view.At + try.Y * rules.ViewSlack)
			local away = flat(place - from)
			if
				view.Slip + (from - view.From).Magnitude + (place - center).Magnitude <= rules.MaxStuds
				and CatchReach.InRange(from, place, Bat.Range)
				and (away.Magnitude < Bat.PointBlankRange or view.Look.Magnitude <= TINY or away.Unit:Dot(view.Look.Unit) >= dot)
			then
				local used = table.clone(view)
				used.From = from
				return place, used, try.Z + (pass - 1) * WIDE_DOUBT
			end
		end
	end
	return nil, view, 0
end

function BatRewind.Seen(view: View, target: Player, root: BasePart, minDot: number, now: number): (Vector3?, string, View, number)
	local track = record(target, root, now)
	if BatRewind.Wide() then
		local place, used, doubt = nearby(view, track, minDot)
		if place ~= nil then
			return place, "", used, doubt
		end
	end
	local reason = ""
	for index, offset in OFFSETS do
		local place = placeAt(track, view.At + offset * Bat.Rewind.WindowSeconds)
		local away = flat(place - view.From)
		local refusal: string? = nil
		if not CatchReach.InRange(view.From, place, Bat.Range) then
			refusal = `trop loin, vu à {math.round(away.Magnitude * 10) / 10} studs`
		elseif away.Magnitude >= Bat.PointBlankRange and view.Look.Magnitude > TINY and away.Unit:Dot(view.Look.Unit) < minDot then
			refusal = "pas devant le frappeur"
		end
		if refusal == nil then
			return place, "", view, 0
		elseif index == 1 then
			reason = refusal
		end
	end
	return nil, reason, view, 0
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
