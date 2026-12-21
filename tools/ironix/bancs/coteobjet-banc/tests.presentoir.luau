--!nocheck
-- Banc coteobjet, présentoir : attribut OpenedOdds du modèle exposé par DisplayService.
local ON = CO_PASS == "on"
advance(1000)
startServer()
local data = newProfile8()
data.Tutorial = { Step = 13, Done = true }
for uid, odds in { rolled = 23400000, broken = "12", old = false } do
	addItem(data, uid, "Z1_ChocolatDeDubai", nil, 1, 2)
	data.Items[uid].Odds = odds or nil
end
local ada = join("Ada", data, 811)
advance(1.5)
local function displayModelOf(p, uid)
	for _, inst in shopOf(p):GetDescendants() do
		if inst:GetAttribute("ItemUid") == uid then
			return inst
		end
	end
	return nil
end
section("présentoir " .. CO_PASS)
for _, uid in { "rolled", "broken", "old" } do
	fireAs(ada, "PlaceItemAuto", uid)
	flush()
	advance(0.5)
	local model = displayModelOf(ada, uid)
	check(model ~= nil, `{uid} exposé`)
	local want = if ON and uid == "rolled" then 23400000 else nil
	check(model and model:GetAttribute("OpenedOdds") == want, `{uid} : OpenedOdds = {want} (lu {model and model:GetAttribute("OpenedOdds")})`)
end
check(data.Items.rolled.Odds == 23400000, "le profil garde la cote")
summary("banc coteobjet presentoir " .. CO_PASS)
