--!nocheck
-- Banc l894 : prélude commun (posé par run.sh après SOURCES[chemin] = texte). Faux arbre de modules pour charger les
-- vrais modules du dépôt hors Studio : ReplicatedStorage.Shared = shared/, script.Parent = dossier du module ; require(nœud)
-- charge SOURCES["<chemin>.luau"] une fois. OVERRIDE[chemin] remplace un module (Features, ProductIds…).

local checks, fails = 0, 0
function check(cond, label)
	checks += 1
	if cond then
		if VERBOSE then
			print("ok    " .. label)
		end
	else
		fails += 1
		print("ÉCHEC " .. label)
	end
end
function near(a, b, eps)
	return type(a) == "number" and type(b) == "number" and math.abs(a - b) <= (eps or 1e-6)
end
function summary(label)
	print(`{label} : {checks} vérification(s), {fails} échec(s)`)
end
function src(path)
	local s = SOURCES[path]
	assert(type(s) == "string", "source absente : " .. tostring(path))
	return s
end
function has(path, needle)
	return string.find(src(path), needle, 1, true) ~= nil
end
function body(path, header)
	local s = src(path)
	local a = string.find(s, header, 1, true)
	assert(a ~= nil, header .. " absent de " .. path)
	local b = string.find(s, "\nend\n", a, true)
	assert(b ~= nil, "fin de " .. header .. " introuvable dans " .. path)
	return string.sub(s, a, b + 4)
end


-- Faux types Roblox (juste ce que les Config lisent au chargement).
local VM = {}
local function v3(x, y, z)
	return setmetatable({ X = x or 0, Y = y or 0, Z = z or 0 }, VM)
end
VM.__index = function(a, k)
	if k == "Magnitude" then
		return math.sqrt(a.X * a.X + a.Y * a.Y + a.Z * a.Z)
	end
	return nil
end
VM.__add = function(a, b) return v3(a.X + b.X, a.Y + b.Y, a.Z + b.Z) end
VM.__sub = function(a, b) return v3(a.X - b.X, a.Y - b.Y, a.Z - b.Z) end
VM.__unm = function(a) return v3(-a.X, -a.Y, -a.Z) end
VM.__mul = function(a, b)
	if type(a) == "number" then return v3(a * b.X, a * b.Y, a * b.Z) end
	if type(b) == "number" then return v3(a.X * b, a.Y * b, a.Z * b) end
	return v3(a.X * b.X, a.Y * b.Y, a.Z * b.Z)
end
Vector3 = { new = v3, zero = v3(0, 0, 0), one = v3(1, 1, 1), xAxis = v3(1, 0, 0), yAxis = v3(0, 1, 0), zAxis = v3(0, 0, 1) }
local function box(...) return { ... } end
local function color(r, g, b) return { R = r, G = g, B = b } end
Color3 = { new = color, fromRGB = function(r, g, b) return color(r / 255, g / 255, b / 255) end, fromHex = function(h) return { Hex = h } end, fromHSV = color }
CFrame = { new = box, lookAt = box, Angles = box, identity = {} }
Vector2 = { new = box, zero = {} }
UDim2 = { new = box, fromScale = box, fromOffset = box }
UDim = { new = box }
NumberRange = { new = box }
NumberSequence = { new = box }
NumberSequenceKeypoint = { new = box }
ColorSequence = { new = box }
ColorSequenceKeypoint = { new = box }
Font = { new = box, fromEnum = box }
local function enumProxy(path)
	return setmetatable({}, { __index = function(_, k) return enumProxy(path .. "." .. k) end, __tostring = function() return path end })
end
Enum = enumProxy("Enum")

OVERRIDE = OVERRIDE or {}
local loaded = {}
local function isDir(path)
	local prefix = path .. "/"
	for key in SOURCES do
		if string.sub(key, 1, #prefix) == prefix then
			return true
		end
	end
	return false
end
local function exists(path)
	return OVERRIDE[path] ~= nil or SOURCES[path .. ".luau"] ~= nil or isDir(path)
end
local function dirname(path)
	return string.match(path, "^(.*)/[^/]*$") or ""
end
local Node = {}
local nodes = {}
function node(path)
	local n = nodes[path]
	if n == nil then
		n = setmetatable({ __path = path }, Node)
		nodes[path] = n
	end
	return n
end
local function childPath(path, name)
	if path == "RS" then
		if name == "Shared" then
			return "shared"
		end
		return nil
	end
	local p = path .. "/" .. name
	return if exists(p) then p else nil
end
Node.__index = function(self, key)
	local path = rawget(self, "__path")
	if key == "WaitForChild" or key == "FindFirstChild" then
		return function(_, name)
			local c = childPath(path, name)
			if c then
				return node(c)
			end
			if key == "WaitForChild" then
				error("absent : " .. path .. "/" .. tostring(name))
			end
			return nil
		end
	elseif key == "Parent" then
		return node(dirname(path))
	elseif key == "Name" then
		return string.match(path, "([^/]*)$")
	elseif key == "IsA" then
		return function(_, class)
			if class == "ModuleScript" then
				return OVERRIDE[path] ~= nil or SOURCES[path .. ".luau"] ~= nil
			end
			return class == "Folder" or class == "Instance"
		end
	elseif key == "GetAttribute" then
		return function()
			return nil
		end
	end
	local c = childPath(path, key)
	return if c then node(c) else nil
end

local fakeGame = {}
function fakeGame:GetService(name)
	if name == "ReplicatedStorage" then
		return node("RS")
	end
	return FAKE_SERVICES and FAKE_SERVICES[name] or setmetatable({}, { __index = function()
		return function() end
	end })
end
game = fakeGame

function load(path)
	if OVERRIDE[path] ~= nil then
		return OVERRIDE[path]
	end
	if loaded[path] ~= nil then
		return loaded[path]
	end
	local chunk = assert(loadstring("local script, require = ...\n" .. src(path .. ".luau"), path))
	local result = chunk(node(path), function(n)
		if type(n) == "table" and rawget(n, "__path") then
			return load(rawget(n, "__path"))
		end
		error("require inconnu : " .. tostring(n))
	end)
	loaded[path] = result
	return result
end
function reset()
	table.clear(loaded)
end
