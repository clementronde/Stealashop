--!strict
-- ChaseLogController (client, Cantin 07/12 soir : « réserve les logs aux cas où ils aident à expliquer un problème
-- précis, par exemple si tu vois le vigile te toucher et que la capture ne se déclenche pas ») : outil de test TEMPORAIRE
-- et MINIMAL de la poursuite du vigile de magasin (Features.ChaseCloseIntercept, ChaseIntercept, ChaseStopCatch), en
-- Studio et dans les jeux DEV et TEST seulement. Rien n'est posé dans la place ni envoyé au serveur, rien n'est décidé
-- ici. Quand le serveur pose workspace:SetAttribute("ChaseLog", true) (barre de commande, VUE SERVEUR), ce client :
--   - dessine chez lui, dans un dossier ChaseLogCourse du Workspace, les repères facultatifs publiés par le serveur
--     (attribut ChaseLogMarkers, Shared/ChaseLogCourse : RUE et RUE 2 devant la Supérette, RAYON et RAYON B) ;
--   - écrit UNE ligne par contact ou quasi-contact de l'image de son vigile (place répliquée + écart de
--     GuardViewController : image freinée, fantôme de l'interception), quand elle vient à NEAR studs de lui :
--       [ChaseLogClient] <s> image du vigile au plus près à N studs (image (x, z), moi (x, z)), fantôme engagé ou non,
--       retenue de ma marche ou non, CAPTURE reçue (délai après le contact) ou pas de capture
--     <s> : secondes depuis le début du relevé, en heure du serveur : la même base que la ligne [ChaseLog] du serveur
--     pour le même contact, qui donne la place jugée (à comparer à l'image d'ici).
-- Attribut retiré : tout est effacé et plus rien ne tourne (aucune connexion par image).
-- Relecture : workspace:SetAttribute("ChaseLogDump", true) côté serveur réécrit d'un bloc, chez ce client aussi, les
-- lignes gardées. Un attribut tapé dans la vue Client ne part pas au serveur : une ligne le dit.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Course = require(Shared:WaitForChild("ChaseLogCourse")) :: any

local FOLDER_NAME = "ChaseLogCourse"
local ACTIVE_FOLDER = "ActiveGuards" -- GuardService
local TARGET_ATTRIBUTE = "TargetUserId" -- GuardService
local KEEP = 200 -- lignes gardées pour la relecture
local NEAR = 6 -- contact ou quasi-contact : image du vigile à cette distance au plus (studs entre centres ; 1,5 × la portée d'épaule)
local QUIET = 0.3 -- le contact est fini quand l'image est restée plus loin ce temps (s)
local SERVER_WAIT = 1.5 -- sans réponse du serveur après ce temps, l'attribut a été tapé côté client (s)

local ChaseLogController = {}

type Episode = {
	nearest: number,
	stamp: number,
	clock: number, -- os.clock du plus près
	image: Vector3?,
	mine: Vector3,
	speed: number,
	ghost: boolean, -- fantôme de l'interception engagé pendant le contact
	offset: number, -- écart de l'image à la vraie place, au plus près
	heldAt: number?, -- os.clock du début de la retenue de la marche
	lastNearAt: number,
}

local player = Players.LocalPlayer
local folder: Folder? = nil
local drawn: any = nil -- texte des repères dessinés
local stepLink: RBXScriptConnection? = nil
local lines: { string } = {}
local episode: Episode? = nil
local caught = false
local startedAt = 0 -- os.clock de l'allumage (attente du serveur)
local warnedLocal = false

local function say(text: string)
	print(text)
	table.insert(lines, text)
	while #lines > KEEP do
		table.remove(lines, 1)
	end
end

local function stamp(): number
	local at = Workspace:GetAttribute(Course.StartAttribute)
	return if type(at) == "number" then Workspace:GetServerTimeNow() - at else 0
end

local function guardView(): any
	local module = script.Parent:FindFirstChild("GuardViewController")
	if module == nil then
		return nil
	end
	local ok, result = pcall(require, module :: any)
	return if ok and type(result) == "table" then result else nil
end

local function marker(parent: Instance, position: Vector3, text: string, color: Color3, key: string)
	local disc = Instance.new("Part")
	disc.Name = "Marker_" .. key
	disc.Shape = Enum.PartType.Cylinder
	disc.Size = Vector3.new(0.1, 5, 5)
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
	gui.Size = UDim2.fromOffset(420, 40)
	gui.StudsOffsetWorldSpace = Vector3.new(0, 4, 0)
	gui.AlwaysOnTop = true
	gui.MaxDistance = 400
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

local function draw()
	local text = Workspace:GetAttribute(Course.MarkersAttribute)
	if text == drawn then
		return
	end
	drawn = text
	if folder then
		folder:Destroy()
		folder = nil
	end
	local list = Course.Decode(text)
	if #list == 0 then
		return
	end
	local parent = Instance.new("Folder")
	parent.Name = FOLDER_NAME
	for _, entry in list do
		marker(parent, entry.position, entry.text, entry.color, entry.key)
	end
	parent.Parent = Workspace
	folder = parent
end

local function chaser(): Model?
	local active = Workspace:FindFirstChild(ACTIVE_FOLDER)
	if active then
		for _, model in active:GetChildren() do
			if model:IsA("Model") and model:GetAttribute(TARGET_ATTRIBUTE) == player.UserId then
				return model
			end
		end
	end
	return nil
end

-- Écrit la ligne du contact fini. `captured` : la capture est arrivée (ma marche est passée à 0).
local function close(current: Episode, captured: boolean, now: number)
	episode = nil
	local image = current.image
	-- Textes dans des locales annotées : le nouveau solveur perd le type des autres arguments de string.format devant une
	-- valeur rétrécie ou un « if … then … else ».
	local imageText: string = if image then string.format("(%.1f, %.1f)", image.X, image.Z) else "non suivie"
	local heldText: string = if current.heldAt ~= nil then string.format("ma marche retenue %.3f s après le plus près", (current.heldAt :: number) - current.clock) else "pas de retenue"
	local captureText: string = if captured then string.format("CAPTURE reçue %.3f s après le plus près", now - current.clock) else "pas de capture"
	say(string.format("[ChaseLogClient] %.3f image du vigile au plus près à %.2f studs (image %s, moi (%.1f, %.1f), ma vitesse %.1f studs/s) ; fantôme %s, image à %.1f studs de la vraie place ; %s ; %s",
		current.stamp, current.nearest, imageText, current.mine.X, current.mine.Z, current.speed,
		if current.ghost then "engagé" else "non engagé", current.offset, heldText, captureText))
end

local function step()
	draw()
	local now = os.clock()
	-- Attribut tapé dans la vue Client : le serveur ne l'a pas (pas d'heure de début publiée).
	if not warnedLocal and Workspace:GetAttribute(Course.StartAttribute) == nil and now - startedAt > SERVER_WAIT then
		warnedLocal = true
		print("[ChaseLogClient] le serveur n'a pas allumé le relevé : workspace:SetAttribute(\"ChaseLog\", true) se tape dans la vue SERVEUR de Studio (un attribut posé côté client n'y arrive pas)")
	end
	local character = player.Character
	local root = if character then character:FindFirstChild("HumanoidRootPart") else nil
	local humanoid = if character then character:FindFirstChildOfClass("Humanoid") else nil
	if root == nil or not root:IsA("BasePart") or humanoid == nil then
		episode = nil
		return
	end
	local stunned = humanoid.WalkSpeed <= 0 -- capture reçue : immobilisé par le serveur
	local current = episode
	if stunned then
		if not caught then
			caught = true
			if current ~= nil then
				close(current, true, now)
			else
				say(string.format("[ChaseLogClient] %.3f CAPTURE reçue sans contact de l'image avant (image à plus de %d studs)", stamp(), NEAR))
			end
		end
		return
	end
	caught = false
	local model = chaser()
	local view = guardView()
	-- Distance à l'image du vigile : celle que GuardViewController a calculée à son dernier pas (les deux places lues au
	-- même instant) ; sans elle (image non suivie) : vraie place + écart.
	local distance: number? = nil
	local image: Vector3? = nil
	local offset = 0
	local ghost = false
	if model then
		local readGap: any = if view then view.GetGap else nil
		local readImage: any = if view then view.GetImage else nil
		local readClose: any = if view then view.GetClose else nil
		local gap: any = if readGap then (readGap :: any)(model) else nil
		local guardRoot = model:FindFirstChild("HumanoidRootPart")
		if readImage then
			image = (readImage :: any)(model)
		end
		if readClose then
			ghost, offset = (readClose :: any)(model)
		end
		if type(gap) == "number" then
			distance = gap :: number
		elseif guardRoot and guardRoot:IsA("BasePart") then
			local shift: Vector3 = if view then view.GetOffset(model) else Vector3.zero
			local place = guardRoot.Position + shift
			image = place
			distance = math.sqrt((place.X - root.Position.X) ^ 2 + (place.Z - root.Position.Z) ^ 2)
		end
	end
	if distance == nil or distance > NEAR then
		if current ~= nil and (model == nil or now - current.lastNearAt > QUIET) then
			close(current, false, now)
		end
		return
	end
	local gap: number = distance
	if current == nil then
		local fresh: Episode = { nearest = math.huge, stamp = stamp(), clock = now, mine = root.Position, speed = 0, ghost = false, offset = 0, lastNearAt = now }
		episode = fresh
		current = fresh
	end
	local open = current :: Episode
	open.lastNearAt = now
	open.ghost = open.ghost or ghost
	if gap < open.nearest then
		local velocity = root.AssemblyLinearVelocity
		open.nearest = gap
		open.stamp = stamp()
		open.clock = now
		open.image = image
		open.mine = root.Position
		open.speed = math.sqrt(velocity.X * velocity.X + velocity.Z * velocity.Z)
		open.offset = offset
	end
	if open.heldAt == nil and view ~= nil and view.IsHeld() == true then
		open.heldAt = now
	end
end

local function refresh()
	local wanted = Workspace:GetAttribute(Course.Attribute) == true
	if wanted and stepLink == nil then
		drawn = nil
		table.clear(lines)
		episode = nil
		caught = false
		startedAt = os.clock()
		warnedLocal = false
		print("[ChaseLogClient] relevé allumé : une ligne par contact de l'image du vigile ; repères facultatifs RUE (devant la Supérette) et RAYON")
		stepLink = RunService.RenderStepped:Connect(function()
			local ok, err = pcall(step :: any)
			if not ok then
				warn(`[ChaseLogClient] {err}`)
			end
		end)
	elseif not wanted and stepLink then
		stepLink:Disconnect()
		stepLink = nil
		episode = nil
		if folder then
			folder:Destroy()
			folder = nil
		end
		drawn = nil
		print("[ChaseLogClient] relevé coupé")
	end
end

-- workspace:SetAttribute("ChaseLogDump", <n'importe quoi>) (côté serveur) : les lignes gardées sont réécrites d'un bloc.
-- Le serveur retire l'attribut aussitôt après sa relecture : s'il reste posé, il a été tapé dans la vue Client.
local function dump()
	local wanted = Workspace:GetAttribute(Course.DumpAttribute)
	if wanted == nil then
		return
	end
	print(string.format("[ChaseLogClient] --- relecture : %d ligne(s) gardée(s) ---", #lines))
	for _, text in lines do
		print(text)
	end
	print("[ChaseLogClient] --- fin de la relecture ---")
	pcall(function()
		task.delay(SERVER_WAIT, function()
			if Workspace:GetAttribute(Course.DumpAttribute) ~= nil then
				print("[ChaseLogClient] le serveur n'a pas relu ses lignes : workspace:SetAttribute(\"ChaseLogDump\", true) se tape dans la vue SERVEUR de Studio")
			end
		end)
	end)
end

function ChaseLogController.Start()
	if not Course.Allowed() then
		return
	end
	Workspace:GetAttributeChangedSignal(Course.Attribute):Connect(refresh)
	Workspace:GetAttributeChangedSignal(Course.DumpAttribute):Connect(dump)
	refresh()
end

return ChaseLogController
