--!nocheck
---------------------------------------------------------------- robuxbulles, partie « boutique » (L-890, écran v2)
-- VARIANTE : on, coupe (ServerLuckHideNext allumé, comme le dépôt), ongris, coupegris (ServerLuckHideNext coupé : avant,
-- cartes ×4 et ×8 grisées « Needs ×N »).
local ON = string.sub(VARIANTE, 1, 2) == "on"
local GRIS = string.find(VARIANTE, "gris", 1, true) ~= nil
local ALL = "ServerLuck2,ServerLuck4,ServerLuck8"
-- Cartes Server Luck attendues : allumé `on` ; coupé : `hide` (HideNext allumé) ou les trois (HideNext coupé).
local function expect(on, hide)
	return if ON then on elseif GRIS then ALL else hide
end
local HUD = buildHud(PLAYER_GUI)
local V2 = buildRobuxShopV2(PLAYER_GUI)
P1:SetAttribute("Income", 100)
P1:SetAttribute("PaidRandomItems", "allowed")
startClient()
click(hudButton(HUD, "RobuxShopButton"))
advance(0.5)
check(V2.Enabled == true, "écran v2 ouvert")

local LUCK = { "ServerLuck2", "ServerLuck4", "ServerLuck8" }
local TRAIN = { "DoubleSpeed", "DoubleTraining", "TrainingTier8", "TrainingTier16", "TrainingTier32", "TrainingTier64" }
-- L-950 (17/12 tard, Features.RobuxCatalogL950Dev allumé dans le jeu DEV de ce banc) : l'échelle Cash continue à ×32 et ×64 ;
-- le dernier palier est ×64 (attentes d'avant : tests.boutique.luau.avant-l950).
local CASH = { "DoubleCash", "CashTier4", "CashTier8", "CashTier16", "CashTier32", "CashTier64" }
local function card(key)
	return v2Card(V2, key)
end
local function shown(keys)
	local out = {}
	for _, key in keys do
		if card(key) ~= nil then
			table.insert(out, key)
		end
	end
	return table.concat(out, ",")
end
local function price(key)
	local c = card(key)
	local label = c and c:FindFirstChild("Price", true)
	return label and label.Text or "?"
end
local function noNeeds()
	for _, d in V2:GetDescendants() do
		if d:IsA("TextLabel") and string.find(d.Text, "Needs", 1, true) then
			return false
		end
	end
	return true
end
local function settle()
	flush()
	advance(1.2) -- rafraîchissement de la boutique (chaque seconde)
end
-- Clic sur la carte `key` : { kind, id } de la fenêtre ouverte par le client, ou { kind = "Net", id = <remote>:<arg> }.
local function buy(key)
	local fires, prompts = #NET_FIRES, #MARKET.prompts
	click(card(key):FindFirstChild("BuyButton", true))
	advance(0.2)
	local out = {}
	for i = prompts + 1, #MARKET.prompts do
		table.insert(out, `{MARKET.prompts[i].kind}:{MARKET.prompts[i].id}`)
	end
	for i = fires + 1, #NET_FIRES do
		table.insert(out, `Net:{NET_FIRES[i].name}:{tostring(NET_FIRES[i].args[1])}`)
	end
	return table.concat(out, ",")
end
local function ownedText(key)
	local c = card(key)
	local owned = c and c:FindFirstChild("Owned")
	local label = owned and owned:FindFirstChild("OwnedLabel")
	return if owned and owned.Visible and label then label.Text else "-"
end
local function buyVisible(key)
	local c = card(key)
	local b = c and c:FindFirstChild("BuyButton", true)
	return b ~= nil and b.Visible == true
end

section("R1 rien de possédé, aucune chance en cours")
check(shown(LUCK) == expect("ServerLuck2", "ServerLuck2"), `Server Luck : {expect("ServerLuck2", "ServerLuck2")} ({shown(LUCK)})`)
check(shown(TRAIN) == "DoubleSpeed", `Speed : une carte, ×2 ({shown(TRAIN)})`)
check(shown(CASH) == "DoubleCash", `Cash : une carte, ×2 ({shown(CASH)})`)
if ON or not GRIS then
	check(noNeeds(), "aucun « Needs »")
else
	check(price("ServerLuck4") == "Needs ×2" and price("ServerLuck8") == "Needs ×4", `coupé sans HideNext : « Needs ×N » comme avant ({price("ServerLuck4")}, {price("ServerLuck8")})`)
end
local b2 = buy("ServerLuck2")
check(b2 == "Product:7702", `clic ×2 Server Luck : fenêtre du produit 7702 ouverte par le client ({b2})`)
local bs = buy("DoubleSpeed")
check(bs == "GamePass:9102", `clic ×2 Speed : fenêtre du gamepass 9102 ({bs})`)
local bc = buy("DoubleCash")
check(bc == "GamePass:9202", `clic ×2 Cash : fenêtre du gamepass 9202 ({bc})`)

section("R2 un ×2 tourne sur le serveur")
Workspace:SetAttribute("ServerLuck", 2)
settle()
check(shown(LUCK) == expect("ServerLuck4", "ServerLuck2,ServerLuck4"), `cartes : {expect("ServerLuck4", "ServerLuck2,ServerLuck4")} ({shown(LUCK)})`)
check(price("ServerLuck4") ~= "?" and string.find(price("ServerLuck4"), "Needs", 1, true) == nil, `×4 sans « Needs » (prix : {price("ServerLuck4")})`)
if ON then
	check(noNeeds(), "aucun « Needs »")
end
local b4 = buy("ServerLuck4")
check(b4 == "Net:PromptServerLuck:ServerLuck4", `clic ×4 : demandé au serveur (L-731), aucune fenêtre du client ({b4})`)

section("R3 un ×4 tourne")
Workspace:SetAttribute("ServerLuck", 4)
settle()
check(shown(LUCK) == expect("ServerLuck8", ALL), `cartes : {expect("ServerLuck8", ALL)} ({shown(LUCK)})`)
local b8 = buy("ServerLuck8")
check(b8 == "Net:PromptServerLuck:ServerLuck8", `clic ×8 : demandé au serveur ({b8})`)

section("R4 un ×8 tourne : le ×8 se rachète (prolonge)")
Workspace:SetAttribute("ServerLuck", 8)
settle()
check(shown(LUCK) == expect("ServerLuck8", ALL), `cartes : {expect("ServerLuck8", ALL)} ({shown(LUCK)})`)
-- Alignement du 17/12 tard (RobuxCatalogL950 allumé partout, vrais Ids) : les cartes Server Cash et Server Speed du L-950 sont
-- dans la boutique ; coupé sans HideNext, leurs paliers ×4 et ×8 sont grisés « Needs ×N » comme l'était Server Luck (aucun
-- Server Cash ni Server Speed ne tourne ici). Partout ailleurs, toujours aucun « Needs » (attente d'avant : .avant-alignement).
local function needsList()
	local out = {}
	for _, d in V2:GetDescendants() do
		if d:IsA("TextLabel") and string.find(d.Text, "Needs", 1, true) then
			local offer = d:FindFirstAncestorWhichIsA("GuiObject")
			while offer and string.sub(offer.Name, 1, 6) ~= "Offer_" do
				offer = offer.Parent
			end
			table.insert(out, `{offer and offer.Name or "?"}={d.Text}`)
		end
	end
	table.sort(out)
	return table.concat(out, ",")
end
local NEEDS4 = if not ON and GRIS then "Offer_ServerCash4=Needs ×2,Offer_ServerCash8=Needs ×4,Offer_ServerSpeed4=Needs ×2,Offer_ServerSpeed8=Needs ×4" else ""
check(buyVisible("ServerLuck8") and needsList() == NEEDS4, `×8 achetable, « Needs » : « {NEEDS4} » ({needsList()})`)
local b88 = buy("ServerLuck8")
check(b88 == "Net:PromptServerLuck:ServerLuck8", `clic ×8 : demandé au serveur ({b88})`)

section("R5 fin de toute chance")
Workspace:SetAttribute("ServerLuck", nil)
settle()
check(shown(LUCK) == expect("ServerLuck2", "ServerLuck2"), `retour : {expect("ServerLuck2", "ServerLuck2")} ({shown(LUCK)})`)
if ON then
	check(noNeeds(), "aucun « Needs »")
end

section("R6 palier suivant après l'achat confirmé (attribut Pass<Clé> posé par le serveur)")
P1:SetAttribute("PassDoubleSpeed", true)
settle()
check(shown(TRAIN) == "DoubleTraining", `Speed : ×4 après ×2 ({shown(TRAIN)})`)
local bt = buy("DoubleTraining")
check(bt == "GamePass:9104", `clic : gamepass 9104 ({bt})`)
for _, key in TRAIN do
	P1:SetAttribute("Pass" .. key, true)
end
for _, key in CASH do
	P1:SetAttribute("Pass" .. key, true)
end
P1:SetAttribute("PassAutoCollect", true)
settle()
check(shown(TRAIN) == "TrainingTier64", `Speed : dernier palier ({shown(TRAIN)})`)
check(shown(CASH) == "CashTier64", `Cash : dernier palier ({shown(CASH)})`)
local top = if ON then "MAX" else "OWNED"
check(ownedText("TrainingTier64") == top, `×64 Speed : « {top} » ({ownedText("TrainingTier64")})`)
check(ownedText("CashTier64") == top, `×64 Cash : « {top} » ({ownedText("CashTier64")})`)
check(not buyVisible("TrainingTier64") and not buyVisible("CashTier64"), "dernier palier : pas de bouton d'achat")
check(ownedText("AutoCollect") == "OWNED", `autre gamepass possédé : « OWNED » ({ownedText("AutoCollect")})`)
local before = #MARKET.prompts
click(card("TrainingTier64"):FindFirstChild("BuyButton", true))
advance(0.2)
check(#MARKET.prompts == before, "clic tardif sur ×64 possédé : rien")

summary(`robuxbulles boutique {VARIANTE}`)
