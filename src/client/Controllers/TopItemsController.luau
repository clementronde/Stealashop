--!strict
-- TopItemsController (Cantin 21/12 ; Features.TopItems / TopItemsDev, lu au démarrage) : remplit UI_TopItems, « les joueurs
-- qui ont un gros objet ». Serveur : TopItemsService ; réglages, textes et noms des attributs : Config/TopItems.
-- Aucun écran n'est construit ici : écran ou élément de Clément absent, rien ne s'affiche et rien ne casse.
--
--   - UI_HUD.TopItemsButton (tous les exemplaires, livrés Visible = false) : montré, ouvre et ferme l'écran ;
--   - CloseButton ; Tabs.ServerTab et Tabs.WorldTab (Selected visible sur l'onglet choisi) ; EmptyLabel si la liste est vide ;
--   - List.Template, une ligne par joueur (Row_<rang>) : RankLabel, PlayerName, ItemName (mutation comprise), ValueLabel
--     (« +$1.2M/s »), RarityLabel, WeightLabel et WhereLabel (liste du serveur seulement : « Alex's shop, floor 2 »),
--     Avatar et Icon (images), You (visible sur sa propre ligne).
-- Le client ne demande rien : il lit les deux attributs du Workspace, repeint quand ils changent et que l'écran est ouvert.
--
-- API (client) : TopItemsController.Open(), TopItemsController.GetState() -> { Open, Tab, Shown }   (bancs)

local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = Shared:WaitForChild("Config")
local Items = require(Config:WaitForChild("Items"))
local Mutations = require(Config:WaitForChild("Mutations"))
local Rarities = require(Config:WaitForChild("Rarities"))
local TopItems = require(Config:WaitForChild("TopItems"))
local Find = require(Shared:WaitForChild("Contract"):WaitForChild("Find"))
local Icons = require(Shared:WaitForChild("Contract"):WaitForChild("Icons"))
local Format = require(Shared:WaitForChild("Format"))
local ItemWeight = require(Shared:WaitForChild("ItemWeight"))
local LiveFeatures = require(Shared:WaitForChild("LiveFeatures"))
local Motion = require(script.Parent:WaitForChild("UI"):WaitForChild("Motion"))

type Tab = "Server" | "World"

local SCREEN = "UI_TopItems"
local HUD = "UI_HUD"
local HUD_BUTTON = "TopItemsButton"
local TAB_BUTTONS: { [Tab]: string } = { Server = "Tabs.ServerTab", World = "Tabs.WorldTab" }
local ATTRIBUTE: { [Tab]: string } = { Server = TopItems.ServerAttribute, World = TopItems.WorldAttribute }
local AVATAR = "rbxthumb://type=AvatarHeadShot&id=%d&w=150&h=150"
local MESSAGES = TopItems.Messages

local TopItemsController = {}

local localPlayer = Players.LocalPlayer
local screen: ScreenGui? = nil
local template: GuiObject? = nil
local templateIcon = "" -- image du Template, gardée pour un objet sans icône
local lines: { GuiObject } = {} -- lignes clonées, réutilisées
local isOpen = false
local tab: Tab = "Server"
local shownCount = 0
local bound: { [Instance]: boolean } = setmetatable({}, { __mode = "k" }) :: any -- boutons du HUD déjà branchés

local function setText(root: Instance, path: string, text: string)
	local found = Find.path(root, path)
	if found and (found:IsA("TextLabel") or found:IsA("TextButton")) then
		(found :: any).Text = text
	end
end

local function setImage(root: Instance, path: string, image: string)
	local found = Find.path(root, path)
	if found and (found:IsA("ImageLabel") or found:IsA("ImageButton")) then
		(found :: any).Image = image
	end
end

local function setVisible(root: Instance, path: string, visible: boolean)
	local found = Find.path(root, path)
	if found and found:IsA("GuiObject") then
		(found :: GuiObject).Visible = visible
	end
end

local function rowsOf(which: Tab): { TopItems.Row }
	local text = Workspace:GetAttribute(ATTRIBUTE[which])
	if type(text) ~= "string" then
		return {}
	end
	local ok, list = pcall(function(): any
		return HttpService:JSONDecode(text)
	end)
	return if ok then TopItems.Unpack(list) else {}
end

local function whereText(row: TopItems.Row): string
	if row.Floor == nil then
		return "" -- liste du monde : elle ne dit pas où est le joueur
	elseif row.UserId == localPlayer.UserId then
		return MESSAGES.YourShop
	end
	return string.format(if row.Floor == 2 then MESSAGES.UpperFloor else MESSAGES.Shop, row.Name)
end

local function paint(line: GuiObject, rank: number, row: TopItems.Row)
	local item = Items.ById[row.ItemId]
	local rarity = Rarities.ById[item.Rarity]
	setText(line, "RankLabel", `#{rank}`)
	setText(line, "PlayerName", row.Name)
	setText(line, "ItemName", Mutations.ItemName(item.DisplayName, { Size = row.Size, Effect = row.Effect }))
	setText(line, "ValueLabel", Format.income(row.Income))
	setText(line, "RarityLabel", if rarity then rarity.DisplayNameUpper else "")
	setText(line, "WeightLabel", if row.Weight then ItemWeight.Format(row.Weight) else "")
	setText(line, "WhereLabel", whereText(row))
	setImage(line, "Avatar", string.format(AVATAR, row.UserId))
	setImage(line, "Icon", Icons.get(row.ItemId) or templateIcon)
	setVisible(line, "You", row.UserId == localPlayer.UserId)
end

local function refresh()
	local gui, model = screen, template
	if gui == nil or not isOpen then
		return
	end
	for which, path in TAB_BUTTONS do
		setVisible(gui, `{path}.Selected`, which == tab)
	end
	local rows = rowsOf(tab)
	shownCount = if model then #rows else 0
	setVisible(gui, "EmptyLabel", #rows == 0)
	setText(gui, "EmptyLabel", if tab == "Server" then MESSAGES.EmptyServer else MESSAGES.EmptyWorld)
	if model == nil then
		return
	end
	for rank, row in rows do
		if rank > #lines then
			local clone = model:Clone()
			clone.Name = `Row_{rank}`
			clone.LayoutOrder = rank
			clone.Parent = model.Parent
			lines[rank] = clone
		end
		local line = lines[rank]
		paint(line, rank, row)
		line.Visible = true
	end
	for rank = #rows + 1, #lines do
		lines[rank].Visible = false
	end
end

local function close()
	isOpen = false
	if screen then
		Motion.Close(screen)
	end
end

local function open()
	if screen == nil then
		return
	end
	isOpen = true
	refresh()
	Motion.Open(screen)
end

local function onClick(element: Instance?, handler: () -> ())
	if element and element:IsA("GuiButton") then
		Motion.Activated(element :: GuiButton):Connect(handler)
	end
end

local function bind(gui: ScreenGui)
	screen = gui
	isOpen = false
	gui.Enabled = false -- fermé jusqu'au bouton du HUD
	lines = {}
	Motion.SetCloser(gui, close)
	onClick(Find.path(gui, "CloseButton"), close)
	for which, path in TAB_BUTTONS do
		onClick(Find.path(gui, path), function()
			tab = which :: any -- ancien solveur : la clé d'une boucle perd son type
			refresh()
		end)
	end
	local found = Find.path(gui, "List.Template")
	template = if found and found:IsA("GuiObject") then found :: GuiObject else nil
	if template then
		template.Visible = false
		local icon = Find.path(template, "Icon")
		templateIcon = if icon and icon:IsA("ImageLabel") then (icon :: ImageLabel).Image else ""
	end
end

-- Le bouton du HUD ne se montre que si l'écran est là.
local function bindHud(playerGui: Instance)
	local hud = playerGui:FindFirstChild(HUD)
	if hud == nil or screen == nil then
		return
	end
	for _, found in Find.all(hud, HUD_BUTTON) do
		if found:IsA("GuiButton") and not bound[found] then
			bound[found] = true
			found.Visible = true
			onClick(found, function()
				if isOpen then
					close()
				else
					open()
				end
			end)
		end
	end
end

function TopItemsController.Open()
	if not isOpen then
		open()
	end
end

function TopItemsController.GetState(): { Open: boolean, Tab: Tab, Shown: number }
	return { Open = isOpen, Tab = tab, Shown = shownCount }
end

function TopItemsController.Start()
	if not LiveFeatures.On("TopItems") then
		return
	end
	local playerGui = localPlayer:WaitForChild("PlayerGui")
	local function attach(child: Instance?)
		if child == nil then
			return
		end
		if child.Name == SCREEN and child:IsA("ScreenGui") then
			bind(child :: ScreenGui)
			bindHud(playerGui)
		elseif child.Name == HUD then
			bindHud(playerGui)
		end
	end
	playerGui.ChildAdded:Connect(attach) -- écran livré plus tard, ou recréé à la réapparition
	attach(playerGui:FindFirstChild(SCREEN))
	for _, attribute in ATTRIBUTE do
		Workspace:GetAttributeChangedSignal(attribute):Connect(refresh)
	end
end

return TopItemsController
