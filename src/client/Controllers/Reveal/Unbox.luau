--!strict
-- Reveal/Unbox (client, vague 73, a251 ; liaison L-236, L-237, L-246 et L-234 ; valeurs : Config/Unbox.New ; plan :
-- Shared/UnboxPlan) : la nouvelle ouverture du colis, jouée par RevealController à la place de son étape Open<Rareté>
-- quand le serveur envoie un plan. Module d'aide (sous-dossier : le Loader ne le démarre pas). Rien n'est décidé ici :
-- la rareté, les améliorations et la cote viennent du plan du serveur.
--
-- Déroulé (une scène = un état, Unbox.Begin puis Unbox.Step à chaque image) :
--   Intro        une copie locale du colis saute du rayon au sol de l'allée (le vrai est caché en local) ; chez
--                l'ouvreur, le perso se place à côté, face au colis, et la caméra se met côté allée (jamais dans un
--                mur : rapprochée, et ce qui reste devant devient transparent) ; BB_UnboxOdds au-dessus du colis ;
--   Action, Gap  une action du plan après l'autre : animation Unbox_* du perso (ouvreur ; ses marqueurs Impact), outil
--                TOOL_Unbox_* dans sa main, réaction du colis, effet et son à chaque Impact (plus de mot, L-253 ;
--                vague 75, L-261 : sons Assets/Sounds/Unbox de New.Sounds au lancement, au marqueur Top et aux Impacts,
--                arrêtés en fondu, Unbox_Rattle quand le colis tremble, aucun son de téléportation) ; au
--                dernier Impact attendu (le moment fort) la cote défile, et si la rareté montrée change : le colis
--                grossit, son scotch prend la couleur, FX_Unbox_Tier, « UPGRADE! », zoom et fondu des bords ; entre
--                deux actions, le colis tremble de plus en plus. Animation absente ou vide, et spectateurs : mêmes
--                Impacts aux instants de repli de la Config ;
--                vague 74 (L-258) : à côté, de l'autre côté puis debout sur le colis (Stomp, Slam au coup final), en
--                se téléportant entre deux places (nuage, disparition, réapparition, rebond) ;
--   Charge       a593 (Features.UnboxV5, L-573 point 2) : sans bond sur le couvercle, la masse finit son geste, l'outil
--                quitte la main, Unbox_ChargeBrace puis Unbox_ChargeHold de plus en plus vite pendant New.V5.Charge[rareté
--                gagnée] ; le compteur « ×N LUCK » finit sa montée à la fin de la charge ; puis l'éclatement avec
--                Unbox_Burst, et le recul de New.V5.BackStep à sa fin (au lieu du recul ou du nuage de la place de fin) ;
--   Swell        L-725 (Features.UnboxOpenSequence, Clément 10/12) : à la place d'Action, Gap et Charge, une seule action,
--                Unbox_Open (ANIM-003) ; à son Impact (le couvercle cède), le colis s'excite et grandit par étapes jusqu'à
--                sa taille annoncée (UnboxPlan.swellScale ; une rareté du plan par étape, FX_Unbox_Tier et colonnes de
--                L-706 à chaque montée), seule la luck « ×N LUCK » monte (UnboxPlan.swellLuck, même arrivée) ; puis
--                l'éclatement, et les objets du défilement en noir (le « 1 IN N » monte), l'objet gagné en couleur à la
--                révélation. Unbox_Open absente ou scène de crochetage : l'ouverture d'avant ;
--                L-789 (ctx.Crate, Features.RevealOnCrate) : le colis vise une taille en proportion de l'objet, sa
--                croissance dure selon le poids, la taille et la rareté (coupée pour un tout petit objet), la montée du
--                poids s'y joue (RevealController), puis la classe de taille y est tenue avant l'éclatement ;
--   Burst        moment fort de la dernière action : le colis éclate (FX_Unbox_Burst, FX_RevealSmash pour un objet
--                géant), le perso recule ; évènement « Burst » ;
--   Silhouettes  une silhouette noire par rareté, de la plus basse à la rareté gagnée (objets de la zone, la dernière
--                est le vrai objet, qui tremble) : FX_Unbox_Silhouette, FX_Unbox_Puff, nom de la rareté, zoom, bords ;
--   Roll         Cantin 06/12 (Features.UnboxItemRoll, colis de rayon de magasin PNJ) : à la place de Silhouettes, pendant
--                le même temps et avec leur présentation (même place, taille, effets, zoom, bords, sons ; le dernier
--                tremble), des objets des zones d'avant en couleurs, de plus en plus vite, sans cote ni nom de rareté,
--                parfois une feinte (objet posé, sons coupés, sursaut), puis l'objet gagné (New.ItemRoll) ;
--                Cantin 09/12 (Features.UnboxRollOdds) : chaque objet montre son « 1 IN N » (BB_UnboxOdds.RollOdds), du
--                plus courant au plus rare jusqu'à l'objet gagné, la feinte plus rare que lui ; jamais le nom de rareté ;
--   Overexpose   la dernière silhouette toute blanche, puis évènement « Reveal » (RevealController montre l'objet,
--                BB_Reveal, ses sons) ; Unbox.OnReveal : FX_Unbox_Reveal, zoom et bords plus forts, cote finale ;
--   After        évènement « Done » après AfterReveal : RevealController enchaîne sur sa croissance (Grow<Classe>).
-- a287 (2026-11-21, Cantin ; New.OddsClimb) : la cote de BB_UnboxOdds monte à chaque Impact, reste visible à
-- l'éclatement et pendant les silhouettes (un pas à chacune), puis finit sur la vraie cote à la révélation : jamais
-- vers le bas (UnboxPlan.climb). Coupé : la cote d'avant (plage de la rareté montrée, cachée pendant les silhouettes).
-- a462 (L-376, UnboxPlan.luckClimbs) : pendant les coups, BB_UnboxOdds.Odds montre la chance de l'ouvreur (« ×N LUCK », de
-- ×1 à plan.Luck, un pas par Impact) ; à l'éclatement, la cote prend sa place à Start et monte sur les silhouettes seules.
-- a462 (L-356 Q4, UnboxPlan.boxClimbs) : le colis montré prend le modèle BOX_<Rareté> de la rareté montrée.
-- L-441, L-538 (Cantin 28/11, variante B ; ctx.Scale, Features.ZoneLuckScale) : pour un colis de rayon de magasin PNJ, la
-- luck et la cote sont montrées à l'échelle de la zone (UnboxPlan.scaledLuck, scaledOdds : du bas de la zone à la valeur
-- finale, vite puis lentement) ; la scène fait toujours défiler les vraies valeurs (state.odds), seul le texte change.
-- L-604, suite (décision de Clément du 07/12 ; Features.LockpickOnOpen ; ctx.Pick, ctx.Resume) : crochetage pendant
-- l'ouverture. La série de tests se joue AVANT le tirage de l'objet : pendant ce temps une scène de crochetage (ctx.Pick)
-- joue Intro (le colis saute au sol de l'allée) puis s'arrête là (L-912, Cantin 15/12 : le test d'habileté « stoppe
-- l'animation derrière » : aucun geste, ni Charge, ni Burst, ni évènement) ; son compteur montre la vraie luck de l'ouverture : ×1,
-- la luck de base, puis celle de chaque test réussi (Unbox.SetPickLuck : défilement, tics et bulle d'une montée de cote,
-- réaction du colis) ; les coups ne le font pas monter. Quand l'objet est tiré, RevealController la détruit et lance la
-- cinématique dans la même image avec ctx.Resume : pas d'Intro (le colis est déjà au sol), le perso reste à sa place,
-- le compteur repart de ce qu'il montrait et finit sur la luck du plan (base + crochetage : celle du tirage), sans gain
-- visuel des coups ; le reste est la cinématique d'avant. Sans ctx.Pick ni ctx.Resume : rien ne change.
-- Tout élément de Clément est facultatif : effet, outil, objet jeté ou billboard absent = rien (BB_UnboxOdds : un
-- billboard du code aux mêmes noms).

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = Shared:WaitForChild("Config")
local UnboxConfig = require(Config:WaitForChild("Unbox"))
local RevealConfig = require(Config:WaitForChild("Reveal"))
local Items = require(Config:WaitForChild("Items"))
local Rarities = require(Config:WaitForChild("Rarities"))
local Find = require(Shared:WaitForChild("Contract"):WaitForChild("Find"))
local UI = require(Shared:WaitForChild("Contract"):WaitForChild("UI"))
local AnimPlayer = require(Shared:WaitForChild("Anim"):WaitForChild("AnimPlayer"))
local MarkerSounds = require(Shared:WaitForChild("Anim"):WaitForChild("MarkerSounds"))
-- a519 (L-448, Features.StrikeFeel) : fondu court et arrêt sur image à chaque Impact, sur la piste Unbox_* seule.
-- Absent ou en erreur : comme avant.
local strikeFeel: any = (function(): any
	local module = Shared:WaitForChild("Anim"):FindFirstChild("StrikeFeel")
	if module == nil or not module:IsA("ModuleScript") then
		return nil
	end
	local ok, result = pcall(require, module :: any)
	return if ok and type(result) == "table" then result else nil
end)()
local UnboxPlan = require(Shared:WaitForChild("UnboxPlan"))
local BoxModel = require(Shared:WaitForChild("BoxModel")) -- L-758 : BOX_Z<n>_<Rareté> (zone du colis) avant BOX_<Rareté>
-- L-600 : cote « 1 IN » des objets de la zone d'avant (ItemOdds.OneIn sans mutation) ; absent (faux arbres des bancs) :
-- les objets défilent sans cote.
local ItemOdds: any = (function(): any
	local found, module = pcall(function(): any
		return Shared:FindFirstChild("ItemOdds")
	end)
	if not found or module == nil then
		return nil
	end
	local ok, result = pcall(require, module :: any)
	return if ok and type(result) == "table" then result else nil
end)()
-- a494b : chance finale à décimales (ShelfOpen/Logic.finalLuck, displayLuck) ; absent (faux arbres des bancs) : valeur brute
local shelfLogicModule = script.Parent.Parent:FindFirstChild("ShelfOpen")
shelfLogicModule = if shelfLogicModule then shelfLogicModule:FindFirstChild("Logic") else nil
local ShelfLogic = if shelfLogicModule and shelfLogicModule:IsA("ModuleScript") then require(shelfLogicModule) :: any else nil
-- a523 (L-442, Features.LuckTiers) : style des paliers du compteur « ×N LUCK » (ShelfOpen/LuckTierStyle) ; absent (bancs) : rien.
local LuckTierStyle: any = (function(): any
	local found, module = pcall(function(): any
		local folder = script.Parent.Parent:FindFirstChild("ShelfOpen")
		return if folder then folder:FindFirstChild("LuckTierStyle") else nil
	end)
	if not found or module == nil then
		return nil
	end
	local ok, result = pcall(require, module :: any)
	return if ok and type(result) == "table" then result else nil
end)()
-- L-567 point 1 (Features.RarityVeil) : voile de rareté à l'éclatement, chez l'ouvreur (Reveal/RarityVeil) ; absent : rien.
local RarityVeil: any = (function(): any
	local found, module = pcall(function(): any
		return script.Parent:FindFirstChild("RarityVeil")
	end)
	if not found or module == nil then
		return nil
	end
	local ok, result = pcall(require, module :: any)
	return if ok and type(result) == "table" then result else nil
end)()
-- Cantin 06/12 (Features.UnboxItemRoll) : variante du défilement imposée par l'admin (Reveal/RollChoice) ; absent : le tirage.
local RollChoice: any = (function(): any
	local found, module = pcall(function(): any
		return script.Parent:FindFirstChild("RollChoice")
	end)
	if not found or module == nil then
		return nil
	end
	local ok, result = pcall(require, module :: any)
	return if ok and type(result) == "table" then result else nil
end)()
-- Cantin 08/12 (Features.UnboxSmokeClear) : la fumée dégage le centre du défilement (Reveal/SmokeClear) ; absent : rien.
local SmokeClear: any = (function(): any
	local found, module = pcall(function(): any
		return script.Parent:FindFirstChild("SmokeClear")
	end)
	if not found or module == nil then
		return nil
	end
	local ok, result = pcall(require, module :: any)
	return if ok and type(result) == "table" then result else nil
end)()
-- Cantin 10/12 (Features.UnboxHideShelves) : la caméra garde sa place, les meubles qui coupent la vue sont cachés en
-- local (Reveal/HideShelves) ; absent : rien (la caméra d'avant).
local HideShelves: any = (function(): any
	local found, module = pcall(function(): any
		return script.Parent:FindFirstChild("HideShelves")
	end)
	if not found or module == nil then
		return nil
	end
	local ok, result = pcall(require, module :: any)
	return if ok and type(result) == "table" then result else nil
end)()
-- L-749 (Features.LockpickSkin) : pop BB_UnboxLuckGain de Clément à chaque test de crochetage réussi (UI/LockpickSkin) ;
-- absent (faux arbres des bancs) : rien.
local LockpickSkin: any = (function(): any
	local found, module = pcall(function(): any
		local folder = script.Parent.Parent:FindFirstChild("UI")
		return if folder then folder:FindFirstChild("LockpickSkin") else nil
	end)
	if not found or module == nil then
		return nil
	end
	local ok, result = pcall(require, module :: any)
	return if ok and type(result) == "table" then result else nil
end)()
-- a491 (L-429 point 2, Features.BiggerTrophies / BiggerTrophiesDev) : hauteur du colis de l'ouverture au départ
-- (Config/DisplaySize.Trophies.OpenBoxHeight) ; nil = la hauteur de son modèle, comme avant. Module facultatif (bancs).
local OPEN_BOX_HEIGHT: number? = nil
do
	local module = Config:FindFirstChild("DisplaySize")
	if module and module:IsA("ModuleScript") then
		local ok, size = pcall(require, module :: any)
		local trophies = if ok and type(size) == "table" then (size :: any).Trophies else nil
		local height = if type(trophies) == "table" and trophies.Enabled == true then trophies.OpenBoxHeight else nil
		if type(height) == "number" and height > 0 then
			OPEN_BOX_HEIGHT = height
		end
	end
end
-- a536 : interrupteur `name` de Config/Features allumé partout, ou `name`Dev allumé dans le jeu DEV
-- (Config/ProductIds.IsDev). Module absent ou en erreur (bancs) : éteint.
local function featureOn(name: string): boolean
	local ok, on = pcall(function(): boolean
		local Features = require(Config:WaitForChild("Features")) :: any
		if Features[name] == true then
			return true
		end
		if Features[name .. "Dev"] ~= true then
			return false
		end
		local ProductIds = require(Config:WaitForChild("ProductIds")) :: any
		return ProductIds.IsDev == true
	end)
	return ok and on == true
end

-- L-896 (Clément 13/12 : « caisses plus grosses selon la rareté », tailles posées dans les BOX_<Rareté>) : avec
-- Features.UnboxChestV5 (ou UnboxChestV5Dev dans le jeu DEV), plus de plancher OPEN_BOX_HEIGHT (state.noFloor, lu au
-- début de chaque ouverture) : chaque colis garde la taille de son modèle, au départ comme à la fin du grossissement, et
-- la caméra le cadre (CAM.FitTop). Coupé : OPEN_BOX_HEIGHT comme avant.
local function noFloor(): boolean
	return OPEN_BOX_HEIGHT ~= nil and featureOn("UnboxChestV5")
end

local New = UnboxConfig.New
-- Cantin 28/11, variante A : place de fin bornée (New.EndStandMax), avec Config/Weight.HugeSize (le même interrupteur
-- que la courbe, jeu DEV et jeu TEST compris) ; illisible : coupé.
local HUGE_SIZE: boolean = (function(): boolean
	local ok, on = pcall(function(): boolean
		local module = Config:FindFirstChild("Weight")
		return module ~= nil and (require(module :: any) :: any).HugeSize == true
	end)
	return ok and on == true
end)()
local REACT = New.React
local SOUNDS = New.Sounds -- vague 75 (a259, L-261)
local V5 = New.V5 -- a593 (L-573 point 2)
local CAM = New.Camera
local UP = Vector3.new(0, 1, 0)
local BLACK = Color3.new(0, 0, 0)
local WHITE = Color3.new(1, 1, 1)
local KRAFT = Color3.fromRGB(176, 132, 84)
local FOV_BASE_ATTRIBUTE = "UnboxFovBase" -- vague 74 : lu par UiFeelController (début d'une poursuite)
-- L-604 (Features.LockpickOnOpen) : réaction du colis de la scène à chaque test de crochetage réussi
-- (Config/Lockpick.OnOpen.HitReact, une de New.React) ; module absent (faux arbres des bancs) ou illisible : « Jump ».
local PICK_REACT: string = (function(): string
	local ok, name = pcall(function(): any
		local module = Config:FindFirstChild("Lockpick")
		return if module then (require(module :: any) :: any).OnOpen.HitReact else nil
	end)
	return if ok and type(name) == "string" then name else "Jump"
end)()

export type Context = {
	Id: string,
	Opener: boolean, -- la scène du joueur local
	Player: Player?, -- l'ouvreur
	Store: Model?,
	SlotFrame: CFrame, -- emplacement du rayon
	AisleHint: Vector3, -- direction à plat vers le centre du magasin
	ShelfBox: Instance?, -- le colis du rayon (serveur)
	Rarity: string, -- rareté gagnée
	SizeClass: string,
	ItemId: string,
	ItemScale: number, -- taille de départ de l'objet (comme à sa révélation)
	ItemFinalScale: number?, -- a536 (L-504) : taille de l'objet à la fin de sa croissance (payload.Scale) ; nil : ItemScale
	Plan: UnboxPlan.Plan,
	-- L-441, L-538 (variante B) : échelle d'affichage de la zone (UnboxPlan.scaleOf : RevealStarted.scaleZone d'un colis de
	-- rayon de magasin PNJ, luck achetée de l'ouvreur) ; nil : les vraies valeurs, comme avant.
	Scale: UnboxPlan.Scale?,
	-- L-604 (Features.LockpickOnOpen ; RevealController.Pick, remote RevealPick) : scène de crochetage, jouée pendant la
	-- série de tests AVANT le tirage de l'objet. Plan = les gestes de la série (UnboxPlan.pickPlan), joués l'un après
	-- l'autre sans jamais arriver au dernier (ni charge, ni éclatement, ni objet) ; le compteur « ×N LUCK » part de ×1,
	-- monte à Luck (la luck de base), puis à chaque test réussi (Unbox.SetPickLuck) ; les coups ne le font pas monter.
	-- Rise : tenu par la scène (secondes écoulées de la montée de départ du compteur à l'échelle d'une zone, pickRise).
	-- nil : une cinématique.
	Pick: { Luck: number, Rise: number? }?,
	-- L-604 : cinématique qui suit une scène de crochetage (RevealController.handOverPick) : le colis est déjà au sol (pas
	-- d'Intro), le perso reste à Place (téléportation habituelle vers la 1re place s'il n'y est pas), le compteur repart
	-- de Luck (ce que la scène de crochetage montrait), monte à la luck du plan (la luck finale : base + crochetage) et
	-- n'en bouge plus (ni gain visuel, ni montée par coup). nil : une cinématique seule, comme avant.
	Resume: { Place: string?, Luck: number? }?,
	LowEnd: boolean,
	Folder: Instance, -- où poser ce qui est créé (Workspace/_RevealFX)
	Hide: (part: BasePart) -> (), -- cache une pièce en local jusqu'à la fin de la scène (remise par RevealController)
	ItemTop: () -> number, -- hauteur (Y du monde) du haut de l'objet révélé, en ce moment
	-- L-706 (Features.UnboxRevealGrow, Reveal/RevealGrow) : appelé aux moments de la révélation « façon œuf » (« Odds » :
	-- BB_UnboxOdds posé ; « Tier » : la rareté montrée monte ; « Reveal » : l'objet sort), avec la rareté montrée.
	-- nil (interrupteur coupé, scène de crochetage) : rien.
	Vfx: ((moment: string, rarity: string) -> ())?,
	-- L-789 (Features.RevealOnCrate, lu par RevealController ; Config/Unbox.Crate) : c'est la caisse qui grandit. Avec la
	-- séquence (seq) seulement : le colis grandit en proportion de l'objet (UnboxPlan.crateTarget), sa croissance dure
	-- UnboxPlan.crateWindow s, puis la classe de taille y reste crateHold s avant l'éclatement. Appels (une erreur là-bas
	-- n'arrête rien) : Begin(fenêtre) au début de la croissance, Top() à sa fin ; à chaque image où le colis est posé :
	-- Restore() avant sa mise à l'échelle, Pose(colis, échelle, avancement de 0 à 1) après. Weight : kg du serveur ; Word :
	-- l'objet a une classe de taille (« COLOSSAL! »). nil : coupé, la croissance de L-725 telle quelle.
	Crate: {
		Weight: number,
		Word: boolean,
		Begin: (window: number) -> (),
		Top: () -> (),
		Restore: () -> (),
		Pose: (box: Model, scale: number, progress: number) -> (),
	}?,
	-- L-941 (Cantin 16/12 ; Features.TutorialDirectRoll, posé par RevealController pendant le tuto de l'ouvreur seulement) :
	-- ouverture qui passe tout de suite au défilement d'objets. Ni colis montré, ni Intro, ni gestes, ni croissance, ni
	-- éclatement : la scène part de la fin de l'éclatement (phase Burst à New.BurstHold s, évènement « Burst »), puis Roll
	-- (ou les silhouettes). Jamais avec Pick ni Resume. nil ou false : comme avant.
	Direct: boolean?,
}

-- L-789 : montée sur le colis de cette scène (Context.Crate pris avec la séquence) : taille visée, durée, tenue de fin.
type Crate = { target: number, window: number, hold: number, tiny: boolean, side: number, topT: number? }

type Pulse = { value: number, target: number, hold: number }
type Muted = { property: string, off: any, was: any } -- a421 : propriété éteinte, sa valeur éteinte, celle d'avant
type Junk = { model: PVInstance, position: Vector3, velocity: Vector3, spin: number, angle: number, t: number }
type Timed = { inst: Instance, left: number }
type Fading = { sound: Sound, left: number, volume: number }

export type State = {
	ctx: Context,
	phase: string,
	t: number, -- secondes dans la phase
	events: { string },
	base: CFrame, -- pied du colis au sol de l'allée, LookVector vers l'allée (là où l'objet sortira)
	side: Vector3, -- du colis vers le perso
	stand: CFrame?, -- où se tient le perso de l'ouvreur
	-- Vague 74 (a257, L-258) : places du perso et téléportations.
	side0: Vector3, -- du colis vers la place Side (la caméra reste de ce côté)
	stands: { [string]: CFrame }, -- Side et Other (Top : calculée à chaque image, le colis grossit)
	standHeight: number, -- du sol au HumanoidRootPart
	moves: { UnboxPlan.Move },
	place: string, -- place du perso en ce moment
	teleport: boolean, -- la pause en cours est une téléportation
	teleportStage: number, -- 0 : rien encore, 1 : disparu, 2 : réapparu
	hiddenChar: { [Instance]: number }, -- pièces du perso cachées en local, et leur LocalTransparencyModifier d'avant
	camLift: number, -- montée de la caméra (studs)
	slide: number, -- glissement de BB_UnboxOdds (studs)
	boardFrom: Vector3, -- StudsOffsetWorldSpace d'origine de BB_UnboxOdds
	home: CFrame, -- pivot du colis sur son rayon
	floor: CFrame, -- pivot du colis posé au sol
	box: Model?,
	boxScale0: number,
	boxHeight: number, -- à la taille de départ
	tierScale: number,
	-- a536 (L-502, L-504, Features.UnboxSpacingV2) : espacement v2 ; grown : le colis a sa taille d'ouverture
	-- (OPEN_BOX_HEIGHT × UpgradeGrow^n), toujours vrai sans v2 ; growPending : UpgradeGrow^n gardé jusqu'au grossissement.
	spacing: boolean,
	grown: boolean,
	growPending: number,
	-- L-601 (Features.BoxFitsItem) : hauteur (studs) que le colis grossi vise d'après l'objet qui en sort (plus grand côté
	-- à sa taille de révélation × New.BoxFit.Ratio) ; nil : coupé ou objet sans modèle, la taille d'avant.
	boxFit: number?,
	endT: number, -- temps depuis l'éclatement du déplacement au sol (L-504), < 0 : aucun
	endStage: number, -- 0 : rien encore, 1 : disparu, 2 : réapparu à sa place de fin
	endHold: CFrame?, -- où l'ouvreur reste jusqu'à sa disparition
	appliedScale: number,
	lid: PVInstance?,
	lidOffset: CFrame,
	tapes: { BasePart },
	anchor: BasePart,
	board: BillboardGui?,
	boardOffset: number,
	oddsLabel: TextLabel?,
	rarityLabel: TextLabel?,
	upgradeLabel: GuiObject?,
	oddsScale: UIScale?,
	odds: number, -- cote montrée
	oddsFrom: number,
	oddsTo: number,
	oddsT: number, -- avancement du défilement, < 0 : aucun
	luckShown: boolean, -- a462 (L-376) : BB_UnboxOdds.Odds montre la chance (« ×N LUCK »), pas la cote
	-- a523 (L-462) : gains des coups (plan.Hits) montrés, Impacts avant le coup final, Impacts des actions passées,
	-- a523 (L-442) : style du palier du compteur, rebond de la cote ; L-537 : temps depuis le dernier petit pop du
	-- compteur avec les gains des coups (< 0 : aucun).
	hitsShown: number,
	hitImpacts: number,
	hitOffset: number,
	tickPop: number,
	tierStyle: any,
	oddsPop: number,
	oddsTicks: number,
	-- L-567 point 2 (Features.UnboxCounterV2) : compteur v2. luckIcon : Odds.LuckIcon ; oddsHome : Position d'Odds de
	-- Clément ; montée continue de climbFrom à climbTo (chances montrées), climbP de 0 à 1 à climbRate par seconde, dès la
	-- première montée (climbOn) ; climbEnd : chance réelle d'arrivée (UnboxPlan.luckClimb) ; climbShown : dernière
	-- montrée (jamais en redescente) ; counterHidden : caché de l'éclatement à la révélation.
	counter: boolean,
	luckIcon: GuiObject?,
	oddsHome: UDim2?,
	climbOn: boolean,
	climbP: number,
	climbRate: number,
	climbTime: number,
	climbFrom: number,
	climbTo: number,
	climbEnd: number,
	climbShown: number,
	-- L-599 (Features.UnboxCounterSteps) : arrêts de la montée par paliers (UnboxPlan.counterStops) pour la montée de
	-- stepsFrom à stepsTo (refaits si elle change) ; stepsReached : arrêts déjà atteints (bulle à chaque nouvel arrêt).
	steps: { number }?,
	stepsFrom: number?,
	stepsTo: number?,
	stepsReached: number?,
	counterHidden: boolean,
	upgradeLeft: number,
	finalLeft: number, -- temps restant de la cote finale, après la révélation
	tier: string, -- rareté montrée
	index: number, -- action en cours
	mode: string, -- "Anim" ou "Fallback"
	track: AnimationTrack?,
	trackStopped: boolean,
	connections: { RBXScriptConnection },
	impacts: number,
	strong: boolean, -- moment fort de l'action passé
	tool: PVInstance?,
	toolOffset: CFrame,
	toolGrip: CFrame, -- a536 (L-508, Features.UnboxToolGrip) : Grip:Inverse() d'un TOOL_Unbox_* livré en Tool, sinon identity
	toolGripOn: boolean,
	mark: BillboardGui?,
	runFx: Instance?,
	runEvery: number,
	runLeft: number,
	react: string?,
	reactT: number,
	reactForce: number,
	junk: { Junk },
	junkIndex: number,
	timed: { Timed },
	silhouette: Model?,
	silhouetteIndex: number,
	silhouetteCount: number,
	-- L-600 (Features.UnboxSilhouettesPrevZone) : shadows : objets de la zone d'avant à défiler (Id, « 1 IN » montré ; nil :
	-- les silhouettes d'avant) ; silhouetteStep : durée d'une silhouette (nil : New.SilhouetteStep) ; oddsDirect : state.odds
	-- est déjà le nombre montré (pas d'échelle de la scène) ; oddsRollTime : durée d'un défilement (nil : New.OddsRoll).
	shadows: { { Id: string, Shown: number? } }?,
	silhouetteStep: number?,
	oddsDirect: boolean?,
	oddsRollTime: number?,
	silhouetteHome: CFrame,
	-- Cantin 06/12 (Features.UnboxItemRoll) : défilement d'objets. roll : son plan (UnboxPlan.roll), nil : les silhouettes ;
	-- rollIds, rollModels : l'objet de chaque entrée et sa copie (la dernière : l'objet gagné) ; rollIndex : entrée montrée
	-- (0 : aucune), sa copie est dans `silhouette` (même place et même pose que les silhouettes) ; rollSounds : sons des
	-- objets déjà passés, que la feinte coupe ; rollCut : coupés ; rollJolted : sursaut de l'objet de la feinte fait.
	roll: UnboxPlan.Roll?,
	rollIds: { string },
	rollModels: { Model },
	rollIndex: number,
	rollSounds: { Sound },
	rollCut: boolean,
	rollJolted: boolean,
	-- Cantin 09/12 (Features.UnboxRollOdds) : rollValues : cote montrée de chaque entrée (UnboxPlan.oddsText ; nil : sans
	-- cote, le défilement d'avant) ; rollLabel : son texte (BB_UnboxOdds.RollOdds ou le texte V0 du code).
	rollValues: { number }?,
	rollLabel: TextLabel?,
	-- L-755 point 1 (Features.UnboxOddsCountUp) : rollCount : cote du compteur à l'apparition de chaque entrée
	-- (UnboxPlan.countAnchors ; nil : la cote de chaque objet, comme avant) ; rollCountShown : le nombre écrit (jamais
	-- une baisse).
	rollCount: { number }?,
	rollCountShown: number,
	smoke: any?, -- Cantin 08/12 (Features.UnboxSmokeClear) : SmokeClear.Scene, avec le défilement seulement ; nil : comme avant
	spin: number,
	zoom: Pulse,
	edge: Pulse,
	edgeColor: Color3,
	edgeLabel: ImageLabel?,
	edgeScreen: ScreenGui?,
	edgeWasEnabled: boolean,
	baseFov: number?,
	seeThrough: { Instance }, -- pièces rendues transparentes devant la caméra
	ignored: { Instance }, -- pièces invisibles que la caméra traverse
	-- Cantin 10/12 (Features.UnboxHideShelves) : shelves : session de Reveal/HideShelves (ouvreur ; nil : coupé, la caméra
	-- d'avant) ; shelfSkip : meubles cachés ou à cacher, que les rayons de la caméra traversent (pendant Unbox.Clear).
	shelves: any?,
	shelfSkip: { Instance }?,
	-- Étiquette, contour, arêtes… du vrai colis, éteints tant que la scène dure (a421 : tout ce que muteRule connaît,
	-- valeur d'avant gardée et remise à la fin) ; shelfAdded : ce qui y arrive pendant la scène.
	muted: { [Instance]: Muted },
	shelfAdded: RBXScriptConnection?,
	recoilLeft: number,
	revealed: boolean,
	released: boolean,
	destroyed: boolean,
	-- Vague 75 (a259, L-261) : sons en cours.
	running: { [Sound]: string }, -- son à arrêter en fondu, et quand : « Impact », « End » (fin de l'action) ou « Gap »
	fading: { Fading },
	queue: { string }, -- sons de Start encore à jouer, l'un après l'autre
	queueLeft: number,
	queueStop: string?,
	topDone: boolean, -- son du marqueur Top joué pour l'action en cours
	smoked: boolean, -- Unbox_Smoke déjà joué une fois (la fumée est apparue)
	created: { Instance },
	-- a593 (L-553, L-573 point 2 ; Features.UnboxV5) : ouverture v5. chargeTime : durée de la charge (rareté gagnée) ;
	-- v5Track, v5Anim : piste ChargeBrace, ChargeHold ou Burst en cours (ouvreur) ; holdStarted : ChargeHold lancée ;
	-- burstT : temps depuis l'éclatement jusqu'à la fin de Burst et au recul (< 0 : aucun) ; lands : marqueurs Land reçus.
	v5: boolean,
	chargeTime: number,
	v5Track: AnimationTrack?,
	v5Anim: string?,
	holdStarted: boolean,
	burstT: number,
	backStepped: boolean,
	lands: number,
	-- L-725 (Features.UnboxOpenSequence) : séquence de Clément. seq : allumée pour cette scène (jamais la scène de
	-- crochetage, ni sans Unbox_Open) ; swellCount, swellGap : étapes de croissance du colis et leur écart (s) ;
	-- swellIndex : étapes déjà faites (phase « Swell », de l'Impact d'Unbox_Open à l'éclatement).
	seq: boolean,
	swellCount: number,
	swellGap: number,
	swellIndex: number,
	crate: Crate?, -- L-789 (ctx.Crate) : nil, la croissance de L-725 telle quelle
	noFloor: boolean?, -- L-896 (Features.UnboxChestV5) : sans plancher OPEN_BOX_HEIGHT ; nil ou false : comme avant
}

local Unbox = {}

-- Aides ------------------------------------------------------------------------------------------------------------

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

-- Copie locale inerte : sans script, sans tag, sans invite, ancrée, sans collision.
local function inert(root: Instance)
	for _, d in root:GetDescendants() do
		if d:IsA("LuaSourceContainer") or d:IsA("ProximityPrompt") or d:IsA("BillboardGui") then
			d:Destroy()
		end
	end
	local function untag(inst: Instance)
		pcall(function()
			for _, tag in CollectionService:GetTags(inst) do
				CollectionService:RemoveTag(inst, tag)
			end
		end)
	end
	untag(root)
	for _, d in root:GetDescendants() do
		untag(d)
	end
	for _, part in partsOf(root) do
		part.Anchored = true
		part.CanCollide = false
		part.CanQuery = false
		part.CanTouch = false
		part.LocalTransparencyModifier = 0
	end
end

local function asModel(inst: Instance): Model
	if inst:IsA("Model") then
		return inst
	end
	local wrapper = Instance.new("Model")
	inst.Parent = wrapper
	if inst:IsA("BasePart") then
		wrapper.PrimaryPart = inst
	end
	return wrapper
end

local function block(size: Vector3, color: Color3): Model
	local model = Instance.new("Model")
	local root = Instance.new("Part")
	root.Name = "Root"
	root.Size = size
	root.CFrame = CFrame.new(0, size.Y / 2, 0)
	root.PivotOffset = CFrame.new(0, -size.Y / 2, 0)
	root.Color = color
	root.Material = Enum.Material.SmoothPlastic
	root.Anchored = true
	root.Parent = model
	model.PrimaryPart = root
	return model
end

local function extents(model: Model): Vector3
	local ok, size = pcall(function()
		return model:GetExtentsSize()
	end)
	if ok and typeof(size) == "Vector3" and (size :: Vector3).Y > 0 then
		return size :: Vector3
	end
	return Vector3.new(2, 1.6, 2)
end

local function scaleOf(model: Model): number
	local ok, scale = pcall(function()
		return model:GetScale()
	end)
	return if ok and type(scale) == "number" and scale > 0 then scale else 1
end

local function scaleTo(model: Model, scale: number)
	pcall(function()
		model:ScaleTo(math.max(scale, 0.01))
	end)
end

local function walk(path: { string }): Instance?
	local current: Instance? = ReplicatedStorage
	for _, segment in path do
		current = if current then current:FindFirstChild(segment) else nil
	end
	return current
end

local function rarityOf(id: string): Rarities.Rarity?
	return Rarities.ById[id]
end

local function colorOf(id: string): Color3
	local rarity = rarityOf(id)
	return if rarity then rarity.Color else WHITE
end

local function rankOf(id: string): number
	local rarity = rarityOf(id)
	return if rarity then math.max(rarity.Order - 1, 0) else 0
end

local function characterOf(state: State): Model?
	local player = state.ctx.Player
	return if player then player.Character else nil
end

local function rootOf(state: State): BasePart?
	local character = characterOf(state)
	local root = if character then character:FindFirstChild("HumanoidRootPart") else nil
	return if root and root:IsA("BasePart") then root else nil
end

-- Son de la scène : 2D chez l'ouvreur, sur l'ancre du colis chez un spectateur ; absent = muet. Rend la copie jouée.
local function sound(state: State, name: string?, pitch: number?): Sound?
	if name == nil then
		return nil
	end
	local template = MarkerSounds.find(name)
	if template == nil then
		return nil
	end
	local ok, played = pcall(MarkerSounds.playSound, template, if state.ctx.Opener then nil else state.anchor)
	if not ok or typeof(played) ~= "Instance" then
		return nil
	end
	if pitch then
		-- Lot A, F-019 (Features.UnboxSoundScale / UnboxSoundScaleDev, lu à chaque son) : hauteur d'un son de la scène
		-- (silhouettes, objets jetés, tremblement) multipliée par celle posée sur le son par Clément (L-386) au lieu de la
		-- remplacer. Coupé : réécrite, comme avant. La montée de +6 % par silhouette reste une V0 (question à Clément).
		local scaled = featureOn("UnboxSoundScale")
		pcall(function()
			if scaled then
				-- Lot A, F-019 (L-386 : la hauteur posée par Clément sur le son compte) : multipliée, pas réécrite.
				(played :: any).PlaybackSpeed = (played :: any).PlaybackSpeed * pitch
			else
				(played :: any).PlaybackSpeed = pitch
			end
		end)
	end
	return played :: Sound
end

-- Vague 75 (a259, L-261) : sons lancés, arrêtés en fondu, joués l'un après l'autre ----------------------------------

-- Joue `name` ; `stop` : il sera arrêté en fondu à ce moment (« Impact », « End », « Gap »).
local function startSound(state: State, name: string, stop: string?): Sound?
	local played = sound(state, name)
	if played and stop then
		state.running[played] = stop
	end
	return played
end

-- Arrête en fondu (SOUNDS.StopFade) les sons lancés pour `when` (nil : tous) ; les sons de Start pas encore joués aussi.
local function stopSounds(state: State, when: string?)
	for played, stop in state.running do
		if when == nil or stop == when then
			state.running[played] = nil
			local ok, volume = pcall(function(): number
				return played.Volume
			end)
			table.insert(state.fading, { sound = played, left = SOUNDS.StopFade, volume = if ok then volume else 0 })
		end
	end
	if when == nil or state.queueStop == when then
		table.clear(state.queue)
	end
end

-- Durée (s) d'un son joué, au plus ChainMax ; inconnue : 0.
local function lengthOf(played: Sound?): number
	if played == nil then
		return 0
	end
	local ok, length = pcall(function(): number
		local any: any = played
		local speed = any.PlaybackSpeed
		return any.TimeLength / (if type(speed) == "number" and speed > 0.01 then speed else 1)
	end)
	return if ok and type(length) == "number" and length > 0 then math.min(length, SOUNDS.ChainMax) else 0
end

-- PlaybackSpeed au hasard (objets jetés, L-261).
local function junkPitch(): number
	local range = SOUNDS.JunkPitch
	return range[1] + math.random() * (range[2] - range[1])
end

-- Chaque image : le son de Start suivant, et les fondus.
local function stepSounds(state: State, dt: number)
	if #state.queue > 0 then
		state.queueLeft -= dt
		if state.queueLeft <= 0 then
			local name = table.remove(state.queue, 1) :: string
			state.queueLeft = lengthOf(startSound(state, name, state.queueStop))
		end
	end
	for index = #state.fading, 1, -1 do
		local fade = state.fading[index]
		fade.left -= dt
		local played = fade.sound
		if fade.left <= 0 then
			table.remove(state.fading, index)
			pcall(function()
				played:Stop()
				played:Destroy()
			end)
		else
			local volume = fade.volume * fade.left / math.max(SOUNDS.StopFade, 1e-3)
			pcall(function()
				played.Volume = volume
			end)
		end
	end
end

-- Coupe tout d'un coup (fin de la scène).
local function killSounds(state: State)
	stopSounds(state, nil)
	for _, fade in state.fading do
		local played = fade.sound
		pcall(function()
			played:Stop()
			played:Destroy()
		end)
	end
	table.clear(state.fading)
end

local function raycast(origin: Vector3, direction: Vector3, exclude: { Instance }, respectCollide: boolean): RaycastResult?
	local ok, result = pcall(function(): RaycastResult?
		local params = RaycastParams.new()
		params.FilterType = Enum.RaycastFilterType.Exclude
		params.FilterDescendantsInstances = exclude
		params.RespectCanCollide = respectCollide
		return Workspace:Raycast(origin, direction, params)
	end)
	return if ok then result else nil
end

local function excluded(state: State?, ctx: Context): { Instance }
	local list: { Instance } = { ctx.Folder }
	if ctx.ShelfBox then
		table.insert(list, ctx.ShelfBox)
	end
	for _, player in Players:GetPlayers() do
		local character = player.Character
		if character then
			table.insert(list, character)
		end
	end
	if state then
		for _, inst in state.seeThrough do
			table.insert(list, inst)
		end
		for _, inst in state.ignored do
			table.insert(list, inst)
		end
		local skip = state.shelfSkip -- Cantin 10/12 (UnboxHideShelves) : pendant Unbox.Clear seulement ; nil : comme avant
		if skip then
			for _, inst in skip do
				table.insert(list, inst)
			end
		end
	end
	return list
end

-- Effets -----------------------------------------------------------------------------------------------------------

local function emitAll(root: Instance, color: Color3?)
	for _, d in root:GetDescendants() do
		if d:IsA("ParticleEmitter") then
			if color and d:GetAttribute("RarityColor") then
				d.Color = ColorSequence.new(color)
			end
			local count = d:GetAttribute("EmitCount")
			d:Emit(if type(count) == "number" then count else New.FxEmit)
		end
	end
end

-- Copie d'un effet de Assets/FX posée au pied `foot` (ses Attachments FxTopAttachments au point `top`), comme
-- FX_ShelfReveal : émetteurs à Rate 0 lancés une fois (attribut EmitCount), RarityColor = couleur de la rareté,
-- détruite après son attribut Duration. `emit` faux : rien n'est lancé (effet rythmé par EmitEvery).
local function spawnFx(state: State, name: string?, foot: CFrame, top: Vector3?, color: Color3?, emit: boolean): Instance?
	if name == nil or state.ctx.LowEnd then
		return nil
	end
	local assets = ReplicatedStorage:FindFirstChild("Assets")
	local folder = if assets then assets:FindFirstChild("FX") else nil
	local template = if folder then folder:FindFirstChild(name, true) else nil
	if template == nil or not template:IsA("PVInstance") then
		return nil
	end
	local copy = template:Clone()
	inert(copy)
	copy:PivotTo(foot)
	copy.Parent = state.ctx.Folder
	if top then
		for _, d in copy:GetDescendants() do
			if d:IsA("Attachment") and table.find(New.FxTopAttachments, d.Name) then
				local parent = d.Parent
				if parent and parent:IsA("BasePart") then
					d.Position = parent.CFrame:PointToObjectSpace(top)
				else
					d.WorldPosition = top
				end
			end
		end
	end
	if state.smoke then
		SmokeClear.shape(state.smoke, name, copy, foot.Position) -- Cantin 08/12 : fumée de l'éclatement, puis sur les côtés
	end
	if emit then
		emitAll(copy, color)
	end
	local life = copy:GetAttribute("Duration")
	table.insert(state.timed, { inst = copy, left = if type(life) == "number" and life > 0 then life else New.FxLife })
	return copy
end

-- L-706 (Features.UnboxRevealGrow) : moment de la révélation « façon œuf » transmis à RevealController (ctx.Vfx) ; une
-- erreur là-bas n'arrête jamais l'ouverture.
local function vfx(state: State, moment: string, rarity: string)
	local hook = state.ctx.Vfx
	if hook then
		local ok, err: any = pcall(function(): any
			return (hook :: any)(moment, rarity)
		end)
		if not ok then
			warn(`[Unbox] révélation L-706 ({moment}) : {err}`)
		end
	end
end

-- L-789 (ctx.Crate) : appel de la montée sur le colis transmis à RevealController ; une erreur là-bas n'arrête jamais
-- l'ouverture.
local crateWarned: { [string]: boolean } = {}
local function crateHook(state: State, name: string, ...: any)
	local hooks: any = state.ctx.Crate
	local fn = if state.crate and hooks then hooks[name] else nil
	if type(fn) ~= "function" then
		return
	end
	local ok, err = pcall(fn, ...)
	if not ok and not crateWarned[name] then
		crateWarned[name] = true
		warn(`[Unbox] montée sur le colis L-789 ({name}) : {err}`)
	end
end

-- Vague 75 (L-261) : l'effet `name` fait-il de la fumée (un émetteur SOUNDS.SmokeEmitter, L-254) ? Lu sur le modèle,
-- aussi en LowEnd où l'effet n'est pas posé.
local function fxHasSmoke(name: string?): boolean
	if name == nil then
		return false
	end
	local assets = ReplicatedStorage:FindFirstChild("Assets")
	local folder = if assets then assets:FindFirstChild("FX") else nil
	local template = if folder then folder:FindFirstChild(name, true) else nil
	return template ~= nil and template:FindFirstChild(SOUNDS.SmokeEmitter, true) ~= nil
end

local function pulse(p: Pulse, target: number, hold: number)
	p.target = math.max(target, 0)
	p.hold = hold
end

local function stepPulse(p: Pulse, dt: number, rise: number, fall: number)
	if p.hold > 0 then
		p.hold -= dt
		p.value += (p.target - p.value) * math.min(1, dt / math.max(rise, 1e-3))
	else
		p.value += (0 - p.value) * math.min(1, dt / math.max(fall, 1e-3))
	end
end

-- Zoom et fondu des bords à la couleur de `rarity` (ouvreur seul). `reveal` : les valeurs de la révélation.
local function flash(state: State, rarity: string, reveal: boolean)
	if not state.ctx.Opener then
		return
	end
	local amount = (if reveal then New.ZoomReveal else New.ZoomStep) * (1 + New.ZoomRank * rankOf(rarity))
	pulse(state.zoom, math.min(amount, New.ZoomMax), New.ZoomIn + New.ZoomHold)
	pulse(state.edge, 1 - (if reveal then New.EdgeReveal else New.EdgeStep), New.EdgeIn + New.EdgeHold)
	state.edgeColor = colorOf(rarity)
end

-- Colis ------------------------------------------------------------------------------------------------------------

local function boxTop(state: State): Vector3
	local scale = state.tierScale
	local pivot = if state.phase == "Intro" then state.home:Lerp(state.floor, math.clamp(state.t / New.Intro, 0, 1)) else state.floor
	return pivot.Position + UP * (state.boxHeight * scale)
end

local function reactNow(state: State, kind: string, force: number)
	state.react = kind
	state.reactT = 0
	state.reactForce = force
end

local function poseBox(state: State, dt: number)
	local box = state.box
	if box == nil then
		return
	end
	local pivot = state.floor
	if state.phase == "Intro" then
		local f = math.clamp(state.t / New.Intro, 0, 1)
		local eased = (1 - math.cos(math.pi * f)) / 2
		pivot = state.home:Lerp(state.floor, eased) + UP * (New.BoxHop * math.sin(math.pi * f))
	end
	local offset = Vector3.zero
	local tilt, yaw, squash, lidUp = 0, 0, 0, 0
	local kind = state.react
	if kind then
		state.reactT += dt
		local duration = if kind == "Push" then REACT.Time * 2 else REACT.Time
		local f = state.reactT / duration
		if f >= 1 then
			state.react = nil
		else
			local wave = math.sin(math.pi * f) * state.reactForce
			if kind == "Jump" then
				offset = UP * (REACT.Jump * wave)
			elseif kind == "Tilt" then
				tilt = REACT.Tilt * wave
			elseif kind == "Squash" then
				squash = REACT.Squash * wave
			elseif kind == "Stomp" then
				-- Vague 74 (L-258) : sous les pieds, le colis s'écrase puis saute.
				if f < 0.5 then
					squash = REACT.Squash * math.sin(2 * math.pi * f) * state.reactForce
				else
					offset = UP * (REACT.Jump * math.sin(2 * math.pi * (f - 0.5)) * state.reactForce)
				end
			elseif kind == "Spin" then
				yaw = REACT.Spin * wave
			elseif kind == "Slide" then
				offset = -state.side * (REACT.Slide * wave)
			elseif kind == "Push" then
				offset = -state.side * (REACT.Push * wave)
			elseif kind == "Lid" then
				lidUp = wave
				offset = UP * (REACT.Jump * 0.4 * wave)
			end
		end
	end
	if state.phase == "Gap" then
		local amplitude = REACT.Tremble + REACT.TrembleStep * state.index
		offset += Vector3.new((math.random() - 0.5) * 2 * amplitude, 0, (math.random() - 0.5) * 2 * amplitude)
	elseif state.phase == "Charge" then
		-- a593 (ouverture v5) : pendant la charge, le colis tremble de plus en plus (comme entre deux actions, × k).
		local k = if state.chargeTime > 0 then math.clamp(state.t / state.chargeTime, 0, 1) else 1
		local amplitude = (REACT.Tremble + REACT.TrembleStep * state.index) * k
		offset += Vector3.new((math.random() - 0.5) * 2 * amplitude, 0, (math.random() - 0.5) * 2 * amplitude)
	elseif state.phase == "Swell" then
		-- L-725 : pendant sa croissance, le colis s'excite : il tremble de plus en plus (comme la charge v5, un pas par étape).
		local window = state.swellCount * state.swellGap
		local k = if window > 0 then math.clamp(state.t / window, 0, 1) else 1
		local amplitude = (REACT.Tremble + REACT.TrembleStep * state.swellIndex) * k
		offset += Vector3.new((math.random() - 0.5) * 2 * amplitude, 0, (math.random() - 0.5) * 2 * amplitude)
	end
	local scale = state.boxScale0 * state.tierScale * (1 - squash)
	crateHook(state, "Restore") -- L-789 : la forme d'origine avant ScaleTo / PivotTo (le ressort ne se cumule pas)
	if math.abs(scale - state.appliedScale) > 1e-3 then
		state.appliedScale = scale
		scaleTo(box, scale)
	end
	local frame = (pivot + offset) * CFrame.Angles(tilt, yaw, 0)
	pcall(function()
		box:PivotTo(frame)
	end)
	local lid = state.lid
	if lid and lid.Parent ~= nil then
		local ratio = scale / state.boxScale0
		local rest = CFrame.new(state.lidOffset.Position * ratio) * state.lidOffset.Rotation
		pcall(function()
			lid:PivotTo(frame * rest * CFrame.new(0, REACT.LidLift * lidUp, 0) * CFrame.Angles(REACT.LidTilt * lidUp, 0, 0))
		end)
	end
	local crate = state.crate
	if crate and state.phase == "Swell" then
		-- L-789 : ressort, écrasement et vibration de la montée du poids, blanchiment (ctx.Crate.Pose).
		local window = crate.window
		crateHook(state, "Pose", box, state.tierScale, if window > 0 then math.clamp(state.t / window, 0, 1) else 1)
	end
	state.anchor.CFrame = CFrame.new(pivot.Position + UP * math.max(state.boxHeight * state.tierScale - New.OddsBelowTop, 0))
end

-- a462 (L-356 Q4, UnboxPlan.boxClimbs) : modèle BOX_<Rareté> de Clément (ReplicatedStorage/Assets), ou nil.
local BOX_PREFIX = "BOX_" -- Contract/Models.Box.Prefix
local function boxTemplate(rarity: string, zone: any?): Instance?
	local assets = ReplicatedStorage:FindFirstChild("Assets")
	if assets == nil then
		return nil
	end
	return (BoxModel.Pick(assets, zone, rarity)) -- L-758 : modèle de la zone s'il existe, sinon BOX_<Rareté>
end

-- L-758 : zone du modèle du colis du rayon (attribut posé par le serveur) ; nil sans colis de rayon ou sans modèle de zone.
local function boxZoneOf(ctx: any): any
	local shelf = ctx.ShelfBox
	return if shelf then shelf:GetAttribute(BoxModel.ZoneAttribute) else nil
end

-- Lot A, F-023 (Features.UnboxBoxScaleFloor / UnboxBoxScaleFloorDev, lu au début de chaque ouverture ; L-896 : « la taille
-- vient des modèles, pas du code ») : un colis mis à l'échelle de sa rareté par Clément (attribut BoxScale posé par
-- tools/clement/box001_tailles_rarete.luau, sur le colis du rayon ou son modèle) garde sa taille : pas de plancher
-- OPEN_BOX_HEIGHT, même sans UnboxChestV5. Coupé, ou colis sans BoxScale : comme avant.
local function scaledByModel(ctx: any): boolean
	if OPEN_BOX_HEIGHT == nil or not featureOn("UnboxBoxScaleFloor") then
		return false
	end
	local ok, found = pcall(function(): boolean
		local shelf = ctx.ShelfBox
		if shelf and shelf:GetAttribute("BoxScale") ~= nil then
			return true
		end
		local plan = ctx.Plan
		local first = if plan and plan.Steps then plan.Steps[1] else nil
		local template = if first then boxTemplate(first.Rarity, boxZoneOf(ctx)) else nil
		return template ~= nil and template:GetAttribute("BoxScale") ~= nil
	end)
	return ok and found == true
end
Unbox.ScaledByModel = scaledByModel -- bancs

local function copyOf(source: Instance?): Model?
	if source and (source:IsA("Model") or source:IsA("BasePart")) then
		local ok, copy = pcall(function()
			return source:Clone()
		end)
		if ok and copy then
			return asModel(copy)
		end
	end
	return nil
end

-- Prend `model` comme colis montré. `height` : sa hauteur à la taille de départ (le modèle est mis à l'échelle pour
-- l'avoir) ; nil : sa propre hauteur.
local function adoptBox(state: State, model: Model, height: number?)
	inert(model)
	model.Name = "UnboxBox"
	if height and height > 0 then
		local natural = extents(model).Y
		if natural > 0 then
			scaleTo(model, scaleOf(model) * height / natural)
		end
	end
	state.box = model
	state.boxScale0 = scaleOf(model)
	state.appliedScale = state.boxScale0
	state.boxHeight = if height and height > 0 then height else extents(model).Y
	state.lid = nil
	state.lidOffset = CFrame.identity
	table.clear(state.tapes)
	local lid = model:FindFirstChild("Lid", true)
	if lid and lid:IsA("PVInstance") then
		state.lid = lid
		state.lidOffset = model:GetPivot():ToObjectSpace(lid:GetPivot())
	end
	for _, part in partsOf(model) do
		if table.find(New.TapeNames, part.Name) then
			table.insert(state.tapes, part)
		end
	end
	model.Parent = state.ctx.Folder
	table.insert(state.created, model)
end

local function buildBox(state: State)
	local ctx = state.ctx
	local box = copyOf(ctx.ShelfBox)
	-- a462 : sans colis de rayon (caisse exclusive, colis offert), le modèle BOX_ de la rareté montrée au départ.
	if box == nil and UnboxPlan.boxClimbs() then
		box = copyOf(boxTemplate(ctx.Plan.Steps[1].Rarity, boxZoneOf(ctx)))
	end
	-- a491 (L-429 point 2) : trophées plus gros allumés : le colis montré a OPEN_BOX_HEIGHT de haut (swapBox garde cette
	-- hauteur, UpgradeGrow s'y ajoute) ; le vrai colis du rayon, caché en local, ne change pas.
	-- a536 (L-502) : espacement v2 : le colis garde la taille de son modèle jusqu'au grossissement (growTarget).
	-- L-772 (Clément 12/12 : colis agrandis, 2,1 à 3,5 studs de haut) : jamais plus petit que son modèle (OPEN_BOX_HEIGHT
	-- est un minimum : un colis déjà plus haut garde sa hauteur mesurée).
	if state.grown then
		local shown = box or block(Vector3.new(2, 1.6, 2), KRAFT)
		local height = if state.noFloor then nil else OPEN_BOX_HEIGHT -- L-896
		adoptBox(state, shown, if height then math.max(height, extents(shown).Y) else nil)
	else
		adoptBox(state, box or block(Vector3.new(2, 1.6, 2), KRAFT), nil)
	end
end

-- a536 (L-502) : tierScale du colis grossi : OPEN_BOX_HEIGHT (ou sa hauteur) × UpgradeGrow par amélioration passée.
-- L-601 (Features.BoxFitsItem) : la hauteur visée suit l'objet (boxFit), jamais au-dessus de celle d'avant ni sous la
-- taille du colis du rayon (un petit objet : le colis ne grossit pas, un gros : comme avant).
local function growTarget(state: State): number
	local crate = state.crate
	if crate then
		return crate.target -- L-789 : en proportion de l'objet qu'il contient (UnboxPlan.crateTarget)
	end
	local height = if state.noFloor then nil else OPEN_BOX_HEIGHT -- L-896
	-- L-772 : un colis agrandi plus haut que OPEN_BOX_HEIGHT ne rapetisse pas en grossissant (avant : 3 / 3,5 = ×0,86).
	local base = if height and state.boxHeight > 0 then math.max(height / state.boxHeight, 1) else 1
	local target = base * state.growPending
	local fit = state.boxFit
	if fit and state.boxHeight > 0 then
		target = math.min(target, math.max(fit / state.boxHeight, math.min(1, target)))
	end
	return target
end

-- a536 (L-502) : le colis grossit de 1 à growTarget (× GrowBounce au plus fort, f de 0 à 1 puis g de 0 à 1 : retour).
local function setGrow(state: State, f: number, g: number)
	local target = growTarget(state)
	local bounce = math.max(New.GrowBounce, 1)
	local function ease(x: number): number
		local c = math.clamp(x, 0, 1)
		return (1 - math.cos(math.pi * c)) / 2
	end
	local peak = target * bounce
	state.tierScale = if g <= 0 then 1 + (peak - 1) * ease(f) else peak + (target - peak) * ease(g)
end

local function finishGrow(state: State)
	if state.grown then
		return
	end
	state.tierScale = growTarget(state)
	state.growPending = 1
	state.grown = true
end

-- a536 (L-502) : chaque image, avant la dernière action : pendant la téléportation qui la précède, de Vanish à Appear
-- (le perso est dans le nuage), puis le rebond revient jusqu'à Teleport ; sans téléportation, pendant la pause ; une
-- seule action sans téléportation : pendant l'Intro. startAction(dernière) le finit au plus tard.
local function stepGrow(state: State)
	if state.grown or state.seq then
		return -- L-725 : la séquence fait grandir le colis par étapes (stepSwell)
	end
	local last = #state.moves
	local speed = math.max(New.ActionSpeed, 0.1)
	if state.phase == "Gap" and state.index + 1 == last then
		if state.teleport then
			local places = New.Places
			local a, b, c = places.Vanish / speed, places.Appear / speed, places.Teleport / speed
			if state.t < b then
				setGrow(state, (state.t - a) / math.max(b - a, 1e-3), 0)
			else
				setGrow(state, 1, (state.t - b) / math.max(c - b, 1e-3))
			end
		else
			setGrow(state, state.t / math.max(UnboxPlan.transition(false), 1e-3), 0)
		end
	elseif state.phase == "Intro" and last == 1 and not state.moves[1].Teleport then
		setGrow(state, state.t / math.max(New.Intro, 1e-3), 0)
	end
end

-- a462 (L-356 Q4) : la rareté montrée change : le colis prend le modèle BOX_<Rareté>, à la même hauteur de départ (la
-- croissance UpgradeGrow continue de s'appliquer). false sans modèle ou coupé : le scotch est recoloré, comme avant.
local function swapBox(state: State, rarity: string): boolean
	if not UnboxPlan.boxClimbs() then
		return false
	end
	local copy = copyOf(boxTemplate(rarity, boxZoneOf(state.ctx)))
	local old = state.box
	if copy == nil or old == nil then
		if copy then
			copy:Destroy()
		end
		return false
	end
	-- a536 (L-502) : avant le grossissement (espacement v2), chaque BOX_ garde sa propre taille.
	local height = if state.grown then state.boxHeight else nil
	state.box = nil
	old:Destroy()
	adoptBox(state, copy, height)
	return true
end

local function dropBox(state: State)
	local box = state.box
	if box then
		state.box = nil
		box:Destroy()
	end
end

-- Billboards -------------------------------------------------------------------------------------------------------

local function billboard(name: string): BillboardGui?
	local folder = walk(UI.BillboardFolder)
	local found = if folder then folder:FindFirstChild(name) else nil
	if found and found:IsA("BillboardGui") then
		return found:Clone()
	end
	return nil
end

local function v0Board(): BillboardGui
	local board = Instance.new("BillboardGui")
	board.Size = UDim2.fromScale(6, 2.6)
	board.StudsOffsetWorldSpace = Vector3.new(0, 2.3, 0)
	board.AlwaysOnTop = true
	board.LightInfluence = 0
	for index, name in { "Upgrade", "Odds", "Rarity" } do
		local label = Instance.new("TextLabel")
		label.Name = name
		label.BackgroundTransparency = 1
		label.Size = UDim2.fromScale(1, if name == "Odds" then 0.45 else 0.27)
		label.Position = UDim2.fromScale(0, if index == 1 then 0 elseif index == 2 then 0.27 else 0.72)
		label.TextScaled = true
		label.Font = Enum.Font.GothamBlack
		label.TextColor3 = WHITE
		label.TextStrokeTransparency = 0
		label.Text = if name == "Upgrade" then "UPGRADE!" else ""
		label.Parent = board
	end
	return board
end

local function label(root: Instance, name: string): TextLabel?
	local found = Find.path(root, name)
	return if found and found:IsA("TextLabel") then found else nil
end

local function popScale(parent: Instance): UIScale
	local existing = parent:FindFirstChild("UnboxPop")
	if existing and existing:IsA("UIScale") then
		return existing
	end
	local scale = Instance.new("UIScale")
	scale.Name = "UnboxPop"
	scale.Parent = parent
	return scale
end

local function showRarity(state: State, rarity: string)
	local text = state.rarityLabel
	local info = rarityOf(rarity)
	if text then
		text.Visible = true
		text.Text = if info then info.DisplayNameUpper else string.upper(rarity)
		text.TextColor3 = colorOf(rarity)
	end
end

-- L-912 (Cantin 15/12 : gain « artificiellement, juste visuel ») : luck montrée pour la vraie luck `value` par la scène
-- de crochetage à l'échelle d'une zone : la luck de la base dans la zone + le gain en unités de la zone, en montants ronds
-- (Shared/Lockpick.OpenShown : zone 4, ×1M → 2.5M → 4M…), jamais au-dessus de la luck montrée de la vraie luck. La
-- cinématique qui suit (ctx.Resume) et une scène sans échelle : UnboxPlan.pickLuckShown (la vraie luck), comme avant.
local function pickShown(state: State, value: number): number
	local pick, scale = state.ctx.Pick, state.ctx.Scale
	if pick ~= nil and scale ~= nil then
		local module = Shared:FindFirstChild("Lockpick")
		local okRule, rule = false, nil
		if module then
			okRule, rule = pcall(require, module :: any)
		end
		local shown = if okRule and type(rule) == "table" then (rule :: any).OpenShown(pick.Luck, value, scale.Zone) else nil
		if type(shown) == "number" then
			return shown
		end
	end
	return UnboxPlan.pickLuckShown(value, scale)
end

-- L-567 : la chance montrée pour la chance réelle `value` de la montée (le calcul de showOdds, sans rien écrire).
local function luckShownOf(state: State, value: number): number
	-- L-604 (Features.LockpickOnOpen) : scène de crochetage (ctx.Pick) ou cinématique qui la suit (ctx.Resume) : le
	-- compteur montre la vraie luck de l'ouverture (UnboxPlan.pickLuckShown : telle quelle, ou à l'échelle de la zone ;
	-- L-912 : pendant la série, pickShown).
	if state.ctx.Pick ~= nil or state.ctx.Resume ~= nil then
		return pickShown(state, value)
	end
	local plan = state.ctx.Plan
	local luck = plan.Luck or 1
	local shown = if plan.Hits ~= nil or ShelfLogic == nil
		then value
		else ShelfLogic.displayLuck(value, luck, ShelfLogic.finalLuck(luck, 0, state.ctx.Id .. "|" .. state.ctx.ItemId))
	if state.ctx.Scale ~= nil then
		shown = UnboxPlan.scaledLuck(plan, value, state.ctx.Scale)
	end
	return shown
end

-- `display` (L-567, compteur v2) : la chance montrée en ce moment par la montée continue, à la place du calcul.
local function showOdds(state: State, value: number, display: number?)
	state.odds = value
	local text = state.oddsLabel
	if text then
		local plan = state.ctx.Plan
		local luck = plan.Luck or 1
		if state.luckShown then
			-- a523 (L-462) : avec les gains des coups, base × (1 + gains montrés), sans décalage d'affichage (a494) ;
			-- a526 : visuel, le tirage garde la chance de base (Cantin 28/11) ; la cote (1 IN N) reste la vraie.
			local shown = if display ~= nil
				then display
				elseif plan.Hits ~= nil or ShelfLogic == nil then value
				else ShelfLogic.displayLuck(value, luck, ShelfLogic.finalLuck(luck, 0, state.ctx.Id .. "|" .. state.ctx.ItemId))
			if state.ctx.Scale ~= nil and display == nil then
				-- L-538 (variante B) : à l'échelle de la zone, du bas de la zone à la luck finale (visuel seulement).
				shown = UnboxPlan.scaledLuck(plan, value, state.ctx.Scale)
			end
			if display == nil and (state.ctx.Pick ~= nil or state.ctx.Resume ~= nil) then
				shown = pickShown(state, value) -- L-604 : la vraie luck, base + crochetage (L-912 : gain rond pendant la série)
			end
			text.Text = UnboxPlan.luckText(shown)
			if state.tierStyle then
				LuckTierStyle.Set(state.tierStyle, shown) -- a523 (L-442) : palier de la chance affichée
			end
		elseif state.oddsDirect then
			text.Text = UnboxPlan.oddsText(value) -- L-600 : défilé de la zone d'avant, le nombre montré tel quel
		else
			-- L-538 : sans échelle (ctx.Scale nil : caisse exclusive, roue, cadeaux, interrupteur coupé), la vraie cote.
			text.Text = UnboxPlan.oddsText(UnboxPlan.scaledOdds(plan, value, state.ctx.Scale))
		end
	end
end

-- La cote défile (stepOdds) de celle montrée jusqu'à `target`, jamais plus bas.
local function rollOdds(state: State, target: number)
	state.oddsFrom = math.max(state.odds, 1)
	state.oddsTo = math.max(target, state.odds)
	state.oddsT = 0
	state.oddsTicks = 0
end

-- L-567 (compteur v2) : une montée de la chance (Impact, moment fort) ne fait plus défiler ses chiffres : la montée
-- continue (stepCounter) part à la première, et finit au plus tard OddsRoll s après celle qui atteint l'arrivée ; le tic
-- Unbox_OddsTick suit les coups, un par montée (jamais à chaque image).
local function climbTo(state: State, target: number)
	state.odds = target
	if target > state.climbEnd then
		-- Une animation qui a d'autres Impacts que la Config : l'arrivée monte avec, jamais en redescente.
		state.climbEnd = target
		state.climbTo = luckShownOf(state, target)
	end
	if not state.climbOn then
		state.climbOn = true
		state.climbP = 0
		state.climbRate = 1 / math.max(state.climbTime, New.OddsRoll, 1e-3)
	end
	-- a593 (ouverture v5) : pas d'arrivée hâtée au dernier coup, la montée finit avec la charge (stepCharge).
	if target >= state.climbEnd - 1e-9 and not state.v5 then
		state.climbRate = math.max(state.climbRate, (1 - state.climbP) / math.max(New.OddsRoll, 1e-3))
	end
	if state.ctx.Opener then
		state.oddsTicks += 1
		sound(state, New.OddsTickSound, if New.OddsTickPitch ~= 0 then 1 + New.OddsTickPitch * state.oddsTicks else nil)
	end
end

-- a462 (L-376) : la chance défile comme la cote, seulement si elle monte et se voit (×1 tout du long, ou caisse sans
-- chance : ni défilement ni tics).
local function rollLuck(state: State, target: number)
	if state.ctx.Pick ~= nil or state.ctx.Resume ~= nil then
		return -- L-604 : la luck ne monte qu'avec le crochetage (Unbox.SetPickLuck, luck finale du plan), jamais par coup
	end
	local text = state.oddsLabel
	if target > state.odds + 1e-6 and text ~= nil and text.Visible then
		if state.counter then
			climbTo(state, target) -- L-567
			return
		end
		rollOdds(state, target)
	end
end

-- L-604 (Features.LockpickOnOpen) : scène de crochetage (ctx.Pick) et cinématique qui la suit (ctx.Resume). Le compteur
-- montre la vraie luck de l'ouverture : il défile de celle qu'il montre jusqu'à `value` (jamais vers le bas), en OddsRoll s,
-- avec les tics et la bulle d'une montée de cote (stepOdds). La montée du compteur v2 (stepCounter), qui suit les coups,
-- n'a rien à faire ici : ses bornes sont posées sur l'arrivée (rien à monter, ni pendant la charge v5).
local function pickRoll(state: State, value: number)
	local target = math.max(value, state.odds)
	local shown = pickShown(state, target) -- L-912
	state.climbOn = false
	state.climbP = 0
	state.climbFrom, state.climbTo, state.climbShown, state.climbEnd = shown, shown, shown, target
	local text = state.oddsLabel
	local pick = state.ctx.Pick
	if text == nil or not state.luckShown or not text.Visible or (pick ~= nil and pick.Rise ~= nil) then
		state.odds = target -- pas de compteur, ou sa montée de départ court encore (pickRise) : elle ira jusque-là
		return
	end
	if target > state.odds + 1e-6 then
		rollOdds(state, target)
	else
		showOdds(state, target)
	end
end

-- L-604 : scène de crochetage à l'échelle d'une zone (ctx.Scale ; ZoneLuckScale). Règle de Cantin du 29/11 (« on voit
-- tout de suite ×100 ») : la luck montrée part toujours de ×1 ; elle monte à celle de la zone pour la luck de l'ouverture
-- en Intro + OddsRoll s (vite puis lentement), puis le compteur suit pickRoll. ctx.Pick.Rise : secondes écoulées de cette
-- montée de départ (nil : finie, ou pas d'échelle).
local function pickRise(state: State, dt: number)
	local pick = state.ctx.Pick
	if pick == nil or pick.Rise == nil then
		return
	end
	local elapsed = pick.Rise + dt
	local f = math.clamp(elapsed / math.max(New.Intro + New.OddsRoll, 1e-3), 0, 1)
	if f >= 1 or not state.luckShown then
		pick.Rise = nil
		if state.luckShown then
			showOdds(state, state.odds)
		end
		return
	end
	pick.Rise = elapsed
	local final = math.max(pickShown(state, state.odds), 1) -- L-912
	showOdds(state, state.odds, final ^ (1 - (1 - f) * (1 - f)))
end

local function buildBoard(state: State)
	local board = billboard(New.OddsBoard) or v0Board()
	board.Name = "UnboxOdds"
	board.Adornee = state.anchor
	state.board = board
	state.boardOffset = board.StudsOffsetWorldSpace.Y
	state.boardFrom = board.StudsOffsetWorldSpace
	state.oddsLabel = label(board, "Odds")
	state.rarityLabel = label(board, "Rarity")
	local rollText = label(board, UnboxConfig.RollOdds.Label) -- Cantin 09/12 : caché hors du défilement (UnboxRollOdds)
	if rollText then
		rollText.Visible = false
	end
	local upgrade = Find.path(board, "Upgrade")
	if upgrade and upgrade:IsA("GuiObject") then
		upgrade.Visible = false
		state.upgradeLabel = upgrade
	end
	if state.oddsLabel then
		state.oddsScale = popScale(state.oddsLabel)
	end
	showRarity(state, state.tier)
	local plan = state.ctx.Plan
	-- L-604 (LockpickOnOpen) : scène de crochetage ou cinématique qui la suit : toujours la chance (posée par Unbox.Begin).
	if UnboxPlan.luckClimbs() or plan.Hits ~= nil or state.ctx.Pick ~= nil or state.ctx.Resume ~= nil then
		-- a462 (L-376) : pendant les coups, la chance de l'ouvreur (×1 au départ) ; sans chance dans le plan (caisse
		-- exclusive, colis offert) : rien pendant les coups, la cote vient à l'éclatement.
		-- a523 (L-462) : avec les gains des coups, la chance tirée (la base) dès le départ, puis chaque gain s'y ajoute.
		state.luckShown = true
		local text = state.oddsLabel
		if text and state.counter then
			-- L-567 : le trèfle de Clément (Odds.LuckIcon, Halo et Rays compris), montré tant qu'Odds montre la chance.
			local icon = Find.path(board, "Odds." .. New.CounterIcon)
			state.luckIcon = if icon and icon:IsA("GuiObject") then icon else nil
			state.oddsHome = text.Position
		end
		if text and LuckTierStyle and plan.Luck ~= nil then
			-- a523 (L-442) : éclat d'un palier franchi au-dessus du colis.
			-- L-567 : compteur v2, le trèfle prend aussi le style du palier (IconScale, Halo, Rays).
			state.tierStyle = LuckTierStyle.new(text, if state.counter then state.luckIcon else nil, function(): CFrame?
				return CFrame.new(boxTop(state) + UP)
			end, state.ctx.Folder)
		end
		showOdds(state, if plan.Hits ~= nil then plan.Luck or 1 else 1)
		if text and plan.Luck == nil then
			text.Visible = false
		end
		if state.counter then
			-- L-567 : arrivée de la montée (la même que celle des paliers par coup) et sa durée, de la première montée à
			-- celle qui atteint l'arrivée, plus le défilement d'avant (OddsRoll).
			local arrival, first, last = UnboxPlan.luckClimb(plan, state.moves, state.odds, state.hitImpacts)
			state.climbEnd = arrival
			state.climbTime = if first and last then last - first + New.OddsRoll else New.OddsRoll
			if state.v5 and first then
				-- a593 (ouverture v5) : de la première montée à la fin de la charge (masse en entier, puis la charge).
				state.climbTime = math.max(UnboxPlan.movesTime(state.moves) - first + state.chargeTime, New.OddsRoll)
			end
			if state.seq then
				-- L-725 : la même arrivée, montée pendant toute la croissance du colis (de l'Impact d'Unbox_Open à l'éclatement).
				arrival = UnboxPlan.swellLuck(plan, state.swellCount, state.swellCount)
				state.climbEnd = arrival
				state.climbTime = math.max(state.swellCount * state.swellGap, New.OddsRoll)
			end
			state.climbFrom = luckShownOf(state, state.odds)
			state.climbTo = luckShownOf(state, arrival)
			state.climbShown = state.climbFrom
		end
	else
		showOdds(state, UnboxPlan.startOdds(state.ctx.Plan)) -- a287 : Start de New.OddsClimb, sinon la plage d'avant
	end
	board.Parent = state.ctx.Folder
	table.insert(state.created, board)
	vfx(state, "Odds", state.tier) -- L-706 : FX_Unbox_Ambient posé quand la cote apparaît
end

-- a523 (L-462) : gains des coups -------------------------------------------------------------------------------------

-- Les gains du plan à montrer une fois passé l'Impact `impact` de la scène (UnboxPlan.hitsUpTo) : ceux qui tombent ici
-- sont montrés ensemble, et la chance défile jusqu'à base × (1 + gains montrés). L-537 (Clément 28/11 : « juste l'UI
-- avec le trèfle ») : seulement dans le compteur, qui fait un petit pop doux à chaque tic qui monte (stepOdds) ; plus de
-- BB_UnboxLuckGain (« +0.2 LUCK », « x2 STREAK », « SUPER LUCK! ») ni de FX_Unbox_SuperLuck au-dessus du colis.
local function showHits(state: State, impact: number)
	local plan = state.ctx.Plan
	local hits = plan.Hits
	if hits == nil or not state.luckShown then
		return
	end
	local upTo = UnboxPlan.hitsUpTo(#hits, impact, state.hitImpacts)
	if upTo <= state.hitsShown then
		return
	end
	state.hitsShown = upTo
	rollLuck(state, UnboxPlan.hitsFinal(plan.Luck or 1, hits, upTo))
end

local function dropMark(state: State)
	local mark = state.mark
	if mark then
		state.mark = nil
		mark:Destroy()
	end
end

local function showMark(state: State, text: string)
	local mark = state.mark
	if mark == nil then
		local character = characterOf(state)
		local head = if character then character:FindFirstChild("Head") else nil
		local board = billboard(New.MarkBoard)
		if board == nil or head == nil or not head:IsA("BasePart") then
			if board then
				board:Destroy()
			end
			return
		end
		board.Adornee = head
		board.Parent = state.ctx.Folder
		state.mark = board
		mark = board
	end
	local content = label(mark :: BillboardGui, "Mark")
	if content then
		content.Text = text
	end
end

-- Outil et objets jetés --------------------------------------------------------------------------------------------

local function dropTool(state: State)
	local tool = state.tool
	if tool then
		state.tool = nil
		tool:Destroy()
	end
end

local function poseTool(state: State)
	local tool = state.tool
	local character = characterOf(state)
	local hand = if character then character:FindFirstChild(New.ToolHand) else nil
	if tool == nil or hand == nil or not hand:IsA("BasePart") then
		return
	end
	-- Vague 74 (L-255, L-257) : comme un Tool à Grip neutre, le Handle est posé tel quel sur RightGripAttachment ; sans
	-- elle, sur la main tournée de ToolGripAngles (la prise R6).
	local grip = hand:FindFirstChild(New.ToolGrip)
	local frame: CFrame
	if grip and grip:IsA("Attachment") then
		frame = grip.WorldCFrame
	else
		local angles = New.ToolGripAngles
		frame = hand.CFrame * CFrame.Angles(math.rad(angles[1]), math.rad(angles[2]), math.rad(angles[3]))
	end
	-- a536 (L-508) : un Tool livré avec son Grip est tenu comme Roblox le tient en main (Handle = prise × Grip⁻¹).
	local target = frame * state.toolGrip * state.toolOffset
	pcall(function()
		tool:PivotTo(target)
	end)
end

-- L-255 (vague 74) : le point de l'outil qui touche le colis (Attachment HitPoint), quand l'animation joue (en repli,
-- la main ne bouge pas : le haut du colis).
local function hitPoint(state: State): Vector3?
	local tool = state.tool
	if tool == nil or state.mode ~= "Anim" then
		return nil
	end
	local found = tool:FindFirstChild(New.HitPoint, true)
	return if found and found:IsA("Attachment") then found.WorldPosition else nil
end

local function takeTool(state: State, name: string?)
	dropTool(state)
	local folder = walk(New.ToolFolder)
	local template = if folder and name then folder:FindFirstChild(name) else nil
	state.toolGrip = CFrame.identity
	local copy: PVInstance
	if template and template:IsA("Tool") and state.toolGripOn then
		-- a536 (L-508) : un Tool n'est pas un PVInstance (ni GetPivot ni PivotTo) : ses enfants passent dans un Model,
		-- pivot sur le Handle, et son Grip est gardé pour poseTool. Coupé : un Tool n'est pas posé, comme avant.
		local source = template:Clone()
		local model = Instance.new("Model")
		model.Name = source.Name
		state.toolGrip = source.Grip:Inverse()
		for _, child in source:GetChildren() do
			child.Parent = model
		end
		source:Destroy()
		local main = model:FindFirstChild("Handle", true)
		if main and main:IsA("BasePart") then
			model.PrimaryPart = main
		end
		copy = model
	elseif template and template:IsA("PVInstance") then
		copy = template:Clone()
	else
		return
	end
	inert(copy)
	local handle = copy:FindFirstChild("Handle", true)
	state.toolOffset = if handle and handle:IsA("BasePart") then handle.CFrame:ToObjectSpace(copy:GetPivot()) else CFrame.identity
	state.tool = copy
	poseTool(state)
	copy.Parent = state.ctx.Folder
end

-- Vague 75 : rend le nom du modèle jeté (pour son son, aussi en LowEnd où rien n'est jeté), ou nil.
local function throwJunk(state: State): string?
	local folder = walk(New.ToolFolder)
	if folder == nil then
		return nil
	end
	local list: { Instance } = {}
	for _, child in folder:GetChildren() do
		if string.sub(child.Name, 1, #New.JunkPrefix) == New.JunkPrefix and child:IsA("PVInstance") then
			table.insert(list, child)
		end
	end
	if #list == 0 then
		return nil
	end
	table.sort(list, function(a: Instance, b: Instance): boolean
		return a.Name < b.Name
	end)
	state.junkIndex += 1
	local picked = list[(state.junkIndex + state.ctx.Plan.Odds) % #list + 1]
	if state.ctx.LowEnd then
		return picked.Name
	end
	local copy = picked:Clone()
	if not copy:IsA("PVInstance") then
		return picked.Name
	end
	inert(copy)
	local from = boxTop(state)
	copy:PivotTo(CFrame.new(from))
	copy.Parent = state.ctx.Folder
	table.insert(state.junk, {
		model = copy,
		position = from,
		velocity = UP * New.JunkSpeedUp + state.side * New.JunkSpeedBack,
		spin = New.JunkSpin * (0.6 + math.random() * 0.8),
		angle = 0,
		t = 0,
	})
	return picked.Name
end

local function stepJunk(state: State, dt: number)
	for index = #state.junk, 1, -1 do
		local junk = state.junk[index]
		junk.t += dt
		if junk.t >= New.JunkLife then
			junk.model:Destroy()
			table.remove(state.junk, index)
			continue
		end
		junk.velocity -= UP * (New.JunkGravity * dt)
		junk.position += junk.velocity * dt
		junk.angle += junk.spin * dt
		pcall(function()
			junk.model:PivotTo(CFrame.new(junk.position) * CFrame.Angles(junk.angle, junk.angle * 0.7, 0))
		end)
	end
end

-- Silhouettes ------------------------------------------------------------------------------------------------------

local function blacken(model: Model, color: Color3, material: Enum.Material)
	for _, d in model:GetDescendants() do
		if d:IsA("BasePart") then
			d.Color = color
			d.Material = material
			if d:IsA("MeshPart") then
				pcall(function()
					d.TextureID = ""
				end)
			end
		elseif d:IsA("SpecialMesh") then
			d.TextureId = ""
		elseif d:IsA("Decal") or d:IsA("SurfaceAppearance") or d:IsA("ParticleEmitter") or d:IsA("Light") or d:IsA("Highlight") then
			d:Destroy()
		end
	end
end

local function itemTemplate(itemId: string): Instance?
	local def = Items.ById[itemId]
	local assets = ReplicatedStorage:FindFirstChild("Assets")
	local folder = if assets then assets:FindFirstChild("Items") else nil
	local template = if folder and def then folder:FindFirstChild(def.Asset, true) else nil
	return if template and (template:IsA("Model") or template:IsA("BasePart")) then template else nil
end

-- Objet montré en silhouette pour la rareté `rarity` : un objet de la zone du magasin, sinon de n'importe quelle zone.
local function silhouetteItem(state: State, rarity: string, index: number): string?
	local store = state.ctx.Store
	local zone = if store then store:GetAttribute("Zone") else nil
	local byZone: any = if type(zone) == "number" then (Items.ByZone :: any)[zone] else nil
	local zoned: { Items.Item }? = if byZone then byZone[rarity] else nil
	local everywhere: { Items.Item }? = (Items.AllZones :: any)[rarity]
	local list: { Items.Item } = {}
	if zoned and #zoned > 0 then
		list = zoned
	elseif everywhere and #everywhere > 0 then
		list = everywhere
	else
		for _, item in Items.List do
			if item.Rarity == rarity and not item.TutorialOnly and not item.OutOfDraw then -- a497 : jamais un hors tirage
				table.insert(list, item)
			end
		end
	end
	if #list == 0 then
		return nil
	end
	return list[(state.ctx.Plan.Odds + index) % #list + 1].Id
end

local function dropSilhouette(state: State)
	local silhouette = state.silhouette
	if silhouette then
		state.silhouette = nil
		silhouette:Destroy()
	end
end

local function silhouetteTop(state: State): Vector3
	local silhouette = state.silhouette
	local height = if silhouette then extents(silhouette).Y else 2
	return state.base.Position + UP * height
end

local function showSilhouette(state: State, index: number)
	dropSilhouette(state)
	local ctx = state.ctx
	local shadows = state.shadows
	local shadow = if shadows then shadows[index] else nil
	local last = index >= state.silhouetteCount
	local rarity: string
	if shadows then
		-- L-600 : un objet de la zone d'avant (sa rareté), puis l'objet gagné.
		local def = if shadow then Items.ById[shadow.Id] else nil
		rarity = if last or def == nil then ctx.Rarity else def.Rarity
	else
		rarity = Rarities.List[index].Id
	end
	local itemId = if last then ctx.ItemId elseif shadow then shadow.Id else silhouetteItem(state, rarity, index)
	local template = if itemId then itemTemplate(itemId) else nil
	local model: Model
	if template then
		model = asModel(template:Clone())
	else
		model = block(Vector3.new(1.2, 1.6, 1.2), BLACK)
	end
	inert(model)
	blacken(model, BLACK, Enum.Material.SmoothPlastic)
	model.Name = "UnboxSilhouette"
	if last then
		scaleTo(model, scaleOf(model) * ctx.ItemScale)
	else
		local size = extents(model)
		local longest = math.max(size.X, size.Y, size.Z, 0.1)
		local grow = if shadows
			then 1 + New.PrevZone.Grow * (index - 1) / math.max(state.silhouetteCount - 2, 1) -- L-600 : sur tout le défilé
			else 1 + New.SilhouetteGrow * (index - 1)
		scaleTo(model, scaleOf(model) * New.SilhouetteFit * grow / longest)
	end
	state.silhouetteIndex = index
	state.silhouetteHome = state.base
	model:PivotTo(state.base * CFrame.Angles(0, if last then 0 else state.spin, 0))
	model.Parent = ctx.Folder
	state.silhouette = model
	local top = silhouetteTop(state)
	local center = state.base.Position:Lerp(top, 0.5)
	state.anchor.CFrame = CFrame.new(top - UP * New.OddsBelowTop)
	showRarity(state, rarity)
	if shadows then
		-- L-600 : le « 1 IN » se voit pendant tout le défilé (même avec le compteur v2) ; il monte vers la cote de chaque
		-- objet en RollShare du pas, s'y arrête, puis reprend ; l'objet gagné : sa vraie cote (mutation comprise), à
		-- l'échelle de la scène. Sans échelle, un objet d'avant plus rare que lui : la cote redescend d'un coup (V0).
		local text = state.oddsLabel
		state.counterHidden = false
		if text then
			text.Visible = true
		end
		if not state.oddsDirect then
			state.oddsDirect = true
			state.oddsT = -1
			showOdds(state, 1)
		end
		state.oddsRollTime = (state.silhouetteStep or New.SilhouetteStep) * New.PrevZone.RollShare
		local target = if last then UnboxPlan.scaledOdds(ctx.Plan, ctx.Plan.Odds, ctx.Scale) elseif shadow then shadow.Shown else nil
		if target then
			if target < state.odds then
				state.oddsT = -1
				showOdds(state, target)
			else
				rollOdds(state, target)
			end
		end
	elseif UnboxPlan.climbs() then
		-- a287 (Cantin, 21/11) : la cote reste au-dessus des silhouettes et monte à chacune, vers la vraie cote.
		local text = state.oddsLabel
		if text and not state.counterHidden then -- L-567 : compteur v2, caché jusqu'à la révélation
			text.Visible = true
		end
		rollOdds(state, UnboxPlan.climbSilhouette(ctx.Plan, index, state.silhouetteCount))
	end
	local color = colorOf(rarity)
	spawnFx(state, New.Fx.Silhouette, CFrame.new(center), nil, color, true)
	spawnFx(state, New.Fx.Puff, CFrame.new(center), nil, color, true)
	flash(state, rarity, false)
	local pitch = if shadows
		then 1 + New.PrevZone.Pitch * (index - 1) / math.max(state.silhouetteCount - 1, 1) -- L-600
		else 1 + 0.06 * (index - 1)
	sound(state, New.SilhouetteSound, pitch)
	if last then
		sound(state, New.SuspenseSound)
	end
end

-- Défilement d'objets (Cantin 06/12, suite de L-600 ; Features.UnboxItemRoll, New.ItemRoll, UnboxPlan.roll) ----------
-- À la place des silhouettes, pour un colis de rayon de magasin PNJ : des objets des zones d'avant, puis l'objet gagné
-- (ctx.ItemId, celui du serveur) ; la phase « Roll » dure exactement ce que durait « Silhouettes », puis la surexposition
-- et la révélation d'avant. Décoratif.
-- V0 Cantin 07/12 (« on ne voit pas bien tous les items qui pop », New.ItemRoll.Slow, UnboxPlan.rollSlow) : 8 objets
-- lisibles ; quand le temps des silhouettes n'y suffit pas, la phase « Roll » dure plus (roll.Window, allongée de
-- roll.Extra). Tout ce qui suit part de la fin de cette phase (Overexpose, événement « Reveal », OnReveal : carte, cote
-- finale, son de récompense ; « Done » puis RevealDone : fin de RevealProtected, prise, grâce, vigile, chrono) : décalé
-- d'autant, sans autre changement ; les plafonds du client et du serveur suivent (UnboxPlan.longest).
-- Retour de Cantin (06/12, « il faut que ça garde l'animation de base ») : tout le reste est l'animation des silhouettes
-- (showSilhouette). Le colis éclate et disparaît, chaque objet est posé à leur place (state.base, copie dans
-- state.silhouette : il tourne, le dernier est posé à sa taille de révélation et tremble), avec leur taille
-- (SilhouetteFit, + SilhouetteGrow par objet), leurs effets (FX_Unbox_Silhouette, FX_Unbox_Puff), leur zoom et leurs
-- bords (flash), leurs sons (SilhouetteSound de plus en plus aigu, SuspenseSound au dernier) et leur surexposition.
-- Seuls changent : les objets montrés et leur rythme (UnboxPlan.roll), les objets en couleurs (pas noirs), ni cote ni
-- nom de rareté avant la révélation, et la feinte (objet posé, sons coupés, sursaut, puis des objets rapides).

local NPC_STORE_TAG = "NPCStore" -- Contract/Tags

-- Colis de rayon d'un magasin PNJ (ni rayon d'événement, ni colis offert, ni caisse exclusive).
local function storeShelf(ctx: Context): boolean
	local store = ctx.Store
	if store == nil or ctx.ShelfBox == nil then
		return false
	end
	local ok, tagged = pcall(function(): boolean
		return CollectionService:HasTag(store, NPC_STORE_TAG)
	end)
	return ok and tagged == true
end

-- Objets montrables des zones 1 à max(zone − 1, 1) : jamais l'objet gagné, ni un objet du tuto ou hors tirage, ni un
-- objet sans modèle ITM_ dans Assets/Items.
local function rollPool(ctx: Context, zone: number): { string }
	local pool: { string } = {}
	for z = 1, math.max(zone - 1, 1) do
		local byRarity: any = (Items.ByZone :: any)[z]
		if type(byRarity) == "table" then
			for _, info in Rarities.List do
				for _, item in byRarity[info.Id] or {} do
					if item.Id ~= ctx.ItemId and not item.TutorialOnly and not item.OutOfDraw and itemTemplate(item.Id) ~= nil then
						table.insert(pool, item.Id)
					end
				end
			end
		end
	end
	return pool
end

-- Cantin 09/12 (Features.UnboxRollOdds) : objets montrables des zones 1 à `zone` (celle du magasin comprise : les
-- objets plus rares que l'objet gagné de la feinte), chacun avec la cote que la carte de révélation montrerait s'il
-- était gagné dans sa zone : ItemOdds.OneIn sans mutation (le calcul du serveur, arrondi Formulas.UnboxOdds), à
-- l'échelle de sa zone si la scène en a une (UnboxPlan.itemOddsShown : ZoneLuckScale.odds, comme UnboxPlan.scaledOdds
-- pour l'objet gagné). Écartés : tuto, hors tirage, sans modèle ITM_, sans cote. ItemOdds absent (faux arbres des
-- bancs) : nil, le défilement d'avant.
local function rollOddsPool(ctx: Context, zone: number): { UnboxPlan.RollEntry }?
	if ItemOdds == nil then
		return nil
	end
	local pool: { UnboxPlan.RollEntry } = {}
	for z = 1, zone do
		local byRarity: any = (Items.ByZone :: any)[z]
		if type(byRarity) == "table" then
			for _, info in Rarities.List do
				for _, item in byRarity[info.Id] or {} do
					if not item.TutorialOnly and not item.OutOfDraw and itemTemplate(item.Id) ~= nil then
						local ok, oneIn = pcall(ItemOdds.OneIn, item.Id, nil)
						if ok and type(oneIn) == "number" and oneIn >= 1 and oneIn < math.huge then
							table.insert(pool, { Id = item.Id, Value = UnboxPlan.itemOddsShown(z, oneIn, ctx.Scale) })
						end
					end
				end
			end
		end
	end
	return pool
end

-- Copie montrée de l'objet `itemId`, en couleurs (les silhouettes : en noir), à la taille des silhouettes : la
-- `index`-ième a SilhouetteFit de plus grand côté, + SilhouetteGrow par objet ; `last` (l'objet gagné) : sa taille de
-- révélation (ctx.ItemScale), comme la dernière silhouette. Sans modèle : un bloc à la couleur de `rarity`.
local function rollModel(ctx: Context, itemId: string, rarity: string, index: number, last: boolean): Model
	local template = itemTemplate(itemId)
	local model = if template then asModel(template:Clone()) else block(Vector3.new(1.2, 1.6, 1.2), colorOf(rarity))
	inert(model)
	model.Name = "UnboxRollItem"
	if last then
		scaleTo(model, scaleOf(model) * ctx.ItemScale)
	else
		local size = extents(model)
		local longest = math.max(size.X, size.Y, size.Z, 0.1)
		scaleTo(model, scaleOf(model) * New.SilhouetteFit * (1 + New.SilhouetteGrow * (index - 1)) / longest)
	end
	return model
end

-- Rareté de l'objet `index` du défilement (couleur de ses effets et des bords, force du zoom) : la sienne ; l'objet
-- gagné : la rareté gagnée.
local function rollRarity(state: State, index: number): string
	local def = Items.ById[state.rollIds[index]]
	return if index < #state.rollIds and def then def.Rarity else state.ctx.Rarity
end

-- Begin : le plan du défilement (state.roll), ou rien (les silhouettes) : coupé, pas un rayon de magasin PNJ, zone
-- inconnue, aucun objet montrable. Fenêtre : la durée de la phase des silhouettes de cette scène (règle Slow du 07/12 :
-- le plan l'allonge quand elle ne suffit pas, roll.Window). Les copies sont faites ici (pas d'à-coup pendant le
-- défilement) et posées seulement à leur tour.
local function setupRoll(state: State)
	local ctx = state.ctx
	if ctx.Pick ~= nil then
		return -- L-604 : scène de crochetage : aucun objet tiré encore, jamais de défilement
	end
	if not UnboxPlan.itemRoll() or not storeShelf(ctx) then
		return
	end
	local store = ctx.Store :: Model
	local zoneAttr = store:GetAttribute("Zone")
	local zone: number? = if type(zoneAttr) == "number" then zoneAttr elseif ctx.Scale then ctx.Scale.Zone else nil
	if zone == nil then
		return
	end
	-- Cantin 09/12 (UnboxRollOdds) : avec les cotes, les objets des zones 1 à `zone` (rollOddsPool) ; aucun : l'objet
	-- gagné seul (UnboxPlan.rollRise). Coupé : les zones d'avant, comme avant.
	local oddsPool = if UnboxPlan.rollOdds() then rollOddsPool(ctx, zone) else nil
	local pool = if oddsPool then {} else rollPool(ctx, zone)
	if oddsPool == nil and #pool == 0 then
		return
	end
	local seed = ctx.Id .. "|" .. ctx.ItemId
	-- Variante imposée par l'admin à ses propres ouvertures (RollChoice, panneau admin) ; sinon le tirage FeintChance.
	local forced: string? = nil
	if ctx.Opener and RollChoice then
		local ok, value = pcall(RollChoice.Forced)
		forced = if ok and type(value) == "string" then value else nil
	end
	local feint, after = UnboxPlan.rollFeint(seed, forced)
	local roll = UnboxPlan.roll(UnboxPlan.rollWindow(state.silhouetteCount, state.silhouetteStep), feint, after)
	local ids: { string }
	if oddsPool then
		-- Cantin 09/12 : la cote de l'objet gagné est celle de la carte (UnboxPlan.finalOddsText : scaledOdds de la cote du
		-- plan) ; les autres montent jusqu'à elle, la feinte au-dessus. Aucun objet plus rare pour la feinte : sans feinte.
		local won = UnboxPlan.scaledOdds(ctx.Plan, ctx.Plan.Odds, ctx.Scale)
		local rise = UnboxPlan.rollRise(oddsPool, roll.Kinds, won, ctx.ItemId, seed)
		if rise == nil then
			roll = UnboxPlan.roll(UnboxPlan.rollWindow(state.silhouetteCount, state.silhouetteStep), false, after)
			rise = UnboxPlan.rollRise(oddsPool, roll.Kinds, won, ctx.ItemId, seed)
		end
		if rise == nil then
			return
		end
		ids = {}
		local values: { number } = {}
		for index, entry in rise do
			ids[index] = entry.Id
			values[index] = entry.Value
		end
		table.insert(ids, ctx.ItemId)
		table.insert(values, won)
		state.rollValues = values
		if UnboxPlan.oddsCountUp() then
			-- L-755 point 1 : le compteur part de l'objet le plus courant du défilement (ni la feinte, ni l'objet gagné) et
			-- finit sur la cote de la carte (won) à l'apparition de l'objet gagné.
			local start = won
			for index, value in values do
				if index < #values and roll.Kinds[index] ~= "Feint" then
					start = math.min(start, value)
				end
			end
			state.rollCount = UnboxPlan.countAnchors(roll.Times, start, won)
		end
	else
		ids = UnboxPlan.rollPick(pool, #roll.Times - 1, seed)
		table.insert(ids, ctx.ItemId)
	end
	state.roll = roll
	state.rollIds = ids
	for index, id in ids do
		local model = rollModel(ctx, id, rollRarity(state, index), index, index >= #ids)
		if state.seq then
			-- L-725 (Clément 10/12 : « les items sont en noir ») : chaque objet du défilement en noir, comme les silhouettes,
			-- l'objet gagné compris ; il blanchit à la surexposition, puis se révèle en couleur (RevealController).
			blacken(model, BLACK, Enum.Material.SmoothPlastic)
		end
		state.rollModels[index] = model
	end
end

-- L'objet gagné et l'objet de la feinte sont posés comme l'objet le sera à sa révélation (la dernière silhouette) ; les
-- autres tournent (state.spin), comme les silhouettes.
local function rollPosed(roll: UnboxPlan.Roll, index: number): boolean
	local kind = roll.Kinds[index]
	return kind == "Real" or kind == "Feint"
end

-- Feinte : durée (s) du sursaut de l'objet posé, pris sur la fin de sa pause (au plus la moitié) : il retombe à JoltAt,
-- quand les objets rapides repartent.
local function joltTime(roll: UnboxPlan.Roll): number
	return math.min(math.max(New.ItemRoll.JoltTime, 0), roll.Pause / 2)
end

-- Feinte : les sons des objets déjà passés se coupent net (sans fondu) ; le silence dure jusqu'au sursaut.
local function cutRoll(state: State)
	state.rollCut = true
	for _, played in state.rollSounds do
		pcall(function()
			played:Stop()
			played:Destroy()
		end)
	end
	table.clear(state.rollSounds)
end

-- Cantin 09/12 (Features.UnboxRollOdds) : le texte du « 1 IN N » du défilement, dans BB_UnboxOdds (posé sur l'objet
-- montré, comme la cote des silhouettes) : RollOdds de Clément (Contract/UI, facultatif), sinon un texte V0 du code au
-- milieu du billboard, à la place d'Odds (caché pendant le défilement) : blanc, contour noir, taille en Scale
-- (Config/Unbox.RollOdds.Size × la hauteur d'Odds du billboard V0).
local function rollLabelOf(state: State): TextLabel?
	local found = state.rollLabel
	local board = state.board
	if found or board == nil then
		return found
	end
	local cfg = UnboxConfig.RollOdds
	found = label(board, cfg.Label)
	if found == nil then
		local v0 = Instance.new("TextLabel")
		v0.Name = cfg.Label
		v0.BackgroundTransparency = 1
		v0.AnchorPoint = Vector2.new(0.5, 0.5)
		v0.Position = UDim2.fromScale(0.5, 0.5)
		v0.Size = UDim2.fromScale(1, 0.45 * math.clamp(cfg.Size, 0.1, 2))
		v0.TextScaled = true
		v0.Font = Enum.Font.GothamBlack
		v0.TextColor3 = WHITE
		v0.TextStrokeColor3 = Color3.new(0, 0, 0)
		v0.TextStrokeTransparency = 0
		v0.Visible = false
		v0.Parent = board
		found = v0
	end
	state.rollLabel = found
	return found
end

-- Cantin 09/12 : « 1 IN N » de l'objet `index` du défilement (state.rollValues, au format de la carte :
-- UnboxPlan.oddsText) ; sans cote (interrupteur coupé) : rien. Jamais le nom de la rareté.
local function showRollOdds(state: State, index: number)
	local values = state.rollValues
	local value = if values then values[index] else nil
	if value == nil or state.rollCount ~= nil then
		return -- L-755 point 1 : avec le compteur, l'étiquette est à stepRollCount
	end
	local text = rollLabelOf(state)
	if text then
		text.Text = UnboxPlan.oddsText(value)
		text.Visible = true
	end
end

-- showSilhouette pour l'objet `index` du défilement : même place (state.base), même ancre, mêmes effets, zoom, bords et
-- sons. Pas de noir, ni nom de rareté ni cote : ils viennent avec l'objet gagné, à la révélation (Cantin 06/12) ;
-- seule exception, Cantin 09/12 (UnboxRollOdds) : le « 1 IN N » de chaque objet (showRollOdds), jamais la rareté.
local function showRollItem(state: State, index: number)
	local roll = state.roll
	if roll == nil then
		return
	end
	dropSilhouette(state)
	local last = index >= #roll.Times
	local kind = roll.Kinds[index]
	local rarity = rollRarity(state, index)
	state.rollIndex = index
	state.silhouetteHome = state.base
	local model = state.rollModels[index]
	if model then
		model:PivotTo(state.base * CFrame.Angles(0, if rollPosed(roll, index) then 0 else state.spin, 0))
		model.Parent = state.ctx.Folder
		state.silhouette = model
	end
	local top = silhouetteTop(state)
	local center = state.base.Position:Lerp(top, 0.5)
	state.anchor.CFrame = CFrame.new(top - UP * New.OddsBelowTop)
	local color = colorOf(rarity)
	spawnFx(state, New.Fx.Silhouette, CFrame.new(center), nil, color, true)
	spawnFx(state, New.Fx.Puff, CFrame.new(center), nil, color, true)
	flash(state, rarity, false)
	local played = sound(state, New.SilhouetteSound, 1 + 0.06 * (index - 1))
	if played and roll.CutAt and not state.rollCut and (kind == "Roll" or kind == "Feint") then
		table.insert(state.rollSounds, played) -- la feinte le coupera
	end
	if last then
		sound(state, New.SuspenseSound)
	end
	showRollOdds(state, index) -- Cantin 09/12 (UnboxRollOdds) : son « 1 IN N », jusqu'à la révélation
end

-- Chaque image de la phase « Roll » : objets à leur instant ; feinte : sons coupés (CutAt), puis sursaut de l'objet posé
-- (FX_Unbox_Puff, zoom et bords comme à un « UPGRADE! », JoltSound ; sa hauteur : rollPose), fini à JoltAt.
local function stepRoll(state: State)
	local roll = state.roll
	if roll == nil then
		return
	end
	while state.rollIndex < #roll.Times and state.t >= roll.Times[state.rollIndex + 1] - 1e-9 do
		showRollItem(state, state.rollIndex + 1)
	end
	-- L-755 point 1 (Features.UnboxOddsCountUp) : à chaque image, le compteur (UnboxPlan.countAt) à la place de la cote de
	-- l'objet montré ; le texte ne change que quand le nombre monte, jamais vers le bas. Sans compteur : rien.
	local anchors = state.rollCount
	if anchors and state.rollIndex >= 1 then
		local value = UnboxPlan.countAt(roll.Times, anchors, state.t)
		if value > state.rollCountShown then
			state.rollCountShown = value
			local text = rollLabelOf(state)
			if text then
				text.Text = UnboxPlan.countText(value)
				text.Visible = true
			end
		end
	end
	local cutAt = roll.CutAt
	if cutAt and not state.rollCut and state.t >= cutAt - 1e-9 then
		cutRoll(state)
	end
	local joltAt = roll.JoltAt
	if joltAt and not state.rollJolted and state.t >= joltAt - joltTime(roll) - 1e-9 then
		state.rollJolted = true
		if roll.Kinds[state.rollIndex] == "Feint" then
			local rarity = rollRarity(state, state.rollIndex)
			local center = state.base.Position:Lerp(silhouetteTop(state), 0.5)
			spawnFx(state, New.Fx.Puff, CFrame.new(center), nil, colorOf(rarity), true)
			flash(state, rarity, false)
			sound(state, New.ItemRoll.JoltSound)
		end
	end
end

-- Pose de l'objet montré, à chaque image (Unbox.Step) : posé ou non (rollPosed) et son décalage. L'objet gagné tremble
-- de plus en plus jusqu'à la fin de la phase (SilhouetteShake, comme la dernière silhouette pendant Suspense) ; l'objet
-- de la feinte sursaute de JoltHop à la fin de sa pause (joltTime).
local function rollPose(state: State, roll: UnboxPlan.Roll): (boolean, Vector3)
	local kind = roll.Kinds[state.rollIndex]
	local posed = rollPosed(roll, state.rollIndex)
	if state.phase ~= "Roll" then
		return posed, Vector3.zero
	end
	if kind == "Real" then
		local amplitude = New.SilhouetteShake * math.clamp((state.t - roll.RealAt) / math.max(roll.Window - roll.RealAt, 1e-3), 0, 1)
		return posed, Vector3.new((math.random() - 0.5) * 2 * amplitude, 0, (math.random() - 0.5) * 2 * amplitude)
	elseif kind == "Feint" then
		local span = joltTime(roll)
		local f = if span > 0 then (state.t - ((roll.JoltAt or roll.Window) - span)) / span else -1
		return posed, if f > 0 and f < 1 then UP * (New.ItemRoll.JoltHop * math.sin(math.pi * f)) else Vector3.zero
	end
	return posed, Vector3.zero
end

local function dropRoll(state: State)
	local shown = state.silhouette
	if shown and table.find(state.rollModels, shown) then
		state.silhouette = nil
	end
	for _, model in state.rollModels do
		model:Destroy()
	end
	table.clear(state.rollModels)
	table.clear(state.rollSounds)
	local text = state.rollLabel -- Cantin 09/12 (UnboxRollOdds) : le « 1 IN N » part avec les objets
	if text then
		text.Visible = false
	end
end

-- Cantin 08/12 (Features.UnboxSmokeClear, Reveal/SmokeClear) : au premier objet du défilement, la fumée de l'éclatement
-- s'efface ; la zone (la plus large des copies, l'objet gagné compris, à toute rotation) et les côtés vus de la caméra
-- sont fixés pour la suite.
local function startSmokeClear(state: State)
	local smoke = state.smoke
	if smoke == nil then
		return
	end
	local widths: { number } = {}
	for _, model in state.rollModels do
		local size = extents(model)
		table.insert(widths, math.sqrt(size.X * size.X + size.Z * size.Z) / 2)
	end
	local camera = Workspace.CurrentCamera
	local right = if camera then camera.CFrame.RightVector else state.base.RightVector
	SmokeClear.activate(smoke, state.base.Position, right, widths)
end

-- Actions ----------------------------------------------------------------------------------------------------------

-- Pistes Unbox_* (29/11, mesuré au LAB : chaque LoadAnimation garde ≈ 3,8 Ko, qu'un Destroy ne rend pas ; jusqu'à 12
-- actions par colis) : chaque animation est chargée une seule fois par Animator puis rejouée, comme AnimPlayer. Le cache
-- suit un seul Animator : un autre (réapparition, nouveau personnage) le vide, une piste d'un ancien Animator ne rejoue
-- jamais. Un AnimationId remplacé (mise à jour de Clément, contrat 2.4) recharge la piste. Les branchements des marqueurs
-- restent par action (stopTrack les débranche).
type CachedTrack = { id: string, track: AnimationTrack }
local trackCache: { animator: Animator?, tracks: { [Animation]: CachedTrack } } = { animator = nil, tracks = {} }

local function trackOf(animator: Animator, animation: Animation): AnimationTrack?
	if trackCache.animator ~= animator then
		trackCache.animator = animator
		table.clear(trackCache.tracks)
	end
	local cached = trackCache.tracks[animation]
	if cached and cached.id == animation.AnimationId then
		return cached.track
	end
	local ok, loaded = pcall(function(): AnimationTrack
		return animator:LoadAnimation(animation)
	end)
	if not ok then
		return nil
	end
	local track = loaded :: AnimationTrack
	trackCache.tracks[animation] = { id = animation.AnimationId, track = track }
	return track
end

local function stopTrack(state: State, fade: number)
	for _, connection in state.connections do
		connection:Disconnect()
	end
	table.clear(state.connections)
	local track = state.track
	state.track = nil
	if track then
		pcall(function()
			track:Stop(fade)
		end)
	end
end

local function stopRunFx(state: State)
	state.runFx = nil
end

-- BB_UnboxOdds à l'éclatement : étiquettes du colis cachées, la chance laisse la place à la cote. `direct` (L-941,
-- ctx.Direct) : aucun coup n'a été porté, le coup qui casse ne fait pas monter la cote.
local function burstBoard(state: State, direct: boolean)
	local climbs = UnboxPlan.climbs()
	local text = state.oddsLabel
	if text and not climbs then
		text.Visible = false
	end
	local rarityText = state.rarityLabel
	if rarityText then
		rarityText.Visible = false
	end
	local upgrade = state.upgradeLabel
	if upgrade then
		upgrade.Visible = false
	end
	if state.luckShown then
		-- a462 (L-376) : la chance laisse la place à la cote, qui part de Start et monte sur les silhouettes.
		state.luckShown = false
		local styled = state.tierStyle ~= nil
		if state.tierStyle then
			LuckTierStyle.Clear(state.tierStyle) -- a523 (L-442) : la cote reprend le style d'avant
			state.tierStyle = nil
		end
		if styled or state.ctx.Plan.Hits ~= nil or state.counter then
			-- a523, L-537 : le pop en cours s'arrête là, la cote repart de 1 (L-567 : la croissance avec la caisse aussi).
			state.tickPop = -1
			state.oddsPop = 1
			if state.oddsScale then
				state.oddsScale.Scale = 1
			end
		end
		state.oddsT = -1
		if text then
			text.Visible = climbs
		end
		showOdds(state, UnboxPlan.startOdds(state.ctx.Plan))
		if state.counter then
			-- L-567 : au pop, le compteur disparaît d'un coup (trèfle compris, stepCounter) ; la cote finale vient avec
			-- la révélation (OnReveal), comme avant.
			state.counterHidden = true
			if text then
				text.Visible = false
			end
		end
	elseif climbs and not direct then
		rollOdds(state, UnboxPlan.climbHit(state.ctx.Plan, state.index, 1, 1)) -- a287 : le coup qui casse compte aussi
	else
		state.oddsT = -1
	end
end

local function burst(state: State)
	local ctx = state.ctx
	local giant = ctx.SizeClass == "Large" or ctx.SizeClass == "Colossal"
	local foot = CFrame.new(state.floor.Position)
	local color = colorOf(state.tier)
	if spawnFx(state, if giant then New.Fx.GiantBurst else New.Fx.Burst, foot, boxTop(state), color, true) == nil and giant then
		spawnFx(state, New.Fx.Burst, foot, boxTop(state), color, true)
	end
	if ctx.Opener and RarityVeil then
		-- L-567 point 1 (Features.RarityVeil) : voile à la couleur de la rareté du colis qui éclate (celle de l'éclat).
		pcall(RarityVeil.Play, state.tier)
	end
	dropBox(state)
	burstBoard(state, false)
	if state.v5 then
		-- a593 (L-573) : ni recul ni nuage ici ; Unbox_Burst se joue, puis le recul de V5.BackStep (stepBurstV5).
		state.burstT = 0
	elseif state.spacing then
		-- a536 (L-504) : plus de recul ; l'ouvreur va au sol face à l'objet, dans un nuage (stepEnd).
		state.endT = 0
		state.endStage = 0
		local root = rootOf(state)
		state.endHold = if root then root.CFrame else nil
	else
		state.recoilLeft = New.RecoilTime
	end
	stopSounds(state, nil) -- vague 75 (L-261) : la scie, la perceuse… s'arrêtent en fondu ; puis l'éclatement et la fumée
	for _, name in SOUNDS.Burst do
		sound(state, name)
	end
	state.smoked = true
	state.phase = "Burst"
	state.t = 0
	table.insert(state.events, "Burst")
end

-- L-725 (Features.UnboxOpenSequence) : croissance du colis -------------------------------------------------------------

-- Étape `stage` de la croissance : seule la luck monte (la même arrivée qu'avant, à la dernière étape) ; si la rareté
-- montrée change, le colis prend son BOX_ (ou la couleur de son scotch), avec FX_Unbox_Tier, la colonne de L-706,
-- « UPGRADE! », le zoom, les bords et la note du palier, comme au moment fort d'une action d'avant.
local function swellStage(state: State, stage: number)
	local plan = state.ctx.Plan
	local n = state.swellCount
	local index = UnboxPlan.swellStep(plan, stage, n)
	if state.luckShown then
		rollLuck(state, UnboxPlan.swellLuck(plan, stage, n))
	else
		-- Sans luck (caisse exclusive, colis offert) : la cote, comme au moment fort d'une action d'avant.
		rollOdds(state, if UnboxPlan.climbs() then UnboxPlan.climbHit(plan, index, 1, 1) else UnboxPlan.oddsAt(plan, index))
	end
	local rarity = plan.Steps[index].Rarity
	if rarity == state.tier then
		return
	end
	state.tier = rarity
	local color = colorOf(rarity)
	if not swapBox(state, rarity) then
		for _, tape in state.tapes do
			tape.Color = color
		end
	end
	showRarity(state, rarity)
	local upgrade = state.upgradeLabel
	if upgrade then
		upgrade.Visible = true
		state.upgradeLeft = New.UpgradeShow
	end
	spawnFx(state, New.Fx.Tier, CFrame.new(state.floor.Position), boxTop(state), color, true)
	vfx(state, "Tier", rarity) -- L-706 : FX_Unbox_TierColumn avec FX_Unbox_Tier
	flash(state, rarity, false)
	sound(state, New.UpgradeSound)
end

-- Chaque image de la croissance : étapes à leur instant (la 1re à l'Impact), échelle du colis (de sa taille de rayon à
-- sa taille annoncée, growTarget), compteur « ×N LUCK » qui finit sa montée à la fin de la dernière étape ; puis
-- l'éclatement (l'image suivante, pour que la valeur d'arrivée soit montrée), comme la charge v5.
local function stepSwell(state: State)
	local n, gap = state.swellCount, state.swellGap
	while state.swellIndex < n and state.t >= state.swellIndex * gap - 1e-9 do
		state.swellIndex += 1
		swellStage(state, state.swellIndex)
	end
	state.tierScale = UnboxPlan.swellScale(growTarget(state), state.t, n, gap, New.GrowBounce)
	local window = n * gap
	local climbing = state.counter and state.luckShown and state.climbP < 1 and state.climbTo > state.climbShown + 1e-9
	if climbing then
		if not state.climbOn then
			state.climbOn = true
			state.climbP = 0
		end
		state.climbRate = (1 - state.climbP) / math.max(window - state.t, 1e-3)
	end
	if state.t >= window and state.swellIndex >= n and not climbing then
		local crate = state.crate
		if crate then
			-- L-789 : fin de la montée sur le colis : classe de taille et poids final (Top), tenus crate.hold s, puis l'éclatement.
			if crate.topT == nil then
				crate.topT = state.t
				crateHook(state, "Top")
			end
			if state.t < (crate.topT :: number) + crate.hold then
				return
			end
		end
		finishGrow(state)
		burst(state)
	end
end

-- Impact d'Unbox_Open (le couvercle cède) : la croissance commence ; l'animation finit son geste (fondu de fin, Step).
-- La taille annoncée compte toutes les améliorations du plan (UpgradeGrow chacune), comme le colis grossi d'avant.
local function startSwell(state: State)
	dropMark(state)
	state.phase = "Swell"
	state.t = 0
	state.swellIndex = 0
	state.growPending = New.UpgradeGrow ^ UnboxPlan.swellUpgrades(state.ctx.Plan)
	local rattle = startSound(state, SOUNDS.Rattle, "Gap") -- le colis tremble (son d'entre deux actions), en boucle
	if rattle then
		pcall(function()
			rattle.Looped = true
		end)
	end
	local crate = state.crate
	if crate then
		crateHook(state, "Begin", crate.window) -- L-789 : la montée du poids commence sur le colis
	end
	stepSwell(state)
end

-- Moment fort de l'action en cours : la cote défile, le colis s'améliore si la rareté montrée change ; à la dernière
-- action, le colis éclate.
local function momentFort(state: State)
	if state.strong then
		return
	end
	state.strong = true
	stopRunFx(state)
	if state.seq then
		startSwell(state) -- L-725 : Unbox_Open est la seule action ; sa croissance, puis l'éclatement (stepSwell)
		return
	end
	local plan = state.ctx.Plan
	if state.index >= #plan.Steps then
		if state.v5 then
			return -- a593 (L-573) : la masse finit son geste, puis la charge (startCharge) ; l'éclatement vient après elle
		end
		burst(state)
		return
	end
	-- a287 : New.OddsClimb, l'action entière sur la courbe qui finit à la vraie cote ; sinon la plage de la rareté.
	if state.luckShown and plan.Hits ~= nil then
		-- a523 (L-462) : au moment fort, tous les gains de l'action sont montrés (même si l'animation a eu moins d'Impacts).
		showHits(state, state.hitOffset + #state.moves[state.index].Action.Impacts)
	elseif state.luckShown then
		rollLuck(state, UnboxPlan.luckHit(plan, state.index, 1, 1)) -- a462 (L-376) : la chance monte
	else
		rollOdds(state, if UnboxPlan.climbs() then UnboxPlan.climbHit(plan, state.index, 1, 1) else UnboxPlan.oddsAt(plan, state.index))
	end
	local rarity = plan.Steps[state.index].Rarity
	if rarity ~= state.tier then
		state.tier = rarity
		if state.grown then
			state.tierScale *= New.UpgradeGrow
		else
			state.growPending *= New.UpgradeGrow -- a536 (L-502) : gardé pour le grossissement avant la dernière action
		end
		local color = colorOf(rarity)
		if not swapBox(state, rarity) then
			for _, tape in state.tapes do
				tape.Color = color
			end
		end
		showRarity(state, rarity)
		local upgrade = state.upgradeLabel
		if upgrade then
			upgrade.Visible = true
			state.upgradeLeft = New.UpgradeShow
		end
		spawnFx(state, New.Fx.Tier, CFrame.new(state.floor.Position), boxTop(state), color, true)
		vfx(state, "Tier", rarity) -- L-706 : FX_Unbox_TierColumn avec FX_Unbox_Tier
		flash(state, rarity, false)
		sound(state, New.UpgradeSound)
	end
end

local function onImpact(state: State)
	if state.phase ~= "Action" then
		return
	end
	local move = state.moves[state.index]
	if move == nil then
		return
	end
	local action = move.Action
	state.impacts += 1
	local strong = state.impacts >= #action.Impacts and not state.strong
	reactNow(state, action.React, if strong then 1 else REACT.Before)
	spawnFx(state, action.Fx, CFrame.new(state.floor.Position), hitPoint(state) or boxTop(state), colorOf(state.tier), true)
	-- Vague 75 (L-261) : les sons de Start arrêtés au 1er Impact, le son de cet Impact, la boîte qui glisse, l'objet
	-- jeté (hauteur au hasard), la fumée de l'effet (moins fort après la 1re fois ; pas au coup qui fait éclater).
	local cfg = SOUNDS.Actions[action.Id]
	stopSounds(state, "Impact")
	local hits = if cfg then cfg.Impacts else nil
	if hits and #hits > 0 then
		sound(state, hits[math.min(state.impacts, #hits)], if action.Junk then junkPitch() else nil)
	end
	if table.find(SOUNDS.SlideReacts, action.React) then
		sound(state, SOUNDS.Slide)
	end
	if action.Junk then
		local thrown = throwJunk(state)
		if thrown then
			local squeak = false
			for _, prefix in SOUNDS.SqueakJunk do
				squeak = squeak or string.sub(thrown, 1, #prefix) == prefix
			end
			sound(state, if squeak then SOUNDS.JunkSqueak else SOUNDS.JunkBoing, junkPitch())
		end
	end
	local final = strong and state.index >= #state.ctx.Plan.Steps
	if not final and not (cfg and cfg.Smoke == false) and fxHasSmoke(action.Fx) then
		local smoke = sound(state, SOUNDS.Smoke)
		if smoke and state.smoked then
			local quiet = SOUNDS.SmokeAgainVolume
			pcall(function()
				smoke.Volume = math.min(smoke.Volume, quiet)
			end)
		end
		state.smoked = state.smoked or smoke ~= nil
	end
	if action.Mark and strong then
		showMark(state, New.MarkImpact)
	end
	if strong then
		momentFort(state)
	elseif not state.strong and state.luckShown and state.ctx.Plan.Hits ~= nil then
		showHits(state, state.hitOffset + state.impacts) -- a523 (L-462) : les gains de cet Impact
	elseif not state.strong and state.luckShown then
		-- a462 (L-376) : chaque coup fait monter la chance d'un pas.
		rollLuck(state, UnboxPlan.luckHit(state.ctx.Plan, state.index, state.impacts, #action.Impacts))
	elseif not state.strong and UnboxPlan.climbs() then
		-- a287 (Cantin, 21/11 : « casser plusieurs fois la boîte pour augmenter la chance ») : chaque coup fait monter
		-- la cote d'un pas ; le moment fort finit l'action.
		rollOdds(state, UnboxPlan.climbHit(state.ctx.Plan, state.index, state.impacts, #action.Impacts))
	end
end

local function startAction(state: State, index: number)
	local ctx = state.ctx
	state.index = index
	state.hitOffset = 0 -- a523 (L-462) : Impacts attendus des actions d'avant
	for previous = 1, index - 1 do
		state.hitOffset += #state.moves[previous].Action.Impacts
	end
	state.phase = "Action"
	state.t = 0
	state.impacts = 0
	state.strong = false
	state.mode = "Fallback"
	state.trackStopped = false
	if index >= #state.moves and not state.seq then
		finishGrow(state) -- a536 (L-502) : la dernière action joue sur le colis grossi (L-725 : il grandit après l'Impact)
	end
	local action = state.moves[index].Action
	takeTool(state, action.Tool)
	dropMark(state)
	if action.Mark then
		showMark(state, New.MarkStart)
	end
	if action.RunFx then
		local fx = spawnFx(state, action.RunFx, CFrame.new(state.floor.Position), boxTop(state), colorOf(state.tier), false)
		local every = if fx then fx:GetAttribute("EmitEvery") else nil
		state.runFx = fx
		state.runEvery = if type(every) == "number" and every > 0 then every else 0.06
		state.runLeft = 0
	end
	-- Vague 75 (L-261) : le tremblement s'arrête ; sons de lancement, l'un après l'autre (stepSounds).
	stopSounds(state, "Gap")
	state.topDone = false
	local cfg = SOUNDS.Actions[action.Id]
	local starts = if cfg then cfg.Start else nil
	table.clear(state.queue)
	state.queueStop = if cfg then cfg.Stop else nil
	if starts and #starts > 0 then
		for at = 2, #starts do
			table.insert(state.queue, starts[at])
		end
		state.queueLeft = lengthOf(startSound(state, starts[1], state.queueStop))
	end
	if not ctx.Opener then
		return
	end
	local character = characterOf(state)
	local humanoid = if character then character:FindFirstChildOfClass("Humanoid") else nil
	local animator = if humanoid then humanoid:FindFirstChildOfClass("Animator") else nil
	local animation = AnimPlayer.findAnimation(AnimPlayer.playerFolder(), action.Anim)
	if animator == nil or animation == nil then
		return
	end
	local found: Animation = animation
	local track = trackOf(animator, found)
	if track == nil then
		return
	end
	table.insert(state.connections, track:GetMarkerReachedSignal("Impact"):Connect(function()
		if state.track == track and not state.destroyed then
			if strikeFeel and not state.seq then -- L-725 : Unbox_Open n'est pas un coup, jouée telle quelle
				pcall(strikeFeel.impact, action.Anim, track)
			end
			onImpact(state)
		end
	end))
	table.insert(state.connections, track:GetMarkerReachedSignal("Top"):Connect(function()
		if state.track == track and not state.destroyed and state.phase == "Action" and not state.topDone then
			state.topDone = true
			sound(state, if cfg then cfg.Top else nil)
		end
	end))
	table.insert(state.connections, track.Stopped:Connect(function()
		-- Piste réutilisée : un Stopped en retard d'un Stop d'avant ne finit pas l'action qui la rejoue.
		if state.track == track and not track.IsPlaying then
			state.trackStopped = true
		end
	end))
	state.track = track
	state.mode = "Anim"
	pcall(function()
		track:Play(if strikeFeel and not state.seq then strikeFeel.fade(action.Anim, 0.1) else 0.1)
		track.TimePosition = 0 -- piste réutilisée : toujours du début, comme une piste neuve
		track:AdjustSpeed(math.max(New.ActionSpeed, 0.1))
	end)
end

-- Places (vague 74, a257, L-258) : à gauche, à droite puis sur le colis, en se téléportant ----------------------------

local function hasAnim(name: string): boolean
	local ok, found = pcall(function(): Animation?
		return (AnimPlayer.findAnimation(AnimPlayer.playerFolder(), name))
	end)
	return ok and found ~= nil
end

-- L-725 (Features.UnboxOpenSequence) : la séquence de Clément pour cette scène : interrupteur allumé, pas la scène de
-- crochetage (L-604, ses gestes d'avant), et Unbox_Open trouvée dans Assets/Animations/Player (chez l'ouvreur comme chez
-- un spectateur, pour jouer le même déroulé). Absente : l'ouverture d'avant, une ligne d'avertissement par session.
local openWarned = false
local function openSequence(ctx: Context): boolean
	if ctx.Pick ~= nil or not UnboxPlan.openSequence() then
		return false
	end
	local name = UnboxPlan.openAction().Anim
	if hasAnim(name) then
		return true
	end
	if not openWarned then
		openWarned = true
		warn(`[Unbox] L-725 : animation {name} absente (Assets/Animations/Player), l'ouverture d'avant est jouée`)
	end
	return false
end

-- Où se tient le perso (HumanoidRootPart) à la place `place` : face au colis ; sur le couvercle, face à la caméra
-- (le haut du colis suit son grossissement).
local function standAt(state: State, place: string): CFrame?
	if place == "Top" then
		local at = boxTop(state) + UP * state.standHeight
		return CFrame.lookAt(at, at + state.base.LookVector)
	end
	return state.stands[place]
end

local function torsoOf(state: State): Vector3?
	local character = characterOf(state)
	local part = if character then character:FindFirstChild("UpperTorso") or character:FindFirstChild("Torso") else nil
	if part and part:IsA("BasePart") then
		return part.Position
	end
	local root = rootOf(state)
	return if root then root.Position else nil
end

-- Hauteur (studs) des pieds au-dessus du sol de l'allée : le plus bas des deux pieds (un coup de pied ne compte pas).
local function feetHeight(state: State): number
	local character = characterOf(state)
	local low = math.huge
	for _, name in { "LeftFoot", "RightFoot" } do
		local foot = if character then character:FindFirstChild(name) else nil
		if foot and foot:IsA("BasePart") then
			low = math.min(low, foot.Position.Y - foot.Size.Y / 2)
		end
	end
	if low == math.huge then
		local root = rootOf(state)
		if root == nil then
			return 0
		end
		low = root.Position.Y - state.standHeight
	end
	return math.max(low - state.base.Position.Y, 0)
end

-- Nuage FX_Unbox_Puff au torse (sans son depuis la vague 75, L-261).
local function puff(state: State)
	local at = torsoOf(state)
	if at then
		spawnFx(state, New.Fx.Puff, CFrame.new(at), nil, nil, true)
	end
end

-- Le perso disparaît en local, chez chaque joueur (LocalTransparencyModifier), puis revient comme avant.
local function hideCharacter(state: State)
	local character = characterOf(state)
	if character == nil then
		return
	end
	for _, d in character:GetDescendants() do
		if (d:IsA("BasePart") or d:IsA("Decal")) and state.hiddenChar[d] == nil then
			pcall(function()
				local any: any = d
				state.hiddenChar[d] = any.LocalTransparencyModifier
				any.LocalTransparencyModifier = 1
			end)
		end
	end
end

local function showCharacter(state: State)
	for inst, before in state.hiddenChar do
		pcall(function()
			(inst :: any).LocalTransparencyModifier = before
		end)
	end
	table.clear(state.hiddenChar)
end

-- Le perso arrive à `place` : les réactions du colis prennent son sens ; l'ouvreur y est posé.
local function arrive(state: State, place: string)
	state.place = place
	state.side = if place == "Other" then -state.side0 else state.side0
	local stand = standAt(state, place)
	local root = rootOf(state)
	if state.ctx.Opener and stand and root then
		pcall(function()
			root.AssemblyLinearVelocity = Vector3.zero
			root.CFrame = stand
		end)
	end
end

-- Pause avant l'action `nextIndex` : à la même place (le colis tremble), ou téléportation (nuage, « swish »).
local function startGap(state: State, nextIndex: number)
	local move = state.moves[nextIndex]
	state.phase = "Gap"
	state.t = 0
	state.teleport = move ~= nil and move.Teleport
	state.teleportStage = 0
	if state.teleport then
		puff(state)
	elseif nextIndex > 1 then
		-- Vague 75 (L-261) : le colis tremble, Unbox_Rattle en boucle, plus fort et plus aigu à chaque pause.
		local step = math.max(nextIndex - 2, 0)
		local rattle = startSound(state, SOUNDS.Rattle, "Gap")
		if rattle then
			local volume = math.min(1 + SOUNDS.RattleVolumeStep * step, SOUNDS.RattleMax)
			local pitch = 1 + SOUNDS.RattlePitchStep * step
			pcall(function()
				rattle.Looped = true
				rattle.Volume *= volume
				rattle.PlaybackSpeed = pitch
			end)
		end
	end
end

-- Téléportation : disparu à Vanish, réapparu d'un coup à la nouvelle place à Appear (second nuage, « pop »), puis le
-- rebond jusqu'à la fin (Step).
local function stepTeleport(state: State)
	local places = New.Places
	local speed = math.max(New.ActionSpeed, 0.1)
	if state.teleportStage == 0 and state.t >= places.Vanish / speed then
		state.teleportStage = 1
		hideCharacter(state)
	end
	if state.teleportStage == 1 and state.t >= places.Appear / speed then
		state.teleportStage = 2
		local move = state.moves[state.index + 1]
		arrive(state, if move then move.Place else state.place)
		showCharacter(state)
		puff(state)
	end
end

-- Chaque image : l'ouvreur reste debout sur le couvercle (le colis local n'a pas de collision) et rebondit à sa
-- réapparition ; la caméra monte avec ses pieds ; BB_UnboxOdds glisse sur le côté quand il est sur le colis.
local function stepPlaces(state: State, dt: number)
	local places = New.Places
	local busy = state.phase == "Action" or state.phase == "Gap"
	if state.ctx.Opener and busy then
		local hold = if state.place == "Top" then standAt(state, "Top") else nil
		if state.phase == "Gap" and state.teleport and state.teleportStage == 2 then
			local speed = math.max(New.ActionSpeed, 0.1)
			local span = math.max((places.Teleport - places.Appear) / speed, 1e-3)
			local f = math.clamp((state.t - places.Appear / speed) / span, 0, 1)
			local base = hold or standAt(state, state.place)
			hold = if base then base + UP * (places.Bounce * math.sin(math.pi * f)) else nil
		end
		local root = rootOf(state)
		if hold and root then
			local frame = hold
			pcall(function()
				root.AssemblyLinearVelocity = Vector3.zero
				root.CFrame = frame
			end)
		end
	end
	if places.Enabled ~= true then
		return
	end
	if state.ctx.Opener then
		local target = math.clamp(places.CameraLift * feetHeight(state), 0, 10)
		state.camLift += (target - state.camLift) * math.min(1, dt * places.CameraLiftSpeed)
	end
	local slide = if state.place == "Top" and busy then places.OddsSlide else 0
	state.slide += (slide - state.slide) * math.min(1, dt * places.OddsSlideSpeed)
	local board = state.board
	if board and not state.revealed then
		board.StudsOffsetWorldSpace = state.boardFrom + state.side0 * state.slide
	end
end

-- a536 (L-504) : demi-largeur (studs) de l'objet à sa taille finale : plus grand côté à plat de son modèle (son
-- orientation à la révélation n'est pas connue ici) × ItemFinalScale ; sans modèle : 1.
local function itemHalfWidth(state: State): number
	local ctx = state.ctx
	local template = itemTemplate(ctx.ItemId)
	local size = Vector3.new(2, 2, 2)
	if template and template:IsA("Model") then
		size = extents(template)
	elseif template and template:IsA("BasePart") then
		size = template.Size
	end
	local scale = ctx.ItemFinalScale or ctx.ItemScale
	return math.max(size.X, size.Z) / 2 * math.max(scale, 0)
end

-- a536 (L-504) : place de fin de l'ouvreur, au sol : D = max(EndStandMin, demi-largeur + EndStandGap) du centre de
-- l'objet, du côté Side s'il a la place, sinon de l'autre ; sinon la plus grande place, au moins demi-largeur +
-- EndStandMinGap ; tourné vers l'objet (même hauteur).
local function endStand(state: State): CFrame
	local foot = state.base.Position
	local half = itemHalfWidth(state)
	local want = math.max(New.EndStandMin, half + New.EndStandGap)
	local probe = foot + UP * 2
	local exclude = excluded(state, state.ctx)
	local function room(direction: Vector3): number
		local hit = raycast(probe, direction * (want + 0.5), exclude, true)
		return if hit then (hit.Position - probe).Magnitude - 0.5 else want
	end
	-- Cantin 28/11, variante A (Features.HugeWeightSize) : au plus EndStandMax studs, même pour un objet géant.
	local cap = New.EndStandMax
	if HUGE_SIZE and type(cap) == "number" and cap > 0 then
		want = math.min(want, math.max(cap, New.EndStandMin))
		half = math.min(half, want - New.EndStandMinGap)
	end
	local direction = state.side0
	local distance = want
	local first = room(direction)
	if first < want then
		local second = room(-direction)
		if second >= want then
			direction = -direction
		else
			if second > first then
				direction = -direction
				first = second
			end
			distance = math.max(first, half + New.EndStandMinGap)
		end
	end
	local at = foot + direction * distance + UP * state.standHeight
	return CFrame.lookAt(at, Vector3.new(foot.X, at.Y, foot.Z))
end

-- a536 (L-504) : après l'éclatement, comme une téléportation (Places : nuage, disparition à Vanish, réapparition à
-- Appear à la place de fin) ; l'ouvreur reste où il était jusqu'à sa disparition.
local function stepEnd(state: State, dt: number)
	if state.endT < 0 then
		return
	end
	state.endT += dt
	local places = New.Places
	local speed = math.max(New.ActionSpeed, 0.1)
	local root = rootOf(state)
	local opener = state.ctx.Opener
	if state.endStage == 0 then
		state.endStage = 1
		puff(state)
	end
	if state.endStage == 1 and state.endT >= places.Vanish / speed then
		state.endStage = 2
		hideCharacter(state)
	end
	if state.endStage <= 2 and opener and root and state.endHold then
		local hold = state.endHold :: CFrame
		pcall(function()
			root.AssemblyLinearVelocity = Vector3.zero
			root.CFrame = hold
		end)
	end
	if state.endStage == 2 and state.endT >= places.Appear / speed then
		state.endStage = 3
		state.endT = -1
		if opener and root then
			local stand = endStand(state)
			pcall(function()
				root.AssemblyLinearVelocity = Vector3.zero
				root.CFrame = stand
			end)
		end
		showCharacter(state)
		puff(state)
	end
end

-- a593 (L-553, L-573 point 2 ; Features.UnboxV5) : charge et éclatement de l'ouverture v5 -----------------------------

-- Marqueurs Land de Unbox_ChargeBrace et Unbox_Burst (L-566) : branchés une seule fois par piste chargée (les pistes
-- viennent du cache trackOf), jamais à chaque lecture ; la scène qui joue la piste en ce moment les reçoit.
local landWired: { [AnimationTrack]: boolean } = setmetatable({}, { __mode = "k" }) :: any
local landScene: State? = nil

local function onLand(state: State, name: string)
	state.lands += 1
	sound(state, V5.LandSounds[name]) -- V0 : vide, muet en attendant les sons du chef VFX
end

local function stopV5(state: State, fade: number)
	local track = state.v5Track
	state.v5Track = nil
	state.v5Anim = nil
	if track then
		pcall(function()
			track:Stop(fade)
		end)
	end
end

-- Joue l'animation `name` du perso de l'ouvreur (la piste v5 d'avant s'arrête dans le même fondu) ; rien chez un
-- spectateur ni sans l'animation.
local function playV5(state: State, name: string, fade: number, looped: boolean?)
	local speed = math.max(New.ActionSpeed, 0.1)
	stopV5(state, fade)
	if not state.ctx.Opener then
		return
	end
	local character = characterOf(state)
	local humanoid = if character then character:FindFirstChildOfClass("Humanoid") else nil
	local animator = if humanoid then humanoid:FindFirstChildOfClass("Animator") else nil
	local animation = AnimPlayer.findAnimation(AnimPlayer.playerFolder(), name)
	if animator == nil or animation == nil then
		return
	end
	local track = trackOf(animator, animation)
	if track == nil then
		return
	end
	local loaded: AnimationTrack = track
	if not landWired[loaded] then
		landWired[loaded] = true
		pcall(function()
			loaded:GetMarkerReachedSignal("Land"):Connect(function()
				local scene = landScene
				if scene and not scene.destroyed and scene.v5Track == loaded then
					onLand(scene, name)
				end
			end)
		end)
	end
	landScene = state
	state.v5Track = loaded
	state.v5Anim = name
	pcall(function()
		if looped then
			loaded.Looped = true
		end
		loaded:Play(fade)
		loaded.TimePosition = 0 -- piste réutilisée : toujours du début
		loaded:AdjustSpeed(speed)
	end)
end

-- Le geste de la masse est fini : l'outil quitte la main, ChargeBrace commence (la masse s'efface dans son fondu).
local function startCharge(state: State)
	stopTrack(state, V5.BraceFade)
	dropTool(state)
	dropMark(state)
	stopSounds(state, nil)
	state.phase = "Charge"
	state.t = 0
	state.holdStarted = false
	playV5(state, V5.BraceAnim, V5.BraceFade)
end

-- L'éclatement : ChargeHold arrêtée, Burst jouée, le colis éclate (burst : effets, voile, compteur caché, évènement).
local function burstV5(state: State)
	playV5(state, V5.BurstAnim, V5.BurstFade)
	burst(state)
end

-- Chaque image de la charge : ChargeHold après ChargeBrace, de plus en plus vite (k de 0 à 1) ; le colis tremble
-- (poseBox) ; le compteur « ×N LUCK » finit sa montée à la fin de la charge, puis l'éclatement (l'image suivante, pour
-- que la valeur d'arrivée soit montrée).
local function stepCharge(state: State)
	local speed = math.max(New.ActionSpeed, 0.1)
	local charge = state.chargeTime
	local k = if charge > 0 then math.clamp(state.t / charge, 0, 1) else 1
	if not state.holdStarted then
		local length = V5.BraceTime
		local track = state.v5Track
		if track and state.v5Anim == V5.BraceAnim then
			local ok, value = pcall(function(): number
				return track.Length
			end)
			if ok and value > 0 then
				length = value
			end
		end
		if state.t >= length / speed - V5.HoldFade then
			state.holdStarted = true
			playV5(state, V5.HoldAnim, V5.HoldFade, true)
		end
	end
	local hold = state.v5Track
	if hold and state.v5Anim == V5.HoldAnim then
		pcall(function()
			hold:AdjustSpeed((1 + V5.HoldSpeedUp * k) * speed)
		end)
	end
	local climbing = state.counter and state.luckShown and state.climbP < 1 and state.climbTo > state.climbShown + 1e-9
	if climbing then
		if not state.climbOn then
			state.climbOn = true
			state.climbP = 0
		end
		state.climbRate = (1 - state.climbP) / math.max(charge - state.t, 1e-3)
	end
	if state.t >= charge and not climbing then
		burstV5(state)
	end
end

-- Distance (studs, à plat) du centre de l'objet en dessous de laquelle le perso serait dans l'objet grossi : demi-largeur
-- (bornée comme endStand, variante A) + EndStandMinGap.
local function endNeed(state: State): number
	local half = itemHalfWidth(state)
	local cap = New.EndStandMax
	if HUGE_SIZE and type(cap) == "number" and cap > 0 then
		half = math.min(half, math.max(cap, New.EndStandMin) - New.EndStandMinGap)
	end
	return half + New.EndStandMinGap
end

-- Après l'éclatement : à la fin de Burst (sa durée, sinon V5.BurstTime), l'ouvreur recule de V5.BackStep studs, à
-- l'opposé du colis. Espacement v2 : s'il serait encore dans l'objet grossi, le nuage de la place de fin (stepEnd).
local function stepBurstV5(state: State, dt: number)
	if state.burstT < 0 then
		return
	end
	state.burstT += dt
	local speed = math.max(New.ActionSpeed, 0.1)
	local track = state.v5Track
	local played = track ~= nil and state.v5Anim == V5.BurstAnim
	local length = V5.BurstTime
	if track and played then
		local ok, value = pcall(function(): number
			return track.Length
		end)
		if ok and value > 0 then
			length = value
		end
	end
	if state.burstT < length / speed then
		return
	end
	state.burstT = -1
	state.backStepped = true
	if played then
		stopV5(state, 0)
	end
	local root = rootOf(state)
	if root == nil then
		return
	end
	local away = flat(root.Position - state.base.Position) or state.side
	if state.ctx.Opener and played then
		pcall(function()
			root.AssemblyLinearVelocity = Vector3.zero
			root.CFrame += away * V5.BackStep
		end)
	end
	if state.spacing then
		local offset = root.Position - state.base.Position
		if Vector3.new(offset.X, 0, offset.Z).Magnitude < endNeed(state) then
			state.endT = 0
			state.endStage = 0
			state.endHold = root.CFrame
		end
	end
end

local function endAction(state: State)
	if state.phase ~= "Action" then
		return
	end
	momentFort(state) -- au plus tard à la fin de l'action
	if state.phase ~= "Action" then
		return -- dernière action : le colis a éclaté
	end
	if state.v5 and state.index >= #state.moves then
		startCharge(state) -- a593 (L-573) : le geste de la masse est fini
		return
	end
	stopTrack(state, 0.1)
	dropTool(state)
	dropMark(state)
	stopSounds(state, nil) -- vague 75 (L-261) : les sons de l'action s'arrêtent en fondu
	startGap(state, state.index + 1)
end

local function stepAction(state: State, dt: number)
	local action = state.moves[state.index].Action
	local fx = state.runFx
	if fx then
		state.runLeft -= dt
		if state.runLeft <= 0 then
			state.runLeft = state.runEvery
			emitAll(fx, colorOf(state.tier))
		end
	end
	if state.mode == "Anim" then
		local track = state.track
		if track == nil then
			state.mode = "Fallback"
			state.t = 0
			return
		end
		if track.Length <= 0 then
			if state.t >= RevealConfig.AnimLoadWait then
				stopTrack(state, 0)
				state.mode = "Fallback"
				state.t = 0
			end
			return
		end
		if state.trackStopped or (not track.IsPlaying and state.t > 0.1) or state.t >= UnboxPlan.actionLimit(action) then
			endAction(state)
		elseif state.v5 and state.index >= #state.moves then
			-- a593 (L-573) : la masse est jouée en entier ; ChargeBrace part dans son fondu, sur la fin du geste.
			local ok, left = pcall(function(): number
				return if track.IsPlaying and track.Length > 0 then (track.Length - track.TimePosition) / math.max(New.ActionSpeed, 0.1) else math.huge
			end)
			if ok and left <= V5.BraceFade then
				endAction(state)
			end
		end
		return
	end
	local duration = UnboxPlan.actionTime(action)
	local cfg = SOUNDS.Actions[action.Id]
	if cfg and cfg.Top and cfg.TopAt and not state.topDone and state.t >= cfg.TopAt * duration then
		state.topDone = true -- vague 75 (L-261) : instant de repli du marqueur Top
		sound(state, cfg.Top)
	end
	for index, at in action.Impacts do
		if state.phase == "Action" and index > state.impacts and state.t >= at * duration then
			onImpact(state)
		end
	end
	if state.phase == "Action" and state.t >= duration then
		endAction(state)
	end
end

-- Place du colis, du perso et de la caméra -------------------------------------------------------------------------

local function insideBounds(store: Model?, point: Vector3): boolean
	local bounds = if store then store:FindFirstChild("Bounds", true) else nil
	if bounds == nil or not bounds:IsA("BasePart") then
		return true
	end
	local at = bounds.CFrame:PointToObjectSpace(point)
	return math.abs(at.X) <= bounds.Size.X / 2 and math.abs(at.Z) <= bounds.Size.Z / 2
end

-- Sol sous `point` : rayon vers le bas depuis la hauteur de l'emplacement, sinon le bas de Bounds, sinon `point`.
local function floorUnder(ctx: Context, point: Vector3, exclude: { Instance }): number
	local hit = raycast(point + UP, -UP * (New.FloorProbe + 1), exclude, true)
	if hit then
		return hit.Position.Y
	end
	local store = ctx.Store
	local bounds = if store then store:FindFirstChild("Bounds", true) else nil
	if bounds and bounds:IsA("BasePart") then
		return bounds.Position.Y - bounds.Size.Y / 2
	end
	return point.Y
end

-- Où poser le colis au sol : depuis l'emplacement du rayon, la direction dégagée qui descend le plus bas, dans le
-- magasin (face avant de l'emplacement d'abord, puis vers le centre du magasin, puis les autres côtés).
local function place(ctx: Context): (Vector3, Vector3)
	local slot = ctx.SlotFrame
	local exclude = excluded(nil, ctx)
	local candidates: { Vector3 } = {}
	for _, v in { slot.LookVector, ctx.AisleHint, -slot.LookVector, slot.RightVector, -slot.RightVector } do
		local direction = flat(v)
		if direction then
			table.insert(candidates, direction)
		end
	end
	if #candidates == 0 then
		candidates = { Vector3.new(0, 0, -1) }
	end
	local need = New.BoxOut + New.BoxClear
	local origin = slot.Position + UP
	local best: Vector3? = nil
	local bestFloor = math.huge
	local widest, widestFree = candidates[1], -1
	for _, direction in candidates do
		local hit = raycast(origin, direction * (need + 4), exclude, true)
		local free = if hit then (hit.Position - origin).Magnitude else need + 4
		if free > widestFree then
			widest, widestFree = direction, free
		end
		local point = slot.Position + direction * New.BoxOut
		if free >= need and insideBounds(ctx.Store, point) then
			local y = floorUnder(ctx, point, exclude)
			if y < bestFloor - 0.25 then
				best, bestFloor = direction, y
			end
		end
	end
	local direction = best or widest
	local out = if best then New.BoxOut else math.clamp(widestFree - New.BoxClear, math.min(New.BoxOutMin, New.BoxOut), New.BoxOut)
	local point = slot.Position + direction * out
	local y = if best then bestFloor else floorUnder(ctx, point, exclude)
	return Vector3.new(point.X, y, point.Z), direction
end

-- L-894 (Features.UnboxChestV5, Reveal/Chest) : où poser le colis au sol de l'allée, la même règle que cette ouverture
-- (lit SlotFrame, AisleHint, Store, ShelfBox et Folder de `ctx`).
function Unbox.Place(ctx: Context): (Vector3, Vector3)
	return place(ctx)
end

-- Sphère lancée de `origin` le long de `direction` (Workspace:Spherecast), sans tenir compte de CanCollide ; nil sans
-- contact (ou dans un faux Workspace de banc qui ne la connaît pas).
local function spherecast(origin: Vector3, radius: number, direction: Vector3, exclude: { Instance }): RaycastResult?
	local ok, result = pcall(function(): RaycastResult?
		local params = RaycastParams.new()
		params.FilterType = Enum.RaycastFilterType.Exclude
		params.FilterDescendantsInstances = exclude
		return Workspace:Spherecast(origin, radius, direction, params)
	end)
	return if ok then result else nil
end

-- a449 (testeur 1, 24/11, bande grise en haut de l'écran) : le rayon de Clear ne suit que l'axe de la vue ; il passait
-- entre deux planches du rayon d'en face et la caméra de la révélation (14 studs pour l'objet de base ×2) finissait
-- DANS ce rayon, sous sa planche du haut. Une sphère de rayon CAM.Room suit le même trajet : touchée assez loin, la
-- caméra s'arrête devant (Margin) ; plus près que MinDistance, elle reste où le rayon l'a mise (rien de plus caché).
-- a451 (Play de fusion101) : une pièce frôlée plus près que MinDistance (le sol sous un petit objet : la sphère part
-- de son point visé, à moins de Room du sol ; le bord d'un rayon) ne coupait plus seulement ce contact : elle arrêtait
-- tout le test, et le meuble d'en face, plus loin sur le trajet, n'était jamais vu. Elle est maintenant écartée comme un
-- volume invisible (la ligne de vue est déjà dégagée par clearLine), et la sphère continue.
local ROOM_TRIES = 12 -- contacts écartés au plus (sol en dalles, bords de rayon, volumes invisibles) avant d'abandonner
local function roomy(state: State, cam: Vector3, focus: Vector3): Vector3
	local radius = CAM.Room
	local offset = cam - focus
	if type(radius) ~= "number" or radius <= 0 or offset.Magnitude < 1e-3 then
		return cam
	end
	local exclude = excluded(state, state.ctx)
	for _ = 1, ROOM_TRIES do
		local hit = spherecast(focus, radius, offset, exclude)
		if hit == nil then
			return cam
		end
		local part = hit.Instance
		if part:IsA("BasePart") and part.Transparency >= 0.95 then
			table.insert(exclude, part) -- volume invisible : ne gêne pas la vue
			continue
		end
		if hit.Distance - CAM.Margin >= CAM.MinDistance then
			return focus + offset.Unit * (hit.Distance - CAM.Margin)
		end
		table.insert(exclude, part) -- frôlé tout près : ni recul, ni pièce cachée ; on cherche plus loin
	end
	return cam
end

-- Vue dégagée du point `focus` vers `from` (ouvreur) : un obstacle assez loin rapproche la caméra devant lui ; plus
-- près que MinDistance, il devient transparent pour ce joueur jusqu'à la fin de la scène (L-234). Puis (a449) la
-- caméra n'entre dans aucun meuble (roomy).
local function clearLine(state: State, from: Vector3, focus: Vector3): Vector3
	local offset = from - focus
	local distance = offset.Magnitude
	if distance < 1e-3 then
		return from
	end
	for _ = 1, 6 do
		local hit = raycast(focus, offset, excluded(state, state.ctx), false)
		if hit == nil then
			return from
		end
		local part = hit.Instance
		if not part:IsA("BasePart") or #state.ignored + #state.seeThrough >= CAM.MaxHidden * 2 then
			return from
		end
		if part.Transparency >= 0.95 then
			table.insert(state.ignored, part) -- volume invisible : ni mur, ni rien à cacher
			continue
		end
		local reach = (hit.Position - focus).Magnitude
		if reach - CAM.Margin >= CAM.MinDistance then
			return focus + offset.Unit * (reach - CAM.Margin)
		end
		if #state.seeThrough >= CAM.MaxHidden then
			return from
		end
		table.insert(state.seeThrough, part)
		state.ctx.Hide(part)
	end
	return from
end

-- Cantin 10/12 (UnboxHideShelves) : points que la caméra doit voir : le point visé, le milieu du colis, le torse du perso.
local function viewTargets(state: State, focus: Vector3): { Vector3 }
	local targets = { focus, (state.base.Position + boxTop(state)) / 2 }
	local torso = torsoOf(state)
	if torso then
		table.insert(targets, torso)
	end
	return targets
end

function Unbox.Clear(state: State, from: Vector3, focus: Vector3): Vector3
	if not state.ctx.Opener or state.destroyed then
		return from
	end
	local shelves = state.shelves
	if shelves == nil or HideShelves == nil then
		return roomy(state, clearLine(state, from, focus), focus)
	end
	-- Cantin 10/12 (Features.UnboxHideShelves, Reveal/HideShelves) : la caméra garde sa place d'avant (`from`) : les
	-- meubles du magasin qui coupent la vue depuis là (et celui juste derrière elle, Room) sont traversés par clearLine
	-- et roomy (ni rapprochée devant eux, ni pièce cachée une à une), puis ceux de la vue sont cachés en entier depuis
	-- la place retenue (un mur, jamais caché, peut encore rapprocher la caméra : seuls les meubles entre elle et la
	-- scène le sont alors).
	local targets = viewTargets(state, focus)
	local okLook, skip = pcall(HideShelves.Look, shelves, from, targets, CAM.Room)
	state.shelfSkip = if okLook and type(skip) == "table" then skip else nil
	local cam = roomy(state, clearLine(state, from, focus), focus)
	state.shelfSkip = nil
	pcall(HideShelves.Claim, shelves, cam, targets)
	return cam
end

-- Caméra de l'ouvreur pendant l'ouverture : côté allée, le colis et le perso de profil.
function Unbox.CameraTarget(state: State): CFrame
	local aisle = state.base.LookVector
	local foot = state.base.Position
	-- Vague 74 : la caméra reste du côté de la première place, et monte avec les pieds du perso (L-258).
	local focus = foot + state.side0 * (New.StandSide * 0.5) + UP * (CAM.LookHeight + state.camLift)
	-- L-772 (colis agrandis) : la caméra recule si le colis montré (et la cote au-dessus, FitTop.Room) dépasse FitTop.Share
	-- de la moitié haute de l'image ; un colis jusqu'à 3,5 studs sans amélioration : Distance, comme avant.
	local distance = CAM.Distance
	local fit = CAM.FitTop
	if type(fit) == "table" then
		local top = state.boxHeight * math.max(state.tierScale, 1) + fit.Room - CAM.LookHeight
		local need = top / (fit.Share * math.tan(math.rad(fit.Fov) / 2))
		distance = math.max(distance, math.min(need, fit.Max))
	end
	local from = focus + aisle * distance + UP * (CAM.Height - CAM.LookHeight)
	return CFrame.lookAt(Unbox.Clear(state, from, focus), focus)
end

local function placeCharacter(state: State)
	local ctx = state.ctx
	local exclude = excluded(nil, ctx)
	local foot = state.base.Position
	local aisle = state.base.LookVector
	local right = aisle:Cross(UP)
	local side = right
	local probe = foot + UP * 2
	-- a491 (L-429 point 2) : colis de l'ouverture agrandi (OPEN_BOX_HEIGHT) : le perso se tient au moins à la moitié de
	-- sa plus grande largeur + 1 stud (la moitié du perso) du centre, pour ne pas entrer dedans. Coupé : StandSide.
	local standSide = New.StandSide
	local shownBox = state.box
	if state.spacing and shownBox ~= nil then
		-- a536 (L-502) : espacement v2 : StandSide, ou la demi-largeur du colis dans l'axe du perso + StandFaceGap.
		local ok, frame, size = pcall(function()
			return shownBox:GetBoundingBox()
		end)
		if ok and typeof(frame) == "CFrame" and typeof(size) == "Vector3" then
			local half = (math.abs(frame.RightVector:Dot(right)) * size.X
				+ math.abs(frame.UpVector:Dot(right)) * size.Y
				+ math.abs(frame.LookVector:Dot(right)) * size.Z) / 2
			standSide = math.max(standSide, half + New.StandFaceGap)
		end
	elseif OPEN_BOX_HEIGHT ~= nil and shownBox ~= nil and not state.noFloor then -- L-896
		local size = extents(shownBox)
		standSide = math.max(standSide, math.max(size.X, size.Z) / 2 + 1)
	end
	local reach = standSide + 1.5
	local hitRight = raycast(probe, right * reach, exclude, true)
	local hitLeft = raycast(probe, -right * reach, exclude, true)
	local freeRight = if hitRight then (hitRight.Position - probe).Magnitude else reach
	local freeLeft = if hitLeft then (hitLeft.Position - probe).Magnitude else reach
	local free, other = freeRight, freeLeft
	if freeLeft > freeRight + 0.25 then
		side = -right
		free, other = freeLeft, freeRight
	end
	state.side = side
	state.side0 = side
	local root = rootOf(state)
	if root == nil then
		return
	end
	local character = characterOf(state)
	local humanoid = if character then character:FindFirstChildOfClass("Humanoid") else nil
	local height = if humanoid then humanoid.HipHeight + root.Size.Y / 2 else 3
	state.standHeight = height
	local function standOn(direction: Vector3, room: number): CFrame
		local at = foot + direction * math.min(standSide, math.max(room, 1.5) - 0.5) + UP * height
		return CFrame.lookAt(at, Vector3.new(foot.X, at.Y, foot.Z))
	end
	local stand = standOn(side, free)
	state.stand = stand
	state.stands = { Side = stand, Other = standOn(-side, other) } -- vague 74 (L-258) : de l'autre côté du colis
	if ctx.Opener then
		pcall(function()
			root.AssemblyLinearVelocity = Vector3.zero
			root.CFrame = stand
		end)
	end
end

-- a421 (L-316) : ce qui dessine le vrai colis hors de ses pièces (cachées par ctx.Hide), quel qu'en soit le nom ou la
-- forme : contour (Highlight), arêtes (SelectionBox, ou tout autre adornement GuiBase3d), étiquette (BB_Box, ou tout
-- autre Gui), effets, décalques. Propriété qui l'éteint et sa valeur éteinte ; nil : rien à éteindre.
local function muteRule(inst: Instance): (string?, any)
	if
		inst:IsA("Highlight")
		or inst:IsA("LayerCollector")
		or inst:IsA("ParticleEmitter")
		or inst:IsA("Beam")
		or inst:IsA("Trail")
		or inst:IsA("Light")
	then
		return "Enabled", false
	elseif inst:IsA("GuiBase3d") then
		return "Visible", false
	elseif inst:IsA("Decal") then -- Texture compris
		return "LocalTransparencyModifier", 1
	end
	return nil, nil
end

local function mute(state: State, inst: Instance)
	if state.muted[inst] ~= nil or state.destroyed then
		return
	end
	local property, off = muteRule(inst)
	if property == nil then
		return
	end
	local target: any = inst
	state.muted[inst] = { property = property, off = off, was = target[property] }
	target[property] = off
end

-- API --------------------------------------------------------------------------------------------------------------

function Unbox.Begin(ctx: Context): State
	local point, aisle = place(ctx)
	local anchor = Instance.new("Part")
	anchor.Name = "UnboxAnchor"
	anchor.Size = Vector3.new(0.2, 0.2, 0.2)
	anchor.Transparency = 1
	anchor.Anchored = true
	anchor.CanCollide = false
	anchor.CanQuery = false
	anchor.CanTouch = false
	anchor.CFrame = CFrame.new(point)
	anchor.Parent = ctx.Folder
	local first = ctx.Plan.Steps[1]
	local home = ctx.SlotFrame
	local shelfBox = ctx.ShelfBox
	if shelfBox and shelfBox:IsA("PVInstance") then
		home = shelfBox:GetPivot()
	end
	local spacing = featureOn("UnboxSpacingV2") -- a536 (L-502, L-504)
	local v5 = UnboxPlan.v5() -- a593 (L-573 point 2)
	local seq = openSequence(ctx) -- L-725 : la séquence de Clément remplace les actions, la charge v5 comprise
	if seq then
		v5 = false
	end
	local state: State = {
		ctx = ctx,
		phase = "Intro",
		t = 0,
		events = {},
		base = CFrame.lookAt(point, point + aisle),
		side = aisle:Cross(UP),
		stand = nil,
		side0 = aisle:Cross(UP),
		stands = {},
		standHeight = 3,
		-- a593 : ouverture v5, jamais sur le colis (ni Stomp ni Slam) et le repli codé de New.V5.Actions.
		-- L-725 : la séquence, une seule action (Unbox_Open) à la place Side.
		moves = if seq
			then { { Action = UnboxPlan.openAction(), Place = "Side", Teleport = false } }
			elseif v5
			then UnboxPlan.moves(ctx.Plan, false, false, true)
			else UnboxPlan.moves(ctx.Plan, hasAnim(New.Places.Stomp.Anim), hasAnim(New.Places.Slam.Anim)),
		place = "Side",
		teleport = false,
		teleportStage = 0,
		hiddenChar = {},
		camLift = 0,
		slide = 0,
		boardFrom = Vector3.zero,
		home = home,
		floor = CFrame.new(point) * home.Rotation,
		box = nil,
		boxScale0 = 1,
		-- L-772 : mesurée sur le colis du rayon (repli : celle du bloc V0) ; reprise sur le colis montré par buildBox.
		boxHeight = if shelfBox and shelfBox:IsA("Model") then extents(shelfBox).Y else 1.6,
		tierScale = 1,
		spacing = spacing,
		noFloor = noFloor(), -- L-896
		-- L-725 : avec la séquence, le colis garde la taille de son modèle jusqu'à sa croissance (stepSwell).
		grown = not (spacing and New.GrowAt == "TopTeleport") and not seq,
		growPending = 1,
		endT = -1,
		endStage = 0,
		endHold = nil,
		appliedScale = 1,
		lid = nil,
		lidOffset = CFrame.identity,
		tapes = {},
		anchor = anchor,
		board = nil,
		boardOffset = 0,
		oddsLabel = nil,
		rarityLabel = nil,
		upgradeLabel = nil,
		oddsScale = nil,
		odds = 1,
		oddsFrom = 1,
		oddsTo = 1,
		oddsT = -1,
		luckShown = false,
		hitsShown = 0,
		hitImpacts = 0,
		hitOffset = 0,
		tickPop = -1,
		tierStyle = nil,
		oddsPop = 1,
		oddsTicks = 0,
		counter = featureOn("UnboxCounterV2"), -- L-567
		luckIcon = nil,
		oddsHome = nil,
		climbOn = false,
		climbP = 0,
		climbRate = 0,
		climbTime = 0,
		climbFrom = 1,
		climbTo = 1,
		climbEnd = 1,
		climbShown = 1,
		counterHidden = false,
		upgradeLeft = 0,
		finalLeft = 0,
		tier = first.Rarity,
		index = 0,
		mode = "Fallback",
		track = nil,
		trackStopped = false,
		connections = {},
		impacts = 0,
		strong = false,
		tool = nil,
		toolOffset = CFrame.identity,
		toolGrip = CFrame.identity,
		toolGripOn = featureOn("UnboxToolGrip"),
		mark = nil,
		runFx = nil,
		runEvery = 0.06,
		runLeft = 0,
		react = nil,
		reactT = 0,
		reactForce = 1,
		junk = {},
		junkIndex = 0,
		timed = {},
		silhouette = nil,
		silhouetteIndex = 0,
		silhouetteCount = math.max((rarityOf(ctx.Rarity) or Rarities.List[1]).Order, 1),
		silhouetteHome = CFrame.new(point),
		roll = nil,
		rollIds = {},
		rollModels = {},
		rollIndex = 0,
		rollSounds = {},
		rollCut = false,
		rollJolted = false,
		rollValues = nil,
		rollLabel = nil,
		rollCount = nil,
		rollCountShown = 0,
		spin = 0,
		zoom = { value = 0, target = 0, hold = 0 },
		edge = { value = 0, target = 0, hold = 0 },
		edgeColor = WHITE,
		edgeLabel = nil,
		edgeScreen = nil,
		edgeWasEnabled = false,
		baseFov = nil,
		seeThrough = {},
		ignored = {},
		shelves = nil,
		shelfSkip = nil,
		muted = {},
		shelfAdded = nil,
		recoilLeft = 0,
		revealed = false,
		released = false,
		destroyed = false,
		running = {},
		fading = {},
		queue = {},
		queueLeft = 0,
		queueStop = nil,
		topDone = false,
		smoked = false,
		created = { anchor },
		v5 = v5,
		chargeTime = if v5 then UnboxPlan.chargeTime(ctx.Rarity) else 0, -- a593 (L-553) : selon la rareté gagnée
		v5Track = nil,
		v5Anim = nil,
		holdStarted = false,
		burstT = -1,
		backStepped = false,
		lands = 0,
		seq = seq,
		swellCount = if seq then UnboxPlan.swellStages(#ctx.Plan.Steps) else 0,
		swellGap = if seq then UnboxPlan.swellGap() else 0,
		swellIndex = 0,
		crate = nil,
	}
	-- a536 (L-502) : le colis grossit dans le nuage de la téléportation sur le couvercle avant Unbox_Slam : après un
	-- Stomp sur le couvercle, la dernière action y est aussi précédée d'une téléportation (Top à Top).
	local lastMove = state.moves[#state.moves]
	if not state.grown and #state.moves >= 2 and lastMove and lastMove.Place == "Top" and not lastMove.Teleport then
		state.moves[#state.moves] = { Action = lastMove.Action, Place = lastMove.Place, Teleport = true }
	end
	-- a523 (L-462) : Impacts attendus avant le coup final (ceux de la Config : les mêmes chez tous les joueurs).
	for index = 1, #state.moves - 1 do
		state.hitImpacts += #state.moves[index].Action.Impacts
	end
	if not state.noFloor and scaledByModel(ctx) then
		state.noFloor = true -- lot A, F-023 : colis à l'échelle de sa rareté (BoxScale), sans plancher
	end
	buildBox(state)
	local crateCtx = ctx.Crate
	if seq and crateCtx ~= nil then
		-- L-789 : la caisse grandit en proportion de l'objet qu'elle contient : plus grand côté de l'objet à sa taille finale
		-- (ctx.ItemFinalScale ; objet sans modèle : illisible, montée coupée comme un tout petit objet), hauteur du colis
		-- montré ; durée selon le poids, cette taille et la rareté ; les étapes de croissance se partagent la durée.
		local template = itemTemplate(ctx.ItemId)
		local size: Vector3? = if template and template:IsA("Model")
			then extents(template)
			elseif template and template:IsA("BasePart") then template.Size
			else nil
		local side = if size then math.max(size.X, size.Y, size.Z) * math.max(ctx.ItemFinalScale or ctx.ItemScale, 0) else 0
		local target, tiny = UnboxPlan.crateTarget(side, state.boxHeight)
		local window = UnboxPlan.crateWindow(crateCtx.Weight, side, state.boxHeight, ctx.Rarity)
		state.crate = {
			target = target,
			window = window,
			hold = UnboxPlan.crateHold(tiny, crateCtx.Word),
			tiny = tiny,
			side = side,
			topT = nil,
		}
		state.swellGap = window / math.max(state.swellCount, 1)
	end
	if UnboxPlan.prevZone() then
		-- L-600 (Clément 02/12, Cantin 05/12) : en zone N ≥ 2 (zone du magasin, sinon celle de l'échelle de la scène), tous
		-- les objets de la zone N − 1, du plus courant au plus rare, chacun avec son « 1 IN » sans mutation (à l'échelle
		-- de sa zone si la scène en a une), puis l'objet gagné. Zone 1 ou inconnue, zone d'avant vide : comme avant.
		local store = ctx.Store
		local zoneAttr = if store then store:GetAttribute("Zone") else nil
		local zone: number? = if type(zoneAttr) == "number" then zoneAttr elseif ctx.Scale then ctx.Scale.Zone else nil
		local byRarity: any = if zone and zone >= 2 then (Items.ByZone :: any)[zone - 1] else nil
		if byRarity then
			local list: { UnboxPlan.Shadow } = {}
			for _, info in Rarities.List do
				for _, item in byRarity[info.Id] or {} do
					if not item.TutorialOnly and not item.OutOfDraw then
						local ok, oneIn = pcall(function(): any
							return if ItemOdds then ItemOdds.OneIn(item.Id, nil) else nil
						end)
						table.insert(list, { Id = item.Id, OneIn = if ok and type(oneIn) == "number" and oneIn > 0 then oneIn else nil })
					end
				end
			end
			if #list > 0 then
				local shadows: { { Id: string, Shown: number? } } = {}
				for _, entry in UnboxPlan.prevZoneOrder(list) do
					local oneIn = entry.OneIn
					table.insert(shadows, {
						Id = entry.Id,
						Shown = if oneIn then UnboxPlan.itemOddsShown((zone :: number) - 1, oneIn, ctx.Scale) else nil,
					})
				end
				state.shadows = shadows
				state.silhouetteCount = #shadows + 1
				state.silhouetteStep = UnboxPlan.prevZoneStep(#shadows + 1)
			end
		end
	end
	-- Cantin 06/12 (Features.UnboxItemRoll) : défilement d'objets à la place des silhouettes, dans leur temps (coupé : rien).
	setupRoll(state)
	local roll = state.roll
	if roll and SmokeClear and featureOn("UnboxSmokeClear") then
		-- Cantin 08/12 : la fumée de l'éclatement vit jusqu'au premier objet au plus (Reveal/SmokeClear).
		state.smoke = SmokeClear.scene(New.ItemRoll.SmokeClear, { New.Fx.Burst, New.Fx.GiantBurst }, New.BurstHold + (roll.Times[1] or 0), New.FxEmit)
	end
	if featureOn("BoxFitsItem") then
		-- L-601 (Clément 02/12 : « la boîte doit être proportionnelle à l'item ») : plus grand côté de l'objet à sa taille
		-- de révélation (ctx.ItemScale), × New.BoxFit.Ratio ; objet sans modèle : la taille d'avant.
		local template = itemTemplate(ctx.ItemId)
		local size: Vector3? = if template and template:IsA("Model")
			then extents(template)
			elseif template and template:IsA("BasePart") then template.Size
			else nil
		if size then
			local side = math.max(size.X, size.Y, size.Z) * math.max(ctx.ItemScale, 0) * New.BoxFit.Ratio
			state.boxFit = if side > 0 then side else nil
		end
	end
	buildBoard(state)
	placeCharacter(state)
	if ctx.Opener and HideShelves ~= nil and featureOn("UnboxHideShelves") then
		-- Cantin 10/12 (Reveal/HideShelves) : meubles du magasin de l'ouverture seulement ; jamais le colis (sa copie, le
		-- vrai), ni un personnage, ni un meuble qui contiendrait le pied du colis ou le perso.
		local keep = { point + UP * 0.5 }
		for _, stand in state.stands do -- places Side et Other du perso
			table.insert(keep, stand.Position)
		end
		local ok, session = pcall(HideShelves.New, { store = ctx.Store, floorY = point.Y, keep = keep, exclude = excluded(nil, ctx) })
		state.shelves = if ok then session else nil
	end
	local pick, resume = ctx.Pick, ctx.Resume
	if pick ~= nil then
		-- L-604 : scène de crochetage : le compteur part de ×1 (buildBoard) et monte tout de suite à la luck de base de
		-- l'ouverture ; ensuite à chaque test réussi (Unbox.SetPickLuck). À l'échelle d'une zone, où la luck de base se
		-- montre déjà plus haut que ×1 : montée de départ depuis ×1 (pickRise, règle du 29/11).
		if ctx.Scale ~= nil and state.luckShown and UnboxPlan.pickLuckShown(pick.Luck, ctx.Scale) > 1 + 1e-6 then
			pick.Rise = 0
			pickRoll(state, pick.Luck)
			showOdds(state, state.odds, 1)
		else
			pickRoll(state, pick.Luck)
		end
	elseif resume ~= nil then
		-- L-604 : cinématique qui suit une scène de crochetage. Pas d'Intro : le colis est déjà au sol de l'allée (la
		-- 1re action part à la prochaine image). Le perso reste à la place où la scène l'a laissé : s'il n'est pas à
		-- celle de la 1re action, il y va par la téléportation habituelle (nuage). Le compteur repart de ce que la scène
		-- montrait et finit sur la luck du plan (la luck finale : base + crochetage), puis n'en bouge plus.
		state.t = New.Intro
		local first = state.moves[1]
		local place = resume.Place
		if first and place ~= nil and place ~= first.Place and (place == "Other" or place == "Top") and standAt(state, place) ~= nil then
			arrive(state, place)
			state.moves[1] = { Action = first.Action, Place = first.Place, Teleport = true }
		end
		local final = math.max(ctx.Plan.Luck or 1, 1)
		local from = math.clamp(resume.Luck or final, 1, final)
		if state.luckShown then
			state.oddsT = -1
			showOdds(state, from)
		else
			state.odds = from
		end
		pickRoll(state, final)
	end
	if shelfBox then
		-- Le vrai colis est caché en local, mais son étiquette et son contour se verraient encore sur le rayon.
		-- ShelfBoxController les rallume selon la distance : ils sont rééteints à chaque image (Unbox.Step).
		-- a421 (L-316) : tout ce qui le dessine hors de ses pièces, quel qu'en soit le nom ou la forme (muteRule), même
		-- ajouté pendant la scène ; remis à la fin (Unbox.Destroy).
		mute(state, shelfBox)
		for _, d in shelfBox:GetDescendants() do
			mute(state, d)
		end
		state.shelfAdded = shelfBox.DescendantAdded:Connect(function(d: Instance)
			mute(state, d)
		end)
	end
	if ctx.Opener then
		local camera = Workspace.CurrentCamera
		if camera then
			state.baseFov = camera.FieldOfView
		end
		local gui = Players.LocalPlayer:FindFirstChildOfClass("PlayerGui")
		local screen = if gui then gui:FindFirstChild(New.EdgeScreen) else nil
		local glow = if screen then Find.path(screen, New.EdgeGlow) else nil
		if screen and screen:IsA("ScreenGui") and glow and glow:IsA("ImageLabel") then
			state.edgeScreen = screen
			state.edgeLabel = glow
			state.edgeWasEnabled = screen.Enabled
			glow.ImageTransparency = 1
			screen.Enabled = true
		end
	end
	if ctx.Direct == true and pick == nil and resume == nil then
		-- L-941 : ouverture du tuto. La copie du colis est retirée dans l'image de sa création (jamais montrée), BB_UnboxOdds
		-- passe à la cote comme à l'éclatement (sans le coup qui casse), et la scène part de la fin de l'éclatement : à la
		-- prochaine image, le défilement. Le perso est déjà à sa place (placeCharacter).
		dropBox(state)
		burstBoard(state, true)
		state.phase = "Burst"
		state.t = New.BurstHold
		table.insert(state.events, "Burst")
	end
	poseBox(state, 0)
	return state
end

-- L-567 (compteur v2) : croissance du compteur avec la caisse, 1 + (croissance − 1) × CounterGrow, tant qu'il montre la
-- chance ; 1 sinon (et toujours 1 compteur v2 coupé).
local function counterGrow(state: State): number
	if not (state.counter and state.luckShown) then
		return 1
	end
	return math.max(1 + (state.tierScale - 1) * New.CounterGrow, 0.1)
end

-- Palier montré : celui de LuckTierStyle, sinon la puissance de 10 (les paliers de Clément vont de 1 à 1T, ×10).
local function tierAt(state: State, shown: number): number
	local styler = state.tierStyle
	if styler then
		return styler.index
	end
	return math.floor(math.log10(math.max(shown, 1)) + 1e-9)
end

-- L-567 : le trèfle colle au début du texte (écart CounterIconGap × la hauteur d'Odds), Odds décalé d'une demi-largeur du
-- groupe pour le garder centré ; mesures en proportions de la taille rendue (UIScale compris). Hors de la chance : trèfle
-- caché, Odds à sa place de Clément.
local function layoutIcon(state: State)
	local text, icon, home = state.oddsLabel, state.luckIcon, state.oddsHome
	if text == nil then
		return
	end
	local show = state.luckShown and text.Visible
	if icon and icon.Visible ~= show then
		icon.Visible = show
	end
	if icon == nil or not show then
		if home and text.Position ~= home then
			text.Position = home
		end
		return
	end
	-- Mesures lues sous pcall : une propriété illisible laisse le trèfle où il est, jamais d'erreur.
	pcall(function()
		local size = text.AbsoluteSize
		local bounds = text.TextBounds
		if size.X <= 0 or size.Y <= 0 or bounds.X <= 0 then
			return -- pas encore à l'écran
		end
		local gap = New.CounterIconGap * size.Y
		local width = icon.AbsoluteSize.X
		icon.Position = UDim2.new(0.5 - (bounds.X / 2 + gap + (1 - icon.AnchorPoint.X) * width) / size.X, 0, 0.5, 0)
		local parent = text.Parent
		if home and parent and parent:IsA("GuiBase2d") and parent.AbsoluteSize.X > 0 then
			local shift = (width + gap) / 2 / parent.AbsoluteSize.X
			text.Position = UDim2.new(home.X.Scale + shift, home.X.Offset, home.Y.Scale, home.Y.Offset)
		end
	end)
end

-- L-567 : hauteur (studs) d'Odds à l'échelle 1 : Size.Y.Scale de chaque cadre jusqu'au billboard (Size en studs).
local function oddsHeight(state: State): number
	local board = state.board
	local node: Instance? = state.oddsLabel
	local h = 1
	while node and node ~= board do
		if node:IsA("GuiObject") then
			h *= node.Size.Y.Scale
		end
		node = node.Parent
	end
	return if board and node == board then h * board.Size.Y.Scale else 0
end

-- L-567 : le billboard monte de ce que le compteur grossi déborde sous lui (le haut de la caisse le suit déjà : ancre).
local function placeCounter(state: State)
	local board = state.board
	local text = state.oddsLabel
	if board == nil or text == nil or state.revealed then
		return
	end
	-- Mesures lues sous pcall : une propriété illisible laisse le billboard sans relève, jamais d'erreur.
	local ok, lift = pcall(function(): number
		return (counterGrow(state) - 1) * oddsHeight(state) * (1 - text.AnchorPoint.Y)
	end)
	board.StudsOffsetWorldSpace = state.boardFrom + state.side0 * state.slide + UP * (if ok then lift else 0)
end

-- L-567 : un chiffre par image, départ × (arrivée / départ) ^ (t / durée), jamais en redescente, l'arrivée exacte à la
-- fin ; la bulle LuckPop au passage d'un palier seulement.
-- L-599 (Features.UnboxCounterSteps) : par paliers (UnboxPlan.counterStepped), même durée, même arrivée ; la bulle aussi
-- à chaque arrêt atteint.
local function stepCounter(state: State, dt: number)
	if state.luckShown and state.climbOn and state.climbP < 1 then
		state.climbP = math.min(state.climbP + dt * state.climbRate, 1)
		local from, to = state.climbFrom, state.climbTo
		local shown = if state.climbP >= 1 or from <= 0 or to <= from then to else from * (to / from) ^ state.climbP
		local arrived = false
		if UnboxPlan.counterSteps() then
			local steps = state.steps
			if steps == nil or state.stepsFrom ~= from or state.stepsTo ~= to then
				-- Seuils MinLuck des paliers de Clément (Tier_NN) chargés pour ce compteur ; aucun sans paliers.
				local mins: { number } = {}
				local styler = state.tierStyle
				if styler and type(styler.tiers) == "table" then
					for _, tier in styler.tiers do
						if type(tier.MinLuck) == "number" then
							table.insert(mins, tier.MinLuck)
						end
					end
				end
				steps = UnboxPlan.counterStops(from, to, mins)
				state.steps, state.stepsFrom, state.stepsTo = steps, from, to
			end
			local reached
			shown, reached = UnboxPlan.counterStepped(state.climbP, from, steps :: { number })
			arrived = reached > (state.stepsReached or 0)
			state.stepsReached = math.max(reached, state.stepsReached or 0)
		end
		shown = math.max(shown, state.climbShown)
		local before = tierAt(state, state.climbShown)
		state.climbShown = shown
		showOdds(state, state.odds, shown)
		if arrived or tierAt(state, shown) > before then
			state.tickPop = 0
		end
	end
	layoutIcon(state)
end

local function stepOdds(state: State, dt: number)
	if state.counter then
		stepCounter(state, dt) -- L-567
	end
	-- L-537 (Clément 28/11 : « des petits smooth pop ») : avec les gains des coups (plan.Hits), un petit pop doux à chaque
	-- tic qui monte (LuckPop), au lieu du gonflement d'un défilement entier (OddsPop). L-567 (compteur v2) : la même bulle,
	-- au passage d'un palier seulement (stepCounter).
	local hitPops = state.luckShown and (state.ctx.Plan.Hits ~= nil or state.counter)
	if state.oddsT >= 0 then
		state.oddsT += dt
		local f = math.min(state.oddsT / math.max(state.oddsRollTime or New.OddsRoll, 1e-3), 1) -- L-600 : oddsRollTime
		local ticks = math.floor(state.oddsT / New.OddsTick)
		if ticks > state.oddsTicks or f >= 1 then
			state.oddsTicks = ticks
			local before = state.odds
			showOdds(state, state.oddsFrom * (state.oddsTo / state.oddsFrom) ^ f)
			local rose = state.odds > before + 1e-9
			if hitPops and rose then
				state.tickPop = 0
			end
			if state.ctx.Opener and (rose or not hitPops) then
				-- a462 (L-386) : OddsTickPitch à 0, aucune hauteur imposée (le PlaybackSpeed 0,8 du son de Clément reste).
				sound(state, New.OddsTickSound, if New.OddsTickPitch ~= 0 then 1 + New.OddsTickPitch * ticks else nil)
			end
		end
		if not hitPops then
			state.oddsPop = 1 + (New.OddsPop - 1) * math.sin(math.pi * f)
			if state.oddsScale then
				(state.oddsScale :: UIScale).Scale = state.oddsPop
			end
		end
		if f >= 1 then
			state.oddsT = -1
			if not hitPops then
				state.oddsPop = 1
			end
		end
	end
	if hitPops then
		-- From → 1 en Time s, Quad Out : ni rebond ni retombée sous 1.
		local q = if state.tickPop >= 0 then math.min(state.tickPop / New.LuckPop.Time, 1) else 1
		state.oddsPop = New.LuckPop.From + (1 - New.LuckPop.From) * (1 - (1 - q) * (1 - q))
		state.tickPop = if q < 1 then state.tickPop + dt else -1
		if state.oddsScale then
			(state.oddsScale :: UIScale).Scale = state.oddsPop * counterGrow(state) -- L-567 : × la croissance avec la caisse
		end
	end
	local styler = state.tierStyle
	if styler then
		-- a523 (L-442) : mouvement du palier, et sa taille (TextScale × rebond) dans le même UIScale que le gonflement.
		LuckTierStyle.Step(styler, dt)
		local scale = state.oddsScale
		if scale then
			scale.Scale = state.oddsPop * LuckTierStyle.Scale(styler) * counterGrow(state)
		end
	end
	if state.counter then
		placeCounter(state) -- L-567
	end
	if state.upgradeLeft > 0 then
		state.upgradeLeft -= dt
		local upgrade = state.upgradeLabel
		if state.upgradeLeft <= 0 and upgrade then
			upgrade.Visible = false
		end
	end
end

local function stepScreen(state: State, dt: number)
	if not state.ctx.Opener or state.released then
		return
	end
	stepPulse(state.zoom, dt, New.ZoomIn, New.ZoomOut)
	stepPulse(state.edge, dt, New.EdgeIn, New.EdgeOut)
	local camera = Workspace.CurrentCamera
	local fov = state.baseFov
	if camera and fov then
		camera.FieldOfView = fov * (1 - state.zoom.value)
	end
	local glow = state.edgeLabel
	if glow then
		glow.ImageColor3 = state.edgeColor
		-- L-567 : jamais par-dessus le voile de rareté (UI_Unbox est au-dessus de UI_RarityVeil) : éteint tant qu'il joue.
		glow.ImageTransparency = if RarityVeil and RarityVeil.Active() then 1 else 1 - state.edge.value
	end
end

-- Appelé par RevealController quand son marqueur Reveal tombe (à l'évènement « Reveal » d'ici, ou d'un coup à son
-- plafond de temps) : tout ce qui précède l'objet disparaît, la cote finale s'affiche au-dessus de BB_Reveal.
function Unbox.OnReveal(state: State)
	if state.revealed or state.destroyed then
		return
	end
	state.revealed = true
	stopTrack(state, 0.2)
	if state.v5Track then
		stopV5(state, 0.2) -- a593 : une révélation avancée (plafond) coupe Burst, sans recul
		state.burstT = -1
	end
	stopSounds(state, nil) -- vague 75 (L-261)
	stopRunFx(state)
	dropBox(state)
	dropTool(state)
	dropMark(state)
	dropSilhouette(state)
	dropRoll(state) -- Cantin 06/12 (UnboxItemRoll)
	local ctx = state.ctx
	local color = colorOf(ctx.Rarity)
	local top = Vector3.new(state.base.Position.X, ctx.ItemTop(), state.base.Position.Z)
	spawnFx(state, New.Fx.Reveal, CFrame.new(state.base.Position:Lerp(top, 0.5)), nil, color, true)
	vfx(state, "Reveal", ctx.Rarity) -- L-706 : FX_Unbox_RevealColumn avec FX_Unbox_Reveal
	flash(state, ctx.Rarity, true)
	state.tier = ctx.Rarity
	local rarityText = state.rarityLabel
	if rarityText then
		rarityText.Visible = false
	end
	local upgrade = state.upgradeLabel
	if upgrade then
		upgrade.Visible = false
	end
	local text = state.oddsLabel
	state.counterHidden = false -- L-567
	if text then
		text.Visible = true
	end
	if state.oddsDirect then
		-- L-600 : le défilé finit déjà sur la cote de l'objet gagné ; retour à la vraie cote (montrée à l'échelle).
		state.oddsDirect = false
		state.oddsRollTime = nil
		state.odds = math.max(ctx.Plan.Odds, 1)
	end
	state.oddsFrom = math.max(state.odds, 1)
	state.oddsTo = math.max(ctx.Plan.Odds, 1)
	state.oddsT = 0
	state.oddsTicks = 0
	state.finalLeft = New.FinalOddsHold
	state.phase = "After"
	state.t = 0
end

-- Cantin 08/12 (passe son, Features.SoundPass ; RevealController coupe la musique juste avant l'éclatement) : secondes
-- avant l'éclatement prévu, pendant la charge de l'ouverture v5 (sa fin) ; nil hors de la charge (l'éclatement d'une
-- autre ouverture n'est pas connu d'avance). Lecture seule.
function Unbox.BurstIn(state: State): number?
	if not state.destroyed and state.phase == "Swell" then
		local crate = state.crate
		if crate then
			return math.max(state.swellCount * state.swellGap + crate.hold - state.t, 0) -- L-789 : tenue de fin comprise
		end
		return math.max(state.swellCount * state.swellGap - state.t, 0) -- L-725 : fin de la croissance du colis
	end
	if state.destroyed or state.phase ~= "Charge" then
		return nil
	end
	return math.max(state.chargeTime - state.t, 0)
end

-- L-789 (ctx.Crate) : le colis montré pendant sa montée : son modèle, son pied (au sol de l'allée), sa hauteur et sa
-- largeur montrées (studs), la pièce où s'accroche BB_UnboxOdds (sous le haut du colis, New.OddsBelowTop) ; nil sans
-- montée sur le colis, ou une fois le colis éclaté.
function Unbox.CrateView(state: State): (Model?, Vector3?, number, number, BasePart?)
	local box = state.box
	if state.destroyed or state.crate == nil or box == nil then
		return nil, nil, 0, 0, nil
	end
	local scale = math.max(state.tierScale, 0)
	local width = 0
	local ok, size = pcall(function(): Vector3
		return box:GetExtentsSize()
	end)
	if ok and typeof(size) == "Vector3" then
		width = math.max(size.X, size.Z)
	end
	return box, state.floor.Position, state.boxHeight * scale, width, state.anchor
end

-- L-604 (Features.LockpickOnOpen ; RevealController.Pick, remote RevealPick) : scène de crochetage seulement. La luck de
-- l'ouverture vaut maintenant `luck` (la base, plus le crochetage gagné) : le compteur « ×N LUCK » y monte (pickRoll :
-- jamais vers le bas). `hits` (tests réussis) > 0 : un test vient de réussir, le colis réagit (PICK_REACT).
function Unbox.SetPickLuck(state: State, luck: number, hits: number?)
	if state.destroyed or state.ctx.Pick == nil then
		return
	end
	local rose = luck > math.max(state.odds, if state.oddsT >= 0 then state.oddsTo else 0) + 1e-6
	pickRoll(state, luck)
	if hits ~= nil and hits > 0 and rose and state.box ~= nil then
		reactNow(state, PICK_REACT, 1)
	end
	if hits ~= nil and hits > 0 and rose and LockpickSkin then
		-- L-749 (Features.LockpickSkin, lu dans PickGain) : « +1.5 LUCK » au-dessus du compteur ; détruit avec la scène.
		-- L-912 : à l'échelle de la zone de la scène (« +1.5M LUCK » en zone 4), comme le gain réel du serveur.
		local scale = state.ctx.Scale
		local ok, made = pcall(LockpickSkin.PickGain, state.board, state.anchor, state.ctx.Folder, hits, if scale then scale.Zone else nil)
		if ok and typeof(made) == "Instance" then
			table.insert(state.created, made :: Instance)
		end
	end
end

-- Une image. Rend un évènement au plus : « Burst » (le colis éclate), « Reveal » (montrer l'objet), « Done » (suite).
function Unbox.Step(state: State, dt: number): string?
	if state.destroyed then
		return nil
	end
	state.t += dt
	stepSounds(state, dt) -- vague 75 (L-261)
	state.spin += RevealConfig.Fallback.Spin * dt
	local phase = state.phase
	stepGrow(state) -- a536 (L-502)
	if phase == "Intro" then
		-- L-912 (Cantin 15/12 : « ce test d'habileté, ça stoppe l'animation derrière […] c'est un petit truc à part, et
		-- ensuite l'animation elle se déclenche ») : scène de crochetage, le colis reste posé au sol après l'Intro, aucun
		-- geste ; les gestes partent avec la cinématique qui suit la série (ctx.Resume).
		if state.t >= New.Intro and state.ctx.Pick == nil then
			local first = state.moves[1]
			if first and first.Teleport then
				startGap(state, 1) -- vague 74 : une seule action, sur le colis : il s'y téléporte d'abord
			else
				startAction(state, 1)
			end
		end
	elseif phase == "Action" then
		stepAction(state, dt)
	elseif phase == "Gap" then
		if state.teleport then
			stepTeleport(state)
		end
		if state.t >= UnboxPlan.transition(state.teleport) then
			startAction(state, state.index + 1)
		end
	elseif phase == "Charge" then
		stepCharge(state) -- a593 (L-573)
	elseif phase == "Swell" then
		stepSwell(state) -- L-725 : croissance du colis, puis l'éclatement
	elseif phase == "Burst" then
		if state.t >= New.BurstHold and state.roll then
			-- Cantin 06/12 (UnboxItemRoll) : le défilement d'objets à la place des silhouettes ; ni cote, ni rareté avant
			-- l'objet gagné (la cote revient à la révélation, OnReveal).
			dropTool(state)
			state.phase = "Roll"
			state.t = 0
			state.counterHidden = true
			local text = state.oddsLabel
			if text then
				text.Visible = false
			end
			startSmokeClear(state) -- Cantin 08/12 (UnboxSmokeClear) : le centre se dégage dès le premier objet
			stepRoll(state)
		elseif state.t >= New.BurstHold then
			dropTool(state)
			state.phase = "Silhouettes"
			state.t = 0
			showSilhouette(state, 1)
		end
	elseif phase == "Roll" then
		local roll = state.roll
		stepRoll(state)
		if roll == nil or state.t >= roll.Window - 1e-9 then
			-- Même instant que la fin des silhouettes (règle Slow du 07/12 : roll.Extra plus tard quand leur temps ne
			-- suffisait pas) : l'objet gagné tout blanc, puis la révélation d'avant.
			local silhouette = state.silhouette
			if silhouette then
				blacken(silhouette, WHITE, Enum.Material.Neon)
				spawnFx(state, New.Fx.Overexpose, CFrame.new(state.base.Position:Lerp(silhouetteTop(state), 0.5)), nil, colorOf(state.ctx.Rarity), true)
			end
			if UnboxPlan.climbs() then
				-- La cote n'a pas monté pendant le défilement (ni montrée, ni entendue) : toujours cachée, elle prend la valeur
				-- où la dernière silhouette l'aurait laissée, pour finir à la révélation comme avant (OnReveal).
				local count = state.silhouetteCount
				showOdds(state, math.max(state.odds, UnboxPlan.climbSilhouette(state.ctx.Plan, count, count)))
			end
			state.phase = "Overexpose"
			state.t = 0
		end
	elseif phase == "Silhouettes" then
		local last = state.silhouetteIndex >= state.silhouetteCount
		if last and state.t >= New.Suspense then
			local silhouette = state.silhouette
			if silhouette then
				blacken(silhouette, WHITE, Enum.Material.Neon)
				spawnFx(state, New.Fx.Overexpose, CFrame.new(state.base.Position:Lerp(silhouetteTop(state), 0.5)), nil, colorOf(state.ctx.Rarity), true)
			end
			state.phase = "Overexpose"
			state.t = 0
		elseif not last and state.t >= (state.silhouetteStep or New.SilhouetteStep) then -- L-600 : pas raccourci
			state.t = 0
			showSilhouette(state, state.silhouetteIndex + 1)
		end
	elseif phase == "Overexpose" then
		if state.t >= New.Overexpose then
			table.insert(state.events, "Reveal")
			state.phase = "Wait" -- RevealController appelle OnReveal
			state.t = 0
		end
	elseif phase == "After" then
		if state.t >= New.AfterReveal then
			table.insert(state.events, "Done")
			state.phase = "Tail"
			state.t = 0
		end
	end
	local track = state.track
	if track and state.phase ~= "Action" and New.AnimEndFade > 0 then
		-- f70c4 : la dernière action continue après son coup (le colis éclate) ; elle s'arrête en fondu juste avant sa
		-- dernière image au lieu de s'y arrêter net (vitesse : ActionSpeed).
		local ok, left = pcall(function(): number
			return if track.IsPlaying and track.Length > 0 then (track.Length - track.TimePosition) / math.max(New.ActionSpeed, 0.1) else math.huge
		end)
		if ok and left <= New.AnimEndFade then
			stopTrack(state, math.max(left, 0))
		end
	end
	for inst, entry in state.muted do
		local target: any = inst
		if target[entry.property] ~= entry.off then
			target[entry.property] = entry.off
		end
	end
	stepPlaces(state, dt)
	poseBox(state, dt)
	poseTool(state)
	pickRise(state, dt) -- L-604 : montée de départ du compteur d'une scène de crochetage (échelle d'une zone)
	stepOdds(state, dt)
	stepJunk(state, dt)
	stepScreen(state, dt)
	local silhouette = state.silhouette
	if silhouette then
		local shake = Vector3.zero
		local posed = state.silhouetteIndex >= state.silhouetteCount
		local roll = state.roll
		if roll then
			posed, shake = rollPose(state, roll) -- Cantin 06/12 (UnboxItemRoll) : objet du défilement
		elseif state.phase == "Silhouettes" and posed then
			local amplitude = New.SilhouetteShake * math.min(state.t / New.Suspense, 1)
			shake = Vector3.new((math.random() - 0.5) * 2 * amplitude, 0, (math.random() - 0.5) * 2 * amplitude)
		end
		-- La dernière (le vrai objet) ne tourne pas : elle est posée comme l'objet le sera à sa révélation.
		local angle = if posed then 0 else state.spin
		pcall(function()
			silhouette:PivotTo((state.silhouetteHome + shake) * CFrame.Angles(0, angle, 0))
		end)
	end
	stepBurstV5(state, dt) -- a593 (L-573) : fin de Unbox_Burst, recul
	stepEnd(state, dt) -- a536 (L-504)
	if state.recoilLeft > 0 and state.ctx.Opener then
		local slice = math.min(dt, state.recoilLeft)
		state.recoilLeft -= slice
		local root = rootOf(state)
		if root then
			pcall(function()
				root.CFrame += state.side * (New.Recoil * slice / New.RecoilTime)
			end)
		end
	end
	if state.revealed then
		local board = state.board
		if board and state.finalLeft > 0 then
			state.finalLeft -= dt
			state.anchor.CFrame = CFrame.new(
				state.base.Position.X,
				state.ctx.ItemTop() + RevealConfig.BoardOffset + New.FinalOddsAbove - state.boardOffset,
				state.base.Position.Z
			)
			if state.finalLeft <= 0 then
				state.board = nil
				board:Destroy()
			end
		end
	end
	for index = #state.timed, 1, -1 do
		local timed = state.timed[index]
		timed.left -= dt
		if timed.left <= 0 then
			timed.inst:Destroy()
			table.remove(state.timed, index)
		end
	end
	return table.remove(state.events, 1)
end

-- f70c4 : ce qu'il reste à remettre de l'écran de l'ouvreur (champ de vision, bords), de leur valeur en ce moment à
-- celle d'avant la scène ; Unbox.ScreenFade le fait avancer (0 = en ce moment, 1 = remis). Le champ de vision n'est
-- plus touché dès qu'un autre code l'a changé (2e passe, Play de fusion71 : la poursuite de UiFeelController le
-- reprend à Land, le fondu l'écrasait ensuite d'un coup) : ce code décide.
export type ScreenFade = {
	fovFrom: number?,
	fovTo: number?,
	fovLast: number?, -- dernier champ de vision écrit ici (ou lu à Release)
	edgeFrom: number,
	glow: ImageLabel?,
	screen: ScreenGui?,
	wasEnabled: boolean,
}

-- e : bords et UI_Unbox ; eFov : champ de vision (e si absent).
function Unbox.ScreenFade(fade: ScreenFade, e: number, eFov: number?)
	local f = math.clamp(e, 0, 1)
	local camera = Workspace.CurrentCamera
	local from, to = fade.fovFrom, fade.fovTo
	local fading = false
	if camera and from and to then
		local last = fade.fovLast
		if last and math.abs(camera.FieldOfView - last) > 1e-3 then
			fade.fovFrom = nil -- un autre code a pris le champ de vision
		else
			camera.FieldOfView = from + (to - from) * math.clamp(eFov or e, 0, 1)
			fade.fovLast = camera.FieldOfView
			fading = math.clamp(eFov or e, 0, 1) < 1
		end
	end
	-- Vague 74 (a257, reste de f70c4) : tant que le champ de vision revient, sa valeur d'arrivée est publiée sur la
	-- caméra (FOV_BASE_ATTRIBUTE) : une poursuite qui démarre pendant ce retour (UiFeelController) la prend pour base,
	-- au lieu de la valeur en cours de fondu (1° trop bas).
	if camera then
		local value = if fading then to else nil
		pcall(function()
			if camera:GetAttribute(FOV_BASE_ATTRIBUTE) ~= value then
				camera:SetAttribute(FOV_BASE_ATTRIBUTE, value)
			end
		end)
	end
	local glow = fade.glow
	if glow then
		glow.ImageTransparency = 1 - fade.edgeFrom * (1 - f)
	end
	local screen = fade.screen
	if f >= 1 and screen then
		screen.Enabled = fade.wasEnabled
	end
end

-- L'ouvreur reprend la main (fin, mort, autre cinématique) : champ de vision et bords remis d'un coup ; soft (f70c4,
-- fin normale) : rien n'est remis ici, le fondu est rendu à RevealController, qui le fait avancer (Unbox.ScreenFade)
-- jusqu'à 1. La scène ne touche plus à l'écran ensuite (stepScreen), même détruite.
function Unbox.Release(state: State, soft: boolean?): ScreenFade?
	if state.released then
		return nil
	end
	state.released = true
	local shelves = state.shelves
	if shelves ~= nil and HideShelves ~= nil then
		-- Cantin 10/12 (UnboxHideShelves) : fin normale ou interrompue, les meubles cachés reviennent en fondu (FadeOut),
		-- exactement à leur état d'avant ; une nouvelle ouverture qui les cache reprend où le fondu en est.
		pcall(HideShelves.Release, shelves)
	end
	if not state.ctx.Opener then
		return nil
	end
	local camera = Workspace.CurrentCamera
	local fade: ScreenFade = {
		fovFrom = if camera then camera.FieldOfView else nil,
		fovTo = state.baseFov,
		fovLast = if camera then camera.FieldOfView else nil,
		edgeFrom = state.edge.value,
		glow = state.edgeLabel,
		screen = state.edgeScreen,
		wasEnabled = state.edgeWasEnabled,
	}
	if soft == true and not state.destroyed then
		return fade
	end
	Unbox.ScreenFade(fade, 1)
	return nil
end

function Unbox.Destroy(state: State)
	if state.destroyed then
		return
	end
	state.destroyed = true
	Unbox.Release(state)
	killSounds(state) -- vague 75 (L-261)
	showCharacter(state)
	stopTrack(state, 0.2)
	stopV5(state, 0.2) -- a593
	if landScene == state then
		landScene = nil
	end
	dropBox(state)
	dropTool(state)
	dropMark(state)
	dropSilhouette(state)
	dropRoll(state) -- Cantin 06/12 (UnboxItemRoll)
	for _, junk in state.junk do
		junk.model:Destroy()
	end
	table.clear(state.junk)
	for _, timed in state.timed do
		timed.inst:Destroy()
	end
	table.clear(state.timed)
	for _, inst in state.created do
		inst:Destroy()
	end
	table.clear(state.created)
	-- a421 : ce qui a été éteint sur le vrai colis est remis (ShelfBoxController reprend ensuite la main sur les siens).
	local added = state.shelfAdded
	if added then
		state.shelfAdded = nil
		added:Disconnect()
	end
	for inst, entry in state.muted do
		if inst.Parent ~= nil then
			(inst :: any)[entry.property] = entry.was
		end
	end
	table.clear(state.muted)
end

local function countOf(map: { [any]: any }): number
	local n = 0
	for _ in map do
		n += 1
	end
	return n
end

-- État pour un banc ou la barre de commande.
function Unbox.GetState(state: State): { [string]: any }
	local text = state.oddsLabel
	local rarityText = state.rarityLabel
	local upgrade = state.upgradeLabel
	return {
		Phase = state.phase,
		Index = state.index,
		Mode = state.mode,
		Impacts = state.impacts,
		Tier = state.tier,
		Odds = state.odds,
		OddsText = if text then text.Text else nil,
		OddsVisible = text ~= nil and text.Visible, -- a287
		LuckShown = state.luckShown, -- a462 (L-376)
		HitsShown = state.hitsShown, -- a523 (L-462)
		HitImpacts = state.hitImpacts,
		OddsScale = if state.oddsScale then state.oddsScale.Scale else nil, -- L-537
		LuckTier = if state.tierStyle then state.tierStyle.index else nil, -- a523 (L-442)
		Counter = state.counter, -- L-567 : compteur v2
		CounterShown = state.climbShown,
		CounterEnd = state.climbTo,
		LuckIcon = state.luckIcon ~= nil and state.luckIcon.Visible,
		RarityText = if rarityText and rarityText.Visible then rarityText.Text else nil,
		Upgrade = upgrade ~= nil and upgrade.Visible,
		BoxScale = state.tierScale,
		Grown = state.grown, -- a536 (L-502)
		Box = state.box,
		Tool = state.tool,
		Mark = state.mark,
		Silhouette = state.silhouette,
		SilhouetteIndex = state.silhouetteIndex,
		Roll = state.roll, -- Cantin 06/12 (UnboxItemRoll) : plan du défilement (nil : les silhouettes)
		RollIndex = state.rollIndex,
		RollKind = if state.roll and state.rollIndex > 0 then state.roll.Kinds[state.rollIndex] else nil,
		RollId = if state.rollIndex > 0 then state.rollIds[state.rollIndex] else nil,
		RollItem = if state.roll then state.silhouette else nil, -- la copie montrée, à la place d'une silhouette
		RollCut = state.rollCut,
		RollJolted = state.rollJolted,
		Base = state.base,
		Stand = state.stand,
		Place = state.place,
		Moves = state.moves,
		Hidden = next(state.hiddenChar) ~= nil,
		CamLift = state.camLift,
		Slide = state.slide,
		Zoom = state.zoom.value,
		Edge = state.edge.value,
		SeeThrough = #state.seeThrough,
		-- Cantin 10/12 (UnboxHideShelves) : meubles cachés par cette ouverture (nil : coupé).
		Shelves = if state.shelves and HideShelves then HideShelves.GetState(state.shelves).Units else nil,
		Muted = countOf(state.muted), -- a421 : éteints sur le vrai colis
		Junk = #state.junk,
		Board = state.board,
		V5 = state.v5, -- a593 (L-573)
		ChargeTime = state.chargeTime,
		V5Anim = state.v5Anim,
		HoldStarted = state.holdStarted,
		BurstT = state.burstT,
		BackStepped = state.backStepped,
		Lands = state.lands,
		Seq = state.seq, -- L-725 : séquence de Clément (Unbox_Open, croissance par étapes, défilement en noir)
		SwellCount = state.swellCount,
		SwellIndex = state.swellIndex,
		SwellGap = state.swellGap,
		-- L-789 : montée sur le colis (nil : coupée) : taille visée, durée, tenue, tout petit objet, côté de l'objet, Top passé.
		Crate = if state.crate
			then {
				Target = state.crate.target,
				Window = state.crate.window,
				Hold = state.crate.hold,
				Tiny = state.crate.tiny,
				Side = state.crate.side,
				Topped = state.crate.topT ~= nil,
			}
			else nil,
		Pick = state.ctx.Pick ~= nil, -- L-604 : scène de crochetage
		Resumed = state.ctx.Resume ~= nil, -- L-604 : cinématique qui suit une scène de crochetage
		OddsTo = if state.oddsT >= 0 then state.oddsTo else state.odds, -- L-604 : arrivée du défilement en cours
		React = state.react,
	}
end

return Unbox
