--!nocheck
-- L-748 : scénarios (voir run.sh). SOURCES est posé par run.sh.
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
-- Faux Color3 (Rarities) : valeurs factices.
Color3 = setmetatable({}, { __index = function() return function() return {} end end })
local DEV_GAME = 10774974820 -- GameId du jeu DEV (ProductIds.IsDev)

-- Faux arbre script/require sur les sources de shared ; `edit(path, src)` retouche une source avant chargement.
local function world(gameId, edit)
	local fakeGame = { GameId = gameId, PlaceId = 0, PrivateServerOwnerId = 0 }
	function fakeGame:GetService(_name)
		return setmetatable({}, { __index = function() return function() return false end end })
	end
	local nodes = {}
	local function node(path)
		if nodes[path] then return nodes[path] end
		local n = { __path = path, __kids = {} }
		n.Name = string.match(path, "([^/]+)$") or path
		nodes[path] = n
		local parentPath = string.match(path, "^(.*)/[^/]+$")
		if parentPath then
			local p = node(parentPath)
			n.Parent = p
			p.__kids[n.Name] = n
		end
		function n:FindFirstChild(child) return self.__kids[child] end
		function n:WaitForChild(child) return assert(self.__kids[child], "WaitForChild " .. child) end
		function n:GetChildren() local l = {} for _, k in self.__kids do table.insert(l, k) end return l end
		function n:IsA(class) return class == "ModuleScript" or class == "Instance" end
		function n:GetAttribute() return nil end
		function n:GetFullName() return self.__path end
		setmetatable(n, { __index = function(self, k) return rawget(self, "__kids")[k] end })
		return n
	end
	for path in SOURCES do node((string.gsub(path, "%.luau$", ""))) end
	local cache = {}
	local function req(n)
		local path = n.__path
		if cache[path] ~= nil then return cache[path] end
		local src = assert(SOURCES[path .. ".luau"], "source absente : " .. path)
		if edit then src = edit(path, src) end
		local fn = assert(loadstring(src, "=" .. path))
		local env = setmetatable({ script = n, game = fakeGame }, { __index = getfenv(0) })
		env.require = req
		setfenv(fn, env)
		cache[path] = fn()
		return cache[path]
	end
	return req(node("shared").PlaceRay)
end

-- Faux monde : le toit (normale vers le haut, trop haut), un mur (normale horizontale), le sol bon (y = 0).
local plot = { name = "plot" }
local function part(name, inPlot) return { Name = name, IsDescendantOf = function(_, p) return inPlot and p == plot end } end
local roof, wall, floor, outside = part("Roof", true), part("Wall", true), part("Floor", true), part("Tree", false)
-- Rayon vers le bas à travers la liste d'exclusion : renvoie le premier élément non exclu de `stack` (du haut vers le bas).
local function fakeWorkspace(stack, calls)
	return { Raycast = function(_, _, _, params)
		calls.n += 1
		for _, hit in stack do
			if not table.find(params.FilterDescendantsInstances, hit.Instance) then return hit end
		end
		return nil
	end }
end
local function hit(inst, y, ny) return { Instance = inst, Position = Vector3.new(0, y, 0), Normal = Vector3.new(0, ny, 0) } end
local isFloor = function(p, n) return n.Y >= 0.9 and math.abs(p.Y) < 1 end
RaycastParams = { new = function() return { FilterDescendantsInstances = {} } end }
Vector3 = { new = function(x, y, z) return { X = x, Y = y, Z = z } end }
local function run(PlaceRay, stack)
	local calls = { n = 0 }
	local params = RaycastParams.new()
	local r = PlaceRay.Cast(fakeWorkspace(stack, calls), nil, nil, params, plot, isFloor)
	return r, calls.n, params
end

local DEV_ON = world(DEV_GAME, nil)
local PROD_OFF = world(0, nil)
local PROD_ON = world(0, function(path, src)
	if path == "shared/Config/Features" then return (string.gsub(src, "PlaceRayIgnoreShell = false", "PlaceRayIgnoreShell = true")) end
	return src
end)
local DEV_OFF = world(DEV_GAME, function(path, src)
	if path == "shared/Config/Features" then return (string.gsub(src, "PlaceRayIgnoreShellDev = true", "PlaceRayIgnoreShellDev = false")) end
	return src
end)
check(DEV_ON.On() == true and PROD_OFF.On() == false and PROD_ON.On() == true and DEV_OFF.On() == false, "interrupteur : DEV oui, PROD non, PROD allumé oui, DEV coupé non")

-- Toit puis sol : le rayon traverse le toit.
local r, n = run(DEV_ON, { hit(roof, 20, 1), hit(floor, 0, 1) })
check(r ~= nil and r.Instance == floor and n == 2, "toit traversé, sol trouvé (2 rayons)")
-- Mur puis toit puis sol.
r, n = run(DEV_ON, { hit(wall, 10, 0), hit(roof, 20, 1), hit(floor, 0, 1) })
check(r ~= nil and r.Instance == floor and n == 3, "mur et toit traversés, sol trouvé")
-- Étage : un sol valide en haut (y = 0 pour isFloor) est gardé, sans aller plus bas.
r, n = run(DEV_ON, { hit(floor, 0, 1), hit(roof, -20, 1) })
check(r ~= nil and r.Instance == floor and n == 1, "sol valide touché d'abord : un seul rayon")
-- Hors parcelle : jamais écarté.
r, n = run(DEV_ON, { hit(outside, 20, 1), hit(floor, 0, 1) })
check(r ~= nil and r.Instance == outside and n == 1, "objet hors parcelle : gardé tel quel")
-- Rien derrière : nil.
r = run(DEV_ON, { hit(roof, 20, 1) })
check(r == nil, "toit seul : aucun point (nil)")
-- Interrupteur coupé : comme avant, le toit est rendu.
for label, W in { ["PROD"] = PROD_OFF, ["DEV coupé"] = DEV_OFF } do
	r, n = run(W, { hit(roof, 20, 1), hit(floor, 0, 1) })
	check(r ~= nil and r.Instance == roof and n == 1, label .. " : un seul rayon, toit rendu comme avant")
end
r, n = run(PROD_ON, { hit(roof, 20, 1), hit(floor, 0, 1) })
check(r ~= nil and r.Instance == floor, "PROD allumé : toit traversé")
-- Garde-fou : beaucoup de couches ne bouclent pas.
local many = {}
for i = 1, 30 do table.insert(many, hit(part("L" .. i, true), 20 + i, 1)) end
r, n = run(DEV_ON, many)
check(n <= 13, "au plus 13 rayons")

print(`banc l755p4 : {checks} vérification(s), {fails} échec(s)`)
