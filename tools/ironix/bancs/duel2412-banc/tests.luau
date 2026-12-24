--!nocheck
-- Banc duel2412 (24/12, L-1036 : écran de duel au début du piège du verrou). SCENARIO (posé par run.sh) : voir run.sh.
-- Attentes en littéraux : ouverture 0,3 s après le verrou, 1,3 s d'écran, puis 15 s de piège (16,6 s après le verrou) ; bandes au
-- repos à 0, VS de 171 × 126, écran de 844 × 390 à l'échelle 1 (valeurs lues dans la place DEV le 24/12) ; recharge de la batte
-- 0,8 s. Rien n'est recalculé avec Config/LockTrap ni avec le module de Clément.

local MUTANT = if string.sub(SCENARIO, 1, 4) == "mut-" then SCENARIO else nil

local FEATURES = "shared/Config/Features.luau"
local function setFeature(name, value, optional)
	local text, n = string.gsub(SOURCES[FEATURES], "\n(%s+)" .. name .. " = %a+,", "\n%1" .. name .. " = " .. tostring(value) .. ",")
	assert(n == 1 or (optional and n == 0), `Features.{name} introuvable ({n})`)
	SOURCES[FEATURES] = text
end
local function both(name, value)
	setFeature(name, value)
	setFeature(name .. "Dev", value, true)
end

---------------------------------------------------------------- mutants : une règle cassée dans le vrai code
local function mutate(file, from, to)
	local text = SOURCES[file]
	local a, b = string.find(text, from, 1, true)
	assert(a, `mutant : ligne introuvable dans {file} : {from}`)
	SOURCES[file] = string.sub(text, 1, a - 1) .. to .. string.sub(text, b + 1)
end
local TRAP, PVP, BAT = "server/Services/LockTrapService.luau", "server/Services/PvPService.luau", "server/Services/BatService.luau"
local DUEL, COUNTER = "client/Controllers/LockDuelController.luau", "client/Controllers/LockTrapController.luau"
-- { scénario joué, casse }
local MUTANTS = {
	-- serveur : qui, quand, combien de fois
	["mut-chrono"] = { "voleur", function() mutate(TRAP, "(if duelEnd > 0 then duelEnd else now) + LockTrap.Duration", "now + LockTrap.Duration") end },
	["mut-rejoue"] = { "renfort", function() mutate(TRAP, "if record.DuelEnd == duelEnd then", "if true then") end },
	["mut-proprio"] = { "renfort", function() mutate(TRAP, "ownerSees = ownerSees and record.DuelEnd == duelEnd", "") end },
	["mut-ordre"] = { "trois", function() mutate(TRAP, "distance(a) < distance(b)", "distance(a) > distance(b)") end },
	["mut-coupe"] = { "off", function() mutate(TRAP, "if LiveFeatures.On(\"LockDuelIntro\") then now", "if true then now") end },
	-- serveur : les coups
	["mut-cible"] = { "trois", function() mutate(PVP, "PvPService.HitsPaused(target) or (hitter", "(hitter") end },
	["mut-frappeur"] = { "trois", function() mutate(PVP, "return PvPService.HitsPaused(target) or (hitter ~= nil and PvPService.HitsPaused(hitter))", "return PvPService.HitsPaused(target)") end },
	["mut-tous"] = { "trois", function() mutate(TRAP, "(record.Player == player or (record.OwnerSees and record.Owner == player))", "true") end },
	["mut-defend"] = { "voleur", function() mutate(BAT, "if BatService.HitPaused(hitter, other) then", "if usage ~= \"Defend\" and BatService.HitPaused(hitter, other) then") end },
	["mut-recharge"] = { "voleur", function() mutate(BAT, "lastSwingAt[player], nextSwingAt[player] = lastBefore, nextBefore", "") end },
	["mut-recharge-ancienne"] = { "trois", function() mutate(BAT, "lastSwingAt[player], nextSwingAt[player] = lastBefore, nextBefore", "") end },
	["mut-debut"] = { "avant", function() mutate(TRAP, "and now >= record.DuelEnd - DUEL.Length", "") end },
	["mut-fin"] = { "voleur", function() mutate(TRAP, "if now < record.DuelEnd and", "if now < record.DuelEnd + 0.2 and") end },
	["mut-vitre"] = { "voleur", function() mutate(PVP, "if PvPService.HitsPaused(player) then", "if false then") end },
	-- client
	["mut-copie"] = { "voleur", function() mutate(DUEL, "local copy = screen:Clone()", "local copy = screen") mutate(DUEL, "copy.Name = COPY_NAME", "") mutate(DUEL, "pcall(play.fermer)\n\t\tcopy:Destroy()", "pcall(play.fermer)") end },
	["mut-compteur"] = { "voleur", function() mutate(DUEL, "LockTrapController.Covered = LockDuelController.IsBusy", "") end },
	["mut-secondes"] = { "arrets", function() mutate(COUNTER, "left = math.min(left, LockTrap.Duration)", "") end },
	["mut-masque"] = { "trois", function() mutate(DUEL, "HudMask.Pop(MASK_KEY)", "") end },
	["mut-alerte"] = { "trois", function() mutate(DUEL, ", Also = DUEL.HideScreens", "") end },
	["mut-mort"] = { "arrets", function() mutate(DUEL, "if not alive() or ", "if ") end },
	["mut-sorti"] = { "arrets", function() mutate(DUEL, "or localPlayer:GetAttribute(LockTrap.StateAttribute) == nil", "") end },
	["mut-retard"] = { "arrets", function() mutate(DUEL, "if not duel.Shown and t > DUEL.LateMax then", "if false then") end },
	["mut-doublon"] = { "arrets", function() mutate(DUEL, "if duelId == lastId then", "if false then") end },
	["mut-erreur"] = { "arrets", function() mutate(DUEL, "if not ok or duel.Over then", "if duel.Over then") end },
	["mut-texte"] = { "voleur", function() mutate(DUEL, "spare.Visible = false", "") end },
	["mut-reduit"] = { "arrets", function() mutate(DUEL, "reduit = reduced()", "reduit = false") end },
	["mut-secousse"] = { "arrets", function() mutate(DUEL, "secousse = Settings.Flag(localPlayer, \"Shake\")", "secousse = true") end },
	["mut-arme"] = { "renfort", function() mutate(DUEL, "if child:IsA(\"Tool\") and child:GetAttribute(attribute) ~= nil then", "if child:IsA(\"Tool\") then") end },
	["mut-taille"] = { "arrets", function() mutate(DUEL, "play.ajuster(size)", "") end },
}
local PLAY = SCENARIO
if MUTANT then
	local mutant = MUTANTS[SCENARIO]
	assert(mutant, `mutant inconnu : {SCENARIO}`)
	PLAY = mutant[1]
	mutant[2]()
end
local ON = PLAY ~= "off"

---------------------------------------------------------------- interrupteurs et modules
setFeature("LockDuelIntro", ON)
setFeature("LockDuelIntroDev", false)
setFeature("ShopLock", true)
setFeature("LockTrapGame", true)
setFeature("LockTrapGameDev", false)
for _, name in { "OwnerWindowExit", "LockChase", "LongLockFactor", "LockPlusFive", "ShopLockFloorButton", "ShopGlassThrow", "LockShopServerRange", "ShopInsideBackWall", "BeginnerRobShield" } do
	both(name, false)
end
for _, name in { "LockBrokenDoor", "LockNoCooldown", "LockNoGap", "ShopGlassExitThrough", "ShopGlassRebuildWithInside", "LockExitNoReentry", "BatFreePvP", "SafeZoneBat", "SafeHitInPlace" } do
	both(name, true)
end
both("BatServerRewind", PLAY == "voleur") -- les deux recharges de la batte : cumulée (voleur), simple (les autres)

SOURCES["stub/TelemetryService"] = [==[
local TelemetryService = {}
function TelemetryService.LogEconomy() end
function TelemetryService.LogEvent() end
return TelemetryService
]==]
SOURCES["stub/MonetizationService"] = [==[
local MonetizationService = {}
function MonetizationService.HasPass(player, key)
	return false
end
return MonetizationService
]==]
moduleScript(SERVICES, "TelemetryService", "stub/TelemetryService")
moduleScript(SERVICES, "MonetizationService", "stub/MonetizationService")
for _, name in { "SkillTreeService", "GlassThrowService", "LockTrapService" } do
	moduleScript(SERVICES, name, `server/Services/{name}.luau`)
end
moduleScript(folder(SERVICES, "PvP"), "BatRewind", "server/Services/PvP/BatRewind.luau")
moduleScript(CONTROLLERS, "LockTrapController", "client/Controllers/LockTrapController.luau")
moduleScript(CONTROLLERS, "LockDuelController", DUEL)
moduleScript(CONTROLLERS:FindFirstChild("UI"), "HudMask", "client/Controllers/UI/HudMask.luau")
moduleScript(CONTROLLERS:FindFirstChild("UI"), "DuelBandes", "client/Controllers/UI/DuelBandes.luau")

-- Faux Roblox d'a32 complété : groupes de collision (GlassThrowService), somme de deux UDim2 (module de Clément), état de
-- chargement d'une image, GuiService (effets réduits de Roblox).
SOURCES["stub/Services"] = [==[
return { Physics = game:GetService("PhysicsService"), Content = game:GetService("ContentProvider") }
]==]
local fake = requireModule(moduleScript(folder(ServerScriptService, "BancAide"), "Services", "stub/Services"), "server")
fake.Physics.GetRegisteredCollisionGroups = function()
	local list = {}
	for name in COLLISION_GROUPS do
		table.insert(list, { name = name })
	end
	return list
end
fake.Physics.CollisionGroupsAreCollidable = function(_, a, b)
	return COLLIDABLE[a .. "|" .. b] ~= false
end
IMAGE_READY = true
fake.Content.GetAssetFetchStatus = function(_, id)
	return if IMAGE_READY and id == "rbxassetid://129350090806521" then "Enum.AssetFetchStatus.Success" else "Enum.AssetFetchStatus.None"
end
getmetatable(UDim2.new(0, 0, 0, 0)).__add = function(a, b)
	return UDim2.new(a.X.Scale + b.X.Scale, a.X.Offset + b.X.Offset, a.Y.Scale + b.Y.Scale, a.Y.Offset + b.Y.Offset)
end
GUI_SERVICE = { ReducedMotionEnabled = false }
SOURCES[DUEL] = "local vraiJeu = game\nlocal game = { GetService = function(_, name) return if name == \"GuiService\" then GUI_SERVICE else vraiJeu:GetService(name) end }\n" .. SOURCES[DUEL]
CAMERA.ViewportSize = Vector2.new(844, 390)
make("Tool", { Name = "TOOL_Batte", Grip = CFrame.identity }, folder(ASSETS, "Tools"))
make("Part", { Name = "Handle", Size = Vector3.new(1, 5, 1), Color = Color3.fromRGB(1, 2, 3) }, ASSETS.Tools.TOOL_Batte)

startServer()
local SERVER_HANDLERS = #HEARTBEAT.handlers
local SkillTreeService = serverModule("SkillTreeService")
local LockTrapService = serverModule("LockTrapService")
local ShopInside = sharedModule("ShopInside")
WindowService.GetPlotRegen = function()
	return 0
end

local ada = join("Ada", victimProfile())
local eve = join("Eve", newProfile())
local bob = join("Bob", newProfile())
local dan = join("Dan", newProfile())
local fay = join("Fay", newProfile())
advance(1.2)

local plot = shopOf(ada)
local id = windowIdOf(plot)
local S = refsOfShop(plot)
local bounds = plot:FindFirstChild("Bounds")
local function P(x, y, z)
	return S.origin * Vector3.new(x, y, z)
end
local FRONT = S.front -- vers la rue

---------------------------------------------------------------- écran de Clément, aux places lues dans la place DEV (v2963)
local function U(x, y)
	return UDim2.new(0, x, 0, y)
end
local function duelScreen(parent)
	local screen = make("ScreenGui", { Name = "UI_LockDuel", Enabled = false, DisplayOrder = 90, ResetOnSpawn = false })
	make("Frame", { Name = "Dim", Position = U(0, 0), Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 0.26, Active = false }, screen)
	local stage = make("Frame", { Name = "Stage", Position = UDim2.new(0.5, 0, 0.5, 0), Size = U(844, 390), Active = false }, screen)
	make("UIScale", { Name = "Fit", Scale = 1 }, stage)
	local bands = make("Frame", { Name = "Bands", Position = UDim2.new(0.5, 0, 0.5, 0), Size = U(844, 390) }, stage)
	local function band(name, y, lines)
		local b = make("Frame", { Name = name, Position = UDim2.new(0.5, 0, 0.5, y), Size = U(1600, 154) }, bands)
		local speed = make("Frame", { Name = "Speed", Position = U(0, 0), Size = U(1600, 154) }, b)
		for i, x in lines do
			make("Frame", { Name = `Line_{i}`, Position = U(x, 40 + 12 * i), Size = U(200, 6) }, speed)
		end
		return b
	end
	local function fighter(b, name, x, y, w, h, textW, textSize, role)
		local on = name == "Owner" or name == "Thief_1"
		local g = make("Frame", { Name = name, Position = U(800, 10), Size = U(0, 0), Visible = on }, b)
		make("ViewportFrame", { Name = "Portrait", Position = U(x, y), Size = U(w, h) }, g)
		local text = make("Frame", { Name = name .. "_Text", Position = U(800, 10), Size = U(0, 0), Visible = on }, b)
		for _, label in { "PlayerNameShadow", "PlayerName" } do
			make("TextLabel", { Name = label, Text = name, TextSize = textSize, Position = U(-160, 64), Size = U(textW, 55) }, text)
		end
		if role then
			for _, label in { "RoleShadow", "Role" } do
				make("TextLabel", { Name = label, Text = role, TextSize = 25, Position = U(-140, 50), Size = U(200, 33) }, text)
			end
		end
	end
	local top = band("OwnerBand", -162, { 945, 1078, 995, 961, 908 })
	local low = band("ThiefBand", -10, { 180, 401, 180, 180, 438, 1158, 1171, 1178 })
	fighter(top, "Owner", -430, -275, 325, 267, 420, 60, "OWNER")
	fighter(low, "Thief_1", 30, -150, 400, 284, 245, 42, "THIEF")
	fighter(low, "Thief_2", 52, -72, 156, 160, 245, 20)
	fighter(low, "Thief_3", 296, -46, 140, 136, 245, 20)
	fighter(low, "Thief_4", 110, -110, 140, 150, 245, 20)
	fighter(low, "Thief_5", 230, -110, 140, 150, 245, 20)
	local versus = make("ImageLabel", { Name = "Versus", Image = "rbxassetid://129350090806521", IsLoaded = false, Position = U(424, 197), Size = U(171, 126) }, stage)
	make("TextLabel", { Name = "VersusText", Text = "VS", Visible = false, Size = UDim2.new(1, 0, 1, 0) }, versus)
	screen.Parent = parent
	return screen
end
-- Un personnage R15 complet (os et attaches), reconnaissable à la couleur de son torse, avec une coiffe et un objet tenu.
local BODY = {
	UpperTorso = { { "WaistRigAttachment", 0, -0.8 }, { "NeckRigAttachment", 0, 0.8 }, { "RightShoulderRigAttachment", 1, 0.56 }, { "LeftShoulderRigAttachment", -1, 0.56 } },
	LowerTorso = { { "WaistRigAttachment", 0, 0.2 } },
	RightUpperArm = { { "RightShoulderRigAttachment", -0.5, 0.39 }, { "RightElbowRigAttachment", 0, -0.33 } },
	RightLowerArm = { { "RightElbowRigAttachment", 0, 0.26 }, { "RightWristRigAttachment", 0, -0.5 } },
	RightHand = { { "RightWristRigAttachment", 0, 0.125 } },
	LeftUpperArm = { { "LeftShoulderRigAttachment", 0.5, 0.39 }, { "LeftElbowRigAttachment", 0, -0.33 } },
	LeftLowerArm = { { "LeftElbowRigAttachment", 0, 0.26 }, { "LeftWristRigAttachment", 0, -0.5 } },
	LeftHand = { { "LeftWristRigAttachment", 0, 0.125 } },
}
local function dress(player, color)
	local character = player.Character
	local head = character:FindFirstChild("Head")
	make("Attachment", { Name = "NeckRigAttachment", CFrame = CFrame.new(0, -0.6, 0) }, head)
	make("Attachment", { Name = "HatAttachment", CFrame = CFrame.new(0, 0.6, 0) }, head)
	for name, joints in BODY do
		local part = make("Part", { Name = name, Size = Vector3.new(1, 1, 1), Color = color, CanCollide = false, CFrame = rootOf(player).CFrame }, character)
		for _, joint in joints do
			make("Attachment", { Name = joint[1], CFrame = CFrame.new(joint[2], joint[3], 0) }, part)
		end
	end
	local hat = make("Accessory", { Name = "Hat" }, character)
	local handle = make("Part", { Name = "Handle", Size = Vector3.new(1, 1, 1), Color = Color3.fromRGB(9, 8, 7), CanCollide = false }, hat)
	make("Attachment", { Name = "HatAttachment", CFrame = CFrame.new(0, -0.3, 0) }, handle)
end
local EVE_COLOR = Color3.fromRGB(12, 34, 56)

---------------------------------------------------------------- aides
local VIEWER = if PLAY == "trois" then ada elseif PLAY == "renfort" then bob else eve
local gui = VIEWER.PlayerGui
local Rendu, Counter, Duel, Mask
local function startViewer(withScreen)
	if withScreen then
		duelScreen(gui)
	end
	startClient(VIEWER)
	Counter = clientModule("LockTrapController")
	Duel = clientModule("LockDuelController")
	Rendu = requireModule(CONTROLLERS.UI:FindFirstChild("DuelBandes"), "client")
	Mask = requireModule(CONTROLLERS.UI:FindFirstChild("HudMask"), "client")
	advance(0.5)
end
local function serverNow()
	return Workspace:GetServerTimeNow()
end
local function advanceUntil(t)
	if t > serverNow() then
		advance(t - serverNow())
	end
end
local function lock(seconds)
	local ok, reason = SkillTreeService.LockFor(ada, seconds)
	assert(ok, tostring(reason))
	return serverNow()
end
local function unlock()
	plot:SetAttribute("LockedUntil", nil)
	advance(0.1)
end
local function stateOf(player)
	return player:GetAttribute("LockTrapState"), player:GetAttribute("LockTrapEndsAt")
end
local function isInside(player)
	local root = rootOf(player)
	return root ~= nil and ShopInside.Contains(plot, bounds, root.Position)
end
local function duels(player)
	return remotes("LockDuel", function(e)
		return player == nil or e.to == player
	end)
end
local function copyOf()
	return gui:FindFirstChild("LockDuelPlay")
end
local function open()
	local copy = copyOf()
	return copy ~= nil and copy.Enabled == true
end
local function counterText()
	return Counter.GetState().Text
end
local function enter(player, position)
	if not WindowService.IsBroken(id) then
		assert(breakDoor(player, plot, 400), `{player.Name} n'a pas cassé la porte`)
	end
	moveTo(player, position)
end
local function grab(player, slot)
	standBy(player, plot, slot)
	local index = plot:GetAttribute("PlotIndex")
	fireAs(player, "StealItem", index, slot, "Begin")
	advance(1.0)
	fireAs(player, "StealItem", index, slot, "End")
	flush()
	return CarryService.IsCarrying(player)
end
local function holdBat(player)
	local bat = batOf(player) or giveBat(player)
	bat.Parent = player.Character
	return bat
end
-- `hitter` se tourne vers `target` et frappe (vrai remote SwingBat). Rend vrai si le coup a compté chez la cible.
local function swing(hitter, target)
	local from, to = rootOf(hitter).Position, rootOf(target).Position
	moveTo(hitter, from, Vector3.new(to.X - from.X, 0, to.Z - from.Z))
	target:SetAttribute("BatPush", nil)
	local stunned = target:GetAttribute("BatStun")
	fireAs(hitter, "SwingBat")
	flush()
	return target:GetAttribute("BatPush") ~= nil or (stunned == nil and target:GetAttribute("BatStun") ~= nil)
end
local function near2(a, b)
	return type(a) == "number" and math.abs(a - b) < 0.02
end
local function partsIn(viewport)
	local list = {}
	for _, d in viewport:GetDescendants() do
		if d:IsA("BasePart") then
			table.insert(list, d)
		end
	end
	return list
end
local function hasColor(viewport, color)
	for _, part in partsIn(viewport) do
		if part.Color == color then
			return true
		end
	end
	return false
end

if PLAY == "voleur" or PLAY == "avant" then
	section("Eve, dans la boutique d'Ada, porte sa Canette de soda ; Ada verrouille à côté d'elle")
	dress(eve, EVE_COLOR)
	startViewer(true)
	local original = gui:FindFirstChild("UI_LockDuel")
	enter(eve, S.center)
	advance(0.3)
	check(grab(eve, 1) == true, "Eve tient l'objet d'Ada")
	moveTo(eve, P(0, 3, 4))
	moveTo(ada, P(0, 3, 0))
	holdBat(ada)
	advance(0.3)
	local calls = #SERVER_CALLS
	local cameraFrame = CAMERA.CFrame
	local t0 = lock(600)
	advance(0.05)
	local list = duels()
	check(#list == 2 and #duels(eve) == 1 and #duels(ada) == 1, `un message à Eve, un à Ada, personne d'autre ({#list})`)
	local args = duels(eve)[1].args
	local S0 = args[3]
	check(args[2] == ada.UserId and args[4] == eve.UserId and args[5] == nil, "propriétaire Ada, un seul voleur : Eve")
	check(S0 - t0 >= 0.29 and S0 - t0 <= 0.35, `ouverture 0,3 s après le verrou ({S0 - t0})`)
	local state, endsAt = stateOf(eve)
	check(state == "Trapped" and near2(endsAt - S0, 16.3), `fin du piège 1,3 + 15 s après l'ouverture ({endsAt and endsAt - S0})`)
	check(stateOf(ada) == "Hunt" and near2(select(2, stateOf(ada)) - S0, 16.3), "Ada : « Hunt », même fin")
	check(not open() and counterText() == nil, "avant l'ouverture : ni écran, ni compteur")
	if PLAY == "avant" then
		section("un coup avant l'ouverture compte, comme avant le verrou")
		check(swing(ada, eve) == true and not CarryService.IsCarrying(eve), "Ada frappe Eve 0,2 s avant l'ouverture : l'objet revient")
		advanceUntil(S0 + 0.3)
		check(not open() and stateOf(eve) == nil and #duels() == 2, "Eve sortie : son écran ne s'ouvre pas")
	else
		advanceUntil(S0 + 0.05)
		check(open() and original.Enabled == false, "l'écran s'ouvre à l'heure, sur une copie ; l'original reste éteint")
		local place = rootOf(eve).Position
		section("pendant l'écran : le coup « Defend » (l'objet du propriétaire en main) est refusé")
		advanceUntil(S0 + 0.1)
		check(LockTrapService.InDuel(eve) and LockTrapService.InDuel(ada) and not LockTrapService.InDuel(bob), "Eve et Ada en duel, pas Bob")
		check(swing(ada, eve) == false, "Ada frappe Eve : refusé")
		check(CarryService.IsCarrying(eve) and eve:GetAttribute("BatStun") == nil, "Eve garde l'objet, pas étourdie")
		check(BatService.BotSwing(plot, rootOf(ada), eve, bounds) == false, "même un coup sans joueur (bot) est refusé")
		local bobDoor = windowIdOf(shopOf(bob))
		check(WindowService.CanBeHit(ada, bobDoor) == false and WindowService.CanBeHit(fay, bobDoor) == true, "vitre de Bob : Ada ne la frappe pas, Fay (hors du duel) oui")
		section("ce que montre l'écran")
		advanceUntil(S0 + 0.7)
		local copy = copyOf()
		local bands = copy.Stage.Bands
		check(copy.Enabled and copy.DisplayOrder == 90 and counterText() == nil and gui:FindFirstChild("LockTrapV0") == nil, "l'écran seul, pas de compteur dessous")
		check(bands.OwnerBand.Owner_Text.PlayerName.Text == "Ada" and bands.OwnerBand.Owner_Text.PlayerNameShadow.Text == "Ada", "à gauche : Ada")
		check(bands.ThiefBand.Thief_1_Text.PlayerName.Text == "Eve" and bands.ThiefBand.Thief_1_Text.Role.Text == "THIEF", "à droite : Eve, « THIEF »")
		check(bands.ThiefBand.Thief_1.Visible and not bands.ThiefBand.Thief_2.Visible, "un seul voleur montré")
		check(bands.OwnerBand.Position == UDim2.new(0.5, 0, 0.5, -162) and bands.ThiefBand.Position == UDim2.new(0.5, 0, 0.5, -10), "les deux bandes sont en place")
		check(copy.Stage.Versus.Visible and copy.Stage.Versus.Size == U(171, 126), "VS à sa taille")
		check(copy.Stage.Versus.VersusText.Visible == false, "image du VS en mémoire : pas de texte de secours")
		local thief, owner = bands.ThiefBand.Thief_1.Portrait, bands.OwnerBand.Owner.Portrait
		check(hasColor(thief, EVE_COLOR) and hasColor(thief, Color3.fromRGB(9, 8, 7)), "vrai avatar d'Eve : son torse et sa coiffe")
		check(hasColor(thief, Color3.fromRGB(1, 2, 3)), "Eve, sans arme en main, tient la batte de base")
		check(#partsIn(owner) > 8 and hasColor(owner, Color3.fromHex("1F6FE0")), "Ada, personnage incomplet : le bonhomme en blocs bleu du module")
		local active = 0
		for _, d in copy:GetDescendants() do
			if d.Active == true or d:IsA("GuiButton") then
				active += 1
			end
		end
		check(active == 0, "rien n'y capte un toucher")
		section("à la fin de l'écran, les coups comptent de nouveau, tout de suite")
		advanceUntil(S0 + 1.24)
		check(open(), "à 1,24 s : encore ouvert")
		check(swing(ada, eve) == false and CarryService.IsCarrying(eve) and rootOf(eve).Position == place, "à 1,24 s : coup encore refusé, Eve n'a pas bougé")
		advanceUntil(S0 + 1.34)
		check(not open() and copyOf() == nil and original.Enabled == false, "à 1,34 s : écran fermé, copie retirée")
		check(counterText() == "Locked in! Escape in 15 s", `compteur entier dès la fin (« {counterText()} »)`)
		check(not LockTrapService.InDuel(eve) and WindowService.CanBeHit(ada, bobDoor) == true, "plus de pause")
		check(swing(ada, eve) == true, "à 1,34 s : le coup porte, 0,1 s après le coup refusé (recharge rendue)")
		check(not CarryService.IsCarrying(eve) and DataService.Get(ada).Display["1"] == "v-soda", "l'objet revient chez Ada")
		advance(0.3)
		check(not isInside(eve) and stateOf(eve) == nil and stateOf(ada) == nil, "Eve sortie : piège fini, comme avant")
		check(swing(ada, eve) == false, "0,4 s après un coup qui a porté : recharge normale")
		check(CAMERA.CFrame == cameraFrame and humanoidOf(eve).WalkSpeed ~= nil, "caméra pas touchée")
		local sent = 0
		for i = calls + 1, #SERVER_CALLS do
			if SERVER_CALLS[i].from == nil then
				sent += 1
			end
		end
		check(sent == 0, "le client n'a rien envoyé")

		section("second duel dans la même partie : écran complet, chrono complet")
		unlock()
		advance(61) -- fin de l'interdiction de voler cette boutique
		moveTo(ada, P(0, 3, -20))
		moveTo(eve, P(0, 3, 4))
		lock(600)
		advance(0.05)
		check(#duels(eve) == 2 and #duels(ada) == 2 and duels(eve)[2].args[1] ~= args[1], "un nouvel écran, un nouveau numéro")
		S0 = duels(eve)[2].args[3]
		advanceUntil(S0 + 0.7)
		copy = copyOf()
		check(open() and copy.Stage.Versus.Size == U(171, 126) and copy.Stage.Versus.Visible, "second duel : VS à sa taille")
		check(copy.Dim.BackgroundTransparency == 0.26, "second duel : même voile")
		check(original.Stage.Versus.Size == U(171, 126) and original.Stage.Bands.OwnerBand.Speed.Line_1.Position == U(945, 52), "l'original n'a jamais bougé")
		advanceUntil(S0 + 1.3 + 14.9)
		check(stateOf(eve) == "Trapped" and stateOf(ada) == "Hunt", "14,9 s après l'écran : toujours enfermée")
		check(counterText() == "Locked in! Escape in 1 s", `compteur : « {counterText()} »`)
		advanceUntil(S0 + 1.3 + 15.1)
		check(stateOf(eve) == "Escape" and stateOf(ada) == "Escaping", "15,1 s après l'écran : elle peut sortir")
		check(#duels() == 4, "aucun autre message")
	end
elseif PLAY == "trois" then
	section("Bob, Dan et Eve dans la boutique d'Ada")
	fakeScreen(gui, false)
	make("ScreenGui", { Name = "UI_Intruders", Enabled = true }, gui)
	startViewer(true)
	local gus = join("Gus", newProfile()) -- sixième joueur, sans boutique
	enter(eve, P(0, 3, 24))
	moveTo(bob, P(0, 3, 5))
	moveTo(dan, P(0, 3, -14))
	moveTo(ada, P(0, 3, 0))
	for _, player in { ada, bob, dan, eve, fay, gus } do
		holdBat(player)
	end
	moveTo(fay, P(50, 3, -60))
	moveTo(gus, P(50, 3, -56))
	advance(0.5)
	local alert = gui:FindFirstChild("UI_TheftAlert")
	check(alert.Enabled == true, "alerte d'intrusion affichée chez Ada")
	lock(600)
	advance(0.05)
	check(#duels() == 4 and #duels(ada) == 1 and #duels(eve) == 1 and #duels(bob) == 1 and #duels(dan) == 1, `un message à chacun des quatre ({#duels()})`)
	local args = duels(ada)[1].args
	check(args[4] == bob.UserId and args[5] == dan.UserId and args[6] == eve.UserId and args[7] == nil, "voleurs du plus proche d'Ada au plus loin : Bob, Dan, Eve")
	check(duels(eve)[1].args[1] == args[1] and duels(eve)[1].args[3] == args[3], "même duel, même heure pour tous")
	local S0 = args[3]

	section("écran d'Ada")
	advanceUntil(S0 + 0.5)
	local low = copyOf().Stage.Bands.ThiefBand
	check(low.Thief_1_Text.PlayerName.Text == "Bob" and low.Thief_2_Text.PlayerName.Text == "Dan" and low.Thief_3_Text.PlayerName.Text == "Eve", "Bob en grand, puis Dan et Eve")
	check(low.Thief_1_Text.Role.Text == "THIEVES" and low.Thief_3.Visible and not low.Thief_4.Visible and not low.Thief_5.Visible, "« THIEVES », trois portraits")
	check(alert.Enabled == false and gui.UI_Intruders.Enabled == false, "alerte et pastilles cachées pendant l'écran")

	section("un quatrième entre pendant l'écran")
	moveTo(fay, P(0, 3, 20)) -- à 4 studs d'Eve
	check(swing(fay, eve) == false, "Fay, hors du duel, frappe Eve : refusé (Eve ne voit rien venir)")
	advance(0.2)
	check(#duels() == 4 and stateOf(fay) == nil and LockTrapService.GetState(fay) == nil and not LockTrapService.InDuel(fay), "Fay : ni message, ni piège, ni pause")
	check(not isInside(fay), "Fay ressortie devant la porte, comme avant")

	section("coups pendant l'écran")
	moveTo(fay, P(50, 3, -60))
	check(swing(fay, gus) == true, "Fay frappe Gus dehors : le coup compte, comme avant")
	check(swing(ada, bob) == false and isInside(bob), "propriétaire sur voleur : refusé")
	check(swing(bob, ada) == false, "voleur sur propriétaire : refusé")
	moveTo(gus, P(0, 3, 28))
	check(swing(eve, gus) == false, "voleur en duel sur un joueur hors du duel : refusé")
	moveTo(gus, P(50, 3, -56))

	section("Bob meurt pendant l'écran")
	advanceUntil(S0 + 0.95)
	kill(bob)
	advance(0.07)
	check(LockTrapService.GetState(bob) == nil and not LockTrapService.InDuel(bob), "Bob : plus de piège, plus de pause")
	check(open() and LockTrapService.InDuel(ada) and LockTrapService.InDuel(dan), "les autres continuent leur duel")

	section("fin de l'écran, puis 15 s")
	moveTo(gus, P(0, 3, 28))
	advanceUntil(S0 + 1.27)
	moveTo(ada, P(0, 3, 20))
	check(swing(ada, eve) == false, "Ada frappe Eve à 1,27 s : refusé")
	advanceUntil(S0 + 1.34)
	check(not open() and copyOf() == nil and not Duel.IsBusy(), "écran fermé")
	check(alert.Enabled == true and gui.UI_Intruders.Enabled == true and not Mask.IsActive("LockDuel"), "alerte et pastilles rendues")
	check(counterText() == "You have 15 s to hit the thieves in your shop!", `compteur d'Ada : « {counterText()} »`)
	check(swing(eve, ada) == true, "Eve frappe Ada à 1,34 s : le coup compte")
	check(swing(ada, eve) == true, "Ada frappe Eve à 1,34 s, 0,07 s après le coup refusé : le coup compte")
	advance(0.3)
	check(not isInside(eve) and stateOf(eve) == nil, "Eve sortie de la boutique, comme avant")
	check(stateOf(dan) == "Trapped" and stateOf(ada) == "Hunt", "Dan toujours enfermé")
	advanceUntil(S0 + 1.3 + 14.9)
	check(stateOf(dan) == "Trapped", "14,9 s après l'écran : Dan enfermé")
	advanceUntil(S0 + 1.3 + 15.1)
	check(stateOf(dan) == "Escape" and stateOf(ada) == "Escaping", "15,1 s après l'écran : Dan peut sortir")

	section("verrou relancé sur Dan, déjà enfermé : pas de second écran")
	unlock()
	lock(600)
	advance(2)
	check(#duels() == 4 and copyOf() == nil and stateOf(dan) == "Escape", "aucun message, Dan garde sa sortie")
elseif PLAY == "renfort" then
	section("Eve enfermée ; Bob l'est à son tour pendant le décompte")
	startViewer(true)
	enter(eve, P(0, 3, 12))
	holdBat(ada)
	moveTo(ada, P(0, 3, 0))
	advance(0.3)
	lock(600)
	advance(4)
	local eveEnds = select(2, stateOf(eve))
	check(#duels() == 2 and stateOf(eve) == "Trapped" and #duels(bob) == 0, "premier duel : Eve et Ada")
	unlock()
	moveTo(bob, P(0, 3, 5))
	make("Part", { Name = "Handle", Color = Color3.fromRGB(4, 5, 6) }, make("Tool", { Name = "Canape", Grip = CFrame.identity }, bob.Character)) -- objet tenu en main
	lock(600)
	advance(0.05)
	check(#duels(bob) == 1, "Bob reçoit son écran")
	check(#duels(eve) == 1 and #duels(ada) == 1, "ni Eve ni Ada, dont le décompte court, n'en revoient un")
	local args = duels(bob)[1].args
	check(args[4] == bob.UserId and args[5] == eve.UserId and args[6] == nil, "l'écran de Bob montre toute l'équipe : Bob et Eve")
	local S0 = args[3]
	check(near2(select(2, stateOf(bob)) - S0, 16.3) and select(2, stateOf(eve)) == eveEnds, "chrono de Bob après son écran ; celui d'Eve ne bouge pas")
	advanceUntil(S0 + 0.4)
	check(open() and copyOf().Stage.Bands.ThiefBand.Thief_2.Visible, "écran ouvert chez Bob")
	local portrait = copyOf().Stage.Bands.ThiefBand.Thief_1.Portrait
	check(hasColor(portrait, Color3.fromRGB(1, 2, 3)) and not hasColor(portrait, Color3.fromRGB(4, 5, 6)), "Bob montré avec la batte, pas avec l'objet qu'il a en main")
	check(LockTrapService.InDuel(bob) and not LockTrapService.InDuel(ada) and not LockTrapService.InDuel(eve), "seul Bob est en pause")
	check(swing(ada, bob) == false, "Ada frappe Bob : refusé")
	moveTo(ada, P(0, 3, 16))
	check(swing(ada, eve) == true, "Ada frappe Eve, qui n'a pas d'écran : le coup compte, recharge rendue par le refus")
	advanceUntil(S0 + 1.4)
	check(not open() and counterText() == "Locked in! Escape in 15 s", "Bob : écran fini, 15 s entières")
elseif PLAY == "arrets" then
	startViewer(false)
	-- Un piège neuf pour Eve ; rend l'heure d'ouverture de l'écran.
	local function trap()
		plot:SetAttribute("LockedUntil", nil)
		if humanoidOf(eve) == nil or humanoidOf(eve).Health <= 0 then
			spawnCharacter(eve, S.outside)
		end
		moveTo(eve, S.outside)
		advance(0.4)
		local before = #duels(eve)
		moveTo(eve, S.center)
		lock(600)
		advance(0.05)
		assert(#duels(eve) == before + 1, "piège pas posé")
		return duels(eve)[before + 1].args[3]
	end
	local function clean(why)
		check(copyOf() == nil and not Duel.IsBusy() and not Mask.IsActive("LockDuel"), `{why} : copie, masque et suivi retirés`)
	end
	moveTo(ada, P(0, 3, -20))
	section("écran absent de la place")
	local S0 = trap()
	advance(0.1)
	clean("écran absent")
	check(counterText() == "Locked in! Escape in 15 s", `compteur tout de suite, jamais plus de 15 (« {counterText()} »)`)
	check(LockTrapService.InDuel(eve) == false and stateOf(eve) == "Trapped", "le piège continue")
	advanceUntil(S0 + 1.3 + 15.1)
	check(stateOf(eve) == "Escape", "puis elle peut sortir")
	duelScreen(gui)

	section("mort pendant l'écran")
	S0 = trap()
	advanceUntil(S0 + 0.5)
	check(open(), "ouvert")
	-- Son état met un aller-retour à partir : la mort seule doit suffire (état remis entre le passage du serveur et celui du client).
	local late = HEARTBEAT:Connect(function()
		eve:SetAttribute("LockTrapState", "Trapped")
	end)
	table.insert(HEARTBEAT.handlers, SERVER_HANDLERS + 1, table.remove(HEARTBEAT.handlers))
	humanoidOf(eve).Health = 0
	advance(0.05)
	check(not open() and stateOf(eve) == "Trapped", "fermé à l'image suivante, sans attendre le serveur")
	late:Disconnect()
	clean("mort")
	advance(0.2)
	check(LockTrapService.GetState(eve) == nil, "piège fini, comme avant")

	section("sortie de la boutique pendant l'écran")
	S0 = trap()
	advanceUntil(S0 + 0.5)
	moveTo(eve, S.outside)
	advance(0.1)
	check(not open() and stateOf(eve) == nil and not LockTrapService.InDuel(ada), "écran fermé, plus de pause pour Ada non plus")
	clean("sortie")

	section("verrou retiré pendant l'écran")
	S0 = trap()
	advanceUntil(S0 + 0.5)
	plot:SetAttribute("LockedUntil", nil)
	moveTo(eve, S.center)
	advance(0.1)
	check(not open() and stateOf(eve) == nil, "écran fermé")
	check(not LockTrapService.InDuel(eve) and not LockTrapService.InDuel(ada), "plus de pause : les coups comptent")
	clean("verrou retiré")

	section("effets réduits : image fixe de 0,9 s")
	for pass, how in { "VFX coupés", "Réduire les mouvements" } do
		eve:SetAttribute("VfxEnabled", if pass == 1 then false else nil)
		GUI_SERVICE.ReducedMotionEnabled = pass == 2
		S0 = trap()
		advanceUntil(S0 + 0.04)
		check(open() and copyOf().Stage.Bands.OwnerBand.Position == UDim2.new(0.5, 0, 0.5, -162), `{how} : les bandes sont déjà en place à 0,04 s`)
		advanceUntil(S0 + 0.85)
		check(open(), `{how} : encore là à 0,85 s`)
		advanceUntil(S0 + 0.95)
		check(not open() and counterText() == "Locked in! Escape in 15 s", `{how} : fini à 0,95 s, compteur à 15 (« {counterText()} »)`)
		check(LockTrapService.InDuel(eve), `{how} : au serveur, la pause va jusqu'au bout, pareille pour tous`)
	end
	eve:SetAttribute("VfxEnabled", nil)
	GUI_SERVICE.ReducedMotionEnabled = false

	section("tremblement")
	local function shaken()
		S0 = trap()
		advanceUntil(S0 + 0.2)
		local moved = false
		while serverNow() < S0 + 0.5 do
			advance(1 / 30)
			moved = moved or copyOf().Stage.Position ~= UDim2.new(0.5, 0, 0.5, 0)
		end
		return moved
	end
	check(shaken() == true, "réglage Shake allumé : l'écran tremble")
	eve:SetAttribute("CamShake", false)
	check(shaken() == false, "réglage Shake coupé : il ne tremble pas")
	eve:SetAttribute("CamShake", nil)

	section("la taille de l'écran change en route")
	S0 = trap()
	advanceUntil(S0 + 0.4)
	check(copyOf().Stage.Fit.Scale == 1, "844 × 390 : échelle 1")
	CAMERA.ViewportSize = Vector2.new(1688, 780)
	advance(0.07)
	check(copyOf().Stage.Fit.Scale == 2, "1688 × 780 : échelle 2")
	CAMERA.ViewportSize = Vector2.new(844, 390)

	section("avatars longs à préparer")
	local prepare = Rendu.preparer
	Rendu.BUDGET = -1 -- le module rend la main après chaque pièce : une image chacune
	S0 = trap()
	advanceUntil(S0 + 0.3)
	check(not open() and counterText() == nil, "préparation en cours à 0,3 s : ni écran, ni compteur")
	advanceUntil(S0 + 0.6)
	check(open(), "prête avec moins de 0,5 s de retard : l'écran prend le duel en route")
	advanceUntil(S0 + 1.34)
	check(not open(), "et finit à l'heure")
	Rendu.preparer = function(...)
		taskLib.wait(0.4)
		return prepare(...)
	end
	S0 = trap()
	advanceUntil(S0 + 0.4)
	check(not open() and copyOf() ~= nil and counterText() == nil, "encore en préparation à 0,4 s")
	advanceUntil(S0 + 0.56)
	check(not Duel.IsBusy() and counterText() == "Locked in! Escape in 15 s", "à 0,56 s : pas d'écran, le compteur")
	advance(6)
	check(copyOf() == nil, "la préparation finie, sa copie est retirée")
	Rendu.BUDGET = 0.003

	section("module en erreur")
	Rendu.preparer = function()
		error("essai du banc")
	end
	S0 = trap()
	advance(0.25)
	clean("erreur à la préparation")
	check(counterText() == "Locked in! Escape in 15 s" and stateOf(eve) == "Trapped", "le compteur et le piège continuent")
	Rendu.preparer = function(...)
		local play = prepare(...)
		play.poser = function()
			error("essai du banc")
		end
		return play
	end
	S0 = trap()
	advanceUntil(S0 + 0.1)
	clean("erreur à l'affichage")
	Rendu.preparer = prepare

	section("message en retard, message en double, joueur parti")
	local remote = ReplicatedStorage.Remotes:FindFirstChild("LockDuel")
	advance(2)
	remote:FireClient(eve, 9001, ada.UserId, serverNow() - 0.6, eve.UserId)
	advance(0.05)
	check(not Duel.IsBusy() and copyOf() == nil, "0,6 s de retard : pas d'écran")
	remote:FireClient(eve, 9002, 424242, serverNow() + 0.2, eve.UserId)
	advance(0.05)
	check(not Duel.IsBusy(), "propriétaire introuvable : pas d'écran")
	S0 = trap()
	advanceUntil(S0 + 0.3)
	local copy = copyOf()
	local e = duels(eve)[#duels(eve)]
	remote:FireClient(eve, table.unpack(e.args, 1, e.args.n))
	advance(0.05)
	check(open() and copyOf() == copy, "le même message deux fois : l'écran en cours continue")

	section("le propriétaire part pendant l'écran")
	S0 = trap()
	advanceUntil(S0 + 0.5)
	check(open(), "ouvert")
	leave(ada)
	advance(0.1)
	check(not open() and stateOf(eve) == nil and LockTrapService.GetState(eve) == nil, "écran fermé, piège fini")
	clean("propriétaire parti")
else
	section("interrupteur coupé : le piège d'avant")
	startViewer(true)
	enter(eve, P(0, 3, 4))
	moveTo(ada, P(0, 3, 0))
	holdBat(ada)
	advance(0.3)
	local t0 = lock(600)
	advance(0.25)
	check(#duels() == 0 and copyOf() == nil and not Duel.IsBusy(), "aucun message, aucun écran")
	local state, endsAt = stateOf(eve)
	check(state == "Trapped" and math.abs(endsAt - t0 - 15) < 0.05, `fin du piège 15 s après le verrou ({endsAt and endsAt - t0})`)
	check(counterText() == "Locked in! Escape in 15 s", "compteur tout de suite")
	check(not LockTrapService.InDuel(eve) and not LockTrapService.InDuel(ada), "aucune pause")
	advanceUntil(t0 + 0.6)
	check(swing(ada, eve) == true, "Ada frappe Eve 0,6 s après le verrou : le coup compte")
	advance(0.3)
	check(not isInside(eve), "Eve sortie, comme avant")
	unlock()
	advance(61)
	moveTo(ada, P(0, 3, -20))
	moveTo(eve, P(0, 3, 4))
	t0 = lock(600)
	advanceUntil(t0 + 14.9)
	check(stateOf(eve) == "Trapped", "à 14,9 s : enfermée")
	advanceUntil(t0 + 15.1)
	check(stateOf(eve) == "Escape", "à 15,1 s : elle peut sortir")
end

section("sortie")
check(not logHas("tick :", "WARN"), "aucune erreur dans les boucles des services")
check(not logHas("[LockTrapService]", "WARN"), "aucune erreur dans LockTrapService")
check(not logHas("[LockTrapController]", "WARN"), "aucune erreur dans LockTrapController")
check(logCount("[LockDuelController]", "WARN") == (if PLAY == "arrets" then 2 else 0), `LockDuelController : seules les erreurs provoquées par le banc ({logCount("[LockDuelController]", "WARN")})`)
check(not logHas("mal formé", "WARN"), "aucun envoi de remote mal formé")
summary(`scénario {SCENARIO}`)
