--!strict
-- Pièges des magasins PNJ, zones 7 à 12 (Cantin, 18/12 : « dans les prochaines zones, on va rajouter des mécaniques encore
-- plus difficiles pour pouvoir voler dans le magasin : caméras, éventuellement lasers […] attendre le bon moment, des
-- choses qui se déclenchent, des pièges »). Features.StoreHazards / StoreHazardsDev. Toutes les valeurs sont V0.
--
-- Réglages, et calculs communs au serveur (StoreHazardService : il décide) et au client (StoreHazardController : il montre).
-- Le cycle d'un piège ne dépend que de l'heure serveur partagée (Workspace:GetServerTimeNow) : aucun message réseau, et
-- l'image du joueur et le contrôle du serveur suivent la même horloge.
--
-- Pièces de Clément, dans un dossier `Hazards` du modèle du magasin (absentes : rien) :
--   Camera_NN      Model : `Head` (pièce ou Model ; il pivote sur l'axe vertical de son pivot) et `Cone` (BasePart plate au
--                  sol, triangle : pointe au milieu de sa face arrière +Z, base sur sa face avant −Z). La boîte de `Cone`
--                  EST la zone vue par le serveur : ce qui est dessiné est ce qui compte.
--   Laser_NN       Model : `Beam` (BasePart droite, axe Y vertical). Sa boîte est la zone touchée ; on saute un rayon bas.
--   NoisePlate_NN  Model : `Pad` (BasePart à plat). Marcher dessus réveille le vigile.
--   SlowPlate_NN   Model : `Pad`. Marcher dessus ralentit un bref instant.
--
-- API (calculs purs) :
--   Rules.Family(name) -> (famille?, nature?, numéro)   « Camera_02 » -> "Camera", "Alert", 2
--   Rules.Yaw(level, number, t) -> number               angle de la caméra (rad) par rapport à sa pose de repos
--   Rules.ConeAt(rest, pivot, yaw) -> CFrame            pose de `Cone` à cet angle, autour de l'axe vertical de `pivot`
--   Rules.InCone(cone, size, position, foot, margin) -> boolean
--   Rules.Laser(level, number, t) -> ("Off" | "Warn" | "On", number)   phase, et temps passé dedans (s)
--   Rules.Sweep(box, size, from, to, down, up, margin) -> boolean
--       le trajet from -> to traverse-t-il la boîte ? `down`, `up` : hauteur du corps comptée sous et sur le point suivi

local DeepFreeze = require(script.Parent.DeepFreeze)

export type Camera = { SweepAngle: number, Period: number, SeenTime: number }
export type Laser = { Off: number, Warn: number, On: number }
export type Level = { Camera: Camera, Laser: Laser }
export type Store = { Families: { string }, Level: number }

local FAMILIES: { [string]: { Family: string, Kind: string } } = {
	Camera = { Family = "Camera", Kind = "Alert" },
	Laser = { Family = "Laser", Kind = "Alert" },
	NoisePlate = { Family = "Plate", Kind = "Alert" },
	SlowPlate = { Family = "Plate", Kind = "Slow" },
}

-- V0 : retard du cycle d'une pièce sur la précédente (s). 24 studs en courant : passé le premier rayon dès qu'il s'éteint,
-- le deuxième s'éteint à l'arrivée.
local STAGGER = 0.6

local Rules = {}

function Rules.Family(name: string): (string?, string?, number)
	local prefix, number = string.match(name, "^(%a+)_(%d+)$")
	local entry = if prefix then FAMILIES[prefix] else nil
	if entry == nil then
		return nil, nil, 0
	end
	return entry.Family, entry.Kind, tonumber(number) or 1
end

function Rules.Yaw(level: Level, number: number, t: number): number
	local camera = level.Camera
	return math.rad(camera.SweepAngle) * math.sin(2 * math.pi * (t - (number - 1) * STAGGER) / camera.Period)
end

function Rules.ConeAt(rest: CFrame, pivot: Vector3, yaw: number): CFrame
	return CFrame.new(pivot) * CFrame.Angles(0, yaw, 0) * CFrame.new(-pivot) * rest
end

-- `position` : HumanoidRootPart ; `foot` : sa hauteur au-dessus des pieds. `margin` : studs offerts au joueur sur les côtés et au bout.
function Rules.InCone(cone: CFrame, size: Vector3, position: Vector3, foot: number, margin: number): boolean
	local p = cone:PointToObjectSpace(position)
	local depth = size.Z / 2 - p.Z
	if depth <= 0 or depth > size.Z - margin then
		return false
	end
	local feet = p.Y - foot
	if feet < -2 or feet > 12 then
		return false -- un autre étage ; un saut ne sort pas du cône
	end
	return math.abs(p.X) <= size.X / 2 * depth / size.Z - margin
end

function Rules.Laser(level: Level, number: number, t: number): (string, number)
	local laser = level.Laser
	local at = (t - (number - 1) * STAGGER) % (laser.Off + laser.Warn + laser.On)
	if at < laser.Off then
		return "Off", at
	elseif at < laser.Off + laser.Warn then
		return "Warn", at - laser.Off
	end
	return "On", at - laser.Off - laser.Warn
end

function Rules.Sweep(box: CFrame, size: Vector3, from: Vector3, to: Vector3, down: number, up: number, margin: number): boolean
	local a, b = box:PointToObjectSpace(from), box:PointToObjectSpace(to)
	local halfX, halfZ = math.max(size.X / 2 - margin, 0), math.max(size.Z / 2 - margin, 0)
	local first, last = 0, 1 -- part du trajet dans la boîte, axe par axe
	for _, axis in
		{
			{ a.X, b.X, -halfX, halfX },
			{ a.Y, b.Y, -size.Y / 2 - up, size.Y / 2 + down },
			{ a.Z, b.Z, -halfZ, halfZ },
		}
	do
		local start, step, low, high = axis[1], axis[2] - axis[1], axis[3], axis[4]
		if math.abs(step) < 1e-6 then
			if start < low or start > high then
				return false
			end
		else
			local enter, leave = (low - start) / step, (high - start) / step
			if enter > leave then
				enter, leave = leave, enter
			end
			first, last = math.max(first, enter), math.min(last, leave)
			if first > last then
				return false
			end
		end
	end
	return true
end

local StoreHazards = {
	FirstZone = 7, -- jamais avant : les zones 1 à 6 ne changent pas, même si des pièces y sont posées
	Folder = "Hazards",

	-- Une famille par magasin des zones 7 à 11 ; deux ensemble seulement en zone 12. Clé : la fin du nom du modèle
	-- (STORE_Z7_ShogunsArmory). Une pièce d'une autre famille y est ignorée. Zones 8 à 12 : noms proposés d'après
	-- docs/claude/notes/2026-12-21_plan_zones_7_a_12.md, à reprendre des StoreIds de Config/Zones quand elles y entrent.
	Stores = {
		-- 7 Japon : la dalle, seule. Parquet rossignol (il chante sous les pas) ; gravier ratissé (on s'y enfonce).
		ShogunsArmory = { Families = { "Plate" }, Level = 1 },
		NineTailsShrine = { Families = { "Plate" }, Level = 1 },
		-- 8 Animalerie : la caméra, seule et lente.
		PetPalace = { Families = { "Camera" }, Level = 1 },
		ExoticPets = { Families = { "Camera" }, Level = 1 },
		-- 9 Viking : le rayon, seul (rideau de runes, jet de braises).
		LonghouseTraders = { Families = { "Laser" }, Level = 1 },
		RuneForge = { Families = { "Laser" }, Level = 1 },
		-- 10 Égypte : dalles de tombeau d'un côté, Œil d'Horus (caméra) de l'autre.
		PharaohsBazaar = { Families = { "Plate" }, Level = 2 },
		TombTreasures = { Families = { "Camera" }, Level = 2 },
		-- 11 Chevalier : heaume de guet (caméra), souffle du dragon (rayon).
		RoyalArmory = { Families = { "Camera" }, Level = 3 },
		DragonsRoost = { Families = { "Laser" }, Level = 2 },
		-- 12 Atlantide : deux familles mélangées par magasin.
		PearlVault = { Families = { "Laser", "Plate" }, Level = 3 },
		CoralPalace = { Families = { "Camera", "Laser" }, Level = 3 },
	} :: { [string]: Store },

	-- Difficulté. SweepAngle : degrés de part et d'autre du repos ; Period : aller-retour (s) ; SeenTime : vu d'affilée ce
	-- temps = vigile alerté (s). Off : passage libre ; Warn : annonce, encore sans danger ; On : danger (s).
	-- SeenTime et Warn ne descendent jamais sous 0,8 s (danger annoncé). SeenTime est calé sur le maintien d'ouverture d'un
	-- colis (Rarities.GrabTime : Épique 0,6 s, Légendaire et Mythique 1 s) : la caméra garde un rayon, on n'ouvre pas sous son
	-- cône ; traverser le cône en courant (40 studs/s dans un magasin) ne suffit pas à être repéré. Un balayage plus court
	-- garde le rayon plus longtemps : c'est lui qui rend la caméra plus dure, pas sa vitesse.
	Levels = {
		{ Camera = { SweepAngle = 50, Period = 9, SeenTime = 0.9 }, Laser = { Off = 1.4, Warn = 1, On = 2 } },
		{ Camera = { SweepAngle = 45, Period = 8, SeenTime = 0.8 }, Laser = { Off = 1.2, Warn = 0.9, On = 2.3 } },
		{ Camera = { SweepAngle = 40, Period = 8, SeenTime = 0.8 }, Laser = { Off = 1, Warn = 0.8, On = 2.4 } },
	} :: { Level },

	-- Serveur.
	Tick = 0.1, -- un contrôle toutes les 0,1 s, seulement pour les joueurs dans un magasin
	AnnounceTime = 1.5, -- rien ne compte pendant ce temps après l'entrée ou un réarmement, pièges déjà montrés (s)
	SlowMultiplier = 0.6, -- SlowPlate : marche × 0,6…
	SlowTime = 1.2, -- … pendant 1,2 s
	SlowCooldown = 4, -- après un ralentissement, plus rien ne compte pour lui (s)
	AlertCooldown = 12, -- après une alerte, pareil : plus long que Balance.Guard.IntruderChaseTime (10), une seule alerte à la fois (s)
	LoseTime = 0.3, -- hors du cône ce temps : le compte « vu » repart de zéro (s)
	-- Tolérance au réseau, toujours en faveur du joueur. La position reçue est vieille de LagBase + la moitié de l'aller-retour :
	-- elle est jugée contre le piège de ce moment-là, celui de son écran.
	LagBase = 0.1,
	LagMax = 0.35,
	EdgeTime = 0.15, -- un rayon ne touche ni pendant ses 0,15 premières secondes ni pendant ses 0,15 dernières
	EdgeMargin = 1, -- cône rétréci de ce nombre de studs
	PadMargin = 0.5, -- dalle rétrécie de ce nombre de studs
	BodySlack = 0.6, -- hauteur offerte au saut (studs)
	BodyUp = 1.2, -- haut du corps compté au-dessus du HumanoidRootPart pour un rayon (studs)
	MaxStep = 12, -- un pas plus long est un déplacement par le jeu : le trajet ne compte pas (studs)
	AlertMessage = "The alarm woke the guard!",

	-- Client.
	ArmedAttribute = "HazardArmedAt", -- Player : heure serveur où ses pièges comptent ; −1 : pièges au repos pour lui
	SeenAttribute = "HazardSeenAt", -- Player : heure serveur où une caméra a commencé à le voir
	HitAttribute = "HazardHitAt", -- pièce touchée : heure serveur
	OffValue = -1,
	ShowDistance = 60, -- pièges animés seulement à moins de ce nombre de studs du volume Bounds
	ShowCheck = 0.5, -- quels magasins sont proches, à ce rythme (s)
	Look = { -- transparences seulement : formes et couleurs sont celles de Clément
		ConeIdle = 0.7,
		ConeSeen = 0.25, -- atteint quand le vigile va être alerté
		BeamOn = 0.1,
		BeamWarn = { 0.9, 0.55 }, -- l'annonce va de l'une à l'autre
		BeamWarnRate = 2, -- battements par seconde (sous 3 : pas d'effet stroboscopique)
	},
	Rules = Rules,
}

return DeepFreeze(StoreHazards)
