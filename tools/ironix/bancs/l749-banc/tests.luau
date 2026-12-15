-- Banc l749 (11/12, L-745 / L-749 : crochetage habillé par Clément ; Features.LockpickSkin / LockpickSkinDev). Vrais
-- Config/DeepFreeze, Lockpick, Features, LiveFeatures, Shared/Lockpick, Contract/Find et Controllers/UI/LockpickSkin sur un
-- faux arbre Roblox (instances, horloge, RenderStepped, task.delay) : courbes de la fiche (entrée ×2,4, compte, ressort,
-- Back Out, fondu), « MAX! » retiré, « PRESS E » / « TAP! », ombres, dégradés du résultat, cercle recoloré, secousse, pop
-- BB_UnboxLuckGain ; textes de LockpickController et de Reveal/Unbox (branchement derrière l'interrupteur).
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

local function near(a: any, b: number, eps: number?): boolean
	return type(a) == "number" and math.abs(a - b) <= (eps or 1e-6)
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

local VM = {}
local function v3(x: number, y: number, z: number): any
	return setmetatable({ X = x, Y = y, Z = z }, VM)
end
VM.__add = function(a, b)
	return v3(a.X + b.X, a.Y + b.Y, a.Z + b.Z)
end
VM.__mul = function(a, b)
	if type(a) == "number" then
		return v3(a * b.X, a * b.Y, a * b.Z)
	end
	return v3(a.X * b, a.Y * b, a.Z * b)
end
local Vector3 = { new = v3, zero = v3(0, 0, 0) }
local CM = {}
local cframeMuls = 0
local function cf(tag: any): any
	return setmetatable({ tag = tag }, CM)
end
CM.__mul = function(a, _b)
	cframeMuls += 1
	return cf(a.tag)
end
local CFrame = { new = cf, Angles = function(): any
	return cf("angles")
end }
local function hex(h: string): any
	return { hex = string.upper(h) }
end
local Color3 = { fromHex = hex }
local ColorSequence = { new = function(a: any, b: any): any
	return { a = a, b = b }
end }
local Enum = { RenderPriority = { Last = { Value = 2000 } } }

local clock = 0
local fakeOs = { clock = function(): number
	return clock
end }
local delays: { { at: number, fn: () -> () } } = {}
local fakeTask = { delay = function(d: number, fn: () -> ())
	table.insert(delays, { at = clock + d, fn = fn })
end }

local KINDS: { [string]: { string } } = {
	TextLabel = { "GuiObject" },
	ImageLabel = { "GuiObject" },
	Frame = { "GuiObject" },
	TextButton = { "GuiButton", "GuiObject" },
}
local Inst = {}
local methods: { [string]: any } = {}
local function isInst(x: any): boolean
	return type(x) == "table" and getmetatable(x) == Inst
end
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
	local obj = setmetatable({ _p = { ClassName = class, Name = name or class }, _c = {} }, Inst)
	for k, val in props or {} do
		obj[k] = val
	end
	if parent then
		obj.Parent = parent
	end
	return obj
end
function methods.IsA(self: any, class: string): boolean
	if self.ClassName == class then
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
function methods.Clone(self: any): any
	local copy = new(self.ClassName, self.Name)
	for k, val in rawget(self, "_p") do
		if k ~= "Parent" then
			rawget(copy, "_p")[k] = val
		end
	end
	for _, c in rawget(self, "_c") do
		methods.Clone(c).Parent = copy
	end
	return copy
end
function methods.Destroy(self: any)
	self.Parent = nil
end
local Instance = { new = function(class: string): any
	return new(class)
end }

-- Services
local renderSteps: { (number) -> () } = {}
local bound: { [string]: { priority: number, fn: () -> () } } = {}
local RunService = {
	RenderStepped = { Connect = function(_self: any, fn: any): any
		table.insert(renderSteps, fn)
		return { Disconnect = function()
			local i = table.find(renderSteps, fn)
			if i then
				table.remove(renderSteps, i)
			end
		end }
	end },
	BindToRenderStep = function(_self: any, name: string, priority: number, fn: any)
		bound[name] = { priority = priority, fn = fn }
	end,
	UnbindFromRenderStep = function(_self: any, name: string)
		bound[name] = nil
	end,
}
local UserInputService: any = { TouchEnabled = false, KeyboardEnabled = true, PreferredInput = { Name = "KeyboardAndMouse" } }
local camera = { CFrame = cf("camera") }
local Workspace = { CurrentCamera = camera }
local attributes: { [string]: any } = {}
local player = { GetAttribute = function(_self: any, name: string): any
	return attributes[name]
end }
local ReplicatedStorage = new("Folder", "ReplicatedStorage")
local services: { [string]: any } = {
	Players = { LocalPlayer = player },
	ReplicatedStorage = ReplicatedStorage,
	RunService = RunService,
	UserInputService = UserInputService,
	Workspace = Workspace,
	GuiService = { ReducedMotionEnabled = false },
}
local game = { GetService = function(_self: any, name: string): any
	return assert(services[name], "service " .. name)
end }

local function advance(seconds: number)
	local stepTime = 1 / 60
	local target = clock + seconds
	while clock < target - 1e-9 do
		clock = math.min(clock + stepTime, target)
		for _, fn in table.clone(renderSteps) do
			fn(stepTime)
		end
		for _, b in bound do
			b.fn()
		end
		for i = #delays, 1, -1 do
			local d = delays[i]
			if d.at <= clock + 1e-9 then
				table.remove(delays, i)
				d.fn()
			end
		end
	end
end

-- Modules : vrais sources (SOURCES) ou valeurs toutes faites.
local cache: { [any]: any } = {}
local function fakeRequire(module: any): any
	if cache[module] ~= nil then
		return cache[module]
	end
	local props = rawget(module, "_p")
	local value = props._value
	if value == nil then
		local text = string.gsub(src(props._source), "\nexport type ", "\ntype ")
		local chunk = assert(loadstring("local script, require, game, Instance, ColorSequence, Color3, Vector3, CFrame, Enum, task, os = ...\n" .. text, props.Name)) :: any
		value = chunk(module, fakeRequire, game, Instance, ColorSequence, Color3, Vector3, CFrame, Enum, fakeTask, fakeOs)
	end
	cache[module] = value
	return value
end
local function module(name: string, parent: any, source: string?, value: any?): any
	return new("ModuleScript", name, parent, { _source = source, _value = value })
end

local liveOn: { [string]: boolean } = { LockpickSkin = true }
local Shared = new("Folder", "Shared", ReplicatedStorage)
local ConfigFolder = new("Folder", "Config", Shared)
module("DeepFreeze", ConfigFolder, "shared/Config/DeepFreeze.luau")
local LockpickCfgModule = module("Lockpick", ConfigFolder, "shared/Config/Lockpick.luau")
local FeaturesModule = module("Features", ConfigFolder, "shared/Config/Features.luau")
local LiveCfgModule = module("LiveFeatures", ConfigFolder, "shared/Config/LiveFeatures.luau")
module("Settings", ConfigFolder, nil, {
	VfxReduced = function(): boolean
		return false
	end,
	Flag = function(_p: any, key: string): boolean
		if key == "Shake" then
			local value = attributes.CamShake
			return if type(value) == "boolean" then value else true
		end
		return false
	end,
})
-- L-912 : échelle d'affichage de la zone (vraie Shared/ZoneLuckScale ; Config/ShelfOpen et ProductIds réduits à ce qu'elle
-- lit), pour exécuter le pop d'un gain à l'échelle d'une zone (« +1.5M LUCK » en zone 4).
module("ShelfOpen", ConfigFolder, nil, { ZoneDisplay = {
	LuckBounds = { { 1, 100 }, { 100, 10_000 }, { 10_000, 1_000_000 }, { 1_000_000, 100_000_000 }, { 100_000_000, 10_000_000_000 }, { 10_000_000_000, 1_000_000_000_000 } },
	OddsBounds = { { 2, 50 } },
	LuckRef = 40,
	OddsRef = 1e9,
	Ease = 2,
} })
module("ProductIds", ConfigFolder, nil, { IsDev = true })
module("ZoneLuckScale", Shared, "shared/ZoneLuckScale.luau")
local RuleModule = module("Lockpick", Shared, "shared/Lockpick.luau")
module("LiveFeatures", Shared, nil, { On = function(name: string): boolean
	return liveOn[name] == true
end })
local Contract = new("Folder", "Contract", Shared)
module("Find", Contract, "shared/Contract/Find.luau")
module("UI", Contract, nil, { BillboardFolder = { "Assets", "UI" } })
local SkinModule = module("LockpickSkin", new("Folder", "UI"), "client/Controllers/UI/LockpickSkin.luau")

local Cfg = fakeRequire(LockpickCfgModule)
local Features = fakeRequire(FeaturesModule)
local LiveCfg = fakeRequire(LiveCfgModule)
local Rule = fakeRequire(RuleModule)
local Skin = fakeRequire(SkinModule)
local S = Cfg.Skin
local C = Skin.Curves

------------------------------------------------------------------------------
-- 1. Interrupteur et réglages
------------------------------------------------------------------------------

check(Features.LockpickSkin == false and Features.LockpickSkinDev == true, "F1 LockpickSkin : PROD coupé, DEV allumé")
check(LiveCfg.Hot.LockpickSkin == true and LiveCfg.Hot.LockpickSkinDev == true, "F2 LiveFeatures.Hot : lu à chaque test")
check(S.EntryFrom == 2.4 and near(S.EntryHold, 1 / 60) and S.EntryTime == 0.2 and S.CountTime == 0.45 and S.SuperFrom == 1.7
	and S.SuperTime == 0.33 and S.FadeTime == 0.2, "F3 valeurs de la fiche L-745 (entrée, compte, Back Out, fondu)")
check(#S.Spring == 4 and S.Spring[1][2] == 1.25 and S.Spring[2][1] == 0.23 and S.Spring[3][2] == 1.1 and S.Spring[4][1] == 0.83,
	"F4 ressort 1,25 ; 1 à 0,23 s ; 1,10 à 0,54 s ; 1 à 0,83 s")
check(S.PressKeys == "PRESS E" and S.PressTouch == "TAP!", "F5 textes du bouton")

------------------------------------------------------------------------------
-- 2. Courbes
------------------------------------------------------------------------------

check(C.entry(0, S) == 2.4 and C.entry(S.EntryHold - 1e-4, S) == 2.4, "C1 entrée : ×2,4 tenu une image")
check(near(C.entry(S.EntryHold + 0.1, S), 2.4 - 1.4 * (1 - 0.5 ^ 3)) and near(C.entry(S.EntryHold + 0.2, S), 1) and near(C.entry(5, S), 1),
	"C2 entrée : Cubic Out jusqu'à ×1 en 0,2 s")
check(near(C.count(0.3, S), 1) and near(C.count(0.45, S), 1.25) and near(C.count(0.45 + 0.23, S), 1) and near(C.count(0.45 + 0.54, S), 1.1)
	and near(C.count(0.45 + 0.83, S), 1) and near(C.count(9, S), 1), "C3 compte : entrée pendant 0,45 s, puis le ressort aux clés de la fiche")
check(C.count(0.45 + 0.385, S) > 1 and C.count(0.45 + 0.385, S) < 1.1, "C4 ressort : entre deux clés, une valeur entre elles")
local lowest = 2
for i = 0, 33 do
	lowest = math.min(lowest, C.back(i / 100, S))
end
check(near(C.back(0, S), 1.7) and near(C.back(0.33, S), 1) and lowest < 1, `C5 Back Out ×1,7 → ×1 en 0,33 s, avec le petit dépassement (mini {lowest})`)
check(near(C.fade(0, 0, S), 0) and near(C.fade(0.1, 0.5, S), 0.75) and near(C.fade(0.2, 0, S), 1) and near(C.fade(3, 0, S), 1), "C6 fondu de 0,2 s")
check(near(C.countValue(0, 0, 1.5, S), 0) and near(C.countValue(0.45, 0, 1.5, S), 1.5) and near(C.countValue(0.225, 0, 1.5, S), 0.75), "C7 compte linéaire (V0)")

------------------------------------------------------------------------------
-- 3. Textes, bouton, couleurs (pur)
------------------------------------------------------------------------------

local maxText = Cfg.OnOpen.Texts.Max
local full = Rule.OpenSteps()
check(string.find(Rule.OpenText(full), maxText, 1, true) ~= nil and C.stripMax(Rule.OpenText(full), maxText) == "+6 LUCK",
	"T1 « MAX! » retiré du texte de la dernière réussite (+6 LUCK)")
check(C.stripMax("Missed! +6 LUCK MAX! kept.", maxText) == "Missed! +6 LUCK kept." and C.stripMax("+3 LUCK", maxText) == "+3 LUCK",
	"T2 « MAX! » retiré au milieu d'un raté ; texte sans maximum inchangé")
check(C.pressText("Touch", true, false, S) == "TAP!" and C.pressText("KeyboardAndMouse", false, true, S) == "PRESS E"
	and C.pressText("Gamepad", false, true, S) == "PRESS E", "T3 PreferredInput : Touch → TAP!, clavier et manette → PRESS E")
check(C.pressText(nil, true, false, S) == "TAP!" and C.pressText(nil, true, true, S) == "PRESS E", "T4 sans PreferredInput : tactile sans clavier → TAP!")
check(C.tone("Fail", 3, S) == "Fail" and C.tone("Step", 0, S) == nil and C.tone("Step", 1, S) == nil and C.tone("Step", 2, S) == "Streak"
	and C.tone("Picked", math.huge, S) == "Streak", "T5 cercle : rouge au raté, doré à partir de 2 réussites et à la série finie")
local a, b, f = C.gainRange(1, Cfg.OnOpen, Rule.OpenBonus)
local a4, b4 = C.gainRange(4, Cfg.OnOpen, Rule.OpenBonus)
check(a == 0 and near(b, 1.5) and f == "+%s LUCK" and a4 == 0 and near(b4, 1.5), "T6 pop « Add » : le gain de ce test (+1.5 LUCK), même au 4e")
local multiply = table.clone(Cfg.OnOpen)
multiply.CombineMode = "Multiply"
local ma, mb, mf = C.gainRange(2, multiply, Rule.OpenBonus)
check(near(ma, 1.5) and near(mb, 3) and mf == "×%s LUCK", "T7 pop « Multiply » : du bonus d'avant à celui d'après")

------------------------------------------------------------------------------
-- 4. Écran de Clément (faux UI_Lockpick, structure de tools/clement/ui_lockpick_build.luau)
------------------------------------------------------------------------------

local function textPair(parent: any, name: string): any
	new("TextLabel", name .. "Shadow", parent, { Text = "", Visible = true, TextTransparency = 0 })
	local main = new("TextLabel", name, parent, { Text = "", Visible = true, TextTransparency = 0 })
	new("UIStroke", "UIStroke", main, { Transparency = 0 })
	return main
end
local screen = new("ScreenGui", "UI_Lockpick")
local dial = new("Frame", "Dial", screen)
local track = new("ImageLabel", "Track", dial)
local trackGradient = new("UIGradient", "UIGradient", track, { Color = { a = hex("2B3FA6"), b = hex("121C5E") } })
local zone = new("Frame", "Zone", dial)
local fill = new("ImageLabel", "Fill", zone)
local fillGradient = new("UIGradient", "UIGradient", fill, { Color = { a = hex("9AFF09"), b = hex("48FF14") } })
local step = textPair(screen, "StepLabel")
local result = textPair(screen, "ResultLabel")
local good = new("UIGradient", "GradientGood", result, { Enabled = true })
local bad = new("UIGradient", "GradientBad", result, { Enabled = false })
local button = new("TextButton", "PressButton", screen)
local buttonLabel = new("TextLabel", "Label", button, { Text = "PRESS E" })
local buttonShadow = new("TextLabel", "LabelShadow", button, { Text = "PRESS E" })

Skin.SetText(step, "2/4")
check(step.Text == "2/4" and screen.StepLabelShadow.Text == "2/4", "U1 ombre : StepLabelShadow reçoit le même texte")
Skin.SetVisible(result, false)
check(result.Visible == false and screen.ResultLabelShadow.Visible == false, "U2 ombre : Visible recopié")
Skin.SetVisible(result, true)
check(Skin.ResultTone(result, false) == true and good.Enabled == false and bad.Enabled == true, "U3 raté : GradientBad allumé, GradientGood éteint")
check(Skin.ResultTone(result, true) == true and good.Enabled == true and bad.Enabled == false, "U4 réussite : GradientGood allumé")
check(Skin.ResultTone(step, true) == false, "U5 texte sans dégradés : faux (l'appelant garde TextColor3)")
UserInputService.PreferredInput = { Name = "Touch" }
Skin.Press(button)
check(buttonLabel.Text == "TAP!" and buttonShadow.Text == "TAP!", "U6 tactile : Label et LabelShadow disent TAP!")
UserInputService.PreferredInput = { Name = "KeyboardAndMouse" }
Skin.Press(button)
check(buttonLabel.Text == "PRESS E" and buttonShadow.Text == "PRESS E", "U7 PC : PRESS E")
Skin.Press(new("TextButton", "Bare"))
check(true, "U8 bouton sans Label : rien, sans erreur")

Skin.Tint(dial, "Fail")
check(trackGradient.Color.a.hex == "A62B2B" and fillGradient.Color.b.hex == "F2262E", "U9 raté : Track et Zone.Fill en rouge")
Skin.Tint(dial, "Streak")
check(trackGradient.Color.a.hex == "A6802B" and fillGradient.Color.a.hex == "FFE45C", "U10 série : Track et Zone.Fill dorés")
Skin.Tint(dial, nil)
check(trackGradient.Color.a.hex == "2B3FA6" and fillGradient.Color.a.hex == "9AFF09" and fillGradient.Color.b.hex == "48FF14",
	"U11 sans ton : les couleurs de Clément remises")
Skin.Tint(new("Frame", "Dial"), "Fail")
Skin.Tint(nil, "Fail")
check(true, "U12 cercle sans Track ni Zone.Fill : rien, sans erreur")

Skin.SetText(result, "+1.5 LUCK")
Skin.PopIn(result)
local scale = result:FindFirstChild("LockpickPop")
local shadowScale = screen.ResultLabelShadow:FindFirstChild("LockpickPop")
check(scale and shadowScale and near(scale.Scale, 2.4) and near(shadowScale.Scale, 2.4), "U13 entrée : UIScale ×2,4 sur le texte et son ombre")
advance(0.3)
check(near(scale.Scale, 1) and near(shadowScale.Scale, 1), "U14 entrée finie : ×1")
local fade = Skin.FadeOut({ result, step })
advance(0.1)
local mid = result.TextTransparency
advance(0.15)
check(fade == 0.2 and mid > 0.2 and mid < 0.8 and result.TextTransparency == 1 and screen.ResultLabelShadow.TextTransparency == 1
	and result.UIStroke.Transparency == 1 and step.TextTransparency == 1, "U15 sortie : fondu de 0,2 s (texte, ombre, contour)")
Skin.SetText(result, "Missed!")
check(result.TextTransparency == 0 and screen.ResultLabelShadow.TextTransparency == 0 and result.UIStroke.Transparency == 0,
	"U16 texte suivant : l'opacité d'origine rendue")
Skin.FadeOut({ step })
advance(0.3)
Skin.Restore({ step, nil :: any })
check(step.TextTransparency == 0 and step.UIStroke.Transparency == 0, "U17 fermeture : opacité rendue (Restore)")

-- Secousse
local before = cframeMuls
Skin.Shake()
check(bound.LockpickSkinShake ~= nil and bound.LockpickSkinShake.priority == 2000, "S1 secousse : après toutes les caméras (RenderPriority.Last)")
advance(0.1)
check(cframeMuls > before, "S2 la caméra bouge pendant la secousse")
advance(0.3)
check(bound.LockpickSkinShake == nil, "S3 secousse finie : plus rien lié (0,25 s)")
attributes.CamShake = false
Skin.Shake()
check(bound.LockpickSkinShake == nil, "S4 CAMERA SHAKE sur OFF : pas de secousse")
attributes.CamShake = nil

------------------------------------------------------------------------------
-- 5. Pop de la chance BB_UnboxLuckGain
------------------------------------------------------------------------------

local folder = new("Folder", "_RevealFX")
local adornee = new("Part", "Anchor")
local odds = new("BillboardGui", "UnboxOdds", folder, { StudsOffsetWorldSpace = v3(0, 2.3, 0) })
check(Skin.PickGain(odds, adornee, folder, 1) == nil, "P1 sans le billboard de Clément : rien, sans erreur")
local assets = new("Folder", "Assets", ReplicatedStorage)
local uiFolder = new("Folder", "UI", assets)
local bb = new("BillboardGui", "BB_UnboxLuckGain", uiFolder, { Enabled = true, StudsOffsetWorldSpace = v3(0, 5, 0) })
textPair(bb, "Amount")
local streakT = textPair(bb, "Streak")
streakT.Visible = false
bb.StreakShadow.Visible = false
local super = new("Frame", "SuperLuck", bb, { Visible = false })
textPair(super, "Label")
textPair(super, "Total")
local gainT = textPair(super, "Gain")
gainT.Visible = false
super.GainShadow.Visible = false

liveOn.LockpickSkin = false
check(Skin.PickGain(odds, adornee, folder, 1) == nil and #folder:GetChildren() == 1, "P2 interrupteur coupé : aucun pop")
liveOn.LockpickSkin = true
local made = Skin.PickGain(odds, adornee, folder, 1)
check(made ~= nil and made.Parent == folder and made.Adornee == adornee and near(made.StudsOffsetWorldSpace.Y, 2.3 + S.GainAbove),
	"P3 1re réussite : pop cloné dans le dossier de la scène, au-dessus du compteur")
advance(0.2)
local counting = made.Amount.Text
advance(0.3)
check(counting ~= "+1.5 LUCK" and string.sub(counting, 1, 1) == "+" and made.Amount.Text == "+1.5 LUCK" and made.AmountShadow.Text == "+1.5 LUCK",
	`P4 Amount compte ({counting}) puis « +1.5 LUCK », ombre comprise`)
check(made.Streak.Visible == false and made.SuperLuck.Visible == false, "P5 1re réussite : ni série ni SUPER LUCK!")
odds.StudsOffsetWorldSpace = v3(0, 3, 0)
advance(0.05)
check(near(made.StudsOffsetWorldSpace.Y, 3 + S.GainAbove), "P6 le pop suit le compteur")
check(Skin.PickGain(odds, adornee, folder, 2) == nil and #folder:GetChildren() == 2, "P7 réussite suivante : le même pop, pas de 2e billboard")
check(made.Streak.Visible == true and made.StreakShadow.Visible == true and made.Streak.Text == "x2 STREAK" and made.StreakShadow.Text == "x2 STREAK",
	"P8 2e réussite : « x2 STREAK » et son ombre")
Skin.PickGain(odds, adornee, folder, full)
advance(0.5)
local all = ""
for _, d in made:GetDescendants() do
	if d.ClassName == "TextLabel" then
		all ..= d.Text .. "|"
	end
end
check(made.SuperLuck.Visible == true and made.SuperLuck.Label.Text == "SUPER LUCK!" and made.SuperLuck.LabelShadow.Text == "SUPER LUCK!"
	and made.SuperLuck.Total.Text == "+6 LUCK" and made.SuperLuck.Gain.Visible == false, "P9 série finie : SUPER LUCK!, total +6 LUCK, Gain caché")
check(string.find(all, "MAX", 1, true) == nil and string.find(all, "/", 1, true) == nil, `P10 aucun maximum affiché ({all})`)
check(made.Enabled == true, "P11 pop encore là avant GainHold")
advance(S.GainHold + S.FadeTime + 0.1)
check(made.Enabled == false and made.Amount.TextTransparency == 1 and made.SuperLuck.Label.TextTransparency == 1, "P12 après GainHold : fondu puis pop éteint")
Skin.PickGain(odds, adornee, folder, 1)
check(made.Enabled == true and made.Amount.TextTransparency == 0 and made.SuperLuck.Visible == false, "P13 nouvelle réussite : le pop revient, opaque")
made:Destroy()
local again = Skin.PickGain(odds, adornee, folder, 1)
check(again ~= nil and again ~= made, "P14 pop détruit avec la scène : un nouveau à la scène suivante")
-- L-912 (Cantin 15/12 : gain « artificiellement, juste visuel », à l'échelle de la zone) : le pop d'une scène de la zone 4.
again:Destroy()
local zoned = Skin.PickGain(odds, adornee, folder, 1, 4)
advance(0.2)
local zcount = zoned and zoned.Amount.Text or ""
advance(0.3)
check(zoned ~= nil and zoned.Amount.Text == "+1.5M LUCK" and zoned.AmountShadow.Text == "+1.5M LUCK" and zcount ~= "+1.5M LUCK" and string.find(zcount, "^%+[%d%.]+[KM]? LUCK$") ~= nil,
	`P15 zone 4 : Amount compte ({zcount}) puis « +1.5M LUCK », ombre comprise`)
Skin.PickGain(odds, adornee, folder, 3, 4)
advance(0.5)
check(zoned ~= nil and zoned.Amount.Text == "+1.5M LUCK", `P16 zone 4, 3e réussite : le gain de CE test, « +1.5M LUCK » (lu « {zoned and zoned.Amount.Text} »)`)
Skin.PickGain(odds, adornee, folder, full, 4)
advance(0.5)
check(zoned ~= nil and zoned.SuperLuck.Total.Text == "+6M LUCK", `P17 zone 4, série finie : total « +6M LUCK » (lu « {zoned and zoned.SuperLuck.Total.Text} »)`)
Skin.PickGain(odds, adornee, folder, 1, 2)
advance(0.5)
check(zoned ~= nil and zoned.Amount.Text == "+150 LUCK", `P18 zone 2 : « +150 LUCK » (lu « {zoned and zoned.Amount.Text} »)`)
Skin.PickGain(odds, adornee, folder, 1, nil)
advance(0.5)
check(zoned ~= nil and zoned.Amount.Text == "+1.5 LUCK", "P19 sans zone (échelle coupée) : « +1.5 LUCK », comme avant")

------------------------------------------------------------------------------
-- 6. Branchements (textes des sources)
------------------------------------------------------------------------------

local LC = "client/Controllers/LockpickController.luau"
check(has(LC, "message = Skin.Curves.stripMax(message, OPEN.Texts.Max)") and has(LC, "local skin = skinOn()"), "B1 roue : « MAX! » retiré, habillage lu à chaque test")
check(has(LC, "if color and not Skin.ResultTone(label, color ~= BAD_COLOR) then") and has(LC, "elseif label then\n\t\tlabel.Text = text\n\t\tif color then\n\t\t\tlabel.TextColor3 = color"),
	"B2 résultat : dégradés au lieu de TextColor3 ; interrupteur coupé : comme avant")
check(has(LC, "if kind ~= \"Picked\" then\n\t\t\tpcall(Skin.Shake)") and has(LC, "Skin.Curves.tone(kind, math.huge, Settings.Skin)"),
	"B3 raté : l'écran tremble et le cercle rougit ; série finie : doré")
check(has(LC, "Skin.SetText(current.stepLabel, `{step}/{steps}`)") and has(LC, "pcall(Skin.Press, button)") and has(LC, "pcall(Skin.FadeOut, { current.resultLabel, current.stepLabel })"),
	"B4 ombre de l'étape, texte du bouton, fondu avant la fermeture")
check(has(LC, "showResult(if message ~= \"\" then message elseif step > 1 then HIT_TEXT else \"\", GOOD_COLOR)")
	and has(LC, "task.delay(if onOpen then OPEN.ResultHold else Settings.ResultHold, function()"), "B5 lignes lues par le banc crochetage gardées")
-- L-912 : l'appel passe aussi la zone de la scène (gain affiché à l'échelle de la zone).
check(has("client/Controllers/Reveal/Unbox.luau", "pcall(LockpickSkin.PickGain, state.board, state.anchor, state.ctx.Folder, hits, if scale then scale.Zone else nil)"),
	"B6 Reveal/Unbox.SetPickLuck : pop à chaque test réussi (interrupteur lu dans PickGain), avec la zone de la scène")
check(has("shared/Contract/UI.luau", "Path = \"ResultLabel.GradientBad\"") and has("shared/Contract/UI.luau", "Path = \"SuperLuck.TotalShadow\"")
	and has("shared/Contract/UI.luau", "Path = \"Dial.Zone.Fill\""), "B7 Contract/UI : ombres, dégradés et cercle au contrat (facultatifs)")
check(not has("client/Controllers/UI/LockpickSkin.luau", "Instance.new(\"Script\")") and not has("client/Controllers/UI/LockpickSkin.luau", "Instance.new(\"LocalScript\")"),
	"B8 aucun script posé dans l'UI")

print(`banc l749 : {checks} vérification(s), {fails} échec(s)`)
