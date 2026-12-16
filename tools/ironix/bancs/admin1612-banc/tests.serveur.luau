-- Banc admin1612, partie A (lot D du 16/12, Features.AdminFixes1612 / …Dev) : vrai AdminService, configs réelles, faux Roblox et
-- bouchons du banc a98 (notes/a98-banc/harness.luau, lu sur place). Jeu publié (STUDIO = false) sauf mention ; jeu DEV ou PROD par
-- les faux Config/GameEnv et Config/ProductIds. Table 2 de l'économie simulée : MaxAmount et borne du remote à 1e30. Attentes en
-- littéraux, jamais recalculées avec le code testé.
local Services = game.Services
local Shared = ReplicatedStorage.Shared

-- Bouchons ------------------------------------------------------------------------------------------------------------------------
STOPS = {}
TOOL_CALLS = {}
STOP_RESULT = { Truck = true, Van = true, Fortune = true }
VAN_ACTIVE = false
STOP_WHY = {}
local function stopper(name)
	return function()
		table.insert(STOPS, name)
		return STOP_RESULT[name], STOP_WHY[name]
	end
end
for _, name in { "EventService", "FeedbackService", "AdminAbuseService", "AdminAnnounceService", "PlayerTitleService", "AdminTargetService" } do
	if Services:FindFirstChild(name) == nil then
		node("ModuleScript", name, Services)._value = {
			Launch = function() return false, "stub" end,
			Stop = function() return false, "stub" end,
			Command = function() return true, "stub" end,
		}
	end
end
node("ModuleScript", "TruckEventService", Services)._value = { Stop = stopper("Truck") }
node("ModuleScript", "ArmoredVanService", Services)._value = {
	Stop = stopper("Van"),
	IsActive = function() return VAN_ACTIVE end,
}
Services.FortuneTowerService._value.Stop = stopper("Fortune")
Services.NightCycleService._value.GetPhase = function() return "Day" end
node("ModuleScript", "ToolService", Services)._value = {
	Grant = function(p, id)
		table.insert(TOOL_CALLS, "Grant " .. p.Name .. " " .. id)
		return DATA[p] ~= nil
	end,
	Equip = function(p, id)
		table.insert(TOOL_CALLS, "Equip " .. p.Name .. " " .. id)
		return DATA[p] ~= nil
	end,
}
INCOME = {}
Services.DisplayService._value.GetIncome = function(p)
	return INCOME[p] or 0
end
do
	local config = Shared.Config
	for _, name in { "LiveEvents", "Boosts", "Weight", "Tools", "Disguise" } do
		if config:FindFirstChild(name) == nil then
			node("ModuleScript", name, config)._key = "shared/Config/" .. name .. ".luau"
		end
	end
	node("ModuleScript", "AdminTarget", config)._value = { ClearText = "Clear", TitleAttribute = "AdminGivenTitle" }
	node("ModuleScript", "ItemWeight", Shared)._key = "shared/ItemWeight.luau"
	node("ModuleScript", "Find", node("Folder", "Contract", Shared))._value = { inMap = function() return true end }
	-- Configs de l'économie et des achats chargées AVANT le faux Config/ProductIds (Ids de PROD, comme dans les bancs a98 et
	-- adminv5) : seuls Config/Admin et AdminService, rechargés à chaque boot, lisent le jeu DEV ou PROD de ce banc.
	requireShared("Shared.Config.Monetization")
	PRODUCT = { IsDev = true }
	GAMEENV = { IsDev = true, IsTest = false, IsDevLike = true }
	node("ModuleScript", "ProductIds", config)._value = PRODUCT
	node("ModuleScript", "GameEnv", config)._value = GAMEENV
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
game.JobId = "job-admin1612"

-- Table 2 (jeu DEV) : borne des montants donnés et du remote à 1e30 (Config/Economy.AdminMaxAmount, Net/Definitions).
for _, arg in defOf("AdminCommand").Args do
	if arg.Name == "value" then
		arg.Max = 1e30
	end
end
local ORIGINAL_FEATURES = SOURCES["shared/Config/Features.luau"]
local ORIGINAL_ADMIN = SOURCES["shared/Config/Admin.luau"]
assert(string.find(ORIGINAL_ADMIN, "MaxAmount = 1e15,", 1, true), "Config/Admin : ligne MaxAmount introuvable")
local function boot(fixes: boolean, dev: boolean, studio: boolean?, safety: boolean?, everywhere: boolean?)
	SOURCES["shared/Config/Admin.luau"] = (string.gsub(ORIGINAL_ADMIN, "MaxAmount = 1e15,", "MaxAmount = 1e30,"))
	local text = ORIGINAL_FEATURES
	local function set(name, value)
		local replaced, count = string.gsub(text, "\t" .. name .. " = %a+", "\t" .. name .. " = " .. tostring(value))
		assert(count == 1, "Features : " .. name .. " introuvable")
		text = replaced
	end
	set("AdminFixes1612", everywhere == true)
	set("AdminFixes1612Dev", fixes)
	set("AdminPanelV5", true)
	set("AdminPanelV5Dev", false)
	set("AdminProdSafety", safety == true)
	set("AdminProdSafetyDev", false)
	SOURCES["shared/Config/Features.luau"] = text
	PRODUCT.IsDev = dev
	GAMEENV.IsDev = dev
	GAMEENV.IsDevLike = dev
	STUDIO = studio == true
	cache[Shared.Config.Features] = nil
	cache[Shared.Config.Admin] = nil
	table.clear(STOPS)
	table.clear(TOOL_CALLS)
	table.clear(LOGS)
	Workspace:SetAttribute("ArmoredVanNow", nil)
	Workspace:SetAttribute("TruckSpawnNow", nil)
	return loadAdmin()
end

RANKS = { Owner = 255 }
local owner = newPlayer("Owner")
owner.UserId = 296770611 -- admin de Config/Admin.UserIds (IRONIX01) : dons d'argent permis en PROD (L-856, Cantin 14/12)
owner.GetRankInGroupAsync = function() return 255 end
local victim = newPlayer("Victim")
victim.GetRankInGroupAsync = function() return 0 end
local ranked = newPlayer("Ranked") -- admin par le seul grade du groupe (255), pas dans Config/Admin.UserIds
ranked.GetRankInGroupAsync = function() return 255 end
RANKS.Ranked = 255
local function reply()
	local r = lastReply()
	return if r then r[2] else nil, if r then r[3] else nil
end

-- 1. Interrupteur et liste des commandes -----------------------------------------------------------------------------------------
do
	boot(false, true)
	local Admin = requireShared("Shared.Config.Admin")
	check("C1 coupé : 25 commandes, pas de GiveWeapon (comme avant)", #Admin.Commands == 25 and Admin.ById.GiveWeapon == nil, #Admin.Commands)
	boot(true, false)
	Admin = requireShared("Shared.Config.Admin")
	check("C2 …Dev hors du jeu DEV : pas de GiveWeapon", #Admin.Commands == 25 and Admin.ById.GiveWeapon == nil, #Admin.Commands)
	boot(true, true)
	Admin = requireShared("Shared.Config.Admin")
	check("C3 …Dev dans le jeu DEV : GiveWeapon (section Give, cible)", #Admin.Commands == 26 and Admin.ById.GiveWeapon ~= nil and Admin.ById.GiveWeapon.Section == "Give" and Admin.ById.GiveWeapon.Target == true, #Admin.Commands)
	check("C4 GiveWeapon jamais dans la liste blanche de la PROD", table.find(Admin.ProdSafety.Allowed, "GiveWeapon") == nil)
	check("C5 Id d'arrêt des événements du monde", Admin.StopEvents.Truck == "StopTruck" and Admin.StopEvents.Van == "StopVan" and Admin.StopEvents.Fortune == "StopFortune")
end

-- 2. GIVE MONEY : n'importe quel montant hors PROD (L-935 point 3) -------------------------------------------------------------------
do
	boot(true, true)
	DATA[victim].Cash = 0
	fire(owner, "GiveCash", victim, 2e15)
	local ok, msg = reply()
	check("M1 DEV allumé : 2 Qa donnés (avant : refusé par la borne de faute de frappe de 1 Qa)", ok == true and DATA[victim].Cash == 2e15, msg)
	fire(owner, "GiveCash", victim, 5e29)
	ok, msg = reply()
	check("M2 DEV allumé : 500 Oc donnés (jusqu'à MaxAmount)", ok == true and DATA[victim].Cash == 2e15 + 5e29, msg)
	local before = DATA[victim].Cash
	fire(owner, "GiveCash", victim, 2e30)
	ok, msg = reply()
	check("M3 au-delà de MaxAmount : refusé par le remote ou le serveur, rien ne change", DATA[victim].Cash == before)
	fire(owner, "GiveCash", victim, 0.5)
	ok, msg = reply()
	check("M4 moins de 1 : refusé", ok == false and DATA[victim].Cash == before, msg)

	boot(false, true)
	DATA[victim].Cash = 0
	fire(owner, "GiveCash", victim, 2e15)
	ok, msg = reply()
	check("M5 coupé : 2 Qa refusés par la borne d'avant (« Too much at once »), rien donné", ok == false and DATA[victim].Cash == 0 and string.find(tostring(msg), "Too much", 1, true) ~= nil, msg)

	boot(true, false)
	DATA[victim].Cash = 0
	fire(owner, "GiveCash", victim, 2e15)
	ok, msg = reply()
	check("M6 PROD (…Dev ne s'allume pas) : borne gardée (« Too much »), rien donné", ok == false and DATA[victim].Cash == 0 and string.find(tostring(msg), "Too much", 1, true) ~= nil, msg)

	-- Interrupteur partout (X = true) sur un serveur PROD : la borne reste (le don sans borne est réservé au DEV, TEST, Studio).
	SOURCES["shared/Config/Features.luau"] = (string.gsub(SOURCES["shared/Config/Features.luau"], "\tAdminFixes1612 = false", "\tAdminFixes1612 = true"))
	cache[Shared.Config.Features] = nil
	cache[Shared.Config.Admin] = nil
	loadAdmin()
	fire(owner, "GiveCash", victim, 2e15)
	ok, msg = reply()
	check("M7 allumé partout, serveur PROD : 2 Qa refusés (borne de faute de frappe gardée)", ok == false and DATA[victim].Cash == 0 and string.find(tostring(msg), "Too much", 1, true) ~= nil, msg)
	fire(owner, "GiveCash", victim, 10)
	check("M8 petit don toujours permis en PROD (admin de la liste)", DATA[victim].Cash == 10, select(2, reply()))
end

-- 3. GIVE WEAPON (L-935 point 3) ----------------------------------------------------------------------------------------------------
do
	boot(true, true)
	fire(owner, "GiveWeapon", victim, nil, "Crowbar")
	local ok, msg = reply()
	check("W1 GiveWeapon Crowbar : donnée puis équipée à la cible", ok == true and TOOL_CALLS[1] == "Grant Victim Crowbar" and TOOL_CALLS[2] == "Equip Victim Crowbar", tostring(TOOL_CALLS[1]) .. " ; " .. tostring(TOOL_CALLS[2]))
	check("W2 message lisible", msg == "Gave Crowbar to Victim (equipped).", msg)
	table.clear(TOOL_CALLS)
	fire(owner, "GiveWeapon", victim, nil, "Nope")
	ok, msg = reply()
	check("W3 arme inconnue : refusée, rien donné", ok == false and msg == "Unknown weapon." and #TOOL_CALLS == 0, msg)
	fire(owner, "GiveWeapon", victim)
	ok, msg = reply()
	check("W4 sans Id : refusée", ok == false and #TOOL_CALLS == 0, msg)
	local guest = newPlayer("Guest")
	guest.GetRankInGroupAsync = function() return 0 end
	local before = #REPLIES
	fire(guest, "GiveWeapon", victim, nil, "Crowbar")
	check("W5 non-admin : ignoré (aucun appel, aucune réponse)", #TOOL_CALLS == 0 and #REPLIES == before)

	boot(false, true)
	fire(owner, "GiveWeapon", victim, nil, "Crowbar")
	ok, msg = reply()
	check("W6 coupé : commande inconnue, rien donné", ok == false and #TOOL_CALLS == 0, msg)
end

-- 4. STOP du camion, du fourgon, de la Fortune Vault (L-935 point 13) ------------------------------------------------------------------
do
	boot(true, true)
	fire(owner, "StartEvent", nil, nil, "StopTruck")
	local ok, msg = reply()
	check("S1 StopTruck en ligne (DEV) : TruckEventService.Stop appelé", ok == true and STOPS[1] == "Truck" and msg == "Truck stopped on THIS server.", msg)
	fire(owner, "StartEvent", nil, nil, "StopVan")
	ok, msg = reply()
	check("S2 StopVan : ArmoredVanService.Stop appelé", ok == true and STOPS[2] == "Van" and msg == "Armored van stopped on THIS server.", msg)
	STOP_RESULT.Truck = false
	fire(owner, "StartEvent", nil, nil, "StopTruck")
	ok, msg = reply()
	check("S3 aucun camion en jeu : refusé, dit clairement", ok == false and msg == "No truck in play.", msg)
	STOP_RESULT.Truck = true
	fire(owner, "StartEvent", nil, nil, "StopFortune")
	ok, msg = reply()
	check("S4 StopFortune en ligne : refusé (la Fortune Tower est Studio seulement), Stop pas appelé", ok == false and msg == "Studio only for now." and table.find(STOPS, "Fortune") == nil, msg)
	boot(true, true, true)
	fire(owner, "StartEvent", nil, nil, "StopFortune")
	ok, msg = reply()
	check("S5 StopFortune en Studio : FortuneTowerService.Stop appelé", ok == true and STOPS[1] == "Fortune" and msg == "Fortune vault stopped on THIS server.", msg)

	boot(false, true)
	fire(owner, "StartEvent", nil, nil, "StopTruck")
	ok, msg = reply()
	check("S6 coupé : StopTruck n'arrête rien (comme avant)", ok == false and #STOPS == 0, msg)
	boot(false, true, true)
	fire(owner, "StartEvent", nil, nil, "StopTruck")
	ok, msg = reply()
	check("S7 coupé, Studio : « Unknown event. » comme avant", ok == false and msg == "Unknown event." and #STOPS == 0, msg)
end

-- 5. Camion et fourgon de l'admin l'un pendant l'autre (L-935 point 13) ------------------------------------------------------------------
do
	local truck = node("Model", "EventTruck", Workspace)
	tag(truck, "EventTruck")
	boot(true, true)
	fire(owner, "StartEvent", nil, nil, "Van")
	local ok, msg = reply()
	check("V1 allumé : fourgon lancé pendant un camion", ok == true and Workspace:GetAttribute("ArmoredVanNow") == true, msg)
	VAN_ACTIVE = true
	fire(owner, "StartEvent", nil, 2, "Truck")
	ok, msg = reply()
	check("V2 allumé : camion lancé pendant le fourgon", ok == true and Workspace:GetAttribute("TruckSpawnNow") == 2, msg)
	boot(false, true)
	fire(owner, "StartEvent", nil, nil, "Van")
	ok, msg = reply()
	check("V3 coupé : fourgon refusé pendant un camion (comme avant)", ok == false and msg == "A truck is in play: no armored van now." and Workspace:GetAttribute("ArmoredVanNow") == nil, msg)
	fire(owner, "StartEvent", nil, 2, "Truck")
	ok, msg = reply()
	check("V4 coupé : camion refusé pendant le fourgon (comme avant)", ok == false and msg == "The armored van is on the road: no truck now.", msg)
	Services.NightCycleService._value.GetPhase = function() return "Night" end
	boot(true, true)
	fire(owner, "StartEvent", nil, nil, "Van")
	ok, msg = reply()
	check("V5 allumé : la règle de la nuit reste", ok == false and string.find(tostring(msg), "Night", 1, true) ~= nil, msg)
	Services.NightCycleService._value.GetPhase = function() return "Day" end
	VAN_ACTIVE = false
	truck.Parent = nil
end

-- 6. Relecture du lot D : vitrine ouverte, GiveWeapon aux admins de la liste, PROD (AdminProdSafety et AdminFixes1612 allumés) --------
do
	boot(true, true, true)
	STOP_RESULT.Fortune, STOP_WHY.Fortune = false, "Opened"
	fire(owner, "StartEvent", nil, nil, "StopFortune")
	local ok, msg = reply()
	check("R1 vitrine déjà ouverte : STOP refusé, son butin reste (message clair)", ok == false and msg == "The Fortune vault is already open: its loot stays.", msg)
	STOP_RESULT.Fortune, STOP_WHY.Fortune = true, nil

	boot(true, true)
	table.clear(TOOL_CALLS)
	fire(ranked, "GiveWeapon", victim, nil, "Crowbar")
	ok, msg = reply()
	check("R2 GiveWeapon : un admin par le seul grade du groupe est refusé (UserIds seulement)", ok == false and msg == "Listed admins only." and #TOOL_CALLS == 0, msg)

	-- PROD réelle (pas DEV), sûreté de la PROD et lot D allumés partout.
	local truck = node("Model", "EventTruck", Workspace)
	tag(truck, "EventTruck")
	boot(false, false, false, true, true)
	table.clear(TOOL_CALLS)
	fire(owner, "GiveWeapon", victim, nil, "Crowbar")
	ok, msg = reply()
	check("R3 PROD : GiveWeapon refusé (hors liste blanche), rien donné", ok == false and #TOOL_CALLS == 0, msg)
	fire(owner, "StartEvent", nil, nil, "StopFortune")
	ok, msg = reply()
	check("R4 PROD : StopFortune refusé, Stop pas appelé", ok == false and table.find(STOPS, "Fortune") == nil, msg)
	fire(owner, "StartEvent", nil, nil, "StopTruck")
	ok, msg = reply()
	check("R5 PROD : StopTruck accepté (admin de la liste)", ok == true and STOPS[#STOPS] == "Truck", msg)
	table.clear(STOPS)
	fire(ranked, "StartEvent", nil, nil, "StopTruck")
	ok, msg = reply()
	check("R6 PROD : StopTruck accepté aussi pour un admin par le grade seul (comme Truck)", ok == true and STOPS[1] == "Truck", msg)
	fire(owner, "StartEvent", nil, nil, "Van")
	ok, msg = reply()
	check("R7 PROD : EV2 toujours active (pas de fourgon pendant un camion)", ok == false and msg == "A truck is in play: no armored van now." and Workspace:GetAttribute("ArmoredVanNow") == nil, msg)
	truck.Parent = nil
	VAN_ACTIVE = true
	fire(owner, "StartEvent", nil, 2, "Truck")
	ok, msg = reply()
	check("R8 PROD : EV2 toujours active (pas de camion pendant le fourgon)", ok == false and msg == "The armored van is on the road: no truck now.", msg)
	VAN_ACTIVE = false
end

print(`banc admin1612 A : {CHECKS} vérification(s), {FAILS} échec(s)`)
