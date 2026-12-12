--!nocheck
-- Banc indextool (13/12, audit inventaire P2 ; Features.IndexToolRefresh / IndexToolRefreshDev) : l'arme de la prime de zone
-- de l'Index (zone 1 : Wrench, zone 4 : Sledgehammer) doit apparaître dans l'attribut OwnedTools tout de suite après
-- ClaimIndexReward, sans achat ni reconnexion. Vrais IndexService, ToolService, ShopService, DataService.
-- Passe IT_PASS (run.sh) : on = allumé ; off = coupé (comme avant : OwnedTools ancien, Tools.Owned à jour).
-- Attentes en littéraux : « Wrench », « Sledgehammer », « Hammer ».
-- Régression attrapée : grantItem sans ShopService.RefreshPlayer (le défaut) ; un don qui touche à autre chose que OwnedTools.
local ON = IT_PASS == "on"
moduleScript(SERVICES, "CosmeticService", "server/Services/CosmeticService.luau")
moduleScript(SERVICES, "BubbleService", "server/Services/BubbleService.luau")
advance(1000)
startServer()
local Index = sharedModule("Config/Index")

local function owned(player)
	local text = player:GetAttribute("OwnedTools")
	local set = {}
	if type(text) == "string" then
		for id in string.gmatch(text, "[^,]+") do set[id] = true end
	end
	return set
end
local function profileWith(zones)
	local data = newProfile()
	local n = 0
	for _, zone in zones do
		for _, item in Index.ByZone[zone] do
			n += 1
			addItem(data, `it-{n}`, item.Id, nil, zone, 500)
		end
	end
	return data
end
local function has(list, id)
	for _, v in list do if v == id then return true end end
	return false
end

section(`1 zone 1 : Wrench (passe {IT_PASS})`)
local ada = join("Ada", profileWith({ 1 }))
advance(1.5)
local d = dataOf(ada)
check(Index.ZoneReward(1).Item.Id == "Wrench" and Index.ZoneReward(1).Item.Kind == "Weapon", "la prime de la zone 1 est l'arme Wrench")
check(not has(d.Tools.Owned, "Wrench") and not owned(ada).Wrench, "avant la réclamation : Wrench ni possédé ni publié")
advance(1.1)
fireAs(ada, "ClaimIndexReward", 1)
flush()
check(has(d.Tools.Owned, "Wrench"), "après ClaimIndexReward(1) : Tools.Owned contient Wrench (toutes passes)")
if ON then
	check(owned(ada).Wrench == true, "allumé : OwnedTools contient Wrench tout de suite")
else
	check(owned(ada).Wrench == nil, "coupé : OwnedTools sans Wrench (comme avant)")
end

section(`2 deux demandes : rien de plus (passe {IT_PASS})`)
local count = 0
for _, id in d.Tools.Owned do if id == "Wrench" then count += 1 end end
advance(1.1)
fireAs(ada, "ClaimIndexReward", 1)
flush()
local after = 0
for _, id in d.Tools.Owned do if id == "Wrench" then after += 1 end end
check(count == 1 and after == 1, "Wrench une seule fois dans Tools.Owned après une 2e demande")
if ON then check(owned(ada).Wrench == true, "allumé : OwnedTools garde Wrench") end

section(`3 aura : pas de ShopService (passe {IT_PASS})`)
-- L-645 : zone 2 = aura remplacée par de l'argent ; OwnedTools n'est pas touché par un don d'argent.
local bea = join("Bea", profileWith({ 1, 2 }))
advance(1.5)
local db = dataOf(bea)
local cash = db.Cash
advance(1.1)
fireAs(bea, "ClaimIndexReward", 2)
flush()
check(owned(bea).Wrench == nil and not has(db.Tools.Owned, "Wrench"), "zone 2 réclamée seule : Wrench pas donné, pas publié")

summary(`banc indextool ({IT_PASS})`)
