--!nocheck
-- Banc couloir, partie 1 (Cantin 10/12, Features.CorridorSpeedScale) : les vraies tables de src/shared/Config (chargeur du
-- simulateur), lues deux fois : arbre tel quel (coupé : hors du jeu DEV, CorridorSpeedScaleDev ne joue pas) puis copie où
-- CorridorSpeedScale = true. 1er passage (OFF absent) : imprime la table OFF ; 2e passage : compare.
--   « C »  : vitesse du couloir, × CorridorSpeedScale allumé ;   « C2 » : accélération, × CorridorSpeedScale² ;
--   « H »  : zone safe, hub, magasins, distances, durées, Speed affichée : inchangé.

local B = Config.Balance
local F = Config.Formulas
local list = {}
local function put(kind, name, getter)
	local ok, value = pcall(getter)
	table.insert(list, { kind = kind, name = name, value = if ok then value else nil, err = if ok then nil else value })
end

put("C", "Balance.Stats.RealSpeedScale", function() return B.Stats.RealSpeedScale end)
put("C", "Marche d'un joueur neuf (Formulas.WalkSpeed(0))", function() return F.WalkSpeed(0) end)
put("C", "Marche à Speed 1M (Formulas.WalkSpeed(1e6))", function() return F.WalkSpeed(1e6) end)
put("C", "Plafond de la marche (Formulas.WalkSpeed(1e30))", function() return F.WalkSpeed(1e30) end)
put("C", "Formulas.MaxWalkSpeed()", function() return F.MaxWalkSpeed() end)
put("C", "Porteur d'un objet volé (Carry.StolenItemWalkSpeed)", function() return B.Carry.StolenItemWalkSpeed end)
for i = 1, 6 do
	put("C", `Zones[{i}].AdvisedSpeed`, function() return Config.Zones[i].AdvisedSpeed end)
	put("C", `Zones[{i}].GuardSpeed (vigile de jour, policier)`, function() return Config.Zones[i].GuardSpeed end)
	put("C", `Zones[{i}].PanelCarrySpeed`, function() return Config.Zones[i].PanelCarrySpeed end)
end
put("C", "Chase.RushMinSpeed", function() return Config.Chase.RushMinSpeed end)
put("C", "Chase.ClosingSpeedMax", function() return Config.Chase.ClosingSpeedMax end)
put("C", "Chase.HoldMinSpeed", function() return Config.Chase.HoldMinSpeed end)
put("C", "Chase.HoldRecallMax", function() return Config.Chase.HoldRecallMax end)
put("C", "Chase.DriverGrowthPerSecond", function() return Config.Chase.DriverGrowthPerSecond end)
put("C2", "Chase.RushBrake", function() return Config.Chase.RushBrake end)
put("C", "Night.ChaseSpeed (vigile de nuit)", function() return Config.Night.ChaseSpeed end)
put("C", "Night.ChaseSpeedBonus", function() return Config.Night.ChaseSpeedBonus end)
put("C", "Night.GaitSpeedMax", function() return Config.Night.GaitSpeedMax end)
put("C", "TruckEvent.DriverMinSpeed (conducteur du camion)", function() return Config.TruckEvent.DriverMinSpeed end)
put("C", "Bot.Defense.RunSpeed", function() return Config.Bot.Defense.RunSpeed end)
put("C", "Bot.Defense.TutorialRunSpeed", function() return Config.Bot.Defense.TutorialRunSpeed end)

put("H", "Balance.Stats.HubRealSpeedScale", function() return B.Stats.HubRealSpeedScale end)
put("H", "Zone safe, hub et magasins (SafeZoneSpeed.WalkSpeed)", function() return B.SafeZoneSpeed.WalkSpeed end)
put("H", "SafeZoneSpeed.StolenItemMultiplier", function() return B.SafeZoneSpeed.StolenItemMultiplier end)
put("H", "StoreSpeedCap.GuardFactor", function() return B.StoreSpeedCap.GuardFactor end)
put("H", "AntiCheat.MinSpeed (plancher)", function() return Config.AntiCheat.MinSpeed end)
put("H", "ShopDefense.Bodyguard.SpeedScale (garde du corps)", function() return Config.ShopDefense.Bodyguard.SpeedScale end)
put("H", "Night.PatrolSpeed (ronde)", function() return Config.Night.PatrolSpeed end)
put("H", "Witness.FleeSpeed (témoin)", function() return Config.Witness.FleeSpeed end)
put("H", "Stats.MaxWalkSpeed (échelle 1)", function() return B.Stats.MaxWalkSpeed end)
put("H", "Formulas.ShownSpeed(1000) (Speed affichée)", function() return F.ShownSpeed(1000) end)
put("H", "Chase.HoldDistance (distance)", function() return Config.Chase.HoldDistance end)
put("H", "Guard.CatchDistance (distance)", function() return B.Guard.CatchDistance end)
put("H", "Chase.LagMaxSeconds (durée)", function() return Config.Chase.LagMaxSeconds end)
put("H", "GlassThrow.RagdollCap.MaxHorizontalSpeed", function() return Config.GlassThrow.RagdollCap.MaxHorizontalSpeed end)
for i = 1, 6 do
	put("H", `Zones[{i}].SpeedRequired (panneau)`, function() return Config.Zones[i].SpeedRequired end)
end

if OFF == nil then
	print("OFF = {")
	for _, row in list do
		if row.value ~= nil then
			print(string.format("\t[%q] = %.17g,", row.name, row.value))
		end
	end
	print("}")
	print(string.format("FACTOR_OFF = %.17g", B.Stats.CorridorSpeedScale or -1))
	return
end

local checks, fails = 0, 0
local function check(cond, label)
	checks += 1
	if cond then
		if VERBOSE then
			print("  ok " .. label)
		end
	else
		fails += 1
		print("  ÉCHEC " .. label)
	end
end
local function close(a, b)
	return type(a) == "number" and type(b) == "number" and math.abs(a - b) <= 1e-9 * math.max(1, math.abs(b))
end

local C = 2452 / 918
check(FACTOR_OFF == 1, `K0a coupé : Balance.Stats.CorridorSpeedScale = 1 (lu {FACTOR_OFF})`)
-- Cantin 11/12 : facteur 1,4 (11/12, après 1,7) « à la place » de 2,671 (= 2 452 / 918, le 10/12).
check(B.Stats.CorridorSpeedScale == 1.4, `K0b allumé : Balance.Stats.CorridorSpeedScale = 1,4 (lu {B.Stats.CorridorSpeedScale})`)
check(C > 1.4, `K0c 1,4 sous le rapport des longueurs du couloir ({C})`)
check(Config.Features.CorridorSpeedScale == true, "K0d copie allumée : Features.CorridorSpeedScale")
local K = B.Stats.CorridorSpeedScale
for _, row in list do
	local off = OFF[row.name]
	if row.value == nil or off == nil then
		check(false, `K1 {row.name} : illisible ({row.err or "absent du passage coupé"})`)
	else
		local want = if row.kind == "C" then off * K elseif row.kind == "C2" then off * K * K else off
		check(close(row.value, want), `K1 {row.kind} {row.name} : {off} → {row.value} (attendu {want})`)
		print(string.format("TABLE\t%s\t%s\t%.4g\t%.4g", row.kind, row.name, off, row.value))
	end
end
-- Le même nombre au bit près pour le vigile V3 et la marche du porteur (Zones.PanelCarrySpeed, StatsService.Refresh).
for i = 1, 6 do
	local zone = Config.Zones[i]
	local walk = F.WalkSpeed(zone.SpeedRequired)
	local carried = math.min(walk * B.Carry.NPCBoxSpeedMultiplier, F.MaxWalkSpeed())
	check(zone.PanelCarrySpeed == carried, `K2 zone {i} : PanelCarrySpeed {zone.PanelCarrySpeed} = marche du porteur au panneau {carried}`)
end
print(string.format("banc couloir (config) : %d vérification(s), %d échec(s)", checks, fails))
