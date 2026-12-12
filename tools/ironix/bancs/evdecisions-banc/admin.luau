-- Banc evdecisions, partie admin (décision n° 9 de Cantin, 13/12 ; Features.AdminEventCleanup / AdminEventCleanupDev) :
-- boutons Night et Day de l'admin en ligne (jeu publié, pas Studio). Symptôme : StartEvent Night ou Day toujours refusé
-- avec le faux « Day/night cycle is off. », et les deux boutons listés en ligne (attribut AdminOnlineEvents). Vrais
-- AdminService, Config/Admin, AdminLists et configs ; faux Roblox et bouchons du banc a98 (harness.luau, lu sur place).
-- Attentes en littéraux (messages, listes), jamais recalculées avec le code testé.
local Services = game.Services

do
	local config = ReplicatedStorage.Shared.Config
	for _, name in { "LiveEvents", "Boosts", "Weight", "Tools", "Disguise" } do
		local m = node("ModuleScript", name, config)
		m._key = "shared/Config/" .. name .. ".luau"
	end
	local itemWeight = node("ModuleScript", "ItemWeight", ReplicatedStorage.Shared)
	itemWeight._key = "shared/ItemWeight.luau"
	local contract = node("Folder", "Contract", ReplicatedStorage.Shared)
	local find = node("ModuleScript", "Find", contract)
	find._value = {
		inMap = function()
			return true
		end,
	}
end
for _, name in { "EventService", "AdminAbuseService", "AdminAnnounceService", "AdminTargetService", "FeedbackService" } do
	local stub = node("ModuleScript", name, Services)
	stub._value = {
		Launch = function()
			return false, "stub"
		end,
		Stop = function()
			return false, "stub"
		end,
		Command = function()
			return false, "stub"
		end,
	}
end
local nightStub = requireModule(Services.NightCycleService)
nightStub.GetPhase = function()
	return "Day"
end
local vanModule = node("ModuleScript", "ArmoredVanService", Services)
vanModule._value = {
	IsActive = function()
		return false
	end,
}

local config = ReplicatedStorage.Shared.Config
local featuresModule = config.Features
local BASE_FEATURES = SOURCES["shared/Config/Features.luau"]
-- Interrupteurs : AdminWorldEventsOnline allumé (comme en PROD), AdminProdSafety du fichier (allumé), AdminEventCleanup /
-- Dev selon la passe ; ProductIds.IsDev simulé par un module bouchon (absent : PROD) ; serveur en ligne du jeu DEV
-- (Config/GameEnv.IsDev, bouchon) si devServer, sinon serveur PROD (règles de la PROD : commande hors liste refusée).
local function stubConfig(name: string, value: any)
	local old = config:FindFirstChild(name)
	if old then
		config._children[name] = nil
		cache[old] = nil
	end
	if value ~= nil then
		local m = node("ModuleScript", name, config)
		m._value = value
	end
end
local function setup(cleanup: boolean, cleanupDev: boolean, isDev: boolean?, devServer: boolean?)
	local text = BASE_FEATURES
	text = string.gsub(text, "\tAdminWorldEventsOnline = %a+", "\tAdminWorldEventsOnline = true")
	text = string.gsub(text, "\tAdminEventCleanup = %a+", "\tAdminEventCleanup = " .. tostring(cleanup))
	text = string.gsub(text, "\tAdminEventCleanupDev = %a+", "\tAdminEventCleanupDev = " .. tostring(cleanupDev))
	SOURCES["shared/Config/Features.luau"] = text
	stubConfig("ProductIds", if isDev ~= nil then { IsDev = isDev } else nil)
	stubConfig("GameEnv", if devServer then { IsDev = true, IsTest = false } else nil)
	cache[featuresModule] = nil
	cache[config.Admin] = nil
	cache[ReplicatedStorage.Shared.AdminLists] = nil
	loadAdmin()
end

RANKS = { Owner = 255 }
STUDIO = false
local owner = newPlayer("Owner")
owner.GetRankInGroupAsync = function()
	return 255
end
local function startEvent(event, value)
	Workspace:SetAttribute("TruckSpawnNow", nil)
	Workspace:SetAttribute("ArmoredVanNow", nil)
	table.clear(CALLS)
	fire(owner, "StartEvent", nil, value, event)
	return lastReply() or {}
end
local function skipCalls()
	return #called("SkipTo")
end
local function online()
	return owner:GetAttribute("AdminOnlineEvents")
end

-- Interrupteur coupé : exactement comme avant (le défaut de l'audit : bouton listé, faux message), en PROD et en DEV.
for _, devServer in { false, true } do
	local where = if devServer then "DEV en ligne" else "PROD"
	setup(false, false, nil, devServer)
	check(`OFF1 {where}, coupé : Night et Day listés pour l'admin`, online() == "Truck,Van,Night,Day", online())
	local r = startEvent("Night", nil)
	check(`OFF2 {where}, coupé : Night refusé avec le faux « Day/night cycle is off. » (comme avant)`, r[2] == false and r[3] == "Day/night cycle is off." and skipCalls() == 1, r[3])
	r = startEvent("Day", nil)
	check(`OFF3 {where}, coupé : Day refusé avec le même faux message (comme avant)`, r[2] == false and r[3] == "Day/night cycle is off.", r[3])
end

-- Interrupteur allumé (PROD une fois validé), serveur PROD : boutons cachés, commande refusée par les règles de la PROD.
setup(true, false, nil, false)
do
	check("ON1 PROD : seuls Truck et Van listés pour l'admin (boutons Night et Day cachés)", online() == "Truck,Van", online())
	local r = startEvent("Night", nil)
	check("ON2 PROD : Night refusé par les règles de la PROD, cycle jamais appelé", r[2] == false and r[3] == "Not allowed on the live game (PROD)." and skipCalls() == 0, r[3])
	r = startEvent("Day", 30)
	check("ON3 PROD : Day refusé par les règles de la PROD, cycle jamais appelé", r[2] == false and r[3] == "Not allowed on the live game (PROD)." and skipCalls() == 0, r[3])
	r = startEvent("Truck", 3)
	check("ON4 PROD : Truck toujours permis (camion zone 3)", r[2] == true and Workspace:GetAttribute("TruckSpawnNow") == 3, r[3])
	r = startEvent("Van", nil)
	check("ON5 PROD : Van toujours permis", r[2] == true and Workspace:GetAttribute("ArmoredVanNow") == true, r[3])
	r = startEvent("LuckRush", nil)
	check("ON6 PROD : événement live encore passé à EventService (bouchon)", r[2] == false and r[3] == "stub", r[3])
end
-- Allumé, serveur en ligne du jeu DEV (règles de la PROD non appliquées) : message vrai.
setup(true, false, nil, true)
do
	check("ON7 DEV en ligne : seuls Truck et Van listés", online() == "Truck,Van", online())
	local r = startEvent("Night", nil)
	check("ON8 DEV en ligne : Night refusé avec « Studio only for now. », cycle jamais appelé", r[2] == false and r[3] == "Studio only for now." and skipCalls() == 0, r[3])
	r = startEvent("Day", nil)
	check("ON9 DEV en ligne : Day refusé avec « Studio only for now. »", r[2] == false and r[3] == "Studio only for now." and skipCalls() == 0, r[3])
	r = startEvent("Truck", 2)
	check("ON10 DEV en ligne : Truck toujours permis", r[2] == true and Workspace:GetAttribute("TruckSpawnNow") == 2, r[3])
end

-- Studio garde son raccourci (allumé).
STUDIO = true
setup(true, false)
do
	local r = startEvent("Night", 40)
	check("S1 Studio, allumé : Night lancé (« Night started »), cycle appelé avec 40 s", r[2] == true and r[3] == "Night started" and skipCalls() == 1 and called("SkipTo")[1].args[1] == "Night" and called("SkipTo")[1].args[2] == 40, r[3])
	r = startEvent("Day", nil)
	check("S2 Studio, allumé : Day lancé (« Day started »)", r[2] == true and r[3] == "Day started", r[3])
end
STUDIO = false

-- Variante Dev : jeu DEV (et TEST, LAB) seulement.
setup(false, true, true)
check("V1 AdminEventCleanupDev dans le jeu DEV : allumé (Truck,Van)", online() == "Truck,Van", online())
setup(false, true, false)
check("V2 AdminEventCleanupDev hors du jeu DEV : coupé (liste d'avant)", online() == "Truck,Van,Night,Day", online())
setup(false, true, nil)
check("V3 AdminEventCleanupDev sans Config/ProductIds : coupé (PROD)", online() == "Truck,Van,Night,Day", online())

print(`partie admin : {CHECKS} vérification(s), {FAILS} échec(s)`)
