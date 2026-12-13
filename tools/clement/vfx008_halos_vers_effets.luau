--!nonstrict
-- vfx008_halos_vers_effets.luau (VFX-008, 13/12, demande de Clément : « retirer toutes les formes qui font semblant d'être
-- des halos de lumière ; des beams ou des particules pour les VFX »).
-- A lancer en Edit, par l'exécutant Studio, dans le DEV (ou le LAB), APRES le oui de Clément. NON LANCE par l'agent VFX.
-- DRY_RUN = true (défaut) : ne change rien ; fait le SCAN (lecture seule) et liste ce qui serait remplacé.
--
-- Ce que le script fait (chaque bloc est rejouable ; rien n'est supprimé sans copie) :
--   0. SCAN (toujours, lecture seule) : liste les pièces Neon / ForceField en forme de disque, sphère, cylindre ou carte plate
--      sous ReplicatedStorage/Assets et Workspace/Map, et les SurfaceGui à anneaux (Ring_NN). L'inventaire de VFX-008.md vient
--      d'une lecture par noms et d'échantillons : ce scan complète ce qui a pu manquer.
--   1. RadialGlow (REMPLACER.RadialGlow, défaut true) : FX_Unbox_RadialGlow. Le SurfaceGui « Glow » (14 cadres Ring_01 à Ring_14, un
--      faux halo radial) est retiré de Plate. Plate reste (invisible) : RevealGrow la lit, la met à la taille de l'objet et la tourne
--      vers la caméra à chaque image. Dessus : 2 ParticleEmitter (Glow = lueur douce, Sparks = étincelles) et 1 PointLight. Le code
--      cherche les cadres « Ring_ » : il n'en trouve plus, ne les teinte plus et ne fait plus rien d'eux (boucle vide, aucune erreur).
--      Le halo n'a donc plus de fondu piloté par GrowPlan.halo (il tourne tant que le modèle vit) : voir « Reste au code » dans VFX-008.md.
--   2. Auras (REMPLACER.Auras, défaut false : auras retirées le 07/12, AurasRemoved) : FX_Aura_Demon et FX_Aura_Angel, la pièce « Halo »
--      (tore Neon au-dessus de la tête) est remplacée par un anneau de particules sur l'Attachment Head/HaloGlow.
--   3. Ciel de la zone 5 (REMPLACER.TrouNoirCiel, défaut false : demande à Clément) : les 28 TrouNoir_Halo<N> et les ~120
--      TrouNoir_Anneau<N> (blocs Neon du disque d'accrétion) sont déplacés dans la sauvegarde et remplacés par un disque de
--      particules (pièce TrouNoir_Disque, invisible) posé autour de la pièce TrouNoir.
-- Jamais touché : TreadmillRing, anneaux et GroundDisc du hub (repères demandés), les tapis (GoldFX, FrostRing, GroundGlow : lus par
-- TreadmillFxController, question à Clément), tout ce que le code crée (ChaseLog, GuardNav, GuardNotice, Tutorial, MutationFx...),
-- les 5 Highlight, les effets validés (trails, vitre, WIN_M_Fractured, éclair), les pièces Neon qui SONT l'objet (ITM_*, TOOL_*).
-- Sauvegarde : ServerStorage/MapBackups/VFX008_<date> (copie du modèle avant changement ; les pièces du ciel y sont déplacées).
-- Annulable (ChangeHistoryService), idempotent (attribut VFX008 sur tout ce que le script pose).

local DRY_RUN = true -- passer à false SEULEMENT après le oui de Clément
local REMPLACER = {
	RadialGlow = true,
	Auras = false,
	TrouNoirCiel = false,
}
local SCAN_LIMITE = 400 -- lignes de scan au plus

local DEV_PLACE_ID = 131580149465482
local LAB_PLACE_ID = 97573431489081

local RunService = game:GetService("RunService")
local ServerStorage = game:GetService("ServerStorage")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ChangeHistoryService = game:GetService("ChangeHistoryService")

-- Garde : Edit seulement, DEV ou LAB seulement (jamais le TEST ni la PROD).
assert(RunService:IsEdit(), "vfx008 : à lancer en Edit, pas en Play.")
assert(
	game.PlaceId == DEV_PLACE_ID or game.PlaceId == LAB_PLACE_ID,
	`vfx008 : place {game.PlaceId} refusée (seulement le DEV {DEV_PLACE_ID} ou le LAB {LAB_PLACE_ID}).`
)

local SMOKE = "rbxasset://textures/particles/smoke_main.dds"
local SPARKLES = "rbxasset://textures/particles/sparkles_main.dds"
local GOLD = Color3.fromRGB(255, 210, 90) -- FFD25A, comme Unbox.Halo.Color

local report = {}
local function say(text: string)
	table.insert(report, text)
	print("[vfx008] " .. text)
end

---------------------------------------------------------------- 0. SCAN (lecture seule)

local function isFlat(part: BasePart): boolean
	local s = part.Size
	local sorted = { s.X, s.Y, s.Z }
	table.sort(sorted)
	return sorted[1] <= 0.15 * sorted[2] and sorted[2] >= 1.5 -- carte plate : une épaisseur très inférieure aux deux autres côtés
end

local function scan()
	local found = 0
	local roots = { ReplicatedStorage:FindFirstChild("Assets"), workspace:FindFirstChild("Map") }
	for _, root in roots do
		if root == nil then
			continue
		end
		for _, d in root:GetDescendants() do
			if found >= SCAN_LIMITE then
				say(`scan : limite de {SCAN_LIMITE} lignes atteinte, relancer sur un sous-dossier`)
				return
			end
			local why: string? = nil
			if d:IsA("BasePart") then
				local lit = d.Material == Enum.Material.Neon or d.Material == Enum.Material.ForceField
				local shape = if d:IsA("Part") then d.Shape else nil
				local round = shape == Enum.PartType.Ball or shape == Enum.PartType.Cylinder
				if lit and (round or isFlat(d)) then
					why = `{d.ClassName} {d.Material.Name} {if round then (shape :: Enum.PartType).Name else "plate"} {d.Size} T={d.Transparency}`
				end
			elseif d:IsA("SurfaceGui") or d:IsA("BillboardGui") then
				local rings = 0
				for _, c in d:GetChildren() do
					if string.match(c.Name, "^Ring_?%d+$") then
						rings += 1
					end
				end
				if rings >= 3 then
					why = `{d.ClassName} à {rings} anneaux (Ring_NN)`
				end
			end
			if why then
				found += 1
				say("scan : " .. d:GetFullName() .. " : " .. why)
			end
		end
	end
	say(`scan : {found} pièce(s) ou interface(s) listée(s)`)
end

---------------------------------------------------------------- outils

local backupFolder: Folder? = nil
local function backup(): Folder
	if backupFolder then
		return backupFolder
	end
	local maps = ServerStorage:FindFirstChild("MapBackups")
	if maps == nil then
		maps = Instance.new("Folder")
		maps.Name = "MapBackups"
		maps.Parent = ServerStorage
	end
	local name = "VFX008_" .. os.date("%Y-%m-%d")
	local folder = maps:FindFirstChild(name)
	if folder == nil then
		folder = Instance.new("Folder")
		folder.Name = name
		folder.Parent = maps
	end
	backupFolder = folder
	return folder
end

local function mark(instance: Instance)
	instance:SetAttribute("VFX008", true)
end

local function emitter(parent: Instance, name: string, props: { [string]: any }): ParticleEmitter
	local e = Instance.new("ParticleEmitter")
	e.Name = name
	e.LightInfluence = 0 -- règle de base des couches lumineuses (skill aura-vfx)
	e.LightEmission = 1
	for key, value in props do
		(e :: any)[key] = value
	end
	mark(e)
	e.Parent = parent
	return e
end

local function curve(...: number): NumberSequence
	local points = { ... }
	local keys = {}
	for i = 1, #points, 2 do
		table.insert(keys, NumberSequenceKeypoint.new(points[i], points[i + 1]))
	end
	return NumberSequence.new(keys)
end

---------------------------------------------------------------- 1. RadialGlow

local function radialGlow()
	local fx = ReplicatedStorage:FindFirstChild("Assets") and ReplicatedStorage.Assets:FindFirstChild("FX")
	local model = fx and fx:FindFirstChild("FX_Unbox_RadialGlow")
	local plate = model and model:FindFirstChild("Plate")
	if plate == nil then
		say("RadialGlow : FX_Unbox_RadialGlow/Plate introuvable, rien à faire")
		return
	end
	local gui = plate:FindFirstChild("Glow")
	if gui and not gui:IsA("SurfaceGui") then
		gui = nil -- l'émetteur Glow posé par ce script lors d'un tour précédent
	end
	local already = plate:FindFirstChild("HaloLight") ~= nil
	say(
		`RadialGlow : {if gui then "SurfaceGui Glow (" .. #gui:GetChildren() .. " cadres) à retirer" else "plus de SurfaceGui"}, `
			.. `{if already then "effets déjà posés" else "2 émetteurs + 1 PointLight à poser sur Plate"}`
	)
	if DRY_RUN or already then
		return
	end
	local copy = (model :: Instance):Clone()
	copy.Name = "FX_Unbox_RadialGlow_avant"
	copy.Parent = backup()
	if gui then
		gui:Destroy()
	end
	-- Plate : fine, invisible, taillée et tournée vers la caméra par RevealGrow. Les particules naissent sur sa face (Box).
	emitter(plate, "Glow", {
		Texture = SMOKE,
		Color = ColorSequence.new(GOLD),
		Brightness = 3,
		Rate = 7,
		Lifetime = NumberRange.new(0.9, 1.4),
		Speed = NumberRange.new(0.2, 0.6),
		SpreadAngle = Vector2.new(180, 180),
		Size = curve(0, 2.2, 0.35, 3.8, 1, 5),
		Transparency = curve(0, 1, 0.2, 0.55, 1, 1), -- fondu aux deux bouts : c'est une lueur qui reste, pas un coup
		Rotation = NumberRange.new(0, 360),
		RotSpeed = NumberRange.new(-20, 20),
		Drag = 1,
		Shape = Enum.ParticleEmitterShape.Box,
		ShapeStyle = Enum.ParticleEmitterShapeStyle.Volume,
		Orientation = Enum.ParticleOrientation.FacingCamera,
		ZOffset = -1, -- derrière l'objet
	})
	emitter(plate, "Sparks", {
		Texture = SPARKLES,
		Color = ColorSequence.new(GOLD:Lerp(Color3.new(1, 1, 1), 0.5)),
		Brightness = 4,
		Rate = 10,
		Lifetime = NumberRange.new(0.5, 0.9),
		Speed = NumberRange.new(2, 5),
		SpreadAngle = Vector2.new(180, 180),
		Size = curve(0, 0.5, 0.3, 0.7, 1, 0),
		Transparency = curve(0, 0, 0.7, 0.2, 1, 1),
		Drag = 2,
		Shape = Enum.ParticleEmitterShape.Box,
		ShapeStyle = Enum.ParticleEmitterShapeStyle.Volume,
		Orientation = Enum.ParticleOrientation.FacingCamera,
	})
	local light = Instance.new("PointLight")
	light.Name = "HaloLight"
	light.Color = GOLD
	light.Range = 16
	light.Brightness = 2.5
	light.Shadows = false
	mark(light)
	light.Parent = plate
	say("RadialGlow : fait (copie avant dans " .. backup():GetFullName() .. ")")
end

---------------------------------------------------------------- 2. Auras (dormantes)

local function auraHalos()
	local fx = ReplicatedStorage:FindFirstChild("Assets") and ReplicatedStorage.Assets:FindFirstChild("FX")
	local auras = fx and fx:FindFirstChild("Auras")
	if auras == nil then
		say("Auras : dossier introuvable")
		return
	end
	for _, name in { "FX_Aura_Demon", "FX_Aura_Angel" } do
		local aura = auras:FindFirstChild(name)
		local halo = aura and aura:FindFirstChild("Halo")
		local head = aura and aura:FindFirstChild("Head")
		local glow = head and head:FindFirstChild("HaloGlow") -- Attachment qui porte déjà la PointLight HaloLight
		if halo == nil or glow == nil then
			say(`Auras : {name} sans Halo ou sans Head/HaloGlow (déjà fait ou autre nom), rien à faire`)
			continue
		end
		say(`Auras : {name}/Halo ({(halo :: BasePart).Size}) remplacé par un anneau de particules sur Head/HaloGlow`)
		if DRY_RUN then
			continue
		end
		local copy = (aura :: Instance):Clone()
		copy.Name = name .. "_avant"
		copy.Parent = backup()
		local color = (halo :: BasePart).Color
		halo:Destroy()
		emitter(glow, "HaloRing", {
			Texture = SPARKLES,
			Color = ColorSequence.new(color),
			Brightness = 4,
			Rate = 18,
			Lifetime = NumberRange.new(0.6, 1),
			Speed = NumberRange.new(0.05, 0.2),
			Size = curve(0, 0.35, 0.5, 0.5, 1, 0),
			Transparency = curve(0, 1, 0.2, 0.1, 1, 1),
			RotSpeed = NumberRange.new(-60, 60),
			Shape = Enum.ParticleEmitterShape.Disc,
			ShapeStyle = Enum.ParticleEmitterShapeStyle.Surface,
			ShapePartial = 0.1, -- anneau mince : à vérifier à l'aperçu (sens de ShapePartial sur Disc)
			ShapeInOut = Enum.ParticleEmitterShapeInOut.Outward,
			Orientation = Enum.ParticleOrientation.FacingCamera,
			EmissionDirection = Enum.NormalId.Top,
			LockedToPart = true,
		})
	end
end

---------------------------------------------------------------- 3. Ciel de la zone 5 : disque d'accrétion du trou noir

local function trouNoir()
	local map = workspace:FindFirstChild("Map")
	local zone = map and map:FindFirstChild("Zone_5")
	local sky = zone and zone:FindFirstChild("Ciel")
	local core = sky and sky:FindFirstChild("TrouNoir")
	if core == nil or not core:IsA("BasePart") then
		say("TrouNoir : Map/Zone_5/Ciel/TrouNoir introuvable, rien à faire")
		return
	end
	if sky:FindFirstChild("TrouNoir_Disque") then
		say("TrouNoir : déjà remplacé")
		return
	end
	local blocks = {}
	local normal = Vector3.zero
	local radius = 0
	for _, c in sky:GetChildren() do
		if c:IsA("BasePart") and (string.match(c.Name, "^TrouNoir_Halo%d+$") or string.match(c.Name, "^TrouNoir_Anneau%d+$")) then
			table.insert(blocks, c)
			local up = c.CFrame.UpVector
			normal += if up.Y >= 0 then up else -up
			radius = math.max(radius, (c.Position - core.Position).Magnitude)
		end
	end
	say(`TrouNoir : {#blocks} blocs Neon à déplacer dans la sauvegarde, disque de particules de rayon {math.floor(radius)} studs`)
	if DRY_RUN or #blocks == 0 then
		return
	end
	local home = Instance.new("Folder")
	home.Name = "TrouNoir_Blocs"
	home.Parent = backup()
	for _, b in blocks do
		b.Parent = home
	end
	normal = if normal.Magnitude > 0.01 then normal.Unit else Vector3.yAxis
	local disc = Instance.new("Part")
	disc.Name = "TrouNoir_Disque"
	disc.Anchored = true
	disc.CanCollide = false
	disc.CanQuery = false
	disc.CanTouch = false
	disc.CastShadow = false
	disc.Transparency = 1
	disc.Size = Vector3.new(radius * 2, 0.2, radius * 2)
	disc.CFrame = CFrame.lookAt(core.Position, core.Position + normal) * CFrame.Angles(math.rad(-90), 0, 0)
	mark(disc)
	disc.Parent = sky
	local colors = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 190, 120)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(122, 95, 176)), -- le lilas des anciens blocs
	})
	emitter(disc, "Brume", {
		Texture = SMOKE,
		Color = colors,
		Brightness = 2,
		Rate = 25,
		Lifetime = NumberRange.new(4, 7),
		Speed = NumberRange.new(0.1, 0.5),
		Size = curve(0, 18, 0.5, 30, 1, 20),
		Transparency = curve(0, 1, 0.25, 0.6, 1, 1),
		RotSpeed = NumberRange.new(-8, 8),
		Shape = Enum.ParticleEmitterShape.Disc,
		ShapeStyle = Enum.ParticleEmitterShapeStyle.Volume,
		ShapePartial = 0.45, -- trou au centre pour l'horizon des événements (sens à vérifier)
		Orientation = Enum.ParticleOrientation.FacingCamera,
		LockedToPart = true,
	})
	emitter(disc, "Etoiles", {
		Texture = SPARKLES,
		Color = ColorSequence.new(Color3.fromRGB(255, 235, 200)),
		Brightness = 5,
		Rate = 30,
		Lifetime = NumberRange.new(1.5, 3),
		Speed = NumberRange.new(0.5, 2),
		Size = curve(0, 0.8, 0.5, 1.6, 1, 0),
		Transparency = curve(0, 1, 0.2, 0, 1, 1),
		Shape = Enum.ParticleEmitterShape.Disc,
		ShapeStyle = Enum.ParticleEmitterShapeStyle.Volume,
		ShapePartial = 0.45,
		Orientation = Enum.ParticleOrientation.FacingCamera,
		LockedToPart = true,
	})
	say("TrouNoir : fait (blocs dans " .. home:GetFullName() .. ")")
end

---------------------------------------------------------------- lancement

ChangeHistoryService:SetWaypoint("vfx008 avant")
scan()
if REMPLACER.RadialGlow then
	radialGlow()
end
if REMPLACER.Auras then
	auraHalos()
end
if REMPLACER.TrouNoirCiel then
	trouNoir()
end
ChangeHistoryService:SetWaypoint("vfx008 après")
say(if DRY_RUN then "DRY_RUN : rien n'a été changé." else "Terminé. Sauvegarder la place (save_place) et noter la ligne dans journal-studio.md.")
return report
