--!nocheck
---------------------------------------------------------------- lotd1612 (chantier de fidélité du 16/12, lot D)
-- Attentes en littéraux : vitesses (Clément : SpinSpeed 18 °/s posé sur les Rays de la v26 ; boutique : −45° en 4 s), valeurs
-- de L-338 (10 à 14 copies, 26 à 40 px, vers le haut), positions des textes des maquettes F2R, Ids PROD de la caisse.
local ON = LOTD_ON
local GROUP = LOTD_GROUP
local UIF = CONTROLLERS:FindFirstChild("UI")
local function register(parent, name, key)
	if SOURCES[key] then
		moduleScript(parent, name, key)
		return true
	end
	return false
end
local HAS_FW = register(UIF, "FramewispFx", "client/Controllers/UI/FramewispFx.luau")
local HAS_SPEND = register(UIF, "SpendFx", "client/Controllers/UI/SpendFx.luau")
local HAS_PRESSED = register(UIF, "PressedState", "client/Controllers/UI/PressedState.luau")

section(`interrupteurs du lot ({LOTD_PASS})`)
check(LOTD_SWITCHES.RobuxShopRaysOwner == true, "RobuxShopRaysOwner présent dans Features")
check(LOTD_SWITCHES.FeedbackWaitScreen == true, "FeedbackWaitScreen présent dans Features")
check(LOTD_SWITCHES.SpendFxL338 == true, "SpendFxL338 présent dans Features")
check(LOTD_SWITCHES.F2RPressedStates == true, "F2RPressedStates présent dans Features")
check(HAS_SPEND and HAS_PRESSED, "Controllers/UI/SpendFx et PressedState présents")

-- UI_HUD.CashFly : gabarits de Clément (tools/clement/ui_achat_jaillit.luau).
local function addCashFly(hud)
	local fly = make("Frame", { Name = "CashFly" }, hud)
	make("ImageLabel", { Name = "SpendBit", Image = "rbxassetid://701", ImageTransparency = 0, ZIndex = 32, Visible = false, Size = UDim2.fromOffset(34, 34) }, fly)
	local robux = make("ImageLabel", { Name = "RobuxBit", Image = "rbxassetid://702", ImageTransparency = 0, ZIndex = 32, Visible = false, Size = UDim2.fromOffset(34, 34) }, fly)
	make("ImageLabel", { Name = "Edge", Image = "rbxassetid://702", ImageTransparency = 0, ZIndex = 31, Size = UDim2.fromScale(1.22, 1.22) }, robux)
end
-- Copies de la gerbe posées dans `gui` (calques SpendFxLayer).
local function bitsIn(gui)
	local out = {}
	for _, layer in gui:GetChildren() do
		if layer.Name == "SpendFxLayer" then
			for _, bit in layer:GetChildren() do
				table.insert(out, bit)
			end
		end
	end
	return out
end
local function layersIn(gui)
	local n = 0
	for _, layer in gui:GetChildren() do
		if layer.Name == "SpendFxLayer" then
			n += 1
		end
	end
	return n
end
-- Une gerbe juste partie (avant toute image) : nombre, gabarit, taille et départ du milieu du bouton (cx, cy).
local function checkBurst(gui, image, edge, cx, cy, what)
	local bits = bitsIn(gui)
	check(#bits >= 10 and #bits <= 14, `{what} : 10 à 14 copies ({#bits})`)
	local okImage, okSize, okStart, okEdge = true, true, true, true
	for _, bit in bits do
		okImage = okImage and bit.Image == image and bit.Visible == true
		local s = bit.Size.X.Offset
		okSize = okSize and s >= 26 and s <= 40 and bit.Size.Y.Offset == s
		okStart = okStart and math.abs(bit.Position.X.Offset - cx) < 1e-6 and math.abs(bit.Position.Y.Offset - cy) < 1e-6
		if edge then
			okEdge = okEdge and bit:FindFirstChild("Edge") ~= nil
		end
	end
	check(#bits > 0 and okImage, `{what} : copies du gabarit {image}, visibles`)
	check(#bits > 0 and okSize, `{what} : 26 à 40 px`)
	check(#bits > 0 and okStart, `{what} : départ au milieu du bouton ({cx}, {cy})`)
	if edge then
		check(#bits > 0 and okEdge, `{what} : bord Edge de RobuxBit gardé`)
	end
	return bits
end
-- Après une image (1/30 s) : toutes montent (vitesse ≥ 300 px/s entre −160° et −20° : au moins 102,6 px/s vers le haut,
-- gravité 1 400 px/s² : y ≤ cy − 3,42 + 0,78).
local function checkRise(bits, cy, what)
	advance(1 / 30)
	local up = #bits > 0
	for _, bit in bits do
		up = up and bit.Position.Y.Offset <= cy - 3.42 + 0.78 + 1e-6
	end
	check(up, `{what} : toutes partent vers le haut`)
end

if GROUP == "shop" then
	---------------------------------------------------------------- F-040 rayons, F-063 gerbe Robux
	local HUD = buildHud(PLAYER_GUI)
	addCashFly(HUD)
	local V2 = buildRobuxShopV2(PLAYER_GUI)
	V2.AbsolutePosition = Vector2.new(0, 0)
	local figma = make("ImageLabel", { Name = "Rays", Rotation = 0, Image = "rbxassetid://9" }, v2El(V2, "Crate")) -- Featured est caché sans pack de départ
	figma:SetAttribute("FigmaSpin", true)
	figma:SetAttribute("SpinSpeed", 18)
	local plain = make("ImageLabel", { Name = "Rays", Rotation = 0, Image = "rbxassetid://9" }, v2El(V2, "GamepassesSection.Header"))
	MARKET.info[3744400517] = { PriceInRobux = 99 }
	MARKET.info[3744400534] = { PriceInRobux = 249 }
	P1:SetAttribute("PaidRandomItems", "allowed")
	startClient()
	local FW = if HAS_FW then requireModule(UIF:FindFirstChild("FramewispFx"), "client") else nil
	if FW then
		FW.Wire(figma)
	end
	local changes = 0
	local perFrame = {}
	figma:GetPropertyChangedSignal("Rotation"):Connect(function()
		changes += 1
	end)
	BEFORE_FRAME = function()
		changes = 0
	end
	ON_FRAME = function()
		if FW then
			FW.Step(now(), false) -- boucle d'UiAttrFx, après la Heartbeat de la boutique
		end
		table.insert(perFrame, changes)
	end

	section(`F-040 rayons de la boutique ({LOTD_PASS})`)
	click(hudButton(HUD, "RobuxShopButton"))
	flush()
	advance(1.2)
	layoutV2(V2)
	check(V2.Enabled == true, "boutique ouverte")
	check(#MARKET.prompts == 0, `aucune fenêtre d'achat sans clic ({#MARKET.prompts})`)
	table.clear(perFrame)
	local f0, p0 = figma.Rotation, plain.Rotation
	advance(1.0)
	local most, least = 0, math.huge
	for _, n in perFrame do
		most = math.max(most, n)
		least = math.min(least, n)
	end
	local df, dp = figma.Rotation - f0, plain.Rotation - p0
	if ON then
		check(#perFrame >= 25 and most == 1 and least == 1, `Rays FigmaSpin : une seule écriture de Rotation par image (min {least}, max {most}, {#perFrame} images)`)
		check(math.abs(df - 18) <= 1, `Rays FigmaSpin : +18° en 1 s, vitesse de Clément ({df})`)
	else
		check(#perFrame >= 25 and most == 2, `coupé : deux écritures par image, comme avant (max {most})`)
	end
	check(math.abs(dp + 11.25) <= 0.6, `Rays sans FigmaSpin : tourné par la boutique, −11,25° en 1 s ({dp})`)
	BEFORE_FRAME = nil
	ON_FRAME = nil
	click(v2El(V2, "CloseButton"))
	flush()
	advance(1.2)
	check(plain.Rotation == 0, `boutique fermée : Rays sans FigmaSpin remis à la valeur de Clément ({plain.Rotation})`)

	section(`F-063 gerbe Robux de la boutique ({LOTD_PASS})`)
	click(hudButton(HUD, "RobuxShopButton"))
	flush()
	advance(1.2)
	layoutV2(V2)
	local b2 = v2El(V2, "Crate.BuyRow.BuyButton2")
	b2.AbsolutePosition = Vector2.new(100, 200)
	b2.AbsoluteSize = Vector2.new(80, 40)
	local before = #MARKET.prompts
	-- Achat sans clic (fenêtre ouverte ailleurs) : rien.
	MarketplaceStub.PromptProductPurchaseFinished:Fire(101, 3744400534, true)
	flush()
	check(#bitsIn(V2) == 0, `achat fini sans clic ici : aucune gerbe ({#bitsIn(V2)})`)
	click(b2)
	advance(0.2)
	check(#MARKET.prompts == before + 1 and MARKET.prompts[#MARKET.prompts].id == 3744400534, `clic sur le lot ×3 : une fenêtre (Product 3744400534)`)
	check(#bitsIn(V2) == 0, `au clic : aucune gerbe ({#bitsIn(V2)})`)
	-- Fenêtre fermée sans achat : rien, et le bouton est oublié.
	MarketplaceStub.PromptProductPurchaseFinished:Fire(101, 3744400534, false)
	flush()
	check(#bitsIn(V2) == 0, `fenêtre fermée sans achat : aucune gerbe ({#bitsIn(V2)})`)
	MarketplaceStub.PromptProductPurchaseFinished:Fire(101, 3744400534, true)
	flush()
	check(#bitsIn(V2) == 0, `achat fini après un refus, sans nouveau clic : aucune gerbe ({#bitsIn(V2)})`)
	-- Clic, puis achat fait : gerbe RobuxBit depuis le bouton.
	click(b2)
	advance(0.2)
	MarketplaceStub.PromptProductPurchaseFinished:Fire(101, 3744400534, true)
	if ON then
		local bits = checkBurst(V2, "rbxassetid://702", true, 140, 220, "achat Robux fait")
		checkRise(bits, 220, "achat Robux fait")
		advance(1.0)
		check(layersIn(V2) == 0, `gerbe finie en moins d'une seconde : calque détruit ({layersIn(V2)})`)
	else
		check(#bitsIn(V2) == 0, `coupé : aucune gerbe, comme avant ({#bitsIn(V2)})`)
	end
	-- Autre joueur : rien.
	click(b2)
	advance(0.2)
	MarketplaceStub.PromptProductPurchaseFinished:Fire(202, 3744400534, true)
	flush()
	check(#bitsIn(V2) == 0, `achat d'un autre joueur : aucune gerbe ({#bitsIn(V2)})`)
	check(#MARKET.prompts == before + 3, `fenêtres d'achat = clics (3 : {#MARKET.prompts - before})`)
	summary(`lotd1612 {LOTD_PASS}`)
elseif GROUP == "cash" then
	---------------------------------------------------------------- F-063 gerbe d'argent (boutique d'armes)
	local HUD = buildHud(PLAYER_GUI)
	addCashFly(HUD)
	local shopGui = buildWeaponShop(PLAYER_GUI)
	shopGui.AbsolutePosition = Vector2.new(0, 36)
	moveTo(WEAPON_PIVOT + Vector3.new(0, 0, 4))
	local anchor = make("Part", { Name = "Anchor", Anchored = true, CFrame = CFrame.new(WEAPON_PIVOT), Size = Vector3.new(2, 2, 2) }, Workspace)
	startClient()
	local Weapon = clientModule("WeaponShopController")
	Weapon.Open(anchor)
	flush()
	advance(0.5)
	check(shopGui.Enabled == true, "boutique d'armes ouverte")
	local function rowBuy(id)
		for _, child in shopGui:GetDescendants() do
			if string.match(child.Name, `^Tool_%d+_{id}$`) then
				return child:FindFirstChild("BuyButton", true)
			end
		end
		return nil
	end
	local plunger, pan = rowBuy("Plunger"), rowBuy("FryingPan")
	check(plunger ~= nil and pan ~= nil, "lignes Plunger et FryingPan clonées")

	section(`F-063 achat confirmé ({LOTD_PASS})`)
	plunger.AbsolutePosition = Vector2.new(300, 436)
	plunger.AbsoluteSize = Vector2.new(100, 50)
	click(plunger)
	advance(0.1)
	local sent = 0
	for _, e in NET_FIRES do
		if e.name == "BuyItem" and e.args[1] == "Plunger" then
			sent += 1
		end
	end
	check(sent == 1, `BuyItem(Plunger) envoyé une fois ({sent})`)
	check(#bitsIn(shopGui) == 0, "au clic : aucune gerbe")
	P1:SetAttribute("OwnedTools", "Fists,Plunger")
	if ON then
		local bits = checkBurst(shopGui, "rbxassetid://701", false, 350, 425, "arme achetée")
		checkRise(bits, 425, "arme achetée")
		advance(1.0)
		check(layersIn(shopGui) == 0, `gerbe finie : calque détruit ({layersIn(shopGui)})`)
	else
		check(#bitsIn(shopGui) == 0, `coupé : aucune gerbe, comme avant ({#bitsIn(shopGui)})`)
	end

	section(`F-063 refus et confirmation tardive ({LOTD_PASS})`)
	pan.AbsolutePosition = Vector2.new(300, 536)
	pan.AbsoluteSize = Vector2.new(100, 50)
	click(pan)
	advance(6)
	check(#bitsIn(shopGui) == 0, "refusé (rien d'acheté en 6 s) : aucune gerbe")
	P1:SetAttribute("OwnedTools", "Fists,Plunger,FryingPan")
	flush()
	check(#bitsIn(shopGui) == 0, `arme arrivée après 6 s : aucune gerbe ({#bitsIn(shopGui)})`)

	section(`SpendFx seul ({LOTD_PASS})`)
	local SpendFx = if HAS_SPEND then requireModule(UIF:FindFirstChild("SpendFx"), "client") else nil
	check(SpendFx ~= nil and SpendFx.Confirm("Tool:Inconnu") == false, "Confirm sans clic retenu : rien")
	check(SpendFx ~= nil and SpendFx.On() == ON, `SpendFx.On() = {tostring(ON)}`)
	if SpendFx then
		SpendFx.Ask("Tool:Test", plunger)
		check(SpendFx.GetState().Asked == (if ON then 1 else 0), `Ask {if ON then "retient" else "ne retient rien"} ({SpendFx.GetState().Asked})`)
		SpendFx.Forget("Tool:Test")
		check(SpendFx.GetState().Asked == 0, "Forget : plus rien de retenu")
	end
	-- Sans gabarit (HUD sans CashFly) : rien, même allumé.
	HUD:FindFirstChild("CashFly"):Destroy()
	if SpendFx then
		check(SpendFx.Burst(plunger) == false, "sans gabarit SpendBit : aucune gerbe")
	end
	summary(`lotd1612 {LOTD_PASS}`)
else
	---------------------------------------------------------------- F-047 écran Feedback, F-042 Relief / Pressed
	register(CONTROLLERS, "FeedbackController", "client/Controllers/FeedbackController.luau")
	buildHud(PLAYER_GUI)
	startClient()
	local Feedback = clientModule("FeedbackController")
	local function screens()
		local out = {}
		for _, child in PLAYER_GUI:GetChildren() do
			if child.Name == "UI_Feedback" then
				table.insert(out, child)
			end
		end
		return out
	end
	section(`F-047 écran de Clément arrivé après le Start ({LOTD_PASS})`)
	local first = screens()
	check(#first == 1 and first[1].DisplayOrder == 50, `au Start : le repli gris (DisplayOrder 50) ({#first})`)
	local fallback = first[1]
	-- Écran de Clément (f2r_ui_feedback_pret.luau) : boutons BUG (posé enfoncé) et IDEA (posé en relief).
	local mine = make("ScreenGui", { Name = "UI_Feedback", Enabled = false, DisplayOrder = 0 })
	local window = make("Frame", { Name = "Window" }, mine)
	make("TextBox", { Name = "MessageBox", Text = "" }, window)
	make("TextButton", { Name = "SendButton", Text = "" }, window)
	make("TextButton", { Name = "CloseButton", Text = "" }, window)
	make("TextLabel", { Name = "CharCount", Text = "0/300" }, window)
	make("TextLabel", { Name = "Status", Text = "" }, window)
	local function kindButton(name, pressed, labelY)
		local button = make("TextButton", { Name = name, Text = "" }, window)
		make("Frame", { Name = "Relief", Visible = not pressed }, button)
		make("Frame", { Name = "Pressed", Visible = pressed }, button)
		local label = make("TextLabel", { Name = "Label", Text = name, Position = UDim2.new(0.38, 0, labelY, 0) }, button)
		return button, label
	end
	local bug, bugLabel = kindButton("BugButton", true, 0.362386)
	local idea, ideaLabel = kindButton("IdeaButton", false, 0.25125)
	mine.Parent = PLAYER_GUI
	flush()
	local after = screens()
	if ON then
		check(#after == 1 and after[1] == mine, `repli détruit, l'écran de Clément seul ({#after})`)
	else
		check(#after == 2 and fallback.Parent == PLAYER_GUI, `coupé : repli gardé, comme avant ({#after})`)
	end
	Feedback.Open()
	flush()
	check(mine.Enabled == ON, `Open : écran de Clément {if ON then "ouvert" else "intouché"} ({tostring(mine.Enabled)})`)
	if not ON then
		check(fallback.Enabled == true, "coupé : Open ouvre le repli, comme avant")
	end

	section(`F-042 BUG / IDEA ({LOTD_PASS})`)
	click(idea)
	flush()
	if ON then
		check(idea.Pressed.Visible == true and idea.Relief.Visible == false, "IDEA choisi : Pressed montré, Relief caché")
		check(bug.Pressed.Visible == false and bug.Relief.Visible == true, "BUG : Relief montré, Pressed caché")
		check(math.abs(ideaLabel.Position.Y.Scale - 0.362386) < 1e-6, `texte d'IDEA à sa place enfoncée ({ideaLabel.Position.Y.Scale})`)
		check(math.abs(bugLabel.Position.Y.Scale - 0.25125) < 1e-6, `texte de BUG à sa place en relief ({bugLabel.Position.Y.Scale})`)
		check(math.abs(ideaLabel.Position.X.Scale - 0.38) < 1e-6, "X du texte inchangé")
		check(idea:FindFirstChild("SelectRing") == nil and bug:FindFirstChild("SelectRing") == nil, "aucun anneau SelectRing")
		click(bug)
		flush()
		check(bug.Pressed.Visible == true and idea.Pressed.Visible == false, "BUG choisi : enfoncé, IDEA en relief")
		check(math.abs(bugLabel.Position.Y.Scale - 0.362386) < 1e-6 and math.abs(ideaLabel.Position.Y.Scale - 0.25125) < 1e-6, "textes revenus à leurs places de la maquette")
	else
		check(idea.Pressed.Visible == false and bug.Pressed.Visible == true, "coupé : Relief et Pressed figés")
	end

	section(`F-042 PressedState seul ({LOTD_PASS})`)
	local PressedState = if HAS_PRESSED then requireModule(UIF:FindFirstChild("PressedState"), "client") else nil
	check(PressedState ~= nil, "module PressedState chargé")
	if PressedState then
		-- UI_Upgrades (f2r_ui_ameliorations_pret.luau) : DEFENSE posé enfoncé (texte 0,340291), ATTACK et MONEY en relief (0,215329).
		local tabs = make("Frame", { Name = "Tabs" }, nil)
		local function tab(name, pressed, y)
			local button = make("TextButton", { Name = name, Text = "" }, tabs)
			make("Frame", { Name = "Relief", Visible = not pressed }, button)
			make("Frame", { Name = "Pressed", Visible = pressed }, button)
			make("Frame", { Name = "Selected", Visible = false }, button)
			make("TextLabel", { Name = "Label", Text = name, Position = UDim2.new(0.0611, 0, y, 0) }, button)
			return button
		end
		local defense, attack, money = tab("DefenseTab", true, 0.340291), tab("AttackTab", false, 0.215329), tab("MoneyTab", false, 0.215329)
		local group = PressedState.Group({ defense, attack, money }, "Label")
		PressedState.Set(group, attack)
		if ON then
			check(attack.Pressed.Visible and not attack.Relief.Visible, "ATTACK choisi : enfoncé")
			check(not defense.Pressed.Visible and defense.Relief.Visible and not money.Pressed.Visible and money.Relief.Visible, "DEFENSE et MONEY en relief")
			check(math.abs(attack.Label.Position.Y.Scale - 0.340291) < 1e-6, `texte d'ATTACK plus bas, comme DEFENSE posé enfoncé ({attack.Label.Position.Y.Scale})`)
			check(math.abs(defense.Label.Position.Y.Scale - 0.215329) < 1e-6, `texte de DEFENSE remonté ({defense.Label.Position.Y.Scale})`)
			check(defense.Selected.Visible == false, "Selected jamais touché par l'aide")
		else
			check(defense.Pressed.Visible and not attack.Pressed.Visible and math.abs(attack.Label.Position.Y.Scale - 0.215329) < 1e-6, "coupé : rien d'écrit")
		end
		-- Onglets clonés d'un Template tous en relief (UI_ChanceDetails) : pas d'écart lisible, le texte ne bouge pas.
		local box = make("Frame", { Name = "BoxTabs" }, nil)
		local function clone(name)
			local button = make("TextButton", { Name = name, Text = "" }, box)
			make("Frame", { Name = "Relief", Visible = true }, button)
			make("Frame", { Name = "Pressed", Visible = false }, button)
			make("TextLabel", { Name = "BoxName", Text = name, Position = UDim2.new(0.04, 0, 0.272727, 0) }, button)
			make("TextLabel", { Name = "F2R_Shadow_BoxName", Text = name, Position = UDim2.new(0.04, 0, 0.325886, 0) }, button)
			return button
		end
		local rare, epic = clone("Box_Rare"), clone("Box_Epic")
		PressedState.Set(PressedState.Group({ rare, epic }, "BoxName"), epic)
		check(epic.Pressed.Visible == ON and rare.Pressed.Visible == false, `onglet de caisse choisi {if ON then "enfoncé" else "intouché"}`)
		check(math.abs(epic.BoxName.Position.Y.Scale - 0.272727) < 1e-6 and math.abs(epic.F2R_Shadow_BoxName.Position.Y.Scale - 0.325886) < 1e-6, "sans écart dans la maquette : textes immobiles")
		-- Bouton Relief + Selected (KindRow de l'admin) : jamais touché.
		local kind = make("TextButton", { Name = "ItemKindButton", Text = "" }, nil)
		local relief = make("Frame", { Name = "Relief", Visible = true }, kind)
		make("Frame", { Name = "Selected", Visible = true }, kind)
		check(PressedState.Has(kind) == false and PressedState.Has(attack) == true, "Has : Relief ET Pressed exigés")
		PressedState.Set(PressedState.Group({ kind }, "Label"), nil)
		check(relief.Visible == true, "Relief + Selected : intouché")
	end
	summary(`lotd1612 {LOTD_PASS}`)
end
