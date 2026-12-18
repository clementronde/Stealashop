--!strict
-- LockpickSkin (client ; L-745 / L-749, Features.LockpickSkin / LockpickSkinDev ; valeurs : Config/Lockpick.Skin) :
-- habillage du crochetage de Clément. Module d'aide (sous-dossier UI : le Loader ne le démarre pas), appelé par
-- LockpickController (roue UI_Lockpick) et Reveal/Unbox (pop BB_UnboxLuckGain au-dessus du compteur « ×N LUCK »).
--
--   SetText(label, text)      écrit le texte et le recopie dans l'ombre sœur « <Nom>Shadow » ; rend l'opacité d'avant
--                             un fondu.
--   SetVisible(label, on)     la même chose pour Visible.
--   ResultTone(label, good)   allume GradientGood (réussite) ou GradientBad (raté) ; faux si le label n'a ni l'un ni
--                             l'autre (l'appelant garde alors TextColor3, comme avant).
--   Press(button)             PressButton.Label et LabelShadow : « PRESS E », ou « TAP! » au tactile (PreferredInput).
--   Tint(dial, tone)          Color des UIGradient de Dial.Track et Dial.Zone.Fill : "Fail" rouge, "Streak" doré, nil
--                             les couleurs de Clément.
--   PopIn(label), FadeOut(labels) -> durée, Shake(), PickGain(...) : animations, secousse et pop de la chance.
-- Tout élément absent est facultatif : rien n'est fait, jamais d'erreur. Aucun script posé dans l'UI ; seuls Text,
-- Visible, TextTransparency, UIStroke.Transparency, UIGradient.Enabled / Color et un UIScale « LockpickPop » ajouté à la
-- copie du joueur sont touchés. Purement visuel.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = Shared:WaitForChild("Config")

-- Module facultatif (faux arbres des bancs) : nil s'il manque ou ne se charge pas.
local function optional(parent: Instance?, name: string): any
	local module = if parent then parent:FindFirstChild(name) else nil
	if module == nil or not module:IsA("ModuleScript") then
		return nil
	end
	local ok, result = pcall(require, module :: any)
	return if ok and type(result) == "table" then result else nil
end

local LockpickConfig: any = optional(Config, "Lockpick")
local Rule: any = optional(Shared, "Lockpick")
local LiveFeatures: any = optional(Shared, "LiveFeatures")
local Settings: any = optional(Config, "Settings")
-- Chantier de fidélité (16/12, F-026 ; Features.CameraShakeOwner / …Dev) : un seul calque de secousse (UI/CameraShake).
-- Absent, en erreur ou coupé : la secousse d'avant, telle quelle.
local CameraShake: any = optional(script.Parent, "CameraShake")
local contract = Shared:FindFirstChild("Contract")
local Find: any = optional(contract, "Find")
local UI: any = optional(contract, "UI")
-- Cantin 18/12 (Features.GamepadSupport) : « PRESS X » à la manette (Shared/Gamepad) ; absent : comme avant.
local GamepadShared: any = optional(Shared, "Gamepad")

local SKIN: any = if LockpickConfig then LockpickConfig.Skin else nil
local FEATURE = "LockpickSkin"
local SCALE_NAME = "LockpickPop" -- UIScale ajouté au texte (et à son ombre) dans la copie du joueur
local SHAKE_STEP = "LockpickSkinShake"
local BOARD_NAME = "BB_UnboxLuckGain"
local UP = Vector3.new(0, 1, 0)

local LockpickSkin = {}

-- Courbes (pures, lues par le banc) ----------------------------------------------------------------------------------

local Curves = {}
LockpickSkin.Curves = Curves

local function clamp01(x: number): number
	return math.clamp(x, 0, 1)
end

function Curves.ease(name: string?, u: number): number
	u = clamp01(u)
	if name == "CubicOut" then
		return 1 - (1 - u) ^ 3
	elseif name == "SineInOut" then
		return -(math.cos(math.pi * u) - 1) / 2
	elseif name == "BackOut" then
		local c1 = 1.70158
		local c3 = c1 + 1
		return 1 + c3 * (u - 1) ^ 3 + c1 * (u - 1) ^ 2
	end
	return u
end

-- Entrée : ×EntryFrom tenu EntryHold s, puis Cubic Out jusqu'à ×1 en EntryTime s.
function Curves.entry(t: number, s: any): number
	if t < s.EntryHold then
		return s.EntryFrom
	end
	local u = (t - s.EntryHold) / math.max(s.EntryTime, 1e-6)
	return s.EntryFrom + (1 - s.EntryFrom) * Curves.ease("CubicOut", u)
end

-- Ressort : les clés { temps, échelle } de s.Spring, reliées par s.SpringEase ; ×1 hors des clés.
function Curves.spring(t: number, s: any): number
	local keys: { { number } } = s.Spring
	if #keys == 0 or t < keys[1][1] then
		return 1
	end
	for i = 1, #keys - 1 do
		local a, b = keys[i], keys[i + 1]
		if t <= b[1] then
			local u = (t - a[1]) / math.max(b[1] - a[1], 1e-6)
			return a[2] + (b[2] - a[2]) * Curves.ease(s.SpringEase, u)
		end
	end
	return keys[#keys][2]
end

-- Amount et Gain : l'entrée pendant le compte (CountTime s), puis le ressort.
function Curves.count(t: number, s: any): number
	if t < s.CountTime then
		return Curves.entry(t, s)
	end
	return Curves.spring(t - s.CountTime, s)
end

-- Valeur affichée pendant le compte, de `from` à `to`.
function Curves.countValue(t: number, from: number, to: number, s: any): number
	return from + (to - from) * Curves.ease(s.CountEase, t / math.max(s.CountTime, 1e-6))
end

-- SuperLuck.Label : Back Out de ×SuperFrom à ×1 en SuperTime s.
function Curves.back(t: number, s: any): number
	return s.SuperFrom + (1 - s.SuperFrom) * Curves.ease("BackOut", t / math.max(s.SuperTime, 1e-6))
end

-- Fondu : transparence de `base` à 1 en FadeTime s.
function Curves.fade(t: number, base: number, s: any): number
	return base + (1 - base) * clamp01(t / math.max(s.FadeTime, 1e-6))
end

-- « 1.5 », « 3 », « 4.5 » : deux décimales au plus, sans zéro inutile (comme Shared/Lockpick).
function Curves.plain(value: number): string
	local text = string.format("%.2f", value)
	text = string.gsub(text, "0+$", "")
	text = string.gsub(text, "%.$", "")
	return text
end

-- Règle de Clément (L-745) : jamais de maximum affiché ; retire chaque « MAX! » (Texts.Max) du texte du serveur.
function Curves.stripMax(text: string, suffix: string?): string
	if suffix == nil or suffix == "" then
		return text
	end
	local out = text
	while true do
		local a, b = string.find(out, suffix, 1, true)
		if a == nil or b == nil then
			return out
		end
		out = string.sub(out, 1, a - 1) .. string.sub(out, b + 1)
	end
end

-- Texte du bouton : `preferred` = nom de l'Enum.PreferredInput (nil : tactile sans clavier = Touch).
function Curves.pressText(preferred: string?, touch: boolean, keyboard: boolean, s: any): string
	local name = preferred or (if touch and not keyboard then "Touch" else "KeyboardAndMouse")
	return if name == "Touch" then s.PressTouch else s.PressKeys
end

-- Couleur du cercle : "Fail" au raté, "Streak" à partir de StreakFrom réussites (série finie comprise), sinon nil.
function Curves.tone(kind: string, hits: number, s: any): string?
	if kind == "Fail" then
		return "Fail"
	end
	return if hits >= s.StreakFrom then "Streak" else nil
end

-- Pop de la chance après `hits` tests réussis : le compte de Amount (de, à, format) ; mode "Add" : le gain de ce test
-- (« +1.5 LUCK ») ; mode "Multiply" : le bonus d'avant puis celui d'après (« ×3 LUCK »).
function Curves.gainRange(hits: number, open: any, bonus: (number, any) -> number): (number, number, string)
	local now, before = bonus(hits, open), bonus(hits - 1, open)
	if open.CombineMode == "Multiply" then
		return before, now, open.Texts.HitMultiply
	end
	return 0, now - before, open.Texts.HitAdd
end

-- Interrupteur ----------------------------------------------------------------------------------------------------

function LockpickSkin.On(): boolean
	if SKIN == nil or LiveFeatures == nil then
		return false
	end
	local ok, value = pcall(LiveFeatures.On, FEATURE)
	return ok and value == true
end

-- Textes ----------------------------------------------------------------------------------------------------------

local function textOf(instance: Instance?): TextLabel?
	return if instance and instance:IsA("TextLabel") then instance else nil
end

local function shadowOf(label: Instance): TextLabel?
	local parent = label.Parent
	return if parent then textOf(parent:FindFirstChild(label.Name .. "Shadow")) else nil
end

-- Opacités d'origine (texte et contours), gardées au premier contact : un fondu est rendu à la prochaine écriture.
local bases: { [Instance]: { text: number, strokes: { [UIStroke]: number } } } = setmetatable({}, { __mode = "k" }) :: any

local function baseOf(label: TextLabel): { text: number, strokes: { [UIStroke]: number } }
	local base = bases[label]
	if base == nil then
		local strokes: { [UIStroke]: number } = {}
		for _, child in label:GetChildren() do
			if child:IsA("UIStroke") then
				strokes[child] = child.Transparency
			end
		end
		base = { text = label.TextTransparency, strokes = strokes }
		bases[label] = base
	end
	return base :: any
end

local function setAlpha(label: TextLabel, fade: number?)
	local base = baseOf(label)
	label.TextTransparency = if fade then Curves.fade(fade, base.text, SKIN) else base.text
	for stroke, value in base.strokes do
		if stroke.Parent == label then
			stroke.Transparency = if fade then Curves.fade(fade, value, SKIN) else value
		end
	end
end

local function pair(label: TextLabel): { TextLabel }
	local list = { label }
	local shadow = shadowOf(label)
	if shadow then
		table.insert(list, shadow)
	end
	return list
end

function LockpickSkin.SetText(label: TextLabel?, text: string)
	if label == nil then
		return
	end
	pcall(function()
		for _, l in pair(label) do
			l.Text = text
			setAlpha(l, nil)
		end
	end)
end

function LockpickSkin.SetVisible(label: GuiObject?, on: boolean)
	if label == nil then
		return
	end
	pcall(function()
		label.Visible = on
		local parent = label.Parent
		local shadow = if parent then parent:FindFirstChild(label.Name .. "Shadow") else nil
		if shadow and shadow:IsA("GuiObject") then
			shadow.Visible = on
		end
	end)
end

function LockpickSkin.ResultTone(label: TextLabel?, good: boolean): boolean
	if label == nil then
		return false
	end
	local goodGradient = label:FindFirstChild("GradientGood")
	local badGradient = label:FindFirstChild("GradientBad")
	local found = false
	if goodGradient and goodGradient:IsA("UIGradient") then
		goodGradient.Enabled = good
		found = true
	end
	if badGradient and badGradient:IsA("UIGradient") then
		badGradient.Enabled = not good
		found = true
	end
	return found
end

local function preferredInput(): string?
	local ok, name = pcall(function(): any
		local value = (UserInputService :: any).PreferredInput
		return if value ~= nil then value.Name else nil
	end)
	return if ok and type(name) == "string" then name else nil
end

-- Cantin 18/12 (Features.GamepadSupport) : à la manette, Config/Gamepad.Texts.LockpickPress avec le bouton du crochetage
-- (ButtonX, nom lu sur la manette branchée) ; nil sinon (coupé, clavier, tactile, module absent).
function LockpickSkin.PadText(): string?
	if GamepadShared == nil then
		return nil
	end
	local ok, text = pcall(function(): string?
		if not GamepadShared.SupportOn() or not GamepadShared.IsActive() then
			return nil
		end
		local format = GamepadShared.Config().Texts.LockpickPress
		return if type(format) == "string" then string.format(format, string.upper(GamepadShared.KeyText(Enum.KeyCode.ButtonX))) else nil
	end)
	return if ok then text else nil
end

function LockpickSkin.Press(button: Instance?)
	if button == nil or SKIN == nil then
		return
	end
	local text = Curves.pressText(preferredInput(), UserInputService.TouchEnabled, UserInputService.KeyboardEnabled, SKIN)
	local pad = LockpickSkin.PadText()
	if pad then
		text = pad
	end
	for _, name in { "Label", "LabelShadow" } do
		local label = textOf(button:FindFirstChild(name))
		if label then
			label.Text = text
		end
	end
end

-- Cercle ----------------------------------------------------------------------------------------------------------

local tints: { [UIGradient]: ColorSequence? } = setmetatable({}, { __mode = "k" }) :: any
local TINTED: { { key: string, path: string } } = { { key = "Track", path = "Track" }, { key = "Fill", path = "Zone.Fill" } }

function LockpickSkin.Tint(dial: Instance?, tone: string?)
	if dial == nil or SKIN == nil or Find == nil then
		return
	end
	local colors = if tone then SKIN.Colors[tone] else nil
	for _, entry in TINTED do
		local part = Find.path(dial, entry.path)
		local gradient = if part then part:FindFirstChildOfClass("UIGradient") else nil
		if gradient then
			local original = tints[gradient]
			if original == nil then
				original = gradient.Color
				tints[gradient] = original
			end
			local pairColors = if colors then colors[entry.key] else nil
			gradient.Color = if pairColors
				then ColorSequence.new(Color3.fromHex(pairColors[1]), Color3.fromHex(pairColors[2]))
				else original :: ColorSequence
		end
	end
end

-- Animations ------------------------------------------------------------------------------------------------------

type Anim = (t: number) -> boolean -- une image ; vrai quand c'est fini
local anims: { [Instance]: { start: number, step: Anim } } = {}
local animConnection: RBXScriptConnection? = nil

local function scalesOf(label: TextLabel): { UIScale }
	local list: { UIScale } = {}
	for _, l in pair(label) do
		local scale = l:FindFirstChild(SCALE_NAME)
		if scale == nil or not scale:IsA("UIScale") then
			local made = Instance.new("UIScale")
			made.Name = SCALE_NAME
			made.Parent = l
			scale = made
		end
		table.insert(list, scale :: UIScale)
	end
	return list
end

local function setScale(label: TextLabel, value: number)
	for _, scale in scalesOf(label) do
		scale.Scale = value
	end
end

local function tick()
	local now = os.clock()
	-- Copie d'abord : une animation peut en lancer d'autres (fondu du pop) pendant le tour.
	local current: { { key: Instance, anim: { start: number, step: Anim } } } = {}
	for key, anim in anims do
		table.insert(current, { key = key, anim = anim })
	end
	for _, entry in current do
		local key, anim = entry.key, entry.anim
		if anims[key] ~= anim then
			continue -- remplacée pendant ce tour
		end
		local ok, done = pcall(anim.step, now - anim.start)
		if (not ok or done or key.Parent == nil) and anims[key] == anim then
			anims[key] = nil
		end
	end
	if next(anims) == nil and animConnection then
		animConnection:Disconnect()
		animConnection = nil
	end
end

local function play(key: Instance, step: Anim)
	anims[key] = { start = os.clock(), step = step }
	pcall(step, 0)
	if animConnection == nil then
		animConnection = RunService.RenderStepped:Connect(tick)
	end
end

-- Entrée d'un texte (×2,4 tenu une image, puis Cubic Out).
function LockpickSkin.PopIn(label: TextLabel?)
	if label == nil or SKIN == nil then
		return
	end
	local s = SKIN
	play(label, function(t: number): boolean
		setScale(label, Curves.entry(t, s))
		return t >= s.EntryHold + s.EntryTime
	end)
end

-- Amount : entrée et compte de `from` à `to` (format `fmt`, %s = la valeur), puis le ressort. `short` (L-912, gain à
-- l'échelle d'une zone) : écrit la valeur (« 1.5M ») ; nil : comme avant.
local function popCount(label: TextLabel, from: number, to: number, fmt: string, short: ((number) -> string)?)
	local s = SKIN
	local finalText = string.format(fmt, if short then short(to) else Curves.plain(to))
	play(label, function(t: number): boolean
		setScale(label, Curves.count(t, s))
		local value = Curves.countValue(t, from, to, s)
		local text = if t >= s.CountTime then finalText elseif short then string.format(fmt, short(value)) else string.format(fmt, string.format("%.1f", value))
		for _, l in pair(label) do
			l.Text = text
		end
		return t >= s.CountTime + s.Spring[#s.Spring][1]
	end)
end

-- SuperLuck.Label : Back Out de ×1,7 à ×1, sans l'entrée.
local function popBack(label: TextLabel)
	local s = SKIN
	play(label, function(t: number): boolean
		setScale(label, Curves.back(t, s))
		return t >= s.SuperTime
	end)
end

-- Fondu de sortie de ces textes (et de leurs ombres) ; rend sa durée.
function LockpickSkin.FadeOut(labels: { TextLabel? }): number
	if SKIN == nil then
		return 0
	end
	local s = SKIN
	for _, label in labels do
		if label then
			local list = pair(label)
			play(label, function(t: number): boolean
				for _, l in list do
					setAlpha(l, t)
				end
				return t >= s.FadeTime
			end)
		end
	end
	return s.FadeTime
end

-- Opacité et taille d'origine rendues à ces textes (fermeture de la roue : rien ne reste en fondu si l'interrupteur
-- est coupé entre deux séries).
function LockpickSkin.Restore(labels: { TextLabel? })
	for _, label in labels do
		if label and bases[label] ~= nil then
			anims[label] = nil
			for _, l in pair(label) do
				setAlpha(l, nil)
				local scale = l:FindFirstChild(SCALE_NAME)
				if scale and scale:IsA("UIScale") then
					scale.Scale = 1
				end
			end
		end
	end
end

-- Secousse de caméra (au raté) -------------------------------------------------------------------------------------

type Shake = { start: number, seed: number }
local shakes: { Shake } = {}
local shakeBound = false

local function shakeAllowed(): boolean
	local player = Players.LocalPlayer
	local ok, allowed = pcall(function(): boolean
		if (game:GetService("GuiService") :: any).ReducedMotionEnabled == true then
			return false
		end
		if Settings and (Settings.VfxReduced(player) or not Settings.Flag(player, "Shake")) then
			return false -- VISUAL EFFECTS ou CAMERA SHAKE sur OFF
		end
		return true
	end)
	return ok and allowed == true
end

local function applyShake()
	local camera = Workspace.CurrentCamera
	local spec = SKIN.Shake
	local now = os.clock()
	local offset, rx, ry = Vector3.zero, 0, 0
	for index = #shakes, 1, -1 do
		local shake = shakes[index]
		local t = (now - shake.start) / math.max(spec.Duration, 1e-6)
		if t >= 1 then
			table.remove(shakes, index)
			continue
		end
		local decay = (1 - t) * (1 - t)
		local wave = now * spec.Frequency
		local move = spec.Amplitude * decay * 2 -- math.noise reste à peu près dans ± 0,5
		local turn = math.rad(spec.Angle) * decay * 2
		offset += Vector3.new(math.noise(wave, shake.seed, 0.1), math.noise(shake.seed, wave, 0.2), 0) * move
		rx += math.noise(wave, shake.seed, 1.1) * turn
		ry += math.noise(wave, shake.seed, 2.3) * turn
	end
	if camera then
		camera.CFrame = camera.CFrame * CFrame.new(offset) * CFrame.Angles(rx, ry, 0)
	end
	if #shakes == 0 and shakeBound then
		shakeBound = false
		RunService:UnbindFromRenderStep(SHAKE_STEP)
	end
end

-- Une secousse courte (Config/Lockpick.Skin.Shake), après toutes les caméras de l'image (la cinématique comprise).
function LockpickSkin.Shake()
	if SKIN == nil or not shakeAllowed() then
		return
	end
	local spec = SKIN.Shake
	if
		CameraShake
		and CameraShake.Add("Lockpick", {
			Duration = spec.Duration,
			Amplitude = spec.Amplitude,
			Angle = math.rad(spec.Angle),
			Frequency = spec.Frequency,
			Roll = false,
			Depth = false,
			Cinematic = true, -- voulue par l'ouverture : joue aussi quand la cinématique a la caméra, comme avant
		})
	then
		return -- F-026 : calque unique
	end
	table.insert(shakes, { start = os.clock(), seed = math.random() * 1000 })
	if not shakeBound then
		shakeBound = true
		pcall(function()
			RunService:BindToRenderStep(SHAKE_STEP, Enum.RenderPriority.Last.Value, function()
				pcall(applyShake)
			end)
		end)
	end
end

-- Pop de la chance (BB_UnboxLuckGain) ------------------------------------------------------------------------------

local gains: { [Instance]: { board: BillboardGui, token: number } } = setmetatable({}, { __mode = "k" }) :: any

local function template(): BillboardGui?
	local current: Instance? = ReplicatedStorage
	for _, segment in (if UI then UI.BillboardFolder else { "Assets", "UI" }) :: { string } do
		current = if current then current:FindFirstChild(segment) else nil
	end
	local found = if current then current:FindFirstChild(BOARD_NAME) else nil
	return if found and found:IsA("BillboardGui") then found else nil
end

local function texts(root: Instance): { TextLabel }
	local list: { TextLabel } = {}
	for _, d in root:GetDescendants() do
		if d:IsA("TextLabel") and string.sub(d.Name, -6) ~= "Shadow" then
			table.insert(list, d)
		end
	end
	return list
end

-- Test réussi de la scène de crochetage (Reveal/Unbox.SetPickLuck) : `hits` tests réussis ; le pop se pose au-dessus
-- du compteur `odds` (BB_UnboxOdds, suivi tant qu'il est là), sur `adornee`, dans `folder`. Rend le billboard quand il
-- vient d'être créé (l'appelant le range dans ce qu'il détruit à la fin de la scène), sinon nil. Sans le billboard de
-- Clément, l'interrupteur coupé ou la règle illisible : rien. L-912 : `zone` (échelle d'affichage de la scène) : le gain
-- se montre à l'échelle de la zone, comme le serveur le compte (« +1.5M LUCK » en zone 4 ; Shared/Lockpick.OpenUnit).
function LockpickSkin.PickGain(odds: BillboardGui?, adornee: Instance, folder: Instance, hits: number, zone: number?): BillboardGui?
	if not LockpickSkin.On() or Rule == nil or Find == nil or hits <= 0 then
		return nil
	end
	local open: any = LockpickConfig.OnOpen
	local unit: number? = Rule.OpenUnit(zone, open) -- L-912 : nil sans échelle de zone
	local s = SKIN
	local entry = gains[adornee]
	local made: BillboardGui? = nil
	if entry == nil or entry.board.Parent == nil then
		local source = template()
		if source == nil then
			return nil
		end
		local board = source:Clone()
		board.Adornee = adornee :: any
		board.Parent = folder
		entry = { board = board, token = 0 }
		gains[adornee] = entry
		made = board
	end
	local current = entry :: { board: BillboardGui, token: number }
	local board = current.board
	current.token += 1
	local token = current.token
	board.Enabled = true

	local function place()
		if odds and odds.Parent then
			board.StudsOffsetWorldSpace = odds.StudsOffsetWorldSpace + UP * s.GainAbove
		end
	end
	place()

	local amount = textOf(Find.path(board, "Amount"))
	if amount then
		local bonus = if unit
			then function(n: number, c: any): number
				return Rule.OpenBonus(n, c) * (unit :: number)
			end
			else Rule.OpenBonus
		local short: ((number) -> string)? = if unit then Rule.Short else nil
		local from, to, fmt = Curves.gainRange(hits, open, bonus)
		LockpickSkin.SetText(amount, string.format(fmt, if short then short(from) else Curves.plain(from)))
		LockpickSkin.SetVisible(amount, true)
		popCount(amount, from, to, fmt, short)
	end
	local streak = textOf(Find.path(board, "Streak"))
	if streak then
		local on = hits >= s.StreakFrom
		LockpickSkin.SetVisible(streak, on)
		if on then
			LockpickSkin.SetText(streak, string.format(s.StreakText, hits))
			LockpickSkin.PopIn(streak)
		end
	end
	local super = Find.path(board, "SuperLuck")
	if super and super:IsA("GuiObject") then
		local full = hits >= Rule.OpenSteps(open)
		super.Visible = full
		if full then
			local label = textOf(Find.path(super, "Label"))
			if label then
				LockpickSkin.SetText(label, s.SuperText)
				popBack(label)
			end
			local total = textOf(Find.path(super, "Total"))
			if total then
				LockpickSkin.SetText(total, Curves.stripMax(Rule.OpenText(hits, open, zone), open.Texts.Max))
				LockpickSkin.PopIn(total)
			end
		end
	end

	-- Suit le compteur, puis le fondu de sortie après GainHold s.
	play(board, function(t: number): boolean
		if current.token ~= token then
			return true
		end
		place()
		if t >= s.GainHold then
			LockpickSkin.FadeOut(texts(board) :: any)
			task.delay(s.FadeTime, function()
				if current.token == token and board.Parent then
					board.Enabled = false
				end
			end)
			return true
		end
		return false
	end)
	return made
end

return LockpickSkin
