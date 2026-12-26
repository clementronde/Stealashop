--!nocheck
-- Banc nuitouverte, partie « monde » (Cantin 23/12, Features.NightStreetOpen) : vrais NightCycleService, StoreHeistService (et
-- Heist/NightReset), WindowService, CarryService, GuardService, FeaturedStoreService, PlotService sur le faux Roblox d'a36z.
-- Attentes en littéraux. SCENARIO : on (allumé, NightGuards allumé exprès : aucun vigile de nuit quand même), off (coupé : la nuit
-- d'avant). Zone safe : x < 25 ; mur de nuit à x = 25 ; couloir au-delà. Deux magasins par zone 1 à 3.
-- vitrine : allumé, NpcWindowRegen coupé (sinon une vitrine revient seule en 10 s) : la vitrine d'un magasin fermé est refaite aux
-- deux passages.
local ON = SCENARIO ~= "off"
do
	local key = "shared/Config/Features.luau"
	local source = SOURCES[key]
	local function set(name, value)
		local n
		source, n = string.gsub(source, `\n\t{name} = %a+,`, `\n\t{name} = {value},`)
		assert(n == 1, `Features.{name} introuvable`)
	end
	set("NightStreetOpen", tostring(ON))
	set("NightStreetOpenDev", "false")
	set("NightGuards", tostring(ON))
	set("FeaturedStore", "true")
	if SCENARIO == "vitrine" then
		set("NpcWindowRegen", "false")
		set("NpcWindowRegenDev", "false")
	end
	SOURCES[key] = source
end
moduleScript(SERVICES, "FeaturedStoreService", "server/Services/FeaturedStoreService.luau")
local heistFolder = folder(SERVICES, "Heist")
moduleScript(heistFolder, "NightReset", "server/Services/Heist/NightReset.luau")
local WALL = make("Part", { Name = "NightWall", Anchored = true, Size = Vector3.new(2, 20, 60), CFrame = CFrame.new(25, -10, 0) }, MAP)
addTag(WALL, "NightWall")
local STORE_C = buildStore("STORE_Z2_NavireNord", 2, 265, 1)
local STORE_D = buildStore("STORE_Z2_NavireSud", 2, 265, -1)
local STORE_E = buildStore("STORE_Z3_MagasinNord", 3, 465, 1)
local STORE_F = buildStore("STORE_Z3_MagasinSud", 3, 465, -1)

startServer()
setStrict(true)
local ShelfBoxes = sharedModule("Config/ShelfBoxes")
local Items = sharedModule("Config/Items")

local function boxes(store)
	local out = {}
	for _, box in shelfBoxes(store) do
		if hasTag(box, "ShelfBox") then
			out[box:GetAttribute("Slot")] = box
		end
	end
	return out
end
local function kept(before, store) -- colis d'avant encore là
	local n, all = 0, boxes(store)
	for slot, box in before do
		if all[slot] == box then
			n += 1
		end
	end
	return n
end
local function count(t)
	local n = 0
	for _ in t do
		n += 1
	end
	return n
end
local function resets(store)
	return logCount(`{store.Name} remis à neuf`)
end
local function notes(player, text)
	return #remotes("Notify", function(e)
		return e.to == player and e.args[1] == text
	end)
end
local function ends(list, player)
	local out = {}
	for _, e in list do
		if e.player == player then
			table.insert(out, `{e.result}:{e.reason}`)
		end
	end
	return table.concat(out, ",")
end
local function rich(cash)
	local data = newProfile()
	data.Stats.Strength = 1e9
	data.Cash = cash or 1000
	return data
end
local ended = {}
Carry.OnCarryEnded(function(player, payload, result, reason)
	table.insert(ended, { player = player, payload = payload, result = result, reason = reason })
end)
local n = 0
local function payload()
	n += 1
	local item = Items.List[1]
	return { Kind = "NPCItem", ItemId = item.Id, Rarity = item.Rarity, Zone = 1, StoreId = "BancNuitOuverte", SlotId = `BancNuitOuverte/{n}`, Luck = 1 }
end
local function windowOf(store)
	return store:FindFirstChild("Window"):GetAttribute("WindowId")
end
local function hold(player, store) -- à côté d'un colis de `store` ; début du maintien d'ouverture
	local slot, box = next(boxes(store))
	local at = store:FindFirstChild(slot, true).WorldPosition
	local side = if at.Z > 0 then -1 else 1
	place(player, Vector3.new(at.X, 3, at.Z + side * 3), Vector3.new(0, 0, -side))
	settle()
	fireAs(player, "OpenShelfBox", box:GetAttribute("SlotId"), "Begin")
	return box
end
local function finishHold(player, box)
	advance(ShelfBoxes.GrabTime(box:GetAttribute("BoxRarity")) + 0.05)
	fireAs(player, "OpenShelfBox", box:GetAttribute("SlotId"), "End")
	flush()
	local list = remotes("RevealStarted", function(e)
		return e.args[1] == player
	end)
	return list[#list]
end

if SCENARIO == "vitrine" then
	local bob = join("Bob", rich())
	advance(1)
	for _, case in { { STORE_C, "Night" }, { STORE_D, "Day" } } do
		local store, phase = case[1], case[2]
		breakStore(bob, store)
		place(bob, HUB_CENTER)
		local t = 0
		while Heist.IsOpen(store) and t < 30 do
			advance(0.1)
			t += 0.1
		end
		check(not Heist.IsOpen(store) and Window.IsBroken(windowOf(store)), `G1 {store.Name} : fermé, vitrine encore cassée`)
		Night.SkipTo(phase, 300)
		advance(3)
		check(not Window.IsBroken(windowOf(store)) and resets(store) == (if phase == "Night" then 1 else 2), `G2 passage à {phase} : vitrine de {store.Name} refaite avec les rayons`)
	end
	summary(`scénario nuitouverte {SCENARIO}`)
	return
end

section(`N0 Réglages ({SCENARIO})`)
check(Workspace:GetAttribute("NightStreetOpen") == (if ON then true else nil), `N0a attribut NightStreetOpen = {Workspace:GetAttribute("NightStreetOpen")}`)

local ada, bob, cara, tuto = join("Ada", rich()), join("Bob", rich()), join("Cara", rich()), join("Tuto", rich())
advance(1)
tuto:SetAttribute("TutorialStep", 2)
place(ada, Vector3.new(160, 3, 0))
place(bob, Vector3.new(200, 3, 10))
place(tuto, Vector3.new(120, 3, 5))
place(cara, HUB_CENTER)
settle()
local adaItem = payload()
check(Carry.StartCarry(ada, adaItem) == true, "N0b Ada porte un objet dans la rue")
local rainId = Carry.PlaceItemDrop(payload(), Vector3.new(180, 0, -12), 60)
local truck = Heist.AddEventShelf({ Id = "Truck_BancOuverte", Zone = 1, Spots = { { CFrame = CFrame.new(300, 0, -5), Rarity = "Common" } }, Lifetime = 600 })
local stores = { STORE_A, STORE_B, STORE_C, STORE_D, STORE_E, STORE_F }
local before = {}
for _, store in stores do
	before[store] = boxes(store)
	check(count(before[store]) == 10, `N0c {store.Name} : 10 colis`)
end

section(`N1 Alerte puis tombée de la nuit ({SCENARIO})`)
Night.SkipTo("Warning", 30)
flush()
check(notes(bob, "NIGHT FALLS IN 30s") == 1, "N1a l'alerte des 30 s part à un joueur hors tuto")
check(notes(tuto, "NIGHT FALLS IN 30s") == (if ON then 0 else 1), "N1b joueur en tuto : allumé, pas d'alerte ; coupé, comme avant")
local wallAt = WALL.CFrame.Position
Night.SkipTo("Night", 120)
-- Un magasin à la fois : colis neufs relevés image par image.
local maxPerFrame, seen = 0, {}
for _ = 1, math.ceil(4 / FRAME) do
	advance(FRAME)
	local now = 0
	for _, store in stores do
		if not seen[store] and kept(before[store], store) == 0 then
			seen[store] = true
			now += 1
		end
	end
	maxPerFrame = math.max(maxPerFrame, now)
end
check(Night.IsNight() and Workspace:GetAttribute("NightPhase") == "Night", "N1c c'est la nuit, publiée")
check(count(seen) == 6 and maxPerFrame == 1, `N1d les six magasins remplis de neuf, un par image au plus ({count(seen)}, {maxPerFrame})`)
for _, store in stores do
	check(count(boxes(store)) == 10, `N1e {store.Name} : 10 colis, ni trou ni doublon ({count(boxes(store))})`)
	check(resets(store) == (if ON then 1 else 0), `N1f {store.Name} : remis à neuf {resets(store)} fois`)
end
if ON then
	check((WALL.CFrame.Position - wallAt).Magnitude < 0.01, "N1g le mur de Clément reste baissé")
	check(horizontal(clientPos(ada), Vector3.new(160, 0, 0)) < 0.5 and horizontal(clientPos(bob), Vector3.new(200, 0, 10)) < 0.5, "N1h personne n'est téléporté")
	check(Carry.GetPayload(ada) == adaItem and ends(ended, ada) == "", "N1i Ada garde son objet")
	for _, p in { ada, bob, cara, tuto } do
		check(p:GetAttribute("NightPass") == nil, `N1j {p.Name} : aucun passage`)
		check(notes(p, "Night has fallen: every store is restocked!") == 1, `N1k {p.Name} : le message de la nuit ouverte, une fois`)
	end
	check(Carry.GetDrop(rainId) ~= nil and truck.Parent == Workspace, "N1l objet au sol et rayon d'événement toujours là")
	local guards = Workspace:FindFirstChild("ActiveGuards")
	local nightGuards = 0
	for _, model in if guards then guards:GetChildren() else {} do
		if string.find(model.Name, "Night") then
			nightGuards += 1
		end
	end
	check(nightGuards == 0 and logCount("vigile(s) de nuit") == 0, `N1m aucun vigile de nuit, même avec NightGuards allumé ({nightGuards})`)
else
	check(math.abs(WALL.CFrame.Position.Y - 10) < 0.01, `N1g le mur est monté de 20 studs ({WALL.CFrame.Position.Y})`)
	check(clientPos(ada).X < 25 and clientPos(bob).X < 25, "N1h les joueurs de la rue sont ramenés chez eux")
	check(ends(ended, ada) == "Failed:NightClosed", `N1i Ada perd son objet ({ends(ended, ada)})`)
	check(Carry.GetDrop(rainId) == nil and truck.Parent == nil, "N1l la rue est vidée")
	check(notes(cara, "Night has fallen: the street is closed.") == 1, "N1k message d'avant")
	local left = Night.GetPhaseEndsAt() - Workspace:GetServerTimeNow()
	check(left <= 15, `N1n rue vide : la nuit d'avant est raccourcie à 15 s ({left})`)
	place(cara, Vector3.new(120, 3, 0))
	advance(1)
	check(clientPos(cara).X < 25, "N1o entrée dans la rue la nuit : renvoyée, comme avant")
	-- L'aube d'avant : aucun colis changé, vitrines cassées refaites tout de suite.
	local night = {}
	for _, store in stores do
		night[store] = boxes(store)
	end
	Night.SkipTo("Day", 400)
	local unchanged = 0
	for _, store in stores do
		unchanged += kept(night[store], store)
	end
	advance(4)
	-- Le magasin vedette relève un ou deux colis, rien d'autre.
	check(unchanged >= 58, `N2a coupé : l'aube ne remet aucun magasin à neuf ({unchanged} colis gardés sur 60, vedette : 2 au plus)`)
	check(math.abs(WALL.CFrame.Position.Y + 10) < 0.01, "N2b mur redescendu")
	check(notes(cara, "Dawn: the street is open and the stores are full!") == 1, "N2c message d'avant")
	check(logCount("remis à neuf") == 0, "N2d coupé : jamais de remise à neuf de la règle nouvelle")
	summary(`scénario nuitouverte {SCENARIO}`)
	return
end

section("N2 La nuit dans la rue : entrer, sortir, durée entière")
place(ada, HUB_CENTER + Vector3.new(6, 0, 0))
for _, p in { bob, tuto } do
	place(p, HUB_CENTER + Vector3.new(-6, 0, 0))
end
advance(3)
local left = Night.GetPhaseEndsAt() - Workspace:GetServerTimeNow()
check(left > 100, `N2a rue vide : la nuit garde ses 2 minutes ({math.floor(left)} s restantes)`)
walk(cara, Vector3.new(60, 3, 0), 40)
advance(8)
check(clientPos(cara).X > 55 and notes(cara, "The street is closed at night.") == 0, `N2b Cara entre dans la rue la nuit (x = {math.floor(clientPos(cara).X)})`)
walk(cara, HUB_CENTER, 40)
advance(8)
check(clientPos(cara).X < 0, "N2c et en ressort")

section("N3 Braquage de nuit : vigile de jour, poursuite, capture sans renvoi")
-- L-1055 (26/12) : « Night » relancée la nuit : ni aube, ni nouvelle tombée, ni magasin remis à neuf ; seul le chrono repart.
do
	local phases, r0, dawns, falls = 0, {}, notes(cara, "Dawn: every store is restocked!"), notes(cara, "Night has fallen: every store is restocked!")
	for _, store in stores do
		r0[store] = resets(store)
	end
	local unlink = Night.OnPhaseChanged(function()
		phases += 1
	end)
	check(Night.SkipTo("Night", 300) == true, "N3z1 Night relancée pendant la nuit : acceptée")
	local relance = Night.GetPhaseEndsAt() - Workspace:GetServerTimeNow()
	advance(3)
	unlink()
	check(math.abs(relance - 300) < 0.1 and Workspace:GetAttribute("NightPhaseEndsAt") == Night.GetPhaseEndsAt(), `N3z2 son chrono repart, publié ({relance} s)`)
	check(Night.IsNight() and Workspace:GetAttribute("NightPhase") == "Night" and phases == 0, `N3z3 toujours la même nuit, aucun changement de phase ({phases})`)
	check(notes(cara, "Dawn: every store is restocked!") == dawns and notes(cara, "Night has fallen: every store is restocked!") == falls, "N3z4 aucun message d'aube ni de tombée")
	local again = 0
	for _, store in stores do
		again += resets(store) - r0[store]
	end
	check(again == 0, `N3z5 aucun magasin remis à neuf ({again})`)
end
advance(3)
breakStore(bob, STORE_C)
advance(1.2)
check(Heist.IsOpen(STORE_C) and Window.IsBroken(windowOf(STORE_C)), "N3a la vitrine casse la nuit, le magasin s'ouvre")
local reveal = finishHold(bob, hold(bob, STORE_C))
check(reveal ~= nil, "N3b le colis s'ouvre la nuit")
advance(0.3)
if reveal then
	fireAs(bob, "RevealDone", reveal.args[10])
end
flush()
check(Carry.IsCarrying(bob), "N3c Bob porte l'objet volé la nuit")
place(bob, Vector3.new(265, 3, 0))
local t = 0
while not Guard.IsChased(bob) and t < 10 do
	advance(0.1)
	t += 0.1
end
check(Guard.IsChased(bob), "N3d le vigile de jour le poursuit la nuit")
-- Les deux passages (aube puis nuit) au milieu de la poursuite : rien ne s'arrête, rien n'est perdu, son magasin attend.
local rc, stolen, x = resets(STORE_C), Carry.GetPayload(bob), clientPos(bob).X
Night.SkipTo("Day", 400)
Night.SkipTo("Night", 300)
advance(FRAME * 3)
check(Guard.IsChased(bob) and Carry.GetPayload(bob) == stolen and math.abs(clientPos(bob).X - x) < 1, "N3d2 poursuivi au passage : toujours poursuivi, objet gardé, pas déplacé")
check(resets(STORE_C) == rc, "N3d3 le magasin de son objet attend")
t = 0
while Carry.IsCarrying(bob) and t < 40 do
	advance(0.5)
	t += 0.5
end
check(string.find(ends(ended, bob), "Caught") ~= nil, `N3e resté sur place, il est attrapé ({ends(ended, bob)})`)
advance(3)
check(clientPos(bob).X > 100, `N3f attrapé la nuit : il reste dans la rue, comme le jour (x = {math.floor(clientPos(bob).X)})`)
place(bob, HUB_CENTER)
advance(30)

section("N4 Passage de la nuit au jour : tout est remis à neuf, vitrines comprises")
-- Un colis rare resté sur un rayon de la nuit ne doit pas être annoncé : il part avec la remise à neuf.
do
	local shelves = Heist._Shelves
	for _, store in shelves.Stores do
		if store.Id == "STORE_Z1_Kiosque" then
			shelves.Remove(store.Slots[1])
			shelves.Place(store.Slots[1], "Mythic")
		end
	end
end
breakStore(bob, STORE_D) -- cassé puis laissé : libre au passage, vitrine encore cassée
place(bob, HUB_CENTER)
while Heist.IsOpen(STORE_D) do
	advance(0.1)
end
local dawnNotes = notes(cara, "Dawn: every store is restocked!")
local dBroken = Window.IsBroken(windowOf(STORE_D))
local at, announced = {}, #remotes("Announce")
local r0 = {}
for _, store in stores do
	at[store], r0[store] = boxes(store), resets(store)
end
Night.SkipTo("Day", 400)
advance(FRAME)
check(#remotes("Announce", function(e) return string.find(e.args[1], "guaranteed", 1, true) ~= nil end) == 0, "N4a la vedette attend la fin de la remise à neuf")
advance(3)
for _, store in stores do
	check(resets(store) == r0[store] + 1 and count(boxes(store)) == 10, `N4b {store.Name} : remis à neuf une fois à l'aube, 10 colis ({resets(store) - r0[store]})`)
	check(kept(at[store], store) == 0, `N4c {store.Name} : aucun colis de la nuit ne reste`)
end
check(not Window.IsBroken(windowOf(STORE_D)), `N4d vitrine refaite au passage (cassée juste avant : {dBroken})`)
check(notes(cara, "Dawn: every store is restocked!") - dawnNotes == 1, "N4e message de l'aube, une fois")
local wrong = 0
local list = remotes("Announce")
for i = announced + 1, #list do
	if string.find(list[i].args[1], "Zone 1", 1, true) then
		wrong += 1
	end
end
check(wrong == 0, "N4f le colis rare parti avec la nuit n'est pas annoncé")

section("N5 Magasin vedette : posé après la remise à neuf de l'aube, là jusqu'à la nuit")
local vedette = remotes("Announce", function(e)
	return e.to == cara and string.find(e.args[1], "guaranteed", 1, true) ~= nil
end)
check(#vedette == 1, `N5a une vedette annoncée après l'aube ({#vedette})`)
check(vedette[1] ~= nil and string.find(vedette[1].args[2], "until nightfall", 1, true) ~= nil, "N5b « until nightfall »")
local function uncommon()
	local out = {}
	for _, store in { STORE_A, STORE_B } do
		for _, box in boxes(store) do
			if box:GetAttribute("BoxRarity") == "Uncommon" then
				table.insert(out, box)
			end
		end
	end
	return out
end
local guaranteed = uncommon()
check(#guaranteed >= 2, `N5c les colis garantis sont sur le rayon ({#guaranteed})`)
advance(60)
local still = 0
for _, box in guaranteed do
	still += if box.Parent ~= nil then 1 else 0
end
check(still == #guaranteed, "N5d encore là une minute plus tard, rien ne les a effacés")

section("N6 Magasins occupés au passage")
local dan, eve, fay, gil = join("Dan", newProfile()), join("Eve", rich()), join("Fay", rich()), join("Gil", rich())
advance(1)
-- Dan casse la vitrine de A sans la finir ; Eve est dans B ouvert ; Fay ouvre un colis de E ; Gil porte un objet de F.
breakStore(gil, STORE_F)
advance(1.2)
local rg = finishHold(gil, hold(gil, STORE_F))
advance(0.3)
fireAs(gil, "RevealDone", rg.args[10])
flush()
place(gil, HUB_CENTER + Vector3.new(4, 0, 0)) -- hors d'atteinte du vigile (pas d'UnboxService ici : rien ne le range)
local gilItem = Carry.GetPayload(gil)
breakStore(eve, STORE_B)
advance(1.2)
place(eve, Vector3.new(65, 3, -45))
settle()
breakStore(fay, STORE_E)
advance(1.2)
local rf = finishHold(fay, hold(fay, STORE_E))
local wp = STORE_A:FindFirstChild("Window").Position
place(dan, Vector3.new(wp.X, 3, wp.Z - 3), Vector3.new(0, 0, 1))
equipCasse(dan)
fireAs(dan, "HitWindow", windowOf(STORE_A))
flush()
check(gilItem ~= nil and rf ~= nil, "N6a Gil porte un objet de F, l'ouverture de Fay est en cours dans E")
check(Window.IsUnderAttack(STORE_A) and not Window.IsBroken(windowOf(STORE_A)), "N6b la vitrine de A est en train d'être cassée")
local b6, r6 = {}, {}
for _, store in stores do
	b6[store], r6[store] = boxes(store), resets(store)
end
Night.SkipTo("Night", 300)
advance(2)
for _, case in { { STORE_A, "vitrine en train d'être cassée" }, { STORE_B, "Eve dedans" }, { STORE_E, "ouverture en cours" }, { STORE_F, "objet porté" } } do
	check(resets(case[1]) == r6[case[1]] and kept(b6[case[1]], case[1]) == count(b6[case[1]]), `N6c {case[1].Name} ({case[2]}) : rien ne change sous ses pieds`)
end
for _, store in { STORE_C, STORE_D } do
	check(resets(store) == r6[store] + 1, `N6d {store.Name}, libre : remis à neuf tout de suite`)
end
advance(8) -- 8 s de chrono de casse passées : A est libre
check(resets(STORE_A) == r6[STORE_A] + 1, `N6e A remis à neuf quand la casse est abandonnée ({resets(STORE_A) - r6[STORE_A]})`)
-- Fin de l'ouverture de Fay : elle porte un objet de E, toujours occupé.
fireAs(fay, "RevealDone", rf.args[10])
flush()
place(fay, HUB_CENTER + Vector3.new(8, 0, 0))
advance(1)
check(Carry.IsCarrying(fay) and resets(STORE_E) == r6[STORE_E], "N6f ouverture finie, objet sur la tête : E attend encore")
-- Le passage suivant arrive avant qu'ils soient libres : une seule remise à neuf ensuite.
Night.SkipTo("Day", 400)
advance(3)
for _, store in { STORE_B, STORE_E, STORE_F } do
	check(resets(store) == r6[store], `N6g {store.Name} : encore occupé au passage suivant, toujours intact`)
end
place(eve, HUB_CENTER)
check(Carry.GetPayload(gil) == gilItem and Carry.IsCarrying(fay), "N6g2 Gil et Fay portent toujours leur objet")
for _, p in { gil, fay } do
	if Carry.IsCarrying(p) then
		Carry.Fail(p, "Died")
	end
end
advance(20)
for _, store in { STORE_B, STORE_E, STORE_F } do
	check(resets(store) == r6[store] + 1, `N6h {store.Name}, libéré : remis à neuf UNE fois malgré deux passages ({resets(store) - r6[store]})`)
	check(count(boxes(store)) == 10 and not Window.IsBroken(windowOf(store)), `N6i {store.Name} : 10 colis, vitrine refaite`)
	local items = 0
	for _, m in shelfBoxes(store) do
		if not hasTag(m, "ShelfBox") then
			items += 1
		end
	end
	check(items == 0, `N6j {store.Name} : aucun objet en double sur le rayon ({items})`)
end
advance(30)
for _, store in stores do
	check(resets(store) <= r6[store] + 2 and count(boxes(store)) <= 10, `N6k {store.Name} : plus rien ne se remet à neuf entre deux passages`)
end

-- Cantin 24/12 : « la nuit va durer la moitié de la durée du jour » : jour 8 min (30 s d'alerte comprises), nuit 4 min.
section("N6z Durée de la nuit, horloge naturelle")
Night.SkipTo("Warning", 1)
advance(1.5)
local nightLeft = Night.GetPhaseEndsAt() - Workspace:GetServerTimeNow()
if ON then
	check(Night.IsNight() and math.abs(nightLeft - 239.5) < 1.5, `N6z la nuit dure 4 min ({nightLeft} s après 0,5 s)`)
	Night.SkipTo("Night", 1)
	advance(1.5)
	local dayLeft = Night.GetPhaseEndsAt() - Workspace:GetServerTimeNow()
	check(not Night.IsNight() and math.abs(dayLeft + 30 - 479.5) < 1.5, `N6z le jour garde ses 8 min ({dayLeft + 30} s)`)
else
	check(Night.IsNight() and nightLeft <= 120, `N6z rue fermée : jamais plus de 2 min ({nightLeft} s)`)
end

section("N7 Rien d'autre que les magasins PNJ")
check(truck.Parent == Workspace, "N7a rayon d'événement : jamais touché par quatre passages")
check(strikes(ada) + strikes(bob) + strikes(cara) == 0, "N7b aucune sanction de l'anti-triche")
local banned = 0
for _, e in remotes("Notify") do
	local text = string.lower(e.args[1])
	for _, word in { "closed", "back to", "get back", "hurry home", "back in your" } do
		if string.find(text, word, 1, true) then
			banned += 1
			print("  texte interdit : " .. e.args[1])
		end
	end
end
check(banned == 0, `N7c aucun message ne dit de rentrer ou que la rue ferme ({banned})`)

summary(`scénario nuitouverte {SCENARIO}`)
