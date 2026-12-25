--!strict
-- EventTop/Under (client ; L-1030, Features.EventTop) : ce qui se tient sous la rangée des événements. Note de Clément : une seule
-- chose à la fois (téléphone) : HeistTimer, sinon l'alerte de vol, sinon la barre de zone ; chacune 8 px sous la rangée.
-- Module d'aide de EventTopController.
--
--   Under.Set(bottom) -> ()   bottom = px de l'écran entier sous la rangée (View:Bottom) ; nil : tout revient à sa place
--   Under.Glide(bottom) -> () pareil, en glissant (L-1053, UI/TopMotion ; écran neuf de Clément seulement)
--
-- Un élément ne descend que s'il touche la rangée ; plus bas de lui-même, il ne bouge pas. Écrits ici : la hauteur de HeistTimer
-- (UI_HUD), de Banner (UI_ZoneBanner, UI_Announce). Ceux dont un autre contrôleur écrit la place la lisent dans un attribut du
-- joueur local (jamais envoyé au serveur) :
--   EventTopTheftY   TheftAlertController : hauteur du bandeau dans son écran ; hors de l'écran si HeistTimer est là (téléphone)
--   EventTopHudY     TreadmillGoalController : hauteur la plus petite de la barre de zone dans UI_HUD
--   EventTopBottom   UnlockBannerController : bas de la rangée, en px de l'écran entier
-- L-1045 (Features.TopBannerOrder, UI/TopSpace) : l'entrée de zone du 24/12 (Banner a Icon_Zone<n>) reste tout en haut, à la place de
-- Clément ; la rangée se cache.

local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Settings = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config"):WaitForChild("EventTop")) :: any
local LiveFeatures = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("LiveFeatures")) :: any
local HudDevice = require(script.Parent.Parent:WaitForChild("UI"):WaitForChild("HudDevice")) :: any
local Motion = require(script.Parent.Parent:WaitForChild("UI"):WaitForChild("Motion")) :: any

local PLACED = { { "UI_HUD", "HeistTimer" }, { "UI_ZoneBanner", "Banner" }, { "UI_Announce", "Banner" } }
local AWAY = -2000 -- px : hors de l'écran
local GLIDE = "EventTopUnder" -- clé de UI/TopMotion

local Under = {}

local localPlayer = Players.LocalPlayer
local rests: { [Instance]: UDim2? } = setmetatable({}, { __mode = "k" }) :: any -- place de Clément, tant qu'elle est déplacée
local goal: number? = nil -- L-1053 : hauteur visée, atteinte ou pas
local low: number? = nil -- hauteur écrite en ce moment
local gliding = false
local theftHome: number? = nil -- L-1053 : px, place de l'alerte de vol sans rangée

-- Haut de l'écran entier dans les coordonnées de `parent` (-58 dans un écran qui commence sous la barre de Roblox).
local function origin(parent: any): number
	return GuiService:GetInsetArea(Enum.ScreenInsets.None).Min.Y - parent.AbsolutePosition.Y
end

local function place(object: any, bottom: number?)
	local rest: UDim2 = rests[object] or Motion.Unplaced(object, object.Position)
	local want = rest
	if bottom then
		local tall = object.Parent.AbsoluteSize.Y
		local own = rest.Y.Scale * tall + rest.Y.Offset
		local shift = bottom + origin(object.Parent) - own
		if shift > 0 then
			want = UDim2.new(rest.X.Scale, rest.X.Offset, rest.Y.Scale, rest.Y.Offset + shift)
		end
	end
	rests[object] = if want ~= rest then rest else nil
	local now: UDim2 = Motion.Unplaced(object, object.Position)
	if now ~= want then
		object.Position = Motion.Placed(object, want)
	end
end

-- theftY : hauteur de l'alerte de vol pendant un glissement ; nil : sa place sous la rangée.
local function write(bottom: number?, theftY: number?)
	low = bottom
	local playerGui = localPlayer:FindFirstChildOfClass("PlayerGui")
	if playerGui == nil then
		return
	end
	local zoneOnTop = LiveFeatures.On("TopBannerOrder")
	for _, path in PLACED do
		local screen = playerGui:FindFirstChild(path[1])
		local object = if screen then screen:FindFirstChild(path[2]) else nil
		if object and object:IsA("GuiObject") and not (zoneOnTop and object:GetAttribute("Icon_Zone1") ~= nil) then
			place(object, bottom)
		end
	end
	local hud: any = playerGui:FindFirstChild("UI_HUD")
	local timer = if hud then hud:FindFirstChild("HeistTimer") else nil
	local heist = timer ~= nil and timer:IsA("GuiObject") and (timer :: GuiObject).Visible
	localPlayer:SetAttribute("EventTopTheftY", if bottom == nil then nil elseif heist and HudDevice.Kind() == "Phone" then AWAY else theftY or bottom + Settings.TheftGap)
	localPlayer:SetAttribute("EventTopBottom", bottom)
	localPlayer:SetAttribute("EventTopHudY", if bottom and hud then bottom + origin(hud) else nil)
end

local function topMotion(): any
	return require(script.Parent.Parent.UI:FindFirstChild("TopMotion") :: any) :: any
end

function Under.Set(bottom: number?)
	if gliding then
		gliding = false
		topMotion().Cancel(GLIDE)
	end
	goal = bottom
	write(bottom)
end

-- Place de l'alerte de vol sans rangée, dans son écran.
local function theftRest(): number
	local playerGui = localPlayer:FindFirstChildOfClass("PlayerGui")
	local screen: any = if playerGui then playerGui:FindFirstChild("UI_TheftAlert") else nil
	local banner = if screen then screen:FindFirstChild("Banner") else nil
	if banner == nil or not banner:IsA("GuiObject") then
		return 0
	end
	local rest: UDim2 = Motion.Unplaced(banner, banner.Position)
	return rest.Y.Scale * screen.AbsoluteSize.Y + rest.Y.Offset
end

function Under.Glide(bottom: number?)
	if goal == bottom then
		return
	end
	if low == nil then
		theftHome = theftRest() -- rien ne l'a encore descendue
	end
	local home = theftHome or 0
	-- Sans rangée, 0 : chacun s'arrête de lui-même à sa place, sauf l'alerte de vol, dont la hauteur est écrite telle quelle.
	local from, to = low or 0, bottom or 0
	local own = localPlayer:GetAttribute("EventTopTheftY")
	local theftFrom = if low and type(own) == "number" and own ~= AWAY then own elseif low then low + Settings.TheftGap else home
	local theftTo = if bottom then bottom + Settings.TheftGap else home
	goal, gliding = bottom, true
	topMotion().Play(GLIDE, Settings.V4.GlideTime, 0, function(u: number)
		local k = 1 - (1 - u) * (1 - u)
		write(from + (to - from) * k, theftFrom + (theftTo - theftFrom) * k)
	end, function()
		gliding = false
		write(bottom)
	end)
end

return Under
