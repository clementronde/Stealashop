--!strict
-- ChaseLogController (client, Cantin 07/12 : « prépare un parcours court avec cinq gestes […] Pour les arrêts, relève le
-- freinage, le premier contact apparent et la décision du serveur ») : outil de test TEMPORAIRE de la poursuite du vigile
-- de magasin (Features.ChaseIntercept, ChaseStopCatch), en Studio et dans les jeux DEV et TEST seulement. Rien n'est posé
-- dans la place ni envoyé au serveur, rien n'est décidé ici. Quand le serveur pose workspace:SetAttribute("ChaseLog", true)
-- (barre de commande, côté serveur), ce client :
--   - dessine chez lui, dans un dossier ChaseLogCourse du Workspace, les repères numérotés publiés par le serveur
--     (attribut ChaseLogMarkers, Shared/ChaseLogCourse : 1 à 4 dans la rue devant la Supérette, 5 et 5B contre le rayon A) ;
--   - écrit dans sa sortie ce que CE joueur voit de son vigile, là où son image est à l'écran (place répliquée + écart de
--     GuardViewController : image freinée et pas de côté) :
--       [ChaseLogClient] <s> G<geste> ARRÊT local / DÉPART local            le joueur s'arrête, repart
--       [ChaseLogClient] <s> G<geste> DEMI-TOUR local                       son client reconnaît qu'il revient vers le vigile
--       [ChaseLogClient] <s> G<geste> CONTACT apparent                      premier contact visible (distance entre centres)
--       [ChaseLogClient] <s> G<geste> RETENUE / RETENUE finie sans capture  sa marche est retenue au contact (ContactHold)
--       [ChaseLogClient] <s> G<geste> CAPTURE reçue                         il est immobilisé (la décision du serveur arrive)
--       [ChaseLogClient] <s> G<geste> PASSAGE                               il est passé près de l'image sans capture
--     <s> : secondes depuis le début du relevé, en heure du serveur (la même base que [ChaseLog] du serveur) ; geste :
--     l'attribut ChaseLogGesture de son Player, posé par le serveur ;
--   - à chaque changement de geste, un résumé.
-- Attribut retiré : tout est effacé et plus rien ne tourne (aucune connexion par image).
-- Relecture : workspace:SetAttribute("ChaseLogDump", N) côté serveur réécrit d'un bloc, chez ce client aussi, les lignes
-- gardées du geste N.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Course = require(Shared:WaitForChild("ChaseLogCourse")) :: any

local FOLDER_NAME = "ChaseLogCourse"
local ACTIVE_FOLDER = "ActiveGuards" -- GuardService
local TARGET_ATTRIBUTE = "TargetUserId" -- GuardService
local STORE_MAX = 3000 -- lignes gardées pour la relecture d'un geste, au plus
local CONTACT = 3.5 -- contact apparent : image du vigile à cette distance au plus (studs entre centres)
local CONTACT_OUT = 6 -- le contact est fini au-delà (studs)
local NEAR = 15 -- passage : image venue à moins de ceci (studs)
local STILL = 2 -- joueur à l'arrêt sous cette vitesse (studs/s ; Chase.ClientView.StillSpeed)

local ChaseLogController = {}

local player = Players.LocalPlayer
local folder: Folder? = nil
local drawn: any = nil -- texte des repères dessinés
local stepLink: RBXScriptConnection? = nil
local gesture = 0
local stored: { [number]: { string } } = {}
local storedCount = 0
-- État du relevé (remis à zéro à chaque changement de geste ou de poursuivant).
local counts = { stops = 0, turns = 0, contacts = 0, holds = 0, captures = 0, passes = 0 }
local stillAt: number? = nil
local turnAt: number? = nil
local turnSide = 0
local contactAt: number? = nil
local heldAt: number? = nil
local caught = false
local nearMin: number? = nil
local nearTurn = false

local function say(number: number, text: string)
	print(text)
	if storedCount < STORE_MAX then
		local list = stored[number]
		if list == nil then
			list = {}
			stored[number] = list
		end
		table.insert(list, text)
		storedCount += 1
	end
end

local function stamp(): number
	local at = Workspace:GetAttribute(Course.StartAttribute)
	return if type(at) == "number" then Workspace:GetServerTimeNow() - at else 0
end

local function line(text: string)
	say(gesture, string.format("[ChaseLogClient] %.3f G%d %s", stamp(), gesture, text))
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
	gui.Size = UDim2.fromOffset(300, 40)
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

local function closeGesture()
	if counts.stops + counts.turns + counts.contacts + counts.holds + counts.captures + counts.passes > 0 then
		line(string.format("résumé : arrêts %d, demi-tours reconnus ici %d, contacts apparents %d, retenues %d, captures reçues %d, passages sans capture %d",
			counts.stops, counts.turns, counts.contacts, counts.holds, counts.captures, counts.passes))
	end
	counts = { stops = 0, turns = 0, contacts = 0, holds = 0, captures = 0, passes = 0 }
end

local function resetChase()
	turnAt, contactAt, heldAt, nearMin = nil, nil, nil, nil
	turnSide = 0
	nearTurn = false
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

local function step()
	draw()
	local at = stamp()
	local current = player:GetAttribute(Course.GestureAttribute)
	local number: number = if type(current) == "number" then current :: number else 0
	if number ~= gesture then
		closeGesture()
		gesture = number
	end
	local character = player.Character
	local root = if character then character:FindFirstChild("HumanoidRootPart") else nil
	local humanoid = if character then character:FindFirstChildOfClass("Humanoid") else nil
	if root == nil or not root:IsA("BasePart") or humanoid == nil then
		resetChase()
		return
	end
	local velocity = root.AssemblyLinearVelocity
	local speed = math.sqrt(velocity.X * velocity.X + velocity.Z * velocity.Z)
	-- Capture reçue : immobilisé par le serveur (sa marche passe à 0).
	local stunned = humanoid.WalkSpeed <= 0
	local model = chaser()
	local view = guardView()
	-- Distance à l'image du vigile : celle que GuardViewController a calculée à son dernier pas (les deux places lues au
	-- même instant : ce relevé peut tourner avant lui dans l'image, la vraie place du vigile aurait alors une image
	-- d'avance sur l'écart affiché) ; sans elle (image non suivie) : vraie place + écart.
	local distance: number? = nil
	if model then
		local readGap: any = if view then view.GetGap else nil
		local gap: any = if readGap then (readGap :: any)(model) else nil
		local guardRoot = model:FindFirstChild("HumanoidRootPart")
		if type(gap) == "number" then
			distance = gap :: number
		elseif guardRoot and guardRoot:IsA("BasePart") then
			local offset: Vector3 = if view then view.GetOffset(model) else Vector3.zero
			local image = guardRoot.Position + offset
			distance = math.sqrt((image.X - root.Position.X) ^ 2 + (image.Z - root.Position.Z) ^ 2)
		end
	end
	-- Textes et nombres dans des locales annotées : le nouveau solveur perd le type des autres arguments de
	-- string.format devant une valeur rétrécie (number? testé) ou un « if … then … else ».
	local distanceText: string = if distance ~= nil then string.format("%.2f", distance :: number) else "?"
	if stunned and not caught then
		caught = true
		counts.captures += 1
		local contactText: string = if contactAt ~= nil then string.format(" ; %.3f s après le contact apparent", at - (contactAt :: number)) else " ; sans contact apparent avant"
		local heldText: string = if heldAt ~= nil then string.format(" ; %.3f s après le début de la retenue", at - (heldAt :: number)) else " ; sans retenue"
		line(string.format("CAPTURE reçue (immobilisé) : image du vigile à %s studs%s%s", distanceText, contactText, heldText))
		resetChase()
		stillAt = nil
		return
	elseif not stunned then
		caught = false
	end
	if stunned then
		return
	end
	-- Arrêt et départ du joueur (un arrêt dû à la retenue de sa marche n'est pas un arrêt de sa part).
	local held: boolean = view ~= nil and view.IsHeld() == true
	if speed < STILL then
		if stillAt == nil and model and not held then
			stillAt = at
			counts.stops += 1
			line(string.format("ARRÊT local : image du vigile à %s studs", distanceText))
		end
	elseif stillAt ~= nil then
		local stillFor: number = at - (stillAt :: number)
		line(string.format("DÉPART local après %.3f s à l'arrêt : image du vigile à %s studs", stillFor, distanceText))
		stillAt = nil
	end
	if model == nil or distance == nil then
		resetChase()
		return
	end
	local gap: number = distance :: number
	-- Interception chez le client (pas de côté de l'image, GuardViewController). La fonction est lue dans une locale et
	-- appelée par un cast : le nouveau solveur refuse l'appel d'un champ testé juste avant.
	local active: boolean, sideStep: number = false, 0
	local readIntercept: any = if view then view.GetIntercept else nil
	if readIntercept then
		active, sideStep = (readIntercept :: any)(model)
	end
	if active then
		if turnAt == nil then
			turnAt = at
			turnSide = 0
			counts.turns += 1
			line(string.format("DEMI-TOUR local : mon client reconnaît que je reviens vers le vigile, image à %.1f studs, ma course à %.1f studs/s", gap, speed))
		end
		turnSide = math.max(turnSide, sideStep)
		nearTurn = true
	elseif turnAt ~= nil then
		local turnFor: number = at - (turnAt :: number)
		line(string.format("fin de l'interception locale après %.3f s : pas de côté de l'image %.1f studs au plus", turnFor, turnSide))
		turnAt = nil
	end
	-- Contact apparent.
	if gap <= CONTACT then
		if contactAt == nil then
			contactAt = at
			counts.contacts += 1
			local sideText: string = if sideStep > 0.05 then string.format(", après un pas de côté de %.1f studs", sideStep) else ""
			line(string.format("CONTACT apparent : image du vigile à %.2f studs (centres), ma vitesse %.1f studs/s%s", gap, speed, sideText))
		end
	elseif gap > CONTACT_OUT and contactAt ~= nil then
		local contactFor: number = at - (contactAt :: number)
		line(string.format("contact fini sans capture après %.3f s : image à %.1f studs", contactFor, gap))
		contactAt = nil
	end
	-- Retenue de la marche (ContactHold).
	if held and heldAt == nil then
		heldAt = at
		counts.holds += 1
		line(string.format("RETENUE : ma marche est retenue, image du vigile à %.2f studs", gap))
	elseif not held and heldAt ~= nil then
		local heldFor: number = at - (heldAt :: number)
		line(string.format("RETENUE finie sans capture après %.3f s : image à %.2f studs", heldFor, gap))
		heldAt = nil
	end
	-- Passage près de l'image sans capture.
	if gap < NEAR then
		local before: number = if nearMin ~= nil then nearMin :: number else gap
		nearMin = math.min(before, gap)
	elseif nearMin ~= nil then
		counts.passes += 1
		local nearest: number = nearMin :: number
		local turnText: string = if nearTurn then " (interception locale en cours)" else " (sans interception locale)"
		line(string.format("PASSAGE sans capture : image du vigile au plus près à %.2f studs%s", nearest, turnText))
		nearMin = nil
		nearTurn = false
	end
end

local function refresh()
	local wanted = Workspace:GetAttribute(Course.Attribute) == true
	if wanted and stepLink == nil then
		gesture = 0
		drawn = nil
		table.clear(stored)
		storedCount = 0
		resetChase()
		stillAt = nil
		caught = false
		print("[ChaseLogClient] relevé allumé : repères 1 à 4 dans la rue devant la Supérette, 5 et 5B contre le rayon A")
		stepLink = RunService.RenderStepped:Connect(function()
			local ok, err = pcall(step :: any)
			if not ok then
				warn(`[ChaseLogClient] {err}`)
			end
		end)
	elseif not wanted and stepLink then
		stepLink:Disconnect()
		stepLink = nil
		closeGesture()
		if folder then
			folder:Destroy()
			folder = nil
		end
		drawn = nil
		print("[ChaseLogClient] relevé coupé")
	end
end

-- workspace:SetAttribute("ChaseLogDump", N) (côté serveur) : les lignes gardées du geste N sont réécrites d'un bloc.
local function dump()
	local wanted = Workspace:GetAttribute(Course.DumpAttribute)
	if type(wanted) ~= "number" then
		return
	end
	local list: { string } = stored[wanted] or {}
	print(string.format("[ChaseLogClient] --- relecture du geste %d : %d ligne(s) ---", wanted, #list))
	for _, text in list do
		print(text)
	end
	print(string.format("[ChaseLogClient] --- fin de la relecture du geste %d ---", wanted))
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
