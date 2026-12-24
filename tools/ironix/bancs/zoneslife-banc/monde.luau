-- Banc zoneslife : le monde. Faux Roblox du banc a30 (instances, CFrame, rayons, horloge), complété ici : PreRender à part et compté,
-- Lighting, caméra, UserInputService, GuiService, UserSettings, BulkMoveTo. Vrais modules : Shared (tout), ZoneLifeController,
-- EventThemeController, SkyController, ZoneGateController, HudMask, ZoneMomentTriggerService. Façades : ChaseController,
-- EventDecorController, NotifyController, ShatterController (une réponse chacun), AdminService et Net.
-- Places relevées dans le DEV en Édition le 24/12 : arches, Bounds des magasins, Z10Origine, Z11Origine, lumière. Pièces des modèles :
-- celles que nomme le module de Clément. Bébé dragon : seulement avec opts.dragon (la zone 11 a alors deux ambiances).
if PREMIER then
	local judge = check
	check = function(cond, label)
		judge(cond, label)
		if not cond then
			error("mutant attrapé")
		end
	end
end
RAND = 0 -- tirage du contrôleur : 0 = le bas de la fourchette, 1 = le haut
ENDLESS = 0 -- attentes sans fin (WaitForChild d'un nom absent)
PRERENDER = newSignal()
BEFORE_FRAME = function(dt)
	PRERENDER:Fire(dt)
end
do
	local new = Random.new
	Random.new = function(seed)
		if seed ~= nil then
			return new(seed)
		end
		return { NextNumber = function(_, a, b) return a + RAND * (b - a) end }
	end
end
Methods.BulkMoveTo = function(_, parts, frames)
	assert(#parts == #frames, "BulkMoveTo : autant de pièces que de places")
	for i, part in parts do
		part.CFrame = frames[i]
	end
end
ASKED = {} -- modèle → pièces que le module de Clément lui a demandées
CFrame.fromMatrix = function(p, x, y, z)
	return cf(p, { x.X, y.X, z.X, x.Y, y.Y, z.Y, x.Z, y.Z, z.Z })
end
Methods.WaitForChild = function(self, name)
	local found = Methods.FindFirstChild(self, name)
	if string.sub(self.Name, 1, 3) == "FX_" then
		ASKED[self.Name] = ASKED[self.Name] or {}
		ASKED[self.Name][name] = true
	end
	if found == nil then
		ENDLESS += 1
		error(`attente sans fin : {name}`)
	end
	return found
end
CLASS_EVENTS.AttributeChanged = true
do
	local set = Methods.SetAttribute
	Methods.SetAttribute = function(self, name, value)
		local before = Methods.GetAttribute(self, name)
		set(self, name, value)
		if before ~= value then
			self.AttributeChanged:Fire(name)
		end
	end
end
QUALITY = 0
UserSettings = function()
	return { GetService = function() return { SavedQualityLevel = { Value = QUALITY } } end }
end

local GATES = { 30.4, 138.2, 328.2, 533.2, 753.2, 988.2, 1238.81, 1503.81, 1783.81, 2078.81, 2390.81, 2715.81 }
STORES = { 84.28, 237.66, 430.7, 643.2, 870.7, 1113.52, 1371.31, 1643.81, 1931.31, 2234.81, 2553.31, 2884.81 }
local PIECES = {
	FX_DryGrass = { "Light", "Dark", "Puff" },
	FX_Umbrella = { "Red", "White", "Shaft", "Handle" },
	FX_Crab = { "Shell", "Belly", "Eyes", "Pupils", "LegsA", "LegsB", "ArmR", "ArmL", "ClawR", "ClawL" },
	FX_Sleigh = { "Body", "Runners", "Sack", "SantaRed", "SantaSkin", "SantaWhite", "Deer", "Nose", "Antlers", "Harness", "Legs" },
	FX_Rain = { "Puddle", "Ripple", "Crown" },
	FX_Pterodactyl = { "Body", "Beak", "Eyes", "Wing1R", "Wing1L", "Bone1R", "Bone1L", "Wing2R", "Wing2L", "Bone2R", "Bone2L" },
	FX_Rover = { "Body", "Gold", "Panels", "Antenna", "Head", "Lenses", "Pupils", "Tyre", "Rim" },
	FX_Amphora = { "Clay", "Black", "Pattern" },
	FX_PaperCrane = { "Body", "Neck", "Beak", "Tail", "WingR", "WingL", "EdgeR", "EdgeL" },
	FX_Hamster = { "Ring", "Glass", "Body", "Cream", "Black", "PawsA", "PawsB" },
	FX_Shield = { "Red", "Cream", "Iron" },
	FX_BabyDragon = { "Body", "Belly", "Spikes", "Eyes", "Pupils", "WingR", "WingL", "BoneR", "BoneL" },
	FX_MantaRay = { "Back", "Belly", "Horns", "Eyes", "Tail", "Wing1R", "Wing1L", "Under1R", "Under1L", "Wing2R", "Wing2L", "Under2R", "Under2L" },
}
local LIGHTING = { "ClockTime", "Brightness", "Ambient", "OutdoorAmbient", "ColorShift_Top", "ExposureCompensation", "EnvironmentDiffuseScale" }
local ATMOSPHERE = { "Color", "Decay", "Density", "Haze", "Glare", "Offset" }
local CORRECTION = { "TintColor", "Saturation", "Contrast", "Brightness" }

local function part(name, size, at, parent)
	return make("Part", { Name = name, Size = size, CFrame = CFrame.new(at), Anchored = true, CanCollide = false }, parent)
end

-- opts : switches { nom = valeur }, gameId, at (x de départ), before(W) avant le démarrage, server (service de la commande)
function world(opts)
	table.clear(queue)
	table.clear(HEARTBEAT.handlers)
	table.clear(PRERENDER.handlers)
	table.clear(LOG)
	for _, root in { Workspace, ReplicatedStorage, StarterPlayer, ServerScriptService, Players } do
		for _, child in root:GetChildren() do
			child:Destroy()
		end
		rawset(root, "_attrs", {})
		rawset(root, "_attrSignals", {})
		rawset(root, "_signals", {})
	end
	caches.client, caches.server = {}, {}
	RAND, QUALITY = 0, 0
	local W = { says = { chased = false, lowEnd = false, decor = nil }, shown = {}, input = { PreferredInput = Enum.PreferredInput.KeyboardAndMouse }, gui = { ReducedMotionEnabled = false } }

	-- Joueur, caméra, lumière.
	local me = make("Player", { Name = "Clement", UserId = 5011925897 }, Players)
	make("PlayerGui", { Name = "PlayerGui" }, me)
	Players.LocalPlayer = me
	W.me = me
	function W.spawn(x, z)
		if me.Character then
			me.Character:Destroy()
		end
		local body = make("Model", { Name = "Clement" }, Workspace)
		part("HumanoidRootPart", Vector3.new(2, 2, 1), Vector3.new(x, 3, z or 0), body)
		make("Humanoid", { Name = "Humanoid" }, body)
		me.Character = body
	end
	function W.walk(x, z)
		me.Character.HumanoidRootPart.CFrame = CFrame.new(x, 3, z or 0)
		W.camera.CFrame = CFrame.lookAt(Vector3.new(x - 12, 9, z or 0), Vector3.new(x, 5, z or 0))
	end
	W.camera = make("Camera", { Name = "Camera", CameraType = Enum.CameraType.Custom, CFrame = CFrame.new(0, 9, 0) }, Workspace)
	Workspace.CurrentCamera = W.camera
	W.spawn(opts.at or 0)
	W.walk(opts.at or 0)
	local L = make("Folder", { Name = "Lighting" }, nil)
	L.ClockTime, L.Brightness, L.Ambient, L.OutdoorAmbient = 14, 2.2, Color3.fromRGB(184, 168, 152), Color3.fromRGB(150, 135, 165)
	L.ColorShift_Top, L.ExposureCompensation, L.EnvironmentDiffuseScale = Color3.fromRGB(235, 202, 162), 0, 1
	local atm = make("Atmosphere", { Name = "Atmosphere", Color = Color3.fromRGB(185, 212, 255), Decay = Color3.fromRGB(105, 148, 230), Density = 0.3, Haze = 0.6, Glare = 0.1, Offset = 0.25 }, L)
	local cc = make("ColorCorrectionEffect", { Name = "ColorCorrection", TintColor = Color3.new(1, 1, 1), Saturation = 0.22, Contrast = 0.12, Brightness = 0.05 }, L)
	W.L, W.atm, W.cc = L, atm, cc
	function W.light() -- toute la lumière, chaque couleur en trois nombres : comparaison exacte
		local list = {}
		for _, group in { { L, LIGHTING }, { atm, ATMOSPHERE }, { cc, CORRECTION } } do
			for _, name in group[2] do
				local value = group[1][name]
				if type(value) == "number" then
					table.insert(list, value)
				else
					table.insert(list, value.R)
					table.insert(list, value.G)
					table.insert(list, value.B)
				end
			end
		end
		return list
	end
	W.before = W.light()
	function W.sameLight()
		for i, value in W.light() do
			if value ~= W.before[i] then
				return false
			end
		end
		return true
	end

	-- Map : arches, magasins, repères ; modèles de Clément.
	local map = folder(Workspace, "Map")
	W.map = map
	local greybox = folder(Workspace, "Greybox")
	for index, x in GATES do
		local gate = make("Model", { Name = `ZoneGate_{index}` }, folder(greybox, `Zone_{index}`))
		gate.PrimaryPart = part("Base", Vector3.new(1, 1, 1), Vector3.new(x, 0, 0), gate)
		gate:SetAttribute("Zone", index)
		addTag(gate, "ZoneGate")
	end
	for index, x in STORES do
		local home = folder(map, `Zone_{index}`)
		part("Street", Vector3.new(400, 1, 100), Vector3.new(x + 60, -0.5, 0), home)
		for _, z in { -112.45, 112.45 } do
			local store = make("Model", { Name = `STORE_{index}` }, home)
			store:SetAttribute("Zone", index)
			part("Bounds", Vector3.new(67.5, 14.04, 94.5), Vector3.new(x, 7.47, z), store).Transparency = 1
			addTag(store, "NPCStore")
		end
	end
	map.Zone_10:SetAttribute("Z10Origine", Vector3.new(2078.81298828125, 0.05, 0))
	map.Zone_11:SetAttribute("Z11Origine", Vector3.new(2390.81298828125, 0.05, 0))
	folder(Workspace, "ActiveGuards")
	local fx = folder(folder(ReplicatedStorage, "Assets"), "FX")
	W.fx = folder(fx, "ZoneLife")
	for name, pieces in PIECES do
		if name == "FX_BabyDragon" and not opts.dragon then
			continue
		end
		local model = make("Model", { Name = name }, W.fx)
		for _, piece in pieces do
			local mesh = make("MeshPart", { Name = piece, Size = Vector3.new(2, 2, 2), Anchored = true, CanCollide = false }, model)
			mesh:SetAttribute("Offset", CFrame.new(0.2, 0.1, 0) * CFrame.Angles(0, 0.3, 0))
		end
	end
	for name, spec in { Near = { 60, 4, 24, 30, 18 }, Curtain = { 220, 24, 70, 70, 26 }, Back = { 260, 70, 150, 120, 34 } } do
		local box = make("Part", { Name = name, Size = Vector3.new(1, 1, 1), Anchored = true, CanCollide = false, Transparency = 1 }, W.fx.FX_Rain)
		make("ParticleEmitter", { Name = "Drops", Rate = 5, Enabled = false, Lifetime = NumberRange.new(0.5, 0.5) }, box)
		for i, attribute in { "Alive", "Near", "Far", "Width", "Height" } do
			box:SetAttribute(attribute, spec[i])
		end
	end
	local theme = make("Model", { Name = "FX_Event_Cloverfall" }, fx)
	for name, value in { Strength = 1, FadeTime = 2, AtmDensity = 0.5, AtmHaze = 2, AtmColor = Color3.fromRGB(120, 200, 120), CcTint = Color3.fromRGB(200, 255, 200), CcSaturationDelta = 0.1 } do
		theme:SetAttribute(name, value)
	end

	-- Scripts, d'après les chemins de SOURCES ; interrupteurs du scénario.
	local kept, keptMoments = SOURCES["shared/Config/Features.luau"], SOURCES["shared/Config/ZoneMoments.luau"]
	if opts.approved then -- le ptérodactyle validé : son mot Off retiré
		local text, n = string.gsub(keptMoments, "\n%s+Off = true,[^\n]*", "")
		assert(n == 1, "un seul Off attendu")
		SOURCES["shared/Config/ZoneMoments.luau"] = text
	end
	for name, value in opts.switches or {} do
		local text, n = string.gsub(SOURCES["shared/Config/Features.luau"], "\n(%s+)" .. name .. " = %a+,", "\n%1" .. name .. " = " .. tostring(value) .. ",")
		assert(n == 1, `Features.{name} introuvable`)
		SOURCES["shared/Config/Features.luau"] = text
	end
	local roots = { shared = folder(ReplicatedStorage, "Shared"), client = folder(StarterPlayer, "Client"), server = folder(ServerScriptService, "Server") }
	for key in SOURCES do
		local parts = string.split(string.gsub(key, "%.luau$", ""), "/")
		local parent = roots[parts[1]]
		for i = 2, #parts - 1 do
			parent = parent:FindFirstChild(parts[i]) or folder(parent, parts[i])
		end
		local known = parent:FindFirstChild(parts[#parts])
		if known then -- un dossier du même nom déjà créé par ses enfants
			rawset(known, "_class", "ModuleScript")
			moduleSource[known] = key
		else
			moduleScript(parent, parts[#parts], key)
		end
	end
	local controllers = roots.client.Controllers
	local function facade(side, parent, name, api)
		caches[side][make("ModuleScript", { Name = name }, parent)] = api
	end
	facade("client", controllers, "ChaseController", { IsChased = function() return W.says.chased end })
	facade("client", controllers, "EventDecorController", { GetState = function() return { Kind = W.says.decor } end })
	facade("client", controllers, "ShatterController", { IsLowEnd = function() return W.says.lowEnd end })
	facade("client", controllers, "NotifyController", { Show = function(text, kind) table.insert(W.shown, `{kind}: {text}`) end })
	local services = { Lighting = L, UserInputService = W.input, GuiService = W.gui }
	for _, side in { "client", "server" } do
		local real = makeGame(side)
		local run = real:GetService("RunService")
		run.PreRender = PRERENDER
		run.IsStudio = function() return opts.studio == true end
		games[side] = { GameId = opts.gameId or 10774974820, GetService = function(_, name)
			return services[name] or real:GetService(name)
		end }
	end
	function W.require(path)
		local node = roots.client
		for _, name in string.split(path, ".") do
			node = node:FindFirstChild(name)
		end
		return requireModule(node, "client")
	end
	if opts.before then
		opts.before(W)
	end
	W.sky, W.themes, W.gates = W.require("Controllers.SkyController"), W.require("Controllers.EventThemeController"), W.require("Controllers.ZoneGateController")
	W.mask, W.main = W.require("Controllers.UI.HudMask"), W.require("Controllers.ZoneLifeController")
	W.gates.Start()
	W.sky.Start()
	W.themes.Start()
	W.idleQueue, W.idleBeats = #queue, #HEARTBEAT.handlers
	clearLog() -- lignes des autres modules à leur chargement
	W.startedAt = now()
	taskLib.spawn(W.main.Start)
	SOURCES["shared/Config/Features.luau"], SOURCES["shared/Config/ZoneMoments.luau"] = kept, keptMoments

	-- Lecture.
	function W.what() return W.main.GetState().Playing end
	function W.playing() return W.what() ~= nil end
	function W.stopping() return W.main.GetState().Stopping end
	function W.links() return #PRERENDER.handlers end
	function W.folders()
		local list = {}
		for _, child in Workspace:GetChildren() do
			if string.sub(child.Name, 1, 9) == "ZoneLife_" then
				table.insert(list, string.sub(child.Name, 10))
			end
		end
		table.sort(list)
		return table.concat(list, " ")
	end
	function W.count(name) -- pièces de ce nom dans la scène
		local n = 0
		for _, child in Workspace:GetChildren() do
			for _, piece in if string.sub(child.Name, 1, 9) == "ZoneLife_" then child:GetChildren() else {} do
				n += if piece.Name == name then 1 else 0
			end
		end
		return n
	end
	function W.visible() -- pièces ailleurs qu'au rangement (400 studs sous la map)
		local n = 0
		for _, child in Workspace:GetChildren() do
			for _, piece in if string.sub(child.Name, 1, 9) == "ZoneLife_" then child:GetChildren() else {} do
				n += if piece:IsA("BasePart") and piece.CFrame.Y > -300 then 1 else 0
			end
		end
		return n
	end
	function W.middle() -- place moyenne, le long de la rue, des pièces visibles
		local sum, n = 0, 0
		for _, child in Workspace:GetChildren() do
			for _, piece in if string.sub(child.Name, 1, 9) == "ZoneLife_" then child:GetChildren() else {} do
				if piece:IsA("BasePart") and piece.CFrame.Y > -300 then
					sum, n = sum + piece.CFrame.X, n + 1
				end
			end
		end
		return sum / n
	end
	function W.rates()
		local sum = 0
		for _, name in { "Near", "Curtain", "Back" } do
			sum += Workspace.ZoneLife_Rain[name].Drops.Rate
		end
		return sum
	end
	-- Avance jusqu'à ce que `test()` soit vrai, au plus `limit` s ; rend la durée, ou nil.
	function W.till(test, limit, frame)
		local from = now()
		while now() - from < limit do
			if test() then
				return now() - from
			end
			advance(frame or 0.1, frame or 0.1)
		end
		return if test() then now() - from else nil
	end
	function W.warnings() return logCount("", "WARN") end
	function W.theme(id, seconds)
		Workspace:SetAttribute("AdminAbuseThemeEndsAt", if id then now() + SERVER_TIME_OFFSET + seconds else nil)
		Workspace:SetAttribute("AdminAbuseTheme", id)
	end
	function W.command()
		W.shown = {}
		me:SetAttribute("ZoneMomentTest", (me:GetAttribute("ZoneMomentTest") or 0) + 1)
		return W.shown[1]
	end
	return W
end
