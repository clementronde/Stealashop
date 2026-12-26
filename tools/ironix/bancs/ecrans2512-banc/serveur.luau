--!nocheck
-- Banc ecrans2512, serveur : vrais MonetizationService et DataService (harnais d'achats1312, comme bandeau2212). B_PASS : « on »
-- (PurchasedCard et Screens2512 allumés), « off » (Screens2512 coupé). Rien n'est recalculé : montants en littéraux ou lus où le jeu
-- les écrit (profil, attributs).
advance(1000)
startServer()
local ON = B_PASS == "on"
local MS = serverModule("MonetizationService")
local Mon = sharedModule("Config/Monetization")
OWNERSHIP = {} -- [passId] = "Owned" | "Trial" ; absent : None
function MarketplaceStub.GetPassOwnershipAsync(_self, _player, passId)
	taskLib.wait(0.05)
	return { Owned = OWNERSHIP[passId] == "Owned", Active = OWNERSHIP[passId] ~= nil }
end
local function decision(entry)
	settle(entry, 10)
	local d = entry.decision
	return if type(d) == "table" or type(d) == "userdata" then d.Name else tostring(d)
end
local function shown(player)
	local list = {}
	for _, e in REMOTE_LOG do
		if e.name == "PurchaseShown" and e.to == player then
			table.insert(list, e.args)
		end
	end
	return list
end
local function keys(player)
	local list = {}
	for _, args in shown(player) do
		table.insert(list, args[1])
	end
	return table.concat(list, " ")
end
local function expect(text)
	return if ON then text else ""
end
check(MS.Audit.on("PurchasedCard") == true and MS.Audit.on("Screens2512") == ON, `Screens2512 lu {tostring(ON)}`)

section("produits livrés")
local ada = join("Ada", newProfile8(), 91)
advance(6)
local n = 0
local function buy(player, id, name)
	n += 1
	local got = decision(receipt(player, id, `E25-{n}`))
	check(got == "PurchaseGranted", `{name} : {got}`)
	return `E25-{n}`
end
local speed0 = dataOf(ada).Stats and dataOf(ada).Stats.Speed
local starter = buy(ada, Mon.ProductByKey.StarterPack.Id, "Starter Pack")
check(keys(ada) == expect("StarterPack") and (not ON or (shown(ada)[1][2] == Mon.StarterPack.Cash and shown(ada)[1][3] == "")), `Starter Pack : sa carte, l'argent donné ({keys(ada)})`)
check(decision(receipt(ada, Mon.ProductByKey.StarterPack.Id, starter)) == "PurchaseGranted" and keys(ada) == expect("StarterPack"), "même reçu rappelé : pas de 2e carte")
buy(ada, Mon.ProductByKey.Speed10.Id, "Speed10")
check(keys(ada) == expect("StarterPack Speed10") and (not ON or shown(ada)[2][2] > 0), `Speed10 : la Speed gagnée ({if ON then shown(ada)[2][2] else "-"})`)
if ON then
	local text = notifies(ada, "Speed")
	local last = text[#text]
	local Format = sharedModule("Format")
	check(last ~= nil and string.find(tostring(last.args and last.args[1] or last), Format.short(shown(ada)[2][2]), 1, true) ~= nil, "le même nombre que le message du jeu")
end
buy(ada, Mon.ProductByKey.CashX2.Id, "×2 Cash")
buy(ada, Mon.ItemRobux.ByItem.Crowbar.Id, "Crowbar")
check(keys(ada) == expect("StarterPack Speed10 CashX2 WeaponCrowbar"), `boost et arme ({keys(ada)})`)
buy(ada, Mon.ProductByKey.Cash10.Id, "Cash10")
local cash = shown(ada)[if ON then 5 else 1]
check(cash ~= nil and cash[1] == "Cash10" and cash[3] ~= "", "pack d'argent : une seule carte, celle d'avant, avec son message")
check(#shown(ada) == (if ON then 5 else 1), `cinq achats, cinq cartes ({#shown(ada)})`)

section("cadeau, Open Now")
local bo = join("Bo", newProfile8(), 92)
advance(6)
MS.Gift.grant(bo, dataOf(bo), { Key = "Speed10", GiftKey = "GiftSpeed10", Kind = "Product" })
MS.Gift.grant(bo, dataOf(bo), { Key = "DoubleCash", GiftKey = "GiftDoubleCash", Kind = "Pass" })
flush()
check(#shown(bo) == 0, `cadeaux reçus (produit, passe) : jamais de carte ({keys(bo)})`)
buy(bo, Mon.ProductByKey.OpenNow.Tiers[1].Id, "Open Now")
check(#shown(bo) == 0, "Open Now : pas de carte, l'ouverture suffit")

section("caisse exclusive, sans ouverture ici")
local cy = join("Cy2", newProfile8(), 93)
advance(6)
buy(cy, Mon.Crate.Packs[2].Id, "lot de 3 caisses")
advance(1)
do
	local best, order = nil, -1
	local Items, Rarities = sharedModule("Config/Items"), sharedModule("Config/Rarities")
	local count = 0
	for _, entry in dataOf(cy).Items do
		if string.find(entry.Id, "^Exclusive_") then
			count += 1
			local o = Rarities.ById[Items.ById[entry.Id].Rarity].Order
			if o > order then
				best, order = Items.ById[entry.Id].Rarity, o
			end
		end
	end
	check(count == 3, `3 objets donnés ({count})`)
	local list = shown(cy)
	check(#list == (if ON then 1 else 0), `une carte pour le lot ({#list})`)
	if ON and #list == 1 then
		check(Items.ById[list[1][1]].Rarity == best and list[1][2] > 0, `l'objet le plus rare, son revenu ({list[1][1]}, {list[1][2]}/s)`)
	end
end

section("passes")
local di = join("Di", newProfile8(), 94)
advance(6)
local pass = Mon.PassByKey.AutoCollect
finishPassPurchase(di, pass.Id, false)
advance(8)
check(#shown(di) == 0, "fenêtre fermée sans achat : rien")
OWNERSHIP[pass.Id] = "Owned"
MARKET.owns[di.UserId] = { [pass.Id] = true }
finishPassPurchase(di, pass.Id, true)
advance(8)
check(di:GetAttribute("PassAutoCollect") == true and keys(di) == expect("AutoCollect"), `passe achetée : sa carte, une fois ({keys(di)})`)
local vip = Mon.PassByKey.DoubleSpeed
OWNERSHIP[vip.Id] = "Trial"
MARKET.owns[di.UserId][vip.Id] = true
finishPassPurchase(di, vip.Id, true)
advance(8)
check(di:GetAttribute("PassTrialDoubleSpeed") == true and keys(di) == expect("AutoCollect"), "essai gratuit : pas un achat, pas de carte")
local refused = Mon.PassByKey.DoubleCash
finishPassPurchase(di, refused.Id, true)
advance(20)
check(di:GetAttribute("PassDoubleCash") ~= true and keys(di) == expect("AutoCollect"), "passe pas confirmée par Roblox : ni don ni carte")
local allowed = MS.TestBuy.allowed
MS.TestBuy.allowed = function() return true end -- Studio, place du DEV
finishPassPurchase(di, refused.Id, true)
advance(20)
check(di:GetAttribute("PassDoubleCash") == true and keys(di) == expect("AutoCollect DoubleCash"), `achat de test au DEV : don et carte ({keys(di)})`)
MS.TestBuy.allowed = allowed
MARKET.owns[95] = { [pass.Id] = true }
local eva = join("Eva", newProfile8(), 95)
advance(80)
check(eva:GetAttribute("PassAutoCollect") == true and #shown(eva) == 0, "passe relue à l'arrivée : pas de carte")

section("envoi de la carte en erreur")
local fay = join("Fay", newProfile8(), 96)
advance(6)
local Net = sharedModule("Net/Net").Server
local real = Net.PurchaseShown
if pcall(function() Net.PurchaseShown = { Fire = function() error("remote en panne (banc)") end } end) then
	local cash0 = dataOf(fay).Cash
	local r = decision(receipt(fay, Mon.ProductByKey.StarterPack.Id, "E25-P"))
	Net.PurchaseShown = real
	advance(65, 0.5)
	check(r == "PurchaseGranted" and dataOf(fay).Cash == cash0 + Mon.StarterPack.Cash, "don fait une seule fois, aucun don refait")
	local pending = dataOf(fay).PendingGrants
	check(pending == nil or next(pending) == nil, "rien dans les dons à refaire")
else
	check(false, "table des remotes figée : panne pas jouée")
end
summary(`serveur {B_PASS}`)
