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
local GuiService: any = { SelectedObject = nil }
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
local services: { [string]: any } = {
	Players = { LocalPlayer = player },
	ReplicatedStorage = ReplicatedStorage,
	RunService = { RenderStepped = signal(), IsStudio = function()
		return false
	end },
	UserInputService = UserInputService,
	Workspace = { CurrentCamera = {} },
	GuiService = GuiService,
	ContextActionService = ContextActionService,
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
local PadController = module("GamepadController", Controllers, "client/Controllers/GamepadController.luau")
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

-- 8. Sources : branchements réels
check(has("client/Controllers/UI/Motion.luau", "function Motion.HasCloser(gui: ScreenGui): boolean\n\treturn closers[gui] ~= nil"), "UI/Motion.HasCloser lit les fermetures de SetCloser")
check(has("client/Controllers/RewardsController.luau", "Gamepad.Clickable(element :: GuiObject, handler)"), "RewardsController : onglets cadres passés à Gamepad.Clickable")
check(has("client/Controllers/LockpickController.luau", "Skin.PadText else nil"), "LockpickController : version grise « PRESS X » à la manette")
check(has("client/Controllers/LockpickController.luau", "Enum.KeyCode.E, Enum.KeyCode.ButtonX"), "crochetage : ButtonX lié (le texte dit le bon bouton)")

print(`banc manette1812 : {checks} vérification(s), {fails} échec(s)`)
