--!nocheck
-- Banc robuxcrate (13/12, Cantin : « pour la caisse exclusive, tu peux faire les tests et mettre les produits en prod » ;
-- condition du 11/12 : objets présents, objets bien reçus, icônes là). Vrai MonetizationService, DataService,
-- InventoryService, DisplayService sur le faux Roblox d'a53 (harnais de promesses et bullespayantes), faux PolicyService
-- d'a584 (Bob restreint, Cy en erreur, les autres permis). Jeu vu comme la PROD (pas de GameId : Ids de PROD, IsDev faux),
-- interrupteurs du fichier, sauf RobuxCrate posé par run.sh. Attentes en littéraux (jamais relues de Config).
-- Passe RC_PASS (run.sh) :
--   on    RobuxCrate = true, Ids de banc Crate1 = 8301, Crate3 = 8302, Crate10 = 8303 ;
--   off   RobuxCrate = false (comme aujourd'hui), mêmes Ids : rien n'est vendu ni donné.
-- Revue « quelle régression passerait au vert ? » : chaque section le dit.
local PASS = RC_PASS
local ON = PASS == "on"
advance(1000)
startServer()
local Mon = sharedModule("Config/Monetization")
local ProductIds = sharedModule("Config/ProductIds")
local Crate = Mon.Crate

-- Attendu, en littéraux (Config/Monetization et Config/Items au 13/12, c2ee89f5).
local ITEMS = {
	{ Id = "Exclusive_DiscoBall", Name = "Disco Ball", Rarity = "Epic", Odds = 30 },
	{ Id = "Exclusive_GoldenGramophone", Name = "Golden Gramophone", Rarity = "Epic", Odds = 30 },
	{ Id = "Exclusive_GoldenRocket", Name = "Golden Rocket", Rarity = "Legendary", Odds = 25 },
	{ Id = "Exclusive_CrystalSkull", Name = "Crystal Skull", Rarity = "Mythic", Odds = 10 },
	{ Id = "Exclusive_NeonJukebox", Name = "Neon Jukebox", Rarity = "Secret", Odds = 4 },
	{ Id = "Exclusive_GoldenPlanet", Name = "Golden Planet", Rarity = "Divine", Odds = 1 },
}
-- L-985 (Cantin 22/12) : Features.ExclusiveCrateFive allumé, 5 objets (attentes écrites d'après sa décision, pas d'après Config).
local FIVE = sharedModule("Config/Features").ExclusiveCrateFive == true
if FIVE then
	ITEMS = {
		{ Id = "Exclusive_DiscoBall", Name = "Disco Ball", Rarity = "Epic", Odds = 60 },
		{ Id = "Exclusive_GoldenGramophone", Name = "Golden Gramophone", Rarity = "Legendary", Odds = 25 },
		{ Id = "Exclusive_CrystalSkull", Name = "Crystal Skull", Rarity = "Mythic", Odds = 10 },
		{ Id = "Exclusive_NeonJukebox", Name = "Neon Jukebox", Rarity = "Secret", Odds = 4 },
		{ Id = "Exclusive_GoldenPlanet", Name = "Golden Planet", Rarity = "Divine", Odds = 1 },
	}
end
local CELLS = if FIVE then 5 else 6
local PACKS = { { Count = 1, Price = 99, Id = 8301 }, { Count = 3, Price = 249, Id = 8302 }, { Count = 10, Price = 799, Id = 8303 } }
local IN_CRATE = {}
for _, entry in ITEMS do
	IN_CRATE[entry.Id] = true
end

local function decision(entry)
	settle(entry, 10)
	local d = entry.decision
	return if type(d) == "table" or type(d) == "userdata" then d.Name else tostring(d)
end
local function exclusivesIn(items)
	local list, unknown = {}, 0
	for uid, entry in items or {} do
		if type(entry) == "table" and type(entry.Id) == "string" and string.find(entry.Id, "^Exclusive_") then
			list[uid] = entry
			if not IN_CRATE[entry.Id] then
				unknown += 1
			end
		end
	end
	return list, unknown
end
local function count(map)
	local n = 0
	for _ in map do
		n += 1
	end
	return n
end
local function owned(player)
	return count((exclusivesIn(dataOf(player).Items)))
end
local function savedOf(userId)
	return SAVED[`Player_{userId}`]
end

section(`contenu et prix ({PASS}) : une case, un objet, une rareté, un prix changés sans le dire`)
check(Crate.DisplayName == "Exclusive Crate" and Crate.KeyPrefix == "Crate" and Crate.Ready == true, "nom « Exclusive Crate », préfixe Crate, don codé (Ready)")
check(Crate.Live == ON, `Crate.Live = {tostring(ON)} (RobuxCrate {if ON then "allumé" else "coupé"}, jeu vu comme la PROD)`)
check(ProductIds.IsDev == false, "jeu vu comme la PROD (IsDev faux) : Ids de PROD lus")
check(#Crate.Items == CELLS and #Crate.Odds == CELLS, `{CELLS} cases, {CELLS} chances ({#Crate.Items}, {#Crate.Odds})`)
local oddsTotal = 0
for index, want in ITEMS do
	local def = Items.ById[want.Id]
	check(Crate.Items[index] == want.Id and Crate.Odds[index] == want.Odds, `case {index} : {want.Id} à {want.Odds} % (lu : {tostring(Crate.Items[index])} à {tostring(Crate.Odds[index])})`)
	check(def ~= nil and def.DisplayName == want.Name and def.Rarity == want.Rarity and def.Asset == `ITM_{want.Id}` and def.Exclusive == true,
		`{want.Id} : « {want.Name} », {want.Rarity}, modèle ITM_{want.Id}, exclusif`)
	check(def ~= nil and Rarities.ById[def.Rarity] ~= nil, `{want.Id} : rareté {want.Rarity} connue de Config/Rarities`)
	oddsTotal += Crate.Odds[index] or 0
end
check(oddsTotal == 100, `chances : total 100 % ({oddsTotal})`)
local inDraw = 0
for _, item in Items.List do
	if IN_CRATE[item.Id] then
		inDraw += 1
	end
end
check(inDraw == 0, "aucun objet de la caisse dans Items.List (jamais tiré d'un colis)")
check(#Crate.Packs == 3, "3 lots")
for index, want in PACKS do
	local pack = Crate.Packs[index]
	check(pack ~= nil and pack.Count == want.Count and pack.Price == want.Price and pack.Id == want.Id, `lot {index} : ×{want.Count} à {want.Price} R$, Id de banc {want.Id}`)
end
check(Crate.UnitPrice == 99, "prix d'une caisse seule (UnitPrice) : 99 R$")

if not ON then
	section("off : caisse coupée, rien vendu ni donné (régression : un lot livré ou noté alors que la caisse est éteinte)")
	local ada = join("Ada", newProfile8(), 91)
	advance(2)
	for _, want in PACKS do
		local d = decision(receipt(ada, want.Id, `OFF-{want.Count}`))
		check(d == "NotProcessedYet" and dataOf(ada).Purchases[`OFF-{want.Count}`] == nil, `reçu ×{want.Count} : NotProcessedYet, rien noté ({d})`)
	end
	check(owned(ada) == 0, "aucun objet exclusif")
	summary("scénario off")
	return
end

section("×1, ×3, ×10 : bon nombre d'objets, sauvegardés avec le reçu (régression : lot qui donne trop ou pas assez, don pas sauvé)")
local ada = join("Ada", newProfile8(), 81)
advance(2)
check(ada:GetAttribute("PaidRandomItems") == "allowed", `Ada : règle Roblox lue par le serveur « {tostring(ada:GetAttribute("PaidRandomItems"))} »`)
local d1 = decision(receipt(ada, 8301, "CR-1"))
check(d1 == "PurchaseGranted", `×1 : PurchaseGranted ({d1})`)
check(owned(ada) == 1, `×1 : 1 objet exclusif dans l'inventaire ({owned(ada)})`)
local saved = savedOf(81)
local savedList, savedUnknown = exclusivesIn(saved and saved.Items)
check(saved ~= nil and type(saved.Purchases) == "table" and saved.Purchases["CR-1"] ~= nil and count(savedList) == 1 and savedUnknown == 0,
	"×1 : sauvegardé avant la réponse (reçu CR-1 et l'objet dans le profil écrit)")
local d1b = decision(receipt(ada, 8301, "CR-1"))
check(d1b == "PurchaseGranted" and owned(ada) == 1, `×1 rejoué (même PurchaseId) : PurchaseGranted, rien de plus ({d1b}, {owned(ada)})`)
local d3 = decision(receipt(ada, 8302, "CR-3"))
check(d3 == "PurchaseGranted" and owned(ada) == 4, `×3 : 3 objets de plus, 4 en tout ({d3}, {owned(ada)})`)
check(decision(receipt(ada, 8302, "CR-3")) == "PurchaseGranted" and owned(ada) == 4, "×3 rejoué : rien de plus")
local d10 = decision(receipt(ada, 8303, "CR-10"))
check(d10 == "PurchaseGranted" and owned(ada) == 14, `×10 : 10 objets de plus, 14 en tout ({d10}, {owned(ada)})`)
check(decision(receipt(ada, 8303, "CR-10")) == "PurchaseGranted" and owned(ada) == 14, "×10 rejoué : rien de plus")
local list, unknown = exclusivesIn(dataOf(ada).Items)
check(unknown == 0, `chaque objet reçu est l'un des {CELLS} de la caisse`)
local sources = true
for _, entry in list do
	if entry.Source ~= "NPC" or type(entry.At) ~= "number" then
		sources = false
	end
end
check(sources, "chaque objet : Source NPC et date (comme un objet volé, revendable et exposable)")
advance(3)
saved = savedOf(81)
savedList, savedUnknown = exclusivesIn(saved and saved.Items)
check(count(savedList) == 14 and savedUnknown == 0 and saved.Purchases["CR-3"] ~= nil and saved.Purchases["CR-10"] ~= nil, `profil écrit : 14 objets, reçus CR-3 et CR-10 ({count(savedList)})`)
leave(ada)
local ada2 = join("Ada", nil, 81)
advance(2)
check(owned(ada2) == 14, `retour d'Ada : 14 objets relus du profil ({owned(ada2)})`)
check(decision(receipt(ada2, 8303, "CR-10")) == "PurchaseGranted" and owned(ada2) == 14, "reçu ×10 rappelé après le retour : rien de plus")

section("compte restreint (règle Roblox des objets payants au hasard) : refusé, rien noté (régression : don à un compte interdit)")
local bob = join("Bob", newProfile8(), 82)
advance(2)
check(bob:GetAttribute("PaidRandomItems") == "restricted", `Bob : « {tostring(bob:GetAttribute("PaidRandomItems"))} » (le client cache la caisse : banc a208, scénario restricted)`)
local db = decision(receipt(bob, 8301, "B-1"))
check(db == "NotProcessedYet" and dataOf(bob).Purchases["B-1"] == nil and owned(bob) == 0, `reçu ×1 : NotProcessedYet, rien noté, rien donné ({db})`)
local held = dataOf(bob).HeldReceipts and dataOf(bob).HeldReceipts["B-1"]
check(held ~= nil and held.Key == "Crate" and held.ProductId == 8301 and type(held.Code) == "string", "trace HeldReceipts (clé Crate, produit 8301, code d'aide)")
check(decision(receipt(bob, 8303, "B-10")) == "NotProcessedYet" and owned(bob) == 0, "reçu ×10 : refusé aussi")
check(decision(receipt(bob, 8301, "B-1")) == "NotProcessedYet" and owned(bob) == 0 and dataOf(bob).HeldReceipts["B-1"].Seen == 2, "même reçu rappelé : toujours refusé (vu 2 fois)")

section("règle illisible (PolicyService en erreur) : en attente, rien donné (régression : don sans règle lue)")
local cy = join("Cy", newProfile8(), 83)
advance(2)
local dc = decision(receipt(cy, 8301, "C-1"))
check(dc == "NotProcessedYet" and dataOf(cy).Purchases["C-1"] == nil and owned(cy) == 0, `reçu ×1 : NotProcessedYet, rien noté ({dc})`)
A584_FAIL.Cy = nil
local dc2 = decision(receipt(cy, 8301, "C-1"))
check(dc2 == "PurchaseGranted" and owned(cy) == 1, `règle revenue (permis) : le même reçu est donné une fois ({dc2}, {owned(cy)})`)

section("don en erreur : reçu noté, dette dans PendingGrants, redonnée une seule fois (régression : payé sans rien, ou donné deux fois)")
local dee = join("Dee", newProfile8(), 84)
advance(2)
local items = dataOf(dee).Items
setmetatable(items, {
	__newindex = function()
		error("panne d'écriture (banc)", 0)
	end,
})
local dd = decision(receipt(dee, 8302, "D-3"))
setmetatable(items, nil)
local pending = dataOf(dee).PendingGrants
check(dd == "PurchaseGranted", `reçu ×3 payé, don en erreur : PurchaseGranted, la dette reste dans le profil ({dd})`)
check(type(pending) == "table" and pending["D-3"] ~= nil and pending["D-3"].ProductId == 8302 and pending["D-3"].Key == "Crate" and pending["D-3"].Tries == 1,
	"PendingGrants[D-3] : produit 8302, clé Crate, 1 essai")
check(owned(dee) == 0 and dataOf(dee).Purchases["D-3"] ~= nil, "rien donné, reçu D-3 noté")
check(decision(receipt(dee, 8302, "D-3")) == "PurchaseGranted" and owned(dee) == 0, "reçu rappelé pendant la dette : rien de plus")
advance(Mon.Receipts.PendingRetry + 2)
check(owned(dee) == 3, `nouvel essai (joueur resté) : les 3 objets donnés ({owned(dee)})`)
local left = dataOf(dee).PendingGrants
check(type(left) == "table" and left["D-3"] == nil, "entrée D-3 retirée de PendingGrants")
advance(Mon.Receipts.PendingRetry * 2 + 2)
check(owned(dee) == 3, `deux essais plus tard : toujours 3 (donné une seule fois, {owned(dee)})`)
check(decision(receipt(dee, 8302, "D-3")) == "PurchaseGranted" and owned(dee) == 3, "reçu D-3 rappelé ensuite : rien de plus")
leave(dee)
local savedDee = savedOf(84)
local savedDeeList = exclusivesIn(savedDee and savedDee.Items)
check(count(savedDeeList) == 3 and (savedDee.PendingGrants == nil or savedDee.PendingGrants["D-3"] == nil), "profil écrit au départ : 3 objets, plus de dette")

section("dette redonnée au retour du joueur (régression : dette perdue au départ)")
local eve = join("Eve", newProfile8(), 85)
advance(2)
setmetatable(dataOf(eve).Items, { __newindex = function() error("panne d'écriture (banc)", 0) end })
check(decision(receipt(eve, 8301, "E-1")) == "PurchaseGranted" and owned(eve) == 0, "reçu ×1 payé, don en erreur")
local eveItems = dataOf(eve).Items
leave(eve)
setmetatable(eveItems, nil)
local savedEve = savedOf(85)
check(savedEve ~= nil and type(savedEve.PendingGrants) == "table" and savedEve.PendingGrants["E-1"] ~= nil, "dette E-1 sauvegardée au départ")
local eve2 = join("Eve", nil, 85)
advance(Mon.Receipts.PendingFirstDelay + 3)
check(owned(eve2) == 1, `retour : l'objet est donné ({owned(eve2)})`)
check(type(dataOf(eve2).PendingGrants) ~= "table" or dataOf(eve2).PendingGrants["E-1"] == nil, "dette E-1 retirée")
advance(Mon.Receipts.PendingRetry + 2)
check(owned(eve2) == 1 and decision(receipt(eve2, 8301, "E-1")) == "PurchaseGranted" and owned(eve2) == 1, "une seule fois, reçu rappelé compris")

section("tirages : chaque objet sort, le plus rare reste rare (régression : une case jamais tirée, chances inversées)")
local fay = join("Fay", newProfile8(), 86)
advance(2)
for index = 1, 60 do
	decision(receipt(fay, 8303, `F-{index}`))
end
local seen, total = {}, 0
for _, entry in (exclusivesIn(dataOf(fay).Items)) do
	seen[entry.Id] = (seen[entry.Id] or 0) + 1
	total += 1
end
check(total == 600, `600 tirages ({total})`)
for index = 1, CELLS - 1 do
	check((seen[ITEMS[index].Id] or 0) > 0, `{ITEMS[index].Id} tiré au moins une fois ({seen[ITEMS[index].Id] or 0})`)
end
local epic = (seen.Exclusive_DiscoBall or 0) + (if FIVE then 0 else seen.Exclusive_GoldenGramophone or 0)
check(epic / total > 0.5 and epic / total < 0.7, `Épiques (60 %) : {math.floor(epic / total * 1000) / 10} %`)
check((seen.Exclusive_GoldenPlanet or 0) / total < 0.04, `Golden Planet (1 %) : {math.floor((seen.Exclusive_GoldenPlanet or 0) / total * 1000) / 10} %`)

-- Cantin 18/12 (Features.CrateLuck) : la caisse tire avec la chance actuelle de l'acheteur. Ici un cadeau du groupe ×3
-- (attributs GiftLuck / GiftLuckEndsAt, que rien d'autre n'écrit dans ce banc) : à ×3 les deux Épiques tombent à 0 % et les
-- autres cases font 62,5 / 25 / 10 / 2,5 % (attentes du banc odds2, calculées à part). Régression vue : don qui ignore la
-- chance affichée (Épiques tirés), ou caisse qui ne donne plus son compte d'objets.
if sharedModule("Config/Features").CrateLuck == true then
	section("chance du joueur (CrateLuck) : à ×3, plus aucun Épique, le compte d'objets reste juste")
	local gus = join("Gus", newProfile8(), 87)
	advance(2)
	-- 18/12 soir (LuckP3 allumé en PROD) : le cadeau du groupe ne donne plus de chance ; le ×3 vient de la dose personnelle.
	if sharedModule("Config/Features").LuckP3 == true then
		gus:SetAttribute("PersonalLuck", 3)
		gus:SetAttribute("PersonalLuckEndsAt", math.huge)
	else
		gus:SetAttribute("GiftLuck", 3)
		gus:SetAttribute("GiftLuckEndsAt", math.huge)
	end
	for index = 1, 30 do
		decision(receipt(gus, 8303, `G-{index}`))
	end
	local gusSeen, gusTotal = {}, 0
	for _, entry in (exclusivesIn(dataOf(gus).Items)) do
		gusSeen[entry.Id] = (gusSeen[entry.Id] or 0) + 1
		gusTotal += 1
	end
	check(gusTotal == 300, `300 tirages à ×3 ({gusTotal})`)
	check((gusSeen.Exclusive_DiscoBall or 0) == 0 and (FIVE or (gusSeen.Exclusive_GoldenGramophone or 0) == 0), `aucun Épique à ×3 (Disco Ball {gusSeen.Exclusive_DiscoBall or 0}, Golden Gramophone {gusSeen.Exclusive_GoldenGramophone or 0})`)
	local legendary = if FIVE then ITEMS[2] else ITEMS[3] -- le seul Légendaire de la caisse
	local rocket = (gusSeen[legendary.Id] or 0) / math.max(gusTotal, 1)
	check(rocket > 0.5 and rocket < 0.75, `{legendary.Name} (55 % à ×3 avec LuckP3, 62,5 % sans) : {math.floor(rocket * 1000) / 10} %`)
	-- Sans chance (Fay, plus haut) : les Épiques restent à 60 %, vérifié dans la section des tirages.
end

summary("scénario on")
