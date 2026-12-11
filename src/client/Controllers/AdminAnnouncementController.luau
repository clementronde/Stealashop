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
-- API (client ; bancs, barre de commande) :
--   AdminAnnouncementController.Show(text, seconds)
--   AdminAnnouncementController.TopOrder(playerGui, except?) -> number
--   AdminAnnouncementController.GetState() -> { Shown: string?, Count: number, Order: number?, Fallback: boolean? }

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Find = require(Shared:WaitForChild("Contract"):WaitForChild("Find"))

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
local token = 0
local tweens: { Tween } = {}
local shownText: string? = nil
local count = 0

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
	local made = complete(clement, false)
	if made == nil then
		if clement ~= nil then
			warn(`[AdminAnnouncementController] {Settings.Screen} sans Banner.Message (TextLabel) : repli du code`)
		end
		local name = if clement ~= nil then `{Settings.Screen}_Code` else Settings.Screen
		made = complete(playerGui:FindFirstChild(name), true) or complete(build(playerGui, name), true)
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

function AdminAnnouncementController.Show(text: string, seconds: number)
	local shown = current()
	if shown == nil or type(text) ~= "string" or text == "" or type(seconds) ~= "number" or seconds <= 0 then
		return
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
	shown.message.Text = text
	shown.banner.Visible = true
	shown.banner.Position = hiddenPosition(shown)
	shown.gui.Enabled = true
	slide(shown.banner, shown.home, Settings.FadeIn)
	task.delay(seconds, function()
		if token ~= mine then
			return -- remplacée par une annonce plus récente
		end
		stopTweens()
		local out = slide(shown.banner, hiddenPosition(shown), Settings.FadeOut)
		out.Completed:Connect(function(state: Enum.PlaybackState)
			if token == mine and state == Enum.PlaybackState.Completed then
				shown.gui.Enabled = false
				shown.banner.Position = shown.home
				shownText = nil
			end
		end)
	end)
end

function AdminAnnouncementController.GetState(): { Shown: string?, Count: number, Order: number?, Fallback: boolean? }
	local known = view
	return {
		Shown = shownText,
		Count = count,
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
	net.Client.AdminAnnouncement:Connect(function(text: string, seconds: number)
		AdminAnnouncementController.Show(text, seconds)
	end)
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
end

return AdminAnnouncementController
