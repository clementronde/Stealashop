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
	local function owned(userId, rank, role, studio, og)
		return Titles.Owned({ UserId = userId, Rank = rank, Role = role, Studio = studio, OG = og })
	end
	check(same(owned(1, 0, "", false), {}), "T1 inconnu hors groupe : aucun titre")
	check(same(owned(296770611, 0, "", false), { "Owner" }) and same(owned(5011925897, 0, "", false), { "Owner" }), "T2 Owner : IRONIX01 et charmentvideo, hors groupe")
	check(#Titles.OwnerUserIds == 2 and Titles.OwnerUserIds[1] == 296770611 and Titles.OwnerUserIds[2] == 5011925897, "T2b Owner : exactement ces deux comptes")
	check(same(owned(1, 255, "Owner", false), {}), "T3 autre compte de rang 255 (propriétaire du groupe) : pas Owner")
	check(same(owned(1, 100, "Dev", false), {}) and Titles.OwnerMinRank == nil and Titles.OwnerRoles == nil, "T4 rôle « Dev » : pas Owner (plus de règle par rang ni rôle)")
	check(same(owned(1, 10, "Beta Tester", false), { "Tester" }), "T5 rôle « Beta Tester » : Tester seul")
	check(same(owned(1, 1, "Member", false), {}), "T6 simple membre : aucun titre")
	check(same(owned(1, 0, "", true), { "Owner", "OG", "Tester" }), "T7 Studio (StudioGrantAll) : les trois, dans l'ordre de List")
	check(#Titles.OGUserIds == 0 and same(owned(1, 0, "", false, true), { "OG" }), "T8 OG : liste vide ; OG sauvegardé (info.OG) : OG")
	check(same(owned(296770611, 255, "Beta Tester", false, true), { "Owner", "OG", "Tester" }), "T8b les trois titres se cumulent")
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

-- 1b. Fenêtre OG (Titles.EarnsOG) : fin = samedi 19/12/2026 16 h de Paris (15 h UTC)
local END = 1797692400
local DAY = 86400
do
	check(Titles.OGEndKey == "OG_EndUnix" and Titles.OGStartKey == "OG_StartUnix" and Titles.OGWindowSeconds == 7 * DAY, "E1 clés OG_EndUnix, OG_StartUnix ; fenêtre d'une semaine")
	check(Titles.EarnsOG(END - 3600, 0, END) == true, "E2 profil créé 1 h avant la fin : OG")
	check(Titles.EarnsOG(END - 7 * DAY, 0, END) == true and Titles.EarnsOG(END - 7 * DAY - 1, 0, END) == false, "E3 sans début : fenêtre = fin − 7 jours, bornes")
	check(Titles.EarnsOG(END, 0, END) == false and Titles.EarnsOG(END + 10, 0, END) == false, "E4 profil créé à la fin ou après : pas OG")
	check(Titles.EarnsOG(END - 3600, 0, 0) == false and Titles.EarnsOG(END - 3600, 0, nil) == false and Titles.EarnsOG(END - 3600, 0, -1) == false, "E5 clé de fin absente, 0 ou négative : personne")
	check(Titles.EarnsOG(nil, 0, END) == false and Titles.EarnsOG(0, 0, END) == false and Titles.EarnsOG(0 / 0, 0, END) == false, "E6 date de création absente ou fausse : pas OG")
	check(Titles.EarnsOG(END - 3 * DAY, END - 2 * DAY, END) == false and Titles.EarnsOG(END - 2 * DAY, END - 2 * DAY, END) == true, "E7 avec OG_StartUnix (la sortie) : un profil d'avant la sortie n'a pas OG")
	check(Titles.EarnsOG(END - DAY, 0 / 0, END) == true, "E8 début illisible : fin − 7 jours")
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
	local created = {}
	local w = { Players = Players, data = data, created = created, equip = equipRemote, loaded = loaded, groupCalls = 0, configCalls = 0, logs = {} }
	-- Clés ConfigService : w.config (table clé → valeur), ou "fail" (GetConfigAsync en erreur).
	w.config = opts.config or {}
	local ConfigService = {}
	function ConfigService:GetConfigAsync()
		w.configCalls += 1
		if w.config == "fail" then
			error("HTTP 503")
		end
		local snapshot = {}
		function snapshot:GetValue(key)
			return w.config[key]
		end
		return snapshot
	end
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
			CreatedAt = function(p)
				return if data[p] then created[p] else nil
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
				elseif s == "ConfigService" then
					return ConfigService
				end
				error("service inconnu " .. s)
			end,
		},
		Enum = { CreatorType = { Group = "Group", User = "User" } },
		task = {
			spawn = function(f, ...)
				if opts.stopOnWait then
					pcall(f, ...) -- boucle de Start : arrêtée au premier task.wait
				else
					f(...)
				end
			end,
			wait = function()
				if opts.stopOnWait then
					w.waits = (w.waits or 0) + 1
					error("stop")
				end
			end,
		},
		warn = function(m)
			table.insert(w.logs, m)
		end,
		print = function(m)
			table.insert(w.logs, m)
		end,
	}, { __index = _G })
	w.svc = load("src/server/Services/PlayerTitleService.luau", env)
	-- createdAt : date de création du profil (ProfileCreateTime) ; og : champ TitleOG sauvegardé (gabarit : false).
	function w.join(userId, saved, createdAt, og)
		local p = node("Player", "P" .. userId, Players)
		p.UserId = userId
		data[p] = if saved == false then nil else { Title = saved or "", TitleOG = og == true }
		created[p] = createdAt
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

do -- 3b. Owner (les deux comptes), choix sauvegardé
	local w = world({ on = ON, groups = { [21] = { { Id = GROUP, Rank = 255, Role = "Owner" } }, [296770611] = { { Id = GROUP, Rank = 200, Role = "Dev" } } } })
	w.svc.Init()
	local p = w.join(296770611, "Owner")
	check(p:GetAttribute("TitlesOwned") == "Owner" and p:GetAttribute("PlayerTitle") == "Owner", "S12 IRONIX01 : Owner, titre sauvegardé montré à l'arrivée")
	local c = w.join(5011925897)
	check(c:GetAttribute("TitlesOwned") == "Owner" and c:GetAttribute("PlayerTitle") == nil, "S12b charmentvideo : Owner possédé, rien montré tant qu'il ne le choisit pas")
	local d = w.join(21, "Owner") -- propriétaire du groupe (rang 255), mais pas un des deux comptes
	check(d:GetAttribute("TitlesOwned") == nil and d:GetAttribute("PlayerTitle") == nil, "S13 autre compte de rang 255 : pas Owner, titre sauvegardé pas montré")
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
	local q = w.join(51, "", END - 3600)
	w.config.OG_EndUnix = END
	w.svc.RefreshOG()
	check(w.configCalls == 0 and w.data[q].TitleOG == false, "S26 coupé : clés OG jamais lues, TitleOG pas écrit")
end

do -- 3f. OG : la première semaine après la sortie, gardé pour toujours
	local w = world({ on = ON, config = { OG_EndUnix = END } })
	w.svc.Init()
	local early = w.join(60, "", END - 3600) -- arrivé avant la lecture des clés
	check(w.data[early].TitleOG == false and early:GetAttribute("TitlesOwned") == nil, "O1 clés pas encore lues : rien")
	w.svc.RefreshOG()
	check(w.configCalls == 1 and w.data[early].TitleOG == true, "O2 relecture des clés : profil créé dans la fenêtre, TitleOG sauvegardé")
	check(early:GetAttribute("TitlesOwned") == "OG" and early:GetAttribute("PlayerTitle") == nil, "O3 OG possédé tout de suite, rien montré tant qu'il ne le choisit pas")
	check(w.svc.Equip(early, "OG") == true and early:GetAttribute("PlayerTitle") == "OG" and w.data[early].Title == "OG", "O4 OG se choisit")
	local p = w.join(61, "", END - 2 * DAY) -- clés déjà lues : gagné au chargement du profil
	check(w.data[p].TitleOG == true and p:GetAttribute("TitlesOwned") == "OG", "O5 profil créé pendant la fenêtre : OG au chargement")
	local late = w.join(62, "", END + 60)
	check(w.data[late].TitleOG == false and late:GetAttribute("TitlesOwned") == nil, "O6 profil créé après la fin : pas OG")
	local old = w.join(63, "", END - 30 * DAY) -- testeur venu avant la sortie, qui revient pendant la fenêtre
	check(w.data[old].TitleOG == false and old:GetAttribute("TitlesOwned") == nil, "O7 profil créé avant la fenêtre : pas OG en se connectant pendant (V0)")
	local unknown = w.join(64, "", nil)
	check(w.data[unknown].TitleOG == false, "O8 date de création absente : pas OG")
	local owner = w.join(296770611, "", END - 3600)
	check(owner:GetAttribute("TitlesOwned") == "Owner,OG", "O9 Owner et OG se cumulent")
	-- La fenêtre se ferme, puis la clé est retirée : OG reste
	w.config = {}
	w.svc.RefreshOG()
	check(w.data[early].TitleOG == true and w.data[p].TitleOG == true and early:GetAttribute("PlayerTitle") == "OG", "O10 clé retirée : OG gardé (profils déjà là)")
	local back = w.join(65, "OG", END - 30 * DAY, true) -- revient après la fin, OG sauvegardé
	check(back:GetAttribute("TitlesOwned") == "OG" and back:GetAttribute("PlayerTitle") == "OG", "O11 après la fin : OG sauvegardé gardé et montré")
	local fresh = w.join(66, "", END - 3600) -- clé absente : personne
	check(w.data[fresh].TitleOG == false and fresh:GetAttribute("TitlesOwned") == nil, "O12 clé absente : personne ne gagne OG")
	-- ConfigService en erreur : la fenêtre d'avant reste
	w.config = { OG_EndUnix = END }
	w.svc.RefreshOG()
	w.config = "fail"
	w.svc.RefreshOG()
	check(w.data[fresh].TitleOG == true, "O13 clé reposée : le profil créé dans la fenêtre gagne OG à la relecture")
	local after = w.join(67, "", END - 60)
	check(w.data[after].TitleOG == true, "O14 ConfigService en erreur : fenêtre d'avant gardée")
	-- Clé de début : la sortie
	w.config = { OG_EndUnix = END, OG_StartUnix = END - 2 * DAY }
	w.svc.RefreshOG()
	local pre = w.join(68, "", END - 3 * DAY)
	local post = w.join(69, "", END - DAY)
	check(w.data[pre].TitleOG == false and w.data[post].TitleOG == true, "O15 OG_StartUnix : profil d'avant la sortie pas OG, d'après OG")
	-- Clé 0 : personne, mais OG gagné gardé
	w.config = { OG_EndUnix = 0 }
	w.svc.RefreshOG()
	local zero = w.join(70, "", END - 3600)
	check(w.data[zero].TitleOG == false and w.data[post].TitleOG == true, "O16 clé à 0 : personne de plus, OG gagné gardé")
end

do -- 3g. Studio et boucle de Start
	local w = world({ on = ON, studio = true, config = { OG_EndUnix = END }, stopOnWait = true })
	w.svc.Init()
	w.svc.Start()
	check(w.configCalls == 1 and w.waits == 1, "O17 Start : clés lues une fois, puis attente de OGRefreshSeconds")
	local p = w.join(80, "", END - 3600)
	check(w.data[p].TitleOG == true and p:GetAttribute("TitlesOwned") == "Owner,OG,Tester", "O18 Studio : OG gagné et sauvegardé aussi (clé du jeu), les trois titres montrés")
end

do -- 3i. Republish (11/12, Features.DailyJ2OGTitle : TitleOG noté par RewardService au jour 2 des récompenses)
	local w = world({ on = ON })
	w.svc.Init()
	local p = w.join(90, "")
	check(p:GetAttribute("TitlesOwned") == nil, "R1 profil sans OG : aucun titre")
	w.data[p].TitleOG = true
	local calls = w.groupCalls
	w.svc.Republish(p)
	check(p:GetAttribute("TitlesOwned") == "OG" and w.groupCalls == calls, "R2 Republish : OG possédé tout de suite, sans relire le groupe")
	check(w.svc.Equip(p, "OG") == true and p:GetAttribute("PlayerTitle") == "OG", "R3 OG du jour 2 se choisit")
	local off = world({ on = false })
	off.svc.Init()
	local q = off.join(91, "")
	off.data[q].TitleOG = true
	off.svc.Republish(q)
	check(q:GetAttribute("TitlesOwned") == nil and off.data[q].TitleOG == true, "R4 coupé : Republish ne fait rien, TitleOG gardé")
end

-- 3h. DataService.CreatedAt (vraie fonction) : date de création du profil ProfileStore, jamais l'heure d'arrivée
do
	local ds = readFile("src/server/Services/DataService.luau")
	local body = string.match(ds, "\n(function DataService%.CreatedAt.-\nend)\n")
	check(body ~= nil, "D1 DataService.CreatedAt présent")
	if body then
		local profiles = {}
		local env = setmetatable({ profiles = profiles, DataService = {} }, { __index = _G })
		local fn = assert(loadstring(body, "=CreatedAt"))
		setfenv(fn, env)
		fn()
		local function profile(first, active)
			return { FirstSessionTime = first, IsActive = function()
				return active
			end }
		end
		profiles.a = profile(END - 3600, true)
		profiles.b = profile(0, true)
		profiles.c = profile(END - 3600, false)
		profiles.d = profile(nil, true)
		local f = env.DataService.CreatedAt
		check(f("a") == END - 3600, "D2 FirstSessionTime (ProfileCreateTime) rendu")
		check(f("b") == nil and f("d") == nil, "D3 date 0 ou absente : nil")
		check(f("c") == nil and f("z") == nil, "D4 profil inactif ou absent : nil")
	end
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
	-- 11/12 : d'autres remotes sont ajoutés en fin de liste après lui (SendFeedback, FeedbackResult) : il reste dans les derniers.
	local tail = {}
	for index = math.max(1, #defs.List - 2), #defs.List do tail[defs.List[index].Name] = true end
	check(tail.EquipTitle == true, "C4 ajouté en fin de liste")
	local feat = readFile("src/shared/Config/Features.luau")
	check(string.find(feat, "\tPlayerTitles = false,", 1, true) ~= nil and string.find(feat, "\tPlayerTitlesDev = true,", 1, true) ~= nil, "C5 interrupteurs : PROD faux, DEV vrai")
	local ds = readFile("src/server/Services/DataService.luau")
	check(string.find(ds, '\tTitle = "",', 1, true) ~= nil and string.find(ds, "local CURRENT_VERSION = 8", 1, true) ~= nil, "C6 gabarit : Title = \"\", version inchangée")
	check(string.find(ds, "\tTitleOG = false,", 1, true) ~= nil, "C6b gabarit : TitleOG = false (OG gardé pour toujours une fois gagné)")
	local ui = readFile("src/shared/Contract/UI.luau")
	check(string.find(ui, 'Name = "BB_PlayerTag"', 1, true) ~= nil and string.find(ui, '"Tag.TitleLabel"', 1, true) ~= nil and string.find(ui, '"TitlesSection.Cards.Template"', 1, true) ~= nil, "C7 contrat : BB_PlayerTag et TitlesSection")
	local inv = readFile("src/client/Controllers/InventoryController.luau")
	check(string.find(inv, 'net.Client.EquipTitle:Fire(id)', 1, true) ~= nil, "C8 l'inventaire envoie un Id (le serveur décide)")
	local ctl = readFile("src/client/Controllers/PlayerTitleController.luau")
	check(string.find(ctl, "DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None", 1, true) ~= nil and string.find(ctl, 'LiveFeatures.On("PlayerTitles")', 1, true) ~= nil, "C9 contrôleur : nom de Roblox caché, derrière l'interrupteur")
end

print(string.format("banc l741 : %d vérification(s), %d échec(s)", checks, fails))
