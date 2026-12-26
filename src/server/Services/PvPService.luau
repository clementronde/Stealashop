--!strict
-- PvPService (DEV-041, DEV-044, fin de DEV-040) : vol entre joueurs et règles anti-frustration
-- (Partie 1, sections 6, 6.1, 6.2, 6.4, 9.3, 9.4, 9.6 et 14.3 ; boutique du hub, liaison L-050).
--
-- Une boutique = un Model taggé PlayerPlot (PlotService), avec sa porte à casser `PlotDoor/Window`
-- (la vitrine « Plot_<PlotIndex> » de WindowService ; L-163 : elle se casse en PvP.DoorHits coups, le même
-- nombre pour tous, plus Reinforced Door de l'arbre ; porte du bot joueur : PvP.DoorHits ; verrou : SkillTreeService ;
-- réparation après PvP.DoorRepairDelay s sans coup, au taux de Door Repair : a467), son volume `Bounds`, sa
-- `DepositZone` et ses `DisplaySlot_01` à `_20`.
--
-- Le vol, dans l'ordre (6.1) :
--   1. Repérage : panneau côté client (PvPController), rien ici. Ce service publie sur la parcelle
--      ce que le panneau ne peut pas deviner (attributs plus bas).
--   2. Frappe : WindowService.CanBeHit est remplacé ici (l'ancienne fonction sert toujours pour les
--      autres vitrines). Décision de Cantin (2026-11-12) : plus aucune protection des boutiques, tout le
--      monde peut voler tout le monde. Un coup sur la porte d'un joueur n'est refusé que pendant
--      l'interdiction de PvP.KickRobCooldown s du frappeur sur CETTE boutique (« Défense par le
--      propriétaire », plus bas) ; il reçoit alors un Notify (au plus un par NOTICE_INTERVAL s).
--      Quand la porte casse, la victime est prévenue (« l'alarme de base », Notify Warning), et l'alerte
--      d'intrusion part (voir « Alerte d'intrusion », plus bas).
--   3. Casse (WindowService.OnBroken, Kind « Plot ») : la boutique s'ouvre au vol jusqu'à la reconstruction
--      de sa porte. Vague 33 (Cantin, 2026-11-13) : plus aucun chrono chez un joueur (ni HeistTimer, ni
--      StealEndsAt) : le voleur a tout le temps qu'il lui faut. La porte ne se reconstruit pas tant qu'un
--      non-propriétaire est dans le volume Bounds (point d'attente WindowService.AddRebuildGate, sans limite
--      pour une boutique), puis comme avant (PvP.StealDuration + Balance.Window.RebuildDelay s après la casse
--      au plus tôt). Les magasins PNJ ne changent pas. Prise par StealItem(plotIndex, slotIndex), en deux
--      appels comme GrabItem : le premier ouvre un maintien (heure serveur), le second n'est accepté
--      qu'après PvP.StealGrabTime − GRAB_TIME_TOLERANCE s ; le maintien est revérifié 10 fois par
--      seconde et expire GrabTime + HOLD_EXPIRY s après son début. a265 (vague 79) : étape du maintien en dernier argument
--      (phase "Begin" | "End" | "Cancel", comme GrabItem, voir l'en-tête de StoreHeistService) : un "Begin" rouvre
--      toujours le maintien à zéro, un "End" ne conclut qu'un maintien ouvert, un "Cancel" le vide ; sans phase,
--      refusé. Le serveur vérifie : boutique
--      ouverte, pas la sienne, les deux profils chargés, mains vides (un objet à la fois), pas
--      d'interdiction sur cette boutique (voir 2), le voleur a une boutique et de la place (DisplayService.HasRoom), il est
--      vivant, dans Bounds de la boutique et à PvP.StealMaxDistance (8 studs) au plus du présentoir,
--      l'objet est exposé sur ce présentoir (ni colis des établis, ni objet déjà tenu).
--   4. Fuite : DisplayService.Hold vide le présentoir (le profil de la victime ne change pas), puis
--      CarryService.StartCarry(voleur, PlayerItemPayload) : l'objet flotte au-dessus de sa tête avec
--      son halo, BB_Carry et un contour rouge, vitesse fixe (CarryService). TheftAlert(true,
--      voleur, itemId) et un Notify à la victime (UI_TheftAlert et Adrénaline : DEV-042).
--   5. Réussite : le voleur entre dans la DepositZone de SA boutique (contrôlé 10 fois par seconde :
--      emprise au sol de la DepositZone, et dans le volume Bounds de sa boutique ; Cantin 11/12, sous
--      Features.DepositInsideOnly / …Dev : et devant son mur du fond posé, PvP/DepositInside).
--      Transfert (voir « Transfert sûr ») : l'objet est à lui tout de suite, Source = "PvP", avec sa
--      zone et sa mutation (DEV-131 : même revenu, même nom, même taille chez le voleur), sur un
--      présentoir libre (DisplayService.PlaceAuto, le plus proche de lui) sinon dans son inventaire,
--      et il rapporte aussitôt. Vague 44 (a152, Config/HeldItem.DepositToHand = true, Cantin : « oui en main ») :
--      plus de présentoir, il va dans sa main s'il a les mains libres (HeldItemService.Give), sinon dans
--      son inventaire (barre du bas) ; il faut alors de la place dans l'inventaire, dès la prise (FullInventory).
--      L'objet sous antivol volé au sol va toujours dans l'inventaire (sa pose au sol passe par le mode pose).
--      Puis Lifetime.Steals + 1 pour le voleur, TheftAlert(false), un Notify à chacun, et une sauvegarde des deux profils (plus d'immunité pour la victime).
--   6. Échec : coup de batte (CarryService.Fail(voleur, "Bat"), DEV-043), mort, départ ou personnage
--      retiré du voleur, départ de la victime (Fail « VictimLeft »), anomalie (ReportAnomaly), plus de
--      place au dépôt (« NoRoom »), ou toute autre fin de portage : l'objet revient sur son présentoir
--      d'origine (DisplayService.Release). Rien à défaire : le profil n'a jamais changé.
--      Cantin 11/12 (Features.ThiefHitByAnyone / …Dev) : frappé hors de la boutique volée par un autre que le
--      propriétaire, partout, l'objet tombe au sol et se reprend : voir « Voleur frappé par tous », plus bas.
--
-- Transfert sûr (6.4, 9.6, 14.3) : l'objet ne change de propriétaire qu'au dépôt, et dans une seule
-- exécution serveur, sans yield : vérification (les deux joueurs présents et pas en train de partir,
-- leurs deux profils actifs dans DataService, l'objet toujours dans Items de la victime avec le même
-- ItemId, absent de chez le voleur, toujours tenu, le portage est bien celui de ce vol), puis
-- DisplayService.TakeHeld (présentoir de la victime), retrait de Items de la victime, ajout à Items
-- du voleur (même uid), PlaceAuto, CarryService.Consume. Roblox n'exécute qu'un fil à la fois : un
-- départ (PlayerRemoving, libération du profil) passe soit avant le dépôt (vérification ratée : le
-- vol échoue, l'objet n'a jamais quitté le profil de la victime), soit après (les deux profils sont
-- déjà à jour et chacun se sauvegarde avec son état). Jamais deux exemplaires, jamais aucun.
-- Sauvegarde : DataService.Save de la victime, puis du voleur, tout de suite (au lieu de la sauvegarde
-- automatique, jusqu'à 5 min plus tard). Seul un arrêt brutal du serveur pendant ces deux écritures
-- pourrait encore laisser un doublon ou une perte (deux clés DataStore, aucune transaction possible) ;
-- l'uid reste le même chez le voleur : un doublon se repère.
-- Cantin 09/12 (Features.StealSaveVictimFirst / …Dev, PvP/VictimFirst) : la victime écrite et confirmée avant le
-- voleur, dans une file à part ; un arrêt brutal ne laisse plus qu'une perte pour le voleur (hors sauvegarde
-- automatique du voleur pendant l'attente).
-- Contrôle du dépôt (9.6, V0 proposé, absent du doc) : la distance de la prise au dépôt, à l'horizontale, ne
-- peut pas dépasser ce qu'un porteur parcourt dans ce temps, poussé compris (le voleur porte à vitesse fixe,
-- 2026-11-13 : Balance.Carry.StolenItemWalkSpeed × AntiCheat.CarrierPushFactor, plus ESCAPE_MARGIN s ;
-- avant l'audit du 2026-11-14 : Balance.Stats.MaxWalkSpeed × SpeedTolerance, qu'un complice rapide collé
-- au voleur ouvrait) : sinon CarryService.ReportAnomaly, l'objet revient. Un joueur lent ou qui rame n'est
-- jamais pris.
-- Avant lui, AntiCheatService.Verify(voleur, From, StartedAt) (DEV-060) contrôle tout de suite son
-- dernier déplacement (téléport) et le trajet depuis la prise à sa vitesse réelle (speed hack) :
-- sanctionné, le portage échoue et l'objet revient. Le contrôle du dépôt reste un filet : il marche
-- aussi en Studio sans AntiCheatStrict et quand Features.AntiCheat = false.
--
-- Protections (6.4, décision de Cantin du 2026-11-12) : plus de bouclier débutant sur la boutique, plus
-- d'immunité après un vol subi, plus d'anti-racket. Restent : 3 s d'immunité aux coups de batte
-- (DEV-043, BatService) ; l'argent n'est jamais volé (ni Cash ni la caisse ne sont lus ou
-- écrits ici) ; transfert sûr. Le bouclier débutant ne protège plus que le colis PNJ porté (BatService).
-- L-824 (Clément, 12/12 ; Features.TutorialSafe / …Dev) : la boutique d'un joueur dans son tuto (TutorialService.IsActive)
-- ne se braque pas : coups sur sa porte (canBeHit) et prises au présentoir ou au sol (shopRefusal) refusés, Notify
-- « This player is still in the tutorial! » au voleur (au plus un par NOTICE_INTERVAL s). Le bot n'est jamais concerné.
-- Cantin 18/12 (Features.ShopHiddenWhileLoading / …Dev, Services/PvP/LoadingShield) : la boutique d'un joueur qui charge
-- encore ne se braque pas non plus (mêmes deux points, Notify « This player is still loading! ») et ses objets exposés
-- restent hors de la map (DisplayService.SetHidden). Protection posée à l'arrivée. Au remote LoadingFinished de l'écran de
-- chargement (une fois, pas trop tôt), tout réapparaît pour tout le monde en même temps, et la boutique devient volable
-- PvP.LoadingShield.AfterSeconds s après. Sans ce signal, délais de Config/PvP.LoadingShield ; tout de suite quand le joueur
-- frappe une vitre, tente une prise ou sort de sa boutique (vu dedans, puis dehors).
--
-- Défense par le propriétaire (Cantin, 2026-11-12) : BatService.IsIntruder est remplacé ici : le
-- propriétaire frappe à la batte tout autre joueur qui est dans le volume Bounds de SA boutique, même
-- mains vides et en zone safe (mêmes portée, angle, mur et immunité de 3 s que les autres coups). Sur un
-- coup du propriétaire (BatService.OnHit, usage « Intruder », ou « Defend » : son voleur avec son objet),
-- la cible :
--   - est sortie devant la porte (PlotService.PutOutside) si elle est dans Bounds ; l'objet qu'elle lui
--     volait est déjà revenu sur son présentoir (Fail « Bat ») ;
--   - ne peut plus voler cette boutique-là pendant PvP.KickRobCooldown (60) s : coups sur sa porte et
--     StealItem refusés (Notify au plus un par NOTICE_INTERVAL s), et ressortie 10 fois par seconde si
--     elle revient dans Bounds, même porte cassée. Les autres boutiques et les magasins PNJ restent
--     ouverts pour elle ;
--   - vague 43 (Cantin, 2026-11-14) : sortie alors que la porte est cassée, la porte (PlotDoor/Window) se
--     reconstruit tout de suite à ses PV max (WindowService.Rebuild, donc OnRebuilt : la fenêtre de vol se
--     ferme comme avant) dès qu'il ne reste plus aucun intrus dans Bounds (même règle que le point d'attente
--     de la reconstruction) ; s'il en reste un, elle attend qu'il soit sorti ou éjecté (revu 10 fois par
--     seconde). Un voleur déjà dehors avec un objet n'est plus un intrus : la porte ne l'attend pas. Décision
--     de Cantin (2026-11-14) : frappé alors qu'il est déjà dehors, la porte se répare aussi, par la même règle.
-- Vague 37 (a124, L-117 point 7) : le bot défend aussi sa boutique (BotService) ; son coup réussi
-- (BatService.OnBotHit, « Intruder » ou « Defend ») a le même effet sur la cible, sans retour au propriétaire.
-- Vague 55 (a177, Cantin, 2026-11-15) : celui qui casse la porte (WindowService.IsBreaking : un coup compté il y a au
-- plus PvP.BreakerMemory s, encore devant la vitre, porte pas encore cassée) est aussi un intrus pour le propriétaire
-- (IsIntruder) et pour le bot (BatService.IsBotIntruder) : même chemin (kickOut), même interdiction, message
-- BreakerHit. La porte fait comme pour l'intrus (kickOut ne refait qu'une porte cassée) : elle garde ses coups reçus
-- et se répare comme d'habitude (PvP.DoorRepairDelay s sans coup).
-- L-605 (Clément, 03/12 ; Features.ShopDefenseMark / …Dev) : qui frappe la porte d'un vrai joueur est marqué (contour
-- rouge à travers les murs chez le propriétaire, batte du propriétaire partout) et l'interdiction dure
-- PvP.DefenseKickCooldown (30) s au lieu de 60 : voir « Marquage du casseur », plus bas.
-- L-1051 (Clément, 25/12 ; Features.StealFirstCome / …Dev, relu à chaque prise) : une prise commencée avant le verrou va au bout,
-- et un même objet visé par plusieurs voleurs va au premier qui a commencé : voir « Premier commencé, premier servi », plus bas.
-- L-1044 (Clément, 24/12 ; Features.HitThroughOwnGlass / …Dev, Services/PvP/OwnGlass) : resté dans sa boutique, le propriétaire
-- frappe aussi à travers sa propre vitre celui qui la casse ou qui y est marqué (BatService.GlassPass, branché dans Init) ;
-- personne d'autre, aucune autre vitre, aucun mur. La vitre ne prend rien. Frappé ainsi, il est dehors : jamais projeté à
-- travers une vitre (kickOut), seulement vers l'extérieur de la parcelle.
-- Un joueur mort dans le volume Bounds d'une boutique qui n'est pas la sienne (joueur ou bot) prend la
-- même interdiction sur cette boutique (pièges de l'arbre à venir compris). Interdictions oubliées au
-- départ du joueur, et celles d'une boutique quand son propriétaire part (OnPlotReleased).
-- require protégé de BatService (bancs sans lui) : sans lui, pas de défense par le propriétaire.
-- Vague 54 (a176, Cantin, 2026-11-15 : « ce n'est pas censé exister ») : plus de coffre-fort ; tout objet
-- exposé se vole, celui qui rapporte le plus compris, chez un joueur comme chez le bot.
--
-- Boutique du hub (L-050), sortie par le serveur devant la porte (PlotService.PutOutside), avec ce
-- qu'il porte :
--   - 10 fois par seconde : un non-propriétaire dans Bounds d'une boutique dont la porte n'est pas
--     cassée et dont la fenêtre de vol est fermée (rien n'y entre sans casser la porte ; boutique
--     libre comprise, où il serait enfermé), et, porte cassée ou non, un joueur interdit de voler
--     cette boutique (voir plus haut). Un joueur qui part (profil libéré) n'est pas déplacé. a468 (Cantin,
--     25/11) : la première sortie (porte intacte) est coupée par Features.NoIntactDoorEject / …Dev, sauf
--     pour qui est vraiment dans les murs quand Features.ShopInsideBackWall / …Dev est allumé (Shared/ShopInside) ;
--   - à la reconstruction de la porte (WindowService.OnRebuilt) : tout non-propriétaire encore
--     dedans (le point d'attente fait qu'il n'y a d'habitude plus personne ; une reconstruction forcée,
--     WindowService.Rebuild ou départ du propriétaire, sort même un voleur chargé) ; la fenêtre de vol se ferme.
-- Le passage du propriétaire reste côté client (PlotDoorController).
-- Cantin 11/12 (Features.ShopGlassExitThrough / …Dev) : ces deux sorties ne téléportent plus (sauf boutique verrouillée) ;
-- le non-propriétaire resté dedans porte intacte sort à pied à travers la vitre (Shared/ShopGlassExit,
-- ShopGlassExitController). La sortie du joueur interdit ne change pas.
-- Cantin 12/12 (Features.ShopGlassRebuildWithInside / …Dev) : la porte cassée d'un vrai joueur se reconstruit à son heure
-- même avec un intrus dedans (le point d'attente ne compte plus les intrus, voir rebuildGate) ; il n'est pas sorti, il
-- sort à pied à travers la vitre ; la fenêtre de vol reste ouverte POUR LUI (Shop.Sealed, Shop.Inside : prise au présentoir
-- ou au sol, sortie avec l'objet, dépôt) tant qu'il reste dans Bounds (sealedStep : sorti, il perd son droit). De dehors,
-- il faut recasser la porte (nouvelle casse = nouvelle fenêtre pour tous). Seulement quand la vitre se traverse pour cette boutique (ShopGlassExit.LetsWalkOut).
-- Cantin 17/12 (mini-jeu du verrou, Features.LockTrapGame / …Dev, accroche KeepsInside) : le verrou ne ferme plus la fenêtre de
-- vol pour l'intrus qu'il retient dedans : porte refaite par le verrou (onRebuilt) ou boutique déjà « Sealed » au verrou
-- (sealedStep), il reste dans Shop.Inside et garde ses actions (prise au présentoir ou au sol, portage, sortie par une vitre
-- avec l'objet, dépôt) tant qu'il est dedans ; de dehors, personne n'entre ni ne vole (Sealed). Coupé : comme avant.
--
-- Alerte d'intrusion (vague 33, Cantin, 2026-11-13) : la victime est prévenue dès qu'on casse sa porte
-- ou qu'on entre chez elle pour voler, plus seulement à la prise d'un objet. Intrus d'une boutique dont
-- la porte est cassée (fenêtre de vol ouverte) : tout non-propriétaire présent, profil chargé, vivant,
-- sans interdiction sur cette boutique, qui est dans son volume Bounds ; celui qui a cassé la porte compte
-- aussi tant qu'il est à PvP.ScoutDistance studs ou moins de Bounds (il est à la porte). Un intrus qui porte
-- déjà un objet volé à cette victime n'est pas compté ici (son alerte avec l'objet passe avant). Revu 10 fois
-- par seconde : un intrus nouveau = TheftAlert(true, intrus, nil) à la victime (bannière « BOB IS STEALING
-- YOUR SHOP! », sirène, flèche, surbrillance, batte en main ; TheftAlertController) ; un intrus parti =
-- TheftAlert(false) puis réannonce des intrus restants, puis des vols en cours (du plus ancien au plus
-- récent). TheftAlertService réannonce aussi les intrus (GetIntruders) après la fin d'un vol. Jamais pour
-- la boutique du bot. L'Adrénaline reste aux vols (objet pris).
--
-- Posé par ce service sur la parcelle, lu par PvPController (aucun nom du contrat) :
--   StealOpen (booléen, nil fermé ; plus de StealEndsAt depuis la vague 33).
-- Posé sur le Player interdit de voler une boutique (lu par PvPController, son panneau) :
--   RobCooldown_<PlotIndex> (heure serveur de la fin de l'interdiction), retiré à la fin.
--   ShopMark_<PlotIndex> (L-605 : heure serveur de la fin de sa marque sur cette boutique ; lu par ShopMarkController).
--
-- Remote StealItem(plotIndex, slotIndex) (Net/Definitions, ajout de la vague 10 au tableau 9.4).
--
-- Objet sous antivol au sol (vague 31, L-112 ; UnboxService) : pendant son antivol, un
-- objet posé au sol d'une boutique est volable. Remote StealFloorItem(plotIndex, itemUid), deux appels comme
-- StealItem, mêmes règles (boutique ouverte au vol, mains vides, interdiction, dans Bounds, à
-- PvP.StealMaxDistance de l'objet, maintien PvP.StealGrabTime), plus : un vrai joueur (le bot n'en a pas),
-- antivol encore en cours (UnboxService.IsStealable), place dans l'inventaire du voleur.
-- Fuite : UnboxService.HoldFloorItem sort le modèle du monde, même portage PlayerItem (SlotIndex = 0). Échec :
-- UnboxService.ReleaseFloorItem, l'objet revient à sa place (son antivol a continué de courir). Dépôt (même
-- transfert sûr) : UnboxService.TakeFloorItem, l'objet quitte le profil de la victime et arrive chez le voleur
-- dans son inventaire, de nouveau sous antivol (AntiTheft, sans UnlockAt : l'attente complète repart à sa pose
-- au sol chez lui), jamais sur un présentoir.
--
-- API (serveur) :
--   PvPService.GetTheft(thief) -> TheftInfo?
--       { Victim, ItemUid, ItemId, SlotIndex } du vol en cours (objet porté), nil sinon.
--   PvPService.IsThiefOf(player, owner) -> boolean
--       true si `player` porte un objet volé à `owner` (SwingBat, usage 1 de 6.2, DEV-043).
--   PvPService.GetRobCooldown(player, plot) -> number
--       Secondes restantes de l'interdiction de `player` sur la boutique `plot`, 0 sans interdiction.
--   PvPService.GetIntruders(victim) -> { Player }
--       Vague 33 : intrus annoncés à `victim` (voir « Alerte d'intrusion »), dans l'ordre d'arrivée ; une
--       copie, vide sans intrus. Pour la réannonce de TheftAlertService.
--   PvPService.IsInside(player, plot, margin?) -> boolean
--       Cantin 21/12 : `player`, là et vivant, est dans la boutique `plot` (Shared/ShopInside). Pour WantedService.
--   PvPService.KickOut(plot, target, why) -> boolean
--       a408 : sortie et interdiction sur `plot` comme après un coup du propriétaire (agent de sécurité de l'arbre).
--   PvPService.OnTheftStarted(listener) -> déconnexion     listener(thief, victim, itemId)
--   PvPService.OnTheftEnded(listener) -> déconnexion
--       listener(thief, victim, itemId, result, reason) ; result = "Stolen" (dépôt) ou "Returned"
--       (échec : l'objet est revenu sur son présentoir), reason = raison du portage. Pour DEV-042
--       (UI_TheftAlert, Adrénaline, batte équipée) et la télémétrie.
--   PvPService.AfterSteal(thief, victim, entry)
--       L-1002 : point d'accroche posé par RevengeService ; appelé au dépôt d'un objet volé à un vrai joueur, dans la même
--       exécution que le transfert, avant les sauvegardes et ItemSecured. entry = l'objet dans le profil du voleur (à copier,
--       jamais à changer). Sans yield. nil : rien.
--   PvPService.BreakerSteals(thief, plot, taken) -> boolean
--       L-981 : point d'accroche posé par BaseShieldService ; appelé quand celui qui a cassé la porte de ce braquage (porte
--       refaite depuis ou non) prend un objet chez un vrai joueur : avant (taken = false ; false refuse la prise, le message est
--       à l'accroche), puis quand l'objet est pris (taken = true). Pas pour un objet ramassé dehors. Sans yield. nil : rien.
--   PvPService.QuickGrab(player, spend, plot) -> boolean
--       L-905 : point d'accroche posé par ContextOfferService (false par défaut) ; au début du maintien d'une prise permise.
--       spend = false : ce joueur a-t-il une prise payée sans rester appuyé ? Alors l'objet est pris tout de suite, aux règles
--       strictes de la fin du maintien (L-1051 : à son tour, si un autre a commencé avant lui) ; spend = true : l'objet est pris,
--       la prise payée est retirée. Sans yield.
--   PvPService.Refusal(player, plot, inside) -> string?
--       L-817, L-905 : raison, sans message ni effet, qui interdit à `player` de casser la porte de `plot` (débutant, tuto,
--       chargement, interdiction, boutique libre ; le verrou et le bouclier sont à leurs services) ou, inside, d'y voler ; nil : rien.
--   Branchés par TheftAlertService (DEV-042) : Adrénaline de la victime, réannonce de l'alerte quand
--   plusieurs vols ont lieu chez elle, Lifetime.Defenses ; côté client, TheftAlertController.
--
-- Bot joueur (L-085 point 4, L-105 point 1, L-108 point 3 ; BotService, Config/Bot) : sa boutique (attribut
-- BotName de la parcelle, PlotService) se braque comme celle d'un joueur, par le même chemin (HitWindow,
-- casse, StealItem en deux appels, fuite, dépôt chez soi, échec). Ici, une victime nil = le bot : ses objets
-- exposés viennent de BotService (Hold, Release, IsHeld, TakeHeld). Ce qui change pour lui :
--   - aucune protection (comme un joueur depuis le 2026-11-12) ;
--   - le voleur reçoit l'objet au dépôt (Source = "PvP", zone du catalogue, sans mutation) et sa sauvegarde
--     part tout de suite ; le bot n'a pas de profil, BotService fait revenir un objet plus tard ;
--   - jamais compté comme un joueur : ni Notify, ni TheftAlert, ni alarme de base vers lui, ni
--     OnTheftStarted/OnTheftEnded (Adrénaline, défenses, télémétrie et index restent aux vrais joueurs ;
--     GetTheft renvoie nil pour un vol au bot), ni Lifetime.Steals (classements) ;
--   - le bot part pendant un vol (5e joueur, boutique manquante) : le vol échoue (« VictimLeft »), sa
--     fenêtre de vol se ferme au tick suivant.
-- require protégé : sans BotService (anciens bancs), aucune boutique de bot.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage.Shared
local Balance = require(Shared.Config.Balance)
local AntiCheat = require(Shared.Config.AntiCheat)
local HeldItem = require(Shared.Config.HeldItem) -- vague 44 (a152) : DepositToHand
local Items = require(Shared.Config.Items)
local Formulas = require(Shared.Config.Formulas) -- a502 : revenu de l'objet déposé (ItemSecured)
local Mutations = require(Shared.Config.Mutations)
local PvP = require(Shared.Config.PvP)
-- L-981 (Features.BaseShield) : bouclier de base, lu sur la parcelle (BaseShieldService pose l'attribut). Protégé : module
-- absent (faux arbre d'un banc) = aucun bouclier, comme avant.
local BaseShield: any = (function(): any
	local module = Shared.Config:FindFirstChild("BaseShield")
	local ok, result = pcall(function(): any
		return if module ~= nil and module:IsA("ModuleScript") then (require :: any)(module) else nil
	end)
	return if ok and type(result) == "table" then result else nil
end)()
local ShopGrowth = require(Shared.Config.ShopGrowth) -- a280 : places du 2e étage (Floor_2)
local Find = require(Shared.Contract.Find)
local Format = require(Shared.Format)
local Net = require(Shared.Net.Net)
local Announce = require(Shared.Announce) -- a254 (L-240 point 3)
local CarryTypes = require(Shared.Types.Carry)

local AntiCheatService = require(script.Parent.AntiCheatService)
local CarryService = require(script.Parent.CarryService)
local DataService = require(script.Parent.DataService)
local DisplayService = require(script.Parent.DisplayService)
local PlotService = require(script.Parent.PlotService)
local WindowService = require(script.Parent.WindowService)

type PlayerItemPayload = CarryTypes.PlayerItemPayload

export type TheftResult = "Stolen" | "Returned"

export type TheftInfo = {
	Victim: Player,
	ItemUid: string,
	ItemId: string,
	SlotIndex: number,
}

type StartedListener = (thief: Player, victim: Player, itemId: string) -> ()
type EndedListener = (thief: Player, victim: Player, itemId: string, result: TheftResult, reason: string) -> ()

-- Boutique à la porte cassée, ouverte au vol jusqu'à la reconstruction (vague 33 : sans chrono). Victim
-- nil : la boutique du bot joueur.
type Shop = {
	Plot: Model,
	Victim: Player?,
	WindowId: string,
	Breaker: Player?, -- celui qui a cassé la porte (alerte d'intrusion)
	BrokenBy: number?, -- L-981 : son UserId, gardé jusqu'à la fin de ce braquage (porte refaite avec lui dedans, reconnexion)
	Sealed: boolean?, -- Cantin 12/12 : porte reconstruite avec des intrus dedans (ShopGlassRebuildWithInside) : seuls ceux de Inside volent encore
	Inside: { [Player]: boolean }?, -- ceux qui étaient dans Bounds à la reconstruction et n'en sont pas ressortis
}

type Hold = {
	Plot: Model,
	Victim: Player?, -- nil : le bot joueur
	Slot: number, -- 0 : objet sous antivol au sol (Floor)
	Uid: string,
	StartedAt: number, -- os.clock()
	Floor: boolean, -- vague 31 : objet sous antivol posé au sol (StealFloorItem), pas un présentoir
	Order: number, -- L-1051 : ordre de départ des maintiens sur ce serveur
	Quick: boolean?, -- L-905 : prise sans maintien (QuickGrab), dépensée quand l'objet est pris
	Done: boolean?, -- L-1051 : maintien fini, un autre a commencé cet objet avant : il attend son tour
	UnderLock: boolean, -- L-1051 : commencé boutique déjà verrouillée (staysInside ne le garde pas dedans)
}

type Theft = {
	Thief: Player,
	Victim: Player?, -- nil : le bot joueur
	Plot: Model, -- boutique de la victime
	Uid: string,
	ItemId: string,
	Slot: number, -- 0 : objet sous antivol pris au sol (Floor)
	Floor: boolean, -- vague 31 (L-112) : objet sous antivol pris au sol de la victime (UnboxService)
	Payload: PlayerItemPayload, -- la table donnée à StartCarry (CarryService la garde telle quelle)
	StartedAt: number, -- os.clock() de la prise
	From: Vector3, -- position du voleur à la prise (contrôle du dépôt)
}

-- Pièces du contrat 10.4 d'une parcelle, trouvées avant que DisplayService y pose des objets.
type PlotRefs = {
	Bounds: BasePart?,
	Deposit: BasePart?,
	Slots: { [number]: Attachment? },
	Floor: Instance?, -- a280 : Floor_2 de la parcelle quand ses places ont été cherchées
}

-- Noms du contrat (10.4).
local BOUNDS = "Bounds"
local DEPOSIT_ZONE = "DepositZone"
local SLOT_FORMAT = "DisplaySlot_%02d"
-- Attributs posés par ce service sur la parcelle (mêmes noms dans PvPController).
local OPEN_ATTRIBUTE = "StealOpen"
-- Posé sur le Player interdit de voler une boutique (même nom dans PvPController).
local ROB_COOLDOWN_FORMAT = "RobCooldown_%d"
-- L-605 : posé sur le Player marqué pour avoir frappé la porte d'une boutique (même nom dans ShopMarkController).
local SHOP_MARK_FORMAT = "ShopMark_%d"
local PLOT_INDEX_ATTRIBUTE = "PlotIndex" -- numéro de la parcelle, posé par PlotService

-- V0 proposé, absent du doc : services, joueurs et maintiens vérifiés 10 fois par seconde (comme
-- StoreHeistService) ; interdictions revues toutes les PUBLISH_EVERY images.
local TICK = 0.1
local PUBLISH_EVERY = 5
-- V0 proposé, absent du doc : après WindowService et StoreHeistService (110), avant les écrans.
local PRIORITY = 120
-- V0 proposé, absent du doc : écart du réseau toléré sur la durée de maintien, et expiration d'un
-- maintien non conclu (comme GrabItem).
local GRAB_TIME_TOLERANCE = 0.1
local HOLD_EXPIRY = 1
-- a265 (vague 79) : étapes du maintien acceptées en dernier argument de StealItem et de StealFloorItem.
local HOLD_PHASES = { Begin = true, End = true, Cancel = true }
-- V0 proposé, absent du doc : au plus un message de refus par raison toutes les 3 s.
local NOTICE_INTERVAL = 3
-- V0 proposé, absent du doc : marge du contrôle du dépôt (voir l'en-tête), en secondes.
local ESCAPE_MARGIN = 0.5
-- Filet contre les téléportations : la vitesse fixe du voleur, poussé compris (audit du 2026-11-14, voir
-- l'en-tête ; AntiCheatService.Verify suit déjà sa vitesse réelle).
-- a426 (L-319) : ou sa vitesse dans la zone safe (Balance.SafeZoneSpeed) si elle est plus haute, Features.SafeZoneSpeed
-- allumé (require protégé : faux arbres des bancs).
local SAFE_ZONE_SPEED = (Balance :: any).SafeZoneSpeed
local safeZoneSpeedOn = false
do
	local ok, features = pcall(function(): any
		local featuresModule = Shared.Config:FindFirstChild("Features")
		return if featuresModule then (require :: any)(featuresModule) else nil
	end)
	safeZoneSpeedOn = ok and type(features) == "table" and features.SafeZoneSpeed == true
end

-- L-605 (Clément, 03/12) : marquage de qui frappe la porte d'une boutique et interdiction de PvP.DefenseKickCooldown s
-- (voir « Marquage du casseur », plus bas). Features.ShopDefenseMark partout, ou ShopDefenseMarkDev dans le jeu DEV
-- (Config/ProductIds.IsDev). Relu à chaque appel (surcharge sans republier, Shared/LiveFeatures). require protégés :
-- faux arbres des bancs sans ces modules = éteint, la règle d'avant.
local markFeatures: any = nil
local markInDevGame = false
do
	local function load(name: string): any
		local module = Shared.Config:FindFirstChild(name)
		if module == nil or not module:IsA("ModuleScript") then
			return nil
		end
		local ok, result = pcall(require, module :: any)
		return if ok and type(result) == "table" then result else nil
	end
	markFeatures = load("Features")
	local ids = load("ProductIds")
	markInDevGame = ids ~= nil and ids.IsDev == true
end
local function defenseMarkOn(): boolean
	local features = markFeatures
	return features ~= nil
		and (features.ShopDefenseMark == true or (features.ShopDefenseMarkDev == true and markInDevGame))
end
-- L-800 (Clément 12/12 ; Features.ShopAttackerMark, Features.ShopDefenseFling ; Services/PvP/ShopAttack) : marquage de
-- L-605 seul (sans ses 30 s d'interdiction), marque de PvP.AttackerMarkDuration s ; coup « Intruder » du propriétaire qui
-- projette l'attaquant loin de la parcelle (kickOut, BatService.Fling). require protégé : absent (faux arbre d'un banc), coupé.
local ShopAttack: any = (function(): any
	local ok, module = pcall(function(): any
		return (require :: any)((script.Parent :: any).PvP.ShopAttack)
	end)
	return if ok and type(module) == "table" and type(module.MarkOn) == "function" then module else nil
end)()
-- Marquage allumé : L-605 (ShopDefenseMark) ou L-800 a (ShopAttackerMark).
local function markingOn(): boolean
	return defenseMarkOn() or (ShopAttack ~= nil and ShopAttack.MarkOn() == true)
end
-- Durée d'une interdiction de voler une boutique : PvP.DefenseKickCooldown (30) avec L-605, sinon PvP.KickRobCooldown.
local function robCooldown(): number
	local seconds = (PvP :: any).DefenseKickCooldown
	if defenseMarkOn() and type(seconds) == "number" and seconds > 0 then
		return seconds
	end
	return PvP.KickRobCooldown
end
local MAX_ESCAPE_SPEED = math.max(
	Balance.Carry.StolenItemWalkSpeed,
	if safeZoneSpeedOn and type(SAFE_ZONE_SPEED) == "table"
		then SAFE_ZONE_SPEED.WalkSpeed * SAFE_ZONE_SPEED.StolenItemMultiplier
		else 0
) * AntiCheat.CarrierPushFactor

-- Bot joueur (voir l'en-tête) : ce que ce service lit et appelle chez BotService. require protégé : sans
-- BotService (anciens bancs), aucune boutique de bot.
type BotApi = {
	IsBotPlot: (plot: Model) -> boolean,
	GetExposed: (plot: Model) -> { [number]: DisplayService.ExposedItem },
	Hold: (plot: Model, uid: string, thief: Player) -> boolean,
	Release: (plot: Model, uid: string, thief: Player) -> boolean,
	IsHeld: (plot: Model, uid: string) -> boolean,
	TakeHeld: (plot: Model, uid: string, thief: Player) -> boolean,
	-- Vague 42 (L-146 point 3) : interdiction après un coup du bot pendant le tuto (nil : KickRobCooldown).
	KickCooldown: ((player: Player) -> number?)?,
}
local botModule = script.Parent:FindFirstChild("BotService")
local botLoaded: boolean, botResult: any = false, nil
if botModule and botModule:IsA("ModuleScript") then
	botLoaded, botResult = pcall(require, botModule)
end
local Bot: BotApi? = if botLoaded and type(botResult) == "table" and type(botResult.IsBotPlot) == "function"
	then botResult :: any
	else nil

local function isBotPlot(plot: Model): boolean
	local api = Bot
	if api == nil then
		return false
	end
	return api.IsBotPlot(plot)
end

-- Défense par le propriétaire (voir l'en-tête) : ce que ce service utilise de BatService. require protégé :
-- sans BatService (anciens bancs), pas de défense par le propriétaire.
type BatApi = {
	IsIntruder: (hitter: Player, target: Player) -> boolean,
	IsBotIntruder: (plot: Model, target: Player) -> boolean, -- a177
	OnHit: (listener: (hitter: Player, target: Player, usage: string, payload: any, glass: boolean?) -> ()) -> () -> (),
	-- Vague 37 : coups du bot (absent d'un ancien BatService).
	OnBotHit: ((listener: (plot: Model, target: Player, usage: string, payload: any) -> ()) -> () -> ())?,
	HitPaused: ((hitter: Player?, target: Player) -> boolean)?, -- L-1036 (absent d'un ancien BatService)
	GlassPass: ((hitter: Player, target: Player) -> any)?, -- L-1044 (absent d'un ancien BatService)
	-- L-800 b : projection en ragdoll (absent d'un ancien BatService).
	Fling: ((player: Player, direction: Vector3, distance: number, airTime: number) -> boolean)?,
}
local batModule = script.Parent:FindFirstChild("BatService")
local batLoaded: boolean, batResult: any = false, nil
if batModule and batModule:IsA("ModuleScript") then
	batLoaded, batResult = pcall(require, batModule)
end
local BatHooks: BatApi? = if batLoaded and type(batResult) == "table" and type(batResult.OnHit) == "function"
	then batResult :: any
	else nil

-- Vague 31 (L-112) : objets sous antivol posés au sol (UnboxService ; voir l'en-tête). require protégé : sans
-- UnboxService (anciens bancs), aucun objet au sol à voler. UnboxService ne requiert pas ce service.
type FloorItem = {
	Uid: string,
	ItemId: string,
	Rarity: string,
	Income: number,
	Position: Vector3,
	BoxCFrame: CFrame?, -- Cantin 29/11 (bug 4) : boîte du modèle posé (UnboxService)
	BoxSize: Vector3?,
	UnlockAt: number,
}
type FloorApi = {
	GetFloorItem: (owner: Player, itemUid: string) -> FloorItem?,
	IsStealable: (owner: Player, itemUid: string) -> boolean,
	HoldFloorItem: (owner: Player, itemUid: string) -> boolean,
	ReleaseFloorItem: (owner: Player, itemUid: string) -> boolean,
	TakeFloorItem: (owner: Player, itemUid: string) -> boolean,
	IsFloorHeld: (owner: Player, itemUid: string) -> boolean,
}
local floorModule = script.Parent:FindFirstChild("UnboxService")
local floorLoaded: boolean, floorResult: any = false, nil
if floorModule and floorModule:IsA("ModuleScript") then
	floorLoaded, floorResult = pcall(require, floorModule)
end
local Floor: FloorApi? = if floorLoaded and type(floorResult) == "table" and type(floorResult.HoldFloorItem) == "function"
	then floorResult :: any
	else nil

-- a315 (L-291, Cantin 23/11) : l'intrus frappé par le propriétaire dans sa boutique est projeté à travers une vitre
-- (GlassThrowService, sous Features.ShopGlassThrow) au lieu d'être posé devant la porte. require protégé : sans
-- GlassThrowService (anciens bancs), la sortie devant la porte d'avant.
type GlassApi = {
	Throw: (hitter: Player, target: Player, plot: Model, bounds: BasePart, onDone: ((outside: boolean) -> ())?) -> boolean,
	IsThrown: (player: Player) -> boolean,
}
local glassModule = script.Parent:FindFirstChild("GlassThrowService")
local glassLoaded: boolean, glassResult: any = false, nil
if glassModule and glassModule:IsA("ModuleScript") then
	glassLoaded, glassResult = pcall(require, glassModule)
end
local Glass: GlassApi? = if glassLoaded and type(glassResult) == "table" and type(glassResult.Throw) == "function"
	then glassResult :: any
	else nil

local function isThrown(player: Player): boolean
	local api = Glass
	return api ~= nil and api.IsThrown(player)
end

-- Cantin 11/12 (Features.ThiefHitByAnyone, Services/PvP/RobRules ; voir « Voleur frappé par tous », plus bas) : ce
-- service y branche ses points d'accroche. require protégé : absent (faux arbre d'un banc), règle coupée.
local RobRules: any = (function(): any
	local ok, module = pcall(function(): any
		return (require :: any)((script.Parent :: any).PvP.RobRules)
	end)
	return if ok and type(module) == "table" and type(module.HitOn) == "function" then module else nil
end)()

-- Cantin 18/12 (Features.ShopHiddenWhileLoading, Services/PvP/LoadingShield) : boutique protégée pendant le chargement de
-- son propriétaire. require protégé : absent (faux arbre d'un banc ancien), coupé, comme avant.
local LoadingShield: any = (function(): any
	local ok, module = pcall(function(): any
		return (require :: any)((script.Parent :: any).PvP.LoadingShield)
	end)
	return if ok and type(module) == "table" and type(module.IsShielded) == "function" then module else nil
end)()

-- Messages lus par les joueurs (Notify), en anglais (L-036) ; nombres par Shared/Format.
local MESSAGES: { [string]: string } = {
	DoorSmashed = "%s smashed your shop door! Defend your shop!",
	Stealing = "%s is stealing your %s! Hit them with your bat!",
	Grabbed = "You grabbed the %s: run back to your shop!",
	Stolen = "You stole the %s: %s!",
	StolenToInventory = "You stole the %s: it's in your inventory (displays full).",
	Robbed = "%s stole your %s!",
	Returned = "Your %s is back on its display!",
	Lost = "The %s went back to its owner.",
	-- Défense par le propriétaire (V0, à valider par Clément) :
	KickedOut = "Kicked out! You can rob this shop again in %ds.", -- à l'intrus frappé par le propriétaire
	Eliminated = "Eliminated! You can rob this shop again in %ds.", -- au joueur mort dans la boutique d'un autre
	RobCooldown = "You can rob this shop again in %ds.", -- refus pendant l'interdiction, et voleur frappé dehors
	IntruderOut = "%s was kicked out of your shop!", -- au propriétaire
	BreakerHit = "Bonked! You can't break into this shop for %ds.", -- a177 : au casseur de la porte frappé, V0
	Full = "Your shop is full: make room before stealing.",
	NoShop = "You need a shop to steal.",
	DoorBack = "The door is fixed: you were moved outside.",
	NotYourShop = "Only the owner can be inside this shop.",
	-- Vague 31 (L-112), objet sous antivol volé au sol, V0 proposés, absents du doc :
	StolenLocked = "You stole the %s! Put it down in your shop to secure it.",
	FloorReturned = "Your %s is back in your shop!",
	FullInventory = "Your inventory is full: make room before stealing.",
	-- Vague 44 (a152, HeldItem.DepositToHand), V0 proposés, absents du doc :
	StolenToHand = "You stole the %s: it's in your hand, put it on a display!",
	StolenToBag = "You stole the %s: it went to your inventory.",
	-- Cantin 11/12 (ThiefHitByAnyone), V0 proposés, absents du doc :
	DroppedThief = "You dropped the %s!", -- au voleur frappé par un autre que le propriétaire
	DroppedVictim = "Your %s fell on the ground: grab it back!", -- au propriétaire
	TutorialSafe = "This player is still in the tutorial!", -- L-824 (Features.TutorialSafe), V0 : voleur refusé
	BeginnerSafe = "This player is new: you can't rob them yet!", -- Cantin 21/12 (Features.BeginnerRobShield), V0 : voleur refusé
	BeginnerOver = "New player protection is over: other players can rob your shop now!", -- Cantin 21/12, V0 : au débutant
	LoadingSafe = "This player is still loading!", -- Cantin 18/12 (Features.ShopHiddenWhileLoading), V0 : voleur refusé
	GrabbedFirst = "%s grabbed it first!", -- L-1051 (Features.StealFirstCome), V0 : à qui visait le même objet
}

local IS_STUDIO = RunService:IsStudio()

local PvPService = {}
PvPService.Priority = PRIORITY
PvPService.AfterSteal = nil :: ((thief: Player, victim: Player, entry: any) -> ())?
PvPService.BreakerSteals = nil :: ((thief: Player, plot: Model, taken: boolean) -> boolean)?
function PvPService.QuickGrab(_player: Player, _spend: boolean, _plot: Model): boolean
	return false
end

-- Mini-jeu du verrou (Cantin 17/12, Features.LockTrapGame / …Dev) : point d'accroche, « non » par défaut (rien ne change).
-- LockTrapService le remplace : un joueur retenu dans une boutique verrouillée n'est pas sorti devant la porte par les
-- sorties « porte intacte » et « porte reconstruite » (ejectStep, onRebuilt), et garde son droit de voler (Sealed, Inside :
-- onRebuilt, sealedStep ; Cantin 17/12). Le joueur interdit sort toujours.
function PvPService.KeepsInside(_player: Player, _plot: Model): boolean
	return false
end

-- Écran de duel du verrou (L-1036, Cantin 24/12, Features.LockDuelIntro / …Dev) : point d'accroche, « non » par défaut (rien ne
-- change). LockTrapService le remplace : tant que `player` voit cet écran, aucun coup ne compte pour lui, ni donné ni reçu
-- (BatService.HitPaused, branché dans Init), ni sur une vitre (canBeHit).
function PvPService.HitsPaused(_player: Player): boolean
	return false
end

-- Vitre des présentoirs (Cantin 21/12, Features.DisplayGlass / …Dev) : point d'accroche, « rien » par défaut (rien ne change).
-- DisplayGlassService le remplace : raison du refus de la prise sur `slot` (puis clé et texte du message) tant que sa vitre tient.
function PvPService.StealBlocked(_player: Player, _plot: Model, _slot: number): (string?, string?, string?)
	return nil, nil, nil
end

local shops: { [Model]: Shop } = {}
local holds: { [Player]: Hold } = {}
local holdCount = 0 -- L-1051 : Order du dernier maintien ouvert
local thefts: { [Player]: Theft } = {}
-- Cantin 11/12 (ThiefHitByAnyone) : vols dont l'objet est au sol (CarryService.DropStolen), par payload ; l'objet reste tenu chez
-- la victime (présentoir vide, profil inchangé) jusqu'à sa reprise, son retour ou le départ de la victime.
local dropped: { [any]: Theft } = {}
-- Alerte d'intrusion (vague 33) : intrus annoncés à chaque victime, dans l'ordre d'arrivée.
local intruders: { [Player]: { Player } } = {}
-- Cantin 26/12 (Features.RobberyAlertFirst) : heure (os.clock) de l'alerte de chaque intrus annoncé, et ceux dont l'alerte reste
-- affichée alors qu'ils viennent de s'éloigner (alertStays) : ils ne comptent plus comme intrus (GetIntruders).
local alertedAt: { [Player]: { [Player]: number } } = {}
local awayIntruders: { [Player]: { [Player]: boolean } } = {}
-- Interdictions de voler une boutique (voir l'en-tête) : heure serveur de fin, par joueur et par boutique.
local robBans: { [Player]: { [Model]: number } } = {}
-- L-605 : marques (voir « Marquage du casseur ») : heure serveur de fin, par joueur et par boutique.
local marks: { [Player]: { [Model]: number } } = {}
-- Dernier personnage vu mort, pour ne compter chaque mort qu'une fois. Clés faibles.
local deathSeen: { [Player]: Model } = setmetatable({}, { __mode = "k" }) :: any
-- Joueurs dont PlayerRemoving est passé. Clés faibles : l'entrée part avec le Player.
local leaving: { [Player]: boolean } = setmetatable({}, { __mode = "k" }) :: any
local lastNotice: { [Player]: { [string]: number } } = {}
local lastRefusal: { [Player]: number } = {}
local refsOf: { [Model]: PlotRefs } = {}
local startedListeners: { StartedListener } = {}
local endedListeners: { EndedListener } = {}
local previousCanBeHit: ((player: Player, windowId: string) -> boolean)? = nil
local publishCount = 0

-- Outils ------------------------------------------------------------------------------------------

local function subscribe<T>(list: { T }, listener: T): () -> ()
	table.insert(list, listener)
	return function()
		local index = table.find(list, listener)
		if index then
			table.remove(list, index)
		end
	end
end

local function log(message: string)
	if IS_STUDIO then
		print(`[PvPService] {message}`)
	end
end

-- Refus anormal : signalé en Studio seulement (aide au test), une ligne par seconde et par joueur.
local function refuse(player: Player, what: string, reason: string)
	if not IS_STUDIO then
		return
	end
	local now = os.clock()
	if now - (lastRefusal[player] or -math.huge) < 1 then
		return
	end
	lastRefusal[player] = now
	warn(`[PvPService] {what} de {player.Name} refusé : {reason}`)
end

local function notify(player: Player, message: string, kind: string)
	if player.Parent ~= Players then
		return
	end
	local ok, err = pcall(function()
		Net.Server.Notify:Fire(player, message, kind)
	end)
	if not ok then
		warn(`[PvPService] Notify vers {player.Name} : {err}`)
	end
end

-- Message de refus, au plus un par raison toutes les NOTICE_INTERVAL s (coups à 10 par seconde).
local function notice(player: Player, key: string, message: string)
	local byKey = lastNotice[player] or {}
	lastNotice[player] = byKey
	local now = os.clock()
	if now - (byKey[key] or -math.huge) < NOTICE_INTERVAL then
		return
	end
	byKey[key] = now
	-- L-842 (Features.InventoryFullAlert) : refus de prise pour inventaire plein, genre « InventoryFull » (alerte du client).
	notify(player, message, if key == "FullInventory" then require(Shared.InventoryFullAlert).KindFor("Warning") else "Warning")
end

local function itemName(itemId: string): string
	local item = Items.ById[itemId]
	return if item then item.DisplayName else itemId
end

local function inside(part: BasePart, point: Vector3): boolean
	local p = part.CFrame:PointToObjectSpace(point)
	local h = part.Size / 2
	return math.abs(p.X) <= h.X and math.abs(p.Y) <= h.Y and math.abs(p.Z) <= h.Z
end

-- a468 : « dans la boutique » (sortie, intrus, alerte, interdiction après une mort, portée du vol, porte gardée
-- cassée) = Shared/ShopInside : dans Bounds et, sous Features.ShopInsideBackWall / …Dev, devant le mur du fond posé.
-- `inside` (Bounds seul) reste pour le dépôt chez soi.
local ShopInside = require(Shared.ShopInside)
-- Cantin 11/12 (Features.ShopGlassExitThrough / …Dev, Shared/ShopGlassExit) : allumé, le non-propriétaire resté dans une
-- boutique à la porte intacte sort à pied à travers la vitre (ShopGlassExitController) : ni la sortie « porte intacte »
-- ni celle de la reconstruction ne le téléportent plus, sauf boutique verrouillée (grille) ; le joueur interdit sort comme
-- avant. Protégé : module absent (faux arbre d'un banc) = éteint, comme avant.
local GlassExit: any = (function(): any
	local module = Shared:FindFirstChild("ShopGlassExit")
	local ok, result = pcall(function(): any
		return if module ~= nil and module:IsA("ModuleScript") then (require :: any)(module) else nil
	end)
	return if ok and type(result) == "table" and type(result.LetsWalkOut) == "function" then result else nil
end)()
local function glassExitWalks(plot: Model): boolean
	return GlassExit ~= nil and GlassExit.LetsWalkOut(plot, Workspace:GetServerTimeNow()) == true
end
-- Cantin 29/11 (bug 4, Config/Weight.HugeSize) : un gros objet posé au sol se vole à la distance de sa boîte
-- (Shared/HugeItems.GrabDistance) ; protégé : absent (faux arbre d'un banc) ou coupé, à son pied comme avant.
local HugeItems: any = (function(): any
	local ok, module = pcall(function(): any
		return require(Shared.HugeItems)
	end)
	return if ok and type(module) == "table" and type(module.GrabDistance) == "function" then module else nil
end)()

-- L-981 : secondes de bouclier restantes sur la boutique `plot`, 0 sans bouclier.
local function shieldLeft(plot: Model): number
	return if BaseShield ~= nil then BaseShield.Left(plot, Workspace:GetServerTimeNow()) else 0
end

-- Dans l'emprise au sol de la pièce (sa hauteur n'est pas lue) : la DepositZone « couvre tout le sol
-- intérieur » (relevé Studio), sa hauteur exacte ne compte pas ; le volume Bounds dit qu'on est dedans.
local function overFootprint(part: BasePart, point: Vector3): boolean
	local p = part.CFrame:PointToObjectSpace(point)
	local h = part.Size / 2
	return math.abs(p.X) <= h.X and math.abs(p.Z) <= h.Z
end

-- HumanoidRootPart d'un joueur vivant, ou nil.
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

local function isCarrying(player: Player): boolean
	local ok, carrying = pcall(CarryService.IsCarrying, player)
	return ok and carrying == true
end

-- Le joueur est-il là, et pas en train de partir ?
local function present(player: Player): boolean
	return player.Parent == Players and not leaving[player]
end

local function refsFor(plot: Model): PlotRefs
	local cached = refsOf[plot]
	local floor = plot:FindFirstChild(ShopGrowth.Floor2.ModelName) -- a280 : copié par ShopStageService au besoin
	if cached and cached.Floor == floor then
		return cached
	end
	local bounds = Find.path(plot, BOUNDS)
	local deposit = Find.path(plot, DEPOSIT_ZONE)
	local slots: { [number]: Attachment? } = {}
	for index = 1, Balance.Display.MaxSlots do
		local found = Find.path(plot, string.format(SLOT_FORMAT, index))
		if found and found:IsA("Attachment") then
			slots[index] = found :: Attachment
		end
	end
	-- Présentoirs bonus du gamepass « +4 présentoirs » (DEV-100) : DisplaySlot_21 et suivants, à la
	-- suite, optionnels (même règle et même borne V0 de 10 que DisplayService) : leurs objets se volent
	-- comme les autres.
	for index = Balance.Display.MaxSlots + 1, Balance.Display.MaxSlots + 10 do
		local found = Find.path(plot, string.format(SLOT_FORMAT, index))
		if found == nil or not found:IsA("Attachment") then
			break
		end
		slots[index] = found :: Attachment
	end
	-- a280 (vague GC2, lot C ; L-277) : places du 2e étage, DisplaySlot_31 et suivantes dans Floor_2, à la suite : leurs
	-- objets se volent comme les autres.
	if floor then
		local spec = ShopGrowth.Floor2
		for index = spec.FirstSlot, spec.FirstSlot + spec.Slots - 1 do
			local found = floor:FindFirstChild(string.format(SLOT_FORMAT, index), true)
			if found == nil or not found:IsA("Attachment") then
				break
			end
			slots[index] = found :: Attachment
		end
	end
	local refs: PlotRefs = {
		Bounds = if bounds and bounds:IsA("BasePart") then bounds :: BasePart else nil,
		Deposit = if deposit and deposit:IsA("BasePart") then deposit :: BasePart else nil,
		Slots = slots,
		Floor = floor,
	}
	refsOf[plot] = refs
	return refs
end

local function plotOfWindow(windowId: string): Model?
	for _, plot in PlotService.GetPlots() do
		if WindowService.GetWindowId(plot) == windowId then
			return plot
		end
	end
	return nil
end

-- Interdiction de voler une boutique (défense par le propriétaire, voir l'en-tête) -----------------

local function cooldownAttribute(plot: Model): string?
	local index = plot:GetAttribute(PLOT_INDEX_ATTRIBUTE)
	if type(index) ~= "number" then
		return nil
	end
	return string.format(ROB_COOLDOWN_FORMAT, index)
end

local function clearBan(player: Player, plot: Model)
	local byPlot = robBans[player]
	if byPlot == nil or byPlot[plot] == nil then
		return
	end
	byPlot[plot] = nil
	if next(byPlot) == nil then
		robBans[player] = nil
	end
	local name = cooldownAttribute(plot)
	if name and player.Parent == Players then
		player:SetAttribute(name, nil)
	end
end

-- Secondes restantes de l'interdiction de `player` sur `plot` (0 : aucune ; une interdiction finie est
-- oubliée ici).
local function banLeft(player: Player, plot: Model): number
	local byPlot = robBans[player]
	local endsAt = if byPlot then byPlot[plot] else nil
	if endsAt == nil then
		return 0
	end
	local left = endsAt - Workspace:GetServerTimeNow()
	if left <= 0 then
		clearBan(player, plot)
		return 0
	end
	return left
end

-- Marquage du casseur (L-605, Clément 03/12 : « Quand quelqu'un tape notre base et rentre dans notre base, il doit être
-- marqué d'un contour rouge à travers les murs. Et à partir du moment où il a tapé notre base, on peut le taper avec la
-- batte »), sous Features.ShopDefenseMark / …Dev (voir plus haut) :
--   - chaque coup compté sur la porte de la boutique d'un vrai joueur (WindowService.OnHit, Kind « Plot » ; jamais
--     celle du bot ni une boutique libre) marque le frappeur sur cette boutique pendant PvP.DefenseMarkDuration s ;
--     la marque est prolongée d'autant 10 fois par seconde tant qu'il est dans la boutique (Shared/ShopInside) ;
--   - attribut ShopMark_<PlotIndex> du joueur marqué = heure serveur de la fin (republié au plus une fois par
--     MARK_PUBLISH_STEP s) : le client du propriétaire le surligne en rouge à travers les murs (ShopMarkController) ;
--   - le propriétaire peut le frapper à la batte partout tant qu'il est marqué (isIntruder, usage « Intruder », mêmes
--     portée, angle, mur et immunité que les autres coups) : même chemin que l'intrus (kickOut) ; la marque tombe à
--     l'interdiction, qui dure PvP.DefenseKickCooldown (30) s au lieu de PvP.KickRobCooldown (60) (robCooldown) ;
--   - marques oubliées au départ du joueur, et celles d'une boutique quand son propriétaire part.
-- Interrupteur éteint : aucune marque, 60 s, exactement comme avant.
local MARK_PUBLISH_STEP = 1 -- V0 : écart toléré entre la fin publiée et la vraie fin (s), pour ne pas republier à chaque coup

local function markAttribute(plot: Model): string?
	local index = plot:GetAttribute(PLOT_INDEX_ATTRIBUTE)
	if type(index) ~= "number" then
		return nil
	end
	return string.format(SHOP_MARK_FORMAT, index)
end

local function clearMark(player: Player, plot: Model)
	local byPlot = marks[player]
	if byPlot == nil or byPlot[plot] == nil then
		return
	end
	byPlot[plot] = nil
	if next(byPlot) == nil then
		marks[player] = nil
	end
	local name = markAttribute(plot)
	if name and player.Parent == Players then
		player:SetAttribute(name, nil)
	end
end

-- `player` est-il marqué sur `plot` ? (interrupteur éteint : jamais ; une marque finie est oubliée ici)
local function isMarked(player: Player, plot: Model): boolean
	local byPlot = marks[player]
	local endsAt = if byPlot then byPlot[plot] else nil
	if endsAt == nil then
		return false
	end
	if not markingOn() or endsAt <= Workspace:GetServerTimeNow() then
		clearMark(player, plot)
		return false
	end
	return true
end

-- Marque `player` sur `plot` jusqu'à maintenant + PvP.DefenseMarkDuration s (une marque plus longue est gardée).
-- L-800 a (ShopAttackerMark) : PvP.AttackerMarkDuration s à la place.
local function mark(player: Player, plot: Model)
	local duration = (PvP :: any).DefenseMarkDuration
	if ShopAttack ~= nil and type(duration) == "number" then
		duration = ShopAttack.MarkDuration(duration)
	end
	if type(duration) ~= "number" or duration <= 0 then
		return
	end
	local endsAt = Workspace:GetServerTimeNow() + duration
	local byPlot = marks[player] or {}
	marks[player] = byPlot
	local previous = byPlot[plot]
	if previous and previous >= endsAt then
		return
	end
	byPlot[plot] = endsAt
	local name = markAttribute(plot)
	local published = if name then player:GetAttribute(name) else nil
	if name and (type(published) ~= "number" or endsAt - published >= MARK_PUBLISH_STEP) then
		player:SetAttribute(name, endsAt)
	end
	if previous == nil then
		log(`{player.Name} marqué sur {plot.Name} (coup sur la porte)`)
	end
end

-- `player` ne peut plus voler `plot` pendant robCooldown() s (une interdiction en cours repart à zéro).
-- Vague 42 : `duration` (s) à la place, pour un coup du bot pendant le tuto (BotService.KickCooldown).
local function ban(player: Player, plot: Model, why: string, duration: number?)
	clearMark(player, plot) -- L-605 : il est puni, son contour rouge s'en va
	local seconds = duration or robCooldown()
	local endsAt = Workspace:GetServerTimeNow() + seconds
	local byPlot = robBans[player] or {}
	robBans[player] = byPlot
	byPlot[plot] = endsAt
	local name = cooldownAttribute(plot)
	if name then
		player:SetAttribute(name, endsAt)
	end
	log(`{player.Name} ne peut plus voler {plot.Name} pendant {seconds} s ({why})`)
end

local function cooldownMessage(format: string, left: number): string
	return string.format(format, math.max(1, math.ceil(left)))
end

-- Objets exposés de la boutique `plot` : ceux de `victim`, ou ceux du bot (victim nil).
local function exposedOf(plot: Model, victim: Player?): { [number]: DisplayService.ExposedItem }
	if victim then
		return DisplayService.GetExposed(victim)
	end
	local api = Bot
	return if api then api.GetExposed(plot) else {}
end

-- Échec d'un vol : l'objet tenu revient sur son présentoir, chez `victim` ou chez le bot (victim nil).
local function releaseItem(plot: Model, victim: Player?, uid: string, thief: Player)
	if victim then
		DisplayService.Release(victim, uid)
		return
	end
	local api = Bot
	if api then
		api.Release(plot, uid, thief)
	end
end

-- L-824 (Clément, 12/12 ; Features.TutorialSafe, ou TutorialSafeDev dans le jeu DEV, mêmes modules que L-605, relus à
-- chaque appel) : `victim` (un vrai joueur ; le bot n'a pas de tuto) est dans son tuto (TutorialService.IsActive, require
-- au premier besoin : tous les services sont chargés ; absent ou en erreur : pas protégé, la règle d'avant).
local tutorialApi: any = nil
local function tutorialSafe(victim: Player?): boolean
	local features = markFeatures
	if
		victim == nil
		or features == nil
		or not (features.TutorialSafe == true or (features.TutorialSafeDev == true and markInDevGame))
	then
		return false
	end
	if tutorialApi == nil then
		local module = script.Parent:FindFirstChild("TutorialService")
		local ok, result = pcall(function(): any
			return if module ~= nil then (require :: any)(module) else nil
		end)
		tutorialApi = if ok and type(result) == "table" and type(result.IsActive) == "function" then result else false
	end
	local api = tutorialApi
	if api == false then
		return false
	end
	local ok, active = pcall(api.IsActive, victim)
	return ok and active == true
end

-- Protection débutant (Cantin 21/12 ; Features.BeginnerRobShield, ou …Dev dans le jeu DEV, relus à chaque appel) : tant qu'un
-- joueur n'a pas cassé la porte d'un autre joueur (profil, BrokePlayerDoor ; la boutique du bot ne compte pas) ET que ses
-- PvP.BeginnerRobShieldDuration (900) premières s de jeu cumulées ne sont pas passées, personne ne casse sa porte ni ne prend
-- ses objets (présentoirs et sol). Temps de jeu : NightCycleService.GetShieldPlayed (profil + session), cherché au premier
-- besoin ; absent (faux arbre d'un banc) ou profil pas chargé : pas protégé ici. Publié 2 fois par seconde sur la parcelle
-- (attribut NEW_PLAYER_ATTRIBUTE = true) : texte du panneau (PvPController), coup refusé sans impact (Shared/RefusedHit).
-- À part du bouclier de 10 min de NightCycleService.IsShielded (colis PNJ porté, coup libre), inchangé.
local NEW_PLAYER_ATTRIBUTE = "NewPlayerShield"
local function beginnerOn(): boolean
	local features = markFeatures
	return features ~= nil
		and (features.BeginnerRobShield == true or (features.BeginnerRobShieldDev == true and markInDevGame))
end
local nightApi: any = nil
local function beginnerSafe(victim: Player?): boolean
	if victim == nil or not beginnerOn() then
		return false
	end
	local data = DataService.Get(victim)
	if data == nil or data.BrokePlayerDoor == true then
		return false
	end
	if nightApi == nil then
		local module = script.Parent:FindFirstChild("NightCycleService")
		local ok, result = pcall(function(): any
			return if module ~= nil then (require :: any)(module) else nil
		end)
		nightApi = if ok and type(result) == "table" and type(result.GetShieldPlayed) == "function" then result else false
	end
	if nightApi == false then
		return false
	end
	local ok, played = pcall(nightApi.GetShieldPlayed, victim)
	return ok and type(played) == "number" and played < PvP.BeginnerRobShieldDuration
end

-- `breaker` a cassé la porte d'un autre joueur : sa propre protection tombe pour de bon.
local function endBeginner(breaker: Player)
	if beginnerSafe(breaker) then
		local data = DataService.Get(breaker)
		if data then
			data.BrokePlayerDoor = true
			log(`{breaker.Name} a cassé la porte d'un joueur : fin de sa protection débutant`)
		end
	end
end

local function publishBeginners()
	for _, plot in PlotService.GetPlots() do
		local owner = PlotService.GetOwner(plot)
		local shielded = beginnerSafe(owner)
		if (plot:GetAttribute(NEW_PLAYER_ATTRIBUTE) == true) == shielded then
			continue
		end
		plot:SetAttribute(NEW_PLAYER_ATTRIBUTE, if shielded then true else nil)
		if not shielded and owner and present(owner) and beginnerOn() then
			notify(owner, MESSAGES.BeginnerOver, "Alert")
		end
	end
end

-- Cantin 18/12 (Features.ShopHiddenWhileLoading) : `victim` (un vrai joueur ; le bot ne charge pas) charge encore.
local function loadingSafe(victim: Player?): boolean
	local shield = LoadingShield
	return victim ~= nil and shield ~= nil and shield.IsShielded(victim, os.clock()) == true
end

-- La protection de chargement de `player` tombe (signal, action de jeu, délai) : ses objets exposés réapparaissent.
local function showShop(player: Player, why: string)
	pcall(DisplayService.SetHidden, player, false)
	log(`{player.Name} : boutique visible ({why})`)
end
local function lowerShield(player: Player, why: string)
	local shield = LoadingShield
	if shield ~= nil and shield.Drop(player) then
		showShop(player, why)
	end
end

-- Remplace WindowService.CanBeHit (voir l'en-tête).
local function canBeHit(player: Player, windowId: string): boolean
	if PvPService.HitsPaused(player) then
		return false -- L-1036 : écran de duel devant lui
	end
	lowerShield(player, "coup sur une vitre") -- Cantin 18/12 : une action de jeu lève sa propre protection
	local plot = plotOfWindow(windowId)
	if plot then
		local victim = PlotService.GetOwner(plot)
		if victim == player or not present(player) or DataService.Get(player) == nil then
			return false
		end
		if victim then
			if not present(victim) or DataService.Get(victim) == nil then
				return false
			end
		elseif not isBotPlot(plot) then
			return false -- boutique libre
		end
		if tutorialSafe(victim) then
			notice(player, "TutorialSafe", MESSAGES.TutorialSafe) -- L-824
			return false
		end
		if loadingSafe(victim) then
			notice(player, "LoadingSafe", MESSAGES.LoadingSafe) -- Cantin 18/12
			return false
		end
		if beginnerSafe(victim) then
			notice(player, "BeginnerSafe", MESSAGES.BeginnerSafe) -- Cantin 21/12
			return false
		end
		local left = banLeft(player, plot)
		if left > 0 then
			notice(player, "RobCooldown", cooldownMessage(MESSAGES.RobCooldown, left))
			return false
		end
	end
	local previous = previousCanBeHit
	return previous == nil or previous(player, windowId)
end

-- Premier commencé, premier servi (L-1051, Clément 25/12) --------------------------------------------------
--
-- Features.StealFirstCome / …Dev, relus à chaque appel. Coupé : comme avant (le premier qui finit prend l'objet, une fenêtre de vol
-- fermée vide les maintiens). Allumé, au présentoir comme au sol :
--   - verrou posé pendant une prise : elle va au bout (staysInside : pas sorti de la boutique tant qu'il tient, même sans le
--     mini-jeu du verrou). Boutique déjà verrouillée : comme avant, fermée à qui est dehors ; l'enfermé du mini-jeu peut encore
--     commencer une prise (Cantin 17/12, redit le 25/12). Les protections (bouclier, tuto, débutant, chargement, interdiction
--     après un coup) font tomber la prise à tout moment, comme avant ;
--   - même objet visé par plusieurs voleurs : il va au premier dont le « Begin » est arrivé (Hold.Order) et qui tient toujours.
--     Un maintien mené au bout avant son tour attend (Hold.Done, ni relâcher ni rappuyer n'y change rien) ; revu 10 fois par seconde
--     (serveHolds), l'objet lui revient dès que ceux d'avant lui ont perdu leur place : relâché, trop loin, frappé, mort, parti,
--     ou maintien pas conclu StealGrabTime + HOLD_EXPIRY s après son début (personne ne garde une place plus longtemps) ;
--   - Quick Grab prend tout de suite s'il est le premier ; sinon il attend son tour tant qu'il reste appuyé (relâché : « Cancel »,
--     place perdue), et n'est dépensé que si l'objet est pris ;
--   - un nouveau « Begin » repart à la fin de la file : l'envoyer en boucle ne garde aucune place.
local function firstComeOn(): boolean
	local features = markFeatures
	return features ~= nil
		and (features.StealFirstCome == true or (features.StealFirstComeDev == true and markInDevGame))
end

-- Le serveur laisse-t-il `player` dans `plot`, porte refaite ? Retenu par le mini-jeu du verrou, ou en pleine prise commencée
-- avant le verrou (sinon, sans le mini-jeu, il resterait en renvoyant « Begin » sans fin).
local function staysInside(player: Player, plot: Model): boolean
	if PvPService.KeepsInside(player, plot) then
		return true
	end
	local hold = if firstComeOn() then holds[player] else nil
	return hold ~= nil and hold.Plot == plot and not hold.UnderLock
end

-- Ouverture et fermeture --------------------------------------------------------------------------

local function closeShop(shop: Shop, why: string)
	local plot = shop.Plot
	if shops[plot] ~= shop then
		return
	end
	shops[plot] = nil
	plot:SetAttribute(OPEN_ATTRIBUTE, nil)
	for player, hold in holds do
		if hold.Plot == plot then
			holds[player] = nil
		end
	end
	log(`{plot.Name} : fenêtre de vol fermée ({why})`)
end

-- Vague 33 (Cantin, 2026-11-13) : plus de chrono chez un joueur, la boutique reste ouverte au vol jusqu'à
-- la reconstruction de sa porte (voir l'en-tête).
local function openShop(plot: Model, victim: Player?, windowId: string, breaker: Player?)
	local existing = shops[plot]
	if existing then
		closeShop(existing, "nouvelle casse")
	end
	local shop: Shop = {
		Plot = plot,
		Victim = victim,
		WindowId = windowId,
		Breaker = breaker,
		BrokenBy = if breaker then breaker.UserId else nil,
	}
	shops[plot] = shop
	plot:SetAttribute(OPEN_ATTRIBUTE, true)
	local whose = if victim then `de {victim.Name}` else "du bot"
	log(`{plot.Name} {whose} : porte cassée par {if breaker then breaker.Name else "?"}, ouverte au vol sans chrono`)
end

-- Point d'attente de la reconstruction (WindowService.AddRebuildGate, vague 33) : la porte d'une boutique
-- (joueur ou bot) reste cassée tant qu'un non-propriétaire présent, profil chargé et vivant est dans son
-- volume Bounds. true pour toute autre vitrine, et pour une boutique libre.
-- Cantin 12/12 (Features.ShopGlassRebuildWithInside / …Dev, Shared/ShopGlassExit.RebuildWithInside) : allumé, la porte
-- de la boutique d'un vrai joueur n'attend plus ses intrus pour la reconstruction automatique (WindowService) : elle
-- revient à son heure, ceux qui sont dedans restent (onRebuilt ne les sort pas, la traversée de la vitre les laisse
-- sortir à pied, un voleur chargé avec son objet), de dehors il faut la recasser. Seulement si la vitre se traverse pour
-- cette boutique (LetsWalkOut : ShopGlassExitThrough et pas de verrou), sinon l'ancienne attente. La boutique du bot et
-- la réparation après une éjection (tryRepair, qui lit noIntruder) attendent toujours que la boutique soit vide.
local function rebuildsWithInside(plot: Model): boolean
	local found: any = if GlassExit ~= nil then GlassExit.RebuildWithInside else nil -- absent d'un ancien module
	local rebuildWithInside: ((Instance, number) -> boolean)? = if type(found) == "function" then found else nil
	return rebuildWithInside ~= nil
		and PlotService.GetOwner(plot) ~= nil
		and rebuildWithInside(plot, Workspace:GetServerTimeNow()) == true
end

local function noIntruder(model: Model?): boolean
	if model == nil or not table.find(PlotService.GetPlots(), model) then
		return true
	end
	local owner = PlotService.GetOwner(model)
	if owner == nil and not isBotPlot(model) then
		return true
	end
	local bounds = refsFor(model).Bounds
	if bounds == nil then
		return true
	end
	for _, player in Players:GetPlayers() do
		if player ~= owner and present(player) and DataService.Get(player) ~= nil then
			local root = rootOf(player)
			if root and ShopInside.Contains(model, bounds, root.Position) then
				return false
			end
		end
	end
	return true
end

local function rebuildGate(_windowId: string, model: Model?): boolean
	if model ~= nil and table.find(PlotService.GetPlots(), model) and rebuildsWithInside(model) then
		return true
	end
	return noIntruder(model)
end

-- Cantin (18/12, Features.TheftAlertLeavesTreadmill) : toute alerte ACTIVE envoyée à la victime la sort du tapis (comme un saut),
-- puis la batte arrive côté client. Lu à chaque alerte ; TrainingService et LiveFeatures chargés à l'usage (bancs sans eux : rien).
local function fireActiveAlert(victim: Player, thief: Player, itemId: string?)
	pcall(function()
		local TheftAlertLeave = require(Shared.TheftAlertLeave)
		local LiveFeatures: any = (require :: any)(Shared.LiveFeatures)
		local TrainingService: any = (require :: any)((script.Parent :: any).TrainingService)
		TheftAlertLeave.Apply(victim, true, {
			On = function(): boolean
				return LiveFeatures.On("TheftAlertLeavesTreadmill") == true
			end,
			IsTraining = function(v: any): boolean
				return TrainingService.IsTraining(v) == true
			end,
			Stop = function(v: any)
				TrainingService.Stop(v)
			end,
		})
	end)
	Net.Server.TheftAlert:Fire(victim, true, thief, itemId)
end

-- Alerte d'intrusion (voir l'en-tête) ---------------------------------------------------------------------

-- Intrus de la boutique `shop` de `victim` maintenant (ordre de Players:GetPlayers).
local function currentIntruders(shop: Shop, victim: Player): { Player }
	local list: { Player } = {}
	local plot = shop.Plot
	local bounds = refsFor(plot).Bounds
	if bounds == nil then
		return list
	end
	for _, player in Players:GetPlayers() do
		if player == victim or not present(player) or DataService.Get(player) == nil or banLeft(player, plot) > 0 then
			continue
		end
		local theft = thefts[player]
		if theft and theft.Victim == victim then
			continue -- son alerte avec l'objet passe avant
		end
		local root = rootOf(player)
		if root == nil then
			continue
		end
		-- a483 (Cantin, 25/11 : contour rouge sur un passant) : le casseur aussi par Shared/ShopInside (a468), à
		-- PvP.ScoutDistance studs : plus compté jusqu'à 47 studs derrière le mur du fond (Bounds + 15).
		if ShopInside.Contains(plot, bounds, root.Position) or (player == shop.Breaker and ShopInside.Contains(plot, bounds, root.Position, PvP.ScoutDistance)) then
			table.insert(list, player)
		end
	end
	return list
end

-- TheftAlert(false), puis les intrus de `list`, puis les vols en cours chez `victim` (plus ancien d'abord).
local function reannounce(victim: Player, list: { Player })
	Net.Server.TheftAlert:Fire(victim, false)
	for _, player in list do
		fireActiveAlert(victim, player, nil)
	end
	local ongoing: { Theft } = {}
	for _, theft in thefts do
		if theft.Victim == victim then
			table.insert(ongoing, theft)
		end
	end
	table.sort(ongoing, function(a: Theft, b: Theft): boolean
		return a.StartedAt < b.StartedAt
	end)
	for _, theft in ongoing do
		fireActiveAlert(victim, theft.Thief, theft.ItemId)
	end
end

-- Cantin 12/12 : non-propriétaires (profil chargé, présents, hors interdits) dans Bounds de la boutique `shop`.
local function insideNow(shop: Shop): { [Player]: boolean }
	local set: { [Player]: boolean } = {}
	local bounds = refsFor(shop.Plot).Bounds
	if bounds == nil then
		return set
	end
	for _, player in Players:GetPlayers() do
		if player ~= shop.Victim and present(player) and DataService.Get(player) ~= nil and banLeft(player, shop.Plot) <= 0 then
			local root = rootOf(player)
			if root and ShopInside.Contains(shop.Plot, bounds, root.Position) then
				set[player] = true
			end
		end
	end
	return set
end

local function countOf(set: { [Player]: boolean }): number
	local n = 0
	for _ in set do
		n += 1
	end
	return n
end

-- Cantin 17/12 (mini-jeu du verrou) : ceux de `set` que le verrou retient dans `plot`, ou en pleine prise (staysInside).
local function keptOnly(set: { [Player]: boolean }, plot: Model): { [Player]: boolean }
	for player in table.clone(set) do
		if not staysInside(player, plot) then
			set[player] = nil
		end
	end
	return set
end

-- Cantin 12/12 : boutique à porte reconstruite avec des intrus restés dedans : un intrus sorti (ou parti) perd son
-- droit (il doit recasser) ; plus personne dedans, la fenêtre se ferme. Vitre qui ne se traverse plus (verrou) : seuls
-- ceux que le verrou retient dedans gardent leur droit (Cantin 17/12, KeepsInside ; « non » coupé : fermée comme avant).
local function sealedStep()
	for _, shop in table.clone(shops) do
		local inside = shop.Inside
		if shop.Sealed ~= true or inside == nil then
			continue
		end
		local bounds = refsFor(shop.Plot).Bounds
		for player in table.clone(inside) do
			local root = if present(player) then rootOf(player) else nil
			if bounds == nil or root == nil or not ShopInside.Contains(shop.Plot, bounds, root.Position) then
				inside[player] = nil
			end
		end
		if next(inside) == nil then
			closeShop(shop, "plus aucun intrus dedans après la reconstruction")
		elseif shieldLeft(shop.Plot) > 0 then
			-- L-981 : ils sortent à pied par la vitre, sans pouvoir attendre dedans la fin du bouclier pour voler.
			closeShop(shop, "boutique sous bouclier")
		elseif not glassExitWalks(shop.Plot) and next(keptOnly(inside, shop.Plot)) == nil then
			closeShop(shop, "vitre verrouillée après la reconstruction")
		end
	end
end

-- Cantin 26/12 (Features.RobberyAlertFirst, relu à chaque fois) : l'alerte d'un intrus qui s'éloigne reste au moins PvP.AlertMinTime s
-- depuis son début, sinon elle disparaissait avant d'être lue. Mort, parti du jeu ou sorti par le propriétaire (interdit) : elle
-- s'arrête tout de suite. LiveFeatures absent (faux arbre d'un banc) ou coupé : comme avant.
local function alertStays(plot: Model, victim: Player, intruder: Player): boolean
	local byIntruder = alertedAt[victim]
	local since = if byIntruder then byIntruder[intruder] else nil
	if since == nil or os.clock() - since >= PvP.AlertMinTime or not present(intruder) or rootOf(intruder) == nil or banLeft(intruder, plot) > 0 then
		return false
	end
	local ok, on = pcall(function(): any
		return (require :: any)(Shared.LiveFeatures).On("RobberyAlertFirst")
	end)
	return ok and on == true
end

-- 10 fois par seconde : intrus nouveaux annoncés, intrus partis retirés (réannonce).
local function intrusionStep()
	local seen: { [Player]: boolean } = {}
	for _, plot in PlotService.GetPlots() do
		local victim = PlotService.GetOwner(plot)
		if victim == nil or not present(victim) then
			continue -- boutique libre ou du bot : pas d'alerte
		end
		seen[victim] = true
		local shop = shops[plot]
		local now: { Player } = if shop and shop.Victim == victim then currentIntruders(shop, victim) else {}
		local stored: { Player }? = intruders[victim]
		local previous: { Player } = if stored then stored else {}
		local kept: { Player } = {}
		local away: { [Player]: boolean } = {}
		local removed = false
		for _, player in previous do
			if table.find(now, player) then
				table.insert(kept, player)
			else
				-- Devenu voleur chez elle : son alerte avec l'objet a déjà remplacé la sienne, rien à retirer.
				local theft = thefts[player]
				if theft == nil or theft.Victim ~= victim then
					if alertStays(plot, victim, player) then
						table.insert(kept, player)
						away[player] = true
					else
						removed = true
					end
				end
			end
		end
		local added: { Player } = {}
		for _, player in now do
			if not table.find(kept, player) then
				table.insert(kept, player)
				table.insert(added, player)
			end
		end
		if #kept > 0 then
			intruders[victim] = kept
			local times: { [Player]: number } = {}
			local before = alertedAt[victim]
			for _, player in kept do
				times[player] = if before and before[player] then before[player] else os.clock()
			end
			alertedAt[victim] = times
			awayIntruders[victim] = away
		else
			intruders[victim] = nil
			alertedAt[victim] = nil
			awayIntruders[victim] = nil
		end
		if removed then
			reannounce(victim, kept)
		else
			for _, player in added do
				fireActiveAlert(victim, player, nil)
			end
		end
		for _, player in added do
			log(`{victim.Name} prévenu : {player.Name} est dans sa boutique (porte cassée)`)
		end
	end
	-- Victime partie, ou sans boutique : oubliée (rien à lui envoyer de plus).
	for victim in table.clone(intruders) do
		if not seen[victim] then
			intruders[victim] = nil
			alertedAt[victim] = nil
			awayIntruders[victim] = nil
		end
	end
end

-- Sortie devant la porte ----------------------------------------------------------------------------

-- Sort `player` de la boutique `plot` s'il est dans son volume Bounds. true s'il a été sorti.
local function putOut(player: Player, plot: Model, bounds: BasePart): boolean
	local root = rootOf(player)
	if root == nil or not ShopInside.Contains(plot, bounds, root.Position) or not PlotService.PutOutside(player, plot) then
		return false
	end
	local theft = thefts[player]
	local outside = rootOf(player)
	if theft and outside then
		-- Déplacement fait par le serveur : le contrôle du dépôt repart d'ici.
		theft.From = outside.Position
		theft.StartedAt = os.clock()
	end
	return true
end

-- Sort de la boutique `plot` les non-propriétaires qui sont dans son volume Bounds (seulement ceux
-- qu'accepte `only`, s'il est donné). Renvoie les joueurs sortis.
local function ejectFrom(plot: Model, owner: Player?, only: ((Player) -> boolean)?): { Player }
	local moved: { Player } = {}
	local bounds = refsFor(plot).Bounds
	if bounds == nil then
		return moved
	end
	for _, player in Players:GetPlayers() do
		-- Un joueur qui part (profil déjà libéré) reste où il est : c'est souvent l'ancien propriétaire.
		-- a315 : un joueur projeté à travers une vitre (GlassThrowService) n'est pas reposé devant la porte en plein vol.
		if player ~= owner and present(player) and DataService.Get(player) ~= nil and (only == nil or only(player)) and not isThrown(player) then
			if putOut(player, plot, bounds) then
				table.insert(moved, player)
			end
		end
	end
	return moved
end

-- a468 (Cantin, 25/11) : la sortie « porte intacte » ci-dessous est coupée par Features.NoIntactDoorEject (…Dev dans le
-- jeu DEV, Config/ProductIds.IsDev) ; les vitres et les murs suffisent. Restent la sortie d'un joueur interdit (plus bas)
-- et celle de la reconstruction de la porte (onRebuilt). Config/ProductIds chargé s'il est là ; sans lui, PROD.
-- Avec Shared/ShopInside allumé (mur du fond), elle reste pour qui est vraiment dans les murs, porte intacte : un
-- passant derrière une boutique qui grandit autour de lui (nouveau mur du fond posé derrière lui) n'y est pas enfermé.
local EjectFeatures = require(Shared.Config.Features)
local ejectInDevGame: boolean = (function(): boolean
	local module = Shared.Config:FindFirstChild("ProductIds")
	if module == nil then
		return false
	end
	local ok, result = pcall(require, module :: any)
	return ok and type(result) == "table" and (result :: any).IsDev == true
end)()
local function intactDoorEject(): boolean
	return not (EjectFeatures.NoIntactDoorEject == true or (EjectFeatures.NoIntactDoorEjectDev == true and ejectInDevGame))
end

-- Cantin 09/12 (« victime d'abord ») : Features.StealSaveVictimFirst partout, ou StealSaveVictimFirstDev dans le jeu DEV
-- (mêmes modules qu'au-dessus), relu à chaque dépôt. File de sauvegarde des vols (PvP/VictimFirst), créée au premier
-- dépôt ; require protégé : sans le module ou sans DataService.SavedState (faux arbres des bancs), éteint, comme avant.
local function victimFirstOn(): boolean
	return EjectFeatures.StealSaveVictimFirst == true
		or (EjectFeatures.StealSaveVictimFirstDev == true and ejectInDevGame)
end
local victimFirst: any = nil -- la file, false si indisponible
local function victimFirstQueue(): any
	if victimFirst == nil then
		victimFirst = false
		local folder = script.Parent:FindFirstChild("PvP")
		local module = if folder then folder:FindFirstChild("VictimFirst") else nil
		local ok, result = pcall(function(): any
			return if module ~= nil and module:IsA("ModuleScript") then (require :: any)(module) else nil
		end)
		local savedState = (DataService :: any).SavedState
		if ok and type(result) == "table" and type(savedState) == "function" then
			victimFirst = (result :: any).New({
				savedState = savedState,
				save = DataService.Save,
				clock = os.clock,
				wait = function(seconds: number)
					task.wait(seconds)
				end,
				spawn = function(fn: () -> ())
					task.spawn(fn)
				end,
				warn = function(message: string)
					warn(message)
				end,
			})
		else
			warn(`[PvPService] PvP/VictimFirst indisponible ({if ok then "module ou SavedState absent" else result}) : sauvegardes du vol comme avant`)
		end
	end
	return if victimFirst then victimFirst else nil
end

-- Cantin 11/12 (Features.DepositInsideOnly / …Dev, PvP/DepositInside, lus à chaque contrôle) : dépôt seulement devant le
-- mur du fond de sa boutique, plus dans la place derrière. require protégé : sans le module (faux arbres des bancs),
-- la règle d'avant.
local depositInside: any = (function(): any
	local folder = script.Parent:FindFirstChild("PvP")
	local module = if folder then folder:FindFirstChild("DepositInside") else nil
	local ok, result = pcall(function(): any
		return if module ~= nil and module:IsA("ModuleScript") then (require :: any)(module) else nil
	end)
	return if ok and type(result) == "table" then result else nil
end)()
local function depositAllowed(plot: Model, point: Vector3): boolean
	if depositInside == nil or not depositInside.On(EjectFeatures, ejectInDevGame) then
		return true
	end
	return depositInside.BeforeBack(plot, point, ShopInside.BackWall(plot))
end

-- Filtre de ejectFrom : ceux que ni le mini-jeu du verrou ni une prise en cours ne retiennent dans `plot` (staysInside).
local function notKept(plot: Model): (Player) -> boolean
	return function(player: Player): boolean
		return not staysInside(player, plot)
	end
end

local function ejectStep()
	for _, plot in PlotService.GetPlots() do
		-- Parcelle libre comprise : ses murs et sa porte sont solides pour tous, on y serait enfermé.
		local owner = PlotService.GetOwner(plot)
		local windowId = WindowService.GetWindowId(plot)
		-- Cantin 17/12 : une boutique « Sealed » (porte refaite) sous verrou est fermée pour qui n'est pas retenu dedans.
		local open = shops[plot]
		if (open == nil or open.Sealed == true) and windowId ~= nil and not WindowService.IsBroken(windowId) and (intactDoorEject() or ShopInside.Enabled()) and not glassExitWalks(plot) then
			for _, player in ejectFrom(plot, owner, notKept(plot)) do
				notice(player, "NotYourShop", MESSAGES.NotYourShop)
				log(`{player.Name} sorti de {plot.Name} : porte intacte, ce n'est pas sa boutique`)
			end
			continue
		end
		-- Porte cassée ou boutique ouverte au vol : on entre librement jusqu'à la reconstruction, sauf un
		-- joueur interdit de voler cette boutique (défense par le propriétaire). a468 : porte intacte aussi, quand la
		-- sortie d'au-dessus est coupée (le joueur interdit sort toujours).
		local function banned(player: Player): boolean
			return banLeft(player, plot) > 0
		end
		for _, player in ejectFrom(plot, owner, banned) do
			notice(player, "RobCooldown", cooldownMessage(MESSAGES.RobCooldown, banLeft(player, plot)))
			log(`{player.Name} ressorti de {plot.Name} : interdit de la voler encore {math.ceil(banLeft(player, plot))} s`)
		end
	end
end

-- Fin d'un vol ------------------------------------------------------------------------------------------

-- Vols chez un vrai joueur seulement : un vol au bot ne prévient personne (voir l'en-tête).
local function emitEnded(theft: Theft, result: TheftResult, reason: string)
	local victim = theft.Victim
	if victim == nil then
		return
	end
	for _, listener in table.clone(endedListeners) do
		task.spawn(listener, theft.Thief, victim, theft.ItemId, result, reason)
	end
end

-- L'objet tenu revient à sa place chez la victime : présentoir, ou sol pour un objet sous antivol (vague 31 : son
-- antivol a continué de courir).
local function restore(theft: Theft)
	local victim = theft.Victim
	local floorApi = Floor
	if theft.Floor then
		if victim and floorApi then
			floorApi.ReleaseFloorItem(victim, theft.Uid)
		end
	else
		releaseItem(theft.Plot, victim, theft.Uid, theft.Thief)
	end
end

-- Échec : l'objet revient sur son présentoir (le profil de la victime n'a jamais changé).
local function returnItem(theft: Theft, reason: string)
	if thefts[theft.Thief] ~= theft then
		return
	end
	thefts[theft.Thief] = nil
	local victim = theft.Victim
	restore(theft)
	local name = itemName(theft.ItemId)
	if victim and present(victim) then
		Net.Server.TheftAlert:Fire(victim, false)
		notify(victim, string.format(if theft.Floor then MESSAGES.FloorReturned else MESSAGES.Returned, name), "Info")
	end
	if reason ~= "Left" and reason ~= "NoRoom" then
		notify(theft.Thief, string.format(MESSAGES.Lost, name), "Alert")
	end
	local back = if theft.Floor then "revient au sol" else `revient sur le présentoir {theft.Slot}`
	log(`vol de {theft.Thief.Name} chez {if victim then victim.Name else "le bot"} raté ({reason}) : {theft.ItemId} {back}`)
	emitEnded(theft, "Returned", reason)
end

-- Fait échouer le vol : le portage finit (CarryService prévient onCarryEnded, qui rend l'objet). Si
-- le portage avait déjà disparu, l'objet est rendu ici.
local function abandon(theft: Theft, reason: string)
	pcall(CarryService.Fail, theft.Thief, reason)
	if thefts[theft.Thief] == theft then
		returnItem(theft, reason)
	end
end

-- Voleur frappé par tous (Cantin 11/12, Services/PvP/RobRules) --------------------------------------------------------
--
-- Features.ThiefHitByAnyone / …Dev : frappé hors de la boutique volée par un autre que le propriétaire
-- (BatService, usage « Thief »), le voleur d'un vrai joueur lâche l'objet (CarryService.DropStolen ; OnCarryEnded
-- « Dropped ») : le vol passe dans `dropped`, l'objet reste tenu chez la victime (profil inchangé, présentoir vide) et le
-- vol finit pour les écouteurs (OnTheftEnded « Returned », raison « Dropped »). Puis, une seule de ces fins :
--   - ramassé par le propriétaire (RobRules.Recover, BatService.GrabDropped) : retiré du sol, de retour sur son présentoir ;
--   - ramassé par un autre (OnCarryStarted, même payload) : il devient le voleur (même vol : mêmes contrôles au dépôt,
--     trajet compté depuis la reprise ; TheftAlert, OnTheftStarted) ;
--   - pas ramassé en Bat.DroppedLifetime s (OnDropExpired) : de retour sur son présentoir ;
--   - victime partie : retiré du sol (CarryService.RemoveDrop), rendu comme pour « VictimLeft ».
-- Jamais deux exemplaires : l'objet ne change de profil qu'au dépôt (transfert sûr, inchangé) ; jamais perdu : chaque fin
-- le rend ou le garde tenu. Le vol au bot ne change pas (coupé pour lui).

-- `target` porte un objet volé à un vrai joueur et n'est plus dans la boutique volée.
local function isOutsideRobbedShop(target: Player): boolean
	local theft = thefts[target]
	local root = rootOf(target)
	if theft == nil or theft.Victim == nil or root == nil then
		return false
	end
	local bounds = refsFor(theft.Plot).Bounds
	return bounds == nil or not ShopInside.Contains(theft.Plot, bounds, root.Position)
end

-- L'objet du vol `theft` vient de tomber au sol (ThiefHitByAnyone).
local function dropTheft(theft: Theft)
	thefts[theft.Thief] = nil
	dropped[theft.Payload] = theft
	local victim = theft.Victim :: Player
	local name = itemName(theft.ItemId)
	if present(victim) then
		Net.Server.TheftAlert:Fire(victim, false)
		notify(victim, string.format(MESSAGES.DroppedVictim, name), "Alert")
	end
	notify(theft.Thief, string.format(MESSAGES.DroppedThief, name), "Alert")
	log(`vol de {theft.Thief.Name} chez {victim.Name} : {theft.ItemId} tombé au sol (frappé par un autre joueur)`)
	emitEnded(theft, "Returned", "Dropped")
end

-- L'objet au sol du vol `theft` revient chez la victime (reprise par elle, fin du temps au sol, départ).
local function restoreDropped(theft: Theft, why: string)
	restore(theft)
	local victim = theft.Victim :: Player
	if present(victim) then
		notify(victim, string.format(if theft.Floor then MESSAGES.FloorReturned else MESSAGES.Returned, itemName(theft.ItemId)), "Info")
	end
	log(`{theft.ItemId} de {victim.Name}, au sol, rentre chez lui ({why})`)
end

-- RobRules.Recover : le propriétaire ramasse son objet au sol (BatService a déjà vérifié portée, maintien, mains vides).
local function recoverDrop(owner: Player, dropId: string): boolean
	local payload = CarryService.GetDrop(dropId)
	local theft = if payload then dropped[payload] else nil
	if theft == nil or theft.Victim ~= owner or CarryService.RemoveDrop(dropId) == nil then
		return false
	end
	dropped[payload] = nil
	restoreDropped(theft, "repris par son propriétaire")
	return true
end

-- Ramassé au sol par un autre (CarryService.PickUpDrop, même payload) : il devient le voleur.
local function onCarryStarted(player: Player, payload: any)
	local theft = if type(payload) == "table" then dropped[payload] else nil
	if theft == nil then
		return
	end
	dropped[payload] = nil
	local victim = theft.Victim :: Player
	local root = rootOf(player)
	if player == victim or not present(victim) or root == nil or thefts[player] ~= nil then
		-- Le propriétaire (sans RobRules.Recover) ou un vol qui ne peut pas reprendre : l'objet rentre chez lui, le
		-- portage finit après les autres écouteurs (même ordre que d'habitude : début, puis fin).
		restoreDropped(theft, `ramassé par {player.Name}, vol pas repris`)
		task.defer(function()
			if CarryService.GetPayload(player) == payload then
				CarryService.FailNoDrop(player, "Recovered")
			end
		end)
		return
	end
	theft.Thief = player
	theft.StartedAt = os.clock()
	theft.From = root.Position -- contrôle du dépôt depuis la reprise
	thefts[player] = theft
	local name = itemName(theft.ItemId)
	fireActiveAlert(victim, player, theft.ItemId)
	notify(victim, string.format(MESSAGES.Stealing, player.DisplayName, name), "Alert")
	notify(player, string.format(MESSAGES.Grabbed, name), "Info")
	log(`{player.Name} ramasse au sol {theft.ItemId} ({theft.Uid}) de {victim.Name} : il en devient le voleur`)
	for _, listener in table.clone(startedListeners) do
		task.spawn(listener, player, victim, theft.ItemId)
	end
end

-- Pas ramassé à temps (CarryService.OnDropExpired) : de retour chez la victime.
local function onDropExpired(_dropId: string, payload: any, _position: Vector3)
	local theft = if type(payload) == "table" then dropped[payload] else nil
	if theft then
		dropped[payload] = nil
		restoreDropped(theft, "resté au sol")
	end
end

-- Victime partie : ses objets au sol quittent le sol (personne ne doit plus les porter) et sont rendus.
local function forgetDropped(victim: Player)
	for payload, theft in table.clone(dropped) do
		if theft.Victim == victim then
			dropped[payload] = nil
			local dropId = CarryService.DropIdOf(payload)
			if dropId then
				CarryService.RemoveDrop(dropId)
			end
			restoreDropped(theft, "départ de la victime")
		end
	end
end

local function onCarryEnded(player: Player, payload: any, result: string, reason: string)
	if type(payload) ~= "table" or payload.Kind ~= "PlayerItem" then
		return
	end
	local theft = thefts[player]
	if theft == nil or theft.Payload ~= payload then
		return -- déjà réglé (dépôt) : rien à rendre
	end
	if result == "Dropped" and theft.Victim ~= nil then
		dropTheft(theft) -- ThiefHitByAnyone : tombé au sol (seul CarryService.DropStolen lâche un objet volé)
		return
	end
	-- Toute autre fin (batte, mort, départ, anomalie… et un Consume qui ne vient pas d'ici) : l'objet revient.
	returnItem(theft, reason)
end

-- Dépôt : transfert sûr (voir l'en-tête). Sans yield.
local function deposit(theft: Theft, root: BasePart)
	local thief, victim = theft.Thief, theft.Victim
	if not present(thief) or (victim and not present(victim)) or (victim == nil and not isBotPlot(theft.Plot)) then
		return -- le départ (du bot compris) va annuler le vol
	end
	local thiefData = DataService.Get(thief)
	local victimData = if victim then DataService.Get(victim) else nil
	if thiefData == nil or (victim and victimData == nil) then
		return -- profil en cours de libération : le départ va annuler le vol
	end
	-- Contrôle des déplacements tout de suite (DEV-060), sans attendre le suivant, et du trajet depuis la
	-- prise (à la vitesse réelle du voleur) : un téléport dans sa propre DepositZone ou un speed hack
	-- entre deux boutiques proches sont vus avant le transfert. Sanctionné : le portage vient d'échouer.
	if not AntiCheatService.Verify(thief, theft.From, theft.StartedAt) then
		if thefts[thief] == theft then
			returnItem(theft, "Anomaly")
		end
		return
	end
	local elapsed = os.clock() - theft.StartedAt
	local offset = root.Position - theft.From
	local distance = Vector3.new(offset.X, 0, offset.Z).Magnitude -- à l'horizontale : sauter d'un étage est permis
	if distance > MAX_ESCAPE_SPEED * (elapsed + ESCAPE_MARGIN) then
		CarryService.ReportAnomaly(thief, `objet volé déposé à {math.round(distance)} studs en {math.round(elapsed * 10) / 10} s`)
		if thefts[thief] == theft then
			returnItem(theft, "Anomaly")
		end
		return
	end
	if CarryService.GetPayload(thief) ~= theft.Payload then
		warn(`[PvPService] {thief.Name} : le portage n'est plus celui du vol, objet rendu`)
		abandon(theft, "Anomaly")
		return
	end
	-- L'objet est toujours le même : dans le profil de la victime et tenu chez elle, ou tenu chez le bot.
	local entry = if victimData then victimData.Items[theft.Uid] else nil
	local bot = Bot
	local floorApi = Floor
	local same: boolean
	if theft.Floor then
		-- Vague 31 : l'objet sous antivol est toujours dans le profil de la victime et porté depuis son sol.
		same = victim ~= nil and entry ~= nil and entry.Id == theft.ItemId and floorApi ~= nil and floorApi.IsFloorHeld(victim, theft.Uid)
	elseif victim and victimData then
		same = entry ~= nil and entry.Id == theft.ItemId and DisplayService.IsHeld(victim, theft.Uid)
	else
		same = bot ~= nil and bot.IsHeld(theft.Plot, theft.Uid)
	end
	if not same or thiefData.Items[theft.Uid] ~= nil then
		warn(`[PvPService] {thief.Name} : l'objet {theft.Uid} n'est plus le même chez {if victim then victim.Name else "le bot"}, vol annulé`)
		abandon(theft, "Anomaly")
		return
	end
	-- Objet sous antivol : il arrive dans l'inventaire (jamais sur un présentoir) ; sinon, présentoir ou inventaire.
	-- Vague 44 (a152, Cantin : « oui en main ») : HeldItem.DepositToHand, en main ou dans l'inventaire, jamais seul
	-- sur un présentoir ; il faut donc de la place dans l'inventaire, comme pour l'objet sous antivol.
	local toHand = HeldItem.DepositToHand == true
	local room = if theft.Floor or toHand then DisplayService.HasInventoryRoom(thief) else DisplayService.HasRoom(thief)
	-- Décision de Cantin du 14/12 (Features.CarryNeverLost / …Dev, lu à chaque dépôt) : place prise pendant le portage (la
	-- prise la vérifiait), l'objet est déposé quand même, au-delà de Balance.Display.InventoryMax s'il va dans l'inventaire.
	-- Shared/LiveFeatures absent (faux arbre d'un banc) ou coupé : comme avant (rendu à la victime).
	if not room then
		local okLive, live = pcall(function(): any
			return require(Shared.LiveFeatures)
		end)
		if okLive and type(live) == "table" and live.On("CarryNeverLost") == true then
			room = true
			log(`{thief.Name} : plus de place, {theft.ItemId} déposé quand même au-delà du plafond (CarryNeverLost)`)
		end
	end
	if not room then
		notify(thief, if theft.Floor or toHand then MESSAGES.FullInventory else MESSAGES.Full, if theft.Floor or toHand then require(Shared.InventoryFullAlert).KindFor("Warning") else "Warning") -- L-842
		abandon(theft, "NoRoom")
		return
	end

	-- Transfert, d'un seul tenant.
	thefts[thief] = nil
	if theft.Floor and victim and victimData and floorApi then
		floorApi.TakeFloorItem(victim, theft.Uid)
		victimData.Items[theft.Uid] = nil
	elseif victim and victimData then
		DisplayService.TakeHeld(victim, theft.Uid)
		victimData.Items[theft.Uid] = nil
	elseif bot then
		bot.TakeHeld(theft.Plot, theft.Uid, thief) -- le bot n'a pas de profil : il le remplacera plus tard
	end
	-- La mutation suit l'objet (DEV-131), comme sa zone. Objet du bot : zone du catalogue, sans mutation.
	local def = Items.ById[theft.ItemId]
	local zone = if entry then entry.Zone elseif def then def.Zone else nil
	local mutation = Mutations.Sanitize(if entry then entry.Mutation else nil)
	-- Vague 31 (L-112, décision a105) : un objet volé pendant son antivol redevient un objet sous antivol chez le
	-- voleur, dans son inventaire ; l'attente repart de zéro à sa pose au sol (UnlockAt et Spot non recopiés).
	thiefData.Items[theft.Uid] = {
		Id = theft.ItemId,
		Source = "PvP",
		At = os.time(),
		Zone = zone,
		Mutation = mutation,
		Weight = if entry then entry.Weight else nil, -- vague 62 (a203) : le poids suit l'objet, comme sa mutation
		Odds = if entry then entry.Odds else nil, -- Cantin 21/12 (Shared/KeptOdds) : le « 1 IN N » de son ouverture aussi
		Coveted = if entry then entry.Coveted else nil, -- L-1007 : vols comptés de l'objet, compteur tenu par CovetedService
		AntiTheft = if theft.Floor then true else nil,
	}
	local afterSteal = PvPService.AfterSteal
	if victim and afterSteal then -- L-1002 : une erreur ici ne touche jamais au vol
		local hooked, hookErr = pcall(afterSteal :: any, thief, victim, thiefData.Items[theft.Uid])
		if not hooked then
			warn(`[PvPService] AfterSteal ({theft.ItemId}) : {hookErr}`)
		end
	end
	local slot = if theft.Floor or toHand then nil else DisplayService.PlaceAuto(thief, theft.Uid, root.Position)
	CarryService.Consume(thief, "Deposited")
	-- Vague 50 (a158) : l'arrivée en zone safe (UI_Escape, remote ItemSecured, a154) part aussi pour un objet volé
	-- à un joueur ou au bot et déposé chez soi ; une fois par dépôt (le vol est déjà retiré de `thefts`).
	-- a502 : avec son revenu, celui de la boutique (mutation et poids compris, comme InventoryService.incomeOf).
	local stolen = thiefData.Items[theft.Uid]
	local okIncome, income = pcall(function(): number
		return Formulas.RoundIncome(
			Formulas.ItemIncome(theft.ItemId) * Mutations.IncomeMultiplier(stolen.Mutation, stolen.Weight)
		)
	end)
	local secured, securedErr = pcall(function()
		-- a521 (L-405) : et son poids (Card.Weight) ; pas de coup de chance pour un objet volé.
		-- L-999 : "Player" = volé à un joueur (ou au bot) : l'écran d'arrivée garde sa carte, pas le bandeau des magasins.
		Net.Server.ItemSecured:Fire(thief, theft.ItemId, if okIncome then income else nil, stolen.Weight, nil, "Player")
	end)
	if not secured then
		warn(`[PvPService] ItemSecured vers {thief.Name} : {securedErr}`)
	end
	local inHand = false
	if toHand then
		local module = script.Parent:FindFirstChild("HeldItemService") -- require protégé : bancs sans lui
		local ok, given = pcall(function()
			return module ~= nil and (require(module :: ModuleScript) :: any).Give(thief, theft.Uid) == true
		end)
		if not ok then
			warn(`[PvPService] HeldItemService.Give ({thief.Name}, {theft.Uid}) : {given}`)
		end
		inHand = ok and given == true
	end

	-- Un vol au bot ne compte pas pour les classements (en-tête).
	if victim then
		local lifetime = (thiefData :: any).Lifetime
		if type(lifetime) == "table" and type(lifetime.Steals) == "number" then
			lifetime.Steals += 1
		else
			warn(`[PvPService] {thief.Name} : Lifetime absent du profil, vol non compté`)
		end
		Net.Server.TheftAlert:Fire(victim, false)
	end
	local name = itemName(theft.ItemId)
	if theft.Floor then
		notify(thief, string.format(MESSAGES.StolenLocked, name), "Info")
	elseif toHand then
		notify(thief, string.format(if inHand then MESSAGES.StolenToHand else MESSAGES.StolenToBag, name), "Info")
	elseif slot then
		notify(thief, string.format(MESSAGES.Stolen, name, Format.income(theft.Payload.Income)), "Info")
	else
		notify(thief, string.format(MESSAGES.StolenToInventory, name), "Info")
	end
	-- Les deux sauvegardes tout de suite, plutôt qu'à la sauvegarde automatique. Éteint : lancées ensemble (chacune dans
	-- sa tâche, ordre non garanti) ; un arrêt brutal du serveur entre les deux peut créer un écart. Cantin 09/12
	-- (StealSaveVictimFirst) : la victime écrite et confirmée avant le voleur, dans une file à part (PvP/VictimFirst).
	local queue = if victimFirstOn() then victimFirstQueue() else nil
	if victim then
		notify(victim, string.format(MESSAGES.Robbed, thief.DisplayName, name), "Alert")
		Announce.steal(thief, victim, theft.ItemId, Format.income(theft.Payload.Income)) -- a254 : aux autres joueurs
		if queue == nil then
			DataService.Save(victim)
		end
	end
	if queue then
		queue.Push(victim, thief, theft.Uid)
	else
		DataService.Save(thief)
	end
	local where = if slot then `présentoir {slot}` else "inventaire"
	if victim then
		log(`{thief.Name} a volé {theft.ItemId} ({theft.Uid}) à {victim.Name} : {where}`)
	else
		log(`{thief.Name} a volé {theft.ItemId} ({theft.Uid}) au bot : {where}`)
	end
	emitEnded(theft, "Stolen", "Deposited")
end

-- Prise ------------------------------------------------------------------------------------------------------

-- Partie commune aux prises sur un présentoir et au sol (vague 31) : la boutique, les deux joueurs, le
-- voleur (mains vides, interdiction, boutique, vivant, dans Bounds). nil si tout va.
local function shopRefusal(player: Player, plot: Model): (string?, string?, string?)
	local victim = PlotService.GetOwner(plot) -- nil : boutique libre, ou celle du bot
	if victim == nil and not isBotPlot(plot) then
		return "boutique libre", nil, nil
	end
	if victim == player then
		return "sa propre boutique", nil, nil
	end
	-- L-981 : aucune prise, au présentoir ni au sol, quelle que soit l'ouverture (porte cassée, intrus resté dedans, mini-jeu
	-- du verrou). Un vol déjà parti ne repasse pas ici : il continue.
	local shield = if victim then shieldLeft(plot) else 0
	if shield > 0 then
		return "boutique sous bouclier (L-981)", "BaseShield", string.format(BaseShield.Messages.Refused, BaseShield.FormatTime(shield))
	end
	local shop = shops[plot]
	if shop == nil or shop.Victim ~= victim then
		return "boutique fermée (porte intacte ou reconstruite)", nil, nil
	end
	if shop.Sealed == true and not (shop.Inside ~= nil and shop.Inside[player] == true) then
		return "porte reconstruite : il faut la recasser", nil, nil
	end
	if not present(player) or (victim and not present(victim)) then
		return "départ en cours", nil, nil
	end
	local victimData = if victim then DataService.Get(victim) else nil
	if DataService.Get(player) == nil or (victim and victimData == nil) then
		return "profil pas chargé", nil, nil
	end
	if thefts[player] or isCarrying(player) then
		return "mains pleines", nil, nil
	end
	if tutorialSafe(victim) then
		return "victime dans son tuto (L-824)", "TutorialSafe", MESSAGES.TutorialSafe
	end
	if loadingSafe(victim) then
		return "victime encore en chargement (ShopHiddenWhileLoading)", "LoadingSafe", MESSAGES.LoadingSafe
	end
	if beginnerSafe(victim) then
		return "victime débutante (BeginnerRobShield)", "BeginnerSafe", MESSAGES.BeginnerSafe
	end
	local left = banLeft(player, plot)
	if left > 0 then
		return `interdit de voler cette boutique encore {math.ceil(left)} s (sorti par le propriétaire ou mort dedans)`,
			"RobCooldown",
			cooldownMessage(MESSAGES.RobCooldown, left)
	end
	if PlotService.GetPlot(player) == nil then
		return "pas de boutique", "NoShop", MESSAGES.NoShop
	end
	local root = rootOf(player)
	if root == nil then
		return "pas de personnage vivant", nil, nil
	end
	local refs = refsFor(plot)
	local bounds = refs.Bounds
	if bounds == nil then
		return "boutique sans volume Bounds", nil, nil
	end
	if not ShopInside.Contains(plot, bounds, root.Position) then
		return "hors du volume Bounds", nil, nil
	end
	return nil, nil, nil
end

-- L-981 : accroche BreakerSteals, seulement pour celui qui a cassé la porte de ce braquage ; false = prise refusée.
local function breakerSteals(player: Player, plot: Model, victim: Player?, taken: boolean): boolean
	local hook, shop = PvPService.BreakerSteals, shops[plot]
	if hook == nil or victim == nil or shop == nil or shop.BrokenBy ~= player.UserId then
		return true
	end
	local ok, allowed = pcall(hook, player, plot, taken)
	if not ok then
		warn(`[PvPService] BreakerSteals : {allowed}`)
		return true
	end
	return allowed ~= false
end

-- Cantin 21/12 (Features.DisplayGlass) : `player` a-t-il le droit de voler dans `plot` en ce moment, là où il est ? Mêmes règles
-- que la prise (boutique ouverte, dedans, mains vides, ni interdit, ni victime protégée) ; refus dit au joueur, sauf `quiet`.
-- Lu par DisplayGlassService avant chaque coup sur une vitre.
function PvPService.CanRobInside(player: Player, plot: Model, quiet: boolean?): boolean
	local reason, key, message = shopRefusal(player, plot)
	if reason and key and message and not quiet then
		notice(player, key, message)
	end
	return reason == nil
end

-- Vague 51 (a165) : tolérance au retard du réseau, la même que les rayons (StoreHeistService.ReachPad :
-- min(WalkSpeed × (ping + Balance.Heist.ReachLatencyPad), plafond), lus sur le serveur). require protégé et
-- fait au premier besoin (pas de boucle de require au démarrage) : sans StoreHeistService (bancs), 0.
local reachPadOf: ((Player, Humanoid?) -> number)? = nil
local reachPadSearched = false
local function stealReachPad(player: Player): number
	if not reachPadSearched then
		reachPadSearched = true
		local module = script.Parent:FindFirstChild("StoreHeistService")
		if module and module:IsA("ModuleScript") then
			local ok, result = pcall(require, module)
			if ok and type(result) == "table" and type((result :: any).ReachPad) == "function" then
				reachPadOf = (result :: any).ReachPad
			end
		end
	end
	local found = reachPadOf
	if found == nil then
		return 0
	end
	local reach: (Player, Humanoid?) -> number = found
	local character = player.Character
	local humanoid: Humanoid? = if character then character:FindFirstChildOfClass("Humanoid") else nil
	local ok, pad = pcall(function(): number
		return reach(player, humanoid)
	end)
	return if ok and type(pad) == "number" and pad > 0 then pad else 0
end

-- Raison du refus d'une prise sur le présentoir `slot` de `plot` (texte pour la sortie de Studio) et,
-- pour un joueur honnête, la clé et le texte du message à lui envoyer ; nil si la prise est permise.
-- `lenient` (vague 51, comme les rayons) : début du maintien et revérifications, la distance tolère
-- stealReachPad studs de plus ; fin du maintien : stricte.
local function stealRefusal(player: Player, plot: Model, slot: number, lenient: boolean?): (string?, string?, string?)
	local reason, key, message = shopRefusal(player, plot)
	if reason then
		return reason, key, message
	end
	local victim = PlotService.GetOwner(plot)
	local victimData = if victim then DataService.Get(victim) else nil
	local root = rootOf(player) :: BasePart
	local refs = refsFor(plot)
	local attachment = refs.Slots[slot]
	if attachment == nil then
		return `présentoir {slot} absent de la boutique`, nil, nil
	end
	local distance = (root.Position - attachment.WorldPosition).Magnitude
	if distance > PvP.StealMaxDistance + (if lenient then stealReachPad(player) else 0) then
		return `trop loin ({math.round(distance * 10) / 10} studs)`, nil, nil
	end
	local exposed = exposedOf(plot, victim)
	local item = exposed[slot]
	if item == nil or (victimData and (victimData.Display[tostring(slot)] ~= item.Uid or victimData.Items[item.Uid] == nil)) then
		return "présentoir vide", nil, nil
	end
	if HeldItem.DepositToHand and not DisplayService.HasInventoryRoom(player) then -- vague 44 : il ira en main
		return "plus de place dans l'inventaire du voleur", "FullInventory", MESSAGES.FullInventory
	end
	if not DisplayService.HasRoom(player) then
		return "plus de place chez le voleur", "Full", MESSAGES.Full
	end
	return PvPService.StealBlocked(player, plot, slot) -- Cantin 21/12 (Features.DisplayGlass) : objet encore sous sa vitre
end

-- Vague 31 (L-112) : refus d'une prise de l'objet sous antivol `uid` posé au sol de `plot`. Mêmes règles que
-- le présentoir (shopRefusal, PvP.StealMaxDistance de l'objet), plus : un vrai joueur (le bot n'a rien au
-- sol), l'antivol court encore (UnboxService.IsStealable), et de la place dans l'inventaire du voleur
-- (l'objet y arrive sous antivol). L'objet au sol est volable par décision de Cantin.
local function floorRefusal(player: Player, plot: Model, uid: string): (string?, string?, string?)
	local api = Floor
	if api == nil then
		return "objets au sol coupés (UnboxService absent)", nil, nil
	end
	local reason, key, message = shopRefusal(player, plot)
	if reason then
		return reason, key, message
	end
	local victim = PlotService.GetOwner(plot)
	if victim == nil then
		return "boutique du bot : aucun objet au sol", nil, nil
	end
	local item = api.GetFloorItem(victim, uid)
	if item == nil or not api.IsStealable(victim, uid) then
		return "aucun objet sous antivol de ce nom au sol (absent, porté ou débloqué)", nil, nil
	end
	local root = rootOf(player) :: BasePart
	local distance = (root.Position - item.Position).Magnitude
	if HugeItems ~= nil then
		local ok, d = pcall(HugeItems.GrabDistance, root.Position, item.Position, item.BoxCFrame, item.BoxSize)
		if ok and type(d) == "number" and d == d then
			distance = d
		end
	end
	if distance > PvP.StealMaxDistance then
		return `trop loin ({math.round(distance * 10) / 10} studs)`, nil, nil
	end
	if not DisplayService.HasInventoryRoom(player) then
		return "plus de place dans l'inventaire du voleur", "FullInventory", MESSAGES.FullInventory
	end
	return nil, nil, nil
end

local beginTheft: (
	thief: Player,
	victim: Player?,
	plot: Model,
	slot: number,
	uid: string,
	def: Items.Item,
	income: number,
	mutation: Mutations.Mutation?,
	floor: boolean,
	root: BasePart
) -> ()

local function grant(thief: Player, victim: Player?, plot: Model, slot: number, uid: string)
	local item = exposedOf(plot, victim)[slot]
	local def = if item then Items.ById[item.ItemId] else nil
	local root = rootOf(thief)
	if item == nil or item.Uid ~= uid or def == nil or root == nil then
		refuse(thief, "StealItem", "objet changé pendant le maintien")
		return
	end
	local bot = Bot
	local held = if victim then DisplayService.Hold(victim, uid) ~= nil else bot ~= nil and bot.Hold(plot, uid, thief)
	if not held then
		refuse(thief, "StealItem", "DisplayService.Hold (ou BotService.Hold) a refusé")
		return
	end
	-- Mutation de l'objet (DEV-131) : sur BB_Carry pendant la fuite (le revenu d'item.Income la compte déjà).
	local victimData = if victim then DataService.Get(victim) else nil
	local victimEntry = if victimData then victimData.Items[uid] else nil
	local mutation = if victimEntry then Mutations.Sanitize(victimEntry.Mutation) else nil
	beginTheft(thief, victim, plot, slot, uid, def, item.Income, mutation, false, root)
end

-- Vague 31 (L-112) : prise de l'objet sous antivol `uid` au sol de `victim` (floorRefusal déjà passé).
local function grantFloor(thief: Player, victim: Player, plot: Model, uid: string)
	local api = Floor
	local item = if api then api.GetFloorItem(victim, uid) else nil
	local def = if item then Items.ById[item.ItemId] else nil
	local root = rootOf(thief)
	if api == nil or item == nil or def == nil or root == nil then
		refuse(thief, "StealFloorItem", "objet changé pendant le maintien")
		return
	end
	if not api.HoldFloorItem(victim, uid) then
		refuse(thief, "StealFloorItem", "UnboxService.HoldFloorItem a refusé")
		return
	end
	local victimData = DataService.Get(victim)
	local victimEntry = if victimData then victimData.Items[uid] else nil
	local mutation = if victimEntry then Mutations.Sanitize(victimEntry.Mutation) else nil
	beginTheft(thief, victim, plot, 0, uid, def, item.Income, mutation, true, root)
end

-- Vague 62 (a203) : poids de l'objet `uid` de la victime (Items[uid].Weight), nil sans profil (bot) ou sans poids.
local function victimWeight(victim: Player?, uid: string): number?
	local data = if victim then DataService.Get(victim) else nil
	local entry = if data then data.Items[uid] else nil
	return if entry then entry.Weight else nil
end

-- L'objet tenu (présentoir ou sol) part sur la tête du voleur : portage, alertes, écouteurs.
beginTheft = function(
	thief: Player,
	victim: Player?,
	plot: Model,
	slot: number,
	uid: string,
	def: Items.Item,
	income: number,
	mutation: Mutations.Mutation?,
	floor: boolean,
	root: BasePart
)
	local payload: PlayerItemPayload = {
		Kind = "PlayerItem",
		ItemUid = uid,
		ItemId = def.Id,
		Rarity = def.Rarity,
		Income = income,
		VictimUserId = if victim then victim.UserId else 0, -- 0 : le bot (personne ne le défend à la batte)
		SlotIndex = slot, -- 0 : objet pris au sol (vague 31)
		Mutation = mutation,
		Weight = victimWeight(victim, uid), -- vague 62 (a203) : affiché sur BB_Carry (Weight)
	}
	local theft: Theft = {
		Thief = thief,
		Victim = victim,
		Plot = plot,
		Uid = uid,
		ItemId = def.Id,
		Slot = slot,
		Floor = floor,
		Payload = payload,
		StartedAt = os.clock(),
		From = root.Position,
	}
	thefts[thief] = theft
	local ok, started = pcall(CarryService.StartCarry, thief, payload)
	if not ok or started ~= true then
		thefts[thief] = nil
		local api = Floor
		if floor and victim and api then
			api.ReleaseFloorItem(victim, uid)
		else
			releaseItem(plot, victim, uid, thief)
		end
		if not ok then
			warn(`[PvPService] CarryService.StartCarry : {started}`)
		end
		refuse(thief, if floor then "StealFloorItem" else "StealItem", "CarryService a refusé le portage")
		return
	end
	local name = itemName(def.Id)
	if victim then
		fireActiveAlert(victim, thief, def.Id)
		notify(victim, string.format(MESSAGES.Stealing, thief.DisplayName, name), "Alert")
	end
	notify(thief, string.format(MESSAGES.Grabbed, name), "Info")
	local whose = if victim then `de {victim.Name}` else "du bot"
	local where = if floor then "au sol (sous antivol)" else `sur le présentoir {slot}`
	log(`{thief.Name} prend {def.Id} ({uid}) {where} {whose}`)
	if victim then
		breakerSteals(thief, plot, victim, true)
		for _, listener in table.clone(startedListeners) do
			task.spawn(listener, thief, victim, def.Id)
		end
	end
end

-- Le maintien `hold` ne tient plus : objet parti ou changé, maintien pas conclu à temps, ou prise refusée (distance souple au
-- présentoir). L-1051 : un maintien fini attend sans délai à lui, ceux d'avant lui ont le leur.
local function holdLost(player: Player, hold: Hold, now: number): boolean
	if now - hold.StartedAt > PvP.StealGrabTime + HOLD_EXPIRY and not (hold.Done and firstComeOn()) then
		return true
	end
	if hold.Floor then
		return floorRefusal(player, hold.Plot, hold.Uid) ~= nil
	end
	local exposed = exposedOf(hold.Plot, hold.Victim)[hold.Slot]
	return exposed == nil or exposed.Uid ~= hold.Uid or stealRefusal(player, hold.Plot, hold.Slot, true) ~= nil
end

-- L-1051 : un autre a-t-il commencé ce même objet avant `hold`, et le tient-il encore ? Qui ne le tient plus perd sa place ici.
local function behindAnother(hold: Hold, now: number): boolean
	for other, theirs in table.clone(holds) do
		if theirs.Order < hold.Order and theirs.Plot == hold.Plot and theirs.Uid == hold.Uid then
			if not holdLost(other, theirs, now) then
				return true
			end
			holds[other] = nil
		end
	end
	return false
end

-- L'objet du maintien `hold` va à `player`. L-1051 : les autres maintiens sur cet objet tombent, avec un mot.
local function takeHeld(player: Player, hold: Hold)
	local plot, victim = hold.Plot, hold.Victim
	holds[player] = nil
	if not hold.Floor then
		grant(player, victim, plot, hold.Slot, hold.Uid)
	elseif victim then
		grantFloor(player, victim, plot, hold.Uid)
	end
	if thefts[player] == nil then
		return -- pas pris : l'objet reste aux suivants
	end
	if hold.Quick then
		PvPService.QuickGrab(player, true, plot)
	end
	if not firstComeOn() then
		return
	end
	for other, theirs in table.clone(holds) do
		if theirs.Plot == plot and theirs.Uid == hold.Uid then
			holds[other] = nil
			notice(other, "GrabbedFirst", string.format(MESSAGES.GrabbedFirst, player.DisplayName))
		end
	end
end

-- Maintien fini, règles de la fin déjà vérifiées : l'objet est pris, sauf si un autre l'a commencé avant (L-1051 : il attend).
local function finishHold(player: Player, hold: Hold)
	if firstComeOn() and behindAnother(hold, os.clock()) then
		hold.Done = true
		return
	end
	takeHeld(player, hold)
end

-- L-1051, 10 fois par seconde : les maintiens finis dont c'est le tour, aux règles de la fin du maintien.
local function serveHolds(now: number)
	for player, hold in table.clone(holds) do
		if holds[player] ~= hold or not hold.Done or behindAnother(hold, now) then
			continue
		end
		local plot = hold.Plot
		local reason: string?, key: string?, message: string? = nil, nil, nil
		if hold.Floor then
			reason, key, message = floorRefusal(player, plot, hold.Uid)
		else
			reason, key, message = stealRefusal(player, plot, hold.Slot)
		end
		if reason == nil and not AntiCheatService.Verify(player) then
			reason = "déplacement sanctionné par l'anti-triche (audit 9.8)"
		elseif reason == nil and hold.Quick and not PvPService.QuickGrab(player, false, plot) then
			reason = "plus de prise Quick Grab"
		elseif reason == nil and not breakerSteals(player, plot, hold.Victim, false) then
			reason = "casseur de la porte sous bouclier, averti (L-981)"
		end
		if reason then
			holds[player] = nil
			refuse(player, "Prise en attente", reason)
			if key and message then
				notice(player, key, message)
			end
		else
			takeHeld(player, hold)
		end
	end
end

local function openHold(player: Player, plot: Model, victim: Player?, slot: number, uid: string, floor: boolean): Hold
	holdCount += 1
	local hold: Hold = {
		Plot = plot,
		Victim = victim,
		Slot = slot,
		Uid = uid,
		StartedAt = os.clock(),
		Floor = floor,
		Order = holdCount,
		UnderLock = GlassExit ~= nil and GlassExit.Locked(plot, Workspace:GetServerTimeNow()) == true,
	}
	holds[player] = hold
	return hold
end

-- StealItem(plotIndex, slotIndex, phase) : début, fin ou annulation du maintien ; sans phase : refusé (voir
-- l'en-tête).
local function onStealItem(player: Player, plotIndex: number, slotIndex: number, phase: string?)
	local what = `StealItem({plotIndex}, {slotIndex})`
	local plot = PlotService.GetPlotByIndex(plotIndex)
	if plot == nil then
		refuse(player, what, "boutique inconnue")
		return
	end
	if phase == nil or not HOLD_PHASES[phase] then
		refuse(player, what, `étape de maintien absente ou inconnue « {phase or "aucune"} »`)
		return
	end
	local hold = holds[player]
	local matching = hold ~= nil and not hold.Floor and hold.Plot == plot and hold.Slot == slotIndex
	if hold and hold.Done and matching and firstComeOn() and not (hold.Quick and phase == "Cancel") then
		return -- L-1051 : maintien déjà fini, il attend son tour (Quick Grab : tant qu'il reste appuyé)
	end
	if phase == "Cancel" then -- a265 : relâché avant la fin, maintien vidé tout de suite
		if matching then
			holds[player] = nil
		end
		return
	end
	lowerShield(player, "prise d'un objet") -- Cantin 18/12 : une action de jeu lève sa propre protection
	if not AntiCheatService.Verify(player) then
		refuse(player, what, "déplacement sanctionné par l'anti-triche (audit 9.8)")
		return
	end
	-- Vague 51 : souple au premier appel (début du maintien), stricte au second (fin du maintien).
	local starting = phase == "Begin"
	local reason, key, message = stealRefusal(player, plot, slotIndex, starting)
	if reason then
		if hold and hold.Plot == plot and hold.Slot == slotIndex then
			holds[player] = nil
		end
		refuse(player, what, reason)
		if key and message then
			notice(player, key, message)
		end
		return
	end
	local victim = PlotService.GetOwner(plot) -- nil : le bot (stealRefusal l'a vérifié)
	if not breakerSteals(player, plot, victim, false) then
		holds[player] = nil
		refuse(player, what, "casseur de la porte sous bouclier, averti (L-981)")
		return
	end
	local uid = exposedOf(plot, victim)[slotIndex].Uid
	local now = os.clock()
	-- a265 : un "Begin" n'est jamais une fin, il rouvre le maintien à zéro (plus bas).
	if phase ~= "Begin" and hold and hold.Plot == plot and hold.Slot == slotIndex and hold.Uid == uid then
		local elapsed = now - hold.StartedAt
		if elapsed + GRAB_TIME_TOLERANCE >= PvP.StealGrabTime then
			finishHold(player, hold)
		else
			-- Comme a263 (StoreHeistService) : maintien vidé, sinon un nouvel « End » passait sans nouvel appui.
			holds[player] = nil
			refuse(player, what, `maintien trop court ({math.round(elapsed * 100) / 100} s sur {PvP.StealGrabTime} s)`)
		end
		return
	end
	if phase == "End" then
		refuse(player, what, "fin de maintien sans début ouvert sur cet objet") -- a265 : rien n'est donné
		return
	end
	local opened = openHold(player, plot, victim, slotIndex, uid, false)
	if PvPService.QuickGrab(player, false, plot) and stealRefusal(player, plot, slotIndex) == nil then -- L-905
		opened.Quick = true
		finishHold(player, opened)
	end
end

-- Vague 31 (L-112) : StealFloorItem(plotIndex, itemUid, phase), objet sous antivol au sol ; comme StealItem.
local function onStealFloorItem(player: Player, plotIndex: number, itemUid: string, phase: string?)
	local what = `StealFloorItem({plotIndex}, {itemUid})`
	local plot = PlotService.GetPlotByIndex(plotIndex)
	if plot == nil then
		refuse(player, what, "boutique inconnue")
		return
	end
	if phase == nil or not HOLD_PHASES[phase] then
		refuse(player, what, `étape de maintien absente ou inconnue « {phase or "aucune"} »`)
		return
	end
	local hold = holds[player]
	if hold and hold.Done and hold.Plot == plot and hold.Floor and hold.Uid == itemUid and firstComeOn() and not (hold.Quick and phase == "Cancel") then
		return -- L-1051 : comme StealItem
	end
	if phase == "Cancel" then -- a265 : relâché avant la fin, maintien vidé tout de suite
		if hold and hold.Plot == plot and hold.Floor and hold.Uid == itemUid then
			holds[player] = nil
		end
		return
	end
	lowerShield(player, "prise d'un objet au sol") -- Cantin 18/12
	if not AntiCheatService.Verify(player) then
		refuse(player, what, "déplacement sanctionné par l'anti-triche (audit 9.8)")
		return
	end
	local reason, key, message = floorRefusal(player, plot, itemUid)
	if reason then
		if hold and hold.Plot == plot and hold.Floor and hold.Uid == itemUid then
			holds[player] = nil
		end
		refuse(player, what, reason)
		if key and message then
			notice(player, key, message)
		end
		return
	end
	local victim = PlotService.GetOwner(plot) :: Player -- floorRefusal : un vrai joueur
	if not breakerSteals(player, plot, victim, false) then
		holds[player] = nil
		refuse(player, what, "casseur de la porte sous bouclier, averti (L-981)")
		return
	end
	local now = os.clock()
	-- a265 : un "Begin" n'est jamais une fin, il rouvre le maintien à zéro (plus bas).
	if phase ~= "Begin" and hold and hold.Plot == plot and hold.Floor and hold.Uid == itemUid then
		local elapsed = now - hold.StartedAt
		if elapsed + GRAB_TIME_TOLERANCE >= PvP.StealGrabTime then
			finishHold(player, hold)
		else
			-- Comme a263 (StoreHeistService) : maintien vidé, sinon un nouvel « End » passait sans nouvel appui.
			holds[player] = nil
			refuse(player, what, `maintien trop court ({math.round(elapsed * 100) / 100} s sur {PvP.StealGrabTime} s)`)
		end
		return
	end
	if phase == "End" then
		refuse(player, what, "fin de maintien sans début ouvert sur cet objet") -- a265 : rien n'est donné
		return
	end
	local opened = openHold(player, plot, victim, 0, itemUid, true)
	if PvPService.QuickGrab(player, false, plot) then -- L-905 (floorRefusal est déjà strict)
		opened.Quick = true
		finishHold(player, opened)
	end
end

-- Défense par le propriétaire ------------------------------------------------------------------------------------

-- Vague 55 (a177) : `target` casse-t-il la porte de `plot` (WindowService.IsBreaking) ? Lu prudemment : un faux
-- WindowService de banc ancien ne l'a pas.
local function breaking(plot: Model, target: Player): boolean
	local check: ((Model, Player) -> boolean)? = (WindowService :: any).IsBreaking
	return check ~= nil and check(plot, target) == true
end

-- Remplace BatService.IsIntruder : `target` est-il dans le volume Bounds de la boutique de `hitter` ?
local function isIntruder(hitter: Player, target: Player): boolean
	if hitter == target then
		return false
	end
	local plot = PlotService.GetPlot(hitter)
	local bounds = if plot then refsFor(plot).Bounds else nil
	local root = rootOf(target)
	-- Vague 55 (a177, Cantin, 2026-11-15) : ou celui qui casse sa porte, dehors devant elle (WindowService.IsBreaking).
	return (bounds ~= nil and root ~= nil and ShopInside.Contains(plot :: Model, bounds, root.Position))
		or (plot ~= nil and breaking(plot, target))
		or (plot ~= nil and isMarked(target, plot)) -- L-605 : marqué pour avoir frappé sa porte, partout
end

-- L-605 (voir « Marquage du casseur ») : un coup compté sur la porte de la boutique d'un vrai joueur marque le frappeur.
local function onWindowHit(player: Player, windowId: string, kind: string, _model: Model, _damage: number)
	if kind ~= "Plot" or not markingOn() then -- L-800 a : ou ShopAttackerMark
		return
	end
	local plot = plotOfWindow(windowId)
	local owner = if plot then PlotService.GetOwner(plot) else nil
	if plot == nil or owner == nil or owner == player or not present(player) or banLeft(player, plot) > 0 then
		return
	end
	mark(player, plot)
end

-- L-605 : 10 fois par seconde, marques finies oubliées, et prolongées tant que le marqué est dans la boutique.
local function markStep()
	for player, byPlot in table.clone(marks) do
		for plot in table.clone(byPlot) do
			if not isMarked(player, plot) then
				continue
			end
			local bounds = refsFor(plot).Bounds
			local root = rootOf(player)
			if bounds and root and ShopInside.Contains(plot, bounds, root.Position) then
				mark(player, plot)
			end
		end
	end
end

-- Vague 55 (a177) : remplace BatService.IsBotIntruder : le casseur de la porte du bot, dehors devant elle.
local function isBotIntruder(plot: Model, target: Player): boolean
	return isBotPlot(plot) and breaking(plot, target)
end

-- Vague 43 (Cantin, 2026-11-14) : porte réparée après l'éjection d'un intrus, dès que la boutique est vide.
-- Boutiques en attente : leur porte cassée se reconstruit (WindowService.Rebuild, PV max) dès que le point
-- d'attente de la reconstruction (rebuildGate : aucun non-propriétaire présent dans Bounds) est ouvert ; revu
-- tout de suite à l'éjection, puis 10 fois par seconde. Oubliées à la reconstruction, quelle qu'elle soit.
local repairWhenEmpty: { [Model]: boolean } = {}

local function tryRepair(plot: Model)
	local windowId = WindowService.GetWindowId(plot)
	if windowId == nil or not WindowService.IsBroken(windowId) then
		repairWhenEmpty[plot] = nil
		return
	end
	if not noIntruder(plot) then
		return -- il reste un intrus : la porte attend qu'il sorte ou soit éjecté (même avec ShopGlassRebuildWithInside)
	end
	repairWhenEmpty[plot] = nil
	if WindowService.Rebuild(windowId) then
		log(`{plot.Name} : porte reconstruite, plus aucun intrus après l'éjection`)
	end
end

local function repairStep()
	for plot in table.clone(repairWhenEmpty) do
		tryRepair(plot)
	end
end

-- Après un coup du défenseur de `plot` (propriétaire ou bot) : interdiction de PvP.KickRobCooldown s, sortie
-- devant la porte s'il est dedans, et le message à la cible. true s'il a été sorti ; porte cassée : elle se
-- répare dès qu'il ne reste plus d'intrus (vague 43), qu'il ait été sorti ou qu'il soit déjà dehors
-- (décision de Cantin, 2026-11-14 : « Oui, réparer »).
-- a315 (L-291) : frappé par le propriétaire (`hitter`) alors qu'il est dans Bounds, l'intrus est projeté à travers une
-- vitre (GlassThrowService, s'il est allumé) au lieu d'être posé devant la porte ; resté dedans à son relevé (vol
-- bloqué), il est posé devant la porte comme avant. Le bot ne projette pas (pas de `hitter`).
local function throwThrough(hitter: Player, target: Player, plot: Model, bounds: BasePart): boolean
	local api = Glass
	if api == nil then
		return false
	end
	local ok, thrown = pcall(api.Throw, hitter, target, plot, bounds, function(outside: boolean)
		if not present(target) then
			return
		end
		if not outside and putOut(target, plot, bounds) then
			return
		end
		local theft = thefts[target]
		local landed = rootOf(target)
		if theft and landed then
			-- Déplacement fait par le serveur : le contrôle du dépôt repart d'ici (comme putOut).
			theft.From = landed.Position
			theft.StartedAt = os.clock()
		end
	end)
	if not ok then
		warn(`[PvPService] GlassThrowService.Throw : {thrown}`)
		return false
	end
	return thrown == true
end

-- L-800 b (Features.ShopDefenseFling ; `intruderHit` : coup « Intruder » du propriétaire) : l'attaquant, pas projeté à
-- travers une vitre et les mains vides, part en ragdoll vers l'extérieur de la parcelle (du centre de Bounds vers lui ;
-- sorti devant la porte d'abord s'il était dedans), PvP.DefenseFling.Distance studs environ (BatService.Fling).
-- L-1044 (`glass` : coup passé par la vitre) : la cible est dehors, contre la vitre ; Bounds va plus loin que les murs (derrière
-- le mur du fond), et throwThrough la ferait traverser la boutique : pas de throwThrough.
local function kickOut(plot: Model, target: Player, why: string, duration: number?, hitter: Player?, intruderHit: boolean?, glass: boolean?): boolean
	local seconds = duration or robCooldown()
	-- a177 : frappé pendant qu'il casse la porte ; L-605 : ou marqué pour l'avoir frappée (lu avant ban, qui l'efface).
	local breaker = breaking(plot, target) or isMarked(target, plot)
	ban(target, plot, if breaker then `{why}, en cassant la porte` else why, seconds)
	local bounds = refsFor(plot).Bounds
	local thrown = not glass and hitter ~= nil and bounds ~= nil and throwThrough(hitter, target, plot, bounds)
	local moved = thrown or (bounds ~= nil and putOut(target, plot, bounds))
	local attack, bat = ShopAttack, BatHooks
	local fling = if bat then bat.Fling else nil
	if intruderHit and hitter and bounds and not thrown and attack and fling and attack.FlingOn() and not isCarrying(target) then
		local root, hitterRoot = rootOf(target), rootOf(hitter)
		local direction = if root
			then attack.Direction(bounds.Position, root.Position, if hitterRoot then root.Position - hitterRoot.Position else nil)
			else nil
		if direction then
			local distance, airTime = attack.FlingSettings()
			local ok, flung = pcall(fling, target, direction, distance, airTime)
			if not ok then
				warn(`[PvPService] BatService.Fling : {flung}`)
			elseif flung then
				log(`{target.Name} projeté loin de {plot.Name} par {hitter.Name} ({distance} studs visés)`)
			end
		end
	end
	local windowId = WindowService.GetWindowId(plot)
	if windowId and WindowService.IsBroken(windowId) then
		repairWhenEmpty[plot] = true
		tryRepair(plot)
	end
	if moved then
		notify(target, cooldownMessage(MESSAGES.KickedOut, seconds), "Alert")
		return true
	end
	notify(target, cooldownMessage(if breaker then MESSAGES.BreakerHit else MESSAGES.RobCooldown, seconds), "Alert")
	return false
end

-- Coup de batte réussi (BatService.OnHit, l'effet déjà appliqué : l'objet volé au frappeur est déjà revenu).
-- Seuls les coups du propriétaire sur un intrus (« Intruder ») ou sur son voleur (« Defend ») comptent ici.
local function onBatHit(hitter: Player, target: Player, usage: string, _payload: any, glass: boolean?)
	if usage ~= "Intruder" and usage ~= "Defend" then
		return
	end
	local plot = PlotService.GetPlot(hitter)
	if plot == nil or not present(target) then
		return
	end
	if kickOut(plot, target, if usage == "Intruder" then `frappé dans la boutique par {hitter.Name}` else `frappé par {hitter.Name} avec son objet`, nil, hitter, usage == "Intruder", glass) then
		notify(hitter, string.format(MESSAGES.IntruderOut, target.DisplayName), "Success")
		log(`{target.Name} sorti de {plot.Name} par son propriétaire {hitter.Name}`)
	end
end

-- Vague 37 : coup réussi du bot de la boutique `plot` (BatService.OnBotHit), même effet qu'un coup du propriétaire.
local function onBotBatHit(plot: Model, target: Player, usage: string, _payload: any)
	if (usage ~= "Intruder" and usage ~= "Defend") or not isBotPlot(plot) or not present(target) then
		return
	end
	-- Vague 42 (L-146 point 3) : pendant le tuto de la cible, BotService.KickCooldown (15 s) au lieu de 60.
	local api = Bot
	local hook = if api then api.KickCooldown else nil
	local duration: number? = nil
	if hook then
		local ok, value = pcall(hook, target)
		if ok and type(value) == "number" and value > 0 and value < math.huge then
			duration = value
		end
	end
	if kickOut(plot, target, if usage == "Intruder" then "frappé dans la boutique par le bot" else "frappé par le bot avec son objet", duration) then
		log(`{target.Name} sorti de {plot.Name} par le bot`)
	end
end

-- Mort dans la boutique d'un autre (joueur ou bot) : même interdiction sur cette boutique. Chaque mort n'est
-- comptée qu'une fois (dernier personnage vu mort).
local function onDeath(player: Player, character: Model)
	if deathSeen[player] == character or player.Character ~= character then
		return
	end
	local root = character:FindFirstChild("HumanoidRootPart")
	if root == nil or not root:IsA("BasePart") then
		return
	end
	deathSeen[player] = character
	local position = (root :: BasePart).Position
	local mine = PlotService.GetPlot(player)
	for _, plot in PlotService.GetPlots() do
		if plot == mine or (PlotService.GetOwner(plot) == nil and not isBotPlot(plot)) then
			continue
		end
		local bounds = refsFor(plot).Bounds
		if bounds and ShopInside.Contains(plot, bounds, position) then
			ban(player, plot, "mort dans la boutique")
			notify(player, cooldownMessage(MESSAGES.Eliminated, robCooldown()), "Alert")
			return
		end
	end
end

-- Humanoid.Died de chaque personnage (le Humanoid est déjà là à CharacterAdded pour un personnage R15).
local function watchCharacter(player: Player, character: Model)
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	if humanoid then
		humanoid.Died:Connect(function()
			onDeath(player, character)
		end)
	end
end

local function watchPlayer(player: Player)
	-- Cantin 18/12 (Features.ShopHiddenWhileLoading) : protégé dès l'arrivée ; boutique déjà installée : objets cachés.
	local shield = LoadingShield
	if shield ~= nil and shield.Start(player, os.clock()) then
		pcall(DisplayService.SetHidden, player, true)
		log(`{player.Name} : boutique cachée et protégée pendant son chargement`)
	end
	player.CharacterAdded:Connect(function(character: Model)
		watchCharacter(player, character)
	end)
	local character = player.Character
	if character then
		watchCharacter(player, character)
	end
end

-- Filet, 10 fois par seconde : un Humanoid arrivé après CharacterAdded, un Died manqué.
local function deathStep()
	for _, player in Players:GetPlayers() do
		local character = player.Character
		if character == nil or deathSeen[player] == character then
			continue
		end
		local humanoid = character:FindFirstChildOfClass("Humanoid")
		if humanoid and humanoid.Health <= 0 then
			onDeath(player, character)
		end
	end
end

-- Interdictions finies : attribut retiré.
local function banStep()
	for player, byPlot in table.clone(robBans) do
		for plot in table.clone(byPlot) do
			banLeft(player, plot)
		end
	end
end

-- Tick -----------------------------------------------------------------------------------------------------------

local function warnSubStep(err: any)
	warn(`[PvPService] tick : {err}\n{debug.traceback()}`)
end

-- Cantin 18/12 (Features.ShopHiddenWhileLoading), 10 fois par seconde : protections finies par le délai (ou interrupteur
-- coupé), et sortie de sa boutique (vu dans son volume Bounds, puis dehors, vivant) qui lève la protection.
local function shieldStep()
	local shield = LoadingShield
	if shield == nil then
		return
	end
	for _, player in shield.Due(os.clock()) do
		showShop(player, "protection de chargement finie")
	end
	for _, player in shield.Pending() do
		local plot = PlotService.GetPlot(player)
		local bounds = if plot then refsFor(plot).Bounds else nil
		local root = rootOf(player)
		if plot == nil or bounds == nil or root == nil then
			continue
		end
		if ShopInside.Contains(plot, bounds, root.Position) then
			shield.MarkInside(player)
		elseif shield.SeenInside(player) then
			lowerShield(player, "sorti de sa boutique")
		end
	end
end

-- Remote LoadingFinished (chargement à 100 % ou écran fermé) : la boutique de l'appelant se montre, une fois, pas trop tôt.
local function onLoadingFinished(player: Player)
	local shield = LoadingShield
	if shield == nil then
		return
	end
	local accepted, why = shield.Signal(player, os.clock())
	if accepted then
		showShop(player, `chargement fini, volable dans {shield.AfterSeconds()} s`)
	elseif why ~= "NotShielded" then
		refuse(player, "LoadingFinished", if why == "TooEarly" then "signal trop tôt" else "Player.Presence pas Connected")
	end
end

local function step()
	local now = os.clock()
	for player, hold in table.clone(holds) do
		if holdLost(player, hold, now) then
			holds[player] = nil
		end
	end
	if firstComeOn() then
		xpcall(serveHolds, warnSubStep, now) -- L-1051
	end
	for thief, theft in table.clone(thefts) do
		if thefts[thief] ~= theft then
			continue
		end
		local victim = theft.Victim
		if (victim and not present(victim)) or (victim == nil and not isBotPlot(theft.Plot)) then
			abandon(theft, "VictimLeft") -- la victime, ou le bot, est partie
			continue
		end
		local plot = PlotService.GetPlot(thief)
		local root = rootOf(thief)
		local refs = if plot then refsFor(plot) else nil
		local zone = if refs then refs.Deposit else nil
		local bounds = if refs then refs.Bounds else nil
		if
			root
			and zone
			and plot
			and overFootprint(zone, root.Position)
			and (bounds == nil or inside(bounds, root.Position))
			and depositAllowed(plot, root.Position)
		then
			deposit(theft, root)
		end
	end
	for _, shop in table.clone(shops) do
		if shop.Victim == nil and not isBotPlot(shop.Plot) then
			closeShop(shop, "départ du bot")
		end
	end
	-- a477 (L-377) : chaque étape à part, une étape en erreur ne coupe plus les suivantes (l'alerte d'intrusion en dernier).
	for _, sub in { deathStep, ejectStep, repairStep, sealedStep, intrusionStep } do
		xpcall(sub, warnSubStep)
	end
	xpcall(markStep, warnSubStep) -- L-605 : marques (à part, même protection)
	xpcall(shieldStep, warnSubStep) -- Cantin 18/12 : protection de chargement
	publishCount += 1
	if publishCount >= PUBLISH_EVERY then
		publishCount = 0
		banStep()
		xpcall(publishBeginners, warnSubStep) -- Cantin 21/12 : débutants protégés
	end
end

-- Événements -------------------------------------------------------------------------------------------------------

local function onBroken(info: WindowService.BreakInfo)
	if info.Kind ~= "Plot" then
		return
	end
	local plot = info.Model
	local victim = PlotService.GetOwner(plot)
	if victim == nil then
		if isBotPlot(plot) then
			openShop(plot, nil, info.WindowId, info.Breaker) -- le bot : pas d'alarme à prévenir
		end
		return
	end
	openShop(plot, victim, info.WindowId, info.Breaker)
	endBeginner(info.Breaker) -- Cantin 21/12
	-- L'alarme de base (6.1, point 2).
	notify(victim, string.format(MESSAGES.DoorSmashed, info.Breaker.DisplayName), "Alert")
end

local function onRebuilt(_windowId: string, model: Model)
	if not table.find(PlotService.GetPlots(), model) then
		return -- pas une boutique (magasin PNJ)
	end
	repairWhenEmpty[model] = nil
	local shop = shops[model]
	if shop then
		-- Cantin 12/12 (Features.ShopGlassRebuildWithInside) : ceux qui sont encore dedans gardent leur droit de voler
		-- (présentoir, sol, sortie à travers la vitre, dépôt) tant qu'ils n'en sortent pas ; les autres doivent recasser.
		-- Cantin 17/12 (mini-jeu du verrou) : porte refaite par le verrou : ceux qu'il retient dedans gardent leur droit.
		local inside = if shop.Victim == nil then nil
			elseif rebuildsWithInside(model) then insideNow(shop)
			else keptOnly(insideNow(shop), model)
		if inside ~= nil and next(inside) ~= nil then
			shop.Sealed = true
			shop.Inside = inside
			shop.Breaker = nil
			log(`{model.Name} : porte reconstruite, {countOf(inside)} intrus restent dedans et peuvent encore voler`)
		else
			closeShop(shop, "porte reconstruite")
		end
	end
	if glassExitWalks(model) then
		return -- Cantin 11/12 : ceux qui sont dedans sortent à pied à travers la vitre (le joueur interdit : ejectStep)
	end
	for _, player in ejectFrom(model, PlotService.GetOwner(model), notKept(model)) do
		notify(player, MESSAGES.DoorBack, "Alert")
		log(`{player.Name} sorti de {model.Name} : la porte est reconstruite`)
	end
end

local function onPlayerRemoving(player: Player)
	leaving[player] = true
	holds[player] = nil
	for thief, theft in table.clone(thefts) do
		if theft.Victim == player then
			abandon(theft, "VictimLeft")
		elseif thief == player then
			abandon(theft, "Left")
		end
	end
	forgetDropped(player) -- Cantin 11/12 (ThiefHitByAnyone) : ses objets au sol
	intruders[player] = nil
	alertedAt[player] = nil
	awayIntruders[player] = nil
	for _, shop in table.clone(shops) do
		if shop.Breaker == player then
			shop.Breaker = nil
		end
		if shop.Victim == player then
			closeShop(shop, "départ de la victime")
		end
	end
	robBans[player] = nil
	marks[player] = nil -- L-605
	if LoadingShield ~= nil then
		LoadingShield.Forget(player) -- Cantin 18/12
	end
	lastNotice[player] = nil
	lastRefusal[player] = nil
end

-- Le propriétaire part : les interdictions sur sa boutique tombent (elle servira à un autre joueur).
local function onPlotReleased(_owner: Player, plot: Model)
	plot:SetAttribute(NEW_PLAYER_ATTRIBUTE, nil) -- Cantin 21/12 : le suivant n'en hérite pas
	for player, byPlot in table.clone(robBans) do
		if byPlot[plot] ~= nil then
			clearBan(player, plot)
		end
	end
	for player, byPlot in table.clone(marks) do -- L-605 : ses marques aussi
		if byPlot[plot] ~= nil then
			clearMark(player, plot)
		end
	end
end

-- API --------------------------------------------------------------------------------------------------------------

function PvPService.GetTheft(thief: Player): TheftInfo?
	local theft = thefts[thief]
	local victim = if theft then theft.Victim else nil
	if theft == nil or victim == nil then
		return nil -- aucun vol, ou un vol au bot (voir l'en-tête)
	end
	return { Victim = victim, ItemUid = theft.Uid, ItemId = theft.ItemId, SlotIndex = theft.Slot }
end

function PvPService.IsThiefOf(player: Player, owner: Player): boolean
	local theft = thefts[player]
	return theft ~= nil and theft.Victim == owner
end

function PvPService.GetRobCooldown(player: Player, plot: Model): number
	return banLeft(player, plot)
end

-- Cantin 21/12 : `player` est-il un débutant qu'on ne peut pas voler (Features.BeginnerRobShield) ? Sans yield.
function PvPService.IsBeginnerProtected(player: Player): boolean
	return beginnerSafe(player)
end

-- L-817, L-905 (ContextOfferService) : voir l'en-tête. Mêmes règles que canBeHit (porte) et shopRefusal (vol).
function PvPService.Refusal(player: Player, plot: Model, inside: boolean): string?
	if inside then
		return (shopRefusal(player, plot))
	end
	local victim = PlotService.GetOwner(plot)
	if victim == player or (victim == nil and not isBotPlot(plot)) then
		return "sa boutique, ou une boutique libre"
	elseif tutorialSafe(victim) or loadingSafe(victim) or beginnerSafe(victim) then
		return "propriétaire protégé"
	end
	return if banLeft(player, plot) > 0 then "interdit de voler cette boutique" else nil
end

-- Cantin 21/12 (WantedService) : `player`, là et vivant, est-il dans la boutique `plot` (Bounds, étage compris, Shared/ShopInside),
-- à `margin` studs près ? Sans yield.
function PvPService.IsInside(player: Player, plot: Model, margin: number?): boolean
	local bounds = refsFor(plot).Bounds
	local root = if present(player) then rootOf(player) else nil
	return bounds ~= nil and root ~= nil and ShopInside.Contains(plot, bounds, root.Position, margin)
end

function PvPService.GetIntruders(victim: Player): { Player }
	local list: { Player } = {}
	local away = awayIntruders[victim]
	for _, player in intruders[victim] or {} do
		if away == nil or not away[player] then -- RobberyAlertFirst : déjà sorti, seule son alerte reste à l'écran
			table.insert(list, player)
		end
	end
	return list
end

-- a408 (vague GC6, MAJ 5) : sortie et interdiction de PvP.KickRobCooldown s sur `plot`, comme après un coup du
-- propriétaire (kickOut), pour son agent de sécurité (ShopDefenseService). true s'il a été sorti. Sans yield.
function PvPService.KickOut(plot: Model, target: Player, why: string): boolean
	return present(target) and kickOut(plot, target, why)
end

function PvPService.OnTheftStarted(listener: StartedListener): () -> ()
	return subscribe(startedListeners, listener)
end

function PvPService.OnTheftEnded(listener: EndedListener): () -> ()
	return subscribe(endedListeners, listener)
end

function PvPService.Init()
	for _, plot in PlotService.GetPlots() do
		refsFor(plot) -- avant que DisplayService y pose des objets (mêmes noms possibles)
	end
	previousCanBeHit = WindowService.CanBeHit
	WindowService.CanBeHit = canBeHit
	WindowService.OnBroken(onBroken)
	WindowService.OnRebuilt(onRebuilt)
	-- L-605 : marquage du casseur (absent d'un faux WindowService de banc ancien : aucune marque).
	local onHit: any = (WindowService :: any).OnHit
	if type(onHit) == "function" then
		(onHit :: (any) -> ())(onWindowHit)
	end
	-- Vague 33 : porte cassée tant qu'un intrus est dedans.
	WindowService.AddRebuildGate(rebuildGate)
	WindowService.ShopEmpty = noIntruder -- L-1050 point 4 (RepairWhenEmpty)
	CarryService.OnCarryEnded(onCarryEnded)
	-- Cantin 11/12 (Features.ThiefHitByAnyone, Services/PvP/RobRules) : points d'accroche et écouteurs des objets volés
	-- au sol. Absents (faux CarryService ou arbre d'un banc ancien) : règle coupée.
	local rules: any = RobRules
	local carry: any = CarryService
	local wired = rules ~= nil and carry.OnCarryStarted ~= nil and carry.OnDropExpired ~= nil
	if wired then
		rules.IsOutsideRobbedShop = isOutsideRobbedShop
		rules.Recover = recoverDrop
		carry.OnCarryStarted(onCarryStarted)
		carry.OnDropExpired(onDropExpired)
	end
	PlotService.OnPlotReleased(onPlotReleased)
	local bat = BatHooks
	if bat then
		bat.IsIntruder = isIntruder
		bat.IsBotIntruder = isBotIntruder -- a177 (absent d'un ancien BatService : champ ajouté sans effet)
		bat.HitPaused = function(hitter: Player?, target: Player): boolean -- L-1036
			return PvPService.HitsPaused(target) or (hitter ~= nil and PvPService.HitsPaused(hitter))
		end
		-- L-1044 : protégé, module absent (faux arbre d'un banc) = la vitre bloque, comme avant.
		local loaded, ownGlass = pcall(function(): any
			return (require :: any)((script.Parent :: any).PvP.OwnGlass)
		end)
		if loaded then
			bat.GlassPass = function(hitter: Player, target: Player): any
				if not ownGlass.On() then
					return nil
				end
				local plot = PlotService.GetPlot(hitter)
				if plot == nil or not PvPService.IsInside(hitter, plot) or not isIntruder(hitter, target) then
					return nil
				end
				return ownGlass.Pass(plot)
			end
		end
		bat.OnHit(onBatHit)
		local onBotHit = bat.OnBotHit
		if onBotHit then
			onBotHit(onBotBatHit)
		end
	end
	Net.Server.StealItem:Connect(onStealItem)
	if Floor then
		-- Vague 31 (L-112) : remote absent d'un ancien Net/Definitions (bancs) : rien à voler au sol.
		local wired, err = pcall(function()
			Net.Server.StealFloorItem:Connect(onStealFloorItem)
		end)
		if not wired then
			log(`StealFloorItem pas branché : {err}`)
		end
	end
	-- Cantin 18/12 (Features.ShopHiddenWhileLoading) : boutique installée pendant la protection, objets cachés tout de suite
	-- (point d'accroche de DisplayService ; celui d'avant gardé). Remote absent d'un ancien Net/Definitions (bancs) : la
	-- protection ne tombe qu'au délai ou à une action.
	if LoadingShield ~= nil then
		local previousHidden = DisplayService.IsHidden
		DisplayService.IsHidden = function(player: Player): boolean
			return LoadingShield.IsShielded(player, os.clock()) == true or previousHidden(player)
		end
		local wired, err = pcall(function()
			Net.Server.LoadingFinished:Connect(onLoadingFinished)
		end)
		if not wired then
			log(`LoadingFinished pas branché : {err}`)
		end
	end
	Players.PlayerAdded:Connect(watchPlayer)
	for _, player in Players:GetPlayers() do
		watchPlayer(player)
	end
	Players.PlayerRemoving:Connect(onPlayerRemoving)
	log(`{#PlotService.GetPlots()} boutique(s) suivie(s) pour le vol entre joueurs`)
end

function PvPService.Start()
	while true do
		task.wait(TICK)
		xpcall(step, function(err: any)
			warn(`[PvPService] tick : {err}`)
		end)
	end
end

return PvPService
