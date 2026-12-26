--!strict
-- TheftAlertController (DEV-042, client) : l'alerte de la victime d'un vol entre joueurs (Partie 1,
-- section 6.2, usage 1 : « bannière rouge plein écran, sirène, flèche permanente vers le voleur,
-- voleur surligné à travers les murs » ; contrat UI 2.2 : `UI_TheftAlert` avec `Banner`, `ThiefName`,
-- `ItemName` et `Arrow`, une ImageLabel). Le serveur décide tout : PvPService envoie TheftAlert(true,
-- voleur, itemId) quand un joueur prend un objet exposé dans la boutique du joueur local, et
-- TheftAlert(false) à la fin du vol (dépôt ou échec) ; s'il reste d'autres vols chez lui,
-- TheftAlertService les réannonce aussitôt (true, …). Ce contrôleur affiche et n'envoie rien.
-- Vague 33 (Cantin, 2026-11-13) : alerte d'intrusion, TheftAlert(true, intrus, nil) dès qu'on casse la porte
-- du joueur local ou qu'on entre chez lui (PvPService) : même alerte (bannière, sirène, flèche, surbrillance),
-- ItemName = INTRUSION_TEXT (« SHOP »), repli V0 « BOB IS STEALING YOUR SHOP! ». La prise d'un objet par
-- l'intrus remplace son entrée (même voleur) par celle de l'objet.
--
-- Pendant un vol (s'il y en a plusieurs : le dernier annoncé est affiché, les MAX_HIGHLIGHTS plus
-- récents sont surlignés) :
--   - bannière : écran de Clément s'il est livré, PlayerGui/UI_TheftAlert (copié depuis StarterGui) :
--     ThiefName = pseudo du voleur, ItemName = nom de l'objet, tous deux en capitales (la bannière
--     crie, 6.2). Seuls Enabled de l'écran, ces deux textes, Visible de Banner, ThiefName, ItemName et
--     Arrow, et Arrow.Rotation sont touchés (2.2, « Libre pour Ironix »), plus l'échelle passagère de
--     Motion à l'apparition et à la disparition (voir plus bas) ; une nouvelle copie de
--     l'écran (ResetOnSpawn) est reprise dans les REFRESH_INTERVAL s. Sinon un repli V0 fait par le
--     code, TheftAlertV0 dans le PlayerGui, clairement provisoire et sans style : un voile rouge sur
--     tout l'écran qui pulse et un bandeau rouge au tiers de la hauteur (rien d'important en haut,
--     2.2) : « BOB IS STEALING YOUR SODA CAN! » puis « HIT THEM! ». Détruit dès que UI_TheftAlert
--     arrive ;
--   - sirène : copie du Sound PvP.AlertSirenSound, cherché dans le dossier des sons
--     (MarkerSounds.Folder, DEV-051), jouée en 2D (SoundService) au début de l'alerte et arrêtée à
--     la fin ; boucle ou non au choix de Clément (Looped). Pas encore livrée : alerte muette, une
--     ligne dans la sortie (Studio, une fois) ;
--   - flèche permanente vers le voleur : Arrow de Clément, tournée à chaque image comme une boussole
--     vue de la caméra, à l'horizontale : 0° = droit devant (haut de l'écran), 90° = à droite,
--     180° = derrière. L'image pointe vers le haut : la Rotation posée par Clément sert de départ (une
--     image qui pointe ailleurs se corrige ainsi). Cachée tant que le personnage du voleur n'est pas là
--     (streaming). L-175 (Clément, 2026-11-15) : l'alerte n'est plus qu'un bandeau de texte ; ThiefName,
--     ItemName et Arrow sont facultatifs et, sans Arrow, plus aucune flèche (le Beam V0 au sol est retiré) ;
--   - voleur surligné à travers les murs : un Highlight AlwaysOnTop dans son personnage, créé par ce
--     client (vu de lui seul), pour MAX_HIGHLIGHTS voleurs au plus. Roblox compte 255 Highlight au
--     plus par client (L-305 ; on le croyait limité à 31, d'où l'ancienne marge laissée par ShelfBoxController) : le
--     voleur porte déjà le contour rouge StolenOutline de CarryService (sur l'objet volé, vu de tous) ;
--     ce client le coupe tant que sa surbrillance est là (elle couvre tout le personnage, objet
--     compris) et le rallume après. Le nombre de Highlight affichés ne bouge donc pas.
-- Tout disparaît à TheftAlert(false), à la mort ou au départ du voleur (vérifiés à chaque image). Les
-- messages sont appliqués à l'image suivante : un false suivi d'une réannonce ne fait ni clignoter la
-- bannière ni repartir la sirène.
-- Apparition et disparition animées (DEV-052) par UI/Motion, pour l'écran de Clément comme pour le
-- repli V0 : Motion.Open et Motion.Close allument et éteignent l'écran, ses cadres racine entrent et
-- sortent par une échelle passagère (un voile plein écran n'est pas mis à l'échelle) ; une
-- réannonce pendant la sortie la rattrape. Un écran arrivé allumé de StarterGui au repos s'éteint
-- d'un coup ; arrivé allumé pendant un vol, il reste allumé et sa sortie sera animée.
-- L-898 (UI-021 v4, Features.TheftAlertV4 / …Dev) : écran de Clément seulement ; « HIT THEM! » dans Hint.HintLabel, l'icône de l'objet
-- (Contract/Icons) dans ItemIcon, son revenu « $X/s » dans ItemRate (ItemChip caché sans objet), aucun chrono ; bloc POLICE visible
-- (HudController.IsPoliceTimerShown) : Banner posé à l'attribut Banner@PoliceStackY. Coupé : rien de tout cela.
-- L-898 (alerte v14, Features.SmallScreens2212 / …Dev) : ItemChip.ItemViewport (ViewportFrame) reçoit une copie de l'objet volé et une
-- caméra de face, ItemIcon caché ; une seule copie à la fois, faite une fois par objet, détruite à la fermeture de l'écran.
-- ItemViewport ou modèle absent, ou coupé : l'icône, comme avant.
-- L-1050 point 5 (Clément 25/12, Features.RobbedOneDisplay, relu à chaque fois) : un seul affichage chez le propriétaire braqué.
-- ThiefName de Clément porte les noms de tous les voleurs annoncés (MAX_NAMES au plus, puis « +N »), celui de l'objet et de la flèche
-- d'abord ; la ligne du verrou qui lui est adressée (LockTrapController : « You have 3 s… ») attend la fin de l'alerte, comme les
-- cartes WANTED (WantedController). Coupé : le nom d'un seul voleur, et les trois affichages ensemble.
-- L-1050 (Clément 25/12, Features.RobbedCards, avec RobbedOneDisplay) : nouvel écran, reconnu à sa plaque Banner.TimerPlate. Un seul
-- bloc : le bandeau, avec le décompte du verrou dans la plaque (LockTrapController l'écrit) et une carte par voleur dessous
-- (WantedController), plus de noms dans ThiefName. Sans TimerPlate (l'écran d'avant) ou coupé : tout ce qui précède, inchangé.
-- La batte s'équipe toute seule à l'alerte (6.2) : c'est BatController (PvP.AutoEquipBatOnAlert).
--
-- API (client) :
--   TheftAlertController.GetState() -> { Active, Thefts, Thief, ItemId, ThiefName, ItemName,
--       Headline, Fallback, Arrow, ArrowRotation, Highlights, ItemOutlines, Siren }
--       (ItemOutlines, a483 : contours rouges d'objet volé posés par ce client, Shared/StolenOutline.VictimOnly())
--       Ce qui est affiché, pour un test dans Studio (barre de commande côté client).
--   TheftAlertController.IsShown() -> boolean
--   TheftAlertController.IsRobbed() -> boolean   a477 (L-385) : un voleur porte un objet du joueur (MUS_Victim)
--       L'alerte est à l'écran (pour ZoneBannerController, qui ne s'affiche pas par-dessus ; Cantin, 2026-11-13).
--   TheftAlertController.TimerPlate() -> GuiObject?   RobbedCards : la plaque du nouvel écran ; nil : écran d'avant, ou coupé
--   TheftAlertController.Thieves() -> { { Thief: Player, ItemId: string } }   voleurs annoncés ; ItemId "" : sans objet
--   TheftAlertController.OnChange(fn)   fn() quand cette liste a changé, l'image d'après

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local SoundService = game:GetService("SoundService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = Shared:WaitForChild("Config")
local Items = require(Config:WaitForChild("Items"))
local PvP = require(Config:WaitForChild("PvP"))
local Find = require(Shared:WaitForChild("Contract"):WaitForChild("Find"))
local CarryVisualFind = require(Shared:WaitForChild("CarryVisualFind")) -- Cantin 18/12 (CarryVisualOutside)
local MarkerSounds = require(Shared:WaitForChild("Anim"):WaitForChild("MarkerSounds"))
local Motion = require(script.Parent:WaitForChild("UI"):WaitForChild("Motion"))
local Formulas = require(Config:WaitForChild("Formulas"))
local Format = require(Shared:WaitForChild("Format"))
-- F-048 : repli signalé en DEV (Shared/FallbackSignal) ; module absent (faux arbres des bancs) : rien.
local FallbackSignal: any = (function(): any
	local module = Shared:FindFirstChild("FallbackSignal")
	return if module then (require :: any)(module) else { On = function() return false end, Report = function() end, Withdraw = function() end }
end)()
local Icons = require(Shared:WaitForChild("Contract"):WaitForChild("Icons"))

-- Un vol en cours chez le joueur local, tel qu'annoncé par le serveur.
type Theft = {
	Thief: Player,
	ItemId: string,
}

type View = {
	gui: ScreenGui,
	banner: GuiObject?,
	thiefName: GuiObject?, -- TextLabel ou TextButton
	itemName: GuiObject?,
	arrow: GuiObject?, -- ImageLabel au contrat : seules sa Rotation et sa visibilité changent
	itemChip: GuiObject?, -- L-898 (Features.TheftAlertV4) : pastille de l'objet volé, facultative
	itemIcon: GuiObject?, -- ImageLabel : ICON_<ItemId>
	itemViewport: ViewportFrame?, -- L-898 v14 : l'objet volé en 3D, facultatif
	itemRate: GuiObject?, -- TextLabel : revenu par seconde de l'objet
	hintLabel: GuiObject?, -- Hint > HintLabel : « HIT THEM! »
	headline: TextLabel?, -- repli V0 seulement : la phrase entière
	veil: Frame?, -- repli V0 seulement : le voile rouge qui pulse
	fallback: boolean,
}

type Glow = {
	highlight: Highlight,
	character: Model,
	outline: Highlight?, -- StolenOutline de CarryService trouvé dans le personnage
	outlineOff: boolean, -- coupé par ce client (à rallumer)
}

-- Écran de Clément et ses éléments (contrat 2.2).
local SCREEN_NAME = "UI_TheftAlert"
local BANNER = "Banner"
local THIEF_NAME = "ThiefName"
local ITEM_NAME = "ItemName"
local ARROW = "Arrow"
-- L-898 (UI-021 v4, posés par Clément dans le DEV v2406) : tous facultatifs, lus seulement avec Features.TheftAlertV4.
local ITEM_CHIP = "ItemChip"
local ITEM_ICON = "ItemIcon"
local ITEM_VIEWPORT = "ItemViewport"
local ITEM_RATE = "ItemRate"
local HINT_LABEL = "Hint.HintLabel"
local LOCK_MASK = "LockTrapAlert" -- L-1036 : la clé de masque de LockTrapController
local TIMER_PLATE = "Banner.TimerPlate" -- L-1050 (RobbedCards) : décompte du verrou, sur le nouvel écran seulement
local POLICE_STACK_ATTRIBUTE = "Banner@PoliceStackY" -- attribut de Banner : hauteur (échelle) quand le bloc POLICE est là
-- Posé par CarryService sur l'objet volé (même nom là-bas).
local STOLEN_OUTLINE = "StolenOutline"
-- a483 (Cantin, 25/11, remplace la règle 6.1) : avec Shared/StolenOutline.VictimOnly(), le serveur ne pose plus ce
-- contour ; ce client (la victime : seul à recevoir TheftAlert) le pose lui-même sur l'objet porté par chacun de ses
-- voleurs (modèle CARRY_VISUAL du personnage, CarryService), sans limite de nombre et sans le couper sous la
-- surbrillance. Retiré dès que le vol n'est plus annoncé. Module cherché à chaque revue tant qu'il n'est pas chargé
-- (absent : règle 6.1, rien ici).
local stolenOutlineApi: { VictimOnly: () -> boolean, LocalName: string, Color: Color3 }? = nil
local function stolenOutline(): { VictimOnly: () -> boolean, LocalName: string, Color: Color3 }?
	if stolenOutlineApi == nil then
		local module = Shared:FindFirstChild("StolenOutline")
		if module and module:IsA("ModuleScript") then
			local ok, result = pcall(require, module :: any)
			if ok and type(result) == "table" then
				stolenOutlineApi = result :: any
			end
		end
	end
	return stolenOutlineApi
end

-- Textes lus par le joueur, en anglais (L-036), en capitales : la bannière crie (6.2).
local HEADLINE = "%s IS STEALING YOUR %s!"
local ACTION_TEXT = "HIT THEM!"
local UNKNOWN_ITEM = "item"
-- V0 proposé, absent du doc (vague 33) : ItemName d'une alerte d'intrusion, « BOB IS STEALING YOUR SHOP! ».
local INTRUSION_TEXT = "SHOP"

-- V0 proposés, absents du doc :
local FALLBACK_NAME = "TheftAlertV0" -- écran de repli, fait par le code tant que UI_TheftAlert manque
local HIGHLIGHT_NAME = "TheftAlertHighlight"
local SIREN_NAME = "TheftAlertSiren"
-- L-1057 : absent (arbre d'un banc) : nil, la sirène d'avant.
local shopAlarm: any = (function(): any
	local module = script.Parent:FindFirstChild("ShopAlarmController")
	return if module then (require :: any)(module) else nil
end)()
local DISPLAY_ORDER = 20 -- au-dessus du HUD et des autres écrans
local ALERT_RED = Color3.fromHex("#E8413C") -- rouge « fermer » de la planche 10.6, celui de StolenOutline
local TEXT_COLOR = Color3.new(1, 1, 1)
local BANNER_Y = 0.3 -- centre du bandeau, en part de la hauteur de l'écran
local BANNER_HEIGHT = 0.16
local VEIL_TRANSPARENCY = 0.85 -- voile rouge plein écran : transparence moyenne, ± VEIL_PULSE
local VEIL_PULSE = 0.07
local VEIL_PERIOD = 0.7 -- s
local MAX_NAMES = 3 -- L-1050 : noms écrits en entier dans ThiefName
local MAX_HIGHLIGHTS = 3 -- voleurs surlignés à la fois au plus (les plus récents)
local HIGHLIGHT_FILL_TRANSPARENCY = 0.55
local REFRESH_INTERVAL = 0.2 -- s : écran repris, surbrillances revues
local ERROR_INTERVAL = 10 -- s : une erreur écrite au plus toutes les 10 s, pas une par image

local IS_STUDIO = RunService:IsStudio()

local localPlayer = Players.LocalPlayer

local TheftAlertController = {}

local thefts: { Theft } = {} -- ordre d'arrivée ; le dernier est affiché
local listeners: { () -> () } = {} -- TheftAlertController.OnChange
local notify = false -- la liste vient de changer : à leur dire
local dirty = false -- un message est arrivé : appliqué à la prochaine image
local shown = false
local view: View? = nil
local fallback: View? = nil
local glows: { [Player]: Glow } = {}
local itemMarks: { [Player]: Highlight } = {} -- a483 : contour rouge posé ici sur l'objet porté par le voleur
local siren: Sound? = nil
-- Rotation posée par Clément sur chaque copie de l'Arrow (relue sur une nouvelle copie).
local arrowBase: { [Instance]: number } = setmetatable({}, { __mode = "k" }) :: any
local arrowShown = false
local arrowRotation: number? = nil
local sinceRefresh = 0
local lastError = -math.huge
local noticed: { [string]: boolean } = {}

------------------------------------------------------------------------------
-- Outils
------------------------------------------------------------------------------

-- Une ligne dans la sortie, une seule fois par clé (Studio).
local function once(key: string, message: string)
	if IS_STUDIO and not noticed[key] then
		noticed[key] = true
		print(`[TheftAlertController] {message}`)
	end
end

-- Un interrupteur (ou sa variante …Dev) par Shared/LiveFeatures, lu à chaque affichage ; absent : coupé.
local function liveOn(name: string): boolean
	local module = Shared:FindFirstChild("LiveFeatures")
	if module == nil or not module:IsA("ModuleScript") then
		return false
	end
	local ok, on = pcall(function(): any
		return (require(module :: any) :: any).On(name)
	end)
	return ok and on == true
end

-- L-898 : Features.TheftAlertV4 / …Dev.
local function v4On(): boolean
	return liveOn("TheftAlertV4")
end

local function playerGui(): Instance?
	return localPlayer:FindFirstChildOfClass("PlayerGui")
end

local function bodyOf(player: Player): (BasePart?, Humanoid?)
	local character = player.Character
	if character == nil then
		return nil, nil
	end
	local root = character:FindFirstChild("HumanoidRootPart")
	local part = if root and root:IsA("BasePart") then root :: BasePart else nil
	return part, character:FindFirstChildOfClass("Humanoid")
end

-- Le vol de `thief` s'affiche-t-il encore ? Parti ou mort : non. Personnage absent (streaming) : oui.
local function stillThere(thief: Player): boolean
	if thief.Parent ~= Players then
		return false
	end
	local character = thief.Character
	local humanoid = if character then character:FindFirstChildOfClass("Humanoid") else nil
	return humanoid == nil or humanoid.Health > 0
end

local function itemName(itemId: string): string
	local def = Items.ById[itemId]
	return if def then def.DisplayName else UNKNOWN_ITEM
end

local function keysOf<K, V>(map: { [K]: V }): { K }
	local list: { K } = {}
	for key in map do
		table.insert(list, key)
	end
	return list
end

local function setText(element: GuiObject?, text: string)
	if element and (element:IsA("TextLabel") or element:IsA("TextButton")) then
		local label = element :: any
		if label.Text ~= text then
			label.Text = text
		end
	end
end

local function textOf(element: GuiObject?): string?
	if element and (element:IsA("TextLabel") or element:IsA("TextButton")) then
		return (element :: any).Text
	end
	return nil
end

local function setVisible(element: GuiObject?, visible: boolean)
	if element and element.Visible ~= visible then
		element.Visible = visible
	end
end

------------------------------------------------------------------------------
-- Écran
------------------------------------------------------------------------------

local function guiObject(root: Instance, name: string): GuiObject?
	local found = Find.path(root, name)
	return if found and found:IsA("GuiObject") then found :: GuiObject else nil
end

-- L-1050 (RobbedCards) : la plaque du décompte du nouvel écran ; nil : écran d'avant, ou coupé.
local function timerPlate(): GuiObject?
	local gui = playerGui()
	local screen = if gui then gui:FindFirstChild(SCREEN_NAME) else nil
	local plate = if screen and screen:IsA("ScreenGui") then guiObject(screen, TIMER_PLATE) else nil
	return if plate and liveOn("RobbedCards") and liveOn("RobbedOneDisplay") then plate else nil
end

local function clementView(screen: ScreenGui): View
	local viewport = guiObject(screen, ITEM_VIEWPORT)
	return {
		gui = screen,
		banner = guiObject(screen, BANNER),
		thiefName = guiObject(screen, THIEF_NAME),
		itemName = guiObject(screen, ITEM_NAME),
		arrow = guiObject(screen, ARROW),
		itemChip = guiObject(screen, ITEM_CHIP),
		itemIcon = guiObject(screen, ITEM_ICON),
		itemViewport = if viewport and viewport:IsA("ViewportFrame") then viewport :: ViewportFrame else nil,
		itemRate = guiObject(screen, ITEM_RATE),
		hintLabel = guiObject(screen, HINT_LABEL),
		headline = nil,
		veil = nil,
		fallback = false,
	}
end

local function fallbackLabel(name: string, parent: Instance, y: number, height: number, maxSize: number): TextLabel
	local label = Instance.new("TextLabel")
	label.Name = name
	label.AnchorPoint = Vector2.new(0.5, 0)
	label.Position = UDim2.fromScale(0.5, y)
	label.Size = UDim2.fromScale(0.94, height)
	label.BackgroundTransparency = 1
	label.Font = Enum.Font.GothamBlack
	label.TextScaled = true
	label.TextColor3 = TEXT_COLOR
	label.Text = ""
	local limit = Instance.new("UITextSizeConstraint")
	limit.MaxTextSize = maxSize
	limit.Parent = label
	label.Parent = parent
	return label
end

-- Repli V0 (voir l'en-tête) : rouge, sans style, rien de cliquable (le voile laisse passer les touches).
local function makeFallback(gui: Instance): View
	local screen = Instance.new("ScreenGui")
	screen.Name = FALLBACK_NAME
	screen.ResetOnSpawn = false
	screen.IgnoreGuiInset = true
	screen.DisplayOrder = DISPLAY_ORDER
	screen.Enabled = false

	local veil = Instance.new("Frame")
	veil.Name = "Veil"
	veil.Size = UDim2.fromScale(1, 1)
	veil.BackgroundColor3 = ALERT_RED
	veil.BackgroundTransparency = VEIL_TRANSPARENCY
	veil.BorderSizePixel = 0
	veil.Active = false -- les clics et les touches passent : la batte doit pouvoir frapper
	veil.Parent = screen

	local banner = Instance.new("Frame")
	banner.Name = BANNER
	banner.AnchorPoint = Vector2.new(0.5, 0.5)
	banner.Position = UDim2.fromScale(0.5, BANNER_Y)
	banner.Size = UDim2.fromScale(1, BANNER_HEIGHT)
	banner.BackgroundColor3 = ALERT_RED
	banner.BorderSizePixel = 0
	banner.Active = false
	banner.Parent = screen

	local headline = fallbackLabel("Headline", banner, 0.08, 0.56, 64)
	local action = fallbackLabel("Action", banner, 0.66, 0.28, 40)
	action.Text = ACTION_TEXT

	screen.Parent = gui
	return {
		gui = screen,
		banner = banner,
		thiefName = nil,
		itemName = nil,
		arrow = nil,
		itemChip = nil,
		itemIcon = nil,
		itemViewport = nil,
		itemRate = nil,
		hintLabel = nil,
		headline = headline,
		veil = veil,
		fallback = true,
	}
end

-- L'écran à remplir : celui de Clément (le repli est alors détruit), sinon le repli, créé seulement
-- quand il y a quelque chose à montrer.
local function resolveView(needed: boolean): View?
	local gui = playerGui()
	if gui == nil then
		return nil
	end
	local screen = gui:FindFirstChild(SCREEN_NAME)
	if screen and screen:IsA("ScreenGui") then
		if fallback then
			fallback.gui:Destroy()
			fallback = nil
			FallbackSignal.Withdraw("TheftAlert", `PlayerGui.{SCREEN_NAME}`)
		end
		local current = view
		if current and current.gui == screen then
			return current
		end
		return clementView(screen :: ScreenGui)
	end
	if fallback and fallback.gui.Parent == nil then
		fallback = nil
	end
	if fallback == nil and needed then
		FallbackSignal.Report("TheftAlert", "écran absent", `PlayerGui.{SCREEN_NAME}`)
		fallback = makeFallback(gui)
	end
	return fallback
end

-- L-898 : « $X/s » de l'objet volé, comme l'Index (Formulas.ItemIncome, sans décimales) ; nil si illisible.
local function rateText(itemId: string): string?
	local ok, income = pcall(function(): number
		return Formulas.RoundIncome(Formulas.ItemIncome(itemId))
	end)
	if not ok or type(income) ~= "number" or income ~= income or income < 0 or income >= math.huge then
		return nil
	end
	return `{Format.money(income)}/s`
end

-- L-898 v14 : l'objet volé en 3D dans ItemViewport. Une seule copie (gardée tant que l'objet et l'écran sont les mêmes) ;
-- model = nil : modèle introuvable, pas recherché à chaque passe.
type Item3D = { viewport: ViewportFrame, itemId: string, model: Instance?, camera: Camera? }
local item3D: Item3D? = nil
-- Rien de ce qu'un ViewportFrame ne dessine pas (un Sound y jouerait quand même).
local NOT_DRAWN = { "LuaSourceContainer", "Sound", "ParticleEmitter", "Trail", "Beam", "Light", "LayerCollector", "Highlight", "ProximityPrompt" }

local function clearItem3D()
	local current = item3D
	item3D = nil
	if current == nil then
		return
	end
	if current.model then
		current.model:Destroy()
	end
	if current.camera then
		(current.viewport :: any).CurrentCamera = nil
		current.camera:Destroy()
	end
end

local function itemCopy(itemId: string): Model?
	local def = Items.ById[itemId]
	local assets = ReplicatedStorage:FindFirstChild("Assets")
	local folder = if assets then assets:FindFirstChild("Items") else nil
	local template = if folder and def then folder:FindFirstChild(def.Asset, true) else nil
	if template == nil or not (template:IsA("Model") or template:IsA("BasePart")) then
		return nil
	end
	local copy: Instance? = template:Clone()
	if copy == nil then
		return nil -- Archivable = false
	end
	for _, descendant in copy:GetDescendants() do
		for _, class in NOT_DRAWN do
			if descendant:IsA(class) then
				descendant:Destroy()
				break
			end
		end
	end
	if copy:IsA("Model") then
		return copy :: Model
	end
	local model = Instance.new("Model")
	copy.Parent = model
	model.PrimaryPart = copy :: BasePart
	return model
end

-- Montre `itemId` dans `viewport` ; true s'il y est. Caméra de Config/SecuredCard.Preview (carte de l'objet sauvé, UI_Escape) :
-- de face (−Z du pivot), un peu au-dessus, à une distance qui montre tout l'objet.
local function showItem3D(viewport: ViewportFrame, itemId: string): boolean
	local current = item3D
	if current and current.viewport == viewport and current.itemId == itemId then
		return current.model ~= nil
	end
	clearItem3D()
	local made: Item3D = { viewport = viewport, itemId = itemId, model = nil, camera = nil }
	item3D = made
	local ok, err = pcall(function(): any
		local settings = Config:FindFirstChild("SecuredCard")
		local model = if settings then itemCopy(itemId) else nil
		if model == nil then
			return nil
		end
		local spec = (require(settings :: any) :: any).Preview
		model:PivotTo(CFrame.new())
		local center, size = model:GetBoundingBox()
		local camera = Instance.new("Camera")
		camera.FieldOfView = spec.FieldOfView
		local distance = math.max(size.Magnitude / 2, 0.1) / math.tan(math.rad(spec.FieldOfView / 2)) * spec.Margin
		local focus = center.Position
		camera.CFrame = CFrame.lookAt(focus + Vector3.new(0, size.Y * spec.Lift, -distance), focus)
		camera.Parent = viewport
		model.Parent = viewport
		viewport.CurrentCamera = camera
		made.model = model
		made.camera = camera
		return nil
	end)
	if not ok then
		once("item3d", `objet {itemId} en 3D impossible, l'icône reste : {err}`)
	end
	return made.model ~= nil
end

-- L-898 : « HIT THEM! », l'icône de l'objet volé et son revenu par seconde ; aucun chrono sur le bandeau. Une alerte
-- d'intrusion (sans objet) ou un objet sans icône livrée cache ce qui n'a rien à montrer.
local function showItem(target: View, theft: Theft)
	setText(target.hintLabel, ACTION_TEXT)
	local hasItem = theft.ItemId ~= ""
	local icon = target.itemIcon
	local texture = if hasItem then Icons.get(theft.ItemId) else nil
	local viewport = target.itemViewport
	local in3D = false
	if viewport and hasItem and liveOn("SmallScreens2212") then
		in3D = showItem3D(viewport, theft.ItemId)
	else
		clearItem3D()
	end
	if icon and icon:IsA("ImageLabel") then
		if texture and (icon :: ImageLabel).Image ~= texture then
			(icon :: ImageLabel).Image = texture
		end
		setVisible(icon, texture ~= nil and not in3D)
	end
	local rate = if hasItem then rateText(theft.ItemId) else nil
	if rate then
		setText(target.itemRate, rate)
	end
	setVisible(target.itemRate, rate ~= nil)
	setVisible(target.itemChip, hasItem)
end

-- L-898 : position d'origine du bandeau (posée par Clément), retrouvée quand le bloc POLICE part ou l'interrupteur est coupé.
local bannerBase: { [Instance]: UDim2 } = setmetatable({}, { __mode = "k" }) :: any

-- Bloc POLICE visible (HudController.IsPoliceTimerShown) : le bandeau descend à Banner@PoliceStackY.
local function placeBanner(target: View)
	local banner = target.banner
	if banner == nil or target.fallback then
		return
	end
	local stored: UDim2? = bannerBase[banner]
	if stored == nil and not v4On() then
		return -- coupé et jamais déplacé : rien à lire ni à rendre
	end
	-- L-1025 : pendant son apparition, Motion recentre le bandeau (Position compensée) : lue et écrite par lui.
	local base: UDim2 = stored or Motion.Unplaced(banner, banner.Position)
	bannerBase[banner] = base
	local stackY = banner:GetAttribute(POLICE_STACK_ATTRIBUTE)
	local want = base
	if type(stackY) == "number" and v4On() then
		local hudModule = script.Parent:FindFirstChild("HudController")
		local ok, police = pcall(function(): any
			return (require(hudModule :: any) :: any).IsPoliceTimerShown()
		end)
		if ok and police == true then
			want = UDim2.new(want.X.Scale, want.X.Offset, stackY, want.Y.Offset)
		end
	end
	local eventTopY = localPlayer:GetAttribute("EventTopTheftY") -- L-1030 : sous la rangée des événements (EventTop/Under)
	if type(eventTopY) == "number" then
		want = UDim2.new(want.X.Scale, want.X.Offset, 0, eventTopY)
	end
	want = Motion.Placed(banner, want)
	local now: UDim2 = banner.Position
	if now.Y.Scale ~= want.Y.Scale or now.Y.Offset ~= want.Y.Offset then
		banner.Position = want
	end
end

-- L-1050 (RobbedOneDisplay) : « BOB, EVE, CY +2 », le voleur de `theft` puis les autres, du plus récent au plus ancien.
local function allThieves(theft: Theft): string
	local names = { string.upper(theft.Thief.DisplayName) }
	for index = #thefts, 1, -1 do
		local thief = thefts[index].Thief
		if thief ~= theft.Thief and #names < MAX_NAMES then
			table.insert(names, string.upper(thief.DisplayName))
		end
	end
	local more = #thefts - #names -- un seul vol par voleur dans `thefts`
	return table.concat(names, ", ") .. (if more > 0 then ` +{more}` else "")
end

-- L-1036 : UI/HudMask quand le chrono du verrou cache cet écran (masque de LockTrapController) ; nil sinon, ou absent d'un banc.
local function maskOver(screen: ScreenGui): any
	local folder = script.Parent:FindFirstChild("UI")
	local module = if folder then folder:FindFirstChild("HudMask") else nil
	local api: any = if module then (require :: any)(module) else nil
	return if api and api.IsActive(LOCK_MASK) and api.IsMasked(screen) then api else nil
end

local function showView(target: View, theft: Theft)
	local thiefText = string.upper(theft.Thief.DisplayName)
	-- Vague 33 : alerte d'intrusion (porte cassée, intrus dans la boutique), sans objet.
	local itemText = if theft.ItemId == "" then INTRUSION_TEXT else string.upper(itemName(theft.ItemId))
	setText(target.thiefName, if liveOn("RobbedOneDisplay") then allThieves(theft) else thiefText)
	setText(target.itemName, itemText)
	local headline = target.headline
	if headline then
		setText(headline, string.format(HEADLINE, thiefText, itemText))
	end
	setVisible(target.banner, true)
	setVisible(target.thiefName, timerPlate() == nil or not liveOn("WantedList")) -- L-1050 : les cartes portent les noms
	setVisible(target.itemName, true)
	if not target.fallback and v4On() then
		showItem(target, theft)
	end
	local mask = maskOver(target.gui)
	if mask then
		mask.SetShown(target.gui, true) -- L-1036 : montré quand le masque s'en va
	else
		Motion.Open(target.gui) -- déjà ouvert : rien
	end
end

-- Rien à montrer : l'écran de Clément (qui peut arriver allumé de StarterGui, ou revenir à chaque
-- réapparition) et le repli restent éteints. Motion.Close : sortie animée d'un écran ouvert pendant
-- un vol, extinction immédiate d'un écran arrivé allumé au repos.
local function hideScreens()
	local gui = playerGui()
	local screen = if gui then gui:FindFirstChild(SCREEN_NAME) else nil
	if screen and screen:IsA("ScreenGui") and screen.Enabled then
		Motion.Close(screen :: ScreenGui)
	elseif screen and screen:IsA("ScreenGui") then
		local mask = maskOver(screen)
		if mask then
			mask.SetShown(screen, false) -- L-1036 : alerte finie pendant le masque : elle ne revient pas avec lui
		end
	end
	if fallback and fallback.gui.Enabled then
		Motion.Close(fallback.gui)
	end
	-- L-898 v14 : la copie 3D part une fois l'écran éteint (relu à chaque passe : la sortie animée finie).
	if item3D and not (screen and screen:IsA("ScreenGui") and screen.Enabled) then
		clearItem3D()
	end
end

------------------------------------------------------------------------------
-- Sirène
------------------------------------------------------------------------------

local function stopSiren()
	local sound = siren
	siren = nil
	if sound then
		sound:Stop()
		sound:Destroy()
	end
end

local function startSiren()
	stopSiren()
	if shopAlarm and shopAlarm.RingOwn() then
		return -- L-1057 (Clément 26/12) : l'alarme de sa boutique, à la place de la sirène
	end
	local name = PvP.AlertSirenSound
	local template = MarkerSounds.find(name)
	if template == nil then
		once("siren", `son « {name} » absent de ReplicatedStorage.{table.concat(MarkerSounds.Folder, ".")} (DEV-051) : alerte muette`)
		return
	end
	local sound = template:Clone()
	sound.Name = SIREN_NAME
	sound.Parent = SoundService
	sound.Ended:Once(function()
		if siren == sound then
			siren = nil
		end
		sound:Destroy()
	end)
	sound:Play()
	siren = sound
end

------------------------------------------------------------------------------
-- Surbrillance
------------------------------------------------------------------------------

local function removeGlow(thief: Player)
	local glow = glows[thief]
	if glow == nil then
		return
	end
	glows[thief] = nil
	glow.highlight:Destroy()
	local outline = glow.outline
	if glow.outlineOff and outline and outline.Parent ~= nil then
		outline.Enabled = true -- le contour de CarryService revient (l'objet est encore porté)
	end
end

-- Surbrillance de `thief` : créée sur son personnage actuel, et son StolenOutline coupé dès qu'il
-- arrive (le visuel porté peut arriver après l'alerte, avec le streaming).
local function keepGlow(thief: Player)
	local character = thief.Character
	local existing: Glow? = glows[thief]
	if existing and (existing.character ~= character or existing.highlight.Parent == nil) then
		removeGlow(thief)
		existing = nil
	end
	if character == nil then
		return
	end
	local glow: Glow
	if existing then
		glow = existing
	else
		local highlight = Instance.new("Highlight")
		highlight.Name = HIGHLIGHT_NAME
		highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
		highlight.FillColor = ALERT_RED
		highlight.FillTransparency = HIGHLIGHT_FILL_TRANSPARENCY
		highlight.OutlineColor = ALERT_RED
		highlight.OutlineTransparency = 0
		highlight.Adornee = character
		highlight.Parent = character
		local created: Glow = { highlight = highlight, character = character, outline = nil, outlineOff = false }
		glows[thief] = created
		glow = created
	end
	-- L'objet porté est rangé hors du personnage (CarryVisualOutside, Workspace/CarryVisuals/<UserId>) : son contour se cherche là
	-- d'abord, puis dans le personnage (interrupteur coupé).
	local slot = CarryVisualFind.SlotOf(thief)
	local outline = glow.outline
	if outline == nil or not (outline:IsDescendantOf(character) or (slot ~= nil and outline:IsDescendantOf(slot))) then
		local found = (if slot then slot:FindFirstChild(STOLEN_OUTLINE, true) else nil) or character:FindFirstChild(STOLEN_OUTLINE, true)
		outline = if found and found:IsA("Highlight") then found :: Highlight else nil
		glow.outline = outline
		glow.outlineOff = false
	end
	if outline and outline.Enabled then
		outline.Enabled = false
		glow.outlineOff = true
	end
end

-- Les MAX_HIGHLIGHTS voleurs les plus récents sont surlignés, les autres plus.
local function syncGlows()
	local wanted: { [Player]: boolean } = {}
	local count = 0
	for index = #thefts, 1, -1 do
		local thief = thefts[index].Thief
		if count < MAX_HIGHLIGHTS and not wanted[thief] then
			wanted[thief] = true
			count += 1
		end
	end
	for _, thief in keysOf(glows) do
		if not wanted[thief] then
			removeGlow(thief)
		end
	end
	for thief in wanted do
		keepGlow(thief)
	end
end

-- a483 : contour rouge de l'objet volé chez la victime seule (voir STOLEN_OUTLINE). Un voleur annoncé avec un objet
-- (ItemId non vide) et l'objet dans son personnage : un Highlight local sur ce modèle ; sinon aucun.
local function syncItemMarks()
	local api = stolenOutline()
	local on = api ~= nil and api.VictimOnly()
	local wanted: { [Player]: Instance } = {}
	if on then
		for _, theft in thefts do
			local character = theft.Thief.Character
			local model = if theft.ItemId ~= "" and character then CarryVisualFind.Find(character) else nil
			if model and model:IsA("Model") then
				wanted[theft.Thief] = model
			end
		end
	end
	for _, thief in keysOf(itemMarks) do
		local mark = itemMarks[thief]
		local model: Instance? = wanted[thief]
		if not model or mark.Parent ~= model then
			itemMarks[thief] = nil
			mark:Destroy()
		end
	end
	if api == nil then
		return
	end
	for thief, model in wanted do
		if not itemMarks[thief] then
			local mark = Instance.new("Highlight")
			mark.Name = api.LocalName
			mark.FillTransparency = 1
			mark.OutlineColor = api.Color
			mark.OutlineTransparency = 0
			mark.DepthMode = Enum.HighlightDepthMode.Occluded
			mark.Parent = model
			itemMarks[thief] = mark
		end
	end
end

------------------------------------------------------------------------------
-- Flèche
------------------------------------------------------------------------------

-- Angle (degrés, sens des aiguilles d'une montre) de `target` vu de la caméra, à l'horizontale :
-- 0 = droit devant, 90 = à droite, ±180 = derrière. nil si la cible est à l'aplomb de la caméra.
local function compassAngle(camera: Camera, target: Vector3): number?
	local frame = camera.CFrame
	local offset = target - frame.Position
	local flat = Vector3.new(offset.X, 0, offset.Z)
	local look = Vector3.new(frame.LookVector.X, 0, frame.LookVector.Z)
	if look.Magnitude < 1e-3 then
		look = Vector3.new(frame.UpVector.X, 0, frame.UpVector.Z) -- caméra à la verticale : le haut de l'écran
	end
	if flat.Magnitude < 1e-3 or look.Magnitude < 1e-3 then
		return nil
	end
	local ahead = look.Unit
	local right = Vector3.new(-ahead.Z, 0, ahead.X)
	return math.deg(math.atan2(flat:Dot(right), flat:Dot(ahead)))
end

local function updateArrow()
	local current = thefts[#thefts]
	local target = view
	local arrow = if target then target.arrow else nil
	if current == nil or arrow == nil then
		arrowShown = false -- L-175 : sans Arrow, plus de flèche du tout
		return
	end
	local root = bodyOf(current.Thief)
	local camera = Workspace.CurrentCamera
	if root == nil or camera == nil then
		setVisible(arrow, false)
		arrowShown = false
		return
	end
	local angle = compassAngle(camera, root.Position)
	if angle then
		local base = arrowBase[arrow]
		if base == nil then
			base = arrow.Rotation
			arrowBase[arrow] = base
		end
		local rotation = (base :: number) + angle
		if math.abs(arrow.Rotation - rotation) > 0.05 then
			arrow.Rotation = rotation
		end
		arrowRotation = angle
	end
	setVisible(arrow, true)
	arrowShown = true
end

------------------------------------------------------------------------------
-- Affichage
------------------------------------------------------------------------------

local function hideAll()
	shown = false
	stopSiren()
	if shopAlarm then
		shopAlarm.StopOwn()
	end
	for _, thief in keysOf(glows) do
		removeGlow(thief)
	end
	syncItemMarks() -- a483 : plus aucun vol annoncé, plus aucun contour d'objet
	arrowShown = false
	arrowRotation = nil
	hideScreens()
end

-- Applique l'état (vols en cours) : sans effet s'il n'a pas changé.
local function apply()
	local current = thefts[#thefts]
	if current == nil then
		if shown then
			hideAll()
		else
			hideScreens()
		end
		return
	end
	local target = resolveView(true)
	view = target
	if target then
		showView(target, current)
		if target.fallback then
			once("fallback", "UI_TheftAlert pas encore livré : bannière V0")
		else
			once("screen", "bannière : écran UI_TheftAlert de Clément")
		end
	end
	if target then
		placeBanner(target)
	end
	if not shown then
		shown = true
		startSiren()
	end
	syncGlows()
	syncItemMarks()
end

local function pulse()
	local target = view
	local veil = if target then target.veil else nil
	if veil then
		veil.BackgroundTransparency = VEIL_TRANSPARENCY + VEIL_PULSE * math.sin(os.clock() * 2 * math.pi / VEIL_PERIOD)
	end
end

local function step(deltaTime: number)
	for index = #thefts, 1, -1 do
		if not stillThere(thefts[index].Thief) then
			table.remove(thefts, index) -- mort ou départ du voleur : le serveur va aussi l'annoncer
			dirty = true
		end
	end
	if notify then -- à l'image d'après : une erreur de surbrillance dans `apply` ne prive pas les cartes de la liste
		notify = false
		for _, fn in listeners do
			task.spawn(fn)
		end
	end
	sinceRefresh += deltaTime
	if dirty or sinceRefresh >= REFRESH_INTERVAL then
		notify = dirty
		dirty = false
		sinceRefresh = 0
		apply()
	end
	if shown then
		updateArrow()
		pulse()
	end
end

-- TheftAlert(active, thief?, itemId?) (Net/Definitions). Un voleur nil : il est parti entre l'envoi
-- et l'arrivée du message (le false suit).
local function onTheftAlert(active: boolean, thief: Player?, itemId: string?)
	if active ~= true then
		table.clear(thefts)
		dirty = true
		return
	end
	if thief == nil or thief == localPlayer then
		once("thief", "TheftAlert(true) sans voleur valable : ignoré")
		return
	end
	for index = #thefts, 1, -1 do
		if thefts[index].Thief == thief then
			table.remove(thefts, index)
		end
	end
	table.insert(thefts, { Thief = thief, ItemId = itemId or "" })
	dirty = true
end

------------------------------------------------------------------------------
-- API
------------------------------------------------------------------------------

function TheftAlertController.GetState(): { [string]: any }
	local current = if shown then thefts[#thefts] else nil
	local target = if shown then view else nil
	local count = 0
	for _ in glows do
		count += 1
	end
	return {
		Active = shown,
		Thefts = #thefts,
		Thief = if current then current.Thief else nil,
		ItemId = if current then current.ItemId else nil,
		ThiefName = if target then textOf(target.thiefName) else nil,
		ItemName = if target then textOf(target.itemName) else nil,
		Headline = if target and target.headline then target.headline.Text else nil,
		Fallback = target ~= nil and target.fallback,
		Arrow = arrowShown,
		ArrowRotation = if arrowShown then arrowRotation else nil,
		Highlights = count,
		ItemOutlines = #keysOf(itemMarks), -- a483 : contours rouges d'objet posés ici (victime seule)
		Siren = siren ~= nil,
	}
end

function TheftAlertController.IsShown(): boolean
	return shown
end

-- a477 (L-385 point 4) : un voleur porte-t-il un objet du joueur local (vol annoncé avec un objet, voleur encore là) ?
-- L'alerte d'intrusion seule (porte cassée, sans objet) ne compte pas. Lu par MusicController (MUS_Victim).
function TheftAlertController.IsRobbed(): boolean
	for _, theft in thefts do
		if theft.ItemId ~= "" and stillThere(theft.Thief) then
			return true
		end
	end
	return false
end

TheftAlertController.TimerPlate = timerPlate

function TheftAlertController.Thieves(): { Theft }
	return table.clone(thefts)
end

function TheftAlertController.OnChange(fn: () -> ())
	table.insert(listeners, fn)
end

-- L-1050 (RobbedCards, point 7) : haut de la place 2, en px de l'écran entier : celui de Banner (ancré en haut) sans événement.
local function secondPlace(): number?
	local plate = timerPlate()
	local screen = if plate then plate:FindFirstAncestorWhichIsA("ScreenGui") else nil
	local banner = if screen then guiObject(screen, BANNER) else nil
	if screen == nil or banner == nil then
		return nil
	end
	local home = bannerBase[banner] or Motion.Unplaced(banner, banner.Position)
	return screen.AbsolutePosition.Y + home.Y.Scale * screen.AbsoluteSize.Y + home.Y.Offset
end

-- L-1050 (RobbedOneDisplay) : la ligne du verrou écrite pour le propriétaire se tait pendant l'alerte. Accroche de LockTrapController
-- (celle de l'écran de duel, posée dans son Init, est gardée) ; la ligne de l'intrus enfermé n'est pas touchée. RobbedCards : la
-- plaque où ce contrôleur écrit le décompte, et la place de la ligne de l'intrus.
local function quietLockLine()
	local module = script.Parent:FindFirstChild("LockTrapController")
	if module == nil or not module:IsA("ModuleScript") then
		return
	end
	local LockTrapController = (require :: any)(module)
	local LockTrap = require(Config:WaitForChild("LockTrap"))
	LockTrapController.AlertPlate = timerPlate
	LockTrapController.SecondPlace = secondPlace
	-- L-1036 : un voleur annoncé avec un objet, que le verrou ne retient plus : l'alerte doit revenir.
	LockTrapController.StolenOutside = function(): boolean
		for _, theft in thefts do
			if theft.ItemId ~= "" and stillThere(theft.Thief) and theft.Thief:GetAttribute(LockTrap.StateAttribute) == nil then
				return true
			end
		end
		return false
	end
	local covered: () -> boolean = LockTrapController.Covered
	LockTrapController.Covered = function(): boolean
		if covered() then
			return true
		end
		if LockTrapController.Counter() then
			return false -- L-1036 : la carte à droite remplace l'alerte (LockTrapController la masque)
		end
		local state = localPlayer:GetAttribute(LockTrap.StateAttribute)
		local states = LockTrap.States
		return shown and (state == states.Hunt or state == states.Escaping or state == states.Chase) and liveOn("RobbedOneDisplay")
	end
end

function TheftAlertController.Start()
	quietLockLine()
	local Net = require(Shared:WaitForChild("Net"):WaitForChild("Net")) :: any
	Net.Client.TheftAlert:Connect(onTheftAlert)
	hideScreens()
	if liveOn("TopBannerOrder") then -- L-1045 : RUN! arrive ou part, le bandeau change de place tout de suite
		localPlayer:GetAttributeChangedSignal("EventTopTheftY"):Connect(function()
			dirty = true
		end)
	end
	local function onError(err: any) -- a283 (audit a271 point 12) : définie une fois, pas une fermeture par image
		if os.clock() - lastError >= ERROR_INTERVAL then
			lastError = os.clock()
			warn(`[TheftAlertController] {err}`)
		end
	end
	RunService.Heartbeat:Connect(function(deltaTime: number)
		xpcall(step, onError, deltaTime)
	end)
end

return TheftAlertController
