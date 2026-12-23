---------------------------------------------------------------- offres984, partie bouclier (L-981, Clément 23/12)
-- Suite du préambule de catalogue950 (écran v26 ouvert). O984_PASS : « vente » (bouclier et vente allumés, Ids de banc 9101 à
-- 9103), « eteint » (vente coupée, produits créés), « id0 » (vente allumée, produits pas créés). Attentes en littéraux.
-- Régressions attrapées : Lock 10 min encore proposé à côté du bouclier ; retiré alors que le bouclier ne se vend pas ; une
-- autre offre perdue ou déplacée ; mauvais produit derrière une carte du bouclier. Le prix montré vient de Roblox (pas lu ici) ;
-- celui du code est vérifié par le banc bouclierachat.
local SALE = O984_PASS == "vente"
local LOCK10 = 3747317540
local boosts, orders = {}, {}
for _, child in v2El(V2, "BoostsSection"):FindFirstChild("Grid"):GetChildren() do
	if string.sub(child.Name, 1, 6) == "Offer_" and child.Visible then
		table.insert(boosts, child)
	end
end
table.sort(boosts, function(a, b) return a.LayoutOrder < b.LayoutOrder end)
for _, child in boosts do
	table.insert(orders, string.sub(child.Name, 7))
end
local list = table.concat(orders, " ")
section(`B1 cartes ({O984_PASS})`)
check((card("Lock10") ~= nil) == not SALE, `Lock 10 min {if SALE then "absent" else "montré"}`)
for _, row in { { "BaseShield1h", 9101, "1h Shield" }, { "BaseShield24h", 9102, "24h Shield" }, { "BaseShield72h", 9103, "72h Shield" } } do
	check((card(row[1]) ~= nil) == SALE, `{row[1]} {if SALE then "montré" else "absent"}`)
	if SALE then
		check(text(row[1], "ItemName") == row[3], `« {text(row[1], "ItemName")} »`)
		buy(row[1])
		check(promptCount("Product", row[2]) == 1, `{row[1]} : sa fenêtre d'achat`)
	end
end
for _, key in { "CashX2", "SpeedX2", "FastOpen" } do
	check(card(key) ~= nil, `{key} toujours proposé`)
end
check(list == (if SALE then "SleepGuards Luck3 CashX2 SpeedX2 BaseShield1h BaseShield24h BaseShield72h" else "SleepGuards Luck3 CashX2 SpeedX2 Lock10"), `BOOSTS : « {list} »`)
if not SALE then
	buy("Lock10")
	check(promptCount("Product", LOCK10) == 1, "Lock 10 min s'achète comme avant")
end

summary(`offres984 bouclier {O984_PASS}`)
