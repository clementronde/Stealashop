--!nocheck
-- Banc murnuit (13/12, Cantin : « parfois il est un peu ouvert [...] ça nous re-TP au spawn [...] c'est en local qu'il
-- est ouvert » ; Features.NightWallClientSync / …Dev). Vrais Shared/ClientMotion et ClientMotionController sur un faux
-- monde client : un mur Model sans PrimaryPart (comme Workspace.Map.Entry.NightWall), Model:PivotTo qui déplace les pièces
-- présentes de l'écart avec le pivot local (WorldPivot), streaming (pièce qui arrive à sa place serveur, DescendantAdded),
-- réplication du serveur simulée dans l'ordre de ClientMotion.Start (attributs, MotionAt en dernier, puis pièces et pivot).
-- Passe BANC_PASS (run.sh) :
--   on   NightWallClientSync allumé : chaque pièce du mur finit à sa place serveur, même arrivée en route ;
--   off  coupé : exactement le comportement d'avant (pièce arrivée en route décalée du reste du trajet, PivotTo).
-- Attentes en littéraux : mur baissé pivot Y = -24, levé Y = 0 (montée 24 studs, 3 s QuadOut ; descente 2 s QuadIn),
-- pièces A, B, C, D à +1, +12, +23, +6 studs au-dessus du pivot.
local PASS = BANC_PASS
local ON = PASS == "on"
local checks, fails = 0, 0
local function check(ok, label)
	checks += 1
	if not ok then
		fails += 1
		print("ÉCHEC " .. label)
	elseif VERBOSE then
		print("ok " .. label)
	end
end
local function near(a, b, tol)
	return math.abs(a - b) < (tol or 1e-6)
end

---------------------------------------------------------------- faux Vector3 / CFrame (translation seule : le mur monte droit)
local V3 = {}
V3.__index = V3
function V3.new(x, y, z)
	return setmetatable({ X = x, Y = y, Z = z }, V3)
end
V3.__add = function(a, b)
	return V3.new(a.X + b.X, a.Y + b.Y, a.Z + b.Z)
end
V3.__sub = function(a, b)
	return V3.new(a.X - b.X, a.Y - b.Y, a.Z - b.Z)
end
local CF = {}
CF.__index = CF
local function cf(x, y, z)
	return setmetatable({ Position = V3.new(x, y, z) }, CF)
end
local function cfAt(p)
	return setmetatable({ Position = p }, CF)
end
CF.__mul = function(a, b)
	if getmetatable(b) == CF then
		return cfAt(a.Position + b.Position)
	end
	return a.Position + b
end
CF.__add = function(a, v)
	return cfAt(a.Position + v)
end
CF.__eq = function(a, b)
	return a.Position.X == b.Position.X and a.Position.Y == b.Position.Y and a.Position.Z == b.Position.Z
end
function CF:Lerp(b, t)
	local p, q = self.Position, b.Position
	return cf(p.X + (q.X - p.X) * t, p.Y + (q.Y - p.Y) * t, p.Z + (q.Z - p.Z) * t)
end
function CF:ToObjectSpace(b)
	return cfAt(b.Position - self.Position)
end
function CF:Inverse()
	return cf(-self.Position.X, -self.Position.Y, -self.Position.Z)
end

local function fakeTypeof(v)
	local mt = getmetatable(v)
	if mt == CF then
		return "CFrame"
	elseif mt == V3 then
		return "Vector3"
	end
	return typeof(v)
end

---------------------------------------------------------------- faux signaux et instances
local function Signal()
	local handlers = {}
	local s = {}
	function s:Connect(fn)
		local h = { fn = fn }
		table.insert(handlers, h)
		return {
			Disconnect = function()
				local i = table.find(handlers, h)
				if i then
					table.remove(handlers, i)
				end
			end,
		}
	end
	function s:Fire(...)
		for _, h in table.clone(handlers) do
			h.fn(...)
		end
	end
	return s
end

local Part = {}
Part.__index = Part
function Part:IsA(class)
	return class == "BasePart" or class == "PVInstance" or class == "Instance" or class == "Part"
end
function Part:GetAttribute(k)
	return self.Attrs[k]
end
function Part:SetAttribute(k, v)
	self.Attrs[k] = v
end
local function newPart(name, y)
	return setmetatable({ Name = name, ClassName = "Part", CFrame = cf(5, y, 3), Rest = y, Attrs = {} }, Part)
end

local Model = {}
Model.__index = Model
function Model:IsA(class)
	return class == "Model" or class == "PVInstance" or class == "Instance"
end
function Model:GetAttribute(k)
	return self.Attrs[k]
end
function Model:SetAttribute(k, v)
	self.Attrs[k] = v
	local s = self.AttrSignals[k]
	if s then
		s:Fire()
	end
end
function Model:GetAttributeChangedSignal(k)
	local s = self.AttrSignals[k]
	if s == nil then
		s = Signal()
		self.AttrSignals[k] = s
	end
	return s
end
function Model:GetPivot()
	return self.WorldPivot -- sans PrimaryPart (le mur livré n'en a pas)
end
-- Comme Roblox : les pièces présentes bougent de l'écart entre la pose demandée et le pivot du moment ; le pivot suit.
function Model:PivotTo(target)
	self.PivotCalls += 1
	local delta = target.Position - self.WorldPivot.Position
	for _, part in self.Present do
		part.CFrame = part.CFrame + delta
	end
	self.WorldPivot = target
end
function Model:GetDescendants()
	return table.clone(self.Present)
end

---------------------------------------------------------------- un monde client neuf, contrôleur démarré
local function newWorld(features, isDev)
	local w = { now = 1000, bulkCalls = 0, heartbeat = {} }
	local tagged = {} -- [tag] = { instance }
	local added, removed = {}, {}
	local function sig(map, tag)
		map[tag] = map[tag] or Signal()
		return map[tag]
	end
	local CollectionService = {
		GetTagged = function(_, tag)
			return table.clone(tagged[tag] or {})
		end,
		HasTag = function(_, inst, tag)
			return inst.Tags ~= nil and inst.Tags[tag] == true
		end,
		GetInstanceAddedSignal = function(_, tag)
			return sig(added, tag)
		end,
		GetInstanceRemovedSignal = function(_, tag)
			return sig(removed, tag)
		end,
	}
	function w.addTag(inst, tag)
		inst.Tags[tag] = true
		tagged[tag] = tagged[tag] or {}
		table.insert(tagged[tag], inst)
		sig(added, tag):Fire(inst)
	end
	local Workspace = {
		GetServerTimeNow = function()
			return w.now
		end,
		BulkMoveTo = function(_, parts, frames, _mode)
			w.bulkCalls += 1
			for i, part in parts do
				part.CFrame = frames[i]
			end
		end,
	}
	local RunService = {
		Heartbeat = {
			Connect = function(_, fn)
				table.insert(w.heartbeat, fn)
				return { Disconnect = function() end }
			end,
		},
	}
	local TweenService = {
		GetValue = function(_, a, _style, direction)
			return if direction == "In" then a * a else 1 - (1 - a) * (1 - a)
		end,
	}
	local function module(value)
		return {
			Value = value,
			IsA = function(_, c)
				return c == "ModuleScript"
			end,
		}
	end
	local env
	local motionModule = { IsA = function(_, c)
		return c == "ModuleScript"
	end }
	local config = { Children = { Features = module(features), ProductIds = module({ IsDev = isDev }) } }
	function config:WaitForChild(name)
		return self.Children[name]
	end
	local shared = { Children = { ClientMotion = motionModule, Config = config } }
	function shared:WaitForChild(name)
		return self.Children[name]
	end
	local ReplicatedStorage = { WaitForChild = function(_, name)
		return if name == "Shared" then shared else nil
	end }
	local services = {
		CollectionService = CollectionService,
		Workspace = Workspace,
		RunService = RunService,
		TweenService = TweenService,
		ReplicatedStorage = ReplicatedStorage,
	}
	env = setmetatable({
		game = { GetService = function(_, name)
			return services[name]
		end },
		Enum = {
			EasingStyle = { Quad = "Quad" },
			EasingDirection = { In = "In", Out = "Out" },
			BulkMoveMode = { FireCFrameChanged = "FireCFrameChanged" },
		},
		Vector3 = V3,
		CFrame = { new = cf },
		typeof = fakeTypeof,
		warn = function(...)
			print("warn", ...)
		end,
		require = function(m)
			if m == motionModule then
				local fn = assert(loadstring(CM_SOURCE, "ClientMotion"))
				setfenv(fn, env)
				return fn()
			end
			return m.Value
		end,
	}, { __index = _G })
	local fn = assert(loadstring(CTRL_SOURCE, "ClientMotionController"))
	setfenv(fn, env)
	w.ctrl = fn()
	w.ctrl.Start()
	w.Motion = env.require(motionModule)

	-- Serveur (NightCycleService.registerWall, au démarrage, mur à sa place livrée : pivot Y = -24) : le vrai
	-- ClientMotion.MarkOffsets sur une copie serveur du mur, si NightWallClientSync est allumé pour ce jeu (même condition
	-- que le serveur) ; l'attribut posé arrive chez le client avec la pièce. Base sans MarkOffsets : rien.
	function w.serverMark(m)
		local Motion = w.Motion
		if type(Motion.MarkOffsets) ~= "function" or not Motion.Enabled(features, "NightWallClientSync", isDev) then
			return
		end
		local server = setmetatable({ WorldPivot = cf(27, -24, 0), Present = {}, PivotCalls = 0 }, Model)
		local twins = {}
		for name, p in m.Parts do
			local s = newPart(name, p.Rest)
			s.CFrame = cf(5, -24 + p.Rest, 3)
			table.insert(server.Present, s)
			twins[s] = p
		end
		Motion.MarkOffsets(server)
		for s, p in twins do
			for k, v in s.Attrs do
				p.Attrs[k] = v
			end
		end
	end

	-- Le mur côté client : Model tagué NightWall (posé dans la map), pivot baissé Y = -24, pièces A (+1), B (+12), C (+23).
	function w.newWall(tag, partsSpec)
		local m = setmetatable({
			Name = "NightWall",
			ClassName = "Model",
			Attrs = {},
			AttrSignals = {},
			Tags = {},
			Present = {},
			Parts = {},
			PivotCalls = 0,
			WorldPivot = cf(27, -24, 0),
			DescendantAdded = Signal(),
			DescendantRemoving = Signal(),
		}, Model)
		for _, spec in partsSpec do
			local p = newPart(spec[1], spec[2])
			m.Parts[spec[1]] = p
		end
		if tag then
			w.addTag(m, tag)
		end
		if tag == "NightWall" then
			w.serverMark(m)
		end
		return m
	end
	-- Serveur → client : une pièce chargée (streaming) arrive à sa place serveur : pivot serveur + son écart.
	function w.streamIn(m, name)
		local p = m.Parts[name]
		p.CFrame = cf(5, m.ServerY + p.Rest, 3)
		table.insert(m.Present, p)
		m.DescendantAdded:Fire(p)
	end
	function w.streamOut(m, name)
		local p = m.Parts[name]
		m.DescendantRemoving:Fire(p)
		table.remove(m.Present, table.find(m.Present, p))
	end
	-- Serveur → client : ClientMotion.Start (attributs, MotionAt en dernier, tag la première fois), puis PivotTo du
	-- serveur répliqué : pivot et pièces présentes à l'arrivée. `late` : pièces reçues plus tard (w.replicateParts).
	function w.serverStart(m, fromY, toY, duration, ease, late)
		m.ServerY = toY
		m:SetAttribute("MotionFrom", cf(27, fromY, 0))
		m:SetAttribute("MotionTo", cf(27, toY, 0))
		m:SetAttribute("MotionTime", duration)
		m:SetAttribute("MotionEase", ease)
		m:SetAttribute("MotionAt", w.now)
		if not m.Tags.ClientMotion then
			w.addTag(m, "ClientMotion")
		end
		m.WorldPivot = cf(27, toY, 0)
		if not late then
			w.replicateParts(m)
		end
	end
	function w.replicateParts(m)
		for _, p in m.Present do
			p.CFrame = cf(5, m.ServerY + p.Rest, 3)
		end
	end
	-- Même ClientMotion.Start, mais les changements du serveur appliqués chez le client dans un autre ordre (Roblox ne
	-- garantit pas l'ordre entre les propriétés du modèle et celles de ses 162 pièces) :
	--   "parts"   positions des pièces d'abord, puis attributs et tag ClientMotion (le contrôleur relève le mur), puis pivot ;
	--   "pivot"   pivot d'abord, puis attributs et tag, puis pièces ;
	--   "nopivot" attributs, tag, pièces ; le pivot du client n'est jamais mis à jour (WorldPivot non répliqué).
	function w.serverStartOrdered(m, fromY, toY, duration, ease, order)
		m.ServerY = toY
		if order == "parts" then
			w.replicateParts(m)
		elseif order == "pivot" then
			m.WorldPivot = cf(27, toY, 0)
		end
		m:SetAttribute("MotionFrom", cf(27, fromY, 0))
		m:SetAttribute("MotionTo", cf(27, toY, 0))
		m:SetAttribute("MotionTime", duration)
		m:SetAttribute("MotionEase", ease)
		m:SetAttribute("MotionAt", w.now)
		if not m.Tags.ClientMotion then
			w.addTag(m, "ClientMotion")
		end
		if order == "parts" then
			m.WorldPivot = cf(27, toY, 0)
		else
			w.replicateParts(m)
		end
	end
	function w.step(count)
		for _ = 1, count do
			w.now += 0.1
			for _, fn in w.heartbeat do
				fn(0.1)
			end
		end
	end
	return w
end

local FEATURES = { NightWallClientSync = false, NightWallClientSyncDev = ON }
local PARTS = { { "A", 1 }, { "B", 12 }, { "C", 23 } }
local function y(m, name)
	return m.Parts[name].CFrame.Position.Y
end
local function placeOf(m)
	return `A {y(m, "A")}, B {y(m, "B")}, C {y(m, "C")}`
end

---------------------------------------------------------------- 1. pièces chargées pendant la montée
-- Régression attrapée (symptôme de Cantin) : pièces du mur rechargées (streaming Opportunistic) pendant la montée de 3 s :
-- elles finissent au-dessus de leur place serveur (portail entrouvert chez ce joueur, solide sur le serveur).
do
	local w = newWorld(FEATURES, true)
	local m = w.newWall("NightWall", PARTS)
	m.ServerY = -24
	w.streamIn(m, "A") -- seule A est chargée à la tombée de la nuit
	w.serverStart(m, -24, 0, 3, "QuadOut")
	w.step(6) -- 0,6 s : pose Y = -24 + 24 × 0,36 = -15,36
	w.streamIn(m, "B")
	w.streamIn(m, "C")
	w.step(30)
	if ON then
		check(near(y(m, "A"), 1) and near(y(m, "B"), 12) and near(y(m, "C"), 23), `1a allumé : nuit, chaque pièce à sa place serveur (A 1, B 12, C 23) : {placeOf(m)}`)
		check(w.bulkCalls > 0, "1b allumé : pièces du mur posées en absolu (BulkMoveTo)")
	else
		check(near(y(m, "A"), 1) and near(y(m, "B"), 27.36) and near(y(m, "C"), 38.36), `1a coupé, comme avant : B et C décalées de 15,36 studs vers le haut (A 1, B 27,36, C 38,36) : {placeOf(m)}`)
		check(w.bulkCalls == 0 and m.PivotCalls > 0, "1b coupé : Model:PivotTo, aucun BulkMoveTo")
	end
	-- Aube : descente de 2 s ; D (+6) est chargée à 0,5 s de la descente (pose Y = -24 × 0,0625 = -1,5).
	m.Parts.D = newPart("D", 6)
	w.serverMark(m) -- D existe sur le serveur depuis le début (marquée au démarrage), seulement chargée plus tard
	w.serverStart(m, 0, -24, 2, "QuadIn")
	w.step(5)
	w.streamIn(m, "D")
	w.step(20)
	if ON then
		check(near(y(m, "A"), -23) and near(y(m, "B"), -12) and near(y(m, "C"), -1) and near(y(m, "D"), -18), `1c allumé : jour, mur baissé à sa place (A -23, B -12, C -1, D -18) : {placeOf(m)}, D {y(m, "D")}`)
	else
		-- Le PivotTo du serveur à l'aube remet B à sa place (positions répliquées) ; D, arrivée en route, est décalée.
		check(near(y(m, "B"), -12) and near(y(m, "D"), -40.5), `1c coupé, comme avant : B remise en place par le serveur à l'aube, D décalée de -22,5 (B -12, D -40,5) : B {y(m, "B")}, D {y(m, "D")}`)
	end
	-- Pièce déchargée puis rechargée après un mouvement fini : à sa place serveur dans les deux passes.
	w.streamOut(m, "C")
	w.streamIn(m, "C")
	check(near(y(m, "C"), -1), "1d pièce rechargée hors mouvement : à sa place serveur")
end

---------------------------------------------------------------- 2. joueur téléporté à sa boutique (NightTeleportHome)
-- Régression attrapée : joueur au fond du couloir (aucune pièce du mur chargée) téléporté près du mur à la tombée de la
-- nuit ; tout le mur arrive en route : il flotte (portail ouvert chez lui).
do
	local w = newWorld(FEATURES, true)
	local m = w.newWall("NightWall", PARTS)
	m.ServerY = -24
	w.serverStart(m, -24, 0, 3, "QuadOut")
	w.step(2) -- 0,2 s : pose Y = -24 + 24 × 29/225 = -20,906667
	for _, name in { "A", "B", "C" } do
		w.streamIn(m, name)
	end
	w.step(30)
	if ON then
		check(near(y(m, "A"), 1) and near(y(m, "B"), 12) and near(y(m, "C"), 23), `2a allumé : mur entier à sa place serveur : {placeOf(m)}`)
	else
		check(near(y(m, "A"), 21.906667, 1e-4) and near(y(m, "C"), 43.906667, 1e-4), `2a coupé, comme avant : mur entier 20,9 studs trop haut : {placeOf(m)}`)
	end
end

---------------------------------------------------------------- 3. pièces du serveur reçues après le départ
-- Régression attrapée : pivot reçu avec les attributs, positions des pièces une image plus tard (réplication en deux
-- fois) : décalage à l'arrivée.
do
	local w = newWorld(FEATURES, true)
	local m = w.newWall("NightWall", PARTS)
	m.ServerY = -24
	for _, name in { "A", "B", "C" } do
		w.streamIn(m, name)
	end
	w.serverStart(m, -24, 0, 3, "QuadOut", true)
	w.step(1)
	w.replicateParts(m)
	w.step(30)
	if ON then
		check(near(y(m, "A"), 1) and near(y(m, "B"), 12) and near(y(m, "C"), 23), `3a allumé : à sa place malgré la réplication en deux fois : {placeOf(m)}`)
	else
		check(not near(y(m, "A"), 1), `3a coupé, comme avant : décalé : {placeOf(m)}`)
	end
end

---------------------------------------------------------------- 4. arrêt en route (durée 0)
-- Régression attrapée : mouvement local arrêté par un saut (MotionTime 0) alors que le serveur ne bouge pas (déjà à
-- l'arrivée) : le mur doit être posé à sa place serveur.
do
	local w = newWorld(FEATURES, true)
	local m = w.newWall("NightWall", PARTS)
	m.ServerY = -24
	for _, name in { "A", "B", "C" } do
		w.streamIn(m, name)
	end
	w.serverStart(m, -24, 0, 3, "QuadOut")
	w.step(10)
	w.serverStart(m, 0, 0, 0, "Linear") -- le serveur était déjà à 0 : rien de répliqué pour les pièces
	check(near(y(m, "A"), 1) and near(y(m, "B"), 12) and near(y(m, "C"), 23), `4a arrêt en route : à sa place serveur : {placeOf(m)}`)
	w.step(5)
	check(near(y(m, "C"), 23), "4b plus rien ne bouge ensuite")
end

---------------------------------------------------------------- 5. rideau d'un magasin (pas NightWall) : inchangé
-- Régression attrapée : la synchro étendue aux rideaux ou au fourgon sans décision.
do
	local w = newWorld(FEATURES, true)
	local m = w.newWall(nil, PARTS)
	m.ServerY = 0
	for _, name in { "A", "B", "C" } do
		w.streamIn(m, name)
	end
	m.WorldPivot = cf(27, 0, 0)
	w.serverStart(m, 0, -10, 1, "QuadIn")
	w.step(15)
	check(w.bulkCalls == 0 and m.PivotCalls > 0, "5a rideau : Model:PivotTo comme avant, aucun BulkMoveTo")
	check(near(y(m, "A"), -9) and near(y(m, "C"), 13), `5b rideau : à sa place serveur (A -9, C 13) : {placeOf(m)}`)
end

---------------------------------------------------------------- 6. interrupteurs
-- Régression attrapée : la variante Dev allumée hors du DEV, ou l'interrupteur PROD ignoré.
do
	local w = newWorld({ NightWallClientSync = false, NightWallClientSyncDev = true }, false)
	local m = w.newWall("NightWall", PARTS)
	m.ServerY = -24
	w.streamIn(m, "A")
	w.serverStart(m, -24, 0, 3, "QuadOut")
	w.step(31)
	check(w.bulkCalls == 0, "6a NightWallClientSyncDev hors du DEV : coupé")
	local w2 = newWorld({ NightWallClientSync = true, NightWallClientSyncDev = false }, false)
	local m2 = w2.newWall("NightWall", PARTS)
	m2.ServerY = -24
	w2.streamIn(m2, "A")
	w2.serverStart(m2, -24, 0, 3, "QuadOut")
	w2.step(31)
	check(w2.bulkCalls > 0, "6b NightWallClientSync (PROD) : allumé partout")
end

---------------------------------------------------------------- 7. sources
do
	local function flat(s)
		return (string.gsub(s, "%s+", " "))
	end
	local features = flat(FEATURES_SOURCE)
	check(string.find(features, " NightWallClientSync = true,", 1, true) ~= nil and string.find(features, "NightWallClientSyncDev = true,", 1, true) ~= nil, "7a Config/Features : NightWallClientSync = true (alignement du 17/12 tard), NightWallClientSyncDev = true")
	check(string.find(TAGS_SOURCE, 'Tag = "NightWall"', 1, true) ~= nil, "7b Contract/Tags : NightWall au contrat (nom lu par le contrôleur)")
	-- Le serveur marque le mur au démarrage (registerWall), sous la même condition que w.serverMark de ce banc.
	local ncs = flat(NCS_SOURCE)
	check(
		string.find(ncs, 'Enabled(Features :: any, "NightWallClientSync", isDev)', 1, true) ~= nil
			and string.find(ncs, "WallMotion.MarkOffsets(object)", 1, true) ~= nil,
		"7c NightCycleService.registerWall : ClientMotion.MarkOffsets si NightWallClientSync est allumé pour ce jeu"
	)
end

---------------------------------------------------------------- 8. ordre de réplication et pivot du client (Cantin 16/12)
-- Symptôme (Cantin, Play DEV 16/12 vers 23 h 55) : « la nuit est apparue. Le mur était relevé, c'est-à-dire qu'il était en
-- l'air. Et là, c'est le jour, et le mur, il est posé comme si c'était la nuit ». Mesure : chez le client, pivot du mur
-- à sa place de jour (Y -24) et toutes les pièces 24 studs trop haut. Séquence reproduite (8a) : partie neuve, première
-- tombée de la nuit : ClientMotion.Start pose le tag ClientMotion (le contrôleur relève alors la place de chaque pièce
-- sur le pivot du modèle) et le serveur met le mur à l'arrivée ; chez le client, les positions des pièces (levées)
-- arrivent avant le pivot (encore baissé) : chaque place relevée est fausse de +24, pour toujours (en l'air la nuit,
-- posé le jour). 8b : l'ordre inverse (pivot avant les pièces) donne -24 (mur resté sous terre la nuit, ouvert).
-- 8c : pivot du client jamais mis à jour, pièces rechargées la nuit (NightTeleportHome) : +24 à l'aube.
-- Attendu dans les deux passes (coupé : Model:PivotTo relatif au pivot local, qui suit). 8c : passe allumée seulement
-- (coupé, le pivot local non répliqué décale aussi : hors de ce correctif).
local function night(order, label)
	local w = newWorld(FEATURES, true)
	local m = w.newWall("NightWall", PARTS)
	m.ServerY = -24
	for _, name in { "A", "B", "C" } do
		w.streamIn(m, name) -- chargées de jour, à leur place livrée
	end
	w.serverStartOrdered(m, -24, 0, 3, "QuadOut", order)
	w.step(31)
	check(near(y(m, "A"), 1) and near(y(m, "B"), 12) and near(y(m, "C"), 23), `{label} nuit : mur levé à sa place (A 1, B 12, C 23) : {placeOf(m)}`)
	if order == "nopivot" then
		-- Joueur renvoyé à sa boutique : le mur se décharge, puis se recharge en pleine nuit (pièces levées, pivot baissé).
		for _, name in { "A", "B", "C" } do
			w.streamOut(m, name)
		end
		for _, name in { "A", "B", "C" } do
			w.streamIn(m, name)
		end
	end
	w.serverStartOrdered(m, 0, -24, 2, "QuadIn", order)
	w.step(21)
	check(near(y(m, "A"), -23) and near(y(m, "B"), -12) and near(y(m, "C"), -1), `{label} jour : mur baissé, entrée libre (A -23, B -12, C -1) : {placeOf(m)}`)
	-- Nuit suivante, ordre normal : toujours à sa place.
	w.serverStart(m, -24, 0, 3, "QuadOut")
	w.step(31)
	check(near(y(m, "A"), 1) and near(y(m, "C"), 23), `{label} nuit suivante : à sa place (A 1, C 23) : {placeOf(m)}`)
end
night("parts", "8a pièces avant le pivot (première nuit de la partie)")
night("pivot", "8b pivot avant les pièces")
if ON then
	night("nopivot", "8c pivot du client jamais mis à jour, mur rechargé la nuit")
end

print(`{checks} vérification(s), {fails} échec(s)`)
