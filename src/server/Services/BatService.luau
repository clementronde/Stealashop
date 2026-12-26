--!strict
-- BatService (DEV-043, DEV-048) : le coup de batte et les colis qu'il fait tomber (Partie 1,
-- sections 5.6, 6.1, 6.2, 6.4 et 9.4 ; valeurs : Config/Bat). La batte elle-même (Tool en slot 2,
-- attribut BatTool) est donnée par ToolService ; le client (BatController) joue SwingBat et envoie
-- le coup. Rien de ce qui compte ne vient du client : le serveur choisit la cible ; le seul argument
-- de SwingBat (L-580) dit si le coup est parti au clic, pour l'heure de l'image seulement.
--
-- SwingBat (9.4), vérifié ici dans cet ordre :
--   1. recharge : Bat.Cooldown (0,8 s) depuis le dernier SwingBat accepté, à COOLDOWN_TOLERANCE près
--      (réseau). Un coup refusé par la recharge ne la relance pas ; un coup dans le vide, si ;
--   2. le frappeur : vivant, la batte en main (ToolService.IsHoldingBat), mains vides (pas de
--      portage), pas étourdi par la batte ;
--   3. la cible, choisie par le serveur parmi les autres joueurs vivants :
--      - à Bat.Range (7) studs au plus, entre les deux HumanoidRootPart, à l'horizontale, avec au plus
--        AntiCheat.CatchVerticalReach (10) studs d'écart en hauteur (a146, audit du 2026-11-14) ;
--      - devant le frappeur : à Bat.FrontHalfAngle (60°) au plus de son regard, à l'horizontale,
--        sauf plus près que Bat.PointBlankRange (3) studs (corps contre corps) ;
--      - sans mur entre eux (rayon qui ignore personnages, vigiles, colis au sol, et tout ce qui
--        ne bloque pas : RespectCanCollide) ; sauf une cible perchée sur un meuble bas ou dont le
--        HumanoidRootPart est dans un mur (shared/CatchReach, a146) ;
--      - qui porte quelque chose (CarryService.GetPayload) :
--          usage 1 : un objet volé AU FRAPPEUR (PlayerItem, VictimUserId = frappeur) : partout,
--                    même en zone safe ;
--          usage 2 : un objet sorti d'un colis PNJ (NPCItem, L-112 ; rayon de magasin, camion, Fortune Tower ;
--                    vague 50 : plus de colis porté fermé, l'usage garde son nom « Box ») : ni le frappeur ni la cible en
--                    zone safe (tag SafeZone), et la cible pas sous bouclier débutant (6.4 :
--                    « les autres ne peuvent pas faire tomber son colis »,
--                    NightCycleService.IsShielded) ;
--          intrus (Cantin, 2026-11-12) : la cible est dans le volume Bounds de la boutique du
--                    frappeur, qu'elle porte quelque chose ou non : partout, même en zone safe (les
--                    boutiques sont dans le hub). Décidé par BatService.IsIntruder, point d'accroche
--                    remplacé par PvPService (false par défaut). Seul le propriétaire est concerné :
--                    les coups d'un autre joueur gardent les règles ci-dessus. Vague 55 (a177, Cantin, 2026-11-15) :
--                    celui qui casse sa porte, dehors devant elle, compte aussi (PvPService, WindowService.IsBreaking) ;
--          tiers : un objet volé à quelqu'un d'autre (PlayerItem) : ni l'un ni l'autre en zone safe. Cantin 11/12
--                    (Features.ThiefHitByAnyone / …Dev, Services/PvP/RobRules.LooseThief) : partout, zone safe comprise,
--                    dès que le voleur (d'un vrai joueur) est sorti de la boutique volée ; l'objet tombe alors au sol
--                    (CarryService.DropStolen) au lieu de revoler chez son propriétaire, et cet objet volé au sol se
--                    ramasse aussi en zone safe ; le propriétaire qui le ramasse le renvoie sur son présentoir (RobRules.Recover).
--          Le bouclier débutant ne protège pas un voleur ni un intrus (usage 1, intrus et tiers) : 6.4
--          ne parle que de « son colis », et sinon un débutant qui vole serait intouchable ;
--      - pas frappée il y a moins de Bat.HitImmunity (3) s (6.4, pas d'acharnement).
--      Plusieurs cibles possibles : le voleur du frappeur d'abord (usage 1), sinon la plus proche.
--      Un seul coup réussi suffit, une seule cible par coup. Personne : coup dans le vide (rien ;
--      en Studio, une ligne avec la raison du refus de chaque joueur à REFUSAL_LOG_RANGE fois la
--      portée au plus). Coup dans le vide alors qu'une cible à portée a été refusée pour son
--      bouclier : Notify au frappeur (Bat.Messages.TargetShielded), au plus toutes les
--      SHIELD_NOTICE_INTERVAL s. L-824 (Features.BatGlassHint / …Dev) : sinon, coup dans le vide devant la vitrine
--      intacte d'un magasin PNJ : Notify Bat.Messages.UseTool (« Use your tool to break windows! »), voir glassHint.
--
-- L'effet, dans cet ordre (aucune attente entre le choix de la cible et le Drop) :
--   - immunité de la cible pour Bat.HitImmunity s ;
--   - colis PNJ (usage 2) : CarryService.Drop au point du sol sous la cible (rayon vers le bas,
--     sinon ses pieds) : le colis tombe là avec sa couleur, son halo et son étiquette, et le vigile
--     qui la poursuivait le suit (GuardService). Puis knockback : LinearVelocity posée dans son
--     HumanoidRootPart (Attachment KNOCKBACK_NAME), Bat.KnockbackHorizontalSpeed dans le sens du
--     coup + Bat.KnockbackVerticalSpeed vers le haut, pendant Bat.KnockbackDuration s (son client la
--     simule, il possède son personnage) ; Notify Bat.Messages.BoxKnockedDown à la cible ;
--   - objet volé (usage 1 et tiers) : CarryService.Drop, qui fait échouer le portage
--     (Fail(…, "Bat")) : l'objet ne tombe pas, PvPService le rend à son présentoir (6.1, 6.2) en
--     écoutant OnCarryEnded. Pas de knockback ;
--   - intrus : rien ne tombe (ce qu'il porte d'une autre boutique reste sur sa tête), pas de knockback ;
--     PvPService le sort de la boutique (OnHit) ;
--   - étourdissement de Bat.StunDuration s : vitesse à 0 (StatsService, clé STUN_KEY), attribut
--     STUN_ATTRIBUTE du Player = "Knockback" (usage 2) ou "Stun" (sinon), retiré à la fin : son
--     client joue Knockback puis Stunned, ou Stunned seule (BatController). Étourdi, il ne frappe
--     pas et ne ramasse rien ;
--   - OnHit(hitter, target, usage, payload) pour les autres services (PvPService : défense réussie).
-- Combat égal (L-163, décision de Clément du 2026-11-14 ; vérifié par a159) : recul et étourdissement sont les
-- valeurs fixes de Config/Bat pour tout le monde (bot et propriétaire compris) ; aucun dégât, rien ne dépend de
-- la force (arme, aura, potion) ni du temps de jeu. Ne rien brancher ici qui en dépende.
--
-- Objet tombé au sol (6.2, L-112) : GrabDropped(dropId) (9.4), pour ce qui est tombé des mains d'un porteur
-- (coup de batte, capture ; vague 50 : plus de colis du camion ni de la Fortune Tower au sol). En deux appels,
-- comme GrabItem : le client l'envoie au début du maintien de l'invite, puis quand elle se
-- déclenche. Vérifié : colis encore au sol (CarryService.GetDrop), mains vides, joueur vivant, pas
-- étourdi, hors zone safe, à Bat.DroppedGrabMaxDistance (8) studs au plus du colis, maintien de
-- Bat.DroppedGrabTime (0,5 s, quel que soit le type) à GRAB_TIME_TOLERANCE près ; tout revérifié
-- 10 fois par seconde pendant le maintien, qui expire HOLD_EXPIRY s après sa durée. a265 (vague 79) :
-- étape du maintien en 2e argument (phase "Begin" | "End" | "Cancel", comme GrabItem, voir l'en-tête de
-- StoreHeistService) : un "Begin" rouvre toujours le maintien à zéro, un "End" ne conclut qu'un maintien ouvert,
-- un "Cancel" le vide ; sans phase, refusé. N'importe qui
-- peut le prendre, le frappeur n'a aucune priorité. Alors CarryService.PickUpDrop : même payload,
-- même contenu ; le vigile qui suivait le colis poursuit le nouveau porteur (GuardService). Pas
-- ramassé en Bat.DroppedLifetime (15) s : CarryService le retire et StoreHeistService le renvoie
-- sur son rayon (OnDropExpired).
--
-- Posé par ce service (mêmes noms dans BatController) : attribut STUN_ATTRIBUTE du Player,
-- Attachment KNOCKBACK_NAME dans le HumanoidRootPart pendant la poussée. Les colis au sol portent
-- DropId, Tier et BatDrop (CarryService).
--
-- API (serveur) :
--   BatService.IsStunned(player) -> boolean     étourdi par un coup de batte
--   BatService.OnHit(listener) -> déconnexion
--       listener(hitter, target, usage, payload?, glass?) après chaque coup réussi, l'effet déjà appliqué
--       (portage de la cible fini). usage = "Defend" (usage 1), "Box" (usage 2), "Intruder" (intrus
--       dans la boutique du frappeur ; payload nil s'il ne porte rien) ou "Thief" (tiers). glass (L-1044) : vrai si le
--       coup est passé par la vitre de la boutique du frappeur (GlassPass) : la cible est de l'autre côté, dehors.
--   BatService.IsIntruder(hitter, target) -> boolean
--       Point d'accroche (comme WindowService.CanBeHit) : `target` est-il un intrus que `hitter` peut
--       frapper chez lui ? false par défaut ; PvPService le remplace (target dans Bounds de la boutique
--       de hitter). Appelé à chaque coup, sans yield.
--   Vague 37 (a124, L-117 point 7) : le bot joueur défend sa boutique (BotService, Config/Bot.Defense).
--   BatService.BotSwing(plot, root, target, bounds?) -> (boolean, string)
--       Coup du bot de la boutique `plot` (HumanoidRootPart `root`, volume Bounds `bounds`) sur `target`,
--       appelé par BotService au marqueur Impact de SwingBat (ou Bat.ImpactMaxWait s après). Mêmes
--       règles que le coup d'un propriétaire (portée, angle, mur, immunité de Bat.HitImmunity s), sur
--       deux cibles seulement, partout, même en zone safe : son voleur (portage PlayerItem de
--       VictimUserId 0, « Defend » : l'objet revole sur son présentoir) ou un intrus dans `bounds`
--       (« Intruder »). Même effet (étourdissement, attribut BatStun : son et animations chez les
--       clients). Renvoie true et l'usage, ou false et la raison du refus. Sans yield.
--   BatService.IsBotIntruder(plot, target) -> boolean
--       Vague 55 (a177) : point d'accroche, `target` est-il aussi un intrus du bot de `plot` hors de `bounds`
--       (le casseur de sa porte, « Intruder ») ? false par défaut ; PvPService le remplace. Sans yield.
--   BatService.OnBotHit(listener) -> déconnexion
--       listener(plot, target, usage, payload?) après chaque coup réussi du bot (PvPService : sortie de
--       la boutique et PvP.KickRobCooldown s sans la voler, comme après un coup du propriétaire). Les
--       écouteurs d'OnHit ne sont pas appelés : le bot n'est pas un Player.
--   BatService.IsHeld(player) -> boolean
--       22/12 : point d'accroche, `player` est-il retenu par un équipement (piège, menottes, lasso) ? Il ne frappe pas et ne
--       ramasse rien. false par défaut ; GearService le remplace (Features.Gear). Appelé à chaque coup et ramassage, sans yield.
--   BatService.HitPaused(hitter?, target) -> boolean
--       L-1036 : point d'accroche, l'écran de duel du verrou est-il devant l'un des deux ? Le coup, qui aurait porté, est alors refusé
--       (aucun effet, la recharge du frappeur lui est rendue). false par défaut ; PvPService le remplace. hitter nil : le bot.
--       Lu en dernier dans candidateFor : batte, bot et équipements (_Gear.Candidate). Sans yield.
--   BatService.SceneAfterHit(hitter, target, usage, payload?) -> (() -> ())?
--       L-982 : point d'accroche (scène « home run »), lu avant l'effet d'un coup de batte réussi ; la fonction rendue est lancée
--       une fois l'effet et les écouteurs d'OnHit passés. nil par défaut ; CutsceneService le remplace. Sans yield.
--   BatService.GlassPass(hitter, target) -> CatchReach.Pass?
--       L-1044 (Features.HitThroughOwnGlass / …Dev) : point d'accroche, lu seulement quand un coup de batte est arrêté par « un mur
--       entre eux » : ce que ce coup traverse, la vitre de la boutique où `hitter` se trouve et qui est la sienne, contre un joueur
--       qui la casse ou qui y est marqué (Services/PvP/OwnGlass). nil par défaut (rien) ; PvPService le remplace. Pas pour le bot
--       ni les équipements. Le coup passé par là le dit à ses écouteurs (OnHit, dernier argument). Sans yield.
--   BatService.IsRagdolled(player) -> boolean   a503 : au sol après un coup de batte libre (avant le relevé)
--   BatService.Fling(player, direction, distance, airTime) -> boolean
--       L-800 b : projection en ragdoll vers `direction` (voir la fonction) ; PvPService l'appelle (Features.ShopDefenseFling).
--
-- a503 (décision de Cantin du 26/11) : PvP libre à la batte, sous Features.BatFreePvP (PROD) ou Features.BatFreePvPDev
-- (jeu DEV, Config/ProductIds.IsDev), lu à chaque coup (Config/LiveFeatures.Hot). Coupé : tout ce qui précède, intact.
-- Allumé, ce qui change :
--   - usage « Free » : ni le frappeur ni la cible en zone safe, la cible ne porte rien : touchée (sauf bouclier
--     débutant, NightCycleService.IsShielded : refus et Notify Bat.Messages.TargetShieldedFree). Les porteurs gardent
--     leurs usages (Box, Thief) ; en zone safe, seuls Defend et Intruder (propriétaire ou bot) restent permis ;
--   - plus d'immunité (Bat.HitImmunity ni posée ni lue) ;
--   - cibles protégées (busyReason) : RevealProtected (ouverture d'un colis, caisse Robux : déjà vrai coupé), au sol ou
--     assommée par la batte (ragdolls, stunTokens), projetée à travers une vitre (GlassThrowService.IsThrown),
--     attrapée par un vigile, la police ou un conducteur, scène de capture comprise (GuardService.IsStunned, et
--     GuardService._CatchShow.IsPending : objet en route vers la main du vigile ; audit 13/12 n° 8, Features.RagdollStateFix :
--     encore au sol après la capture, GuardService._CatchRagdoll.IsDown), dans le tuto (TutorialService.IsActive ;
--     pas pour le bot, qui joue sa poursuite du tuto, ni, audit 13/12 n° 7 (Features.TutorialDefendAllowed), pour le
--     propriétaire qui se défend : usages Defend et Intruder) ;
--   - effet : la cible hors zone safe (tout usage sauf Intruder, que PvPService sort de la boutique comme avant, et Unmask, que
--     DisguiseService rhabille par ApplyDescription) part
--     en ragdoll (Shared/Ragdoll, réglages de Config/GlassThrow) : le serveur prend son personnage, lui donne une
--     vitesse dans le sens du coup (Bat.RagdollBackSpeed) et vers le haut (Bat.RagdollAirTime s en l'air sur sol plat,
--     Workspace.Gravity), bornées par le premier mur ou plafond à Bat.RagdollWallMargin (rayon) ; relevé debout
--     Bat.RagdollTime s après le coup (Motor6D, CanCollide, PlatformStand et propriétaire réseau rendus, état
--     GettingUp), assommé jusqu'à Bat.StunDuration. Ce qui tombe ne change pas (colis PNJ au sol, objet volé rendu).
--     BatStun : « Knockback » (Box, Free) ou « Stun » (les autres), mêmes animations et même son (SwingBat_Hit)
--     chez les clients.
--
-- Cantin 21/12 (Features.SafeZoneBat / …Dev, lu à chaque coup) : usage « Push », frappeur et cible tous deux en zone safe, là où
-- le coup était refusé (« zone safe »), qu'elle porte quelque chose ou non : une petite poussée (Bat.SafePush) et rien d'autre
-- (ni étourdissement, ni immunité, ni objet qui tombe, ni OnHit). Refusé si l'un des deux est sur le tapis
-- (TrainingService.IsTraining) ou dans le tuto, ou si la cible est occupée (busyReason). Defend, Intruder et le voleur frappé
-- par tous (looseThief) gardent leurs règles et passent avant lui dans le choix de la cible. Attribut PUSH_ATTRIBUTE de la
-- cible (heure serveur) : son du coup chez les clients (BatController).
-- L-986, Cantin 22/12 (Features.SafeHitInPlace / …Dev, lu à chaque coup ; « aucune poussée à la batte en zone safe ») : même coup
-- « Push », mêmes refus, mais la cible n'est plus déplacée du tout. Attribut PUSH_SIDE_ATTRIBUTE (« Left » ou « Right », posé
-- avant l'autre) : le côté du corps touché, pour l'animation et l'effet chez les clients. Defend, Intruder, couloir : inchangés.
--
-- Cantin 21/12 (Features.BatServerRewind / …Dev, lu à chaque coup ; Services/PvP/BatRewind) : portée, angle et mur d'un coup de
-- joueur jugés sur la scène que le frappeur voyait (places relevées ici, retour en arrière borné), au lieu des places présentes
-- et de la marge de ReachV2 ; le recul suit la même scène. Les règles (usages, zone safe, protections) gardent la place
-- présente. Recharge : un coup arrivé en avance (gigue) passe, la cadence moyenne reste d'un coup par Bat.Cooldown. Bot : inchangé.
-- 25/12 (Features.BatSeenHit / …Dev, lu à chaque coup ; Config/Bat.SeenHit) : un coup refusé pour sa seule place est gardé (holdSwing),
-- 0,34 s au plus, le temps que la vraie place du frappeur à son clic arrive au serveur ; et une avance de plus sur la recharge,
-- car le coup part au clic ou à l'Impact.
--
-- L-580 (Features.BatImpactFeel / …Dev, lu à chaque coup ; Config/Bat.ImpactFeel) : le coup d'un joueur qui éjecte sa cible (PvP libre,
-- hors zone safe, ni intrus ni faux passant, ni scène SceneAfterHit) l'envoie sans ragdoll, si son client a chargé
-- BatLaunchShort (remote BatLaunchReady) ; sinon, le ragdoll d'avant. Étourdissement et objet lâché tout de suite, comme avant.
--   - contact, à l'heure où la batte touche à l'écran du frappeur : ImpactFeel.ContactSeconds − ping après l'arrivée d'un coup parti au
--     clic, tout de suite s'il est parti à l'Impact : attribut BatLaunch de la cible (heure serveur), tournée vers le frappeur ;
--   - envol, ImpactFeel.Stop s plus tard : le serveur prend le personnage, même vitesse et même plafond que le ragdoll ; la vitesse à
--     plat est tenue Bat.RagdollAirTime s (LinearVelocity LAUNCH_NAME en mode Plane, sinon le Humanoid freine) ;
--   - fin au même moment que le ragdoll : Bat.RagdollTime s après l'accord du serveur.
-- BatStun vaut alors « Launch ». Mort, départ, personnage changé, scène ou autre ragdoll pendant l'attente ou l'envol : tout est rendu.

local CollectionService = game:GetService("CollectionService")
local Debris = game:GetService("Debris")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage.Shared
local Balance = require(Shared.Config.Balance)
local Bat = require(Shared.Config.Bat)
local CatchReach = require(Shared.CatchReach)
-- Vague 62 : ouvreur protégé pendant sa cinématique, attribut RevealProtected du Player
-- posé par StoreHeistService (contrat : Shared/ShelfOpenState.ProtectedAttribute). Lu ici sans require : les faux
-- arbres de bancs plus anciens n'ont pas les modules partagés de la vague 62.
local RevealState = {}
function RevealState.IsProtected(player: any): boolean
	local ok, value = pcall(function(): any
		return player:GetAttribute("RevealProtected") == true or player:GetAttribute("TruckSceneSafe") == true -- L-1029 : scène du camion
	end)
	return ok and value == true
end
local Net = require(Shared.Net.Net)
local CarryTypes = require(Shared.Types.Carry)
-- a468 : intrus du bot = Shared/ShopInside (dans Bounds et, sous Features.ShopInsideBackWall / …Dev, devant le mur du
-- fond posé). require protégé : un faux arbre de banc sans ce module garde Bounds seul.
local ShopInsideModule = Shared:FindFirstChild("ShopInside")
local ShopInside: { Contains: (Instance, BasePart, Vector3, number?) -> boolean }? = if ShopInsideModule
	then (function(): any
		local ok, result = pcall(require, ShopInsideModule :: any)
		return if ok and type(result) == "table" then result else nil
	end)()
	else nil

-- a503 : modules lus sans faire échouer un faux arbre de banc plus ancien (absents : PvP libre coupé, sans ragdoll).
local function optional(find: () -> Instance?): any
	local found, module = pcall(find)
	if not found or module == nil then
		return nil
	end
	local ok, result = pcall(require, module :: any)
	return if ok and type(result) == "table" then result else nil
end
local Features: any = optional(function(): Instance?
	return Shared.Config:FindFirstChild("Features")
end)
local ProductIds: any = optional(function(): Instance?
	return Shared.Config:FindFirstChild("ProductIds")
end)
local GlassThrowConfig: any = optional(function(): Instance?
	return Shared.Config:FindFirstChild("GlassThrow")
end)
local Ragdoll: any = optional(function(): Instance?
	return Shared:FindFirstChild("Ragdoll")
end)
-- Cantin 09/12 (Features.RagdollCap) : plafond commun des projections en ragdoll ; absent : comme avant.
local RagdollCap: any = optional(function(): Instance?
	return Shared:FindFirstChild("RagdollCap")
end)
-- Cantin 29/11 (bug 4, Config/Weight.HugeSize) : un gros objet tombé se ramasse à la distance de sa boîte
-- (Shared/HugeItems.GrabDistance, CarryService.GetDropBox) ; absent ou coupé : à son pied, comme avant.
local HugeItems: any = optional(function(): Instance?
	return Shared:FindFirstChild("HugeItems")
end)
local LiveFeatures: any = optional(function(): Instance? -- L-580 ; absent (faux arbre d'un banc) : coupé
	return Shared:FindFirstChild("LiveFeatures")
end)
-- Cantin 11/12 (Features.ThiefHitByAnyone / …Dev ; Services/PvP/RobRules) : absent (faux arbre d'un banc) ou
-- coupé, la batte d'avant.
local RobRules: any = optional(function(): Instance?
	local folder = script.Parent:FindFirstChild("PvP")
	return if folder then folder:FindFirstChild("RobRules") else nil
end)
-- Cantin 21/12 (Features.BatServerRewind) : absent (faux arbre d'un banc) ou coupé, le jugement d'avant.
local BatRewind: any = optional(function(): Instance?
	local folder = script.Parent:FindFirstChild("PvP")
	return if folder then folder:FindFirstChild("BatRewind") else nil
end)
-- ThiefHitByAnyone : `target` est-il un voleur d'un joueur sorti de la boutique volée (frappé par tous, objet au sol) ?
local function looseThief(target: Player): boolean
	local rules = RobRules
	return rules ~= nil and rules.LooseThief(target) == true
end

local AntiCheatService = require(script.Parent.AntiCheatService)
local CarryService = require(script.Parent.CarryService)
local NightCycleService = require(script.Parent.NightCycleService)
local StatsService = require(script.Parent.StatsService)
local ToolService = require(script.Parent.ToolService)

type Payload = CarryTypes.Payload

export type Usage = "Defend" | "Box" | "Intruder" | "Thief" | "Unmask" | "Free" | "Push" -- a503 : « Free », PvP libre ; 21/12 : « Push », coup léger en zone safe
export type HitListener = (hitter: Player, target: Player, usage: Usage, payload: Payload?, glass: boolean?) -> ()
export type BotHitListener = (plot: Model, target: Player, usage: Usage, payload: Payload?) -> ()

-- Une cible possible d'un coup.
type Candidate = {
	player: Player,
	root: BasePart,
	humanoid: Humanoid,
	payload: Payload?, -- nil : un intrus qui ne porte rien
	usage: Usage,
	distance: number,
	push: Vector3?, -- BatServerRewind : du frappeur à la cible, tels que le frappeur les voyait
	glass: boolean, -- L-1044 : à travers la vitre de la boutique du frappeur (GlassPass)
}

type Hold = { DropId: string, StartedAt: number }

-- a503 : une cible au sol après un coup libre (Shared/Ragdoll remplit Joints et Collide).
type Fallen = {
	Player: Player,
	Character: Model,
	Root: BasePart,
	Humanoid: Humanoid,
	Joints: { any },
	Collide: { [BasePart]: boolean },
	PlatformStand: boolean,
	Look: Vector3, -- relevé face au frappeur
	Launch: Launch?, -- L-580 : envolée sans ragdoll
}

-- L-580 : ce que l'envol a changé sur la cible, à lui rendre.
type Launch = { Direction: Vector3, AutoRotate: boolean?, Flying: boolean, Mover: Attachment? }

-- Noms du contrat (2.1) lus ici.
local SAFE_ZONE_TAG = "SafeZone"
local BOUNDS_NAME = "Bounds"
local INBOX_NAME = "_INBOX_CLEMENT" -- livraisons de Clément : pas encore dans la map
-- Dossiers posés par d'autres services, ignorés par les rayons.
local ACTIVE_GUARDS = "ActiveGuards" -- GuardService
local DROPS_FOLDER = "CarryDrops" -- CarryService

-- Posés par ce service, lus par BatController (mêmes noms là-bas).
local STUN_ATTRIBUTE = "BatStun"
local KNOCKBACK_NAME = "BatKnockback"
local PUSH_SIDE_ATTRIBUTE = "BatPushSide" -- L-986 : côté du corps touché par ce coup léger
local PUSH_ATTRIBUTE = "BatPush" -- 21/12 : heure serveur du dernier coup léger reçu
local LAUNCH_ATTRIBUTE = "BatLaunch" -- L-580 : heure serveur du contact d'un coup qui l'envoie
local LAUNCH_NAME = "BatLaunch" -- poussée de l'envol, et clé de saut de StatsService
-- Modificateur de vitesse de StatsService pendant l'étourdissement.
local STUN_KEY = "BatStun"
-- Portage d'un objet volé au bot : VictimUserId 0 (PvPService).
local BOT_VICTIM_USER_ID = 0

-- V0 proposé, absent du doc : écarts du réseau tolérés sur la recharge et sur le maintien.
local COOLDOWN_TOLERANCE = 0.1
local GRAB_TIME_TOLERANCE = 0.1
-- V0 proposé, absent du doc : un maintien non conclu expire 1 s après sa durée (comme GrabItem).
local HOLD_EXPIRY = 1
-- a265 (vague 79) : étapes du maintien acceptées en 2e argument de GrabDropped.
local HOLD_PHASES = { Begin = true, End = true, Cancel = true }
-- V0 proposé, absent du doc : maintiens revérifiés 10 fois par seconde.
local TICK = 0.1
-- V0 proposé, absent du doc : sol cherché jusqu'à 50 studs sous le HumanoidRootPart de la cible.
local GROUND_RAY_DOWN = 50
-- V0 proposé, absent du doc : au plus un Notify « bouclier » toutes les 3 s par frappeur.
local SHIELD_NOTICE_INTERVAL = 3
local SHIELD_REFUSAL = "bouclier débutant"
local SHIELD_REFUSAL_FREE = "bouclier débutant (mains vides)" -- a503 : usage « Free »
local DUEL_REFUSAL = "écran de duel du verrou" -- L-1036
-- a503 : pièces du ragdoll posées par ce service (Shared/Ragdoll), et relevé posé LAND_LIFT studs au-dessus du sol
-- (comme GlassThrowService) ; sol cherché LAND_RAY_DOWN studs sous le HumanoidRootPart.
local RAGDOLL_NAME = "BatRagdoll"
local LAND_LIFT = 0.2
local LAND_RAY_DOWN = 30
-- a503 : Workspace.Gravity illisible (faux Roblox) : la gravité par défaut de Roblox.
local DEFAULT_GRAVITY = 196.2
-- V0 proposé, absent du doc : un coup dans le vide note dans la sortie (Studio) les joueurs à deux
-- fois la portée au plus, avec la raison du refus.
local REFUSAL_LOG_RANGE = 2

local FRONT_MIN_DOT = math.cos(math.rad(Bat.FrontHalfAngle))

local IS_STUDIO = RunService:IsStudio()

local BatService = {}

local lastSwingAt: { [Player]: number } = {}
local nextSwingAt: { [Player]: number } = {} -- BatServerRewind : fin de recharge, cumulée d'un coup à l'autre
local immuneUntil: { [Player]: number } = {}
local stunTokens: { [Player]: number } = {}
local batDrops: { [string]: boolean } = {} -- colis posés au sol par un coup de batte, encore au sol
local holds: { [Player]: Hold } = {}
local fallen: { [Player]: Fallen } = {} -- a503 : au sol, avant le relevé
local contactAt: { [Player]: number } = {} -- L-580 : dernier coup accepté, heure (os.clock) du contact à l'écran du frappeur
local launchReady: { [Player]: boolean } = {} -- L-580 : BatLaunchShort chargée chez ce joueur (il le dit lui-même, l'image seule en dépend)
local lazyServices: { [string]: any } = {} -- a503 : services lus au moment du coup (false : absent)
local lastRefusal: { [Player]: number } = {}
local lastShieldNotice: { [Player]: number } = {}
local hitListeners: { HitListener } = {}
local botHitListeners: { BotHitListener } = {}
local boxCache: { [Instance]: { cframe: CFrame, size: Vector3 } } = setmetatable({}, { __mode = "k" }) :: any

-- Outils ----------------------------------------------------------------------------------------

local function log(message: string)
	if IS_STUDIO then
		print(`[BatService] {message}`)
	end
end

-- Refus signalé en Studio seulement (aide au test), une ligne par seconde et par joueur.
local function refuse(player: Player, message: string)
	if not IS_STUDIO then
		return
	end
	local now = os.clock()
	if now - (lastRefusal[player] or -math.huge) < 1 then
		return
	end
	lastRefusal[player] = now
	warn(`[BatService] {player.Name} : {message}`)
end

local function flat(v: Vector3): Vector3
	return Vector3.new(v.X, 0, v.Z)
end

-- HumanoidRootPart et Humanoid vivant d'un joueur, sinon nil.
local function bodyOf(player: Player): (BasePart?, Humanoid?)
	local character = player.Character
	if character == nil or not character:IsDescendantOf(Workspace) then
		return nil, nil
	end
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	local root = character:FindFirstChild("HumanoidRootPart")
	if humanoid == nil or humanoid.Health <= 0 or root == nil or not root:IsA("BasePart") then
		return nil, nil
	end
	return root :: BasePart, humanoid
end

local function inMap(instance: Instance): boolean
	if not instance:IsDescendantOf(Workspace) then
		return false
	end
	local inbox = Workspace:FindFirstChild(INBOX_NAME)
	return inbox == nil or not instance:IsDescendantOf(inbox)
end

local function insideBox(cframe: CFrame, size: Vector3, position: Vector3): boolean
	local p = cframe:PointToObjectSpace(position)
	return math.abs(p.X) <= size.X / 2 and math.abs(p.Y) <= size.Y / 2 and math.abs(p.Z) <= size.Z / 2
end

-- Dans un volume taggé SafeZone : la pièce elle-même, sinon son enfant direct Bounds, sinon la boîte
-- englobante du modèle (même règle que GuardService et TruckEventService).
local function isInSafeZone(position: Vector3): boolean
	for _, instance in CollectionService:GetTagged(SAFE_ZONE_TAG) do
		if not inMap(instance) then
			continue
		end
		local part: Instance? = if instance:IsA("BasePart") then instance else instance:FindFirstChild(BOUNDS_NAME)
		if part and part:IsA("BasePart") then
			local box = part :: BasePart
			if insideBox(box.CFrame, box.Size, position) then
				return true
			end
		elseif instance:IsA("Model") then
			local cached = boxCache[instance]
			if cached == nil then
				local cframe, size = (instance :: Model):GetBoundingBox()
				cached = { cframe = cframe, size = size }
				boxCache[instance] = cached
			end
			if insideBox(cached.cframe, cached.size, position) then
				return true
			end
		end
	end
	return false
end

-- Rayons du coup : ni les personnages, ni les vigiles, ni les colis au sol ; ce qui ne bloque pas
-- (volumes Bounds et SafeZone, vitre cassée, colis porté) ne cache rien.
local function rayParams(): RaycastParams
	local exclude: { Instance } = {}
	for _, player in Players:GetPlayers() do
		local character = player.Character
		if character then
			table.insert(exclude, character)
		end
	end
	for _, name in { ACTIVE_GUARDS, DROPS_FOLDER } do
		local folder = Workspace:FindFirstChild(name)
		if folder then
			table.insert(exclude, folder)
		end
	end
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = exclude
	params.RespectCanCollide = true
	params.IgnoreWater = true
	return params
end

local function shielded(player: Player): boolean
	local ok, value = pcall(NightCycleService.IsShielded, player)
	if not ok then
		warn(`[BatService] IsShielded({player.Name}) : {value} (joueur considéré comme protégé)`)
		return true
	end
	return value == true
end

-- a503 : PvP libre allumé (Features.BatFreePvP, ou BatFreePvPDev dans le jeu DEV), lu à chaque coup.
-- Audit 13/12 n° 7 (décision de Cantin) : Features.TutorialDefendAllowed, ou …Dev dans le jeu DEV, lu à chaque coup.
local function tutoDefendAllowed(): boolean
	local features = Features
	if features == nil then
		return false
	end
	return features.TutorialDefendAllowed == true or (features.TutorialDefendAllowedDev == true and ProductIds ~= nil and ProductIds.IsDev == true)
end

local function freePvP(): boolean
	local features = Features
	if features == nil then
		return false
	end
	return features.BatFreePvP == true or (features.BatFreePvPDev == true and ProductIds ~= nil and ProductIds.IsDev == true)
end

-- Cantin (05/12) : marge de portée et cône élargi (Features.BatReachV2, ou BatReachV2Dev dans le jeu DEV), lus à chaque coup.
local function reachV2(): boolean
	local features = Features
	if features == nil then
		return false
	end
	return features.BatReachV2 == true or (features.BatReachV2Dev == true and ProductIds ~= nil and ProductIds.IsDev == true)
end
local FRONT_MIN_DOT_V2 = math.cos(math.rad(Bat.ReachV2.FrontHalfAngle))

-- Marge de portée (ReachV2) : vitesse horizontale réelle de `root` × (ping de `hitter` + PadLatency), au plus PadMax.
local function batPad(hitter: Player, root: BasePart): number
	local okPing, ping = pcall(function(): number
		return hitter:GetNetworkPing()
	end)
	local latency = (if okPing and type(ping) == "number" and ping > 0 then ping else 0) + Bat.ReachV2.PadLatency
	local v = root.AssemblyLinearVelocity
	return math.min(Vector3.new(v.X, 0, v.Z).Magnitude * latency, Bat.ReachV2.PadMax)
end

-- a503 : un service voisin, require au moment du coup (tous déjà chargés par le Loader : pas de boucle de require).
local function service(name: string): any
	local cached = lazyServices[name]
	if cached == nil then
		cached = optional(function(): Instance?
			return script.Parent:FindFirstChild(name)
		end) or false
		lazyServices[name] = cached
	end
	return if cached == false then nil else cached
end

-- a503 : `api[method](player)` vaut true (absent ou en erreur : false).
local function says(api: any, method: string, player: Player): boolean
	local fn = if api ~= nil then api[method] else nil
	if type(fn) ~= "function" then
		return false
	end
	local ok, value = pcall(fn, player)
	return ok and value == true
end

-- a503 (PvP libre) : la cible est dans une animation où on ne la frappe pas ; la raison, sinon nil. `byBot` : coup du
-- bot, qui frappe aussi pendant le tuto (sa poursuite en fait partie). L'ouverture d'un colis (RevealProtected) est
-- refusée avant, interrupteur coupé ou non. `tutoDefend` : le propriétaire se défend (usage Defend ou Intruder) contre
-- une cible encore dans son tuto (Features.TutorialDefendAllowed) : la protection du tuto ne s'applique pas à ce coup.
local function busyReason(target: Player, byBot: boolean, tutoDefend: boolean): string?
	if fallen[target] ~= nil or stunTokens[target] ~= nil then
		return "déjà au sol ou assommé par la batte"
	end
	if says(service("GlassThrowService"), "IsThrown", target) then
		return "projeté à travers une vitre"
	end
	local guard = service("GuardService")
	if says(guard, "IsStunned", target) then
		return "attrapé (vigile, police ou conducteur), scène de capture"
	end
	if guard ~= nil and type(guard._CatchShow) == "table" and says(guard._CatchShow, "IsPending", target) then
		return "objet en route vers la main du vigile"
	end
	-- Audit 13/12 n° 8 (Features.RagdollStateFix / …Dev) : encore au sol après une capture (Guard/CatchRagdoll, glissade
	-- au-delà de l'étourdissement) ; frappée, elle garderait l'état du ragdoll de la capture et resterait figée.
	if Features ~= nil and (Features.RagdollStateFix == true or (Features.RagdollStateFixDev == true and ProductIds ~= nil and ProductIds.IsDev == true))
		and guard ~= nil and type(guard._CatchRagdoll) == "table" and says(guard._CatchRagdoll, "IsDown", target) then
		return "au sol après une capture (ragdoll du vigile)"
	end
	if not byBot and not tutoDefend and says(service("TutorialService"), "IsActive", target) then
		return "dans le tuto"
	end
	return nil
end

-- Cantin 21/12 (Features.SafeZoneBat, ou SafeZoneBatDev dans le jeu DEV), lu à chaque coup.
local function safeZoneBatOn(): boolean
	local features = Features
	if features == nil then
		return false
	end
	return features.SafeZoneBat == true or (features.SafeZoneBatDev == true and ProductIds ~= nil and ProductIds.IsDev == true)
end

-- L-986 (Features.SafeHitInPlace, ou SafeHitInPlaceDev dans le jeu DEV), lu à chaque coup.
local function safeHitInPlace(): boolean
	local features = Features
	return features ~= nil
		and (features.SafeHitInPlace == true or (features.SafeHitInPlaceDev == true and ProductIds ~= nil and ProductIds.IsDev == true))
end

-- Raison pour laquelle `hitter` ne peut pas pousser `target` en zone safe, sinon nil (voir l'en-tête, usage « Push »).
local function pushRefusal(hitter: Player, target: Player): string?
	local training = service("TrainingService")
	if says(training, "IsTraining", target) or says(training, "IsTraining", hitter) then
		return "zone safe : l'un des deux est sur le tapis"
	end
	if says(service("TutorialService"), "IsActive", hitter) then
		return "zone safe : le frappeur est dans le tuto"
	end
	return busyReason(target, false, false)
end

-- Point d'accroche (voir l'en-tête), remplacé par PvPService.
function BatService.IsIntruder(_hitter: Player, _target: Player): boolean
	return false
end

local function isIntruder(hitter: Player, target: Player): boolean
	local ok, value = pcall(BatService.IsIntruder, hitter, target)
	if not ok then
		warn(`[BatService] IsIntruder({hitter.Name}, {target.Name}) : {value}`)
		return false
	end
	return value == true
end

-- Vague 55 (a177) : point d'accroche (voir l'en-tête), remplacé par PvPService.
function BatService.IsBotIntruder(_plot: Model, _target: Player): boolean
	return false
end

local function isBotIntruder(plot: Model, target: Player): boolean
	local ok, value = pcall(BatService.IsBotIntruder, plot, target)
	if not ok then
		warn(`[BatService] IsBotIntruder({plot.Name}, {target.Name}) : {value}`)
		return false
	end
	return value == true
end

-- a411 (L-113 point 5, cabine d'essayage) : point d'accroche, `target` est-il déguisé en passant ? false par défaut ;
-- DisguiseService le remplace. Un coup de batte sur lui, hors zone safe, même mains vides, le démasque (usage
-- « Unmask » : rien ne tombe, étourdi comme un intrus ; DisguiseService écoute OnHit). Appelé à chaque coup, sans yield.
function BatService.IsDisguised(_target: Player): boolean
	return false
end

function BatService.IsStunned(player: Player): boolean
	return stunTokens[player] ~= nil
end

function BatService.IsRagdolled(player: Player): boolean
	return fallen[player] ~= nil
end

-- 22/12 : point d'accroche (voir l'en-tête), remplacé par GearService.
function BatService.IsHeld(_player: Player): boolean
	return false
end

-- L-1036 : point d'accroche (voir l'en-tête), remplacé par PvPService.
function BatService.HitPaused(_hitter: Player?, _target: Player): boolean
	return false
end

-- L-982 : point d'accroche (voir l'en-tête), remplacé par CutsceneService.
function BatService.SceneAfterHit(_hitter: Player, _target: Player, _usage: Usage, _payload: Payload?): (() -> ())?
	return nil
end

-- L-1044 : point d'accroche (voir l'en-tête), remplacé par PvPService.
function BatService.GlassPass(_hitter: Player, _target: Player): CatchReach.Pass?
	return nil
end

function BatService.OnHit(listener: HitListener): () -> ()
	table.insert(hitListeners, listener)
	return function()
		local index = table.find(hitListeners, listener)
		if index then
			table.remove(hitListeners, index)
		end
	end
end

function BatService.OnBotHit(listener: BotHitListener): () -> ()
	table.insert(botHitListeners, listener)
	return function()
		local index = table.find(botHitListeners, listener)
		if index then
			table.remove(botHitListeners, index)
		end
	end
end

-- Le coup ----------------------------------------------------------------------------------------

-- Ordre de choix entre plusieurs cibles : le voleur du frappeur, puis les autres coups, puis le coup léger (21/12) ; à
-- rang égal, la plus proche.
local function rankOf(usage: Usage): number
	return if usage == "Defend" then 2 elseif usage == "Push" then 0 else 1
end

-- `other` peut-il recevoir le coup de `hitter` ? Renvoie la cible, ou la raison du refus. `hitter` nil : le
-- bot (BotSwing), dont la boutique a le volume `botBounds`.
local function candidateFor(
	hitter: Player?,
	hitterRoot: BasePart,
	hitterSafe: boolean,
	other: Player,
	now: number,
	botBounds: BasePart?,
	botPlot: Model?,
	view: any?, -- BatServerRewind : la scène vue par le frappeur (BatRewind.ViewOf)
	swing: boolean? -- L-1044 : coup de batte d'un joueur (ni bot, ni équipement)
): (Candidate?, string)
	local root, humanoid = bodyOf(other)
	if root == nil or humanoid == nil then
		return nil, "pas de personnage vivant"
	end
	if RevealState.IsProtected(other) then
		return nil, "protégé par sa cinématique d'ouverture" -- vague 62
	end
	local free = freePvP() -- a503
	if free then
		-- Défense du propriétaire contre une cible en tuto : son voleur (objet qu'il porte) ou un intrus de sa boutique.
		local tutoDefend = false
		if hitter ~= nil and tutoDefendAllowed() and says(service("TutorialService"), "IsActive", other) then
			local held = CarryService.GetPayload(other)
			tutoDefend = (held ~= nil and held.Kind == "PlayerItem" and held.VictimUserId == hitter.UserId) or isIntruder(hitter, other)
		end
		local busy = busyReason(other, hitter == nil, tutoDefend)
		if busy then
			return nil, busy
		end
	end
	local offset = root.Position - hitterRoot.Position
	local distance = offset.Magnitude
	-- Audit du 2026-11-14 (a146, shared/CatchReach) : à l'horizontale, avec un écart en hauteur toléré.
	local v2 = hitter ~= nil and reachV2() -- le bot garde la portée d'avant
	local seen: Vector3? = nil
	if view ~= nil then
		local refusal: string
		seen, refusal = BatRewind.Seen(view, other, root, if v2 then FRONT_MIN_DOT_V2 else FRONT_MIN_DOT, now)
		if seen == nil then
			return nil, refusal
		end
		distance = (seen - view.From).Magnitude
	end
	local range = if v2 and hitter then Bat.Range + batPad(hitter, root) else Bat.Range
	if seen == nil and not CatchReach.InRange(hitterRoot.Position, root.Position, range) then
		return nil, `trop loin ({math.round(distance * 10) / 10} studs)`
	end
	local flatOffset = flat(offset)
	local look = flat(hitterRoot.CFrame.LookVector)
	if seen == nil and flatOffset.Magnitude >= Bat.PointBlankRange and look.Magnitude > 1e-3 then
		if flatOffset.Unit:Dot(look.Unit) < (if v2 then FRONT_MIN_DOT_V2 else FRONT_MIN_DOT) then
			return nil, "pas devant le frappeur"
		end
	end
	local payload = CarryService.GetPayload(other)
	local usage: Usage
	if hitter == nil then
		-- Vague 37 : le bot ne frappe que son voleur ou un intrus de sa boutique, partout (comme un propriétaire).
		if payload and payload.Kind == "PlayerItem" and payload.VictimUserId == BOT_VICTIM_USER_ID then
			usage = "Defend"
		elseif
			(botBounds and (if ShopInside and botPlot then ShopInside.Contains(botPlot, botBounds, root.Position) else insideBox(botBounds.CFrame, botBounds.Size, root.Position)))
			or (botPlot and isBotIntruder(botPlot, other)) -- a177 : le casseur de sa porte
		then
			usage = "Intruder"
		else
			return nil, "ni voleur ni intrus du bot"
		end
	elseif payload and payload.Kind == "PlayerItem" and payload.VictimUserId == hitter.UserId then
		usage = "Defend" -- usage 1 : même en zone safe
	elseif isIntruder(hitter, other) then
		usage = "Intruder" -- dans la boutique du frappeur : même en zone safe, même mains vides
	elseif hitterSafe and safeZoneBatOn() and isInSafeZone(root.Position) and not looseThief(other) then
		local refusal = pushRefusal(hitter, other)
		if refusal then
			return nil, refusal
		end
		usage = "Push" -- Cantin 21/12 : coup léger en zone safe
	elseif payload == nil and not hitterSafe and not isInSafeZone(root.Position) and select(2, pcall(BatService.IsDisguised, other)) == true then
		usage = "Unmask" -- a411 (L-113 point 5) : faux passant démasqué
	elseif payload == nil then
		if not free then
			return nil, "ne porte rien"
		end
		-- a503 : PvP libre, hors zone safe seulement ; le bouclier débutant protège encore qui ne porte rien.
		if hitterSafe or isInSafeZone(root.Position) then
			return nil, "zone safe"
		end
		if shielded(other) then
			return nil, SHIELD_REFUSAL_FREE
		end
		usage = "Free"
	elseif (hitterSafe or isInSafeZone(root.Position)) and not looseThief(other) then
		-- Cantin 11/12 (ThiefHitByAnyone) : sauf le voleur d'un joueur sorti de la boutique volée, frappé par tous (usage « Thief »).
		return nil, "zone safe"
	elseif payload.Kind == "NPCItem" then
		-- L-112 : l'objet sorti d'un colis ouvert sur le rayon tombe au sol (bouclier compris). Vague 50 (a158) :
		-- le colis porté fermé (NPCBox) n'existe plus ; l'usage garde son nom « Box ».
		if shielded(other) then
			return nil, SHIELD_REFUSAL
		end
		usage = "Box"
	else
		usage = "Thief"
	end
	if not free and (immuneUntil[other] or -math.huge) > now then -- a503 : plus d'immunité en PvP libre
		return nil, `immunité de {Bat.HitImmunity} s`
	end
	-- Mur entre eux : la cible reste touchée, perchée sur un meuble bas ou dans un mur (shared/CatchReach).
	local blocked: boolean
	if seen ~= nil then
		local params = rayParams()
		blocked = not BatRewind.Clear(view, seen, params) and select(2, CatchReach.CanTouch(hitterRoot.Position, root, params)) ~= "dans une pièce"
	else
		blocked = distance > 1e-3 and not CatchReach.CanTouch(hitterRoot.Position, root, rayParams())
	end
	if blocked then
		-- L-1044 : le propriétaire, dans sa boutique, contre qui casse sa vitre : jugé une seconde fois à travers elle.
		local pass = if swing and hitter then BatService.GlassPass(hitter, other) else nil
		if pass == nil then
			return nil, "un mur entre eux"
		end
		local through: boolean
		if seen ~= nil then
			through = BatRewind.Clear(view, seen, rayParams(), pass)
		else
			through = CatchReach.CanTouch(hitterRoot.Position, root, rayParams(), pass)
		end
		if not through then
			return nil, "un mur entre eux"
		end
	end
	if BatService.HitPaused(hitter, other) then
		return nil, DUEL_REFUSAL -- en dernier : le coup aurait porté, sa recharge est rendue (onSwingBat)
	end
	return {
		player = other,
		root = root,
		humanoid = humanoid,
		payload = payload,
		usage = usage,
		distance = distance,
		push = if seen then seen - view.From else nil,
		glass = blocked,
	},
		""
end

-- Point du sol sous la cible (là où son colis tombe), sinon ses pieds.
local function groundBelow(root: BasePart, humanoid: Humanoid): Vector3
	local origin = root.Position
	local result = Workspace:Raycast(origin, Vector3.new(0, -GROUND_RAY_DOWN, 0), rayParams())
	if result then
		return result.Position
	end
	return origin - Vector3.new(0, humanoid.HipHeight + root.Size.Y / 2, 0)
end

-- Poussée dans le sens du coup : une LinearVelocity posée par le serveur, que le client de la cible
-- simule (il possède son personnage), retirée après Bat.KnockbackDuration s. `push` : Bat.SafePush à la place.
local function knockback(root: BasePart, direction: Vector3, push: typeof(Bat.SafePush)?)
	local horizontal = if push then push.HorizontalSpeed else Bat.KnockbackHorizontalSpeed
	local vertical = if push then push.VerticalSpeed else Bat.KnockbackVerticalSpeed
	local attachment = Instance.new("Attachment")
	attachment.Name = KNOCKBACK_NAME
	local mover = Instance.new("LinearVelocity")
	mover.Name = KNOCKBACK_NAME
	mover.Attachment0 = attachment
	mover.RelativeTo = Enum.ActuatorRelativeTo.World
	mover.VelocityConstraintMode = Enum.VelocityConstraintMode.Vector
	mover.MaxForce = math.huge
	mover.VectorVelocity = direction * horizontal + Vector3.new(0, vertical, 0)
	mover.Parent = attachment
	attachment.Parent = root
	Debris:AddItem(attachment, if push then push.Duration else Bat.KnockbackDuration)
end

-- Étourdi Bat.StunDuration s : vitesse à 0, attribut pour son client ; un nouvel appel remplace le
-- précédent.
local function stun(player: Player, kind: string)
	local token = (stunTokens[player] or 0) + 1
	stunTokens[player] = token
	StatsService.SetSpeedModifier(player, STUN_KEY, 0)
	player:SetAttribute(STUN_ATTRIBUTE, kind)
	task.delay(Bat.StunDuration, function()
		if stunTokens[player] ~= token then
			return
		end
		stunTokens[player] = nil
		StatsService.SetSpeedModifier(player, STUN_KEY, nil)
		if player.Parent == Players then
			player:SetAttribute(STUN_ATTRIBUTE, nil)
		end
	end)
end

-- a503 : ragdoll du coup libre ------------------------------------------------------------------------------------

local function gravity(): number
	local ok, value = pcall(function(): any
		return Workspace.Gravity
	end)
	return if ok and type(value) == "number" and value > 0 then value else DEFAULT_GRAVITY
end

-- Distance jusqu'au premier obstacle sur `ray` depuis `origin` (rayParams), sinon nil.
local function obstacle(origin: Vector3, ray: Vector3): number?
	local hit = Workspace:Raycast(origin, ray, rayParams())
	return if hit then (hit.Position - origin).Magnitude else nil
end

-- Vitesse d'éjection : Bat.RagdollBackSpeed dans le sens du coup, et vers le haut de quoi rester Bat.RagdollAirTime s
-- en l'air sur sol plat ; chacune réduite pour s'arrêter à Bat.RagdollWallMargin du premier mur ou plafond.
-- L-800 b (BatService.Fling) : `speedOverride` studs/s et `airOverride` s à la place des deux valeurs de Bat.
local function ejectVelocity(root: BasePart, direction: Vector3, speedOverride: number?, airOverride: number?): Vector3
	local g = gravity()
	local air = math.max(airOverride or Bat.RagdollAirTime, 1e-3)
	local margin = Bat.RagdollWallMargin
	local speed = speedOverride or Bat.RagdollBackSpeed
	local wall = if speed > 0 then obstacle(root.Position, direction * (speed * air + margin)) else nil
	if wall then
		speed = math.max(wall - margin, 0) / air
	end
	local up = g * air / 2
	local peak = up * up / (2 * g)
	local ceiling = if peak > 0 then obstacle(root.Position, Vector3.new(0, peak + margin, 0)) else nil
	if ceiling then
		up = math.sqrt(2 * g * math.max(ceiling - margin, 0))
	end
	return direction * speed + Vector3.new(0, up, 0)
end

-- L-580 : le Humanoid étourdi peut encore sauter (pas de PlatformStand pendant l'envol) ; StatsService absent d'un vieux banc : rien.
local function setJump(player: Player, humanoid: Humanoid, factor: number?)
	local set: ((Player, Humanoid, string, number?) -> ())? = (StatsService :: any).SetJumpFactor
	if set then
		set(player, humanoid, LAUNCH_NAME, factor)
	end
end

-- Relevé (`landed`) ou fin interrompue (mort, départ, personnage changé) : tout est rendu comme avant le coup. `elsewhere` (L-580) :
-- un autre ragdoll a pris le personnage, il le rendra lui-même.
local function standUp(state: Fallen, landed: boolean, elsewhere: boolean?)
	if fallen[state.Player] ~= state then
		return
	end
	fallen[state.Player] = nil
	local player, character, root, humanoid = state.Player, state.Character, state.Root, state.Humanoid
	if Ragdoll then
		Ragdoll.Restore(state)
	end
	local alive = character.Parent ~= nil and humanoid.Health > 0
	local launch = state.Launch
	if launch then
		if launch.Mover then
			launch.Mover:Destroy()
			launch.Mover = nil
		end
		if launch.AutoRotate ~= nil then
			humanoid.AutoRotate = launch.AutoRotate
		end
		setJump(player, humanoid, nil)
	elseif alive then
		humanoid.PlatformStand = state.PlatformStand
	end
	if landed and alive and player.Parent == Players and player.Character == character then
		-- Debout, face au frappeur, les pieds au sol (comme le relevé de GlassThrowService).
		local ground = Workspace:Raycast(root.Position + Vector3.new(0, 2, 0), Vector3.new(0, -LAND_RAY_DOWN, 0), rayParams())
		local hip = if humanoid.RigType == Enum.HumanoidRigType.R15 then humanoid.HipHeight else 2
		local position = if ground then ground.Position + Vector3.new(0, hip + root.Size.Y / 2 + LAND_LIFT, 0) else root.Position
		AntiCheatService.Allow(player, 0, "BatService (relevé du ragdoll)")
		character:PivotTo(CFrame.lookAt(position, position + state.Look) * root.CFrame:ToObjectSpace(character:GetPivot()))
		root.AssemblyLinearVelocity = Vector3.zero
		root.AssemblyAngularVelocity = Vector3.zero
		pcall(function()
			humanoid:ChangeState(Enum.HumanoidStateType.GettingUp)
		end)
	end
	if character.Parent ~= nil and Ragdoll and not elsewhere and (launch == nil or launch.Flying) then
		Ragdoll.SetOwner(character, if player.Parent == Players then player else nil)
	end
end

-- Le serveur prend le personnage et lui donne `velocity`, bornée (Shared/RagdollCap) tant que `state` dure.
local function hurl(state: Fallen, velocity: Vector3)
	local player, character = state.Player, state.Character
	Ragdoll.SetOwner(character, nil) -- le serveur simule le vol
	if RagdollCap then
		velocity = RagdollCap.Clamp(velocity)
	end
	for _, part in character:GetDescendants() do
		if part:IsA("BasePart") and not (part :: BasePart).Anchored then
			(part :: BasePart).AssemblyLinearVelocity = velocity
		end
	end
	if RagdollCap then
		RagdollCap.Watch(character, state.Root, function(): boolean
			return fallen[player] == state
		end, player.Name)
	end
end

-- La cible part en ragdoll dans `direction` (horizontale, unitaire) ; relevée Bat.RagdollTime s plus tard. false :
-- rien n'est fait (module absent, déjà au sol, pas de personnage).
local function knockDown(player: Player, root: BasePart, humanoid: Humanoid, direction: Vector3, launch: Vector3?): boolean
	local character = player.Character
	if Ragdoll == nil or GlassThrowConfig == nil or character == nil or fallen[player] ~= nil then
		return false
	end
	local state: Fallen = {
		Player = player,
		Character = character,
		Root = root,
		Humanoid = humanoid,
		Joints = {},
		Collide = {},
		PlatformStand = humanoid.PlatformStand,
		Look = -direction,
	}
	fallen[player] = state
	AntiCheatService.Allow(player, Bat.RagdollTime + 0.5, "BatService (ragdoll du coup)") -- déplacement du code (DEV-060)
	Ragdoll.Apply(character, root, {
		Name = RAGDOLL_NAME,
		UpperAngle = GlassThrowConfig.RagdollUpperAngle,
		Twist = GlassThrowConfig.RagdollTwist,
	}, state)
	humanoid.PlatformStand = true
	pcall(function()
		humanoid:ChangeState(Enum.HumanoidStateType.Physics)
	end)
	hurl(state, launch or ejectVelocity(root, direction)) -- L-800 b : `launch` donné par BatService.Fling
	task.delay(Bat.RagdollTime, function()
		standUp(state, true)
	end)
	return true
end

-- L-580 : la cible pliée puis envolée, sans ragdoll (voir l'en-tête) ------------------------------------------------

local function impactFeelOn(): boolean
	return LiveFeatures ~= nil and LiveFeatures.On("BatImpactFeel") == true
end

-- L'envol `state` continue-t-il ? Sinon tout est rendu : personnage mort, parti ou changé, entré dans une scène, ou déjà dans un autre
-- ragdoll (vitre, capture d'un vigile), qui le garde alors.
local function launchLives(state: Fallen): boolean
	local player, character = state.Player, state.Character
	if fallen[player] ~= state then
		return false
	end
	if character.Parent == nil or state.Humanoid.Health <= 0 or player.Parent ~= Players or player.Character ~= character then
		standUp(state, false)
		return false
	end
	if RevealState.IsProtected(player) or player:GetAttribute("CutsceneSafe") == true then
		standUp(state, false)
		return false
	end
	local guard = service("GuardService")
	if
		says(service("GlassThrowService"), "IsThrown", player)
		or (guard ~= nil and type(guard._CatchRagdoll) == "table" and says(guard._CatchRagdoll, "IsDown", player))
	then
		standUp(state, false, true)
		return false
	end
	return true
end

local function faceHitter(state: Fallen)
	local character, root = state.Character, state.Root
	character:PivotTo(CFrame.lookAt(root.Position, root.Position + state.Look) * root.CFrame:ToObjectSpace(character:GetPivot()))
end

local function fly(state: Fallen, launch: Launch)
	if not launchLives(state) then
		return
	end
	launch.Flying = true
	local root, humanoid = state.Root, state.Humanoid
	local velocity = ejectVelocity(root, launch.Direction)
	hurl(state, velocity)
	faceHitter(state)
	pcall(function()
		humanoid:ChangeState(Enum.HumanoidStateType.Freefall) -- V0 : debout, ses jambes retiendraient l'élan vers le haut
	end)
	local flatVelocity = if RagdollCap then RagdollCap.Clamp(velocity) else velocity
	local attachment = Instance.new("Attachment")
	attachment.Name = LAUNCH_NAME
	local mover = Instance.new("LinearVelocity")
	mover.Name = LAUNCH_NAME
	mover.Attachment0 = attachment
	mover.RelativeTo = Enum.ActuatorRelativeTo.World
	mover.VelocityConstraintMode = Enum.VelocityConstraintMode.Plane
	mover.PrimaryTangentAxis = Vector3.new(1, 0, 0)
	mover.SecondaryTangentAxis = Vector3.new(0, 0, 1)
	mover.MaxForce = math.huge
	mover.PlaneVelocity = Vector2.new(flatVelocity.X, flatVelocity.Z)
	mover.Parent = attachment
	attachment.Parent = root
	launch.Mover = attachment
	task.delay(Bat.RagdollAirTime, function()
		launch.Mover = nil
		attachment:Destroy()
	end)
end

-- false : rien n'est fait (coupé, animation pas chargée chez la cible, déjà au sol…), l'appelant la met en ragdoll.
local function launchTarget(player: Player, root: BasePart, humanoid: Humanoid, direction: Vector3, wait: number): boolean
	local character = player.Character
	if Ragdoll == nil or character == nil or fallen[player] ~= nil or not launchReady[player] or not impactFeelOn() then
		return false
	end
	local launch: Launch = { Direction = direction, AutoRotate = nil, Flying = false, Mover = nil }
	local state: Fallen = {
		Player = player,
		Character = character,
		Root = root,
		Humanoid = humanoid,
		Joints = {},
		Collide = {},
		PlatformStand = humanoid.PlatformStand,
		Look = -direction,
		Launch = launch,
	}
	fallen[player] = state
	-- Même durée que le ragdoll : l'attente et l'arrêt sont pris sur elle, la fin ne bouge pas.
	AntiCheatService.Allow(player, Bat.RagdollTime + 0.5, "BatService (envol du coup)")
	setJump(player, humanoid, 0)
	task.delay(wait, function() -- même à 0 : BatStun est posé avant BatLaunch
		if not launchLives(state) then
			return
		end
		launch.AutoRotate = humanoid.AutoRotate
		humanoid.AutoRotate = false
		faceHitter(state)
		player:SetAttribute(LAUNCH_ATTRIBUTE, Workspace:GetServerTimeNow())
		task.delay(Bat.ImpactFeel.Stop, fly, state, launch)
	end)
	task.delay(Bat.RagdollTime, function()
		standUp(state, true)
	end)
	return true
end

-- L-800 b (Features.ShopDefenseFling, appelé par PvPService après le coup « Intruder » du propriétaire) : `player` part en
-- ragdoll dans `direction` (à plat), lancé pour parcourir `distance` studs en `airTime` s de vol sur sol plat (montée de
-- Workspace.Gravity × airTime ÷ 2) ; même ragdoll, relevé (Bat.RagdollTime) et plafond (Shared/RagdollCap) que le coup
-- libre, vitesse réduite devant un mur ou un plafond (Bat.RagdollWallMargin). false : rien de fait (ragdoll indisponible,
-- déjà au sol, pas de personnage vivant, direction nulle, valeurs pas positives). Sans yield.
function BatService.Fling(player: Player, direction: Vector3, distance: number, airTime: number): boolean
	local root, humanoid = bodyOf(player)
	local horizontal = flat(direction)
	if root == nil or humanoid == nil or horizontal.Magnitude < 1e-3 or not (distance > 0) or not (airTime > 0) then
		return false
	end
	local unit = horizontal.Unit
	return knockDown(player, root, humanoid, unit, ejectVelocity(root, unit, distance / airTime, airTime))
end

-- L'effet du coup (`who` : nom du frappeur pour la sortie de Studio). Les écouteurs sont prévenus par l'appelant. `touchAt`
-- (L-580) : heure (os.clock) où la batte touche à l'écran du frappeur ; nil (équipement, scène après le coup) : ragdoll.
local function applyHit(who: string, hitterRoot: BasePart, target: Candidate, now: number, touchAt: number?)
	local player = target.player
	-- a503 : PvP libre, plus d'immunité ; la cible hors zone safe part en ragdoll (sauf l'intrus, que PvPService
	-- sort de la boutique comme avant, et le faux passant démasqué, que DisguiseService rhabille : ApplyDescription).
	local free = freePvP()
	local push = target.usage == "Push" -- Cantin 21/12 : une poussée et rien d'autre, pas d'immunité donnée non plus
	if not free and not push then
		immuneUntil[player] = now + Bat.HitImmunity
	end
	local eject = free and target.usage ~= "Intruder" and target.usage ~= "Unmask" and not isInSafeZone(target.root.Position)
	local direction = flat(target.push or target.root.Position - hitterRoot.Position)
	if direction.Magnitude < 1e-3 then
		direction = flat(hitterRoot.CFrame.LookVector)
	end
	direction = if direction.Magnitude > 1e-3 then direction.Unit else Vector3.new(0, 0, -1)
	local payload = target.payload
	local launched = false
	-- La cible part : envolée (L-580), sinon en ragdoll (a503) ; false : ni l'un ni l'autre.
	local function throw(): boolean
		if not eject then
			return false
		end
		launched = touchAt ~= nil and launchTarget(player, target.root, target.humanoid, direction, math.max(touchAt - now, 0))
		return launched or knockDown(player, target.root, target.humanoid, direction)
	end
	if push and safeHitInPlace() then
		local from = hitterRoot.Position + hitterRoot.CFrame.RightVector * Bat.SafeHit.SwingLead - target.root.Position
		player:SetAttribute(PUSH_SIDE_ATTRIBUTE, if from:Dot(target.root.CFrame.RightVector) > 0 then "Right" else "Left")
		player:SetAttribute(PUSH_ATTRIBUTE, Workspace:GetServerTimeNow())
		log(`{who} touche {player.Name} sans le pousser (zone safe)`)
	elseif push then
		AntiCheatService.Allow(player, Bat.SafePush.Duration, "BatService (coup léger)") -- poussée du code (DEV-060)
		knockback(target.root, direction, Bat.SafePush)
		player:SetAttribute(PUSH_ATTRIBUTE, Workspace:GetServerTimeNow())
		log(`{who} pousse {player.Name} (zone safe)`)
	elseif target.usage == "Box" and payload then
		local dropId = CarryService.Drop(player, groundBelow(target.root, target.humanoid))
		if dropId then
			batDrops[dropId] = true
		end
		if not throw() then
			AntiCheatService.Allow(player, Bat.KnockbackDuration, "BatService (knockback)") -- poussée du code (DEV-060)
			knockback(target.root, direction)
		end
		stun(player, if launched then "Launch" else "Knockback")
		Net.Server.Notify:Fire(player, Bat.Messages.BoxKnockedDown, "Alert") -- avertissement, pas un refus : sans UI_Deny (L-106 point 6)
		log(`{who} frappe {player.Name} : objet {payload.Rarity} au sol ({dropId or "?"})`)
	elseif target.usage == "Free" then
		-- a503 : PvP libre, la cible ne porte rien : ragdoll et assommée, rien ne tombe (sans ragdoll possible : le
		-- recul de l'usage 2).
		if not throw() then
			AntiCheatService.Allow(player, Bat.KnockbackDuration, "BatService (knockback)") -- poussée du code (DEV-060)
			knockback(target.root, direction)
		end
		stun(player, if launched then "Launch" else "Knockback")
		log(`{who} frappe {player.Name} (PvP libre) : ragdoll`)
	elseif target.usage == "Intruder" or target.usage == "Unmask" then
		-- Rien ne tombe : PvPService le sort de la boutique (OnHit).
		stun(player, "Stun")
		log(`{who} frappe l'intrus {player.Name} dans sa boutique`)
	else
		local ground = groundBelow(target.root, target.humanoid)
		-- Cantin 11/12 (ThiefHitByAnyone) : frappé par un autre que le propriétaire (« Thief ») hors de la boutique volée, l'objet
		-- tombe au sol (PvPService le garde tenu chez la victime) ; DropStolen absent (faux CarryService) : comme avant.
		local dropStolen: any = (CarryService :: any).DropStolen
		local canDrop = dropStolen ~= nil and target.usage == "Thief" and looseThief(player)
		local dropId: string? = nil
		if canDrop then
			dropId = dropStolen(player, ground)
		end
		if dropId then
			batDrops[dropId] = true
		else
			-- Objet volé : il ne tombe pas, PvPService le rend à son présentoir (OnCarryEnded « Bat »).
			CarryService.Drop(player, ground)
		end
		throw()
		stun(player, if launched then "Launch" else "Stun")
		if dropId then
			log(`{who} frappe {player.Name} ({target.usage}) : l'objet volé tombe au sol ({dropId})`)
		else
			log(`{who} frappe {player.Name} ({target.usage}) : l'objet volé retourne chez son propriétaire`)
		end
	end
end

-- L-824 point 3 (Clément, 12/12 ; Features.BatGlassHint, ou BatGlassHintDev dans le jeu DEV, lus à chaque coup) : un coup
-- dans le vide devant la vitrine intacte d'un magasin PNJ (tag NPCStore, enfant Window ; à Balance.Hit.Range studs au plus
-- de sa boîte, devant le frappeur, comme l'outil de casse) affiche Bat.Messages.UseTool, au plus une fois toutes les
-- Bat.GlassHintInterval s par joueur. Rien d'autre : ni dégâts, ni arme changée.
local lastGlassHint: { [Player]: number } = {}
local function glassHint(player: Player, root: BasePart, now: number)
	local features = Features
	if
		features == nil
		or not (features.BatGlassHint == true or (features.BatGlassHintDev == true and ProductIds ~= nil and ProductIds.IsDev == true))
		or now - (lastGlassHint[player] or -math.huge) < Bat.GlassHintInterval
	then
		return
	end
	local origin = root.Position
	local look = Vector3.new(root.CFrame.LookVector.X, 0, root.CFrame.LookVector.Z)
	for _, store in CollectionService:GetTagged("NPCStore") do
		local window = store:FindFirstChild("Window") or store:FindFirstChild("Window", true)
		if window == nil or window:GetAttribute("Broken") == true then
			continue
		end
		local cf: CFrame, size: Vector3
		if window:IsA("BasePart") then
			cf, size = window.CFrame, window.Size
		elseif window:IsA("Model") then
			cf, size = window:GetBoundingBox()
		else
			continue
		end
		local p = cf:PointToObjectSpace(origin)
		local h = size / 2
		local closest = cf:PointToWorldSpace(Vector3.new(math.clamp(p.X, -h.X, h.X), math.clamp(p.Y, -h.Y, h.Y), math.clamp(p.Z, -h.Z, h.Z)))
		local offset = closest - origin
		local flat = Vector3.new(offset.X, 0, offset.Z)
		if offset.Magnitude <= Balance.Hit.Range and (flat.Magnitude < 0.01 or look.Magnitude < 0.01 or flat.Unit:Dot(look.Unit) >= 0) then
			lastGlassHint[player] = now
			Net.Server.Notify:Fire(player, Bat.Messages.UseTool, "Warning")
			return
		end
	end
end

-- Choisit la cible du coup de `player` et applique l'effet. `giveBack` : la recharge n'est pas consommée. `held` : coup gardé
-- (holdSwing), sans message. Rend true si rien n'est touché et qu'un joueur a été refusé pour sa seule place.
local function resolveSwing(player: Player, root: BasePart, now: number, view: any, giveBack: () -> (), held: boolean): boolean
	local hitterSafe = isInSafeZone(root.Position)
	local best: Candidate? = nil
	local refusals: { string } = {} -- joueurs à portée refusés, pour la sortie
	local shieldRefused = false
	local freeShieldRefused = false -- a503
	local duelRefused = false -- L-1036
	for _, other in Players:GetPlayers() do
		if other == player then
			continue
		end
		local candidate, reason = candidateFor(player, root, hitterSafe, other, now, nil, nil, view, true)
		if candidate then
			local current = best
			if
				current == nil
				or rankOf(candidate.usage) > rankOf(current.usage)
				or (rankOf(candidate.usage) == rankOf(current.usage) and candidate.distance < current.distance)
			then
				best = candidate
			end
		else
			duelRefused = duelRefused or reason == DUEL_REFUSAL
			local otherRoot = bodyOf(other)
			if otherRoot and (otherRoot.Position - root.Position).Magnitude <= Bat.Range * REFUSAL_LOG_RANGE then
				table.insert(refusals, `{other.Name} : {reason}`)
				shieldRefused = shieldRefused or reason == SHIELD_REFUSAL
				freeShieldRefused = freeShieldRefused or reason == SHIELD_REFUSAL_FREE
			end
		end
	end
	local target = best
	if target == nil then
		if #refusals > 0 and not held then
			log(`{player.Name} frappe dans le vide ({table.concat(refusals, " ; ")})`)
		end
		if duelRefused then
			giveBack() -- L-1036 : la recharge n'est pas consommée
			return false
		end
		if held then
			return view.Missed
		end
		if (shieldRefused or freeShieldRefused) and now - (lastShieldNotice[player] or -math.huge) >= SHIELD_NOTICE_INTERVAL then
			lastShieldNotice[player] = now
			Net.Server.Notify:Fire(player, if shieldRefused then Bat.Messages.TargetShielded else Bat.Messages.TargetShieldedFree, "Info")
		elseif not (shieldRefused or freeShieldRefused) then
			glassHint(player, root, now) -- L-824
		end
		return view ~= nil and view.Missed
	end
	if held and not AntiCheatService.Verify(player) then
		return false -- téléporté pendant l'attente
	end
	local sceneOk, scene = pcall(BatService.SceneAfterHit, player, target.player, target.usage, target.payload) -- L-982
	applyHit(player.Name, root, target, now, if sceneOk and scene ~= nil then nil else contactAt[player])
	if target.usage == "Push" then
		return false -- Cantin 21/12 : ni défense, ni démasquage, ni statistique
	end
	for _, listener in table.clone(hitListeners) do
		task.spawn(listener, player, target.player, target.usage, target.payload, target.glass)
	end
	if not sceneOk then
		warn(`[BatService] SceneAfterHit : {scene}`)
	elseif scene ~= nil then
		task.spawn(scene)
	end
	return false
end

-- Un coup gardé reste-t-il permis ? Non si le frappeur a rangé sa batte, porte quelque chose, est retenu, attrapé, projeté, assommé
-- ou protégé (ouverture d'un colis, scène) depuis son clic.
local function canStillSwing(player: Player): boolean
	return ToolService.IsHoldingBat(player)
		and not CarryService.IsCarrying(player)
		and not BatService.IsHeld(player)
		and busyReason(player, true, false) == nil
		and not RevealState.IsProtected(player)
end

-- BatSeenHit : le coup `view` reçu à `now` n'a touché personne là où le chemin du frappeur le menait ; sa vraie place au moment du
-- clic arrive au serveur Rewind.UpSeconds plus tard (± SeenHit.UpSlack) : le coup est rejugé sur elle, contre la même image.
local function holdSwing(player: Player, root: BasePart, now: number, view: any, giveBack: () -> ())
	local first, last = Bat.Rewind.UpSeconds - Bat.SeenHit.UpSlack, Bat.Rewind.UpSeconds + Bat.SeenHit.UpSlack
	local waited = 0
	while waited < last do
		task.wait()
		waited = os.clock() - now
		if lastSwingAt[player] ~= now or bodyOf(player) ~= root or not canStillSwing(player) then
			return
		end
		if waited >= first and not resolveSwing(player, root, os.clock(), BatRewind.Later(view, root, waited), giveBack, true) then
			return
		end
	end
end

-- L-580 : heure du contact à l'écran du frappeur, pour un coup reçu à `now`. `atClick` vient du client : au pire, l'image de la cible
-- part ImpactFeel.ContactSeconds plus tard ou plus tôt.
local function contactTime(player: Player, now: number, atClick: boolean?): number
	if atClick ~= true then
		return now
	end
	local ok, ping = pcall(function(): number
		return player:GetNetworkPing()
	end)
	return now + math.max(Bat.ImpactFeel.ContactSeconds - (if ok and type(ping) == "number" and ping > 0 then ping else 0), 0)
end

local function onSwingBat(player: Player, atClick: boolean?)
	local now = os.clock()
	local rewind = BatRewind ~= nil and BatRewind.On() == true
	local early: boolean
	if rewind then
		local slack = if BatRewind.Wide() then Bat.SeenHit.CooldownSlack else Bat.Rewind.CooldownSlack
		early = now + slack < (nextSwingAt[player] or -math.huge)
	else
		early = now - (lastSwingAt[player] or -math.huge) + COOLDOWN_TOLERANCE < Bat.Cooldown
	end
	if early then
		refuse(player, "SwingBat refusé : recharge")
		return
	end
	local root, humanoid = bodyOf(player)
	if root == nil or humanoid == nil then
		return
	end
	if not AntiCheatService.Verify(player) then
		refuse(player, "SwingBat refusé : déplacement sanctionné par l'anti-triche (audit 9.8)")
		return -- téléporté juste avant le coup : vu avant d'agir, pas 0,25 s après
	end
	if not ToolService.IsHoldingBat(player) then
		refuse(player, "SwingBat refusé : batte pas en main")
		return
	end
	if CarryService.IsCarrying(player) then
		refuse(player, "SwingBat refusé : porte quelque chose")
		return
	end
	if stunTokens[player] ~= nil then
		refuse(player, "SwingBat refusé : étourdi")
		return
	end
	if BatService.IsHeld(player) then
		refuse(player, "SwingBat refusé : retenu par un équipement")
		return
	end
	local lastBefore, nextBefore = lastSwingAt[player], nextSwingAt[player]
	lastSwingAt[player] = now
	nextSwingAt[player] = math.max(now, nextSwingAt[player] or -math.huge) + Bat.Cooldown
	local function giveBack()
		lastSwingAt[player], nextSwingAt[player] = lastBefore, nextBefore
	end

	local view: any = if rewind then BatRewind.ViewOf(player, root, now, rayParams()) else nil
	contactAt[player] = contactTime(player, now, atClick)
	if resolveSwing(player, root, now, view, giveBack, false) and rewind and BatRewind.Wide() then
		holdSwing(player, root, now, view, giveBack)
	end
end

-- Vague 37 : coup du bot (voir l'en-tête). Sans yield.
function BatService.BotSwing(plot: Model, root: BasePart, target: Player, bounds: BasePart?): (boolean, string)
	local now = os.clock()
	if not root:IsDescendantOf(Workspace) or target.Parent ~= Players then
		return false, "bot ou cible absents"
	end
	local candidate, reason = candidateFor(nil, root, false, target, now, bounds, plot)
	if candidate == nil then
		log(`le bot de {plot.Name} frappe dans le vide ({target.Name} : {reason})`)
		return false, reason
	end
	applyHit(`le bot de {plot.Name}`, root, candidate, now, now)
	for _, listener in table.clone(botHitListeners) do
		task.spawn(listener, plot, target, candidate.usage, candidate.payload)
	end
	return true, candidate.usage
end

-- Colis tombé au sol ---------------------------------------------------------------------------------

-- Tolérance de portée pendant un maintien (Cantin, 2026-11-14 ; même règle que StoreHeistService, « Portée ») :
-- min(WalkSpeed × (ping + ReachLatencyPad), plafond) studs,
-- plafond = max(ReachToleranceMin, WalkSpeed × ReachToleranceSeconds), WalkSpeed et ping lus sur le serveur.
local function reachPad(player: Player, humanoid: Humanoid?): number
	-- Lectures protégées (comme pingOf d'AntiCheatService) : les faux Roblox des bancs n'ont pas toujours ces membres.
	local okPing, ping = pcall(function(): number
		return player:GetNetworkPing()
	end)
	local okSpeed, walkSpeed = pcall(function(): number
		return if humanoid then humanoid.WalkSpeed else 0
	end)
	local latency = (if okPing and type(ping) == "number" and ping > 0 then ping else 0) + Balance.Heist.ReachLatencyPad
	local speed = if okSpeed and type(walkSpeed) == "number" and walkSpeed > 0 then walkSpeed else 0
	-- Plafond qui suit la vitesse (Cantin, 2026-11-14) : max(ReachToleranceMin, WalkSpeed × ReachToleranceSeconds).
	local cap = math.max(Balance.Heist.ReachToleranceMin, speed * Balance.Heist.ReachToleranceSeconds)
	return math.min(speed * latency, cap)
end

-- Raison du refus d'une prise du colis `dropId` par `player`, ou nil si elle est permise maintenant.
-- `lenient` : début du maintien ou revérification (tolérance reachPad), sinon strict (fin du maintien).
local function grabRefusal(player: Player, dropId: string, lenient: boolean): string?
	local payload, position = CarryService.GetDrop(dropId)
	if payload == nil or position == nil then
		return "objet plus au sol"
	end
	if CarryService.IsCarrying(player) then
		return "mains pleines"
	end
	local root, humanoid = bodyOf(player)
	if root == nil then
		return "pas de personnage vivant"
	end
	if stunTokens[player] ~= nil then
		return "étourdi"
	end
	if BatService.IsHeld(player) then
		return "retenu par un équipement"
	end
	if isInSafeZone(root.Position) and not (RobRules ~= nil and RobRules.StolenGrabAnywhere(payload) == true) then
		return "en zone safe" -- Cantin 11/12 (ThiefHitByAnyone) : sauf l'objet volé à un joueur, tombé d'un coup
	end
	local distance = (root.Position - position).Magnitude
	if HugeItems ~= nil then
		local from = root.Position
		local ok, d = pcall(function(): number
			local cf, size = (CarryService :: any).GetDropBox(dropId) -- absent (faux CarryService d'un banc) : erreur, pied
			return HugeItems.GrabDistance(from, position, cf, size)
		end)
		if ok and type(d) == "number" and d == d then
			distance = d
		end
	end
	if distance > Bat.DroppedGrabMaxDistance + (if lenient then reachPad(player, humanoid) else 0) then
		return `trop loin ({math.round(distance * 10) / 10} studs)`
	end
	return nil
end

local function grant(player: Player, dropId: string)
	-- Cantin 11/12 (ThiefHitByAnyone) : le propriétaire qui ramasse son objet volé au sol le renvoie sur son présentoir (PvPService).
	local rules = RobRules
	if rules ~= nil and rules.StolenGrabAnywhere((CarryService.GetDrop(dropId))) == true then
		local ok, recovered = pcall(rules.Recover, player, dropId)
		if ok and recovered == true then
			batDrops[dropId] = nil
			log(`{player.Name} reprend son objet volé {dropId} : il retourne sur son présentoir`)
			return
		end
	end
	if not CarryService.PickUpDrop(player, dropId) then
		refuse(player, `GrabDropped sur « {dropId} » refusé : CarryService a refusé le ramassage`)
		return
	end
	batDrops[dropId] = nil
	log(`{player.Name} ramasse l'objet tombé {dropId}`)
end

-- GrabDropped(dropId, phase) : début, fin ou annulation du maintien (sans phase : refusé, comme GrabItem).
local function onGrabDropped(player: Player, dropId: string, phase: string?)
	-- L-112 : l'objet lâché par un joueur attrapé (CarryService.Fail « Caught ») se ramasse comme un colis
	-- tombé d'un coup de batte, par les mêmes règles.
	if not batDrops[dropId] and not CarryService.IsFallenDrop(dropId) then
		return -- pas un colis tombé des mains d'un porteur : laissé au service qui l'a posé (camion)
	end
	if phase == nil or not HOLD_PHASES[phase] then
		refuse(player, `GrabDropped sur « {dropId} » refusé : étape de maintien absente ou inconnue « {phase or "aucune"} »`)
		return
	end
	local hold = holds[player]
	if phase == "Cancel" then -- a265 : relâché avant la fin, maintien vidé tout de suite
		if hold and hold.DropId == dropId then
			holds[player] = nil
		end
		return
	end
	if not AntiCheatService.Verify(player) then
		refuse(player, `GrabDropped sur « {dropId} » refusé : déplacement sanctionné par l'anti-triche (audit 9.8)`)
		return
	end
	-- Portée souple au début du maintien, stricte à la fin (règle de StoreHeistService, « Portée »).
	local starting = phase == "Begin" and Bat.DroppedGrabTime > 0
	local reason = grabRefusal(player, dropId, starting)
	if reason then
		if hold and hold.DropId == dropId then
			holds[player] = nil
		end
		refuse(player, `GrabDropped sur « {dropId} » refusé : {reason}`)
		return
	end
	-- Décision du 14/12 (Features.CarryNeverLost, CarryService.NeverLost) : inventaire plein, l'objet ne se ramasse pas, au
	-- début comme à la fin du maintien ; il reste au sol. Sauf le propriétaire qui reprend son objet volé (il retourne sur
	-- son présentoir, pas dans l'inventaire). Absent (faux CarryService d'un banc) : comme avant.
	local neverLost = (CarryService :: any).NeverLost
	if neverLost ~= nil then
		local dropped: any = CarryService.GetDrop(dropId)
		local own = type(dropped) == "table" and dropped.Kind == "PlayerItem" and dropped.VictimUserId == player.UserId
		if not own and neverLost.Refuse(player) then
			if hold and hold.DropId == dropId then
				holds[player] = nil
			end
			refuse(player, `GrabDropped sur « {dropId} » refusé : inventaire plein (CarryNeverLost)`)
			return
		end
	end
	local now = os.clock()
	-- a265 : un "Begin" n'est jamais une fin, il rouvre le maintien à zéro (plus bas).
	if phase ~= "Begin" and hold and hold.DropId == dropId then
		local elapsed = now - hold.StartedAt
		if elapsed + GRAB_TIME_TOLERANCE >= Bat.DroppedGrabTime then
			holds[player] = nil
			grant(player, dropId)
		else
			-- Comme a263 (StoreHeistService) : maintien vidé, sinon un nouvel « End » passait sans nouvel appui.
			holds[player] = nil
			refuse(player, `GrabDropped sur « {dropId} » refusé : maintien trop court ({math.round(elapsed * 100) / 100} s sur {Bat.DroppedGrabTime} s)`)
		end
		return
	end
	if Bat.DroppedGrabTime <= 0 then
		holds[player] = nil
		grant(player, dropId)
		return
	end
	if phase == "End" then
		-- a265 : fin sans début ouvert sur ce colis (relâché, puis maintien vidé ou expiré) : rien n'est donné.
		refuse(player, `GrabDropped sur « {dropId} » refusé : fin de maintien sans début ouvert`)
		return
	end
	holds[player] = { DropId = dropId, StartedAt = now }
end

local function onDropExpired(dropId: string, _payload: any, _position: Vector3)
	if batDrops[dropId] then
		batDrops[dropId] = nil
		log(`objet tombé {dropId} jamais ramassé : retiré du sol (StoreHeistService le renvoie sur son rayon)`)
	end
end

local function step()
	local now = os.clock()
	for player, hold in holds do
		if now - hold.StartedAt > Bat.DroppedGrabTime + HOLD_EXPIRY or grabRefusal(player, hold.DropId, true) ~= nil then
			holds[player] = nil
		end
	end
	-- a503 : au sol, puis mort, parti ou personnage changé avant le relevé : tout est rendu tout de suite.
	for player, state in table.clone(fallen) do
		if state.Character.Parent == nil or state.Humanoid.Health <= 0 or player.Character ~= state.Character then
			standUp(state, false)
		elseif state.Launch then
			launchLives(state) -- L-580 : scène ou autre ragdoll pendant l'envol
		end
	end
	for dropId in batDrops do
		if CarryService.GetDrop(dropId) == nil then
			batDrops[dropId] = nil -- ramassé ou retiré ailleurs
		end
	end
end

BatService._Gear = { Candidate = candidateFor, Apply = applyHit, Listeners = hitListeners, InSafeZone = isInSafeZone, RayParams = rayParams } -- Cantin 21/12 : GearService (équipements) suit les règles et l'effet de la batte

-- Démarrage --------------------------------------------------------------------------------------

function BatService.Init()
	Net.Server.SwingBat:Connect(onSwingBat)
	Net.Server.GrabDropped:Connect(onGrabDropped)
	pcall(function() -- L-580 ; remote absent (faux Net d'un banc) : ragdoll, comme avant
		Net.Server.BatLaunchReady:Connect(function(player: Player)
			launchReady[player] = true
		end)
	end)
	CarryService.OnDropExpired(onDropExpired)
	if BatRewind then
		RunService.Heartbeat:Connect(function()
			BatRewind.Record(os.clock())
		end)
	end
	Players.PlayerRemoving:Connect(function(player: Player)
		lastSwingAt[player] = nil
		nextSwingAt[player] = nil
		if BatRewind then
			BatRewind.Forget(player)
		end
		immuneUntil[player] = nil
		stunTokens[player] = nil
		launchReady[player] = nil
		contactAt[player] = nil
		holds[player] = nil
		lastRefusal[player] = nil
		lastShieldNotice[player] = nil
		lastGlassHint[player] = nil
		local state = fallen[player]
		if state then
			standUp(state, false) -- a503
		end
	end)
end

function BatService.Start()
	print(
		`[BatService] batte : portée {Bat.Range} studs, recharge {Bat.Cooldown} s, étourdissement {Bat.StunDuration} s, objet au sol {Bat.DroppedLifetime} s`
	)
	while true do
		task.wait(TICK)
		xpcall(step, function(err: any)
			warn(`[BatService] tick : {err}\n{debug.traceback()}`)
		end)
	end
end

return BatService
