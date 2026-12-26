--!strict
-- AdminService (vague 29, liaison L-108 point 4) : le panel admin côté serveur. Écran UI_Admin et bouton
-- UI_HUD.AdminButton de Clément (docs/claude/notes/ui-admin.md), branchés par AdminController. Commandes et
-- admins : Config/Admin ; listes de choix : Shared/AdminLists. Le client n'envoie que des Id et des nombres : ce
-- service décide tout et revalide tout.
--
-- Qui est admin (Config/Admin) : tout le monde en Studio ; un UserId de Admin.UserIds ; un membre du groupe du
-- studio de rang Admin.MinGroupRank ou plus (GroupId = 0 : le groupe propriétaire du jeu). Rang lu à l'arrivée
-- (GetRankInGroupAsync), puis relu (a275, audit a272 F2) toutes les Admin.RankRefreshSeconds s et juste avant une commande
-- s'il date de plus de Admin.RankMaxAge s, par GroupService:GetGroupsAsync (l'ancien GetRankInGroup gardait sa
-- première réponse côté serveur) : un membre rétrogradé perd ses droits sans se reconnecter. Relecture ratée : le rang d'avant reste.
-- Attribut du Player posé ici : IsAdmin = true pour un admin (le client montre AdminButton ; il n'en décide rien),
-- absent sinon.
--
-- Remote AdminCommand(commandId, target?, value?, text?, text2?) (Net a contrôlé forme et débit). Dans l'ordre :
--   1. appelant pas admin : ignoré, une ligne dans la sortie, aucune réponse ;
--   2. commande inconnue de Config/Admin.ById : refusée ; Cantin (10/12, Features.AdminProdSafety) : sur un serveur
--      PROD (vrai ou simulé), une commande hors de Config/Admin.ProdSafety.Allowed est refusée, et chaque commande va
--      dans le journal durable (voir « Sûreté en PROD » plus bas) ;
--   3. StudioOnly hors de Studio : refusée (« Studio only for now. »), sauf une commande DevOnline sur un serveur
--      en ligne des jeux DEV et TEST (a506, Config/GameEnv.IsDevLike ; jamais en PROD) ;
--   4. cible : `target` s'il est un joueur présent sur le serveur, sinon refusée ; absente = l'appelant ;
--   5. chaque argument revalidé (entier, bornes, Id connu de Config) ; un argument faux = refus, rien ne change ;
--   6. l'action, par les services existants (aucune logique recopiée) ;
--   7. réponse au seul admin : AdminResult(commandId, ok, message) ; journal dans la sortie (toujours) et
--      télémétrie (événement AdminCommand, champ « Command - <Id> ») pour une commande acceptée.
--
-- Commandes (value = nombre, text et text2 = Id) :
--   GiveCash, GiveSpeed                value = montant (1 à Admin.MaxAmount) : DataService.AddCash,
--                                      StatsService.AddSpeed (GiveStrength et SetBench retirés : plus de banc, v2)
--   SetTreadmill                       value = niveau (0 à MaxLevel de Config/Upgrades) : Upgrades du profil,
--                                      puis ShopService.RefreshPlayer (attributs), MachineVariantService.Refresh
--   SetShopLevel                       value = k (1 à 5) : présentoirs achetés = le minimum pour k rayons montrés
--                                      (ShopStageService suit RayonService)
--   SetRayons                          value = k (1 à 5) : k rayons pleins (4 × k présentoirs débloqués)
--   GiveItem                           text = ItemId, text2 = mutation (« Huge », « Gold », « Huge Gold » ;
--                                      "" = aucune), value = zone d'un objet sans zone (Secret ; 1 par défaut).
--                                      Refusé si l'inventaire est plein (DisplayService.HasInventoryRoom)
--   GiveBox                            text = rareté : un objet de cette rareté exactement, tiré dans Config/Items
--                                      (mutation tirée comme en rayon), mis tout de suite dans l'inventaire, libre ;
--                                      value = zone facultative (sinon la première zone qui a un objet de cette
--                                      rareté). Vague 50 (a158) : plus de colis rangé (Boxes), le nom de la commande
--                                      reste (bouton BoxKindButton de UI_Admin). Refusé si l'inventaire est plein
--   GiveAura, GiveTrail                text = Id de Config/Cosmetics : CosmeticService.Grant puis Equip
--   GivePotion (Studio, DEV, TEST)     text = Id de Config/Potions : crochet PotionTest « <UserId> give <Id> »
--   GiveGamepass (Studio, DEV, TEST)   text = clé de Config/Monetization.Passes : crochet MonetizationTest (drapeau
--                                      de la session ; jamais un produit, un achat ni un reçu). Refusé si la
--                                      boutique Robux est coupée (Features.RobuxShop)
--   SetSkill (Studio, DEV, TEST)       text = Id de Config/SkillTree, value = niveau : crochet SkillTest
--                                      (hors Studio, a506 : les mêmes dons par l'API du service, voir plus bas)
--   StartEvent                         text = Truck (value = zone, au hasard sinon : crochet TruckSpawnNow), Van
--                                      (fourgon blindé tout de suite : crochet ArmoredVanNow, 05/12), Night
--                                      ou Day (value = durée en s, facultative : NightCycleService.SkipTo) ;
--                                      vague 39 : Fortune, FortuneOpen, FortuneSeal (FortuneTowerService.Force :
--                                      lancer, ouvrir, refermer la vitrine) ; Truck refusé pendant une vitrine.
--                                      Vague 51 (a167) : un Id de Config/LiveEvents (EventService.Launch, ce
--                                      serveur, tout de suite) ou Admin.StopLiveEvent (EventService.Stop),
--                                      permis en ligne, journal dans EventService ; les autres Studio seulement
--   Teleport                           value = 0 (sa boutique, PlotService.TeleportHome) ou une zone de 1 à 6 :
--                                      au milieu des magasins PNJ de la zone (tag NPCStore, attribut Zone), posé
--                                      au sol ; AntiCheatService.Allow juste avant
--   ResetProfile                       text = Admin.ResetConfirm : la cible est renvoyée du serveur (Kick) et son
--                                      profil est remplacé par DataService.NewData() juste avant sa sauvegarde
--                                      (OnProfileReleasing, abonné en dernier), en gardant Purchases et
--                                      Monetization (achats Robux : idempotence, 9.6)
--                                      N9 (Cantin 21/12, Features.ProdProfileReset / …Dev ; coupé : les lignes d'avant) :
--                                      admins de Admin.UserIds seulement, permise en PROD, text2 = nom de la cible ;
--                                      le profil est d'abord copié (DataService.BackupAsync ; copie ratée ou joueur
--                                      parti : refus, rien n'est effacé), puis effacé au départ en gardant tout ce qui
--                                      vient d'un achat Robux (keepPurchases) ; text = Admin.RestoreConfirm : la
--                                      dernière copie est rendue au joueur, son profil du moment copié avant, les
--                                      achats restant ceux d'aujourd'hui ; toujours au journal
--   ForceNextUnbox (a527)              text = ItemId (tout le catalogue) ou Admin.ForceClear, value = kg
--                                      (ItemWeight.IsValidKg), text2 = mutation d'effet (facultative ; une taille est
--                                      refusée : elle suit le poids). Pour l'admin lui-même : son prochain colis ouvert
--                                      (StoreHeistService.SetAdminContentOverride, avant le tuto), une seule fois ;
--                                      effacé à son départ. Refusée si Features.AdminForceUnbox / …Dev est coupé
--   AdminAbuse (11/12, Clément et Cantin) text = Id d'un boost de Config/AdminAbuse, AdminAbuse.StopId (tous) ou StopOneId
--                                      (le seul boost de text2), value = N, text2 = durée tapée (12/12 : plusieurs à la fois),
--                                      AdminAbuseService.Command, sur TOUS les serveurs (MessagingService
--                                      et MemoryStore) ; admins de Admin.UserIds seulement ; Features.AdminAbuse / …Dev.
--                                      Permise en PROD (le service décide) ; toujours dans le journal (AdminLog_v1 en PROD
--                                      réelle, sortie ailleurs), même sans AdminProdSafety
--   Announce (11/12, Cantin)           text = message, value = secondes (facultatif) ; arrive par le remote AdminAnnounce
--                                      (texte long) : AdminAnnounceService.Command, filtré puis montré à TOUS les joueurs de
--                                      TOUS les serveurs ; admins de Admin.UserIds seulement ; Features.AdminAnnounce / …Dev.
--                                      Permise en PROD, toujours au journal, comme AdminAbuse
--   MegaLuck, MegaLock, MegaForce,     L-797 (Clément 12/12, vidéos ; Features.AdminTargetBoosts / …Dev ; Config/AdminTarget) :
--   GiveTitle                          pour la cible, AdminTargetService.Command (méga tirage de sa prochaine ouverture,
--                                      verrou de sa boutique, vitrine PNJ cassée d'un coup, titre de la session) ; admins de
--                                      Admin.UserIds seulement ; permises en PROD, toujours au journal, comme AdminAbuse
--   AdminAbuseHere (L-856)             panneau v5 (Features.AdminPanelV5 / …Dev ; refusée coupé) : AdminAbuse sur CE serveur
--                                      seulement (AdminAbuseService.Command, here = true) ; permise en PROD, au journal
--   GiveCash, GiveSpeed en PROD         Cantin 14/12, panneau v5 allumé : permises sur un serveur PROD (AdminProdSafety) à un
--                                      admin de Admin.UserIds seulement (Admin.PanelV5.ProdGive), montant revalidé (1 à
--                                      MaxAmount), toujours au journal ; les autres refus de la PROD ne changent pas
--   StartEventAll (L-901 point 3)      Features.AdminEventsAllServers / …Dev (refusée coupé) : StartEvent sur TOUS les serveurs
--                                      (Config/Admin.EventsAll : admins de UserIds, Cooldown, MessagingService, chaque message
--                                      revalidé par le serveur qui le reçoit, ReceiveEventAll) ; seulement un événement live,
--                                      StopLive ou un Id de Admin.OnlineEvents ; permise en PROD ainsi, toujours au journal
--   ResetStat (L-856)                  panneau v5 : text = poste de Admin.PanelV5.ResetStats (Cash, Speed, Base, Titles,
--                                      Boosts, Profile), text2 = Admin.ResetConfirm ; seul ce poste de la cible change.
--                                      Refusée coupé et en PROD ; toujours au journal. Announce : text2 = PanelV5.ScopeHere
--                                      (remote AdminAnnounce, here = true) = THIS SERVER ; refusée panneau coupé
-- Lot D du 16/12 (Features.AdminFixes1612 / …Dev ; coupé : rien de ceci) : GiveCash sans borne de faute de frappe hors PROD
-- (jusqu'à Admin.MaxAmount) ; GiveWeapon (text = Id de Config/Tools : ToolService.Grant puis Equip) ; StartEvent StopTruck,
-- StopVan, StopFortune (Admin.StopEvents : la fonction Stop du service, sur ce serveur ; une vitrine ouverte garde son butin) ;
-- hors PROD seulement, camion et fourgon de l'admin l'un pendant l'autre (la PROD garde EV2 ; AdminEventGuards garde la règle du
-- jour) ; GiveWeapon réservée aux admins de Admin.UserIds (relecture du lot D).
-- L-857 (panneau v6, Features.AdminLogTab / …Dev, panneau v5 allumé) : chaque commande (acceptée, refusée, tentée par un
-- non-admin) et chaque /feature gardées aussi en mémoire (Admin.PanelV6.RecentMax lignes de CE serveur, jamais écrites) pour
-- l'onglet LOG (AdminPanelService) ; Note(admin, id, args, ok, message) : une action du panneau v6 au journal comme AdminAbuse.
--
-- Crochets Studio : écouter des attributs du Workspace ne vaut qu'en Studio (en-têtes de ces services) ; les
-- commandes qui en dépendent sont StudioOnly. Les ouvrir en ligne : une ligne par service, à décider.
-- a506 (Cantin, 27/11 : vidéos de Clément sur TEST) : GivePotion, GiveGamepass et SetSkill sont DevOnline. En ligne sur
-- DEV ou TEST, aucun crochet n'est posé ni écouté : AdminService appelle PotionService.AdminGive,
-- MonetizationService.AdminGrantPass (possession du gamepass pour la session, comme le crochet : ni MarketplaceService,
-- ni reçu, ni PurchaseId) et SkillTreeService.AdminSetLevel. En Studio, le crochet comme avant.

local CollectionService = game:GetService("CollectionService")
local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage.Shared
local Admin = require(Shared.Config.Admin)
local Balance = require(Shared.Config.Balance)
local Cosmetics = require(Shared.Config.Cosmetics)
local Features = require(Shared.Config.Features)
local Items = require(Shared.Config.Items)
local LiveEvents = require(Shared.Config.LiveEvents)
local Monetization = require(Shared.Config.Monetization)
local Mutations = require(Shared.Config.Mutations)
local ItemWeight = require(Shared.ItemWeight) -- vague 66 (a219) : poids des objets donnés
local Potions = require(Shared.Config.Potions)
local Rarities = require(Shared.Config.Rarities)
local SkillTree = require(Shared.Config.SkillTree)

local Upgrades = require(Shared.Config.Upgrades)
local Zones = require(Shared.Config.Zones)
local Format = require(Shared.Format)
local Find = require(Shared.Contract.Find) -- a436 : Find.inMap, « dans la map jouée »
local Net = require(Shared.Net.Net)
local ProfileTypes = require(Shared.Types.Profile)

local AntiCheatService = require(script.Parent.AntiCheatService)
local CosmeticService = require(script.Parent.CosmeticService)
local DataService = require(script.Parent.DataService)
local DisplayService = require(script.Parent.DisplayService)
local EventService = require(script.Parent.EventService)
local FortuneTowerService = require(script.Parent.FortuneTowerService)
local IndexService = require(script.Parent.IndexService)
local InventoryService = require(script.Parent.InventoryService)
local MachineVariantService = require(script.Parent.MachineVariantService)
local MonetizationService = require(script.Parent.MonetizationService)
local NightCycleService = require(script.Parent.NightCycleService)
local PlotService = require(script.Parent.PlotService)
local RayonService = require(script.Parent.RayonService)
local ShopService = require(script.Parent.ShopService)
local StatsService = require(script.Parent.StatsService)
local TelemetryService = require(script.Parent.TelemetryService)
local UnboxService = require(script.Parent.UnboxService)

type Data = ProfileTypes.Data


-- Ce qu'une commande reçoit, déjà résolu.
type Call = {
	admin: Player,
	target: Player,
	value: number?,
	text: string?,
	text2: string?,
}

-- Une commande renvoie ok et le message montré à l'admin (anglais, texte du jeu).
type Handler = (call: Call) -> (boolean, string)

-- V0 proposés, absents du doc.
local ADMIN_ATTRIBUTE = "IsAdmin"
local STORE_TAG = "NPCStore"
local SLOTS_PER_RAYON = 4 -- L-082 : 5 rayons de 4 présentoirs (comme RayonService)
local TELEPORT_RAY_HEIGHT = 60 -- studs au-dessus du milieu des magasins d'où part le rayon vers le sol
local TELEPORT_LIFT = 4 -- studs au-dessus du sol trouvé

-- Crochets de test (en-têtes de PotionService, MonetizationService, SkillTreeService et TruckEventService).
local POTION_HOOK = "PotionTest"
local PASS_HOOK = "MonetizationTest"
local SKILL_HOOK = "SkillTest"
local TRUCK_HOOK = "TruckSpawnNow"
local VAN_HOOK = "ArmoredVanNow" -- Cantin (05/12) : crochet Studio d'ArmoredVanService (true = un fourgon tout de suite)
-- Vague 39 : événements de la Fortune Tower → action de FortuneTowerService.Force ; vitrine en jeu (tag).
local FORTUNE_ACTIONS: { [string]: string } = { Fortune = "Spawn", FortuneOpen = "Open", FortuneSeal = "Seal" }
local FORTUNE_VAULT_TAG = "FortuneVault"

local IS_STUDIO = RunService:IsStudio()

-- a506 : serveur des jeux DEV ou TEST (Config/GameEnv.IsDevLike, par game.GameId ; jamais la PROD, ni Studio hors
-- ligne). Sans le module (bancs à liste de modules fixe) : faux, comme la PROD.
local DEV_LIKE: boolean = (function(): boolean
	local found, module = pcall(function(): any
		return Shared.Config:FindFirstChild("GameEnv")
	end)
	if not found or module == nil then
		return false
	end
	local ok, result = pcall(require, module :: any)
	return ok and type(result) == "table" and (result :: any).IsDevLike == true
end)()

local AdminService = {}
AdminService.Priority = 1000 -- en dernier : son OnProfileReleasing passe après celui des autres services

local function log(message: string)
	print(`[AdminService] {message}`)
end

------------------------------------------------------------------------------
-- Sûreté en PROD (Cantin, 10/12 ; Features.AdminProdSafety / AdminProdSafetyDev, Config/Admin.ProdSafety)
------------------------------------------------------------------------------
-- Environnement de ce serveur, dit par le serveur seul (attribut Admin.ProdSafety.EnvAttribute sur chaque admin) :
-- "Studio" (RunService:IsStudio()), "DEV" ou "TEST" (Config/GameEnv : jeu DEV ; jeu TEST ou LAB), "PROD" sinon (sans
-- Config/GameEnv, bancs à liste de modules fixe : "PROD" hors Studio, comme DEV_LIKE). Simulation : l'attribut
-- SimulateAttribute = SimulateValue de ServerScriptService, lu à chaque appel, fait de n'importe quel serveur un
-- « PROD (simulated) » : règles de la PROD, journal en mémoire et dans la sortie, jamais écrit dans une DataStore.
-- Interrupteur allumé et serveur PROD (vrai ou simulé) :
--   - une commande absente de ProdSafety.Allowed est refusée (ProdSafety.Messages.Refused), rien ne change ;
--     StartEvent seulement pour un Id de Config/LiveEvents ou Admin.StopLiveEvent, ou (11/12, AdminWorldEventsOnline) un Id de Admin.OnlineEvents ;
--   - chaque commande (acceptée, refusée, tentée par un non-admin) va dans le journal : file en mémoire bornée
--     (LogMaxQueue), vidée toutes les LogFlushSeconds s et à la fermeture du serveur ; en PROD réelle, une UpdateAsync
--     par jour dans la DataStore LogStore (clé = jour UTC), bornée à LogMaxPerKey lignes ; tout échec = une ligne dans
--     la sortie, les lignes reviennent dans la file (bornée), le jeu continue. Audit du 15/12 (Features.RtbfKeysFix / …Dev) :
--     la ligne d'un admin va dans sa clé LogUserKey .. UserId (UserIds posés), sans la cible ; un non-admin, anonyme, au jour.
-- Interrupteur coupé : rien de tout cela (aucun attribut, aucun refus de plus, aucune file, aucune écriture).
local SAFETY = Admin.ProdSafety
local PROD_ALLOWED: { [string]: boolean } = {}
for _, id in SAFETY.Allowed do
	PROD_ALLOWED[id] = true
end

-- Config/GameEnv (DEV, TEST) et Config/ProductIds (IsDev, pour la variante …Dev), cherchés au premier appel ; absents
-- (bancs à liste de modules fixe) : nil.
local envModules: { gameEnv: any, productIds: any }? = nil
local function configModules(): { gameEnv: any, productIds: any }
	local found = envModules
	if found ~= nil then
		return found
	end
	local function load(name: string): any
		local ok, result = pcall(function(): any
			local module = Shared.Config:FindFirstChild(name)
			return if module ~= nil then (require :: any)(module) else nil
		end)
		return if ok and type(result) == "table" then result else nil
	end
	local made = { gameEnv = load("GameEnv"), productIds = load("ProductIds") }
	envModules = made
	return made
end

-- Un interrupteur de l'audit du 13/12 (Features.<nom> / <nom>Dev), lu à chaque appel.
local function switchOn(name: string): boolean
	local features = Features :: any
	if features[name] == true then
		return true
	end
	if features[name .. "Dev"] ~= true then
		return false
	end
	local productIds = configModules().productIds
	return productIds ~= nil and productIds.IsDev == true
end

-- L-856 (Clément, accord de Cantin 14/12) : panneau admin v5 (Features.AdminPanelV5 / AdminPanelV5Dev), lu à chaque appel.
local function panelV5On(): boolean
	return switchOn("AdminPanelV5")
end

-- L'interrupteur, lu à chaque appel.
local function safetyOn(): boolean
	local features = Features :: any
	if features.AdminProdSafety == true then
		return true
	end
	if features.AdminProdSafetyDev ~= true then
		return false
	end
	local productIds = configModules().productIds
	return productIds ~= nil and productIds.IsDev == true
end

-- Cantin (11/12, Features.AdminWorldEventsOnline / AdminWorldEventsOnlineDev) : événements du monde (Admin.OnlineEvents)
-- permis hors de Studio et en PROD ; lu à chaque appel.
local ONLINE_EVENTS: { [string]: boolean } = {}
for _, id in (Admin :: any).OnlineEvents or {} do
	ONLINE_EVENTS[id] = true
end
local function worldEventsOnline(): boolean
	local features = Features :: any
	if features.AdminWorldEventsOnline == true then
		return true
	end
	if features.AdminWorldEventsOnlineDev ~= true then
		return false
	end
	local productIds = configModules().productIds
	return productIds ~= nil and productIds.IsDev == true
end
local function onlineEvent(text: string?): boolean
	return text ~= nil and ONLINE_EVENTS[text] == true and worldEventsOnline()
end

-- L-1055 (26/12) : Night et Day permis hors de Studio, sur ce serveur seulement, là où SkipTo les accepte (jeu DEV avec NightQuests).
local NIGHT_EVENTS = { "Night", "Day" }
local function nightEventsOnline(): boolean
	local canSkip: any = (NightCycleService :: any).CanSkip -- absent d'un faux service de banc : non
	return canSkip ~= nil and canSkip() == true
end

-- Lot D du 16/12 (Features.AdminFixes1612 / AdminFixes1612Dev), lu à chaque appel.
local function fixesOn(): boolean
	return switchOn("AdminFixes1612")
end

-- Lot D (L-935 point 13) : l'événement que `text` arrête (Admin.StopEvents : StopTruck → Truck…), nil sinon ou coupé.
local function stopTarget(text: string?): string?
	if text == nil or not fixesOn() then
		return nil
	end
	for base, id in Admin.StopEvents do
		if id == text then
			return base
		end
	end
	return nil
end

-- 13/12 (audit EV2, Features.AdminEventGuards / AdminEventGuardsDev) : le camion et le fourgon lancés par l'admin en ligne
-- suivent les règles des départs automatiques (jamais ensemble, jamais de nuit ni pendant l'alerte) ; lu à chaque appel.
local function eventGuardsOn(): boolean
	local features = Features :: any
	if features.AdminEventGuards == true then
		return true
	end
	if features.AdminEventGuardsDev ~= true then
		return false
	end
	local productIds = configModules().productIds
	return productIds ~= nil and productIds.IsDev == true
end
local function vanActive(): boolean
	local module = script.Parent:FindFirstChild("ArmoredVanService")
	if module == nil or not module:IsA("ModuleScript") then
		return false
	end
	local ok, api = pcall(require, module)
	if not ok or type(api) ~= "table" or type((api :: any).IsActive) ~= "function" then
		return false
	end
	local okActive, active = pcall((api :: any).IsActive)
	return okActive and active == true
end
local function truckActive(): boolean
	for _, truck in CollectionService:GetTagged("EventTruck") do
		if truck:IsDescendantOf(Workspace) then
			return true
		end
	end
	return false
end

-- Simulation de la PROD demandée sur ce serveur ? (attribut de ServerScriptService, lu à chaque appel)
local function simulatedProd(): boolean
	local ok, value = pcall(function(): any
		return game:GetService("ServerScriptService"):GetAttribute(SAFETY.SimulateAttribute)
	end)
	return ok and value == SAFETY.SimulateValue
end

-- Environnement réel de ce serveur (sans la simulation).
local function realEnv(): string
	if IS_STUDIO then
		return "Studio"
	end
	local gameEnv = configModules().gameEnv
	if gameEnv ~= nil and gameEnv.IsDev == true then
		return "DEV"
	elseif gameEnv ~= nil and gameEnv.IsTest == true then
		return "TEST"
	end
	return "PROD"
end

-- Message de refus d'un véhicule lancé par l'admin (event = "Truck" ou "Van"), nil si permis.
local function vehicleRefusal(event: string): string?
	if not eventGuardsOn() then
		return nil
	end
	if NightCycleService.GetPhase() ~= "Day" and Workspace:GetAttribute("NightStreetOpen") ~= true then -- Cantin 23/12 : rue ouverte
		return "Night or night alert: no vehicle now (wait for the day)."
	end
	if fixesOn() and realEnv() ~= "PROD" and not simulatedProd() then
		-- Lot D (L-935 point 13) : hors PROD, l'admin lance le camion et le fourgon l'un pendant l'autre (chacun a son STOP) ;
		-- la PROD garde la règle EV2 (décision de Cantin du 13/12, allumée en PROD).
		return nil
	end
	if event == "Truck" and vanActive() then
		return "The armored van is on the road: no truck now."
	elseif event == "Van" and truckActive() then
		return "A truck is in play: no armored van now."
	end
	return nil
end

-- Ce que montre le bandeau, et si les règles de la PROD s'appliquent (interrupteur allumé et serveur PROD).
local function envState(): (string, boolean, boolean)
	local simulated = simulatedProd()
	local env = if simulated then "PROD (simulated)" else realEnv()
	local prod = simulated or env == "PROD"
	return env, prod, simulated
end

-- La commande est-elle permise sur un serveur PROD ?
local function prodAllows(commandId: string, text: string?, admin: Player?): boolean
	if table.find(Admin.PanelV5.ProdGive, commandId) ~= nil and panelV5On() then
		-- Cantin 14/12 : don d'argent et de vitesse permis en PROD, admins de UserIds seulement (montant revalidé par le handler)
		return admin ~= nil and table.find(Admin.UserIds, admin.UserId) ~= nil
	end
	if commandId == "ResetProfile" and switchOn("ProdProfileReset") then
		return admin ~= nil and table.find(Admin.UserIds, admin.UserId) ~= nil -- N9 (Cantin 21/12) : safeReset revérifie tout
	end
	if commandId == "AdminAbuse" then
		return true -- 11/12 : jeu public, AdminAbuseService décide (interrupteur, admins de la liste)
	end
	if commandId == "AdminAbuseHere" then
		return true -- L-856 : la même chose sur ce seul serveur (interrupteur AdminPanelV5, AdminAbuseService décide)
	end
	if commandId == "Announce" then
		return true -- 11/12 : annonces des admins, AdminAnnounceService décide (interrupteur, admins de la liste)
	end
	if commandId == "StartEventAll" then
		-- L-901 point 3 : admins de UserIds seulement, événements permis en ligne seulement (le handler revérifie tout)
		return admin ~= nil
			and table.find(Admin.UserIds, admin.UserId) ~= nil
			and text ~= nil
			and (text == Admin.StopLiveEvent or LiveEvents.ById[text] ~= nil or onlineEvent(text))
	end
	if Admin.ById[commandId] ~= nil and Admin.ById[commandId].Section == "TargetBoost" and not switchOn("AdminAllowedExact") then
		return true -- L-797 (vidéos) : AdminTargetService décide (interrupteur, admins de la liste) ; X3 allumé : la liste blanche seule
	end
	if PROD_ALLOWED[commandId] ~= true then
		return false
	end
	if commandId == "StartEvent" then
		local stopped = stopTarget(text) -- Lot D : l'arrêt d'un événement permis en ligne l'est aussi
		return text ~= nil and (text == Admin.StopLiveEvent or LiveEvents.ById[text] ~= nil or onlineEvent(text) or (stopped ~= nil and onlineEvent(stopped)))
	end
	return true
end

-- Journal durable ---------------------------------------------------------------------------------------------------
type LogEntry = {
	t: number,
	by: string,
	uid: number,
	cmd: string,
	target: string?,
	tuid: number?,
	args: string,
	ok: boolean,
	msg: string,
	job: string,
	env: string,
	na: boolean?, -- AdminDenyLogThrottle : tentative d'un non-admin (retirée avant les lignes des admins quand tout est plein)
}
local logQueue: { LogEntry } = {}
local logLost = 0 -- lignes perdues (file pleine) pas encore écrites
local logFlushing = false
local logStarted = false
local logStore: any = nil

local function clip(text: string): string
	return if #text > SAFETY.LogTextMax then string.sub(text, 1, SAFETY.LogTextMax) else text
end

local function jobId(): string
	local ok, id = pcall(function(): any
		return game.JobId
	end)
	return if ok and type(id) == "string" then id else ""
end

-- Retire une ligne d'une liste pleine : la plus ancienne ; avec denyFirst, d'abord la plus ancienne tentative de non-admin.
local function dropOne(list: { any }, denyFirst: boolean)
	local index = 1
	if denyFirst then
		for i, entry in list do
			if type(entry) == "table" and entry.na == true then
				index = i
				break
			end
		end
	end
	table.remove(list, index)
end

local function pushLog(entries: { LogEntry }, atFront: boolean)
	if atFront then
		for index = #entries, 1, -1 do
			table.insert(logQueue, 1, entries[index])
		end
	else
		for _, entry in entries do
			table.insert(logQueue, entry)
		end
	end
	local denyFirst = switchOn("AdminDenyLogThrottle")
	while #logQueue > SAFETY.LogMaxQueue do
		dropOne(logQueue, denyFirst) -- les plus anciennes (tentatives de non-admins d'abord si denyFirst)
		logLost += 1
	end
end

-- DataStore du journal, demandée une fois (nil si indisponible : rien n'est écrit, la file attend).
local function store(): any
	if logStore ~= nil then
		return logStore
	end
	local ok, result = pcall(function(): any
		return game:GetService("DataStoreService"):GetDataStore(SAFETY.LogStore)
	end)
	if ok and result ~= nil then
		logStore = result
		return result
	end
	log(`journal : DataStore {SAFETY.LogStore} indisponible ({result}), lignes gardées en mémoire`)
	return nil
end

-- Texte où chaque `name` exact est remplacé par « a player ».
local function withoutName(text: string, name: string): string
	local parts: { string } = {}
	local from = 1
	while true do
		local first, last = string.find(text, name, from, true)
		if first == nil or last == nil then
			break
		end
		table.insert(parts, string.sub(text, from, first - 1))
		table.insert(parts, "a player")
		from = last + 1
	end
	table.insert(parts, string.sub(text, from))
	return table.concat(parts)
end

-- Audit du 15/12 (RtbfKeysFix, droit à l'effacement) : (clé, ligne écrite) d'une ligne du journal. Ligne d'un admin : sa clé
-- LogUserKey .. UserId (nil = la clé du jour pour l'appelant), sans la cible quand ce n'est pas lui (target, tuid retirés, son nom
-- remplacé dans msg et args). Tentative de non-admin : clé du jour, anonyme (commande, réussite, message fixe, heure, serveur) ;
-- sa commande est un texte libre du client : « ? » si ce n'est pas l'Id d'une commande connue.
local function rtbfLine(entry: LogEntry): (string?, any)
	if entry.na == true then
		local cmd = if Admin.ById[entry.cmd] ~= nil then entry.cmd else "?"
		return nil, { t = entry.t, cmd = cmd, ok = entry.ok, msg = entry.msg, job = entry.job, env = entry.env, na = true }
	end
	local line = table.clone(entry)
	if entry.cmd == "AwardTitle" then
		-- Filet : l'ancienne forme « Id → UserId du gagnant » (un autre joueur) de AdminTitlesService, UserId retiré.
		line.args = (string.gsub(line.args, "%s*→%s*%d+", ""))
		line.msg = (string.gsub(line.msg, "^%d+:", "a player:"))
	end
	if entry.tuid ~= nil and entry.tuid ~= entry.uid then
		local name = entry.target
		line.target = nil
		line.tuid = nil
		if type(name) == "string" and #name >= 3 then
			line.msg = withoutName(line.msg, name)
			line.args = withoutName(line.args, name)
		end
	end
	return SAFETY.LogUserKey .. tostring(entry.uid), line
end

-- Vide la file : en PROD réelle, une UpdateAsync par jour ; sinon (simulation) une ligne dans la sortie. Jamais d'erreur.
function AdminService.FlushLog()
	if logFlushing or #logQueue == 0 then
		return
	end
	logFlushing = true
	local batch = logQueue
	local lost = logLost
	logQueue = {}
	logLost = 0
	local _, _, simulated = envState()
	if simulated or realEnv() ~= "PROD" then
		log(`journal (simulation, aucune écriture) : {#batch} ligne(s) vidée(s){if lost > 0 then `, {lost} perdue(s)` else ""}`)
		logFlushing = false
		return
	end
	local dataStore = store()
	if dataStore == nil then
		pushLog(batch, true)
		logLost += lost
		logFlushing = false
		return
	end
	-- Audit du 15/12 (RtbfKeysFix) : la ligne d'un admin va dans sa clé (rtbfLine), avec son seul UserId posé sur la clé.
	local rtbf = switchOn("RtbfKeysFix")
	local days: { [string]: { LogEntry } } = {}
	local lines: { [string]: { any } } = {}
	local owners: { [string]: number } = {}
	local order: { string } = {}
	for _, entry in batch do
		local day = os.date("!%Y-%m-%d", entry.t) :: string
		local line: any = entry
		if rtbf then
			local userKey, clean = rtbfLine(entry)
			line = clean
			if userKey ~= nil then
				day = userKey
				owners[day] = entry.uid
			end
		end
		if days[day] == nil then
			days[day] = {}
			lines[day] = {}
			table.insert(order, day)
		end
		table.insert(days[day], entry)
		table.insert(lines[day], line)
	end
	-- Lignes perdues (file pleine) : comptées dans la première clé, comme avant ; allumé, dans la clé du jour de la première ligne
	-- (jamais dans la clé d'un admin), créée sans ligne au besoin.
	local lostKey = order[1]
	if rtbf then
		lostKey = os.date("!%Y-%m-%d", batch[1].t) :: string
		if lost > 0 and days[lostKey] == nil then
			days[lostKey] = {}
			lines[lostKey] = {}
			table.insert(order, lostKey)
		end
	end
	local failed: { LogEntry } = {}
	local denyFirst = switchOn("AdminDenyLogThrottle")
	for _, day in order do
		local entries = days[day]
		local written = lines[day]
		local owner = owners[day]
		local lostHere = if day == lostKey then lost else 0
		local ok, err = pcall(function()
			dataStore:UpdateAsync(day, function(old: any): ...any
				local value = if type(old) == "table" then old else {}
				local list = if type(value.Entries) == "table" then value.Entries else {}
				for _, line in written do
					table.insert(list, line)
				end
				local trimmed = 0
				while #list > SAFETY.LogMaxPerKey do
					dropOne(list, denyFirst)
					trimmed += 1
				end
				value.Entries = list
				value.Lost = (if type(value.Lost) == "number" then value.Lost else 0) + lostHere
				value.Trimmed = (if type(value.Trimmed) == "number" then value.Trimmed else 0) + trimmed
				if owner ~= nil then
					return value, { owner }
				end
				return value
			end)
		end)
		if not ok then
			log(`journal : écriture de {day} ratée ({err}), {#entries} ligne(s) gardée(s) pour plus tard`)
			for _, entry in entries do
				table.insert(failed, entry)
			end
			if day == lostKey then
				logLost += lost
			end
		end
	end
	if #failed > 0 then
		pushLog(failed, true)
	end
	logFlushing = false
end

-- Vidage régulier et à la fermeture, lancés à la première ligne (interrupteur coupé : jamais).
local function startLog()
	if logStarted then
		return
	end
	logStarted = true
	local function loop()
		task.delay(SAFETY.LogFlushSeconds, loop)
		AdminService.FlushLog()
	end
	task.delay(SAFETY.LogFlushSeconds, loop)
	pcall(function()
		game:BindToClose(function()
			local waited = 0
			while logFlushing and waited < 10 do
				waited += task.wait(0.2)
			end
			AdminService.FlushLog()
		end)
	end)
end

local function makeEntry(admin: Player, commandId: string, targetPlayer: Player?, args: string, ok: boolean, message: string, env: string, denied: boolean?): LogEntry
	return {
		t = os.time(),
		by = admin.Name,
		uid = admin.UserId,
		cmd = clip(tostring(commandId)),
		target = if targetPlayer then targetPlayer.Name else nil,
		tuid = if targetPlayer then targetPlayer.UserId else nil,
		args = clip(args),
		ok = ok,
		msg = clip(message),
		job = jobId(),
		env = env,
		na = if denied == true then true else nil,
	}
end

-- L-857 (onglet LOG du panneau v6, Features.AdminLogTab / …Dev, panneau v5 allumé) : les dernières lignes de CE serveur, en
-- mémoire seulement (jamais écrites), pour AdminPanelService. Coupé : rien n'est gardé.
local recent: { LogEntry } = {}
local function logTabOn(): boolean
	return panelV5On() and switchOn("AdminLogTab")
end
local function remember(entry: LogEntry)
	if not logTabOn() then
		return
	end
	if entry.na == true then
		-- Relecture profonde du 14/12 : d'un non-admin, seulement la commande, qui et quand (ni arguments ni message : texte
		-- libre d'un joueur). Une copie : la ligne du journal durable ne change pas.
		entry = table.clone(entry)
		entry.args = ""
		entry.msg = ""
		entry.target = nil
		entry.tuid = nil
	end
	table.insert(recent, entry)
	while #recent > Admin.PanelV6.RecentMax do
		dropOne(recent, true) -- d'abord la plus ancienne tentative de non-admin (un non-admin ne chasse pas les lignes des admins)
	end
end

-- Une ligne du journal (seulement interrupteur allumé et serveur PROD, vrai ou simulé).
local function journal(admin: Player, commandId: string, targetPlayer: Player?, args: string, ok: boolean, message: string, env: string, denied: boolean?)
	startLog()
	local entry = makeEntry(admin, commandId, targetPlayer, args, ok, message, env, denied)
	pushLog({ entry }, false)
	remember(entry)
end

-- Audit 13/12 (X1, AdminDenyLogThrottle) : une tentative de non-admin laisse-t-elle une ligne (et un warn) ? Au plus une par
-- joueur et par SAFETY.DenyLogSeconds s ; les autres sont comptées et annoncées dans la ligne suivante.
local denyLast: { [number]: number } = {}
local denySkipped: { [number]: number } = {}
local function denyLine(userId: number): (boolean, string)
	local now = os.clock()
	local last = denyLast[userId]
	if last ~= nil and now - last < SAFETY.DenyLogSeconds then
		denySkipped[userId] = (denySkipped[userId] or 0) + 1
		return false, ""
	end
	local skipped = denySkipped[userId] or 0
	denyLast[userId] = now
	denySkipped[userId] = nil
	return true, if skipped > 0 then ` (+{skipped} more)` else ""
end

-- Audit 13/12 (K4, Features.AdminFeatureLog) : /feature (LiveFeaturesService) change un interrupteur à chaud ; une ligne « Feature »
-- (qui, interrupteur=valeur, « reset » pour le retour au défaut) va dans le journal durable, même sans AdminProdSafety. Ne bloque
-- jamais la commande : appelée sous pcall par l'appelant, aucune erreur ne remonte.
function AdminService.LogFeatureChange(admin: Player, flag: string, value: boolean?)
	local args = `{flag}={if value == nil then "reset" else tostring(value)}`
	if not switchOn("AdminFeatureLog") then
		if logTabOn() then -- L-857 : la ligne reste visible dans l'onglet LOG de ce serveur
			remember(makeEntry(admin, "Feature", nil, args, true, "Feature changed.", (envState())))
		end
		return
	end
	local env = envState()
	journal(admin, "Feature", nil, args, true, "Feature changed.", env)
end

-- Bancs : la file du journal (copie), sans la vider.
function AdminService.PeekLog(): ({ LogEntry }, number)
	return table.clone(logQueue), logLost
end

-- L-857 (panneau v6) : lignes récentes de ce serveur (copie, de la plus ancienne à la plus récente) ; environnement réel du
-- serveur (« Studio », « DEV », « TEST », « PROD ») ; une action du panneau v6 (interrupteur en direct…) toujours au journal,
-- comme AdminAbuse (AdminLog_v1 en PROD réelle), et dans l'onglet LOG.
function AdminService.Recent(): { LogEntry }
	return table.clone(recent)
end

function AdminService.RealEnv(): string
	return realEnv()
end

function AdminService.Note(admin: Player, commandId: string, args: string, ok: boolean, message: string)
	journal(admin, commandId, nil, args, ok, message, (envState()))
end

-- a527 : prochain colis choisi par chaque admin (ForceNextUnbox), rendu une fois à StoreHeistService puis effacé.
type ForcedUnbox = { ItemId: string, Weight: number, Mutation: Mutations.Mutation? }
local forcedUnbox: { [Player]: ForcedUnbox } = {}
local function setForcedUnbox(player: Player, choice: ForcedUnbox?)
	forcedUnbox[player] = choice :: any
	player:SetAttribute(Admin.NextBoxAttribute, if choice then true else nil) -- L-1055 : un second appui dans la v16 annule
end

local groupRanks: { [Player]: number } = {}
local rankReadAt: { [Player]: number } = {} -- os.clock() de la dernière lecture réussie du rang
local pendingReset: { [Player]: boolean } = {}
-- N9 (Features.ProdProfileReset) : profil qui remplacera celui du joueur à son départ, et clé de la copie déjà écrite ; joueurs
-- dont la copie ou le renvoi est en cours (une seule commande à la fois).
type SafeReset = {
	admin: Player,
	action: string, -- Admin.ResetConfirm ou Admin.RestoreConfirm
	fresh: any, -- profil qui remplacera l'actuel
	backup: string, -- clé de la copie
	copied: any, -- profil copié (lecture seule)
}
local pendingSafe: { [Player]: SafeReset } = {}
local resetBusy: { [Player]: boolean } = {}
local random = Random.new()

------------------------------------------------------------------------------
-- Qui est admin
------------------------------------------------------------------------------

local function groupId(): number
	if Admin.GroupId ~= 0 then
		return Admin.GroupId
	end
	if game.CreatorType == Enum.CreatorType.Group then
		return game.CreatorId
	end
	return 0
end

function AdminService.IsAdmin(player: Player): boolean
	if IS_STUDIO and Admin.StudioEveryone then
		return true
	end
	if table.find(Admin.UserIds, player.UserId) ~= nil then
		return true
	end
	local rank = groupRanks[player]
	return rank ~= nil and rank >= Admin.MinGroupRank
end

-- Cantin (10/12, AdminProdSafety) : environnement et règles de la PROD sur chaque admin (bandeau et boutons de
-- UI_Admin) ; retirés pour un non-admin ou interrupteur coupé.
local function publishEnv(player: Player)
	local env, prod = nil, nil
	if safetyOn() and AdminService.IsAdmin(player) then
		local name, isProd = envState()
		env, prod = name, if isProd then true else nil
	end
	if player:GetAttribute(SAFETY.EnvAttribute) ~= env then
		player:SetAttribute(SAFETY.EnvAttribute, env)
	end
	if player:GetAttribute(SAFETY.RulesAttribute) ~= prod then
		player:SetAttribute(SAFETY.RulesAttribute, prod)
	end
	-- 11/12 (AdminWorldEventsOnline) : événements du monde permis hors de Studio, pour l affichage du client.
	local events: { string } = {}
	if AdminService.IsAdmin(player) then
		if worldEventsOnline() then
			events = table.clone((Admin :: any).OnlineEvents or {})
		end
		local _, prodRules = envState()
		if not IS_STUDIO and not prodRules and nightEventsOnline() then
			for _, id in NIGHT_EVENTS do
				if table.find(events, id) == nil then
					table.insert(events, id)
				end
			end
		end
	end
	local online: string? = if #events > 0 then table.concat(events, ",") else nil
	local onlineAttr = (Admin :: any).OnlineEventsAttribute or "AdminOnlineEvents"
	if player:GetAttribute(onlineAttr) ~= online then
		player:SetAttribute(onlineAttr, online)
	end
end

local function publishAdmin(player: Player)
	player:SetAttribute(ADMIN_ATTRIBUTE, if AdminService.IsAdmin(player) then true else nil)
	publishEnv(player)
end

local function onPlayerAdded(player: Player)
	publishAdmin(player)
	local group = groupId()
	if group == 0 or (IS_STUDIO and Admin.StudioEveryone) then
		return
	end
	task.spawn(function()
		local ok, rank = pcall(player.GetRankInGroupAsync, player, group)
		if player.Parent ~= Players then
			return
		end
		if ok and type(rank) == "number" then
			groupRanks[player] = rank
			rankReadAt[player] = os.clock()
		else
			warn(`[AdminService] rang de {player.Name} dans le groupe {group} illisible : {rank}`)
		end
		publishAdmin(player)
	end)
end

-- a275 (audit a272 F2) : relit le rang par GroupService:GetGroupsAsync (yield, appel web ; le service est pris dans le
-- pcall). Relecture ratée : le rang d'avant reste (un souci du web ne retire pas les droits du propriétaire).
local function rereadRank(player: Player, group: number)
	local ok, groups: any = pcall(function(): any
		return game:GetService("GroupService"):GetGroupsAsync(player.UserId)
	end)
	if player.Parent ~= Players then
		return
	end
	if not ok or type(groups) ~= "table" then
		warn(`[AdminService] rang de {player.Name} dans le groupe {group} pas relu : {groups}`)
		return
	end
	local rank = 0 -- absent de la liste : plus membre du groupe
	for _, info in groups do
		if type(info) == "table" and info.Id == group and type(info.Rank) == "number" then
			rank = info.Rank
			break
		end
	end
	local was = AdminService.IsAdmin(player)
	groupRanks[player] = rank
	rankReadAt[player] = os.clock()
	publishAdmin(player)
	if was ~= AdminService.IsAdmin(player) then
		log(`{player.Name} ({player.UserId}) : rang {rank} relu, {if was then "n'est plus admin" else "devient admin"}`)
	end
end

-- Relecture de tous les joueurs toutes les Admin.RankRefreshSeconds s (se reprogramme elle-même).
local function refreshRanks()
	task.delay(Admin.RankRefreshSeconds, refreshRanks)
	local group = groupId()
	if group == 0 or (IS_STUDIO and Admin.StudioEveryone) then
		return
	end
	for _, player in Players:GetPlayers() do
		task.spawn(rereadRank, player, group)
	end
end

------------------------------------------------------------------------------
-- Outils
------------------------------------------------------------------------------

local function isInt(value: number?, min: number, max: number): boolean
	return value ~= nil and value == math.floor(value) and value >= min and value <= max
end

local function nonEmpty(text: string?): string?
	return if text ~= nil and text ~= "" then text else nil
end

local function setHook(name: string, value: any)
	Workspace:SetAttribute(name, value)
end

local function refreshBase(player: Player)
	ShopService.RefreshPlayer(player)
	UnboxService.Refresh(player)
	local plot = PlotService.GetPlot(player)
	if plot then
		MachineVariantService.Refresh(plot)
		RayonService.Refresh(plot)
	end
end

local function setUpgrade(call: Call, key: string, level: number): (boolean, string)
	local data = DataService.Get(call.target)
	if data == nil then
		return false, "Profile not loaded."
	end
	local upgrades = data.Upgrades :: any
	upgrades[key] = level
	refreshBase(call.target)
	return true, if key == "DisplaySlots" then `{call.target.Name}: {level} display stands bought` else `{call.target.Name}: {key} level {level}`
end

local function upgradeLevel(call: Call, key: string): (boolean, string)
	local def = Upgrades.ById[key]
	local value = call.value
	if def == nil or not isInt(value, 0, def.MaxLevel) then
		return false, `Level must be 0 to {if def then def.MaxLevel else 0}.`
	end
	return setUpgrade(call, key, value :: number)
end

-- Présentoirs achetés pour que `slots` présentoirs soient débloqués, bornés à MaxLevel.
local function boughtFor(slots: number): number
	local max = Upgrades.ById.DisplaySlots.MaxLevel
	return math.clamp(slots - Balance.Display.StartSlots, 0, max)
end

local function maxRayons(): number
	return math.ceil((Balance.Display.StartSlots + Upgrades.ById.DisplaySlots.MaxLevel) / SLOTS_PER_RAYON)
end

-- Mutation lue dans « Huge Gold » : une taille et un effet au plus ; nil + false si un mot est inconnu.
local function parseMutation(text: string?): (Mutations.Mutation?, boolean)
	local value = nonEmpty(text)
	if value == nil then
		return nil, true
	end
	local mutation: Mutations.Mutation = {}
	for word in string.gmatch(value, "%S+") do
		if Mutations.SizeById[word] and mutation.Size == nil then
			mutation.Size = word
		elseif Mutations.EffectById[word] and mutation.Effect == nil then
			mutation.Effect = word
		else
			return nil, false
		end
	end
	return Mutations.Sanitize(mutation), true
end

-- Poids d'un objet donné (GiveItem, GiveBox). a273 (dette) : tiré comme un objet sorti d'un rayon (ItemWeight.Roll,
-- chance ×1, V0 proposé (Cantin, 23/11)), et la mutation de taille suit le poids (ItemWeight.SizeMutationFor) ; une
-- taille demandée (Huge, Colossal ; a528b, avec Config/Weight.Tail : aussi Titan, Cosmic) tire le poids dans son palier
-- (RollForSize). Avant (a219) : 10 kg fixes sans taille. Sans poids pour l'objet du tuto : mutation inchangée.
local function weighed(item: Items.Item, mutation: Mutations.Mutation?): (number?, Mutations.Mutation?)
	if item.TutorialOnly then
		return nil, mutation
	end
	local kg = ItemWeight.RollForSize(random, 1, if mutation then mutation.Size else nil)
	return kg, Mutations.Sanitize({ Size = ItemWeight.SizeMutationFor(kg), Effect = if mutation then mutation.Effect else nil })
end

local function newUid(list: { [string]: any }): string
	local uid = HttpService:GenerateGUID(false)
	while list[uid] ~= nil do
		uid = HttpService:GenerateGUID(false)
	end
	return uid
end

-- La carte jouée : dans le Workspace, hors des dossiers de travail (règle commune, Find.inMap).
local inMap = Find.inMap

-- Point de téléport d'une zone : milieu des magasins PNJ de la zone, posé au sol.
local function zonePoint(zone: number): Vector3?
	local sum = Vector3.zero
	local count = 0
	for _, store in CollectionService:GetTagged(STORE_TAG) do
		if store:GetAttribute("Zone") == zone and store:IsA("PVInstance") and inMap(store) then
			sum += (store :: any):GetPivot().Position
			count += 1
		end
	end
	if count == 0 then
		return nil
	end
	local middle = sum / count
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	local characters: { Instance } = {}
	for _, player in Players:GetPlayers() do
		if player.Character then
			table.insert(characters, player.Character)
		end
	end
	params.FilterDescendantsInstances = characters
	local origin = middle + Vector3.new(0, TELEPORT_RAY_HEIGHT, 0)
	local hit = Workspace:Raycast(origin, Vector3.new(0, -TELEPORT_RAY_HEIGHT * 2, 0), params)
	local ground = if hit then hit.Position else middle
	return ground + Vector3.new(0, TELEPORT_LIFT, 0)
end

------------------------------------------------------------------------------
-- Commandes
------------------------------------------------------------------------------

local handlers: { [string]: Handler } = {}

local function giveAmount(call: Call, add: (Player, number) -> number?, what: string): (boolean, string)
	local amount = call.value
	if amount == nil or amount < 1 or amount > Admin.MaxAmount then
		return false, `Amount must be 1 to {Format.short(Admin.MaxAmount)}.`
	end
	if add(call.target, amount) == nil then
		return false, "Profile not loaded."
	end
	return true, `Gave {what} {Format.short(amount)} to {call.target.Name}`
end

-- L-856 (relecture du 14/12, panneau v5 allumé) : borne qui arrête une faute de frappe, V0 : argent ≤ max(1 000 × revenu par
-- seconde actuel de la cible, 1e15) ; vitesse ≤ max(10 × sa vitesse actuelle, 1e12). nil = pas de borne de plus (coupé).
local function typoCap(call: Call, what: string): number?
	if not panelV5On() then
		return nil
	end
	local caps = Admin.PanelV5.GiveCaps
	if what == "Cash" then
		local ok, income = pcall(function(): any
			return DisplayService.GetIncome(call.target)
		end)
		local perSecond = if ok and type(income) == "number" and income == income and income > 0 then income else 0
		return math.max(caps.CashIncomeSeconds * perSecond, caps.CashFloor)
	end
	local data = DataService.Get(call.target)
	local speed = if data and type(data.Stats.Speed) == "number" then data.Stats.Speed else 0
	return math.max(caps.SpeedFactor * speed, caps.SpeedFloor)
end

-- Zones où un événement lancé sans zone peut tomber (Shared/EventReach ; absent des bancs plus anciens : toutes).
local function eventZones(): number
	local module = Shared:FindFirstChild("EventReach")
	return if module then ((require :: any)(module) :: any).Last() or #Zones else #Zones
end

handlers.GiveCash = function(call: Call): (boolean, string)
	local amount = call.value
	if amount == nil or amount < 1 or amount > Admin.MaxAmount then
		return false, `Amount must be 1 to {Format.short(Admin.MaxAmount)}.`
	end
	local cap = typoCap(call, "Cash")
	if cap ~= nil and fixesOn() and realEnv() ~= "PROD" and not simulatedProd() then
		cap = nil -- Lot D (L-935 point 3, Clément) : hors PROD, n'importe quel montant jusqu'à Admin.MaxAmount
	end
	if cap ~= nil and amount > cap then
		return false, string.format(Admin.PanelV5.Messages.TooMuch, Format.short(cap), call.target.Name)
	end
	if DataService.AddCash(call.target, amount) == nil then
		return false, "Profile not loaded."
	end
	return true, `Gave {Format.money(amount)} to {call.target.Name}`
end

handlers.GiveSpeed = function(call: Call): (boolean, string)
	local amount = call.value
	local cap = typoCap(call, "Speed")
	if cap ~= nil and amount ~= nil and amount >= 1 and amount <= Admin.MaxAmount then
		if amount > cap then
			return false, string.format(Admin.PanelV5.Messages.TooMuch, Format.short(cap), call.target.Name)
		end
		-- Au-delà de 2^53, un don qui ne survit pas exactement à l'addition est refusé (jamais perdu en silence) ; StatsService
		-- n'a pas de report comme l'argent (DataService, BigMoneySafe).
		local data = DataService.Get(call.target)
		local speed = if data then data.Stats.Speed else 0
		if (speed + amount) - speed ~= amount then
			return false, Admin.PanelV5.Messages.Inexact
		end
	end
	return giveAmount(call, StatsService.AddSpeed, "Speed")
end

handlers.SetTreadmill = function(call: Call): (boolean, string)
	return upgradeLevel(call, "Treadmill")
end

handlers.SetShopLevel = function(call: Call): (boolean, string)
	local value = call.value
	if not isInt(value, 1, maxRayons()) then
		return false, `Shop level must be 1 to {maxRayons()}.`
	end
	-- Niveau k = k rayons montrés : le premier présentoir du rayon k débloqué.
	local level = value :: number
	return setUpgrade(call, "DisplaySlots", boughtFor((level - 1) * SLOTS_PER_RAYON + 1))
end

handlers.SetRayons = function(call: Call): (boolean, string)
	local value = call.value
	if not isInt(value, 1, maxRayons()) then
		return false, `Rayons must be 1 to {maxRayons()}.`
	end
	return setUpgrade(call, "DisplaySlots", boughtFor((value :: number) * SLOTS_PER_RAYON))
end

handlers.GiveItem = function(call: Call): (boolean, string)
	local id = nonEmpty(call.text)
	local item = if id then Items.ById[id] else nil
	if item == nil then
		return false, "Unknown item."
	end
	local mutation, valid = parseMutation(call.text2)
	if not valid then
		return false, "Unknown mutation."
	end
	if call.value ~= nil and not isInt(call.value, 1, #Zones) then
		return false, `Zone must be 1 to {#Zones}.`
	end
	local data = DataService.Get(call.target)
	if data == nil then
		return false, "Profile not loaded."
	end
	if not DisplayService.HasInventoryRoom(call.target) then
		return false, `{call.target.Name}'s inventory is full.`
	end
	if item.TutorialOnly then
		mutation = nil
	end
	local weight: number?
	weight, mutation = weighed(item, mutation)
	local uid = newUid(data.Items)
	data.Items[uid] = { Id = item.Id, Source = "NPC", At = os.time(), Zone = item.Zone or call.value or 1, Mutation = mutation, Weight = weight }
	IndexService.Discover(call.target, item.Id)
	InventoryService.Refresh(call.target)
	return true, `Gave {Mutations.ItemName(item.DisplayName, mutation)} to {call.target.Name}`
end

handlers.GiveBox = function(call: Call): (boolean, string)
	local id = nonEmpty(call.text)
	local rarity = if id then Rarities.ById[id] else nil
	if rarity == nil then
		return false, "Unknown rarity."
	end
	if call.value ~= nil and not isInt(call.value, 1, #Zones) then
		return false, `Zone must be 1 to {#Zones}.`
	end
	local data = DataService.Get(call.target)
	if data == nil then
		return false, "Profile not loaded."
	end
	if not DisplayService.HasInventoryRoom(call.target) then
		return false, `{call.target.Name}'s inventory is full.`
	end
	-- La zone demandée d'abord, puis les autres dans l'ordre.
	local order: { number } = {}
	if call.value ~= nil then
		table.insert(order, call.value :: number)
	end
	for zone in Zones do
		if zone ~= call.value then
			table.insert(order, zone)
		end
	end
	local item, zone = nil, 0
	for _, candidate in order do
		local picked = Items.Pick(candidate, rarity.Id :: any, random)
		if picked ~= nil and not picked.TutorialOnly then
			item, zone = picked, candidate
			break
		end
	end
	if item == nil then
		return false, `No {rarity.DisplayName} item to give.`
	end
	-- Vague 50 (a158, Cantin 2026-11-14 : le colis porté ou rangé n'existe plus) : l'objet entre tout de suite
	-- dans l'inventaire, libre (sans antivol), comme GiveItem ; rien n'est écrit dans Boxes.
	local weight, mutation = weighed(item, Mutations.Roll(random))
	local uid = newUid(data.Items)
	data.Items[uid] = { Id = item.Id, Source = "NPC", At = os.time(), Zone = zone, Mutation = mutation, Weight = weight }
	IndexService.Discover(call.target, item.Id)
	InventoryService.Refresh(call.target)
	return true, `Gave {rarity.DisplayName} item ({Mutations.ItemName(item.DisplayName, mutation)}) to {call.target.Name}`
end

local function giveCosmetic(call: Call, kind: string): (boolean, string)
	local id = nonEmpty(call.text)
	local def = if id then Cosmetics.ById[id] else nil
	if def == nil or def.Kind ~= kind then
		return false, `Unknown {string.lower(kind)}.`
	end
	-- L-645 (Features.AurasRemoved, Config/AuraMerge) : plus aucune aura donnée ni équipée (CosmeticService refuse aussi).
	local okMerge, AuraMerge = pcall(function(): any
		local merge = Shared.Config:FindFirstChild("AuraMerge")
		return if merge ~= nil then (require :: any)(merge) else nil
	end)
	if kind == "Aura" and okMerge and type(AuraMerge) == "table" and (AuraMerge :: any).On() == true then
		return false, "Auras are removed (Features.AurasRemoved)."
	end
	if not CosmeticService.Grant(call.target, def.Id) then
		return false, "Profile not loaded."
	end
	CosmeticService.Equip(call.target, def.Id)
	return true, `Gave {def.DisplayName} to {call.target.Name}`
end

handlers.GiveAura = function(call: Call): (boolean, string)
	return giveCosmetic(call, "Aura")
end

handlers.GiveTrail = function(call: Call): (boolean, string)
	return giveCosmetic(call, "Trail")
end

handlers.GivePotion = function(call: Call): (boolean, string)
	local id = nonEmpty(call.text)
	local potion = if id then Potions.ById[id] else nil
	if potion == nil then
		return false, "Unknown potion."
	end
	if not Potions.On then
		return false, "Potions are off on this server." -- L-738 (Features.Potions)
	end
	if IS_STUDIO then
		setHook(POTION_HOOK, `{call.target.UserId} give {potion.Id}`)
	elseif not require(script.Parent.PotionService).AdminGive(call.target, potion.Id) then
		return false, "Player not ready." -- a506 : en ligne (DEV, TEST), l'effet par le service
	end
	return true, `Gave {potion.DisplayName} potion to {call.target.Name}`
end

handlers.GiveGamepass = function(call: Call): (boolean, string)
	local key = nonEmpty(call.text)
	local pass = if key then Monetization.PassByKey[key] else nil
	if pass == nil then
		return false, "Unknown game pass."
	end
	if not MonetizationService.IsEnabled() then
		return false, "Robux shop is off (Features.RobuxShop)."
	end
	if IS_STUDIO then
		setHook(PASS_HOOK, `{call.target.UserId} {pass.Key}`)
	elseif not MonetizationService.AdminGrantPass(call.target, pass.Key) then
		return false, "Player not ready." -- a506 : en ligne (DEV, TEST), possession pour la session, sans achat
	end
	return true, `Gave {pass.DisplayName} to {call.target.Name} (this session)`
end

-- Lot D du 16/12 (L-935 point 3 ; commande de Config/Admin seulement allumée) : une arme de Config/Tools (text = Id), donnée à
-- la cible et équipée par ToolService (Grant, puis Equip), cherchés à l'appel (absents d'un faux arbre de banc : refusée).
handlers.GiveWeapon = function(call: Call): (boolean, string)
	local messages = Admin.StopMessages
	if not fixesOn() then
		return false, "Unknown command."
	end
	if not (IS_STUDIO and Admin.StudioEveryone) and table.find(Admin.UserIds, call.admin.UserId) == nil then
		return false, "Listed admins only." -- relecture du lot D : admins de Config/Admin.UserIds, jamais par le seul grade du groupe
	end
	local okTools, tools = pcall(function(): any
		local module = Shared.Config:FindFirstChild("Tools")
		return if module ~= nil then (require :: any)(module) else nil
	end)
	local id = nonEmpty(call.text)
	local tool = if okTools and type(tools) == "table" and id ~= nil then tools.ById[id] else nil
	if tool == nil then
		return false, messages.UnknownWeapon
	end
	local module = script.Parent:FindFirstChild("ToolService")
	local ok, service = pcall(function(): any
		return if module ~= nil then (require :: any)(module) else nil
	end)
	if not ok or type(service) ~= "table" or type(service.Grant) ~= "function" or type(service.Equip) ~= "function" then
		return false, "Weapons unavailable."
	end
	local api = service :: any
	if not api.Grant(call.target, tool.Id) or not api.Equip(call.target, tool.Id) then
		return false, "Profile not loaded."
	end
	return true, string.format(messages.Weapon, tostring(tool.DisplayName), call.target.Name)
end

handlers.SetSkill = function(call: Call): (boolean, string)
	local id = nonEmpty(call.text)
	local skill = if id then SkillTree.ById[id] else nil
	if skill == nil then
		return false, "Unknown skill."
	end
	if not isInt(call.value, 0, skill.MaxLevel) then
		return false, `Level must be 0 to {skill.MaxLevel}.`
	end
	if IS_STUDIO then
		setHook(SKILL_HOOK, `{call.target.UserId} {skill.Id} {call.value}`)
	elseif not require(script.Parent.SkillTreeService).AdminSetLevel(call.target, skill.Id, call.value :: number) then
		return false, "Profile not loaded." -- a506 : en ligne (DEV, TEST), le niveau par le service
	end
	return true, `{call.target.Name}: {skill.DisplayName} level {call.value}`
end

-- L-901 point 3 : le corps de StartEvent, aussi lancé par un message StartEventAll reçu d'un autre serveur (`who` = qui, pour
-- le journal d'EventService ; `value` = zone du camion ou durée).
-- Lot D du 16/12 (L-935 point 13) : arrête tout de suite le camion, le fourgon ou la vitrine de la Fortune Tower de CE serveur,
-- par la fonction Stop de son service (cherché à l'appel : absent ou sans Stop, refusé sans erreur). Rien n'est lâché.
local STOP_SERVICES: { [string]: string } = { Truck = "TruckEventService", Van = "ArmoredVanService", Fortune = "FortuneTowerService" }
local STOP_LABELS: { [string]: string } = { Truck = "Truck", Van = "Armored van", Fortune = "Fortune vault" }
local function stopWorldEvent(base: string): (boolean, string)
	local messages = Admin.StopMessages
	local label = STOP_LABELS[base] or base
	local module = script.Parent:FindFirstChild(STOP_SERVICES[base] or "")
	local ok, api = pcall(function(): any
		return if module ~= nil then (require :: any)(module) else nil
	end)
	if not ok or type(api) ~= "table" or type(api.Stop) ~= "function" then
		return false, string.format(messages.Unavailable, label)
	end
	local okStop, stopped, why = pcall(api.Stop)
	if not okStop then
		log(`arrêt de {base} en erreur : {stopped}`)
		return false, string.format(messages.Unavailable, label)
	end
	if stopped ~= true then
		if why == "Opened" then
			return false, messages.Opened -- relecture du lot D : une vitrine ouverte garde son butin
		end
		return false, string.format(messages.NoneRunning, string.lower(label))
	end
	return true, string.format(messages.Stopped, label)
end

local function runEvent(event: string?, value: number?, who: string): (boolean, string)
	-- Lot D (L-935 point 13) : STOP du camion, du fourgon, de la Fortune Vault ; permis là où l'événement lui-même l'est.
	local stopped = stopTarget(event)
	if stopped ~= nil then
		if not IS_STUDIO and not onlineEvent(stopped) then
			return false, Admin.Messages.StudioOnly
		end
		return stopWorldEvent(stopped)
	end
	-- Vague 51 (a167) : événements live (EventService), permis en ligne ; les autres restent Studio seulement.
	if event == Admin.StopLiveEvent then
		return EventService.Stop(who)
	elseif event ~= nil and LiveEvents.ById[event] ~= nil then
		return EventService.Launch(event, who)
	end
	local nightEvent = event ~= nil and table.find(NIGHT_EVENTS, event) ~= nil and nightEventsOnline()
	if not IS_STUDIO and not onlineEvent(event) and not nightEvent then -- 11/12 : AdminWorldEventsOnline
		return false, Admin.Messages.StudioOnly
	end
	if event == "Truck" then
		if not Features.TruckEvent then
			return false, "Truck event is off (Features.TruckEvent)."
		end
		local zone = value or random:NextInteger(1, eventZones())
		if not isInt(zone, 1, #Zones) then
			return false, `Zone must be 1 to {#Zones}.`
		end
		for _, vault in CollectionService:GetTagged(FORTUNE_VAULT_TAG) do
			if vault:IsDescendantOf(Workspace) then
				return false, "A Fortune vault is in play: no truck now."
			end
		end
		local refusal = vehicleRefusal("Truck")
		if refusal ~= nil then
			return false, refusal
		end
		setHook(TRUCK_HOOK, zone)
		return true, `Truck sent to zone {zone}`
	elseif event == "Van" then
		if not Features.ArmoredVan then
			return false, "Armored van is off (Features.ArmoredVan)."
		end
		local refusal = vehicleRefusal("Van")
		if refusal ~= nil then
			return false, refusal
		end
		setHook(VAN_HOOK, true) -- remplace le fourgon en jeu s'il y en a un
		return true, "Armored van started"
	elseif event == "Night" or event == "Day" then
		local seconds = if value ~= nil and value > 0 then value else nil
		if not NightCycleService.SkipTo(event :: string, seconds) then
			return false, "Day/night cycle is off."
		end
		return true, `{event} started`
	end
	local action = if event then FORTUNE_ACTIONS[event] else nil
	if action ~= nil then
		return FortuneTowerService.Force(action)
	end
	return false, "Unknown event."
end

handlers.StartEvent = function(call: Call): (boolean, string)
	return runEvent(nonEmpty(call.text), call.value, `{call.admin.Name} ({call.admin.UserId})`)
end

-- L-901 point 3 (Features.AdminEventsAllServers / …Dev ; Config/Admin.EventsAll) : un événement lancé sur tous les serveurs,
-- comme ALL SERVERS d'ANNOUNCE. Transport (Publish, Subscribe), liste des admins (IsListed), nonce et nettoyage des noms :
-- AdminAbuseService, cherché à l'appel (absent : commande refusée, rien reçu).
local EVENTS_ALL = Admin.EventsAll
local eventsAllSentAt: { [number]: number } = {} -- UserId → os.clock() du dernier envoi (Cooldown)
local eventsAllSeen: { [string]: number } = {} -- Nonce → heure du serveur où l'oublier
local eventsAllSubscribed = false

local function eventsAllOn(): boolean
	return switchOn("AdminEventsAllServers")
end

local function abuseService(): any
	local module = script.Parent:FindFirstChild("AdminAbuseService")
	local ok, service = pcall(function(): any
		return if module ~= nil then (require :: any)(module) else nil
	end)
	return if ok and type(service) == "table" then service else nil
end

-- Événement qui peut partir vers tous les serveurs : un événement live, son arrêt, ou un événement du monde permis en ligne
-- (Admin.OnlineEvents, AdminWorldEventsOnline) ; jamais un événement de Studio seul (Fortune).
local function eventForAll(event: string?): boolean
	return event ~= nil and (event == Admin.StopLiveEvent or LiveEvents.ById[event] ~= nil or onlineEvent(event))
end

-- Value d'un événement envoyé à tous : absente, ou entière de 1 à MaxValue (zone du camion).
local function eventValueOk(value: any): boolean
	return value == nil or (type(value) == "number" and value == math.floor(value) and value >= 1 and value <= EVENTS_ALL.MaxValue)
end

handlers.StartEventAll = function(call: Call): (boolean, string)
	local messages = EVENTS_ALL.Messages
	if not eventsAllOn() then
		return false, messages.Off
	end
	local service = abuseService()
	if service == nil then
		return false, messages.Off
	end
	local userId = call.admin.UserId
	if not service.IsListed(userId) then
		return false, messages.NotListed
	end
	local event = nonEmpty(call.text)
	if not eventForAll(event) or not eventValueOk(call.value) then
		return false, messages.NotOnline
	end
	local previous = eventsAllSentAt[userId]
	if previous ~= nil and os.clock() - previous < EVENTS_ALL.Cooldown then
		return false, string.format(messages.Cooldown, math.max(1, math.ceil(EVENTS_ALL.Cooldown - (os.clock() - previous))))
	end
	eventsAllSentAt[userId] = os.clock()
	local nonce = service.NewNonce()
	local sentAt = Workspace:GetServerTimeNow()
	eventsAllSeen[nonce] = sentAt + EVENTS_ALL.MaxAge + EVENTS_ALL.ClockSkew -- son propre message revient par l'abonnement
	local _, localMessage = runEvent(event, call.value, `{call.admin.Name} ({userId}) · all servers`)
	local ok, err = service.Publish(EVENTS_ALL.Topic, {
		V = EVENTS_ALL.Version,
		Kind = "Event",
		Nonce = nonce,
		Event = event,
		Value = call.value,
		SentAt = sentAt,
		By = userId,
		ByName = call.admin.Name,
		Job = service.JobId(),
	})
	if not ok then
		log(`StartEventAll : envoi raté : {err}`)
		return true, string.format(messages.SentLocal, tostring(event), tostring(err), localMessage)
	end
	return true, string.format(messages.Sent, tostring(event), localMessage)
end

-- Message reçu d'un autre serveur, revalidé ici (voir Config/Admin.EventsAll) : (message propre, nil) ou (nil, raison).
function AdminService.ValidateEventAll(data: any, t: number): (any, string?)
	local service = abuseService()
	if service == nil then
		return nil, "AdminAbuseService absent"
	end
	if type(data) ~= "table" then
		return nil, "pas une table"
	end
	if data.V ~= EVENTS_ALL.Version or data.Kind ~= "Event" then
		return nil, "version ou sorte inconnue"
	end
	local nonce = service.CleanName(data.Nonce)
	if nonce == nil then
		return nil, "nonce absent"
	end
	local by = service.Finite(data.By)
	if by == nil or by ~= math.floor(by) or not service.IsListed(by) then
		return nil, `expéditeur pas admin ({data.By})`
	end
	local event = if type(data.Event) == "string" and #data.Event <= 40 then data.Event else nil
	if not eventForAll(event) then
		return nil, "événement pas permis en ligne ici"
	end
	if not eventValueOk(data.Value) then
		return nil, "valeur hors bornes"
	end
	local sentAt = service.Finite(data.SentAt)
	if sentAt == nil or sentAt > t + EVENTS_ALL.ClockSkew or sentAt < t - EVENTS_ALL.MaxAge then
		return nil, "heure d'envoi fausse ou trop vieille"
	end
	return { Nonce = nonce, Event = event, Value = data.Value, SentAt = sentAt, By = by, ByName = service.CleanName(data.ByName) or tostring(by) }, nil
end

-- Message de MessagingService : lancé ici ? (interrupteur coupé, refusé ou déjà vu : rien).
function AdminService.ReceiveEventAll(data: any): boolean
	if not eventsAllOn() then
		return false
	end
	local t = Workspace:GetServerTimeNow()
	for nonce, forgetAt in eventsAllSeen do
		if t > forgetAt then
			eventsAllSeen[nonce] = nil
		end
	end
	local message, why = AdminService.ValidateEventAll(data, t)
	if message == nil then
		log(`StartEventAll reçu, refusé : {why}`)
		return false
	end
	if eventsAllSeen[message.Nonce] ~= nil then
		return false
	end
	eventsAllSeen[message.Nonce] = message.SentAt + EVENTS_ALL.MaxAge + EVENTS_ALL.ClockSkew
	local ok, result = runEvent(message.Event, message.Value, `{message.ByName} ({message.By}) · all servers`)
	log(`StartEventAll de {message.ByName} reçu : {message.Event} : {if ok then "ok" else "refusé"}, {result}`)
	return ok
end

-- Abonnement au sujet EventsAll.Topic (Start), interrupteur allumé au démarrage seulement (coupé : aucun abonnement).
local function subscribeEventsAll()
	if eventsAllSubscribed or not eventsAllOn() then
		return
	end
	local service = abuseService()
	if service == nil or service.Subscribe == nil then -- module partiel (banc) : pas d'abonnement, jamais d'erreur au démarrage
		return
	end
	local ok, err = (service :: any).Subscribe(EVENTS_ALL.Topic, function(data: any)
		AdminService.ReceiveEventAll(data)
	end)
	eventsAllSubscribed = ok == true
	if not ok then
		log(`abonnement à {EVENTS_ALL.Topic} raté : {err} (événements des autres serveurs pas reçus)`)
	end
end

-- 11/12 (admin abuse) : AdminAbuseService, cherché à l'appel (absent d'un faux arbre de banc : commande refusée).
handlers.AdminAbuse = function(call: Call): (boolean, string)
	local module = script.Parent:FindFirstChild("AdminAbuseService")
	local ok, service = pcall(function(): any
		return if module ~= nil then (require :: any)(module) else nil
	end)
	if not ok or type(service) ~= "table" then
		return false, "Admin abuse unavailable."
	end
	return service.Command(call.admin, nonEmpty(call.text), call.value, nonEmpty(call.text2))
end

-- L-856 (panneau v5) : l'admin abuse sur CE serveur seulement (AdminAbuseService.Command, here = true) ; refusée coupé.
handlers.AdminAbuseHere = function(call: Call): (boolean, string)
	if not panelV5On() then
		return false, Admin.PanelV5.Messages.Off
	end
	local module = script.Parent:FindFirstChild("AdminAbuseService")
	local ok, service = pcall(function(): any
		return if module ~= nil then (require :: any)(module) else nil
	end)
	if not ok or type(service) ~= "table" then
		return false, "Admin abuse unavailable."
	end
	return service.Command(call.admin, nonEmpty(call.text), call.value, nonEmpty(call.text2), true)
end

-- L-797 (Clément, 12/12, vidéos) : MegaLuck, MegaLock, MegaForce et GiveTitle pour la cible, AdminTargetService, cherché à
-- l'appel (absent d'un faux arbre de banc : commande refusée).
local function targetBoost(commandId: string): Handler
	return function(call: Call): (boolean, string)
		local module = script.Parent:FindFirstChild("AdminTargetService")
		local ok, service = pcall(function(): any
			return if module ~= nil then (require :: any)(module) else nil
		end)
		if not ok or type(service) ~= "table" then
			return false, "Target boosts unavailable."
		end
		return service.Command(call.admin, commandId, call.target, call.value, nonEmpty(call.text))
	end
end
for _, id in { "MegaLuck", "MegaLock", "MegaForce", "GiveTitle" } do
	handlers[id] = targetBoost(id)
end

-- 11/12 (annonces des admins) : AdminAnnounceService, cherché à l'appel (absent d'un faux arbre de banc : commande refusée).
handlers.Announce = function(call: Call): (boolean, string)
	local module = script.Parent:FindFirstChild("AdminAnnounceService")
	local ok, service = pcall(function(): any
		return if module ~= nil then (require :: any)(module) else nil
	end)
	if not ok or type(service) ~= "table" then
		return false, "Announcements unavailable."
	end
	if call.text2 == Admin.PanelV5.ScopeHere then
		if not panelV5On() then
			return false, Admin.PanelV5.Messages.Off -- L-856 : une annonce « ce serveur » ne part jamais partout
		end
		return service.Command(call.admin, call.text, call.value, true) -- L-856 : THIS SERVER
	end
	return service.Command(call.admin, call.text, call.value)
end

handlers.Teleport = function(call: Call): (boolean, string)
	local zone = call.value
	if not isInt(zone, 0, #Zones) then
		return false, `Zone must be 0 to {#Zones}.`
	end
	if zone == 0 then
		if not PlotService.TeleportHome(call.target) then
			return false, `{call.target.Name} can't go home right now.`
		end
		return true, `{call.target.Name} sent to the safe zone`
	end
	local character = call.target.Character
	local root = if character then character:FindFirstChild("HumanoidRootPart") else nil
	if character == nil or root == nil then
		return false, `{call.target.Name} has no character.`
	end
	local point = zonePoint(zone :: number)
	if point == nil then
		return false, `No store found in zone {zone}.`
	end
	AntiCheatService.Allow(call.target, 0, "AdminService (téléport)")
	character:PivotTo(CFrame.new(point))
	return true, `{call.target.Name} sent to zone {zone}`
end

-- N9 : un reçu, un cadeau ou une dette d'achat (don à refaire, reçu retenu) livré depuis la copie ? Un pack consommable (argent, vitesse, tapis) serait effacé sans être dans la
-- copie : la commande est alors refusée.
local function newPurchase(live: any, copied: any): boolean
	local function added(now: any, before: any): boolean
		for id in if type(now) == "table" then now else {} do
			if type(before) ~= "table" or before[id] == nil then
				return true
			end
		end
		return false
	end
	return added(live.Purchases, copied.Purchases)
		or added((live.Monetization or {}).GiftDone, (copied.Monetization or {}).GiftDone)
		or added(copied.PendingGrants, live.PendingGrants)
		or added(copied.HeldReceipts, live.HeldReceipts)
end

-- N9 (Cantin 21/12, Features.ProdProfileReset / …Dev) : remise à zéro ou restauration (Admin.RestoreConfirm) avec copie d'abord.
-- Yield (copie). Rien n'est changé dans le profil ici : le remplacement se fait au départ du joueur (onProfileReleasing), d'un
-- seul tenant, seulement si la copie est écrite et que le joueur est encore là.
local function safeReset(call: Call): (boolean, string)
	local texts = SAFETY.ResetMessages
	local target = call.target
	local name = target.Name
	local restore = call.text == Admin.RestoreConfirm
	if table.find(Admin.UserIds, call.admin.UserId) == nil then
		return false, texts.ListedOnly
	end
	if (call.text ~= Admin.ResetConfirm and not restore) or call.text2 ~= name then
		return false, Admin.PanelV5.Messages.ConfirmFirst
	end
	if resetBusy[target] then
		return false, texts.Busy
	end
	local data = DataService.Get(target)
	if data == nil then
		return false, "Profile not loaded."
	end
	resetBusy[target] = true
	local function prepare(): (boolean, string)
		local fresh: any = nil
		local restored, gone = (data :: any).ResetBackup, (data :: any).ResetBackupGone
		if restore then
			if type(restored) ~= "string" then
				return false, string.format(texts.NoCopy, "never reset")
			end
			local copy, why = DataService.ReadBackupAsync(target, restored)
			if copy == nil then
				return false, string.format(texts.NoCopy, tostring(why))
			end
			for _, uid in if type(gone) == "table" then gone else {} do
				(copy :: any).Items[uid] = nil -- chez un autre joueur (ou vendu) entre la copie et l'effacement : jamais en double
			end
			fresh = copy
		else
			fresh = DataService.NewData()
		end
		local backup, why, copied = DataService.BackupAsync(target, call.admin.UserId, call.text :: string)
		if backup == nil or copied == nil then
			return false, string.format(texts.CopyFailed, tostring(why))
		end
		local live = DataService.Get(target)
		if target.Parent ~= Players or live == nil then
			return false, string.format(texts.Left, name)
		elseif newPurchase(live, copied) then
			return false, string.format(texts.Bought, name)
		end
		pendingSafe[target] = { admin = call.admin, action = call.text :: string, fresh = fresh, backup = backup, copied = copied }
		return true, string.format(if restore then texts.RestoreDone else texts.ResetDone, name, if restore then restored else backup)
	end
	local done, message = false, ""
	local ok, err = pcall(function()
		done, message = prepare()
	end)
	if not ok or not done then
		resetBusy[target] = nil
		if not ok then
			error(err)
		end
		return false, message
	end
	-- Après la réponse : l'admin peut se viser lui-même. resetBusy reste posé jusqu'au départ (double clic refusé).
	task.defer(function()
		if target.Parent == Players then
			target:Kick(if restore then texts.KickedRestore else Admin.Messages.Kicked)
		end
	end)
	return true, message
end

handlers.ResetProfile = function(call: Call): (boolean, string)
	if switchOn("ProdProfileReset") then
		return safeReset(call)
	end
	if call.text ~= Admin.ResetConfirm then
		return false, "Reset not confirmed."
	end
	if DataService.Get(call.target) == nil then
		return false, "Profile not loaded."
	end
	pendingReset[call.target] = true
	local name = call.target.Name
	-- Après la réponse : l'admin peut se viser lui-même.
	task.defer(function()
		if call.target.Parent == Players then
			call.target:Kick(Admin.Messages.Kicked)
		end
	end)
	return true, `{name}'s profile will be reset`
end

-- L-856 (panneau v5, Features.AdminPanelV5) : RESET d'un seul poste de la cible (Admin.PanelV5.ResetStats), confirmé par le mot
-- Admin.ResetConfirm tapé par l'admin (text2). Seul le poste choisi change ; « Profile » = ResetProfile. Refusée coupé, et en PROD
-- (absente de ProdSafety.Allowed).
local function optionalService(name: string): any
	local module = script.Parent:FindFirstChild(name)
	local ok, service = pcall(function(): any
		return if module ~= nil then (require :: any)(module) else nil
	end)
	return if ok and type(service) == "table" then service else nil
end

local function adminTargetConfig(): any
	local module = Shared.Config:FindFirstChild("AdminTarget")
	local ok, value = pcall(function(): any
		return if module ~= nil then (require :: any)(module) else nil
	end)
	return if ok and type(value) == "table" then value else nil
end

handlers.ResetStat = function(call: Call): (boolean, string)
	local v5 = Admin.PanelV5
	if not panelV5On() then
		return false, v5.Messages.Off
	end
	local stat: string? = nil
	for _, entry in v5.ResetStats do
		if entry.Id == call.text then
			stat = entry.Id
		end
	end
	if stat == nil then
		return false, v5.Messages.UnknownStat
	end
	if call.text2 ~= Admin.ResetConfirm then
		return false, v5.Messages.ConfirmFirst
	end
	if stat == "Profile" then
		return handlers.ResetProfile({ admin = call.admin, target = call.target, text = Admin.ResetConfirm, text2 = call.target.Name })
	end
	local target = call.target
	local data = DataService.Get(target)
	if data == nil then
		return false, "Profile not loaded."
	end
	if stat == "Cash" then
		if data.Cash > 0 and not DataService.SpendCash(target, data.Cash) then
			return false, "Cash not reset."
		end
	elseif stat == "Speed" then
		data.Stats.Speed = 0
		StatsService.Refresh(target)
	elseif stat == "Base" then
		local upgrades = data.Upgrades :: any
		upgrades.Treadmill = 0
		upgrades.DisplaySlots = 0
		refreshBase(target)
	elseif stat == "Titles" then
		local titles = optionalService("PlayerTitleService")
		if titles == nil or type(titles.AdminClearGranted) ~= "function" then
			return false, "Titles unavailable."
		end
		local ok, why = (titles :: any).AdminClearGranted(target)
		if not ok then
			return false, `Titles not reset ({why}).`
		end
		-- Le titre donné affiché par le panneau (attribut AdminGivenTitle posé par AdminTargetService) part aussi.
		local config = adminTargetConfig()
		if config ~= nil and type(config.TitleAttribute) == "string" then
			target:SetAttribute(config.TitleAttribute, nil)
		end
	elseif stat == "Boosts" then
		local service = optionalService("AdminTargetService")
		local config = adminTargetConfig()
		if service == nil or type(service.Command) ~= "function" or config == nil then
			return false, "Target boosts unavailable."
		end
		local failed: { string } = {}
		for _, id in { "MegaLuck", "MegaLock", "MegaForce" } do -- les trois, même si l'un rate
			local ok, why = (service :: any).Command(call.admin, id, target, nil, config.ClearText)
			if not ok then
				table.insert(failed, `{id}: {why}`)
			end
		end
		if #failed > 0 then
			return false, table.concat(failed, " ; ")
		end
	end
	return true, string.format(v5.Messages.ResetDone, target.Name, stat)
end

-- a527 : Features.AdminForceUnbox (partout) ou AdminForceUnboxDev (jeu DEV et TEST, Config/ProductIds.IsDev), lus à chaque
-- appel (interrupteurs à chaud). Sans Config/ProductIds (bancs à liste de modules fixe) : comme la PROD.
local function forceUnboxOn(): boolean
	local features = Features :: any
	if features.AdminForceUnbox == true then
		return true
	end
	if features.AdminForceUnboxDev ~= true then
		return false
	end
	local ok, isDev = pcall(function(): any
		local module = Shared.Config:FindFirstChild("ProductIds")
		return if module then (require(module :: any) :: any).IsDev else false
	end)
	return ok and isDev == true
end

-- a527 (Cantin, 28/11, pour une vidéo) : l'admin choisit l'objet (tout Config/Items, Secrets compris), le poids
-- (ItemWeight.IsValidKg : un palier de Config/Weight, 10 000 kg compris ; a528b, avec Config/Weight.Tail : aussi tout
-- poids au-delà de 10 000 kg, jusqu'au garde-fou Weight.TailMax) et la mutation d'effet (Config/Mutations ;
-- la taille suit le poids) de SON prochain colis ; text = Admin.ForceClear efface le choix. Gardé ici par joueur,
-- rendu une seule fois à StoreHeistService (AdminService.TakeForcedUnbox, accroche posée dans Init).
handlers.ForceNextUnbox = function(call: Call): (boolean, string)
	if not forceUnboxOn() then
		return false, "Force unbox is off (Features.AdminForceUnbox)."
	end
	local admin = call.admin
	local id = nonEmpty(call.text)
	if id == Admin.ForceClear then
		local had = forcedUnbox[admin] ~= nil
		setForcedUnbox(admin, nil)
		return true, if had then "Next box: normal draw" else "Next box: nothing chosen"
	end
	local item = if id then Items.ById[id] else nil
	if item == nil then
		return false, "Unknown item."
	end
	local kg = call.value
	if not ItemWeight.IsValidKg(kg) then
		-- a528b : « 1 to 10,000 kg », ou « 1 to 1T kg » avec Config/Weight.Tail (poids au-delà de 10 000 kg admis).
		return false, `Weight must be 1 to {ItemWeight.Format(ItemWeight.MaxKg())}.`
	end
	local mutationId = nonEmpty(call.text2)
	local effect: string? = nil
	if mutationId ~= nil then
		if Mutations.EffectById[mutationId] then
			effect = mutationId
		elseif Mutations.SizeById[mutationId] then
			return false, "Size comes from the weight: pick an effect."
		else
			return false, "Unknown mutation."
		end
	end
	local weight = kg :: number
	local mutation = Mutations.Sanitize({ Size = ItemWeight.SizeMutationFor(weight), Effect = effect })
	setForcedUnbox(admin, { ItemId = item.Id, Weight = weight, Mutation = mutation })
	local effectName = if effect then " " .. Mutations.EffectById[effect].DisplayName else ""
	return true, `Next box: {item.DisplayName} {ItemWeight.Format(weight)}{effectName}`
end

-- a527 : le choix de `player` pour son prochain colis, effacé à la lecture (une seule ouverture) ; nil sans choix, si
-- l'interrupteur est coupé ou si le joueur n'est plus admin (le choix est alors effacé aussi). Sans yield.
function AdminService.TakeForcedUnbox(player: Player): ForcedUnbox?
	local choice = forcedUnbox[player]
	if choice == nil then
		return nil
	end
	setForcedUnbox(player, nil)
	if not forceUnboxOn() or not AdminService.IsAdmin(player) then
		log(`choix du prochain colis de {player.Name} effacé sans servir (interrupteur coupé ou plus admin)`)
		return nil
	end
	log(`{player.Name} ({player.UserId}) : prochain colis imposé, {choice.ItemId} {choice.Weight} kg{if choice.Mutation and choice.Mutation.Effect then " " .. choice.Mutation.Effect else ""}`)
	return choice
end

-- a527 : le choix en attente, sans l'effacer (bancs, affichage).
function AdminService.PeekForcedUnbox(player: Player): ForcedUnbox?
	return forcedUnbox[player]
end

-- N9 (Features.ProdProfileReset) : met dans `fresh` (profil neuf, ou copie rendue) tout ce qui vient d'un achat Robux dans `live`
-- (le profil d'aujourd'hui, seul à jour : un reçu arrivé pendant la copie compte, une dette déjà livrée ne revient pas) :
--   - champs entiers : reçus, gamepasses (offerts compris), cadeaux, dons à refaire, reçus retenus, bulles payées, boosts, roue
--     (tours achetés), bouclier de base (L-981 : sa fin, son palier, et la marque de l'essai offert une seule fois) ; et de WeeklyBoard, seulement les Robux dépensés dans la semaine (rang
--     payé, L-975) ;
--   - objets de la caisse exclusive (Items.Exclusive, vendus en Robux seulement) ;
--   - outil du pack de départ acheté. Une arme ou un trail en vente en Robux ne dit pas comment il a été payé : gardé dès que le
--     profil a un reçu ou un cadeau (V0 : garder un objet de trop plutôt qu'effacer un achat).
-- Consommé et donc effacé avec la progression (rien ne le distingue du reste) : argent, vitesse et niveaux de tapis achetés.
local PURCHASE_FIELDS = { "Purchases", "Monetization", "PendingGrants", "HeldReceipts", "PaidBubbleBoosts", "Boosts", "Wheel", "BaseShieldUntil", "BaseShieldTier", "BaseShieldTrial" }

-- 22/12 (Features.MoneyFixes2212) : récompenses de la semaine encore dues (Pending, Failed) ajoutées à `fresh`. Rewarded suit : sans
-- lui, un classement déjà réglé d'une semaine en attente serait redonné.
local function keepWeeklyDue(live: any, fresh: any)
	local from, to = live.WeeklyBoard, fresh.WeeklyBoard
	if type(from) ~= "table" or type(to) ~= "table" or not switchOn("MoneyFixes2212") then
		return
	end
	to.Pending, to.Rewarded = to.Pending or {}, to.Rewarded or {}
	for _, week in from.Pending or {} do
		if table.find(to.Pending, week) == nil then
			table.insert(to.Pending, week)
		end
	end
	for stat, week in from.Rewarded or {} do
		to.Rewarded[stat] = math.max(to.Rewarded[stat] or 0, week)
	end
	to.Failed = from.Failed or to.Failed
end

local function keepPurchases(live: any, fresh: any)
	for _, field in PURCHASE_FIELDS do
		fresh[field] = live[field]
	end
	keepWeeklyDue(live, fresh)
	local spent, board = live.WeeklyBoard, fresh.WeeklyBoard
	if type(spent) == "table" and spent.Robux ~= nil then
		if board.Week ~= spent.Week then
			-- Copie d'une semaine finie : même passage de semaine que WeeklyLeaderboardService (boardOf), sa récompense reste à régler.
			local steals = fresh.Lifetime.Steals
			local played = board.BestIncome > 0 or steals > board.StealsAt or (board.Robux or 0) > 0
			if board.Week >= 1 and played and table.find(board.Pending, board.Week) == nil then
				table.insert(board.Pending, board.Week)
			end
			board.Week, board.BestIncome, board.StealsAt = spent.Week, 0, steals
		end
		board.Robux = spent.Robux
	end
	local monetization: any = if type(live.Monetization) == "table" then live.Monetization else {}
	local gifts = monetization.GiftDone
	local paid = (type(live.Purchases) == "table" and next(live.Purchases) ~= nil) or (type(gifts) == "table" and next(gifts) ~= nil)
	local bought: { [string]: boolean } = {}
	if paid then
		for _, offer in Monetization.ItemRobux.Offers do
			bought[offer.ItemId] = true
		end
	end
	if monetization.StarterPack == true then
		bought[Monetization.StarterPack.Tool] = true
	end
	local function keepOwned(from: any, to: any)
		for _, id in if type(from) == "table" then from else {} do
			if bought[id] and table.find(to, id) == nil then
				table.insert(to, id)
			end
		end
	end
	keepOwned(live.Tools.Owned, fresh.Tools.Owned)
	keepOwned(live.Cosmetics.Trails, fresh.Cosmetics.Trails)
	local function exclusive(item: any): boolean
		if type(item) == "table" and item.Paid == true then
			return true -- copie d'un objet volé, payée (L-1002), même si l'objet a quitté le catalogue
		end
		local def = if type(item) == "table" and type(item.Id) == "string" then Items.ById[item.Id] else nil
		return def ~= nil and (def :: any).Exclusive == true
	end
	for uid, item in table.clone(fresh.Items) do
		if exclusive(item) then
			fresh.Items[uid] = nil -- copie rendue : volé ou vendu depuis, il ne revient pas en double
		end
	end
	for uid, item in live.Items do
		if exclusive(item) then
			fresh.Items[uid] = item
		end
	end
	for _, places in { fresh.Display, fresh.Vault } do
		for place, uid in table.clone(places) do
			if fresh.Items[uid] == nil then
				places[place] = nil
			end
		end
	end
	fresh.ItemCatalog = live.ItemCatalog -- ItemId gardés : au catalogue du profil d'aujourd'hui (la copie y est déjà)
end

-- Remplace le contenu du profil (la table reste la même : ProfileStore la sauvegarde).
local function replaceData(old: any, fresh: any)
	for key in table.clone(old) do
		old[key] = nil
	end
	for key, value in fresh do
		old[key] = value
	end
end

-- N9 : ce qui s'est vraiment passé au départ, au journal (2e ligne de la commande) ; un échec est aussi dit à l'admin.
local function safeOutcome(player: Player, safe: SafeReset, ok: boolean, message: string)
	log(`{safe.action} de {player.Name} ({player.UserId}), copie {safe.backup} : {message}`)
	journal(safe.admin, "ResetProfile", player, safe.action, ok, message, (envState()))
	if not ok and safe.admin.Parent == Players then
		Net.Server.AdminResult:Fire(safe.admin, "ResetProfile", false, message)
	end
end

-- Juste avant la sauvegarde de départ : profil neuf, achats Robux gardés.
local function onProfileReleasing(player: Player)
	local safe = pendingSafe[player]
	if safe ~= nil then
		pendingSafe[player] = nil
		local texts = SAFETY.ResetMessages
		local live = DataService.Get(player) :: any
		if live == nil then
			safeOutcome(player, safe, false, string.format(texts.NotDone, player.Name, "profile already closed"))
			return
		elseif newPurchase(live, safe.copied) then
			safeOutcome(player, safe, false, string.format(texts.NotDone, player.Name, "a purchase came in"))
			return
		end
		-- Préparé à part : une erreur ici laisse le profil exactement comme il était.
		local ok, err = pcall(keepPurchases :: any, live, safe.fresh)
		if not ok then
			warn(`[AdminService] profil de {player.Name} ({player.UserId}) PAS remplacé, gardé tel quel : {err}`)
			safeOutcome(player, safe, false, string.format(texts.NotDone, player.Name, "error"))
			return
		end
		-- Volable jusqu'à son départ : un objet de la copie qui n'est plus chez lui (déposé par un voleur) ne reviendra pas avec elle.
		-- Un vol encore en cours : l'objet est toujours dans Items, il part avec le profil et le dépôt est refusé (PvPService).
		local gone: { string } = {}
		for uid in safe.copied.Items do
			if live.Items[uid] == nil then
				table.insert(gone, uid)
			end
		end
		safe.fresh.ResetBackup = safe.backup
		safe.fresh.ResetBackupGone = if #gone > 0 then gone else nil
		replaceData(live, safe.fresh)
		safeOutcome(player, safe, true, string.format(if safe.action == Admin.RestoreConfirm then texts.Restored else texts.Done, player.Name, safe.backup))
		return
	end
	if not pendingReset[player] then
		return
	end
	pendingReset[player] = nil
	local data = DataService.Get(player)
	if data == nil then
		return
	end
	local fresh = DataService.NewData() :: any
	local old = data :: any
	local purchases, monetization = old.Purchases, old.Monetization
	-- L-981 : temps payé (une date) et son palier, essai déjà donné
	local shieldUntil, shieldTier, shieldTrial = old.BaseShieldUntil, old.BaseShieldTier, old.BaseShieldTrial
	keepWeeklyDue(old, fresh)
	for key in table.clone(old) do
		old[key] = nil
	end
	for key, value in fresh do
		old[key] = value
	end
	old.Purchases = purchases
	old.Monetization = monetization
	old.BaseShieldUntil, old.BaseShieldTier, old.BaseShieldTrial = shieldUntil, shieldTier, shieldTrial
	log(`profil de {player.Name} ({player.UserId}) remis à zéro (achats Robux gardés)`)
end

------------------------------------------------------------------------------
-- Remote
------------------------------------------------------------------------------

local function describe(value: number?, text: string?, text2: string?): string
	local parts: { string } = {}
	if value ~= nil then
		table.insert(parts, `value={value}`)
	end
	if text ~= nil then
		table.insert(parts, `text="{text}"`)
	end
	if text2 ~= nil then
		table.insert(parts, `text2="{text2}"`)
	end
	return table.concat(parts, " ")
end

local function reply(admin: Player, commandId: string, ok: boolean, message: string)
	Net.Server.AdminResult:Fire(admin, commandId, ok, string.sub(message, 1, 200))
end

function AdminService.Run(admin: Player, commandId: string, target: Player?, value: number?, text: string?, text2: string?): (boolean, string)
	local who = `{admin.Name} ({admin.UserId})`
	-- a275 (F2) : admin par son seul rang, lu il y a plus de RankMaxAge s : relu avant d'agir (yield).
	local group = groupId()
	local rank = groupRanks[admin]
	if
		group ~= 0
		and not (IS_STUDIO and Admin.StudioEveryone)
		and table.find(Admin.UserIds, admin.UserId) == nil
		and rank ~= nil
		and rank >= Admin.MinGroupRank
		and os.clock() - (rankReadAt[admin] or 0) > Admin.RankMaxAge
	then
		rereadRank(admin, group)
	end
	-- Cantin (10/12, AdminProdSafety) : interrupteur allumé et serveur PROD (vrai ou simulé) : règles et journal.
	local safety = safetyOn()
	local env, prodRules = "", false
	if safety then
		env, prodRules = envState()
	end
	-- 11/12 (admin abuse) : chaque AdminAbuse va dans le journal, même sans AdminProdSafety (AdminLog_v1 en PROD réelle).
	local logged = prodRules or commandId == "AdminAbuse" or commandId == "Announce" -- 11/12 : annonces aussi
	if commandId == "AdminAbuseHere" or commandId == "ResetStat" then
		logged = true -- L-856 : l'admin abuse de ce serveur et le RESET d'un poste, toujours au journal
	end
	if commandId == "ResetProfile" and switchOn("ProdProfileReset") then
		logged = true -- N9 (Cantin 21/12) : remise à zéro et restauration d'un profil, toujours au journal
	end
	if commandId == "StartEventAll" and eventsAllOn() then
		logged = true -- L-901 point 3 : un événement sur tous les serveurs, toujours au journal, comme Announce
	end
	if table.find(Admin.PanelV5.ProdGive, commandId) ~= nil and panelV5On() and realEnv() == "PROD" then
		-- Cantin 14/12 : chaque don d'argent ou de vitesse au journal sur un serveur PROD (AdminLog_v1), même sans AdminProdSafety ;
		-- avec AdminProdSafety, la PROD simulée y est déjà (prodRules). DEV, TEST, Studio : comme avant, pas de journal.
		logged = true
	end
	if Admin.ById[commandId] ~= nil and Admin.ById[commandId].Section == "TargetBoost" then
		logged = true -- L-797 : boosts d'un joueur ciblé, toujours au journal
	end
	if logged and env == "" then
		env = envState()
	end
	local function present(candidate: any): Player?
		if typeof(candidate) == "Instance" and (candidate :: Instance):IsA("Player") and (candidate :: Instance).Parent == Players then
			return candidate :: Player
		end
		return nil
	end
	if not AdminService.IsAdmin(admin) then
		local write, more = true, ""
		if switchOn("AdminDenyLogThrottle") then
			write, more = denyLine(admin.UserId) -- X1 : une ligne par joueur et par minute
		end
		if write then
			warn(`[AdminService] refusé : {who} n'est pas admin ({commandId})`)
			if logged then
				journal(admin, commandId, present(target), describe(value, text, text2), false, "Not an admin." .. more, env, true)
			elseif logTabOn() then -- L-857 : onglet LOG de ce serveur
				remember(makeEntry(admin, commandId, present(target), describe(value, text, text2), false, "Not an admin." .. more, (envState()), true))
			end
		end
		return false, "Not an admin."
	end
	local command = Admin.ById[commandId]
	local handler = handlers[commandId]
	local function finish(ok: boolean, message: string, targetName: string?): (boolean, string)
		local on = if targetName then ` → {targetName}` else ""
		log(`{who} {commandId}{on} {describe(value, text, text2)} : {if ok then "ok" else "refusé"}, {message}`)
		if ok then
			TelemetryService.LogEvent(admin, "AdminCommand", { `Command - {commandId}` })
		end
		if logged then
			local aimed = if command ~= nil and command.Target then (if target ~= nil then present(target) else admin) else nil
			journal(admin, commandId, aimed, describe(value, text, text2), ok, message, env)
		elseif logTabOn() then -- L-857 : onglet LOG de ce serveur (mémoire seule)
			local aimed = if command ~= nil and command.Target then (if target ~= nil then present(target) else admin) else nil
			remember(makeEntry(admin, commandId, aimed, describe(value, text, text2), ok, message, (envState())))
		end
		if safety then
			publishEnv(admin)
		end
		reply(admin, commandId, ok, message)
		return ok, message
	end
	if command == nil or handler == nil then
		return finish(false, "Unknown command.")
	end
	-- L-856 (relecture du 14/12) : sur un vrai serveur PROD, les dons d'argent et de vitesse ne passent qu'aux admins de
	-- Admin.UserIds (jamais par le seul rang du groupe), AdminProdSafety allumé ou non (panneau v5 allumé).
	if table.find(Admin.PanelV5.ProdGive, commandId) ~= nil and panelV5On() and realEnv() == "PROD" and table.find(Admin.UserIds, admin.UserId) == nil then
		return finish(false, SAFETY.Messages.Refused, if command.Target then (present(target) or admin).Name else nil)
	end
	if prodRules and not prodAllows(commandId, text, admin) then
		return finish(false, SAFETY.Messages.Refused, if command.Target then (present(target) or admin).Name else nil)
	end
	if command.StudioOnly and not IS_STUDIO and not (command.DevOnline and DEV_LIKE) then -- a506 : DevOnline
		return finish(false, Admin.Messages.StudioOnly)
	end
	local chosen = admin
	if command.Target and target ~= nil then
		if typeof(target) ~= "Instance" or not target:IsA("Player") or target.Parent ~= Players then
			return finish(false, "That player is not on this server.")
		end
		chosen = target
	end
	local call: Call = { admin = admin, target = chosen, value = value, text = text, text2 = text2 }
	local ok, okResult, message = pcall(handler, call)
	if not ok then
		warn(`[AdminService] erreur dans {commandId} : {okResult}`)
		return finish(false, "Server error.", if command.Target then chosen.Name else nil)
	end
	return finish(okResult == true, if type(message) == "string" then message else "", if command.Target then chosen.Name else nil)
end

------------------------------------------------------------------------------
-- Démarrage
------------------------------------------------------------------------------

function AdminService.Init()
	Net.Server.AdminCommand:Connect(function(player: Player, commandId: string, target: Player?, value: number?, text: string?, text2: string?)
		AdminService.Run(player, commandId, target, value, text, text2)
	end)
	-- 11/12 (Cantin, Features.AdminAnnounce) : SEND TO ALL SERVERS, texte long ; la commande Announce comme les autres.
	local announceRemote = (Net.Server :: any).AdminAnnounce -- absent d'un faux Net de banc : rien
	if announceRemote ~= nil then
		announceRemote:Connect(function(player: Player, text: string, seconds: number?, here: boolean?)
			if here == true then -- L-856 : THIS SERVER ; panneau v5 coupé : refusée par la commande (jamais tous les serveurs)
				AdminService.Run(player, "Announce", nil, seconds, text, Admin.PanelV5.ScopeHere)
				return
			end
			AdminService.Run(player, "Announce", nil, seconds, text)
		end)
	end
	Players.PlayerAdded:Connect(onPlayerAdded)
	Players.PlayerRemoving:Connect(function(player: Player)
		denyLast[player.UserId] = nil
		denySkipped[player.UserId] = nil
		groupRanks[player] = nil
		rankReadAt[player] = nil
		forcedUnbox[player] = nil -- a527 : le choix du prochain colis part avec le joueur
		-- pendingReset est vidé par onProfileReleasing (avant ou après ce signal) ; sans profil, au tour suivant.
		task.defer(function()
			pendingReset[player] = nil
			pendingSafe[player] = nil
			resetBusy[player] = nil
		end)
	end)
	for _, player in Players:GetPlayers() do
		onPlayerAdded(player)
	end
	-- Cantin (10/12, AdminProdSafety) : simulation de la PROD posée ou retirée en cours de partie : bandeau et boutons des
	-- admins tout de suite à jour (sans ServerScriptService, bancs : rien).
	pcall(function()
		game:GetService("ServerScriptService"):GetAttributeChangedSignal(SAFETY.SimulateAttribute):Connect(function()
			local env = envState()
			log(`environnement du panneau : {env}{if safetyOn() then "" else " (AdminProdSafety coupé : sans effet)"}`)
			for _, player in Players:GetPlayers() do
				publishEnv(player)
			end
		end)
	end)
	task.delay(Admin.RankRefreshSeconds, refreshRanks)
	-- a527 : accroche admin de StoreHeistService (ForceNextUnbox), cherchée à l'Init (pas de require au chargement : aucun
	-- cycle ; absente des faux arbres de bancs : la commande garde son choix, rien ne le lit).
	local heistModule: any = script.Parent:FindFirstChild("StoreHeistService")
	if heistModule ~= nil then
		local heist: any = nil
		local ok, err = pcall(function()
			heist = require(heistModule)
		end)
		local found: any = if ok and type(heist) == "table" then heist.SetAdminContentOverride else nil
		local function take(player: Player, _drawn: any): any
			return AdminService.TakeForcedUnbox(player)
		end
		if found ~= nil then
			local setter = found :: (any) -> ()
			setter(take)
		else
			warn(`[AdminService] accroche ForceNextUnbox pas posée : {err}`)
		end
	end
end

function AdminService.Start()
	-- Dans Start, après tous les Init : son OnProfileReleasing passe après ceux des autres services.
	DataService.OnProfileReleasing(onProfileReleasing)
	subscribeEventsAll() -- L-901 point 3 (AdminEventsAllServers) ; coupé : rien
	local group = groupId()
	local where = if IS_STUDIO and Admin.StudioEveryone then "Studio : tout le monde est admin" else `{#Admin.UserIds} UserId(s), groupe {group} rang {Admin.MinGroupRank} ou plus`
	log(`{#Admin.Commands} commandes ; {where}`)
	if safetyOn() then
		local env, prod = envState()
		log(`sûreté PROD : environnement {env}, {if prod then `règles de la PROD ({#SAFETY.Allowed} commandes permises), journal` else "règles inchangées"}`)
	end
end

return AdminService
