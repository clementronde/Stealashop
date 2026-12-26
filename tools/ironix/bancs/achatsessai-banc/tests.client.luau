---------------------------------------------------------------- achatsessai, passe client (après l'écran de luckpaliers)
-- Vrai RobuxShopController : avec l'attribut du serveur, un clic demande l'achat au serveur et n'ouvre rien ; sans lui, comme avant.
local LUCK4, LUCK2 = 2129664133, 2130140397
local card = cardsOf({ "DoubleLuck", "LuckTier4" })[1]
check(card ~= nil, "carte de Luck à l'écran")
local function asked()
	local n, last = 0, nil
	for _, fire in NET_FIRES do
		if fire.name == "TestPurchase" then
			n += 1
			last = fire
		end
	end
	return n, last
end
local opened, id = press(card)
check(opened == 1 and (id == LUCK2 or id == LUCK4) and asked() == 0, `sans l'attribut : fenêtre de Roblox ({opened}, Id {id}), rien demandé au serveur`)
games.client:GetService("Workspace"):SetAttribute("TestPurchases", true)
local openedNow = press(card)
local n, last = asked()
check(openedNow == 0 and n == 1 and last.args[1] == id and last.args[2] == true, `avec l'attribut : aucune fenêtre ({openedNow}), une demande au serveur ({n})`)
summary("banc achatsessai client")
