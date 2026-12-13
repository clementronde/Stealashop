--!nocheck
-- Banc stowsave (13/12, audit sauvegardes S1 cause 2, lot L6c ; Features.StowSaveNow / StowSaveNowDev) : un objet rapporté
-- d'un braquage (payload NPCItem porté du couloir à la zone safe) doit être sauvegardé tout de suite, une seule fois par objet
-- rangé, et jamais pour un rangement refusé. Passe SS_PASS (run.sh) : on et dev = allumé ; off = coupé (comme avant).
-- Faux ProfileStore d'ext38 : SAVED[clé] = ce qu'écrit la DataStore (SAVE_DELAY 0,2 s). Profile:Save compté ici, sur chaque
-- profil ouvert (SESSIONS[clé].Save enveloppé) : le SAVE_CALLS d'ext38 s'incrémente dans l'environnement du module, les
-- tests le voient toujours à 0.
-- Attentes en littéraux : « Z1_ChocolatDeDubai » (catalogue v3), Lifetime.Heists 1, 1 sauvegarde par objet, 0 pour un refus, 30 objets au plus en
-- inventaire (Balance.Display.InventoryMax), 180 objets et 180 sauvegardes pour la mesure.
-- Régressions attrapées : Save oublié ou derrière le mauvais interrupteur ; Save appelé deux fois (par objet ou par un
-- écouteur) ; Save sur un refus (objet inconnu, anti-triche, inventaire plein) ; Save fait même coupé.
-- Pas attrapé : l'ordre de Save dans stowItem (ce faux ProfileStore copie le profil 0,2 s plus tard, comme le vrai
-- UpdateAsync qui le lit après son aller-retour réseau : un Save posé avant l'objet le contiendrait aussi).
local ON = SS_PASS ~= "off"
advance(1000)
startServer()
local Features = sharedModule("Config/Features")
local ITEM = "Z1_ChocolatDeDubai"

section(`0 config (passe {SS_PASS})`)
check(Items.ById[ITEM] ~= nil and Items.ById[ITEM].Rarity == "Common", `{ITEM} est au catalogue, Commun`)
if SS_PASS == "on" then
	check(Features.StowSaveNow == true and Features.StowSaveNowDev == true, "on : StowSaveNow et StowSaveNowDev allumés")
elseif SS_PASS == "dev" then
	check(Features.StowSaveNow == false and Features.StowSaveNowDev == true, "dev : StowSaveNow coupé, StowSaveNowDev allumé (fichier)")
	check(sharedModule("Config/ProductIds").IsDev == true, "dev : jeu DEV (IsDev forcé)")
else
	check(Features.StowSaveNow == false and Features.StowSaveNowDev == false, "off : les deux coupés")
end

local function fresh()
	local data = newProfile8()
	data.Tutorial = { Step = 13, Done = true }
	data.Lifetime = { Heists = 0, Steals = 0, Defenses = 0, PlaySeconds = 0 }
	return data
end
local function payload(storeId, itemId, rarity)
	return { Kind = "NPCItem", ItemId = itemId or ITEM, Rarity = rarity or "Common", Zone = 1, StoreId = storeId, SlotId = storeId .. "/01", Weight = 10 }
end
local function keyOf(p)
	return `Player_{p.UserId}`
end
SAVES = { n = 0 }
-- join, puis chaque Profile:Save de ce profil compté dans SAVES.n.
local function joinCounted(name, data, userId)
	local p = join(name, data, userId)
	advance(1.5)
	local profile = SESSIONS[keyOf(p)]
	assert(profile ~= nil, `profil de {name} pas ouvert`)
	local original = profile.Save
	profile.Save = function(self)
		SAVES.n += 1
		return original(self)
	end
	return p
end
-- Porte `pl` du couloir à la boutique de `p` (zone safe) ; renvoie le nombre de Profile:Save demandés pendant ce trajet.
local function bring(p, pl)
	moveTo(p, CORRIDOR)
	advance(0.05)
	local before = SAVES.n
	CarryService.Give(p, pl)
	advance(0.3)
	moveTo(p, refsOfShop(shopOf(p)).center)
	advance(0.6)
	flush()
	return SAVES.n - before
end
local function newItems(p, before)
	return giftsSince(p, before)
end

section(`1 un objet de magasin PNJ rangé (passe {SS_PASS})`)
local ana = joinCounted("Ana", fresh(), 701)
local keys = itemKeys(ana)
local n = bring(ana, payload("STORE_Z1_Superette"))
local got = newItems(ana, keys)
check(#got == 1 and got[1].entry.Id == ITEM and got[1].entry.AntiTheft == true, "objet rangé sous antivol (toutes passes)")
check(dataOf(ana).Lifetime.Heists == 1, "braquage compté dans le profil (1)")
local uid = got[1] and got[1].uid
advance(0.3) -- SAVE_DELAY du faux ProfileStore
local saved = SAVED[keyOf(ana)]
if ON then
	check(n == 1, `allumé : une seule sauvegarde demandée pour l'objet rangé ({n})`)
	check(saved ~= nil and uid ~= nil and saved.Items[uid] ~= nil and saved.Items[uid].Id == ITEM, "allumé : la DataStore contient l'objet, sans départ ni sauvegarde automatique")
	check(saved ~= nil and saved.Lifetime.Heists == 1, "allumé : la sauvegarde contient le braquage compté (1)")
	check(saved ~= nil and type(saved.Index) == "table" and saved.Index[ITEM] ~= nil, "allumé : la sauvegarde contient aussi l'objet découvert dans l'Index")
else
	check(n == 0, `coupé : aucune sauvegarde demandée, comme avant ({n})`)
	check(saved == nil or uid == nil or saved.Items[uid] == nil, "coupé : l'objet n'est pas dans la DataStore (attend la sauvegarde automatique ou le départ)")
end

section(`2 un 2e objet, puis les rayons d'événement (passe {SS_PASS})`)
local total = 0
for _, storeId in { "STORE_Z1_Kiosque", "Truck_7", "Truck_ArmoredVan_1_701", "Truck_Fortune_1", "Truck_ItemRain" } do
	total += bring(ana, payload(storeId))
end
check(countKeys(dataOf(ana).Items) == 6, `6 objets rangés en tout ({countKeys(dataOf(ana).Items)})`)
check(total == (if ON then 5 else 0), `{if ON then "allumé : 5 sauvegardes pour 5 objets" else "coupé : aucune sauvegarde"} ({total})`)
advance(0.3)
saved = SAVED[keyOf(ana)]
if ON then
	check(saved ~= nil and countKeys(saved.Items) == 6 and saved.Lifetime.Heists == 6, "allumé : les 6 objets et 6 braquages dans la DataStore")
else
	check(saved == nil or countKeys(saved.Items or {}) == 0, "coupé : rien dans la DataStore")
end

section(`3 rangements refusés : aucune sauvegarde (passe {SS_PASS})`)
keys = itemKeys(ana)
check(bring(ana, payload("STORE_Z1_Superette", "Z9_ObjetInconnu")) == 0, "objet inconnu du catalogue (portage rendu) : 0 sauvegarde")
VERIFY_VERDICT = false
check(bring(ana, payload("STORE_Z1_Superette")) == 0, "trajet refusé par l'anti-triche : 0 sauvegarde")
VERIFY_VERDICT = true
check(#newItems(ana, keys) == 0, "aucun objet rangé par ces deux refus")
local full = fresh()
for i = 1, 30 do
	addItem(full, `full-{i}`, ITEM, nil, 1, 500)
end
local bea = joinCounted("Bea", full, 702)
local savesFull = bring(bea, payload("STORE_Z1_Superette"))
check(countKeys(dataOf(bea).Items) == 30, `inventaire plein (30) : objet pas rangé ({countKeys(dataOf(bea).Items)})`)
check(savesFull == 0, `inventaire plein : 0 sauvegarde ({savesFull})`)

section(`4 mesure : 6 joueurs, un objet toutes les 2 s chacun pendant 60 s (passe {SS_PASS})`)
local crew = {}
for i = 1, 4 do
	table.insert(crew, joinCounted(`P{i}`, fresh(), 710 + i))
end
table.insert(crew, ana)
table.insert(crew, bea)
-- Ana a déjà 6 objets, Bea 30 : on leur laisse la place de 30 nouveaux (inventaire vidé, profil gardé).
for _, p in { ana, bea } do
	table.clear(dataOf(p).Items)
	table.clear(dataOf(p).Display)
end
advance(1.5)
local start = SAVES.n
local stows = 0
for _ = 1, 30 do
	local counts = {}
	for _, p in crew do
		counts[p] = countKeys(dataOf(p).Items)
		moveTo(p, CORRIDOR)
	end
	advance(0.05)
	for _, p in crew do
		CarryService.Give(p, payload("STORE_Z1_Superette"))
	end
	advance(0.3)
	for _, p in crew do
		moveTo(p, refsOfShop(shopOf(p)).center)
	end
	advance(0.6)
	flush()
	for _, p in crew do
		stows += countKeys(dataOf(p).Items) - counts[p]
	end
	advance(1.05) -- un tour = 2 s
end
local writes = SAVES.n - start
print(`MESURE passe {SS_PASS} : {stows} objets rangés et {writes} sauvegardes demandées en 60 s (6 joueurs, un objet toutes les 2 s chacun)`)
check(stows == 180, `180 objets rangés en 60 s ({stows})`)
check(writes == (if ON then 180 else 0), `{if ON then "allumé : 180 sauvegardes, une par objet" else "coupé : aucune sauvegarde"} ({writes})`)
if ON then
	advance(0.3)
	local inStore = 0
	for _, p in crew do
		local s = SAVED[keyOf(p)]
		inStore += if s then countKeys(s.Items) else 0
	end
	check(inStore == 180, `allumé : les 180 objets dans la DataStore ({inStore})`)
end

summary(`banc stowsave ({SS_PASS})`)
