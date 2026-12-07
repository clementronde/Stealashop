--!strict
-- Guard/LightDiag (serveur, Cantin 07/12 : « derrière BREAKFAST, vérifie ce qui coupe la vue et d'où vient la lumière qui
-- reste visible au sol. Je veux que le décor lui-même me permette de comprendre pourquoi ma cachette fonctionne ») :
-- module d'aide de Guard/NoticeLog (sous-dossier : le Loader ne le démarre pas). Relevé TEMPORAIRE seulement : rien
-- n'est calculé tant que le relevé [GuardNotice] est coupé, et rien n'est décidé ici. Lecture seule : aucune instance
-- n'est créée ni changée.
--
-- Pour un joueur qui est dans le cône du vigile sans être vu (un meuble arrête les trois rayons de vue : c'est
-- Guard/NoticeLog qui les nomme), ce module dit d'où peut venir la lumière au sol à sa place :
--   lentille     hauteur de la lentille (l'origine de la SpotLight et de la vue) au-dessus du sol du joueur ;
--   sol          le point du sol sous ses pieds est-il joignable en ligne droite depuis la lentille (éclairé
--                directement par la lampe) ? Sinon : l'objet qui coupe ce rayon, la hauteur de son dessus, et si la
--                lampe passe ou non au-dessus (lentille plus haute que le meuble) ;
--   autour       sur 8 points du sol à AROUND studs autour de lui : combien sont dans le faisceau de la SpotLight
--                (portée, angle) et joignables depuis la lentille (éclairés directement) ;
--   tache        la tache au sol que le client dessine (Shared/GuardLightCone.Fan, mêmes rayons et mêmes hauteurs,
--                bord des meubles cherché si GuardStateReadable est allumé), estimée ici depuis la pose montrée : le couvre-t-elle ?
--   lampe        la SpotLight du vigile : ombres demandées ou non, intensité, portée, angle (les ombres ne sont rendues
--                que si le client les calcule : qualité graphique, voir [GuardNoticeClient] rendu) ;
--   décor        les lumières du magasin (PointLight, SpotLight, SurfaceLight allumées, tag NightLight compris) dont la
--                portée atteint sa place : nombre, les plus proches, ombres ou non.
-- Lecture : sol coupé, autour à 0 et tache « non » : ni la vue ni la lampe ne passent ; si le sol paraît éclairé à
-- l'écran, la lumière vient des lumières du décor ou de la SpotLight dont les ombres ne sont pas rendues chez ce
-- joueur. Tache « oui » : c'est le dessin de la tache qui déborde derrière le meuble.
--
-- API :
--   LightDiag.Describe(model, eye, look, threeD, player, position) -> (string, boolean, boolean)
--       texte de la ligne ; sol sous ses pieds éclairé directement ; tache estimée sur lui

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Shared = (ReplicatedStorage :: any).Shared
local Guards = require(Shared.Config.Guards) :: any
local GuardLightCone = require(Shared.GuardLightCone) :: any
local Course = require(Shared.GuardNoticeCourse) :: any

local AROUND = 3 -- rayon du cercle des points du sol autour du joueur (studs)
local AROUND_POINTS = 8
local FLOOR_LIFT = 0.1 -- points du sol visés juste au-dessus du sol (studs)
local FLOOR_PROBE = 12 -- rayon vers le bas pour trouver le sol sous le joueur (studs)
local KNEE_HEIGHT = 1.5 -- comme GuardService : rayon du genou, au-dessus des pieds (studs)
local LIGHTS_SHOWN = 3 -- lumières du décor nommées dans la ligne, au plus
local NIGHT_TAG = "NightLight"

local LightDiag = {}

local rayParams = RaycastParams.new()
rayParams.FilterType = Enum.RaycastFilterType.Exclude
rayParams.RespectCanCollide = true -- comme GuardService : volumes, vitre cassée, colis porté ne cachent rien
rayParams.IgnoreWater = true

-- Mêmes exclusions que les rayons de vue de GuardService : vigiles, personnages, aperçu des panneaux.
local function refreshFilter()
	local list: { Instance } = {}
	for _, name in { "ActiveGuards", "_PREVIEW_StoreReqSigns" } do
		local found = Workspace:FindFirstChild(name)
		if found then
			table.insert(list, found)
		end
	end
	for _, player in Players:GetPlayers() do
		local character = player.Character
		if character then
			table.insert(list, character)
		end
	end
	rayParams.FilterDescendantsInstances = list
end

local function hitBetween(from: Vector3, to: Vector3): RaycastResult?
	local direction = to - from
	if direction.Magnitude < 1e-3 then
		return nil
	end
	return Workspace:Raycast(from, direction, rayParams)
end

-- Fraction du segment au premier obstacle (nil : libre), comme le rayon de GuardLightConeController.
local function cast(from: Vector3, to: Vector3): number?
	local direction = to - from
	local length = direction.Magnitude
	if length < 1e-3 then
		return nil
	end
	local hit = Workspace:Raycast(from, direction, rayParams)
	if hit == nil then
		return nil
	end
	return (hit.Position - from).Magnitude / length
end

-- Hauteur du dessus d'une pièce (boîte englobante droite) : son centre plus la moitié de son étendue verticale.
local function topOf(part: BasePart): number
	local cf, size = part.CFrame, part.Size
	local extent = math.abs(cf.RightVector.Y) * size.X + math.abs(cf.UpVector.Y) * size.Y + math.abs(cf.LookVector.Y) * size.Z
	return part.Position.Y + extent / 2
end

-- La SpotLight du vigile : celle du faisceau (lampe en main), sinon la première du modèle.
local function lampOf(model: Model): SpotLight?
	local root = model:FindFirstChild("HumanoidRootPart")
	local beam = if root then root:FindFirstChild(GuardLightCone.BeamName) else nil
	local found = if beam then beam:FindFirstChildWhichIsA("SpotLight") else nil
	if found then
		return found
	end
	for _, inst in model:GetDescendants() do
		if inst:IsA("SpotLight") then
			return inst
		end
	end
	return nil
end

-- Lumières du décor de la Supérette du parcours et pièces taguées NightLight, cherchées une fois par relevé.
local decor: { { light: Light, at: () -> Vector3?, name: string, night: boolean } }? = nil
local decorAt = -math.huge

local function placeOf(light: Instance): () -> Vector3?
	return function(): Vector3?
		local holder = light.Parent
		if holder and holder:IsA("Attachment") then
			return holder.WorldPosition
		elseif holder and holder:IsA("BasePart") then
			return holder.Position
		end
		return nil
	end
end

local function decorLights(now: number): { { light: Light, at: () -> Vector3?, name: string, night: boolean } }
	local known = decor
	if known ~= nil and now - decorAt < 30 then
		return known
	end
	decorAt = now
	local list: { { light: Light, at: () -> Vector3?, name: string, night: boolean } } = {}
	local seen: { [Instance]: boolean } = {}
	local function add(inst: Instance, night: boolean)
		if inst:IsA("Light") and not seen[inst] then
			seen[inst] = true
			local holder = inst.Parent
			table.insert(list, { light = inst, at = placeOf(inst), name = (if holder then holder.Name .. "." else "") .. inst.Name, night = night })
		end
	end
	local store = Course.FindStore()
	if store then
		for _, inst in store:GetDescendants() do
			add(inst, false)
		end
	end
	for _, tagged in CollectionService:GetTagged(NIGHT_TAG) do
		add(tagged, true)
		for _, inst in tagged:GetDescendants() do
			add(inst, true)
		end
	end
	decor = list
	return list
end

function LightDiag.Describe(model: Model, eye: Vector3, look: Vector3, threeD: boolean, player: Player, position: Vector3): (string, boolean, boolean)
	refreshFilter()
	local character = player.Character
	local root = if character then character:FindFirstChild("HumanoidRootPart") else nil
	local humanoid = if character then character:FindFirstChildOfClass("Humanoid") else nil
	local rootHeight = 3
	local headRise = 1.5
	if root and root:IsA("BasePart") and humanoid then
		rootHeight = humanoid.HipHeight + root.Size.Y / 2
		local head = (character :: Model):FindFirstChild("Head")
		if head and head:IsA("BasePart") then
			headRise = head.Position.Y - root.Position.Y
		end
	end
	-- Sol sous le joueur.
	local down = Workspace:Raycast(position, Vector3.new(0, -FLOOR_PROBE, 0), rayParams)
	local floorY = if down then down.Position.Y else position.Y - rootHeight
	local lens = eye.Y - floorY
	local parts: { string } = { string.format("lentille à %.1f studs du sol", lens) }
	-- Le sol sous ses pieds, depuis la lentille.
	local feet = Vector3.new(position.X, floorY + FLOOR_LIFT, position.Z)
	local feetHit = hitBetween(eye, feet)
	-- Dans le faisceau de la SpotLight : sa portée et son angle, en 3D (la lumière, elle, est toujours en 3D).
	local function inBeam(point: Vector3): boolean
		return GuardLightCone.InCone(look, point - eye, true) == true
	end
	local feetLit = feetHit == nil and inBeam(feet)
	if feetHit == nil then
		table.insert(parts, if feetLit then "sol sous ses pieds : joignable depuis la lentille (éclairé directement par la lampe)"
			else "sol sous ses pieds : joignable depuis la lentille mais hors du faisceau (portée ou angle)")
	else
		local blocker = feetHit.Instance
		local top = if blocker:IsA("BasePart") then topOf(blocker) - floorY else 0
		table.insert(parts, string.format("sol sous ses pieds : coupé par %s (dessus à %.1f studs du sol : %s)", blocker:GetFullName(), top,
			if lens > top then "la lentille est plus haute, la lampe passe au-dessus et peut éclairer derrière"
				else "la lentille est plus basse, la lampe ne passe pas au-dessus"))
	end
	-- Le sol autour de lui.
	local lit = 0
	for i = 1, AROUND_POINTS do
		local angle = 2 * math.pi * i / AROUND_POINTS
		local point = feet + Vector3.new(math.cos(angle), 0, math.sin(angle)) * AROUND
		if inBeam(point) and hitBetween(eye, point) == nil then
			lit += 1
		end
	end
	table.insert(parts, string.format("sol autour (%d points à %d studs) : %d éclairé(s) directement", AROUND_POINTS, AROUND, lit))
	-- La tache dessinée par le client, estimée d'ici (mêmes rayons, mêmes hauteurs, même recherche du bord).
	local cone = Guards.LightCone
	local patch = false
	if cone ~= nil then
		local heights = if GuardLightCone.Match() then { rootHeight, rootHeight + headRise, KNEE_HEIGHT } else { rootHeight, rootHeight + headRise }
		local exact = GuardLightCone.Exact()
		local fan = GuardLightCone.Fan(eye, look, floorY, heights, threeD, cone.Rays, cast, exact)
		patch = GuardLightCone.InFan(fan, Vector3.new(eye.X, floorY, eye.Z), Vector3.new(position.X, floorY, position.Z)) == true
		table.insert(parts, string.format("tache dessinée (estimée, %d rayons%s) : %s", #fan, if exact then ", bord des meubles cherché" else "",
			if patch then "SUR LUI (le dessin déborde derrière le meuble)" else "pas sur lui"))
	end
	-- La lampe du vigile.
	local lamp = lampOf(model)
	if lamp then
		table.insert(parts, string.format("lampe : SpotLight %s, ombres %s, intensité %s, portée %s, angle %s%s", lamp.Name, if lamp.Shadows then "demandées" else "non demandées",
			tostring(lamp.Brightness), tostring(lamp.Range), tostring(lamp.Angle), if lamp.Enabled then "" else ", ÉTEINTE"))
	else
		table.insert(parts, "lampe : aucune SpotLight dans le vigile")
	end
	-- Les lumières du décor dont la portée atteint sa place.
	type Reach = { name: string, distance: number, light: Light, night: boolean }
	local reaching: { Reach } = {}
	for _, entry in decorLights(os.clock()) do
		local light = entry.light
		if light.Parent ~= nil and light.Enabled and not light:IsDescendantOf(model) then
			local at = entry.at()
			local range: number = (light :: any).Range
			if at and type(range) == "number" then
				local distance = (at - feet).Magnitude
				if distance <= range then
					table.insert(reaching, { name = entry.name, distance = distance, light = light, night = entry.night })
				end
			end
		end
	end
	table.sort(reaching, function(a: Reach, b: Reach): boolean
		return a.distance < b.distance
	end)
	local named: { string } = {}
	local nights = 0
	for index, entry in reaching do
		if entry.night then
			nights += 1
		end
		if index <= LIGHTS_SHOWN then
			table.insert(named, string.format("%s à %.0f studs (intensité %s, portée %s, %s)", entry.name, entry.distance, tostring(entry.light.Brightness),
				tostring((entry.light :: any).Range), if entry.light.Shadows then "ombres" else "sans ombres"))
		end
	end
	table.insert(parts, string.format("lumières du décor à sa portée : %d%s%s", #reaching, if #named > 0 then " (" .. table.concat(named, " ; ") .. ")" else "",
		if nights > 0 then string.format(", dont %d NightLight", nights) else ""))
	return table.concat(parts, " ; "), feetLit, patch
end

return LightDiag
