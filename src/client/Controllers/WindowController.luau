--!strict
-- WindowController (client) : état des vitrines envoyé par WindowService, et barre de PV au-dessus
-- de chaque vitre (Partie 1, sections 5.3, 9.4 et 9.7 ; contrat UI 2.2).
--
-- Garde en mémoire :
--   - les vitrines de la map : l'objet `Window` des modèles taggés NPCStore et PlayerPlot, dès
--     que le serveur y a posé l'attribut WindowId (WindowService pose aussi MaxHP et Broken).
--     Une vitrine qui sort de la map (streaming) est oubliée, puis reprise à son retour ;
--   - les derniers PV reçus (`WindowHP`, non fiable, 10 fois/s au plus), les coups (`WindowHit`)
--     et les casses (`WindowBroken`), redistribués aux autres contrôleurs (ShatterController).
--     WindowHit arrive aussi pour les coups sur une cible d'événement (camion, DEV-053) : seuls les
--     coups sur une vitrine de ce registre sont relayés (pas d'effet de verre sur le camion). Les
--     chiffres de dégâts de tous les coups sont à DamageNumberController, le son du coup sur le
--     camion à TruckController : ils écoutent WindowHit eux-mêmes.
--
-- Barre de PV : une copie du modèle de Clément ReplicatedStorage/Assets/UI/BB_WindowHP (contrat
-- 2.2) au-dessus de chaque vitre, avec la taille et le décalage du modèle : `Label` écrit
-- « PV / PV max », `Fill` (dans `Bar`) prend la largeur des PV. Proposition V0 : visible quand la
-- vitre est entamée, ou quand le joueur est à moins de Config.Shatter.HPBar.ShowDistance studs
-- de la vitre ; cachée quand elle est cassée ou incassable (parcelle libre). Le modèle absent :
-- pas de barre (une ligne en Studio).
-- Où elle est accrochée : sur un magasin PNJ, à la vitre (pièce Window, ou une pièce du Model Window).
-- Sur une boutique de joueur (PlayerPlot, a300, demande de Cantin du 21/11), à un point fixe, car sa
-- vitre est une porte (PlotDoor/Window, vantaux Leaf_L et Leaf_R) qui coulisse quand on entre :
--   1. l'Attachment `HealthBarPoint` de la parcelle, s'il est livré (même nom que le camion et la
--      Fortune Tower ; le décalage du modèle BB_WindowHP s'y ajoute) ;
--   2. sinon, un Attachment à nous dans Workspace.Terrain (local, rien dans le modèle de Clément), posé
--      une fois pour toutes au centre de la façade : milieu de `Bounds` en largeur, hauteur et
--      profondeur du centre de la vitre (que le coulissement des vantaux ne change pas). Même place à
--      l'écran qu'avant, la vitre fermée ;
--   3. tant que `Bounds` ou la vitre manquent (streaming) : à la vitre, comme avant, puis raccrochée.
-- La distance d'affichage se mesure toujours à la vitre.
-- 02/12 (L-588, vitrines de la zone 1 « le marché » à 77 × 34 studs) : un magasin PNJ peut aussi recevoir un
-- `HealthBarPoint` (Attachment ou pièce, n'importe où dans son modèle) ; la barre s'y accroche alors, comme sur une
-- boutique de joueur. Sans lui : à la vitre, comme avant.
-- 05/12 (L-610, apparence seulement ; Features.GlassHealthBar, ou GlassHealthBarDev dans le jeu DEV, relu à chaque tour) :
-- sur une boutique de joueur, une copie de BB_GlassHealth de Clément (Config/Shatter.GlassHealth) à la place de BB_WindowHP,
-- au même point d'accroche, taille et décalage du modèle gardés : Bar.Fill va de 0 à FillWidth (attribut de Clément) selon
-- PV / PV max, Bar.Label écrit « 7/40 HP » ; à chaque perte, la part perdue est couverte par Bar.Flash (blanc) qui se vide
-- en GlassHealth.FlashTime s pendant que Bar tremble de GlassHealth.ShakePixels px ; visible entamée ou à moins de
-- GlassHealth.ShowDistance studs, cachée à la casse. Interrupteur éteint, ou BB_GlassHealth pas livrée : BB_WindowHP.
-- Changement de l'un ou de l'autre en jeu : la barre est refaite au tour suivant. Magasins PNJ : rien ne change.
-- 13/12 (L-889, Clément, UI-022 v4 ; Features.WindowHPOnGlass, ou WindowHPOnGlassDev dans le jeu DEV, relu à chaque tour) :
-- une seule barre à la fois (BB_WindowHP ou BB_GlassHealth), celle de la vitre la plus proche du joueur local (à moins
-- d'1 stud d'écart, la barre déjà montrée reste ; un coup du joueur prend sa vitre). Elle est accrochée à un Attachment à
-- nous dans Workspace.Terrain, posé sur la vitre : au point de la vitre le plus proche du joueur (le point visé, comme
-- HitController), puis au point d'impact de ses coups (WindowHit dont il est le frappeur) ; un impact à moins de HoldPx px
-- à l'écran du précédent ne la déplace pas ; elle rejoint son point en OnGlass.Smooth s. Son centre est AimLiftPx px au-dessus
-- du point (SizeOffset), sa taille en pixels écran (29 % de la largeur de l'écran, 196 à 440 px, hauteur × 34 / 244), sans
-- décalage en studs ni portée. Selon la distance du joueur au point visé (courbe DistFull, DistMid, DistFar : taille 100 % à
-- ScaleFar, opacité 100 % à AlphaFar, texte caché sous LabelMinScale) ; au-delà de DistHide, cachée en FadeOut s (entrée en
-- FadeIn s). Première vitre du tuto (attribut TutorialStep du Player à 1 ou 2, magasins PNJ) : visible jusqu'à
-- TutorialDistHide studs, même sans arme. Réglages : attributs du billboard de Clément (mêmes noms), sinon Config/Shatter.OnGlass.
-- L'opacité multiplie les transparences d'origine des éléments de la copie ; tout (taille, décalages, portée, point
-- d'accroche, transparences, Label.Visible) est rendu à la barre quand elle n'est plus la barre suivie. Fissures de Clément
-- (OnGlass.Cracks : Cracks_FirstHit, Cracks_75, Cracks_50, Cracks_25, n'importe où dans le magasin ou la parcelle) montrées
-- (LocalTransparencyModifier 0) aux seuils de PV, cachées sinon et à la casse ; absentes : rien. Le « -1 » de chaque coup
-- reste à DamageNumberController. Une seule mise à jour par image (Heartbeat), branchée seulement tant qu'une barre est
-- suivie. Interrupteur coupé : comme avant.
--
-- API (client) :
--   WindowController.GetHP(windowId) -> (hp: number?, maxHp: number?)
--       Derniers PV reçus ; nil tant que la vitrine n'a jamais été touchée.
--   WindowController.GetFraction(windowId) -> number
--       PV / PV max : 1 sans nouvelles (vitre pleine), 0 si elle est cassée.
--   WindowController.PredictHit(windowId)
--       Cantin 21/12 : un coup du joueur local vient de partir ; la barre de PV baisse tout de suite.
--   WindowController.WouldBreak(windowId) -> boolean
--       L-988 (Cantin 22/12) : le prochain coup du joueur local doit casser la vitre (PV connus, moins ses coups en route, au
--       plus les dégâts attendus). Une prévision : seul WindowBroken dit qui a cassé.
--   WindowController.GetWindow(windowId) -> (window: Instance?, model: Model?)
--       L'objet `Window` (Part, MeshPart ou Model) et son magasin ou sa parcelle, s'ils sont là.
--   WindowController.OnHP(fn(windowId, hp, maxHp)) -> déconnexion
--   WindowController.OnHit(fn(windowId, point, hitter: Player?)) -> déconnexion
--       Coups validés sur une vitrine du registre, celui qui casse compris (envoyé juste avant
--       WindowBroken, mais non fiable : il peut aussi arriver juste après OnBroken).
--   WindowController.OnBroken(fn(windowId, impactPoint, breaker: Player?)) -> déconnexion     breaker : qui a cassé (L-988)
--   WindowController.OnRebuilt(fn(windowId)) -> déconnexion        Broken repasse à false
--   WindowController.OnRemoved(fn(windowId)) -> déconnexion        vitrine sortie de la map

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Contract = Shared:WaitForChild("Contract")
local Find = require(Contract:WaitForChild("Find"))
local UI = require(Contract:WaitForChild("UI"))
local Shatter = require(Shared:WaitForChild("Config"):WaitForChild("Shatter"))
local Format = require(Shared:WaitForChild("Format"))
local HPBarScale = require(Shared:WaitForChild("HPBarScale"))

-- L-610 : interrupteur GlassHealthBar (Config/Features, ou …Dev dans le jeu DEV), relu à chaque tour. Modules chargés
-- s'ils sont là (bancs à liste de modules fixe) : sans eux, BB_WindowHP comme avant.
local function optionalConfig(name: string): any
	local module = Shared:WaitForChild("Config"):FindFirstChild(name)
	if module and module:IsA("ModuleScript") then
		local ok, result = pcall(require, module :: any)
		if ok and type(result) == "table" then
			return result
		end
	end
	return nil
end
local FeaturesCfg: any = optionalConfig("Features") or {}
local ProductIdsCfg: any = optionalConfig("ProductIds") or {}
-- Cantin 21/12 : Config/Balance.Hit.Smooth.PredictSeconds (Balance absent d'un faux arbre de banc : jamais atteint).
local BalanceCfg: any = optionalConfig("Balance")
local PREDICT_SECONDS: number = if BalanceCfg and BalanceCfg.Hit and BalanceCfg.Hit.Smooth then BalanceCfg.Hit.Smooth.PredictSeconds else 1

type HPListener = (windowId: string, hp: number, maxHp: number) -> ()
type HitListener = (windowId: string, point: Vector3, hitter: Player?) -> ()
type BrokenListener = (windowId: string, impactPoint: Vector3, breaker: Player?) -> ()
type IdListener = (windowId: string) -> ()
-- L-889 : transparence d'origine d'un élément de la barre suivie.
type Fade = { Object: Instance, Property: string, Value: number }
-- L-889 : ce que la barre suivie avait avant d'être posée sur la vitre (rendu quand elle ne l'est plus).
type Look = {
	Size: UDim2,
	SizeOffset: Vector2,
	StudsOffset: Vector3,
	MaxDistance: number,
	AlwaysOnTop: boolean,
	Adornee: Instance?,
	LabelVisible: boolean,
	Fades: { Fade },
}
-- L-889 : groupe de fissures de Clément et seuil (PV / PV max) à partir duquel il se montre.
type Crack = { Root: Instance, At: number }

type Entry = {
	Id: string,
	Window: Instance, -- l'objet Window (BasePart ou Model)
	Model: Model, -- le magasin PNJ ou la parcelle
	WasBroken: boolean,
	Billboard: BillboardGui?,
	Fill: GuiObject?,
	Label: TextLabel?,
	FillHeight: UDim, -- hauteur d'origine de Fill, gardée
	Fraction: number?, -- largeur affichée de Fill
	IsPlot: boolean, -- boutique d'un joueur (PlayerPlot) : barre à un point fixe
	Point: Instance?, -- HealthBarPoint de Clément, trouvé dans la parcelle
	PointDirty: boolean, -- HealthBarPoint à chercher (au début, puis quand une pièce de ce nom arrive)
	Anchor: Attachment?, -- notre point fixe dans Workspace.Terrain (sans HealthBarPoint)
	Connections: { RBXScriptConnection },
	-- L-610 : barre BB_GlassHealth des boutiques de joueurs (Kind = "Glass"), sinon BB_WindowHP (Kind = "WindowHP").
	Kind: string?, -- modèle de la barre posée
	Bar: GuiObject?, -- Bar : le fond, qui tremble
	Flash: GuiObject?, -- Bar.Flash : la part perdue, en blanc
	FillWidth: number, -- largeur de Fill pleine (Scale X) ; 1 pour BB_WindowHP
	FillLeft: number, -- bord gauche de Fill (Scale X)
	FillOffset: number, -- décalage X de Fill (pixels), repris par Flash
	BarPosition: UDim2?, -- place d'origine de Bar
	FlashHeight: UDim, -- hauteur d'origine de Flash
	FlashY: UDim, -- position Y d'origine de Flash
	PulseToken: number, -- change à chaque perte : périme le flash et le tremblement en cours
	-- L-889 (Features.WindowHPOnGlass) : réglages lus sur la copie, état d'origine de la copie pendant qu'elle est suivie,
	-- fissures de Clément trouvées dans le modèle et dernier état posé.
	Tune: { [string]: number }?,
	Look: Look?,
	Cracks: { Crack },
	CracksDirty: boolean,
	CrackKey: number?, -- PV / PV max des fissures posées ; -1 : cassée ; nil : à poser
}

local WINDOW_NAME = "Window" -- enfant obligatoire (10.4)
local WINDOW_TAGS = { "NPCStore", "PlayerPlot" } -- contrat 2.1
local WINDOW_ID_ATTRIBUTE = "WindowId" -- posés par WindowService sur la vitrine
local MAX_HP_ATTRIBUTE = "MaxHP"
local BROKEN_ATTRIBUTE = "Broken"
local BILLBOARD_NAME = "BB_WindowHP" -- contrat 2.2
local PLOT_TAG = "PlayerPlot"
local HEALTH_BAR_POINT = "HealthBarPoint" -- Attachment fixe de la parcelle (pas encore livré, a300)
local BOUNDS_NAME = "Bounds" -- enfant obligatoire de la parcelle (10.4)
local HPBar = Shatter.HPBar
local GlassHealth = Shatter.GlassHealth
local KIND_GLASS = "Glass"
local KIND_WINDOW = "WindowHP"
local OnGlass = Shatter.OnGlass
-- L-889 : réglages qu'un attribut du billboard peut remplacer (UI-022 v4, DIST_ATTRS du script de Clément).
local TUNE_KEYS = { "DistFull", "DistMid", "DistFar", "DistHide", "ScaleMid", "ScaleFar", "AlphaMid", "AlphaFar", "LabelMinScale", "TutorialDistHide", "AimLiftPx", "HoldPx" }
-- L-889 : transparences multipliées par l'opacité de la barre suivie (classe, propriété).
local FADE_PROPS = {
	{ "GuiObject", "BackgroundTransparency" },
	{ "TextLabel", "TextTransparency" },
	{ "TextLabel", "TextStrokeTransparency" },
	{ "TextButton", "TextTransparency" },
	{ "TextButton", "TextStrokeTransparency" },
	{ "ImageLabel", "ImageTransparency" },
	{ "ImageButton", "ImageTransparency" },
	{ "UIStroke", "Transparency" },
}
local AIM_NAME = "BB_WindowHP_Aim" -- notre Attachment local de Workspace.Terrain, point d'accroche de la barre suivie
local CRACK_PREFIX = "Cracks_"

local IS_STUDIO = RunService:IsStudio()

local player = Players.LocalPlayer

local WindowController = {}

local hpById: { [string]: { hp: number, maxHp: number } } = {}
local entries: { [string]: Entry } = {}
local entryByModel: { [Instance]: Entry } = {}
local waiting: { [Instance]: RBXScriptConnection } = {} -- modèles dont la vitre n'est pas encore prête
local hpListeners: { HPListener } = {}
local hitListeners: { HitListener } = {}
local brokenListeners: { BrokenListener } = {}
local rebuiltListeners: { IdListener } = {}
local removedListeners: { IdListener } = {}
local playerGui: Instance? = nil
local templateWarned: { [string]: boolean } = {}
local rng = Random.new()

local function subscribe<T>(list: { T }, listener: T): () -> ()
	table.insert(list, listener)
	return function()
		local index = table.find(list, listener)
		if index then
			table.remove(list, index)
		end
	end
end

local function emitId(list: { IdListener }, windowId: string)
	for _, listener in table.clone(list) do
		task.spawn(listener, windowId)
	end
end

------------------------------------------------------------------------------
-- PV
------------------------------------------------------------------------------

local function maxHpOf(entry: Entry): number
	local value = entry.Window:GetAttribute(MAX_HP_ATTRIBUTE)
	return if type(value) == "number" then value else 0
end

-- Cantin 21/12 (Features.WindowHitSmooth ; PredictHit, appelé par HitController à l'envoi du coup) : coups du joueur local
-- pas encore vus dans les PV du serveur, montrés d'avance dans la barre seulement (GetHP, GetFraction et OnHP restent ceux
-- du serveur). Un WindowHP plus bas que le précédent les solde, du plus ancien au plus récent : la barre rejoint le serveur
-- sans remonter. Jamais comptés (refusés) : rendus après Balance.Hit.Smooth.PredictSeconds s.
type Predicted = { At: number, Damage: number }
local predicted: { [string]: { Predicted } } = {}
-- Dégâts du dernier coup compté du joueur local, par sorte de vitrine, et son attribut Damage à ce moment.
type OwnDamage = { Damage: number, Base: any }
local ownDamage: { [boolean]: OwnDamage } = {}

-- Dégâts attendus d'un coup : ceux du dernier coup compté (potion et Door Breaker compris) si l'arme n'a pas changé ;
-- sinon l'attribut Damage (magasin PNJ) ou 1 (porte de boutique).
local function expectedDamage(entry: Entry): number
	local base = player:GetAttribute("Damage")
	local last = ownDamage[entry.IsPlot]
	if last and (entry.IsPlot or last.Base == base) then
		return last.Damage
	end
	return if entry.IsPlot then 1 elseif type(base) == "number" then base else 0
end

-- Solde des coups montrés d'avance : les PV du serveur ont baissé de `drop`. Un coup est soldé dès la moitié de ses dégâts
-- (la vitre se répare un peu entre deux envois).
local function settle(windowId: string, drop: number)
	local list = predicted[windowId]
	while list and #list > 0 and drop >= list[1].Damage / 2 do
		drop -= list[1].Damage
		table.remove(list, 1)
	end
end

-- Coups montrés d'avance encore en route (les plus vieux que PREDICT_SECONDS sont rendus), ou nil.
local function inFlight(windowId: string): { Predicted }?
	local list = predicted[windowId]
	if list == nil then
		return nil
	end
	local now = os.clock()
	while #list > 0 and now - list[1].At > PREDICT_SECONDS do
		table.remove(list, 1)
	end
	if #list == 0 then
		predicted[windowId] = nil
		return nil
	end
	return list
end

-- PV connus de la vitrine (les PV max si aucun coup n'a encore été reçu), moins les coups montrés d'avance.
local function hpOf(entry: Entry, maxHp: number): number
	local known = hpById[entry.Id]
	local hp = if known == nil then maxHp else math.min(known.hp, maxHp)
	local list = inFlight(entry.Id)
	if list == nil then
		return hp
	end
	local shown = hp
	for _, hit in list do
		shown -= hit.Damage
	end
	-- Jamais 0 d'avance : c'est le serveur qui casse la vitre.
	return math.max(shown, math.min(hp, math.max(1, maxHp * 0.01)))
end

------------------------------------------------------------------------------
-- Barre de PV (BB_WindowHP)
------------------------------------------------------------------------------

local function billboardTemplate(name: string): BillboardGui?
	local current: Instance? = ReplicatedStorage
	for _, segment in UI.BillboardFolder do
		current = if current then current:FindFirstChild(segment) else nil
	end
	local template = if current then current:FindFirstChild(name) else nil
	if template and template:IsA("BillboardGui") then
		return template
	end
	if IS_STUDIO and not templateWarned[name] then
		templateWarned[name] = true
		local consequence = if name == BILLBOARD_NAME then "pas de barre de PV" else `{BILLBOARD_NAME} à la place`
		print(`[WindowController] {name} absent de ReplicatedStorage.{table.concat(UI.BillboardFolder, ".")} : {consequence}`)
	end
	return nil
end

-- L-610 : BB_GlassHealth sur une boutique de joueur, interrupteur allumé et modèle livré ; sinon BB_WindowHP.
local function glassOn(): boolean
	return GlassHealth ~= nil
		and (FeaturesCfg.GlassHealthBar == true or (FeaturesCfg.GlassHealthBarDev == true and ProductIdsCfg.IsDev == true))
end

local function wantedKind(entry: Entry): string
	if entry.IsPlot and glassOn() and billboardTemplate(GlassHealth.Template) ~= nil then
		return KIND_GLASS
	end
	return KIND_WINDOW
end

-- Largeur de Fill pleine : attribut FillWidth (de Fill, de Bar ou du billboard), sinon la largeur du modèle.
local function fillWidthOf(gui: Instance, bar: Instance?, fill: GuiObject): number
	for _, holder in { fill, bar, gui } :: { Instance? } do
		local value = if holder then holder:GetAttribute(GlassHealth.FillWidthAttribute) else nil
		if type(value) == "number" and value > 0 then
			return value
		end
	end
	local scale = fill.Size.X.Scale
	return if scale > 0 then scale else 1
end

-- Prépare Bar, Fill et Flash de BB_GlassHealth : Fill et Flash ancrés à gauche (Flash prend la place de la part perdue).
local function setupGlass(entry: Entry, gui: BillboardGui)
	local bar = Find.path(gui, "Bar")
	local fill = Find.path(gui, "Bar.Fill")
	local label = Find.path(gui, "Bar.Label")
	local flash = Find.path(gui, "Bar.Flash")
	if bar and bar:IsA("GuiObject") then
		entry.Bar = bar
		entry.BarPosition = bar.Position
	end
	if fill and fill:IsA("GuiObject") then
		local width = fillWidthOf(gui, bar, fill)
		local left = fill.Position.X.Scale - fill.AnchorPoint.X * fill.Size.X.Scale
		if fill.AnchorPoint.X ~= 0 then
			fill.AnchorPoint = Vector2.new(0, fill.AnchorPoint.Y)
			fill.Position = UDim2.new(left, fill.Position.X.Offset, fill.Position.Y.Scale, fill.Position.Y.Offset)
		end
		entry.Fill = fill
		entry.FillHeight = fill.Size.Y
		entry.FillWidth = width
		entry.FillLeft = left
		entry.FillOffset = fill.Position.X.Offset
	end
	if label and label:IsA("TextLabel") then
		entry.Label = label
	end
	if flash and flash:IsA("GuiObject") then
		entry.Flash = flash
		entry.FlashHeight = flash.Size.Y
		entry.FlashY = flash.Position.Y
		flash.AnchorPoint = Vector2.new(0, flash.AnchorPoint.Y)
		flash.Visible = false
	end
end

------------------------------------------------------------------------------
-- L-889 : une seule barre, posée sur la vitre (Features.WindowHPOnGlass)
------------------------------------------------------------------------------

local function onGlassOn(): boolean
	return OnGlass ~= nil
		and (FeaturesCfg.WindowHPOnGlass == true or (FeaturesCfg.WindowHPOnGlassDev == true and ProductIdsCfg.IsDev == true))
end

local focus: Entry? = nil -- la barre suivie
local focusFade = 0 -- 0 à 1 : fondu d'entrée et de sortie
local focusAnchor: Vector3? = nil -- point affiché (lissé)
local focusImpact: Vector3? = nil -- point d'impact retenu (nil : le point visé)
local focusAlpha = -1 -- opacité posée
local focusStep: RBXScriptConnection? = nil
local aimPoint: Attachment? = nil

-- La barre suivie redevient une barre comme avant (cachée ; refresh décide ensuite).
local function releaseFocus()
	local entry = focus
	focus, focusFade, focusAnchor, focusImpact, focusAlpha = nil, 0, nil, nil, -1
	local step = focusStep
	focusStep = nil
	if step then
		step:Disconnect()
	end
	if entry == nil then
		return
	end
	local gui, look = entry.Billboard, entry.Look
	entry.Look = nil
	if gui == nil or look == nil then
		return
	end
	gui.Enabled = false
	gui.Size = look.Size
	gui.SizeOffset = look.SizeOffset
	gui.StudsOffset = look.StudsOffset
	gui.MaxDistance = look.MaxDistance
	gui.AlwaysOnTop = look.AlwaysOnTop
	gui.Adornee = look.Adornee :: any -- nil compris (accroche d'origine, que refresh revoit)
	for _, fade in look.Fades do
		(fade.Object :: any)[fade.Property] = fade.Value
	end
	local label = entry.Label
	if label then
		label.Visible = look.LabelVisible
	end
end

local function destroyBillboard(entry: Entry)
	if focus == entry then
		releaseFocus()
	end
	entry.Tune = nil
	local gui = entry.Billboard
	entry.Billboard, entry.Fill, entry.Label, entry.Bar, entry.Flash, entry.BarPosition = nil, nil, nil, nil, nil, nil
	entry.Kind, entry.Fraction = nil, nil
	entry.FillWidth, entry.FillLeft, entry.FillOffset = 1, 0, 0
	entry.PulseToken += 1
	if gui then
		gui:Destroy()
	end
end

-- L-610 : la part perdue (de `from` à `to`, en PV / PV max) flashe en blanc puis se vide en GlassHealth.FlashTime s,
-- pendant que Bar tremble de GlassHealth.ShakePixels px. Un nouveau coup reprend le flash là où il en est.
local function pulseLoss(entry: Entry, from: number, to: number)
	local flash, bar, base = entry.Flash, entry.Bar, entry.BarPosition
	local width = entry.FillWidth
	local top = from
	if flash and flash.Visible and width > 0 then
		top = math.max(top, (flash.Position.X.Scale - entry.FillLeft + flash.Size.X.Scale) / width)
	end
	entry.PulseToken += 1
	local token = entry.PulseToken
	local startWidth = math.max(0, (top - to) * width)
	local height, y = entry.FlashHeight, entry.FlashY
	if flash then
		flash.Position = UDim2.new(entry.FillLeft + to * width, entry.FillOffset, y.Scale, y.Offset)
		flash.Size = UDim2.new(startWidth, 0, height.Scale, height.Offset)
		flash.Visible = startWidth > 0
	end
	task.spawn(function()
		local start = os.clock()
		local duration = GlassHealth.FlashTime
		local px = GlassHealth.ShakePixels
		while entry.PulseToken == token do
			local t = (os.clock() - start) / duration
			if t >= 1 then
				break
			end
			if flash then
				(flash :: GuiObject).Size = UDim2.new(startWidth * (1 - t), 0, height.Scale, height.Offset)
			end
			if bar and base then
				local at = base :: UDim2
				(bar :: GuiObject).Position = UDim2.new(at.X.Scale, at.X.Offset + rng:NextInteger(-px, px), at.Y.Scale, at.Y.Offset + rng:NextInteger(-px, px))
			end
			RunService.Heartbeat:Wait()
		end
		if entry.PulseToken == token then
			if flash then
				flash.Visible = false
				flash.Size = UDim2.new(0, 0, height.Scale, height.Offset)
			end
			if bar and base then
				bar.Position = base
			end
		end
	end)
end

-- Pièce à laquelle accrocher la barre : la vitre elle-même, ou une pièce de la vitre si c'est un Model.
local function adorneeOf(window: Instance): BasePart?
	if window:IsA("BasePart") then
		return window
	end
	if window:IsA("Model") then
		local primary = window.PrimaryPart
		if primary then
			return primary
		end
		return window:FindFirstChildWhichIsA("BasePart", true)
	end
	return nil
end

local function windowBox(window: Instance): (CFrame?, Vector3?)
	if window:IsA("BasePart") then
		return window.CFrame, window.Size
	elseif window:IsA("Model") then
		return window:GetBoundingBox()
	end
	return nil, nil
end

-- Distance entre `position` et le point de la vitre le plus proche.
local function distanceTo(window: Instance, position: Vector3): number
	local cf, size = windowBox(window)
	if cf == nil or size == nil then
		return math.huge
	end
	local p = cf:PointToObjectSpace(position)
	local h = size / 2
	local closest = Vector3.new(math.clamp(p.X, -h.X, h.X), math.clamp(p.Y, -h.Y, h.Y), math.clamp(p.Z, -h.Z, h.Z))
	return (p - closest).Magnitude
end

-- HealthBarPoint de Clément dans la parcelle (Attachment, ou une pièce), cherché seulement quand il le faut.
local function plotPoint(entry: Entry): Instance?
	local point = entry.Point
	if point and not point:IsDescendantOf(Workspace) then
		entry.Point = nil
		entry.PointDirty = true
	end
	if entry.Point == nil and entry.PointDirty then
		entry.PointDirty = false
		local found = Find.path(entry.Model, HEALTH_BAR_POINT)
		if found and (found:IsA("Attachment") or found:IsA("BasePart")) and found:IsDescendantOf(Workspace) then
			entry.Point = found
		end
	end
	return entry.Point
end

-- Notre point fixe, posé une fois : centre de la façade (milieu de Bounds en largeur), à la hauteur et à la
-- profondeur du centre de la vitre. Les vantaux coulissent en largeur seulement (PlotDoorController) : même
-- la vitre ouverte, ou un seul vantail arrivé, donne la bonne hauteur. nil tant que Bounds ou la vitre manquent.
local function plotAnchor(entry: Entry): Attachment?
	if entry.Anchor then
		return entry.Anchor
	end
	local bounds = Find.path(entry.Model, BOUNDS_NAME)
	if bounds == nil or not bounds:IsA("BasePart") or adorneeOf(entry.Window) == nil then
		return nil
	end
	local cf = windowBox(entry.Window)
	if cf == nil then
		return nil
	end
	local frame = bounds.CFrame
	local center = frame:PointToObjectSpace(cf.Position)
	local anchor = Instance.new("Attachment")
	anchor.Name = `{BILLBOARD_NAME}_{entry.Id}`
	anchor.Position = frame:PointToWorldSpace(Vector3.new(0, center.Y, center.Z)) -- Terrain au centre du monde
	anchor.Parent = Workspace.Terrain
	entry.Anchor = anchor
	return anchor
end

-- Où accrocher la barre : HealthBarPoint s'il est là (02/12, L-588 : magasins PNJ compris) ; point fixe pour une
-- boutique de joueur ; sinon (ou en attendant) la vitre.
local function billboardAdornee(entry: Entry): Instance?
	if not entry.IsPlot then
		local point = plotPoint(entry)
		if point then
			return point
		end
	end
	if entry.IsPlot then
		local fixed: Instance? = plotPoint(entry) or plotAnchor(entry)
		if fixed then
			return fixed
		end
	end
	return adorneeOf(entry.Window)
end

local function rootPosition(): Vector3?
	local character = player.Character
	local root = if character then character:FindFirstChild("HumanoidRootPart") else nil
	if root and root:IsA("BasePart") then
		return root.Position
	end
	return nil
end

-- L-889 : réglages de la barre (attributs de la copie du modèle de Clément, sinon Config/Shatter.OnGlass), lus une fois.
local function tuneOf(entry: Entry): { [string]: number }
	local tune = entry.Tune
	if tune then
		return tune
	end
	local gui = entry.Billboard
	local values: { [string]: number } = {}
	for _, key in TUNE_KEYS do
		local value = if gui then gui:GetAttribute(key) else nil
		values[key] = if type(value) == "number" then value else (OnGlass :: any)[key]
	end
	if gui then
		entry.Tune = values
	end
	return values
end

-- Taille (part de la taille au contact) et opacité à `d` studs du point visé.
local function distanceCurve(tune: { [string]: number }, d: number): (number, number)
	local full, mid, far = tune.DistFull, tune.DistMid, tune.DistFar
	if d <= full then
		return 1, 1
	elseif d <= mid then
		local k = (d - full) / math.max(mid - full, 1e-3)
		return 1 + (tune.ScaleMid - 1) * k, 1 + (tune.AlphaMid - 1) * k
	elseif d <= far then
		local k = (d - mid) / math.max(far - mid, 1e-3)
		return tune.ScaleMid + (tune.ScaleFar - tune.ScaleMid) * k, tune.AlphaMid + (tune.AlphaFar - tune.AlphaMid) * k
	end
	return tune.ScaleFar, tune.AlphaFar
end

-- Distance au-delà de laquelle la barre est cachée : TutorialDistHide sur un magasin PNJ pendant la vitrine du tuto.
local function hideDistance(entry: Entry, tune: { [string]: number }): number
	local step = player:GetAttribute("TutorialStep")
	if not entry.IsPlot and type(step) == "number" and table.find(OnGlass.TutorialSteps, step) ~= nil then
		return math.max(tune.DistHide, tune.TutorialDistHide)
	end
	return tune.DistHide
end

-- Point de la vitre le plus proche de `position` (le point visé, comme HitController et WindowService).
local function closestPoint(window: Instance, position: Vector3): Vector3?
	local cf, size = windowBox(window)
	if cf == nil or size == nil then
		return nil
	end
	local p = cf:PointToObjectSpace(position)
	local h = size / 2
	return (cf:PointToWorldSpace(Vector3.new(math.clamp(p.X, -h.X, h.X), math.clamp(p.Y, -h.Y, h.Y), math.clamp(p.Z, -h.Z, h.Z))))
end

-- Largeur de la barre au contact, en pixels : OnGlass.WidthFraction de l'écran, entre MinWidthPx et MaxWidthPx.
local function baseWidth(): number
	local camera = Workspace.CurrentCamera
	local width = if camera then camera.ViewportSize.X else 0
	return math.clamp(width * OnGlass.WidthFraction, OnGlass.MinWidthPx, OnGlass.MaxWidthPx)
end

local function aimAttachment(): Attachment
	local anchor = aimPoint
	if anchor and anchor.Parent ~= nil then
		return anchor
	end
	local created = Instance.new("Attachment")
	created.Name = AIM_NAME
	created.Parent = Workspace.Terrain -- Terrain au centre du monde : Position = point du monde
	aimPoint = created
	return created
end

local function saveLook(entry: Entry, gui: BillboardGui): Look
	local fades: { Fade } = {}
	for _, object in gui:GetDescendants() do
		for _, rule in FADE_PROPS do
			if object:IsA(rule[1]) then
				local value = (object :: any)[rule[2]]
				if type(value) == "number" then
					table.insert(fades, { Object = object, Property = rule[2], Value = value })
				end
			end
		end
	end
	local label = entry.Label
	return {
		Size = gui.Size,
		SizeOffset = gui.SizeOffset,
		StudsOffset = gui.StudsOffset,
		MaxDistance = gui.MaxDistance,
		AlwaysOnTop = gui.AlwaysOnTop,
		Adornee = gui.Adornee,
		LabelVisible = if label then label.Visible else true,
		Fades = fades,
	}
end

local function applyAlpha(look: Look, alpha: number)
	for _, fade in look.Fades do
		(fade.Object :: any)[fade.Property] = 1 - (1 - fade.Value) * alpha
	end
end

-- Une image de la barre suivie : fondu, point, taille, opacité, texte.
-- Cantin (16/12) : vitrine cachée pour moi seul, de l'intérieur du magasin (NpcGlassController, WindowRegenHiddenInside) :
-- pas de barre de PV non plus.
local function hiddenForMe(entry: Entry): boolean
	return entry.Window:GetAttribute("HiddenInsideLocal") == true
end

local function stepFocus(dt: number)
	local entry = focus
	if entry == nil then
		return
	end
	local gui, look = entry.Billboard, entry.Look
	if gui == nil or look == nil or not onGlassOn() then
		releaseFocus()
		return
	end
	if entry.Window:GetAttribute(BROKEN_ATTRIBUTE) == true or maxHpOf(entry) <= 0 or hiddenForMe(entry) then
		releaseFocus()
		return
	end
	local tune = tuneOf(entry)
	local position = rootPosition()
	local d = if position then distanceTo(entry.Window, position) else math.huge
	if d <= hideDistance(entry, tune) then
		focusFade = math.min(1, focusFade + dt / OnGlass.FadeIn)
	else
		focusFade = math.max(0, focusFade - dt / OnGlass.FadeOut)
		if focusFade <= 0 then
			releaseFocus()
			return
		end
	end
	local target = focusImpact or (if position then closestPoint(entry.Window, position) else nil)
	-- Cantin 14/12 (T-823) : la barre se tient juste au-dessus de la tête du joueur (même X et Z sur la vitre), dans la vitre.
	if target and position then
		target = closestPoint(entry.Window, Vector3.new(target.X, position.Y + OnGlass.HeadLift, target.Z)) or target
	end
	local shown = focusAnchor
	if target then
		shown = if shown then shown:Lerp(target, 1 - math.exp(-3 * dt / OnGlass.Smooth)) else target
		focusAnchor = shown
	end
	local anchor = aimAttachment()
	if shown and anchor.Position ~= shown then
		anchor.Position = shown
	end
	if gui.Adornee ~= anchor then
		gui.Adornee = anchor
	end
	local scale, alpha = distanceCurve(tune, d)
	local base = baseWidth()
	local height = base * OnGlass.HeightRatio
	local size = UDim2.fromOffset(base * scale, height * scale)
	if gui.Size ~= size then
		gui.Size = size
	end
	-- Centre de la barre AimLiftPx × scale px au-dessus du point : en part de sa hauteur (height × scale).
	local lift = Vector2.new(0, tune.AimLiftPx / math.max(height, 1))
	if gui.SizeOffset ~= lift then
		gui.SizeOffset = lift
	end
	local label = entry.Label
	if label then
		label.Visible = look.LabelVisible and scale >= tune.LabelMinScale - 1e-6
	end
	local opacity = alpha * focusFade
	if math.abs(opacity - focusAlpha) > 0.005 then
		applyAlpha(look, opacity)
		focusAlpha = opacity
	end
	gui.Enabled = true
end

local refresh: (entry: Entry, position: Vector3?) -> () -- défini plus bas

-- La barre de `entry` devient la barre suivie (l'autre est rendue tout de suite : une seule barre à la fois).
local function setFocus(entry: Entry)
	if focus == entry then
		return
	end
	releaseFocus()
	local gui = entry.Billboard
	if gui == nil then
		return
	end
	focus = entry
	entry.Look = saveLook(entry, gui)
	gui.Enabled = false
	gui.StudsOffset = Vector3.zero
	gui.MaxDistance = math.huge
	gui.AlwaysOnTop = true -- Clément 13/12 (L-889) : la barre passe devant le nom des joueurs
	gui.Adornee = aimAttachment()
	focusStep = RunService.Heartbeat:Connect(stepFocus)
	refresh(entry, rootPosition()) -- texte et Fill à jour avant la première image
end

-- Chaque tour : la vitre la plus proche, à portée, devient la barre suivie (à SWITCH près, la barre suivie reste).
local function pickFocus(position: Vector3?)
	if not onGlassOn() then
		if focus then
			releaseFocus()
		end
		return
	end
	if position == nil then
		return
	end
	local best: Entry? = nil
	local bestDistance = math.huge
	for _, entry in entries do
		if entry.Billboard and entry.Window:GetAttribute(BROKEN_ATTRIBUTE) ~= true and maxHpOf(entry) > 0 then
			local d = distanceTo(entry.Window, position)
			if d <= hideDistance(entry, tuneOf(entry)) and d < bestDistance then
				best, bestDistance = entry, d
			end
		end
	end
	local current = focus
	if best == nil or best == current then
		return
	end
	if current and current.Billboard then
		local d = distanceTo(current.Window, position)
		if d <= hideDistance(current, tuneOf(current)) and d <= bestDistance + OnGlass.SwitchMargin then
			return
		end
	end
	setFocus(best :: Entry)
end

-- Coup du joueur local validé par le serveur sur `windowId` : sa barre devient la barre suivie, au point d'impact (pas
-- déplacée pour un écart de moins de HoldPx px à l'écran).
local function onOwnHit(windowId: string, point: Vector3)
	if not onGlassOn() then
		return
	end
	local entry = entries[windowId]
	if entry == nil or entry.Billboard == nil then
		return
	end
	setFocus(entry)
	if focus ~= entry then
		return
	end
	local current = focusImpact
	if current then
		local camera = Workspace.CurrentCamera
		if camera then
			local a = camera:WorldToViewportPoint(current)
			local b = camera:WorldToViewportPoint(point)
			local dx, dy = a.X - b.X, a.Y - b.Y
			if math.sqrt(dx * dx + dy * dy) < tuneOf(entry).HoldPx then
				return
			end
		end
	end
	focusImpact = point
end

-- Fissures de Clément du modèle (groupes nommés OnGlass.Cracks), cherchées quand il le faut.
local function crackGroups(entry: Entry): { Crack }
	if not entry.CracksDirty then
		return entry.Cracks
	end
	entry.CracksDirty = false
	entry.CrackKey = nil
	local list: { Crack } = {}
	for _, descendant in entry.Model:GetDescendants() do
		for _, spec in OnGlass.Cracks do
			if descendant.Name == spec.Name then
				table.insert(list, { Root = descendant, At = spec.At })
			end
		end
	end
	entry.Cracks = list
	return list
end

local function setLocalHidden(object: Instance, modifier: number)
	if object:IsA("BasePart") or object:IsA("Decal") then
		(object :: any).LocalTransparencyModifier = modifier
	end
end

-- Fissures montrées selon PV / PV max (`fraction`, nil : vitre cassée), posées seulement quand ça change.
local function updateCracks(entry: Entry, fraction: number?)
	if not onGlassOn() then
		return
	end
	local groups = crackGroups(entry)
	if #groups == 0 then
		return
	end
	local key = fraction or -1
	if entry.CrackKey == key then
		return
	end
	entry.CrackKey = key
	for _, crack in groups do
		local shown = fraction ~= nil and fraction < 1 - 1e-6 and fraction <= crack.At + 1e-6
		local modifier = if shown then 0 else 1
		setLocalHidden(crack.Root, modifier)
		for _, descendant in crack.Root:GetDescendants() do
			setLocalHidden(descendant, modifier)
		end
	end
end

local function makeBillboard(entry: Entry)
	if entry.Billboard or playerGui == nil then
		return
	end
	local kind = wantedKind(entry)
	local name = if kind == KIND_GLASS then GlassHealth.Template else BILLBOARD_NAME
	local template = billboardTemplate(name)
	if template == nil then
		return
	end
	local adornee = billboardAdornee(entry)
	if adornee == nil then
		return
	end
	local gui = template:Clone()
	gui.Name = `{name}_{entry.Id}`
	gui.Adornee = adornee
	gui.ResetOnSpawn = false
	gui.Enabled = false
	if kind == KIND_GLASS then
		setupGlass(entry, gui)
	else
		-- L-678 : barre à l'échelle de la vitre (Features.WindowHPScale) ; éteint, taille du modèle.
		local width = HPBarScale.windowWidth(entry.Window, entry.Model:GetPivot())
		if width then
			HPBarScale.apply(gui, width)
		end
		-- Cantin 11/12 : boutique de joueur seulement, 2 fois plus grande (Features.PlotHPBarBig) ; magasins PNJ inchangés.
		if entry.IsPlot then
			HPBarScale.plotBig(gui)
		end
		local fill = Find.path(gui, "Fill")
		local label = Find.path(gui, "Label")
		if fill and fill:IsA("GuiObject") then
			entry.Fill = fill
			entry.FillHeight = fill.Size.Y
		end
		if label and label:IsA("TextLabel") then
			entry.Label = label
		end
	end
	entry.Kind = kind
	entry.Fraction = nil
	gui.Parent = playerGui
	entry.Billboard = gui
end

function refresh(entry: Entry, position: Vector3?)
	-- Vitre en Model (parcelles de Clément, PlotDoor.Window) : avec le streaming, le Model arrive avant ses
	-- pièces, donc pas d'Adornee au premier essai ; on recrée ou raccroche la barre dès qu'une pièce est là.
	-- Boutique de joueur : revue à chaque tour, pour passer de la vitre (en attendant) au point fixe.
	-- L-610 : interrupteur basculé, ou BB_GlassHealth livré ou retiré : la barre est refaite avec le bon modèle.
	if entry.Billboard and entry.IsPlot and entry.Kind ~= wantedKind(entry) then
		destroyBillboard(entry)
	end
	if entry.Billboard == nil then
		makeBillboard(entry)
	end
	-- L-889 : fissures de Clément, avec ou sans barre.
	local maxHp = maxHpOf(entry)
	local broken = entry.Window:GetAttribute(BROKEN_ATTRIBUTE) == true or maxHp <= 0
	updateCracks(entry, if broken then nil else math.clamp(hpOf(entry, maxHp) / maxHp, 0, 1))
	local gui = entry.Billboard
	if gui == nil then
		return
	end
	-- L-889 : la barre suivie est accrochée à notre point sur la vitre (stepFocus).
	local followed = focus == entry
	local adornee: Instance? = gui.Adornee
	if not followed and (entry.IsPlot or adornee == nil or not adornee:IsDescendantOf(Workspace)) then
		local wanted = billboardAdornee(entry)
		if wanted and wanted ~= adornee then
			gui.Adornee = wanted
		end
	end
	if broken or hiddenForMe(entry) then
		gui.Enabled = false
		return
	end
	local hp = hpOf(entry, maxHp)
	local fraction = math.clamp(hp / maxHp, 0, 1)
	local damaged = fraction < 1 - 1e-6
	local glass = entry.Kind == KIND_GLASS
	local wasVisible = gui.Enabled
	if onGlassOn() then
		-- L-889 : une seule barre ; stepFocus la montre et la cache.
		if not followed then
			gui.Enabled = false
			return
		end
	else
		local showDistance = if glass then GlassHealth.ShowDistance else HPBar.ShowDistance
		local near = position ~= nil and distanceTo(entry.Window, position) <= showDistance
		gui.Enabled = damaged or near
		if not gui.Enabled then
			return
		end
	end
	local label = entry.Label
	if label then
		label.Text = if glass then `{Format.hp(hp)}/{Format.hp(maxHp)} HP` else `{Format.hp(hp)} / {Format.hp(maxHp)}`
	end
	local fill = entry.Fill
	local previous = entry.Fraction
	if fill and previous ~= fraction then
		local target = UDim2.new(fraction * entry.FillWidth, 0, entry.FillHeight.Scale, entry.FillHeight.Offset)
		if glass and wasVisible and previous ~= nil and fraction < previous then
			fill.Size = target -- L-610 : la part perdue flashe en blanc à la place
			pulseLoss(entry, previous, fraction)
		elseif wasVisible and previous ~= nil then
			TweenService:Create(fill, TweenInfo.new(HPBar.TweenTime), { Size = target }):Play()
		else
			fill.Size = target
		end
		entry.Fraction = fraction
	end
end

local function refreshAll()
	local position = rootPosition()
	pickFocus(position) -- L-889 (interrupteur coupé : rend la barre suivie, s'il y en a une)
	for _, entry in entries do
		refresh(entry, position)
	end
end

------------------------------------------------------------------------------
-- Registre des vitrines
------------------------------------------------------------------------------

local function windowOf(model: Instance): Instance?
	local object = model:FindFirstChild(WINDOW_NAME) or model:FindFirstChild(WINDOW_NAME, true)
	if object and (object:IsA("BasePart") or object:IsA("Model")) then
		return object
	end
	return nil
end

local function removeEntry(entry: Entry)
	if entryByModel[entry.Model] == entry then
		entryByModel[entry.Model] = nil
	end
	if entries[entry.Id] ~= entry then
		return
	end
	entries[entry.Id] = nil
	for _, connection in entry.Connections do
		connection:Disconnect()
	end
	table.clear(entry.Connections)
	destroyBillboard(entry)
	local anchor = entry.Anchor
	entry.Anchor = nil
	entry.Point = nil
	if anchor then
		anchor:Destroy()
	end
	emitId(removedListeners, entry.Id)
end

local track: (model: Instance) -> () -- défini plus bas ; rappelé quand la vitre sort du streaming (a504)

-- Modèle encore dans la map et encore tagué : sa vitre peut revenir (a504).
local function stillWatched(model: Instance): boolean
	if not model:IsDescendantOf(Workspace) then
		return false
	end
	for _, tag in WINDOW_TAGS do
		if CollectionService:HasTag(model, tag) then
			return true
		end
	end
	return false
end

local function addEntry(id: string, window: Instance, model: Model)
	local previous = entries[id]
	if previous then
		removeEntry(previous)
	end
	local entry: Entry = {
		Id = id,
		Window = window,
		Model = model,
		WasBroken = window:GetAttribute(BROKEN_ATTRIBUTE) == true,
		Billboard = nil,
		Fill = nil,
		Label = nil,
		FillHeight = UDim.new(1, 0),
		Fraction = nil,
		IsPlot = CollectionService:HasTag(model, PLOT_TAG),
		Point = nil,
		PointDirty = true,
		Anchor = nil,
		Connections = {},
		Kind = nil,
		Bar = nil,
		Flash = nil,
		FillWidth = 1,
		FillLeft = 0,
		FillOffset = 0,
		BarPosition = nil,
		FlashHeight = UDim.new(1, 0),
		FlashY = UDim.new(0, 0),
		PulseToken = 0,
		Tune = nil,
		Look = nil,
		Cracks = {},
		CracksDirty = true,
		CrackKey = nil,
	}
	entries[id] = entry
	entryByModel[model] = entry
	do
		-- HealthBarPoint qui arrive avec le streaming (ou livré plus tard) : à chercher au prochain tour. 02/12 (L-588) :
		-- magasins PNJ compris.
		table.insert(
			entry.Connections,
			model.DescendantAdded:Connect(function(descendant: Instance)
				if descendant.Name == HEALTH_BAR_POINT then
					entry.PointDirty = true
				end
				-- L-889 : un groupe de fissures, ou une de ses pièces (streaming), arrive : fissures à reposer.
				if onGlassOn() and not entry.CracksDirty then
					local current: Instance? = descendant
					while current and current ~= model do
						if string.sub(current.Name, 1, #CRACK_PREFIX) == CRACK_PREFIX then
							entry.CracksDirty = true
							break
						end
						current = current.Parent
					end
				end
			end)
		)
	end
	table.insert(
		entry.Connections,
		window:GetAttributeChangedSignal(BROKEN_ATTRIBUTE):Connect(function()
			local broken = window:GetAttribute(BROKEN_ATTRIBUTE) == true
			local rebuilt = entry.WasBroken and not broken
			entry.WasBroken = broken
			if rebuilt then
				predicted[id] = nil
				local maxHp = maxHpOf(entry)
				hpById[id] = { hp = maxHp, maxHp = maxHp }
				emitId(rebuiltListeners, id)
			end
			refresh(entry, rootPosition())
		end)
	)
	table.insert(
		entry.Connections,
		window:GetAttributeChangedSignal(MAX_HP_ATTRIBUTE):Connect(function()
			refresh(entry, rootPosition())
		end)
	)
	table.insert(
		entry.Connections,
		window.AncestryChanged:Connect(function()
			if window.Parent == nil then
				removeEntry(entry) -- vitre retirée du modèle
				-- a504 : la pièce Window sort seule du streaming (le modèle reste là et tagué) ; elle revient en
				-- nouvel objet avec le même WindowId. On réécoute le modèle (track) pour refaire la barre à son
				-- retour ; les PV connus restent dans hpById.
				if stillWatched(model) then
					track(model)
				end
			end
		end)
	)
	makeBillboard(entry)
	refresh(entry, rootPosition())
end

local function stopWaiting(model: Instance)
	local connection = waiting[model]
	if connection then
		connection:Disconnect()
		waiting[model] = nil
	end
end

-- Enregistre la vitre du modèle dès qu'elle a son WindowId (elle peut arriver plus tard : streaming).
function track(model: Instance)
	if not model:IsA("Model") or entryByModel[model] ~= nil then
		return
	end
	local window = windowOf(model)
	local id = if window then window:GetAttribute(WINDOW_ID_ATTRIBUTE) else nil
	if window and type(id) == "string" and id ~= "" then
		stopWaiting(model)
		addEntry(id, window, model :: Model)
		return
	end
	if waiting[model] then
		return
	end
	if window then
		waiting[model] = window:GetAttributeChangedSignal(WINDOW_ID_ATTRIBUTE):Connect(function()
			stopWaiting(model)
			track(model)
		end)
	else
		waiting[model] = model.DescendantAdded:Connect(function(descendant: Instance)
			if descendant.Name == WINDOW_NAME then
				stopWaiting(model)
				track(model)
			end
		end)
	end
end

local function untrack(model: Instance)
	stopWaiting(model)
	local entry = entryByModel[model]
	if entry then
		removeEntry(entry)
	end
end

------------------------------------------------------------------------------
-- API
------------------------------------------------------------------------------

function WindowController.GetHP(windowId: string): (number?, number?)
	local entry = hpById[windowId]
	if entry == nil then
		return nil, nil
	end
	return entry.hp, entry.maxHp
end

-- Cantin 21/12 : coup du joueur local parti à l'instant sur `windowId` ; sa barre baisse sans attendre le serveur.
function WindowController.PredictHit(windowId: string)
	local entry = entries[windowId]
	if entry == nil or entry.Window:GetAttribute(BROKEN_ATTRIBUTE) == true then
		return
	end
	local damage = expectedDamage(entry)
	if damage <= 0 then
		return
	end
	local list = predicted[windowId] or {}
	predicted[windowId] = list
	table.insert(list, { At = os.clock(), Damage = damage })
	refresh(entry, rootPosition())
end

function WindowController.WouldBreak(windowId: string): boolean
	local entry = entries[windowId]
	if entry == nil or entry.Window:GetAttribute(BROKEN_ATTRIBUTE) == true then
		return false
	end
	local maxHp = maxHpOf(entry)
	local damage = expectedDamage(entry)
	if maxHp <= 0 or damage <= 0 then
		return false
	end
	local known = hpById[windowId]
	local hp = if known == nil then maxHp else math.min(known.hp, maxHp)
	local list = inFlight(windowId)
	if list then
		for _, hit in list do
			hp -= hit.Damage
		end
	end
	return hp <= damage
end

function WindowController.GetFraction(windowId: string): number
	local entry = entries[windowId]
	if entry and entry.Window:GetAttribute(BROKEN_ATTRIBUTE) == true then
		return 0
	end
	local known = hpById[windowId]
	if known and known.maxHp > 0 then
		return math.clamp(known.hp / known.maxHp, 0, 1)
	end
	return 1
end

function WindowController.GetWindow(windowId: string): (Instance?, Model?)
	local entry = entries[windowId]
	if entry == nil or entry.Window.Parent == nil then
		return nil, nil
	end
	return entry.Window, entry.Model
end

function WindowController.OnHP(listener: HPListener): () -> ()
	return subscribe(hpListeners, listener)
end

function WindowController.OnHit(listener: HitListener): () -> ()
	return subscribe(hitListeners, listener)
end

function WindowController.OnBroken(listener: BrokenListener): () -> ()
	return subscribe(brokenListeners, listener)
end

function WindowController.OnRebuilt(listener: IdListener): () -> ()
	return subscribe(rebuiltListeners, listener)
end

function WindowController.OnRemoved(listener: IdListener): () -> ()
	return subscribe(removedListeners, listener)
end

-- Registre prêt avant les Start : les autres contrôleurs peuvent appeler GetWindow tout de suite.
function WindowController.Init()
	for _, tag in WINDOW_TAGS do
		for _, model in CollectionService:GetTagged(tag) do
			track(model)
		end
		CollectionService:GetInstanceAddedSignal(tag):Connect(track)
		CollectionService:GetInstanceRemovedSignal(tag):Connect(untrack)
	end
end

function WindowController.Start()
	local Net = require(Shared:WaitForChild("Net"):WaitForChild("Net")) :: any

	Net.Client.WindowHP:Connect(function(windowId: string, hp: number, maxHp: number)
		local before = hpById[windowId]
		settle(windowId, (if before then before.hp else maxHp) - hp) -- Cantin 21/12
		hpById[windowId] = { hp = hp, maxHp = maxHp }
		for _, listener in table.clone(hpListeners) do
			task.spawn(listener, windowId, hp, maxHp)
		end
		local entry = entries[windowId]
		if entry then
			refresh(entry, rootPosition())
		end
	end)

	Net.Client.WindowHit:Connect(function(windowId: string, point: Vector3, hitter: Player?, damage: number?)
		local hitEntry = entries[windowId]
		if hitEntry == nil then
			return -- cible d'événement (camion) ou vitrine pas encore là : rien à creuser
		end
		if hitter == player and damage ~= nil then
			ownDamage[hitEntry.IsPlot] = { Damage = damage, Base = player:GetAttribute("Damage") } -- Cantin 21/12
		end
		for _, listener in table.clone(hitListeners) do
			task.spawn(listener, windowId, point, hitter)
		end
		if hitter == player then
			onOwnHit(windowId, point) -- L-889
		end
	end)

	Net.Client.WindowBroken:Connect(function(windowId: string, impactPoint: Vector3, breaker: Player?)
		local known = hpById[windowId]
		if known then
			known.hp = 0
		end
		predicted[windowId] = nil
		local entry = entries[windowId]
		if entry then
			entry.WasBroken = true
			refresh(entry, rootPosition())
		end
		for _, listener in table.clone(brokenListeners) do
			task.spawn(listener, windowId, impactPoint, breaker)
		end
	end)

	-- Barres de PV : il faut le PlayerGui du joueur.
	playerGui = player:WaitForChild("PlayerGui")
	for _, entry in entries do
		makeBillboard(entry)
	end
	while true do
		task.wait(HPBar.UpdateInterval)
		refreshAll()
	end
end

return WindowController
