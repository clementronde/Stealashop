---------------------------------------------------------------- banc centreui (L-1025, Clément 23/12)
-- « Tout ce qui grossit part du centre, jamais d'un coin. » À chaque image d'une animation de taille, le milieu de l'élément
-- (calculé par rect, pre.luau) doit être celui de sa place de repos ; à la fin, AnchorPoint et Position de Clément. Places,
-- tailles et contraintes : relevées dans la place DEV le 23/12.
local A = Vector2.new
for _, name in { "Appear", "HudMask", "RarityFx" } do
	moduleScript(UI_FOLDER, name, `client/Controllers/UI/{name}.luau`)
end
local escapeFolder = folder(CONTROLLERS, "Escape")
moduleScript(escapeFolder, "SecuredCard", "client/Controllers/Escape/SecuredCard.luau")
moduleScript(escapeFolder, "SecuredBanner", "client/Controllers/Escape/SecuredBanner.luau")
moduleScript(CONTROLLERS, "VfxController", "fake/VfxController.luau")
local Motion = requireModule(MOTION_MODULE, "client")
local Appear = requireModule(UI_FOLDER.Appear, "client")

local function aspect(object, ratio)
	new("UIAspectRatioConstraint", { AspectRatio = ratio }, object)
end
local function limit(object, x, y)
	new("UISizeConstraint", { MaxSize = A(x, y) }, object)
end
local function screen(name)
	return new("ScreenGui", { Name = name, Enabled = false, ResetOnSpawn = false }, PLAYER_GUI)
end
local function fmt(v)
	return string.format("%.3f", v)
end
-- Suit `object` pendant `seconds` : plus grand écart (px) entre son milieu et `want()` (défaut : sa place de repos), tant qu'il
-- est visible ; plus petite et plus grande échelle vues ; image où l'écart est le plus grand.
local function follow(object, base, seconds, want)
	local worst, low, high, at, seen = 0, math.huge, -math.huge, 0, 0
	local function look(t)
		if object.Parent == nil or not object.Visible then
			return
		end
		local x, y, r = middle(object)
		local wx, wy, rest = middle(object, base)
		low = math.min(low, r.w / rest.w)
		if r.w < 1e-6 then
			return -- échelle 0 : rien à l'écran
		end
		if want then
			wx, wy = want(t, wx, wy)
		end
		local gap = math.max(math.abs(x - wx), math.abs(y - wy))
		seen += 1
		high = math.max(high, r.w / rest.w)
		if gap > worst then
			worst, at = gap, t
		end
	end
	look(0)
	for i = 1, math.floor(seconds * 60 + 0.5) do
		advance(1 / 60)
		Heartbeat:Fire(1 / 60)
		look(i / 60)
	end
	return { worst = worst, low = low, high = high, at = at, seen = seen }
end
local function baseOf(object)
	return { anchor = object.AnchorPoint, position = object.Position }
end
local function fixed(got, label)
	check(got.seen > 3 and (got.low < 0.97 or got.high > 1.01), `{label} : la taille change bien (× {fmt(got.low)} à × {fmt(got.high)})`)
	check(got.worst < 0.05, `{label} : le centre ne bouge pas (écart {fmt(got.worst)} px, au pire à {fmt(got.at)} s)`)
end
local function back(object, base, label)
	check(object.AnchorPoint.X == base.anchor.X and object.AnchorPoint.Y == base.anchor.Y and object.Position == base.position,
		`{label} : AnchorPoint et Position de Clément à la fin`)
end

print("\n== 1. Compte à rebours du vol (vrai HudController)")
P1:SetAttribute("Cash", 100)
P1:SetAttribute("Income", 10)
P1:SetAttribute("Speed", 10)
P1:SetAttribute("Strength", 5)
P1:SetAttribute("CashCollected", 0)
local hud = makeHud()
do
	local timer = hud.HeistTimer
	timer.Position, timer.Size = UDim2.fromScale(0.5, 0.094), UDim2.new(0.5, 0, 0.1575, 5)
	aspect(timer, 2.138)
	limit(timer, 300, 80)
	new("UIPadding", { PX = 0.1, PY = 0.14 }, timer)
	timer.Box.Position, timer.Box.Size = UDim2.fromScale(-0.125, -0.19444), UDim2.fromScale(1.25, 1.38889)
	local Heist = requireModule(HEIST_MODULE, "client")
	local Hud = requireModule(HUD_MODULE, "client")
	taskLib.spawn(Hud.Start)
	step(0.1)
	local label, box = baseOf(timer), baseOf(timer.Box)
	Heist.Emit("Z1_Store", Workspace:GetServerTimeNow() + 4.45)
	fixed(follow(timer, label, 0.4), "1a le chrono apparaît")
	back(timer, label, "1a")
	fixed(follow(timer.Box, box, 2.8), "1b son cadre saute à chaque seconde")
	back(timer.Box, box, "1b")
	advance(0.4)
	fixed(follow(timer, label, 1), "1c le chrono part")
	step(0.5)
	back(timer, label, "1c")
end

print("\n== 2. Sursauts (Motion.Pop, Motion.ScaleTo)")
do
	local gui = screen("UI_Divers")
	gui.Enabled = true
	local INFO = TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
	local spots = {
		{ "2a icône ancrée en haut à gauche", "ImageLabel", A(0, 0), UDim2.fromScale(0.0368, 0.529), UDim2.new(0.0956, 12, 0.342, 5) },
		{ "2b bandeau ancré en haut", "Frame", A(0.5, 0), UDim2.new(0.5, 0, 0, 4), UDim2.fromScale(0.8, 0.12) },
		{ "2c case ancrée en bas à droite", "Frame", A(1, 1), UDim2.fromScale(0.98, 0.9726), UDim2.fromScale(0.3, 0.0587) },
	}
	for _, spot in spots do
		local object = new(spot[2], { AnchorPoint = spot[3], Position = spot[4], Size = spot[5] }, gui)
		local base = baseOf(object)
		Motion.Pop(object, 0.4, INFO)
		fixed(follow(object, base, 0.2), spot[1])
		Motion.Pop(object, 1.3, INFO) -- relancé avant la fin
		fixed(follow(object, base, 0.5), spot[1] .. ", relancé")
		back(object, base, spot[1])
		Motion.ScaleTo(object, 1.2, INFO)
		fixed(follow(object, base, 0.5), spot[1] .. ", ScaleTo")
		Motion.ScaleTo(object, 1, INFO)
		follow(object, base, 0.5)
		back(object, base, spot[1] .. ", ScaleTo 1")
	end
	-- Texte sans fond collé à gauche ou à droite d'une grande case : le milieu du texte, pas celui de la case.
	for _, side in { "Left", "Right" } do
		local text = new("TextLabel", { Text = "+$5", BackgroundTransparency = 1, TextXAlignment = `Enum.TextXAlignment.{side}`, AnchorPoint = A(0, 0.5), Position = UDim2.fromScale(0.3, 0.3), Size = UDim2.fromOffset(240, 40) }, gui)
		local base = baseOf(text)
		Motion.Pop(text, 0.4, INFO)
		fixed(follow(text, base, 0.5), `2d texte collé à {side}`)
		back(text, base, `2d {side}`)
	end
	-- Rangé par un layout : rien n'est écrit (la liste le place).
	local list = new("Frame", { Size = UDim2.fromScale(0.3, 0.3) }, gui)
	new("UIListLayout", {}, list)
	local row = new("Frame", { Size = UDim2.fromScale(1, 0.3), Position = UDim2.fromScale(0.1, 0.1) }, list)
	local base = baseOf(row)
	Motion.Pop(row, 1.15, INFO)
	step(0.1)
	back(row, base, "2e élément d'une liste, pendant le sursaut : pas touché")
	step(0.5)
	-- Un autre écrit la Position pendant le sursaut, par Motion.Placed : elle est gardée à la fin.
	local moved = new("Frame", { Position = UDim2.fromScale(0.2, 0.2), Size = UDim2.fromScale(0.1, 0.1) }, gui)
	Motion.Pop(moved, 0.5, INFO)
	moved.Position = Motion.Placed(moved, UDim2.fromScale(0.4, 0.3))
	local x, y = middle(moved)
	check(near(x, 0.45 * 1920, 0.05) and near(y, 0.35 * 1080, 0.05), "2f déplacé pendant le sursaut : centre à la nouvelle place")
	step(0.5)
	check(near(moved.Position.X.Scale, 0.4, 1e-9) and near(moved.Position.Y.Scale, 0.3, 1e-9) and moved.AnchorPoint.X == 0, "2f et la nouvelle place reste")
	-- UIScale retiré par un autre au milieu, puis nouveau sursaut.
	local lost = new("Frame", { Position = UDim2.fromScale(0.2, 0.2), Size = UDim2.fromScale(0.1, 0.1) }, gui)
	local lostBase = baseOf(lost)
	Motion.Pop(lost, 0.5, INFO)
	lost:FindFirstChildOfClass("UIScale"):Destroy()
	Motion.Pop(lost, 0.5, TweenInfo.new(0.6, Enum.EasingStyle.Back, Enum.EasingDirection.Out)) -- finit après le premier
	fixed(follow(lost, lostBase, 0.8), "2g UIScale perdu puis nouveau sursaut")
	back(lost, lostBase, "2g")
	-- Bouton : sursaut, puis survol (AnchorPoint du survol, a299).
	local button = new("TextButton", { AnchorPoint = A(0, 0), Position = UDim2.fromScale(0.6, 0.6), Size = UDim2.fromScale(0.1, 0.05) }, gui)
	local buttonBase = baseOf(button)
	Motion.Pop(button, 0.5, INFO)
	fixed(follow(button, buttonBase, 0.5), "2h bouton")
	check(Motion.Pulse(button, 1.15) == true, "2h battement accepté")
	fixed(follow(button, buttonBase, 0.1), "2h bouton qui bat")
	Motion.PulseEnd(button)
	back(button, buttonBase, "2h")
end

print("\n== 3. Fenêtres et bandeaux (Motion.Open, Motion.Close)")
do
	local gui = screen("UI_SkillTree")
	local function part(name, anchor, position, size, ratio)
		local object = new("Frame", { Name = name, AnchorPoint = anchor, Position = position, Size = size }, gui)
		if ratio then
			aspect(object, ratio)
		end
		return object
	end
	local parts = {
		part("CashPill", A(0.5, 0), UDim2.new(0.5, 0, 0.02, 8), UDim2.new(0.08, 80, 1, 0), 3.6),
		part("Hint", A(0.5, 0), UDim2.new(0.5, 0, 0.085, 26), UDim2.new(0.5, 0, 0.05, 8)),
		part("InfoPanel", A(0, 0.5), UDim2.fromScale(0.022, 0.555), UDim2.new(0.1, 120, 1, 0), 0.62),
		part("CloseButton", A(1, 0), UDim2.new(0.985, 0, 0.02, 8), UDim2.new(0.2, 0, 0.05, 28), 1),
	}
	local bases = {}
	for i, object in parts do
		bases[i] = baseOf(object)
	end
	for _, move in { "Open", "Close" } do
		for i, object in parts do
			if move == "Open" then
				Motion.Open(gui)
			else
				Motion.Close(gui)
			end
			fixed(follow(object, bases[i], if move == "Open" then 0.4 else 0.08), `3 {object.Name} {move}`)
			step(0.5)
			back(object, bases[i], `3 {object.Name} {move}`)
			if move == "Open" and i < #parts then
				Motion.Close(gui)
				step(0.5)
			elseif move == "Close" and i < #parts then
				Motion.Open(gui)
				step(0.5)
			end
		end
	end
end

print("\n== 4. Bandeau du voleur : déplacé pendant son apparition (vraie placeBanner de TheftAlertController)")
do
	local gui = screen("UI_TheftAlert")
	local banner = new("Frame", { Name = "Banner", AnchorPoint = A(0.5, 0), Position = UDim2.fromScale(0.5, 0.0103), Size = UDim2.fromScale(0.36493, 0.26145) }, gui)
	aspect(banner, 3.548)
	limit(banner, 640, 180)
	banner:SetAttribute("Stack", 0.2)
	local place = requireModule(moduleScript(CONTROLLERS, "PlaceBanner", "fake/PlaceBanner.luau"), "client")
	local wanted = { anchor = A(0.5, 0), position = UDim2.fromScale(0.5, 0.2) }
	Motion.Open(gui)
	place.run({ banner = banner, fallback = false })
	fixed(follow(banner, wanted, 0.1), "4 sous le chrono de police")
	place.run({ banner = banner, fallback = false })
	follow(banner, wanted, 0.5)
	back(banner, wanted, "4")
	place.police = false
	place.run({ banner = banner, fallback = false })
	check(sameUDim2(banner.Position, UDim2.fromScale(0.5, 0.0103)) and near(banner.AnchorPoint.X, 0.5) and near(banner.AnchorPoint.Y, 0), "4 chrono parti : la place de Clément")
end

print("\n== 5. Apparitions de Clément (attribut Appear : Pop, Stamp)")
do
	local gui = screen("UI_Announce")
	local banner = new("Frame", { Name = "Banner", AnchorPoint = A(0.5, 0), Position = UDim2.new(0.5, 0, 0, 4), Size = UDim2.fromScale(0.8, 0.12) }, gui)
	banner:SetAttribute("Appear", "Pop")
	aspect(banner, 8)
	limit(banner, 900, 120)
	local shop = screen("UI_WeaponShop")
	local window = new("Frame", { Name = "Root", AnchorPoint = A(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(0.6, 0.7) }, shop)
	local header = new("Frame", { Name = "Header", Size = UDim2.fromScale(1, 0.12) }, window)
	local title = new("TextLabel", { Name = "Title", Text = "Weapon Shop", BackgroundTransparency = 1, TextXAlignment = "Enum.TextXAlignment.Left", AnchorPoint = A(0, 0.5), Position = UDim2.fromScale(0.0286, 0.5), Size = UDim2.fromScale(0.5, 0.86) }, header)
	title:SetAttribute("Appear", "Stamp")
	for _, case in { { gui, banner, "5a annonce (Pop)" }, { shop, title, "5b titre de fenêtre (Stamp)" } } do
		local base = baseOf(case[2])
		case[1].Enabled = true
		Appear.Open(case[1])
		local got = follow(case[2], base, 1)
		fixed(got, case[3])
		back(case[2], base, case[3])
		Appear.Close(case[1])
		fixed(follow(case[2], base, 0.15), case[3] .. ", sortie")
		Appear.Reset(case[1])
		back(case[2], base, case[3] .. ", sortie")
		check(countClass(case[2], "UIScale") == 0, case[3] .. " : aucun UIScale laissé")
	end
end

print("\n== 6. RUN! (vrai UiFeelController)")
local Chase = requireModule(CHASE_MODULE, "client")
local Feel = requireModule(FEEL_MODULE, "client")
do
	local gui = screen("UI_Chase")
	gui.Enabled = true
	local banner = new("Frame", { Name = "RunBanner", AnchorPoint = A(0.5, 0), Position = UDim2.fromScale(0.5, 0.035), Size = UDim2.fromScale(0.26, 0.13) }, gui)
	aspect(banner, 2.9)
	limit(banner, 300, 200)
	local base = baseOf(banner)
	taskLib.spawn(Feel.Start)
	step(0.1)
	Chase.chased = true
	fixed(follow(banner, base, 2.5), "6 entrée et battement")
	-- Écran tourné ou fenêtre réduite pendant la poursuite.
	SCREEN = { X = 900, Y = 1400 }
	gui:GetPropertyChangedSignal("AbsoluteSize"):Fire()
	fixed(follow(banner, base, 1), "6 écran redimensionné pendant RUN!")
	SCREEN = { X = 1920, Y = 1080 }
	gui:GetPropertyChangedSignal("AbsoluteSize"):Fire()
	Chase.chased = false
	step(0.5)
	back(banner, base, "6")
end

print("\n== 7. Objet ramené (vrais UiFeelController et SecuredBanner)")
do
	local gui = makeEscape()
	local banner = gui.Banner
	banner.AnchorPoint, banner.Position, banner.Size = A(0.5, 0), UDim2.new(0.5, 0, 0.4134, 66), UDim2.new(0.42, 0, 0.235, -32)
	limit(banner, 700, 240)
	local boxIcon = banner.BoxIcon
	boxIcon.AnchorPoint, boxIcon.Position = A(0.5, 1), UDim2.fromScale(0.5, 0.18)
	local bannerBase, iconBase = baseOf(banner), baseOf(boxIcon)
	new("Decal", { Name = "ICON_BOX_Rare", Texture = "rbxassetid://box" }, ICONS_FOLDER)
	Feel.Escape(nil, "Rare", nil, nil)
	step(UiMotionC.SafeFlash.BannerDelay)
	fixed(follow(banner, bannerBase, 0.6), "7a bannière ESCAPED")
	Feel.Escape(nil, "Rare", nil, nil)
	fixed(follow(boxIcon, iconBase, 1), "7b son icône")
	step(4)
	back(banner, bannerBase, "7a")
	back(boxIcon, iconBase, "7b")

	local secured = new("Frame", { Name = "SecuredBanner", Visible = false, AnchorPoint = A(0.5, 0), Position = UDim2.fromScale(0.5, 0.038), Size = UDim2.fromScale(0.3223, 0.1846) }, gui)
	aspect(secured, 3.777)
	limit(secured, 620, 164)
	local icon = new("ImageLabel", { Name = "ItemIcon", Position = UDim2.fromScale(0, -0.13889), Size = UDim2.fromScale(0.29412, 1.1944) }, secured)
	local Secured = requireModule(escapeFolder.SecuredBanner, "client")
	local Items = requireModule(ReplicatedStorage.Shared.Config.Items, "client")
	local id = Items.List[1].Id
	new("Decal", { Name = "ICON_" .. id, Texture = "rbxassetid://objet" }, ICONS_FOLDER)
	local securedBase, itemBase = baseOf(secured), baseOf(icon)
	local spec = UiMotionC.SecuredBanner
	-- Il tombe de 0,23 écran (note de Clément) en grossissant : son centre suit la chute et rien d'autre.
	local function fall(t, x, y)
		local u = math.clamp((t - 0.1) / 0.25, 0, 1)
		return x, y - 0.23 * 1080 * (1 - EASE("Enum.EasingStyle.Back", "Enum.EasingDirection.Out", u))
	end
	check(spec.In.Delay == 0.1 and spec.In.Time == 0.25 and spec.Drop == 0.23, "7c durées de la note de Clément")
	check(Secured.Play(gui, { ItemId = id, Income = 5 }), "7c le bandeau joue")
	fixed(follow(secured, securedBase, 0.6, fall), "7c bandeau ITEM SECURED")
	local x, y, r = middle(secured)
	local wx, wy = middle(secured, securedBase)
	check(near(x, wx, 0.05) and near(y, wy, 0.05) and near(r.y, 0.038 * 1080, 0.05), "7c posé : au pixel près à la place de Clément")
	Secured.Stop()
	back(secured, securedBase, "7c")
	Secured.Play(gui, { ItemId = id, Income = 5 })
	fixed(follow(icon, itemBase, 1.2), "7d son icône saute")
	Secured.Leave()
	step(0.1)
	Secured.Stop()
	back(icon, itemBase, "7d")
	back(secured, securedBase, "7d bandeau")
end

print("\n== 8. Gains (vrai GainController)")
do
	local Gain = requireModule(GAIN_MODULE, "client")
	local pop = hud.CashFly.CounterPop
	pop.Size, pop.TextXAlignment, pop.BackgroundTransparency = UDim2.fromOffset(240, 40), "Enum.TextXAlignment.Left", 1
	taskLib.spawn(Gain.Start)
	step(0.1)
	-- Une copie de BB_Gain par gain : la première qui suit `start` est regardée pendant 0,3 s.
	local function gain(label, start)
		local row = nil
		local connection = PLAYER_GUI.ChildAdded:Connect(function(child)
			if child.Name == "BB_Gain" and row == nil then
				row = child.Row
			end
		end)
		start()
		connection:Disconnect()
		check(row ~= nil, `{label} : affiché`)
		if row then
			fixed(follow(row, { anchor = A(0, 0), position = UDim2.fromScale(0, 0) }, 0.3), label)
		end
		step(3)
	end
	gain("8a « +2 » du tapis (RhythmPop)", function()
		Gain.RhythmPop("+2", 0)
	end)
	P1:SetAttribute("TutorialStep", 6)
	P1:SetAttribute("Speed", 20)
	step(3)
	gain("8b « +10 Speed! » du tutoriel", function()
		P1:SetAttribute("TutorialStep", 7)
	end)
	-- La place de la copie : celle que le code lui donne (relevée à la pose, avant le recentrage).
	local seen = nil
	hud.ChildAdded:Connect(function(child)
		if child.Name == "CounterPop" and seen == nil then
			seen = { child, baseOf(child) }
		end
	end)
	P1:SetAttribute("CashCollectedAuto", 1000)
	P1:SetAttribute("CashCollected", 1000)
	P1:SetAttribute("Cash", 1100)
	for _ = 1, 240 do
		if seen then
			break
		end
		advance(1 / 60)
		Heartbeat:Fire(1 / 60)
	end
	check(seen ~= nil, "8c « +$X » à côté du nombre d'argent")
	if seen then
		fixed(follow(seen[1], seen[2], 0.4), "8c « +$X » du compteur")
	end
end

print("\n== 9. L'argent du HUD avec le cadre Content de Clément (L-1025), et sans")
do
	local row = hud.StatsPanel.CashRow
	local icon = row:FindFirstChild("CashIcon")
	icon.Position, icon.Size = UDim2.fromScale(0, 0), UDim2.fromScale(0.1, 0.9)
	local pop = requireModule(moduleScript(CONTROLLERS, "IconPop", "fake/IconPop.luau"), "client")
	pop.row = row
	check(Motion.Inner(row) == row, "9 sans Content : la ligne, comme avant")
	local function rebond(label)
		pop.run()
		step(0.05)
		check(countClass(icon, "UIScale") == 1, `{label} : l'icône rebondit`)
		step(0.5)
		check(countClass(icon, "UIScale") == 0, `{label} : rendue`)
	end
	rebond("9a sans Content")
	local content = new("Frame", { Name = "Content", AnchorPoint = A(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(1, 1) })
	for _, child in row:GetChildren() do
		child.Parent = content
	end
	content.Parent = row
	rebond("9a dans Content")
	check(Motion.Inner(row) == content, "9 avec Content : c'est lui qui grossit")
	-- Dessin : icône et nombres de 0 à 0,65 de la ligne (Cash de 0,15 à 0,65) ; son milieu est à 0,325.
	local base = baseOf(content)
	local rest = rect(content)
	local mid = rest.x + 0.325 * rest.w
	local function milieu(label, start)
		start()
		local worst, high = 0, 1
		for _ = 1, 240 do
			advance(1 / 60)
			Heartbeat:Fire(1 / 60)
			local now = rect(content)
			high = math.max(high, now.w / rest.w)
			worst = math.max(worst, math.abs(now.x + 0.325 * now.w - mid), math.abs(now.y + now.h / 2 - rest.y - rest.h / 2))
		end
		check(high > 1.01, `{label} : l'argent grossit (× {fmt(high)})`)
		check(worst < 0.05, `{label} : le milieu du dessin ne bouge pas ({fmt(worst)} px)`)
		check(countClass(row, "UIScale") - countClass(content, "UIScale") == 0, `{label} : la ligne ne grossit pas`)
		back(content, base, label)
	end
	local INFO = TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
	milieu("9b Motion.Pop", function()
		Motion.Pop(Motion.Inner(row), 1.15, INFO)
	end)
	milieu("9c Motion.ScaleTo (billets, puis retour)", function()
		Motion.ScaleTo(Motion.Inner(row), 1.16, INFO)
		step(0.4)
		Motion.ScaleTo(Motion.Inner(row), 1, INFO)
	end)
	milieu("9d plaque vidée (vrai GainController)", function()
		P1:SetAttribute("CashCollected", 3000)
		P1:SetAttribute("Cash", 3100)
	end)
end

print(`\n{CHECKS} vérification(s), {FAILS} échec(s)`)
