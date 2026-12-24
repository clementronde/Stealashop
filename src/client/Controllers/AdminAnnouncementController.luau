--!strict
-- AdminAnnouncementController (client ; Cantin, 11/12, jeu public ; Features.AdminAnnounce, Config/AdminAnnounce) : les
-- annonces des admins (remote AdminAnnouncement, envoyé par AdminAnnounceService à tous les joueurs de tous les serveurs),
-- montrées en HAUT de l'écran, au-dessus de toutes les UI. Rien n'est envoyé au serveur ; le serveur a déjà filtré.
--
--   - Écran : UI_Announcement de Clément (facultatif au contrat : Banner, Banner.Message), sinon un repli construit ici
--     (ScreenGui à ResetOnSpawn faux, ZIndexBehavior Sibling ; bandeau en Scale borné par UISizeConstraint ; texte
--     TextScaled borné par UITextSizeConstraint).
--   - Au-dessus de tout : DisplayOrder = AdminAnnounce.DisplayOrder (1001 : au-dessus de UI_Loading, 1000, et de tous les
--     écrans du code, 100 au plus), monté au moment d'afficher au-dessus du plus haut autre ScreenGui du PlayerGui
--     (TopOrder) : un écran de Clément réglé plus haut dans Studio passe quand même dessous.
--   - Haut de l'écran, visible sur téléphone : IgnoreGuiInset faux et ScreenInsets = CoreUISafeInsets (sous la barre de
--     Roblox et hors de l'encoche), posés sur le repli ; l'écran de Clément garde ses réglages (à lui de les choisir).
--   - Apparition : le bandeau descend d'au-dessus de l'écran en FadeIn s ; il reste le temps reçu, puis remonte en
--     FadeOut s et l'écran s'éteint. Une nouvelle annonce remplace tout de suite l'ancienne (texte, durée recomptée).
-- Touché dans l'écran de Clément : Enabled, DisplayOrder, Position de Banner pendant
-- l'apparition (rendue à la fin), Text de Message.
--
-- L-856 (Clément, UI-019 v5 ; Features.AdminPanelV5 / AdminPanelV5Dev, lus à chaque annonce) : annonces façon chat. Allumé, une
-- annonce devient une ligne de UI_AnnounceChat (Config/AdminAnnounce.ChatScreen : Root, Line caché que le code copie, avec
-- Avatar = tête de l'auteur, AuthorLabel = son nom, MessageLabel = le texte), sinon d'un repli gris construit ici (même noms,
-- sans fond). Chaque ligne vit ChatSeconds s puis s'efface (ChatFade s) ; au plus ChatMaxLines lignes, la plus ancienne part
-- la première et les autres remontent (UIListLayout de Root). Le bandeau n'est alors plus montré. Coupé : comme avant.
-- Touché dans UI_AnnounceChat : Enabled, DisplayOrder, copies de Line (Text, Image, transparences pendant l'effacement).
-- Cantin 17/12 (Features.TopAnnounceQueue / …Dev) : chaque annonce attend son tour dans la file du haut (Controllers/UI/TopSlot),
-- partagée avec les annonces d'UI_Announce et le ruban des boosts, puis garde l'emplacement ChatSeconds + ChatFade s (ligne de
-- chat) ou le temps reçu + FadeOut s (bandeau) : une seule à la fois. Coupé : comme avant.
-- L-895 (Features.AdminAnnounceBig / …Dev, lu à chaque annonce) : Root.FitScale.Scale écrit selon le ViewportSize
-- (FitScaleFor, bornes Config/AdminAnnounce.FitMin à FitMax ; rien sans FitScale), ChatMaxLinesBig lignes au plus, et le
-- voile Band s'efface avec sa ligne même sans AdminL880. Coupé : comme avant.
-- L-1045 et L-1042 point 8 (Clément 24/12, Features.TopBannerOrder) : l'annonce attend la fin de RUN! (UI/TopSlot) ; une seule ligne
-- à la fois, l'auteur suivi de deux-points (« Alex: »). Coupé : comme avant.
--
-- Cantin 17/12 tard (Features.AdminAnnounceClear / …Dev, lu à chaque annonce et à chaque retrait) : remote
-- AdminAnnouncementClear(by) d'AdminAnnounceService → Clear(by) : les lignes de chat de l'admin `by` s'effacent (ChatFade), son
-- bandeau remonte (FadeOut), ses annonces en attente dans la file du haut sont retirées (TopSlot.Drop) et celle qu'il occupe
-- libère l'emplacement tout de suite. Les annonces d'un autre admin et les annonces automatiques ne bougent pas. Coupé : comme
-- avant (le remote n'arrive pas, l'attente d'une annonce reste task.wait).
--
-- API (client ; bancs, barre de commande) :
--   AdminAnnouncementController.Show(text, seconds, by?, byName?)
--   AdminAnnouncementController.Clear(by)
--   AdminAnnouncementController.TopOrder(playerGui, except?) -> number
--   AdminAnnouncementController.GetState() -> { Shown: string?, Count: number, Order: number?, Fallback: boolean?, Cleared: number }

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Find = require(Shared:WaitForChild("Contract"):WaitForChild("Find"))
-- F-048 : repli signalé en DEV, rattachement tardif (Shared/FallbackSignal) ; module absent (faux arbres des bancs) : rien.
local FallbackSignal: any = (function(): any
	local module = Shared:FindFirstChild("FallbackSignal")
	return if module then (require :: any)(module) else { On = function() return false end, Report = function() end, Withdraw = function() end }
end)()

-- Config/AdminAnnounce, protégée (absente d'un faux arbre de banc : aucune annonce montrée).
local Settings: any = (function(): any
	local ok, value = pcall(function(): any
		local module = Shared:WaitForChild("Config"):FindFirstChild("AdminAnnounce")
		return if module then (require :: any)(module) else nil
	end)
	return if ok and type(value) == "table" and type(value.DisplayOrder) == "number" then value else nil
end)()

type View = {
	gui: ScreenGui,
	banner: GuiObject,
	message: TextLabel,
	home: UDim2,
	fallback: boolean,
}

local AdminAnnouncementController = {}

local localPlayer = Players.LocalPlayer
local view: View? = nil
-- F-048 : replis construits ici (UI_Announcement ou UI_Announcement_Code), clés faibles.
local codeScreens: { [Instance]: boolean } = setmetatable({}, { __mode = "k" }) :: any
local token = 0
local tweens: { Tween } = {}
local shownText: string? = nil
local count = 0
-- Cantin 17/12 (AdminAnnounceClear) : auteur du bandeau montré, auteur de chaque ligne de chat, annonces qui occupent la file.
local shownBy: number? = nil
local lineBy: { [GuiObject]: number } = setmetatable({}, { __mode = "k" }) :: any
type Running = { by: number?, stop: boolean }
local CLEAR_POLL = 0.1 -- s
local running: { [Running]: boolean } = {}
local cleared = 0

-- Features.ScreenFixes2212 : l'écran se lit et s'éteint par Controllers/UI/HudMask : éteint pendant un masque du HUD qui le cache,
-- il ne revient pas à la fin. Coupé ou sans HudMask (bancs à liste de modules fixe) : Enabled, comme avant.
local function maskApi(): any
	local ok, api = pcall(function(): any
		return (require :: any)(script.Parent:FindFirstChild("UI"):FindFirstChild("HudMask"))
	end)
	return if ok and type(api) == "table" and (api :: any).FixesOn ~= nil and (api :: any).FixesOn() then api else nil
end

local function turnOff(screen: ScreenGui)
	local api = maskApi()
	if api then
		api.SetShown(screen, false)
	else
		screen.Enabled = false
	end
end

-- L-1045 : Features.TopBannerOrder ; UI/TopSpace absent (bancs) : coupé.
local function topOrder(): boolean
	local ok, on = pcall(function(): any
		return (require :: any)(script.Parent:FindFirstChild("UI"):FindFirstChild("TopSpace")).OrderOn()
	end)
	return ok and on == true
end

-- DisplayOrder à prendre : AdminAnnounce.DisplayOrder, ou un de plus que le plus haut autre ScreenGui de `playerGui`.
function AdminAnnouncementController.TopOrder(playerGui: Instance, except: Instance?): number
	local top = if Settings then Settings.DisplayOrder else 1001
	for _, child in playerGui:GetChildren() do
		if child ~= except and child:IsA("ScreenGui") and child.DisplayOrder >= top then
			top = child.DisplayOrder + 1
		end
	end
	return top
end

-- Placement en haut, visible sur téléphone (sous la barre de Roblox, hors de l'encoche).
local function placeTop(gui: ScreenGui)
	gui.IgnoreGuiInset = false
	gui.ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
end

-- Repli : bandeau sombre, liseré doré, texte blanc.
local function build(playerGui: Instance, name: string): ScreenGui
	local gui = Instance.new("ScreenGui")
	gui.Name = name
	gui.ResetOnSpawn = false
	gui.Enabled = false
	gui.DisplayOrder = Settings.DisplayOrder
	placeTop(gui)
	local banner = Instance.new("Frame")
	banner.Name = "Banner"
	banner.AnchorPoint = Vector2.new(0.5, 0)
	banner.Position = UDim2.new(0.5, 0, 0, 6)
	banner.Size = UDim2.fromScale(0.9, 0.11)
	banner.BackgroundColor3 = Color3.fromRGB(22, 22, 30)
	banner.BackgroundTransparency = 0.1
	banner.Parent = gui
	local bounds = Instance.new("UISizeConstraint")
	bounds.MinSize = Vector2.new(0, 52)
	bounds.MaxSize = Vector2.new(900, 120)
	bounds.Parent = banner
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 10)
	corner.Parent = banner
	local stroke = Instance.new("UIStroke")
	stroke.Color = Color3.fromRGB(255, 200, 60)
	stroke.Thickness = 2
	stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	stroke.Parent = banner
	local message = Instance.new("TextLabel")
	message.Name = "Message"
	message.AnchorPoint = Vector2.new(0.5, 0.5)
	message.Position = UDim2.fromScale(0.5, 0.5)
	message.Size = UDim2.new(1, -24, 1, -10)
	message.BackgroundTransparency = 1
	message.Font = Enum.Font.GothamBold
	message.TextColor3 = Color3.new(1, 1, 1)
	message.TextStrokeTransparency = 0.6
	message.TextScaled = true
	message.TextWrapped = true
	message.RichText = false
	message.Text = ""
	message.Parent = banner
	local textBounds = Instance.new("UITextSizeConstraint")
	textBounds.MinTextSize = 12
	textBounds.MaxTextSize = 30
	textBounds.Parent = message
	gui.Parent = playerGui
	return gui
end

-- `gui` s'il a Banner (GuiObject) et Banner.Message (TextLabel), sinon nil.
local function complete(gui: Instance?, fallback: boolean): View?
	if gui == nil or not gui:IsA("ScreenGui") then
		return nil
	end
	local banner = Find.path(gui, "Banner")
	local message = if banner then Find.path(banner, "Message") else nil
	if banner == nil or not banner:IsA("GuiObject") or message == nil or not message:IsA("TextLabel") then
		return nil
	end
	local frame = banner :: GuiObject
	return { gui = gui :: ScreenGui, banner = frame, message = message :: TextLabel, home = frame.Position, fallback = fallback }
end

-- L'écran (de Clément, sinon le repli) ; nil sans PlayerGui ou sans Config.
local function current(): View?
	local known = view
	if known ~= nil and known.gui.Parent ~= nil and known.banner.Parent ~= nil and known.message.Parent ~= nil then
		return known
	end
	view = nil
	if Settings == nil then
		return nil
	end
	local playerGui = localPlayer:FindFirstChildOfClass("PlayerGui")
	if playerGui == nil then
		return nil
	end
	-- L'écran de Clément ; incomplet : le repli à côté, sous un autre nom (son écran n'est pas touché).
	local clement = playerGui:FindFirstChild(Settings.Screen)
	-- F-048 (Features.FallbackSignal) : l'écran de Clément arrivé après un repli nommé comme lui est trouvé (jamais le
	-- repli à sa place) ; complet, les replis sont retirés. Coupé : la recherche d'avant.
	local signalOn = FallbackSignal.On()
	if signalOn then
		clement = nil
		for _, child in playerGui:GetChildren() do
			if child.Name == Settings.Screen and not codeScreens[child] then
				clement = child
				break
			end
		end
	end
	local made = complete(clement, false)
	if made and signalOn then
		for old in codeScreens do
			if old.Parent ~= nil and (old.Name == Settings.Screen or old.Name == `{Settings.Screen}_Code`) then
				old:Destroy()
				FallbackSignal.Withdraw("AdminAnnouncement", `PlayerGui.{Settings.Screen}`)
			end
		end
	end
	if made == nil then
		if clement ~= nil then
			warn(`[AdminAnnouncementController] {Settings.Screen} sans Banner.Message (TextLabel) : repli du code`)
		end
		FallbackSignal.Report(
			"AdminAnnouncement",
			if clement ~= nil then "écran incomplet : Banner.Message (TextLabel) manquant" else "écran absent",
			`PlayerGui.{Settings.Screen}`
		)
		local name = if clement ~= nil then `{Settings.Screen}_Code` else Settings.Screen
		made = complete(playerGui:FindFirstChild(name), true)
		if made == nil then
			local built = build(playerGui, name)
			codeScreens[built] = true
			made = complete(built, true)
		end
	end
	if made then
		made.gui.Enabled = false
	end
	view = made
	return made
end

local function stopTweens()
	for _, tween in tweens do
		tween:Cancel()
	end
	table.clear(tweens)
end

local function slide(target: GuiObject, position: UDim2, seconds: number): Tween
	local tween = TweenService:Create(target, TweenInfo.new(seconds, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Position = position })
	table.insert(tweens, tween)
	tween:Play()
	return tween
end

-- Au-dessus de l'écran, d'où le bandeau descend.
local function hiddenPosition(shown: View): UDim2
	local height = math.max(shown.banner.AbsoluteSize.Y, 120)
	return shown.home - UDim2.fromOffset(0, height + 16)
end

------------------------------------------------------------------------------
-- L-856 : annonces façon chat (UI_AnnounceChat)
------------------------------------------------------------------------------

-- Features.AdminPanelV5 (partout) ou AdminPanelV5Dev (jeu DEV, TEST, LAB : Config/ProductIds.IsDev), lus à chaque appel ; sans
-- les modules (faux arbre de banc) : coupé.
local function panelV5On(): boolean
	local ok, on = pcall(function(): boolean
		local config = Shared:WaitForChild("Config")
		local features = config:FindFirstChild("Features")
		if features == nil then
			return false
		end
		local flags = (require :: any)(features)
		if flags.AdminPanelV5 == true then
			return true
		end
		if flags.AdminPanelV5Dev ~= true then
			return false
		end
		local ids = config:FindFirstChild("ProductIds")
		return ids ~= nil and (require :: any)(ids).IsDev == true
	end)
	return ok and on == true
end

-- L-880 : Features.AdminL880 (partout) ou AdminL880Dev (jeu DEV, TEST, LAB), lus à chaque effacement ; sans les modules : coupé.
local function l880On(): boolean
	local ok, on = pcall(function(): boolean
		local config = Shared:WaitForChild("Config")
		local features = config:FindFirstChild("Features")
		if features == nil then
			return false
		end
		local flags = (require :: any)(features)
		if flags.AdminL880 == true then
			return true
		end
		if flags.AdminL880Dev ~= true then
			return false
		end
		local ids = config:FindFirstChild("ProductIds")
		return ids ~= nil and (require :: any)(ids).IsDev == true
	end)
	return ok and on == true
end

-- L-895 : Features.AdminAnnounceBig (partout) ou AdminAnnounceBigDev (jeu DEV, TEST, LAB), lus à chaque appel ; sans les modules : coupé.
local function bigOn(): boolean
	local ok, on = pcall(function(): boolean
		local config = Shared:WaitForChild("Config")
		local features = config:FindFirstChild("Features")
		if features == nil then
			return false
		end
		local flags = (require :: any)(features)
		if flags.AdminAnnounceBig == true then
			return true
		end
		if flags.AdminAnnounceBigDev ~= true then
			return false
		end
		local ids = config:FindFirstChild("ProductIds")
		return ids ~= nil and (require :: any)(ids).IsDev == true
	end)
	return ok and on == true
end

-- Cantin 17/12 : Features.AdminAnnounceClear (partout) ou AdminAnnounceClearDev (jeu DEV, TEST, LAB), lus à chaque appel ;
-- sans les modules (faux arbre de banc) : coupé.
local function clearOn(): boolean
	local ok, on = pcall(function(): boolean
		local config = Shared:WaitForChild("Config")
		local features = config:FindFirstChild("Features")
		if features == nil then
			return false
		end
		local flags = (require :: any)(features)
		if flags.AdminAnnounceClear == true then
			return true
		end
		if flags.AdminAnnounceClearDev ~= true then
			return false
		end
		local ids = config:FindFirstChild("ProductIds")
		return ids ~= nil and (require :: any)(ids).IsDev == true
	end)
	return ok and on == true
end

-- L-895 : facteur de Root.FitScale pour un écran de width × height (Config/AdminAnnounce : Fit*), 1 sans Config.
function AdminAnnouncementController.FitScaleFor(width: number, height: number): number
	if Settings == nil or type(Settings.FitRefWidth) ~= "number" or width <= 0 or height <= 0 then
		return 1
	end
	return math.clamp(math.min(width / Settings.FitRefWidth, height / Settings.FitRefHeight), Settings.FitMin, Settings.FitMax)
end

type Chat = { gui: ScreenGui, root: GuiObject, line: GuiObject }

local chat: Chat? = nil
local chatLines: { GuiObject } = {}
local chatOrder = 0
local heads: { [number]: string } = {}

-- Repli gris de UI_AnnounceChat : en haut, au milieu, sans fond ; tailles en Scale.
local function buildChat(playerGui: Instance, name: string): ScreenGui
	local gui = Instance.new("ScreenGui")
	gui.Name = name
	gui.ResetOnSpawn = false
	gui.Enabled = false
	gui.DisplayOrder = Settings.DisplayOrder
	placeTop(gui)
	local root = Instance.new("Frame")
	root.Name = "Root"
	root.BackgroundTransparency = 1
	root.AnchorPoint = Vector2.new(0.5, 0)
	root.Position = UDim2.fromScale(0.5, 0.12)
	root.Size = UDim2.fromScale(0.5, 0.3)
	root.Parent = gui
	local layout = Instance.new("UIListLayout")
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Padding = UDim.new(0.02, 0)
	layout.Parent = root
	local line = Instance.new("Frame")
	line.Name = "Line"
	line.BackgroundTransparency = 1
	line.Size = UDim2.fromScale(1, 0.18)
	line.Visible = false
	line.Parent = root
	local avatar = Instance.new("ImageLabel")
	avatar.Name = "Avatar"
	avatar.BackgroundTransparency = 1
	avatar.SizeConstraint = Enum.SizeConstraint.RelativeYY
	avatar.Size = UDim2.fromScale(1, 1)
	avatar.Parent = line
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0.5, 0)
	corner.Parent = avatar
	local function label(labelName: string, y: number, height: number): TextLabel
		local made = Instance.new("TextLabel")
		made.Name = labelName
		made.BackgroundTransparency = 1
		made.Position = UDim2.fromScale(0.1, y)
		made.Size = UDim2.fromScale(0.9, height)
		made.Font = Enum.Font.GothamBold
		made.TextColor3 = Color3.new(1, 1, 1)
		made.TextStrokeTransparency = 0.3
		made.TextScaled = true
		made.TextXAlignment = Enum.TextXAlignment.Left
		made.Text = ""
		made.Parent = line
		local bounds = Instance.new("UITextSizeConstraint")
		bounds.MinTextSize = 11
		bounds.MaxTextSize = 24
		bounds.Parent = made
		return made
	end
	label("AuthorLabel", 0, 0.4)
	label("MessageLabel", 0.4, 0.6)
	gui.Parent = playerGui
	return gui
end

-- L'écran de chat (de Clément s'il a Root et Line, sinon le repli à côté, sous un autre nom) ; nil sans PlayerGui ou Config.
local function chatView(): Chat?
	local known = chat
	if known ~= nil and known.gui.Parent ~= nil and known.line.Parent ~= nil then
		return known
	end
	chat = nil
	if Settings == nil or type(Settings.ChatScreen) ~= "string" then
		return nil
	end
	local playerGui = localPlayer:FindFirstChildOfClass("PlayerGui")
	if playerGui == nil then
		return nil
	end
	local function complete(gui: Instance?): Chat?
		if gui == nil or not gui:IsA("ScreenGui") then
			return nil
		end
		local root = Find.path(gui, "Root")
		local line = if root then Find.path(root, "Line") else nil
		if root == nil or not root:IsA("GuiObject") or line == nil or not line:IsA("GuiObject") then
			return nil
		end
		return { gui = gui :: ScreenGui, root = root :: GuiObject, line = line :: GuiObject }
	end
	local clement = playerGui:FindFirstChild(Settings.ChatScreen)
	local made = complete(clement)
	if made == nil then
		FallbackSignal.Report(
			"AnnounceChat",
			if clement ~= nil then "écran incomplet : Root et Root.Line (GuiObject) attendus" else "écran absent",
			`PlayerGui.{Settings.ChatScreen}`
		)
		local name = if clement ~= nil then `{Settings.ChatScreen}_Code` else Settings.ChatScreen
		made = complete(playerGui:FindFirstChild(name)) or complete(buildChat(playerGui, name))
	end
	if made then
		made.line.Visible = false
	end
	chat = made
	return made
end

-- L-895 : Root.FitScale.Scale selon le ViewportSize de la caméra ; rien interrupteur coupé, sans FitScale (UIScale) ou sans caméra.
local function applyFit(view: Chat?)
	if view == nil or not bigOn() then
		return
	end
	local fit = Find.path(view.root, "FitScale")
	local camera = workspace.CurrentCamera
	if fit == nil or not fit:IsA("UIScale") or camera == nil then
		return
	end
	local size = camera.ViewportSize
	local uiScale = fit :: UIScale
	uiScale.Scale = AdminAnnouncementController.FitScaleFor(size.X, size.Y)
end

local function setText(root: Instance, name: string, text: string)
	local found = Find.path(root, name)
	if found and (found:IsA("TextLabel") or found:IsA("TextButton")) then
		(found :: any).RichText = false -- texte d'un admin : jamais de balises
		(found :: any).Text = text
	end
end

-- Efface une ligne (textes et image transparents en ChatFade s), puis la retire ; écran éteint sans ligne.
local function dropLine(view: Chat, line: GuiObject, fade: number)
	local index = table.find(chatLines, line)
	if index == nil then
		return
	end
	table.remove(chatLines, index)
	local info = TweenInfo.new(math.max(fade, 0), Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
	local ringsToo = l880On()
	local bandToo = bigOn()
	for _, object in line:GetDescendants() do
		if bandToo and not ringsToo and object.Name == "Band" and object:IsA("Frame") then
			TweenService:Create(object, info, { BackgroundTransparency = 1 }):Play() -- L-895 : le voile, sans L-880
		elseif ringsToo and object:IsA("UIStroke") then
			TweenService:Create(object, info, { Transparency = 1 }):Play() -- L-880 : contours encre
		elseif ringsToo and object:IsA("Frame") then
			TweenService:Create(object, info, { BackgroundTransparency = 1 }):Play() -- L-880 : cercle AvatarRing
		elseif object:IsA("TextLabel") then
			TweenService:Create(object, info, { TextTransparency = 1, TextStrokeTransparency = 1 }):Play()
		elseif object:IsA("ImageLabel") then
			TweenService:Create(object, info, { ImageTransparency = 1 }):Play()
		end
	end
	task.delay(math.max(fade, 0), function()
		line:Destroy()
		if #chatLines == 0 then
			turnOff(view.gui)
		end
	end)
end

local function headOf(line: GuiObject, userId: number)
	local avatar = Find.path(line, "Avatar")
	if avatar == nil or not avatar:IsA("ImageLabel") then
		return
	end
	local image = avatar :: ImageLabel
	local cached = heads[userId]
	if cached then
		image.Image = cached
		return
	end
	task.spawn(function()
		local ok, found = pcall(function(): any
			return Players:GetUserThumbnailAsync(userId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size48x48)
		end)
		if ok and type(found) == "string" then
			heads[userId] = found
			if image.Parent ~= nil then
				image.Image = found
			end
		end
	end)
end

-- Une ligne de chat pour cette annonce ; vrai si montrée.
local function showChat(text: string, by: number?, byName: string?): boolean
	local view = chatView()
	if view == nil then
		return false
	end
	applyFit(view)
	chatOrder += 1
	count += 1
	shownText = text
	local line = view.line:Clone()
	line.Name = `Line_{chatOrder}`
	line.LayoutOrder = chatOrder
	local ordered = topOrder() -- L-1042 : « Alex: », une seule ligne
	setText(line, "AuthorLabel", (if byName ~= nil and byName ~= "" then byName else "Admin") .. (if ordered then ":" else ""))
	setText(line, "MessageLabel", text)
	if by ~= nil and by > 0 then
		headOf(line, by)
	end
	line.Visible = true
	line.Parent = view.line.Parent
	table.insert(chatLines, line)
	if by ~= nil then
		lineBy[line] = by -- Cantin 17/12 : pour Clear(by)
	end
	local maxLines: number = if ordered then 1 elseif bigOn() and type(Settings.ChatMaxLinesBig) == "number" then Settings.ChatMaxLinesBig else Settings.ChatMaxLines
	while #chatLines > math.max(1, maxLines) do
		dropLine(view, chatLines[1], 0)
	end
	local playerGui = view.gui.Parent
	if playerGui then
		view.gui.DisplayOrder = AdminAnnouncementController.TopOrder(playerGui, view.gui)
	end
	view.gui.Enabled = true
	task.delay(Settings.ChatSeconds, function()
		dropLine(view, line, Settings.ChatFade)
	end)
	return true
end

-- Cantin 17/12 (Features.TopAnnounceQueue / …Dev ; Controllers/UI/TopSlot) : l'emplacement du haut, partagé avec les annonces
-- (UI_Announce) et le ruban des boosts ; nil coupé ou module absent (comme avant).
local function topSlot(): any
	local parent = script.Parent -- absent d'un faux arbre de banc : coupé
	local folder = if parent then parent:FindFirstChild("UI") else nil
	local module = if folder then folder:FindFirstChild("TopSlot") else nil
	if module == nil or not module:IsA("ModuleScript") then
		return nil
	end
	local ok: boolean, result: any = pcall(require, module)
	return if ok and type(result) == "table" and result.On() == true then result else nil
end

-- Le bandeau remonte (FadeOut s), puis l'écran s'éteint ; `mine` = jeton de l'annonce qui sort.
local function hideBanner(shown: View, mine: number)
	stopTweens()
	local out = slide(shown.banner, hiddenPosition(shown), Settings.FadeOut)
	out.Completed:Connect(function(state: Enum.PlaybackState)
		if token == mine and state == Enum.PlaybackState.Completed then
			turnOff(shown.gui)
			shown.banner.Position = shown.home
			shownText = nil
			shownBy = nil
		end
	end)
end

-- Montre l'annonce ; rend les secondes qu'elle occupe l'écran, sortie comprise (0 : rien de montré).
local function showNow(text: string, seconds: number, by: number?, byName: string?): number
	if Settings ~= nil and type(text) == "string" and text ~= "" and panelV5On() and showChat(text, by, byName) then
		return Settings.ChatSeconds + math.max(Settings.ChatFade, 0) -- L-856 : ligne de chat
	end
	local shown = current()
	if shown == nil or type(text) ~= "string" or text == "" or type(seconds) ~= "number" or seconds <= 0 then
		return 0
	end
	token += 1
	local mine = token
	count += 1
	shownText = text
	stopTweens()
	local playerGui = shown.gui.Parent
	if playerGui then
		shown.gui.DisplayOrder = AdminAnnouncementController.TopOrder(playerGui, shown.gui)
	end
	shownBy = by
	shown.message.Text = text
	shown.banner.Visible = true
	shown.banner.Position = hiddenPosition(shown)
	shown.gui.Enabled = true
	slide(shown.banner, shown.home, Settings.FadeIn)
	task.delay(seconds, function()
		if token ~= mine then
			return -- remplacée par une annonce plus récente (ou retirée)
		end
		hideBanner(shown, mine)
	end)
	return seconds + Settings.FadeOut
end

function AdminAnnouncementController.Show(text: string, seconds: number, by: number?, byName: string?)
	local slot = topSlot()
	if slot then
		-- File du haut : l'annonce attend son tour, puis garde l'emplacement le temps de sa ligne ou de son bandeau.
		slot.Enqueue("Admin", function()
			local busy = showNow(text, seconds, by, byName)
			if busy <= 0 then
				return
			end
			if not clearOn() then
				task.wait(busy)
				return
			end
			-- Cantin 17/12 : Clear(by) libère l'emplacement tout de suite (regard toutes les CLEAR_POLL s, seulement pendant
			-- qu'une annonce admin l'occupe).
			local entry: Running = { by = by, stop = false }
			running[entry] = true
			local left = busy
			while left > 0 and not entry.stop do
				local step = math.min(CLEAR_POLL, left)
				local waited = task.wait(step)
				left -= if type(waited) == "number" and waited > 0 then waited else step
			end
			running[entry] = nil
			if entry.stop and left > 0 then
				task.wait(math.min(left, math.max(Settings.ChatFade, Settings.FadeOut, 0))) -- sa sortie, puis la suivante
			end
		end, by)
		return
	end
	showNow(text, seconds, by, byName)
end

-- Cantin 17/12 (Features.AdminAnnounceClear / …Dev) : retire les annonces écrites par l'admin `by` (lignes de chat, bandeau,
-- attente dans la file du haut). Les autres annonces ne bougent pas.
function AdminAnnouncementController.Clear(by: number)
	if Settings == nil or type(by) ~= "number" or not clearOn() then
		return
	end
	cleared += 1
	local slot = topSlot()
	if slot then
		slot.Drop("Admin", by) -- ses annonces en attente dans la file du haut
	end
	for entry in running do
		if entry.by == by then
			entry.stop = true
		end
	end
	local lines = chat
	if lines ~= nil then
		for _, line in table.clone(chatLines) do
			if lineBy[line] == by then
				dropLine(lines, line, Settings.ChatFade)
			end
		end
	end
	local banner = view
	if banner ~= nil and shownText ~= nil and shownBy == by then
		token += 1
		hideBanner(banner, token)
	end
end

function AdminAnnouncementController.GetState(): { Shown: string?, Count: number, Order: number?, Fallback: boolean?, Cleared: number }
	local known = view
	return {
		Shown = shownText,
		Count = count,
		Cleared = cleared,
		Order = if known then known.gui.DisplayOrder else nil,
		Fallback = if known then known.fallback else nil,
	}
end

function AdminAnnouncementController.Start()
	if Settings == nil then
		return
	end
	local ok, net = pcall(function(): any
		return require(Shared:WaitForChild("Net"):WaitForChild("Net")) :: any
	end)
	if not ok or type(net) ~= "table" then
		warn(`[AdminAnnouncementController] Net indisponible : {net}`)
		return
	end
	net.Client.AdminAnnouncement:Connect(function(text: string, seconds: number, by: number?, byName: string?)
		AdminAnnouncementController.Show(text, seconds, by, byName)
	end)
	-- Cantin 17/12 (AdminAnnounceClear) : retrait des annonces d'un admin ; remote absent (ancien Net) : rien.
	local found, clearRemote = pcall(function(): any
		return net.Client.AdminAnnouncementClear
	end)
	if found and clearRemote ~= nil then
		clearRemote:Connect(function(by: number)
			AdminAnnouncementController.Clear(by)
		end)
	end
	-- L'écran de Clément éteint dès qu'il arrive (il ne s'allume qu'avec une annonce).
	local playerGui = localPlayer:WaitForChild("PlayerGui")
	playerGui.ChildAdded:Connect(function(child: Instance)
		if child.Name == Settings.Screen and child:IsA("ScreenGui") and (view == nil or (view :: View).gui ~= child) then
			view = nil
			current()
		end
	end)
	if playerGui:FindFirstChild(Settings.Screen) then
		current()
	end
	-- L-895 : FitScale au démarrage (écran déjà là ou arrivant) et quand l'écran change (taille, nouvelle caméra).
	local watched: Camera? = nil
	local sizeConnection: RBXScriptConnection? = nil
	local function refit()
		if bigOn() and playerGui:FindFirstChild(Settings.ChatScreen) ~= nil then -- pas de repli construit pour cela
			applyFit(chatView())
		end
	end
	local function watchCamera()
		local camera = workspace.CurrentCamera
		if camera == watched then
			return
		end
		if sizeConnection then
			sizeConnection:Disconnect()
		end
		watched = camera
		sizeConnection = if camera then camera:GetPropertyChangedSignal("ViewportSize"):Connect(refit) else nil
		refit()
	end
	workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(watchCamera)
	playerGui.ChildAdded:Connect(function(child: Instance)
		if child.Name == Settings.ChatScreen then
			task.defer(refit)
		end
	end)
	watchCamera()
end

return AdminAnnouncementController
