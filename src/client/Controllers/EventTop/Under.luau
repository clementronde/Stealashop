--!strict
-- EventTop/Under (client ; L-1030, Features.EventTop) : ce qui se tient sous la rangée des événements. Note de Clément : une seule
-- chose à la fois (téléphone) : HeistTimer, sinon l'alerte de vol, sinon la barre de zone ; chacune 8 px sous la rangée.
-- Module d'aide de EventTopController.
--
--   Under.Set(bottom) -> ()   bottom = px de l'écran entier sous la rangée (View:Bottom) ; nil : tout revient à sa place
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

local Under = {}

local localPlayer = Players.LocalPlayer
local rests: { [Instance]: UDim2? } = setmetatable({}, { __mode = "k" }) :: any -- place de Clément, tant qu'elle est déplacée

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

function Under.Set(bottom: number?)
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
	localPlayer:SetAttribute("EventTopTheftY", if bottom == nil then nil elseif heist and HudDevice.Kind() == "Phone" then AWAY else bottom + Settings.TheftGap)
	localPlayer:SetAttribute("EventTopBottom", bottom)
	localPlayer:SetAttribute("EventTopHudY", if bottom and hud then bottom + origin(hud) else nil)
end

return Under
