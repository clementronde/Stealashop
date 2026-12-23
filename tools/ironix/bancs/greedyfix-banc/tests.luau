--!nocheck
-- Banc greedyfix (audit 13/12 n° 9) : Alice casse la vitrine de A et n'y entre jamais ; Bob entre pendant le chrono et
-- reste dedans. Règle écrite (en-tête de StoreHeistService) : « Braquage fini = chrono fini et mains vides de colis PNJ ».
-- Attentes en littéraux, par scénario (GREEDY_MODE).
local FIX = GREEDY_MODE ~= "coupe"
local STEALTH = GREEDY_MODE ~= "sansstealth"
moduleScript(folder(SERVICES, "Heist"), "HeistStores", "server/Services/Heist/HeistStores.luau") -- lu par StoreHeistService
startAll(true)
local Features = sharedModule("Config/Features")
local ProductIds = sharedModule("Config/ProductIds")
local HeistStores = requireModule(SERVICES:FindFirstChild("Heist"):FindFirstChild("HeistStores"), "server")
local A = player("Alice", Vector3.new(60, 3, 10))
local B = player("Bob", Vector3.new(66, 3, 10))
PROFILES[A].Stats.Strength = 100
PROFILES[B].Stats.Strength = 100
flush()
local GREEDY = "Easy there, greedy! Finish your heist first."
local function windowOf(store) return store:FindFirstChild("Window") end
local function idOf(store) return windowOf(store):GetAttribute("WindowId") end
local function hitsOf(p, store)
	local id = idOf(store)
	return #remotes("WindowHit", function(e) return e.to == p and e.args[1] == id and e.args[3] == p end)
end
-- true si le coup de `p` sur la vitrine de `store` porte (WindowHit envoyé).
local function hit(p, store)
	local before = hitsOf(p, store)
	equipCasse(p)
	local pos = windowOf(store).Position
	local side = if pos.Z > 0 then -1 else 1
	moveTo(p, Vector3.new(pos.X, 3, pos.Z + side * 3), Vector3.new(0, 0, -side))
	fireAs(p, "HitWindow", idOf(store))
	advance(0.25)
	return hitsOf(p, store) > before
end
local function open(store) return store:GetAttribute("HeistOpen") == true end
local ID_A = STORE_A:GetAttribute("StoreId")

section("0. Réglages (" .. GREEDY_MODE .. ")")
if GREEDY_MODE == "dev" then
	check(ProductIds.IsDev == true, "0a jeu DEV simulé")
	check(Features.HeistGreedyFix == false and Features.HeistGreedyFixDev == true, "0b HeistGreedyFix = false (remis par le banc), …Dev = true")
else
	check(ProductIds.IsDev ~= true, "0a hors DEV (les …Dev ne jouent pas)")
	check(Features.HeistGreedyFix == FIX, "0b HeistGreedyFix = " .. tostring(FIX) .. " (lu " .. tostring(Features.HeistGreedyFix) .. ")")
end
check(FILE_ON == true, "0b2 fichier tel quel : HeistGreedyFix = true (PROD = DEV, Cantin 17/12)")
check(Features.StoreStealth == STEALTH and Features.GuardAlert == STEALTH, "0c StoreStealth et GuardAlert = " .. tostring(STEALTH))
check(Features.OneWindowAtATime == true and Features.RefusedHitNoFx == true, "0d OneWindowAtATime et RefusedHitNoFx allumés")
check(Balance.Heist.OneAtATimeMessage == GREEDY, "0e message « greedy » inchangé")
check(type(ID_A) == "string" and ID_A ~= "", "0f StoreId de A (" .. tostring(ID_A) .. ")")

section("1. HeistStores.Ids (règle publiée au client), magasins en littéraux")
local function ids(list)
	local out = HeistStores.Ids(A, list, nil)
	table.sort(out)
	return table.concat(out, ",")
end
local literal = {
	{ Id = "S1", Open = true, Breaker = A, Locked = {}, ChronoOver = true },
	{ Id = "S2", Open = true, Breaker = A, Locked = {}, ChronoOver = false },
	{ Id = "S3", Open = true, Breaker = A, Locked = {} }, -- ChronoOver absent : chrono pas fini
	{ Id = "S4", Open = false, Breaker = A, Locked = {}, ChronoOver = true },
	{ Id = "S5", Open = true, Breaker = A, Locked = { [A] = "Closed" }, ChronoOver = false },
}
local expectedIds = if FIX then "S2,S3" else "S1,S2,S3"
check(ids(literal) == expectedIds, "1a Ids = " .. expectedIds .. " (lu " .. ids(literal) .. ")")
check(table.concat(HeistStores.Ids(A, literal, { Kind = "NPCItem", StoreId = "S9" }), ","):find("S9", 1, true) ~= nil, "1b objet PNJ porté : son magasin reste dans la liste")

section("2. Alice casse A et n'y entre pas ; Bob entre pendant le chrono")
for _ = 1, 30 do
	if open(STORE_A) then break end
	hit(A, STORE_A)
end
check(open(STORE_A), "2a A cassée par Alice")
check(STORE_A:GetAttribute("HeistBreakerId") == A.UserId, "2b Alice est la casseuse de A")
standAt(B, STORE_A, 1)
advance(1)
check(A:GetAttribute("HeistStores") == ID_A, "2c chrono en cours : HeistStores d'Alice = A (lu " .. tostring(A:GetAttribute("HeistStores")) .. ")")
local t2 = now()
check(not hit(A, STORE_B), "2d chrono en cours : coup d'Alice sur B refusé (règle gardée)")
check(#notifiesSince(GREEDY, t2, A) == 1, "2e chrono en cours : 1 message « greedy » (lu " .. #notifiesSince(GREEDY, t2, A) .. ")")

section("3. Chrono fini, Alice jamais entrée dans A, mains vides")
advance(Balance.Heist.Duration + 2)
local t3 = now()
if STEALTH then
	check(open(STORE_A), "3a A encore ouvert (Bob dedans, StoreStealth)")
	check(B:GetAttribute("StealthStore") == ID_A, "3b Bob est dans A (StealthStore)")
else
	check(not open(STORE_A), "3a A fermé (sans StoreStealth)")
end
local free3 = hit(A, STORE_B)
local greedy3 = #notifiesSince(GREEDY, t3, A)
if FIX or not STEALTH then
	check(A:GetAttribute("HeistStores") == nil, "3c HeistStores d'Alice retiré (lu " .. tostring(A:GetAttribute("HeistStores")) .. ")")
	check(free3, "3d coup d'Alice sur B accepté")
	check(greedy3 == 0, "3e aucun message « greedy » (lu " .. greedy3 .. ")")
else
	-- Coupé : comme avant (le défaut de l'audit).
	check(A:GetAttribute("HeistStores") == ID_A, "3c coupé : HeistStores d'Alice = A, comme avant (lu " .. tostring(A:GetAttribute("HeistStores")) .. ")")
	check(not free3, "3d coupé : coup d'Alice sur B refusé, comme avant")
	check(greedy3 == 1, "3e coupé : 1 message « greedy », comme avant (lu " .. greedy3 .. ")")
	section("4. Coupé : Bob reste 60 s, puis sort")
	advance(60)
	check(open(STORE_A) and not hit(A, STORE_B), "4a coupé : 60 s plus tard, toujours refusé (comme avant)")
	moveTo(B, Vector3.new(66, 3, 10), Vector3.new(0, 0, 1))
	advance(1)
	check(hit(A, STORE_B), "4b coupé : Bob sorti, Alice frappe B (comme avant)")
end
summary("banc greedyfix " .. GREEDY_MODE)
