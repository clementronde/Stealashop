--!nocheck
-- Banc decompte. SCENARIO et SOURCES posés par run.sh. Attendus écrits à la main : décompte de 60 s, heure ronde visée à moins de
-- 300 s, 240 s entre deux passages, annonces à 30 et 10 s, 5 dernières secondes une par une, 6 salves toutes les 5 s, pluie de 300 s.

local MUTANT = string.match(SCENARIO, "^mut%-(.+)$")
local ON = SCENARIO ~= "off" and MUTANT ~= "coupe"
local checks, fails = 0, 0
local function check(cond, label)
	checks += 1
	if not cond then
		fails += 1
		print("ÉCHEC : " .. label)
	end
end
local function patch(key, from, to)
	local source = SOURCES[key]
	local at, stop = string.find(source, from, 1, true)
	assert(at, `patch introuvable dans {key} : {from}`)
	assert(string.find(source, from, stop + 1, true) == nil, `patch pas unique dans {key} : {from}`)
	SOURCES[key] = string.sub(source, 1, at - 1) .. to .. string.sub(source, stop + 1)
end

local SERVICE, TITLE, RAIN, TITLES, EVENTS, FEATURES =
	"server/Services/CountdownService", "server/Services/PlayerTitleService", "server/Services/ItemRainService", "shared/Config/Titles", "shared/Config/LiveEvents", "shared/Config/Features"
if SCENARIO == "off" then
	check(string.find(SOURCES[FEATURES], "\tCelebrationCountdown = false,", 1, true) ~= nil and string.find(SOURCES[FEATURES], "\tCelebrationCountdownDev = true,", 1, true) ~= nil, "éteint en PROD, allumé au DEV dans le fichier (Cantin 23/12)")
elseif ON then
	patch(FEATURES, "\tCelebrationCountdown = false,", "\tCelebrationCountdown = true,")
end
local MUTANTS = {
	encours = { { SERVICE, "	if run ~= nil then\n		return false, MESSAGES.Running\n	end\n", "" } },
	ecart = { { SERVICE, "< Countdown.PassageGap", "< 0" } },
	presents = { { SERVICE, "	run = current\n", "	run = current\n	for _, player in Players:GetPlayers() do owed[player] = true end\n" } }, -- titre dès le départ
	parti = { { SERVICE, "		owed[player] = nil\n	end)", "	end)" } },
	tard = { { SERVICE, "	if next(owed) ~= nil then\n		payTitles()\n	end\n", "" } },
	unefois = { { SERVICE, "		return true -- déjà gagné à un autre passage\n", "" } },
	choix = { { SERVICE, 'if Titles.Sanitize(data.Title) == "" then', "if true then" } },
	garde = { { TITLE, "eventTitles((data :: any).TitlesGranted) -- L-856", "nil -- L-856" } },
	don = { { TITLES, "Weekly = true, Event = true })", "Event = true })" } },
	arret = { { SERVICE, "elseif current.Live and not holdsEvent() then", "elseif false then" } },
	repart = { { SERVICE, "			stopped[current.ZeroAt] = true\n", "" } },
	heure = { { SERVICE, "return if round - t <= Countdown.SnapWithin then round else t + Countdown.Seconds", "return t + Countdown.Seconds" } },
	cle = { { SERVICE, "if t < at and at - t <= Countdown.Seconds and", "if t < at and" } },
	pluie = { { SERVICE, "return nextDuration or baseDuration(format)", "return baseDuration(format)" } },
	nuit = { { RAIN, "if ItemRain.PauseAtNight and NightCycleService.IsNight() and Workspace:GetAttribute(\"NightStreetOpen\") ~= true then", "if false then" } },
	autre = { { SERVICE, "	current.Live = launchFor(Countdown.EventId, left)\n", "	current.Live = launchFor(Countdown.EventId, left)\n	if not current.Live then run = nil return false, '' end\n" } },
	coupe = { { EVENTS, 'if (require(script.Parent.Parent.LiveFeatures) :: any).On("CelebrationCountdown") ~= true then', "if false then" } },
}
if MUTANT then
	for _, one in (assert(MUTANTS[MUTANT], "mutant inconnu")) do
		patch(table.unpack(one))
	end
end

-- Faux Roblox -------------------------------------------------------------------------------------------------------

local Vec = {}
Vec.__index = function(v, k)
	return if k == "Magnitude" then math.sqrt(v.X ^ 2 + v.Y ^ 2 + v.Z ^ 2) else nil
end
local function vec(x, y, z)
	return setmetatable({ X = x or 0, Y = y or 0, Z = z or 0 }, Vec)
end
Vec.__add = function(a, b)
	return vec(a.X + b.X, a.Y + b.Y, a.Z + b.Z)
end
Vec.__sub = function(a, b)
	return vec(a.X - b.X, a.Y - b.Y, a.Z - b.Z)
end
local Frame = {}
Frame.__index = Frame
local function frame(x, y, z)
	return setmetatable({ Position = vec(x, y, z) }, Frame)
end
Frame.__mul = function(a, b)
	local p = a.Position + b.Position
	return frame(p.X, p.Y, p.Z)
end
function Frame:PointToWorldSpace(v)
	return self.Position + v
end

local Node = {}
Node.__index = function(n, k)
	local method = rawget(Node, k)
	if method ~= nil then
		return method
	end
	for _, child in rawget(n, "kids") do
		if child.Name == k then
			return child
		end
	end
	return nil
end
local function node(class, name, parent, props)
	local n = setmetatable({ ClassName = class, Name = name, Parent = parent, kids = {}, attrs = {} }, Node)
	for key, value in props or {} do
		rawset(n, key, value)
	end
	if parent then
		table.insert(parent.kids, n)
	end
	return n
end
function Node:FindFirstChild(name)
	for _, child in self.kids do
		if child.Name == name then
			return child
		end
	end
	return nil
end
Node.WaitForChild = Node.FindFirstChild
function Node:GetAttribute(a)
	return self.attrs[a]
end
function Node:SetAttribute(a, v)
	self.attrs[a] = v
end
function Node:IsA(class)
	return self.ClassName == class or (class == "BasePart" and self.ClassName == "Part") or (class == "PVInstance" and self.ClassName == "Model")
end
function Node:IsDescendantOf(other)
	local at = self.Parent
	while at do
		if at == other then
			return true
		end
		at = at.Parent
	end
	return false
end
function Node:GetDescendants()
	local list = {}
	for _, child in self.kids do
		table.insert(list, child)
		for _, deeper in child:GetDescendants() do
			table.insert(list, deeper)
		end
	end
	return list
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

-- Un serveur neuf : opts = { at (heure unix), config (valeur de la clé), configBroken, features } --------------------------------
local function world(opts)
	local W = { t = 0, at = opts.at, night = false, config = opts.config, configBroken = opts.configBroken, players = {}, profiles = {}, notifies = {}, says = {}, fireworks = {}, drops = 0, warns = {} }
	local threads = {}
	local function resume(co, ...)
		local ok, waited = coroutine.resume(co, ...)
		assert(ok, `tâche en erreur : {waited}`)
		if coroutine.status(co) ~= "dead" then
			table.insert(threads, { co = co, at = W.t + math.max(waited or 0, 1 / 60) })
		end
	end
	local task = {
		wait = function(s)
			coroutine.yield(s or 0)
			return s
		end,
		spawn = function(fn, ...)
			resume(coroutine.create(fn), ...)
		end,
	}
	function W.advance(seconds)
		local goal = W.t + seconds
		while true do
			local best = nil
			for index, thread in threads do
				if thread.at <= goal and (best == nil or thread.at < threads[best].at) then
					best = index
				end
			end
			if best == nil then
				break
			end
			local thread = table.remove(threads, best)
			W.t = math.max(W.t, thread.at)
			resume(thread.co)
		end
		W.t = goal
	end
	function W.now()
		return W.at + W.t
	end

	local Workspace = node("Workspace", "Workspace")
	rawset(Workspace, "GetServerTimeNow", function()
		return W.now()
	end)
	local street = node("Part", "Street", Workspace, { Size = vec(400, 1, 400), CFrame = frame(500, 0, 0), Position = vec(500, 0, 0), Transparency = 0 })
	rawset(Workspace, "Raycast", function(_, origin)
		return { Instance = street, Position = vec(origin.X, 0.5, origin.Z), Normal = vec(0, 1, 0) }
	end)
	local store = node("Model", "STORE_Z1_A", Workspace, { GetPivot = function()
		return frame(500, 0, 0)
	end })
	store:SetAttribute("Zone", 1)

	local Players = node("Players", "Players")
	rawset(Players, "PlayerAdded", signal())
	rawset(Players, "PlayerRemoving", signal())
	rawset(Players, "GetPlayers", function()
		return table.clone(W.players)
	end)
	local loaded = signal()
	local services = {
		Players = Players,
		Workspace = Workspace,
		RunService = { IsStudio = function() return false end },
		CollectionService = { GetTagged = function(_, tag) return if tag == "NPCStore" then { store } else {} end },
		GroupService = { GetGroupsAsync = function() return {} end },
		ConfigService = {
			GetConfigAsync = function()
				W.reads = (W.reads or 0) + 1
				if W.configBroken then
					error("ConfigService en panne")
				end
				return { GetValue = function(_, key)
					return if key == "Countdown_UnixTimes" then W.config else nil
				end }
			end,
		},
	}
	local Shared = node("Folder", "Shared")
	services.ReplicatedStorage = { Shared = Shared }
	local config, netF, types, servicesF = node("Folder", "Config", Shared), node("Folder", "Net", Shared), node("Folder", "Types", Shared), node("Folder", "Services")
	local game = { GetService = function(_, name)
		return assert(services[name], `service {name}`)
	end, CreatorType = "User", CreatorId = 0 }

	local cache = {}
	local stubs = {}
	local env
	local function load(holder, key)
		local fn = assert(loadstring(SOURCES[key], "=" .. key))
		setfenv(fn, setmetatable({ script = holder }, { __index = env }))
		return fn()
	end
	env = setmetatable({
		game = game,
		task = task,
		Vector3 = { new = vec },
		CFrame = { new = frame },
		Color3 = { fromRGB = function() return {} end, fromHex = function() return {} end, new = function() return {} end },
		Enum = setmetatable({}, { __index = function(_, k)
			return setmetatable({}, { __index = function(_, v)
				return `{k}.{v}`
			end })
		end }),
		Random = { new = function()
			return { NextNumber = function(_, a, b)
				return if a then a + (b - a) * math.random() else math.random()
			end }
		end },
		RaycastParams = { new = function() return {} end },
		os = { clock = function() return W.t end, time = function() return math.floor(W.now()) end, date = os.date },
		print = function() end,
		warn = function(...)
			table.insert(W.warns, table.concat({ ... }, " "))
		end,
		require = function(holder)
			assert(holder ~= nil, "require(nil)")
			if cache[holder] == nil then
				cache[holder] = { if stubs[holder.Name] then stubs[holder.Name] else load(holder, assert(holder.key, `module sans source : {holder.Name}`)) }
			end
			return cache[holder][1]
		end,
	}, { __index = _G })

	local function real(parent, key)
		return node("ModuleScript", string.match(key, "[^/]+$"), parent, { key = key })
	end
	local function stub(parent, name, value)
		stubs[name] = value
		return node("ModuleScript", name, parent)
	end
	for _, name in { "Countdown", "DeepFreeze", "Features", "ItemRain", "LiveEvents", "Titles" } do
		real(config, "shared/Config/" .. name)
	end
	stub(config, "ProductIds", { IsDev = false })
	stub(config, "Admin", { GroupId = 0 })
	stub(config, "Zones", { {}, {}, {}, {}, {}, {} })
	stub(types, "Carry", {})
	stub(Shared, "ClientMotion", {})
	stub(Shared, "SafeZone", { Contains = function() return false end })
	stub(Shared, "LiveFeatures", { On = function(name)
		if name == "ItemRainGround" then
			return false -- la rue « Street » du faux monde suffit
		end
		return env.require(config.Features)[name] == true
	end })
	stub(Shared, "Announce", { send = function(message, detail, _icon, _plain, _except, hold)
		assert(#message <= 400 and #(detail or "") <= 120 and (hold == nil or (hold >= 0 and hold <= 30)), "annonce hors du contrat Net")
		table.insert(W.says, { At = W.now(), Text = message, Detail = detail or "" })
	end })
	local function remote(list)
		return {
			Fire = function(_, player, message)
				table.insert(list, { At = W.now(), To = player, Text = message })
			end,
			FireAll = function(_, message)
				table.insert(list, { At = W.now(), Text = message })
			end,
			Connect = function() end,
		}
	end
	stub(netF, "Net", { Server = { Notify = remote(W.notifies), Fireworks = remote(W.fireworks), EquipTitle = remote({}) } })
	for _, name in { "CountdownService", "EventService", "ItemRainService", "PlayerTitleService" } do
		real(servicesF, "server/Services/" .. name)
	end
	stub(servicesF, "DataService", {
		Get = function(player)
			return W.profiles[player]
		end,
		OnProfileLoaded = function(fn)
			loaded:Connect(fn)
		end,
	})
	local one = function() return 1 end
	stub(servicesF, "DisplayService", { GetIncomeMultiplier = one })
	stub(servicesF, "MonetizationService", { GetTemporaryIncomeMultiplier = one, HasPass = function() return false end })
	stub(servicesF, "TrainingService", { GetGainMultiplier = one })
	stub(servicesF, "TelemetryService", { LogEvent = function() end })
	stub(servicesF, "AdminTitlesService", { On = function() return true end, Owned = function() return {} end })
	stub(servicesF, "NightCycleService", { IsNight = function() return W.night end, IsInCorridor = function() return true end })
	stub(servicesF, "StoreHeistService", { DrawForZone = function() return { ItemId = "Cup", Rarity = "Common" }, 1 end })
	stub(servicesF, "CarryService", {
		OnCarryStarted = function() end,
		OnCarryEnded = function() end,
		GetDrop = function() return nil end,
		PlaceItemDrop = function()
			W.drops += 1
			return `d{W.drops}`, nil
		end,
	})

	function W.load(player, profile)
		W.profiles[player] = profile
		loaded:Fire(player)
	end
	function W.join(name, profile) -- profile = false : pas encore chargé
		local player = node("Player", name, nil, { UserId = 1000 + #name * 7 + string.byte(name) })
		rawset(player, "Parent", Players)
		table.insert(W.players, player)
		Players.PlayerAdded:Fire(player)
		if profile ~= false then
			W.load(player, profile or { Money = 500, Title = "" })
		end
		return player
	end
	function W.leave(player)
		table.remove(W.players, table.find(W.players, player))
		Players.PlayerRemoving:Fire(player)
		rawset(player, "Parent", nil)
	end
	function W.live()
		return Workspace:GetAttribute("LiveEvent")
	end
	function W.endsAt()
		return Workspace:GetAttribute("LiveEventEndsAt")
	end
	function W.said(text)
		local n = 0
		for _, one in W.says do
			if string.find(one.Text, text, 1, true) then
				n += 1
			end
		end
		return n
	end
	function W.told(text, player)
		local n = 0
		for _, one in W.notifies do
			if string.find(one.Text, text, 1, true) and (player == nil or one.To == player) then
				n += 1
			end
		end
		return n
	end
	function W.titles(player) -- « A,B » du profil
		local data = W.profiles[player]
		return if data and data.TitlesGranted then table.concat(data.TitlesGranted, ",") else ""
	end
	W.Events, W.Rain, W.Title, W.Count = env.require(servicesF.EventService), env.require(servicesF.ItemRainService), env.require(servicesF.PlayerTitleService), env.require(servicesF.CountdownService)
	W.LiveEvents, W.Titles, W.Settings = env.require(config.LiveEvents), env.require(config.Titles), env.require(config.Countdown)
	local order = { W.Count, W.Events, W.Rain, W.Title } -- ordre du Loader : Priority égale, puis nom
	for _, service in order do
		service.Init()
	end
	for _, service in order do
		task.spawn(service.Start)
	end
	return W
end

-- Le 31/12/2026 : minuit de Paris = 23 h UTC, de New York = 5 h UTC le 1er, de Los Angeles = 8 h UTC le 1er.
local PARIS, NEW_YORK, LOS_ANGELES = 1798758000, 1798779600, 1798790400
local SATURDAY = 1798902000 -- samedi 02/01/2027, 16 h de Paris : rendez-vous et MAJ
local EVENING = PARIS - 6 * 3600 + 600 -- loin d'une heure ronde

if not ON then
	local W = world({ at = PARIS - 90, config = `{PARIS}` })
	local ada = W.join("Ada", { Money = 500, Title = "OG", TitleOG = true })
	W.advance(1)
	check(W.LiveEvents.ById.Countdown == nil and W.LiveEvents.Pills.Countdown == nil, "coupé : ni format ni pastille")
	check(W.Titles.ById.NewYear == nil, "coupé : pas de titre")
	local ok, message = W.Events.Launch("Countdown", "Bob (1)")
	check(ok == false and message == "Unknown live event.", `coupé : lancement refusé (trouvé {message})`)
	W.advance(180)
	check(W.live() == nil and #W.says == 0 and #W.fireworks == 0 and #W.notifies == 0 and W.drops == 0, "coupé : l'heure réglée passe, rien ne se joue")
	check(W.reads == nil, "coupé : la clé n'est jamais lue")
	local data = W.profiles[ada]
	check(data.TitlesGranted == nil and data.Title == "OG" and data.Money == 500, "coupé : profil intact")
	ok = W.Events.Launch("LuckRush", "Bob (1)")
	check(ok and W.endsAt() - W.now() == 900, "coupé : un autre événement garde sa durée (15 min)")
	check(W.LiveEvents.NextWeeklyStart(PARIS) == SATURDAY, "coupé : heure de la MAJ")
else
	-- 1. Lancé par un admin, loin d'une heure ronde
	local W = world({ at = EVENING })
	local ada, bob = W.join("Ada"), W.join("Bob", { Money = 70, Title = "OG", TitleOG = true })
	W.advance(1)
	local ok, message = W.Events.Launch("Countdown", "Ada (1)")
	check(ok and message == "NEW YEAR countdown: zero in 1:00", `lancé, réponse à l'admin (trouvé {message})`)
	check(W.live() == "Countdown" and math.abs(W.endsAt() - W.now() - 60) < 0.01, "chrono existant : 60 s")
	check(W.said("NEW YEAR IN 1:00") == 1, "annonce du départ")
	for _, who in { "Ada (1)", "Bob (2)", "Ada (1) · all servers" } do
		ok, message = W.Events.Launch("Countdown", who)
		check(ok == false and message == "The countdown is already running.", `deuxième clic refusé (trouvé {message})`)
	end
	ok = W.Events.Launch("ItemRain", "Bob (2)")
	check(ok == false and W.live() == "Countdown", "un autre événement ne prend pas la place")
	W.advance(20)
	local cleo = W.join("Cleo") -- arrivée pendant le décompte
	local dan = W.join("Dan")
	W.advance(35)
	W.leave(dan) -- parti 5 s avant zéro
	check(W.said("NEW YEAR IN 0:30") == 1 and W.said("NEW YEAR IN 0:10") == 1 and #W.says == 3, `annonces à 30 et 10 s (trouvé {#W.says} en tout)`)
	check(#W.fireworks == 0 and W.titles(ada) == "" and W.titles(dan) == "", "rien avant zéro")
	W.advance(4.5)
	for second = 1, 5 do
		check(W.told(`{second}...`) == 1, `dernière seconde {second}`)
	end
	W.advance(1)
	check(W.said("HAPPY NEW YEAR!") == 1, "le mot de zéro")
	check(W.titles(ada) == "NewYear" and W.titles(bob) == "NewYear" and W.titles(cleo) == "NewYear", "titre aux présents, arrivée pendant le décompte comprise")
	check(W.titles(dan) == "", "parti avant zéro : pas de titre")
	check(ada:GetAttribute("PlayerTitle") == "NewYear" and ada:GetAttribute("TitlesOwned") == "NewYear", "montré à qui n'en montrait aucun")
	check(bob:GetAttribute("PlayerTitle") == "OG" and bob:GetAttribute("TitlesOwned") == "OG,NewYear" and W.profiles[bob].Title == "OG", "le titre choisi par Bob reste montré")
	check(W.profiles[ada].Money == 500 and W.profiles[bob].Money == 70, "aucun argent")
	check(W.told("MIDNIGHT CREW", ada) == 1 and W.told("MIDNIGHT CREW", dan) == 0, "titre annoncé à chacun")
	check(W.live() == "ItemRain" and math.abs(W.endsAt() - W.now() - 300) < 1.5, `pluie d'objets de 5 min (trouvé {W.live()})`)
	W.advance(30)
	check(#W.fireworks == 6 and math.abs(W.fireworks[6].At - W.fireworks[1].At - 25) < 0.2, `6 salves en 25 s (trouvé {#W.fireworks})`)
	check(W.drops >= 5, `il pleut (trouvé {W.drops})`)
	ok, message = W.Events.Launch("Countdown", "Bob (2)")
	check(ok == false and message == "This countdown was just played on this server.", `clic en retard refusé (trouvé {message})`)
	check(W.live() == "ItemRain", "la pluie continue")

	-- Nuit pendant la pluie
	W.night = true
	W.advance(1)
	local before = W.drops
	W.advance(60)
	check(W.drops == before and W.live() == "ItemRain", "la nuit : rien ne tombe, l'événement reste")
	W.night = false
	W.advance(11)
	check(W.drops > before, "au jour : la pluie reprend")
	W.advance(220)
	check(W.live() == nil, "fin de la pluie au bout de 5 min")

	-- Le titre est gardé
	ok, message = W.Title.AdminGrant(cleo, "NewYear")
	check(ok == false and message == "Unknown", "GIVE TITLE ne donne pas ce titre")
	W.Title.AdminGrant(ada, "Tester")
	check(W.titles(ada) == "NewYear,Tester", "un don de l'admin s'ajoute")
	W.Title.AdminGrant(ada, nil)
	check(W.titles(ada) == "NewYear" and ada:GetAttribute("TitlesOwned") == "NewYear", `REMOVE TITLE garde le titre de fête (trouvé {W.titles(ada)})`)
	W.Title.AdminClearGranted(bob)
	check(W.titles(bob) == "NewYear" and bob:GetAttribute("PlayerTitle") == "OG", "RESET Titles aussi")
	W.leave(bob)
	local back = W.join("Bobby", { Title = "NewYear", TitlesGranted = { "NewYear" } })
	W.advance(1)
	check(back:GetAttribute("PlayerTitle") == "NewYear", "revenu plus tard : titre toujours là")
	check(back:GetAttribute("TitlesOwned") == "NewYear", "un seul titre")

	-- Deuxième passage à la main
	ok = W.Events.Launch("Countdown", "Ada (1)")
	check(ok, "un autre passage peut partir plus tard")
	W.advance(62)
	check(W.said("HAPPY NEW YEAR!") == 2 and W.titles(ada) == "NewYear" and W.told("MIDNIGHT CREW", ada) == 1, `deuxième passage : pas de deuxième titre (trouvé {W.titles(ada)})`)

	-- 2. Heure exacte
	W = world({ at = PARIS - 250 })
	ada = W.join("Ada")
	ok, message = W.Events.Launch("Countdown", "Ada (1)")
	check(ok and W.endsAt() == PARIS and message == "NEW YEAR countdown: zero in 4:10", `cliqué 4 min 10 avant : vise l'heure ronde (trouvé {message})`)
	W.advance(189)
	check(#W.says == 1, "une seule annonce avant la dernière demi-minute")
	W.advance(60.5)
	check(W.said("HAPPY") == 0 and W.titles(ada) == "", "rien une demi-seconde avant minuit")
	W.advance(1)
	check(W.said("HAPPY") == 1 and W.titles(ada) == "NewYear", "minuit pile")
	W = world({ at = PARIS - 301 })
	W.Events.Launch("Countdown", "Ada (1)")
	check(W.endsAt() == PARIS - 241, "301 s avant : essai ordinaire de 60 s")
	W.advance(242)
	ok = W.Events.Launch("Countdown", "Ada (1)")
	check(ok and W.Count.GetState().ZeroAt == PARIS and W.live() == "ItemRain", "un essai lancé trop tôt (sa pluie tourne encore) ne bloque pas minuit")
	W = world({ at = PARIS - 7 })
	W.Events.Launch("Countdown", "Ada (1)")
	W.advance(7.5)
	check(W.said("HAPPY") == 1 and W.told("5...") == 1, "cliqué 7 s avant : zéro à l'heure quand même")

	-- 3. Trois passages lus à chaud, sans admin
	W = world({ at = PARIS - 200, config = `{LOS_ANGELES}, {PARIS} {NEW_YORK},rien` })
	ada = W.join("Ada")
	W.advance(1)
	local state = W.Count.GetState()
	check(#state.Times == 3 and state.Times[1] == PARIS and state.Times[3] == LOS_ANGELES, "les 3 heures lues, triées")
	W.advance(138)
	check(W.live() == nil and #W.says == 0, "61 s avant : rien")
	W.advance(2)
	check(W.live() == "Countdown" and math.abs(W.endsAt() - PARIS) < 0.01, "60 s avant : le décompte part seul")
	ok = W.Events.Launch("Countdown", "Ada (1)")
	check(ok == false, "un clic en plus ne change rien")
	W.advance(65)
	check(W.said("HAPPY") == 1 and W.live() == "ItemRain", "Paris joué")
	W.config = `{NEW_YORK}` -- Los Angeles retiré à chaud
	local dina = nil
	W.advance(NEW_YORK - W.now() - 10)
	dina = W.join("Dina")
	W.advance(20)
	check(W.said("HAPPY") == 2 and W.titles(dina) == "NewYear" and W.titles(ada) == "NewYear", "New York joué, un seul titre par joueur")
	W.advance(LOS_ANGELES - W.now() + 100)
	check(W.said("HAPPY") == 2, "heure retirée à chaud : pas de passage")

	-- Serveur qui démarre pendant, puis après
	W = world({ at = PARIS - 20, config = `{PARIS}` })
	W.join("Ada")
	W.advance(1)
	check(W.live() == "Countdown" and W.said("NEW YEAR IN 0:20") == 1, "serveur démarré 20 s avant : il rejoint")
	W = world({ at = PARIS + 5, config = `{PARIS}` })
	ada = W.join("Ada")
	W.advance(200)
	check(#W.says == 0 and W.titles(ada) == "", "serveur démarré après zéro : rien")

	-- Clé illisible
	W = world({ at = PARIS - 90, configBroken = true })
	W.advance(130)
	check(#W.says == 0 and #W.warns == 1, `ConfigService en panne : une ligne, rien ne part (trouvé {#W.warns})`)
	check(#W.Count.ParseTimes(nil) == 0 and #W.Count.ParseTimes({}) == 0 and #W.Count.ParseTimes("-5,1e9,nan,12.5,0") == 0, "valeurs fausses ignorées")
	check(W.Count.ParseTimes(PARIS)[1] == PARIS and #W.Count.ParseTimes(`{PARIS},{PARIS}`) == 1, "clé de type nombre lue, doublon retiré")

	-- 4. Arrêt par un admin
	W = world({ at = PARIS - 58, config = `{PARIS}` })
	ada = W.join("Ada")
	W.advance(10)
	check(W.live() == "Countdown", "décompte en route")
	W.Events.Stop("Ada (1)")
	W.advance(1)
	check(W.told("The countdown was cancelled.") == 1 and W.live() == nil, "STOP : annulé, dit à tous, ne repart pas seul")
	ok = W.Events.Launch("Countdown", "Ada (1)")
	check(ok and W.endsAt() == PARIS, "relancé par l'admin : même heure")
	W.Events.Stop("Ada (1)")
	W.advance(120)
	check(W.said("HAPPY") == 0 and #W.fireworks == 0 and W.titles(ada) == "", "annulé : ni feux ni titre")

	-- 5. Avec un autre événement
	W = world({ at = PARIS - 100, config = `{PARIS}` })
	ada = W.join("Ada")
	W.Events.Launch("TrainingWeekend", "Ada (1)")
	local weekend = W.endsAt()
	W.advance(105)
	check(W.said("NEW YEAR IN 1:00") == 1 and W.said("HAPPY") == 1 and W.titles(ada) == "NewYear" and #W.fireworks >= 1, "autre événement en cours : décompte, feux et titre quand même")
	check(W.live() == "TrainingWeekend" and W.endsAt() == weekend and W.drops == 0, "l'autre événement n'est ni arrêté ni raccourci, pas de pluie")
	W = world({ at = SATURDAY - 30, config = `{SATURDAY}` })
	ada = W.join("Ada")
	W.advance(35)
	check(W.live() == "AdminAbuse" and W.endsAt() == SATURDAY + 1800 and W.titles(ada) == "NewYear", `le rendez-vous du samedi part à son heure (trouvé {W.live()})`)

	-- 6. Profil chargé après zéro
	W = world({ at = EVENING })
	local eva, finn = W.join("Eva", false), W.join("Finn", false)
	W.Events.Launch("Countdown", "Eva (1)")
	W.advance(62)
	check(W.Count.GetState().Owed == 2, "présents, profils pas chargés : titres dus")
	W.leave(finn)
	check(W.Count.GetState().Owed == 1, "parti sans profil : plus rien de dû")
	W.load(eva, { Title = "", Money = 3, TitlesGranted = { "Tester", "TitreInconnu" } })
	W.advance(1)
	check(W.titles(eva) == "Tester,TitreInconnu,NewYear" and W.Count.GetState().Owed == 0, `profil chargé ensuite : titre noté, le reste intact (trouvé {W.titles(eva)})`)

	-- 7. Fin de l'année et heure de la MAJ
	check(W.LiveEvents.NextWeeklyStart(PARIS - 60) == SATURDAY and W.LiveEvents.NextWeeklyStart(LOS_ANGELES) == SATURDAY and W.LiveEvents.NextWeeklyStart(SATURDAY) == SATURDAY + 604800, "heure de la MAJ inchangée autour du Nouvel An")
	check(#W.LiveEvents.Weekly == 1 and #W.LiveEvents.Schedule == 0, "Weekly et Schedule pas touchés")
	W.Events.Stop("banc")
	W.Events.Launch("LuckRush", "Ada (1)")
	check(W.endsAt() - W.now() == 900, "les autres événements gardent leur durée")
	W.Events.Stop("banc")
	W.Events.Launch("ItemRain", "Ada (1)")
	check(W.endsAt() - W.now() == 900, "une pluie lancée à la main garde ses 15 min")
end

print(`scénario {SCENARIO} : {checks} vérification(s), {fails} échec(s)`)
