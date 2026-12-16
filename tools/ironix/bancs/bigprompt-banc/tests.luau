--!nocheck
-- Banc bigprompt : scénarios (voir run.sh). SOURCES est posé par run.sh.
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
local function near(a, b, eps) return math.abs(a - b) <= (eps or 1e-6) end

-- Faux Vector3 et CFrame (rotation autour de Y seulement) ----------------------------------------------------------
local V3 = {}
local function v(x, y, z) return setmetatable({ X = x, Y = y, Z = z }, V3) end
V3.__index = function(t, k)
	if k == "Magnitude" then return math.sqrt(t.X * t.X + t.Y * t.Y + t.Z * t.Z) end
	return nil
end
V3.__add = function(a, b) return v(a.X + b.X, a.Y + b.Y, a.Z + b.Z) end
V3.__sub = function(a, b) return v(a.X - b.X, a.Y - b.Y, a.Z - b.Z) end
V3.__unm = function(a) return v(-a.X, -a.Y, -a.Z) end
V3.__mul = function(a, b)
	if type(a) == "number" then return v(a * b.X, a * b.Y, a * b.Z) end
	if type(b) == "number" then return v(a.X * b, a.Y * b, a.Z * b) end
	return v(a.X * b.X, a.Y * b.Y, a.Z * b.Z)
end
V3.__div = function(a, b) return v(a.X / b, a.Y / b, a.Z / b) end
V3.__eq = function(a, b) return a.X == b.X and a.Y == b.Y and a.Z == b.Z end
local CF = {}
CF.__index = CF
local function cf(pos, yaw) return setmetatable({ Position = pos, Yaw = yaw or 0 }, CF) end
function CF:PointToObjectSpace(p)
	local d = p - self.Position
	local c, s = math.cos(self.Yaw), math.sin(self.Yaw)
	return v(c * d.X - s * d.Z, d.Y, s * d.X + c * d.Z)
end
function CF:PointToWorldSpace(p)
	local c, s = math.cos(self.Yaw), math.sin(self.Yaw)
	return self.Position + v(c * p.X + s * p.Z, p.Y, -s * p.X + c * p.Z)
end
local function fakeTypeof(x)
	local mt = getmetatable(x)
	if mt == V3 then return "Vector3" end
	if mt == CF then return "CFrame" end
	return typeof(x)
end

local function newSignal()
	local s = { fns = {} }
	function s:Connect(fn)
		table.insert(self.fns, fn)
		local conn = {}
		function conn:Disconnect()
			for i, f in s.fns do
				if f == fn then table.remove(s.fns, i) break end
			end
		end
		return conn
	end
	function s:Fire(...)
		for _, f in table.clone(self.fns) do f(...) end
	end
	return s
end

-- Faux monde ------------------------------------------------------------------------------------------------------
local DEV_GAME = 10774974820 -- GameEnv / ProductIds : jeu DEV
local PROD_GAME = 10774998269

-- Un monde : faux arbre script/require sur les sources de shared, services Players et RunService du client.
local function world(gameId, edit)
	local heartbeat = newSignal()
	local rootPart = { Position = v(0, 3, 0) }
	function rootPart:IsA(c) return c == "BasePart" end
	local character = {}
	function character:FindFirstChild(n) return if n == "HumanoidRootPart" then rootPart else nil end
	local services = {
		Players = { LocalPlayer = { Character = character } },
		RunService = { Heartbeat = heartbeat },
	}
	function services.RunService:IsStudio() return false end
	local fakeGame = { GameId = gameId, PlaceId = 0, PrivateServerOwnerId = 0 }
	function fakeGame:GetService(name)
		return services[name] or setmetatable({}, { __index = function() return function() return false end end })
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
	for path in SOURCES do
		if string.sub(path, 1, 7) == "shared/" then node((string.gsub(path, "%.luau$", ""))) end
	end
	local Instance = {}
	function Instance.new(class)
		assert(class == "Attachment", "Instance.new " .. tostring(class))
		local a = { ClassName = class, Name = class, Position = v(0, 0, 0), Parent = nil, WorldPosition = v(0, 0, 0) }
		function a:Destroy() self.Parent = nil; self.Destroyed = true end
		function a:IsA(c) return c == class end
		return a
	end
	-- 11/12 soir : faux task.defer (BigItemPrompt détruit son point en différé) : file vidée par flush()
	local deferred = {}
	local fakeTask = { defer = function(f, ...) table.insert(deferred, table.pack(f, ...)) end }
	local function flush()
		while #deferred > 0 do
			local job = table.remove(deferred, 1)
			job[1](table.unpack(job, 2, job.n))
		end
	end
	local cache = {}
	local function req(n)
		local path = n.__path
		if cache[path] ~= nil then return cache[path] end
		local src = assert(SOURCES[path .. ".luau"], "source absente : " .. path)
		if edit then src = edit(path, src) end
		-- grosobjets (Cantin 16/12) : ce banc garde la boîte entière de BigItemPrompt (Features.HugeGrabNearFoot coupé dans
		-- chaque monde ; absent d'un arbre d'avant : rien) ; la boîte de prise réduite autour du pied, allumée en DEV, est
		-- vérifiée par grosobjets-banc (trou noir, face et coin, invite, normaux inchangés). Copie d'avant : tests.luau.avant-grosobjets.
		if path == "shared/Config/Features" then
			src = string.gsub(string.gsub(src, "HugeGrabNearFootDev = true,", "HugeGrabNearFootDev = false,"), "HugeGrabNearFoot = true,", "HugeGrabNearFoot = false,")
		end
		local fn = assert(loadstring(src, "=" .. path))
		local env = setmetatable({
			script = n, game = fakeGame, Vector3 = { new = v, zero = v(0, 0, 0) }, typeof = fakeTypeof, Instance = Instance, task = fakeTask,
		}, { __index = getfenv(0) })
		env.require = req
		setfenv(fn, env)
		cache[path] = fn()
		return cache[path]
	end
	local shared = node("shared")
	return {
		Big = req(shared.BigItemPrompt),
		Huge = req(shared.HugeItems),
		Weight = req(shared.Config.Weight),
		ItemWeight = req(shared.ItemWeight),
		Balance = req(shared.Config.Balance),
		Bat = req(shared.Config.Bat),
		PvP = req(shared.Config.PvP),
		Unbox = req(shared.Config.Unbox),
		root = rootPart,
		heartbeat = heartbeat,
		flush = flush,
	}
end

-- Retouche des lignes « Clé = valeur » de Config/Features (chacune doit être trouvée une fois).
local function features(subs)
	return function(path, src)
		if path == "shared/Config/Features" then
			for _, p in subs do
				local out, n = string.gsub(src, p[1], p[2])
				assert(n == 1, p[1] .. " introuvable")
				src = out
			end
		end
		return src
	end
end

-- Faux modèle posé au sol : pivot (0, 0, 0), boîte de côté `side` (cube), tournée de `yaw`.
local function fakeModel(side, yaw)
	local box = { cf = cf(v(0, side / 2, 0), yaw), size = v(side, side, side) }
	local model = {}
	function model:IsA(c) return c == "Model" end
	function model:GetBoundingBox() return box.cf, box.size end
	local part = { CFrame = cf(v(0, side / 2, 0), yaw), Parent = model }
	return model, part, box
end
local function fakePrompt()
	local p = { Destroying = newSignal() }
	function p:Destroy() self.Destroying:Fire() end
	return p
end

-- 1. Interrupteur ---------------------------------------------------------------------------------------------------
local DEV = world(DEV_GAME)
local PROD = world(PROD_GAME)
check(DEV.Big.On() == true, "DEV : BigItemPromptDev allumé")
check(PROD.Big.On() == false, "PROD : BigItemPrompt coupé (règle C2)")
check(world(DEV_GAME, features({ { "BigItemPromptDev = true", "BigItemPromptDev = false" } })).Big.On() == false, "DEV, BigItemPromptDev coupé : coupé")
check(world(PROD_GAME, features({ { "BigItemPrompt = false", "BigItemPrompt = true" } })).Big.On() == true, "PROD, BigItemPrompt allumé : allumé")
check(DEV.Weight.GrabBoxFrom == 8, "seuil d'un gros objet : Weight.GrabBoxFrom = 8 studs")

-- Tailles des vrais paliers (V0 du banc : un modèle de 4 studs de haut à l'échelle ×1).
local BASE = 4
local function sideFor(w, kg) return BASE * w.ItemWeight.ScaleFor(kg) end
local SIZES = {
	{ "Huge (1 250 kg)", 1250 },
	{ "Colossal (3 140 kg)", 3140 },
	{ "Colossal (10 000 kg)", 10000 },
}

-- Endroits de prise : portée de l'invite (client) et portée acceptée par le serveur, valeurs de Config.
local PLACES = {
	{ "objet sorti d'un rayon (magasin PNJ, camion, fourgon, Fortune Tower)", function(w) return w.Balance.Heist.GrabMaxDistance - 0.5 end, function(w) return w.Balance.Heist.GrabMaxDistance end, "store" },
	{ "objet tombé au sol (lâché, pluie d'objets)", function(w) return w.Bat.DroppedGrabMaxDistance - 0.5 end, function(w) return w.Bat.DroppedGrabMaxDistance end, "huge" },
	{ "objet posé au sol de la boutique, vol", function(w) return w.PvP.StealMaxDistance - 0.5 end, function(w) return w.PvP.StealMaxDistance end, "huge" },
	{ "objet posé au sol de la boutique, reprise", function(w) return w.Unbox.PromptDistance end, function(w) return w.Unbox.PromptDistance + w.Unbox.ReachTolerance end, "huge" },
}

-- Le joueur, debout au sol (racine à 3 studs), à `gap` studs de la boîte : face (dir 0, ±1) ou coin (dir ±1, ±1), repère de la boîte.
local function standing(side, yaw, gap, dirX, dirZ)
	local c, s = math.cos(yaw), math.sin(yaw)
	local half = side / 2
	local len = math.sqrt(dirX * dirX + dirZ * dirZ)
	local lx, lz = dirX * half + dirX * gap / len, dirZ * half + dirZ * gap / len
	return v(c * lx + s * lz, 3, -s * lx + c * lz)
end

-- Distance serveur pour un endroit : StoreHeistService.reachRefusal (ReachModel, à l'emplacement = pied) ou
-- HugeItems.GrabDistance (BatService, PvPService, UnboxService).
local function serverReach(w, kind, from, model, box)
	if kind == "store" then
		return w.Big.ReachModel(from, v(0, 0, 0), model)
	end
	return w.Huge.GrabDistance(from, v(0, 0, 0), box.cf, box.size)
end

-- 2. Gros objets, à chaque endroit, DEV (et PROD avec l'interrupteur allumé, sans HugeWeightSize) -------------------
local PROD_ON = world(PROD_GAME, features({ { "BigItemPrompt = false", "BigItemPrompt = true" } }))
check(PROD_ON.Weight.HugeSize == false, "PROD allumé : sans HugeWeightSize (courbe d'avant ×16)")
for _, w in { { "DEV", DEV }, { "PROD + BigItemPrompt", PROD_ON } } do
	local label, W = w[1], w[2]
	for _, size in SIZES do
		local side = sideFor(W, size[2])
		check(side >= W.Weight.GrabBoxFrom, `{label}, {size[1]} : côté {math.floor(side)} studs, gros objet`)
		for _, place in PLACES do
			local prompt, reach = place[2](W), place[3](W)
			for _, pose in { { 0, 0, 1 }, { 0.3, 1, 1 }, { -1, -1, 0 } } do -- face, coin, autre face (boîte tournée)
				local yaw, dx, dz = pose[1], pose[2], pose[3]
				local model, _, box = fakeModel(side, yaw)
				local from = standing(side, yaw, prompt - 1.5, dx, dz)
				local spot = W.Big.Spot(from, box.cf, box.size, v(0, side / 2, 0))
				local where = `{label}, {size[1]}, {place[1]}, angle {yaw}`
				check(spot.Y >= 0 and spot.Y <= 6, `{where} : invite à hauteur atteignable ({math.floor(spot.Y * 10) / 10} studs)`)
				check((spot - from).Magnitude <= prompt, `{where} : invite à portée ({math.floor((spot - from).Magnitude * 10) / 10} ≤ {prompt})`)
				local d = serverReach(W, place[4], from, model, box)
				check(d <= reach, `{where} : serveur d'accord ({math.floor(d * 10) / 10} ≤ {reach})`)
				-- Avant : invite au centre de la pièce (à mi-hauteur), hors de portée.
				check((v(0, side / 2, 0) - from).Magnitude > prompt, `{where} : avant, invite au centre hors de portée (le bug)`)
			end
			-- Trop loin de la boîte : ni invite ni prise.
			local model, _, box = fakeModel(side, 0)
			local far = standing(side, 0, reach + 2, 1, 0)
			check((W.Big.Spot(far, box.cf, box.size, v(0, side / 2, 0)) - far).Magnitude > prompt, `{label}, {size[1]}, {place[1]} : loin, invite hors de portée`)
			check(serverReach(W, place[4], far, model, box) > reach, `{label}, {size[1]}, {place[1]} : loin, prise refusée`)
		end
	end
end

-- 3. Objet normal : rien ne change ----------------------------------------------------------------------------------
for _, w in { { "DEV", DEV }, { "PROD + BigItemPrompt", PROD_ON } } do
	local W = w[2]
	local side = BASE * W.ItemWeight.ScaleFor(10) -- 10 kg, ×1 à ×2
	if side >= W.Weight.GrabBoxFrom then side = 5 end
	local model, _, box = fakeModel(side, 0.4)
	local from = v(3, 3, 2)
	local rest = v(0, side / 2, 0)
	check(W.Big.Spot(from, box.cf, box.size, rest) == rest, `{w[1]}, objet normal ({side} studs) : invite à sa place d'avant`)
	check(near(W.Big.ReachModel(from, v(0, 0, 0), model), (from - v(0, 0, 0)).Magnitude), `{w[1]}, objet normal : distance serveur d'avant (rayon)`)
	check(near(W.Huge.GrabDistance(from, v(0, 0, 0), box.cf, box.size), (from - v(0, 0, 0)).Magnitude), `{w[1]}, objet normal : distance serveur d'avant (sol)`)
end

-- 4. Interrupteur coupé : comme avant ---------------------------------------------------------------------------------
do
	local side = sideFor(PROD, 3140)
	local model, part, box = fakeModel(side, 0)
	local from = standing(side, 0, 3, 1, 0)
	check(PROD.Huge.GrabOn() == false and PROD.Huge.IsLarge(box.size) == false, "PROD coupé : HugeItems.GrabOn et IsLarge faux (sans HugeWeightSize)")
	check(near(PROD.Big.ReachModel(from, v(0, 0, 0), model), from.Magnitude), "PROD coupé : rayon, distance à l'emplacement")
	check(near(PROD.Huge.GrabDistance(from, v(0, 0, 0), box.cf, box.size), from.Magnitude), "PROD coupé : sol, distance au pied")
	check(PROD.Big.Attach(fakePrompt(), model, part) == nil, "PROD coupé : pas d'Attachment, invite sur sa pièce")
	local DEV_OFF = world(DEV_GAME, features({ { "BigItemPromptDev = true", "BigItemPromptDev = false" } }))
	check(DEV_OFF.Huge.GrabOn() == true, "DEV, BigItemPrompt coupé : HugeItems garde la règle de HugeWeightSize (bug 4)")
	check(DEV_OFF.Big.Attach(fakePrompt(), model, part) == nil, "DEV, BigItemPrompt coupé : pas d'Attachment")
	check(near(DEV_OFF.Big.ReachModel(from, v(0, 0, 0), model), from.Magnitude), "DEV, BigItemPrompt coupé : rayon, distance à l'emplacement")
	check(DEV.Huge.GrabOn() == true and PROD_ON.Huge.GrabOn() == true, "allumé : HugeItems.GrabOn vrai (DEV, PROD sans HugeWeightSize)")
end

-- 5. Suivi chez le client (Attach + faux Heartbeat) -------------------------------------------------------------------
do
	local W = DEV
	W.Big.BoxRefresh = 0 -- boîte relue à chaque image dans le banc
	local side = sideFor(W, 3140)
	local model, part, box = fakeModel(side, 0)
	local prompt = fakePrompt()
	local point = W.Big.Attach(prompt, model, part)
	check(point ~= nil and point.Parent == part and point.Name == "BigPromptPoint", "Attach : Attachment BigPromptPoint dans la pièce")
	check(point and point.Position == v(0, 0, 0), "Attach : départ au centre de la pièce (place d'avant)")
	W.root.Position = standing(side, 0, 4, 0, 1)
	W.heartbeat:Fire(1 / 60)
	check(point and near(point.WorldPosition.Y, 3) and near((point.WorldPosition - W.root.Position).Magnitude, 4), "suivi : invite au point de la boîte face au perso, à sa hauteur")
	W.root.Position = standing(side, 0, 2, -1, 0)
	W.heartbeat:Fire(1 / 60)
	check(point and near((point.WorldPosition - W.root.Position).Magnitude, 2), "suivi : le perso tourne autour, l'invite suit")
	-- Objet qui grandit à la sortie du colis : boîte relue.
	box.size = v(2, 2, 2)
	box.cf = cf(v(0, 1, 0), 0)
	W.heartbeat:Fire(1 / 60)
	check(point and point.WorldPosition == part.CFrame:PointToWorldSpace(v(0, 0, 0)), "suivi : objet encore petit (sortie à ×0,2), invite à sa place d'avant")
	box.size = v(side, side, side)
	box.cf = cf(v(0, side / 2, 0), 0)
	W.heartbeat:Fire(1 / 60)
	check(point and near((point.WorldPosition - W.root.Position).Magnitude, 2), "suivi : objet grandi, invite au point de sa boîte")
	-- Place d'avant donnée (pivot, BatController avec HugeSize).
	local prompt2 = fakePrompt()
	local model2, part2 = fakeModel(5, 0)
	local point2 = W.Big.Attach(prompt2, model2, part2, v(0, 0, 0))
	W.heartbeat:Fire(1 / 60)
	check(point2 and point2.WorldPosition == v(0, 0, 0), "suivi : petit objet avec place d'avant (pivot), invite au pivot")
	-- Invite retirée : Attachment retirée, plus suivie.
	prompt:Destroy()
	W.flush()
	check(point and point.Destroyed == true, "retrait : invite détruite, Attachment détruite")
	prompt2:Destroy()
	W.heartbeat:Fire(1 / 60)
	check(#W.heartbeat.fns == 0, "retrait : plus d'invite suivie, boucle Heartbeat arrêtée")
end

-- 6. Branchements -----------------------------------------------------------------------------------------------------
local function has(path, needle, what)
	local src = SOURCES[path]
	check(src ~= nil and string.find(src, needle, 1, true) ~= nil, what)
end
has("client/Controllers/HeistController.luau", "BigItemPrompt.Attach(prompt, item, anchor)", "HeistController : invite de l'objet sorti par BigItemPrompt.Attach")
has("client/Controllers/HeistController.luau", "prompt.Parent = point or anchor", "HeistController : sans Attachment, sur la pièce comme avant")
has("client/Controllers/BatController.luau", "BigItemPrompt.Attach(prompt, model, part, if HUGE_SIZE then model:GetPivot().Position else nil)", "BatController : invite de l'objet tombé par BigItemPrompt.Attach")
has("client/Controllers/UnboxController.luau", "HugeItems.FollowPoint(point, model", "UnboxController : objet posé au sol, HugeItems.FollowPoint (IsLarge suit GrabOn)")
has("server/Services/StoreHeistService.luau", "pcall(big.ReachModel, root.Position, slot.Attachment.WorldPosition, item.Model)", "StoreHeistService.reachRefusal : distance à la boîte de l'objet sorti")
has("server/Services/UnboxService.luau", "HugeItems.GrabOn", "UnboxService.reachesItem : prise à la boîte avec GrabOn")
has("server/Services/BatService.luau", "HugeItems.GrabDistance(from, position, cf, size)", "BatService : GrabDropped à la boîte (HugeItems.GrabDistance)")
has("server/Services/PvPService.luau", "HugeItems.GrabDistance, root.Position, item.Position, item.BoxCFrame, item.BoxSize", "PvPService : vol au sol à la boîte (HugeItems.GrabDistance)")
has("shared/HugeItems.luau", "if not HugeItems.GrabOn() or typeof(size) ~= \"Vector3\" then", "HugeItems.IsLarge suit GrabOn")
has("shared/Config/LiveFeatures.luau", "BigItemPrompt = true,", "LiveFeatures.Hot : BigItemPrompt")
has("shared/Config/LiveFeatures.luau", "BigItemPromptDev = true,", "LiveFeatures.Hot : BigItemPromptDev")

print(`banc bigprompt : {checks} vérification(s), {fails} échec(s)`)
