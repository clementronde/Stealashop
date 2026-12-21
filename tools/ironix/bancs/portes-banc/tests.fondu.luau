--!nocheck
-- Banc portes, partie « fondu » (Cantin 21/12, Features.CarryFadeForAll) : vrai CarryController avec les vrais Config,
-- LiveFeatures et CarryVisualFind, dans un petit faux monde. Attentes en littéraux (seuil ×4, fondu 0,55).
local ON = PO_PASS ~= "off"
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

-- Faux monde --------------------------------------------------------------------------------------------------------
local function signal()
	local s = { fns = {} }
	function s:Connect(fn)
		table.insert(self.fns, fn)
		return {
			Disconnect = function()
				local i = table.find(s.fns, fn)
				if i then
					table.remove(s.fns, i)
				end
			end,
		}
	end
	function s:Fire(...)
		for _, f in table.clone(self.fns) do
			f(...)
		end
	end
	return s
end
local function sig(t, k)
	t[k] = t[k] or signal()
	return t[k]
end
local PARENTS = { MeshPart = { "BasePart" }, Texture = { "Decal" } }
local function inst(class, name, props)
	local data = { ClassName = class, Name = name }
	for k, val in props or {} do
		data[k] = val
	end
	local kids, attrs, changed = {}, {}, {}
	local api = { ChildAdded = signal(), DescendantAdded = signal(), AttributeChanged = signal() }
	function api:IsA(c)
		return c == class or c == "Instance" or table.find(PARENTS[class] or {}, c) ~= nil
	end
	function api:FindFirstChild(n)
		for _, k in kids do
			if k.Name == n then
				return k
			end
		end
		return nil
	end
	function api:WaitForChild(n)
		return assert(self:FindFirstChild(n), "WaitForChild " .. n)
	end
	function api:FindFirstChildOfClass(c)
		for _, k in kids do
			if k.ClassName == c then
				return k
			end
		end
		return nil
	end
	function api:GetChildren()
		return table.clone(kids)
	end
	function api:GetDescendants()
		local list = {}
		local function go(node)
			for _, k in node:GetChildren() do
				table.insert(list, k)
				go(k)
			end
		end
		go(self)
		return list
	end
	function api:GetAttribute(a)
		return attrs[a]
	end
	function api:SetAttribute(a, val)
		attrs[a] = val
		sig(changed, "@" .. a):Fire()
	end
	function api:GetAttributeChangedSignal(a)
		return sig(changed, "@" .. a)
	end
	function api:GetPropertyChangedSignal(p)
		return sig(changed, p)
	end
	function api:GetScale()
		return data.Scale or 1
	end
	function api:UnequipTools() end
	function api:Add(k)
		table.insert(kids, k)
		k.Parent = self
		api.ChildAdded:Fire(k)
		local up = self
		while up do
			up.DescendantAdded:Fire(k)
			up = up.Parent
		end
		return k
	end
	return setmetatable({}, {
		__index = function(self, k)
			if api[k] ~= nil then
				return api[k]
			end
			if data[k] ~= nil then
				return data[k]
			end
			return api.FindFirstChild(self, k)
		end,
		__newindex = function(_, k, val)
			if data[k] ~= val then
				data[k] = val
				if changed[k] then
					changed[k]:Fire()
				end
			end
		end,
	})
end

local me, other = inst("Player", "Moi", { UserId = 1 }), inst("Player", "Autre", { UserId = 2 })
for _, p in { me, other } do
	p.CharacterAdded = signal()
	p.Character = inst("Model", "Perso")
	p.Character:Add(inst("Humanoid", "Humanoid"))
end
local tagAdded, tagRemoved, tagged = {}, {}, {}
local CollectionService = {}
function CollectionService:GetInstanceAddedSignal(t)
	return sig(tagAdded, t)
end
function CollectionService:GetInstanceRemovedSignal(t)
	return sig(tagRemoved, t)
end
function CollectionService:GetTagged(t)
	return table.clone(tagged[t] or {})
end
local RS = inst("ReplicatedStorage", "ReplicatedStorage")
local Workspace = inst("Workspace", "Workspace")
local yes, no = function() return true end, function() return false end
local services = {
	Players = {
		LocalPlayer = me,
		GetPlayers = function() return { me, other } end,
		GetPlayerFromCharacter = function(_, c)
			return if c == me.Character then me elseif c == other.Character then other else nil
		end,
	},
	CollectionService = CollectionService,
	ReplicatedStorage = RS,
	Workspace = Workspace,
	RunService = { IsStudio = no, IsServer = no, IsClient = yes, IsRunning = yes, RenderStepped = signal(), Heartbeat = signal() },
}
local fakeGame = { GameId = 10774974820, PlaceId = 0, PrivateServerOwnerId = 0, PrivateServerId = "" } -- jeu DEV
function fakeGame:GetService(n)
	return assert(services[n], "service " .. n)
end

local paths, cache = {}, {}
local client = inst("Folder", "client")
local all = {}
for path in SOURCES do
	table.insert(all, path)
end
table.sort(all)
for _, path in all do
	local parts = string.split((string.gsub(path, "%.luau$", "")), "/")
	local at = if parts[1] == "shared" then RS else client
	if parts[1] == "shared" then
		parts[1] = "Shared"
	else
		table.remove(parts, 1)
	end
	for i, part in parts do
		local child = at:FindFirstChild(part)
		if child == nil then
			child = at:Add(inst(if i == #parts then "ModuleScript" else "Folder", part))
		end
		at = child
	end
	paths[at] = path
end
-- Types Roblox lus au chargement des Config (couleurs, courbes, vecteurs) : une valeur neutre suffit ici.
-- (userdata, pas une table : DeepFreeze ne la parcourt pas.)
local neutral = newproxy(true)
do
	local meta = getmetatable(neutral)
	local function same()
		return neutral
	end
	for _, name in { "__index", "__call", "__add", "__sub", "__mul", "__div", "__unm" } do
		meta[name] = same
	end
end
local function req(module)
	local path = assert(paths[module], "module inconnu")
	if cache[path] == nil then
		local env = setmetatable({
			script = module,
			game = fakeGame,
			workspace = Workspace,
			require = req,
			Color3 = neutral, Enum = neutral, Vector2 = neutral, Vector3 = neutral, CFrame = neutral, UDim2 = neutral, UDim = neutral,
			TweenInfo = neutral, ColorSequence = neutral, NumberSequence = neutral, NumberRange = neutral, Font = neutral,
			task = {
				defer = function(f, ...) f(...) end,
				spawn = function(f, ...) f(...) end,
				delay = function() end,
				wait = function() end,
			},
		}, { __index = getfenv() })
		local f = assert(loadstring(SOURCES[path], path))
		setfenv(f, env)
		cache[path] = { f() }
	end
	return cache[path][1]
end

-- Vérifications -----------------------------------------------------------------------------------------------------
local Features = req(RS.Shared.Config.Features)
check(Features.CarryFadeForAll == ON and Features.CarryFadeForAllDev == ON, "0 interrupteur à la valeur de la passe")
req(client.Controllers.CarryController).Start()

local function model(name, scale, base)
	local m = inst("Model", name, { Scale = scale })
	if base then
		m:SetAttribute("BaseScale", base)
	end
	m:Add(inst("MeshPart", "Corps", { LocalTransparencyModifier = 0 })):Add(inst("Decal", "Image", { LocalTransparencyModifier = 0 }))
	return m
end
local function show(m)
	tagged.CarriedItem = tagged.CarriedItem or {}
	table.insert(tagged.CarriedItem, m)
	sig(tagAdded, "CarriedItem"):Fire(m)
	return m
end
local function is(m, value, what)
	local a, b = m.Corps.LocalTransparencyModifier, m.Corps.Image.LocalTransparencyModifier
	check(a == value and b == value, `{what} : {value} attendu (lu {a}, {b})`)
end
local FADED = if ON then 0.55 else 0

-- CarryVisualOutside (18/12) : le modèle porté est dans Workspace/CarryVisuals/<UserId>, pas dans le personnage.
local CarryVisualFind = req(RS.Shared.CarryVisualFind)
local visuals = Workspace:Add(inst("Folder", "CarryVisuals"))
local function outside(player, scale)
	local m = model("CarryVisual", scale)
	m:SetAttribute("CarrierUserId", player.UserId)
	visuals:Add(inst("Folder", tostring(player.UserId))):Add(m)
	return m
end
local theirs = outside(other, 4)
check(theirs.Parent.Parent == visuals and CarryVisualFind.Find(other.Character) == theirs, "1a porté hors du personnage, retrouvé par CarryVisualFind")
is(show(theirs), FADED, "1b gros objet porté par un autre, hors de son personnage")
local third = inst("Model", "Perso")
local within = third:Add(model("CarryVisual", 4))
is(show(within), FADED, "1c gros objet porté par un autre, dans son personnage (CarryVisualOutside coupé)")
local tool = other.Character:Add(inst("Tool", "Objet"))
is(show(tool:Add(model("HeldItem", 30))), FADED, "2 gros objet en main d'un autre (Tool)")
is(show(model("CarryVisual", 3.9)), 0, "3 petit objet porté : plein")
is(show(model("HeldItem", 1)), 0, "4 petit objet en main : plein")
is(show(model("Drop_7", 100)), 0, "5 gros objet au sol : plein")
is(show(model("CarryVisual", 7, 3.57)), 0, "6 modèle livré à ×3,57, poids ×1,96 : plein")
is(show(model("CarryVisual", 15, 3.57)), FADED, "7 modèle livré à ×3,57, poids ×4,2 : translucide")
local mine = outside(me, 10)
check(CarryVisualFind.Find(me.Character) == mine, "8a le sien retrouvé hors du personnage")
is(show(mine), 0.55, "8 le porteur voit le sien translucide, comme avant")
if ON then
	theirs.Corps.LocalTransparencyModifier = 1
	check(theirs.Corps.LocalTransparencyModifier == 1, "9a un effet qui cache l'objet passe devant")
	theirs.Corps.LocalTransparencyModifier = 0
	check(theirs.Corps.LocalTransparencyModifier == 0.55, "9b l'effet fini, il redevient translucide")
	local late = theirs:Add(inst("MeshPart", "Tard", { LocalTransparencyModifier = 0 }))
	check(late.LocalTransparencyModifier == 0.55, "10 pièce arrivée après coup : translucide")
	sig(tagRemoved, "CarriedItem"):Fire(theirs)
	theirs.Corps.LocalTransparencyModifier = 0
	check(theirs.Corps.LocalTransparencyModifier == 0, "11 plus porté : plus suivi")
end
print(`banc portes fondu : {checks} vérification(s), {fails} échec(s)`)
