--!strict
-- TutoReward (client ; L-1003, écran de Clément validé, accord de Cantin 22/12 ; Features.TutoRewardScreen / …Dev) : UI_TutoReward à
-- la place du message en ligne du cadeau du tuto. Module d'aide (sous-dossier UI : le Loader ne le démarre pas), conduit par
-- TutorialV4Controller. Textes, mouvements et valeurs : docs/claude/notes/2026-12-22_ecran_cadeau_tuto.md ; réglages :
-- Config/Tutorial.V5.Reward. Rien n'est donné ici : l'écran montre l'objet que TutorialService vient de donner.
--
-- Quand : à l'indice TutorialGift ; cadeau de la fin (V5.Gift.Early faux) : dès TutorialComplete, à la place de TUTORIAL COMPLETE!,
-- si l'objet est dans l'inventaire (sinon au TutorialGift qui suit). Une fois par cadeau. Fermé par OK (ButtonB aussi : fermeture
-- donnée à Motion.SetCloser), ou au bout de Seconds s.
-- Jamais deux fenêtres : il attend (WaitMax s au plus) la fin d'un vol, d'une poursuite, d'une scène (WaitMasks), d'un écran de
-- WaitScreens, d'une autre fenêtre ; ouvert, HudMask cache tout le reste et les messages du bas attendent (NotifyController
-- .SetHold). Il se ferme si le joueur meurt, porte un objet, est poursuivi, doit rentrer (indice Night) ou ouvre une fenêtre.
-- Écran, élément, attribut <ItemId> ou Scale_<ItemId> absent : Update rend false, le message en ligne reste.
-- Tout ce qui est touché dans l'écran (textes, images, Visible, Position, Rotation, Size, UIScale) est remis à la fermeture.
--
-- Features.TutoGiftShown (Clément 26/12, V5.Gift.Shown ; docs/claude/notes/2026-12-26_hoverboard_fin_tuto.md) : UnlockHint d'après
-- LockSeconds ; fermé par OK ou au bout de Seconds s, l'image de l'objet part vers sa case en bas à droite (EventTopController.FlyGift).
-- Un joueur à qui l'objet est donné à son retour voit le même écran (TutorialV4Controller le demande).
--
-- API :
--   TutoReward.Update(hint, notBefore) -> boolean   à chaque passe du tuto ; notBefore (os.clock) : pas d'ouverture avant ;
--                                                    vrai : l'écran s'occupe du cadeau, la consigne en ligne se tait
--   TutoReward.IsOpen() -> boolean
--   TutoReward.Close()                               comme OK
--   TutoReward.Holds() -> boolean                    l'écran attend sa place, est ouvert ou se ferme : la case du cadeau attend
--   TutoReward.GetState() -> string                  "Idle", "Waiting", "Open", "Done" (bancs)

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = Shared:WaitForChild("Config")
local Tutorial = require(Config:WaitForChild("Tutorial"))
local Items = require(Config:WaitForChild("Items")) :: any
local Formulas = require(Config:WaitForChild("Formulas")) :: any
local Format = require(Shared:WaitForChild("Format"))
local Find = require(Shared:WaitForChild("Contract"):WaitForChild("Find"))
local HudMask = require(script.Parent:WaitForChild("HudMask"))
local Motion = require(script.Parent:WaitForChild("Motion"))

local GIFT = Tutorial.V5.Gift
local REWARD = Tutorial.V5.Reward
local CHECK = 0.1 -- s entre deux regards sur ce qui bloque ou interrompt

type View = {
	gui: ScreenGui,
	stage: GuiObject,
	income: number,
	ok: GuiButton?,
	saved: { { object: any, property: string, value: any } },
	animate: ((number) -> ())?,
	others: { [Instance]: boolean }, -- fenêtres déjà allumées sous un masque à l'ouverture : elles n'interrompent pas
}

local TutoReward = {}

local localPlayer = Players.LocalPlayer
local state = "Idle"
local lastHint: string? = nil
local notBefore = 0
local dueAt, openedAt, closedAt = 0, 0, 0
local view: View? = nil
local heartbeat: RBXScriptConnection? = nil
local sinceCheck = 0
local closing = false -- fermé, pas encore éteint
local wired: { [Instance]: boolean } = setmetatable({}, { __mode = "k" }) :: any

local function optional(parent: Instance?, name: string): any
	local module = if parent then parent:FindFirstChild(name) else nil
	if module == nil or not module:IsA("ModuleScript") then
		return nil
	end
	local ok, result = pcall(require, module :: any)
	return if ok and type(result) == "table" then result else nil
end

local controllers = script.Parent.Parent
local PanelFocus = optional(script.Parent, "PanelFocus")
local moments = optional(Shared, "MomentSounds") -- L-1057 : Tuto_Reward à la place d'UI_Open

local function playerGui(): Instance?
	return localPlayer:FindFirstChildOfClass("PlayerGui")
end

local function screens(): { Instance }
	local gui = playerGui()
	if gui == nil then
		return {}
	end
	return gui:GetChildren()
end

------------------------------------------------------------------------------
-- Ce qui bloque
------------------------------------------------------------------------------

local function isWindow(gui: Instance): boolean
	local group = gui:GetAttribute("ScreenGroup") -- Controllers/UI/Motion
	return (type(group) == "string" and group ~= "") or (PanelFocus ~= nil and PanelFocus.IsPanel(gui))
end

-- Le joueur est occupé ailleurs : mort, objet porté, dans un magasin, vigile aux trousses, rappelé par la nuit.
local function busy(): boolean
	local character = localPlayer.Character
	local humanoid = if character then character:FindFirstChildOfClass("Humanoid") else nil
	if humanoid == nil or humanoid.Health <= 0 or lastHint == "Night" then
		return true
	end
	if localPlayer:GetAttribute("Carrying") ~= nil or localPlayer:GetAttribute("StealthStore") ~= nil then
		return true
	end
	local chase = optional(controllers, "ChaseController")
	return chase ~= nil and type(chase.IsChased) == "function" and (chase :: any).IsChased() == true
end

local function hasContent(gui: Instance): boolean
	for _, child in gui:GetChildren() do
		if child:IsA("GuiObject") and child.Visible then
			return true
		end
	end
	return false
end

-- Une scène ou une fenêtre se voit en ce moment (avant l'ouverture).
local function occupied(own: ScreenGui): boolean
	for _, key in REWARD.WaitMasks do
		if HudMask.IsActive(key) then
			return true
		end
	end
	for _, child in screens() do
		if child ~= own and child:IsA("ScreenGui") and child.Enabled then
			if isWindow(child) or (table.find(REWARD.WaitScreens, child.Name) ~= nil and hasContent(child)) then
				return true
			end
		end
	end
	return false
end

-- Fenêtres allumées pour leur code, même cachées par un masque (le nôtre compris).
local function windows(own: ScreenGui): { [Instance]: boolean }
	local list: { [Instance]: boolean } = {}
	for _, child in screens() do
		if child ~= own and child:IsA("ScreenGui") and isWindow(child) and HudMask.IsShown(child) then
			list[child] = true
		end
	end
	return list
end

------------------------------------------------------------------------------
-- Écran
------------------------------------------------------------------------------

local function set(target: View, object: any, property: string, value: any)
	if object == nil then
		return
	end
	local known = false
	for _, entry in target.saved do
		if entry.object == object and entry.property == property then
			known = true
			break
		end
	end
	if not known then
		table.insert(target.saved, { object = object, property = property, value = object[property] })
	end
	object[property] = value
end

local function element(stage: Instance, path: string, class: string): any
	local found = Find.path(stage, path)
	return if found and found:IsA(class) then found else nil
end

-- L'image et l'échelle de cet objet, en attributs sur Item et ItemShadow ; nil s'il en manque une.
local function look(object: Instance): (string?, number?)
	local image = object:GetAttribute(GIFT.ItemId)
	local scale = object:GetAttribute("Scale_" .. GIFT.ItemId)
	if type(image) ~= "string" or image == "" or type(scale) ~= "number" or scale <= 0 then
		return nil, nil
	end
	return image, scale
end

-- L'écran de Clément prêt pour cet objet, ou nil (message en ligne).
local function ready(): View?
	local gui = playerGui()
	local screen = if gui then gui:FindFirstChild(REWARD.Screen) else nil
	local stage = if screen and screen:IsA("ScreenGui") then element(screen, "Stage", "GuiObject") else nil
	if stage == nil or Items.ById[GIFT.ItemId] == nil then
		return nil
	end
	for _, name in { "Title", "ItemName", "Gain" } do
		if element(stage, name, "TextLabel") == nil then
			return nil
		end
	end
	for _, name in { "Item", "ItemShadow" } do
		local object = element(stage, name, "ImageLabel")
		if object == nil or look(object) == nil or object:FindFirstChildOfClass("UIScale") == nil then
			return nil
		end
	end
	local income = Formulas.RoundIncome(Formulas.ItemIncome(GIFT.ItemId))
	if type(income) ~= "number" or not (income > 0) then
		return nil
	end
	local ok: GuiButton? = element(stage, REWARD.OkButton, "GuiButton")
	if ok == nil then -- autre nom : le premier bouton trouvé (la note n'en a qu'un)
		for _, descendant in (stage :: GuiObject):GetDescendants() do
			if descendant:IsA("GuiButton") then
				ok = descendant
				break
			end
		end
	end
	return { gui = screen :: ScreenGui, stage = stage, income = income, ok = ok, saved = {}, others = {} }
end

local function clock(seconds: number): string
	local whole = math.max(0, math.ceil(seconds))
	return string.format("%d:%02d", whole // 60, whole % 60)
end

local function fill(target: View)
	local stage = target.stage
	set(target, element(stage, "Title", "TextLabel"), "Text", if GIFT.Early then REWARD.Titles.Early else REWARD.Titles.End)
	set(target, element(stage, "ItemName", "TextLabel"), "Text", string.upper(Items.ById[GIFT.ItemId].DisplayName))
	set(target, element(stage, "Gain", "TextLabel"), "Text", Format.income(target.income))
	local lock = element(stage, "LockTag", "GuiObject")
	if lock then
		set(target, lock, "Visible", GIFT.LockSeconds > 0)
		set(target, element(lock, "Time", "TextLabel"), "Text", clock(GIFT.LockSeconds))
	end
	if GIFT.Shown then
		local unlock = element(stage, "UnlockHint", "TextLabel")
		set(target, unlock, "Visible", GIFT.LockSeconds > 0)
		set(target, unlock, "Text", string.format(REWARD.UnlockHint, math.round(GIFT.LockSeconds / 60)))
	end
	for _, name in { "Item", "ItemShadow" } do
		local object = element(stage, name, "ImageLabel")
		local image, scale = look(object)
		set(target, object, "Image", image)
		set(target, object:FindFirstChildOfClass("UIScale"), "Scale", scale)
	end
	for _, name in REWARD.Bonus do -- aucun bonus d'argent ni de vitesse (Cantin, 22/12)
		set(target, element(stage, name, "GuiObject"), "Visible", false)
	end
end

-- Hauteur de `object` à la part `k` de la sienne, ouverte depuis son milieu quel que soit son AnchorPoint.
local function openBand(target: View, object: GuiObject, size: UDim2, position: UDim2, k: number)
	local shift = (0.5 - object.AnchorPoint.Y) * (1 - k)
	set(target, object, "Size", UDim2.new(size.X.Scale, size.X.Offset, size.Y.Scale * k, size.Y.Offset * k))
	set(target, object, "Position", UDim2.new(position.X.Scale, position.X.Offset, position.Y.Scale + size.Y.Scale * shift, position.Y.Offset + size.Y.Offset * shift))
end

-- Mouvements de la note (repère 844 × 390), à partir des valeurs de Clément lues ici ; rend la fonction jouée à chaque image.
local function movements(target: View): (number) -> ()
	local stage = target.stage
	local steps: { (number) -> () } = {}
	local band = element(stage, REWARD.Band, "GuiObject")
	local rays = element(stage, "BandRays", "GuiObject")
	if band == nil and rays and rays.Parent ~= stage and rays.Parent:IsA("GuiObject") then
		band = rays.Parent -- autre nom : le cadre qui porte les rayons de la bande
	end
	if band then
		local size, position = band.Size, band.Position
		local open = false
		table.insert(steps, function(t: number)
			if not open then
				open = t >= REWARD.BandTime
				local k = if open then 1 else TweenService:GetValue(t / REWARD.BandTime, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
				openBand(target, band, size, position, k)
			end
		end)
	end
	for _, name in { "Item", "ItemShadow" } do
		local object = element(stage, name, "ImageLabel")
		local uiScale = object:FindFirstChildOfClass("UIScale")
		local scale, position, rotation = uiScale.Scale, object.Position, object.Rotation
		table.insert(steps, function(t: number)
			local u = math.clamp((t - REWARD.BandTime) / REWARD.PopTime, 0, 1)
			set(target, uiScale, "Scale", scale * TweenService:GetValue(u, Enum.EasingStyle.Back, Enum.EasingDirection.Out))
			local wave = math.sin(2 * math.pi * t / REWARD.Float.Period)
			local pixels = REWARD.Float.Pixels * stage.AbsoluteSize.Y / REWARD.Height
			set(target, object, "Position", UDim2.new(position.X.Scale, position.X.Offset, position.Y.Scale, position.Y.Offset + pixels * wave))
			set(target, object, "Rotation", rotation + REWARD.Float.Turn * wave)
		end)
	end
	for name, speed in REWARD.Rays do
		local turning = element(stage, name, "GuiObject")
		if turning then
			local rotation = turning.Rotation
			table.insert(steps, function(t: number)
				set(target, turning, "Rotation", rotation + (speed * t) % 360)
			end)
		end
	end
	for name, way in REWARD.Films do
		local tiles = element(stage, name .. ".Tiles", "GuiObject")
		local step = if tiles then tiles:GetAttribute("StepScale") else nil
		if tiles and type(step) == "number" and step > 0 then
			local position = tiles.Position
			table.insert(steps, function(t: number)
				local width = tiles.Parent.AbsoluteSize.X
				if width > 0 then
					local moved = (REWARD.FilmSpeed * t * stage.AbsoluteSize.X / REWARD.Width / width) % step
					set(target, tiles, "Position", UDim2.new(position.X.Scale + way * moved, position.X.Offset, position.Y.Scale, position.Y.Offset))
				end
			end)
		end
	end
	return function(t: number)
		for _, step in steps do
			step(t)
		end
	end
end

local function holdMessages(on: boolean)
	local notify = optional(controllers, "NotifyController")
	if notify ~= nil and type(notify.SetHold) == "function" then
		pcall(notify.SetHold, on)
	end
end

local function stopTicking()
	local connection = heartbeat
	heartbeat = nil
	if connection then
		connection:Disconnect()
	end
end

-- L'image de l'objet, encore à sa place à l'écran, part vers sa case.
local function flyToHud(current: View)
	local top = optional(controllers, "EventTopController")
	if top ~= nil and type(top.FlyGift) == "function" then
		local ok, err = pcall(top.FlyGift, element(current.stage, "Item", "ImageLabel"))
		if not ok then
			warn(`[TutoReward] {err}`)
		end
	end
end

-- Seul chemin de sortie (OK, délai, interruption, erreur) : masque retiré, messages relâchés, écran remis comme Clément l'a posé.
-- fly : le joueur l'a fermé ou il a fait son temps ; interrompu, l'objet ne vole pas.
local function finish(fly: boolean?)
	local current = view
	view = nil
	state = "Done"
	closedAt = os.clock()
	stopTicking()
	HudMask.Pop(REWARD.MaskKey)
	holdMessages(false)
	if current == nil then
		return
	end
	Motion.StopRoll(element(current.stage, "Gain", "TextLabel"))
	closing = true
	Motion.Close(current.gui, function()
		closing = false
		if fly and GIFT.Shown then
			flyToHud(current)
		end
		for _, entry in current.saved do
			entry.object[entry.property] = entry.value
		end
	end)
	Motion.SetCloser(current.gui, nil)
end

local function open(target: View)
	view = target
	state = "Open"
	openedAt = os.clock()
	local gui = target.gui
	fill(target)
	local ok = target.ok
	if ok and not wired[ok] then
		wired[ok] = true
		Motion.Activated(ok):Connect(TutoReward.Close)
	end
	if not Motion.IsReduced() then
		set(target, ok, "Visible", false)
		set(target, element(target.stage, "Gain", "TextLabel"), "Visible", false)
		target.animate = movements(target)
	end
	for _, child in gui:GetChildren() do
		if child:IsA("GuiObject") then
			Motion.KeepScale(child) -- l'entrée est celle de la note, pas celle des fenêtres
		end
	end
	target.others = windows(gui)
	Motion.SetCloser(gui, TutoReward.Close)
	HudMask.Push(REWARD.MaskKey, { KeepScreens = { REWARD.Screen }, Also = { "UI_Tutorial" } })
	holdMessages(true)
	if target.animate then
		target.animate(0)
	end
	Motion.Open(gui, if moments and moments.Has("Tuto_Reward") then "Tuto_Reward" else nil)
end

local function interrupted(current: View): boolean
	if current.gui.Parent == nil or not current.gui.Enabled or busy() then
		return true
	end
	for window in windows(current.gui) do
		if not current.others[window] then
			return true -- le joueur vient d'en ouvrir une
		end
	end
	return false
end

local function playOpen(current: View, check: boolean)
	local t = os.clock() - openedAt
	local cut = check and interrupted(current)
	if cut or t >= REWARD.Seconds then
		finish(not cut)
		return
	end
	local animate = current.animate
	if animate == nil then
		return
	end
	animate(t)
	local gain = element(current.stage, "Gain", "TextLabel")
	if not gain.Visible and t >= REWARD.BandTime + REWARD.PopTime then
		gain.Visible = true
		Motion.Roll(gain, 0, current.income, Format.income, TweenInfo.new(REWARD.CountTime, Enum.EasingStyle.Quad, Enum.EasingDirection.Out))
	end
	local ok = current.ok
	if ok and not ok.Visible and t >= REWARD.OkAt then
		ok.Visible = true
		Motion.Pop(ok, Tutorial.V5.GiftPop.From, TweenInfo.new(Tutorial.V5.GiftPop.Time, Enum.EasingStyle.Back, Enum.EasingDirection.Out))
	end
end

-- « YOU GOT A HOVERBOARD! » dans les messages du bas, quand l'écran n'a jamais trouvé sa place (WaitMax).
local function sayGift()
	local item, notify = Items.ById[GIFT.ItemId], optional(controllers, "NotifyController")
	if item == nil or notify == nil or type(notify.Show) ~= "function" then
		return
	end
	local name = string.upper(item.DisplayName)
	local text = string.gsub(Tutorial.V5.Texts.Gift, "{article}", if string.find(name, "^[AEIOU]") then "AN" else "A")
	pcall(notify.Show, (string.gsub(text, "{name}", name)), "Success")
end

local function step(dt: number)
	sinceCheck += dt
	local check = sinceCheck >= CHECK
	if check then
		sinceCheck = 0
	end
	local current = view
	if current then
		playOpen(current, check)
	elseif state == "Waiting" and check then
		local now = os.clock()
		local target = ready() -- nil un instant : écran recréé à la réapparition
		if now - dueAt >= REWARD.WaitMax then
			finish()
			sayGift() -- l'écran n'a jamais trouvé sa place : l'objet est là, un message le dit au moins
		elseif target ~= nil and now - dueAt >= REWARD.Settle and now >= notBefore and not busy() and not occupied(target.gui) then
			open(target)
		end
	end
end

local function tick(dt: number)
	local ok, err = pcall(step :: any, dt)
	if not ok then
		warn(`[TutoReward] {err}`)
		finish()
	end
end

-- L'objet offert est dans l'inventaire du joueur.
local function owned(): boolean
	local api = optional(controllers, "InventoryController")
	if api == nil or type(api.GetInventory) ~= "function" then
		return false
	end
	local ok, inventory = pcall(api.GetInventory)
	for _, entry in if ok and type(inventory) == "table" and type(inventory.Items) == "table" then inventory.Items else {} do
		if type(entry) == "table" and entry.ItemId == GIFT.ItemId then
			return true
		end
	end
	return false
end

function TutoReward.Update(hint: string?, earliest: number?): boolean
	lastHint = hint
	notBefore = earliest or 0
	local due = hint == "TutorialGift"
	if hint == "TutorialComplete" and not GIFT.Early then
		due = state ~= "Idle" or owned()
	end
	local now = os.clock()
	if state == "Done" and not due and now - closedAt >= REWARD.Seconds then
		state = "Idle" -- le tuto rejoué (TutorialReset) le remontrera
	end
	if due and state == "Idle" and ready() ~= nil then
		state = "Waiting"
		dueAt = now
		sinceCheck = 0
		if heartbeat == nil then
			heartbeat = RunService.Heartbeat:Connect(tick)
		end
	end
	return due and state ~= "Idle"
end

function TutoReward.IsOpen(): boolean
	return state == "Open"
end

function TutoReward.Close()
	if state == "Open" then
		finish(true)
	end
end

function TutoReward.Holds(): boolean
	return state == "Waiting" or state == "Open" or closing
end

function TutoReward.GetState(): string
	return state
end

return TutoReward
