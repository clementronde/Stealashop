-- Banc manette1812 (Cantin 18/12 : « adaptation du jeu à la console, pour manette, en priorité » ; Features.GamepadSupport /
-- GamepadSupportDev). Vrais Config/DeepFreeze, Gamepad, Features, Lockpick, Shared/Gamepad, Contract/Find,
-- Controllers/GamepadController et Controllers/UI/LockpickSkin sur un faux arbre Roblox (instances, GuiService,
-- UserInputService, ContextActionService). Faux : UI/Motion (GetState, Dismiss, HasCloser), LiveFeatures.On, modules de vues.
-- Vérifie : fenêtre sans ScreenGroup mais avec fermeture (boutique Robux, récompenses) choisie à la manette ; vue posée
-- par-dessus (UI_TrainingTiers) qui prend la sélection, fermée par ButtonB (sa fonction Close) ; onglet cadre (Clickable)
-- choisi puis cliqué par ButtonA ; « PRESS X » du crochetage ; clavier inchangé ; coupé = comme avant ; textes des sources.
-- SOURCES[chemin] = texte (sans \r), VERBOSE : posés par run.sh.

local checks, fails = 0, 0

local function check(cond: any, label: string)
	checks += 1
	if cond then
		if VERBOSE then
			print("ok    " .. label)
		end
	else
		fails += 1
		print("ÉCHEC " .. label)
	end
end

local function src(name: string): string
	local s = SOURCES[name]
	assert(type(s) == "string", "source absente : " .. name)
	return s
end

local function has(name: string, needle: string): boolean
	return string.find(src(name), needle, 1, true) ~= nil
end

------------------------------------------------------------------------------
-- Faux Roblox
------------------------------------------------------------------------------

local ENUM = {}
local function enumItem(kind: string, name: string, value: number?): any
	return setmetatable({ Name = name, Value = value or 0, EnumType = kind }, ENUM)
end
local function enumKind(kind: string, names: { string }): any
	local t = {}
	for i, n in names do
		t[n] = enumItem(kind, n, i)
	end
	return t
end
local Enum = {
	KeyCode = enumKind("KeyCode", { "ButtonA", "ButtonB", "ButtonX", "ButtonY", "ButtonL1", "ButtonR1", "ButtonR2", "DPadLeft", "DPadRight", "E", "F" }),
	UserInputState = enumKind("UserInputState", { "Begin", "End" }),
	ContextActionResult = enumKind("ContextActionResult", { "Pass", "Sink" }),
	ContextActionPriority = { Medium = enumItem("ContextActionPriority", "Medium", 2000), High = enumItem("ContextActionPriority", "High", 3000) },
	UserInputType = enumKind("UserInputType", { "MouseButton1", "Touch", "Gamepad1", "Keyboard" }),
	PreferredInput = enumKind("PreferredInput", { "KeyboardAndMouse", "Gamepad", "Touch" }),
	RenderPriority = { Last = enumItem("RenderPriority", "Last", 2000) },
}
local function fakeTypeof(x: any): string
	if type(x) == "table" and getmetatable(x) == ENUM then
		return "EnumItem"
	end
	return typeof(x)
end

local KINDS: { [string]: { string } } = {
	TextLabel = { "GuiObject" },
	ImageLabel = { "GuiObject" },
	Frame = { "GuiObject" },
	TextButton = { "GuiButton", "GuiObject" },
	ScreenGui = { "LayerCollector" },
}
local Inst = {}
local methods: { [string]: any } = {}
Inst.__index = function(self: any, key: string): any
	if methods[key] then
		return methods[key]
	end
	local props = rawget(self, "_p")
	if props[key] ~= nil then
		return props[key]
	end
	return methods.FindFirstChild(self, key)
end
Inst.__newindex = function(self: any, key: string, value: any)
	local props = rawget(self, "_p")
	if key == "Parent" then
		local old = props.Parent
		if old then
			local list = rawget(old, "_c")
			for i, c in list do
				if c == self then
					table.remove(list, i)
					break
				end
			end
		end
		if value then
			table.insert(rawget(value, "_c"), self)
		end
	end
	props[key] = value
end
local function new(class: string, name: string?, parent: any?, props: { [string]: any }?): any
	local obj = setmetatable({ _p = { ClassName = class, Name = name or class }, _c = {}, _a = {} }, Inst)
	for k, val in props or {} do
		obj[k] = val
	end
	if parent then
		obj.Parent = parent
	end
	return obj
end
function methods.IsA(self: any, class: string): boolean
	if self.ClassName == class or class == "Instance" then
		return true
	end
	for _, k in KINDS[self.ClassName] or {} do
		if k == class then
			return true
		end
	end
	return false
end
function methods.GetChildren(self: any): { any }
	return table.clone(rawget(self, "_c"))
end
function methods.FindFirstChild(self: any, name: string, recursive: boolean?): any
	for _, c in rawget(self, "_c") do
		if c.Name == name then
			return c
		end
	end
	if recursive then
		for _, c in rawget(self, "_c") do
			local found = methods.FindFirstChild(c, name, true)
			if found then
				return found
			end
		end
	end
	return nil
end
function methods.WaitForChild(self: any, name: string): any
	return assert(methods.FindFirstChild(self, name), "WaitForChild " .. name)
end
function methods.FindFirstChildOfClass(self: any, class: string): any
	for _, c in rawget(self, "_c") do
		if c.ClassName == class then
			return c
		end
	end
	return nil
end
function methods.GetDescendants(self: any): { any }
	local out = {}
	for _, c in rawget(self, "_c") do
		table.insert(out, c)
		for _, d in methods.GetDescendants(c) do
			table.insert(out, d)
		end
	end
	return out
end
function methods.IsDescendantOf(self: any, other: any): boolean
	local p = self.Parent
	while p do
		if p == other then
			return true
		end
		p = p.Parent
	end
	return false
end
function methods.FindFirstAncestorWhichIsA(self: any, class: string): any
	local p = self.Parent
	while p do
		if methods.IsA(p, class) then
			return p
		end
		p = p.Parent
	end
	return nil
end
function methods.GetFullName(self: any): string
	local p = self.Parent
	return if p then methods.GetFullName(p) .. "." .. self.Name else self.Name
end
function methods.GetAttribute(self: any, name: string): any
	return rawget(self, "_a")[name]
end
function methods.SetAttribute(self: any, name: string, value: any)
	rawget(self, "_a")[name] = value
end
local Instance = { new = function(class: string): any
	return new(class)
end }

local function signal(): any
	local fns = {}
	return {
		fns = fns,
		Connect = function(_self: any, fn: any): any
			table.insert(fns, fn)
			return { Disconnect = function() end }
		end,
		Fire = function(_self: any, ...: any)
			for _, fn in table.clone(fns) do
				fn(...)
			end
		end,
	}
end

local UserInputService: any = {
	TouchEnabled = false,
	KeyboardEnabled = true,
	PreferredInput = Enum.PreferredInput.KeyboardAndMouse,
	InputBegan = signal(),
	LastInputTypeChanged = signal(),
}
local preferredChanged = signal()
function UserInputService.GetPropertyChangedSignal(_self: any, _name: string): any
	return preferredChanged
end
function UserInputService.GetLastInputType(_self: any): any
	return Enum.UserInputType.Keyboard
end
function UserInputService.GetStringForKeyCode(_self: any, key: any): string
	return key.Name -- comme une manette Xbox : « ButtonX » → KeyText « X »
end
local tenFoot = false -- 21/12 : console (GuiService:IsTenFootInterface)
local GuiService: any = { SelectedObject = nil, IsTenFootInterface = function(_self: any): boolean
	return tenFoot
end }
local chatParts: { [string]: any } = { ChatWindowConfiguration = { Enabled = true }, ChatInputBarConfiguration = { Enabled = true } }
local bindings: { [string]: any } = {}
local ContextActionService = {
	BindActionAtPriority = function(_self: any, name: string, fn: any, _touch: boolean, _priority: number, ...: any)
		bindings[name] = { fn = fn, keys = { ... } }
	end,
	UnbindAction = function(_self: any, name: string)
		bindings[name] = nil
	end,
}
local PlayerGui = new("PlayerGui", "PlayerGui")
local player = new("Player", "Player")
PlayerGui.Parent = player
local ReplicatedStorage = new("Folder", "ReplicatedStorage")
local decoded: { [string]: any } = {} -- L-974 : faux HttpService.JSONDecode (états PollState)
local services: { [string]: any } = {
	Players = { LocalPlayer = player },
	ReplicatedStorage = ReplicatedStorage,
	RunService = { RenderStepped = signal(), IsStudio = function()
		return false
	end },
	UserInputService = UserInputService,
	Workspace = { CurrentCamera = {}, GetServerTimeNow = function(_self: any): number
		return 1000
	end },
	MarketplaceService = { PromptProductPurchase = function() end },
	HttpService = { JSONDecode = function(_self: any, text: string): any
		return decoded[text]
	end },
	GuiService = GuiService,
	ContextActionService = ContextActionService,
	TextChatService = { FindFirstChildOfClass = function(_self: any, className: string): any
		return chatParts[className]
	end },
}
local game = { GetService = function(_self: any, name: string): any
	return assert(services[name], "service " .. name)
end }
local function v3(x: number, y: number, z: number): any
	return { X = x, Y = y, Z = z }
end
local Vector3 = { new = v3, zero = v3(0, 0, 0) }
local CFrame = { new = function(): any
	return {}
end, Angles = function(): any
	return {}
end }
local Color3 = { fromHex = function(h: string): any
	return { hex = h }
end, fromRGB = function(): any
	return {}
end }
local ColorSequence = { new = function(): any
	return {}
end }
local fakeTask = { spawn = function(_fn: any) end, delay = function() end, wait = function() end }

local cache: { [any]: any } = {}
local function fakeRequire(module: any): any
	if cache[module] ~= nil then
		return cache[module]
	end
	local props = rawget(module, "_p")
	local value = props._value
	if value == nil then
		local text = string.gsub(src(props._source), "\nexport type ", "\ntype ")
		local chunk = assert(loadstring("local script, require, game, Instance, Enum, task, typeof, Vector3, CFrame, Color3, ColorSequence = ...\n" .. text, props.Name)) :: any
		value = chunk(module, fakeRequire, game, Instance, Enum, fakeTask, fakeTypeof, Vector3, CFrame, Color3, ColorSequence)
	end
	cache[module] = value
	return value
end
local function module(name: string, parent: any, source: string?, value: any?): any
	return new("ModuleScript", name, parent, { _source = source, _value = value })
end

local liveOn: { [string]: boolean } = { GamepadSupport = true, LockpickSkin = true }
local Shared = new("Folder", "Shared", ReplicatedStorage)
local ConfigFolder = new("Folder", "Config", Shared)
module("DeepFreeze", ConfigFolder, "shared/Config/DeepFreeze.luau")
module("Gamepad", ConfigFolder, "shared/Config/Gamepad.luau")
local FeaturesModule = module("Features", ConfigFolder, "shared/Config/Features.luau")
local LockpickCfg = module("Lockpick", ConfigFolder, "shared/Config/Lockpick.luau")
module("LiveFeatures", Shared, nil, { On = function(name: string): boolean
	return liveOn[name] == true
end })
local GamepadShared = module("Gamepad", Shared, "shared/Gamepad.luau")
local Contract = new("Folder", "Contract", Shared)
module("Find", Contract, "shared/Contract/Find.luau")
module("UI", Contract, nil, { BillboardFolder = { "Assets", "UI" } })

-- Contrôleurs : vrai GamepadController, faux Motion (fermetures), faux modules des vues.
local Controllers = new("Folder", "Controllers")
local UIFolder = new("Folder", "UI", Controllers)
local closers: { [any]: () -> () } = {}
local dismissed: { any } = {}
module("Motion", UIFolder, nil, {
	GetState = function(_gui: any): string?
		return nil
	end,
	HasCloser = function(gui: any): boolean
		return closers[gui] ~= nil
	end,
	Close = function(gui: any) -- L-974 : StarterPackOfferController.close
		gui.Enabled = false
	end,
	Open = function(gui: any)
		gui.Enabled = true
	end,
	Dismiss = function(gui: any)
		table.insert(dismissed, gui)
		local c = closers[gui]
		if c then
			c()
		end
	end,
})
local tierCloses = 0
local RobuxShopFolder = new("Folder", "RobuxShop", Controllers)
module("TrainingTiers", RobuxShopFolder, nil, { Close = function()
	tierCloses += 1
end })
local chased = false -- 23/12 : vigile aux trousses
module("ChaseController", Controllers, nil, { IsChased = function(): boolean
	return chased
end })
local PadController = module("GamepadController", Controllers, "client/Controllers/GamepadController.luau")
-- L-974 : vrais contrôleurs de l'offre Starter Pack et du sondage (fermetures appelées par ButtonB).
module("Boosts", ConfigFolder, "shared/Config/Boosts.luau")
module("Monetization", ConfigFolder, "shared/Config/Monetization.luau")
local PollState = signal()
local NetFolder = new("Folder", "Net", Shared)
module("Net", NetFolder, nil, { Client = { PollState = PollState, PollVote = { Fire = function() end } } })
local StarterModule = module("StarterPackOfferController", Controllers, "client/Controllers/StarterPackOfferController.luau")
local PollModule = module("PollController", Controllers, "client/Controllers/PollController.luau")
local SkinModule = module("LockpickSkin", UIFolder, "client/Controllers/UI/LockpickSkin.luau")

local Features = fakeRequire(FeaturesModule)
local Gamepad = fakeRequire(GamepadShared)
local Pad = fakeRequire(PadController)
local Skin = fakeRequire(SkinModule)
fakeRequire(LockpickCfg)

local function setInput(name: string)
	UserInputService.PreferredInput = Enum.PreferredInput[name]
end

local function button(name: string, parent: any, x: number, y: number, class: string?): any
	return new(class or "TextButton", name, parent, {
		Visible = true,
		Selectable = (class or "TextButton") == "TextButton",
		AbsolutePosition = { X = x, Y = y },
		AbsoluteSize = { X = 100, Y = 50 },
	})
end

local function screen(name: string, order: number): any
	return new("ScreenGui", name, PlayerGui, { Enabled = false, DisplayOrder = order })
end

local function input(key: string): any
	return { KeyCode = Enum.KeyCode[key], UserInputType = Enum.UserInputType.Gamepad1, UserInputState = Enum.UserInputState.Begin }
end

-- Fenêtres (comme dans la place : sans attribut ScreenGroup)
local shop = screen("UI_RobuxShop_v2", 7)
local shopRoot = new("Frame", "Root", shop, { Visible = true })
local shopClose = button("CloseButton", shopRoot, 900, 0)
local shopTab = button("OffersTab", shopRoot, 10, 40)
local shopBuy = button("BuyButton", shopRoot, 300, 200)
local shopClosed = 0
closers[shop] = function()
	shopClosed += 1
	shop.Enabled = false
end
local tiers = screen("UI_TrainingTiers", 8)
local tiersRoot = new("Frame", "Root", tiers, { Visible = true })
local tierBuy = button("BuyTier", tiersRoot, 400, 300)
local rewards = screen("UI_Rewards", 5)
local rewardsRoot = new("Frame", "Root", rewards, { Visible = true })
local tabs = new("Frame", "Tabs", rewardsRoot, { Visible = true })
local dailyTab = button("DailyTab", tabs, 10, 5, "Frame")
local playtimeTab = button("PlaytimeTab", tabs, 120, 5, "Frame")
local claim = button("DailyClaimButton", rewardsRoot, 300, 300)
closers[rewards] = function()
	rewards.Enabled = false
end
local legacy = screen("UI_Inventory", 5)
legacy:SetAttribute("ScreenGroup", "Menu")
local legacyRoot = new("Frame", "Root", legacy, { Visible = true })
local legacyFirst = button("EquipBest", legacyRoot, 20, 20)

local function closeAll()
	for _, gui in { shop, tiers, rewards, legacy } do
		gui.Enabled = false
	end
	GuiService.SelectedObject = nil
end

------------------------------------------------------------------------------
-- Tests
------------------------------------------------------------------------------

check(Features.GamepadSupport == true and Features.GamepadSupportDev == true, "Config/Features : GamepadSupport = true, GamepadSupportDev = true")
local GamepadCfg = Gamepad.Config()
check(GamepadCfg ~= nil and GamepadCfg.Popups.UI_TrainingTiers.Module == "RobuxShop/TrainingTiers" and GamepadCfg.Popups.UI_TrainingTiers.Close == "Close",
	"Config/Gamepad.Popups : UI_TrainingTiers → RobuxShop/TrainingTiers.Close")
check(GamepadCfg ~= nil and GamepadCfg.Texts.LockpickPress == "PRESS %s", "Config/Gamepad.Texts.LockpickPress = « PRESS %s »")

Pad.Start()
check(bindings.GamepadBack ~= nil and bindings.GamepadBack.keys[1] == Enum.KeyCode.ButtonB, "ButtonB lié (GamepadBack)")
check(#UserInputService.InputBegan.fns >= 1, "ButtonA écouté (UserInputService.InputBegan)")

-- 1. Boutique Robux (pas de ScreenGroup, fermeture de Motion) à la manette
setInput("Gamepad")
check(Gamepad.SupportOn() == true and Gamepad.IsActive() == true, "manette : SupportOn et IsActive")
closeAll()
shop.Enabled = true
Pad.Update()
check(GuiService.SelectedObject == shopTab, `boutique Robux ouverte : premier bouton choisi (OffersTab), pas la croix ({GuiService.SelectedObject and GuiService.SelectedObject.Name})`)
check(Pad.GetState().Menu == "UI_RobuxShop_v2", "boutique Robux comptée comme fenêtre")

-- 2. Vue des paliers par-dessus : la sélection y va et ne retourne plus dans la boutique ; ButtonB la ferme
tiers.Enabled = true
Pad.Update()
check(GuiService.SelectedObject == tierBuy, "UI_TrainingTiers par-dessus : sélection sur son bouton")
Pad.Update()
check(GuiService.SelectedObject == tierBuy, "UI_TrainingTiers : la sélection reste dans la vue (pas ramenée dans la boutique)")
local fired = bindings.GamepadBack.fn("GamepadBack", Enum.UserInputState.Begin, input("ButtonB"))
check(tierCloses == 1 and shopClosed == 0, `ButtonB : TrainingTiers.Close appelé une fois, boutique gardée ({tierCloses}, {shopClosed})`)
check(fired == Enum.ContextActionResult.Sink, "ButtonB : appui pris (Sink)")
tiers.Enabled = false -- ce que fait la vraie Close
Pad.Update()
check(GuiService.SelectedObject == shopTab, "vue fermée : la sélection revient dans la boutique")
local fired2 = bindings.GamepadBack.fn("GamepadBack", Enum.UserInputState.Begin, input("ButtonB"))
check(shopClosed == 1 and fired2 == Enum.ContextActionResult.Sink, "ButtonB sur la boutique : sa fermeture de contrôleur")
Pad.Update()
check(GuiService.SelectedObject == nil, "boutique fermée : sélection rendue (le perso remarche)")

-- 3. Récompenses : onglets cadres de Clément
local clicked: { string } = {}
Gamepad.Clickable(dailyTab, function()
	table.insert(clicked, "Daily")
end)
Gamepad.Clickable(playtimeTab, function()
	table.insert(clicked, "Playtime")
end)
Gamepad.Clickable(claim, function()
	table.insert(clicked, "Claim")
end)
check(dailyTab.Selectable == true and playtimeTab.Selectable == true, "onglets cadres : Selectable à la manette")
check(Gamepad.ClickHandler(claim) == nil, "un GuiButton n'est pas pris par Clickable (Roblox le clique déjà)")
closeAll()
rewards.Enabled = true
Pad.Update()
check(GuiService.SelectedObject == dailyTab, "récompenses ouvertes : l'onglet cadre DailyTab choisi")
GuiService.SelectedObject = playtimeTab
check(Pad.PressA(input("ButtonA")) == true and clicked[1] == "Playtime" and #clicked == 1, "ButtonA sur PlaytimeTab : son clic, une fois")
check(Pad.PressA(input("ButtonB")) == false and #clicked == 1, "ButtonB n'est pas un clic")
UserInputService.InputBegan:Fire(input("ButtonA"), true)
check(#clicked == 2 and clicked[2] == "Playtime", "ButtonA réel (InputBegan, même traité par Roblox) : le clic")
GuiService.SelectedObject = claim
check(Pad.PressA(input("ButtonA")) == false and #clicked == 2, "ButtonA sur un vrai bouton : laissé à Roblox (pas de double clic)")
playtimeTab.Visible = false
GuiService.SelectedObject = playtimeTab
check(Pad.PressA(input("ButtonA")) == false, "onglet caché : pas de clic")
playtimeTab.Visible = true

-- 4. Menu ScreenGroup d'avant : inchangé
closeAll()
legacy.Enabled = true
Pad.Update()
check(GuiService.SelectedObject == legacyFirst, "UI_Inventory (ScreenGroup) : premier bouton, comme avant")

-- 5. Crochetage : « PRESS X » à la manette, « PRESS E » au clavier
check(Skin.PadText() == "PRESS X", `crochetage à la manette : « PRESS X » ({Skin.PadText()})`)
local pressButton = new("TextButton", "PressButton")
local label = new("TextLabel", "Label", pressButton, { Text = "?" })
local shadow = new("TextLabel", "LabelShadow", pressButton, { Text = "?" })
Skin.Press(pressButton)
check(label.Text == "PRESS X" and shadow.Text == "PRESS X", `PressButton.Label et LabelShadow : « PRESS X » ({label.Text})`)

-- 6. Clavier : rien ne bouge
setInput("KeyboardAndMouse")
closeAll()
shop.Enabled = true
Pad.Update()
check(GuiService.SelectedObject == nil, "clavier : aucune sélection posée")
check(Skin.PadText() == nil, "clavier : pas de texte manette")
Skin.Press(pressButton)
check(label.Text == "PRESS E", `clavier : « PRESS E » ({label.Text})`)
setInput("Touch")
Skin.Press(pressButton)
check(label.Text == "TAP!", `tactile : « TAP! » ({label.Text})`)

-- 7. Coupé (GamepadSupport) : comme avant
liveOn.GamepadSupport = false
setInput("Gamepad")
check(Gamepad.SupportOn() == false and Gamepad.IsActive() == true, "coupé : SupportOn faux, la manette reste active (a419)")
closeAll()
shop.Enabled = true
Pad.Update()
check(GuiService.SelectedObject == nil and Pad.GetState().Menu == nil, "coupé : boutique sans ScreenGroup pas une fenêtre (comme avant)")
tiers.Enabled = true
local before = tierCloses
local passed = bindings.GamepadBack.fn("GamepadBack", Enum.UserInputState.Begin, input("ButtonB"))
check(tierCloses == before and passed == Enum.ContextActionResult.Pass, "coupé : ButtonB ne ferme pas la vue (Pass)")
local freshTab = button("GiftTab", tabs, 230, 5, "Frame")
Gamepad.Clickable(freshTab, function() end)
check(freshTab.Selectable == false and Gamepad.ClickHandler(freshTab) == nil, "coupé : Clickable ne touche rien")
GuiService.SelectedObject = dailyTab
check(Pad.PressA(input("ButtonA")) == false, "coupé : ButtonA ne clique pas le cadre")
check(Skin.PadText() == nil, "coupé : « PRESS E » gardé")
closeAll()
legacy.Enabled = true
Pad.Update()
check(GuiService.SelectedObject == legacyFirst, "coupé : menu ScreenGroup toujours choisi (a419)")
liveOn.GamepadSupport = true

-- 9. L-974 : offre Starter Pack et sondage (Clément 18/12, v2783 / v2784), ouverts seuls par-dessus le jeu
local Starter = fakeRequire(StarterModule)
local Poll = fakeRequire(PollModule)
check(GamepadCfg.Popups.UI_StarterPack.Module == "StarterPackOfferController" and GamepadCfg.Popups.UI_Poll.Module == "PollController"
	and GamepadCfg.Popups.UI_Poll_F2R.Module == "PollController", "Config/Gamepad.Popups : UI_StarterPack, UI_Poll et UI_Poll_F2R")
local starter = screen("UI_StarterPack", 9)
local card = new("Frame", "Card", starter, { Visible = true })
local noThanks = button("NoThanksButton", starter, 600, 0) -- croix rouge en haut à droite, plus haut que le bouton d'achat
local starterBuy = button("BuyButton", card, 300, 300)
local poll = screen("UI_Poll", 9)
local pollRoot = new("Frame", "Root", poll, { Visible = true })
local pollClose = button("CloseButton", pollRoot, 700, 0)
pollClose.Activated = signal()
local choices = new("Frame", "Choices", pollRoot, { Visible = true })
local choiceButtons = {}
for i = 1, 4 do
	local b = button(`ChoiceButton{i}`, choices, 100 * i, 20)
	b.Activated = signal()
	choiceButtons[i] = b
end
local function closeAll2()
	closeAll()
	starter.Enabled = false
	poll.Enabled = false
end

-- 9a. Starter Pack à la manette : bouton d'achat choisi (pas la croix) ; ButtonB = NO THANKS
setInput("Gamepad")
closeAll2()
starter.Enabled = true
Pad.Update()
check(GuiService.SelectedObject == starterBuy, `Starter Pack ouvert : BuyButton choisi, pas NoThanksButton ({GuiService.SelectedObject and GuiService.SelectedObject.Name})`)
check(Pad.GetState().Menu == "UI_StarterPack", "Starter Pack compté comme fenêtre")
local r1 = bindings.GamepadBack.fn("GamepadBack", Enum.UserInputState.Begin, input("ButtonB"))
check(r1 == Enum.ContextActionResult.Sink and starter.Enabled == false, "ButtonB : Starter Pack fermé (StarterPackOfferController.Close), appui pris")
Pad.Update()
check(GuiService.SelectedObject == nil, "Starter Pack fermé : sélection rendue")
check(type(Starter.Close) == "function", "StarterPackOfferController.Close exposée")
Starter.Close() -- déjà fermé : rien ne casse

-- 9b. Sondage : premier choix choisi ; ButtonB ferme jusqu'au sondage suivant (closedId), comme CloseButton
PlayerGui.ChildAdded = signal()
Poll.Start()
decoded.p1 = { Id = "p1", Question = "Q", Answers = { "a", "b", "c", "d" }, Counts = { 0, 0, 0, 0 }, Total = 0, Mine = 0, EndsAt = 1060 }
decoded.p1b = { Id = "p1", Question = "Q", Answers = { "a", "b", "c", "d" }, Counts = { 1, 0, 0, 0 }, Total = 1, Mine = 0, EndsAt = 1060 }
decoded.p2 = { Id = "p2", Question = "Q2", Answers = { "x", "y" }, Counts = { 0, 0 }, Total = 0, Mine = 0, EndsAt = 1120 }
closeAll2()
PollState:Fire("p1")
check(poll.Enabled == true, "sondage p1 reçu : UI_Poll ouvert")
Pad.Update()
check(GuiService.SelectedObject == choiceButtons[1], `sondage : ChoiceButton1 choisi, pas la croix ({GuiService.SelectedObject and GuiService.SelectedObject.Name})`)
local r2 = bindings.GamepadBack.fn("GamepadBack", Enum.UserInputState.Begin, input("ButtonB"))
check(r2 == Enum.ContextActionResult.Sink and poll.Enabled == false, "ButtonB : sondage fermé sans vote, appui pris")
PollState:Fire("p1b")
check(poll.Enabled == false, "ButtonB : le même sondage ne se rouvre pas au vote suivant (closedId)")
PollState:Fire("p2")
check(poll.Enabled == true, "sondage suivant : UI_Poll rouvert")

-- 9c. Souris / tactile : la croix du sondage marche comme avant ; aucune sélection posée
setInput("KeyboardAndMouse")
GuiService.SelectedObject = nil
Pad.Update()
check(GuiService.SelectedObject == nil, "clavier : sondage ouvert sans sélection posée")
pollClose.Activated:Fire()
check(poll.Enabled == false, "CloseButton (souris) : sondage fermé")
PollState:Fire("p2")
check(poll.Enabled == false, "CloseButton : même sondage pas rouvert (closedId)")

-- 9d. Coupé (GamepadSupport) : comme avant (ButtonB passe, l'offre reste)
liveOn.GamepadSupport = false
setInput("Gamepad")
closeAll2()
starter.Enabled = true
local r3 = bindings.GamepadBack.fn("GamepadBack", Enum.UserInputState.Begin, input("ButtonB"))
check(r3 == Enum.ContextActionResult.Pass and starter.Enabled == true, "coupé : ButtonB ne ferme pas le Starter Pack (Pass)")
Pad.Update()
check(GuiService.SelectedObject == nil, "coupé : aucune sélection sur le Starter Pack")
liveOn.GamepadSupport = true
closeAll2()

-- 9e. Onglets des récompenses devenus TextButton (v2778) : bouton natif, choisi à la manette, cliqué par Roblox
local tabButton = button("GiftTab", tabs, 5, 1)
check(tabButton.Selectable == true and Gamepad.ClickHandler(tabButton) == nil, "onglet TextButton : Selectable, laissé au clic de Roblox (pas de Clickable)")
setInput("Gamepad")
rewards.Enabled = true
Pad.Update()
check(GuiService.SelectedObject == tabButton, "récompenses : onglet TextButton choisi en premier")
check(Pad.PressA(input("ButtonA")) == false, "ButtonA sur l'onglet TextButton : laissé à Roblox (pas de double clic)")
tabButton.Parent = nil
closeAll2()
check(has("client/Controllers/RewardsController.luau", "if element:IsA(\"GuiButton\") then\n\t\treturn Motion.Activated(element :: GuiButton)"),
	"RewardsController : onglet bouton branché par Motion.Activated (clic de A)")

-- 8. Sources : branchements réels
check(has("client/Controllers/UI/Motion.luau", "function Motion.HasCloser(gui: ScreenGui): boolean\n\treturn closers[gui] ~= nil"), "UI/Motion.HasCloser lit les fermetures de SetCloser")
check(has("client/Controllers/RewardsController.luau", "Gamepad.Clickable(element :: GuiObject, handler)"), "RewardsController : onglets cadres passés à Gamepad.Clickable")
check(has("client/Controllers/LockpickController.luau", "Skin.PadText else nil"), "LockpickController : version grise « PRESS X » à la manette")
check(has("client/Controllers/LockpickController.luau", "Enum.KeyCode.E, Enum.KeyCode.ButtonX"), "crochetage : ButtonX lié (le texte dit le bon bouton)")

-- 9. Console (21/12) : chat caché sur console seulement ; consigne du sac à la manette
local function chatShown(): boolean
	return chatParts.ChatWindowConfiguration.Enabled and chatParts.ChatInputBarConfiguration.Enabled
end
liveOn.GamepadSupport = true
tenFoot = false
check(Pad.HideConsoleChat() == false and chatShown(), "PC avec une manette : le chat reste")
liveOn.GamepadSupport = false
tenFoot = true
check(Pad.HideConsoleChat() == false and chatShown(), "coupé, sur console : le chat reste, comme avant")
liveOn.GamepadSupport = true
check(Pad.HideConsoleChat() == true and chatParts.ChatWindowConfiguration.Enabled == false and chatParts.ChatInputBarConfiguration.Enabled == false, "console : fenêtre et barre du chat cachées")
chatParts.ChatWindowConfiguration = nil
check(pcall(Pad.HideConsoleChat), "console sans ChatWindowConfiguration : aucune erreur")
tenFoot = false
check(has("client/Controllers/GamepadController.luau", "pcall(GamepadController.HideConsoleChat)"), "GamepadController.Start cache le chat de la console")
check(has("shared/Config/Tutorial.luau", 'Gamepad = "PRESS SELECT, THEN THE BAG"'), "tuto : consigne du sac à la manette")

-- 10. 23/12 : cartes posées seules sur le jeu, sondage pendant une fuite, sortie du HUD
do
	local calls: { [string]: number } = {}
	local guis: { [string]: any } = {}
	local function owner(name: string, answer: any)
		calls[name] = 0
		module(name, Controllers, nil, { Close = function(): any
			calls[name] += 1
			return answer
		end })
	end
	owner("TheftScreensController", nil)
	owner("HelpInviteController", nil)
	owner("TreadmillAdController", nil)
	local unlockAnswer = false
	module("UnlockBannerController", Controllers, nil, { Close = function(): any
		calls.Unlock = (calls.Unlock or 0) + 1
		return unlockAnswer
	end })
	local placing: any = nil
	module("InventoryController", Controllers, nil, { GetState = function(): any
		return { Placing = placing }
	end })
	local function pressB(): any
		return bindings.GamepadBack.fn("GamepadBack", Enum.UserInputState.Begin, input("ButtonB"))
	end
	local hud = screen("UI_HUD", 1)
	hud.Enabled = true
	local hudShop = button("RobuxShopButton", hud, 100, 360)
	local function carte(name: string): any
		guis[name] = screen(name, 6)
		return new("Frame", "Panel", guis[name], { Visible = true })
	end
	local revenge = carte("UI_Revenge")
	local revengeClose = button("Hit_Close", revenge, 700, 40)
	local getBack = button("Hit_GetBack", revenge, 500, 120)
	local unlock = carte("UI_NextPurchase")
	local unlockCross = button("CloseButton", unlock, 100, 10)
	button("Pill", unlockCross, 100, 10)
	local unlockBuy = button("BuyButton", unlock, 600, 60)

	for _, case in { { "UI_Revenge", "TheftScreensController" }, { "UI_StealWin", "TheftScreensController" }, { "UI_NextPurchase", "UnlockBannerController" },
		{ "UI_HelpInvite", "HelpInviteController" }, { "UI_TreadmillAd", "TreadmillAdController" }, { "UI_TreadmillAd_F2R", "TreadmillAdController" } } do
		local spec = GamepadCfg.Cards[case[1]]
		check(spec ~= nil and spec.Module == case[2] and spec.Close == "Close" and GamepadCfg.Popups[case[1]] == nil, `Config/Gamepad.Cards.{case[1]} → {case[2]}.Close, pas une fenêtre`)
	end
	check(GamepadCfg.Popups.UI_Poll.Calm == true and GamepadCfg.Popups.UI_Poll_F2R.Calm == true and GamepadCfg.Popups.UI_StarterPack.Calm == nil, "le sondage seul est Calm")

	-- 10a. UI_Revenge arrive : la main reste au joueur ; B la ferme, une fois
	setInput("Gamepad")
	closeAll2()
	Pad.Update()
	guis.UI_Revenge.Enabled = true
	Pad.Update()
	Pad.Update()
	check(GuiService.SelectedObject == nil and Pad.GetState().Menu == nil, "UI_Revenge montré : aucune sélection prise, pas une fenêtre")
	check(pressB() == Enum.ContextActionResult.Sink and calls.TheftScreensController == 1, "ButtonB : UI_Revenge fermé (TheftScreensController.Close)")
	-- 10b. B sert déjà : pose d'un objet, fenêtre par-dessus
	placing = "uid1"
	check(pressB() == Enum.ContextActionResult.Pass and calls.TheftScreensController == 1, "pose d'un objet en cours : ButtonB laissé à la pose")
	placing = nil
	shop.Enabled = true
	Pad.Update()
	local closedBefore = shopClosed
	check(pressB() == Enum.ContextActionResult.Sink and shopClosed == closedBefore + 1 and calls.TheftScreensController == 1, "boutique ouverte : ButtonB ferme la boutique, pas la carte")
	Pad.Update()
	-- 10c. Select : la sélection de Roblox part sur le bouton de la carte ; ensuite libre
	GuiService.SelectedObject = hudShop
	Pad.Update()
	check(GuiService.SelectedObject == getBack, `Select avec UI_Revenge montré : Hit_GetBack choisi, pas la croix ({GuiService.SelectedObject and GuiService.SelectedObject.Name})`)
	GuiService.SelectedObject = hudShop
	Pad.Update()
	check(GuiService.SelectedObject == hudShop, "déjà dans les boutons : le joueur va où il veut")
	GuiService.SelectedObject = getBack
	check(pressB() == Enum.ContextActionResult.Sink and GuiService.SelectedObject == nil, "ButtonB dans la carte : fermée, sélection rendue")
	revengeClose.Visible = true
	guis.UI_Revenge.Enabled = false
	Pad.Update()
	-- 10d. sans carte ni fenêtre : B sort du HUD, sinon l'appui passe
	GuiService.SelectedObject = hudShop
	Pad.Update()
	check(GuiService.SelectedObject == hudShop, "Select sans carte : la sélection de Roblox est gardée")
	check(pressB() == Enum.ContextActionResult.Sink and GuiService.SelectedObject == nil, "ButtonB dans le HUD : sélection rendue (le perso remarche)")
	check(pressB() == Enum.ContextActionResult.Pass, "ButtonB sans rien à fermer : l'appui passe")
	-- 10e. bandeau « Unlock » : écran toujours allumé, rien à fermer = l'appui passe
	guis.UI_NextPurchase.Enabled = true
	check(pressB() == Enum.ContextActionResult.Pass and calls.Unlock == 1, "bandeau rentré (Close rend faux) : l'appui passe")
	unlockAnswer = true
	check(pressB() == Enum.ContextActionResult.Sink, "bandeau montré : ButtonB le ferme")
	Pad.Update()
	GuiService.SelectedObject = hudShop
	Pad.Update()
	check(GuiService.SelectedObject == unlockBuy, `Select sur le bandeau : BuyButton, pas le dessin de la croix ({GuiService.SelectedObject and GuiService.SelectedObject.Name})`)
	unlock.Visible = false -- bandeau rentré
	Pad.Update()
	check(GuiService.SelectedObject == nil, "bandeau rentré : sélection rendue")
	guis.UI_NextPurchase.Enabled = false

	-- 10f. sondage : jamais la main pendant une fuite, un vol, ou l'arme au poing
	local character: any = new("Model", "Perso")
	for _, case in { { "vigile aux trousses", function(on: boolean) chased = on end }, { "objet porté", function(on: boolean) player:SetAttribute("Carrying", if on then "x" else nil) end },
		{ "dans un magasin", function(on: boolean) player:SetAttribute("StealthStore", if on then "s" else nil) end },
		{ "arme en main", function(on: boolean)
			player.Character = if on then character else nil
			if on then new("Tool", "Bat", character) end
		end } } do
		local label, set = case[1] :: string, case[2] :: any
		closeAll2()
		Pad.Update()
		set(true)
		poll.Enabled = true
		Pad.Update()
		check(GuiService.SelectedObject == nil and Pad.GetState().Menu == nil, `sondage, {label} : aucune sélection prise`)
		set(false)
		Pad.Update()
		check(GuiService.SelectedObject == nil, `sondage, {label} : toujours rien une fois libre (pas de prise en pleine course)`)
		GuiService.SelectedObject = hudShop
		Pad.Update()
		check(GuiService.SelectedObject == choiceButtons[1], `sondage, {label} : Select mène au premier choix`)
	end
	closeAll2()
	Pad.Update()
	poll.Enabled = true
	Pad.Update()
	check(GuiService.SelectedObject == choiceButtons[1], "sondage, joueur libre : premier choix choisi, comme avant")
	chased = true
	Pad.Update()
	check(GuiService.SelectedObject == nil, "poursuite pendant le sondage : la main rendue tout de suite")
	chased = false
	check(pressB() == Enum.ContextActionResult.Sink, "sondage en carte : ButtonB le ferme")

	-- 10g. coupé : ButtonB ne touche ni carte ni HUD
	closeAll2()
	liveOn.GamepadSupport = false
	guis.UI_Revenge.Enabled = true
	GuiService.SelectedObject = hudShop
	local count = calls.TheftScreensController
	Pad.Update()
	check(pressB() == Enum.ContextActionResult.Pass and calls.TheftScreensController == count and GuiService.SelectedObject == hudShop, "coupé : ButtonB passe, carte et sélection inchangées")
	liveOn.GamepadSupport = true
	guis.UI_Revenge.Enabled = false
	GuiService.SelectedObject = nil
end
-- 11. 23/12 : textes à la manette
check(GamepadCfg.Texts.GiftReady == "Ready! Press CLAIM." and has("client/Controllers/RewardsController.luau", "if Gamepad.SupportOn() and Gamepad.IsActive() then Gamepad.Config().Texts.GiftReady else hints.Ready"), "Free Gift : jamais « Tap » à la manette")

-- 12. 23/12 (L-980) : marges télé de ce que le code place lui-même ; vraies fonctions, sorties de leur fichier
do
	local V2 = {}
	V2.__add = function(a: any, b: any): any
		return setmetatable({ X = a.X + b.X, Y = a.Y + b.Y }, V2)
	end
	local Vector2 = { new = function(x: number, y: number): any
		return setmetatable({ X = x, Y = y }, V2)
	end }
	local function extract(file: string, name: string): string
		local text = string.match(src(file), `\nlocal function {name}%b().-\nend\n`)
		return string.gsub(assert(text, name), `^\nlocal function {name}`, "return function") :: any
	end
	local tv = Vector2.new(0, 0)
	local fakeUDim2 = { fromOffset = function(x: number, y: number): any
		return { X = x, Y = y }
	end }
	local placeRow = (assert(loadstring("local ROW, UDim2, Vector2, tvMargin = ...\n" .. extract("client/Controllers/HudMenuController.luau", "placeRow"))) :: any)(
		{ Gap = 8 }, fakeUDim2, Vector2, function(): any
			return tv
		end)
	local function row(): any
		local made: any = { AbsoluteSize = { X = 302, Y = 44 }, AnchorPoint = { X = 0, Y = 0 } }
		placeRow(made, { TopbarInset = { Min = { X = 120, Y = 0 }, Max = { X = 1920, Y = 58 } } })
		return made.Position
	end
	local pc = row()
	check(pc.X == 128 and pc.Y == 7, `PC : rangée du haut dans la barre de Roblox, comme avant ({pc.X}, {pc.Y})`)
	tv = Vector2.new(96, 54)
	local console = row()
	check(console.X == 128 and console.Y == 54, `console : rangée du haut à 54 px du haut ({console.X}, {console.Y})`)
	local function shift(x0: number, y0: number, margin: any): any
		local fn = (assert(loadstring("local Settings, Vector2, tv = ...\n" .. string.gsub(extract("client/Controllers/PromptDynamicController.luau", "shiftFor"), "ring: Rect%?", "ring: any"))) :: any)(
			{ ScreenMargin = 12, TutorialGap = 8 }, Vector2, margin)
		return fn({ X0 = x0, Y0 = y0, X1 = x0 + 200, Y1 = y0 + 72 }, nil, { X = 1920, Y = 1080 }, 58)
	end
	local left, right, zero = shift(0, 1050, tv), shift(1800, 0, tv), Vector2.new(0, 0)
	check(left.X == 96 and left.Y == 1080 - 54 - 72 - 1050, `console : invite en bas à gauche ramenée à 96 et 54 px ({left.X}, {left.Y})`)
	check(right.X == 1920 - 96 - 200 - 1800 and right.Y == 70, `console : invite en haut à droite à 96 px du bord, sous la barre ({right.X}, {right.Y})`)
	local before = shift(0, 1050, zero)
	check(before.X == 12 and before.Y == 1080 - 12 - 72 - 1050, `ailleurs : 12 px, comme avant ({before.X}, {before.Y})`)
end

print(`banc manette1812 : {checks} vérification(s), {fails} échec(s)`)
