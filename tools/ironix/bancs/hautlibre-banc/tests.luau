---------------------------------------------------------------- hautlibre : le haut de l'écran (client)
-- MODE : on, coupe. Rectangles relevés dans la place DEV le 24/12 (écran entier, px) ; attentes en littéraux.
local ON = MODE == "on"
for _, name in { "RarityFx", "HudMask", "Appear", "OfferGate", "TopSlot", "TopSpace" } do
	if UI_FOLDER:FindFirstChild(name) == nil then
		moduleScript(UI_FOLDER, name, `client/Controllers/UI/{name}.luau`)
	end
end
SOURCES["stub/ZoneGateController"] = [==[
local G = { zone = 0, list = {} }
function G.GetZone() return G.zone end
function G.OnZoneChanged(fn) table.insert(G.list, fn) end
return G
]==]
moduleScript(CONTROLLERS, "ZoneGateController", "stub/ZoneGateController")
moduleScript(folder(CONTROLLERS, "Escape"), "SecuredBanner", "client/Controllers/Escape/SecuredBanner.luau")
moduleScript(CONTROLLERS, "VfxController", "fake/VfxController.luau")
local UNLOCK = moduleScript(CONTROLLERS, "UnlockBannerController", "client/Controllers/UnlockBannerController.luau")
local ANNOUNCE = moduleScript(CONTROLLERS, "AnnounceController", "client/Controllers/AnnounceController.luau")
local ZONE = moduleScript(CONTROLLERS, "ZoneBannerController", "client/Controllers/ZoneBannerController.luau")
local NetServer = requireModule(ReplicatedStorage.Shared.Net.Net, "server")
local Items = requireModule(ReplicatedStorage.Shared.Config.Items, "client")
local item = Items.List[1]
new("Decal", { Name = "ICON_" .. item.Id, Texture = "rbxassetid://ic" }, ICONS_FOLDER)

-- { x gauche, y haut, largeur, hauteur } à 1920 × 1080, puis à 844 × 390.
local PLACES = {
	Unlock = { { 655, 20, 609, 166 }, { 246, 25, 351, 96 } },
	Secured = { { 715, 41, 490, 129 }, { 286, 14, 271, 72 } },
	Theft = { { 716, 11, 487, 137 }, { 267, 4, 309, 86 } },
	Announce = { { 410, 62, 1100, 55 }, { 84, 62, 675, 33 } },
	Box = { { 740, 512, 440, 129 }, { 282, 222, 279, 81 } },
	Zone = { { 570, 62, 780, 226 }, { 182, 62, 479, 139 } },
	Tuto = { { 326, 81, 1267, 119 }, { 143, 29, 557, 43 } }, -- 25/12 : UI_TutorialObjective.Root.ObjectiveLabel
	TutoBar = { { 714, 171, 492, 24 }, { 296, 74, 252, 20 } }, -- Root.ProgressBar
}
local function screenOf(name, enabled)
	return new("ScreenGui", { Name = name, Enabled = enabled, ResetOnSpawn = false, IgnoreGuiInset = true }, PLAYER_GUI)
end
local escape = makeEscape()
escape.IgnoreGuiInset = true
new("Frame", { Name = "Veil", Visible = true }, escape)
new("Frame", { Name = "Card", Visible = true }, escape)
new("Frame", { Name = "SecuredFx", Visible = false }, escape)
local secured = new("Frame", { Name = "SecuredBanner", Visible = false, AnchorPoint = Vector2.new(0.5, 0) }, escape)
new("TextLabel", { Name = "ItemName", Text = "Exemple" }, secured)
new("TextLabel", { Name = "Rarity", Text = "RARE" }, secured)
new("TextLabel", { Name = "Income", Text = "+$1/s" }, secured)
local unlockGui = screenOf("UI_NextPurchase", true)
local unlock = new("Frame", { Name = "Banner", Visible = false, AnchorPoint = Vector2.new(0.5, 0) }, unlockGui)
for _, name in { "Title", "ItemName", "Price" } do new("TextLabel", { Name = name, Text = "" }, unlock) end
new("ImageLabel", { Name = "PriceIcon" }, unlock)
new("ImageLabel", { Name = "Icon", Image = "" }, unlock)
new("TextButton", { Name = "BuyButton" }, unlock)
new("TextButton", { Name = "CloseButton" }, unlock)
local theftGui = screenOf("UI_TheftAlert", false)
local theft = new("Frame", { Name = "Banner", AnchorPoint = Vector2.new(0.5, 0) }, theftGui)
local announceGui = screenOf("UI_Announce", false)
local announce = new("Frame", { Name = "Banner", AnchorPoint = Vector2.new(0.5, 0) }, announceGui)
new("TextLabel", { Name = "Message", Text = "" }, announce)
new("TextLabel", { Name = "Detail", Text = "" }, announce)
new("ImageLabel", { Name = "Icon", Image = "" }, announce)
local box = new("Frame", { Name = "BoxCard", Visible = false, AnchorPoint = Vector2.new(0.5, 0) }, announceGui)
new("ImageLabel", { Name = "Fond", Image = "" }, box)
new("ImageLabel", { Name = "Icon", Image = "" }, box)
new("TextLabel", { Name = "Message", Text = "" }, box)
new("UIGradient", { Name = "Gold", Enabled = false }, new("TextLabel", { Name = "Detail", Text = "" }, box))
local zoneGui = screenOf("UI_ZoneBanner", false)
local zoneBanner = new("Frame", { Name = "Banner", AnchorPoint = Vector2.new(0.5, 0), BackgroundTransparency = 0 }, zoneGui)
new("TextLabel", { Name = "ZoneName", Text = "" }, zoneBanner)
local tutoGui = screenOf("UI_TutorialObjective", false)
local tuto = new("TextLabel", { Name = "ObjectiveLabel", Text = "RUN TO YOUR SHOP!", AnchorPoint = Vector2.new(0.5, 0) }, tutoGui)
local tutoBar = new("Frame", { Name = "ProgressBar", AnchorPoint = Vector2.new(0.5, 0) }, tutoGui)
local OBJECTS = { Tuto = tuto, TutoBar = tutoBar, Unlock = unlock, Secured = secured, Theft = theft, Announce = announce, Box = box, Zone = zoneBanner }
local annonces = folder(ICONS_FOLDER, "Annonce")
for _, name in { "ANNONCEFOND_Mythic", "ANNONCE_Mythic", "ANNONCE_Z7_Mythic" } do
	new("Decal", { Name = name, Texture = "rbxassetid://" .. name }, annonces)
end

local size = 1
local function setSize(index)
	size = index
	SCREEN_SIZE = if index == 1 then Vector2.new(1920, 1080) else Vector2.new(844, 390)
	for name, object in OBJECTS do
		local r = PLACES[name][index]
		object.Size = UDim2.fromOffset(r[3], r[4])
		object.Position = UDim2.fromOffset(r[1] + r[3] / 2, r[2])
	end
end
setSize(if SIZE == "pc" then 1 else 2)
local Feel = requireModule(FEEL_MODULE, "client")
taskLib.spawn(Feel.Start)
local TopSlot = requireModule(UI_FOLDER.TopSlot, "client")
local TopSpace = requireModule(UI_FOLDER.TopSpace, "client")
local Announce = requireModule(ANNOUNCE, "client")
taskLib.spawn(Announce.Start)
local Zone = requireModule(ZONE, "client")
taskLib.spawn(Zone.Start)
local Unlock = requireModule(UNLOCK, "client")
taskLib.spawn(Unlock.Start)

local function seen(name)
	local object = OBJECTS[name]
	local gui = object.Parent
	return gui.Enabled and object.Visible and object.AbsolutePosition.Y + object.AbsoluteSize.Y > 0
end
local function overlap(a, b)
	if not seen(a) or not seen(b) then return false end
	local p, q = OBJECTS[a], OBJECTS[b]
	local ax, ay, bx, by = p.AbsolutePosition.X, p.AbsolutePosition.Y, q.AbsolutePosition.X, q.AbsolutePosition.Y
	return ax < bx + q.AbsoluteSize.X and bx < ax + p.AbsoluteSize.X and ay < by + q.AbsoluteSize.Y and by < ay + p.AbsoluteSize.Y
end
-- Joue `seconds` image par image : { recouvrement en s, première et dernière heure où chaque carte se voit }.
local function watch(seconds, a, b)
	local out = { both = 0, a = nil, b = nil, aEnd = nil }
	for i = 1, math.floor(seconds * 30) do
		step(1 / 30)
		if seen(a) then out.a = out.a or i / 30; out.aEnd = i / 30 end
		if seen(b) then out.b = out.b or i / 30 end
		if overlap(a, b) then out.both += 1 / 30 end
	end
	return out
end
local function carry(on) P1:SetAttribute("Carrying", if on then item.Id else nil) end
local function secure() NetServer.Server.ItemSecured:Fire(P1, item.Id, 5, 3, nil, "Store") end
local function quiet(seconds) -- repos : plus rien à l'écran, plus d'argent
	P1:SetAttribute("Cash", 0)
	theftGui.Enabled = false
	P1:SetAttribute("EventTopBottom", nil)
	for _ = 1, math.floor((seconds or 45) * 30) do step(1 / 30) end
end
local RICH = 1e9

do
	local index, label = size, if SIZE == "pc" then "PC" else "téléphone"
	print(`\n== {label}`)
	quiet(1)
	-- 0. 25/12 : la consigne du tuto (« RUN TO YOUR SHOP! ») et l'objet ramené. La vraie fonction de TutorialV4Controller, appelée
	-- toutes les 0,1 s comme sa passe.
	do
		local source = SOURCES["client/Controllers/TutorialV4Controller.luau"]
		local from = string.find(source, "V7S.KeepClear = function(objective: Objective, clock: number)", 1, true)
		local to = from and select(2, string.find(source, "\nend\n", from, true))
		check(to ~= nil and string.find(source, "\t\t\tV7S.KeepClear(objective, clock)\n", 1, true) ~= nil, `{label} : consigne du tuto, fonction présente et appelée`)
		local v7s = {}
		local make = loadstring("local V7S, script = ...\n" .. string.sub(source, from, to))
		setfenv(make, setmetatable({ require = function(module) return requireModule(module, "client") end }, { __index = getfenv() }))
		make(v7s, { Parent = CONTROLLERS })
		local objective = { label = tuto, sub = nil, progress = tutoBar, fallback = false }
		tutoGui.Enabled = true
		local restY, barY = tuto.AbsolutePosition.Y, tutoBar.AbsolutePosition.Y
		local both, moved, clock, carried = 0, 0, 0, 0
		secure()
		for i = 1, 8 * 30 do
			step(1 / 30)
			clock += 1 / 30
			if i % 3 == 0 then v7s.KeepClear(objective, clock) end
			if overlap("Tuto", "Secured") or overlap("TutoBar", "Secured") then both += 1 / 30 end
			if seen("Secured") then carried += 1 / 30 end
			moved = math.max(moved, tuto.AbsolutePosition.Y - restY)
			if math.abs((tuto.AbsolutePosition.Y - restY) - (tutoBar.AbsolutePosition.Y - barY)) > 0.5 then both += 100 end -- toujours ensemble
		end
		check(carried > 1, `{label} : l'objet ramené est montré pendant le tuto ({carried} s)`)
		if ON then
			check(both <= 0.35, `{label} : la consigne passe dessous le temps de l'entrée ({both} s l'une sur l'autre au plus)`)
			check(moved > 20, `{label} : elle est descendue de {moved} px`)
		else
			check(both > 1 and moved == 0, `{label}, coupé : le chevauchement d'avant est là ({both} s, descendue de {moved} px)`)
		end
		check(tuto.AbsolutePosition.Y == restY and tutoBar.AbsolutePosition.Y == barY, `{label} : puis revient à la place de Clément`)
		tutoGui.Enabled = false
		quiet(20)
	end
	-- 1. Le cas de Cantin : il rend l'objet avec assez d'argent pour une arme.
	carry(true)
	P1:SetAttribute("Cash", RICH)
	step(2)
	check(not seen("Unlock"), `{label} : en portant, pas de proposition d'achat`)
	carry(false)
	secure()
	local r = watch(12, "Secured", "Unlock")
	if ON then
		check(r.a ~= nil and r.b ~= nil, `{label} : l'objet ramené puis la proposition se voient toutes les deux ({r.a}, {r.b})`)
		check(r.both == 0, `{label} : jamais l'une sur l'autre ({r.both} s)`)
		check(r.b ~= nil and r.b > r.aEnd and r.b < 4.5, `{label} : la proposition arrive juste après (à {r.b} s, l'autre finit à {r.aEnd} s)`)
	else
		check(r.both > 0.5, `{label}, coupé : le chevauchement d'avant est là ({r.both} s)`)
	end
	quiet()
	if not ON then summary() return end
	-- 2. Le message du serveur arrive après la fin du portage.
	carry(true); P1:SetAttribute("Cash", RICH); step(1)
	carry(false)
	for _ = 1, 21 do step(1 / 30) end
	check(not seen("Unlock"), `{label} : 0,7 s après avoir rendu l'objet, elle attend encore`)
	secure()
	check(watch(4, "Secured", "Unlock").both == 0, `{label} : message en retard, toujours pas de chevauchement`)
	quiet()
	-- 3. Une alerte de vol arrive pendant la proposition.
	P1:SetAttribute("Cash", RICH); step(3); step(1)
	check(seen("Unlock"), `{label} : proposition seule à l'écran`)
	theftGui.Enabled = true
	r = watch(3, "Theft", "Unlock")
	check(r.both > 0 and r.both <= 0.5 and not seen("Unlock"), `{label} : l'alerte de vol la chasse ({r.both} s au plus)`)
	quiet()
	-- 4. Objet ramené pendant une annonce : dessous, puis à sa place d'habitude la fois d'après.
	Announce.Push("Bob GOT Crown", "MYTHIC", nil, "x", 6)
	step(0.5)
	check(seen("Announce"), `{label} : annonce à l'écran`)
	secure(); step(1)
	local under = if index == 1 then 125 else 103 -- 62 + 55 + 8 ; 62 + 33 + 8
	check(near(secured.AbsolutePosition.Y, under, 1), `{label} : objet ramené sous l'annonce, à {under} px ({secured.AbsolutePosition.Y})`)
	quiet(20)
	secure(); step(1)
	check(near(secured.AbsolutePosition.Y, if index == 1 then 41 else 14, 1), `{label} : seul, à la place de Clément ({secured.AbsolutePosition.Y})`)
	-- 5. Une annonce arrive pendant l'objet ramené : elle attend sa fin.
	Announce.Push("Cy GOT Crown", "MYTHIC", nil, "x", 3)
	r = watch(6, "Secured", "Announce")
	check(r.both == 0 and r.b ~= nil and r.b > r.aEnd, `{label} : l'annonce attend la fin de l'objet ramené ({r.aEnd} s, {r.b} s)`)
	quiet(20)
	-- 6. Rangée des événements : dessous. Alerte qui arrive : il descend. Pas la place : il ne bouge pas.
	P1:SetAttribute("EventTopBottom", 60)
	secure(); step(1)
	check(near(secured.AbsolutePosition.Y, 60, 1), `{label} : sous la rangée des événements ({secured.AbsolutePosition.Y})`)
	quiet(20)
	secure(); step(0.6)
	theftGui.Enabled = true
	step(0.5)
	check(near(secured.AbsolutePosition.Y, if index == 1 then 156 else 98, 1) and not overlap("Secured", "Theft"), `{label} : une alerte de vol arrive, il passe dessous ({secured.AbsolutePosition.Y})`)
	quiet(20)
	theft.Size = UDim2.fromOffset(300, SCREEN_SIZE.Y * 0.7)
	theftGui.Enabled = true
	secure(); step(1)
	check(near(secured.AbsolutePosition.Y, if index == 1 then 41 else 14, 1), `{label} : pas la place dessous, il garde la sienne ({secured.AbsolutePosition.Y})`)
	setSize(index); quiet(20)
	-- 7. Entrée de zone : pas pendant l'objet ramené, et elle s'efface s'il arrive.
	secure(); step(0.5)
	Zone.Show(2); step(0.5)
	check(Zone.GetState().Shown == false, `{label} : pas d'entrée de zone par-dessus l'objet ramené`)
	quiet(20)
	Zone.Show(2); step(0.5)
	check(Zone.GetState().Shown == true, `{label} : entrée de zone seule`)
	secure(); step(1)
	check(Zone.GetState().Shown == false and seen("Secured"), `{label} : l'objet ramené l'efface`)
	quiet(20)
	-- 8. Carte des caisses rares : en haut, à la place du bandeau, puis rendue.
	Announce.Push("A MYTHIC box appeared!", "Zone 7 · be quick!", "ICON_BOX_Mythic", "x", 3)
	step(0.8)
	local home = PLACES.Box[index][2]
	if box.Visible then
		check(near(box.AbsolutePosition.Y, 62, 1), `{label} : la carte des caisses rares est en haut, à 62 px ({box.AbsolutePosition.Y}, avant {home})`)
		quiet(20)
		check(near(box.AbsolutePosition.Y, home, 1), `{label} : puis rendue à la place de Clément`)
	else
		check(false, `{label} : carte des caisses rares pas montrée`)
	end
end
check(not logHas("en erreur", "WARN") and not logHas("[UnlockBanner]", "WARN"), "aucune erreur")
if VERBOSE then for _, l in LOG or {} do if l.kind == "WARN" or l.kind == "ERROR" then print("LOG", l.text) end end end
summary()
