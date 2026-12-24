--!strict
-- TheftScreensController (client ; L-1002, Clément et Cantin 22/12) : les deux écrans d'un vol réussi entre joueurs.
--   - UI_Revenge (Features.Revenge / RevengeDev), chez la victime : « GET IT BACK », racheter une copie de l'objet volé. Une offre
--     par vol (remote RevengeOffer) ; le bouton n'envoie que l'identifiant du vol (RevengeBuy), le serveur décide de tout
--     (RevengeService) et répond par RevengeState. Achats fermés (Shared/TheftScreens, Monetization.RevengeOfferFor) : l'écran et
--     son prix se voient, le bouton dit CLOSED_TEXT, un toucher affiche un message et n'envoie rien.
--     Quand : l'alerte de vol éteinte depuis CALM s, et jamais pendant le tuto, un objet porté, une poursuite, un film, une
--     capture, une autre fenêtre, une annonce du haut, des cartes WANTED (busy). Il reste REVENGE_TIME s (compte arrêté pendant
--     l'achat). Dérangé : rangé, il revient après pour le temps qui lui reste. Plusieurs vols : le plus fort en $/s d'abord.
--   - UI_StealWin (Features.StealWin / StealWinDev), chez le voleur : « YOU STOLE IT! », WIN_TIME s ou jusqu'au toucher, à la place
--     de la carte ITEM SECURED de UI_Escape (CoverEscape, appelé par UiFeelController ; flash, sons et FX_Escape restent). Les
--     messages du bas attendent sa fin. Pendant le tuto, écran absent ou vol au bot : la carte d'avant.
-- Une seule carte à la fois ; pendant ce temps, la rangée du haut du HUD est cachée (HudMask, masque inverse), ce qui fait aussi
-- attendre les offres automatiques (OfferGate.Busy). Entrée et sortie : durées de Clément (L-1002). Place : celle de Clément, ou
-- l'attribut SmallScreenTop si un bouton de Roblox est à moins de SideGap px.
-- Interrupteurs lus au démarrage ; coupés : rien n'est branché. Boucle de TICK s seulement tant qu'une carte est là ou attend.
--
-- API (client ; banc, barre de commande) :
--   TheftScreensController.CoverEscape(screen, itemId?, secured?) -> boolean   vrai : StealWin prend la place de la carte
--   TheftScreensController.Close()                                             range la carte montrée, sans retour
--   TheftScreensController.GetState() -> { Shown: string?, Phase: string?, Closed: boolean?, Offers: number, Wins: number }

local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = Shared:WaitForChild("Config")
local Items = require(Config:WaitForChild("Items"))
local Monetization = require(Config:WaitForChild("Monetization"))
local Rarities = require(Config:WaitForChild("Rarities"))
local UiMotion = require(Config:WaitForChild("UiMotion"))
local AutoOffer = require(Shared:WaitForChild("AutoOffer"))
local Find = require(Shared:WaitForChild("Contract"):WaitForChild("Find"))
local Icons = require(Shared:WaitForChild("Contract"):WaitForChild("Icons"))
local Format = require(Shared:WaitForChild("Format"))
local FreeGiftAutoOpen = require(Shared:WaitForChild("FreeGiftAutoOpen"))
local LiveFeatures = require(Shared:WaitForChild("LiveFeatures"))
local TheftScreens = require(Shared:WaitForChild("TheftScreens"))
local UI = script.Parent:WaitForChild("UI")
local HudMask = require(UI:WaitForChild("HudMask"))
local Motion = require(UI:WaitForChild("Motion"))
local OfferGate = require(UI:WaitForChild("OfferGate"))
local PlayerView = require(UI:WaitForChild("PlayerView"))
local RarityFx = require(UI:WaitForChild("RarityFx"))
local TopSlot = require(UI:WaitForChild("TopSlot"))

-- Clément (L-1002)
local REVENGE_TIME = 12
local WIN_TIME = 2.5
local CALM = 1
local IN = TweenInfo.new(0.25, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
local OUT = TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
-- V0
local TICK = 0.1 -- s
local MIN_LEFT = 3 -- s : dérangée avec moins que cela, la carte ne revient pas
local ASK_WAIT = Monetization.Revenge.SaveWait + 5 -- s : sans réponse du serveur, le bouton se rend
local OPENED_WAIT = 120 -- s : fenêtre d'achat ouverte sans suite, de même
local CLOSED_TEXT = "COMING SOON"
local WAIT_TEXT = "ONE MOMENT..."
local CLOSED_MESSAGE = "Buying a copy isn't open yet."
local MASK_KEY = "TheftScreens"
local TOP_ROW = { UI_HUD = { "TopLeftRow" } }
-- Masques du HUD pendant lesquels la carte montrée se range (les siens et ceux des autres).
local BUSY_MASKS = table.clone(UiMotion.PurchasedCard.BusyMasks)
table.insert(BUSY_MASKS, "PurchasedCard")
table.insert(BUSY_MASKS, UiMotion.HudHide.MaskKey)

type Kind = "Revenge" | "StealWin"
type Card = {
	Kind: Kind,
	Id: string, -- vol (Revenge)
	UserId: number, -- le voleur (Revenge) ou la victime (StealWin)
	Name: string,
	ItemId: string,
	Income: number,
	Price: number,
	At: number, -- os.clock() de l'arrivée
	Left: number, -- s encore à montrer
	Phase: "Idle" | "Asking" | "Opened",
	PhaseAt: number,
	Covered: boolean, -- StealWin : a déjà remplacé une carte ITEM SECURED
}
type Shown = { Card: Card, Gui: ScreenGui, Panel: GuiObject, Clear: () -> () }
type Spec = { Screen: string, View: string, Portrait: string, Name: string, Animation: string, Needs: { string } }

local SPECS: { [Kind]: Spec } = {
	Revenge = {
		Screen = "UI_Revenge",
		View = "ThiefView",
		Portrait = "ThiefPortrait",
		Name = "ThiefName",
		Animation = "RevengeDance",
		Needs = { "Hit_GetBack", "Hit_Close" },
	},
	StealWin = {
		Screen = "UI_StealWin",
		View = "VictimView",
		Portrait = "VictimPortrait",
		Name = "VictimName",
		Animation = "VictimSad",
		Needs = { "Hit_Skip" },
	},
}

local TheftScreensController = {}

local localPlayer = Players.LocalPlayer
local offers: { Card } = {}
local wins: { Card } = {}
local shown: Shown? = nil
local leaving = false -- la carte d'avant sort encore
local calmSince: number? = nil
local lastStep = 0
local running = false
local net: any = nil
local homes: { [GuiObject]: UDim2? } = setmetatable({}, { __mode = "k" }) :: any -- place de Clément
local actions: { [ScreenGui]: string } = setmetatable({}, { __mode = "k" }) :: any -- « GET IT BACK » de Clément

local function sibling(name: string): any
	local module = script.Parent:FindFirstChild(name)
	if module == nil or not module:IsA("ModuleScript") then
		return nil
	end
	local ok, result = pcall(require, module :: any)
	return if ok and type(result) == "table" then result else nil
end

local function playerGui(): Instance?
	return localPlayer:FindFirstChildOfClass("PlayerGui")
end

local function inTutorial(): boolean
	local step = localPlayer:GetAttribute("TutorialStep")
	return type(step) == "number" and step > 0
end

------------------------------------------------------------------------------
-- Écrans
------------------------------------------------------------------------------

-- L'écran de cette carte, prêt à servir ; nil : pas livré, incomplet ou pas encore copié.
local function screenOf(kind: Kind): (ScreenGui?, GuiObject?)
	local spec = SPECS[kind]
	local gui = playerGui()
	local found = if gui then gui:FindFirstChild(spec.Screen) else nil
	local panel = if found then Find.path(found, "Panel") else nil
	if found == nil or not found:IsA("ScreenGui") or panel == nil or not panel:IsA("GuiObject") then
		return nil, nil
	end
	for _, name in spec.Needs do
		local button = Find.path(panel, name)
		if button == nil or not button:IsA("GuiButton") then
			return nil, nil
		end
	end
	return found, panel
end

-- Texte d'un élément et de son ombre (F2R_Shadow_<Nom>).
local function setText(root: Instance, name: string, text: string)
	for _, path in { name, `F2R_Shadow_{name}` } do
		local label = Find.path(root, path)
		if label and label:IsA("TextLabel") and label.Text ~= text then
			label.Text = text
		end
	end
end

local function isClosed(card: Card): boolean
	local def = Items.ById[card.ItemId]
	return TheftScreens.IsClosed(card.Id) or def == nil or Monetization.RevengeOfferFor(def.Rarity) == nil
end

local function paintAction(current: Shown)
	local card = current.Card
	if card.Kind == "Revenge" then
		local text = if isClosed(card) then CLOSED_TEXT elseif card.Phase == "Idle" then actions[current.Gui] else WAIT_TEXT
		setText(current.Panel, "ActionLabel", text)
	end
end

local function fill(gui: ScreenGui, panel: GuiObject, card: Card): () -> ()
	local spec = SPECS[card.Kind]
	local def = Items.ById[card.ItemId]
	setText(panel, spec.Name, string.upper(card.Name))
	setText(panel, "ItemName", string.upper(def.DisplayName))
	setText(panel, "ItemRarity", Rarities.ById[def.Rarity].DisplayNameUpper)
	setText(panel, "ItemRate", `+{Format.money(card.Income)}/s`)
	local rarity = Find.path(panel, "ItemRarity")
	if rarity and rarity:IsA("TextLabel") then
		local own = rarity:FindFirstChild("UIGradient")
		if own and own:IsA("UIGradient") then
			own.Enabled = false -- le vert d'exemple : la couleur de la rareté le remplace
		end
		RarityFx.Apply(rarity, def.Rarity)
	end
	local icon = Find.path(panel, "ItemIcon")
	if icon and icon:IsA("ImageLabel") then
		local texture = Icons.get(card.ItemId)
		icon.Image = texture or ""
		icon.Visible = texture ~= nil
	end
	if card.Kind == "Revenge" then
		if actions[gui] == nil then
			local label = Find.path(panel, "ActionLabel")
			actions[gui] = if label and label:IsA("TextLabel") then label.Text else ""
		end
		setText(panel, "PriceText", tostring(card.Price))
	end
	return PlayerView.Show(Find.path(panel, spec.View), Find.path(panel, spec.Portrait), card.UserId, spec.Animation)
end

-- Place du panneau, écran allumé : celle de Clément, ou plus bas si un bouton de Roblox (barre du haut) est trop près.
-- Cantin 24/12 (Features.TopNoOverlap) : puis sous ce qui est déjà en haut (UI/TopSpace).
local function clear(panel: GuiObject, rest: UDim2): UDim2
	local ui = script.Parent:FindFirstChild("UI")
	local module = if ui then ui:FindFirstChild("TopSpace") else nil
	if module == nil or not module:IsA("ModuleScript") then
		return rest
	end
	return (require :: any)(module).Below(panel, rest)
end

local function restOf(gui: ScreenGui, panel: GuiObject): UDim2
	local home = homes[panel] or panel.Position
	local gap, top = gui:GetAttribute("SideGap"), gui:GetAttribute("SmallScreenTop")
	local ok, inset = pcall(function(): any
		return (GuiService :: any).TopbarInset
	end)
	local width = panel.AbsoluteSize.X
	if type(gap) ~= "number" or type(top) ~= "number" or not ok or inset == nil or width <= 0 or inset.Max.X <= inset.Min.X then
		return clear(panel, home)
	end
	local left = gui.AbsolutePosition.X + gui.AbsoluteSize.X * home.X.Scale + home.X.Offset - width * panel.AnchorPoint.X
	if left < inset.Min.X + gap or left + width > inset.Max.X - gap then
		return clear(panel, UDim2.new(home.X.Scale, home.X.Offset, 0, top))
	end
	return clear(panel, home)
end

local function above(panel: GuiObject): UDim2
	local home = homes[panel] or panel.Position
	return UDim2.new(home.X.Scale, home.X.Offset, 0, -(math.max(panel.AbsoluteSize.Y, 150) + 20))
end

local function move(panel: GuiObject, to: UDim2, info: TweenInfo)
	if Motion.IsReduced() then
		panel.Position = to
	else
		TweenService:Create(panel, info, { Position = to }):Play()
	end
end

------------------------------------------------------------------------------
-- Montrer, ranger
------------------------------------------------------------------------------

local function setHold(on: boolean)
	local notify = sibling("NotifyController")
	if notify then
		notify.SetHold(on)
	end
end

local function hide()
	local current = shown
	if current == nil then
		return
	end
	shown = nil
	calmSince = nil
	leaving = true
	local gui, panel = current.Gui, current.Panel
	if panel.Parent ~= nil then
		move(panel, above(panel), OUT)
	end
	task.delay(OUT.Time, function()
		leaving = false
		if gui.Parent ~= nil then
			HudMask.SetShown(gui, false)
			panel.Position = homes[panel] or panel.Position
		end
		pcall(current.Clear)
		HudMask.Pop(MASK_KEY)
		TopSlot.Release(MASK_KEY)
		if current.Card.Kind == "StealWin" then
			setHold(false)
		else
			OfferGate.Hide(MASK_KEY)
		end
	end)
end

local bind: (panel: GuiObject, kind: Kind) -> ()

local function show(card: Card, gui: ScreenGui, panel: GuiObject)
	if homes[panel] == nil then
		homes[panel] = panel.Position
		bind(panel, card.Kind)
	end
	local current: Shown = { Card = card, Gui = gui, Panel = panel, Clear = fill(gui, panel, card) }
	shown = current
	paintAction(current)
	-- UI_Wanted a la même place : cachée les 2,5 s de StealWin (UI_Revenge, lui, attend qu'elle soit vide).
	HudMask.Push(MASK_KEY, { HideScreens = if card.Kind == "StealWin" then { "UI_Wanted" } else {}, HideParts = TOP_ROW })
	TopSlot.Hold(MASK_KEY, card.Left)
	if card.Kind == "StealWin" then
		setHold(true)
	else
		OfferGate.Show(MASK_KEY)
	end
	panel.Position = above(panel)
	HudMask.SetShown(gui, true)
	task.spawn(function()
		task.wait() -- l'écran allumé, ses tailles sont mesurées à l'image suivante
		if shown == current and panel.Parent ~= nil then
			panel.Position = above(panel)
			move(panel, restOf(gui, panel), IN)
		end
	end)
end

------------------------------------------------------------------------------
-- Le bon moment
------------------------------------------------------------------------------

-- Moment où UI_Revenge ne se montre pas. `gui` : notre écran, s'il est déjà là (son masque ne compte pas).
local function busy(gui: ScreenGui?): boolean
	local alert, wanted, feel = sibling("TheftAlertController"), sibling("WantedController"), sibling("UiFeelController")
	if (alert and alert.IsShown()) or (wanted and #wanted.GetState() > 0) or (feel and feel.GetEscapeState().Active == true) then
		return true
	end
	if localPlayer:GetAttribute("RevealProtected") == true then
		return true
	end
	if gui == nil then
		local other = AutoOffer.Current()
		return OfferGate.Busy() or (other ~= nil and AutoOffer.Yields[other] ~= true) or (TopSlot.On() and TopSlot.Busy())
	end
	if inTutorial() or localPlayer:GetAttribute("Carrying") ~= nil or localPlayer:GetAttribute("StealthStore") ~= nil then
		return true
	end
	for _, key in BUSY_MASKS do
		if HudMask.IsActive(key) then
			return true
		end
	end
	local chase = sibling("ChaseController")
	return (chase ~= nil and chase.IsChased() == true) or FreeGiftAutoOpen.OtherWindow(playerGui(), gui)
end

local function stepShown(current: Shown, now: number, elapsed: number)
	local card = current.Card
	if current.Gui.Parent == nil then
		hide()
		return
	end
	if card.Kind == "Revenge" and card.Phase ~= "Idle" then
		if now - card.PhaseAt >= (if card.Phase == "Asking" then ASK_WAIT else OPENED_WAIT) then
			card.Phase = "Idle"
			card.Left = math.max(card.Left, MIN_LEFT)
		end
	else
		card.Left -= elapsed
		if card.Left <= 0 then
			hide()
			return
		elseif card.Kind == "Revenge" and (#wins > 0 or busy(current.Gui)) then
			hide()
			if card.Left >= MIN_LEFT then
				table.insert(offers, card)
			end
			return
		end
	end
	paintAction(current)
end

local function step()
	local now = os.clock()
	local elapsed = now - lastStep
	lastStep = now
	local current = shown
	if current then
		stepShown(current, now, elapsed)
		return
	end
	if leaving then
		return
	end
	local win = table.remove(wins, 1)
	if win then
		local gui, panel = screenOf("StealWin")
		if gui and panel then
			show(win, gui, panel)
		end
		return
	end
	for index = #offers, 1, -1 do
		if now - offers[index].At > Monetization.Revenge.OfferSeconds then
			table.remove(offers, index)
		end
	end
	if #offers == 0 or busy(nil) then
		calmSince = nil
		return
	end
	local since = calmSince or now
	calmSince = since
	if now - since < CALM then
		return
	end
	local gui, panel = screenOf("Revenge")
	if gui == nil or panel == nil then
		table.clear(offers) -- pas livré : le message « Bob stole your … » a déjà été montré
		return
	end
	local best = 1
	for index, card in offers do
		if card.Income > offers[best].Income then
			best = index
		end
	end
	show(table.remove(offers, best) :: Card, gui, panel)
end

local function run()
	if running then
		return
	end
	running = true
	lastStep = os.clock()
	while shown ~= nil or leaving or #wins > 0 or #offers > 0 do
		local ok, err = pcall(function(): any
			step()
			return nil
		end)
		if not ok then
			-- Jamais d'interface bloquée : la carte fautive s'en va et rend le reste de l'UI.
			warn(`[TheftScreens] {err}`)
			if shown then
				hide()
			else
				table.clear(offers)
				table.clear(wins)
				HudMask.Pop(MASK_KEY)
			end
		end
		task.wait(TICK)
	end
	running = false
end

------------------------------------------------------------------------------
-- Boutons et remotes
------------------------------------------------------------------------------

local function onGetBack()
	local current = shown
	if current == nil or current.Card.Kind ~= "Revenge" or current.Card.Phase ~= "Idle" then
		return
	end
	local card = current.Card
	if isClosed(card) then
		local notify = sibling("NotifyController")
		if notify then
			notify.Show(CLOSED_MESSAGE, "Info")
		end
		return
	end
	card.Phase, card.PhaseAt = "Asking", os.clock()
	paintAction(current)
	net.Client.RevengeBuy:Fire(card.Id)
end

bind = function(panel: GuiObject, kind: Kind)
	for _, name in SPECS[kind].Needs do
		local button = Find.path(panel, name) :: GuiButton
		Motion.Activated(button):Connect(if name == "Hit_GetBack" then onGetBack else hide)
	end
end

local function newCard(kind: Kind, id: string, userId: number, name: string, itemId: string, income: number, price: number): Card
	return {
		Kind = kind,
		Id = id,
		UserId = userId,
		Name = name,
		ItemId = itemId,
		Income = income,
		Price = price,
		At = os.clock(),
		Left = if kind == "Revenge" then REVENGE_TIME else WIN_TIME,
		Phase = "Idle",
		PhaseAt = 0,
		Covered = false,
	}
end

local function onOffer(theftId: string, thiefId: number, thiefName: string, itemId: string, income: number, price: number)
	if Items.ById[itemId] ~= nil then
		table.insert(offers, newCard("Revenge", theftId, thiefId, thiefName, itemId, income, price))
		task.spawn(run)
	end
end

local function onState(theftId: string, state: string)
	local current = shown
	local card = if current and current.Card.Id == theftId then current.Card else nil
	if state == "Opened" then
		if card then
			card.Phase, card.PhaseAt = "Opened", os.clock()
		end
	elseif state == "Cancelled" or state == "Busy" or state == "Retry" then
		if current and card then
			card.Phase = "Idle"
			card.Left = math.max(card.Left, MIN_LEFT)
			paintAction(current)
		end
	else -- Limit, Expired, Display, Inventory : offre finie (le message vient du serveur)
		for index = #offers, 1, -1 do
			if offers[index].Id == theftId then
				table.remove(offers, index)
			end
		end
		if card then
			hide()
		end
	end
end

local function onStealWin(victimId: number, victimName: string, itemId: string, income: number)
	if inTutorial() or Items.ById[itemId] == nil or screenOf("StealWin") == nil then
		return -- la carte d'avant
	end
	table.insert(wins, newCard("StealWin", "", victimId, victimName, itemId, income, 0))
	task.spawn(run)
end

------------------------------------------------------------------------------
-- La carte ITEM SECURED laisse sa place
------------------------------------------------------------------------------

local covered: { [GuiObject]: boolean }? = nil

local function uncover()
	local list = covered
	covered = nil
	if list then
		for part, visible in list do
			part.Visible = visible
		end
	end
end

function TheftScreensController.CoverEscape(screen: ScreenGui, itemId: string?, secured: any): boolean
	uncover()
	if type(secured) ~= "table" or secured.From ~= "Player" then
		return false
	end
	local win: Card? = if shown and shown.Card.Kind == "StealWin" and not shown.Card.Covered and shown.Card.ItemId == itemId then shown.Card else nil
	for _, card in wins do
		if win == nil and not card.Covered and card.ItemId == itemId then
			win = card
		end
	end
	if win == nil then
		return false
	end
	(win :: Card).Covered = true
	local list: { [GuiObject]: boolean } = {}
	covered = list
	for _, name in UiMotion.SecuredBanner.Hide do
		local part = Find.path(screen, name)
		if part and part:IsA("GuiObject") then
			list[part] = part.Visible
			part.Visible = false
		end
	end
	-- Rendues à l'image où UiFeelController finit son écran (il a remis avant ses propres valeurs).
	task.spawn(function()
		local feel = sibling("UiFeelController")
		repeat
			task.wait()
		until covered ~= list or feel == nil or feel.GetEscapeState().Kind ~= "Escape"
		if covered == list then
			uncover()
		end
	end)
	return true
end

------------------------------------------------------------------------------
-- API
------------------------------------------------------------------------------

function TheftScreensController.Close()
	hide()
end

function TheftScreensController.GetState(): { Shown: string?, Phase: string?, Closed: boolean?, Offers: number, Wins: number }
	local card = if shown then shown.Card else nil
	return {
		Shown = if card then card.Kind else nil,
		Phase = if card then card.Phase else nil,
		Closed = if card and card.Kind == "Revenge" then isClosed(card) else nil,
		Offers = #offers,
		Wins = #wins,
	}
end

function TheftScreensController.Start()
	local revenge, stealWin = LiveFeatures.On("Revenge"), LiveFeatures.On("StealWin")
	if not revenge and not stealWin then
		return
	end
	net = require(Shared:WaitForChild("Net"):WaitForChild("Net")) :: any
	if revenge then
		net.Client.RevengeOffer:Connect(onOffer)
		net.Client.RevengeState:Connect(onState)
	end
	if stealWin then
		net.Client.StealWin:Connect(onStealWin)
	end
end

return TheftScreensController
