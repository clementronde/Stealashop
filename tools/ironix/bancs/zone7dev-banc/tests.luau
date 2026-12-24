-- Scénarios du banc zone7dev (voir run.sh). SOURCES et PRIORITES sont posés par run.sh.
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
local function same(got, want, what)
	check(got == want, `{what} : attendu {want}, obtenu {got}`)
end
local function ctor() return setmetatable({}, { __index = function() return function() return {} end end }) end
Color3, Vector2, UDim, UDim2, NumberRange, ColorSequence, NumberSequence = ctor(), ctor(), ctor(), ctor(), ctor(), ctor(), ctor()
Enum = setmetatable({}, { __index = function(_, k) return setmetatable({}, { __index = function(_, v) return k .. "." .. v end }) end })
TweenInfo = { new = function(time) return { Time = time } end }
local V = {}
V.__index = function(self, k) if k == "Magnitude" then return math.sqrt(self.X ^ 2 + self.Y ^ 2 + self.Z ^ 2) end return nil end
V.__add = function(a, b) return Vector3.new(a.X + b.X, a.Y + b.Y, a.Z + b.Z) end
V.__sub = function(a, b) return Vector3.new(a.X - b.X, a.Y - b.Y, a.Z - b.Z) end
Vector3 = setmetatable({ new = function(x, y, z) return setmetatable({ X = x or 0, Y = y or 0, Z = z or 0 }, V) end }, { __index = function() return V end })
-- CFrame sans rotation : un point (les pièces de la rue ne sont pas tournées, relevé du 23/12).
CFrame = setmetatable({ new = function(x, y, z) local p = Vector3.new(x, y, z) return { Position = p } end }, { __index = function() return function() return {} end end })

local DEV_GAME = 10774974820
local CLASSES = { Part = { "BasePart", "PVInstance" }, MeshPart = { "BasePart", "PVInstance" }, Model = { "PVInstance" }, PointLight = { "Light" } }

-- Faux moteur : arbre d'instances, attributs, tags, signaux de tags, copies.
local function engine()
	local E = { tags = {}, added = {}, removed = {}, roots = {}, warned = {}, printed = {}, calls = 0 }
	local I = {}
	local function live(o)
		while o do if E.roots[o] then return true end o = rawget(o, "parent") end
		return false
	end
	local function kids(o) return rawget(o, "kids") end
	function I:GetChildren() return table.clone(kids(self)) end
	function I:GetDescendants()
		local list = {}
		local function walk(o) for _, k in kids(o) do table.insert(list, k); walk(k) end end
		walk(self)
		return list
	end
	function I:FindFirstChild(name, deep)
		for _, k in kids(self) do if k.Name == name then return k end end
		if deep then for _, k in kids(self) do local f = k:FindFirstChild(name, true); if f then return f end end end
		return nil
	end
	function I:FindFirstChildOfClass(class)
		for _, k in kids(self) do if k.ClassName == class then return k end end
		return nil
	end
	function I:IsA(class) return self.ClassName == class or table.find(CLASSES[self.ClassName] or {}, class) ~= nil end
	function I:IsDescendantOf(root)
		local o = rawget(self, "parent")
		while o do if o == root then return true end o = rawget(o, "parent") end
		return false
	end
	function I:GetAttribute(k) return rawget(self, "attrs")[k] end
	function I:SetAttribute(k, v) rawget(self, "attrs")[k] = v end
	function I:GetFullName() local p = rawget(self, "parent") return if p then p:GetFullName() .. "." .. self.Name else self.Name end
	function I:GetPivot() return { Position = self.pivot or rawget(self, "Position") or Vector3.new(0, 0, 0) } end
	function I:Emit(n) self.emitted = (self.emitted or 0) + n end
	local meta = {}
	meta.__index = function(self, k)
		if k == "Parent" then return rawget(self, "parent") end
		if k == "ExtentsSize" then return rawget(self, "Size") end -- pièces droites
		if k == "CFrame" then
			local p = rawget(self, "Position")
			return setmetatable({ Position = p }, { __add = function(a, v) return { Position = a.Position + v } end })
		end
		return I[k]
	end
	meta.__newindex = function(self, k, v)
		if k == "Parent" then
			local old = rawget(self, "parent")
			if old then table.remove(kids(old), table.find(kids(old), self)) end
			rawset(self, "parent", v)
			if v then table.insert(kids(v), self) end
		elseif k == "CFrame" then
			rawset(self, "Position", v.Position)
		else
			rawset(self, k, v)
		end
	end
	function E.new(class, name, parent, props, attrs)
		local o = setmetatable({ ClassName = class, Name = name or class, kids = {}, attrs = attrs or {} }, meta)
		for k, v in props or {} do rawset(o, k, v) end
		if parent then o.Parent = parent end
		return o
	end
	function I:Clone()
		local c = E.new(self.ClassName, self.Name, nil, { Position = self.Position, Size = self.Size, CanCollide = self.CanCollide }, table.clone(rawget(self, "attrs")))
		for _, k in kids(self) do k:Clone().Parent = c end
		return c
	end
	local CS = {}
	function CS:AddTag(o, tag) E.tags[tag] = E.tags[tag] or {}; if not table.find(E.tags[tag], o) then table.insert(E.tags[tag], o); for _, fn in E.added[tag] or {} do fn(o) end end end
	function CS:RemoveTag(o, tag) local l = E.tags[tag]; table.remove(l, table.find(l, o)); for _, fn in E.removed[tag] or {} do fn(o) end end
	function CS:HasTag(o, tag) return table.find(E.tags[tag] or {}, o) ~= nil end
	function CS:GetTagged(tag) E.calls += 1; local list = {}; for _, o in E.tags[tag] or {} do if live(o) then table.insert(list, o) end end return list end
	function CS:GetInstanceAddedSignal(tag) return { Connect = function(_, fn) E.added[tag] = E.added[tag] or {}; table.insert(E.added[tag], fn) end } end
	function CS:GetInstanceRemovedSignal(tag) return { Connect = function(_, fn) E.removed[tag] = E.removed[tag] or {}; table.insert(E.removed[tag], fn) end } end
	E.CS = CS
	E.workspace, E.storage = E.new("Workspace", "Workspace"), E.new("ServerStorage", "ServerStorage")
	E.roots[E.workspace], E.roots[E.storage] = true, true
	-- Horloge : task.delay à la main.
	E.now, E.timers = 0, {}
	function E.advance(seconds)
		local goal = E.now + seconds
		while true do
			local best
			for i, t in E.timers do if t.at <= goal + 1e-9 and (best == nil or t.at < E.timers[best].at) then best = i end end
			if best == nil then break end
			local t = table.remove(E.timers, best)
			E.now = math.max(E.now, t.at)
			t.fn()
		end
		E.now = goal
	end
	return E
end

-- Monde : vrais modules dans ce moteur ; `flags` : interrupteurs passés à true ; `off` : Zone7Dev coupé ; `asIs` : le fichier tel
-- quel, sinon les zones 8 à 12 coupées d'abord (elles s'allument au DEV une par une).
local function world(flags, gameId, off, asIs)
	local E = engine()
	local W, nodes, cache = { E = E }, {}, {}
	local function node(path)
		if nodes[path] then return nodes[path] end
		local n = { __path = path, __kids = {} }
		n.Name = string.match(path, "([^/]+)$") or path
		nodes[path] = n
		local parentPath = string.match(path, "^(.*)/[^/]+$")
		if parentPath then local p = node(parentPath); n.Parent = p; p.__kids[n.Name] = n end
		function n:FindFirstChild(c) return self.__kids[c] end
		function n:WaitForChild(c) return assert(self.__kids[c], "WaitForChild " .. c) end
		function n:IsA(c) return c == "ModuleScript" or c == "Instance" end
		function n:GetAttribute() return nil end
		return setmetatable(n, { __index = function(self, k) return rawget(self, "__kids")[k] end })
	end
	for path in SOURCES do node((string.gsub(path, "%.luau$", ""))) end
	local replicated = { Shared = node("shared") }
	function replicated:FindFirstChild(c) return self[c] end
	replicated.WaitForChild = replicated.FindFirstChild
	local services = {
		ReplicatedStorage = replicated, Workspace = E.workspace, ServerStorage = E.storage, CollectionService = E.CS,
		TweenService = { Create = function(_, o, info, goal) return { Play = function() o.tween = { info.Time, goal.Brightness } end } end },
		RunService = { IsStudio = function() return false end, IsServer = function() return true end, IsClient = function() return false end },
	}
	local game = { GameId = gameId, PlaceId = 0, PrivateServerOwnerId = 0 }
	function game:GetService(name) return services[name] or setmetatable({}, { __index = function() return function() return false end end }) end
	function W.req(n)
		local path = n.__path
		if cache[path] ~= nil then return cache[path] end
		local src = assert(SOURCES[path .. ".luau"], "source absente : " .. path)
		if path == "shared/Config/Features" then
			local k
			if off then src, k = string.gsub(src, "\n\tZone7Dev = true,", "\n\tZone7Dev = false,"); assert(k == 1, "Zone7Dev = true introuvable") end
			if not asIs then for zone = 8, 12 do src = string.gsub(src, `\n\tZone{zone}Dev = true,`, `\n\tZone{zone}Dev = false,`) end end
			for _, flag in flags do src, k = string.gsub(src, `\n\t{flag} = false,`, `\n\t{flag} = true,`); assert(k == 1, `{flag} = false introuvable`) end
		end
		local fn = assert(loadstring(src, "=" .. path))
		setfenv(fn, setmetatable({ script = n, game = game, workspace = E.workspace, require = W.req,
			Instance = { new = function(class) return E.new(class) end },
			warn = function(t) table.insert(E.warned, t) end, print = function(t) table.insert(E.printed, t) end,
			task = {
				spawn = function() end, -- boucle de NextZoneService (date du mur) : hors sujet
				defer = function(f) f() end,
				delay = function(s, f) table.insert(E.timers, { at = E.now + s, fn = f }) end,
				wait = function() error("PAS", 0) end, -- un tour de la boucle de DecorLoopController
			} }, { __index = getfenv(0) }))
		cache[path] = fn()
		return cache[path]
	end
	function W.set(path, value) node(path); cache[path] = value end
	function W.mod(path) return W.req(node(path)) end
	return W
end

-- La place du DEV, relevée le 24/12 (x = le long de la rue). `folders` : zones présentes dans _ZonesAVenir ; `old` : celle du 23/12,
-- sans MapEnd en zones 9 et 12, la fin de la zone 9 (Fond, Au_Dela) posée à part.
local GATE = { [7] = 1238.8, [8] = 1503.8, [9] = 1783.8, [10] = 2078.8, [11] = 2390.8, [12] = 2715.8 }
local STORES = {
	[7] = { "NineTailsShrine", "ShogunsArmory" }, [8] = { "PetPalace", "ExoticPets" }, [9] = { "Longhouse", "RuneForge" },
	[10] = { "TombTreasures", "PharaohsBazaar" }, [11] = { "DragonsRoost", "RoyalArmory" }, [12] = { "CoralPalace", "PearlVault" },
}
local MID = { [7] = 1371.3, [8] = 1643.8, [9] = 1931.3, [10] = 2234.8, [11] = 2553.3, [12] = 2885.3 }
local END_X = { [7] = 1503.6, [8] = 1783.6, [9] = 2078.6, [10] = 2390.6, [11] = 2715.6, [12] = 3055.6 }
local FLOOR = { [7] = { 1238.8, 1503.8 }, [8] = { 1503.8, 1783.8 }, [9] = { 1783.8, 2078.8 }, [10] = { 2078.8, 2390.8 }, [11] = { 2390.8, 2715.8 }, [12] = { 2715.8, 3055.8 } }
-- Pièces pleines de part et d'autre du passage 11 vers 12 : { nom, x, z, longueur, largeur } (bords de rue, tours du château, lampes).
local SIDES = {
	[11] = { { "bords_fin", 2644.25, 66.3, 107.1, 3.4 }, { "chateau_tour", 2697.8, 77.5, 29, 29 } },
	[12] = { { "bords_debut", 2781.6, 66.3, 131.6, 3.4 }, { "lampe", 2759.8, 59, 1.4, 1.4 }, { "bords_fin", 2989, 66.3, 133.6, 3.4 } },
}
local function part(E, name, parent, x, y, z, sx, sy, sz, solid, attrs)
	return E.new("Part", name, parent, { Position = Vector3.new(x, y, z), Size = Vector3.new(sx, sy, sz), CanCollide = solid }, attrs)
end
local function dragon(E, parent, name)
	local m = E.new("Model", name, parent, { pivot = Vector3.new(2553.9, 56.7, 81) })
	local c = E.new("AnimationController", "AnimationController", m)
	local animator = E.new("Animator", "Animator", c)
	E.new("Animation", "Boucle", E.new("Folder", "Animations", m), { AnimationId = "rbxassetid://81067636699474" })
	local mouth = E.new("Attachment", "Bouche", E.new("MeshPart", "Tete", m))
	E.new("ParticleEmitter", "Eclair", mouth, { Enabled = false }, { Delai = 0, EmitCount = 5 })
	E.new("ParticleEmitter", "Coeur", mouth, { Enabled = false }, { Delai = 0, Duree = 0.78 })
	E.new("ParticleEmitter", "Rate", mouth, { Enabled = false }, { Delai = 1.7, EmitCount = 5 })
	E.new("ParticleEmitter", "Ambiance", mouth, { Enabled = true })
	E.new("PointLight", "Lueur", mouth, { Enabled = false, Brightness = 0 }, { Duree = 0.95, Eclat = 1.6 })
	return m, animator
end
local function place(W, folders, old)
	local E = W.E
	local map = E.new("Folder", "Map", E.workspace)
	local z6 = E.new("Folder", "Zone_6", map)
	part(E, "Collision_Fin", E.new("Folder", "Fond", z6), 1217.64, 36.18, 0, 42.4, 72, 404.6, true)
	part(E, "NextZoneWall", E.new("Folder", "Retouches", z6), 1196.2, 52.08, -0.3, 0.44, 106.2, 317.93, true)
	local limits = E.new("Folder", "Bounds_Invisible", map)
	local b6 = E.new("Folder", "Zone_6", limits)
	part(E, "Bnd_Zone_6_N", b6, 1115, 55.7, 165.9, 259.6, 151, 6, true)
	part(E, "Bnd_Zone_6_S", b6, 1115, 55.7, -165.9, 259.6, 151, 6, true)
	part(E, "Bnd_Fin", b6, 1241.83, 55.68, 0, 6, 151, 337.8, true)
	for _, name in { "STORE_Z6_Sparte", "STORE_Z6_Olympus" } do E.CS:AddTag(E.new("Model", name, z6, nil, { Zone = 6 }), "NPCStore") end
	E.CS:AddTag(part(E, "FortuneVaultSpawn_Repere", z6, 1115, 0.3, 0, 4, 0.2, 4, false, { Zone = 6 }), "FortuneVaultSpawn")
	local hold = E.new("Folder", "_ZonesAVenir", E.storage)
	local previews = E.new("Folder", "_PREVIEW_ZONES", E.workspace)
	for _, n in folders do
		local z = E.new("Folder", `Zone_{n}`, hold)
		local bare = old and (n == 9 or n == 12)
		part(E, "Sable", E.new("Folder", "Sol", z), (FLOOR[n][1] + FLOOR[n][2]) / 2, -0.35, 0, FLOOR[n][2] - FLOOR[n][1], 0.6, 128.8, true)
		for _, b in SIDES[n] or {} do
			for _, sign in { -1, 1 } do part(E, b[1], z, b[2], 20, sign * b[3], b[4], 40, b[5], true) end
		end
		if not bare then
			local fin = E.new("Folder", `MapEnd_Z{n}`, z, nil, { TagsAPoser = "MapEnd", Zone = n })
			part(E, "NextZoneWall", fin, END_X[n], 52.08, -0.3, 0.44, 106.2, 317.93, true)
			part(E, "Collision_Fin", fin, END_X[n] + 1.2, 20.05, 0, 2, 40, 129, true)
		end
		for i, id in STORES[n] do
			local store = E.new("Model", `STORE_Z{n}_{id}`, z, nil, { TagsAPoser = "NPCStore", Zone = n })
			part(E, "Window", store, MID[n], 11, if i == 1 then -64.27 else 64.27, 46.18, 20.4, 0.54, true)
		end
		local gate = E.new("Model", `ZoneGate_{n}`, z, nil, { TagsAPoser = "ZoneGate", Zone = n })
		part(E, "SignPart", gate, GATE[n], 31.5, 0, 3, 9, 129, false)
		part(E, "TruckSpawn_Repere", z, MID[n], 0.3, 0, 13, 0.2, 34, false, { TagsAPoser = "TruckSpawn", Zone = n })
		if n == 9 then -- sa fin déborde dans la zone 10 : dans MapEnd_Z9, ou à part le 23/12 (il reste un dossier Fond vide)
			local fond = E.new("Folder", "Fond", z)
			if bare then part(E, "Collision_Fin", fond, 2079.3, 20, 0, 1, 40, 129, true) end
			part(E, "Z9R__001_0", if bare then E.new("Folder", "Au_Dela", z) else z:FindFirstChild("MapEnd_Z9"), 2176.9, 65, 0, 182.8, 134, 280, false)
		end
		if n >= 7 then part(E, "FortuneVaultSpawn_Repere", z, MID[n], 0.3, 0, 4, 0.2, 4, false, { TagsAPoser = "FortuneVaultSpawn", Zone = n }) end
		if not bare then
			part(E, `NightPatrol_Z{n}_A`, z, MID[n] - 66, 0.2, 0, 3, 0.1, 3, false, { TagsAPoser = "NightPatrol", Zone = n })
			part(E, `NightPatrol_Z{n}_B`, z, MID[n] + 66, 0.2, 0, 3, 0.1, 3, false, { TagsAPoser = "NightPatrol", Zone = n })
		end
		local p = E.new("Folder", `Zone_{n}`, previews)
		part(E, "Mur_Facade_Appui", p, MID[n], 0.5, 64, 46, 0.6, 1, true)
		if n == 11 then
			local _, animator = dragon(E, z:FindFirstChild("STORE_Z11_DragonsRoost"), "ENV_Z11_OeufDragon")
			W.animator = animator
			dragon(E, p, "Apercu_ENV_Z11_OeufDragon")
		end
	end
	return map
end
local ALL = { 7, 8, 9, 10, 11, 12 }

-- Un corps posé en (x, 5, z) touche-t-il une pièce solide de la map ?
local function solid(W, x, z)
	for _, o in W.E.workspace:GetDescendants() do
		if o.CanCollide and math.abs(o.Position.X - x) <= o.Size.X / 2 and math.abs(o.Position.Z - z) <= o.Size.Z / 2 and math.abs(o.Position.Y - 5) <= o.Size.Y / 2 then return o end
	end
	return nil
end
local function street(W, from, to, z) -- premier obstacle en marchant tout droit
	for x = from, to, 0.5 do local hit = solid(W, x, z); if hit then return hit, x end end
	return nil
end
local function dump(W)
	local lines = {}
	for _, root in { W.E.workspace, W.E.storage } do for _, o in root:GetDescendants() do table.insert(lines, o:GetFullName()) end end
	return table.concat(lines, "\n")
end
local function count(W, tag, zone)
	local n = 0
	for _, o in W.E.CS:GetTagged(tag) do if o:GetAttribute("Zone") == zone and o:IsDescendantOf(W.E.workspace) then n += 1 end end
	return n
end
-- Démarrage comme Loader : Init de ZoneMapService, puis les Start.
local function start(W)
	local ZoneMap, NextZone = W.mod("server/Services/ZoneMapService"), W.mod("server/Services/NextZoneService")
	ZoneMap.Init(); ZoneMap.Start(); NextZone.Start()
	return ZoneMap
end
local function walls(W) -- murs NEW ZONE vus par le client et le fourgon (Workspace/Map)
	local list = {}
	for _, o in W.E.workspace:FindFirstChild("Map"):GetDescendants() do if o.Name == "NextZoneWall" then table.insert(list, o) end end
	return list
end

-- 1. Éteinte : rien ne bouge -------------------------------------------------------------------------------------------
for _, case in { { "DEV, Zone7Dev coupé", {}, DEV_GAME, true }, { "PROD (le fichier)", {}, 0, false, true }, { "PROD, Zone8 sans la 7", { "Zone8" }, 0, false } } do
	local tag, W = case[1], world(case[2], case[3], case[4], case[5])
	place(W, ALL)
	local before = dump(W)
	start(W)
	same(dump(W), before, tag .. " : la place n'a pas bougé d'un objet")
	same(W.E.workspace:GetAttribute("MapLastZone"), nil, tag .. " : aucun attribut")
	same(W.E.workspace:GetAttribute("OldMapEnd"), nil, tag .. " : aucune place de mur retiré")
	for _, name in { "ZoneGate", "TruckSpawn", "NightPatrol", "MapEnd", "DecorLoop" } do same(#W.E.CS:GetTagged(name), 0, `{tag} : aucun tag {name}`) end
	same(#W.E.CS:GetTagged("NPCStore"), 2, tag .. " : les 2 magasins de la zone 6 seulement")
	local hit, x = street(W, 1190, 1500, 0)
	check(hit and hit.Name == "NextZoneWall" and x == 1196, tag .. " : la rue s'arrête au mur de la zone 6 (x 1196)")
	same(#W.E.warned, 0, tag .. " : aucun avertissement")
end

-- 2. Zone 7 seule ----------------------------------------------------------------------------------
do
	local W = world({}, DEV_GAME, false)
	local map = place(W, ALL)
	start(W)
	local z7 = map:FindFirstChild("Zone_7")
	check(z7 ~= nil and W.E.storage:FindFirstChild("_ZonesAVenir"):FindFirstChild("Zone_7") == nil, "zone 7 : dans Workspace/Map, plus dans _ZonesAVenir")
	for tag, want in { NPCStore = 2, ZoneGate = 1, TruckSpawn = 1, NightPatrol = 2, MapEnd = 1 } do
		same(count(W, tag, 7), want, "zone 7 : tag " .. tag)
		for zone = 8, 12 do
			local n = 0
			for _, o in W.E.CS:GetTagged(tag) do if o:GetAttribute("Zone") == zone then n += 1 end end
			same(n, 0, `zone {zone} éteinte : aucun tag {tag}`)
		end
	end
	check(W.E.CS:HasTag(z7:FindFirstChild("STORE_Z7_ShogunsArmory"), "NPCStore") and W.E.CS:HasTag(z7:FindFirstChild("STORE_Z7_NineTailsShrine"), "NPCStore"), "les deux magasins japonais sont des magasins PNJ")
	for zone = 8, 12 do check(W.E.storage:FindFirstChild("_ZonesAVenir"):FindFirstChild(`Zone_{zone}`) ~= nil and map:FindFirstChild(`Zone_{zone}`) == nil, `zone {zone} : pas bougé`) end
	-- Passage : toute la largeur de la chaussée et des trottoirs, de la zone 6 au bout de la 7.
	for z = -64, 64, 8 do
		-- z ±64 : la façade des magasins ; vérifié jusqu'avant eux, à la jonction.
		local hit, x = street(W, 1190, if math.abs(z) == 64 then 1330 else 1503, z)
		check(hit == nil, `passage libre à z = {z}{if hit then ` : {hit:GetFullName()} à x {x}` else ""}`)
	end
	local hit, x = street(W, 1190, 1510, 0)
	check(hit and hit:GetFullName() == "Workspace.Map.Zone_7.MapEnd_Z7.NextZoneWall" and x == 1503.5, "la rue finit au mur de la zone 7 (x 1503,6)")
	-- Les côtés restent fermés : on ne sort pas de la map par la jonction.
	for _, z in { -160, -120, -90, -66, 66, 90, 120, 160 } do
		check(solid(W, 1242, z) ~= nil, `côté fermé à x 1242, z {z}`)
		check(solid(W, 1217, z) ~= nil, `côté fermé à x 1217, z {z}`)
	end
	local list = walls(W)
	check(#list == 1 and list[1].Parent.Name == "MapEnd_Z7", "un seul mur NEW ZONE dans la map, celui de la zone 7 (compte à rebours, fourgon)")
	local previews = W.E.workspace:FindFirstChild("_PREVIEW_ZONES")
	check(previews:FindFirstChild("Zone_7") == nil and previews:FindFirstChild("Zone_8") ~= nil, "aperçu de la zone 7 rangé, les autres gardés")
	same(W.E.workspace:GetAttribute("MapLastZone"), 7, "dernière zone posée : 7")
	local old = W.E.workspace:GetAttribute("OldMapEnd")
	check(old ~= nil and old.X == 1196.2, "place du mur de la zone 6 gardée pour le fourgon (x 1196,2)")
	same(#W.E.CS:GetTagged("DecorLoop"), 0, "zone 11 éteinte : le dragon n'est pas lu")
	same(#W.E.warned, 0, "zone 7 : aucun avertissement")
end

-- 2 bis. Côtés de la fin de la zone 6 (L-1031) : reculés jusqu'aux boîtes des nouvelles maisons, si elles ferment tout, de x 1196 à 1239 --
do
	-- `boxes` : { x, z (vers le dehors), longueur, hauteur }, posées des deux côtés.
	local function sides(boxes)
		local W = world({}, DEV_GAME, false)
		local map = place(W, ALL)
		local z6 = map:FindFirstChild("Zone_6")
		for index, b in boxes do
			for _, sign in { -1, 1 } do part(W.E, `Z6R_Col_{index}`, z6, b[1], b[4] / 2, sign * (b[2] + 8), b[3], b[4], 16, true) end
		end
		start(W)
		return W
	end
	local function open(W, z) return street(W, 1197, 1237, z) == nil end
	local old = sides({})
	check(open(old, 64) and not open(old, 66) and not open(old, -66), "ancienne zone 6, sans maisons pleines : côtés à 64,5, sans trou")
	local v3 = sides({ { 1203, 72, 24, 40 }, { 1227, 73.6, 26, 40 } })
	for _, z in { -71, 71 } do check(open(v3, z), `maisons à 72 et 73,6 : plus de mur invisible devant elles, z {z}`) end
	for x = 1197, 1238 do
		for _, z in { -74, 74, -100, 100, -180, 180 } do if solid(v3, x, z) == nil then check(false, `trou à x {x}, z {z}`) end end
	end
	check(solid(v3, 1242, 66) ~= nil and solid(v3, 1242, -66) ~= nil, "la jonction avec la zone 7 garde sa largeur (64,5)")
	for name, boxes in {
		["trou de 4 studs entre deux maisons"] = { { 1203, 72, 20, 40 }, { 1229, 72, 24, 40 } }, ["maisons trop courtes"] = { { 1210, 72, 30, 40 } },
		["muret de 6 studs"] = { { 1217, 72, 60, 6 } }, ["maisons trop loin"] = { { 1217, 95, 60, 40 } }, ["maison en avance sur la rue"] = { { 1217, 50, 60, 40 } },
	} do
		local W = sides(boxes)
		check(solid(W, 1213.5, 66) ~= nil and solid(W, 1213.5, -66) ~= nil and solid(W, 1237, 66) ~= nil, name .. " : côtés gardés à 64,5")
	end
end

-- 3. Zones 7 et 8 : MapEnd_Z7 retiré (L-1015) ------------------------------------------------------------------------------
do
	local W = world({ "Zone8Dev" }, DEV_GAME, false)
	local map = place(W, ALL)
	start(W)
	for tag, want in { NPCStore = 2, ZoneGate = 1, TruckSpawn = 1, NightPatrol = 2, MapEnd = 1 } do same(count(W, tag, 8), want, "zone 8 : tag " .. tag) end
	local tower = W.E.CS:GetTagged("FortuneVaultSpawn")
	check(#tower == 1 and tower[1]:GetAttribute("Zone") == 6, `la Fortune Tower garde son seul point, en zone 6 ({#tower})`)
	local previews = W.E.workspace:FindFirstChild("_PREVIEW_ZONES")
	check(previews:FindFirstChild("Zone_7") == nil and previews:FindFirstChild("Zone_8") == nil and previews:FindFirstChild("Zone_9") ~= nil, "aperçus des zones 7 et 8 rangés, celui de la 9 gardé")
	same(W.E.workspace:GetAttribute("MapLastZone"), 8, "dernière zone posée : 8")
	local hit, x = street(W, 1190, 1790, 0)
	check(hit and hit:GetFullName() == "Workspace.Map.Zone_8.MapEnd_Z8.NextZoneWall" and x == 1783.5, "la rue finit au mur de la zone 8 (x 1783,6)")
	check(map:FindFirstChild("Zone_8") ~= nil and map:FindFirstChild("Zone_9") == nil, "7 et 8 dans la map, pas la 9")
	check(map:FindFirstChild("MapEnd_Z7", true) == nil and W.E.storage:FindFirstChild("MapEnd_Z7", true) ~= nil, "MapEnd_Z7 rangé")
	for z = -60, 60, 15 do check(street(W, 1190, 1783, z) == nil, `7 et 8 : passage libre à z = {z}`) end
	local list = walls(W)
	check(#list == 1 and list[1].Parent.Name == "MapEnd_Z8", "le mur de fin est celui de la zone 8")
	same(#W.E.warned, 0, "7 et 8 : aucun avertissement")
end

-- 3 bis. Le fichier tel quel au DEV : les zones qu'il allume, comptées dans son texte (de 7 à la première éteinte) ----------------
do
	local lit = 6
	while lit < 12 and string.find(SOURCES["shared/Config/Features.luau"], `\n\tZone{lit + 1}Dev = true,`, 1, true) ~= nil do lit += 1 end
	same(lit, 12, "le fichier : zones 7 à 12 ouvertes au DEV (L-1028, 24/12)")
	local W = world({}, DEV_GAME, false, true)
	local map = place(W, ALL)
	start(W)
	same(W.E.workspace:GetAttribute("MapLastZone"), lit, "le fichier : dernière zone posée")
	for zone = 7, 12 do
		same(count(W, "NPCStore", zone), if zone <= lit then 2 else 0, `le fichier : magasins de la zone {zone}`)
		same(map:FindFirstChild(`Zone_{zone}`) ~= nil, zone <= lit, `le fichier : zone {zone} dans la map ou non`)
		if zone < lit then same(map:FindFirstChild(`MapEnd_Z{zone}`, true), nil, `le fichier : pas de fin de rue en zone {zone}`) end
	end
	same(#W.E.CS:GetTagged("FortuneVaultSpawn"), 1, "le fichier : un seul point de Fortune Tower")
	for z = -45, 45, 15 do
		local hit, x = street(W, 1190, 3070, z)
		check(hit and hit:GetFullName() == "Workspace.Map.Zone_12.MapEnd_Z12.NextZoneWall" and x == 3055.5, `le fichier : rue libre jusqu'au mur de la zone 12 à z = {z} (x {x})`)
	end
	check(map:FindFirstChild("Z9R__001_0", true) == nil, "le fichier : le fjord de la zone 9 n'est plus dans la zone 10")
	same(#W.E.workspace:FindFirstChild("_PREVIEW_ZONES"):GetChildren(), 0, "le fichier : tous les aperçus rangés, celui de la zone 12 compris")
end

-- 4. Toutes allumées : fins du milieu rangées, celle de la zone 12 ferme la rue ; dragon marqué. Place du 24/12 --------------------
do
	local W = world({ "Zone8Dev", "Zone9Dev", "Zone10Dev", "Zone11Dev", "Zone12Dev" }, DEV_GAME, false)
	local map = place(W, ALL)
	start(W)
	for tag, want in { NPCStore = 2, ZoneGate = 1, TruckSpawn = 1, NightPatrol = 2, MapEnd = 1 } do same(count(W, tag, 12), want, "zone 12 : tag " .. tag) end
	for zone = 7, 11 do check(map:FindFirstChild(`MapEnd_Z{zone}`, true) == nil and W.E.storage:FindFirstChild(`MapEnd_Z{zone}`, true) ~= nil, `MapEnd_Z{zone} rangé`) end
	for z = -56, 56, 8 do check(street(W, 2640, 3055, z) == nil, `passage de la zone 11 à la zone 12 libre à z = {z}`) end
	for _, z in { -66, 66 } do for _, x in { 2690, 2720, 2840, 2930, 3050 } do check(solid(W, x, z) ~= nil, `côté fermé à x {x}, z {z}`) end end
	for _, z in { -64, 0, 64 } do check(solid(W, 3055.6, z) ~= nil, `zone 12 : fermée au bout à z = {z}`) end
	check(map:FindFirstChild("TempMapEnd", true) == nil, "MapEnd_Z12 livré : aucun mur provisoire")
	same(W.E.workspace:GetAttribute("MapLastZone"), 12, "dernière zone posée : 12")
	local list = walls(W)
	check(#list == 1 and list[1].Parent.Name == "MapEnd_Z12", "un seul mur NEW ZONE dans la map, celui de la zone 12")
	same(#W.E.warned, 0, "tout allumé, place du 24/12 : aucun avertissement")
	same(#W.E.CS:GetTagged("FortuneVaultSpawn"), 1, "tout allumé, place du 24/12 : un seul point de Fortune Tower")
end

-- 4 ter. Même chose dans la place du 23/12, sans MapEnd en zones 9 et 12 : fin de la zone 12 signalée, mur provisoire ------------------
do
	local W = world({ "Zone8Dev", "Zone9Dev", "Zone10Dev", "Zone11Dev", "Zone12Dev" }, DEV_GAME, false)
	local map = place(W, ALL, true)
	start(W)
	for zone = 7, 12 do same(count(W, "NPCStore", zone), 2, `tout allumé : 2 magasins en zone {zone}`) end
	for _, name in { "MapEnd_Z7", "MapEnd_Z8", "MapEnd_Z10", "MapEnd_Z11" } do check(map:FindFirstChild(name, true) == nil, name .. " rangé") end
	check(street(W, 1190, 3053, 0) == nil, "tout allumé : la rue est libre jusqu'à la zone 12")
	check(map:FindFirstChild("Au_Dela", true) == nil, "le fjord de la zone 9, posé à part, n'est plus dans la zone 10")
	-- L-1028 : mur invisible provisoire au bout du sol (x 3055,8), sur ses 128,8 studs de large.
	local temp = map:FindFirstChild("Zone_12"):FindFirstChild("TempMapEnd")
	check(temp ~= nil and temp.Transparency == 1 and temp.CanCollide == true and temp.Anchored == true and math.abs(temp.Position.X - 3054.8) < 0.01, "zone 12 : mur invisible au bout du sol")
	for _, z in { -64, 0, 64 } do check(solid(W, 3055, z) == temp, `zone 12 : fermée à z = {z}`) end
	for zone = 7, 11 do same(map:FindFirstChild(`Zone_{zone}`):FindFirstChild("TempMapEnd"), nil, `pas de mur provisoire en zone {zone}`) end
	same(#W.E.CS:GetTagged("FortuneVaultSpawn"), 1, "tout allumé : un seul point de Fortune Tower")
	check(#W.E.warned == 1 and string.find(W.E.warned[1], "zone 12, la dernière posée, n'a pas de fin de rue", 1, true) ~= nil, "zone 12 sans MapEnd : signalé")
	local decors = W.E.CS:GetTagged("DecorLoop")
	check(#decors == 1 and decors[1].Name == "ENV_Z11_OeufDragon" and decors[1].ModelStreamingMode == "ModelStreamingMode.Atomic", "le dragon seul est marqué, entier au streaming ; pas son aperçu")
end

-- 4 bis. Zone 9 la dernière : mur provisoire ; dès que Clément pose son MapEnd, plus rien de provisoire (L-1028) -----------------------
do
	local W = world({ "Zone8Dev", "Zone9Dev" }, DEV_GAME, false)
	local map = place(W, ALL, true)
	start(W)
	local hit = street(W, 1190, 2100, 0)
	check(hit ~= nil and hit.Name == "TempMapEnd" and hit.Parent.Name == "Zone_9", "zone 9 sans MapEnd : mur provisoire")
	check(map:FindFirstChild("Fond", true) ~= nil and map:FindFirstChild("Au_Dela", true) ~= nil, "zone 9 la dernière : son fond et son fjord restent")
	local C = world({ "Zone8Dev", "Zone9Dev" }, DEV_GAME, false)
	map = place(C, ALL)
	start(C)
	check(map:FindFirstChild("TempMapEnd", true) == nil and #C.E.warned == 0, "MapEnd_Z9 livré : aucun mur provisoire, aucun avertissement")
end

-- 5. Zone allumée mais absente de la place (TEST, LAB) : la rue reste fermée au bon endroit ---------------------------------------
do
	local W = world({}, DEV_GAME, false)
	place(W, {})
	local before = dump(W)
	start(W)
	same(dump(W), before, "zone 7 absente de la place : rien ne bouge, le mur de la zone 6 reste")
	check(#W.E.warned == 1, "zone 7 absente : une ligne")
	local W2 = world({ "Zone8Dev" }, DEV_GAME, false)
	local map = place(W2, { 7 })
	start(W2)
	check(map:FindFirstChild("MapEnd_Z7", true) ~= nil and select(2, street(W2, 1190, 1600, 0)) == 1503.5, "zone 8 allumée mais absente : le mur de la zone 7 reste, pas de trou")
end

-- 6. Tag mal écrit ou hors contrat ; plusieurs tags ; fin de la zone 6 regroupée plus tard par Clément ----------------------------
do
	local W = world({}, DEV_GAME, false)
	place(W, { 7 })
	local z7 = W.E.storage:FindFirstChild("_ZonesAVenir"):FindFirstChild("Zone_7")
	z7:FindFirstChild("TruckSpawn_Repere"):SetAttribute("TagsAPoser", "TruckSpawn, NightPatrol")
	z7:FindFirstChild("Sol"):SetAttribute("TagsAPoser", "NPCStor")
	start(W)
	check(count(W, "NightPatrol", 7) == 3 and count(W, "TruckSpawn", 7) == 1, "deux tags séparés par une virgule : posés tous les deux")
	check(#W.E.CS:GetTagged("NPCStor") == 0 and #W.E.warned == 1 and string.find(W.E.warned[1], "NPCStor", 1, true) ~= nil, "tag hors contrat : pas posé, signalé")
	local G = world({}, DEV_GAME, false)
	local map = place(G, { 7 })
	local fin6 = G.E.new("Folder", "Fin_Zone6", map, nil, { Zone = 6 })
	G.E.CS:AddTag(fin6, "MapEnd")
	for _, name in { "NextZoneWall", "Collision_Fin" } do local p = map:FindFirstChild("Zone_6"):FindFirstChild(name, true); p.Name = name .. "_Z6"; p.Parent = fin6 end
	map:FindFirstChild("Bnd_Fin", true).Name = "Autre"; map:FindFirstChild("Autre", true).Parent = fin6
	start(G)
	check(street(G, 1190, 1503, 0) == nil and #G.E.warned == 0, "fin de la zone 6 taguée MapEnd par Clément : rangée par NextZoneService, sans avertissement")
end

-- 7. Avant tous les autres services ------------------------------------------------------------------------------------------
do
	local mine = PRIORITES.ZoneMapService
	local lowest, who = math.huge, ""
	for name, value in PRIORITES do if name ~= "ZoneMapService" and value < lowest then lowest, who = value, name end end
	check(mine ~= nil and mine < lowest, `ZoneMapService ({mine}) avant {who} ({lowest})`)
end

-- 8. ContractChecker en Edit : la zone 7 encore rangée compte comme posée, les zones éteintes non ---------------------------------
do
	local W = world({}, DEV_GAME, false)
	place(W, ALL)
	local src = SOURCES["server/Services/ContractChecker.luau"]
	local a = assert(string.find(src, "local function waitingTags()", 1, true))
	local _, b = string.find(src, "\n\treturn byTag\nend\n", a, true)
	local notes = {}
	local ZoneMap = W.mod("server/Services/ZoneMapService")
	local fn = assert(loadstring(string.sub(src, a, b) .. "\nreturn waitingTags"))
	setfenv(fn, setmetatable({ ZONE_COUNT = 7, script = { Parent = { FindFirstChild = function() return "module" end } }, require = function() return ZoneMap end, note = function(_, t) table.insert(notes, t) end }, { __index = getfenv(0) }))
	local waiting = fn()()
	check(#waiting.NPCStore == 2 and #waiting.ZoneGate == 1 and #waiting.MapEnd == 1 and #waiting.NightPatrol == 2, "Edit : les objets de la zone 7 rangée sont comptés")
	same(#notes, 1, "Edit : une note, pour la zone 7 seulement")
	start(W)
	same(next(fn()()), nil, "en jeu : la zone est posée, plus rien à compter")
end

-- 9. Décor animé chez le joueur : le petit dragon --------------------------------------------------------------------------------
do
	local W = world({ "Zone8Dev", "Zone9Dev", "Zone10Dev", "Zone11Dev" }, DEV_GAME, false)
	place(W, ALL)
	start(W)
	local E = W.E
	local track = { plays = 0, stops = 0, on = {} }
	function track:Play() self.plays += 1 end
	function track:Stop() self.stops += 1 end
	function track:GetMarkerReachedSignal(name) return { Connect = function(_, fn) self.on[name] = fn; return { Disconnect = function() self.on[name] = nil end } end } end
	W.set("shared/Anim/TrackCache", { Load = function(animator, animation) track.animator, track.id = animator, animation.AnimationId; return track end, Enabled = function() return true end })
	local Decor = W.mod("client/Controllers/DecorLoopController")
	local function at(x) E.workspace.CurrentCamera = { CFrame = { Position = Vector3.new(x, 56.7, 81) } } end
	local function turn() local ok, err = pcall(Decor.Start); assert(not ok and err == "PAS", err) end
	at(2553.9 - 251); turn()
	check(track.plays == 0 and Decor.GetStats().Tracked == 1, "à 251 studs : suivi, immobile")
	at(2553.9 - 249); turn(); turn()
	check(track.plays == 1 and track.Looped == true and track.animator == W.animator and track.id == "rbxassetid://81067636699474", "à 249 studs : Boucle en boucle, une seule fois, par son Animator")
	local mouth = E.workspace:FindFirstChild("ENV_Z11_OeufDragon", true):FindFirstChild("Bouche", true)
	local function fx(name) return mouth:FindFirstChild(name) end
	track.on.Souffle(); E.advance(0)
	check(fx("Eclair").emitted == 5 and fx("Coeur").Enabled == true and fx("Lueur").Enabled == true and fx("Lueur").Brightness == 1.6, "Souffle : éclair 5 particules, flamme et lueur allumées (1,6)")
	check(fx("Lueur").tween[1] == 0.95 and fx("Lueur").tween[2] == 0, "la lueur redescend à 0 en 0,95 s")
	E.advance(0.79)
	check(fx("Coeur").Enabled == false and fx("Rate").emitted == nil, "flamme éteinte après 0,78 s, raté pas encore parti")
	E.advance(0.95)
	check(fx("Rate").emitted == 5 and fx("Lueur").Enabled == false, "raté à 1,7 s, lueur éteinte")
	check(fx("Ambiance").Enabled == true, "un effet sans attribut n'est jamais touché")
	track.on.Souffle(); E.advance(0.1)
	at(2553.9 + 260); turn()
	check(track.stops == 1 and fx("Coeur").Enabled == false and fx("Lueur").Enabled == false and track.on.Souffle == nil, "trop loin en plein souffle : boucle, flamme et lueur coupées")
	E.advance(5)
	check(fx("Rate").emitted == 5, "plus rien ne part après l'arrêt")
end

-- 10. Profil du DEV, zone refermée ensuite : le niveau 26 du tapis est lu 25, jamais réécrit ----------------------------------------
do
	local on, off = world({}, DEV_GAME, false), world({}, DEV_GAME, true)
	same(on.mod("shared/Config/Formulas").TreadmillShownLevel(25), 26, "zone 7 ouverte : tapis 26")
	same(on.mod("shared/Config/Formulas").TreadmillGain(25), 550e6, "zone 7 ouverte : 550 M par seconde")
	same(off.mod("shared/Config/Formulas").TreadmillShownLevel(25), 25, "zone 7 refermée : lu 25")
	same(off.mod("shared/Config/Items").ById.Z7_Katana, nil, "zone 7 refermée : objet hors catalogue")
	same(off.mod("shared/Config/Items").OtherAssets.ITM_Z7_Katana, true, "zone 7 refermée : objet connu, gardé au profil")
end

print(`banc zone7dev : {checks} vérification(s), {fails} échec(s)`)
