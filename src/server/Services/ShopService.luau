--!strict
-- ShopService (DEV-031, DEV-033) : achats en argent du jeu (Partie 1, sections 5.2, 5.9, 5.10, 7.1,
-- 7.2, 7.4, 7.5, 7.6, 9.4 et 9.5).
--
-- Rôle : seul service qui traite le remote BuyItem(catalogId). Le client n'envoie qu'un
-- identifiant ; le serveur décide tout : catalogue, prix, argent, possession, niveau, lieu.
-- L'identifiant est cherché dans les trois catalogues de Config, qui partagent le même espace
-- d'Id (un Id présent dans deux catalogues est refusé, avec un avertissement au démarrage) :
--   - outil (Config/Tools) : prix Tools[..].Price ; refusé s'il est déjà possédé ou si le joueur
--     est à plus de SHOP_REACH studs de tout comptoir taggé WeaponShop de la map (hors
--     _INBOX_CLEMENT ; 5.9 : on revient en zone safe pour dépenser son argent).
--     DataService.SpendCash, puis ToolService.Grant, puis
--     ToolService.Equip si l'outil acheté est plus puissant que l'outil équipé (choix V0 : on
--     achète presque toujours le palier suivant, plus fort, et l'équiper tout de suite évite un
--     clic ; un outil plus faible acheté après coup n'est pas équipé à la place du meilleur) ;
--   - amélioration (Config/Upgrades) : coût Formulas.UpgradeCost = C0 × g^n (n = niveau déjà
--     possédé, 7.5) ; refusé au niveau max ou hors de sa parcelle (volume Bounds, sinon l'emprise
--     de la parcelle), sauf à SIGN_REACH studs au plus d'un point de panneau de SA parcelle
--     (UpgradePoint, DisplayUpgradePoint : L-082, des panneaux plantés dehors, vu en Play le
--     2026-11-10). Niveau + 1 dans Upgrades du profil. Effet : le tapis relit
--     son niveau à chaque gain (TrainingService), les présentoirs à chaque pose (DisplayService,
--     qui republie DisplaySlotsUnlocked chaque seconde), et UnboxService.Refresh remet tout de suite
--     à jour leur attribut UnboxState (un colis peut s'y poser, L-086). L'ancienne amélioration
--     « Workbenches » (UnboxBenches) n'est plus au catalogue depuis L-086 : BuyItem("UnboxBenches")
--     est refusé comme un Id inconnu. a280 (vague GC2, lot C ; L-294) : avec l'étage (attribut FloorStands du Player,
--     posé par DisplayService), DisplaySlots s'arrête à 8 présentoirs en bas, puis achète l'étage et ses places (prix et
--     maximum : Shared/ShopFloor.StandCost) ;
--   - aura ou trail (Config/Cosmetics) : prix et argent gérés ici, au comptoir taggé AuraShop
--     (même portée), puis CosmeticService.Grant(player, id) (agent a20). Sans CosmeticService
--     (module absent ou sans Owns et Grant), ces achats sont refusés (« This item isn't available
--     yet. »), avec un seul avertissement en Studio, au démarrage. Si Grant échoue, l'argent est
--     rendu.
--   Lot H du 16/12 (Features.BannerRemoteBuy / …Dev et UnlockBannerAction / …Dev, relus à chaque achat ; L-932 rappel a,
--     décision de Cantin du 16/12) : BUY du bandeau Unlock achète tout de suite, partout où le bandeau s'affiche. Loin du
--     comptoir, un outil ou un trail est accepté seulement s'il est la prochaine arme ou le prochain trail non possédés
--     (Shared/UnlockBannerRules.NextUnowned, même règle et même ordre que le bandeau), et jamais sans personnage vivant, en
--     poursuite (GuardService.IsChased), en portage (CarryService.IsCarrying) ni pendant le tuto (attribut TutorialStep
--     > 0) ; prix, argent et possession comme au comptoir. Coupé : le comptoir est exigé, comme avant.
--     Cantin 17/12 (Features.BannerBestPick / …Dev, relu à chaque achat) : le bandeau propose la meilleure arme ou le
--     meilleur trail que l'argent paie ; loin du comptoir, toute arme ou tout trail ni possédé, ni retiré, ni gratuit est
--     accepté (mêmes blocages, même prix). Coupé : seulement le prochain, comme avant.
--   L-645 (Features.AurasRemoved / AurasRemovedDev, Config/AuraMerge, relu à chaque achat) : achat d'une aura refusé
--     (Notify, rien débité) ; un outil coûte AuraMerge.ToolPrice (l'arme du kit d'une zone : son prix + celui de l'aura
--     du kit) et se compare aux autres par AuraMerge.ToolPower (puissance compensée). Coupé : comme avant.
-- Remote EquipTool(toolId) (ajout de ce service, bouton EquipButton de UI_WeaponShop) : équipe un
-- outil possédé, par ToolService.Equip, où que soit le joueur (V0 : équiper un outil déjà payé ne
-- donne rien de plus ; pendant un portage, CarryService le garde hors des mains).
--
-- Refus : un envoi malhonnête (Id inconnu, outil pas possédé à équiper, profil pas chargé, pas de
-- parcelle) est ignoré sans message au joueur, avec un avertissement en Studio. Un refus honnête
-- (pas assez d'argent, déjà possédé, niveau max, pas au bon endroit) envoie un Notify « Warning »
-- en anglais (L-036). Un achat réussi envoie un Notify « Info ». Le débit et l'octroi se font
-- dans la même exécution, sans yield : pas d'achat en double ni d'argent perdu.
--
-- Attributs du Player (écrits seulement ici, posés au chargement du profil et après chaque
-- achat ou équipement ; lus par WeaponShopController et UpgradeController, pour l'affichage) :
--   OwnedTools          Id des outils possédés, dans l'ordre de Config/Tools, séparés par des
--                       virgules (« Fists,Wrench ») ; l'arme de nuit en dernier (L-1043) ;
--   EquippedTool        Id de l'outil équipé (ToolService.GetEquippedId) ;
--   TreadmillLevel, DisplaySlotsLevel (BenchLevel n'est plus posé : plus de banc, v2)
--                       niveau acheté de chaque amélioration de Config/Upgrades (Upgrades du profil).
--
-- API (côté serveur) :
--   ShopService.RefreshPlayer(player)
--       Republie les attributs ci-dessus. À appeler par un service qui donne ou équipe un outil,
--       ou qui change un niveau, sans passer par la boutique (tutoriel, renaissance en Partie 2) :
--       ToolService n'a pas de signal de changement.
--   ShopService.GrantTreadmillLevel(player) -> (niveau atteint?, raison?)
--       L-467 partie 1 : le tapis + 1 niveau payé en Robux (MonetizationService), même suite que l'achat en $, sans
--       débit ; refusé au niveau max ou sans profil. Sans yield.
--   ShopService.TreadmillLevel(player) -> (niveau?, peut monter)
--       L-467 partie 1 : niveau enregistré du tapis et si un niveau de plus existe (nil sans profil). Sans yield.
--   ShopService.OnPurchase(listener) -> déconnexion
--       listener(player, kind, id, price, level?) après chaque achat payé et donné : kind = "Tool",
--       "Upgrade", "Aura" ou "Trail", id = Id du catalogue, price = argent retiré, level = niveau
--       atteint (amélioration seulement). L'argent est déjà retiré : DataService.Get(player).Cash
--       est le solde après l'achat. Un achat refusé, ou rendu parce que l'octroi a échoué, ne
--       prévient pas. Pour la télémétrie (TelemetryService, 14.2).
--
-- Interface attendue de CosmeticService (a20), chargé sans planter s'il manque :
--   CosmeticService.Owns(player, cosmeticId) -> boolean
--   CosmeticService.Grant(player, cosmeticId) -> boolean
--       Ajoute aux cosmétiques possédés, sans équiper ; false si le profil n'est pas chargé ou
--       l'Id inconnu. Sans yield. Ne touche pas à l'argent : ShopService a déjà débité le prix.

local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage.Shared
local Cosmetics = require(Shared.Config.Cosmetics)
local Formulas = require(Shared.Config.Formulas)
local Tools = require(Shared.Config.Tools)
local Upgrades = require(Shared.Config.Upgrades)
local Find = require(Shared.Contract.Find)
local Format = require(Shared.Format)
local CashShort = require(Shared.CashShort) -- Cantin 24/12 (Features.CashShortOffer) : refus faute d'argent, la boutique Robux s'ouvre
local ShopFloor = require(Shared.ShopFloor) -- a280 : 2e étage
local Net = require(Shared.Net.Net)
local ProfileTypes = require(Shared.Types.Profile)

local DataService = require(script.Parent.DataService)
local PlotService = require(script.Parent.PlotService)
local ToolService = require(script.Parent.ToolService)
local UnboxService = require(script.Parent.UnboxService)

-- L-645 (Features.AurasRemoved) : Config/AuraMerge, chargé s'il est là (bancs à liste de modules fixe : auras d'avant).
local AuraMerge: any = (function(): any
	local ok, result = pcall(function(): any
		local module = Shared.Config:FindFirstChild("AuraMerge")
		return if module ~= nil then (require :: any)(module) else nil
	end)
	return if ok and type(result) == "table" then result else nil
end)()

-- Lot H (BannerRemoteBuy) : modules partagés chargés s'ils sont là (bancs à liste de modules fixe : comme avant).
local function optionalShared(name: string): any
	local ok, result = pcall(function(): any
		local module = Shared:FindFirstChild(name)
		return if module ~= nil then (require :: any)(module) else nil
	end)
	return if ok and type(result) == "table" then result else nil
end
local LiveFeatures: any = optionalShared("LiveFeatures")
local BannerRules: any = optionalShared("UnlockBannerRules")

local function aurasRemoved(): boolean
	return AuraMerge ~= nil and AuraMerge.On() == true
end

-- Prix et puissance d'un outil en jeu (L-645 : compensés quand les auras sont retirées ; sinon ceux de Config/Tools).
local function toolPrice(tool: Tools.Tool): number
	return if AuraMerge ~= nil then AuraMerge.ToolPrice(tool) else tool.Price
end
local function toolPower(tool: Tools.Tool): number
	return if AuraMerge ~= nil then AuraMerge.ToolPower(tool) else tool.Power
end

type Data = ProfileTypes.Data
type ToolDef = Tools.Tool
type UpgradeDef = Upgrades.Upgrade
type CosmeticDef = Cosmetics.Cosmetic

type CosmeticApi = {
	Owns: (player: Player, cosmeticId: string) -> boolean,
	Grant: (player: Player, cosmeticId: string) -> boolean,
}

type Entry = { kind: "Tool", tool: ToolDef } | { kind: "Upgrade", upgrade: UpgradeDef } | { kind: "Cosmetic", cosmetic: CosmeticDef }

export type PurchaseKind = "Tool" | "Upgrade" | "Aura" | "Trail"
export type PurchaseListener = (player: Player, kind: PurchaseKind, id: string, price: number, level: number?) -> ()

local IS_STUDIO = RunService:IsStudio()

-- Contrat (2.1 et 10.4) : comptoirs de la zone safe et volume de la parcelle.
local WEAPON_SHOP_TAG = "WeaponShop"
local AURA_SHOP_TAG = "AuraShop"
local INBOX_NAME = "_INBOX_CLEMENT" -- livraisons pas encore posées : pas un comptoir
local BOUNDS = "Bounds"
local COSMETIC_MODULE = "CosmeticService"

-- Attributs du Player (voir l'en-tête ; mêmes noms dans WeaponShopController et UpgradeController).
local OWNED_TOOLS_ATTRIBUTE = "OwnedTools"
local EQUIPPED_TOOL_ATTRIBUTE = "EquippedTool"
local LEVEL_ATTRIBUTE_FORMAT = "%sLevel"

-- V0 proposé, absent du doc : portée (studs) acceptée autour d'un comptoir, entre le
-- HumanoidRootPart et la pièce principale du comptoir. L'invite du client porte à 10 studs et
-- l'écran se ferme au-delà de 14 (WeaponShopController) : la marge couvre la gigue réseau.
local SHOP_REACH = 20
-- V0 proposé, absent du doc : portée (studs) autour d'un point de panneau d'amélioration de sa parcelle
-- (UpgradeController : le panneau se lit et se clique de loin, SurfaceGui jusqu'à 100 studs).
local SIGN_REACH = 30
local SIGN_POINTS: { [string]: boolean } = { UpgradePoint = true, DisplayUpgradePoint = true }

-- Messages lus par le joueur (Notify), en anglais (L-036). V0 proposés, absents du doc.
local MESSAGES = {
	NotEnoughCash = "Not enough cash: %s needed.",
	ToolOwned = "You already own the %s.",
	CosmeticOwned = "You already own %s.",
	MachineMax = "Your %s is already at max level.",
	StandsMax = "All your displays are unlocked.",
	FarFromWeaponShop = "Go to the Weapon Shop to buy tools.",
	FarFromAuraShop = "Go to the Aura Shop to buy auras and trails.",
	FarFromTrailShop = "Go to the Trail Shop to buy trails.", -- L-645 (auras retirées), V0 proposé
	AurasRemoved = "Auras are gone: weapons hit harder instead!", -- L-645, V0 proposé (le même dans CosmeticService)
	NotOnPlot = "Go back to your shop to buy upgrades.",
	Unavailable = "This item isn't available yet.",
	ToolBought = "%s bought!",
	ToolBoughtEquipped = "%s bought and equipped!",
	CosmeticBought = "%s bought!",
	MachineUpgraded = "%s upgraded to level %d!",
	StandUnlocked = "New display unlocked! (%d/%d)",
	FloorBuilt = "2nd floor built! New displays to unlock upstairs.", -- a280 (L-294), V0 proposé (Cantin, 23/11) ; « displays » : mot d'a412
}

local ShopService = {}

local catalog: { [string]: Entry } = {}
local cosmeticApi: CosmeticApi? = nil
local purchaseListeners: { PurchaseListener } = {}

------------------------------------------------------------------------------
-- Outils
------------------------------------------------------------------------------

local function log(message: string)
	if IS_STUDIO then
		print(`[ShopService] {message}`)
	end
end

-- Refus d'un envoi malhonnête : rien pour le joueur, une ligne en Studio.
local function reject(player: Player, remote: string, id: string, reason: string)
	if IS_STUDIO then
		warn(`[ShopService] {player.Name} → {remote}(« {id} ») refusé : {reason}`)
	end
end

local function notify(player: Player, message: string, kind: "Info" | "Warning")
	local ok, err = pcall(function()
		Net.Server.Notify:Fire(player, message, kind)
	end)
	if not ok then
		warn(`[ShopService] Notify vers {player.Name} : {err}`)
	end
end

-- Appelle `fn` sans laisser une erreur d'un autre service casser l'achat déjà payé.
local function guarded(label: string, fn: (Player) -> (), player: Player)
	local ok, err = pcall(function()
		fn(player)
	end)
	if not ok then
		warn(`[ShopService] {label} ({player.Name}) : {err}`)
	end
end

-- Niveau d'amélioration lu dans le profil : entier ≥ 0 (une valeur abîmée compte pour 0).
local function levelOf(data: Data, upgradeId: string): number
	local value = (data.Upgrades :: any)[upgradeId]
	if type(value) ~= "number" or value ~= value or value < 0 or value == math.huge then
		return 0
	end
	return math.floor(value)
end

-- HumanoidRootPart d'un personnage vivant, ou nil.
local function rootOf(player: Player): BasePart?
	local character = player.Character
	if character == nil then
		return nil
	end
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	local root = character:FindFirstChild("HumanoidRootPart")
	if humanoid == nil or humanoid.Health <= 0 or root == nil or not root:IsA("BasePart") then
		return nil
	end
	return root :: BasePart
end

-- Point de référence d'un comptoir taggé : sa pièce principale, sinon lui-même (pièce ou
-- Attachment), sinon sa première pièce. Même règle que WeaponShopController (où se pose l'invite).
local function anchorPosition(inst: Instance): Vector3?
	if inst:IsA("Model") then
		local primary = (inst :: Model).PrimaryPart
		if primary and primary:IsDescendantOf(inst) then
			return primary.Position
		end
	elseif inst:IsA("BasePart") then
		return (inst :: BasePart).Position
	elseif inst:IsA("Attachment") then
		return (inst :: Attachment).WorldPosition
	end
	local part = inst:FindFirstChildWhichIsA("BasePart", true)
	return if part then (part :: BasePart).Position else nil
end

-- Comptoir posé dans la map : dans le Workspace, hors _INBOX_CLEMENT (comme WindowService).
local function inMap(inst: Instance): boolean
	if not inst:IsDescendantOf(Workspace) then
		return false
	end
	local inbox = Workspace:FindFirstChild(INBOX_NAME)
	return inbox == nil or not inst:IsDescendantOf(inbox)
end

-- Le joueur est-il à portée d'un comptoir de la map portant `tag` ?
local function isNearShop(player: Player, tag: string): boolean
	local root = rootOf(player)
	if root == nil then
		return false
	end
	for _, inst in CollectionService:GetTagged(tag) do
		if inMap(inst) then
			local position = anchorPosition(inst)
			if position and (position - root.Position).Magnitude <= SHOP_REACH then
				return true
			end
		end
	end
	return false
end

local function isInsidePart(part: BasePart, position: Vector3): boolean
	local p = part.CFrame:PointToObjectSpace(position)
	local half = part.Size / 2
	return math.abs(p.X) <= half.X and math.abs(p.Y) <= half.Y and math.abs(p.Z) <= half.Z
end

-- Le joueur est-il dans sa parcelle ? Volume Bounds (10.4), sinon emprise de la parcelle (même
-- règle que DisplayService pour PlaceItem).
local function isOnOwnPlot(player: Player, plot: Model): boolean
	local root = rootOf(player)
	if root == nil then
		return false
	end
	local bounds = Find.path(plot, BOUNDS)
	if bounds and bounds:IsA("BasePart") then
		return isInsidePart(bounds :: BasePart, root.Position)
	end
	local boxCFrame, boxSize = plot:GetBoundingBox()
	local p = boxCFrame:PointToObjectSpace(root.Position)
	return math.abs(p.X) <= boxSize.X / 2 and math.abs(p.Z) <= boxSize.Z / 2
end

-- Le joueur est-il près d'un point de panneau d'amélioration de sa parcelle (voir l'en-tête) ?
local function isNearOwnSign(player: Player, plot: Model): boolean
	local root = rootOf(player)
	if root == nil then
		return false
	end
	for _, inst in plot:GetDescendants() do
		if inst:IsA("Attachment") and SIGN_POINTS[inst.Name] then
			if (inst.WorldPosition - root.Position).Magnitude <= SIGN_REACH then
				return true
			end
		end
	end
	return false
end

------------------------------------------------------------------------------
-- Attributs publiés
------------------------------------------------------------------------------

local function publish(player: Player)
	local data = DataService.Get(player)
	if data == nil then
		return
	end
	local owned: { string } = {}
	for _, tool in Tools.List do
		if table.find(data.Tools.Owned, tool.Id) then
			table.insert(owned, tool.Id)
		end
	end
	if ToolService.Owns(player, Tools.NightWeapon.Id) then
		table.insert(owned, Tools.NightWeapon.Id)
	end
	player:SetAttribute(OWNED_TOOLS_ATTRIBUTE, table.concat(owned, ","))
	player:SetAttribute(EQUIPPED_TOOL_ATTRIBUTE, ToolService.GetEquippedId(player))
	for _, upgrade in Upgrades.List do
		player:SetAttribute(string.format(LEVEL_ATTRIBUTE_FORMAT, upgrade.Id), levelOf(data, upgrade.Id))
	end
end

------------------------------------------------------------------------------
-- Achats
------------------------------------------------------------------------------

local function notEnoughCash(player: Player, price: number, itemName: string, icon: string)
	notify(player, string.format(MESSAGES.NotEnoughCash, Format.money(price)), "Warning")
	CashShort.Refuse(player, price, itemName, nil, icon)
end

-- Achat payé et donné : prévient les écouteurs d'OnPurchase (voir l'en-tête).
local function emitPurchase(player: Player, kind: PurchaseKind, id: string, price: number, level: number?)
	for _, listener in table.clone(purchaseListeners) do
		task.spawn(listener, player, kind, id, price, level)
	end
end

-- Lot H (BannerRemoteBuy) : BUY du bandeau Unlock, loin du comptoir. Vrai seulement les deux interrupteurs allumés (achat à
-- distance et bandeau), le joueur vivant, ni poursuivi, ni porteur, ni dans le tuto, et pour le premier article (ordre
-- Order) ni possédé, ni retiré, ni gratuit de `list` : celui que le bandeau montre. Un service absent ou en erreur : refusé.
-- Sans yield.
local TUTORIAL_STEP_ATTRIBUTE = "TutorialStep" -- TutorialService
local function serviceSays(name: string, method: string, player: Player): boolean?
	local ok, result = pcall(function(): any
		local module = script.Parent:FindFirstChild(name)
		return if module ~= nil then (require :: any)(module)[method](player) else nil
	end)
	return if ok and type(result) == "boolean" then result else nil
end

local function bannerOn(player: Player): boolean
	if LiveFeatures == nil or BannerRules == nil or LiveFeatures.On("BannerRemoteBuy") ~= true or LiveFeatures.On("UnlockBannerAction") ~= true then
		return false
	end
	if rootOf(player) == nil then
		return false -- sans personnage vivant
	end
	local step = player:GetAttribute(TUTORIAL_STEP_ATTRIBUTE)
	if type(step) == "number" and step > 0 then
		return false
	end
	-- Poursuite et portage : la réponse doit être un « non » explicite (service absent ou en erreur : refusé).
	return serviceSays("GuardService", "IsChased", player) == false and serviceSays("CarryService", "IsCarrying", player) == false
end

local function isBannerItem(id: string, list: { any }, owns: (string) -> boolean): boolean
	local owned: { [string]: boolean } = {}
	for _, entry in list do
		if owns(entry.Id) then
			owned[entry.Id] = true
		end
	end
	-- Cantin 17/12 (BannerBestPick, relu à chaque achat) : le bandeau montre la meilleure entrée que l'argent paie ; toute
	-- entrée ni possédée, ni retirée, ni gratuite est acceptée (l'argent du serveur décide, comme au comptoir).
	if LiveFeatures.On("BannerBestPick") == true then
		for _, entry in list do
			if entry.Id == id then
				return not owned[id] and entry.Retired ~= true and entry.Price > 0
			end
		end
		return false
	end
	local nextEntry = BannerRules.NextUnowned(list, owned)
	return nextEntry ~= nil and nextEntry.Id == id
end

local function isBannerTool(player: Player, tool: ToolDef): boolean
	if not bannerOn(player) then
		return false
	end
	local list = {}
	for _, def in Tools.List do
		table.insert(list, { Id = def.Id, Order = def.Order, Price = toolPrice(def) })
	end
	return isBannerItem(tool.Id, list, function(id: string): boolean
		return ToolService.Owns(player, id)
	end)
end

local function isBannerTrail(player: Player, cosmetic: CosmeticDef, api: CosmeticApi): boolean
	if cosmetic.Kind ~= "Trail" or not bannerOn(player) then
		return false
	end
	local list = {}
	for _, def in Cosmetics.Trails do
		table.insert(list, { Id = def.Id, Order = def.Order, Price = def.Price, Retired = def.Retired })
	end
	return isBannerItem(cosmetic.Id, list, function(id: string): boolean
		local ok, owns = pcall(api.Owns, player, id)
		return ok and owns == true
	end)
end

local function buyTool(player: Player, tool: ToolDef)
	if ToolService.Owns(player, tool.Id) then
		notify(player, string.format(MESSAGES.ToolOwned, tool.DisplayName), "Warning")
		return
	end
	if not isNearShop(player, WEAPON_SHOP_TAG) and not isBannerTool(player, tool) then
		notify(player, MESSAGES.FarFromWeaponShop, "Warning")
		return
	end
	local price = toolPrice(tool) -- L-645 : lu une fois, le même pour le débit, un remboursement et la télémétrie
	if not DataService.SpendCash(player, price) then
		notEnoughCash(player, price, tool.DisplayName, "TOOL_" .. tool.Id)
		return
	end
	if not ToolService.Grant(player, tool.Id) then
		DataService.AddCash(player, price) -- ne devrait pas arriver : profil chargé, Id connu
		warn(`[ShopService] {player.Name} : ToolService.Grant({tool.Id}) a échoué, {Format.money(price)} rendus`)
		return
	end
	local equippedId = ToolService.GetEquippedId(player)
	-- L-1043 : l'arme de nuit vaut déjà l'arme achetée si c'est la meilleure : elle reste en main.
	local equipped = if equippedId
		then Tools.PowerSource(equippedId, function(id: string): boolean
			return ToolService.Owns(player, id)
		end)
		else nil
	local stronger = equipped == nil or toolPower(tool) > toolPower(equipped)
	if stronger then
		guarded("ToolService.Equip", function(p: Player)
			ToolService.Equip(p, tool.Id)
		end, player)
	end
	publish(player)
	notify(player, string.format(if stronger then MESSAGES.ToolBoughtEquipped else MESSAGES.ToolBought, tool.DisplayName), "Info")
	log(`{player.Name} : {tool.Id} acheté {Format.money(price)}{if stronger then ", équipé" else ""}`)
	emitPurchase(player, "Tool", tool.Id, price, nil)
end

-- a280 : places du 2e étage ouvertes au joueur, publiées par DisplayService (attribut FloorStands, écrit par le serveur).
local function floorStandsOf(player: Player): number
	local value = player:GetAttribute("FloorStands")
	return if type(value) == "number" and value == value then value else 0
end

-- Le niveau + 1 d'une amélioration et ses suites (présentoirs, attributs, message), après le paiement : achat en $
-- (buyUpgrade) ou en Robux (L-467, ShopService.GrantTreadmillLevel). Sans yield. Renvoie le niveau atteint.
local function raiseLevel(player: Player, data: Data, upgrade: UpgradeDef, level: number, stands: number): number
	local newLevel = level + 1
	;(data.Upgrades :: any)[upgrade.Id] = newLevel
	if upgrade.Id == "DisplaySlots" then
		-- L-089 : le présentoir acheté peut tout de suite recevoir un objet de l'inventaire (attribut UnboxState).
		guarded("UnboxService.Refresh", UnboxService.Refresh, player)
	end
	publish(player)

	-- Présentoirs débloqués = départ + niveau, au plus le maximum (7.5 : 4 à 20 ; a280 : plus les places de l'étage).
	local message: string
	if upgrade.Id == "DisplaySlots" then
		local unlocked, max = ShopFloor.Total(newLevel, stands)
		message = if ShopFloor.IsFloorStep(level, stands) then MESSAGES.FloorBuilt else string.format(MESSAGES.StandUnlocked, unlocked, max)
	else
		-- Tapis (v2) : niveau affiché = niveau enregistré + 1 (le joueur commence au niveau 1).
		message = string.format(MESSAGES.MachineUpgraded, upgrade.DisplayName, Formulas.TreadmillShownLevel(newLevel))
	end
	notify(player, message, "Info")
	return newLevel
end

local function buyUpgrade(player: Player, data: Data, upgrade: UpgradeDef)
	local level = levelOf(data, upgrade.Id)
	local stands = if upgrade.Id == "DisplaySlots" then floorStandsOf(player) else 0
	local cost = if upgrade.Id == "DisplaySlots" then ShopFloor.StandCost(level, stands) else Formulas.UpgradeCost(upgrade.Id, level)
	if cost == nil then
		local message = if upgrade.Id == "DisplaySlots"
			then MESSAGES.StandsMax
			else string.format(MESSAGES.MachineMax, upgrade.DisplayName)
		notify(player, message, "Warning")
		return
	end
	local plot = PlotService.GetPlot(player)
	if plot == nil then
		reject(player, "BuyItem", upgrade.Id, "pas de parcelle")
		return
	end
	if not isOnOwnPlot(player, plot) and not isNearOwnSign(player, plot) then
		notify(player, MESSAGES.NotOnPlot, "Warning")
		return
	end
	if not DataService.SpendCash(player, cost) then
		notEnoughCash(player, cost, upgrade.DisplayName, upgrade.Id)
		return
	end
	local newLevel = raiseLevel(player, data, upgrade, level, stands)
	log(`{player.Name} : {upgrade.Id} niveau {level} → {newLevel} pour {Format.money(cost)}`)
	emitPurchase(player, "Upgrade", upgrade.Id, cost, newLevel)
end

local function buyCosmetic(player: Player, cosmetic: CosmeticDef)
	local removed = aurasRemoved()
	if removed and cosmetic.Kind == "Aura" then
		notify(player, MESSAGES.AurasRemoved, "Warning") -- L-645 : plus d'aura en vente, rien n'est débité
		log(`{player.Name} : achat de l'aura {cosmetic.Id} refusé (auras retirées)`)
		return
	end
	local api = cosmeticApi
	if api == nil then
		notify(player, MESSAGES.Unavailable, "Warning") -- déjà signalé en Studio au démarrage
		return
	end
	local okOwns, owns = pcall(api.Owns, player, cosmetic.Id)
	if not okOwns then
		warn(`[ShopService] CosmeticService.Owns({cosmetic.Id}) : {owns}`)
		return
	end
	if owns == true then
		notify(player, string.format(MESSAGES.CosmeticOwned, cosmetic.DisplayName), "Warning")
		return
	end
	if not isNearShop(player, AURA_SHOP_TAG) and not isBannerTrail(player, cosmetic, api) then
		notify(player, if removed then MESSAGES.FarFromTrailShop else MESSAGES.FarFromAuraShop, "Warning")
		return
	end
	if not DataService.SpendCash(player, cosmetic.Price) then
		notEnoughCash(player, cosmetic.Price, cosmetic.DisplayName, (string.gsub(cosmetic.Texture, "^FX_", "")))
		return
	end
	local okGrant, granted = pcall(api.Grant, player, cosmetic.Id)
	if not okGrant or granted ~= true then
		DataService.AddCash(player, cosmetic.Price)
		warn(`[ShopService] {player.Name} : CosmeticService.Grant({cosmetic.Id}) a échoué ({granted}), {Format.money(cosmetic.Price)} rendus`)
		return
	end
	notify(player, string.format(MESSAGES.CosmeticBought, cosmetic.DisplayName), "Info")
	log(`{player.Name} : {cosmetic.Kind} {cosmetic.Id} acheté {Format.money(cosmetic.Price)}`)
	emitPurchase(player, cosmetic.Kind, cosmetic.Id, cosmetic.Price, nil)
end

local function onBuyItem(player: Player, catalogId: string)
	local entry = catalog[catalogId]
	if entry == nil then
		reject(player, "BuyItem", catalogId, "identifiant inconnu")
		return
	end
	local data = DataService.Get(player)
	if data == nil then
		reject(player, "BuyItem", catalogId, "profil pas chargé")
		return
	end
	if entry.kind == "Tool" then
		buyTool(player, entry.tool)
	elseif entry.kind == "Upgrade" then
		buyUpgrade(player, data, entry.upgrade)
	else
		buyCosmetic(player, entry.cosmetic)
	end
end

local function onEquipTool(player: Player, toolId: string)
	if Tools.ById[toolId] == nil then
		reject(player, "EquipTool", toolId, "outil inconnu")
		return
	end
	if DataService.Get(player) == nil then
		reject(player, "EquipTool", toolId, "profil pas chargé")
		return
	end
	if not ToolService.Owns(player, toolId) then
		reject(player, "EquipTool", toolId, "outil pas possédé")
		return
	end
	ToolService.Equip(player, toolId)
	publish(player)
	log(`{player.Name} : {toolId} équipé`)
end

------------------------------------------------------------------------------
-- Démarrage
------------------------------------------------------------------------------

-- Catalogue unique des trois listes de Config. Un Id présent deux fois serait ambigu : refusé.
local function buildCatalog()
	local seen: { [string]: string } = {}
	local ambiguous: { [string]: boolean } = {}
	local function add(id: string, label: string, entry: Entry)
		if seen[id] then
			ambiguous[id] = true
			warn(`[ShopService] Id « {id} » présent dans {seen[id]} et {label} : achats de cet Id refusés`)
			return
		end
		seen[id] = label
		catalog[id] = entry
	end
	for _, tool in Tools.List do
		add(tool.Id, "Config/Tools", { kind = "Tool", tool = tool })
	end
	for _, upgrade in Upgrades.List do
		add(upgrade.Id, "Config/Upgrades", { kind = "Upgrade", upgrade = upgrade })
	end
	for _, list in { Cosmetics.Auras, Cosmetics.Trails } do
		for _, cosmetic in list do
			add(cosmetic.Id, "Config/Cosmetics", { kind = "Cosmetic", cosmetic = cosmetic })
		end
	end
	for id in ambiguous do
		catalog[id] = nil
	end
end

-- CosmeticService (a20) est chargé s'il est là ; sans lui, la boutique d'armes et les
-- améliorations marchent, seuls les achats d'auras et de trails sont refusés.
local function loadCosmeticService(): CosmeticApi?
	local folder = script.Parent
	local module = if folder then folder:FindFirstChild(COSMETIC_MODULE) else nil
	if module == nil or not module:IsA("ModuleScript") then
		if IS_STUDIO then
			warn(`[ShopService] {COSMETIC_MODULE} absent : achats d'auras et de trails refusés`)
		end
		return nil
	end
	local ok, result = pcall(require, module)
	if not ok or type(result) ~= "table" or type(result.Owns) ~= "function" or type(result.Grant) ~= "function" then
		warn(`[ShopService] {COSMETIC_MODULE} inutilisable (Owns et Grant attendus) : achats d'auras et de trails refusés`)
		return nil
	end
	return result :: any
end

function ShopService.RefreshPlayer(player: Player)
	publish(player)
end

-- L-467 partie 1 : niveau enregistré du tapis du profil (nil sans profil) et s'il peut encore monter (même règle que
-- BuyItem : Formulas.UpgradeCost nil au niveau max). Sans yield.
function ShopService.TreadmillLevel(player: Player): (number?, boolean)
	local data = DataService.Get(player)
	if data == nil then
		return nil, false
	end
	local level = levelOf(data, "Treadmill")
	return level, Formulas.UpgradeCost("Treadmill", level) ~= nil
end

-- L-467 partie 1 (Features.TreadmillLevelRobux) : le tapis monte d'un niveau, payé en Robux (reçu de MonetizationService),
-- par la même suite que l'achat en $ (raiseLevel), sans débit ni règle de lieu (le reçu peut arriver loin du panneau).
-- Refusé (nil et la raison, rien changé) : profil pas chargé, ou niveau max (même règle que BuyItem : Formulas.UpgradeCost
-- nil). Pas d'OnPurchase : aucun argent du jeu dépensé (la vente Robux a sa télémétrie). Sans yield.
function ShopService.GrantTreadmillLevel(player: Player): (number?, string?)
	local data = DataService.Get(player)
	local level, raisable = ShopService.TreadmillLevel(player)
	if data == nil or level == nil then
		return nil, "profil pas chargé"
	elseif not raisable then
		return nil, `niveau max ({level})`
	end
	local upgrade = Upgrades.ById.Treadmill
	local newLevel = raiseLevel(player, data, upgrade, level, 0)
	log(`{player.Name} : {upgrade.Id} niveau {level} → {newLevel} payé en Robux (L-467)`)
	return newLevel, nil
end

function ShopService.OnPurchase(listener: PurchaseListener): () -> ()
	table.insert(purchaseListeners, listener)
	return function()
		local index = table.find(purchaseListeners, listener)
		if index then
			table.remove(purchaseListeners, index)
		end
	end
end

function ShopService.Init()
	buildCatalog()
	cosmeticApi = loadCosmeticService()
	Net.Server.BuyItem:Connect(onBuyItem)
	Net.Server.EquipTool:Connect(onEquipTool)
	DataService.OnProfileLoaded(publish)
end

return ShopService
