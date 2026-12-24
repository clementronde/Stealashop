-- Banc sortietapis, la scène (voir run.sh) : un tapis du jeu devant sa boutique, un joueur, le serveur et son client reliés à
-- `lat` s de latence dans chaque sens. Repère des mesures : celui du UsePoint (x à droite du coureur, −z devant), sol en y = 0.
checks, fails = 0, 0
function check(ok, what)
	checks += 1
	if not ok then
		fails += 1
		print("ÉCHEC : " .. what)
		if MUTANT then -- un seul échec suffit
			print(`{checks} vérification(s), {fails} échec(s)`)
			error("mutant rouge")
		end
	elseif VERBOSE then
		print("ok : " .. what)
	end
end
local vec = Vector3.new
MARCHE = 32 -- studs/s d'un joueur neuf dans le hub (relevé : 16 × HubRealSpeedScale 2)
GAIN = 6 -- crédit d'une seconde

-- Tailles relevées dans la place DEV le 24/12 (UseZone : centre et taille ; solides : boîte des pièces qui bloquent).
TAPIS = {
	Base = { zone = { 0, -1.08, 12.78, 13.11 }, solide = { -3.39, 3.39, -4.64, 3.98 } },
	Void = { zone = { 0.18, -0.75, 15.63, 12.62 }, solide = { -4.2, 4.23, -4.06, 4.06 } },
	Candy = { zone = { 0, -0.5, 12.63, 13.1 }, solide = { -3.32, 3.32, -4.05, 4.55 } },
	Bowling = { zone = { 0, -1.2, 12.75, 13.1 }, solide = { -6.15, 5.65, -7.25, 5.01 } },
	Casino = { zone = { 0, -1.2, 12.75, 13.1 }, solide = { -4.33, 4.33, -7.75, 5.35 } },
	SansZone = { solide = { -3.39, 3.39, -4.64, 3.98 } }, -- pas de UseZone : la boîte du modèle élargie
}

local function bati(W, o)
	local R = CFrame.new(o.x or 0, 0, o.z or 0) * CFrame.Angles(0, math.rad(o.angle or 0), 0)
	local function piece(parent, nom, x0, x1, y0, y1, z0, z1, props)
		local p = W.new("Part", nom, nil, props)
		p.CFrame = R * CFrame.new((x0 + x1) / 2, (y0 + y1) / 2, (z0 + z1) / 2)
		p.Size = vec(x1 - x0, y1 - y0, z1 - z0)
		p.Parent = parent
		return p
	end
	local function boutique(nom, proprio, dx, dz, genre, sansMur, dans) -- `dans` : boutique où poser un tapis de plus
		local plot = dans or W.new("Model", nom, W.workspace)
		if dans == nil then
			plot:SetAttribute("OwnerUserId", proprio)
			W.tag(plot, "PlayerPlot")
		end
		if not sansMur then piece(plot, "Bounds", dx - 7.4, dx + 56.6, 0, 36, dz + 8.9, dz + 88.9, { CanCollide = false }) end
		local t = TAPIS[genre]
		local m = W.new("Model", "Treadmill", nil)
		local s = t.solide
		piece(m, "Frame", dx + s[1], dx + s[2], 0, 0.8, dz + s[3], dz + s[4])
		piece(m, "Console", dx + s[1], dx + s[2], 0.8, 4.5, dz + s[3], dz + s[3] + 0.8)
		local belt = piece(m, "Belt", dx - 2.58, dx + 2.58, 0.84, 0.86, dz - 2.66, dz + 3.66, { CanCollide = false })
		local a = W.new("Attachment", "UsePoint", belt)
		a.CFrame = CFrame.new(0, 0.01, -0.5)
		if t.zone then
			local z = t.zone
			piece(m, "UseZone", dx + z[1] - z[3] / 2, dx + z[1] + z[3] / 2, 0, 8, dz + z[2] - z[4] / 2, dz + z[2] + z[4] / 2, { CanCollide = false })
		end
		W.tag(m, "Treadmill")
		m.Parent = plot
		return m, plot
	end
	W.R, W.piece, W.boutique = R, piece, boutique
	for _, s in o.sol or { { -5000, 5000, -1, 0, -5000, 5000 } } do piece(W.workspace, "Sol", table.unpack(s)) end
	W.tapis, W.plot = boutique("PLOT_Shop_01", 1, 0, 0, o.genre or "Base")
	for _, b in o.voisins or {} do boutique(b.nom or "PLOT_Shop_02", 2, b.x, b.z, "Base", b.sansMur) end
	for _, m in o.murs or {} do piece(W.workspace, "Mur", table.unpack(m)) end
	-- le joueur, arrivé derrière à droite du tapis
	local p = W.new("Player", "Alice", W.players, { UserId = 1, CharacterAdded = signal(), CharacterRemoving = signal() })
	local ch = W.new("Model", "Alice", W.workspace)
	local root = W.new("Part", "HumanoidRootPart", ch, { Size = vec(2, 2, 1), CanCollide = true })
	root.CFrame = R * CFrame.new(12, 3, 2)
	W.hum = W.new("Humanoid", "Humanoid", ch, {
		Health = 100, HipHeight = 2, RigType = Enum.HumanoidRigType.R15, AutoRotate = true, WalkSpeed = o.marche or MARCHE,
		MoveDirection = vec(), StateChanged = signal(), Died = signal(), RootPart = root,
	})
	p.Character = ch
	W.joueur, W.root, W.perso = p, root, ch
	W.players._v.LocalPlayer = p
	W.module(W.config, "DeepFreeze", "shared/Config/DeepFreeze.luau")
	W.module(W.config, "Training", "shared/Config/Training.luau")
	W.module(W.shared, "TrainingZone", "shared/TrainingZone.luau")
	W.module(W.shared, "LiveFeatures", { On = function(n) return o.flags[n] == true end })
end

DEFAUT = { TreadmillMoveExit = true, TreadmillZoneEnter = true, TreadmillLock = true, TreadmillRhythm = true }

function scene(o)
	o = o or {}
	o.flags = o.flags or DEFAUT
	NOW = T0
	local S = { lat = o.lat or 0.05, dt = o.dt or 1 / 60, gains = {}, envois = { TrainTap = 0, TrainLeave = 0 }, trace = {}, detections = 0, pivots = 0, montees = 0, saccade = 0 }
	local A, B = Monde("serveur"), Monde("client")
	S.A, S.B = A, B
	bati(A, o)
	bati(B, o)
	local versB, versA = {}, {}
	local function vers(file, fn) table.insert(file, { NOW + S.lat, fn }) end
	local function livre(file)
		while file[1] and file[1][1] <= NOW + 1e-9 do table.remove(file, 1)[2]() end
	end
	-- serveur → client
	A.attribut = function(ob, k, v)
		if ob == A.joueur then
			if k == "TrainingMachine" and v ~= nil then S.montees += 1 end
			vers(versB, function() B.joueur:SetAttribute(k, v) end)
		end
	end
	A.ecrit = function(ob, k, v)
		if ob == A.hum and (k == "WalkSpeed" or k == "AutoRotate") then
			if ob._s[k] then ob._s[k]:Fire() end
			vers(versB, function() B.hum._v[k] = v end)
		end
	end
	A.pivot = function(c)
		S.pivots += 1
		vers(versB, function() B.root.CFrame = c end)
	end
	-- modules du serveur
	local tap, leave = signal(), signal()
	A.module(A.config, "Formulas", { TreadmillGain = function() return GAIN end, TreadmillShownLevel = function() return 1 end })
	A.module(A.net, "Net", { Server = { TrainTap = tap, TrainLeave = leave, Notify = { Fire = function() end } } })
	A.module(A.config, "Balance", "shared/Config/Balance.luau")
	A.module(A.config, "AntiCheat", "shared/Config/AntiCheat.luau")
	A.module(A.config, "Features", "shared/Config/Features.luau")
	A.module(A.config, "ProductIds", { IsDev = true })
	A.module(A.services, "CarryService", { IsCarrying = function() return false end, ReportAnomaly = function() end })
	A.module(A.services, "DataService", {
		Get = function() return { Upgrades = { Treadmill = 0 } } end,
		IsLoaded = function() return true end,
		OnProfileReleasing = function() end,
	})
	A.module(A.services, "StatsService", {
		SetSpeedModifier = function(_, _, v) A.hum.WalkSpeed = if v == 0 then 0 else o.marche or MARCHE end,
		AddSpeed = function(_, n)
			table.insert(S.gains, { NOW, n })
			return n
		end,
	})
	local triche = A.require(A.module(A.services, "AntiCheatService", "server/Services/AntiCheatService.luau"))
	S.service = A.require(A.module(A.services, "TrainingService", "server/Services/TrainingService.luau"))
	triche.OnDetection(function(_, d) S.detections += 1 S.detection = d.Detail end)
	triche.Init()
	S.service.Init()
	-- client → serveur
	local function remote(nom, sig)
		return { Fire = function()
			S.envois[nom] += 1
			vers(versA, function()
				if nom == "TrainLeave" then S.recuA = NOW end
				sig:Fire(A.joueur)
			end)
		end }
	end
	S.net = { Client = { TrainTap = remote("TrainTap", tap), TrainLeave = remote("TrainLeave", leave) } }
	B.module(B.net, "Net", S.net)
	local controllers = B.new("Folder", "Controllers", B.game)
	S.course = false -- TreadmillRun joué chez le client
	B.module(controllers, "AnimationController", {
		PlayPlayer = function(n) if n == "TreadmillRun" then S.course = true end return nil end,
		StopPlayer = function(n) if n == "TreadmillRun" then S.course = false end end,
	})
	S.controle = B.require(B.module(controllers, "TrainingController", "client/Controllers/TrainingController.luau"))
	S.controle.Start()

	-- Le corps chez le client : marche à WalkSpeed vers MoveDirection, bute sur ce qui dépasse 1,3 stud, monte le reste, tombe,
	-- saute ; il ignore la vitesse écrite par le script (le Humanoid de Roblox tire vers sa marche).
	local vy, saut = 0, false
	local version, solides = nil, nil
	local function corps(dt)
		local hum, root = B.hum, B.root
		if version ~= B.version then
			version, solides = B.version, B.pieces({ FilterDescendantsInstances = { B.perso } })
		end
		local p = root.Position
		local taille, pris = vec(1.8, 3.4, 1.8), {}
		for _, s in solides do
			if B.touche(CFrame.new(p), taille, s.CFrame, s.Size) then pris[s] = true end
		end
		local function bute(at)
			for _, s in solides do
				if not pris[s] and B.touche(CFrame.new(at), taille, s.CFrame, s.Size) then return true end
			end
			return false
		end
		local v = hum.MoveDirection * hum.WalkSpeed
		local n = math.max(1, math.ceil(v.Magnitude * dt / 0.5))
		for _ = 1, n do
			local px = vec(p.X + v.X * dt / n, p.Y, p.Z)
			if not bute(px) then p = px end
			local pz = vec(p.X, p.Y, p.Z + v.Z * dt / n)
			if not bute(pz) then p = pz end
		end
		local sol = -math.huge
		for _, s in solides do
			local l, h = s.CFrame:PointToObjectSpace(vec(p.X, s.Position.Y, p.Z)), s.Position.Y + s.Size.Y / 2
			if math.abs(l.X) <= s.Size.X / 2 and math.abs(l.Z) <= s.Size.Z / 2 and h <= p.Y - 3 + 1.31 and h > sol then sol = h end
		end
		if saut and p.Y - 3 <= sol + 0.1 then
			vy = 50
			hum.StateChanged:Fire(Enum.HumanoidStateType.Running, Enum.HumanoidStateType.Jumping)
		end
		saut = false
		if vy > 0 or p.Y - 3 > sol + 0.05 then
			vy -= 196.2 * dt
			local y = p.Y + vy * dt
			if y - 3 <= sol then y, vy = sol + 3, 0 end
			p = vec(p.X, y, p.Z)
		else
			p, vy = vec(p.X, sol + 3, p.Z), 0
		end
		root.AssemblyLinearVelocity = (p - root.Position) / dt
		local rot = root.CFrame.Rotation
		if hum.AutoRotate and v.Magnitude > 0.1 then rot = CFrame.lookAt(vec(), v).Rotation end
		root.CFrame = CFrame.new(p) * rot
	end

	-- API du joueur ------------------------------------------------------------------------------------------------------------
	function S.t() return NOW - T0 end
	function S.pos() return B.R:PointToObjectSpace(B.root.Position) end -- repère du tapis
	function S.pousse(dx, dz) B.hum.MoveDirection = B.R:VectorToWorldSpace(vec(dx, 0, dz)) end
	function S.lache() B.hum.MoveDirection = vec() end
	function S.saute() saut = true end
	function S.session() return A.joueur:GetAttribute("TrainingMachine") == "Treadmill" end
	function S.total()
		local n = 0
		for _, g in S.gains do n += g[2] end
		return n
	end
	function S.erreur()
		for _, W in { A, B } do
			for _, l in W.journal do
				if string.sub(l, 1, 4) == "WARN" then return l end
			end
		end
		return nil
	end
	function S.image()
		NOW += S.dt
		livre(versA)
		A.heartbeat:Fire(S.dt)
		livre(versB)
		local avant = B.root.Position
		corps(S.dt)
		B.heartbeat:Fire(S.dt)
		local c, v = B.root.CFrame, B.root.AssemblyLinearVelocity
		local d = c.Position - avant
		S.pas = vec(d.X, 0, d.Z).Magnitude
		vers(versA, function()
			if S.fige then return end
			A.root.CFrame = c
			A.root.AssemblyLinearVelocity = v
		end)
		if S.apres then S.apres() end
	end
	-- `secondes` d'images ; s'arrête quand `fin()` est vrai. Rend le temps passé.
	function S.joue(secondes, fin)
		local debut = NOW
		while NOW - debut < secondes - 1e-6 do
			S.image()
			if fin and fin() then break end
		end
		return NOW - debut
	end
	-- Il marche vers le tapis (par un de ses côtés) et y monte, puis lâche tout, ou pousse toujours.
	function S.monte(tient)
		S.joue(6, function()
			local p = S.pos()
			local x, z = -p.X, 0.5 - p.Z
			if math.abs(z) > 2 then
				x = (if p.X < 0 then -10 else 10) - p.X
				if math.abs(p.X) < 9 then z = 0 end
			end
			local n = math.sqrt(x * x + z * z)
			if not S.course then S.pousse(x / n, z / n) end
			return S.course
		end)
		if not tient then S.lache() end
		return S.course
	end
	return S
end

-- Hors de toute zone qui fait monter, en littéraux : la UseZone du genre et le cercle de 6 studs autour du milieu de la bande.
function horsZone(p, genre)
	local z = TAPIS[genre or "Base"].zone
	local x0, x1, z0, z1
	if z then x0, x1, z0, z1 = z[1] - z[3] / 2, z[1] + z[3] / 2, z[2] - z[4] / 2, z[2] + z[4] / 2 else x0, x1, z0, z1 = -4.39, 4.39, -5.64, 4.98 end
	local hors = math.max(x0 - p.X, p.X - x1, z0 - p.Z, p.Z - z1)
	return hors >= 0.95 and math.sqrt(p.X ^ 2 + (p.Z - 0.5) ^ 2) >= 6.95, hors
end
