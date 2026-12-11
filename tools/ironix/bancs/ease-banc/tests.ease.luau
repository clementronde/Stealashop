--!nocheck
-- Banc ease (L-755 point 2, Cantin 11/12, Features.StoreSpeedEase) : vrais StatsService, AntiCheatService… sur le harnais du
-- banc a426 et le magasin TEST du banc storespeed. Allumé (« ease ») : entrer dans le magasin fait descendre la vitesse de
-- celle du couloir à celle de la zone safe en Balance.StoreSpeedCap.EaseSeconds, sans à-coup ; sortir la fait remonter ;
-- valeur finale exacte ; aucune détection de l'anti-triche. Coupé (« easeoff ») : saut net en un contrôle, comme avant.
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
local label = if ON then "allumé" else "coupé"
local HUB = Balance.Stats.HubRealSpeedScale
local SAFE = Balance.SafeZoneSpeed.WalkSpeed
local MAX = Balance.Stats.MaxWalkSpeed * HUB * Balance.Stats.CorridorSpeedScale -- 11/12 : facteur lu (1,4 depuis le 11/12)
local DUR = Balance.StoreSpeedCap.EaseSeconds
local IN_T = Vector3.new(150, 3, 62)
local OUT_T = Vector3.new(150, 3, 20)
local function speedOf(player)
	return humanoidOf(player).WalkSpeed
end

section(`E0 Réglages ({label})`)
check(Features.StoreSpeedCap == true, "E0a Features.StoreSpeedCap allumé (pre)")
check(Features.StoreSpeedEase == ON, `E0b Features.StoreSpeedEase {label}`)
check(DUR == 0.3, `E0c Balance.StoreSpeedCap.EaseSeconds = 0,3 (lu {DUR})`)
check(MAX > SAFE * 1.5, `E0d la vitesse du couloir ({MAX}) est bien au-dessus de celle de la zone safe ({SAFE})`)

local adaData = newProfile()
adaData.Stats.Speed = 1e30
local ada = join("Ada", adaData)
advance(1)
place(ada, OUT_T)
settle()
check(near(speedOf(ada), MAX, 1e-3), `E1 Ada au plafond dans la rue : {MAX} (lu {speedOf(ada)})`)

-- Enregistre la WalkSpeed et InStore à chaque image.
local samples = {}
ON_FRAME = function()
	table.insert(samples, { t = now(), v = speedOf(ada), inStore = Stats.InStore(ada) })
end

section("E2 Entrée dans le magasin")
samples = {}
walk(ada, IN_T)
arrive(ada, 30)
advance(1)
local tIn, tEnd, steps, monotone, belowFinal, aboveStart = nil, nil, 0, true, false, false
local prev = MAX
for _, s in samples do
	if tIn == nil and s.inStore then
		tIn = s.t
	end
	if s.v < prev - 1e-9 and s.v > SAFE + 1e-6 and s.v < MAX - 1e-6 then
		steps += 1
	end
	if s.v > prev + 1e-9 then
		monotone = false
	end
	if s.v < SAFE - 1e-6 then
		belowFinal = true
	end
	if s.v > MAX + 1e-6 then
		aboveStart = true
	end
	if tEnd == nil and tIn ~= nil and math.abs(s.v - SAFE) < 1e-9 then
		tEnd = s.t
	end
	prev = s.v
end
check(near(speedOf(ada), SAFE, 1e-9), `E2a valeur finale exacte dans le magasin : {SAFE} (lu {speedOf(ada)})`)
check(monotone and not belowFinal and not aboveStart, "E2b descente monotone, jamais sous la vitesse du magasin ni au-dessus du couloir")
check(tIn ~= nil and tEnd ~= nil, "E2c entrée et fin de descente repérées")
if tIn and tEnd then
	local d = tEnd - tIn
	if ON then
		check(steps >= 5, `E2d descente progressive : {steps} valeurs intermédiaires (au moins 5)`)
		check(d >= DUR - FRAME - 1e-6 and d <= DUR + 2 * FRAME, `E2e durée de la descente {d} s pour {DUR} s`)
	else
		check(steps == 0, `E2d saut net : {steps} valeur(s) intermédiaire(s) (0 attendue)`)
		check(d <= 2 * FRAME, `E2e saut net en {d} s`)
	end
end
check(strikes(ada) == 0, `E2f aucune détection de l'anti-triche (journal {detections()})`)

section("E3 Sortie du magasin")
samples = {}
walk(ada, OUT_T)
arrive(ada, 30)
advance(1)
local tOut, tTop, steps2, mono2, over = nil, nil, 0, true, false
prev = SAFE
for _, s in samples do
	if tOut == nil and not s.inStore then
		tOut = s.t
	end
	if s.v > prev + 1e-9 and s.v > SAFE + 1e-6 and s.v < MAX - 1e-6 then
		steps2 += 1
	end
	if s.v < prev - 1e-9 then
		mono2 = false
	end
	if s.v > MAX + 1e-6 then
		over = true
	end
	if tTop == nil and tOut ~= nil and math.abs(s.v - MAX) < 1e-9 then
		tTop = s.t
	end
	prev = s.v
end
check(near(speedOf(ada), MAX, 1e-9), `E3a valeur finale exacte dans la rue : {MAX} (lu {speedOf(ada)})`)
check(mono2 and not over, "E3b montée monotone, jamais au-dessus de la vitesse du couloir")
if ON and tOut and tTop then
	local d = tTop - tOut
	check(steps2 >= 5, `E3c montée progressive : {steps2} valeurs intermédiaires`)
	check(d >= DUR - FRAME - 1e-6 and d <= DUR + 2 * FRAME, `E3d durée de la montée {d} s pour {DUR} s`)
elseif not ON then
	check(steps2 == 0, `E3c saut net : {steps2} valeur(s) intermédiaire(s)`)
end
check(strikes(ada) == 0, `E3e aucune détection de l'anti-triche (journal {detections()})`)

section("E4 Passages répétés, étourdi pendant la rampe, retour")
for i = 1, 8 do
	walk(ada, if i % 2 == 1 then IN_T else OUT_T)
	arrive(ada, 30)
end
walk(ada, IN_T)
arrive(ada, 30)
Stats.SetSpeedModifier(ada, "BatStun", 0)
advance(FRAME)
check(speedOf(ada) == 0, `E4a étourdi : immobile tout de suite, jamais ralenti en douceur (lu {speedOf(ada)})`)
Stats.SetSpeedModifier(ada, "BatStun", nil)
advance(1)
check(near(speedOf(ada), SAFE, 1e-9), `E4b dans le magasin après l'étourdissement : {SAFE} (lu {speedOf(ada)})`)
walk(ada, OUT_T)
arrive(ada, 30)
advance(1)
check(near(speedOf(ada), MAX, 1e-9), `E4c retour dans la rue : {MAX} (lu {speedOf(ada)})`)
check(strikes(ada) == 0, `E4d aucune détection sur toute la séance (journal {detections()})`)
ON_FRAME = nil

summary(`scénario ease ({label})`)
