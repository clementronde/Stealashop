print("\n== T. L-1050 point 6 : tableau de Clément, un achat par ligne")
local function achat(key, amount)
	NetServer.Server.PurchaseShown:Fire(P1, key, amount or 0, "")
end
new("ImageLabel", { Name = "Icon", Image = "rbxassetid://carte-passe" }, new("Frame", { Name = "Offer_DoubleCash" }, shop))
for name, id in { ICON_TOOL_Crowbar = "pied-de-biche", ICON_Trail_Vent = "vent", ICON_Exclusive_DiscoBall = "disco", UI_Icon_DP_Revenge = "copie", UI_Icon_SpeedBoost = "bulle" } do
	new("Decal", { Name = name, Texture = "rbxassetid://" .. id }, ASSETS:FindFirstChild("UiIcons"))
end
-- clé, nombre du serveur, étiquette, nom, ligne, GainIcon visible, image (nil : pas jugée)
local rows = {
	{ "DoubleCash", 0, "GAME PASS", "×2 CASH", "×2 ALL YOUR INCOME", false, "rbxassetid://carte-passe" },
	{ "TrainingTier64", 0, "GAME PASS", "×64 SPEED", "×64 TREADMILL SPEED", false },
	{ "AutoCollect", 0, "GAME PASS", "AUTO COLLECT", "CASH COLLECTS ITSELF", false },
	{ "ExtraStands", 0, "GAME PASS", "+4 DISPLAYS", "4 EXTRA DISPLAYS", false },
	{ "ServerLuck2", 0, "SERVER BOOST", "×2 SERVER LUCK", "30 MINUTES", false },
	{ "ServerCash4", 0, "SERVER BOOST", "×4 SERVER CASH", "30 MINUTES", false },
	{ "CashX2", 0, "BOOST", "×2 CASH", "30 MINUTES", false },
	{ "Luck3", 0, "BOOST", "×3 LUCK", "30 MINUTES", false },
	{ "SleepGuards", 0, "BOOST", "SLEEPING GUARDS 60S", "60 SECONDS", false },
	{ "WeaponCrowbar", 0, "WEAPON", "CROWBAR", nil, false, "rbxassetid://pied-de-biche" },
	{ "TrailWind", 0, "TRAIL", "WIND", "×3 SPEED", false, "rbxassetid://vent" },
	{ "Speed10", 12500, "SPEED PACK", "10 MINUTES OF SPEED", "+12.5K SPEED", false },
	{ "StarterPack", 2600, "STARTER PACK", "STARTER PACK", "+$2.6K", true },
	{ "BaseShield1h", 3900, "SHOP SHIELD", "1 HOUR", "ENDS IN 1H 05M", false },
	{ "BaseShield24h", 86399.4, "SHOP SHIELD", "24 HOURS", "ENDS IN 24H 00M", false },
	{ "Lock10", 599.8, "SHOP SHIELD", "10 MINUTES", "ENDS IN 10M", false },
	{ "ShopLock30", 0, "SHOP SHIELD", "30 MINUTES", "ENDS IN 30M", false },
	{ "Bubble50", 0, "BOOST", "×50 TREADMILL", "", false, "rbxassetid://bulle" },
	{ "LevelSkip", 0, "TREADMILL", "+1 LEVEL", "", false },
	{ "FastOpen", 0, "GAME PASS", "LONG LOCK", "×2 SHOP LOCK TIME", false },
	{ "Revenge1", 0, "REVENGE", "STOLEN ITEM COPY", "", false, "rbxassetid://copie" },
	{ "OfflineX2", 0, "OFFLINE CASH", "OFFLINE CASH ×2", "", false },
}
for _, row in rows do
	local key = row[1]
	achat(key, row[2])
	fine(0.4)
	local card = gui.Card
	check(open(key) and card.Tag.Text == row[3] and card.ItemName.Text == row[4], `{key} : « {card.Tag.Text} », « {card.ItemName.Text} »`)
	check(row[5] == nil or card.Gain.Text == row[5], `{key} : ligne « {card.Gain.Text} »`)
	check(card.GainIcon.Visible == row[6], `{key} : billet {if row[6] then "montré" else "caché"}`)
	check(row[7] == nil or card.Icon.Image == row[7], `{key} : image {card.Icon.Image}`)
	ok()
	fine(0.5)
end
check(free(), "toutes fermées : UI rendue")
do
	local Mon = requireModule(ReplicatedStorage.Shared.Config.Monetization, "client")
	local long = {}
	for _, pass in Mon.Passes do
		if pass.Ready then
			achat(pass.Key)
			fine(0.3)
			local n = utf8.len(gui.Card.Gain.Text) or 99
			if not open(pass.Key) or n < 1 or n > 22 then
				table.insert(long, `{pass.Key} ({n})`)
			end
			ok()
			fine(0.4)
		end
	end
	check(#long == 0, `chaque passe en vente : un effet de 1 à 22 lettres ({table.concat(long, ", ")})`)
end
achat("WeaponCrowbar")
fine(0.3)
check(string.match(gui.Card.Gain.Text, "^POWER: %d") ~= nil, `arme : sa puissance, comme en boutique ({gui.Card.Gain.Text})`)
ok()
fine(0.5)
buy("Cash10", 2600000)
fine(0.3)
check(open("Cash10") and gui.Card.Tag.Text == "CASH PACK" and gui.Card.Gain.Text == "+$2.6M" and gui.Card.GainIcon.Visible == true, "pack d'argent ensuite : sa carte d'avant, billet revenu")
ok()
fine(0.5)

print("\n== C. Caisse exclusive : après les ouvertures")
P1:SetAttribute("RevealProtected", true)
achat("Exclusive_DiscoBall", 1200)
fine(3)
check(gui.Enabled == false and Card.GetState().Waiting == 1, "pendant l'ouverture : la carte attend, l'objet n'est pas dévoilé")
P1:SetAttribute("RevealProtected", nil)
fine(1)
check(gui.Enabled == false, "1 s entre deux caisses d'un lot : toujours rien")
P1:SetAttribute("RevealProtected", true)
fine(3)
P1:SetAttribute("RevealProtected", nil)
fine(2.2)
check(open("Exclusive_DiscoBall") and gui.Card.Tag.Text == "EXCLUSIVE CRATE" and gui.Card.ItemName.Text == "DISCO BALL", `lot fini : {gui.Card.ItemName.Text}`)
check(gui.Card.Gain.Text == "+$1.2K/s" and gui.Card.GainIcon.Visible == true and gui.Card.Icon.Image == "rbxassetid://disco", `son gain par seconde, son image ({gui.Card.Gain.Text})`)
ok()
fine(0.5)

print("\n== X. Rien à montrer")
achat("CleInconnue")
fine(0.5)
check(gui.Enabled == false and Card.GetState().Waiting == 0 and logHas("pas de carte pour CleInconnue", "WARN"), "clé inconnue : ni carte vide ni file bloquée, une ligne dans la sortie")
gui:Destroy()
starter:Destroy()
local before = #stack:GetChildren()
achat("DoubleCash")
fine(0.5)
check(Card.GetState().Waiting == 0 and #stack:GetChildren() == before and free(), "UI_Obtained absent : pas de second message, rien de masqué")
summary()
