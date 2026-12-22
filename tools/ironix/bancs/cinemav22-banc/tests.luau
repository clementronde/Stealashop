--!nocheck
-- Banc cinemav22, fonctionnement (L-912) : le vrai ShelfOpen/CinemaV22 (copie de la démo v22b) et son adaptateur
-- ShelfOpen/CinemaV22Scene sur le faux Roblox d'a53 (horloge simulée, task.wait = une image), vrais Config et Shared.
-- Passe « on » : interrupteur du DEV, jeu DEV : trois ouvertures avec un vrai résultat de serveur (films Commun, Or,
-- Grosse) jouées jusqu'au bout sans erreur ; réussites du crochetage → « PERFECT! » sous la LUCK, LUCK aux vraies valeurs
-- du serveur ; objet, poids, mutation et « 1 IN » = ceux du serveur ; rien ne reste après (dossier, écran, sons, caméra).
-- Cas impossibles : l'ouverture d'aujourd'hui (nil). Passe « off » : copie de src, UnboxCinemaV22Dev = false : éteint dans
-- le DEV, rien n'est joué ; et en PROD (fichier réel, jeu hors DEV) : éteint. RevealController relu pour le branchement.
-- Attentes en littéraux (textes « ×N LUCK », « 1 IN … », noms des films).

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

local Scene = requireModule(shelfOpen:FindFirstChild("CinemaV22Scene"), "client")
local Film = requireModule(shelfOpen:FindFirstChild("CinemaV22"), "client")
local UnboxPlan = sharedModule("UnboxPlan", "client")
check(type(Scene) == "table" and type(Scene.Options) == "function" and type(Film.Jouer) == "function", "modules chargés (CinemaV22, CinemaV22Scene)")

local function pickItem(zone, rarity, filter)
	for _, item in Items.List do
		if item.Zone == zone and item.Rarity == rarity and item.DrawWeight > 0 and not item.Exclusive and not item.OutOfDraw and not item.TutorialOnly and (filter == nil or filter(item)) then
			return item
		end
	end
	return nil
end
local function base()
	return CFrame.lookAt(Vector3.new(10, 0, 0), Vector3.new(20, 0, 0))
end

if CV_PASS == "off" then
	section("coupé")
	check(Scene.Enabled() == false, "DEV, UnboxCinemaV22 et …Dev = false : éteint")
	local ok = false
	local rc = SOURCES["client/Controllers/RevealController.luau"]
	ok = rc ~= nil and string.find(rc, "\tlocal okOn, on = pcall(CinemaV22Scene.Enabled)\n\tif not okOn or on ~= true then\n\t\treturn\n\tend", 1, true) ~= nil
	check(ok, "RevealController.beginV22 : interrupteur coupé → rien (aucune option, aucun film)")
	check(rc ~= nil and string.find(rc, "\tbeginV22(scene, slotFrame or CFrame.new(at), aisleDir) -- L-912 : avant tout le reste ; nil : l'ouverture d'aujourd'hui\n\tif scene.v22 then\n\t\treturn\n\tend\n\tbeginChest(", 1, true) ~= nil, "RevealController.begin : sans film, la suite d'aujourd'hui (beginChest…) telle quelle")
	check(#PLAYED == 0 and Workspace:FindFirstChild("CinemaV22") == nil, "rien joué, rien posé")
	summary("banc cinemav22 off")
	return
end

if CV_PASS == "prod" then
	section("PROD")
	check(Scene.Enabled() == false, "PROD (jeu hors DEV), UnboxCinemaV22 = false : éteint")
	summary("banc cinemav22 prod")
	return
end

if CV_PASS == "prodon" then
	section("PROD, fichier réel")
	check(Scene.Enabled() == true, "PROD (jeu hors DEV, fichier réel) : allumé (Cantin 17/12)")
	summary("banc cinemav22 prodon")
	return
end

section("allumé")
check(Scene.Enabled() == true, "DEV, fichier réel (UnboxCinemaV22Dev = true) : allumé")

-- Lecture de l'écran pendant le film (après chaque image).
local seen
local function textOf(gui, name)
	local holder = gui:FindFirstChild(name)
	local label = if holder then holder:FindFirstChild("Texte") else nil
	return if label then label.Text else nil, holder
end
ON_FRAME = function()
	if seen == nil then
		return
	end
	local root = Workspace:FindFirstChild("CinemaV22")
	local v15 = if root then root:FindFirstChild("V15") else nil
	local gui = if v15 then v15:FindFirstChild("CinemaV22_UI", true) else nil
	if gui == nil then
		return
	end
	seen.gui = true
	LAST_FILM_CF = camera.CFrame -- lot A, F-011 : place de la caméra à la dernière image où l'écran du film est là
	local luck, luckHolder = textOf(gui, "Luck")
	if luck and luckHolder.Visible and luck ~= "" and luck ~= seen.lucks[#seen.lucks] then
		table.insert(seen.lucks, luck)
	end
	local word, wordHolder = textOf(gui, "Annonce")
	if word == "PERFECT!" and wordHolder.Visible then
		if not seen.inPerfect then
			seen.perfects += 1
			seen.inPerfect = true
			local below = luckHolder.Visible and wordHolder.Position.Y.Scale * 720 > luckHolder.Position.Y.Offset
			seen.perfectBelow = seen.perfectBelow and below
		end
	else
		seen.inPerfect = false
	end
	for _, name in { "ItemName", "Rarity", "Weight", "OneIn", "SizeClass" } do
		local t, holder = textOf(gui, name)
		if t and holder.Visible and t ~= "" then
			seen.last[name] = t
		end
	end
	if camera.CameraType == "Enum.CameraType.Scriptable" then
		seen.scripted = true
	end
end

-- Lot A, F-011 (RevealHostFix1612, allumé dans le DEV) : en fin de film, le film ne rend que le champ de vision ; la place
-- de la caméra reste celle de sa dernière image (RevealController.v22Land la rend, avec type et sujet, dans la même image :
-- banc v22hote). Coupé : le film remet place et champ de vision d'avant (attente d'avant, tests.luau.avant-f011).
local HOTE = Scene.FeatureOn ~= nil and Scene.FeatureOn("RevealHostFix1612")
local function cameraBack()
	if HOTE then
		return camera.FieldOfView == 70 and LAST_FILM_CF ~= nil and cfClose(camera.CFrame, LAST_FILM_CF, 1e-6)
	end
	return cfClose(camera.CFrame, CFrame.new(0, 10, 20), 1e-6) and camera.FieldOfView == 70
end

local function play(label, input, expect)
	seen = { lucks = {}, perfects = 0, inPerfect = false, perfectBelow = true, last = {}, gui = false, scripted = false }
	camera.CFrame = CFrame.new(0, 10, 20)
	camera.FieldOfView = 70
	local options, why = Scene.Options(input)
	check(options ~= nil, `{label} : film possible ({tostring(why)})`)
	if options == nil then
		return
	end
	check(options.rarete == expect.film, `{label} : film « {expect.film} » (lu : {options.rarete})`)
	local state = Scene.Start(options)
	local t = 0
	while not state.fini and t < 60 do
		advance(0.5, 1 / 30)
		t += 0.5
	end
	check(state.fini and state.erreur == nil, `{label} : joué jusqu'au bout sans erreur ({tostring(state.erreur)}), {t} s`)
	check(t >= expect.min and t <= expect.min + 3, `{label} : durée du film de la démo (≥ {expect.min} s), lue {t} s`)
	check(seen.gui and seen.scripted, `{label} : écran du film et caméra scriptée vus`)
	-- LUCK : vraies valeurs du serveur, dans l'ordre (départ, puis une par réussite rejouée).
	check(table.concat(seen.lucks, " | ") == table.concat(expect.lucks, " | "), `{label} : LUCK {table.concat(seen.lucks, " | ")} (attendu {table.concat(expect.lucks, " | ")})`)
	check(seen.perfects == expect.perfects, `{label} : « PERFECT! » {seen.perfects} fois (attendu {expect.perfects})`)
	check(seen.perfects == 0 or seen.perfectBelow, `{label} : PERFECT écrit sous la LUCK, LUCK toujours affichée`)
	-- Résultat du serveur.
	local trace = Film.Seance.mesures[options.rarete]
	check(trace ~= nil and trace.tirage.id == input.ItemId and trace.tirage.kg == input.Weight and trace.tirage.effet == input.Effect, `{label} : objet, poids et mutation du serveur`)
	check(seen.last.ItemName == expect.name, `{label} : nom affiché « {tostring(seen.last.ItemName)} »`)
	check(seen.last.Weight == expect.weight, `{label} : poids affiché « {tostring(seen.last.Weight)} » (attendu {expect.weight})`)
	if expect.oneIn then
		-- La démo fait rouler le « 1 IN » vers sa cible sans l'y poser exactement quand le temps manque (film Or : 57 images
		-- entre la cote finale et le retour du HUD) : on lit le début du nombre, celui de la cote du serveur.
		check(seen.last.OneIn ~= nil and string.sub(seen.last.OneIn, 1, #expect.oneIn) == expect.oneIn, `{label} : « 1 IN » final « {tostring(seen.last.OneIn)} » (attendu {expect.oneIn}…, cote du serveur)`)
	end
	if expect.rarityHas then
		check(seen.last.Rarity ~= nil and string.find(seen.last.Rarity, expect.rarityHas, 1, true) ~= nil, `{label} : titre « {tostring(seen.last.Rarity)} » contient {expect.rarityHas}`)
	end
	-- Rien ne reste.
	local root = Workspace:FindFirstChild("CinemaV22")
	check(root ~= nil and #root:GetChildren() == 0, `{label} : dossier local vide après le film`)
	local left = 0
	for _, d in Workspace:GetDescendants() do
		if d:IsA("BillboardGui") or d.ClassName == "AudioPlayer" or d.ClassName == "Beam" then
			left += 1
		end
	end
	check(left == 0, `{label} : ni écran, ni son, ni rayon laissé ({left})`)
	check(cameraBack(), `{label} : caméra remise ({if HOTE then "champ de vision d'avant, place laissée à RevealController" else "place et champ de vision d'avant"})`)
	camera.CFrame = CFrame.new(0, 10, 20) -- ce que fait RevealController.v22Land (F-011)
	check(#playerGui:GetChildren() == 0, `{label} : PlayerGui intact`)
end

-- 1. Commun : petit objet (3,2 kg : 2 lignes de poids), sans mutation, 2 réussites du crochetage.
local common = pickItem(1, "Common")
play("Commun", {
	ItemId = common.Id, Weight = 3.2, Effect = nil,
	Plan = UnboxPlan.parse("Hammer:Common|12|4.0"),
	Lucks = { [0] = 1, [1] = 2.5, [2] = 4 }, Scale = nil, Base = base(),
}, { film = "Commun", min = 10, lucks = { "×1.00 LUCK", "×2.50 LUCK", "×4.00 LUCK" }, perfects = 2, name = common.DisplayName, weight = "3.2 kg" })

-- 2. Or : 30 kg (5 lignes), mutation Gold, 4 réussites (le 3e coup porte les deux dernières), cote du serveur 123 456.
local gold = pickItem(1, "Common", function(item) return item.Id ~= common.Id end) or common
play("Or", {
	ItemId = gold.Id, Weight = 30, Effect = "Gold",
	Plan = UnboxPlan.parse("Hammer:Common|123456|7.0"),
	Lucks = { [0] = 1, [1] = 2.5, [2] = 4, [3] = 5.5, [4] = 7 }, Scale = nil, Base = base(),
}, { film = "Or", min = 14, lucks = { "×1.00 LUCK", "×2.50 LUCK", "×4.00 LUCK", "×7.00 LUCK" }, perfects = 3, name = gold.DisplayName, weight = "30 kg", oneIn = "1 IN 123,", rarityHas = "GOLD!" })

-- 3. Grosse : 3 000 kg (11 lignes), sans mutation d'effet, sans crochetage (luck ×2 du serveur).
play("Grosse", {
	ItemId = common.Id, Weight = 3000, Effect = nil,
	Plan = UnboxPlan.parse("Hammer:Common|98765|2.0"),
	Lucks = nil, Scale = nil, Base = base(),
}, { film = "Grosse", min = 24, lucks = { "×2.00 LUCK" }, perfects = 0, name = common.DisplayName, weight = "3,000 kg", oneIn = "1 IN 98,765" })

-- 3 bis. Lot A, A0 (F-006, point h de L-935) : plafond du serveur MESURÉ sur le film le plus long. Durée du film « Grosse »
-- joué ci-dessus (trace.fin de la démo, en s), plus l'attente de ses sons au départ (6 s au plus : `os.clock()-attente<6`
-- de la démo) ; le plafond le plus court (colis Common, petit objet, une action) doit les couvrir. Rouge sur la base
-- (29,74 s au plus pour Common : le film Grosse y était coupé par le serveur).
do
	local grosse = Film.Seance.mesures.Grosse
	local fixes = sharedModule("Config/Lockpick", "client").OnOpen.V22Fixes
	local cap = UnboxPlan.serverMaxSeconds("Common", "Small", 1)
	local film = if grosse then grosse.fin else nil
	print(`  plafond : film Grosse mesuré {tostring(film)} s ; plafond du serveur Common {cap} s`)
	check(film ~= nil and film > 24 and film < 25, `plafond : film « Grosse » mesuré entre 24 et 25 s (lu {tostring(film)})`)
	check(film ~= nil and cap >= film + 6, `plafond : serveur Common ({cap} s) ≥ film Grosse ({tostring(film)} s) + attente des sons (6 s)`)
	check(type(fixes) == "table" and film ~= nil and fixes.FilmSeconds >= film and fixes.SoundSeconds == 6,
		`plafond : Config/Lockpick.OnOpen.V22Fixes.FilmSeconds couvre le film mesuré`)
end

-- 4. Échelle de la zone (zone 4) : LUCK montrée comme le reste du jeu (×7 réel → ×11.xM).
do
	local scale = UnboxPlan.scaleOf(4, 1)
	local o = Scene.Options({ ItemId = common.Id, Weight = 3.2, Effect = nil, Plan = UnboxPlan.parse("Hammer:Common|12|7.0"), Lucks = { [0] = 1, [1] = 7 }, Scale = scale, Base = base() })
	local final = if o then sharedModule("LuckTiers", "client").text(o.apresTap[1]) else nil
	check(scale ~= nil and final ~= nil and string.find(final, "×11.", 1, true) == 1 and string.find(final, "M LUCK", 1, true) ~= nil, `zone 4 : LUCK finale à l'échelle de la zone ({tostring(final)})`)
end

-- 5. Cas impossibles : l'ouverture d'aujourd'hui.
local function refused(label, input, why)
	local o, w = Scene.Options(input)
	check(o == nil and w == why, `impossible : {label} → « {tostring(w)} » (attendu « {why} »)`)
end
refused("8 000 kg (12 lignes de poids)", { ItemId = common.Id, Weight = 8000, Plan = UnboxPlan.parse("Hammer:Common|12|1.0"), Base = base() }, "poids hors des films")
refused("colis Divin (aucune largeur mesurée)", { ItemId = common.Id, Weight = 3, Plan = UnboxPlan.parse("Hammer:Divine|12|1.0"), Base = base() }, "colis sans modèle")
refused("objet inconnu", { ItemId = "PasUnObjet", Weight = 3, Plan = UnboxPlan.parse("Hammer:Common|12|1.0"), Base = base() }, "objet inconnu")
do
	local exclusive
	for _, item in Items.List do
		if item.Exclusive then
			exclusive = item
			break
		end
	end
	if exclusive then
		refused("objet exclusif (hors index)", { ItemId = exclusive.Id, Weight = 3, Plan = UnboxPlan.parse("Hammer:Common|12|1.0"), Base = base() }, "objet hors tirage")
	end
end
check(Scene.Lines.Commun == 2 and Scene.Lines.Or == 5 and Scene.Lines.Grosse == 11, "lignes de poids des trois films (tables dates de la démo : 2, 5, 11)")

-- 6. Sessions : deux ouvertures qui se chevauchent, une fermeture pendant la lecture, une lecture arrêtée avant son départ.
local function waitFini(state, limit)
	local t = 0
	while not state.fini and t < limit do
		advance(0.25, 1 / 30)
		t += 0.25
	end
	return t
end
local function nothingLeft()
	local root = Workspace:FindFirstChild("CinemaV22")
	local left = if root then #root:GetChildren() else 0
	for _, d in Workspace:GetDescendants() do
		if d:IsA("BillboardGui") or d.ClassName == "AudioPlayer" or d.ClassName == "Beam" or d.ClassName == "ParticleEmitter" and not d:IsDescendantOf(Workspace.Map) then
			left += 1
		end
	end
	return left == 0 and cameraBack()
end
do
	seen = { lucks = {}, perfects = 0, inPerfect = false, perfectBelow = true, last = {}, gui = false, scripted = false }
	camera.CFrame = CFrame.new(0, 10, 20)
	camera.FieldOfView = 70
	local first = Scene.Start(Scene.Options({ ItemId = common.Id, Weight = 3000, Plan = UnboxPlan.parse("Hammer:Common|555|9.0"), Lucks = { [0] = 9 }, Base = base() }))
	advance(3, 1 / 30)
	check(first.joue and not first.fini, "chevauchement : la 1re lecture joue")
	-- RevealController.begin d'une nouvelle ouverture : finish(1re) → Stop, puis beginV22 → Start.
	Scene.Stop(first)
	Scene.Stop(first) -- deuxième fermeture : sans effet
	seen = { lucks = {}, perfects = 0, inPerfect = false, perfectBelow = true, last = {}, gui = false, scripted = false }
	local second = Scene.Start(Scene.Options({ ItemId = gold.Id, Weight = 3.2, Plan = UnboxPlan.parse("Hammer:Common|12|2.5"), Lucks = { [0] = 1, [1] = 2.5 }, Base = base() }))
	advance(0.25, 1 / 30)
	check(first.fini and first.erreur == nil, "chevauchement : la 1re lecture s'est retirée à l'image suivante, sans erreur")
	waitFini(second, 40)
	check(second.fini and second.joue and second.erreur == nil, `chevauchement : la 2e lecture joue jusqu'au bout ({tostring(second.erreur)})`)
	check(table.concat(seen.lucks, " | ") == "×1.00 LUCK | ×2.50 LUCK", `chevauchement : la 2e ne montre que sa LUCK ({table.concat(seen.lucks, " | ")}), jamais le ×9 de la 1re`)
	check(Film.Seance.mesures.Commun.tirage.id == gold.Id, "chevauchement : la 2e montre son objet")
	check(nothingLeft(), "chevauchement : rien ne reste")

	local closing = Scene.Start(Scene.Options({ ItemId = common.Id, Weight = 30, Effect = "Gold", Plan = UnboxPlan.parse("Hammer:Common|777|1.0"), Base = base() }))
	advance(4, 1 / 30)
	check(closing.joue and not closing.fini, "fermeture : la lecture joue")
	Scene.Stop(closing)
	waitFini(closing, 2)
	check(closing.fini and closing.erreur == nil, "fermeture pendant la lecture : rendu à l'image suivante, sans erreur")
	check(nothingLeft(), "fermeture pendant la lecture : rien ne reste (dossier, écran, sons, rayons, caméra)")

	local running = Scene.Start(Scene.Options({ ItemId = common.Id, Weight = 3.2, Plan = UnboxPlan.parse("Hammer:Common|12|1.0"), Base = base() }))
	local waiting = Scene.Start(Scene.Options({ ItemId = common.Id, Weight = 3.2, Plan = UnboxPlan.parse("Hammer:Common|12|1.0"), Base = base() }))
	advance(1, 1 / 30)
	check(running.joue and not waiting.joue, "une seule lecture à la fois : la suivante attend")
	Scene.Stop(waiting)
	waitFini(running, 30)
	waitFini(waiting, 2)
	check(running.fini and waiting.fini and not waiting.joue, "lecture arrêtée avant son départ : jamais jouée")
	check(nothingLeft(), "après les deux : rien ne reste")
end

-- 7. Référence (Cantin 15/12) : les trois films de la démo rejouables avec ses données (supérette, colis Commun,
-- PERFECT / GOOD / PERFECT, montée de la luck de la caisse) : LUCK de la démo en littéraux.
do
	local refs = {
		Commun = "×1.00 LUCK | ×1.40 LUCK | ×1.60 LUCK | ×2.00 LUCK | ×2.20 LUCK | ×2.40 LUCK | ×2.60 LUCK",
		Or = "×1.00 LUCK | ×1.40 LUCK | ×1.60 LUCK | ×2.00 LUCK | ×2.15 LUCK | ×2.30 LUCK | ×2.45 LUCK | ×2.60 LUCK",
	}
	for _, cas in { "Commun", "Or" } do
		seen = { lucks = {}, perfects = 0, inPerfect = false, perfectBelow = true, last = {}, gui = false, scripted = false }
		camera.CFrame = CFrame.new(0, 10, 20)
		camera.FieldOfView = 70
		local ref = Scene.Reference(cas)
		check(HUD_MASKS.CinemaV22Reference == true, `référence {cas} : HUD masqué pendant le film`)
		waitFini(ref, 40)
		advance(0.25, 1 / 30)
		check(HUD_MASKS.CinemaV22Reference == nil, `référence {cas} : HUD rendu après le film`)
		check(ref.fini and ref.erreur == nil, `référence {cas} : jouée jusqu'au bout ({tostring(ref.erreur)})`)
		check(table.concat(seen.lucks, " | ") == refs[cas], `référence {cas} : LUCK de la démo ({table.concat(seen.lucks, " | ")})`)
		check(Film.Seance.mesures[cas].tirage.chance == 2.6, `référence {cas} : tirage de tournage à ×2.60 (lu {Film.Seance.mesures[cas].tirage.chance})`)
		check(camera.CameraType == Enum.CameraType.Custom, `référence {cas} : caméra du joueur rendue`)
	end
end

summary("banc cinemav22 on")
