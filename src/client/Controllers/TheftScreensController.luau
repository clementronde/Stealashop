--!strict
-- TheftScreensController (client ; L-1002, Clément et Cantin 22/12) : les deux écrans d'un vol réussi entre joueurs.
--   - UI_Revenge (Features.Revenge / RevengeDev), chez la victime : « GET IT BACK », racheter une copie de l'objet volé. Une offre
--     par vol (remote RevengeOffer) ; le bouton n'envoie que l'identifiant du vol (RevengeBuy), le serveur décide de tout
--     (RevengeService) et répond par RevengeState. Achats fermés (Shared/TheftScreens, Monetization.RevengeOfferFor) : l'écran et
--     son prix se voient, le bouton dit CLOSED_TEXT, un toucher affiche un message et n'envoie rien.
--     Quand : l'alerte de vol éteinte depuis CALM s, et jamais pendant le tuto, un objet porté, une poursuite, un film, une
--     capture, une autre fenêtre, une annonce du haut, des cartes WANTED (busy). Il reste REVENGE_TIME s (compte arrêté pendant
--     l'achat). Dérangé : rangé, il revient après pour le temps qui lui reste. Plusieurs vols : le plus fort en $/s d'abord.
--     Plusieurs voleurs (L-1052, Clément 25/12 ; Features.RevengeList) : jusqu'à LIST_MAX offres ensemble, la plus forte en grand, les
--     autres dans la bande de Clément (Panel/Others : Row_2, Row_3), LIST_TIME s. Chaque bouton n'achète que le vol de sa ligne ; une
--     seule demande à la fois, les autres boutons ne répondent plus. Une offre finie part, la suivante prend sa place ; un vol neuf
--     s'ajoute : jamais pendant un achat, jamais moins de STILL s après un toucher, et une place qui change n'achète rien pendant
--     DEAF s. Copie livrée ou limite du jour : les autres vols du même voleur partent aussi (le serveur les refuserait).
--     Interrupteur coupé ou bande absente : une offre après l'autre.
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
local LIST_TIME = 18 -- deux ou trois voleurs ensemble (L-1052)
local STILL = 1 -- s sans toucher avant qu'une ligne change (L-1052)
local LIST_MAX = 3
local WIN_TIME = 2.5
local CALM = 1
local IN = TweenInfo.new(0.25, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
local OUT = TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
-- V0
local TICK = 0.1 -- s
local MIN_LEFT = 3 -- s : dérangée avec moins que cela, la carte ne revient pas
local ASK_WAIT = Monetization.Revenge.SaveWait + 5 -- s : sans réponse du serveur, le bouton se rend
local OPENED_WAIT = 120 -- s : fenêtre d'achat ouverte sans suite, de même
local DEAF = 0.5 -- s : une place qui vient de changer d'offre ignore un doigt déjà parti
local BUY_GAP = 1.2 -- s entre deux demandes : Net jette sans réponse la 2e reçue dans la même seconde (RevengeBuy, RatePerSecond = 1)
local BAND_MIN = 80 -- px : hauteur de la bande tant que ses tailles ne sont pas mesurées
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
	Gone: boolean, -- offre finie, encore à l'écran : son bouton ne répond plus
}
type Shown = {
	Cards: { Card }, -- celle du panneau, puis Row_2 et Row_3 : ce que chaque bouton achète
	Left: number, -- s encore à montrer
	Gui: ScreenGui,
	Panel: GuiObject,
	Rows: { GuiObject }?, -- lignes de la bande ; nil : une offre après l'autre
	Clear: () -> (),
	TouchedAt: number, -- os.clock() du dernier toucher d'un de ses boutons
	ReadyAt: { [number]: number }, -- place qui vient de changer d'offre : os.clock() où son bouton répond
}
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
local listOn = false
local thiefOf: { [string]: number } = {} -- [vol] = UserId du voleur
local askedAt = -math.huge -- os.clock() de la dernière demande envoyée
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

-- Un élément du panneau ou d'une ligne. Les lignes de la bande ont les mêmes noms que le panneau : jamais pris pour les siens.
local function elementOf(root: Instance, name: string): Instance?
	local band = root:FindFirstChild("Others")
	local direct = root:FindFirstChild(name)
	if band == nil or direct ~= nil then
		return direct or Find.path(root, name)
	end
	for _, found in Find.all(root, name) do
		if not found:IsDescendantOf(band) then
			return found
		end
	end
	return nil
end

-- Lignes de la bande de Clément, prêtes à servir ; nil : interrupteur coupé, bande absente ou incomplète.
local function rowsOf(panel: Instance): { GuiObject }?
	local band = if listOn then panel:FindFirstChild("Others") else nil
	if band == nil or not band:IsA("GuiObject") then
		return nil
	end
	local rows: { GuiObject } = {}
	for index = 2, LIST_MAX do
		local row = band:FindFirstChild(`Row_{index}`, true)
		local button = if row then Find.path(row, "Hit_GetBack") else nil
		if row == nil or not row:IsA("GuiObject") or button == nil or not button:IsA("GuiButton") then
			return nil
		end
		for _, name in { "ThiefName", "ItemRate", "PriceText" } do
			local label = Find.path(row, name)
			if label == nil or not label:IsA("TextLabel") then
				return nil
			end
		end
		table.insert(rows, row)
	end
	return rows
end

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
		local button = elementOf(panel, name)
		if button == nil or not button:IsA("GuiButton") then
			return nil, nil
		end
	end
	return found, panel
end

-- Texte d'un élément et de son ombre (F2R_Shadow_<Nom>).
local function setText(root: Instance, name: string, text: string)
	for _, path in { name, `F2R_Shadow_{name}` } do
		local label = elementOf(root, path)
		if label and label:IsA("TextLabel") and label.Text ~= text then
			label.Text = text
		end
	end
end

local function isClosed(card: Card): boolean
	local def = Items.ById[card.ItemId]
	return TheftScreens.IsClosed(card.Id) or def == nil or Monetization.RevengeOfferFor(def.Rarity) == nil
end

-- Clément, 26/12 : pendant un achat, les boutons des autres vols sont gris. Mêmes dégradés et contour, sans leur couleur ; ceux de Clément
-- reviennent ensuite. Le texte et l'icône ne changent pas.
local colored: { [Instance]: any } = setmetatable({}, { __mode = "k" }) :: any -- élément gris -> sa couleur

local function toGray(color: Color3): Color3
	local light = 0.299 * color.R + 0.587 * color.G + 0.114 * color.B
	return Color3.new(light, light, light)
end

local function setGray(root: Instance, gray: boolean)
	local button = elementOf(root, "GetBackButton")
	if button == nil then
		return
	end
	for _, name in { "Face", "InnerStroke" } do
		local part = button:FindFirstChild(name)
		local children: { Instance } = if part then part:GetChildren() else {}
		for _, object in children do
			if not (object:IsA("UIGradient") or object:IsA("UIStroke")) then
				continue
			end
			local own = colored[object]
			if gray and own == nil then
				colored[object] = object.Color
				if object:IsA("UIGradient") then
					local points: { ColorSequenceKeypoint } = {}
					for _, point in object.Color.Keypoints do
						table.insert(points, ColorSequenceKeypoint.new(point.Time, toGray(point.Value)))
					end
					object.Color = ColorSequence.new(points)
				else
					object.Color = toGray(object.Color :: Color3)
				end
			elseif not gray and own ~= nil then
				colored[object] = nil
				;(object :: any).Color = own
			end
		end
	end
end

local function paintGray(current: Shown)
	local rows = current.Rows
	if rows == nil then
		return
	end
	local buying: Card? = nil
	for _, card in current.Cards do
		if card.Kind == "Revenge" and card.Phase ~= "Idle" and not card.Gone then
			buying = card
		end
	end
	for place = 1, #rows + 1 do
		setGray(if place == 1 then current.Panel else rows[place - 1], buying ~= nil and current.Cards[place] ~= buying)
	end
end

-- « ONE MOMENT... » : sur le bouton du panneau ; dans une ligne, à la place du nom du voleur (son bouton ne contient que le prix).
local function paintAction(current: Shown)
	paintGray(current)
	for place, card in current.Cards do
		local idle = card.Phase == "Idle" and not card.Gone
		if card.Kind == "Revenge" and place == 1 then
			local text = if isClosed(card) then CLOSED_TEXT elseif idle then actions[current.Gui] else WAIT_TEXT
			setText(current.Panel, "ActionLabel", text)
		elseif current.Rows and place > 1 then
			setText(current.Rows[place - 1], "ThiefName", if idle then string.upper(card.Name) else WAIT_TEXT)
		end
	end
end

local function fillItem(root: GuiObject, card: Card)
	setText(root, "ItemName", string.upper(Items.ById[card.ItemId].DisplayName))
	setText(root, "ItemRate", `+{Format.money(card.Income)}/s`)
	local icon = elementOf(root, "ItemIcon")
	if icon and icon:IsA("ImageLabel") then
		local texture = Icons.get(card.ItemId)
		icon.Image = texture or ""
		icon.Visible = texture ~= nil
	end
	if card.Kind == "Revenge" then
		setText(root, "PriceText", tostring(card.Price))
	end
end

-- La bande (note de Clément du 25/12) : une offre, cachée ; deux, Row_2 seule sur toute la largeur, avec le nom de l'objet ; trois,
-- la moitié chacune, sans ce nom.
local function fillBand(current: Shown)
	local band, rows = current.Panel:FindFirstChild("Others"), current.Rows
	if band == nil or not band:IsA("GuiObject") then
		return
	elseif rows == nil then
		band.Visible = false -- livrée allumée par erreur, interrupteur coupé ou ligne incomplète : jamais ses textes d'exemple
		return
	end
	local alone = #current.Cards == 2
	for index, row in rows do
		local card = current.Cards[index + 1]
		row.Visible = card ~= nil
		if card == nil then
			continue
		end
		if index == 1 then
			row.Size = if alone then UDim2.fromScale(1, 1) else rows[2].Size
		end
		fillItem(row, card)
		for _, name in { "ItemName", "F2R_Shadow_ItemName" } do
			local label = Find.path(row, name)
			if label and label:IsA("GuiObject") then
				label.Visible = alone
			end
		end
	end
	band.Visible = #current.Cards > 1
end

local function fill(gui: ScreenGui, panel: GuiObject, card: Card): () -> ()
	local spec = SPECS[card.Kind]
	local def = Items.ById[card.ItemId]
	setText(panel, spec.Name, string.upper(card.Name))
	setText(panel, "ItemRarity", Rarities.ById[def.Rarity].DisplayNameUpper)
	fillItem(panel, card)
	local rarity = elementOf(panel, "ItemRarity")
	if rarity and rarity:IsA("TextLabel") then
		local own = rarity:FindFirstChild("UIGradient")
		if own and own:IsA("UIGradient") then
			own.Enabled = false -- le vert d'exemple : la couleur de la rareté le remplace
		end
		RarityFx.Apply(rarity, def.Rarity)
	end
	if card.Kind == "Revenge" and actions[gui] == nil then
		local label = elementOf(panel, "ActionLabel")
		actions[gui] = if label and label:IsA("TextLabel") then label.Text else ""
	end
	return PlayerView.Show(elementOf(panel, spec.View), elementOf(panel, spec.Portrait), card.UserId, spec.Animation)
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
	local height = math.max(panel.AbsoluteSize.Y, 150)
	local band = if listOn then panel:FindFirstChild("Others") else nil
	if band and band:IsA("GuiObject") and band.Visible then -- L-1052 : la bande dépasse sous le panneau
		height = math.max(height + BAND_MIN, height + band.AbsoluteSize.Y, band.AbsolutePosition.Y + band.AbsoluteSize.Y - panel.AbsolutePosition.Y)
	end
	return UDim2.new(home.X.Scale, home.X.Offset, 0, -(height + 20))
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
		if current.Cards[1].Kind == "StealWin" then
			setHold(false)
		else
			OfferGate.Hide(MASK_KEY)
		end
	end)
end

local bind: (panel: GuiObject, kind: Kind) -> ()

-- Durée d'un affichage : celle de Clément pour ce nombre de voleurs, ou ce qui restait à ceux qui reviennent.
local function timeFor(cards: { Card }): number
	local left = 0
	for _, card in cards do
		left = math.max(left, card.Left)
	end
	return math.min(left, if cards[1].Kind == "StealWin" then WIN_TIME elseif #cards > 1 then LIST_TIME else REVENGE_TIME)
end

local function show(cards: { Card }, gui: ScreenGui, panel: GuiObject)
	local card = cards[1]
	if homes[panel] == nil then
		homes[panel] = panel.Position
		bind(panel, card.Kind)
	end
	local current: Shown = {
		Cards = cards,
		Left = timeFor(cards),
		Gui = gui,
		Panel = panel,
		Rows = if card.Kind == "Revenge" then rowsOf(panel) else nil,
		Clear = fill(gui, panel, card),
		TouchedAt = 0,
		ReadyAt = {},
	}
	shown = current
	fillBand(current)
	paintAction(current)
	-- UI_Wanted a la même place : cachée les 2,5 s de StealWin (UI_Revenge, lui, attend qu'elle soit vide).
	HudMask.Push(MASK_KEY, { HideScreens = if card.Kind == "StealWin" then { "UI_Wanted" } else {}, HideParts = TOP_ROW })
	TopSlot.Hold(MASK_KEY, current.Left)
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

-- L'offre dont l'achat est en cours, s'il y en a une.
local function pending(current: Shown): Card?
	for _, card in current.Cards do
		if card.Phase ~= "Idle" and not card.Gone then
			return card
		end
	end
	return nil
end

local function forgetOld(now: number)
	for index = #offers, 1, -1 do
		if now - offers[index].At > Monetization.Revenge.OfferSeconds then
			table.remove(offers, index)
		end
	end
end

-- La plus forte en $/s de celles qui attendent, sortie de la file.
local function takeBest(): Card
	local best = 1
	for index, card in offers do
		if card.Income > offers[best].Income then
			best = index
		end
	end
	return table.remove(offers, best) :: Card
end

-- Un doigt vient de toucher un des boutons, ou y est encore.
local function touched(current: Shown, now: number): boolean
	if now - current.TouchedAt < STILL then
		return true
	end
	local roots: { Instance } = { current.Panel }
	local rows: { GuiObject } = current.Rows or {}
	for _, row in rows do
		table.insert(roots, row)
	end
	for _, root in roots do
		local button = elementOf(root, "Hit_GetBack")
		if button and button:IsA("GuiButton") and button.GuiState == Enum.GuiState.Press then
			return true
		end
	end
	return false
end

-- L'achat de `card` s'est fini sans copie : sa ligne reste. Le joueur revient de la fenêtre et va peut-être toucher de nouveau :
-- compté comme un toucher, rien ne change de place pendant STILL s.
local function rearm(current: Shown, card: Card)
	card.Phase = "Idle"
	current.Left = math.max(current.Left, MIN_LEFT)
	current.TouchedAt = os.clock()
end

-- Les offres montrées, sauf `except` et les finies, retournent dans la file.
local function putBack(current: Shown, left: number, except: Card?)
	for _, card in current.Cards do
		if card ~= except and not card.Gone then
			card.Left = left
			table.insert(offers, card)
		end
	end
end

-- L-1052 : retire les offres finies et fait entrer celles qui attendent, toujours par $/s. Jamais appelée pendant un achat.
local function arrange(current: Shown, now: number)
	if current.Rows == nil then
		return
	end
	forgetOld(now)
	local cards: { Card } = {}
	for _, card in current.Cards do
		if not card.Gone then
			table.insert(cards, card)
		end
	end
	local entering = math.min(LIST_MAX - #cards, #offers)
	if (entering == 0 and #cards == #current.Cards) or touched(current, now) then
		return
	end
	for _ = 1, entering do
		local card = takeBest()
		local place = #cards + 1
		while place > 1 and cards[place - 1].Income < card.Income do
			place -= 1
		end
		table.insert(cards, place, card)
	end
	local before = current.Cards
	current.Cards = cards
	for place, card in cards do
		if before[place] ~= card then
			current.ReadyAt[place] = now + DEAF
		end
	end
	if before[1] ~= cards[1] then
		pcall(current.Clear)
		current.Clear = fill(current.Gui, current.Panel, cards[1])
	end
	fillBand(current)
	local longest = if #cards > 1 then LIST_TIME else REVENGE_TIME
	current.Left = if entering > 0 then longest else math.clamp(current.Left, MIN_LEFT, longest)
	TopSlot.Hold(MASK_KEY, current.Left)
	paintAction(current)
end

local function stepShown(current: Shown, now: number, elapsed: number)
	local card = pending(current)
	if current.Gui.Parent == nil then -- écran détruit : une seule offre part avec lui
		hide()
		putBack(current, math.max(current.Left, MIN_LEFT), card or current.Cards[1])
		return
	end
	if card then
		if now - card.PhaseAt >= (if card.Phase == "Asking" then ASK_WAIT else OPENED_WAIT) then
			rearm(current, card)
		end
	else
		current.Left -= elapsed
		if current.Left <= 0 then
			hide()
			return
		elseif current.Cards[1].Kind == "Revenge" and (#wins > 0 or busy(current.Gui)) then
			hide()
			if current.Left >= MIN_LEFT then
				putBack(current, current.Left, nil)
			end
			return
		end
		arrange(current, now)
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
			show({ win }, gui, panel)
		end
		return
	end
	forgetOld(now)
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
	local cards = { takeBest() }
	if rowsOf(panel) then
		while #cards < LIST_MAX and #offers > 0 do
			table.insert(cards, takeBest())
		end
	end
	show(cards, gui, panel)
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

-- Le bouton de la place `place` : 1, le panneau ; 2 et 3, les lignes de la bande. Il n'achète que le vol écrit à sa place.
local function onGetBack(place: number)
	local current = shown
	local card = if current then current.Cards[place] else nil
	if current == nil or card == nil or card.Kind ~= "Revenge" or card.Gone or pending(current) ~= nil then
		return
	end
	if os.clock() < (current.ReadyAt[place] or 0) then
		return -- cette place vient de changer d'offre : ce doigt visait celle d'avant
	end
	if isClosed(card) then
		local notify = sibling("NotifyController")
		if notify then
			notify.Show(CLOSED_MESSAGE, "Info")
		end
		return
	end
	if os.clock() - askedAt < BUY_GAP then
		return -- le serveur ne la verrait pas : « ONE MOMENT... » resterait sans réponse
	end
	askedAt = os.clock()
	card.Phase, card.PhaseAt = "Asking", askedAt
	paintAction(current)
	net.Client.RevengeBuy:Fire(card.Id)
end

bind = function(panel: GuiObject, kind: Kind)
	local function noteTouch()
		if shown then
			shown.TouchedAt = os.clock()
		end
	end
	local function connect(button: GuiButton, place: number)
		if listOn then
			button.InputBegan:Connect(noteTouch)
		end
		Motion.Activated(button):Connect(function()
			noteTouch()
			onGetBack(place)
		end)
	end
	for _, name in SPECS[kind].Needs do
		local button = elementOf(panel, name) :: GuiButton
		if name == "Hit_GetBack" then
			connect(button, 1)
		else
			Motion.Activated(button):Connect(hide)
		end
	end
	local rows: { GuiObject } = (if kind == "Revenge" then rowsOf(panel) else nil) or {}
	for index, row in rows do
		connect(Find.path(row, "Hit_GetBack") :: GuiButton, index + 1)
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
		Left = math.huge, -- jamais montrée : timeFor
		Phase = "Idle",
		PhaseAt = 0,
		Covered = false,
		Gone = false,
	}
end

local function onOffer(theftId: string, thiefId: number, thiefName: string, itemId: string, income: number, price: number)
	if Items.ById[itemId] ~= nil then
		thiefOf[theftId] = thiefId
		table.insert(offers, newCard("Revenge", theftId, thiefId, thiefName, itemId, income, price))
		task.spawn(run)
	end
end

local function onState(theftId: string, state: string)
	local current = shown
	local card: Card? = nil
	local cards: { Card } = if current then current.Cards else {}
	for _, each in cards do
		if each.Id == theftId then
			card = each
		end
	end
	if state == "Opened" then
		if card then
			card.Phase, card.PhaseAt = "Opened", os.clock()
		end
	elseif state == "Cancelled" or state == "Busy" or state == "Retry" then
		if current and card then
			rearm(current, card)
			paintAction(current)
		end
	else -- Limit, Expired, Display, Inventory : offre finie (le message vient du serveur)
		-- Une copie par jour entre deux joueurs : livrée ou refusée pour cela, les autres vols de ce voleur ne se vendent plus.
		local _, panel = screenOf("Revenge")
		local thief = if state ~= "Expired" and panel and rowsOf(panel) then thiefOf[theftId] else nil
		local function over(each: Card): boolean
			return each.Id == theftId or (thief ~= nil and each.UserId == thief)
		end
		for index = #offers, 1, -1 do
			if over(offers[index]) then
				table.remove(offers, index)
			end
		end
		if current == nil or current.Cards[1].Kind ~= "Revenge" then
			return
		end
		local alive = false
		for _, each in current.Cards do
			each.Gone = each.Gone or over(each)
			alive = alive or not each.Gone
		end
		if not alive then
			hide()
		elseif pending(current) == nil then
			arrange(current, os.clock())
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
	local first = if shown then shown.Cards[1] else nil
	local win: Card? = if first and first.Kind == "StealWin" and not first.Covered and first.ItemId == itemId then first else nil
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
	local card = if shown then shown.Cards[1] else nil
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
	listOn = LiveFeatures.On("RevengeList")
	if revenge then
		net.Client.RevengeOffer:Connect(onOffer)
		net.Client.RevengeState:Connect(onState)
	end
	if stealWin then
		net.Client.StealWin:Connect(onStealWin)
	end
end

return TheftScreensController
