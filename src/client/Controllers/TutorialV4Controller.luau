--!strict
-- TutorialV4Controller (client, Cantin 14/12 : « tu fais tout ce qu'il te dit » ; document de l'autre IA,
-- docs/claude/notes/2026-12-14_tuto-retour-autre-ia.md ; Features.TutorialV4, TutorialV4Dev dans le jeu DEV, relu à chaque
-- passe). Coupé : rien n'est créé, ce qui existe est caché ; TutorialController et TutorialGuideController font le tuto
-- d'avant. Allumé : UNE consigne à l'écran, calculée depuis l'état réel par Shared/TutorialV4.Resolve :
--   - état du serveur : TutorialController.GetState (étape, indice, cible, progression, objet de la cible du monde) et les
--     attributs du Player (TutorialHitAt : dernier coup accepté ; Cash, ShownSpeed, TrainingMachine, Carrying, TutorialBatTip) ;
--   - ce que voit le client : distance à la vitre visée, outil de casse en main (attribut ToolId), invite native montrée
--     (ProximityPromptService : son nom, sa vraie touche, son texte, maintien relâché trop tôt), barre du bas
--     (HotbarController : case de l'objet, des poings), inventaire (ouvert, mode pose, pose valide), sa boutique (Bounds de
--     sa parcelle), boutique d'armes ouverte (UI_WeaponShop), nuit (NightPhase, NightPhaseEndsAt du Workspace) ;
--   - l'entrée : UserInputService.PreferredInput (Touch, Gamepad, sinon clavier et souris), relue à chaque passe.
-- Affichage (écrans et billboards de Clément s'ils sont livrés, Contract/UI, tous facultatifs ; sinon un repli gris fait ici,
-- tailles en Scale, jamais sur les zones du joystick et du saut) :
--   - UI_TutorialObjective (tools/clement/tut002_guidage.luau, éteint par défaut : allumé ici) : Root.ObjectiveLabel (la
--     consigne), SubLabel (ligne secondaire, facultative), CheckIcon (coche brève à chaque étape passée, remplace « Done! »),
--     EdgeArrow (cible hors du champ, placé au bord et tourné ici), ProgressBar.Fill (tapis, antivol) ;
--   - BB_TutorialGoal (Assets/UI) : jauge vers l'arme (Card, ToolIcon, AmountLabel en RichText « $65 / $110 », ProgressBar.Fill,
--     NextLabel « NEXT • PLUNGER »), au-dessus de la cible (plaque, tapis, comptoir), sinon au-dessus du joueur ; sans lui, le
--     repli gris montre la jauge dans son écran (Goal, GoalBar) ;
--   - UI_TutorialGesture (éteint par défaut, laisse passer les clics) : Root plein écran avec Hand (tactile), Cursor (souris),
--     HoldRing (maintien), Steps (marcher) ; l'élément montré est posé sur l'élément d'écran visé ou au milieu de l'écran, et
--     rebondit (immobile si les mouvements sont réduits) ;
--   - BB_TutorialTarget (Assets/UI) : quatre coins dorés autour de la cible du monde (vitre, colis, objet, présentoir, plaque,
--     tapis) ; BB_TutorialLock (Assets/UI, sans repli : le temps est déjà sur l'objet, BB_AntiTheft) : cadenas et secondes ;
--     BB_YourShop (Assets/UI) : enseigne locale au-dessus de la porte de sa boutique, étapes 4 à 7, hors de sa boutique ;
--   - Focus d'UI_TutorialFocus sur la case de la barre (poings, objet) ou le sac : TutorialController.SetGuiTarget ;
--   - sons : ceux du jeu au coup, à la fin de l'antivol et à l'encaissement (Clément 25/12, L-1040 : un seul son par geste) ;
--     UI_Tuto_Check : TutorialController (étape passée), et la coche d'une consigne passée sans changer d'étape (V7S.Tick).
-- Rien n'est envoyé au serveur ; aucun script, aucun Highlight ; les copies vivent dans le PlayerGui ou la caméra.
--
-- Tranche 2 (Cantin 14/12, même document, points restés partiels) :
--   - aide graduée (section 14) : TutorialV4.AidStep ; erreurs identiques = coup refusé pour le même motif (attributs
--     TutorialMiss / TutorialMissAt du serveur), appui sans les poings, appui trop loin, maintien relâché trop tôt, pose
--     refusée ; 4 s d'inaction près de la cible : le geste démontré ; toutes les 8 s sans progrès : invite et cible relues, la
--     cible pulse ; réarmée par un progrès réel ; suspendue pendant chargement, ouverture, nuit, attente imposée ;
--   - ITEM SECURED (décision 5) : la vignette de l'objet (image de sa case, sinon ICON_<ItemId>) vole de l'objet porté à sa
--     case de la barre, ou au sac ; FlyIcon d'UI_TutorialGesture s'il est livré, sinon un repli gris (immobile si les
--     mouvements sont réduits : pas de vol) ;
--   - antivol (décision 13) : le cadenas qui s'ouvre à la fin (L-883 ci-dessous), et le
--     futur présentoir (premier présentoir libre de sa boutique) marqué en fond par des coins gris discrets (repli du code) ;
--   - lampe (décision 11) : point au sol hors de toute lampe le plus proche (TutorialV4.Shelter : cône de Shared/
--     GuardLightCone avec la marge du corps du serveur, rayons masqués par un meuble, dans le magasin, place libre, chemin
--     droit libre), flèche par TutorialController.SetTargetOverride ; sans point fiable : la limite (« STEP OUT OF THE
--     BEAM »), sans flèche ;
--   - HoldRing.Fill : progression du maintien (UIGradient de Fill, ou taille X d'un Frame) ;
--   - manette : gestes des cases (Config/Gamepad.HotbarNext), de la pose (Place) et de la frappe (ButtonR2) avec le nom du
--     bouton lu sur la manette (Shared/Gamepad.KeyText) ; cases et pose seulement avec Features.Gamepad.
--
-- L-883 (guidage v4 validé par Clément, posé dans le DEV v2368 ; mouvements : Shared/TutorialV4, valeurs : Config/Tutorial.V4) :
--   - Hand (tactile) et Cursor (souris), la même main, bout du doigt à leur AnchorPoint : posés sur l'élément d'écran visé,
--     sinon sur la cible du monde à l'écran ; tape en boucle de 0,75 s (Tap : repos, descente de 5 px, 8 sur PC, à l'échelle
--     0,94 par un UIScale de la copie, contact avec HandClick s'il est livré, retour) ; sur la caisse, la main posée sur
--     HoldRing avant l'appui, puis effacée en 80 ms dès l'appui, et HoldRing.Fill suit le maintien de midi dans le sens
--     horaire (deux moitiés découpées de son image) ; relâché : retour à zéro en 120 ms ; jamais rempli avant l'appui ;
--   - antivol : « WAIT FOR IT TO UNLOCK », ni main ni coins ; BB_TutorialLock sur le haut de l'objet, TimerLabel seul si le
--     badge d'antivol du jeu s'y voit (UnboxController.GetFloorView : Chains) ; à la fin, le cadenas complet passe à
--     l'image LockOpen (LockOpenIcon de Clément, sinon une copie de LockIcon) en 180 ms, le vert tient 350 ms ;
--   - plaque : coins sur son périmètre à l'écran (D1 STEP ON THE GREEN PAD, D2 COLLECT MORE CASH), carte BB_TutorialGoal
--     seulement en D2, posée sur la plaque ;
--   - Steps (trois chevrons à l'écran) : seulement avec Features.TutorialV4Marks ;
--   - GO TO YOUR SHOP : à V4.ShopNear studs du seuil, la consigne s'efface, l'enseigne et les chevrons restent ;
--   - consigne : l'ancienne s'efface en 60 ms, puis la nouvelle apparaît en 60 ms (jamais les deux ensemble) ;
--   - CheckIcon : montré seulement s'il a une image.
-- L-893 (Clément 13/12 au soir : « une seule flèche, un seul rectangle » ; Features.TutorialV4Marks, éteint) : ni coins dorés,
-- ni Steps, ni marque du futur présentoir, ni carte BB_TutorialGoal (la somme reste en sous-ligne de COLLECT MORE CASH) ;
-- une seule flèche, EdgeArrow : au bord tant que la cible n'est pas à l'écran, sinon juste au-dessus d'elle, pointe vers le bas
-- (sauf si la main la montre, ou à V4.ArrowArrive studs) ; jamais de flèche au sol ni en l'air (TutorialController). Le voile
-- et le rectangle sobre sur la cible : Focus de TutorialController. Allumé : coins, Steps, carte de L-883.
--
-- L-905 (tuto v5, Features.TutorialV5 ; Config/Tutorial.V5) : ctx.v5 (RUN TO YOUR SHOP!, second vol guidé, TUTORIAL COMPLETE! et
-- le nom de l'objet offert) ; la case de l'arme achetée pour BREAK WINDOWS FASTER (pas les poings) ; parmi plusieurs cases du
-- même nom, celle qui est montrée ; la consigne passée à TutorialController.SetGuideKey (règle du rectangle, V5.World).
-- L-905, correctif du 14/12 soir (Features.TutorialV5Fix) : chevrons au sol FX_Tuto_GroundArrows et flèche rouge du monde
-- FX_Tuto_Arrow3D (Config/Tutorial.V5.Ground, Arrow3D) à la place de la ligne d'écran et de la flèche sur la cible (modèles
-- absents : comme avant ; la flèche de bord reste, cible hors de l'écran) ; main posée sur l'élément d'écran d'après les
-- AbsolutePosition ; pendant le tuto, masque HudMask Tutorial.V5.Mask (ADMIN, colonnes du HUD), retiré à la fin. GetState :
-- Ground, Arrow3D, Masked.
-- L-934 (tuto v7, Features.TutorialV7 par-dessus le v5 ; Config/Tutorial.V7 ; TUT-002 section v7) : ctx.v7 (consignes de la
-- planche v7, Shared/TutorialV4) ; masque HudMask v7 (tout le HUD, annonces, bandeaux, offres, pubs, barre d'objets sauf quand
-- la consigne éclaire une case) ; coche et tic à chaque consigne réussie (V7Rank), l'ancienne gardée V4.CheckTime s ; décompte
-- de l'antivol sans transition ; objet du tuto mis en main et mode pose lancé dans sa boutique (InventoryController.HoldItem) ;
-- consigne du crochetage pendant l'ouverture (LockpickController) ; « +$X » du premier encaissement sur la plaque
-- (ObjectiveBonus de Clément, facultatif) ; flèche de bord jamais en bas de l'écran ; aucun chevron sous les pieds. GetState :
-- Mask, CheckHold, Bonus.
-- L-941 (a, Features.TutorialGiftMessage, avec le v5) : TUTORIAL COMPLETE! sans sous-ligne, puis l'indice TutorialGift du serveur
-- (V5.GiftTime s) : « YOU GOT A GALAXY PROJECTOR! » d'un coup avec un pop (Motion.Pop sur Root, V5.GiftPop), dessous le revenu
-- de base de l'objet (Formulas) en vert (couleur d'ObjectiveBonus, SubLabel en RichText le temps du message), puis
-- « UNLOCKS IN 15 MIN ».
--
-- API (client) :
--   TutorialV4Controller.GetState() -> { On, Key, Text, Sub, Gesture, Demo, Gui, Corners, Input, Edge, Goal, Fallback, Aid,
--       Revalidate, Shelter, NextSpot, LockOpen, Quiet, Perimeter, LockFull, ObjectiveText, DemoShown, TargetArrow }
--
-- Lot dix-minutes (22/12) :
--   - Features.TutoAfterGuide : la consigne d'après le tuto (attributs After.KeyAttribute, TargetAttribute et TellAttribute de
--     TutorialService ; textes de Config/Tutorial.After) dans le même ObjectiveLabel, avec la même flèche. TutorialStep = 0 :
--     cachée tant que TreadmillGoalController.Blocked() (fuite, portage, ouverture, fenêtre, bandeau, annonce) ou que « ZONE n
--     OPEN » se montre ; pendant le second vol, elle remplace la consigne du vol ;
--   - Features.TutoFixes2212 : « UNLOCKS IN 3 MIN » à côté du revenu quand l'écran n'a pas de SubLabel ; second vol : UI_HUD
--     rendu (argent, Speed), sans ADMIN ni colonnes (V5.Mask.Hide).
--   AfterState() -> "Shown" | "Wait" | nil : consigne d'après le tuto à l'écran, retenue, ou aucune (TreadmillGoalController lui
--     laisse la place).
-- L-1040 (Features.TutoWaitBar, avec le v7 ; Config/Tutorial.WaitBar) : l'antivol se voit : ProgressBar se remplit à chaque image
-- d'après UnlockAt de l'objet au sol (V7S.Wait, FillWait), LockIcon au bout ; fini : barre pleine, LockOpenIcon et « UNLOCKED! » au
-- moins DoneTime s et jusqu'à l'indice suivant du serveur, sans coche. Tapis et GET $110 : cadenas cachés. Un mot en couleur dans
-- SubLabel s'il est en RichText. Batte prise en main après le tuto : sa phrase dans UI_Explain (NotifyController.Explain).

local CollectionService = game:GetService("CollectionService")
local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local ProximityPromptService = game:GetService("ProximityPromptService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local ConfigFolder = Shared:WaitForChild("Config")
local Tutorial = require(ConfigFolder:WaitForChild("Tutorial"))
local Features = require(ConfigFolder:WaitForChild("Features")) :: any
local Balance = require(ConfigFolder:WaitForChild("Balance"))
local Items = require(ConfigFolder:WaitForChild("Items")) :: any
local Rarities = require(ConfigFolder:WaitForChild("Rarities")) :: any
local Tools = require(ConfigFolder:WaitForChild("Tools")) :: any
local Guards = require(ConfigFolder:WaitForChild("Guards")) :: any
local Find = require(Shared:WaitForChild("Contract"):WaitForChild("Find"))
-- F-048 : repli signalé en DEV (Shared/FallbackSignal) ; module absent (faux arbres des bancs) : rien.
local FallbackSignal: any = (function(): any
	local module = Shared:FindFirstChild("FallbackSignal")
	return if module then (require :: any)(module) else { On = function() return false end, Report = function() end, Withdraw = function() end }
end)()
local Icons = require(Shared:WaitForChild("Contract"):WaitForChild("Icons"))
local TutorialV4 = require(Shared:WaitForChild("TutorialV4"))
local GuardLightCone = require(Shared:WaitForChild("GuardLightCone")) :: any
local WitnessGauge = require(Shared:WaitForChild("WitnessGauge")) :: any
local GamepadShared = require(Shared:WaitForChild("Gamepad")) :: any

local isDev = (function(): boolean
	local module = ConfigFolder:FindFirstChild("ProductIds")
	if module ~= nil then
		local ok, result = pcall(require, module :: any)
		if ok and type(result) == "table" then
			return (result :: any).IsDev == true
		end
	end
	return false
end)()

-- L-645 : prix de l'arme compensé quand les auras sont retirées (comme TutorialService.toolPrice). Absent : Config/Tools.
local AuraMerge: any = (function(): any
	local module = ConfigFolder:FindFirstChild("AuraMerge")
	if module == nil then
		return nil
	end
	local ok, result = pcall(require, module :: any)
	return if ok and type(result) == "table" then result else nil
end)()

-- L-853 (Features.BarsHpStyle / BarsHpStyleDev) : barres de repli du code au style « barre de PV » de Clément
-- (Controllers/UI/BarStyle). Module absent (bancs à liste de modules fixe) : coupé, barres grises comme avant.
local BarStyle: any = (function(): any
	local ui = script.Parent:FindFirstChild("UI")
	local module = if ui then ui:FindFirstChild("BarStyle") else nil
	if module == nil or not module:IsA("ModuleScript") then
		return nil
	end
	local ok, result = pcall(require, module :: any)
	return if ok and type(result) == "table" then result else nil
end)()

local function styleBar(track: GuiObject?, fill: GuiObject?)
	local api = BarStyle
	if api ~= nil then
		pcall(api.Apply, track, fill)
	end
end

local LoadingGate: any = (function(): any
	local module = Shared:FindFirstChild("LoadingGate")
	if module == nil then
		return nil
	end
	local ok, gate = pcall(require, module :: any)
	return if ok then gate else nil
end)()

local V4 = Tutorial.V4
local localPlayer = Players.LocalPlayer

-- Noms lus (contrat 2.1, 2.2 et 10.4 ; Contract/UI pour les écrans du tuto v4).
local OBJECTIVE_SCREEN = "UI_TutorialObjective"
local GESTURE_SCREEN = "UI_TutorialGesture"
local TARGET_BB = "BB_TutorialTarget"
local LOCK_BB = "BB_TutorialLock"
local SHOP_BB = "BB_YourShop"
local GOAL_BB = "BB_TutorialGoal"
local CASH_GREEN = "#8DFF2A" -- maquette TUT-002 de Clément : le montant en poche en vert
local STORE_TAG = "NPCStore"
local PLOT_TAG = "PlayerPlot"
local WINDOW = "Window"
local BOUNDS = "Bounds"
local PLOT_DOOR = "PlotDoor"
local SPAWN_POINT = "SpawnPoint"
local HOTBAR_SCREEN = "UI_Hotbar"
local BAG_BUTTON = "InventoryButton"
local SHOP_SCREEN = "UI_WeaponShop"
local TOOL_ID_ATTRIBUTE = "ToolId"
local BAT_ATTRIBUTE = "BatTool"
local HELD_INCOME_ATTRIBUTE = "HeldIncome"
local HIT_AT_ATTRIBUTE = "TutorialHitAt"
local MISS_ATTRIBUTE = "TutorialMiss" -- tranche 2 : coup refusé pour une erreur de geste (TutorialService)
local MISS_AT_ATTRIBUTE = "TutorialMissAt"
local DISPLAY_TAG = "DisplayItem" -- DisplayService : objet exposé (attributs OwnerUserId, DisplaySlot)
local SLOT_FORMAT = "DisplaySlot_%02d" -- contrat 10.4 (TutorialService.freeSlotTarget)
local SLOTS_ATTRIBUTE = "DisplaySlotsUnlocked" -- DisplayService : présentoirs débloqués
local FLY_SCREEN = "TutorialFlyV4"
local BAT_TIP_ATTRIBUTE = "TutorialBatTip"
local FALLBACK_OBJECTIVE = "TutorialObjectiveV0"
local FALLBACK_GESTURE = "TutorialGestureV0"
local FOLDER_NAME = "TutorialV4"
local REFRESH = 0.1 -- s entre deux calculs de la consigne
local SAME_POINT = 1 -- studs : la cible est cette vitre (le serveur vise son centre)
local NEAR_STORE = 15 -- studs : magasin de la brèche visée (étape 3)
local CORNER_MARGIN = 1.5 -- studs autour de la cible
local POINT_BOX = Vector3.new(4, 4, 4) -- cible sans objet (présentoir)
local BAT_TIP_TIME = 6 -- s
local GOLD = Color3.fromRGB(255, 197, 46) -- l'or de la flèche V0 (#FFC52E)
local GREY = Color3.fromRGB(50, 50, 50)

local TutorialV4Controller = {}

------------------------------------------------------------------------------
-- Lecture
------------------------------------------------------------------------------

local function on(): boolean
	return TutorialV4.On(Features, isDev)
end

local siblings: { [string]: any } = {}
local function sibling(name: string): any
	local cached = siblings[name]
	if cached ~= nil then
		return if cached == false then nil else cached
	end
	local module = script.Parent:FindFirstChild(name)
	local api: any = nil
	if module and module:IsA("ModuleScript") then
		local ok, result = pcall(require, module :: any)
		api = if ok and type(result) == "table" then result else nil
	end
	siblings[name] = if api ~= nil then api else false
	return api
end

local function stateOf(name: string): any
	local api = sibling(name)
	if api == nil or type(api.GetState) ~= "function" then
		return nil
	end
	local ok, result = pcall(api.GetState)
	return if ok and type(result) == "table" then result else nil
end

local function playerGui(): Instance?
	return localPlayer:FindFirstChildOfClass("PlayerGui")
end

local function rootPart(): BasePart?
	local character = localPlayer.Character
	local root = if character then character:FindFirstChild("HumanoidRootPart") else nil
	return if root and root:IsA("BasePart") then root :: BasePart else nil
end

local function now(): number
	return Workspace:GetServerTimeNow()
end

local function inputNow(): any
	local ok, preferred = pcall(function(): any
		return (UserInputService :: any).PreferredInput
	end)
	local name = if ok and typeof(preferred) == "EnumItem" then (preferred :: EnumItem).Name else nil
	return TutorialV4.InputOf(name)
end

local function reducedMotion(): boolean
	local ok, value = pcall(function(): any
		return (GuiService :: any).ReducedMotionEnabled
	end)
	return ok and value == true
end

local function boxOf(object: Instance): (CFrame?, Vector3?)
	if object:IsA("Model") then
		local ok, cf, size = pcall(function(): (CFrame, Vector3)
			return (object :: Model):GetBoundingBox()
		end)
		if ok then
			return cf, size
		end
	elseif object:IsA("BasePart") then
		return (object :: BasePart).CFrame, (object :: BasePart).Size
	end
	return nil, nil
end

local function distanceToBox(cf: CFrame, size: Vector3, point: Vector3): number
	local p = cf:PointToObjectSpace(point)
	local half = size / 2
	local clamped = Vector3.new(math.clamp(p.X, -half.X, half.X), math.clamp(p.Y, -half.Y, half.Y), math.clamp(p.Z, -half.Z, half.Z))
	return (p - clamped).Magnitude
end

local function windowOf(store: Instance): Instance?
	local window = Find.path(store, WINDOW)
	return if window and (window:IsA("BasePart") or window:IsA("Model")) then window else nil
end

local function centerOf(object: Instance): Vector3?
	if object:IsA("BasePart") then
		return (object :: BasePart).Position
	elseif object:IsA("Model") then
		return (object :: Model):GetPivot().Position
	end
	return nil
end

-- La vitre dont le centre est le point visé (étapes 1 et 2), et son magasin.
local function windowAt(target: Vector3): (Instance?, Instance?)
	for _, store in CollectionService:GetTagged(STORE_TAG) do
		local window = windowOf(store)
		local center = if window then centerOf(window) else nil
		if window and center and (center - target).Magnitude <= SAME_POINT then
			return window, store
		end
	end
	return nil, nil
end

-- Le magasin dont la vitre est près du point visé (brèche de l'étape 3).
local function storeNear(target: Vector3): Instance?
	local best: Instance? = nil
	local bestDistance = NEAR_STORE
	for _, store in CollectionService:GetTagged(STORE_TAG) do
		local window = windowOf(store)
		local cf: CFrame?, size: Vector3? = nil, nil
		if window then
			cf, size = boxOf(window)
		end
		if cf and size then
			local distance = distanceToBox(cf, size, target)
			if distance <= bestDistance then
				best, bestDistance = store, distance
			end
		end
	end
	return best
end

local function storeName(store: Instance?): string?
	if store == nil then
		return nil
	end
	local id = string.match(store.Name, "^STORE_Z%d+_([%w]+)")
	return if id then V4.StoreNames[id] or string.upper(id) else nil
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

local function heldTool(attribute: string): Tool?
	local character = localPlayer.Character
	if character == nil then
		return nil
	end
	for _, child in character:GetChildren() do
		if child:IsA("Tool") and child:GetAttribute(attribute) ~= nil then
			return child :: Tool
		end
	end
	return nil
end

local myPlotCache: Instance? = nil
local function myPlot(): Instance?
	local plot = myPlotCache
	if plot and plot.Parent ~= nil and plot:GetAttribute("OwnerUserId") == localPlayer.UserId then
		return plot
	end
	myPlotCache = nil
	for _, candidate in CollectionService:GetTagged(PLOT_TAG) do
		if candidate:GetAttribute("OwnerUserId") == localPlayer.UserId then
			myPlotCache = candidate
			return candidate
		end
	end
	return nil
end

local function insideShop(): boolean
	local plot = myPlot()
	local root = rootPart()
	local bounds = if plot then plot:FindFirstChild(BOUNDS) or Find.path(plot, BOUNDS) else nil
	if root == nil or bounds == nil or not bounds:IsA("BasePart") then
		return false
	end
	local box = bounds :: BasePart
	return distanceToBox(box.CFrame, box.Size, root.Position) <= 0
end

-- Invite native montrée et ses gestes (ProximityPromptService).
local shownPrompt: ProximityPrompt? = nil
local holdBegan: number? = nil
local releasedAt = -math.huge

local function promptKind(prompt: ProximityPrompt?): string?
	return if prompt then V4.Prompts[prompt.Name] else nil
end

local function promptKey(prompt: ProximityPrompt, input: string): string?
	if input == "Gamepad" then
		return (string.gsub(prompt.GamepadKeyCode.Name, "^Button", ""))
	elseif input == "Keyboard" then
		local ok, text = pcall(function(): string
			return UserInputService:GetStringForKeyCode(prompt.KeyboardKeyCode)
		end)
		return if ok and type(text) == "string" and text ~= "" then string.upper(text) else prompt.KeyboardKeyCode.Name
	end
	return nil
end

-- Barre du bas : (rang de la case de l'objet du tuto, son élément), (rang des poings, son élément), le sac, l'ItemId de
-- la case de l'objet, et (L-905, tuto v5) l'élément de la case de l'arme du tuto (sinon de la dernière arme).
local function hotbarTargets(antiTheft: boolean, v5: boolean?): (number?, GuiObject?, number?, GuiObject?, GuiObject?, string?, GuiObject?)
	local hotbar = stateOf("HotbarController")
	local gui = playerGui()
	local screen = if gui then gui:FindFirstChild(HOTBAR_SCREEN) else nil
	-- L-905 (4, tuto v5) : parmi les éléments de ce nom (mises en page PC et téléphone), celui qui est vraiment montré.
	local function shown(object: Instance): boolean
		local current: Instance? = object
		while current ~= nil and not current:IsA("LayerCollector") do
			if current:IsA("GuiObject") and not (current :: GuiObject).Visible then
				return false
			end
			current = current.Parent
		end
		return true
	end
	local function element(key: string?): GuiObject?
		local found = if screen and key then screen:FindFirstChild("Slot_" .. key, true) else nil
		if v5 and screen and key and found and not shown(found) then
			for _, other in screen:GetDescendants() do
				if other.Name == "Slot_" .. key and other:IsA("GuiObject") and shown(other) then
					return other :: GuiObject
				end
			end
		end
		return if found and found:IsA("GuiObject") then found :: GuiObject else nil
	end
	local bag = if screen then screen:FindFirstChild(BAG_BUTTON, true) else nil
	local bagObject = if bag and bag:IsA("GuiObject") then bag :: GuiObject else nil
	if type(hotbar) ~= "table" or hotbar.Enabled ~= true or type(hotbar.Slots) ~= "table" then
		return nil, nil, nil, nil, bagObject, nil, nil
	end
	local count = if type(hotbar.Count) == "number" then hotbar.Count else 0
	local itemRank, itemKey, toolRank, toolKey, itemId = nil, nil, nil, nil, nil
	-- L-905 (6, tuto v5) : BREAK WINDOWS FASTER encadre l'arme achetée du tuto (Tutorial.V3.ToolToBuy, sinon ToolToBuy), à
	-- défaut la dernière arme de la barre ; jamais les poings de la case 1.
	local wanted = if Tutorial.V3On() then Tutorial.V3.ToolToBuy else Tutorial.ToolToBuy
	local boughtKey, lastToolKey = nil, nil
	for index, slot in hotbar.Slots do
		if index > count or type(slot) ~= "table" then
			break
		end
		if slot.Kind == "Tool" then
			lastToolKey = slot.Key
			if slot.Id == wanted then
				boughtKey = slot.Key
			end
		end
		if itemRank == nil and slot.Kind == "Item" and (slot.AntiTheft == true) == antiTheft then
			itemRank, itemKey = index, slot.Key
			itemId = if type(slot.Id) == "string" then slot.Id else nil
		elseif toolRank == nil and slot.Kind == "Tool" then
			toolRank, toolKey = index, slot.Key
		end
	end
	local bought = if v5 then element(boughtKey or lastToolKey) else nil
	return itemRank, element(itemKey), toolRank, element(toolKey), bagObject, itemId, bought
end

-- L-979 point 4 (Cantin 22/12, Features.TutoPadCash / …Dev) : la plaque CollectPad_xx de sa parcelle au point visé. Les
-- plaques de Clément ont CanQuery = false : GetPartBoundsInRadius ne les voit jamais, l'argent prêt restait inconnu et la
-- flèche de « GET $110 » ne venait pas. Trouvée une fois, gardée tant que la cible ne change pas ; sinon recherchée au plus
-- 2 fois par seconde.
local Pad = { Part = nil :: BasePart?, NextAt = 0 }
function Pad.At(target: Vector3): BasePart?
	local kept = Pad.Part
	if kept and kept:IsDescendantOf(Workspace) and (kept.Position - target).Magnitude <= 3 then
		return kept
	end
	Pad.Part = nil
	local plot = myPlot()
	if plot == nil or os.clock() < Pad.NextAt then
		return nil
	end
	Pad.NextAt = os.clock() + 0.5
	for _, object in plot:GetDescendants() do
		if object:IsA("BasePart") and string.match(object.Name, "^CollectPad_%d+$") and (object.Position - target).Magnitude <= 3 then
			Pad.Part = object
			return object
		end
	end
	return nil
end

-- Argent prêt sur la plaque visée (attributs PadCash, PadRate, PadAt de DisplayService), nil sans plaque lue.
local function padReady(target: Vector3?): number?
	if target == nil then
		return nil
	end
	local ok, parts = pcall(function(): { BasePart }
		if TutorialV4.On(Features, isDev, "TutoPadCash") then
			return { Pad.At(target) :: any }
		end
		return Workspace:GetPartBoundsInRadius(target, 3)
	end)
	if not ok or type(parts) ~= "table" then
		return nil
	end
	for _, part in parts do
		local cash = part:GetAttribute("PadCash")
		if type(cash) == "number" then
			local rate = part:GetAttribute("PadRate")
			local at = part:GetAttribute("PadAt")
			local extra = if type(rate) == "number" and type(at) == "number" then rate * math.max(0, now() - at) else 0
			return cash + extra
		end
	end
	return nil
end

local function toolInfo(): (number?, string?)
	local id = if Tutorial.V3On() then Tutorial.V3.ToolToBuy else Tutorial.ToolToBuy
	local tool = Tools.ById[id]
	if tool == nil then
		return nil, nil
	end
	local merge: any = AuraMerge
	local price = if merge ~= nil then merge.ToolPrice(tool) else tool.Price
	return price, string.upper(tool.DisplayName)
end

-- Objet sorti visé (étape 3, GrabItem) : (rareté, nom), en majuscules.
local function shelfItemInfo(object: Instance?): (string?, string?)
	local id = if object then object:GetAttribute("ItemId") else nil
	local def = if type(id) == "string" then Items.ById[id] else nil
	if def == nil then
		return nil, nil
	end
	local rarity = Rarities.ById[def.Rarity]
	return string.upper(if rarity and rarity.DisplayName then rarity.DisplayName else tostring(def.Rarity)), string.upper(def.DisplayName)
end

------------------------------------------------------------------------------
-- Affichage : repli gris (noms du contrat, tailles en Scale)
------------------------------------------------------------------------------

type Objective = {
	gui: ScreenGui,
	label: TextLabel?,
	sub: TextLabel?,
	check: GuiObject?,
	edge: GuiObject?,
	progress: GuiObject?,
	fill: GuiObject?,
	lock: GuiObject?, -- L-1040 : LockIcon et LockOpenIcon de ProgressBar
	lockOpen: GuiObject?,
	goal: GuiObject?,
	amount: TextLabel?,
	goalFill: GuiObject?,
	nextLabel: TextLabel?,
	fallback: boolean,
}

local function textLabel(name: string, parent: Instance, position: UDim2, size: UDim2, bold: boolean): TextLabel
	local label = Instance.new("TextLabel")
	label.Name = name
	label.AnchorPoint = Vector2.new(0.5, 0)
	label.Position = position
	label.Size = size
	label.BackgroundTransparency = 1
	label.Font = if bold then Enum.Font.GothamBlack else Enum.Font.GothamBold
	label.TextScaled = true
	label.TextColor3 = Color3.new(1, 1, 1)
	label.TextStrokeTransparency = 0.3
	label.Text = ""
	label.Parent = parent
	return label
end

local function bar(name: string, parent: Instance, position: UDim2, size: UDim2): (Frame, Frame)
	local frame = Instance.new("Frame")
	frame.Name = name
	frame.AnchorPoint = Vector2.new(0.5, 0)
	frame.Position = position
	frame.Size = size
	frame.BackgroundColor3 = GREY
	frame.BorderSizePixel = 0
	frame.Parent = parent
	local fill = Instance.new("Frame")
	fill.Name = "Fill"
	fill.Size = UDim2.fromScale(0, 1)
	fill.BackgroundColor3 = GOLD
	fill.BorderSizePixel = 0
	fill.Parent = frame
	styleBar(frame, fill) -- L-853 : coupé, rien (gris et or comme avant)
	return frame, fill
end

-- Repli d'UI_TutorialObjective : ligne centrée au-dessus de la barre du bas (section 12), jauge de l'arme à droite au milieu
-- (rien d'important en haut, jamais sur le bouton de saut).
local function makeObjective(gui: Instance): Objective
	local screen = Instance.new("ScreenGui")
	screen.Name = FALLBACK_OBJECTIVE
	screen.ResetOnSpawn = false
	screen.DisplayOrder = 6
	screen.Enabled = false
	local root = Instance.new("Frame")
	root.Name = "Root"
	root.AnchorPoint = Vector2.new(0.5, 1)
	root.Position = UDim2.fromScale(0.5, 0.78)
	root.Size = UDim2.fromScale(0.5, 0.1)
	root.BackgroundTransparency = 1
	root.Parent = screen
	local ratio = Instance.new("UIAspectRatioConstraint")
	ratio.AspectRatio = 7
	ratio.Parent = root
	local label = textLabel("ObjectiveLabel", root, UDim2.fromScale(0.5, 0), UDim2.fromScale(1, 0.62), true)
	local sub = textLabel("SubLabel", root, UDim2.fromScale(0.5, 0.64), UDim2.fromScale(0.8, 0.28), false)
	local check = Instance.new("Frame")
	check.Name = "CheckIcon"
	check.AnchorPoint = Vector2.new(1, 0)
	check.Position = UDim2.fromScale(0.02, 0.1)
	check.Size = UDim2.fromScale(0.07, 0.45)
	check.BackgroundColor3 = Color3.fromRGB(80, 220, 100)
	check.BorderSizePixel = 0
	check.Visible = false
	check.Parent = root
	local checkRatio = Instance.new("UIAspectRatioConstraint")
	checkRatio.Parent = check
	local progress, fill = bar("ProgressBar", root, UDim2.fromScale(0.5, 0.95), UDim2.fromScale(0.5, 0.06))
	progress.Visible = false
	local edge = Instance.new("TextLabel")
	edge.Name = "EdgeArrow"
	edge.AnchorPoint = Vector2.new(0.5, 0.5)
	edge.Size = UDim2.fromScale(0.05, 0.05)
	edge.BackgroundTransparency = 1
	edge.Font = Enum.Font.GothamBlack
	edge.TextScaled = true
	edge.TextColor3 = GOLD
	edge.TextStrokeTransparency = 0.2
	edge.Text = ">"
	edge.Visible = false
	edge.Parent = screen
	local edgeRatio = Instance.new("UIAspectRatioConstraint")
	edgeRatio.Parent = edge
	local goal = Instance.new("Frame")
	goal.Name = "Goal"
	goal.AnchorPoint = Vector2.new(1, 0.5)
	goal.Position = UDim2.fromScale(0.98, 0.42)
	goal.Size = UDim2.fromScale(0.18, 0.12)
	goal.BackgroundColor3 = GREY
	goal.BackgroundTransparency = 0.25
	goal.BorderSizePixel = 0
	goal.Visible = false
	goal.Parent = screen
	local goalRatio = Instance.new("UIAspectRatioConstraint")
	goalRatio.AspectRatio = 2.4
	goalRatio.Parent = goal
	local icon = Instance.new("Frame")
	icon.Name = "ToolIcon"
	icon.Position = UDim2.fromScale(0.04, 0.12)
	icon.Size = UDim2.fromScale(0.26, 0.5)
	icon.BackgroundColor3 = Color3.fromRGB(120, 120, 120)
	icon.BorderSizePixel = 0
	icon.Parent = goal
	local amount = textLabel("AmountLabel", goal, UDim2.fromScale(0.64, 0.08), UDim2.fromScale(0.64, 0.4), true)
	local _, goalFill = bar("GoalBar", goal, UDim2.fromScale(0.5, 0.66), UDim2.fromScale(0.9, 0.08))
	local nextLabel = textLabel("NextLabel", goal, UDim2.fromScale(0.5, 0.76), UDim2.fromScale(0.9, 0.2), false)
	screen.Parent = gui
	return {
		gui = screen,
		label = label,
		sub = sub,
		check = check,
		edge = edge,
		progress = progress,
		fill = fill,
		goal = goal,
		amount = amount,
		goalFill = goalFill,
		nextLabel = nextLabel,
		fallback = true,
	}
end

local function asLabel(inst: Instance?): TextLabel?
	return if inst and inst:IsA("TextLabel") then inst :: TextLabel else nil
end
local function asGui(inst: Instance?): GuiObject?
	return if inst and inst:IsA("GuiObject") then inst :: GuiObject else nil
end
local function setVisible(object: GuiObject?, visible: boolean)
	if object and object.Visible ~= visible then
		object.Visible = visible
	end
end

-- Remplissage d'une barre : seule la taille X (Scale) change.
local function setFillOf(fill: GuiObject?, ratio: number?)
	if fill and ratio then
		local size = UDim2.new(math.clamp(ratio, 0, 1), 0, fill.Size.Y.Scale, fill.Size.Y.Offset)
		if fill.Size ~= size then
			fill.Size = size
		end
	end
end

local clementObjective: Objective? = nil
local fallbackObjective: Objective? = nil
local function resolveObjective(needed: boolean): Objective?
	local gui = playerGui()
	if gui == nil then
		return nil
	end
	local screen = gui:FindFirstChild(OBJECTIVE_SCREEN)
	if screen and screen:IsA("ScreenGui") and Find.path(screen, "ObjectiveLabel") ~= nil then
		local cached = clementObjective
		if cached == nil or cached.gui ~= screen then
			cached = {
				gui = screen :: ScreenGui,
				label = asLabel(Find.path(screen, "ObjectiveLabel")),
				sub = asLabel(Find.path(screen, "SubLabel")),
				check = asGui(Find.path(screen, "CheckIcon")),
				edge = asGui(Find.path(screen, "EdgeArrow")),
				progress = asGui(Find.path(screen, "ProgressBar")),
				fill = asGui(Find.path(screen, "ProgressBar.Fill")),
				lock = asGui(Find.path(screen, "ProgressBar.LockIcon")),
				lockOpen = asGui(Find.path(screen, "ProgressBar.LockOpenIcon")),
				goal = asGui(Find.path(screen, "Goal")),
				amount = asLabel(Find.path(screen, "Goal.AmountLabel")),
				goalFill = asGui(Find.path(screen, "Goal.GoalBar.Fill")),
				nextLabel = asLabel(Find.path(screen, "Goal.NextLabel")),
				fallback = false,
			}
			clementObjective = cached
		end
		if fallbackObjective then
			fallbackObjective.gui:Destroy()
			fallbackObjective = nil
			FallbackSignal.Withdraw("TutorialObjective", `PlayerGui.{OBJECTIVE_SCREEN}`)
		end
		return cached
	end
	clementObjective = nil
	if fallbackObjective and fallbackObjective.gui.Parent == nil then
		fallbackObjective = nil
	end
	if fallbackObjective == nil and needed then
		FallbackSignal.Report(
			"TutorialObjective",
			if gui:FindFirstChild(OBJECTIVE_SCREEN) then "écran incomplet : ObjectiveLabel manquant (ou pas un ScreenGui)" else "écran absent",
			`PlayerGui.{OBJECTIVE_SCREEN}`
		)
		fallbackObjective = makeObjective(gui)
	end
	return fallbackObjective
end

type Gesture = { gui: ScreenGui, root: GuiObject?, demos: { [string]: GuiObject }, fallback: boolean }

local DEMO_NAMES = { "Hand", "Cursor", "HoldRing", "Steps" }
local DEMO_TEXT = { Hand = "TAP", Cursor = "CLICK", HoldRing = "HOLD", Steps = "WALK" } :: { [string]: string }

local function makeGesture(gui: Instance): Gesture
	local screen = Instance.new("ScreenGui")
	screen.Name = FALLBACK_GESTURE
	screen.ResetOnSpawn = false
	screen.DisplayOrder = 6
	screen.Enabled = false
	local root = Instance.new("Frame")
	root.Name = "Root"
	root.Size = UDim2.fromScale(1, 1)
	root.BackgroundTransparency = 1
	root.Active = false -- laisse passer les clics
	root.Parent = screen
	local demos: { [string]: GuiObject } = {}
	for _, name in DEMO_NAMES do
		local label = Instance.new("TextLabel")
		label.Name = name
		label.AnchorPoint = Vector2.new(0.5, 0.5)
		label.Size = UDim2.fromScale(0.08, 0.14)
		label.Active = false
		local ratio = Instance.new("UIAspectRatioConstraint")
		ratio.Parent = label
		label.BackgroundColor3 = GREY
		label.BackgroundTransparency = 0.2
		label.BorderSizePixel = 0
		label.Font = Enum.Font.GothamBlack
		label.TextScaled = true
		label.TextColor3 = Color3.new(1, 1, 1)
		label.Text = DEMO_TEXT[name]
		label.Visible = false
		label.Parent = root
		if name == "HoldRing" then
			-- Tranche 2 : progression du maintien du repli (taille X de Fill), en bas de l'étiquette.
			local fill = Instance.new("Frame")
			fill.Name = "Fill"
			fill.AnchorPoint = Vector2.new(0, 1)
			fill.Position = UDim2.fromScale(0, 1)
			fill.Size = UDim2.fromScale(0, 0.12)
			fill.BackgroundColor3 = GOLD
			fill.BorderSizePixel = 0
			fill.Parent = label
			styleBar(nil, fill) -- L-853 : remplissage lime du maintien ; coupé, or comme avant
		end
		demos[name] = label
	end
	screen.Parent = gui
	return { gui = screen, root = root, demos = demos, fallback = true }
end

local clementGesture: Gesture? = nil
local fallbackGesture: Gesture? = nil
local function resolveGesture(needed: boolean): Gesture?
	local gui = playerGui()
	if gui == nil then
		return nil
	end
	local screen = gui:FindFirstChild(GESTURE_SCREEN)
	if screen and screen:IsA("ScreenGui") then
		local cached = clementGesture
		if cached == nil or cached.gui ~= screen then
			local demos: { [string]: GuiObject } = {}
			for _, name in DEMO_NAMES do
				local found = asGui(Find.path(screen, name))
				if found then
					demos[name] = found
				end
			end
			-- L-883 (1) : la main au contact (facultative), à la place de Hand ou Cursor pendant le contact de la tape.
			local click = asGui(Find.path(screen, "HandClick"))
			if click then
				demos.HandClick = click
			end
			cached = { gui = screen :: ScreenGui, root = asGui(Find.path(screen, "Root")), demos = demos, fallback = false }
			clementGesture = cached
		end
		if fallbackGesture then
			fallbackGesture.gui:Destroy()
			fallbackGesture = nil
			FallbackSignal.Withdraw("TutorialGesture", `PlayerGui.{GESTURE_SCREEN}`)
		end
		return cached
	end
	clementGesture = nil
	if fallbackGesture and fallbackGesture.gui.Parent == nil then
		fallbackGesture = nil
	end
	if fallbackGesture == nil and needed then
		FallbackSignal.Report(
			"TutorialGesture",
			if screen then `classe inattendue ({screen.ClassName} au lieu de ScreenGui)` else "écran absent",
			`PlayerGui.{GESTURE_SCREEN}`
		)
		fallbackGesture = makeGesture(gui)
	end
	return fallbackGesture
end

------------------------------------------------------------------------------
-- Billboards du monde : coins de la cible, cadenas, enseigne de sa boutique
------------------------------------------------------------------------------

local folder: Folder? = nil
local function worldFolder(): Folder?
	local camera = Workspace.CurrentCamera
	if camera == nil then
		return nil
	end
	local current = folder
	if current == nil or current.Parent ~= camera then
		if current then
			current:Destroy()
		end
		local made = Instance.new("Folder")
		made.Name = FOLDER_NAME
		made.Parent = camera
		folder = made
		current = made
	end
	return current
end

local function anchorPart(name: string): BasePart?
	local parent = worldFolder()
	if parent == nil then
		return nil
	end
	local found = parent:FindFirstChild(name)
	if found and found:IsA("BasePart") then
		return found :: BasePart
	end
	local part = Instance.new("Part")
	part.Name = name
	part.Anchored = true
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
	part.CastShadow = false
	part.Transparency = 1
	part.Size = Vector3.new(0.2, 0.2, 0.2)
	part.Parent = parent
	return part
end

local function assetBillboard(name: string): BillboardGui?
	local assets = ReplicatedStorage:FindFirstChild("Assets")
	local ui = if assets then assets:FindFirstChild("UI") else nil
	local template = if ui then ui:FindFirstChild(name, true) else nil
	if template and template:IsA("BillboardGui") then
		return template:Clone() :: BillboardGui
	end
	return nil
end

-- Repli de BB_TutorialTarget : quatre coins dorés (deux barres chacun), aux noms du contrat.
local function makeCorners(): BillboardGui
	local billboard = Instance.new("BillboardGui")
	billboard.Name = "TutorialTargetV0"
	for _, name in { "CornerTL", "CornerTR", "CornerBL", "CornerBR" } do
		local corner = Instance.new("Frame")
		corner.Name = name
		local right = string.sub(name, -1) == "R"
		local bottom = string.sub(name, -2, -2) == "B"
		corner.AnchorPoint = Vector2.new(if right then 1 else 0, if bottom then 1 else 0)
		corner.Position = UDim2.fromScale(if right then 1 else 0, if bottom then 1 else 0)
		corner.Size = UDim2.fromScale(0.22, 0.22)
		corner.BackgroundTransparency = 1
		corner.Parent = billboard
		for _, horizontal in { true, false } do
			local stroke = Instance.new("Frame")
			stroke.BackgroundColor3 = GOLD
			stroke.BorderSizePixel = 0
			stroke.AnchorPoint = corner.AnchorPoint
			stroke.Position = UDim2.fromScale(if right then 1 else 0, if bottom then 1 else 0)
			stroke.Size = if horizontal then UDim2.fromScale(1, 0.16) else UDim2.fromScale(0.16, 1)
			stroke.Parent = corner
		end
	end
	return billboard
end

-- Les familles d'état sont en tables : le module est à la limite des 200 variables locales de Luau (banc prodmode, 15/12).
local Corners = { Gui = nil :: BillboardGui?, Fallback = false, Shown = false, Perimeter = false } -- Perimeter : L-883 (3), coins sur le périmètre de la plaque
local function hideCorners()
	if Corners.Gui and Corners.Gui.Enabled then
		Corners.Gui.Enabled = false
	end
	Corners.Shown = false
	Corners.Perimeter = false
end

-- L-883 (3) : la boîte d'un objet vue à l'écran (plaque à plat) : (point du monde au centre du rectangle, largeur et hauteur
-- en studs à cette profondeur), nil si un coin est derrière la caméra.
local function perimeterOf(cf: CFrame, size: Vector3): (Vector3?, number?, number?)
	local camera = Workspace.CurrentCamera
	if camera == nil or camera.ViewportSize.Y <= 0 then
		return nil, nil, nil
	end
	local minX: number, minY: number, maxX: number, maxY: number = math.huge, math.huge, -math.huge, -math.huge
	for _, sx in { -0.5, 0.5 } do
		for _, sy in { -0.5, 0.5 } do
			for _, sz in { -0.5, 0.5 } do
				local corner: Vector3 = (cf:PointToWorldSpace(Vector3.new(size.X * sx, size.Y * sy, size.Z * sz)))
				local view = camera:WorldToViewportPoint(corner)
				if view.Z <= 0 then
					return nil, nil, nil
				end
				local vx: number, vy: number = view.X, view.Y
				minX = math.min(minX, vx)
				minY = math.min(minY, vy)
				maxX = math.max(maxX, vx)
				maxY = math.max(maxY, vy)
			end
		end
	end
	local look = camera.CFrame.LookVector
	local depth = (cf.Position - camera.CFrame.Position):Dot(look)
	if depth <= 0 then
		return nil, nil, nil
	end
	local studsPerPixel = 2 * depth * math.tan(math.rad(camera.FieldOfView) / 2) / camera.ViewportSize.Y
	local ray = camera:ViewportPointToRay((minX + maxX) / 2, (minY + maxY) / 2)
	local along = ray.Direction:Dot(look)
	if along <= 0 then
		return nil, nil, nil
	end
	return ray.Origin + ray.Direction * (depth / along), (maxX - minX) * studsPerPixel, (maxY - minY) * studsPerPixel
end

local function showCorners(object: Instance?, point: Vector3, pulse: boolean, perimeter: boolean)
	local anchor = anchorPart("TargetAnchor")
	if anchor == nil then
		return
	end
	local cf: CFrame?, size: Vector3? = nil, nil
	if object then
		cf, size = boxOf(object)
	end
	-- L-883 (3) : sur la plaque, les coins se posent sur son périmètre à l'écran (la boîte d'un objet à plat, vue de biais).
	local edgeAt: Vector3?, edgeW: number?, edgeH: number? = nil, nil, nil
	if perimeter and cf and size then
		edgeAt, edgeW, edgeH = perimeterOf(cf, size)
	end
	if cf == nil or size == nil then
		cf, size = CFrame.new(point + Vector3.new(0, POINT_BOX.Y / 2, 0)), POINT_BOX
	end
	local box = size :: Vector3
	anchor.CFrame = CFrame.new(edgeAt or (cf :: CFrame).Position)
	local existing = Corners.Gui
	local billboard: BillboardGui
	if existing == nil or existing.Parent == nil then
		local made = assetBillboard(TARGET_BB)
		Corners.Fallback = made == nil
		if made == nil then
			FallbackSignal.Report("TutorialTarget", "billboard absent (ou pas un BillboardGui)", `ReplicatedStorage.Assets.UI.{TARGET_BB}`)
		end
		billboard = if made then made else makeCorners()
		billboard.AlwaysOnTop = true
		billboard.ResetOnSpawn = false
		billboard.Parent = playerGui()
		Corners.Gui = billboard
	else
		billboard = existing
	end
	local breathe = if pulse and not reducedMotion() then 1 + 0.08 * math.sin(os.clock() * 2 * math.pi / 0.8) else 1
	local width = (math.max(box.X, box.Z) + CORNER_MARGIN * 2) * breathe
	local height = (box.Y + CORNER_MARGIN * 2) * breathe
	if edgeW and edgeH then
		width, height = edgeW * breathe, edgeH * breathe
	end
	billboard.Size = UDim2.fromScale(width, height)
	if billboard.Adornee ~= anchor then
		billboard.Adornee = anchor
	end
	if not billboard.Enabled then
		billboard.Enabled = true
	end
	Corners.Shown = true
end

-- Transparence d'une image (0 = celle posée par Clément, 1 = invisible) : sa valeur d'origine est gardée au premier appel.
local imageBase: { [Instance]: number } = setmetatable({}, { __mode = "k" }) :: any
local function setImageFade(object: GuiObject?, share: number)
	if object == nil or not (object:IsA("ImageLabel") or object:IsA("ImageButton")) then
		return
	end
	local image = object :: any
	local base = imageBase[object]
	if base == nil then
		base = image.ImageTransparency :: number
		imageBase[object] = base
	end
	local value = base + (1 - base) * math.clamp(share, 0, 1)
	if math.abs(image.ImageTransparency - value) > 0.001 then
		image.ImageTransparency = value
	end
end

-- L-883 (2) : BB_TutorialLock de Clément (LockIcon : cadenas fermé, TimerLabel : secondes dessous ; aucun repli, le temps est
-- déjà sur l'objet, BB_AntiTheft). Le cadenas ouvert : LockOpenIcon s'il le livre, sinon une copie de LockIcon dans la copie
-- du joueur, avec l'image LockOpen (V4.LockOpenImage), cachée jusqu'à l'ouverture.
local lock: BillboardGui? = nil
local lockFull = false -- le dernier cadenas montré était complet (pas seulement ses secondes) : il pourra s'ouvrir
local lockOpenAt: number? = nil -- os.clock() de la fin de l'antivol (cadenas qui s'ouvre), nil : rien
local function hideLock()
	if lock and lock.Enabled then
		lock.Enabled = false
	end
	lockFull = false
	lockOpenAt = nil
end

local function lockOpenIcon(billboard: BillboardGui): GuiObject?
	local found = asGui(Find.path(billboard, "LockOpenIcon"))
	if found then
		return found
	end
	local closed = Find.path(billboard, "LockIcon")
	if closed == nil or not closed:IsA("ImageLabel") then
		return nil
	end
	local copy = (closed :: ImageLabel):Clone()
	copy.Name = "LockOpenIcon"
	copy.Image = V4.LockOpenImage
	copy.Visible = false
	copy.Parent = closed.Parent
	return copy
end

-- Antivol en cours : `seconds` restantes ; badge : le badge d'antivol du jeu se voit déjà sur l'objet (secondes seules).
local function updateLock(object: Instance, seconds: number, badge: boolean)
	local existing = lock
	local billboard: BillboardGui
	if existing == nil or existing.Parent == nil then
		local made = assetBillboard(LOCK_BB)
		if made == nil then
			lockFull = false
			return
		end
		billboard = made
		billboard.ResetOnSpawn = false
		billboard.Parent = playerGui()
		lock = billboard
		lockOpenIcon(billboard)
	else
		billboard = existing
	end
	local anchor = anchorPart("LockAnchor")
	local cf, size = boxOf(object)
	if anchor == nil or cf == nil or size == nil then
		return
	end
	-- Sur le haut de l'objet : l'écart (secondes à 12 px de l'objet) est celui du billboard de Clément (StudsOffset).
	anchor.CFrame = CFrame.new(cf.Position + Vector3.new(0, size.Y / 2, 0))
	billboard.Adornee = anchor
	local closed = asGui(Find.path(billboard, "LockIcon"))
	setVisible(closed, not badge)
	setImageFade(closed, 0)
	setVisible(asGui(Find.path(billboard, "LockOpenIcon")), false)
	local timer = asLabel(Find.path(billboard, "TimerLabel"))
	if timer then
		local text = `{math.ceil(seconds)}s`
		if timer.Text ~= text then
			timer.Text = text
		end
		setVisible(timer, true)
	end
	lockFull = not badge and closed ~= nil
	lockOpenAt = nil
	if not billboard.Enabled then
		billboard.Enabled = true
	end
end

-- Fin de l'antivol (à chaque image) : le cadenas fermé passe à LockOpen en V4.LockOpenTurn s, le vert tient V4.LockOpenHold s,
-- puis tout part (mouvements réduits : le cadenas ouvert tout de suite).
local function animateLock(clock: number, still: boolean)
	local at = lockOpenAt
	local billboard = lock
	if at == nil or billboard == nil then
		return
	end
	local since = clock - at
	if still then
		since = math.max(since, V4.LockOpenTurn)
	end
	local closedShare, openShare, shown = TutorialV4.LockOpen(since)
	if not shown then
		hideLock()
		return
	end
	local closed = asGui(Find.path(billboard, "LockIcon"))
	local open = asGui(Find.path(billboard, "LockOpenIcon"))
	setVisible(closed, closedShare < 1)
	setImageFade(closed, closedShare)
	setVisible(open, true)
	setImageFade(open, openShare)
	local timer = asLabel(Find.path(billboard, "TimerLabel"))
	if timer and timer.Text ~= "" then
		timer.Text = ""
	end
end

-- C (L-883) : le badge d'antivol du jeu (FX_AntiTheft : badge ou chaînes et cadenas, UnboxController) se voit sur l'objet.
local function badgeShown(object: Instance?): boolean
	local unbox = sibling("UnboxController")
	if object == nil or unbox == nil or type(unbox.GetFloorView) ~= "function" then
		return false
	end
	local ok, view = pcall(unbox.GetFloorView, object)
	return ok and type(view) == "table" and view.Chains == true
end

-- Jauge vers l'arme sur BB_TutorialGoal de Clément (Assets/UI) ; false s'il n'est pas livré (le repli montre la sienne).
local goalBoard: BillboardGui? = nil
local function updateGoalBoard(wanted: boolean, at: Vector3?, cash: number, price: number, progress: number?, toolName: string): boolean
	local existing = goalBoard
	local board: BillboardGui
	if existing == nil or existing.Parent == nil then
		if not wanted then
			return false
		end
		local made = assetBillboard(GOAL_BB)
		if made == nil then
			return false
		end
		board = made
		board.AlwaysOnTop = true
		board.ResetOnSpawn = false
		board.Parent = playerGui()
		goalBoard = board
	else
		board = existing
	end
	local anchor = anchorPart("GoalAnchor")
	if not wanted or at == nil or anchor == nil then
		if board.Enabled then
			board.Enabled = false
		end
		return true
	end
	anchor.CFrame = CFrame.new(at)
	board.Adornee = anchor
	local amount = asLabel(Find.path(board, "AmountLabel"))
	if amount then
		local text = `<font color="{CASH_GREEN}">${math.floor(cash)}</font> / ${math.floor(price)}`
		if amount.Text ~= text then
			amount.Text = text
		end
	end
	local fill = asGui(Find.path(board, "ProgressBar.Fill"))
	setFillOf(fill, progress)
	local nextLabel = asLabel(Find.path(board, "NextLabel"))
	if nextLabel then
		local text = TutorialV4.Fill(V4.Subs.Next, { tool = toolName })
		if nextLabel.Text ~= text then
			nextLabel.Text = text
		end
	end
	if not board.Enabled then
		board.Enabled = true
	end
	return true
end

local shopSign: BillboardGui? = nil
local function updateShopSign(wanted: boolean)
	local plot = if wanted then myPlot() else nil
	local door = if plot then plot:FindFirstChild(PLOT_DOOR, true) else nil
	local anchorObject = door or (if plot then Find.path(plot, SPAWN_POINT) else nil) or plot
	if anchorObject == nil then
		if shopSign and shopSign.Enabled then
			shopSign.Enabled = false
		end
		return
	end
	local current = shopSign
	if current == nil or current.Parent == nil then
		local sign: BillboardGui
		local made = assetBillboard(SHOP_BB)
		if made then
			sign = made
		else
			FallbackSignal.Report("YourShop", "billboard absent (ou pas un BillboardGui)", `ReplicatedStorage.Assets.UI.{SHOP_BB}`)
			sign = Instance.new("BillboardGui")
			sign.Name = "YourShopV0"
			sign.Size = UDim2.fromScale(10, 2.5)
			sign.StudsOffsetWorldSpace = Vector3.new(0, 9, 0)
			local fallbackTitle = textLabel("Title", sign, UDim2.fromScale(0.5, 0), UDim2.fromScale(1, 1), true)
			fallbackTitle.TextColor3 = GOLD
		end
		sign.AlwaysOnTop = true
		sign.ResetOnSpawn = false
		local title = asLabel(Find.path(sign, "Title"))
		if title and title.Text == "" then
			title.Text = "YOUR SHOP"
		end
		sign.Parent = playerGui()
		shopSign = sign
		current = sign
	end
	local sign = current :: BillboardGui
	local anchor = anchorPart("ShopAnchor")
	local position = centerOf(anchorObject :: Instance)
		or (if (anchorObject :: Instance):IsA("Attachment") then ((anchorObject :: Instance) :: any).WorldPosition else nil)
	if anchor == nil or position == nil then
		return
	end
	anchor.CFrame = CFrame.new(position)
	sign.Adornee = anchor
	sign.Enabled = true
end

------------------------------------------------------------------------------
-- Tranche 2 : manette, lampe, futur présentoir, vignette, maintien
------------------------------------------------------------------------------

-- Manette : (bouton qui active l'outil, case suivante de la barre, pose), lus sur la manette branchée. Cases et pose : seulement
-- avec Features.Gamepad (Config/Gamepad, sinon nil : aucun geste écrit) ; l'outil s'active toujours par ButtonR2 (Roblox).
local function padKeys(): (string?, string?, string?)
	local okHit, hit = pcall(GamepadShared.KeyText, Enum.KeyCode.ButtonR2)
	local okPad, pad = pcall(GamepadShared.Config)
	local hitKey = if okHit and type(hit) == "string" then hit else nil
	if not okPad or type(pad) ~= "table" then
		return hitKey, nil, nil
	end
	local okNext, nextKey = pcall(GamepadShared.KeyText, pad.HotbarNext)
	local okPlace, placeKey = pcall(GamepadShared.KeyText, pad.Place)
	return hitKey, if okNext and type(nextKey) == "string" then nextKey else nil, if okPlace and type(placeKey) == "string" then placeKey else nil
end

-- Lampe (décision 11, section 09) : magasin PNJ où se tient le joueur (volume Bounds), sa pièce Bounds.
local function storeBoundsAt(position: Vector3): BasePart?
	for _, store in CollectionService:GetTagged(STORE_TAG) do
		local bounds = store:FindFirstChild(BOUNDS) or Find.path(store, BOUNDS)
		if bounds and bounds:IsA("BasePart") and distanceToBox((bounds :: BasePart).CFrame, (bounds :: BasePart).Size, position) <= 0 then
			return bounds :: BasePart
		end
	end
	return nil
end

type Lamp = { eye: Vector3, look: Vector3 }

-- Les lampes des vigiles de jour (tag de WitnessGauge, HumanoidRootPart) assez proches pour compter, et leurs modèles.
local function lampsNear(position: Vector3, reach: number): ({ Lamp }, { Instance })
	local lamps: { Lamp } = {}
	local models: { Instance } = {}
	for _, tagged in CollectionService:GetTagged(WitnessGauge.GuardTag) do
		local root = if tagged:IsA("Model") and tagged:IsDescendantOf(Workspace) then tagged:FindFirstChild("HumanoidRootPart") else nil
		if root and root:IsA("BasePart") then
			table.insert(models, tagged)
			local eye = GuardLightCone.Origin(root :: BasePart)
			if (eye - position).Magnitude <= reach then
				table.insert(lamps, { eye = eye, look = (root :: BasePart).CFrame.LookVector })
			end
		end
	end
	return lamps, models
end

local shelterPoint: Vector3? = nil
local shelterAt = -math.huge
local shelterNone = false

-- Point au sol hors lumière le plus proche, atteignable (voir l'en-tête) ; kept : le point d'avant, gardé s'il l'est encore
-- (la flèche ne saute pas d'un point à l'autre) ; nil : aucun point fiable.
local function findShelter(root: BasePart, kept: Vector3?): Vector3?
	local bounds = storeBoundsAt(root.Position)
	if bounds == nil then
		return nil
	end
	local alert = Guards.Alert
	local match = Guards.ConeMatch
	local margin = (if type(match) == "table" and type(match.BodyMargin) == "number" then match.BodyMargin else 1) + V4.ShelterMargin
	local reachMargin = if type(match) == "table" and type(match.RangeMargin) == "number" then match.RangeMargin else 0
	local farthest = V4.ShelterRadii[#V4.ShelterRadii] or 0
	local lamps, guardModels = lampsNear(root.Position, alert.Range + margin + reachMargin + farthest)
	local threeD = GuardLightCone.ThreeD() == true
	-- Ni le joueur, ni les vigiles, ni les repères du tuto ne cachent ou ne bloquent (comme les rayons de GuardService).
	local flat: { Instance } = table.clone(guardModels)
	local character = localPlayer.Character
	if character then
		table.insert(flat, character)
	end
	local own = worldFolder()
	if own then
		table.insert(flat, own)
	end
	local rays = RaycastParams.new()
	rays.FilterType = Enum.RaycastFilterType.Exclude
	rays.FilterDescendantsInstances = flat
	rays.RespectCanCollide = true
	rays.IgnoreWater = true
	local overlap = OverlapParams.new()
	overlap.FilterType = Enum.RaycastFilterType.Exclude
	overlap.FilterDescendantsInstances = flat
	overlap.RespectCanCollide = true
	local y = root.Position.Y
	local function blocked(from: Vector3, to: Vector3): boolean
		return Workspace:Raycast(from, to - from, rays) ~= nil
	end
	-- Éclairé : dans le cône d'une lampe (marge du corps comprise) et vu par un des rayons du serveur (torse, genou, tête).
	local function lit(x: number, z: number): boolean
		local body = Vector3.new(x, y, z)
		for _, lamp in lamps do
			local inside = GuardLightCone.Touch(lamp.look, body - lamp.eye, threeD, margin, reachMargin)
			if inside then
				for _, h in { 0, -1.5, 1.5 } do
					if not blocked(lamp.eye, body + Vector3.new(0, h, 0)) then
						return true
					end
				end
			end
		end
		return false
	end
	local half = bounds.Size / 2
	local function allowed(x: number, z: number): boolean
		local p = bounds.CFrame:PointToObjectSpace(Vector3.new(x, bounds.Position.Y, z))
		if math.abs(p.X) > half.X - V4.ShelterWall or math.abs(p.Z) > half.Z - V4.ShelterWall then
			return false
		end
		local body = Vector3.new(x, y, z)
		if blocked(root.Position, body) or blocked(root.Position - Vector3.new(0, 1.5, 0), body - Vector3.new(0, 1.5, 0)) then
			return false
		end
		if #Workspace:GetPartBoundsInBox(CFrame.new(x, y + 0.25, z), Vector3.new(2, 4, 2), overlap) > 0 then
			return false
		end
		return blocked(body, body - Vector3.new(0, 8, 0)) -- un sol sous le point
	end
	if kept and not lit(kept.X, kept.Z) and allowed(kept.X, kept.Z) then
		return kept
	end
	local sx, sz = TutorialV4.Shelter(root.Position.X, root.Position.Z, lit, allowed)
	if sx == nil or sz == nil then
		return nil
	end
	local hit = Workspace:Raycast(Vector3.new(sx, y, sz), Vector3.new(0, -8, 0), rays)
	return if hit then hit.Position else Vector3.new(sx, y - 3, sz)
end

-- Le point gardé tant qu'il reste hors lumière et atteignable ; cherché de nouveau au plus toutes les V4.ShelterRefresh s
-- (une seconde après un échec).
local function shelterFor(wanted: boolean, clock: number): Vector3?
	if not wanted then
		shelterPoint, shelterNone = nil, false
		return nil
	end
	local root = rootPart()
	if root == nil then
		return nil
	end
	local wait = if shelterNone then 1 else V4.ShelterRefresh
	if clock - shelterAt >= wait then
		shelterAt = clock
		local ok, point = pcall(findShelter, root, shelterPoint)
		local found: Vector3? = if ok then point else nil
		shelterPoint = found
		shelterNone = found == nil
	end
	return shelterPoint
end

local overrideSent: Vector3? = nil
local function sendTargetOverride(point: Vector3?)
	if point == overrideSent then
		return
	end
	overrideSent = point
	local controller = sibling("TutorialController")
	if controller and type(controller.SetTargetOverride) == "function" then
		pcall(controller.SetTargetOverride, point)
	end
end

-- Futur présentoir (décision 13) : le premier présentoir libre de sa boutique (même règle que TutorialService.freeSlotTarget).
local function nextSpot(): Vector3?
	local plot = myPlot()
	if plot == nil then
		return nil
	end
	local used: { [number]: boolean } = {}
	for _, display in CollectionService:GetTagged(DISPLAY_TAG) do
		local slot = display:GetAttribute("DisplaySlot")
		if display:GetAttribute("OwnerUserId") == localPlayer.UserId and type(slot) == "number" then
			used[slot] = true
		end
	end
	local unlocked = localPlayer:GetAttribute(SLOTS_ATTRIBUTE)
	local count = if type(unlocked) == "number" and unlocked >= 1 then math.floor(unlocked) else 1
	local index = 1
	for candidate = 1, count do
		if not used[candidate] then
			index = candidate
			break
		end
	end
	local slot = Find.path(plot, string.format(SLOT_FORMAT, index))
	return if slot then centerOf(slot) or (if slot:IsA("Attachment") then (slot :: Attachment).WorldPosition else nil) else nil
end

-- Coins gris et discrets (repli du code, aucun visuel de Clément) sur le futur présentoir, derrière le décor.
local spotMark: BillboardGui? = nil
local function updateNextSpot(point: Vector3?)
	local current = spotMark
	if point == nil then
		if current and current.Enabled then
			current.Enabled = false
		end
		return
	end
	if current == nil or current.Parent == nil then
		local made = makeCorners()
		made.Name = "TutorialNextSpotV0"
		for _, stroke in made:GetDescendants() do
			if stroke:IsA("Frame") and stroke.BackgroundTransparency < 1 then
				stroke.BackgroundColor3 = Color3.fromRGB(200, 200, 200)
				stroke.BackgroundTransparency = 0.55
			end
		end
		made.AlwaysOnTop = false
		made.ResetOnSpawn = false
		made.Size = UDim2.fromScale(POINT_BOX.X, POINT_BOX.Y)
		made.Parent = playerGui()
		spotMark = made
		current = made
	end
	local mark = current :: BillboardGui
	local anchor = anchorPart("SpotAnchor")
	if anchor == nil then
		return
	end
	anchor.CFrame = CFrame.new(point + Vector3.new(0, POINT_BOX.Y / 2, 0))
	if mark.Adornee ~= anchor then
		mark.Adornee = anchor
	end
	if not mark.Enabled then
		mark.Enabled = true
	end
end

-- ITEM SECURED (décision 5) : la vignette vole de l'objet porté (au-dessus de la tête) à sa case ou au sac.
local flyGui: ScreenGui? = nil
local function flyScreen(): ScreenGui?
	local gui = playerGui()
	if gui == nil then
		return nil
	end
	local current = flyGui
	if current == nil or current.Parent ~= gui then
		local screen = Instance.new("ScreenGui")
		screen.Name = FLY_SCREEN
		screen.ResetOnSpawn = false
		screen.DisplayOrder = 7
		screen.Parent = gui
		flyGui = screen
		current = screen
	end
	return current
end

local function screenPoint(object: GuiObject, screen: ScreenGui): Vector2
	local center = object.AbsolutePosition + object.AbsoluteSize / 2
	local holder = object:FindFirstAncestorWhichIsA("ScreenGui")
	local ownInset = if holder then holder.IgnoreGuiInset else false
	if ownInset ~= screen.IgnoreGuiInset then
		local inset = GuiService:GetGuiInset()
		center += if ownInset then -inset else inset
	end
	return center
end

local function startFly(image: string?, destination: GuiObject): boolean
	local screen = flyScreen()
	local camera = Workspace.CurrentCamera
	local root = rootPart()
	if screen == nil or camera == nil or root == nil or screen.AbsoluteSize.X <= 0 or screen.AbsoluteSize.Y <= 0 then
		return false
	end
	local view = camera:WorldToViewportPoint(root.Position + Vector3.new(0, 4, 0))
	local inset = if screen.IgnoreGuiInset then Vector2.zero else GuiService:GetGuiInset()
	local from = if view.Z > 0 then Vector2.new(view.X, view.Y) - inset else screen.AbsoluteSize / 2
	local to = screenPoint(destination, screen)
	local size = screen.AbsoluteSize
	local icon: GuiObject
	local gesture = clementGesture
	local template = if gesture then asGui(Find.path(gesture.gui, "FlyIcon")) else nil
	if template and template:IsA("ImageLabel") then
		icon = template:Clone()
	else
		local made = Instance.new("ImageLabel")
		made.Name = "FlyIcon"
		made.Size = UDim2.fromScale(0.07, 0.07)
		made.BackgroundColor3 = GREY
		made.BackgroundTransparency = 0.2
		made.BorderSizePixel = 0
		made.ScaleType = Enum.ScaleType.Fit
		local ratio = Instance.new("UIAspectRatioConstraint")
		ratio.Parent = made
		icon = made
	end
	icon.AnchorPoint = Vector2.new(0.5, 0.5)
	if image and image ~= "" then
		(icon :: ImageLabel).Image = image
	end
	icon.Position = UDim2.fromScale(from.X / size.X, from.Y / size.Y)
	icon.Visible = true
	icon.Parent = screen
	local tween = TweenService:Create(icon, TweenInfo.new(V4.FlyTime, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
		Position = UDim2.fromScale(to.X / size.X, to.Y / size.Y),
	})
	tween.Completed:Connect(function()
		icon:Destroy()
	end)
	tween:Play()
	return true
end

-- Image de l'objet : celle de sa case (Icon, contrat de la barre), sinon ICON_<ItemId> (Contract/Icons).
local function itemImage(slot: GuiObject?, itemId: string?): string?
	local icon = if slot then Find.path(slot, "Icon") else nil
	if icon and (icon:IsA("ImageLabel") or icon:IsA("ImageButton")) and (icon :: any).Image ~= "" then
		return (icon :: any).Image
	end
	if itemId then
		local ok, texture = pcall(Icons.get, itemId)
		return if ok then texture else nil
	end
	return nil
end

-- HoldRing.Fill : progression du maintien (0 à 1), L-883 : départ à midi, sens horaire. Fill de Clément (ImageLabel, l'anneau
-- doré) : caché, et deux copies de son image dans la copie du joueur, chacune découpée par une moitié de l'anneau (droite :
-- 0 à 50 %, gauche : 50 à 100 %) et masquée par un UIGradient en marche nette tourné par TutorialV4.RingRotations ; sinon la
-- taille X d'un Frame (repli gris).
local Hold = { Prompt = nil :: ProximityPrompt?, Shown = -1, ReleasedAt = nil :: number?, From = 0 } -- ReleasedAt : os.clock() du relâchement avant la fin ; From : remplissage montré au relâchement
type Sweep = { fill: GuiObject, right: UIGradient, left: UIGradient }
local sweep: Sweep? = nil

local function sweepOf(fill: GuiObject): Sweep?
	local current = sweep
	if current and current.fill == fill and current.right.Parent ~= nil and current.left.Parent ~= nil then
		return current
	end
	local parent = fill.Parent
	if parent == nil then
		return nil
	end
	local holder = Instance.new("Frame")
	holder.Name = "FillSweep"
	holder.AnchorPoint = fill.AnchorPoint
	holder.Position = fill.Position
	holder.Size = fill.Size
	holder.BackgroundTransparency = 1
	holder.BorderSizePixel = 0
	holder.ZIndex = fill.ZIndex
	holder.Active = false
	local mask = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1),
		NumberSequenceKeypoint.new(0.5, 1),
		NumberSequenceKeypoint.new(0.501, 0),
		NumberSequenceKeypoint.new(1, 0),
	})
	local gradients: { UIGradient } = {}
	for index, side in { "Right", "Left" } do
		local clip = Instance.new("Frame")
		clip.Name = "Half" .. side
		clip.BackgroundTransparency = 1
		clip.BorderSizePixel = 0
		clip.ClipsDescendants = true
		clip.Size = UDim2.fromScale(0.5, 1)
		clip.Position = UDim2.fromScale(if index == 1 then 0.5 else 0, 0)
		clip.ZIndex = fill.ZIndex
		clip.Parent = holder
		local copy = fill:Clone()
		copy.Name = "Sweep"
		copy.AnchorPoint = Vector2.zero
		copy.Size = UDim2.fromScale(2, 1)
		copy.Position = UDim2.fromScale(if index == 1 then -1 else 0, 0)
		copy.Visible = true
		for _, child in copy:GetChildren() do
			if child:IsA("UIGradient") then
				child:Destroy()
			end
		end
		local gradient = Instance.new("UIGradient")
		gradient.Transparency = mask
		gradient.Parent = copy
		copy.Parent = clip
		table.insert(gradients, gradient)
	end
	holder.Parent = parent
	fill.Visible = false
	local made: Sweep = { fill = fill, right = gradients[1], left = gradients[2] }
	sweep = made
	return made
end

local function setHoldFill(progress: number)
	local gesture = clementGesture or fallbackGesture
	local ring = if gesture then gesture.demos.HoldRing else nil
	local fill = if ring then asGui(ring:FindFirstChild("Fill")) else nil
	if fill == nil then
		return
	end
	local p = math.clamp(progress, 0, 1)
	if math.abs(p - Hold.Shown) < 0.005 then
		return
	end
	Hold.Shown = p
	if fill:IsA("Frame") then
		setFillOf(fill, p)
		return
	end
	local made = sweepOf(fill)
	if made then
		local right, left = TutorialV4.RingRotations(p)
		made.right.Rotation = right
		made.left.Rotation = left
	end
end

local function holdProgress(): number
	local prompt, began = Hold.Prompt, holdBegan
	if prompt == nil or began == nil or prompt.HoldDuration <= 0 then
		return 0
	end
	return (os.clock() - began) / prompt.HoldDuration
end

------------------------------------------------------------------------------
-- Boucle
------------------------------------------------------------------------------

-- L-883 (6) : CheckIcon montré seulement s'il a une image (la coche est retirée de la maquette) ; le repli gris garde la sienne.
local function checkShowable(objective: Objective): boolean
	local check = objective.check
	if check == nil then
		return false
	end
	if check:IsA("ImageLabel") or check:IsA("ImageButton") then
		return (check :: any).Image ~= ""
	end
	return objective.fallback
end

-- Le dessus de l'objet (centre de sa boîte, en haut), sinon le point.
local function topOf(object: Instance, point: Vector3?): Vector3?
	local cf, size = boxOf(object)
	if cf and size then
		return cf.Position + Vector3.new(0, size.Y / 2, 0)
	end
	return point
end

-- L-883 (1) : la cible du monde à l'écran (centre de sa boîte, sinon le point), en px de l'écran `screen` ; nil hors du champ.
local function worldOnScreen(object: Instance?, point: Vector3?, screen: ScreenGui): Vector2?
	local camera = Workspace.CurrentCamera
	local at: Vector3? = point
	if object then
		local cf = boxOf(object)
		if cf then
			at = cf.Position
		end
	end
	if camera == nil or at == nil then
		return nil
	end
	local view, visible = camera:WorldToViewportPoint(at :: Vector3)
	if not visible or view.Z <= 0 then
		return nil
	end
	local inset = if screen.IgnoreGuiInset then Vector2.zero else GuiService:GetGuiInset()
	return Vector2.new(view.X, view.Y) - inset
end

-- L-893 (v5.1) : la boîte de la cible à l'écran (px de la vue) : X = gauche, Y = haut, Z = droite, W = bas ; la boîte de
-- l'objet, sinon celle de V2.PointSize autour du point ; nil si un coin est derrière la caméra.
local function screenBox(object: Instance?, point: Vector3, camera: Camera): { X: number, Y: number, Z: number, W: number }?
	local cf: CFrame?, size: Vector3? = nil, nil
	if object then
		cf, size = boxOf(object)
	end
	if cf == nil or size == nil then
		local box: Vector3 = Tutorial.V2.PointSize
		cf, size = CFrame.new(point + Vector3.new(0, box.Y / 2, 0)), box
	end
	local frame, extent = cf :: CFrame, size :: Vector3
	local minX: number, minY: number, maxX: number, maxY: number = math.huge, math.huge, -math.huge, -math.huge
	for _, sx in { -0.5, 0.5 } do
		for _, sy in { -0.5, 0.5 } do
			for _, sz in { -0.5, 0.5 } do
				local corner: Vector3 = (frame:PointToWorldSpace(Vector3.new(extent.X * sx, extent.Y * sy, extent.Z * sz)))
				local view = camera:WorldToViewportPoint(corner)
				if view.Z <= 0 then
					return nil
				end
				local vx: number, vy: number = view.X, view.Y
				minX = math.min(minX, vx)
				minY = math.min(minY, vy)
				maxX = math.max(maxX, vx)
				maxY = math.max(maxY, vy)
			end
		end
	end
	return { X = minX, Y = minY, Z = maxX, W = maxY }
end

-- L-893 (v5.1, b) : rotation à ajouter à EdgeArrow selon son image : UI_Tuto_ArrowRed (V4.ArrowRedImage, pointe vers le haut)
-- posée par le code : +90° ; sinon l'image de Clément d'avant (pointe vers la droite) : 0.
local function arrowTurn(edge: GuiObject): number
	local red = V4.ArrowRedImage
	if red == "" or not edge:IsA("ImageLabel") then
		return 0
	end
	local image = edge :: ImageLabel
	if image.Image ~= red then
		image.Image = red
	end
	return 90 -- aussi si Clément pose lui-même cette image sur EdgeArrow (même ID)
end

-- L-893 (v5.1, c) : (pied du joueur, bout de la ligne) : le bout est le bord de la cible le plus proche (sa boîte, à la
-- hauteur des pieds), sinon le point visé ramené au sol.
local function pathEnd(root: BasePart, object: Instance?, target: Vector3): (Vector3, Vector3)
	local character = localPlayer.Character
	local humanoid = if character then character:FindFirstChildOfClass("Humanoid") else nil
	local hip = if humanoid then humanoid.HipHeight else 2
	local feet = root.Position - Vector3.new(0, hip + root.Size.Y / 2, 0)
	local finish = Vector3.new(target.X, feet.Y, target.Z)
	local cf: CFrame?, size: Vector3? = nil, nil
	if object then
		cf, size = boxOf(object)
	end
	if cf and size then
		local p = cf:PointToObjectSpace(feet)
		local half = size / 2
		local edge: Vector3 = (cf:PointToWorldSpace(Vector3.new(math.clamp(p.X, -half.X, half.X), p.Y, math.clamp(p.Z, -half.Z, half.Z))))
		finish = Vector3.new(edge.X, feet.Y, edge.Z)
	end
	return feet, finish
end

-- L-893 (v5.1, c) : la ligne de chevrons au sol, en UI au-dessus du voile (UI_TutorialFocus, DisplayOrder 60) : l'image de
-- FX_Tutorial_Arrow (Beam de Clément, le chevron jaune B), sinon un repli doré ; tailles en Scale de l'écran.
local PATH_SCREEN = "TutorialPathV4"
local Path = { Gui = nil :: ScreenGui?, Marks = {} :: { ImageLabel }, Shown = 0 }
local function updatePath(feet: Vector3?, finish: Vector3?)
	local camera = Workspace.CurrentCamera
	local marks: { TutorialV4.PathMark } = {}
	if feet and finish and camera then
		local a = camera:WorldToViewportPoint(feet)
		local b = camera:WorldToViewportPoint(finish)
		if a.Z > 0 and b.Z > 0 then
			marks = TutorialV4.PathMarks(a.X, a.Y, b.X, b.Y, camera.ViewportSize.Y)
		end
	end
	local gui = playerGui()
	if #marks > 0 and gui and (Path.Gui == nil or (Path.Gui :: ScreenGui).Parent ~= gui) then
		local screen = Instance.new("ScreenGui")
		screen.Name = PATH_SCREEN
		screen.ResetOnSpawn = false
		screen.IgnoreGuiInset = true -- coordonnées de la vue (WorldToViewportPoint)
		screen.DisplayOrder = 61
		screen.Parent = gui
		Path.Gui = screen
		Path.Marks = {}
		local assets = ReplicatedStorage:FindFirstChild("Assets")
		local fx = if assets then assets:FindFirstChild("FX") else nil
		local beam = if fx then fx:FindFirstChild(Tutorial.ArrowAsset, true) else nil
		local texture = if beam and beam:IsA("Beam") then (beam :: Beam).Texture else ""
		for index = 1, V4.PathCount do
			local mark = Instance.new("ImageLabel")
			mark.Name = `PathMark_{index}`
			mark.AnchorPoint = Vector2.new(0.5, 0.5)
			mark.BackgroundTransparency = if texture ~= "" then 1 else 0
			mark.BackgroundColor3 = GOLD
			mark.BorderSizePixel = 0
			mark.Image = texture
			mark.ScaleType = Enum.ScaleType.Stretch
			mark.Active = false
			mark.Visible = false
			mark.Parent = screen
			table.insert(Path.Marks, mark)
		end
	end
	local view = if camera then camera.ViewportSize else Vector2.new(1, 1)
	for index, mark in Path.Marks do
		local entry = marks[index]
		setVisible(mark, entry ~= nil and view.X > 0 and view.Y > 0)
		if entry and view.X > 0 and view.Y > 0 then
			mark.Position = UDim2.fromScale(entry.x / view.X, entry.y / view.Y)
			mark.Size = UDim2.fromScale(entry.size / view.X, entry.size * V4.PathFlat / view.Y)
			mark.Rotation = entry.angle + 90 -- l'image pointe vers le haut
		end
	end
	Path.Shown = #marks
end

------------------------------------------------------------------------------
-- L-905, correctif du 14/12 soir (Features.TutorialV5Fix ; Config/Tutorial.V5.Ground, Arrow3D ; TUT-002 v6) : chevrons jaunes
-- au sol et flèche rouge du monde, copies des modèles validés de Clément dans le dossier de la caméra (rien n'est répliqué),
-- posées à chaque image (animate). Modèle absent : rien ici, la ligne d'écran et la flèche sur la cible d'avant restent.
------------------------------------------------------------------------------

local GROUND = Tutorial.V5.Ground
local ARROW3D = Tutorial.V5.Arrow3D

local function fxAsset(name: string): Instance?
	local assets = ReplicatedStorage:FindFirstChild("Assets")
	local fx = if assets then assets:FindFirstChild("FX") else nil
	return if fx then fx:FindFirstChild(name, true) else nil
end

-- Distances au joueur (studs) des pointes des chevrons, pour une cible à `distance` studs (TUT-002 : « plus gros, plus serrés »).
-- L-934, L-932 (c) (near : tuto v7) : plus de chevron sous les pieds : quand le dernier ne tiendrait pas à Lead studs du
-- joueur (cible à moins de Lead + EndGap studs), aucun.
local function groundLayout(distance: number, spec: any, near: boolean?): { number }
	local count = math.clamp(math.floor((distance - spec.Lead - spec.EndGap) / spec.Spacing) + 1, 1, spec.Max)
	local limit = math.max(distance - spec.EndGap, 0)
	if near and limit < spec.Lead then
		return {}
	end
	local out: { number } = {}
	for i = 0, count - 1 do
		table.insert(out, math.min(spec.Lead + spec.Spacing * i, limit))
	end
	return out
end

-- Transparence de l'image du chevron `index` (0 : le plus proche du joueur) : la crête part du joueur vers la cible.
local function groundFade(index: number, clock: number, count: number, speed: number): number
	local phase = (clock * speed - index) % math.max(count, 6)
	local clarity = math.clamp(1 - phase / 2, 0, 1)
	return 0.5 - 0.5 * clarity
end

type Chevron = { model: Instance, image: GuiObject?, shown: boolean }
local chevrons: { Chevron } = {}
local chevronSource: Instance? = nil -- le Chevron du modèle de Clément copié dans `chevrons`
-- posés par refresh (consigne de déplacement, loin de la cible ; source : le modèle de Clément, cherché à 10 Hz) :
type Wanted3d = { target: Vector3, object: Instance?, source: Instance, v7: boolean? } -- v7 : L-934 (rien sous les pieds)
local Arrow3d = { GroundWanted = nil :: Wanted3d?, GroundCount = 0, Clone = nil :: Instance?, Anchor = nil :: BasePart?, Source = nil :: Instance?, Wanted = nil :: Wanted3d?, Shown = false }
local groundRays = RaycastParams.new()
groundRays.FilterType = Enum.RaycastFilterType.Exclude
groundRays.RespectCanCollide = true -- le sol, pas les volumes invisibles (Bounds) ni le petit décor

local function moveTo(object: Instance, cf: CFrame)
	if object:IsA("Model") then
		(object :: Model):PivotTo(cf)
	elseif object:IsA("BasePart") then
		(object :: BasePart).CFrame = cf
	end
end

local function hide3d()
	for _, chevron in chevrons do
		if chevron.shown then
			chevron.shown = false
			chevron.model.Parent = nil
		end
	end
	Arrow3d.GroundCount = 0
	if Arrow3d.Clone and Arrow3d.Shown then
		Arrow3d.Clone.Parent = nil
	end
	Arrow3d.Shown = false
end

local function placeGround(clock: number, still: boolean)
	local wanted = Arrow3d.GroundWanted
	local root = rootPart()
	local source = if wanted then wanted.source else nil
	local template = if source then (source:FindFirstChild("Chevron") or source) else nil
	local parent = if template then worldFolder() else nil
	local tips: { number } = {}
	local feet, dir = Vector3.zero, Vector3.zero
	if wanted and root and template and parent then
		local a, b = pathEnd(root, wanted.object, wanted.target)
		local flat = Vector3.new(b.X - a.X, 0, b.Z - a.Z)
		if flat.Magnitude > 0.1 then
			feet, dir = a, flat.Unit
			tips = groundLayout(flat.Magnitude, GROUND, wanted.v7)
		end
	end
	if template ~= nil and template ~= chevronSource then
		for _, chevron in chevrons do
			chevron.model:Destroy() -- modèle de Clément remplacé : nouvelles copies
		end
		chevrons, chevronSource = {}, template
	end
	while template and #chevrons < #tips do
		local copy = (template :: Instance):Clone()
		local image = copy:FindFirstChild("Arrow", true)
		table.insert(chevrons, { model = copy, image = if image and image:IsA("GuiObject") then image :: GuiObject else nil, shown = false })
	end
	if #tips > 0 and parent then
		local filter: { Instance } = { parent :: Instance }
		for _, player in Players:GetPlayers() do
			if player.Character then
				table.insert(filter, player.Character :: Model)
			end
		end
		groundRays.FilterDescendantsInstances = filter
	end
	local count = 0
	for index, chevron in chevrons do
		local tip = tips[index]
		local hit: RaycastResult? = nil
		if tip ~= nil then
			local point = feet + dir * tip
			hit = Workspace:Raycast(point + Vector3.new(0, GROUND.RayUp, 0), Vector3.new(0, -GROUND.RayDown, 0), groundRays)
		end
		if hit then
			local at = hit.Position + hit.Normal * GROUND.Lift - dir * GROUND.TipOffset -- la pointe du dessin sur le point voulu
			moveTo(chevron.model, CFrame.lookAt(at, at + dir, hit.Normal))
			local image = chevron.image
			if image and (image:IsA("ImageLabel") or image:IsA("ImageButton")) then
				(image :: any).ImageTransparency = if still then 0 else groundFade(index - 1, clock, #tips, GROUND.WaveSpeed)
			end
			if not chevron.shown then
				chevron.shown = true
				chevron.model.Parent = parent
			end
			count += 1
		elseif chevron.shown then
			chevron.shown = false
			chevron.model.Parent = nil
		end
	end
	Arrow3d.GroundCount = count
end

local function placeArrow3d(clock: number, still: boolean)
	local wanted = Arrow3d.Wanted
	local source = if wanted then wanted.source else nil
	local parent = if source then worldFolder() else nil
	if source ~= nil and source ~= Arrow3d.Source then
		if Arrow3d.Clone then
			Arrow3d.Clone:Destroy()
		end
		local copy = (source :: Instance):Clone()
		local anchor = if copy:IsA("BasePart") then copy else copy:FindFirstChild("Anchor", true)
		Arrow3d.Clone, Arrow3d.Source = copy, source
		Arrow3d.Anchor = if anchor and anchor:IsA("BasePart") then anchor :: BasePart else nil
		Arrow3d.Shown = false
	end
	if wanted == nil or parent == nil or Arrow3d.Clone == nil or Arrow3d.Anchor == nil then
		if Arrow3d.Clone and Arrow3d.Shown then
			Arrow3d.Clone.Parent = nil
		end
		Arrow3d.Shown = false
		return
	end
	local top: Vector3 = wanted.target + Vector3.new(0, ARROW3D.PointHeight, 0)
	local object = wanted.object
	if object then
		local cf, size = boxOf(object)
		if cf and size then
			top = cf.Position + Vector3.new(0, size.Y / 2, 0)
		end
	end
	local bounce = if still then 0 else ARROW3D.Bounce * (0.5 + 0.5 * math.sin(2 * math.pi * clock / ARROW3D.Period))
	;(Arrow3d.Anchor :: BasePart).CFrame = CFrame.new(top + Vector3.new(0, ARROW3D.Hover + bounce, 0))
	if not Arrow3d.Shown then
		Arrow3d.Shown = true
		;(Arrow3d.Clone :: Instance).Parent = parent
	end
end

-- L-934 (tuto v7, Features.TutorialV7 ; Config/Tutorial.V7) : état du v7 en une seule table (le module est à la limite des 200
-- variables locales) : forme du masque posé, rang de la dernière consigne et coche en cours (texte gardé jusqu'à HoldUntil),
-- mise en main automatique, plaque du premier encaissement et « +$X » posé dessus.
local V7S = {
	MaskShape = "", -- "" : aucun masque ; "v5" : celui du correctif v5 ; "v7" / "v7bar" : le masque v7 (sans / avec la barre)
	-- Cantin (18/12, Features.TutoHotbarOnSafe) : "v7safe" : barre montrée, cases de V7.SafeBar.HideSlots cachées (la batte) ;
	-- SafeBar : interrupteur de la passe ; SafeBarSeen : barre déjà montrée depuis le début de ce tuto (rendue à l'étape 0).
	SafeBar = false,
	SafeBarSeen = false,
	Rank = nil :: number?,
	Step = 0,
	HoldUntil = 0,
	HoldText = "",
	HoldSub = nil :: string?,
	AutoAt = 0,
	PadAt = nil :: Vector3?,
	LastGain = nil :: any,
	BonusUntil = 0,
	BonusText = "",
	Format = nil :: any, -- Shared/Format, chargé au premier « +$X » (false : absent)
	Key = nil :: string?, -- consigne de la passe d'avant
	-- L-995 point 5 (Features.TutorialShort, tuto à 8 consignes) : interrupteur de la passe ; étape passée à cette passe (la coche
	-- seulement si la consigne change) ; début de l'étape 7 (secours du saut, Tutorial.Short.JumpDelay s après).
	Short = false,
	Passed = false,
	TrainDoneAt = nil :: number?,
	-- L-941 (a) : message du cadeau (indice TutorialGift) : pop déjà joué ; revenu de base de l'objet offert (nil : pas encore
	-- calculé, false : inconnu) ; RichText de SubLabel avant le message (nil : pas touché) ; Controllers/UI/Motion (chargé
	-- une fois, false : absent).
	GiftShown = false,
	GiftIncome = nil :: (number | boolean)?,
	SubRich = nil :: boolean?,
	-- Cantin (17/12) : RichText d'ObjectiveLabel avant le message du cadeau quand l'écran n'a pas de SubLabel (nil : pas touché).
	LabelRich = nil :: boolean?,
	-- L-1003 (Features.TutoRewardScreen) : Controllers/UI/TutoReward (chargé une fois, false : absent).
	-- RewardDone : écran du cadeau de la fin fermé, le HUD revient sans attendre la fin du tuto (setTutorialMask).
	Reward = nil :: any,
	RewardDone = false,
	BackGift = function() end, -- plus bas (Features.TutoGiftShown)
	Motion = (function(): any
		return false
	end) :: () -> any,
	-- Lot dix-minutes (22/12) : consigne d'après le tuto (V7S.After) : à l'écran ; clé en cours et depuis quand ; messages dits une
	-- fois (rang, secondes vues, dernière passe) ; dernier regard sur ce qui bloque et depuis quand la place est libre ; objet mis
	-- en main à cette approche.
	AfterState = nil :: string?, -- "Shown", "Wait" (demandée, pas encore à l'écran)
	ClearSince = 0,
	MaskHud = false,
	AfterKey = nil :: string?,
	AfterSince = 0,
	TellIndex = 0,
	TellSeen = 0,
	TellAt = 0,
	BlockedAt = 0,
	Blocked = false,
	HeldHere = false,
	-- L-1037 (V7S.WalkOff) : sur le tapis depuis quand ; arrêté de bouger depuis ; Shared/Net/Net, chargé au premier usage.
	MatAt = nil :: number?,
	MatStill = false,
	Net = nil :: any,
	-- L-1040 (Features.TutoWaitBar, V7S.Wait) : interrupteur de la passe ; UnlockAt lu sur l'objet au sol ; durée (la plus longue vue) ;
	-- « UNLOCKED! » depuis quand ; il était à l'écran à la passe d'avant ; barre déjà apparue ; phrase de la batte dans UI_Explain
	-- (nil : pas encore demandé).
	WaitOn = false,
	WaitAt = nil :: number?,
	WaitTotal = 0,
	WaitDoneAt = nil :: number?,
	WaitOpen = false,
	WaitPopped = false,
	BatCard = nil :: boolean?,
}

-- L-905 correctif (4) : pendant le tuto, ADMIN et les colonnes du HUD masqués (Controllers/UI/HudMask, Tutorial.V5.Mask).
-- L-934 (1, tuto v7) : shape "v7" : tout le HUD, les annonces, bandeaux, offres et pubs (Tutorial.V7.Mask.Screens) et la barre
-- d'objets ; "v7bar" : la même chose, barre d'objets montrée (la consigne éclaire une de ses cases).
local hudMask: any = nil -- false : module absent (banc)
local maskPushed = false
local function setTutorialMask(want: boolean, shape: string?)
	want = want and not V7S.RewardDone
	local wanted = if want then shape or "v5" else ""
	if want and shape and V7S.MaskHud then
		wanted ..= "+hud"
	end
	if wanted == V7S.MaskShape then
		return
	end
	if hudMask == nil then
		local ui = script.Parent:FindFirstChild("UI")
		local module = if ui then ui:FindFirstChild("HudMask") else nil
		local ok, result = false, nil
		if module and module:IsA("ModuleScript") then
			ok, result = pcall(require, module :: any)
		end
		hudMask = if ok and type(result) == "table" then result else false
	end
	maskPushed = want
	V7S.MaskShape = wanted
	if hudMask == false then
		return
	end
	local spec = Tutorial.V5.Mask
	if string.sub(wanted, -4) == "+hud" then
		-- Lot dix-minutes (9) : second vol, UI_HUD rendu sans ADMIN ni colonnes ; la barre du bas comme sans « +hud ».
		local screens: { string } = {}
		for _, name in Tutorial.V7.Mask.Screens do
			if name ~= spec.Screen then
				table.insert(screens, name)
			end
		end
		local parts: { [string]: { string } } = { [spec.Screen] = table.clone(spec.Hide) }
		if wanted == "v7safe+hud" then
			parts[Tutorial.V7.Mask.Hotbar] = table.clone(Tutorial.V7.SafeBar.HideSlots)
		elseif wanted == "v7+hud" then
			table.insert(screens, Tutorial.V7.Mask.Hotbar)
		end
		pcall(hudMask.Push, spec.Key, { HideScreens = screens, HideParts = parts })
	elseif wanted == "v7safe" then
		pcall(hudMask.Push, spec.Key, {
			HideScreens = table.clone(Tutorial.V7.Mask.Screens),
			HideParts = { [Tutorial.V7.Mask.Hotbar] = table.clone(Tutorial.V7.SafeBar.HideSlots) },
		})
	elseif wanted == "v7" or wanted == "v7bar" then
		local screens = table.clone(Tutorial.V7.Mask.Screens)
		if wanted == "v7" then
			table.insert(screens, Tutorial.V7.Mask.Hotbar)
		end
		pcall(hudMask.Push, spec.Key, { HideScreens = screens })
	elseif want then
		pcall(hudMask.Push, spec.Key, { HideScreens = {}, HideParts = { [spec.Screen] = spec.Hide } })
	else
		pcall(hudMask.Pop, spec.Key)
	end
end

local lastGuide: TutorialV4.Guide? = nil
local lastInput: string = "Keyboard"
local edgeShown = false
local targetArrowShown = false -- L-893 : EdgeArrow posée au-dessus de la cible à l'écran
local fallbackShown = false
local aidState = TutorialV4.AidNew(os.clock()) -- aide graduée (section 14 V2)
local aidBase = "" -- signature du progrès sans l'approche de la cible
local aidBest = math.huge -- distance à la cible la plus courte depuis ce progrès
local aidCloser = 0 -- AidCloser studs gagnés vers la cible : un progrès de plus
local aidLevel = 0
local pendingMiss: string? = nil -- erreur constatée depuis la dernière passe (appui, maintien, pose)
local lastMissAt: any = nil
local revalidateUntil = 0
local flyPending = false
local flyItemId: string? = nil -- l'objet sorti du colis (étape 3), pour sa vignette si sa case n'en a pas
local checkUntil = 0
local lastStep = 0
local lastHint: string? = nil
local wasCarrying = false
local securedUntil = 0
local batTipUntil = 0
local batTipDone = false

local function setText(label: TextLabel?, text: string?)
	if label == nil then
		return
	end
	local value = text or ""
	if label.Text ~= value then
		label.Text = value
	end
	local visible = value ~= ""
	if label.Visible ~= visible then
		label.Visible = visible
	end
end

-- L-883 (5) : transparence d'un texte (0 = celle de Clément, 1 = invisible), contour UIStroke compris ; valeurs d'origine
-- gardées au premier appel.
local textBase: { [Instance]: number } = setmetatable({}, { __mode = "k" }) :: any
local function setTextFade(label: TextLabel?, share: number)
	if label == nil then
		return
	end
	local list: { Instance } = label:GetChildren()
	table.insert(list, label)
	for _, object in list do
		local isLabel = object == label
		if isLabel or object:IsA("UIStroke") then
			local base = textBase[object]
			if base == nil then
				base = if isLabel then label.TextTransparency else (object :: UIStroke).Transparency
				textBase[object] = base
			end
			local value = base + (1 - base) * math.clamp(share, 0, 1)
			if isLabel then
				if math.abs(label.TextTransparency - value) > 0.001 then
					label.TextTransparency = value
				end
			elseif math.abs((object :: UIStroke).Transparency - value) > 0.001 then
				(object :: UIStroke).Transparency = value
			end
		end
	end
end

-- L-883 (5) : la consigne demandée (texte, ligne secondaire) et le début de son changement ; l'ancienne reste à l'écran le
-- temps de s'effacer (V4.TextOut), puis la nouvelle apparaît (V4.TextIn) ; jamais les deux ensemble.
local wantedText = ""
local wantedSub: string? = nil
local textChangedAt: number? = nil
local textSettled = false -- transition finie et appliquée : rien à refaire à chaque image

local function animateText(clock: number, still: boolean)
	local objective = clementObjective or fallbackObjective
	if objective == nil then
		return
	end
	local at = textChangedAt
	if at == nil or still then
		textChangedAt = nil
		setText(objective.label, wantedText)
		setText(objective.sub, wantedSub)
		if not textSettled then
			textSettled = true
			setTextFade(objective.label, 0)
			setTextFade(objective.sub, 0)
		end
		return
	end
	textSettled = false
	local which, share = TutorialV4.TextPhase(clock - at)
	if which == "new" then
		setText(objective.label, wantedText)
		setText(objective.sub, wantedSub)
		if share <= 0 then
			textChangedAt = nil
		end
	end
	setTextFade(objective.label, share)
	setTextFade(objective.sub, share)
end

-- Consigne voulue à cette passe : un texte nouveau lance la transition ; la ligne secondaire seule change tout de suite.
-- L-934 (4, tuto v7) : instant : le nouveau texte remplace l'ancien sans transition (décompte WAIT {n} SECONDS).
local function wantText(text: string, sub: string?, clock: number, instant: boolean?)
	if instant and text ~= wantedText then
		wantedText, wantedSub, textChangedAt = text, sub, nil
		textSettled = false
		return
	end
	if text ~= wantedText then
		wantedText, wantedSub = text, sub
		textChangedAt = clock
	elseif sub ~= wantedSub then
		wantedSub = sub
	end
end

-- L-883 (1) : démonstration en cours (refresh) et sa boucle (à chaque image) : l'élément montré, le point visé (parts de
-- l'écran du geste ; le bout du doigt de Hand, Cursor et HandClick y est par leur AnchorPoint), l'entrée, le début de la boucle.
-- Une seule table : le module est à la limite des 200 variables locales de Luau (banc prodmode, 15/12).
local Demo = { Name = nil :: string?, X = 0.5, Y = 0.55, Input = "Keyboard", Since = 0, Key = "" }

-- La main qui accompagne l'anneau avant l'appui : celle de l'entrée (aucune à la manette).
local function handFor(input: string): string?
	return if input == "Touch" then "Hand" elseif input == "Keyboard" then "Cursor" else nil
end

local function tapScale(object: GuiObject, scale: number)
	local current = object:FindFirstChild("TutorialTapScale")
	if current == nil then
		if math.abs(scale - 1) < 0.001 then
			return
		end
		local made = Instance.new("UIScale")
		made.Name = "TutorialTapScale"
		made.Parent = object
		current = made
	end
	local uiScale = current :: UIScale
	if math.abs(uiScale.Scale - scale) > 0.001 then
		uiScale.Scale = scale
	end
end

local function animateDemo(clock: number, still: boolean)
	local gesture = clementGesture or fallbackGesture
	if gesture == nil then
		return
	end
	local demo = Demo.Name
	local holding = demo == "HoldRing" and holdBegan ~= nil
	local handName = if demo == "Hand" or demo == "Cursor" then demo elseif demo == "HoldRing" then handFor(Demo.Input) else nil
	local depth, scale, contact = 0, 1, false
	if handName and not still and not holding then
		depth, scale, contact = TutorialV4.Tap(clock - Demo.Since, Demo.Input :: any)
	end
	-- Sur la caisse, la main s'efface dès l'appui (V4.HoldHandFade).
	local fade = 0
	if holding then
		fade = if still then 1 else TutorialV4.HoldHand(os.clock() - (holdBegan :: number))
	end
	local click: GuiObject? = gesture.demos.HandClick
	-- L-893 (v5.1) : sans marques, plus de HandClick (la main de repos suffit, plus de traits d'impact).
	local useClick = contact and click ~= nil and TutorialV4.On(Features, isDev, "TutorialV4Marks")
	for name, object in gesture.demos do
		local visible = false
		if name == "HandClick" then
			visible = useClick
		elseif name == handName then
			visible = not useClick and fade < 1
		elseif name == demo then
			visible = true
		end
		setVisible(object, visible)
	end
	local position = UDim2.new(Demo.X, 0, Demo.Y, depth)
	if demo == "Steps" and not still then
		position = UDim2.fromScale(Demo.X, Demo.Y - 0.015 * math.abs(math.sin(clock * math.pi / 0.6)))
	end
	if demo then
		local shown = gesture.demos[demo]
		if shown and demo ~= "Hand" and demo ~= "Cursor" then
			shown.Position = if demo == "Steps" then position else UDim2.fromScale(Demo.X, Demo.Y)
		end
	end
	for _, name in { handName or "", "HandClick" } do
		local object = gesture.demos[name]
		if object and handName then
			object.Position = UDim2.new(Demo.X, 0, Demo.Y, depth)
			tapScale(object, scale)
			setImageFade(object, fade)
		end
	end
	-- Anneau : la progression du maintien ; relâché avant la fin, retour à zéro en V4.RingReset s ; vide avant l'appui.
	local progress = if holding then holdProgress() else nil
	local released = Hold.ReleasedAt
	if released ~= nil and (still or os.clock() - released >= V4.RingReset) then
		Hold.ReleasedAt = nil
		released = nil
	end
	local shownFill = TutorialV4.RingShown(progress, if released then os.clock() - released else nil, Hold.From)
	if holding then
		Hold.From = shownFill
	end
	setHoldFill(shownFill)
end

local function setFill(fill: GuiObject?, ratio: number?)
	setFillOf(fill, ratio)
end

-- Son d'Assets/Sounds par Controllers/UI/Motion (absent : rien, les sons du jeu restent).
local motionApi: any = nil
-- L-941 (a) : le même module pour le pop du message du cadeau (dans V7S : refresh est à la limite de ses upvalues).
V7S.Motion = function(): any
	if motionApi == nil then
		motionApi = false
		local folderUi = script.Parent:FindFirstChild("UI")
		local module = if folderUi then folderUi:FindFirstChild("Motion") else nil
		if module and module:IsA("ModuleScript") then
			local ok, result = pcall(require, module :: any)
			motionApi = if ok and type(result) == "table" then result else false
		end
	end
	return motionApi
end
local function playSound(name: string): boolean
	local api = V7S.Motion()
	if api and type(api.TryPlaySound) == "function" then
		local ok, played = pcall(api.TryPlaySound, name)
		return ok and played == true -- L-934 (5) : le tic essaie le son suivant si celui-ci manque
	end
	return false
end
V7S.Tick = function()
	for _, name in Tutorial.V7.CheckSounds do
		if playSound(name) then
			break
		end
	end
end

-- L-1040 : UnlockAt (heure du serveur) de l'objet à soi posé au sol, le plus près de la cible ; nil : pas (encore) là.
V7S.FloorUnlockAt = function(target: Vector3?): number?
	local best: number, found: number? = math.huge, nil
	for _, item in CollectionService:GetTagged("FloorItem") do
		local at = item:GetAttribute("UnlockAt")
		if type(at) == "number" and item:GetAttribute("OwnerUserId") == localPlayer.UserId then
			local center = centerOf(item)
			local distance = if target and center then (center - target).Magnitude else 0
			if distance < best then
				best, found = distance, at
			end
		end
	end
	return found
end

-- L-1040 (Features.TutoWaitBar) : l'attente de l'antivol, à chaque passe : ce qui reste, sa durée (Need du serveur, ou le plus long
-- reste vu), puis « UNLOCKED! ». Affichage seulement : l'étape suivante vient toujours du serveur (indice TakeUnlocked).
V7S.Wait = function(ctx: TutorialV4.Context, target: Vector3?, clock: number)
	V7S.WaitOn = ctx.v7 == true and TutorialV4.On(Features, isDev, "TutoWaitBar")
	if V7S.WaitOn then
		local objective = resolveObjective(false)
		local sub = if objective then objective.sub else nil
		ctx.rich = sub ~= nil and sub.RichText and V7S.SubRich == nil -- SubRich : RichText posé le temps du message du cadeau
	end
	local waiting = ctx.hint == "WaitUnlock"
	if not V7S.WaitOn or not (waiting or (ctx.hint == "TakeUnlocked" and V7S.WaitAt ~= nil)) then
		V7S.WaitAt, V7S.WaitTotal, V7S.WaitDoneAt, V7S.WaitPopped = nil, 0, nil, false
		return
	end
	if waiting then
		local at: number? = V7S.FloorUnlockAt(target) or V7S.WaitAt
		V7S.WaitAt = at
		if at == nil then
			return -- objet pas encore là : le décompte du serveur seul, comme avant
		end
		local left = at - now()
		V7S.WaitTotal = math.max(V7S.WaitTotal, left, ctx.need or 0)
		if left > 0 then
			V7S.WaitDoneAt = nil
			ctx.waitLeft, ctx.waitTotal = left, V7S.WaitTotal
			return
		end
	end
	local since: number = V7S.WaitDoneAt or clock
	if V7S.WaitDoneAt == nil then
		V7S.WaitDoneAt = clock
		V7S.HoldUntil, checkUntil = 0, 0 -- pas de coche à ce passage, le cadenas ouvert dit déjà que c'est réussi
	end
	ctx.waitDone = waiting or clock - since < Tutorial.WaitBar.DoneTime
end

-- L-1040, à chaque image : la barre avance sans à-coups entre deux passes.
V7S.FillWait = function()
	local at, guide, objective = V7S.WaitAt, lastGuide, clementObjective or fallbackObjective
	if at and guide and guide.Padlock == "Closed" and objective then
		setFill(objective.fill, TutorialV4.WaitShare(at - now(), V7S.WaitTotal))
	end
end

-- L-1040 : cadenas de l'antivol au bout de la barre (jamais pour le tapis ni l'argent) ; la barre apparaît une fois par attente.
V7S.DrawWait = function(objective: Objective, padlock: string?, hidden: boolean)
	setVisible(objective.lock, padlock == "Closed")
	setVisible(objective.lockOpen, padlock == "Open")
	if padlock == nil or hidden or objective.progress == nil or V7S.WaitPopped then
		return
	end
	V7S.WaitPopped = true
	local api = V7S.Motion()
	if not reducedMotion() and api and type(api.Pop) == "function" then
		local pop = Tutorial.WaitBar.Pop
		pcall(api.Pop, objective.progress, pop.From, TweenInfo.new(pop.Time, Enum.EasingStyle.Back, Enum.EasingDirection.Out))
	end
end

-- L-1040 : la phrase de la batte en grand (UI_Explain), une fois. Vrai : la consigne ne garde que sa sous-ligne (la règle de la zone
-- safe), jamais la même phrase deux fois. Interrupteur coupé, écran absent ou masqué : faux, la consigne d'avant.
V7S.BatExplained = function(): boolean
	if V7S.BatCard == nil then
		local api = sibling("NotifyController")
		local objective = resolveObjective(false)
		local ok, shown = false, nil
		if api and type(api.Explain) == "function" and objective and objective.sub then
			ok, shown = pcall(api.Explain, Tutorial.Explain.Bat)
		end
		V7S.BatCard = ok and shown == true
	end
	return V7S.BatCard == true
end

local function hideAll()
	local objective = clementObjective or fallbackObjective
	if objective and objective.gui.Enabled then
		objective.gui.Enabled = false
	end
	local gesture = clementGesture or fallbackGesture
	if gesture and gesture.gui.Enabled then
		gesture.gui.Enabled = false
	end
	hideCorners()
	hideLock()
	updatePath(nil, nil)
	Arrow3d.GroundWanted, Arrow3d.Wanted = nil, nil -- L-905 correctif (1)
	hide3d()
	setTutorialMask(false) -- L-905 correctif (4) : le HUD rendu
	V7S.Rank, V7S.HoldUntil, V7S.BonusUntil = nil, 0, 0 -- L-934
	V7S.TrainDoneAt = nil -- L-995 point 5
	V7S.WaitAt, V7S.WaitTotal, V7S.WaitDoneAt, V7S.WaitOpen, V7S.WaitPopped = nil, 0, nil, false, false -- L-1040
	Demo.Name = nil
	wantedText, wantedSub, textChangedAt = "", nil, nil
	updateShopSign(false)
	updateGoalBoard(false, nil, 0, 0, nil, "")
	updateNextSpot(nil)
	sendTargetOverride(nil)
	shelterFor(false, 0)
	local tutorial = sibling("TutorialController")
	if tutorial and type(tutorial.SetGuiTarget) == "function" then
		pcall(tutorial.SetGuiTarget, nil)
	end
	if tutorial and type(tutorial.SetGuideKey) == "function" then
		pcall(tutorial.SetGuideKey, nil) -- L-905
	end
	lastGuide = nil
	edgeShown = false
	fallbackShown = false
end

-- L-1003 : l'écran du cadeau du tuto s'occupe-t-il de cet indice (la consigne en ligne se tait) ? Il s'ouvre après le « +$X » de la
-- plaque (V7S.BonusUntil). Module absent ou en erreur : le message en ligne.
V7S.RewardShown = function(hint: string?): boolean
	if V7S.Reward == nil then
		local ui = script.Parent:FindFirstChild("UI")
		local module = if ui then ui:FindFirstChild("TutoReward") else nil
		local ok, result = false, nil
		if module and module:IsA("ModuleScript") then
			ok, result = pcall(require, module :: any)
		end
		V7S.Reward = if ok and type(result) == "table" then result else false
	end
	if V7S.Reward == false then
		return false
	end
	local ok, shown = pcall(V7S.Reward.Update, hint, V7S.BonusUntil)
	return ok and shown == true
end

-- Features.TutoGiftShown (Clément 26/12) : cadeau donné au retour d'un joueur parti pendant le second vol : le même écran, une fois le
-- chargement fini. Après une fin de tuto en jeu, il l'a déjà vu : TutoReward ne le remontre pas.
V7S.BackGift = function()
	if not Tutorial.V5.Gift.Shown or (LoadingGate ~= nil and not LoadingGate.IsDone(localPlayer)) then
		return
	elseif not (TutorialV4.On(Features, isDev, "TutorialV5") and TutorialV4.On(Features, isDev, "TutorialGiftMessage")) then
		return
	end
	local folder = script.Parent:FindFirstChild("EventTop")
	local module = if folder then folder:FindFirstChild("Gift") else nil
	local ok, gift = pcall(function(): any
		return (require :: any)(module).Read()
	end)
	if ok and gift ~= nil and gift.New and gift.UnlockAt > now() then
		V7S.RewardShown("TutorialGift")
	end
end

local function covered(): boolean
	if V7S.Reward and V7S.Reward.IsOpen() then
		return true -- L-1003 : l'écran du cadeau cache la consigne, les gestes et les flèches
	end
	return LoadingGate ~= nil and not LoadingGate.IsDone(localPlayer)
end

-- Lot dix-minutes (22/12, Features.TutoAfterGuide) : la consigne d'après le tuto à cette passe (clé, texte, point), nil sans elle.
V7S.After = function(step: number, clock: number): (string?, string, Vector3?)
	local spec = Tutorial.After
	V7S.AfterState = nil
	if not (TutorialV4.On(Features, isDev, "TutorialV5") and TutorialV4.On(Features, isDev, "TutoAfterGuide")) then
		return nil, "", nil
	end
	local key: any = localPlayer:GetAttribute(spec.KeyAttribute)
	if key ~= V7S.AfterKey then
		V7S.AfterKey, V7S.AfterSince = key, clock
	end
	if V7S.TellIndex == 0 and localPlayer:GetAttribute(spec.TellAttribute) == true then
		V7S.TellIndex, V7S.TellSeen, V7S.ClearSince = 1, 0, clock
	end
	local telling = step <= 0 and V7S.TellIndex >= 1 and V7S.TellIndex <= #spec.Tell
	if key == nil and not telling then
		return nil, "", nil
	end
	V7S.AfterState = "Wait"
	if step <= 0 then
		if clock - V7S.BlockedAt >= 0.25 then
			V7S.BlockedAt = clock
			local goal = sibling("TreadmillGoalController")
			local function yes(name: string): boolean
				local check = if goal then goal[name] else nil
				local ok, result = false, nil
				if type(check) == "function" then
					ok, result = pcall(check)
				end
				return ok and result == true
			end
			local playerGui = localPlayer:FindFirstChildOfClass("PlayerGui")
			local pack: any = if playerGui then playerGui:FindFirstChild("UI_StarterPack") else nil -- s'ouvre sans ScreenGroup garanti
			local blocked = rootPart() == nil or yes("Blocked") or yes("Opening") or (pack ~= nil and pack:IsA("ScreenGui") and pack.Enabled)
			if V7S.Blocked and not blocked then
				V7S.ClearSince = clock
			end
			V7S.Blocked = blocked
		end
		if V7S.Blocked or covered() then
			V7S.TellAt = 0
			return nil, "", nil
		end
	end
	-- Settle s après un changement ou ce qui bloquait : le panneau de vitesse part d'abord, jamais les deux à l'écran.
	if clock - V7S.ClearSince < spec.Settle or (not telling and clock - V7S.AfterSince < spec.Settle) then
		return nil, "", nil
	end
	if telling then
		-- Les messages d'abord, TellTime s à l'écran chacun : le temps caché ne compte pas.
		if V7S.TellAt > 0 then
			V7S.TellSeen += clock - V7S.TellAt
		end
		V7S.TellAt = clock
		if V7S.TellSeen >= spec.TellTime then
			V7S.TellIndex, V7S.TellSeen = V7S.TellIndex + 1, 0
		end
		local text = spec.Tell[V7S.TellIndex]
		if text then
			local ok, offline = pcall(function(): any
				return (require :: any)((Shared:FindFirstChild("Config") :: any).Offline)
			end)
			local hours = if ok and type(offline) == "table" and type(offline.MaxHours) == "number" then offline.MaxHours else 0
			return `AfterTell{V7S.TellIndex}`, TutorialV4.Fill(text, { hours = string.format("%g", hours) }), nil
		end
	end
	if type(key) ~= "string" or spec.Texts[key] == nil then
		return nil, "", nil
	end
	local gift = Items.ById[Tutorial.V5.Gift.ItemId]
	local at = localPlayer:GetAttribute(spec.TargetAttribute)
	local text = TutorialV4.Fill(spec.Texts[key], { name = if gift then string.upper(gift.DisplayName) else "GIFT", zone = Tutorial.GoalZone })
	return "After" .. key, text, if typeof(at) == "Vector3" then at else nil
end

-- Objet offert libre (ou à poser) rangé dans l'inventaire : mis en main près de sa cible, une fois par approche, comme un appui sur
-- sa case (l'invite « Display » et le mode pose demandent l'objet en main).
V7S.AfterHold = function(key: string, target: Vector3?)
	local root = rootPart()
	if (key ~= "AfterDisplayGift" and key ~= "AfterPlaceGift") or target == nil or root == nil or (root.Position - target).Magnitude > Tutorial.After.HoldRange then
		V7S.HeldHere = false
		return
	end
	if V7S.HeldHere then
		return
	end
	local api = sibling("InventoryController")
	if api == nil or type(api.GetInventory) ~= "function" or type(api.HoldItem) ~= "function" or type(api.GetHeldItem) ~= "function" then
		return
	end
	local ok, inventory = pcall(api.GetInventory)
	local list = if ok and type(inventory) == "table" then inventory.Items else nil
	if type(list) ~= "table" then
		return
	end
	for _, entry in list :: any do
		if type(entry) == "table" and entry.ItemId == Tutorial.V5.Gift.ItemId and type(entry.Uid) == "string" then
			V7S.HeldHere = true
			local okHeld, held = pcall(api.GetHeldItem)
			if not (okHeld and held == entry.Uid) then
				pcall(api.HoldItem, entry.Uid)
			end
			return
		end
	end
end

-- 25/12 (règle de Cantin du 24/12, Features.TopNoOverlap : jamais deux cartes l'une sur l'autre en haut) : « RUN TO YOUR SHOP! »
-- s'écrivait sur la carte ITEM SECURED. La consigne, sa ligne secondaire et sa barre passent dessous (UI/TopSpace), puis reviennent.
-- Relu 10 fois par seconde : la carte grossit et glisse en entrant. Module absent (bancs) ou coupé : à sa place.
V7S.KeepClear = function(objective: Objective, clock: number)
	local label = objective.label
	local state: any = V7S
	if label == nil or objective.fallback or clock < (state.ClearAt or 0) then
		return
	end
	state.ClearAt = clock + 0.1
	if state.TopSpace == nil then
		local ui = script.Parent:FindFirstChild("UI")
		local module = if ui then ui:FindFirstChild("TopSpace") else nil
		local ok, result = pcall(require, module :: any)
		state.TopSpace = if module ~= nil and ok and type(result) == "table" then result else false
	end
	if state.TopSpace == false then
		return
	end
	type Placed = { Object: GuiObject, Rest: UDim2 }
	if state.ClearLabel ~= label then
		local list: { Placed } = { { Object = label, Rest = label.Position } }
		for _, name in { "sub", "progress" } do
			local object: GuiObject? = (objective :: any)[name]
			if object then
				table.insert(list, { Object = object, Rest = object.Position })
			end
		end
		state.ClearLabel, state.ClearList = label, list
	end
	local list: { Placed } = state.ClearList
	local rest = list[1].Rest
	local below: UDim2 = state.TopSpace.Below(label, rest)
	local shift = below.Y.Offset - rest.Y.Offset
	for _, placed in list do
		local own = placed.Rest
		local at = if shift == 0 then own else UDim2.new(own.X.Scale, own.X.Offset, own.Y.Scale, own.Y.Offset + shift)
		if placed.Object.Position ~= at then
			placed.Object.Position = at
		end
	end
end

-- L-1037 (Clément 24/12) : la coche à droite de la consigne, sur la même ligne (Tutorial.Check), quelle que soit la longueur du
-- texte ; refait à chaque passe tant qu'elle est montrée. Le repli gris garde sa place.
V7S.PlaceCheck = function(objective: Objective)
	local check, label = objective.check, objective.label
	local bounds: Vector2? = if label then label.TextBounds else nil
	if check == nil or label == nil or bounds == nil or objective.fallback then
		return
	end
	local size, at = Tutorial.Check.Size, label.Position
	check.AnchorPoint = Vector2.new(0.5, 0.5)
	check.Size = UDim2.fromOffset(size, size)
	check.Position = UDim2.new(at.X.Scale, at.X.Offset + bounds.X / 2 + Tutorial.Check.Gap + size / 2, at.Y.Scale, at.Y.Offset)
end

-- L-1037 (Clément 24/12, Features.TutoNoJump) : sur le tapis, bouger ne fait rien et seul un saut en fait descendre (L-608). Plus
-- aucune consigne ne le dit : dès que celle à l'écran envoie ailleurs (étape finie au serveur, retour sur le tapis plus tard dans
-- le tuto, consigne d'après), avancer suffit, au clavier, au doigt ou à la manette. Même demande que le saut (TrainLeave) : le
-- serveur finit la séance et rend vitesse et rotation sur place, rien ne déplace le joueur.
V7S.WalkOff = function(clock: number)
	if localPlayer:GetAttribute("TrainingMachine") ~= "Treadmill" then
		V7S.MatAt, V7S.MatStill = nil, false
		return
	end
	local since: number = V7S.MatAt or clock
	V7S.MatAt = since
	local character = localPlayer.Character
	local humanoid = if character then character:FindFirstChildOfClass("Humanoid") else nil
	if humanoid == nil then
		return
	end
	if humanoid.MoveDirection.Magnitude <= 0.05 then
		V7S.MatStill = true
		return
	end
	local guide = lastGuide
	if guide == nil or not TutorialV4.LeavesTreadmill(guide.Key) or not TutorialV4.On(Features, isDev, "TutoNoJump") then
		return
	end
	if not V7S.MatStill and clock - since < Tutorial.WalkOff.HeldTime then
		return -- monté en marchant : il a le temps de relâcher
	end
	V7S.MatAt, V7S.MatStill = clock, false -- pas de seconde demande avant HeldTime s
	if V7S.Net == nil then
		V7S.Net = (require :: any)((Shared:FindFirstChild("Net") :: any).Net)
	end
	V7S.Net.Client.TrainLeave:Fire()
end

local function refresh()
	if not on() then
		V7S.AfterState = nil
		if lastGuide ~= nil or (clementObjective or fallbackObjective) ~= nil then
			hideAll()
		end
		return
	end
	local tutorial = stateOf("TutorialController") or {}
	local step = if type(tutorial.Step) == "number" then tutorial.Step else 0
	local hint = if type(tutorial.Hint) == "string" then tutorial.Hint else nil
	local target = if typeof(tutorial.Target) == "Vector3" then tutorial.Target else nil
	local clock = os.clock()

	local afterKey: string?, afterText: string, afterAt: Vector3? = V7S.After(step, clock)
	V7S.AfterState = if afterKey then "Shown" else V7S.AfterState

	-- Explication de la batte à son premier équipement après le tuto (TutorialBatLater), une fois par session.
	if step <= 0 then
		V7S.BackGift()
		if not batTipDone and localPlayer:GetAttribute(BAT_TIP_ATTRIBUTE) == true and heldTool(BAT_ATTRIBUTE) ~= nil then
			batTipDone = true
			batTipUntil = clock + BAT_TIP_TIME
		end
		if clock < batTipUntil then
			afterKey = nil -- la batte d'abord : quelques secondes, une seule fois
		end
		if (clock >= batTipUntil and afterKey == nil) or covered() then
			hideAll()
			return
		end
	end
	if afterKey then
		target = afterAt
		V7S.AfterHold(afterKey, afterAt)
	end

	local input = inputNow()
	lastInput = input
	local root = rootPart()
	local carrying = localPlayer:GetAttribute("Carrying") ~= nil

	-- Étape passée (ou fin du tuto) : la coche ; rangement à la ligne SAFE : « ITEM SECURED ».
	-- L-995 point 5 (tuto à 8 consignes) : décidé plus bas, seulement si la consigne change avec l'étape.
	V7S.Short = TutorialV4.On(Features, isDev, "TutorialV5") and TutorialV4.On(Features, isDev, "TutorialV7") and TutorialV4.On(Features, isDev, "TutorialShort")
	V7S.Passed = false
	if (step > lastStep and lastStep > 0) or (hint ~= lastHint and (hint == "BreakFaster" or hint == "BatOutro" or hint == "ProtectShop")) then
		if V7S.Short then
			V7S.Passed = true
		else
			checkUntil = clock + V4.CheckTime
		end
	end
	if wasCarrying and not carrying and hint == "PlaceFloorItem" then
		securedUntil = clock + V4.SecuredTime
		flyPending = not reducedMotion() -- décision 5 : la vignette vole vers sa case (pas de vol si mouvements réduits)
	end
	if lastHint == "WaitUnlock" and hint == "TakeUnlocked" then
		if lockFull then
			lockOpenAt = clock -- L-883 (2) : le cadenas complet s'ouvre (animateLock) ; secondes seules : elles partent
		end
	end
	lastStep, lastHint, wasCarrying = step, hint, carrying

	local hitAt = localPlayer:GetAttribute(HIT_AT_ATTRIBUTE)
	-- Aide graduée : coup refusé pour une erreur de geste (serveur), compté comme une erreur.
	local missAt = localPlayer:GetAttribute(MISS_AT_ATTRIBUTE)
	if missAt ~= lastMissAt then
		local miss = localPlayer:GetAttribute(MISS_ATTRIBUTE)
		if type(missAt) == "number" and type(miss) == "string" then
			pendingMiss = miss
		end
		lastMissAt = missAt
	end

	-- Contexte de TutorialV4.Resolve.
	local ctx: TutorialV4.Context = ({ step = if hint == "TutorialGift" then 10 else step, hint = hint, input = input } :: any) :: TutorialV4.Context
	ctx.reach = Balance.Hit.Range
	ctx.holdingTool = holdingTool()
	ctx.carrying = carrying
	ctx.have = if type(tutorial.Have) == "number" then tutorial.Have else nil
	ctx.need = if type(tutorial.Need) == "number" then tutorial.Need else nil
	local hitKey, nextKey, placeKey = padKeys()
	ctx.hitKey = hitKey
	ctx.placeKey = placeKey
	local worldObject: Instance? = if typeof(tutorial.WorldObject) == "Instance" then tutorial.WorldObject else nil
	-- L-934 (tuto v7, Features.TutorialV7 par-dessus le v5) : relu à chaque passe ; le second vol a les consignes des étapes 1 et 2.
	local v7 = TutorialV4.On(Features, isDev, "TutorialV5") and TutorialV4.On(Features, isDev, "TutorialV7")
	-- Cantin (18/12, Features.TutoHotbarOnSafe) : barre du bas dès l'arrivée en zone safe avec l'objet du premier braquage.
	V7S.SafeBar = v7 and TutorialV4.On(Features, isDev, "TutoHotbarOnSafe")
	-- Cantin (18/12, Features.TutoJumpHint) : sauter pour sortir du tapis. L-1037 (TutoNoJump) : plus jamais, V7S.WalkOff à la place.
	local jumpHint = v7 and TutorialV4.On(Features, isDev, "TutoJumpHint") and not TutorialV4.On(Features, isDev, "TutoNoJump")
	V7S.SafeBarSeen = V7S.SafeBar and TutorialV4.V7SafeBar(step, hint, carrying, V7S.SafeBarSeen)
	ctx.tapItem = V7S.SafeBarSeen
	ctx.jumpHint = jumpHint
	-- L-995 point 5 : JUMP TO GET OFF THE TREADMILL seulement s'il est encore dessus JumpDelay s après la fin de l'étape du tapis.
	V7S.TrainDoneAt = if step == 7 then V7S.TrainDoneAt or clock else nil
	ctx.short = V7S.Short
	ctx.why = TutorialV4.On(Features, isDev, "TutoWhy") -- L-1032 : à quoi servent la Speed et l'arme
	ctx.jumpLate = V7S.TrainDoneAt ~= nil and clock - V7S.TrainDoneAt >= Tutorial.Short.JumpDelay
	if step == 1 or step == 2 or (v7 and (hint == "StealAnother" or hint == "BreakFaster")) then
		local window, store = nil, nil
		if target then
			window, store = windowAt(target)
		end
		ctx.storeName = storeName(store)
		local cf: CFrame?, size: Vector3? = nil, nil
		if window then
			cf, size = boxOf(window)
		end
		if root and cf and size then
			ctx.targetDistance = distanceToBox(cf, size, root.Position)
		elseif root and target then
			ctx.targetDistance = (root.Position - target).Magnitude
		end
		worldObject = window
		if type(hitAt) == "number" then
			ctx.hitAccepted = true
			ctx.sinceHit = now() - hitAt
		end
	elseif step == 3 and target and hint == "SneakIn" then
		local store = storeNear(target)
		local endsAt = if store then store:GetAttribute("HeistEndsAt") else nil
		if type(endsAt) == "number" then
			ctx.entryLeft = endsAt - now()
		end
	end
	local prompt = shownPrompt
	if prompt and prompt.Parent ~= nil and prompt.Enabled then
		ctx.promptShown = promptKind(prompt)
		ctx.promptKey = promptKey(prompt, input)
		ctx.promptAction = prompt.ActionText
	end
	ctx.holdReleased = clock - releasedAt < V4.ReleasedTime
	if hint == "GrabItem" then
		ctx.itemRarity, ctx.itemName = shelfItemInfo(worldObject)
		local id = if worldObject then worldObject:GetAttribute("ItemId") else nil
		flyItemId = if type(id) == "string" then id else flyItemId
	end
	-- Lampe (décision 11) : sous la lampe, le point hors lumière le plus proche ; la flèche y va.
	local shelter = shelterFor(step == 3 and hint == "GuardLight" and not covered(), clock)
	ctx.shelter = shelter ~= nil
	sendTargetOverride(shelter)
	if shelter then
		target = shelter
	end
	ctx.secured = clock < securedUntil
	ctx.insideShop = insideShop()
	-- L-883 (4) : hors de sa boutique (étapes 4 à 7), la cible du serveur est le seuil de sa porte.
	if step >= 4 and step <= 7 and not ctx.insideShop and root and target then
		ctx.doorDistance = (root.Position - target).Magnitude
	end
	-- L-893 : marques en plus de la flèche de bord (Features.TutorialV4Marks) ; éteint : ni coins, ni Steps.
	local marks = TutorialV4.On(Features, isDev, "TutorialV4Marks")
	ctx.marks = marks
	-- L-905 (tuto v5) : interrupteur, et l'objet offert à la fin (nom, minutes de son antivol) pour TUTORIAL COMPLETE!.
	local v5 = TutorialV4.On(Features, isDev, "TutorialV5")
	ctx.v5 = v5
	ctx.v7 = v7
	V7S.Wait(ctx, target, clock) -- L-1040
	-- L-934 (8) : un test de crochetage de l'ouverture à l'écran (LockpickController) : sa consigne ; la touche de la manette.
	if v7 and hint == "WaitReveal" then
		local pick = stateOf("LockpickController")
		ctx.lockpick = pick ~= nil and pick.Open == true
		local okKey, key = pcall(GamepadShared.KeyText, Enum.KeyCode.ButtonX)
		ctx.lockpickKey = if okKey and type(key) == "string" then key else nil
	end
	-- L-905, correctif du 14/12 soir (Features.TutorialV5Fix, par-dessus le v5) : modèles 3D du chemin (absents : nil, comme
	-- avant), main sur l'élément d'écran d'après les AbsolutePosition, HUD allégé pendant le tuto.
	local fix = v5 and TutorialV4.On(Features, isDev, "TutorialV5Fix")
	local groundAsset = if fix then fxAsset(GROUND.Asset) else nil
	local arrowAsset = if fix then fxAsset(ARROW3D.Asset) else nil
	if not v7 then
		setTutorialMask(fix and step > 0)
	end -- L-934 : le masque v7 est posé plus bas (il dépend de la consigne)
	-- L-941 (a, Features.TutorialGiftMessage) : TUTORIAL COMPLETE! sans sous-ligne, puis TutorialGift : le revenu de base de l'objet
	-- (Formulas, M global 1, arrondi du jeu ; calculé une fois) et la couleur d'ObjectiveBonus de Clément (absent : sans couleur).
	ctx.giftMessage = v5 and TutorialV4.On(Features, isDev, "TutorialGiftMessage")
	if v5 and (hint == "TutorialComplete" or hint == "TutorialGift") then
		local giftDef = Items.ById[Tutorial.V5.Gift.ItemId]
		ctx.giftName = if giftDef then giftDef.DisplayName else nil
		ctx.giftMinutes = math.floor(Tutorial.V5.Gift.LockSeconds / 60 + 0.5)
		if hint == "TutorialGift" then
			if V7S.GiftIncome == nil then
				local okIncome, income = pcall(function(): number
					local formulas = require((Shared:FindFirstChild("Config") :: any).Formulas) :: any
					return formulas.RoundIncome(formulas.ItemIncome(Tutorial.V5.Gift.ItemId))
				end)
				V7S.GiftIncome = if okIncome and type(income) == "number" then income else false
			end
			local income = V7S.GiftIncome
			ctx.giftIncome = if type(income) == "number" then income else nil
			local shown = resolveObjective(false)
			local bonus = if shown then shown.gui:FindFirstChild("ObjectiveBonus", true) else nil
			ctx.giftColor = if bonus and bonus:IsA("TextLabel") then bonus.TextColor3:ToHex() else nil
		end
	end
	local inventory = stateOf("InventoryController")
	if inventory then
		ctx.inventoryOpen = inventory.Open == true
		ctx.placing = inventory.Placing ~= nil
		ctx.aimValid = if inventory.Placing ~= nil and type(inventory.AimValid) == "boolean" then inventory.AimValid else nil
	end
	local itemRank, itemSlot, toolRank, toolSlot, bag, slotItemId, boughtSlot = hotbarTargets(hint == "PlaceFloorItem", v5)
	-- L-934 (3, tuto v7) : plus d'OPEN YOUR INVENTORY ni de SELECT YOUR ITEM. Dans sa boutique, l'objet du tuto (sous antivol)
	-- est mis en main et le mode pose démarre ; un objet libre sans présentoir (PlaceItem) est mis en main. Comme un appui du
	-- joueur sur sa case (InventoryController.HoldItem) ; relancé au plus toutes les V7.AutoHoldRetry s.
	if v7 and not carrying and clock >= V7S.AutoAt then
		-- Cantin (18/12, Features.TutoHotbarOnSafe) : l'objet sous antivol se prend par sa case de la barre (ctx.tapItem), tant
		-- qu'elle est à l'écran ; sans case montrée, la mise en main d'avant (le tuto ne bloque jamais).
		local tapSlot = ctx.tapItem == true and itemRank ~= nil
		local antiTheft = (step == 4 or hint == "PlaceFloorItem") and ctx.insideShop == true and ctx.placing ~= true and not tapSlot
		if antiTheft or hint == "PlaceItem" then
			local api = sibling("InventoryController")
			if api and type(api.GetInventory) == "function" and type(api.HoldItem) == "function" and type(api.GetHeldItem) == "function" then
				local okInv, inv = pcall(api.GetInventory)
				local uid = TutorialV4.PickHoldItem(if okInv and type(inv) == "table" then inv.Items else nil, antiTheft)
				local okHeld, held = pcall(api.GetHeldItem)
				if uid ~= nil and not (okHeld and held == uid) then
					V7S.AutoAt = clock + Tutorial.V7.AutoHoldRetry
					pcall(api.HoldItem, uid)
				end
			end
		end
	end
	-- Manette : la case suivante de la barre (R1, Features.Gamepad) ; sinon le chiffre de la case.
	if input == "Gamepad" then
		ctx.slotKey = if itemRank then nextKey else nil
		ctx.toolKey = if toolRank then nextKey else nil
	else
		ctx.slotKey = if itemRank then tostring(itemRank) else nil
		ctx.toolKey = if toolRank then tostring(toolRank) else nil
	end
	local held = heldTool(HELD_INCOME_ATTRIBUTE)
	local income = if held then held:GetAttribute(HELD_INCOME_ATTRIBUTE) else nil
	ctx.heldIncome = if type(income) == "number" then income else nil
	if hint == "CollectCash" then
		ctx.padReady = padReady(target)
		if step == 5 then
			V7S.PadAt = target -- L-934 (6) : la plaque du premier encaissement
		end
	end
	-- L-934 (6, tuto v7) : le gain réel du premier encaissement (attribut posé par TutorialService) : « +$X » sur la plaque.
	local gain = localPlayer:GetAttribute(Tutorial.V7.CashGainAttribute)
	if gain ~= V7S.LastGain then
		V7S.LastGain = gain
		if v7 and type(gain) == "number" and gain > 0 then
			if V7S.Format == nil then
				local module = Shared:FindFirstChild("Format")
				local okFormat, format = false, nil
				if module and module:IsA("ModuleScript") then
					okFormat, format = pcall(require, module :: any)
				end
				V7S.Format = if okFormat and type(format) == "table" then format else false
			end
			local format = V7S.Format
			V7S.BonusText = if format then "+" .. format.money(gain) else `+${math.floor(gain)}`
			V7S.BonusUntil = clock + Tutorial.V7.BonusTime
		end
	end
	ctx.onTreadmill = localPlayer:GetAttribute("TrainingMachine") == "Treadmill"
	local speed = localPlayer:GetAttribute("ShownSpeed")
	ctx.speed = if type(speed) == "number" then speed else nil
	local cash = localPlayer:GetAttribute("Cash")
	ctx.cash = if type(cash) == "number" then cash else nil
	ctx.toolPrice, ctx.toolName = toolInfo()
	local gui = playerGui()
	local shopScreen = if gui then gui:FindFirstChild(SHOP_SCREEN) else nil
	ctx.shopOpen = shopScreen ~= nil and shopScreen:IsA("ScreenGui") and (shopScreen :: ScreenGui).Enabled
	if Workspace:GetAttribute("NightPhase") == "Night" then
		local endsAt = Workspace:GetAttribute("NightPhaseEndsAt")
		ctx.nightLeft = if type(endsAt) == "number" then endsAt - now() else nil
	end

	local result = TutorialV4.Resolve(ctx)
	-- Aide graduée (section 14 V2) : progrès réel = étape, indice du serveur, coup accepté, progression (tapis, argent,
	-- antivol), poings en main, portage, rangement, entrée dans sa boutique, inventaire, mode pose, invite native apparue,
	-- boutique ouverte, tapis, ou AidCloser studs gagnés vers la cible. Pas la consigne seule : « KEEP HOLDING », « TRY THE
	-- GOLD RING » ou « GET CLOSER » qui reviennent ne réarment pas (deux erreurs identiques doivent pouvoir se suivre).
	-- Suspendue pendant chargement, attente imposée (ouverture, antivol, tapis : pas de geste) et nuit ; près de la cible :
	-- AidNear studs, ou un élément d'écran visé.
	local base = table.concat({
		tostring(step),
		hint or "",
		tostring(hitAt),
		tostring(ctx.have),
		tostring(ctx.holdingTool),
		tostring(carrying),
		tostring(ctx.secured),
		tostring(ctx.insideShop),
		tostring(ctx.inventoryOpen),
		tostring(ctx.placing),
		ctx.promptShown or "",
		tostring(ctx.shopOpen),
		tostring(ctx.onTreadmill),
	}, "|")
	local distance: number? = ctx.targetDistance or (if root and target then (root.Position - target).Magnitude else nil)
	if base ~= aidBase then
		aidBase, aidBest, aidCloser = base, distance or math.huge, 0
	elseif distance and distance < aidBest - V4.AidCloser then
		aidBest, aidCloser = distance, aidCloser + 1
	end
	local suspended = covered() or not result.Gestures or result.Text == "" or hint == "Night" or hint == "NightClosed"
	local near = result.Gui ~= nil or (distance ~= nil and distance <= V4.AidNear)
	local miss = pendingMiss
	pendingMiss = nil
	local level, revalidate = TutorialV4.AidStep(aidState, clock, `{base}|{aidCloser}`, suspended, near, miss)
	aidLevel = level
	if revalidate then
		revalidateUntil = clock + 1.5
		-- Cible et invite revalidées : l'invite montrée relue, la parcelle et les coins retrouvés.
		local shown = shownPrompt
		if shown and (not shown.Enabled or not shown:IsDescendantOf(Workspace)) then
			shownPrompt = nil
		end
		myPlotCache = nil
		if Corners.Gui then
			Corners.Gui:Destroy()
			Corners.Gui = nil
		end
	end
	if level > 0 or clock < revalidateUntil then
		ctx.aid = level
		ctx.revalidate = clock < revalidateUntil
		result = TutorialV4.Resolve(ctx)
	end
	if step <= 0 and clock < batTipUntil then
		result = TutorialV4.Resolve(({ step = 0, input = input } :: any) :: TutorialV4.Context)
		result.Key = "BatTip"
		result.Text = if V7S.BatExplained() then "" else V4.Texts.BatTip
		result.Sub = V4.Subs.BatTip
	elseif afterKey then
		result = TutorialV4.Resolve(({ step = 0, input = input } :: any) :: TutorialV4.Context)
		result.Key, result.Text, result.Sub = afterKey, afterText, nil
		result.Gestures, result.Demo, result.Gui, result.Corners, result.Quiet = false, nil, nil, false, false
	end
	lastGuide = result

	-- L-1003 (Features.TutoRewardScreen) : l'écran UI_TutoReward à la place du message du cadeau.
	local rewarded = ctx.giftMessage == true and TutorialV4.On(Features, isDev, "TutoRewardScreen") and V7S.RewardShown(hint)
	V7S.RewardDone = rewarded and not Tutorial.V5.Gift.Early and V7S.Reward.GetState() == "Done"

	-- L-934 (tuto v7) : (1) le masque v7, la barre d'objets montrée seulement quand la consigne en éclaire une case ; (5) une
	-- consigne réussie (plus loin dans V7.Order) : coche V4.CheckTime s et tic, l'ancienne consigne gardée jusque-là (le passage
	-- d'étape a déjà son son, TutorialController) ; (4) le décompte de l'antivol change sans transition.
	local shownText, shownSub = result.Text, result.Sub
	local instant = false
	if v7 then
		local shape = if result.Gui == "Tool" or result.Gui == "Item" then "v7bar" else "v7"
		V7S.MaskHud = step >= 8 and TutorialV4.On(Features, isDev, "TutoFixes2212") -- lot dix-minutes (9) : argent et Speed au second vol
		setTutorialMask(step > 0, if V7S.SafeBarSeen then "v7safe" else shape)
		local rank = TutorialV4.V7Rank(step, hint, result.Key)
		if V7S.Short then -- L-995 point 5 : une coche par consigne, pas par geste ni par étape
			rank = TutorialV4.V7Rank(step, hint, result.Key, true)
			if V7S.Passed and result.Text ~= wantedText then
				checkUntil = clock + V4.CheckTime
			end
		end
		if result.Text ~= wantedText and wantedText ~= "" and rank ~= nil and V7S.Rank ~= nil and rank > (V7S.Rank :: number) and clock >= V7S.HoldUntil and not V7S.WaitOpen then
			V7S.HoldUntil = clock + V4.CheckTime
			V7S.HoldText, V7S.HoldSub = wantedText, wantedSub
			checkUntil = math.max(checkUntil, V7S.HoldUntil)
			if step == V7S.Step then
				V7S.Tick()
			end
		end
		instant = result.Key == "Unlocking" and V7S.Key == "Unlocking"
		V7S.Rank, V7S.Step, V7S.Key = rank, step, result.Key
		V7S.WaitOpen = result.Padlock == "Open" -- L-1040 : pas de coche en sortant de « UNLOCKED! »
		if clock < V7S.HoldUntil then
			shownText, shownSub, instant = V7S.HoldText, V7S.HoldSub, false
		end
	end
	if rewarded then
		shownText, shownSub = "", nil
	end
	-- L-941 (a) : le message du cadeau remplace TUTORIAL COMPLETE! d'un coup (le pop fait l'entrée, plus bas).
	if result.Key == "TutorialGift" and shownText == result.Text then
		instant = true
	end

	-- Ligne d'objectif.
	Arrow3d.GroundWanted, Arrow3d.Wanted = nil, nil -- L-905 correctif (1) : reposés plus bas s'il le faut
	local hidden = covered() or (shownText == "" and shownSub == nil and not (rewarded and clock < V7S.BonusUntil))
	local objective = resolveObjective(not hidden)
	if objective then
		if objective.gui.Enabled ~= not hidden then
			objective.gui.Enabled = not hidden
		end
		-- Cantin (17/12, séance de tests : « il n'y a pas son montant qui est indiqué, juste son nom ») : l'écran du tuto v7 de
		-- Clément n'a pas de SubLabel, où le revenu était écrit ; sans lui, la 1re ligne de la sous-ligne (« +$91,506/s » en
		-- vert) passe sous le nom, dans ObjectiveLabel (RichText le temps du message). Avec un SubLabel : comme avant.
		local giftKeyShown = result.Key == "TutorialGift" and shownText == result.Text
		local giftInLabel = giftKeyShown and objective.sub == nil and type(shownSub) == "string"
		if giftInLabel then
			-- Lot dix-minutes (6) : l'antivol aussi, sur la même ligne que le revenu.
			if TutorialV4.On(Features, isDev, "TutoFixes2212") then
				shownSub = string.gsub(shownSub :: string, "\n", " · ")
			end
			shownText = shownText .. "\n" .. (string.match(shownSub :: string, "^[^\n]+") or (shownSub :: string))
		elseif giftKeyShown and V7S.WaitOn and type(shownSub) == "string" then
			shownSub = (string.gsub(shownSub, "\n", " · ")) -- L-1040 : SubLabel, plus grand, tient sur une ligne
		end
		if objective.label then
			if giftInLabel then
				if V7S.LabelRich == nil then
					V7S.LabelRich = objective.label.RichText
				end
				objective.label.RichText = true
			elseif V7S.LabelRich ~= nil then
				objective.label.RichText = V7S.LabelRich :: boolean
				V7S.LabelRich = nil
			end
		end
		-- L-883 (5) : la consigne change par une transition (animateText) ; (4) « près » de sa porte, elle s'efface.
		if result.Quiet then
			wantText("", nil, clock)
		else
			wantText(shownText, shownSub, clock, instant)
		end
		-- L-941 (a) : message du cadeau : SubLabel en RichText (le revenu en vert), sa valeur rendue ensuite ; un pop
		-- (Motion.Pop, V5.GiftPop) sur Root à son arrivée (rien si Root porte déjà un UIScale).
		local giftShown = giftKeyShown
		if objective.sub then
			if giftShown then
				if V7S.SubRich == nil then
					V7S.SubRich = objective.sub.RichText
				end
				objective.sub.RichText = true
			elseif V7S.SubRich ~= nil then
				objective.sub.RichText = V7S.SubRich :: boolean
				V7S.SubRich = nil
			end
		end
		if giftShown and not V7S.GiftShown and not reducedMotion() then
			local root = if objective.label then objective.label.Parent else nil
			local api = V7S.Motion()
			if root and root:IsA("GuiObject") and api and type(api.Pop) == "function" then
				local pop = Tutorial.V5.GiftPop
				pcall(api.Pop, root, pop.From, TweenInfo.new(pop.Time, Enum.EasingStyle.Back, Enum.EasingDirection.Out))
			end
		end
		V7S.GiftShown = giftShown
		if not hidden then
			V7S.KeepClear(objective, clock)
		end
		-- L-883 (6) : CheckIcon facultatif ; sans image (coche retirée de la maquette), jamais montré.
		local checkShown = clock < checkUntil and checkShowable(objective)
		if checkShown then
			V7S.PlaceCheck(objective)
		end
		setVisible(objective.check, checkShown)
		-- L-934 (6, tuto v7) : « +$X » (ObjectiveBonus de Clément, facultatif) posé sur la plaque du premier encaissement, en
		-- Scale de son parent, V7.BonusTime s ; jamais de trajet vers le compteur.
		if v7 then
			local bonus = objective.gui:FindFirstChild("ObjectiveBonus", true)
			if bonus and bonus:IsA("GuiObject") then
				local at = if clock < V7S.BonusUntil and V7S.PadAt then worldOnScreen(nil, V7S.PadAt, objective.gui) else nil
				local parent = bonus.Parent
				if at and parent and parent:IsA("GuiObject") and parent.AbsoluteSize.X > 0 and parent.AbsoluteSize.Y > 0 then
					local origin = parent.AbsolutePosition - objective.gui.AbsolutePosition
					bonus.Position = UDim2.fromScale((at.X - origin.X) / parent.AbsoluteSize.X, (at.Y - origin.Y) / parent.AbsoluteSize.Y)
					if bonus:IsA("TextLabel") then
						setText(bonus, V7S.BonusText)
					end
				end
				setVisible(bonus, at ~= nil)
			end
		end
		setVisible(objective.progress, result.Progress ~= nil)
		setFill(objective.fill, result.Progress)
		V7S.DrawWait(objective, result.Padlock, hidden)
		-- Jauge vers l'arme : BB_TutorialGoal de Clément au-dessus de la cible (sinon du joueur), sinon celle du repli. L-883 (3),
		-- D2 : sur la plaque, posée sur son dessus (l'écart est celui du billboard de Clément, 24 à 28 px).
		local goalAt = if result.Perimeter and worldObject then topOf(worldObject, target)
			elseif target then target + Vector3.new(0, 4, 0)
			elseif root then root.Position + Vector3.new(0, 4, 0)
			else nil
		local onBoard = updateGoalBoard(result.Goal and not hidden, goalAt, ctx.cash or 0, ctx.toolPrice or 0, result.GoalProgress, ctx.toolName or "")
		setVisible(objective.goal, result.Goal and not onBoard)
		if result.Goal and not onBoard then
			setText(objective.amount, `${math.floor(ctx.cash or 0)} / ${math.floor(ctx.toolPrice or 0)}`)
			setFill(objective.goalFill, result.GoalProgress)
			setText(objective.nextLabel, TutorialV4.Fill(V4.Subs.Next, { tool = ctx.toolName or "" }))
		end
		-- Indicateur de bord : la cible hors du champ (pas sur un élément d'écran, pas pendant une attente imposée).
		local edge = objective.edge
		local camera = Workspace.CurrentCamera
		local ex, ey, angle = nil, nil, nil
		local onTarget = false
		local moving = afterKey ~= nil or (not marks and TutorialV4.Moves(result.Key))
		local want3d = false -- L-905 correctif (1)
		if target and camera and (result.Gestures or moving) and result.Gui == nil and not hidden then
			local projected = camera:WorldToViewportPoint(target)
			-- L-934, L-932 (c) : tuto v7, la flèche de bord jamais en bas de l'écran (derrière : sur le côté).
			ex, ey, angle = TutorialV4.EdgePoint(projected.X, projected.Y, projected.Z, camera.ViewportSize.X, camera.ViewportSize.Y, v7)
			-- L-893 (v5.1, a) : cible à l'écran, consigne de déplacement, sans marques : la même flèche au centre du bord haut de la
			-- cible, pointe vers le bas ; à V4.ArrowArrive studs, plus rien (arrivé).
			local far = root == nil or (root.Position - target).Magnitude > V4.ArrowArrive
			want3d = moving and far and root ~= nil
			if ex == nil and moving and far then
				local box = screenBox(worldObject, target, camera)
				if box then
					ex, ey, angle = TutorialV4.TargetArrow((box.X + box.Z) / 2, box.Y, box.W, camera.ViewportSize.X, camera.ViewportSize.Y)
					onTarget = ex ~= nil
				end
			end
		end
		-- L-905 correctif (1) : la flèche rouge du monde (FX_Tuto_Arrow3D) remplace celle d'écran sur la cible ; la flèche de bord
		-- reste quand la cible est hors de l'écran (TUT-002 v6). Les chevrons au sol (FX_Tuto_GroundArrows) remplacent la ligne
		-- d'écran, même cible hors de l'écran. Modèle absent : comme avant.
		Arrow3d.GroundWanted = if want3d and groundAsset and target then { target = target, object = worldObject, source = groundAsset, v7 = v7 } else nil
		Arrow3d.Wanted = if want3d and arrowAsset and target then { target = target, object = worldObject, source = arrowAsset } else nil
		if onTarget and arrowAsset ~= nil then
			ex, ey, angle = nil, nil, nil
		end
		edgeShown = ex ~= nil
		targetArrowShown = onTarget and arrowAsset == nil
		-- L-893 (v5.1, c) : la ligne au sol avec la flèche sur la cible, jamais avec la flèche de bord.
		if onTarget and root and target and groundAsset == nil then
			updatePath(pathEnd(root, worldObject, target))
		else
			updatePath(nil, nil)
		end
		if edge then
			setVisible(edge, edgeShown)
			if ex and ey and angle then
				edge.Position = UDim2.fromScale(ex, ey)
				edge.Rotation = angle + arrowTurn(edge)
			end
		end
		fallbackShown = objective.fallback and not hidden
	end

	-- Élément d'écran visé (Focus de TutorialController) : poings, objet de la barre, sac.
	local guiTarget: GuiObject? = nil
	if result.Gui == "Tool" and v5 and hint == "BreakFaster" then
		guiTarget = boughtSlot or toolSlot -- L-905 (6) : la case de l'arme achetée, pas les poings
	elseif result.Gui == "Tool" then
		guiTarget = toolSlot
	elseif result.Gui == "Item" then
		guiTarget = itemSlot
	elseif result.Gui == "Bag" then
		guiTarget = bag
	end
	local controller = sibling("TutorialController")
	if controller and type(controller.SetGuiTarget) == "function" then
		pcall(controller.SetGuiTarget, guiTarget)
	end
	-- L-905 (3 et 5, tuto v5) : la consigne en cours, pour la règle du rectangle sur la cible du monde (Tutorial.V5.World).
	if controller and type(controller.SetGuideKey) == "function" then
		pcall(controller.SetGuideKey, if v5 and not hidden then result.Key else nil)
	end

	-- Démonstration du geste (L-883 (1)) : le bout du doigt sur l'élément d'écran visé, sinon sur la cible du monde à l'écran
	-- (vitre, caisse, objet), sinon au milieu ; hors des zones du joystick et du saut. La boucle (tape, main qui s'efface à
	-- l'appui, anneau) tourne à chaque image (animateDemo).
	local demo = if result.Gestures and not hidden then result.Demo else nil
	local gesture = resolveGesture(demo ~= nil)
	if gesture then
		if gesture.gui.Enabled ~= (demo ~= nil) then
			gesture.gui.Enabled = demo ~= nil
		end
		local key = `{result.Key}|{demo or ""}`
		if key ~= Demo.Key then
			Demo.Key = key
			Demo.Since = clock
		end
		Demo.Name, Demo.Input = demo, input
		if demo then
			local x, y = 0.5, 0.55
			local px: Vector2? = nil
			if guiTarget and fix then
				-- L-905 correctif (2) : centre de l'élément moins l'origine de Root, les deux en AbsolutePosition (même repère pour
				-- tous les écrans) : plus 58 px trop haut entre deux écrans qui ignorent la barre de Roblox.
				local origin: Vector2 = if gesture.root then gesture.root.AbsolutePosition else gesture.gui.AbsolutePosition
				px = guiTarget.AbsolutePosition + guiTarget.AbsoluteSize / 2 - origin
			elseif guiTarget then
				px = screenPoint(guiTarget, gesture.gui)
			elseif demo ~= "Steps" then
				px = worldOnScreen(worldObject, target, gesture.gui)
			end
			local area = if gesture.root then gesture.root.AbsoluteSize else gesture.gui.AbsoluteSize
			if px and area.X > 0 and area.Y > 0 then
				x, y = px.X / area.X, px.Y / area.Y
			end
			Demo.X, Demo.Y = TutorialV4.SafePosition(x, y)
		end
	else
		Demo.Name = nil
	end

	-- Coins dorés sur la cible du monde ; cadenas de l'antivol ; enseigne de sa boutique.
	if result.Corners and target and not hidden then
		showCorners(worldObject, target, result.Pulse, result.Perimeter)
		Corners.Perimeter = result.Perimeter
	else
		hideCorners()
	end
	-- L-883 (2) : pendant l'antivol, BB_TutorialLock sur l'objet (secondes seules si le badge du jeu se voit) ; à la fin, le
	-- cadenas complet s'ouvre (animateLock), puis part.
	if result.Lock ~= nil and worldObject and not hidden then
		updateLock(worldObject, result.Lock, badgeShown(worldObject))
	elseif not (lockOpenAt ~= nil and hint == "TakeUnlocked" and not hidden) then
		hideLock()
	end
	-- Décision 13 : pendant l'antivol, le futur présentoir en fond discret.
	-- L-893 : la marque grise disparaît sans Features.TutorialV4Marks (le plus sobre).
	updateNextSpot(if hint == "WaitUnlock" and not hidden and marks then nextSpot() else nil)
	-- L-893 (v5.1) : l'enseigne BB_YourShop seulement avec les marques (la porte est éclairée à la place).
	updateShopSign(step >= 4 and step <= 7 and not ctx.insideShop and not hidden and marks)
	-- L-893 (v5.1) : voile et cadre sur la cible du monde, sauf la nuit, pendant RUN TO SAFETY! et sous la lampe.
	local tutorialApi = sibling("TutorialController")
	if tutorialApi and type(tutorialApi.SetFrameAllowed) == "function" then
		local dark = hint == "Night" or hint == "NightClosed" or hint == "GuardLight" or result.Key == "RunToSafety" or result.Key == "StreetOpens"
		pcall(tutorialApi.SetFrameAllowed, not dark)
	end
	-- Décision 5 : à la confirmation SAFE, la vignette vole vers sa vraie case (barre), sinon vers le sac.
	if flyPending then
		if not ctx.secured or hidden then
			flyPending = false
		else
			local destination = itemSlot or bag
			if destination and destination.Visible then
				flyPending = false
				pcall(startFly, itemImage(itemSlot, slotItemId or flyItemId), destination)
			end
		end
	end
end

-- À chaque image (L-883) : transition de la consigne, boucle de la démonstration, anneau, cadenas qui s'ouvre.
local function animate()
	if not on() then
		return
	end
	local clock = os.clock()
	local still = reducedMotion()
	animateText(clock, still)
	V7S.FillWait()
	animateDemo(clock, still)
	animateLock(clock, still)
	placeGround(clock, still) -- L-905 correctif (1) : à chaque image (rien sans consigne de déplacement)
	placeArrow3d(clock, still)
end

-- Lot dix-minutes (TutoAfterGuide) : consigne d'après le tuto "Shown" (à l'écran), "Wait" (demandée, retenue) ou nil ; lu par
-- TreadmillGoalController, qui lui laisse la place.
function TutorialV4Controller.AfterState(): string?
	return V7S.AfterState
end

function TutorialV4Controller.GetState(): { [string]: any }
	local guide = lastGuide
	return {
		On = on(),
		Key = if guide then guide.Key else nil,
		Text = if guide then guide.Text else nil,
		Sub = if guide then guide.Sub else nil,
		Gesture = if guide then guide.Gesture else nil,
		Demo = if guide then guide.Demo else nil,
		Gui = if guide then guide.Gui else nil,
		Corners = Corners.Shown,
		CornersFallback = Corners.Shown and Corners.Fallback,
		Input = lastInput,
		Edge = edgeShown,
		TargetArrow = targetArrowShown, -- L-893 : la flèche est au-dessus de la cible à l'écran (sinon au bord)
		Path = Path.Shown, -- L-893 (v5.1) : marques de la ligne au sol montrées
		Ground = Arrow3d.GroundCount, -- L-905 correctif (1) : chevrons 3D posés au sol
		Arrow3D = Arrow3d.Shown, -- L-905 correctif (1) : flèche rouge du monde posée
		Masked = maskPushed, -- L-905 correctif (4) : ADMIN et colonnes du HUD masqués
		Goal = if guide then guide.Goal else false,
		Fallback = fallbackShown,
		Aid = aidLevel, -- tranche 2 : aide graduée (0, 1 : geste démontré)
		Revalidate = if guide then guide.Revalidate else false,
		Shelter = shelterPoint, -- point hors lumière visé sous la lampe
		NextSpot = spotMark ~= nil and spotMark.Enabled,
		LockOpen = lockOpenAt ~= nil, -- L-883 : le cadenas s'ouvre (fondu vers LockOpen, puis le vert tient)
		Quiet = if guide then guide.Quiet else false, -- L-883 (E « près ») : consigne effacée, l'enseigne reste
		Perimeter = Corners.Shown and Corners.Perimeter, -- L-883 (D1, D2) : coins sur le périmètre de la plaque
		LockFull = lock ~= nil and lock.Enabled and lockFull, -- L-883 (C) : cadenas complet (sinon ses secondes seules)
		DemoShown = Demo.Name, -- L-883 : démonstration montrée (après le repli Steps et la nuit)
		ObjectiveText = wantedText, -- L-883 (5) : consigne demandée (la transition l'amène à l'écran)
		Mask = V7S.MaskShape, -- L-934 : masque posé ("", "v5", "v7", "v7bar")
		CheckHold = os.clock() < V7S.HoldUntil, -- L-934 (5) : coche en cours, l'ancienne consigne gardée
		Bonus = if os.clock() < V7S.BonusUntil then V7S.BonusText else nil, -- L-934 (6) : « +$X » sur la plaque
	}
end

function TutorialV4Controller.Start()
	if not Tutorial.Enabled then
		return
	end
	ProximityPromptService.PromptShown:Connect(function(prompt: ProximityPrompt)
		shownPrompt = prompt
	end)
	ProximityPromptService.PromptHidden:Connect(function(prompt: ProximityPrompt)
		if shownPrompt == prompt then
			shownPrompt = nil
		end
	end)
	-- Maintien du colis relâché trop tôt : « KEEP HOLDING UNTIL FULL » (section 07).
	-- Maintien d'une invite du tuto (colis, objet sorti) : progression de HoldRing.Fill (tranche 2).
	local function holdKind(prompt: ProximityPrompt): boolean
		local kind = promptKind(prompt)
		return kind == "OpenBox" or kind == "TakeShelf"
	end
	ProximityPromptService.PromptButtonHoldBegan:Connect(function(prompt: ProximityPrompt)
		if holdKind(prompt) then
			holdBegan = os.clock()
			Hold.Prompt = prompt
		end
	end)
	ProximityPromptService.PromptButtonHoldEnded:Connect(function(prompt: ProximityPrompt)
		local began = holdBegan
		holdBegan = nil
		Hold.Prompt = nil
		if began and holdKind(prompt) and os.clock() - began < prompt.HoldDuration - 0.05 then
			if promptKind(prompt) == "OpenBox" then
				releasedAt = os.clock()
			end
			Hold.ReleasedAt = os.clock() -- L-883 (1) : l'anneau revient à zéro en V4.RingReset s
			pendingMiss = "HoldReleased" -- aide graduée : maintien relâché trop tôt
		end
	end)
	ProximityPromptService.PromptTriggered:Connect(function(prompt: ProximityPrompt)
		if holdKind(prompt) then
			holdBegan = nil
			Hold.Prompt = nil
		end
	end)
	-- Aide graduée : appui sur le monde qui ne peut pas réussir (sans les poings, trop loin de la vitre, pose refusée). Clic
	-- gauche, R2, ou tape au tactile (TouchTap : un glisser de caméra n'en est pas un).
	local function worldPress()
		local guide = lastGuide
		if guide == nil or not on() then
			return
		end
		if guide.Key == "SelectFists" then
			pendingMiss = "NoTool"
		elseif guide.Key == "GetCloser" then
			pendingMiss = "TooFar"
		elseif guide.Key == "TryRing" then
			pendingMiss = "BadPlace"
		end
	end
	UserInputService.InputBegan:Connect(function(input: InputObject, processed: boolean)
		if not processed and (input.UserInputType == Enum.UserInputType.MouseButton1 or input.KeyCode == Enum.KeyCode.ButtonR2) then
			worldPress()
		end
	end)
	UserInputService.TouchTap:Connect(function(_positions: { Vector2 }, processed: boolean)
		if not processed then
			worldPress()
		end
	end)
	local elapsed = REFRESH
	RunService.Heartbeat:Connect(function(dt: number)
		local okAnim, errAnim = pcall(animate :: any)
		if not okAnim then
			warn(`[TutorialV4Controller] {errAnim}`)
		end
		elapsed += dt
		if elapsed >= REFRESH then
			elapsed = 0
			local ok, err = pcall(refresh :: any)
			if ok then
				ok, err = pcall(V7S.WalkOff :: any, os.clock())
			end
			if not ok then
				warn(`[TutorialV4Controller] {err}`)
			end
		end
	end)
end

return TutorialV4Controller
