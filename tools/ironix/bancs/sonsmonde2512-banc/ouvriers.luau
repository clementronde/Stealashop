CLASS_EVENTS.Ended = true -- Sound.Ended, absent de ce faux Roblox
local ASSETS = ReplicatedStorage:FindFirstChild("Assets")
posed(make, ASSETS, { "Repair_Hammer" })
camera.CFrame = CFrame.new(0, 10, 70)
local HAMMER = "Repair_Hammer"
local began = now()
shop:SetAttribute("WindowRepairAt", began)
advance(0.4)
ok(scenes() == "STORE_Z1_Banc" and #heard(HAMMER) == 0, "ouvriers là, avant le premier coup (0,61 s) : silence")
advance(0.4)
ok(#heard(HAMMER) == (if ON then 1 else 0), `premier coup de marteau : {#heard(HAMMER)}`)
if ON then
	local at = heard(HAMMER)[1].at
	ok(at.Name == "Visage" and string.sub(at.Parent.Name, 1, 11) == "Charpentier", "sur l'ouvrier")
end
advance(3.9)
local count = #heard(HAMMER)
ok(if ON then count >= 8 and count <= 10 else count == 0, `coups de marteau et de hache d'une réparation : {count} (8 à 10)`)
local parts = heard(HAMMER)
advance(1)
ok(scenes() == "" and #heard(HAMMER) == count, "réparation finie : plus rien")
local left = 0
for _, e in parts do
	if e.at:IsDescendantOf(Workspace) then
		left += 1
	end
end
ok(left == 0, "aucun son ne reste après la scène")
-- Arrêt net à la recasse ; joueur arrivé en cours : pas de rafale des coups passés.
local from = now()
shop:SetAttribute("WindowRepairAt", now())
advance(0.5)
shop:SetAttribute("WindowRepairAt", nil)
advance(4)
ok(#heard(HAMMER, from) == 0, "recassée avant le premier coup : silence")
from = now()
shop:SetAttribute("WindowRepairAt", now() - 3)
advance(0.1)
ok(scenes() == "STORE_Z1_Banc" and #heard(HAMMER, from) <= 1, "arrivé à 3 s : pas de rafale des coups passés")
advance(3)
ok(scenes() == "", "fini")
fin()
