--!nocheck
-- Banc grosobjets : scénarios (voir run.sh). SOURCES est posé par run.sh. Faux monde repris de bigprompt-banc (11/12).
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

-- Retouche des lignes « Clé = valeur » de Config/Features ; une ligne absente (arbre d'avant) est un échec, pas un arrêt.
local function features(subs)
	return function(path, src)
		if path == "shared/Config/Features" then
			for _, p in subs do
				local out, n = string.gsub(src, p[1], p[2])
				check(n == 1, `Config/Features : « {p[1]} » trouvé une fois`)
				src = out
			end
		end
		return src
	end
end

local function fakeModel(cfBox, size)
	local box = { cf = cfBox, size = size }
	local model = {}
	function model:IsA(c) return c == "Model" end
	function model:GetBoundingBox() return box.cf, box.size end
	local part = { CFrame = cfBox, Parent = model }
	return model, part, box
end
local function fakePrompt()
	local p = { Destroying = newSignal() }
	function p:Destroy() self.Destroying:Fire() end
	return p
end
local function r1(x) return math.floor(x * 10 + 0.5) / 10 end
local function nearOn(w)
	local f = w.Big.NearFootOn
	return type(f) == "function" and f() == true
end

local DEV = world(DEV_GAME)
-- 22/12 : HugeGrabNearFoot vaut true partout depuis l'alignement PROD = DEV (Cantin 17/12, f0cd3ef2) : la PROD du fichier est
-- allumée ; « coupé » remet X et …Dev à false, « Dev seul » remet X à false (DEV allumé, PROD éteinte).
local CUT_X, CUT_DEV = { "HugeGrabNearFoot = true", "HugeGrabNearFoot = false" }, { "HugeGrabNearFootDev = true", "HugeGrabNearFootDev = false" }
local DEV_OFF = world(DEV_GAME, features({ CUT_X, CUT_DEV }))
local PROD = world(PROD_GAME, features({ CUT_X }))
local PROD_ON = world(PROD_GAME)

-- 1. Interrupteur et valeurs ------------------------------------------------------------------------------------------
check(nearOn(DEV) == true, "DEV : HugeGrabNearFootDev allumé")
check(nearOn(PROD) == false, "PROD, HugeGrabNearFoot coupé (…Dev seul allumé) : éteint")
check(nearOn(DEV_OFF) == false, "DEV, les deux coupés : coupé")
check(nearOn(PROD_ON) == true, "PROD (fichier) : HugeGrabNearFoot allumé (Cantin 17/12)")
check(DEV.Weight.GrabBoxMaxSide == 48, "Weight.GrabBoxMaxSide = 48 studs (V0)")
check(DEV.Weight.GrabBoxFrom == 8 and DEV.Bat.DroppedGrabMaxDistance == 8 and DEV.PvP.StealMaxDistance == 8,
	"portées : gros dès 8 studs, prise au sol et vol à 8 studs")
check(math.abs(DEV.ItemWeight.ScaleFor(10000) - 320 / 3) < 1e-9, "10 000 kg : ×106,7 (HugeWeightSize, courbe de la variante A)")
check(DEV.Huge.GrabOn() == true and PROD.Huge.GrabOn() == true, "prise à la boîte allumée en DEV et en PROD (HugeWeightSize, BigItemPrompt)")

-- 2. Le trou noir de Cantin ------------------------------------------------------------------------------------------
-- ITM_Z5_TrouNoir mesuré dans la place DEV le 16/12 (MeshPart et Root invisible de même taille, aucune autre pièce ;
-- sommets du maillage jusque dans les coins de la boîte) : 5,5 × 2,0512776 × 3,4066372 studs à ×1 ; ×160 à 10 000 kg.
-- Tombé au sol devant le magasin sud de la zone 3 (x = 430 ; ZoneGate_3 à x = 328, ZoneGate_4 à 533) ; bord de la
-- zone safe à x = 24 (SafeZone : centre -127,5, largeur 303).
local HOLE = v(5.5, 2.0512776374816895, 3.406637191772461) * 160
local FOOT = v(430, 0, -110)
local holeModel, holePart, holeBox = fakeModel(cf(v(430, HOLE.Y / 2, -110), 0), HOLE)
check(r1(HOLE.X) == 880 and r1(HOLE.Y) == 328.2 and r1(HOLE.Z) == 545.1, `trou noir de 10 000 kg : boîte 880 × 328,2 × 545,1 studs`)
local P_SAFE = v(30, 3, -110) -- 6 studs du bord de la zone safe, 400 du pied
local P_NEAR = v(460, 3, -110) -- 30 studs du pied
local P_CORNER = v(457, 3, -83)
local P_OUT = v(464, 3, -110) -- 34 studs du pied
local function grab(w, from) return w.Huge.GrabDistance(from, FOOT, holeBox.cf, holeBox.size) end

-- Serveur (BatService GrabDropped, PvPService, UnboxService : HugeItems.GrabDistance ; StoreHeistService : ReachModel).
check(grab(DEV, P_SAFE) > 8, `DEV : trou noir de la zone 3 pris depuis le bord de la zone safe : refusé (lu {r1(grab(DEV, P_SAFE))} studs, 8 au plus)`)
check(near(grab(DEV, P_SAFE), 376, 1e-6), `DEV : depuis la zone safe, 376 studs de la boîte de prise (lu {r1(grab(DEV, P_SAFE))})`)
check(DEV.Big.ReachModel(P_SAFE, FOOT, holeModel) > 8, `DEV : même chose à un rayon (ReachModel, lu {r1(DEV.Big.ReachModel(P_SAFE, FOOT, holeModel))})`)
check(near(grab(DEV, P_NEAR), 6, 1e-6), `DEV : à 30 studs du pied, 6 studs de la boîte de prise : pris (lu {r1(grab(DEV, P_NEAR))})`)
check(near(grab(DEV, P_CORNER), math.sqrt(18), 1e-6), `DEV : au coin de la boîte de prise (3, 3) : 4,24 (lu {r1(grab(DEV, P_CORNER))})`)
check(grab(DEV, FOOT + v(0, 3, 0)) == 0, "DEV : debout sur son pied : 0")
check(near(grab(DEV, P_OUT), 10, 1e-6), `DEV : à 34 studs du pied : 10, refusé (lu {r1(grab(DEV, P_OUT))})`)
check(near(grab(PROD_ON, P_SAFE), 376, 1e-6), `PROD allumé : 376 aussi (lu {r1(grab(PROD_ON, P_SAFE))})`)
-- Plus haut que la boîte de prise (sur un toit, 100 studs) au-dessus du pied : 100 - 48 - 0 = 52.
check(near(grab(DEV, FOOT + v(0, 100, 0)), 52, 1e-6), `DEV : 100 studs au-dessus du pied : 52, refusé (lu {r1(grab(DEV, FOOT + v(0, 100, 0)))})`)

-- Client : place de l'invite (BigItemPrompt.Spot) et suivi (Attach, HugeItems.FollowPoint), même mesure que le serveur.
local spotSafe = DEV.Big.Spot(P_SAFE, holeBox.cf, holeBox.size, FOOT)
check((spotSafe - P_SAFE).Magnitude > 7.5, `DEV : invite hors de portée depuis la zone safe (lu {r1((spotSafe - P_SAFE).Magnitude)})`)
local spotNear = DEV.Big.Spot(P_NEAR, holeBox.cf, holeBox.size, FOOT)
check(near((spotNear - P_NEAR).Magnitude, 6, 1e-6) and near(spotNear.Y, 3, 1e-6), "DEV : invite à 6 studs, à hauteur du perso, à 30 studs du pied")
do
	local W = DEV
	W.Big.BoxRefresh = 0
	local prompt = fakePrompt()
	local point = W.Big.Attach(prompt, holeModel, holePart)
	W.root.Position = P_SAFE
	W.heartbeat:Fire(1 / 60)
	check(point ~= nil and (point.WorldPosition - P_SAFE).Magnitude > 7.5, `DEV, Attach : invite hors de portée depuis la zone safe`)
	W.root.Position = P_NEAR
	W.heartbeat:Fire(1 / 60)
	check(point ~= nil and near((point.WorldPosition - P_NEAR).Magnitude, 6, 1e-6), "DEV, Attach : invite à 6 studs près du pied")
	prompt:Destroy()
	W.flush()
	-- HugeItems.FollowPoint (BatController avec HugeSize sans BigItemPrompt, UnboxController).
	local at = { WorldPosition = v(0, 0, 0), Parent = holePart }
	local who = { Position = P_SAFE }
	local conn = W.Huge.FollowPoint(at, holeModel, function() return who end)
	W.heartbeat:Fire(1 / 60)
	check(conn ~= nil and (at.WorldPosition - P_SAFE).Magnitude > 7.5, "DEV, FollowPoint : invite hors de portée depuis la zone safe")
	who.Position = P_NEAR
	W.heartbeat:Fire(1 / 60)
	check(near((at.WorldPosition - P_NEAR).Magnitude, 6, 1e-6), "DEV, FollowPoint : invite à 6 studs près du pied")
	if conn then conn:Disconnect() end
end

-- 3. Objets normaux et moyens : rien ne change (DEV allumé = DEV coupé, valeurs écrites) ----------------------------
local CASES = {
	-- nom, centre de la boîte, taille, joueur, distance attendue (littérale)
	{ "objet normal (cube de 5)", v(0, 2.5, 0), v(5, 5, 5), v(3, 3, 2), math.sqrt(22) },
	{ "cube de 40, face", v(0, 20, 0), v(40, 40, 40), v(25, 3, 0), 5 },
	{ "cube de 40, coin", v(0, 20, 0), v(40, 40, 40), v(21, 3, 21), math.sqrt(2) },
	{ "cube de 48, face", v(0, 24, 0), v(48, 48, 48), v(29, 3, 0), 5 },
	{ "tour 20 × 100 × 20, face", v(0, 50, 0), v(20, 100, 20), v(15, 3, 0), 5 },
}
for _, c in CASES do
	local _, _, box = fakeModel(cf(c[2], 0), c[3])
	local on = DEV.Huge.GrabDistance(c[4], v(0, 0, 0), box.cf, box.size)
	local off = DEV_OFF.Huge.GrabDistance(c[4], v(0, 0, 0), box.cf, box.size)
	check(near(on, c[5], 1e-6) and near(off, c[5], 1e-6), `{c[1]} : {r1(c[5])} allumé comme coupé (lu {r1(on)}, {r1(off)})`)
	local m = fakeModel(cf(c[2], 0), c[3])
	check(near(DEV.Big.ReachModel(c[4], v(0, 0, 0), m), DEV_OFF.Big.ReachModel(c[4], v(0, 0, 0), m), 1e-9), `{c[1]} : rayon, allumé comme coupé`)
end

-- 4. Passe coupée : comme avant (la boîte entière) ------------------------------------------------------------------
check(grab(DEV_OFF, P_SAFE) == 0, `DEV coupé : depuis la zone safe, 0 comme avant (dans la boîte de 880 studs)`)
check(grab(PROD, P_SAFE) == 0, "PROD (éteint) : 0 comme avant")
check(DEV_OFF.Big.Spot(P_SAFE, holeBox.cf, holeBox.size, FOOT) == P_SAFE, "DEV coupé : invite sur le perso, comme avant")
check(near(grab(DEV_OFF, P_OUT), 0, 1e-9), "DEV coupé : à 34 studs du pied, 0 comme avant")
do
	local W = DEV_OFF
	W.Big.BoxRefresh = 0
	local prompt = fakePrompt()
	local point = W.Big.Attach(prompt, holeModel, holePart)
	W.root.Position = P_SAFE
	W.heartbeat:Fire(1 / 60)
	check(point ~= nil and point.WorldPosition == P_SAFE, "DEV coupé, Attach : invite sur le perso, comme avant")
	prompt:Destroy()
	W.flush()
end

-- 5. Branchements : chaque prise mesure par HugeItems.GrabDistance ou BigItemPrompt, sur la boîte du modèle -----------
local function has(path, needle, what)
	local src = SOURCES[path]
	check(src ~= nil and string.find(src, needle, 1, true) ~= nil, what)
end
has("shared/HugeItems.luau", "BigItemPrompt.GrabPoint(point, cf :: CFrame, size :: Vector3, true)", "HugeItems.GrabDistance : boîte de prise réduite (GrabPoint)")
has("shared/HugeItems.luau", "big.GrabPoint(part.Position, box, extent, true)", "HugeItems.FollowPoint : même point que le serveur")
has("server/Services/BatService.luau", "HugeItems.GrabDistance(from, position, cf, size)", "BatService (GrabDropped) : HugeItems.GrabDistance")
has("server/Services/CarryService.luau", "local ok, cf, size = pcall(model.GetBoundingBox, model)", "CarryService.GetDropBox : boîte du modèle au sol")
has("server/Services/PvPService.luau", "HugeItems.GrabDistance, root.Position, item.Position, item.BoxCFrame, item.BoxSize", "PvPService (vol au sol) : HugeItems.GrabDistance")
has("server/Services/UnboxService.luau", "HugeItems.GrabDistance(root.Position, position, cf, size)", "UnboxService (reprise au sol) : HugeItems.GrabDistance")
has("server/Services/StoreHeistService.luau", "pcall(big.ReachModel, root.Position, slot.Attachment.WorldPosition, item.Model)", "StoreHeistService (rayon) : BigItemPrompt.ReachModel")
has("client/Controllers/BatController.luau", "BigItemPrompt.Attach(prompt, model, part,", "BatController : BigItemPrompt.Attach")
has("client/Controllers/BatController.luau", "HugeItems.FollowPoint(point, model, localRoot)", "BatController : HugeItems.FollowPoint")
has("client/Controllers/UnboxController.luau", "HugeItems.FollowPoint(point, model", "UnboxController : HugeItems.FollowPoint")
has("client/Controllers/HeistController.luau", "BigItemPrompt.Attach(prompt, item, anchor)", "HeistController : BigItemPrompt.Attach")

print(`banc grosobjets : {checks} vérification(s), {fails} échec(s)`)
