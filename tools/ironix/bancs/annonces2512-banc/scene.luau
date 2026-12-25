---------------------------------------------------------------- annonces2512 : le reste de l'écran (après hautecran/scene.luau)
-- NEUF : "aucun" (écrans d'aujourd'hui), "zone", "evenement" ou "deux" : écrans de Clément du 25/12, d'après sa note ; places inventées
-- ici, seuls les noms et les attributs comptent.
setShape()
Workspace.CurrentCamera.ViewportSize = SCREEN_SIZE
local WIDE = SIZE == "pc" or SIZE == "tele"
SOURCES["stub/HudDevice"] = SOURCES["client/Controllers/UI/HudDevice.luau"] -- le vrai
if SOURCES["client/Controllers/UI/TopMotion.luau"] then moduleScript(UI_FOLDER, "TopMotion", "client/Controllers/UI/TopMotion.luau") end
if SOURCES["client/Controllers/EventTop/Announce.luau"] then moduleScript(CONTROLLERS.EventTop, "Announce", "client/Controllers/EventTop/Announce.luau") end
C.EventPillsController = moduleScript(CONTROLLERS, "EventPillsController", "client/Controllers/EventPillsController.luau")
-- Scène du camion : façade pilotée.
SCENE = { on = false }
SOURCES["stub/Scene"] = "return { IsPlaying = function() return SCENE.on end }"
moduleScript(folder(CONTROLLERS, "Truck"), "Scene", "stub/Scene")

-- UI_HUD : « Night in » (relevé du DEV : 1480, 1016, 432 × 60 à 1920 × 1080) et les compteurs posés (HudDevice.Ready).
do
	local hud = PLAYER_GUI.UI_HUD
	local counters = new("Frame", { Name = "BottomLeft", AnchorPoint = V(0, 1), Position = UDim2.new(0, 38, 1, -30), Size = UDim2.fromOffset(200, 80) }, hud)
	counters:SetAttribute("PhonePosition", UDim2.new(0.2, -20, 1, -5))
	local night = new("TextLabel", { Name = "NightCountdown", Text = "Night in 4m 28s", AnchorPoint = V(1, 1), Position = UDim2.new(1, -8, 1, -4), Size = if SIZE == "tablette" then UDim2.fromOffset(184, 44) else UDim2.fromOffset(432, 60) }, hud)
	night:SetAttribute("PhonePosition", if SIZE == "tablette" then UDim2.new(0.98, -108, 0.985, -10) else UDim2.new(0.98, -66, 0.985, 0))
	night:SetAttribute("PhoneAnchorPoint", V(1, 1))
	OBJ.Night = night
	-- Barre d'outils : les cases visibles (relevés de hudappareil et de la note : finit à 595 à 844 px de large).
	local bar = screenOf("UI_Hotbar", true)
	local cells = ({ pc = { 571, 975, 1349, 1078 }, tele = { 571, 923, 1349, 1026 }, tel = { 249, 342, 595, 386 }, petit = { 220, 329, 448, 373 }, encoche = { 308, 323, 536, 367 }, tablette = { 380, 722, 800, 798 } })[SIZE]
	local holder = new("Frame", { Name = "Bar", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1 }, bar)
	OBJ.Hotbar = new("TextButton", { Name = "Slot_Tool", Position = UDim2.fromOffset(cells[1] - NOTCH.L, cells[2]), Size = UDim2.fromOffset(cells[3] - cells[1], cells[4] - cells[2]) }, holder)
end
-- Bouton de saut de Roblox (PlayerModule, TouchJump) : 70 px à 95 et 90 px du coin sur un petit écran, 120 à 170 et 210 sinon.
function addJump()
	local touch = screenOf("TouchGui", true, false)
	local frame = new("Frame", { Name = "TouchControlFrame", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1 }, touch)
	local size = if SIZE == "tablette" then 120 else 70
	OBJ.Jump = new("ImageButton", { Name = "JumpButton", Size = UDim2.fromOffset(size, size), Position = if size == 70 then UDim2.new(1, -95, 1, -90) else UDim2.new(1, -170, 1, -210) }, frame)
end
-- UI_EventPills_F2R : pastille modèle en bas à droite (36,5 px à 844, 57,7 à 1920), Ribbon.
do
	local gui = screenOf("UI_EventPills_F2R")
	new("TextLabel", { Name = "Ribbon", Text = "×2 LUCK 6 MIN", Size = UDim2.fromScale(1, 0.18), Visible = true }, gui)
	local list = new("Frame", { Name = "Pills", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1 }, gui)
	if SIZE == "tele" then list.Position = UDim2.fromOffset(-40, 0) end -- TvPosition, déjà appliquée
	local pill = new("Frame", { Name = "Pill_Abuse_Luck", AnchorPoint = V(1, 1), Position = UDim2.fromScale(0.970092, 0.89), Size = UDim2.fromScale(0.043246, 0.10994), BackgroundTransparency = 1 }, list)
	new("UIAspectRatioConstraint", { AspectRatio = 1 }, pill)
	new("UISizeConstraint", { MinSize = V(0, 0), MaxSize = V(57.7, 57.7) }, pill)
	new("ImageLabel", { Name = "Icon", Image = "rbxassetid://maquette", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1 }, pill)
	new("TextLabel", { Name = "FactorLabel", Text = "×2", AnchorPoint = V(1, 1), Position = UDim2.fromScale(1, 1), Size = UDim2.fromScale(0.6, 0.4) }, pill)
	new("TextButton", { Name = "Hit", Text = "", Size = UDim2.fromScale(1, 1) }, pill)
	local bubble = new("Frame", { Name = "Bubble", Visible = true, Position = UDim2.fromScale(-3.74, -1.76), Size = UDim2.fromScale(4.74, 1.69) }, pill)
	for _, name in { "BubbleName", "BubbleLine", "BubbleTimer" } do new("TextLabel", { Name = name, Text = "maquette", Size = UDim2.fromScale(1, 0.25) }, bubble) end
end

if NEUF == "zone" or NEUF == "deux" then
	local banner = OBJ.Zone
	new("UIGradient", { Name = "Look", Color = ColorSequence.new("posé") }, banner.ZoneName)
	new("TextLabel", { Name = "ZoneShadow", Text = "PIRATE PORT", Visible = false, Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1 }, banner)
	banner.Band.Visible = false
	for zone = 1, 12 do banner:SetAttribute(`Name_Zone{zone}`, ColorSequence.new(`nom{zone}`)) end
end
if NEUF == "evenement" or NEUF == "deux" then
	local LOOKS = {
		Theme_Disco = { "DISCO PARTY!", "STEAL TO THE BEAT!", 250, 470 }, Theme_MeteorShower = { "METEORS!", "BREAK THEM!", 260, 480 }, Theme_Cloverfall = { "LUCKY RAIN!", "OPEN BOXES!", 240, 460 },
		Truck = { "TRUCK CRASH!", "GO TO ZONE %d!", nil, 440 }, Van = { "ARMORED VAN!", "HIT IT TOGETHER!", nil, 450 }, Vault = { "FORTUNE VAULT!", "BREAK IT IN ZONE %d!", nil, 500 },
		Boost_Luck = { "LUCK TIME!", "OPEN BOXES!", 220, 400 },
	}
	for _, gui in { StarterGuiStub.UI_EventTop, EVENT_TOP } do
		for id, look in LOOKS do
			local folder_ = gui.Looks[id]
			folder_:SetAttribute("AnnounceTitle", look[1])
			folder_:SetAttribute("Action", look[2])
			if look[3] then folder_:SetAttribute("BoostLeft", look[3]) end
			folder_:SetAttribute("AnnounceWidth", look[4])
			new("UIGradient", { Name = "Announce", Color = "annonce:" .. id, Rotation = 90, Offset = 0, Transparency = 0 }, folder_)
		end
		local pop = gui.StartEvent.Pop
		pop.Face:Destroy() -- plus rien derrière les lettres
		new("TextLabel", { Name = "TitleShadow", Text = "DISCO", Visible = false, Position = UDim2.fromOffset(10, 33), Size = UDim2.fromOffset(100, 53), BackgroundTransparency = 1 }, pop)
		new("TextLabel", { Name = "ActionText", Text = "GO!", Visible = false, Position = UDim2.fromOffset(112, 70), Size = UDim2.fromOffset(130, 24), BackgroundTransparency = 1 }, pop)
		pop.EventIcon.Position, pop.EventIcon.Size, pop.EventIcon.AnchorPoint = UDim2.fromOffset(56, 56), UDim2.fromOffset(84, 84), V(0.5, 0.5)
	end
end
if TOUCH and not LATE_JUMP then addJump() end
