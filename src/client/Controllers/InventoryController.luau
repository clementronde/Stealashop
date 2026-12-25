--!strict
-- InventoryController (L-079, L-089 points 2 et 3, L-091 point 6 ; client) : l'écran d'inventaire
-- UI_Inventory de Clément, qui remplace toute la barre d'outils de Roblox (décision de Clément du
-- 2026-11-10, L-079 : outil et batte compris, on les équipe depuis l'écran).
--
-- Rôle :
--   - barre Roblox coupée (StarterGui:SetCoreGuiEnabled(Backpack, false)) : plus aucun Tool montré en
--     bas de l'écran. L'outil de casse et la batte de ToolService restent des Tools, dans le Backpack ou
--     en main. Touches (comme les slots de l'ancienne barre, Balance.Hotbar) : 1 met l'outil de casse en
--     main ou le range, 2 la batte. Rien pendant un portage (attribut Carrying, CarryService). Une seule
--     écoute des touches 1 à 9, ici : quand la barre du bas UI_Hotbar est branchée (HotbarController,
--     L-095 point 6), elle reçoit chaque touche par SetSlotKeys et fait l'action de sa case ; sinon,
--     1 et 2 comme ci-dessus ;
--   - UI_HUD.InventoryButton ouvre l'écran (un 2e appui le ferme), CloseButton le ferme ; chaque
--     InventoryButton de UI_HUD est branché (colonne LeftRail sur PC, LeftRailTouch sur téléphone,
--     L-095). Ouverture et
--     fermeture animées par UI/Motion (groupe ScreenGroup de l'écran, Motion.SetCloser) ; les cartes sont
--     retirées une fois l'écran éteint ;
--   - onglets Tabs.ItemsTab, ToolsTab, PotionsTab (vague 52, a170 : BoxesTab et BoxesSection retirés, cachés
--     s'ils sont encore dans l'écran) : l'image Selected sur l'onglet choisi, sa
--     section (ItemsSection…) seule visible dans List. À la première ouverture, Items ; ensuite, le
--     dernier choisi. ScrollTrack suit la liste (même règle que l'Index v2, IndexController) ;
--   - état lu dans l'attribut InventoryState du Player (InventoryService, texte de Shared/InventoryState),
--     OwnedTools (ShopService), DisplaySlotsUnlocked (DisplayService) ; l'écran ouvert suit chaque
--     changement. Une carte par élément, clonée du Template de sa section dans son Cards, nommée
--     Item_<uid> ou Tool_<Id> (Tool_Bat pour la batte), LayoutOrder = rang :
--       Items  (les plus rentables d'abord) Icon = ICON_<ItemId> (Contract/Icons ; pas livrée : vide),
--              ItemName, RarityBar.Rarity, Rays et Glow à la couleur de la rareté, MutationTag caché sans
--              mutation (MutationLabel « BIG · GOLD »), Income (« +$12K/s », mutation comprise, sans les
--              bonus du joueur), DisplayedBadge sur un objet exposé. PlaceButton (objet de l'inventaire) →
--              PlaceItemAuto(uid) : le serveur le pose sur le présentoir libre le plus proche, sinon le
--              premier libre ; UnequipButton (objet exposé) → UnplaceItem(uid) : il revient dans
--              l'inventaire ;
--       Tools  outils possédés (Config/Tools, dans leur ordre), puis la batte : Icon = ICON_TOOL_<Id>
--              (ICON_TOOL_Bat pour la batte ; pas livrée : l'image du Template), ToolName, ToolStat
--              (« Power 20 » ; batte : « Stun 2s »). EquippedPill sur l'outil tenu en main, EquipButton sur
--              les autres : il met l'outil en main ; un outil possédé qui n'est pas l'outil de casse donné
--              passe d'abord par EquipTool(id) (ShopService, qui remplace le Tool), puis va en main dès
--              qu'il arrive. Un clic sur la carte de l'outil tenu le range ;
--       Potions  vague 33 (demande de Cantin du 2026-11-13) : les potions ramassées, dans l'ordre de
--              Config/Potions, une carte Potion_<Id> par type dont le stock (attribut PotionStock_<Id> du
--              Player, PotionService) est ≥ 1. Template de Clément s'il existe (PotionsSection.Cards.Template :
--              Icon = ICON_POT_<Id>, PotionName « SPEED POTION », Count « x3 », PotionStat « ×2 · 2:00 »
--              (Multiplier et Duration de Config/Potions, sans PotionTime), ActivePill + ActivePill.TimerLabel
--              pendant l'effet (attribut Potion_<Id>), UseButton) ; sinon (V0, rien créé dans son UI) une copie
--              du Template de ToolsSection : ToolName « SPEED POTION x3 », ToolStat « ×2 · 2:00 » ou
--              « Active 1:42 », EquipButton dit « USE », EquippedPill caché, Icon = ICON_POT_<Id> ou vide.
--              UseButton (EquipButton en V0) ou un clic sur la carte → UsePotion(Id) : le serveur vérifie le
--              stock et lance l'effet (une potion du même type déjà active ajoute sa durée). CountLabel =
--              nombre total de potions.
--     Un clic sur une carte fait ce que montre son bouton. HoverOutline est montré au survol ;
--   - Counter « 9 / 30 items » (objets non exposés / Balance.Display.InventoryMax), Displays
--     « 4 / 6 displays » (objets exposés / présentoirs débloqués), SectionCount.CountLabel de chaque
--     section = son nombre de cartes ; EquipBestButton → EquipBest ;
--   - mode pose d'un objet sous antivol (vague 52, a170 : plus de colis ; PlaceButton de sa carte, sans Tool
--     en main) : l'écran se ferme, l'outil tenu est rangé, un aperçu fantôme (une pièce translucide de la
--     taille d'un objet posé, Config.Unbox.BoxFootprint, tournée comme la parcelle) suit le point visé sous le curseur ou
--     le doigt : vert si la pose a des chances de passer (dans le volume Bounds de SA boutique, sol assez
--     plat au niveau du bas de Bounds, à portée), rouge sinon. Un clic ou un appui sur le monde envoie
--     PlaceBox(uid, point visé) et joue Place (contrat 2.4) ; le serveur revérifie tout et répond par
--     un Notify en cas de refus (le mode reste, pour réessayer). a432 (Cantin, 24/11 : « plus de carré ») : avec
--     Config/Unbox.PlaceGhost = false (V0), l'aperçu n'est plus montré (aucune pièce BoxGhost) ; la visée (Aim,
--     AimValid de GetState) est toujours calculée, le clic pose au point visé et un refus du serveur reste un Notify
--     « Warning » (toast et son UI_Deny). true : l'aperçu d'avant. Clics répétés (vague 25) : un clic à moins
--     de PLACE_MOVE studs du point déjà envoyé, moins de PLACE_GUARD s après, est ignoré (une seule
--     demande PlaceBox par double clic ; visée ailleurs, le nouvel essai part). Fin du mode : objet posé (il quitte
--     l'inventaire), touche Q (V0), écran rouvert, outil pris (1, 2, écran), portage, mort ;
--     a419 (Features.Gamepad) : à la manette, le point visé est le centre de l'écran (la caméra vise), Config/Gamepad.Place
--     (R2) pose, ButtonB quitte le mode comme Q ;
--     Clément, précisé par Cantin (14/12, Features.ClickToPlace / ClickToPlaceDev, lu à chaque clic) : le joueur dans SA
--     boutique (HumanoidRootPart dans l'emprise de Bounds), un clic ou un appui n'importe où (hors bouton d'UI : processed)
--     pose l'objet tenu : sous antivol (mode pose, ou en main sans lui), PlaceBox au point sous ses pieds, quel que soit le
--     point visé ; libre en main (HeldItemService), PlaceItemAuto (présentoir libre le plus proche ; aucun : le Notify
--     habituel). Hors de sa boutique, tuto en cours (attribut TutorialStep > 0) dont l'indice (TutorialController) n'est pas
--     PlaceFloorItem pour le sol ou DisplayUnlocked pour le présentoir, manette (R2 : centre de l'écran), interrupteur
--     coupé : comme avant ;
--     Cantin 18/12 (Features.AutoFloorPlace / AutoFloorPlaceDev, lu à chaque pose ; prioritaire sur ClickToPlace pour le
--     sol) : dans SA boutique (hors tuto, ou indice PlaceFloorItem), un objet sous antivol se pose au premier clic, appui
--     ou R2 (mode pose, ou en main) avec le point visé (ses pieds s'il ne vise rien) comme simple préférence, et dès son
--     PlaceButton (PlaceItem compris) avec ses pieds, sans mode pose ; le serveur choisit la place au rez-de-chaussée
--     (UnboxService, Shared/AutoFloorSpot). Aucun aperçu au sol. Hors de sa boutique ou coupé : comme avant ;
--   - outil de casse mis en main tout seul près d'une vitrine (L-092 point 2c, réponse de Clément du
--     2026-11-11 : sur téléphone, sans barre Roblox, on ne le sortait que par l'écran). Toutes les TICK s,
--     si le HumanoidRootPart arrive à Balance.Hit.Range (portée d'un coup) ou moins de la boîte d'une
--     vitrine cassable (`Window` d'un modèle taggé NPCStore, ou d'une parcelle PlayerPlot d'un autre
--     joueur ; WindowId, MaxHP > 0, pas Broken, attributs de WindowService), sans rien en main (ni outil,
--     ni batte), sans portage (Carrying) ni mode pose : l'outil de casse du Backpack passe en main
--     (Humanoid:EquipTool, permis côté client, aucun remote). Une seule fois par approche : rangé exprès
--     (ou autre chose en main à l'arrivée), il n'est pas remis tant que le joueur n'est pas reparti à
--     plus de Balance.Hit.ServerMaxDistance de toute vitrine cassable, puis revenu. Jamais rien n'est
--     retiré de la main. Agent a142 : un objet de l'inventaire tenu en main (HeldItemService) ne compte pas
--     pour « quelque chose en main » : l'outil de casse le remplace (le serveur range l'objet).
--   - vague 31 (L-112) : un objet sous antivol de l'inventaire (champ AntiTheft de l'état, InventoryService) se
--     pose au sol de sa boutique par ce mode pose (PlaceBox avec son uid ; son PlaceButton, un
--     clic sur sa carte, PlaceItem et la barre du bas lancent ce mode au lieu de PlaceItemAuto). Au sol, il
--     n'est plus dans l'état ; UnboxController montre son antivol et son invite de reprise.
--   - vague 34 (L-127, Clément) : point 4, sur la carte d'un objet sous antivol, le voile AntiTheft (caché par
--     Clément) est montré et AntiTheft.LockLabel dit la durée de l'antivol, qui ne démarre qu'à la pose au sol
--     (Config/ShelfOpen.AntiTheft[rareté], « 0:30 ») ; PlaceButton reste montré et cliquable. Point 3, la
--     pastille CardAlert (cartes d'ItemsSection) est montrée quand la carte demande une
--     action, avec le battement de son UIScale Pulse (1 → 1,15 → 1 en 0,8 s) : objet de l'inventaire sous
--     antivol (à poser) ou libre avec un présentoir libre (à exposer). Éteinte (Scale remis à 1) dès que l'action est faite.
--   - a478 (L-380, Clément 25/11 : « le bouton inventaire n'ouvre pas le display ») : l'inventaire revient. Avec
--     Config/Displayed.InventoryScreen (Features.InventoryScreen, ou InventoryScreenDev dans le jeu DEV), le bouton du sac
--     UI_Hotbar.Bar.InventoryButton ouvre et ferme cet écran (DisplayedController lui passe le clic, HasScreen) ; sans
--     UI_Inventory dans PlayerGui, il ouvre encore les objets exposés. L'écran entre dans le groupe « Menu »
--     (Config/Displayed.ScreenGroup, attribut ScreenGroup posé s'il n'en a pas). Nouveaux éléments, tous facultatifs
--     (absents : rien ne change) :
--       ItemsSection.Cards.Template.HoldButton  objet de l'inventaire pas exposé : en main (remote HoldItem,
--              HeldItemService revérifie tout ; l'écran se ferme), ou rangé s'il y est déjà ;
--       ItemsSection.Cards.Template.HeldPill    montré sur l'objet tenu en main ;
--       ItemsSection.Cards.Template.SellButton  montré seulement si l'écran a Confirm : remplit Confirm (ItemIcon,
--              ItemRarity, ItemName, SellPrice « for ... » puis « for $X », Config/Displayed.Sell) et demande le prix
--              (DisplayedSellAsk → DisplayedSellPrice, PawnShopService : prix du comptoir du receleur) ;
--       Confirm (caché) avec YesButton (une fois le prix reçu → DisplayedSell, réponse DisplayedSold) et NoButton.
--     Objet invendable, refus, NoButton, fermeture de l'écran : Confirm se cache, rien ne change. Mêmes remotes et
--     mêmes contrôles serveur que la vente depuis UI_Displayed (a314).
--   - L-394 / L-741 (Features.PlayerTitles / PlayerTitlesDev, lu au démarrage) : onglet Tabs.TitlesTab et section
--     TitlesSection (Cards.Template : TitleName, TitleDesc, EquipButton, EquippedPill), une carte par titre possédé
--     (attribut TitlesOwned posé par PlayerTitleService), dans l'ordre de Config/Titles. TitleName prend le texte et le
--     style du titre (BB_PlayerTag.TitleStyles/<Id>, MutationFxController.StyleTextWith), TitleDesc sa description.
--     EquipButton : remote EquipTitle(id) ; sur la carte du titre montré (attribut PlayerTitle), EquippedPill est montré
--     et EquipButton caché ; un clic sur cette carte retire le titre (EquipTitle("")). Le serveur revérifie tout.
--     Interrupteur coupé : TitlesTab et TitlesSection cachés (comme l'ancien onglet Boxes).
-- Rien de ce qui compte ne se décide ici : chaque bouton envoie un uid ou un Id que le serveur revérifie.
-- Seuls sont touchés (2.2, « Libre pour Ironix ») : Enabled de l'écran, les textes, la visibilité, les
-- cartes clonées (nom, ordre), l'image de leur icône et la teinte (ImageColor3) de leurs rayons, le
-- défilement de la liste, la position et la hauteur de ScrollTrack ; jamais un style de Clément. Écran
-- recréé (ResetOnSpawn) : rebranché, fermé.
--
-- API (client) :
--   InventoryController.Open() / Close() / Toggle()
--   InventoryController.SelectTab(name)        "Items", "Tools", "Potions" ou "Titles" (L-741)
--   InventoryController.StartPlacing(itemUid)  mode pose de cet objet sous antivol (barre de commande, bancs)
--   InventoryController.EquipBest()            demande au serveur de poser ses meilleurs objets
--   InventoryController.GetState() -> { Open, Tab, Placing, Aim, AimValid, Items, Tools, Potions, Loaded }
--       Potions : nombre total de potions dans l'inventaire (vague 33)
--   InventoryController.UsePotion(id)          UsePotion(id), comme le bouton d'une carte de potion
--   InventoryController.HasScreen() -> boolean  a478 : UI_Inventory est dans PlayerGui (branché au passage)
--   InventoryController.IsOpen() -> boolean     a478 : l'écran est ouvert
--   InventoryController.Sell(itemUid)           a478 : comme SellButton (Confirm montré, prix demandé)
--   InventoryController.ConfirmSell() / CancelSell()   a478 : comme YesButton / NoButton
--   InventoryController.GetSellState() -> { Uid: string?, Price: number?, Sending: boolean, Shown: boolean }   (bancs)
--       Loaded : l'état de l'inventaire lu vient du profil chargé (attribut InventoryState posé)
-- Pour la barre du bas (HotbarController, L-095 point 6) : la même source et les mêmes actions.
--   InventoryController.GetInventory() -> InventoryState.State   état lu dans l'attribut (à ne pas modifier)
--   InventoryController.GetTools() -> { Breaking: Tool?, Bat: Tool?, Held: Tool? }
--   InventoryController.ToggleBreakingTool() / ToggleBat()       comme les touches 1 et 2 : en main ou rangé
--   InventoryController.PlaceItem(itemUid)     PlaceItemAuto, comme le PlaceButton d'une carte d'objet
--   InventoryController.HoldItem(itemUid)      agent a142 : l'objet en main (remote HoldItem, HeldItemService),
--       ou rangé s'il y était ; sous antivol, avec le mode pose au sol. Rien pendant un portage
--   InventoryController.GetHeldItem() -> string?   uid de l'objet tenu en main (Tool HeldItemUid), nil sinon
--   InventoryController.StopPlacing()         fin du mode pose
--   InventoryController.NeedsAction(uid) -> boolean   vague 34 : pastille « ! » de cette carte (voir plus bas)
--   InventoryController.OnChanged(fn) -> déconnexion
--       fn() après chaque changement de l'état, du mode pose, de l'outil en main ou du Backpack
--   InventoryController.SetSlotKeys(handler?)  handler(index) -> boolean : la touche 1 à 9 (index) a-t-elle
--       été traitée ? nil (défaut) : touches 1 et 2 d'origine
--   InventoryController.SetCardDrag(hooks?)    vague 25 (glisser une carte vers la barre du bas) :
--       hooks.Press(key, frame, input, list) à chaque appui (clic gauche ou doigt) sur une carte (key = son
--       nom, Item_<uid>, Tool_<Id>, Tool_Bat ; list = le ScrollingFrame List) ;
--       hooks.Suppress() -> boolean : vrai juste après un glisser, le clic de la carte (ou de son bouton)
--       est alors ignoré. nil (défaut) : rien

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local StarterGui = game:GetService("StarterGui")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = Shared:WaitForChild("Config")
-- Cantin 29/11 (bug 2) : Config/Weight.HugeSize (Features.HugeWeightSize / HugeWeightSizeDev) ; illisible : coupé.
local HUGE_SIZE: boolean = (function(): boolean
	local ok, on = pcall(function(): boolean
		local module = Config:FindFirstChild("Weight")
		return module ~= nil and (require(module :: any) :: any).HugeSize == true
	end)
	return ok and on == true
end)()
-- Cantin 10/12 au soir (Features.PlaceOnUpperFloor / PlaceOnUpperFloorDev) : Shared/UpperFloorPlace, pose sur le sol de
-- l'étage (même règle qu'UnboxService.findFloor) ; absent (bancs à liste de modules fixe) : le sol du bas, comme avant.
local UpperFloorPlace: any = (function(): any
	local found = Shared:FindFirstChild("UpperFloorPlace")
	if found == nil or not found:IsA("ModuleScript") then
		return nil
	end
	local ok, module = pcall(require, found)
	return if ok and type(module) == "table" and type((module :: any).Level) == "function" then module else nil
end)()
-- L-755 point 4 (Cantin 11/12, Features.PlaceRayIgnoreShell) : le rayon de visée de la pose ignore le toit et les murs de la
-- boutique (Shared/PlaceRay) ; absent (bancs à liste de modules fixe) : un seul rayon, comme avant.
local PlaceRay: any = (function(): any
	local found = Shared:FindFirstChild("PlaceRay")
	if found == nil or not found:IsA("ModuleScript") then
		return nil
	end
	local ok, module = pcall(require, found)
	return if ok and type(module) == "table" and type((module :: any).Cast) == "function" then module else nil
end)()
local Balance = require(Config:WaitForChild("Balance"))
local Bat = require(Config:WaitForChild("Bat"))
-- a478 : textes de vente, groupe « Menu » (facultatif : bancs à liste de modules fixe).
local DisplayedConfig: any = (function(): any
	local module = Config:FindFirstChild("Displayed")
	if module and module:IsA("ModuleScript") then
		local ok, result = pcall(require, module)
		if ok and type(result) == "table" then
			return result
		end
	end
	return {}
end)()
local HeldItem = require(Config:WaitForChild("HeldItem"))
local Items = require(Config:WaitForChild("Items"))
local Mutations = require(Config:WaitForChild("Mutations"))
local Potions = require(Config:WaitForChild("Potions"))
local Rarities = require(Config:WaitForChild("Rarities"))
local Tools = require(Config:WaitForChild("Tools"))
local Titles = require(Config:WaitForChild("Titles")) -- L-741
local LiveFeatures = require(Shared:WaitForChild("LiveFeatures")) -- L-741 : Features.PlayerTitles
local Unbox = require(Config:WaitForChild("Unbox"))
local ShelfOpen = require(Config:WaitForChild("ShelfOpen"))
local AlertBadge = require(Shared:WaitForChild("AlertBadge"))
-- L-1057 (Features.MomentSounds, UI/MomentCues) : Item_Remove quand le serveur a retiré l'objet. Absent (bancs à liste de modules fixe) : comme avant.
local cues: any = (function(): any
	local ui = script.Parent:FindFirstChild("UI")
	local module = if ui then ui:FindFirstChild("MomentCues") else nil
	if module == nil or not module:IsA("ModuleScript") then
		return nil
	end
	local ok, result = pcall(require, module :: any)
	return if ok and type(result) == "table" then result else nil
end)()
local Format = require(Shared:WaitForChild("Format"))
-- F-048 : repli signalé en DEV (Shared/FallbackSignal) ; module absent (faux arbres des bancs) : rien.
local FallbackSignal: any = (function(): any
	local module = Shared:FindFirstChild("FallbackSignal")
	return if module then (require :: any)(module) else { On = function() return false end, Report = function() end, Withdraw = function() end }
end)()
local InventoryState = require(Shared:WaitForChild("InventoryState"))
local Gamepad = require(Shared:WaitForChild("Gamepad")) -- a419 : pose au sol à la manette
local Contract = Shared:WaitForChild("Contract")
local Find = require(Contract:WaitForChild("Find"))
local Icons = require(Contract:WaitForChild("Icons"))
local Motion = require(script.Parent:WaitForChild("UI"):WaitForChild("Motion"))

type AnimationApi = {
	PlayPlayer: (name: string) -> AnimationTrack?,
}

-- "Items", "Tools" ou "Potions" (TAB_ORDER ; une chaîne : l'ancien solveur suit mal les unions de
-- chaînes fixes).
type TabName = string

-- Ce qu'une carte fait au clic, selon ce qu'elle montre (remis à chaque peinture).
type Handlers = {
	Card: (() -> ())?,
	PlaceButton: (() -> ())?,
	UnequipButton: (() -> ())?,
	EquipButton: (() -> ())?,
	UseButton: (() -> ())?,
	HoldButton: (() -> ())?, -- a478
	SellButton: (() -> ())?, -- a478
}

-- Une carte clonée.
type CardView = {
	frame: GuiObject,
	refs: { [string]: Instance? }, -- éléments de la carte, par chemin (CARD_PARTS)
	handlers: Handlers,
	connections: { RBXScriptConnection },
}

-- Une section de List et son onglet.
type Section = {
	tab: TabName,
	frame: GuiObject?,
	cards: Instance?, -- cadre Cards (UIGridLayout de Clément)
	template: GuiObject?,
	borrowed: boolean, -- vague 33 : Potions sans Template de Clément, cartes V0 sur celui de ToolsSection
	count: Instance?, -- SectionCount.CountLabel
	button: Instance?, -- Tabs.<Nom>Tab
	selected: GuiObject?,
	views: { [string]: CardView },
}

-- Écran branché.
type Screen = {
	gui: ScreenGui,
	list: Instance?,
	track: GuiObject?,
	trackPosition: UDim2, -- place et taille posées par Clément : la piste du curseur
	trackSize: UDim2,
	counter: Instance?,
	displays: Instance?,
	confirm: GuiObject?, -- a478 : confirmation de vente (facultative)
	sections: { [TabName]: Section },
	connections: { RBXScriptConnection },
}

-- Une carte d'outil (outil de casse possédé, ou la batte).
type ToolCard = {
	key: string,
	toolId: string?, -- nil pour la batte
	name: string,
	stat: string,
	icon: string, -- nom passé à Icons.get (« TOOL_Hammer »)
}

-- Glisser une carte vers la barre du bas (HotbarController, vague 25).
type CardDrag = {
	Press: (key: string, frame: GuiObject, input: InputObject, list: Instance?) -> (),
	Suppress: () -> boolean,
}

-- Mode pose d'un colis.
type Placing = {
	uid: string,
	connections: { RBXScriptConnection },
}

-- Contrat 2.2 (tableau UI_Inventory).
local SCREEN = "UI_Inventory"
local HUD = "UI_HUD"
local HUD_BUTTON = "InventoryButton"
-- Vague 52 (a170) : l'onglet Boxes est retiré (plus de colis dans l'inventaire) ; s'il est encore dans l'écran
-- de Clément, BoxesTab et BoxesSection sont cachés (bind).
-- L-738 (Clément « Potion retiré du v1 », Cantin 10/12) : potions retirées de ce serveur (Config/Potions.On, Features.Potions) :
-- pas d'onglet Potions ; PotionsTab et PotionsSection de Clément sont cachés comme l'ancien onglet Boxes.
local TAB_ORDER: { TabName } = if Potions.On then { "Items", "Tools", "Potions" } else { "Items", "Tools" }
local OLD_BOX_PARTS: { string } = if Potions.On then { "Tabs.BoxesTab", "BoxesSection" } else { "Tabs.BoxesTab", "BoxesSection", "Tabs.PotionsTab", "PotionsSection" }
-- L-394 / L-741 : onglet des titres avec Features.PlayerTitles (ou PlayerTitlesDev dans le jeu DEV) ; coupé, TitlesTab et
-- TitlesSection de Clément sont cachés comme l'ancien onglet Boxes.
local TITLES_ON = LiveFeatures.On("PlayerTitles")
if TITLES_ON then
	table.insert(TAB_ORDER, "Titles")
else
	table.insert(OLD_BOX_PARTS, "Tabs.TitlesTab")
	table.insert(OLD_BOX_PARTS, "TitlesSection")
end
local CARD_PARTS: { [TabName]: { string } } = {
	-- Vague 34 (L-127 points 3 et 4) : AntiTheft, AntiTheft.LockLabel, CardAlert et son UIScale Pulse en fin de liste.
	-- a478 (L-380) : HoldButton, HeldPill et SellButton, facultatifs.
	Items = { "Icon", "ItemName", "RarityBar.Rarity", "Rays", "Glow", "MutationTag", "MutationTag.MutationLabel", "Income", "DisplayedBadge", "PlaceButton", "UnequipButton", "HoverOutline", "AntiTheft", "AntiTheft.LockLabel", "CardAlert", "CardAlert.Pulse", "HoldButton", "HeldPill", "SellButton" },
	Tools = { "Icon", "ToolName", "ToolStat", "Rays", "Glow", "EquipButton", "EquippedPill", "HoverOutline" },
	-- Vague 33 : noms demandés à Clément (Template de PotionsSection), puis ceux du Template de ToolsSection
	-- pris en V0 tant qu'il n'existe pas.
	Potions = { "Icon", "PotionName", "PotionStat", "Count", "UseButton", "ActivePill", "ActivePill.TimerLabel", "Rays", "Glow", "HoverOutline", "ToolName", "ToolStat", "EquipButton", "EquipButton.EquipLabel", "EquippedPill" },
	-- L-394 / L-741 : cartes de titre (UI_Inventory.Root.Window.List.TitlesSection.Cards.Template de Clément).
	Titles = { "TitleName", "TitleDesc", "EquipButton", "EquippedPill", "HoverOutline" },
}
local CARD_BUTTONS = { "PlaceButton", "UnequipButton", "EquipButton", "UseButton", "HoldButton", "SellButton" }
-- a478 (L-380) : confirmation de vente, groupe de menus, textes du prix (comme UI_Displayed, Config/Displayed).
local CONFIRM = "Confirm"
local GROUP_ATTRIBUTE = "ScreenGroup" -- même nom que Controllers/UI/Motion
local SCREEN_GROUP: string = if type(DisplayedConfig.ScreenGroup) == "string" then DisplayedConfig.ScreenGroup else ""
local SELL_TEXTS = DisplayedConfig.Sell or { PriceText = "for %s", WaitText = "for ..." }
local PREVIEW_PREFIX = "Preview_"
local TOOL_ICON_PREFIX = "TOOL_" -- « ICON_TOOL_Hammer » (L-090)
local BAT_KEY = "Bat" -- carte Tool_Bat, icône ICON_TOOL_Bat (nom confirmé par Clément, L-092 2a)

-- Attributs posés par les services serveur (lus sans require).
local PLOT_TAG = "PlayerPlot"
local OWNER_ATTRIBUTE = "OwnerUserId" -- PlotService
local OWNED_ATTRIBUTE = "OwnedTools" -- ShopService : « Fists,Wrench »
local SLOTS_ATTRIBUTE = "DisplaySlotsUnlocked" -- DisplayService
local CARRYING_ATTRIBUTE = "Carrying" -- CarryService
local TOOL_ID_ATTRIBUTE = "ToolId" -- ToolService : l'outil de casse
local BAT_ATTRIBUTE = "BatTool" -- ToolService : la batte
local BAT_HIDDEN_ATTRIBUTE = "BatHidden" -- L-824 (ToolService) : batte retenue pendant le tuto, pas de carte Tool_Bat
local BOUNDS = "Bounds"
local NPC_STORE_TAG = "NPCStore" -- contrat 2.1 (vitrines à casser, avec les parcelles PlayerPlot)
local WINDOW_NAME = "Window" -- enfant obligatoire (10.4)
local WINDOW_ID_ATTRIBUTE = "WindowId" -- WindowService
local MAX_HP_ATTRIBUTE = "MaxHP" -- WindowService
local BROKEN_ATTRIBUTE = "Broken" -- WindowService
local GHOST_NAME = "BoxGhost"
-- ClickToPlace (Clément, 14/12) : étape du tuto (TutorialService ; 0 ou absent : pas de tuto) et indices qui attendent
-- la pose au sol, puis l'objet en main sur un présentoir (TutorialController.GetState().Hint).
local TUTORIAL_STEP_ATTRIBUTE = "TutorialStep"
local CLICK_FLOOR_HINT = "PlaceFloorItem"
local CLICK_DISPLAY_HINT = "DisplayUnlocked"

-- Textes, en anglais (L-036). V0 proposés, absents du doc, sur les exemples de la maquette de Clément
-- (« 9 / 30 items », « 4 / 6 displays », « Power 20 », « 0:42 ») ; la batte n'a pas de
-- puissance : sa carte dit son étourdissement (Config/Bat).
local COUNTER_TEXT = "%d / %d items"
local DISPLAYS_TEXT = "%d / %d displays"
local TOOL_STAT = "Strength %s"
local BAT_STAT = "Stun %ss"
local TIMER_TEXT = "%d:%02d"
-- Vague 33, V0 proposés, absents du doc : textes des cartes de potion.
local POTION_NAME = "%s POTION"
local POTION_COUNT = "x%d"
local POTION_ACTIVE = "Active %s"
local USE_TEXT = "USE" -- EquipButton du Template d'outil pris en V0
local POTION_ICON_PREFIX = "POT_" -- « ICON_POT_Speed » (Potion.Model), à demander à Clément

-- Touches des anciens slots de la barre (1 à 9).
local SLOT_KEYS: { Enum.KeyCode } = {
	Enum.KeyCode.One,
	Enum.KeyCode.Two,
	Enum.KeyCode.Three,
	Enum.KeyCode.Four,
	Enum.KeyCode.Five,
	Enum.KeyCode.Six,
	Enum.KeyCode.Seven,
	Enum.KeyCode.Eight,
	Enum.KeyCode.Nine,
}
local TOOL_KEY = SLOT_KEYS[Balance.Hotbar.ToolSlot]
local BAT_KEY_CODE = SLOT_KEYS[Balance.Hotbar.BatSlot]
-- V0 proposés, absents du doc : touche qui quitte le mode pose ; attente (s) de l'outil demandé à
-- EquipTool avant de renoncer à le mettre en main ; cadence (s) des minuteurs des colis ; garde (s)
-- contre un double envoi du même bouton ; hauteur minimale du curseur ScrollTrack (part de sa piste,
-- comme l'Index v2).
local CANCEL_KEY = Enum.KeyCode.Q
local PENDING_TOOL_TIME = 3
local TICK = 0.25
local SEND_GUARD = 0.5
-- V0 proposés, absents du doc (vague 25) : un clic de pose à moins de PLACE_MOVE studs du point déjà
-- envoyé pour ce colis, moins de PLACE_GUARD s après, est un clic répété (ignoré) ; visée ailleurs (après
-- un refus), il part.
local PLACE_GUARD = 1
local PLACE_MOVE = 2
local TRACK_MIN_SHARE = 0.1
-- Aperçu de l'objet posé (couleurs de la planche 10.6 ; portée acceptée par le serveur, PlaceBox).
local REACH = Unbox.PromptDistance + Unbox.ReachTolerance
local AIM_DISTANCE = 200 -- studs : longueur du rayon de visée (V0)
local GHOST_TRANSPARENCY = 0.6 -- V0
local GHOST_OK = Color3.fromHex("#35C93B") -- vert « acheter / OK », planche 10.6
local GHOST_BAD = Color3.fromHex("#E8413C") -- rouge « fermer », planche 10.6
-- Outil mis en main près d'une vitrine (L-092 2c) : arrivée à la portée d'un coup, départ au-delà de la
-- distance acceptée par le serveur pour HitWindow (l'écart évite un va-et-vient à la limite).
local AUTO_EQUIP_NEAR = Balance.Hit.Range
local AUTO_EQUIP_FAR = Balance.Hit.ServerMaxDistance

local IS_STUDIO = RunService:IsStudio()

local InventoryController = {}

local localPlayer = Players.LocalPlayer
local net: any = nil
local animation: AnimationApi? = nil
local screen: Screen? = nil
local isOpen = false
local tab: TabName = "Items"
local state: InventoryState.State = { Items = {} }
local loaded = false -- état lu dans un attribut InventoryState posé (profil chargé)
local plot: Model? = nil
local watchedPlots: { [Instance]: RBXScriptConnection } = {}
local placing: Placing? = nil
local ghost: BasePart? = nil
local lastAim: Vector3? = nil
local lastAimValid = false
local pendingTool: string? = nil
local pendingToolUntil = 0
local sentAt: { [string]: number } = {}
local tickToken = 0
local textures: { [string]: string } = {}
local missingIcons: { [string]: boolean } = {}
local preloaded: { [string]: boolean } = {} -- textures déjà téléchargées (Icons.preload)
local reported: { [string]: boolean } = {}
local characterConnections: { RBXScriptConnection } = {}
local backpackConnections: { RBXScriptConnection } = {}
local listeners: { () -> () } = {} -- OnChanged (barre du bas)
local slotKeys: ((index: number) -> boolean)? = nil -- SetSlotKeys (barre du bas)
local cardDrag: CardDrag? = nil -- SetCardDrag (barre du bas, vague 25)
local placeSentAt: { [string]: { at: number, point: Vector3 } } = {} -- uid de l'objet → dernier PlaceBox
local nearWindow = false -- dans la zone d'une vitrine cassable (L-092 2c)
local autoEquipDone = false -- déjà servi pendant cette approche : rien de plus tant qu'il n'est pas reparti

-- Une ligne de sortie par sujet, en Studio seulement.
local function reportOnce(key: string, message: string)
	if IS_STUDIO and not reported[key] then
		reported[key] = true
		print(message)
	end
end

-- Prévient les abonnés d'OnChanged (barre du bas) ; une erreur chez l'un n'arrête pas les autres.
local function changed()
	for _, listener in table.clone(listeners) do
		local ok, message: any = pcall(listener)
		if not ok then
			reportOnce("listener", `[Inventory] abonné d'OnChanged en erreur : {message}`)
		end
	end
end

local function loadAnimationController(): AnimationApi?
	local folder = script.Parent
	local module = if folder then folder:FindFirstChild("AnimationController") else nil
	if module == nil or not module:IsA("ModuleScript") then
		return nil
	end
	local ok, result = pcall(require, module)
	if ok and type(result) == "table" then
		return result :: any
	end
	return nil
end

local function playAnimation(name: string)
	local anim = animation
	if anim then
		pcall(anim.PlayPlayer, name)
	end
end

------------------------------------------------------------------------------
-- Outils d'écran
------------------------------------------------------------------------------

local function isImage(inst: Instance?): boolean
	return inst ~= nil and (inst:IsA("ImageLabel") or inst:IsA("ImageButton"))
end

local function guiObject(root: Instance?, path: string): GuiObject?
	if root == nil then
		return nil
	end
	local found = Find.path(root, path)
	return if found and found:IsA("GuiObject") then found :: GuiObject else nil
end

-- Texte affiché d'un élément : le sien (TextLabel, TextButton, TextBox), sinon celui de son premier
-- TextLabel.
local function textHolder(element: Instance?): Instance?
	if element == nil then
		return nil
	end
	if element:IsA("TextLabel") or element:IsA("TextButton") or element:IsA("TextBox") then
		return element
	end
	return element:FindFirstChildWhichIsA("TextLabel", true)
end

local function setText(element: Instance?, text: string)
	local holder = textHolder(element)
	if holder then
		local label = holder :: any
		if label.Text ~= text then
			label.Text = text
		end
	end
end

local function setVisible(element: Instance?, visible: boolean)
	if element and element:IsA("GuiObject") and (element :: GuiObject).Visible ~= visible then
		(element :: GuiObject).Visible = visible
	end
end

-- a119 (L-127 point 5) : style de la mutation sur MutationTag (dégradé, couleurs, mouvement), joué par
-- MutationFxController s'il est chargé ; sans lui, l'étiquette garde le style de Clément.
local mutationFx: any = false
local function loadMutationFx(): any
	if mutationFx == false then
		mutationFx = nil
		local module = script.Parent:FindFirstChild("MutationFxController")
		if module and module:IsA("ModuleScript") then
			local ok, result = pcall(require, module)
			if ok and type(result) == "table" then
				mutationFx = result
			end
		end
	end
	return mutationFx
end
local function styleMutationTag(tag: Instance?, label: Instance?, mutation: any)
	local styler = loadMutationFx()
	if styler then
		styler.StyleTag(tag, label, mutation)
	end
end
-- L-741 : style d'un titre (BB_PlayerTag.TitleStyles/<Id>) sur TitleName d'une carte ; style nil : remis comme avant.
local function styleTitleName(label: Instance?, style: Instance?)
	local styler = loadMutationFx()
	if styler then
		styler.StyleTextWith(label, style)
	end
end

local function setImage(element: Instance?, image: string)
	if isImage(element) then
		local target = element :: any
		if target.Image ~= image then
			target.Image = image
		end
	end
end

local function tint(element: Instance?, color: Color3)
	if isImage(element) then
		(element :: any).ImageColor3 = color
	end
end

-- Vrai juste après un glisser vers la barre du bas (SetCardDrag) : le clic qui le termine ne compte pas.
local function dragJustEnded(): boolean
	local hooks = cardDrag
	if hooks == nil then
		return false
	end
	local ok, result = pcall(hooks.Suppress)
	return ok and result == true
end

-- Clic sur un élément : Activated pour un bouton, sinon toucher ou clic gauche sur le cadre.
local function onClick(element: Instance?, handler: () -> ()): RBXScriptConnection?
	if element == nil then
		return nil
	end
	if element:IsA("GuiButton") then
		return Motion.Activated(element :: GuiButton):Connect(function()
			if not dragJustEnded() then
				handler()
			end
		end)
	end
	if element:IsA("GuiObject") then
		return (element :: GuiObject).InputBegan:Connect(function(input: InputObject)
			local inputType = input.UserInputType
			if inputType == Enum.UserInputType.MouseButton1 or inputType == Enum.UserInputType.Touch then
				if not dragJustEnded() then
					handler()
				end
			end
		end)
	end
	return nil
end

local function hover(element: Instance?)
	if element and element:IsA("GuiButton") then
		Motion.Hover(element :: GuiButton)
	end
end

-- Image de l'icône ICON_<name> (une recherche par nom et par session), nil si elle n'est pas livrée.
local function textureOf(name: string): string?
	local known = textures[name]
	if known ~= nil or missingIcons[name] then
		return known
	end
	local texture = Icons.get(name)
	if texture ~= nil then
		textures[name] = texture
	else
		missingIcons[name] = true
		reportOnce(`icon:{name}`, `[Inventory] icône {Icons.name(name)} pas livrée : carte sans cette image`)
	end
	return texture
end

-- Un bouton n'envoie pas deux fois la même demande en SEND_GUARD s.
local function canSend(key: string): boolean
	local now = os.clock()
	if (sentAt[key] or -math.huge) + SEND_GUARD > now then
		return false
	end
	sentAt[key] = now
	return true
end

------------------------------------------------------------------------------
-- Personnage, outils en main
------------------------------------------------------------------------------

local function isCarrying(): boolean
	return localPlayer:GetAttribute(CARRYING_ATTRIBUTE) ~= nil
end

local function humanoidOf(): Humanoid?
	local character = localPlayer.Character
	local humanoid = if character then character:FindFirstChildOfClass("Humanoid") else nil
	if humanoid and humanoid.Health > 0 then
		return humanoid
	end
	return nil
end

local function isBreakingTool(inst: Instance): boolean
	return inst:IsA("Tool") and inst:GetAttribute(TOOL_ID_ATTRIBUTE) ~= nil
end

local function isBatTool(inst: Instance): boolean
	return inst:IsA("Tool") and inst:GetAttribute(BAT_ATTRIBUTE) == true
end

-- Premier Tool qui répond à `test`, en main d'abord, puis dans le Backpack.
local function findTool(test: (Instance) -> boolean): Tool?
	for _, container in { localPlayer.Character, localPlayer:FindFirstChildOfClass("Backpack") } :: { Instance? } do
		if container then
			for _, child in container:GetChildren() do
				if test(child) then
					return child :: Tool
				end
			end
		end
	end
	return nil
end

-- Agent a142 : le Tool d'un objet de l'inventaire tenu en main (HeldItemService), jamais un outil.
local function isHeldItem(inst: Instance): boolean
	return inst:IsA("Tool") and inst:GetAttribute(HeldItem.ToolAttribute) ~= nil
end

-- Uid de l'objet tenu en main en ce moment (Tool dans le personnage), nil sinon.
local function heldItemUid(): string?
	local character = localPlayer.Character
	if character then
		for _, child in character:GetChildren() do
			if isHeldItem(child) then
				local uid = child:GetAttribute(HeldItem.ToolAttribute)
				return if type(uid) == "string" then uid else nil
			end
		end
	end
	return nil
end

local function isHeld(tool: Tool?): boolean
	local character = localPlayer.Character
	return tool ~= nil and character ~= nil and tool.Parent == character
end

local stopPlacing: () -> ()

local function equip(tool: Tool)
	local humanoid = humanoidOf()
	if humanoid == nil or isCarrying() then
		return
	end
	stopPlacing()
	humanoid:EquipTool(tool)
end

local function unequip()
	local humanoid = humanoidOf()
	if humanoid then
		humanoid:UnequipTools()
	end
end

-- Touche 1 ou 2 : en main, ou rangé s'il y était.
local function toggleTool(test: (Instance) -> boolean)
	local tool = findTool(test)
	if tool == nil then
		return
	end
	if isHeld(tool) then
		unequip()
	else
		equip(tool)
	end
end

-- Carte d'outil : l'outil de casse donné va en main (ou se range s'il y est) ; un autre outil possédé est
-- d'abord équipé par le serveur (EquipTool), puis mis en main à son arrivée.
local function useToolCard(card: ToolCard)
	if not canSend("ToolCard:" .. card.key) then
		return -- un double clic (ou le bouton et sa carte) ne met pas l'outil en main pour le ranger aussitôt
	end
	if card.toolId == nil then
		toggleTool(isBatTool)
		return
	end
	local current = findTool(isBreakingTool)
	if current and current:GetAttribute(TOOL_ID_ATTRIBUTE) == card.toolId then
		toggleTool(isBreakingTool)
		return
	end
	if net == nil or isCarrying() or not canSend("EquipTool:" .. card.key) then
		return
	end
	pendingTool = card.toolId
	pendingToolUntil = os.clock() + PENDING_TOOL_TIME
	net.Client.EquipTool:Fire(card.toolId)
end

-- Un Tool arrive dans le Backpack : l'outil demandé par la carte va en main.
local function onBackpackChild(child: Instance)
	local wanted = pendingTool
	if wanted == nil or not isBreakingTool(child) or child:GetAttribute(TOOL_ID_ATTRIBUTE) ~= wanted then
		return
	end
	pendingTool = nil
	if os.clock() <= pendingToolUntil then
		task.defer(function()
			if child.Parent ~= nil and not isHeld(child :: Tool) then
				equip(child :: Tool)
			end
		end)
	end
end

local function watchBackpack()
	for _, connection in backpackConnections do
		connection:Disconnect()
	end
	table.clear(backpackConnections)
	local backpack = localPlayer:FindFirstChildOfClass("Backpack")
	if backpack then
		table.insert(
			backpackConnections,
			backpack.ChildAdded:Connect(function(child: Instance)
				onBackpackChild(child)
				changed()
			end)
		)
		table.insert(
			backpackConnections,
			backpack.ChildRemoved:Connect(function()
				changed()
			end)
		)
	end
	changed()
end

------------------------------------------------------------------------------
-- Barre Roblox
------------------------------------------------------------------------------

local function hideHotbar()
	local ok, err = pcall(function()
		StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.Backpack, false)
	end)
	if not ok then
		reportOnce("hotbar", `[Inventory] barre d'outils de Roblox pas coupée : {err}`)
	end
end

------------------------------------------------------------------------------
-- Sa boutique, visée et aperçu du colis
------------------------------------------------------------------------------

local function findPlot(): Model?
	for _, inst in CollectionService:GetTagged(PLOT_TAG) do
		if inst:IsA("Model") and inst:GetAttribute(OWNER_ATTRIBUTE) == localPlayer.UserId then
			return inst :: Model
		end
	end
	return nil
end

local function updatePlot()
	plot = findPlot()
end

local function watchPlot(inst: Instance)
	if watchedPlots[inst] then
		return
	end
	watchedPlots[inst] = inst:GetAttributeChangedSignal(OWNER_ATTRIBUTE):Connect(updatePlot)
	updatePlot()
end

local function unwatchPlot(inst: Instance)
	local connection = watchedPlots[inst]
	if connection then
		connection:Disconnect()
		watchedPlots[inst] = nil
	end
	updatePlot()
end

local function boundsOf(current: Model?): BasePart?
	if current == nil then
		return nil
	end
	local found = Find.path(current, BOUNDS)
	return if found ~= nil and found:IsA("BasePart") then found :: BasePart else nil
end

-- Le point touché est-il à la hauteur d'un sol de la boutique (bas, ou étage visé), sur une face tournée vers le haut ?
-- (La part de looksValid qui dit « sol » ; PlaceRay s'en sert pour écarter toit et murs.)
local function atFloorLevel(bounds: BasePart, root: BasePart, point: Vector3, normal: Vector3): boolean
	local p = bounds.CFrame:PointToObjectSpace(point)
	local half = bounds.Size / 2
	local bottom = bounds.CFrame:PointToWorldSpace(Vector3.new(p.X, -half.Y, p.Z))
	-- Cantin 10/12 au soir : à l'étage, visé plus près de son sol : le sol de l'étage (coupé : le sol du bas, comme avant).
	local level = bottom
	local upper = if UpperFloorPlace ~= nil then UpperFloorPlace.Level(plot, bottom) else nil
	if upper ~= nil and UpperFloorPlace.Aims(bottom, upper, point.Y, root.Position.Y) then
		level = upper
	end
	return normal.Y >= Unbox.FloorMinNormalY and math.abs(point.Y - level.Y) <= Unbox.FloorTolerance
end

-- Point du monde sous (x, y) à l'écran (par défaut : le curseur, ou le dernier appui), et sa normale.
local function aim(x: number?, y: number?): (Vector3?, Vector3?)
	local camera = Workspace.CurrentCamera
	if camera == nil then
		return nil, nil
	end
	local screenX, screenY = x, y
	local center = (screenX == nil or screenY == nil) and Gamepad.IsActive() -- a419 : à la manette, le centre de l'écran
	if center then
		local size = camera.ViewportSize
		screenX, screenY = size.X / 2, size.Y / 2
	elseif screenX == nil or screenY == nil then
		local ok, mouse = pcall(function()
			return localPlayer:GetMouse()
		end)
		if not ok or mouse == nil then
			return nil, nil
		end
		screenX, screenY = mouse.X, mouse.Y
	end
	local ray = if center
		then camera:ViewportPointToRay(screenX :: number, screenY :: number)
		else camera:ScreenPointToRay(screenX :: number, screenY :: number)
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	local ignore: { Instance } = {}
	local character = localPlayer.Character
	if character then
		table.insert(ignore, character)
	end
	local current = ghost
	if current then
		table.insert(ignore, current)
	end
	params.FilterDescendantsInstances = ignore
	local result: RaycastResult?
	local shellBounds = boundsOf(plot)
	local root = if character then character:FindFirstChild("HumanoidRootPart") else nil
	if PlaceRay ~= nil and shellBounds ~= nil and root ~= nil and root:IsA("BasePart") then
		-- L-755 point 4 : toit et murs de la boutique écartés (interrupteur coupé : un seul rayon, comme avant).
		result = PlaceRay.Cast(Workspace, ray.Origin, ray.Direction * AIM_DISTANCE, params, plot, function(point: Vector3, normal: Vector3): boolean
			return atFloorLevel(shellBounds, root :: BasePart, point, normal)
		end)
	else
		result = Workspace:Raycast(ray.Origin, ray.Direction * AIM_DISTANCE, params)
	end
	if result == nil then
		return nil, nil
	end
	return result.Position, result.Normal
end

-- La pose a-t-elle des chances de passer (règle du serveur, en plus simple : voir l'en-tête) ?
local function looksValid(point: Vector3, normal: Vector3): boolean
	local bounds = boundsOf(plot)
	local character = localPlayer.Character
	local root = if character then character:FindFirstChild("HumanoidRootPart") else nil
	if bounds == nil or root == nil or not root:IsA("BasePart") then
		return false
	end
	local p = bounds.CFrame:PointToObjectSpace(point)
	local half = bounds.Size / 2
	local margin = Unbox.EdgeMargin + math.max(Unbox.BoxFootprint.X, Unbox.BoxFootprint.Z) / 2
	if math.abs(p.X) > half.X - margin or math.abs(p.Z) > half.Z - margin then
		return false
	end
	if not atFloorLevel(bounds, root :: BasePart, point, normal) then
		return false
	end
	-- Cantin 29/11 (bug 2, Config/Weight.HugeSize ; même règle qu'UnboxService.findFloor) : dans sa boutique, on pose où
	-- on clique, sans la portée.
	if HUGE_SIZE then
		local r = bounds.CFrame:PointToObjectSpace((root :: BasePart).Position)
		if math.abs(r.X) <= half.X and math.abs(r.Z) <= half.Z then
			return true
		end
	end
	return ((root :: BasePart).Position - point).Magnitude <= REACH
end

local function hideGhost()
	local current = ghost
	if current then
		current.Parent = nil
	end
end

local function showGhost(point: Vector3, valid: boolean)
	local current = ghost
	if current == nil then
		local part = Instance.new("Part")
		part.Name = GHOST_NAME
		part.Size = Unbox.BoxFootprint
		part.Anchored = true
		part.CanCollide = false
		part.CanTouch = false
		part.CanQuery = false
		part.CastShadow = false
		part.Material = Enum.Material.SmoothPlastic
		part.Transparency = GHOST_TRANSPARENCY
		ghost = part
		current = part
	end
	local part = current :: BasePart
	local rotation = if plot then (plot :: Model):GetPivot().Rotation else CFrame.identity
	part.CFrame = CFrame.new(point) * rotation * CFrame.new(0, part.Size.Y / 2, 0)
	part.Color = if valid then GHOST_OK else GHOST_BAD
	part.Parent = Workspace
end

local function updateAim()
	if placing == nil then
		hideGhost()
		return
	end
	local point, normal = aim()
	lastAim = point
	if point == nil or normal == nil then
		lastAimValid = false
		hideGhost()
		return
	end
	lastAimValid = looksValid(point, normal)
	-- Cantin 18/12 (AutoFloorPlace) : la place est choisie par le serveur, l'aperçu au point visé tromperait : caché.
	if Unbox.PlaceGhost == true and not LiveFeatures.On("AutoFloorPlace") then
		showGhost(point, lastAimValid)
	else
		hideGhost() -- a432 (Cantin, 24/11) : plus de carré au sol ; Aim et AimValid restent lus (GetState)
	end
end

------------------------------------------------------------------------------
-- Mode pose d'un objet sous antivol
------------------------------------------------------------------------------

-- Vague 31 (L-112) : objet sous antivol de l'inventaire (à poser au sol de sa boutique) ; vague 52 (a170) : le
-- seul qui se pose encore (plus de colis).
local function isAntiTheftItem(uid: string): boolean
	for _, item in state.Items do
		if item.Uid == uid then
			return item.AntiTheft == true and item.Slot == nil
		end
	end
	return false
end

stopPlacing = function()
	local current = placing
	if current == nil then
		return
	end
	placing = nil
	for _, connection in current.connections do
		connection:Disconnect()
	end
	lastAim, lastAimValid = nil, false
	hideGhost()
	changed()
end

-- Clément, précisé par Cantin (14/12, Features.ClickToPlace / ClickToPlaceDev, lu à chaque clic) : dans SA boutique, un clic
-- ou un toucher n'importe où pose l'objet tenu (sous antivol : au sol à ses pieds ; libre : présentoir libre le plus proche).
-- Faux (interrupteur coupé, hors de sa boutique, étape du tuto qui attend autre chose) : comme avant.
local function tutorialHint(): string?
	local module = script.Parent:FindFirstChild("TutorialController")
	if module == nil or not module:IsA("ModuleScript") then
		return nil
	end
	local ok, hint = pcall(function(): any
		return (require(module :: any) :: any).GetState().Hint
	end)
	return if ok and type(hint) == "string" then hint else nil
end

-- Dans SA boutique (HumanoidRootPart dans l'emprise de Bounds, étage compris), hors tuto ou à l'étape qui attend cette pose.
local function shopPlaceOn(tutorialWants: string): boolean
	local bounds = boundsOf(plot)
	local character = localPlayer.Character
	local root = if character then character:FindFirstChild("HumanoidRootPart") else nil
	if bounds == nil or root == nil or not root:IsA("BasePart") then
		return false
	end
	local r = bounds.CFrame:PointToObjectSpace((root :: BasePart).Position)
	local half = bounds.Size / 2
	if math.abs(r.X) > half.X or math.abs(r.Z) > half.Z then
		return false -- hors de sa boutique
	end
	-- Tuto en cours (attribut de TutorialService) : seulement à l'étape qui attend cette pose-là.
	local step = localPlayer:GetAttribute(TUTORIAL_STEP_ATTRIBUTE)
	if type(step) == "number" and step > 0 then
		return tutorialHint() == tutorialWants
	end
	return true
end

local function clickPlaceOn(tutorialWants: string): boolean
	return LiveFeatures.On("ClickToPlace") and shopPlaceOn(tutorialWants)
end

-- Cantin 18/12 (Features.AutoFloorPlace / AutoFloorPlaceDev, lu à chaque pose) : dans SA boutique, l'objet sous antivol se
-- pose au premier clic ou appui n'importe où (et dès son PlaceButton) ; le serveur choisit la place au sol du
-- rez-de-chaussée, le point visé n'est qu'une préférence. Faux (coupé, hors de sa boutique, étape du tuto qui attend autre
-- chose) : comme avant.
local function autoPlaceOn(): boolean
	return LiveFeatures.On("AutoFloorPlace") and shopPlaceOn(CLICK_FLOOR_HINT)
end

-- Point du sol sous les pieds du personnage (le serveur cherche lui-même le sol à l'aplomb).
local function feetPoint(): Vector3?
	local humanoid = humanoidOf()
	local root = if humanoid then humanoid.RootPart else nil
	if humanoid == nil or root == nil then
		return nil
	end
	return root.Position - Vector3.new(0, root.Size.Y / 2 + humanoid.HipHeight, 0)
end

local function sendFloorPlace(uid: string, point: Vector3)
	if net == nil then
		return
	end
	local now = os.clock()
	local last = placeSentAt[uid]
	if last and last.at + PLACE_GUARD > now and (last.point - point).Magnitude < PLACE_MOVE then
		return -- clic répété au même endroit : la première demande est en route
	end
	placeSentAt[uid] = { at = now, point = point }
	net.Client.PlaceBox:Fire(uid, point)
	playAnimation("Place")
end

-- Cantin 18/12 (AutoFloorPlace) : PlaceButton d'un objet sous antivol dans sa boutique : posé tout de suite, sans mode pose
-- (préférence : ses pieds ; le serveur choisit la place). false : rien d'envoyé, le mode pose d'avant.
local function autoPlaceNow(uid: string): boolean
	if not isAntiTheftItem(uid) or isCarrying() or not autoPlaceOn() then
		return false
	end
	local feet = feetPoint()
	if feet == nil then
		return false
	end
	stopPlacing()
	sendFloorPlace(uid, feet)
	return true
end

local function placeAt(current: Placing, x: number?, y: number?)
	if placing ~= current or net == nil then
		return
	end
	if autoPlaceOn() then
		-- Cantin 18/12 (AutoFloorPlace) : le point visé (ou ses pieds, visée dans le vide) n'est qu'une préférence.
		local preferred = aim(x, y) or feetPoint()
		if preferred ~= nil then
			sendFloorPlace(current.uid, preferred)
		end
		return
	end
	if x ~= nil and clickPlaceOn(CLICK_FLOOR_HINT) then
		local feet = feetPoint()
		if feet ~= nil then
			sendFloorPlace(current.uid, feet) -- ClickToPlace : à ses pieds, où que vise le clic
		end
		return
	end
	local point = aim(x, y)
	if point == nil then
		return
	end
	sendFloorPlace(current.uid, point)
end

local function startPlacing(uid: string)
	stopPlacing()
	if not isAntiTheftItem(uid) or isCarrying() or humanoidOf() == nil then
		return
	end
	unequip() -- un clic ne doit pas aussi frapper avec l'outil tenu
	local current: Placing = { uid = uid, connections = {} }
	placing = current
	table.insert(current.connections, RunService.RenderStepped:Connect(updateAim))
	table.insert(
		current.connections,
		UserInputService.InputBegan:Connect(function(input: InputObject, processed: boolean)
			if processed then
				return
			end
			local pad = Gamepad.Config() -- a419 : R2 pose au centre de l'écran, ButtonB quitte (nil sans Features.Gamepad)
			if input.UserInputType == Enum.UserInputType.MouseButton1 then
				placeAt(current, input.Position.X, input.Position.Y)
			elseif input.KeyCode == CANCEL_KEY or (pad ~= nil and input.KeyCode == pad.Back) then
				stopPlacing()
			elseif pad ~= nil and input.KeyCode == pad.Place then
				placeAt(current, nil, nil)
			end
		end)
	)
	table.insert(
		current.connections,
		UserInputService.TouchTap:Connect(function(positions: { Vector2 }, processed: boolean)
			local first = positions[1]
			if not processed and first then
				placeAt(current, first.X, first.Y)
			end
		end)
	)
	updateAim()
	changed()
end

------------------------------------------------------------------------------
-- Ce que l'écran montre
------------------------------------------------------------------------------

local function readState()
	local text = localPlayer:GetAttribute(InventoryState.Attribute)
	state = InventoryState.Decode(text)
	loaded = text ~= nil -- profil chargé : l'état lu est complet (barre du bas, vague 25)
	local current = placing
	if current and not isAntiTheftItem(current.uid) then
		stopPlacing() -- posé (ou disparu) : fin du mode pose
	end
	changed()
end

local function ownedSet(): { [string]: boolean }
	local set: { [string]: boolean } = {}
	local value = localPlayer:GetAttribute(OWNED_ATTRIBUTE)
	if type(value) == "string" then
		for id in string.gmatch(value, "[^,]+") do
			set[id] = true
		end
	else
		set[Tools.DefaultId] = true -- avant le profil : les poings seuls (possédés au départ)
	end
	return set
end

-- L-645 (Features.AurasRemoved, Config/AuraMerge, relu à chaque liste) : puissance de l'arme en jeu, compensée quand les
-- auras sont retirées ; sans le module (bancs à liste de modules fixe), celle de Config/Tools.
local auraMergeModule: any = nil
local function toolPower(def: Tools.Tool): number
	if auraMergeModule == nil then
		local ok, result = pcall(function(): any
			local module = Config:FindFirstChild("AuraMerge")
			return if module ~= nil then (require :: any)(module) else nil
		end)
		auraMergeModule = if ok and type(result) == "table" then result else false
	end
	return if auraMergeModule ~= false then auraMergeModule.ToolPower(def) else def.Power
end

local function toolCards(): { ToolCard }
	local owned = ownedSet()
	local list: { ToolCard } = {}
	local function add(def: Tools.Tool?)
		if def == nil or not owned[def.Id] then
			return
		end
		local power = Tools.PowerSource(def.Id, function(id: string): boolean
			return owned[id] == true
		end) or def
		table.insert(list, {
			key = def.Id :: string,
			toolId = def.Id :: string,
			name = string.upper(def.DisplayName),
			stat = string.format(TOOL_STAT, Format.short(toolPower(power))),
			icon = TOOL_ICON_PREFIX .. def.Id,
		})
	end
	for _, def in Tools.List do
		add(def)
	end
	add(Tools.ById[Tools.NightWeapon.Id]) -- L-1043 : l'arme de nuit, après celles de la boutique
	if localPlayer:GetAttribute(BAT_HIDDEN_ATTRIBUTE) == true then
		return list -- L-824
	end
	table.insert(list, {
		key = BAT_KEY,
		toolId = nil,
		name = string.upper(Bat.DisplayName),
		stat = string.format(BAT_STAT, Format.short(Bat.StunDuration)),
		icon = TOOL_ICON_PREFIX .. BAT_KEY,
	})
	return list
end

local function timerText(seconds: number): string
	local whole = math.max(0, math.ceil(seconds))
	return string.format(TIMER_TEXT, whole // 60, whole % 60)
end

local function serverNow(): number
	return Workspace:GetServerTimeNow()
end

------------------------------------------------------------------------------
-- Pastilles « ! » des cartes (vague 34, L-127 point 3)
------------------------------------------------------------------------------

-- CardAlert de Clément (caché dans Studio) : montré quand la carte demande une action, éteint quand l'action est faite
-- (L-127 point 3). Allumage et battement de son UIScale Pulse (1 → 1,15 → 1 en 0,8 s) : Shared/AlertBadge,
-- comme les pastilles de la colonne de gauche et de l'Index (vague 37, a122).

-- Présentoirs libres (débloqués moins objets exposés).
local function freeDisplays(): number
	local displayed = 0
	for _, entry in state.Items do
		if entry.Slot ~= nil then
			displayed += 1
		end
	end
	local unlocked = localPlayer:GetAttribute(SLOTS_ATTRIBUTE)
	local slots = if type(unlocked) == "number" then unlocked else Balance.Display.StartSlots
	return math.max(0, slots - displayed)
end

-- V0 proposé, absent du doc (règle de L-127 : « objet à poser, ou débloqué et prêt à exposer ») : un objet de
-- l'inventaire sous antivol (à poser au sol de sa boutique), ou libre avec au moins un présentoir libre.
local function itemNeedsAction(entry: InventoryState.ItemEntry, free: number): boolean
	if entry.Slot ~= nil then
		return false
	end
	return entry.AntiTheft == true or free > 0
end

------------------------------------------------------------------------------
-- Cartes
------------------------------------------------------------------------------

local function destroyView(view: CardView)
	for _, connection in view.connections do
		connection:Disconnect()
	end
	AlertBadge.Set(view.refs.CardAlert, false) -- la pastille ne bat plus (cartes recréées)
	view.frame:Destroy()
end

local function clearCards(current: Screen)
	for _, section in current.sections do
		for key, view in section.views do
			destroyView(view)
			section.views[key] = nil
		end
	end
end

local function newView(section: Section, key: string): CardView?
	local template = section.template
	local parent = section.cards
	if template == nil or parent == nil then
		return nil
	end
	local clone: Instance? = template:Clone()
	if clone == nil then
		return nil -- Archivable = false : rien à cloner
	end
	local frame = clone :: GuiObject
	frame.Name = key
	local refs: { [string]: Instance? } = {}
	for _, path in CARD_PARTS[section.tab] do
		refs[path] = Find.path(frame, path)
	end
	local view: CardView = { frame = frame, refs = refs, handlers = {}, connections = {} }
	local function keep(connection: RBXScriptConnection?)
		if connection then
			table.insert(view.connections, connection)
		end
	end
	keep(onClick(frame, function()
		local handler = view.handlers.Card
		if handler then
			handler()
		end
	end))
	-- Appui sur la carte : peut-être le début d'un glisser vers la barre du bas (vague 25).
	keep(frame.InputBegan:Connect(function(input: InputObject)
		local hooks = cardDrag
		local inputType = input.UserInputType
		if hooks and (inputType == Enum.UserInputType.MouseButton1 or inputType == Enum.UserInputType.Touch) then
			local current = screen
			local ok, message: any = pcall(hooks.Press, key, frame, input, if current then current.list else nil)
			if not ok then
				reportOnce("cardDrag", `[Inventory] glisser d'une carte : {message}`)
			end
		end
	end))
	for _, name in CARD_BUTTONS do
		local button = refs[name]
		if button then
			hover(button)
			keep(onClick(button, function()
				local handler: (() -> ())? = (view.handlers :: any)[name]
				if handler then
					handler()
				end
			end))
		end
	end
	local outline = refs.HoverOutline
	if outline and frame:IsA("GuiObject") then
		setVisible(outline, false)
		keep(frame.MouseEnter:Connect(function()
			setVisible(outline, true)
		end))
		keep(frame.MouseLeave:Connect(function()
			setVisible(outline, false)
		end))
	end
	frame.Visible = true
	frame.Parent = parent
	return view
end

local close: () -> ()

-- Objet de l'inventaire posé sur un présentoir libre (PlaceItemAuto) : PlaceButton, clic sur la carte,
-- case de la barre du bas. Le serveur choisit le présentoir et revérifie tout.
local function placeItem(uid: string)
	if net and canSend("PlaceItemAuto:" .. uid) then
		net.Client.PlaceItemAuto:Fire(uid)
	end
end

------------------------------------------------------------------------------
-- a478 (L-380) : vente depuis une carte, avec la confirmation Confirm (YES / NO), comme UI_Displayed (a314)
------------------------------------------------------------------------------

local selling: { uid: string, price: number?, sending: boolean }? = nil

local function confirmOf(): GuiObject?
	local current = screen
	return if current then current.confirm else nil
end

-- Confirm se cache, la vente en cours est oubliée (rien n'est demandé au serveur).
local function hideConfirm()
	selling = nil
	setVisible(confirmOf(), false)
end

local function writePrice(price: number?)
	local confirm = confirmOf()
	if confirm then
		setText(Find.path(confirm, "SellPrice"), if price then string.format(SELL_TEXTS.PriceText, Format.money(price)) else SELL_TEXTS.WaitText)
	end
end

-- SellButton : Confirm rempli pour l'objet `uid` et montré ; le prix est demandé au serveur, qui décide de tout.
local function openConfirm(uid: string)
	local confirm = confirmOf()
	if confirm == nil or net == nil then
		return
	end
	local entry: InventoryState.ItemEntry? = nil
	for _, item in state.Items do
		if item.Uid == uid then
			entry = item
		end
	end
	local def = if entry then Items.ById[entry.ItemId] else nil
	if def == nil then
		return
	end
	local rarity = Rarities.ById[def.Rarity]
	local texture = textureOf(def.Id)
	if texture then
		setImage(Find.path(confirm, "ItemIcon"), texture)
	end
	setText(Find.path(confirm, "ItemRarity"), if rarity then rarity.DisplayNameUpper else def.Rarity)
	setText(Find.path(confirm, "ItemName"), string.upper(def.DisplayName))
	selling = { uid = uid, price = nil, sending = false }
	writePrice(nil)
	if not confirm.Visible then
		confirm.Visible = true
		pcall(Motion.Show, confirm)
	end
	net.Client.DisplayedSellAsk:Fire(uid)
end

-- YesButton : la vente part, une fois le prix du serveur reçu (et une seule fois).
local function confirmSell()
	local current = selling
	if current == nil or current.price == nil or current.sending or net == nil then
		return
	end
	current.sending = true
	net.Client.DisplayedSell:Fire(current.uid)
end

-- Réponse à DisplayedSellAsk (aussi celles demandées par UI_Displayed : ignorées si ce n'est pas notre objet).
local function onSellPrice(uid: string, price: number, sellable: boolean)
	local current = selling
	if current == nil or current.uid ~= uid then
		return
	end
	if not sellable then
		hideConfirm()
		return
	end
	current.price = price
	writePrice(price)
end

-- Réponse à DisplayedSell : Confirm se cache ; vendu, la carte part avec l'état de l'inventaire.
local function onSold(uid: string, _amount: number, _sold: boolean)
	local current = selling
	if current ~= nil and current.uid == uid then
		hideConfirm()
	end
end

local function paintItem(view: CardView, entry: InventoryState.ItemEntry, free: number)
	local def = Items.ById[entry.ItemId]
	if def == nil then
		return
	end
	local refs = view.refs
	local rarity = Rarities.ById[def.Rarity]
	setImage(refs.Icon, textureOf(def.Id) or "")
	if rarity then
		tint(refs.Rays, rarity.Color)
		tint(refs.Glow, rarity.Color)
		setText(refs["RarityBar.Rarity"], rarity.DisplayNameUpper)
	end
	setText(refs.ItemName, string.upper(def.DisplayName))
	local label = Mutations.Label({ Size = entry.Size, Effect = entry.Effect })
	setVisible(refs.MutationTag, label ~= nil)
	if label then
		setText(refs["MutationTag.MutationLabel"], label)
	end
	styleMutationTag(refs.MutationTag, refs["MutationTag.MutationLabel"], if label then { Size = entry.Size, Effect = entry.Effect } else nil)
	setText(refs.Income, Format.income(entry.Income))
	local displayed = entry.Slot ~= nil
	setVisible(refs.DisplayedBadge, displayed)
	setVisible(refs.PlaceButton, not displayed)
	setVisible(refs.UnequipButton, displayed)
	local uid = entry.Uid
	local antiTheft = entry.AntiTheft == true and not displayed
	-- Vague 34 (L-127 point 4) : voile AntiTheft de Clément sur l'icône ; LockLabel = la durée de l'antivol, qui
	-- ne démarre qu'au sol (Config/ShelfOpen.AntiTheft[rareté], sans le raccourci de Fast Open). PlaceButton reste.
	setVisible(refs.AntiTheft, antiTheft)
	if antiTheft then
		local seconds = ShelfOpen.AntiTheft[def.Rarity]
		if seconds then
			setText(refs["AntiTheft.LockLabel"], timerText(seconds))
		end
	end
	AlertBadge.Set(refs.CardAlert, itemNeedsAction(entry, free))
	local function place()
		if antiTheft then
			-- Vague 31 (L-112) : sous antivol, il se pose au sol de sa boutique (mode pose, comme un colis).
			close()
			if not autoPlaceNow(uid) then -- Cantin 18/12 (AutoFloorPlace) : dans sa boutique, posé tout de suite
				startPlacing(uid)
			end
			return
		end
		placeItem(uid)
	end
	local function unplace()
		if net and canSend("UnplaceItem:" .. uid) then
			if cues then
				cues.ItemRemoved(uid)
			end
			net.Client.UnplaceItem:Fire(uid)
		end
	end
	view.handlers.PlaceButton = if displayed then nil else place
	view.handlers.UnequipButton = if displayed then unplace else nil
	view.handlers.Card = if displayed then unplace else place
	-- a478 (L-380) : en main (objet pas exposé : HeldItemService refuse un exposé) et vente (s'il y a Confirm).
	local held = heldItemUid() == uid
	setVisible(refs.HoldButton, not displayed)
	setVisible(refs.HeldPill, held)
	view.handlers.HoldButton = if displayed then nil else function()
		if not held then
			close() -- l'objet arrive en main : on le voit
		end
		InventoryController.HoldItem(uid)
	end
	local canSell = confirmOf() ~= nil
	setVisible(refs.SellButton, canSell)
	view.handlers.SellButton = if canSell then function()
		openConfirm(uid)
	end else nil
end

local function paintTool(view: CardView, card: ToolCard, held: Tool?)
	local refs = view.refs
	local texture = textureOf(card.icon)
	if texture then
		setImage(refs.Icon, texture) -- pas livrée : l'image du Template reste
	end
	setText(refs.ToolName, card.name)
	setText(refs.ToolStat, card.stat)
	local inHand = false
	if held then
		if card.toolId == nil then
			inHand = isBatTool(held)
		else
			inHand = isBreakingTool(held) and held:GetAttribute(TOOL_ID_ATTRIBUTE) == card.toolId
		end
	end
	setVisible(refs.EquipButton, not inHand)
	setVisible(refs.EquippedPill, inHand)
	local function use()
		useToolCard(card)
	end
	view.handlers.EquipButton = if inHand then nil else use
	view.handlers.Card = use
end

-- Vague 33 : une potion de l'inventaire (stock lu dans l'attribut PotionStock_<Id>).
type PotionCard = {
	potion: Potions.Potion,
	count: number,
}

local function stockOf(id: string): number
	local value = localPlayer:GetAttribute(Potions.StockAttributePrefix .. id)
	return if type(value) == "number" and value > 0 then math.floor(value) else 0
end

local function potionCards(): { PotionCard }
	local list: { PotionCard } = {}
	for _, potion in Potions.List do
		local count = stockOf(potion.Id)
		if count > 0 then
			table.insert(list, { potion = potion, count = count })
		end
	end
	return list
end

local function potionTotal(cards: { PotionCard }): number
	local total = 0
	for _, card in cards do
		total += card.count
	end
	return total
end

local function usePotion(id: string)
	if Potions.On and net and Potions.ById[id] ~= nil and canSend("UsePotion:" .. id) then
		net.Client.UsePotion:Fire(id)
	end
end

local function paintPotion(view: CardView, card: PotionCard, borrowed: boolean, now: number)
	local refs = view.refs
	local potion = card.potion
	local texture = textureOf(POTION_ICON_PREFIX .. potion.Id)
	if texture then
		setImage(refs.Icon, texture)
	elseif borrowed then
		setImage(refs.Icon, "") -- pas l'icône d'un outil sur une potion
	end
	local endsAt = localPlayer:GetAttribute(Potions.AttributePrefix .. potion.Id)
	local remaining = if type(endsAt) == "number" then endsAt - now else 0
	local active = remaining > 0
	local clock = timerText(potion.Duration)
	local multiplier = potion.Multiplier
	local effect = if multiplier then `×{string.format("%g", multiplier)} · {clock}` else clock
	local name = string.format(POTION_NAME, string.upper(potion.DisplayName))
	local count = string.format(POTION_COUNT, card.count)
	local function use()
		usePotion(potion.Id)
	end
	if borrowed then
		setText(refs.ToolName, `{name} {count}`)
		setText(refs.ToolStat, if active then string.format(POTION_ACTIVE, timerText(remaining)) else effect)
		setText(refs["EquipButton.EquipLabel"] or refs.EquipButton, USE_TEXT)
		setVisible(refs.EquipButton, true)
		setVisible(refs.EquippedPill, false)
		view.handlers.EquipButton = use
	else
		setText(refs.PotionName, name)
		setText(refs.Count, count)
		setText(refs.PotionStat, effect)
		setVisible(refs.ActivePill, active)
		if active then
			setText(refs["ActivePill.TimerLabel"], timerText(remaining))
		end
		setVisible(refs.UseButton, true)
		view.handlers.UseButton = use
	end
	view.handlers.Card = use
end

-- Remet les cartes d'une section d'accord avec `keys` (dans l'ordre), peintes par `paint`.
local function syncSection<T>(section: Section, entries: { T }, keyOf: (T) -> string, paint: (CardView, T) -> ())
	local seen: { [string]: boolean } = {}
	for rank, entry in entries do
		local key = keyOf(entry)
		local view = section.views[key] or newView(section, key)
		if view then
			section.views[key] = view
			view.frame.LayoutOrder = rank
			paint(view, entry)
			seen[key] = true
		end
	end
	for key, view in section.views do
		if not seen[key] then
			destroyView(view)
			section.views[key] = nil
		end
	end
	setText(section.count, tostring(#entries))
end

local function heldTool(): Tool?
	local character = localPlayer.Character
	return if character then character:FindFirstChildWhichIsA("Tool") else nil
end

local function refreshTools(current: Screen)
	local held = heldTool()
	syncSection(current.sections["Tools"], toolCards(), function(card: ToolCard): string
		return "Tool_" .. card.key
	end, function(view: CardView, card: ToolCard)
		paintTool(view, card, held)
	end)
end

local function refreshPotions(current: Screen)
	local section = current.sections["Potions"]
	if section == nil then
		return -- L-738 : pas d'onglet Potions (potions retirées de ce serveur)
	end
	local cards = potionCards()
	local now = serverNow()
	syncSection(section, cards, function(card: PotionCard): string
		return "Potion_" .. card.potion.Id
	end, function(view: CardView, card: PotionCard)
		paintPotion(view, card, section.borrowed, now)
	end)
	setText(section.count, tostring(potionTotal(cards)))
end

-- L-394 / L-741 : style d'un titre, lu sur le billboard modèle de Clément (ReplicatedStorage/Assets/UI/BB_PlayerTag).
local function titleStyle(id: string): Instance?
	local assets = ReplicatedStorage:FindFirstChild("Assets")
	local ui = if assets then assets:FindFirstChild("UI") else nil
	local billboard = if ui then ui:FindFirstChild(Titles.Billboard, true) else nil
	local styles = if billboard then billboard:FindFirstChild(Titles.StylesFolder) else nil
	return if styles then styles:FindFirstChild(id) else nil
end

-- Choix d'un titre ("" = aucun) : le serveur (PlayerTitleService) vérifie qu'il est possédé.
local function equipTitle(id: string)
	if net == nil or not canSend("EquipTitle") then
		return
	end
	net.Client.EquipTitle:Fire(id)
end

local function paintTitle(view: CardView, title: Titles.Title, equipped: boolean)
	local refs = view.refs
	local style = titleStyle(title.Id)
	local label = if style and type(style:GetAttribute("Label")) == "string" then style:GetAttribute("Label") :: string else title.Label
	setText(refs.TitleName, label)
	styleTitleName(textHolder(refs.TitleName), style)
	setText(refs.TitleDesc, title.Desc)
	setVisible(refs.EquipButton, not equipped)
	setVisible(refs.EquippedPill, equipped)
	view.handlers.EquipButton = if equipped then nil else function()
		equipTitle(title.Id)
	end
	-- Un clic sur la carte du titre montré le retire ; sur une autre carte, le montre.
	view.handlers.Card = function()
		equipTitle(if equipped then "" else title.Id)
	end
end

local function refreshTitles(current: Screen)
	local section = current.sections["Titles"]
	if section == nil then
		return -- interrupteur coupé : pas d'onglet
	end
	local owned: { Titles.Title } = {}
	for _, id in Titles.Unpack(localPlayer:GetAttribute(Titles.OwnedAttribute)) do
		table.insert(owned, Titles.ById[id])
	end
	local shown = localPlayer:GetAttribute(Titles.EquippedAttribute)
	syncSection(section, owned, function(title: Titles.Title): string
		return "Title_" .. title.Id
	end, function(view: CardView, title: Titles.Title)
		paintTitle(view, title, shown == title.Id)
	end)
end

local function refreshCounters(current: Screen)
	local stored = InventoryState.Stored(state) -- a534 : le compte du serveur (InventoryState.Listed)
	local displayed = #state.Items - stored
	local unlocked = localPlayer:GetAttribute(SLOTS_ATTRIBUTE)
	local slots = if type(unlocked) == "number" then unlocked else Balance.Display.StartSlots
	setText(current.counter, string.format(COUNTER_TEXT, stored, Balance.Display.InventoryMax))
	setText(current.displays, string.format(DISPLAYS_TEXT, displayed, slots))
end

-- ScrollTrack suit la liste : hauteur = part visible, place = avancée du défilement (règle de l'Index
-- v2, IndexController).
local function updateTrack(current: Screen)
	local track = current.track
	local list = current.list
	if track == nil or list == nil or not list:IsA("ScrollingFrame") then
		return
	end
	local frame = list :: ScrollingFrame
	local window = frame.AbsoluteWindowSize.Y
	local canvas = frame.AbsoluteCanvasSize.Y
	local range = canvas - window
	local share = 1
	local progress = 0
	if range > 0 and canvas > 0 then
		share = math.clamp(window / canvas, TRACK_MIN_SHARE, 1)
		progress = math.clamp(frame.CanvasPosition.Y / range, 0, 1)
	end
	local size = current.trackSize
	local position = current.trackPosition
	local anchor = track.AnchorPoint.Y
	local topScale = position.Y.Scale - anchor * size.Y.Scale
	local topOffset = position.Y.Offset - anchor * size.Y.Offset
	local free = (1 - share) * progress
	local heightScale = size.Y.Scale * share
	local heightOffset = math.round(size.Y.Offset * share)
	local wantedSize = UDim2.new(size.X.Scale, size.X.Offset, heightScale, heightOffset)
	local wantedPosition = UDim2.new(
		position.X.Scale,
		position.X.Offset,
		topScale + size.Y.Scale * free + anchor * heightScale,
		math.round(topOffset + size.Y.Offset * free + anchor * heightOffset)
	)
	if track.Size ~= wantedSize then
		track.Size = wantedSize
	end
	if track.Position ~= wantedPosition then
		track.Position = wantedPosition
	end
end

-- Remet l'écran ouvert d'accord avec l'état.
local function refresh()
	local current = screen
	if current == nil or not isOpen then
		return
	end
	local wanted: { string } = {}
	local free = freeDisplays()
	syncSection(current.sections["Items"], state.Items, function(entry: InventoryState.ItemEntry): string
		return "Item_" .. entry.Uid
	end, function(view: CardView, entry: InventoryState.ItemEntry)
		paintItem(view, entry, free)
		local texture = textures[entry.ItemId]
		if texture and not preloaded[texture] then
			preloaded[texture] = true
			table.insert(wanted, texture)
		end
	end)
	refreshTools(current)
	refreshPotions(current)
	refreshTitles(current) -- L-741
	refreshCounters(current)
	updateTrack(current)
	if #wanted > 0 then
		task.spawn(Icons.preload, wanted)
	end
end

-- Minuteurs des potions actives, tant que l'écran est ouvert.
local function startTicker()
	tickToken += 1
	local token = tickToken
	task.spawn(function()
		while true do
			task.wait(TICK)
			local current = screen
			if token ~= tickToken or not isOpen or current == nil then
				return
			end
			refreshPotions(current) -- minuteurs des effets actifs (vague 33)
		end
	end)
end

------------------------------------------------------------------------------
-- Ouverture, fermeture, onglets
------------------------------------------------------------------------------

local function scrollTop(current: Screen)
	local list = current.list
	if list and list:IsA("ScrollingFrame") then
		(list :: ScrollingFrame).CanvasPosition = Vector2.new(0, 0)
	end
end

local function selectTab(current: Screen, wanted: TabName)
	tab = wanted
	for _, name in TAB_ORDER do
		local section = current.sections[name]
		setVisible(section.frame, name == wanted)
		setVisible(section.selected, name == wanted)
	end
	scrollTop(current)
	updateTrack(current)
end

close = function()
	isOpen = false
	tickToken += 1
	hideConfirm() -- a478 : fermer l'écran annule la vente en attente
	local current = screen
	if current then
		-- Cartes retirées une fois l'écran éteint ; une réouverture d'ici là les remet d'accord.
		Motion.Close(current.gui, function()
			clearCards(current)
		end)
	end
end

local function bind(gui: ScreenGui)
	local old = screen
	if old then
		for _, connection in old.connections do
			connection:Disconnect()
		end
		clearCards(old)
	end
	isOpen = false
	tickToken += 1
	gui.Enabled = false -- fermé jusqu'au bouton du HUD
	-- a478 (L-380) : l'écran entre dans le groupe « Menu » si Clément ne lui en a pas donné (comme UI_Displayed) : il
	-- ferme les autres menus à l'ouverture, et un autre menu qui s'ouvre le ferme.
	if SCREEN_GROUP ~= "" and gui:GetAttribute(GROUP_ATTRIBUTE) == nil then
		gui:SetAttribute(GROUP_ATTRIBUTE, SCREEN_GROUP)
	end
	Motion.SetCloser(gui, close) -- un autre écran du groupe ScreenGroup s'ouvre (L-089)
	local name = gui.Name

	local sections: { [TabName]: Section } = {}
	for _, tabName in TAB_ORDER do
		local frame = guiObject(gui, `{tabName}Section`)
		local cards = if frame then Find.path(frame, "Cards") else nil
		local template = guiObject(cards, "Template")
		local borrowed = false
		local missing = template == nil -- une seule comparaison : l'ancien solveur suit mal les suivantes
		if frame == nil then
			reportOnce(`section:{tabName}`, `[Inventory] {name}.{tabName}Section introuvable : onglet vide`)
		elseif tabName == "Potions" and missing then
			-- Vague 33 : pas encore de Template de potion chez Clément, cartes V0 sur celui des outils.
			local tools = sections["Tools"]
			template = if tools then tools.template else nil
			borrowed = template ~= nil
			reportOnce("template:Potions", `[Inventory] {name}.PotionsSection.Cards.Template absent : cartes de potion sur le Template de ToolsSection (V0)`)
			FallbackSignal.Report(
				"InventoryPotions",
				"élément PotionsSection.Cards.Template manquant : cartes de potion sur le Template des outils",
				`PlayerGui.{name}.PotionsSection.Cards.Template`
			)
		elseif missing then
			reportOnce(`template:{tabName}`, `[Inventory] {name}.{tabName}Section.Cards.Template introuvable : section vide`)
		end
		if template then
			template.Visible = false
		end
		-- Cartes d'exemple de la maquette (Preview_*), retirées de la copie du joueur.
		if cards then
			for _, child in cards:GetChildren() do
				if string.sub(child.Name, 1, #PREVIEW_PREFIX) == PREVIEW_PREFIX then
					child:Destroy()
				end
			end
		end
		local button = Find.path(gui, `Tabs.{tabName}Tab`)
		if button == nil then
			reportOnce(`tab:{tabName}`, `[Inventory] {name}.Tabs.{tabName}Tab introuvable : onglet pas branché`)
		end
		sections[tabName] = {
			tab = tabName,
			frame = frame,
			cards = cards,
			template = template,
			borrowed = borrowed,
			-- L-741 : le SectionCount de TitlesSection est le texte lui-même (pas de CountLabel dans la maquette).
			count = if frame then (Find.path(frame, "SectionCount.CountLabel") or (if tabName == "Titles" then Find.path(frame, "SectionCount") else nil)) else nil,
			button = button,
			selected = guiObject(button, "Selected"),
			views = {},
		}
	end
	-- Vague 52 (a170) : onglet et section des colis encore livrés (écran d'avant) : cachés sur la copie du joueur.
	for _, path in OLD_BOX_PARTS do
		local old = Find.path(gui, path)
		if old and old:IsA("GuiObject") then
			old.Visible = false
		end
	end

	local track = guiObject(gui, "ScrollTrack")
	local list = Find.path(gui, "List")
	local current: Screen = {
		gui = gui,
		list = list,
		track = track,
		trackPosition = if track then track.Position else UDim2.new(),
		trackSize = if track then track.Size else UDim2.new(),
		counter = Find.path(gui, "Counter"),
		displays = Find.path(gui, "Displays"),
		confirm = guiObject(gui, CONFIRM), -- a478 : facultatif (sans lui, pas de vente depuis l'inventaire)
		sections = sections,
		connections = {},
	}
	selling = nil
	setVisible(current.confirm, false)
	screen = current
	local function keep(connection: RBXScriptConnection?)
		if connection then
			table.insert(current.connections, connection)
		end
	end
	local closeButton = Find.path(gui, "CloseButton")
	hover(closeButton)
	keep(onClick(closeButton, close))
	local equipBest = Find.path(gui, "EquipBestButton")
	if equipBest == nil then
		reportOnce("equipbest", `[Inventory] {name}.EquipBestButton introuvable : pas d'Equip Best`)
	end
	hover(equipBest)
	keep(onClick(equipBest, function()
		InventoryController.EquipBest()
	end))
	-- a478 (L-380) : YesButton et NoButton de la confirmation de vente.
	local confirm = current.confirm
	if confirm then
		local yes = Find.path(confirm, "YesButton")
		local no = Find.path(confirm, "NoButton")
		hover(yes)
		hover(no)
		keep(onClick(yes, confirmSell))
		keep(onClick(no, hideConfirm))
	end
	for _, tabName in TAB_ORDER do
		local button = sections[tabName].button
		hover(button)
		keep(onClick(button, function()
			if screen == current and tab ~= tabName then
				if Motion.ProtoFidelity() then
					-- Audit copie conforme 15/12 : les cartes sortent, la section change, les nouvelles entrent (ui_feel_proto).
					Motion.Swap(current.gui, function()
						if screen == current then
							selectTab(current, tabName)
						end
					end)
				else
					selectTab(current, tabName)
				end
			end
		end))
	end
	if track == nil then
		reportOnce("track", `[Inventory] {name}.ScrollTrack introuvable : pas de curseur de défilement`)
	elseif list and list:IsA("ScrollingFrame") then
		local frame = list :: ScrollingFrame
		for _, property in { "CanvasPosition", "AbsoluteCanvasSize", "AbsoluteWindowSize" } do
			keep(frame:GetPropertyChangedSignal(property):Connect(function()
				if screen == current then
					updateTrack(current)
				end
			end))
		end
	end
	selectTab(current, tab)
end

-- Écran branché encore présent, ou celui de PlayerGui (branché au passage), ou nil.
local function currentScreen(): Screen?
	local current = screen
	if current and current.gui.Parent ~= nil then
		return current
	end
	local playerGui = localPlayer:FindFirstChildOfClass("PlayerGui")
	local found = if playerGui then playerGui:FindFirstChild(SCREEN) else nil
	if found and found:IsA("ScreenGui") then
		bind(found :: ScreenGui)
		return screen
	end
	return nil
end

local function open()
	stopPlacing()
	local current = currentScreen()
	if current == nil then
		reportOnce("screen", `[Inventory] écran {SCREEN} absent de PlayerGui : l'inventaire ne s'ouvre pas`)
		return
	end
	readState()
	isOpen = true
	selectTab(current, tab)
	refresh()
	Motion.Open(current.gui)
	startTicker()
end

local function toggle()
	if isOpen then
		close()
	else
		open()
	end
end

------------------------------------------------------------------------------
-- Bouton du HUD, touches, personnage
------------------------------------------------------------------------------

local hudBound: { [Instance]: boolean } = setmetatable({}, { __mode = "k" }) :: any
local hudButtons: { [Instance]: boolean } = setmetatable({}, { __mode = "k" }) :: any

local function bindHudButton(inst: Instance)
	if hudButtons[inst] or inst.Name ~= HUD_BUTTON or not inst:IsA("GuiButton") then
		return
	end
	hudButtons[inst] = true
	Motion.Activated(inst :: GuiButton):Connect(toggle)
end

-- Chaque InventoryButton de UI_HUD : LeftRail (PC) et LeftRailTouch (téléphone) ont chacun le leur
-- (relevé de Studio du 2026-11-11, L-095), et ceux qui arrivent ensuite.
local function bindHud(gui: Instance)
	if hudBound[gui] then
		return
	end
	hudBound[gui] = true
	-- Vague 59 (a190, L-182 point 5, L-183) : inventaire archivé, InventoryButton retiré du nouveau HUD. Son absence
	-- est normale (plus de ligne dans la sortie) ; s'il est encore là, il ouvre l'écran comme avant (code en sommeil).
	for _, inst in Find.all(gui, HUD_BUTTON) do
		bindHudButton(inst)
	end
	gui.DescendantAdded:Connect(bindHudButton)
end

-- ClickToPlace (Clément, 14/12) : clic ou toucher sur le monde, hors du mode pose (il a sa propre écoute), avec un objet
-- de l'inventaire en main : sous antivol, au sol à ses pieds (PlaceBox) ; libre, sur le présentoir libre le plus proche
-- (PlaceItemAuto). Le serveur revérifie tout ; sinon (clickPlaceOn faux), rien.
local function clickHeld()
	if placing ~= nil or isCarrying() then
		return
	end
	local uid = heldItemUid()
	if uid == nil then
		return
	end
	if isAntiTheftItem(uid) then
		if autoPlaceOn() then
			local preferred = aim() or feetPoint() -- Cantin 18/12 (AutoFloorPlace) : préférence, le serveur choisit
			if preferred ~= nil then
				sendFloorPlace(uid, preferred)
			end
			return
		end
		local feet = if clickPlaceOn(CLICK_FLOOR_HINT) then feetPoint() else nil
		if feet ~= nil then
			sendFloorPlace(uid, feet)
		end
	elseif clickPlaceOn(CLICK_DISPLAY_HINT) then
		placeItem(uid)
	end
end

local function onInput(input: InputObject, processed: boolean)
	if processed then
		return
	end
	if input.UserInputType == Enum.UserInputType.MouseButton1 then
		clickHeld()
		return
	end
	local key = input.KeyCode
	local handler = slotKeys
	if handler then
		-- Barre du bas branchée : elle seule décide (une seule écoute, pas de double déclenchement).
		local index = table.find(SLOT_KEYS, key)
		if index then
			local ok, handled: any = pcall(handler, index)
			if not ok then
				reportOnce("slotkeys", `[Inventory] touche {index} : erreur de la barre du bas : {handled}`)
			elseif handled == true then
				return
			end
		end
	end
	if key == TOOL_KEY then
		toggleTool(isBreakingTool)
	elseif key == BAT_KEY_CODE then
		toggleTool(isBatTool)
	end
end

local function watchCharacter(character: Model?)
	for _, connection in characterConnections do
		connection:Disconnect()
	end
	table.clear(characterConnections)
	stopPlacing()
	pendingTool = nil
	nearWindow = false
	autoEquipDone = false
	hideHotbar()
	task.defer(watchBackpack) -- le Backpack est refait à chaque apparition
	if character == nil then
		return
	end
	local function onTools(child: Instance)
		if child:IsA("Tool") then
			if isBreakingTool(child) and child:GetAttribute(TOOL_ID_ATTRIBUTE) == pendingTool then
				pendingTool = nil -- le serveur l'a mis en main lui-même (l'ancien y était)
			end
			if child.Parent == character and not isHeldItem(child) then
				stopPlacing() -- agent a142 : l'objet tenu (sous antivol) garde son mode pose
			end
			if screen and isOpen then
				refresh() -- a478 : outils, et HeldPill des objets (L-380)
			end
			changed()
		end
	end
	table.insert(characterConnections, character.ChildAdded:Connect(onTools))
	table.insert(characterConnections, character.ChildRemoved:Connect(onTools))
end

------------------------------------------------------------------------------
-- Outil mis en main près d'une vitrine (L-092 point 2c)
------------------------------------------------------------------------------

-- Boîte d'une vitrine (pièce, ou modèle : sa boîte englobante), comme HitController.
local function windowBox(object: Instance): (CFrame?, Vector3?)
	if object:IsA("BasePart") then
		return object.CFrame, object.Size
	elseif object:IsA("Model") then
		return object:GetBoundingBox()
	end
	return nil, nil
end

-- Distance du point `origin` à la vitrine cassable la plus proche (sa boîte), math.huge sans vitrine.
local function nearestWindowDistance(origin: Vector3): number
	local best = math.huge
	local function consider(model: Instance)
		local object = model:FindFirstChild(WINDOW_NAME) or model:FindFirstChild(WINDOW_NAME, true)
		if object == nil then
			return
		end
		local maxHP = object:GetAttribute(MAX_HP_ATTRIBUTE)
		if
			type(object:GetAttribute(WINDOW_ID_ATTRIBUTE)) ~= "string"
			or type(maxHP) ~= "number"
			or maxHP <= 0
			or object:GetAttribute(BROKEN_ATTRIBUTE) == true
		then
			return -- pas prête, incassable ou cassée
		end
		local cf, size = windowBox(object)
		if cf == nil or size == nil then
			return
		end
		local p = (cf :: CFrame):PointToObjectSpace(origin)
		local h = (size :: Vector3) / 2
		local inside = Vector3.new(math.clamp(p.X, -h.X, h.X), math.clamp(p.Y, -h.Y, h.Y), math.clamp(p.Z, -h.Z, h.Z))
		best = math.min(best, (p - inside).Magnitude)
	end
	for _, model in CollectionService:GetTagged(NPC_STORE_TAG) do
		consider(model)
	end
	for _, model in CollectionService:GetTagged(PLOT_TAG) do
		local owner = model:GetAttribute(OWNER_ATTRIBUTE)
		if type(owner) == "number" and owner ~= 0 and owner ~= localPlayer.UserId then
			consider(model) -- parcelle d'un autre joueur seulement
		end
	end
	return best
end

-- Un passage : met l'outil de casse en main à l'arrivée près d'une vitrine, une fois par approche.
local function autoEquipStep()
	local humanoid = humanoidOf()
	local character = localPlayer.Character
	local root = if character then character:FindFirstChild("HumanoidRootPart") else nil
	if humanoid == nil or character == nil or root == nil or not root:IsA("BasePart") then
		return
	end
	local distance = nearestWindowDistance((root :: BasePart).Position)
	nearWindow = distance <= (if nearWindow then AUTO_EQUIP_FAR else AUTO_EQUIP_NEAR)
	if not nearWindow then
		autoEquipDone = false -- reparti : la prochaine approche le remettra en main
		return
	end
	if autoEquipDone then
		return
	end
	for _, child in character:GetChildren() do
		if child:IsA("Tool") and not isHeldItem(child) then
			autoEquipDone = true -- déjà quelque chose en main (outil, batte) : on n'y touche pas
			return
		end
	end
	-- Agent a142 : un objet de l'inventaire tenu en main ne compte pas : l'outil de casse le remplace (le
	-- serveur range l'objet).
	if isCarrying() or placing ~= nil then
		return -- un colis ou un objet porté, ou un colis en cours de pose : on attend
	end
	local backpack = localPlayer:FindFirstChildOfClass("Backpack")
	if backpack == nil then
		return
	end
	for _, child in backpack:GetChildren() do
		if isBreakingTool(child) and not isBatTool(child) then
			autoEquipDone = true
			humanoid:EquipTool(child :: Tool)
			return
		end
	end
end

local function startAutoEquip()
	task.spawn(function()
		while true do
			task.wait(TICK)
			local ok: boolean, message: any = pcall(autoEquipStep)
			if not ok then
				reportOnce("autoequip", `[Inventory] outil près d'une vitrine : {message}`)
			end
		end
	end)
end

------------------------------------------------------------------------------
-- API
------------------------------------------------------------------------------

function InventoryController.Open()
	open()
end

function InventoryController.Close()
	if isOpen then
		close()
	end
end

function InventoryController.Toggle()
	toggle()
end

function InventoryController.SelectTab(name: string)
	local current = currentScreen()
	if current and table.find(TAB_ORDER, name) then
		selectTab(current, name)
	end
end

function InventoryController.StartPlacing(itemUid: string)
	readState()
	if isOpen then
		close()
	end
	startPlacing(itemUid)
end

function InventoryController.StopPlacing()
	stopPlacing()
end

function InventoryController.GetInventory(): InventoryState.State
	return state
end

function InventoryController.GetTools(): { Breaking: Tool?, Bat: Tool?, Held: Tool? }
	return { Breaking = findTool(isBreakingTool), Bat = findTool(isBatTool), Held = heldTool() }
end

function InventoryController.ToggleBreakingTool()
	toggleTool(isBreakingTool)
end

function InventoryController.ToggleBat()
	toggleTool(isBatTool)
end

function InventoryController.PlaceItem(itemUid: string)
	if isAntiTheftItem(itemUid) then
		readState()
		if isOpen then
			close()
		end
		if not autoPlaceNow(itemUid) then -- Cantin 18/12 (AutoFloorPlace) : dans sa boutique, posé tout de suite
			startPlacing(itemUid) -- vague 31 : sous antivol, il se pose au sol
		end
		return
	end
	placeItem(itemUid)
end

-- Agent a142 (Cantin, 2026-11-14) : l'objet de l'inventaire `itemUid` en main (HoldItem, HeldItemService
-- revérifie tout), ou rangé s'il y était déjà. Sous antivol, il garde aussi le mode pose au sol (vague 31) :
-- re-choisi, le mode pose finit avec lui.
function InventoryController.HoldItem(itemUid: string)
	local current = placing
	if heldItemUid() == itemUid or (current ~= nil and current.uid == itemUid) then
		stopPlacing()
		if heldItemUid() == itemUid then
			unequip()
		end
		return
	end
	if isCarrying() or humanoidOf() == nil then
		return
	end
	if isAntiTheftItem(itemUid) then
		startPlacing(itemUid) -- range ce qui est en main ; l'objet arrive ensuite sans finir le mode pose
	else
		stopPlacing()
	end
	-- Sans la garde SEND_GUARD des boutons : ranger puis reprendre tout de suite doit marcher, et le serveur
	-- ignore un objet déjà en main (le débit reste limité par Net).
	if net then
		net.Client.HoldItem:Fire(itemUid)
	end
end

function InventoryController.GetHeldItem(): string?
	return heldItemUid()
end

-- Vague 34 (L-127 point 3) : la carte de cet objet demande-t-elle une action ? (pastilles
-- CardAlert de l'écran et SlotAlert de la barre du bas, même règle.)
function InventoryController.NeedsAction(uid: string): boolean
	for _, item in state.Items do
		if item.Uid == uid then
			return itemNeedsAction(item, freeDisplays())
		end
	end
	return false
end

function InventoryController.OnChanged(listener: () -> ()): () -> ()
	table.insert(listeners, listener)
	return function()
		local index = table.find(listeners, listener)
		if index then
			table.remove(listeners, index)
		end
	end
end

function InventoryController.SetSlotKeys(handler: ((index: number) -> boolean)?)
	slotKeys = handler
end

function InventoryController.SetCardDrag(hooks: CardDrag?)
	cardDrag = hooks
end

function InventoryController.EquipBest()
	if net == nil then
		warn("[InventoryController] remotes pas encore prêts : EquipBest ignoré")
		return
	end
	if canSend("EquipBest") then
		net.Client.EquipBest:Fire()
	end
end

function InventoryController.GetState(): { [string]: any }
	local current = placing
	return {
		Open = isOpen,
		Loaded = loaded,
		Tab = tab,
		Placing = if current then current.uid else nil,
		Aim = lastAim,
		AimValid = lastAimValid,
		Items = #state.Items,
		Tools = #toolCards(),
		Potions = potionTotal(potionCards()),
	}
end

function InventoryController.UsePotion(id: string)
	usePotion(id)
end

-- a478 (L-380) : le bouton du sac (DisplayedController) ouvre l'inventaire seulement si l'écran est là.
function InventoryController.HasScreen(): boolean
	return currentScreen() ~= nil
end

function InventoryController.IsOpen(): boolean
	return isOpen
end

function InventoryController.Sell(itemUid: string)
	openConfirm(itemUid)
end

function InventoryController.ConfirmSell()
	confirmSell()
end

function InventoryController.CancelSell()
	hideConfirm()
end

function InventoryController.GetSellState(): { Uid: string?, Price: number?, Sending: boolean, Shown: boolean }
	local current = selling
	local confirm = confirmOf()
	return {
		Uid = if current then current.uid else nil,
		Price = if current then current.price else nil,
		Sending = current ~= nil and current.sending,
		Shown = confirm ~= nil and confirm.Visible,
	}
end

function InventoryController.Start()
	hideHotbar() -- tout de suite : la barre ne doit pas apparaître le temps des remotes
	-- Peut attendre que le serveur ait créé les remotes.
	net = require(Shared:WaitForChild("Net"):WaitForChild("Net") :: ModuleScript) :: any
	animation = loadAnimationController()
	-- a478 (L-380) : réponses du serveur à la vente depuis l'inventaire (remotes d'a314, partagés avec UI_Displayed).
	local sellWired, sellError = pcall(function()
		net.Client.DisplayedSellPrice:Connect(onSellPrice)
		net.Client.DisplayedSold:Connect(onSold)
	end)
	if not sellWired then
		reportOnce("sellRemotes", `[Inventory] remotes de vente absents : un objet ne se vend pas depuis l'inventaire ({sellError})`)
	end

	readState()
	localPlayer:GetAttributeChangedSignal(InventoryState.Attribute):Connect(function()
		readState()
		refresh()
	end)
	for _, attribute in { OWNED_ATTRIBUTE, SLOTS_ATTRIBUTE, BAT_HIDDEN_ATTRIBUTE } do
		localPlayer:GetAttributeChangedSignal(attribute):Connect(refresh)
	end
	-- L-741 : titres possédés et titre montré (PlayerTitleService).
	if TITLES_ON then
		for _, attribute in { Titles.OwnedAttribute, Titles.EquippedAttribute } do
			localPlayer:GetAttributeChangedSignal(attribute):Connect(refresh)
		end
	end
	-- Vague 34 : un présentoir de plus change les pastilles de la barre du bas (NeedsAction).
	localPlayer:GetAttributeChangedSignal(SLOTS_ATTRIBUTE):Connect(changed)
	-- Vague 33 : stock et effet de chaque potion (PotionService).
	for _, potion in Potions.List do
		localPlayer:GetAttributeChangedSignal(Potions.StockAttributePrefix .. potion.Id):Connect(refresh)
		localPlayer:GetAttributeChangedSignal(Potions.AttributePrefix .. potion.Id):Connect(refresh)
	end
	localPlayer:GetAttributeChangedSignal(CARRYING_ATTRIBUTE):Connect(function()
		if isCarrying() then
			stopPlacing()
		end
	end)
	localPlayer.ChildAdded:Connect(function(child: Instance)
		if child:IsA("Backpack") then
			watchBackpack()
		end
	end)
	localPlayer.CharacterAdded:Connect(watchCharacter)
	watchCharacter(localPlayer.Character)
	UserInputService.InputBegan:Connect(onInput)
	UserInputService.TouchTap:Connect(function(_positions: { Vector2 }, processed: boolean)
		if not processed then
			clickHeld() -- ClickToPlace : l'appui d'un doigt, comme le clic
		end
	end)
	startAutoEquip()

	CollectionService:GetInstanceAddedSignal(PLOT_TAG):Connect(watchPlot)
	CollectionService:GetInstanceRemovedSignal(PLOT_TAG):Connect(unwatchPlot)
	for _, inst in CollectionService:GetTagged(PLOT_TAG) do
		watchPlot(inst)
	end

	local playerGui = localPlayer:WaitForChild("PlayerGui")
	playerGui.ChildAdded:Connect(function(child: Instance)
		if child:IsA("ScreenGui") then
			if child.Name == SCREEN then
				bind(child :: ScreenGui)
			elseif child.Name == HUD then
				bindHud(child)
			end
		end
	end)
	local existing = playerGui:FindFirstChild(SCREEN)
	if existing and existing:IsA("ScreenGui") then
		bind(existing :: ScreenGui)
	end
	local hud = playerGui:FindFirstChild(HUD)
	if hud and hud:IsA("ScreenGui") then
		bindHud(hud)
	end
end

return InventoryController
