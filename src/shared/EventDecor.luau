--!strict
-- EventDecor (L-1023, Clément 24/12 : disco v7, volcan v5 ; accord de Cantin) : le décor de DISCO et de METEOR SHOWER sur la map.
-- Ici : les noms convenus, ce que le serveur publie, et les calculs de mouvement, repris tels quels de ses scripts
-- (tools/clement/evt_disco_lab_2026-12-24.luau et evt_volcan_lab_2026-12-24.luau ; règles : docs/claude/notes/
-- 2026-12-24_evenements_disco_volcan.md). Aucune valeur artistique n'est réglée ici : toute retouche repart chez Clément.
-- Lu par EventActionsService (serveur), EventDecorController, EventDecor/DiscoScene, EventDecor/VolcanoScene et
-- EventThemeController (client). Réglages de jeu (V0) : Config/EventActions.Decor.
--
-- Modèles de Clément, sans script, dans ReplicatedStorage/Assets/FX/Evenements (absents : rien de ce fichier ne joue) :
--   ENV_Event_DiscoBall (Coque_D, Coque_G, Calotte, Ceinture × 2 tournent ; attributs Charniere_D, Charniere_G : Vector3 dans le
--   repère du pivot, Ouverture : degrés), SKY_Event_Disco, ENV_Event_Volcano (attribut Place : CFrame ; FX_FumeeVolcan_Panache
--   et FX_FumeeVolcan_Base livrées éteintes), ENV_Event_Meteor (chaque éclat : attributs fendu, pret, eclats, CFrame dans le
--   repère du pivot), SKY_Event_Volcano, Pieces (3 gouttes), Matieres ; images des Beams : attributs Tex_… du dossier.
--
-- Publié par le serveur dans ReplicatedStorage/EventScene (Folder, là seulement pendant l'événement) :
--   Kind (« Disco » ou « Volcano »), At (heure serveur du début), Seed, OpenAt (DISCO : heure où la boule s'ouvre), BallFrom, BallTo,
--   BallAt, BallTime (L-1050, Features.EventZones : la boule va d'une rue à l'autre ; absents : elle est dans la rue du joueur),
--   Ball_<zone> (Vector3 : milieu de la rue de la zone, au sol), Crater (Vector3, METEOR SHOWER) ;
--   enfants « Rock » (Configuration) : To (Vector3, point de chute), At (départ), Flight (s), Side (écart de l'arc), Spin.

local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local EventDecor = {}

EventDecor.AssetsFolder = "Evenements"
EventDecor.SceneName = "EventScene"
EventDecor.Kinds = { Disco = "Disco", Volcano = "Volcano" }
EventDecor.Models = {
	Ball = "ENV_Event_DiscoBall",
	DiscoSky = "SKY_Event_Disco",
	Volcano = "ENV_Event_Volcano",
	Meteor = "ENV_Event_Meteor",
	VolcanoSky = "SKY_Event_Volcano",
	Pieces = "Pieces",
	Materials = "Matieres",
}
EventDecor.Smokes = { "FX_FumeeVolcan_Panache", "FX_FumeeVolcan_Base" }
EventDecor.Switches = { Disco = "EventDiscoReflections", DiscoPhone = "EventDiscoReflectionsPhone", Volcano = "EventVolcano", Drops = "EventMeteorDrops" }

local V3, RGB, rad = Vector3.new, Color3.fromRGB, math.rad

function EventDecor.lisse(a: number, b: number, x: number): number
	local u = math.clamp((x - a) / (b - a), 0, 1)
	return u * u * (3 - 2 * u)
end
local lisse = EventDecor.lisse

function EventDecor.mel(a: number, b: number, k: number): number
	return a + (b - a) * k
end
local mel = EventDecor.mel

-- Dossier et modèles ------------------------------------------------------------------------------------------------

function EventDecor.Assets(): Instance?
	local assets = ReplicatedStorage:FindFirstChild("Assets")
	local fx = if assets then assets:FindFirstChild("FX") else nil
	return if fx then fx:FindFirstChild(EventDecor.AssetsFolder) else nil
end

-- Les modèles qu'il faut pour `kind` sont-ils là ? (boule ; volcan avec sa place et météore)
function EventDecor.Ready(kind: string): boolean
	local folder = EventDecor.Assets()
	if folder == nil then
		return false
	end
	if kind == EventDecor.Kinds.Disco then
		local ball = folder:FindFirstChild(EventDecor.Models.Ball)
		return ball ~= nil and ball:IsA("Model") and ball:FindFirstChild("Coque_D", true) ~= nil and ball:FindFirstChild("Coque_G", true) ~= nil
	elseif kind == EventDecor.Kinds.Volcano then
		local volcano = folder:FindFirstChild(EventDecor.Models.Volcano)
		local meteor = folder:FindFirstChild(EventDecor.Models.Meteor)
		return volcano ~= nil and volcano:IsA("Model") and typeof(volcano:GetAttribute("Place")) == "CFrame" and meteor ~= nil and meteor:IsA("Model")
	end
	return false
end

function EventDecor.Scene(): Instance?
	return ReplicatedStorage:FindFirstChild(EventDecor.SceneName)
end

-- Milieu de la rue de chaque zone (centre des volumes Bounds de ses magasins PNJ, à plat), pour le serveur.
function EventDecor.StreetMiddles(): { [number]: Vector3 }
	local sums: { [number]: any } = {}
	for _, store in CollectionService:GetTagged("NPCStore") do
		local zone = store:GetAttribute("Zone")
		local bounds = store:FindFirstChild("Bounds", true)
		if type(zone) ~= "number" or bounds == nil or not bounds:IsA("BasePart") or not store:IsDescendantOf(Workspace) then
			continue
		end
		local half = math.abs(bounds.CFrame.RightVector.X) * bounds.Size.X / 2 + math.abs(bounds.CFrame.LookVector.X) * bounds.Size.Z / 2
		local p = bounds.Position
		local s: any = sums[zone] or { x0 = math.huge, x1 = -math.huge, z = 0, n = 0, y = math.huge }
		s.x0, s.x1 = math.min(s.x0, p.X - half), math.max(s.x1, p.X + half)
		s.z += p.Z
		s.n += 1
		s.y = math.min(s.y, p.Y - bounds.Size.Y / 2)
		sums[zone] = s
	end
	local middles: { [number]: Vector3 } = {}
	for zone, s in sums do
		middles[zone] = V3((s.x0 + s.x1) / 2, s.y, s.z / s.n)
	end
	return middles
end

-- Zone dont le milieu de rue est le plus proche de `position`, à plat. Même règle au serveur et chez le client.
function EventDecor.NearestZone(middles: { [number]: Vector3 }, position: Vector3): number?
	local best: number? = nil
	local bestDistance = math.huge
	for zone, middle in middles do
		local d = (middle.X - position.X) ^ 2 + (middle.Z - position.Z) ^ 2
		if d < bestDistance or (d == bestDistance and best ~= nil and zone < best) then
			best, bestDistance = zone, d
		end
	end
	return best
end

-- DISCO --------------------------------------------------------------------------------------------------------------

local Disco = {}
EventDecor.Disco = Disco

Disco.BaseHeight = 62 -- PLACE.disco : pied de la boule au-dessus du sol
Disco.CenterHeight = 37.5 -- centre de la boule au-dessus de son pied
Disco.Speed = rad(6.4) -- toute la fête tourne ensemble
Disco.OpenAngle = rad(44)
Disco.OpenTime = 1
Disco.Reach = 320 -- portée des taches au sol
Disco.Soir = 0.45
Disco.Colors = { RGB(255, 36, 156), RGB(255, 186, 24), RGB(24, 196, 255), RGB(138, 64, 255), RGB(255, 238, 222) }
-- Lumière du thème, ciel de soirée (THEMES.disco.soir) et volcan (THEMES.volcan.neuf) : clés d'EventThemeController.
EventDecor.ThemeLight = {
	Disco = { AtmColor = RGB(134, 84, 176), AtmDecay = RGB(70, 44, 130), AtmDensity = 0.24, AtmHaze = 1.1, AtmOffset = 0.35, CcTint = RGB(232, 222, 255), CcSaturationDelta = 0.06, CcContrastDelta = 0.08, CcBrightnessDelta = 0 },
	MeteorShower = { AtmColor = RGB(236, 150, 122), AtmDecay = RGB(176, 74, 56), AtmDensity = 0.13, AtmHaze = 0.8, AtmOffset = 0.35, CcTint = RGB(248, 234, 228), CcSaturationDelta = 0, CcContrastDelta = 0.02, CcBrightnessDelta = 0 },
} :: { [string]: { [string]: any } }
EventDecor.ThemeKind = { Disco = "Disco", MeteorShower = "Volcano" } :: { [string]: string } -- Id du thème (Config/AdminAbuse) -> Kind
-- La teinte qui défile de FX_Event_Disco (Color1 à Color3) recolore tout l'écran, objets compris : coupée partout, décor ou non
-- (note de Clément du 24/12, oui de Cantin).
EventDecor.TintDrop = { "Color1", "Color2", "Color3" }
-- Ce que le décor retire en plus du thème d'avant : ce que ses scripts ne règlent pas.
EventDecor.ThemeDrop = { "AtmGlare", "ColorShiftTop" }

function Disco.Theta(t: number): number
	return Disco.Speed * t
end

-- Pose d'une pièce qui tourne : `rest` = sa pose au repos, l'axe ramené à l'origine (REPOS du script).
function Disco.Turn(rest: CFrame, theta: number, axis: Vector3): CFrame
	return CFrame.Angles(0, -theta, 0) * rest + axis
end

-- Angle d'ouverture des coques `since` s après OpenAt : s'ouvre en OpenTime, reste ouverte `hold` s, se referme en OpenTime.
function Disco.Opening(since: number, hold: number): number
	if since <= 0 then
		return 0
	end
	local closing = since - Disco.OpenTime - hold
	return Disco.OpenAngle * (if closing > 0 then 1 - lisse(0, Disco.OpenTime, closing) else lisse(0, Disco.OpenTime, since))
end

-- Pose d'une coque (ou de sa ceinture) ouverte de `angle` autour de sa charnière, dans le repère du pivot.
function Disco.Hinged(closed: CFrame, hinge: Vector3, right: boolean, angle: number): CFrame
	return CFrame.new(hinge) * CFrame.Angles(0, 0, if right then -angle else angle) * CFrame.new(-hinge) * closed
end

-- L-1050 (V0) : point au sol sous la boule `since` s après son départ d'une rue vers une autre, trajet de `time` s, en douceur.
function Disco.BallAt(from: Vector3, to: Vector3, since: number, time: number): Vector3
	return from:Lerp(to, lisse(0, math.max(time, 0.01), since))
end

export type Shard = { r: number, az: number, trav: number, long: number, color: number, white: boolean, linked: boolean, libre: boolean? }

-- Les éclats vifs au sol (100, téléphone 60), dans l'ordre du script ; `height` = hauteur du centre de la boule au-dessus du sol.
function Disco.Shards(phone: boolean, height: number): { Shard }
	local rng = Random.new(31)
	local list: { Shard } = {}
	for i = 0, (if phone then 59 else 99) do
		local linked = i % 2 == 0
		local u = (i * 0.7549) % 1
		local r = if linked then 92 + 146 * u else 58 + 245 * u ^ 0.8
		local az = (if linked then i // 2 else i) * 2.39996 + rng:NextNumber(-0.12, 0.12)
		local dist = math.sqrt(r * r + height * height)
		local trav = (0.7 + 0.0046 * dist) * rng:NextNumber(0.8, 1.15)
		local white = i % 7 == 3
		table.insert(list, { r = r, az = az, trav = trav, long = trav * math.min(dist / height, 2.4), color = if white then 5 else (i * 3 + i // 4) % 4 + 1, white = white, linked = linked })
	end
	return list
end

-- Le soir du script (Brightness × SOIR, Ambient et OutdoorAmbient aux trois quarts vers (74, 58, 128), exposition -0,25, lumière
-- diffuse × 0,6), à la force `w` (0 : les valeurs données, exactement). Écrit par SkyController seul, maître de ces réglages.
function Disco.Evening(brightness: number, ambient: Color3, outdoor: Color3, exposure: number, diffuse: number, w: number): (number, Color3, Color3, number, number)
	if w <= 0 then
		return brightness, ambient, outdoor, exposure, diffuse
	end
	local violet = RGB(74, 58, 128)
	return mel(brightness, brightness * Disco.Soir, w), ambient:Lerp(ambient:Lerp(violet, 0.75), w), outdoor:Lerp(outdoor:Lerp(violet, 0.75), w), exposure - 0.25 * w, mel(diffuse, diffuse * 0.6, w)
end

-- Éclat des taches : plafonné pour toujours voir les pavés au travers.
function Disco.Force(evening: boolean): number
	return if evening then 1.15 else 1.9
end

-- VOLCAN -------------------------------------------------------------------------------------------------------------

local Volcano = {}
EventDecor.Volcano = Volcano

Volcano.K = 1.45
Volcano.G, Volcano.TD, Volcano.CAD = 112, 1.4, 22
Volcano.HB, Volcano.LAC = 400 * 1.45, 360 * 1.45
Volcano.CraterHeight = 400 * 1.45 - 10 -- départ des roches au-dessus du pied du volcan
Volcano.SmokeFull = 15 -- s pour que les fumées soient pleines
Volcano.COULEE = { { 41.8, 20.0, -324.3, 93.5 }, { 41.1, 48.0, -293.5, 87.5 }, { 27.1, 76.0, -267.1, 78.2 }, { 16.2, 104.0, -241.6, 73.8 }, { 9.6, 132.0, -217.5, 68.4 }, { 3.3, 160.0, -196.7, 61.5 }, { -4.1, 188.0, -182.4, 60.7 }, { -3.4, 216.0, -171.2, 58.6 }, { 0.9, 244.0, -159.8, 58.9 }, { 4.2, 272.0, -155.6, 60.2 }, { 7.9, 300.0, -151.7, 64.1 }, { 7.2, 328.0, -149.1, 70.1 }, { 13.0, 356.0, -101.9, 75.7 } }

-- Le cratère rougit (0 à 1), puis la coulée descend (hauteur du front, repère du modèle).
function Volcano.Glow(t: number): number
	return lisse(0.2, 1.7, t)
end

function Volcano.Front(t: number): number
	return mel(390, 0, lisse(1.4, 5.6, t))
end

-- Repère des effets autour du volcan : ses scripts posent la colonne et les gouttes dans les axes du monde, volcan tourné de
-- -90 degrés ; une autre Place tourne tout avec elle.
function Volcano.Frame(place: CFrame): CFrame
	return CFrame.new(place.Position) * (place.Rotation * CFrame.Angles(0, rad(90), 0))
end

function Volcano.Crater(place: CFrame): Vector3
	return place.Position + V3(0, Volcano.CraterHeight, 0)
end

-- Arc d'une roche, du cratère au point de chute (fonction traj du script) ; `side` : écart en éventail.
function Volcano.Traj(from: Vector3, to: Vector3, k: number, side: number): Vector3
	local distance = (to - from).Magnitude
	return from:Lerp(to, k) + V3(0, 4 * math.max(140, 0.275 * distance - 140) * k * (1 - k), 4 * side * k * (1 - k))
end

-- Grosse près du volcan, à sa vraie taille à l'arrivée.
function Volcano.RockScale(k: number): number
	return mel(4.5, 1, k)
end

function Volcano.RockPose(from: Vector3, to: Vector3, k: number, side: number, spin: number): CFrame
	return CFrame.new(Volcano.Traj(from, to, k, side)) * CFrame.Angles(spin, spin * 2, 0) * CFrame.new(0, -4.27 * Volcano.RockScale(k), 0)
end

export type Sheet = { an: number, r0: number, vl: number, la: number, h: number, part: number }

-- Les nappes de la colonne (43, téléphone 20), tirées comme dans le script (Random 21, cinq tirages par nappe).
function Volcano.Sheets(count: number): { Sheet }
	local jr = Random.new(21)
	local list: { Sheet } = {}
	for q = 1, count do
		local f = (q * 0.618) % 1
		local g = if f < 0.28 then { 26, 10, 32, 0.84, 1.18, 50, 74, 0.8 } elseif f < 0.62 then { 30, 34, 66, 0.6, 0.95, 34, 52, 0.93 } else { 34, 58, 98, 0.34, 0.68, 22, 36, 0.93 }
		local an, r0, vl, la = 2.4 * q + jr:NextNumber(-0.3, 0.3), g[1] * jr:NextNumber(0.6, 1), jr:NextNumber(g[2], g[3]), jr:NextNumber(g[6], g[7])
		table.insert(list, { an = an, r0 = r0, vl = vl, la = la, h = jr:NextNumber(g[4], g[5]), part = g[8] })
	end
	return list
end

-- Vitesse de départ de la nappe `q` à l'instant `t` (la même onde lente, à chaque image) et durée de parabole montrée.
function Volcano.SheetAt(sheet: Sheet, q: number, t: number): (number, number)
	local v0 = math.sqrt(2 * Volcano.G * 430 * sheet.h * (1 + 0.07 * math.sin(t * 1.9 + q)))
	return v0, math.min(t - Volcano.TD, 2 * v0 / Volcano.G * sheet.part)
end

-- Point et vitesse du magma d'une nappe après `d` s, dans le repère de Volcano.Frame.
function Volcano.SheetPoint(sheet: Sheet, v0: number, d: number): (Vector3, Vector3)
	local c, s = math.cos(sheet.an), math.sin(sheet.an)
	local o, v = V3(c * sheet.r0, Volcano.LAC - 22, s * sheet.r0), V3(c * sheet.vl, v0, s * sheet.vl)
	return o + v * d - V3(0, 0.5 * Volcano.G * d * d, 0), v - V3(0, Volcano.G * d, 0)
end

export type Drop = { pose: Vector3, speed: Vector3, size: number, stretch: number, hot: boolean }

-- Goutte n° `k` (une toutes les 1 / CAD s depuis TD) à l'instant `t`, dans le repère de Volcano.Frame ; nil : pas en l'air.
-- Écart signalé : le script tire les gouttes à la suite sur une image fixe (Random 3) ; ici chaque goutte a son tirage (3000 + k),
-- pour être la même à chaque image et chez chaque client.
function Volcano.Drop(k: number, t: number): Drop?
	local gr = Random.new(3000 + k)
	local an, ec, taille = gr:NextNumber(0, 6.283), math.sqrt(gr:NextNumber()), gr:NextNumber(3.2, 7)
	local t0 = Volcano.TD + k / Volcano.CAD
	local d = t - t0
	if d < 0 then
		return nil
	end
	local G, LAC = Volcano.G, Volcano.LAC
	local gv = math.sqrt(2 * G * mel(260, 430, lisse(Volcano.TD, Volcano.TD + 0.6, t0))) * (1 - 0.2 * ec ^ 2)
	local y, vy, age = LAC - 8 + gv * d - 0.5 * G * d * d, gv - G * d, d / (2 * gv / G)
	if y < LAC - 20 and d > 1 then
		return nil
	end
	local lat = V3(math.cos(an) * ec * 20, 0, math.sin(an) * ec * 46)
	return {
		pose = V3(0, y, 0) + V3(math.cos(an), 0, math.sin(an)) * ec * 66 + lat * d,
		speed = lat + V3(0, vy, 0),
		size = taille,
		stretch = 1.7 + 2 * math.min(1, math.abs(vy) / 150),
		hot = mel(0.95, 0.55, lisse(0.12, 1.02, age)) > 0.75,
	}
end

-- Repère couché sur une vitesse (fonction repere du script).
function Volcano.Along(p: Vector3, x: Vector3): CFrame
	local axis = if x.Magnitude > 1 then x.Unit else Vector3.yAxis
	return CFrame.fromMatrix(p, axis, axis:Cross(if math.abs(axis.X) > 0.9 then Vector3.zAxis else Vector3.xAxis).Unit)
end

-- État d'un météore posé selon ses coups restants : nil (entier), « fendu », « pret », et « eclats » une fois cassé (V0 des seuils :
-- Config/EventActions.Decor).
function Volcano.RockState(left: number, max: number, open: boolean, crack: number, ready: number): string?
	if open then
		return "eclats"
	end
	local share = if max > 0 then left / max else 1
	return if share <= ready then "pret" elseif share <= crack then "fendu" else nil
end

return EventDecor
