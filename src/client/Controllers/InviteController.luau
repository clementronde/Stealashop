--!strict
-- InviteController (L-057, client) : le bouton InviteButton de l'écran UI_HUD de Clément (dans son
-- cadre SocialRow, en bas à droite) ouvre l'invitation d'amis de Roblox. Aucun bonus : ses valeurs
-- ne sont pas fixées (L-057). RewardsButton, à côté, est branché par RewardsController (DEV-101).
--
-- Un clic : SocialService:CanSendGameInviteAsync(joueur), puis, si Roblox le permet,
-- SocialService:PromptGameInvite(joueur). Les deux dans des pcall, dans une tâche à part : l'écran
-- ne se bloque jamais pendant que Roblox répond. Un clic pendant une demande en cours est ignoré.
-- Pas permis (réglages de confidentialité du compte, par exemple) ou erreur de Roblox : rien ne
-- s'ouvre, une ligne dans la sortie en Studio, et le joueur peut réessayer.
--
-- L'élément est cherché par son nom parmi les descendants de l'écran (Contract/Find) : SocialRow est
-- un cadre décoratif. Seul Activated est écouté (2.2, « Libre pour Ironix ») : ni texte, ni
-- visibilité, ni style. Roblox copie UI_HUD de StarterGui dans PlayerGui ; un écran recréé
-- (ResetOnSpawn) est rebranché. Rien n'est envoyé au serveur. API (client) : InviteController.Prompt()
-- (vague 50 : ouvre l'invitation, pour la zone du noob du hub, HubController).

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local SocialService = game:GetService("SocialService")

local Find = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Contract"):WaitForChild("Find"))

local SCREEN = "UI_HUD" -- contrat 2.2
local BUTTON = "InviteButton" -- nom de Clément (L-057), au contrat UI

local IS_STUDIO = RunService:IsStudio()

local localPlayer = Players.LocalPlayer

local InviteController = {}

-- a290 (L-270) : signal de clic de Controllers/UI/Motion.Activated (relâché dans le bord du bouton écrasé par
-- Press = Squash compris, un seul clic par appui) ; sans Motion (banc), l'Activated de Roblox.
local function clicked(button: GuiButton): RBXScriptSignal
	local ui = script.Parent:FindFirstChild("UI")
	local module = if ui then ui:FindFirstChild("Motion") else nil
	if module and module:IsA("ModuleScript") then
		local ok, motion = pcall(require, module)
		if ok and type(motion) == "table" and type((motion :: any).Activated) == "function" then
			return (motion :: any).Activated(button)
		end
	end
	return button.Activated
end


local bound: { [Instance]: boolean } = setmetatable({}, { __mode = "k" }) :: any
local pending = false -- une demande à Roblox est en cours
local said: { [string]: boolean } = {}

local function sayOnce(key: string, message: string)
	if IS_STUDIO and not said[key] then
		said[key] = true
		warn(`[InviteController] {message}`)
	end
end

local function canInvite(): boolean
	return SocialService:CanSendGameInviteAsync(localPlayer)
end

local function prompt(): boolean
	SocialService:PromptGameInvite(localPlayer)
	return true
end

local function invite(wanted: (() -> boolean)?)
	if pending then
		return
	end
	pending = true
	local ok, allowed = pcall(canInvite)
	if not ok then
		if IS_STUDIO then
			warn(`[InviteController] CanSendGameInviteAsync : {allowed}`)
		end
	elseif allowed ~= true then
		if IS_STUDIO then
			print("[InviteController] Roblox ne permet pas d'inviter depuis ce compte : rien ne s'ouvre")
		end
	elseif wanted == nil or wanted() then -- Roblox répond parfois plusieurs secondes après
		local shown, err = pcall(prompt)
		if not shown and IS_STUDIO then
			warn(`[InviteController] PromptGameInvite : {err}`)
		end
	end
	pending = false
end

local function bind(gui: Instance)
	if bound[gui] then
		return
	end
	local found = Find.path(gui, BUTTON)
	if found == nil or not found:IsA("GuiButton") then
		local problem = if found then `n'est pas un bouton ({found.ClassName})` else "introuvable"
		sayOnce(`button:{problem}`, `{SCREEN}.{BUTTON} {problem} : le bouton Invite ne fait rien (L-057)`)
		return
	end
	local button = found :: GuiButton
	bound[gui] = true
	clicked(button):Connect(function()
		task.spawn(invite, nil)
	end)
end

-- Vague 50 (L-165 point 2, a160) : la zone du noob du hub (HubController) ouvre l'invitation comme le bouton. `wanted`, relu quand
-- Roblox a répondu : faux, rien ne s'ouvre (le joueur a déjà quitté la zone).
function InviteController.Prompt(wanted: (() -> boolean)?)
	task.spawn(invite, wanted)
end

function InviteController.Start()
	local playerGui = localPlayer:WaitForChild("PlayerGui")
	playerGui.ChildAdded:Connect(function(child: Instance)
		if child.Name == SCREEN and child:IsA("ScreenGui") then
			bind(child)
		end
	end)
	local existing = playerGui:FindFirstChild(SCREEN)
	if existing and existing:IsA("ScreenGui") then
		bind(existing)
	end
end

return InviteController
