--!strict
-- GuardNoticeCourseController (client, Cantin 06/12 : « prépare un parcours court dans la Supérette et des logs
-- temporaires qui permettent de retrouver aussi un passage manqué ») : outil de test TEMPORAIRE de la détection du vigile
-- de ronde (Features.GuardConeMatch, GuardNoticeTrot), en Studio et dans les jeux DEV et TEST seulement. Rien n'est posé
-- dans la place ni envoyé au serveur, rien n'est décidé ici. Quand le serveur pose
-- workspace:SetAttribute("GuardNoticeLog", true) (barre de commande, côté serveur), ce client :
--   - dessine chez lui, dans un dossier GuardNoticeCourse du Workspace, les repères numérotés du parcours dans la
--     Supérette (Shared/GuardNoticeCourse : 1, 2 et 3 = départs des trois passages, 2B = arrivée du sprint, C = cachette) ;
--   - écrit dans sa sortie une ligne à chaque entrée et à chaque sortie de SON personnage dans le cône DESSINÉ d'un
--     vigile (la tache au sol de GuardLightConeController, mêmes triangles que l'affichage, là où elle est à l'écran) :
--       [GuardNoticeClient] <s> P<passage> ENTRE dans le cône dessiné de <vigile> d=<studs> bord=<degrés>
--       [GuardNoticeClient] <s> P<passage> SORT du cône dessiné de <vigile> après <s> s
--     <s> : secondes depuis le début du relevé, en heure du serveur (la même base que [GuardNotice] du serveur) ;
--     passage : l'attribut GuardNoticePass de son Player, posé par le serveur ; d et bord : distance à la lentille et
--     écart au bord du cône du vigile tel qu'il est affiché (négatif : dedans) ;
--   - à chaque changement de passage, un résumé : [GuardNoticeClient] <s> résumé P<n> : cône dessiné <s> s, <n> entrée(s).
-- Attribut retiré : tout est effacé et plus rien ne tourne (aucune connexion par image).
-- Relecture : workspace:SetAttribute("GuardNoticeDump", N) côté serveur réécrit d'un bloc, chez ce client aussi, les lignes
-- gardées du passage N (pour les lire à la fin de la sortie).
-- Cantin 07/12 (Features.GuardStateReadable : « derrière BREAKFAST, vérifie ce qui coupe la vue et d'où vient la lumière
-- qui reste visible au sol ») : allumé, les repères sont ceux du parcours court (1 devant SALE, 2 derrière BREAKFAST :
-- Shared/GuardNoticeCourse) et ce client écrit en plus :
--   [GuardNoticeClient] <s> rendu : qualité graphique, style d'éclairage (les ombres d'une SpotLight dépendent des deux) ;
--   [GuardNoticeClient] <s> lampe de <vigile> : sa SpotLight (ombres, intensité, portée, angle), une fois par vigile ;
--   [GuardNoticeClient] <s> P<n> ÉTAT <état> reçu pour <vigile> ; dans la tache dessinée : oui|non   à chaque changement
--       de l'état posé par le serveur pour CE joueur (GuardSign_<UserId> : Seen, Searching, GaveUp, Chase) ;
--   [GuardNoticeClient] <s> P<n> ÉCLAIRÉ SANS ÊTRE VU : dans la tache dessinée de <vigile> pendant <s> s (état <état>)
--       quand son personnage est resté LIT_MIN s ou plus dans la tache dessinée alors que le serveur ne le voyait pas :
--       la tache déborde derrière un meuble à cet endroit (à comparer aux lignes LUMIÈRE du serveur).

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Course = require(Shared:WaitForChild("GuardNoticeCourse")) :: any
local GuardLightCone = require(Shared:WaitForChild("GuardLightCone")) :: any
local edgeOf: (look: Vector3, offset: Vector3, threeD: boolean) -> (number, number) = GuardLightCone.Edge
local WitnessGauge = require(Shared:WaitForChild("WitnessGauge")) :: any

local FOLDER_NAME = "GuardNoticeCourse"
local RETRY = 2 -- repères cherchés à ce rythme tant que la Supérette n'est pas là (s)
local STORE_MAX = 2000 -- lignes gardées pour la relecture d'un passage, au plus
local LIT_MIN = 0.3 -- Cantin 07/12 : « éclairé sans être vu » écrit à partir de ce temps dans la tache dessinée (s)

local GuardNoticeCourseController = {}

local player = Players.LocalPlayer
local folder: Folder? = nil
local built = false
local nextBuildAt = 0
local stepLink: RBXScriptConnection? = nil
local inside: { [Model]: number } = {} -- vigile → heure (s du relevé) de l'entrée dans son cône dessiné
local pass: number = 0
local passTime: number = 0
local passEntries: number = 0
-- Lignes gardées par passage, réécrites à la demande (attribut GuardNoticeDump du Workspace, comme le serveur).
local stored: { [number]: { string } } = {}
local storedCount = 0
-- Cantin 07/12 (Features.GuardStateReadable) : dernier état reçu par vigile, début de « éclairé sans être vu », lampes dites.
local signs: { [Model]: string } = {}
local litSince: { [Model]: number } = {}
local lampSaid: { [Model]: boolean } = {}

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
	local now = Workspace:GetServerTimeNow()
	return if type(at) == "number" then now - at else 0
end

local function coneController(): any
	local module = script.Parent:FindFirstChild("GuardLightConeController")
	if module == nil then
		return nil
	end
	local ok, result = pcall(require, module :: any)
	return if ok and type(result) == "table" then result else nil
end

-- Cantin 07/12 : le rendu chez ce joueur (les ombres de la SpotLight du vigile en dépendent).
local function renderLine(): string
	local quality, style, prioritize = "?", "?", "?"
	pcall(function()
		quality = tostring((UserSettings():GetService("UserGameSettings") :: any).SavedQualityLevel)
	end)
	pcall(function()
		style = tostring((game:GetService("Lighting") :: any).LightingStyle)
	end)
	pcall(function()
		prioritize = tostring((game:GetService("Lighting") :: any).PrioritizeLightingQuality)
	end)
	return string.format(
		"[GuardNoticeClient] %.2f rendu : qualité graphique %s, Lighting.LightingStyle %s, PrioritizeLightingQuality %s (les ombres d'une SpotLight dépendent de ces réglages : sans elles, sa lumière traverse les meubles)",
		stamp(), quality, style, prioritize)
end

-- Cantin 07/12 : la SpotLight de ce vigile (celle du faisceau, sinon la première allumée), sa hauteur au-dessus des pieds du joueur.
local function lampLine(model: Model, feetY: number): string?
	local root = model:FindFirstChild("HumanoidRootPart")
	local beam = if root then root:FindFirstChild(GuardLightCone.BeamName) else nil
	local found: Instance? = if beam then beam:FindFirstChildWhichIsA("SpotLight") else nil
	if found == nil then
		for _, inst in model:GetDescendants() do
			if inst:IsA("SpotLight") and inst.Enabled then
				found = inst
				break
			end
		end
	end
	if found == nil or not found:IsA("SpotLight") then
		return nil
	end
	local holder = found.Parent
	local height: number? = if holder and holder:IsA("Attachment")
		then holder.WorldPosition.Y - feetY
		elseif holder and holder:IsA("BasePart") then holder.Position.Y - feetY
		else nil
	return string.format("[GuardNoticeClient] %.2f lampe de %s : SpotLight %s, ombres %s, intensité %s, portée %s, angle %s, à %s studs au-dessus des pieds du joueur",
		stamp(), model.Name, found.Name, if found.Shadows then "oui" else "non", tostring(found.Brightness), tostring(found.Range), tostring(found.Angle),
		if height then string.format("%.1f", height) else "?")
end

local function marker(parent: Instance, position: Vector3, text: string, color: Color3, key: string)
	local disc = Instance.new("Part")
	disc.Name = "Marker_" .. key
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
	gui.Size = UDim2.fromOffset(260, 40)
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

local function build(): boolean
	local store = Course.FindStore()
	local markers = if store then Course.Markers(store) else nil
	if markers == nil then
		return false
	end
	if Course.States() == true and #markers ~= 2 then
		-- Cantin 07/12 : parcours court demandé, mais le rayon B (Shelf_B_EndA) n'est pas dans ce magasin.
		print("[GuardNoticeClient] rayon B (Shelf_B_EndA) introuvable dans la Supérette : repères du 06/12 (1, 2, 2B, 3, C) à la place du parcours SALE puis BREAKFAST")
	end
	local parent = Instance.new("Folder")
	parent.Name = FOLDER_NAME
	for _, entry in markers do
		marker(parent, entry.position, entry.text, entry.color, entry.key)
	end
	parent.Parent = Workspace
	folder = parent
	return true
end

local function closePass()
	if passEntries > 0 then
		say(pass, string.format("[GuardNoticeClient] %.2f résumé P%d : cône dessiné %.2f s, %d entrée(s)", stamp(), pass, passTime, passEntries))
	end
	passTime = 0
	passEntries = 0
end

local function leave(model: Model, at: number)
	local since = inside[model]
	if since == nil then
		return
	end
	inside[model] = nil
	passTime += at - since
	say(pass, string.format("[GuardNoticeClient] %.2f P%d SORT du cône dessiné de %s après %.2f s", at, pass, model.Name, at - since))
end

local function step()
	local clock = os.clock()
	if not built and clock >= nextBuildAt then
		nextBuildAt = clock + RETRY
		built = build()
	end
	local at: number = stamp()
	local current = player:GetAttribute(Course.PassAttribute)
	local number: number = if type(current) == "number" then current :: number else 0
	if number ~= pass then
		for model in inside do
			leave(model, at) -- la fin du passage ferme l'entrée en cours ; elle rouvre dans le suivant
		end
		closePass()
		pass = number
	end
	local cone = coneController()
	local character = player.Character
	local root = if character then character:FindFirstChild("HumanoidRootPart") else nil
	if cone == nil or root == nil or not root:IsA("BasePart") then
		for model in inside do
			leave(model, at)
		end
		return
	end
	local position = root.Position
	local shown: { [Model]: boolean } = {}
	for _, entry in cone._Shown() do
		local model: Model = entry
		shown[model] = true
		local contains = cone._Contains(model, position) == true
		if contains and inside[model] == nil then
			inside[model] = at
			passEntries += 1
			local guardRoot = model:FindFirstChild("HumanoidRootPart")
			local edge: number, distance: number = 0, 0
			if guardRoot and guardRoot:IsA("BasePart") then
				edge, distance = edgeOf(guardRoot.CFrame.LookVector, position - GuardLightCone.Origin(guardRoot), GuardLightCone.ThreeD() == true)
			end
			say(pass, string.format("[GuardNoticeClient] %.2f P%d ENTRE dans le cône dessiné de %s d=%.1f bord=%+.1f°", at, pass, model.Name, distance, edge))
		elseif not contains then
			leave(model, at)
		end
	end
	for model in inside do
		if not shown[model] then
			leave(model, at) -- cône plus dessiné (poursuite, lampe éteinte, vigile parti)
		end
	end
	-- Cantin 07/12 (Features.GuardStateReadable) : l'état posé par le serveur pour ce joueur, et « éclairé sans être vu ».
	if Course.States() == true then
		local signName: string = WitnessGauge.SignAttributes(player.UserId)
		local humanoid = (character :: Model):FindFirstChildOfClass("Humanoid")
		local feetY = position.Y - (if humanoid then humanoid.HipHeight else 2) - root.Size.Y / 2
		for _, tagged in CollectionService:GetTagged(WitnessGauge.GuardTag) do
			if not tagged:IsA("Model") then
				continue
			end
			local model = tagged :: Model
			if not lampSaid[model] then
				lampSaid[model] = true
				local line = lampLine(model, feetY)
				if line then
					say(pass, line)
				end
			end
			local posted = model:GetAttribute(signName)
			local sign: string = if type(posted) == "string" then posted else "-"
			local contains = cone._Contains(model, position) == true
			if (signs[model] or "-") ~= sign then
				signs[model] = sign
				say(pass, string.format("[GuardNoticeClient] %.2f P%d ÉTAT %s reçu pour %s ; dans la tache dessinée : %s", at, pass, sign, model.Name, if contains then "oui" else "non"))
			end
			local lit = contains and sign ~= "Seen" and sign ~= "Chase"
			local since = litSince[model]
			if lit and since == nil then
				litSince[model] = at
			elseif not lit and since ~= nil then
				litSince[model] = nil
				if at - since >= LIT_MIN then
					say(pass, string.format("[GuardNoticeClient] %.2f P%d ÉCLAIRÉ SANS ÊTRE VU : dans la tache dessinée de %s pendant %.2f s (de %.2f à %.2f ; état à la fin : %s)",
						at, pass, model.Name, at - since, since, at, sign))
				end
			end
		end
	end
end

local function refresh()
	local wanted = Workspace:GetAttribute(Course.Attribute) == true
	if wanted and stepLink == nil then
		built = false
		nextBuildAt = 0
		pass = 0
		passTime = 0
		passEntries = 0
		table.clear(inside)
		table.clear(stored)
		storedCount = 0
		table.clear(signs)
		table.clear(litSince)
		table.clear(lampSaid)
		if Course.States() == true then
			-- Cantin 07/12 (Features.GuardStateReadable) : parcours court d'un seul passage.
			print("[GuardNoticeClient] relevé allumé : repères 1 (départ, devant SALE) et 2 (cachette, derrière BREAKFAST) dans la Supérette")
			print(renderLine())
		else
			print("[GuardNoticeClient] relevé allumé : repères 1, 2, 2B, 3 et C dans la Supérette")
		end
		stepLink = RunService.RenderStepped:Connect(function()
			local ok, err = pcall(step :: any)
			if not ok then
				warn(`[GuardNoticeClient] {err}`)
			end
		end)
	elseif not wanted and stepLink then
		stepLink:Disconnect()
		stepLink = nil
		local at = stamp()
		for model in inside do
			leave(model, at)
		end
		closePass()
		if folder then
			folder:Destroy()
			folder = nil
		end
		built = false
		print("[GuardNoticeClient] relevé coupé")
	end
end

-- workspace:SetAttribute("GuardNoticeDump", N) (côté serveur) : les lignes gardées du passage N sont réécrites d'un bloc.
local function dump()
	local wanted = Workspace:GetAttribute(Course.DumpAttribute)
	if type(wanted) ~= "number" then
		return
	end
	local list: { string } = stored[wanted] or {}
	print(string.format("[GuardNoticeClient] --- relecture du passage %d : %d ligne(s) ---", wanted, #list))
	for _, text in list do
		print(text)
	end
	print(string.format("[GuardNoticeClient] --- fin de la relecture du passage %d ---", wanted))
end

function GuardNoticeCourseController.Start()
	if not Course.Allowed() then
		return
	end
	Workspace:GetAttributeChangedSignal(Course.Attribute):Connect(refresh)
	Workspace:GetAttributeChangedSignal(Course.DumpAttribute):Connect(dump)
	refresh()
end

-- Bancs : l'état du relevé (passage, temps dans le cône dessiné, entrées, vigiles où il est entré).
function GuardNoticeCourseController._State(): (number, number, number, { [Model]: number })
	return pass, passTime, passEntries, inside
end

return GuardNoticeCourseController
