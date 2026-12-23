--!nocheck
-- Banc filmease (Cantin 18/12, retour de Clément ; Features.FilmEaseWalls / FilmEaseWallsDev). PASS, VERBOSE et SOURCES
-- posés par run.sh, faux Roblox d'a53 chargé avant (compléments repris de v29qte). Vrais ShelfOpen/CinemaV29Scene,
-- FilmEaseWalls, V29, V29Avant, Reveal/HideShelves, UI/LocalHide, Config et Shared ; vraie v22Land de RevealController,
-- extraite. Attentes en littéraux (0,35 s ; Sine InOut 0,5 à mi-course et 0,1464466 au quart ; film de 1,6 kg : 4,00 s,
-- révélation 2,64 s).
local ON = PASS ~= "off"

---------------------------------------------------------------- compléments du faux Roblox (repris de v29qte)

---------------------------------------------------------------- compléments du faux Roblox
local V2MT = { __type = "Vector2" }
local function v2(x, y)
	return setmetatable({ X = x or 0, Y = y or 0 }, V2MT)
end
V2MT.__index = function(v, k)
	if k == "Magnitude" then
		return math.sqrt(v.X * v.X + v.Y * v.Y)
	end
	return nil
end
V2MT.__add = function(a, b) return v2(a.X + b.X, a.Y + b.Y) end
V2MT.__sub = function(a, b) return v2(a.X - b.X, a.Y - b.Y) end
V2MT.__mul = function(a, b)
	if type(a) == "number" then return v2(a * b.X, a * b.Y) end
	if type(b) == "number" then return v2(a.X * b, a.Y * b) end
	return v2(a.X * b.X, a.Y * b.Y)
end
V2MT.__div = function(a, b) return v2(a.X / b, a.Y / b) end
Vector2.new = v2
Vector2.zero = v2(0, 0)
NumberSequenceKeypoint = NumberSequenceKeypoint or { new = function(t, v, e) return { Time = t, Value = v, Envelope = e } end }
do
	-- CFrame:VectorToWorldSpace (rotation seule), absent du faux d'a53.
	local mt = getmetatable(CFrame.new(0, 0, 0))
	local index = mt.__index
	mt.__index = function(c, k)
		if k == "VectorToWorldSpace" then
			return function(self, v)
				return self * v - self.Position
			end
		end
		return index(c, k)
	end
end
PLAYED = {}
Methods.Play = function(self)
	table.insert(PLAYED, { t = now(), name = self.Name, volume = self.Volume, id = self.SoundId, parent = self.Parent and self.Parent.Name })
	self.IsPlaying = true
end
Methods.Stop = function(self) self.IsPlaying = false end
Methods.GetScale = function(self) return rawget(self, "_scale") or 1 end
Methods.ScaleTo = function(self, s)
	local old = rawget(self, "_scale") or 1
	local f = s / old
	local pivot = Methods.GetPivot(self)
	for _, d in self:GetDescendants() do
		if d:IsA("BasePart") then
			local offset = pivot:ToObjectSpace(d.CFrame)
			d.Size = d.Size * f
			d.CFrame = pivot * (CFrame.new(offset.Position * f) * offset.Rotation)
		end
	end
	rawset(self, "_scale", s)
end
do
	-- Une copie garde l'échelle de son gabarit (Model:GetScale), comme Roblox.
	local clone = Methods.Clone
	Methods.Clone = function(self)
		local copy = clone(self)
		if copy ~= nil and rawget(self, "_scale") ~= nil then
			rawset(copy, "_scale", rawget(self, "_scale"))
		end
		return copy
	end
end

-- (repris de v22hote) OverlapParams et GetPartBoundsInBox (séparation des axes, boîtes orientées ; pièces CanQuery seulement).
OverlapParams = { new = function() return { FilterType = "Enum.RaycastFilterType.Exclude", FilterDescendantsInstances = {} } end }
local function excludedBy(part, list)
	for _, inst in list do
		if inst ~= nil and (part == inst or part:IsDescendantOf(inst)) then
			return true
		end
	end
	return false
end
Methods.GetPartBoundsInBox = function(self, cf, size, params)
	local out = {}
	local axes = { cf.RightVector, cf.UpVector, cf.LookVector }
	local half = { size.X / 2, size.Y / 2, size.Z / 2 }
	for _, p in Workspace:GetDescendants() do
		if p:IsA("BasePart") and p.CanQuery ~= false and not excludedBy(p, params.FilterDescendantsInstances or {}) then
			local c, s = p.CFrame.Position, p.Size
			local b = { s.X / 2, s.Y / 2, s.Z / 2 }
			local d = c - cf.Position
			local separated = false
			for _, n in { Vector3.new(1, 0, 0), Vector3.new(0, 1, 0), Vector3.new(0, 0, 1), axes[1], axes[2], axes[3] } do
				local ra = 0
				for k = 1, 3 do
					ra += math.abs(n:Dot(axes[k])) * half[k]
				end
				local rb = math.abs(n.X) * b[1] + math.abs(n.Y) * b[2] + math.abs(n.Z) * b[3]
				if math.abs(d:Dot(n)) > ra + rb then
					separated = true
					break
				end
			end
			if not separated then
				table.insert(out, p)
			end
		end
	end
	return out
end

-- Arbre du jeu : Shared, Controllers/ShelfOpen (CinemaV29Scene, FilmEaseWalls, V29, V29Avant), Reveal/HideShelves, UI/LocalHide.
local sharedRoot = folder(ReplicatedStorage, "Shared")
local dirs = { [""] = sharedRoot }
local function dirFor(path)
	if dirs[path] then
		return dirs[path]
	end
	local parentPath, name = string.match(path, "^(.-)/?([^/]+)$")
	local f = folder(dirFor(parentPath), name)
	dirs[path] = f
	return f
end
for key in SOURCES do
	local rest = string.match(key, "^shared/(.+)%.luau$")
	if rest then
		local dir, name = string.match(rest, "^(.-)/?([^/]+)$")
		moduleScript(dirFor(dir), name, key)
	end
end
local function sharedModule(path)
	local current = sharedRoot
	for segment in string.gmatch(path, "[^/]+") do
		current = current:FindFirstChild(segment)
	end
	return requireModule(current, "client")
end
local controllers = folder(folder(folder(StarterPlayer, "StarterPlayerScripts"), "Client"), "Controllers")
local shelfOpen = folder(controllers, "ShelfOpen")
local sceneModule = moduleScript(shelfOpen, "CinemaV29Scene", "client/Controllers/ShelfOpen/CinemaV29Scene.luau")
local easeModule = moduleScript(shelfOpen, "FilmEaseWalls", "client/Controllers/ShelfOpen/FilmEaseWalls.luau")
local v29Folder = folder(shelfOpen, "V29")
for _, name in { "Rendu", "PartitionArcade", "Sons", "CadranPC" } do
	moduleScript(v29Folder, name, `client/Controllers/ShelfOpen/V29/{name}.luau`)
end
local avantFolder = folder(shelfOpen, "V29Avant")
for _, name in { "Rendu", "PartitionArcade" } do
	moduleScript(avantFolder, name, `client/Controllers/ShelfOpen/V29Avant/{name}.luau`)
end
moduleScript(folder(controllers, "Reveal"), "HideShelves", "client/Controllers/Reveal/HideShelves.luau")
local localHideModule = moduleScript(folder(controllers, "UI"), "LocalHide", "client/Controllers/UI/LocalHide.luau")
SOURCES["banc/probe"] = "return game"
local clientGame = requireModule(moduleScript(folder(ReplicatedStorage, "Banc"), "Probe", "banc/probe"), "client")
local localPlayer = make("Player", { Name = "Ouvreur", UserId = 1 }, Players)
make("PlayerGui", { Name = "PlayerGui" }, localPlayer)
local character = make("Model", { Name = "Ouvreur" }, Workspace)
local humanoid = make("Humanoid", { Name = "Humanoid" }, character)
make("Part", { Name = "HumanoidRootPart", Size = Vector3.new(2, 2, 1), CFrame = CFrame.new(60, 3, 0) }, character)
make("Part", { Name = "Head", Size = Vector3.new(1, 1, 1), CFrame = CFrame.new(60, 4.5, 0) }, character)
-- Un membre du perso sur la ligne caméra → colis (le perso n'est jamais caché par les murs).
local limb = make("Part", { Name = "Torso", Size = Vector3.new(0.5, 4, 4), CFrame = CFrame.new(42.8, 2, 0) }, character)
localPlayer.Character = character
local playersService = setmetatable({ LocalPlayer = localPlayer, GetPlayers = function() return { localPlayer } end }, { __index = Players })
local lighting = folder(ReplicatedStorage, "FauxLighting")
local extra = { Players = playersService, Lighting = lighting }
local oldGetService = clientGame.GetService
clientGame.GetService = function(self, name)
	return extra[name] or oldGetService(self, name)
end
-- Priorités du rendu (Enum.RenderPriority.Camera = 200 en vrai) ; BindToRenderStep du faux ne fait rien : le banc
-- joue lui-même les deux pas du retour (Before, After), dans l'ordre du moteur.
rawset(Enum, "RenderPriority", { Camera = { Value = 200 }, Last = { Value = 2000 } })
local CAMERA_HOME = CFrame.new(0, 10, 20)
local camera = make("Camera", { Name = "Camera", ViewportSize = Vector2.new(1280, 720), CFrame = CAMERA_HOME, FieldOfView = 70, CameraType = "Enum.CameraType.Custom", CameraSubject = humanoid }, Workspace)
Workspace.CurrentCamera = camera

-- Assets : colis BOX_<Rareté> et BOX_Z2_<Rareté> (Body, Lid), un modèle par objet du catalogue (2 × 3 × 1 studs).
local Items = sharedModule("Config/Items")
local assets = folder(ReplicatedStorage, "Assets")
local boxes = folder(assets, "Boxes")
local function makeBox(name)
	local box = make("Model", { Name = name }, boxes)
	local body = make("Part", { Name = "Body", Size = Vector3.new(2.6, 1.8, 1.5), CFrame = CFrame.new(0, 0.9, 0) }, box)
	local lid = make("Model", { Name = "Lid" }, box)
	lid.PrimaryPart = make("Part", { Name = "LidTop", Size = Vector3.new(2.6, 0.2, 1.5), CFrame = CFrame.new(0, 1.9, 0) }, lid)
	box.PrimaryPart = body
	return box
end
for _, r in { "Common", "Uncommon", "Rare", "Epic", "Legendary", "Mythic", "Secret" } do
	makeBox("BOX_" .. r)
	makeBox("BOX_Z2_" .. r)
end
local itemsFolder = folder(assets, "Items")
for _, item in Items.List do
	if itemsFolder:FindFirstChild(item.Asset) == nil then
		local m = make("Model", { Name = item.Asset }, itemsFolder)
		m.PrimaryPart = make("Part", { Name = "Mesh", Size = Vector3.new(2, 3, 1), CFrame = CFrame.new(0, 1.5, 0) }, m)
	end
end

local FEATURES = sharedModule("Config/Features")
local Scene = requireModule(sceneModule, "client")
local Ease = requireModule(easeModule, "client")
local LocalHide = requireModule(localHideModule, "client")
local RC = SOURCES["client/Controllers/RevealController.luau"]
local FX = folder(Workspace, "_RevealFX")

-- Le magasin (pied du colis en (40, 0, 0), allée vers +X : la caméra du film est vers x ≈ 46 à 49, elle regarde vers −X).
local STORE = make("Model", { Name = "STORE_Z2_NavireSud" }, Workspace)
STORE:SetAttribute("Zone", 2)
local SHELF_BOX = make("Part", { Name = "ShelfBox", Size = Vector3.new(2, 2, 2), CFrame = CFrame.new(40, 3, -6) }, STORE)
SHELF_BOX:SetAttribute("BoxModelZone", 2)
local FLOOR = make("Part", { Name = "Sol", Size = Vector3.new(60, 1, 60), CFrame = CFrame.new(40, -0.5, 0) }, STORE)
-- Mur du magasin : CanQuery coupé (comme beaucoup de murs des zones 2 et 4 : le rayon ne le voit pas), un peu teinté,
-- avec une affiche (décalque) ; trop grand pour être un meuble (HideShelves : 12 studs de haut au plus).
local WALL = make("Part", { Name = "Mur", Size = Vector3.new(0.5, 14, 20), CFrame = CFrame.new(43.2, 7, 0), CanQuery = false, CanCollide = false, Transparency = 0.2 }, STORE)
local POSTER = make("Decal", { Name = "Affiche", LocalTransparencyModifier = 0 }, WALL)
-- Mur hors du magasin (interrogeable : trouvé par le rayon).
local OUTSIDE = make("Part", { Name = "MurRue", Size = Vector3.new(0.5, 14, 20), CFrame = CFrame.new(45.2, 7, 0) }, Workspace)
-- Panneau déjà caché en local par un autre système (0,4) : jamais pris, jamais remis.
local OTHER = make("Part", { Name = "PanneauAutre", Size = Vector3.new(0.2, 14, 20), CFrame = CFrame.new(44.9, 7, 0), LocalTransparencyModifier = 0.4 }, STORE)
-- Vitre transparente (0,8) : ne cache pas la vue.
local GLASS = make("Part", { Name = "Window", Size = Vector3.new(0.2, 14, 20), CFrame = CFrame.new(44.6, 7, 0), Transparency = 0.8 }, STORE)
-- Vigile (PNJ avec Humanoid) dans le magasin, CanQuery coupé (seul le test du segment le voit).
local GUARD = make("Model", { Name = "Vigile" }, STORE)
make("Humanoid", { Name = "Humanoid" }, GUARD)
local GUARD_PART = make("Part", { Name = "Corps", Size = Vector3.new(0.5, 3, 3), CFrame = CFrame.new(42.4, 1.5, 0), CanQuery = false }, GUARD)
-- Débris de la casse (dossier StoreSmash_<id> de StoreSmashController).
local SMASH = folder(Workspace, "StoreSmash_R1")
local DEBRIS = make("Part", { Name = "Eclat", Size = Vector3.new(0.5, 3, 3), CFrame = CFrame.new(42, 1.5, 0) }, SMASH)
-- Meuble (HideShelves le cache, jamais cette séance).
local GONDOLA = make("Model", { Name = "Gondole_1" }, STORE)
local GONDOLA_PART = make("Part", { Name = "Etagere", Size = Vector3.new(1, 4, 3), CFrame = CFrame.new(44, 2, 0) }, GONDOLA)
local BASE = CFrame.lookAt(Vector3.new(40, 0, 0), Vector3.new(41, 0, 0))
local NEVER = { limb, GUARD_PART, DEBRIS, FLOOR, SHELF_BOX, GLASS }

local function hidden(part)
	return LocalHide.Holders(part) > 0
end
local function sceneHeld()
	local n = 0
	for _, d in FX:GetDescendants() do
		if d:IsA("BasePart") and LocalHide.Holders(d) > 0 then
			n += 1
		end
	end
	return n
end
local function neverTaken(tag, furnitureFree)
	local taken = {}
	for _, part in NEVER do
		if hidden(part) or part.LocalTransparencyModifier ~= 0 then
			table.insert(taken, part.Name)
		end
	end
	check(#taken == 0 and sceneHeld() == 0 and (furnitureFree == true or not hidden(GONDOLA_PART)) and OTHER.LocalTransparencyModifier == 0.4 and not hidden(OTHER),
		`{tag} : joueur, vigile, débris, sol, colis du rayon, vitre, objet et colis du film jamais cachés ; meuble laissé à HideShelves ; pièce cachée ailleurs (0,4) intacte (pris : {table.concat(taken, ", ")})`)
end
local function restored(tag)
	check(not hidden(WALL) and WALL.LocalTransparencyModifier == 0 and POSTER.LocalTransparencyModifier == 0 and not hidden(OUTSIDE) and OUTSIDE.LocalTransparencyModifier == 0,
		`{tag} : murs et affiche remis exactement (0)`)
	check(WALL.Transparency == 0.2 and WALL.CanCollide == false and WALL.CanQuery == false and WALL.Parent == STORE and OUTSIDE.Transparency == 0 and OUTSIDE.CanCollide == true,
		`{tag} : la map n'est pas modifiée (Transparency, collisions, CanQuery, parent)`)
end

local function optionsFor(kg, over)
	local input = {
		ItemId = "Z2_Kraken",
		Weight = kg,
		Effect = "",
		Plan = { Steps = { { Rarity = "Rare" } }, Odds = 10000, Luck = 2 },
		Scale = nil,
		Base = BASE,
		Store = STORE,
		Exclude = { SHELF_BOX, character },
		ShelfBox = SHELF_BOX,
		Folder = FX,
		Reduced = false,
	}
	for k, v in over or {} do
		input[k] = v
	end
	local ok, options, why = pcall(Scene.Options, input)
	if not ok or options == nil then
		print("ERREUR Options : " .. tostring(if ok then why else options))
	end
	return if ok then options else nil
end
-- Départ d'un film comme RevealController.beginV22 : caméra du joueur prise (Scriptable), à sa place.
local function start(options)
	camera.CameraType = "Enum.CameraType.Scriptable"
	camera.CFrame = CAMERA_HOME
	camera.FieldOfView = 70
	return Scene.Start(options)
end
local function giveBack()
	camera.CameraType = "Enum.CameraType.Custom"
	camera.CFrame = CAMERA_HOME
	camera.FieldOfView = 70
end
local function pos(cf)
	return cf.Position
end
local function vclose(a, b, eps)
	return (a - b).Magnitude <= (eps or 1e-6)
end
local function soundTimes(from)
	local out = {}
	for i = from + 1, #PLAYED do
		table.insert(out, string.format("%.4f %s", PLAYED[i].t - PLAYED[from + 1].t, PLAYED[i].name))
	end
	return table.concat(out, "|")
end

---------------------------------------------------------------- A. interrupteur et courbe
section("A. interrupteur (" .. PASS .. ") et courbe")
check(FEATURES.FilmEaseWalls == ON and FEATURES.FilmEaseWallsDev == ON, "FilmEaseWalls et FilmEaseWallsDev = " .. tostring(ON))
check(Ease.Enabled() == ON, "FilmEaseWalls.Enabled() = " .. tostring(ON) .. " (jeu DEV)")
check(Ease.Time == 0.35, "durée d'un fondu : 0,35 s")
check(Ease.Ease(0) == 0 and Ease.Ease(1) == 1 and near(Ease.Ease(0.5), 0.5, 1e-12), "Sine InOut : 0 au départ, 1 à l'arrivée, 0,5 à mi-course")
check(near(Ease.Ease(0.25), 0.1464466094, 1e-9) and near(Ease.Ease(0.75), 0.8535533906, 1e-9), "Sine InOut : 0,1464 au quart (départ en douceur), 0,8536 aux trois quarts (arrivée en douceur)")
check(Ease.Ease(-1) == 0 and Ease.Ease(2) == 1, "bornée hors de [0, 1]")

---------------------------------------------------------------- B. référence : le même film sans fondu (options.ease coupé)
section("B. référence : le film tel qu'il est aujourd'hui")
local ref = {}
do
	local options = optionsFor(1.6)
	options.ease = false
	local p0 = #PLAYED
	local t0 = now()
	local state = start(options)
	ref.cf0, ref.fov0 = camera.CFrame, camera.FieldOfView
	advance(0.0875, 0.0875)
	ref.cfQ, ref.fovQ = camera.CFrame, camera.FieldOfView
	advance(0.0875, 0.0875)
	ref.cf1, ref.fov1 = camera.CFrame, camera.FieldOfView
	advance(0.225, 0.225)
	ref.cf2, ref.fov2 = camera.CFrame, camera.FieldOfView
	ref.duration, ref.reveal = options.session.duration, options.session.reveal
	while not state.fini and now() - t0 < 10 do
		advance(1 / 30)
	end
	ref.endT = now() - t0
	ref.sounds = soundTimes(p0)
	check(near(ref.duration, 4.00, 1e-9) and ref.reveal == 2.64, `référence : film de 4,00 s, révélation à 2,64 s (lu {ref.duration}, {ref.reveal})`)
	check(state.easeOut == nil and vclose(pos(camera.CFrame), pos(CAMERA_HOME)) and camera.FieldOfView == 70, "référence : coupe sèche à la fin (caméra d'avant rendue par le film)")
	check(not hidden(WALL) and not hidden(OUTSIDE), "référence : aucun mur caché")
	giveBack()
	advance(0.5) -- fondu de sortie des meubles de HideShelves (0,3 s), puis sa boucle s'arrête
end

---------------------------------------------------------------- C. entrée en fondu
local idle = HEARTBEAT:ConnectionCount()
local options = optionsFor(1.6)
local p0 = #PLAYED
local t0 = now()
local rays0 = RAYCASTS
local state = start(options)
local firstRays = RAYCASTS - rays0
if ON then
	section("C. entrée en fondu depuis la caméra du joueur")
	check(options.ease == true and options.walls ~= nil and options.handed == false, "film sans crochetage : fondus et murs, entrée en fondu")
	check(vclose(pos(camera.CFrame), pos(CAMERA_HOME)) and camera.FieldOfView == 70, "première image : encore la caméra du joueur (place, champ de vision 70)")
	advance(0.0875, 0.0875)
	local quarter = pos(CAMERA_HOME) + (pos(ref.cfQ) - pos(CAMERA_HOME)) * 0.1464466094
	check(vclose(pos(camera.CFrame), quarter, 1e-6) and near(camera.FieldOfView, 70 + (ref.fovQ - 70) * 0.1464466094, 1e-6),
		`à 0,0875 s (le quart) : 14,6 % du chemin seulement (départ en douceur, lu {pos(camera.CFrame)})`)
	advance(0.0875, 0.0875)
	local mid = pos(CAMERA_HOME) + (pos(ref.cf1) - pos(CAMERA_HOME)) * 0.5
	check(vclose(pos(camera.CFrame), mid, 1e-6) and near(camera.FieldOfView, 70 + (ref.fov1 - 70) * 0.5, 1e-9),
		`à 0,175 s : à mi-chemin du plan du film (Sine InOut 0,5), place et champ de vision (lu {pos(camera.CFrame)}, {camera.FieldOfView})`)
	advance(0.225, 0.225)
	check(vclose(pos(camera.CFrame), pos(ref.cf2), 1e-9) and near(camera.FieldOfView, ref.fov2, 1e-9), "à 0,40 s : exactement le plan du film (le fondu est fini)")
else
	section("C. coupé : coupe sèche à l'entrée")
	check(options.ease == false and options.walls == nil, "coupé : ni fondu ni murs")
	check(vclose(pos(camera.CFrame), pos(ref.cf0), 1e-9) and camera.FieldOfView == ref.fov0, "coupé : première image = le plan du film, comme avant")
	advance(0.0875, 0.0875)
	check(vclose(pos(camera.CFrame), pos(ref.cfQ), 1e-9), "coupé : à 0,0875 s le plan du film")
	advance(0.0875, 0.0875)
	advance(0.225, 0.225)
	check(vclose(pos(camera.CFrame), pos(ref.cf2), 1e-9), "coupé : à 0,40 s le plan du film")
end

---------------------------------------------------------------- D. murs pendant le film
section("D. murs entre la caméra et le colis")
advance(0.6)
if ON then
	check(hidden(WALL) and WALL.LocalTransparencyModifier == 1 and POSTER.LocalTransparencyModifier == 1, "mur du magasin (CanQuery coupé) caché en local, son affiche aussi")
	check(hidden(OUTSIDE) and OUTSIDE.LocalTransparencyModifier == 1, "mur hors du magasin (trouvé par le rayon) caché en local")
	check(GONDOLA_PART.LocalTransparencyModifier > 0, "meuble caché par Reveal/HideShelves, comme avant")
	neverTaken("pendant le film")
	local before = RAYCASTS
	advance(1 / 30)
	local perFrame = RAYCASTS - before
	check(perFrame > 0 and perFrame <= 18, `coût : {perFrame} lancer(s) de rayon par image (au plus 3 lignes × 6)`)
else
	check(not hidden(WALL) and WALL.LocalTransparencyModifier == 0 and not hidden(OUTSIDE), "coupé : aucun mur caché")
	local before = RAYCASTS
	advance(1 / 30)
	check(RAYCASTS == before and firstRays == 0, "coupé : aucun lancer de rayon")
end

---------------------------------------------------------------- E. durée, instants et sons inchangés ; fin
section("E. durée, révélation et sons inchangés ; fin du film")
check(near(options.session.duration, 4.00, 1e-9) and options.session.reveal == 2.64 and state.duree == options.session.duration, "film de 4,00 s, révélation à 2,64 s, comme la référence")
local last = nil
while not state.fini and now() - t0 < 10 do
	last = { cf = camera.CFrame, fov = camera.FieldOfView }
	advance(1 / 30)
end
check(near(now() - t0, ref.endT, 1e-9), `le film finit à la même image que la référence ({now() - t0} s)`)
check(soundTimes(p0) == ref.sounds and #ref.sounds > 0, "mêmes sons aux mêmes instants que la référence")
-- v22Land (vraie, extraite) : RevealDone puis finish ; la caméra d'avant n'est reposée que sans retour en fondu.
local function extract(text, name)
	local s = string.find(text, "\nlocal function " .. name .. "(", 1, true)
	assert(s, "fonction " .. name .. " introuvable")
	local e = string.find(text, "\nend\n", s, true)
	return string.sub(text, s + 1, e + 4)
end
local landed = 0
local v22Land = assert(loadstring("local net, Workspace, finish = ...\nlocal doneSent = 0\n" .. extract(RC, "v22Land") .. "return v22Land\n", "=v22Land"))(
	nil, Workspace, function() landed += 1 end)
if ON then
	check(state.fini == true and state.easeOut == true and Ease.GetState().Active == true, "fin normale : retour en fondu commencé")
	local lastCf, lastFov = camera.CFrame, camera.FieldOfView
	check(not vclose(pos(lastCf), pos(CAMERA_HOME), 1) and lastFov ~= 70, "l'image montre encore le dernier plan du film (pas la caméra d'avant)")
	check(hidden(WALL) and hidden(OUTSIDE), "murs gardés cachés pendant le retour")
	-- Pas encore rendue (Scriptable) : le dernier plan est gardé.
	Ease.Before()
	Ease.After(1 / 60)
	check(vclose(pos(camera.CFrame), pos(lastCf), 1e-9) and camera.FieldOfView == lastFov, "caméra pas encore rendue : dernier plan gardé")
	-- RevealController.v22Land : rien n'écrit la caméra d'avant (le retour la donne à la caméra du jeu).
	v22Land({ hostFix = true, cameraTaken = true, blendFrom = CAMERA_HOME, v22 = state, doneSent = true })
	check(landed == 1 and vclose(pos(camera.CFrame), pos(lastCf), 1e-9), "v22Land pendant le retour : caméra laissée au retour, scène finie")
	camera.CameraType = "Enum.CameraType.Custom" -- giveCamera
	Ease.Before()
	check(vclose(pos(camera.CFrame), pos(CAMERA_HOME), 1e-9) and camera.FieldOfView == 70, "avant la caméra du jeu : son CFrame d'avant le film et son champ de vision (70) lui sont rendus")
	local OWN = CFrame.new(2, 12, 18)
	camera.CFrame = OWN -- la caméra du jeu calcule
	Ease.After(0.175)
	check(vclose(pos(camera.CFrame), pos(lastCf) + (pos(OWN) - pos(lastCf)) * 0.5, 1e-6) and near(camera.FieldOfView, lastFov + (70 - lastFov) * 0.5, 1e-9),
		"à 0,175 s du retour : à mi-chemin du dernier plan vers la caméra du jeu (Sine InOut 0,5)")
	Ease.Before()
	check(vclose(pos(camera.CFrame), pos(OWN), 1e-9) and camera.FieldOfView == 70, "image suivante : la caméra du jeu repart de son propre CFrame (pas du mélange)")
	local OWN2 = CFrame.new(3, 12, 18)
	camera.CFrame = OWN2
	Ease.After(0.2)
	check(Ease.GetState().Active == false and vclose(pos(camera.CFrame), pos(OWN2), 1e-9) and camera.FieldOfView == 70, "à 0,375 s : retour fini, l'image est celle de la caméra du jeu")
	restored("fin du retour")
	neverTaken("fin du retour")
else
	check(state.fini == true and state.easeOut == nil and Ease.GetState().Active == false, "coupé : aucun retour en fondu")
	check(vclose(pos(camera.CFrame), pos(CAMERA_HOME), 1e-9) and camera.FieldOfView == 70, "coupé : coupe sèche vers la caméra d'avant")
	camera.CFrame = CFrame.new(9, 9, 9)
	v22Land({ hostFix = true, cameraTaken = true, blendFrom = CAMERA_HOME, v22 = state, doneSent = true })
	check(landed == 1 and vclose(pos(camera.CFrame), pos(CAMERA_HOME), 1e-9), "coupé : v22Land repose la caméra d'avant, comme avant")
end
advance(0.5) -- fondu de sortie des meubles de HideShelves
check(HEARTBEAT:ConnectionCount() == idle, "aucun pas d'image laissé branché")
giveBack()

---------------------------------------------------------------- F. annulations
section("F. annulations")
do
	local o = optionsFor(1.6)
	local s = start(o)
	advance(1)
	if ON then
		check(hidden(WALL) and hidden(OUTSIDE), "film en cours : murs cachés")
	end
	Scene.Stop(s)
	check(s.fini == true and s.easeOut == nil and Ease.GetState().Active == false and vclose(pos(camera.CFrame), pos(CAMERA_HOME), 1e-9) and camera.FieldOfView == 70,
		"arrêt (mort, départ, nouvelle cinématique) : coupe sèche, caméra d'avant rendue, aucun retour en fondu")
	restored("arrêt du film")
	giveBack()
end
if ON then
	-- Nouvelle ouverture pendant le retour (RevealController.begin → CinemaV29Scene.EndEase), caméra pas encore rendue.
	local o = optionsFor(1.6)
	local s = start(o)
	advance(4.2)
	check(s.easeOut == true and Ease.GetState().Active == true and hidden(WALL), "film fini : retour en cours, murs cachés")
	Scene.EndEase()
	check(Ease.GetState().Active == false and vclose(pos(camera.CFrame), pos(CAMERA_HOME), 1e-9) and camera.FieldOfView == 70, "nouvelle ouverture : retour fini d'un coup, caméra d'avant posée")
	restored("nouvelle ouverture pendant le retour")
	check(string.find(RC, "endReturn() -- f70c4 : un retour au jeu encore en cours finit d'un coup (caméra du jeu rendue avant d'être reprise)\n\t\tif CinemaV29Scene then\n\t\t\tpcall(CinemaV29Scene.EndEase)", 1, true) ~= nil,
		"RevealController.begin : un retour du film en cours finit avant une nouvelle ouverture")
	giveBack()
	-- Une autre caméra scriptée prend la main pendant le retour : fin sans écrire la caméra.
	o = optionsFor(1.6)
	s = start(o)
	advance(4.2)
	camera.CameraType = "Enum.CameraType.Custom"
	Ease.Before()
	camera.CFrame = CFrame.new(5, 5, 5)
	Ease.After(0.05)
	camera.CameraType = "Enum.CameraType.Scriptable"
	local OTHER_CAM = CFrame.new(7, 7, 7)
	camera.CFrame = OTHER_CAM
	Ease.Before()
	Ease.After(0.05)
	check(Ease.GetState().Active == false and vclose(pos(camera.CFrame), pos(OTHER_CAM), 1e-9), "autre caméra scriptée pendant le retour : le retour s'arrête sans écrire la caméra")
	restored("autre caméra scriptée")
	giveBack()
	-- Caméra jamais rendue : au plus HoldMax (0,5 s), puis la caméra d'avant.
	o = optionsFor(1.6)
	s = start(o)
	advance(4.2)
	Ease.After(0.3)
	check(Ease.GetState().Active == true, "caméra pas rendue : dernier plan gardé (0,3 s)")
	Ease.After(0.3)
	check(Ease.GetState().Active == false and vclose(pos(camera.CFrame), pos(CAMERA_HOME), 1e-9), "caméra pas rendue au bout de 0,5 s : caméra d'avant posée, retour fini")
	restored("caméra jamais rendue")
	-- Mort pendant le retour.
	giveBack()
	o = optionsFor(1.6)
	s = start(o)
	advance(4.2)
	humanoid.Died:Fire()
	check(Ease.GetState().Active == false, "mort pendant le retour : fini tout de suite")
	restored("mort pendant le retour")
	giveBack()
end

---------------------------------------------------------------- G. après un crochetage V29 : aucun fondu d'entrée
section("G. film après un crochetage V29")
do
	local o = optionsFor(1.6, { Qte = true, PickScale = 1.32, Crate = boxes:FindFirstChild("BOX_Z2_Rare") })
	local s = start(o)
	check(o.handed == true, "film qui suit un crochetage V29 : marqué (handed)")
	check(not vclose(pos(camera.CFrame), pos(CAMERA_HOME), 1) and camera.FieldOfView ~= 70, "première image : le plan du film tout de suite (même plan que le crochetage, pas de fondu)")
	Scene.Stop(s)
	restored("fin du film après crochetage")
	giveBack()
end

---------------------------------------------------------------- H. crochetage V29 : entrée en fondu, murs, fermeture
section("H. crochetage V29")
do
	camera.CameraType = "Enum.CameraType.Scriptable"
	local pick = Scene.PickStart({ Base = BASE, ShelfBox = SHELF_BOX, Rarity = "Rare", Luck = 2, Scale = nil, Zone = 2, Folder = FX, Reduced = false, Store = STORE, Exclude = { SHELF_BOX, character } })
	check(pick ~= nil, "crochetage V29 commencé")
	if ON then
		check(vclose(pos(camera.CFrame), pos(CAMERA_HOME), 1e-9) and camera.FieldOfView == 70, "première image du crochetage : encore la caméra du joueur")
		advance(0.175, 0.175)
		check(near(camera.FieldOfView, 70 + (44 - 70) * 0.5, 1e-9), `à 0,175 s : champ de vision à mi-chemin de 70 vers 44 (lu {camera.FieldOfView})`)
		advance(0.225, 0.225)
		check(camera.FieldOfView == 44, "à 0,40 s : le plan du crochetage de Clément (champ de vision 44)")
		advance(0.5)
		check(hidden(WALL) and hidden(OUTSIDE), "crochetage : murs entre la caméra et le colis cachés")
		neverTaken("crochetage", true) -- pas de HideShelves au crochetage : le meuble qui cache le colis peut être pris
	else
		check(camera.FieldOfView == 44, "coupé : le plan du crochetage tout de suite (champ de vision 44)")
		advance(1)
		check(not hidden(WALL), "coupé : aucun mur caché")
	end
	Scene.PickStop(pick)
	restored("fin du crochetage")
	advance(0.5) -- fondu de sortie des meubles de HideShelves (0,3 s), puis sa boucle s'arrête
	check(HEARTBEAT:ConnectionCount() == idle, "crochetage fermé : aucun pas d'image laissé branché")
	giveBack()
end

---------------------------------------------------------------- I. RevealController : le crochetage reçoit le magasin et les exclus
section("I. RevealController")
check(string.find(RC, "\t\tStore = store, -- Cantin 18/12 (FilmEaseWalls) : murs entre la caméra et le colis cachés en local\n\t\tExclude = { shelfBox, localPlayer.Character } :: { any },", 1, true) ~= nil,
	"beginV29Pick : magasin, colis du rayon et perso donnés au crochetage V29")

---------------------------------------------------------------- J. vidéo de Cantin (18/12) : fond de STORE_Z6_Sparte
-- « animation toujours cachée par les murs » : ouverture au pied du présentoir 8 de Sparte (Z6), Hermes' Winged Sandals
-- (Rare, 4,5 × 2,62 × 3,27 studs), 1 040 kg ; pendant la montée du poids la caméra du film recule à travers le mur du
-- fond et entre dans les collines de Map/Zone_6/Retouches_03/Cotes (CanQuery coupé, hors du modèle du magasin). Géométrie
-- réelle relevée dans la place DEV (sparte-z6.luau). Oracle indépendant : pavés de la géométrie traversés par la ligne
-- caméra → point visé (caméra dedans comprise), pièces visibles seulement (Transparency et LocalTransparencyModifier < 0,5).
section("J. film au fond de Sparte (Z6) : collines hors du magasin")
do
	giveBack()
	local herm = itemsFolder:FindFirstChild("ITM_Z6_SandalesDHermes")
	herm.PrimaryPart.Size = Vector3.new(4.5, 2.618, 3.272)
	herm.PrimaryPart.CFrame = CFrame.new(0, 1.309, 0)
	local map = folder(Workspace, "Map")
	local zone = folder(map, "Zone_6")
	local sparte = make("Model", { Name = "STORE_Z6_Sparte" }, zone)
	sparte:SetAttribute("Zone", 6)
	local nodes = { [""] = zone, STORE_Z6_Sparte = sparte }
	local function nodeFor(path)
		if nodes[path] == nil then
			local parentPath, name = string.match(path, "^(.-)%.?([^%.]+)$")
			nodes[path] = folder(nodeFor(parentPath), name)
		end
		return nodes[path]
	end
	local parts, byName = {}, {}
	for _, r in SPARTE_Z6 do
		local path, _, cq, cc, tr, px, py, pz, rx, ry, rz, sx, sy, sz = table.unpack(r)
		local parentPath, name = string.match(path, "^(.-)%.([^%.]+)$")
		local cf = CFrame.new(px, py, pz) * CFrame.Angles(0, ry, 0) * CFrame.Angles(rx, 0, 0) * CFrame.Angles(0, 0, rz)
		local p = make("Part", { Name = name, Size = Vector3.new(sx, sy, sz), CFrame = cf, CanQuery = cq, CanCollide = cc, Transparency = tr }, nodeFor(parentPath))
		parts[p] = path
		byName[path] = p
	end
	local HILL = byName["Retouches_03.Cotes.ColS3_A_VN"]
	local GROUND = { byName["Sol.Dalle_Sol"], byName["Sol.Herbe_7"], byName["Sol.Herbe_11"], byName["Sol.Herbe_5"], byName["STORE_Z6_Sparte.Floor"] }
	-- Le colis au sol : 4,5 studs devant le présentoir 8 (ShelfSlot_08 en (1121,917 ; 1,8 ; −136,525), face −Z), Unbox.Place.
	local point = Vector3.new(1121.917, 0.45, -141.025)
	local base = CFrame.lookAt(point, point + Vector3.new(0, 0, -1))
	local shelfBox = make("Part", { Name = "ShelfBox", Size = Vector3.new(2, 2, 2), CFrame = CFrame.new(1121.917, 3, -136.525) }, sparte)
	local function inside(part, at)
		local o = part.CFrame:PointToObjectSpace(at)
		local h = part.Size / 2
		return math.abs(o.X) <= h.X and math.abs(o.Y) <= h.Y and math.abs(o.Z) <= h.Z
	end
	local function crossed(part, a, b)
		local o = part.CFrame:PointToObjectSpace(a)
		local d = part.CFrame:PointToObjectSpace(b) - o
		local h = part.Size / 2
		local t0, t1 = 0, 1
		for _, k in { "X", "Y", "Z" } do
			local oa, da, ha = o[k], d[k], h[k]
			if math.abs(da) < 1e-9 then
				if oa < -ha or oa > ha then
					return false
				end
			else
				local x, y = (-ha - oa) / da, (ha - oa) / da
				if x > y then
					x, y = y, x
				end
				t0, t1 = math.max(t0, x), math.min(t1, y)
				if t0 > t1 then
					return false
				end
			end
		end
		return true
	end
	local o = optionsFor(1040, { ItemId = "Z6_SandalesDHermes", Base = base, Store = sparte, Exclude = { shelfBox, character }, ShelfBox = shelfBox })
	local mass = 0
	local pose = o.view.onPose
	o.view.onPose = function(sample)
		mass = sample.shownMass or mass
		return pose(sample)
	end
	local s = start(o)
	local t0 = now()
	local inHill, blockedFrames, firstBlock, heldMax, hillHidden = 0, 0, nil, 0, false
	local inHillMass = {}
	local raysMax = 0
	while not s.fini and now() - t0 < 12 do
		local before = RAYCASTS
		advance(1 / 30)
		raysMax = math.max(raysMax, RAYCASTS - before)
		if now() - t0 < 0.4 then
			continue -- fondu d'entrée depuis la caméra du joueur, loin dans la map
		end
		local eye = camera.CFrame.Position
		if inside(HILL, eye) then
			inHill += 1
			inHillMass[#inHillMass + 1] = mass
		end
		hillHidden = hillHidden or hidden(HILL)
		if o.walls then
			heldMax = math.max(heldMax, o.walls.count)
		end
		local seen = nil
		for part, path in parts do
			if part.Transparency < 0.5 and part.LocalTransparencyModifier < 0.5 then
				for _, aim in o.aims(camera.CFrame) do
					if crossed(part, eye, aim) then
						seen = path
						break
					end
				end
			end
			if seen then
				break
			end
		end
		if seen then
			blockedFrames += 1
			firstBlock = firstBlock or string.format("%.2f s, %.0f kg : %s", now() - t0, mass, seen)
		end
	end
	check(inHill > 0 and #inHillMass > 0 and inHillMass[1] >= 5 and inHillMass[1] <= 100,
		`cas de la vidéo reproduit : la caméra du film entre dans la colline ColS3_A_VN pendant la montée du poids ({inHill} image(s), dès {inHillMass[1] or 0} kg)`)
	if ON then
		check(blockedFrames == 0, `aucune pièce visible entre la caméra et l'objet pendant tout le film ({blockedFrames} image(s) masquée(s) ; première : {firstBlock or "aucune"})`)
		check(hillHidden, "la colline ColS3_A_VN (hors du magasin, CanQuery coupé) est cachée en local pendant le film")
		check(heldMax > 0 and heldMax <= 40, `au plus 40 pièces cachées par séance (lu {heldMax})`)
		check(raysMax <= 18, `coût : au plus 18 lancers de rayon par image (lu {raysMax})`)
	else
		check(not hillHidden and o.walls == nil, "coupé : la colline n'est pas cachée, comme avant")
	end
	local taken = {}
	for _, g in GROUND do
		if hidden(g) or g.LocalTransparencyModifier ~= 0 then
			table.insert(taken, g.Name)
		end
	end
	check(#taken == 0, `sol de la zone et du magasin jamais caché (pris : {table.concat(taken, ", ")})`)
	-- Fin : le retour en fondu rend les murs ; les meubles de HideShelves reviennent en 0,3 s ; puis chaque pièce exactement
	-- comme avant.
	Ease.Cancel()
	giveBack()
	advance(0.5)
	local left = {}
	for part, path in parts do
		if hidden(part) or part.LocalTransparencyModifier ~= 0 then
			table.insert(left, path)
		end
	end
	check(#left == 0, `fin du film : chaque pièce de la zone remise à 0 (restées : {table.concat(left, ", ")})`)
	check(HILL.Transparency == 0 and HILL.CanQuery == false and HILL.CanCollide == false and HILL.Parent ~= nil,
		"la map n'est pas modifiée (Transparency, CanQuery, collisions, parent de la colline)")
end

---------------------------------------------------------------- K. zone 6 Grèce v3 (L-1031, 23/12) : présentoirs près de la vitrine et au fond
-- Les façades neuves sont de grands maillages d'un seul tenant dans STORE_Z6_*/Facade (Z6R_*), plus les collines ni les pièces
-- de Retouches. Géométrie réelle relevée dans la place DEV (grece-v3-z6.luau). Même oracle que la section J.
section("K. film dans la zone 6 Grèce v3 (L-1031)")
do
	giveBack()
	local old = Workspace:FindFirstChild("Map")
	if old then
		old:Destroy()
	end
	local zone = folder(folder(Workspace, "Map"), "Zone_6")
	local nodes = { [""] = zone }
	for _, name in { "STORE_Z6_Sparte", "STORE_Z6_Olympus" } do
		nodes[name] = make("Model", { Name = name }, zone)
		nodes[name]:SetAttribute("Zone", 6)
	end
	local function nodeFor(path)
		if nodes[path] == nil then
			local parentPath, name = string.match(path, "^(.-)%.?([^%.]+)$")
			nodes[path] = folder(nodeFor(parentPath), name)
		end
		return nodes[path]
	end
	local parts, grounds = {}, {}
	for _, r in GRECE_V3 do
		local path, class, cq, cc, tr, px, py, pz, rx, ry, rz, sx, sy, sz = table.unpack(r)
		local parentPath, name = string.match(path, "^(.-)%.([^%.]+)$")
		if name == nil then
			parentPath, name = "", path
		end
		local cf = CFrame.new(px, py, pz) * CFrame.Angles(0, ry, 0) * CFrame.Angles(rx, 0, 0) * CFrame.Angles(0, 0, rz)
		local p = make(class, { Name = name, Size = Vector3.new(sx, sy, sz), CFrame = cf, CanQuery = cq, CanCollide = cc, Transparency = tr }, nodeFor(parentPath))
		parts[p] = path
		if py + sy / 2 <= 0.7 then
			table.insert(grounds, p)
		end
	end
	check(#grounds >= 14, `sols de la zone relevés (lu {#grounds})`)
	local function crossed(part, a, b)
		local o = part.CFrame:PointToObjectSpace(a)
		local d = part.CFrame:PointToObjectSpace(b) - o
		local h = part.Size / 2
		local t0, t1 = 0, 1
		for _, k in { "X", "Y", "Z" } do
			local oa, da, ha = o[k], d[k], h[k]
			if math.abs(da) < 1e-9 then
				if oa < -ha or oa > ha then
					return false
				end
			else
				local x, y = (-ha - oa) / da, (ha - oa) / da
				if x > y then
					x, y = y, x
				end
				t0, t1 = math.max(t0, x), math.min(t1, y)
				if t0 > t1 then
					return false
				end
			end
		end
		return true
	end
	-- Présentoirs (ShelfSlot, tous tournés vers −Z) ; colis au sol 4,5 studs devant : deux près de la vitrine, deux au fond.
	for _, slot in {
		{ "STORE_Z6_Sparte", 2, 1105.12, -77.72 }, { "STORE_Z6_Sparte", 8, 1121.92, -136.52 },
		{ "STORE_Z6_Olympus", 2, 1105.12, 77.72 }, { "STORE_Z6_Olympus", 9, 1121.92, 136.52 },
	} do
		local name, index, x, z = table.unpack(slot)
		local tag = `{name} présentoir {index}`
		local shop = nodes[name]
		local point = Vector3.new(x, 0.45, z - 4.5)
		local shelfBox = make("Part", { Name = "ShelfBox", Size = Vector3.new(2, 2, 2), CFrame = CFrame.new(x, 3, z) }, shop)
		local o = optionsFor(1040, { ItemId = "Z6_SandalesDHermes", Base = CFrame.lookAt(point, point + Vector3.new(0, 0, -1)), Store = shop, Exclude = { shelfBox, character }, ShelfBox = shelfBox })
		local s = start(o)
		local t0 = now()
		local frames, blocked, first, heldMax = 0, 0, nil, 0
		while not s.fini and now() - t0 < 12 do
			advance(1 / 30)
			if now() - t0 < 0.4 then
				continue
			end
			frames += 1
			local eye = camera.CFrame.Position
			if o.walls then
				heldMax = math.max(heldMax, o.walls.count)
			end
			local seen = nil
			for part, path in parts do
				if part.Transparency < 0.5 and part.LocalTransparencyModifier < 0.5 then
					for _, aim in o.aims(camera.CFrame) do
						if crossed(part, eye, aim) then
							seen = path
							break
						end
					end
				end
				if seen then
					break
				end
			end
			if seen then
				blocked += 1
				first = first or string.format("%.2f s : %s", now() - t0, seen)
			end
		end
		if VERBOSE then
			print(`{tag} : {frames} images, {blocked} masquées ({first or "aucune"}), {heldMax} pièces cachées au plus`)
		end
		if ON then
			check(frames > 100 and blocked == 0, `{tag} : aucune pièce visible entre la caméra et l'objet ({blocked} image(s) sur {frames} ; première : {first or "aucune"})`)
			check(heldMax > 0 and heldMax < 40, `{tag} : plafond de 40 pièces cachées jamais atteint (lu {heldMax})`)
		end
		local taken = {}
		for _, g in grounds do
			if hidden(g) then
				table.insert(taken, parts[g])
			end
		end
		check(#taken == 0, `{tag} : aucun sol caché (pris : {table.concat(taken, ", ")})`)
		Ease.Cancel()
		giveBack()
		advance(0.5)
		local left = 0
		for part in parts do
			if hidden(part) or part.LocalTransparencyModifier ~= 0 then
				left += 1
			end
		end
		check(left == 0, `{tag} : fin du film, chaque pièce remise à 0 (restées : {left})`)
		shelfBox:Destroy()
	end
end

summary("banc filmease " .. PASS)
