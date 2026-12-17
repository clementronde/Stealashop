--!nocheck
-- Banc l805 : invite de la boîte aux lettres avec StreamingEnabled (Features.FeedbackPromptStreaming) ; vrai FeedbackController.
local checks, fails = 0, 0
local function check(ok, what)
	checks += 1
	if not ok then
		fails += 1
		print("ÉCHEC : " .. what)
	elseif VERBOSE then
		print("ok : " .. what)
	end
end

------------------------------------------------------------------------------
-- Faux Roblox : instances avec Parent, descendants, signaux de propriété
------------------------------------------------------------------------------

local function signal()
	local s = { handlers = {} }
	function s:Connect(fn)
		table.insert(self.handlers, fn)
		return { Disconnect = function() end }
	end
	function s:Fire(...)
		for _, h in table.clone(self.handlers) do
			h(...)
		end
	end
	return s
end

local internal = setmetatable({}, { __mode = "k" })
local methods = {}
local InstMT = {}

local KINDS = {
	BasePart = { Part = true, MeshPart = true },
	GuiButton = { TextButton = true, ImageButton = true },
	GuiObject = { Frame = true, TextLabel = true, TextBox = true, TextButton = true, ImageButton = true },
}

local function new(class, name)
	local obj = setmetatable({}, InstMT)
	internal[obj] = {
		ClassName = class,
		Name = name or class,
		children = {},
		parent = nil,
		propSignals = {},
		DescendantAdded = signal(),
		DescendantRemoving = signal(),
		Triggered = if class == "ProximityPrompt" then signal() else nil,
		Activated = if KINDS.GuiButton[class] then signal() else nil,
	}
	return obj
end

local function descendants(obj, out)
	for _, child in internal[obj].children do
		table.insert(out, child)
		descendants(child, out)
	end
	return out
end

local function setParent(obj, newParent)
	local d = internal[obj]
	local old = d.parent
	if old == newParent then
		return
	end
	if old then
		local list = { obj }
		descendants(obj, list)
		local a = old
		while a do
			for _, x in list do
				internal[a].DescendantRemoving:Fire(x)
			end
			a = internal[a].parent
		end
		local kids = internal[old].children
		for i, c in kids do
			if c == obj then
				table.remove(kids, i)
				break
			end
		end
	end
	d.parent = newParent
	if newParent then
		table.insert(internal[newParent].children, obj)
		local list = { obj }
		descendants(obj, list)
		local a = newParent
		while a do
			for _, x in list do
				internal[a].DescendantAdded:Fire(x)
			end
			a = internal[a].parent
		end
	end
end

InstMT.__index = function(obj, k)
	local d = internal[obj]
	if k == "Parent" then
		return d.parent
	end
	if methods[k] then
		return methods[k]
	end
	return d[k]
end
InstMT.__newindex = function(obj, k, v)
	if k == "Parent" then
		setParent(obj, v)
		return
	end
	local d = internal[obj]
	d[k] = v
	local s = d.propSignals[k]
	if s then
		s:Fire()
	end
end
InstMT.__tostring = function(obj)
	return internal[obj].Name
end

function methods.IsA(self, class)
	local c = internal[self].ClassName
	return c == class or class == "Instance" or (KINDS[class] ~= nil and KINDS[class][c] == true)
end
function methods.GetChildren(self)
	return table.clone(internal[self].children)
end
function methods.GetDescendants(self)
	return descendants(self, {})
end
function methods.FindFirstChild(self, name, recursive)
	local list = if recursive then descendants(self, {}) else internal[self].children
	for _, c in list do
		if internal[c].Name == name then
			return c
		end
	end
	return nil
end
methods.WaitForChild = methods.FindFirstChild
function methods.FindFirstChildWhichIsA(self, class, recursive)
	local list = if recursive then descendants(self, {}) else internal[self].children
	for _, c in list do
		if methods.IsA(c, class) then
			return c
		end
	end
	return nil
end
function methods.IsDescendantOf(self, other)
	local a = internal[self].parent
	while a do
		if a == other then
			return true
		end
		a = internal[a].parent
	end
	return false
end
function methods.GetPropertyChangedSignal(self, prop)
	local d = internal[self]
	d.propSignals[prop] = d.propSignals[prop] or signal()
	return d.propSignals[prop]
end
function methods.Destroy(self)
	setParent(self, nil)
end

-- Valeurs Roblox inertes.
local inert = setmetatable({}, { __index = function(t) return function() return {} end end })
local fakeEnum = setmetatable({}, { __index = function(_, a)
	return setmetatable({}, { __index = function(_, b) return a .. "." .. b end })
end })

-- Nœuds script/ReplicatedStorage pour require : path « shared/Config/Feedback » → module.
local nodes = {}
local function node(path)
	if nodes[path] then
		return nodes[path]
	end
	local n = { __path = path, Name = string.match(path, "([^/]+)$") }
	nodes[path] = n
	setmetatable(n, { __index = function(self, key)
		if key == "Parent" then
			local p = string.match(path, "^(.*)/[^/]+$")
			return if p then node(p) else nil
		end
		return node(path .. "/" .. tostring(key))
	end })
	function n.FindFirstChild(_self, key) return node(path .. "/" .. key) end
	n.WaitForChild = n.FindFirstChild
	return n
end

------------------------------------------------------------------------------
-- Monde et scénario
------------------------------------------------------------------------------

local env
local workspaceInst, storageInst, playerGui, localPlayer, otherPlayer
local tagged, tagAdded

local function newWorld(flags)
	env = { flags = flags, sent = {}, resultHandlers = {}, delays = {} }
	workspaceInst = new("Workspace", "Workspace")
	storageInst = new("Folder", "ReplicatedStorage")
	playerGui = new("PlayerGui", "PlayerGui")
	localPlayer = { Name = "Moi", UserId = 1, WaitForChild = function(_s, n) assert(n == "PlayerGui") return playerGui end }
	otherPlayer = { Name = "Autre", UserId = 2 }
	tagged = { FeedbackBox = {} }
	tagAdded = { FeedbackBox = signal() }
end

local fakeCollection = {
	GetTagged = function(_s, tag) return table.clone(tagged[tag] or {}) end,
	GetInstanceAddedSignal = function(_s, tag)
		tagAdded[tag] = tagAdded[tag] or signal()
		return tagAdded[tag]
	end,
}
local function tag(inst)
	table.insert(tagged.FeedbackBox, inst)
	tagAdded.FeedbackBox:Fire(inst)
end

local fakeServices = {
	CollectionService = fakeCollection,
	Players = setmetatable({}, { __index = function(_, k) if k == "LocalPlayer" then return localPlayer end end }),
	ReplicatedStorage = { WaitForChild = function(_s, n) assert(n == "Shared") return node("shared") end },
}
local fakeGame = {}
function fakeGame:GetService(name) return assert(fakeServices[name], "service " .. name) end

local fakeNet = { Client = {} }
fakeNet.Client.SendFeedback = { Fire = function(_s, text) table.insert(env.sent, text) end }
fakeNet.Client.FeedbackResult = { Connect = function(_s, fn) table.insert(env.resultHandlers, fn) end }

local overrides = {
	["shared/LiveFeatures"] = { On = function(name) return env.flags[name] == true end },
	["shared/Contract/Find"] = {
		all = function(root, name)
			local out = {}
			for _, d in root:GetDescendants() do
				if d.Name == name then table.insert(out, d) end
			end
			return out
		end,
	},
	["client/Controllers/UI/Motion"] = { Activated = function(button) return button.Activated end },
	["shared/Net/Net"] = fakeNet,
}

local cache = {}
local function load(path)
	if cache[path] == nil then
		local src = assert(SOURCES[path .. ".luau"], "source absente : " .. path)
		local fn = assert(loadstring(src, "=" .. path))
		local e = setmetatable({
			script = node(path), game = fakeGame, workspace = workspaceInst, require = nil,
			Instance = { new = function(class) return new(class) end },
			Color3 = inert, UDim2 = inert, Vector2 = inert, Enum = fakeEnum,
			task = { delay = function(t, fn2, ...) table.insert(env.delays, { t, fn2, ... }) end, defer = function(fn2, ...) fn2(...) end },
			warn = function() end, print = function() end,
		}, { __index = getfenv(0) })
		e.require = function(n) return overrides[n.__path] or load(n.__path) end
		setfenv(fn, e)
		cache[path] = fn()
	end
	return cache[path]
end

-- Contrôleur neuf (module rechargé) dans un monde neuf.
local function fresh(flags)
	newWorld(flags)
	cache["client/Controllers/FeedbackController"] = nil
	cache["shared/Config/Feedback"] = nil
	return load("client/Controllers/FeedbackController")
end

-- Boîte de Clément : Model ENV_Hub_Mailbox (PlotIndex), pièces Post, Body, PromptAnchor (= PrimaryPart).
local function mailbox(parent, withParts)
	local m = new("Model", "ENV_Hub_Mailbox")
	m.Parent = parent
	if withParts then
		local post = new("MeshPart", "Post")
		post.Parent = m
		local anchor = new("Part", "PromptAnchor")
		anchor.Parent = m
		m.PrimaryPart = anchor
	end
	return m
end

local function prompts(root)
	local out = {}
	for _, d in root:GetDescendants() do
		if d.Name == "FeedbackPrompt" and d:IsA("ProximityPrompt") then table.insert(out, d) end
	end
	return out
end

-- Arrivée par streaming : la pièce entre dans le Model, puis la référence PrimaryPart se résout (ordre du vrai client).
local function streamIn(model, class, name, primary)
	local part = new(class, name)
	part.Parent = model
	if primary then model.PrimaryPart = part end
	return part
end
local function streamOut(model, part)
	part.Parent = nil
	if model.PrimaryPart == part then model.PrimaryPart = nil end
end

local ON = { FeedbackBox = true, FeedbackKind = true, FeedbackPromptStreaming = true }
local OFF = { FeedbackBox = true, FeedbackKind = true, FeedbackPromptStreaming = false }

------------------------------------------------------------------------------
-- 0. L'interrupteur dans Features : X = false (PROD, C2), XDev = true
------------------------------------------------------------------------------
do
	local text = SOURCES["shared/Config/Features.luau"]
	check(string.find(text, "\n\tFeedbackPromptStreaming = true,", 1, true) ~= nil, "Features : FeedbackPromptStreaming = true (PROD allumé, alignement du 17/12 tard)")
	check(string.find(text, "\n\tFeedbackPromptStreamingDev = true,", 1, true) ~= nil, "Features : FeedbackPromptStreamingDev = true (DEV allumé)")
end

------------------------------------------------------------------------------
-- 1. Le symptôme : Model taggé arrivé avant ses pièces (StreamingEnabled), puis Post et PromptAnchor arrivent
------------------------------------------------------------------------------
do
	local C = fresh(ON)
	local m = mailbox(workspaceInst, false)
	tagged.FeedbackBox = { m }
	C.Start()
	check(#prompts(m) == 0, "1 : pas de pièce, pas encore d'invite")
	streamIn(m, "MeshPart", "Post", false)
	local anchor = streamIn(m, "Part", "PromptAnchor", true)
	local list = prompts(m)
	check(#list == 1, "1 : une seule invite après l'arrivée des pièces (vu : " .. #list .. ")")
	check(list[1] ~= nil and list[1].Parent == anchor, "1 : l'invite est sur PromptAnchor (PrimaryPart)")
	check(list[1] ~= nil and list[1].ActionText == "Send feedback" and list[1].ObjectText == "Mailbox", "1 : texte « Send feedback » / « Mailbox »")
	check(list[1] ~= nil and list[1].MaxActivationDistance == 10 and list[1].HoldDuration == 0.3 and list[1].RequiresLineOfSight == false, "1 : portée 10, maintien 0,3 s, sans ligne de vue")

	-- 4. PromptAnchor sort du streaming (l'invite part avec elle), puis rentre (pièce neuve) : une invite, sur la neuve.
	streamOut(m, anchor)
	local back = streamIn(m, "Part", "PromptAnchor", true)
	list = prompts(m)
	check(#list == 1, "4 : une seule invite après un aller-retour du streaming (vu : " .. #list .. ")")
	check(list[1] ~= nil and list[1].Parent == back, "4 : l'invite est sur la PromptAnchor revenue")

	-- 5. Invite déclenchée par le joueur local : UI_Feedback ouvert ; par un autre : rien.
	local gui = playerGui:FindFirstChild("UI_Feedback")
	check(gui ~= nil and gui.Enabled == false, "5 : UI_Feedback (repli gris) présent et fermé au départ")
	if list[1] then
		list[1].Triggered:Fire(otherPlayer)
		check(gui.Enabled == false, "5 : invite d'un autre joueur : écran fermé")
		list[1].Triggered:Fire(localPlayer)
		check(gui.Enabled == true, "5 : invite du joueur : UI_Feedback ouvert")
	end
end

------------------------------------------------------------------------------
-- 2. Boîte déjà chargée au démarrage, boîte taggée après, modèle rangé de ReplicatedStorage
------------------------------------------------------------------------------
for _, pass in { { "allumé", ON }, { "coupé", OFF } } do
	local label, flags = pass[1], pass[2]
	local C = fresh(flags)
	local loaded = mailbox(workspaceInst, true)
	local template = mailbox(storageInst, true)
	tagged.FeedbackBox = { loaded, template }
	C.Start()
	local list = prompts(loaded)
	check(#list == 1 and list[1].Parent == loaded.PrimaryPart, `2 ({label}) : boîte chargée : une invite sur PromptAnchor`)
	check(#prompts(template) == 0, `2 ({label}) : modèle rangé de ReplicatedStorage : aucune invite`)
	local later = mailbox(workspaceInst, true)
	tag(later)
	list = prompts(later)
	check(#list == 1 and list[1].Parent == later.PrimaryPart, `2 ({label}) : boîte taggée après le démarrage : une invite`)
end

------------------------------------------------------------------------------
-- 3. Passe coupée : comme avant (une seule tentative au tag : pièces arrivées après = aucune invite)
------------------------------------------------------------------------------
do
	local C = fresh(OFF)
	local m = mailbox(workspaceInst, false)
	tagged.FeedbackBox = { m }
	C.Start()
	streamIn(m, "MeshPart", "Post", false)
	streamIn(m, "Part", "PromptAnchor", true)
	check(#prompts(m) == 0, "3 (coupé) : pièces arrivées après le tag : aucune invite, comme avant")
end

------------------------------------------------------------------------------
-- 6. Parcours complet : BUG, texte, envoi, confirmation (allumé)
------------------------------------------------------------------------------
do
	local C = fresh(ON)
	local m = mailbox(workspaceInst, false)
	tagged.FeedbackBox = { m }
	C.Start()
	streamIn(m, "Part", "PromptAnchor", true)
	local p = prompts(m)[1]
	check(p ~= nil, "6 : invite posée")
	if p then
		p.Triggered:Fire(localPlayer)
	end
	local gui = playerGui:FindFirstChild("UI_Feedback")
	local box = gui and gui:FindFirstChild("MessageBox", true)
	local send = gui and gui:FindFirstChild("SendButton", true)
	local bug = gui and gui:FindFirstChild("BugButton", true)
	local status = gui and gui:FindFirstChild("Status", true)
	check(box ~= nil and send ~= nil and bug ~= nil and status ~= nil, "6 : écran avec MessageBox, SendButton, BugButton, Status")
	if box and send and bug and status then
		box.Text = "The door of my shop is stuck"
		send.Activated:Fire()
		check(#env.sent == 0 and status.Text == "Pick BUG or IDEA first.", "6 : sans catégorie : rien n'est envoyé, « Pick BUG or IDEA first. »")
		bug.Activated:Fire()
		send.Activated:Fire()
		check(#env.sent == 1 and env.sent[1] == "[BUG] The door of my shop is stuck", "6 : SendFeedback reçoit « [BUG] The door of my shop is stuck »")
		check(status.Text == "Sending...", "6 : « Sending... » pendant l'attente")
		for _, h in env.resultHandlers do
			h("Sent", "Thanks! Your message was sent to the team.")
		end
		check(status.Text == "Thanks! Your message was sent to the team.", "6 : confirmation affichée")
		check(box.Text == "", "6 : texte vidé après l'envoi")
		check(#env.delays == 1 and env.delays[1][1] == 1.5, "6 : fermeture prévue 1,5 s après le merci")
		if env.delays[1] then
			env.delays[1][2]()
		end
		check(gui.Enabled == false, "6 : écran fermé après le délai")
	end
end

print(`banc l805 : {checks} vérification(s), {fails} échec(s)`)
