--!nocheck
-- Banc giftzone, partie fourgon et classement (Cantin 14/12, Features.GiftZoneVanWeekly ; audit du 15/12) : le colis du
-- fourgon blindé (ArmoredVanService : don dans l'inventaire, colis tombé, colis qui jaillit) et celui du classement de la
-- semaine (WeeklyLeaderboardService) prennent leur zone dans la fonction locale bestZone de chaque service. Ces services
-- ne sont pas montés par le harnais a266 : la vraie fonction est extraite de la vraie source (SOURCES), évaluée avec les
-- vrais Config/Items, Config/Zones et Shared/LiveFeatures (interrupteurs du scénario), puis la zone du colis est tirée par
-- le vrai Shared/ZoneBoxOdds avec les vraies règles de Config/ArmoredVan.Rewards et Config/WeeklyLeaderboard.Rewards.
-- Les appels des chemins de don sont comptés dans la source (aucun don ne contourne bestZone). Attentes en littéraux.
local ZoneBoxOdds = sharedModule("ZoneBoxOdds")
local VanCfg = sharedModule("Config/ArmoredVan")
local WeeklyCfg = sharedModule("Config/WeeklyLeaderboard")
local ItemsVW = sharedModule("Config/Items")
local ZonesVW = sharedModule("Config/Zones")

local function extract(key)
	local s = SOURCES[key]
	assert(s, key .. " pas monté (FILES de run.sh)")
	local a = string.find(s, "\nlocal function bestZone(data", 1, true)
	assert(a, key .. " : local function bestZone introuvable")
	local b = string.find(s, "\nend\n", a + 1, true)
	assert(b, key .. " : fin de bestZone introuvable")
	local chunk = "local Shared, Items, Zones, require = ...\n" .. string.sub(s, a + 1, b + 4) .. "\nreturn bestZone\n"
	local fn = assert(loadstring(chunk, key .. ":bestZone"))
	return fn(SHARED, ItemsVW, ZonesVW, function(m)
		return requireModule(m, "server")
	end)
end

local function count(key, needle)
	local s, n, i = SOURCES[key], 0, 1
	while true do
		local a, b = string.find(s, needle, i, true)
		if a == nil then
			return n
		end
		n += 1
		i = b + 1
	end
end

local VAN = "server/Services/ArmoredVanService.luau"
local WEEKLY = "server/Services/WeeklyLeaderboardService.luau"

-- Zone de la référence, puis du colis « Top 3 » (ZoneStep 1) et du colis ordinaire (ZoneStep 0), par profil.
-- on : BestHeistZone ; off et sansref : la meilleure zone des objets, cadeaux compris (comme avant).
local WANT_VW = {
	on = { ada = 1, adaTop = 2, adaBox = 1, bob = 3, bobTop = 4, zero = 1, old = 5 },
	off = { ada = 5, adaTop = 6, adaBox = 5, bob = 1, bobTop = 2, zero = 5, old = 5 },
	sansref = { ada = 5, adaTop = 6, adaBox = 5, bob = 1, bobTop = 2, zero = 5, old = 5 },
}
local w = WANT_VW[SCENARIO]
assert(w, "scénario inconnu")

------------------------------------------------------------------------------
section("Fourgon blindé et classement de la semaine : zone du colis offert")
-- Objet cadeau de zone 5 : Z5_SoucoupeVolante (cadeau de 1 h en PROD, catalogue v3) s'il est dans le catalogue du
-- harnais, sinon le premier objet « Z5_ » du catalogue chargé (le harnais a266 charge le catalogue v2).
local Z5 = if ItemsVW.ById.Z5_SoucoupeVolante then "Z5_SoucoupeVolante" else nil
if Z5 == nil then
	local ids = {}
	for id in ItemsVW.ById do
		if string.sub(id, 1, 3) == "Z5_" then
			table.insert(ids, id)
		end
	end
	table.sort(ids)
	Z5 = ids[1]
end
print(`[giftzone] objet cadeau de zone 5 : {tostring(Z5)}`)
check(Z5 ~= nil and ItemsVW.ById[Z5].Zone == 5, "un objet « Z5_ » est de la zone 5")
check(ItemsVW.ById.Z1_CanetteDeSoda ~= nil and ItemsVW.ById.Z1_CanetteDeSoda.Zone == 1, "Z1_CanetteDeSoda est de la zone 1")
check(#ZonesVW == 6, "6 zones")
check(VanCfg.Rewards[1].Rule.ZoneStep == 1 and VanCfg.Rewards[3].Rule.ZoneStep == 0, "fourgon : Top 3 Box zone suivante, Box zone du joueur")
check(WeeklyCfg.Rewards[1].Rule.ZoneStep == 1 and WeeklyCfg.Rewards[3].Rule.ZoneStep == 0, "classement : Top 3 Box zone suivante, Top 100 Box zone du joueur")
check(count(VAN, "bestZone(data)") == 3, "fourgon : les 3 chemins de don (inventaire, colis tombé, colis qui jaillit) passent par bestZone(data)")
check(count(WEEKLY, "GiveZoneBoxItem(player, tier.Rule, bestZone(data))") == 1, "classement : le don passe par bestZone(data)")

local function profile(heist, items)
	local d = { Items = {} }
	d.BestHeistZone = heist
	for i, id in items do
		d.Items["u" .. i] = { Id = id }
	end
	return d
end
-- Ada : n'a braqué que la zone 1, possède le cadeau de 1 h (zone 5) et un objet de zone 1.
local ada = profile(1, { Z5, "Z1_CanetteDeSoda" })
local bob = profile(3, {}) -- a braqué la zone 3, aucun objet
local zero = profile(0, { Z5 }) -- aucun braquage, un cadeau de zone 5
local old = profile(nil, { Z5 }) -- profil sans le champ : comme avant partout

for _, case in { { "fourgon", VAN, VanCfg.Rewards }, { "classement", WEEKLY, WeeklyCfg.Rewards } } do
	local name, key, tiers = case[1], case[2], case[3]
	local ok, bestZone = pcall(extract, key)
	check(ok and type(bestZone) == "function", `{name} : bestZone extraite ({if ok then "ok" else tostring(bestZone)})`)
	if ok and type(bestZone) == "function" then
		local za, zb, z0, zo = bestZone(ada), bestZone(bob), bestZone(zero), bestZone(old)
		local top, box = tiers[1].Rule, tiers[3].Rule
		local adaTop, adaBox, bobTop = ZoneBoxOdds.Zone(top, za), ZoneBoxOdds.Zone(box, za), ZoneBoxOdds.Zone(top, zb)
		print(`[giftzone] {SCENARIO} {name} : Ada {za} (Top3 {tostring(adaTop)}, Box {tostring(adaBox)}) ; Bob {zb} (Top3 {tostring(bobTop)}) ; zéro {z0} ; sans champ {zo}`)
		check(za == w.ada, `{name} : Ada (braqué zone 1, cadeau zone 5) : référence {w.ada}`)
		check(adaTop == w.adaTop, `{name} : Ada, colis Top 3 : zone {w.adaTop}`)
		check(adaBox == w.adaBox, `{name} : Ada, colis ordinaire : zone {w.adaBox}`)
		check(zb == w.bob and bobTop == w.bobTop, `{name} : Bob (braqué zone 3, aucun objet) : référence {w.bob}, Top 3 zone {w.bobTop}`)
		check(z0 == w.zero, `{name} : BestHeistZone 0 et cadeau zone 5 : référence {w.zero}`)
		check(zo == w.old, `{name} : profil sans BestHeistZone : meilleure zone des objets ({w.old})`)
		check(ada.BestHeistZone == 1 and ada.Items.u1 ~= nil and ada.Items.u1.Id == Z5, `{name} : le profil n'est pas modifié`)
	end
end
