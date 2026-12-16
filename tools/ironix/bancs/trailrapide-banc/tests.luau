-- Banc trailrapide : tests (assemblés après les modules par run.sh ; PASS, IS_DEV, MODULES posés au-dessus).
-- Attentes en littéraux (Id attendus) ; multiplicateurs du fichier Config/Cosmetics : Sweat 1,5, Dust 2, Wind 3
-- (5 dans la passe egal), Turbo 5, Comet 8.

local checks, failures = 0, 0
local function check(cond: boolean, label: string)
	checks += 1
	if not cond then
		failures += 1
		print(`ÉCHEC [{PASS}] {label}`)
	elseif VERBOSE then
		print(`ok [{PASS}] {label}`)
	end
end
local function eq(got: any, want: any, label: string)
	check(got == want, `{label} : attendu {tostring(want)}, obtenu {tostring(got)}`)
end

local warnings = 0
warn = function(...)
	warnings += 1
	if VERBOSE then
		print("warn", ...)
	end
end
Color3 = {
	fromRGB = function(r, g, b)
		return { R = r / 255, G = g / 255, B = b / 255 }
	end,
	new = function(r, g, b)
		return { R = r, G = g, B = b }
	end,
}

-- Arbre de faux objets ----------------------------------------------------------------------------
local Node = {}
local NodeMT = {}
NodeMT.__index = function(self, key)
	local method = rawget(Node, key)
	if method ~= nil then
		return method
	end
	local child = rawget(self, "_children")[key]
	if child == nil then
		error(`enfant absent : {rawget(self, "Name")}.{tostring(key)}`)
	end
	return child
end
function Node.FindFirstChild(self, name)
	return rawget(self, "_children")[name]
end
function Node.WaitForChild(self, name)
	return rawget(self, "_children")[name]
end
local function node(name, parent, path, stub)
	local n = setmetatable({ Name = name, Parent = parent or false, _children = {}, _path = path, _stub = stub }, NodeMT)
	if parent then
		rawget(parent, "_children")[name] = n
	end
	return n
end

local CLOCK = 100
local fakeOs = setmetatable({ clock = function()
	return CLOCK
end }, { __index = os })

local cache = {}
local function req(n)
	local stub = rawget(n, "_stub")
	if stub ~= nil then
		return stub
	end
	local path = rawget(n, "_path")
	if cache[path] == nil then
		local fn = MODULES[path]
		assert(fn ~= nil, `module absent du banc : {path}`)
		cache[path] = fn(n, req, if path == "server/Services/CosmeticService" then fakeOs else os)
	end
	return cache[path]
end

-- Faux services --------------------------------------------------------------------------------
local function signal()
	local s = { handlers = {} }
	function s.Connect(self, fn)
		table.insert(self.handlers, fn)
		return { Disconnect = function() end }
	end
	return s
end

local profiles = {}
local loadedHandlers = {}
local refreshCount = 0
local refreshFails = false
local notified = {}
local equipHandler = nil

local DataServiceStub = {
	Get = function(player)
		return profiles[player]
	end,
	OnProfileLoaded = function(fn)
		table.insert(loadedHandlers, fn)
	end,
}
local StatsServiceStub = {
	Refresh = function(_player)
		refreshCount += 1
		if refreshFails then
			error("StatsService.Refresh en panne (banc)")
		end
	end,
}
local ToolServiceStub = { RefreshDamage = function(_player) end }
local NetStub = {
	Server = {
		EquipCosmetic = { Connect = function(_self, fn)
			equipHandler = fn
		end },
		Notify = { Fire = function(_self, player, message)
			table.insert(notified, { player = player, message = message })
		end },
	},
}
local CosmeticFxStub = {
	Enabled = function()
		return true -- effets chez chaque client : le serveur n'en construit aucun
	end,
	RootOf = function()
		return nil
	end,
	IsAlive = function()
		return false
	end,
	ApplyKind = function() end,
	Clear = function() end,
}

local ReplicatedStorage = node("ReplicatedStorage", nil)
local Shared = node("Shared", ReplicatedStorage)
local Config = node("Config", Shared)
node("DeepFreeze", Config, "shared/Config/DeepFreeze")
local FeaturesNode = node("Features", Config, "shared/Config/Features")
node("Cosmetics", Config, "shared/Config/Cosmetics")
node("ProductIds", Config, nil, { IsDev = IS_DEV })
node("CosmeticFx", Shared, nil, CosmeticFxStub)
node("Net", node("Net", Shared), nil, NetStub)
node("Profile", node("Types", Shared), nil, {})
-- Règle de Shared/LiveFeatures.On, sans surcharge : X allumé, ou XDev allumé dans le jeu DEV.
node("LiveFeatures", Shared, nil, {
	On = function(name)
		local features = req(FeaturesNode)
		if features[name] == true then
			return true
		end
		return features[name .. "Dev"] == true and IS_DEV == true
	end,
})
local Services = node("Services", node("Server", nil))
local CosmeticNode = node("CosmeticService", Services, "server/Services/CosmeticService")
node("DataService", Services, nil, DataServiceStub)
node("StatsService", Services, nil, StatsServiceStub)
node("ToolService", Services, nil, ToolServiceStub)

local PlayersStub = {
	PlayerAdded = signal(),
	PlayerRemoving = signal(),
	GetPlayers = function()
		return {}
	end,
}
game = {
	GetService = function(_self, name)
		if name == "Players" then
			return PlayersStub
		elseif name == "ReplicatedStorage" then
			return ReplicatedStorage
		elseif name == "RunService" then
			return { IsStudio = function()
				return false
			end }
		end
		error(`service absent du banc : {name}`)
	end,
}

local CosmeticService = req(CosmeticNode)
CosmeticService.Init()
assert(equipHandler ~= nil, "EquipCosmetic pas branché")
eq(#loadedHandlers, 1, "un seul rappel de chargement de profil")

local ON = PASS == "on" or PASS == "egal"

local count = 0
local function newPlayer(trails, equipped)
	count += 1
	local attrs = {}
	local player = {
		Name = `Joueur{count}`,
		SetAttribute = function(_self, key, value)
			attrs[key] = value
		end,
		GetAttribute = function(_self, key)
			return attrs[key]
		end,
	}
	profiles[player] = { Cosmetics = { Auras = {}, Trails = table.clone(trails), EquippedAura = nil, EquippedTrail = equipped } }
	return player
end
local function load(player)
	for _, fn in loadedHandlers do
		fn(player)
	end
end
local function trails(player)
	return table.concat(profiles[player].Cosmetics.Trails, ",")
end
local function worn(player)
	return profiles[player].Cosmetics.EquippedTrail
end

if PASS ~= "egal" then
	-- 1. Achat d'un trail plus rapide que celui porté.
	do
		local p = newPlayer({ "Dust" }, "Dust")
		load(p)
		eq(worn(p), "Dust", "1 chargement, un seul trail")
		eq(CosmeticService.Grant(p, "Turbo"), true, "1 Grant Turbo rend true")
		eq(trails(p), "Dust,Turbo", "1 possédés")
		eq(worn(p), if ON then "Turbo" else "Dust", "1 Turbo plus rapide que Dust")
		eq(p:GetAttribute("EquippedTrail"), if ON then "Turbo" else "Dust", "1 attribut EquippedTrail")
		eq(CosmeticService.GetTrailMultiplier(p), if ON then 5 else 2, "1 multiplicateur de vitesse")
	end
	-- 2. Achat d'un trail plus lent : rien ne change.
	do
		local p = newPlayer({ "Turbo" }, "Turbo")
		load(p)
		eq(CosmeticService.Grant(p, "Wind"), true, "2 Grant Wind rend true")
		eq(worn(p), "Turbo", "2 Wind plus lent : Turbo reste")
		eq(trails(p), "Turbo,Wind", "2 possédés")
	end
	-- 3. Premier trail, rien de porté.
	do
		local p = newPlayer({}, nil)
		load(p)
		eq(worn(p), nil, "3 chargement sans trail")
		CosmeticService.Grant(p, "Wind")
		eq(worn(p), if ON then "Wind" else nil, "3 premier trail")
		-- Déjà possédé : Grant ne refait rien.
		CosmeticService.Unequip(p, "Trail")
		CosmeticService.Grant(p, "Wind")
		eq(worn(p), nil, "3 trail déjà possédé redonné : retiré reste retiré")
	end
	-- 4. Chargement du profil : le plus rapide possédé est équipé, les possédés ne bougent pas.
	do
		local p = newPlayer({ "Dust", "Comet", "Wind" }, "Dust")
		load(p)
		eq(worn(p), if ON then "Comet" else "Dust", "4 chargement : le plus rapide")
		eq(p:GetAttribute("EquippedTrail"), if ON then "Comet" else "Dust", "4 attribut au chargement")
		eq(trails(p), "Dust,Comet,Wind", "4 possédés inchangés, même ordre")
		local q = newPlayer({ "Wind", "Turbo" }, nil)
		load(q)
		eq(worn(q), if ON then "Turbo" else nil, "4 chargement sans trail porté")
		local r = newPlayer({ "Comet", "Dust" }, "Comet")
		load(r)
		eq(worn(r), "Comet", "4 déjà le plus rapide")
		-- Id inconnu équipé (version plus récente) : jamais retiré des possédés.
		local s = newPlayer({ "Futur", "Dust" }, "Futur")
		load(s)
		eq(trails(s), "Futur,Dust", "4 Id inconnu gardé dans les possédés")
		eq(worn(s), if ON then "Dust" else "Futur", "4 Id inconnu porté : compte comme rien")
	end
	-- 5. Choix à la main d'un trail moins rapide : respecté jusqu'au prochain trail plus rapide obtenu.
	do
		local p = newPlayer({ "Dust", "Turbo" }, "Turbo")
		load(p)
		equipHandler(p, "Dust")
		eq(worn(p), "Dust", "5 Dust choisi à la main")
		CosmeticService.Grant(p, "Sweat")
		eq(worn(p), "Dust", "5 Sweat plus lent que Dust : le choix reste")
		CosmeticService.Grant(p, "Wind")
		eq(worn(p), if ON then "Turbo" else "Dust", "5 Wind plus rapide que Dust : le plus rapide possédé (Turbo)")
		equipHandler(p, "Dust")
		eq(worn(p), if ON then "Dust" else nil, "5 Dust redemandé (allumé : remis ; coupé : retiré, comme avant)")
		equipHandler(p, "Dust")
		eq(worn(p), if ON then nil else "Dust", "5 Dust redemandé encore : bascule comme avant")
	end
	-- 6. Bandeau (L-941) : il redemande l'équipement du trail qu'il vient de vendre.
	do
		local p = newPlayer({ "Dust" }, "Dust")
		load(p)
		CosmeticService.Grant(p, "Turbo")
		equipHandler(p, "Turbo")
		eq(worn(p), "Turbo", "6 bandeau : Turbo porté après sa demande")
		equipHandler(p, "Turbo")
		eq(worn(p), nil, "6 deuxième demande : retiré (une seule demande couverte)")
		-- Fenêtre de 5 s passée : la demande retire, comme avant.
		CosmeticService.Grant(p, "Comet")
		eq(worn(p), if ON then "Comet" else nil, "6 Comet obtenu")
		CLOCK += 6
		equipHandler(p, "Comet")
		eq(worn(p), if ON then nil else "Comet", "6 après 6 s : la demande bascule comme avant")
		-- Fenêtre de 5 s tout juste : couverte.
		local q = newPlayer({}, nil)
		load(q)
		CosmeticService.Grant(q, "Wind")
		CLOCK += 5
		equipHandler(q, "Wind")
		eq(worn(q), "Wind", "6 à 5 s : Wind reste porté")
	end
	-- 7. Grant protégé : une panne après le don ne fait pas rendre false (l'achat serait remboursé, trail gardé).
	do
		local p = newPlayer({ "Dust" }, "Dust")
		load(p)
		refreshFails = true
		local ok, granted = pcall(CosmeticService.Grant, p, "Comet")
		refreshFails = false
		eq(ok, true, "7 Grant ne lève pas d'erreur")
		eq(granted, true, "7 Grant rend true malgré la panne")
		eq(trails(p), "Dust,Comet", "7 Comet possédé")
		eq(warnings, if ON then 1 else 0, "7 panne signalée dans la sortie (allumé seulement)")
	end
	-- 8. Une aura obtenue ne touche pas au trail.
	do
		local p = newPlayer({ "Dust", "Comet" }, "Dust")
		eq(CosmeticService.Grant(p, "Shine"), true, "8 Grant d'une aura")
		eq(worn(p), "Dust", "8 aura : trail inchangé")
	end
	-- 9. Refus inchangés : trail pas possédé, profil pas chargé.
	do
		local p = newPlayer({ "Dust" }, "Dust")
		local before = #notified
		equipHandler(p, "Comet")
		eq(#notified, before + 1, "9 trail pas possédé : prévenu")
		eq(worn(p), "Dust", "9 trail pas possédé : rien ne change")
		eq(CosmeticService.Grant({ Name = "Inconnu" }, "Comet"), false, "9 profil pas chargé : Grant rend false")
	end
else
	-- Passe egal : Wind = Turbo = 5.
	do
		local p = newPlayer({ "Wind" }, "Wind")
		load(p)
		CosmeticService.Grant(p, "Turbo")
		eq(worn(p), "Wind", "E1 égalité à l'achat : Wind reste")
		local q = newPlayer({ "Turbo", "Wind" }, "Wind")
		load(q)
		eq(worn(q), "Wind", "E2 égalité au chargement : Wind reste")
		local r = newPlayer({ "Wind", "Turbo" }, nil)
		load(r)
		eq(worn(r), "Wind", "E3 sans trail porté : le premier possédé des deux")
		local s = newPlayer({ "Dust", "Wind", "Turbo" }, "Dust")
		load(s)
		eq(worn(s), "Wind", "E4 Dust porté : le premier des plus rapides")
	end
end

eq(refreshCount > 0, true, "StatsService.Refresh appelé")
print(`{checks} vérification(s), {failures} échec(s)`)
