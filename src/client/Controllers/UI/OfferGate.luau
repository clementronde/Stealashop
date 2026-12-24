--!strict
-- OfferGate (client ; Cantin 22/12, L-977 et L-979 point 3) : la porte commune de tout ce que le jeu montre de lui-même après le
-- tuto (accord des notifications, offre de Speed, Starter Pack, Free Gift, conseil après une capture, bandeau « Unlock », carte
-- de la pub du tapis). Ordre et écarts : Shared/AutoOffer. Module d'aide (sous-dossier UI : le Loader ne le démarre pas).
-- Features.OneOfferAtATime / …Dev, relu à chaque appel ; coupé : Turn dit toujours oui, Want, Show et Hide ne font rien, chaque
-- contrôleur garde sa seule garde d'avant. Une fenêtre ouverte par le joueur ne passe pas par ici : elle s'ouvre toujours, et
-- Busy fait attendre (ou s'effacer) les nôtres.
--
-- API :
--   OfferGate.Switch(name) -> boolean      interrupteur X, ou XDev dans le jeu DEV
--   OfferGate.On() -> boolean              la file commune est allumée
--   OfferGate.Busy(except?) -> boolean     moment où rien ne s'ouvre seul : tuto, masque du HUD (film d'ouverture, poursuite,
--                                          capture), autre fenêtre que `except`, objet porté, dans un magasin, vigile aux trousses
--   OfferGate.Turn(key) / Show(key) / Hide(key) / Want(key, on) / Mine(key)   AutoOffer, à l'heure du client
--   OfferGate.WaitTurn(key, screen?, ready?) -> boolean   attend son tour, AutoOffer.ContextWait s au plus ; vrai : c'est à elle,
--                                          noté affiché. screen() : son écran, pas compté comme une autre fenêtre ; ready() : une
--                                          condition de plus. Attend (yield).
--   OfferGate.HideWhenClosed(key, gui)     Hide(key) dès que cet écran s'éteint ; caché par un masque du HUD, il va revenir :
--                                          sa place est gardée (Features.ScreenFixes2212, HudMask.FixesOn)

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = Shared:WaitForChild("Config")
local features = require(Config:WaitForChild("Features")) :: any

local WATCH = 0.5

-- Module facultatif (bancs à liste de modules fixe) : nil s'il manque ou s'il est en erreur.
local function optional(parent: Instance?, name: string): any
	local module = if parent then parent:FindFirstChild(name) else nil
	if module == nil or not module:IsA("ModuleScript") then
		return nil
	end
	local ok, result = pcall(require, module :: any)
	return if ok and type(result) == "table" then result else nil
end

local AutoOffer = optional(Shared, "AutoOffer")
local FreeGiftAutoOpen = optional(Shared, "FreeGiftAutoOpen") -- OtherWindow
local HudMask = optional(script.Parent, "HudMask")
local isDevGame = (function(): boolean
	local ids = optional(Config, "ProductIds")
	return ids ~= nil and ids.IsDev == true
end)()

local OfferGate = {}

function OfferGate.Switch(name: string): boolean
	return features[name] == true or (features[name .. "Dev"] == true and isDevGame)
end

function OfferGate.On(): boolean
	return AutoOffer ~= nil and OfferGate.Switch("OneOfferAtATime")
end

function OfferGate.Busy(except: Instance?): boolean
	local player = Players.LocalPlayer
	local step = player:GetAttribute("TutorialStep")
	if type(step) == "number" and step > 0 then
		return true
	end
	if player:GetAttribute("Carrying") ~= nil or player:GetAttribute("StealthStore") ~= nil then
		return true
	end
	if HudMask ~= nil and type(HudMask.IsActive) == "function" and (HudMask :: any).IsActive() == true then
		return true
	end
	local controllers = script.Parent.Parent
	local chase = optional(controllers, "ChaseController")
	if chase ~= nil and type(chase.IsChased) == "function" then
		local ok, chased = pcall(chase.IsChased)
		if ok and chased == true then
			return true
		end
	end
	return FreeGiftAutoOpen ~= nil and FreeGiftAutoOpen.OtherWindow(player:FindFirstChildOfClass("PlayerGui"), except) == true
end

function OfferGate.Turn(key: string): boolean
	return not OfferGate.On() or AutoOffer.Turn(key, os.clock())
end

function OfferGate.Show(key: string)
	if OfferGate.On() then
		AutoOffer.Show(key, os.clock())
	end
end

-- Hide et Want(false) passent aussi file coupée : rien ne reste noté si elle est coupée en route.
function OfferGate.Hide(key: string)
	if AutoOffer ~= nil then
		AutoOffer.Hide(key, os.clock())
	end
end

function OfferGate.Want(key: string, on: boolean)
	if AutoOffer ~= nil then
		AutoOffer.Want(key, on and OfferGate.On())
	end
end

function OfferGate.Mine(key: string): boolean
	return AutoOffer ~= nil and AutoOffer.Current() == key
end

function OfferGate.WaitTurn(key: string, screen: (() -> Instance?)?, ready: (() -> boolean)?): boolean
	local limit = os.clock() + (if AutoOffer ~= nil then AutoOffer.ContextWait else 0)
	OfferGate.Want(key, true)
	repeat
		if not OfferGate.Busy(if screen then screen() else nil) and (ready == nil or ready()) and OfferGate.Turn(key) then
			OfferGate.Show(key)
			return true
		end
		task.wait(WATCH)
	until os.clock() >= limit
	OfferGate.Want(key, false)
	return false
end

local function isShown(gui: ScreenGui): boolean
	if HudMask ~= nil and type(HudMask.FixesOn) == "function" and (HudMask :: any).FixesOn() then
		return (HudMask :: any).IsShown(gui)
	end
	return gui.Enabled
end

function OfferGate.HideWhenClosed(key: string, gui: ScreenGui)
	task.spawn(function()
		while OfferGate.Mine(key) and gui.Parent ~= nil and isShown(gui) do
			task.wait(WATCH)
		end
		OfferGate.Hide(key)
	end)
end

return OfferGate
