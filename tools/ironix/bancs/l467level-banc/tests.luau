--!nocheck
-- Banc l467level (L-467 partie 1, voir run.sh) : « +1 LEVEL » du tapis en Robux. Vrais MonetizationService, ShopService,
-- DataService et UpgradeController sur le faux Roblox d'a53. Attentes en littéraux (19 / 39 / 79 / 149 / 299 R$, achats
-- couverts 6 / 11 / 15 / 19 / 24, Ids de banc 9701 à 9705, niveau max 24), jamais recalculées depuis Config.
-- Chaque section dit quelle régression elle attrape (revue pr-test-analyzer).
local PASS = L467_PASS
local SWITCH = PASS ~= "off"
local HAS_ID = PASS ~= "noid"
local SELLS = SWITCH and HAS_ID -- bouton montré et fenêtre ouverte
local IDS = { 9701, 9702, 9703, 9704, 9705 }
-- Palier attendu pour chaque niveau ENREGISTRÉ du tapis (0 à 23), écrit à la main : achats 1-6, 7-11, 12-15, 16-19, 20-24.
local EXPECTED_TIER = { [0] = 1, 1, 1, 1, 1, 1, 2, 2, 2, 2, 2, 3, 3, 3, 3, 4, 4, 4, 4, 5, 5, 5, 5, 5 }
local MAX_LEVEL = 24

moduleScript(CONTROLLERS, "UpgradeController", "client/Controllers/UpgradeController.luau")
-- Faux UserInputService d'a46 complété : UpgradeController écoute aussi InputChanged (main au survol) et MouseIcon.
UserInputServiceStub.InputChanged = UserInputServiceStub.InputChanged or newSignal()
UserInputServiceStub.MouseIcon = UserInputServiceStub.MouseIcon or ""
-- Panneau UpgradeSign de Clément (place DEV, inventaire L-467 : RobuxButton avec Shadow, Icon et Price « 25 »).
do
	local uiFolder = ASSETS:FindFirstChild("UI") or folder(ASSETS, "UI")
	local sign = make("Model", { Name = "UpgradeSign" }, nil)
	local board = make("Part", { Name = "Board", Anchored = true, Size = Vector3.new(6, 4, 0.4), CFrame = CFrame.new(0, 2, 0) }, sign)
	sign.PrimaryPart = board
	local gui = make("SurfaceGui", { Name = "SignGui" }, board)
	make("TextLabel", { Name = "Title", Text = "" }, gui)
	make("TextLabel", { Name = "Level", Text = "" }, gui)
	local buy = make("TextButton", { Name = "BuyButton", Text = "" }, gui)
	make("TextLabel", { Name = "Price", Text = "$60K" }, buy)
	local robux = make("TextButton", { Name = "RobuxButton", Text = "", Visible = true }, gui)
	make("Frame", { Name = "Shadow" }, robux)
	make("ImageLabel", { Name = "Icon" }, robux)
	make("TextLabel", { Name = "Price", Text = "25" }, robux)
	sign.Parent = uiFolder
end

advance(1000)
startServer()
local MS = serverModule("MonetizationService")
local SS = serverModule("ShopService")
local DS = serverModule("DataService")
local Mon = sharedModule("Config/Monetization")
local Upgrades = sharedModule("Config/Upgrades")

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
local function setLevel(player, level)
	DS.Get(player).Upgrades.Treadmill = level
	SS.RefreshPlayer(player)
	flush()
end
local function levelOf(player)
	return DS.Get(player).Upgrades.Treadmill
end
-- Demande du client (bouton) : au plus 1 par seconde (Net), on attend donc 1,1 s avant chaque envoi.
local function ask(player, ...)
	advance(1.1)
	fireAs(player, "PromptLevelSkip", ...)
	flush()
end

---------------------------------------------------------------- 0. réglages
-- Régressions attrapées : prix ou découpe changés sans décision ; Id mal choisi (DEV au lieu de PROD) ; interrupteur pas suivi.
section(`0 réglages (passe {PASS})`)
do
	local tiers = Mon.LevelSkip.Tiers
	check(#tiers == 5, `5 paliers ({#tiers})`)
	local prices, upTo = { 19, 39, 79, 149, 299 }, { 6, 11, 15, 19, 24 }
	for i = 1, 5 do
		local t = tiers[i]
		check(t ~= nil and t.Price == prices[i] and t.UpTo == upTo[i], `palier {i} : {prices[i]} R$ jusqu'à l'achat {upTo[i]}`)
		check(t ~= nil and t.Id == (if HAS_ID then IDS[i] else 0), `palier {i} : Id {t and t.Id}`)
	end
	check(Mon.LevelSkipOn() == SWITCH, `LevelSkipOn() = {tostring(SWITCH)}`)
	check(Upgrades.ById.Treadmill.MaxLevel == MAX_LEVEL, `tapis : niveau max {MAX_LEVEL} dans ce banc ({Upgrades.ById.Treadmill.MaxLevel})`)
	local wrong = {}
	for level = 0, 23 do
		local index = Mon.LevelSkipTierFor(level)
		if index ~= EXPECTED_TIER[level] then
			table.insert(wrong, `{level}→{tostring(index)}`)
		end
	end
	check(#wrong == 0, `palier de chaque niveau 0 à 23 ({table.concat(wrong, ", ")})`)
	check(Mon.LevelSkipTierFor(40) == 5 and Mon.LevelSkipTierFor(-1) == nil and Mon.LevelSkipTierFor(0 / 0) == nil, "au-delà : dernier palier ; illisible : nil")
end

---------------------------------------------------------------- 1. aucune fenêtre sans clic
-- Régressions attrapées : fenêtre d'achat ouverte seule (arrivée, chargement, temps qui passe, changement de niveau).
section("1 aucune fenêtre sans clic")
local ann = join("Ann", newProfile8(), 4671)
advance(30)
setLevel(ann, 3)
advance(5)
check(#productPrompts(ann) == 0, `aucune fenêtre d'achat ouverte seule ({#productPrompts(ann)})`)

---------------------------------------------------------------- 2. le serveur choisit le palier
-- Régressions attrapées : palier pris au client ; mauvais palier pour un niveau ; fenêtre au niveau max, pendant le tuto,
-- interrupteur coupé ou produit pas créé ; client qui envoie un faux palier (argument) écouté.
section("2 palier choisi par le serveur")
for _, case in { { 0, 1 }, { 5, 1 }, { 6, 2 }, { 10, 2 }, { 11, 3 }, { 14, 3 }, { 15, 4 }, { 18, 4 }, { 19, 5 }, { 23, 5 } } do
	local level, tier = case[1], case[2]
	setLevel(ann, level)
	local before = #productPrompts(ann)
	ask(ann)
	local list = productPrompts(ann)
	if SELLS then
		check(#list == before + 1 and list[#list] == IDS[tier], `niveau {level} : palier {tier} (produit {IDS[tier]}) proposé ({tostring(list[#list])})`)
	else
		check(#list == before, `niveau {level} : coupé ou sans produit, aucune fenêtre`)
	end
end
do
	setLevel(ann, MAX_LEVEL)
	local before = #productPrompts(ann)
	ask(ann)
	check(#productPrompts(ann) == before, "niveau max : aucune fenêtre")
	setLevel(ann, 2)
	before = #productPrompts(ann)
	ask(ann, 5) -- faux palier envoyé par un client tricheur
	ask(ann, "LevelSkip5")
	check(#productPrompts(ann) == before, "client qui envoie un palier (argument) : refusé par Net, aucune fenêtre")
	ann:SetAttribute("TutorialStep", 4)
	ask(ann)
	check(#productPrompts(ann) == before, "pendant le tuto (TutorialNoPaidOffers) : aucune fenêtre")
	ann:SetAttribute("TutorialStep", 0)
	-- deux clics dans la même seconde : une fenêtre (débit du remote)
	advance(1.1)
	fireAs(ann, "PromptLevelSkip")
	fireAs(ann, "PromptLevelSkip")
	flush()
	check(#productPrompts(ann) == before + (if SELLS then 1 else 0), `deux demandes en rafale : {if SELLS then "une" else "aucune"} fenêtre ({#productPrompts(ann) - before})`)
end

---------------------------------------------------------------- 3. reçu : +1 niveau, idempotent, sauvegardé
-- Régressions attrapées : niveau pas monté ou monté de 2 ; même reçu rappelé qui redonne ; PurchaseGranted avant la
-- sauvegarde ; argent du jeu débité ; attribut TreadmillLevel pas republié ; règle dupliquée (pas la suite de l'achat en $).
section("3 reçu")
setLevel(ann, 4)
local cashBefore = DS.Get(ann).Cash
local d1 = decision(receipt(ann, IDS[1], "LS-1"))
if HAS_ID then
	check(d1 == "PurchaseGranted", `reçu palier 1 : PurchaseGranted ({d1})`)
	check(levelOf(ann) == 5, `tapis 4 → 5 ({levelOf(ann)})`)
	check(ann:GetAttribute("TreadmillLevel") == 5, `attribut TreadmillLevel = 5 ({tostring(ann:GetAttribute("TreadmillLevel"))})`)
	check(DS.Get(ann).Cash == cashBefore, "aucun argent du jeu débité")
	check(savedWith("LS-1") ~= nil, "PurchaseId LS-1 sauvegardé")
	check(#notifies(ann, "Treadmill upgraded to level 6!") >= 1, "message de l'achat en $ (même suite : niveau affiché 6)")
	local d1b = decision(receipt(ann, IDS[1], "LS-1"))
	check(d1b == "PurchaseGranted" and levelOf(ann) == 5, `même reçu rappelé : rien de plus ({d1b}, niveau {levelOf(ann)})`)
else
	check(d1 == "NotProcessedYet" and levelOf(ann) == 4, `produit pas créé : reçu inconnu, NotProcessedYet ({d1})`)
end
check(#productPrompts(ann) == (if SELLS then 10 + 1 else 0), "les reçus n'ouvrent aucune fenêtre")

---------------------------------------------------------------- 4. niveau max : reçu laissé à Roblox
-- Régressions attrapées : Robux gardés sans rien donner au niveau max ; niveau au-delà du max.
section("4 niveau max")
if HAS_ID then
	setLevel(ann, MAX_LEVEL)
	local d = decision(receipt(ann, IDS[5], "LS-MAX"))
	check(d == "NotProcessedYet", `niveau max : NotProcessedYet ({d})`)
	check(levelOf(ann) == MAX_LEVEL, `niveau inchangé ({levelOf(ann)})`)
	check(savedWith("LS-MAX") == nil and DS.Get(ann).Purchases["LS-MAX"] == nil, "rien noté (Roblox rappellera le reçu)")
	check(DS.Get(ann).PendingGrants == nil or DS.Get(ann).PendingGrants["LS-MAX"] == nil, "pas de don à refaire")
	-- Après une renaissance (tapis remis à 0), le même reçu rappelé est livré.
	setLevel(ann, 0)
	local d2 = decision(receipt(ann, IDS[5], "LS-MAX"))
	check(d2 == "PurchaseGranted" and levelOf(ann) == 1, `rappel après une renaissance : livré ({d2}, niveau {levelOf(ann)})`)
end

---------------------------------------------------------------- 5. palier trop bas
-- Régressions attrapées : un palier bon marché acheté hors du jeu (fenêtre ouverte par le client) qui monte un tapis
-- haut ; à l'inverse, un achat honnête perdu parce que le tapis a monté (en $) pendant la fenêtre.
section("5 palier trop bas")
if HAS_ID then
	local bob = join("Bob", newProfile8(), 4672)
	advance(2)
	setLevel(bob, 20) -- palier 5
	local d = decision(receipt(bob, IDS[1], "LS-CHEAP"))
	check(d == "NotProcessedYet" and levelOf(bob) == 20, `palier 1 au niveau 20 sans fenêtre du serveur : refusé ({d}, niveau {levelOf(bob)})`)
	check(DS.Get(bob).Purchases["LS-CHEAP"] == nil, "rien noté")
	local dHigh = decision(receipt(bob, IDS[5], "LS-OK5"))
	check(dHigh == "PurchaseGranted" and levelOf(bob) == 21, `palier 5 au niveau 20 : livré ({dHigh}, niveau {levelOf(bob)})`)
	if SWITCH then
		-- Fenêtre du palier 1 ouverte par le serveur au niveau 5, tapis monté à 7 en $ avant le reçu : livré.
		setLevel(bob, 5)
		ask(bob)
		setLevel(bob, 7)
		local dRace = decision(receipt(bob, IDS[1], "LS-RACE"))
		check(dRace == "PurchaseGranted" and levelOf(bob) == 8, `palier proposé par le serveur, tapis monté entre-temps : livré ({dRace}, niveau {levelOf(bob)})`)
		local dAgain = decision(receipt(bob, IDS[1], "LS-RACE2"))
		check(dAgain == "NotProcessedYet" and levelOf(bob) == 8, `la fenêtre ne sert qu'une fois ({dAgain})`)
	end
end

---------------------------------------------------------------- 6. client : bouton du panneau
-- Régressions attrapées : bouton montré coupé, sans produit, au niveau max ou pendant le tuto ; prix faux ; clic qui envoie
-- autre chose que l'intention (argument) ; envoi sans clic ; bouton sur le panneau des présentoirs.
section("6 client")
local cy = join("Cy", newProfile8(), 4673)
advance(2)
setLevel(cy, 6)
startClient(cy)
advance(2)
local function signGui(title)
	for _, g in cy:FindFirstChild("PlayerGui"):GetChildren() do
		if g.Name == "SignGui" then
			local t = g:FindFirstChild("Title", true)
			if t and t.Text == title then
				return g
			end
		end
	end
	return nil
end
local tread = signGui("Treadmill")
local stands = signGui(Upgrades.ById.DisplaySlots.DisplayName)
check(tread ~= nil, "panneau du tapis posé chez le propriétaire")
if tread then
	local robux = tread:FindFirstChild("RobuxButton", true)
	local price = robux and robux:FindFirstChild("Price", true)
	check(robux ~= nil and robux.Visible == SELLS, `RobuxButton du tapis : {if SELLS then "montré" else "caché"} ({tostring(robux and robux.Visible)})`)
	if SELLS then
		check(price ~= nil and price.Text == "39", `prix du palier 2 au niveau 6 : 39 ({tostring(price and price.Text)})`)
	end
	local calls0 = #serverCalls("PromptLevelSkip")
	advance(5)
	check(#serverCalls("PromptLevelSkip") == calls0, "aucun envoi sans clic")
	local prompts0 = #productPrompts(cy)
	robux.Activated:Fire()
	flush()
	local calls = serverCalls("PromptLevelSkip")
	if SELLS then
		check(#calls == calls0 + 1 and calls[#calls].args.n == 0, `clic : PromptLevelSkip sans argument ({#calls - calls0}, {calls[#calls] and calls[#calls].args.n})`)
		local list = productPrompts(cy)
		check(#list == prompts0 + 1 and list[#list] == IDS[2], `fenêtre du palier 2 ouverte par le serveur ({tostring(list[#list])})`)
		robux.Activated:Fire()
		flush()
		check(#serverCalls("PromptLevelSkip") == calls0 + 1, "double clic : un seul envoi")
		-- Tuto : caché, clic sans effet.
		advance(2)
		cy:SetAttribute("TutorialStep", 3)
		advance(0.5)
		check(robux.Visible == false, "pendant le tuto : caché")
		robux.Activated:Fire()
		flush()
		check(#serverCalls("PromptLevelSkip") == calls0 + 1, "pendant le tuto : clic sans envoi")
		cy:SetAttribute("TutorialStep", 0)
		advance(0.5)
		check(robux.Visible == true, "fin du tuto : remontré")
		-- Niveau suivant : le prix suit (palier 3 à partir du niveau 11).
		setLevel(cy, 11)
		advance(0.5)
		tread = signGui("Treadmill")
		local r2 = tread and tread:FindFirstChild("RobuxButton", true)
		local p2 = r2 and r2:FindFirstChild("Price", true)
		check(p2 ~= nil and p2.Text == "79", `niveau 11 : 79 ({tostring(p2 and p2.Text)})`)
		setLevel(cy, MAX_LEVEL)
		advance(0.5)
		tread = signGui("Treadmill")
		local r3 = tread and tread:FindFirstChild("RobuxButton", true)
		check(r3 ~= nil and r3.Visible == false, "niveau max : caché")
	else
		check(#serverCalls("PromptLevelSkip") == calls0, "caché : clic sans envoi")
		check(#productPrompts(cy) == prompts0, "aucune fenêtre")
	end
end
if stands then
	local r = stands:FindFirstChild("RobuxButton", true)
	check(r ~= nil and r.Visible == false, "panneau des présentoirs : RobuxButton caché")
else
	check(false, "panneau des présentoirs posé")
end

summary(`banc l467level (passe {PASS})`)
