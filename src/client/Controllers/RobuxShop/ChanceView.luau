--!strict
-- RobuxShop/ChanceView (client, L-583 ; plan de sortie section 6 : « Détails des chances » avant l'achat) : module d'aide de
-- RobuxShopController (sous-dossier : le Loader ne le démarre pas). Interrupteur Features.ChanceDetailsView /
-- ChanceDetailsViewDev (Monetization.ChanceView).
--
-- La vue des vraies chances d'une offre Robux qui change ou donne quelque chose au hasard (×2, ×4, ×8 Server Luck, ×3 Luck,
-- caisse exclusive), ouverte par le bouton « Chances » de sa carte, AVANT l'achat. Tous les nombres viennent de
-- Shared/ChanceDetails (ForOffer, Text) : rien n'est recalculé ici. Colonnes : Now (situation actuelle du joueur,
-- ChanceDetails.PartsOf), After (juste après l'achat envisagé), Active (Server Luck en file seulement : quand le boost
-- acheté tournera). Par offre :
--   - Server Luck : ligne de file (« ×4 active · your ×2 takes over next », « … is queued »), Shelf = rareté du prochain
--     colis mis en rayon dans la zone (les colis déjà en rayon gardent la leur), puis pour la caisse choisie (BoxTabs) la
--     rareté de l'objet (Rarities) et chaque objet, toutes versions (Items) ;
--   - ×3 Luck : la même chose sans Shelf (ses effets propres seulement) ;
--   - caisse exclusive : chaque objet et chaque rareté sur une caisse, colonne Now seulement (chances fixes).
-- La zone (ZoneBar) part de celle donnée par api.zone() (la zone où se trouve le joueur, sinon la dernière traversée), sinon
-- la zone 1 ; PrevButton et NextButton la changent. La caisse montrée part de la plus fréquente en rayon dans la zone.
-- Écran UI_ChanceDetails de Clément s'il est livré avec ses éléments obligatoires (Contract/UI), sinon une version grise
-- du code aux mêmes noms (attribut CodeFallback) ; le code ne touche que les textes, la visibilité, les clones des Template,
-- l'attribut Selected des onglets (couleur seulement dans la version grise) et Enabled. Il ne vend rien et n'envoie rien.
--
-- L-885 (Features.ChanceDropScreen) : titre « DROP CHANCES (%) » ; l'écran s'ouvre sur la meilleure zone du joueur (la plus
-- haute zone de ses objets, InventoryState, ou celle où il se trouve) ; pourcentages de ChanceDetails.Texts (jamais « < »,
-- somme 100 % par colonne) et mention « Probabilities are rounded… » (Root.RoundNote s'il existe, sinon à la suite de Note).
-- Coupé : comme avant.
-- Chantier de fidélité du 16/12, lot D (F-042, Features.F2RPressedStates / …Dev, Controllers/UI/PressedState) : onglets de
-- caisse à Relief et Pressed (Template F2R) : l'onglet de la caisse montrée enfoncé, les autres en relief. Coupé, ou
-- onglets sans Relief / Pressed (version grise) : comme avant.
-- Cantin 18/12 (Features.OddsViewFix / …Dev) : l'écran de Clément n'a ni UIListLayout ni zone qui défile, et garde ses
-- lignes d'exemple Preview_* (objets de démonstration étrangers à l'offre), seules visibles avant ce correctif (les clones
-- s'empilaient sous la première). Allumé : Preview_* retirées de la copie du joueur (onglets, Shelf, Rarities, Items),
-- clones posés l'un sous l'autre au pas de ses exemples (Preview_2 - Preview_1, sinon la hauteur du Template), resserrés
-- (pas et hauteur) s'ils dépassent leur cadre ; caisse : section Items seule ; Server Luck et ×3 Luck : Rarities (et
-- Shelf) seules, aucune ligne d'objet ; ColAfter / ColWhenActive (titres de Clément, frères de Heading) cachés sans leur
-- colonne. Coupé : comme avant.
-- Cantin 18/12 (Features.OddsConform / …Dev ; Shared/ChanceDetails, C1 et C2) : vue du gamepass ×2 Luck permanent (note
-- « Only you · forever ») ; pour un joueur qui a le crochetage, onglets « Lockpick 0/4 » à « 4/4 » clonés du Template des
-- onglets de caisse (BoxTabs, mêmes gabarit, attribut Selected et PressedState, après les caisses ; Pick_<n>), 0/4 au
-- départ : toutes les colonnes au résultat choisi (ChanceDetails.ForOffer(…, picks)) et une note qui le dit ; sans la
-- compétence, la note « No lockpick ». Server Luck : lignes de mutation d'effet (offer.Mutations : « Mutation: Shiny »…,
-- « No mutation ») clonées du Template de Rarities sous les raretés (Mutation_<Id>), leurs pourcentages écrits à part (somme
-- 100 % par colonne). Coupé : comme avant.
-- L-970 (Clément, 22/12) : ces onglets vont dans sa rangée Root.PickTabs et ces lignes (mutations et classes de poids) dans sa
-- section Root.Mutations dès que leur Template est posé (mêmes enfants que ceux de BoxTabs et de Rarities), l'un sans
-- l'autre s'il le faut ; sinon dans BoxTabs et sous les raretés, comme avant. Les chances sont les mêmes.
-- 24/12 (L-970) : une section dont le Heading n'a pas NowTitle, AfterTitle ou WhenActiveTitle a ses titres dans ColNow,
-- ColAfter et ColWhenActive, écrits « NOW » et « AFTER » par Clément alors que les colonnes sont « sans » et « avec » le boost
-- (OddsWithoutWith) : le code y écrit « WITHOUT » et « WITH ».
-- OddsWithoutWith coupé : les textes de Clément, justes alors, sont rendus ; caisse ou ChanceHeadingTitles coupé :
-- tous ses textes.
-- 24/12 (L-970, textes trop longs au téléphone) : la troisième colonne dit « WHEN ACTIVE », partout ; la note tient sur deux lignes
-- (noteFor) : ce que l'offre change (somme des ×N, durée), puis à quel crochetage valent ces chances et leur arrondi.
-- L-1035 : les six paliers de Luck permanente (×2 à ×64) ont cette vue, sans puis avec le palier de la carte. Caisse exclusive : dès
-- que la chance du joueur vide une rareté (ses lignes : 0 %, le vrai tirage), la note dit la plus basse qui sort encore.
--
-- L-1050 point 9 (Clément, 25/12 : « la boutique défile derrière le panneau » ; Features.Screens2512 / …Dev, lu à l'ouverture) : cet
-- écran est à part, au-dessus de la boutique, et rien dans sa fenêtre n'arrête la molette ni le doigt : la liste d'en dessous les
-- recevait. api.scroller donne cette liste : ScrollingEnabled coupé tant que la vue est ouverte, puis rendu (Close, écran éteint par
-- un autre code, écran refait).
--
-- API :
--   ChanceView.ScreenName      "UI_ChanceDetails"
--   ChanceView.FallbackName    "UI_ChanceDetailsFallback" (écran de Clément présent mais incomplet)
--   ChanceView.Open(key, api)  key = clé de l'offre (ServerLuck2, Luck3, Crate…) ; api = { zone: () -> number?,
--                                    displayOrder: number?,   -- version grise : au-dessus de cet ordre (la boutique)
--                                    scroller: (() -> ScrollingFrame?)? }  -- la liste qui défile derrière
--   ChanceView.Close()
--   ChanceView.IsOpen() -> boolean
--   ChanceView.Concerns(key) -> boolean   offre au hasard (ChanceDetails.OfferKind) : elle porte le bouton « Odds »
--   ChanceView.Key() -> string?   l'offre montrée (vue ouverte)
--   ChanceView.Refresh()          appelé chaque seconde par la boutique (bonus qui commencent ou finissent, file)

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = Shared:WaitForChild("Config")
local Monetization = require(Config:WaitForChild("Monetization")) :: any
local Items = require(Config:WaitForChild("Items")) :: any
local Rarities = require(Config:WaitForChild("Rarities")) :: any
local ShelfOpen = require(Config:WaitForChild("ShelfOpen")) :: any
local Zones = require(Config:WaitForChild("Zones")) :: any
local ChanceDetails = require(Shared:WaitForChild("ChanceDetails")) :: any
local Find = require(Shared:WaitForChild("Contract"):WaitForChild("Find")) :: any
local LiveFeatures = require(Shared:WaitForChild("LiveFeatures")) :: any
local InventoryState = require(Shared:WaitForChild("InventoryState")) :: any
-- Lot D (F-042) : Controllers/UI/PressedState s'il est là ; absent (bancs à liste de modules fixe) : comme avant.
local PressedState: any = (function(): any
	local ok, result = pcall(function(): any
		local ui = script.Parent.Parent:FindFirstChild("UI")
		local module = if ui then ui:FindFirstChild("PressedState") else nil
		if module == nil or not module:IsA("ModuleScript") then
			return nil
		end
		return (require :: any)(module)
	end)
	return if ok and type(result) == "table" then result else nil
end)()

-- Features.ScreenFixes2212 : l'écran se lit et s'éteint par Controllers/UI/HudMask : éteint pendant un masque du HUD qui le cache,
-- il ne revient pas à la fin. Coupé ou sans HudMask (bancs à liste de modules fixe) : Enabled, comme avant.
local function maskApi(): any
	local ok, api = pcall(function(): any
		return (require :: any)(script.Parent.Parent:FindFirstChild("UI"):FindFirstChild("HudMask"))
	end)
	return if ok and type(api) == "table" and (api :: any).FixesOn ~= nil and (api :: any).FixesOn() then api else nil
end

local function isShown(screen: ScreenGui): boolean
	local api = maskApi()
	return if api then api.IsShown(screen) else screen.Enabled
end

local function turnOff(screen: ScreenGui)
	local api = maskApi()
	if api then
		api.SetShown(screen, false)
	else
		screen.Enabled = false
	end
end

export type Api = {
	zone: () -> number?,
	displayOrder: number?,
	scroller: (() -> ScrollingFrame?)?,
}

local SCREEN_NAME = "UI_ChanceDetails"
local FALLBACK_NAME = "UI_ChanceDetailsFallback"
local CODE_FALLBACK_ATTRIBUTE = "CodeFallback"
local SELECTED_ATTRIBUTE = "Selected" -- onglet de la caisse montrée (BoxTabs)
local FALLBACK_DISPLAY_ORDER = 41 -- V0 : version grise sans ordre donné
local MIN_BUTTON_SIZE = Vector2.new(0, 44) -- au moins 44 px de haut sur téléphone
-- Textes en anglais (L-036). V0 du chef code (08/12), d'après L-583 (« Real chances (%) », « takes over next », « is
-- queued », mention des colis déjà en rayon).
local TEXT = {
	Title = "Real chances (%%) · %s",
	Close = "Close",
	Prev = "<",
	Next = ">",
	Zone = "Zone %d",
	Box = "%s box",
	Now = "Now",
	After = "After buying",
	With = "With %s",
	Active = "WHEN ACTIVE",
	Chance = "Chance",
	ServerStarts = "Whole server · starts right away",
	ServerExtends = "×%s active · your ×%s extends it",
	ServerNext = "×%s active · your ×%s takes over next",
	ServerQueued = "×%s active · your ×%s is queued",
	Personal = "Only you · %s min",
	Crate = "Chance of each item in one crate",
	-- L-1035 : caisse à la chance du joueur (×N) ; CrateBetter : la plus basse rareté qui sort encore
	CrateLuck = "Chance of each item at Luck ×%s",
	CrateBetter = "Luck ×%s: always %s or better",
	PerCrate = "Odds per crate",
	Shelf = "Next box put on the shelves · zone %d (boxes already there keep their rarity)",
	Rarities = "Item rarity · %s",
	Items = "Each item (all versions) · %s",
	CrateRarities = "Item rarity",
	CrateItems = "Each item",
	-- L-885 (Features.ChanceDropScreen)
	DropTitle = "DROP CHANCES (%)",
	Rounding = "Probabilities are rounded to 4 decimal places after the first non-zero digit.", -- Root.RoundNote
	Rounded = "Rounded to 5 digits", -- L-970 : la même chose, dans Note
	RoundedEnd = "%s · rounded to 5 digits",
	-- Cantin 18/12 (Features.OddsConform)
	Forever = "Only you · forever",
	PickTab = "Lockpick %d/%d",
	PickNote = "Lockpick %d/%d",
	NoPick = "No lockpick",
	Mutation = "Mutation: %s",
	NoMutation = "No mutation",
	-- Cantin 18/12 (Features.LuckP3) : classes de poids de l'objet tiré (ChanceDetails.Weights)
	-- Luck P3 additive (validation finale de Cantin, 18/12 nuit) : règle de cumul et somme des ×N de chaque colonne (offer.Sums)
	Sums = "Luck bonuses add up: ×%s now → ×%s after",
	SumsActive = "Luck bonuses add up: ×%s now → ×%s after → ×%s when active",
	-- Cantin 18/12 (Features.OddsWithoutWith : offer.WithoutWith) : colonnes sans / avec le boost de l'offre
	Without = "WITHOUT",
	WithBoost = "WITH",
	SumsWith = "%s adds up: ×%s → ×%s, %s", -- L-970 : « Your Luck adds up: ×2 → ×4, forever »
	Luck = "Luck",
	YourLuck = "Your Luck",
	Weights = { Normal = "Weight: under 250 kg", Huge = "Weight: Huge (250 kg+)", Colossal = "Weight: Colossal (2.5 t+)", Titan = "Weight: Titan (50 t+)", Cosmic = "Weight: Cosmic (100 t+)" },
}
local ROUND_NOTE = "RoundNote" -- L-885 : élément facultatif de Clément (hors contrat) ; sinon la mention suit Note
local PREVIEW_PREFIX = "Preview_" -- OddsViewFix : lignes d'exemple de Clément, à côté du Template

local localPlayer = Players.LocalPlayer

-- tidied, step : OddsViewFix (Preview_* retirées une fois ; pas entre deux lignes, d'après Preview_1 et Preview_2).
-- axis : sens de la suite des clones, "Y" (l'un sous l'autre) sauf PickTabs, "X" (côte à côte).
type Section = { frame: GuiObject?, template: GuiObject?, heading: Instance?, axis: "X" | "Y", tidied: boolean?, step: number? }
type View = {
	screen: ScreenGui,
	root: GuiObject,
	title: Instance?,
	note: Instance?,
	roundNote: Instance?,
	zoneBar: GuiObject?,
	zonePrev: GuiObject?,
	zoneNext: GuiObject?,
	zoneName: Instance?,
	columns: GuiObject?,
	tabs: Section,
	pickTabs: Section, -- L-970 : sans Template, les onglets de crochetage vont dans tabs
	shelf: Section,
	rarities: Section,
	mutations: Section, -- L-970 : sans Template, les mutations et les poids vont dans rarities
	items: Section,
	close: GuiObject?,
	posed: { [TextLabel]: string }, -- textes de Clément des ColNow, ColAfter et ColWhenActive réécrits, pour les rendre
	clones: { GuiObject },
	connections: { RBXScriptConnection },
}

local ChanceView = {}
ChanceView.ScreenName = SCREEN_NAME
ChanceView.FallbackName = FALLBACK_NAME

local view: View? = nil
local currentKey: string? = nil
local zone = 1
local box: string? = nil
local picks = 0 -- OddsConform : résultat de crochetage montré (onglets Pick_<n>)
local pickGroup: any = nil -- OddsConform : groupe PressedState des onglets de crochetage
local built = "" -- lignes clonées pour cette signature (offre, zone, caisse, colonnes, Id des lignes)
local tabGroup: any = nil -- lot D (F-042) : groupe PressedState des onglets clonés

-- Version grise -----------------------------------------------------------------------------------------------------

local GREY = Color3.fromRGB(65, 65, 65)
local SELECTED = Color3.fromRGB(70, 140, 70)

local function newText(class: "TextLabel" | "TextButton", name: string, parent: Instance, text: string): any
	local label = Instance.new(class) :: any
	label.Name = name
	label.BackgroundTransparency = if class == "TextButton" then 0 else 1
	label.BackgroundColor3 = Color3.fromRGB(90, 90, 90)
	label.TextColor3 = Color3.fromRGB(255, 255, 255)
	label.TextScaled = true
	label.Font = Enum.Font.GothamBold
	label.Text = text
	label.Parent = parent
	return label
end

local function minHeight(button: Instance)
	local size = Instance.new("UISizeConstraint")
	size.MinSize = MIN_BUTTON_SIZE
	size.Parent = button
end

-- Hauteur d'une ligne tirée de sa largeur (Scale + UIAspectRatioConstraint), pour les listes qui défilent.
local function rowRatio(element: Instance, ratio: number)
	local constraint = Instance.new("UIAspectRatioConstraint")
	constraint.AspectRatio = ratio
	constraint.DominantAxis = Enum.DominantAxis.Width
	constraint.Parent = element
end

local function listLayout(parent: Instance, padding: number, horizontal: boolean?)
	local layout = Instance.new("UIListLayout")
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Padding = UDim.new(padding, 0)
	if horizontal then
		layout.FillDirection = Enum.FillDirection.Horizontal
	end
	layout.Parent = parent
end

-- Une ligne Template : nom à gauche, colonnes Now, After, WhenActive à droite (« Active » est une propriété de Roblox).
local function buildRowTemplate(parent: Instance, nameField: string): Frame
	local template = Instance.new("Frame")
	template.Name = "Template"
	template.Visible = false
	template.Size = UDim2.fromScale(1, 0.1)
	template.BackgroundColor3 = GREY
	template.LayoutOrder = 1
	template.Parent = parent
	rowRatio(template, 14)
	local name = newText("TextLabel", nameField, template, "")
	name.Position = UDim2.fromScale(0.02, 0.1)
	name.Size = UDim2.fromScale(0.43, 0.8)
	name.TextXAlignment = Enum.TextXAlignment.Left
	for index, field in { "Now", "After", "WhenActive" } do
		local cell = newText("TextLabel", field, template, "")
		cell.Position = UDim2.fromScale(0.46 + (index - 1) * 0.18, 0.1)
		cell.Size = UDim2.fromScale(0.17, 0.8)
		cell.TextXAlignment = Enum.TextXAlignment.Right
	end
	return template
end

local function buildSection(parent: Instance, name: string, order: number, nameField: string): Frame
	local section = Instance.new("Frame")
	section.Name = name
	section.BackgroundTransparency = 1
	section.Size = UDim2.fromScale(1, 0)
	section.AutomaticSize = Enum.AutomaticSize.Y
	section.LayoutOrder = order
	section.Parent = parent
	listLayout(section, 0.004)
	local heading = newText("TextLabel", "Heading", section, "")
	heading.Size = UDim2.fromScale(1, 0.1)
	heading.TextXAlignment = Enum.TextXAlignment.Left
	heading.TextColor3 = Color3.fromRGB(210, 210, 210)
	heading.LayoutOrder = 0
	rowRatio(heading, 20)
	buildRowTemplate(section, nameField)
	return section
end

local function dropOn(): boolean
	return LiveFeatures.On("ChanceDropScreen")
end

-- L-583 / UI-025 v2 (Features.ChanceHeadingTitles / …Dev) : Heading de Clément laissés fixes, titres de colonnes dans
-- Heading.NowTitle, AfterTitle, WhenActiveTitle. Coupé : les Heading réécrits, Root.Columns, comme avant.
local function titlesOn(): boolean
	return LiveFeatures.On("ChanceHeadingTitles")
end

-- Cantin 18/12 (Features.OddsViewFix / …Dev) : bonnes lignes par sorte d'offre, sans les exemples de Clément.
local function fixOn(): boolean
	return LiveFeatures.On("OddsViewFix")
end

local function buildFallback(name: string, displayOrder: number): ScreenGui
	local screen = Instance.new("ScreenGui")
	screen.Name = name
	screen.ResetOnSpawn = false
	screen.DisplayOrder = displayOrder
	screen.Enabled = false
	screen:SetAttribute(CODE_FALLBACK_ATTRIBUTE, true)

	local root = Instance.new("Frame")
	root.Name = "Root"
	root.AnchorPoint = Vector2.new(0.5, 0.5)
	root.Position = UDim2.fromScale(0.5, 0.55) -- rien d'important en haut de l'écran
	root.Size = UDim2.fromScale(0.6, 0.8)
	root.BackgroundColor3 = Color3.fromRGB(45, 45, 45)
	root.BackgroundTransparency = 0.05
	root.Parent = screen
	local ratio = Instance.new("UIAspectRatioConstraint")
	ratio.AspectRatio = 1.2
	ratio.Parent = root

	local title = newText("TextLabel", "Title", root, "")
	title.Position = UDim2.fromScale(0.03, 0.02)
	title.Size = UDim2.fromScale(0.74, 0.07)
	title.TextXAlignment = Enum.TextXAlignment.Left
	local close = newText("TextButton", "Close", root, TEXT.Close)
	close.Position = UDim2.fromScale(0.8, 0.02)
	close.Size = UDim2.fromScale(0.17, 0.07)
	minHeight(close)
	local note = newText("TextLabel", "Note", root, "")
	note.Position = UDim2.fromScale(0.03, 0.1)
	note.Size = UDim2.fromScale(0.94, 0.05)
	note.TextXAlignment = Enum.TextXAlignment.Left
	note.TextColor3 = Color3.fromRGB(230, 200, 90)

	local zoneBar = Instance.new("Frame")
	zoneBar.Name = "ZoneBar"
	zoneBar.BackgroundTransparency = 1
	zoneBar.Position = UDim2.fromScale(0.03, 0.16)
	zoneBar.Size = UDim2.fromScale(0.3, 0.07)
	zoneBar.Parent = root
	local prev = newText("TextButton", "PrevButton", zoneBar, TEXT.Prev)
	prev.Size = UDim2.fromScale(0.25, 1)
	minHeight(prev)
	local zoneName = newText("TextLabel", "ZoneName", zoneBar, "")
	zoneName.Position = UDim2.fromScale(0.27, 0)
	zoneName.Size = UDim2.fromScale(0.46, 1)
	local nextButton = newText("TextButton", "NextButton", zoneBar, TEXT.Next)
	nextButton.Position = UDim2.fromScale(0.75, 0)
	nextButton.Size = UDim2.fromScale(0.25, 1)
	minHeight(nextButton)

	local tabs = Instance.new("Frame")
	tabs.Name = "BoxTabs"
	tabs.BackgroundTransparency = 1
	tabs.Position = UDim2.fromScale(0.35, 0.16)
	tabs.Size = UDim2.fromScale(0.62, 0.07)
	tabs.Parent = root
	listLayout(tabs, 0.01, true)
	local tab = newText("TextButton", "Template", tabs, "")
	tab.Visible = false
	tab.LayoutOrder = 0
	tab.Size = UDim2.fromScale(0.24, 1)
	tab.BackgroundColor3 = GREY
	minHeight(tab)
	newText("TextLabel", "BoxName", tab, "").Size = UDim2.fromScale(1, 1)

	local columns = Instance.new("Frame")
	columns.Name = "Columns"
	columns.BackgroundTransparency = 1
	columns.Position = UDim2.fromScale(0.03, 0.25)
	columns.Size = UDim2.fromScale(0.94, 0.05)
	columns.Parent = root
	for index, field in { "Now", "After", "WhenActive" } do
		local cell = newText("TextLabel", field, columns, "")
		cell.Position = UDim2.fromScale(0.46 + (index - 1) * 0.18, 0)
		cell.Size = UDim2.fromScale(0.17, 1)
		cell.TextXAlignment = Enum.TextXAlignment.Right
		cell.TextColor3 = Color3.fromRGB(200, 200, 200)
	end

	local body = Instance.new("ScrollingFrame")
	body.Name = "Body"
	body.Position = UDim2.fromScale(0.03, 0.31)
	body.Size = UDim2.fromScale(0.94, 0.66)
	body.BackgroundTransparency = 1
	body.CanvasSize = UDim2.new()
	body.AutomaticCanvasSize = Enum.AutomaticSize.Y
	body.ScrollBarThickness = 6
	body.Parent = root
	listLayout(body, 0.01)
	buildSection(body, "Shelf", 1, "BoxName")
	buildSection(body, "Rarities", 2, "RarityName")
	buildSection(body, "Items", 3, "ItemName")
	local roundNote = newText("TextLabel", ROUND_NOTE, root, "") -- L-885 : vide et caché tant que Features.ChanceDropScreen est coupé
	roundNote.Visible = false
	roundNote.Position = UDim2.fromScale(0.03, 0.91)
	roundNote.Size = UDim2.fromScale(0.94, 0.07)
	roundNote.TextXAlignment = Enum.TextXAlignment.Left
	roundNote.TextColor3 = Color3.fromRGB(200, 200, 200)
	return screen
end

-- Écran ------------------------------------------------------------------------------------------------------------

local incompleteWarned = false

local function gui(root: Instance, path: string): GuiObject?
	local found = Find.path(root, path)
	return if found and found:IsA("GuiObject") then found else nil
end

local function sectionOf(screen: Instance, name: string): Section
	local frame = gui(screen, `Root.{name}`)
	local template = if frame then gui(frame, "Template") else nil
	return { frame = frame, template = template, heading = if frame then Find.path(frame, "Heading") else nil, axis = if name == "PickTabs" then "X" else "Y" }
end

local function viewOf(screen: Instance): View?
	if not screen:IsA("ScreenGui") then
		return nil
	end
	local root = gui(screen, "Root")
	local rarities = sectionOf(screen, "Rarities")
	local items = sectionOf(screen, "Items")
	if root == nil or rarities.template == nil or items.template == nil then
		return nil
	end
	local rarityTemplate, itemTemplate = rarities.template :: GuiObject, items.template :: GuiObject
	if Find.path(rarityTemplate, "RarityName") == nil or Find.path(rarityTemplate, "Now") == nil then
		return nil
	end
	if Find.path(itemTemplate, "ItemName") == nil or Find.path(itemTemplate, "Now") == nil then
		return nil
	end
	local mutations = sectionOf(screen, "Mutations")
	local mutationTemplate = mutations.template
	if mutationTemplate and (Find.path(mutationTemplate, "RarityName") == nil or Find.path(mutationTemplate, "Now") == nil) then
		mutations.template = nil -- une ligne sans nom ou sans chance ne montre rien : elles restent sous les raretés
	end
	local zoneBar = gui(screen, "Root.ZoneBar")
	return {
		screen = screen,
		root = root,
		title = Find.path(screen, "Root.Title"),
		note = Find.path(screen, "Root.Note"),
		roundNote = Find.path(screen, "Root." .. ROUND_NOTE),
		zoneBar = zoneBar,
		zonePrev = if zoneBar then gui(zoneBar, "PrevButton") else nil,
		zoneNext = if zoneBar then gui(zoneBar, "NextButton") else nil,
		zoneName = if zoneBar then Find.path(zoneBar, "ZoneName") else nil,
		columns = gui(screen, "Root.Columns"),
		tabs = sectionOf(screen, "BoxTabs"),
		pickTabs = sectionOf(screen, "PickTabs"),
		shelf = sectionOf(screen, "Shelf"),
		rarities = rarities,
		mutations = mutations,
		items = items,
		close = gui(screen, "Root.Close"),
		posed = {},
		clones = {},
		connections = {},
	}
end

local function resolveView(displayOrder: number): View?
	local playerGui = localPlayer:FindFirstChildOfClass("PlayerGui")
	if playerGui == nil then
		return nil
	end
	local found = playerGui:FindFirstChild(SCREEN_NAME)
	local resolved = if found then viewOf(found) else nil
	if resolved == nil then
		if found and not incompleteWarned then
			incompleteWarned = true
			warn("[RobuxShop] UI_ChanceDetails incomplet (Root, Root.Rarities.Template.RarityName et Now, Root.Items.Template.ItemName et Now) : version grise du code")
		end
		local name = if found then FALLBACK_NAME else SCREEN_NAME
		local fallback = playerGui:FindFirstChild(name)
		if fallback == nil then
			fallback = buildFallback(name, displayOrder)
			fallback.Parent = playerGui
		end
		resolved = viewOf(fallback :: Instance)
	end
	return resolved
end

-- Texte d'un élément : sur lui s'il en porte un, sinon dans son premier TextLabel.
local function setText(element: Instance?, text: string)
	if element == nil then
		return
	end
	local holder: Instance? = if element:IsA("TextLabel") or element:IsA("TextButton") then element else element:FindFirstChildWhichIsA("TextLabel", true)
	if holder and (holder :: any).Text ~= text then
		(holder :: any).Text = text
	end
end

local function setVisible(element: Instance?, visible: boolean)
	if element and element:IsA("GuiObject") and element.Visible ~= visible then
		element.Visible = visible
	end
end

local function connectClick(element: GuiObject?, handler: () -> ()): RBXScriptConnection?
	if element == nil then
		return nil
	end
	if element:IsA("GuiButton") then
		return element.Activated:Connect(function()
			handler()
		end)
	end
	return element.InputBegan:Connect(function(input: InputObject)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			handler()
		end
	end)
end

local function dropClones(current: View)
	for _, clone in current.clones do
		clone:Destroy() -- ses connexions partent avec lui
	end
	table.clear(current.clones)
	built = ""
end

-- L-1050 point 9 : la liste de la boutique, figée tant que la vue est ouverte (`was` : sa valeur d'avant).
local frozen: { list: ScrollingFrame, was: boolean }? = nil
local function thaw()
	local held = frozen
	frozen = nil
	if held then
		held.list.ScrollingEnabled = held.was
	end
end
local function freeze(api: Api)
	thaw()
	local list = if api.scroller and LiveFeatures.On("Screens2512") then api.scroller() else nil
	if list then
		frozen = { list = list, was = list.ScrollingEnabled }
		list.ScrollingEnabled = false
	end
end

local function dropView(current: View)
	thaw()
	for _, connection in current.connections do
		connection:Disconnect()
	end
	table.clear(current.connections)
	dropClones(current)
end

-- Textes -----------------------------------------------------------------------------------------------------------

local function factorText(value: number?): string
	if value == nil then
		return "1"
	end
	return if value == math.floor(value) then string.format("%d", value) else tostring(value)
end

local function rarityName(id: string): string
	local info = Rarities.ById[id]
	return if info then info.DisplayName else id
end

local function itemName(id: string): string
	local info = Items.ById[id]
	return if info then info.DisplayName else id
end

local function boxName(id: string): string
	return string.format(TEXT.Box, rarityName(id))
end

local function offerName(key: string): string
	local product = Monetization.ProductByKey[key] or Monetization.PassByKey[key] -- OddsConform : gamepass ×2 Luck
	if product then
		return product.DisplayName
	end
	return Monetization.Crate.DisplayName
end

local function noteOf(offer: any): string
	if offer.Kind == "Crate" then
		return TEXT.Crate
	end
	if offer.Kind == "PersonalLuck" and Monetization.IsLuckPass(offer.Key) then
		return TEXT.Forever
	end
	if offer.Kind == "PersonalLuck" then
		local dose = ShelfOpen.LuckV2
		local minutes = if type(dose) == "table" then dose.PersonalMinutes else nil
		return string.format(TEXT.Personal, factorText(minutes))
	end
	local running = ChanceDetails.ServerLuckNow()
	local mine = factorText(offer.Factor)
	if running == nil then
		return TEXT.ServerStarts
	elseif offer.Queue == "Next" then
		return string.format(TEXT.ServerNext, factorText(running), mine)
	elseif offer.Queue == "Queued" then
		return string.format(TEXT.ServerQueued, factorText(running), mine)
	elseif offer.Factor == running then
		return string.format(TEXT.ServerExtends, factorText(running), mine)
	end
	return TEXT.ServerStarts
end

local function columnTitle(offer: any, column: string): string
	if offer.WithoutWith == true and (column == "Now" or column == "After") then
		return if column == "Now" then TEXT.Without else TEXT.WithBoost
	end
	if column == "Now" then
		return if offer.Kind == "Crate" then TEXT.Chance else TEXT.Now
	elseif column == "After" then
		return if offer.Kind == "PersonalLuck" then string.format(TEXT.With, offerName(offer.Key)) else TEXT.After
	end
	return TEXT.Active
end

-- Titre d'une colonne sur Col<Colonne> d'une section (24/12) : text, ou nil pour rendre le texte de Clément.
local function writeColumnTitle(current: View, section: Section, field: string, text: string?)
	local frame = section.frame
	local label = if frame then frame:FindFirstChild("Col" .. field) else nil
	if label == nil or not label:IsA("TextLabel") then
		return
	end
	local posed = current.posed[label]
	if text ~= nil then
		current.posed[label] = posed or label.Text
		setText(label, text)
	elseif posed ~= nil then
		current.posed[label] = nil
		setText(label, posed)
	end
end

-- Lignes -----------------------------------------------------------------------------------------------------------

type Line = { Id: string, Rarity: string?, Now: number, After: number?, Active: number? }

local function hasColumn(offer: any, column: string): boolean
	return table.find(offer.Columns, column) ~= nil
end

-- L-885 : textes d'une colonne (ChanceDetails.Texts) pour chaque ligne d'une liste ; texts[colonne][Id] = texte.
type Texts = { [string]: { [string]: string } }

local function textsOf(lines: { Line }): Texts
	local out: Texts = {}
	for _, column in { "Now", "After", "Active" } do
		local values: { number } = {}
		for index, line in lines do
			values[index] = (line :: any)[column] or 0
		end
		local written = ChanceDetails.Texts(values)
		local byId: { [string]: string } = {}
		for index, line in lines do
			byId[line.Id] = written[index]
		end
		out[column] = byId
	end
	return out
end

local function writeRow(frame: GuiObject, nameField: string, name: string, line: Line, offer: any, texts: Texts?)
	local function percent(column: string, value: number): string
		return if texts then texts[column][line.Id] else ChanceDetails.Text(value)
	end
	setText(Find.path(frame, nameField), name)
	setText(Find.path(frame, "Now"), percent("Now", line.Now))
	local after, active = Find.path(frame, "After"), Find.path(frame, "WhenActive")
	local showAfter, showActive = hasColumn(offer, "After"), hasColumn(offer, "Active")
	setVisible(after, showAfter)
	setVisible(active, showActive)
	if showAfter then
		setText(after, percent("After", line.After or 0))
	end
	if showActive then
		setText(active, percent("Active", line.Active or 0))
	end
end

-- L-885 : la meilleure zone du joueur : la plus haute zone de ses objets (état d'inventaire reçu du serveur ; le record
-- BestHeistZone du profil n'est pas répliqué), au moins celle où il se trouve, sinon la zone 1.
local function bestZone(current: number?): number
	local best = if current ~= nil and Zones[current] ~= nil then current else 1
	local state = InventoryState.Decode(localPlayer:GetAttribute(InventoryState.Attribute))
	for _, entry in state.Items do
		local def = Items.ById[entry.ItemId]
		local itemZone = if def then def.Zone else nil
		if type(itemZone) == "number" and Zones[itemZone] ~= nil and itemZone > best then
			best = itemZone
		end
	end
	return best
end

-- OddsViewFix : retire (une fois) les lignes d'exemple Preview_* d'une section, après avoir relevé leur pas vertical.
local function tidySection(section: Section)
	local template = section.template
	local parent = if template then template.Parent else nil
	if parent == nil or section.tidied then
		return
	end
	section.tidied = true
	local previews: { [number]: GuiObject } = {}
	local doomed: { Instance } = {}
	for _, child in parent:GetChildren() do
		if string.sub(child.Name, 1, #PREVIEW_PREFIX) == PREVIEW_PREFIX then
			table.insert(doomed, child)
			local rank = tonumber(string.sub(child.Name, #PREVIEW_PREFIX + 1))
			if rank ~= nil and child:IsA("GuiObject") then
				previews[rank] = child
			end
		end
	end
	local first, second = previews[1], previews[2]
	if first and second then
		local step = (second.Position :: any)[section.axis].Scale - (first.Position :: any)[section.axis].Scale
		if step > 0 then
			section.step = step
		end
	end
	for _, child in doomed do
		child:Destroy()
	end
end

-- OddsViewFix : sans UIListLayout (écran de Clément), les clones se posent l'un sous l'autre au pas de ses exemples, à
-- partir du Template ; s'ils dépassent le bas de leur cadre, pas et hauteur sont resserrés d'autant. PickTabs (axis "X") :
-- la même règle, côte à côte, sur la largeur.
local function placeRows(section: Section, frames: { GuiObject })
	local template = section.template
	local parent = if template then template.Parent else nil
	if template == nil or parent == nil or #frames == 0 then
		return
	end
	if parent:FindFirstChildWhichIsA("UIListLayout") or parent:FindFirstChildWhichIsA("UIGridLayout") then
		return -- la mise en page de l'écran (version grise du code, ou Clément s'il en pose une) place les lignes
	end
	local origin, size = template.Position, template.Size
	local across = section.axis == "X"
	local length = if across then size.X.Scale else size.Y.Scale
	local step = section.step or length
	local span = (#frames - 1) * step + length
	local room = 1 - (if across then origin.X.Scale else origin.Y.Scale)
	local ratio = if span > room and span > 0 and room > 0 then room / span else 1
	for index, frame in frames do
		local shift = (index - 1) * step * ratio
		frame.Position = UDim2.new(origin.X.Scale + (if across then shift else 0), origin.X.Offset, origin.Y.Scale + (if across then 0 else shift), origin.Y.Offset)
		if ratio < 1 then
			frame.Size = UDim2.new(size.X.Scale * (if across then ratio else 1), size.X.Offset, size.Y.Scale * (if across then 1 else ratio), size.Y.Offset)
		end
	end
end

-- Clément 18/12 (L-967, Features.OddsRarityTint) : la pastille « Pill » de la ligne prend la couleur de sa rareté
-- (Config/Rarities) ; sans pastille ou rareté inconnue, rien.
local function tintPill(frame: GuiObject, rarityId: string?)
	local info = if rarityId ~= nil then Rarities.ById[rarityId] else nil
	local pill = frame:FindFirstChild("Pill")
	if info == nil or pill == nil or not pill:IsA("GuiObject") then
		return
	end
	local color: Color3 = info.Color
	;(pill :: GuiObject).BackgroundColor3 = color
	local gradient = pill:FindFirstChildWhichIsA("UIGradient")
	if gradient then
		gradient.Color = ColorSequence.new(color)
	end
end

local function cloneRows(current: View, section: Section, lines: { Line }, prefix: string, rarityOf: ((Line) -> string?)?): { GuiObject }
	local template = section.template
	local made: { GuiObject } = {}
	if template == nil then
		return made
	end
	for index, line in lines do
		local frame = template:Clone()
		frame.Name = prefix .. line.Id
		frame.LayoutOrder = template.LayoutOrder + index
		frame.Visible = true
		frame.Parent = template.Parent
		if rarityOf ~= nil and LiveFeatures.On("OddsRarityTint") then
			tintPill(frame, rarityOf(line))
		end
		table.insert(current.clones, frame)
		table.insert(made, frame)
	end
	return made
end

local function rowFrame(section: Section, prefix: string, id: string): GuiObject?
	local template = section.template
	local parent = if template then template.Parent else nil
	local found = if parent then parent:FindFirstChild(prefix .. id) else nil
	return if found and found:IsA("GuiObject") then found else nil
end

local function chosenBox(offer: any): any
	local boxes = offer.Boxes
	for _, entry in boxes do
		if entry.Box == box then
			return entry
		end
	end
	-- La caisse la plus fréquente en rayon dans la zone (la première à égalité).
	local best: any = boxes[1]
	for _, entry in boxes do
		if (entry.BoxPercent or 0) > (best.BoxPercent or 0) then
			best = entry
		end
	end
	box = if best then best.Box else nil
	return best
end

-- Luck P3 (offer.Weights) : les classes de poids à la suite des mutations d'effet, dans les mêmes lignes « Mutation_<Id> »
-- (Ids distincts : Normal, Huge… contre Shiny…, None). Sans elles : les mutations seules, comme avant.
local function extraLines(offer: any): { Line }
	if offer.Weights == nil then
		return offer.Mutations or {}
	end
	local out: { Line } = table.clone(offer.Mutations or {})
	for _, line in offer.Weights do
		table.insert(out, line)
	end
	return out
end

local function signature(offer: any, shown: any): string
	local parts = { offer.Key, tostring(zone), tostring(box), table.concat(offer.Columns, ","), tostring(fixOn()), tostring(offer.PickSteps) }
	for _, entry in offer.Boxes do
		table.insert(parts, entry.Box)
	end
	for _, list in { offer.Shelf or {}, if shown then shown.Rarities else {}, if shown then shown.Items else {}, extraLines(offer) } do
		local ids = {}
		for _, line in list do
			table.insert(ids, line.Id)
		end
		table.insert(parts, table.concat(ids, ","))
	end
	return table.concat(parts, "|")
end

-- L-970 : la note, deux lignes au plus (au téléphone : 192 × 25 px, environ 35 caractères par ligne). `rounded` : la mention d'arrondi
-- y va aussi (pas de Root.RoundNote).
local function noteFor(offer: any, shown: any, rounded: boolean): string
	local function x(value: number): string
		return string.format("%g", math.floor(value * 100 + 0.5) / 100)
	end
	local first = noteOf(offer)
	local second: string? = nil
	if offer.Kind == "Crate" then
		local luck = offer.Factor or 1
		if luck > 1 then
			local lowest: string?, gone = nil, false
			for _, line in shown.Rarities do -- de la plus rare à la plus commune
				if line.Now > 0 then
					lowest = line.Id
				else
					gone = true
				end
			end
			first = if gone and lowest then string.format(TEXT.CrateBetter, x(luck), rarityName(lowest)) else string.format(TEXT.CrateLuck, x(luck))
			second = TEXT.PerCrate
		end
	else
		-- Luck P3 additive : la vraie somme des ×N, sans → avec l'offre (OddsWithoutWith coupé : maintenant → après l'achat).
		local sums = offer.Sums
		if sums ~= nil and offer.WithoutWith == true then
			local when = string.match(first, " · (.+)$") or first -- « Only you · 30 min » : « 30 min »
			first = string.format(TEXT.SumsWith, if offer.Kind == "PersonalLuck" then TEXT.YourLuck else TEXT.Luck, x(sums.Now), x(sums.After), when)
		elseif sums ~= nil then
			first = (if sums.Active ~= nil then string.format(TEXT.SumsActive, x(sums.Now), x(sums.After), x(sums.Active)) else string.format(TEXT.Sums, x(sums.Now), x(sums.After))) .. " · " .. first
		end
		-- OddsConform (C2) : le résultat de crochetage montré, ou l'absence de compétence.
		if offer.PickSteps ~= nil then
			second = string.format(TEXT.PickNote, offer.Picks or 0, offer.PickSteps)
		elseif ChanceDetails.ConformOn() and LiveFeatures.On("LockpickOnOpen") then
			second = TEXT.NoPick
		end
	end
	if rounded then
		second = if second then string.format(TEXT.RoundedEnd, second) else TEXT.Rounded
	end
	return if second then `{first}\n{second}` else first
end

function ChanceView.Refresh()
	local current, key = view, currentKey
	if current == nil or key == nil or not isShown(current.screen) then
		return
	end
	local offer = ChanceDetails.ForOffer(key, ChanceDetails.PartsOf(localPlayer), zone, picks)
	if offer == nil or not ChanceView.Concerns(key) then
		ChanceView.Close()
		return
	end
	local crate = offer.Kind == "Crate"
	local shown = chosenBox(offer)
	local name = if shown and not crate then boxName(shown.Box) else ""

	local drop = dropOn()
	if current.screen:GetAttribute(CODE_FALLBACK_ATTRIBUTE) == true then
		local body = Find.path(current.screen, "Root.Body")
		if body and body:IsA("GuiObject") then
			body.Size = UDim2.fromScale(0.94, if drop then 0.59 else 0.66) -- L-885 : la place de la mention d'arrondi
		end
	end
	setText(current.title, if drop then TEXT.DropTitle else string.format(TEXT.Title, offerName(key)))
	if drop then
		local roundNote = current.roundNote
		setText(current.note, noteFor(offer, shown, roundNote == nil))
		if roundNote then
			setText(roundNote, TEXT.Rounding)
			setVisible(roundNote, true)
		end
	else
		setText(current.note, noteFor(offer, shown, false))
		setVisible(current.roundNote, false)
	end
	setVisible(current.zoneBar, not crate)
	setText(current.zoneName, string.format(TEXT.Zone, zone))
	setVisible(current.zonePrev, zone > 1)
	setVisible(current.zoneNext, Zones[zone + 1] ~= nil)
	local columns = current.columns
	if columns then
		for _, column in { "Now", "After", "Active" } do
			local cell = Find.path(columns, if column == "Active" then "WhenActive" else column)
			setVisible(cell, hasColumn(offer, column))
			if hasColumn(offer, column) then
				setText(cell, columnTitle(offer, column))
			end
		end
	end
	-- L-970 : la rangée des onglets de crochetage et la section des mutations de Clément, sinon BoxTabs et Rarities.
	local pickSection = if current.pickTabs.template then current.pickTabs else current.tabs
	local mutationSection = if current.mutations.template then current.mutations else current.rarities
	setVisible(current.tabs.frame, not crate)
	setVisible(current.pickTabs.frame, pickSection == current.pickTabs and not crate and offer.PickSteps ~= nil)
	setVisible(current.shelf.frame, offer.Shelf ~= nil)
	-- OddsViewFix : caisse = ses objets seulement ; offres de Luck = raretés seulement (ce que la luck change).
	local fix = fixOn()
	local showRarities, showItems = not fix or not crate, not fix or crate
	setVisible(current.mutations.frame, mutationSection == current.mutations and showRarities and #extraLines(offer) > 0)
	if fix then
		for _, section in { current.tabs, current.pickTabs, current.shelf, current.rarities, current.mutations, current.items } do
			tidySection(section)
		end
		setVisible(current.rarities.frame, showRarities)
		setVisible(current.items.frame, showItems)
		for _, section in { current.shelf, current.rarities, current.mutations, current.items } do
			local frame = section.frame
			if frame then
				setVisible(frame:FindFirstChild("ColAfter"), hasColumn(offer, "After"))
				setVisible(frame:FindFirstChild("ColWhenActive"), hasColumn(offer, "Active"))
			end
		end
	end
	local headingTitles = titlesOn() and current.screen:GetAttribute(CODE_FALLBACK_ATTRIBUTE) ~= true
	for _, section in { current.shelf, current.rarities, current.mutations, current.items } do
		for _, column in { "Now", "After", "Active" } do
			local field = if column == "Active" then "WhenActive" else column
			local onHeading = section.heading ~= nil and Find.path(section.heading, field .. "Title") ~= nil
			local rewrite = offer.WithoutWith == true -- sinon « NOW », « AFTER » et « WHEN ACTIVE » de Clément sont justes
			writeColumnTitle(current, section, field, if headingTitles and not onHeading and rewrite and hasColumn(offer, column) then columnTitle(offer, column) else nil)
		end
	end
	if headingTitles then
		-- L-583 (UI-025 v2) : les Heading de Clément sont fixes (« ITEM RARITY », « BOX ON SHELF »), jamais réécrits ; seuls
		-- NowTitle, AfterTitle et WhenActiveTitle (enfants de chaque Heading) sont écrits ou cachés.
		for _, section in { current.shelf, current.rarities, current.mutations, current.items } do
			local heading = section.heading
			if heading then
				for _, column in { "Now", "After", "Active" } do
					local cell = Find.path(heading, (if column == "Active" then "WhenActive" else column) .. "Title")
					setVisible(cell, hasColumn(offer, column))
					if hasColumn(offer, column) then
						setText(cell, columnTitle(offer, column))
					end
				end
			end
		end
	else
		setText(current.shelf.heading, string.format(TEXT.Shelf, zone))
		setText(current.rarities.heading, if crate then TEXT.CrateRarities else string.format(TEXT.Rarities, name))
		setText(current.items.heading, if crate then TEXT.CrateItems else string.format(TEXT.Items, name))
	end

	local wanted = signature(offer, shown)
	if wanted ~= built then
		dropClones(current)
		tabGroup = nil
		pickGroup = nil
		if not crate then
			local tabs = current.tabs
			local template = tabs.template
			local cloned: { GuiObject } = {}
			for index, entry in offer.Boxes do
				if template then
					local tab = template:Clone()
					tab.Name = "Box_" .. entry.Box
					tab.LayoutOrder = template.LayoutOrder + index
					tab.Visible = true
					tab.Parent = template.Parent
					table.insert(current.clones, tab)
					table.insert(cloned, tab)
					connectClick(tab, function()
						if box ~= entry.Box then
							box = entry.Box
							ChanceView.Refresh()
						end
					end)
				end
			end
			if PressedState ~= nil then
				tabGroup = PressedState.Group(cloned, "BoxName")
			end
			-- OddsConform (C2) : onglets de résultat de crochetage, dans leur rangée (L-970), sinon après ceux des caisses, au
			-- même gabarit.
			local pickTabs: { GuiObject } = {}
			local pickTemplate = pickSection.template
			if pickTemplate and offer.PickSteps ~= nil then
				for count = 0, offer.PickSteps do
					local tab = pickTemplate:Clone()
					tab.Name = "Pick_" .. count
					tab.LayoutOrder = pickTemplate.LayoutOrder + #offer.Boxes + 1 + count
					tab.Visible = true
					tab.Parent = pickTemplate.Parent
					table.insert(current.clones, tab)
					table.insert(pickTabs, tab)
					if pickSection == current.tabs then
						table.insert(cloned, tab)
					end
					connectClick(tab, function()
						if picks ~= count then
							picks = count
							ChanceView.Refresh()
						end
					end)
				end
			end
			pickGroup = if PressedState ~= nil and #pickTabs > 0 then PressedState.Group(pickTabs, "BoxName") else nil
			if fix then
				placeRows(current.tabs, cloned)
				if pickSection ~= current.tabs then
					placeRows(pickSection, pickTabs)
				end
			end
		end
		local shelfRows = cloneRows(current, current.shelf, offer.Shelf or {}, "Shelf_")
		if fix then
			placeRows(current.shelf, shelfRows)
		end
		if shown then
			if showRarities then
				local rarityRows = cloneRows(current, current.rarities, shown.Rarities, "Rarity_", function(line: Line): string? return line.Id end)
				-- OddsConform : mutations d'effet dans leur section (L-970), sinon sous les raretés, même gabarit.
				local mutationRows = cloneRows(current, mutationSection, extraLines(offer), "Mutation_")
				if mutationSection == current.rarities then
					for _, frame in mutationRows do
						frame.LayoutOrder += #shown.Rarities
						table.insert(rarityRows, frame)
					end
				elseif fix then
					placeRows(mutationSection, mutationRows)
				end
				if fix then
					placeRows(current.rarities, rarityRows)
				end
			end
			if showItems then
				local itemRows = cloneRows(current, current.items, shown.Items, "Item_", function(line: Line): string? return line.Rarity end)
				if fix then
					placeRows(current.items, itemRows)
				end
			end
		end
		built = wanted
	end

	local grey = current.screen:GetAttribute(CODE_FALLBACK_ATTRIBUTE) == true
	local chosenTab: GuiObject? = nil
	for _, entry in (if crate then {} else offer.Boxes) do
		local tab = rowFrame(current.tabs, "Box_", entry.Box)
		if tab then
			if entry.Box == box then
				chosenTab = tab
			end
			setText(Find.path(tab, "BoxName") or tab, boxName(entry.Box))
			local selected = entry.Box == box
			if tab:GetAttribute(SELECTED_ATTRIBUTE) ~= selected then
				tab:SetAttribute(SELECTED_ATTRIBUTE, selected)
			end
			if grey then
				tab.BackgroundColor3 = if selected then SELECTED else GREY -- version grise du code seulement
			end
		end
	end
	if tabGroup ~= nil then
		PressedState.Set(tabGroup, chosenTab) -- lot D (F-042) : rien sans l'interrupteur
	end
	local chosenPick: GuiObject? = nil
	for count = 0, (if crate then -1 else offer.PickSteps or -1) do
		local tab = rowFrame(pickSection, "Pick_", tostring(count))
		if tab then
			local selected = count == offer.Picks
			if selected then
				chosenPick = tab
			end
			setText(Find.path(tab, "BoxName") or tab, string.format(TEXT.PickTab, count, offer.PickSteps))
			if tab:GetAttribute(SELECTED_ATTRIBUTE) ~= selected then
				tab:SetAttribute(SELECTED_ATTRIBUTE, selected)
			end
			if grey then
				tab.BackgroundColor3 = if selected then SELECTED else GREY
			end
		end
	end
	if pickGroup ~= nil then
		PressedState.Set(pickGroup, chosenPick)
	end
	local shelfLines: { Line } = offer.Shelf or {}
	local shelfTexts = if drop then textsOf(shelfLines) else nil
	for _, line in shelfLines do
		local frame = rowFrame(current.shelf, "Shelf_", line.Id)
		if frame then
			writeRow(frame, "BoxName", boxName(line.Id), line, offer, shelfTexts)
		end
	end
	if shown then
		local rarityTexts = if drop then textsOf(shown.Rarities) else nil
		for _, line in shown.Rarities do
			local frame = rowFrame(current.rarities, "Rarity_", line.Id)
			if frame then
				writeRow(frame, "RarityName", rarityName(line.Id), line, offer, rarityTexts)
			end
		end
		-- Mutations d'effet, puis classes de poids (Luck P3) : deux familles, chacune écrite pour faire 100 % par colonne.
		for _, family in { offer.Mutations or {}, offer.Weights or {} } do
			local mutationLines: { Line } = if showRarities then family else {}
			local mutationTexts = if drop then textsOf(mutationLines) else nil
			for _, line in mutationLines do
				local frame = rowFrame(mutationSection, "Mutation_", line.Id)
				if frame then
					local label = TEXT.Weights[line.Id] or (if line.Id == "None" then TEXT.NoMutation else string.format(TEXT.Mutation, line.Id))
					writeRow(frame, "RarityName", label, line, offer, mutationTexts)
				end
			end
		end
		local itemTexts = if drop then textsOf(shown.Items) else nil
		for _, line in shown.Items do
			local frame = rowFrame(current.items, "Item_", line.Id)
			if frame then
				writeRow(frame, "ItemName", itemName(line.Id), line, offer, itemTexts)
			end
		end
	end
end

local function setZone(value: number)
	if Zones[value] ~= nil and value ~= zone then
		zone = value
		ChanceView.Refresh()
	end
end

function ChanceView.Open(key: string, api: Api)
	if not ChanceView.Concerns(key) then
		return
	end
	local existing = view
	if existing and existing.screen.Parent == nil then
		dropView(existing) -- écran refait à la réapparition (ResetOnSpawn) : on rebranche le nouveau
		view = nil
	end
	if view == nil then
		local resolved = resolveView(if api.displayOrder then api.displayOrder + 1 else FALLBACK_DISPLAY_ORDER)
		if resolved == nil then
			return
		end
		view = resolved
		local function keep(connection: RBXScriptConnection?)
			if connection then
				table.insert(resolved.connections, connection)
			end
		end
		keep(connectClick(resolved.close, ChanceView.Close))
		keep(connectClick(resolved.zonePrev, function()
			setZone(zone - 1)
		end))
		keep(connectClick(resolved.zoneNext, function()
			setZone(zone + 1)
		end))
		local function check()
			if not ChanceView.IsOpen() then
				thaw() -- éteint par un autre code, ou écran refait
			end
		end
		keep(resolved.screen:GetPropertyChangedSignal("Enabled"):Connect(check))
		keep(resolved.screen.AncestryChanged:Connect(check))
	end
	local current = view :: View
	if current.screen:GetAttribute(CODE_FALLBACK_ATTRIBUTE) == true and api.displayOrder then
		current.screen.DisplayOrder = api.displayOrder + 1 -- version grise du code : au-dessus de la boutique
	end
	local wanted = api.zone()
	if dropOn() then
		zone = bestZone(wanted) -- L-885 : la meilleure zone du joueur d'abord, les flèches gardent les autres
	else
		zone = if wanted ~= nil and Zones[wanted] ~= nil then wanted else 1
	end
	box = nil
	picks = 0 -- OddsConform : le minimum garanti d'abord
	currentKey = key
	current.screen.Enabled = true
	freeze(api)
	ChanceView.Refresh()
end

function ChanceView.Close()
	local current = view
	currentKey = nil
	thaw()
	if current and isShown(current.screen) then
		turnOff(current.screen)
	end
end

function ChanceView.IsOpen(): boolean
	local current = view
	return current ~= nil and isShown(current.screen) and current.screen.Parent ~= nil
end

function ChanceView.Concerns(key: string): boolean
	return ChanceDetails.OfferKind(key) ~= nil and not Monetization.ServerOfferHidden(key) -- L-984 : offres de serveur retirées
end

function ChanceView.Key(): string?
	return if ChanceView.IsOpen() then currentKey else nil
end

return ChanceView
