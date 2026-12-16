--!nocheck
-- Banc giftvan (T-805, Cantin 14/12, Features.GiftZoneVanWeekly) : la zone du colis offert par le fourgon blindé et par le
-- classement de la semaine, par le VRAI chemin du cadeau :
--   classement : WeeklyLeaderboardService (vrai) lit le top d'une semaine finie dans un OrderedDataStore en mémoire, sa
--     boucle Step règle les récompenses en attente (Pending) et donne le colis par le vrai UnboxService.GiveZoneBoxItem ;
--   fourgon : ArmoredVanService (vrai) part (crochet de Studio), reçoit des coups, casse ; la récompense de chaque casseur
--     passe par reward -> giveItem (objet dans l'inventaire, rayon refusé) ou dropFor (colis posé sur un rayon d'événement).
-- Attentes en littéraux, par scénario (run.sh) : on, off (GiftZoneVanWeekly coupé), sansref (HeistZoneReference coupé),
-- v2 (fourgon V2 allumé, comme en PROD : la règle des cadeaux n'y est pas lue).
local ItemsCfg = sharedModule("Config/Items")
local FeaturesCfg = sharedModule("Config/Features")
local WeeklyCfg = sharedModule("Config/WeeklyLeaderboard")
local ZonesCfg = sharedModule("Config/Zones")
local LiveFeatures = sharedModule("LiveFeatures")
check(#ZonesCfg == 6, "6 zones")
print("[giftvan] burst", tostring(FeaturesCfg.ArmoredVanBurst), tostring(sharedModule("Config/ArmoredVan").BurstBoxes), tostring(SERVICES:FindFirstChild("StoreHeistService")), tostring(SERVICES:FindFirstChild("StoreHeistService") and SERVICES:FindFirstChild("StoreHeistService"):IsA("ModuleScript")))

local function firstItemOfZone(z)
	local ids = {}
	for id, def in ItemsCfg.ById do
		if def.Zone == z then table.insert(ids, id) end
	end
	table.sort(ids)
	return ids[1]
end
local Z3 = firstItemOfZone(3)
check(Z3 ~= nil, "un objet de la zone 3 existe")
print(`[giftvan] {SCENARIO} : GiftZoneVanWeekly={tostring(FeaturesCfg.GiftZoneVanWeekly)} HeistZoneReference={tostring(FeaturesCfg.HeistZoneReference)} ArmoredVanV2={tostring(FeaturesCfg.ArmoredVanV2)} On(GiftZoneVanWeekly)={tostring(LiveFeatures.On("GiftZoneVanWeekly"))} objet z3={tostring(Z3)}`)

-- Profils : { heist = BestHeistZone (nil : champ absent), z3 = possède un objet de zone 3 }
local NAN = 0 / 0
local ROSTER = {
	{ name = "Ada", heist = 1, z3 = true, top = true }, -- rang 1 : Top 3 (zone suivante)
	{ name = "Bob", heist = 3, z3 = false, top = true }, -- rang 2 : Top 3
	{ name = "Cy", heist = 1, z3 = true }, -- le cas du brief : braqué zone 1, objet de zone 3
	{ name = "Di", heist = 99, z3 = false }, -- hors bornes (haut) : borné à la zone 6
	{ name = "Ed", heist = 0, z3 = true }, -- hors bornes (bas) : borné à 1
	{ name = "Fy", heist = -3, z3 = true }, -- négatif : borné à 1
	{ name = "Gil", heist = 2.7, z3 = false }, -- décimal : arrondi par le bas
	{ name = "Hal", heist = nil, z3 = true }, -- profil sans le champ : comme avant
	{ name = "Ivy", heist = NAN, z3 = true }, -- NaN : comme avant
}
-- Zone du colis, par scénario (Top 3 : zone de référence + 1 ; les autres : la zone de référence). off et sansref : la
-- meilleure zone des objets (3 avec l'objet, 1 sans), comme avant.
local WANT = {
	on = { Ada = 2, Bob = 4, Cy = 1, Di = 6, Ed = 1, Fy = 1, Gil = 2, Hal = 3, Ivy = 3 },
	off = { Ada = 4, Bob = 2, Cy = 3, Di = 1, Ed = 3, Fy = 3, Gil = 1, Hal = 3, Ivy = 3 },
}
WANT.sansref = WANT.off
WANT.v2 = WANT.on
local want = WANT[SCENARIO]
assert(want, "scénario inconnu")

local WEEK = nil -- semaine du serveur, posée avant les profils du classement
local function giftProfile(spec)
	local d = newProfile8()
	if WEEK then d.WeeklyBoard = { Week = WEEK, BestIncome = 0, StealsAt = 0, Rewarded = {}, Pending = {} } end
	d.Tutorial = { Step = 13, Done = true }
	d.Lifetime = { Heists = 0, Steals = 0, Defenses = 0, PlaySeconds = 0 }
	d.BestHeistZone = spec.heist
	if spec.z3 then addItem(d, "seed1", Z3, nil, 3) end
	return d
end
local function newGifts(player)
	local out = {}
	for uid, entry in dataOf(player).Items do
		if uid ~= "seed1" then table.insert(out, { uid = uid, entry = entry }) end
	end
	return out
end
local nextId = 500
local function joinRoster(prefix, fillers)
	local players = {}
	for _, f in fillers do
		nextId += 1
		players[f.name] = { player = join(prefix .. f.name, giftProfile({ heist = 1 }), nextId), id = nextId }
	end
	for _, spec in ROSTER do
		nextId += 1
		players[spec.name] = { player = join(prefix .. spec.name, giftProfile(spec), nextId), id = nextId, spec = spec }
	end
	-- RewardService pose BestHeistZone au chargement (HeistZoneReference) : le profil « sans le champ » le perd ici, avant le cadeau.
	for _, spec in ROSTER do
		if spec.heist == nil then dataOf(players[spec.name].player).BestHeistZone = nil end
	end
	return players
end

startServer()
-- Gates de zone du fourgon (trajet).
for z = 1, 3 do
	local gate = make("Part", { Name = `Gate{z}`, Position = Vector3.new(0, 0, -200 * (z - 1)), Size = Vector3.new(10, 10, 10), Anchored = true }, Workspace)
	gate:SetAttribute("Zone", z)
	CollectionService:AddTag(gate, "ZoneGate")
end
advance(1)

------------------------------------------------------------------------------
section("Classement de la semaine : colis de la semaine finie")
if SCENARIO ~= "v2" then
	local Weekly = serverModule("WeeklyLeaderboardService")
	Workspace:SetAttribute("WeeklyBoardTest", "Rollover")
	flush()
	Workspace:SetAttribute("WeeklyBoardTest", "Rollover")
	flush()
	local week = WeeklyCfg.WeekOf(Weekly.Now())
	WEEK = week
	print(`[giftvan] semaine {week}, semaine finie {week - 1}`)
	check(week >= 2, "la semaine du serveur est au moins la 2e (une semaine finie existe)")
	-- Top de la semaine finie : Ada 1re, Bob 2e, 8 remplaçants, puis les autres (rang 11 et plus : colis de leur zone).
	local fillers = {}
	for i = 1, 8 do table.insert(fillers, { name = `F{i}` }) end
	local incomeStore = WeeklyCfg.StoreName("WeeklyIncome", false, week - 1)
	local ids = {}
	local nextRank = 0
	local function ranked(userId, value) STORE[incomeStore] = STORE[incomeStore] or { data = {}, reads = 0 }; STORE[incomeStore].data[tostring(userId)] = WeeklyCfg.Encode("WeeklyIncome", value) end
	local base = nextId
	-- ids prévus : joinRoster donne base+1.. dans l'ordre fillers puis ROSTER
	local order = {}
	for _, f in fillers do table.insert(order, f.name) end
	for _, s in ROSTER do table.insert(order, s.name) end
	local value = {}
	value.Ada, value.Bob = 9e9, 8e9
	for i = 1, 8 do value[`F{i}`] = 7e9 - i * 1e8 end
	local k = 0
	for _, s in ROSTER do
		if not s.top then k += 1 value[s.name] = 1e6 - k * 1e3 end
	end
	for i, name in order do ranked(base + i, value[name]) end
	local roster = joinRoster("W_", fillers)
	check(dataOf(roster.Hal.player).BestHeistZone == nil, "classement : Hal n'a pas de BestHeistZone")
	for _, p in roster do
		local board = dataOf(p.player).WeeklyBoard
		if board and board.Week == week then table.insert(board.Pending, week - 1) end -- la semaine finie attend sa récompense
	end
	check(roster.Ada.id == base + #fillers + 1, "ids prévus du classement")
	advance(130) -- ReadInterval : la lecture suivante règle les semaines qui attendent
	check(STORE[incomeStore].reads >= 1, `le top de la semaine finie a été lu ({STORE[incomeStore].reads} lecture(s))`)
	for _, spec in ROSTER do
		local p = roster[spec.name]
		local gifts = newGifts(p.player)
		local z = gifts[1] and gifts[1].entry.Zone
		print(`[giftvan] classement {SCENARIO} : {spec.name} (BestHeistZone {tostring(spec.heist)}, objet z3 {tostring(spec.z3)}) : {#gifts} colis, zone {tostring(z)}`)
		check(#gifts == 1, `classement : {spec.name} reçoit un colis`)
		check(z == want[spec.name], `classement : {spec.name} : zone {want[spec.name]}`)
	end
	local ada = dataOf(roster.Ada.player)
	check(ada.BestHeistZone == 1 and ada.Items.seed1 ~= nil, "classement : le profil d'Ada n'est pas modifié (BestHeistZone, objet)")
else
	print("[giftvan] scénario v2 : classement de la semaine sans objet ici (le classement ne dépend pas du fourgon V2)")
end

------------------------------------------------------------------------------
local function runVan(mode, prefix, label)
	SHELF_MODE = mode
	SHELVES = {}
	local fillers = { { name = "D1" }, { name = "D2" }, { name = "D3" } }
	local roster = joinRoster(prefix, {})
	WEEK = nil
	local doms = {}
	for _, f in fillers do
		nextId += 1
		doms[f.name] = { player = join(prefix .. f.name, giftProfile({ heist = 1 }), nextId), id = nextId }
	end
	advance(1.5)
	local before = #WIN_BROKEN
	check(#WIN_HIT >= 1 and #WIN_BROKEN >= 1, `{label} : le fourgon a branché WindowService (OnHit, OnBroken)`)
	Workspace:SetAttribute("ArmoredVanNow", true)
	flush()
	advance(0.2)
	local van = nil
	for _, d in Workspace:GetDescendants() do
		if d:GetAttribute("EndsAt") ~= nil or d.Name == "ENV_Event_ArmoredVan" or d.Name == "ArmoredVan" then van = d break end
	end
	-- coups : Ada 1500, Bob 1400, doublure 1300 : rang 1 à 3 (Top 3) ; les autres : 100 à 190 (Box, zone de référence)
	local dmg = { Ada = 5000, Bob = 4800 }
	for _, f in fillers do dmg[f.name] = 4600 end
	local k = 0
	for _, s in ROSTER do
		if not s.top then k += 1 dmg[s.name] = 700 - k * 20 end
	end
	local function pl(name) return (roster[name] or doms[name]).player end
	for name, d in dmg do
		for _, fn in WIN_HIT do fn(pl(name), "Event_ArmoredVan", "Event", van, d) end
	end
	for _, fn in WIN_BROKEN do fn({ WindowId = "Event_ArmoredVan" }) end
	flush()
	advance(0.5)
	return roster, doms
end

section("Fourgon blindé : objet du colis dans l'inventaire (rayon refusé)")
if SCENARIO ~= "v2" then
	local roster = runVan("refuse", "VI_", "fourgon inventaire")
	for _, spec in ROSTER do
		local gifts = newGifts(roster[spec.name].player)
		local z = gifts[1] and gifts[1].entry.Zone
		print(`[giftvan] fourgon (inventaire) {SCENARIO} : {spec.name} : {#gifts} objet(s), zone {tostring(z)}`)
		check(#gifts == 1, `fourgon inventaire : {spec.name} reçoit un objet`)
		check(z == want[spec.name], `fourgon inventaire : {spec.name} : zone {want[spec.name]}`)
	end
	local a = dataOf(roster.Ada.player)
	check(a.BestHeistZone == 1 and a.Items.seed1 ~= nil, "fourgon : le profil d'Ada n'est pas modifié")

	section("Fourgon blindé : colis jailli sur un rayon d'événement")
	roster = runVan("ok", "VB_", "fourgon rayon")
	local byUser = {}
	for _, shelf in SHELVES do
		local uid = tonumber(string.match(shelf.Id, "_(%d+)$"))
		if uid then byUser[uid] = shelf end
	end
	for _, spec in ROSTER do
		local shelf = byUser[roster[spec.name].id]
		print(`[giftvan] fourgon (rayon) {SCENARIO} : {spec.name} : zone {tostring(shelf and shelf.Zone)}`)
		check(shelf ~= nil and shelf.Zone == want[spec.name], `fourgon rayon : {spec.name} : colis de la zone {want[spec.name]}`)
		check(#newGifts(roster[spec.name].player) == 0, `fourgon rayon : {spec.name} : rien dans l'inventaire`)
	end
else
	section("Fourgon V2 (PROD) : la règle des cadeaux n'est pas lue")
	local roster = runVan("ok", "V2_", "fourgon V2")
	local given = 0
	for _, spec in ROSTER do given += #newGifts(roster[spec.name].player) end
	check(given == 0, `fourgon V2 : aucun objet donné au casseur ({given})`)
	local legacy = 0
	for _, shelf in SHELVES do
		if string.match(shelf.Id, "_%d+_%d+$") then legacy += 1 end
	end
	check(legacy == 0, `fourgon V2 : aucun colis par casseur (zone du palier, pas BestHeistZone) ({legacy})`)
	check(#SHELVES == 1, `fourgon V2 : un seul rayon de colis au sol ({#SHELVES})`)
	if SHELVES[1] then print(`[giftvan] V2 : rayon {SHELVES[1].Id}, zone du palier {tostring(SHELVES[1].Zone)}, {#SHELVES[1].Spots} colis`) end
end

summary("scénario " .. SCENARIO)
