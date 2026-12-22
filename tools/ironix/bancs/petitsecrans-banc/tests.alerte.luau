--!nocheck
-- L-898 : l'objet volé en 3D dans ItemChip.ItemViewport, une seule copie, retirée à la fermeture ; sinon l'icône.
-- Attentes en littéraux ; caméra de Config/SecuredCard.Preview (40°, marge 1,1, lift 0,15) recalculée ici à la main pour un cube de 2.
setFeature("TheftAlertV4", true)
setFeature("TheftAlertV4Dev", false)
TUTO = {}
SOURCES["stub/TutorialService"] = "local T = {}\nfunction T.IsActive(player) return TUTO[player] == true end\nreturn T"
SOURCES["stub/TelemetryService"] = "return { LogEconomy = function() end, LogEvent = function() end }"
SOURCES["stub/HudController"] = "return { IsPoliceTimerShown = function() return false end }"
moduleScript(SERVICES, "TutorialService", "stub/TutorialService")
moduleScript(SERVICES, "TelemetryService", "stub/TelemetryService")
moduleScript(CONTROLLERS, "HudController", "stub/HudController")
local icons = folder(ASSETS, "Icons")
make("Decal", { Name = "ICON_Z1_CanetteDeSoda", Texture = "rbxassetid://111" }, icons)
make("Decal", { Name = "ICON_Z1_PaquetDeChips", Texture = "rbxassetid://222" }, icons)

startServer()
local Items = sharedModule("Config/Items")
-- Modèle de la canette : un cube de 2 studs, un script, un son, un émetteur. Aucun modèle pour les chips.
local models = ASSETS:FindFirstChild("Items") or folder(ASSETS, "Items")
local old = models:FindFirstChild(Items.ById.Z1_CanetteDeSoda.Asset, true)
if old then
	old:Destroy()
end
local soda = make("Model", { Name = Items.ById.Z1_CanetteDeSoda.Asset })
local cube = make("Part", { Name = "Body", Size = Vector3.new(2, 2, 2), CFrame = CFrame.new(50, 7, 9), Anchored = true }, soda)
make("Script", { Name = "FX_Soda" }, soda)
make("Sound", { Name = "Fizz" }, cube)
make("ParticleEmitter", { Name = "Bulles" }, cube)
soda.PrimaryPart = cube
soda.WorldPivot = CFrame.new(50, 7, 9)
soda.Parent = models

local ada = join("Ada", victimProfile())
local bob = join("Bob", newProfile())
giveBat(ada)
giveBat(bob)
local function take(player, plot, slot)
	standBy(player, plot, slot)
	local index = plot:GetAttribute("PlotIndex")
	fireAs(player, "StealItem", index, slot, "Begin")
	advance(1.0)
	fireAs(player, "StealItem", index, slot, "End")
	flush()
	return CarryService.IsCarrying(player)
end
local function newScreen(withViewport)
	local screen = make("ScreenGui", { Name = "UI_TheftAlert", Enabled = true, ResetOnSpawn = true })
	local banner = make("Frame", { Name = "Banner", Visible = true, Position = UDim2.new(0.5, 0, 0.385, 0) }, screen)
	make("TextLabel", { Name = "ThiefName", Text = "PLAYER" }, banner)
	make("TextLabel", { Name = "ItemName", Text = "ITEM" }, banner)
	make("ImageLabel", { Name = "Arrow", Rotation = 0, Visible = true }, banner)
	local chip = make("Frame", { Name = "ItemChip", Visible = false }, banner)
	if withViewport then
		make("ViewportFrame", { Name = "ItemViewport" }, chip)
	end
	make("ImageLabel", { Name = "ItemIcon", Image = "", Visible = false }, chip)
	make("TextLabel", { Name = "ItemRate", Text = "RATE", Visible = false }, chip)
	local hint = make("Frame", { Name = "Hint", Visible = true }, banner)
	make("TextLabel", { Name = "HintLabel", Text = "..." }, hint)
	screen.Parent = ada.PlayerGui
	return screen
end
local screen = newScreen(true)
startClient(ada)
advance(1.2)
local function count(root, class)
	local n = 0
	for _, d in root:GetDescendants() do
		if d:IsA(class) then
			n += 1
		end
	end
	return n
end
local viewport = screen.Banner.ItemChip.ItemViewport
local icon = screen.Banner.ItemChip.ItemIcon
local shop = shopOf(ada)

section(`objet volé ({SCENARIO})`)
check(#viewport:GetChildren() == 0, "au repos : ItemViewport vide")
check(breakDoor(bob, shop), "porte cassée")
advance(0.3)
check(#viewport:GetChildren() == 0, "intrusion sans objet : ItemViewport vide")
check(take(bob, shop, 1), "Bob prend la canette")
advance(0.3)
check(screen.Enabled == true and screen.Banner.ItemChip.Visible == true, "alerte à l'écran avec l'objet")
if ON then
	check(count(viewport, "Model") == 1 and count(viewport, "Part") == 1, `une seule copie de l'objet (lu {count(viewport, "Model")} modèle, {count(viewport, "Part")} pièce)`)
	check(count(viewport, "Script") + count(viewport, "Sound") + count(viewport, "ParticleEmitter") == 0, "ni script, ni son, ni particules dans la copie")
	check(icon.Visible == false, "ItemIcon caché derrière la 3D")
	local camera = viewport.CurrentCamera
	-- demi-diagonale du cube = racine de 3 ; / tan 20° × 1,1 = 5,2346 studs devant, 0,3 au-dessus du centre
	local p = camera and camera.CFrame.Position or Vector3.zero
	check(camera ~= nil and near(p.X, 0, 1e-3) and near(p.Y, 0.3, 1e-3) and near(p.Z, -5.2346, 1e-3), `caméra de face à 5,23 studs (lu {p.X}, {p.Y}, {p.Z})`)
	local first = viewport:FindFirstChildOfClass("Model")
	advance(1)
	check(viewport:FindFirstChildOfClass("Model") == first and count(viewport, "Model") == 1, "copie gardée, pas refaite à chaque passe")
	check(models:FindFirstChild(soda.Name) == soda and count(soda, "Sound") == 1, "modèle de Clément intact")
else
	check(#viewport:GetChildren() == 0, "coupé : ItemViewport jamais rempli")
	check(icon.Visible == true and icon.Image == "rbxassetid://111", "coupé : l'icône comme avant")
end
kill(bob)
advance(3)
check(not state().Active and screen.Enabled == false, "vol fini : alerte fermée")
check(#viewport:GetChildren() == 0 and viewport.CurrentCamera == nil, `écran fermé : ItemViewport vidé (lu {#viewport:GetChildren()} enfant(s))`)

section("objet sans modèle, puis écran sans emplacement")
spawnCharacter(bob, Vector3.new(0, 3, 0))
giveBat(bob)
advance(61) -- 60 s sans pouvoir voler cette boutique après une mort
breakDoor(bob, shop)
check(take(bob, shop, 2), "Bob prend les chips (aucun modèle livré)")
advance(0.3)
check(#viewport:GetChildren() == 0 and icon.Visible == true and icon.Image == "rbxassetid://222", "pas de modèle : l'icône reste")
kill(bob)
advance(3)
screen:Destroy()
screen = newScreen(false)
icon = screen.Banner.ItemChip.ItemIcon
spawnCharacter(bob, Vector3.new(0, 3, 0))
giveBat(bob)
advance(61) -- 60 s sans pouvoir voler cette boutique après une mort
local slot = 1
breakDoor(bob, shop)
check(take(bob, shop, slot), "Bob reprend la canette")
advance(0.3)
check(count(screen, "Model") == 0 and icon.Visible == true and icon.Image == "rbxassetid://111", "écran sans ItemViewport : l'icône reste")
check(not logHas("TheftAlertController", "WARN", "client"), "aucun avertissement de TheftAlertController")
summary(`alerte {SCENARIO}`)
