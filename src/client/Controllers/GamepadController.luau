--!strict
-- GamepadController (a419, client ; demande de Cantin du 23/11 : jouable à la manette ; Config/Gamepad, Features.Gamepad,
-- aide Shared/Gamepad) : les menus à la manette. Sans Features.Gamepad, rien n'est branché.
--
-- Rôle :
--   - menu = ScreenGui allumé de PlayerGui qui porte l'attribut ScreenGroup (Config/Gamepad.MenuAttribute : le groupe
--     « Menu » de Clément, UI_Displayed compris, posé par son contrôleur), sauf s'il se ferme (Motion.GetState) ; s'il y
--     en a plusieurs, le plus haut (DisplayOrder). Sous-fenêtre : son premier descendant montré nommé dans Modals
--     (Confirm d'UI_Displayed, la confirmation YES / NO de la vente) ;
--   - à la manette seulement (Shared/Gamepad.IsActive), toutes les Tick s : si GuiService.SelectedObject n'est pas un objet
--     montré de la sous-fenêtre (sinon du menu), la sélection y revient : sur le dernier bouton choisi dans ce menu s'il
--     est encore utilisable, sinon sur son premier bouton utile (GuiButton montré, Selectable, hors Skip, le plus haut
--     puis le plus à gauche). Roblox calcule ensuite la navigation par la géométrie : aucun NextSelection* posé ici.
--     Aucun menu : une sélection restée dans un menu (fermé ou qui se ferme) ou cachée est rendue (nil), le perso
--     remarche ; une sélection ailleurs (le HUD, par le bouton Select de Roblox) est laissée. Retour au clavier, à la
--     souris ou au doigt : la sélection d'un menu est rendue ;
--   - ButtonB (ContextActionService, priorité Medium ; le receleur prend le sien plus haut, PawnShopController) : une
--     sous-fenêtre montrée → son annulation (UI_Displayed : DisplayedController.CancelSell, comme NoButton) ; sinon le
--     menu se ferme comme par sa croix (Motion.Dismiss : la fermeture de son contrôleur) et la sélection est rendue.
--     Aucun menu, ou un menu de KeepOnBack (UI_Offline, sans croix) : l'appui passe.
-- Cantin 18/12 (Features.GamepadSupport, Shared/Gamepad.SupportOn ; check-up agents-rapport/console.md) :
--   - menu aussi : un ScreenGui allumé qui a une fermeture de contrôleur (Motion.HasCloser : boutique Robux, récompenses,
--     Index… qui n'ont pas l'attribut ScreenGroup dans la place), ou une vue de Config/Gamepad.Popups (paliers
--     d'entraînement, vue des chances, cadeau, posés par-dessus la boutique Robux) : la sélection y va ; ButtonB ferme
--     une vue de Popups par la fonction de son module (comme sa croix) ;
--   - un cadre de Shared/Gamepad.Clickable (onglet cadre de Clément) compte comme un bouton : il peut être choisi, et
--     ButtonA sur lui (sélectionné) appelle son clic.
-- Cantin 23/12 (joueurs console ; Features.GamepadSupport ; agents-rapport/manette-2312.md) :
--   - cartes de Config/Gamepad.Cards (UI_Revenge, bandeau « Unlock », conseil après une capture, pub du tapis…) : la sélection
--     n'y va jamais d'elle-même ; ButtonB les ferme seulement sans fenêtre ouverte ni pose d'un objet en cours ; quand le joueur
--     entre dans les boutons de l'écran (Select), la sélection part sur leur premier bouton ;
--   - une vue de Popups marquée Calm (sondage) ouverte pendant que le joueur est occupé reste une carte jusqu'à sa fermeture ;
--   - sans fenêtre ni carte, ButtonB rend la sélection restée dans le HUD (le perso remarche).
-- L-980 (24/12 ; Features.PadFixes2412, Shared/Gamepad.FixesOn) :
--   - vues de Popups marquées Fixes (UI_Feedback, UI_CashOffer) : fenêtres comme les autres ; coupé : rien, comme avant ;
--   - aides des touches de Clément (Config/Gamepad.Hints, facultatives) : L1 et R1 tant que le joueur est à la manette, B tant
--     qu'une fenêtre que B ferme est ouverte ; cachées dès qu'il reprend la souris, le clavier ou le doigt.
-- Seuls sont touchés : GuiService.SelectedObject, et Visible et l'image de ces aides. Rien de créé dans l'UI.
--
-- API (client ; bancs, barre de commande) :
--   GamepadController.Update()                 revoit la sélection tout de suite (comme à chaque Tick)
--   GamepadController.Back() -> boolean        comme ButtonB ; true si une confirmation ou un menu a été fermé
--   GamepadController.PressA(input) -> boolean comme ButtonA (GamepadSupport) ; true si un cadre de Clickable a cliqué
--   GamepadController.GetState() -> { Active: boolean, Menu: string?, Selected: string? }

local Players = game:GetService("Players")
-- GuiService et ContextActionService : pris au démarrage, et seulement avec Features.Gamepad (voir Start).
local GuiService: GuiService = nil :: any
local ContextActionService: ContextActionService = nil :: any
local UserInputService = game:GetService("UserInputService")

local Gamepad = require(game:GetService("ReplicatedStorage"):WaitForChild("Shared"):WaitForChild("Gamepad"))
local Motion = require(script.Parent:WaitForChild("UI"):WaitForChild("Motion"))

local BACK_ACTION = "GamepadBack"
-- Annulation de la sous-fenêtre d'un menu : contrôleur et fonction de son API (comme son bouton NO).
local CANCELS: { [string]: { module: string, fn: string } } = {
	UI_Displayed = { module = "DisplayedController", fn = "CancelSell" },
}

local GamepadController = {}

local localPlayer = Players.LocalPlayer
local settings: any = nil -- Config/Gamepad, lu au démarrage
local remembered: { [Instance]: GuiObject } = {} -- menu → dernier bouton choisi (vidé quand le menu change)
local lastMenu: ScreenGui? = nil
local siblings: { [string]: any } = {}
local cards: { [Instance]: boolean } = {} -- vue Calm ouverte pendant que le joueur est occupé : une carte jusqu'à sa fermeture
local hadSelection = false -- une sélection au passage précédent
local hintsShown = false -- une aide des touches a été montrée depuis le dernier passage hors manette

local function sibling(name: string): any
	local found = siblings[name]
	if found == nil then
		local module: Instance? = script.Parent
		for _, part in string.split(name, "/") do -- « RobuxShop/TrainingTiers » : sous-dossier des contrôleurs
			module = if module then module:FindFirstChild(part) else nil
		end
		local ok, result = false, nil
		if module and module:IsA("ModuleScript") then
			ok, result = pcall(require, module)
		end
		found = if ok and type(result) == "table" then result else false
		siblings[name] = found
	end
	return if found then found else nil
end

-- Montré : lui et ses parents visibles, jusqu'à son écran allumé.
local function shown(object: Instance): boolean
	local current: Instance? = object
	while current do
		if current:IsA("LayerCollector") then
			return (current :: LayerCollector).Enabled
		elseif current:IsA("GuiObject") and not (current :: GuiObject).Visible then
			return false
		end
		current = current.Parent
	end
	return false
end

-- GamepadSupport : vue de Config/Gamepad.Popups (son module et sa fermeture), sinon nil.
local function popupOf(gui: Instance): { Module: string, Close: string, Calm: boolean? }?
	local popups = settings.Popups
	if popups == nil or not Gamepad.SupportOn() then
		return nil
	end
	local spec = popups[gui.Name]
	return if spec and spec.Fixes and not Gamepad.FixesOn() then nil else spec
end

local function isMenu(gui: Instance): boolean
	if not gui:IsA("ScreenGui") or cards[gui] then
		return false
	end
	local group = gui:GetAttribute(settings.MenuAttribute)
	if type(group) == "string" and group ~= "" then
		return true
	end
	return Gamepad.SupportOn() and (Motion.HasCloser(gui :: ScreenGui) or popupOf(gui) ~= nil)
end

local function inMenu(object: Instance): boolean
	local gui = object:FindFirstAncestorWhichIsA("ScreenGui")
	return gui ~= nil and isMenu(gui)
end

local function topMenu(): ScreenGui?
	local playerGui = localPlayer:FindFirstChildOfClass("PlayerGui")
	if playerGui == nil then
		return nil
	end
	local best: ScreenGui? = nil
	for _, child in playerGui:GetChildren() do
		if isMenu(child) then
			local gui = child :: ScreenGui
			local top = best
			if gui.Enabled and Motion.GetState(gui) ~= "Closing" and (top == nil or gui.DisplayOrder >= top.DisplayOrder) then
				best = gui
			end
		end
	end
	return best
end

local function select(object: GuiObject?)
	if GuiService.SelectedObject ~= object then
		GuiService.SelectedObject = object
	end
end

-- Objet porté, dans un magasin, ouverture, vigile aux trousses ou outil en main : les commandes restent au jeu.
local function playing(): boolean
	for _, name in { "Carrying", "StealthStore" } do
		if localPlayer:GetAttribute(name) ~= nil then
			return true
		end
	end
	local character = localPlayer.Character
	if localPlayer:GetAttribute("RevealProtected") == true or (character and character:FindFirstChildOfClass("Tool") ~= nil) then
		return true
	end
	local chase = sibling("ChaseController")
	return chase ~= nil and chase.IsChased() == true
end

-- La carte à l'écran (la plus haute) et sa fermeture. Relève d'abord les vues Calm : carte si le joueur est occupé.
local function topCard(): (ScreenGui?, { Module: string, Close: string }?)
	local playerGui = localPlayer:FindFirstChildOfClass("PlayerGui")
	if playerGui == nil or not Gamepad.SupportOn() then
		table.clear(cards)
		return nil, nil
	end
	local best: ScreenGui?, bestSpec: { Module: string, Close: string }? = nil, nil
	for name, spec in settings.Popups do
		local gui = if spec.Calm then playerGui:FindFirstChild(name) else nil
		if gui and gui:IsA("ScreenGui") then
			if not gui.Enabled then
				cards[gui] = nil
			elseif cards[gui] or playing() then
				local selected = GuiService.SelectedObject
				if not cards[gui] and selected and selected:IsDescendantOf(gui) then
					select(nil) -- poursuite commencée sondage ouvert : le perso court tout de suite
				end
				cards[gui] = true
				best, bestSpec = gui, spec
			end
		end
	end
	for name, spec in settings.Cards do
		local gui = playerGui:FindFirstChild(name)
		if gui and gui:IsA("ScreenGui") and gui.Enabled and Motion.GetState(gui) ~= "Closing" and (best == nil or gui.DisplayOrder >= best.DisplayOrder) then
			best, bestSpec = gui, spec
		end
	end
	return best, bestSpec
end

local function modalOf(gui: ScreenGui): GuiObject?
	for _, name in settings.Modals do
		local found = gui:FindFirstChild(name, true)
		if found and found:IsA("GuiObject") and shown(found) then
			return found :: GuiObject
		end
	end
	return nil
end

local function usable(object: Instance): boolean
	if not object:IsA("GuiButton") and not (object:IsA("GuiObject") and Gamepad.ClickHandler(object) ~= nil) then
		return false
	end
	local button = object :: GuiObject
	local holder = button.Parent
	if holder and holder:IsA("GuiButton") and table.find(settings.Skip, holder.Name) ~= nil then
		return false -- le dessin cliquable posé dans une croix (UI_NextPurchase)
	end
	if not button.Selectable or (button :: any).Interactable == false or table.find(settings.Skip, button.Name) ~= nil then
		return false
	end
	local size = button.AbsoluteSize
	return size.X > 0 and size.Y > 0 and shown(button)
end

-- Le premier bouton utile : le plus haut, puis le plus à gauche (même ligne à RowTolerance px près).
local function firstIn(layer: Instance): GuiObject?
	local tolerance = settings.RowTolerance
	local best: GuiObject? = nil
	local bestX, bestY = 0, 0
	for _, descendant in layer:GetDescendants() do
		if usable(descendant) then
			local point = (descendant :: GuiObject).AbsolutePosition
			if best == nil or point.Y < bestY - tolerance or (math.abs(point.Y - bestY) <= tolerance and point.X < bestX) then
				best, bestX, bestY = descendant :: GuiObject, point.X, point.Y
			end
		end
	end
	return best
end

-- La sélection d'un menu rendue (retour au clavier, à la souris ou au doigt).
local function release()
	local selected = GuiService.SelectedObject
	if selected and inMenu(selected) then
		select(nil)
	end
end

local function keptOnBack(menu: ScreenGui): boolean
	return table.find(settings.KeepOnBack, menu.Name) ~= nil
end

-- L-980 : aides des touches de Clément ; `menu` = la fenêtre du dessus, `active` faux : toutes cachées. Une aide absente : rien.
local function showHints(active: boolean, menu: ScreenGui?)
	hintsShown = active
	local playerGui = localPlayer:FindFirstChildOfClass("PlayerGui")
	for name, spec in settings.Hints do
		local gui = if playerGui then playerGui:FindFirstChild(spec.Screen) else nil
		local hint = if gui then gui:FindFirstChild(name, true) else nil
		if hint and hint:IsA("GuiObject") then
			local on = active and (spec.Key ~= "Back" or (menu ~= nil and not keptOnBack(menu)))
			local icon = if hint:IsA("ImageLabel") then hint else hint:FindFirstChild(settings.HintIcon, true)
			local image = if on and icon and icon:IsA("ImageLabel") then Gamepad.KeyImage(settings[spec.Key]) else ""
			if image ~= "" and (icon :: ImageLabel).Image ~= image then
				(icon :: ImageLabel).Image = image
			end
			if hint.Visible ~= on then
				hint.Visible = on
			end
		end
	end
end

local function update()
	local active = settings ~= nil and Gamepad.IsActive()
	local hints = active and Gamepad.FixesOn()
	if hintsShown and not hints then
		showHints(false, nil)
	end
	if not active then
		return
	end
	local selected = GuiService.SelectedObject
	local card = topCard()
	local entered = selected ~= nil and not hadSelection -- le joueur vient d'entrer dans les boutons de l'écran (Select)
	hadSelection = selected ~= nil
	local menu = topMenu()
	if hints then
		showHints(true, menu)
	end
	if menu ~= lastMenu then
		lastMenu = menu
		table.clear(remembered) -- menu ouvert (ou changé) : son premier bouton
	end
	if menu == nil then
		if selected and (inMenu(selected) or not shown(selected)) then
			select(nil) -- menu fermé : le perso remarche
			hadSelection = false
		elseif selected and entered and card and not selected:IsDescendantOf(card) then
			local target = firstIn(card)
			if target then
				select(target)
			end
		end
		return
	end
	local layer: Instance = modalOf(menu) or menu
	if selected and selected:IsDescendantOf(layer) and shown(selected) then
		if layer == menu then
			remembered[menu] = selected
		end
		return
	end
	local last = if layer == menu then remembered[menu] else nil
	local target: GuiObject? = if last and last:IsDescendantOf(menu) and usable(last) then last else firstIn(layer)
	if target then
		select(target)
	end
end

-- Aucune fenêtre : ferme la carte montrée, sinon rend la sélection restée dans le HUD. Rien pendant la pose d'un objet
-- (InventoryController : ButtonB l'arrête).
local function backInGame(card: ScreenGui?, spec: { Module: string, Close: string }?): boolean
	local inventory = sibling("InventoryController")
	if inventory and inventory.GetState().Placing ~= nil then
		return false
	end
	local selected = GuiService.SelectedObject
	if card and spec then
		local api = sibling(spec.Module)
		local fn = if api then api[spec.Close] else nil
		if type(fn) == "function" and fn() ~= false then
			if selected and selected:IsDescendantOf(card) then
				select(nil)
			end
			return true
		end
	end
	if selected then
		select(nil)
		return true
	end
	return false
end

local function back(): boolean
	if settings == nil then
		return false
	end
	local card, cardSpec = topCard()
	local menu = topMenu()
	if menu == nil and Gamepad.SupportOn() then
		return backInGame(card, cardSpec)
	elseif menu == nil or keptOnBack(menu) then
		return false
	end
	local popup = popupOf(menu)
	if popup then
		local api = sibling(popup.Module)
		local fn = if api then api[popup.Close] else nil
		if type(fn) == "function" then
			local selected = GuiService.SelectedObject
			if selected and selected:IsDescendantOf(menu) then
				select(nil)
			end
			fn()
			return true
		end
	end
	if modalOf(menu) then
		local cancel = CANCELS[menu.Name]
		local api = if cancel then sibling(cancel.module) else nil
		local fn = if api and cancel then api[cancel.fn] else nil
		if type(fn) == "function" then
			fn()
			return true
		end
		-- Sans annulation connue : le menu se ferme (sa fermeture cache la sous-fenêtre).
	end
	local selected = GuiService.SelectedObject
	if selected and selected:IsDescendantOf(menu) then
		select(nil)
	end
	Motion.Dismiss(menu)
	return true
end

local function onBack(_action: string, state: Enum.UserInputState, _input: InputObject): Enum.ContextActionResult
	if state ~= Enum.UserInputState.Begin then
		return Enum.ContextActionResult.Pass
	end
	return if back() then Enum.ContextActionResult.Sink else Enum.ContextActionResult.Pass
end

-- GamepadSupport : ButtonA sur un cadre de Shared/Gamepad.Clickable sélectionné (Roblox ne clique que les GuiButton).
local function onPadInput(input: InputObject, _processed: boolean): boolean
	if settings == nil or input.KeyCode ~= Enum.KeyCode.ButtonA or not Gamepad.SupportOn() then
		return false
	end
	local selected = GuiService.SelectedObject
	if selected == nil or selected:IsA("GuiButton") or not shown(selected) then
		return false
	end
	local handler = Gamepad.ClickHandler(selected)
	if handler then
		handler()
		return true
	end
	return false
end

function GamepadController.Update()
	update()
end

function GamepadController.Back(): boolean
	return back()
end

function GamepadController.PressA(input: InputObject): boolean -- bancs : comme l'appui de ButtonA (UserInputService)
	return onPadInput(input, true)
end

function GamepadController.GetState(): { Active: boolean, Menu: string?, Selected: string? }
	local menu = if settings then topMenu() else nil
	local selected = if settings then GuiService.SelectedObject else nil
	return {
		Active = Gamepad.IsActive(),
		Menu = if menu then menu.Name else nil,
		Selected = if selected then selected:GetFullName() else nil,
	}
end

-- Cantin 21/12 (joueurs console) : sur console, Roblox demande de cacher la fenêtre de chat (console-guidelines, « No chat
-- window »). Seulement sur console (IsTenFootInterface) : un PC avec une manette garde son chat. Même interrupteur que le
-- reste de la manette (GamepadSupport). Renvoie vrai si le chat a été caché.
function GamepadController.HideConsoleChat(): boolean
	if not Gamepad.SupportOn() or (GuiService :: any) == nil or GuiService:IsTenFootInterface() ~= true then
		return false
	end
	local chat = game:GetService("TextChatService")
	for _, className in { "ChatWindowConfiguration", "ChatInputBarConfiguration" } do
		local found = chat:FindFirstChildOfClass(className)
		if found then
			(found :: any).Enabled = false
		end
	end
	return true
end

function GamepadController.Start()
	local wanted = Gamepad.Config()
	if wanted == nil then
		return -- Features.Gamepad coupé (ou Config/Gamepad absent) : rien de branché
	end
	local ok, message = pcall(function()
		GuiService = game:GetService("GuiService")
		ContextActionService = game:GetService("ContextActionService")
		ContextActionService:BindActionAtPriority(BACK_ACTION, onBack, false, Enum.ContextActionPriority.Medium.Value, wanted.Back)
	end)
	if not ok then
		warn(`[Gamepad] menus à la manette non branchés : {message}`)
		return
	end
	settings = wanted
	local chatOk, chatMessage = pcall(GamepadController.HideConsoleChat)
	if not chatOk then
		warn(`[Gamepad] chat de la console non caché : {chatMessage}`)
	end
	UserInputService.InputBegan:Connect(function(input: InputObject, processed: boolean)
		local ok, message = pcall(onPadInput, input, processed)
		if not ok then
			warn(`[Gamepad] ButtonA sur un cadre : {message}`)
		end
	end)
	Gamepad.OnChanged(function(active: boolean)
		update()
		if not active then
			release()
		end
	end)
	task.spawn(function()
		while true do
			task.wait(settings.Tick)
			local ok, message = pcall(function()
				update()
			end)
			if not ok then
				warn(`[Gamepad] sélection du menu : {message}`)
				task.wait(5) -- pas une ligne par Tick
			end
		end
	end)
end

return GamepadController
