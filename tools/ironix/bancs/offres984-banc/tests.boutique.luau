---------------------------------------------------------------- offres984, partie boutique (L-984, Clément 22/12)
-- Suite du préambule de catalogue950 (écran v26 ouvert, aides card, text, buy, refresh, promptCount, fires).
-- Régressions attrapées : une carte Server Luck / Cash / Speed encore montrée (ou qui réapparaît quand une tranche tourne) ;
-- vue des chances d'une offre retirée ; clic d'une carte pas encore refaite qui ouvre l'achat ; une autre offre perdue ;
-- section BOOSTS cachée ou trouée ; pastille d'une tranche payée disparue ; interrupteur coupé différent d'avant.
local HIDE = O984_PASS == "retire"
BANC_FEATURES = {}
local KEYS = { "ServerLuck2", "ServerLuck4", "ServerLuck8", "ServerCash2", "ServerCash4", "ServerCash8", "ServerSpeed2", "ServerSpeed4", "ServerSpeed8" }
local IDS9 = { 3743231933, 3743231953, 3743231976, 9612, 9614, 9618, 9622, 9624, 9628 }
local function serverCards()
	local out = {}
	for _, key in KEYS do
		if card(key) then
			table.insert(out, key)
		end
	end
	return table.concat(out, " ")
end
local function boosts()
	local out = {}
	for _, child in v2El(V2, "BoostsSection"):FindFirstChild("Grid"):GetChildren() do
		if string.sub(child.Name, 1, 6) == "Offer_" and child.Visible then
			table.insert(out, string.sub(child.Name, 7))
		end
	end
	table.sort(out)
	return table.concat(out, " ")
end
local function asked()
	local windows, remotes = 0, 0
	for _, id in IDS9 do
		windows += promptCount("Product", id)
	end
	for _, key in KEYS do
		remotes += fires(key)
	end
	return windows, remotes
end
local OTHERS = "BubbleBoost CashX2"
local function running(luck, cash, speed)
	Workspace:SetAttribute("ServerLuck", luck)
	Workspace:SetAttribute("ServerCash", cash)
	Workspace:SetAttribute("ServerSpeed", speed)
	refresh()
end

section(`O1 cartes ({O984_PASS})`)
local FIRST = "ServerLuck2 ServerCash2 ServerSpeed2"
check(serverCards() == (if HIDE then "" else FIRST), `cartes de serveur : « {serverCards()} »`)
check(v2El(V2, "BoostsSection").Visible == true, "section BOOSTS montrée : elle garde ses autres offres")
print(`  BOOSTS : {boosts()}`)
for _, key in { "CashX2", "SpeedX2", "Luck3" } do
	check(card(key) ~= nil, `{key} (joueur seul) toujours proposé`)
end
check(card("DoubleLuck") ~= nil and card("DoubleCash") ~= nil, "gamepasses ×2 Luck et ×2 Cash toujours proposés")
for _, step in { { 2, 2, 2, "ServerLuck4 ServerCash4 ServerSpeed4" }, { 4, 4, 4, "ServerLuck8 ServerCash8 ServerSpeed8" }, { 8, 8, 8, "ServerLuck8 ServerCash8 ServerSpeed8" } } do
	running(step[1], step[2], step[3])
	check(serverCards() == (if HIDE then "" else step[4]), `×{step[1]} en cours : cartes « {serverCards()} »`)
end
running(nil, nil, nil)

section(`O2 vue des chances ({O984_PASS})`)
do
	local View = requireModule(CONTROLLERS:FindFirstChild("RobuxShop"):FindFirstChild("ChanceView"), "client")
	local api = { zone = function() return 1 end, displayOrder = 30 }
	for _, key in { "ServerLuck2", "ServerLuck4", "ServerLuck8" } do
		View.Open(key, api)
		check(View.IsOpen() == not HIDE and View.Concerns(key) == not HIDE, `{key} : vue ouverte = {tostring(View.IsOpen())}`)
		View.Close()
	end
	for _, key in { "Luck3", "DoubleLuck", "Crate" } do
		View.Open(key, api)
		check(View.IsOpen() and View.Key() == key, `{key} : vue toujours ouverte`)
		View.Close()
	end
	BANC_FEATURES = { ServerOffersHidden = false }
	View.Open("ServerLuck2", api)
	check(View.IsOpen(), "remise en service à chaud : la vue de la Server Luck s'ouvre")
	BANC_FEATURES = { ServerOffersHidden = true }
	View.Refresh()
	check(not View.IsOpen(), "retrait à chaud : la vue ouverte se ferme")
	BANC_FEATURES = {}
end

section(`O3 achat et bascule à chaud ({O984_PASS})`)
do
	BANC_FEATURES = { ServerOffersHidden = false }
	refresh()
	check(serverCards() == FIRST, `remis à chaud : « {serverCards()} »`)
	running(2, nil, nil)
	local luck4, cash2 = el("ServerLuck4", "BuyButton"), el("ServerCash2", "BuyButton")
	-- Retiré à chaud, cartes pas encore refaites : le clic tardif n'ouvre rien et ne demande rien au serveur.
	BANC_FEATURES = { ServerOffersHidden = true }
	click(luck4)
	click(cash2)
	local windows, remotes = asked()
	check(windows == 0 and remotes == 0, `clic tardif : {windows} fenêtre(s), {remotes} demande(s) au serveur (0, 0)`)
	refresh()
	check(serverCards() == "", `retiré à chaud : « {serverCards()} »`)
	running(nil, nil, nil)
	buy("CashX2")
	check(promptCount("Product", 3747317444) == 1, `×2 Cash du joueur : {promptCount("Product", 3747317444)} fenêtre d'achat (1)`)
	BANC_FEATURES = { ServerOffersHidden = false }
	refresh()
	buy("ServerCash2")
	check(promptCount("Product", 9612) == 1, "remis à chaud : l'achat s'ouvre de nouveau")
	BANC_FEATURES = {}
	refresh()
end

section(`O4 tranche payée toujours affichée ({O984_PASS})`)
do
	local Pills = requireModule(moduleScript(CONTROLLERS, "EventPillsController", "client/Controllers/EventPillsController.luau"), "client")
	Workspace:SetAttribute("ServerLuck", 4)
	Workspace:SetAttribute("ServerLuckEndsAt", 10300)
	Workspace:SetAttribute("ServerCash", 2)
	Workspace:SetAttribute("ServerCashEndsAt", 10600)
	Workspace:SetAttribute("ServerSpeed", 8)
	Workspace:SetAttribute("ServerSpeedEndsAt", 10900)
	local out = {}
	for _, entry in Pills.Collect(Workspace, 10000, true, { Events = true }) do
		if string.sub(entry.Key, 1, 6) == "Server" then
			table.insert(out, `{entry.Name} {entry.Factor} {math.floor(entry.Remaining)}`)
		end
	end
	local shown = table.concat(out, " | ")
	check(shown == "SERVER LUCK ×4 300 | SERVER CASH ×2 600 | SERVER SPEED ×8 900", `pastilles : « {shown} »`)
end

summary(`offres984 boutique {O984_PASS}`)
