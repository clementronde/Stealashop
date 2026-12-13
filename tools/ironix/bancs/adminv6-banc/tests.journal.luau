-- Banc adminv6, partie J (L-857 onglet LOG, Features.AdminLogTab) : vrai AdminService, configs réelles, faux Roblox et bouchons du banc
-- a98 (harness.luau), bouchons repris du banc adminv5 (partie A). Jeu publié (STUDIO = false). Attentes en littéraux.
local Services = game.Services
local Shared = ReplicatedStorage.Shared

ABUSE_CALLS = {}
ANNOUNCE_CALLS = {}
TITLE_CALLS = {}
TARGET_CALLS = {}
for _, name in { "EventService", "FeedbackService", "NightCycleService", "ArmoredVanService" } do
	if Services:FindFirstChild(name) == nil then
		local stub = node("ModuleScript", name, Services)
		stub._value = {
			Launch = function() return false, "stub" end,
			Stop = function() return false, "stub" end,
			GetPhase = function() return "Day" end,
			IsActive = function() return false end,
		}
	end
end
node("ModuleScript", "AdminAbuseService", Services)._value = {
	Command = function(admin, text, value, text2, here)
		table.insert(ABUSE_CALLS, { admin = admin, text = text, value = value, text2 = text2, here = here })
		return true, "abuse ok"
	end,
}
node("ModuleScript", "AdminAnnounceService", Services)._value = {
	Command = function(admin, text, value, here)
		table.insert(ANNOUNCE_CALLS, { admin = admin, text = text, value = value, here = here })
		return true, "announce ok"
	end,
}
node("ModuleScript", "PlayerTitleService", Services)._value = {
	AdminGrant = function(player, id)
		table.insert(TITLE_CALLS, { player = player, id = id, kind = "Grant" })
		return true, nil
	end,
	AdminClearGranted = function(player)
		table.insert(TITLE_CALLS, { player = player, kind = "ClearGranted" })
		return true, nil
	end,
}
node("ModuleScript", "AdminTargetService", Services)._value = {
	Command = function(admin, id, target, value, text)
		table.insert(TARGET_CALLS, { admin = admin, id = id, target = target, value = value, text = text })
		return true, "cleared"
	end,
}
do
	local config = Shared.Config
	for _, name in { "LiveEvents", "Boosts", "Weight", "Tools", "Disguise" } do
		if config:FindFirstChild(name) == nil then
			local m = node("ModuleScript", name, config)
			m._key = "shared/Config/" .. name .. ".luau"
		end
	end
	node("ModuleScript", "AdminTarget", config)._value = { ClearText = "Clear", TitleAttribute = "AdminGivenTitle" }
	local itemWeight = node("ModuleScript", "ItemWeight", Shared)
	itemWeight._key = "shared/ItemWeight.luau"
	local find = node("ModuleScript", "Find", node("Folder", "Contract", Shared))
	find._value = { inMap = function() return true end }
end
-- Bouchons de DataService et StatsService complétés (le banc a98 ne connaît pas SpendCash ni Refresh).
local dataStub = Services.DataService._value
dataStub.SpendCash = function(p, n)
	local d = DATA[p]
	if d == nil or type(n) ~= "number" or n < 0 or d.Cash < n then
		return false
	end
	d.Cash -= n
	note("SpendCash", p, n)
	return true
end
Services.StatsService._value.Refresh = function(p)
	note("StatsRefresh", p)
end
INCOME = {}
Services.DisplayService._value.GetIncome = function(p)
	return INCOME[p] or 0
end

local sss = { GetAttribute = function() return nil end }
local baseGetService = game.GetService
function game.GetService(self, name)
	if name == "ServerScriptService" then
		return sss
	elseif name == "DataStoreService" then
		return { GetDataStore = function() return { UpdateAsync = function() end } end }
	end
	return baseGetService(self, name)
end
function game.BindToClose() end
game.JobId = "job-adminv6"

local ORIGINAL_FEATURES = SOURCES["shared/Config/Features.luau"]
local function boot(v5, logTab, featureLog)
	local text = ORIGINAL_FEATURES
	local function set(name, value)
		text = string.gsub(text, "\t" .. name .. " = %a+", "\t" .. name .. " = " .. tostring(value))
	end
	set("AdminPanelV5", v5)
	set("AdminPanelV5Dev", false)
	set("AdminLogTab", logTab)
	set("AdminLogTabDev", false)
	set("AdminFeatureLog", featureLog == true)
	set("AdminFeatureLogDev", false)
	set("AdminProdSafety", false)
	set("AdminProdSafetyDev", false)
	SOURCES["shared/Config/Features.luau"] = text
	cache[Shared.Config.Features] = nil
	cache[Shared.Config.Admin] = nil
	table.clear(ABUSE_CALLS)
	table.clear(LOGS)
	return loadAdmin()
end

STUDIO = false
RANKS = { Owner = 255 }
local owner = newPlayer("Owner")
owner.GetRankInGroupAsync = function() return 255 end
local guest = newPlayer("Guest")
guest.GetRankInGroupAsync = function() return 0 end
local function cmds(list)
	local out = {}
	for _, e in list do
		table.insert(out, e.cmd .. "/" .. tostring(e.ok))
	end
	return table.concat(out, ",")
end

-- Coupé : rien n'est gardé, le journal comme avant -------------------------------------------------------------------------------
do
	local service = boot(true, false)
	fire(owner, "GiveCash", owner, 10)
	fire(guest, "GiveCash", guest, 10)
	service.LogFeatureChange(owner, "ChaseOnTake", true)
	check("J1 AdminLogTab coupé : aucune ligne gardée", #service.Recent() == 0, #service.Recent())
	local queue = service.PeekLog()
	check("J2 coupé : journal comme avant (PROD, panneau v5 : les deux GiveCash, admin et non-admin)", #queue == 2 and queue[1].cmd == "GiveCash" and queue[2].na == true, #queue)
	service = boot(false, true)
	fire(owner, "GiveCash", owner, 10)
	check("J3 panneau v5 coupé : aucune ligne gardée", #service.Recent() == 0)
end

-- Allumé -------------------------------------------------------------------------------------------------------------------------
do
	local service = boot(true, true)
	fire(owner, "GiveCash", owner, 10)
	fire(owner, "Nope")
	fire(guest, "GiveCash", guest, 10)
	fire(owner, "AdminAbuse", nil, 2, "Luck", "6")
	service.LogFeatureChange(owner, "ChaseOnTake", false)
	local list = service.Recent()
	check("J4 chaque commande gardée (GiveCash refusé en PROD à un admin par le seul rang), refus et non-admin compris, /feature aussi", cmds(list) == "GiveCash/false,Nope/false,GiveCash/false,AdminAbuse/true,Feature/true", cmds(list))
	check("J5 ligne : qui, cible, arguments, serveur", list[1].by == "Owner" and list[1].target == "Owner" and list[1].args == "value=10" and list[1].job == "job-adminv6")
	check("J6 tentative d'un non-admin : marquée, ni arguments ni message ni cible gardés (relecture du 14/12)", list[3].by == "Guest" and list[3].na == true and list[3].args == "" and list[3].msg == "" and list[3].target == nil, list[3].args)
	check("J7 /feature : interrupteur et valeur", list[5].args == "ChaseOnTake=false")
	local queue = service.PeekLog()
	check("J8 journal comme avant : les deux GiveCash (PROD) et AdminAbuse, ni Nope ni /feature", #queue == 3 and queue[3].cmd == "AdminAbuse", #queue)
	service.Note(owner, "Switch", "ChaseOnTake=on all", true, "ok")
	list = service.Recent()
	queue = service.PeekLog()
	check("J9 Note : au journal et dans les lignes gardées", list[#list].cmd == "Switch" and queue[#queue].cmd == "Switch" and queue[#queue].args == "ChaseOnTake=on all")
	for i = 1, 120 do
		fire(owner, "GiveCash", owner, i)
	end
	list = service.Recent()
	check("J10 au plus 100 lignes, les plus anciennes retirées", #list == 100 and list[100].args == "value=120" and list[1].args == "value=21", list[1].args)
	check("J11 RealEnv : PROD hors Studio sans Config/GameEnv", service.RealEnv() == "PROD")
	-- Plein (100 lignes d'admin, value=21 à 120) : une tentative de non-admin part avant toute ligne d'admin.
	fire(guest, "GiveCash", guest, 7)
	list = service.Recent()
	local denied = 0
	for _, e in list do
		if e.na then
			denied += 1
		end
	end
	check("J12 plein : la tentative de non-admin est retirée la première, la plus ancienne ligne d'admin reste", denied == 0 and #list == 100 and list[1].args == "value=21", list[1].args)
	fire(owner, "GiveCash", owner, 2000)
	list = service.Recent()
	check("J13 plein, sans tentative de non-admin : la plus ancienne ligne part", #list == 100 and list[1].args == "value=22" and list[100].args == "value=2000", list[1].args)
end

print(`banc adminv6 J : {CHECKS} vérification(s), {FAILS} échec(s)`)
