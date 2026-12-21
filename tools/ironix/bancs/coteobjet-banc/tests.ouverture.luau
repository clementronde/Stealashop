--!nocheck
-- Banc coteobjet, ouverture : le N gardé par l'objet porté est celui que le film écrit pour ce plan. L'attente refait le
-- calcul du FILM (CinemaV29Scene.formatOdds : ItemOdds.Format(UnboxPlan.itemOddsShown(zone, plan.Odds, scale))), pas KeptOdds.
local ON = CO_PASS == "on"
moduleScript(SERVICES, "DisplayService", "stub/DisplayServiceFull")
startAll(true)
local ItemOdds = sharedModule("ItemOdds")
local UnboxPlan = sharedModule("UnboxPlan")
local A = player("Alice", Vector3.new(60, 3, 10))
flush()
for n = 1, 3 do
	section(`ouverture {n}`)
	reopen(A, STORE_A)
	local ev = openAndCarry(A, STORE_A, n)
	check(ev ~= nil, "la cinématique part")
	if ev then
		local plan = UnboxPlan.parse(ev.args[11])
		local zone = ev.args[14]
		check(plan ~= nil and type(zone) == "number", `plan et zone d'échelle envoyés (zone {zone})`)
		local shown = ItemOdds.Format(UnboxPlan.itemOddsShown(zone, plan.Odds, { Zone = zone }))
		local payload = Carry.GetPayload(A)
		check(payload ~= nil and payload.ItemId == ev.args[4], "Alice porte l'objet du film")
		if ON then
			check(payload and payload.Odds ~= nil and ItemOdds.Format(payload.Odds) == shown, `l'objet porté garde « {shown} » (lu {payload and payload.Odds})`)
		else
			check(payload and payload.Odds == nil, "coupé : aucune cote sur l'objet porté")
		end
		Carry.Consume(A)
		advance(1)
	end
end
summary("banc coteobjet ouverture " .. CO_PASS)
