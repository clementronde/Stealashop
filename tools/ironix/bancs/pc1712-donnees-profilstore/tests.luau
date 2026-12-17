-- Banc pc1712-donnees-profilstore (T-636, Cantin 17/12 tard : parcours vérifié par Claude) : voir run.sh.
-- Le VRAI src/server/Packages/ProfileStore.luau (mode « Access », comme un serveur publié ou Studio avec l'accès aux API)
-- tourne sur un faux Roblox minimal : ordonnanceur de task (spawn immédiat, wait, defer, delay), Heartbeat, DataStore en
-- mémoire dont UpdateAsync rend la main une image avant d'appeler la transformation (comme le vrai : la requête part, la
-- valeur revient, puis la transformation tourne), BindToClose capturé puis lancé comme Roblox à l'arrêt du serveur.
-- SOURCES[chemin] = texte (sans \r), VERBOSE : posés par run.sh. Attentes en littéraux.

local checks, fails = 0, 0
local function check(cond: boolean, label: string, detail: any?)
	checks += 1
	if cond then
		if VERBOSE then
			print("ok    " .. label)
		end
	else
		fails += 1
		print("ÉCHEC " .. label .. (if detail ~= nil then " (" .. tostring(detail) .. ")" else ""))
	end
end

------------------------------------------------------------------------------
-- Ordonnanceur (temps simulé)
------------------------------------------------------------------------------
local NOW = 0
local STEP = 1 / 60
local sleeping: { { co: thread, at: number, args: { any }? } } = {}
local deferred: { { co: thread, args: { any } } } = {}
local heartbeat: { (number) -> () } = {}

local function resume(co: thread, ...: any)
	local ok, err = coroutine.resume(co, ...)
	if not ok then
		print("ERREUR dans une tâche : " .. tostring(err))
		fails += 1
	end
end

local function toThread(f: any): thread
	if type(f) == "thread" then
		return f
	end
	return coroutine.create(f)
end

task = {
	spawn = function(f: any, ...: any): thread
		local co = toThread(f)
		resume(co, ...)
		return co
	end,
	defer = function(f: any, ...: any): thread
		local co = toThread(f)
		table.insert(deferred, { co = co, args = table.pack(...) })
		return co
	end,
	delay = function(t: number?, f: any, ...: any): thread
		local co = toThread(f)
		table.insert(sleeping, { co = co, at = NOW + math.max(t or 0, STEP), args = table.pack(...) })
		return co
	end,
	wait = function(t: number?): number
		local co = coroutine.running()
		table.insert(sleeping, { co = co, at = NOW + math.max(t or 0, STEP) })
		coroutine.yield()
		return t or STEP
	end,
}

local function stepOnce()
	NOW += STEP
	for _, f in table.clone(heartbeat) do
		task.spawn(f, STEP)
	end
	local due = {}
	local keep = {}
	for _, s in sleeping do
		if s.at <= NOW + 1e-9 then
			table.insert(due, s)
		else
			table.insert(keep, s)
		end
	end
	sleeping = keep
	for _, s in due do
		if coroutine.status(s.co) == "suspended" then
			if s.args then
				resume(s.co, table.unpack(s.args, 1, s.args.n))
			else
				resume(s.co)
			end
		end
	end
	local d = deferred
	deferred = {}
	for _, s in d do
		if coroutine.status(s.co) == "suspended" then
			resume(s.co, table.unpack(s.args, 1, s.args.n))
		end
	end
end

-- Fait tourner le monde jusqu'à ce que cond() soit vraie, au plus `limit` secondes simulées. Rend le temps passé.
local function runUntil(cond: () -> boolean, limit: number): (boolean, number)
	local start = NOW
	while not cond() do
		if NOW - start > limit then
			return false, NOW - start
		end
		stepOnce()
	end
	return true, NOW - start
end

-- os est en lecture seule dans luau.exe : ProfileStore reçoit un « os » dont clock suit le temps simulé.
local FAKE_OS = setmetatable({ clock = function(): number
	return NOW
end }, { __index = os })

------------------------------------------------------------------------------
-- Faux Roblox
------------------------------------------------------------------------------
local function deepCopy(v: any): any
	if type(v) ~= "table" then
		return v
	end
	local out = {}
	for k, x in v do
		out[deepCopy(k)] = deepCopy(x)
	end
	return out
end

local STORES: { [string]: { [string]: any } } = {}
local LOG: { string } = {} -- ordre des événements : « write:<clé>:<Cash> », « lastsave:<raison> », « sessionend »
local WRITES: { [string]: number } = {}

local function keyInfo(userIds: any)
	return {
		Version = "v",
		CreatedTime = 0,
		UpdatedTime = 0,
		GetUserIds = function()
			return userIds or {}
		end,
		GetMetadata = function()
			return {}
		end,
	}
end

local DataStoreService = {
	GetDataStore = function(_self: any, name: string)
		STORES[name] = STORES[name] or {}
		local store = STORES[name]
		return {
			UpdateAsync = function(_s: any, key: string, transform: any)
				task.wait() -- la requête part ; la transformation tourne à son retour
				local current = deepCopy(store[key])
				local result, userIds = transform(current, if current ~= nil then keyInfo(nil) else nil)
				if result == nil then
					return deepCopy(store[key]), keyInfo(nil)
				end
				store[key] = deepCopy(result)
				WRITES[key] = (WRITES[key] or 0) + 1
				local cash = if type(result.Data) == "table" then result.Data.Cash else nil
				table.insert(LOG, `write:{key}:{tostring(cash)}`)
				return deepCopy(result), keyInfo(userIds)
			end,
			GetAsync = function(_s: any, key: string)
				task.wait()
				return deepCopy(store[key]), keyInfo(nil)
			end,
			SetAsync = function(_s: any, key: string, value: any)
				task.wait()
				store[key] = deepCopy(value)
			end,
		}
	end,
}

local GUID = 0
local CLOSE: { () -> () } = {}
local SERVICES = {
	DataStoreService = DataStoreService,
	MessagingService = {
		SubscribeAsync = function()
			return { Disconnect = function() end }
		end,
		PublishAsync = function() end,
	},
	HttpService = {
		GenerateGUID = function()
			GUID += 1
			return `guid-{GUID}`
		end,
	},
	RunService = {
		IsStudio = function()
			return false
		end,
		Heartbeat = {
			Connect = function(_self: any, f: any)
				table.insert(heartbeat, f)
				return { Disconnect = function() end }
			end,
		},
	},
}
game = {
	PlaceId = 131580149465482,
	JobId = "job-banc",
	GetService = function(_self: any, name: string)
		local s = SERVICES[name]
		assert(s ~= nil, "service absent du faux Roblox : " .. name)
		return s
	end,
	BindToClose = function(_self: any, f: () -> ())
		table.insert(CLOSE, f)
	end,
}
Instance = {
	new = function(className: string)
		assert(className == "DataStoreOptions", "Instance.new " .. className)
		return { SetExperimentalFeatures = function() end }
	end,
}
if typeof == nil then
	typeof = type
end

------------------------------------------------------------------------------
-- Vrai ProfileStore
------------------------------------------------------------------------------
local SRC = SOURCES["server/Packages/ProfileStore.luau"]
assert(type(SRC) == "string", "ProfileStore.luau absent")
local chunk = assert(loadstring("local script, os = ...\n" .. SRC, "ProfileStore"))
local ProfileStore: any
task.spawn(function()
	ProfileStore = (chunk :: any)({ Name = "ProfileStore" }, FAKE_OS)
end)
runUntil(function()
	return ProfileStore ~= nil and #CLOSE >= 1
end, 5)
check(ProfileStore ~= nil and ProfileStore.DataStoreState == "Access", "vrai ProfileStore chargé en mode Access (comme un serveur publié)", ProfileStore and ProfileStore.DataStoreState)
check(#CLOSE == 1, "ProfileStore pose un BindToClose", #CLOSE)

local TEMPLATE = { Cash = 0, Items = {}, Version = 8 }
local Store = ProfileStore.New("PlayerData_banc", TEMPLATE)

local function startSession(key: string): any
	local profile
	local done = false
	task.spawn(function()
		profile = Store:StartSessionAsync(key)
		done = true
	end)
	runUntil(function()
		return done
	end, 30)
	return profile
end

-- Câblage du départ de DataService (src/server/Services/DataService.luau, contrôlé par source plus bas) : profiles[player],
-- runReleasing (écouteurs d'OnProfileReleasing : ici, l'encaissement des plaques), OnLastSave gardé par
-- « profiles[player] == profile », OnSessionEnd qui vide profiles[player], départ normal qui vide avant EndSession.
local profiles: { [string]: any } = {}
local plates: { [string]: number } = {}
local releasedCount: { [string]: number } = {}

local function runReleasing(who: string, profile: any)
	releasedCount[who] = (releasedCount[who] or 0) + 1
	local amount = plates[who] or 0
	plates[who] = 0
	profile.Data.Cash += amount
end

local function join(who: string): any
	local profile = startSession("Player_" .. who)
	assert(profile ~= nil, "session pas ouverte pour " .. who)
	profile:Reconcile()
	profile.OnLastSave:Connect(function(reason: string)
		table.insert(LOG, "lastsave:" .. reason)
		if profiles[who] == profile then
			runReleasing(who, profile)
		end
	end)
	profile.OnSessionEnd:Connect(function()
		table.insert(LOG, "sessionend")
		profiles[who] = nil
	end)
	profiles[who] = profile
	return profile
end

local function normalLeave(who: string)
	local profile = profiles[who]
	if profile == nil then
		return
	end
	runReleasing(who, profile)
	profiles[who] = nil
	profile:EndSession()
end

local function stored(who: string): any
	local s = STORES["PlayerData_banc"]
	return s and s["Player_" .. who]
end

------------------------------------------------------------------------------
-- S1. Arrêt du serveur : plaques pas encaissées, objet rangé, objet très lourd, objet vendu
------------------------------------------------------------------------------
local ada = join("Ada")
check(ada ~= nil and ada.Data.Cash == 0, "S1 Ada : profil neuf chargé (0 $)")
ada.Data.Cash = 1000
ada.Data.Items.heavy = { Id = "Z5_SoucoupeVolante", Weight = 3000000 }
ada.Data.Items.stowed = { Id = "Z1_Carotte", Weight = 12.3 }
ada.Data.Items.sold = { Id = "Z1_Pomme", Weight = 4 }
-- vente au receleur (PawnShopService.sell : objet retiré puis argent versé, même exécution)
ada.Data.Items.sold = nil
ada.Data.Cash += 250
plates.Ada = 4000 -- argent des plaques pas encaissé
-- deuxième joueur, pour l'arrêt avec plusieurs profils
local bob = join("Bob")
bob.Data.Cash = 7
plates.Bob = 3

table.clear(LOG)
local closeDone = false
task.spawn(function()
	CLOSE[1]()
	closeDone = true
end)
local finished, took = runUntil(function()
	return closeDone
end, 60)
check(finished, "S1 BindToClose de ProfileStore se termine", took)
check(took <= 30, "S1 fini en moins de 30 s (limite de Roblox à l'arrêt)", took)
local a = stored("Ada")
check(a ~= nil and a.Data ~= nil and a.Data.Cash == 5250, "S1 solde sauvegardé = 1 000 + 250 (vente) + 4 000 (plaques) = 5 250", a and a.Data and a.Data.Cash)
check(a ~= nil and a.Data.Items.stowed ~= nil and a.Data.Items.stowed.Weight == 12.3, "S1 objet rangé présent dans la sauvegarde")
check(a ~= nil and a.Data.Items.heavy ~= nil and a.Data.Items.heavy.Weight == 3000000, "S1 objet de 3 000 000 kg sauvegardé au même poids", a and a.Data.Items.heavy and a.Data.Items.heavy.Weight)
check(a ~= nil and a.Data.Items.sold == nil, "S1 objet vendu absent de la sauvegarde")
check(a ~= nil and a.MetaData.ActiveSession == nil, "S1 session libérée (un autre serveur peut charger tout de suite)")
local b = stored("Bob")
check(b ~= nil and b.Data.Cash == 10, "S1 2e joueur : 7 + 3 (plaques) = 10", b and b.Data.Cash)
check(releasedCount.Ada == 1 and releasedCount.Bob == 1, "S1 écritures du départ faites une seule fois par joueur", `{releasedCount.Ada} {releasedCount.Bob}`)
-- ordre : OnLastSave (écritures du départ) avant l'écriture du profil
local iLast, iWrite = nil, nil
for i, line in LOG do
	if line == "lastsave:Shutdown" and iLast == nil then
		iLast = i
	end
	if string.sub(line, 1, 17) == "write:Player_Ada:" then
		iWrite = i
	end
end
check(iLast ~= nil and iWrite ~= nil and iLast < iWrite, "S1 OnLastSave « Shutdown » avant l'écriture finale", table.concat(LOG, " "))
check(WRITES.Player_Ada ~= nil and LOG[iWrite or 0] == "write:Player_Ada:5250", "S1 l'écriture finale porte le solde des plaques", LOG[iWrite or 0])

------------------------------------------------------------------------------
-- S2. Relance (nouveau serveur) : tout est là, rien de plus
------------------------------------------------------------------------------
-- Nouveau ProfileStore = nouveau serveur (même DataStore).
CLOSE = {}
heartbeat = {}
local ProfileStore2: any
task.spawn(function()
	ProfileStore2 = (chunk :: any)({ Name = "ProfileStore" }, FAKE_OS)
end)
runUntil(function()
	return ProfileStore2 ~= nil
end, 5)
Store = ProfileStore2.New("PlayerData_banc", TEMPLATE)
local ada2 = join("Ada")
check(ada2 ~= nil and ada2.Data.Cash == 5250, "S2 relance : solde 5 250", ada2 and ada2.Data.Cash)
check(ada2 ~= nil and ada2.Data.Items.heavy.Weight == 3000000 and ada2.Data.Items.stowed ~= nil and ada2.Data.Items.sold == nil,
	"S2 relance : objet lourd au même poids, objet rangé là, objet vendu absent")

------------------------------------------------------------------------------
-- S3. Départ normal : écritures du départ une seule fois (pas de double encaissement)
------------------------------------------------------------------------------
plates.Ada = 500
table.clear(LOG)
releasedCount.Ada = 0
normalLeave("Ada")
runUntil(function()
	return stored("Ada").MetaData.ActiveSession == nil
end, 30)
check(releasedCount.Ada == 1, "S3 départ normal : écritures du départ une seule fois", releasedCount.Ada)
check(stored("Ada").Data.Cash == 5750, "S3 départ normal : 5 250 + 500 = 5 750, pas 6 250", stored("Ada").Data.Cash)
local sawManual = false
for _, line in LOG do
	if line == "lastsave:Manual" then
		sawManual = true
	end
end
check(sawManual, "S3 OnLastSave « Manual » reçu au départ normal (et ignoré : profil déjà rendu)", table.concat(LOG, " "))
-- le BindToClose qui suit (serveur qui s'arrête après le départ) ne réécrit rien
local closeDone2 = false
task.spawn(function()
	CLOSE[1]()
	closeDone2 = true
end)
runUntil(function()
	return closeDone2
end, 60)
check(closeDone2 and stored("Ada").Data.Cash == 5750 and releasedCount.Ada == 1, "S3 arrêt après le départ : rien d'encaissé deux fois", stored("Ada").Data.Cash)

------------------------------------------------------------------------------
-- S4. Contrôles des sources : DataService branche bien ses écritures du départ sur OnLastSave
------------------------------------------------------------------------------
local DS = SOURCES["server/Services/DataService.luau"]
check(type(DS) == "string", "S4 DataService.luau lu")
local function has(text: string): boolean
	return type(DS) == "string" and string.find(DS, text, 1, true) ~= nil
end
check(has("local lastSave = (profile :: any).OnLastSave") and has("if profiles[player] == profile and shutdownCashSafe() then")
	and has("runReleasing(player, profile)"), "S4 DataService : OnLastSave → runReleasing, gardé par profiles[player] == profile")
check(has("profile.OnSessionEnd:Connect(function()\n\t\tprofiles[player] = nil"), "S4 DataService : OnSessionEnd vide profiles[player]")
local rel = string.find(DS, "local function releaseProfile(player: Player)", 1, true)
local relBody = if rel then string.sub(DS, rel, (string.find(DS, "\nend\n", rel, true) or rel) + 4) else ""
local p1 = string.find(relBody, "runReleasing(player, profile)", 1, true)
local p2 = string.find(relBody, "profiles[player] = nil", 1, true)
local p3 = string.find(relBody, "profile:EndSession()", 1, true)
check(p1 ~= nil and p2 ~= nil and p3 ~= nil and p1 < p2 and p2 < p3, "S4 releaseProfile : écritures, puis profiles[player] = nil, puis EndSession")
local F = SOURCES["shared/Config/Features.luau"]
check(type(F) == "string" and string.find(F, "\n\tShutdownCashSafe = true,", 1, true) ~= nil and string.find(F, "\n\tShutdownCashSafeDev = true,", 1, true) ~= nil,
	"S4 Features.ShutdownCashSafe et ShutdownCashSafeDev = true (PROD et DEV)")

print(`{checks} vérification(s), {fails} échec(s)`)
