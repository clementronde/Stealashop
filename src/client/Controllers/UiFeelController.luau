--!strict
-- UiFeelController (client, liaison L-091 point 7) : les animations d'UI « qui donnent envie de
-- toucher », branchées sur tous les écrans de Clément, valeurs dans Config/UiMotion (tableau de
-- docs/claude/notes/ui-motion-skilltree.md).
--
-- Rôle :
--   - Boutons : chaque GuiButton des écrans UI_* du PlayerGui (copies de StarterGui, et ce que les
--     contrôleurs y clonent ensuite) reçoit Motion.Button : survol (Hover, calque Shade, son
--     UI_Hover), appui (Press), relâché (Release). Les boutons nommés dans UiMotion.Success.Buttons
--     (Buy, Equip, Claim, Confirm, Place, Equip Best…) font en plus Motion.Success à chaque clic,
--     comme dans le prototype de Clément (tools/clement/ui_feel_proto.luau) : le serveur peut encore
--     refuser l'achat, le bouton a déjà sauté. L-532, L-464 (Features.SuccessOnConfirm, Motion.SuccessMode) : un achat ou
--     une récompense attend la réponse du serveur (attribut du Player, ou fin de la fenêtre d'achat de Roblox) puis joue
--     Motion.Confirmed ; annulé ou refusé : rien. Laissés de côté : le Template caché d'une liste (et ce
--     qu'il contient ; ses copies, elles, sont branchées), un bouton à la racine d'un écran (Motion.Open
--     met déjà la racine à l'échelle) et un bouton aussi grand que son parent (calque de glisser), sauf dans les
--     écrans de UiMotion.Hover.FillParentScreens (a308, 22/11 : EquipButton des boutiques d'armes et d'auras).
--   - Cartes : un cadre avec un enfant HoverOutline (Index, inventaire, boutiques…) reçoit
--     Motion.HoverCard (et pas l'effet de bouton) ; ses boutons à lui (PLACE…) gardent le leur.
--   - a285 (21/11) : effets posés en attribut par Clément (Gleam, IconHover, Idle = Wiggle ou Fall) : chaque GuiObject
--     branché passe aussi par Controllers/UI/UiAttrFx (Features.UiAttrFx, Config/UiMotion.AttrFx).
--   - Sons d'UI : donne à Motion le moyen de les jouer (Shared/Anim/MarkerSounds, son 2D, rien s'il
--     manque dans ReplicatedStorage/Assets/Sounds : une ligne par son, en Studio).
--   - Poursuite (ChaseController.IsChased) : ChasePulse (la transparence des bords rouges de UI_Chase,
--     ScreenEdges et Vignette.Edge, bat en sinus) et ChaseFov (champ de vision de la caméra + Add). À
--     la fin, chaque transparence reprend sa valeur d'origine et la caméra son champ de vision.
--     RunBanner (L-092 3a) : entrée 0 → 1,18 → 1 par un UIScale passager (RunBanner.ScaleName),
--     puis il bat (+5 %) et penche (± 1,5°) au rythme des bords ; à la fin, UIScale détruit et
--     Rotation d'origine remise. Motion.KeepScale l'écarte de l'échelle de Motion.Open.
--     L-1045 (Clément 24/12, Features.TopBannerOrder, UI/TopSpace) : entrée jusqu'à RunBanner.TopPeak (bandeau tout en haut) ; à la
--     fin, bandeau et bords partent en fondu de RunBanner.FadeOut s, puis l'écran s'éteint (CloseChase, demandé par
--     ChaseController) et tout reprend la valeur de Clément. Un objet ramené coupe ce fondu : même place. Coupé : comme avant.
--   - Arrivée en zone safe (L-095 point 4, SafeFlash ; le remote BoxSecured du colis porté est retiré
--     en vague 52, seul ItemSecured reste) :
--     Heist_SafeFlash puis Heist_Escape ; champ de vision rendu d'un coup par la poursuite, + FovAdd puis
--     retour ; UI_Escape allumé : Flash de FlashFrom à 1, Banner de 0 à 1 (Back Out), Title de TitleFrom
--     à sa Rotation, BoxIcon (Image = ICON_BOX_<Rareté>, sinon ICON_BOX_<Tier>) et Subtitle l'un après l'autre ; au bout de Hold
--     s, Banner rapetisse, puis l'écran s'éteint et tout reprend la valeur de Clément. L'effet FX_Escape
--     aux pieds du joueur est à VfxController.Escape (vague 26), appelé d'ici.
--     Vague 46 (a154) : même effet pour un OBJET sorti d'un colis (remote ItemSecured d'UnboxService) :
--     BoxIcon = icône de l'objet (ICON_<ItemId>), sinon ICON_BOX_<Rareté> ; Title = SafeFlash.ItemTitle et
--     Subtitle = « <Rareté> <Nom> » le temps de l'écran, puis les textes de Clément reviennent.
--     a507 (L-407, bug) : un objet ne montre jamais une caisse. Son icône ICON_<ItemId> absente, BoxIcon est caché le
--     temps de l'écran (l'image de Clément y est une caisse), puis remis ; en Studio, la sortie dit quelle icône manque.
--     ICON_BOX_<Rareté> ne sert plus qu'à une arrivée sans objet (Escape(tier, rarity), test en Studio).
--     a465 (L-340 point 5) : avec la tension du braquage (Shared/HeistTension), Flash passe par les pas de
--     Config/HeistTension.Flash (0 → 0,6 → 1 en 0,35 s) au lieu de FlashFrom → 1 ; le reste ne change pas.
--   - Révélation d'un colis ouvert sur le rayon (vague 46, ShelfOpenController, chez l'ouvreur) :
--     RevealFlash, le même flash d'UI_Escape et le même zoom, sans la bannière (Banner à l'échelle 0 par un
--     UIScale passager), sans son ni FX_Escape. Une arrivée en cours garde sa bannière (seul le flash
--     repart) ; une arrivée qui suit une révélation la remplace. La caméra repart toujours du même champ
--     de vision de base : jamais bloquée en zoom.
-- Ce qui est touché, et rien d'autre : ce que fait Motion (UIScale passagers, Shade, HoverOutline, Icon
-- des cartes, tous remis ensuite), la transparence des bords de UI_Chase et RunBanner pendant la poursuite,
-- Camera.FieldOfView, et dans UI_Escape : Enabled, Flash.BackgroundTransparency, Title.Rotation, Title.Text
-- et Subtitle.Text (remis), BoxIcon.Image et BoxIcon.Visible (a507, remis). Aucun objet n'est laissé une fois l'animation finie.
-- a521 (28/11) : Card.Weight.Text (poids de l'objet, remis) ; Veil, Card et SecuredFx cachés pendant une révélation
-- (remis) ; Flash.BackgroundColor3 et Card.Visible avec Features.SafeLineFlash (L-465, remis) ; la carte de
-- Features.SecuredCardV2 (L-405) est à Escape/SecuredCard, arrêtée par resetEscape ; FX_Escape sans
-- Config/SecuredCard.EscapeSkip avec les feux d'artifice du monde (L-396).
--
-- API (client) :
--   UiFeelController.Escape(tier?, rarity?, itemId?)  joue l'arrivée en zone safe (aussi pour un test en Studio)
--   UiFeelController.RevealFlash()                    flash et zoom de la révélation, sans bannière
--   UiFeelController.GetEscapeState()                 { Count, Active, Escaping, Reveals, Kind } (banc)
--   UiFeelController.CloseChase(after) -> boolean     L-1045 : vrai, UI_Chase part en fondu, s'éteint, puis after()

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local UiMotion = require(Shared:WaitForChild("Config"):WaitForChild("UiMotion"))
local Settings = require(Shared:WaitForChild("Config"):WaitForChild("Settings"))
local Find = require(Shared:WaitForChild("Contract"):WaitForChild("Find"))
local Motion = require(script.Parent:WaitForChild("UI"):WaitForChild("Motion"))
-- a285 (21/11) : Gleam, IconHover et Idle (Wiggle, Fall) posés par Clément sur ses écrans (Features.UiAttrFx). Chargé
-- s'il est là (comme Appear dans Motion) : sans lui (bancs d'essai), aucun de ces effets, rien d'autre ne change.
type AttrFxApi = { Wire: (object: Instance) -> () }
local UiAttrFx: AttrFxApi = (function(): AttrFxApi
	local folder = script.Parent:FindFirstChild("UI")
	local module = if folder then folder:FindFirstChild("UiAttrFx") else nil
	if module ~= nil and module:IsA("ModuleScript") then
		local ok, result = pcall(require, module)
		if ok and type(result) == "table" then
			return result :: any
		end
	end
	return { Wire = function(_: Instance) end }
end)()

type ChaseApi = { IsChased: () -> boolean }
type Pulse = { object: Instance, property: string, base: number }

local SCREEN_PREFIX = "UI_" -- écrans de Clément (contrat 2.2)
local CHASE_SCREEN = "UI_Chase"
local TEMPLATE = "Template"

local SUCCESS: { [string]: boolean } = {}
for _, name in UiMotion.Success.Buttons do
	SUCCESS[name] = true
end
local function successSkipped(button: Instance): boolean
	for _, screen in UiMotion.Success.SkipScreens do
		if button:FindFirstAncestor(screen) ~= nil then
			return true
		end
	end
	return false
end

local PULSE = UiMotion.ChasePulse
local FOV = UiMotion.ChaseFov
local FOV_IN_INFO = TweenInfo.new(FOV.InTime, FOV.Style, FOV.Direction)
local FOV_OUT_INFO = TweenInfo.new(FOV.OutTime, FOV.Style, FOV.Direction)
local BANNER = UiMotion.RunBanner
local BANNER_IN_INFO = TweenInfo.new(BANNER.InTime, BANNER.Style, BANNER.Direction)
local BANNER_SETTLE_INFO = TweenInfo.new(BANNER.SettleTime, BANNER.Style, BANNER.Direction)
local PROTO_SETTLE = UiMotion.ProtoFidelity.RunSettle -- audit copie conforme 15/12
local PROTO_SETTLE_INFO = TweenInfo.new(PROTO_SETTLE.Time, PROTO_SETTLE.Style, PROTO_SETTLE.Direction)

local UiFeelController = {}

local localPlayer = Players.LocalPlayer
local chase: ChaseApi? = nil
local watched: { [Instance]: boolean } = setmetatable({}, { __mode = "k" }) :: any
local successWired: { [Instance]: boolean } = setmetatable({}, { __mode = "k" }) :: any
local chasing = false
local chaseStartedAt = 0
local pulses: { Pulse } = {}
local fovBase: number? = nil -- champ de vision d'avant la poursuite, remis à la fin
local fovTween: Tween? = nil
-- RunBanner pendant la poursuite (L-092 3a) : son UIScale passager, sa Rotation d'origine, et
-- `beating` une fois l'entrée finie.
-- proto : audit copie conforme 15/12 (Motion.ProtoFidelity, lu au début de la poursuite) : retour et inclinaison du
-- prototype (UiMotion.ProtoFidelity.RunSettle, RunTiltSpeed).
type Banner = { object: GuiObject, scale: UIScale?, rotation: number, tween: Tween?, beating: boolean, proto: boolean }
local banner: Banner? = nil

-- Arrivée en zone safe (SafeFlash, L-095 point 4) : l'écran UI_Escape en cours, ses tweens, ses UIScale
-- passagers, et les valeurs de Clément à remettre (Rotation de Title, transparence de Flash).
-- L-1057 (Features.MomentSounds) : Heist_Escape seul à l'arrivée en zone safe. Absent : comme avant.
local moments: any = (function(): any
	local module = Shared:FindFirstChild("MomentSounds")
	if module == nil or not module:IsA("ModuleScript") then
		return nil
	end
	local ok, result = pcall(require, module :: any)
	return if ok and type(result) == "table" then result else nil
end)()

local SAFE = UiMotion.SafeFlash
local SAFE_FLASH_INFO = TweenInfo.new(SAFE.FlashTime, SAFE.FlashStyle, Enum.EasingDirection.Out)
local SAFE_FOV_IN_INFO = TweenInfo.new(SAFE.FovInTime, SAFE.FovStyle, Enum.EasingDirection.Out)
local SAFE_FOV_OUT_INFO = TweenInfo.new(SAFE.FovOutTime, SAFE.FovStyle, Enum.EasingDirection.Out)
local SAFE_BANNER_INFO = TweenInfo.new(SAFE.BannerTime, SAFE.BannerStyle, Enum.EasingDirection.Out)
local SAFE_TITLE_INFO = TweenInfo.new(SAFE.TitleTime, SAFE.BannerStyle, Enum.EasingDirection.Out)
local SAFE_PARTS_INFO = TweenInfo.new(SAFE.PartsTime, SAFE.BannerStyle, Enum.EasingDirection.Out)
local SAFE_OUT_INFO = TweenInfo.new(SAFE.OutTime, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
-- Révélation d'un colis ouvert sur le rayon (vague 46) : le même flash et le même zoom, sans bannière.
local REVEAL = UiMotion.RevealFlash
local REVEAL_FLASH_INFO = TweenInfo.new(REVEAL.FlashTime, REVEAL.FlashStyle, Enum.EasingDirection.Out)
local REVEAL_FOV_IN_INFO = TweenInfo.new(REVEAL.FovInTime, REVEAL.FovStyle, Enum.EasingDirection.Out)
local REVEAL_FOV_OUT_INFO = TweenInfo.new(REVEAL.FovOutTime, REVEAL.FovStyle, Enum.EasingDirection.Out)
type Escape = {
	screen: ScreenGui,
	kind: string, -- "Escape" (arrivée, avec bannière) ou "Reveal" (flash seul)
	tweens: { Tween },
	scales: { UIScale },
	rotations: { [GuiObject]: number },
	transparencies: { [GuiObject]: number },
	texts: { [TextLabel]: string },
	visibles: { [GuiObject]: boolean },
	images: { [Instance]: string }, -- vague 51 (a165) : Image de Clément sur BoxIcon, remise par resetEscape
	colors: { [GuiObject]: Color3 }, -- a521 (L-465) : BackgroundColor3 de Clément sur Flash, remise par resetEscape
}
local escape: Escape? = nil
local escaping = false -- champ de vision de l'arrivée en zone safe en cours
local escapes = 0
local reveals = 0
local escapeMissingSaid = false
local IS_STUDIO = RunService:IsStudio()

local function sibling(name: string): any
	local module = script.Parent:FindFirstChild(name)
	if module == nil or not module:IsA("ModuleScript") then
		return nil
	end
	local ok, result = pcall(require, module)
	return if ok and type(result) == "table" then result else nil
end

------------------------------------------------------------------------------
-- Boutons et cartes
------------------------------------------------------------------------------

-- `inst` est le Template caché d'une liste, ou dedans.
local function inTemplate(inst: Instance): boolean
	local current: Instance? = inst
	while current ~= nil and not current:IsA("LayerCollector") do
		if current.Name == TEMPLATE then
			return true
		end
		current = current.Parent
	end
	return false
end

local function fillsParent(object: GuiObject): boolean
	local size = object.Size
	return size.X.Scale >= 1 and size.Y.Scale >= 1
end

-- a308 (Cantin, 22/11) : un bouton aussi grand que son parent est branché quand même dans les écrans de
-- Config/UiMotion.Hover.FillParentScreens (EquipButton des boutiques d'armes et d'auras).
local function fillAllowed(object: GuiObject): boolean
	for _, screen in UiMotion.Hover.FillParentScreens do
		if object:FindFirstAncestor(screen) ~= nil then
			return true
		end
	end
	return false
end

-- L-532, L-464 : boutons cliqués qui attendent la réponse du serveur, du plus ancien au plus récent (il répond dans l'ordre).
-- patterns = nil : achat en Robux (la fenêtre de Roblox peut rester ouverte longtemps ; une seule à la fois).
type Ask = { button: GuiButton, at: number, patterns: { string }? }
local asks: { Ask } = {}

local function patternsOf(button: GuiButton): { string }?
	for screen, buttons in UiMotion.SuccessOnConfirm.Attributes do
		local patterns = buttons[button.Name]
		if patterns ~= nil and button:FindFirstAncestor(screen) ~= nil then
			return patterns
		end
	end
	return nil
end

local function ask(button: GuiButton)
	local patterns = patternsOf(button)
	for index = #asks, 1, -1 do
		if asks[index].button == button or (patterns == nil and asks[index].patterns == nil) then
			table.remove(asks, index)
		end
	end
	table.insert(asks, { button = button, at = os.clock(), patterns = patterns })
end

-- Attribut `name` du joueur changé par le serveur : la plus ancienne demande qui l'attend est acceptée.
local function onAttribute(name: string)
	if #asks == 0 then
		return
	end
	local value = localPlayer:GetAttribute(name)
	if value == nil or value == false or value == "" then
		return -- remise à zéro (jour suivant…), pas une réponse
	end
	local now = os.clock()
	for index = #asks, 1, -1 do
		if asks[index].patterns ~= nil and now - asks[index].at > UiMotion.SuccessOnConfirm.Wait then
			table.remove(asks, index)
		end
	end
	for index, entry in asks do
		local patterns = entry.patterns
		if patterns ~= nil then
			for _, pattern in patterns do
				if string.find(name, pattern) ~= nil then
					table.remove(asks, index)
					Motion.Confirmed(entry.button)
					return
				end
			end
		end
	end
end

-- Refus du serveur (son UI_Deny du message) : la plus ancienne demande d'argent du jeu est oubliée.
local function onDenied()
	for index, entry in asks do
		if entry.patterns ~= nil then
			table.remove(asks, index)
			return
		end
	end
end

-- Fenêtre d'achat de Roblox fermée : achetée, le bouton joue sa réussite ; annulée, il est oublié.
local function onPromptFinished(purchased: boolean)
	for index, entry in asks do
		if entry.patterns == nil then
			table.remove(asks, index)
			if purchased then
				Motion.Confirmed(entry.button)
			end
			return
		end
	end
end

local function wire(inst: Instance)
	if inst.Parent == nil or not inst:IsA("GuiObject") or inTemplate(inst) then
		return
	end
	local object = inst :: GuiObject
	UiAttrFx.Wire(object) -- a285 : sans attribut Gleam, IconHover ni Idle, rien
	-- Vague 59 (L-182) : un cadre qui n'est pas un bouton et porte Hover = Pop est aussi une carte ; a278 (L-272) : Grow aussi.
	local hover = object:GetAttribute("Hover")
	if object:FindFirstChild(UiMotion.HoverCard.Outline) ~= nil
		or (not object:IsA("GuiButton") and (hover == "Pop" or hover == "Grow")) then
		Motion.HoverCard(object)
		return
	end
	if not object:IsA("GuiButton") then
		return
	end
	local parent = object.Parent
	if parent == nil or parent:IsA("LayerCollector") or (fillsParent(object) and not fillAllowed(object)) then
		return
	end
	local button = object :: GuiButton
	Motion.Button(button)
	if SUCCESS[button.Name] and not successWired[button] and not successSkipped(button) then
		successWired[button] = true
		Motion.Activated(button):Connect(function()
			local mode = Motion.SuccessMode(button)
			if mode == "Click" then
				Motion.Success(button)
			elseif mode == "Server" then
				ask(button)
			end
		end)
	end
end

-- Un écran de Clément : ce qu'il contient, puis ce qui y arrive (copies des contrôleurs). Le
-- branchement attend la fin de l'image : une copie renommée juste après son arrivée n'est plus
-- « Template ».
local function watchScreen(screen: Instance)
	if watched[screen] or not screen:IsA("LayerCollector") or string.sub(screen.Name, 1, #SCREEN_PREFIX) ~= SCREEN_PREFIX then
		return
	end
	watched[screen] = true
	if screen.Name == CHASE_SCREEN then
		-- RunBanner s'anime à part (L-092 3a) : Motion.Open ne le met pas à l'échelle.
		local runBanner = screen:FindFirstChild(BANNER.Name, true)
		if runBanner and runBanner:IsA("GuiObject") then
			Motion.KeepScale(runBanner)
		end
	end
	screen.DescendantAdded:Connect(function(descendant: Instance)
		task.defer(wire, descendant)
	end)
	for _, descendant in screen:GetDescendants() do
		wire(descendant)
	end
end

------------------------------------------------------------------------------
-- Poursuite : bords qui battent (ChasePulse) et champ de vision (ChaseFov)
------------------------------------------------------------------------------

local function addPulse(object: Instance, property: string)
	table.insert(pulses, { object = object, property = property, base = (object :: any)[property] })
end

local function collectPulses()
	table.clear(pulses)
	local gui = localPlayer:FindFirstChildOfClass("PlayerGui")
	local screen = if gui then gui:FindFirstChild(CHASE_SCREEN) else nil
	if screen == nil then
		return
	end
	for _, path in PULSE.Targets do
		local target = Find.path(screen, path)
		if target and target:IsA("GuiObject") then
			if target:IsA("ImageLabel") or target:IsA("ImageButton") then
				addPulse(target, "ImageTransparency")
			else
				-- Un cadre : ses images, sinon son propre fond.
				local images = 0
				for _, child in target:GetDescendants() do
					if child:IsA("ImageLabel") or child:IsA("ImageButton") then
						addPulse(child, "ImageTransparency")
						images += 1
					end
				end
				if images == 0 then
					-- Un cadre transparent (ScreenEdges, plein écran) n'est qu'un conteneur : ce sont ses
					-- bandes (Left, Right, Bottom) qui battent, sinon tout l'écran se voile de gris.
					if (target :: GuiObject).BackgroundTransparency < 1 then
						addPulse(target, "BackgroundTransparency")
					else
						for _, child in target:GetChildren() do
							if child:IsA("GuiObject") and child.BackgroundTransparency < 1 then
								addPulse(child, "BackgroundTransparency")
							end
						end
					end
				end
			end
		end
	end
end

local function restorePulses()
	for _, pulse in pulses do
		if pulse.object.Parent ~= nil then
			(pulse.object :: any)[pulse.property] = pulse.base
		end
	end
	table.clear(pulses)
end

local function tweenFov(goal: number, info: TweenInfo, finish: (() -> ())?)
	local camera = Workspace.CurrentCamera
	if camera == nil then
		return
	end
	local previous = fovTween
	if previous then
		previous:Cancel()
	end
	local tween = TweenService:Create(camera, info, { FieldOfView = goal })
	fovTween = tween
	tween.Completed:Connect(function(state: Enum.PlaybackState)
		if state == Enum.PlaybackState.Completed and fovTween == tween then
			fovTween = nil
			if finish then
				finish()
			end
		end
	end)
	tween:Play()
end

-- Un module de Controllers/UI ; absent (bancs à liste de modules fixe) : nil.
local function uiModule(name: string): any
	local folder = script.Parent:FindFirstChild("UI")
	local module = if folder then folder:FindFirstChild(name) else nil
	local ok, result = pcall(function(): any
		return (require :: any)(module)
	end)
	return if ok and type(result) == "table" then result else nil
end

-- L-1045 : un seul bandeau tout en haut de l'écran (Features.TopBannerOrder).
local function topOrder(): boolean
	local space = uiModule("TopSpace")
	return space ~= nil and space.OrderOn() == true
end

-- RunBanner (L-092 3a) : entrée 0 → Peak → 1 par son UIScale passager, puis battement et
-- inclinaison au rythme des bords (step). Un UIScale qui n'est pas le sien (Clément) : pas d'échelle.
local function startBanner()
	local gui = localPlayer:FindFirstChildOfClass("PlayerGui")
	local screen = if gui then gui:FindFirstChild(CHASE_SCREEN) else nil
	local found = if screen then screen:FindFirstChild(BANNER.Name, true) else nil
	if found == nil or not found:IsA("GuiObject") then
		return
	end
	local object = found :: GuiObject
	Motion.KeepScale(object)
	local proto = Motion.ProtoFidelity()
	local state: Banner = { object = object, scale = nil, rotation = object.Rotation, tween = nil, beating = false, proto = proto }
	banner = state
	if object:FindFirstChildOfClass("UIScale") ~= nil then
		state.beating = true
		return
	end
	local scale = Instance.new("UIScale")
	scale.Name = BANNER.ScaleName
	scale.Scale = 0
	scale.Parent = object
	Motion.Center(object, scale) -- L-1025 : grossit et bat autour de son centre
	state.scale = scale
	local enter = TweenService:Create(scale, BANNER_IN_INFO, { Scale = if topOrder() then BANNER.TopPeak else BANNER.Peak })
	state.tween = enter
	enter.Completed:Connect(function(playback: Enum.PlaybackState)
		if playback ~= Enum.PlaybackState.Completed or banner ~= state then
			return
		end
		-- Audit copie conforme 15/12 : retour en Quad Out (feel2_proto.luau l. 871) ; coupé : Back Out, comme avant.
		local settle = TweenService:Create(scale, if proto then PROTO_SETTLE_INFO else BANNER_SETTLE_INFO, { Scale = 1 })
		state.tween = settle
		settle.Completed:Connect(function(settled: Enum.PlaybackState)
			if settled == Enum.PlaybackState.Completed and banner == state then
				state.tween = nil
				state.beating = true
			end
		end)
		settle:Play()
	end)
	enter:Play()
end

-- Fin de la poursuite : UIScale détruit, Rotation d'origine remise.
local function stopBanner()
	local state = banner
	if state == nil then
		return
	end
	banner = nil
	local tween = state.tween
	if tween then
		tween:Cancel()
	end
	local scale = state.scale
	if scale then
		scale:Destroy()
		Motion.Uncenter(state.object, scale)
	end
	if state.object.Parent ~= nil then
		state.object.Rotation = state.rotation
	end
end

-- Battement (+Beat quand les bords sont le plus visibles) et inclinaison (± Tilt degrés).
local function beatBanner(elapsed: number)
	local state = banner
	if state == nil or not state.beating or state.object.Parent == nil then
		return
	end
	local phase = 2 * math.pi * PULSE.Rate * elapsed
	local scale = state.scale
	if scale then
		scale.Scale = 1 + BANNER.Beat * (0.5 - 0.5 * math.sin(phase))
	end
	-- Audit copie conforme 15/12 : inclinaison à sin(t × 14), sans lien avec les bords (feel2_proto.luau l. 916).
	local tilt = if state.proto then math.sin(elapsed * UiMotion.ProtoFidelity.RunTiltSpeed) else math.sin(phase)
	state.object.Rotation = state.rotation + BANNER.Tilt * tilt
end

-- L-1045 : sortie de RUN! et des bords en fondu.
type ChaseFade = { screen: ScreenGui, parts: { Pulse }, tweens: { Tween }, closing: boolean, after: (() -> ())? }
local chaseFade: ChaseFade? = nil

-- Fin du fondu : écran éteint si `off`, puis tout comme Clément l'a fait.
local function endChaseFade(off: boolean)
	local state = chaseFade
	if state == nil then
		return
	end
	chaseFade = nil
	for _, tween in state.tweens do
		tween:Cancel()
	end
	if off and state.screen.Parent ~= nil then
		local mask = uiModule("HudMask")
		if mask then
			mask.SetShown(state.screen, false) -- masqué entre-temps (capture) : il ne revient pas avec le HUD
		else
			state.screen.Enabled = false
		end
	end
	for _, part in state.parts do
		if part.object.Parent ~= nil then
			(part.object :: any)[part.property] = part.base
		end
	end
	stopBanner()
	if state.after then
		state.after()
	end
end

-- Commence le fondu si RUN! est à l'écran ; faux : coupé, pas de bandeau, ou animations réduites (sortie d'avant).
local function startChaseFade(): boolean
	local gui = localPlayer:FindFirstChildOfClass("PlayerGui")
	local screen = if gui then gui:FindFirstChild(CHASE_SCREEN) else nil
	if banner == nil or not topOrder() or Motion.IsReduced() or screen == nil or not screen:IsA("ScreenGui") or not screen.Enabled then
		return false
	end
	local state: ChaseFade = { screen = screen, parts = {}, tweens = {}, closing = false, after = nil }
	local info = TweenInfo.new(BANNER.FadeOut, Enum.EasingStyle.Linear)
	local function fade(object: Instance, property: string)
		local base = (object :: any)[property]
		for _, pulse in pulses do
			if pulse.object == object and pulse.property == property then
				base = pulse.base -- un bord qui bat : la valeur de Clément
			end
		end
		if (object :: any)[property] < 1 then
			table.insert(state.parts, { object = object, property = property, base = base })
			table.insert(state.tweens, TweenService:Create(object, info, { [property] = 1 }))
		end
	end
	for _, object in screen:GetDescendants() do
		if object:IsA("UIStroke") then
			fade(object, "Transparency")
		elseif object:IsA("GuiObject") then
			fade(object, "BackgroundTransparency")
			if object:IsA("ImageLabel") then
				fade(object, "ImageTransparency")
			elseif object:IsA("TextLabel") then
				fade(object, "TextTransparency")
				fade(object, "TextStrokeTransparency")
			end
		end
	end
	table.clear(pulses)
	chaseFade = state
	for _, tween in state.tweens do
		tween:Play()
	end
	if escape ~= nil and (escape :: Escape).kind == "Escape" then
		endChaseFade(true) -- l'objet ramené est déjà là, à la même place
		return true
	end
	task.delay(BANNER.FadeOut, function()
		if chaseFade == state then
			endChaseFade(state.closing)
		end
	end)
	return true
end

function UiFeelController.CloseChase(after: () -> ()): boolean
	local state = if chaseFade ~= nil or startChaseFade() then chaseFade else nil
	if state then
		state.closing, state.after = true, after
	end
	return state ~= nil
end

local function startChase()
	endChaseFade(false) -- L-1045 : repéré de nouveau pendant le fondu
	chaseStartedAt = os.clock()
	collectPulses()
	startBanner()
	escaping = false -- une nouvelle poursuite reprend la caméra
	local camera = Workspace.CurrentCamera
	-- VISUAL EFFECTS sur OFF (L-095, vague 24) : pas de ChaseFov, la caméra garde son champ de vision.
	-- SettingsFix (Cantin 06/12) : FOV EFFECTS sur OFF (Settings.Flag, vrai par défaut et interrupteur coupé), pareil.
	if camera and not Settings.VfxReduced(localPlayer) and Settings.Flag(localPlayer, "Fov") then
		if fovBase == nil then
			-- Vague 74 (a257) : pendant le retour du champ de vision après l'ouverture du colis, sa valeur d'arrivée
			-- (attribut posé par Reveal/Unbox), pas la valeur en cours de fondu.
			local pending = camera:GetAttribute("UnboxFovBase")
			fovBase = if type(pending) == "number" then pending else camera.FieldOfView
		end
		tweenFov((fovBase :: number) + FOV.Add, FOV_IN_INFO, nil)
	end
end

local function stopChase()
	if chaseFade == nil and not startChaseFade() then
		restorePulses()
		stopBanner()
	end
	local base = fovBase
	if base and not escaping then -- arrivée en zone safe en cours : elle rend elle-même le champ de vision
		tweenFov(base, FOV_OUT_INFO, function()
			fovBase = nil
		end)
	end
end

------------------------------------------------------------------------------
-- Arrivée en zone safe avec un colis (SafeFlash, L-095 point 4) : UI_Escape, sons, champ de vision
------------------------------------------------------------------------------

-- Champ de vision : depuis le champ de vision actuel (vague 51, plus d'à-coup vers 70), + FovAdd en FovInTime et
-- retour en FovOutTime. Vague 46 : la révélation passe ici avec ses réglages (RevealFlash) ; un 2e appel
-- pendant le 1er repart du même champ de vision de base (fovBase), et une poursuite encore en cours à la
-- fin retrouve son ChaseFov.
local function escapeFov(add: number?, inInfo: TweenInfo?, outInfo: TweenInfo?)
	local camera = Workspace.CurrentCamera
	if camera == nil or not Settings.Flag(localPlayer, "Fov") then -- SettingsFix : FOV EFFECTS sur OFF, caméra laissée
		return
	end
	local base = fovBase or camera.FieldOfView
	fovBase = base
	local previous = fovTween
	if previous then
		fovTween = nil
		previous:Cancel()
	end
	-- Vague 51 (a165) : le zoom part du champ de vision actuel (poursuite, 2e colis), sans le remettre à la
	-- base d'un coup ; le retour se fait toujours vers la base.
	escaping = true
	tweenFov(base + (add or SAFE.FovAdd), inInfo or SAFE_FOV_IN_INFO, function()
		tweenFov(base, outInfo or SAFE_FOV_OUT_INFO, function()
			escaping = false
			if not chasing then
				fovBase = nil
			elseif not Settings.VfxReduced(localPlayer) and Settings.Flag(localPlayer, "Fov") then
				tweenFov(base + FOV.Add, FOV_IN_INFO, nil)
			end
		end)
	end)
end

-- a521 : modules chargés s'ils sont là (bancs sans eux : rien de nouveau). Escape/SecuredCard (L-405, carte
-- spectaculaire), Shared/SecuredTier (interrupteurs), Shared/ItemWeight (poids de Card.Weight), Config/SecuredCard.
local optionalModules: { [string]: any } = {}
local function optionalModule(key: string, find: () -> Instance?): any
	local known = optionalModules[key]
	if known == nil then
		known = false
		local ok, module = pcall(find)
		if ok and module ~= nil and module:IsA("ModuleScript") then
			local okRequire, result = pcall(require, module)
			if okRequire and type(result) == "table" then
				known = result
			end
		end
		optionalModules[key] = known
	end
	return if known == false then nil else known
end
local function securedCard(): any
	return optionalModule("SecuredCard", function(): Instance?
		local folder = script.Parent:FindFirstChild("Escape")
		return if folder then folder:FindFirstChild("SecuredCard") else nil
	end)
end
-- L-999 : bandeau d'un objet ramené d'un magasin PNJ (Escape/SecuredBanner, Features.SecuredBanner).
local function securedBanner(): any
	return optionalModule("SecuredBanner", function(): Instance?
		local folder = script.Parent:FindFirstChild("Escape")
		return if folder then folder:FindFirstChild("SecuredBanner") else nil
	end)
end
local function securedTier(): any
	return optionalModule("SecuredTier", function(): Instance?
		return Shared:FindFirstChild("SecuredTier")
	end)
end
local function securedSettings(): any
	return optionalModule("SecuredCardConfig", function(): Instance?
		return Shared:WaitForChild("Config"):FindFirstChild("SecuredCard")
	end)
end
local function itemWeight(): any
	return optionalModule("ItemWeight", function(): Instance?
		return Shared:FindFirstChild("ItemWeight")
	end)
end
-- Interrupteur `name` (Features[name] partout, ou Features[name .. "Dev"] dans le jeu DEV) ; false sans SecuredTier.
local function switchOn(name: string): boolean
	local tier = securedTier()
	if tier == nil then
		return false
	end
	local ok, on = pcall(tier.On, name)
	return ok and on == true
end

-- Remet UI_Escape comme Clément l'a fait : UIScale passagers détruits, Rotation de Title et
-- transparence de Flash d'origine.
local function resetEscape()
	local state = escape
	escape = nil
	if state == nil then
		return
	end
	for _, tween in state.tweens do
		tween:Cancel()
	end
	for _, scale in state.scales do
		local object = scale.Parent
		scale:Destroy()
		if object and object:IsA("GuiObject") then
			Motion.Uncenter(object, scale)
		end
	end
	for object, rotation in state.rotations do
		if object.Parent ~= nil then
			object.Rotation = rotation
		end
	end
	for object, transparency in state.transparencies do
		if object.Parent ~= nil then
			object.BackgroundTransparency = transparency
		end
	end
	for label, text in state.texts do
		if label.Parent ~= nil then
			label.Text = text
		end
	end
	for object, visible in state.visibles do
		if object.Parent ~= nil then
			object.Visible = visible
		end
	end
	for object, image in state.images do
		if object.Parent ~= nil then
			(object :: any).Image = image
		end
	end
	for object, color in state.colors do
		if object.Parent ~= nil then
			object.BackgroundColor3 = color
		end
	end
	local card = securedCard()
	if card then
		card.Stop()
	end
	local secured = securedBanner()
	if secured then
		secured.Stop()
	end
end

-- Texte passager (objet ramené) : celui de Clément est gardé et remis par resetEscape.
local function escapeText(state: Escape, object: Instance?, text: string?)
	if text == nil or object == nil or not object:IsA("TextLabel") then
		return
	end
	local label = object :: TextLabel
	if state.texts[label] == nil then
		state.texts[label] = label.Text
	end
	label.Text = text
end

local function escapePlay(state: Escape, tween: Tween)
	table.insert(state.tweens, tween)
	tween:Play()
end

-- UIScale passager à `value` (rien si l'objet a déjà un UIScale, celui de Clément).
local function escapeScale(state: Escape, object: GuiObject, value: number): UIScale?
	if object:FindFirstChildOfClass("UIScale") ~= nil then
		return nil
	end
	local scale = Instance.new("UIScale")
	scale.Name = SAFE.ScaleName
	scale.Scale = value
	scale.Parent = object
	Motion.Center(object, scale) -- L-1025
	table.insert(state.scales, scale)
	return scale
end

-- Icône de BoxIcon : celle de l'objet (ICON_<ItemId>, vague 46) s'il y en a un, sinon ICON_BOX_<Rareté>
-- (L-097 point 3), sinon ICON_BOX_<Tier>.
-- a507 (L-407, bug : « on voit pas l'icon de l'item mais la box ») : un objet (itemId) ne prend plus jamais l'icône
-- d'un colis. Son icône absente : nil, et le 2e résultat (true) dit de cacher BoxIcon. Les icônes de colis restent
-- pour une arrivée sans objet.
local missingSaid: { [string]: boolean } = {}
local function boxIcon(tier: string?, rarity: string?, itemId: string?): (string?, boolean)
	local isItem = type(itemId) == "string" and itemId ~= ""
	local ok, texture = pcall(function()
		local Icons = require(Shared:WaitForChild("Contract"):WaitForChild("Icons")) :: any
		if isItem then
			return Icons.get(itemId)
		end
		local byRarity = if type(rarity) == "string" and rarity ~= "" then Icons.get(SAFE.BoxIconPrefix .. rarity) else nil
		local byTier = if type(tier) == "string" and tier ~= "" then Icons.get(SAFE.BoxIconPrefix .. tier) else nil
		return byRarity or byTier
	end)
	local found = if ok and type(texture) == "string" and texture ~= "" then texture else nil
	if found == nil and isItem and IS_STUDIO then
		local id = itemId :: string
		if not missingSaid[id] then
			missingSaid[id] = true
			print(`[UiFeel] icône ICON_{id} absente d'Assets/Icons : BoxIcon caché sur UI_Escape (pas de caisse, L-407)`)
		end
	end
	return found, found == nil and isItem
end

-- Objet du catalogue (vague 46) : sa rareté et « <Rareté> <Nom> » (SafeFlash.ItemSubtitle) ; nil s'il est inconnu.
local function itemInfo(itemId: string?): (string?, string?)
	if type(itemId) ~= "string" or itemId == "" then
		return nil, nil
	end
	local ok, rarity, text = pcall(function(): (string?, string?)
		local Config = Shared:WaitForChild("Config")
		local Items = require(Config:WaitForChild("Items")) :: any
		local Rarities = require(Config:WaitForChild("Rarities")) :: any
		local def = Items.ById[itemId]
		if def == nil then
			return nil, nil
		end
		local rarityDef = Rarities.ById[def.Rarity]
		local rarityName = if rarityDef then rarityDef.DisplayName else def.Rarity
		return def.Rarity, string.format(SAFE.ItemSubtitle, tostring(rarityName), tostring(def.DisplayName))
	end)
	if not ok then
		return nil, nil
	end
	return rarity, text
end

local function findEscapeScreen(): ScreenGui?
	local gui = localPlayer:FindFirstChildOfClass("PlayerGui")
	local found = if gui then gui:FindFirstChild(SAFE.Screen) else nil
	if found == nil or not found:IsA("ScreenGui") then
		if IS_STUDIO and not escapeMissingSaid then
			escapeMissingSaid = true
			print(`[UiFeel] {SAFE.Screen} absent du PlayerGui : arrivée en zone safe sans écran (sons et caméra seulement)`)
		end
		return nil
	end
	return found :: ScreenGui
end

local function newEscape(screen: ScreenGui, kind: string): Escape
	resetEscape()
	local state: Escape =
		{ screen = screen, kind = kind, tweens = {}, scales = {}, rotations = {}, transparencies = {}, texts = {}, visibles = {}, images = {}, colors = {} }
	escape = state
	screen.Enabled = true
	return state
end

-- Flash : de `from` à 1 ; la transparence de Clément est gardée une seule fois par écran.
-- Le Flash de l'écran, ou nil : absent, ou FLASHING LIGHTS sur OFF (Clément, 25/12, L-432) : il reste invisible.
local function flashOf(state: Escape): GuiObject?
	local flash = Find.path(state.screen, "Flash")
	if flash == nil or not flash:IsA("GuiObject") then
		return nil
	end
	local object = flash :: GuiObject
	if Settings.Flag(localPlayer, "Flash") then
		return object
	end
	if state.transparencies[object] == nil then
		state.transparencies[object] = object.BackgroundTransparency
	end
	object.BackgroundTransparency = 1
	return nil
end

local function escapeFlash(state: Escape, from: number, info: TweenInfo)
	local flash = flashOf(state)
	if flash then
		if state.transparencies[flash] == nil then
			state.transparencies[flash] = flash.BackgroundTransparency
		end
		flash.BackgroundTransparency = from
		escapePlay(state, TweenService:Create(flash, info, { BackgroundTransparency = 1 }))
	end
end

-- a465 (L-340 point 5) : avec la tension du braquage (Shared/HeistTension), le flash d'arrivée passe par les pas de
-- Config/HeistTension.Flash (0 → 0,6 → 1 en 0,35 s ; couleur de Clément, jaune). Rend false si la tension est coupée ou
-- absente (bancs sans elle) : le flash d'avant est joué.
local tensionApi: any = false -- false = pas encore cherché ; nil = absent
local function tensionModules(): any
	if tensionApi == false then
		tensionApi = nil
		local switchModule = Shared:FindFirstChild("HeistTension")
		local configModule = Shared:WaitForChild("Config"):FindFirstChild("HeistTension")
		local folder = script.Parent:FindFirstChild("Tension")
		local pathModule = if folder then folder:FindFirstChild("Path") else nil
		if
			switchModule and switchModule:IsA("ModuleScript")
			and configModule and configModule:IsA("ModuleScript")
			and pathModule and pathModule:IsA("ModuleScript")
		then
			local okS, switch = pcall(require, switchModule)
			local okC, config = pcall(require, configModule)
			local okP, path = pcall(require, pathModule)
			if okS and okC and okP and type(switch) == "table" and type(config) == "table" and type(path) == "table" then
				tensionApi = { Switch = switch, Config = config, Path = path }
			end
		end
	end
	return tensionApi
end

local function tensionFlash(state: Escape): boolean
	local api = tensionModules()
	if api == nil then
		return false
	end
	local ok, on = pcall(api.Switch.Enabled)
	if not ok or on ~= true then
		return false
	end
	local flash = flashOf(state)
	if flash == nil then
		return true -- pas de Flash livré : rien, comme avant
	end
	local spec = api.Config.Flash
	local style = (Enum.EasingStyle :: any)[spec.Style] or Enum.EasingStyle.Quad
	local start, steps = api.Path.FlashSteps(spec.Keys, spec.Times)
	if state.transparencies[flash] == nil then
		state.transparencies[flash] = flash.BackgroundTransparency
	end
	flash.BackgroundTransparency = start
	local function play(index: number)
		local step = steps[index]
		if step == nil or escape ~= state then
			return
		end
		local tween = TweenService:Create(flash, TweenInfo.new(step.Time, style, Enum.EasingDirection.Out), {
			BackgroundTransparency = step.To,
		})
		tween.Completed:Once(function(playbackState: Enum.PlaybackState)
			if playbackState == Enum.PlaybackState.Completed then
				play(index + 1)
			end
		end)
		escapePlay(state, tween)
	end
	play(1)
	return true
end

-- Éteint l'écran au bout de `delay` s s'il montre toujours `state`.
local function closeEscapeLater(state: Escape, delay: number)
	task.delay(delay, function()
		if escape ~= state then
			return
		end
		resetEscape()
		if state.screen.Parent ~= nil then
			-- 23/12 (ScreenFixes2212) : éteint aussi pour HudMask, sinon un masque en cours le rendrait en partant.
			local ok = pcall(function()
				local HudMask = require((script.Parent :: any).UI.HudMask) :: any
				assert(HudMask.FixesOn())
				HudMask.SetShown(state.screen, false)
			end)
			if not ok then
				state.screen.Enabled = false
			end
		end
	end)
end

-- a521 (L-465) : couleur de la rareté `rarityId` (Config/Rarities, Color ; Secret : la 1re de RainbowColors) ; nil sinon.
local function rarityColor(rarityId: string?): Color3?
	if type(rarityId) ~= "string" then
		return nil
	end
	local ok, color = pcall(function(): Color3?
		local Rarities = require(Shared:WaitForChild("Config"):WaitForChild("Rarities")) :: any
		local def = Rarities.ById[rarityId]
		if def == nil then
			return nil
		end
		local rainbow = def.RainbowColors
		if type(rainbow) == "table" and typeof(rainbow[1]) == "Color3" then
			return rainbow[1]
		end
		return if typeof(def.Color) == "Color3" then def.Color else nil
	end)
	return if ok then color else nil
end

-- a521 (L-465, Features.SafeLineFlash) : Flash plein à `color` sur Hold s (2 images), puis vers 1 en Time s Quad Out ;
-- Card cachée CardDelay s. Couleur et transparence de Clément remises par resetEscape. Rend false sans réglages.
local function lineFlash(state: Escape, color: Color3): boolean
	local settings = securedSettings()
	local spec = if settings then settings.LineFlash else nil
	if type(spec) ~= "table" then
		return false
	end
	local flash = flashOf(state)
	if flash then
		local object = flash
		if state.transparencies[object] == nil then
			state.transparencies[object] = object.BackgroundTransparency
		end
		if not state.colors[object] then
			state.colors[object] = object.BackgroundColor3
		end
		object.BackgroundColor3 = color
		object.BackgroundTransparency = 0
		local info = TweenInfo.new(spec.Time, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
		task.delay(spec.Hold, function()
			if escape == state and object.Parent ~= nil then
				escapePlay(state, TweenService:Create(object, info, { BackgroundTransparency = 1 }))
			end
		end)
	end
	local card = Find.path(state.screen, "Card")
	if card and card:IsA("GuiObject") then
		local object = card :: GuiObject
		if state.visibles[object] == nil then
			state.visibles[object] = object.Visible
		end
		local shown = state.visibles[object]
		object.Visible = false
		task.delay(spec.CardDelay, function()
			if escape == state and object.Parent ~= nil then
				object.Visible = shown
			end
		end)
	end
	return true
end

type Secured = { Income: number?, Weight: number?, Lucky: boolean?, From: string? }

-- L-999 (Features.SecuredBanner, lu à chaque arrivée) : objet ramené d'un magasin PNJ (From = "Store", dit par le serveur) et
-- bandeau de Clément présent : il est rempli et joué, et l'ancien écran est caché. Faux : l'ancien écran, comme avant.
local function playBanner(screen: ScreenGui, itemId: string?, secured: Secured?): boolean
	if secured == nil or secured.From ~= "Store" or type(itemId) ~= "string" or not switchOn("SecuredBanner") then
		return false
	end
	local module = securedBanner()
	if module == nil then
		return false
	end
	local ok, played = pcall(module.Play, screen, { ItemId = itemId, Income = secured.Income })
	if not ok then
		module.Stop()
		warn(`[UiFeel] bandeau SecuredBanner en erreur, ancien écran : {played}`)
	end
	return ok and played == true
end

local function escapeScreen(tier: string?, rarity: string?, itemId: string?, secured: Secured?)
	local screen = findEscapeScreen()
	if screen == nil then
		return
	end
	endChaseFade(true) -- L-1045 : l'objet ramené prend la place de RUN!, qui s'en va
	local state = newEscape(screen, "Escape")
	local win = sibling("TheftScreensController") -- L-1002 : « YOU STOLE IT! » (UI_StealWin) à la place de la carte
	local bannered = (win ~= nil and win.CoverEscape(screen, itemId, secured)) or playBanner(screen, itemId, secured) -- L-999 : avant lineFlash, qui rend Card comme il la trouve (cachée)
	-- Objet ramené (vague 46) : Title et Subtitle passagers, remis par resetEscape.
	local itemRarity, itemText = itemInfo(itemId)
	local lineColor = if itemRarity and switchOn("SafeLineFlash") then rarityColor(itemRarity) else nil
	-- a521 (L-465) : flash à la couleur de la rareté, à la place des deux flashs d'avant.
	local lined = lineColor ~= nil and lineFlash(state, lineColor)
	if not lined and not tensionFlash(state) then -- a465 (L-340) : 0 → 0,6 → 1 avec la tension
		escapeFlash(state, SAFE.FlashFrom, SAFE_FLASH_INFO)
	end
	if bannered then
		task.delay(UiMotion.SecuredBanner.Hold, function()
			if escape == state then
				securedBanner().Leave()
				closeEscapeLater(state, UiMotion.SecuredBanner.Out.Time)
			end
		end)
		return
	end
	-- a521 (bug du Play du lot 1) : Card.Weight = le poids de l'objet ramené (3e argument d'ItemSecured,
	-- Shared/ItemWeight.Format), vide sans poids ; le texte de Clément est remis par resetEscape, comme Subtitle.
	if type(itemId) == "string" and itemId ~= "" then
		local weight = if secured then secured.Weight else nil
		local weightModule = itemWeight()
		local text = ""
		if type(weight) == "number" and weightModule then
			local ok, formatted = pcall(weightModule.Format, weight)
			if ok and type(formatted) == "string" then
				text = formatted
			end
		end
		escapeText(state, Find.path(screen, "Card.Weight"), text)
	end
	local foundBanner = Find.path(screen, "Banner")
	local banner: GuiObject? = if foundBanner and foundBanner:IsA("GuiObject") then foundBanner :: GuiObject else nil
	local bannerScale = if banner then escapeScale(state, banner, 0) else nil
	if bannerScale then
		local scale: UIScale = bannerScale
		task.delay(SAFE.BannerDelay, function()
			if escape == state then
				escapePlay(state, TweenService:Create(scale, SAFE_BANNER_INFO, { Scale = 1 }))
			end
		end)
	end
	if banner then
		local title = Find.path(banner, "Title")
		if title and title:IsA("GuiObject") then
			state.rotations[title] = title.Rotation
			local goal = title.Rotation
			title.Rotation = SAFE.TitleFrom
			escapePlay(state, TweenService:Create(title, SAFE_TITLE_INFO, { Rotation = goal }))
		end
		if itemText then
			escapeText(state, title, SAFE.ItemTitle)
			escapeText(state, Find.path(banner, "Subtitle"), itemText)
		end
		local icon = Find.path(banner, "BoxIcon")
		local texture, hide = boxIcon(tier, itemRarity or rarity, itemId)
		if texture and icon and (icon:IsA("ImageLabel") or icon:IsA("ImageButton")) then
			if state.images[icon] == nil then
				state.images[icon] = (icon :: any).Image
			end
			(icon :: any).Image = texture
		elseif hide and icon and icon:IsA("GuiObject") then
			-- a507 (L-407) : objet sans icône livrée, jamais la caisse de Clément ; Visible remis par resetEscape.
			local object = icon :: GuiObject
			if state.visibles[object] == nil then
				state.visibles[object] = object.Visible
			end
			object.Visible = false
		end
		if itemText and icon and icon:IsA("GuiObject") and switchOn("SecuredCardV2") then
			-- a521 (L-405) : la carte montre l'objet, la bannière ne remontre plus BoxIcon ; Visible remis par resetEscape.
			local object = icon :: GuiObject
			if state.visibles[object] == nil then
				state.visibles[object] = object.Visible
			end
			object.Visible = false
		end
		for rank, name in SAFE.Parts do
			local part = Find.path(banner, name)
			local partScale = if part and part:IsA("GuiObject") then escapeScale(state, part :: GuiObject, 0) else nil
			if partScale then
				local scale: UIScale = partScale
				task.delay(SAFE.PartsDelay + rank * SAFE.PartsGap, function()
					if escape == state then
						escapePlay(state, TweenService:Create(scale, SAFE_PARTS_INFO, { Scale = 1 }))
					end
				end)
			end
		end
	end
	-- a521 (L-405, Features.SecuredCardV2) : l'objet en 3D, le sunburst par palier, TierScale et RarityTag.
	if itemText then
		local card = securedCard()
		if card then
			local ok, err = pcall(card.Play, screen, {
				ItemId = itemId,
				Income = if secured then secured.Income else nil,
				Lucky = if secured then secured.Lucky else nil,
			})
			if not ok and IS_STUDIO then
				print(`[UiFeel] carte ITEM SECURED (SecuredCard) en erreur : {err}`)
			end
		end
	end

	task.delay(SAFE.Hold, function()
		if escape ~= state then
			return
		end
		if bannerScale then
			escapePlay(state, TweenService:Create(bannerScale, SAFE_OUT_INFO, { Scale = 0 }))
		end
		closeEscapeLater(state, SAFE.OutTime)
	end)
end

-- L'arrivée en zone safe : sons (Heist_SafeFlash, puis Heist_Escape SoundGap s après), champ de
-- vision, écran UI_Escape (Flash, puis Banner, Title, BoxIcon, Subtitle), FX_Escape. `itemId` (vague 46,
-- remote ItemSecured) : objet ramené, son icône et son nom. `secured` (a521) : { Income, Weight, Lucky } du serveur
-- (arguments d'ItemSecured ; L-999 : et From, "Store" ou "Player") : poids de Card.Weight, palier de la carte (Escape/SecuredCard).
function UiFeelController.Escape(tier: string?, rarity: string?, itemId: string?, secured: Secured?)
	escapes += 1
	-- a521 (L-465, Features.SafeLineFlash) : le son d'arrivée part LineFlash.SoundDelay s après le flash.
	local settings = securedSettings()
	local soundDelay = if settings and type(itemId) == "string" and switchOn("SafeLineFlash") then settings.LineFlash.SoundDelay else 0
	-- L-1057 : l'éclair aigu d'avant ne double plus Heist_Escape (les sons d'avant le dernier se taisent si le dernier est posé).
	local alone = moments ~= nil and moments.Has(SAFE.Sounds[#SAFE.Sounds])
	for rank, name in SAFE.Sounds do
		if alone and rank < #SAFE.Sounds then
			continue
		end
		if rank == 1 and soundDelay <= 0 then
			Motion.PlaySound(name)
		else
			task.delay(soundDelay + (rank - 1) * SAFE.SoundGap, function()
				Motion.PlaySound(name)
			end)
		end
	end
	escapeFov()
	escapeScreen(tier, rarity, itemId, secured)
	-- Confettis, étoiles et anneau de FX_Escape aux pieds du joueur (vague 26, VfxController). a521 (L-396 a) : avec les
	-- feux d'artifice du monde (Features.SecuredFireworks ou SecuredFireworksDev), ni Confetti ni Stars
	-- (Config/SecuredCard.EscapeSkip) ; l'anneau au sol reste.
	local vfx = sibling("VfxController")
	if vfx and type(vfx.Escape) == "function" then
		local skip = if settings and switchOn("SecuredFireworks") then settings.EscapeSkip else nil
		task.spawn(vfx.Escape, skip)
	end
end

-- Révélation d'un colis ouvert (vague 46, ShelfOpenController, chez l'ouvreur) : flash d'UI_Escape et zoom,
-- sans bannière, sans son ni FX_Escape. Une arrivée en cours garde son écran : seul le flash repart.
function UiFeelController.RevealFlash()
	reveals += 1
	escapeFov(REVEAL.FovAdd, REVEAL_FOV_IN_INFO, REVEAL_FOV_OUT_INFO)
	local current = escape
	if current and current.kind == "Escape" then
		escapeFlash(current, REVEAL.FlashFrom, REVEAL_FLASH_INFO)
		return
	end
	local screen = findEscapeScreen()
	if screen == nil then
		return
	end
	local state = newEscape(screen, "Reveal")
	local banner = Find.path(screen, "Banner")
	if banner and banner:IsA("GuiObject") and escapeScale(state, banner :: GuiObject, 0) == nil then
		-- Banner a déjà un UIScale (celui de Clément) : caché le temps du flash, remis par resetEscape.
		local object = banner :: GuiObject
		state.visibles[object] = object.Visible
		object.Visible = false
	end
	-- a521 (bug) : le voile, la carte ITEM SECURED (textes de maquette) et ses effets de Clément, visibles dans Studio,
	-- ne passent plus avec le flash d'une révélation ; remis par resetEscape.
	for _, name in { "Veil", "Card", "SecuredFx" } do
		local part = Find.path(screen, name)
		if part and part:IsA("GuiObject") then
			local object = part :: GuiObject
			state.visibles[object] = object.Visible
			object.Visible = false
		end
	end
	escapeFlash(state, REVEAL.FlashFrom, REVEAL_FLASH_INFO)
	closeEscapeLater(state, REVEAL.FlashTime)
end

-- Arrivées en zone safe et révélations jouées depuis le démarrage, et l'écran en cours (banc, barre de commande).
function UiFeelController.GetEscapeState(): { Count: number, Active: boolean, Escaping: boolean, Reveals: number, Kind: string? }
	local current = escape
	return {
		Count = escapes,
		Active = current ~= nil,
		Escaping = escaping,
		Reveals = reveals,
		Kind = if current then current.kind else nil,
	}
end

local function step()
	local api = chase
	local now = api ~= nil and api.IsChased()
	if now ~= chasing then
		chasing = now
		if now then
			startChase()
		else
			stopChase()
		end
	end
	if not chasing then
		return
	end
	beatBanner(os.clock() - chaseStartedAt)
	if #pulses == 0 then
		return
	end
	local wave = 0.5 + 0.5 * math.sin(2 * math.pi * PULSE.Rate * (os.clock() - chaseStartedAt))
	local value = PULSE.Min + (PULSE.Max - PULSE.Min) * wave
	for _, pulse in pulses do
		if pulse.object.Parent ~= nil then
			(pulse.object :: any)[pulse.property] = value
		end
	end
end

------------------------------------------------------------------------------

function UiFeelController.Start()
	local ok, markerSounds = pcall(function()
		return require(Shared:WaitForChild("Anim"):WaitForChild("MarkerSounds")) :: any
	end)
	if ok and type(markerSounds) == "table" then
		Motion.SetSoundPlayer(function(name: string): boolean
			-- son 2D, pour le joueur local seulement ; vague 59 : true s'il a joué (Motion.Click)
			if name == UiMotion.Sounds.Deny then
				onDenied() -- L-532, L-464
			end
			return markerSounds.play(name, nil) ~= nil
		end)
	end
	-- L-532, L-464 : réponses attendues par les boutons d'achat (pcall : signaux absents d'un faux Roblox de banc).
	pcall(function()
		localPlayer.AttributeChanged:Connect(onAttribute)
	end)
	pcall(function()
		local MarketplaceService = game:GetService("MarketplaceService")
		MarketplaceService.PromptProductPurchaseFinished:Connect(function(userId: number, _productId: number, isPurchased: boolean)
			if userId == localPlayer.UserId then
				onPromptFinished(isPurchased)
			end
		end)
		MarketplaceService.PromptGamePassPurchaseFinished:Connect(function(player: Player, _passId: number, wasPurchased: boolean)
			if player == localPlayer then
				onPromptFinished(wasPurchased)
			end
		end)
	end)
	chase = sibling("ChaseController")
	RunService.Heartbeat:Connect(step)
	-- Vague 46 : objet sorti d'un colis, mis à l'abri en zone safe (UnboxService, remote ItemSecured) ;
	-- aussi un objet volé déposé chez soi (PvPService, a158). Vague 52 (a170) : le remote BoxSecured (colis
	-- porté) est retiré. Un arbre sans ItemSecured : rien.
	task.spawn(function()
		local wired = pcall(function()
			local Net = require(Shared:WaitForChild("Net"):WaitForChild("Net")) :: any
			Net.Client.ItemSecured:Connect(function(itemId: string, income: number?, weight: number?, lucky: boolean?, from: string?)
				-- a521 : revenu, poids et coup de chance du serveur (Net/Definitions), lus s'ils sont du bon type.
				local function finite(value: any): number?
					return if type(value) == "number" and value == value and value >= 0 and value < math.huge then value else nil
				end
				UiFeelController.Escape(nil, nil, itemId, { Income = finite(income), Weight = finite(weight), Lucky = lucky == true, From = from })
			end)
		end)
		if not wired and IS_STUDIO then
			print("[UiFeel] remote ItemSecured absent : pas d'arrivée en zone safe (UI_Escape)")
		end
	end)

	local playerGui = localPlayer:WaitForChild("PlayerGui")
	playerGui.ChildAdded:Connect(watchScreen)
	for _, child in playerGui:GetChildren() do
		watchScreen(child)
	end
end

return UiFeelController
