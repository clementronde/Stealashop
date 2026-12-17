-- Banc vandecompte (Cantin, 14/12) : voir run.sh. Attentes en littéraux (trajet 150 s, paliers de 25 s, 6 paliers).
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
local DeepFreeze = load(FREEZE_SOURCE, "DeepFreeze")
local AV = load(AVCFG_SOURCE, "ArmoredVan", {
	script = { Parent = { DeepFreeze = DeepFreeze } },
	require = identity,
	Vector3 = { new = function(x, y, z) return { X = x, Y = y, Z = z } end },
	Vector2 = { new = function(x, y) return { X = x, Y = y } end },
})
local CD = load(CD_SOURCE, "VanCountdown")

---------------------------------------------------------------- C valeurs supposées
check(AV.TravelTime == 150 and AV.V2.StepTime == 25 and #AV.V2.StepZones == 6, "C1 trajet 150 s, paliers de 25 s, 6 paliers")
check(AV.V2.Countdown.Next == "NEXT ZONE IN %ds" and AV.V2.Countdown.Last == "LAST ZONE!", "C2 textes")
check(string.find(FEATURES_SOURCE, "\n\tVanCountdown = true,", 1, true) ~= nil, "C3 PROD allumé (alignement du 17/12 tard)")
check(string.find(FEATURES_SOURCE, "\n\tVanCountdownDev = true,", 1, true) ~= nil, "C4 DEV allumé")

---------------------------------------------------------------- A fonction pure
local T = AV.V2.Countdown
local function text(elapsed)
	return CD.Text(150 - elapsed, 150, 25, 6, T)
end
check(text(0) == "NEXT ZONE IN 25s", "A1 départ : 25 s")
check(text(11) == "NEXT ZONE IN 14s", "A2 à 11 s : 14 s")
check(text(11.4) == "NEXT ZONE IN 14s" and text(12) == "NEXT ZONE IN 13s", "A3 14 puis 13 à la seconde")
check(text(24) == "NEXT ZONE IN 1s" and text(24.9) == "NEXT ZONE IN 1s", "A4 dernière seconde du palier : 1 s")
check(text(25) == "NEXT ZONE IN 25s", "A5 palier 2 : retour à 25 s")
check(text(124) == "NEXT ZONE IN 1s" and text(125) == "LAST ZONE!" and text(149.9) == "LAST ZONE!" and text(150) == "LAST ZONE!", "A6 dernier palier : LAST ZONE!")
check(text(-3) == "NEXT ZONE IN 25s" and text(200) == "LAST ZONE!", "A7 hors bornes")

---------------------------------------------------------------- B contrôleur (faux Roblox)
local function signal()
	return { Connect = function() return { Disconnect = function() end } end }
end
local function newScenario(features, isDev)
	local now = 1000
	local frame
	local timer = { Text = "NEXT ZONE IN 14s", writes = 0 }
	local metaTimer = setmetatable({}, {
		__index = function(_, k)
			if k == "Text" then return timer.Text end
			if k == "IsA" then return function(_, c) return c == "TextLabel" end end
			return nil
		end,
		__newindex = function(_, k, v)
			if k == "Text" then
				timer.Text = v
				timer.writes += 1
			end
		end,
	})
	local gui = {
		Name = "VanHP", Size = {}, MaxDistance = 400,
		IsA = function(_, c) return c == "BillboardGui" end,
		FindFirstChild = function(_, name) if name == "Timer" then return metaTimer end return nil end,
	}
	local attrs = { EndsAt = now + 150 }
	local model
	model = {
		IsA = function(_, c) return c == "Model" end,
		GetAttribute = function(_, k) return attrs[k] end,
		GetAttributeChangedSignal = function() return signal() end,
		GetDescendants = function() return { gui } end,
		DescendantAdded = signal(),
	}
	local tagged = { model }
	local liveFeatures = { On = function(name) return features[name] == true or (features[name .. "Dev"] == true and isDev) end }
	local stubs = {
		ArmoredVan = AV, Features = { ArmoredVan = true }, TruckEvent = {}, Find = { path = function() return nil end },
		MarkerSounds = {}, VanBillboard = { BarName = "VanHP", On = function() return false end, Config = function() return nil end },
		VanCountdown = CD, LiveFeatures = liveFeatures,
	}
	local function node(map) return { WaitForChild = function(_, name) return map[name] or stubs[name] or node({}) end } end
	local shared = node({ Config = node({}), Contract = node({ Find = stubs.Find }), Anim = node({ MarkerSounds = {} }) })
	local env = {
		require = identity,
		game = { GetService = function(_, name)
			if name == "ReplicatedStorage" then return node({ Shared = shared }) end
			if name == "CollectionService" then
				return { GetTagged = function() return tagged end, GetInstanceAddedSignal = signal, GetInstanceRemovedSignal = signal }
			end
			if name == "RunService" then return { RenderStepped = { Connect = function(_, fn) frame = fn return {} end } } end
			return { GetServerTimeNow = function() return now end, CurrentCamera = nil }
		end },
		Random = { new = function() return {} end },
		Instance = { new = function() return {} end },
		os = { clock = function() return now end, time = os.time },
	}
	-- Workspace fait partie de game:GetService("Workspace") : horloge serveur simulée
	local oldGet = env.game.GetService
	env.game.GetService = function(g, name)
		if name == "Workspace" then return { GetServerTimeNow = function() return now end, CurrentCamera = nil } end
		return oldGet(g, name)
	end
	local ctrl = load(CTRL_SOURCE, "ArmoredVanController", env)
	ctrl.Start()
	return {
		timer = timer, attrs = attrs, model = model,
		tick = function(elapsed) now = 1000 + elapsed frame(1 / 60) end,
	}
end

local function runFull(features, isDev)
	local s = newScenario(features, isDev)
	local seen = {}
	for t = 0, 149 do
		s.tick(t + 0.1)
		seen[t] = s.timer.Text
	end
	return s, seen
end

-- on : 14, 13, 12 ... et arrêt à LAST ZONE!
local s, seen = runFull({ VanCountdown = true }, false)
check(seen[0] == "NEXT ZONE IN 25s" and seen[11] == "NEXT ZONE IN 14s" and seen[12] == "NEXT ZONE IN 13s" and seen[13] == "NEXT ZONE IN 12s", "B1 on : 14, 13, 12 chaque seconde")
local descending = true
for t = 1, 24 do
	if seen[t] ~= string.format("NEXT ZONE IN %ds", 25 - t) then descending = false end
end
check(descending, "B2 on : palier 1 de 25 à 1, une seconde chacun")
check(seen[25] == "NEXT ZONE IN 25s" and seen[124] == "NEXT ZONE IN 1s", "B3 on : paliers suivants")
check(seen[125] == "LAST ZONE!" and seen[149] == "LAST ZONE!", "B4 on : dernier palier")
check(s.timer.writes <= 150, "B5 on : au plus une écriture par seconde (" .. s.timer.writes .. ")")
-- une image de plus à la même seconde : aucune écriture
local before = s.timer.writes
s.tick(149.2) s.tick(149.3)
check(s.timer.writes == before, "B6 on : pas de réécriture dans la même seconde")

-- dev
local _, seenDev = runFull({ VanCountdownDev = true }, true)
check(seenDev[11] == "NEXT ZONE IN 14s" and seenDev[12] == "NEXT ZONE IN 13s", "B7 dev (jeu DEV) : décompte")
local sOff = newScenario({ VanCountdownDev = true }, false)
for t = 0, 149 do sOff.tick(t + 0.1) end
check(sOff.timer.Text == "NEXT ZONE IN 14s" and sOff.timer.writes == 0, "B8 dev hors du jeu DEV : texte fixe, aucune écriture")
-- off
local sNone = newScenario({}, true)
for t = 0, 149 do sNone.tick(t + 0.1) end
check(sNone.timer.Text == "NEXT ZONE IN 14s" and sNone.timer.writes == 0, "B9 coupé : texte fixe d'avant, aucune écriture")

print(string.format("%d vérification(s), %d échec(s)", checks, fails))
