-- Banc l741 : titres au-dessus de la tête (L-741, L-394). SOURCES posé par run.sh.
local checks, fails = 0, 0
local function check(cond, label)
	checks += 1
	if not cond then
		fails += 1
		print("ÉCHEC : " .. label)
	end
end
local function readFile(path)
	return assert(SOURCES[path], path)
end
local function load(path, env)
	local fn = assert(loadstring(readFile(path), "=" .. path))
	setfenv(fn, env)
	return fn()
end
local function same(a, b)
	if #a ~= #b then
		return false
	end
	for i = 1, #a do
		if a[i] ~= b[i] then
			return false
		end
	end
	return true
end

-- Faux Roblox minimal : nœuds nommés, enfants lus par index.
local Node = {}
Node.__index = function(t, k)
	local m = rawget(Node, k)
	if m ~= nil then
		return m
	end
	for _, c in rawget(t, "kids") do
		if c.Name == k then
			return c
		end
	end
	return nil
end
local function node(class, name, parent)
	local n = setmetatable({ ClassName = class, Name = name, Parent = parent, kids = {}, attrs = {} }, Node)
	if parent then
		table.insert(parent.kids, n)
	end
	return n
end
function Node:FindFirstChild(name)
	for _, k in self.kids do
		if k.Name == name then
			return k
		end
	end
	return nil
end
function Node:GetAttribute(a)
	return self.attrs[a]
end
function Node:SetAttribute(a, v)
	self.attrs[a] = v
end

local function signal()
	local s = { handlers = {} }
	function s:Connect(fn)
		table.insert(self.handlers, fn)
		return { Disconnect = function() end }
	end
	function s:Fire(...)
		for _, fn in self.handlers do
			fn(...)
		end
	end
	return s
end

-- Config/Titles
local function loadTitles()
	local configF = node("Folder", "Config")
	local holder = node("ModuleScript", "Titles", configF)
	node("ModuleScript", "DeepFreeze", configF)
	local env = setmetatable({
		script = holder,
		require = function(m)
			if m.Name == "DeepFreeze" then
				return function(t)
					return t
				end
			end
			error("require inconnu " .. tostring(m.Name))
		end,
	}, { __index = _G })
	return load("src/shared/Config/Titles.luau", env)
end
local Titles = loadTitles()

-- 1. Règle pure : qui possède quel titre
do
	local function owned(userId, rank, role, studio)
		return Titles.Owned({ UserId = userId, Rank = rank, Role = role, Studio = studio })
	end
	check(same(owned(1, 0, "", false), {}), "T1 inconnu hors groupe : aucun titre")
	check(same(owned(1, 255, "Owner", false), { "Owner" }), "T2 propriétaire du groupe (rang 255) : Owner seul (OG vide)")
	check(same(owned(1, 254, "Admin", false), {}), "T3 rang 254 d'un autre rôle : pas Owner (V0 : 255)")
	check(same(owned(1, 100, "Dev", false), { "Owner" }), "T4 rôle « Dev » : Owner quel que soit le rang")
	check(same(owned(1, 10, "Beta Tester", false), { "Tester" }), "T5 rôle « Beta Tester » : Tester seul")
	check(same(owned(1, 1, "Member", false), {}), "T6 simple membre : aucun titre")
	check(same(owned(1, 0, "", true), { "Owner", "OG", "Tester" }), "T7 Studio (StudioGrantAll) : les trois, dans l'ordre de List")
	check(#Titles.OGUserIds == 0, "T8 OG : liste vide en V0 (personne)")
	check(Titles.List[1].Id == "Owner" and Titles.List[2].Id == "OG" and Titles.List[3].Id == "Tester", "T9 ordre Owner, OG, Tester")
	check(Titles.ById.Owner.Desc == "Game owner" and Titles.ById.Owner.Label == "OWNER", "T10 Owner : « OWNER », « Game owner »")
	-- Listes de UserId (copie modifiable de la table : DeepFreeze est l'identité ici)
	table.insert(Titles.OGUserIds, 42)
	table.insert(Titles.TesterUserIds, 42)
	check(same(owned(42, 0, "", false), { "OG", "Tester" }), "T11 UserId des listes OG et Tester")
	table.remove(Titles.OGUserIds)
	table.remove(Titles.TesterUserIds)
	check(same(owned(42, 0, "", false), {}), "T12 listes remises à vide")
end

-- 2. Attribut et profil : Pack, Unpack, Sanitize, CanEquip
do
	check(Titles.Pack({}) == nil, "P1 aucun titre : attribut absent")
	check(Titles.Pack({ "Owner", "Tester" }) == "Owner,Tester", "P2 Pack")
	check(same(Titles.Unpack("Tester,Owner,Tester,Hack"), { "Owner", "Tester" }), "P3 Unpack : ordre de List, sans doublon ni Id inconnu")
	check(same(Titles.Unpack(nil), {}) and same(Titles.Unpack(5), {}), "P4 Unpack d'une valeur absente ou fausse : vide")
	check(Titles.Sanitize("OG") == "OG" and Titles.Sanitize("Hack") == "" and Titles.Sanitize(nil) == "" and Titles.Sanitize(3) == "", "P5 Sanitize")
	local mine = { "Tester" }
	check(Titles.CanEquip(mine, "") == true, "P6 aucun titre : toujours permis")
	check(Titles.CanEquip(mine, "Tester") == true, "P7 titre possédé : permis")
	check(Titles.CanEquip(mine, "Owner") == false, "P8 titre connu pas possédé : refusé")
	check(Titles.CanEquip(mine, "Hack") == false and Titles.CanEquip(mine, 7) == false and Titles.CanEquip(mine, nil) == false, "P9 Id inconnu ou pas un texte : refusé")
end

-- 3. PlayerTitleService
local GROUP = 777
local function world(opts)
	local Players = node("Players", "Players")
	Players.PlayerAdded = signal()
	Players.PlayerRemoving = signal()
	function Players:GetPlayers()
		local list = {}
		for _, k in self.kids do
			table.insert(list, k)
		end
		return list
	end
	local RS = node("Folder", "ReplicatedStorage")
	local SharedF = node("Folder", "Shared", RS)
	local ConfigF = node("Folder", "Config", SharedF)
	node("ModuleScript", "Admin", ConfigF)
	node("ModuleScript", "Titles", ConfigF)
	local NetF = node("Folder", "Net", SharedF)
	node("ModuleScript", "Net", NetF)
	node("ModuleScript", "LiveFeatures", SharedF)
	local servicesF = node("Folder", "Services")
	local holder = node("ModuleScript", "PlayerTitleService", servicesF)
	node("ModuleScript", "DataService", servicesF)

	local equipRemote = signal()
	local loaded = signal()
	local data = {}
	local w = { Players = Players, data = data, equip = equipRemote, loaded = loaded, groupCalls = 0, logs = {} }
	local modules = {
		Admin = { GroupId = 0 },
		Titles = Titles,
		Net = { Server = { EquipTitle = equipRemote } },
		LiveFeatures = {
			On = function(name)
				return name == "PlayerTitles" and opts.on == true
			end,
		},
		DataService = {
			Get = function(p)
				return data[p]
			end,
			OnProfileLoaded = function(fn)
				loaded:Connect(fn)
			end,
		},
	}
	local GroupService = {}
	function GroupService:GetGroupsAsync(userId)
		w.groupCalls += 1
		local entry = opts.groups and opts.groups[userId]
		if entry == "fail" then
			error("HTTP 500")
		end
		return entry or {}
	end
	local env = setmetatable({
		script = holder,
		require = function(m)
			return modules[m.Name] or error("require inconnu " .. tostring(m.Name))
		end,
		game = {
			CreatorType = "Group",
			CreatorId = GROUP,
			GetService = function(_, s)
				if s == "Players" then
					return Players
				elseif s == "ReplicatedStorage" then
					return RS
				elseif s == "RunService" then
					return {
						IsStudio = function()
							return opts.studio == true
						end,
					}
				elseif s == "GroupService" then
					return GroupService
				end
				error("service inconnu " .. s)
			end,
		},
		Enum = { CreatorType = { Group = "Group", User = "User" } },
		task = {
			spawn = function(f, ...)
				f(...)
			end,
			wait = function() end,
		},
		warn = function(m)
			table.insert(w.logs, m)
		end,
		print = function(m)
			table.insert(w.logs, m)
		end,
	}, { __index = _G })
	w.svc = load("src/server/Services/PlayerTitleService.luau", env)
	function w.join(userId, saved)
		local p = node("Player", "P" .. userId, Players)
		p.UserId = userId
		data[p] = if saved == false then nil else { Title = saved or "" }
		Players.PlayerAdded:Fire(p)
		if data[p] then
			loaded:Fire(p)
		end
		return p
	end
	return w
end

local ON = true
do -- 3a. Testeur du groupe
	local w = world({ on = ON, groups = { [10] = { { Id = 1, Rank = 255, Role = "Owner" }, { Id = GROUP, Rank = 10, Role = "Beta Tester" } } } })
	w.svc.Init()
	check(#w.equip.handlers == 1, "S1 EquipTitle branché (interrupteur allumé)")
	local p = w.join(10)
	check(p:GetAttribute("TitlesOwned") == "Tester", "S2 rôle Beta Tester du groupe du jeu : « Tester » (le rang d'un autre groupe ne compte pas)")
	check(p:GetAttribute("PlayerTitle") == nil, "S3 rien de choisi : aucun titre montré")
	check(w.svc.Equip(p, "Owner") == false, "S4 Owner pas possédé : refusé")
	check(w.data[p].Title == "" and p:GetAttribute("PlayerTitle") == nil, "S5 refus : profil et attribut inchangés")
	check(w.svc.Equip(p, "Hack") == false and w.svc.Equip(p, "OG") == false, "S6 Id inconnu et OG (personne) : refusés")
	w.equip:Fire(p, "Tester")
	check(w.data[p].Title == "Tester" and p:GetAttribute("PlayerTitle") == "Tester", "S7 remote EquipTitle(« Tester ») : sauvegardé et montré")
	w.equip:Fire(p, "Owner")
	check(w.data[p].Title == "Tester" and p:GetAttribute("PlayerTitle") == "Tester", "S8 remote EquipTitle(« Owner ») refusé : le choix d'avant reste")
	check(w.svc.Equip(p, "") == true and w.data[p].Title == "" and p:GetAttribute("PlayerTitle") == nil, "S9 « » : titre retiré")
	local o = w.svc.Owned(p)
	check(o ~= nil and same(o, { "Tester" }), "S10 Owned(player)")
	o[1] = "Owner"
	check(w.svc.Equip(p, "Owner") == false, "S11 Owned rend une copie : la modifier ne donne rien")
end

do -- 3b. Propriétaire, choix sauvegardé
	local w = world({ on = ON, groups = { [20] = { { Id = GROUP, Rank = 255, Role = "Owner" } } } })
	w.svc.Init()
	local p = w.join(20, "Owner")
	check(p:GetAttribute("TitlesOwned") == "Owner" and p:GetAttribute("PlayerTitle") == "Owner", "S12 propriétaire : titre sauvegardé montré à l'arrivée")
	local d = w.join(21, "Owner") -- pas dans le groupe, profil qui dit « Owner »
	check(d:GetAttribute("TitlesOwned") == nil and d:GetAttribute("PlayerTitle") == nil, "S13 titre sauvegardé pas possédé : pas montré")
	check(w.data[d].Title == "Owner", "S14 ... mais gardé dans le profil (groupe illisible un jour)")
	local h = w.join(22, "Hack")
	check(h:GetAttribute("PlayerTitle") == nil, "S15 titre sauvegardé inconnu : pas montré")
	w.Players.PlayerRemoving:Fire(p)
	check(w.svc.Owned(p) == nil and w.svc.Equip(p, "Owner") == false, "S16 joueur parti : oublié, rien d'accepté")
end

do -- 3c. Profil pas encore chargé, groupe illisible
	local w = world({ on = ON, groups = { [30] = { { Id = GROUP, Rank = 255, Role = "Owner" } }, [31] = "fail" } })
	w.svc.Init()
	local p = w.join(30, false)
	check(w.svc.Equip(p, "Owner") == false, "S17 profil pas chargé : refusé")
	local f = w.join(31)
	check(w.groupCalls == 1 + Titles.GroupReadTries, "S18 groupe en erreur : relu GroupReadTries fois")
	check(f:GetAttribute("TitlesOwned") == nil and w.svc.Equip(f, "Owner") == false, "S19 groupe illisible : aucun titre (listes de UserId seules)")
end

do -- 3d. Studio : tout le monde a tout
	local w = world({ on = ON, studio = true })
	w.svc.Init()
	local p = w.join(40)
	check(p:GetAttribute("TitlesOwned") == "Owner,OG,Tester" and w.groupCalls == 0, "S20 Studio : les trois titres, sans appel au groupe")
	check(w.svc.Equip(p, "OG") == true and p:GetAttribute("PlayerTitle") == "OG", "S21 Studio : OG se choisit")
end

do -- 3e. Interrupteur coupé
	local w = world({ on = false, groups = { [50] = { { Id = GROUP, Rank = 255, Role = "Owner" } } } })
	w.svc.Init()
	check(#w.equip.handlers == 0 and #w.Players.PlayerAdded.handlers == 0, "S22 coupé : rien de branché")
	local p = w.join(50, "Owner")
	check(p:GetAttribute("TitlesOwned") == nil and p:GetAttribute("PlayerTitle") == nil, "S23 coupé : aucun attribut")
	check(w.svc.Equip(p, "Owner") == false and w.data[p].Title == "Owner", "S24 coupé : Equip ignoré, profil intact")
	w.svc.Start()
	check(w.groupCalls == 0, "S25 coupé : aucun appel au groupe")
end

-- 4. Remote, interrupteurs, profil, contrat
do
	local env = setmetatable({ script = {} }, { __index = _G })
	local defs = load("src/shared/Net/Definitions.luau", env)
	local found
	for _, def in defs.List do
		if def.Name == "EquipTitle" then
			found = def
		end
	end
	check(found ~= nil and found.Direction == "ClientToServer" and found.Reliable == true, "C1 remote EquipTitle client → serveur")
	local arg = found and found.Args[1]
	check(found ~= nil and #found.Args == 1 and arg.Kind == "string" and arg.Min == 0 and arg.Max == Titles.MaxIdLength, "C2 un texte de 0 à MaxIdLength (« » = aucun)")
	check(found ~= nil and type(found.RatePerSecond) == "number" and found.RatePerSecond > 0, "C3 débit borné")
	check(defs.List[#defs.List].Name == "EquipTitle", "C4 ajouté en fin de liste")
	local feat = readFile("src/shared/Config/Features.luau")
	check(string.find(feat, "\tPlayerTitles = false,", 1, true) ~= nil and string.find(feat, "\tPlayerTitlesDev = true,", 1, true) ~= nil, "C5 interrupteurs : PROD faux, DEV vrai")
	local ds = readFile("src/server/Services/DataService.luau")
	check(string.find(ds, '\tTitle = "",', 1, true) ~= nil and string.find(ds, "local CURRENT_VERSION = 8", 1, true) ~= nil, "C6 gabarit : Title = \"\", version inchangée")
	local ui = readFile("src/shared/Contract/UI.luau")
	check(string.find(ui, 'Name = "BB_PlayerTag"', 1, true) ~= nil and string.find(ui, '"Tag.TitleLabel"', 1, true) ~= nil and string.find(ui, '"TitlesSection.Cards.Template"', 1, true) ~= nil, "C7 contrat : BB_PlayerTag et TitlesSection")
	local inv = readFile("src/client/Controllers/InventoryController.luau")
	check(string.find(inv, 'net.Client.EquipTitle:Fire(id)', 1, true) ~= nil, "C8 l'inventaire envoie un Id (le serveur décide)")
	local ctl = readFile("src/client/Controllers/PlayerTitleController.luau")
	check(string.find(ctl, "DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None", 1, true) ~= nil and string.find(ctl, 'LiveFeatures.On("PlayerTitles")', 1, true) ~= nil, "C9 contrôleur : nom de Roblox caché, derrière l'interrupteur")
end

print(string.format("banc l741 : %d vérification(s), %d échec(s)", checks, fails))
