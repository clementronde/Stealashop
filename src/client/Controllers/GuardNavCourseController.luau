--!strict
-- GuardNavCourseController (client, Cantin 06/12 : « prépare un court parcours où je longe Shelf_A_EndA, tourne à angle
-- droit, réapparais brièvement à la vue du vigile, puis sors du magasin ») : outil de test du déplacement des vigiles
-- (Features.GuardNavV2, Guard/Nav), en Studio et dans les jeux DEV et TEST seulement. Rien n'est posé dans la place :
-- quand le serveur pose workspace:SetAttribute("GuardNavCourse", true) (barre de commande, côté serveur), ce client
-- dessine chez lui, dans un dossier GuardNavCourse du Workspace :
--   - des repères numérotés au sol dans la Supérette (STORE_Z1_Superette), placés d'après Shelf_A_EndA (bout avant du
--     rayon A), son rayon (Shelf_A_Spine ou Shelf_A_Top) et la vitrine (Window) : 1 départ dans l'allée extérieure,
--     2 le long du rayon, 3 virage à angle droit devant Shelf_A_EndA, 4 caché dans l'allée centrale, 5 réapparition
--     devant le bout du rayon, 6 sortie par la vitrine, R dans la rue devant le rideau ;
--   - le chemin de chaque vigile (attributs NavPath et NavPathIndex posés par Guard/Nav.ShowPath) : petites boules,
--     le point suivi en rouge.
-- Attribut retiré : tout est effacé. Rien n'est envoyé au serveur, rien n'est décidé ici.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")

local ATTRIBUTE = "GuardNavCourse"
local FOLDER_NAME = "GuardNavCourse"
local STORE_NAME = "STORE_Z1_Superette"
local END_NAME = "Shelf_A_EndA"
local SPINE_NAMES = { "Shelf_A_Spine", "Shelf_A_Top" }
local ACTIVE_FOLDER = "ActiveGuards" -- GuardService
local REFRESH = 0.25 -- s
local ASIDE = 4 -- écart des repères au bord du rayon (studs)

local GuardNavCourseController = {}

local folder: Folder? = nil
local markersBuilt = false
local pathParts: { [Model]: { BasePart } } = {}

local function allowed(): boolean
	if RunService:IsStudio() then
		return true
	end
	local config = Shared:FindFirstChild("Config")
	local module = if config then config:FindFirstChild("ProductIds") else nil
	if module == nil then
		return false
	end
	local ok, ids = pcall(require, module :: any)
	return ok and type(ids) == "table" and (ids :: any).IsDev == true
end

local function getFolder(): Folder
	local f = folder
	if f == nil or f.Parent ~= Workspace then
		local created = Instance.new("Folder")
		created.Name = FOLDER_NAME
		created.Parent = Workspace
		folder = created
		markersBuilt = false
		table.clear(pathParts)
		return created
	end
	return f
end

local function clearAll()
	if folder then
		folder:Destroy()
	end
	folder = nil
	markersBuilt = false
	table.clear(pathParts)
end

local function flat(v: Vector3): Vector3
	return Vector3.new(v.X, 0, v.Z)
end

local function marker(parent: Instance, position: Vector3, text: string, color: Color3)
	local disc = Instance.new("Part")
	disc.Name = "Marker_" .. string.sub(text, 1, 1)
	disc.Shape = Enum.PartType.Cylinder
	disc.Size = Vector3.new(0.1, 3, 3)
	disc.CFrame = CFrame.new(position + Vector3.new(0, 0.08, 0)) * CFrame.Angles(0, 0, math.rad(90))
	disc.Anchored = true
	disc.CanCollide = false
	disc.CanQuery = false
	disc.CanTouch = false
	disc.Material = Enum.Material.Neon
	disc.Color = color
	disc.Transparency = 0.25
	disc.Parent = parent
	local gui = Instance.new("BillboardGui")
	gui.Size = UDim2.fromOffset(220, 40)
	gui.StudsOffsetWorldSpace = Vector3.new(0, 3, 0)
	gui.AlwaysOnTop = true
	gui.MaxDistance = 160
	gui.Parent = disc
	local label = Instance.new("TextLabel")
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundTransparency = 0.35
	label.BackgroundColor3 = Color3.fromRGB(20, 20, 24)
	label.TextColor3 = color
	label.TextScaled = true
	label.Font = Enum.Font.GothamBold
	label.Text = text
	label.Parent = gui
end

local function findStore(): Model?
	for _, d in Workspace:GetDescendants() do
		if d.Name == STORE_NAME and d:IsA("Model") then
			return d
		end
	end
	return nil
end

local function buildMarkers(parent: Folder): boolean
	local store = findStore()
	if store == nil then
		return false
	end
	local endA = store:FindFirstChild(END_NAME, true)
	if endA == nil or not endA:IsA("BasePart") then
		return false
	end
	local spine: BasePart? = nil
	for _, name in SPINE_NAMES do
		local found = store:FindFirstChild(name, true)
		if found and found:IsA("BasePart") then
			spine = found
			break
		end
	end
	local window = store:FindFirstChild("Window", true)
	local shutter = store:FindFirstChild("Shutter", true)
	local origin = endA.Position
	local floorY = origin.Y - endA.Size.Y / 2
	-- a : le long du rayon, vers le fond ; c : en travers, vers l'allée centrale (côté de la vitrine).
	local a = if spine then flat(spine.Position - origin) else flat(endA.CFrame.LookVector)
	a = if a.Magnitude > 1e-3 then a.Unit else Vector3.new(0, 0, 1)
	local c = Vector3.new(-a.Z, 0, a.X)
	local windowAt: Vector3? = if window and window:IsA("BasePart") then window.Position elseif window and window:IsA("Model") then window:GetPivot().Position else nil
	if windowAt and flat(windowAt - origin):Dot(c) < 0 then
		c = -c
	end
	-- demi-largeur du rayon : étendue de Shelf_A_EndA en travers
	local size = endA.Size
	local cf = endA.CFrame
	local half = (math.abs(cf.RightVector:Dot(c)) * size.X + math.abs(cf.UpVector:Dot(c)) * size.Y + math.abs(cf.LookVector:Dot(c)) * size.Z) / 2
	local function at(across: number, along: number): Vector3
		local p = origin + c * across + a * along
		return Vector3.new(p.X, floorY, p.Z)
	end
	local out = -(half + ASIDE)
	local inside = half + ASIDE
	local blue, orange, red, green = Color3.fromRGB(70, 170, 255), Color3.fromRGB(255, 160, 40), Color3.fromRGB(255, 70, 60), Color3.fromRGB(80, 220, 110)
	marker(parent, at(out, 20), "1 départ (aussi en vitesse max)", blue)
	marker(parent, at(out, 3), "2 longe le rayon", blue)
	marker(parent, at(out, -4), "3 angle droit", orange)
	marker(parent, at(inside, 6), "4 caché", orange)
	marker(parent, at(half + 1.5, -4), "5 réapparais 1 s", red)
	if windowAt then
		local outward = flat(windowAt - store:GetPivot().Position)
		outward = if outward.Magnitude > 1e-3 then outward.Unit else -a
		local w = windowAt - outward * 3
		marker(parent, Vector3.new(w.X, floorY, w.Z), "6 sortie (vitrine)", green)
		local s = (if shutter and shutter:IsA("BasePart") then shutter.Position else windowAt) + outward * 6
		marker(parent, Vector3.new(s.X, floorY, s.Z), "R rideau : attends ici", green)
	end
	return true
end

local function drawPath(parent: Folder, model: Model)
	local text = model:GetAttribute("NavPath")
	local old = pathParts[model]
	if old then
		for _, p in old do
			p:Destroy()
		end
		pathParts[model] = nil
	end
	if type(text) ~= "string" then
		return
	end
	local index = model:GetAttribute("NavPathIndex")
	local parts: { BasePart } = {}
	local i = 0
	for chunk in string.gmatch(text, "[^;]+") do
		i += 1
		local x, y, z = string.match(chunk, "([%-%d%.]+),([%-%d%.]+),([%-%d%.]+)")
		if x and y and z then
			local ball = Instance.new("Part")
			ball.Shape = Enum.PartType.Ball
			ball.Size = Vector3.new(0.6, 0.6, 0.6)
			ball.Anchored = true
			ball.CanCollide = false
			ball.CanQuery = false
			ball.CanTouch = false
			ball.Material = Enum.Material.Neon
			ball.Color = if i == index then Color3.fromRGB(255, 60, 60) else Color3.fromRGB(255, 230, 80)
			ball.Position = Vector3.new(tonumber(x) :: number, (tonumber(y) :: number) + 0.3, tonumber(z) :: number)
			ball.Parent = parent
			table.insert(parts, ball)
		end
	end
	pathParts[model] = parts
end

local seen: { [Model]: string } = {}

local function refresh()
	if Workspace:GetAttribute(ATTRIBUTE) ~= true then
		if folder then
			clearAll()
			table.clear(seen)
		end
		return
	end
	local parent = getFolder()
	if not markersBuilt then
		markersBuilt = buildMarkers(parent)
	end
	local active = Workspace:FindFirstChild(ACTIVE_FOLDER)
	local alive: { [Model]: boolean } = {}
	if active then
		for _, model in active:GetChildren() do
			if model:IsA("Model") then
				alive[model] = true
				local key = `{model:GetAttribute("NavPath")}|{model:GetAttribute("NavPathIndex")}`
				if seen[model] ~= key then
					seen[model] = key
					drawPath(parent, model)
				end
			end
		end
	end
	for model, parts in pathParts do
		if not alive[model] then
			for _, p in parts do
				p:Destroy()
			end
			pathParts[model] = nil
			seen[model] = nil
		end
	end
end

function GuardNavCourseController.Start()
	if not allowed() then
		return
	end
	task.spawn(function()
		while true do
			local ok, err = pcall(refresh :: any)
			if not ok then
				warn(`[GuardNavCourse] {err}`)
			end
			task.wait(REFRESH)
		end
	end)
end

return GuardNavCourseController
