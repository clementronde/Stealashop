--!nocheck
-- Banc portes, partie « poids » (Cantin 21/12, Features.CarryWeightPhysics) : vrais CarryService et StatsService sur le
-- faux Roblox d'a202. Attentes en littéraux (courbe : t = log(kg/5)/log(10 000), lissée 3t² - 2t³, 0,6 et 0,5 au bout).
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
	{ 1, 1, 1 }, { 5, 1, 1 }, { 10, 0.9935, 0.9919 }, { 100, 0.9005, 0.8756 }, { 500, 0.8, 0.75 },
	{ 10000, 0.6323, 0.5404 }, { 50000, 0.6, 0.5 }, { 1e9, 0.6, 0.5 },
} do
	local s, j = ItemWeight.CarryFactors(row[1])
	check(close(s, row[2], 0.0015) and close(j, row[3], 0.0015), `0b {row[1]} kg : vitesse ×{row[2]}, saut ×{row[3]} (lu {s}, {j})`)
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
	check(close(s500, free * 0.72, 0.02) and close(j500, 5.4, 0.01), `1b 500 kg : ×0,9 × 0,8 et saut 5,4 (lu {s500}, {j500})`)
	check(close(s50k, free * 0.54, 0.02) and close(j50k, 3.6, 0.01), `1c 50 000 kg : ×0,9 × 0,6 et saut 3,6 (lu {s50k}, {j50k})`)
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
		i, z.PanelCarrySpeed, back, back * 0.25, back * 2 / 3))
end

section("3. Objet volé à un joueur, étourdi, JumpPower, lâché")
check(Carry.StartCarry(A, { Kind = "PlayerItem", ItemId = "Z1_ChocolatDeDubai", Rarity = "Common", ItemUid = "u1", Income = 1, VictimUserId = 1, SlotIndex = 1, Weight = 50000 }) == true, "3a objet volé porté")
check(close(humanoid.WalkSpeed, Balance.Carry.StolenItemWalkSpeed * (if ON then 0.6 else 1), 0.01), `3b vitesse fixe {if ON then "× 0,6" else "inchangée"} (lu {humanoid.WalkSpeed})`)
STATS.SetSpeedModifier(A, "BatStun", 0)
check(humanoid.WalkSpeed == 0, "3c étourdi : immobile quand même")
STATS.SetSpeedModifier(A, "BatStun", nil)
Carry.Consume(A, "Banc")
humanoid.UseJumpPower = true
humanoid.JumpPower = 50
Carry.StartCarry(A, payload(50000, 1))
check(close(humanoid.JumpPower, if ON then 35.355 else 50, 0.01), `3d JumpPower : la moitié de la hauteur (lu {humanoid.JumpPower})`)
Carry.Drop(A, Vector3.new(40, 0, 50))
check(not Carry.IsCarrying(A) and humanoid.JumpPower == 50, "3e lâché : JumpPower remis")
summary("banc portes poids " .. PO_PASS)
