-- Banc fourgon1412 (Cantin, 14/12) : voir run.sh. Attentes en littéraux (mesures du DEV, seuils posés par le faux arbre).
local checks, fails = 0, 0
local function check(ok, label)
	checks += 1
	if not ok then
		fails += 1
		print("ÉCHEC " .. label)
	end
end
local function load(source, name, env)
	local fn = assert(loadstring(source, name))
	setfenv(fn, setmetatable(env or {}, { __index = _G }))
	return fn()
end
local identity = function(m)
	return m
end
local function near(a, b, tol)
	return type(a) == "number" and math.abs(a - b) <= (tol or 0.01)
end
local function signal()
	return { Connect = function()
		return { Disconnect = function() end }
	end }
end
local function stub()
	return setmetatable({}, { __index = function()
		return function() end
	end })
end
local V3 = { new = function(x, y, z)
	return { X = x or 0, Y = y or 0, Z = z or 0 }
end }
local DeepFreeze = load(FREEZE_SOURCE, "DeepFreeze")
local AV = load(AVCFG_SOURCE, "ArmoredVan", {
	script = { Parent = { DeepFreeze = DeepFreeze } },
	require = identity,
	Vector3 = V3,
	Vector2 = { new = function(x, y)
		return { X = x, Y = y }
	end },
})
local Route = load(ROUTE_SOURCE, "VanRoute", { Vector3 = V3 })

---------------------------------------------------------------- C valeurs supposées
check(AV.TravelTime == 150 and AV.V2.StepTime == 25 and #AV.V2.StepZones == 6 and AV.V2.StepZones[1] == 6 and AV.V2.StepZones[6] == 1, "C1 trajet 150 s, 6 paliers de 25 s, zone 6 au départ (inchangés)")
check(AV.RouteEndMargin == 4, "C2 marge avant le mur : 4 studs")
check(AV.V2.TooWeak.MaxShare == 0.003, "C3 seuil du message : 0,3 % (Cantin 14/12)")
check(AV.V2.TooWeak.Text == "TOO WEAK FOR ZONE %d! EASIER IN %%ds" and AV.V2.TooWeak.ShowSeconds == 3 and AV.V2.TooWeak.EverySeconds == 6, "C4 texte et rythme du message")
for _, name in { "VanRouteEnd", "VanGaugeDecimals", "VanTooWeak" } do
	check(string.find(FEATURES_SOURCE, "\n\t" .. name .. " = true,", 1, true) ~= nil, "C5 " .. name .. " allumé en PROD (alignement du 17/12 tard)")
	check(string.find(FEATURES_SOURCE, "\n\t" .. name .. "Dev = true,", 1, true) ~= nil, "C6 " .. name .. "Dev allumé")
end

---------------------------------------------------------------- R trajet pur (Shared/VanRoute), mesures du DEV
local GATES_X = { 30.4, 138.2, 328.2, 553.2, 783.2, 1033.2 }
local function gates()
	local list = {}
	for _, x in GATES_X do
		table.insert(list, V3.new(x, 0.18, 0))
	end
	return list
end
local WALL = V3.new(1292.79, 52.08, -0.3)
local REAR, FRONT = 15.75, 16.495 -- boîte du fourgon de Clément : 32,245 de long, centre à z -0,3725 du pivot
local r, ext = Route.Ends(gates(), { WALL }, REAR, FRONT, 4)
check(ext == true and #r == 7, "R1 un point d'arrivée ajouté après l'arche de la zone 6")
check(near(r[1].X, 46.15) and near(r[1].Z, 0) and near(r[1].Y, 0.18), "R2 départ : arrière du fourgon sur l'arche de la zone 1 (x 46,15)")
check(near(r[7].X, 1272.295) and near(r[7].Z, 0) and near(r[7].Y, 0.18), "R3 arrivée : avant du fourgon 4 studs avant le mur de fin (x 1 272,295)")
check(r[7].X > 1033.2 + 200, "R4 l'arrivée est au bout de la zone 6, plus à son début (1 033,2)")
check(near(r[2].X, 138.2) and near(r[6].X, 1033.2), "R5 arches intermédiaires inchangées")
local length = 0
for i = 2, #r do
	length += math.abs(r[i].X - r[i - 1].X)
end
check(near(length, 1226.145), "R6 longueur 1 226,145 (avant : 1 002,8)")
local r2, ext2 = Route.Ends(gates(), {}, REAR, FRONT, 4)
check(ext2 == false and #r2 == 6 and near(r2[6].X, 1033.2), "R7 aucun mur : arrivée à l'arche (comme avant)")
local r3, ext3 = Route.Ends(gates(), { V3.new(900, 0, 0), V3.new(1040, 0, 0) }, REAR, FRONT, 4)
check(ext3 == false and #r3 == 6, "R8 mur derrière l'arche ou trop près : rien d'ajouté")
local r4 = Route.Ends(gates(), { V3.new(2370.6, 0, 0), WALL }, REAR, FRONT, 4)
check(#r4 == 7 and near(r4[7].X, 1272.295), "R9 plusieurs murs : le plus proche devant")
local g = gates()
local r5 = Route.Ends(g, { WALL }, REAR, FRONT, 4)
check(g[1].X == 30.4 and #g == 6 and r5 ~= g, "R10 la liste donnée n'est pas modifiée")

---------------------------------------------------------------- S service (vrai ArmoredVanService, faux arbre)
local function loadService(features, isDev)
	local workspace
	local inbox = { Name = "_INBOX_CLEMENT" }
	local function part(name, pos, inInbox)
		return {
			Name = name,
			IsA = function(_, c)
				return c == "PVInstance" or c == "BasePart"
			end,
			GetPivot = function()
				return { Position = pos }
			end,
			IsDescendantOf = function(_, x)
				return x == workspace or (inInbox and x == inbox)
			end,
		}
	end
	local map = { GetDescendants = function()
		return { part("Collision_Fin", V3.new(1322.16, 36, 0)), part("NextZoneWall", V3.new(1100, 52, 0), true), part("NextZoneWall", WALL) }
	end }
	workspace = {
		GetAttribute = function() end, -- OldMapEnd (23/12) : zones neuves fermées
		FindFirstChild = function(_, name)
			if name == "Map" then
				return map
			elseif name == "_INBOX_CLEMENT" then
				return inbox
			end
			return nil
		end,
		GetDescendants = function()
			return {}
		end,
	}
	local modules = { VanRoute = Route }
	local config = {
		ArmoredVan = AV,
		Features = features,
		ProductIds = { IsDev = isDev },
		Items = { ById = {} },
		Mutations = {},
		Rarities = { ById = {} },
		Zones = { {}, {}, {}, {}, {}, {} },
		Cosmetics = { NoneMultiplier = 1, Auras = {} },
		Tools = { List = { { Power = 10, TargetZones = { 1, 3 } }, { Power = 40, TargetZones = { 4, 6 } } } },
		FindFirstChild = function(_, name)
			if name == "NextZone" then
				return { WallName = "NextZoneWall" }
			end
			return nil
		end,
	}
	local shared = {
		Config = config,
		Announce = stub(),
		Format = stub(),
		Net = { Net = stub() },
		ZoneBoxOdds = stub(),
		FindFirstChild = function(_, name)
			return modules[name]
		end,
	}
	local warns = {}
	local services = {
		CollectionService = { GetTagged = function()
			return {}
		end },
		Players = { GetPlayers = function()
			return {}
		end },
		ReplicatedStorage = { Shared = shared, FindFirstChild = function() end },
		RunService = { IsStudio = function()
			return false
		end, Heartbeat = signal() },
		ServerStorage = { FindFirstChild = function() end },
		Workspace = workspace,
	}
	local S = load(AV_SOURCE, "ArmoredVanService", {
		game = { GetService = function(_, n)
			return services[n] or stub()
		end },
		script = { Parent = { DataService = stub(), NightCycleService = stub(), ToolService = stub(), UnboxService = stub(), WindowService = stub(), FindFirstChild = function() end } },
		require = identity,
		print = function() end,
		warn = function(m)
			table.insert(warns, tostring(m))
		end,
	})
	return S, warns
end
-- Faux modèle : pivot à l'origine, boîte de la mesure.
local van = {
	GetBoundingBox = function()
		return { Position = V3.new(0, 7.95, -0.3725) }, V3.new(15.55, 15.9, 32.245)
	end,
	GetPivot = function()
		return { PointToObjectSpace = function(_, p)
			return p
		end }
	end,
}

-- on
local S, warns = loadService({ VanRouteEnd = true, VanGaugeDecimals = true, VanTooWeak = true }, false)
local p = S.RoutePoints(gates(), van)
check(#p == 7 and near(p[1].X, 46.15) and near(p[7].X, 1272.295), "S1 on : trajet de x 46,15 au mur de fin moins l'avant (x 1 272,295), mur du dossier _INBOX ignoré")
check(#warns == 0, "S2 on : aucun avertissement")
check(S.ProgressText(0.4237) == "42.37 %", "S3 on : « 42.37 % »")
check(S.ProgressText(0) == "0.00 %" and S.ProgressText(0.123456) == "12.34 %", "S4 on : deux décimales, arrondi vers le bas")
check(S.ProgressText(0.999999) == "99.99 %", "S5 on : jamais « 100.00 % » avant la casse")
local z1, t1 = S.StepAttributes(1)
local z6, t6 = S.StepAttributes(6)
local z3, t3 = S.StepAttributes(3)
check(z1 == 6 and t1 == 12000, "S6 on : palier 1 = zone 6, seuil 12 000 (3 × 5 × 20 × 40)")
check(z6 == 1 and t6 == 3000 and z3 == 4 and t3 == 12000, "S7 on : palier 6 = zone 1 (3 000), palier 3 = zone 4")
check(t1 == S.V2Threshold(6) and t6 == S.V2Threshold(1), "S8 on : seuil publié = seuil compté par le serveur à chaque coup")
local zx = S.StepAttributes(7)
check(zx == nil, "S9 palier hors liste : rien")
-- off
local So = loadService({}, true)
local po = So.RoutePoints(gates(), van)
check(#po == 6 and near(po[1].X, 30.4) and near(po[6].X, 1033.2), "S10 coupé : trajet d'avant, d'arche à arche (x 30,4 à 1 033,2)")
check(So.ProgressText(0.4237) == "42 %" and So.ProgressText(0.999) == "99 %", "S11 coupé : « 42 % » comme avant")
check(So.StepAttributes(1) == nil, "S12 coupé : aucun attribut de palier")
-- dev
local Sd = loadService({ VanRouteEndDev = true, VanGaugeDecimalsDev = true, VanTooWeakDev = true }, true)
check(#Sd.RoutePoints(gates(), van) == 7 and Sd.ProgressText(0.4237) == "42.37 %" and Sd.StepAttributes(1) == 6, "S13 dev dans le jeu DEV : allumé")
local Sn = loadService({ VanRouteEndDev = true, VanGaugeDecimalsDev = true, VanTooWeakDev = true }, false)
check(#Sn.RoutePoints(gates(), van) == 6 and Sn.ProgressText(0.4237) == "42 %" and Sn.StepAttributes(1) == nil, "S14 dev hors du jeu DEV : coupé")

-- lecture des sources : le trajet sert au fourgon (chemin, longueur, chemin des clients), les attributs sont posés
local spawnAt = string.find(AV_SOURCE, "local function spawnVan()", 1, true) or math.huge
local routeAt = string.find(AV_SOURCE, "points = ArmoredVanService.RoutePoints(points, model)", 1, true) or math.huge
local pathAt = string.find(AV_SOURCE, "Path = points,", 1, true) or 0
local motionAt = string.find(AV_SOURCE, "model:SetAttribute(motion.PathCountAttribute, #points)", 1, true) or 0
check(spawnAt < routeAt and routeAt < pathAt and routeAt < motionAt, "S15 spawnVan : trajet calculé avant le chemin du serveur et celui des clients")
local advance = string.match(AV_SOURCE, "local function advanceV2%(current: Van%): boolean(.-)\nend") or ""
check(string.find(advance, "publishStep(current)", 1, true) ~= nil, "S16 attributs reposés à chaque palier")
check(string.find(AV_SOURCE, "refresh()\n\t\tpublishStep(current)", 1, true) ~= nil, "S17 attributs posés au départ")
check(string.find(AV_SOURCE, "text.Text = ArmoredVanService.ProgressText(progress)", 1, true) ~= nil, "S18 la jauge écrit ProgressText")

---------------------------------------------------------------- W message « TOO WEAK » (vrai contrôleur)
local function newInstance(class)
	local props = { ClassName = class, children = {} }
	local obj
	obj = setmetatable({}, {
		__index = function(_, k)
			if k == "IsA" then
				return function(_, c)
					return c == class
				end
			elseif k == "Destroy" then
				return function()
					local parent = props.Parent
					if parent and parent.children then
						for i, c in parent.children do
							if c == obj then
								table.remove(parent.children, i)
								break
							end
						end
					end
					props.Parent = nil
					props.destroyed = true
				end
			end
			return props[k]
		end,
		__newindex = function(_, k, v)
			if k == "Parent" and v ~= nil and v.children then
				table.insert(v.children, obj)
			end
			if k == "Text" then
				props.writes = (props.writes or 0) + 1
			end
			props[k] = v
		end,
	})
	return obj
end
local function newScenario(features, isDev, attrs)
	local now = 1000
	local frame, hitFn
	local playerGui = { children = {} }
	local localPlayer = { FindFirstChildOfClass = function(_, c)
		return if c == "PlayerGui" then playerGui else nil
	end }
	local otherPlayer = {}
	local gauge = {
		Name = "VanHP", MaxDistance = 400,
		Size = { X = { Scale = 12, Offset = 250 }, Y = { Scale = 6, Offset = 160 } },
		StudsOffset = { Y = 5 }, StudsOffsetWorldSpace = { Y = 0 },
		IsA = function(_, c)
			return c == "BillboardGui"
		end,
		FindFirstChild = function()
			return nil
		end,
	}
	local point = { IsA = function(_, c)
		return c == "Attachment"
	end }
	local values = { EndsAt = now + 150, WindowId = "W9" }
	for k, v in attrs or {} do
		values[k] = v
	end
	local model = {
		IsA = function(_, c)
			return c == "Model"
		end,
		GetAttribute = function(_, k)
			return values[k]
		end,
		GetAttributeChangedSignal = function()
			return signal()
		end,
		GetDescendants = function()
			return { gauge }
		end,
		FindFirstChild = function(_, name)
			return if name == "HealthBarPoint" then point else nil
		end,
		DescendantAdded = signal(),
	}
	local liveFeatures = { On = function(name)
		return features[name] == true or (features[name .. "Dev"] == true and isDev)
	end }
	local netModule = { Client = { WindowHit = { Connect = function(_, fn)
		hitFn = fn
		return {}
	end } } }
	local stubs = {
		ArmoredVan = AV, Features = { ArmoredVan = true }, TruckEvent = {}, Find = { path = function()
			return nil
		end },
		MarkerSounds = {}, VanBillboard = { BarName = "VanHP", On = function()
			return false
		end, Config = function()
			return nil
		end },
		VanCountdown = load(CD_SOURCE, "VanCountdown"), LiveFeatures = liveFeatures,
		Net = { WaitForChild = function()
			return netModule
		end },
	}
	local function node(map)
		return { WaitForChild = function(_, name)
			return map[name] or stubs[name] or node({})
		end }
	end
	local shared = node({ Config = node({}), Contract = node({ Find = stubs.Find }), Anim = node({ MarkerSounds = {} }) })
	local workspace = { GetServerTimeNow = function()
		return now
	end, CurrentCamera = nil }
	local env = {
		require = identity,
		game = { GetService = function(_, name)
			if name == "ReplicatedStorage" then
				return node({ Shared = shared })
			elseif name == "CollectionService" then
				return { GetTagged = function()
					return { model }
				end, GetInstanceAddedSignal = signal, GetInstanceRemovedSignal = signal }
			elseif name == "RunService" then
				return { RenderStepped = { Connect = function(_, fn)
					frame = fn
					return {}
				end } }
			elseif name == "Players" then
				return { LocalPlayer = localPlayer }
			end
			return workspace
		end },
		Random = { new = function()
			return {}
		end },
		Instance = { new = newInstance },
		UDim2 = { fromScale = function(x, y)
			return { X = { Scale = x }, Y = { Scale = y } }
		end },
		Vector3 = V3,
		Color3 = { fromRGB = function(r, gg, b)
			return { R = r, G = gg, B = b }
		end, new = function(r, gg, b)
			return { R = r * 255, G = gg * 255, B = b * 255 }
		end },
		Enum = { Font = { FredokaOne = "FredokaOne" } },
		os = { clock = function()
			return now
		end, time = os.time },
		warn = function(m)
			print("ERREUR warn " .. tostring(m))
		end,
	}
	local ctrl = load(CTRL_SOURCE, "ArmoredVanController", env)
	ctrl.Start()
	local s = {}
	function s.at(elapsed)
		now = 1000 + elapsed
		frame(1 / 60)
	end
	function s.hit(damage, who, id)
		hitFn(id or "W9", V3.new(0, 0, 0), who or localPlayer, damage)
	end
	function s.gui()
		return playerGui.children[1]
	end
	function s.count()
		return #playerGui.children
	end
	function s.label()
		local gui = playerGui.children[1]
		return if gui then gui.children[1] else nil
	end
	s.other = otherPlayer
	s.values = values
	return s
end
local ZONE6 = { StepZone = 6, StepThreshold = 12000 }
local ON = { VanTooWeak = true }

-- on : coup sous 0,3 % (30 / 12 000 = 0,25 %)
local w = newScenario(ON, false, ZONE6)
w.at(11)
w.hit(30)
check(w.count() == 1 and w.label() ~= nil and w.label().Text == "TOO WEAK FOR ZONE 6! EASIER IN 14s", "W1 on : 0,25 % → « TOO WEAK FOR ZONE 6! EASIER IN 14s »")
local gui = w.gui()
check(gui ~= nil and gui.Name == "VanTooWeak" and gui.AlwaysOnTop == true and gui.Size.X.Scale == 14 and gui.Size.Y.Scale == 1.75, "W2 billboard créé par le code, taille en studs (14 × 1,75)")
check(gui ~= nil and near(gui.StudsOffsetWorldSpace.Y, 9.375), "W3 au-dessus de la jauge : 5 + 6/2 + 0,5 + 1,75/2 = 9,375")
local lab = w.label()
check(lab ~= nil and lab.TextColor3.R == 255 and lab.TextColor3.G == 60 and lab.TextScaled == true and lab.Size.X.Scale == 1, "W4 texte rouge, en Scale")
check(lab ~= nil and lab.children[1] ~= nil and lab.children[1].ClassName == "UIAspectRatioConstraint" and near(lab.children[1].AspectRatio, 8), "W5 UIAspectRatioConstraint (8)")
w.at(12.1)
check(w.label().Text == "TOO WEAK FOR ZONE 6! EASIER IN 13s", "W6 décompte mis à jour : 13 s")
w.at(13.1)
check(w.label().Text == "TOO WEAK FOR ZONE 6! EASIER IN 12s", "W7 puis 12 s")
local writes = w.label().writes
w.at(13.3)
check(w.label().writes == writes, "W8 pas de réécriture dans la même seconde")
w.at(14.1)
check(w.count() == 0 and gui.destroyed == true, "W9 retiré après 3 s")
w.at(15)
w.hit(30)
check(w.count() == 0, "W10 pas plus d'une fois toutes les 6 s")
w.at(17.2)
w.hit(30)
check(w.count() == 1, "W11 de nouveau après 6 s")

-- seuil exact et au-dessus
local a = newScenario(ON, false, ZONE6)
a.at(11)
a.hit(36) -- 0,3 % pile
check(a.count() == 0, "W12 0,3 % pile : aucun message")
a.hit(500) -- 4,2 %
check(a.count() == 0, "W13 au-dessus : aucun message")
a.hit(35.9)
check(a.count() == 1, "W14 juste sous 0,3 % : message")

-- autre joueur, autre cible, sans attribut
local o = newScenario(ON, false, ZONE6)
o.at(11)
o.hit(1, o.other)
check(o.count() == 0, "W15 coup d'un autre joueur : rien chez moi")
o.hit(1, nil, "W1")
check(o.count() == 0, "W16 autre cible (vitrine) : rien")
local n = newScenario(ON, false, {})
n.at(11)
n.hit(1)
check(n.count() == 0, "W17 fourgon sans StepThreshold (serveur coupé) : rien")

-- dernier palier
local l = newScenario(ON, false, { StepZone = 1, StepThreshold = 3000 })
l.at(130)
l.hit(1)
check(l.count() == 1 and l.label().Text == "TOO WEAK FOR ZONE 1!", "W18 dernier palier : « TOO WEAK FOR ZONE 1! »")

-- dev, coupé
local d = newScenario({ VanTooWeakDev = true }, true, ZONE6)
d.at(11)
d.hit(30)
check(d.count() == 1, "W19 dev dans le jeu DEV : message")
local dn = newScenario({ VanTooWeakDev = true }, false, ZONE6)
dn.at(11)
dn.hit(30)
check(dn.count() == 0, "W20 dev hors du jeu DEV : rien")
local off = newScenario({}, true, ZONE6)
off.at(11)
off.hit(30)
off.at(12)
check(off.count() == 0, "W21 coupé : rien, comme avant")
-- coupé pendant l'affichage
local cut = { VanTooWeak = true }
local c = newScenario(cut, false, ZONE6)
c.at(11)
c.hit(30)
cut.VanTooWeak = false
c.at(11.5)
check(c.count() == 0, "W22 interrupteur coupé pendant l'affichage : retiré")

print(string.format("%d vérification(s), %d échec(s)", checks, fails))
