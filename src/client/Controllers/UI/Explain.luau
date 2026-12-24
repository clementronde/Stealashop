--!strict
-- Explain (client ; L-1040, validé par Clément le 24/12 ; Features.TutoWaitBar, relu à chaque appel) : une explication en grand dans
-- UI_Explain de Clément (Card.Message, RichText : un mot en couleur), à la place d'un petit message du bas. Module d'aide
-- (sous-dossier : le Loader ne le démarre pas), appelé par NotifyController, qui retient les autres messages du bas tant que la
-- carte est là. Elle entre par Motion.Pop (Config/Tutorial.WaitBar.Pop), reste Tutorial.Explain.Hold s, puis l'écran s'éteint. La même
-- phrase pendant qu'elle est là : prolongée, sans nouveau pop ; une autre la remplace.
-- Écran masqué par une scène (HudMask : poursuite, ouverture) : rien n'est montré, l'appelant garde son message d'avant. Le masque du
-- tuto et une fenêtre ouverte (Config/UiMotion.PanelFocus.Keep) ne le cachent pas.
--
-- API (client) :
--   Explain.TextOf(message) -> string?   la phrase en grand d'un message du serveur (Bat.Messages.UseTool), nil : pas concerné
--   Explain.Show(text) -> boolean        true : montrée ; false : coupé, écran absent ou masqué, élément manquant
--   Explain.IsOpen() -> boolean

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = Shared:WaitForChild("Config")
local Bat = require(Config:WaitForChild("Bat"))
local Tutorial = require(Config:WaitForChild("Tutorial"))
local Find = require(Shared:WaitForChild("Contract"):WaitForChild("Find"))
local LiveFeatures = require(Shared:WaitForChild("LiveFeatures"))
local HudMask = require(script.Parent:WaitForChild("HudMask"))
local Motion = require(script.Parent:WaitForChild("Motion"))

local SETTINGS = Tutorial.Explain
local POP = Tutorial.WaitBar.Pop

local Explain = {}

local open: ScreenGui? = nil
local shown = "" -- phrase à l'écran
local token = 0

function Explain.TextOf(message: string): string?
	return if message == Bat.Messages.UseTool then Bat.UseToolExplain else nil
end

function Explain.IsOpen(): boolean
	return open ~= nil
end

function Explain.Show(text: string): boolean
	if not LiveFeatures.On("TutoWaitBar") then
		return false
	end
	local playerGui = Players.LocalPlayer:FindFirstChildOfClass("PlayerGui")
	local screen = if playerGui then playerGui:FindFirstChild(SETTINGS.Screen) else nil
	if screen == nil or not screen:IsA("ScreenGui") or HudMask.IsMasked(screen) then
		return false
	end
	local card, message = Find.path(screen, "Card"), Find.path(screen, "Card.Message")
	if card == nil or not card:IsA("GuiObject") or message == nil or not message:IsA("TextLabel") then
		return false
	end
	local again = open == screen and shown == text
	open, shown = screen, text
	message.Text = if message.RichText then text else (string.gsub(text, "<[^>]+>", ""))
	HudMask.SetShown(screen, true)
	if not again then
		Motion.Pop(card, POP.From, TweenInfo.new(POP.Time, Enum.EasingStyle.Back, Enum.EasingDirection.Out))
	end
	token += 1
	local mine = token
	task.delay(SETTINGS.Hold, function()
		if token == mine then
			open = nil
			HudMask.SetShown(screen, false)
		end
	end)
	return true
end

return Explain
