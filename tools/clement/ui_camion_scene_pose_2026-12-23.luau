--!nonstrict
-- ui_camion_scene_pose_2026-12-23.luau : écran NEUF StarterGui.UI_TruckGuide (scène d'arrivée du camion et repère ensuite).
-- Mise en scène A choisie par Clément le 23/12 (P/camion/film_A.mp4). Tout est éteint : rien ne change tant que le code ne le lit pas.
-- En Edit, DEV ou LAB, par l'opérateur. DRY_RUN = true : rien n'est écrit, le script construit à part et vérifie.
-- REVERT = true (avec DRY_RUN = false) : retire l'écran neuf (ou remet celui d'avant s'il y en avait un).
-- Images : Truck et Rays viennent de UI_EventTop (à poser AVANT), la batte de l'icône ICON_TOOL_Bat, la pointe de
-- publier_camion_scene_2026-12-23.ps1, qui écrit le _pret ; c'est le _pret qu'on lance pour poser. Aucun script dans l'UI.

local DRY_RUN = true
local REVERT = false
local SCREEN, BACKUP_FOLDER = "UI_TruckGuide", "2026-12-23_UI_camion_scene"
local PLACES = { [131580149465482] = "DEV", [97573431489081] = "LAB" }

local ServerStorage = game:GetService("ServerStorage")
local StarterGui = game:GetService("StarterGui")
local InsertService = game:GetService("InsertService")
local History = game:GetService("ChangeHistoryService")
assert(game:GetService("RunService"):IsEdit(), "camion : à lancer en Edit, pas en Play.")
assert(PLACES[game.PlaceId], `camion : place {game.PlaceId} refusée (DEV ou LAB seulement).`)

local gui = StarterGui:FindFirstChild(SCREEN)
local backups = ServerStorage:FindFirstChild("MapBackups")
local saved = backups and backups:FindFirstChild(BACKUP_FOLDER)
local old = saved and saved:FindFirstChild(SCREEN)

if REVERT then
	if DRY_RUN then
		print(`[{SCREEN}] DRY_RUN REVERT : l'écran serait {if old then "remis comme avant" else "retiré"}.`)
		return
	end
	if gui then gui:Destroy() end
	if old then old:Clone().Parent = StarterGui end
	History:SetWaypoint("UI camion REVERT")
	print(`[{SCREEN}] {if old then "écran d'avant remis" else "écran neuf retiré"}.`)
	return
end

-- Images ---------------------------------------------------------------------------------------------------------
local DECALS = {
	["Arrow"] = "",
}
local IMG, missing = {}, {}
if DECALS.Arrow ~= "" then
	local ok, model = pcall(function() return InsertService:LoadAsset(tonumber(DECALS.Arrow)) end)
	local decal = ok and model and model:FindFirstChildWhichIsA("Decal", true)
	if decal then IMG.Arrow = decal.Texture end
	if ok and model then model:Destroy() end
end
local top = StarterGui:FindFirstChild("UI_EventTop")
local looks = top and top:FindFirstChild("Looks", true)
local lookTruck = looks and looks:FindFirstChild("Truck")
local topIcon = lookTruck and lookTruck:FindFirstChild("Icon")
local topRays = top and top:FindFirstChild("Rays", true)
if topIcon then IMG.Truck = topIcon.Image end
if topRays then IMG.Rays = topRays.Image end
local assets = game:GetService("ReplicatedStorage"):FindFirstChild("Assets")
local bat = assets and assets:FindFirstChild("ICON_TOOL_Bat", true)
if bat and bat:IsA("Decal") then IMG.Bat = bat.Texture elseif bat and bat:IsA("ImageLabel") then IMG.Bat = bat.Image end
for _, key in { "Arrow", "Truck", "Rays", "Bat" } do
	if not IMG[key] or IMG[key] == "" then table.insert(missing, key) end
end

-- Briques (mêmes polices, contours et dégradés que UI_EventTop) ----------------------------------------------------
local MID = Vector2.new(0.5, 0.5)
local INK = Color3.fromHex("#0c0d1c")
local GUY = Font.new("rbxasset://fonts/families/LuckiestGuy.json")
local HEAVY = Font.new("rbxasset://fonts/families/Montserrat.json", Enum.FontWeight.Heavy)
local made = 0
local function new(class, name, parent, props)
	local i = Instance.new(class)
	i.Name = name
	if i:IsA("GuiObject") then
		i.AnchorPoint, i.Position, i.BorderSizePixel, i.BackgroundTransparency = MID, UDim2.fromScale(0.5, 0.5), 0, 1
	end
	for k, v in props do i[k] = v end
	i.Parent = parent
	made += 1
	return i
end
local function scale(parent, name) return new("UIScale", name, parent, { Scale = 1 }) end
local function gradient(parent, a, b)
	return new("UIGradient", "Look", parent, { Rotation = 90, Color = ColorSequence.new(Color3.fromHex(a), Color3.fromHex(b)) })
end
local function box(name, parent, inset, radius, color, z)
	local f = new("Frame", name, parent, { Size = UDim2.new(1, -inset, 1, -inset), BackgroundTransparency = 0, BackgroundColor3 = color, ZIndex = z })
	new("UICorner", "Corner", f, { CornerRadius = UDim.new(0, radius) })
	return f
end
local function text(name, parent, words, font, size, w, x, y, props)
	local t = new("TextLabel", name, parent, {
		Text = words, FontFace = font, TextScaled = true, TextWrapped = true, TextColor3 = Color3.new(1, 1, 1),
		Position = UDim2.new(x[1], x[2], y[1], y[2]), Size = UDim2.fromOffset(w, math.ceil(size * 1.25)), ZIndex = 5,
	})
	for k, v in props or {} do t[k] = v end
	new("UITextSizeConstraint", "Limit", t, { MaxTextSize = size, MinTextSize = 1 })
	new("UIStroke", "Contour", t, {
		Color = INK, Thickness = 0.085, LineJoinMode = Enum.LineJoinMode.Round,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual, StrokeSizingMode = Enum.StrokeSizingMode.ScaledSize,
	})
	return t
end
local function image(name, parent, key, w, h, x, y, z)
	return new("ImageLabel", name, parent, { Image = IMG[key] or "", ScaleType = Enum.ScaleType.Fit, Size = UDim2.fromOffset(w, h), Position = UDim2.new(x[1], x[2], y[1], y[2]), ZIndex = z })
end

local root = Instance.new("ScreenGui")
root.Name = SCREEN
root.Enabled = false -- le code l'allume
root.ResetOnSpawn = false
root.DisplayOrder = 9 -- juste au-dessus de UI_EventTop (8), sous l'alerte de vol (21) et les fenêtres
root.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
root.ScreenInsets = Enum.ScreenInsets.None
-- échelles de l'écran, les mêmes que UI_EventTop
for key, value in { ScalePhone = 1, ScaleLarge = 1.2, ScaleFull = 1.6 } do root:SetAttribute(key, value) end

-- 1. La scène ------------------------------------------------------------------------------------------------------
local scene = new("Frame", "Scene", root, { Size = UDim2.fromScale(1, 1), Visible = false })
new("TextButton", "SkipHit", scene, { Size = UDim2.fromScale(1, 1), Text = "", AutoButtonColor = false, ZIndex = 1 }) -- tout l'écran passe la scène
text("SkipLabel", scene, "TAP TO SKIP", HEAVY, 12, 110, { 1, -67 }, { 1, -20 }, { TextXAlignment = Enum.TextXAlignment.Right })

local banner = new("Frame", "Banner", scene, { Size = UDim2.fromOffset(386, 76), Position = UDim2.new(0.5, 0, 0, 60), Visible = false, ZIndex = 4 })
scale(banner, "DeviceScale")
local pop = new("Frame", "Pop", banner, { Size = UDim2.fromScale(1, 1) })
scale(pop, "PopScale")
box("Border", pop, 0, 9, Color3.fromHex("#080818"), 1)
box("Edge", pop, 4.4, 7, Color3.new(1, 1, 1), 2)
for name, colors in { Incoming = { "#FF9D3C", "#C2500E" }, Crash = { "#FF6A4D", "#B01F1A" } } do
	local face = box("Face" .. name, pop, 8.4, 5, Color3.new(1, 1, 1), 3)
	face.Visible = name == "Incoming"
	gradient(face, colors[1], colors[2])
	new("ImageLabel", "Rays", face, { Image = IMG.Rays or "", ScaleType = Enum.ScaleType.Crop, Size = UDim2.fromScale(1, 1) })
end
image("EventIcon", pop, "Truck", 84, 74, { 0, 44 }, { 0.5, 0 }, 4)
gradient(text("EventTitle", pop, "TRUCK INCOMING!", GUY, 31, 280, { 0, 236 }, { 0, 27 }, { TextXAlignment = Enum.TextXAlignment.Left }), "#FFFFFF", "#FFE3B0")
gradient(text("EventText", pop, "ZONE 3", HEAVY, 20, 280, { 0, 236 }, { 0, 55 }, { TextXAlignment = Enum.TextXAlignment.Left }), "#FFFCB8", "#FFE11E")

local prompt = new("Frame", "Prompt", scene, { Size = UDim2.fromOffset(380, 50), Position = UDim2.new(0.5, 0, 1, -44), Visible = false, ZIndex = 4 })
scale(prompt, "DeviceScale")
local promptPop = new("Frame", "Pop", prompt, { Size = UDim2.fromScale(1, 1) })
scale(promptPop, "PopScale")
text("CratesText", promptPop, "CRATES INSIDE!", GUY, 36, 370, { 0.5, 0 }, { 0.5, 0 })
text("HitText", promptPop, "HIT THE TRUCK!", GUY, 36, 370, { 0.5, 0 }, { 0.5, 0 }, { TextColor3 = Color3.fromHex("#FFD64A"), Visible = false })
-- la batte : le code la place sur le camion à l'écran, puis fait tourner Swing (deux coups)
local batBox = new("Frame", "Bat", scene, { Size = UDim2.fromOffset(150, 150), Visible = false, ZIndex = 4 })
scale(batBox, "DeviceScale")
local swing = new("Frame", "Swing", batBox, { Size = UDim2.fromScale(1, 1) })
image("Icon", swing, "Bat", 130, 130, { 0.5, 0 }, { 0.5, 0 }, 4)

-- 2. Le repère, tant que le camion est là ----------------------------------------------------------------------------
-- Le code place Marker : au-dessus du camion, ou au bord de l'écran quand il est hors champ (alors ArrowSide, tournée de 0 ou 180).
local marker = new("Frame", "Marker", root, { Size = UDim2.fromOffset(150, 100), Visible = false, ZIndex = 1 })
scale(marker, "DeviceScale")
local markerPop = new("Frame", "Pop", marker, { Size = UDim2.fromScale(1, 1) })
scale(markerPop, "PopScale")
image("EventIcon", markerPop, "Truck", 52, 42, { 0.5, 0 }, { 0, 22 }, 4)
text("ZoneLabel", markerPop, "ZONE 3", GUY, 17, 110, { 0.5, 0 }, { 0, 53 }, { TextColor3 = Color3.fromHex("#FFD64A") })
text("DistanceLabel", markerPop, "357 m", HEAVY, 12, 90, { 0.5, 0 }, { 0, 71 })
image("ArrowDown", markerPop, "Arrow", 16, 16, { 0.5, 0 }, { 0, 88 }, 4).Rotation = 90
image("ArrowSide", markerPop, "Arrow", 28, 28, { 0.5, 48 }, { 0, 24 }, 4).Visible = false

-- Contrôles --------------------------------------------------------------------------------------------------------
local problems = {}
for path, class in {
	["Scene.SkipHit"] = "TextButton", ["Scene.SkipLabel"] = "TextLabel", ["Scene.Banner.DeviceScale"] = "UIScale",
	["Scene.Banner.Pop.PopScale"] = "UIScale", ["Scene.Banner.EventTitle"] = "TextLabel", ["Scene.Banner.EventText"] = "TextLabel",
	["Scene.Banner.FaceIncoming"] = "Frame", ["Scene.Banner.FaceCrash"] = "Frame", ["Scene.Prompt.CratesText"] = "TextLabel",
	["Scene.Prompt.HitText"] = "TextLabel", ["Scene.Bat.Swing"] = "Frame", ["Marker.EventIcon"] = "ImageLabel",
	["Marker.ZoneLabel"] = "TextLabel", ["Marker.DistanceLabel"] = "TextLabel", ["Marker.ArrowDown"] = "ImageLabel", ["Marker.ArrowSide"] = "ImageLabel",
} do
	local current = root
	for segment in string.gmatch(path, "[^%.]+") do current = current and current:FindFirstChild(segment, true) end
	if not current or current.ClassName ~= class then table.insert(problems, path) end
end
for _, d in root:GetDescendants() do
	if d:IsA("LuaSourceContainer") then table.insert(problems, "script " .. d.Name) end
	if d:IsA("UIScale") and d.Parent.AnchorPoint ~= MID then table.insert(problems, "ne grossit pas depuis son milieu : " .. d.Parent.Name) end
end
-- marge de 8 px au bord d'un téléphone de 844 x 390 (contour des textes compris)
for _, m in { { "Banner", 60 - 38 }, { "Prompt", 44 - 25 }, { "SkipLabel haut", 20 - 8 }, { "SkipLabel droite", 67 - 55 } } do
	if m[2] < 8 then table.insert(problems, "marge " .. m[1]) end
end
print(`[{SCREEN}] {made} éléments construits (avant : {if gui then #gui:GetDescendants() else 0}). Images manquantes : {if #missing > 0 then table.concat(missing, ", ") else "aucune"}.`)
if #problems > 0 then
	root:Destroy()
	error("camion : " .. table.concat(problems, ", "))
end
if DRY_RUN then
	root:Destroy()
	print(`[{SCREEN}] DRY_RUN : contrat bon, rien n'est écrit. Passer DRY_RUN à false pour poser.`)
	return
end
if #missing > 0 then
	root:Destroy()
	error("camion : il manque des images, rien n'est écrit : " .. table.concat(missing, ", "))
end
if gui then
	if not backups then backups = new("Folder", "MapBackups", ServerStorage, {}) end
	if not saved then saved = new("Folder", BACKUP_FOLDER, backups, {}) end
	if not old then gui:Clone().Parent = saved end
	gui:Destroy()
end
root.Parent = StarterGui
History:SetWaypoint("UI camion " .. SCREEN)
print(`[{SCREEN}] posé, éteint. Retour arrière : REVERT = true.`)
