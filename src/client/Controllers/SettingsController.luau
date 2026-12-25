--!strict
-- SettingsController (L-095 point 2, client) : les réglages du joueur, écran UI_Settings de Clément
-- (docs/claude/notes/ui-settings.md), valeurs dans Config/Settings, sauvegarde par SettingsService.
--
-- Rôle :
--   - Réglages en vigueur : attributs du Player MusicVolume, SfxVolume, VfxEnabled et ClickSound, posés
--     par le serveur au chargement du profil (SettingsService), puis par ce contrôleur dès que le joueur
--     les change (aussitôt, sans attendre le serveur). Absents ou invalides : Settings.Default.
--       * MusicVolume : lu par MusicController (Config/Music.VolumeAttribute), qui suit en direct ;
--       * SfxVolume : Volume du SoundGroup Settings.SfxGroup créé ici dans SoundService. Tout Sound qui
--         arrive dans SoundService ou dans Workspace (sons d'UI de Motion et de MarkerSounds, sons des
--         marqueurs, de la casse, du camion, de l'alerte, des pas…) y est rangé à l'exécution, sauf la
--         musique (nom en MUS_) et un son déjà rangé dans un autre groupe par Clément. Les objets Sound
--         de Clément dans Studio ne changent pas : seules leurs copies du jeu sont rangées ;
--       * VfxEnabled : lu par Settings.VfxReduced. À OFF (vague 24) : ShatterController (casse allégée,
--         ni paillettes ni poussière, ni éclairs, ni tremblement de caméra), CosmeticController (auras
--         et leur lumière, trails, halos de rareté des colis et des objets exposés éteints),
--         UiFeelController (pas de ChaseFov), DamageNumberController (seulement ses propres chiffres) et
--         DisplayController (pas de gerbe d'argent) ;
--       * ClickSound : le son joué à chaque clic d'un bouton des écrans UI_* (Activated), objet Sound
--         Assets/Sounds/UI/Clicks/UI_Click_<Id> de Clément, joué en 2D par MarkerSounds (donc dans le
--         groupe SFX). Laissés de côté : le Template caché d'une liste (ses copies, elles, sont
--         branchées), et PrevButton / NextButton de ClickRow, qui jouent eux-mêmes le nouveau son.
--   - UI_HUD.SettingsButton (visible dans Studio depuis le 2026-11-14, L-159) : montré par le code si Features.Settings, caché par HudController sinon ; il ouvre
--     UI_Settings (un 2e appui le ferme), Root.Window.CloseButton le ferme. Ouverture et fermeture par
--     UI/Motion (groupe ScreenGroup « Menu », Motion.SetCloser), comme les autres menus.
--   - MusicRow et SoundRow : Slider.Track (clic sur la barre) et Slider.Knob (bouton rond qu'on glisse,
--     souris ou doigt, UserInputService) règlent le volume de 0 à 1 ; Track.Fill prend la largeur de la
--     valeur (seule la largeur en Scale change), Knob se place à la valeur (seul Position.X.Scale
--     change), ValueLabel « 80% ». Pendant le glisser, le bouton rond grossit (KnobGrab, T.47) par un
--     UIScale Settings.Motion.KnobGrab.ScaleName posé à 1 à la liaison (Motion.Button ne le met donc
--     pas à l'échelle au survol) ; aucun UIScale si Clément en a déjà posé un. a419 (Features.Gamepad) : à la
--     manette, Track ou Knob sélectionné, la croix gauche / droite règle le volume (Config/Gamepad.SliderStep) ;
--     NextSelectionLeft / Right de Track et de Knob posés sur eux-mêmes à la liaison (la sélection y reste).
--   - VfxRow.Toggle : bascule VfxEnabled. OnFill ou OffFill visible, ToggleLabel « ON » / « OFF »,
--     ToggleKnob glisse d'un bout à l'autre (ToggleSlide, T.48). Les deux places de ToggleKnob et de
--     ToggleLabel sont celles de Clément (relevées à la liaison, état montré par OnFill) et leur
--     symétrique (AnchorPoint.X et Position.X.Scale renversés).
--   - ClickRow : PrevButton et NextButton parcourent Settings.Clicks (en boucle), ChoiceLabel montre le
--     nom (« CLASSIC ») ; le nouveau son est joué tout de suite.
--   - Sauvegarde : Settings.SaveDelay s après le dernier changement, un seul SaveSettings(music, sfx,
--     vfx, click) part au serveur (un glisser ou plusieurs clics = un envoi).
--   - SettingsFix (Cantin 06/12, Features.SettingsFix / SettingsFixDev, lu à chaque clic) : les rangées de la maquette
--     du 22/11 (L-432), jamais branchées avant. PerfRow, OthersFxRow, ShakeRow, FovRow, FlashRow : Toggle comme
--     VfxRow (Config/Settings.Toggles, attributs PerfMode, OthersFx, CamShake, FovFx, FlashFx, lus par Settings.Flag
--     dans CosmeticController, ShatterController et UiFeelController ; PERFORMANCE MODE coupe ici ombres et flous
--     chez ce joueur). HudSizeRow : PrevButton / NextButton / ChoiceLabel, attribut HudSize, UIScale HudSizeScale
--     posé dans les blocs Settings.HudParts de UI_HUD. Sauvegardés avec les autres (arguments facultatifs de
--     SaveSettings). La liste (ScrollingFrame) ne défile pas pendant qu'on glisse un curseur. Coupé : rien de tout
--     cela (ces boutons ne font que le son de clic, comme avant).
--   - ULTRA PERFORMANCE (Cantin 25/12, Features.UltraPerf / …Dev) : rangée UltraPerfRow de Clément si elle est dans l'écran,
--     sinon une copie de PerfRow faite ici (ultraRow), juste après elle. PERFORMANCE MODE et elle s'éteignent l'une l'autre.
--     Ses effets : Settings.Flag, Settings.VfxReduced et UltraPerfController. Coupé : pas de rangée, rien d'envoyé.
--   - Défilement de la liste (L-432, Features.SettingsScrollTick / …Dev) : un tic doux par rangée qui passe
--     (Config/UiMotion.ScrollTick). Coupé : aucun son, comme avant.
-- Ce qui est touché dans l'écran de Clément, et rien d'autre : Enabled, les textes, Visible de OnFill /
-- OffFill et de SettingsButton, la largeur de Fill, Position de Knob, Position et AnchorPoint de
-- ToggleKnob et ToggleLabel, le UIScale KnobScale. Écran recréé (ResetOnSpawn) : rebranché, fermé.
--
-- API (client) :
--   SettingsController.Get() -> Values     réglages en vigueur (pour un banc ou la barre de commande)

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local SoundService = game:GetService("SoundService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = Shared:WaitForChild("Config")
local Features = require(Config:WaitForChild("Features"))
local Settings = require(Config:WaitForChild("Settings"))
local TICK = require(Config:WaitForChild("HudFixes1612")).SliderTick -- lot G du 16/12 (L-935 point 17)
local PROTO = require(Config:WaitForChild("UiMotion")).ProtoFidelity -- audit copie conforme 15/12 (Motion.ProtoFidelity)
local Find = require(Shared:WaitForChild("Contract"):WaitForChild("Find"))
local MarkerSounds = require(Shared:WaitForChild("Anim"):WaitForChild("MarkerSounds"))
local Motion = require(script.Parent:WaitForChild("UI"):WaitForChild("Motion"))
local SCROLL_TICK = require(Config:WaitForChild("UiMotion")).ScrollTick -- L-432 : tic de la liste qui défile
local GAMEPAD = require(Shared:WaitForChild("Gamepad")).Config() -- a419 : curseurs réglés à la croix à la manette

type Values = Settings.Values

-- Un curseur (MusicRow, SoundRow).
type Slider = {
	attribute: string,
	track: GuiObject?,
	fill: GuiObject?,
	fillSize: UDim2, -- taille de Fill posée par Clément : seule la largeur en Scale change
	knob: GuiObject?,
	knobPosition: UDim2, -- place du Knob posée par Clément : seul Position.X.Scale change
	knobScale: UIScale?,
	halo: GuiObject?, -- audit copie conforme 15/12 : Knob.Halo de Clément (caché), montré pendant le glisser
	label: Instance?,
}

-- Une place de ToggleKnob ou de ToggleLabel.
type Spot = { anchor: Vector2, position: UDim2 }
type Mover = { object: GuiObject, on: Spot, off: Spot }

-- Une bascule ON / OFF (VfxRow.Toggle, et celles de Settings.Toggles : mêmes enfants).
type Switch = {
	onFill: GuiObject?,
	offFill: GuiObject?,
	toggleLabel: Instance?,
	movers: { Mover },
	moverTweens: { Tween },
	shown: boolean?, -- état montré par la bascule (nil : pas encore peinte)
}

-- Écran branché.
type Screen = {
	gui: ScreenGui,
	sliders: { [string]: Slider }, -- [nom de la rangée]
	vfx: Switch,
	extras: { [string]: Switch }, -- SettingsFix : [Key de Settings.Toggles]
	choice: Instance?,
	hudChoice: Instance?, -- SettingsFix : HudSizeRow.ChoiceLabel
	scroll: ScrollingFrame?, -- SettingsFix : la liste des rangées (figée pendant qu'on glisse un curseur)
	connections: { RBXScriptConnection },
}

local SCREEN = "UI_Settings"
local HUD = "UI_HUD"
local HUD_BUTTON = "SettingsButton"
local SCREEN_PREFIX = "UI_" -- écrans de Clément (contrat 2.2) : leurs boutons font le son de clic
local TEMPLATE = "Template"
local ROWS: { [string]: string } = {
	MusicRow = Settings.MusicAttribute,
	SoundRow = Settings.SfxAttribute,
}
local PREV_BUTTON = "ClickRow.PrevButton"
local NEXT_BUTTON = "ClickRow.NextButton"
-- Textes, en anglais (L-036) : ceux de Clément (ToggleLabel « ON », ValueLabel « 80% »).
local ON_TEXT = "ON"
local OFF_TEXT = "OFF"
local VALUE_FORMAT = "%d%%"

local KNOB = Settings.Motion.KnobGrab
local SLIDE = Settings.Motion.ToggleSlide
local GRAB_INFO = TweenInfo.new(KNOB.Time, KNOB.Style, KNOB.Direction)
local LET_GO_INFO = TweenInfo.new(KNOB.ReleaseTime, KNOB.Style, KNOB.Direction)
local SLIDE_INFO = TweenInfo.new(SLIDE.Time, SLIDE.Style, SLIDE.Direction)

local IS_STUDIO = RunService:IsStudio()

local SettingsController = {}

local localPlayer = Players.LocalPlayer
local screen: Screen? = nil
local isOpen = false
local sfxGroup: SoundGroup? = nil
local dragging: string? = nil -- rangée du curseur qu'on glisse
local dragTouch: InputObject? = nil -- doigt qui glisse (toucher), nil à la souris
local frozenScroll: ScrollingFrame? = nil -- SettingsFix : liste figée pendant le glisser (ScrollingEnabled remis au relâché)
local shownHalo: GuiObject? = nil -- audit copie conforme 15/12 : Knob.Halo montré pendant le glisser (recaché au relâché)
local protoDrag = false -- audit copie conforme 15/12 : glisser commencé interrupteur allumé (clic au lâcher)
local saveToken = 0
local net: any = nil
local reported: { [string]: boolean } = {}
local clickWired: { [Instance]: boolean } = setmetatable({}, { __mode = "k" }) :: any
local watchedScreens: { [Instance]: boolean } = setmetatable({}, { __mode = "k" }) :: any
local hudBound: { [Instance]: boolean } = setmetatable({}, { __mode = "k" }) :: any

-- Une ligne de sortie par sujet, en Studio seulement.
local function reportOnce(key: string, message: string)
	if IS_STUDIO and not reported[key] then
		reported[key] = true
		print(message)
	end
end

------------------------------------------------------------------------------
-- Réglages en vigueur
------------------------------------------------------------------------------

-- SettingsFix (Cantin 06/12 : « dans réglages, des boutons ne fonctionnent pas ») : les rangées PerfRow, OthersFxRow,
-- ShakeRow, FovRow, FlashRow et HudSizeRow de Clément (L-432), jamais branchées. Interrupteur de Config/Features en
-- vigueur (Shared/LiveFeatures), lu à chaque clic et à chaque envoi ; module absent (ancien arbre, banc) : éteint.
local function fixOn(): boolean
	local module = Shared:FindFirstChild("LiveFeatures")
	if module == nil or not module:IsA("ModuleScript") then
		return false
	end
	local ok, value = pcall(function(): any
		return (require(module) :: any).On("SettingsFix")
	end)
	return ok and value == true
end

-- Cantin 25/12 : ULTRA PERFORMANCE, seulement avec les rangées de SettingsFix.
local function ultraOn(): boolean
	if not fixOn() then
		return false
	end
	local ok, value = pcall(function(): any
		return (require((Shared :: any).LiveFeatures) :: any).On("UltraPerf")
	end)
	return ok and value == true
end

-- Lot G (L-935 point 17, T-426 raté ; Features.HudFixes1612, lu à chaque tic) : un tic à chaque cran franchi pendant le glissement
-- d'un curseur (MUSIC, SOUND EFFECTS) : Assets/Sounds/UI/UI_SliderTick, Volume de Clément gardé, PlaybackSpeed de MinSpeed (valeur
-- au plus bas) à MaxSpeed (au plus haut), un seul son par cran. Coupé : aucun tic, comme avant.
local lastNotch: number? = nil
local function tickOn(): boolean
	local module = Shared:FindFirstChild("LiveFeatures")
	if module == nil or not module:IsA("ModuleScript") then
		return false
	end
	local ok, value = pcall(function(): any
		return (require(module) :: any).On("HudFixes1612")
	end)
	return ok and value == true
end

local function notchOf(value: number): number
	return math.floor(math.clamp(value, 0, 1) * TICK.Notches + 0.5)
end

local function sliderTick(value: number)
	local notch = notchOf(value)
	if notch == lastNotch then
		return
	end
	lastNotch = notch
	if not tickOn() then
		return
	end
	local template = MarkerSounds.find(TICK.Sound)
	if template == nil then
		reportOnce(`tick:{TICK.Sound}`, `[Settings] son de curseur {TICK.Sound} absent de ReplicatedStorage.Assets.Sounds : curseur sans tic`)
		return
	end
	local played = MarkerSounds.playSound(template, nil)
	played.PlaybackSpeed = template.PlaybackSpeed * (TICK.MinSpeed + (TICK.MaxSpeed - TICK.MinSpeed) * math.clamp(value, 0, 1))
end

-- L-432 : tic doux de la liste qui défile (Config/UiMotion.ScrollTick).
local rowsPassed: number? = nil -- rangées passées au-dessus du haut de la liste ; nil : pas lues depuis l'ouverture
local scrollTickAt = -math.huge -- os.clock du dernier tic
local function scrollTickOn(): boolean
	local module = Shared:FindFirstChild("LiveFeatures")
	if module == nil or not module:IsA("ModuleScript") then
		return false
	end
	local ok, value = pcall(function(): any
		return (require(module) :: any).On(SCROLL_TICK.Switch)
	end)
	return ok and value == true
end

-- Rangées visibles dont le milieu est au-dessus du haut de la liste (elles sont dans le cadre Rows, sinon dans la liste).
local function countPassed(scroll: ScrollingFrame): number
	local top = scroll.AbsolutePosition.Y
	local count = 0
	for _, row in (scroll:FindFirstChild("Rows") or scroll):GetChildren() do
		if row:IsA("GuiObject") and row.Visible and row.AbsolutePosition.Y + row.AbsoluteSize.Y / 2 < top then
			count += 1
		end
	end
	return count
end

local function onScrolled(scroll: ScrollingFrame)
	if not isOpen then
		return
	end
	local passed = countPassed(scroll)
	local before = rowsPassed
	rowsPassed = passed
	if before == nil or passed == before then
		return
	end
	local now = os.clock()
	if now - scrollTickAt < 1 / SCROLL_TICK.MaxPerSecond or not scrollTickOn() then
		return
	end
	local template = MarkerSounds.find(TICK.Sound)
	if template == nil then
		return -- absent : sliderTick le dit déjà
	end
	scrollTickAt = now
	local played = MarkerSounds.playSound(template, nil)
	played.PlaybackSpeed = template.PlaybackSpeed
	played.Volume = template.Volume * SCROLL_TICK.VolumeFactor
end

local function hudSize(): Settings.HudSize
	return Settings.HudSizes[Settings.HudIndex(localPlayer:GetAttribute(Settings.HudAttribute))]
end

local function readValues(): Values
	local default = Settings.Default
	local vfx = localPlayer:GetAttribute(Settings.VfxAttribute)
	local click = localPlayer:GetAttribute(Settings.ClickAttribute)
	return {
		Music = Settings.ReadVolume(localPlayer:GetAttribute(Settings.MusicAttribute)) or default.Music,
		Sfx = Settings.ReadVolume(localPlayer:GetAttribute(Settings.SfxAttribute)) or default.Sfx,
		Vfx = if type(vfx) == "boolean" then vfx else default.Vfx,
		Click = if Settings.IsClick(click) then click :: string else default.Click,
	}
end

function SettingsController.Get(): Values
	return readValues()
end

-- Envoi au serveur, Settings.SaveDelay s après le dernier changement.
local function scheduleSave()
	saveToken += 1
	local token = saveToken
	task.delay(Settings.SaveDelay, function()
		if token ~= saveToken or net == nil then
			return
		end
		local values = readValues()
		if not fixOn() then
			net.Client.SaveSettings:Fire(values.Music, values.Sfx, values.Vfx, values.Click)
			return
		end
		-- SettingsFix : les rangées de confort et de performance partent avec (ordre de Net/Definitions).
		local function flag(key: string): boolean
			return Settings.Own(localPlayer, key)
		end
		if ultraOn() then
			net.Client.SaveSettings:Fire(values.Music, values.Sfx, values.Vfx, values.Click, flag("Perf"), flag("Others"), flag("Shake"), flag("Fov"), flag("Flash"), hudSize().Id, flag("Ultra"))
			return
		end
		net.Client.SaveSettings:Fire(values.Music, values.Sfx, values.Vfx, values.Click, flag("Perf"), flag("Others"), flag("Shake"), flag("Fov"), flag("Flash"), hudSize().Id)
	end)
end

local function change(attribute: string, value: any)
	if localPlayer:GetAttribute(attribute) ~= value then
		localPlayer:SetAttribute(attribute, value)
	end
	scheduleSave()
end

------------------------------------------------------------------------------
-- Sons : groupe SFX et son de clic
------------------------------------------------------------------------------

local function applySfxVolume()
	local group = sfxGroup
	if group then
		group.Volume = readValues().Sfx
	end
end

-- Un son du jeu rejoint le groupe SFX, sauf la musique et un son déjà dans un groupe.
local function adopt(inst: Instance)
	local group = sfxGroup
	if group == nil or not inst:IsA("Sound") then
		return
	end
	local sound = inst :: Sound
	if sound.SoundGroup ~= nil or string.sub(sound.Name, 1, #Settings.MusicPrefix) == Settings.MusicPrefix then
		return
	end
	sound.SoundGroup = group
end

local function watchSounds(root: Instance)
	root.DescendantAdded:Connect(adopt)
	for _, descendant in root:GetDescendants() do
		adopt(descendant)
	end
end

local function playClick(id: string?)
	local name = Settings.ClickSound(id or readValues().Click)
	local template = MarkerSounds.find(name)
	if template == nil then
		reportOnce(`click:{name}`, `[Settings] son de clic {name} absent de ReplicatedStorage.Assets.Sounds : clic sans son`)
		return
	end
	MarkerSounds.playSound(template, nil)
end

-- `inst` est le Template caché d'une liste, ou dedans.
local function inTemplate(inst: Instance): boolean
	local node: Instance? = inst
	while node ~= nil and not node:IsA("LayerCollector") do
		if node.Name == TEMPLATE then
			return true
		end
		node = node.Parent
	end
	return false
end

-- PrevButton / NextButton de ClickRow : ils jouent le nouveau son eux-mêmes.
local function isChoiceButton(button: Instance): boolean
	local parent = button.Parent
	return (button.Name == "PrevButton" or button.Name == "NextButton") and parent ~= nil and parent.Name == "ClickRow"
end

-- Knob ou Track d'un curseur (MusicRow.Slider, SoundRow.Slider de UI_Settings).
local function isSliderPart(button: Instance): boolean
	local parent = button.Parent
	return (button.Name == "Knob" or button.Name == "Track") and parent ~= nil and parent.Name == "Slider"
		and button:FindFirstAncestor(SCREEN) ~= nil
end

local function wireClick(inst: Instance)
	if clickWired[inst] or inst.Parent == nil or not inst:IsA("GuiButton") or inTemplate(inst) or isChoiceButton(inst) then
		return
	end
	clickWired[inst] = true
	local button = inst :: GuiButton
	Motion.Activated(button):Connect(function()
		if isSliderPart(button) and Motion.ProtoFidelity() then
			return -- audit copie conforme 15/12 : le curseur clique au lâcher (stopDrag), une fois
		end
		-- Vague 59 (L-182) : un seul son par action, le clic se tait si l'action a déjà le sien (Motion.Click).
		local click: ((GuiButton, () -> ()) -> ())? = (Motion :: any).Click
		if click == nil then
			playClick(nil)
			return
		end
		click(button, function()
			playClick(nil)
		end)
	end)
end

-- Un écran de Clément : ses boutons, puis ce qui y arrive (copies des contrôleurs, branchées à la fin
-- de l'image : une copie renommée juste après son arrivée n'est plus « Template »).
local function watchScreen(gui: Instance)
	if watchedScreens[gui] or not gui:IsA("LayerCollector") or string.sub(gui.Name, 1, #SCREEN_PREFIX) ~= SCREEN_PREFIX then
		return
	end
	watchedScreens[gui] = true
	gui.DescendantAdded:Connect(function(descendant: Instance)
		task.defer(wireClick, descendant)
	end)
	for _, descendant in gui:GetDescendants() do
		wireClick(descendant)
	end
end

------------------------------------------------------------------------------
-- Écran : affichage
------------------------------------------------------------------------------

local function setText(element: Instance?, text: string)
	if element == nil then
		return
	end
	local holder: Instance? = element
	if not (element:IsA("TextLabel") or element:IsA("TextButton") or element:IsA("TextBox")) then
		holder = element:FindFirstChildWhichIsA("TextLabel", true)
	end
	if holder then
		local label = holder :: any
		if label.Text ~= text then
			label.Text = text
		end
	end
end

local function setVisible(element: GuiObject?, visible: boolean)
	if element and element.Visible ~= visible then
		element.Visible = visible
	end
end

local function paintSlider(slider: Slider, value: number)
	local fraction = math.clamp(value, 0, 1)
	local fill = slider.fill
	if fill then
		local size = slider.fillSize
		local wanted = UDim2.new(fraction, size.X.Offset, size.Y.Scale, size.Y.Offset)
		if fill.Size ~= wanted then
			fill.Size = wanted
		end
	end
	local knob = slider.knob
	if knob then
		local base = slider.knobPosition
		local wanted = UDim2.new(fraction, base.X.Offset, base.Y.Scale, base.Y.Offset)
		if knob.Position ~= wanted then
			knob.Position = wanted
		end
	end
	setText(slider.label, string.format(VALUE_FORMAT, math.floor(fraction * 100 + 0.5)))
end

local function stopMovers(current: Switch)
	for _, tween in current.moverTweens do
		tween:Cancel()
	end
	table.clear(current.moverTweens)
end

-- Rien si la bascule montre déjà cet état (un glissement en cours n'est pas coupé par l'écho de
-- l'attribut).
local function paintToggle(current: Switch, on: boolean, animate: boolean)
	if current.shown == on then
		return
	end
	current.shown = on
	setVisible(current.onFill, on)
	setVisible(current.offFill, not on)
	setText(current.toggleLabel, if on then ON_TEXT else OFF_TEXT)
	stopMovers(current)
	for _, mover in current.movers do
		local spot = if on then mover.on else mover.off
		local object = mover.object
		if animate then
			-- Ancre et place glissent ensemble, comme dans le prototype de Clément.
			local goal: { [string]: any } = { AnchorPoint = spot.anchor, Position = spot.position }
			local tween = TweenService:Create(object, SLIDE_INFO, goal)
			table.insert(current.moverTweens, tween)
			tween:Play()
		else
			object.AnchorPoint = spot.anchor
			object.Position = spot.position
		end
	end
end

local function paintChoice(current: Screen, id: string)
	local click = Settings.Clicks[Settings.ClickIndex(id)]
	setText(current.choice, click.DisplayName)
end

-- L'écran d'accord avec les réglages en vigueur (sauf le curseur qu'on glisse).
local function paint(current: Screen, animate: boolean)
	local values = readValues()
	for rowName, slider in current.sliders do
		if dragging ~= rowName then
			paintSlider(slider, if slider.attribute == Settings.MusicAttribute then values.Music else values.Sfx)
		end
	end
	paintToggle(current.vfx, values.Vfx, animate)
	paintChoice(current, values.Click)
	if fixOn() then -- coupé : ces rangées gardent l'affichage de Clément
		for key, switch in current.extras do
			paintToggle(switch, Settings.Own(localPlayer, key), animate)
		end
		setText(current.hudChoice, hudSize().DisplayName)
	end
end

------------------------------------------------------------------------------
-- SettingsFix : effets de PERFORMANCE MODE et de HUD SIZE (les autres rangées sont lues par leurs contrôleurs :
-- Settings.Flag dans ShatterController, UiFeelController, CosmeticController)
------------------------------------------------------------------------------

local perfApplied = false
local perfWatched = false -- arrivées de flous suivies (branché au premier ON)
local perfShadows = true -- Lighting.GlobalShadows d'avant le mode
local perfCut: { [Instance]: boolean } = setmetatable({}, { __mode = "k" }) :: any -- [flou éteint] = son Enabled d'avant

local function perfCutOne(inst: Instance)
	if not perfApplied or perfCut[inst] ~= nil then
		return
	end
	for _, class in Settings.Perf.Effects do
		if inst:IsA(class) then
			local effect = inst :: any
			perfCut[inst] = effect.Enabled == true
			effect.Enabled = false
			return
		end
	end
end

-- Ombres et flous chez ce joueur seulement (rien n'est changé dans la place) ; remis tels quels à OFF.
local function applyPerf()
	local on = Settings.Flag(localPlayer, "Perf")
	if on == perfApplied then
		return
	end
	perfApplied = on
	local lighting = game:GetService("Lighting")
	if on and not perfWatched then
		-- Un flou qui arrive pendant le mode (flou des menus d'UiMotionController, sous la caméra) est éteint aussi.
		perfWatched = true
		lighting.ChildAdded:Connect(perfCutOne)
		local function watchCamera()
			local camera = Workspace.CurrentCamera
			if camera then
				camera.ChildAdded:Connect(perfCutOne)
				for _, child in camera:GetChildren() do
					perfCutOne(child)
				end
			end
		end
		Workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(watchCamera)
		watchCamera()
	end
	if on then
		perfShadows = lighting.GlobalShadows
		lighting.GlobalShadows = false
		for _, holder in { lighting, Workspace.CurrentCamera } :: { Instance? } do
			if holder then
				for _, child in holder:GetChildren() do
					perfCutOne(child)
				end
			end
		end
	else
		lighting.GlobalShadows = perfShadows
		for inst, was in perfCut do
			if inst.Parent ~= nil then
				(inst :: any).Enabled = was
			end
		end
		table.clear(perfCut)
	end
end

-- HUD SIZE : un UIScale Settings.HudScaleName dans chaque bloc Settings.HudParts de UI_HUD. Taille normale et rien
-- de posé : rien n'est créé (interrupteur coupé : l'attribut n'existe pas, donc rien). Un bloc qui a déjà un UIScale
-- à lui est laissé.
local function applyHud()
	local playerGui = localPlayer:FindFirstChildOfClass("PlayerGui")
	local hud = if playerGui then playerGui:FindFirstChild(HUD) else nil
	if hud == nil then
		return
	end
	local wanted = hudSize().Scale
	for _, name in Settings.HudParts do
		local part = hud:FindFirstChild(name)
		if part == nil or not part:IsA("GuiObject") then
			continue
		end
		local found = part:FindFirstChild(Settings.HudScaleName)
		local scale: UIScale? = if found and found:IsA("UIScale") then found else nil
		if scale == nil then
			if wanted == 1 or part:FindFirstChildOfClass("UIScale") ~= nil then
				continue
			end
			local created = Instance.new("UIScale")
			created.Name = Settings.HudScaleName
			created.Parent = part
			scale = created
		end
		if scale and scale.Scale ~= wanted then
			scale.Scale = wanted
		end
	end
end

------------------------------------------------------------------------------
-- Écran : curseurs
------------------------------------------------------------------------------

local function knobTo(slider: Slider, scale: number, info: TweenInfo)
	local knobScale = slider.knobScale
	if knobScale and knobScale.Parent ~= nil then
		local goal: { [string]: any } = { Scale = scale }
		TweenService:Create(knobScale, info, goal):Play()
	end
end

local function fractionAt(slider: Slider, x: number): number
	local track = slider.track
	if track == nil then
		return 0
	end
	return math.clamp((x - track.AbsolutePosition.X) / math.max(1, track.AbsoluteSize.X), 0, 1)
end

local function dragTo(x: number)
	local current = screen
	local rowName = dragging
	if current == nil or rowName == nil then
		return
	end
	local slider = current.sliders[rowName]
	if slider == nil then
		return
	end
	local value = fractionAt(slider, x)
	paintSlider(slider, value)
	change(slider.attribute, value) -- le groupe SFX et MusicController suivent l'attribut
	sliderTick(value)
end

local function startDrag(rowName: string, input: InputObject)
	local current = screen
	if current == nil or not isOpen then
		return
	end
	local slider = current.sliders[rowName]
	if slider == nil then
		return
	end
	dragging = rowName
	local values = readValues()
	lastNotch = notchOf(if slider.attribute == Settings.MusicAttribute then values.Music else values.Sfx)
	dragTouch = if input.UserInputType == Enum.UserInputType.Touch then input else nil
	-- SettingsFix : au doigt, la liste des rangées ne défile pas pendant qu'on glisse le curseur.
	local scroll = current.scroll
	if scroll and scroll.ScrollingEnabled and fixOn() then
		scroll.ScrollingEnabled = false
		frozenScroll = scroll
	end
	-- Audit copie conforme 15/12 (Motion.ProtoFidelity) : rond tenu × 1,35 et Knob.Halo de Clément montré (maquette du
	-- 22/11, L-432 point 3) ; coupé : × KnobGrab.To, halo jamais touché, comme avant.
	local proto = Motion.ProtoFidelity()
	knobTo(slider, if proto then PROTO.KnobGrab else KNOB.To, GRAB_INFO)
	local halo = slider.halo
	if proto and halo then
		halo.Visible = true
		shownHalo = halo
	end
	protoDrag = proto
	dragTo(input.Position.X)
end

local function stopDrag()
	local rowName = dragging
	if rowName == nil then
		return
	end
	dragging = nil
	dragTouch = nil
	local frozen = frozenScroll
	if frozen then
		frozenScroll = nil
		frozen.ScrollingEnabled = true
	end
	local current = screen
	local slider = if current then current.sliders[rowName] else nil
	if slider then
		knobTo(slider, 1, LET_GO_INFO)
	end
	-- Audit copie conforme 15/12 : halo recaché, et le clic au lâcher (ui_feel_proto.luau l. 357 ; settings_proto.luau
	-- l. 122) ; Knob et Track ne font alors pas leur clic de bouton (wireClick) : un seul clic par glisser.
	local halo = shownHalo
	if halo then
		shownHalo = nil
		halo.Visible = false
	end
	if protoDrag then
		protoDrag = false
		playClick(nil)
	end
end

-- a419 (Features.Gamepad) : croix gauche ou droite (Config/Gamepad.SliderLess / SliderMore) sur le Track ou le Knob
-- sélectionné d'un curseur : le volume baisse ou monte de SliderStep, comme un glisser (attribut, sauvegarde).
local function padSlide(input: InputObject)
	local current = screen
	local pad = GAMEPAD
	if pad == nil or current == nil or not isOpen then
		return
	end
	local step = if input.KeyCode == pad.SliderMore then pad.SliderStep elseif input.KeyCode == pad.SliderLess then -pad.SliderStep else 0
	if step == 0 then
		return
	end
	local selected = game:GetService("GuiService").SelectedObject
	if selected == nil then
		return
	end
	for _, slider in current.sliders do
		if selected == slider.knob or selected == slider.track then
			local values = readValues()
			local now = if slider.attribute == Settings.MusicAttribute then values.Music else values.Sfx
			local value = math.clamp(math.floor((now + step) * 100 + 0.5) / 100, 0, 1)
			paintSlider(slider, value)
			change(slider.attribute, value)
			return
		end
	end
end

local function isPress(input: InputObject): boolean
	local kind = input.UserInputType
	return kind == Enum.UserInputType.MouseButton1 or kind == Enum.UserInputType.Touch
end

------------------------------------------------------------------------------
-- Écran : liaison, ouverture, fermeture
------------------------------------------------------------------------------

local function close()
	isOpen = false
	stopDrag()
	local current = screen
	if current then
		Motion.Close(current.gui)
	end
end

local function guiObject(root: Instance, path: string): GuiObject?
	local found = Find.path(root, path)
	return if found and found:IsA("GuiObject") then found :: GuiObject else nil
end

-- Place symétrique d'une place de Clément (de l'autre côté de son parent).
local function mirror(spot: Spot): Spot
	local p = spot.position
	return {
		anchor = Vector2.new(1 - spot.anchor.X, spot.anchor.Y),
		position = UDim2.new(1 - p.X.Scale, -p.X.Offset, p.Y.Scale, p.Y.Offset),
	}
end

-- ULTRA PERFORMANCE : la rangée de Clément si elle est là (cachée interrupteur coupé), sinon une copie de PerfRow, à la
-- même place dans l'ordre : le UIListLayout range deux LayoutOrder égaux dans l'ordre d'arrivée.
local function ultraRow(gui: ScreenGui)
	for _, spec in Settings.Toggles do
		local model = spec.CloneOf
		if model == nil then
			continue
		end
		local row = guiObject(gui, spec.Row)
		if row then
			if not ultraOn() then
				row.Visible = false
			end
			continue
		end
		local source = guiObject(gui, model)
		if source == nil or not ultraOn() then
			continue
		end
		local copy = source:Clone()
		copy.Name = spec.Row
		setText(Find.path(copy, "RowLabel"), spec.Label or "")
		setText(Find.path(copy, "RowHint"), spec.Hint or "")
		copy.Parent = source.Parent
	end
end

local function bind(gui: ScreenGui)
	local old = screen
	if old then
		for _, connection in old.connections do
			connection:Disconnect()
		end
		stopMovers(old.vfx)
		for _, switch in old.extras do
			stopMovers(switch)
		end
	end
	stopDrag()
	isOpen = false
	gui.Enabled = false -- fermé jusqu'au bouton du HUD
	Motion.SetCloser(gui, close) -- un autre écran du groupe ScreenGroup s'ouvre (L-089)

	local connections: { RBXScriptConnection } = {}
	local sliders: { [string]: Slider } = {}
	for rowName, attribute in ROWS do
		local row = Find.path(gui, rowName)
		if row == nil then
			reportOnce(`row:{rowName}`, `[Settings] {SCREEN}.{rowName} introuvable : réglage pas branché`)
			continue
		end
		local track = guiObject(row, "Slider.Track")
		local fill = if track then guiObject(track, "Fill") else nil
		local knob = guiObject(row, "Slider.Knob")
		local knobScale: UIScale? = nil
		if knob and knob:FindFirstChildOfClass("UIScale") == nil then
			local scale = Instance.new("UIScale")
			scale.Name = KNOB.ScaleName
			scale.Scale = 1
			scale.Parent = knob
			knobScale = scale
		end
		local slider: Slider = {
			attribute = attribute,
			track = track,
			fill = fill,
			fillSize = if fill then fill.Size else UDim2.new(1, 0, 1, 0),
			knob = knob,
			knobPosition = if knob then knob.Position else UDim2.new(),
			knobScale = knobScale,
			halo = if knob then guiObject(knob, PROTO.Halo) else nil,
			label = Find.path(row, "ValueLabel"),
		}
		sliders[rowName] = slider
		local function grip(object: GuiObject)
			table.insert(connections, object.InputBegan:Connect(function(input: InputObject)
				if isPress(input) then
					startDrag(rowName, input)
				end
			end))
		end
		if track then
			grip(track)
		end
		if knob then
			grip(knob)
		end
		if GAMEPAD then
			-- a419 : à la manette, la croix gauche / droite règle ce curseur (padSlide) : la sélection reste sur lui.
			for _, object in { track, knob } :: { GuiObject? } do
				local target = object
				if target then
					target.NextSelectionLeft = target
					target.NextSelectionRight = target
				end
			end
		end
		if track == nil or knob == nil then
			reportOnce(`slider:{rowName}`, `[Settings] {SCREEN}.{rowName}.Slider : Track ou Knob introuvable`)
		end
	end

	local function readSwitch(toggle: Instance?): Switch
		local onFill = if toggle then guiObject(toggle, "OnFill") else nil
		local offFill = if toggle then guiObject(toggle, "OffFill") else nil
		-- Places de Clément : celles de l'état qu'il a montré (OnFill visible = ON).
		local shownOn = onFill == nil or onFill.Visible
		local movers: { Mover } = {}
		for _, name in { "ToggleKnob", "ToggleLabel" } do
			local object = if toggle then guiObject(toggle, name) else nil
			if object then
				local spot: Spot = { anchor = object.AnchorPoint, position = object.Position }
				local other = mirror(spot)
				table.insert(movers, { object = object, on = if shownOn then spot else other, off = if shownOn then other else spot })
			end
		end
		return {
			onFill = onFill,
			offFill = offFill,
			toggleLabel = if toggle then Find.path(toggle, "ToggleLabel") else nil,
			movers = movers,
			moverTweens = {},
			shown = nil,
		}
	end

	local toggle = Find.path(gui, "VfxRow.Toggle")
	if toggle == nil then
		reportOnce("toggle", `[Settings] {SCREEN}.VfxRow.Toggle introuvable : effets visuels pas branchés`)
	end
	-- SettingsFix : bascules de Settings.Toggles (facultatives : une rangée absente n'est pas branchée, sans bruit).
	local extras: { [string]: Switch } = {}
	local extraToggles: { [string]: Instance } = {}
	ultraRow(gui)
	for _, spec in Settings.Toggles do
		local found = Find.path(gui, `{spec.Row}.Toggle`)
		if found and found:IsA("GuiButton") and (spec.Key ~= "Ultra" or ultraOn()) then
			extras[spec.Key] = readSwitch(found)
			extraToggles[spec.Key] = found
		end
	end
	local scroll = gui:FindFirstChildWhichIsA("ScrollingFrame", true)

	local current: Screen = {
		gui = gui,
		sliders = sliders,
		vfx = readSwitch(toggle),
		extras = extras,
		choice = Find.path(gui, "ClickRow.ChoiceLabel"),
		hudChoice = Find.path(gui, `{Settings.HudRow}.ChoiceLabel`),
		scroll = scroll,
		connections = connections,
	}
	screen = current
	if scroll then
		table.insert(connections, scroll:GetPropertyChangedSignal("CanvasPosition"):Connect(function()
			onScrolled(scroll)
		end))
	end

	local function onActivated(path: string, handler: () -> ())
		local button = Find.path(gui, path)
		if button and button:IsA("GuiButton") then
			table.insert(connections, Motion.Activated(button :: GuiButton):Connect(function()
				handler()
			end))
		else
			reportOnce(`button:{path}`, `[Settings] {SCREEN}.{path} introuvable ou pas un bouton`)
		end
	end
	onActivated("CloseButton", close)
	if toggle then
		onActivated("VfxRow.Toggle", function()
			local on = not readValues().Vfx
			if screen == current then
				paintToggle(current.vfx, on, true) -- avant l'attribut : son signal trouve l'état déjà montré
			end
			change(Settings.VfxAttribute, on)
		end)
	end
	-- SettingsFix : les rangées de confort et de performance. Interrupteur coupé : le clic ne fait rien, comme avant
	-- (seul le son de clic de wireClick joue).
	local function onExtra(button: Instance, handler: () -> ())
		table.insert(connections, Motion.Activated(button :: GuiButton):Connect(function()
			if fixOn() then
				handler()
			end
		end))
	end
	for _, spec in Settings.Toggles do
		local button = extraToggles[spec.Key]
		if button then
			onExtra(button, function()
				local on = not Settings.Own(localPlayer, spec.Key)
				if screen == current then
					paintToggle(current.extras[spec.Key], on, true)
				end
				change(spec.Attribute, on)
				-- Cantin 25/12 : PERFORMANCE MODE et ULTRA PERFORMANCE, « soit l'un, soit l'autre ». Après le premier : entre les
				-- deux, rien n'est rallumé.
				local rival = Settings.Rival(spec.Key)
				if on and rival and Settings.Own(localPlayer, rival.Key) then
					local switch = current.extras[rival.Key]
					if screen == current and switch then
						paintToggle(switch, false, true)
					end
					change(rival.Attribute, false)
				end
			end)
		end
	end
	for name, delta in { PrevButton = -1, NextButton = 1 } :: { [string]: number } do
		local button = Find.path(gui, `{Settings.HudRow}.{name}`)
		if button and button:IsA("GuiButton") then
			onExtra(button, function()
				local count = #Settings.HudSizes
				local index = (Settings.HudIndex(localPlayer:GetAttribute(Settings.HudAttribute)) - 1 + delta) % count + 1
				change(Settings.HudAttribute, Settings.HudSizes[index].Id)
				if screen == current then
					setText(current.hudChoice, Settings.HudSizes[index].DisplayName)
				end
			end)
		end
	end
	local function step(delta: number)
		local count = #Settings.Clicks
		local index = (Settings.ClickIndex(readValues().Click) - 1 + delta) % count + 1
		local id = Settings.Clicks[index].Id
		change(Settings.ClickAttribute, id)
		if screen == current then
			paintChoice(current, id)
			-- Audit copie conforme 15/12 : ChoiceLabel saute de 1,25 à 1 en 0,25 s Back (ui_feel_proto.luau l. 412-413).
			local label = current.choice
			if label and label:IsA("GuiObject") and Motion.ProtoFidelity() then
				local pop = PROTO.ChoicePop
				Motion.Pop(label :: GuiObject, pop.From, TweenInfo.new(pop.Time, pop.Style, pop.Direction))
			end
		end
		playClick(id)
	end
	onActivated(PREV_BUTTON, function()
		step(-1)
	end)
	onActivated(NEXT_BUTTON, function()
		step(1)
	end)
	paint(current, false)
end

local function currentScreen(): Screen?
	local playerGui = localPlayer:FindFirstChildOfClass("PlayerGui")
	local found = if playerGui then playerGui:FindFirstChild(SCREEN) else nil
	local wanted = if found and found:IsA("ScreenGui") then found :: ScreenGui else nil
	local bound = screen
	if bound and bound.gui == wanted and bound.gui.Parent ~= nil then
		return bound
	end
	if wanted then
		bind(wanted)
		return screen
	end
	return nil
end

local function open()
	local current = currentScreen()
	if current == nil then
		reportOnce("screen", `[Settings] écran {SCREEN} absent de PlayerGui : les réglages ne s'ouvrent pas`)
		return
	end
	isOpen = true
	rowsPassed = nil -- L-432 : l'ouverture ne fait pas de tic
	paint(current, false)
	Motion.Open(current.gui)
end

local function toggleScreen()
	if isOpen then
		close()
	else
		open()
	end
end

local function bindHud(gui: Instance)
	if hudBound[gui] then
		return
	end
	-- Tous ses exemplaires, comme SkillTreeButton (L-108 point 7) : visible dans Studio depuis le 2026-11-14 (L-159)
	-- (SocialRow) ; montré en Play par le code quand Features.Settings est vrai, caché par HudController sinon.
	local bound = 0
	for _, found in Find.all(gui, HUD_BUTTON) do
		if found:IsA("GuiButton") then
			local button = found :: GuiButton
			button.Visible = true
			Motion.Activated(button):Connect(toggleScreen)
			bound += 1
		end
	end
	if bound == 0 then
		reportOnce("hud", `[Settings] {HUD}.{HUD_BUTTON} introuvable ou pas un bouton : les réglages ne s'ouvrent pas`)
		return
	end
	hudBound[gui] = true
	applyHud() -- SettingsFix : taille du HUD choisie (HUD recréé ou arrivé après les attributs)
end

------------------------------------------------------------------------------

function SettingsController.Start()
	-- Groupe des effets sonores (créé ici, jamais par Clément) et rangement des sons du jeu.
	local group = Instance.new("SoundGroup")
	group.Name = Settings.SfxGroup
	group.Parent = SoundService
	sfxGroup = group
	applySfxVolume()
	watchSounds(SoundService)
	watchSounds(Workspace)

	local ok, result = pcall(function()
		return require(Shared:WaitForChild("Net"):WaitForChild("Net")) :: any
	end)
	if ok then
		net = result
	end

	local function onAttribute()
		applySfxVolume()
		local current = screen
		if current and current.gui.Parent ~= nil then
			paint(current, false)
		end
	end
	for _, attribute in { Settings.MusicAttribute, Settings.SfxAttribute, Settings.ClickAttribute } do
		localPlayer:GetAttributeChangedSignal(attribute):Connect(onAttribute)
	end
	localPlayer:GetAttributeChangedSignal(Settings.VfxAttribute):Connect(function()
		local current = screen
		if current and current.gui.Parent ~= nil then
			paintToggle(current.vfx, readValues().Vfx, false)
		end
	end)
	-- SettingsFix : attributs des rangées de confort et de performance (posés par ce contrôleur au clic, et par le
	-- serveur au chargement ou après une sauvegarde ; interrupteur coupé : jamais posés, donc rien ne se passe).
	local function onExtra()
		applyPerf()
		applyHud()
		local current = screen
		if current and current.gui.Parent ~= nil then
			paint(current, false)
		end
	end
	for _, spec in Settings.Toggles do
		localPlayer:GetAttributeChangedSignal(spec.Attribute):Connect(onExtra)
	end
	localPlayer:GetAttributeChangedSignal(Settings.HudAttribute):Connect(onExtra)
	applyPerf()
	applyHud()

	if GAMEPAD then
		UserInputService.InputBegan:Connect(padSlide) -- a419 : la croix passe par la navigation (processed) : lue quand même
	end
	UserInputService.InputChanged:Connect(function(input: InputObject)
		if dragging == nil then
			return
		end
		local touch = dragTouch
		local kind = input.UserInputType
		if (touch == nil and kind == Enum.UserInputType.MouseMovement) or (touch ~= nil and input == touch) then
			dragTo(input.Position.X)
		end
	end)
	UserInputService.InputEnded:Connect(function(input: InputObject)
		local touch = dragTouch
		if dragging ~= nil and isPress(input) and (touch == nil or input == touch) then
			stopDrag()
		end
	end)

	local playerGui = localPlayer:WaitForChild("PlayerGui")
	playerGui.ChildAdded:Connect(function(child: Instance)
		watchScreen(child)
		if not Features.Settings or not child:IsA("ScreenGui") then
			return
		end
		if child.Name == SCREEN then
			bind(child :: ScreenGui)
		elseif child.Name == HUD then
			bindHud(child)
		end
	end)
	for _, child in playerGui:GetChildren() do
		watchScreen(child)
	end
	if not Features.Settings then
		return -- réglages sauvegardés appliqués (sons, effets), mais ni bouton ni écran
	end
	local existing = playerGui:FindFirstChild(SCREEN)
	if existing and existing:IsA("ScreenGui") then
		bind(existing :: ScreenGui)
	end
	local hud = playerGui:FindFirstChild(HUD)
	if hud and hud:IsA("ScreenGui") then
		bindHud(hud)
	end
end

return SettingsController
