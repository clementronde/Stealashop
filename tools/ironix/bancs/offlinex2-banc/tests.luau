--!nocheck
-- Banc offlinex2 (Cantin 17/12, voir run.sh) : ×2 des gains hors ligne contre 49 R$ (DoubleButton d'UI_Offline). Vrais
-- OfflineService, MonetizationService, DataService, DisplayService et OfflineController sur le faux Roblox d'a53. Attentes en
-- littéraux (49 R$, ×2, produit de banc 9801, montants écrits à la main), jamais recalculées depuis Config.
-- Chaque section dit quelle régression elle attrape (revue pr-test-analyzer).
local PASS = OFFLINEX2_PASS
local SWITCH = PASS == "on" or PASS == "test" -- OfflineDoubleOn()
local SELLS = PASS == "on" -- prix écrit, fenêtre d'achat au clic
local DELIVERS = PASS ~= "test" -- un reçu payé est livré (interrupteur coupé compris)
local ID = 9801

-- NotifyController du banc : les messages du client (« Soon »).
SOURCES["stub/NotifyController"] = [==[
local NotifyController = {}
function NotifyController.Show(message, kind)
	table.insert(CLIENT_NOTIFIES, { message = message, kind = kind })
end
return NotifyController
]==]
CLIENT_NOTIFIES = {}
moduleScript(SERVICES, "OfflineService", "server/Services/OfflineService.luau")
moduleScript(CONTROLLERS, "OfflineController", "client/Controllers/OfflineController.luau")
moduleScript(CONTROLLERS, "NotifyController", "stub/NotifyController")

-- Shared/LoadingGate lit time() (absent du faux Roblox) : l'horloge du banc.
time = time or function()
	return now()
end

advance(1000)
startServer()
local MS = serverModule("MonetizationService")
local OS = serverModule("OfflineService")
local DS = serverModule("DataService")
local DispS = serverModule("DisplayService")
local Mon = sharedModule("Config/Monetization")
local Offline = sharedModule("Config/Offline")

local function decision(entry)
	settle(entry, 10)
	local d = entry.decision
	return if type(d) == "table" or type(d) == "userdata" then d.Name else tostring(d)
end
local function savedWith(purchaseId)
	for _, data in SAVED do
		if type(data.Purchases) == "table" and data.Purchases[purchaseId] ~= nil then
			return data
		end
	end
	return nil
end
local function productPrompts(player)
	local out = {}
	for _, p in MARKET.prompts do
		if p.kind == "Product" and p.player == player then
			table.insert(out, p.id)
		end
	end
	return out
end
-- Versements des gains hors ligne (DisplayService.AddOfflineEarnings, vrai versement gardé) : le revenu des présentoirs
-- tombe aussi dans l'argent pendant le banc, on compte donc ce qui passe par ici. PAID[joueur] = somme versée.
PAID = {}
do
	local real = DispS.AddOfflineEarnings
	DispS.AddOfflineEarnings = function(player, amount)
		local ok = real(player, amount)
		if ok then
			PAID[player] = (PAID[player] or 0) + amount
		end
		return ok
	end
end
local function cash(player)
	return PAID[player] or 0
end
-- Gains hors ligne en attente posés à la main (comme un retour), publiés au client par l'attribut OfflinePending.
local function setPending(player, amount)
	DS.Get(player).Offline.Pending = amount
	player:SetAttribute("OfflinePending", amount)
	flush()
end
local function pendingOf(player)
	return DS.Get(player).Offline.Pending or 0
end
local function profileWithPending(amount)
	local data = newProfile8()
	data.Offline = data.Offline or {}
	data.Offline.LastSeenAt = 0
	data.Offline.Income = 0
	data.Offline.Pending = amount
	return data
end

---------------------------------------------------------------- 0. réglages
-- Régressions attrapées : prix ou multiplicateur changés sans décision (49 R$, ×2 de Cantin, pas l'ancien ×10 à 99) ;
-- interrupteur pas suivi ; Id mal choisi.
section(`0 réglages (passe {PASS})`)
do
	local offer = Mon.OfflineDouble
	check(offer ~= nil and offer.Price == 49, `prix : 49 R$ ({tostring(offer and offer.Price)})`)
	check(offer ~= nil and offer.Key == "OfflineX2", `clé DEV : OfflineX2 ({tostring(offer and offer.Key)})`)
	check(offer ~= nil and offer.Id == (if PASS == "test" then 0 else ID), `Id : {tostring(offer and offer.Id)}`)
	check(Offline.PaidMultiplier == 2, `multiplicateur : 2 ({tostring(Offline.PaidMultiplier)})`)
	check(Mon.OfflineDoubleOn() == SWITCH, `OfflineDoubleOn() = {tostring(SWITCH)}`)
	check((Mon.OfflineDoubleOffer() ~= nil) == SELLS, `OfflineDoubleOffer() {if SELLS then "proposé" else "nil"}`)
	check(Mon.PurchasesDisabled == (PASS == "test"), `PurchasesDisabled = {tostring(PASS == "test")}`)
end

---------------------------------------------------------------- 1. reçu : 2 × les gains en attente, une fois
-- Régressions attrapées : montant pas multiplié, multiplié deux fois (×2 + Claim), ou pris au client ; attente pas vidée
-- (Claim qui repaye) ; même reçu rappelé qui redonne ; PurchaseGranted avant la sauvegarde ; attribut pas remis à 0.
section("1 reçu")
-- Gains posés après le chargement : un profil préparé passe par la conversion de l'économie (DataService), qui change les
-- montants.
local ann = join("Ann", profileWithPending(0), 5101)
advance(2)
setPending(ann, 1234)
check(OS.GetPending(ann) == 1234 and ann:GetAttribute("OfflinePending") == 1234, `1 234 $ en attente ({OS.GetPending(ann)})`)
local cash0 = cash(ann)
local d1 = decision(receipt(ann, ID, "OX-1"))
if DELIVERS then
	check(d1 == "PurchaseGranted", `reçu : PurchaseGranted ({d1})`)
	check(cash(ann) - cash0 == 2468, `2 × 1 234 = 2 468 $ versés ({cash(ann) - cash0})`)
	check(pendingOf(ann) == 0, `attente vidée ({pendingOf(ann)})`)
	check(ann:GetAttribute("OfflinePending") == 0, `attribut OfflinePending = 0 ({tostring(ann:GetAttribute("OfflinePending"))})`)
	check(savedWith("OX-1") ~= nil, "PurchaseId OX-1 sauvegardé")
	local d1b = decision(receipt(ann, ID, "OX-1"))
	check(d1b == "PurchaseGranted" and cash(ann) - cash0 == 2468, `même reçu rappelé : rien de plus ({d1b}, {cash(ann) - cash0})`)
	advance(1.1)
	fireAs(ann, "ClaimOffline")
	flush()
	check(cash(ann) - cash0 == 2468, `Claim après le ×2 : rien de plus ({cash(ann) - cash0})`)
else
	check(d1 == "NotProcessedYet", `jeu TEST (achats coupés) : NotProcessedYet ({d1})`)
	check(cash(ann) == cash0 and pendingOf(ann) == 1234, "rien versé, attente gardée")
	check(DS.Get(ann).Purchases["OX-1"] == nil, "rien noté")
end
check(#productPrompts(ann) == 0, "aucune fenêtre d'achat ouverte par le serveur")

---------------------------------------------------------------- 2. reçu sans rien en attente (V0 : NotProcessedYet)
-- Régressions attrapées : Robux acceptés sans rien verser (Claim parti avant le reçu) ; reçu noté puis perdu ; à
-- l'inverse, reçu jamais servi alors que de nouveaux gains attendent.
section("2 reçu sans attente")
if DELIVERS then
	local before = cash(ann)
	local d = decision(receipt(ann, ID, "OX-2"))
	check(d == "NotProcessedYet", `rien en attente : NotProcessedYet ({d})`)
	check(cash(ann) == before, "rien versé")
	check(DS.Get(ann).Purchases["OX-2"] == nil and savedWith("OX-2") == nil, "rien noté (Roblox rappellera le reçu)")
	check(DS.Get(ann).PendingGrants == nil or DS.Get(ann).PendingGrants["OX-2"] == nil, "pas de don à refaire")
	-- Le reçu rappelé plus tard trouve de nouveaux gains : 2 × 500 = 1 000.
	setPending(ann, 500)
	local again = decision(receipt(ann, ID, "OX-2"))
	check(again == "PurchaseGranted" and cash(ann) - before == 1000, `rappelé avec 500 $ en attente : 1 000 $ ({again}, {cash(ann) - before})`)
	check(pendingOf(ann) == 0, "attente vidée")
	-- Claim normal inchangé : 1 × (300 $).
	setPending(ann, 300)
	local c0 = cash(ann)
	advance(1.1)
	fireAs(ann, "ClaimOffline")
	flush()
	check(cash(ann) - c0 == 300 and pendingOf(ann) == 0, `Claim gratuit : 1 × 300 = 300 $ ({cash(ann) - c0})`)
end

---------------------------------------------------------------- 3. versement raté : don à refaire, donné une fois
-- Régressions attrapées : reçu payé perdu quand le versement échoue ; attente vidée sans versement ; don à refaire donné
-- deux fois ou jamais.
section("3 versement raté")
if DELIVERS then
	setPending(ann, 700)
	local c0 = cash(ann)
	local real = DispS.AddOfflineEarnings
	DispS.AddOfflineEarnings = function()
		return false
	end
	local d = decision(receipt(ann, ID, "OX-F"))
	DispS.AddOfflineEarnings = real
	check(d == "PurchaseGranted", `versement refusé : reçu noté ({d})`)
	check(cash(ann) == c0 and pendingOf(ann) == 700, `rien versé, attente gardée ({cash(ann) - c0}, {pendingOf(ann)})`)
	local pending = DS.Get(ann).PendingGrants
	check(type(pending) == "table" and pending["OX-F"] ~= nil, "don à refaire gardé (PendingGrants)")
	advance(65)
	flush()
	check(cash(ann) - c0 == 1400, `don refait : 2 × 700 = 1 400 $ ({cash(ann) - c0})`)
	check(pendingOf(ann) == 0 and (DS.Get(ann).PendingGrants or {})["OX-F"] == nil, "attente vidée, don à refaire retiré")
	advance(65)
	flush()
	check(cash(ann) - c0 == 1400, `une seule fois ({cash(ann) - c0})`)
end

---------------------------------------------------------------- 4. client : DoubleButton
-- Régressions attrapées : fenêtre d'achat ouverte coupé, sans gains, ou seule ; prix ou « ×2 » pas écrits (ou écrits coupé) ;
-- Claim possible pendant l'achat (le reçu ne trouverait plus rien) ; deux fenêtres ; écran pas fermé après le versement ;
-- « Soon » perdu coupé.
section("4 client")
local cy = join("Cy", profileWithPending(0), 5102)
setPending(cy, 1000)
do
	local gui = make("ScreenGui", { Name = "UI_Offline", Enabled = false }, cy:FindFirstChild("PlayerGui"))
	gui:SetAttribute("ScreenGroup", "Menu")
	local root = make("Frame", { Name = "Root" }, gui)
	local window = make("Frame", { Name = "Window" }, root)
	make("TextLabel", { Name = "EarnedLabel", Text = "EARNED" }, window)
	make("ImageLabel", { Name = "CashIcon" }, window)
	make("TextLabel", { Name = "Amount", Text = "$0" }, window)
	make("TextButton", { Name = "ClaimButton", Text = "" }, window)
	local double = make("TextButton", { Name = "DoubleButton", Text = "" }, window)
	local content = make("Frame", { Name = "Content" }, double)
	make("ImageLabel", { Name = "RobuxIcon" }, content)
	make("TextLabel", { Name = "PriceLabel", Text = "99" }, content)
	make("TextLabel", { Name = "TwoXTag", Text = "×10" }, double)
	make("ScreenGui", { Name = "UI_HUD" }, cy:FindFirstChild("PlayerGui"))
end
advance(2)
startClient(cy)
advance(6)
local gui = cy:FindFirstChild("PlayerGui"):FindFirstChild("UI_Offline")
local double = gui:FindFirstChild("DoubleButton", true)
local claimButton = gui:FindFirstChild("ClaimButton", true)
local price = gui:FindFirstChild("PriceLabel", true)
local tag = gui:FindFirstChild("TwoXTag", true)
check(gui.Enabled == true, "écran ouvert avec 1 000 $ en attente")
if SELLS then
	check(price.Text == "49", `PriceLabel = 49 ({price.Text})`)
	check(tag.Text == "×2", `TwoXTag = ×2 ({tag.Text})`)
else
	check(price.Text == "99" and tag.Text == "×10", `coupé : textes de Clément ({price.Text}, {tag.Text})`)
end
local claims0 = #serverCalls("ClaimOffline")
local prompts0 = #productPrompts(cy)
advance(5)
check(#productPrompts(cy) == prompts0, "aucune fenêtre sans clic")
double.Activated:Fire()
flush()
if SELLS then
	local list = productPrompts(cy)
	check(#list == prompts0 + 1 and list[#list] == ID, `clic : fenêtre d'achat du produit {ID} ({tostring(list[#list])})`)
	check(#CLIENT_NOTIFIES == 0, "pas de « Soon »")
	double.Activated:Fire()
	flush()
	check(#productPrompts(cy) == prompts0 + 1, "2e clic pendant l'achat : pas de 2e fenêtre")
	claimButton.Activated:Fire()
	flush()
	check(#serverCalls("ClaimOffline") == claims0, "Claim pendant l'achat : rien envoyé")
	-- Achat fait : le reçu arrive, 2 × 1 000 versés, l'écran se ferme.
	MarketplaceStub.PromptProductPurchaseFinished:Fire(cy.UserId, ID, true)
	flush()
	claimButton.Activated:Fire()
	flush()
	check(#serverCalls("ClaimOffline") == claims0, "Claim entre l'achat et le reçu : rien envoyé")
	local c0 = cash(cy)
	local d = decision(receipt(cy, ID, "OX-C1"))
	advance(2)
	check(d == "PurchaseGranted" and cash(cy) - c0 == 2000, `reçu : 2 × 1 000 = 2 000 $ ({d}, {cash(cy) - c0})`)
	check(gui.Enabled == false, "écran fermé après le versement")
	advance(5)
	check(gui.Enabled == false, "pas rouvert (rien en attente)")
	-- Relecture profonde : reçu AVANT la fin de la fenêtre (ordre inverse) : versé, puis la fin de la fenêtre ne bloque pas
	-- le Claim suivant.
	setPending(cy, 250)
	advance(5)
	check(gui.Enabled == true, "rouvert avec 250 $ en attente")
	double.Activated:Fire()
	flush()
	check(#productPrompts(cy) == prompts0 + 2, "2e achat : nouvelle fenêtre")
	local c1 = cash(cy)
	local dInv = decision(receipt(cy, ID, "OX-C2"))
	advance(1)
	check(dInv == "PurchaseGranted" and cash(cy) - c1 == 500 and gui.Enabled == false, `reçu avant la fin de la fenêtre : 2 × 250 = 500 $, écran fermé ({dInv}, {cash(cy) - c1})`)
	MarketplaceStub.PromptProductPurchaseFinished:Fire(cy.UserId, ID, true)
	flush()
	setPending(cy, 120)
	advance(5)
	check(gui.Enabled == true, "rouvert avec 120 $ en attente")
	claimButton.Activated:Fire()
	flush()
	check(#serverCalls("ClaimOffline") == claims0 + 1, "fin de fenêtre après le reçu : Claim envoyé tout de suite")
	claims0 += 1
	advance(6)
	-- Fenêtre fermée sans achat : Claim de nouveau possible.
	setPending(cy, 400)
	advance(5)
	check(gui.Enabled == true, "rouvert avec 400 $ en attente")
	double.Activated:Fire()
	flush()
	check(#productPrompts(cy) == prompts0 + 3, "3e achat : nouvelle fenêtre")
	MarketplaceStub.PromptProductPurchaseFinished:Fire(cy.UserId, ID, false)
	flush()
	claimButton.Activated:Fire()
	flush()
	check(#serverCalls("ClaimOffline") == claims0 + 1, "fenêtre fermée sans achat : Claim envoyé")
	-- Sans gains en attente : clic sans fenêtre.
	advance(2)
	double.Activated:Fire()
	flush()
	check(#productPrompts(cy) == prompts0 + 3, "rien en attente : aucune fenêtre")
else
	check(#productPrompts(cy) == prompts0, "coupé : aucune fenêtre d'achat")
	check(#CLIENT_NOTIFIES >= 1 and CLIENT_NOTIFIES[#CLIENT_NOTIFIES].message == "Soon", `coupé : « Soon » ({tostring(CLIENT_NOTIFIES[#CLIENT_NOTIFIES] and CLIENT_NOTIFIES[#CLIENT_NOTIFIES].message)})`)
	claimButton.Activated:Fire()
	flush()
	check(#serverCalls("ClaimOffline") == claims0 + 1, "coupé : Claim envoyé comme avant")
end

---------------------------------------------------------------- 5. reçu pendant le chargement d'un retour
-- Relecture profonde : reçu en attente chez Roblox, joueur qui revient avec des gains (profil pas encore chargé au reçu) :
-- jamais versé sans les gains, jamais perdu ; avec le chargement fini, 2 × les gains du profil.
section("5 reçu au chargement")
if DELIVERS then
	local data = profileWithPending(1234)
	-- Profil noté dans la table de l'économie de ce serveur : pas de conversion des montants (1 234 $ restent 1 234 $).
	local key = sharedModule("Config/Economy").ProfileKey
	data.Economy = if key == 1 then nil elseif key == 2 then 2 else 2
	data.EconomyWeightV2 = if key == 2 then false elseif key == 1 then nil else true
	check(sharedModule("EconomyProfile").ProfileVersion(data) == key, `profil dans la table {key} du serveur`)
	LOAD_DELAY = 1
	local dee = join("Dee", data, 5103)
	local entry = receipt(dee, ID, "OX-LOAD")
	local d = decision(entry)
	LOAD_DELAY = 0
	advance(1)
	check(OS.GetPending(dee) == 0 or d ~= "PurchaseGranted", "jamais PurchaseGranted avec l'attente gardée")
	check(d == "PurchaseGranted" and cash(dee) == 2468, `reçu au chargement : 2 × 1 234 = 2 468 $ ({d}, {cash(dee)})`)
	check(OS.GetPending(dee) == 0, `attente vidée ({OS.GetPending(dee)})`)
end

summary(`banc offlinex2 (passe {PASS})`)
