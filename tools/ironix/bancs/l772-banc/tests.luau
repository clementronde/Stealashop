--!nocheck
-- Scénarios l772 (12/12, L-772, Clément ; feu vert de Cantin).
--   F1 point Flat : panneau couché (face de Board vers le haut, haut du texte vers la vitre, lisible depuis la rue), seul
--      Board reste, ni collision ni requête ni toucher, face du dessus 0,05 au-dessus du sol (rayon) ou du point (sans sol)
--   F2 BB_StoreInfo caché pour ce magasin (les autres gardent le leur)
--   F3 sans Flat : pose debout comme avant (a94) ; BB_StoreInfo gardé
--   F4 interrupteur StoreReqSignFlat coupé : comme avant, Flat ignoré, BB_StoreInfo gardé
--   F5 contrat : Attributes.Flat, ReqSignPoint, Lid/Ribbon facultatif et muet

-- CFrame.fromMatrix manque au faux Roblox (ajout de ce banc) : colonnes droite, haut, arrière.
do
	local mt = getmetatable(CFrame.new(0, 0, 0))
	CFrame.fromMatrix = function(pos, r, u, b)
		return setmetatable({ p = pos, r = { r.X, u.X, b.X, r.Y, u.Y, b.Y, r.Z, u.Z, b.Z } }, mt)
	end
end
SOURCES["shared/Net/Net.luau"] = [[ return { Client = {} } ]]
if FLAT_OFF then
	local f = SOURCES["shared/Config/Features.luau"]
	local g, n1 = string.gsub(f, "StoreReqSignFlat = true", "StoreReqSignFlat = false")
	local g2, n2 = string.gsub(g, "StoreReqSignFlatDev = true", "StoreReqSignFlatDev = false")
	assert(n1 == 1 and n2 == 1, "interrupteurs StoreReqSignFlat introuvables dans Config/Features")
	SOURCES["shared/Config/Features.luau"] = g2
end
-- 25/12 (L-1050 point 19) : les panneaux montrés seulement de près (StoreInfoNear) ont leur banc, ecrans2512 ; coupés ici : ce banc
-- juge la pose de L-772, BB_StoreInfo à l'InfoPoint.
for _, name in { "StoreInfoNear", "StoreInfoNearDev" } do
	SOURCES["shared/Config/Features.luau"] = string.gsub(SOURCES["shared/Config/Features.luau"], "\n\t" .. name .. " = true,", "\n\t" .. name .. " = false,")
end
PROPS.TextLabel.TextColor3 = Color3.new(1, 1, 1)

local Shared = folder(ReplicatedStorage, "Shared")
do
	local keys = {}
	for key in SOURCES do
		if string.sub(key, 1, 7) == "shared/" then
			table.insert(keys, key)
		end
	end
	table.sort(keys)
	for _, key in keys do
		local parts = string.split(string.sub(key, 8), "/")
		local parent = Shared
		for i = 1, #parts - 1 do
			parent = parent:FindFirstChild(parts[i]) or folder(parent, parts[i])
		end
		moduleScript(parent, string.gsub(parts[#parts], "%.luau$", ""), key)
	end
end
local Controllers = folder(folder(StarterPlayerScripts, "Client"), "Controllers")
local InfoModule = moduleScript(Controllers, "StoreInfoController", "client/Controllers/StoreInfoController.luau")
local SignModule = moduleScript(Controllers, "StoreReqSignController", "client/Controllers/StoreReqSignController.luau")
local Config = Shared:FindFirstChild("Config")
local Features = requireModule(Config:FindFirstChild("Features"), "client")
local Models = requireModule(Shared:FindFirstChild("Contract"):FindFirstChild("Models"), "client")
local Attributes = requireModule(Shared:FindFirstChild("Contract"):FindFirstChild("Attributes"), "client")
local Find = requireModule(Shared:FindFirstChild("Contract"):FindFirstChild("Find"), "client")

local function new(class, name, parent)
	local inst = InstanceAPI.new(class)
	inst.Name = name
	if parent then
		inst.Parent = parent
	end
	return inst
end
local function part(name, parent, cframe, size)
	local p = new("Part", name, parent)
	p.CFrame = cframe
	if size then
		p.Size = size
	end
	return p
end
local function close(a, b, eps)
	return (a - b).Magnitude <= (eps or 1e-3)
end

-- Modèle StoreReqSign (comme a94) : Foot en PrimaryPart (poteau), Board 7 × 4,5 × 0,4, loin de l'origine.
local AssetsUI = folder(folder(ReplicatedStorage, "Assets"), "UI")
local template = new("Model", "StoreReqSign", nil)
template.WorldPivot = CFrame.new(100, 10, 0)
part("Foot", template, CFrame.new(100, 10.9, 0), Vector3.new(1.3, 0.6, 1.3))
local tBoard = part("Board", template, CFrame.new(100, 13.45, 0), Vector3.new(7, 4.5, 0.4))
local tGui = new("SurfaceGui", "SignGui", tBoard)
new("TextLabel", "StoreName", tGui).Text = "Mini Mart"
new("TextLabel", "SpeedReq", tGui).Text = "Speed 16"
new("TextLabel", "StrengthReq", tGui).Text = "Strength 1"
template.Parent = AssetsUI

-- BB_StoreInfo (comme a42), en StudsOffset sans UDim2.
PROPS.BillboardGui.StudsOffset = Vector3.new(0, 1, 0)
PROPS.BillboardGui.Adornee = NONE
PROPS.BillboardGui.ResetOnSpawn = true
PROPS.BillboardGui.MaxDistance = 60 -- 23/12 : lu par StoreInfoFar (Cantin 14/12, panneau vu 2 fois plus loin), allumé en PROD le 17/12
local info = new("BillboardGui", "BB_StoreInfo", AssetsUI)
for _, name in { "StoreName", "HP", "Damage", "Speed" } do
	new("TextLabel", name, info).Text = name
end

-- Magasins (la rue est du côté +X : LookVector du point = +X) ; chaque magasin a InfoPoint (accroche de BB_StoreInfo).
local STREET = CFrame.Angles(0, -math.pi / 2, 0)
local Map = folder(Workspace, "Map")
local function store(name, zone, x, flatAttribute)
	local model = new("Model", name, nil)
	local bounds = part("Bounds", model, CFrame.new(x, 7, 0), Vector3.new(20, 14, 20))
	local point = new("Attachment", "ReqSignPoint", bounds)
	point.CFrame = CFrame.new(12, -7, 2) * STREET -- monde : (x + 12, 0, 2), au sol (y = 0)
	if flatAttribute ~= nil then
		point:SetAttribute("Flat", flatAttribute)
	end
	new("Attachment", "InfoPoint", bounds).CFrame = CFrame.new(0, 5, 0)
	model:SetAttribute("Zone", zone)
	model.Parent = Map
	addTag(model, "NPCStore")
	return model
end
local sFlat = store("STORE_Z1_Superette", 1, 0, true)
local sUp = store("STORE_Z3_Electronique", 3, 400, nil)
local sFalse = store("STORE_Z6_Banque", 6, 800, false)

local alice = new("Player", "Alice", Players)
new("PlayerGui", "PlayerGui", alice)
alice:SetAttribute("Damage", 1)
alice:SetAttribute("WalkSpeed", 16)
rawget(Players, "_props").LocalPlayer = alice
CLIENT_PLAYER = alice

local Signs = requireModule(SignModule, "client")
local Infos = requireModule(InfoModule, "client")
taskLib.spawn(Infos.Start)
taskLib.spawn(Signs.Start)
advance(0.2)

local function signOf(storeModel)
	local f = Workspace:FindFirstChild("StoreReqSigns")
	return f and f:FindFirstChild(`StoreReqSign_{storeModel.Name}`)
end
local function anchorOf(storeModel)
	for _, p in Infos.GetPanels() do
		if p.Store == storeModel.Name then
			return p.Anchor
		end
	end
	return "absent"
end

if FLAT_OFF then
	---------------------------------------------------------------- F4
	print("== F4 StoreReqSignFlat coupé")
	check(Features.StoreReqSignFlat == false and Features.StoreReqSignFlatDev == false, "interrupteurs coupés")
	for _, s in { sFlat, sUp, sFalse } do
		local sign = signOf(s)
		check(sign ~= nil and sign:FindFirstChild("Foot") ~= nil, `{s.Name} : panneau debout, poteau gardé (Flat ignoré)`)
		local board = sign and sign:FindFirstChild("Board")
		check(board ~= nil and close(board.CFrame.LookVector, Vector3.new(1, 0, 0)), `{s.Name} : face de Board vers la rue (+X)`)
		check(board ~= nil and board.CanQuery == true and board.CanTouch == true, `{s.Name} : pièces comme avant`)
		check(anchorOf(s) == "InfoPoint", `{s.Name} : BB_StoreInfo gardé`)
	end
else
---------------------------------------------------------------- F1
print("== F1 point Flat : panneau couché")
do
	local sign = signOf(sFlat)
	check(sign ~= nil, "panneau posé devant le magasin Flat")
	local board = sign and sign:FindFirstChild("Board")
	check(board ~= nil and sign:FindFirstChild("Foot") == nil, "seul Board reste (poteau retiré)")
	if board then
		check(close(board.CFrame.LookVector, Vector3.new(0, 1, 0)), `face de Board vers le haut : {board.CFrame.LookVector}`)
		-- le haut du texte (UpVector) pointe vers la vitre : opposé au LookVector du point (+X, la rue)
		check(close(board.CFrame.UpVector, Vector3.new(-1, 0, 0)), `haut du texte vers la vitre (−X) : {board.CFrame.UpVector}`)
		-- le lecteur est sur la chaussée (+X), tourné vers −X : sa droite est −Z ; le texte d'une face Front court le long
		-- de −RightVector : RightVector = +Z
		check(close(board.CFrame.RightVector, Vector3.new(0, 0, 1)), `texte lisible depuis la rue (RightVector +Z) : {board.CFrame.RightVector}`)
		local topY = board.CFrame.Position.Y + board.Size.Z / 2
		check(math.abs(topY - 0.05) < 1e-3, `sans sol sous le point : face du dessus à la hauteur du point + 0,05 ({topY})`)
		check(math.abs(board.CFrame.Position.X - 12) < 1e-3 and math.abs(board.CFrame.Position.Z - 2) < 1e-3, "centré sur le point en X et Z")
		check(board.CanCollide == false and board.CanQuery == false and board.CanTouch == false, "ni collision, ni requête, ni toucher")
		check(board.Anchored == true, "ancré")
		check(Find.path(sign, "SpeedReq") ~= nil and string.find(Find.path(sign, "SpeedReq").Text, "^Speed ") ~= nil and string.find(Find.path(sign, "StrengthReq").Text, "^Strength ") ~= nil, `textes écrits : {Find.path(sign, "SpeedReq") and Find.path(sign, "SpeedReq").Text}`)
	end
	check(template.Parent == AssetsUI and template:FindFirstChild("Foot") ~= nil, "modèle de Clément intact")
end
-- avec un sol 1 stud plus bas que le point : face du dessus à 0,05 au-dessus du sol (rayon vers le bas)
do
	WALLS = { { cframe = CFrame.new(12, -3, 2), size = Vector3.new(30, 6, 30), part = new("Part", "Sol", Workspace) } } -- dessus à y = 0
	WALLS[1].cframe = CFrame.new(12, -4.5, 2) -- dessus à y = −1,5
	local f = Workspace:FindFirstChild("StoreReqSigns")
	signOf(sFlat):Destroy()
	CollectionServiceRemoved(sFlat, "NPCStore")
	addTag(sFlat, "NPCStore")
	advance(0.2)
	local board = signOf(sFlat) and signOf(sFlat):FindFirstChild("Board")
	check(board ~= nil, "panneau reposé")
	if board then
		local topY = board.CFrame.Position.Y + board.Size.Z / 2
		check(math.abs(topY - (-1.5 + 0.05)) < 0.3, `sol à y = −1,5 : face du dessus à ≈ −1,45 ({topY})`)
	end
	WALLS = {}
end

---------------------------------------------------------------- F2
print("== F2 BB_StoreInfo")
check(anchorOf(sFlat) == nil, `magasin Flat : plus de BB_StoreInfo ({tostring(anchorOf(sFlat))})`)
check(anchorOf(sUp) == "InfoPoint", `magasin sans Flat : BB_StoreInfo gardé ({tostring(anchorOf(sUp))})`)
check(anchorOf(sFalse) == "InfoPoint", `Flat = false : BB_StoreInfo gardé ({tostring(anchorOf(sFalse))})`)
do
	local n = 0
	for _, g in alice:FindFirstChild("PlayerGui"):GetChildren() do
		if g.Name == "BB_StoreInfo_STORE_Z1_Superette" then
			n += 1
		end
	end
	check(n == 0, "aucun BB_StoreInfo dans le PlayerGui pour le magasin Flat")
end

---------------------------------------------------------------- F3
print("== F3 sans Flat : comme avant")
do
	for _, s in { sUp, sFalse } do
		local sign = signOf(s)
		check(sign ~= nil and sign:FindFirstChild("Foot") ~= nil, `{s.Name} : panneau debout, poteau gardé`)
		local board = sign and sign:FindFirstChild("Board")
		if board then
			local look = board.CFrame.LookVector
			check(close(look, Vector3.new(1, 0, 0)), `{s.Name} : face de Board vers la rue (+X)`)
			check(board.CanQuery == true and board.CanTouch == true, `{s.Name} : CanQuery et CanTouch d'avant`)
		end
	end
end

end

---------------------------------------------------------------- F5
print("== F5 contrat")
do
	check(Attributes.Flat ~= nil and Attributes.Flat.Name == "Flat", "Attributes.Flat au contrat")
	local point
	for _, p in Models.Store.Parts do
		if p.Name == "ReqSignPoint" then
			point = p
		end
	end
	check(point ~= nil and point.Optional == true and point.Class == "Attachment" and string.find(point.Note or "", "L-108", 1, true) ~= nil, "ReqSignPoint facultatif")
	local ribbon
	for _, p in Models.Box.Parts do
		if p.Name == "Ribbon" then
			ribbon = p
		end
	end
	check(ribbon ~= nil and ribbon.Optional == true and ribbon.Silent == true, "Lid/Ribbon des colis : facultatif et muet (ni erreur ni avertissement)")
	for _, p in Models.Box.Parts do
		if p.Name ~= "Ribbon" and p.Optional and p.Name ~= "Body" and p.Name ~= "Inside" then
			check(false, `autre pièce facultative de colis : {p.Name}`)
		end
	end
end

summary()
