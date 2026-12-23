--!strict
-- Truck/Gui (client ; L-1029) : l'écran UI_TruckGuide de Clément (facultatif au contrat), partagé par la scène (Truck/Scene) et
-- le repère (Truck/Guide). Rien n'est construit ici : écran ou élément absent, on n'écrit rien. L'écran est allumé tant que
-- l'un des deux le demande, par HudMask.Write (un masque du HUD garde le dernier mot).
--
-- API : Gui.Find(path, class) -> élément ou nil · Gui.Want(key, on) · Gui.Scale(path) · Gui.Size() -> Vector2

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local CUT = require(Shared:WaitForChild("Config"):WaitForChild("TruckEvent")).Cutscene
local Find = require(Shared:WaitForChild("Contract"):WaitForChild("Find"))
local HudMask = require(script.Parent.Parent:WaitForChild("UI"):WaitForChild("HudMask"))

local Gui = {}

local wants: { [string]: boolean } = {}
local said = false

function Gui.Screen(): ScreenGui?
	local playerGui = Players.LocalPlayer:FindFirstChildOfClass("PlayerGui")
	local found = if playerGui then playerGui:FindFirstChild(CUT.Screen) else nil
	if found and found:IsA("ScreenGui") then
		return found :: ScreenGui
	end
	if not said and RunService:IsStudio() then
		said = true
		print(`[TruckScene] {CUT.Screen} pas encore posé : scène sans texte, fumée sans icône (L-1029)`)
	end
	return nil
end

function Gui.Find(path: string, class: string): any
	local screen = Gui.Screen()
	local found = if screen then Find.path(screen, path) else nil
	return if found and found:IsA(class) then found else nil
end

function Gui.Want(key: string, on: boolean)
	if (wants[key] == true) == on then
		return
	end
	wants[key] = if on then true else nil :: any
	local screen = Gui.Screen()
	if screen then
		HudMask.Write(screen, next(wants) ~= nil)
	end
end

function Gui.Size(): Vector2
	local camera = Workspace.CurrentCamera
	return if camera then camera.ViewportSize else Vector2.new(0, 0)
end

-- UIScale « DeviceScale » de `path` : 1 sur téléphone, puis ScaleLarge et ScaleFull de l'écran, comme UI_EventTop.
function Gui.Scale(path: string)
	local screen = Gui.Screen()
	local scale = Gui.Find(`{path}.DeviceScale`, "UIScale")
	if screen == nil or scale == nil then
		return
	end
	local height = Gui.Size().Y
	local name = if height >= CUT.Full then "ScaleFull" elseif height >= CUT.Large then "ScaleLarge" else "ScalePhone"
	local value = screen:GetAttribute(name)
	if type(value) == "number" and value > 0 and scale.Scale ~= value then
		scale.Scale = value
	end
end

return Gui
