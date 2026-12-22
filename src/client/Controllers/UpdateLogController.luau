--!strict
-- UpdateLogController (Cantin 21/12 ; Features.UpdateLogTab / UpdateLogTabDev, lu au démarrage) : remplit UI_UpdateLog, les
-- mises à jour du jeu, avec Config/UpdateLog (la plus récente en haut). Client seul : ni remote, ni sauvegarde.
-- Aucun écran n'est construit ici : écran ou élément de Clément absent, rien ne s'affiche et rien ne casse.
--
--   - UpdatesButton (tous les exemplaires de UI_HUD et de UI_Settings, livrés Visible = false) : montré, ouvre et ferme ;
--   - CloseButton ; List.Template, un cadre par mise à jour (Update_<numéro>) : UpdateTitle, NumberLabel (« UPDATE 6 »),
--     LinesLabel (un seul texte, une ligne « • … » par nouveauté), Latest (visible sur la plus récente seulement).
--
-- API (client) : UpdateLogController.Open(), UpdateLogController.IsOpen() -> boolean   (bancs)

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local UpdateLog = require(Shared:WaitForChild("Config"):WaitForChild("UpdateLog"))
local Find = require(Shared:WaitForChild("Contract"):WaitForChild("Find"))
local LiveFeatures = require(Shared:WaitForChild("LiveFeatures"))
local Motion = require(script.Parent:WaitForChild("UI"):WaitForChild("Motion"))

local SCREEN = "UI_UpdateLog"
local BUTTON = "UpdatesButton"
local BUTTON_SCREENS = { "UI_HUD", "UI_Settings" }

local UpdateLogController = {}

local localPlayer = Players.LocalPlayer
local screen: ScreenGui? = nil
local isOpen = false
local bound: { [Instance]: boolean } = setmetatable({}, { __mode = "k" }) :: any -- boutons déjà branchés

local function close()
	isOpen = false
	if screen then
		Motion.Close(screen)
	end
end

local function open()
	if screen then
		isOpen = true
		Motion.Open(screen)
	end
end

local function setText(root: Instance, path: string, text: string)
	local found = Find.path(root, path)
	if found and found:IsA("TextLabel") then
		(found :: TextLabel).Text = text
	end
end

local function fill(template: GuiObject)
	template.Visible = false
	for index, update in UpdateLog.List do
		local entry = template:Clone()
		entry.Name = `Update_{update.Number}`
		entry.LayoutOrder = index
		setText(entry, "UpdateTitle", update.Title)
		setText(entry, "NumberLabel", `UPDATE {update.Number}`)
		setText(entry, "LinesLabel", "• " .. table.concat(update.Lines, "\n• "))
		local latest = Find.path(entry, "Latest")
		if latest and latest:IsA("GuiObject") then
			(latest :: GuiObject).Visible = index == 1
		end
		entry.Visible = true
		entry.Parent = template.Parent
	end
end

local function bind(gui: ScreenGui)
	screen = gui
	isOpen = false
	gui.Enabled = false -- fermé jusqu'au bouton
	Motion.SetCloser(gui, close)
	local closeButton = Find.path(gui, "CloseButton")
	if closeButton and closeButton:IsA("GuiButton") then
		Motion.Activated(closeButton :: GuiButton):Connect(close)
	end
	local template = Find.path(gui, "List.Template")
	if template and template:IsA("GuiObject") then
		fill(template :: GuiObject)
	end
end

-- Un bouton ne se montre que si l'écran est là.
local function bindButtons(playerGui: Instance)
	if screen == nil then
		return
	end
	for _, name in BUTTON_SCREENS do
		local gui = playerGui:FindFirstChild(name)
		local buttons: { Instance } = if gui then Find.all(gui, BUTTON) else {}
		for _, found in buttons do
			if found:IsA("GuiButton") and not bound[found] then
				bound[found] = true
				found.Visible = true
				Motion.Activated(found :: GuiButton):Connect(function()
					if isOpen then
						close()
					else
						open()
					end
				end)
			end
		end
	end
end

function UpdateLogController.Open()
	if not isOpen then
		open()
	end
end

function UpdateLogController.IsOpen(): boolean
	return isOpen
end

function UpdateLogController.Start()
	if not LiveFeatures.On("UpdateLogTab") then
		return
	end
	local playerGui = localPlayer:WaitForChild("PlayerGui")
	local function attach(child: Instance?)
		if child == nil then
			return
		end
		if child.Name == SCREEN and child:IsA("ScreenGui") then
			bind(child :: ScreenGui)
			bindButtons(playerGui)
		elseif table.find(BUTTON_SCREENS, child.Name) then
			bindButtons(playerGui)
		end
	end
	playerGui.ChildAdded:Connect(attach) -- écran livré plus tard, ou recréé à la réapparition
	attach(playerGui:FindFirstChild(SCREEN))
end

return UpdateLogController
