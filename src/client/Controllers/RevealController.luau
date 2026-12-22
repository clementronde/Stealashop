--!strict
-- RevealController (client, vague 62, a204 ; décision de Cantin et Clément du 2026-11-15, liaison L-198 ; valeurs :
-- Config/Reveal ; noms : Contract/Animations.Reveal, Contract/Models (Ceiling), Contract/UI (BB_Reveal)) : la
-- cinématique d'ouverture d'un colis sur son rayon, vue par tous. Toujours branché (a438 : plus de
-- Features.SingleBoxReveal).
--
-- Le serveur (a202) décide de tout et envoie RevealStarted à tous les clients (ouvreur, magasin, rayon, objet,
-- rareté, mutation d'effet, poids, taille finale, classe de taille, id), puis RevealEnded à la fin de la phase.
-- Ici, sans rien décider :
--   1. une scène par RevealStarted, jouée par l'ouvreur et par chaque joueur à moins de SpectatorMaxDistance du rayon
--      (les autres n'en voient rien ; leur plafond suit quand même CeilingBroken). La scène :
--      - copie locale du rig CAM_Reveal de Clément (facultatif, Config/Reveal.RigPath), ItemAnchor posé sur
--        l'emplacement du rayon, face avant (−Z) tournée vers l'allée du magasin (centre de son volume Bounds) ;
--      - copie locale de l'objet (ITM_<ItemId> de Assets/Items, sinon un bloc V0 à la couleur de la rareté), cachée
--        jusqu'au Reveal, tenue sur ItemAnchor ; le colis du rayon et un éventuel objet sorti du serveur sur ce rayon
--        sont cachés en local pendant la scène ;
--      - étape 1, Open<Rareté> : marqueurs Open (son Unbox_Open) et Reveal (l'objet sort de PopFrom à sa taille de
--        départ, Back Out ; colis caché ; FX_ShelfReveal aux couleurs de la rareté ; sons ; billboard BB_Reveal, ou V0 :
--        nom, rareté, poids « 1 250 kg », mutation ; chez l'ouvreur, flash d'UI_Escape à partir de FlashMinRarity) ;
--      - étape 2, Grow<Classe> : Grow et Top (l'objet grandit de sa taille de départ à sa taille finale entre les deux,
--        au fil de la piste ; Top inconnu d'avance : la fin de l'animation, ou son image clé « Top » si elle est
--        nommée), Explode (Large et Colossal : le plafond saute, Reveal/Ceiling), Land (fin) ;
--      - un marqueur absent tombe à la fin de son animation (Explode : à Top) ; une animation absente, ou encore
--        vide au bout de AnimLoadWait s, joue son étape en repli codé (mêmes marqueurs, instants de Fallback) ;
--      - plafond client : MaxSeconds[classe] ; ensuite tout ce qui reste est joué d'un coup jusqu'à Land.
--   2. l'ouvreur, en plus : caméra Scriptable qui suit CameraPart (écart à ItemAnchor × la taille montrée de l'objet ;
--      repli : devant l'objet, côté allée, à Distance × taille, et pour un Colossal après Explode, vue de loin devant la
--      vitrine), HUD masqué (Controllers/UI/HudMask, clé MaskKey ; seuls KeepScreens et HeistFeel.NeverMask restent).
--      À Land : RevealDone(revealId) au serveur (une fois), caméra et HUD rendus ; f70c4 : la caméra du jeu repart
--      derrière le perso et l'image glisse du dernier plan vers elle en Return.Time s, champ de vision et bords
--      d'UI_Unbox en fondu (Config/Reveal.Return). Mort, personnage retiré, nouvelle cinématique ou RevealEnded avant
--      Land : caméra et HUD rendus d'un coup (sans RevealDone).
--   3. après Land, l'objet local reste jusqu'à RevealEnded (l'objet passe sur la tête de l'ouvreur), au plus HoldMax s ;
--      puis tout ce qui a été créé est détruit et tout ce qui a été caché est remis. Ouvreur parti : fin.
-- Deux cinématiques en même temps (deux magasins) : deux scènes, chacune la sienne ; la caméra n'est prise que pour
-- la sienne.
-- L-568 (Features.RevealCardV2 / RevealCardV2Dev, Reveal/Card, Config/Reveal.Card) : les lignes de BB_Reveal apparaissent
-- une par une (RevealOrder, RevealStagger, RevealPop) ; NewBadge montré seulement si l'objet n'était pas dans l'Index de
-- l'ouvreur au début de la scène ; chez l'ouvreur, au Reveal, HUD caché (HudMask, clé Card.FocusKey) pendant
-- Card.FocusSeconds[rareté] s à partir de Rare, jamais pendant une poursuite ; carte au haut de l'objet + la moitié de sa
-- hauteur. Coupé : comme avant.
-- L-604, suite (décision de Clément du 07/12 ; Features.LockpickOnOpen / LockpickOnOpenDev) : crochetage pendant
-- l'ouverture. Le serveur envoie RevealPick AVANT RevealStarted (l'objet n'est pas encore tiré) : une scène de crochetage
-- commence (Reveal/Unbox en mode Pick : le colis saute au sol de l'allée, le perso s'acharne dessus en boucle, la caméra
-- et le HUD sont pris comme pour la cinématique) pendant que l'ouvreur joue la roue (LockpickController) ; chaque
-- RevealPick suivant (un test réussi) fait monter son compteur « ×N LUCK ». Au RevealStarted du même RevealId, elle
-- laisse la place à la cinématique dans la même image (handOverPick : ni la caméra ni le HUD ne reviennent au jeu entre
-- les deux, le colis ne ressaute pas, le compteur continue jusqu'à la luck finale). Jamais de révélation ni de RevealDone
-- pour elle. Interrupteur coupé : aucun RevealPick, rien ne change.
-- L-706 (VFX-005 ; Features.UnboxRevealGrow / UnboxRevealGrowDev ; Reveal/RevealGrow, Reveal/GrowPlan, Config/Unbox.
-- RevealVfx) : avec la nouvelle ouverture, la révélation « façon œuf » : effets FX_Unbox_* (ambiance, colonnes de couleur à
-- chaque montée de rareté et au Reveal), poids de BB_Reveal monté par étapes entre Grow et Top (ressort de l'objet,
-- paliers 99 → 100 et 999 → 1 000, halo or), classe de taille à Top (BB_Reveal.SizeClass, Rarity réduite). Poids et
-- rareté du serveur. Coupé : comme avant.
-- L-789 (Features.RevealOnCrate / RevealOnCrateDev, lu au début de la scène ; Config/Unbox.Crate) : c'est la caisse qui
-- grandit. Avec la révélation de L-706 et la séquence de L-725, la montée du poids (Grow, étapes, Pose, Top) se joue sur
-- le colis pendant sa croissance (ctx.Crate de Reveal/Unbox) : BB_RevealCrate posé sur le colis (poids, classe de taille,
-- « 1 IN X »), blanchiment (Highlight local), effets et mise en scène de L-768 sur le colis ; texte et blanchiment
-- retirés à l'éclatement. L'objet révélé passe ensuite à sa taille en Crate.ItemGrow s (BB_Reveal : poids final, sans
-- classe de taille). Coupé, ou sans la séquence : l'ouverture de L-781 telle quelle.
-- L-894 (Features.UnboxChestV5 / UnboxChestV5Dev, lu au début de la scène ; Reveal/Chest, Reveal/ChestPlan,
-- Config/RevealChest) : l'ouverture v5 d'Astra (VFX-011). Avec un plan du serveur (jamais une scène de crochetage ni celle
-- qui la suit), la scène est jouée de bout en bout par Reveal/Chest (étape « Chest ») à la place de Reveal/Unbox et de la
-- révélation (Open, Reveal, Grow, BB_Reveal, RevealGrow, UnboxCinema) : caméra de la partition chez l'ouvreur ; à sa fin
-- (« Done »), RevealDone, retour au jeu en douceur, l'objet reste posé jusqu'à RevealEnded. Coupé, ou Chest impossible
-- (colis sans Lid, modèle absent…) : l'ouverture d'aujourd'hui, exactement.
--
-- API (client, pour un banc ou la barre de commande) :
--   RevealController.Play(payload)  joue une scène comme RevealStarted (payload = table aux noms du contrat)
--   RevealController.End(revealId)  comme RevealEnded
--   RevealController.Pick(opener, shopId, slotName, revealId, plan, luck, hits, scaleZone?)  comme RevealPick (L-604)
--   RevealController.GetState() -> { Started, Finished, Skipped, DoneSent, Scenes = { { Id, Opener, Stage, Mode,
--     Fired, Scale, Camera, Item, Rig } } }

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = Shared:WaitForChild("Config")
local Reveal = require(Config:WaitForChild("Reveal"))
local Items = require(Config:WaitForChild("Items"))
local Rarities = require(Config:WaitForChild("Rarities"))
local Formulas = require(Config:WaitForChild("Formulas")) -- a287 : revenu de BB_Reveal.Income
local Mutations = require(Config:WaitForChild("Mutations")) -- a287
local Format = require(Shared:WaitForChild("Format")) -- a287
local Find = require(Shared:WaitForChild("Contract"):WaitForChild("Find"))
local UI = require(Shared:WaitForChild("Contract"):WaitForChild("UI"))
local AnimPlayer = require(Shared:WaitForChild("Anim"):WaitForChild("AnimPlayer"))
local MarkerSounds = require(Shared:WaitForChild("Anim"):WaitForChild("MarkerSounds"))
local HudMask = require(script.Parent:WaitForChild("UI"):WaitForChild("HudMask"))
local RevealFolder = script.Parent:WaitForChild("Reveal")
local Logic = require(RevealFolder:WaitForChild("Logic"))
local Ceiling = require(RevealFolder:WaitForChild("Ceiling"))
local Shelf = require(RevealFolder:WaitForChild("Shelf")) -- a220 : le meuble casse sous un objet trop gros
-- L-568 (Features.RevealCardV2 / RevealCardV2Dev) : BB_Reveal lu dans l'ordre, NEW!, HUD caché au moment fort, carte posée
-- sur le haut de l'objet (Reveal/Card, Config/Reveal.Card). Module absent (arbre d'un banc) ou interrupteur coupé : comme avant.
local Card: any = (function(): any
	local module = RevealFolder:FindFirstChild("Card")
	if module == nil or not module:IsA("ModuleScript") then
		return nil
	end
	local ok, result = pcall(require, module :: any)
	return if ok and type(result) == "table" then result else nil
end)()
-- Cantin 10/12 (Features.UnboxAisleCamera / UnboxAisleCameraDev, Config/Reveal.AisleCamera) : caméra de l'ouvreur
-- dans une allée serrée (Reveal/AisleCamera, voir aisleTarget). Module absent (arbre d'un banc) : comme avant.
local AisleCamera: any = (function(): any
	local module = RevealFolder:FindFirstChild("AisleCamera")
	if module == nil or not module:IsA("ModuleScript") then
		return nil
	end
	local ok, result = pcall(require, module :: any)
	return if ok and type(result) == "table" then result else nil
end)()
-- L-881 points 2 et 3 (Features.RewardsUnboxTidy / RewardsUnboxTidyDev, lu au début de chaque ouverture ; Reveal/CrateFit) :
-- caméra du repli reculée tant que la caisse remplit l'image ; un seul billboard de stats à la fois. Module absent : comme avant.
local CrateFit: any = (function(): any
	local module = RevealFolder:FindFirstChild("CrateFit")
	if module == nil or not module:IsA("ModuleScript") then
		return nil
	end
	local ok, result = pcall(require, module :: any)
	return if ok and type(result) == "table" then result else nil
end)()
local function cardV2(): boolean
	if Card == nil then
		return false
	end
	local ok, on = pcall(Card.Enabled)
	return ok and on == true
end
-- Vague 73 (a251, L-236) : la nouvelle ouverture du colis (Reveal/Unbox, Config/Unbox.New, Shared/UnboxPlan). Quand le
-- serveur envoie un plan (RevealStarted.plan), l'étape Open<Rareté> est remplacée par l'étape « Unbox » : le colis au
-- sol de l'allée, les actions du perso, les silhouettes ; son évènement « Burst » tire le marqueur Open, « Reveal » le
-- marqueur Reveal, « Done » lance l'étape Grow<Classe> d'avant. Sans plan (interrupteur coupé) ou module absent
-- (arbre d'un banc) : rien ne change.
local UnboxConfig = require(Config:WaitForChild("Unbox"))
-- L-706 (VFX-005 ; Features.UnboxRevealGrow / UnboxRevealGrowDev, lu au début de chaque cinématique) : la révélation
-- « façon œuf » après l'ouverture (Reveal/RevealGrow, Reveal/GrowPlan, Config/Unbox.RevealVfx) : effets FX_Unbox_* aux
-- moments de l'ouverture (ctx.Vfx de Reveal/Unbox), poids de BB_Reveal qui monte par étapes entre Grow et Top (ressort de
-- l'objet), classe de taille à Top. Seulement avec la nouvelle ouverture (plan), jamais pour une scène de crochetage.
-- Module absent (arbre d'un banc), réglages absents ou interrupteur coupé : la révélation d'avant, exactement.
local RevealGrow: any = (function(): any
	local module = RevealFolder:FindFirstChild("RevealGrow")
	if module == nil or not module:IsA("ModuleScript") or type((UnboxConfig :: any).RevealVfx) ~= "table" then
		return nil
	end
	local ok, result = pcall(require, module :: any)
	return if ok and type(result) == "table" then result else nil
end)()
-- L-768 (VFX-005, essai 4 ; Features.UnboxCamera / UnboxCameraDev, lu au début de chaque ouverture et relu pendant ;
-- Reveal/UnboxCinema, Config/Unbox.Cinema) : la mise en scène de l'ouverture chez l'ouvreur (rapprochement sous un halo,
-- orbite, taille à l'écran qui pulse, barres, flashs, secousses, assombrissement), en calque de la caméra (updateCamera).
-- Module absent (arbre d'un banc), réglages absents ou interrupteur coupé : l'ouverture d'avant, exactement.
local UnboxCinema: any = (function(): any
	local module = RevealFolder:FindFirstChild("UnboxCinema")
	if module == nil or not module:IsA("ModuleScript") or type((UnboxConfig :: any).Cinema) ~= "table" then
		return nil
	end
	local ok, result = pcall(require, module :: any)
	return if ok and type(result) == "table" then result else nil
end)()
-- L-912 (Features.UnboxCinemaV22 / UnboxCinemaV22Dev ; ShelfOpen/CinemaV22Scene, ShelfOpen/CinemaV22) : la cinématique v22b de
-- Clément, copie conforme de sa démo, chez l'ouvreur d'un colis de rayon. Module absent (arbre d'un banc) ou en erreur : nil,
-- l'ouverture d'aujourd'hui.
local CinemaV22Scene: any = (function(): any
	local folder = script.Parent:FindFirstChild("ShelfOpen")
	local module = if folder then folder:FindFirstChild("CinemaV22Scene") else nil
	if module == nil or not module:IsA("ModuleScript") then
		return nil
	end
	local ok, result = pcall(require, module :: any)
	return if ok and type(result) == "table" then result else nil
end)()
-- L-953, lot D (Features.UnboxV29 / UnboxV29Dev, lu au début de chaque ouverture ; ShelfOpen/CinemaV29Scene, ShelfOpen/V29) :
-- le film d'ouverture V29 de Clément (Rendu importé tel quel) à la place du film v22b, chez l'ouvreur, partout où la v22b
-- jouerait (Cantin 17/12 tard : colis de rayon de magasin, et sans magasin la caisse exclusive et les colis offerts des
-- récompenses et de la roue, posé comme la v22b : Reveal/Everywhere). Module absent (arbre d'un banc), interrupteur coupé ou
-- film impossible : la v22b, comme avant.
local CinemaV29Scene: any = (function(): any
	local folder = script.Parent:FindFirstChild("ShelfOpen")
	local module = if folder then folder:FindFirstChild("CinemaV29Scene") else nil
	if module == nil or not module:IsA("ModuleScript") then
		return nil
	end
	local ok, result = pcall(require, module :: any)
	return if ok and type(result) == "table" then result else nil
end)()
-- Cantin 16/12, ouverture v22b partout (Features.UnboxCinemaEverywhere / UnboxCinemaEverywhereDev, lu au début de chaque
-- ouverture ; Reveal/Everywhere) : le même film pour les ouvertures sans magasin (caisse exclusive et ses lots, colis offerts
-- des récompenses et de la roue), posé devant l'ouvreur. Module absent (arbre d'un banc) : nil, comme avant.
local Everywhere: any = (function(): any
	local module = RevealFolder:FindFirstChild("Everywhere")
	if module == nil or not module:IsA("ModuleScript") then
		return nil
	end
	local ok, result = pcall(require, module :: any)
	return if ok and type(result) == "table" then result else nil
end)()
-- Lot A du chantier de fidélité (16/12), F-013 et F-011 (Features.RevealHostFix1612 / RevealHostFix1612Dev, lu au début de
-- chaque scène, scene.hostFix) : (F-013) les pièces cachées en local par une scène passent par UI/LocalHide (un seul
-- arbitre : la pièce reste cachée tant qu'une scène la tient, recachée si un autre code la change, valeur d'avant remise
-- par la dernière) ; (F-011) fin du film v22b : le film ne rend que le champ de vision, RevealController rend place, type et
-- sujet de la caméra dans la même image (v22Land). Coupé, ou module absent : exactement comme avant.
local LocalHide: any = (function(): any
	local folder = script.Parent:FindFirstChild("UI")
	local module = if folder then folder:FindFirstChild("LocalHide") else nil
	if module == nil or not module:IsA("ModuleScript") then
		return nil
	end
	local ok, result = pcall(require, module :: any)
	return if ok and type(result) == "table" then result else nil
end)()
local function hostFixOn(): boolean
	if LocalHide == nil then
		return false
	end
	local ok, on = pcall(function(): boolean
		local features = require(Config:WaitForChild("Features")) :: any
		if features.RevealHostFix1612 == true then
			return true
		end
		if features.RevealHostFix1612Dev ~= true then
			return false
		end
		local ids = Config:FindFirstChild("ProductIds")
		return ids ~= nil and ids:IsA("ModuleScript") and (require(ids :: any) :: any).IsDev == true
	end)
	return ok and on == true
end
-- L-706 : « animations réduites » (Reveal/Card.Reduced : Settings.VfxReduced ou ReducedMotionEnabled de Roblox).
local function reducedMotion(): boolean
	if Card and type(Card.Reduced) == "function" then
		local ok, reduced = pcall(Card.Reduced)
		return ok and reduced == true
	end
	local ok, value = pcall(function(): any
		return (game:GetService("GuiService") :: any).ReducedMotionEnabled
	end)
	return ok and value == true
end
-- L-706 : mot de la classe de taille au marqueur Top (« COLOSSAL! ») : l'étiquette de poids du serveur (Shared/ItemWeight
-- .SizeMutationFor : Huge, Colossal, Titan, Cosmic ; nom de Config/Mutations) ; nil sous Huge (rien n'est montré).
local function sizeWord(kg: number): string?
	local module = Shared:FindFirstChild("ItemWeight")
	if module == nil or not module:IsA("ModuleScript") or kg <= 0 then
		return nil
	end
	local ok, word = pcall(function(): string?
		local id = (require(module :: any) :: any).SizeMutationFor(kg)
		local entry = if type(id) == "string" then (Mutations :: any).SizeById[id] else nil
		return if entry then `{entry.DisplayNameUpper}!` else nil
	end)
	return if ok and type(word) == "string" then word else nil
end
-- L-894 (Features.UnboxChestV5) : l'ouverture v5 (Reveal/Chest). Module absent (arbre d'un banc) ou en erreur : nil, comme avant.
local Chest: any = (function(): any
	local module = RevealFolder:FindFirstChild("Chest")
	if module == nil or not module:IsA("ModuleScript") then
		return nil
	end
	local ok, result = pcall(require, module :: any)
	return if ok and type(result) == "table" then result else nil
end)()
local unboxModule = RevealFolder:FindFirstChild("Unbox")
local planModule = Shared:FindFirstChild("UnboxPlan")
local Unbox: any = if unboxModule and planModule then require(unboxModule) else nil
local UnboxPlan: any = if unboxModule and planModule then require(planModule) else nil
-- a517 : étiquette « ZONE N » du colis (Shared/BoxZoneTag), facultative (absente d'un faux arbre de banc : rien).
local boxZoneModule = Shared:FindFirstChild("BoxZoneTag")
local BoxZoneTag: any = if boxZoneModule then require(boxZoneModule) else nil
-- L-441, L-538 (Cantin 28/11, variante B) : luck achetée de l'ouvreur (Shared/OpenLuck.Bought : Server Luck, ×3 Luck, arbre),
-- qui multiplie la luck affichée à l'échelle de la zone sans être remise à l'échelle ; absent (bancs) ou en erreur : ×1.
local OpenLuck: any = (function(): any
	local module = Shared:FindFirstChild("OpenLuck")
	if module == nil or not module:IsA("ModuleScript") then
		return nil
	end
	local ok, result = pcall(require, module :: any)
	return if ok and type(result) == "table" then result else nil
end)()

-- L-538 : échelle d'affichage de la scène (UnboxPlan.scaleOf) : la zone envoyée par le serveur pour un colis de rayon de
-- magasin PNJ (RevealStarted.scaleZone) ; nil sans elle (caisse exclusive, roue, cadeaux) ou interrupteur coupé.
local function scaleOf(payload: Payload): any
	if UnboxPlan == nil or payload.ScaleZone == nil then
		return nil
	end
	local bought = 1
	local opener = payload.Opener
	if OpenLuck and opener then
		local ok, value = pcall(function(): number
			return OpenLuck.Bought({
				Server = OpenLuck.ServerLuckFor(opener), -- 01/12 (L-583) : comme le serveur
				Skill = OpenLuck.SkillFactorOf(opener),
				Personal = OpenLuck.PersonalFactorOf(opener),
			})
		end)
		bought = if ok and type(value) == "number" then value else 1
	end
	return UnboxPlan.scaleOf(payload.ScaleZone, bought)
end

type Payload = Logic.Payload
type SizeClass = Logic.SizeClass

type Scene = {
	id: string,
	payload: Payload,
	opener: boolean,
	store: Model?,
	slot: string, -- nom de l'Attachment du rayon
	base: CFrame, -- pied de l'objet, LookVector vers l'allée
	aisle: Vector3,
	front: Vector3, -- du centre du magasin vers la rue
	frontPoint: Vector3,
	t: number, -- secondes depuis le début
	stage: string, -- "Open", "Grow", "Hold"
	stageT: number,
	mode: string, -- "Anim" ou "Fallback" (étape en cours)
	track: AnimationTrack?,
	trackStopped: boolean,
	trackConnections: { RBXScriptConnection },
	timeline: Logic.Timeline,
	fired: { [string]: boolean },
	growAt: number?, -- TimePosition de la piste au marqueur Grow (Anim) ou stageT (repli)
	topAt: number?,
	revealT: number?,
	spin: number,
	rig: Model?,
	animator: Animator?,
	animFolder: Instance?,
	camPart: BasePart?,
	anchorPart: BasePart?,
	item: Model?,
	itemBaseScale: number,
	itemHeight: number, -- hauteur à la taille 1
	shownScale: number,
	appliedScale: number,
	startScale: number,
	board: BillboardGui?,
	created: { Instance },
	hidden: { [BasePart]: number },
	connections: { RBXScriptConnection },
	cameraTaken: boolean,
	cameraType: Enum.CameraType?,
	cameraSubject: Instance?,
	playerLook: Vector3?, -- f70c4 : direction de la caméra du joueur avant la scène (son inclinaison au retour)
	returnFocus: Vector3?, -- f70c4 : centre de l'objet à Land (point visé par le dernier plan)
	blend: number,
	blendFrom: CFrame?,
	masked: boolean,
	doneSent: boolean,
	pending: boolean,
	holdT: number,
	unbox: any, -- vague 73 : état de Reveal/Unbox (nil : cinématique d'avant)
	maxT: number, -- plafond client de la scène (s)
	v2: boolean, -- L-568 : Features.RevealCardV2, lu au début de la scène (gardé jusqu'à sa fin)
	isNew: boolean, -- L-568 : objet absent de l'Index de l'ouvreur au début de la scène (NEW!)
	card: any, -- L-568 : Reveal/Card.State des lignes de BB_Reveal qui apparaissent (nil : rien en cours)
	cardLift: number?, -- L-568 : studs entre le haut de l'objet et le centre de la carte (nil : BoardOffset)
	focusLeft: number?, -- L-568 : secondes de HUD caché qui restent (masque Reveal.Card.FocusKey posé)
	-- L-604 (Features.LockpickOnOpen, remote RevealPick) : scène de crochetage (série de tests avant le tirage : le colis au
	-- sol, le perso qui s'acharne, le compteur qui monte ; aucun objet, jamais de révélation) ; elle laisse la place à la
	-- cinématique au RevealStarted du même RevealId (handOverPick), ou finit à RevealEnded.
	pick: boolean,
	handed: Handed?, -- L-604 : ce que la scène de crochetage a laissé à cette cinématique (nil : aucune avant elle)
	preCut: boolean, -- Cantin 08/12 (passe son) : musique déjà coupée avant l'éclatement (MusicController.Silence)
	grow: any, -- L-706 : état de Reveal/RevealGrow (nil : la révélation d'avant)
	itemWidth: number, -- L-706 : plus grand côté à plat de l'objet à la taille 1 (studs)
	cinema: any, -- L-768 : état de Reveal/UnboxCinema (nil : l'ouverture d'avant)
	cinemaCheck: number, -- L-768 : secondes avant de relire l'interrupteur
	-- L-789 (Features.RevealOnCrate, lu au début de la scène) : c'est la caisse qui grandit. crateOn : montée du poids sur
	-- le colis (prise par Reveal/Unbox avec la séquence) ; crateLive : de son début à l'éclatement ; crateBoard :
	-- BB_RevealCrate posé sur le colis, crateLift (studs au-dessus de l'accroche de BB_UnboxOdds) ; crateLight : blanchiment ;
	-- crateStepT : scene.t de la dernière étape du poids.
	crateOn: boolean,
	crateLive: boolean,
	crateBoard: BillboardGui?,
	crateLift: number,
	crateLight: Highlight?,
	crateStepT: number?,
	-- L-881 (Features.RewardsUnboxTidy, lu au début de la scène) : tidy ; oddsHidden : BB_UnboxOdds éteint par syncOdds.
	tidy: boolean,
	oddsHidden: BillboardGui?,
	chest: any, -- L-894 : état de Reveal/Chest (nil : l'ouverture d'aujourd'hui)
	v22: any, -- L-912 : film de ShelfOpen/CinemaV22Scene (nil : l'ouverture d'aujourd'hui) ; L-953 : ou de CinemaV29Scene (v22.v29)
	pickLucks: { [number]: number }?, -- L-912 : scène de crochetage, vraie luck après 0, 1, 2… réussites (RevealPick)
	hostFix: boolean, -- lot A, F-013 / F-011 : Features.RevealHostFix1612, lu au début de la scène
	device: boolean?, -- lot A, F-018 : appareil faible, lu une fois au début de la scène (nil : coupé, lu en direct)
	direct: boolean, -- L-941 : ouverture du tuto (Features.TutorialDirectRoll, lu au début de la scène) : tout de suite au défilement
	tutorial: boolean, -- L-953 suite : ouverture du tuto de l'ouvreur jouée par le film V29 (Features.UnboxV29Tutorial)
	v29pick: any, -- L-953 suite QTE : crochetage V29 de l'ouvreur (CinemaV29Scene.PickStart), nil : celui de Reveal/Unbox
}

-- L-604 : passage de la scène de crochetage à la cinématique (handOverPick) : place du perso et luck montrée à ce moment
-- (Reveal/Unbox reprend de là), et ce que la caméra de l'ouvreur avait pris au jeu (rendu à la fin de la cinématique).
type Handed = {
	place: string?,
	luck: number?,
	camera: boolean,
	cameraType: Enum.CameraType?,
	cameraSubject: Instance?,
	playerLook: Vector3?,
	lucks: { [number]: number }?, -- L-912 : vraie luck après 0, 1, 2… réussites du crochetage (Scene.pickLucks)
	-- L-953 suite QTE : crochetage V29 fermé au passage (handOverPick) : taille du colis à ce moment, son pied et son colis,
	-- repris par le film V29 dans la même image (nil : pas de crochetage V29).
	pickScale: number?,
	pickBase: CFrame?,
	pickCrate: Instance?,
}

local RevealController = {}

local localPlayer = Players.LocalPlayer
local IS_STUDIO = RunService:IsStudio()
local FX_FOLDER = "_RevealFX"
local SHELF_BOX_TAG = "ShelfBox"
local SHELF_ITEM_TAG = "ShelfItem"
local STORE_TAG = "NPCStore"
local EVENT_SHELF_TAG = "EventShelf"
local UP = Vector3.new(0, 1, 0)

local scenes: { [string]: Scene } = {}
local aisleMemos: { [any]: any } = setmetatable({}, { __mode = "k" }) :: any -- Cantin 10/12 : Reveal/AisleCamera, par scène
local order: { string } = {}
local started, finished, skipped, doneSent = 0, 0, 0, 0
local picksStarted, picksFinished = 0, 0 -- L-604 : scènes de crochetage (RevealPick), comptées à part des cinématiques
local said: { [string]: boolean } = {}
local net: any = nil
local siblings: { [string]: any } = {}

local function sayOnce(key: string, message: string)
	if IS_STUDIO and not said[key] then
		said[key] = true
		print(`[Reveal] {message}`)
	end
end

local function sibling(name: string): any
	if siblings[name] ~= nil then
		return siblings[name] or nil
	end
	local module = script.Parent:FindFirstChild(name)
	local result: any = false
	if module and module:IsA("ModuleScript") then
		local ok, loaded = pcall(require, module)
		if ok and type(loaded) == "table" then
			result = loaded
		end
	end
	siblings[name] = result
	return result or nil
end

-- Cantin 08/12 (passe son, Features.SoundPass ; MusicController.Duck et Silence, Config/Music.SoundPass) : chez l'ouvreur,
-- la musique baisse et s'étouffe du début de la scène (crochetage compris) à la révélation de l'objet, et elle est coupée
-- juste avant l'éclatement du colis. MusicController lit lui-même l'interrupteur : éteint, ces appels ne font rien.
local function musicDuck(scene: Scene, on: boolean)
	local music = sibling("MusicController")
	if scene.opener and music and type(music.Duck) == "function" then
		pcall(music.Duck, `Reveal:{scene.id}`, on)
	end
end

-- L-953 (Clément 18/12, L953-Heist.patch ; Features.OpeningHeistMusic, lu par MusicController) : la musique de braquage tient
-- chez l'ouvreur du début de la scène (crochetage compris) à sa fin ou à son annulation.
local function openingHeist(scene: Scene, on: boolean)
	local music = sibling("MusicController")
	if scene.opener and music and type(music.OpeningHeist) == "function" then
		pcall(music.OpeningHeist, `Reveal:{scene.id}`, on)
	end
end

local function musicSilence(scene: Scene, hold: number)
	local music = sibling("MusicController")
	if scene.opener and music and type(music.Silence) == "function" then
		scene.preCut = true
		pcall(music.Silence, hold)
	end
end

local impactHold: number? = nil -- Config/Music.SoundPass.ImpactSilence, lu une fois
local impactLooked = false
local function impactSilence(): number?
	if not impactLooked then
		impactLooked = true
		local config = Config:FindFirstChild("Music")
		if config and config:IsA("ModuleScript") then
			local ok, music = pcall(require, config :: any)
			local pass = if ok and type(music) == "table" then (music :: any).SoundPass else nil
			impactHold = if type(pass) == "table" then pass.ImpactSilence else nil
		end
	end
	return impactHold
end

local function lowEndNow(): boolean
	local shatter = sibling("ShatterController")
	if shatter and type(shatter.IsLowEnd) == "function" then
		local ok, result = pcall(shatter.IsLowEnd)
		return ok and result == true
	end
	return false
end

-- Lot A, F-018 (Features.RevealDeviceLevel / RevealDeviceLevelDev) : niveau « appareil faible » lu UNE fois par ouverture
-- (scene.device, au début de la scène) et passé tel quel à tous les modules de la scène ; une trace DEV le note avec les
-- images/s du moment. Coupé (scene.device nil) : relu en direct à chaque usage, comme avant.
local lastDt = 0
local function isDevGame(): boolean
	local ok, on = pcall(function(): boolean
		local ids = Config:FindFirstChild("ProductIds")
		return ids ~= nil and ids:IsA("ModuleScript") and (require(ids :: any) :: any).IsDev == true
	end)
	return ok and on == true
end
local function deviceOn(): boolean
	local ok, on = pcall(function(): boolean
		local features = require(Config:WaitForChild("Features")) :: any
		return features.RevealDeviceLevel == true or (features.RevealDeviceLevelDev == true and isDevGame())
	end)
	return ok and on == true
end
-- L-941 (Cantin 16/12 ; Features.TutorialDirectRoll / TutorialDirectRollDev, lu au début de chaque scène) : ouverture d'un
-- colis pendant le tuto de son ouvreur (attribut TutorialStep > 0, posé par TutorialService ; spectateurs compris) : ni
-- film v22b, ni ouverture v5 (beginV22 et beginChest ne la prennent pas), ni montée sur le colis (crateOn) ; Reveal/Unbox
-- part tout de suite au défilement d'objets (ctx.Direct). Jamais une scène de crochetage ni celle qui la suit. Hors tuto
-- ou coupé : faux, comme avant.
local TUTORIAL_STEP_ATTRIBUTE = "TutorialStep" -- TutorialService (> 0 : tuto en cours)
local function directOn(payload: Payload, handed: Handed?): boolean
	local opener = payload.Opener
	if opener == nil or payload.Pick or handed ~= nil then
		return false
	end
	local ok, on = pcall(function(): boolean
		local step = opener:GetAttribute(TUTORIAL_STEP_ATTRIBUTE)
		if type(step) ~= "number" or step <= 0 then
			return false
		end
		local features = require(Config:WaitForChild("Features")) :: any
		return features.TutorialDirectRoll == true or (features.TutorialDirectRollDev == true and isDevGame())
	end)
	return ok and on == true
end
-- L-953 suite (Cantin 17/12 tard ; Features.UnboxV29Tutorial / UnboxV29TutorialDev, lu avec UnboxV29 au début de chaque
-- scène) : ouverture d'un colis pendant le tuto de l'ouvreur (attribut TutorialStep > 0), chez lui seulement : le film V29
-- à la place de l'ancienne ouverture du tuto (défilement direct ou v22b ; beginV22). Jamais une scène de crochetage ni
-- celle qui la suit (comme aujourd'hui). Hors tuto, spectateur ou coupé : faux, comme avant.
local function tutorialFilmOn(payload: Payload, handed: Handed?): boolean
	if CinemaV29Scene == nil or payload.Opener ~= localPlayer or payload.Pick or handed ~= nil then
		return false
	end
	local ok, on = pcall(function(): boolean
		local step = localPlayer:GetAttribute(TUTORIAL_STEP_ATTRIBUTE)
		return type(step) == "number" and step > 0 and CinemaV29Scene.TutorialEnabled() == true
	end)
	return ok and on == true
end
-- (`scene` absent : lu en direct ; crateBegin garde cet appel, vérifié tel quel par le banc l789.)
local function lowEnd(scene: Scene?): boolean
	local frozen = if scene then scene.device else nil
	if frozen ~= nil then
		return frozen
	end
	return lowEndNow()
end

local function fxFolder(): Instance
	local existing = Workspace:FindFirstChild(FX_FOLDER)
	if existing then
		return existing
	end
	local f = Instance.new("Folder")
	f.Name = FX_FOLDER
	f.Parent = Workspace
	return f
end

local function flat(v: Vector3): Vector3?
	local f = Vector3.new(v.X, 0, v.Z)
	if f.Magnitude < 1e-3 then
		return nil
	end
	return f.Unit
end

local function partsOf(root: Instance): { BasePart }
	local out: { BasePart } = {}
	if root:IsA("BasePart") then
		table.insert(out, root)
	end
	for _, d in root:GetDescendants() do
		if d:IsA("BasePart") then
			table.insert(out, d)
		end
	end
	return out
end

-- Lot A, F-013 : clé de la scène dans UI/LocalHide.
local function hideKey(scene: Scene): string
	return "Reveal:" .. tostring(scene.id)
end

local function hideLocal(scene: Scene, root: Instance)
	if scene.hostFix and LocalHide then
		-- F-013 : UI/LocalHide tient la pièce ; scene.hidden garde la liste (pièces à ignorer par les rayons de la caméra).
		for _, part in partsOf(root) do
			if scene.hidden[part] == nil then
				scene.hidden[part] = part.LocalTransparencyModifier
			end
			LocalHide.Hide(hideKey(scene), part)
		end
		return
	end
	for _, part in partsOf(root) do
		if scene.hidden[part] == nil then
			scene.hidden[part] = part.LocalTransparencyModifier
			part.LocalTransparencyModifier = 1
		end
	end
end

-- Pièces cachées par `scene` (hideLocal) rendues : par UI/LocalHide (F-013), sinon leur valeur d'avant, comme avant.
local function showHidden(scene: Scene, hidden: { [BasePart]: number })
	if scene.hostFix and LocalHide then
		for part in hidden do
			LocalHide.Show(hideKey(scene), part)
		end
		return
	end
	for part, value in hidden do
		if part.Parent ~= nil then
			part.LocalTransparencyModifier = value
		end
	end
end

local function stripScripts(root: Instance)
	for _, d in root:GetDescendants() do
		if d:IsA("LuaSourceContainer") then
			d:Destroy()
		end
	end
end

local function quiet(root: Instance)
	for _, part in partsOf(root) do
		part.CanCollide = false
		part.CanQuery = false
		part.CanTouch = false
	end
end

local function playSound(name: string, at: Instance?)
	local template = MarkerSounds.find(name)
	if template == nil then
		sayOnce(`sound:{name}`, `son « {name} » absent de ReplicatedStorage.Assets.Sounds : pas joué (L-198)`)
		return
	end
	pcall(MarkerSounds.playSound, template, at)
end

local function rarityOrder(id: string): number
	local rarity = Rarities.ById[id]
	return if rarity then rarity.Order else 0
end

-- Vague 72 (a246, L-229 B) : son de la rareté au Reveal (Low, Mid ou High, Config/Reveal.Sounds).
local function raritySound(id: string): string
	local order = rarityOrder(id)
	if order >= rarityOrder(Reveal.Sounds.RarityHighFrom) then
		return Reveal.Sounds.RarityHigh
	elseif order >= rarityOrder(Reveal.Sounds.RarityMidFrom) then
		return Reveal.Sounds.RarityMid
	end
	return Reveal.Sounds.RarityLow
end

-- Son d'une table { Small, Large, Colossal } pour la classe `class` (Small par défaut).
local function sizeSound(byClass: any, class: string): string
	return byClass[class] or byClass.Small
end

-- Magasin, rayon, cadre ----------------------------------------------------------------------------------------

local function findStore(shopId: string): Model?
	for _, tag in { STORE_TAG, EVENT_SHELF_TAG } do
		for _, inst in CollectionService:GetTagged(tag) do
			if inst:IsA("Model") and (inst:GetAttribute("StoreId") == shopId or inst.Name == shopId) then
				return inst
			end
		end
	end
	return nil
end

local function taggedIn(tag: string, store: Model, slot: string, slotName: string): Instance?
	for _, inst in CollectionService:GetTagged(tag) do
		if inst:IsDescendantOf(store) and (inst:GetAttribute("Slot") == slot or inst:GetAttribute("SlotId") == slotName) then
			return inst
		end
	end
	return nil
end

local function rootOf(player: Player?): BasePart?
	local character = if player then player.Character else nil
	local root = if character then character:FindFirstChild("HumanoidRootPart") else nil
	return if root and root:IsA("BasePart") then root else nil
end

-- Pied de l'objet (position), et la direction de l'allée, de la rue et le point de la vitrine.
local function frameOf(store: Model?, payload: Payload, slot: string): (Vector3?, CFrame?, Vector3?, Vector3?)
	local position: Vector3? = nil
	local slotFrame: CFrame? = nil
	if store then
		local attachment = store:FindFirstChild(slot, true)
		if attachment and attachment:IsA("Attachment") then
			slotFrame = attachment.WorldCFrame
		else
			local box = taggedIn(SHELF_BOX_TAG, store, slot, payload.SlotName) or taggedIn(SHELF_ITEM_TAG, store, slot, payload.SlotName)
			if box and box:IsA("PVInstance") then
				slotFrame = (box :: PVInstance):GetPivot()
			end
		end
	end
	if slotFrame then
		position = slotFrame.Position
	else
		local root = rootOf(payload.Opener)
		if root then
			local front = root.CFrame * CFrame.new(0, -3, -4)
			slotFrame = front
			position = front.Position
		end
	end
	if position == nil then
		return nil, nil, nil, nil
	end
	local center: Vector3? = nil
	local window: Vector3? = nil
	if store then
		local bounds = store:FindFirstChild("Bounds", true)
		center = if bounds and bounds:IsA("BasePart") then bounds.Position else store:GetPivot().Position
		local glass = store:FindFirstChild("Window", true)
		if glass and glass:IsA("BasePart") then
			window = glass.Position
		elseif glass and glass:IsA("Model") then
			window = glass:GetPivot().Position
		end
	end
	return position, slotFrame, center, window
end

-- Objet ---------------------------------------------------------------------------------------------------------

local function v0Item(color: Color3): Model
	local model = Instance.new("Model")
	local root = Instance.new("Part")
	root.Name = "Root"
	root.Size = Vector3.new(1.2, 1.6, 1.2)
	root.CFrame = CFrame.new(0, 0.8, 0)
	root.PivotOffset = CFrame.new(0, -0.8, 0)
	root.Color = color
	root.Material = Enum.Material.SmoothPlastic
	root.Anchored = true
	root.Parent = model
	model.PrimaryPart = root
	return model
end

local function buildItem(payload: Payload): Model
	local def = Items.ById[payload.ItemId]
	local rarity = Rarities.ById[payload.Rarity]
	local model: Model? = nil
	local assets = ReplicatedStorage:FindFirstChild("Assets")
	local folder = if assets then assets:FindFirstChild("Items") else nil
	local template = if folder and def then folder:FindFirstChild(def.Asset, true) else nil
	if template and (template:IsA("Model") or template:IsA("BasePart")) then
		local clone = template:Clone()
		if clone then
			stripScripts(clone)
			if clone:IsA("Model") then
				model = clone
			elseif clone:IsA("BasePart") then
				local wrapper = Instance.new("Model")
				clone.Parent = wrapper
				wrapper.PrimaryPart = clone
				model = wrapper
			end
		end
	else
		sayOnce(`item:{payload.ItemId}`, `modèle de {payload.ItemId} absent de Assets/Items : bloc V0`)
	end
	local object = model or v0Item(if rarity then rarity.Color else Color3.new(1, 1, 1))
	for _, part in partsOf(object) do
		part.Anchored = true
	end
	quiet(object)
	object.Name = "RevealItem"
	-- a225 : la mutation habille la copie comme les autres objets (MutationFxController, tag RevealItem),
	-- suivie dès son entrée dans le jeu (onReveal) et retirée avec elle (finish).
	object:SetAttribute("MutationEffect", payload.Mutation)
	CollectionService:AddTag(object, "RevealItem")
	return object
end

local function heightOf(model: Model): number
	local ok, size = pcall(function()
		return model:GetExtentsSize()
	end)
	if ok and typeof(size) == "Vector3" and (size :: Vector3).Y > 0 then
		return (size :: Vector3).Y
	end
	return 1.6
end

-- Rig de caméra de Clément ------------------------------------------------------------------------------------

local function rigTemplate(): Instance?
	local current: Instance? = ReplicatedStorage
	for _, segment in Reveal.RigPath do
		current = if current then current:FindFirstChild(segment) else nil
	end
	return current
end

local function buildRig(scene: Scene)
	local template = rigTemplate()
	if template == nil or not template:IsA("Model") then
		sayOnce("rig", `{table.concat(Reveal.RigPath, "/")} absent : cinématique en repli codé (L-198)`)
		return
	end
	local rig = template:Clone()
	stripScripts(rig)
	local camPart = rig:FindFirstChild(Reveal.CameraPart, true)
	local anchorPart = rig:FindFirstChild(Reveal.ItemAnchor, true)
	if camPart == nil or not camPart:IsA("BasePart") or anchorPart == nil or not anchorPart:IsA("BasePart") then
		sayOnce("rigparts", `CAM_Reveal sans {Reveal.CameraPart} ou {Reveal.ItemAnchor} (pièces) : repli codé`)
		rig:Destroy()
		return
	end
	local controller = rig:FindFirstChildWhichIsA("AnimationController", true)
	local animator: Animator? = nil
	if controller then
		local found = controller:FindFirstChildOfClass("Animator")
		if found then
			animator = found
		else
			local created = Instance.new("Animator")
			created.Parent = controller
			animator = created
		end
	else
		sayOnce("rigctrl", "CAM_Reveal sans AnimationController : repli codé, caméra sur CameraPart immobile")
	end
	quiet(rig)
	camPart.LocalTransparencyModifier = 1
	anchorPart.LocalTransparencyModifier = 1
	local offset = anchorPart.CFrame:ToObjectSpace(rig:GetPivot())
	rig:PivotTo(scene.base * offset)
	rig.Name = "RevealRig"
	rig.Parent = fxFolder()
	scene.rig = rig
	scene.camPart = camPart
	scene.anchorPart = anchorPart
	scene.animator = animator
	scene.animFolder = AnimPlayer.modelFolder(rig)
	table.insert(scene.created, rig)
end

-- Caméra de l'ouvreur ------------------------------------------------------------------------------------------

local function takeCamera(scene: Scene)
	local camera = Workspace.CurrentCamera
	if camera == nil then
		return
	end
	local ok = pcall(function()
		scene.cameraType = camera.CameraType
		scene.cameraSubject = camera.CameraSubject
		scene.blendFrom = camera.CFrame
		scene.playerLook = camera.CFrame.LookVector
		camera.CameraType = Enum.CameraType.Scriptable
	end)
	scene.cameraTaken = ok
end

local function giveCamera(scene: Scene)
	if not scene.cameraTaken then
		return
	end
	scene.cameraTaken = false
	local camera = Workspace.CurrentCamera
	if camera == nil then
		return
	end
	pcall(function()
		-- Vague 75 (a259) : jamais rendue en Scriptable (prise pendant une autre cinématique, la capture par exemple : la
		-- caméra resterait figée une fois les deux finies).
		local before = scene.cameraType
		camera.CameraType = if before and before ~= Enum.CameraType.Scriptable then before else Enum.CameraType.Custom
		local character = localPlayer.Character
		local humanoid = if character then character:FindFirstChildOfClass("Humanoid") else nil
		local subject = scene.cameraSubject
		camera.CameraSubject = (if subject and subject.Parent ~= nil then subject else humanoid) :: any
	end)
end

-- Retour au jeu (f70c4, Config/Reveal.Return) -------------------------------------------------------------------
-- La caméra du jeu est rendue tout de suite (le joueur bouge et tourne la caméra comme d'habitude), tournée derrière le
-- perso ; pendant Return.Time s, ce qui est montré glisse du dernier plan vers ce qu'elle calcule. Pour qu'elle ne
-- prenne pas le mélange pour sa propre direction, son CFrame à elle lui est remis juste avant qu'elle calcule
-- (priorité Camera − 1) ; le mélange est écrit juste après (Camera + 1). Les pièces cachées par la scène restent cachées
-- jusqu'à la fin du retour (la vue ne repasse pas derrière un rayon redevenu opaque).
-- 2e passe (Play de fusion71) : le mur (L-234) se cherche depuis un point qui glisse du point visé par le dernier plan
-- vers la tête du perso (plus de Camera.Focus, encore celui d'avant la scène à la première image : éclair sous le sol) ;
-- les persos et PNJ (vigile, foule) sont ignorés ; la caméra rapprochée par un obstacle s'en éloigne à OutSpeed au plus.

type Return = {
	scene: Scene,
	given: boolean, -- caméra du jeu rendue (première image du retour)
	t: number,
	time: number,
	from: CFrame, -- dernier plan de la cinématique
	own: CFrame?, -- CFrame calculé par la caméra du jeu à cette image (avant le mélange)
	fade: any, -- Reveal/Unbox.ScreenFade (champ de vision, bords), ou nil
	origin: Vector3, -- point visé par le dernier plan (départ du rayon tête → caméra)
	pull: number, -- studs dont un obstacle rapproche la caméra en ce moment
	hidden: { [BasePart]: number },
	connections: { RBXScriptConnection },
}

local RETURN_BEFORE = "RevealReturnBefore"
local RETURN_AFTER = "RevealReturnAfter"
local back: Return? = nil

local function endReturn()
	local current = back
	if current == nil then
		return
	end
	back = nil
	pcall(RunService.UnbindFromRenderStep, RunService, RETURN_BEFORE)
	pcall(RunService.UnbindFromRenderStep, RunService, RETURN_AFTER)
	for _, connection in current.connections do
		connection:Disconnect()
	end
	if not current.given then
		giveCamera(current.scene) -- coupé avant sa première image
	end
	if current.fade and Unbox then
		Unbox.ScreenFade(current.fade, 1)
	end
	showHidden(current.scene, current.hidden)
end

-- Distance libre de `origin` vers `target` : ce qui les sépare, moins Margin (jamais derrière un mur, L-234). Les
-- persos, les PNJ (tout modèle avec un Humanoid : vigile, foule), les volumes invisibles et la scène sont ignorés.
local function clearReach(current: Return, origin: Vector3, target: Vector3): number
	local offset = target - origin
	local full = offset.Magnitude
	if full < 1e-3 then
		return full
	end
	local exclude: { Instance } = { fxFolder() }
	for _, player in Players:GetPlayers() do
		if player.Character then
			table.insert(exclude, player.Character)
		end
	end
	for part in current.hidden do
		table.insert(exclude, part)
	end
	for _ = 1, 8 do
		local ok, hit = pcall(function(): RaycastResult?
			local params = RaycastParams.new()
			params.FilterType = Enum.RaycastFilterType.Exclude
			params.FilterDescendantsInstances = exclude
			params.RespectCanCollide = true
			return Workspace:Raycast(origin, offset, params)
		end)
		if not ok or hit == nil then
			return full
		end
		local part = hit.Instance
		local model = part:FindFirstAncestorWhichIsA("Model")
		while model and model:FindFirstChildOfClass("Humanoid") == nil do
			model = model:FindFirstAncestorWhichIsA("Model")
		end
		if model then
			table.insert(exclude, model) -- perso ou PNJ
			continue
		end
		if part:IsA("BasePart") and part.Transparency >= 0.95 then
			table.insert(exclude, part) -- volume invisible
			continue
		end
		return math.max((hit.Position - origin).Magnitude - Reveal.Return.Margin, 0)
	end
	return full
end

-- Première image du retour : la caméra du jeu est rendue (avant qu'elle calcule), tournée derrière le perso (sa
-- direction en ce moment) à l'inclinaison de la caméra du joueur avant la scène ; le dernier plan est gardé.
local function handOver(current: Return, camera: Camera)
	current.given = true
	current.from = camera.CFrame
	local scene = current.scene
	local character = localPlayer.Character
	local root = if character then character:FindFirstChild("HumanoidRootPart") else nil
	local look = scene.playerLook or current.from.LookVector
	local pitch = math.clamp(math.asin(math.clamp(look.Y, -1, 1)), Reveal.Return.PitchMin, Reveal.Return.PitchMax)
	local facing: Vector3 = (if root and root:IsA("BasePart") then flat(root.CFrame.LookVector) else nil)
		or flat(current.from.LookVector)
		or Vector3.new(0, 0, -1)
	local direction = facing * math.cos(pitch) + UP * math.sin(pitch)
	-- Point visé par le dernier plan : sur son axe, à la profondeur de l'objet (onLand), sinon de la tête.
	local target = scene.returnFocus or (if root and root:IsA("BasePart") then root.Position + UP * 1.5 else nil)
	local depth = if target then (target - current.from.Position):Dot(current.from.LookVector) else 0
	current.origin = current.from.Position + current.from.LookVector * math.max(depth, 0.5)
	giveCamera(scene)
	pcall(function()
		local at = current.from.Position
		camera.CFrame = CFrame.lookAt(at, at + direction) -- la caméra du jeu part de cette direction
	end)
end

local function returnBefore()
	local current = back
	local camera = Workspace.CurrentCamera
	if current == nil or camera == nil then
		return
	end
	if not current.given then
		handOver(current, camera)
	elseif current.own and camera.CameraType ~= Enum.CameraType.Scriptable then
		camera.CFrame = current.own :: CFrame
	end
end

-- Tête du perso (point que la caméra du jeu suit), sinon nil.
local function headPosition(): Vector3?
	local character = localPlayer.Character
	local head = if character then character:FindFirstChild("Head") else nil
	if head and head:IsA("BasePart") then
		return head.Position
	end
	local root = if character then character:FindFirstChild("HumanoidRootPart") else nil
	return if root and root:IsA("BasePart") then root.Position + UP * 1.5 else nil
end

local function returnAfter(dt: number)
	local current = back
	local camera = Workspace.CurrentCamera
	if current == nil or not current.given then
		return
	end
	if camera == nil or camera.CameraType == Enum.CameraType.Scriptable then
		endReturn() -- une autre caméra scriptée a pris la main : elle décide
		return
	end
	local R = Reveal.Return
	current.t += dt
	local e = Logic.easeInOut(math.min(current.t / current.time, 1))
	local own = camera.CFrame
	current.own = own
	if current.fade and Unbox then
		Unbox.ScreenFade(current.fade, e, Logic.easeInOut(if R.FovTime > 0 then math.min(current.t / R.FovTime, 1) else 1))
	end
	-- Un obstacle peut rapprocher la caméra d'un coup (L-234), elle s'en éloigne à OutSpeed au plus.
	local cf = current.from:Lerp(own, e)
	local origin = current.origin:Lerp(headPosition() or current.origin, e)
	local offset = cf.Position - origin
	local wanted = offset.Magnitude
	local blocked = wanted - clearReach(current, origin, cf.Position)
	current.pull = math.clamp(math.max(blocked, current.pull - R.OutSpeed * dt), 0, wanted)
	if current.t >= current.time and (current.pull <= 0.05 or current.t >= current.time + R.Settle) then
		endReturn() -- l'image est déjà celle de la caméra du jeu
		return
	end
	if wanted > 1e-3 then
		cf = cf.Rotation + (origin + offset.Unit * (wanted - current.pull))
	end
	camera.CFrame = cf
end

local function startReturn(scene: Scene, fade: any)
	endReturn()
	local character = localPlayer.Character
	local humanoid = if character then character:FindFirstChildOfClass("Humanoid") else nil
	if humanoid == nil or Reveal.Return.Time <= 0 then
		giveCamera(scene)
		if fade and Unbox then
			Unbox.ScreenFade(fade, 1)
		end
		return
	end
	local current: Return = {
		scene = scene,
		given = false,
		t = 0,
		time = Reveal.Return.Time,
		from = CFrame.identity, -- dernier plan, pris à la première image (handOver)
		own = nil,
		fade = fade,
		origin = Vector3.zero, -- pris à la première image (handOver)
		pull = 0,
		hidden = scene.hidden,
		connections = {},
	}
	scene.hidden = {}
	back = current
	table.insert(current.connections, humanoid.Died:Connect(endReturn))
	table.insert(current.connections, localPlayer.CharacterRemoving:Connect(endReturn))
	RunService:BindToRenderStep(RETURN_BEFORE, Enum.RenderPriority.Camera.Value - 1, returnBefore)
	RunService:BindToRenderStep(RETURN_AFTER, Enum.RenderPriority.Camera.Value + 1, returnAfter)
end

-- L-568 : le joueur local est poursuivi (ChaseController.IsChased) ; contrôleur absent ou en erreur : non.
local function chased(): boolean
	local chase = sibling("ChaseController")
	if chase == nil or type(chase.IsChased) ~= "function" then
		return false
	end
	local ok, result = pcall(chase.IsChased)
	return ok and result == true
end

-- L-568 : HUD caché au moment fort (masque Reveal.Card.FocusKey), posé au Reveal chez l'ouvreur, à partir de Rare, hors
-- poursuite, pour Reveal.Card.FocusSeconds[rareté] s.
local function startFocus(scene: Scene)
	if not scene.v2 or not scene.opener or Card == nil or chased() then
		return
	end
	local seconds = Card.FocusSeconds(scene.payload.Rarity)
	if seconds <= 0 then
		return
	end
	scene.focusLeft = seconds
	HudMask.Push(Reveal.Card.FocusKey, Card.FocusSpec())
end

local function stopFocus(scene: Scene)
	if scene.focusLeft == nil then
		return
	end
	scene.focusLeft = nil
	HudMask.Pop(Reveal.Card.FocusKey)
end

local function stepFocus(scene: Scene, dt: number)
	local left = scene.focusLeft
	if left == nil then
		return
	end
	left -= dt
	if left <= 0 or chased() then
		stopFocus(scene) -- une poursuite qui commence : le HUD revient tout de suite
	else
		scene.focusLeft = left
	end
end

-- L-768 : la mise en scène retirée tout de suite (barres, flash, halo, assombrissement) ; la caméra n'a plus de calque.
-- Idempotent (UnboxCinema.Destroy).
local function stopCinema(scene: Scene)
	local cinema = scene.cinema
	if cinema == nil then
		return
	end
	scene.cinema = nil
	pcall(UnboxCinema.Destroy, cinema)
end

-- soft (f70c4) : fin normale (Land), retour au jeu en douceur ; sinon (mort, départ, nouvelle cinématique) d'un coup.
-- L-768 : sauf en fin normale (les barres sortent en Cinema.Bars.Out s, retirées à la fin de la scène), la mise en scène
-- est retirée d'un coup.
local function releaseOpener(scene: Scene, soft: boolean?)
	if soft ~= true then
		stopCinema(scene)
	end
	local fade = if scene.unbox then Unbox.Release(scene.unbox, soft == true) else nil
	if scene.chest and Chest then
		fade = Chest.Release(scene.chest) -- L-894 : champ de vision de la partition, rendu en fondu (Unbox.ScreenFade)
	end
	if soft == true and scene.cameraTaken then
		startReturn(scene, fade)
	else
		giveCamera(scene)
		if fade then
			Unbox.ScreenFade(fade, 1)
		end
	end
	stopFocus(scene)
	if scene.masked then
		scene.masked = false
		HudMask.Pop(Reveal.MaskKey)
		if soft == true then
			playSound(Reveal.Sounds.HudBack) -- a279 (L-229) : UI_Whoosh, les boutons du HUD reviennent
		end
	end
end

-- Pied de l'objet en ce moment (ItemAnchor animé, sinon le cadre de départ).
local function anchorFrame(scene: Scene): CFrame
	local anchor = scene.anchorPart
	if anchor and anchor.Parent ~= nil then
		return anchor.CFrame
	end
	return scene.base
end

-- Cantin 10/12 (Features.UnboxAisleCamera, Reveal/AisleCamera) : allée serrée, la caméra de l'ouvreur prend un angle
-- dégagé au lieu de se coller au rayon d'en face ; nil (coupé, vue dégagée, rien de mieux) : la caméra d'avant.
local function aisleTarget(scene: Scene, stage: string, focus: Vector3?, from: Vector3?, scale: number): CFrame?
	if AisleCamera == nil or scene.unbox == nil then
		return nil
	end
	local memo = aisleMemos[scene]
	if memo == nil then
		memo = AisleCamera.New()
		aisleMemos[scene] = memo
	end
	if not memo.on then
		return nil
	end
	if focus == nil or from == nil then
		focus, from = AisleCamera.UnboxAim(scene.unbox, UnboxConfig.New)
	end
	if focus == nil or from == nil then
		return nil
	end
	local cam = UnboxConfig.New.Camera
	local ok, spot = pcall(AisleCamera.Spot, memo, {
		stage = stage,
		focus = focus,
		from = from,
		scale = scale,
		store = scene.store,
		exclude = { fxFolder() },
		room = cam.Room or 1.2,
		margin = cam.Margin or 0.6,
		now = os.clock(),
	})
	if ok and typeof(spot) == "Vector3" then
		return CFrame.lookAt(spot, focus)
	end
	return nil
end

local function cameraTarget(scene: Scene): CFrame
	if scene.unbox and scene.stage == "Unbox" then
		return aisleTarget(scene, "Unbox", nil, nil, 1) or Unbox.CameraTarget(scene.unbox)
	end
	local s = math.max(if scene.fired.Reveal then scene.shownScale else scene.startScale, Reveal.Camera.MinScale)
	local anchor = anchorFrame(scene)
	local camPart = scene.camPart
	if camPart and scene.mode == "Anim" then
		local offset = anchor:ToObjectSpace(camPart.CFrame)
		return anchor * Logic.scaledOffset(offset, s)
	end
	local CAM = Reveal.Camera
	local base = scene.base.Position
	local height = scene.itemHeight * s
	if scene.payload.SizeClass == "Colossal" and scene.fired.Explode then
		local h = scene.itemHeight * scene.shownScale
		local from = Vector3.new(scene.frontPoint.X, base.Y, scene.frontPoint.Z)
			+ scene.front * (CAM.FarBack + 1.2 * h)
			+ UP * (CAM.FarUp + 0.6 * h)
		return CFrame.lookAt(from, base + UP * (h * 0.5))
	end
	local look = base + UP * (height * CAM.LookHeight)
	local from = base + scene.aisle * (CAM.Distance * s) + UP * (CAM.Height * s)
	local aisle = aisleTarget(scene, "Reveal", look, from, s) -- Cantin 10/12 : allée serrée (nil : comme avant)
	if aisle then
		return aisle
	end
	if scene.unbox then
		from = Unbox.Clear(scene.unbox, from, look) -- L-234 : jamais dans un mur ni derrière un rayon
	end
	return CFrame.lookAt(from, look)
end

-- L-768 (Reveal/UnboxCinema) : calque « cinéma » sur l'image calculée par updateCamera. Weight 0 : l'image d'avant (avec
-- la secousse seule) ; sinon le plan de la mise en scène, mêlé à l'image d'avant pendant le rapprochement : orbite autour
-- du centre de l'objet au cap de départ (celui de la caméra d'avant) + Sweep, à l'élévation Elevation, à la distance qui
-- donne à l'objet la hauteur Screen de l'écran (champ de vision de référence Cinema.Camera.Fov), visée Aim au-dessus ;
-- jamais dans un mur (Unbox.Clear, à chaque image). Secousse : décalage parallèle (aucune rotation de la caméra).
-- L-843 (Features.UnboxCinemaV2, Cinema.V2) : calque v2. Avant l'éclatement, la caisse montrée par Reveal/Unbox est cadrée
-- de près (UnboxCinema.SetCrate à chaque image, puis Crate) ; après, de la caisse à l'objet (Shot.Mix) ; distance bornée
-- à Cinema.V2.Distance.Max (UnboxCinema.Distance) ; cap côté allée (là où sort l'objet, comme Unbox.CameraTarget) ;
-- jamais dans un mur (Unbox.Clear) ; secousse verticale seule. Caisse pas encore vue avant l'éclatement : l'image d'avant.
local function cinemaLayerV2(scene: Scene, cinema: any, base: CFrame): CFrame
	local C = UnboxConfig.Cinema.Camera
	local unbox: any = scene.unbox
	if unbox and cinema.burstT == nil then
		local box = unbox.box
		if box and box.Parent ~= nil then
			local ok, frame, size = pcall(function()
				return box:GetBoundingBox()
			end)
			if ok and typeof(frame) == "CFrame" and typeof(size) == "Vector3" then
				UnboxCinema.SetCrate(cinema, frame.Position, size.Y)
			end
		end
	end
	local shot = UnboxCinema.Shot(cinema)
	local tanHalf = math.tan(math.rad(C.Fov) / 2)
	local height = math.max(scene.itemHeight * math.max(scene.shownScale, 0.01), 0.3)
	local center = anchorFrame(scene).Position + UP * (height * 0.5)
	local out = base
	local crateCenter, crateDistance = UnboxCinema.Crate(cinema)
	if shot.Weight > 0 and (crateCenter ~= nil or cinema.burstT ~= nil) then
		local distance = UnboxCinema.Distance(cinema, height, shot.Screen, height)
		local mix = if crateCenter then shot.Mix else 1
		local aimAt = center
		if crateCenter and mix < 1 then
			aimAt = crateCenter:Lerp(center, mix)
			distance = crateDistance + (distance - crateDistance) * mix
		end
		UnboxCinema.SetAzimuth(cinema, math.atan2(scene.aisle.X, scene.aisle.Z))
		local az = (UnboxCinema.Azimuth(cinema) or 0) + math.rad(shot.Sweep)
		local el = math.rad(shot.Elevation)
		local direction = Vector3.new(math.sin(az) * math.cos(el), math.sin(el), math.cos(az) * math.cos(el))
		local focus = aimAt + UP * (distance * tanHalf * 2 * shot.Aim)
		local from = aimAt + direction * distance
		if scene.unbox then
			from = Unbox.Clear(scene.unbox, from, focus) -- L-234 : jamais dans un mur ni derrière un rayon
		end
		local shotFrame = CFrame.lookAt(from, focus)
		out = if shot.Weight >= 1 then shotFrame else base:Lerp(shotFrame, shot.Weight)
	end
	if shot.ShakeY ~= 0 then
		local screen = 2 * math.max((out.Position - center).Magnitude, 1) * tanHalf
		out = out + out.UpVector * (shot.ShakeY * screen)
	end
	return out
end

local function cinemaLayer(scene: Scene, cinema: any, base: CFrame): CFrame
	if UnboxCinema.IsV2(cinema) then
		return cinemaLayerV2(scene, cinema, base) -- L-843
	end
	local C = UnboxConfig.Cinema.Camera
	local shot = UnboxCinema.Shot(cinema)
	local tanHalf = math.tan(math.rad(C.Fov) / 2)
	local height = math.max(scene.itemHeight * math.max(scene.shownScale, 0.01), 0.3)
	local center = anchorFrame(scene).Position + UP * (height * 0.5)
	local out = base
	if shot.Weight > 0 then
		local distance = math.clamp(height / (2 * tanHalf * shot.Screen), C.Distance.Min, C.Distance.Max)
		local azimuth = UnboxCinema.Azimuth(cinema)
		if azimuth == nil then
			local offset = base.Position - center
			azimuth = math.atan2(offset.X, offset.Z)
			UnboxCinema.SetAzimuth(cinema, azimuth)
		end
		local az = (azimuth :: number) + math.rad(shot.Sweep)
		local el = math.rad(shot.Elevation)
		local direction = Vector3.new(math.sin(az) * math.cos(el), math.sin(el), math.cos(az) * math.cos(el))
		local focus = center + UP * (distance * tanHalf * 2 * shot.Aim)
		local from = center + direction * distance
		if scene.unbox then
			from = Unbox.Clear(scene.unbox, from, focus) -- L-234 : jamais dans un mur ni derrière un rayon
		end
		local shotFrame = CFrame.lookAt(from, focus)
		out = if shot.Weight >= 1 then shotFrame else base:Lerp(shotFrame, shot.Weight)
	end
	if shot.ShakeX ~= 0 or shot.ShakeY ~= 0 then
		local screen = 2 * math.max((out.Position - center).Magnitude, 1) * tanHalf
		out = out + out.RightVector * (shot.ShakeX * screen) + out.UpVector * (shot.ShakeY * screen)
	end
	return out
end

-- L-881 point 2 (scene.tidy ; Reveal/CrateFit) : caméra de l'ouvreur hors rig CAM_Reveal, caisse encore là (avant
-- l'éclatement) : reculée dans l'axe de sa visée tant que la caisse dépasse 60 % de la largeur de l'image
-- (ou 80 % de sa hauteur ; valeurs dans Reveal/CrateFit), puis Unbox.Clear (jamais derrière un mur ; les meubles
-- de la nouvelle vue sont cachés).
-- Un mur qui la rapprocherait plus près qu'avant : l'image d'avant.
local function fitCrate(scene: Scene, camera: Camera, frame: CFrame): CFrame
	local unbox: any = scene.unbox
	local box: Model? = if unbox then unbox.box else nil
	if not scene.opener or CrateFit == nil or Unbox == nil or scene.mode == "Anim" or box == nil or box.Parent == nil then
		return frame
	end
	local ok, boxFrame, size = pcall(function()
		return (box :: Model):GetBoundingBox()
	end)
	local viewport = camera.ViewportSize
	if not ok or typeof(boxFrame) ~= "CFrame" or typeof(size) ~= "Vector3" or viewport.X <= 0 or viewport.Y <= 0 then
		return frame
	end
	local corners: { Vector3 } = {}
	for _, sx in { -0.5, 0.5 } do
		for _, sy in { -0.5, 0.5 } do
			for _, sz in { -0.5, 0.5 } do
				table.insert(corners, boxFrame * Vector3.new(sx * size.X, sy * size.Y, sz * size.Z))
			end
		end
	end
	local tanHalf = math.tan(math.rad(camera.FieldOfView) / 2)
	local back = CrateFit.Back(frame.Position, frame.LookVector, frame.RightVector, frame.UpVector, corners, tanHalf, viewport.X / viewport.Y)
	if type(back) ~= "number" or back <= 0 then
		return frame
	end
	local center = boxFrame.Position
	local from = frame.Position - frame.LookVector * back
	local okClear, cleared = pcall(Unbox.Clear, unbox, from, center)
	if okClear and typeof(cleared) == "Vector3" then
		from = cleared
	end
	if (from - center).Magnitude <= (frame.Position - center).Magnitude then
		return frame
	end
	return CFrame.new(from) * frame.Rotation
end

local function updateCamera(scene: Scene, dt: number)
	if not scene.cameraTaken or scene.v22 then
		return -- L-912 : le film v22b mène lui-même la caméra
	end
	if scene.v29pick then
		return -- L-953 suite QTE : le crochetage V29 mène lui-même la caméra
	end
	local camera = Workspace.CurrentCamera
	if camera == nil then
		return
	end
	if scene.chest and Chest then
		-- L-894 : la caméra de la partition (Reveal/Chest), entrée en fondu depuis celle du joueur ; champ de vision compris.
		local okCam, frame, fov = pcall(Chest.Camera, scene.chest)
		if okCam and typeof(frame) == "CFrame" then
			scene.blend += dt
			local blendIn: number = UnboxConfig.New.Camera.BlendIn or 0
			local from = scene.blendFrom
			local result = if from and scene.blend < blendIn then from:Lerp(frame, Logic.easeInOut(scene.blend / blendIn)) else frame
			pcall(function()
				camera.CFrame = result
				if type(fov) == "number" then
					camera.FieldOfView = fov
				end
			end)
		end
		return
	end
	local target = cameraTarget(scene)
	scene.blend += dt
	local result: CFrame
	-- Vague 75 (a259, T-222) : à l'entrée dans l'ouverture du colis, fondu (départ et arrivée en douceur) depuis la caméra du
	-- joueur ; le lissage du repli, qui part d'un coup, ne sert qu'ensuite.
	local unboxBlend: number = if scene.unbox and scene.stage == "Unbox" then UnboxConfig.New.Camera.BlendIn or 0 else 0
	if scene.mode ~= "Anim" and scene.blendFrom and scene.blend < unboxBlend then
		result = (scene.blendFrom :: CFrame):Lerp(target, Logic.easeInOut(scene.blend / unboxBlend))
	elseif scene.mode == "Anim" then
		local from = scene.blendFrom
		if from and scene.blend < Reveal.Camera.BlendIn then
			result = from:Lerp(target, Logic.easeInOut(scene.blend / Reveal.Camera.BlendIn))
		else
			result = target
		end
	else
		local alpha = 1 - math.exp(-Reveal.Camera.Smooth * dt)
		result = camera.CFrame:Lerp(target, alpha)
	end
	local cinema = scene.cinema
	if cinema then
		local ok, layered = pcall(cinemaLayer, scene, cinema, result)
		if ok and typeof(layered) == "CFrame" then
			result = layered
		end
	end
	if scene.tidy then
		local okFit, fitted = pcall(fitCrate, scene, camera, result) -- L-881 point 2
		if okFit and typeof(fitted) == "CFrame" then
			result = fitted
		end
	end
	pcall(function()
		camera.CFrame = result
	end)
end

-- Billboard et effets du Reveal ------------------------------------------------------------------------------------

local function boardTemplate(): BillboardGui?
	local current: Instance? = ReplicatedStorage
	for _, segment in UI.BillboardFolder do
		current = if current then current:FindFirstChild(segment) else nil
	end
	local found = if current then current:FindFirstChild(Reveal.Board) else nil
	if found and found:IsA("BillboardGui") then
		return found
	end
	return nil
end

local function v0Board(): BillboardGui
	local board = Instance.new("BillboardGui")
	board.Size = UDim2.fromOffset(Reveal.BoardV0Size.X, Reveal.BoardV0Size.Y)
	board.AlwaysOnTop = true
	board.LightInfluence = 0
	local names = { "ItemName", "Rarity", "Weight", "Mutation", "Odds", "Income" } -- a287 : Odds et Income en plus
	for index, name in names do
		local label = Instance.new("TextLabel")
		label.Name = name
		label.BackgroundTransparency = 1
		label.Size = UDim2.fromScale(1, 1 / #names)
		label.Position = UDim2.fromScale(0, (index - 1) / #names)
		label.TextScaled = true
		label.Font = Enum.Font.GothamBold
		label.TextColor3 = Color3.new(1, 1, 1)
		label.TextStrokeTransparency = 0
		label.Parent = board
	end
	return board
end

local function setText(board: Instance, name: string, text: string?, color: Color3?)
	local label = Find.path(board, name)
	if label == nil or not label:IsA("TextLabel") then
		return
	end
	if text == nil then
		label.Visible = false
		return
	end
	label.Text = text
	if color then
		label.TextColor3 = color
	end
end

-- a287 (2026-11-21, Cantin : « tous les objets ont une chance sur 112 », le texte d'exemple de Clément) : revenu de
-- l'objet révélé, « +$3/s », comme une fois exposé (DisplayService : Formulas.ItemIncome × Mutations.IncomeMultiplier,
-- l'effet de la mutation et le poids compris, sans le multiplicateur du joueur) ; nil si illisible (ligne cachée).
local function incomeText(payload: Payload): string?
	-- a493 (Cantin, 26/11) : le nombre du serveur, celui de la boutique, tel quel ; absent (ancien serveur, caisse
	-- Robux) : le calcul d'a287 ci-dessous.
	if payload.Income ~= nil then
		return `+{Format.money(payload.Income)}/s`
	end
	local ok, base = pcall(Formulas.ItemIncome, payload.ItemId, nil)
	if not ok or type(base) ~= "number" or base ~= base or base < 0 or base >= math.huge then
		return nil
	end
	local mutation = if payload.Mutation then { Effect = payload.Mutation } else nil
	local okFactor, factor = pcall(Mutations.IncomeMultiplier, mutation, if payload.Weight > 0 then payload.Weight else nil)
	local safe = if okFactor and type(factor) == "number" and factor == factor and factor >= 0 and factor < math.huge then factor else 1
	return `+{Format.money(Formulas.RoundIncome(base * safe))}/s` -- a493 : même arrondi que la boutique
end

-- L-881 point 3 (scene.tidy) : un seul billboard de stats à la fois. BB_UnboxOdds (copie « UnboxOdds » de Reveal/Unbox)
-- éteint tant que le texte du colis (RevealCrateBoard) ou la carte de l'objet (RevealBoard) est là, rallumé quand le texte
-- du colis part avant la carte (défilement). Seul son Enabled est touché, et seulement s'il était allumé.
local function syncOdds(scene: Scene)
	if not scene.tidy then
		return
	end
	local unbox: any = scene.unbox
	local odds: Instance? = if unbox then unbox.board else nil
	if odds == nil or not odds:IsA("BillboardGui") or odds.Parent == nil then
		return
	end
	local board = odds :: BillboardGui
	if scene.crateBoard ~= nil or scene.board ~= nil then
		if board.Enabled then
			board.Enabled = false
			scene.oddsHidden = board
		end
	elseif scene.oddsHidden == board then
		scene.oddsHidden = nil
		board.Enabled = true
	end
end

local function showBoard(scene: Scene)
	local item = scene.item
	local adornee = if item then (item.PrimaryPart or item:FindFirstChildWhichIsA("BasePart", true)) else nil
	if adornee == nil then
		return
	end
	local template = boardTemplate()
	local board: BillboardGui = if template then template:Clone() else v0Board()
	local payload = scene.payload
	local def = Items.ById[payload.ItemId]
	local rarity = Rarities.ById[payload.Rarity]
	setText(board, "ItemName", if def then def.DisplayName else payload.ItemId, nil)
	setText(board, "Rarity", if rarity then rarity.DisplayNameUpper else string.upper(payload.Rarity), if rarity then rarity.Color else nil)
	setText(board, "Weight", if payload.Weight > 0 then Logic.formatWeight(payload.Weight) else nil, nil)
	setText(board, "Mutation", if payload.Mutation then string.upper(payload.Mutation) else nil, nil)
	-- a287 : la vraie cote du plan du serveur (la même que la dernière de BB_UnboxOdds), cachée sans plan ; le revenu.
	-- L-538 : à l'échelle de la zone pour un colis de rayon de magasin PNJ (scaleOf), la même fonction que BB_UnboxOdds.
	setText(board, "Odds", if UnboxPlan then UnboxPlan.finalOddsText(payload.Plan, scaleOf(payload)) else nil, nil)
	setText(board, "Income", incomeText(payload), nil)
	if scene.grow then
		-- L-706 : SizeClass caché jusqu'à Top, Weight au poids de départ (avant que Card ne lise les lignes visibles).
		pcall(RevealGrow.Board, scene.grow, board)
	end
	if scene.v2 and Card then
		-- L-568 : NEW! seulement à la première obtention (Index de l'ouvreur au début de la scène) ; carte posée sur le haut
		-- de l'objet ; lignes montrées une par une (animations réduites : tout d'un coup, comme avant).
		local badge = Find.path(board, Reveal.Card.NewBadge)
		if badge and badge:IsA("GuiObject") then
			badge.Visible = scene.isNew
		end
		if Reveal.Card.LiftHalfHeight then
			scene.cardLift = Card.Lift(board)
		end
		if not Card.Reduced() then
			scene.card = Card.Begin(board)
		end
	end
	board.Name = "RevealBoard"
	board.Adornee = adornee
	board.Parent = fxFolder()
	scene.board = board
	table.insert(scene.created, board)
	syncOdds(scene) -- L-881 point 3
end

local function burst(scene: Scene, center: Vector3)
	if lowEnd(scene) then
		return
	end
	local assets = ReplicatedStorage:FindFirstChild("Assets")
	local fx = if assets then assets:FindFirstChild("FX") else nil
	local template = if fx then fx:FindFirstChild(Reveal.RevealFx, true) else nil
	if template == nil or not template:IsA("Model") then
		return
	end
	local copy = template:Clone()
	if copy == nil then
		return
	end
	stripScripts(copy)
	for _, part in partsOf(copy) do
		part.Anchored = true
	end
	quiet(copy)
	copy:PivotTo(CFrame.new(center))
	copy.Parent = fxFolder()
	table.insert(scene.created, copy)
	local rarity = Rarities.ById[scene.payload.Rarity]
	for _, d in copy:GetDescendants() do
		if d:IsA("ParticleEmitter") then
			if rarity then
				d.Color = ColorSequence.new(rarity.Color)
			end
			local count = d:GetAttribute("EmitCount")
			d:Emit(if type(count) == "number" then count else Reveal.RevealEmit)
		end
	end
end

-- Marqueurs ---------------------------------------------------------------------------------------------------------

local fire: (scene: Scene, marker: string) -> ()

local function itemCenter(scene: Scene): Vector3
	return anchorFrame(scene).Position + UP * (scene.itemHeight * scene.shownScale * 0.5)
end

-- L-768 : magasin étroit ? Au début du défilement, TightProbes rayons partent du centre de l'objet tout autour, à
-- l'élévation de départ et à la distance voulue : un obstacle (ni perso ni PNJ, ni volume invisible, ni la scène) à moins
-- de TightShare × cette distance borne l'orbite (UnboxCinema.Tight).
local function cinemaTight(scene: Scene, cinema: any)
	local C = UnboxConfig.Cinema.Camera
	local tanHalf = math.tan(math.rad(C.Fov) / 2)
	local height = math.max(scene.itemHeight * math.max(scene.shownScale, 0.01), 0.3)
	local center = anchorFrame(scene).Position + UP * (height * 0.5)
	local want = math.clamp(height / (2 * tanHalf * C.Screen.RollStart), C.Distance.Min, C.Distance.Max)
	if UnboxCinema.IsV2(cinema) then
		want = UnboxCinema.Distance(cinema, height, C.Screen.RollStart, height) -- L-843 : distance bornée de la V2
	end
	local exclude: { Instance } = { fxFolder() }
	for _, player in Players:GetPlayers() do
		if player.Character then
			table.insert(exclude, player.Character)
		end
	end
	for part in scene.hidden do
		table.insert(exclude, part)
	end
	local count = math.max(math.floor(C.TightProbes), 1)
	local el = math.rad(C.Elevation.Start)
	for i = 0, count - 1 do
		local az = 2 * math.pi * i / count
		local ray = Vector3.new(math.sin(az) * math.cos(el), math.sin(el), math.cos(az) * math.cos(el)) * want
		local skip = table.clone(exclude)
		for _ = 1, 6 do
			local params = RaycastParams.new()
			params.FilterType = Enum.RaycastFilterType.Exclude
			params.FilterDescendantsInstances = skip
			params.RespectCanCollide = true
			local hit = Workspace:Raycast(center, ray, params)
			if hit == nil then
				break
			end
			local part = hit.Instance
			local model = part:FindFirstAncestorWhichIsA("Model")
			while model and model:FindFirstChildOfClass("Humanoid") == nil do
				model = model:FindFirstAncestorWhichIsA("Model")
			end
			if model then
				table.insert(skip, model)
			elseif part:IsA("BasePart") and part.Transparency >= 0.95 then
				table.insert(skip, part)
			else
				if (hit.Position - center).Magnitude < C.TightShare * want then
					UnboxCinema.Tight(cinema)
					return
				end
				break
			end
		end
	end
end

-- L-768 : moment de la mise en scène (Reveal/UnboxCinema) ; un moment sauté avant lui est joué juste avant (Burst avant
-- Roll, Roll avant Reveal) ; une erreur là-bas n'arrête jamais la cinématique.
local function cinemaOn(scene: Scene, moment: string, info: any?)
	local cinema = scene.cinema
	if cinema == nil then
		return
	end
	if moment == "Roll" then
		cinemaOn(scene, "Burst", UnboxConfig.New.BurstHold)
	elseif moment == "Reveal" then
		cinemaOn(scene, "Roll")
	end
	local before = cinema.rollT
	local ok, err = pcall(UnboxCinema.On, cinema, moment, info)
	if not ok then
		sayOnce(`cinema:{moment}`, `mise en scène L-768 ({moment}) : {err}`)
		return
	end
	if moment == "Roll" and before == nil and cinema.rollT ~= nil then
		pcall(cinemaTight, scene, cinema)
	end
end

-- L-789 (Features.RevealOnCrate ; Config/Unbox.Crate) : c'est la caisse qui grandit, pas l'objet -----------------------

-- Billboard du texte sur le colis : BB_RevealCrate de Clément (facultatif), sinon une copie de BB_Reveal, sinon celui du
-- code ; poids (Board de RevealGrow), classe de taille (cachée jusqu'à Top), « 1 IN X » (la cote finale du plan) ; les
-- lignes de l'objet (nom, rareté, mutation, revenu, NEW!) cachées : il n'est pas encore sorti. Accroché à la pièce de
-- BB_UnboxOdds, Crate.BoardLift studs au-dessus du haut du colis (la luck reste sur BB_UnboxOdds, dessous).
local function crateBoard(scene: Scene, anchor: BasePart): BillboardGui
	local C = (UnboxConfig :: any).Crate
	local current: Instance? = ReplicatedStorage
	for _, segment in UI.BillboardFolder do
		current = if current then current:FindFirstChild(segment) else nil
	end
	local own = if current then current:FindFirstChild(C.Board) else nil
	local template: BillboardGui? = if own and own:IsA("BillboardGui") then own else boardTemplate()
	local board: BillboardGui = if template then template:Clone() else v0Board()
	for _, name in { "ItemName", "Rarity", "Mutation", "Income", Reveal.Card.NewBadge } do
		local line = Find.path(board, name)
		if line and line:IsA("GuiObject") then
			line.Visible = false
		end
	end
	local payload = scene.payload
	setText(board, "Weight", if payload.Weight > 0 then Logic.formatWeight(payload.Weight) else nil, nil)
	setText(board, "Odds", if UnboxPlan then UnboxPlan.finalOddsText(payload.Plan, scaleOf(payload)) else nil, nil)
	scene.crateLift = UnboxConfig.New.OddsBelowTop + C.BoardLift
	board.Name = "RevealCrateBoard"
	board.StudsOffsetWorldSpace = Vector3.new(0, scene.crateLift, 0)
	board.Adornee = anchor
	board.Parent = fxFolder()
	table.insert(scene.created, board)
	return board
end

-- Début de la croissance du colis (Reveal/Unbox, Impact d'Unbox_Open) : texte posé sur le colis, montée du poids par
-- étapes sur `window` s (Grow de RevealGrow), mise en scène (assombrissement) sur la même fenêtre, blanchiment.
local function crateBegin(scene: Scene, window: number)
	local grow = scene.grow
	local unbox = scene.unbox
	if grow == nil or unbox == nil or scene.crateLive then
		return
	end
	scene.crateLive = true
	local box, _, _, _, anchor = Unbox.CrateView(unbox)
	if anchor then
		local ok, board = pcall(crateBoard, scene, anchor)
		if ok then
			scene.crateBoard = board
			syncOdds(scene) -- L-881 point 3
			pcall(RevealGrow.Board, grow, board)
		else
			sayOnce("crate:board", `montée sur le colis L-789 (billboard) : {board}`)
		end
	end
	pcall(RevealGrow.Grow, grow, window)
	cinemaOn(scene, "Grow", window)
	if box and not lowEnd() then
		local light = Instance.new("Highlight")
		light.Adornee = box -- jamais sans Adornee (un Highlight sans Adornee prendrait tout le dossier _RevealFX)
		light.Name = "RevealCrateWhite"
		light.FillColor = Color3.fromHex((UnboxConfig :: any).Crate.White.Color)
		light.FillTransparency = 1
		light.OutlineTransparency = 1
		light.DepthMode = Enum.HighlightDepthMode.Occluded
		light.Parent = fxFolder()
		scene.crateLight = light
		table.insert(scene.created, light)
	end
end

-- Fin de la montée (avant la tenue et l'éclatement) : classe de taille et poids final sur le colis, coup de Top.
local function crateTop(scene: Scene)
	if scene.grow then
		pcall(RevealGrow.Top, scene.grow)
	end
	cinemaOn(scene, "Top")
end

-- Chaque image pendant la croissance, après la pose du colis : ressort, écrasement et vibration (Pose de RevealGrow, comme
-- pour l'objet ; avec la mise en scène, le texte vibre avec le colis), blanchiment.
local function cratePose(scene: Scene, box: Model, scale: number, progress: number)
	local grow = scene.grow
	local camera = Workspace.CurrentCamera
	local shift = Vector3.zero
	if grow and camera then
		local distance = (camera.CFrame.Position - box:GetPivot().Position).Magnitude
		if not scene.opener then
			distance = Reveal.Camera.Distance * math.max(scale, Reveal.Camera.MinScale)
		end
		local screen = 2 * distance * math.tan(math.rad(camera.FieldOfView) / 2)
		local ok, _, offset = pcall(RevealGrow.Pose, grow, box, scale, camera.CFrame.RightVector, screen)
		if ok and typeof(offset) == "Vector3" then
			shift = offset
		end
	end
	local board = scene.crateBoard
	if board then
		board.StudsOffsetWorldSpace = Vector3.new(0, scene.crateLift, 0) + (if scene.cinema then shift else Vector3.zero)
	end
	local light = scene.crateLight
	if light then
		if light.Adornee ~= box then
			light.Adornee = box -- un BOX_ de rareté plus haute a pris sa place (swapBox)
		end
		local since = if scene.crateStepT then scene.t - scene.crateStepT else nil
		light.FillTransparency = 1 - UnboxPlan.crateWhite(progress, since)
	end
end

-- Le colis éclate (ou la scène passe à la révélation) : texte et blanchiment retirés.
local function dropCrate(scene: Scene)
	scene.crateLive = false
	local board = scene.crateBoard
	if board then
		scene.crateBoard = nil
		board:Destroy()
		syncOdds(scene) -- L-881 point 3
	end
	local light = scene.crateLight
	if light then
		scene.crateLight = nil
		light:Destroy()
	end
end

local function soundAt(scene: Scene): Instance?
	if scene.opener then
		return nil -- SoundService : entendu sans distance
	end
	local item = scene.item
	return if item then item.PrimaryPart else nil
end

local function onReveal(scene: Scene)
	dropCrate(scene) -- L-789 : rien du colis ne reste à la révélation (éclatement sauté : plafond MaxSeconds)
	local store = scene.store
	if store then
		local box = taggedIn(SHELF_BOX_TAG, store, scene.slot, scene.payload.SlotName)
		if box then
			hideLocal(scene, box)
		end
	end
	scene.revealT = scene.t
	local item = scene.item
	if item then
		item.Parent = fxFolder()
	end
	burst(scene, itemCenter(scene))
	showBoard(scene)
	startFocus(scene) -- L-568 : HUD caché au moment fort (à partir de Rare, hors poursuite)
	playSound(Reveal.Sounds.Reveal, soundAt(scene))
	playSound(Reveal.Sounds.Confetti, soundAt(scene))
	playSound(raritySound(scene.payload.Rarity), soundAt(scene)) -- vague 72 (a246, L-229 B)
	if scene.unbox then
		Unbox.OnReveal(scene.unbox) -- vague 73 : son zoom et son fondu des bords remplacent le flash d'UI_Escape
		scene.revealT = scene.t - Reveal.Fallback.PopTime -- pas de sortie de 0,2 à 1 : la silhouette était déjà à cette taille
	elseif scene.opener and rarityOrder(scene.payload.Rarity) >= rarityOrder(Reveal.FlashMinRarity) then
		local feel = sibling("UiFeelController")
		if feel and type(feel.RevealFlash) == "function" then
			pcall(feel.RevealFlash)
		end
	end
end

local function onExplode(scene: Scene)
	local store = scene.store
	if scene.pending and store then
		scene.pending = false
	end
	if store then
		local radius = Reveal.Ceiling.Radius * math.max(scene.payload.Scale, 1)
		if Ceiling.Explode(store, anchorFrame(scene).Position, radius, lowEnd(scene)) then
			playSound(Reveal.Sounds.Explode, soundAt(scene))
			local at = soundAt(scene) -- vague 72 (a246) : Ceiling_Crash, puis Ceiling_Debris
			task.delay(Reveal.Sounds.DebrisDelay, playSound, Reveal.Sounds.Debris, at)
		end
	end
end

local function onLand(scene: Scene)
	playSound(sizeSound(Reveal.Sounds.Land, scene.payload.SizeClass), soundAt(scene)) -- vague 72 (a246, L-229 B)
	scene.stage = "Hold"
	scene.holdT = 0
	scene.shownScale = scene.payload.Scale
	if scene.grow then
		pcall(RevealGrow.Land, scene.grow) -- L-706 : l'ambiance s'arrête
	end
	if scene.opener then
		if not scene.doneSent and net then
			scene.doneSent = true
			doneSent += 1
			net.Client.RevealDone:Fire(scene.id)
		end
		scene.returnFocus = itemCenter(scene)
		cinemaOn(scene, "Land") -- L-768 : les barres sortent pendant le retour au jeu
		releaseOpener(scene, true) -- f70c4 : retour au jeu en douceur (Config/Reveal.Return)
	end
end

fire = function(scene: Scene, marker: string)
	if scene.fired[marker] then
		return
	end
	-- Ordre du contrat : rien ne grandit avant le Reveal, Explode au plus tard à Top, Land en dernier.
	if marker == "Grow" or marker == "Top" or marker == "Explode" or marker == "Land" then
		fire(scene, "Open")
		fire(scene, "Reveal")
	end
	if marker == "Top" or marker == "Explode" or marker == "Land" then
		fire(scene, "Grow")
	end
	if (marker == "Top" or marker == "Land") and Logic.breaksCeiling(scene.payload.SizeClass) then
		fire(scene, "Explode")
	end
	if marker == "Land" then
		fire(scene, "Top")
	end
	if scene.fired[marker] then
		return
	end
	scene.fired[marker] = true
	if marker == "Open" then
		playSound(Reveal.Sounds.Open, soundAt(scene))
		local hold = impactSilence()
		if hold and not scene.preCut then
			musicSilence(scene, hold) -- Cantin 08/12 (passe son) : éclatement pas prévu d'avance : la coupure part avec lui
		end
	elseif marker == "Reveal" then
		cinemaOn(scene, "Reveal") -- L-768 : avant les effets du Reveal (flash, secousse, pop de la taille à l'écran)
		onReveal(scene)
		musicDuck(scene, false) -- Cantin 08/12 (passe son) : l'objet est révélé, la musique revient
	elseif marker == "Grow" then
		local track = scene.track
		scene.growAt = if scene.mode == "Anim" and track then track.TimePosition else scene.stageT
		if scene.mode == "Anim" and track then
			local ok, at = pcall(function()
				return track:GetTimeOfKeyframe("Top")
			end)
			scene.topAt = if ok and type(at) == "number" and at > (scene.growAt :: number) then at else nil
		end
		if scene.grow or scene.cinema then
			-- L-706 : étapes du poids réparties de Grow à Top (Top de la piste : son image clé « Top », sinon sa fin ; repli :
			-- GrowTime de la classe).
			-- L-768 : la mise en scène (élévation, assombrissement) suit la même fenêtre.
			local window = scene.timeline.Grow.Top - scene.timeline.Grow.Grow
			if scene.mode == "Anim" and track and track.Length > 0 then
				local topAt = scene.topAt or track.Length
				local span = (topAt - (scene.growAt :: number)) / math.max(track.Speed, 1e-3)
				window = if span > 0 then span else window
			end
			if scene.grow then
				pcall(RevealGrow.Grow, scene.grow, window)
			end
			cinemaOn(scene, "Grow", window)
		end
	elseif marker == "Top" then
		if scene.grow then
			pcall(RevealGrow.Top, scene.grow) -- L-706 : classe de taille, poids final
		end
		cinemaOn(scene, "Top") -- L-768
	elseif marker == "Explode" then
		if Logic.breaksCeiling(scene.payload.SizeClass) then
			onExplode(scene)
			if scene.payload.SizeClass == "Colossal" then
				cinemaOn(scene, "Explode") -- L-768 : la vue de loin de cameraTarget reprend (secousses et flashs gardés)
			end
		end
	elseif marker == "Land" then
		onLand(scene)
	end
end

-- Étapes ------------------------------------------------------------------------------------------------------------

local function stopTrack(scene: Scene)
	for _, connection in scene.trackConnections do
		connection:Disconnect()
	end
	table.clear(scene.trackConnections)
	local track = scene.track
	if track then
		pcall(function()
			track:Stop(0)
		end)
	end
	scene.track = nil
end

local function startStage(scene: Scene, stage: string)
	stopTrack(scene)
	scene.stage = stage
	scene.stageT = 0
	if stage == "Grow" then
		playSound(sizeSound(Reveal.Sounds.Grow, scene.payload.SizeClass), soundAt(scene)) -- vague 72 (a246, L-229 B)
	end
	scene.mode = "Fallback"
	scene.trackStopped = false
	local animator = scene.animator
	if animator == nil then
		return
	end
	local name = if stage == "Open"
		then `{Reveal.OpenPrefix}{scene.payload.Rarity}`
		else `{Reveal.GrowPrefix}{scene.payload.SizeClass}`
	local animation, why = AnimPlayer.findAnimation(scene.animFolder, name)
	if animation == nil then
		sayOnce(`anim:{name}`, `CAM_Reveal : « {name} » non jouée ({why}) : repli codé`)
		return
	end
	local found: Animation = animation
	local ok, result = pcall(function(): AnimationTrack
		return (animator :: Animator):LoadAnimation(found)
	end)
	if not ok then
		sayOnce(`load:{name}`, `CAM_Reveal : « {name} » non chargée ({result}) : repli codé`)
		return
	end
	local track = result :: AnimationTrack
	for _, marker in Logic.markers(if stage == "Open" then "Open" else "Grow", scene.payload.SizeClass) do
		table.insert(scene.trackConnections, track:GetMarkerReachedSignal(marker):Connect(function()
			if scenes[scene.id] == scene and scene.track == track then
				fire(scene, marker)
			end
		end))
	end
	table.insert(scene.trackConnections, track.Stopped:Connect(function()
		if scene.track == track then
			scene.trackStopped = true
		end
	end))
	scene.track = track
	scene.mode = "Anim"
	scene.blend = 0
	scene.blendFrom = if Workspace.CurrentCamera then Workspace.CurrentCamera.CFrame else nil
	pcall(function()
		track:Play(0)
	end)
end

local function endStage(scene: Scene)
	local stage = scene.stage
	for _, marker in Logic.markers(if stage == "Open" then "Open" else "Grow", scene.payload.SizeClass) do
		fire(scene, marker)
	end
	if scene.stage == "Open" then
		startStage(scene, "Grow")
	end
end

local function toFallback(scene: Scene)
	stopTrack(scene)
	scene.mode = "Fallback"
	scene.stageT = 0
end

-- L-894 : fin de la partition (ou plafond) : RevealDone, retour au jeu en douceur ; l'objet de Reveal/Chest reste posé
-- jusqu'à RevealEnded. Ni marqueur Open, Reveal, Grow ni BB_Reveal : la scène les a joués à sa façon.
local function chestLand(scene: Scene)
	if scene.stage == "Hold" then
		return
	end
	scene.stage = "Hold"
	scene.holdT = 0
	scene.fired.Land = true
	if scene.opener then
		if not scene.doneSent and net then
			scene.doneSent = true
			doneSent += 1
			net.Client.RevealDone:Fire(scene.id)
		end
		local okFocus, chestState = pcall(Chest.GetState, scene.chest)
		scene.returnFocus = if okFocus and type(chestState) == "table" and typeof(chestState.Focus) == "Vector3" then chestState.Focus else nil
		releaseOpener(scene, true)
	end
end

local function stepStage(scene: Scene, dt: number)
	scene.stageT += dt
	if scene.v22 then
		return -- L-912 : le film v22b avance dans son propre fil (sa fin : step)
	end
	if scene.v29pick then
		return -- L-953 suite QTE : le crochetage V29 avance dans son propre fil (sa fin : handOverPick, RevealEnded, plafond)
	end
	if scene.chest and Chest then
		if scene.stage == "Chest" then
			local okStep, event = pcall(Chest.Step, scene.chest, dt)
			if not okStep or event == "Done" then
				chestLand(scene)
			end
		end
		return
	end
	if scene.unbox then
		-- Vague 73 : la nouvelle ouverture avance à chaque image (ses effets finissent pendant Grow et Hold) ; ses
		-- évènements ne comptent que pendant son étape.
		local event = Unbox.Step(scene.unbox, dt)
		-- Cantin 08/12 (passe son) : éclatement prévu (fin de la charge) dans ImpactSilence s au plus : la musique est coupée
		-- jusqu'à lui (une fois par scène, chez l'ouvreur).
		local hold = if scene.opener and not scene.preCut and type(Unbox.BurstIn) == "function" then impactSilence() else nil
		local left = if hold then Unbox.BurstIn(scene.unbox) else nil
		if hold and left and left <= hold then
			musicSilence(scene, left)
		end
		if event and scene.pending and scene.store then
			-- Le plafond attend son Explode plus longtemps qu'avant (Ceiling.PendingWait) : l'attente repart à chaque étape.
			Ceiling.SetPending(scene.store, true)
		end
		if scene.stage == "Unbox" then
			if event == "Burst" then
				dropCrate(scene) -- L-789 : le texte et le blanchiment partent avec le colis
				fire(scene, "Open")
				cinemaOn(scene, "Burst", UnboxConfig.New.BurstHold) -- L-768 : barres, halo, rapprochement avant le défilement
			elseif event == "Reveal" then
				fire(scene, "Reveal")
			elseif event == "Done" then
				startStage(scene, "Grow")
			end
			return
		end
	end
	local stage = scene.stage
	if stage == "Hold" then
		return
	end
	if scene.mode == "Anim" then
		local track = scene.track
		if track == nil then
			toFallback(scene)
			return
		end
		if track.Length <= 0 then
			if scene.stageT >= Reveal.AnimLoadWait then
				sayOnce(`empty:{stage}`, "CAM_Reveal : animation vide (pas publiée au nom du groupe ?) : repli codé")
				toFallback(scene)
			end
			return
		end
		if scene.trackStopped or (not track.IsPlaying and scene.stageT > 0.1) then
			endStage(scene)
		end
		return
	end
	local list = Logic.markers(if stage == "Open" then "Open" else "Grow", scene.payload.SizeClass)
	local times = if stage == "Open" then scene.timeline.Open else scene.timeline.Grow
	for _, marker in list do
		local at = times[marker]
		if at and scene.stageT >= at then
			fire(scene, marker)
		end
	end
	if scene.stage == stage then
		local stageEnd = if stage == "Open" then scene.timeline.OpenEnd else scene.timeline.GrowEnd
		if scene.stageT >= stageEnd then
			endStage(scene)
		end
	end
end

-- Taille montrée de l'objet, puis sa pose.
local function updateItem(scene: Scene, dt: number)
	local payload = scene.payload
	if not scene.fired.Reveal then
		scene.shownScale = scene.startScale
		return
	end
	local f = 0
	if scene.fired.Top or scene.stage == "Hold" then
		f = 1
	elseif scene.fired.Grow then
		local growAt = scene.growAt or 0
		local track = scene.track
		if scene.mode == "Anim" and track then
			local topAt = scene.topAt or track.Length
			f = if topAt > growAt then (track.TimePosition - growAt) / (topAt - growAt) else 1
		else
			local growTime = scene.timeline.Grow.Top - scene.timeline.Grow.Grow
			f = if growTime > 0 then (scene.stageT - growAt) / growTime else 1
		end
	end
	local pop = 1
	local revealT = scene.revealT
	if revealT then
		local p = (scene.t - revealT) / Reveal.Fallback.PopTime
		pop = Reveal.PopFrom + (1 - Reveal.PopFrom) * Logic.backOut(p)
	end
	scene.shownScale = Logic.growScale(scene.startScale, payload.Scale, f) * pop
	if scene.fired.Grow then
		-- a220 (L-210 point 3) : ce que l'objet touche en grandissant casse (Reveal/Shelf, Config/Reveal.Shelf).
		local _, first = Shelf.Grow(scene.id, scene.shownScale)
		if first then
			playSound(Reveal.Shelf.Sound, soundAt(scene))
		end
	end
	local item = scene.item
	if item == nil then
		return
	end
	-- L-843 : l'objet ne tourne pas sur lui-même pendant la mise en scène v2 (la caméra seule bouge).
	local still = scene.cinema ~= nil and UnboxCinema.IsV2(scene.cinema)
	if (scene.mode ~= "Anim" or scene.rig == nil) and not still then
		scene.spin += Reveal.Fallback.Spin * dt
	end
	local grow = scene.grow
	if grow then
		RevealGrow.Restore(grow) -- L-706 : la forme d'origine avant ScaleTo / PivotTo (sinon la déformation se cumule)
	end
	local target = math.max(scene.shownScale, 0.01)
	if math.abs(target - scene.appliedScale) > 1e-3 then
		scene.appliedScale = target
		pcall(function()
			item:ScaleTo(scene.itemBaseScale * target)
		end)
	end
	pcall(function()
		item:PivotTo(anchorFrame(scene) * CFrame.Angles(0, scene.spin, 0))
	end)
	-- L-706 : ressort, écrasement et vibration de l'objet pendant les étapes du poids ; BB_Reveal suit le haut de l'objet
	-- (hauteur relative `stretch`) sans vibrer (décalage `shake` retiré).
	local stretch, shake = 1, Vector3.zero
	local camera = Workspace.CurrentCamera
	if grow and camera then
		local distance = (camera.CFrame.Position - itemCenter(scene)).Magnitude
		if not scene.opener then
			distance = Reveal.Camera.Distance * math.max(scene.shownScale, Reveal.Camera.MinScale)
		end
		local screen = 2 * distance * math.tan(math.rad(camera.FieldOfView) / 2)
		local ok, ry, offset = pcall(RevealGrow.Pose, grow, item, scene.shownScale, camera.CFrame.RightVector, screen)
		if ok and type(ry) == "number" and typeof(offset) == "Vector3" then
			stretch, shake = ry, offset
		end
	end
	local board = scene.board
	local primary = item.PrimaryPart
	if board and primary then
		local top = anchorFrame(scene).Position.Y + scene.itemHeight * scene.shownScale * stretch
		-- L-768 (essai 4) : avec la mise en scène, le texte vibre avec l'objet aux paliers (décalage gardé).
		local kept = if scene.cinema then Vector3.zero else shake
		board.StudsOffsetWorldSpace = Vector3.new(0, top - primary.Position.Y + (scene.cardLift or Reveal.BoardOffset), 0) - kept
	end
end

-- L-706 : où sont l'objet et la caméra pour Reveal/RevealGrow (effets au pied de l'objet, tournés vers la caméra, à
-- l'échelle de la distance ; un spectateur : la distance de la caméra de l'ouvreur pour la taille montrée).
local function growView(scene: Scene): any
	local unbox = scene.unbox
	if scene.crateOn and unbox and not scene.fired.Reveal then
		-- L-789 : jusqu'à l'éclatement, les effets (éclairs, colonnes, halo) suivent le colis à sa taille.
		local ok, box, foot, height, width = pcall(Unbox.CrateView, unbox)
		if ok and box and typeof(foot) == "Vector3" then
			local center = foot + UP * (height * 0.5)
			local camera = Workspace.CurrentCamera
			local position = if camera then camera.CFrame.Position else nil
			local distance = Reveal.Camera.Distance * math.max(height / math.max(scene.itemHeight, 0.1), Reveal.Camera.MinScale)
			if scene.opener and position then
				distance = (position - center).Magnitude
			end
			return { Foot = foot, Center = center, Width = math.max(width, 0.1), CameraPosition = position, Distance = distance }
		end
	end
	local scale = math.max(if scene.fired.Reveal then scene.shownScale else scene.startScale, 0.01)
	local foot = anchorFrame(scene).Position
	local center = foot + UP * (scene.itemHeight * scale * 0.5)
	local camera = Workspace.CurrentCamera
	local position = if camera then camera.CFrame.Position else nil
	local distance = Reveal.Camera.Distance * math.max(scale, Reveal.Camera.MinScale)
	if scene.opener and position then
		distance = (position - center).Magnitude
	end
	return {
		Foot = foot,
		Center = center,
		Width = scene.itemWidth * scale,
		CameraPosition = position,
		Distance = distance,
	}
end

-- Plafond client d'une scène (Config/Reveal.MaxSeconds).
local function maxSeconds(class: SizeClass): number
	if class == "Colossal" then
		return Reveal.MaxSeconds.Colossal
	elseif class == "Large" then
		return Reveal.MaxSeconds.Large
	end
	return Reveal.MaxSeconds.Small
end

-- Fin ---------------------------------------------------------------------------------------------------------------

-- L-953 : film V29 de la scène (scene.v22.v29) arrêté : il rend tout de suite caméra, champ de vision, écran et scène.
-- Sa lecture est alors finie (state.fini) : l'arrêt de la v22b qui suit dans finish n'a plus rien à faire.
local function stopV29(scene: Scene)
	if scene.v22 and scene.v22.v29 == true and CinemaV29Scene then
		pcall(CinemaV29Scene.Stop, scene.v22)
	end
	if scene.v29pick and CinemaV29Scene then
		pcall(CinemaV29Scene.PickStop, scene.v29pick) -- L-953 suite QTE : crochetage V29 fermé (caméra, écran, colis)
	end
end

local function finish(scene: Scene, reason: string)
	if scenes[scene.id] ~= scene then
		return
	end
	scenes[scene.id] = nil
	local index = table.find(order, scene.id)
	if index then
		table.remove(order, index)
	end
	finished += 1
	if scene.pick then
		finished -= 1 -- L-604 : une scène de crochetage n'est pas une cinématique
		picksFinished += 1
	end
	musicDuck(scene, false) -- Cantin 08/12 (passe son)
	openingHeist(scene, false) -- L-953
	stopCinema(scene) -- L-768 : barres, flash, halo et assombrissement retirés, quelle que soit la fin
	stopTrack(scene)
	if scene.unbox then
		Unbox.Destroy(scene.unbox)
	end
	if scene.chest and Chest then
		pcall(Chest.Destroy, scene.chest) -- L-894
	end
	stopV29(scene) -- L-953
	if scene.v22 and CinemaV22Scene then
		pcall(CinemaV22Scene.Stop, scene.v22) -- L-912 : le film se retire à l'image suivante
	end
	if scene.grow then
		pcall(RevealGrow.Destroy, scene.grow) -- L-706
		scene.grow = nil
	end
	Shelf.Forget(scene.id)
	for _, connection in scene.connections do
		connection:Disconnect()
	end
	table.clear(scene.connections)
	if scene.opener then
		releaseOpener(scene)
	end
	local store = scene.store
	if scene.pending and store then
		scene.pending = false
		Ceiling.SetPending(store, false)
	end
	local item = scene.item
	if item then
		item:Destroy()
	end
	for _, inst in scene.created do
		inst:Destroy()
	end
	table.clear(scene.created)
	showHidden(scene, scene.hidden)
	table.clear(scene.hidden)
	if IS_STUDIO then
		print(`[Reveal] fin de {scene.id} ({reason})`)
	end
end

-- L-912 : fin du film v22b (ou plafond du client) : RevealDone, caméra et HUD rendus, scène finie (rien ne reste posé).
local function v22Land(scene: Scene)
	if not scene.doneSent and net then
		scene.doneSent = true
		doneSent += 1
		net.Client.RevealDone:Fire(scene.id)
	end
	local camera = Workspace.CurrentCamera
	local from = scene.blendFrom
	local easing = scene.v22 ~= nil and scene.v22.easeOut == true
	if scene.hostFix and scene.cameraTaken and camera and from and not easing then
		-- Lot A, F-011 : seul écrivain de la place de la caméra en fin de film (le film ne rend que le champ de vision) ;
		-- type et sujet dans la même image (finish → giveCamera). Coupe sèche d'aujourd'hui (retour doux : choix de Clément).
		-- Cantin 18/12 (Features.FilmEaseWalls, film V29 fini normalement : easing) : le retour en fondu de
		-- ShelfOpen/FilmEaseWalls tient l'image et rend à la caméra du jeu celle d'avant le film, ici rien n'est écrit.
		pcall(function()
			camera.CFrame = from
		end)
	end
	finish(scene, "film v22b fini")
end

-- L-768 : avant Land, l'interrupteur est relu toutes les Cinema.HotCheck s (coupé à chaud : tout est retiré, la caméra
-- d'avant reprend) ; l'ouvreur téléporté loin du colis (TeleportCut + 2 × la largeur finale de l'objet) : la cinématique
-- finit, caméra rendue ; le défilement (ou les silhouettes) commence : moment Roll. Puis les écrans avancent.
local BEFORE_ROLL = { Intro = true, Action = true, Gap = true, Charge = true, Swell = true, Burst = true }
local function cinemaStep(scene: Scene, dt: number)
	local cinema = scene.cinema
	if cinema == nil then
		return
	end
	local C = UnboxConfig.Cinema
	if scene.stage ~= "Hold" then
		scene.cinemaCheck -= dt
		if scene.cinemaCheck <= 0 then
			scene.cinemaCheck = C.HotCheck
			if not UnboxCinema.Enabled() then
				stopCinema(scene)
				return
			end
		end
		local root = rootOf(localPlayer)
		local limit = C.TeleportCut + 2 * scene.itemWidth * math.max(scene.payload.Scale, 1)
		if root and (root.Position - scene.base.Position).Magnitude > limit then
			finish(scene, "ouvreur téléporté")
			return
		end
		local unbox = scene.unbox
		local phase = if unbox then unbox.phase else nil
		if type(phase) == "string" and not BEFORE_ROLL[phase] then
			cinemaOn(scene, "Roll")
		end
	end
	pcall(UnboxCinema.Step, cinema, dt)
end

local function step(dt: number)
	lastDt = dt -- lot A, F-018 : images/s de la trace DEV
	for _, id in table.clone(order) do
		local scene = scenes[id]
		if scene == nil then
			continue
		end
		scene.t += dt
		if scene.pick and scene.t >= scene.maxT then
			-- L-604 : scène de crochetage restée sans suite du serveur (ni RevealStarted, ni RevealEnded) : elle s'arrête là,
			-- sans révélation (elle n'a aucun objet).
			finish(scene, "crochetage sans suite")
			continue
		end
		if scene.v29pick and scene.v29pick.fini then
			finish(scene, "crochetage V29 arrêté") -- L-953 suite QTE : caméra changée ou erreur du rendu
			continue
		end
		if scene.v22 and (scene.v22.fini or scene.t >= scene.maxT) then
			v22Land(scene) -- L-912 : film v22b fini, ou plafond du client
			continue
		end
		if scene.stage ~= "Hold" and scene.t >= scene.maxT then
			sayOnce("max", "cinématique arrêtée par MaxSeconds (Land jamais atteint)")
			if scene.chest then
				chestLand(scene) -- L-894
			else
				fire(scene, "Land")
			end
		end
		stepStage(scene, dt)
		if scene.cinema then
			cinemaStep(scene, dt) -- L-768
			if scenes[id] ~= scene then
				continue -- finie (ouvreur téléporté)
			end
		end
		updateItem(scene, dt)
		updateCamera(scene, dt)
		if scene.grow then
			pcall(RevealGrow.Step, scene.grow, dt, growView(scene)) -- L-706
		end
		if scene.card and Card and Card.Step(scene.card, dt) then
			scene.card = nil -- L-568 : toutes les lignes de BB_Reveal sont montrées
		end
		stepFocus(scene, dt)
		if scene.stage == "Hold" then
			scene.holdT += dt
			if scene.holdT >= Reveal.HoldMax then
				finish(scene, "HoldMax")
			end
		end
	end
	Ceiling.Step(dt)
	Shelf.Step(dt)
end

-- Début ---------------------------------------------------------------------------------------------------------

-- L-604 (Features.LockpickOnOpen) : RevealStarted arrive pour une ouverture dont la scène de crochetage joue encore
-- (même RevealId) : elle finit là, sans rendre au jeu ni la caméra ni le HUD de l'ouvreur (la cinématique les reprend
-- dans la même image : aucun retour au jeu entre les deux), et rend ce que la cinématique reprend (Handed). nil : pas
-- de scène de crochetage sous ce RevealId.
local function handOverPick(id: string): Handed?
	local scene = scenes[id]
	if scene == nil or not scene.pick then
		return nil
	end
	local handed: Handed = {
		place = nil,
		luck = nil,
		camera = scene.cameraTaken,
		cameraType = scene.cameraType,
		cameraSubject = scene.cameraSubject,
		playerLook = scene.playerLook,
		lucks = scene.pickLucks, -- L-912
		pickScale = nil,
		pickBase = nil,
		pickCrate = nil,
	}
	-- L-953 suite QTE : le crochetage V29 se ferme ici (Raccord.md : pick.close() à la transition, dans la même image que la
	-- première du film) ; le film reprend sa taille, son pied et son colis.
	local v29pick = scene.v29pick
	if v29pick and CinemaV29Scene then
		local okStop, ratio = pcall(CinemaV29Scene.PickStop, v29pick)
		handed.pickScale = if okStop and type(ratio) == "number" then ratio else 1
		handed.pickBase = v29pick.base
		handed.pickCrate = v29pick.crate
	end
	if scene.unbox then
		local ok, state = pcall(Unbox.GetState, scene.unbox)
		if ok and type(state) == "table" then
			handed.place = if type(state.Place) == "string" then state.Place else nil
			handed.luck = if state.LuckShown == true and type(state.Odds) == "number" then state.Odds else nil
		end
	end
	if scene.opener then
		scene.cameraTaken = false
		scene.masked = false
	end
	finish(scene, "tirage fait")
	return handed
end

-- Vague 73 (a251, L-236) : si le serveur a envoyé un plan, la scène passe par la nouvelle ouverture. Le pied de l'objet
-- (scene.base) devient le point au sol de l'allée où le colis est posé : l'objet, le rig, le meuble qui casse et la
-- caméra de la croissance partent de là.
local function beginUnbox(scene: Scene, slotFrame: CFrame, aisleDir: Vector3)
	local payload = scene.payload
	if payload.Plan == nil or Unbox == nil or UnboxConfig.New.Enabled ~= true then
		return
	end
	local plan = UnboxPlan.parse(payload.Plan)
	if plan == nil then
		sayOnce("badplan", `plan « {payload.Plan} » illisible : cinématique d'avant`)
		return
	end
	local store = scene.store
	local shelfBox = if store then taggedIn(SHELF_BOX_TAG, store, scene.slot, payload.SlotName) else nil
	local ok, state = pcall(Unbox.Begin, {
		Id = scene.id,
		Opener = scene.opener,
		Player = payload.Opener,
		Store = store,
		SlotFrame = slotFrame,
		AisleHint = aisleDir,
		ShelfBox = shelfBox,
		Rarity = payload.Rarity,
		SizeClass = payload.SizeClass,
		ItemId = payload.ItemId,
		ItemScale = scene.startScale,
		ItemFinalScale = payload.Scale, -- a536 (L-504) : la place de fin du perso suit la taille finale de l'objet
		Plan = plan,
		Scale = scaleOf(payload), -- L-538 (variante B) : échelle d'affichage de la zone ; nil : les vraies valeurs
		-- L-604 (LockpickOnOpen) : Pick = scène de crochetage (gestes en boucle, compteur à la luck annoncée, ni éclatement
		-- ni objet) ; Resume = cinématique qui la suit (le colis est déjà au sol, le perso à sa place, le compteur continue
		-- jusqu'à la luck finale du plan et n'en bouge plus).
		Pick = if payload.Pick then { Luck = payload.PickLuck or 1 } else nil,
		Resume = if scene.handed then { Place = scene.handed.place, Luck = scene.handed.luck } else nil,
		Direct = scene.direct, -- L-941 : ouverture du tuto, tout de suite au défilement d'objets
		LowEnd = lowEnd(scene),
		Folder = fxFolder(),
		Hide = function(part: BasePart)
			hideLocal(scene, part)
		end,
		ItemTop = function(): number
			local anchor = scene.anchorPart
			local y = if anchor and anchor.Parent ~= nil then anchor.Position.Y else scene.base.Position.Y
			return y + scene.itemHeight * math.max(scene.shownScale, 0)
		end,
		-- L-706 : moments de la révélation « façon œuf » (nil : interrupteur coupé ou scène de crochetage).
		-- L-768 : et de la mise en scène (montée de rareté : flash, secousse, barres).
		Vfx = if scene.grow or scene.cinema
			then function(moment: string, rarity: string)
				if scene.grow then
					RevealGrow.On(scene.grow, moment, rarity)
				end
				if moment == "Tier" then
					cinemaOn(scene, "Tier", rarity)
				end
			end
			else nil,
		-- L-789 (Features.RevealOnCrate, avec la révélation de L-706) : la montée du poids se joue sur le colis pendant sa
		-- croissance (pris seulement avec la séquence de L-725) ; nil : la croissance de L-725 telle quelle.
		Crate = if scene.crateOn
			then {
				Weight = payload.Weight,
				Word = sizeWord(payload.Weight) ~= nil,
				Begin = function(window: number)
					crateBegin(scene, window)
				end,
				Top = function()
					crateTop(scene)
				end,
				Restore = function()
					if scene.grow then
						pcall(RevealGrow.Restore, scene.grow)
					end
				end,
				Pose = function(box: Model, scale: number, progress: number)
					cratePose(scene, box, scale, progress)
				end,
			}
			else nil,
	})
	if not ok then
		warn(`[Reveal] nouvelle ouverture impossible ({state}) : cinématique d'avant`)
		return
	end
	if shelfBox then
		hideLocal(scene, shelfBox) -- le vrai colis reste sur son rayon, caché : c'est sa copie locale qui saute dans l'allée
	end
	scene.unbox = state
	-- L-789 : sans la séquence (Unbox_Open absente…), Reveal/Unbox n'a pas pris la montée sur le colis : la révélation d'avant.
	scene.crateOn = scene.crateOn and state.crate ~= nil
	-- a517 : « ZONE N » sur le billboard de l'ouverture (BB_UnboxOdds) : celle du colis offert (RevealStarted), sinon celle
	-- du colis du rayon (attribut BoxZone, posé par le serveur) ; sans zone, ZoneTag reste caché.
	if BoxZoneTag then
		local zone = payload.BoxZone or (if shelfBox then shelfBox:GetAttribute(BoxZoneTag.Attribute) else nil)
		pcall(BoxZoneTag.Apply, state.board, zone)
	end
	scene.base = state.base
	scene.aisle = state.base.LookVector
	scene.maxT = UnboxPlan.clientMaxSeconds(payload.Rarity, payload.SizeClass, #plan.Steps) -- vague 74 : selon le plan tiré
end

-- L-894 (Features.UnboxChestV5, lu ici à chaque ouverture) : l'ouverture v5 (Reveal/Chest) à la place de Reveal/Unbox,
-- avec un plan lisible, hors crochetage (ni la scène de crochetage, ni la cinématique qui la suit). Impossible : nil,
-- l'ouverture d'aujourd'hui.
local function beginChest(scene: Scene, slotFrame: CFrame, aisleDir: Vector3)
	local payload = scene.payload
	if Chest == nil or Unbox == nil or UnboxPlan == nil or payload.Plan == nil or scene.pick or scene.handed ~= nil or scene.direct then
		return
	end
	local okOn, on = pcall(Chest.Enabled)
	if not okOn or on ~= true then
		return
	end
	local plan = UnboxPlan.parse(payload.Plan)
	if plan == nil then
		return
	end
	local store = scene.store
	local shelfBox = if store then taggedIn(SHELF_BOX_TAG, store, scene.slot, payload.SlotName) else nil
	local folder = fxFolder()
	local okPlace, point, aisle = pcall(Unbox.Place, {
		SlotFrame = slotFrame,
		AisleHint = aisleDir,
		Store = store,
		ShelfBox = shelfBox,
		Folder = folder,
	})
	if not okPlace or typeof(point) ~= "Vector3" or typeof(aisle) ~= "Vector3" then
		return
	end
	local word = sizeWord(payload.Weight)
	local ok, state, why = pcall(Chest.Begin, {
		Id = scene.id,
		Opener = scene.opener,
		Player = payload.Opener,
		Store = store,
		ShelfBox = shelfBox,
		Base = CFrame.lookAt(point, point + aisle),
		Rarity = payload.Rarity,
		ItemId = payload.ItemId,
		Weight = payload.Weight,
		FinalScale = payload.Scale,
		Plan = plan,
		Scale = scaleOf(payload),
		Word = word,
		IncomeText = incomeText(payload),
		FormatWeight = Logic.formatWeight,
		LowEnd = lowEnd(scene),
		Reduced = reducedMotion(),
		Folder = folder,
		Hide = function(part: BasePart)
			hideLocal(scene, part)
		end,
	})
	if not ok or state == nil then
		sayOnce(`chest:{tostring(why or state)}`, `ouverture v5 impossible ({tostring(why or state)}) : l'ouverture d'aujourd'hui`)
		return
	end
	scene.chest = state
	scene.base = state.base
	scene.aisle = aisle
	local finishAt: number = (state :: any).plan.finish
	scene.maxT = finishAt + UnboxConfig.New.ClientMargin
end

-- L-912 (Features.UnboxCinemaV22, lu ici à chaque ouverture) : chez l'ouvreur d'un colis de rayon, la cinématique v22b de
-- Clément (ShelfOpen/CinemaV22, copie conforme de sa démo) à la place de tout le reste, après la scène de crochetage s'il y en
-- a eu une (ses réussites sont rejouées sous la LUCK). Le colis est posé au sol de l'allée (Unbox.Place, comme Reveal/Chest),
-- le perso et le colis du rayon sont cachés en local, la caméra et le HUD pris jusqu'à la fin du film. Impossible (résultat
-- hors des trois films, assets absents…) : nil, l'ouverture d'aujourd'hui.
-- Cantin 16/12 (Features.UnboxCinemaEverywhere, Reveal/Everywhere) : une ouverture sans magasin (caisse exclusive, colis
-- offert) prend aussi le film, posé au point d'Unbox.Place devant l'ouvreur, du côté où la caméra du film voit la caisse
-- (Everywhere.Spot) ; aucun côté dégagé, ou film impossible (objet exclusif de la caisse…) : l'ouverture d'aujourd'hui.
local function beginV22(scene: Scene, slotFrame: CFrame, aisleDir: Vector3)
	local payload = scene.payload
	local store = scene.store
	local loose = store == nil and Everywhere ~= nil and Everywhere.Loose(payload.ShopId) and Everywhere.Enabled()
	-- L-953 suite : une ouverture du tuto jouée par le film V29 passe ici même avec le défilement direct (scene.direct).
	if CinemaV22Scene == nil or Unbox == nil or UnboxPlan == nil or not scene.opener or scene.pick or payload.Plan == nil or (store == nil and not loose) or (scene.direct and not scene.tutorial) then
		return
	end
	local okOn, on = pcall(CinemaV22Scene.Enabled)
	if not okOn or on ~= true then
		return
	end
	local plan = UnboxPlan.parse(payload.Plan)
	if plan == nil then
		return
	end
	local shelfBox = if store then taggedIn(SHELF_BOX_TAG, store, scene.slot, payload.SlotName) else nil
	local okPlace, point, aisle = pcall(Unbox.Place, {
		SlotFrame = slotFrame,
		AisleHint = aisleDir,
		Store = store,
		ShelfBox = shelfBox,
		Folder = fxFolder(),
	})
	if not okPlace or typeof(point) ~= "Vector3" or typeof(aisle) ~= "Vector3" then
		return
	end
	local base = CFrame.lookAt(point, point + aisle)
	-- Cantin 18/12 (Features.UnboxV29Everywhere) : sans côté dégagé, le film V29 seul, posé devant l'ouvreur (Unbox.Place).
	local v29Only = false
	if loose then
		local first = plan.Steps[1]
		local okSpot, spot = pcall(Everywhere.Spot, point, aisle, Everywhere.Height(if first then first.Rarity else ""))
		if not okSpot or typeof(spot) ~= "CFrame" then
			local okAll, all = false, false
			if CinemaV29Scene ~= nil then
				okAll, all = pcall(CinemaV29Scene.EverywhereEnabled)
			end
			if not okAll or all ~= true then
				sayOnce("v22:spot", "cinématique v22b sans magasin : aucun côté dégagé pour la caméra du film, l'ouverture d'aujourd'hui")
				return
			end
			v29Only = true
		else
			base = spot
		end
	end
	local handed = scene.handed
	if handed and typeof(handed.pickBase) == "CFrame" then
		base = handed.pickBase :: CFrame -- L-953 suite QTE : le pied du crochetage V29 (le colis tombe là où il était)
	end
	-- L-953 : le film V29 d'abord (interrupteur allumé ; en magasin ou non, même base que la v22b) ; impossible : la v22b ci-dessous.
	local film: any = CinemaV22Scene
	local okOptions: boolean, options: any, why: any = false, nil, nil
	local okV29, onV29 = false, false
	if CinemaV29Scene ~= nil then
		okV29, onV29 = pcall(CinemaV29Scene.Enabled)
	end
	if okV29 and onV29 == true then
		okOptions, options, why = pcall(CinemaV29Scene.Options, {
			ItemId = payload.ItemId,
			Weight = payload.Weight,
			Effect = payload.Mutation,
			Plan = plan,
			Scale = scaleOf(payload),
			Base = base,
			Store = store,
			Exclude = { shelfBox, localPlayer.Character } :: { any },
			ShelfBox = shelfBox,
			Folder = fxFolder(),
			Reduced = reducedMotion(),
			-- L-953 suite QTE : après un crochetage V29, le même candidat, sa taille de sortie et son colis ; sinon
			-- l'interrupteur et une taille de 1 (tuto, ouvertures sans crochetage). Le crochetage n'est jamais rejoué.
			Qte = if handed and handed.pickScale ~= nil then true else nil,
			PickScale = if handed then handed.pickScale else nil,
			Crate = if handed then handed.pickCrate else nil,
		})
		if okOptions and options ~= nil then
			film = CinemaV29Scene
		else
			sayOnce(`v29:{tostring(why or options)}`, `film V29 impossible ({tostring(why or options)}) : la cinématique v22b`)
			okOptions, options, why = false, nil, nil
		end
	end
	if options == nil and scene.direct then
		return -- L-953 suite : film V29 du tuto impossible : le défilement direct du tuto, comme avant
	end
	if options == nil and v29Only then
		sayOnce("v22:spot", "cinématique v22b sans magasin : aucun côté dégagé pour la caméra du film, l'ouverture d'aujourd'hui")
		return -- UnboxV29Everywhere : pas de côté dégagé pour la v22b, film V29 impossible : l'ouverture d'aujourd'hui
	end
	if options == nil then
		okOptions, options, why = pcall(CinemaV22Scene.Options, {
		ItemId = payload.ItemId,
		Weight = payload.Weight,
		Effect = payload.Mutation,
		Plan = plan,
		Lucks = if handed then handed.lucks else nil,
		Scale = scaleOf(payload),
		Base = base,
		Store = store, -- lot A, F-002 : meubles qui coupent la vue du film cachés dans ce magasin (CinemaV22AisleFix)
		Exclude = { shelfBox, localPlayer.Character } :: { any },
		ShelfBox = shelfBox, -- lot A, F-007 : modèle de la zone de ce colis dans le film (UnboxV22Answers1612)
		})
	end
	if not okOptions or options == nil then
		sayOnce(`v22:{tostring(why or options)}`, `cinématique v22b impossible ({tostring(why or options)}) : l'ouverture d'aujourd'hui`)
		return
	end
	scene.stage = "V22"
	scene.maxT = CinemaV22Scene.MaxSeconds
	if film ~= CinemaV22Scene then
		scene.maxT = options.maxSeconds -- L-953 : durée du film V29 et sa marge
	end
	takeCamera(scene)
	if handed and handed.camera then
		scene.cameraType = handed.cameraType
		scene.cameraSubject = handed.cameraSubject
		scene.playerLook = handed.playerLook
	end
	scene.masked = true
	HudMask.Push(Reveal.MaskKey, { KeepScreens = table.clone(Reveal.KeepScreens) })
	local character = localPlayer.Character
	local humanoid = if character then character:FindFirstChildOfClass("Humanoid") else nil
	if humanoid then
		table.insert(scene.connections, humanoid.Died:Connect(function()
			finish(scene, "mort")
		end))
	end
	table.insert(scene.connections, localPlayer.CharacterRemoving:Connect(function()
		finish(scene, "personnage retiré")
	end))
	if shelfBox then
		hideLocal(scene, shelfBox)
	end
	if character then
		hideLocal(scene, character) -- cinématique sans le joueur (Clément, 15/12)
	end
	scene.v22 = film.Start(options) -- L-953 : V29 (state.v29) ou v22b
end

-- L-953 suite QTE (Clément 17/12, tools/clement/ouverture-v29-f27/V29-QTE/Raccord.md ; Features.UnboxV29Qte / UnboxV29QteDev,
-- avec UnboxV29 ; CinemaV29Scene.PickStart) : chez l'ouvreur d'un colis de rayon de magasin PNJ, la scène de crochetage est
-- celle du film V29 (Rendu.pick de Clément) à la place de Reveal/Unbox en mode Pick : le colis en l'air au pied du film,
-- le cumul « ×N LUCK » qui monte en 240 ms et le colis qui grossit de 8 % à chaque réussite confirmée (RevealPick), jusqu'à
-- +32 %. Même scène, même masque du HUD, même roue et mêmes remotes ; caméra du film, perso et colis du rayon cachés comme
-- pendant le film. Au RevealStarted, handOverPick la ferme et le film V29 part dans la même image (le colis tombe au sol).
-- Spectateurs, interrupteur coupé ou crochetage impossible : la scène de crochetage d'aujourd'hui (Reveal/Unbox).
local function beginV29Pick(scene: Scene, slotFrame: CFrame, aisleDir: Vector3)
	local payload = scene.payload
	local store = scene.store
	if CinemaV29Scene == nil or Unbox == nil or not scene.opener or not scene.pick or store == nil then
		return
	end
	local okOn, on = pcall(CinemaV29Scene.QteEnabled)
	if not okOn or on ~= true then
		return
	end
	local shelfBox = taggedIn(SHELF_BOX_TAG, store, scene.slot, payload.SlotName)
	local okPlace, point, aisle = pcall(Unbox.Place, {
		SlotFrame = slotFrame,
		AisleHint = aisleDir,
		Store = store,
		ShelfBox = shelfBox,
		Folder = fxFolder(),
	})
	if not okPlace or typeof(point) ~= "Vector3" or typeof(aisle) ~= "Vector3" then
		return
	end
	-- Caméra prise avant le premier pas du crochetage : il la rend telle quelle à sa fermeture, le film la reprend.
	takeCamera(scene)
	local zone = store:GetAttribute("Zone")
	local okStart, state, why = pcall(CinemaV29Scene.PickStart, {
		Base = CFrame.lookAt(point, point + aisle),
		ShelfBox = shelfBox,
		Rarity = payload.Rarity,
		Luck = payload.PickLuck or 1,
		Scale = scaleOf(payload),
		Zone = if type(zone) == "number" then zone else nil,
		Folder = fxFolder(),
		Reduced = reducedMotion(),
		Store = store, -- Cantin 18/12 (FilmEaseWalls) : murs entre la caméra et le colis cachés en local
		Exclude = { shelfBox, localPlayer.Character } :: { any },
	})
	if not okStart or state == nil then
		giveCamera(scene)
		sayOnce(`v29pick:{tostring(why or state)}`, `crochetage V29 impossible ({tostring(why or state)}) : la scène de crochetage d'aujourd'hui`)
		return
	end
	scene.v29pick = state
	scene.stage = "V29Pick"
	scene.maxT = CinemaV29Scene.PickMaxSeconds()
	scene.masked = true
	HudMask.Push(Reveal.MaskKey, { KeepScreens = table.clone(Reveal.KeepScreens) })
	local character = localPlayer.Character
	local humanoid = if character then character:FindFirstChildOfClass("Humanoid") else nil
	if humanoid then
		table.insert(scene.connections, humanoid.Died:Connect(function()
			finish(scene, "mort")
		end))
	end
	table.insert(scene.connections, localPlayer.CharacterRemoving:Connect(function()
		finish(scene, "personnage retiré")
	end))
	if shelfBox then
		hideLocal(scene, shelfBox)
	end
	if character then
		hideLocal(scene, character)
	end
end

local function begin(payload: Payload)
	-- L-604 (LockpickOnOpen) : la scène de crochetage de cette ouverture (même RevealId) laisse la place à sa cinématique.
	local handed: Handed? = if payload.Pick then nil else handOverPick(payload.RevealId)
	if scenes[payload.RevealId] then
		return
	end
	local isOpener = payload.Opener == localPlayer
	if isOpener then
		for _, id in table.clone(order) do
			local other = scenes[id]
			if other and other.opener then
				finish(other, "nouvelle cinématique")
			end
		end
		endReturn() -- f70c4 : un retour au jeu encore en cours finit d'un coup (caméra du jeu rendue avant d'être reprise)
		if CinemaV29Scene then
			pcall(CinemaV29Scene.EndEase) -- Cantin 18/12 (FilmEaseWalls) : de même pour le retour en fondu du film V29
		end
	end
	local store = findStore(payload.ShopId)
	local slot = Logic.slotAttachment(payload.SlotName)
	local position, slotFrame, center, window = frameOf(store, payload, slot)
	local camera = Workspace.CurrentCamera
	if position == nil then
		skipped += 1
		sayOnce("noplace", `cinématique {payload.RevealId} : magasin « {payload.ShopId} » ou rayon introuvable ici, rien à montrer`)
		return
	end
	local at = position :: Vector3
	if not isOpener and camera and (camera.CFrame.Position - at).Magnitude > Reveal.SpectatorMaxDistance then
		skipped += 1
		return
	end
	local aisle = if center then flat(center - at) else nil
	if aisle == nil and slotFrame then
		aisle = flat((slotFrame :: CFrame).LookVector)
	end
	local aisleDir: Vector3 = aisle or Vector3.new(0, 0, -1)
	local front = if center and window then flat(window - center) else nil
	local scene: Scene = {
		id = payload.RevealId,
		payload = payload,
		opener = isOpener,
		store = store,
		slot = slot,
		base = CFrame.lookAt(at, at + aisleDir),
		aisle = aisleDir,
		front = front or aisleDir,
		frontPoint = window or center or at,
		t = 0,
		stage = "Open",
		stageT = 0,
		mode = "Fallback",
		track = nil,
		trackStopped = false,
		trackConnections = {},
		timeline = Logic.fallback(Reveal.Fallback, payload.SizeClass),
		fired = {},
		growAt = nil,
		topAt = nil,
		revealT = nil,
		spin = 0,
		rig = nil,
		animator = nil,
		animFolder = nil,
		camPart = nil,
		anchorPart = nil,
		item = nil,
		itemBaseScale = 1,
		itemHeight = 1.6,
		shownScale = 0,
		appliedScale = 1,
		startScale = Logic.startScale(payload.Scale, Reveal.StartScale),
		board = nil,
		created = {},
		hidden = {},
		connections = {},
		cameraTaken = false,
		cameraType = nil,
		cameraSubject = nil,
		playerLook = nil,
		returnFocus = nil,
		blend = 0,
		blendFrom = nil,
		masked = false,
		doneSent = false,
		pending = false,
		holdT = 0,
		unbox = nil,
		maxT = maxSeconds(payload.SizeClass),
		v2 = false,
		isNew = false,
		card = nil,
		cardLift = nil,
		focusLeft = nil,
		pick = payload.Pick == true,
		handed = handed,
		preCut = false,
		grow = nil,
		itemWidth = 1,
		cinema = nil,
		cinemaCheck = 0,
		crateOn = false,
		crateLive = false,
		crateBoard = nil,
		crateLift = 0,
		crateLight = nil,
		crateStepT = nil,
		tidy = false,
		oddsHidden = nil,
		chest = nil,
		v22 = nil,
		pickLucks = if payload.Pick then { [0] = payload.PickLuck or 1 } else nil,
		hostFix = hostFixOn(), -- lot A, F-013 / F-011
		device = if deviceOn() then lowEndNow() else nil, -- lot A, F-018
		direct = directOn(payload, handed), -- L-941
		tutorial = tutorialFilmOn(payload, handed), -- L-953 suite
		v29pick = nil, -- L-953 suite QTE
	}
	if scene.device ~= nil and (IS_STUDIO or isDevGame()) then
		local fps = if lastDt > 0 then math.floor(1 / lastDt + 0.5) else 0
		print(`[Reveal] ouverture {scene.id} : appareil faible = {scene.device} (images/s ≈ {fps}), figé pour toute l'ouverture`)
	end
	-- L-568 : interrupteur lu une fois par scène ; Index lu avant que l'objet n'y entre (au retour en zone safe).
	scene.v2 = cardV2()
	if CrateFit then
		local okTidy, tidy = pcall(CrateFit.Enabled) -- L-881 points 2 et 3
		scene.tidy = okTidy and tidy == true
	end
	if scene.v2 and Card then
		scene.isNew = Card.IsNew(payload.Opener, payload.ItemId)
	end
	scenes[scene.id] = scene
	table.insert(order, scene.id)
	started += 1
	musicDuck(scene, true) -- Cantin 08/12 (passe son) : la musique baisse pendant l'ouverture
	openingHeist(scene, true) -- L-953 : la musique de braquage tient pendant l'ouverture
	beginV29Pick(scene, slotFrame or CFrame.new(at), aisleDir) -- L-953 suite QTE : crochetage V29 de l'ouvreur ; nil : d'aujourd'hui
	if scene.v29pick then
		return
	end
	beginV22(scene, slotFrame or CFrame.new(at), aisleDir) -- L-912 : avant tout le reste ; nil : l'ouverture d'aujourd'hui
	if scene.v22 then
		return
	end
	beginChest(scene, slotFrame or CFrame.new(at), aisleDir) -- L-894 : avant tout le reste ; nil : l'ouverture d'aujourd'hui
	-- L-706 : la révélation « façon œuf », avec la nouvelle ouverture seulement ; posée avant elle (BB_UnboxOdds apparaît
	-- dans Unbox.Begin), retirée s'il n'y a pas de nouvelle ouverture.
	if RevealGrow and not scene.pick and payload.Plan ~= nil and RevealGrow.Enabled() and scene.chest == nil then
		local assets = ReplicatedStorage:FindFirstChild("Assets")
		local ok, state = pcall(RevealGrow.Begin, {
			Config = (UnboxConfig :: any).RevealVfx,
			Templates = if assets then assets:FindFirstChild("FX") else nil,
			Folder = fxFolder(),
			LowEnd = lowEnd(scene),
			Reduced = reducedMotion(),
			Weight = payload.Weight,
			Format = Logic.formatWeight,
			RarityColor = function(id: string): Color3?
				local rarity = Rarities.ById[id]
				return if rarity then rarity.Color else nil
			end,
			SizeWord = sizeWord(payload.Weight),
			View = growView(scene),
			-- L-768 : chaque étape du poids fait pulser la taille à l'écran (flash, secousse aux étapes claires).
			OnEvent = function(kind: string, stepIndex: number, tint: Color3?)
				if kind == "Flash" or kind == "Step" then
					scene.crateStepT = scene.t -- L-789 : le colis blanchit d'un coup à chaque étape
				end
				local cinema = scene.cinema
				if cinema then
					pcall(UnboxCinema.Event, cinema, kind, stepIndex, tint)
				end
			end,
		})
		scene.grow = if ok then state else nil
	end
	-- L-768 : la mise en scène, chez l'ouvreur, avec la nouvelle ouverture seulement (jamais une scène de crochetage) ;
	-- interrupteur lu ici (et relu pendant la scène, cinemaStep).
	if UnboxCinema and isOpener and not scene.pick and payload.Plan ~= nil and UnboxCinema.Enabled() and scene.chest == nil then
		local ok, state = pcall(UnboxCinema.Begin, {
			Config = (UnboxConfig :: any).Cinema,
			Reduced = reducedMotion(),
			Phone = UnboxCinema.IsPhone(),
			LowEnd = lowEnd(scene),
			Gui = localPlayer:FindFirstChildOfClass("PlayerGui"),
			Camera = Workspace.CurrentCamera,
			RarityColor = function(id: string): Color3?
				local rarity = Rarities.ById[id]
				return if rarity then rarity.Color else nil
			end,
			Rarity = payload.Rarity,
			V2 = UnboxCinema.V2Enabled(), -- L-843 : lu au début de chaque ouverture (Config/LiveFeatures.Hot)
		})
		scene.cinema = if ok then state else nil
		scene.cinemaCheck = (UnboxConfig :: any).Cinema.HotCheck
	end
	-- L-789 : la montée sur le colis, avec la révélation de L-706 seulement (jamais une scène de crochetage) ; interrupteur
	-- lu ici, gardé jusqu'à la fin de la scène.
	scene.crateOn = scene.grow ~= nil and UnboxPlan ~= nil and type(UnboxPlan.revealOnCrate) == "function"
		and (UnboxPlan.revealOnCrate :: any)() == true
	if scene.direct then
		scene.crateOn = false -- L-941 : ouverture du tuto, aucun colis montré : le poids monte sur l'objet (RevealGrow)
	end
	if scene.chest == nil then
		beginUnbox(scene, slotFrame or CFrame.new(at), aisleDir)
	end
	if scene.unbox == nil then
		scene.crateOn = false
	end
	if scene.grow and scene.unbox == nil then
		pcall(RevealGrow.Destroy, scene.grow)
		scene.grow = nil
	end
	if scene.cinema and scene.unbox == nil then
		stopCinema(scene) -- L-768 : pas de nouvelle ouverture, pas de mise en scène
	end
	if scene.crateOn then
		-- L-789 : la montée s'est jouée sur le colis ; l'objet révélé passe à sa taille finale en Crate.ItemGrow s, sans
		-- étapes (Top, Explode et Land suivent). Une piste Grow<Classe> livrée garde sa durée (fire, marqueur Grow).
		local time = (UnboxConfig :: any).Crate.ItemGrow
		local itemGrow = { Small = time, [payload.SizeClass] = time }
		scene.timeline = Logic.fallback(setmetatable({ GrowTime = itemGrow }, { __index = Reveal.Fallback }), payload.SizeClass)
	elseif scene.grow then
		-- L-759 : sans animation Grow<Classe> (jamais faite, L-520), Grow → Top durait le repli Reveal.Fallback.GrowTime
		-- (0,8 / 1,6 / 2,4 s) : 1 ou 2 étapes du poids, ni paliers ni ressorts visibles. La révélation façon œuf prend
		-- Config/Unbox.RevealVfx.GrowWindow (la croissance de l'objet, Top, Explode et Land suivent). Une piste Grow<Classe>
		-- livrée garde sa durée (fire, marqueur Grow).
		local base = scene.timeline.Grow.Top - scene.timeline.Grow.Grow
		local ok, window = pcall(RevealGrow.Window, scene.grow, payload.SizeClass, base)
		if ok and type(window) == "number" and window > base then
			local growTime = { Small = window, [payload.SizeClass] = window }
			scene.timeline = Logic.fallback(setmetatable({ GrowTime = growTime }, { __index = Reveal.Fallback }), payload.SizeClass)
		end
	end
	if scene.pick then
		-- L-604 : une scène de crochetage est comptée à part des cinématiques ; sans la nouvelle ouverture (plan illisible,
		-- module absent, New coupé) il n'y a pas de scène du tout (la roue seule) : jamais l'ancienne cinématique sans objet.
		started -= 1
		if scene.unbox == nil then
			openingHeist(scene, false) -- L-953 : pas de scène du tout
			scenes[scene.id] = nil
			local listed = table.find(order, scene.id)
			if listed then
				table.remove(order, listed)
			end
			return
		end
		picksStarted += 1
		said[`item:{payload.ItemId}`] = true -- aucun objet à construire : pas de message « modèle absent »
	end

	-- Objet (hors du jeu jusqu'au Reveal), à sa taille de départ.
	local item = buildItem(payload)
	scene.itemHeight = heightOf(item)
	local okScale, baseScale = pcall(function()
		return item:GetScale()
	end)
	scene.itemBaseScale = if okScale and type(baseScale) == "number" and baseScale > 0 then baseScale else 1
	scene.item = item
	-- a220 : pièces du meuble que l'objet touchera à sa taille finale (dimensions à la taille 1, avant toute rotation).
	local okSize, size1 = pcall(function()
		return item:GetExtentsSize()
	end)
	if okSize and typeof(size1) == "Vector3" then
		Shelf.Plan(scene.id, store, scene.base, size1, payload.Scale, lowEnd(scene))
		scene.itemWidth = math.max(size1.X, size1.Z, 0.1) -- L-706 : halo et colonnes derrière l'objet
	end
	buildRig(scene)
	if store then
		local shelfItem = taggedIn(SHELF_ITEM_TAG, store, slot, payload.SlotName)
		if shelfItem then
			hideLocal(scene, shelfItem)
		end
		if Logic.breaksCeiling(payload.SizeClass) then
			scene.pending = true
			Ceiling.SetPending(store, true)
		end
	end
	if isOpener then
		takeCamera(scene)
		if handed and handed.camera then
			-- L-604 : la caméra vient de la scène de crochetage (déjà scriptée) : ce qu'il faudra rendre au jeu à la fin est
			-- ce qu'elle lui avait pris.
			scene.cameraType = handed.cameraType
			scene.cameraSubject = handed.cameraSubject
			scene.playerLook = handed.playerLook
		end
		scene.masked = true
		HudMask.Push(Reveal.MaskKey, { KeepScreens = table.clone(Reveal.KeepScreens) })
		local character = localPlayer.Character
		local humanoid = if character then character:FindFirstChildOfClass("Humanoid") else nil
		if humanoid then
			table.insert(scene.connections, humanoid.Died:Connect(function()
				finish(scene, "mort")
			end))
		end
		table.insert(scene.connections, localPlayer.CharacterRemoving:Connect(function()
			finish(scene, "personnage retiré")
		end))
	end
	if scene.chest then
		scene.stage = "Chest" -- L-894 : toute la scène est menée par Reveal/Chest (stepStage)
	elseif scene.unbox then
		scene.stage = "Unbox" -- vague 73 : pas d'Open<Rareté>, l'étape est menée par Reveal/Unbox (stepStage)
	else
		startStage(scene, "Open")
	end
	if IS_STUDIO then
		print(
			`[Reveal] {scene.id} : {payload.ItemId} ({payload.Rarity}, {Logic.formatWeight(payload.Weight)}, ×{payload.Scale}, {payload.SizeClass}), {if isOpener then "ouvreur" else "spectateur"}, {if scene.rig then "rig" else "repli"}{if scene.unbox then `, plan {payload.Plan}` else ""}`
		)
	end
end

-- API -----------------------------------------------------------------------------------------------------------

function RevealController.Play(payload: any)
	local parsed = Logic.parse(payload)
	if parsed then
		begin(parsed)
	end
end

function RevealController.End(revealId: string)
	local scene = scenes[revealId]
	if scene then
		finish(scene, "RevealEnded")
	end
end

-- L-604 (Features.LockpickOnOpen, remote RevealPick) : série de crochetage de l'ouverture `revealId`, AVANT le tirage de
-- l'objet (arguments dans l'ordre de Net/Definitions). Premier envoi (hits = 0) : la scène de crochetage commence
-- (Reveal/Unbox en mode Pick : colis au sol de l'allée, gestes du perso en boucle, compteur « ×N LUCK » à la luck de
-- base), chez l'ouvreur et les joueurs proches, comme une cinématique. Envois suivants (un par test réussi) : son
-- compteur monte à la luck annoncée. Sans scène ici (trop loin au début, plan vide ou illisible) : rien. Elle finit au
-- RevealStarted du même RevealId (la cinématique prend la suite, handOverPick) ou à RevealEnded.
function RevealController.Pick(opener: any, shopId: any, slotName: any, revealId: any, plan: any, luck: any, hits: any, scaleZone: any)
	local payload, value, count = Logic.parsePick(opener, shopId, slotName, revealId, plan, luck, hits, scaleZone)
	local scene = if type(revealId) == "string" then scenes[revealId] else nil
	if scene then
		if scene.pick and scene.pickLucks then
			scene.pickLucks[count] = value -- L-912 : la cinématique v22b rejoue chaque réussite à sa vraie luck
		end
		if scene.pick and scene.unbox then
			Unbox.SetPickLuck(scene.unbox, value, count)
		end
		if scene.pick and scene.v29pick and CinemaV29Scene then
			pcall(CinemaV29Scene.PickLuck, scene.v29pick, value, count) -- L-953 suite QTE : cumul et taille du colis
		end
		return
	end
	if payload == nil or count > 0 or Unbox == nil then
		return
	end
	begin(payload)
end

function RevealController.GetState(): { [string]: any }
	local list = {}
	for _, id in order do
		local scene = scenes[id]
		if scene then
			local fired = {}
			for _, marker in { "Open", "Reveal", "Grow", "Explode", "Top", "Land" } do
				if scene.fired[marker] then
					table.insert(fired, marker)
				end
			end
			table.insert(list, {
				Id = id,
				Opener = scene.opener,
				Stage = scene.stage,
				Mode = scene.mode,
				Fired = fired,
				Scale = scene.shownScale,
				Camera = scene.cameraTaken,
				Masked = scene.masked,
				Item = scene.item,
				Rig = scene.rig,
				Board = scene.board,
				Unbox = if scene.unbox then Unbox.GetState(scene.unbox) else nil,
				Chest = if scene.chest and Chest then Chest.GetState(scene.chest) else nil, -- L-894
				-- L-568 (Features.RevealCardV2) : interrupteur de la scène, NEW!, lignes encore en cours, HUD caché (s restantes).
				CardV2 = scene.v2,
				IsNew = scene.isNew,
				CardRunning = scene.card ~= nil,
				CardLift = scene.cardLift,
				Focus = scene.focusLeft,
				Pick = scene.pick, -- L-604 : scène de crochetage
				Handed = scene.handed ~= nil, -- L-604 : cinématique qui suit une scène de crochetage
				V29Pick = scene.v29pick ~= nil, -- L-953 suite QTE : crochetage V29
				Grow = if scene.grow then RevealGrow.GetState(scene.grow) else nil, -- L-706
				Cinema = if scene.cinema then UnboxCinema.GetState(scene.cinema) else nil, -- L-768
				-- L-789 : montée sur le colis (On), en cours (Live), texte et blanchiment posés.
				Crate = { On = scene.crateOn, Live = scene.crateLive, Board = scene.crateBoard, White = scene.crateLight },
			})
		end
	end
	local current = back
	return {
		Started = started,
		Finished = finished,
		Skipped = skipped,
		DoneSent = doneSent,
		Scenes = list,
		PicksStarted = picksStarted, -- L-604 : scènes de crochetage, comptées à part
		PicksFinished = picksFinished,
		Returning = if current then current.t else nil, -- f70c4 : secondes écoulées du retour au jeu en cours
	}
end

-- a318 (L-300) : un magasin qui sort du streaming puis revient est le même objet, annoncé de nouveau : une seule
-- écoute par magasin, retirée à sa sortie (avant, une écoute de plus à chaque retour).
local storeLinks: { [Instance]: RBXScriptConnection } = {}

local function watchStore(inst: Instance)
	if not inst:IsA("Model") or storeLinks[inst] then
		return
	end
	local store = inst :: Model
	storeLinks[inst] = store:GetAttributeChangedSignal(Reveal.Ceiling.Attribute):Connect(function()
		Ceiling.Refresh(store)
	end)
	if store:GetAttribute(Reveal.Ceiling.Attribute) == true then
		Ceiling.Refresh(store)
	end
end

local function unwatchStore(inst: Instance)
	local link = storeLinks[inst]
	if link then
		link:Disconnect()
		storeLinks[inst] = nil
	end
end

-- L-953 V29-Selection (Raccord.md, point 1 ; Features.UnboxV29Selection, lu par CinemaV29Scene.Target) : l'invite
-- « Open » d'un colis de rayon (HeistController : GrabPrompt sur l'Attachment ShelfSlot_xx de son magasin NPCStore)
-- s'affiche : son colis (tag ShelfBox, attribut Slot) est préparé hors champ pour le film. Autres invites : rien.
local SHELF_PROMPT_NAME = "GrabPrompt" -- HeistController.PROMPT_NAME (même nom là-bas)
local function shelfOfPrompt(prompt: Instance): (Instance?, number?)
	local slot = prompt.Parent
	if prompt.Name ~= SHELF_PROMPT_NAME or slot == nil or not slot:IsA("Attachment") then
		return nil, nil
	end
	local store: Instance? = slot.Parent
	while store ~= nil and not CollectionService:HasTag(store, STORE_TAG) do
		store = store.Parent
	end
	if store == nil or not store:IsA("Model") then
		return nil, nil
	end
	local zone = store:GetAttribute("Zone")
	return taggedIn(SHELF_BOX_TAG, store :: Model, slot.Name, ""), if type(zone) == "number" then zone else nil
end

function RevealController.Start()
	local ok, loaded = pcall(function()
		return require(Shared:WaitForChild("Net"):WaitForChild("Net")) :: any
	end)
	if not ok then
		warn(`[Reveal] Net indisponible : {loaded}`)
		return
	end
	net = loaded
	net.Client.RevealStarted:Connect(function(...: any)
		local payload = Logic.parse(...)
		if payload == nil then
			sayOnce("badpayload", "RevealStarted illisible : ignoré")
			return
		end
		begin(payload)
	end)
	net.Client.RevealEnded:Connect(function(revealId: any)
		if type(revealId) == "string" then
			RevealController.End(revealId)
		end
	end)
	-- L-604 (Features.LockpickOnOpen) : série de crochetage d'une ouverture, avant RevealStarted. Accès protégé : un faux
	-- Net de banc n'a pas forcément RevealPick.
	pcall(function()
		net.Client.RevealPick:Connect(RevealController.Pick)
	end)
	Players.PlayerRemoving:Connect(function(player: Player)
		for _, id in table.clone(order) do
			local scene = scenes[id]
			if scene and scene.payload.Opener == player then
				finish(scene, "ouvreur parti")
			end
		end
	end)
	for _, store in CollectionService:GetTagged(STORE_TAG) do
		watchStore(store)
	end
	CollectionService:GetInstanceAddedSignal(STORE_TAG):Connect(watchStore)
	CollectionService:GetInstanceRemovedSignal(STORE_TAG):Connect(unwatchStore)
	-- L-953 V29-Selection : colis du rayon préparé dès que son invite s'affiche (CinemaV29Scene.Target).
	if CinemaV29Scene ~= nil then
		pcall(function()
			local prompts = game:GetService("ProximityPromptService")
			prompts.PromptShown:Connect(function(prompt: ProximityPrompt)
				local shelf, zone = shelfOfPrompt(prompt)
				if shelf ~= nil then
					pcall(CinemaV29Scene.Target, shelf, zone, fxFolder())
				end
			end)
			prompts.PromptHidden:Connect(function(prompt: ProximityPrompt)
				if prompt.Name == SHELF_PROMPT_NAME then
					pcall(CinemaV29Scene.Untarget)
				end
			end)
		end)
	end
	RunService.RenderStepped:Connect(step)
end

return RevealController
