--!nocheck
-- Banc portes, partie « poids » (Cantin 21/12, Features.CarryWeightPhysics) : vrais CarryService et StatsService sur le
-- faux Roblox d'a202. Attentes en littéraux (courbe : t = log(kg/5)/log(10 000), lissée 3t² - 2t³ ; au bout 0,7 pour la vitesse et le saut, 0,8 pour la vitesse d'un objet volé à un joueur).
local ON = PO_PASS ~= "off"
startAll(true)
local Features = sharedModule("Config/Features")
local ItemWeight = sharedModule("ItemWeight")
local Zones = sharedModule("Config/Zones")
local Balance = sharedModule("Config/Balance")
local function close(a, b, e)
	return math.abs(a - b) <= (e or 1e-3)
end

section("0. Courbe (" .. PO_PASS .. ")")
check(Features.CarryWeightPhysics == ON, "0a interrupteur à la valeur de la passe")
for _, row in {
	{ 1, 1, 1 }, { 5, 1, 1 }, { 10, 0.9951, 0.9968 }, { 100, 0.9254, 0.9503 }, { 500, 0.85, 0.9 },
	{ 10000, 0.7242, 0.8162 }, { 50000, 0.7, 0.8 }, { 1e9, 0.7, 0.8 },
} do
	local s, j = ItemWeight.CarryFactors(row[1])
	local stolen, stolenJump = ItemWeight.CarryFactors(row[1], true)
	check(close(s, row[2], 0.0015) and close(j, row[2], 0.0015), `0b {row[1]} kg : vitesse et saut ×{row[2]} (lu {s}, {j})`)
	check(close(stolen, row[3], 0.0015) and stolenJump == j, `0b {row[1]} kg volé à un joueur : vitesse ×{row[3]}, même saut (lu {stolen}, {stolenJump})`)
end
local last = 1
local steady = true
for i = 0, 200 do
	local s = ItemWeight.CarryFactors(10 ^ (i / 25))
	steady = steady and s <= last and last - s < 0.02
	last = s
end
check(steady, "0c courbe qui ne remonte jamais, sans marche")

section("1. Portage, joueur très au-dessus du panneau")
local A = player("Alice", Vector3.new(40, 3, 50))
flush()
local humanoid = A.Character:FindFirstChildOfClass("Humanoid")
humanoid.UseJumpPower = false
humanoid.JumpHeight = 7.2
humanoid.JumpPower = 50 -- un vrai Humanoid a toujours les deux
local function payload(kg, zone)
	return { Kind = "NPCItem", ItemId = "Z1_ChocolatDeDubai", Rarity = "Common", Zone = zone, StoreId = "S", SlotId = "S/01", Luck = 1, Weight = kg }
end
local function carried(kg, zone)
	local free = humanoid.WalkSpeed
	check(Carry.StartCarry(A, payload(kg, zone)) == true, `portage {kg} kg zone {zone}`)
	local speed, jump = humanoid.WalkSpeed, humanoid.JumpHeight
	Carry.Consume(A, "Banc")
	flush()
	check(close(humanoid.WalkSpeed, free) and close(humanoid.JumpHeight, 7.2), `{kg} kg : vitesse et saut d'avant remis (lu {humanoid.WalkSpeed}, {humanoid.JumpHeight})`)
	return speed, jump, free
end
local STATS = serverModule("StatsService")
local data = serverModule("DataService").Get(A)
local function setSpeed(value)
	data.Stats.Speed = value
	STATS.Refresh(A)
end
setSpeed(1e30)
local base1 = Zones[1].PanelCarrySpeed
local s5, j5, free = carried(5, 1)
print(`  marche libre {free}, porteur 5 kg {s5}, base du vigile zone 1 {base1}`)
check(close(s5, free * 0.9) and close(j5, 7.2), "1a 5 kg : ×0,9 (comme aujourd'hui), saut entier")
local s500, j500 = carried(500, 1)
local s50k, j50k = carried(50000, 1)
if ON then
	check(close(s500, free * 0.765, 0.02) and close(j500, 6.12, 0.01), `1b 500 kg : ×0,9 × 0,85 et saut 6,12 (lu {s500}, {j500})`)
	check(close(s50k, free * 0.63, 0.02) and close(j50k, 5.04, 0.01), `1c 50 000 kg : ×0,9 × 0,7 et saut 5,04 (lu {s50k}, {j50k})`)
else
	check(close(s500, s5) and close(s50k, s5) and j500 == 7.2 and j50k == 7.2, "1b coupé : le poids ne change rien")
end

section("2. Plancher de poursuite : au panneau de chaque zone")
for i = 1, #Zones do
	local z = Zones[i]
	setSpeed(z.SpeedRequired)
	local light = carried(5, i)
	local heavy = carried(50000, i)
	check(close(heavy, light, 0.01), `2 zone {i}, joueur au panneau : 50 000 kg court comme 5 kg (lu {heavy} et {light}, base du vigile {z.PanelCarrySpeed})`)
	check(heavy >= z.PanelCarrySpeed - 0.01, `2 zone {i} : jamais sous la base du vigile`)
	local back = z.ReturnDistance or 0
	print(string.format("  zone %d : base du vigile %.1f studs/s, retour %.0f studs ; SANS plancher, un joueur au panneau perdrait %.0f studs à 500 kg et %.0f studs à 50 000 kg",
		i, z.PanelCarrySpeed, back, back * (1 / 0.85 - 1), back * (1 / 0.7 - 1)))
end

section("3. Objet volé à un joueur, étourdi, JumpPower, lâché")
check(Carry.StartCarry(A, { Kind = "PlayerItem", ItemId = "Z1_ChocolatDeDubai", Rarity = "Common", ItemUid = "u1", Income = 1, VictimUserId = 1, SlotIndex = 1, Weight = 50000 }) == true, "3a objet volé porté")
check(close(humanoid.WalkSpeed, Balance.Carry.StolenItemWalkSpeed * (if ON then 0.8 else 1), 0.01), `3b vitesse fixe {if ON then "× 0,8" else "inchangée"} (lu {humanoid.WalkSpeed})`)
STATS.SetSpeedModifier(A, "BatStun", 0)
check(humanoid.WalkSpeed == 0, "3c étourdi : immobile quand même")
STATS.SetSpeedModifier(A, "BatStun", nil)
Carry.Consume(A, "Banc")
humanoid.UseJumpPower = true
humanoid.JumpPower = 50
Carry.StartCarry(A, payload(50000, 1))
check(close(humanoid.JumpPower, if ON then 41.833 else 50, 0.01), `3d JumpPower : 0,7 de la hauteur (lu {humanoid.JumpPower})`)
Carry.Drop(A, Vector3.new(40, 0, 50))
check(not Carry.IsCarrying(A) and humanoid.JumpPower == 50, "3e lâché : JumpPower remis")

section("4. Tuto, et ressorts en même temps (Cantin 22/12)")
humanoid.UseJumpPower = false
humanoid.JumpHeight = 7.2
setSpeed(1e30)
A:SetAttribute("TutorialStep", 3)
local sTuto, jTuto = carried(50000, 1)
check(close(sTuto, s5) and jTuto == 7.2, `4a en tuto : 50 000 kg ne pèsent rien (lu {sTuto}, {jTuto})`)
A:SetAttribute("TutorialStep", 0)
local _, jAfter = carried(50000, 1)
check(close(jAfter, if ON then 5.04 else 7.2, 0.01), `4b tuto fini : le poids compte (lu {jAfter})`)
local loaded = if ON then 0.7 else 1
Carry.StartCarry(A, payload(50000, 1))
STATS.SetJumpFactor(A, humanoid, "Banc", 1.5)
check(close(humanoid.JumpHeight, 7.2 * 1.5 * loaded, 0.01), `4c ressorts par-dessus la charge (lu {humanoid.JumpHeight})`)
Carry.Consume(A, "Banc")
check(close(humanoid.JumpHeight, 10.8, 0.01), `4d charge rendue avant : les ressorts restent (lu {humanoid.JumpHeight})`)
Carry.StartCarry(A, payload(50000, 1))
STATS.SetJumpFactor(A, humanoid, "Banc", nil)
check(close(humanoid.JumpHeight, 7.2 * loaded, 0.01), `4e ressorts finis avant : la charge reste (lu {humanoid.JumpHeight})`)
Carry.Consume(A, "Banc")
check(humanoid.JumpHeight == 7.2 and humanoid.JumpPower == 50, `4f tout rendu (lu {humanoid.JumpHeight}, {humanoid.JumpPower})`)
summary("banc portes poids " .. PO_PASS)
