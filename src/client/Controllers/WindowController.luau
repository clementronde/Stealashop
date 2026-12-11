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
--
-- API (client) :
--   WindowController.GetHP(windowId) -> (hp: number?, maxHp: number?)
--       Derniers PV reçus ; nil tant que la vitrine n'a jamais été touchée.
--   WindowController.GetFraction(windowId) -> number
--       PV / PV max : 1 sans nouvelles (vitre pleine), 0 si elle est cassée.
--   WindowController.GetWindow(windowId) -> (window: Instance?, model: Model?)
--       L'objet `Window` (Part, MeshPart ou Model) et son magasin ou sa parcelle, s'ils sont là.
--   WindowController.OnHP(fn(windowId, hp, maxHp)) -> déconnexion
--   WindowController.OnHit(fn(windowId, point, hitter: Player?)) -> déconnexion
--       Coups validés sur une vitrine du registre, celui qui casse compris (envoyé juste avant
--       WindowBroken, mais non fiable : il peut aussi arriver juste après OnBroken).
--   WindowController.OnBroken(fn(windowId, impactPoint)) -> déconnexion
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

type HPListener = (windowId: string, hp: number, maxHp: number) -> ()
type HitListener = (windowId: string, point: Vector3, hitter: Player?) -> ()
type BrokenListener = (windowId: string, impactPoint: Vector3) -> ()
type IdListener = (windowId: string) -> ()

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

-- PV connus de la vitrine (les PV max si aucun coup n'a encore été reçu).
local function hpOf(entry: Entry, maxHp: number): number
	local known = hpById[entry.Id]
	if known == nil then
		return maxHp
	end
	return math.min(known.hp, maxHp)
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

local function destroyBillboard(entry: Entry)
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

local function refresh(entry: Entry, position: Vector3?)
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
	local gui = entry.Billboard
	if gui == nil then
		return
	end
	local adornee: Instance? = gui.Adornee
	if entry.IsPlot or adornee == nil or not adornee:IsDescendantOf(Workspace) then
		local wanted = billboardAdornee(entry)
		if wanted and wanted ~= adornee then
			gui.Adornee = wanted
		end
	end
	local maxHp = maxHpOf(entry)
	if entry.Window:GetAttribute(BROKEN_ATTRIBUTE) == true or maxHp <= 0 then
		gui.Enabled = false
		return
	end
	local hp = hpOf(entry, maxHp)
	local fraction = math.clamp(hp / maxHp, 0, 1)
	local damaged = fraction < 1 - 1e-6
	local glass = entry.Kind == KIND_GLASS
	local showDistance = if glass then GlassHealth.ShowDistance else HPBar.ShowDistance
	local near = position ~= nil and distanceTo(entry.Window, position) <= showDistance
	local wasVisible = gui.Enabled
	gui.Enabled = damaged or near
	if not gui.Enabled then
		return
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
		hpById[windowId] = { hp = hp, maxHp = maxHp }
		for _, listener in table.clone(hpListeners) do
			task.spawn(listener, windowId, hp, maxHp)
		end
		local entry = entries[windowId]
		if entry then
			refresh(entry, rootPosition())
		end
	end)

	Net.Client.WindowHit:Connect(function(windowId: string, point: Vector3, hitter: Player?)
		if entries[windowId] == nil then
			return -- cible d'événement (camion) ou vitrine pas encore là : rien à creuser
		end
		for _, listener in table.clone(hitListeners) do
			task.spawn(listener, windowId, point, hitter)
		end
	end)

	Net.Client.WindowBroken:Connect(function(windowId: string, impactPoint: Vector3)
		local known = hpById[windowId]
		if known then
			known.hp = 0
		end
		local entry = entries[windowId]
		if entry then
			entry.WasBroken = true
			refresh(entry, rootPosition())
		end
		for _, listener in table.clone(brokenListeners) do
			task.spawn(listener, windowId, impactPoint)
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
