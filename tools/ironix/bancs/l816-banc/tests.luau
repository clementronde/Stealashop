-- Banc l816 (L-816). Collé après la mise en place du banc a422 (contact) : P1, Display, Gain, cash, step, check, summary.
local ON = L816_PASS == "on"
local pad = Vector3.new(10, 1, 5)
local function collect(slot)
	local c = P1:GetAttribute("Cash")
	local cc = P1:GetAttribute("CashCollected")
	P1:SetAttribute("Cash", c + 1000)
	P1:SetAttribute("CashCollected", cc + 1000)
	Display.Fire(1000, slot, pad)
end

print(`\n== L-816 ({L816_PASS}) : encaissement de plaques`)
step(1)
local before = Gain.GetActive().Gains
check(before == 0, `E0 aucun gain affiché au départ ({before})`)
local maxGains = 0
for k = 1, 3 do
	collect(k)
	step(1 / 30)
	step(0.3)
	maxGains = math.max(maxGains, Gain.GetActive().Gains)
end
step(0.1)
maxGains = math.max(maxGains, Gain.GetActive().Gains)
if ON then
	check(maxGains == 0, `E1 allumé : aucun « +$X » créé à l'encaissement ({maxGains})`)
else
	check(maxGains >= 1, `E1 coupé : le « +$X » est créé comme avant ({maxGains})`)
end
step(3)
check(Gain.GetActive().Gains == 0, "E2 rien ne reste à l'écran")

summary()
