-- Banc adminjournal : journal admin (X1), trace de /feature (K4), liste blanche de PROD (X3). PROD simulée par un jeu publié
-- (STUDIO = false, sans Config/GameEnv : « PROD »). Attentes en littéraux, jamais recalculées avec le code testé.
local Services = game.Services
local Shared = ReplicatedStorage.Shared

-- Temps du banc : os.clock avance seulement quand le banc le dit (les sources lisent le global os).
CLOCK = 1000
local realOs = os
os = setmetatable({
	clock = function()
		return CLOCK
	end,
}, { __index = realOs })

-- Bouchons : services de commandes, DataStore, LiveFeatures.
for _, name in { "EventService", "AdminAbuseService", "AdminAnnounceService", "FeedbackService", "NightCycleService", "ArmoredVanService" } do
	if Services:FindFirstChild(name) == nil then
		local stub = node("ModuleScript", name, Services)
		stub._value = {
			Launch = function() return false, "stub" end,
			Stop = function() return false, "stub" end,
			Command = function() return false, "stub" end,
			GetPhase = function() return "Day" end,
			IsActive = function() return false end,
		}
	end
end
local targetStub = node("ModuleScript", "AdminTargetService", Services)
targetStub._value = { Command = function() return true, "target ok" end }
do
	local config = Shared.Config
	for _, name in { "LiveEvents", "Boosts", "Weight", "Tools", "Disguise", "LiveFeatures" } do
		if config:FindFirstChild(name) == nil then
			local m = node("ModuleScript", name, config)
			m._key = "shared/Config/" .. name .. ".luau"
		end
	end
	local itemWeight = node("ModuleScript", "ItemWeight", Shared)
	itemWeight._key = "shared/ItemWeight.luau"
	local find = node("ModuleScript", "Find", node("Folder", "Contract", Shared))
	find._value = { inMap = function() return true end }
end

local liveService = node("ModuleScript", "LiveFeaturesService", Services)
liveService._key = "server/Services/LiveFeaturesService.luau"
SET_CALLS = {}
local liveStub = node("ModuleScript", "LiveFeatures", Shared)
liveStub._value = {
	IsAdmin = function(player)
		return player.Name == "Owner"
	end,
	Get = function(word)
		return if word == "ShopGlassThrow" then true else nil
	end,
	SetAdminRule = function() end,
	SetAdmin = function(player, name, value)
		table.insert(SET_CALLS, { name = name, value = value })
		if name ~= "ShopGlassThrow" then
			return false, "unknown"
		end
		return true, "set"
	end,
	Status = function() return nil end,
	Launch = function() return nil end,
}
ReplicatedStorage.WaitForChild = function(self, name)
	return self._children[name]
end

DS = {}
DS_CALLS = {}
local function deepCopy(value)
	if type(value) ~= "table" then
		return value
	end
	local copy = {}
	for k, v in value do
		copy[k] = deepCopy(v)
	end
	return copy
end
local dataStoreService = {
	GetDataStore = function(_, name)
		DS[name] = DS[name] or {}
		local data = DS[name]
		return {
			UpdateAsync = function(_, key, fn)
				table.insert(DS_CALLS, { store = name, key = key })
				local result = fn(deepCopy(data[key]))
				if result ~= nil then
					data[key] = deepCopy(result)
				end
				return result
			end,
		}
	end,
}
local sss = { GetAttribute = function() return nil end }
local baseGetService = game.GetService
function game.GetService(self, name)
	if name == "DataStoreService" then
		return dataStoreService
	elseif name == "ServerScriptService" then
		return sss
	end
	return baseGetService(self, name)
end
function game.BindToClose() end
game.JobId = "job-banc"

local SAFETY = requireShared("Shared.Config.Admin").ProdSafety
local DAY = realOs.date("!%Y-%m-%d", realOs.time())

-- 22/12 : droit à l'effacement (audit du 15/12, Features.RtbfKeysFix, 4507bd6f, partout depuis le 17/12) : la ligne d'un admin va
-- dans SA clé « User_<UserId> », la tentative d'un non-admin reste dans la clé du jour, anonyme. Les vidages (ON8, FULL, K4 ON7)
-- se jouent dans les deux états : RTBF = false garde les attentes du 13/12. Détail des clés : rtbf-banc.
local RTBF = false
-- Interrupteurs : valeurs du fichier remplacées (Dev coupés : la variante Dev ne compte pas ici).
local function configure(throttle: boolean, featureLog: boolean, exact: boolean, dropFromAllowed: string?)
	local text = SOURCES["shared/Config/Features.luau"]
	text = string.gsub(text, "\tAdminProdSafety = %a+", "\tAdminProdSafety = true")
	text = string.gsub(text, "\tAdminDenyLogThrottle = %a+", "\tAdminDenyLogThrottle = " .. tostring(throttle))
	text = string.gsub(text, "AdminDenyLogThrottleDev = %a+", "AdminDenyLogThrottleDev = false")
	text = string.gsub(text, "\tAdminFeatureLog = %a+", "\tAdminFeatureLog = " .. tostring(featureLog))
	text = string.gsub(text, "AdminFeatureLogDev = %a+", "AdminFeatureLogDev = false")
	text = string.gsub(text, "\tAdminAllowedExact = %a+", "\tAdminAllowedExact = " .. tostring(exact))
	text = string.gsub(text, "AdminAllowedExactDev = %a+", "AdminAllowedExactDev = false")
	local hits
	text, hits = string.gsub(text, "\tRtbfKeysFix = %a+", "\tRtbfKeysFix = " .. tostring(RTBF))
	assert(hits == 1, "RtbfKeysFix introuvable")
	text = string.gsub(text, "RtbfKeysFixDev = %a+", "RtbfKeysFixDev = false")
	SOURCES["shared/Config/Features.luau"] = text
	local admin = SOURCES["shared/Config/Admin.luau"]
	if dropFromAllowed ~= nil then
		-- Le test X3 retire un Id de la liste blanche (copie de la source seulement).
		admin = string.gsub(admin, ', "' .. dropFromAllowed .. '" }', " }", 1)
	end
	SOURCES["shared/Config/Admin.luau"] = admin
	cache[Shared.Config.Features] = nil
	cache[Shared.Config.Admin] = nil
	cache[Shared.Config.LiveFeatures] = nil
	cache[Services.LiveFeaturesService] = nil
end
local ORIGINAL_ADMIN = SOURCES["shared/Config/Admin.luau"]

STUDIO = false
RANKS = { Owner = 255 }
local owner = newPlayer("Owner")
owner.GetRankInGroupAsync = function() return 255 end
local members = {}
local function member(i)
	if members[i] == nil then
		members[i] = newPlayer("Member" .. i)
	end
	return members[i]
end

local function boot(throttle, featureLog, exact, drop)
	SOURCES["shared/Config/Admin.luau"] = ORIGINAL_ADMIN
	configure(throttle, featureLog, exact, drop)
	table.clear(LOGS)
	table.clear(DS_CALLS)
	DS = {}
	CLOCK += 100000 -- les compteurs d'un serveur précédent ne comptent plus
	return loadAdmin()
end
local function countBy(list, fn)
	local n = 0
	for _, e in list do
		if fn(e) then
			n += 1
		end
	end
	return n
end
local function warnsAbout(name)
	return countBy(LOGS, function(l)
		return string.find(l, "WARN", 1, true) == 1 and string.find(l, name .. " (", 1, true) ~= nil and string.find(l, "n'est pas admin", 1, true) ~= nil
	end)
end

-- X1, interrupteur coupé : une ligne par tentative, comme avant ----------------------------------------------------------
do
	local service = boot(false, false, false)
	for _ = 1, 5 do
		fire(member(1), "GiveCash", nil, 1)
	end
	local queue = service.PeekLog()
	check("X1 OFF1 coupé : 5 tentatives, 5 lignes", #queue == 5, #queue)
	check("X1 OFF2 coupé : 5 warn", warnsAbout("Member1") == 5, warnsAbout("Member1"))
end

-- X1, allumé -------------------------------------------------------------------------------------------------------------
do
	local service = boot(true, false, false)
	fire(owner, "GiveCash", nil, 1) -- refusé en PROD mais journalisé : la ligne d'un vrai admin
	for _ = 1, 1200 do
		fire(member(1), "GiveCash", nil, 1)
	end
	local queue = service.PeekLog()
	check("X1 ON1 1200 tentatives du même joueur dans la même minute : 1 ligne de lui + 1 de l'admin", #queue == 2, #queue)
	check("X1 ON2 la ligne de l'admin est la première, intacte", queue[1].by == "Owner" and queue[1].cmd == "GiveCash" and queue[1].ok == false and queue[1].na == nil)
	check("X1 ON3 la ligne du non-admin dit « Not an admin. » sans compteur", queue[2] ~= nil and queue[2].by == "Member1" and queue[2].msg == "Not an admin." and queue[2].na == true, queue[2] and queue[2].msg)
	check("X1 ON4 un seul warn", warnsAbout("Member1") == 1, warnsAbout("Member1"))
	fire(member(2), "GiveCash", nil, 1)
	check("X1 ON5 un autre joueur a sa propre ligne", #service.PeekLog() == 3)
	CLOCK += 61
	fire(member(1), "GiveCash", nil, 1)
	local after = service.PeekLog()
	check("X1 ON6 61 s plus tard : une ligne de plus, qui compte les 1199 passées sous silence", #after == 4 and after[4].msg == "Not an admin. (+1199 more)", after[4] and after[4].msg)
	check("X1 ON7 le non-admin reçoit toujours le même refus (aucun effet, aucune réponse)", DATA[member(1)].Cash == 0 and lastReply()[1] == "GiveCash")
	service.FlushLog()
	local stored = DS[SAFETY.LogStore][DAY]
	check("X1 ON8 vidage : 4 lignes écrites, celle de l'admin en premier", #stored.Entries == 4 and stored.Entries[1].by == "Owner", #stored.Entries)
end

-- X1 ON8, droit à l'effacement allumé : 1 ligne d'admin dans sa clé, les tentatives anonymes dans celle du jour.
do
	RTBF = true
	local service = boot(true, false, false)
	fire(owner, "GiveCash", nil, 1)
	fire(member(1), "GiveCash", nil, 1)
	fire(member(2), "GiveCash", nil, 1)
	service.FlushLog()
	local mine = DS[SAFETY.LogStore]["User_" .. owner.UserId]
	local day = DS[SAFETY.LogStore][DAY]
	check("X1 ON8b RTBF : la ligne de l'admin dans sa clé, seule", mine ~= nil and #mine.Entries == 1 and mine.Entries[1].by == "Owner" and mine.Entries[1].na == nil, mine and #mine.Entries)
	check("X1 ON8c RTBF : 2 tentatives dans la clé du jour, sans nom ni UserId", day ~= nil and #day.Entries == 2
		and countBy(day.Entries, function(e) return e.na == true and e.by == nil and e.uid == nil end) == 2, day and #day.Entries)
	RTBF = false
end

-- X1, clé du jour pleine : les tentatives de non-admins partent avant les lignes des admins ----------------------------------
do
	local service = boot(true, false, false)
	local seeded = {}
	for i = 1, 600 do
		seeded[i] = { cmd = "GiveItem", by = "OtherAdmin", ok = true, n = i }
	end
	for i = 601, 1000 do
		seeded[i] = { cmd = "GiveCash", by = "Stranger", ok = false, na = true, n = i }
	end
	DS[SAFETY.LogStore] = { [DAY] = { Entries = seeded, Lost = 0, Trimmed = 0 } }
	fire(owner, "GiveCash", nil, 1)
	fire(member(3), "GiveCash", nil, 1)
	service.FlushLog()
	local entries = DS[SAFETY.LogStore][DAY].Entries
	check("X1 FULL1 clé du jour toujours bornée à 1000", #entries == 1000, #entries)
	check("X1 FULL2 les 600 lignes d'admins d'un autre serveur et celle d'Owner sont gardées", countBy(entries, function(e) return e.na ~= true end) == 601)
	check("X1 FULL3 les lignes retirées sont des tentatives de non-admins", countBy(entries, function(e) return e.na == true end) == 399)
end

-- La même clé du jour pleine, droit à l'effacement allumé : 1000 + 1 tentative, une tentative retirée (400 restent), les 600
-- lignes d'admins gardées ; la ligne d'Owner est dans sa clé.
do
	RTBF = true
	local service = boot(true, false, false)
	local seeded = {}
	for i = 1, 600 do
		seeded[i] = { cmd = "GiveItem", by = "OtherAdmin", ok = true, n = i }
	end
	for i = 601, 1000 do
		seeded[i] = { cmd = "GiveCash", by = "Stranger", ok = false, na = true, n = i }
	end
	DS[SAFETY.LogStore] = { [DAY] = { Entries = seeded, Lost = 0, Trimmed = 0 } }
	fire(owner, "GiveCash", nil, 1)
	fire(member(3), "GiveCash", nil, 1)
	service.FlushLog()
	local value = DS[SAFETY.LogStore][DAY]
	local mine = DS[SAFETY.LogStore]["User_" .. owner.UserId]
	check("X1 FULL4 RTBF : clé du jour à 1000, une retirée comptée", #value.Entries == 1000 and value.Trimmed == 1, #value.Entries)
	check("X1 FULL5 RTBF : 600 lignes d'admins gardées, 400 tentatives", countBy(value.Entries, function(e) return e.na ~= true end) == 600)
	check("X1 FULL6 RTBF : la ligne d'Owner dans sa clé", mine ~= nil and #mine.Entries == 1 and mine.Entries[1].by == "Owner")
	RTBF = false
end

-- X1, file en mémoire pleine -------------------------------------------------------------------------------------------------
do
	local service = boot(true, false, false)
	fire(owner, "GiveCash", nil, 1)
	for i = 1, 250 do
		fire(member(100 + i), "GiveCash", nil, 1)
	end
	local queue, lost = service.PeekLog()
	check("X1 Q1 file bornée à 200, 51 perdues", #queue == 200 and lost == 51, #queue .. " " .. lost)
	check("X1 Q2 la ligne de l'admin est restée en tête de file", queue[1].by == "Owner", queue[1].by)
end

-- K4 : /feature laisse une ligne au journal ---------------------------------------------------------------------------------------
local function featureLines(service)
	return countBy(service.PeekLog(), function(e) return e.cmd == "Feature" end)
end
do
	local service = boot(false, false, false)
	local live = requireModule(Services.LiveFeaturesService)
	local ok = live.Handle(owner, "/feature ShopGlassThrow off")
	check("K4 OFF1 coupé : la commande passe, aucune ligne au journal", ok == true and featureLines(service) == 0)
end
do
	local service = boot(false, true, false)
	local live = requireModule(Services.LiveFeaturesService)
	table.clear(SET_CALLS)
	local ok = live.Handle(owner, "/feature ShopGlassThrow off")
	local queue = service.PeekLog()
	local line = queue[#queue]
	check("K4 ON1 /feature off : la commande passe et une ligne « Feature » est écrite", ok == true and #SET_CALLS == 1 and line ~= nil and line.cmd == "Feature", line and line.cmd)
	check("K4 ON2 la ligne dit qui, quel interrupteur, quelle valeur", line ~= nil and line.by == "Owner" and line.uid == owner.UserId and line.args == "ShopGlassThrow=false" and line.ok == true, line and line.args)
	live.Handle(owner, "/feature ShopGlassThrow on")
	queue = service.PeekLog()
	check("K4 ON3 valeur on", #queue > 0 and queue[#queue].args == "ShopGlassThrow=true")
	live.Handle(owner, "/feature ShopGlassThrow reset")
	queue = service.PeekLog()
	check("K4 ON4 retour au défaut : « reset »", #queue > 0 and queue[#queue].args == "ShopGlassThrow=reset")
	check("K4 ON5 trois changements, trois lignes", featureLines(service) == 3)
	local refused, _ = live.Handle(owner, "/feature Nope on")
	local status = live.Handle(owner, "/feature")
	local stranger = live.Handle(member(1), "/feature ShopGlassThrow off")
	check("K4 ON6 interrupteur inconnu, état seul, non-admin : aucune ligne de plus", refused == false and status == true and stranger == false and featureLines(service) == 3)
	service.FlushLog()
	local stored = DS[SAFETY.LogStore] and DS[SAFETY.LogStore][DAY]
	check("K4 ON7 vidage : les lignes « Feature » sont dans AdminLog_v1", stored ~= nil and countBy(stored.Entries, function(e) return e.cmd == "Feature" end) == 3)
	RTBF = true
	service = boot(false, true, false)
	live = requireModule(Services.LiveFeaturesService)
	live.Handle(owner, "/feature ShopGlassThrow off")
	service.FlushLog()
	local mine = DS[SAFETY.LogStore] and DS[SAFETY.LogStore]["User_" .. owner.UserId]
	check("K4 ON8 RTBF : la ligne « Feature » dans la clé de l'admin", mine ~= nil and #mine.Entries == 1 and mine.Entries[1].cmd == "Feature" and mine.Entries[1].args == "ShopGlassThrow=false")
	RTBF = false
end

-- X3 : la liste blanche suffit, plus d'exception par section ---------------------------------------------------------------------------
local function targetCommand(id)
	fire(owner, id, owner, nil, "Clear")
	return lastReply()
end
do
	boot(false, false, true)
	for _, id in { "MegaLuck", "MegaLock", "MegaForce", "GiveTitle" } do
		local r = targetCommand(id)
		check("X3 ON1 " .. id .. " listé : passe en PROD", r[1] == id and r[2] == true and r[3] == "target ok", r[3])
	end
	boot(false, false, true, "GiveTitle")
	local r = targetCommand("GiveTitle")
	check("X3 ON2 GiveTitle retiré de la liste, allumé : refusé en PROD", r[2] == false and r[3] == SAFETY.Messages.Refused, r[3])
	r = targetCommand("MegaLuck")
	check("X3 ON3 MegaLuck encore listé : passe", r[2] == true and r[3] == "target ok", r[3])
	boot(false, false, false, "GiveTitle")
	r = targetCommand("GiveTitle")
	check("X3 OFF1 coupé : l'exception de section, GiveTitle passe comme avant", r[2] == true and r[3] == "target ok", r[3])
	boot(false, false, true)
	fire(owner, "GiveCash", nil, 1)
	check("X3 ON4 une commande hors liste reste refusée", lastReply()[2] == false and lastReply()[3] == SAFETY.Messages.Refused)
end

print(`banc adminjournal : {CHECKS} vérification(s), {FAILS} échec(s)`)
