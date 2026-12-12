--!nocheck
-- l795 (L-795 point 1) : un vigile de jour qui court après un joueur et qui est lui-même dans le volume Bounds d'un magasin
-- PNJ court au plus à Balance.SafeZoneSpeed.WalkSpeed (la vitesse que le magasin impose au joueur) ; dehors, rien ne
-- change. L795_ON (pre.<scénario>.luau) : interrupteur allumé (match) ou coupé (matchoff, PROD : comme avant).
-- Magasins : TEST (ajouté ici, Bounds x de 136 à 164, z de 47 à 73) pour le calcul sur vigile simulé ; STORE_A du
-- harnais (Bounds x de 51 à 79, z de 32 à 58, GuardSpawn dedans) pour le vrai vigile.
-- Régressions attrapées : vigile pas limité quand le joueur est déjà sorti (le cas de Clément) ; limite qui mord dehors ;
-- limite qui mord coupé (PROD) ; vigile de nuit, sans cible ou en retour limités ; la règle du 09/12 (0,92 × le joueur dans
-- le magasin) perdue ou dépassée.
local ON = L795_ON

do
	local guardFolder = folder(SERVICES, "Guard")
	moduleScript(guardFolder, "StoreSpeed", "server/Services/Guard/StoreSpeed.luau")
	moduleScript(guardFolder, "Switch", "server/Services/Guard/Switch.luau")
end
TEST_STORE = make("Model", { Name = "STORE_Z9_BancVitesse" }, MAP)
make("Part", { Name = "Bounds", Anchored = true, CanCollide = false, CanQuery = false, Transparency = 1, Size = Vector3.new(28, 12, 26), CFrame = CFrame.new(150, 6, 60) }, TEST_STORE)
make("Part", { Name = "Floor", Anchored = true, Size = Vector3.new(60, 1, 80), CFrame = CFrame.new(150, -0.5, 45) }, TEST_STORE)
TEST_STORE:SetAttribute("Zone", 99)
addTag(TEST_STORE, "NPCStore")

startServer()
setStrict(true)
local Balance = sharedModule("Config/Balance")
local Features = sharedModule("Config/Features")
local SAFE = Balance.SafeZoneSpeed.WalkSpeed
local FACTOR = Balance.StoreSpeedCap.GuardFactor
local IN_T = Vector3.new(150, 3, 62)
local IN_T2 = Vector3.new(144, 3, 66)
local OUT_T = Vector3.new(150, 3, 20)
local StoreSpeed = requireModule(SERVICES.Guard.StoreSpeed, "server")
local function speedOf(player)
	return humanoidOf(player).WalkSpeed
end
local function activeGuards()
	local found = Workspace:FindFirstChild("ActiveGuards")
	local list = {}
	if found then
		for _, child in found:GetDescendants() do
			if child:IsA("Humanoid") then
				table.insert(list, child)
			end
		end
	end
	return list
end
local function inStoreA(position)
	return position.X >= 51 and position.X <= 79 and position.Z >= 32 and position.Z <= 58 and position.Y >= 0 and position.Y <= 12
end
local probe = make("Part", { Name = "SondeVigile", Anchored = true, CanCollide = false, Size = Vector3.new(2, 2, 1), CFrame = CFrame.new(IN_T) }, Workspace)

section(`X0 Réglages ({if ON then "allumé" else "coupé"})`)
check(Features.GuardStoreSpeedMatch == ON and Features.GuardStoreSpeedMatchDev == ON, `X0a GuardStoreSpeedMatch et …Dev = {ON}`)
check(StoreSpeed.MatchOn() == ON, `X0b Guard/StoreSpeed.MatchOn() = {ON}`)
check(StoreSpeed.StoreWalk() == SAFE and SAFE > 0, `X0c StoreWalk() = Balance.SafeZoneSpeed.WalkSpeed ({SAFE})`)
check(StoreSpeed.On() == true, "X0d la règle du 09/12 (StoreSpeedCap) reste allumée")

section("X1 Calcul pur (Guard/StoreSpeed.Match)")
check(StoreSpeed.Match(50, true, 40) == 40, "X1a vigile dans le magasin, 50 demandé : 40")
check(StoreSpeed.Match(30, true, 40) == 30, "X1b jamais plus que la vitesse du code (30)")
check(StoreSpeed.Match(50, false, 40) == 50, "X1c vigile dehors : inchangé")
check(StoreSpeed.Match(50, true, 0) == 50, "X1d vitesse du magasin illisible : inchangé")
check(StoreSpeed.GuardInStore(probe) == true, "X1e sonde dans le magasin TEST : dedans")
probe.CFrame = CFrame.new(OUT_T)
check(StoreSpeed.GuardInStore(probe) == false, "X1f sonde dans la rue : dehors")
check(StoreSpeed.GuardInStore(nil) == false, "X1g sans HumanoidRootPart : dehors")

section("X2 GuardService._StoreCap sur un vigile simulé")
local bob = join("Bob", newProfile())
wait = function(seconds)
	advance(seconds or 0.6)
end
wait(1)
place(bob, OUT_T + Vector3.new(4, 0, 0))
settle()
wait()
check(not Stats.InStore(bob), "X2a Bob dans la rue (pas dans un magasin)")
probe.CFrame = CFrame.new(IN_T)
local fake = { kind = "Day", store = STORE_A, state = "Chase", target = bob, model = TEST_STORE, root = probe }
local want = if ON then SAFE else 100
check(Guard._StoreCap(fake, 100) == want, `X2b vigile dans le magasin, Bob dehors : {want} (lu {Guard._StoreCap(fake, 100)})`)
check(Guard._StoreCap(fake, SAFE * 0.5) == SAFE * 0.5, "X2c plus lent que le magasin : inchangé")
probe.CFrame = CFrame.new(OUT_T)
check(Guard._StoreCap(fake, 100) == 100, "X2d vigile dehors : inchangé")
probe.CFrame = CFrame.new(IN_T)
fake.kind = "Night"
check(Guard._StoreCap(fake, 100) == 100, "X2e vigile de nuit : inchangé")
fake.kind = "Day"
fake.state = "Return"
check(Guard._StoreCap(fake, 100) == 100, "X2f retour : inchangé")
fake.state = "Patrol"
check(Guard._StoreCap(fake, 100) == 100, "X2g ronde sans joueur repéré : inchangé")
fake.state = "Chase"
fake.target = nil
check(Guard._StoreCap(fake, 100) == 100, "X2h poursuite sans cible : inchangé")
fake.target = bob
fake.root = nil
check(Guard._StoreCap(fake, 100) == 100, "X2i vigile sans HumanoidRootPart : inchangé")
fake.root = probe
walk(bob, IN_T2)
arrive(bob, 30)
wait()
check(Stats.InStore(bob), "X2j Bob entré dans le magasin TEST")
local both = math.min(FACTOR * speedOf(bob), if ON then SAFE else math.huge)
check(near(Guard._StoreCap(fake, 100), both, 1e-6), `X2k Bob et vigile dedans : la plus basse des deux règles, {both} (lu {Guard._StoreCap(fake, 100)})`)
walk(bob, OUT_T + Vector3.new(4, 0, 0))
arrive(bob, 30)
wait()

section("X3 Vrai vigile : dans son magasin sous la vitesse du magasin, joueur dehors ; sorti, sa vitesse")
local adaData = newProfile()
adaData.Stats.Speed = 1e30 -- très rapide : la poursuite du vigile (calée sur le fuyard) dépasse la vitesse du magasin
local ada = join("Ada", adaData)
wait(1)
place(ada, Vector3.new(95, 3, 8))
settle()
wait()
check(not Stats.InStore(ada), "X3a Ada dans la rue")
check(Guard.ChaseIntruder(ada, STORE_A) == true, "X3b un vigile sort de STORE_A pour Ada (ChaseIntruder)")
walk(ada, Vector3.new(300, 3, 4))
local inside, over, capped, outsideFast, worst = 0, 0, 0, 0, -math.huge
for _ = 1, 30 * 8 do
	advance(FRAME)
	for _, h in activeGuards() do
		local root = h.Parent and h.Parent:FindFirstChild("HumanoidRootPart")
		if root and h.WalkSpeed > 0 then
			if inStoreA(root.Position) then
				inside += 1
				worst = math.max(worst, h.WalkSpeed - SAFE)
				if h.WalkSpeed > SAFE + 1e-3 then
					over += 1
				elseif near(h.WalkSpeed, SAFE, 1e-3) then
					capped += 1
				end
			elseif h.WalkSpeed > SAFE + 0.5 then
				outsideFast += 1
			end
		end
	end
end
check(inside > 0, `X3c vigile vu en course dans STORE_A ({inside} images)`)
if ON then
	check(over == 0, `X3d dans le magasin : jamais au-dessus de {SAFE} ({over} images au-dessus, pire écart {worst})`)
	check(capped > 0, `X3e la limite a mordu ({capped} images à {SAFE})`)
else
	check(over > 0, `X3d coupé : au-dessus de {SAFE} dans le magasin, comme avant ({over} images, pire écart {worst})`)
end
check(outsideFast > 0, `X3f sorti du magasin : au-dessus de {SAFE}, rien ne change ({outsideFast} images)`)

summary(`scénario {if ON then "match" else "matchoff"}`)
