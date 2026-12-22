--!strict
-- WitnessController (client, liaison L-111) : la bulle des témoins, BB_Witness de Clément (« ? » qui se
-- remplit, puis « ! » pendant l'appel). Animations d'UI T.50 à T.52 de
-- docs/claude/notes/ui-motion-skilltree.md ; valeurs : Config/Witness.
--
-- Le serveur décide de tout (WitnessService) et n'écrit que quatre attributs sur chaque témoin (tag et
-- attributs : Shared/WitnessGauge). Ici, à chaque image et seulement pour les témoins qui ne se baladent
-- pas : une copie de ReplicatedStorage/Assets/UI/BB_Witness, rangée dans le PlayerGui, accrochée à
-- l'Attachment WitnessHead du témoin (sinon sa Head, sinon son HumanoidRootPart). La copie est créée quand
-- le témoin se met à regarder et détruite quand il reprend sa balade.
--   - « ? » (T.50 WitnessFill) : Mark visible, Alert caché ; Mark.Fill.Size Y = le remplissage (0 à 1, du
--     bas vers le haut) ; Fill.FillMark.TextColor3 jaune, orange dès 50 %, rouge dès 80 % ; à chaque
--     changement de couleur, Mark saute de 1,1 à 1 en 0,15 s (Back Out). Si Clément a taillé FillMark en
--     Scale dans Fill, sa hauteur est compensée (÷ le remplissage) pour que le « ? » ne s'écrase pas.
--   - « ! » (T.51 WitnessAlert) : Mark caché, Alert visible : 0 → 1,3 en 0,12 s (Back Out), puis 1 en
--     0,1 s (Quad Out) ; tremblement de ± 8°, 4 allers-retours en 0,3 s.
--   - pendant l'appel (T.52 WitnessCall) : Alert bat de 1 à 1,12 deux fois par seconde ; Alert.PhoneIcon
--     sonne (± 12° autour de −12°, 6 fois par seconde), jusqu'à la fin de l'appel.
-- Les effets d'échelle passent par un UIScale Witness.Motion.ScaleName créé sur Mark et Alert de la copie ;
-- un cadre qui a déjà un UIScale de Clément n'est pas mis à l'échelle. Rien n'est changé dans le gabarit
-- de Clément, rien n'est envoyé au serveur. BB_Witness absent : pas de bulle (une ligne en Studio).
-- L-616 (StoreStealth) : sur un vigile de ronde, chaque joueur voit sa propre jauge (attributs suffixés de son UserId).
-- L-602 (Features.GuardAlert, côté serveur) : même bulle sur le vigile de ronde en alerte (tag WitnessGauge.GuardTag,
-- mêmes attributs) : BB_GuardAlert de Clément s'il est livré (WitnessGauge.GuardBillboard), sinon BB_Witness sans son
-- PhoneIcon ; accrochée à l'Attachment GuardAlertHead du vigile, sinon comme un témoin.
-- Cantin 06/12 (Features.GuardNoticeTrot, lu à chaque pas : Shared/LiveFeatures) : le « ? » d'un vigile de ronde n'est
-- montré à ce joueur qu'à partir du moment où le vigile le remarque (sa jauge monte), en sautant (T.50) ; sa jauge
-- revenue à zéro, il disparaît. Coupé : « ? » vide dès qu'un joueur est dans le magasin, comme avant.
-- Cantin 07/12 (Features.GuardStateReadable, avec StoreStealth ; Config/Guards.Readable ; lu à chaque pas) : le « ? » d'un
-- vigile de ronde dit à CE joueur l'état que le serveur a posé pour lui (attribut GuardSign_<UserId> de Guard/Readable,
-- Shared/WitnessGauge.SignAttributes) ; seule la copie de la bulle est animée, le gabarit de Clément ne change pas :
--   Seen       le « ? » sursaute (SeenPopFrom → 1 en SeenPopTime s) et se remplit comme avant ;
--   Searching  le plein est caché, le « ? » passe en contour (Mark.Outline de Clément s'il le livre ; sinon Mark.Back en
--              texte transparent avec son UIStroke, ou un UIStroke du code) et bat lentement (PulseRate, PulseTo, PulseFade) ;
--   GaveUp     le contour s'efface en FadeTime s, puis la bulle est retirée ;
--   Chase      « ! », inchangé ; sans état : pas de bulle pour ce joueur.
-- Le « ? » du vigile garde MinPixels pixels de haut au moins (copie agrandie de loin, MaxGrow au plus). Son de détection :
-- à chaque hausse de GuardCue_<UserId> (le serveur tient le réarmement), Readable.Sound (sinon SoundFallback) est joué
-- chez ce joueur, en 2D, à SoundVolume. Coupé : la règle du 06/12 ci-dessus, exactement.
--
-- Cantin 08/12 (Features.GuardSignsV2, avec StoreStealth ; Config/Guards.Signs ; lu à chaque pas) : les signes du vigile de
-- ronde chez CE joueur suivent l'état posé par le serveur (GuardSign_<UserId>, Guard/StoreRun) :
--   Calm     loupe (Cantin 08/12 : « quand le vigile ne fait rien, il est en train de chercher s'il n'y a pas quelqu'un […]
--            une petite icône de loupe au-dessus de sa tête ») : l'élément Signs.SearchName de la bulle de Clément s'il le
--            livre, sinon une version de secours du code (TextLabel Signs.SearchText, Signs.CalmColor, à la place et à la
--            taille de Mark) ; Mark et Alert cachés : il ne l'a pas vu ;
--   Spotted  « ! » (Alert, T.51 puis T.52) : il l'a vu et court pour l'attraper ;
--   Lost     « ? » rouge (FillMark en Signs.LostColor) plein, qui se vide d'après GuardLostAt_<UserId> (heure du serveur)
--            et GuardLostFor (durée) : il le cherche ; vide : perdu, il reprend sa ronde (Calm) ;
--   sans état : pas de bulle. Coupé : les signes d'avant (GuardStateReadable ou la jauge), exactement.
--
-- Flash des photos (L-172, Clément : « le flash part du téléphone ») : à chaque hausse de l'attribut WitnessFlash
-- d'un témoin (écrit par WitnessService). Une fois par témoin, les enfants de l'Attachment Flash de
-- ReplicatedStorage/Assets/FX/FX_Witness_Flash (PointLight Light, ParticleEmitter Glare, Glint, Specks) sont copiés,
-- chez ce joueur seulement, dans l'Attachment FlashPoint du Handle de ACC_Temoin_Telephone : le flash suit le
-- téléphone pendant TakePhoto. À chaque flash : Emit(EmitCount) de chaque ParticleEmitter, Light allumée
-- LightTime s ; jamais deux à moins de Duration s. Vague 60 (a196) : Photo.Bursts émissions par flash (V0 2). La Part Root du modèle ne sert pas. Sans FlashPoint : un
-- Attachment du code dans le Handle, posé Photo.Forward stud devant le témoin ; sans téléphone : à la
-- RightHand. FX_Witness_Flash ou son Attachment Flash absent : pas de flash (une ligne en Studio).
--
-- API (client, pour un test dans Studio) :
--   WitnessController.GetState() -> { { Witness, State, Fill, Bubble } }
--   WitnessController.GetFlashes() -> (flashs joués, témoins équipés du flash)   L-172
--   WitnessController.PlayFlash(model) ; WitnessController.ReleaseFlash(model)   a221 : la foule (WitnessCrowdController)
--   WitnessController.GetCues() -> number   Cantin 07/12 : sons de détection joués chez ce joueur

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Witness = require(Shared:WaitForChild("Config"):WaitForChild("Witness"))
local WitnessGauge = require(Shared:WaitForChild("WitnessGauge"))
-- Cantin 06/12 (Features.GuardNoticeTrot) : lu par Shared/LiveFeatures ; absent (faux arbres des bancs plus anciens) : coupé.
local LiveFeatures = (function(): any
	local found, module = pcall(function(): any
		return Shared:FindFirstChild("LiveFeatures")
	end)
	if not found or module == nil then
		return nil
	end
	local ok, result = pcall(require, module :: any)
	return if ok and type(result) == "table" then result else nil
end)()
-- F-048 (Features.FallbackSignal) : repli signalé en DEV ; absent (faux arbres des bancs) : rien.
local FallbackSignal: any = (function(): any
	local module = Shared:FindFirstChild("FallbackSignal")
	local ok, result = pcall(function(): any
		return if module then (require :: any)(module) else nil
	end)
	return if ok and type(result) == "table" then result else nil
end)()

export type State = {
	Witness: Model,
	State: string, -- "Stroll", "Watch" ou "Call" (WitnessGauge.State)
	Fill: number,
	Bubble: BillboardGui?,
	Sign: string?, -- Cantin 07/12 : l'état posé pour ce joueur sur un vigile de ronde ("Seen", "Searching", "GaveUp", "Chase")
}

-- La copie de BB_Witness d'un témoin et ce que le code y règle.
type Bubble = {
	gui: BillboardGui,
	mark: GuiObject?,
	fill: GuiObject?,
	fillMark: GuiObject?,
	fillMarkSize: UDim2?, -- taille d'origine de FillMark (compensée s'il est taillé en Scale)
	alert: GuiObject?,
	alertRotation: number,
	phone: GuiObject?,
	phoneRotation: number,
	markScale: UIScale?,
	alertScale: UIScale?,
	stage: number, -- rang de la couleur affichée ; 0 = pas encore
	popAt: number, -- début du saut de Mark (os.clock) ; 0 = aucun
	popFrom: number, -- échelle de départ du saut en cours (T.50 : Motion.StagePopFrom ; détection : Readable.SeenPopFrom)
	popTime: number, -- sa durée (s)
	-- Cantin 07/12 (Features.GuardStateReadable) : état lisible du vigile de ronde, chez ce joueur.
	sign: string?, -- dernier état montré (GuardSign_<UserId>) ; nil : la bulle d'avant
	signAt: number, -- os.clock de son arrivée chez ce joueur
	back: GuiObject?, -- Mark.Back : le « ? » de fond
	backText: number, -- sa TextTransparency d'origine (texte)
	backImage: number, -- son ImageTransparency d'origine (image)
	outline: GuiObject?, -- Mark.Outline de Clément (facultatif) : le « ? » en contour
	outlineBase: number, -- sa transparence d'origine (texte ou image)
	stroke: UIStroke?, -- contour de Mark.Back : celui de Clément, sinon celui du code (posé à la première recherche)
	strokeMade: boolean, -- UIStroke du code
	strokeBase: number, -- transparence d'origine du UIStroke de Clément
	strokeEnabled: boolean, -- son Enabled d'origine
	baseSize: UDim2, -- taille d'origine de la copie
	grown: number, -- agrandissement en cours (taille mini à l'écran) ; 1 = taille d'origine
	-- Cantin 08/12 (Features.GuardSignsV2) :
	v2Sign: string?, -- dernier signe montré (Calm, Spotted, Lost) ; nil : pas de signe V2
	v2At: number, -- os.clock de son arrivée
	v2Tint: boolean, -- Mark.Back teinté en gris (Calm)
	v2BackColor: Color3?, -- couleur d'origine de Mark.Back
	search: GuiObject?, -- Cantin 08/12 : la loupe (Signs.SearchName de Clément, sinon celle du code)
}

-- Les copies du flash dans le téléphone d'un témoin (L-172).
type FlashRig = {
	point: Attachment, -- FlashPoint de Clément, ou l'Attachment du code
	moved: boolean, -- Attachment du code au Handle : replacé devant le témoin à chaque flash
	made: { Instance }, -- ce que le code a créé (détruit avec le témoin)
	light: Light?,
	emitters: { ParticleEmitter },
	lastAt: number, -- os.clock du dernier flash
}

local MOTION = Witness.Motion
local PHOTO = Witness.Photo
local IS_STUDIO = RunService:IsStudio()
local NOTICE_SWITCH = "GuardNoticeTrot" -- Cantin 06/12 (Guard/Notice, côté serveur) : le « ? » du vigile n'apparaît qu'au joueur remarqué
local READABLE_SWITCH = "GuardStateReadable" -- Cantin 07/12 (Guard/Readable, côté serveur) : l'état du vigile lu par joueur
local STEALTH_SWITCH = "StoreStealth" -- les états par joueur demandent le braquage sous surveillance (une jauge par joueur)
local SIGNS_SWITCH = "GuardSignsV2" -- Cantin 08/12 : « ? » gris, « ! », « ? » rouge qui se vide (Guard/StoreRun côté serveur)
local STROKE_NAME = "GuardSignOutline" -- UIStroke du code sur Mark.Back de la copie (contour du « ? »)
local FADE_SHRINK = 0.15 -- GaveUp : le contour rétrécit de cette part pendant son fondu
-- Cantin 07/12 : Config/Guards.Readable ; absent (faux arbres des bancs plus anciens) : coupé.
local READABLE: any = (function(): any
	local config = Shared:FindFirstChild("Config")
	local module = if config then config:FindFirstChild("Guards") else nil
	if module == nil then
		return nil
	end
	local ok, result = pcall(require, module :: any)
	return if ok and type(result) == "table" then (result :: any).Readable else nil
end)()

-- Cantin 08/12 : Config/Guards.Signs ; absent : coupé.
local SIGNS: any = (function(): any
	local config = Shared:FindFirstChild("Config")
	local module = if config then config:FindFirstChild("Guards") else nil
	if module == nil then
		return nil
	end
	local ok, result = pcall(require, module :: any)
	return if ok and type(result) == "table" then (result :: any).Signs else nil
end)()

local WitnessController = {}

local localPlayer = Players.LocalPlayer
local tracked: { [Model]: boolean } = {} -- témoins présents chez ce joueur (tag WitnessGauge.Tag)
local bubbles: { [Model]: Bubble } = {}
local said: { [string]: boolean } = {}
local flashLinks: { [Model]: RBXScriptConnection } = {} -- L-172 : écoute de WitnessFlash
local flashRigs: { [Model]: FlashRig } = {}
local flashTotal = 0 -- flashs joués (pour un test)
local cueLinks: { [Model]: RBXScriptConnection } = {} -- Cantin 07/12 : écoute de GuardCue_<UserId> (son de détection)
local cueTotal = 0 -- sons de détection joués (pour un test)

local function sayOnce(key: string, message: string)
	if IS_STUDIO and not said[key] then
		said[key] = true
		print(`[Witness] {message}`)
	end
end

local function ease(alpha: number, style: Enum.EasingStyle): number
	return TweenService:GetValue(math.clamp(alpha, 0, 1), style, Enum.EasingDirection.Out)
end

local function guiChild(parent: Instance?, name: string): GuiObject?
	local found = if parent then parent:FindFirstChild(name, true) else nil
	return if found and found:IsA("GuiObject") then found :: GuiObject else nil
end

-- L-602 : vigile de ronde en alerte (tag WitnessGauge.GuardTag, posé par Guard/DayAlert côté serveur).
local function isGuard(model: Model): boolean
	return CollectionService:HasTag(model, WitnessGauge.GuardTag)
end

-- L-616 : le « ? » d'un vigile de ronde montre la jauge de CE joueur (Shared/WitnessGauge.read, viewer).
local function viewerId(): number?
	return if localPlayer then localPlayer.UserId else nil
end

-- Cantin 06/12 (Features.GuardNoticeTrot) : la jauge de CE joueur sur ce vigile est-elle en train de monter (il le voit) ?
local function rising(model: Model): boolean
	local id = viewerId()
	if id == nil then
		return false
	end
	local _, rateName = WitnessGauge.PlayerAttributes(id)
	local rate = model:GetAttribute(rateName)
	return type(rate) == "number" and rate > 0
end

local function template(guard: boolean?): BillboardGui?
	local current: Instance? = ReplicatedStorage
	for _, segment in Witness.BillboardFolder do
		current = if current then current:FindFirstChild(segment) else nil
	end
	-- L-602 : BB_GuardAlert de Clément pour le vigile, s'il est livré ; sinon la bulle des témoins.
	local own = if guard and current then current:FindFirstChild(WitnessGauge.GuardBillboard) else nil
	if own and own:IsA("BillboardGui") then
		return own :: BillboardGui
	end
	local found = if current then current:FindFirstChild(Witness.Billboard) else nil
	if found and found:IsA("BillboardGui") then
		return found :: BillboardGui
	end
	sayOnce("template", `{Witness.Billboard} absent de ReplicatedStorage.Assets.UI : pas de bulle sur les témoins (L-111)`)
	return nil
end

-- Où accrocher la bulle : l'Attachment WitnessHead (vigile : GuardAlertHead d'abord), sinon la Head, sinon le
-- HumanoidRootPart.
local function adorneeOf(model: Model): Instance?
	local own = if isGuard(model) then model:FindFirstChild(WitnessGauge.GuardHeadAttachment, true) else nil
	if own and own:IsA("Attachment") then
		return own
	end
	local head = model:FindFirstChild(Witness.HeadAttachment, true)
	if head and head:IsA("Attachment") then
		return head
	end
	for _, name in { "Head", "HumanoidRootPart" } do
		local part = model:FindFirstChild(name)
		if part and part:IsA("BasePart") then
			return part
		end
	end
	return nil
end

-- UIScale du code sur ce cadre de la copie ; nil si Clément y a déjà posé le sien (on n'y touche pas).
local function scaleFor(object: GuiObject?): UIScale?
	if object == nil or object:FindFirstChildOfClass("UIScale") then
		return nil
	end
	local scale = Instance.new("UIScale")
	scale.Name = MOTION.ScaleName
	scale.Parent = object
	return scale
end

local function destroyBubble(model: Model)
	local bubble = bubbles[model]
	if bubble then
		bubbles[model] = nil
		bubble.gui:Destroy()
	end
end

local function createBubble(model: Model): Bubble?
	local guard = isGuard(model)
	local source = template(guard)
	local adornee = adorneeOf(model)
	local playerGui = localPlayer:FindFirstChildOfClass("PlayerGui")
	if source == nil or adornee == nil or playerGui == nil then
		return nil
	end
	local gui = source:Clone()
	local mark = guiChild(gui, "Mark")
	local fill = guiChild(mark, "Fill")
	local fillMark = guiChild(fill, "FillMark")
	local alert = guiChild(gui, "Alert")
	local phone = guiChild(alert, "PhoneIcon")
	if guard and phone then
		-- L-602 : le vigile n'appelle personne : le téléphone de BB_Witness est caché sur sa copie.
		phone.Visible = false
		phone = nil
	end
	if mark == nil or fill == nil or alert == nil then
		sayOnce("parts", `{Witness.Billboard} : Mark, Mark.Fill ou Alert introuvable (L-111)`)
	end
	-- Cantin 07/12 (Features.GuardStateReadable) : le « ? » de fond (Mark.Back) et le contour facultatif de Clément (Mark.Outline).
	local back = if guard and READABLE ~= nil then guiChild(mark, "Back") else nil
	local outline = if guard and READABLE ~= nil and type(READABLE.OutlineName) == "string" then guiChild(mark, READABLE.OutlineName) else nil
	local ownStroke = if back then back:FindFirstChildOfClass("UIStroke") else nil
	local bubble: Bubble = {
		gui = gui,
		mark = mark,
		fill = fill,
		fillMark = fillMark,
		fillMarkSize = if fillMark then fillMark.Size else nil,
		alert = alert,
		alertRotation = if alert then alert.Rotation else 0,
		phone = phone,
		phoneRotation = if phone then phone.Rotation else 0,
		markScale = scaleFor(mark),
		alertScale = scaleFor(alert),
		stage = 0,
		popAt = 0,
		popFrom = MOTION.StagePopFrom,
		popTime = MOTION.StagePopTime,
		sign = nil,
		signAt = 0,
		back = back,
		backText = if back and (back:IsA("TextLabel") or back:IsA("TextButton")) then (back :: TextLabel).TextTransparency else 0,
		backImage = if back and (back:IsA("ImageLabel") or back:IsA("ImageButton")) then (back :: ImageLabel).ImageTransparency else 0,
		outline = outline,
		outlineBase = if outline and (outline:IsA("TextLabel") or outline:IsA("TextButton"))
			then (outline :: TextLabel).TextTransparency
			elseif outline and (outline:IsA("ImageLabel") or outline:IsA("ImageButton")) then (outline :: ImageLabel).ImageTransparency
			else 0,
		stroke = ownStroke,
		strokeMade = false,
		strokeBase = if ownStroke then ownStroke.Transparency else 0,
		strokeEnabled = if ownStroke then ownStroke.Enabled else true,
		baseSize = gui.Size,
		grown = 1,
		v2Sign = nil,
		v2At = 0,
		v2Tint = false,
		v2BackColor = nil,
		search = nil,
	}
	if outline then
		outline.Visible = false -- le contour de Clément ne se montre que pendant la recherche
	end
	gui.Adornee = adornee
	gui.Enabled = true
	gui.Parent = playerGui
	bubbles[model] = bubble
	return bubble
end

-- « ? » : remplissage, couleur, saut au changement de couleur (T.50).
local function showMark(bubble: Bubble, value: number, clock: number)
	local mark, fill, fillMark, alert = bubble.mark, bubble.fill, bubble.fillMark, bubble.alert
	if alert then
		alert.Visible = false
	end
	if mark then
		mark.Visible = true
	end
	if fill then
		local size = fill.Size
		fill.Size = UDim2.new(size.X.Scale, size.X.Offset, value, 0)
	end
	local base = bubble.fillMarkSize
	if fillMark and base and base.Y.Scale ~= 0 then
		-- Taillé en Scale dans Fill : sa hauteur suivrait celle de Fill, on la compense.
		fillMark.Size = UDim2.new(base.X.Scale, base.X.Offset, base.Y.Scale / math.max(value, 0.01), base.Y.Offset)
	end
	local stage = WitnessGauge.stage(value)
	if stage ~= bubble.stage then
		if bubble.stage ~= 0 then
			bubble.popAt = clock
			bubble.popFrom, bubble.popTime = MOTION.StagePopFrom, MOTION.StagePopTime
		end
		bubble.stage = stage
		if fillMark and (fillMark:IsA("TextLabel") or fillMark:IsA("TextButton")) then
			(fillMark :: TextLabel).TextColor3 = Witness.Colors[stage].Color
		end
	end
	local markScale = bubble.markScale
	if markScale then
		local popTime, popFrom = bubble.popTime, bubble.popFrom
		local elapsed = if bubble.popAt > 0 then clock - bubble.popAt else popTime
		if elapsed >= popTime then
			bubble.popAt = 0
			markScale.Scale = 1
		else
			local alpha = ease(elapsed / popTime, Enum.EasingStyle.Back)
			markScale.Scale = popFrom + (1 - popFrom) * alpha
		end
	end
end

-- Cantin 07/12 (Features.GuardStateReadable) ---------------------------------------------------------------------

local function isText(object: GuiObject?): boolean
	return object ~= nil and (object:IsA("TextLabel") or object:IsA("TextButton"))
end

local function isImage(object: GuiObject?): boolean
	return object ~= nil and (object:IsA("ImageLabel") or object:IsA("ImageButton"))
end

-- L'état que le serveur a posé pour CE joueur sur ce vigile de ronde (Guard/Readable), ou nil.
local function signOf(model: Model): string?
	local id = viewerId()
	if id == nil then
		return nil
	end
	local signName = WitnessGauge.SignAttributes(id)
	local sign = model:GetAttribute(signName)
	return if type(sign) == "string" then sign else nil
end

-- « ? » en contour (recherche) ou plein (vu) : le plein caché ou montré, Mark.Outline de Clément, sinon le texte de
-- Mark.Back rendu transparent avec son UIStroke (celui de Clément ; sans lui, un UIStroke du code, posé une fois).
local function setOutline(bubble: Bubble, on: boolean)
	local fill, back, outline = bubble.fill, bubble.back, bubble.outline
	if outline == nil and back == nil then
		-- Ni Mark.Outline ni Mark.Back dans cette bulle : le plein reste (il bat et s'efface avec Mark), rien n'est caché.
		sayOnce("noBack", "Mark.Outline et Mark.Back absents de la bulle du vigile : pas de contour pendant la recherche (le « ? » bat seulement)")
		return
	end
	if fill then
		fill.Visible = not on
	end
	if outline then
		outline.Visible = on
		if back then
			back.Visible = not on
		end
		return
	end
	if back and isText(back) then
		(back :: TextLabel).TextTransparency = if on then 1 else bubble.backText
		local stroke = bubble.stroke
		if stroke == nil and on then
			local made = Instance.new("UIStroke")
			made.Name = STROKE_NAME
			made.Thickness = READABLE.OutlineThickness
			made.Color = READABLE.OutlineColor
			made.LineJoinMode = Enum.LineJoinMode.Round
			made.Parent = back
			bubble.stroke = made
			bubble.strokeMade = true
			stroke = made
			sayOnce("outline", "Mark.Outline et UIStroke de Mark.Back absents de la bulle du vigile : contour du « ? » fait par le code (UIStroke)")
		end
		if stroke then
			if bubble.strokeMade then
				stroke.Enabled = on
			else
				stroke.Enabled = if on then true else bubble.strokeEnabled
				stroke.Transparency = bubble.strokeBase
			end
		end
	elseif back and isImage(back) and not on then
		(back :: ImageLabel).ImageTransparency = bubble.backImage
	end
end

-- Transparence du contour (battement de la recherche, fondu de sortie) : 0 = comme dessiné, 1 = invisible.
local function fadeOutline(bubble: Bubble, amount: number)
	local outline, back, stroke = bubble.outline, bubble.back, bubble.stroke
	if outline then
		local value = bubble.outlineBase + (1 - bubble.outlineBase) * amount
		if isText(outline) then
			(outline :: TextLabel).TextTransparency = value
		elseif isImage(outline) then
			(outline :: ImageLabel).ImageTransparency = value
		end
		local own = outline:FindFirstChildOfClass("UIStroke")
		if own then
			own.Transparency = amount
		end
	elseif stroke and back and isText(back) then
		local base = if bubble.strokeMade then 0 else bubble.strokeBase
		stroke.Transparency = base + (1 - base) * amount
	elseif back and isImage(back) then
		-- Mark.Back en image, sans Mark.Outline : pas de contour possible par le code, le « ? » vide bat et s'efface.
		(back :: ImageLabel).ImageTransparency = bubble.backImage + (1 - bubble.backImage) * amount
	end
end

-- Taille mini à l'écran (Readable.MinPixels) : la copie est agrandie quand la caméra est loin (MaxGrow au plus).
local function grow(bubble: Bubble)
	local minPixels = READABLE.MinPixels
	local factor = 1
	local base = bubble.baseSize
	if type(minPixels) == "number" and minPixels > 0 and base.Y.Scale > 0 then
		local camera = Workspace.CurrentCamera
		local adornee: Instance? = bubble.gui.Adornee
		local at: Vector3? = if adornee and adornee:IsA("Attachment")
			then adornee.WorldPosition
			elseif adornee and adornee:IsA("BasePart") then adornee.Position
			else nil
		if camera and at then
			local distance = math.max((camera.CFrame.Position - at).Magnitude, 0.1)
			local pixels = base.Y.Scale * camera.ViewportSize.Y / (2 * distance * math.tan(math.rad(camera.FieldOfView) / 2)) + base.Y.Offset
			if pixels > 0 then
				factor = math.clamp(minPixels / pixels, 1, math.max(READABLE.MaxGrow, 1))
			end
		end
	end
	if math.abs(factor - bubble.grown) > 0.02 then
		bubble.grown = factor
		bubble.gui.Size = UDim2.new(base.X.Scale * factor, base.X.Offset * factor, base.Y.Scale * factor, base.Y.Offset * factor)
	end
end

-- La bulle revient à son dessin d'origine (« ! », interrupteur coupé en route).
local function clearSign(bubble: Bubble)
	if bubble.sign == nil then
		return
	end
	bubble.sign = nil
	setOutline(bubble, false)
	fadeOutline(bubble, 0)
	if bubble.grown ~= 1 then
		bubble.grown = 1
		bubble.gui.Size = bubble.baseSize
	end
	local markScale = bubble.markScale
	if markScale then
		markScale.Scale = 1
	end
end

-- Le « ? » d'un vigile de ronde selon l'état posé pour ce joueur : Seen (sursaut, remplissage), Searching (contour qui
-- bat lentement), GaveUp (contour qui s'efface).
local function showSign(bubble: Bubble, sign: string, value: number, clock: number)
	if bubble.sign ~= sign then
		bubble.sign = sign
		bubble.signAt = clock
		if sign == "Seen" then
			setOutline(bubble, false)
			fadeOutline(bubble, 0)
			bubble.popAt = clock
			bubble.popFrom, bubble.popTime = READABLE.SeenPopFrom, math.max(READABLE.SeenPopTime, 1e-3)
		else
			setOutline(bubble, true)
		end
	end
	pcall(grow, bubble)
	if sign == "Seen" then
		showMark(bubble, value, clock)
		return
	end
	local mark, alert = bubble.mark, bubble.alert
	if alert then
		alert.Visible = false
	end
	if mark then
		mark.Visible = true
	end
	local elapsed = clock - bubble.signAt
	local scale: number, amount: number
	if sign == "GaveUp" then
		local alpha = math.clamp(elapsed / math.max(READABLE.FadeTime, 1e-3), 0, 1)
		scale, amount = 1 - FADE_SHRINK * alpha, alpha
	else
		-- Battement lent, parti du sommet : grand et plein, puis petit et pâle.
		local wave = 0.5 + 0.5 * math.cos(elapsed * READABLE.PulseRate * 2 * math.pi)
		scale, amount = 1 + (READABLE.PulseTo - 1) * wave, READABLE.PulseFade * (1 - wave)
	end
	local markScale = bubble.markScale
	if markScale then
		markScale.Scale = scale
	end
	fadeOutline(bubble, amount)
end

-- Son de détection (Readable.Sound, sinon SoundFallback), chez ce joueur, en 2D ; absents : muet.
local function playCue()
	local anim = Shared:FindFirstChild("Anim")
	local module = if anim then anim:FindFirstChild("MarkerSounds") else nil
	if module == nil then
		return
	end
	local ok, sounds = pcall(require, module :: any)
	if not ok or type(sounds) ~= "table" then
		return
	end
	for _, name in { READABLE.Sound, READABLE.SoundFallback } do
		local template: Sound? = if type(name) == "string" and name ~= "" then (sounds :: any).find(name) else nil
		if template then
			local sound: Sound = (sounds :: any).playSound(template, nil)
			sound.Volume = template.Volume * READABLE.SoundVolume
			cueTotal += 1
			return
		end
	end
	sayOnce("cue", `sons {READABLE.Sound} et {READABLE.SoundFallback} absents d'Assets/Sounds : détection sans son`)
end

-- « ! » : entrée, tremblement (T.51), puis battement et téléphone qui sonne (T.52). `elapsed` = temps
-- depuis le début de l'appel.
local function showAlert(bubble: Bubble, elapsed: number)
	local mark, alert, phone = bubble.mark, bubble.alert, bubble.phone
	if mark then
		mark.Visible = false
	end
	if alert == nil then
		return
	end
	alert.Visible = true
	local scale: number
	local settleAt = MOTION.AlertPopTime + MOTION.AlertSettleTime
	if elapsed < MOTION.AlertPopTime then
		scale = MOTION.AlertPopTo * ease(elapsed / MOTION.AlertPopTime, Enum.EasingStyle.Back)
	elseif elapsed < settleAt then
		local alpha = ease((elapsed - MOTION.AlertPopTime) / MOTION.AlertSettleTime, Enum.EasingStyle.Quad)
		scale = MOTION.AlertPopTo + (1 - MOTION.AlertPopTo) * alpha
	else
		local phase = (elapsed - settleAt) * MOTION.CallPulseRate * 2 * math.pi
		scale = 1 + (MOTION.CallPulseTo - 1) * (0.5 - 0.5 * math.cos(phase))
	end
	local alertScale = bubble.alertScale
	if alertScale then
		alertScale.Scale = scale
	end
	local shake = 0
	if elapsed < MOTION.AlertShakeTime then
		shake = MOTION.AlertShakeAngle * math.sin(elapsed / MOTION.AlertShakeTime * MOTION.AlertShakeCount * 2 * math.pi)
	end
	alert.Rotation = bubble.alertRotation + shake
	if phone then
		phone.Rotation = bubble.phoneRotation + MOTION.PhoneAngle + MOTION.PhoneSwing * math.sin(elapsed * MOTION.PhoneRate * 2 * math.pi)
	end
end

-- Cantin 08/12 (Features.GuardSignsV2) -------------------------------------------------------------------------------

-- Teinte de Mark.Back (le « ? » de fond) : gris pour Calm, la couleur d'origine sinon (texte ou image, copie seulement).
local function tintBack(bubble: Bubble, color: Color3?)
	local back = bubble.back
	if back == nil then
		back = guiChild(bubble.mark, "Back")
		bubble.back = back
	end
	if back == nil then
		if color then
			sayOnce("noBackV2", "Mark.Back absent de la bulle du vigile : pas de « ? » gris (signe Calm montré vide)")
		end
		return
	end
	if bubble.v2BackColor == nil then
		bubble.v2BackColor = if isText(back) then (back :: TextLabel).TextColor3 elseif isImage(back) then (back :: ImageLabel).ImageColor3 else nil
	end
	local wanted: Color3? = color or bubble.v2BackColor
	if wanted == nil then
		return
	end
	if isText(back) then
		(back :: TextLabel).TextColor3 = wanted
	elseif isImage(back) then
		(back :: ImageLabel).ImageColor3 = wanted
	end
	bubble.v2Tint = color ~= nil
end

-- Cantin 08/12 : la loupe du calme : Signs.SearchName dans la copie (Clément), sinon une version de secours du code,
-- posée une fois à la place et à la taille de Mark.
local function searchIcon(bubble: Bubble): GuiObject?
	local found = bubble.search
	if found ~= nil and found.Parent ~= nil then
		return found
	end
	local name = if type(SIGNS.SearchName) == "string" then SIGNS.SearchName else "Search"
	local own = guiChild(bubble.gui, name)
	if own ~= nil then
		bubble.search = own
		return own
	end
	local mark = bubble.mark
	local label = Instance.new("TextLabel")
	label.Name = name .. "_Code"
	label.BackgroundTransparency = 1
	label.Text = if type(SIGNS.SearchText) == "string" then SIGNS.SearchText else "?"
	label.TextScaled = true
	label.TextColor3 = SIGNS.CalmColor
	label.Font = Enum.Font.GothamBold
	if mark then
		label.Size = mark.Size
		label.Position = mark.Position
		label.AnchorPoint = mark.AnchorPoint
		label.ZIndex = mark.ZIndex
		label.Parent = mark.Parent
	else
		label.Size = UDim2.fromScale(1, 1)
		label.Parent = bubble.gui
	end
	sayOnce("searchIcon", `{name} absent de la bulle du vigile : loupe de secours du code (« {label.Text} »)`)
	if FallbackSignal then
		FallbackSignal.Report("WitnessSearchIcon", `élément {name} manquant : loupe de secours du code`, `bulle du vigile.{name}`)
	end
	bubble.search = label
	return label
end

-- Le signe V2 de ce vigile pour ce joueur.
local function showSignV2(bubble: Bubble, model: Model, sign: string, serverNow: number, clock: number)
	if bubble.v2Sign ~= sign then
		bubble.v2Sign = sign
		bubble.v2At = clock
		if sign ~= "Spotted" then
			bubble.popAt = clock
			bubble.popFrom, bubble.popTime = MOTION.StagePopFrom, MOTION.StagePopTime
		end
	end
	if sign == "Spotted" then
		if bubble.search then
			bubble.search.Visible = false
		end
		if bubble.v2Tint then
			tintBack(bubble, nil)
		end
		showAlert(bubble, clock - bubble.v2At)
		return
	end
	local search = searchIcon(bubble)
	if sign == "Calm" then
		-- Cantin 08/12 : la loupe (il cherche s'il y a quelqu'un), à la place du « ? » gris.
		if bubble.mark then
			bubble.mark.Visible = false
		end
		if bubble.alert then
			bubble.alert.Visible = false
		end
		if search then
			search.Visible = true
		end
		return
	end
	if search then
		search.Visible = false
	end
	-- Lost : « ? » rouge plein qui se vide pendant GuardLostFor s depuis GuardLostAt_<UserId>.
	if bubble.v2Tint then
		tintBack(bubble, nil)
	end
	local id = viewerId()
	local at = if id then model:GetAttribute("GuardLostAt_" .. tostring(id)) else nil
	local span = model:GetAttribute("GuardLostFor")
	local seconds = if type(span) == "number" and span > 0 then span else SIGNS.LostSeconds
	local left = if type(at) == "number" then math.clamp(1 - (serverNow - at) / seconds, 0, 1) else 1
	showMark(bubble, left, clock)
	local fillMark = bubble.fillMark
	if fillMark and isText(fillMark) then
		(fillMark :: TextLabel).TextColor3 = SIGNS.LostColor
	elseif fillMark and isImage(fillMark) then
		(fillMark :: ImageLabel).ImageColor3 = SIGNS.LostColor
	end
end

-- Interrupteur coupé en route, ou signe V2 retiré : la bulle d'avant (teinte rendue).
local function clearSignV2(bubble: Bubble)
	if bubble.v2Sign == nil and not bubble.v2Tint then
		return
	end
	bubble.v2Sign = nil
	if bubble.search then
		bubble.search.Visible = false
	end
	if bubble.v2Tint then
		tintBack(bubble, nil)
	end
end


local function update()
	if next(tracked) == nil then
		return
	end
	local serverNow = Workspace:GetServerTimeNow()
	local clock = os.clock()
	local noticeOn = LiveFeatures ~= nil and LiveFeatures.On(NOTICE_SWITCH) == true
	-- Cantin 07/12 (Features.GuardStateReadable, avec le braquage sous surveillance) : l'état posé par le serveur pour ce joueur.
	local readableOn = READABLE ~= nil and LiveFeatures ~= nil and LiveFeatures.On(READABLE_SWITCH) == true and LiveFeatures.On(STEALTH_SWITCH) == true
	-- Cantin 08/12 (Features.GuardSignsV2) : « ? » gris, « ! », « ? » rouge qui se vide, posés par le serveur pour ce joueur.
	local signsOn = SIGNS ~= nil and LiveFeatures ~= nil and LiveFeatures.On(SIGNS_SWITCH) == true and LiveFeatures.On(STEALTH_SWITCH) == true
	for model in tracked do
		local state, value = WitnessGauge.read(model, serverNow, viewerId()) -- L-616 : sa propre jauge (vigile ; un témoin n'en a pas)
		-- Cantin 07/12 : « ? » montré tant que le serveur dit Seen ou Searching pour ce joueur, puis le temps du fondu de
		-- GaveUp ; sans état (jamais vu, recherche abandonnée) : pas de bulle. « ! » (Call) : inchangé.
		local sign: string? = nil
		local v2: string? = nil
		local signs = signsOn and state ~= "Call" and isGuard(model)
		if signs then
			local posted = signOf(model)
			if posted == "Calm" or posted == "Spotted" or posted == "Lost" then
				v2, state = posted, "Watch"
			else
				state = "Stroll"
			end
		end
		local readable = not signs and readableOn and state ~= "Call" and isGuard(model)
		if readable then
			local posted = signOf(model)
			local shown: Bubble? = bubbles[model]
			if posted == "Seen" or posted == "Searching" then
				sign, state = posted, "Watch" -- même sorti du magasin : il le cherche encore
			elseif posted == "GaveUp" and shown ~= nil and shown.sign ~= nil and (shown.sign ~= "GaveUp" or clock - shown.signAt < READABLE.FadeTime) then
				sign, state = posted, "Watch"
			else
				state = "Stroll"
			end
		end
		-- Cantin 06/12 (Features.GuardNoticeTrot) : le « ? » d'un vigile de ronde n'apparaît chez ce joueur qu'au moment où le
		-- vigile le remarque (sa jauge commence à monter), avec le saut du « ? » ; jauge revenue à zéro : il disparaît.
		local noticed = not signs and not readable and noticeOn and state == "Watch" and isGuard(model)
		if noticed and value <= 0 and not rising(model) then
			state = "Stroll"
		end
		local bubble: Bubble? = bubbles[model]
		if model:GetAttribute("GuardLife") == "Sleep" then
			state = "Stroll" -- L-987 (Features.GuardLife, Guard/Life) : endormi sur sa chaise, ni loupe ni « ! »
		end
		if state == "Stroll" or not model:IsDescendantOf(Workspace) then
			if bubble then
				destroyBubble(model)
			end
			continue
		end
		if bubble then
			local adornee: Instance? = bubble.gui.Adornee
			if bubble.gui.Parent == nil or not (adornee and adornee:IsDescendantOf(Workspace)) then
				destroyBubble(model) -- PlayerGui remis à neuf, ou tête partie (streaming) : une copie neuve
				bubble = nil
			end
		end
		local current = bubble or createBubble(model)
		if current == nil then
			continue
		end
		if bubble == nil and noticed and state == "Watch" then
			current.popAt = clock -- il vient de remarquer ce joueur : le « ? » arrive en sautant
		end
		if v2 ~= nil then
			clearSign(current)
			showSignV2(current, model, v2, serverNow, clock)
			continue
		end
		clearSignV2(current)
		if state == "Call" then
			clearSign(current) -- Cantin 07/12 : « ! » inchangé, sur la bulle telle que dessinée
			local at = model:GetAttribute(WitnessGauge.AtAttribute)
			showAlert(current, if type(at) == "number" then math.max(serverNow - at, 0) else 0)
		elseif sign ~= nil then
			showSign(current, sign, value, clock)
		else
			clearSign(current) -- interrupteur coupé en route : la bulle d'avant
			showMark(current, value, clock)
		end
	end
end

-- Flash des photos (L-172) -----------------------------------------------------------------------

local function positiveAttribute(inst: Instance, name: string, default: number): number
	local value = inst:GetAttribute(name)
	if type(value) == "number" and value == value and value > 0 and value < math.huge then
		return value
	end
	return default
end

-- Le modèle FX_Witness_Flash de Clément et son Attachment Flash (sa Part Root ne sert pas au code).
local function flashTemplate(): (Model?, Attachment?)
	local current: Instance? = ReplicatedStorage
	for _, segment in PHOTO.FxFolder do
		current = if current then current:FindFirstChild(segment) else nil
	end
	local found = if current then current:FindFirstChild(PHOTO.Fx) else nil
	if found == nil or not found:IsA("Model") then
		sayOnce("flash", `{PHOTO.Fx} absent de ReplicatedStorage.Assets.FX : pas de flash sur les photos des témoins (L-172)`)
		return nil, nil
	end
	local source = found:FindFirstChild(PHOTO.FxSource, true)
	if source == nil or not source:IsA("Attachment") then
		sayOnce("flashSource", `{PHOTO.Fx} : Attachment {PHOTO.FxSource} introuvable (L-172)`)
		return found :: Model, nil
	end
	return found :: Model, source :: Attachment
end

-- Où part le flash : l'Attachment FlashPoint du Handle de ACC_Temoin_Telephone (Clément) ; sinon un Attachment
-- du code, posé à chaque flash Photo.Forward stud devant le témoin au Handle, ou à la RightHand. `moved` : un
-- Attachment du code, à replacer à chaque flash.
local function flashPoint(model: Model): (Attachment?, boolean)
	local phone = model:FindFirstChild(PHOTO.Phone, true)
	local handle = if phone then phone:FindFirstChild(PHOTO.PhonePart) else nil
	if handle and handle:IsA("BasePart") then
		local point = handle:FindFirstChild(PHOTO.PhonePoint)
		if point and point:IsA("Attachment") then
			return point :: Attachment, false
		end
	else
		local hand = model:FindFirstChild(PHOTO.Hand, true)
		handle = if hand and hand:IsA("BasePart") then hand else nil
	end
	if handle == nil then
		return nil, false
	end
	local made = handle:FindFirstChild(PHOTO.CodePoint)
	if made == nil or not made:IsA("Attachment") then
		local created = Instance.new("Attachment")
		created.Name = PHOTO.CodePoint
		created.Parent = handle
		made = created
	end
	return made :: Attachment, handle.Name == PHOTO.PhonePart
end

local function destroyFlash(model: Model)
	local rig = flashRigs[model]
	if rig then
		flashRigs[model] = nil
		for _, inst in rig.made do
			inst:Destroy()
		end
	end
end

-- Les copies des enfants de Flash dans le point du témoin, faites une fois (refaites si le téléphone a changé).
local function rigOf(model: Model, source: Attachment): FlashRig?
	local point, moved = flashPoint(model)
	if point == nil then
		sayOnce(`flashPoint:{model.Name}`, `{model.Name} : ni {PHOTO.Phone}.{PHOTO.PhonePart} ni {PHOTO.Hand} : pas de flash (L-172)`)
		return nil
	end
	local rig = flashRigs[model]
	if rig and rig.point == point and point.Parent ~= nil then
		return rig
	end
	destroyFlash(model)
	local made: { Instance } = {}
	local emitters: { ParticleEmitter } = {}
	local light: Light? = nil
	for _, child in source:GetChildren() do
		local copy = child:Clone()
		if copy:IsA("ParticleEmitter") then
			table.insert(emitters, copy :: ParticleEmitter)
		elseif light == nil and copy:IsA("Light") then
			light = copy :: Light
			(copy :: Light).Enabled = false
		end
		copy.Parent = point
		table.insert(made, copy)
	end
	if point.Name == PHOTO.CodePoint then
		table.insert(made, point) -- l'Attachment du code part avec les copies
	end
	local fresh: FlashRig = { point = point, moved = moved, light = light, emitters = emitters, made = made, lastAt = -math.huge }
	flashRigs[model] = fresh
	return fresh
end

-- Un flash du témoin `model` (pas deux à moins de Duration s).
local function playFlash(model: Model)
	local template, source = flashTemplate()
	if template == nil or source == nil then
		return
	end
	local rig = rigOf(model, source)
	if rig == nil then
		return
	end
	local now = os.clock()
	if now - rig.lastAt < positiveAttribute(template, "Duration", 0.5) then
		return
	end
	if rig.moved then
		-- Pas de FlashPoint : Photo.Forward stud devant le témoin, au Handle.
		local rootInst = model:FindFirstChild("HumanoidRootPart")
		local parent = rig.point.Parent
		if rootInst and rootInst:IsA("BasePart") and parent and parent:IsA("BasePart") then
			rig.point.WorldPosition = (parent :: BasePart).Position + (rootInst :: BasePart).CFrame.LookVector * PHOTO.Forward
		end
	end
	-- a196 (T-087, V0) : Photo.Bursts émissions à Photo.BurstGap s d'écart, pour un flash qui se voit mieux.
	local bursts = math.max(math.floor(PHOTO.Bursts), 1)
	local function emit()
		for _, emitter in rig.emitters do
			if emitter.Parent ~= nil then
				emitter:Emit(math.max(math.floor(positiveAttribute(emitter, "EmitCount", 1)), 1))
			end
		end
	end
	emit()
	for index = 2, bursts do
		task.delay((index - 1) * PHOTO.BurstGap, emit)
	end
	rig.lastAt = now
	flashTotal += 1
	local light = rig.light
	if light then
		light.Enabled = true
		task.delay(positiveAttribute(template, "LightTime", 0.1) + (bursts - 1) * PHOTO.BurstGap, function()
			if rig.lastAt == now then
				light.Enabled = false
			end
		end)
	end
end

local function track(inst: Instance)
	if inst:IsA("Model") then
		local model = inst :: Model
		tracked[model] = true
		if not flashLinks[model] then
			flashLinks[model] = model:GetAttributeChangedSignal(WitnessGauge.FlashAttribute):Connect(function()
				playFlash(model)
			end)
		end
		-- Cantin 07/12 (Features.GuardStateReadable) : son de détection à chaque hausse du compteur posé pour ce joueur.
		local id = viewerId()
		if READABLE ~= nil and id ~= nil and isGuard(model) and not cueLinks[model] then
			local _, cueName = WitnessGauge.SignAttributes(id)
			cueLinks[model] = model:GetAttributeChangedSignal(cueName):Connect(function()
				if type(model:GetAttribute(cueName)) == "number" and LiveFeatures ~= nil and LiveFeatures.On(READABLE_SWITCH) == true then
					playCue()
				end
			end)
		end
	end
end

-- Témoin retiré du jeu (streaming) : sa bulle part avec lui.
local function untrack(inst: Instance)
	if inst:IsA("Model") then
		local model = inst :: Model
		tracked[model] = nil
		destroyBubble(model)
		local link = flashLinks[model]
		if link then
			flashLinks[model] = nil
			link:Disconnect()
		end
		local cueLink = cueLinks[model]
		if cueLink then
			cueLinks[model] = nil
			cueLink:Disconnect()
		end
		destroyFlash(model)
	end
end

function WitnessController.GetState(): { State }
	local list: { State } = {}
	local serverNow = Workspace:GetServerTimeNow()
	for model in tracked do
		local state, value = WitnessGauge.read(model, serverNow, viewerId()) -- L-616 : sa propre jauge (vigile ; un témoin n'en a pas)
		local bubble: Bubble? = bubbles[model]
		local gui: BillboardGui? = if bubble then bubble.gui else nil
		table.insert(list, { Witness = model, State = state, Fill = value, Bubble = gui, Sign = if READABLE ~= nil and isGuard(model) then signOf(model) else nil })
	end
	return list
end

-- Cantin 07/12 : sons de détection joués chez ce joueur depuis le début.
function WitnessController.GetCues(): number
	return cueTotal
end

-- L-172 : flashs joués chez ce joueur depuis le début, et témoins équipés du flash.
function WitnessController.GetFlashes(): (number, number)
	local copies = 0
	for _ in flashRigs do
		copies += 1
	end
	return flashTotal, copies
end

-- Vague 66 (a221) : pour la foule qui filme (WitnessCrowdController) : un flash de FX_Witness_Flash sur n'importe quel
-- modèle qui porte le téléphone des témoins (mêmes règles que pour un témoin), puis l'oubli de ses copies.
function WitnessController.PlayFlash(model: Model)
	playFlash(model)
end

function WitnessController.ReleaseFlash(model: Model)
	destroyFlash(model)
end

function WitnessController.Start()
	-- L-602 : les vigiles de ronde en alerte (WitnessGauge.GuardTag) ont la même bulle.
	for _, tag in { WitnessGauge.Tag, WitnessGauge.GuardTag } do
		CollectionService:GetInstanceAddedSignal(tag):Connect(track)
		CollectionService:GetInstanceRemovedSignal(tag):Connect(untrack)
		for _, inst in CollectionService:GetTagged(tag) do
			track(inst)
		end
	end
	RunService.Heartbeat:Connect(update)
end

return WitnessController
