--!nocheck
-- Banc bandeau2212, serveur : vrais MonetizationService et DataService (harnais d'achats1312). B_PASS : « on » (PurchasedCard
-- allumé), « off » (coupé). Aucun objet exposé : Cash10 = 10 min × 50 $ = 500 $.
advance(1000)
startServer()
local ON = B_PASS == "on"
local MS = serverModule("MonetizationService")
local Mon = sharedModule("Config/Monetization")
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
local function messages(player)
	return #notifies(player, "added to your cash")
end
section(`achat d'un pack d'argent (passe {B_PASS})`)
check(MS.Audit.on("PurchasedCard") == ON, `PurchasedCard lu {tostring(ON)}`)
local ada = join("Ada", newProfile8(), 91)
advance(6)
local cash0 = dataOf(ada).Cash
check(decision(receipt(ada, Mon.ProductByKey.Cash10.Id, "BD-1")) == "PurchaseGranted" and dataOf(ada).Cash == cash0 + 500, "reçu Cash10 : PurchaseGranted, 500 $ donnés")
if ON then
	local list = shown(ada)
	check(#list == 1 and list[1][1] == "Cash10" and list[1][2] == 500 and list[1][3] == "+$500 added to your cash!", `PurchaseShown("Cash10", 500, message) une fois ({#list})`)
	check(messages(ada) == 0, "le message est remplacé")
else
	check(#shown(ada) == 0 and #notifies(ada, "+$500 added to your cash!") == 1, "coupé : le message seul, comme avant")
end
check(decision(receipt(ada, Mon.ProductByKey.Cash10.Id, "BD-1")) == "PurchaseGranted" and dataOf(ada).Cash == cash0 + 500, "même reçu rappelé : rien de plus")
check(#shown(ada) == (if ON then 1 else 0) and messages(ada) == (if ON then 0 else 1), "ni 2e carte, ni 2e message")

section("cadeau reçu d'un autre joueur")
local bo = join("Bo", newProfile8(), 92)
advance(6)
local cash1 = dataOf(bo).Cash
MS.Gift.grant(bo, dataOf(bo), { Key = "Cash10", GiftKey = "GiftCash10", Kind = "Product" })
flush()
check(dataOf(bo).Cash == cash1 + 500, "500 $ reçus")
check(#shown(bo) == 0 and messages(bo) == 1, `le message d'avant, jamais la carte ({#shown(bo)} ; {messages(bo)})`)

section("autres achats")
local cy = join("Cy2", newProfile8(), 93)
advance(6)
check(decision(receipt(cy, Mon.ProductByKey.StarterPack.Id, "BD-2")) == "PurchaseGranted" and decision(receipt(cy, Mon.ProductByKey.Speed10.Id, "BD-3")) == "PurchaseGranted", "Starter Pack et Speed10 livrés")
check(#shown(cy) == 0 and #notifies(cy, "") >= 2, `leurs messages, pas de carte ({#notifies(cy, "")})`)

section("envoi de la carte en erreur")
local di = join("Di", newProfile8(), 94)
advance(6)
local cash2 = dataOf(di).Cash
local Net = sharedModule("Net/Net").Server
local real = Net.PurchaseShown
if pcall(function() Net.PurchaseShown = { Fire = function() error("remote en panne (banc)") end } end) then
	local r = decision(receipt(di, Mon.ProductByKey.Cash10.Id, "BD-4"))
	Net.PurchaseShown = real
	advance(65, 0.5)
	check(r == "PurchaseGranted" and dataOf(di).Cash == cash2 + 500, "argent donné une seule fois, aucun don refait")
	check(messages(di) == 1, "le message remplace la carte")
else
	check(false, "table des remotes figée : panne pas jouée")
end
summary(`serveur {B_PASS}`)
