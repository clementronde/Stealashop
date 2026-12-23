--!strict
-- BubbleController (vague 64, a214 ; client) : les bulles ×N du tapis à l'écran (fiche
-- docs/claude/notes/2026-11-16_video-bulles-multiplicateur.md ; valeurs : Config/Bubbles ; serveur : BubbleService).
--
-- Rôle :
--   - BubbleSpawn(id, N, lifetime) : une bulle « ×N » autour du joueur sur son tapis. C'est un BillboardGui rangé dans
--     le PlayerGui avec Adornee = HumanoidRootPart (dans Workspace, son bouton ne recevrait pas le clic : piège de la
--     fiche), décalé de StudsOffsetWorldSpace au hasard (Bubbles.Client.RadiusMin à RadiusMax studs autour, HeightMin
--     à HeightMax au-dessus, deux bulles écartées d'au moins MinAngleGap degrés), AlwaysOnTop, taille fixe à l'écran
--     (ScreenFraction de la hauteur, au moins MinPixels). Rendu : une copie de ReplicatedStorage/Assets/UI/
--     BB_TrainBubble de Clément s'il existe avec un bouton Button (MultiplierLabel reçoit « ×N », Shine est visible
--     à partir de ShineFrom ; la taille est la sienne) ; sinon un repli construit ici (disque à dégradé, anneau,
--     « ×N »). Apparition : Appear (0,35 → 1, Back Out) sur le UIScale PopScale du bouton (repris ou créé) ;
--   - clic (Activated) : la bulle gonfle (Claim, 1 → 1,2) et ClaimBubble(id) part au serveur, qui décide. Sans
--     réponse après ClaimTimeout s, elle redevient cliquable ;
--   - BubbleGone(id, "Claimed", gain) : la bulle s'écrase (Squash) et le son Bubble_Pop part (absent : muet) ; le gain n'a
--     pas de texte ici (fusion58) : la Vitesse monte et GainController le fait voler jusqu'au compteur, une seule fois ;
--     vague 65 (a215) : le gain lui est d'abord passé (GainController.NoteBubble) pour qu'il dise « +X Speed », sans « /s » ;
--     Cantin (09/12), rythme du tapis allumé : BubbleGone(id, "Claimed") arrive sans gain (bonus de durée crédité
--     seconde par seconde) : aucun « +X », l'effet de rythme le remplace (TreadmillRhythmController) ;
--     BubbleGone(id, "Expired" ou "Cleared") : elle gonfle un peu puis rétrécit (Expire, Shrink), sans son ;
--   - 12/12 (Features.BubblesPaid, décision de Cantin, demande de Clément) : BubbleSpawn avec un 4e argument (prix en
--     Robux) = bulle payante : copie de BB_TrainBubblePaid de Clément s'il existe (PriceLabel reçoit « R$ N »), sinon le
--     repli doré avec un liseré et le prix. Un clic envoie ClaimBubble (au plus un par Bubbles.PaidPromptGap s) : le
--     serveur ouvre la fenêtre d'achat ; la bulle reste (petit rebond) et ne part qu'au reçu (BubbleGone « Claimed ») ou
--     à son expiration. Le client ne décide de rien (prix affiché seulement) ;
--   - grosses valeurs (N ≥ ShineFrom) : le premier UIGradient du bouton tourne (ShineDegreesPerSecond) ; L-456 point 3
--     (Features.SmallScreens2212) : celui de Shine d'abord, l'ordre des enfants n'étant pas garanti ;
--   - L-456 point 2 (Features.BubbleScreenSize) : la copie du modèle prend la taille de ScreenFraction, comme le repli ;
--   - L-914 (Features.BubblePaidTints, lu à chaque bulle) : une bulle payante dont le ×N est dans Bubbles.Client.PaidTints
--     prend la couleur de son icône : sur la copie, le dégradé Fill du bouton (ou son premier UIGradient) est recoloré et
--     Shine caché ; couleur unie immobile (×10, ×20) ou arc-en-ciel qui fait un tour en TintSpinSeconds s (×50, ×100) ;
--   - « animations réduites » (Settings.VfxReduced ou ReducedMotionEnabled de Roblox) : aucun tween ni rotation, la
--     bulle apparaît et part d'un coup ;
--   - poursuite : rien de caché. Les bulles n'existent qu'en séance sur le tapis de sa propre boutique (zone safe),
--     où aucun vigile ne poursuit ; la séance finie, le serveur les retire toutes.
-- Rien n'est laissé : chaque bulle est une copie détruite à la fin. Le modèle de Clément n'est jamais
-- modifié. Bubbles.Enabled = false : rien.
--
-- Cantin 23/12 (joueurs console, Features.GamepadSupport) : à la manette, on ne vise pas une bulle : Config/Gamepad.BubblePop
-- (R2) prend la plus grosse bulle gratuite, comme un clic dessus ; dit une fois par séance (Texts.BubbleHint). Une bulle payante
-- n'est jamais ouverte par ce bouton (pas de fenêtre d'achat par mégarde).
--
-- API (bancs, barre de commande en Studio) :
--   BubbleController.PopBest() -> boolean      prend la plus grosse bulle gratuite ; faux : aucune
--   BubbleController.GetCount() -> number      bulles à l'écran

local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = Shared:WaitForChild("Config")
local Bubbles = require(Config:WaitForChild("Bubbles"))
local Settings = require(Config:WaitForChild("Settings"))
local MarkerSounds = require(Shared:WaitForChild("Anim"):WaitForChild("MarkerSounds"))
local BubbleSounds = require(Shared:WaitForChild("BubbleSounds"))
local LiveFeatures = require(Shared:WaitForChild("LiveFeatures"))
-- F-048 : repli signalé en DEV (Shared/FallbackSignal) ; module absent (faux arbres des bancs) : rien.
local FallbackSignal: any = (function(): any
	local module = Shared:FindFirstChild("FallbackSignal")
	return if module then (require :: any)(module) else { On = function() return false end, Report = function() end, Withdraw = function() end }
end)()
local HudFixes = require(Config:WaitForChild("HudFixes1612")) -- lot G du 16/12

local SPEC = Bubbles.Client
local FALLBACK = SPEC.Fallback
local IS_STUDIO = RunService:IsStudio()

local SCALE_NAME = "PopScale"
local BUTTON_NAME = "Button"
local LABEL_NAME = "MultiplierLabel"
local SHINE_NAME = "Shine"
local PRICE_NAME = "PriceLabel" -- 12/12 (BubblesPaid) : prix d'une bulle payante (« R$ N »)
local FILL_NAME = "Fill" -- L-914 : dégradé du fond de BB_TrainBubblePaid
local MULTIPLIER_TEXT = "×%d"
-- Essais de place pour une nouvelle bulle (la première assez loin des autres est gardée).
local PLACE_TRIES = 12

type Phase = "Idle" | "Claiming" | "Leaving"

type View = {
	id: string,
	multiplier: number,
	gui: BillboardGui,
	button: GuiButton,
	scale: UIScale,
	gradient: UIGradient?, -- tourne si shine
	shine: boolean,
	angle: number, -- degrés autour du joueur
	phase: Phase,
	token: number, -- change à chaque clic (délai de ClaimTimeout)
	tween: Tween?,
	price: number?, -- 12/12 (BubblesPaid) : bulle payante (prix en Robux) ; nil : gratuite
	spin: number?, -- L-914 : degrés par seconde du dégradé arc-en-ciel ; nil : ShineDegreesPerSecond
}

local BubbleController = {}

local localPlayer = Players.LocalPlayer
local views: { [string]: View } = {}
local net: any = nil
local gains: { NoteBubble: (gain: number) -> () }? = nil -- GainController (vague 65, a215), s'il est là
local spinner: RBXScriptConnection? = nil
local warnedTemplate = false
local lastPaidClick = -math.huge -- 12/12 (BubblesPaid) : os.clock() du dernier clic sur une bulle payante

local function reduced(): boolean
	if Settings.VfxReduced(localPlayer) then
		return true
	end
	local ok, value = pcall(function(): any
		return (GuiService :: any).ReducedMotionEnabled
	end)
	return ok and value == true
end

local function viewportHeight(): number
	local camera = workspace.CurrentCamera
	return if camera then camera.ViewportSize.Y else 720
end

local function diameter(): number
	return math.clamp(math.floor(viewportHeight() * SPEC.ScreenFraction), SPEC.MinPixels, SPEC.MaxPixels)
end

local function rootPart(): BasePart?
	local character = localPlayer.Character
	local root = if character then character:FindFirstChild("HumanoidRootPart") else nil
	return if root and root:IsA("BasePart") then root else nil
end

-- Écart (degrés, 0 à 180) entre deux angles.
local function angleGap(a: number, b: number): number
	local d = math.abs(a - b) % 360
	return if d > 180 then 360 - d else d
end

-- Angle (degrés) d'une nouvelle bulle, assez loin des autres si possible.
local function pickAngle(): number
	local angle = 0
	for _ = 1, PLACE_TRIES do
		angle = math.random() * 360
		local free = true
		for _, view in views do
			if angleGap(angle, view.angle) < SPEC.MinAngleGap then
				free = false
				break
			end
		end
		if free then
			break
		end
	end
	return angle
end

local function offsetFor(angle: number): Vector3
	local radius = SPEC.RadiusMin + math.random() * (SPEC.RadiusMax - SPEC.RadiusMin)
	local height = SPEC.HeightMin + math.random() * (SPEC.HeightMax - SPEC.HeightMin)
	local radians = math.rad(angle)
	return Vector3.new(math.cos(radians) * radius, height, math.sin(radians) * radius)
end

local function tween(object: Instance, info: { Time: number, Style: Enum.EasingStyle, Direction: Enum.EasingDirection }, goal: { [string]: any }): Tween
	local t = TweenService:Create(object, TweenInfo.new(info.Time, info.Style, info.Direction), goal)
	t:Play()
	return t
end

local function playTween(view: View, t: Tween)
	local previous = view.tween
	if previous then
		previous:Cancel()
	end
	view.tween = t
end

-- Le modèle de Clément `name` (BillboardGui avec un bouton Button), ou nil. 12/12 : BB_TrainBubble, ou BB_TrainBubblePaid
-- pour une bulle payante.
local function template(name: string): BillboardGui?
	local assets = ReplicatedStorage:FindFirstChild("Assets")
	local ui = if assets then assets:FindFirstChild("UI") else nil
	local model = if ui then ui:FindFirstChild(name) else nil
	if model and model:IsA("BillboardGui") then
		local button = model:FindFirstChild(BUTTON_NAME, true)
		if button and button:IsA("GuiButton") then
			return model
		end
		if IS_STUDIO and not warnedTemplate then
			warnedTemplate = true
			warn(`[BubbleController] {name} sans bouton {BUTTON_NAME} : bulle de repli construite par le code`)
		end
	end
	return nil
end

-- Repli construit par le code : disque à dégradé, anneau sombre, « ×N » en bas à droite. 12/12 (BubblesPaid) : price
-- (bulle payante) = couleurs dorées, liseré doré plus épais et « R$ N » au-dessus du disque.
local function buildFallback(multiplier: number, size: number, shine: boolean, price: number?, showPrice: boolean): BillboardGui
	local gui = Instance.new("BillboardGui")
	gui.Name = if price ~= nil then SPEC.PaidTemplate else SPEC.Template
	-- De la place autour du disque pour le « ×N » qui déborde et pour le gonflement.
	gui.Size = UDim2.fromOffset(math.ceil(size * 1.5), math.ceil(size * 1.5))
	gui.ClipsDescendants = false

	local button = Instance.new("TextButton")
	button.Name = BUTTON_NAME
	button.Text = ""
	button.AutoButtonColor = false
	button.AnchorPoint = Vector2.new(0.5, 0.5)
	button.Position = UDim2.fromScale(0.5, 0.5)
	button.Size = UDim2.fromOffset(size, size)
	button.BackgroundColor3 = Color3.new(1, 1, 1)
	button.BorderSizePixel = 0
	button.Parent = gui

	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0.5, 0)
	corner.Parent = button

	local gradient = Instance.new("UIGradient")
	gradient.Rotation = 90 -- clair en haut, saturé en bas
	gradient.Color = if shine
		then ColorSequence.new(FALLBACK.ShineTop, FALLBACK.ShineBottom)
		else ColorSequence.new(FALLBACK.Top, FALLBACK.Bottom)
	gradient.Parent = button

	local ring = Instance.new("UIStroke")
	ring.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	ring.Thickness = math.max(2, size * FALLBACK.StrokeFraction)
	ring.Color = if shine then FALLBACK.ShineStroke else FALLBACK.Stroke
	ring.Parent = button

	local labelHeight = math.max(14, math.floor(size * FALLBACK.LabelFraction))
	local label = Instance.new("TextLabel")
	label.Name = LABEL_NAME
	label.BackgroundTransparency = 1
	label.AnchorPoint = Vector2.new(1, 1)
	label.Position = UDim2.new(1, math.floor(labelHeight * 0.6), 1, math.floor(labelHeight * 0.3))
	label.Size = UDim2.fromOffset(labelHeight * 3, labelHeight)
	label.TextXAlignment = Enum.TextXAlignment.Right
	label.Font = Enum.Font.GothamBlack
	label.TextScaled = true
	label.TextColor3 = FALLBACK.LabelColor
	label.Rotation = FALLBACK.LabelRotation
	label.Text = string.format(MULTIPLIER_TEXT, multiplier)
	label.Parent = button

	local outline = Instance.new("UIStroke")
	outline.ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual
	outline.Thickness = math.max(1.5, labelHeight * 0.1)
	outline.Color = FALLBACK.LabelStroke
	outline.Parent = label

	if price ~= nil then
		-- 12/12 (BubblesPaid) : liseré doré et prix.
		gradient.Color = ColorSequence.new(FALLBACK.ShineTop, FALLBACK.ShineBottom)
		ring.Color = FALLBACK.PaidStroke
		ring.Thickness = math.max(3, size * FALLBACK.PaidStrokeFraction)
	end
	if price ~= nil and showPrice then
		local priceHeight = math.max(14, math.floor(size * FALLBACK.PriceFraction))
		local tag = Instance.new("TextLabel")
		tag.Name = PRICE_NAME
		tag.AnchorPoint = Vector2.new(0.5, 1)
		tag.Position = UDim2.new(0.5, 0, 0, math.floor(priceHeight * 0.4))
		tag.Size = UDim2.fromOffset(math.floor(size * 0.9), priceHeight)
		tag.BackgroundColor3 = FALLBACK.PriceBackground
		tag.BorderSizePixel = 0
		tag.Font = Enum.Font.GothamBlack
		tag.TextScaled = true
		tag.TextColor3 = FALLBACK.PriceColor
		tag.Text = string.format(SPEC.PriceText, price)
		tag.ZIndex = 2
		tag.Parent = button
		local tagCorner = Instance.new("UICorner")
		tagCorner.CornerRadius = UDim.new(0.5, 0)
		tagCorner.Parent = tag
		local tagStroke = Instance.new("UIStroke")
		tagStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		tagStroke.Thickness = 2
		tagStroke.Color = FALLBACK.PaidStroke
		tagStroke.Parent = tag
	end

	return gui
end

local function firstGradient(root: Instance): UIGradient?
	for _, descendant in root:GetDescendants() do
		if descendant:IsA("UIGradient") then
			return descendant
		end
	end
	return nil
end

-- L-456 point 3 : le dégradé de Shine s'il en a un, sinon le premier du bouton.
local function shineGradient(button: Instance): UIGradient?
	local shineObject = if LiveFeatures.On("SmallScreens2212") then button:FindFirstChild(SHINE_NAME, true) else nil
	return (if shineObject then firstGradient(shineObject) else nil) or firstGradient(button)
end

local function stopSpinnerIfIdle()
	for _, view in views do
		if view.shine and view.gradient then
			return
		end
	end
	local connection = spinner
	if connection then
		connection:Disconnect()
		spinner = nil
	end
end

local function startSpinner()
	if spinner ~= nil or reduced() then
		return
	end
	spinner = RunService.RenderStepped:Connect(function(dt: number)
		if reduced() then
			return
		end
		for _, view in views do
			local gradient = view.gradient
			if view.shine and gradient then
				gradient.Rotation = (gradient.Rotation + (view.spin or SPEC.ShineDegreesPerSecond) * dt) % 360
			end
		end
	end)
end

-- L-914 (BubblePaidTints) : recolore la copie d'une bulle payante selon Bubbles.Client.PaidTints. Rend le dégradé
-- recoloré et true s'il doit tourner (arc-en-ciel) ; nil si la copie n'a aucun UIGradient (rien n'est changé).
local function applyTint(button: Instance, tint: { Color: string?, Rainbow: { { Time: number, Hex: string } }? }): (UIGradient?, boolean)
	local found = button:FindFirstChild(FILL_NAME)
	local fill: UIGradient? = if found and found:IsA("UIGradient") then found else nil
	if fill == nil then
		for _, child in button:GetChildren() do
			if child:IsA("UIGradient") then
				fill = child
				break
			end
		end
	end
	if fill == nil then
		return nil, false
	end
	local rainbow = tint.Rainbow
	local hex = tint.Color
	if rainbow then
		local points = {}
		for _, point in rainbow do
			table.insert(points, ColorSequenceKeypoint.new(point.Time, Color3.fromHex(point.Hex)))
		end
		fill.Color = ColorSequence.new(points)
		fill.Rotation = SPEC.TintStartRotation
	elseif hex then
		local color = Color3.fromHex(hex)
		fill.Color = ColorSequence.new(
			color:Lerp(Color3.new(1, 1, 1), SPEC.TintLighten),
			color:Lerp(Color3.new(0, 0, 0), SPEC.TintDarken)
		)
	else
		return nil, false
	end
	local shineObject = button:FindFirstChild(SHINE_NAME, true)
	if shineObject and shineObject:IsA("GuiObject") then
		shineObject.Visible = false
	end
	return fill, rainbow ~= nil
end

local function destroyView(view: View)
	local t = view.tween
	if t then
		t:Cancel()
	end
	view.gui:Destroy()
end

-- L-703 (Features.BubbleSounds) : Bubble_PopBig à la place de Bubble_Pop à partir de ×Bubbles.BigFrom (joué tel quel) ;
-- Bubble_Pop avec une hauteur ±Sounds.PopJitter au hasard. Volume et vitesse de l'objet Sound de Clément : jamais
-- réécrits (la hauteur n'est que multipliée). Un Sound absent : le repli d'avant (Client.Sound), ou muet.
local popRandom = Random.new()

local function playPop(multiplier: number)
	local sound: Sound? = nil
	local jitter = 1
	if LiveFeatures.On("BubbleSounds") then
		local names = Bubbles.Sounds
		local name = BubbleSounds.PopName(multiplier, Bubbles.BigFrom, names.Pop, names.PopBig)
		sound = MarkerSounds.find(name)
		if sound ~= nil and name == names.Pop then
			jitter = BubbleSounds.Jitter(popRandom:NextNumber(), names.PopJitter)
		end
	end
	if sound == nil then
		sound = MarkerSounds.find(SPEC.Sound)
	end
	if sound then
		local played = MarkerSounds.playSound(sound, nil)
		if jitter ~= 1 then
			played.PlaybackSpeed = sound.PlaybackSpeed * jitter
		end
	end
end

-- La bulle part : prise (écrasement et son) ou expirée / retirée (petit gonflement puis rétrécissement).
local function leave(view: View, claimed: boolean)
	if views[view.id] == view then
		views[view.id] = nil
	end
	if view.phase == "Leaving" then
		return
	end
	view.phase = "Leaving"
	view.button.Active = false
	stopSpinnerIfIdle()
	if claimed then
		playPop(view.multiplier)
	end
	if reduced() then
		destroyView(view)
		return
	end
	if claimed then
		local t = tween(view.scale, SPEC.Squash, { Scale = 0 })
		playTween(view, t)
		t.Completed:Once(function()
			view.gui:Destroy()
		end)
		return
	end
	local grow = tween(view.scale, SPEC.Expire, { Scale = SPEC.Expire.To })
	playTween(view, grow)
	grow.Completed:Once(function(state: Enum.PlaybackState)
		if state ~= Enum.PlaybackState.Completed or view.gui.Parent == nil then
			return
		end
		local shrink = tween(view.scale, SPEC.Shrink, { Scale = 0 })
		view.tween = shrink
		shrink.Completed:Once(function()
			view.gui:Destroy()
		end)
	end)
end

local function claim(view: View)
	if view.phase ~= "Idle" or views[view.id] ~= view then
		return
	end
	if view.price ~= nil then
		-- 12/12 (BubblesPaid) : bulle payante : le serveur ouvre la fenêtre d'achat ; elle reste à l'écran (partie seulement
		-- au reçu, BubbleGone « Claimed »). Un petit rebond, au plus un envoi par Bubbles.PaidPromptGap s.
		local now = os.clock()
		if now - lastPaidClick < Bubbles.PaidPromptGap then
			return
		end
		lastPaidClick = now
		if net then
			net.Client.ClaimBubble:Fire(view.id)
		end
		if not reduced() then
			local grow = tween(view.scale, SPEC.Claim, { Scale = SPEC.Claim.To })
			playTween(view, grow)
			grow.Completed:Once(function(state: Enum.PlaybackState)
				if state == Enum.PlaybackState.Completed and view.phase == "Idle" then
					playTween(view, tween(view.scale, SPEC.Claim, { Scale = 1 }))
				end
			end)
		end
		return
	end
	view.phase = "Claiming"
	view.token += 1
	local token = view.token
	if not reduced() then
		playTween(view, tween(view.scale, SPEC.Claim, { Scale = SPEC.Claim.To }))
	end
	if net then
		net.Client.ClaimBubble:Fire(view.id)
	end
	task.delay(SPEC.ClaimTimeout, function()
		local phase: Phase = view.phase -- relu après le délai (l'ancien solveur garde l'affinage d'avant)
		if phase == "Claiming" and view.token == token and views[view.id] == view then
			-- Pas de réponse (refus de débit, appel perdu) : elle redevient cliquable.
			view.phase = "Idle"
			if reduced() then
				view.scale.Scale = 1
			else
				playTween(view, tween(view.scale, SPEC.Claim, { Scale = 1 }))
			end
		end
	end)
end

-- Shared/Gamepad à la manette avec GamepadSupport, sinon nil (absent : bancs à liste de modules fixe).
local function pad(): any
	local module = Shared:FindFirstChild("Gamepad")
	local ok, api = false, nil
	if module and module:IsA("ModuleScript") then
		ok, api = pcall(require, module :: any)
	end
	return if ok and type(api) == "table" and api.SupportOn() and api.IsActive() then api else nil
end

local padHintSaid = false
local function sayPadHint()
	local api = if padHintSaid then nil else pad()
	local step = localPlayer:GetAttribute("TutorialStep")
	if api == nil or (type(step) == "number" and step > 0) then
		return
	end
	local module = script.Parent:FindFirstChild("NotifyController")
	local ok, notify = false, nil
	if module and module:IsA("ModuleScript") then
		ok, notify = pcall(require, module :: any)
	end
	if ok and type(notify) == "table" then
		padHintSaid = true
		local settings = api.Config();
		(notify :: any).Show(string.format(settings.Texts.BubbleHint, api.KeyText(settings.BubblePop)), "Info")
	end
end

function BubbleController.PopBest(): boolean
	local best: View? = nil
	for _, view in views do
		if view.price == nil and view.phase == "Idle" and (best == nil or view.multiplier > (best :: View).multiplier) then
			best = view
		end
	end
	if best then
		claim(best)
	end
	return best ~= nil
end

local function onSpawn(id: string, multiplier: number, lifetime: number, price: number?)
	if not Bubbles.Enabled or views[id] ~= nil then
		return
	end
	local root = rootPart()
	if root == nil then
		return -- pas de perso : le serveur la fera expirer
	end
	-- 12/12 (BubblesPaid) : prix envoyé par le serveur = bulle payante (son modèle à elle, ou le repli doré).
	local paidPrice: number? = if type(price) == "number" and price > 0 then price else nil
	-- L-861 (Features.RobuxTierCards / RobuxTierCardsDev, lu à chaque bulle) : la bulle payante n'affiche plus son prix (le
	-- ×N reste ; le clic ouvre toujours la fenêtre d'achat de Roblox par le serveur). Coupé : le prix comme avant.
	local showPrice = not LiveFeatures.On("RobuxTierCards")
	local size = diameter()
	local shine = multiplier >= SPEC.ShineFrom
	local model = template(if paidPrice ~= nil then SPEC.PaidTemplate else SPEC.Template)
	local gui: BillboardGui
	if model then
		gui = model:Clone()
		if LiveFeatures.On("BubbleScreenSize") then
			gui.Size = UDim2.fromOffset(math.ceil(size * 1.5), math.ceil(size * 1.5)) -- L-456 point 2 : disque = 2/3 du BillboardGui
		end
		local label = gui:FindFirstChild(LABEL_NAME, true)
		if label and label:IsA("TextLabel") then
			label.Text = string.format(MULTIPLIER_TEXT, multiplier)
		end
		local shineObject = gui:FindFirstChild(SHINE_NAME, true)
		if shineObject and shineObject:IsA("GuiObject") then
			shineObject.Visible = shine
		end
		local priceLabel = if paidPrice ~= nil then gui:FindFirstChild(PRICE_NAME, true) else nil
		if priceLabel and priceLabel:IsA("TextLabel") then
			if showPrice then
				priceLabel.Text = string.format(SPEC.PriceText, paidPrice :: number)
			else
				-- L-861 : ni le prix ni son cadre (le parent de PriceLabel s'il n'est pas le bouton : pastille et icône Robux),
				-- sur cette copie seulement ; le modèle de Clément n'est pas touché.
				local holder = priceLabel.Parent
				if holder and holder ~= gui:FindFirstChild(BUTTON_NAME, true) and holder:IsA("GuiObject") then
					(holder :: GuiObject).Visible = false
				else
					priceLabel.Visible = false
				end
			end
		end
	else
		local wanted = if paidPrice ~= nil then SPEC.PaidTemplate else SPEC.Template
		FallbackSignal.Report(
			if paidPrice ~= nil then "TrainBubblePaid" else "TrainBubble",
			"billboard absent (ou pas un BillboardGui)",
			`ReplicatedStorage.Assets.UI.{wanted}`
		)
		gui = buildFallback(multiplier, size, shine, paidPrice, showPrice)
	end
	-- Lot G (L-935 point 11, Features.HudFixes1612) : plus de liseré jaune sur une bulle payante : les UIStroke jaunes de la copie
	-- (modèle de Clément ou repli doré) sont éteintes, les contours noirs des textes restent. Coupé : comme avant.
	if paidPrice ~= nil and LiveFeatures.On("HudFixes1612") then
		local spec = HudFixes.PaidBubble
		for _, descendant in gui:GetDescendants() do
			if descendant:IsA("UIStroke") then
				local hue, saturation = (descendant :: UIStroke).Color:ToHSV()
				if hue >= spec.HueMin and hue <= spec.HueMax and saturation >= spec.MinSaturation then
					(descendant :: UIStroke).Enabled = false
				end
			end
		end
	end
	local button = gui:FindFirstChild(BUTTON_NAME, true) :: GuiButton
	button.Active = true
	local scale: UIScale
	local existing = button:FindFirstChild(SCALE_NAME)
	if existing and existing:IsA("UIScale") then
		scale = existing
	else
		scale = Instance.new("UIScale")
		scale.Name = SCALE_NAME
		scale.Parent = button
	end

	-- L-914 (BubblePaidTints) : couleur de l'icône du ×N (sur la copie seulement). Coupé ou ×N absent : comme avant.
	local gradient: UIGradient? = if shine then shineGradient(button) else nil
	local spin: number? = nil
	local tint = if paidPrice ~= nil and LiveFeatures.On("BubblePaidTints") then SPEC.PaidTints[multiplier] else nil
	if tint then
		local fill, spins = applyTint(button, tint)
		if fill then
			shine = spins
			gradient = if spins then fill else nil
			spin = if spins then 360 / SPEC.TintSpinSeconds else nil
		end
	end

	local angle = pickAngle()
	gui.Adornee = root
	gui.StudsOffsetWorldSpace = offsetFor(angle)
	gui.AlwaysOnTop = true
	gui.Active = true
	gui.LightInfluence = 0
	gui.ResetOnSpawn = false

	local view: View = {
		id = id,
		multiplier = multiplier,
		gui = gui,
		button = button,
		scale = scale,
		gradient = gradient,
		shine = shine,
		angle = angle,
		phase = "Idle",
		token = 0,
		tween = nil,
		price = paidPrice,
		spin = spin,
	}
	views[id] = view
	button.Activated:Connect(function()
		claim(view)
	end)

	if reduced() then
		scale.Scale = 1
	else
		scale.Scale = SPEC.Appear.From
		playTween(view, tween(scale, SPEC.Appear, { Scale = 1 }))
	end
	gui.Parent = localPlayer:WaitForChild("PlayerGui")
	if view.shine and view.gradient then
		startSpinner()
	end
	if paidPrice == nil then
		sayPadHint()
	end

	-- Filet de sécurité : le serveur dit quand elle part ; sans nouvelles, elle part un peu après sa fin.
	task.delay(lifetime + 1, function()
		if views[id] == view then
			leave(view, false)
		end
	end)
end

local function onGone(id: string, reason: string, gain: number?)
	-- Vague 65 (a215) : le serveur annonce le gain juste avant la hausse de Speed ; GainController l'affiche alors
	-- « +X Speed » (gain unique), et plus « +X Speed/s ».
	local api = gains
	if reason == "Claimed" and type(gain) == "number" and gain > 0 and api then
		pcall(api.NoteBubble, gain)
	end
	local view = views[id]
	if view == nil then
		return
	end
	leave(view, reason == "Claimed")
end

-- Perso retiré (mort, réapparition) : tout part d'un coup ; le serveur retire aussi les bulles.
local function clearAll()
	for id, view in views do
		views[id] = nil
		destroyView(view)
	end
	stopSpinnerIfIdle()
end

function BubbleController.GetCount(): number
	local count = 0
	for _ in views do
		count += 1
	end
	return count
end

function BubbleController.Start()
	if not Bubbles.Enabled then
		return
	end
	-- Peut attendre que le serveur ait créé les remotes.
	net = require(Shared:WaitForChild("Net"):WaitForChild("Net") :: ModuleScript) :: any
	local gainModule = script.Parent:FindFirstChild("GainController")
	if gainModule and gainModule:IsA("ModuleScript") then
		local ok, api = pcall(require, gainModule)
		if ok and type(api) == "table" and type((api :: any).NoteBubble) == "function" then
			gains = api :: any
		end
	end
	net.Client.BubbleSpawn:Connect(onSpawn)
	net.Client.BubbleGone:Connect(onGone)
	localPlayer.CharacterRemoving:Connect(clearAll)
	pcall(function() -- faux Roblox d'un banc sans InputBegan : rien
		game:GetService("UserInputService").InputBegan:Connect(function(input: InputObject)
			if next(views) == nil then
				return
			end
			local api = pad()
			if api and input.KeyCode == api.Config().BubblePop and GuiService.SelectedObject == nil then
				BubbleController.PopBest()
			end
		end)
	end)
end

return BubbleController
