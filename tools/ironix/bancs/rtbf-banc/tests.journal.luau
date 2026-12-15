-- Banc rtbf, partie J (audit du 15/12, droit à l'effacement ; Features.RtbfKeysFix) : vrai AdminService sur le harnais du banc
-- a98, PROD réelle (STUDIO = false, sans Config/GameEnv), faux DataStoreService qui garde les UserIds rendus par UpdateAsync.
-- Contrôle central : aucune clé écrite ne mêle deux joueurs (UserId en champ, ou nom d'un joueur dans un texte) ; une clé qui
-- en porte un s'appelle « User_<UserId> » et porte ce seul UserId. Attentes en littéraux.
local Services = game.Services

-- Temps du banc (comme le banc adminjournal) : os.clock avance seulement quand le banc le dit.
CLOCK = 1000
local realOs = os
os = setmetatable({
	clock = function()
		return CLOCK
	end,
}, { __index = realOs })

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
	local config = ReplicatedStorage.Shared.Config
	for _, name in { "LiveEvents", "Boosts", "Weight", "Tools", "Disguise", "LiveFeatures" } do
		if config:FindFirstChild(name) == nil then
			local m = node("ModuleScript", name, config)
			m._key = "shared/Config/" .. name .. ".luau"
		end
	end
	local itemWeight = node("ModuleScript", "ItemWeight", ReplicatedStorage.Shared)
	itemWeight._key = "shared/ItemWeight.luau"
	local find = node("ModuleScript", "Find", node("Folder", "Contract", ReplicatedStorage.Shared))
	find._value = { inMap = function() return true end }
end
local liveStub = node("ModuleScript", "LiveFeatures", ReplicatedStorage.Shared)
liveStub._value = {
	IsAdmin = function() return false end,
	Get = function() return nil end,
	SetAdminRule = function() end,
	Status = function() return nil end,
	Launch = function() return nil end,
}
ReplicatedStorage.WaitForChild = function(self, name)
	return self._children[name]
end

-- Faux DataStore : copie à chaque lecture et écriture, UserIds rendus par la fonction gardés par clé.
DS = {}
DS_IDS = {}
DS_CALLS = {}
FAIL_NEXT = 0 -- nombre d'UpdateAsync à faire échouer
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
		DS_IDS[name] = DS_IDS[name] or {}
		local data = DS[name]
		return {
			UpdateAsync = function(_, key, fn)
				table.insert(DS_CALLS, { store = name, key = key })
				if FAIL_NEXT > 0 then
					FAIL_NEXT -= 1
					error("écriture refusée (banc)")
				end
				local result, userIds = fn(deepCopy(data[key]))
				if result ~= nil then
					data[key] = deepCopy(result)
					DS_IDS[name][key] = deepCopy(userIds)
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
game.JobId = "job-rtbf"

local ORIGINAL_FEATURES = SOURCES["shared/Config/Features.luau"]
local function boot(rtbf: boolean)
	local text = ORIGINAL_FEATURES
	text = string.gsub(text, "\tAdminProdSafety = %a+", "\tAdminProdSafety = true")
	text = string.gsub(text, "\tAdminDenyLogThrottle = %a+", "\tAdminDenyLogThrottle = true")
	text = string.gsub(text, "\tAdminFeatureLog = %a+", "\tAdminFeatureLog = true")
	text = string.gsub(text, "\tRtbfKeysFix = %a+", "\tRtbfKeysFix = " .. tostring(rtbf))
	text = string.gsub(text, "\tRtbfKeysFixDev = %a+", "\tRtbfKeysFixDev = false")
	SOURCES["shared/Config/Features.luau"] = text
	cache[ReplicatedStorage.Shared.Config.Features] = nil
	cache[ReplicatedStorage.Shared.Config.Admin] = nil
	table.clear(DS_CALLS)
	DS = {}
	DS_IDS = {}
	return loadAdmin()
end

STUDIO = false
RANKS = { Owner = 255, Boss = 255 }
local owner = newPlayer("Owner") -- UserId 1
owner.GetRankInGroupAsync = function() return 255 end
local boss = newPlayer("Boss") -- UserId 2
boss.GetRankInGroupAsync = function() return 255 end
local victim = newPlayer("VictimPlayer") -- UserId 3
local troll = newPlayer("TrollPlayer") -- UserId 4
local ids = { [owner.UserId] = "Owner", [boss.UserId] = "Boss", [victim.UserId] = "VictimPlayer", [troll.UserId] = "TrollPlayer" }
check("J0 UserIds du banc : 1, 2, 3, 4", owner.UserId == 1 and boss.UserId == 2 and victim.UserId == 3 and troll.UserId == 4)

local DAY = os.date("!%Y-%m-%d", os.time())

-- UserIds présents dans une liste de lignes : champs uid et tuid, et noms des joueurs du banc dans by, target, args, msg.
local function people(entries)
	local found = {}
	for _, e in entries do
		for _, field in { "uid", "tuid" } do
			if type(e[field]) == "number" and e[field] ~= 0 then
				found[e[field]] = true
			end
		end
		for _, field in { "by", "target", "args", "msg", "cmd" } do
			if type(e[field]) == "string" then
				for id, name in ids do
					if string.find(e[field], name, 1, true) then
						found[id] = true
					end
				end
			end
		end
	end
	local list = {}
	for id in found do
		table.insert(list, id)
	end
	table.sort(list)
	return list
end

local ITEM = requireShared("Shared.Config.Items").List[1].Id
local function scenario(service)
	fire(owner, "GiveItem", victim, nil, ITEM) -- don à un autre joueur : son nom dans le message
	fire(boss, "GiveItem", owner, nil, "Nope") -- un autre admin, autre clé
	fire(owner, "MegaLuck", owner, nil, "Clear") -- cible = lui-même
	fire(troll, "GiveCash", victim, 1) -- non-admin qui vise un joueur
	service.FlushLog()
end

-- 1. Allumé ------------------------------------------------------------------------------------------------------------------
do
	local service = boot(true)
	scenario(service)
	local store = DS.AdminLog_v1 or {}
	local keys = {}
	for key in store do
		table.insert(keys, key)
	end
	table.sort(keys)
	check("J1 allumé : trois clés écrites (deux admins, le jour)", #keys == 3 and store["User_1"] ~= nil and store["User_2"] ~= nil and store[DAY] ~= nil, table.concat(keys, ","))
	for _, key in keys do
		local who = people(store[key].Entries)
		if key == DAY then
			check("J2 clé du jour " .. key .. " : aucun joueur", #who == 0, table.concat(who, ","))
			check("J3 clé du jour : aucun UserIds posé", DS_IDS.AdminLog_v1[key] == nil)
		else
			local expected = tonumber(string.match(key, "^User_(%d+)$"))
			check("J4 clé " .. key .. " : un seul joueur, celui de la clé", expected ~= nil and #who == 1 and who[1] == expected, table.concat(who, ","))
			local tagged = DS_IDS.AdminLog_v1[key]
			check("J5 clé " .. key .. " : UserIds = { " .. tostring(expected) .. " }", type(tagged) == "table" and #tagged == 1 and tagged[1] == expected)
		end
	end
	local mine = store["User_1"] and store["User_1"].Entries or {}
	check("J6 lignes d'Owner : le don et MegaLuck, dans l'ordre", #mine == 2 and mine[1].cmd == "GiveItem" and mine[2].cmd == "MegaLuck", #mine)
	check("J7 don : ni target ni tuid, nom remplacé, message gardé", mine[1] ~= nil and mine[1].target == nil and mine[1].tuid == nil and mine[1].ok == true
		and string.find(mine[1].msg, "to a player", 1, true) ~= nil and mine[1].by == "Owner" and mine[1].uid == 1, mine[1] and mine[1].msg)
	check("J8 cible = lui-même : target gardée", mine[2] ~= nil and mine[2].tuid == 1 and mine[2].target == "Owner")
	local day = store[DAY] and store[DAY].Entries or {}
	check("J9 tentative de non-admin : une ligne anonyme (commande, refus, message, heure, serveur)", #day == 1 and day[1].na == true and day[1].cmd == "GiveCash"
		and day[1].ok == false and day[1].msg == "Not an admin." and day[1].by == nil and day[1].uid == nil and day[1].args == nil and day[1].job == "job-rtbf"
		and type(day[1].t) == "number", day[1] and day[1].msg)
	local queue = service.PeekLog()
	check("J10 file vidée", #queue == 0, #queue)
	local recent = service.Recent()
	check("J11 onglet LOG de ce serveur : lignes en mémoire intactes (cible gardée)", #recent >= 1 and recent[1].target == "VictimPlayer", #recent)
	-- Clé d'admin pleine : bornée à LogMaxPerKey, les plus anciennes partent.
	local seeded = {}
	for i = 1, 1000 do
		seeded[i] = { t = i, by = "Owner", uid = 1, cmd = "Old", args = "", ok = true, msg = "old", job = "x", env = "PROD" }
	end
	DS.AdminLog_v1["User_1"] = { Entries = seeded, Lost = 0, Trimmed = 0 }
	fire(owner, "MegaLuck", owner, nil, "Clear")
	service.FlushLog()
	local full = DS.AdminLog_v1["User_1"]
	check("J12 clé d'admin bornée à 1000, une retirée comptée", #full.Entries == 1000 and full.Trimmed == 1 and full.Entries[1].t == 2 and full.Entries[1000].cmd == "MegaLuck", #full.Entries)
end

-- 1 bis. Relecture profonde du 15/12 -----------------------------------------------------------------------------------------
local function keyHolds(entries, uid)
	for _, e in entries do
		for _, field in { "args", "msg", "target", "by", "cmd" } do
			if type(e[field]) == "string" and string.find(e[field], tostring(uid), 1, true) then
				return true
			end
		end
		if e.tuid == uid then
			return true
		end
	end
	return false
end
do
	-- J16 : AWARD d'un titre, ancienne forme « Id → UserId du gagnant » (3 = VictimPlayer).
	local service = boot(true)
	service.Note(owner, "AwardTitle", "W → 3", true, "3: weekly title Rich until Monday.")
	service.FlushLog()
	local mine = DS.AdminLog_v1 and DS.AdminLog_v1["User_1"]
	check("J16 AwardTitle : la clé User_1 ne contient pas l'UserId 3 du gagnant (hors uid)", mine ~= nil and #mine.Entries == 1 and not keyHolds(mine.Entries, 3)
		and mine.Entries[1].args == "W" and mine.Entries[1].msg == "a player: weekly title Rich until Monday.", mine and mine.Entries[1].msg)
	-- J17 : un non-admin envoie un nom de joueur comme commande.
	fire(troll, "VictimPlayer", victim, 1)
	service.FlushLog()
	local found = 0
	for key, value in DS.AdminLog_v1 do
		for _, e in value.Entries do
			for _, field in { "cmd", "args", "msg", "by", "target" } do
				if type(e[field]) == "string" and string.find(e[field], "VictimPlayer", 1, true) then
					found += 1
				end
			end
		end
	end
	local day = DS.AdminLog_v1[DAY]
	check("J17 commande inventée par un non-admin : le nom n'apparaît dans aucune clé, commande « ? »", found == 0 and day ~= nil and #day.Entries == 1 and day.Entries[1].cmd == "?", found)
end
do
	-- J18 : premier UpdateAsync en échec, puis vidage suivant : ligne dans User_1, anonymisée, sans perte.
	local service = boot(true)
	fire(owner, "GiveItem", victim, nil, ITEM)
	FAIL_NEXT = 1
	service.FlushLog()
	local queue = service.PeekLog()
	check("J18 échec : rien d'écrit, la ligne reste en file, complète", (DS.AdminLog_v1 == nil or DS.AdminLog_v1["User_1"] == nil) and #queue == 1 and queue[1].tuid == 3, #queue)
	service.FlushLog()
	local mine = DS.AdminLog_v1["User_1"]
	check("J19 vidage suivant : une ligne dans User_1, sans cible ni nom, file vide", mine ~= nil and #mine.Entries == 1 and mine.Entries[1].tuid == nil
		and mine.Entries[1].target == nil and not keyHolds(mine.Entries, 3) and string.find(mine.Entries[1].msg, "VictimPlayer", 1, true) == nil
		and #service.PeekLog() == 0 and DS_IDS.AdminLog_v1["User_1"][1] == 1, mine and #mine.Entries)
end
do
	-- J20 : file pleine, lignes perdues comptées dans la clé du jour, jamais dans celle d'un admin.
	local service = boot(true)
	for _ = 1, 205 do
		fire(owner, "MegaLuck", owner, nil, "Clear")
	end
	local _, lostBefore = service.PeekLog()
	service.FlushLog()
	local mine = DS.AdminLog_v1["User_1"]
	local day = DS.AdminLog_v1[DAY]
	check("J20 5 lignes perdues : Lost = 5 dans la clé du jour (sans ligne), 0 chez l'admin, 200 lignes chez lui", lostBefore == 5 and day ~= nil and day.Lost == 5
		and #day.Entries == 0 and mine ~= nil and mine.Lost == 0 and #mine.Entries == 200, `{lostBefore} {day and day.Lost} {mine and mine.Lost}`)
end

-- 2. Coupé : exactement comme avant (une clé par jour, champs intacts, aucun UserIds) -----------------------------------------
do
	local service = boot(false)
	scenario(service)
	local store = DS.AdminLog_v1 or {}
	local keys = {}
	for key in store do
		table.insert(keys, key)
	end
	check("J13 coupé : une seule clé, celle du jour", #keys == 1 and store[DAY] ~= nil, table.concat(keys, ","))
	local day = store[DAY] and store[DAY].Entries or {}
	check("J14 coupé : quatre lignes d'avant, cible et nom gardés", #day == 4 and day[1].tuid == 3 and day[1].target == "VictimPlayer"
		and string.find(day[1].msg, "VictimPlayer", 1, true) ~= nil and day[4].by == "TrollPlayer" and day[4].uid == 4 and day[4].na == true, #day)
	check("J15 coupé : aucun UserIds posé", DS_IDS.AdminLog_v1[DAY] == nil)
	service.Note(owner, "AwardTitle", "W → 3", true, "3: weekly title Rich until Monday.")
	fire(troll, "VictimPlayer", victim, 1)
	CLOCK += 100
	fire(troll, "VictimPlayer", victim, 1)
	service.FlushLog()
	local last = store[DAY].Entries
	check("J21 coupé : AwardTitle et commande inventée écrits tels quels, comme avant", #last == 6 and last[5].args == "W → 3" and last[6].cmd == "VictimPlayer", #last)
end

print(`banc rtbf J : {CHECKS} vérification(s), {FAILS} échec(s)`)
