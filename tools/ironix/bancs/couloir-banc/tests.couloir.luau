--!nocheck
-- Banc couloir, partie 2 (Cantin 10/12, Features.CorridorSpeedScale), scénarios « couloir » (allumé) et « couloiroff »
-- (coupé, comme avant) : vrais StatsService, AntiCheatService, CarryService… sur le harnais du banc a426 et le magasin TEST
-- du banc storespeed (Features.StoreSpeedCap allumé dans les deux). Zone safe du harnais : x de −425 à 25 ; la rue (le
-- couloir) : x > 25 ; magasin TEST : x de 136 à 164, z de 47 à 73. Arbre à l'échelle 1 d'a198 (REAL_SPEED_SCALE = 1).
-- Allumé : dans la rue, la marche × CorridorSpeedScale ; dans la zone safe et dans le magasin, la vitesse d'avant ; aucune
-- détection de l'anti-triche aux passages d'une vitesse à l'autre. Coupé : facteur 1 partout.

do
	local guardFolder = folder(SERVICES, "Guard")
	moduleScript(guardFolder, "StoreSpeed", "server/Services/Guard/StoreSpeed.luau")
	moduleScript(guardFolder, "Switch", "server/Services/Guard/Switch.luau")
end
TEST_STORE = make("Model", { Name = "STORE_Z9_BancCouloir" }, MAP)
make("Part", {
	Name = "Bounds",
	Anchored = true,
	CanCollide = false,
	CanQuery = false,
	Transparency = 1,
	Size = Vector3.new(28, 12, 26),
	CFrame = CFrame.new(150, 6, 60),
}, TEST_STORE)
make("Part", { Name = "Floor", Anchored = true, Size = Vector3.new(60, 1, 80), CFrame = CFrame.new(150, -0.5, 45) }, TEST_STORE)
TEST_STORE:SetAttribute("Zone", 99)
addTag(TEST_STORE, "NPCStore")

startServer()
setStrict(true)
local Balance = sharedModule("Config/Balance")
local Features = sharedModule("Config/Features")
local ON = SCENARIO_ON == true
local K = if ON then 1.4 else 1 -- Cantin 11/12 : 1,4 (2,671 le 10/12)
local HUB = Balance.Stats.HubRealSpeedScale
local SAFE = Balance.SafeZoneSpeed.WalkSpeed
local SAFE_STOLEN = SAFE * Balance.SafeZoneSpeed.StolenItemMultiplier
-- Valeurs attendues écrites ici (pas relues dans RealSpeedScale) : la règle elle-même.
local MAX = Balance.Stats.MaxWalkSpeed * HUB * K
local NEWBIE = Balance.Stats.BaseWalkSpeed * HUB * K
local STOLEN = 16 * HUB * K
local IN_T = Vector3.new(150, 3, 62) -- dans le magasin TEST
local OUT_T = Vector3.new(150, 3, 20) -- dans la rue, devant lui
local ROAD = Vector3.new(40, 3, 0) -- dans la rue, près du bord de la zone safe
local function speedOf(player)
	return humanoidOf(player).WalkSpeed
end
local function wait(seconds)
	advance(seconds or 0.6)
end
local label = if ON then "allumé" else "coupé"

section(`C0 Réglages ({label})`)
check(Features.StoreSpeedCap == true, "C0a Features.StoreSpeedCap allumé (pre)")
check(Features.CorridorSpeedScale == ON, `C0b Features.CorridorSpeedScale {label}`)
check(Balance.Stats.CorridorSpeedScale == K, `C0c Balance.Stats.CorridorSpeedScale = {K} (lu {Balance.Stats.CorridorSpeedScale})`)
check(Balance.Stats.RealSpeedScale == HUB * K, `C0d RealSpeedScale = HubRealSpeedScale × {K} (lu {Balance.Stats.RealSpeedScale}, hub {HUB})`)
check(SAFE == 20 * HUB, `C0e zone safe : 20 × l'échelle du hub, comme avant (lu {SAFE})`)
check(near(Balance.Carry.StolenItemWalkSpeed, STOLEN, 1e-9), `C0f porteur d'un objet volé : {STOLEN} (lu {Balance.Carry.StolenItemWalkSpeed})`)

local adaData = newProfile()
adaData.Stats.Speed = 1e30 -- plafond de la marche
local ada = join("Ada", adaData)
local bob = join("Bob", newProfile()) -- joueur neuf
wait(1)
place(ada, OUT_T)
place(bob, OUT_T + Vector3.new(4, 0, 0))
settle()

section("C1 Dans le couloir : la marche × le facteur")
check(near(speedOf(ada), MAX, 1e-3), `C1a Ada au plafond dans la rue : {MAX} (lu {speedOf(ada)})`)
check(near(speedOf(bob), NEWBIE, 1e-3), `C1b Bob (joueur neuf) dans la rue : {NEWBIE} (lu {speedOf(bob)})`)
Stats.SetSpeedModifier(bob, "Carry", Balance.Carry.NPCBoxSpeedMultiplier)
check(near(speedOf(bob), NEWBIE * Balance.Carry.NPCBoxSpeedMultiplier, 1e-3), `C1c colis PNJ dans la rue : {NEWBIE * Balance.Carry.NPCBoxSpeedMultiplier} (lu {speedOf(bob)})`)
Stats.SetSpeedModifier(bob, "Carry", nil)
Stats.SetFixedSpeed(bob, Balance.Carry.StolenItemWalkSpeed, SAFE_STOLEN)
check(near(speedOf(bob), STOLEN, 1e-3), `C1d objet volé dans la rue : {STOLEN} (lu {speedOf(bob)})`)

section("C2 Dans le magasin PNJ : la vitesse d'avant (zone safe)")
walk(ada, IN_T)
arrive(ada, 30)
wait()
check(Stats.InStore(ada), `C2a Ada dans le magasin (en {rootOf(ada).Position})`)
check(near(speedOf(ada), SAFE, 1e-3), `C2b Ada dans le magasin : {SAFE} (lu {speedOf(ada)})`)

section("C3 Dans la zone safe : la vitesse d'avant")
walk(bob, HUB_CENTER)
arrive(bob, 60)
wait()
check(near(speedOf(bob), SAFE_STOLEN, 1e-3), `C3a Bob avec l'objet volé dans la zone safe : {SAFE_STOLEN} (lu {speedOf(bob)})`)
Stats.SetFixedSpeed(bob, nil)
check(near(speedOf(bob), SAFE, 1e-3), `C3b Bob dans la zone safe : {SAFE} (lu {speedOf(bob)})`)
walk(ada, HUB_CENTER + Vector3.new(0, 0, -6))
arrive(ada, 60)
wait()
check(near(speedOf(ada), SAFE, 1e-3), `C3c Ada dans la zone safe : {SAFE} (lu {speedOf(ada)})`)
check(near(ada:GetAttribute("WalkSpeed"), MAX, 1e-3), `C3d attribut WalkSpeed d'Ada : la formule du couloir ({ada:GetAttribute("WalkSpeed")})`)

section("C4 Passages couloir ↔ zone safe ↔ magasin : aucune détection de l'anti-triche")
for i = 1, 6 do -- de part et d'autre du bord de la zone safe (x = 25)
	walk(ada, Vector3.new(if i % 2 == 1 then 45 else 5, 3, -10))
	arrive(ada, 30)
end
for i = 1, 6 do -- de part et d'autre du bord du magasin
	walk(ada, if i % 2 == 1 then OUT_T else IN_T)
	arrive(ada, 30)
end
walk(ada, ROAD)
arrive(ada, 30)
wait(1.5)
check(strikes(ada) == 0 and strikes(bob) == 0, `C4a aucune détection (Ada {strikes(ada)}, Bob {strikes(bob)}, journal {detections()})`)
check(near(speedOf(ada), MAX, 1e-3), `C4b Ada finit dans la rue : {MAX} (lu {speedOf(ada)})`)

summary(`scénario couloir ({label})`)
