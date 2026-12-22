--!strict
-- UpgradeController (DEV-033, client ; liaison L-082 point 1) : achat des améliorations de base sur
-- sa propre parcelle (Partie 1, sections 5.1, 5.8, 7.5 et 9.4).
--
-- Améliorations vendues (Config/Upgrades) : tapis (Treadmill ; plus de banc depuis le rééquilibrage v2), présentoirs
-- (DisplaySlots). Chacune s'achète par BuyItem(Id) ; le serveur (ShopService) revérifie tout (argent,
-- niveau, prix) et prévient le joueur (Notify). Le niveau est lu dans les attributs TreadmillLevel,
-- BenchLevel et DisplaySlotsLevel du Player (ShopService), le prix est Formulas.UpgradeCost(Id,
-- niveau) : pour l'affichage seulement.
--
-- Panneaux plantés (L-082, modèle UpgradeSign de Clément dans ReplicatedStorage/Assets/UI) :
--   - posés ici, côté client, sur chaque parcelle qui a un propriétaire présent : tous les joueurs
--     voient les panneaux d'une boutique (niveau et prix de son propriétaire), seul le propriétaire
--     peut acheter. Copie rangée dans un dossier local du Workspace (SIGN_FOLDER), hors des
--     parcelles : le streaming d'une parcelle ne la détruit pas, elle suit son point. L-550 (Features.OwnSignsOnly /
--     OwnSignsOnlyDev) : allumé, seulement sur la parcelle du joueur local, aucun chez les autres ni sur les libres ;
--   - points de pose (Attachment) : UpgradePoint du tapis (tag Treadmill) et du banc (tag Bench), à
--     défaut un point créé ici au-dessus de la machine ; DisplayUpgradePoint de la parcelle pour les
--     présentoirs (le plus proche du prochain présentoir verrouillé s'il y en a plusieurs), à défaut
--     le prochain DisplaySlot_xx verrouillé (n° départ + niveau + 1, Shared/ShopFloor, comme côté
--     serveur). Panneau du niveau suivant (L-096 point 1) : la boutique grandit avec ses rayons, donc
--     avec les présentoirs ; le panneau des présentoirs va sur `StageUpgradePoint_n`, n le plus grand sans
--     dépasser le niveau de la boutique (attribut StageLevel de la parcelle, ShopStageService), sinon sur
--     `StageUpgradePoint` ; sans aucun de ces points, sur DisplayUpgradePoint comme avant. Vague 55 : le
--     serveur avance `StageUpgradePoint_n` avec le fond de la boutique (attribut StageDepth) : le panneau
--     est reposé dès que son point a bougé ;
--   - pose : le bas de la boîte du panneau au point, la face de Board (SurfaceGui Face = Front, donc
--     son LookVector) tournée comme le LookVector de l'Attachment, mis à l'horizontale. Pour tourner
--     un panneau, Clément tourne son point. Aucune taille ni couleur changée ; pièces ancrées ;
--   - textes : Title = nom de l'amélioration (Config/Upgrades), Level = « Level 5 > Level 6 » (niveaux
--     achetés, comme MaxLevel), BuyButton.Price = prix (Shared/Format). Au niveau max : « Max level »,
--     BuyButton caché. RobuxButton caché, sauf L-467 partie 1 (Features.TreadmillLevelRobux / TreadmillLevelRobuxDev) :
--     sur le panneau du TAPIS, chez le propriétaire, « +1 LEVEL » montré hors tuto (Monetization.TutorialNoPaidOffers),
--     sous le niveau max et quand le palier du niveau a son produit (Monetization.LevelSkipOffer : boutique Robux,
--     interrupteur, achats permis, Id ≠ 0) ; RobuxButton.Price (ou Price.Amount) = prix du palier, affichage seulement. Un clic (Activated, ou
--     clic rattrapé comme BuyButton) envoie PromptLevelSkip sans argument : le serveur choisit le palier et ouvre la
--     fenêtre d'achat (MonetizationService). Même garde anti double clic (PENDING_TIMEOUT) ;
--   - chez le propriétaire, le SignGui de la copie est rangé dans son PlayerGui avec Adornee = Board
--     (sinon Roblox n'y envoie ni clic ni appui) et ResetOnSpawn = false ; chez les autres, il reste
--     sur Board (visible, pas cliquable). Un clic ou un appui sur BuyButton (Activated) envoie
--     BuyItem(Id). Garde anti double achat : un clic n'achète que le niveau dont le prix est affiché,
--     puis le bouton est muet jusqu'au nouveau niveau, ou PENDING_TIMEOUT s si le serveur refuse.
--   - les panneaux suivent : niveaux, présentoir suivant, streaming (point retiré : panneau retiré,
--     reposé à son retour), changement ou libération de parcelle, départ d'un joueur, réapparition.
--   - clic rattrapé (vu en Play le 2026-11-10 : le clic ne faisait rien) : Roblox n'envoie le clic au
--     SurfaceGui que si rien n'est devant le panneau, or les murs et le toit invisibles de la parcelle
--     (PlotBarrier, Transparency 1) le couvrent souvent. Un clic ou un appui que Roblox n'a pas pris
--     (gameProcessedEvent faux) est relancé ici par un rayon qui traverse les pièces presque
--     transparentes (SEE_THROUGH) ; s'il touche la face de Board d'un panneau du joueur, au droit de
--     BuyButton, c'est un achat (même garde). Un mur opaque bloque toujours le clic.
--   - les maquettes de Clément `Workspace/_PREVIEW_UpgradeSigns` (panneaux posés au même endroit pour
--     voir la pose en édition) sont retirées ici, en jeu, côté client seulement : sinon elles se
--     superposent aux vrais panneaux et prennent le clic. Rien n'est touché en édition.
--   - a419 (Features.Gamepad) : à la manette (pas de curseur pour viser BuyButton), une invite UpgradePrompt sur Board,
--     chez le propriétaire (bouton Y, maintien HOLD_DURATION s, mêmes textes que le repli), fait le même achat que
--     BuyButton ; éteinte dès qu'on repasse au clavier, à la souris ou au doigt, et au niveau max.
--
-- Repli (UpgradeSign absent des Assets, ou sans Board, SignGui ou BuyButton) : une ligne dans la
-- sortie, et les invites d'avant, chez le propriétaire seulement (ProximityPrompt « UpgradePrompt »,
-- touche F ou bouton Y, maintien de HOLD_DURATION s) : « Upgrade ($380) » sur le tapis et le banc
-- (« Treadmill Lv 1/20 »), « Unlock stand ($500) » sur le prochain DisplaySlot_xx verrouillé
-- (« Stands 4/20 ») ; cachées au niveau max. Le tapis peut changer de modèle (variante posée par
-- MachineVariantService, L-093) : le panneau suit, la parcelle étant suivie (DescendantAdded / Removing).
--
-- 2e étage (a280, vague GC2, lot C ; L-217, L-277, règle de L-294) : avec l'étage (attribut FloorStands du Player,
-- DisplayService), le panneau des présentoirs s'arrête à 8 en bas, propose l'étage (« Build 2nd floor », invite au
-- DisplaySlot_08), puis ses places DisplaySlot_31 à _38 : prix, prochain présentoir et « Stands 9/16 » par
-- Shared/ShopFloor, comme le serveur.
-- L-607 (Clément 18/12, Features.UpgradeSignFloorStep / …Dev) : pour l'achat de l'étage, panneau et invite de repli sur
-- `StageUpgradePoint` (près de la future échelle) au lieu du DisplaySlot_08 déjà occupé ; point absent ou coupé : comme avant.
-- a406 (L-297) : le panneau des présentoirs est caché pendant la construction « en mode Lego » de la partie neuve
-- (ShopBuildController, attribut local ShopBuild.BusyAttribute de la parcelle) et revient avec un pop.
--
-- Chantier de fidélité du 16/12, lot D (F-063, Features.SpendFxL338 / …Dev, Controllers/UI/SpendFx) : un achat demandé par
-- BuyButton et confirmé (le niveau du joueur dépasse celui du clic, au plus 5 s après) : gerbe SpendBit depuis BuyButton du
-- panneau. Invite de repli ou de la manette (pas de bouton) : rien. Coupé : comme avant.
--
-- API (client) :
--   UpgradeController.GetBuyableStand() -> Instance?
--       a446 (L-305, contours « façon BD », OutlineController) : la pièce qui porte le prochain présentoir verrouillé
--       (DisplaySlot_xx, même règle que l'invite de repli : nextSlot) de la boutique du joueur local ; nil sans
--       boutique, au niveau max ou tant que ce présentoir n'est pas chargé. Lecture seule, rien n'est posé.
--       L-607 (Features.SmallScreens2212) : nil aussi quand le prochain achat est l'étage et que le panneau est au
--       StageUpgradePoint : le contour du panneau (UpgradeSign) reste seul, plus rien autour du 8e présentoir déjà occupé.
--   UpgradeController.GetTreadmillBoard() -> BasePart?
--       11/12 (Features.TreadmillTierButton, TreadmillTierButtonController) : le Board du panneau UpgradeSign du tapis de
--       la boutique du joueur local (le « display » du tapis) ; nil sans boutique, sans panneau posé ou au repli (invites).
--       Lecture seule.

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = Shared:WaitForChild("Config")
local Formulas = require(Config:WaitForChild("Formulas"))
local Upgrades = require(Config:WaitForChild("Upgrades"))
local Contract = Shared:WaitForChild("Contract")
local Find = require(Contract:WaitForChild("Find"))
local UI = require(Contract:WaitForChild("UI"))
local Format = require(Shared:WaitForChild("Format"))
local SignPose = require(Shared:WaitForChild("SignPose"))
local ShopFloor = require(Shared:WaitForChild("ShopFloor")) -- a280 : 2e étage
local ShopBuild = require(Config:WaitForChild("ShopBuild")) -- a406 : panneau caché pendant la construction
local Gamepad = require(Shared:WaitForChild("Gamepad")) -- a419 : invite du panneau à la manette
local Features = require(Config:WaitForChild("Features")) -- L-550 : OwnSignsOnly / OwnSignsOnlyDev
-- Chantier de fidélité, lot D (F-063, Features.SpendFxL338) : Controllers/UI/SpendFx s'il est là ; absent (bancs à liste de
-- modules fixe) : aucune gerbe, comme avant.
local SpendFx: any = (function(): any
	local ok, result = pcall(function(): any
		local ui = script.Parent:FindFirstChild("UI")
		local module = if ui then ui:FindFirstChild("SpendFx") else nil
		if module == nil or not module:IsA("ModuleScript") then
			return nil
		end
		return (require :: any)(module)
	end)
	return if ok and type(result) == "table" then result else nil
end)()
local spendLevel: { [string]: number } = {} -- lot D (F-063) : niveau au clic d'un achat par BuyButton
local ProductIds = require(Config:WaitForChild("ProductIds"))

type Kind = "Machine" | "Stand"

type Offer = {
	id: string, -- Id de Config/Upgrades
	kind: Kind,
	tag: string?, -- tag de la machine (Machine seulement)
	pendingLevel: number?, -- niveau au moment du dernier achat demandé (joueur local)
	pendingUntil: number,
}

-- Ce qui est montré pour une amélioration sur une parcelle.
type Entry = {
	owner: Player?,
	target: Attachment?, -- point du panneau ou de l'invite
	prompt: ProximityPrompt?, -- repli
	sign: Model?,
	gui: SurfaceGui?,
	shownLevel: number?, -- niveau dont le prix est affiché sur le panneau
	click: RBXScriptConnection?,
	robuxClick: RBXScriptConnection?, -- L-467 partie 1 : RobuxButton (« +1 LEVEL »)
	pose: Vector3?, -- position du point à la pose du panneau (vague 55 : StageUpgradePoint_n avance avec le fond)
}

-- Contrat (2.1, 2.2 et 10.4) et attributs posés par les services serveur (lus sans require).
local PLOT_TAG = "PlayerPlot"
local OWNER_ATTRIBUTE = "OwnerUserId" -- PlotService
local LEVEL_FORMAT = "%sLevel" -- ShopService : TreadmillLevel, BenchLevel…
local SLOT_FORMAT = "DisplaySlot_%02d"
local POINT_NAME = "UpgradePoint" -- dans le tapis et le banc (L-082)
local DISPLAY_POINT_NAME = "DisplayUpgradePoint" -- dans la parcelle (L-082)
local STAGE_POINT_NAME = "StageUpgradePoint" -- niveau 1, dans PlotFloor (L-096)
local STAGE_POINT_FORMAT = "StageUpgradePoint_%d" -- niveau n et plus (StageUpgradePoint_2 : niveaux 2 à 5)
local STAGE_ATTRIBUTE = "StageLevel" -- ShopStageService : niveau de la boutique (nombre de rayons)
local DEPTH_ATTRIBUTE = "StageDepth" -- ShopStageService (vague 55) : fond de la boutique ; son point de panneau a bougé
local FOR_SLOT_ATTRIBUTE = "ForSlot" -- L-411/L-607 : sur chaque DisplayUpgradePoint, numéro de la place qu'il sert
local STAGE_POINT_MAX = 5 -- V0 proposé, absent du doc : 5 niveaux de boutique (Stage_1 à Stage_5)
local MADE_POINT_NAME = "UpgradePointV0" -- point créé ici à défaut, côté client seulement
local PROMPT_NAME = "UpgradePrompt"
local SIGN_NAME = "UpgradeSign" -- modèle de Clément (ReplicatedStorage/Assets/UI)
local BOARD_NAME = "Board"
local GUI_NAME = "SignGui"
local TITLE_NAME = "Title"
local LEVEL_NAME = "Level"
local GAIN_NAME = "Gain" -- vague 42 (L-157 point 2), facultatif
local BUY_NAME = "BuyButton"
local ROBUX_NAME = "RobuxButton"
local PRICE_NAME = "Price"

-- V0 proposés, absents du doc : textes (en anglais, L-036), portée et maintien de l'invite de repli,
-- touches (pas E, celle des invites Run / Lift / Place Box), hauteur du point créé au-dessus d'une
-- machine, délai d'attente de la réponse du serveur après un achat, nom du dossier local des panneaux.
local TEXT = {
	Upgrade = "Upgrade (%s)",
	UnlockStand = "Unlock display (%s)",
	BuildFloor = "Build 2nd floor (%s)", -- a280 (L-294) : achat de l'étage
	MachineLevel = "%s Lv %d/%d",
	Stands = "Displays %d/%d",
	SignLevel = "Lv %d → %d",
	SignMax = "MAX LEVEL",
	SignGain = "+%s/s", -- vague 42 (L-157 point 2) : « +16/s > +32/s » sur UpgradeSign.Gain
}
local PROMPT_DISTANCE = 8
local HOLD_DURATION = 0.5
local KEYBOARD_KEY = Enum.KeyCode.F
local GAMEPAD_KEY = Enum.KeyCode.ButtonY
local POINT_HEIGHT = 0.5 -- studs au-dessus du sommet du modèle
local PENDING_TIMEOUT = 1.5
local SIGN_FOLDER = "UpgradeSigns"
-- Clic rattrapé (voir l'en-tête), V0 : une pièce au moins aussi transparente ne bloque pas le clic,
-- portée du rayon (studs), pièces traversées au plus ; maquettes de Clément retirées en jeu.
local SEE_THROUGH = 0.5
local CLICK_RANGE = 250
local CLICK_PASSES = 16
local PREVIEW_FOLDER = "_PREVIEW_UpgradeSigns"
local HAND_CURSOR = "rbxasset://SystemCursors/PointingHand" -- curseur système de Roblox, celui des boutons

local UpgradeController = {}

local localPlayer = Players.LocalPlayer
local net: any = nil
local watchedPlots: { [Instance]: { RBXScriptConnection } } = {}
local entries: { [Instance]: { [string]: Entry } } = {} -- parcelle → Id → ce qui est montré
local plotOwners: { [Instance]: Player? } = {} -- propriétaire pris en compte au dernier passage
local madePoints: { [Instance]: Attachment } = {} -- machine → point créé ici
local signFolder: Folder? = nil
local boards: { [BasePart]: { offer: Offer, entry: Entry } } = {} -- Board d'un panneau → son achat
local refreshQueued = false
local fallbackSaid = false

-- L-550 (Features.OwnSignsOnly / OwnSignsOnlyDev) : allumé, panneaux (et invites de repli) sur la seule parcelle du
-- joueur local ; ceux d'une parcelle qui change de propriétaire suivent (refreshAll). Lu à chaque passage.
local function ownSignsOnly(): boolean
	return Features.OwnSignsOnly == true or (Features.OwnSignsOnlyDev == true and ProductIds.IsDev == true)
end

local offers: { Offer } = {
	{ id = "Treadmill", kind = "Machine", tag = "Treadmill", pendingUntil = 0 },
	{ id = "DisplaySlots", kind = "Stand", pendingUntil = 0 },
}

local function levelOf(player: Player, id: string): number?
	local value = player:GetAttribute(string.format(LEVEL_FORMAT, id))
	return if type(value) == "number" then value else nil
end

-- a280 : places du 2e étage ouvertes à `player` (DisplayService), 0 sans l'attribut.
local FLOOR_STANDS_ATTRIBUTE = "FloorStands"
local function floorStandsOf(player: Player?): number
	local value = if player then player:GetAttribute(FLOOR_STANDS_ATTRIBUTE) else nil
	return if type(value) == "number" and value == value then value else 0
end

-- a280 : prix du niveau suivant (présentoirs : étage compris, Shared/ShopFloor), nil au maximum. Affichage seulement.
local function costOf(offer: Offer, owner: Player?, level: number): number?
	if offer.kind == "Stand" then
		return ShopFloor.StandCost(level, floorStandsOf(owner))
	end
	return Formulas.UpgradeCost(offer.id, level)
end

local function isPending(offer: Offer, level: number): boolean
	return offer.pendingLevel == level and os.clock() < offer.pendingUntil
end

-- Modèle UpgradeSign de Clément, ou nil (repli sur les invites) avec la raison.
local function signTemplate(): (Model?, string?)
	local current: Instance? = ReplicatedStorage
	for _, segment in UI.BillboardFolder do
		current = if current then current:FindFirstChild(segment) else nil
	end
	local found = if current then current:FindFirstChild(SIGN_NAME, true) else nil
	if found == nil or not found:IsA("Model") then
		return nil, `{SIGN_NAME} absent de ReplicatedStorage.{table.concat(UI.BillboardFolder, ".")}`
	end
	local board = Find.path(found, BOARD_NAME)
	local gui = Find.path(found, GUI_NAME)
	local buy = if gui then Find.path(gui, BUY_NAME) else nil
	if board == nil or not board:IsA("BasePart") or gui == nil or not gui:IsA("SurfaceGui") or buy == nil or not buy:IsA("GuiButton") then
		return nil, `{SIGN_NAME} sans {BOARD_NAME} (BasePart), {GUI_NAME} (SurfaceGui) ou {BUY_NAME} (bouton)`
	end
	return found :: Model, nil
end

-- Points -----------------------------------------------------------------------------------------

-- Point d'une machine : son UpgradePoint, sinon un point créé ici au-dessus d'elle.
local function machinePoint(machine: Instance): Attachment?
	local given = Find.path(machine, POINT_NAME)
	if given and given:IsA("Attachment") then
		return given :: Attachment
	end
	local made = madePoints[machine]
	if made and made:IsDescendantOf(machine) then
		return made
	end
	local part: BasePart? = nil
	local primary = if machine:IsA("Model") then (machine :: Model).PrimaryPart else nil
	if primary and primary:IsDescendantOf(machine) then
		part = primary
	elseif machine:IsA("BasePart") then
		part = machine :: BasePart
	else
		local found = machine:FindFirstChildWhichIsA("BasePart", true)
		part = if found then found :: BasePart else nil
	end
	if part == nil then
		return nil -- pas encore chargée (streaming)
	end
	local carrier = part :: BasePart
	local top: Vector3
	if machine:IsA("Model") then
		local boxCFrame, boxSize = (machine :: Model):GetBoundingBox()
		top = boxCFrame.Position + Vector3.new(0, boxSize.Y / 2 + POINT_HEIGHT, 0)
	else
		top = carrier.Position + Vector3.new(0, carrier.Size.Y / 2 + POINT_HEIGHT, 0)
	end
	local offset: Vector3 = carrier.CFrame:PointToObjectSpace(top)
	local point = Instance.new("Attachment")
	point.Name = MADE_POINT_NAME
	point.CFrame = CFrame.new(offset)
	point.Parent = carrier
	madePoints[machine] = point
	return point
end

local function attachmentIn(root: Instance, name: string): Attachment?
	local found = Find.path(root, name)
	if found and found:IsA("Attachment") then
		return found :: Attachment
	end
	return nil
end

local function machineOf(offer: Offer, plotModel: Instance): Instance?
	for _, machine in CollectionService:GetTagged(offer.tag or "") do
		if machine:IsDescendantOf(plotModel) then
			return machine
		end
	end
	return nil
end

-- Prochain présentoir verrouillé, ou nil (tous débloqués, ou pas encore chargé). a280 : avec l'étage, pour le
-- propriétaire de la parcelle, le 8e du bas pour l'achat de l'étage, puis ses places (Shared/ShopFloor.NextSlot).
local function nextSlot(plotModel: Instance, level: number): Attachment?
	local owner: Player? = nil
	local id = plotModel:GetAttribute(OWNER_ATTRIBUTE)
	if type(id) == "number" and id > 0 then
		owner = Players:GetPlayerByUserId(id)
	end
	local index = ShopFloor.NextSlot(level, floorStandsOf(owner))
	return if index then attachmentIn(plotModel, string.format(SLOT_FORMAT, index)) else nil
end

-- L-607 (Clément 18/12, Features.UpgradeSignFloorStep / …Dev, relu à chaque passage) : à l'achat de l'étage
-- (ShopFloor.IsFloorStep pour le propriétaire de la parcelle), panneau et invite de repli sur `StageUpgradePoint` (PlotFloor,
-- près de la future échelle), plus sur le 8e présentoir du bas déjà occupé. nil : coupé, autre palier ou point absent
-- (comme avant).
local function floorStepPoint(plotModel: Instance, level: number): Attachment?
	if not (Features.UpgradeSignFloorStep == true or (Features.UpgradeSignFloorStepDev == true and ProductIds.IsDev == true)) then
		return nil
	end
	local id = plotModel:GetAttribute(OWNER_ATTRIBUTE)
	local owner = if type(id) == "number" and id > 0 then Players:GetPlayerByUserId(id) else nil
	if not ShopFloor.IsFloorStep(level, floorStandsOf(owner)) then
		return nil
	end
	return attachmentIn(plotModel, STAGE_POINT_NAME)
end

-- L-607 (Features.SmallScreens2212 / …Dev, relu à chaque appel) : le contour du prochain achat suit le panneau.
local function smallScreens(): boolean
	return Features.SmallScreens2212 == true or (Features.SmallScreens2212Dev == true and ProductIds.IsDev == true)
end

-- Point de l'invite de repli (comme avant L-082 ; L-607 : l'achat de l'étage au point de l'étage).
local function promptTarget(offer: Offer, plotModel: Instance, level: number): Attachment?
	if offer.kind == "Machine" then
		local machine = machineOf(offer, plotModel)
		return if machine then machinePoint(machine) else nil
	end
	return floorStepPoint(plotModel, level) or nextSlot(plotModel, level)
end

-- Point du panneau : celui de l'invite pour une machine ; pour les présentoirs, le point du niveau
-- suivant de la boutique (StageUpgradePoint_n, puis StageUpgradePoint), sinon le DisplayUpgradePoint
-- (le plus proche du prochain présentoir verrouillé s'il y en a plusieurs), sinon ce présentoir.
-- L-607 (Features.SignAtUpgrade / SignAtUpgradeDev) : lu à chaque passage.
local function signAtUpgrade(): boolean
	return Features.SignAtUpgrade == true or (Features.SignAtUpgradeDev == true and ProductIds.IsDev == true)
end

-- L-607 : le DisplayUpgradePoint du prochain présentoir verrouillé (ForSlot = son numéro, sinon le plus proche), quand
-- ce présentoir est dans la boutique actuelle : pas de StageDepth, ou son z (repère de la parcelle) devant le fond.
-- nil : pas de présentoir suivant, pas chargé, derrière le fond, ou aucun point.
local function pointAtNextSlot(plotModel: Instance, level: number): Attachment?
	local slot = nextSlot(plotModel, level)
	if slot == nil then
		return nil
	end
	local depth = plotModel:GetAttribute(DEPTH_ATTRIBUTE)
	if type(depth) == "number" and depth == depth and plotModel:IsA("PVInstance") then
		local z = (plotModel :: PVInstance):GetPivot():PointToObjectSpace(slot.WorldCFrame.Position).Z
		if z > depth then
			return nil -- derrière le fond : le point du fond (StageUpgradePoint_n) reste celui du panneau
		end
	end
	local index = tonumber(string.match(slot.Name, "^DisplaySlot_(%d+)$"))
	local best: Attachment? = nil
	local bestDistance = math.huge
	for _, found in Find.all(plotModel, DISPLAY_POINT_NAME) do
		if found:IsA("Attachment") then
			local point = found :: Attachment
			if index ~= nil and point:GetAttribute(FOR_SLOT_ATTRIBUTE) == index then
				return point
			end
			local distance = (point.WorldCFrame.Position - slot.WorldCFrame.Position).Magnitude
			if distance < bestDistance then
				best, bestDistance = point, distance
			end
		end
	end
	return best
end

local function signTarget(offer: Offer, plotModel: Instance, level: number): Attachment?
	if offer.kind == "Machine" then
		return promptTarget(offer, plotModel, level)
	end
	local floorStep = floorStepPoint(plotModel, level) -- L-607 : avant pointAtNextSlot (le 8e est occupé)
	if floorStep then
		return floorStep
	end
	if signAtUpgrade() then
		local atSlot = pointAtNextSlot(plotModel, level)
		if atSlot then
			return atSlot
		end
	end
	local stage = plotModel:GetAttribute(STAGE_ATTRIBUTE)
	local top = if type(stage) == "number" and stage == stage then math.clamp(math.floor(stage), 1, STAGE_POINT_MAX) else 1
	for n = top, 2, -1 do
		local point = attachmentIn(plotModel, string.format(STAGE_POINT_FORMAT, n))
		if point then
			return point
		end
	end
	local first = attachmentIn(plotModel, STAGE_POINT_NAME)
	if first then
		return first
	end
	local slot = nextSlot(plotModel, level)
	local best: Attachment? = nil
	local bestDistance = math.huge
	for _, found in Find.all(plotModel, DISPLAY_POINT_NAME) do
		if found:IsA("Attachment") then
			local point = found :: Attachment
			local distance = if slot then (point.WorldCFrame.Position - slot.WorldCFrame.Position).Magnitude else 0
			if best == nil or distance < bestDistance then
				best, bestDistance = point, distance
			end
		end
	end
	return best or slot
end

-- Panneau --------------------------------------------------------------------------------------------

local function folder(): Folder
	local current = signFolder
	if current and current.Parent == Workspace then
		return current
	end
	local created = Instance.new("Folder")
	created.Name = SIGN_FOLDER
	created.Parent = Workspace
	signFolder = created
	return created
end

-- Copie du modèle, debout au point, face de Board tournée comme le LookVector du point.
local function placeSign(template: Model, target: Attachment, plotModel: Instance): Model
	local sign = template:Clone()
	local board = Find.path(sign, BOARD_NAME) :: BasePart
	-- Règle de pose commune avec StoreReqSign (Shared/SignPose, L-108 point 5).
	local plotLook = if plotModel:IsA("PVInstance") then (plotModel :: PVInstance):GetPivot().LookVector else nil
	SignPose.place(sign, board, target, plotLook)
	for _, descendant in sign:GetDescendants() do
		if descendant:IsA("BasePart") then
			descendant.Anchored = true
		end
	end
	sign.Parent = folder()
	return sign
end

local function clearSign(entry: Entry)
	local click = entry.click
	if click then
		click:Disconnect()
		entry.click = nil
	end
	local robuxClick = entry.robuxClick
	if robuxClick then
		robuxClick:Disconnect()
		entry.robuxClick = nil
	end
	for board, link in boards do
		if link.entry == entry then
			boards[board] = nil
		end
	end
	local gui = entry.gui
	if gui then
		entry.gui = nil
		gui:Destroy()
	end
	local sign = entry.sign
	if sign then
		entry.sign = nil
		sign:Destroy()
	end
	entry.shownLevel = nil
end

local function clearPrompt(entry: Entry)
	local prompt = entry.prompt
	if prompt then
		entry.prompt = nil
		prompt:Destroy()
	end
end

local function clearEntry(entry: Entry)
	clearSign(entry)
	clearPrompt(entry)
	entry.target = nil
end

local function setText(root: Instance, name: string, text: string)
	local label = Find.path(root, name)
	if label and (label:IsA("TextLabel") or label:IsA("TextButton")) then
		(label :: any).Text = text
	end
end

local scheduleRefresh: () -> ()

-- L-467 partie 1 : Config/Monetization, cherché au premier besoin (false : absent, faux arbre de banc : bouton caché).
local monetizationModule: any = nil
local levelSkipPendingUntil = 0 -- os.clock() jusqu'où un 2e clic sur « +1 LEVEL » ne redemande rien

-- L-467 partie 1 : le palier « +1 LEVEL » à montrer pour le tapis du joueur local au niveau enregistré `level`, ou nil (bouton
-- caché) : amélioration du tapis, sous le niveau max, hors tuto, et Monetization.LevelSkipOffer. Affichage seulement : le
-- serveur refait tout.
local function levelSkipTier(offer: Offer, level: number): any
	if monetizationModule == nil then
		local ok, result = pcall(function(): any
			local module = Config:FindFirstChild("Monetization")
			return if module then (require :: any)(module) else nil
		end)
		monetizationModule = if ok and type(result) == "table" and type(result.LevelSkipOffer) == "function" then result else false
	end
	local m = monetizationModule
	if m == false or offer.id ~= m.LevelSkip.Upgrade or Formulas.UpgradeCost(offer.id, level) == nil then
		return nil
	end
	if m.TutorialNoPaidOffers(localPlayer) then
		return nil
	end
	local _, tier = m.LevelSkipOffer(level)
	return tier
end

-- L-467 partie 1 : clic ou appui sur RobuxButton (« +1 LEVEL »), chez le propriétaire : seule l'intention part au serveur.
local function onLevelSkip(offer: Offer, entry: Entry)
	if entry.owner ~= localPlayer or entry.sign == nil then
		return
	end
	local level = levelOf(localPlayer, offer.id)
	if level == nil or level ~= entry.shownLevel or os.clock() < levelSkipPendingUntil or levelSkipTier(offer, level) == nil then
		return
	end
	levelSkipPendingUntil = os.clock() + PENDING_TIMEOUT
	net.Client.PromptLevelSkip:Fire()
end

-- Clic ou appui sur BuyButton, chez le propriétaire.
local function onBuy(offer: Offer, entry: Entry)
	if entry.owner ~= localPlayer or entry.sign == nil then
		return
	end
	local level = levelOf(localPlayer, offer.id)
	if level == nil or level ~= entry.shownLevel or isPending(offer, level) then
		return -- prix affiché périmé, ou achat déjà demandé à ce niveau
	end
	if costOf(offer, localPlayer, level) == nil then
		return
	end
	offer.pendingLevel = level
	offer.pendingUntil = os.clock() + PENDING_TIMEOUT
	if SpendFx ~= nil and SpendFx.On() and entry.gui ~= nil then
		local button = Find.path(entry.gui :: SurfaceGui, BUY_NAME)
		if button ~= nil and button:IsA("GuiObject") then
			spendLevel[offer.id] = level
			SpendFx.Ask(`Upgrade:{offer.id}`, button)
		end
	end
	net.Client.BuyItem:Fire(offer.id)
	task.delay(PENDING_TIMEOUT, scheduleRefresh)
end

-- a406 (L-297 ; fiche vidéo de Cantin, section 3) : le panneau des présentoirs est caché pendant que la partie neuve
-- de la boutique se construit (attribut LOCAL ShopBuild.BusyAttribute de la parcelle, posé par ShopBuildController),
-- puis revient avec un pop : échelle ShopBuild.SignPopFrom → 1 en ShopBuild.SignPopTime s (Back Out, comme
-- UiMotion.Appear.Pop), le bas du panneau reste à sa place. Copie locale : rien de répliqué.
type SignHidden = { modifiers: { [Instance]: number }, guiEnabled: boolean }
local hiddenSigns: { [Model]: SignHidden } = setmetatable({}, { __mode = "k" }) :: any

local function popSign(sign: Model)
	local RunService = game:GetService("RunService")
	local TweenService = game:GetService("TweenService")
	local box, size = sign:GetBoundingBox()
	local pivot = sign:GetPivot()
	local lever = (box * CFrame.new(0, -size.Y / 2, 0)).Position - pivot.Position -- pivot → bas du panneau
	local base = sign:GetScale()
	local started = os.clock()
	local connection: RBXScriptConnection? = nil
	local function step()
		local t = math.min(1, (os.clock() - started) / ShopBuild.SignPopTime)
		local scale = ShopBuild.SignPopFrom + (1 - ShopBuild.SignPopFrom) * TweenService:GetValue(t, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
		if sign.Parent == nil or hiddenSigns[sign] ~= nil or t >= 1 then
			scale = 1
		end
		if sign.Parent ~= nil then
			sign:ScaleTo(base * scale)
			sign:PivotTo(pivot + lever * (1 - scale))
		end
		if scale == 1 and connection then
			connection:Disconnect()
			connection = nil
		end
	end
	connection = RunService.RenderStepped:Connect(step)
	step()
end

local function setSignHidden(sign: Model, gui: SurfaceGui, hidden: boolean)
	local saved = hiddenSigns[sign]
	if hidden then
		if saved == nil then
			local modifiers: { [Instance]: number } = {}
			for _, inst in sign:GetDescendants() do
				if inst:IsA("BasePart") or inst:IsA("Decal") then
					modifiers[inst] = (inst :: any).LocalTransparencyModifier;
					(inst :: any).LocalTransparencyModifier = 1
				end
			end
			hiddenSigns[sign] = { modifiers = modifiers, guiEnabled = gui.Enabled }
		end
		gui.Enabled = false
	elseif saved then
		hiddenSigns[sign] = nil
		for inst, before in saved.modifiers do
			(inst :: any).LocalTransparencyModifier = before
		end
		gui.Enabled = saved.guiEnabled
		popSign(sign)
	end
end

-- a419 (Features.Gamepad) : à la manette, le BuyButton du panneau ne se vise pas (pas de curseur) ; une invite sur Board
-- (même nom, touches et maintien que l'invite de repli : bouton Y) fait le même achat (onBuy, même garde), chez le
-- propriétaire seulement. Éteinte au clavier, à la souris, au doigt ou au niveau max ; détruite avec le panneau.
local function padPrompt(offer: Offer, entry: Entry, board: BasePart, wanted: boolean, cost: number?)
	local found = board:FindFirstChild(PROMPT_NAME)
	local prompt = if found and found:IsA("ProximityPrompt") then found :: ProximityPrompt else nil
	if not wanted or cost == nil then
		if prompt then
			prompt.Enabled = false
		end
		return
	end
	if prompt == nil then
		local fresh = Instance.new("ProximityPrompt")
		fresh.Name = PROMPT_NAME
		fresh.MaxActivationDistance = PROMPT_DISTANCE
		fresh.HoldDuration = HOLD_DURATION
		fresh.KeyboardKeyCode = KEYBOARD_KEY
		fresh.GamepadKeyCode = GAMEPAD_KEY
		fresh.RequiresLineOfSight = false
		fresh.Triggered:Connect(function()
			onBuy(offer, entry)
		end)
		fresh.Parent = board
		prompt = fresh
	end
	local current = prompt :: ProximityPrompt
	current.ActionText = string.format(if offer.kind == "Machine" then TEXT.Upgrade else TEXT.UnlockStand, Format.money(cost :: number))
	current.ObjectText = Upgrades.ById[offer.id].DisplayName
	current.Enabled = true
end

local function showSign(offer: Offer, entry: Entry, template: Model, plotModel: Instance, owner: Player, level: number, cost: number?)
	local target = signTarget(offer, plotModel, level)
	if target == nil then
		clearSign(entry)
		entry.target = nil
		return
	end
	local sign = entry.sign
	local gui = entry.gui
	local pose = target.WorldCFrame.Position
	local lastPose = entry.pose
	local moved = lastPose == nil or (lastPose - pose).Magnitude > 0.01
	if sign == nil or sign.Parent == nil or gui == nil or gui.Parent == nil or entry.target ~= target or moved then
		-- Neuf, déplacé (présentoir suivant, point avancé avec le fond), ou perdu : un panneau neuf.
		clearSign(entry)
		local fresh = placeSign(template, target, plotModel)
		local freshGui = Find.path(fresh, GUI_NAME) :: SurfaceGui
		entry.sign, entry.gui, entry.target, entry.pose = fresh, freshGui, target, pose
		local buy = Find.path(freshGui, BUY_NAME) :: GuiButton
		entry.click = buy.Activated:Connect(function()
			onBuy(offer, entry)
		end)
		local robuxButton = Find.path(freshGui, ROBUX_NAME)
		if robuxButton and robuxButton:IsA("GuiButton") then -- L-467 partie 1
			entry.robuxClick = robuxButton.Activated:Connect(function()
				onLevelSkip(offer, entry)
			end)
		end
		boards[Find.path(fresh, BOARD_NAME) :: BasePart] = { offer = offer, entry = entry }
		sign, gui = fresh, freshGui
	end
	local currentSign = sign :: Model
	local currentGui = gui :: SurfaceGui
	-- SurfaceGui : dans le PlayerGui du propriétaire (cliquable), sinon sur Board.
	local board = Find.path(currentSign, BOARD_NAME) :: BasePart
	local playerGui = if owner == localPlayer then localPlayer:FindFirstChildOfClass("PlayerGui") else nil
	if playerGui then
		currentGui.ResetOnSpawn = false
		currentGui.Adornee = board
		currentGui.Parent = playerGui
	elseif currentGui.Parent ~= board then
		currentGui.Parent = board -- Adornee = Board laissé : même surface
	end

	local upgrade = Upgrades.ById[offer.id]
	setText(currentGui, TITLE_NAME, upgrade.DisplayName)
	-- Tapis (v2) : niveau affiché = niveau enregistré + 1 (« Level 1 > Level 2 » au départ, jusqu'à 20).
	local shown = if offer.kind == "Machine" then level + 1 else level
	setText(currentGui, LEVEL_NAME, if cost then string.format(TEXT.SignLevel, shown, shown + 1) else TEXT.SignMax)
	-- Vague 42 (L-157 point 2, Clément) : Gain facultatif sous Level, « +16/s > +32/s » (gain du tapis au niveau
	-- actuel > au suivant, Formulas.TreadmillGain, Format.short) ; au niveau max, le gain actuel seul. Caché sur le
	-- panneau des présentoirs. Sans lui, rien ne change (ligne orange du ContractChecker).
	local gain = Find.path(currentGui, GAIN_NAME)
	if gain and (gain:IsA("TextLabel") or gain:IsA("TextButton")) then
		local gainLabel = gain :: GuiObject
		gainLabel.Visible = offer.id == "Treadmill"
		if offer.id == "Treadmill" then
			-- Retour testeur n°15 (05/12, Features.TreadmillSignShown / …Dev) : dans l'unité du HUD et des bulles (× trail,
			-- comme Formulas.ShownSpeed, × gamepasses d'entraînement, comme la pastille TrainingBoost) au lieu du gain brut.
			local factor = 1
			if Features.TreadmillSignShown == true or (Features.TreadmillSignShownDev == true and ProductIds.IsDev == true) then
				-- Protégé : un faux arbre de banc sans Config/Monetization garde le gain brut.
				local ok, value = pcall(function(): number
					local me = Players.LocalPlayer
					local trail = me:GetAttribute("TrailMultiplier")
					if Config:FindFirstChild("Monetization") == nil then
						return 1
					end
					local Monetization = require(Config:WaitForChild("Monetization")) :: any
					local zoneBonus = me:GetAttribute("ZoneSpeedBonus") -- Cantin 22/12 : zones braquées (TrainingService), nil zone 7 éteinte
					return (if type(trail) == "number" and trail > 0 then trail else 1)
						* (if type(zoneBonus) == "number" then zoneBonus else 1)
						* Monetization.TrainingMultiplier(function(key: string): boolean
							return me:GetAttribute("Pass" .. key) == true
						end)
				end)
				if ok and type(value) == "number" and value == value and value > 0 then
					factor = value
				end
			end
			local now = string.format(TEXT.SignGain, Format.short(Formulas.TreadmillGain(level) * factor))
			setText(currentGui, GAIN_NAME, if cost then `{now} > {string.format(TEXT.SignGain, Format.short(Formulas.TreadmillGain(level + 1) * factor))}` else now)
		end
	end
	local buy = Find.path(currentGui, BUY_NAME) :: GuiButton
	buy.Visible = cost ~= nil
	if cost then
		setText(buy, PRICE_NAME, Format.money(cost))
	end
	local robux = Find.path(currentGui, ROBUX_NAME)
	if robux and robux:IsA("GuiObject") then
		-- L-467 partie 1 : « +1 LEVEL » sur le tapis du joueur local (levelSkipTier) ; sinon caché, comme avant.
		local tier = if owner == localPlayer and cost then levelSkipTier(offer, level) else nil
		robux.Visible = tier ~= nil
		if tier then
			local amount = Find.path(robux, PRICE_NAME .. ".Amount") or Find.path(robux, PRICE_NAME)
			if amount and (amount:IsA("TextLabel") or amount:IsA("TextButton")) then
				(amount :: any).Text = tostring(tier.Price)
			end
		end
	end
	padPrompt(offer, entry, board, owner == localPlayer and Gamepad.IsActive() and not isPending(offer, level), cost) -- a419
	entry.shownLevel = level
	if offer.kind == "Stand" then -- a406 : caché pendant la construction (ShopBuildController), puis pop
		setSignHidden(currentSign, currentGui, plotModel:GetAttribute(ShopBuild.BusyAttribute) == true)
	end
end

-- Clic rattrapé (voir l'en-tête) : le point de l'écran `screen` (coordonnées d'un InputObject) touche-t-il
-- le BuyButton d'un panneau ? Le rayon traverse les pièces presque transparentes, jamais un mur opaque.
local function boardAt(screen: Vector3): (BasePart?, Vector3?)
	local camera = Workspace.CurrentCamera
	if camera == nil then
		return nil, nil
	end
	local ray = camera:ScreenPointToRay(screen.X, screen.Y)
	local ignored: { Instance } = {}
	local character = localPlayer.Character
	if character then
		table.insert(ignored, character)
	end
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	for _ = 1, CLICK_PASSES do
		params.FilterDescendantsInstances = ignored
		local hit = Workspace:Raycast(ray.Origin, ray.Direction * CLICK_RANGE, params)
		if hit == nil then
			return nil, nil
		end
		local part = hit.Instance
		if boards[part] then
			return part, hit.Position
		end
		if part.Transparency < SEE_THROUGH then
			return nil, nil -- mur opaque devant le panneau
		end
		table.insert(ignored, part)
	end
	return nil, nil
end

-- Le bouton actif d'un panneau du joueur sous ce point de l'écran (BuyButton ; L-467 partie 1 : RobuxButton, montré
-- seulement pour « +1 LEVEL », regardé en premier : un clic sur lui n'achète jamais en $) et son nom, ou nil. Un seul rayon.
local function buyAt(screen: Vector3): ({ offer: Offer, entry: Entry }?, string?)
	local board, point = boardAt(screen)
	local link = if board then boards[board] else nil
	if board == nil or point == nil or link == nil then
		return nil, nil
	end
	local gui = link.entry.gui
	if gui == nil or gui.Adornee ~= board then
		return nil, nil -- panneau d'un autre joueur (pas dans le PlayerGui)
	end
	-- Face avant (Front, LookVector) : à gauche de l'écran le +X de la pièce, en haut le +Y.
	local localPoint = board.CFrame:PointToObjectSpace(point)
	if localPoint.Z > -board.Size.Z / 2 + 0.05 then
		return nil, nil -- touché par le dos ou le côté
	end
	local canvas = gui.AbsoluteSize
	local x = (0.5 - localPoint.X / board.Size.X) * canvas.X
	local y = (0.5 - localPoint.Y / board.Size.Y) * canvas.Y
	for _, name in { ROBUX_NAME, BUY_NAME } do
		local buy = Find.path(gui, name)
		if buy and buy:IsA("GuiObject") and (buy :: GuiObject).Visible then -- caché : niveau max, ou pas de « +1 LEVEL »
			local corner, size = (buy :: GuiObject).AbsolutePosition, (buy :: GuiObject).AbsoluteSize
			if x >= corner.X and x <= corner.X + size.X and y >= corner.Y and y <= corner.Y + size.Y then
				return link, name
			end
		end
	end
	return nil, nil
end

local function onWorldClick(input: InputObject, processed: boolean)
	if processed then
		return -- Roblox l'a déjà donné à une interface (BuyButton.Activated compris)
	end
	local kind = input.UserInputType
	if kind ~= Enum.UserInputType.MouseButton1 and kind ~= Enum.UserInputType.Touch then
		return
	end
	local link, name = buyAt(input.Position)
	if link and name == ROBUX_NAME then
		onLevelSkip(link.offer, link.entry) -- L-467 partie 1 : « +1 LEVEL »
	elseif link then
		onBuy(link.offer, link.entry)
	end
end

-- Main au survol du bouton (demande de Cantin, 2026-11-10) : même quand une pièce invisible est
-- devant et que Roblox ne la montre pas lui-même. On ne remet l'icône que si c'est nous qui l'avons posée.
local handShown = false
local function onMouseMove(input: InputObject, processed: boolean)
	if input.UserInputType ~= Enum.UserInputType.MouseMovement then
		return
	end
	local over = not processed and buyAt(input.Position) ~= nil -- sur une interface : Roblox gère le curseur
	if over ~= handShown then
		handShown = over
		UserInputService.MouseIcon = if over then HAND_CURSOR else ""
	end
end

-- Maquettes de Clément au même endroit que les panneaux (voir l'en-tête) : retirées en jeu, ici seulement.
local function dropPreview(child: Instance)
	if child.Name == PREVIEW_FOLDER then
		child:Destroy()
	end
end

-- Invite de repli, chez le propriétaire (comportement d'avant L-082).
local function showPrompt(offer: Offer, entry: Entry, plotModel: Instance, level: number, cost: number?)
	local target = if cost then promptTarget(offer, plotModel, level) else nil
	if cost == nil or target == nil then
		clearPrompt(entry) -- niveau max, ou point pas encore chargé
		entry.target = nil
		return
	end
	local prompt = entry.prompt
	if prompt == nil or prompt.Parent ~= target then
		-- Déplacée (achat), ou détruite avec son point (streaming) : une invite neuve.
		clearPrompt(entry)
		local fresh = Instance.new("ProximityPrompt")
		fresh.Name = PROMPT_NAME
		fresh.MaxActivationDistance = PROMPT_DISTANCE
		fresh.HoldDuration = HOLD_DURATION
		fresh.KeyboardKeyCode = KEYBOARD_KEY
		fresh.GamepadKeyCode = GAMEPAD_KEY
		fresh.RequiresLineOfSight = false
		fresh.Triggered:Connect(function()
			local now = levelOf(localPlayer, offer.id)
			if now == nil or entry.prompt ~= fresh or not fresh.Enabled then
				return
			end
			offer.pendingLevel = now
			offer.pendingUntil = os.clock() + PENDING_TIMEOUT
			fresh.Enabled = false
			net.Client.BuyItem:Fire(offer.id)
			task.delay(PENDING_TIMEOUT, scheduleRefresh)
		end)
		fresh.Parent = target
		entry.prompt = fresh
		entry.target = target
		prompt = fresh
	end
	local current = prompt :: ProximityPrompt
	local price = Format.money(cost :: number)
	if offer.kind == "Machine" then
		local upgrade = Upgrades.ById[offer.id]
		current.ActionText = string.format(TEXT.Upgrade, price)
		current.ObjectText = string.format(TEXT.MachineLevel, upgrade.DisplayName, level + 1, upgrade.MaxLevel + 1)
	else
		local stands = floorStandsOf(localPlayer)
		current.ActionText = string.format(if ShopFloor.IsFloorStep(level, stands) then TEXT.BuildFloor else TEXT.UnlockStand, price)
		current.ObjectText = string.format(TEXT.Stands, ShopFloor.Total(level, stands)) -- a280 : étage compris
	end
	current.Enabled = not isPending(offer, level)
end

-- Mise à jour ----------------------------------------------------------------------------------------

local function ownerOf(plotModel: Instance): Player?
	local id = plotModel:GetAttribute(OWNER_ATTRIBUTE)
	if type(id) ~= "number" or id <= 0 then
		return nil
	end
	return Players:GetPlayerByUserId(id)
end

-- Points créés ici sur les machines d'une parcelle (libérée, changée de propriétaire ou retirée).
local function dropMadePoints(plotModel: Instance)
	for machine, point in madePoints do
		if machine == plotModel or machine:IsDescendantOf(plotModel) then
			point:Destroy()
			madePoints[machine] = nil
		end
	end
end

local function refreshAll()
	refreshQueued = false
	local template, reason = signTemplate()
	if template == nil and not fallbackSaid then
		fallbackSaid = true
		print(`[UpgradeController] {reason} : invites d'achat à la place des panneaux (L-082)`)
	end
	for plotModel, byId in entries do
		local owner = ownerOf(plotModel)
		if plotOwners[plotModel] ~= owner then
			plotOwners[plotModel] = owner
			for _, entry in byId do
				clearEntry(entry) -- parcelle libérée ou changée de propriétaire
				entry.owner = owner
			end
			dropMadePoints(plotModel)
		end
		for _, offer in offers do
			local entry = byId[offer.id]
			local level = if owner then levelOf(owner, offer.id) else nil
			if owner == nil or level == nil or (owner ~= localPlayer and ownSignsOnly()) then
				clearEntry(entry) -- profil pas encore chargé ; L-550 : parcelle d'un autre joueur
			elseif template then
				clearPrompt(entry)
				showSign(offer, entry, template, plotModel, owner, level, costOf(offer, owner, level))
			else
				clearSign(entry)
				if owner == localPlayer then
					showPrompt(offer, entry, plotModel, level, costOf(offer, owner, level))
				else
					clearPrompt(entry)
				end
			end
		end
	end
end

-- Une seule mise à jour par image, quel que soit le nombre d'événements.
scheduleRefresh = function()
	if not refreshQueued then
		refreshQueued = true
		task.defer(refreshAll)
	end
end

local function watchPlot(inst: Instance)
	if watchedPlots[inst] then
		return
	end
	local function onChange(_inst: Instance?)
		scheduleRefresh()
	end
	watchedPlots[inst] = {
		inst:GetAttributeChangedSignal(OWNER_ATTRIBUTE):Connect(onChange),
		inst:GetAttributeChangedSignal(STAGE_ATTRIBUTE):Connect(onChange),
		inst:GetAttributeChangedSignal(DEPTH_ATTRIBUTE):Connect(onChange),
		inst:GetAttributeChangedSignal(ShopBuild.BusyAttribute):Connect(onChange), -- a406 : panneau caché, puis pop
		inst.DescendantAdded:Connect(onChange),
		inst.DescendantRemoving:Connect(onChange),
	}
	local byId: { [string]: Entry } = {}
	for _, offer in offers do
		byId[offer.id] = {}
	end
	entries[inst] = byId
	scheduleRefresh()
end

local function unwatchPlot(inst: Instance)
	local connections = watchedPlots[inst]
	if connections then
		for _, connection in connections do
			connection:Disconnect()
		end
		watchedPlots[inst] = nil
	end
	local byId = entries[inst]
	if byId then
		for _, entry in byId do
			clearEntry(entry)
		end
		entries[inst] = nil
	end
	plotOwners[inst] = nil
	dropMadePoints(inst)
	scheduleRefresh()
end

-- Vague 72 (a246, L-229 B) : Unlock (2D) quand un présentoir demandé ici est débloqué (le rang de la boutique monte avec
-- lui) : niveau DisplaySlots plus haut que celui de la demande, au plus PENDING_TIMEOUT + UNLOCK_GRACE s après (V0).
local UNLOCK_SOUND = "Unlock"
local UNLOCK_OFFER = "DisplaySlots"
local UNLOCK_GRACE = 3

local function onUnlockLevel()
	for _, offer in offers do
		local asked = offer.pendingLevel
		local level = levelOf(localPlayer, offer.id)
		if offer.id == UNLOCK_OFFER and asked and level and level > asked and os.clock() < offer.pendingUntil + UNLOCK_GRACE then
			offer.pendingLevel = nil
			local anim = Shared:FindFirstChild("Anim")
			local module = if anim then anim:FindFirstChild("MarkerSounds") else nil
			if module and module:IsA("ModuleScript") then
				pcall(function()
					(require(module) :: any).play(UNLOCK_SOUND, nil)
				end)
			end
		end
	end
end

local function watchPlayer(player: Player)
	for _, offer in offers do
		player:GetAttributeChangedSignal(string.format(LEVEL_FORMAT, offer.id)):Connect(scheduleRefresh)
		if offer.kind == "Stand" then
			player:GetAttributeChangedSignal(FLOOR_STANDS_ATTRIBUTE):Connect(scheduleRefresh) -- a280 : étage ouvert ou fermé
		end
		if player == localPlayer and offer.id == UNLOCK_OFFER then
			player:GetAttributeChangedSignal(string.format(LEVEL_FORMAT, offer.id)):Connect(onUnlockLevel)
		end
		if player == localPlayer and SpendFx ~= nil then
			-- Lot D (F-063) : achat confirmé (niveau au-dessus de celui du clic) : gerbe d'achat.
			player:GetAttributeChangedSignal(string.format(LEVEL_FORMAT, offer.id)):Connect(function()
				local before = spendLevel[offer.id]
				local level = levelOf(localPlayer, offer.id)
				if before ~= nil and level ~= nil and level > before then
					spendLevel[offer.id] = nil
					SpendFx.Confirm(`Upgrade:{offer.id}`)
				end
			end)
		end
	end
	if player == localPlayer then
		-- Retour testeur n°15 : le gain du panneau du tapis suit le trail et les gamepasses d'entraînement. Protégé : un
		-- faux Player de banc n'a pas toujours ces signaux.
		pcall(function()
			player:GetAttributeChangedSignal("TrailMultiplier"):Connect(scheduleRefresh)
			-- L-467 partie 1 : le bouton « +1 LEVEL » se cache pendant le tuto et revient à sa fin.
			player:GetAttributeChangedSignal("TutorialStep"):Connect(scheduleRefresh)
			player.AttributeChanged:Connect(function(name: string)
				if string.sub(name, 1, 4) == "Pass" or name == "ZoneSpeedBonus" then
					scheduleRefresh()
				end
			end)
		end)
	end
	scheduleRefresh()
end

-- a446 (L-305) : voir l'en-tête (API).
function UpgradeController.GetBuyableStand(): Instance?
	local level = levelOf(localPlayer, "DisplaySlots")
	if level == nil then
		return nil
	end
	for _, plotModel in CollectionService:GetTagged(PLOT_TAG) do
		if plotModel:GetAttribute(OWNER_ATTRIBUTE) == localPlayer.UserId and plotModel:IsDescendantOf(Workspace) then
			if smallScreens() and floorStepPoint(plotModel, level) ~= nil then
				return nil
			end
			local slot = nextSlot(plotModel, level)
			local holder = if slot then slot.Parent else nil
			return if holder and holder:IsA("BasePart") then holder else nil
		end
	end
	return nil
end

function UpgradeController.GetTreadmillBoard(): BasePart?
	for _, byId in entries do
		local entry = byId.Treadmill
		local sign = if entry and entry.owner == localPlayer then entry.sign else nil
		local board = if sign and sign.Parent then Find.path(sign, BOARD_NAME) else nil
		if board and board:IsA("BasePart") then
			return board
		end
	end
	return nil
end

function UpgradeController.Start()
	-- Peut attendre que le serveur ait créé les remotes.
	net = require(Shared:WaitForChild("Net"):WaitForChild("Net") :: ModuleScript) :: any

	for _, child in Workspace:GetChildren() do
		dropPreview(child)
	end
	Workspace.ChildAdded:Connect(dropPreview)
	UserInputService.InputBegan:Connect(onWorldClick)
	UserInputService.InputChanged:Connect(onMouseMove)
	if Gamepad.Config() then
		Gamepad.OnChanged(function()
			scheduleRefresh() -- a419 : invite des panneaux allumée ou éteinte
		end)
	end

	-- L-467 partie 1 : un interrupteur changé sans republier (Shared/LiveFeatures : TreadmillLevelRobux, RobuxShop) remontre ou
	-- cache « +1 LEVEL ».
	pcall(function()
		local live = Shared:FindFirstChild("LiveFeatures")
		if live and live:IsA("ModuleScript") then
			(require :: any)(live).OnChanged(function(name: string)
				if string.sub(name, 1, 19) == "TreadmillLevelRobux" or name == "RobuxShop" then
					scheduleRefresh()
				end
			end)
		end
	end)

	Players.PlayerAdded:Connect(watchPlayer)
	Players.PlayerRemoving:Connect(function()
		scheduleRefresh()
	end)
	for _, player in Players:GetPlayers() do
		watchPlayer(player)
	end
	-- Réapparition : SignGui a ResetOnSpawn = false ; une vérification de plus ne coûte rien.
	localPlayer.CharacterAdded:Connect(function()
		scheduleRefresh()
	end)
	CollectionService:GetInstanceAddedSignal(PLOT_TAG):Connect(watchPlot)
	CollectionService:GetInstanceRemovedSignal(PLOT_TAG):Connect(unwatchPlot)
	for _, inst in CollectionService:GetTagged(PLOT_TAG) do
		watchPlot(inst)
	end
end

return UpgradeController
