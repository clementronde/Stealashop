---------------------------------------------------------------- banc vitres889, partie « barre » (L-889, 13/12)
-- Faux Roblox du banc a300 (lu en place) ; vrais WindowController et shared/ ; faux Net (signaux client).
-- BARRE_MODE = "on"  : fichiers tels quels, hors DEV : la PROD d'aujourd'hui (allumé partout le 17/12, f0cd3ef2) ;
--              "off" : WindowHPOnGlass et WindowHPOnGlassDev à false : comme avant L-889.
-- Toutes les attentes sont des littéraux (valeurs de la ligne de liaison L-889 / UI-022 v4), jamais la formule du code.
local ON = BARRE_MODE == "on"
print(`== Banc vitres889, barre de PV posée sur la vitre (interrupteur {if ON then "allumé" else "coupé"})`)

do
	local src = SOURCES["shared/Config/Features.luau"]
	assert(src and string.find(src, "\tWindowHPOnGlass = true,\n", 1, true), "Features : WindowHPOnGlass pas allumé en PROD")
	if not ON then
		local count
		src, count = string.gsub(src, "\tWindowHPOnGlass(D?e?v?) = true,\n", "\tWindowHPOnGlass%1 = false,\n")
		assert(count == 2, "WindowHPOnGlass et WindowHPOnGlassDev à couper")
	end
	SOURCES["shared/Config/Features.luau"] = src
end

local CLIENT_SIGNALS = {}
FAKE_NET = { Server = {}, Client = setmetatable({}, {
	__index = function(t, name)
		local s = CLIENT_SIGNALS[name] or newSignal()
		CLIENT_SIGNALS[name] = s
		local remote = { Connect = function(_, fn) return s:Connect(fn) end }
		rawset(t, name, remote)
		return remote
	end,
}) }
SOURCES["shared/Net/Net.luau"] = "return FAKE_NET"
local function signal(name)
	local s = CLIENT_SIGNALS[name] or newSignal()
	CLIENT_SIGNALS[name] = s
	return s
end

local ROOTS = { shared = { ReplicatedStorage, "Shared" }, server = { ServerScriptService, "Server" }, client = { StarterPlayerScripts, "Client" } }
MODULES = {}
local keys = {}
for key in SOURCES do
	table.insert(keys, key)
end
table.sort(keys)
local function child(parent, name)
	return parent:FindFirstChild(name) or folder(parent, name)
end
for _, key in keys do
	local parts = string.split(key, "/")
	local root = ROOTS[parts[1]]
	local current = child(root[1], root[2])
	for i = 2, #parts - 1 do
		current = child(current, parts[i])
	end
	local name = string.gsub(parts[#parts], "%.luau$", "")
	MODULES[key] = moduleScript(current, name, key)
end

-- Propriétés de Roblox absentes du faux (ajout pur, sur nos instances seulement).
local function known(inst, key, value)
	rawget(inst, "_known")[key] = true
	rawget(inst, "_props")[key] = value
end

---------------------------------------------------------------- monde
new("Part", { Name = "Floor", Size = Vector3.new(800, 1, 800), CFrame = CFrame.new(0, -0.5, 0) }, Workspace)
local terrain = new("Terrain", { Name = "Terrain" }, Workspace)
-- Caméra : écran de téléphone 844 × 390 ; projection simple (10 px par stud en X et Y) pour l'écart d'impact.
local CAMERA = { ViewportSize = Vector2.new(844, 390) }
function CAMERA.WorldToViewportPoint(_, p)
	return Vector3.new(p.X * 10, -p.Y * 10, 1), true
end
rawget(Workspace, "_props").CurrentCamera = CAMERA

local ui = folder(folder(ReplicatedStorage, "Assets"), "UI")
-- BB_WindowHP de Clément en studs (38 × 6, décalage 3, portée 300) ; Bar un peu transparente, contour du texte.
local bb = new("BillboardGui", { Name = "BB_WindowHP", Size = UDim2.new(38, 0, 6, 0), StudsOffset = Vector3.new(0, 3, 0), MaxDistance = 300 }, ui)
known(bb, "SizeOffset", Vector2.new(0, 0))
local barT = new("Frame", { Name = "Bar", BackgroundTransparency = 0.2 }, bb)
new("Frame", { Name = "Fill", Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 0 }, barT)
local labelT = new("TextLabel", { Name = "Label", Text = "10 / 10", TextTransparency = 0 }, bb)
new("UIStroke", { Name = "Stroke", Transparency = 0.4 }, labelT)
-- Attribut de Clément sur le billboard : AimLiftPx 48 (au lieu des 40 de Config) ; les autres réglages : Config.
bb:SetAttribute("AimLiftPx", 48)

local map = folder(Workspace, "Map")
-- Magasin A : vitre 12 × 7 × 0,4 centrée en (0, 6, 0), face rue vers +Z ; fissures de Clément dans le modèle.
-- Magasin B : même vitre en (14, 6, 0), sans fissures.
local function store(name, id, x)
	local model = new("Model", { Name = name })
	model.WorldPivot = CFrame.new(x, 0, 0)
	local window = new("Part", { Name = "Window", Size = Vector3.new(12, 7, 0.4), CFrame = CFrame.new(x, 6, 0) }, model)
	window:SetAttribute("WindowId", id)
	window:SetAttribute("MaxHP", 10)
	window:SetAttribute("Broken", false)
	return model, window
end
local storeA, windowA = store("STORE_Z1_Superette", "A", 0)
local firstHit = new("Model", { Name = "Cracks_FirstHit" }, storeA)
local crackFirst = new("Part", { Name = "Line", Size = Vector3.new(1, 1, 0.05), CFrame = CFrame.new(0, 6, 0.25) }, firstHit)
local crack75 = new("Part", { Name = "Cracks_75", Size = Vector3.new(2, 2, 0.05), CFrame = CFrame.new(0, 6, 0.25) }, storeA)
local folder50 = new("Folder", { Name = "Cracks_50" }, storeA)
local crack50 = new("Part", { Name = "Line", Size = Vector3.new(3, 3, 0.05), CFrame = CFrame.new(0, 6, 0.25) }, folder50)
storeA.Parent = map
addTag(storeA, "NPCStore")
local storeB, windowB = store("STORE_Z1_Kiosque", "B", 14)
storeB.Parent = map
addTag(storeB, "NPCStore")

LOCAL = new("Player", { Name = "Ironix", UserId = 1 }, Players)
local OTHER = new("Player", { Name = "Clement", UserId = 2 }, Players)
local character = new("Model", { Name = "Ironix" })
local root = new("Part", { Name = "HumanoidRootPart", Size = Vector3.new(2, 2, 1), CFrame = CFrame.new(0, 4, 30.2) }, character)
new("Humanoid", {}, character)
character.Parent = Workspace
LOCAL.Character = character
Players.LocalPlayer = LOCAL
new("PlayerGui", { Name = "PlayerGui" }, LOCAL)
local playerGui = LOCAL.PlayerGui

local function hp(id, value, max)
	signal("WindowHP"):Fire(id, value, max)
end
local function hit(id, point, hitter)
	signal("WindowHit"):Fire(id, point, hitter)
end
-- Joueur à `d` studs devant la vitre A (face rue en z = 0,2), à la hauteur y = 4, décalé de `x`.
local function stand(d, x)
	root.CFrame = CFrame.new(x or 0, 4, 0.2 + d)
end
local function enabledBars()
	local n = 0
	for _, g in playerGui:GetChildren() do
		if g:IsA("BillboardGui") and g.Enabled then
			n += 1
		end
	end
	return n
end
local function vnear(a, b, eps)
	return a ~= nil and b ~= nil and (a - b).Magnitude <= (eps or 1e-3)
end

---------------------------------------------------------------- démarrage
local WC = requireModule(MODULES["client/Controllers/WindowController.luau"], "client")
WC.Init()
taskLib.spawn(WC.Start)
step(0.5)
local gA = playerGui:FindFirstChild("BB_WindowHP_A")
local gB = playerGui:FindFirstChild("BB_WindowHP_B")
check(gA ~= nil and gB ~= nil, "une copie de BB_WindowHP par vitre")
local sizeA0, offsetA0, maxA0 = gA.Size, gA.StudsOffset, gA.MaxDistance
check(gA.Enabled == false and gB.Enabled == false, "joueur à 30 studs, vitres pleines : aucune barre")
check(gA.Adornee == windowA and sizeA0.X.Offset == 0 and sizeA0.X.Scale > 0 and offsetA0.Y > 0, `barre d'origine : accrochée à la vitre, en studs, décalée vers le haut (lu : {sizeA0}, {offsetA0})`)

local function aim()
	return terrain:FindFirstChild("BB_WindowHP_Aim")
end

if not ON then
	print("\n== Coupé : comme avant")
	stand(5)
	step(0.5)
	check(gA.Enabled == true and gB.Enabled == true, "à 5 studs de A et 9,4 de B : les deux barres visibles (une par vitre proche)")
	check(gA.Adornee == windowA and gA.Size == sizeA0 and gA.StudsOffset == offsetA0 and gA.MaxDistance == maxA0, "A : accrochée à la vitre, taille, décalage et portée du modèle")
	check(gA.Bar.BackgroundTransparency == 0.2 and gA.Label.TextTransparency == 0 and gA.Label.Visible == true, "A : transparences et texte du modèle")
	stand(30)
	hp("B", 9, 10)
	step(0.5)
	check(gB.Enabled == true and gA.Enabled == false, "B entamée, joueur loin : B visible (comme avant), A cachée")
	hp("A", 7, 10)
	hit("A", Vector3.new(1, 5, 0.2), LOCAL)
	step(0.5)
	check(aim() == nil, "aucun point d'accroche du code dans Workspace.Terrain")
	check(crackFirst.LocalTransparencyModifier == 0 and crack75.LocalTransparencyModifier == 0 and crack50.LocalTransparencyModifier == 0, "fissures de Clément jamais touchées")
	check(enabledBars() == 2, "deux barres visibles (A et B entamées)")
	summary()
	return
end

print("\n== 1. Fissures : cachées sur une vitre pleine (B sans fissures : rien)")
check(crackFirst.LocalTransparencyModifier == 1 and crack75.LocalTransparencyModifier == 1 and crack50.LocalTransparencyModifier == 1, "Cracks_FirstHit, Cracks_75, Cracks_50 cachées à 10/10")

print("\n== 2. Au contact (5 studs) : une seule barre, posée sur la vitre, 100 %")
stand(5)
step(0.5)
check(gA.Enabled == true and gB.Enabled == false, "A visible, B (à 9,4 studs) cachée : une seule barre")
local a = aim()
check(a ~= nil and gA.Adornee == a, "A accrochée à notre point BB_WindowHP_Aim de Workspace.Terrain")
check(a ~= nil and vnear(a.Position, Vector3.new(0, 7, 0.2)), `point visé = point de la vitre le plus proche du joueur, à la hauteur de sa tête (racine 4 + HeadLift 3 = 7 ; Cantin 14/12), (0, 7, 0,2) (lu : {a and a.Position})`)
check(gA.StudsOffset == Vector3.new(0, 0, 0) and gA.MaxDistance == math.huge, "sans décalage en studs ni portée")
check(near(gA.Size.X.Offset, 244.76, 0.01) and near(gA.Size.Y.Offset, 34.106, 0.01) and gA.Size.X.Scale == 0 and gA.Size.Y.Scale == 0, `244,76 × 34,11 px sur un écran de 844 px (lu : {gA.Size.X.Offset} × {gA.Size.Y.Offset})`)
check(near(gA.SizeOffset.Y, 1.40736, 1e-3) and gA.SizeOffset.X == 0, `centre 48 px (attribut AimLiftPx) au-dessus du point : SizeOffset.Y = 48 / 34,11 (lu : {gA.SizeOffset.Y})`)
check(near(gA.Bar.BackgroundTransparency, 0.2) and near(gA.Label.TextTransparency, 0) and near(gA.Label.Stroke.Transparency, 0.4), "opacité 100 % : transparences du modèle")
check(gA.Label.Visible == true, "texte visible")

print("\n== 3. Plus loin = plus petite et plus effacée")
stand(11)
step(0.5)
check(near(gA.Size.X.Offset, 208.046, 0.01), `11 studs : 85 % de taille, 208,05 px (lu : {gA.Size.X.Offset})`)
check(near(gA.Bar.BackgroundTransparency, 0.3, 1e-3) and near(gA.Label.TextTransparency, 0.125, 1e-3) and near(gA.Label.Stroke.Transparency, 0.475, 1e-3), `11 studs : opacité 87,5 % (Bar {gA.Bar.BackgroundTransparency}, Label {gA.Label.TextTransparency})`)
check(gA.Label.Visible == true, "11 studs : texte visible")
stand(17)
step(0.5)
check(near(gA.Size.X.Offset, 140.737, 0.01), `17 studs : 57,5 % de taille, 140,74 px (lu : {gA.Size.X.Offset})`)
check(near(gA.Bar.BackgroundTransparency, 0.56, 1e-3) and near(gA.Label.TextTransparency, 0.45, 1e-3), `17 studs : opacité 55 % (Bar {gA.Bar.BackgroundTransparency})`)
check(gA.Label.Visible == true, "17 studs (57,5 %) : texte encore visible")
stand(19)
step(0.5)
check(gA.Enabled == true and gA.Label.Visible == false, "19 studs (49 % de taille, sous 55 %) : texte caché")

print("\n== 4. Au-delà de 20 studs : fondu de 0,18 s puis cachée, tout rendu")
stand(22)
step(0.1)
check(gA.Enabled == true and gA.Bar.BackgroundTransparency > 0.75, `0,1 s après : encore là, en train de s'effacer (Bar {gA.Bar.BackgroundTransparency})`)
step(0.3)
check(gA.Enabled == false and gB.Enabled == false, "0,4 s après : cachée")
check(gA.Adornee == windowA and gA.Size == sizeA0 and gA.StudsOffset == offsetA0 and gA.MaxDistance == maxA0, "taille, décalage, portée et accroche du modèle rendus")
check(near(gA.Bar.BackgroundTransparency, 0.2) and near(gA.Label.TextTransparency, 0) and gA.Label.Visible == true, "transparences et texte du modèle rendus")

print("\n== 5. Première vitre du tuto : visible jusqu'à 26 studs")
LOCAL:SetAttribute("TutorialStep", 1)
stand(24)
step(0.5)
check(gA.Enabled == true and gB.Enabled == false, "étape 1, 24 studs : A visible (seule)")
check(near(gA.Size.X.Offset, 110.142, 0.01) and near(gA.Bar.BackgroundTransparency, 0.72, 1e-3) and gA.Label.Visible == false, `24 studs : 45 % de taille, opacité 35 %, sans texte (lu : {gA.Size.X.Offset}, {gA.Bar.BackgroundTransparency})`)
stand(27)
step(0.5)
check(gA.Enabled == false, "étape 1, 27 studs : cachée")
LOCAL:SetAttribute("TutorialStep", 3)
stand(24)
step(0.5)
check(gA.Enabled == false, "étape 3 (plus la vitrine), 24 studs : cachée")
LOCAL:SetAttribute("TutorialStep", 0)

print("\n== 6. Deux vitres entamées et proches : une seule barre, la plus proche")
hp("A", 9, 10)
hp("B", 9, 10)
stand(5)
step(0.5)
check(enabledBars() == 1 and gA.Enabled == true, "A (5 studs) seule visible, B entamée (9,4 studs) cachée")
check(gA.Label.Text == "9 / 10", `texte de A à jour : « {gA.Label.Text} »`)
stand(5, 13)
step(0.5)
check(enabledBars() == 1 and gB.Enabled == true and gA.Enabled == false, "devant B : B seule visible, A rendue tout de suite")
check(gA.Size == sizeA0 and gA.Adornee == windowA, "A rendue à son modèle")
check(gB.Label.Text == "9 / 10", `texte de B à jour : « {gB.Label.Text} »`)

print("\n== 7. Coups du joueur : point d'impact, écart sous 12 px ignoré, lissage")
stand(5)
step(0.5)
local P1 = Vector3.new(1, 5, 0.2)
local P1t = Vector3.new(1, 7, 0.2) -- impact P1 ramené au-dessus de la tête (racine 4 + HeadLift 3 ; Cantin 14/12)
hit("A", P1, LOCAL)
step(0.5)
a = aim()
check(a ~= nil and vnear(a.Position, P1t), `premier coup : barre au point d'impact (lu : {a and a.Position})`)
stand(5, 2)
step(0.5)
check(vnear(a.Position, P1t), "le joueur bouge : la barre reste au point d'impact")
hit("A", Vector3.new(1.5, 5, 0.2), LOCAL)
step(0.5)
check(vnear(a.Position, P1t), "impact à 5 px du précédent : la barre ne bouge pas")
local P3 = Vector3.new(3, 5, 0.2)
local P3t = Vector3.new(3, 7, 0.2)
hit("A", P3, LOCAL)
step(3 / 60)
check(a.Position.X > 1.5 and a.Position.X < 2.95, `impact à 20 px : la barre glisse vers lui (x = {a.Position.X} après 3 images)`)
step(0.5)
check(vnear(a.Position, P3t, 1e-2), `puis y arrive (lu : {a.Position})`)
hit("A", Vector3.new(-4, 5, 0.2), OTHER)
step(0.5)
check(vnear(a.Position, P3t, 1e-2), "coup d'un autre joueur : la barre ne bouge pas")

print("\n== 8. Fissures aux seuils de PV")
check(crackFirst.LocalTransparencyModifier == 0 and crack75.LocalTransparencyModifier == 1 and crack50.LocalTransparencyModifier == 1, "9/10 : Cracks_FirstHit seule")
hp("A", 7, 10)
step(0.3)
check(crackFirst.LocalTransparencyModifier == 0 and crack75.LocalTransparencyModifier == 0 and crack50.LocalTransparencyModifier == 1, "7/10 : + Cracks_75")
hp("A", 5, 10)
step(0.3)
check(crack50.LocalTransparencyModifier == 0, "5/10 : + Cracks_50")

print("\n== 9. Casse : barre rendue et cachée, fissures cachées ; reconstruction : vitre neuve")
windowA:SetAttribute("Broken", true)
step(0.1)
check(gA.Enabled == false and gA.Size == sizeA0 and gA.Adornee == windowA, "cassée : cachée, rendue à son modèle")
check(crackFirst.LocalTransparencyModifier == 1 and crack75.LocalTransparencyModifier == 1 and crack50.LocalTransparencyModifier == 1, "cassée : fissures cachées")
step(0.5)
check(gA.Enabled == false and gB.Enabled == true and enabledBars() == 1, "A cassée : B (7,8 studs), la vitre intacte la plus proche, prend la seule barre")
windowA:SetAttribute("Broken", false)
step(0.5)
check(gA.Enabled == true and gA.Label.Text == "10 / 10" and gA.Adornee == aim(), "reconstruite : A de nouveau suivie, pleine")
check(crackFirst.LocalTransparencyModifier == 1 and crack75.LocalTransparencyModifier == 1 and crack50.LocalTransparencyModifier == 1, "reconstruite : fissures cachées")
check(enabledBars() == 1, "toujours une seule barre")

print("\n== Sortie")
local warnsOut = 0
for _, line in LOG do
	if line.kind == "WARN" then
		warnsOut += 1
		print("    " .. line.text)
	end
end
check(warnsOut == 0, "aucun avertissement")
summary()
