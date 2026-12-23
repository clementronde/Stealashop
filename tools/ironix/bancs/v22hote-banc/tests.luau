--!nocheck
-- Banc v22hote, fonctionnement (lot A, A1 : F-002, F-011, F-013). Faux Roblox d'a53 et réglages du banc cinemav22 (copie
-- de son début, lignes « compléments du faux Roblox » à « Assets de Clément »), plus : Reveal/HideShelves et UI/LocalHide
-- dans l'arbre du client, OverlapParams et Workspace:GetPartBoundsInBox (boîtes orientées, comme le banc masquage).
-- Attentes en littéraux.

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
do
	local newColor = Color3.new
	Color3.new = function(r, g, b) return newColor(r or 0, g or 0, b or 0) end -- Color3.new() = noir, comme Roblox
end
NumberSequenceKeypoint = NumberSequenceKeypoint or { new = function(t, v, e) return { Time = t, Value = v, Envelope = e } end }
Color3.fromHSV = Color3.fromHSV or function(h, s, v) return Color3.new(v, v * (1 - s), v * (1 - s * h)) end
EMITTED = {}
Methods.Emit = function(self, n) EMITTED[self] = (EMITTED[self] or 0) + n end
Methods.Clear = function() end
PLAYED = {}
Methods.Play = function(self)
	table.insert(PLAYED, { t = now(), name = self.Name })
	self.IsPlaying = true
end
Methods.Stop = function(self) self.IsPlaying = false end
Methods.RemoveTag = function() end
Methods.WorldToViewportPoint = function() return Vector3.new(640, 420, 5), true end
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
local baseNew = InstanceAPI.new
InstanceAPI.new = function(class)
	local inst = baseNew(class)
	if class == "AudioPlayer" then
		inst.IsReady = true
		inst.TimeLength = 10
	elseif class == "AudioAnalyzer" then
		inst.RmsLevel = 0
	elseif class == "TextLabel" then
		inst.TextBounds = Vector2.new(180, 40)
	end
	return inst
end

-- Arbre du jeu : ReplicatedStorage.Shared (toutes les sources shared/), Controllers/ShelfOpen.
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
function sharedModule(path, side)
	local current = sharedRoot
	for segment in string.gmatch(path, "[^/]+") do
		current = current:FindFirstChild(segment)
	end
	return requireModule(current, side or "client")
end
local controllers = folder(folder(folder(StarterPlayer, "StarterPlayerScripts"), "Client"), "Controllers")
local shelfOpen = folder(controllers, "ShelfOpen")
for _, name in { "CinemaV22", "CinemaV22Scene", "LuckTierStyle", "Logic" } do
	moduleScript(shelfOpen, name, `client/Controllers/ShelfOpen/{name}.luau`)
end
-- Faux UI/HudMask (le masque du HUD du jeu) : note les masques posés et retirés.
HUD_MASKS = {}
SOURCES["banc/HudMask"] = "return { Push = function(key) HUD_MASKS[key] = true end, Pop = function(key) HUD_MASKS[key] = nil end }"
moduleScript(folder(controllers, "UI"), "HudMask", "banc/HudMask")
SOURCES["banc/probe"] = "return game"
local probe = moduleScript(folder(ReplicatedStorage, "Banc"), "Probe", "banc/probe")
local clientGame = requireModule(probe, "client")
local guiService = { TopbarInset = { Max = Vector2.new(0, 58) } }
function guiService.GetInsetArea() return { Min = Vector2.new(0, 58), Max = Vector2.new(1280, 720) } end
local localPlayer = make("Player", { Name = "Ouvreur", UserId = 1 }, Players)
local playerGui = make("PlayerGui", { Name = "PlayerGui" }, localPlayer)
local playersService = setmetatable({ LocalPlayer = localPlayer }, { __index = Players })
local extra = { GuiService = guiService, TextService = {}, Players = playersService }
local oldGetService = clientGame.GetService
clientGame.GetService = function(self, name)
	return extra[name] or oldGetService(self, name)
end
clientGame.GuiService = guiService
local camera = make("Camera", { Name = "Camera", ViewportSize = Vector2.new(1280, 720), CFrame = CFrame.new(0, 10, 20), FieldOfView = 70, CameraType = "Enum.CameraType.Custom" }, Workspace)
Workspace.CurrentCamera = camera
do
	-- Supérette de la zone 1 (ce que lit le mode référence de la démo) : rayon mural 2, sol, frigo.
	local interior = folder(folder(folder(folder(Workspace, "Map"), "Zone_1"), "STORE_Z1_Superette"), "Interior")
	local rayon = make("Model", { Name = "RayonMural_2" }, folder(interior, "RayonsMuraux"))
	rayon.PrimaryPart = make("Part", { Name = "Planche", Size = Vector3.new(1, 6, 8), CFrame = CFrame.new(-40, 3, 0) }, rayon)
	make("Part", { Name = "FloorShop", Size = Vector3.new(60, 1, 60), CFrame = CFrame.new(-30, -0.5, 0), CanQuery = false }, interior)
	make("Part", { Name = "FridgeShelf_1", Size = Vector3.new(4, 6, 2), CFrame = CFrame.new(-45, 3, 10), Material = "Enum.Material.SmoothPlastic", CanQuery = false }, interior)
end

-- Assets de Clément (noms du contrat de la démo) : colis BOX_<Rareté> (Body, Lid), objets, effets, icône du trèfle.
local Items = sharedModule("Config/Items", "client")
local assets = folder(ReplicatedStorage, "Assets")
local boxes = folder(assets, "Boxes")
for _, r in { "Common", "Uncommon", "Rare", "Epic", "Legendary", "Mythic", "Secret" } do
	local box = make("Model", { Name = "BOX_" .. r }, boxes)
	local body = make("Part", { Name = "Body", Size = Vector3.new(2.6, 1.8, 1.5), CFrame = CFrame.new(0, 0.9, 0), Material = "Enum.Material.Wood" }, box)
	local lid = make("Model", { Name = "Lid" }, box)
	make("Part", { Name = "LidTop", Size = Vector3.new(2.6, 0.2, 1.5), CFrame = CFrame.new(0, 1.9, 0) }, lid)
	box.PrimaryPart = body
end
local itemsFolder = folder(assets, "Items")
for _, item in Items.List do
	if itemsFolder:FindFirstChild(item.Asset) == nil then
		local m = make("Model", { Name = item.Asset }, itemsFolder)
		local p = make("Part", { Name = "Mesh", Size = Vector3.new(2, 3, 1), CFrame = CFrame.new(0, 1.5, 0), Color = Color3.fromRGB(200, 180, 40) }, m)
		m.PrimaryPart = p
	end
end
local fx = folder(assets, "FX")
local clover = folder(folder(folder(fx, "FX_Event_Cloverfall"), "RainCell"), "Clover_Main")
clover.Texture = "rbxassetid://115034674544322"
make("ParticleEmitter", { Name = "ChipDust", Lifetime = NumberRange.new(0.3, 0.6) }, folder(folder(folder(fx, "FX_Unbox_Chips"), "Root"), "Contact"))
make("ParticleEmitter", { Name = "Stars", Lifetime = NumberRange.new(0.3, 0.6) }, folder(folder(folder(fx, "FX_Unbox_SuperLuck"), "Root"), "Burst"))
local icon = make("ImageLabel", { Name = "LuckIcon", ZIndex = 3 }, folder(folder(folder(assets, "UI"), "BB_ShelfOpen"), "Row"))
make("ImageLabel", { Name = "Halo", ZIndex = 2 }, icon)
make("ImageLabel", { Name = "Rays", ZIndex = 4 }, icon)

local reveal = folder(controllers, "Reveal")
moduleScript(reveal, "HideShelves", "client/Controllers/Reveal/HideShelves.luau")
moduleScript(reveal, "Unbox", "client/Controllers/Reveal/Unbox.luau")
local uiFolder = controllers:FindFirstChild("UI")
if SOURCES["client/Controllers/UI/LocalHide.luau"] then
	moduleScript(uiFolder, "LocalHide", "client/Controllers/UI/LocalHide.luau")
end
-- OverlapParams et GetPartBoundsInBox (séparation des axes, boîtes orientées ; pièces CanQuery seulement).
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

local Scene = requireModule(shelfOpen:FindFirstChild("CinemaV22Scene"), "client")
local Film = requireModule(shelfOpen:FindFirstChild("CinemaV22"), "client")
local UnboxPlan = sharedModule("UnboxPlan", "client")
local ON = HOTE_PASS == "on"
check(type(Scene) == "table" and type(Film.Jouer) == "function", "modules chargés (CinemaV22, CinemaV22Scene)")
local common
for _, item in Items.List do
	if item.Zone == 1 and item.Rarity == "Common" and item.DrawWeight > 0 and not item.Exclusive and not item.OutOfDraw and not item.TutorialOnly then
		common = item
		break
	end
end

------------------------------------------------------------------------------------------------------------------------
-- F-002 : magasin quelconque, allée de 5 studs, meuble en face. Pied du colis en (10, 0, 0), allée vers +X : la caméra du
-- film est à 9,6 studs dans l'allée (x ≈ 19,6, 4,2 de haut) ; le meuble d'en face (x = 15, 5 de haut) coupe sa vue.
section("F-002 allée de 5 studs")
local store = make("Model", { Name = "STORE_Z2_Test" }, Workspace.Map)
make("Part", { Name = "Sol", Size = Vector3.new(60, 1, 60), CFrame = CFrame.new(10, -0.5, 0) }, store)
make("Part", { Name = "Mur", Size = Vector3.new(1, 20, 60), CFrame = CFrame.new(30, 10, 0) }, store)
local gondole = make("Model", { Name = "Gondole_1" }, store)
local meuble = make("Part", { Name = "Planche", Size = Vector3.new(2, 5, 8), CFrame = CFrame.new(15, 2.5, 0) }, gondole)
gondole.PrimaryPart = meuble
local function base()
	return CFrame.lookAt(Vector3.new(10, 0, 0), Vector3.new(20, 0, 0))
end
local hiddenDuring = false
local filmCf = nil
ON_FRAME = function()
	if meuble.LocalTransparencyModifier >= 0.99 then
		hiddenDuring = true
	end
	if camera.CameraType == "Enum.CameraType.Scriptable" or camera.CameraType == Enum.CameraType.Scriptable then
		filmCf = camera.CFrame
	end
end
camera.CFrame = CFrame.new(0, 10, 20)
camera.FieldOfView = 70
local options, why = Scene.Options({
	ItemId = common.Id, Weight = 3.2, Effect = nil, Plan = UnboxPlan.parse("Hammer:Common|12|4.0"),
	Lucks = { [0] = 1, [1] = 2.5 }, Scale = nil, Base = base(), Store = store, Exclude = {},
})
check(options ~= nil, `options du film ({tostring(why)})`)
check((options ~= nil and options.degager ~= nil) == ON, `options.degager {if ON then "posé (allumé)" else "absent (coupé)"}`)
check((options ~= nil and options.hote == true) == ON, `options.hote {if ON then "vrai (allumé)" else "faux (coupé)"}`)
local state = Scene.Start(options)
local t = 0
while not state.fini and t < 60 do
	advance(0.5, 1 / 30)
	t += 0.5
end
if ON then
	check(state.fini and state.erreur == nil, `F-002 film joué jusqu'au bout dans l'allée de 5 studs (erreur : {tostring(state.erreur)}, {t} s)`)
	check(t >= 10, `F-002 durée du film Commun (≥ 10 s), lue {t} s`)
	check(hiddenDuring, "F-002 meuble d'en face caché en local pendant le film (LocalTransparencyModifier 1)")
	check(Film.Seance.mesures.Commun ~= nil and Film.Seance.mesures.Commun.tirage.id == common.Id, "F-002 objet du serveur montré")
else
	check(state.fini and state.erreur ~= nil and string.find(state.erreur, "Obstacle dans l'allée", 1, true) ~= nil,
		`coupé : film arrêté par l'assert de la démo, comme avant ({tostring(state.erreur)})`)
end
advance(1, 1 / 30)
check(meuble.LocalTransparencyModifier == 0 and meuble.Transparency == 0, `meuble rendu après le film (local {meuble.LocalTransparencyModifier})`)
local wall = store:FindFirstChild("Mur")
check(wall.LocalTransparencyModifier == 0, "mur jamais caché")
-- F-011 : fin du film. Allumé : le film ne rend que le champ de vision (la place reste celle de sa dernière image, rendue
-- par RevealController.v22Land dans la même image que le type et le sujet) ; coupé : le film remet la place d'avant.
if ON then
	check(camera.FieldOfView == 70, `F-011 champ de vision rendu par le film (70, lu {camera.FieldOfView})`)
	check(filmCf ~= nil and cfClose(camera.CFrame, filmCf, 1e-6) and not cfClose(camera.CFrame, CFrame.new(0, 10, 20), 1e-3),
		"F-011 le film n'écrit plus la place de la caméra en fin de film (dernière image gardée)")
else
	check(camera.FieldOfView == 70 and cfClose(camera.CFrame, CFrame.new(0, 10, 20), 1e-6), "coupé : place et champ de vision d'avant remis par le film")
end
local rc = SOURCES["client/Controllers/RevealController.luau"]
check(rc ~= nil and string.find(rc, "\tif scene.hostFix and scene.cameraTaken and camera and from and not easing then\n", 1, true) ~= nil
	and string.find(rc, "\t\t\tcamera.CFrame = from\n\t\tend)\n\tend\n\tfinish(scene, \"film v22b fini\")", 1, true) ~= nil,
	-- « not easing » : retour en fondu du film V29 (FilmEaseWalls, Cantin 18/12), la caméra est alors rendue par ShelfOpen/FilmEaseWalls.
	"F-011 RevealController.v22Land : place de la caméra écrite juste avant finish (type et sujet : giveCamera, même image)")

------------------------------------------------------------------------------------------------------------------------
-- F-013 : UI/LocalHide (module neuf ; l'interrupteur est lu par RevealController).
section("F-013 masquage local à compteur")
local hideModule = uiFolder:FindFirstChild("LocalHide")
check(hideModule ~= nil, "F-013 module UI/LocalHide présent")
if hideModule then
local LocalHide = requireModule(hideModule, "client")
local perso = make("Part", { Name = "Torse", Size = Vector3.new(2, 2, 1), CFrame = CFrame.new(0, 3, 0), LocalTransparencyModifier = 0.2 }, Workspace)
LocalHide.Hide("Reveal:1", perso)
LocalHide.Hide("Film", perso)
check(perso.LocalTransparencyModifier == 1 and LocalHide.Holders(perso) == 2, "F-013 deux clés : pièce cachée, 2 détenteurs")
perso.LocalTransparencyModifier = 0 -- un autre code (caméra du jeu) la rend
check(perso.LocalTransparencyModifier == 1 and LocalHide.Saved(perso) == 0, "F-013 un autre code la rend : recachée tout de suite, sa valeur (0) gardée")
LocalHide.Show("Film", perso)
check(perso.LocalTransparencyModifier == 1 and LocalHide.Holders(perso) == 1, "F-013 la première clé rend : la pièce reste cachée (le premier qui remet ne gagne plus)")
LocalHide.Show("Film", perso)
check(LocalHide.Holders(perso) == 1, "F-013 deuxième Show de la même clé : sans effet")
LocalHide.ShowAll("Reveal:1")
check(perso.LocalTransparencyModifier == 0 and LocalHide.Holders(perso) == 0, `F-013 dernière clé : valeur à remettre remise (0, lu {perso.LocalTransparencyModifier})`)
perso.LocalTransparencyModifier = 0.5
check(perso.LocalTransparencyModifier == 0.5, "F-013 plus tenue : plus surveillée")
LocalHide.Hide("A", perso)
perso.Parent = nil
check(LocalHide.Holders(perso) == 0, "F-013 pièce retirée : oubliée")
end
check(rc ~= nil and string.find(rc, "\tif scene.hostFix and LocalHide then\n\t\t-- F-013", 1, true) ~= nil
	and string.find(rc, "\t\t\tLocalHide.Hide(hideKey(scene), part)\n", 1, true) ~= nil
	and string.find(rc, "\t\t\tLocalHide.Show(hideKey(scene), part)\n", 1, true) ~= nil,
	"F-013 RevealController : hideLocal et la remise passent par UI/LocalHide (allumé)")

------------------------------------------------------------------------------------------------------------------------
-- A2. F-007 : caisse de la zone du colis du rayon dans le film (UnboxV22Answers1612). Modèle BOX_Z2_Common (Body, Lid),
-- colis du rayon marqué zone 2 (BoxModelZone, posé par le serveur) ; BoxPerZone allumé dans le jeu DEV.
section("A2 F-007 caisse de zone")
gondole.Parent = nil -- le meuble de F-002 retiré : allée dégagée pour la suite
local BoxModel = sharedModule("BoxModel", "client")
local zoneBox = make("Model", { Name = BoxModel.NameFor(2, "Common") }, boxes)
local zbody = make("Part", { Name = "Body", Size = Vector3.new(3.2, 2.2, 1.8), CFrame = CFrame.new(0, 1.1, 0), Material = "Enum.Material.Wood" }, zoneBox)
local zlid = make("Model", { Name = "Lid" }, zoneBox)
make("Part", { Name = "LidTop", Size = Vector3.new(3.2, 0.2, 1.8), CFrame = CFrame.new(0, 2.3, 0) }, zlid)
zoneBox.PrimaryPart = zbody
local rayonBox = make("Model", { Name = "ShelfBox" }, Workspace)
rayonBox:SetAttribute(BoxModel.ZoneAttribute, 2)
local zoneOn = BoxModel.Enabled()
check(zoneOn == true, "jeu DEV : modèles de zone allumés (BoxPerZoneDev)")
local o7 = Scene.Options({ ItemId = common.Id, Weight = 3.2, Plan = UnboxPlan.parse("Hammer:Common|12|1.0"), Base = base(), ShelfBox = rayonBox })
check(o7 ~= nil and (o7.modele == zoneBox) == ON and (o7.adapte == true) == ON,
	`F-007 modèle du film : {if ON then "BOX_Z2_Common (zone du colis du rayon)" else "aucun (BOX_<Rareté>, comme avant)"} (lu {o7 and o7.modele and o7.modele.Name})`)
local o7b = Scene.Options({ ItemId = common.Id, Weight = 3.2, Plan = UnboxPlan.parse("Hammer:Common|12|1.0"), Base = base(), ShelfBox = nil })
check(o7b ~= nil and o7b.modele == nil, "F-007 sans colis du rayon : BOX_<Rareté>")
local seenBox = nil
ON_FRAME = function()
	local root = Workspace:FindFirstChild("CinemaV22")
	local v15 = if root then root:FindFirstChild("V15") else nil
	local colis = if v15 then v15:FindFirstChild("Colis") else nil
	local first = if colis then colis:GetChildren()[1] else nil
	if first and seenBox == nil then
		seenBox = first.Name
	end
end
camera.CFrame = CFrame.new(0, 10, 20)
local st7 = Scene.Start(o7)
local t7 = 0
while not st7.fini and t7 < 40 do
	advance(0.5, 1 / 30)
	t7 += 0.5
end
check(st7.fini and st7.erreur == nil and seenBox == (if ON then "BOX_Z2_Common" else "BOX_Common"),
	`F-007 caisse montrée dans le film : {tostring(seenBox)} (erreur : {tostring(st7.erreur)})`)
camera.CFrame = CFrame.new(0, 10, 20)

-- A2. F-004 (première partie) : film Or (30 kg, 5 lignes) SANS mutation d'effet : le flash blanc de la mutation (voile
-- entièrement blanc, alpha 1) ne se joue pas ; avec la mutation Gold : il se joue. Le flash de l'éclat (0,68 au plus) reste.
section("A2 F-004 flash de la mutation")
local function maxVoile(effet)
	local top = 0
	ON_FRAME = function()
		local root = Workspace:FindFirstChild("CinemaV22")
		local v15 = if root then root:FindFirstChild("V15") else nil
		local voile = if v15 then v15:FindFirstChild("Voile", true) else nil
		if voile then
			top = math.max(top, 1 - voile.BackgroundTransparency)
		end
	end
	local o = Scene.Options({ ItemId = common.Id, Weight = 30, Effect = effet, Plan = UnboxPlan.parse("Hammer:Common|1234|1.0"), Base = base() })
	local st = Scene.Start(o)
	local tt = 0
	while not st.fini and tt < 40 do
		advance(0.25, 1 / 30)
		tt += 0.25
	end
	camera.CFrame = CFrame.new(0, 10, 20)
	return top, o, st
end
local sansMut, oSans, stSans = maxVoile(nil)
local avecMut, oAvec = maxVoile("Gold")
check(oSans.rarete == "Or" and oAvec.rarete == "Or" and stSans.erreur == nil, "F-004 deux films Or joués (sans et avec mutation)")
if ON then
	check(sansMut < 0.69 and sansMut > 0.6, `F-004 sans mutation : pas de flash blanc de mutation (voile au plus {sansMut}, flash de l'éclat 0,68)`)
else
	check(sansMut > 0.95, `coupé : flash blanc de mutation joué même sans mutation, comme avant (voile {sansMut})`)
end
check(avecMut > 0.95, `F-004 avec mutation Gold : flash blanc joué (voile {avecMut})`)
local muts = 0
for _, p in PLAYED do
	if p.name == "Mutation" then
		muts += 1
	end
end
check(muts > 0, `sons « Mutation » du film joués ({muts})`)

-- A2. F-023 : Reveal/Unbox, colis mis à l'échelle par Clément (BoxScale) : pas de plancher OPEN_BOX_HEIGHT.
section("A2 F-023 plancher et BoxScale")
local Unbox = requireModule(reveal:FindFirstChild("Unbox"), "client")
local scaled = make("Model", { Name = "BOX_Rare" }, Workspace)
scaled:SetAttribute("BoxScale", 1.38)
local plain = make("Model", { Name = "BOX_Rare" }, Workspace)
local planRare = UnboxPlan.parse("Hammer:Rare|12|1.0")
check(type(Unbox.ScaledByModel) == "function", "F-023 règle Unbox.ScaledByModel présente")
if type(Unbox.ScaledByModel) == "function" then
check(Unbox.ScaledByModel({ ShelfBox = scaled, Plan = planRare }) == ON, `F-023 colis du rayon avec BoxScale : sans plancher {if ON then "(allumé)" else "→ coupé : plancher comme avant"}`)
check(Unbox.ScaledByModel({ ShelfBox = plain, Plan = planRare }) == false, "F-023 colis sans BoxScale (modèle BOX_Rare sans échelle) : plancher gardé")
boxes:FindFirstChild("BOX_Rare"):SetAttribute("BoxScale", 1.38)
check(Unbox.ScaledByModel({ ShelfBox = plain, Plan = planRare }) == ON, "F-023 modèle BOX_Rare mis à l'échelle : sans plancher (allumé)")
end
local ub = SOURCES["client/Controllers/Reveal/Unbox.luau"]
check(ub ~= nil and string.find(ub, "\tif not state.noFloor and scaledByModel(ctx) then\n\t\tstate.noFloor = true", 1, true) ~= nil
	and string.find(ub, "\t\tnoFloor = noFloor(), -- L-896", 1, true) ~= nil, "F-023 Unbox.Begin : state.noFloor posé avant buildBox (UnboxChestV5 gardé)")

-- A2. F-018 (texte de RevealController) et F-014 (vérification).
section("A2 F-018 et F-014 (RevealController lu)")
check(string.find(rc, "\t\tdevice = if deviceOn() then lowEndNow() else nil, -- lot A, F-018\n", 1, true) ~= nil
	and string.find(rc, "\tlocal frozen = if scene then scene.device else nil\n", 1, true) ~= nil,
	"F-018 appareil faible lu une fois au début de la scène, rendu tel quel ensuite")
local direct = 0
for _ in string.gmatch(rc, "lowEnd%(%)") do
	direct += 1
end
local perScene = 0
for _ in string.gmatch(rc, "lowEnd%(scene%)") do
	perScene += 1
end
check(direct == 1 and perScene == 7, `F-018 usages : 7 avec la scène, 1 en direct (crateBegin, banc l789) ; lus {perScene} et {direct}`)
local v22At = string.find(rc, "\tbeginV22(scene, slotFrame or CFrame.new(at), aisleDir) -- L-912 : avant tout le reste ; nil : l'ouverture d'aujourd'hui\n\tif scene.v22 then\n\t\treturn\n\tend", 1, true)
local beginAt = string.find(rc, "\nlocal function begin(payload: Payload)\n", 1, true)
local unboxAt = string.find(rc, "\t\tbeginUnbox(scene, slotFrame or CFrame.new(at), aisleDir)\n", 1, true)
local crateCalls = 0
for _ in string.gmatch(rc, "crateBegin%(scene, window%)") do
	crateCalls += 1
end
check(beginAt ~= nil and v22At ~= nil and unboxAt ~= nil and beginAt < v22At and v22At < unboxAt and crateCalls == 1
	and string.find(rc, "\nlocal function beginUnbox(", 1, true) ~= nil,
	"F-014 la v22b sort de begin avant beginUnbox, seul appelant de crateBegin (Highlight de la caisse jamais posé dans le film)")

-- A3. F-010 : réglage SOUND EFFECTS du joueur (SfxVolume = 0,4) sur le bus final du film.
section("A3 F-010 volume SFX du film")
localPlayer:SetAttribute("SfxVolume", 0.4)
local o10 = Scene.Options({ ItemId = common.Id, Weight = 3.2, Plan = UnboxPlan.parse("Hammer:Common|12|1.0"), Base = base() })
check(o10 ~= nil and (if ON then o10.volume == 0.4 else o10.volume == nil), `F-010 options.volume {if ON then "0,4 (réglage du joueur)" else "absent (volume 1, comme avant)"} (lu {o10 and o10.volume})`)
local busVol = nil
ON_FRAME = function()
	local root = Workspace:FindFirstChild("CinemaV22")
	local v15 = if root then root:FindFirstChild("V15") else nil
	local bus = if v15 then v15:FindFirstChild("SortieGenerale", true) else nil
	if bus and busVol == nil then
		busVol = bus.Volume
	end
end
local st10 = Scene.Start(o10)
local t10 = 0
while not st10.fini and t10 < 40 do
	advance(0.5, 1 / 30)
	t10 += 0.5
end
camera.CFrame = CFrame.new(0, 10, 20)
check(st10.erreur == nil and busVol == (if ON then 0.4 else 1), `F-010 bus final du film à {tostring(busVol)} (attendu {if ON then 0.4 else 1})`)
localPlayer:SetAttribute("SfxVolume", nil)

-- A3. F-019 : Reveal/Unbox lu (la fonction sound est locale) : hauteur multipliée allumé, réécrite coupé.
section("A3 F-019 hauteur des sons")
check(string.find(ub, "\t\tlocal scaled = featureOn(\"UnboxSoundScale\")\n\t\tpcall(function()\n\t\t\tif scaled then\n", 1, true) ~= nil
	and string.find(ub, "(played :: any).PlaybackSpeed = (played :: any).PlaybackSpeed * pitch", 1, true) ~= nil
	and string.find(ub, "\t\t\telse\n\t\t\t\t(played :: any).PlaybackSpeed = pitch\n", 1, true) ~= nil,
	"F-019 hauteur d'un son de la scène multipliée par celle du son (allumé), réécrite (coupé)")
summary(`banc v22hote {HOTE_PASS}`)
