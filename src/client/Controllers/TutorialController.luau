--!strict
-- TutorialController (DEV-046, client) : bulle et flèche au sol du tutoriel (Partie 1, sections 3,
-- 5.11 et 5.12 ; contrat UI 2.2 : `UI_Tutorial` avec `Bubble`, son `Label`, et `NextButton`).
--
-- Le serveur décide tout (TutorialService) et envoie TutorialStep(step, hint?, target?) : l'étape
-- (0 = plus de tuto : tout est caché), l'indice à afficher (clé de Config/Tutorial.Hints, nil = la
-- bulle de l'étape) et le point visé par la flèche (nil = pas de flèche). Ce contrôleur affiche, et
-- n'envoie que TutorialSkip (le serveur vérifie l'étape).
--
-- Bulle :
--   - texte : Hints[hint] s'il est donné, sinon Steps[step].Bubble (rien à l'étape 10, sauf un
--     indice ; vague 52 : plus de ShelfBubble, la bulle de l'étape est celle du rayon). Seul choix fait ici : EquipFists aux étapes 1 et 2, quand le serveur n'envoie pas
--     d'indice, que la cible est la vitrine d'un magasin PNJ (pas la porte de la boutique, par où la
--     flèche passe d'abord), que le joueur en est à EQUIP_HINT_RADIUS studs et qu'il n'a pas son
--     outil de casse en main (Tool avec l'attribut ToolId de ToolService) ;
--   - écran de Clément, s'il est livré : PlayerGui/UI_Tutorial (copié depuis StarterGui), texte dans
--     Bubble.Label. Seuls Enabled de l'écran, le texte et la visibilité du bouton Passer sont
--     touchés (2.2, « Libre pour Ironix ») ;
--   - repli V0 tant que UI_Tutorial manque (ou n'a pas de Bubble.Label) : un écran gris fait par le
--     code, TutorialV0 dans le PlayerGui, avec les noms du contrat (Bubble, Label, NextButton),
--     clairement provisoire et sans style. Il est détruit dès que UI_Tutorial arrive ;
--   - bouton Passer : SkipButton de UI_Tutorial s'il existe (nom proposé à Clément), sinon
--     NextButton ; visible à partir de l'étape SkipFromStep (5), avec la bulle ;
--   - la bulle et la flèche se cachent pendant que UI_Unbox, UI_WeaponShop ou UI_AuraShop est ouvert
--     (Enabled), pour ne rien recouvrir.
--
-- Flèche au sol, côté client seulement, dans un dossier TutorialArrow de la caméra (rien n'est
-- répliqué) : un Beam entre les pieds du joueur et la cible, plus un repère au-dessus de la cible.
-- Beam : copie de Config.Tutorial.ArrowAsset (FX_Tutorial_Arrow, un Beam de Clément, UI-006) cherché
-- dans ReplicatedStorage/Assets, sous-dossiers compris, sinon un Beam V0 doré qui s'affine vers la
-- cible. Repère : copie de MarkerAsset (FX_Tutorial_Marker, Model ou pièce, pivot posé sur la cible),
-- sinon une boule V0 qui flotte. La flèche se cache à ARRIVE_RADIUS studs de la cible.
--
-- Liste des tâches (vague 60, a197 ; Cantin : « je savais pas qu'est-ce qu'il fallait qu'on fasse, où on en était et
-- pourquoi ») : TutorialStep porte aussi la progression (have, need) ; Shared/TutorialTasks en fait les lignes (but,
-- ce qu'il faut faire avec la progression, raison, tâches faites cochées). Écran de Clément avec `Tasks.Template`
-- (noms proposés, facultatifs : Goal, Check, Progress, Why) : une copie par tâche montrée, dans Tasks ; sans lui, la
-- tâche et sa progression s'écrivent sous la bulle, dans Bubble.Label (« Buy the Wrench (5/10): Earn cash: $100 /
-- $300 to buy the Wrench »). Le repli V0 du code a son propre panneau Tasks gris, aux mêmes noms. ProtectShop (fin du
-- tuto) : toutes les tâches cochées. Passer (vague 60) : une étape à la fois (le serveur choisit la suivante) ; sans
-- réponse du serveur en SkipReplyTimeout s, la bulle revient.
--
-- Vague 73 (a256, L-242 point 5) : le repère de Clément rebondit (Tutorial.MarkerBob, MarkerPeriod) ; aux étapes de
-- Tutorial.Focus.Targets (7 : la clé à molette, 8 : la première aura), quand la boutique est ouverte et la carte
-- visible, UI_TutorialFocus de Clément s'allume : Focus posé sur le BuyButton (Margin px autour, barre de Roblox
-- comprise), sans voile sur le reste (vague 75, L-262 point 2 : Focus.Veil) ; Pointer se montre après HesitateTime s.
-- Seuls Enabled de l'écran, Position et Size de Focus, Enabled de son UIStroke Veil et Visible de Pointer sont
-- touchés. Écran absent : rien.
--
-- L-603 (Clément, 03/12 ; paquet du chef UI du 30/11 ; Features.TutorialV2, TutorialV2Dev dans le jeu DEV, lus à chaque
-- image : rallumable sans republier ; réglages Config/Tutorial.V2). Éteint : tout ce qui précède, inchangé. Allumé :
--   - le UIStroke Focus.Veil suit V2.Veil (voile allumé) ;
--   - sans bouton à mettre en avant, Focus encadre la cible du monde de l'étape (V2.World : colis, objet, présentoir,
--     plaque verte, tapis, arche de la zone 2), retrouvée près du point visé par le serveur (tag, préfixe de nom, ou
--     boîte autour du point), une fois par cible : rectangle à l'écran de sa boîte englobante, WorldMargin px autour,
--     qui respire (1 → 1 + Breath → 1 en BreathPeriod s). Pas de cadre derrière la caméra, hors de l'écran, trop grand
--     (MaxScreenShare), près de la cible (HideNear, sauf KeepNear), sous une boutique ouverte ou l'écran de chargement.
--     Pointer reste caché sur une cible du monde (la flèche au sol suffit) ;
--   - objectif en une ligne dans Bubble.Label : l'indice, sinon la bulle de l'étape, sinon Todos.Do, suivi de la
--     progression (« (4s / 10s) ») ; la liste Tasks est cachée (Visible), et remontrée si l'interrupteur s'éteint ;
--   - à chaque étape passée (rang plus haut ; l'étape 14 compte 12,5) et à la fin (indice ProtectShop), « Done! » en
--     vert (DoneColor) DoneTime s dans Bubble.Label, puis la couleur de Clément revient. Pas après un Passer.
--
-- Tuto v3 (Cantin 05/12 ; Features.TutorialV3, TutorialV3Dev dans le jeu DEV : Config/Tutorial.V3On, relu à chaque
-- image) : bulles et lignes Todos de Config/Tutorial.V3 d'abord (Shared/TutorialTasks.Bubble, Todo : « Buy the
-- Plunger! »), liste des tâches sans « Reach Zone 2 », et à l'étape 7 la carte de la ventouse mise en avant
-- (V3.FocusTargets). Étapes et indices (SneakIn, GuardLight à l'étape 3) : choisis par le serveur. Éteint : inchangé.
--
-- Tuto v4 (Cantin 14/12 ; Features.TutorialV4, TutorialV4Dev dans le jeu DEV, relu à chaque image ; Shared/TutorialV4).
-- Éteint : tout ce qui précède, inchangé. Allumé : la consigne est écrite par TutorialV4Controller (UI_TutorialObjective) ;
-- ici, la bulle reste cachée (ni texte, ni Skip, ni « Done! »), pas de cadre ni de voile sur une cible du monde (V2) ni de
-- contour FX_Tutorial_Highlight (les coins de BB_TutorialTarget les remplacent) ; la flèche au sol reste (FX_Tutorial_Chevrons
-- de Clément s'il est livré, sinon FX_Tutorial_Arrow ou la flèche V0) ; Focus encadre aussi l'élément d'écran choisi par le
-- v4 (SetGuiTarget : case de la barre, sac), sans voile (le voile reste pour la carte d'une boutique ouverte) ; son de
-- l'étape passée : UI_Tuto_Check s'il est livré, sinon UI_Success comme avant.
-- L-883 (guidage v4 de Clément, DEV v2368) : FX_Tutorial_Chevrons en Config/Tutorial.V4.ChevronGroups copies au sol sur la
-- droite joueur → bord de la cible (seuil de sa porte, bord de la plaque), pointe vers ce bout, seules celles à l'écran,
-- un chevron de plus allumé toutes les ChevronStep s (Shared/TutorialV4.ChevronLit, ChevronSpots).
-- L-893 (Features.TutorialV4Marks éteint, le DEV d'aujourd'hui) : avec le tuto v4, ni flèche ni chevrons au sol, ni repère
-- en l'air, ni flèche Pointer du Focus : la seule flèche est celle du bord de TutorialV4Controller.
-- L-893, décision de Cantin du 14/12 (« mets le voile sombre de Clément ») : dans ce cas, Focus d'UI_TutorialFocus encadre
-- à chaque étape la cible (bouton, case de la barre, ou cible du monde de V2.World et Tutorial.V4.World), avec son voile
-- sur tout l'écran et sans respiration ; un seul Focus, donc un seul voile.
--
-- API (client) :
--   TutorialController.GetState() -> { Step, Hint, Text, Target, Shown, Fallback, Arrow, Have, Need, Tasks, Focus,
--       V2, World, Done, V4, WorldObject, Chevrons }
--   TutorialController.SetGuiTarget(object?)   tuto v4 : élément d'écran à encadrer (nil : aucun), posé par TutorialV4Controller
--   TutorialController.SetTargetOverride(point?)   tuto v4, tranche 2 : sous la lampe (indice GuardLight, sans cible du
--       serveur), le point hors lumière trouvé par TutorialV4Controller ; la flèche y va (nil : pas de flèche, comme avant)
-- Tuto v4, tranche 2 (mesure ShopOpened, section 15 V2) : à l'étape 7, l'ouverture de UI_WeaponShop (Enabled passé à vrai)
-- envoie TutorialShopOpened une fois par ouverture (le serveur vérifie l'étape et la distance au comptoir).
--       Ce qui est affiché, pour un test dans Studio (barre de commande côté client). Tasks : les lignes de la
--       liste (Shared/TutorialTasks.Row), vide sans tuto. L-603 : V2 (interrupteur allumé), World (une cible du monde
--       encadrée), Done (« Done! » affiché).

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Tutorial = require(Shared:WaitForChild("Config"):WaitForChild("Tutorial"))
local Find = require(Shared:WaitForChild("Contract"):WaitForChild("Find"))
local TutorialTasks = require(Shared:WaitForChild("TutorialTasks"))
local TutorialV4 = require(Shared:WaitForChild("TutorialV4")) -- L-883 : allumage et pose des chevrons (fonctions pures)
-- a532 : bulle cachée tant que l'écran de chargement n'est pas fermé (Features.LoadingReal / LoadingRealDev).
-- Shared/LoadingGate absent (anciens arbres) : rien n'attend.
local loadingGateModule = Shared:FindFirstChild("LoadingGate")
local LoadingGate: any = nil
if loadingGateModule then
	local ok, gate = pcall(require, loadingGateModule :: any)
	LoadingGate = if ok then gate else nil
end
local localPlayerForGate = Players.LocalPlayer
local function loadingDone(): boolean
	return LoadingGate == nil or LoadingGate.IsDone(localPlayerForGate)
end

-- L-603 : interrupteur Features.TutorialV2 (partout) ou TutorialV2Dev (jeu DEV : Config/ProductIds.IsDev), relu à chaque
-- appel (surcharges sans republier de Shared/LiveFeatures). Config/ProductIds absent : IsDev faux (PROD).
local Features = require(Shared:WaitForChild("Config"):WaitForChild("Features")) :: any
local isDev = (function(): boolean
	local module = Shared:WaitForChild("Config"):FindFirstChild("ProductIds")
	if module ~= nil then
		local ok, result = pcall(require, module :: any)
		if ok and type(result) == "table" then
			return (result :: any).IsDev == true
		end
	end
	return false
end)()
-- Clément via Cantin (11/12) : Features.TutorialArrowsCleanup (TutorialArrowsCleanupDev dans le jeu DEV), voir Shared/TutorialArrows.
local TutorialArrows = require(Shared:WaitForChild("TutorialArrows")) :: any
-- Tuto fini (attribut TutorialStep posé à 0 par TutorialService) et nettoyage allumé : plus aucune flèche, même si une
-- étape est restée en mémoire ou qu un reste traîne dans la caméra.
local function tutorialOver(): boolean
	return TutorialArrows.Enabled() and game:GetService("Players").LocalPlayer:GetAttribute("TutorialStep") == 0
end
local function v2On(): boolean
	return Features.TutorialV2 == true or (Features.TutorialV2Dev == true and isDev)
end
-- Cantin 14/12 : tuto v4 (voir l'en-tête), relu à chaque appel.
local function v4On(): boolean
	return Features.TutorialV4 == true or (Features.TutorialV4Dev == true and isDev)
end
-- L-893 (Clément 13/12 au soir : « une seule flèche ») : avec le tuto v4, les marques en plus de la flèche de bord de
-- TutorialV4Controller (ici : flèche ou chevrons au sol, repère en l'air, flèche Pointer du Focus) seulement avec
-- Features.TutorialV4Marks (TutorialV4MarksDev dans le jeu DEV), relu à chaque appel. Éteint : aucune.
local function v4Plain(): boolean
	return v4On() and not (Features.TutorialV4Marks == true or (Features.TutorialV4MarksDev == true and isDev))
end
-- Cadre de Focus sur la cible du monde : L-603 (TutorialV2) sans le tuto v4 ; L-893 : le tuto v4 sans marques (voile sombre,
-- cible éclairée dans un rectangle sobre, Clément et Cantin le 14/12) ; le v4 avec marques : non (coins dorés à la place).
local function worldFocusOn(): boolean
	return (v2On() and not v4On()) or v4Plain()
end

-- Écran de Clément et ses éléments (contrat 2.2). SkipButton : nom proposé, pas encore au contrat.
local SCREEN_NAME = "UI_Tutorial"
local LABEL_PATH = "Bubble.Label"
local SKIP_BUTTON = "SkipButton"
local NEXT_BUTTON = "NextButton"
-- Vague 60 (a197) : liste des tâches, noms proposés à Clément (Contract/UI, facultatifs).
local TASKS_PATH = "Tasks"
local TASK_TEMPLATE = "Template"
local TASK_GOAL = "Goal"
local TASK_CHECK = "Check"
local TASK_PROGRESS = "Progress"
local TASK_WHY = "Why"
local TASK_ROW_ATTRIBUTE = "TutorialTaskRow" -- posé sur les copies du Template (pour les retrouver)
local OUTRO_HINT = "ProtectShop" -- fin du tuto : toutes les tâches cochées
local FALLBACK_ROW_HEIGHT = 0.18 -- V0 : hauteur d'une ligne du panneau Tasks du repli (part de la liste)
local FALLBACK_ROW_GAP = 0.02 -- V0 : écart entre deux lignes
-- Écrans qui cachent la bulle et la flèche quand ils sont ouverts.
local COVERING_SCREENS = { "UI_WeaponShop", "UI_AuraShop" } -- vague 53 : UI_Unbox n'existe plus
-- Attribut posé par ToolService sur le Tool de casse.
local TOOL_ID_ATTRIBUTE = "ToolId"
local ASSETS = "Assets"
-- Vitrine d'un magasin PNJ (contrat 2.1 et 10.4) : seule cible où EquipFists a un sens.
local STORE_TAG = "NPCStore"
local WINDOW_NAME = "Window"
local SAME_POINT = 1 -- studs : la cible reçue est cette vitrine (le serveur vise son centre)

-- Étapes où le joueur doit frapper la vitrine (Config/Tutorial.Steps).
local STEP_ARRIVE = 1
local STEP_HIT = 2
local STEP_TOOL = 7 -- tuto v4, tranche 2 : mesure ShopOpened (étape 7, acheter l'arme)

-- V0 proposés, absents du doc :
local FALLBACK_NAME = "TutorialV0" -- écran de repli, fait par le code tant que UI_Tutorial manque
local SKIP_TEXT = "Skip" -- texte du bouton Passer du repli (anglais, L-036)
local EQUIP_HINT_RADIUS = 20 -- studs : EquipFists près de la vitrine sans outil en main
local ARRIVE_RADIUS = 6 -- studs : la flèche se cache près de la cible
local REFRESH_INTERVAL = 0.2 -- s entre deux mises à jour de la bulle
local ARROW_COLOR = Color3.fromRGB(255, 197, 46) -- or de la planche 10.6 (#FFC52E)
local MARKER_HEIGHT = 3.5 -- studs au-dessus de la cible (repère V0)
local MARKER_BOB = Tutorial.MarkerBob -- studs d'amplitude (vague 73 : repère V0 et repère de Clément, L-242 point 5)
local MARKER_PERIOD = Tutorial.MarkerPeriod -- s
-- Vague 73 (a256, L-242 point 5) : écran UI_TutorialFocus de Clément (facultatif).
local FOCUS = Tutorial.Focus
local FOCUS_FRAME = "Focus"
local FOCUS_POINTER = "Pointer"
local FOCUS_VEIL = "Veil" -- vague 75 : UIStroke de Focus qui assombrissait le reste de l'écran (L-242 point 5)
local V2 = Tutorial.V2 -- L-603
local V4 = Tutorial.V4 -- L-883 : chevrons au sol
local STEP_BOT_ESCAPE = 14 -- L-603 : l'étape 14 se joue entre 12 et 13 (rang 12,5, comme TutorialService)

type View = {
	gui: ScreenGui,
	label: Instance, -- TextLabel ou TextButton : a un Text
	skip: GuiButton?,
	fallback: boolean,
	tasks: Instance?, -- vague 60 : Tasks, s'il a un Template (GuiObject)
	template: GuiObject?,
}

type Arrow = {
	folder: Folder,
	from: Attachment,
	to: Attachment,
	beam: Beam,
	marker: PVInstance,
	markerV0: boolean,
	-- Tuto v4 : copies de FX_Tutorial_Chevrons de Clément (Model : Root et Chevron_1 à 3, pointe vers -Z), à la place du Beam ;
	-- L-883 : V4.ChevronGroups copies sur la droite joueur → cible, et pour chacune ses chevrons du plus proche au plus loin.
	chevrons: { ChevronGroup }?,
}

-- L-883 : une copie de FX_Tutorial_Chevrons ; ranks[1] = les pièces du chevron le plus proche du joueur (Chevron_3, le plus en
-- arrière : Chevron_1 est vers la cible), avec leur transparence d'origine.
type ChevronGroup = { model: Model, ranks: { { parts: { BasePart }, base: { number } } }, lit: { boolean } }

local TutorialController = {}

-- a290 (L-270) : signal de clic de Controllers/UI/Motion.Activated (relâché dans le bord du bouton écrasé par
-- Press = Squash compris, un seul clic par appui) ; sans Motion (banc), l'Activated de Roblox.
local function clicked(button: GuiButton): RBXScriptSignal
	local ui = script.Parent:FindFirstChild("UI")
	local module = if ui then ui:FindFirstChild("Motion") else nil
	if module and module:IsA("ModuleScript") then
		local ok, motion = pcall(require, module)
		if ok and type(motion) == "table" and type((motion :: any).Activated) == "function" then
			return (motion :: any).Activated(button)
		end
	end
	return button.Activated
end


local localPlayer = Players.LocalPlayer
local state = {
	step = 0,
	hint = nil :: string?,
	target = nil :: Vector3?,
	have = nil :: number?, -- vague 60 : progression de l'étape
	need = nil :: number?,
	skipping = false, -- Passer envoyé : tout reste caché jusqu'à la réponse du serveur
	skippedAt = 0, -- os.clock() de l'envoi de Passer
}
local shownRows: { TutorialTasks.Row } = {}
local tasksList: Instance? = nil -- liste remplie la dernière fois, et sa signature (rien ne change : rien n'est refait)
local tasksSignature = ""
local shownText: string? = nil
local shown = false
local fallback: View? = nil
local arrow: Arrow? = nil
local arrowShown = false
local chevronsShown = 0 -- L-883 : copies de FX_Tutorial_Chevrons posées au sol et à l'écran
local boxOf: (object: Instance) -> (CFrame?, Vector3?) -- défini plus bas (Lecture du monde) ; L-883 : bord de la cible
local boundButton: GuiButton? = nil
local skipConnection: RBXScriptConnection? = nil
local skipRemote: any = nil
local focusButton: GuiObject? = nil -- vague 73 : bouton mis en avant (UI_TutorialFocus), depuis focusSince
local focusSince = 0
local focusShown = false
-- L-603 (Features.TutorialV2) :
local worldKey: string? = nil -- cible du monde retrouvée pour ce (step, indice, point) ; nil : à chercher
local worldObject: Instance? = nil -- objet encadré (Model, BasePart), nil : boîte autour du point
local worldPoint: Vector3? = nil -- point visé (boîte PointSize sans objet)
-- L-893 : Name (tuto v4 sans marques, Config/Tutorial.V4.World) : la pièce de ce nom exact près du point.
type WorldSpec = { Tag: string?, Prefix: string?, Name: string?, Point: boolean?, KeepNear: boolean? }
local worldSpec: WorldSpec? = nil
local worldSince = 0 -- début de la respiration
local worldShown = false
local doneUntil = 0 -- os.clock() de fin de « Done! »
local doneLabel: Instance? = nil -- label passé en vert, et sa couleur d'avant
local doneColor: Color3? = nil
local hiddenTasks: GuiObject? = nil -- liste Tasks de Clément cachée par l'objectif en une ligne
local guiOverride: GuiObject? = nil -- tuto v4 : élément d'écran choisi par TutorialV4Controller (SetGuiTarget)
local targetOverride: Vector3? = nil -- tuto v4, tranche 2 : point hors lumière sous la lampe (SetTargetOverride)
local shopOpenedRemote: any = nil -- tuto v4, tranche 2 : TutorialShopOpened (nil : remote absent)
local shopWasOpen = false

------------------------------------------------------------------------------
-- Lecture du monde
------------------------------------------------------------------------------

local function playerGui(): Instance?
	return localPlayer:FindFirstChildOfClass("PlayerGui")
end

local function rootOf(): (BasePart?, Humanoid?)
	local character = localPlayer.Character
	if character == nil then
		return nil, nil
	end
	local root = character:FindFirstChild("HumanoidRootPart")
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	if root == nil or not root:IsA("BasePart") then
		return nil, nil
	end
	return root :: BasePart, humanoid
end

local function holdingTool(): boolean
	local character = localPlayer.Character
	if character == nil then
		return false
	end
	for _, child in character:GetChildren() do
		if child:IsA("Tool") and child:GetAttribute(TOOL_ID_ATTRIBUTE) ~= nil then
			return true
		end
	end
	return false
end

-- La cible est-elle la vitrine d'un magasin PNJ ? Aux étapes 1 et 2, la flèche passe d'abord par la
-- porte de la boutique du joueur (TutorialService, L-050) : près de cette porte, pas d'EquipFists.
-- Même point que le serveur : le centre de la pièce Window, ou le pivot si c'est un Model.
local function isStoreWindow(target: Vector3): boolean
	for _, store in CollectionService:GetTagged(STORE_TAG) do
		local window = Find.path(store, WINDOW_NAME)
		local position: Vector3? = nil
		if window and window:IsA("BasePart") then
			position = (window :: BasePart).Position
		elseif window and window:IsA("Model") then
			position = (window :: Model):GetPivot().Position
		end
		if position and (position - target).Magnitude <= SAME_POINT then
			return true
		end
	end
	return false
end

local function covered(): boolean
	if not loadingDone() then
		return true -- a532 : sous l'écran de chargement
	end
	local gui = playerGui()
	if gui == nil then
		return false
	end
	for _, name in COVERING_SCREENS do
		local screen = gui:FindFirstChild(name)
		if screen and screen:IsA("ScreenGui") and (screen :: ScreenGui).Enabled then
			return true
		end
	end
	return false
end

-- Premier objet de ce nom dans ReplicatedStorage/Assets (sous-dossiers compris).
local function asset(name: string): Instance?
	local assets = ReplicatedStorage:FindFirstChild(ASSETS)
	return if assets then assets:FindFirstChild(name, true) else nil
end

------------------------------------------------------------------------------
-- Bulle
------------------------------------------------------------------------------

-- L'indice montré : celui du serveur, sinon EquipFists (voir l'en-tête), sinon nil.
local function currentHint(): string?
	local hint = state.hint
	if hint == nil and (state.step == STEP_ARRIVE or state.step == STEP_HIT) then
		local root = rootOf()
		local target = state.target
		if
			root
			and target
			and (root.Position - target).Magnitude <= EQUIP_HINT_RADIUS
			and not holdingTool()
			and isStoreWindow(target)
		then
			hint = "EquipFists"
		end
	end
	return hint
end

local function currentText(): string?
	if state.step <= 0 or state.skipping then
		return nil
	end
	local hint = currentHint()
	if hint then
		local text = Tutorial.Hints[hint]
		if text then
			return text
		end
	end
	-- Tuto v3 (Cantin 05/12) : la bulle v3 de l'étape d'abord (« Buy the Plunger! »), via Shared/TutorialTasks.
	return TutorialTasks.Bubble(state.step)
end

-- L-603 : l'objectif en une ligne (indice, sinon bulle de l'étape, sinon Todos.Do), progression entre parenthèses.
local function oneLineText(): string?
	if state.step <= 0 or state.skipping then
		return nil
	end
	local text = currentText()
	if text == nil then
		local todo = TutorialTasks.Todo(state.step) -- tuto v3 : V3.Todos d'abord
		text = if todo then todo.Do else nil
	end
	if text == nil or state.hint == OUTRO_HINT then
		return text
	end
	local line: string = text :: string
	local progress = TutorialTasks.Progress(state.step, state.have, state.need)
	if progress then
		return `{line} ({progress})`
	end
	return line
end

-- Vague 60 : la liste Tasks d'un écran et son Template (GuiObject), sinon nil, nil.
local function tasksOf(screen: Instance): (Instance?, GuiObject?)
	local list = Find.path(screen, TASKS_PATH)
	local template = if list then list:FindFirstChild(TASK_TEMPLATE) else nil
	if list and template and template:IsA("GuiObject") then
		return list, template :: GuiObject
	end
	return nil, nil
end

-- Écran de Clément s'il a au moins Bubble.Label.
local function clementView(gui: Instance): View?
	local screen = gui:FindFirstChild(SCREEN_NAME)
	if screen == nil or not screen:IsA("ScreenGui") then
		return nil
	end
	local label = Find.path(screen, LABEL_PATH)
	if label == nil or not (label:IsA("TextLabel") or label:IsA("TextButton")) then
		return nil
	end
	local skip = Find.path(screen, SKIP_BUTTON) or Find.path(screen, NEXT_BUTTON)
	local tasks, template = tasksOf(screen)
	return {
		gui = screen :: ScreenGui,
		label = label :: Instance,
		skip = if skip and skip:IsA("GuiButton") then skip :: GuiButton else nil,
		fallback = false,
		tasks = tasks,
		template = template,
	}
end

-- Vague 60 : panneau Tasks gris du repli V0 (mêmes noms que ceux proposés à Clément), à gauche, au milieu de l'écran
-- (rien d'important en haut, 2.2). Une ligne : Check (carré vert), Goal, Progress, Why.
local function makeFallbackTasks(screen: ScreenGui)
	local list = Instance.new("Frame")
	list.Name = TASKS_PATH
	list.AnchorPoint = Vector2.new(0, 0.5)
	list.Position = UDim2.fromScale(0.01, 0.5)
	list.Size = UDim2.fromScale(0.24, 0.4)
	list.BackgroundTransparency = 1
	list.Parent = screen

	-- Lignes empilées par fillTasks (Position), sans UIListLayout.
	local row = Instance.new("Frame")
	row.Name = TASK_TEMPLATE
	row.Visible = false
	row.Size = UDim2.fromScale(1, FALLBACK_ROW_HEIGHT)
	row.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
	row.BackgroundTransparency = 0.25
	row.BorderSizePixel = 0
	row.Parent = list
	local check = Instance.new("Frame")
	check.Name = TASK_CHECK
	check.Position = UDim2.fromScale(0.02, 0.1)
	check.Size = UDim2.fromScale(0.07, 0.35)
	check.BackgroundColor3 = Color3.fromRGB(80, 200, 90)
	check.BorderSizePixel = 0
	check.Visible = false
	check.Parent = row
	local function text(name: string, y: number, height: number, bold: boolean): TextLabel
		local label = Instance.new("TextLabel")
		label.Name = name
		label.Position = UDim2.fromScale(0.12, y)
		label.Size = UDim2.fromScale(0.86, height)
		label.BackgroundTransparency = 1
		label.Font = if bold then Enum.Font.GothamBold else Enum.Font.Gotham
		label.TextScaled = true
		label.TextColor3 = Color3.new(1, 1, 1)
		label.Text = ""
		label.Parent = row
		return label
	end
	text(TASK_GOAL, 0.05, 0.4, true)
	text(TASK_PROGRESS, 0.47, 0.27, false)
	text(TASK_WHY, 0.74, 0.22, false).TextColor3 = Color3.fromRGB(200, 200, 200)
end

-- Repli V0 (voir l'en-tête) : gris, sans style, aux noms du contrat.
local function makeFallback(gui: Instance): View
	local screen = Instance.new("ScreenGui")
	screen.Name = FALLBACK_NAME
	screen.ResetOnSpawn = false
	screen.DisplayOrder = 5
	screen.Enabled = false

	local bubble = Instance.new("Frame")
	bubble.Name = "Bubble"
	bubble.AnchorPoint = Vector2.new(0.5, 1)
	bubble.Position = UDim2.fromScale(0.5, 0.8)
	bubble.Size = UDim2.fromScale(0.46, 0.085)
	bubble.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
	bubble.BackgroundTransparency = 0.15
	bubble.BorderSizePixel = 0
	bubble.Parent = screen
	local ratio = Instance.new("UIAspectRatioConstraint")
	ratio.AspectRatio = 7
	ratio.Parent = bubble

	local label = Instance.new("TextLabel")
	label.Name = "Label"
	label.AnchorPoint = Vector2.new(0.5, 0.5)
	label.Position = UDim2.fromScale(0.5, 0.5)
	label.Size = UDim2.fromScale(0.92, 0.75)
	label.BackgroundTransparency = 1
	label.Font = Enum.Font.GothamBold
	label.TextScaled = true
	label.TextColor3 = Color3.new(1, 1, 1)
	label.Text = ""
	label.Parent = bubble

	local skip = Instance.new("TextButton")
	skip.Name = NEXT_BUTTON
	skip.AnchorPoint = Vector2.new(0, 0.5)
	skip.Position = UDim2.new(1, 8, 0.5, 0)
	skip.Size = UDim2.fromScale(0.2, 0.9)
	skip.BackgroundColor3 = Color3.fromRGB(90, 90, 90)
	skip.BorderSizePixel = 0
	skip.Font = Enum.Font.GothamBold
	skip.TextScaled = true
	skip.TextColor3 = Color3.new(1, 1, 1)
	skip.Text = SKIP_TEXT
	skip.Visible = false
	skip.Parent = bubble
	local minimum = Instance.new("UISizeConstraint")
	minimum.MinSize = Vector2.new(88, 44) -- 2.2 : boutons d'au moins 44 px de haut sur téléphone
	minimum.Parent = skip

	makeFallbackTasks(screen)
	local tasks, template = tasksOf(screen)

	screen.Parent = gui
	return { gui = screen, label = label, skip = skip, fallback = true, tasks = tasks, template = template }
end

-- L'écran à remplir : celui de Clément (le repli est alors détruit), sinon le repli, créé seulement
-- quand il y a quelque chose à montrer.
local function resolveView(needed: boolean): View?
	local gui = playerGui()
	if gui == nil then
		return nil
	end
	local view = clementView(gui)
	if view then
		if fallback then
			fallback.gui:Destroy()
			fallback = nil
		end
		return view
	end
	if fallback and fallback.gui.Parent == nil then
		fallback = nil
	end
	if fallback == nil and needed then
		fallback = makeFallback(gui)
	end
	return fallback
end

local function onSkip()
	if state.step < Tutorial.SkipFromStep or state.skipping or skipRemote == nil then
		return
	end
	state.skipping = true
	state.skippedAt = os.clock()
	skipRemote:Fire()
end

local function bindSkip(button: GuiButton?)
	if button == boundButton then
		return
	end
	if skipConnection then
		skipConnection:Disconnect()
		skipConnection = nil
	end
	boundButton = button
	if button then
		skipConnection = clicked(button):Connect(onSkip)
	end
end

------------------------------------------------------------------------------
-- Flèche
------------------------------------------------------------------------------

-- Pièces d'un repère copié : jamais de collision ni de requête (réglage du clone, pas du modèle).
local function makeInert(root: Instance)
	local parts: { Instance } = root:GetDescendants()
	table.insert(parts, root)
	for _, inst in parts do
		if inst:IsA("BasePart") then
			local part = inst :: BasePart
			part.Anchored = true
			part.CanCollide = false
			part.CanQuery = false
			part.CanTouch = false
		end
	end
end

local function makeArrow(): Arrow?
	local camera = Workspace.CurrentCamera
	if camera == nil then
		return nil
	end
	local folder = Instance.new("Folder")
	folder.Name = "TutorialArrow"

	local anchor = Instance.new("Part")
	anchor.Name = "Anchor"
	anchor.Anchored = true
	anchor.CanCollide = false
	anchor.CanQuery = false
	anchor.CanTouch = false
	anchor.CastShadow = false
	anchor.Transparency = 1
	anchor.Size = Vector3.new(0.2, 0.2, 0.2)
	anchor.CFrame = CFrame.new(0, 0, 0)
	anchor.Parent = folder
	local from = Instance.new("Attachment")
	from.Name = "From"
	from.Parent = anchor
	local to = Instance.new("Attachment")
	to.Name = "To"
	to.Parent = anchor

	local beam: Beam
	-- Tuto v4 : les chevrons au sol de Clément (FX_Tutorial_Chevrons, Model dans Assets/FX) à la place du Beam, s'ils sont livrés.
	-- L-883 : V4.ChevronGroups copies (posées et allumées par updateArrow).
	local chevronsAsset = if v4On() then asset("FX_Tutorial_Chevrons") else nil
	local chevrons: { ChevronGroup }? = nil
	if chevronsAsset and chevronsAsset:IsA("Model") then
		local groups: { ChevronGroup } = {}
		for _ = 1, V4.ChevronGroups do
			local copy = chevronsAsset:Clone() :: Model
			makeInert(copy)
			local ranks = {}
			for rank = 1, 3 do
				local chevron = copy:FindFirstChild(`Chevron_{4 - rank}`)
				local parts: { BasePart } = {}
				local base: { number } = {}
				if chevron then
					local list: { Instance } = chevron:GetDescendants()
					table.insert(list, chevron)
					for _, inst in list do
						if inst:IsA("BasePart") then
							table.insert(parts, inst :: BasePart)
							table.insert(base, (inst :: BasePart).Transparency)
						end
					end
				end
				table.insert(ranks, { parts = parts, base = base })
			end
			table.insert(groups, { model = copy, ranks = ranks, lit = { true, true, true } })
		end
		chevrons = groups
	end
	local template = asset(Tutorial.ArrowAsset)
	if template and template:IsA("Beam") then
		beam = template:Clone() :: Beam
	else
		beam = Instance.new("Beam")
		beam.Color = ColorSequence.new(ARROW_COLOR)
		beam.LightEmission = 0.6
		beam.Transparency = NumberSequence.new(0.15, 0.4)
		beam.Width0 = 1.2
		beam.Width1 = 0.3
		beam.FaceCamera = true
		beam.Segments = 10
	end
	beam.Name = "Beam"
	beam.Attachment0 = from
	beam.Attachment1 = to
	beam.Enabled = false
	beam.Parent = anchor

	local marker: PVInstance
	local markerV0 = false
	local markerTemplate = asset(Tutorial.MarkerAsset)
	if markerTemplate and (markerTemplate:IsA("Model") or markerTemplate:IsA("BasePart")) then
		marker = markerTemplate:Clone() :: PVInstance
		makeInert(marker)
	else
		local ball = Instance.new("Part")
		ball.Shape = Enum.PartType.Ball
		ball.Size = Vector3.new(1.2, 1.2, 1.2)
		ball.Material = Enum.Material.Neon
		ball.Color = ARROW_COLOR
		ball.CastShadow = false
		makeInert(ball)
		marker = ball
		markerV0 = true
	end
	marker.Name = "Marker"

	folder.Parent = camera
	return { folder = folder, from = from, to = to, beam = beam, marker = marker, markerV0 = markerV0, chevrons = chevrons }
end

local function hideArrow()
	if arrow then
		arrow.beam.Enabled = false
		arrow.marker.Parent = nil
		local chevrons = arrow.chevrons
		if chevrons then
			for _, group in chevrons do
				group.model.Parent = nil
			end
		end
	end
	arrowShown = false
	chevronsShown = 0
end

-- L-883 : mouvements réduits (réglage de Roblox, lu sans erreur s'il manque).
local function reducedMotion(): boolean
	local ok, value = pcall(function(): any
		return (game:GetService("GuiService") :: any).ReducedMotionEnabled
	end)
	return ok and value == true
end

-- L-883 (4) : allume les chevrons d'une copie (un de plus toutes les V4.ChevronStep s, du plus proche au plus loin) ; seules les
-- pièces dont l'état change sont touchées. Éteint : transparence V4.ChevronDim au moins.
local function lightChevrons(group: ChevronGroup, clock: number, still: boolean)
	for rank, entry in group.ranks do
		local lit = still or TutorialV4.ChevronLit(clock, rank)
		if group.lit[rank] ~= lit then
			group.lit[rank] = lit
			for index, part in entry.parts do
				local base = entry.base[index]
				part.Transparency = if lit then base else math.max(base, V4.ChevronDim)
			end
		end
	end
end

-- L-883 (3) et (4) : le bout de la droite des chevrons : le bord de l'objet visé (plaque : sa boîte, point le plus proche des
-- pieds), sinon la cible (seuil de la porte, vitrine).
local function chevronsEnd(feet: Vector3, target: Vector3): Vector3
	local object = worldObject
	local cf: CFrame?, size: Vector3? = nil, nil
	if object ~= nil and (object :: Instance).Parent ~= nil then
		cf, size = boxOf(object :: Instance)
	end
	if cf == nil or size == nil then
		return target
	end
	local p = (cf :: CFrame):PointToObjectSpace(feet)
	local half = (size :: Vector3) / 2
	return ((cf :: CFrame):PointToWorldSpace(Vector3.new(math.clamp(p.X, -half.X, half.X), p.Y, math.clamp(p.Z, -half.Z, half.Z))))
end

local function updateArrow()
	-- Tuto v4, tranche 2 : sous la lampe, le serveur n'envoie pas de cible ; le point hors lumière du client, s'il en a un.
	local target = if state.hint == "GuardLight" and targetOverride ~= nil and v4On() then targetOverride else state.target
	local root, humanoid = rootOf()
	if tutorialOver() then
		if arrow then
			arrow.folder:Destroy()
			arrow = nil
		end
		arrowShown = false
		chevronsShown = 0
		return
	end
	if state.step <= 0 or state.skipping or target == nil or root == nil or covered() or v4Plain() then
		hideArrow() -- L-893 : tuto v4 sans marques, la seule flèche est celle du bord (TutorialV4Controller)
		return
	end
	if (root.Position - target).Magnitude <= ARRIVE_RADIUS then
		hideArrow()
		return
	end
	if arrow == nil or arrow.folder.Parent == nil then
		if arrow then
			arrow.folder:Destroy()
		end
		arrow = makeArrow()
	end
	local current = arrow
	if current == nil then
		return
	end
	local hip = if humanoid then humanoid.HipHeight else 2
	current.from.Position = root.Position - Vector3.new(0, hip + root.Size.Y / 2 - 0.2, 0)
	current.to.Position = target
	local chevrons = current.chevrons
	if chevrons then
		-- Tuto v4, L-883 (3) et (4) : les copies de Clément au sol sur la droite joueur → bord de la cible (seuil de la porte,
		-- bord de la plaque), chacune entière avant le bord, la pointe (-Z) tournée vers ce bout (CFrame.lookAt) ; seules
		-- celles qui sont à l'écran ; un chevron de plus allumé toutes les V4.ChevronStep s. Le Beam reste éteint.
		local feet = current.from.Position
		local finish = chevronsEnd(feet, target)
		local flat = Vector3.new(finish.X - feet.X, 0, finish.Z - feet.Z)
		local spots = if flat.Magnitude > 0.1 then TutorialV4.ChevronSpots(flat.Magnitude) else {}
		local camera = Workspace.CurrentCamera
		local clock = os.clock()
		local still = reducedMotion()
		local count = 0
		for index, group in chevrons do
			local distance = spots[index]
			local onScreen = false
			if distance ~= nil and camera ~= nil then
				local at = feet + flat.Unit * distance
				local view, visible = camera:WorldToViewportPoint(at)
				onScreen = visible and view.Z > 0
				if onScreen then
					group.model:PivotTo(CFrame.lookAt(at, Vector3.new(finish.X, at.Y, finish.Z)))
				end
			end
			if onScreen then
				count += 1
				lightChevrons(group, clock, still)
				if group.model.Parent == nil then
					group.model.Parent = current.folder
				end
			elseif group.model.Parent ~= nil then
				group.model.Parent = nil
			end
		end
		chevronsShown = count
		current.beam.Enabled = false
	else
		current.beam.Enabled = true
		chevronsShown = 0
	end
	if current.marker.Parent == nil then
		current.marker.Parent = current.folder
	end
	-- Vague 73 (L-242 point 5) : le repère de Clément (FX_Tutorial_Marker, grand V à 3,2 studs) rebondit aussi.
	local bob = MARKER_BOB * math.sin(os.clock() * 2 * math.pi / MARKER_PERIOD)
	local height = if current.markerV0 then MARKER_HEIGHT + bob elseif Tutorial.MarkerBobClement then bob else 0
	current.marker:PivotTo(CFrame.new(target + Vector3.new(0, height, 0)))
	arrowShown = true
end

------------------------------------------------------------------------------
-- Bouton mis en avant (vague 73, a256, L-242 point 5 : UI_TutorialFocus de Clément, Config/Tutorial.Focus)
------------------------------------------------------------------------------

-- Visible jusqu'à son écran, et allumé.
local function shownOnScreen(object: GuiObject): boolean
	local current: Instance? = object
	while current ~= nil do
		if current:IsA("GuiObject") and not (current :: GuiObject).Visible then
			return false
		end
		if current:IsA("LayerCollector") then
			return (current :: LayerCollector).Enabled
		end
		current = current.Parent
	end
	return false
end

-- Le bouton à mettre en avant à cette étape : celui de la carte visée, dans la boutique ouverte, ou nil.
local function focusTarget(): GuiObject?
	if not FOCUS.Enabled or state.step <= 0 or state.skipping then
		return nil
	end
	-- Tuto v4 : l'élément d'écran choisi par TutorialV4Controller (case de la barre, sac), s'il est montré.
	local override = guiOverride
	if v4On() and override ~= nil and override.Parent ~= nil and shownOnScreen(override) then
		return override
	end
	-- Tuto v3 (Cantin 05/12) : à l'étape 7, la carte de la ventouse (V3.FocusTargets) au lieu de celle de la clé à molette.
	local spec = (if Tutorial.V3On() then Tutorial.V3.FocusTargets[state.step] else nil) or FOCUS.Targets[state.step]
	local gui = playerGui()
	if spec == nil or gui == nil then
		return nil
	end
	local screen = gui:FindFirstChild(spec.Screen)
	if screen == nil or not screen:IsA("ScreenGui") or not (screen :: ScreenGui).Enabled then
		return nil
	end
	local suffix: string = spec.CardSuffix
	for _, card in screen:GetDescendants() do
		if card:IsA("GuiObject") and card.Name ~= TASK_TEMPLATE and string.sub(card.Name, -#suffix) == suffix then
			local button = Find.path(card, spec.Button)
			if button and button:IsA("GuiObject") and shownOnScreen(button :: GuiObject) then
				return button :: GuiObject
			end
		end
	end
	return nil
end

local function focusView(): (ScreenGui?, GuiObject?, GuiObject?)
	local gui = playerGui()
	local screen = if gui then gui:FindFirstChild(FOCUS.Screen) else nil
	if screen == nil or not screen:IsA("ScreenGui") then
		return nil, nil, nil
	end
	local focus = Find.path(screen, FOCUS_FRAME)
	if focus == nil or not focus:IsA("GuiObject") then
		return nil, nil, nil
	end
	local pointer = Find.path(focus, FOCUS_POINTER)
	return screen :: ScreenGui, focus :: GuiObject, if pointer and pointer:IsA("GuiObject") then pointer :: GuiObject else nil
end

-- Décalage du haut de l'écran (barre de Roblox) : un bouton d'un écran qui ne l'ignore pas est plus bas d'autant
-- dans UI_TutorialFocus, qui l'ignore.
local function insetOf(button: GuiObject): Vector2
	local current: Instance? = button
	while current ~= nil and not current:IsA("ScreenGui") do
		current = current.Parent
	end
	if current == nil or (current :: ScreenGui).IgnoreGuiInset then
		return Vector2.zero
	end
	local ok, topLeft = pcall(function(): any
		return (game:GetService("GuiService") :: any):GetGuiInset()
	end)
	return if ok and typeof(topLeft) == "Vector2" then topLeft else Vector2.zero
end

local function hideFocus()
	if focusShown then
		local screen, _, pointer = focusView()
		if screen and screen.Enabled then
			screen.Enabled = false
		end
		if pointer and pointer.Visible then
			pointer.Visible = false
		end
	end
	focusShown = false
	worldShown = false
end

------------------------------------------------------------------------------
-- Cibles du monde (L-603, Features.TutorialV2, Config/Tutorial.V2)
------------------------------------------------------------------------------

-- Les 8 coins d'une boîte (signes, × demi-taille).
local CORNERS: { Vector3 } = {}
for _, x in { -1, 1 } do
	for _, y in { -1, 1 } do
		for _, z in { -1, 1 } do
			table.insert(CORNERS, Vector3.new(x, y, z))
		end
	end
end

-- Boîte englobante d'un objet (Model ou BasePart), sinon nil.
function boxOf(object: Instance): (CFrame?, Vector3?)
	if object:IsA("Model") then
		local ok, cf, size = pcall(function(): (CFrame, Vector3)
			return (object :: Model):GetBoundingBox()
		end)
		if ok and typeof(cf) == "CFrame" and typeof(size) == "Vector3" then
			return cf, size
		end
		return nil, nil
	elseif object:IsA("BasePart") then
		return (object :: BasePart).CFrame, (object :: BasePart).Size
	end
	return nil, nil
end

-- Distance du point à la boîte (0 dedans), math.huge sans boîte.
local function distanceToBox(object: Instance, point: Vector3): number
	local cf, size = boxOf(object)
	if cf == nil or size == nil then
		return math.huge
	end
	local localPoint = cf:PointToObjectSpace(point)
	local half = size / 2
	local clamped = Vector3.new(
		math.clamp(localPoint.X, -half.X, half.X),
		math.clamp(localPoint.Y, -half.Y, half.Y),
		math.clamp(localPoint.Z, -half.Z, half.Z)
	)
	return (localPoint - clamped).Magnitude
end

-- L'objet à encadrer près du point visé, selon la règle de V2.World (nil : boîte autour du point).
local function findWorldObject(spec: WorldSpec, point: Vector3): Instance?
	local best: Instance? = nil
	local bestDistance = V2.MatchRadius
	local function consider(object: Instance)
		local distance = distanceToBox(object, point)
		if distance <= bestDistance then
			best, bestDistance = object, distance
		end
	end
	if spec.Tag then
		for _, object in CollectionService:GetTagged(spec.Tag) do
			if object:IsDescendantOf(Workspace) then
				consider(object)
			end
		end
	elseif spec.Prefix or spec.Name then
		local prefix: string = spec.Prefix or ""
		local exact: string? = spec.Name
		local ok, parts = pcall(function(): { BasePart }
			return Workspace:GetPartBoundsInRadius(point, V2.MatchRadius)
		end)
		if ok and type(parts) == "table" then
			for _, part in parts do
				if (exact == nil and string.sub(part.Name, 1, #prefix) == prefix) or part.Name == exact then
					consider(part)
				end
			end
		end
	end
	return best
end

-- La règle de V2.World pour l'étape et l'indice en cours (nil : pas de cadre).
local function worldSpecNow(): WorldSpec?
	local hint = state.hint
	-- L-893 : tuto v4 sans marques, les cibles du monde en plus (vitrine des étapes 1 et 2, comptoir de l'étape 7).
	if v4Plain() then
		local own: WorldSpec? = (if hint ~= nil then V4.World[hint] else V4.World[`Step{state.step}`]) :: any
		if own ~= nil then
			return own
		end
	end
	if hint ~= nil then
		return V2.World[hint] :: any
	end
	return V2.World[`Step{state.step}`] :: any
end

-- Retrouve la cible du monde quand l'étape, l'indice ou le point change (ou que l'objet a disparu).
local function updateWorldTarget()
	local target = state.target
	local spec = if target ~= nil and state.step > 0 and not state.skipping then worldSpecNow() else nil
	if spec == nil or target == nil then
		worldKey, worldObject, worldPoint, worldSpec = nil, nil, nil, nil
		return
	end
	local key = `{state.step}|{state.hint or ""}|{math.round(target.X)},{math.round(target.Y)},{math.round(target.Z)}`
	local lost = worldObject ~= nil and not (worldObject :: Instance):IsDescendantOf(Workspace)
	if key == worldKey and not lost then
		return
	end
	if key ~= worldKey then
		worldSince = os.clock() -- nouvelle cible : la respiration repart de 1
	end
	worldKey, worldPoint, worldSpec = key, target, spec
	worldObject = if spec.Point then nil else findWorldObject(spec, target)
	if worldObject == nil and spec.Tag ~= nil then
		-- Objet taggé introuvable (pas encore chargé, ou la cible est autre chose : la vitrine à l'étape 3) : pas de cadre.
		worldKey, worldPoint, worldSpec = nil, nil, nil
	end
end

-- Rectangle à l'écran (coin haut gauche, taille, en px de l'écran de Focus) de la cible du monde, sinon nil.
local function worldRect(ignoreInset: boolean): (Vector2?, Vector2?)
	local camera = Workspace.CurrentCamera
	local point = worldPoint
	if camera == nil or point == nil then
		return nil, nil
	end
	local cf: CFrame?, size: Vector3? = nil, nil
	if worldObject ~= nil then
		cf, size = boxOf(worldObject :: Instance)
	end
	if cf == nil or size == nil then
		local box: Vector3 = V2.PointSize
		cf, size = CFrame.new(point + Vector3.new(0, box.Y / 2, 0)), box
	end
	local frame = cf :: CFrame
	local half = (size :: Vector3) / 2
	local low, high = Vector2.new(math.huge, math.huge), Vector2.new(-math.huge, -math.huge)
	for _, sign in CORNERS do
		local corner = frame:PointToWorldSpace(sign * half)
		local ok, screen = pcall(function(): Vector3
			return if ignoreInset then camera:WorldToViewportPoint(corner) else camera:WorldToScreenPoint(corner)
		end)
		if not ok or typeof(screen) ~= "Vector3" or screen.Z <= 0 then
			return nil, nil -- derrière la caméra : pas de cadre
		end
		local x, y = (screen :: Vector3).X, (screen :: Vector3).Y
		low = Vector2.new(math.min(low.X, x), math.min(low.Y, y))
		high = Vector2.new(math.max(high.X, x), math.max(high.Y, y))
	end
	local minX, minY, maxX, maxY = low.X, low.Y, high.X, high.Y
	local viewport = camera.ViewportSize
	if maxX < 0 or maxY < 0 or minX > viewport.X or minY > viewport.Y then
		return nil, nil -- hors de l'écran
	end
	local width, height = maxX - minX, maxY - minY
	if width > viewport.X * V2.MaxScreenShare and height > viewport.Y * V2.MaxScreenShare then
		return nil, nil -- trop près : la cible remplit l'écran
	end
	local margin = V2.WorldMargin
	local t = os.clock() - worldSince
	-- L-893 : rectangle sobre, qui ne respire pas, avec le tuto v4 sans marques.
	local breath = if v4Plain() then 1 else 1 + V2.Breath * (1 - math.cos(2 * math.pi * t / V2.BreathPeriod)) / 2
	local rectSize = Vector2.new(width + margin * 2, height + margin * 2) * breath
	local center = Vector2.new((minX + maxX) / 2, (minY + maxY) / 2)
	return center - rectSize / 2, rectSize
end

-- La cible du monde est-elle à montrer (interrupteur, rien qui couvre, pas trop près) ?
local function worldWanted(): boolean
	if worldKey == nil or worldPoint == nil or covered() or not worldFocusOn() then
		return false -- tuto v4 avec marques : coins dorés de TutorialV4Controller, ni cadre ni voile
	end
	local spec = worldSpec
	if spec ~= nil and not spec.KeepNear then
		local root = rootOf()
		if root and (root.Position - (worldPoint :: Vector3)).Magnitude <= V2.HideNear then
			return false
		end
	end
	return true
end

-- Pose Focus sur un rectangle (px de l'écran, coin haut gauche), voile selon l'interrupteur, et allume l'écran.
local function showFocusAt(screen: ScreenGui, focus: GuiObject, topLeft: Vector2, size: Vector2)
	local parent = focus.Parent
	if parent and parent:IsA("GuiObject") then
		topLeft -= (parent :: GuiObject).AbsolutePosition
	end
	local anchored = topLeft + focus.AnchorPoint * size
	focus.Position = UDim2.fromOffset(anchored.X, anchored.Y)
	focus.Size = UDim2.fromOffset(size.X, size.Y)
	-- Vague 75 (a260, L-262 point 2 : « on ne grise pas les autres boutons ») : le UIStroke Veil de Clément suit FOCUS.Veil ;
	-- L-603 (TutorialV2) : il suit V2.Veil.
	local wantedVeil = if v2On() then V2.Veil else FOCUS.Veil
	if v4Plain() then
		-- L-893 (Clément, décision de Cantin du 14/12 : « mets le voile sombre de Clément ») : à chaque étape, le voile sur tout
		-- l'écran, la cible éclairée dans le rectangle de Focus (bouton, case de la barre ou cible du monde).
		wantedVeil = V2.Veil
	elseif v4On() then
		-- Tuto v4 (section 12) : le voile seulement pour un menu fixe (carte d'une boutique ouverte), jamais sur la barre.
		wantedVeil = V2.Veil and focusButton ~= nil and focusButton ~= guiOverride
	end
	local veil = focus:FindFirstChild(FOCUS_VEIL)
	if veil and veil:IsA("UIStroke") and (veil :: UIStroke).Enabled ~= wantedVeil then
		(veil :: UIStroke).Enabled = wantedVeil
	end
	if not screen.Enabled then
		screen.Enabled = true
	end
	focusShown = true
end

-- L-603 : Focus sur la cible du monde, à chaque image ; sinon tout est caché.
local function placeWorldFocus()
	if not worldWanted() then
		hideFocus()
		return
	end
	local screen, focus, pointer = focusView()
	if screen == nil or focus == nil then
		focusShown, worldShown = false, false
		return
	end
	local topLeft, size = worldRect(screen.IgnoreGuiInset)
	if topLeft == nil or size == nil then
		hideFocus()
		return
	end
	showFocusAt(screen, focus, topLeft, size)
	worldShown = true
	if pointer and pointer.Visible then
		pointer.Visible = false -- la flèche au sol montre déjà le chemin
	end
end

-- À chaque image tant qu'un bouton est visé : Focus suit le bouton (fenêtre qui grandit, défilement).
local function placeFocus()
	local button = focusButton
	if button == nil or button.Parent == nil or not shownOnScreen(button) then
		if focusButton == nil and worldKey ~= nil then
			placeWorldFocus() -- L-603 : pas de bouton, une cible du monde
			return
		end
		hideFocus()
		return
	end
	local screen, focus, pointer = focusView()
	if screen == nil or focus == nil then
		focusShown = false
		return
	end
	local margin = FOCUS.Margin
	local size = button.AbsoluteSize + Vector2.new(margin * 2, margin * 2)
	local topLeft = button.AbsolutePosition + insetOf(button) - Vector2.new(margin, margin)
	showFocusAt(screen, focus, topLeft, size)
	worldShown = false
	if pointer then
		local wanted = os.clock() - focusSince >= FOCUS.HesitateTime and not v4Plain() -- L-893 : pas de deuxième flèche
		if pointer.Visible ~= wanted then
			pointer.Visible = wanted
		end
	end
end

-- L-454, L-746 (Features.TutorialArrowModel, TutorialArrowModelDev dans le jeu DEV) : contour jaune FX_Tutorial_Highlight
-- de Clément sur l'objet de l'étape (celui que TutorialV2 a trouvé, donc seulement avec v2On). Un seul à la fois, retiré à
-- l'arrivée, sous un écran qui couvre, à la fin du tuto ou interrupteur éteint. Modèle absent : rien, jamais d'erreur.
local targetHighlight: Highlight? = nil
local function arrowModelOn(): boolean
	return Features.TutorialArrowModel == true or (Features.TutorialArrowModelDev == true and isDev)
end

local function updateTargetHighlight()
	local object = worldObject
	local point = worldPoint
	local wanted = object ~= nil and point ~= nil and arrowModelOn() and v2On() and not v4On() and not covered() and not tutorialOver()
	if wanted then
		local root = rootOf()
		if root ~= nil and (root.Position - (point :: Vector3)).Magnitude <= ARRIVE_RADIUS then
			wanted = false
		end
	end
	if not wanted or object == nil or not object:IsA("PVInstance") then
		if targetHighlight ~= nil then
			targetHighlight:Destroy()
			targetHighlight = nil
		end
		return
	end
	local current = targetHighlight
	if current ~= nil and current.Parent == nil then
		current:Destroy()
		current = nil
		targetHighlight = nil
	end
	if current == nil then
		local template = asset("FX_Tutorial_Highlight")
		local camera = Workspace.CurrentCamera
		if template == nil or not template:IsA("Highlight") or camera == nil then
			return
		end
		local clone = template:Clone() :: Highlight
		clone.Name = "TutorialHighlight"
		clone.Enabled = true
		clone.Parent = camera
		targetHighlight = clone
		current = clone
	end
	if (current :: Highlight).Adornee ~= object then
		(current :: Highlight).Adornee = object :: PVInstance
	end
end

local function updateFocus()
	local button = focusTarget()
	if button ~= focusButton then
		focusButton = button
		focusSince = os.clock() -- nouveau bouton : le joueur hésite à partir de maintenant
		local _, _, pointer = focusView()
		if pointer and pointer.Visible then
			pointer.Visible = false
		end
	end
	if worldFocusOn() or v2On() then
		updateWorldTarget()
	elseif worldKey ~= nil then
		worldKey, worldObject, worldPoint, worldSpec = nil, nil, nil, nil
	end
	updateTargetHighlight()
	placeFocus()
end

------------------------------------------------------------------------------
-- Affichage
------------------------------------------------------------------------------

-- Vague 60 : lignes de la liste des tâches (Shared/TutorialTasks) ; vide sans tuto ou pendant un Passer.
local function taskRows(): { TutorialTasks.Row }
	if state.step <= 0 or state.skipping or not Tutorial.TaskList then
		return {}
	end
	local rows = TutorialTasks.Rows(state.step, state.have, state.need)
	if state.hint == OUTRO_HINT then
		for _, row in rows do
			if row.Current then
				row.Done = true
				row.Line = nil
			end
		end
	end
	return rows
end

local function setText(inst: Instance?, text: string)
	if inst and (inst:IsA("TextLabel") or inst:IsA("TextButton") or inst:IsA("TextBox")) then
		local label = inst :: any
		if label.Text ~= text then
			label.Text = text
		end
	end
end

local function setVisible(inst: Instance?, visible: boolean)
	if inst and inst:IsA("GuiObject") and (inst :: GuiObject).Visible ~= visible then
		(inst :: GuiObject).Visible = visible
	end
end

-- Vague 60 : une copie du Template par ligne, refaites seulement quand une ligne change.
local function fillTasks(view: View, rows: { TutorialTasks.Row })
	local list, template = view.tasks, view.template
	if list == nil or template == nil then
		return
	end
	local parts: { string } = {}
	for _, row in rows do
		table.insert(parts, `{row.Index}|{row.Done}|{row.Current}|{row.Line or ""}`)
	end
	local signature = table.concat(parts, "\n")
	if list == tasksList and signature == tasksSignature then
		return
	end
	tasksList, tasksSignature = list, signature
	for _, child in list:GetChildren() do
		if child:GetAttribute(TASK_ROW_ATTRIBUTE) then
			child:Destroy()
		end
	end
	for order, row in rows do
		local copy = template:Clone()
		copy.Name = `Task_{row.Index}`
		copy:SetAttribute(TASK_ROW_ATTRIBUTE, true)
		if view.fallback then
			copy.Position = UDim2.fromScale(0, (order - 1) * (FALLBACK_ROW_HEIGHT + FALLBACK_ROW_GAP))
		else
			copy.LayoutOrder = row.Index -- l'UIListLayout de Clément range les lignes
		end
		setText(copy:FindFirstChild(TASK_GOAL, true), row.Goal)
		setVisible(copy:FindFirstChild(TASK_CHECK, true), row.Done)
		local progress = copy:FindFirstChild(TASK_PROGRESS, true)
		setText(progress, row.Line or "")
		setVisible(progress, row.Current and row.Line ~= nil)
		local why = copy:FindFirstChild(TASK_WHY, true)
		setText(why, row.Why)
		setVisible(why, row.Current)
		copy.Visible = true
		copy.Parent = list
	end
end

-- L-603 : la liste Tasks cachée par l'objectif en une ligne, ou remontrée (interrupteur éteint).
local function hideTasks(view: View)
	local list = view.tasks
	if list and list:IsA("GuiObject") and (list :: GuiObject).Visible then
		(list :: GuiObject).Visible = false
		hiddenTasks = list :: GuiObject
	end
end

local function restoreTasks()
	local list = hiddenTasks
	if list then
		hiddenTasks = nil
		if list.Parent ~= nil then
			list.Visible = true
		end
	end
end

-- L-603 : « Done! » en vert sur ce label (on = true), sinon sa couleur d'avant revient.
local function paintDone(label: Instance?, on: boolean)
	if doneLabel ~= nil and (not on or doneLabel ~= label) then
		local previous = doneLabel :: any
		if doneColor and previous.Parent ~= nil then
			previous.TextColor3 = doneColor
		end
		doneLabel, doneColor = nil, nil
	end
	if on and label and (label:IsA("TextLabel") or label:IsA("TextButton")) then
		local text = label :: any
		if doneLabel == nil then
			doneLabel, doneColor = label, text.TextColor3
		end
		if text.TextColor3 ~= V2.DoneColor then
			text.TextColor3 = V2.DoneColor
		end
	end
end

local function render()
	if state.skipping and os.clock() - state.skippedAt >= Tutorial.SkipReplyTimeout then
		state.skipping = false -- vague 60 : pas de réponse du serveur, la bulle revient
	end
	if v4On() then
		-- Tuto v4 : la consigne est à TutorialV4Controller ; la bulle reste cachée, la flèche et Focus continuent.
		local view = resolveView(false)
		if view and view.gui.Enabled then
			view.gui.Enabled = false
		end
		if view then
			paintDone(view.label, false)
			bindSkip(nil)
		end
		shownRows = {}
		shownText = nil
		shown = false
		updateArrow()
		updateFocus()
		-- Tranche 2 (mesure ShopOpened) : une fois par ouverture de la boutique d'armes, à l'étape 7.
		local gui = playerGui()
		local shop = if gui then gui:FindFirstChild("UI_WeaponShop") else nil
		local open = state.step == STEP_TOOL and shop ~= nil and shop:IsA("ScreenGui") and (shop :: ScreenGui).Enabled
		if open and not shopWasOpen and shopOpenedRemote ~= nil then
			pcall(function()
				shopOpenedRemote:Fire()
			end)
		end
		shopWasOpen = open
		return
	end
	shopWasOpen = false
	local v2 = v2On()
	local oneLine = v2 and V2.OneLine
	local rows: { TutorialTasks.Row } = {}
	local text: string? = nil
	if oneLine then
		text = oneLineText() -- L-603 : objectif en une ligne, sans liste
	else
		local bubble = currentText()
		rows = taskRows()
		-- Vague 60 : sans panneau Tasks, la tâche et sa progression s'écrivent sous la bulle (Bubble.Label) ; avec lui,
		-- la bulle garde son texte, ou, sans bulle à cette étape (étape 10), ce qu'il faut faire.
		local gui = playerGui()
		local clement = if gui then clementView(gui) else nil
		local hasPanel = clement == nil or clement.tasks ~= nil -- le repli V0 a toujours son panneau
		text = bubble
		if #rows > 0 and state.hint ~= OUTRO_HINT then
			if hasPanel then
				if text == nil then
					for _, row in rows do
						if row.Current then
							text = row.Line
						end
					end
				end
			else
				local compact = TutorialTasks.Compact(state.step, state.have, state.need)
				if compact then
					text = if text then `{text}\n{compact}` else compact
				end
			end
		end
	end
	shownRows = rows
	-- L-603 : « Done! » DoneTime s après une étape passée.
	local done = v2 and state.step > 0 and not state.skipping and os.clock() < doneUntil
	if done then
		text = V2.DoneText
	end
	local visible = text ~= nil and not covered()
	local view = resolveView(text ~= nil)
	if view then
		if oneLine then
			hideTasks(view)
		else
			restoreTasks()
			fillTasks(view, rows)
		end
		paintDone(view.label, done)
		local label = view.label :: any
		if text and label.Text ~= text then
			label.Text = text
		end
		if view.gui.Enabled ~= visible then
			view.gui.Enabled = visible
		end
		local skip = view.skip
		if skip then
			-- Cantin 14/12 (Features.TutorialNoSkip) : plus de bouton Skip, le tuto se joue jusqu'au bout.
			local noSkip = Features.TutorialNoSkip == true or (Features.TutorialNoSkipDev == true and isDev)
			local skipVisible = visible and state.step >= Tutorial.SkipFromStep and not noSkip
			if skip.Visible ~= skipVisible then
				skip.Visible = skipVisible
			end
		end
		bindSkip(skip)
	end
	shownText = if visible then text else nil
	shown = visible
	updateArrow()
	updateFocus()
end

-- L-603 : rang d'une étape dans l'ordre du jeu (l'étape 14 se joue entre 12 et 13).
local function rank(step: number): number
	return if step == STEP_BOT_ESCAPE then 12.5 else step
end

-- Cantin 08/12 (passe son, Features.SoundPass ; Controllers/UI/SoundPass, Config/Music.SoundPass.SuccessSound) : étapes
-- déjà saluées par UI_Success (une fois par étape, même si le serveur la renvoie).
local cheered: { [number]: boolean } = {}

local function uiModule(name: string): any
	local ui = script.Parent:FindFirstChild("UI")
	local module = if ui then ui:FindFirstChild(name) else nil
	if module == nil or not module:IsA("ModuleScript") then
		return nil
	end
	local ok, result = pcall(require, module :: any)
	return if ok and type(result) == "table" then result else nil
end

-- Étape `passedStep` validée (passée, pas un Passer) : UI_Success, une fois par étape. Passe son éteinte : rien.
local function cheerStep(passedStep: number)
	if cheered[passedStep] then
		return
	end
	-- Tuto v4 : UI_Tuto_Check de Clément s'il est livré (un seul son), sinon UI_Success comme avant.
	if v4On() then
		local motion = uiModule("Motion")
		if motion and type(motion.TryPlaySound) == "function" then
			local ok, played = pcall(motion.TryPlaySound, "UI_Tuto_Check")
			if ok and played == true then
				cheered[passedStep] = true
				return
			end
		end
	end
	local pass = uiModule("SoundPass")
	local settings = if pass then pass.Settings() else nil
	if settings == nil or not pass.On() then
		return
	end
	cheered[passedStep] = true
	local motion = uiModule("Motion")
	if motion and type(motion.PlaySound) == "function" then
		pcall(motion.PlaySound, settings.SuccessSound)
	end
end

local function onStep(step: number, hint: string?, target: Vector3?, have: number?, need: number?)
	-- Cantin 08/12 (passe son) : même règle que « Done! » (étape passée ou fin du tuto, pas un Passer), sans TutorialV2.
	if not state.skipping and state.step > 0 and step > 0 then
		if rank(step) > rank(state.step) or (hint == OUTRO_HINT and state.hint ~= OUTRO_HINT) then
			cheerStep(state.step)
		end
	end
	-- L-603 : étape passée (pas un Passer, pas une reprise) ou fin du tuto : « Done! ».
	if v2On() and not v4On() and not state.skipping and state.step > 0 and step > 0 then
		local passed = rank(step) > rank(state.step)
		local finished = hint == OUTRO_HINT and state.hint ~= OUTRO_HINT
		if passed or finished then
			doneUntil = os.clock() + V2.DoneTime
		end
	end
	state.step = step
	state.hint = hint
	state.target = target
	state.have = have
	state.need = need
	state.skipping = false
	render()
end

------------------------------------------------------------------------------
-- API
------------------------------------------------------------------------------

function TutorialController.GetState(): { [string]: any }
	return {
		Step = state.step,
		Hint = state.hint,
		Text = shownText,
		Target = state.target,
		Shown = shown,
		Fallback = fallback ~= nil,
		Arrow = arrowShown,
		Have = state.have,
		Need = state.need,
		Tasks = shownRows,
		Focus = focusShown,
		V2 = v2On(), -- L-603
		World = worldShown,
		Done = doneLabel ~= nil,
		V4 = v4On(), -- Cantin 14/12
		WorldObject = worldObject, -- tuto v4 : l'objet de la cible du monde (V2.World), pour les coins de TutorialV4Controller
		Chevrons = chevronsShown, -- L-883 : copies de FX_Tutorial_Chevrons au sol et à l'écran (Steps n'en est que le repli)
	}
end

-- Cantin 14/12 (tuto v4) : élément d'écran à encadrer (Focus), choisi par TutorialV4Controller ; nil : aucun.
function TutorialController.SetGuiTarget(object: GuiObject?)
	guiOverride = object
end

-- Tuto v4, tranche 2 : point hors lumière (indice GuardLight) choisi par TutorialV4Controller ; nil : aucun.
function TutorialController.SetTargetOverride(point: Vector3?)
	targetOverride = point
end

function TutorialController.Start()
	if not Tutorial.Enabled then
		return
	end
	local Net = require(Shared:WaitForChild("Net"):WaitForChild("Net")) :: any
	skipRemote = Net.Client.TutorialSkip
	-- Tranche 2 : protégé, un arbre ou un faux Net sans ce remote laisse la mesure de côté.
	local okShop, shopRemote = pcall(function(): any
		return Net.Client.TutorialShopOpened
	end)
	shopOpenedRemote = if okShop then shopRemote else nil
	Net.Client.TutorialStep:Connect(onStep)

	local elapsed = 0
	RunService.Heartbeat:Connect(function(dt: number)
		elapsed += dt
		if elapsed >= REFRESH_INTERVAL then
			elapsed = 0
			render()
		elseif arrowShown then
			updateArrow()
		end
		if focusButton ~= nil or worldKey ~= nil then
			placeFocus() -- vague 73 : Focus suit le bouton à chaque image (L-603 : ou la cible du monde)
		end
		if doneUntil > 0 and os.clock() >= doneUntil then
			doneUntil = 0
			render() -- L-603 : fin de « Done! », l'objectif suivant tout de suite
		end
	end)
end

return TutorialController
