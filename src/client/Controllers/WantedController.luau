--!strict
-- WantedController (client ; Cantin 21/12, lancé le 22/12 ; Features.WantedList / WantedListDev) : remplit l'écran « WANTED » de
-- Clément, PlayerGui/UI_Wanted, avec les intrus présents dans la boutique du joueur local. Le serveur décide tout (WantedService,
-- remote Wanted) ; ce contrôleur n'envoie rien.
--   - Une copie de List.Template par intrus : Avatar (vignette Roblox du joueur), PlayerName (son nom affiché), Holding montré
--     s'il porte un objet volé ici, Cross cachée.
--   - Intrus sorti : Cross montrée d'un coup de tampon (Motion.Pop), la ligne part CROSS_TIME s après. Revenu avant : la croix
--     s'enlève et la ligne reste.
--   - Écran allumé seulement s'il reste une ligne. Un film d'ouverture le masque comme le reste du HUD (UI/HudMask, qui cache
--     tout écran hors de sa liste) ; il revient à la fin avec les intrus du moment.
--   - Sans l'écran : rien, aucun repli. Écran arrivé plus tard ou recopié (ResetOnSpawn) : rempli aussitôt.
-- Le code n'écrit que Enabled, les copies, leur LayoutOrder et ces quatre éléments. UI_TheftAlert n'est pas touché
-- (TheftAlertController). Interrupteur coupé : rien n'est branché.
--
-- API (client ; banc, barre de commande) :
--   WantedController.GetState() -> { { UserId: number, Name: string, Holding: boolean, Crossed: boolean } }   ordre d'arrivée

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Find = require(Shared:WaitForChild("Contract"):WaitForChild("Find"))
local LiveFeatures = require(Shared:WaitForChild("LiveFeatures"))
local HudMask = require(script.Parent:WaitForChild("UI"):WaitForChild("HudMask"))
local Motion = require(script.Parent:WaitForChild("UI"):WaitForChild("Motion"))

local SCREEN_NAME = "UI_Wanted"
local CROSS_TIME = 2.5 -- s, V0 : croix rouge visible avant que la ligne parte
local STAMP_FROM = 1.8 -- V0 : la croix arrive 1,8 fois trop grande et se pose, comme un tampon
local STAMP_INFO = TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.In) -- V0

type Entry = {
	UserId: number,
	Name: string,
	Holding: boolean,
	Crossed: boolean,
	Order: number,
	Visit: number, -- change à chaque retour : une sortie annulée ne retire pas la ligne
	Row: GuiObject?,
}

local WantedController = {}

local localPlayer = Players.LocalPlayer
local entries: { [number]: Entry } = {}
local counter = 0
local screen: ScreenGui? = nil
local avatars: { [number]: string } = {} -- vignettes déjà reçues

local function setVisible(row: Instance, name: string, on: boolean): GuiObject?
	local object = Find.path(row, name)
	if object and object:IsA("GuiObject") then
		object.Visible = on
		return object
	end
	return nil
end

local function setAvatar(row: Instance, userId: number)
	local image = Find.path(row, "Avatar")
	if image == nil or not image:IsA("ImageLabel") then
		return
	end
	local known = avatars[userId]
	if known then
		image.Image = known
		return
	end
	task.spawn(function()
		local ok, url = pcall(function(): string
			return (Players:GetUserThumbnailAsync(userId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size150x150))
		end)
		if ok and type(url) == "string" and url ~= "" then
			avatars[userId] = url
			image.Image = url
		end
	end)
end

-- Met la ligne de `entry` à jour, créée au besoin dans l'écran branché.
local function paint(entry: Entry)
	local gui = screen
	local template = if gui then Find.path(gui, "List.Template") else nil
	if template == nil or not template:IsA("GuiObject") then
		return
	end
	local row = entry.Row
	if row == nil then
		local copy = template:Clone()
		copy.Name = `Wanted_{entry.UserId}`
		copy.LayoutOrder = entry.Order
		local label = Find.path(copy, "PlayerName")
		if label and label:IsA("TextLabel") then
			label.Text = entry.Name
		end
		setAvatar(copy, entry.UserId)
		copy.Visible = true
		copy.Parent = template.Parent
		entry.Row = copy
		row = copy
	end
	setVisible(row :: GuiObject, "Holding", entry.Holding)
	setVisible(row :: GuiObject, "Cross", entry.Crossed)
end

local function refreshScreen()
	local gui = screen
	if gui then
		HudMask.SetShown(gui, next(entries) ~= nil)
	end
end

-- Branche l'écran `gui` (premier, ou copie neuve) : modèle caché, lignes refaites.
local function bind(gui: Instance)
	if gui.Name ~= SCREEN_NAME or not gui:IsA("ScreenGui") or gui == screen then
		return
	end
	screen = gui
	setVisible(gui, "List.Template", false)
	for _, entry in entries do
		entry.Row = nil
		paint(entry)
	end
	refreshScreen()
end

local function remove(entry: Entry)
	entries[entry.UserId] = nil
	local row = entry.Row
	if row then
		row:Destroy()
	end
	refreshScreen()
end

local function onWanted(userId: number, name: string, inside: boolean, holding: boolean)
	local found: Entry? = entries[userId]
	if inside then
		local current: Entry
		if found then
			current = found
		else
			counter += 1
			current = { UserId = userId, Name = name, Holding = holding, Crossed = false, Order = counter, Visit = 0 } :: Entry
			entries[userId] = current
		end
		if current.Crossed then
			current.Crossed = false
			current.Visit += 1
		end
		current.Holding = holding
		paint(current)
		refreshScreen()
		return
	end
	if found == nil or found.Crossed then
		return
	end
	local entry: Entry = found
	entry.Crossed = true
	entry.Holding = holding
	paint(entry)
	local cross = if entry.Row then Find.path(entry.Row, "Cross") else nil
	if cross and cross:IsA("GuiObject") then
		Motion.Pop(cross, STAMP_FROM, STAMP_INFO)
	end
	local visit = entry.Visit
	task.delay(CROSS_TIME, function()
		if entries[userId] == entry and entry.Crossed and entry.Visit == visit then
			remove(entry)
		end
	end)
end

function WantedController.GetState(): { { UserId: number, Name: string, Holding: boolean, Crossed: boolean } }
	local list: { Entry } = {}
	for _, entry in entries do
		table.insert(list, entry)
	end
	table.sort(list, function(a: Entry, b: Entry): boolean
		return a.Order < b.Order
	end)
	local out = {}
	for _, entry in list do
		table.insert(out, { UserId = entry.UserId, Name = entry.Name, Holding = entry.Holding, Crossed = entry.Crossed })
	end
	return out
end

function WantedController.Start()
	if not LiveFeatures.On("WantedList") then
		return
	end
	local Net = require(Shared:WaitForChild("Net"):WaitForChild("Net")) :: any
	Net.Client.Wanted:Connect(onWanted)
	local playerGui = localPlayer:WaitForChild("PlayerGui")
	playerGui.ChildAdded:Connect(bind)
	local present = playerGui:FindFirstChild(SCREEN_NAME)
	if present then
		bind(present)
	end
end

return WantedController
