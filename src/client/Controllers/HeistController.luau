--!strict
-- HeistController (DEV-015, client) : invites de prise sur les colis des magasins PNJ et chrono
-- du braquage (Partie 1, sections 5.3 et 9.4).
--
-- Rôle :
--   - Sur chaque colis d'un rayon (dossier `ShelfBoxes` d'un magasin taggé NPCStore, rempli par
--     StoreHeistService), une invite ProximityPrompt créée ici, sur l'Attachment ShelfSlot_xx du
--     colis : maintien = temps de prise de la rareté du colis (vague 76 : attribut BoxRarity du colis,
--     Rarities.GrabTime ; plus de types Standard, Premium, Luxe),
--     portée = Balance.Heist.GrabMaxDistance. Textes en anglais (L-036) : « Steal », « Rare Box ».
--     L'étiquette BB_Box et le contour du colis sont gérés par ShelfBoxController. L'invite n'est
--     active que si le magasin est ouvert
--     (HeistOpen), le colis posé (Landed), les mains vides (attribut Carrying du joueur, posé par
--     CarryService), le joueur dans le volume Bounds du magasin et, pendant l'avance du casseur,
--     seulement pour le casseur.
--   - Début du maintien : GrabItem(slotId). Invite déclenchée : GrabItem(slotId) une seconde fois
--     (le serveur vérifie la durée entre les deux) et animation Grab (AnimationController s'il est
--     là). Le serveur décide de tout : ce contrôleur ne fait que demander.
--   - HeistTimer(storeId, endsAt) : chrono du braquage, endsAt en heure serveur
--     (workspace:GetServerTimeNow()), 0 = masqué. Relayé à OnTimer : HudController l'affiche dans
--     UI_HUD.HeistTimer (DEV-021). En Studio, une ligne dans la sortie à chaque envoi du serveur.
--   - Ouverture sur le rayon (vague 31, L-112 ; seul déroulé depuis la vague 53, l'interrupteur
--     Features.ShelfOpen est parti) : sur un colis fermé, l'invite « Open » (maintien = GrabTime du type du colis,
--     comme la prise) demande OpenShelfBox(slotId) au début et à la fin du maintien ; plus d'invite sur
--     ce colis pendant son ouverture (attribut ShelfOpenState,
--     Shared/ShelfOpenState ; l'animation est à ShelfOpenController) ni pendant sa cinématique (a421, L-316 : attribut
--     RevealId du colis), et aucune invite pour l'ouvreur tant que la sienne tourne (RevealProtected du Player, comme
--     le refus du serveur). Sur l'objet sorti (tag ShelfItem),
--     l'invite « Steal » demande GrabItem(slotId) au début et à la fin du maintien, comme un colis
--     (maintien : BoxRarity de l'objet, sinon celle du colis qui était à cet emplacement) ; cachée chez les
--     autres joueurs tant que ShelfReservedUntil n'est pas passé (le serveur revérifie).
--     a264 (vague 78) : comme celle d'un colis, coupée tant que l'objet vole vers son rayon (Landed = false,
--     retour après « Caught ») et rallumée dès Landed ; un appui pendant le vol n'envoie rien. Avant, elle
--     s'allumait ≈ 0,34 s avant la pose : le serveur refusait le début (« objet en vol »), prenait la fin pour
--     un début, et l'appui suivant donnait l'objet tout de suite.
--
-- API (client) :
--   HeistController.OnTimer(fn(storeId, endsAt, police)) -> déconnexion   (endsAt = 0 : chrono masqué ;
--       police = true : chrono de police lancé au premier coup sur la vitrine, vague 40)
--   HeistController.IsPoliceTimer(storeId) -> boolean   (le chrono affiché de ce magasin est celui de la police)
--   HeistController.GetTimers() -> { [storeId]: endsAt }   (copie des chronos affichés)
--   HeistController.NoTimer() -> boolean   (Features.HeistNoTimer en vigueur, avec le braquage sous surveillance)
--   HeistController.InHeist() -> boolean   (braquage sans chrono en cours chez le joueur local, voir plus bas)
--
-- Braquage sans chrono (Cantin 05/12 ; Features.HeistNoTimer / HeistNoTimerDev, effectif seulement avec
-- StoreStealth et GuardAlert, comme StoreHeistService.Stealth.On, lus à chaque envoi du serveur) : un chrono
-- « HEIST » reçu (police absent) n'est plus affiché : il n'entre pas dans GetTimers, les écouteurs de OnTimer
-- reçoivent 0 (HudController, masques, tic, bandeau de zone, tension n'en voient plus rien) ; il est gardé à part
-- (hiddenTimers) pour InHeist. Le chrono de police de la casse reste affiché comme avant. Le serveur n'est pas
-- touché : il envoie les mêmes remotes, ses règles (entrée, fermeture, vigiles) ne changent pas.
-- InHeist (pour MusicController) : avec NoTimer, vrai tant qu'un chrono HEIST caché n'est pas fini (de la casse à
-- l'entrée) ou que le joueur est entré dans un magasin (attribut StealthStore de StoreHeistService), hors de sa
-- cinématique d'ouverture (RevealProtected) ; sans NoTimer : toujours faux.
--
-- Pas à travers une étagère (Cantin 05/12 ; Features.ShelfSight / ShelfSightDev, Shared/ShelfSight) : les invites
-- « Open » et « Steal » d'un magasin PNJ se cachent quand un décor solide coupe les deux lignes du joueur (racine et
-- tête) vers l'Attachment de l'emplacement, la règle que le serveur applique (StoreHeistService.reachRefusal).
-- RequiresLineOfSight reste false (le colis lui-même cachait l'invite). Coupé : comme avant.

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Balance = require(Shared:WaitForChild("Config"):WaitForChild("Balance"))
local Rarities = require(Shared:WaitForChild("Config"):WaitForChild("Rarities"))
local Items = require(Shared:WaitForChild("Config"):WaitForChild("Items"))
local Mutations = require(Shared:WaitForChild("Config"):WaitForChild("Mutations"))
local ShelfOpenState = require(Shared:WaitForChild("ShelfOpenState"))
-- Cantin 11/12 (Features.BigItemPrompt) : invite d'un objet sorti énorme à portée de main (Shared/BigItemPrompt) ;
-- protégé : absent ou coupé, sur sa pièce principale comme avant.
local BigItemPrompt: any = (function(): any
	local found = Shared:FindFirstChild("BigItemPrompt")
	if found == nil then
		return nil
	end
	local ok, module = pcall(require, found :: any)
	return if ok and type(module) == "table" then module else nil
end)()

-- Ce que ce contrôleur utilise d'AnimationController (a09).
type AnimationApi = {
	PlayPlayer: (name: string) -> AnimationTrack?,
	StopPlayer: ((name: string, fadeTime: number?) -> ())?, -- prise refusée (GrabRefusedStop) ; absent : Grab joue jusqu'au bout
}

type TimerListener = (storeId: string, endsAt: number, police: boolean) -> () -- police : vague 40

type StoreWatch = {
	Model: Model,
	Bounds: BasePart?,
	Folder: Instance?,
	Prompts: { [Instance]: ProximityPrompt }, -- colis → son invite
	Connections: { RBXScriptConnection },
	FolderConnections: { RBXScriptConnection },
}

local STORE_TAG = "NPCStore" -- contrat 2.1
-- Vague 42 (a148) : rayon d'événement de StoreHeistService (coffre de la Fortune Tower, camion), suivi comme
-- un magasin : mêmes invites « Open » puis « Steal », sans volume Bounds.
local EVENT_TAG = "EventShelf"
local BOUNDS_NAME = "Bounds" -- contrat 10.4
-- Posés par StoreHeistService (mêmes noms là-bas).
local BOXES_FOLDER = "ShelfBoxes"
local OPEN_ATTRIBUTE = "HeistOpen"
local EXCLUSIVE_ATTRIBUTE = "HeistExclusiveUntil"
local BREAKER_ATTRIBUTE = "HeistBreakerId"
local SLOT_ID_ATTRIBUTE = "SlotId"
local SLOT_ATTRIBUTE = "Slot"
local LANDED_ATTRIBUTE = "Landed"
-- Posé par CarryService sur le Player tant qu'il porte (Id de rareté).
local CARRYING_ATTRIBUTE = "Carrying"
-- HeistNoTimer : posé par StoreHeistService (Stealth.Attribute) sur le Player entré, vivant et dans le volume Bounds.
local STEALTH_ATTRIBUTE = "StealthStore"
local PROMPT_NAME = "GrabPrompt"
local GRAB_ANIMATION = "Grab" -- contrat 2.4

-- V0 proposé, absent du doc : invites revues 5 fois par seconde (volume Bounds, fin de l'avance).
local REFRESH_INTERVAL = 0.2
-- V0 proposé, absent du doc : invite visible un demi-stud avant la portée du serveur, pour qu'un
-- léger retard de la position côté serveur ne fasse pas refuser la prise.
local PROMPT_DISTANCE_MARGIN = 0.5
-- a265 (vague 79), V0 proposé, absent du doc : relâché plus de 0,1 s avant la fin du maintien = annulé ("Cancel"
-- envoyé au serveur, qui vide le maintien). La marge évite d'annuler un maintien conclu si le relâché arrive avant Triggered.
local HOLD_CANCEL_MARGIN = 0.1
-- V0 proposé, absent du doc : sous le texte de l'invite, la rareté du colis, en anglais (L-036) :
-- « Common Box », « Rare Box »… (vague 76 : Rarities DisplayName + BOX_SUFFIX).
local BOX_SUFFIX = "Box"

-- Ouverture sur le rayon (L-112). V0 proposé, absent du doc : textes en anglais (L-036) ; après un appui
-- sur « Open », l'invite reste coupée 1 s en attendant l'état posé par le serveur (pas de double envoi).
local OPEN_ACTION_TEXT = "Open"
local ITEM_ACTION_TEXT = "Steal"
local ITEM_PROMPT_NAME = "ShelfItemPrompt"
local OPEN_PENDING_TIME = 1

-- Prise refusée (29/11, Cantin : pour la V1, Grab part tout de suite au Triggered, avant la réponse du serveur ;
-- Features.GrabRefusedStop / GrabRefusedStopDev). Le serveur ne répond rien à un refus : le client le sait à l'absence
-- de l'attribut Carrying (CarryService) à la fin d'une attente (grabRefusalDelay), et arrête alors Grab en fondu court.
-- Rien d'autre à remettre : la boucle CarryIdle/CarryRun, le colis tenu et sa pose ne partent qu'à l'arrivée de
-- Carrying (CarryController, AnimationController.SetCarrying). Prise acceptée mais Carrying arrivé après l'attente : le
-- portage part quand même, directement en boucle (AfterGrab sans Grab en cours). V0 proposés, absents du doc :
local GRAB_REFUSAL_WAIT = 0.35 -- s, avant l'aller-retour réseau
local GRAB_REFUSAL_MAX = 1.2 -- s, attente la plus longue
local GRAB_REFUSAL_FADE = 0.15 -- s, fondu de l'arrêt de Grab

local IS_STUDIO = RunService:IsStudio()

local localPlayer = Players.LocalPlayer

local HeistController = {}

local Net: any = nil
local animation: AnimationApi? = nil
local watches: { [Instance]: StoreWatch } = {}
local timers: { [string]: number } = {}
local policeTimers: { [string]: boolean } = {} -- storeId → le chrono affiché est celui de la police (vague 40)
local hiddenTimers: { [string]: number } = {} -- HeistNoTimer : chronos HEIST reçus mais pas affichés (storeId → endsAt)
local timerListeners: { TimerListener } = {}
local openPending: { [Instance]: number } = {} -- colis → os.clock() de l'appui sur « Open »
local rarityBySlot: { [string]: string } = {} -- SlotId → rareté du dernier colis vu à cet emplacement (vague 76)
local slotNameBySlot: { [string]: string } = {} -- ShelfSight : SlotId → nom de l'Attachment ShelfSlot_xx de cet emplacement
local itemPrompts: { [Model]: ProximityPrompt } = {} -- objets sortis (tag ShelfItem) → leur invite
local itemLandedConnections: { [Model]: RBXScriptConnection } = {} -- a264 : objet sorti → suivi de Landed
local saidItemSlot = false
local grabToken = 0 -- Grab lancés par une prise (attente de Carrying de la prise refusée)

local function inside(part: BasePart, point: Vector3): boolean
	local p = part.CFrame:PointToObjectSpace(point)
	local h = part.Size / 2
	return math.abs(p.X) <= h.X and math.abs(p.Y) <= h.Y and math.abs(p.Z) <= h.Z
end

local function localRoot(): BasePart?
	local character = localPlayer.Character
	local root = if character then character:FindFirstChild("HumanoidRootPart") else nil
	if root and root:IsA("BasePart") then
		return root
	end
	return nil
end

local function boundsOf(watch: StoreWatch): BasePart?
	local bounds = watch.Bounds
	if bounds and bounds:IsDescendantOf(watch.Model) then
		return bounds
	end
	local found = watch.Model:FindFirstChild(BOUNDS_NAME, true)
	watch.Bounds = if found and found:IsA("BasePart") then found else nil
	return watch.Bounds
end

-- Le joueur peut-il prendre un colis dans ce magasin, en ce moment ? (Le serveur revérifie tout.)
local function canGrabHere(watch: StoreWatch): boolean
	local model = watch.Model
	if model:GetAttribute(OPEN_ATTRIBUTE) ~= true then
		return false
	end
	if localPlayer:GetAttribute(CARRYING_ATTRIBUTE) ~= nil then
		return false
	end
	if localPlayer:GetAttribute(ShelfOpenState.ProtectedAttribute) == true then
		return false -- a421 (L-316) : sa cinématique d'ouverture tourne, le serveur refuse tout (reachRefusal)
	end
	local exclusiveUntil = model:GetAttribute(EXCLUSIVE_ATTRIBUTE)
	if
		type(exclusiveUntil) == "number"
		and Workspace:GetServerTimeNow() < exclusiveUntil
		and model:GetAttribute(BREAKER_ATTRIBUTE) ~= localPlayer.UserId
	then
		return false -- avance du casseur
	end
	local root = localRoot()
	if CollectionService:HasTag(model, EVENT_TAG) then
		return root ~= nil -- vague 42 : rayon d'événement, sans volume Bounds (la portée de l'invite suffit)
	end
	local bounds = boundsOf(watch)
	return root ~= nil and bounds ~= nil and inside(bounds, root.Position)
end

-- Cantin 05/12 (Features.ShelfSight) : Shared/ShelfSight, cherché une fois ; absent : la distance seule, comme avant.
local sightModule: any = nil
local sightSearched = false
local function sightApi(): any
	if not sightSearched then
		sightSearched = true
		local module = Shared:FindFirstChild("ShelfSight")
		if module and module:IsA("ModuleScript") then
			local ok, result = pcall(require, module)
			sightModule = if ok and type(result) == "table" then result else nil
		end
	end
	return sightModule
end

-- ShelfSight : le joueur voit-il `target` (même règle que StoreHeistService.reachRefusal) ? Rayon d'événement, interrupteur
-- coupé ou trop loin pour l'invite (elle ne se montre pas de toute façon) : oui, sans rayon lancé.
local function sightClear(watch: StoreWatch, target: Vector3): boolean
	if CollectionService:HasTag(watch.Model, EVENT_TAG) then
		return true
	end
	local sight = sightApi()
	if sight == nil then
		return true
	end
	local root = localRoot()
	if root == nil or (root.Position - target).Magnitude > Balance.Heist.GrabMaxDistance + 1 then
		return true
	end
	local ok, clear = pcall(function(): boolean
		return not sight.On() or sight.Clear(sight.Origins(localPlayer.Character), target, watch.Model)
	end)
	return not ok or clear == true
end

local function refreshStore(watch: StoreWatch)
	if next(watch.Prompts) == nil then
		return
	end
	local allowed = canGrabHere(watch)
	local clock = os.clock()
	for box, prompt in watch.Prompts do
		local enabled = allowed and box:GetAttribute(LANDED_ATTRIBUTE) ~= false
		if enabled then
			-- Colis fermé seulement (ni ouverture d'avant, ni cinématique : a421, L-316), et pas juste après un appui.
			local pendingAt: number? = openPending[box]
			if pendingAt and clock - pendingAt >= OPEN_PENDING_TIME then
				openPending[box] = nil
				pendingAt = nil
			end
			enabled = box:GetAttribute(ShelfOpenState.StateAttribute) == nil
				and box:GetAttribute(ShelfOpenState.RevealIdAttribute) == nil
				and pendingAt == nil
		end
		local anchor = prompt.Parent
		if enabled and anchor and anchor:IsA("Attachment") then
			enabled = sightClear(watch, (anchor :: Attachment).WorldPosition) -- ShelfSight
		end
		prompt.Enabled = enabled
	end
end

-- Magasin d'un objet sorti : son ancêtre suivi, sinon celui dont le volume Bounds le contient.
local function storeOfItem(item: Model): StoreWatch?
	local current = item.Parent
	while current ~= nil and current ~= Workspace do
		local watch = watches[current]
		if watch then
			return watch
		end
		current = current.Parent
	end
	local position = item:GetPivot().Position
	for _, watch in watches do
		local bounds = boundsOf(watch)
		if bounds and inside(bounds, position) then
			return watch
		end
	end
	return nil
end

-- L'invite de prise d'un objet sorti : active comme celle d'un colis, et seulement pour l'ouvreur tant que
-- l'objet lui est réservé (ShelfReservedBy, ShelfReservedUntil).
local function refreshItems()
	if next(itemPrompts) == nil then
		return
	end
	local now = Workspace:GetServerTimeNow()
	for item, prompt in itemPrompts do
		local watch = storeOfItem(item)
		-- a264 : pas tant que l'objet vole vers son rayon (le serveur refuserait le début du maintien).
		local enabled = watch ~= nil and item:GetAttribute(LANDED_ATTRIBUTE) ~= false and canGrabHere(watch)
		if enabled then
			local reservedUntil = item:GetAttribute(ShelfOpenState.ReservedUntilAttribute)
			if type(reservedUntil) == "number" and now < reservedUntil then
				enabled = item:GetAttribute(ShelfOpenState.ReservedByAttribute) == localPlayer.UserId
			end
		end
		if enabled and watch then
			-- ShelfSight : vers l'Attachment de son emplacement, comme le serveur (sinon le pivot de l'objet).
			local slotId = item:GetAttribute(SLOT_ID_ATTRIBUTE)
			local slotName = if type(slotId) == "string" then slotNameBySlot[slotId] else nil
			local slot = if slotName then watch.Model:FindFirstChild(slotName, true) else nil
			local target = if slot and slot:IsA("Attachment") then (slot :: Attachment).WorldPosition else item:GetPivot().Position
			enabled = sightClear(watch, target)
		end
		prompt.Enabled = enabled
	end
end

local function refreshAll()
	for _, watch in watches do
		refreshStore(watch)
	end
	refreshItems()
end

-- Interrupteur `name` de Config/Features allumé partout, ou `name`Dev allumé dans le jeu DEV (Config/ProductIds.IsDev).
-- Module absent ou en erreur (bancs) : éteint.
local function featureOn(name: string): boolean
	local ok, on = pcall(function(): boolean
		local config = Shared:WaitForChild("Config")
		local Features = require(config:WaitForChild("Features")) :: any
		if Features[name] == true then
			return true
		end
		if Features[name .. "Dev"] ~= true then
			return false
		end
		local ProductIds = require(config:WaitForChild("ProductIds")) :: any
		return ProductIds.IsDev == true
	end)
	return ok and on == true
end

-- Délai d'attente de Carrying après l'appui : GRAB_REFUSAL_WAIT + deux fois GetNetworkPing (aller-retour, quelle que
-- soit sa définition), au plus GRAB_REFUSAL_MAX.
local function grabRefusalDelay(): number
	local ok, ping = pcall(function(): number
		return localPlayer:GetNetworkPing()
	end)
	local latency = if ok and type(ping) == "number" and ping > 0 then ping else 0
	return math.min(GRAB_REFUSAL_WAIT + 2 * latency, GRAB_REFUSAL_MAX)
end

-- Grab n° `token` : toujours sans Carrying à la fin de l'attente = prise refusée, le geste s'arrête en fondu court.
-- Un Grab plus récent (autre appui) a sa propre attente.
local function stopGrabIfRefused(token: number)
	if token ~= grabToken or localPlayer:GetAttribute(CARRYING_ATTRIBUTE) ~= nil then
		return
	end
	local api = animation
	local stop = if api then api.StopPlayer else nil
	if stop then
		pcall(stop, GRAB_ANIMATION, GRAB_REFUSAL_FADE)
	end
end

local function playGrab()
	local api = animation
	if api then
		pcall(api.PlayPlayer, GRAB_ANIMATION)
		if featureOn("GrabRefusedStop") then
			grabToken += 1
			task.delay(grabRefusalDelay(), stopGrabIfRefused, grabToken)
		end
	end
end

local function removePrompt(watch: StoreWatch, box: Instance)
	local prompt = watch.Prompts[box]
	openPending[box] = nil
	if prompt then
		watch.Prompts[box] = nil
		prompt:Destroy()
	end
end

-- Objets sortis (L-112) ---------------------------------------------------------------------------

local function removeItemPrompt(instance: Instance)
	if not instance:IsA("Model") then
		return
	end
	local prompt = itemPrompts[instance :: Model]
	if prompt then
		itemPrompts[instance :: Model] = nil
		prompt:Destroy()
	end
	local landed = itemLandedConnections[instance :: Model]
	if landed then
		itemLandedConnections[instance :: Model] = nil
		landed:Disconnect()
	end
end

local function addItemPrompt(instance: Instance)
	if not instance:IsA("Model") or itemPrompts[instance :: Model] then
		return
	end
	local item = instance :: Model
	local slotId = item:GetAttribute(SLOT_ID_ATTRIBUTE)
	local anchor = item.PrimaryPart or item:FindFirstChildWhichIsA("BasePart", true)
	if type(slotId) ~= "string" or anchor == nil then
		if IS_STUDIO and not saidItemSlot then
			saidItemSlot = true
			warn(`[HeistController] objet sorti {item.Name} sans attribut SlotId (ou sans pièce) : pas d'invite de prise (L-112)`)
		end
		return
	end
	local rarityAttribute = item:GetAttribute(ShelfOpenState.BoxRarityAttribute)
	local boxRarity = if type(rarityAttribute) == "string" then rarityAttribute else rarityBySlot[slotId]
	local itemId = item:GetAttribute("ItemId")
	local def = if type(itemId) == "string" then Items.ById[itemId] else nil
	local mutation = {
		Size = item:GetAttribute("MutationSize"),
		Effect = item:GetAttribute("MutationEffect"),
	}
	local prompt = Instance.new("ProximityPrompt")
	prompt.Name = ITEM_PROMPT_NAME
	prompt.ActionText = ITEM_ACTION_TEXT
	prompt.ObjectText = if def then Mutations.ItemName(def.DisplayName, mutation) else ""
	prompt.HoldDuration = if boxRarity then Rarities.GrabTime(boxRarity) else 0
	local distance = math.max(Balance.Heist.GrabMaxDistance - PROMPT_DISTANCE_MARGIN, 1)
	prompt.MaxActivationDistance = distance
	-- Model:ScaleTo agrandit aussi les invites du modèle : l'objet sort à 0,2 de sa taille (ShelfOpenController),
	-- une invite posée à ce moment passait à 7,5 × 5 = 37,5 studs en revenant à 1. Portée remise à chaque fois.
	prompt:GetPropertyChangedSignal("MaxActivationDistance"):Connect(function()
		if prompt.MaxActivationDistance ~= distance then
			prompt.MaxActivationDistance = distance
		end
	end)
	prompt.RequiresLineOfSight = false
	prompt.Enabled = false
	-- a264 : un appui n'est accepté qu'objet posé (Landed), comme l'invite.
	local function flying(): boolean
		return item:GetAttribute(LANDED_ATTRIBUTE) == false
	end
	-- a265 (vague 79) : étape envoyée avec chaque appel ; relâché avant la fin = "Cancel" (le serveur vide le maintien).
	local holdBegan: number? = nil
	prompt.PromptButtonHoldBegan:Connect(function()
		if flying() then
			return
		end
		holdBegan = os.clock()
		Net.Client.GrabItem:Fire(slotId, "Begin") -- début du maintien
	end)
	prompt.PromptButtonHoldEnded:Connect(function()
		local began = holdBegan
		holdBegan = nil
		if began and os.clock() - began < prompt.HoldDuration - HOLD_CANCEL_MARGIN then
			Net.Client.GrabItem:Fire(slotId, "Cancel")
		end
	end)
	prompt.Triggered:Connect(function()
		holdBegan = nil
		if flying() then
			return
		end
		Net.Client.GrabItem:Fire(slotId, "End") -- fin du maintien
		playGrab()
	end)
	-- Cantin 11/12 (Features.BigItemPrompt) : objet énorme, invite au point de sa boîte le plus proche du perso (le
	-- serveur mesure la même distance, StoreHeistService.reachRefusal) ; sinon sur sa pièce principale comme avant.
	local point = if BigItemPrompt then BigItemPrompt.Attach(prompt, item, anchor) else nil
	prompt.Parent = point or anchor
	itemPrompts[item] = prompt
	-- a264 : invite rallumée dès la pose, sans attendre le prochain tour de REFRESH_INTERVAL.
	itemLandedConnections[item] = item:GetAttributeChangedSignal(LANDED_ATTRIBUTE):Connect(refreshItems)
	refreshItems()
end

local function addPrompt(watch: StoreWatch, box: Instance)
	if watch.Prompts[box] then
		return
	end
	if CollectionService:HasTag(box, ShelfOpenState.ItemTag) then
		return -- objet sorti : son invite à part (addItemPrompt)
	end
	local slotId = box:GetAttribute(SLOT_ID_ATTRIBUTE)
	local slotName = box:GetAttribute(SLOT_ATTRIBUTE)
	local boxRarity = box:GetAttribute(ShelfOpenState.BoxRarityAttribute)
	if type(slotId) ~= "string" or type(slotName) ~= "string" or type(boxRarity) ~= "string" then
		return
	end
	rarityBySlot[slotId] = boxRarity
	slotNameBySlot[slotId] = slotName
	local info = Rarities.ById[boxRarity]
	local anchor = watch.Model:FindFirstChild(slotName, true)
	if info == nil or anchor == nil or not anchor:IsA("Attachment") then
		return
	end
	local prompt = Instance.new("ProximityPrompt")
	prompt.Name = PROMPT_NAME
	-- L-112 : rester appuyé ouvre le colis sur place (Cantin, 2026-11-13 : même maintien que la prise,
	-- vague 76 : temps de prise de la rareté du colis) ; le serveur vérifie la durée, tire la chance et décide de tout.
	prompt.ActionText = OPEN_ACTION_TEXT
	prompt.ObjectText = `{info.DisplayName} {BOX_SUFFIX}`
	prompt.HoldDuration = Rarities.GrabTime(boxRarity)
	prompt.MaxActivationDistance = math.max(Balance.Heist.GrabMaxDistance - PROMPT_DISTANCE_MARGIN, 1)
	prompt.RequiresLineOfSight = false -- les rayons cachent parfois le colis
	prompt.Enabled = false
	-- a265 (vague 79) : étape envoyée avec chaque appel ; relâché avant la fin = "Cancel" (le serveur vide le maintien).
	local holdBegan: number? = nil
	prompt.PromptButtonHoldBegan:Connect(function()
		holdBegan = os.clock()
		Net.Client.OpenShelfBox:Fire(slotId, "Begin") -- début du maintien
	end)
	prompt.PromptButtonHoldEnded:Connect(function()
		local began = holdBegan
		holdBegan = nil
		if began and os.clock() - began < prompt.HoldDuration - HOLD_CANCEL_MARGIN then
			Net.Client.OpenShelfBox:Fire(slotId, "Cancel")
		end
	end)
	prompt.Triggered:Connect(function()
		holdBegan = nil
		openPending[box] = os.clock()
		prompt.Enabled = false
		Net.Client.OpenShelfBox:Fire(slotId, "End") -- fin du maintien
	end)
	prompt.Parent = anchor
	watch.Prompts[box] = prompt
	refreshStore(watch)
end

local function watchFolder(watch: StoreWatch, folder: Instance)
	if watch.Folder == folder then
		return
	end
	for _, connection in watch.FolderConnections do
		connection:Disconnect()
	end
	table.clear(watch.FolderConnections)
	for box in table.clone(watch.Prompts) do
		removePrompt(watch, box)
	end
	watch.Folder = folder
	table.insert(
		watch.FolderConnections,
		folder.ChildAdded:Connect(function(box: Instance)
			addPrompt(watch, box)
		end)
	)
	table.insert(
		watch.FolderConnections,
		folder.ChildRemoved:Connect(function(box: Instance)
			removePrompt(watch, box)
		end)
	)
	for _, box in folder:GetChildren() do
		addPrompt(watch, box)
	end
end

local function watchStore(instance: Instance)
	if not instance:IsA("Model") or watches[instance] ~= nil then
		return
	end
	local model = instance :: Model
	local watch: StoreWatch = {
		Model = model,
		Bounds = nil,
		Folder = nil,
		Prompts = {},
		Connections = {},
		FolderConnections = {},
	}
	watches[instance] = watch
	table.insert(
		watch.Connections,
		instance.ChildAdded:Connect(function(child: Instance)
			if child.Name == BOXES_FOLDER then
				watchFolder(watch, child)
			end
		end)
	)
	for _, name in { OPEN_ATTRIBUTE, EXCLUSIVE_ATTRIBUTE, BREAKER_ATTRIBUTE } do
		table.insert(
			watch.Connections,
			instance:GetAttributeChangedSignal(name):Connect(function()
				refreshStore(watch)
			end)
		)
	end
	local folder = instance:FindFirstChild(BOXES_FOLDER)
	if folder then
		watchFolder(watch, folder)
	end
end

local function unwatchStore(instance: Instance)
	local watch = watches[instance]
	if watch == nil then
		return
	end
	watches[instance] = nil
	for _, connection in watch.Connections do
		connection:Disconnect()
	end
	for _, connection in watch.FolderConnections do
		connection:Disconnect()
	end
	for box in table.clone(watch.Prompts) do
		removePrompt(watch, box)
	end
end

-- Chrono ---------------------------------------------------------------------------------------

-- HeistNoTimer : un interrupteur de Config/Features en vigueur (Shared/LiveFeatures, lu à chaque appel) ; module
-- absent (ancien arbre, banc) : éteint.
local function liveOn(name: string): boolean
	local module = Shared:FindFirstChild("LiveFeatures")
	if module == nil or not module:IsA("ModuleScript") then
		return false
	end
	local ok, value = pcall(function(): any
		return (require(module) :: any).On(name)
	end)
	return ok and value == true
end

-- Même condition que StoreHeistService.Stealth.On (GuardAlert, StoreStealth, Config/Guards.Stealth), plus HeistNoTimer.
local function noTimer(): boolean
	if not (liveOn("HeistNoTimer") and liveOn("StoreStealth") and liveOn("GuardAlert")) then
		return false
	end
	local ok, stealth = pcall(function(): any
		return (require(Shared:FindFirstChild("Config"):FindFirstChild("Guards") :: any) :: any).Stealth
	end)
	return ok and stealth ~= nil
end

local function onHeistTimer(storeId: string, endsAt: number, police: boolean?)
	local isPolice = police == true
	-- HeistNoTimer : le chrono HEIST ne veut plus rien dire (braquage sous surveillance) ; gardé à part, masqué partout.
	local hidden = endsAt > 0 and not isPolice and noTimer()
	if hidden then
		hiddenTimers[storeId] = endsAt
		if IS_STUDIO then
			print(`[Heist] {storeId} : chrono HEIST de {math.ceil(endsAt - Workspace:GetServerTimeNow())} s, pas affiché (HeistNoTimer)`)
		end
		if timers[storeId] == nil then
			return -- rien d'affiché pour ce magasin : rien à masquer
		end
		endsAt = 0
	else
		hiddenTimers[storeId] = nil
	end
	if endsAt > 0 then
		timers[storeId] = endsAt
		if isPolice then
			policeTimers[storeId] = true
		else
			policeTimers[storeId] = nil
		end
	else
		timers[storeId] = nil
		policeTimers[storeId] = nil
	end
	if IS_STUDIO then
		-- Le compte à rebours lui-même est à l'écran (HudController, UI_HUD.HeistTimer).
		if endsAt > 0 then
			local kind = if isPolice then "chrono de police" else "chrono"
			print(`[Heist] {storeId} : {kind} de {math.ceil(endsAt - Workspace:GetServerTimeNow())} s`)
		else
			print(`[Heist] {storeId} : chrono masqué`)
		end
	end
	for _, listener in table.clone(timerListeners) do
		task.spawn(listener, storeId, endsAt, isPolice)
	end
end

-- API -----------------------------------------------------------------------------------------

function HeistController.OnTimer(listener: TimerListener): () -> ()
	table.insert(timerListeners, listener)
	return function()
		local index = table.find(timerListeners, listener)
		if index then
			table.remove(timerListeners, index)
		end
	end
end

function HeistController.GetTimers(): { [string]: number }
	return table.clone(timers)
end

function HeistController.IsPoliceTimer(storeId: string): boolean
	return policeTimers[storeId] == true
end

function HeistController.NoTimer(): boolean
	return noTimer()
end

-- HeistNoTimer : chrono HEIST caché pas fini (casse → entrée) ou entré dans le magasin (StealthStore), hors cinématique.
function HeistController.InHeist(): boolean
	if not noTimer() then
		return false
	end
	if localPlayer:GetAttribute(ShelfOpenState.ProtectedAttribute) == true then
		return false -- sa cinématique d'ouverture (le chrono était masqué pendant elle, avant)
	end
	local store = localPlayer:GetAttribute(STEALTH_ATTRIBUTE)
	if type(store) == "string" and store ~= "" then
		return true
	end
	local now = Workspace:GetServerTimeNow()
	for _, endsAt in hiddenTimers do
		if endsAt > now then
			return true
		end
	end
	return false
end

function HeistController.Start()
	Net = require(Shared:WaitForChild("Net"):WaitForChild("Net")) :: any
	local module = script.Parent:FindFirstChild("AnimationController")
	if module and module:IsA("ModuleScript") then
		local ok, result = pcall(require, module)
		if ok and type(result) == "table" and type((result :: any).PlayPlayer) == "function" then
			animation = result :: any
		end
	end

	Net.Client.HeistTimer:Connect(onHeistTimer)

	for _, tag in { STORE_TAG, EVENT_TAG } do -- vague 42 : et les rayons d'événement
		for _, instance in CollectionService:GetTagged(tag) do
			watchStore(instance)
		end
		-- Avec StreamingEnabled, un magasin arrive et repart avec la zone autour du joueur.
		CollectionService:GetInstanceAddedSignal(tag):Connect(watchStore)
		CollectionService:GetInstanceRemovedSignal(tag):Connect(unwatchStore)
	end
	localPlayer:GetAttributeChangedSignal(CARRYING_ATTRIBUTE):Connect(refreshAll)
	localPlayer:GetAttributeChangedSignal(ShelfOpenState.ProtectedAttribute):Connect(refreshAll) -- a421 : coupé et rendu tout de suite
	for _, item in CollectionService:GetTagged(ShelfOpenState.ItemTag) do
		addItemPrompt(item)
	end
	CollectionService:GetInstanceAddedSignal(ShelfOpenState.ItemTag):Connect(addItemPrompt)
	CollectionService:GetInstanceRemovedSignal(ShelfOpenState.ItemTag):Connect(removeItemPrompt)

	while true do
		task.wait(REFRESH_INTERVAL)
		xpcall(refreshAll, function(err: any)
			warn(`[HeistController] {err}`)
		end)
	end
end

return HeistController
