--!nocheck
-- Banc correctifsvol, partie « vitrine » (B3) : voir run.sh. Vrais WindowService, StoreHeistService, Heist/HeistStores et
-- Shared/RefusedHit sur le faux Roblox du banc a202 (comme greedyfix). Ana casse A, y entre et ressort avant la fin du
-- chrono (10 s) : sortie libre (StoreReentryFree). Ce que le serveur accepte et ce que son client croit doivent concorder.
local ON = CV_PASS == "on"
moduleScript(folder(SERVICES, "Heist"), "HeistStores", "server/Services/Heist/HeistStores.luau")
startAll(true)
local Features = sharedModule("Config/Features")
local RefusedHit = sharedModule("RefusedHit")
local A = player("Ana", Vector3.new(60, 3, 10))
PROFILES[A].Stats.Strength = 100
flush()
local ID_A = STORE_A:GetAttribute("StoreId")
local function windowOf(store) return store:FindFirstChild("Window") end
local function idOf(store) return windowOf(store):GetAttribute("WindowId") end
local function hitsOf(store)
	return #remotes("WindowHit", function(e) return e.to == A and e.args[1] == idOf(store) and e.args[3] == A end)
end
-- true si le serveur compte le coup d'Ana sur la vitrine de `store`.
local function hit(store)
	local before = hitsOf(store)
	equipCasse(A)
	local pos = windowOf(store).Position
	local side = if pos.Z > 0 then -1 else 1
	moveTo(A, Vector3.new(pos.X, 3, pos.Z + side * 3), Vector3.new(0, 0, -side))
	fireAs(A, "HitWindow", idOf(store))
	advance(0.25)
	return hitsOf(store) > before
end
-- Raison pour laquelle le client d'Ana joue muet un coup sur `store` (RefusedHit, la fonction que lit HitController).
local function clientRefusal(store)
	return RefusedHit.windowRefused({ Player = A, Model = store, Kind = "NPC", WindowId = idOf(store), Position = windowOf(store).Position, Now = Workspace:GetServerTimeNow() })
end

section("0. Réglages (" .. CV_PASS .. ")")
if ON then
	check(Features.HeistFixes2212 == true and Features.HeistFixes2212Dev == true, "0a HeistFixes2212 et …Dev allumés")
else
	check(not Features.HeistFixes2212 and not Features.HeistFixes2212Dev, "0a HeistFixes2212 et …Dev coupés (ou absents)")
end
check(Features.StoreReentryFree == true and Features.NpcWindowRegen == true and Features.RefusedHitNoFx == true and Features.OneWindowAtATime == false, "0b StoreReentryFree, NpcWindowRegen, RefusedHitNoFx allumés ; OneWindowAtATime coupé par le banc")
check(Balance.Heist.Duration == 10, "0c chrono de 10 s")

section("1. Ana casse A et y entre : B est refusé des deux côtés")
for _ = 1, 30 do
	if STORE_A:GetAttribute("HeistOpen") == true then break end
	hit(STORE_A)
end
check(STORE_A:GetAttribute("HeistOpen") == true, "1a A cassé")
local broken = now()
standAt(A, STORE_A, 1)
advance(0.5)
check(A:GetAttribute("HeistStores") == ID_A and clientRefusal(STORE_B) == "OneHeist", "1b dedans : son client sait que B est refusé")

section("2. Ana ressort avant la fin du chrono : sortie libre")
moveTo(A, Vector3.new(65, 3, 0), Vector3.new(0, 0, 1))
advance(0.5)
check(now() - broken < 10 and STORE_A:GetAttribute("HeistOpen") == true, "2a chrono pas fini, A encore ouvert")
local refusal = clientRefusal(STORE_B)
if ON then
	check(A:GetAttribute("HeistStores") == nil, "2b plus aucun magasin en cours (lu " .. tostring(A:GetAttribute("HeistStores")) .. ")")
	check(refusal == nil, "2c son client joue le coup normalement (son, fissure)")
else
	check(A:GetAttribute("HeistStores") == ID_A, "2b coupé : A toujours publié, comme avant (le défaut)")
	check(refusal == "OneHeist", "2c coupé : son client joue le coup muet, comme avant")
end
check(hit(STORE_B), "2d le serveur compte son coup sur B (dans les deux cas)")

section("3. Elle rentre dans A : de nouveau en braquage")
standAt(A, STORE_A, 1)
advance(0.5)
check(now() - broken < 10, "3a chrono pas fini")
check(A:GetAttribute("HeistStores") == ID_A and clientRefusal(STORE_B) == "OneHeist", "3b A de nouveau publié, B refusé chez elle")
summary("banc correctifsvol vitrine " .. CV_PASS)
