
-- displaybestfloor (Cantin, 11/12 ; Features.DisplayBestFloor / DisplayBestFloorDev) : collé avant summary("scénario
-- place") du banc a105 par ajoute.pl. DBF_MODE = "on" (DisplayBestFloor allumé) ou "off" (les deux coupés).
-- Boutique de Dora : tous ses présentoirs débloqués remplis d'Épiques ; Légendaires et Commun posés au sol (vrai PlaceBox),
-- antivol passé par le vrai UnboxService.SkipWait ; Equip Best par le vrai remote (ou DisplayService.EquipBest, sans débit).
section(`Display best et objets au sol : mode {DBF_MODE}`)
check(DBF_SWITCH == true, "interrupteur DisplayBestFloor trouvé dans Config/Features")

local DBF_Formulas = sharedModule("Config/Formulas")
local DBF_Mutations = sharedModule("Config/Mutations")
local function dbfIncome(id)
	return DBF_Formulas.RoundIncome(DBF_Formulas.ItemIncome(id) * DBF_Mutations.IncomeMultiplier(nil, nil))
end
local FILL, BEST, LOW = "Z3_TeleGeante", "Z5_MasqueAncien", "Z1_Banane"
check(dbfIncome(BEST) > dbfIncome(FILL) and dbfIncome(FILL) > dbfIncome(LOW), `revenus : Légendaire {dbfIncome(BEST)} > Épique {dbfIncome(FILL)} > Commun {dbfIncome(LOW)}`)

local dora = join("Dora", nil)
advance(1.5)
local dd = dataOf(dora)
check(shopOf(dora) ~= nil, "Dora a une boutique")
local usable = 0
for _, state in DisplayService.GetSlotStates(dora) do
	if state ~= "Locked" then
		usable += 1
	end
end
check(usable >= 2, `présentoirs utilisables : {usable}`)
for n = 1, usable do
	addItem(dd, `dfill{n}`, FILL, nil, 3, n)
end
local function plain(uid) -- revenu maîtrisé : ni mutation ni poids
	local e = dd.Items[uid]
	if e then
		e.Mutation = nil
		e.Weight = nil
	end
end
local function displayed()
	local count, at, twice = 0, {}, false
	for key, uid in dd.Display do
		count += 1
		if at[uid] ~= nil then
			twice = true
		end
		at[uid] = key
	end
	return count, at, twice
end
local function itemCount()
	local n = 0
	for _ in dd.Items do
		n += 1
	end
	return n
end
local function inReserve(uid)
	return type(dd.Reserve) == "table" and table.find(dd.Reserve, uid) ~= nil
end
local function onFloor(uid)
	local e = dd.Items[uid]
	return e ~= nil and e.AntiTheft == true and e.Spot ~= nil and floorItemOf(dora, uid) ~= nil
end
advance(1.2)
fireAs(dora, "EquipBest")
flush()
local count, at, twice = displayed()
check(count == usable and not twice, `présentoirs pleins : {count} Épiques exposés sur {usable}`)

section("au sol, sous antivol : jamais pris")
local h1 = bringItem(dora, BEST, "Legendary", 5)
plain(h1)
placeItemAt(dora, h1, -6, 0)
check(onFloor(h1) and UnboxService.IsStealable(dora, h1), "Légendaire posé au sol, sous antivol")
advance(1.2)
fireAs(dora, "EquipBest")
flush()
count, at = displayed()
check(at[h1] == nil and onFloor(h1) and dd.Items[h1].UnlockAt ~= nil, "Equip Best : reste au sol, antivol et heure gardés")
check(count == usable, "présentoirs inchangés")
-- Défense en profondeur : même si la liste d'UnboxService le donnait, le profil (UnlockAt pas passé) l'interdit.
local realList = DisplayService.UnlockedFloorItems
DisplayService.UnlockedFloorItems = function()
	return { h1, "inconnu", 42 }
end
DisplayService.EquipBest(dora)
DisplayService.UnlockedFloorItems = realList
count, at = displayed()
check(at[h1] == nil and onFloor(h1), "liste trafiquée (objet sous antivol, uid inconnu, nombre) : rien de pris")
check(UnboxService.GetFloorItems(dora)[h1] ~= nil, "toujours vu au sol par PvPService (GetFloorItems)")
local listed = DisplayService.UnlockedFloorItems(dora)
check(table.find(listed, h1) == nil, "pas dans la liste des objets déverrouillés d'UnboxService")

if DBF_MODE == "off" then
	section("coupé : le sol est ignoré, comme avant")
	UnboxService.SkipWait(dora, h1, 1e9)
	advance(0.5)
	check(not UnboxService.IsStealable(dora, h1) and onFloor(h1), "antivol fini, toujours au sol")
	advance(1.2)
	fireAs(dora, "EquipBest")
	flush()
	count, at = displayed()
	check(at[h1] == nil and onFloor(h1) and count == usable, "coupé : le Légendaire déverrouillé reste au sol, présentoirs inchangés")
	check(#notifies(dora, "already on display") >= 1, "Notify « Your best items are already on display. »")
else
section("au sol, déverrouillé et meilleur : repris puis exposé")
UnboxService.SkipWait(dora, h1, 1e9)
advance(0.5)
check(not UnboxService.IsStealable(dora, h1) and onFloor(h1), "antivol fini, toujours au sol")
listed = DisplayService.UnlockedFloorItems(dora)
check(#listed == 1 and listed[1] == h1, "dans la liste des objets déverrouillés d'UnboxService")
local before = itemCount()
local beforeNotify = #notifies(dora, "now on display")
advance(1.2)
fireAs(dora, "EquipBest")
flush()
count, at, twice = displayed()
local e1 = dd.Items[h1]
check(at[h1] ~= nil and not twice and count == usable, `Légendaire exposé une seule fois ; {count} présentoirs, aucun objet en double`)
check(e1 ~= nil and e1.AntiTheft == nil and e1.UnlockAt == nil and e1.Spot == nil, "repris comme par OpenBox : antivol, heure et place au sol retirés du profil")
check(floorItemOf(dora, h1) == nil and UnboxService.GetFloorItem(dora, h1) == nil, "le modèle au sol est parti")
check(itemCount() == before, `rien de perdu ni de créé : {itemCount()} objets (avant : {before})`)
local bumped = {}
for n = 1, usable do
	if at[`dfill{n}`] == nil then
		table.insert(bumped, `dfill{n}`)
	end
end
check(#bumped == 1 and dd.Items[bumped[1]] ~= nil and inReserve(bumped[1]), `l'Épique remplacé est dans la réserve ({bumped[1]})`)
check(dora:GetAttribute("HeldItem") ~= h1, "pas mis en main")
check(#notifies(dora, "now on display") == beforeNotify + 1, "Notify « Your best items are now on display! »")

section("au sol, déverrouillé mais moins bon : reste au sol")
local c1 = bringItem(dora, LOW, "Common", 1)
plain(c1)
placeItemAt(dora, c1, 6, 0)
UnboxService.SkipWait(dora, c1, 1e9)
advance(0.5)
check(onFloor(c1) and not UnboxService.IsStealable(dora, c1), "Commun posé, déverrouillé")
advance(1.2)
fireAs(dora, "EquipBest")
flush()
count, at = displayed()
check(at[c1] == nil and onFloor(c1) and count == usable, "Equip Best : le Commun reste au sol, sous antivol (« UNLOCKED! »), présentoirs inchangés")

section("reprise refusée : rien ne bouge")
local h2 = bringItem(dora, BEST, "Legendary", 5)
plain(h2)
placeItemAt(dora, h2, -6, 0)
UnboxService.SkipWait(dora, h2, 1e9)
advance(0.5)
check(onFloor(h2) and not UnboxService.IsStealable(dora, h2), "2e Légendaire posé, déverrouillé")
local realTake = DisplayService.TakeUnlockedFloorItem
DisplayService.TakeUnlockedFloorItem = function()
	return false
end
before = itemCount()
local snapshot = table.clone(dd.Display)
DisplayService.EquipBest(dora)
DisplayService.TakeUnlockedFloorItem = realTake
count, at, twice = displayed()
local same = true
for key, uid in snapshot do
	if dd.Display[key] ~= uid then
		same = false
	end
end
check(at[h2] == nil and onFloor(h2) and same and count == usable and not twice, "reprise refusée : reste au sol, présentoirs inchangés")
check(itemCount() == before, "rien de perdu")
local moved = DisplayService.EquipBest(dora)
count, at, twice = displayed()
check(moved >= 1 and at[h2] ~= nil and at[h1] ~= nil and not twice and count == usable, "reprise acceptée : les deux Légendaires exposés")
check(not onFloor(h2) and floorItemOf(dora, h2) == nil and dd.Items[h2].AntiTheft == nil, "le 2e repris du sol")
check(itemCount() == before, "rien de perdu ni de créé")
local out = 0
for n = 1, usable do
	if at[`dfill{n}`] == nil then
		out += 1
		check(dd.Items[`dfill{n}`] ~= nil and inReserve(`dfill{n}`), `dfill{n} remplacé : dans la réserve`)
	end
end
check(out == math.min(2, usable), `{out} Épiques remplacés`)

section("profil relu : exposés, jamais revenus au sol")
local userId = dora.UserId
leave(dora)
advance(1)
dora = join("Dora", nil, userId)
advance(1.5)
dd = dataOf(dora)
count, at, twice = displayed()
check(at[h1] ~= nil and at[h2] ~= nil and not twice, "les deux Légendaires toujours exposés")
check(floorItemOf(dora, h1) == nil and floorItemOf(dora, h2) == nil and dd.Items[h1].Spot == nil and dd.Items[h2].Spot == nil, "aucun modèle au sol pour eux")
check(onFloor(c1), "le Commun toujours au sol")
end
