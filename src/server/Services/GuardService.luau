--!strict
-- GuardService (DEV-018) : vigile de jour des magasins PNJ, de l'apparition à l'abandon
-- (Partie 1, sections 4, 5.5 et 9.7 ; animations : 2.4 et liaison 3.2).
--
-- Déroulé d'un vigile :
--   1. Apparition. Règle de Clément (L-118) : à la fin du chrono du magasin,
--      StoreHeistService appelle ChaseIntruder pour chaque intrus ; le vigile sort du GuardSpawn et le
--      poursuit, qu'il porte un objet ou non (a241, Config/Chase.ChaseOnEmptyExit : aussi dès qu'un intrus ressort
--      sans objet avant la fin du chrono, même poursuite d'intrus) (pas d'abandon parce qu'il ne porte rien). Et (Cantin,
--      2026-11-13, a114, revient en partie sur L-118) : la PRISE d'un objet sorti sur le rayon (NPCItem)
--      fait sortir tout de suite un vigile pour le preneur, comme un colis (mêmes plafonds), lié à cet
--      objet (voir « Objet lié » plus bas). Ouvrir un colis ne déclenche rien. Ancien déroulé (colis porté fermé) :
--      quand CarryService commence le portage d'un colis PNJ (OnCarryStarted,
--      payload.Kind = "NPCBox"), un vigile apparaît au GuardSpawn du magasin du colis
--      (payload.StoreId). Un vigile par voleur ; au plus Balance.Guard.MaxPerStore en poursuite
--      par magasin et Balance.Guard.MaxActivePerServer en jeu sur le serveur (9.7) : au
--      plafond, un vigile qui rentre s'efface (fondu, point 5) pour laisser sa place ; sans vigile
--      qui rentre, pas de vigile. Un vigile en fondu ne compte plus dans ces plafonds. Le serveur
--      possède sa physique ; nage, escalade et autres états inutiles sont coupés (9.7).
--   2. Poursuite, après REACTION_DELAY s. Règle du 2026-11-14 (Cantin, vague 45 ; interrupteur Features.GuardChaseV2 retiré par a443,
--      Config/Chase ; vigile de nuit, policier et conducteur aussi, avec leur propre minimum, voir
--      Config/Chase) : ruée droit sur le voleur à
--      Chase.RushWalkFactor × sa marche (au moins Chase.RushMinSpeed) jusqu'à Chase.HoldDistance studs à
--      l'horizontale, puis la marche que le serveur lui donne (Humanoid.WalkSpeed, colis compris) + un
--      rapprochement Chase.ClosingSpeedMax × (1 − Speed effective (Speed × trail) / SpeedRequired de la zone), borné ; à 100 %
--      du minimum, la distance ne bouge pas tant qu'il court tout droit (Chase.AboveRequired au-dessus).
--      Recalculée à chaque image (distanceRuleStep). Tutoriel (GetSpeedOverride) ou règle coupée : l'ancienne,
--      WalkSpeed = Zones[zone].GuardSpeed (section 4), fixe. Le reste (interception, chemins) est commun,
--      sauf pendant la ruée, qui vise le voleur lui-même et non un point devant lui.
--      a249 (Cantin, 2026-11-17, L-235) : le vigile du magasin part Chase.StartDelay s après la prise (apparition,
--      objet ramassé) et après la cinématique d'ouverture (Chase.WaitAfterReveal) ; Chase.SpringReturn : plus de
--      ruée pour lui, un retour doux, au plus Chase.SpringMaxFactor × la marche du voleur (springSpeed) ;
--      Chase.OneCatchAtATime : un joueur déjà attrapé n'est plus poursuivi par les autres.
--      Il coupe la route du joueur (Cantin, 2026-11-11, vague 24) : il vise le point d'interception,
--      là où, en ligne droite à sa WalkSpeed, il retrouve le joueur qui garde sa vitesse au sol lissée
--      (VELOCITY_SMOOTHING : un zigzag ne le fait presque pas zigzaguer), au plus INTERCEPT_MAX_TIME s
--      devant lui ; jamais derrière un mur ni en zone safe ; sans solution, le joueur lui-même. Ligne
--      de vue testée toutes les CHASE_STEER_INTERVAL s (L-091 point 1). S'il voit le joueur : MoveTo
--      droit sur ce point, recalculé toutes les CHASE_REAIM_INTERVAL s (0,1), redonné seulement s'il
--      bouge d'AIM_MIN_CHANGE studs, et tout chemin en cours est jeté. Derrière un obstacle seulement :
--      PathfindingService vers ce point, recalculé dès qu'il s'éloigne du but du chemin
--      (PATH_GOAL_DRIFT), au plus toutes les Balance.Guard.PathRecomputeInterval s ; un chemin qui
--      arrive reprend au point le plus proche du vigile, jamais derrière lui. Même poursuite de jour,
--      de nuit et pour les conducteurs. Les 1 à 2 s de retard vus en Play (Cantin, 2026-11-11) : le
--      point visé était la position du joueur, gardée jusqu'à 0,25 s ; près du vigile, un joueur qui
--      passe derrière lui avait déjà bougé de 4 à 6 studs, le vigile courait à un point vide puis le
--      suivait de dos (plus lent que lui, il ne rattrapait jamais son retard).
--      a193 (Cantin, 2026-11-15, T-069) : distance gardée, point visé et capture se mesurent sur la position
--      estimée du voleur (position reçue + vitesse × retard du réseau, estimatedPosition, Config/Chase
--      LagCompensation), plus sur la position que le serveur reçoit en retard.
--   3. Capture : distance ≤ Balance.Guard.CatchDistance entre les deux HumanoidRootPart, sans
--      mur entre eux, mesurée ici, côté serveur (a146, audit du 2026-11-14, shared/CatchReach : à
--      l'horizontale, avec AntiCheat.CatchVerticalReach studs d'écart en hauteur au plus ; sans mur, ou
--      perché sur un meuble bas, ou le HumanoidRootPart dans une pièce). Alors, tout de suite :
--      CarryService.Fail(player, "Caught") (le colis revole vers son rayon), joueur immobilisé (StatsService, modificateur
--      STUN_KEY = 0), Notify « Caught! Recommended speed: X » (anglais, L-036), et le vigile joue
--      Catch. Puis le coup, en un seul geste avec Catch (L-071, point 5) : au marqueur Impact de
--      Catch, le joueur est projeté (poussée ci-dessous ; son client joue Knockback, puis Stunned,
--      ChaseController) et reste étourdi Balance.Guard.CatchStunDuration s à partir de là. Délai de
--      secours : sans marqueur, la poussée part à la fin de Catch (Catch pas encore chargée :
--      KNOCKBACK_MAX_WAIT s) ; Catch pas livrée : tout de suite, étourdi CatchStunDuration s depuis
--      la capture.
--      Le marqueur est écouté ici, côté serveur (AnimPlayer:OnMarker sur la piste Catch du vigile),
--      parce que c'est le serveur qui joue les animations des vigiles (il possède le vigile et son
--      Animator), qu'il pose lui-même la poussée et l'étourdissement (StatsService, AntiCheatService
--      .Allow juste avant la poussée) et que tous les joueurs doivent voir le même coup. Le client
--      du joueur reçoit la Catch du vigile et la poussée avec le même délai réseau : elles restent
--      ensemble à l'écran.
--   4. Abandon : seulement quand le joueur entre en zone safe (tag SafeZone), ou quand le portage
--      finit autrement (OnCarryEnded : colis posé, mort, départ…). Poursuite sans fin (Cantin,
--      2026-11-11) : plus d'abandon au bout d'un temps de poursuite ni pour l'avance prise, de jour,
--      de nuit et pour les conducteurs du camion. Seule exception (Cantin, 2026-11-13) : l'intrus resté
--      sans objet à la fin du chrono (ChaseIntruder) n'est poursuivi que Balance.Guard.IntruderChaseTime s
--      (10) ; s'il prend un objet pendant ce temps, la poursuite redevient sans fin. Le vigile s'arrête essoufflé (Tired, 5.5), puis rentre en
--      marchant (Walk, RETURN_WALK_SPEED) ; après une capture, il rentre dès la fin de Catch. Il
--      ne vise jamais un point de la zone safe : il ne la franchit pas.
--   5. Retour (liaison L-077, point 1). Comme la poursuite : tout droit s'il voit son but (les deux
--      rayons de la ligne de vue, plus deux à ses flancs : seesGoal), sinon par PathfindingService
--      (son agent, recalcul toutes les Balance.Guard.PathRecomputeInterval s). Jamais droit dans un
--      mur : sans ligne de vue ni chemin (pas encore calculé, ou raté), il attend sur place (Idle)
--      le calcul suivant. Son but (Balance.Guard.ReturnEnd, V0 « Reserve », question à Clément) :
--        - "Reserve" (b) : son GuardSpawn, à travers le magasin. Le chemin n'y passe pas (rideau
--          baissé, vitrine reconstruite) ou il reste bloqué en route : la porte, comme a) ;
--        - "Door" (a) : un point au sol devant la porte du magasin (`Door`, sinon `Window`), côté
--          rue, à DOOR_STOP_DISTANCE studs plus son rayon d'agent ;
--        - déjà dans le volume Bounds du magasin (capture dedans, abandon avant le départ) : son
--          GuardSpawn, dans les deux cas (il ne ressort pas pour rentrer).
--      Arrivé, il s'efface en fondu (Balance.Guard.ReturnFadeTime s, état Fade), jamais d'un coup :
--      à la porte en faisant un dernier pas vers elle, au GuardSpawn sur place. Disparition propre,
--      toujours en fondu et là où il est, sans chemin ni ligne de vue pendant
--      RETURN_NO_PATH_TIMEOUT s, bloqué devant la porte, ou au bout de RETURN_MAX_DURATION s de
--      retour. Seuls la mort, la sortie du jeu et une erreur le retirent d'un coup.
--      Rideau (StoreHeistService, L-064) : un vigile dans Bounds retient sa baisse. Celui qui rentre
--      n'y reste qu'au plus le temps de son retour et de son fondu, puis le libère ; il n'est jamais
--      enfermé (le rideau l'attend, et dedans il va au GuardSpawn).
--      Magasin rouvert (nouvelle casse) ou vitrine reconstruite pendant son retour : il continue,
--      change de but si le passage se ferme, et s'efface à l'arrivée. Le nouveau vol a son propre
--      vigile tout de suite (un par voleur) ; celui qui rentre ne poursuit plus personne et ne
--      compte pas dans MaxPerStore : pas de doublon de poursuite.
--   6. Le joueur poursuivi reçoit ChaseState(true, vigile) à l'apparition et ChaseState(false)
--      à la fin (capture ou abandon). Pour lui, le vigile reste chargé (streaming) tant que
--      dure la poursuite.
--
-- Le vigile suit le colis (6.2, DEV-048) : quand un coup de batte fait tomber le colis de la cible
-- (OnCarryEnded, résultat « Dropped »), le vigile de jour qui la poursuivait (Wait ou Chase) ne
-- l'abandonne pas : la poursuite de cette cible finit (ChaseState(false) pour elle) et il court vers
-- l'endroit du coup (état Follow, là où était la cible quand le colis est tombé), s'arrête à
-- FOLLOW_STOP_DISTANCE studs, sans jamais entrer en zone safe. Il ne capture personne en Follow.
--   - Quelqu'un ramasse le colis (OnCarryStarted, même payload) : le vigile change de cible et
--     poursuit le nouveau porteur, comme un vigile qui vient d'apparaître : REACTION_DELAY s
--     d'attente sans capture, puis poursuite neuve (vitesse de la zone pour ce joueur) avec les
--     mêmes règles d'abandon (point 4) et la même capture. Ramassé par un joueur déjà poursuivi par un autre vigile :
--     cet autre vigile abandonne.
--   - Personne ne le ramasse (OnDropExpired, 6.2 : 15 s, le colis revole vers son rayon), ou rien
--     au bout de Bat.DroppedLifetime + FOLLOW_MARGIN s : le vigile abandonne (Tired, puis retour).
--   - Un colis ramassé au sol alors qu'aucun vigile ne le suivait (vigile déjà reparti, ou aucun
--     vigile à l'origine) ne fait apparaître aucun vigile : il n'apparaît qu'à la prise sur le rayon.
--     Sauf un objet lié (a114, plus bas) : son vigile fait demi-tour, ou un autre ressort.
--   - Les vigiles de nuit ne suivent pas les colis : ils poursuivent toute personne dans le couloir.
--
-- Objet lié (Cantin, 2026-11-13, a114) : un objet sorti d'un colis d'un magasin PNJ
-- (payload NPCItem ; jamais le camion, un objet volé à un joueur, un colis de l'ancien déroulé) est lié au
-- vigile de jour sorti à sa prise sur le rayon (ou, si le preneur était déjà poursuivi par un vigile de
-- jour, à celui-là), puis au vigile de jour qui poursuit son porteur. Ce vigile s'en occupe jusqu'à ce que
-- l'objet revole vers son rayon (OnDropExpired, ou échec sans chute) ou soit rangé en base (Consumed) :
--   - tombé (batte) : Follow, comme plus haut ;
--   - porteur attrapé (l'objet tombe, CarryService.Fail « Caught ») : à la fin de Catch, le vigile garde
--     l'objet tombé comme après un coup de batte (Follow, à l'endroit de la capture ; Cantin, 2026-11-13 : « à chaque
--     fois qu'un objet est posé au sol, le vigile doit être à côté de lui pour le garder » jusqu'à ce qu'il
--     revole vers son rayon, puis il rentre). Repris pendant qu'il est au sol, par n'importe qui (celui qu'il
--     vient d'attraper compris, une fois son étourdissement fini) : ce vigile repart (retarget :
--     REACTION_DELAY s, puis vitesse de la zone pour le nouveau porteur). Repris pendant Catch : il part à
--     la fin de Catch. Rentré ou en fondu quand on le reprend (cas d'un objet qui revole puis…) : demi-tour,
--     dans la limite de Balance.Guard.MaxPerStore (il recompte dans les poursuites) ;
--   - porteur attrapé dans le magasin d'où vient l'objet (son HumanoidRootPart dans le volume Bounds de ce
--     magasin ; Cantin, 2026-11-13 : sinon le vigile le garderait dedans et le magasin resterait ouvert) :
--     l'objet ne tombe pas, il revole tout de suite vers son rayon (CarryService.FailNoDrop « Caught » :
--     échec sans chute) ; le lien finit, le vigile rentre au GuardSpawn à la fin de Catch et le
--     magasin se referme comme d'habitude ;
--   - objet tombé dans ce même volume (coup de batte, capture par un autre ; Clément,
--     2026-11-14, L-135 point 5) : pareil, il revole tout de suite vers son rayon (CarryService
--     .SetBackToShelfCheck, posé au Start avec la même règle) ; le vigile abandonne (portage « Failed »).
--     Dans la rue, rien ne change : l'objet tombe et le vigile le garde ;
--   - vigile déjà parti (rentré, en fondu, mort) ou occupé à poursuivre un autre joueur : un vigile du même
--     magasin ressort du GuardSpawn pour le nouveau porteur (mêmes plafonds) ; nouveau porteur déjà
--     poursuivi par un vigile de jour : c'est lui qui devient lié (jamais deux vigiles pour un joueur).
-- Les vigiles de nuit, les policiers et les conducteurs du camion ne se lient jamais.
-- Troisième capture (Cantin, 2026-11-15, a174) : chaque capture d'un porteur d'objet NPCItem (vigile de jour,
-- vigile de nuit, policier, conducteur du camion) compte pour CET objet (son payload, la même table d'un porteur
-- à l'autre, CarryService.PickUpDrop). À la Chase.ReturnToShelfAfterCatches-ième, l'objet ne tombe pas : il
-- revole tel quel sur son rayon (CarryService.FailNoDrop « Caught », comme une capture dans son magasin ;
-- StoreHeistService le pose sur un autre rayon libre du magasin si le sien est pris). Le compteur s'efface quand
-- le portage finit sans chute (rangé en zone safe, revenu au rayon) ou quand l'objet resté au sol revole.
-- 25/12 (Cantin) : ReturnToShelfAfterCatches = 0, jamais de retour : l'objet tombe au sol à chaque capture hors de son magasin.
-- a518 (27/11), chacun derrière son interrupteur (Config/Features, X en PROD et XDev en DEV et TEST ; Config/Guards) :
--   - L-437 (GuardScale, Guard/Scale) : chaque clone de vigile de magasin et de nuit passe à Model:ScaleTo(Guards.Scale.Size,
--     1,5 × un joueur) avant d'être posé ; agent du chemin plafonné (Scale.AgentRadiusMax). Capture, vitesses et poussée
--     ne changent pas (mesurées entre HumanoidRootPart ; rythme des pas à l'échelle, comme avant).
--   - L-438 (GuardDayPatrol, Guard/DayPatrol) : un vigile de jour par magasin PNJ de la map, sans cible ni voleur (owner
--     nil), fait sa ronde dedans (état Patrol, en boucle, attribut GuardPatrol, hors plafonds de 9.7, ignoré par le rideau
--     de StoreHeistService), posé par _DayPatrolTick quand le magasin n'a aucun vigile de jour en jeu. Un vol (prise, ou
--     ChaseIntruder) le réveille (_WakePatroller : Wait puis Chase, comme un vigile apparu) au lieu d'en sortir un neuf ;
--     rentré à son GuardSpawn, il reprend la ronde (_ResumePatrol, OnGuardGone pour son voleur) au lieu de s'effacer, s'il
--     n'y a pas déjà un vigile de ronde dans ce magasin. Un objet lié repris pendant sa ronde le fait repartir.
--   - L-426 (GuardCatchRagdoll, Guard/CatchRagdoll) : à la capture par un vigile de magasin, une fois l'objet tombé, le
--     voleur part en ragdoll loin du vigile (au lieu de l'éjection V3 et de la poussée d'Impact) ; à la fin de Catch, le
--     vigile laisse l'objet au sol et rentre (CatchRagdoll.GuardReturns), toujours lié à l'objet : il fait demi-tour si
--     quelqu'un le reprend. La 3e capture (retour au rayon, a174) ne change pas.
-- L-602 (05/12, Features.GuardAlert / GuardAlertDev, Guard/DayAlert, Config/Guards.Alert ; _AlertTick) : le vigile de
-- ronde passe en alerte quand un joueur est dans son magasin (lampe, bulle « ? ») ; la jauge monte tant qu'un joueur
-- est dans le cône de sa lampe et vu ; pleine : ChaseIntruder sur le plus proche. « ! » pendant toute poursuite d'un
-- vigile de jour. Discrétion (Clément, 05/12 ; _StealthTake) : un objet pris hors de sa vue (hors du cône, ou mur entre
-- eux) ne fait partir personne, s'il est le seul vigile de jour du magasin et qu'il fait sa ronde ; il part (objet lié)
-- dès qu'il voit le porteur dans le magasin, sans attendre la jauge ; sorti sans être vu, aucun vigile de ce magasin ne
-- le poursuit. Vu à la prise, tutoriel, vigile déjà sorti ou pas encore posé : comme avant. La fin du chrono
-- (ChaseIntruder pour qui est encore dedans), le déguisement, les témoins et la police ne changent pas.
-- L-616 (05/12, Features.StoreStealth, avec GuardAlert ; vigile de magasin de jour seulement) : _StealthSees (vu tant que
-- tout le corps n'est pas masqué : rayons du torse, du genou et de la tête), IsInGuardLight (pas d'ouverture de colis sous
-- la lampe, StoreHeistService), SetCarryGrace et _InGrace (grâce B après la cinématique : ni jauge ni poursuite parce
-- qu'il voit ce porteur, Guards.Stealth.CarryGrace s ; ensuite la règle du porteur vu). La nuit garde canSee.
-- Cantin (05/12) : Features.GuardFlashlight (Guard/Flashlight, Config/Guards.Flashlight) : lampe torche en main des
-- vigiles de jour (Guard/DayAlert.Sync : allumée pendant toute la ronde ; détection depuis sa lentille, _EyeOf) et de
-- nuit (à leur pose) ; Features.ChaseOnTake (_ChaseOnTake) : l'objet pris sur le rayon fait toujours partir un vigile,
-- vu ou pas, à la fin de la grâce (la discrétion de L-602 ne s'applique plus à la prise) ; avec Features.ChaseOnStoreExit
-- (Cantin 10/12 soir ; _DeferToExit, _ExitWatchTick) : pris sans être vu dans son magasin, il part à la sortie du porteur.
-- Cantin (05/12) : Features.GuardInspect (Guard/Inspect, Config/Guards.Inspect ; _InspectObserve, _InspectStep) : le
-- vigile de ronde va voir le dernier endroit où il a aperçu un joueur perdu derrière un rayon, y balaie sa lampe, puis
-- reprend sa ronde ; il se tourne vers la vitrine quand elle casse.
-- Cantin (06/12) : Features.GuardConeMatch (Guard/ConeMatch, Config/Guards.ConeMatch ; _AlertTick, _InLight) : le serveur
-- voit ce que le joueur voit (trajet du joueur balayé entre deux contrôles, pose du vigile affichée chez le joueur, marge
-- du corps au bord du cône) ; Features.GuardNoticeTrot (Guard/Notice, Config/Guards.Notice ; _NoticeObserve, _NoticeStep) :
-- dès le premier contrôle où il voit un joueur dans sa lampe, le vigile de ronde s'arrête, se tourne vers lui et le suit
-- au petit trot pendant que le « ? » monte ; jauge pleine : la poursuite habituelle ; perdu de vue avant : inspection
-- du dernier endroit vu. Relevé temporaire [GuardNotice] (Guard/NoticeLog, attribut GuardNoticeLog du Workspace).
--
-- Vigiles de nuit (DEV-047, section 5.12), lancés par NightCycleService à la tombée de la nuit
-- (StartNightPatrol) et retirés à l'aube (StopNightPatrol). Même poursuite, même capture, mêmes
-- animations que le vigile de jour ; ce qui change :
--   - Night.GuardsPerZone (2) par zone, posés sur les points taggés `NightPatrol` de leur zone
--     (attribut Zone), triés par nom : le 1er vigile part du 1er point, le 2e du point du milieu
--     de la liste (avec 2 points : chacun le sien). Ronde à Night.PatrolSpeed, en aller-retour
--     d'un point au suivant, pause de Night.PatrolPause s à chaque point (Walk, puis Idle). Une
--     zone sans point n'a pas de vigile de nuit (avertissement) ; un seul point : ils y restent.
--     Cantin 09/12 (Features.NightRoutes / NightRoutesDev, Guard/NightRoutes) : une zone dont des points portent
--     l'attribut Route a un vigile par route (Loop, PingPong ou Post), pause de 2 à 3 s (Night.RoutePauseMin/Max)
--     avec balayage de la lampe (Night.SweepAngle, SweepTime), poste fixe tourné vers le mur de nuit ; ronde et retour
--     jamais à travers un magasin (volumes NightNoStore, agent guard.routePath) ; après une poursuite, retour au point
--     le plus proche de SA route. Coupé, ou zone sans Route : la règle d'avant, exactement.
--   - Repérage, pendant la ronde et le retour à la ronde : un joueur vivant, dans le couloir
--     (règle de NightCycleService), pas ignoré (bouclier débutant), pas déjà poursuivi par un
--     autre vigile de nuit, à Night.DetectionRange (40) studs au plus, dans le cône de la lampe
--     torche (Night.DetectionConeAngle autour de l'avant du vigile, à l'horizontale) et sans mur
--     entre eux (même ligne de vue que la poursuite). Le plus proche. Puis délai de réaction et
--     poursuite à Night.ChaseSpeed (80, plus vite qu'un joueur sans potion, L-108), au moins
--     Zones[zone].AdvisedSpeed + Night.ChaseSpeedBonus, avec ou sans colis. Avec
--     Chase.Apply.NightGuard (vague 45) : ruée, puis rapprochement sur un minimum de 2 × sa Speed (Config/Chase).
--   - Abandon : comme le jour (zone safe ; ni temps ni avance), et aussi quand la cible quitte le
--     couloir (passée à travers le mur de nuit), devient ignorée ou n'a plus de personnage. Puis essoufflé, il retourne au point de
--     ronde le plus proche et reprend sa ronde. Il ne disparaît qu'à l'aube.
--   - Attrapé la nuit (5.12) : joueur immobilisé tout de suite ; CarryService.Fail(player,
--     "Caught") s'il porte (le colis revole vers son rayon, s'il n'a pas été rempli depuis) ; au
--     marqueur Impact de Catch, le même coup que le jour, puis Night.SendHomeDelay s plus tard,
--     renvoi chez lui (SendHome de NightCycleService), étourdi Night.CaughtStunDuration (2) s à
--     partir de là, et Notify. Aucune autre perte.
--   - Modèle : Assets/Guards/NightGuard_Z<zone>, sinon NightGuard (look de Clément, MOD-032),
--     sinon le modèle de jour (Guard_Z<zone>, Guard), sinon le même rig de remplacement que le
--     jour, auquel le code ajoute une SpotLight (lampe torche de remplacement, portée et angle du
--     cône de détection). Rien n'est ajouté aux modèles de Clément. Clone nommé NightGuard_Z<n>_<k>.
--   - Ils ne comptent pas dans le plafond de 9.7 (Balance.Guard.MaxActivePerServer, vigiles de
--     jour) : 2 × 6 zones = 12 au plus, seulement la nuit.
--   - ChaseState : le joueur reçoit le vigile de jour qui le poursuit s'il y en a un, sinon le
--     vigile de nuit ; ChaseState(false) quand plus aucun ne le poursuit.
--
-- Animations (contrat 2.4, Shared/Contract/Animations), jouées par AnimPlayer depuis le dossier
-- Animations du modèle : Idle (toujours, en fond), Run (poursuite), Catch (capture), Tired
-- (abandon), Walk (retour, ronde). Une animation pas encore livrée ne joue rien : un seul
-- avertissement par nom, en Studio, pour tous les vigiles de jour et de nuit. Sons des marqueurs :
-- MarkerSounds.Guard. Run et Walk suivent le pas du vigile (L-048) : Clément les a faites pour
-- ~20 et ~10 studs/s à l'échelle 1, donc vitesse de lecture = WalkSpeed / (20 ou 10 × échelle du
-- modèle), bornée de 0,6 à 1,6 (nuit : Night.GaitSpeedMax), et remise à jour à chaque
-- changement de WalkSpeed (setWalkSpeed). 02/12 (audit fps L-561 point 5 ; Features.GuardGaitThrottle,
-- GuardGaitThrottleDev dans le jeu DEV) : seulement quand la WalkSpeed s'écarte de plus de GAIT_RESYNC (5 %) de celle
-- de la dernière mise à jour (AdjustSpeed et choix Run ou Sprint, répliqués à tous, partaient presque à chaque image
-- en poursuite) ; la WalkSpeed est écrite comme avant, la poursuite ne change pas.
--
-- Modèle du vigile (liaison L-048) : un Model avec Humanoid R15 et HumanoidRootPart, dans un
-- dossier Guards de ReplicatedStorage/Assets (ou de ServerStorage/Assets), nommé Guard_Z<zone>
-- (un look par zone, 5.5 ; ceux de Clément vont de 1 à 1,4 fois un R15, par Model:ScaleTo),
-- sinon Guard (look commun). Sans lui, un rig R15 de remplacement créé par le code. Tout se règle
-- sur le clone en jeu, jamais sur le modèle de Clément : scripts retirés, pièces désancrées et
-- dans le groupe de collision GUARD_GROUP, accessoires sans collision ni masse, WalkSpeed imposé
-- par le code ; la HipHeight de Clément est gardée telle quelle. Chaque vigile calcule ses chemins
-- avec un agent à sa taille (agentFor, L-040). Capture et abandon se mesurent toujours entre les
-- deux HumanoidRootPart.
--
-- Posé par le code :
--   - vigiles en jeu dans Workspace/ActiveGuards, avec l'attribut TargetUserId (UserId du
--     joueur poursuivi, 0 hors poursuite) ;
--   - sur le joueur rattrapé, pendant la poussée : un Attachment KNOCKBACK_NAME (avec sa
--     LinearVelocity) dans son HumanoidRootPart. ChaseController le reconnaît à ce nom pour
--     jouer Knockback et Stunned.
-- Envoyé au joueur attrapé (vague 59, a192, L-184 point 1) : remote CatchScene(night, outcome, homeIn, itemId?) au
-- coup (en même temps que la poussée ; arrestation de nuit : à son début), pour la mise en scène côté client
-- (CatchSceneController). outcome = "Shelf" (l'objet revole sur son rayon), "Drop" (il tombe, ou est perdu) ou
-- "None" ; homeIn = secondes avant le renvoi à la base (nuit, policier), 0 sinon. Aucune règle de jeu ne change.
-- a252 (L-244, L-245) : 6e argument `by`, le modèle de celui qui attrape (plan large de la caméra). Capture par le vigile
-- d'un magasin dont l'objet revole : il passe d'abord par la main du vigile (Guard/CatchPickUp, Chase.CatchPickUp) ; la
-- nuit, dans le couloir, ce joueur est renvoyé à sa boutique (Chase.DayCatchAtNightSendsHome).
--
-- API (serveur) :
--   GuardService.ChaseIntruder(player, store) -> boolean
--       L-118 : un vigile de jour de `store` (le Model du magasin) sort et poursuit `player`, avec ou sans
--       portage (mêmes plafonds, même capture, même retour). false : hors jeu, en zone safe, déjà poursuivi
--       par un vigile de jour (celui sorti à la prise d'un objet, par exemple : pas de second vigile),
--       plafond atteint ou magasin sans Zone.
--   GuardService.GetLinkedGuard(payload) -> Model?   a114 : le vigile lié à cet objet (NPCItem), s'il est en jeu
--   GuardService.IsChased(player) -> boolean
--   GuardService.IsStunned(player) -> boolean   étourdi par une capture (vigile, police, conducteur, nuit) ; a113, pour a411
--   GuardService.IsAsleep() -> boolean          Cantin 13/12 : vigiles et policiers endormis (Guard/Sleep), pour WitnessService
--   GuardService.GetGuard(player) -> Model?    le vigile qui poursuit ce joueur
--   GuardService.GetReturningGuards(store) -> { BasePart }
--       HumanoidRootPart des vigiles de jour de ce magasin (Model) qui rentrent vers sa réserve, à
--       travers le magasin (Return, but « Reserve »). Pour le rideau local de StoreHeistService.
--   GuardService.OnCatch(listener) -> déconnexion
--       listener(player, zone, night, carrying) à chaque capture, de jour ou de nuit, juste avant
--       que le portage soit perdu : carrying = il portait quelque chose. TelemetryService s'en sert
--       pour les captures de nuit sans colis (celles avec colis passent par OnCarryEnded).
--   GuardService.OnGuardGone(listener) -> déconnexion
--       listener(thief, store) quand le vigile de jour apparu pour le vol de `thief` dans `store`
--       (le Model du magasin) a quitté le jeu : rentré et effacé, ou retiré (mort, erreur). Même s'il
--       poursuivait quelqu'un d'autre entre-temps (colis tombé, ramassé). StoreHeistService s'en sert
--       pour rouvrir le magasin au voleur (fermeture locale, Cantin 2026-11-11).
--   GuardService.GetSpeedOverride(player, zone) -> number?
--       Point d'accroche du tutoriel (5.11, vigile lent : Config.Tutorial.GuardSpeed). Renvoie
--       nil ici : la vitesse de la zone s'applique. TutorialService le remplace
--       (GuardService.GetSpeedOverride = function(player, zone) ... end). Une valeur qui n'est
--       pas un nombre fini > 0, ou une erreur, compte pour nil. Vague 61 (a198) : la valeur rendue est à
--       l'échelle 1, multipliée ici (et par WitnessService pour le policier) par Balance.Stats.RealSpeedScale.
--   GuardService.IsHiddenFromNight(player) -> boolean
--       Point d'accroche des potions (vague 28, L-085 : Invisibility) : renvoie false ici. PotionService le
--       remplace en gardant celui d'avant. true = les vigiles de nuit ne repèrent pas ce joueur (scan) ; un
--       vigile de nuit qui le poursuit déjà continue. Une erreur compte pour false.
--   GuardService.StartNightPatrol(hooks, window?) -> number   (window : T-506, NightFreezeFix)
--       Lance les vigiles de nuit (voir plus haut), sans attendre, un par image (a229) ; renvoie le nombre prévu. hooks
--       (NightCycleService) : InCorridor(position) -> boolean, Ignores(player) -> boolean,
--       SendHome(player) -> boolean (peut attendre). Déjà lancés : les anciens partent d'abord.
--   GuardService.StopNightPatrol() -> number    retire les vigiles de nuit, renvoie leur nombre
--   GuardService.IsNightChased(player) -> boolean   poursuivi par un vigile de nuit
--   GuardService.StartDriverChase(chase) -> Model?
--       Conducteur du camion (liaison L-083 point 3, TruckEventService) : lance tout de suite une
--       poursuite avec une copie de chase.Template (jamais le modèle de Clément), pieds sur
--       chase.Spawn, sur chase.Target. Renvoie la copie, ou nil (cible déjà poursuivie par un
--       conducteur, sans personnage, modèle sans Humanoid ou HumanoidRootPart). Voir plus bas.
--   GuardService.IsInSafeZone(position) -> boolean        dans une zone safe (tag SafeZone)
--   GuardService.FindGuardModel(name) -> Model?           un modèle du dossier Guards de Clément
--   GuardService.SetFeelChaser(player, model?)
--       a599 (Features.PvPChaseFeel) : poursuivant hors vigile annoncé par ChaseState tant qu'aucun vigile ne poursuit
--       `player` (vol chez un joueur, PvPChaseFeelService) ; nil : retiré.
-- Cantin 14/12 (Features.TutorialGuardNoCatch, Guard/TutoHold, Config/Guards.TutorialHold) : joueur en tuto (TutorialStep > 0)
-- poursuivi par un vigile de jour ou de nuit : jamais attrapé, le vigile court jusqu'à la distance réglée puis la tient.
-- a599 (02/12, Cantin), chacun derrière son interrupteur (X en PROD, XDev en DEV) : GuardThroughShutter (Guard/ShutterPass :
-- rideau et porte des magasins PNJ dans un groupe de collision que « Guards » traverse) ; SingleChaser (_SingleChaser :
-- un seul vigile de jour par magasin, celui qui rentre fait demi-tour au lieu qu'un nouveau sorte).
--
-- Conducteurs du camion (kind « Driver », L-083 point 3) : même poursuite, même capture et même coup
-- que le vigile de jour (chemin, ligne de vue, Balance.Guard.CatchDistance, poussée au marqueur Impact
-- de Catch, étourdi Balance.Guard.CatchStunDuration s, CarryService.Fail(…, "Caught") : le colis du
-- camion est perdu, il n'a pas de rayon où revenir). Ce qui change :
--   - vitesse : la WalkSpeed actuelle de sa cible × chase.SpeedMultiplier, au moins chase.MinSpeed,
--     relue à chaque pas de pilotage : il court toujours un peu plus vite qu'elle. Avec la règle de distance
--     (vague 45, Config/Chase) : ruée, puis la marche de sa cible × 1 + 2 %/s (conducteur, Apply.TruckDriver)
--     ou rapprochement sur un minimum de 2 × sa Speed (policier, Apply.Police) ;
--   - abandon : la cible ne vaut plus la poursuite (chase.Keeps(player) faux : elle ne porte plus le
--     colis du camion, par exemple rangé dans l'inventaire à l'entrée de la zone safe), la zone safe,
--     ou plus de personnage. Ni au bout d'un temps, ni pour l'avance prise (point 4) ;
--   - après la capture ou l'abandon, il ne rentre nulle part : il s'efface en fondu là où il est
--     (Balance.Guard.ReturnFadeTime), sans Tired (pas à son contrat) ;
--   - animations Animations.Driver (Idle, Walk, Run, Catch) ; hors des plafonds des vigiles de jour (9.7) ;
--   - le joueur reçoit ChaseState comme pour un vigile (UI_Chase, MUS_Chase), et chase.CaughtMessage
--     à la capture.
--
-- Policier appelé par un témoin (L-111, WitnessService) : la même poursuite que les conducteurs, lancée
-- par StartDriverChase avec les champs facultatifs de DriverChase : Label (« policier », pour la sortie),
-- Tired (true : il s'essouffle comme un vigile, animations du contrat des vigiles, avant de s'effacer) et
-- GiveUpReason (pour la sortie). Un seul poursuivant de cette famille par joueur (conducteur ou policier).

local CollectionService = game:GetService("CollectionService")
local Debris = game:GetService("Debris")
local PathfindingService = game:GetService("PathfindingService")
local PhysicsService = game:GetService("PhysicsService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local ServerStorage = game:GetService("ServerStorage")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage.Shared
local Balance = require(Shared.Config.Balance)
local Bat = require(Shared.Config.Bat)
local Chase = require(Shared.Config.Chase)
local Night = require(Shared.Config.Night)
local Zones = require(Shared.Config.Zones)
local Format = require(Shared.Format)
local CatchReach = require(Shared.CatchReach)
local SafeZone = require(Shared.SafeZone)
-- Vague 62 (Features.SingleBoxReveal) : ouvreur protégé pendant sa cinématique, attribut RevealProtected du Player
-- posé par StoreHeistService (contrat : Shared/ShelfOpenState.ProtectedAttribute). Lu ici sans require : les faux
-- arbres de bancs plus anciens n'ont pas les modules partagés de la vague 62.
local RevealState = {}
function RevealState.IsProtected(player: any): boolean
	local ok, value = pcall(function(): any
		return player:GetAttribute("RevealProtected") == true or player:GetAttribute("TruckSceneSafe") == true -- L-1029 : scène du camion
			or player:GetAttribute("CutsceneSafe") == true -- L-982 : scènes « home run » et « police » (CutsceneService)
	end)
	return ok and value == true
end
local Animations = require(Shared.Contract.Animations)
local Find = require(Shared.Contract.Find)
local AnimPlayer = require(Shared.Anim.AnimPlayer)
local MarkerSounds = require(Shared.Anim.MarkerSounds)
local Net = require(Shared.Net.Net)

local AntiCheatService = require(script.Parent.AntiCheatService)
local StatsService = require(script.Parent.StatsService)

-- Ce que ce service utilise de CarryService (DEV-017), qui ne requiert jamais GuardService.
type CarryApi = {
	IsCarrying: (player: Player) -> boolean,
	Fail: (player: Player, reason: string) -> (),
	FailNoDrop: (player: Player, reason: string) -> boolean,
	OnCarryStarted: (listener: (player: Player, payload: any) -> ()) -> any,
	OnCarryEnded: (listener: (player: Player, payload: any, result: string, reason: string) -> ()) -> any,
	OnDropExpired: (listener: (dropId: string, payload: any, position: Vector3) -> ()) -> any,
	GetPayload: (player: Player) -> any,
	SetBackToShelfCheck: ((check: ((player: Player) -> boolean)?) -> ())?,
}
local CarryService: CarryApi = require(script.Parent.CarryService) :: any

type AnimPlayerT = AnimPlayer.AnimPlayer

-- Wait : vient d'apparaître (ou, la nuit, vient de repérer un joueur ; ou vient de changer de cible
-- pour le nouveau porteur d'un colis tombé) ; Chase : poursuit ; Catch : vient de rattraper ;
-- Tired : essoufflé après un abandon ; Return : rentre en marchant (la nuit : vers sa ronde) ;
-- Patrol : ronde de nuit ; Follow : va vers le colis tombé au sol de sa cible (6.2) ; Fade :
-- s'efface en fondu avant de disparaître (vigile de jour, L-077).
type GuardState = "Wait" | "Chase" | "Catch" | "Tired" | "Return" | "Patrol" | "Follow" | "Fade"

-- But du retour d'un vigile de jour (L-077) : son GuardSpawn, ou devant la porte du magasin.
type ReturnTarget = "Reserve" | "Door"

-- Day : vigile de jour d'un magasin (5.5) ; Night : vigile de nuit (5.12) ; Driver : conducteur du
-- camion (L-083 point 3).
type GuardKind = "Day" | "Night" | "Driver"

-- Poursuite d'un conducteur du camion, donnée par TruckEventService à StartDriverChase.
export type DriverChase = {
	Template: Model, -- le conducteur de Clément (copié ici, jamais modifié)
	Name: string, -- nom de la copie en jeu
	Target: Player,
	Spawn: CFrame, -- ses pieds à l'apparition, tourné comme ce repère
	Zone: number, -- zone du camion (OnCatch)
	SpeedMultiplier: number, -- × la WalkSpeed actuelle de la cible
	MinSpeed: number,
	Keeps: (player: Player) -> boolean, -- la cible vaut encore la poursuite
	CaughtMessage: string?, -- Notify au joueur attrapé
	-- Policier appelé par un témoin (L-111, WitnessService), facultatifs : sans eux, un conducteur du camion.
	Label: string?, -- nom dans la sortie et les avertissements d'animation (« policier ») ; défaut « conducteur »
	Tired: boolean?, -- true : essoufflé (Tired, contrat des vigiles) avant de s'effacer quand il abandonne
	GiveUpReason: string?, -- pour la sortie, quand Keeps devient faux
	-- Policier (L-118 point 3) : renvoie le joueur attrapé à la base, Night.SendHomeDelay s après le coup.
	SendHome: ((player: Player) -> boolean)?,
	-- Cantin 13/12 (Guard/Sleep) : true pour un policier (WitnessService) : endormi par le boost Sleeping Guards, pas envoyé
	-- pendant le sommeil ; absent : conducteur du camion, jamais endormi.
	Police: boolean?,
}

-- Règles de la nuit, données par NightCycleService à StartNightPatrol.
export type NightHooks = {
	InCorridor: (position: Vector3) -> boolean,
	Ignores: (player: Player) -> boolean,
	SendHome: (player: Player) -> boolean,
}

type Guard = {
	model: Model,
	humanoid: Humanoid,
	root: BasePart,
	rootHeight: number, -- hauteur du centre du HumanoidRootPart au-dessus des pieds
	scale: number, -- Model:GetScale() du modèle (1 pour les rigs du code) : rythme de Run et de Walk
	anims: AnimPlayerT,
	kind: GuardKind,
	label: string, -- pour la sortie : « vigile de STORE_Z1_Superette », « vigile de nuit NightGuard_Z1_1 »
	gaitWalk: number?, -- 02/12 (Features.GuardGaitThrottle) : WalkSpeed du dernier recalage du pas (setWalkSpeed)
	store: Model?, -- magasin du vigile de jour ; nil la nuit
	home: Vector3, -- GuardSpawn, but du retour ; la nuit : point de ronde visé
	zone: number,
	speed: number, -- WalkSpeed de poursuite (ancienne règle ; et Follow)
	-- Poursuite à distance (Config/Chase) : "Rush" (ruée), puis "Hold" (distance gardée) ; a443 : "Law" = la poursuite V3
	-- (Chase.V3, Guard/ChaseLaw : une seule loi, sans phase) ; nil : vitesse fixe (tutoriel, Apply coupé), ou hors
	-- poursuite. Décidé à chaque départ de poursuite (startChase).
	chasePhase: ("Rush" | "Hold" | "Law")?,
	lawCrossOffset: Vector3?, -- a443 (capture au croisement) : écart joueur − vigile vu, au pas d'avant (GuardService._LawCross)
	lawCrossAt: number?, -- a443 : heure de ce pas
	ejectFrom: Vector3?, -- a443 (Chase.V3.Eject) : où le joueur voyait le vigile à la capture (il est éjecté à l'opposé)
	ejected: boolean?, -- a443 : le joueur a déjà été éjecté à la capture, pas de seconde poussée au marqueur Impact
	holdSince: number?, -- fin de la ruée (conducteur du camion : sa vitesse grandit depuis)
	rushStepAt: number?, -- a168 : dernier pas de la ruée (durée d'image, pour anticiper sa fin)
	holdTarget: number?, -- a173 : distance prévue de la poursuite à distance (studs), rappel vers elle
	rampAt: number?, -- 01/12 (Guard/ChaseRamp) : os.clock du déclenchement de la rampe sous le panneau, nil sinon
	holdStepAt: number?, -- a173 : dernier pas de la poursuite à distance
	stuckFrom: Vector3?, -- a249 (Chase.StuckCatch) : position de la cible sur le serveur quand elle a bougé pour la dernière fois
	stuckSince: number?, -- a249 : depuis quand elle n'a pas bougé de Chase.StuckMoveMax studs à l'horizontale
	standingStill: boolean?, -- a249 : elle n'avance plus depuis Chase.StuckCatchTime s (stuckCatchable) : approachCap la traite comme arrêtée
	seenStill: boolean?, -- a250b : vu arrêté depuis son dernier mouvement (chaseInSight) : approachCap ne prend plus ApproachBrakeHidden
	stillCap: number?, -- a250b : plafond d'arrivée sur un voleur arrêté (approachCap) : il ne remonte pas tant qu'il reste arrêté
	blockedFrom: Vector3?, -- a249b : position du vigile quand il a bougé pour la dernière fois (même règle, pour lui)
	blockedSince: number?, -- a249b : depuis quand il n'a pas bougé de Chase.StuckMoveMax studs à l'horizontale
	blockedTrail: { { at: number, position: Vector3 } }?, -- a250 (Chase.StuckProgressShare) : ses positions des dernières StuckCatchTime s
	target: Player?, -- joueur poursuivi, nil hors poursuite
	state: GuardState,
	spawnedAt: number,
	owner: Player?, -- vigile de jour : le voleur pour qui il est apparu (OnGuardGone) ; nil sinon
	intruder: boolean?, -- vigile de jour sorti à la fin du chrono (L-118, ChaseIntruder) : poursuit même sans portage
	intruderUntil: number?, -- intrus sans objet : fin de sa poursuite (Balance.Guard.IntruderChaseTime), posée au 1er pas
	patrol: { Vector3 }, -- points de ronde de sa zone, dans l'ordre (vide le jour)
	patrolIndex: number, -- point visé
	patrolStep: number, -- +1 ou −1 : sens de l'aller-retour
	patrolBlocked: { [string]: boolean }?, -- a529 (L-494) : points de ronde de jour déjà dits injoignables (sortie une fois)
	pauseUntil: number, -- fin de la pause au point de ronde ; 0 = en marche
	patrolPassed: number?, -- 06/12 (Features.GuardPatrolSmooth) : points de ronde de jour passés sans pause depuis la dernière
	patrolLook: Vector3?, -- 06/12 (Features.GuardPatrolSmooth) : direction de la vitrine pendant la pause (pivot sur place)
	onKnock: ((player: Player) -> ())?, -- après le coup (la nuit : renvoi chez lui)
	nextScanAt: number, -- prochain repérage (vigile de nuit)
	stateEndsAt: number, -- fin de Wait, Catch ou Tired
	returnedAt: number,
	nextSteerAt: number,
	nextPathAt: number,
	path: Path,
	pathToken: number, -- change à chaque changement d'état : périme les calculs en cours
	computing: boolean,
	waypoints: { PathWaypoint }?,
	waypointIndex: number,
	pathGoal: Vector3?, -- but du dernier calcul de chemin lancé (L-091 point 1)
	lastSeen: Vector3?, -- poursuite : où il a vu sa cible pour la dernière fois (L-091 point 1)
	chaseAim: Vector3?, -- poursuite en vue : le dernier point donné à MoveTo (interception), nil hors de vue
	chaseAimAt: number?, -- poursuite en vue : quand ce MoveTo a été donné
	nextAimAt: number, -- poursuite en vue : prochain calcul du point d'interception
	chaseVelocity: Vector3?, -- poursuite : vitesse au sol de la cible, lissée (sampleVelocity)
	chaseVelocityAt: number?, -- poursuite : instant de la dernière mesure de cette vitesse
	progressPos: Vector3,
	progressAt: number,
	patrolStepAt: number?, -- a173 : dernier pas de la ronde de nuit (image trop longue : progressAt décalé)
	knockTarget: Player?, -- joueur à projeter au marqueur Impact de Catch
	followPayload: any?, -- Follow : le payload du colis tombé au sol que le vigile suit
	followPosition: Vector3, -- Follow : où il est tombé (là où était la cible au coup)
	followOwner: Player?, -- a231 : porteur attrapé, gardé pour le journal (la cible est déjà vide après Catch)
	agentRadius: number, -- rayon de son agent du PathfindingService (agentFor)
	pathFailures: number, -- calculs de chemin ratés de suite, depuis le dernier changement d'état ou de but
	returnTo: ReturnTarget, -- retour d'un vigile de jour : son but
	returnGoal: Vector3, -- le point visé, au sol (GuardSpawn ou devant la porte)
	doorSpot: Vector3?, -- devant la porte du magasin, côté rue, au sol ; nil sans Door ni Window
	doorStep: Vector3?, -- le dernier pas vers la porte, pendant le fondu
	noPathSince: number, -- retour : début de l'attente sans chemin ni ligne de vue (0 = il avance)
	fadeStartedAt: number,
	fadeReason: string, -- pour la sortie, à la disparition : « rentré », « retour trop long »…
	fadeParts: { [BasePart]: number }, -- Transparency d'origine, pendant le fondu
	fadeDecals: { [Decal]: number },
	connections: { RBXScriptConnection },
	alive: boolean,
	driver: DriverChase?, -- conducteur du camion : sa poursuite ; nil pour un vigile
	revealFrozenAt: number?, -- vague 62 : figé depuis (os.clock()) : sa cible est dans sa cinématique d'ouverture
	thrown: boolean?, -- a518 (L-426, Guard/CatchRagdoll) : sa dernière capture a projeté le voleur en ragdoll (pas de Settle)
	wantSpeed: number?, -- Cantin 09/12 (Features.StoreSpeedCap) : dernière WalkSpeed demandée à setWalkSpeed, avant la limite
	wantCapped: boolean?, -- Cantin 09/12 : cette demande a été limitée (joueur poursuivi dans un magasin, Guard/StoreSpeed)
	route: any?, -- Cantin 09/12 (Features.NightRoutes) : sa route nommée (Guard/NightRoutes.Route), nil sinon
	routePath: Path?, -- Cantin 09/12 : chemin de ronde et de retour, autour des magasins (Costs NightNoStore)
	routeLook: Vector3?, -- Cantin 09/12 : centre du balayage de la pause en cours
	routeSweepAt: number?, -- Cantin 09/12 : début de ce balayage
	resumePending: boolean?, -- Cantin 10/12 (Features.ChaseResumeCalm) : poursuite relancée par retarget (objet repris), pas encore partie
	resumeCalm: boolean?, -- Cantin 10/12 : reprise en cours, l'écart de la projection n'est pas rattrapé (Guard/ChaseResume)
	returnHeldAt: number?, -- Cantin 10/12 (Features.GuardReturnThroughShutter) : dernier fondu du retour retenu (vigile vu), pour la sortie
	catchSeen: Vector3?, -- T-677 (Features.CatchThrowForward) : place jugée au contact (vue, ou fantôme), lue par catch
	catchHow: string?, -- T-677 : règle de cette capture (« croisé », « à l'arrêt »…)
	t677Until: number?, -- T-677 (Studio) : relevé [T677] de la reprise jusqu'à cette heure (os.clock)
	t677At: number?, -- T-677 (Studio) : dernière ligne [T677] de la reprise
	returnSeenAt: number?, -- Cantin 10/12 : dernière fois qu'un joueur l'a vu pendant un fondu retenu (rayons refaits toutes les 0,25 s)
	-- Cantin 18/12 (Features.GuardSafeReturnFade, Guard/SafeReturn) : retour après une poursuite finie en zone safe : « Walk »
	-- (essoufflement puis marche), « Out » (fondu de disparition), « In » (réapparu chez lui, fondu inverse) ; nil sinon.
	safeReturn: ("Walk" | "Out" | "In")?,
}

-- Noms du contrat (2.1, 10.4) lus ici.
local STORE_TAG = "NPCStore"
local GUARD_SPAWN = "GuardSpawn"
local BOUNDS = "Bounds"
local WINDOW = "Window"
local DOOR = "Door"
local INBOX_NAME = "_INBOX_CLEMENT" -- livraisons de Clément : pas encore dans la map
local WINDOW_ID_ATTRIBUTE = "WindowId" -- posé par WindowService sur la vitrine

-- V0 proposé, absent du doc : où le code cherche le modèle de vigile de Clément.
local GUARD_FOLDER = "Guards" -- dans ReplicatedStorage/Assets, puis ServerStorage/Assets
local GUARD_ZONE_NAME = "Guard_Z%d" -- un look par zone (5.5)
local GUARD_COMMON_NAME = "Guard" -- look des zones sans modèle propre

-- Noms posés par le code. KNOCKBACK_NAME, ACTIVE_FOLDER et TARGET_ATTRIBUTE sont aussi écrits
-- dans ChaseController : les changer dans les deux fichiers.
local ACTIVE_FOLDER = "ActiveGuards"
local TARGET_ATTRIBUTE = "TargetUserId"
local KNOCKBACK_NAME = "GuardKnockback"
-- Arrestation de nuit (L-076) : objet posé dans le HumanoidRootPart du joueur pour que son client joue
-- Arrested (même nom dans ChaseController). V0 proposés : durée de vie du signal, durée de la scène si
-- la longueur de l'animation n'est pas encore connue (Arrest de Clément : 2,4 s).
local ARREST_NAME = "GuardArrest"
local ARREST_SIGNAL_LIFE = 3
local ARREST_FALLBACK_LENGTH = 2.4
local STUN_KEY = "GuardStun" -- modificateur de vitesse de StatsService
local FALLBACK_NAME = "Guard_Fallback"

-- Vigiles de nuit (5.12). Tag et attribut du contrat (2.1, 10.4) ; noms des modèles : V0 proposé,
-- absent du doc, comme ceux du jour (à écrire dans la liaison pour Clément).
local NIGHT_PATROL_TAG = "NightPatrol"
local ZONE_ATTRIBUTE = "Zone"
local NIGHT_ZONE_NAME = "NightGuard_Z%d" -- un look par zone, s'il le faut
local NIGHT_COMMON_NAME = "NightGuard" -- look commun des vigiles de nuit (MOD-032)
local NIGHT_CLONE_NAME = "NightGuard_Z%d_%d" -- nom du clone en jeu : zone, numéro
-- V0 proposé, absent du doc : lampe torche du rig de remplacement seulement (le look de Clément
-- apporte la sienne) : une SpotLight dans la tête, portée et angle du cône de détection.
local FLASHLIGHT_NAME = "NightFlashlight"
local FLASHLIGHT_COLOR = Color3.fromRGB(255, 244, 214)
local FLASHLIGHT_BRIGHTNESS = 2
-- V0 proposé, absent du doc : sans animation Catch livrée, le renvoi part tout de suite après le coup.
local NIGHT_FREEZE_MAX = 8 -- immobilisé au plus ce temps entre la capture et le renvoi (s)

-- Messages lus par le joueur (Notify), en anglais (L-036).
local MESSAGES = {
	NightCaught = "Caught by a night guard! Back to your shop.",
}

-- V0 proposé, absent du doc : le coup du vigile qui projette le joueur rattrapé (5.5, comme
-- dans le jeu de référence). Réglable ici.
local KNOCKBACK_SPEED = 40 -- vitesse horizontale donnée au joueur, à l'opposé du vigile (studs/s)
local KNOCKBACK_UP = 25 -- vitesse verticale (studs/s)
local KNOCKBACK_DURATION = 0.15 -- durée de la poussée (s)
-- Catch lancée mais pas encore chargée (durée inconnue) : sans marqueur Impact après ce délai, la
-- poussée part quand même (s). Une Catch chargée attend son marqueur jusqu'à sa fin (impactMaxWait).
local KNOCKBACK_MAX_WAIT = 0.6

-- V0 proposé, absent du doc : comportement du vigile.
local REACTION_DELAY = 0.5 -- il apparaît, puis s'élance après ce délai, sans capture avant (s)
local STEER_INTERVAL = 0.1 -- cadence du pilotage : ligne de vue, MoveTo (s)
-- V0 proposé, absent du doc : une poursuite qui réagit tout de suite (L-091 point 1).
local CHASE_STEER_INTERVAL = 0.05 -- poursuite : ligne de vue à ce rythme (s)
-- V0 proposé, absent du doc (Cantin, 2026-11-11 : il doit nous COUPER la route, tout de suite et sans
-- à-coups, sans recopier nos zigzags) : interception en ligne de vue (chaseInSight).
local CHASE_REAIM_INTERVAL = 0.1 -- en vue : point d'interception recalculé à ce rythme (s)
local INTERCEPT_MAX_TIME = 1.5 -- interception : au plus ce temps d'avance sur la course du joueur (s)
local VELOCITY_SMOOTHING = 0.3 -- vitesse du joueur lissée sur environ ce temps (moyenne exponentielle, s)
local AIM_MIN_CHANGE = 1 -- nouveau MoveTo seulement si le point visé bouge d'au moins ceci (studs)
local AIM_REFRESH = 2 -- MoveTo redonné au moins à ce rythme, même point (Humanoid.MoveTo lâche au bout de 8 s) (s)
local PATH_GOAL_DRIFT = 4 -- derrière un obstacle : chemin recalculé dès que le joueur s'éloigne de ceci de son but (studs)
local WAYPOINT_REACHED = 2 -- distance horizontale à laquelle un point du chemin est atteint (studs)
local KNEE_HEIGHT = 1.5 -- second rayon de la ligne de vue, au-dessus des pieds : voit les obstacles bas (studs)
local SPAWN_SPACING = 3 -- écart entre vigiles apparus au même GuardSpawn, vers la vitrine (studs)
-- Groupe de collision des vigiles, qui ne se heurte pas lui-même : deux vigiles qui se croisent
-- (les 2 vigiles de nuit d'une zone font la même ronde en ligne droite) passent l'un à travers
-- l'autre au lieu de se bloquer et de faire demi-tour au milieu de la ronde (vu en Play le
-- 2026-11-07). Ils restent arrêtés par la map, les joueurs et le mur de nuit.
local GUARD_GROUP = "Guards"
local RETURN_WALK_SPEED = 10 -- retour en marchant (WalkSpeed)
local RETURN_PATH_INTERVAL = 1 -- vigile de nuit : recalcul du chemin du retour à la ronde et de la ronde (s)
local RETURN_MAX_DURATION = 20 -- au-delà, il s'efface là où il est (la nuit : reprend sa ronde) (s)
local RETURN_STUCK_TIME = 2 -- sans avancer d'un stud pendant ce temps, il est bloqué (s)
local PATROL_LONG_FRAME = 0.5 -- a173 : image plus longue (s) = gel du serveur, pas compté dans la ronde
local ARRIVE_DISTANCE = 3 -- à cette distance du GuardSpawn, il est rentré et s'efface (studs)
-- V0 proposé, absent du doc : retour du vigile de jour (L-077, point 1).
local RETURN_NO_PATH_TIMEOUT = 3 -- sans chemin ni ligne de vue pendant ce temps, il s'efface sur place (s)
local DOOR_STOP_DISTANCE = 2 -- arrêt devant la porte : à cette distance, plus son rayon d'agent (studs)
local DOOR_ARRIVE_DISTANCE = 1.5 -- à cette distance du point devant la porte, il y est (studs)
local GROUND_RAY_DOWN = 20 -- recherche du sol sous le point devant la porte (studs)
local RETURN_SIDE_INSET = 0.5 -- rayons des flancs de sa ligne de vue : rayon d'agent moins ceci (studs)
local TIRED_PAUSE = 1.5 -- pause essoufflée si Tired n'est pas livrée (s)
local TIRED_MAX = 4 -- pause essoufflée maximale, même si Tired est plus longue (s)
local CATCH_PAUSE = 1 -- pause après la capture si Catch n'est pas livrée (s)
local CATCH_MAX = 3 -- pause maximale après la capture (s)
-- V0 proposé, absent du doc : le vigile qui suit un colis tombé (6.2) s'arrête à 3 studs de
-- l'endroit du coup, et abandonne de lui-même 2 s après la durée au sol (si OnDropExpired manque).
local FOLLOW_STOP_DISTANCE = 3
local FOLLOW_MARGIN = 2

-- V0 proposé, absent du doc : couleurs du rig de remplacement (gilet orange).
local FALLBACK_VEST = Color3.fromRGB(255, 160, 20)
local FALLBACK_SKIN = Color3.fromRGB(234, 184, 146)
local FALLBACK_PANTS = Color3.fromRGB(45, 50, 65)

-- Agent du PathfindingService, calculé pour chaque vigile d'après sa boîte (agentFor, L-040) :
-- les valeurs par défaut de Roblox pour un rig R15 standard (rayon 2, hauteur 5) sont un plancher.
-- Saut permis, escalade coupée. Le dictionnaire que PathfindingService:CreatePath attend.
type AgentParams = { [string]: any }
-- Cantin 08/12 (Features.GuardStoreCatch, Guard/StoreRun) : la course du vigile de ronde sur un joueur repéré sans objet, à ce pas.
type StoreRunStep = { player: Player, root: BasePart, humanoid: Humanoid, speed: number, aim: Vector3, seen: boolean, keep: number, steer: number }
local AGENT_RADIUS_MIN = 2
local AGENT_HEIGHT_MIN = 5
local WAYPOINT_SPACING = 4

-- Rythme des boucles de marche et de course de Clément (L-048) : la vitesse au sol (studs/s) pour
-- laquelle chacune est faite, à l'échelle 1 (Run : 0,4 s pour ~20 ; Walk : 0,8 s pour ~10), et
-- les bornes de la vitesse de lecture, pour que les pieds ne glissent pas de la zone 1 à la zone 6.
local GAIT_REFERENCE: { [string]: number } = { Run = 20, Walk = 10 }
local GAIT_SPEED_MIN = 0.6
-- Vague 61 (a198) : vitesse réelle × Balance.Stats.RealSpeedScale, la borne haute suit (1,6 à l'échelle 1).
local REAL_SPEED_SCALE = Balance.Stats.RealSpeedScale
local GAIT_SPEED_MAX = 1.6 * REAL_SPEED_SCALE
-- 02/12 (Features.GuardGaitThrottle) : V0 proposé, absent du doc : écart relatif de WalkSpeed sous lequel le pas des
-- pistes Run, Walk et Sprint n'est pas recalé (un pas 5 % trop lent ou trop rapide ne se voit pas).
local GAIT_RESYNC = 0.05

-- Nom des vigiles dans les avertissements d'AnimPlayer, le même de jour et de nuit (mêmes modèles,
-- mêmes noms d'animations) : une animation pas encore livrée n'est signalée qu'une fois.
local ANIM_LABEL = "Vigile"
local DRIVER_ANIM_LABEL = "Conducteur"

-- États du Humanoid jamais utiles à un vigile (9.7 : nage, escalade ; le reste en V0).
local DISABLED_STATES = {
	Enum.HumanoidStateType.Swimming,
	Enum.HumanoidStateType.Climbing,
	Enum.HumanoidStateType.Seated,
	Enum.HumanoidStateType.FallingDown,
	Enum.HumanoidStateType.Ragdoll,
	Enum.HumanoidStateType.GettingUp,
	Enum.HumanoidStateType.PlatformStanding,
}

local IS_STUDIO = RunService:IsStudio()
-- Diagnostic Studio du retard en poursuite (workspace:SetAttribute("ChaseDebug", true)) : compteurs par vigile.
type ChaseTrace = { sight: number, path: number, last: number, hits: { [string]: number } }
local guardDebug: { [any]: ChaseTrace } = setmetatable({}, { __mode = "k" }) :: any

local GuardService = {}
-- a252 (L-244, L-245) : la capture qui se voit (l'objet passe par la main du vigile) et le renvoi de nuit, dans un
-- module d'aide (Guard/CatchPickUp). Absent (faux arbres des bancs plus anciens) : la capture d'avant. Champ et non
-- locale : ce fichier est à la limite de 200 locales de haut niveau (registres).
GuardService._CatchShow = (function(): any
	local ok, result = pcall(function(): any
		return require((script.Parent :: any).Guard.CatchPickUp)
	end)
	return if ok and type(result) == "table" then result else nil
end)() :: any
-- f70c3 (Chase.PathAvoid) : présentoirs bas (Promo_*) contournés par le chemin, saut à la hauteur de la marche
-- (Guard/PathAvoid). Absent : la règle d'avant. Champ et non locale, comme _CatchShow.
GuardService._PathAvoid = (function(): any
	local ok, result = pcall(function(): any
		return require((script.Parent :: any).Guard.PathAvoid)
	end)
	return if ok and type(result) == "table" then result else nil
end)() :: any
-- f70c3b (Chase.Sidestep, T-217) : en vue, il contourne un poteau fin au lieu de le percuter (Guard/Sidestep).
-- Absent : droit sur le point visé. Champ et non locale, comme _CatchShow.
GuardService._Sidestep = (function(): any
	local ok, result = pcall(function(): any
		return require((script.Parent :: any).Guard.Sidestep)
	end)
	return if ok and type(result) == "table" then result else nil
end)() :: any
-- a277 (L-249, Chase.Sprint) : Sprint au lieu de Run au-dessus d'un seuil (Guard/Gait). Absent : Run. Champ et non
-- locale, comme _CatchShow.
GuardService._Gait = (function(): any
	local ok, result = pcall(function(): any
		return require((script.Parent :: any).Guard.Gait)
	end)
	return if ok and type(result) == "table" then result else nil
end)() :: any
-- a269 (Cantin, 20/11 ; Witness.Avoid) : en ronde, en retour et en Follow, il s'écarte sur sa droite d'un PNJ qui vient en
-- face (témoin, vigile ; Npc/NpcAvoid) ; en poursuite, il est seulement suivi (un obstacle pour les autres). Absent :
-- la marche d'avant. Champ et non locale, comme _CatchShow.
GuardService._NpcAvoid = (function(): any
	local ok, result = pcall(function(): any
		return require((script.Parent :: any).Npc.NpcAvoid)
	end)
	return if ok and type(result) == "table" then result else nil
end)() :: any
-- a416 (Cantin, 23/11 : « le vigile attrape de hyper loin ») : la capture vue par le joueur (Guard/ClientView,
-- Chase.ClientView) : retard complet du réseau, position estimée sans plafond, capture mesurée sur la place du vigile
-- telle que ce joueur la voyait, vigile qui traverse les joueurs. Absent : la règle d'avant (a193). Champ et non
-- locale, comme _CatchShow.
GuardService._ClientView = (function(): any
	local ok, result = pcall(function(): any
		return require((script.Parent :: any).Guard.ClientView)
	end)
	return if ok and type(result) == "table" then result else nil
end)() :: any

-- a443 (Cantin, 24/11, refonte de la poursuite ; Chase.V3) : la loi de vitesse de la poursuite V3 (Guard/ChaseLaw, calcul
-- pur) et son interrupteur (Shared/ChaseV3 : Features.ChaseV3, ou ChaseV3Dev dans le jeu DEV). Absents (faux arbres des
-- bancs plus anciens) : la poursuite d'avant. Champs et non locales, comme _CatchShow.
GuardService._ChaseLaw = (function(): any
	local ok, result = pcall(function(): any
		return require((script.Parent :: any).Guard.ChaseLaw)
	end)
	return if ok and type(result) == "table" then result else nil
end)() :: any
GuardService._ChaseV3 = (function(): any
	local ok, result = pcall(function(): any
		return require((Shared :: any).ChaseV3)
	end)
	return if ok and type(result) == "table" then result else nil
end)() :: any
-- a518 (27/11, L-437, L-438, L-426) : vigiles 1,5 fois plus grands (Guard/Scale), ronde de jour dans le magasin
-- (Guard/DayPatrol), voleur attrapé projeté en ragdoll et vigile qui rentre (Guard/CatchRagdoll) ; chacun derrière son
-- interrupteur (Features.GuardScale, GuardDayPatrol, GuardCatchRagdoll, et leurs …Dev). Absents (faux arbres des bancs
-- plus anciens) : la règle d'avant. Champs et non locales, comme _CatchShow.
GuardService._Scale = (function(): any
	local ok, result = pcall(function(): any
		return require((script.Parent :: any).Guard.Scale)
	end)
	return if ok and type(result) == "table" then result else nil
end)() :: any
GuardService._DayPatrol = (function(): any
	local ok, result = pcall(function(): any
		return require((script.Parent :: any).Guard.DayPatrol)
	end)
	return if ok and type(result) == "table" then result else nil
end)() :: any
GuardService._CatchRagdoll = (function(): any
	local ok, result = pcall(function(): any
		return require((script.Parent :: any).Guard.CatchRagdoll)
	end)
	return if ok and type(result) == "table" then result else nil
end)() :: any
-- 29/11 (règle de Cantin, Features.NoHitWhenCaught / NoHitWhenCaughtDev) : Guard/Switch, pour l'attribut GuardStunned
-- (stun, plus bas). Absent (faux arbres des bancs plus anciens) : coupé, aucun attribut.
GuardService._Switch = (function(): any
	local ok, result = pcall(function(): any
		return require((script.Parent :: any).Guard.Switch)
	end)
	return if ok and type(result) == "table" then result else nil
end)() :: any
-- 01/12 (Features.ChaseRamp / ChaseRampDev, Chase.V3.Ramp) : rampe de rapprochement sous le panneau (Guard/ChaseRamp).
-- Absent (faux arbres des bancs plus anciens) : coupé, la loi V3 seule.
GuardService._ChaseRamp = (function(): any
	local ok, result = pcall(function(): any
		return require((script.Parent :: any).Guard.ChaseRamp)
	end)
	return if ok and type(result) == "table" then result else nil
end)() :: any
-- Cantin 10/12 (Features.ChaseResumeCalm / …Dev, Chase.Resume) : reprise après une capture sans bond de rattrapage, et
-- plafond de vitesse par rapport à la vitesse de zone (Guard/ChaseResume). Absent (faux arbres des bancs) : comme avant.
GuardService._ChaseResume = (function(): any
	local ok, result = pcall(function(): any
		return require((script.Parent :: any).Guard.ChaseResume)
	end)
	return if ok and type(result) == "table" then result else nil
end)() :: any
-- Cantin 09/12 (Features.StoreSpeedCap / …Dev, Balance.StoreSpeedCap) : course du vigile de jour limitée sous la vitesse du
-- joueur poursuivi tant qu'il est dans un magasin PNJ (Guard/StoreSpeed, _StoreCap dans setWalkSpeed). Absent (faux
-- arbres des bancs plus anciens) : comme avant.
GuardService._StoreSpeed = (function(): any
	local ok, result = pcall(function(): any
		return require((script.Parent :: any).Guard.StoreSpeed)
	end)
	return if ok and type(result) == "table" then result else nil
end)() :: any
-- Cantin 09/12 (Features.NightRoutes / …Dev) : rondes nommées des vigiles de nuit (Guard/NightRoutes). Absent (faux
-- arbres des bancs plus anciens) : comme avant.
GuardService._NightRoutes = (function(): any
	local ok, result = pcall(function(): any
		return require((script.Parent :: any).Guard.NightRoutes)
	end)
	return if ok and type(result) == "table" then result else nil
end)() :: any
-- Cantin 13/12 (Features.SleepGuardsBoost / …Dev, boost Robux « Sleeping Guards 60s ») : vigiles de jour, de nuit et
-- policiers endormis pour tout le serveur (Guard/Sleep : update, spawnGuard, retarget, StartDriverChase, IsInGuardLight).
-- Absent (faux arbres des bancs plus anciens) : jamais endormis, comme avant.
GuardService._Sleep = (function(): any
	local ok, result = pcall(function(): any
		return require((script.Parent :: any).Guard.Sleep)
	end)
	return if ok and type(result) == "table" then result else nil
end)() :: any
-- L-987 (22/12, Features.GuardLife / …Dev) : ce que fait le vigile de jour (ronde, pause, repérage, sommeil, départ), posé en
-- attributs pour GuardLifeController (Guard/Life ; apparence seulement). Absent (faux arbres des vieux bancs) : rien.
GuardService._Life = (function(): any
	local ok, result = pcall(function(): any
		return require((script.Parent :: any).Guard.Life)
	end)
	return if ok and type(result) == "table" then result else nil
end)() :: any
-- L-832 (Cantin 14/12, Features.InvisibleBoost / …Dev, boost Robux « Invisible ») : joueur invisible sans objet tenu ni porté,
-- pas vu des vigiles, policiers et conducteurs (Guard/Invisible : hiddenFromNight, spawnGuard, StartDriverChase, update).
-- Absent (faux arbres des bancs plus anciens) : personne n'est caché, comme avant.
GuardService._Invisible = (function(): any
	local ok, result = pcall(function(): any
		return require((script.Parent :: any).Guard.Invisible)
	end)
	return if ok and type(result) == "table" then result else nil
end)() :: any
-- a599 (02/12, Features.GuardThroughShutter / …Dev) : rideau et porte des magasins PNJ traversés par les vigiles
-- (Guard/ShutterPass, lancé par Start). Absent (faux arbres des bancs plus anciens) : comme avant.
GuardService._ShutterPass = (function(): any
	local ok, result = pcall(function(): any
		return require((script.Parent :: any).Guard.ShutterPass)
	end)
	return if ok and type(result) == "table" then result else nil
end)() :: any
-- a599 (Features.PvPChaseFeel / …Dev, PvPChaseFeelService) : poursuivant « de ressenti » annoncé par ChaseState à un
-- voleur chez un joueur quand aucun vigile ne le poursuit (SetFeelChaser) ; par joueur, le Model montré.
GuardService._FeelChasers = setmetatable({}, { __mode = "k" }) :: any
-- L-602 (05/12, Features.GuardAlert / …Dev) : le vigile de ronde en alerte, lampe et jauge « ? » (Guard/DayAlert,
-- _AlertTick). Absent (faux arbres des bancs plus anciens) : comme avant. Champ et non locale, comme _CatchShow.
GuardService._DayAlert = (function(): any
	local ok, result = pcall(function(): any
		return require((script.Parent :: any).Guard.DayAlert)
	end)
	return if ok and type(result) == "table" then result else nil
end)() :: any
-- Cantin 18/12 (Features.GuardSafeReturnFade ; Guard/SafeReturn) : retour par fondu après une poursuite finie en zone safe
-- (_SafeReturnMark, _SafeReturnStep, _SafeReturnFade). Absent (faux arbres des bancs plus anciens) : comme avant.
GuardService._SafeReturn = (function(): any
	local ok, result = pcall(function(): any
		return require((script.Parent :: any).Guard.SafeReturn)
	end)
	return if ok and type(result) == "table" then result else nil
end)() :: any
-- Cantin (05/12, Features.GuardFlashlight ; Guard/Flashlight) : lampe torche en main des vigiles (jour : Guard/DayAlert.Sync ;
-- nuit : spawnNightGuard). Absent (faux arbres des bancs plus anciens) : comme avant.
GuardService._Flashlight = (function(): any
	local ok, result = pcall(function(): any
		return require((script.Parent :: any).Guard.Flashlight)
	end)
	return if ok and type(result) == "table" then result else nil
end)() :: any
-- Origine de la détection du vigile de jour (L-602, L-616) : la lentille de sa lampe en main quand la lumière du code y
-- est (Guard/DayAlert.Eye), sinon son HumanoidRootPart, comme avant.
GuardService._EyeOf = function(guard: any): Vector3
	local alert: any = GuardService._DayAlert
	local eye: any = if alert ~= nil then alert.Eye else nil
	if eye ~= nil then
		return (eye :: any)(guard.root)
	end
	return guard.root.Position
end
GuardService._ChaseOnTake = nil :: any -- Cantin 05/12 (Features.ChaseOnTake) : posé plus bas, avec _StealthTake
-- Cantin 10/12 soir (Features.ChaseOnStoreExit) : objets pris sans être vus dont le vigile attend la sortie du porteur,
-- [payload] = { player, store } ; _ExitWatchTick (posé plus bas, avec _ChaseOnTake) est appelé à chaque pas (step).
-- Shared/StoreZone cherché sans erreur : les faux arbres des vieux bancs ne l'ont pas (repli : Bounds du magasin).
GuardService._ExitWatch = setmetatable({}, { __mode = "k" }) :: any
GuardService._ExitWatchTick = nil :: any
GuardService._DeferToExit = nil :: any
GuardService._DeferPickup = nil :: any
GuardService._InStoreBounds = nil :: any
GuardService._StoreZone = (if Shared:FindFirstChild("StoreZone") then require(Shared:FindFirstChild("StoreZone") :: any) else nil) :: any
-- Cantin (05/12, Features.GuardInspect ; Guard/Inspect) : inspection du dernier endroit aperçu. Absent : comme avant.
GuardService._Inspect = (function(): any
	local ok, result = pcall(function(): any
		return require((script.Parent :: any).Guard.Inspect)
	end)
	return if ok and type(result) == "table" then result else nil
end)() :: any
-- L-933 (Clément 16/12, Features.GuardNoTurnOnGlass ; Guard/GlassMark) : à la casse, plus de regard vers la vitrine, au plus
-- un « ? » (BB_GuardSuspicious). Absent (faux arbres des bancs plus anciens) : comme avant.
GuardService._GlassMark = (function(): any
	local ok, result = pcall(function(): any
		return require((script.Parent :: any).Guard.GlassMark)
	end)
	return if ok and type(result) == "table" then result else nil
end)() :: any
-- Cantin (06/12, Features.GuardPatrolSmooth ; Guard/PatrolSmooth) : ronde de jour sans arrêt à chaque point, pivot doux à
-- la pause, un chemin par tronçon. Absent (faux arbres des bancs plus anciens) : la ronde d'avant.
GuardService._PatrolSmooth = (function(): any
	local ok, result = pcall(function(): any
		return require((script.Parent :: any).Guard.PatrolSmooth)
	end)
	return if ok and type(result) == "table" then result else nil
end)() :: any
-- Cantin (06/12, Features.GuardNavV2 ; Guard/Nav) : passage du corps avant tout déplacement direct, détour gardé, déblocage
-- après marche sur place, relevé [GuardNav]. Absent (faux arbres des bancs plus anciens) : comme avant.
GuardService._Nav = (function(): any
	local ok, result = pcall(function(): any
		return require((script.Parent :: any).Guard.Nav)
	end)
	return if ok and type(result) == "table" then result else nil
end)() :: any
-- Guard/Nav allumé (Features.GuardNavV2 / …Dev) : le module, sinon nil (le déplacement d'avant).
GuardService._NavOn = function(): any
	local nav: any = GuardService._Nav
	return if nav ~= nil and nav.On() then nav else nil
end
-- Cantin (06/12, Features.GuardConeMatch ; Guard/ConeMatch) : le serveur voit ce que le joueur voit (trajet balayé entre
-- deux contrôles, pose du vigile affichée chez le joueur, marge du corps). Absent (faux arbres des bancs plus anciens) :
-- un point par contrôle, comme avant.
GuardService._ConeMatch = (function(): any
	local ok, result = pcall(function(): any
		return require((script.Parent :: any).Guard.ConeMatch)
	end)
	return if ok and type(result) == "table" then result else nil
end)() :: any
-- Guard/ConeMatch allumé (Features.GuardConeMatch / …Dev) : le module, sinon nil (la détection d'avant).
GuardService._ConeMatchOn = function(): any
	local match: any = GuardService._ConeMatch
	return if match ~= nil and match.On() then match else nil
end
-- Cantin (07/12, Features.ChaseIntercept ; Guard/Intercept, Shared/ChaseIntercept) : voleur qui revient vers le vigile en
-- poursuite V3 (rendez-vous devant lui, pas de côté de la place jugée, capture sur le corps au croisement) ; et
-- Features.ChaseStopCatch (Guard/StopCatch) : voleur à l'arrêt attrapé au contact affiché, approche finie près d'un
-- rayon, élan relevé. Absents (faux arbres des bancs plus anciens) : comme avant. _InterceptOn et _StopCatchOn (plus
-- bas, après ruleKindOf) rendent le module s'il s'applique à ce vigile, sinon nil.
GuardService._Intercept = (function(): any
	local ok, result = pcall(function(): any
		return require((script.Parent :: any).Guard.Intercept)
	end)
	return if ok and type(result) == "table" then result else nil
end)() :: any
GuardService._StopCatch = (function(): any
	local ok, result = pcall(function(): any
		return require((script.Parent :: any).Guard.StopCatch)
	end)
	return if ok and type(result) == "table" then result else nil
end)() :: any
-- Cantin (07/12 soir, Features.ChaseCloseIntercept ; Guard/Close, Shared/ChaseClose) : poursuite d'interception à courte
-- distance (le vigile que voit le joueur poursuivi est un fantôme rejoué ici, jugé par les règles de capture ; le vrai
-- vigile court vers la place où il sera ; plus d'arrêt net anticipé). Même API que Guard/Intercept, qu'il remplace quand
-- il est allumé (_InterceptOn le rend alors à sa place). Absent (faux arbres des bancs plus anciens) : comme avant.
GuardService._Close = (function(): any
	local ok, result = pcall(function(): any
		return require((script.Parent :: any).Guard.Close)
	end)
	return if ok and type(result) == "table" then result else nil
end)() :: any
GuardService._InterceptOn = nil :: any
GuardService._StopCatchOn = nil :: any
-- Cantin 14/12 (Features.TutorialGuardNoCatch, Guard/TutoHold) : joueur en tuto (TutorialStep > 0) poursuivi par un vigile
-- de jour ou de nuit : poursuite simple (followsDistanceRule), distance tenue à chaque image et aucune capture
-- (_TutoHoldStep, dans chaseStep), pas de course pour l'attraper dans le magasin (_StoreRunSpeed). Absent : comme avant.
GuardService._TutoHold = (function(): any
	local ok, result = pcall(function(): any
		return require((script.Parent :: any).Guard.TutoHold)
	end)
	return if ok and type(result) == "table" then result else nil
end)() :: any
GuardService._TutoHoldOn = nil :: any
GuardService._TutoHoldStep = nil :: any
-- Cantin (07/12) : relevé temporaire [ChaseLog] de la poursuite (Guard/ChaseLog ; attribut ChaseLog du Workspace, Studio
-- et DEV seulement) : départ, fin et capture écrits ici ; demi-tour et arrêt par Guard/Intercept et Guard/StopCatch.
-- Absent ou attribut absent : rien.
GuardService._ChaseLog = (function(): any
	local ok, result = pcall(function(): any
		return require((script.Parent :: any).Guard.ChaseLog)
	end)
	return if ok and type(result) == "table" then result else nil
end)() :: any
-- Cantin (06/12, Features.GuardNoticeTrot ; Guard/Notice) : dès le premier contrôle vu, le vigile de ronde se tourne vers
-- le joueur et le suit au petit trot pendant que le « ? » monte (_NoticeObserve, _NoticeStep). Absent : comme avant.
GuardService._Notice = (function(): any
	local ok, result = pcall(function(): any
		return require((script.Parent :: any).Guard.Notice)
	end)
	return if ok and type(result) == "table" then result else nil
end)() :: any
GuardService._Notices = setmetatable({}, { __mode = "k" }) :: any -- Guard/Notice.Record par modèle de vigile
GuardService._NoticeObserve = nil :: any -- posés plus bas, après _InspectStep
GuardService._NoticeStep = nil :: any
GuardService._NoticeReset = nil :: any
-- Cantin (06/12) : relevé temporaire [GuardNotice] (Guard/NoticeLog ; attribut GuardNoticeLog du Workspace, Studio et DEV
-- seulement). Absent ou attribut absent : rien.
GuardService._NoticeLog = (function(): any
	local ok, result = pcall(function(): any
		return require((script.Parent :: any).Guard.NoticeLog)
	end)
	return if ok and type(result) == "table" then result else nil
end)() :: any
-- Le relevé s'il est allumé, sinon nil.
GuardService._NoticeLogOn = function(): any
	local noticeLog: any = GuardService._NoticeLog
	return if noticeLog ~= nil and noticeLog.On() then noticeLog else nil
end
-- Cantin (07/12, Features.GuardStateReadable ; Guard/Readable) : l'état du vigile de ronde dit à chaque joueur (Seen,
-- Searching, GaveUp, Chase), son de détection réarmé, lentille de la lampe qui vise le joueur. Absent : comme avant.
GuardService._Readable = (function(): any
	local ok, result = pcall(function(): any
		return require((script.Parent :: any).Guard.Readable)
	end)
	return if ok and type(result) == "table" then result else nil
end)() :: any
-- Cantin (06/12, audit L-566, Features.ClientMarkerSounds) : Catch_Impact joué chez les joueurs proches (Npc/NearSound).
-- Absent (faux arbres des bancs plus anciens) : MarkerSounds.play sur le serveur, comme avant.
GuardService._NearSound = (function(): any
	local ok, result = pcall(function(): any
		return require((script.Parent :: any).Npc.NearSound)
	end)
	return if ok and type(result) == "table" then result else nil
end)() :: any
GuardService._MarkerSound = function(name: string, at: Instance?)
	local near: any = GuardService._NearSound
	if near ~= nil then
		near.play(name, at)
	else
		MarkerSounds.play(name, at)
	end
end
GuardService._Inspections = setmetatable({}, { __mode = "k" }) :: any -- Guard/Inspect.Record par modèle de vigile
GuardService._InspectWindows = setmetatable({}, { __mode = "k" }) :: any -- vitrine de chaque magasin, false sans
GuardService._InspectBroken = setmetatable({}, { __mode = "k" }) :: any -- vitrine cassée au dernier repérage
GuardService._InspectObserve = nil :: any -- posés plus bas, après _AlertTick
GuardService._InspectStep = nil :: any
GuardService._InspectReset = nil :: any
GuardService._AlertTick = nil :: any -- posé plus bas, après ChaseIntruder (bloc L-602)
GuardService._StealthTake = nil :: any -- L-602 (discrétion) : posé plus bas, avec _AlertTick
GuardService._StealthSees = nil :: any -- L-616 : posés plus bas, avant Start
GuardService._InGrace = nil :: any
GuardService._FilmGraceOn = nil :: any -- Cantin 18/12 (GuardGraceAfterFilm) : posés plus bas, avec _InGrace
GuardService._GraceDelay = nil :: any
GuardService._StealthSeesAt = nil :: any -- Cantin 06/12 (Guard/ConeMatch, relevé [GuardNotice]) : posés plus bas, avec _StealthSees
GuardService._StealthBlockers = nil :: any
GuardService._InLight = nil :: any
GuardService._InspectBegin = nil :: any -- Cantin 06/12 (Guard/Notice) : posés plus bas, avec _InspectObserve et _NoticeStep
GuardService._NoticeEnd = nil :: any
GuardService._NoticeStateOf = nil :: any
GuardService._NoticeFollow = nil :: any -- Cantin 07/12 soir (Features.GuardNoticeTrot2x) : posé plus bas, avec _NoticeObserve
GuardService._Guarded = nil :: any -- posé plus bas, avec _NoticeReset (après warnOnce)
-- Cantin (08/12, Features.GuardLostSearch et GuardStoreCatch ; Guard/StoreRun) : le vigile de ronde qui perd de vue un
-- joueur repéré court au dernier endroit vu, cherche, puis abandonne ; il court droit sur un joueur repéré sans objet et
-- l'attrape au contact. Absent : comme avant. Les fonctions sont posées plus bas, avec _NoticeStep.
GuardService._StoreRun = (function(): any
	local ok, result = pcall(function(): any
		return require((script.Parent :: any).Guard.StoreRun)
	end)
	return if ok and type(result) == "table" then result else nil
end)() :: any
GuardService._StoreRunStates = setmetatable({}, { __mode = "k" }) :: any -- relevé du contact (Guard/StoreRun.Contact) par modèle
GuardService._StoreRunFor = nil :: any
GuardService._StoreRunSpeed = nil :: any
GuardService._StoreRunStart = nil :: any
GuardService._StoreRunCatch = nil :: any
GuardService._StoreRunHolds = nil :: any
GuardService._SearchSpec = nil :: any
GuardService._SignsV2On = nil :: any -- Cantin 08/12 (Features.GuardSignsV2) : posés plus bas, avec _NoticeStep
GuardService._SignsV2 = nil :: any
GuardService._SignsV2Clear = nil :: any
GuardService._Unstick = nil :: any -- Cantin 08/12 (Features.GuardRunUnstick)
GuardService._ExitStop = nil :: any -- Cantin 08/12 (Features.GuardStoreExitStop) : posé plus bas, avec _NoticeStep
GuardService._LetGo = nil :: any -- posés plus bas, avec _ExitStop
GuardService._UnboxBlindStop = nil :: any
-- Clément 12/12 (L-806, Features.GuardBlindDuringUnbox ; Guard/UnboxBlind) : le vigile de ronde lâche le joueur qui ouvre
-- un colis. Absent (faux arbres des bancs) : comme avant.
GuardService._UnboxBlind = (function(): any
	local ok, result = pcall(function(): any
		return require((script.Parent :: any).Guard.UnboxBlind)
	end)
	return if ok and type(result) == "table" then result else nil
end)() :: any
GuardService._SignLog = nil :: any
GuardService._BlockLog = nil :: any
-- Cantin 08/12 : noms des attributs de signe (champ : limite des 200 locales). Cherché sans erreur : les faux arbres des
-- vieux bancs n'ont pas ce module, et seuls les signes V2 (GuardSignsV2) s'en servent.
GuardService._WitnessGauge = (
	if Shared:FindFirstChild("WitnessGauge") then require(Shared:FindFirstChild("WitnessGauge") :: any) else nil
) :: any
-- Cantin 08/12 (Features.ChaseCloseSmooth et GuardReturnSmooth) : vitesse tenue au lâcher du fantôme (_SmoothLaw, posé
-- plus bas avec _LawSpeed), relevés temporaires [VigieOscillation] et [VigieRetour] (Studio seulement).
GuardService._SmoothLaw = nil :: any
GuardService._SmoothAim = nil :: any
GuardService._SmoothApproach = nil :: any
GuardService._SmoothSpeeds = setmetatable({}, { __mode = "k" }) :: any
GuardService._ReturnHolds = setmetatable({}, { __mode = "k" }) :: any
-- Config/Guards (champ : limite des 200 locales). Cherché sans erreur, comme RevealState plus haut : les faux arbres des
-- vieux bancs n'ont pas ce module ; seules les fonctions du vigile du 08/12 s'en servent.
GuardService._GuardsCfg = (
	if Shared.Config:FindFirstChild("Guards") then require(Shared.Config:FindFirstChild("Guards") :: any) else nil
) :: any
GuardService._OscLog = function(message: string)
	if IS_STUDIO then
		print(`[VigieOscillation] {message}`)
	end
end
GuardService._ReturnLog = function(message: string)
	if IS_STUDIO then
		print(`[VigieRetour] {message}`)
	end
end
-- T-677 (Cantin 10/12 soir : les 3 bugs revus en séance V1 candidate) : relevé TEMPORAIRE [T677] de la reprise, du fondu
-- du retour et de la projection, Studio seulement. À retirer une fois T-677 passé.
GuardService._T677Log = function(message: string)
	if IS_STUDIO then
		print(`[T677] {message}`)
	end
end
-- L-602 : objets pris sans être vus (_StealthTake), jusqu'à ce qu'un vigile en voie le porteur : repris au sol, aucun
-- vigile ne ressort pour eux tant que le vigile de ronde ne voit pas le nouveau porteur.
GuardService._StealthItems = setmetatable({}, { __mode = "k" }) :: any

local guards: { Guard } = {} -- vigiles de jour
-- Heure (os.clock) où le dernier vigile de jour d'un magasin est parti (rentré, effacé…) : la vitrine
-- ne se reconstruit, et le magasin ne se rouvre, que Balance.Guard.ReopenAfterReturn s plus tard.
local lastGoneAt: { [Model]: number } = {}
local chasedBy: { [Player]: Guard } = {} -- par un vigile de jour
local nightGuards: { Guard } = {}
local nightChasedBy: { [Player]: Guard } = {}
local driverGuards: { Guard } = {} -- conducteurs du camion (L-083 point 3)
local driverChasedBy: { [Player]: Guard } = {}
local nightHooks: NightHooks? = nil -- règles de la nuit en cours ; nil le jour
local nightToken = 0 -- change à chaque StartNightPatrol et StopNightPatrol : périme les lancements en cours
local chaseSent: { [Player]: Model } = {} -- vigile annoncé au joueur par ChaseState(true, …)
local caughtAtNight: { [Player]: boolean } = {} -- attrapé la nuit, pas encore renvoyé : plus visé
local stunTokens: { [Player]: number } = {}
export type CatchListener = (player: Player, zone: number, night: boolean, carrying: boolean) -> ()
local catchListeners: { CatchListener } = {}
export type GoneListener = (thief: Player, store: Model) -> ()
local goneListeners: { GoneListener } = {}
-- Colis tombés au sol après un coup de batte (6.2), par payload (la table que CarryService garde) :
-- le vigile qui le suit, et tous les colis au sol (suivis ou non) jusqu'à leur prise ou leur fin.
local following: { [any]: Guard } = {}
local droppedPayloads: { [any]: boolean } = setmetatable({}, { __mode = "k" }) :: any
-- a114 : objets liés (voir l'en-tête, « Objet lié »), par payload NPCItem : le magasin, le vigile lié (nil :
-- aucun pour l'instant, un vigile de ce magasin ressortira à la prochaine prise) et le porteur actuel.
type Link = { store: Model, guard: Guard?, carrier: Player? }
local links: { [any]: Link } = {}
-- a174 : captures par objet porté (payload NPCItem), voir l'en-tête (« Troisième capture »).
local itemCatches: { [any]: number } = setmetatable({}, { __mode = "k" }) :: any
local activeFolder: Folder? = nil
local fallbackTemplate: Model? = nil
local fallbackBuilding = false
local warned: { [string]: boolean } = {}

local rayParams = RaycastParams.new()
rayParams.FilterType = Enum.RaycastFilterType.Exclude
rayParams.RespectCanCollide = true -- volumes Bounds, vitre cassée, colis porté : ne cachent rien
rayParams.IgnoreWater = true

-- Le marqueur de Catch dans le contrat 2.4 (Impact).
local CATCH_MARKER = "Impact"
for _, spec in Animations.Guard do
	local marker = spec.Marker
	if spec.Name == "Catch" and marker then
		CATCH_MARKER = marker
	end
end

-- Outils ----------------------------------------------------------------------------------

local function log(message: string)
	if IS_STUDIO then
		print(`[GuardService] {message}`)
	end
end

local function warnOnce(key: string, message: string)
	if warned[key] then
		return
	end
	warned[key] = true
	warn(`[GuardService] {message}`)
end

local function isPositiveNumber(value: any): boolean
	return type(value) == "number" and value == value and value > 0 and value < math.huge
end

local function flat(v: Vector3): Vector3
	return Vector3.new(v.X, 0, v.Z)
end

-- T-677 (Features.CatchThrowForward ; Cantin 10/12 soir : « fait demi-tour vers le vigile et se fait attraper : il est
-- projeté vers lui ou derrière lui ») : la place d'où part la projection (Guard/CatchRagdoll.Throw : « du vigile vers le
-- joueur » = position du porteur − cette place ; Forward retourne l'élan qui va contre).
-- Cause : catch passait `ghostPlace or guard.root.Position`, une place prise à un autre instant que la position reçue du
-- porteur (un retard compensé en arrière) : le vrai vigile au moment présent, ou le fantôme prévu au contact retard +
-- 0,4 s en avant (Guard/Close.Impact). La capture, elle, se juge sur la place VUE (Guard/ClientView.Seen, ou le
-- fantôme rejoué) face à la position reçue, et les joueurs traversent les vigiles : de face (demi-tour), le vrai vigile a
-- continué de courir pendant le retard et se trouve déjà de l'autre côté du porteur ; « du vigile vers le joueur » est
-- alors retourné et Forward renvoie le porteur vers le vigile ou derrière lui (banc t677, projection).
-- Allumé : la place jugée au contact (`seen`, même instant que la position reçue). Capture « croisé » (ils se sont croisés
-- depuis le pas d'avant : la place jugée est déjà passée de l'autre côté), ou place jugée sur lui (moins d'1 stud) : la
-- course relative au contact, vigile moins porteur (`guardRun` − `runnerRun`, deux vitesses, sans retard de place) : il
-- est repoussé dans le sens où le vigile arrivait sur lui ; sous Guards.CatchRagdoll.V2.RunnerMinSpeed studs/s, ou sans
-- vitesse du vigile : `old`. Coupé, ou sans place jugée : `old`, exactement.
GuardService._ThrowFrom = function(old: Vector3, seen: Vector3?, how: string?, body: Vector3?, guardRun: Vector3?, runnerRun: Vector3?): (Vector3, string)
	local switch = GuardService._Switch
	if switch == nil or not switch.On("CatchThrowForward") or body == nil or seen == nil then
		return old, "place du vigile (d'avant)"
	end
	local here: Vector3 = body
	local v2 = ((GuardService._GuardsCfg or {}).CatchRagdoll or {}).V2
	local min = if type(v2) == "table" and isPositiveNumber(v2.RunnerMinSpeed) then v2.RunnerMinSpeed else math.huge
	local relative = if guardRun then flat(guardRun) - flat(runnerRun or Vector3.zero) else Vector3.zero
	local relativeOk = guardRun ~= nil and relative.Magnitude >= min
	local gap = flat(here - (seen :: Vector3)).Magnitude
	if relativeOk and (how == "croisé" or gap < 1) then
		return here - relative.Unit, "course du vigile sur le porteur"
	end
	if gap >= 1 then
		return seen :: Vector3, "place jugée au contact"
	end
	return old, "place du vigile (d'avant)"
end

-- Dans la map : Workspace, hors du dépôt des livraisons de Clément.
local function inMap(inst: Instance): boolean
	if not inst:IsDescendantOf(Workspace) then
		return false
	end
	local inbox = Workspace:FindFirstChild(INBOX_NAME)
	return inbox == nil or not inst:IsDescendantOf(inbox)
end

-- HumanoidRootPart et Humanoid vivant d'un joueur, sinon nil.
local function bodyOf(player: Player): (BasePart?, Humanoid?)
	local character = player.Character
	if character == nil then
		return nil, nil
	end
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	local root = character:FindFirstChild("HumanoidRootPart")
	if humanoid == nil or humanoid.Health <= 0 or root == nil or not root:IsA("BasePart") then
		return nil, nil
	end
	return root :: BasePart, humanoid
end

-- Zone safe ---------------------------------------------------------------------------------

local function insideBox(cframe: CFrame, size: Vector3, position: Vector3): boolean
	local p = cframe:PointToObjectSpace(position)
	return math.abs(p.X) <= size.X / 2 and math.abs(p.Y) <= size.Y / 2 and math.abs(p.Z) <= size.Z / 2
end

-- Tag SafeZone, dans la map : Shared/SafeZone, seul point de vérité depuis a157 (même règle qu'avant).
local function isInSafeZone(position: Vector3): boolean
	return SafeZone.Contains(position)
end

-- Magasin et modèle -------------------------------------------------------------------------

-- Le magasin d'un colis : payload.StoreId = nom du modèle, ou WindowId de sa vitrine
-- (WindowService : nom du modèle, suffixe _2… en cas de doublon).
local function findStore(storeId: string): Model?
	for _, inst in CollectionService:GetTagged(STORE_TAG) do
		if inst:IsA("Model") and inMap(inst) then
			if inst.Name == storeId then
				return inst :: Model
			end
			local window = Find.path(inst, WINDOW)
			if window and window:GetAttribute(WINDOW_ID_ATTRIBUTE) == storeId then
				return inst :: Model
			end
		end
	end
	return nil
end

-- Le point d'apparition, à plat, tourné comme le GuardSpawn (vers la vitrine).
local function spawnFrame(store: Model): CFrame
	local spawn = Find.path(store, GUARD_SPAWN)
	local frame: CFrame
	if spawn and spawn:IsA("Attachment") then
		frame = (spawn :: Attachment).WorldCFrame
	else
		warnOnce(`spawn:{store.Name}`, `{store.Name} : GuardSpawn absent (10.4), vigile posé au pivot du magasin`)
		frame = store:GetPivot()
	end
	local look = flat(frame.LookVector)
	if look.Magnitude < 1e-3 then
		look = Vector3.new(0, 0, -1)
	end
	return CFrame.lookAt(frame.Position, frame.Position + look.Unit)
end

-- Le modèle `name` du dossier Guards de Clément (ReplicatedStorage/Assets, puis ServerStorage/Assets),
-- avec un Humanoid ; nil s'il n'est pas livré.
local function findGuardModel(name: string): Model?
	for _, service in { ReplicatedStorage, ServerStorage } :: { Instance } do
		local assets = service:FindFirstChild("Assets")
		local folder = if assets then assets:FindFirstChild(GUARD_FOLDER) else nil
		local model = if folder then folder:FindFirstChild(name) else nil
		if model and model:IsA("Model") and model:FindFirstChildOfClass("Humanoid") then
			return model :: Model
		end
	end
	return nil
end

-- Le modèle de Clément pour cette zone, s'il est livré. L-1019 (23/12) : une zone neuve sans le sien ni le commun prend celui de
-- la zone d'avant (7 : Guard_Z6) plutôt que le personnage nu de Roblox.
local function findTemplate(zone: number): Model?
	local own = findGuardModel(string.format(GUARD_ZONE_NAME, zone)) or findGuardModel(GUARD_COMMON_NAME)
	for before = zone - 1, 1, -1 do
		own = own or findGuardModel(string.format(GUARD_ZONE_NAME, before))
	end
	return own
end

-- Dernier recours si Roblox ne crée pas de rig : des blocs soudés et un Humanoid R15 sans jambes,
-- porté par sa HipHeight.
local function buildBlockRig(): Model
	local model = Instance.new("Model")
	local function block(name: string, size: Vector3, y: number, color: Color3): Part
		local part = Instance.new("Part")
		part.Name = name
		part.Size = size
		part.CFrame = CFrame.new(0, y, 0)
		part.Color = color
		part.TopSurface = Enum.SurfaceType.Smooth
		part.BottomSurface = Enum.SurfaceType.Smooth
		part.Parent = model
		return part
	end
	local root = block("HumanoidRootPart", Vector3.new(2, 2, 1), 3, FALLBACK_VEST)
	root.Transparency = 1
	local torso = block("UpperTorso", Vector3.new(2, 2.5, 1), 3.25, FALLBACK_VEST)
	local head = block("Head", Vector3.new(1.2, 1.2, 1.2), 5.1, FALLBACK_SKIN)
	for _, part in { torso, head } do
		local weld = Instance.new("WeldConstraint")
		weld.Part0 = root
		weld.Part1 = part
		weld.Parent = root
	end
	local humanoid = Instance.new("Humanoid")
	humanoid.RigType = Enum.HumanoidRigType.R15
	humanoid.HipHeight = 2
	humanoid.RequiresNeck = false
	humanoid.Parent = model
	model.PrimaryPart = root
	return model
end

-- Rig R15 de remplacement, tant que Clément n'a pas livré de vigile. Construit une seule fois
-- (attend : Players:CreateHumanoidModelFromDescriptionAsync).
local function buildFallback(): Model
	local description = Instance.new("HumanoidDescription")
	description.HeadColor = FALLBACK_SKIN
	description.LeftArmColor = FALLBACK_SKIN
	description.RightArmColor = FALLBACK_SKIN
	description.TorsoColor = FALLBACK_VEST
	description.LeftLegColor = FALLBACK_PANTS
	description.RightLegColor = FALLBACK_PANTS
	local ok, result = pcall(function(): Model
		return Players:CreateHumanoidModelFromDescriptionAsync(description, Enum.HumanoidRigType.R15)
	end)
	description:Destroy()
	local model: Model
	if ok then
		model = result :: Model
	else
		warnOnce("fallback", `rig R15 de remplacement impossible ({result}) : vigile en blocs`)
		model = buildBlockRig()
	end
	model.Name = FALLBACK_NAME
	-- Le rig de Roblox arrive avec son script Animate : aucun script dans un vigile (10.4).
	for _, descendant in model:GetDescendants() do
		if descendant:IsA("LuaSourceContainer") then
			descendant:Destroy()
		end
	end
	local humanoid = model:FindFirstChildOfClass("Humanoid")
	if humanoid then
		humanoid.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
		humanoid.HealthDisplayType = Enum.HumanoidHealthDisplayType.AlwaysOff
	end
	return model
end

local function getFallback(): Model?
	if fallbackTemplate == nil and not fallbackBuilding then
		fallbackBuilding = true
		local ok, result = pcall(buildFallback)
		fallbackBuilding = false
		if ok then
			fallbackTemplate = result
		else
			warn(`[GuardService] rig de remplacement : {result}`)
		end
	end
	local deadline = os.clock() + 10
	while fallbackTemplate == nil and fallbackBuilding and os.clock() < deadline do
		task.wait(0.1) -- un autre appel le construit déjà
	end
	return fallbackTemplate
end

-- Un modèle de Clément utilisable : un Humanoid et un HumanoidRootPart (10.4).
local function isUsable(template: Model): boolean
	local root = template:FindFirstChild("HumanoidRootPart")
	return template:FindFirstChildOfClass("Humanoid") ~= nil and root ~= nil and root:IsA("BasePart")
end

-- L-1017 (Clément, 23/12) : le modèle du vigile de `store` : son attribut texte GuardModel (Contract/Attributes : un modèle
-- d'Assets/Guards) ; absent, inconnu ou inutilisable (sans Humanoid ou HumanoidRootPart) : celui de la zone, comme avant.
-- Vigiles de jour du magasin seulement (ronde, vol, objet repris, intrus) ; ceux de nuit gardent nightTemplate.
GuardService._StoreTemplate = function(store: Model, zone: number): Model?
	local name = store:GetAttribute("GuardModel")
	local own = if type(name) == "string" then findGuardModel(name) else nil
	return if own and isUsable(own) then own else findTemplate(zone)
end

-- Le groupe de collision des vigiles, enregistré au premier besoin ; nil s'il est indisponible.
local function guardGroup(): string?
	local ok = pcall(function()
		if not PhysicsService:IsCollisionGroupRegistered(GUARD_GROUP) then
			PhysicsService:RegisterCollisionGroup(GUARD_GROUP)
		end
		PhysicsService:CollisionGroupSetCollidable(GUARD_GROUP, GUARD_GROUP, false)
	end)
	if not ok then
		warnOnce("group", `groupe de collision {GUARD_GROUP} indisponible : les vigiles peuvent se bloquer entre eux`)
		return nil
	end
	return GUARD_GROUP
end

-- Pièce d'un accessoire porté (Accessory, Hat), à n'importe quelle profondeur sous le modèle.
local function inAccessory(part: Instance, model: Model): boolean
	local parent = part.Parent
	while parent ~= nil and parent ~= model do
		if parent:IsA("Accoutrement") then
			return true
		end
		parent = parent.Parent
	end
	return false
end

-- Prépare un clone, jamais le modèle de Clément : scripts retirés (aucun script dans un modèle
-- animé, 10.4) ; pièces désancrées (le Humanoid doit pouvoir le déplacer) et dans le groupe des
-- vigiles, accessoires compris ; accessoires comme sur un personnage, sans collision (ils ne
-- bloquent pas le vigile dans une allée) et sans masse (ils ne le déséquilibrent pas). La
-- HipHeight n'est pas touchée. Renvoie le Humanoid et le HumanoidRootPart du clone, ou nil s'il
-- lui en manque un.
local function prepare(model: Model, label: string): (Humanoid?, BasePart?)
	local group = guardGroup()
	for _, descendant in model:GetDescendants() do
		if descendant:IsA("LuaSourceContainer") then
			warnOnce(`script:{label}`, `{label} : script « {descendant.Name} » retiré du vigile en jeu (aucun script dans un modèle animé, 10.4)`)
			descendant:Destroy()
		elseif descendant:IsA("BasePart") then
			local part = descendant :: BasePart
			part.Anchored = false
			if group then
				part.CollisionGroup = group
			end
			if inAccessory(part, model) then
				part.CanCollide = false
				part.Massless = true
			end
		end
	end
	local humanoid = model:FindFirstChildOfClass("Humanoid")
	local root = model:FindFirstChild("HumanoidRootPart")
	if humanoid == nil or root == nil or not root:IsA("BasePart") then
		return nil, nil
	end
	if humanoid.RigType ~= Enum.HumanoidRigType.R15 then
		warnOnce(`rig:{label}`, `{label} : rig {humanoid.RigType.Name}, attendu R15 (2.4)`)
	end
	return humanoid, root :: BasePart
end

-- Échelle du modèle (Model:ScaleTo de Clément ; 1 pour les rigs du code), 1 si elle est illisible.
local function scaleOf(model: Model): number
	local ok, scale = pcall(function(): number
		return model:GetScale()
	end)
	return if ok and isPositiveNumber(scale) then scale else 1
end

-- Au dixième au-dessus ; la marge évite qu'une erreur d'arrondi (2,0000001) ajoute un dixième.
local function tenthAbove(value: number): number
	return math.ceil(value * 10 - 1e-6) / 10
end

-- L'agent du PathfindingService de ce vigile, à sa taille (L-040, L-048) : rayon = moitié de la
-- plus grande largeur de sa boîte, hauteur = celle de sa boîte, au dixième au-dessus, jamais moins
-- qu'un R15 standard. Boîte accessoires compris, pour qu'une casquette ou un bâton ne passent ni
-- dans un mur ni dans un plafond ; elle suit l'orientation du HumanoidRootPart (PrimaryPart).
local function agentFor(model: Model): AgentParams
	local _, size = model:GetBoundingBox()
	return {
		AgentRadius = math.max(AGENT_RADIUS_MIN, tenthAbove(math.max(size.X, size.Z) / 2)),
		AgentHeight = math.max(AGENT_HEIGHT_MIN, tenthAbove(size.Y)),
		AgentCanJump = true,
		AgentCanClimb = false,
		WaypointSpacing = WAYPOINT_SPACING,
		Costs = if GuardService._PathAvoid then GuardService._PathAvoid.Costs() else nil, -- f70c3
	}
end

-- Pour la sortie : « échelle 1.40, agent 2.8 × 7.7 ».
local function sizeText(scale: number, agent: AgentParams): string
	return `échelle {string.format("%.2f", scale)}, agent {Format.short(agent.AgentRadius)} × {Format.short(agent.AgentHeight)}`
end

local function getActiveFolder(): Folder
	local folder = activeFolder
	if folder == nil or folder.Parent ~= Workspace then
		local created = Instance.new("Folder")
		created.Name = ACTIVE_FOLDER
		created.Parent = Workspace
		activeFolder = created
		return created
	end
	return folder
end

-- Vue et déplacements -----------------------------------------------------------------------

-- Les rayons ignorent les vigiles et tous les personnages : seuls les murs et le décor cachent.
local function refreshRayFilter()
	local list: { Instance } = {}
	if activeFolder then
		table.insert(list, activeFolder)
	end
	for _, player in Players:GetPlayers() do
		local character = player.Character
		if character then
			table.insert(list, character)
		end
	end
	-- a250 (Play de fusion68, Confiserie) : l'aperçu des panneaux de Clément (_PREVIEW_StoreReqSigns, retiré chez le
	-- client par StoreReqSignController) est CanCollide = false mais CanQuery = true : il coupait la vue du vigile.
	local preview = Workspace:FindFirstChild("_PREVIEW_StoreReqSigns")
	if preview then
		table.insert(list, preview)
	end
	local nav: any = GuardService._Nav
	local both = nav ~= nil and (nav.On() or nav.StatsOn())
	if nav ~= nil then
		nav.NewStep()
		if nav.KeepFilter(list, both) then
			return -- 22/12 (Features.GuardRayThrift) : la même liste est déjà posée
		end
	end
	rayParams.FilterDescendantsInstances = list
	if both then
		nav.SetFilter(list) -- Cantin 06/12 (GuardNavV2) : mêmes exclusions pour les rayons du corps
	end
end

local function clearLine(from: Vector3, to: Vector3): boolean
	local direction = to - from
	if direction.Magnitude < 1e-3 then
		return true
	end
	return Workspace:Raycast(from, direction, rayParams) == nil
end

-- Le vigile voit-il le joueur ? Un rayon à hauteur du HumanoidRootPart, un autre à KNEE_HEIGHT
-- au-dessus des pieds (rayons, comptoirs : il ne court pas droit dedans).
local function canSee(guard: Guard, targetRoot: BasePart, targetHumanoid: Humanoid): boolean
	local from = guard.root.Position
	local to = targetRoot.Position
	if not clearLine(from, to) then
		return false
	end
	local targetHeight = targetHumanoid.HipHeight + targetRoot.Size.Y / 2
	local fromKnee = from - Vector3.new(0, guard.rootHeight - KNEE_HEIGHT, 0)
	local toKnee = to - Vector3.new(0, targetHeight - KNEE_HEIGHT, 0)
	return clearLine(fromKnee, toKnee)
end

local function stop(guard: Guard)
	guard.humanoid:MoveTo(guard.root.Position)
	if GuardService._Nav then
		GuardService._Nav.Aimed(guard, nil) -- Cantin 06/12 (Guard/Nav) : arrêté, pas « censé avancer »
	end
end

-- Cantin 10/12 (Features.ChaseToSafeLine : « quand le vigile voit qu'on va arriver à la zone safe, il fait tout d'un coup
-- un demi-tour, alors qu'il devrait suivre jusqu'à la fin ») : vigile en poursuite dont le point visé tombe dans la zone
-- safe. Ce point part de la position ESTIMÉE du voleur (position reçue + sa vitesse × le retard compensé, 0,34 s et plus,
-- Guard/ClientView), et de l'avance de _LawAim au-delà : elle entre dans la zone safe 10 à 25 studs avant la position
-- reçue, quand le joueur n'y est pas encore. Avant, moveTo arrêtait alors le vigile sur place (MoveTo de sa propre
-- position : il freine, son élan le porte un peu plus loin et il revient à ce point, de dos) jusqu'à l'abandon, décidé
-- seulement sur la position reçue (chaseStep, « zone safe ») : le joueur le voyait s'arrêter et se retourner avant la
-- ligne. Allumé : il vise le dernier point hors de la zone safe sur la droite position reçue du voleur → point visé
-- (là où le voleur va entrer ; depuis sa propre place si le voleur n'est plus là), trouvé par dichotomie avec le même
-- test que l'abandon (Shared/SafeZone.Contains) : il court jusqu'à la ligne et ne la franchit pas. nil : coupé, hors
-- poursuite, ou aucun point dehors (comme avant : il s'arrête). Champ et non locale (limite des 200 locales).
GuardService._SafeLine = function(guard: Guard, position: Vector3): Vector3?
	local switch = GuardService._Switch
	if switch == nil or not switch.On("ChaseToSafeLine") or guard.state ~= "Chase" then
		return nil
	end
	local from = guard.root.Position
	local player = guard.target
	if player then
		local targetRoot = bodyOf(player)
		if targetRoot and not isInSafeZone(targetRoot.Position) then
			from = targetRoot.Position
		end
	end
	if isInSafeZone(from) then
		return nil
	end
	-- Dichotomie : `outside` reste hors de la zone safe, `inside` dedans ; 12 pas : au plus 1/4096 du segment.
	local outside, inside = from, position
	for _ = 1, 12 do
		local middle = outside:Lerp(inside, 0.5)
		if isInSafeZone(middle) then
			inside = middle
		else
			outside = middle
		end
	end
	return outside
end

-- Avance vers `position`, sauf si elle est en zone safe : alors il s'arrête (Features.ChaseToSafeLine, en poursuite :
-- il court jusqu'à la ligne, GuardService._SafeLine). Pas de marge : un joueur juste avant la ligne reste attrapable.
local function moveTo(guard: Guard, position: Vector3)
	if GuardService._NpcAvoid then
		local aimed = GuardService._NpcAvoid.GuardAim(guard, position) -- a269 : écart d'un PNJ qui vient en face
		if aimed ~= position and not isInSafeZone(aimed) then
			position = aimed
		end
	end
	if isInSafeZone(position) then
		position = GuardService._SafeLine(guard, position) or position
	end
	if isInSafeZone(position) then
		stop(guard)
	else
		guard.humanoid:MoveTo(position)
		if GuardService._Nav then
			GuardService._Nav.Aimed(guard, position) -- Cantin 06/12 (Guard/Nav) : point visé, pour la marche sur place
		end
	end
end

-- Premier point à suivre d'un chemin qui vient d'arriver (L-091 point 1). Le vigile a avancé pendant
-- le calcul : il reprend au point du début du chemin le plus proche de lui, ou au suivant s'il l'a déjà
-- dépassé ; jamais un point resté derrière lui (avant : toujours le 2ᵉ, d'où des demi-tours).
local function firstWaypoint(waypoints: { PathWaypoint }, position: Vector3): number
	local count = #waypoints
	if count < 2 then
		return 2 -- au bout tout de suite : droit vers le but
	end
	-- Depuis le départ, tant que le point suivant est plus près de lui : le plus proche près du départ,
	-- jamais un point plus loin sur un chemin qui revient vers lui de l'autre côté d'un mur.
	local function distanceTo(i: number): number
		return flat(waypoints[i].Position - position).Magnitude
	end
	local best = 1
	while best < count and distanceTo(best + 1) <= distanceTo(best) do
		best += 1
	end
	if best < count then
		local here = waypoints[best].Position
		if flat(waypoints[best + 1].Position - here):Dot(flat(position - here)) > 0 then
			best += 1 -- déjà passé : le suivant
		end
	end
	return math.max(best, 2) -- le premier point est le départ
end

-- Lance le calcul d'un chemin vers `goal`, dans sa propre tâche (ComputeAsync attend).
local function computePath(guard: Guard, goal: Vector3)
	guard.computing = true
	guard.pathGoal = goal
	local token = guard.pathToken
	local start = guard.root.Position
	local nav: any = GuardService._Nav
	if nav then
		nav.PathStarted(guard) -- Cantin 06/12 : relevé des recalculs ; demande de recalcul servie
	end
	-- Cantin 09/12 (Features.NightRoutes) : ronde et retour d'un vigile de route, autour des magasins ; poursuite : guard.path.
	local routePath = guard.routePath
	local path = if routePath and (guard.state == "Patrol" or guard.state == "Return") then routePath else guard.path
	task.spawn(function()
		local ok = pcall(function()
			path:ComputeAsync(start, goal)
		end)
		guard.computing = false
		if not guard.alive or guard.pathToken ~= token then
			return
		end
		local success = ok and path.Status == Enum.PathStatus.Success
		if success then
			local waypoints = path:GetWaypoints()
			guard.waypoints = waypoints
			guard.waypointIndex = firstWaypoint(waypoints, guard.root.Position)
			guard.pathFailures = 0
			if nav then
				nav.ShowPath(guard, waypoints, nil)
			end
		elseif nav and nav.On() and guard.waypoints ~= nil then
			guard.pathFailures += 1 -- Cantin 06/12 (GuardNavV2) : calcul raté, le tronçon déjà connu est gardé
		else
			guard.waypoints = nil
			guard.pathFailures += 1
		end
		if nav then
			nav.PathDone(guard, success, os.clock())
		end
	end)
end

-- a249 (Chase.PathLookahead ; Plays du 18/11 : à 114 studs/s, le vigile dépassait le point visé entre deux pas
-- de pilotage, revenait en arrière et ne sortait du magasin qu'en ≈ 3,3 à 4 s, à ≈ 40 studs/s réels) : le plus loin
-- des Chase.PathLookahead points du chemin depuis `index` qu'il peut joindre tout droit. Rayons à hauteur de son
-- centre, de ses genoux et de ses flancs (0,75 × son rayon d'agent), à plat ; chaque point au niveau de ses pieds
-- (à KNEE_HEIGHT près) ; jamais un point de saut ni au-delà ; aucun bout du trajet en zone safe. Sinon : `index`.
local function farthestReachable(guard: Guard, waypoints: { PathWaypoint }, index: number): number
	local lookahead = Chase.PathLookahead
	if not isPositiveNumber(lookahead) or index >= #waypoints then
		return index
	end
	local from = guard.root.Position
	local feet = from.Y - guard.rootHeight
	local knee = Vector3.new(0, guard.rootHeight - KNEE_HEIGHT, 0)
	-- Cantin 06/12 (GuardNavV2) : flancs à la largeur réelle de son corps (Guard/Nav.HalfWidth).
	local navOn: any = GuardService._NavOn()
	local side = if navOn then navOn.HalfWidth(guard) else 0.75 * guard.agentRadius
	-- f70c3 (Chase.PathAvoid) : flancs aussi à hauteur des genoux, pour ne pas couper le coin d'une table basse.
	local kneeSides = GuardService._PathAvoid ~= nil and GuardService._PathAvoid.Enabled()
	-- 22/12 (Features.GuardRayThrift) : les six rayons ci-dessous sont aussi ceux de Nav.Reach : tirés une seule fois.
	local outline = kneeSides and navOn ~= nil and navOn.OutlineDone(guard)
	local best = index
	for i = index + 1, math.min(#waypoints, index + math.floor(lookahead) - 1) do
		local waypoint = waypoints[i]
		local point = waypoint.Position
		if waypoint.Action == Enum.PathWaypointAction.Jump or math.abs(point.Y - feet) > KNEE_HEIGHT then
			break
		end
		local to = Vector3.new(point.X, from.Y, point.Z)
		local offset = to - from
		local length = offset.Magnitude
		if length > 1e-3 then
			local across = Vector3.new(-offset.Z, 0, offset.X) / length * side
			if not (clearLine(from, to) and clearLine(from - knee, to - knee)
				and clearLine(from + across, to + across) and clearLine(from - across, to - across)
				and (not kneeSides or (clearLine(from + across - knee, to + across - knee)
					and clearLine(from - across - knee, to - across - knee))))
				or (navOn and not navOn.Reach(guard, to, outline)) -- 06/12 (GuardNavV2) : et la boîte de son corps (planches fines)
			then
				break
			end
			local inSafe = false
			for step = WAYPOINT_SPACING, length, WAYPOINT_SPACING do
				if isInSafeZone(from + offset * (step / length)) then
					inSafe = true
					break
				end
			end
			if inSafe then
				break
			end
		end
		best = i
	end
	return best
end

-- Suit le dernier chemin calculé ; sans chemin, ou au bout, va droit vers `goal`. `lookahead` (poursuite derrière
-- un obstacle) : vise le plus loin des points suivants qu'il joint tout droit (farthestReachable).
-- Cantin 06/12 (Features.GuardNavV2, Guard/Nav) : aller droit vers `goal` seulement si son corps passe ; sinon il garde
-- le MoveTo en cours s'il passe encore, ou s'arrête (le chemin arrive). Coupé : moveTo, comme avant. Champ et non locale
-- (limite des 200 locales).
GuardService._NavMove = function(guard: Guard, goal: Vector3)
	local nav: any = GuardService._NavOn()
	if nav == nil or nav.Clear(guard, goal) then
		moveTo(guard, goal)
		return
	end
	local aim: Vector3? = nav.Aim(guard)
	if aim ~= nil and flat(aim - guard.root.Position).Magnitude > WAYPOINT_REACHED and nav.Clear(guard, aim) then
		return -- le MoveTo en cours passe encore : il suit son cours
	end
	stop(guard)
end

local function followPath(guard: Guard, goal: Vector3, lookahead: boolean?)
	local waypoints = guard.waypoints
	if waypoints == nil then
		-- Cantin 09/12 (Features.NightRoutes) : vigile de route sans chemin, ronde ou retour : jamais tout droit dans un magasin.
		if guard.routePath and (guard.state == "Patrol" or guard.state == "Return") and GuardService._NightRoutes
			and GuardService._NightRoutes.Crosses(guard.root.Position, goal + Vector3.new(0, guard.rootHeight, 0))
		then
			stop(guard)
			return
		end
		GuardService._NavMove(guard, goal) -- coupé : moveTo(guard, goal), tout droit
		return
	end
	local position = guard.root.Position
	local index = guard.waypointIndex
	while index <= #waypoints and flat(waypoints[index].Position - position).Magnitude <= WAYPOINT_REACHED do
		index += 1
	end
	if lookahead and index <= #waypoints then
		index = farthestReachable(guard, waypoints, index)
	end
	guard.waypointIndex = index
	if GuardService._Nav then
		GuardService._Nav.ShowPath(guard, waypoints, index) -- parcours de Cantin (GuardNavCourse) seulement
	end
	if index > #waypoints then
		GuardService._NavMove(guard, goal) -- coupé : moveTo(guard, goal)
		return
	end
	local waypoint = waypoints[index]
	if waypoint.Action == Enum.PathWaypointAction.Jump then
		-- a250b (Play de fusion69, Supérette : sauté 4,5 studs avant Promo_A, retombé au pied de la table, 0,7 s à s'y
		-- hisser) : avec Chase.PathJumpLead, il saute quand ce qui le bloque à hauteur de genou est à moins de
		-- WalkSpeed × PathJumpLead + 1 stud devant lui sur la ligne du point, ou à WAYPOINT_REACHED du point ;
		-- sinon (0 ou absent), dès qu'il vise le point (la règle d'avant).
		local lead = Chase.PathJumpLead
		local offset = flat(waypoint.Position - position)
		local length = offset.Magnitude
		local jump = not isPositiveNumber(lead) or length <= WAYPOINT_REACHED
		if not jump then
			local knee = position - Vector3.new(0, guard.rootHeight - KNEE_HEIGHT, 0)
			-- a252 : avance plafonnée à Chase.PathJumpLeadMax studs (+ 1), quelle que soit la vitesse.
			local cap = Chase.PathJumpLeadMax
			local ahead = guard.humanoid.WalkSpeed * lead
			if isPositiveNumber(cap) then
				ahead = math.min(ahead, cap)
			end
			jump = not clearLine(knee, knee + offset * (math.min(length, ahead + 1) / length))
		end
		-- f70c3 : à la hauteur de la marche ; f70c3b : jamais vers un présentoir marqué (BeforeJump false).
		if jump and (GuardService._PathAvoid == nil
			or GuardService._PathAvoid.BeforeJump(guard.humanoid, waypoints, index, guard.root.Position.Y - guard.rootHeight))
		then
			guard.humanoid.Jump = true
		end
	end
	moveTo(guard, waypoint.Position) -- jamais par la zone safe
end

-- Vitesse de poursuite d'un vigile de nuit (L-108 point 2) : Night.ChaseSpeed, au moins la vitesse
-- conseillée de la zone + Night.ChaseSpeedBonus (règle d'avant, gardée comme plancher).
local function nightChaseSpeed(zone: number): number
	return math.max(Night.ChaseSpeed, Zones[zone].AdvisedSpeed + Night.ChaseSpeedBonus)
end

-- Vitesse de lecture de Run ou de Walk pour le WalkSpeed actuel du vigile (L-048) :
-- WalkSpeed / (référence × échelle), bornée (vigile de nuit : jusqu'à Night.GaitSpeedMax, L-108).
-- 1 pour un autre nom.
local function gaitSpeed(guard: Guard, name: string): number
	local reference = GAIT_REFERENCE[name]
	if reference == nil then
		return 1
	end
	local maximum = if guard.kind == "Night" then math.max(Night.GaitSpeedMax, GAIT_SPEED_MIN) else GAIT_SPEED_MAX
	return math.clamp(guard.humanoid.WalkSpeed / (reference * guard.scale), GAIT_SPEED_MIN, maximum)
end

-- 22/12 (Features.GuardGaitThrift) : cette boucle (Run ou Walk) joue déjà à cette vitesse : rien à renvoyer. Coupé, ou autre
-- animation : non. Champ et non locale (limite des 200 locales).
GuardService._GaitSame = function(guard: Guard, name: string, speed: number): boolean
	local switch: any = GuardService._Switch
	if GAIT_REFERENCE[name] == nil or switch == nil or not switch.On("GuardGaitThrift") or not guard.anims:IsPlaying(name) then
		return false
	end
	local track: AnimationTrack? = guard.anims:GetTrack(name)
	return track ~= nil and math.abs(track.Speed - speed) <= 1e-3
end

-- Joue Run ou Walk au pas du vigile ; déjà en cours, seule sa vitesse change.
local function playGait(guard: Guard, name: string)
	guard.gaitWalk = guard.humanoid.WalkSpeed -- 02/12 (Features.GuardGaitThrottle) : pas calé sur cette WalkSpeed
	-- a277 (L-249) : Run devient Sprint au-dessus de Chase.Sprint.FromFactor × sa course (Guard/Gait) ; sinon Run.
	if name == "Run" and GuardService._Gait and GuardService._Gait.Run(guard.anims, guard.humanoid.WalkSpeed, guard.speed, gaitSpeed(guard, name), guard.scale) then
		return
	end
	local speed = gaitSpeed(guard, name)
	if GuardService._GaitSame(guard, name, speed) then
		return -- 22/12 (Features.GuardGaitThrift) : retour à pied, la même demande 10 fois par seconde
	end
	guard.anims:Play(name, nil, nil, speed)
end

-- Toute écriture du WalkSpeed d'un vigile en jeu passe par ici : Run et Walk, s'ils jouent,
-- prennent aussitôt le nouveau pas (jour : vitesse de la zone ; nuit : Night.ChaseSpeed ;
-- retour essoufflé ou ronde : la marche).
-- 02/12 (Features.GuardGaitThrottle) : le pas n'est recalé que si la WalkSpeed s'écarte de plus de GAIT_RESYNC de celle
-- du dernier recalage (guard.gaitWalk) ; la WalkSpeed, elle, est toujours écrite.
-- Cantin 09/12 (Features.StoreSpeedCap) : vigile de jour qui court après un joueur (poursuite, ou course de la ronde) encore
-- dans un magasin PNJ : au plus Balance.StoreSpeedCap.GuardFactor × la WalkSpeed de ce joueur (Guard/StoreSpeed) ; sinon
-- `value`. Champ et non locale (limite des 200 locales).
-- L-795 (Features.GuardStoreSpeedMatch / …Dev) : même course, vigile lui-même dans un magasin PNJ : au plus la vitesse
-- que le magasin impose au joueur (Guard/StoreSpeed.Match), joueur dedans ou déjà sorti ; la plus basse des deux règles.
GuardService._StoreCap = function(guard: Guard, value: number): number
	local helper: any = GuardService._StoreSpeed
	if helper == nil or guard.kind ~= "Day" or guard.store == nil then
		return value
	end
	local capOn = helper.On()
	local matchOn = type(helper.MatchOn) == "function" and helper.MatchOn() == true
	if not capOn and not matchOn then
		return value
	end
	local target: Player? = nil
	if guard.state == "Chase" then
		target = guard.target
	elseif guard.state == "Patrol" then
		local rec: any = GuardService._Notices[guard.model]
		target = if rec ~= nil then rec.target else nil
	end
	if target ~= nil and matchOn then
		local walk = helper.StoreWalk()
		if walk > 0 and value > walk and helper.GuardInStore((guard :: any).root) then
			value = helper.Match(value, true, walk)
		end
	end
	if not capOn then
		return value
	end
	if target == nil or type((StatsService :: any).InStore) ~= "function" or (StatsService :: any).InStore(target) ~= true then
		return value
	end
	local character: Model? = (target :: Player).Character
	local found: Instance? = if character ~= nil then character:FindFirstChildOfClass("Humanoid") else nil
	if found == nil or not found:IsA("Humanoid") then
		return value
	end
	return helper.Cap(value, (found :: Humanoid).WalkSpeed, true, helper.Factor())
end

local function setWalkSpeed(guard: Guard, value: number)
	-- Cantin 09/12 (Features.StoreSpeedCap) : la demande est gardée (wantSpeed) ; limitée, elle est réappliquée par
	-- _StoreCapRefresh dès que la limite change (joueur sorti du magasin, sa marche a changé). Coupé : value, comme avant.
	local capped = GuardService._StoreCap(guard, value)
	guard.wantSpeed = value
	local wasCapped = guard.wantCapped == true
	guard.wantCapped = if capped < value then true else nil
	if capped < value then
		if wasCapped and math.abs(guard.humanoid.WalkSpeed - capped) <= 1e-3 then
			return -- déjà à la limite : rien à réécrire, pas de recalage du pas à chaque image
		end
		value = capped
	end
	guard.humanoid.WalkSpeed = value
	local switch = GuardService._Switch
	if switch and switch.On("GuardGaitThrottle") then
		local last = guard.gaitWalk
		if last ~= nil and math.abs(value - last) <= GAIT_RESYNC * math.max(last, 1) then
			return
		end
		guard.gaitWalk = value
	end
	for name in GAIT_REFERENCE do
		local speed = gaitSpeed(guard, name)
		if not GuardService._GaitSame(guard, name, speed) then -- 22/12 : pas plafonné (course rapide), la même vitesse
			guard.anims:AdjustSpeed(name, speed)
		end
	end
	if GuardService._Gait and guard.anims:IsPlaying("Run") then
		playGait(guard, "Run") -- a277 : Run ou Sprint selon le nouveau pas
	end
end

-- Cantin 09/12 (Features.StoreSpeedCap) : à chaque pas (step), la limite de _StoreCap suit le joueur : une vitesse posée
-- une seule fois (course de la ronde, trot) est limitée dès qu'il est dans un magasin, puis rendue (wantSpeed) dès qu'il
-- en sort ou que l'interrupteur est coupé. Ne fait rien tant qu'aucune demande n'a été limitée et que la limite ne mord
-- pas : interrupteur coupé, toute WalkSpeed reste celle d'avant. Champ et non locale (limite des 200 locales).
GuardService._StoreCapRefresh = function(guard: Guard)
	local want = guard.wantSpeed
	if want == nil or GuardService._StoreSpeed == nil or guard.kind ~= "Day" or (guard.state ~= "Chase" and guard.state ~= "Patrol") then
		return -- autres états (capture, retour…) : leur propre vitesse, écrite par leur code
	end
	local capped = GuardService._StoreCap(guard, want)
	if capped < want - 0.05 then
		if math.abs(capped - guard.humanoid.WalkSpeed) > 0.05 then
			setWalkSpeed(guard, want) -- la limite mord (ou a changé)
		end
	elseif guard.wantCapped == true then
		setWalkSpeed(guard, want) -- la limite ne mord plus : la vitesse demandée revient
	end
end

-- Changements d'état ----------------------------------------------------------------------

-- Le calcul de chemin en cours continue (un seul à la fois par Path) ; son résultat sera jeté.
local function setState(guard: Guard, state: GuardState)
	local nav: any = GuardService._Nav
	if nav and guard.state ~= state then
		-- Cantin 06/12 (relevé [GuardNav]) : fin d'une poursuite ou d'un tour de ronde ; début d'une poursuite.
		if guard.state == "Patrol" then
			nav.Finish(guard, "Inspect", os.clock())
		end
		if guard.state == "Chase" or guard.state == "Patrol" then
			nav.Finish(guard, guard.state, os.clock())
		end
		if state == "Chase" then
			nav.Begin(guard, "Chase", os.clock())
		end
		nav.ShowPath(guard, nil) -- parcours de Cantin (GuardNavCourse) : le chemin d'avant est jeté plus bas
	end
	guard.state = state
	-- a518 (L-438) : vigile de jour en ronde dans son magasin ; StoreHeistService ne l'attend pas pour baisser le rideau.
	if guard.kind == "Day" then
		guard.model:SetAttribute("GuardPatrol", if state == "Patrol" then true else nil)
	end
	guard.pathToken += 1
	guard.waypoints = nil
	guard.pathGoal = nil
	guard.lastSeen = nil
	guard.chaseAim = nil
	guard.chaseAimAt = nil
	guard.chaseVelocity = nil
	guard.chaseVelocityAt = nil
	if guard.chasePhase == "Law" then
		-- a443 : plus en poursuite V3 ; même nom dans GuardViewController (Chase.V3.ContactHold, côté client).
		guard.model:SetAttribute("ChaseLaw", nil)
	end
	guard.chasePhase = nil
	guard.rampAt = nil
	guard.model:SetAttribute("ChaseRampAt", nil)
	guard.lawCrossOffset = nil
	guard.lawCrossAt = nil
	guard.holdSince = nil
	guard.holdTarget = nil
	guard.holdStepAt = nil
	guard.pathFailures = 0
	if state ~= "Tired" and state ~= "Return" and state ~= "Fade" then
		guard.safeReturn = nil -- Cantin 18/12 (GuardSafeReturnFade) : demi-tour, capture, ronde : plus de retour par fondu
	end
end

-- ChaseState du joueur : le vigile de jour qui le poursuit, sinon celui de nuit ; ChaseState(false)
-- quand plus aucun ne le poursuit. N'envoie rien si rien n'a changé.
local function refreshChaseState(player: Player)
	if player.Parent ~= Players then
		chaseSent[player] = nil
		return
	end
	local guard = chasedBy[player] or driverChasedBy[player] or nightChasedBy[player]
	local model = if guard then guard.model else nil
	if model == nil then
		model = GuardService._FeelChasers[player] -- a599 (PvPChaseFeel) : nil hors vol chez un joueur, comme avant
	end
	if model == chaseSent[player] then
		return
	end
	if model then
		chaseSent[player] = model
		Net.Server.ChaseState:Fire(player, true, model)
	else
		chaseSent[player] = nil
		Net.Server.ChaseState:Fire(player, false)
	end
end

-- Fin de la poursuite pour le joueur (capture, abandon ou disparition du vigile).
local function endChase(guard: Guard)
	local player = guard.target
	guard.resumePending = nil -- Cantin 10/12 (Guard/ChaseResume) : une reprise ne survit pas à la fin de sa poursuite
	guard.resumeCalm = nil
	if player == nil then
		return
	end
	guard.target = nil
	if chasedBy[player] == guard then
		chasedBy[player] = nil
	end
	if nightChasedBy[player] == guard then
		nightChasedBy[player] = nil
	end
	if driverChasedBy[player] == guard then
		driverChasedBy[player] = nil
	end
	guard.model:SetAttribute(TARGET_ATTRIBUTE, 0)
	pcall(function()
		guard.model:RemovePersistentPlayer(player)
	end)
	refreshChaseState(player)
end

-- Le vigile ne suit plus de colis tombé au sol (6.2).
local function releaseFollow(guard: Guard)
	local payload = guard.followPayload
	if payload == nil then
		return
	end
	guard.followPayload = nil
	guard.followOwner = nil
	if following[payload] == guard then
		following[payload] = nil
	end
end

-- a114 (objet lié) : un objet sorti d'un colis d'un magasin PNJ, hors camion (l'ancien déroulé, qui ne portait que des
-- colis NPCBox, est parti avec Features.ShelfOpen, vague 53).
local function linkable(payload: any): boolean
	return type(payload) == "table"
		and payload.Kind == "NPCItem"
		and type(payload.StoreId) == "string"
		and string.sub(payload.StoreId, 1, 6) ~= "Truck_"
end

-- Cantin, 2026-11-13 : `player` porte-t-il un objet lié, dans le volume Bounds du magasin d'où il vient ?
-- Attrapé là, l'objet ne tombe pas : il revole sur son rayon (voir l'en-tête, « Objet lié »).
local function inItsStore(player: Player): boolean
	local ok, payload = pcall(CarryService.GetPayload, player)
	if not ok or not linkable(payload) then
		return false
	end
	local store = findStore(payload.StoreId)
	local bounds = if store then Find.path(store, BOUNDS) else nil
	local root = bodyOf(player)
	if root == nil or bounds == nil or not bounds:IsA("BasePart") then
		return false
	end
	local box = bounds :: BasePart
	return insideBox(box.CFrame, box.Size, root.Position)
end

-- Lie `payload` au vigile de jour `guard` (nil : à aucun pour l'instant), dans le magasin `store`. Un vigile
-- n'est lié qu'à un objet à la fois : ses autres liens perdent leur vigile (un autre ressortira pour eux).
local function bindLink(payload: any, store: Model, guard: Guard?)
	if not linkable(payload) then
		return
	end
	if guard and (guard.kind ~= "Day" or guard.driver ~= nil) then
		return -- vigiles de nuit, policiers, conducteurs : jamais liés
	end
	local link = links[payload]
	if link == nil then
		local fresh: Link = { store = store, guard = guard, carrier = nil }
		links[payload] = fresh
		link = fresh
	end
	local current = link :: Link
	current.guard = guard
	if guard then
		current.store = guard.store or store
		for other, otherLink in links do
			if other ~= payload and otherLink.guard == guard then
				otherLink.guard = nil
			end
		end
	end
end

-- Le porteur de l'objet lié à ce vigile, s'il y en a un (repris pendant que le vigile jouait Catch).
local function linkedCarrier(guard: Guard): Player?
	for _, link in links do
		if link.guard == guard and link.carrier and link.carrier.Parent == Players then
			return link.carrier
		end
	end
	return nil
end

-- Défini plus bas (retarget) : le vigile lié repart vers le porteur de son objet.
local retargetLinked: (guard: Guard, player: Player) -> ()
-- Défini plus bas (followDrop) : à la fin de Catch, le vigile va garder l'objet tombé à la capture.
local followAfterCatch: (guard: Guard) -> boolean

local function despawn(guard: Guard, reason: string)
	if not guard.alive then
		return
	end
	guard.alive = false
	endChase(guard)
	releaseFollow(guard)
	local list = if guard.kind == "Night" then nightGuards elseif guard.kind == "Driver" then driverGuards else guards
	local index = table.find(list, guard)
	if index then
		table.remove(list, index)
	end
	for _, connection in guard.connections do
		connection:Disconnect()
	end
	guard.pathToken += 1
	guard.anims:Destroy()
	guard.model:Destroy()
	local store = guard.store
	if guard.kind == "Day" and store then
		lastGoneAt[store] = os.clock() -- rouverture du magasin : voir StoreReadyToReopen
	end
	log(`{guard.label} parti ({reason})`)
	-- Le magasin se rouvre pour son voleur (OnGuardGone).
	local owner = guard.owner
	if guard.kind == "Day" and store and owner then
		for _, listener in table.clone(goneListeners) do
			task.spawn(listener, owner, store)
		end
	end
end

-- Durée du fondu (Balance.Guard.ReturnFadeTime) ; 0 si elle n'est pas un nombre fini ≥ 0.
local function fadeDuration(): number
	local value = Balance.Guard.ReturnFadeTime
	return if type(value) == "number" and value >= 0 and value < math.huge then value else 0
end

-- Le vigile de jour s'efface (L-077, point 3) : toutes ses pièces et ses décalcomanies (visage)
-- vont à Transparency 1 en Balance.Guard.ReturnFadeTime s (fadeStep), puis il disparaît.
-- `stepTo` : un dernier pas vers ce point pendant le fondu (à la porte : il « passe la porte ») ;
-- sinon il s'arrête sur place. Il ne poursuit plus personne et ne compte plus dans les plafonds.
local function startFade(guard: Guard, now: number, reason: string, stepTo: Vector3?)
	endChase(guard)
	releaseFollow(guard)
	setState(guard, "Fade")
	guard.fadeStartedAt = now
	guard.fadeReason = reason
	table.clear(guard.fadeParts)
	table.clear(guard.fadeDecals)
	for _, descendant in guard.model:GetDescendants() do
		if descendant:IsA("BasePart") then
			local part = descendant :: BasePart
			guard.fadeParts[part] = part.Transparency
		elseif descendant:IsA("Decal") then
			local decal = descendant :: Decal
			guard.fadeDecals[decal] = decal.Transparency
		end
	end
	-- Cantin 18/12 (GuardSafeReturnFade) : fondu de disparition du retour chez lui, sa durée propre ; à 0, fadeStep le fait.
	local safeOut = guard.safeReturn == "Out" and GuardService._SafeReturn ~= nil
	local duration = if safeOut then GuardService._SafeReturn.FadeOut() else fadeDuration()
	local distance = if stepTo then flat(stepTo - guard.root.Position).Magnitude else 0
	if stepTo and duration > 0 and distance > 0.5 then
		guard.anims:Stop("Run")
		setWalkSpeed(guard, math.min(distance / duration, RETURN_WALK_SPEED))
		moveTo(guard, stepTo)
		playGait(guard, "Walk")
	else
		stop(guard)
		guard.anims:Stop("Run")
		guard.anims:Stop("Walk")
	end
	log(`{guard.label} : s'efface en {Format.short(duration)} s ({reason})`)
	if duration <= 0 and not safeOut then
		despawn(guard, reason)
	end
end

-- Pendant le fondu : transparence de chaque pièce entre la sienne et 1 ; à la fin, il disparaît.
local function fadeStep(guard: Guard, now: number)
	if (guard.safeReturn == "Out" or guard.safeReturn == "In") and GuardService._SafeReturnFade(guard, now) then
		return -- Cantin 18/12 (GuardSafeReturnFade) : fondus du retour chez lui, réglages propres
	end
	local duration = fadeDuration()
	local alpha = if duration > 0 then math.clamp((now - guard.fadeStartedAt) / duration, 0, 1) else 1
	for part, base in guard.fadeParts do
		part.Transparency = base + (1 - base) * alpha
	end
	for decal, base in guard.fadeDecals do
		decal.Transparency = base + (1 - base) * alpha
	end
	if alpha >= 1 then
		despawn(guard, guard.fadeReason)
	end
end

-- Retour chez lui par fondu (Cantin 18/12, Features.GuardSafeReturnFade, Guard/SafeReturn, Config/Guards.SafeReturn) ---------
-- « si celui qu'il pourchassait est arrivé dans la zone safe, tu le fais marcher 3 secondes vers son magasin, puis un fondu
-- de disparition et tu le téléportes directement dans son magasin » (bug : revenu voler dans le même magasin, le vigile
-- encore dans le couloir le pourchassait depuis le couloir). Vigile de jour seulement (ni nuit, ni policier, ni camion).
-- Champs et non locales : limite des 200 locales du fichier.

-- giveUp, avant la fin de la poursuite : sa cible `player` (poursuite ou attente de départ) est en zone safe : retour par
-- fondu (« Walk » : essoufflement, puis WalkTime s de marche). Toute autre fin : nil, le retour à pied d'avant.
GuardService._SafeReturnMark = function(guard: Guard, player: Player?, state: GuardState)
	guard.safeReturn = nil
	local module: any = GuardService._SafeReturn
	if module == nil or player == nil or guard.kind ~= "Day" or guard.driver ~= nil or guard.store == nil
		or (state ~= "Chase" and state ~= "Wait") or not module.On()
	then
		return
	end
	-- Play de Cantin (18/12, zone 6) : « abandonne … (vigile poussé en zone safe) » : le vigile court jusqu'à la ligne
	-- (ChaseToSafeLine) et y entre avant que la position du voleur reçue par le serveur ne soit dedans (retard du réseau) :
	-- vigile en zone safe = poursuite finie par la zone safe, comme le voleur dedans (objet rangé à sa base compris).
	local body = bodyOf(player)
	local why = if body and isInSafeZone(body.Position) then `{player.Name} en zone safe`
		elseif isInSafeZone(guard.root.Position) then "vigile en zone safe"
		else nil
	if why then
		guard.safeReturn = "Walk"
		log(`{guard.label} : {why}, il rentre {Format.short(module.WalkTime())} s à pied puis chez lui par fondu`)
	end
end

-- dayReturnStep, à chaque pas : après WalkTime s de marche, fondu de disparition (il garde son dernier pas). true : fait.
GuardService._SafeReturnStep = function(guard: Guard, now: number): boolean
	if guard.safeReturn ~= "Walk" then
		return false
	end
	local module: any = GuardService._SafeReturn
	if module == nil or not module.On() then
		guard.safeReturn = nil -- coupé en cours de route : le retour à pied d'avant
		return false
	end
	if now - guard.returnedAt < module.WalkTime() then
		return false
	end
	local waypoints = guard.waypoints
	local stepTo = if waypoints and waypoints[guard.waypointIndex] then waypoints[guard.waypointIndex].Position else nil
	guard.safeReturn = "Out"
	startFade(guard, now, "zone safe : il rentre chez lui par fondu", stepTo)
	return true
end

-- fadeStep, phases « Out » et « In » : transparences entre les siennes et 1. Fin de « Out » : s'il peut reprendre la ronde de
-- son magasin (ronde de jour allumée, personne d'autre n'y tourne), il réapparaît à son GuardSpawn (« In ») ; sinon il
-- disparaît, comme à son arrivée. Fin de « In » : sa ronde (_ResumePatrol), sinon le fondu d'arrivée d'avant. true : fait.
GuardService._SafeReturnFade = function(guard: Guard, now: number): boolean
	local module: any = GuardService._SafeReturn
	local phase = guard.safeReturn
	if module == nil then
		guard.safeReturn = nil
		return false
	end
	local duration = if phase == "Out" then module.FadeOut() else module.FadeIn()
	local alpha = if duration > 0 then math.clamp((now - guard.fadeStartedAt) / duration, 0, 1) else 1
	local hidden = if phase == "Out" then alpha else 1 - alpha
	for part, base in guard.fadeParts do
		part.Transparency = base + (1 - base) * hidden
	end
	for decal, base in guard.fadeDecals do
		decal.Transparency = base + (1 - base) * hidden
	end
	if alpha < 1 then
		return true
	end
	local store = guard.store
	if phase == "Out" then
		local day: any = GuardService._DayPatrol
		local free = store ~= nil and day ~= nil and day.On()
		for _, other in guards do
			if free and other ~= guard and other.alive and other.store == store and other.state == "Patrol" then
				free = false
			end
		end
		if not free or store == nil then
			despawn(guard, "rentré chez lui par fondu (zone safe)")
			return true
		end
		local root = guard.root
		local offset = guard.model:GetPivot():ToObjectSpace(root.CFrame)
		guard.model:PivotTo(spawnFrame(store) * CFrame.new(0, guard.rootHeight, 0) * offset:Inverse())
		stop(guard)
		guard.anims:Stop("Walk")
		guard.anims:Stop("Run")
		guard.progressPos = root.Position
		guard.progressAt = now
		guard.safeReturn = "In"
		guard.fadeStartedAt = now
		log(`{guard.label} : réapparaît dans {store.Name} (GuardSpawn) en {Format.short(module.FadeIn())} s`)
		return true
	end
	guard.safeReturn = nil
	for part, base in guard.fadeParts do
		part.Transparency = base
	end
	for decal, base in guard.fadeDecals do
		decal.Transparency = base
	end
	if not (GuardService :: any)._ResumePatrol(guard, now) then -- défini plus bas (champ)
		startFade(guard, now, "rentré", nil) -- un autre y fait la ronde depuis : il s'efface, comme avant
	end
	return true
end

-- Poursuite à distance (Cantin, 2026-11-14, vague 45 ; Config/Chase) ---------------------------
-- Ruée jusqu'à Chase.HoldDistance studs, puis la marche du voleur (donnée par le serveur) + un
-- rapprochement qui dépend de sa Speed effective par rapport à un minimum (conducteur : sa marche, qui
-- grandit avec le temps). Voir l'en-tête de Config/Chase.

-- Les quatre poursuivants de la règle : vigile de magasin, vigile de nuit, policier (DriverChase avec
-- Label : WitnessService), conducteur du camion (DriverChase sans Label).
type RuleKind = "Store" | "Night" | "Police" | "Truck"

local function ruleKindOf(guard: Guard): RuleKind
	if guard.kind == "Day" then
		return "Store"
	elseif guard.kind == "Night" then
		return "Night"
	end
	local driver = guard.driver
	return if driver ~= nil and driver.Label ~= nil then "Police" else "Truck"
end

-- Ce poursuivant suit-il la règle de distance (Chase.Apply) ? Vitesse imposée par le tutoriel (GetSpeedOverride) :
-- non, sa vitesse fixe. a443 : l'interrupteur Features.GuardChaseV2 est retiré (toujours allumé depuis le 14/11).
-- a443 (Chase.V3) : ce genre de poursuivant suit-il la poursuite V3 ? Interrupteur allumé (Shared/ChaseV3), loi chargée,
-- vigile de magasin, vigile de nuit ou policier avec Chase.V3.Apply. Le conducteur du camion garde sa règle.
GuardService._V3Kind = function(guard: Guard): boolean
	local switch, law, cfg = GuardService._ChaseV3, GuardService._ChaseLaw, (Chase :: any).V3
	if switch == nil or law == nil or type(cfg) ~= "table" or switch.Enabled() ~= true then
		return false
	end
	local kind = ruleKindOf(guard)
	return (kind == "Store" and cfg.Apply.StoreGuard == true)
		or (kind == "Night" and cfg.Apply.NightGuard == true)
		or (kind == "Police" and cfg.Apply.Police == true)
end

-- Cantin 07/12 (Features.ChaseIntercept, Features.ChaseStopCatch) : le module s'il s'applique à ce vigile (vigile de
-- magasin de jour en poursuite V3, interrupteur allumé), sinon nil : rien ne change. Champs et non locales.
GuardService._InterceptOn = function(guard: Guard): any
	local intercept: any = GuardService._Intercept
	if guard.chasePhase ~= "Law" or ruleKindOf(guard) ~= "Store" or GuardService._ClientView == nil then
		return nil
	end
	-- Cantin 07/12 soir (Features.ChaseCloseIntercept, Guard/Close) : allumé, il remplace Guard/Intercept (même API), pour
	-- la poursuite d'un voleur qui porte un objet seulement (Cantin : « dès que le joueur a un objet, c'est la poursuite
	-- d'origine ») ; l'intrus sans objet (guard.intruder, ChaseIntruder) garde la poursuite d'aujourd'hui, et y passe dès
	-- qu'il prend un objet (chaseStep remet guard.intruder à faux).
	local close: any = GuardService._Close
	if close ~= nil and close.On() and guard.intruder ~= true then
		return close
	end
	if intercept == nil then
		return nil
	end
	return if intercept.On() or intercept.Watching() then intercept else nil -- Watching : relevé [ChaseLog] seul, rien ne change
end
-- Cantin 07/12 soir (Guard/Close) : `intercept` (le module rendu par _InterceptOn, ou nil) est-il la poursuite
-- d'interception à courte distance, fantôme engagé pour ce vigile ? Et son relevé du pas en cours (nil sinon). Les
-- fonctions sont lues dans une locale et appelées par un cast (le nouveau solveur refuse l'appel d'un champ testé).
GuardService._Charging = function(intercept: any, guard: any): boolean
	local charging: any = if intercept then intercept.Charging else nil
	return charging ~= nil and (charging :: any)(guard) == true
end
GuardService._CloseDetail = function(intercept: any, guard: any): any
	local detail: any = if intercept then intercept.Detail else nil
	return if detail ~= nil then (detail :: any)(guard) else nil
end
GuardService._StopCatchOn = function(guard: Guard): any
	local stopCatch: any = GuardService._StopCatch
	if stopCatch == nil or guard.chasePhase ~= "Law" or ruleKindOf(guard) ~= "Store" or GuardService._ClientView == nil then
		return nil
	end
	return if stopCatch.On() or stopCatch.Watching() then stopCatch else nil -- Watching : relevé [ChaseLog] seul
end

-- Cantin 14/12 (Features.TutorialGuardNoCatch, Guard/TutoHold) : ce vigile poursuit-il un joueur en tuto sous la règle du
-- tuto ? Coupé, module absent, autre joueur, policier ou conducteur : non.
GuardService._TutoHoldOn = function(guard: Guard, player: Player?): boolean
	local hold: any = GuardService._TutoHold
	return hold ~= nil and hold.Applies(guard.kind, player) == true
end
-- À chaque image de chaseStep, avant la capture : true = joueur en tuto, la capture est refusée ; poursuite partie sous
-- cette règle (sans loi de distance) : WalkSpeed = Guard/TutoHold.Speed (il court jusqu'à la distance, puis la tient).
GuardService._TutoHoldStep = function(guard: Guard, player: Player, targetRoot: BasePart, targetHumanoid: Humanoid): boolean
	if not GuardService._TutoHoldOn(guard, player) then
		return false
	end
	if guard.chasePhase == nil then
		local hold: any = GuardService._TutoHold
		-- Écart jusqu'à la position reçue (pas l'estimée, jusqu'à 8 studs devant : à l'arrêt du joueur, il serait déjà sur lui).
		local offset = flat(targetRoot.Position - guard.root.Position)
		local gap = offset.Magnitude
		local away = if gap > 1e-3 then flat(targetRoot.AssemblyLinearVelocity):Dot(offset.Unit) else 0
		local speed: number = hold.Speed(hold.Config(), guard.speed, targetHumanoid.WalkSpeed, gap, away)
		if math.abs(speed - guard.humanoid.WalkSpeed) > 0.05 then
			setWalkSpeed(guard, speed)
		end
	end
	return true
end

local function followsDistanceRule(guard: Guard, player: Player): boolean
	if Zones[guard.zone] == nil then
		return false
	end
	if GuardService._TutoHoldOn(guard, player) then
		return false -- Cantin 14/12 (TutorialGuardNoCatch) : poursuite simple, distance tenue par _TutoHoldStep
	end
	local kind = ruleKindOf(guard)
	local applies = if kind == "Store"
		then Chase.Apply.StoreGuard
		elseif kind == "Night" then Chase.Apply.NightGuard
		elseif kind == "Police" then Chase.Apply.Police
		else Chase.Apply.TruckDriver
	if not applies then
		return false
	end
	local ok, value = pcall(GuardService.GetSpeedOverride, player, guard.zone)
	return not (ok and isPositiveNumber(value))
end

-- a168 : vitesse de poursuite écrite dans les journaux. Nouvelle poursuite : la règle (les vraies vitesses
-- s'écrivent à la ruée et à sa fin) ; sinon `old`, le texte d'avant (inchangé : les bancs le lisent).
-- Sans joueur (vigile de nuit en ronde) : Chase.Apply.NightGuard seulement. a443 : le texte de la poursuite V3.
local function chaseSpeedText(guard: Guard, player: Player?, old: string): string
	local rule = if player then followsDistanceRule(guard, player) else Chase.Apply.NightGuard
	if not rule then
		return old
	end
	if GuardService._V3Kind(guard) then
		return `poursuite V3 (distance {Chase.V3.HoldDistance} studs, au moins {Chase.V3.HoldSeconds} s de sa course)`
	end
	if ruleKindOf(guard) == "Truck" then
		return `ruée, puis sa marche × (1 + {Chase.DriverGrowthPerSecond} × s), au plus × {Chase.DriverMaxFactor}`
	end
	return `ruée, puis marche du voleur + rapprochement (distance {Chase.HoldDistance} studs)`
end

-- Speed effective du voleur = Speed du profil × multiplicateur du trail (le calcul de Formulas.ShownSpeed, comme
-- le HUD et Formulas.WalkSpeed), lue ici côté serveur (StatsService) ; jamais une valeur du client.
local function effectiveSpeed(player: Player): number
	local ok, trail = pcall(StatsService.GetTrailMultiplier, player)
	if not ok or not isPositiveNumber(trail) then
		trail = 1
	end
	local speed = StatsService.GetSpeed(player) * (trail :: number)
	return if speed == speed and speed >= 0 and speed < math.huge then speed else 0
end

-- a193 (Cantin, 2026-11-15, T-069) : position estimée du voleur, pour la distance gardée, le point visé et la
-- capture (Config/Chase, LagCompensation). Le serveur reçoit la position du personnage (au client) en retard,
-- et le client voit le vigile en retard : position reçue + vitesse au sol × retard, retard =
-- min(GetNetworkPing × LagPingFactor, LagMaxSeconds), avance au plus LagMaxStuds studs. La vitesse est celle
-- que le serveur reçoit, bornée à la WalkSpeed qu'il donne (une poussée, un téléport ne comptent pas) ; le
-- ping est mesuré par Roblox : rien ne vient d'un remote. Une avance qui traverse un mur : la position reçue.
-- Compensation coupée, ping inconnu ou voleur immobile : la position reçue (la règle d'avant).
local function lagSeconds(player: Player): number
	if not Chase.LagCompensation then
		return 0
	end
	local ok, ping = pcall(function(): number
		return player:GetNetworkPing()
	end)
	if not ok or not isPositiveNumber(ping) or not isPositiveNumber(Chase.LagPingFactor) then
		return 0
	end
	return math.min(ping * Chase.LagPingFactor, Chase.LagMaxSeconds)
end

local function estimatedPosition(player: Player, targetRoot: BasePart, targetHumanoid: Humanoid): Vector3
	-- a416 (Chase.ClientView) : voleur que les vigiles traversent : retard complet (tampons de réplication + ping), sans
	-- plafond en studs, arrêté avant un mur (Guard/ClientView). Sinon la règle d'a193, ci-dessous.
	if GuardService._ClientView and GuardService._ClientView.Active(targetRoot) then
		return GuardService._ClientView.Estimate(player, targetRoot, targetHumanoid, rayParams)
	end
	local position = targetRoot.Position
	local lag = lagSeconds(player)
	if lag <= 0 then
		return position
	end
	local velocity = flat(targetRoot.AssemblyLinearVelocity)
	local speed = velocity.Magnitude
	local cap = targetHumanoid.WalkSpeed
	if not isPositiveNumber(speed) or not isPositiveNumber(cap) then
		return position
	end
	local ahead = math.min(speed, cap) * lag
	if isPositiveNumber(Chase.LagMaxStuds) then
		ahead = math.min(ahead, Chase.LagMaxStuds)
	end
	local estimate = position + velocity.Unit * ahead
	return if clearLine(position, estimate) then estimate else position
end

-- Rapprochement (studs/s, négatif : le voleur s'éloigne) pour r = Speed effective / minimum.
local function closingFor(r: number): number
	if r <= 1 then
		return Chase.ClosingSpeedMax * (1 - math.max(r, 0))
	elseif Chase.AboveRequired == "Gain" then
		return -Chase.ClosingSpeedMax * math.min(r - 1, 1)
	end
	return 0
end

-- Rapprochement de ce poursuivant sur `player`. Vigile de magasin : minimum = SpeedRequired de sa zone
-- (zone 1 : Chase.Zone1SpeedRequired ; 0 = sans minimum, la distance ne bouge pas). Vigile de nuit et
-- policier : minimum = Speed effective actuelle × leur facteur, donc r = 1 / facteur.
local function closingSpeed(guard: Guard, player: Player): number
	local kind = ruleKindOf(guard)
	if kind == "Night" or kind == "Police" then
		local factor = if kind == "Night" then Chase.NightGuardRequiredFactor else Chase.PoliceRequiredFactor
		return closingFor(if isPositiveNumber(factor) then 1 / factor else 1)
	end
	local required = if guard.zone == 1 then Chase.Zone1SpeedRequired else Zones[guard.zone].SpeedRequired
	if not isPositiveNumber(required) then
		return 0
	end
	return closingFor(effectiveSpeed(player) / required)
end

-- WalkSpeed du poursuivant selon la phase : la ruée ; puis la marche du voleur + le rapprochement
-- (conducteur : sa marche × 1 + Chase.DriverGrowthPerSecond par seconde depuis la fin de la ruée, au plus
-- × Chase.DriverMaxFactor), jamais moins de Chase.HoldMinSpeed. La marche du voleur est son
-- Humanoid.WalkSpeed lu ici, côté serveur (posée par StatsService, colis compris) : jamais une vitesse
-- mesurée ni envoyée par le client.
local function distanceRuleSpeed(guard: Guard, player: Player, targetHumanoid: Humanoid, now: number): number
	local walk = targetHumanoid.WalkSpeed
	if not isPositiveNumber(walk) then
		walk = 0
	end
	if guard.chasePhase == "Rush" then
		return math.max(Chase.RushMinSpeed, Chase.RushWalkFactor * walk)
	end
	if ruleKindOf(guard) == "Truck" then
		local elapsed = math.max(now - (guard.holdSince or now), 0)
		local factor = math.min(1 + Chase.DriverGrowthPerSecond * elapsed, Chase.DriverMaxFactor)
		return math.max(walk * factor, Chase.HoldMinSpeed)
	end
	return math.max(walk + closingSpeed(guard, player), Chase.HoldMinSpeed)
end

-- a168 : durée d'image la plus longue prise en compte pour anticiper la fin de la ruée (s).
local MAX_RUSH_STEP = 0.2

-- a249 (Cantin, 2026-11-17, L-235 décision 2) : délai avant le départ du vigile du magasin (apparition, objet
-- ramassé, reprise après la cinématique d'ouverture). Chase.StartDelay absent ou nul : REACTION_DELAY.
local function startDelay(): number
	local value = Chase.StartDelay
	return if isPositiveNumber(value) then value else REACTION_DELAY
end

-- a249 (L-235 décision 1) : le vigile du magasin suit-il le retour doux (Chase.SpringReturn) au lieu de la ruée ?
local function springReturn(guard: Guard): boolean
	return Chase.SpringReturn == true and ruleKindOf(guard) == "Store"
end

-- a249 : diagnostic de la poursuite (Chase.Debug, ou l'attribut ChaseDebug du Workspace en Studio).
local function chaseDebugOn(): boolean
	return Chase.Debug == true or (IS_STUDIO and Workspace:GetAttribute("ChaseDebug") == true)
end

-- a249 : écart (studs) sous lequel le premier retour est fini (« fin de la ruée » dans la sortie) ; ensuite la
-- distance prévue suit le rapprochement, comme la poursuite à distance d'avant (holdRecall).
local SPRING_ARRIVE = 1

-- a249 : profil du surplus du retour doux pour une marche du voleur `walk` (springSurplus).
--   linear = HoldRecallMax / HoldRecallGain (4 studs) ; capNear = max((SpringMaxFactor − 1) × marche, HoldRecallMax) ;
--   joinGap = écart où le freinage SpringBrake atteint capNear ;
--   capFar (Chase.SpringFar) = max((SpringFarFactor − 1) × marche, capNear), atteint à l'écart SpringFarDistance −
--   HoldDistance avec le freinage qui y suffit, au plus SpringFarBrake (farBrake ; 0 : sans la part de loin).
type SpringProfile = {
	gain: number,
	recallMax: number,
	linear: number,
	brake: number,
	capNear: number,
	joinGap: number,
	capFar: number,
	farBrake: number,
}

local function springProfile(walk: number): SpringProfile
	local gain = if isPositiveNumber(Chase.HoldRecallGain) then Chase.HoldRecallGain else 0
	local recallMax = if isPositiveNumber(Chase.HoldRecallMax) then Chase.HoldRecallMax else 0
	local linear = if gain > 0 then recallMax / gain else 0
	local brake = if isPositiveNumber(Chase.SpringBrake) then Chase.SpringBrake else 0
	local capNear = math.max(math.max(Chase.SpringMaxFactor - 1, 0) * walk, recallMax)
	local joinGap = if brake > 0 then linear + (capNear * capNear - recallMax * recallMax) / (2 * brake) else math.huge
	local capFar = capNear
	local farBrake = 0
	if Chase.SpringFar == true and isPositiveNumber(Chase.SpringFarFactor) and joinGap < math.huge then
		capFar = math.max((Chase.SpringFarFactor - 1) * walk, capNear)
		if capFar > capNear then
			local span = Chase.SpringFarDistance - Chase.HoldDistance - joinGap
			local needed = if span > 0 then (capFar * capFar - capNear * capNear) / (2 * span) else math.huge
			farBrake = math.min(needed, if isPositiveNumber(Chase.SpringFarBrake) then Chase.SpringFarBrake else brake)
		end
	end
	return {
		gain = gain,
		recallMax = recallMax,
		linear = linear,
		brake = brake,
		capNear = capNear,
		joinGap = joinGap,
		capFar = if farBrake > 0 then capFar else capNear,
		farBrake = farBrake,
	}
end

-- a249 : surplus du retour doux (studs/s) pour un écart `gap` = distance − prévue.
--   écart ≤ 0 : HoldRecallGain × écart, au plus −HoldRecallMax ; jusqu'à linear : HoldRecallGain × écart ;
--   jusqu'à joinGap : √(HoldRecallMax² + 2 × SpringBrake × (écart − linear)), au plus capNear ;
--   au-delà (Chase.SpringFar) : √(capNear² + 2 × farBrake × (écart − joinGap)), au plus capFar.
-- Continu en tout point : sa vitesse ne retombe jamais d'un coup, il freine au plus à farBrake puis à SpringBrake.
local function springSurplus(profile: SpringProfile, gap: number): number
	if gap <= 0 then
		return math.max(profile.gain * gap, -profile.recallMax)
	end
	local surplus = math.min(profile.gain * gap, profile.recallMax)
	if gap > profile.linear then
		surplus = math.sqrt(profile.recallMax * profile.recallMax + 2 * profile.brake * (gap - profile.linear))
	end
	if profile.farBrake <= 0 or gap <= profile.joinGap then
		return math.min(surplus, profile.capNear)
	end
	return math.min(math.sqrt(profile.capNear * profile.capNear + 2 * profile.farBrake * (gap - profile.joinGap)), profile.capFar)
end

-- a249 (Cantin, 2026-11-17, L-235 décision 1 ; Play du 17/11 : la ruée à 3,9 × la marche finissait à 8 à 9 studs
-- au lieu de 14, le Humanoid ne freinant qu'à ≈ 700 studs/s² ; ensuite, à la marche du voleur, il paraissait
-- « très lent ») : vitesse du vigile du magasin en retour doux (Chase.SpringReturn), à chaque image :
--   marche du voleur + rapprochement + surplus, jamais moins de HoldMinSpeed ; écart = distance − prévue ;
--   surplus = HoldRecallGain × écart pour un écart ≤ HoldRecallMax / HoldRecallGain (4 studs ; au plus −HoldRecallMax
--   derrière), au-delà √(HoldRecallMax² + 2 × SpringBrake × (écart − 4)), au plus max((SpringMaxFactor − 1) × marche,
--   HoldRecallMax).
-- Loin, il court au plus à SpringMaxFactor × la marche ; en arrivant, il freine à SpringBrake (80 studs/s²), bien sous
-- ce que freine un Humanoid (≈ 700), puis le rappel des 4 derniers studs : ni dépassement, ni à-coup, ni longue
-- approche au ralenti ; le rappel linéaire près de la distance prévue ne fait pas trembler sa vitesse quand la
-- position du voleur bouge d'un stud d'une image à l'autre. a249 (Cantin, 2026-11-18 : « plus vite de loin ») : avec
-- Chase.SpringFar, au-delà de ce freinage, il court plus vite encore, jusqu'à SpringFarFactor × la marche à
-- SpringFarDistance studs et au-delà (springProfile, springSurplus). Distance prévue : Chase.HoldDistance jusqu'à
-- l'arrivée (écart ≤ SPRING_ARRIVE), puis elle baisse au rythme du rapprochement, jamais sous la capture. Le voleur
-- qui s'éloigne de nouveau est rattrapé de la même façon : le vigile ne lâche jamais prise.
local function springSpeed(guard: Guard, player: Player, targetAt: Vector3, targetHumanoid: Humanoid, now: number): number
	local walk = targetHumanoid.WalkSpeed
	if not isPositiveNumber(walk) then
		walk = 0
	end
	local closing = closingSpeed(guard, player)
	local target = guard.holdTarget or Chase.HoldDistance
	if guard.chasePhase == "Hold" then
		local last = guard.holdStepAt or guard.holdSince or now
		target = math.max(target - closing * math.max(now - last, 0), Balance.Guard.CatchDistance)
		guard.holdTarget = target
		guard.holdStepAt = now
	end
	local distance = flat(targetAt - guard.root.Position).Magnitude
	local gap = distance - target
	if guard.chasePhase == "Rush" and gap <= SPRING_ARRIVE then
		guard.chasePhase = "Hold"
		guard.holdSince = now
		guard.holdStepAt = now
		guard.holdTarget = target
		log(string.format("%s : à %.1f studs de %s, fin de la ruée, poursuite à distance (marche %.2f + rapprochement %.2f, retour doux)",
			guard.label, distance, player.Name, walk, closing))
	end
	return math.max(walk + closing + springSurplus(springProfile(walk), gap), Chase.HoldMinSpeed)
end

-- a173 (2026-11-15, Play de fusion48) : la fin de ruée tombait vers 7,5 studs au lieu de 10 (image plus
-- longue que la précédente, élan du Humanoid à ≈ 42 studs/s une image de plus), d'où une capture de nuit et
-- de police en 0,7 à 1,3 s au lieu de 1,5 s. En poursuite à distance, le vigile est rappelé vers sa distance
-- prévue : + clamp(Chase.HoldRecallGain × (distance − prévue), ±Chase.HoldRecallMax). La distance prévue part
-- de Chase.HoldDistance et suit le rapprochement (closingSpeed, image par image : 0 pour le vigile de magasin
-- au minimum, 4 studs/s la nuit et pour le policier), jamais sous la distance de capture.
local function holdRecall(guard: Guard, player: Player, targetAt: Vector3, now: number): number
	local last = guard.holdStepAt or guard.holdSince or now
	guard.holdStepAt = now
	local catchDistance = if guard.kind == "Night" then Night.CatchDistance else Balance.Guard.CatchDistance
	local previous = guard.holdTarget or Chase.HoldDistance
	local target = math.max(previous - closingSpeed(guard, player) * math.max(now - last, 0), catchDistance)
	guard.holdTarget = target
	local distance = flat(targetAt - guard.root.Position).Magnitude
	return math.clamp(Chase.HoldRecallGain * (distance - target), -Chase.HoldRecallMax, Chase.HoldRecallMax)
end

-- À chaque pas de poursuite : fin de la ruée à Chase.HoldDistance studs (à l'horizontale), puis la
-- vitesse de la phase, redonnée seulement si elle change.
-- a168 (2026-11-15, Play de a153) : la fin de ruée n'était testée qu'une fois par image, le vigile finissait
-- 1 à 5 studs trop près. Elle est anticipée : finie dès que distance − (vitesse du vigile − marche du
-- voleur) × dt ≤ HoldDistance (dt = durée de l'image précédente) ; pour cette dernière image, le vigile
-- court juste assez vite (entre sa vitesse à distance et la ruée) pour arriver à HoldDistance.
-- a193 : distances mesurées jusqu'à `targetAt`, la position estimée du voleur (estimatedPosition).
-- Vague 67 (a224, Cantin : « la vitesse doit être décroissante quand il commence à arriver ») : plafond de la vitesse
-- de tout poursuivant de cette règle, ruée comprise, pour qu'il ralentisse en continu jusqu'à la capture :
--   part de la vitesse du voleur qui l'éloigne du poursuivant (AssemblyLinearVelocity à plat, bornée à sa WalkSpeed
--   donnée par le serveur, comme estimatedPosition) + max(√(2 × RushBrake × (d − HoldDistance)⁺
--   + 2 × ApproachBrake × (d − capture)⁺), ApproachMinClosing), d mesurée jusqu'à `targetAt`.
-- Un voleur immobile le voit arriver à ≈ √(20 × ApproachBrake) studs/s à 10 studs, puis ralentir jusqu'à
-- ApproachMinClosing (il est toujours attrapé) ; un voleur qui court tout droit garde la règle d'avant, sauf sur les
-- derniers studs d'un rapprochement. Chase.ApproachBrake = 0 : sans plafond (la règle d'avant).
local function approachCap(guard: Guard, targetAt: Vector3, targetRoot: BasePart, targetHumanoid: Humanoid): number
	local brake = Chase.ApproachBrake
	if not isPositiveNumber(brake) then
		return math.huge
	end
	local stopped = guard.standingStill == true or flat(targetRoot.AssemblyLinearVelocity).Magnitude < 0.5
	if guard.kind == "Day" and stopped and guard.chaseAim == nil and guard.seenStill ~= true and isPositiveNumber(Chase.ApproachBrakeHidden) then
		-- a250b (Play de fusion69, Supérette : voleur coincé derrière Shelf_A_EndA attrapé 4,2 s après les 14 studs, le
		-- vigile freinant à ApproachBrake tout le détour) : voleur arrêté (ou dont la vitesse lue est nulle) et hors de
		-- vue (dernier pas de pilotage derrière un obstacle, chaseBehindObstacle) : il ne voit pas arriver le vigile,
		-- freinage plus fort. Jamais si le vigile l'a vu arrêté depuis son dernier mouvement (seenStill) : sa vitesse ne
		-- remonte pas quand il le perd de vue en arrivant.
		brake = math.max(brake, Chase.ApproachBrakeHidden)
	end
	local offset = flat(targetAt - guard.root.Position)
	local distance = offset.Magnitude
	local away = 0
	local walk = targetHumanoid.WalkSpeed
	local waypoints = guard.waypoints
	if Chase.ApproachAlongPath == true and waypoints ~= nil and guard.waypointIndex <= #waypoints then
		-- a250 (Play de fusion68, Supérette : un voleur coincé derrière Shelf_A_EndA attrapé 3,4 s après les 14 studs,
		-- le vigile rampant à 3-10 studs/s dans le détour) : derrière un obstacle, d est la longueur du chemin qui
		-- reste (jusqu'au point suivi, puis de point en point jusqu'au bout) moins l'écart entre le bout du chemin (le
		-- point d'interception, parfois devant la cible) et `targetAt` : jamais plus que le trajet jusqu'à la cible
		-- (il n'arrive pas plus vite qu'en ligne droite), jamais moins que la ligne droite.
		local along = 0
		local from = guard.root.Position
		for i = guard.waypointIndex, #waypoints do
			local point = waypoints[i].Position
			along += flat(point - from).Magnitude
			from = point
		end
		distance = math.max(distance, along - flat(targetAt - from).Magnitude)
	end
	if offset.Magnitude > 1e-3 and isPositiveNumber(walk) then
		away = math.clamp(flat(targetRoot.AssemblyLinearVelocity):Dot(offset.Unit), 0, walk)
		if away ~= away then
			away = 0
		end
	end
	if guard.standingStill == true then
		away = 0 -- a249 (Chase.StuckCatch) : il pousse contre un obstacle sans avancer, comme un voleur arrêté
	end
	if Chase.ApproachSlowNear == false and isPositiveNumber(walk) then
		-- f70c3b (Cantin, 2026-11-18) : le voleur compté à sa marche : le plafond ne freine plus le vigile sur un voleur
		-- qui s'arrête ou ralentit ; sur un voleur qui court tout droit, rien ne change (sa part qui l'éloigne ≈ sa marche).
		away = walk
	end
	local catchDistance = if guard.kind == "Night" then Night.CatchDistance else Balance.Guard.CatchDistance
	-- a249 : en retour doux, freinage à Chase.SpringBrake (RushBrake, 1 000 studs/s², dépasse ce que freine un Humanoid).
	local spring = springReturn(guard)
	local brakeValue = if spring then Chase.SpringBrake else Chase.RushBrake
	local rushBrake = if isPositiveNumber(brakeValue) then brakeValue else 0
	local room = 2 * rushBrake * math.max(distance - Chase.HoldDistance, 0) + 2 * brake * math.max(distance - catchDistance, 0)
	if spring then
		-- a249 (Chase.SpringFar) : loin, freinage farBrake au lieu de SpringBrake (springProfile) ; le plafond reste
		-- au-dessus du retour doux pour un voleur qui court tout droit, et freine de même sur un voleur arrêté.
		local profile = springProfile(if isPositiveNumber(walk) then walk else 0)
		if profile.farBrake > rushBrake then
			local hold = guard.holdTarget or Chase.HoldDistance
			room += 2 * (profile.farBrake - rushBrake) * math.max(distance - hold - profile.joinGap, 0)
		end
	end
	local cap = away + math.max(math.sqrt(room), Chase.ApproachMinClosing)
	if guard.kind == "Day" and stopped and isPositiveNumber(Chase.ApproachBrakeHidden) then
		-- a250b : sur un voleur arrêté, le plafond ne remonte jamais (un chemin recalculé allonge parfois d d'un coup,
		-- et ApproachBrakeHidden double l'à-coup) ; retenu seulement avec un d sûr (en vue, ou un chemin), jamais sur la
		-- ligne droite d'une vue périmée (le voleur vient de se cacher) avant le premier chemin. Remis à zéro quand il repart.
		local last = guard.stillCap
		if last ~= nil and last < cap then
			cap = last
		end
		if guard.waypoints ~= nil or (guard.chaseAim ~= nil and guard.seenStill == true) then
			guard.stillCap = cap
		end
	else
		guard.stillCap = nil
	end
	return cap
end

-- f70c3b (Chase.ApproachSlowNear = false, Cantin 2026-11-18) : en poursuite à distance, un voleur qui s'éloigne moins
-- vite que sa marche − HoldRecallMax (arrêté, ou qui ralentit) ne peut pas être tenu à distance : le rappel ne fait
-- plus ralentir le vigile sous sa marche + le rapprochement, il continue et l'attrape. Voleur qui court : `speed`.
-- Champ et non locale : ce fichier est à la limite de 200 locales de haut niveau.
GuardService._KeepUp = function(guard: Guard, player: Player, targetAt: Vector3, targetRoot: BasePart, targetHumanoid: Humanoid, speed: number): number
	local walk = targetHumanoid.WalkSpeed
	if Chase.ApproachSlowNear ~= false or guard.chasePhase ~= "Hold" or ruleKindOf(guard) == "Truck" or not isPositiveNumber(walk) then
		return speed
	end
	local offset = flat(targetAt - guard.root.Position)
	local away = if offset.Magnitude > 1e-3 then flat(targetRoot.AssemblyLinearVelocity):Dot(offset.Unit) else 0
	if guard.standingStill == true or away ~= away then
		away = 0
	end
	if away >= walk - Chase.HoldRecallMax then
		return speed
	end
	return math.max(speed, walk + closingSpeed(guard, player))
end

-- a443 (Cantin, 24/11, refonte ; Chase.V3, Guard/ChaseLaw) : vitesse du poursuivant en poursuite V3, à chaque image.
--   base : vigile de magasin, sa vitesse de zone (guard.speed = Zones[zone].GuardSpeed, sans autre multiplicateur) ;
--          option A (Cantin, 29/11, Chase.V3.PanelBase) : Zones[zone].PanelCarrySpeed, la marche d'un porteur au
--          panneau, objet compris (au panneau il tient l'écart, sous le panneau il le réduit) ; guard.speed (la V2, la
--          ronde, l'animation) ne change pas ;
--          vigile de nuit et policier, la marche du voleur + leur rapprochement (closingSpeed : ils attrapent toujours) ;
--   marche : Humanoid.WalkSpeed du voleur, posée par le serveur ; écart : à plat jusqu'à `targetAt` (position estimée) ;
--   fuite : la part de sa vitesse reçue (bornée à sa marche) qui l'éloigne du vigile ; 0 s'il n'avance plus (coincé).
-- Jamais moins de Chase.HoldMinSpeed (un voleur immobilisé, WalkSpeed 0, est quand même rejoint). guard.holdTarget
-- reçoit la distance de croisière D, pour le diagnostic. Champ et non locale (limite des 200 locales).
GuardService._LawSpeed = function(guard: Guard, player: Player, targetAt: Vector3, targetRoot: BasePart, targetHumanoid: Humanoid): number
	local walk = targetHumanoid.WalkSpeed
	if not isPositiveNumber(walk) then
		walk = 0
	end
	local base = if ruleKindOf(guard) ~= "Store"
		then walk + math.max(closingSpeed(guard, player), 0)
		elseif Chase.V3.PanelBase == true and Zones[guard.zone] ~= nil then Zones[guard.zone].PanelCarrySpeed -- option A, 29/11
		else guard.speed
	local offset = flat(targetAt - guard.root.Position)
	local gap = offset.Magnitude
	local away = 0
	if gap > 1e-3 and walk > 0 and guard.standingStill ~= true then
		away = math.clamp(flat(targetRoot.AssemblyLinearVelocity):Dot(offset.Unit), -walk, walk)
		if away ~= away then
			away = 0
		end
	end
	-- Cantin 07/12 (Features.ChaseIntercept, Guard/Intercept) : interception en cours (demi-tour confirmé, croisement pas
	-- encore joué chez le joueur) : le voleur est compté « qui revient », même quand sa position estimée est déjà passée
	-- derrière le vigile (la fuite se lisait alors à l'envers : « il fuit, écart sous D », retombée à la base avant le
	-- croisement). Vitesse max(base, marche), sans surplus, jusqu'à la fin de l'interception.
	local intercept: any = (GuardService :: any)._InterceptOn(guard)
	if intercept and (intercept.Active(guard) or intercept.Pending(guard)) then
		away = -walk
	end
	-- Cantin 10/12 (Features.ChaseResumeCalm, Guard/ChaseResume) : reprise après une capture : l'écart en trop (projection)
	-- ne donne pas de surplus de retour tant que la distance de croisière n'est pas retrouvée. Coupé : l'écart, exactement.
	local resume: any = GuardService._ChaseResume
	local resumeOn = resume ~= nil and ruleKindOf(guard) == "Store" and GuardService._Switch ~= nil
		and GuardService._Switch.On("ChaseResumeCalm")
	local lawGap = gap
	if guard.resumeCalm == true then
		local keep = false
		if resumeOn then
			lawGap, keep = resume.LawGap(Chase.V3, walk, gap)
		end
		if not keep then
			guard.resumeCalm = nil
			log(string.format("%s : reprise finie (écart %.1f studs), loi de poursuite d'avant", guard.label, gap))
		end
	end
	local speed, distance = GuardService._ChaseLaw.Speed(Chase.V3, base, walk, lawGap, away)
	local lawSpeed = speed -- T-677 : relevé [T677] de la reprise
	guard.holdTarget = distance
	-- 01/12 (Features.ChaseRamp / ChaseRampDev, Chase.V3.Ramp, Guard/ChaseRamp) : sous le panneau, rampe de rapprochement
	-- après le début de la croisière stable ; au panneau et au-dessus, rien ne change (option A).
	local ramp = GuardService._ChaseRamp
	if ramp and ruleKindOf(guard) == "Store" and Chase.V3.Ramp ~= nil and Zones[guard.zone] ~= nil
		and GuardService._Switch and GuardService._Switch.On("ChaseRamp")
	then
		local panel = Zones[guard.zone].SpeedRequired
		local ratio = if isPositiveNumber(panel) then effectiveSpeed(player) / panel else math.huge
		local flee = GuardService._ChaseLaw.Flee(Chase.V3, walk, away)
		local ground = flat(guard.root.AssemblyLinearVelocity).Magnitude
		local started
		speed, started = ramp.Step(guard, Chase.V3.Ramp, guard.zone, ratio, speed, base, walk, ground, flee, os.clock(), gap,
			SafeZone.Distance(targetRoot.Position))
		if started then
			guard.model:SetAttribute("ChaseRampAt", Workspace:GetServerTimeNow())
			local margin = Chase.V3.Ramp.Margin and Chase.V3.Ramp.Margin[guard.zone]
			log(if margin
				then string.format("%s : rampe pour %s (r = %.3f, écart visé au bord de la safe %.1f studs, écart %.1f studs)",
					guard.label, player.Name, ratio, margin.AtPanel - margin.Slope * (1 - ratio), gap)
				else string.format("%s : rampe sous le panneau pour %s (r = %.3f, rapprochement visé %.2f studs/s, écart %.1f studs)",
					guard.label, player.Name, ratio, Chase.V3.Ramp.Gain * (1 - ratio), gap))
		end
	end
	-- 03/12 (Features.ChaseCloseFactor / …Dev, Chase.V3.CloseFactor) : sous le panneau, rapprochement (loi et rampe)
	-- multiplié ; au panneau et au-dessus, rien ne change. Avant la borne d'arrivée (Approach), qui reste.
	local closeFactor = Chase.V3.CloseFactor
	if ruleKindOf(guard) == "Store" and isPositiveNumber(closeFactor) and speed > walk and Zones[guard.zone] ~= nil
		and GuardService._Switch and GuardService._Switch.On("ChaseCloseFactor")
	then
		local panel = Zones[guard.zone].SpeedRequired
		if isPositiveNumber(panel) and effectiveSpeed(player) < panel then
			speed = walk + (closeFactor :: number) * (speed - walk)
		end
	end
	-- Cantin 07/12 soir (Features.ChaseCloseIntercept, Guard/Close) : la vitesse du duel (celle de cette loi pour un voleur
	-- qui ne fuit plus : max(base, marche), CloseFactor compris sous le panneau) est donnée au fantôme rejoué par le
	-- serveur et publiée pour le client du joueur poursuivi (attribut ChaseCloseSpeed du modèle).
	local charging = false
	-- Fonction lue dans une locale et appelée par un cast : le nouveau solveur refuse l'appel d'un champ testé juste avant.
	local publish: any = if intercept then intercept.Publish else nil
	if publish then
		local factor: number? = nil
		if ruleKindOf(guard) == "Store" and isPositiveNumber(closeFactor) and Zones[guard.zone] ~= nil
			and GuardService._Switch and GuardService._Switch.On("ChaseCloseFactor")
		then
			local panel = Zones[guard.zone].SpeedRequired
			if isPositiveNumber(panel) and effectiveSpeed(player) < panel then
				factor = closeFactor
			end
		end
		(publish :: any)(guard, base, walk, factor)
		charging = (GuardService :: any)._Charging(intercept, guard) -- fantôme engagé : pas de borne d'arrivée (charge jusqu'au contact)
		if charging then
			-- Le vrai vigile revient sous son fantôme : surplus selon son écart à la place où il devrait être (Close.Catchup).
			speed += intercept.Catchup(guard)
		end
	end
	-- `:: any` : _LawMoving est défini plus bas dans ce fichier (champ, lu à l'exécution).
	if GuardService._ClientView and not charging and (GuardService :: any)._LawMoving(guard, targetRoot) == true then
		-- a487 (Chase.V3.AimLeadSeconds, Guard/ChaseLaw.Approach) : depuis qu'il vise au-delà du voleur (_LawAim), plus
		-- rien ne l'arrête à la place où le joueur se voit (`targetAt`) : il s'en approche au plus à écart ÷ retard
		-- compensé, en plus de la vitesse à laquelle le voleur s'éloigne, et n'y passe donc jamais avant la capture, que
		-- le serveur ne décide qu'un retard après. À moins d'1 stud de cette place, le cap est celui de la course du
		-- voleur (comme _LawAim). Loin de lui, ou voleur qui revient vers lui : rien ne change.
		local receding = if gap > 1 then away else math.min(flat(targetRoot.AssemblyLinearVelocity).Magnitude, walk)
		-- Cantin 08/12 (Features.ChaseCloseSmooth) : fuite et écart mesurés sur la course moyenne et la position lissée du
		-- voleur (ceux du point visé, _SmoothAim) : un petit écart ne fait plus chuter ce plafond. Coupé : les mêmes, exactement.
		local approachAway, approachGap = GuardService._SmoothApproach(guard, targetRoot, walk, receding, gap)
		speed = (GuardService._ChaseLaw :: any).Approach(Chase.V3, speed, approachAway, approachGap, GuardService._ClientView.Lag(player))
	end
	-- Cantin 08/12 (Features.ChaseCloseSmooth) : au lâcher du fantôme, pas de chute d'un coup à la vitesse de la loi.
	speed = GuardService._SmoothLaw(guard, speed, charging)
	-- Cantin 10/12 (Features.ChaseResumeCalm, Chase.Resume) : plafond par rapport à la vitesse de zone, toute la poursuite ;
	-- fantôme d'interception engagé : inchangé (Guard/Close). Coupé : rien.
	-- Cantin 14/12 (Features.ChaseSprintRestore / …Dev, lu à chaque pas : Hot) : le plafond seulement pendant une reprise
	-- (guard.resumeCalm, levé dès la distance de croisière retrouvée) ; une poursuite neuve retrouve la ruée du départ
	-- (surplus de la loi V3, jusqu'à 3,5 × la marche du voleur), puis l'écart tenu. Coupé : toute la poursuite, comme avant.
	if resumeOn and not charging and Zones[guard.zone] ~= nil
		and (guard.resumeCalm == true or not GuardService._Switch.On("ChaseSprintRestore"))
	then
		speed = math.min(speed, resume.Ceiling((Chase :: any).Resume, Zones[guard.zone].GuardSpeed, walk))
	end
	-- T-677 (Studio, 2,5 s après une reprise, une ligne par 0,1 s au plus) : ce que fait la loi à chaque étage.
	local t677 = guard.t677Until
	if t677 ~= nil then
		local clock = os.clock()
		if clock > t677 then
			guard.t677Until = nil
		elseif guard.t677At == nil or clock - (guard.t677At :: number) >= 0.1 then
			guard.t677At = clock
			GuardService._T677Log(string.format("%s : reprise, WalkSpeed %.1f (loi %.1f), au sol %.1f ; écart %.1f (compté %.1f, D %.1f) ; voleur : marche %.1f, s'éloigne à %.1f, au sol %.1f ; fantôme %s%s",
				guard.label, math.max(speed, Chase.HoldMinSpeed), lawSpeed, flat(guard.root.AssemblyLinearVelocity).Magnitude, gap,
				lawGap, distance, walk, away, flat(targetRoot.AssemblyLinearVelocity).Magnitude,
				if charging then "ENGAGÉ" elseif intercept and intercept.Pending(guard) then "en attente" else "non",
				if guard.resumeCalm == true then ", reprise en cours" else ", loi d'avant"))
		end
	end
	return math.max(speed, Chase.HoldMinSpeed)
end

-- Cantin 08/12 (Features.ChaseCloseSmooth) : la fuite et l'écart du plafond d'arrivée de la loi V3 (Guard/ChaseLaw.Approach)
-- mesurés le long de la course moyenne du voleur, jusqu'à sa position estimée lissée (relevés de _SmoothAim, de moins de
-- 0,3 s) : sinon un petit écart en travers faisait chuter la part qui « s'éloigne » sur la droite vigile → voleur et
-- le vigile freinait. Coupé, ou sans relevé : (receding, gap), exactement.
GuardService._SmoothApproach = function(guard: Guard, targetRoot: BasePart, walk: number, receding: number, gap: number): (number, number)
	local switch = GuardService._Switch
	if switch == nil or not switch.On("ChaseCloseSmooth") or ruleKindOf(guard) ~= "Store" then
		return receding, gap
	end
	local rec = GuardService._SmoothSpeeds[guard]
	if rec == nil or rec.dir == nil or rec.tgt == nil or rec.aimAt == nil or os.clock() - rec.aimAt > 0.3 then
		return receding, gap
	end
	local along = flat(targetRoot.AssemblyLinearVelocity):Dot(rec.dir)
	return math.clamp(along, 0, math.max(walk, 0)), flat((rec.tgt :: Vector3) - guard.root.Position).Magnitude
end

-- Cantin 08/12 (Features.ChaseCloseSmooth, Config/Chase.Close.Smooth ; « vérifie aussi si le point visé saute d'un côté à
-- l'autre au moindre mouvement du joueur ») : point visé de la loi V3 sur un voleur qui avance. _LawAim le pose
-- AimLeadSeconds × sa fuite au-delà de sa position estimée (sa vitesse × le retard compensé plus loin), SUR LA DROITE
-- VIGILE → POSITION ESTIMÉE : le vigile qui le serre de près (vigile plus rapide, sur ses talons) est à quelques studs de
-- cette position ; un écart de 30° du joueur la déplace de 6 studs en travers, la droite tourne de 60° et plus, et le
-- point visé saute de 15 à 25 studs d'un côté à l'autre à chaque écart (banc vigile0812, « sweetslisseavant ») : le
-- Humanoid du vrai vigile pivote vers lui puis revient, sa course en zigzag lui fait perdre du terrain (« il freine puis
-- repart »). Allumé : la position estimée est lissée (constante Smooth.AimSeconds s) et l'avance est prise le long de la
-- course moyenne du voleur (sa direction lissée de même), plus sur la droite depuis le vigile ; mêmes gardes que
-- _LawAim (jamais en zone safe, ni derrière un mur ou un meuble bas vus du voleur : la moitié, le quart, puis la
-- position lissée). Un vrai crochet ou un retour vers lui engage le fantôme (Guard/Close) : cette visée ne sert plus.
-- Rend nil coupé (la visée d'avant, exactement).
GuardService._SmoothAim = function(guard: Guard, targetRoot: BasePart, targetHumanoid: Humanoid, targetAt: Vector3, kneeDrop: number, now: number): Vector3?
	local switch = GuardService._Switch
	local smooth = (Chase :: any).Close and (Chase :: any).Close.Smooth
	local law: any = GuardService._ChaseLaw
	if law == nil or switch == nil or type(smooth) ~= "table" or not switch.On("ChaseCloseSmooth") or ruleKindOf(guard) ~= "Store" then
		return nil
	end
	local states = GuardService._SmoothSpeeds
	local rec = states[guard]
	if rec == nil then
		rec = {}
		states[guard] = rec
	end
	local velocity = flat(targetRoot.AssemblyLinearVelocity)
	local at: number? = rec.aimAt
	rec.aimAt = now
	local fresh = at == nil or now - (at :: number) > 0.3 or rec.tgt == nil or rec.dir == nil
	if fresh then
		rec.tgt = targetAt
		local offset = flat(targetAt - guard.root.Position)
		rec.dir = if velocity.Magnitude > 1 then velocity.Unit elseif offset.Magnitude > 1 then offset.Unit else Vector3.new(0, 0, -1)
	else
		local alpha = 1 - math.exp(-math.max(now - (at :: number), 0) / math.max(smooth.AimSeconds, 1e-3))
		rec.tgt = (rec.tgt :: Vector3):Lerp(targetAt, alpha)
		if velocity.Magnitude > 1 then
			local blended = (rec.dir :: Vector3):Lerp(velocity.Unit, alpha)
			if blended.Magnitude > 1e-3 then
				rec.dir = blended.Unit
			end
		end
	end
	local base: Vector3 = rec.tgt
	local direction: Vector3 = rec.dir
	local lead: number = law.Lead(Chase.V3, targetHumanoid.WalkSpeed, velocity:Dot(direction))
	local knee = Vector3.new(0, kneeDrop, 0)
	local aim = base
	for _ = 1, 3 do
		if lead < 1 then
			break
		end
		local point = base + direction * lead
		if not isInSafeZone(point) and clearLine(base, point) and clearLine(base - knee, point - knee) then
			aim = point
			break
		end
		lead /= 2
	end
	if rec.aimLogAt == nil or now - rec.aimLogAt >= 0.5 then
		local raw: Vector3 = (GuardService :: any)._LawAim(guard, targetRoot, targetHumanoid, targetAt, kneeDrop)
		local gap = flat(raw - aim).Magnitude
		if gap > 4 then
			rec.aimLogAt = now
			GuardService._OscLog(string.format("%s : point visé lissé, %.1f studs plus stable que la visée d'avant (avance le long de sa course)", guard.label, gap))
		end
	end
	return aim
end

-- Cantin 08/12 (Features.ChaseCloseSmooth, Config/Chase.Close.Smooth) : vigile de magasin en poursuite V3 : pendant
-- Smooth.DecelSeconds s après son dernier pas engagé (fantôme d'interception), sa vitesse baisse d'au plus Smooth.Decel
-- studs/s² (elle retombait d'un coup de la vitesse du duel et du rattrapage à la base de la loi : « il freine puis
-- repart »). Hausses, arrêts nets (Arrive, Imminent, Brake) et capture inchangés. Coupé : `speed`, exactement.
GuardService._SmoothLaw = function(guard: Guard, speed: number, charging: boolean): number
	local switch = GuardService._Switch
	local smooth = (Chase :: any).Close and (Chase :: any).Close.Smooth
	if switch == nil or type(smooth) ~= "table" or not switch.On("ChaseCloseSmooth") or ruleKindOf(guard) ~= "Store" then
		return speed
	end
	local now = os.clock()
	local states = GuardService._SmoothSpeeds
	local rec = states[guard]
	if rec == nil then
		rec = {}
		states[guard] = rec
	end
	if charging then
		rec.chargedAt = now
	end
	local out = speed
	local last, at, chargedAt = rec.last, rec.at, rec.chargedAt
	if last ~= nil and at ~= nil and chargedAt ~= nil and now - chargedAt <= smooth.DecelSeconds and speed < last and now - at < 0.5 then
		out = math.max(speed, last - smooth.Decel * (now - at))
		if out > speed + 0.5 and (rec.loggedAt == nil or now - rec.loggedAt >= 0.25) then
			rec.loggedAt = now
			GuardService._OscLog(string.format("%s : lâché il y a %.2f s, vitesse tenue %.1f au lieu de %.1f studs/s (pas de coup de frein)", guard.label, now - chargedAt, out, speed))
		end
	end
	rec.last, rec.at = out, now
	return out
end

local function distanceRuleStep(
	guard: Guard,
	player: Player,
	targetAt: Vector3,
	targetRoot: BasePart,
	targetHumanoid: Humanoid,
	now: number
)
	if guard.chasePhase == "Law" then
		-- a443 (Chase.V3) : une seule loi, sans phase ni plafond d'arrivée.
		local speed = GuardService._LawSpeed(guard, player, targetAt, targetRoot, targetHumanoid)
		if math.abs(speed - guard.humanoid.WalkSpeed) > 0.05 then
			setWalkSpeed(guard, speed)
		end
		return
	end
	if springReturn(guard) then
		-- a249 : retour doux (springSpeed), sous le plafond d'arrivée.
		local spring = GuardService._KeepUp(guard, player, targetAt, targetRoot, targetHumanoid, springSpeed(guard, player, targetAt, targetHumanoid, now)) -- f70c3b
		local speed = math.min(spring, approachCap(guard, targetAt, targetRoot, targetHumanoid))
		if math.abs(speed - guard.humanoid.WalkSpeed) > 0.05 then
			setWalkSpeed(guard, speed)
		end
		return
	end
	local approach: number? = nil
	if guard.chasePhase == "Rush" then
		local distance = flat(targetAt - guard.root.Position).Magnitude
		local last = guard.rushStepAt
		local dt = if last then math.clamp(now - last, 0, MAX_RUSH_STEP) else 0
		guard.rushStepAt = now
		local walk = targetHumanoid.WalkSpeed
		if not isPositiveNumber(walk) then
			walk = 0
		end
		local rush = guard.humanoid.WalkSpeed
		if distance - math.max(rush - walk, 0) * dt <= Chase.HoldDistance then
			guard.chasePhase = "Hold"
			guard.holdSince = now
			guard.rushStepAt = nil
			guard.holdTarget = nil
			guard.holdStepAt = nil
			local hold = distanceRuleSpeed(guard, player, targetHumanoid, now)
			if dt > 0 and distance > Chase.HoldDistance then
				approach = math.clamp(walk + (distance - Chase.HoldDistance) / dt, hold, math.max(rush, hold))
			end
			local how = if ruleKindOf(guard) == "Truck"
				then string.format("sa marche %.2f × (1 + %g × s), au plus × %g", walk, Chase.DriverGrowthPerSecond, Chase.DriverMaxFactor)
				else string.format("marche %.2f + rapprochement %.2f", walk, closingSpeed(guard, player))
			log(string.format("%s : à %.1f studs de %s, fin de la ruée, poursuite à distance à %.2f studs/s (%s)",
				guard.label, distance, player.Name, hold, how))
		elseif Chase.RushBrake > 0 then
			-- a174 : freinage de fin de ruée, au plus Chase.RushBrake studs/s² (ruée à +30 % : l'élan du Humanoid
			-- l'aurait porté jusqu'à 4 à 10 studs de plus que HoldDistance, assez pour attraper tout de suite).
			local cap = walk + math.sqrt(2 * Chase.RushBrake * (distance - Chase.HoldDistance))
			if cap < distanceRuleSpeed(guard, player, targetHumanoid, now) then
				approach = math.max(cap, Chase.HoldMinSpeed)
			end
		end
	end
	local speed = approach or distanceRuleSpeed(guard, player, targetHumanoid, now)
	if approach == nil and guard.chasePhase == "Hold" and ruleKindOf(guard) ~= "Truck" then
		speed = math.max(speed + holdRecall(guard, player, targetAt, now), Chase.HoldMinSpeed)
	end
	speed = GuardService._KeepUp(guard, player, targetAt, targetRoot, targetHumanoid, speed) -- f70c3b
	speed = math.min(speed, approachCap(guard, targetAt, targetRoot, targetHumanoid))
	if math.abs(speed - guard.humanoid.WalkSpeed) > 0.05 then
		setWalkSpeed(guard, speed)
	end
end

local function startChase(guard: Guard, now: number)
	setState(guard, "Chase")
	guard.nextSteerAt = now
	guard.nextPathAt = now
	guard.anims:Stop("Walk") -- vigile de nuit : il marchait sur sa ronde
	local player = guard.target
	local targetRoot: BasePart? = nil
	local targetHumanoid: Humanoid? = nil
	if player then
		targetRoot, targetHumanoid = bodyOf(player)
	end
	guard.stuckFrom = nil
	guard.stuckSince = nil
	guard.standingStill = nil
	guard.seenStill = nil
	guard.stillCap = nil
	guard.rampAt = nil -- 01/12 (Guard/ChaseRamp) : une rampe par poursuite
	guard.model:SetAttribute("ChaseRampAt", nil)
	guard.blockedFrom = nil
	guard.blockedSince = nil
	guard.blockedTrail = nil
	-- Cantin 07/12 (Guard/Intercept, Guard/StopCatch) : une poursuite neuve repart sans interception ni arrêt en cours.
	if GuardService._Intercept then
		GuardService._Intercept.Reset(guard, player, now)
	end
	if GuardService._StopCatch then
		GuardService._StopCatch.Reset(guard)
	end
	if GuardService._Close then
		GuardService._Close.Reset(guard, player, now) -- Cantin 07/12 soir : plus de fantôme d'une poursuite d'avant
	end
	local chaseLog: any = GuardService._ChaseLog
	if chaseLog and chaseLog.On() and player and targetRoot then
		chaseLog.ChaseStart(guard, player, flat(targetRoot.Position - guard.root.Position).Magnitude, now) -- relevé [ChaseLog]
	end
	-- Cantin 10/12 (Features.ChaseResumeCalm, Guard/ChaseResume) : poursuite relancée par la reprise d'un objet tombé
	-- (retarget) : l'écart créé par la projection n'est pas rattrapé d'un bond (_LawSpeed). Coupé : rien.
	local resumed = guard.resumePending == true
	guard.resumePending = nil
	guard.resumeCalm = nil
	if resumed and GuardService._ChaseResume ~= nil and ruleKindOf(guard) == "Store" and GuardService._Switch
		and GuardService._Switch.On("ChaseResumeCalm")
	then
		guard.resumeCalm = true
	end
	-- T-677 (Studio) : relevé [T677] des 2,5 premières secondes de la reprise (_LawSpeed), pour trancher le « bond ».
	guard.t677Until = if resumed and IS_STUDIO then os.clock() + 2.5 else nil
	guard.t677At = nil
	if player and targetRoot and targetHumanoid and followsDistanceRule(guard, player) and GuardService._V3Kind(guard) then
		-- a443 (Chase.V3) : une seule loi dès le départ (retour vers la distance de croisière, sans ruée).
		guard.chasePhase = "Law"
		guard.model:SetAttribute("ChaseLaw", true) -- a443 : lu par GuardViewController (Chase.V3.ContactHold)
		local targetAt = estimatedPosition(player, targetRoot, targetHumanoid)
		if guard.resumeCalm == true then
			log(string.format("%s : reprise de %s sans rattrapage de l'écart (%.1f studs) avant la distance de croisière",
				guard.label, player.Name, flat(targetAt - guard.root.Position).Magnitude))
		end
		setWalkSpeed(guard, GuardService._LawSpeed(guard, player, targetAt, targetRoot, targetHumanoid))
		log(string.format("%s : poursuite V3 de %s à %.1f studs/s (écart %.1f studs, distance de croisière %.1f, sa marche %.1f)",
			guard.label, player.Name, guard.humanoid.WalkSpeed, flat(targetAt - guard.root.Position).Magnitude,
			guard.holdTarget or 0, targetHumanoid.WalkSpeed))
	elseif player and targetHumanoid and followsDistanceRule(guard, player) then
		guard.chasePhase = "Rush"
		guard.rushStepAt = nil
		if targetRoot and springReturn(guard) then
			-- a249 : retour doux, au plus Chase.SpringMaxFactor × sa marche près de lui (Chase.SpringFar : SpringFarFactor de loin).
			local targetAt = estimatedPosition(player, targetRoot, targetHumanoid)
			local speed = math.min(springSpeed(guard, player, targetAt, targetHumanoid, now), approachCap(guard, targetAt, targetRoot, targetHumanoid))
			setWalkSpeed(guard, speed)
			local most = if Chase.SpringFar == true
				then `au plus {Chase.SpringFarFactor} × sa marche de loin, {Chase.SpringMaxFactor} × près`
				else `au plus {Chase.SpringMaxFactor} × sa marche`
			log(`{guard.label} : ruée sur {player.Name} à {Format.short(guard.humanoid.WalkSpeed)} studs/s (retour doux, {most})`)
		else
			setWalkSpeed(guard, distanceRuleSpeed(guard, player, targetHumanoid, now))
			log(`{guard.label} : ruée sur {player.Name} à {Format.short(guard.humanoid.WalkSpeed)} studs/s`)
		end
	else
		setWalkSpeed(guard, guard.speed)
	end
	playGait(guard, "Run")
end

-- Ronde de nuit : point le plus proche, à l'horizontale.
local function nearestPatrolIndex(guard: Guard): number
	local best, bestDistance = 1, math.huge
	local position = guard.root.Position
	for index, point in guard.patrol do
		local distance = flat(point - position).Magnitude
		if distance < bestDistance then
			best, bestDistance = index, distance
		end
	end
	return best
end

-- Retour du vigile de jour (L-077) ------------------------------------------------------------

-- Le choix de Balance.Guard.ReturnEnd ; une autre valeur compte pour "Reserve" (V0), avec un
-- avertissement.
local function returnEnd(): ReturnTarget
	local value = Balance.Guard.ReturnEnd
	if value == "Door" then
		return "Door"
	elseif value ~= "Reserve" then
		warnOnce("returnEnd", `Balance.Guard.ReturnEnd = {value} : "Reserve" ou "Door" attendu, "Reserve" utilisé`)
	end
	return "Reserve"
end

-- Centre d'une pièce ou d'un modèle du contrat, nil sinon.
local function centerOf(inst: Instance?): Vector3?
	if inst == nil then
		return nil
	elseif inst:IsA("BasePart") then
		return (inst :: BasePart).Position
	elseif inst:IsA("Model") then
		local model = inst :: Model
		local ok, frame = pcall(function(): CFrame
			local cframe = model:GetBoundingBox()
			return cframe
		end)
		return if ok then frame.Position else nil
	end
	return nil
end

-- Hauteur du sol sous `position` (décor sans collision, vigiles et personnages ignorés), sinon
-- `fallbackY`.
local function groundBelow(position: Vector3, fallbackY: number): number
	local result = Workspace:Raycast(position, Vector3.new(0, -GROUND_RAY_DOWN, 0), rayParams)
	return if result then result.Position.Y else fallbackY
end

-- Devant la porte du magasin, côté rue (L-077, a) : la porte `Door` (10.4), sinon la vitrine
-- `Window`. La rue, comme pour la sortie des joueurs (StoreHeistService) : du centre du volume
-- Bounds (sinon du pivot du magasin) vers sa vitrine ; sans vitrine, l'avant du pivot (10.1 : face
-- avant vers la rue). Renvoie le point d'arrêt (DOOR_STOP_DISTANCE studs plus son rayon d'agent
-- devant la porte) et celui du dernier pas pendant le fondu (son rayon d'agent devant elle), au
-- sol ; nil, nil sans porte ni vitrine.
local function doorSpots(guard: Guard): (Vector3?, Vector3?)
	local store = guard.store
	if store == nil then
		return nil, nil
	end
	local window = centerOf(Find.path(store, WINDOW))
	local door = centerOf(Find.path(store, DOOR)) or window
	if door == nil then
		return nil, nil
	end
	local pivot = store:GetPivot()
	local bounds = Find.path(store, BOUNDS)
	local inner = if bounds and bounds:IsA("BasePart") then (bounds :: BasePart).Position else pivot.Position
	local out = flat(pivot.LookVector)
	if window then
		local toWindow = flat(window - inner)
		if toWindow.Magnitude > 1e-3 then
			out = toWindow
		end
	end
	if out.Magnitude < 1e-3 then
		return nil, nil
	end
	out = out.Unit
	local spot = door + out * (DOOR_STOP_DISTANCE + guard.agentRadius)
	local stepPoint = door + out * guard.agentRadius
	local ground = groundBelow(spot, guard.home.Y)
	return Vector3.new(spot.X, ground, spot.Z), Vector3.new(stepPoint.X, ground, stepPoint.Z)
end

-- Le vigile est-il dans le volume Bounds de son magasin ?
local function insideStore(guard: Guard): boolean
	local store = guard.store
	local bounds = if store then Find.path(store, BOUNDS) else nil
	if bounds and bounds:IsA("BasePart") then
		local box = bounds :: BasePart
		return insideBox(box.CFrame, box.Size, guard.root.Position)
	end
	return false
end

-- Nouveau but du retour : le calcul de chemin en cours est périmé, l'attente repart de zéro.
local function setReturnGoal(guard: Guard, target: ReturnTarget, now: number)
	local spot = guard.doorSpot
	if target == "Door" and spot then
		guard.returnTo = "Door"
		guard.returnGoal = spot
	else
		guard.returnTo = "Reserve"
		guard.returnGoal = guard.home
	end
	guard.pathToken += 1
	guard.waypoints = nil
	guard.pathFailures = 0
	guard.noPathSince = 0
	guard.nextPathAt = now
	guard.nextSteerAt = now
	guard.progressPos = guard.root.Position
	guard.progressAt = now
end

-- Passage fermé ou bloqué en route vers la réserve : il s'arrête devant la porte (L-077, b).
-- false s'il n'y a ni porte ni vitrine (il garde son but).
local function fallBackToDoor(guard: Guard, now: number, reason: string): boolean
	if guard.doorSpot == nil then
		return false
	end
	setReturnGoal(guard, "Door", now)
	log(`{guard.label} : {reason}, il s'arrête devant la porte`)
	return true
end

-- Le but du retour d'un vigile de jour (voir l'en-tête, point 5).
local function beginDayReturn(guard: Guard, now: number)
	guard.doorSpot, guard.doorStep = doorSpots(guard)
	local target: ReturnTarget = "Reserve"
	local why = "la réserve (GuardSpawn)"
	if insideStore(guard) then
		why = "la réserve (GuardSpawn), déjà dans le magasin"
	elseif returnEnd() == "Door" then
		if guard.doorSpot then
			target = "Door"
			why = "la porte du magasin"
		else
			why = "la réserve (GuardSpawn), le magasin n'a ni Door ni Window"
		end
	end
	setReturnGoal(guard, target, now)
	log(`{guard.label} : rentre en marchant vers {why}`)
end

local function startReturn(guard: Guard, now: number)
	if guard.kind == "Driver" then
		startFade(guard, now, "fin de sa poursuite", nil) -- il ne rentre nulle part (L-083 point 3)
		return
	end
	setState(guard, "Return")
	if guard.kind == "Night" and #guard.patrol > 0 then
		-- La nuit, il rentre au point de ronde le plus proche, à l'allure de la ronde.
		guard.patrolIndex = nearestPatrolIndex(guard)
		guard.home = guard.patrol[guard.patrolIndex]
		setWalkSpeed(guard, Night.PatrolSpeed)
	else
		setWalkSpeed(guard, RETURN_WALK_SPEED)
	end
	guard.returnedAt = now
	guard.progressPos = guard.root.Position
	guard.progressAt = now
	guard.nextSteerAt = now
	guard.nextPathAt = now
	guard.anims:Stop("Run")
	guard.anims:Stop("Tired")
	if guard.kind == "Night" then
		playGait(guard, "Walk")
	else
		beginDayReturn(guard, now) -- Walk joue dès qu'il avance (dayReturnStep)
	end
end

-- Durée d'une animation sans boucle qui vient d'être lancée, bornée ; `default` si elle n'est
-- pas livrée ou pas encore chargée.
local function pauseFor(track: AnimationTrack?, default: number, max: number): number
	if track and track.Length > 0 then
		return math.min(track.Length, max)
	end
	return default
end

-- Abandon : le vigile s'arrête, essoufflé, puis rentre. Aussi depuis Follow (colis au sol, 6.2).
local function giveUp(guard: Guard, reason: string)
	local state = guard.state
	if state ~= "Wait" and state ~= "Chase" and state ~= "Follow" then
		return
	end
	local player = guard.target
	GuardService._SafeReturnMark(guard, player, state) -- Cantin 18/12 (GuardSafeReturnFade) : cible en zone safe ?
	endChase(guard)
	releaseFollow(guard)
	if state == "Follow" then
		log(`{guard.label} : abandonne l'objet tombé au sol ({reason})`)
	else
		log(`{guard.label} : abandonne {if player then player.Name else "?"} ({reason})`)
	end
	local chaseLog: any = GuardService._ChaseLog
	if chaseLog and chaseLog.On() and player and state == "Chase" then
		chaseLog.ChaseEnd(guard, player, reason) -- Cantin 07/12 : relevé [ChaseLog]
	end
	local now = os.clock()
	stop(guard)
	local driver = guard.driver
	if state == "Wait" or (driver ~= nil and driver.Tired ~= true) then
		-- Pas encore élancé, ou conducteur du camion (sans Tired au contrat) : pas d'essoufflement.
		-- Le policier (driver.Tired, L-111) s'essouffle comme un vigile, puis s'efface (startReturn).
		startReturn(guard, now) -- il ne s'est pas encore élancé : pas d'essoufflement
		return
	end
	setState(guard, "Tired")
	guard.anims:Stop("Run")
	guard.stateEndsAt = now + pauseFor(guard.anims:Play("Tired"), TIRED_PAUSE, TIRED_MAX)
end

-- Capture ---------------------------------------------------------------------------------

-- 29/11 (Features.NoHitWhenCaught) : attribut du Player posé pendant l'étourdissement de capture (stunTokens), lu par
-- HitController et ShatterController (même nom) : un coup engagé dont le marqueur Impact n'est pas encore passé s'arrête,
-- sans HitWindow ni retour local. Seulement règle allumée (coupée : aucun attribut, comme avant). WindowService refuse le
-- coup de son côté (IsStunned), attribut ou non. Champs et non locales : le module est à la limite de 200 locales du
-- compilateur Luau (au niveau du fichier).
GuardService._StunnedAttribute = "GuardStunned"
GuardService._NoHitWhenCaught = function(): boolean
	local switch = GuardService._Switch
	return switch ~= nil and switch.On("NoHitWhenCaught") == true
end

-- Immobilise le joueur `duration` s ; un nouvel appel remplace le précédent.
local function stun(player: Player, duration: number)
	local token = (stunTokens[player] or 0) + 1
	stunTokens[player] = token
	StatsService.SetSpeedModifier(player, STUN_KEY, 0)
	local attribute = GuardService._StunnedAttribute
	if GuardService._NoHitWhenCaught() then
		player:SetAttribute(attribute, true)
	end
	task.delay(duration, function()
		if stunTokens[player] == token then
			stunTokens[player] = nil
			StatsService.SetSpeedModifier(player, STUN_KEY, nil)
			if player:GetAttribute(attribute) ~= nil then
				player:SetAttribute(attribute, nil)
			end
		end
	end)
end

-- Projette le joueur à l'opposé de `from` : une LinearVelocity posée par le serveur dans son
-- HumanoidRootPart, que son client simule (il possède son personnage), retirée après
-- KNOCKBACK_DURATION s.
local function knockback(player: Player, from: Vector3, eject: any?)
	if player.Parent ~= Players then
		return
	end
	local root = bodyOf(player)
	if root == nil then
		return
	end
	local away = flat(root.Position - from)
	if away.Magnitude < 1e-3 then
		away = flat(root.CFrame.LookVector)
	end
	local direction = if away.Magnitude > 1e-3 then away.Unit else Vector3.new(0, 0, 1)
	-- a443 (Chase.V3.Eject) : `eject` donné = l'éjection de la poursuite V3 (vitesses et durée de Config/Chase.V3.Eject).
	local seconds = if eject and isPositiveNumber(eject.Seconds) then eject.Seconds else KNOCKBACK_DURATION
	local along = if eject and isPositiveNumber(eject.Speed) then eject.Speed else KNOCKBACK_SPEED
	local up = if eject and isPositiveNumber(eject.Up) then eject.Up else KNOCKBACK_UP
	AntiCheatService.Allow(player, seconds, "GuardService (coup du vigile)") -- poussée du code (DEV-060)
	local attachment = Instance.new("Attachment")
	attachment.Name = KNOCKBACK_NAME
	local mover = Instance.new("LinearVelocity")
	mover.Name = KNOCKBACK_NAME
	mover.Attachment0 = attachment
	mover.RelativeTo = Enum.ActuatorRelativeTo.World
	mover.VelocityConstraintMode = Enum.VelocityConstraintMode.Vector
	mover.MaxForce = math.huge
	mover.VectorVelocity = direction * along + Vector3.new(0, up, 0)
	mover.Parent = attachment
	attachment.Parent = root
	Debris:AddItem(attachment, seconds)
end

-- a443 (Chase.V3.Eject ; Cantin, 24/11 : « le joueur attrapé est éjecté », pour cacher le retard du réseau) : à la
-- capture d'une poursuite V3 (guard.ejectFrom posé par chaseStep), le joueur est projeté tout de suite, sans attendre le
-- marqueur Impact de Catch, à l'opposé de là où il voyait le vigile ; la suite du coup (étourdissement, mise en scène)
-- reste au marqueur, sans seconde poussée. Protégé par sa cinématique : rien. Champ et non locale.
GuardService._EjectNow = function(guard: Guard, player: Player)
	local from = guard.ejectFrom
	guard.ejectFrom = nil
	guard.ejected = nil
	if from == nil or RevealState.IsProtected(player) then
		return
	end
	guard.ejected = true
	knockback(player, from, Chase.V3.Eject)
end

-- Délai de secours de la poussée, Catch lancée (L-071, point 5) : le marqueur Impact est posé dans
-- Catch, donc une Catch chargée l'attend jusqu'à sa fin (bornée à CATCH_MAX, la pause du vigile) :
-- un Impact plus tardif dans la Catch refaite par Clément ne se fait jamais devancer. Pas encore
-- chargée (durée inconnue) : KNOCKBACK_MAX_WAIT.
local function impactMaxWait(track: AnimationTrack): number
	if track.Length > 0 then
		return math.min(track.Length, CATCH_MAX)
	end
	return KNOCKBACK_MAX_WAIT
end

-- La poussée en attente part (marqueur Impact de Catch, ou délai écoulé), suivie de ce qui doit
-- venir après le coup (le jour : l'étourdissement compté du coup ; la nuit : le renvoi chez lui).
local function releaseKnockback(guard: Guard)
	local player = guard.knockTarget
	if player then
		guard.knockTarget = nil
		if RevealState.IsProtected(player) then
			guard.onKnock = nil -- vague 62 : protégé par sa cinématique, ni poussée ni suite du coup
			return
		end
		if guard.ejected == true then
			guard.ejected = nil -- a443 : déjà éjecté à la capture (Chase.V3.Eject)
		else
			knockback(player, guard.root.Position)
		end
		local after = guard.onKnock
		if after then
			guard.onKnock = nil
			task.spawn(after, player)
		end
	end
end

-- Prévient les écouteurs d'OnCatch, avant que le portage soit perdu (carrying = l'état à la capture).
local function emitCatch(player: Player, zone: number, night: boolean)
	local ok, result = pcall(CarryService.IsCarrying, player)
	local carrying = ok and result == true
	for _, listener in table.clone(catchListeners) do
		task.spawn(listener, player, zone, night, carrying)
	end
end

-- a174 : compte une capture de `player` pour l'objet NPCItem qu'il porte ; true quand c'est la
-- Chase.ReturnToShelfAfterCatches-ième (l'objet revole alors tel quel sur son rayon, sans chute).
local function catchSendsBack(player: Player): boolean
	local ok, payload = pcall(CarryService.GetPayload, player)
	if not ok or type(payload) ~= "table" or payload.Kind ~= "NPCItem" then
		return false
	end
	local count = (itemCatches[payload] or 0) + 1
	itemCatches[payload] = count
	local limit = Chase.ReturnToShelfAfterCatches
	local back = limit > 0 and count >= limit
	log(`{player.Name} attrapé avec {payload.ItemId} : capture {count} de cet objet{if back then ", il revole sur son rayon" else ""}`)
	return back
end

-- Vague 59 (a192, L-184 point 1) : la capture mise en scène chez le joueur attrapé (CatchSceneController). Ce que
-- devient ce qu'il porte, lu au moment de la capture, avant que le portage soit perdu : "Shelf" (revole sur son
-- rayon), "Drop" (tombe au sol, ou perdu : camion) ou "None" (il ne portait rien), et l'objet (ItemId) s'il y en a un.
local function sceneOutcome(player: Player, backToShelf: boolean): (string, string?)
	local okCarry, carrying = pcall(CarryService.IsCarrying, player)
	if not (okCarry and carrying == true) then
		return "None", nil
	end
	local okPayload, payload = pcall(CarryService.GetPayload, player)
	local itemId = if okPayload and type(payload) == "table" and type(payload.ItemId) == "string" then payload.ItemId else nil
	return (if backToShelf then "Shelf" else "Drop"), itemId
end

-- Remote CatchScene, au coup (marqueur Impact de Catch, ou délai de secours) : rien de sensible, la capture est déjà
-- décidée ; `homeIn` = secondes avant le renvoi à la base (nuit, policier), 0 sinon. Aucune règle de jeu ne change.
-- a252 (L-244) : `by` = le modèle de celui qui attrape, pour le plan large de côté de la caméra.
local function sendCatchScene(player: Player, night: boolean, outcome: string, homeIn: number, itemId: string?, by: Model?)
	if player.Parent ~= Players then
		return
	end
	local ok, err = pcall(function()
		Net.Server.CatchScene:Fire(player, night, outcome, homeIn, itemId, by)
	end)
	if not ok then
		warn(`[GuardService] CatchScene vers {player.Name} : {err}`)
	end
end

-- a249 (Chase.Debug) : chaque capture dans la sortie : distance, temps depuis l'apparition du vigile, joueur dans le
-- volume Bounds du magasin du vigile ou dehors, phase de la poursuite. À appeler avant endChase (qui efface la phase).
local function debugCatch(guard: Guard, player: Player, now: number)
	if not chaseDebugOn() then
		return
	end
	local body = bodyOf(player)
	if body == nil then
		return
	end
	local store = guard.store
	local bounds = if store then Find.path(store, BOUNDS) else nil
	local inside = bounds ~= nil and bounds:IsA("BasePart") and insideBox((bounds :: BasePart).CFrame, (bounds :: BasePart).Size, body.Position)
	print(string.format("[ChaseDebug] %s : capture de %s à %.1f studs, %.2f s après l'apparition, %s, phase %s",
		guard.model.Name, player.Name, flat(body.Position - guard.root.Position).Magnitude, now - guard.spawnedAt,
		if inside then "dans son magasin" else "hors de son magasin", tostring(guard.chasePhase)))
end

local function catch(guard: Guard, player: Player)
	local now = os.clock()
	-- T-677 (Features.CatchThrowForward, _ThrowFrom) : place jugée au contact et règle, posées juste avant cet appel.
	local catchSeen, catchHow = guard.catchSeen, guard.catchHow
	guard.catchSeen, guard.catchHow = nil, nil
	-- a600 (Features.CatchThrowV2, Guard/CatchRagdoll) : vitesse horizontale réelle du vigile juste avant le choc, lue
	-- avant tout arrêt (stop, Catch) : celle de sa racine (le serveur possède sa physique), qui compte l'élan, un vigile
	-- gêné ou freiné, et non la WalkSpeed demandée par la loi de poursuite, qu'il n'atteint pas toujours.
	local impactSpeed = flat(guard.root.AssemblyLinearVelocity).Magnitude
	-- V2 (03/12, Cantin : garder l'élan du joueur) : vitesses horizontales du porteur (racine, physique répliquée de son
	-- client) et du vigile, lues ici avant tout arrêt ; Guard/CatchRagdoll en tire la direction de projection.
	local impactGuard = flat(guard.root.AssemblyLinearVelocity)
	local runnerRoot = if player.Character then player.Character:FindFirstChild("HumanoidRootPart") else nil
	local impactRunner = if runnerRoot and runnerRoot:IsA("BasePart") then flat(runnerRoot.AssemblyLinearVelocity) else nil
	-- Cantin 07/12 soir (Guard/Close.Impact) : capture décidée sur le fantôme de l'interception : la projection part de ce
	-- que le joueur a vu (la place où son vigile l'a attrapé, l'élan qu'il lui a vu), pas du vrai vigile, qui peut être
	-- de l'autre côté de lui.
	local ghostPlace: Vector3?, ghostRun: Vector3? = nil, nil
	if GuardService._Close then
		local place: any, run: any = GuardService._Close.Impact(guard, now)
		ghostPlace = if typeof(place) == "Vector3" then place else nil
		ghostRun = if typeof(run) == "Vector3" then run else nil
	end
	if ghostRun ~= nil then
		local run: Vector3 = ghostRun
		impactSpeed, impactGuard = run.Magnitude, run
	end
	-- Cantin 07/12 (Features.ChaseStopCatch, Guard/StopCatch) : son élan avant le freinage. Sur un voleur arrêté, le vigile
	-- est déjà arrêté net à la capture (vitesse au choc 0) : la plus haute vitesse horizontale de sa dernière seconde est
	-- écrite dans la sortie ; avec Chase.StopCatch.ThrowWithCharge, elle remplace la vitesse au choc du ragdoll. Lu ici,
	-- avant setState (qui efface la phase de poursuite).
	local stopCatch: any = GuardService._StopCatchOn(guard)
	local chargeSpeed: number?, chargeVelocity: Vector3?, chargeAge: number? = nil, nil, nil
	if stopCatch then
		chargeSpeed, chargeVelocity, chargeAge = stopCatch.Charge(guard, now)
	end
	local chargeThrow = stopCatch ~= nil and chargeSpeed ~= nil and stopCatch.UseCharge() == true and chargeSpeed > impactSpeed
	debugCatch(guard, player, now)
	endChase(guard)
	setState(guard, "Catch")
	stop(guard)
	guard.anims:Stop("Run")
	local track = guard.anims:Play("Catch")
	guard.stateEndsAt = now + pauseFor(track, CATCH_PAUSE, CATCH_MAX)
	log(`{guard.label} : {player.Name} rattrapé`)
	if chargeSpeed and chargeAge then
		log(string.format("%s : élan avant le freinage %.1f studs/s (%.2f s avant la capture), vitesse au choc %.1f studs/s%s",
			guard.label, chargeSpeed :: number, chargeAge :: number, impactSpeed, if chargeThrow then " ; projection selon l'élan" else ""))
	end
	-- a518 (L-426, Features.GuardCatchRagdoll) : vigile de magasin, le voleur part en ragdoll (plus bas, une fois l'objet
	-- tombé) au lieu de l'éjection V3 et de la poussée du marqueur Impact.
	local throw = guard.kind == "Day" and guard.driver == nil and GuardService._CatchRagdoll ~= nil
		and GuardService._CatchRagdoll.On() and not RevealState.IsProtected(player)
	-- a537 (L-501, Features.GuardCatchRagdollOnly, Clément 28/11 « Ragdoll seul ») : ragdoll prévu, pas de mise en scène
	-- (remote CatchScene : ni plan de capture, ni écran « CAUGHT! ») ; si le ragdoll rate, elle est envoyée comme avant.
	local ragdollOnly = false
	if throw then
		local catchRagdoll: any = GuardService._CatchRagdoll
		ragdollOnly = catchRagdoll.RagdollOnly() == true
	end
	guard.thrown = nil
	if throw then
		guard.ejectFrom = nil
	end
	GuardService._EjectNow(guard, player) -- a443 (Chase.V3.Eject)

	-- Colis, étourdissement, message : décidés ici, au moment de la capture, dans leur propre tâche
	-- pour qu'un appel qui attend ne bloque pas les autres vigiles.
	local zone = guard.zone
	local driver = guard.driver
	local message = if driver
		then driver.CaughtMessage
		elseif Zones[zone].SpeedRequired > 0 then `Caught! Recommended speed: {Format.short(Zones[zone].SpeedRequired)}`
		else "Caught!" -- vague 51 (a165) : zone 1, aucune vitesse demandée
	emitCatch(player, zone, false)
	-- Cantin, 2026-11-13 : attrapé dans le magasin d'où vient l'objet, il revole sur son rayon (pas de chute).
	local backToShelf = inItsStore(player)
	if backToShelf then
		log(`{guard.label} : {player.Name} attrapé dans le magasin de son objet, l'objet revole sur son rayon`)
	elseif catchSendsBack(player) then
		backToShelf = true -- a174 : 3e capture de cet objet, même retour qu'une capture dans son magasin
	end
	-- a252 (L-244) : l'objet qui revole passe d'abord par la main du vigile du magasin (Guard/CatchPickUp ; avec
	-- Chase.CatchPickUp.Always, à chaque capture d'un objet de magasin PNJ, qui revole alors toujours).
	local pickUp = GuardService._CatchShow ~= nil and guard.kind == "Day" and driver == nil and GuardService._CatchShow.Wants(player, backToShelf, CarryService)
	if pickUp then
		backToShelf = true
		GuardService._CatchShow.Begin(player, {
			model = guard.model,
			root = guard.root,
			play = function(name: string): AnimationTrack?
				return guard.anims:Play(name)
			end,
			extend = function(untilClock: number)
				if guard.state == "Catch" then
					guard.stateEndsAt = math.max(guard.stateEndsAt, untilClock)
				end
			end,
		}, CarryService)
	end
	-- a114 : l'objet lié qui va tomber reste lié à ce vigile (demi-tour s'il est repris).
	local store = guard.store
	if guard.kind == "Day" and driver == nil and store and not backToShelf then
		local okPayload, carried = pcall(CarryService.GetPayload, player)
		if okPayload and linkable(carried) then
			bindLink(carried, store, guard)
		end
	end

	-- Le coup : au marqueur Impact de Catch (délai de secours : impactMaxWait), ou tout de suite si
	-- Catch n'est pas livrée (pas de geste à attendre). Immobilisé dès la capture (plus bas), le
	-- joueur reste étourdi CatchStunDuration s à partir du coup, comme son client le montre avec
	-- Knockback puis Stunned (ChaseController), et non à partir de la capture.
	-- Policier (L-118 point 3) : Night.SendHomeDelay s après le coup, renvoyé à la base, comme la nuit.
	-- Vague 59 (a192) : au coup, la mise en scène (remote CatchScene) ; placé après le choix du retour au rayon
	-- (même image) pour dire au joueur ce que devient son objet.
	local sendHome = if driver then driver.SendHome else nil
	local outcome, sceneItem = sceneOutcome(player, backToShelf)
	local homeIn = if sendHome then Night.SendHomeDelay else 0
	-- a252 (L-245) : vigile d'un magasin, la nuit, joueur dans le couloir : renvoyé à sa boutique (Chase.DayCatchAtNight*).
	if GuardService._CatchShow ~= nil and sendHome == nil and driver == nil and guard.kind == "Day" then
		local body = bodyOf(player)
		sendHome = GuardService._CatchShow.NightSendHome(player, nightHooks, if body then body.Position else nil)
		homeIn = if sendHome then GuardService._CatchShow.NightSendHomeDelay() else 0
	end
	local function sendHomeLater(caught: Player)
		if sendHome == nil then
			return
		end
		local send: (player: Player) -> boolean = sendHome
		task.delay(homeIn, function()
			if caught.Parent == Players then
				local ok, err = pcall(send, caught)
				if not ok then
					warn(`[GuardService] SendHome({caught.Name}) après la police : {err}`)
				end
			end
		end)
	end
	-- L-982 : la mise en scène et le renvoi d'aujourd'hui, ou la scène « police » de Clément, qui renvoie elle-même le joueur.
	local function sceneThenHome(caught: Player)
		local function capture()
			if not ragdollOnly then -- a537 (L-501) : ragdoll seul, pas de mise en scène
				sendCatchScene(caught, false, outcome, homeIn, sceneItem, guard.model)
			end
		end
		if driver ~= nil and driver.Police == true and sendHome ~= nil then
			local ok, playing = pcall(GuardService.PoliceScene, caught, zone, capture)
			if ok and playing == true then
				return
			elseif not ok then
				warn(`[GuardService] PoliceScene({caught.Name}) : {playing}`)
			end
		end
		capture()
		sendHomeLater(caught)
	end
	if track then
		guard.knockTarget = player
		guard.onKnock = function(caught: Player)
			stun(caught, Balance.Guard.CatchStunDuration)
			if pickUp then
				GuardService._CatchShow.Impact(caught) -- a252
			end
			sceneThenHome(caught)
		end
		task.delay(impactMaxWait(track), function()
			if guard.knockTarget == player then
				releaseKnockback(guard)
			end
		end)
	else
		if guard.ejected == true then
			guard.ejected = nil -- a443 : déjà éjecté à la capture
		elseif not throw then
			knockback(player, guard.root.Position)
		end
		if pickUp then
			GuardService._CatchShow.Impact(player) -- a252
		end
		sceneThenHome(player)
	end

	task.spawn(function()
		-- a252 : objet en route vers la main du vigile : CatchPickUp le rend lui-même (FailNoDrop) à la fin.
		if not pickUp then
			local fail = if backToShelf then CarryService.FailNoDrop else CarryService.Fail
			local ok, err = pcall(fail :: any, player, "Caught")
			if not ok then
				warn(`[GuardService] CarryService.Fail({player.Name}, "Caught") : {err}`)
			end
		end
		-- a518 (L-426) : l'objet est tombé là où il était ; le voleur part en ragdoll, loin du vigile. Réussi : la poussée
		-- du marqueur Impact n'a plus lieu (ejected) ; raté sans Catch livrée : la poussée d'avant, tout de suite.
		if throw then
			local from = ghostPlace or guard.root.Position -- 07/12 soir : la place du fantôme si la capture s'est jugée sur lui
			-- a600 : vitesse au choc et vitesse de poursuite de sa zone, lues par Guard/CatchRagdoll sous CatchThrowV2 seulement.
			local zoneInfo = Zones[zone]
			local impact = {
				Speed = if impactSpeed == impactSpeed then impactSpeed else 0,
				Reference = if zoneInfo then zoneInfo.GuardSpeed else nil,
				Runner = impactRunner,
				Guard = impactGuard,
			}
			if chargeThrow and chargeSpeed and chargeVelocity then
				impact.Speed, impact.Guard = chargeSpeed, chargeVelocity -- Cantin 07/12 : l'élan d'avant l'arrêt net
			end
			-- T-677 (Features.CatchThrowForward) : la place jugée au contact, au même instant que la position reçue du porteur
			-- (_ThrowFrom). Coupé : la place d'avant, exactement.
			local body = bodyOf(player)
			local old = from
			local fromSource: string
			from, fromSource = GuardService._ThrowFrom(from, catchSeen, catchHow, if body then body.Position else nil, impact.Guard, impact.Runner)
			if body and IS_STUDIO then
				local function angle(a: Vector3, b: Vector3): number
					local u, w = flat(a), flat(b)
					if u.Magnitude < 1e-3 or w.Magnitude < 1e-3 then
						return -1
					end
					return math.deg(math.acos(math.clamp(u.Unit:Dot(w.Unit), -1, 1)))
				end
				GuardService._T677Log(string.format("%s : projection de %s (capture %s) depuis « %s » ; porteur à %.1f studs de la place jugée, %.1f du vrai vigile%s ; « du vigile vers le joueur » d'avant et d'après : %.0f° d'écart",
					guard.label, player.Name, tostring(catchHow), fromSource,
					if catchSeen then flat(body.Position - catchSeen).Magnitude else -1, flat(body.Position - guard.root.Position).Magnitude,
					if ghostPlace then string.format(", %.1f du fantôme prévu", flat(body.Position - ghostPlace).Magnitude) else "",
					angle(body.Position - old, body.Position - from)))
			end
			if GuardService._CatchRagdoll.Throw(player, from, AntiCheatService, KNOCKBACK_NAME, impact) then
				guard.thrown = true
				if track then
					guard.ejected = true
				end
				log(`{guard.label} : {player.Name} projeté en ragdoll`)
			else
				if track == nil then
					knockback(player, from)
				end
				if ragdollOnly then
					sendCatchScene(player, false, outcome, homeIn, sceneItem, guard.model) -- a537 : ragdoll raté, comme avant
				end
			end
		end
		stun(player, Balance.Guard.CatchStunDuration)
		if message and player.Parent == Players then
			Net.Server.Notify:Fire(player, message, "Alert")
		end
	end)
end

-- Attrapé la nuit (5.12) : immobilisé tout de suite, colis rendu, le même coup que le jour, puis
-- renvoyé chez lui et étourdi Night.CaughtStunDuration s. Aucune autre perte.
local function nightCatch(guard: Guard, player: Player)
	local now = os.clock()
	local hooks = nightHooks
	debugCatch(guard, player, now)
	endChase(guard)
	setState(guard, "Catch")
	stop(guard)
	guard.anims:Stop("Run")
	local track = guard.anims:Play("Catch")
	guard.stateEndsAt = now + pauseFor(track, CATCH_PAUSE, CATCH_MAX)
	log(`{guard.label} : {player.Name} attrapé, renvoyé chez lui`)

	stun(player, NIGHT_FREEZE_MAX) -- jusqu'au renvoi ; l'étourdissement de 2 s part de là
	caughtAtNight[player] = true
	emitCatch(player, guard.zone, true)
	local sendsBack = catchSendsBack(player) -- a174
	local outcome, sceneItem = sceneOutcome(player, sendsBack) -- vague 59 : remote CatchScene, plus bas
	local fail = if sendsBack then CarryService.FailNoDrop else CarryService.Fail
	task.spawn(function()
		local ok, err = pcall(fail :: any, player, "Caught")
		if not ok then
			warn(`[GuardService] CarryService.Fail({player.Name}, "Caught") : {err}`)
		end
	end)

	local function sendHome(caught: Player)
		task.wait(Night.SendHomeDelay)
		if caught.Parent ~= Players then
			caughtAtNight[caught] = nil
			return
		end
		if hooks then
			local ok, err = pcall(hooks.SendHome, caught)
			if not ok then
				warn(`[GuardService] SendHome({caught.Name}) : {err}`)
			end
		end
		caughtAtNight[caught] = nil
		stun(caught, Night.CaughtStunDuration)
		if caught.Parent == Players then
			Net.Server.Notify:Fire(caught, MESSAGES.NightCaught, "Alert")
		end
	end

	-- Arrestation (L-076, Clément) : si le vigile de nuit a Arrest, il la joue au lieu du coup ; le
	-- joueur, prévenu par un objet ARREST_NAME dans son HumanoidRootPart, joue Arrested (ChaseController),
	-- puis il est renvoyé chez lui à la fin de la scène. Sans Arrest : le coup de Catch, comme avant.
	local arrest = guard.anims:Play("Arrest")
	if arrest then
		guard.ejectFrom = nil -- a443 : arrestation, pas d'éjection
		if track then
			track:Stop(0)
		end
		local body = bodyOf(player)
		if body then
			local look = flat(body.Position - guard.root.Position)
			if look.Magnitude > 1e-3 then
				guard.root.CFrame = CFrame.lookAt(guard.root.Position, guard.root.Position + look)
			end
			local signal = Instance.new("BoolValue")
			signal.Name = ARREST_NAME
			signal.Parent = body
			Debris:AddItem(signal, ARREST_SIGNAL_LIFE)
		end
		local length = if arrest.Length > 0 then arrest.Length else ARREST_FALLBACK_LENGTH
		guard.stateEndsAt = now + length
		local wait = math.max(length - Night.SendHomeDelay, 0)
		sendCatchScene(player, true, outcome, wait + Night.SendHomeDelay, sceneItem, guard.model) -- vague 59 : pas de coup, tout de suite
		task.delay(wait, sendHome, player)
		return
	end

	-- Le coup : au marqueur Impact de Catch (délai de secours : impactMaxWait), ou tout de suite si
	-- Catch n'est pas livrée. Vague 59 : la mise en scène part au coup (renvoi Night.SendHomeDelay s après).
	GuardService._EjectNow(guard, player) -- a443 (Chase.V3.Eject) : éjecté dès la capture, sans arrestation
	if track then
		guard.knockTarget = player
		guard.onKnock = function(caught: Player)
			sendCatchScene(caught, true, outcome, Night.SendHomeDelay, sceneItem, guard.model)
			sendHome(caught)
		end
		task.delay(impactMaxWait(track), function()
			if guard.knockTarget == player then
				releaseKnockback(guard)
			end
		end)
	else
		if guard.ejected == true then
			guard.ejected = nil -- a443 : déjà éjecté à la capture
		else
			knockback(player, guard.root.Position)
		end
		sendCatchScene(player, true, outcome, Night.SendHomeDelay, sceneItem, guard.model)
		task.spawn(sendHome, player)
	end
end

-- Pourquoi un vigile de nuit lâche (ou ne vise pas) ce joueur, nil s'il peut le poursuivre.
local function nightRefusal(player: Player, position: Vector3): string?
	local hooks = nightHooks
	if hooks == nil then
		return "fin de la nuit"
	end
	local okInside, inside = pcall(hooks.InCorridor, position)
	if not okInside then
		warnOnce("hook:InCorridor", `InCorridor : {inside}`)
		return "couloir inconnu"
	elseif inside ~= true then
		return "sorti du couloir"
	end
	local okIgnored, ignored = pcall(hooks.Ignores, player)
	if not okIgnored then
		warnOnce("hook:Ignores", `Ignores : {ignored} (joueur ignoré)`)
		return "joueur ignoré"
	elseif ignored == true then
		return "joueur ignoré (bouclier débutant)"
	end
	return nil
end

-- Conducteur du camion : la cible vaut-elle encore la poursuite ? Une erreur du crochet compte pour non.
local function driverKeeps(driver: DriverChase, player: Player): boolean
	local ok, result = pcall(driver.Keeps, player)
	if not ok then
		warnOnce("hook:Keeps", `conducteur : Keeps({player.Name}) : {result}`)
		return false
	end
	return result == true
end

-- Vitesse du conducteur : la WalkSpeed actuelle de sa cible × SpeedMultiplier, au moins MinSpeed.
local function driverSpeed(driver: DriverChase, targetHumanoid: Humanoid): number
	local speed = targetHumanoid.WalkSpeed * driver.SpeedMultiplier
	return math.max(if isPositiveNumber(speed) then speed else 0, driver.MinSpeed)
end

-- Boucle ----------------------------------------------------------------------------------

-- Vitesse au sol de la cible (AssemblyLinearVelocity, à plat), lissée par une moyenne exponentielle sur
-- environ VELOCITY_SMOOTHING s : un écart d'un instant (zigzag, petit pas de côté) ne déplace presque
-- pas le point d'interception, une vraie course dans une direction, si. Mesurée à chaque pas de poursuite,
-- en vue ou non. Bornée à la WalkSpeed de la cible (une poussée, un téléport ne comptent pas) : 0 si
-- elle est immobilisée.
local function sampleVelocity(guard: Guard, targetRoot: BasePart, targetHumanoid: Humanoid, now: number): Vector3
	local raw = flat(targetRoot.AssemblyLinearVelocity)
	local cap = targetHumanoid.WalkSpeed
	local magnitude = raw.Magnitude
	if not isPositiveNumber(cap) or not isPositiveNumber(magnitude) then
		raw = Vector3.zero
	elseif magnitude > cap then
		raw = raw * (cap / magnitude)
	end
	local previous = guard.chaseVelocity
	local at = guard.chaseVelocityAt
	local smoothed = raw
	if previous ~= nil and at ~= nil then
		local alpha = 1 - math.exp(-math.max(now - at, 0) / VELOCITY_SMOOTHING)
		smoothed = previous + (raw - previous) * alpha
	end
	guard.chaseVelocity = smoothed
	guard.chaseVelocityAt = now
	return smoothed
end

-- Rattrapage en ligne droite : le plus petit t > 0 tel que |offset + velocity·t| = speed·t, où offset va
-- du vigile à la cible (à plat), velocity est celle de la cible et speed celle du vigile. Le vigile qui
-- court droit vers offset + velocity·t y arrive en même temps qu'elle. nil sans solution (cible plus
-- rapide qui s'éloigne).
local function interceptTime(offset: Vector3, velocity: Vector3, speed: number): number?
	local a = velocity:Dot(velocity) - speed * speed
	local b = 2 * offset:Dot(velocity)
	local c = offset:Dot(offset)
	if math.abs(a) < 1e-6 then
		return if b < 0 then -c / b else nil
	end
	local discriminant = b * b - 4 * a * c
	if discriminant < 0 then
		return nil
	end
	local root = math.sqrt(discriminant)
	local t1 = (-b - root) / (2 * a)
	local t2 = (-b + root) / (2 * a)
	local low, high = math.min(t1, t2), math.max(t1, t2)
	if low > 0 then
		return low
	elseif high > 0 then
		return high
	end
	return nil
end

-- Le point d'interception (Cantin, 2026-11-11 : il nous coupe la route) : là où le vigile, en ligne droite
-- à sa WalkSpeed, retrouve la cible qui garde sa vitesse lissée ; au plus INTERCEPT_MAX_TIME s devant
-- elle. Jamais en zone safe, jamais derrière un mur vu de la cible et, si `kneeDrop` est donné (en vue),
-- toujours en vue du vigile (les deux rayons de canSee) : sinon il essaie la moitié du chemin, puis vise
-- la cible elle-même. Sans solution (cible plus rapide qui s'éloigne) : la cible.
local function interceptPoint(guard: Guard, targetRoot: BasePart, velocity: Vector3, kneeDrop: number?, at: Vector3?): Vector3
	local position = at or targetRoot.Position -- a193 : la position estimée du voleur, si donnée
	local from = guard.root.Position
	local found = interceptTime(flat(position - from), velocity, guard.humanoid.WalkSpeed)
	if found == nil then
		return position
	end
	local t = math.min(found, INTERCEPT_MAX_TIME)
	for _ = 1, 2 do
		local aim = position + velocity * t
		if not isInSafeZone(aim) and clearLine(position, aim) then
			if kneeDrop == nil then
				return aim
			end
			local fromKnee = from - Vector3.new(0, guard.rootHeight - KNEE_HEIGHT, 0)
			if clearLine(from, aim) and clearLine(fromKnee, aim - Vector3.new(0, kneeDrop, 0)) then
				return aim
			end
		end
		t /= 2
	end
	return position
end

-- En vue (Cantin, 2026-11-11) : droit sur le point d'interception, recalculé toutes les
-- CHASE_REAIM_INTERVAL s, tout de suite quand la vue revient (pas de point visé) ou quand il atteint le
-- point visé. Un nouveau MoveTo seulement si le point a bougé d'au moins AIM_MIN_CHANGE studs (pas
-- d'à-coups), ou au bout d'AIM_REFRESH s. Un joueur qui passe derrière lui : le point bascule de son
-- côté au calcul suivant (≤ 0,1 s), et le vigile coupe vers où il va au lieu de refaire son trajet.
-- a443 (Chase.V3) : poursuite V3 sur un voleur qui avance encore (vitesse reçue, à plat, d'au moins
-- Chase.ClientView.StillSpeed) ? Champ et non locale (limite des 200 locales).
GuardService._LawMoving = function(guard: Guard, targetRoot: BasePart): boolean
	if guard.chasePhase ~= "Law" or guard.standingStill == true then
		return false
	end
	local limit = Chase.ClientView.StillSpeed
	return flat(targetRoot.AssemblyLinearVelocity).Magnitude >= (if isPositiveNumber(limit) then limit else 0)
end

-- a487 (Cantin, 25/11 : « on n'arrive pas à se faire attraper par un vigile qui est plus rapide que nous » ;
-- Chase.V3.AimLeadSeconds) : point visé d'une poursuite V3 sur un voleur qui avance. Avant, le vigile visait `targetAt`
-- (la position estimée du voleur) : son Humanoid « arrivait » à ce point avant la visée suivante (0,1 s), freinait,
-- repartait : en moyenne il n'allait jamais plus vite que le voleur, quelle que soit sa WalkSpeed, et restait 4 à 15
-- studs derrière le point à atteindre pour la capture (Play du 25/11 : 68,7 contre 60,7, 9 s sans capture). Il vise
-- maintenant au-delà du voleur, sur la droite vigile → voleur (même cap qu'avant : il reste derrière lui, il coupe les
-- virages), de Guard/ChaseLaw.Lead studs : AimLeadSeconds × la part de la vitesse reçue du voleur qui l'éloigne du
-- vigile. Voleur qui revient vers lui ou qui n'avance plus dans ce sens : 0, la visée d'avant. Jamais en zone safe ni
-- derrière un mur ou un meuble bas, vus du voleur (centre et genoux : `kneeDrop`) : la moitié, le quart, puis `targetAt`.
-- Vigile à moins d'1 stud de `targetAt` : le cap est celui de la course du voleur. La capture reste décidée comme
-- avant (ce que le joueur a vu, ou le croisement) : elle part avant qu'il ait dépassé le voleur à l'écran.
-- Champ et non locale (limite des 200 locales).
GuardService._LawAim = function(guard: Guard, targetRoot: BasePart, targetHumanoid: Humanoid, targetAt: Vector3, kneeDrop: number): Vector3
	local law: any = GuardService._ChaseLaw
	if law == nil then
		return targetAt
	end
	local velocity = flat(targetRoot.AssemblyLinearVelocity)
	local offset = flat(targetAt - guard.root.Position)
	local direction: Vector3? = if offset.Magnitude > 1 then offset.Unit elseif velocity.Magnitude > 1e-3 then velocity.Unit else nil
	if direction == nil then
		return targetAt
	end
	local lead: number = law.Lead(Chase.V3, targetHumanoid.WalkSpeed, velocity:Dot(direction))
	local knee = Vector3.new(0, kneeDrop, 0)
	for _ = 1, 3 do
		if lead < 1 then
			break
		end
		local aim = targetAt + direction * lead
		if not isInSafeZone(aim) and clearLine(targetAt, aim) and clearLine(targetAt - knee, aim - knee) then
			return aim
		end
		lead /= 2
	end
	return targetAt
end

local function chaseInSight(guard: Guard, targetRoot: BasePart, targetHumanoid: Humanoid, velocity: Vector3, now: number, targetAt: Vector3?)
	guard.waypoints = nil -- jamais un point de chemin périmé quand il voit sa cible
	if GuardService._Nav then
		GuardService._Nav.ShowPath(guard, nil) -- parcours de Cantin (GuardNavCourse) : plus de chemin suivi
	end
	guard.lastSeen = targetRoot.Position
	if guard.standingStill == true or flat(targetRoot.AssemblyLinearVelocity).Magnitude < 0.5 then
		guard.seenStill = true -- a250b : approachCap
	end
	local aim = guard.chaseAim
	local reached = aim ~= nil and flat(aim - guard.root.Position).Magnitude <= WAYPOINT_REACHED
	if aim ~= nil and now < guard.nextAimAt and not reached then
		return -- le MoveTo en cours suit son cours
	end
	-- Cantin 07/12 (Features.ChaseIntercept) : le voleur revient vers lui, demi-tour pas encore confirmé (ConfirmSeconds s
	-- au plus) : il garde son cap (il se retournait déjà vers la position estimée, passée derrière lui).
	local turning: any = (GuardService :: any)._InterceptOn(guard)
	if aim ~= nil and turning and turning.Pending(guard) then
		return
	end
	guard.nextAimAt = now + CHASE_REAIM_INTERVAL
	local kneeDrop = targetHumanoid.HipHeight + targetRoot.Size.Y / 2 - KNEE_HEIGHT
	local fresh = interceptPoint(guard, targetRoot, velocity, kneeDrop, targetAt)
	local lawMoving = GuardService._LawMoving(guard, targetRoot)
	-- Cantin 07/12 soir (Features.ChaseCloseIntercept, Guard/Close) : fantôme engagé (`charging`), voleur arrêté compris :
	-- le vrai vigile vise la place où le fantôme sera (pas d'arrêt StandOff studs avant un voleur à l'arrêt : c'est le
	-- fantôme qui s'arrête au contact, et le vrai vigile le rejoint).
	local intercept: any = if targetAt then (GuardService :: any)._InterceptOn(guard) else nil
	local charging: boolean = (GuardService :: any)._Charging(intercept, guard)
	local meet: Vector3? = nil
	if targetAt and (lawMoving or charging) then
		-- Cantin 07/12 (Features.ChaseIntercept, Guard/Intercept) : interception en cours (voleur qui revient vers lui) : le
		-- point de rendez-vous, devant lui, au lieu de la position estimée (elle passait derrière lui avant le croisement
		-- et _LawAim visait encore au-delà : il se retournait). nil (coupé, hors interception, zone safe, mur) : comme avant.
		if intercept then
			local estimate = fresh
			meet = intercept.Aim(guard, targetAt, targetRoot, targetHumanoid, function(): Vector3
				return GuardService._LawAim(guard, targetRoot, targetHumanoid, estimate, kneeDrop) -- la visée d'avant (relevé)
			end, isInSafeZone, clearLine)
		end
		if meet then
			fresh = meet
		elseif lawMoving then
			-- a487 (Chase.V3.AimLeadSeconds) : voleur qui avance : il vise au-delà de lui, sur la même droite (sinon son
			-- Humanoid arrive au point visé entre deux visées et freine : un vigile plus rapide n'attrapait jamais).
			-- Cantin 08/12 (Features.ChaseCloseSmooth) : un petit écart du voleur ne fait plus sauter ce point d'un côté à l'autre
			-- (_SmoothAim ; nil coupé : la visée d'avant, exactement).
			fresh = GuardService._SmoothAim(guard, targetRoot, targetHumanoid, fresh, kneeDrop, now) or GuardService._LawAim(guard, targetRoot, targetHumanoid, fresh, kneeDrop)
		end
	end
	if GuardService._Sidestep then
		-- f70c3b (T-217) : un poteau fin sur un de ses flancs : d'abord à côté de lui.
		fresh = GuardService._Sidestep.Aim(guard.root.Position, fresh, 0.75 * guard.agentRadius, guard.rootHeight - KNEE_HEIGHT, rayParams, isInSafeZone)
	end
	if GuardService._ClientView and targetAt and not lawMoving and not (charging and meet ~= nil) then
		-- a416 (Chase.ClientView) : il traverse le joueur ; droit sur un voleur à l'arrêt, il s'arrête StandOff studs avant.
		-- a443 : pas en poursuite V3 sur un voleur qui avance encore (voir chaseStep).
		fresh = GuardService._ClientView.StandOff(guard.root, targetRoot, fresh, targetAt)
	end
	local nav: any = GuardService._NavOn()
	if nav and not nav.Clear(guard, fresh) then
		-- Cantin 06/12 (GuardNavV2) : le point visé (au-delà du voleur, à côté d'un poteau) n'a pas la place pour son corps :
		-- droit sur le voleur, dont le passage vient d'être vérifié (chaseStep, Nav.Gate). Fantôme engagé : sa position
		-- reçue (Guard/Close.Goal), pas sa position estimée en ligne droite.
		fresh = if charging then intercept.Goal(guard, targetAt or targetRoot.Position, targetRoot) else (targetAt or targetRoot.Position)
	end
	if aim == nil or reached or flat(fresh - aim).Magnitude >= AIM_MIN_CHANGE or now >= (guard.chaseAimAt or 0) + AIM_REFRESH then
		guard.chaseAim = fresh
		guard.chaseAimAt = now
		moveTo(guard, fresh)
	end
end

-- Derrière un obstacle (L-091 point 1) : un chemin vers `goal` (le point d'interception vu de la cible,
-- sinon la cible), calculé seulement s'il n'en a pas, s'il est au bout, ou si `goal` s'est éloigné de
-- PATH_GOAL_DRIFT studs du but du chemin ; au plus un
-- calcul toutes les Balance.Guard.PathRecomputeInterval s. En attendant le premier, il court au
-- dernier endroit où il l'a vue (il le voyait : en ligne droite), jamais droit dans le mur.
local function chaseBehindObstacle(guard: Guard, goal: Vector3, now: number)
	local waypoints = guard.waypoints
	local pathGoal = guard.pathGoal
	-- Cantin 06/12 (GuardNavV2, Guard/Nav) : en détour (le retour en ligne droite passera par Nav.Gate) ; recalcul aussi
	-- après une marche sur place (depuis sa position réelle) ; un calcul raté garde le tronçon connu (computePath) et le
	-- suivant attend Nav.FailRetry s ; sans chemin, pas de course droit dans le meuble (followPath → _NavMove).
	local nav: any = GuardService._NavOn()
	if nav then
		nav.SetDetour(guard)
		local level = math.abs(goal.Y - (guard.root.Position.Y - guard.rootHeight)) <= guard.rootHeight
		if level and not nav.Forced(guard, now) and nav.Clear(guard, goal) then
			-- Caché par ce que son corps traverse (rideau et porte avec GuardThroughShutter) : tout droit, sans chemin
			-- (PathfindingService, lui, voit toujours le rideau comme un mur et ferait le tour par la porte). Seulement un
			-- voleur à son étage (`level`) : perché ou en hauteur, le chemin décide.
			guard.waypoints = nil
			nav.ShowPath(guard, nil)
			moveTo(guard, goal)
			return
		end
	end
	local stale = waypoints == nil
		or pathGoal == nil
		or guard.waypointIndex > #waypoints
		or flat(goal - pathGoal).Magnitude > PATH_GOAL_DRIFT
		or (nav ~= nil and nav.WantsRepath(guard))
	if stale and now >= guard.nextPathAt and not guard.computing then
		guard.nextPathAt = now + Balance.Guard.PathRecomputeInterval
		computePath(guard, goal)
	end
	local lastSeen = guard.lastSeen
	if guard.waypoints == nil and lastSeen then
		local from = guard.root.Position
		if flat(lastSeen - from).Magnitude > WAYPOINT_REACHED and (if nav then nav.Clear(guard, lastSeen) else clearLine(from, lastSeen)) then
			moveTo(guard, lastSeen)
			return
		end
		guard.lastSeen = nil -- atteint ou caché : le chemin prend le relais
	end
	followPath(guard, goal, true)
end

-- a249 (Chase.StuckCatch ; Play de fusion68, Supérette : voleur coincé contre un rayon jamais attrapé, le vigile à
-- 2,2 studs, Shelf_A_EndA coupant chaque rayon de CatchReach.CanTouch) : la cible n'a pas bougé de Chase.StuckMoveMax
-- studs à l'horizontale (sa position sur le serveur, jamais une vitesse voulue) depuis Chase.StuckCatchTime s.
-- Suivi à chaque pas de poursuite ; remis à zéro au départ de chaque poursuite (startChase). Une cible qui n'avance plus
-- est aussi approchée comme une cible arrêtée (approachCap), même si sa vitesse se lit encore non nulle.
-- a249b (banc a146 : « jamais à travers un mur ni un plancher ») : attrapable sans ligne de vue seulement si le vigile
-- non plus n'a pas bougé de Chase.StuckMoveMax studs depuis Chase.StuckCatchTime s (un vigile qui passe derrière le
-- mur ou en fait le tour bouge), à portée (CatchReach.InRange), au même étage (Chase.StuckHeightMax) et si la ligne
-- entre eux ne traverse pas plus de Chase.StuckWallMax studs de pièces qui bloquent (du premier obstacle vu du vigile
-- au premier vu de la cible : un panneau de rayon, son épaisseur ; un mur double, tout l'écart). Une seule fonction :
-- GuardService est à la limite des 200 variables locales d'un bloc Luau.
local function stuckCatchable(guard: Guard, targetRoot: BasePart, catchDistance: number, now: number): boolean
	local moveMax = if isPositiveNumber(Chase.StuckMoveMax) then Chase.StuckMoveMax else 0
	local wait = math.max(Chase.StuckCatchTime, 0)
	local to = targetRoot.Position
	local from = guard.root.Position
	local still = false
	local anchor, since = guard.stuckFrom, guard.stuckSince
	if anchor == nil or since == nil or flat(to - anchor).Magnitude > moveMax then
		guard.stuckFrom, guard.stuckSince = to, now
	else
		still = now - since >= wait
	end
	guard.standingStill = still
	if not still and flat(targetRoot.AssemblyLinearVelocity).Magnitude >= 0.5 then
		guard.seenStill = nil -- il repart
	end
	-- Le vigile est-il bloqué ? `moved` : ce qu'il a parcouru sur les `elapsed` dernières s (au moins StuckCatchTime).
	local moved, elapsed = math.huge, 0
	anchor, since = guard.blockedFrom, guard.blockedSince
	local share = Chase.StuckProgressShare
	if isPositiveNumber(share) then
		-- a250 (Play de fusion68 : un vigile qui marchait encore à 3 studs/s passait pour bloqué) : fenêtre glissante
		-- sur les dernières Chase.StuckCatchTime s, une position par pas.
		local trail = guard.blockedTrail or {}
		guard.blockedTrail = trail
		table.insert(trail, { at = now, position = from })
		while #trail >= 2 and trail[2].at <= now - wait do
			table.remove(trail, 1)
		end
		local oldest = trail[1]
		if now - oldest.at >= wait then
			moved, elapsed = flat(from - oldest.position).Magnitude, now - oldest.at
		end
	elseif anchor == nil or since == nil or flat(from - anchor).Magnitude > moveMax then
		guard.blockedFrom, guard.blockedSince = from, now
	elseif now - since >= wait then
		moved = 0
	end
	if not (still and moved <= moveMax and CatchReach.InRange(from, to, catchDistance) and math.abs(to.Y - from.Y) <= Chase.StuckHeightMax) then
		return false
	end
	local direction = to - from
	local length = direction.Magnitude
	local forward = if length >= 1e-3 then Workspace:Raycast(from, direction, rayParams) else nil
	if forward == nil then
		-- a250b (Play de fusion69 : les cas 2 et 3 tirent en sens contraire) : en terrain ouvert, bloqué seulement s'il a
		-- parcouru au plus Chase.StuckProgressShare de ce que sa marche (au moins ApproachMinClosing) lui ferait
		-- parcourir (il avance encore librement vers le voleur : pas de capture « coincé ») ; derrière un panneau de
		-- rayon (plus bas), StuckMoveMax studs en StuckCatchTime s suffisent : il longe le rayon, la règle de fusion68
		-- (capture 0,02 s après les 4 studs).
		return not isPositiveNumber(share) or moved <= share * math.max(guard.humanoid.WalkSpeed, Chase.ApproachMinClosing) * elapsed
	end
	local backward = Workspace:Raycast(to, -direction, rayParams)
	if backward == nil or (backward.Position - forward.Position):Dot(direction / length) > Chase.StuckWallMax then
		return false
	end
	-- a250 (Play de fusion68, Confiserie : attrapé à travers la porte vitrée DoorGlass_L, 0,3 stud) : le panneau mince
	-- doit être un rayon des deux côtés (la pièce touchée ou un de ses parents a un nom qui commence par
	-- Chase.StuckThinPrefix) ; une porte, une vitrine, un mur, un frigo ou un comptoir reste un mur, quelle que soit
	-- son épaisseur.
	-- Chase.StuckThinPrefix = "" : tout panneau mince, la règle d'avant.
	local prefix = Chase.StuckThinPrefix
	if #prefix == 0 then
		return true
	end
	for _, hit in { forward.Instance, backward.Instance } do
		local node: Instance? = hit
		while node ~= nil and node ~= Workspace and string.sub(node.Name, 1, #prefix) ~= prefix do
			node = node.Parent
		end
		if node == nil or node == Workspace then
			return false
		end
	end
	return true
end

-- a443 (Cantin, 24/11 : « quand tu fais un demi-tour vers le vigile, t'es censé être attrapé ») : capture au croisement de
-- la poursuite V3, quelle que soit la vitesse relative. Test balayé : seenAt est la place où ce joueur voyait le vigile
-- quand il était à la position que le serveur reçoit maintenant (Guard/ClientView.Seen) ; écart = position reçue −
-- seenAt, à plat. Entre l'écart du pas d'avant (au plus 0,25 s plus tôt) et celui-ci, en ligne droite, le point le plus
-- proche de zéro : à reach studs au plus, ils se sont croisés sur l'écran du joueur, même si aucun relevé ne tombe à
-- portée (à 165 studs/s de vitesse relative, un pas de 1/20 s fait 8 studs). Rien n'est estimé : seulement des positions
-- reçues et le relevé du vigile ; une erreur sur le retard déplace le moment du croisement, pas l'écart de côté : pas
-- de capture à distance. Même étage (CatchReach.InRange) et ligne libre (CatchReach.CanTouch) exigés. À appeler à chaque
-- pas de poursuite V3 (il garde l'écart). Le serveur l'apprend un retard après le joueur : chez lui, le client retient
-- sa marche dès le contact (Chase.V3.ContactHold, GuardViewController), pour que la capture arrive au contact.
-- Champ et non locale (limite des 200 locales).
-- Cantin 07/12 (Features.ChaseIntercept) : `side` donné (interception en cours) = portée d'épaule : le croisement se
-- mesure sur le corps du vigile, `reach` le long du mouvement relatif (de face, inchangée) et `side` en travers (sa
-- demi-largeur réelle, bras compris, plus celle du joueur ; Shared/ChaseIntercept.Touch). nil : le cercle d'avant.
GuardService._LawCross = function(guard: Guard, seenAt: Vector3, targetRoot: BasePart, reach: number, now: number, side: number?): boolean
	local offset = flat(targetRoot.Position - seenAt)
	local before, beforeAt = guard.lawCrossOffset, guard.lawCrossAt
	guard.lawCrossOffset, guard.lawCrossAt = offset, now
	if before == nil or beforeAt == nil or now - beforeAt > 0.25 or now < beforeAt then
		return false -- premier pas : le relevé seul (la règle d'avant)
	end
	if side ~= nil then
		if not GuardService._Intercept.Touch(before, offset, reach, side) or not CatchReach.InRange(seenAt, targetRoot.Position, math.huge) then
			return false
		end
		return (CatchReach.CanTouch(seenAt, targetRoot, rayParams))
	end
	local move = offset - before
	local length2 = move:Dot(move)
	if length2 <= 1e-9 then
		return false
	end
	local t = math.clamp(-before:Dot(move) / length2, 0, 1)
	if (before + move * t).Magnitude > reach or not CatchReach.InRange(seenAt, targetRoot.Position, math.huge) then
		return false
	end
	return (CatchReach.CanTouch(seenAt, targetRoot, rayParams))
end

local function chaseStep(guard: Guard, now: number)
	local player = guard.target
	if player == nil then
		giveUp(guard, "plus de cible")
		return
	end
	local targetRoot, targetHumanoid = bodyOf(player)
	if targetRoot == nil or targetHumanoid == nil then
		giveUp(guard, "plus de personnage")
		return
	end
	-- a249 (Play de fusion67 : le vigile de nuit attrape, le vigile de jour « rattrape » 1,3 s après) : un joueur
	-- immobilisé par une capture (stun), ou attrapé la nuit et pas encore renvoyé, n'est plus poursuivi.
	if Chase.OneCatchAtATime and (stunTokens[player] ~= nil or caughtAtNight[player] == true) then
		giveUp(guard, "déjà attrapé")
		return
	end
	local night = guard.kind == "Night"
	local driver = guard.driver
	if night then
		local reason = nightRefusal(player, targetRoot.Position)
		if reason then
			giveUp(guard, reason)
			return
		end
	elseif driver then
		if not driverKeeps(driver, player) then
			giveUp(guard, driver.GiveUpReason or "ne porte plus l'objet du camion")
			return
		end
	elseif guard.intruder then
		-- Cantin, 2026-11-13 : l'intrus resté sans objet à la fin du chrono n'est poursuivi que
		-- Balance.Guard.IntruderChaseTime s ; s'il prend un objet, la course passe avant tout : poursuite de
		-- porteur, sans fin (il n'est plus traité en intrus).
		if CarryService.IsCarrying(player) then
			guard.intruder = false
			guard.intruderUntil = nil
			log(`{guard.label} : l'intrus {player.Name} a pris un objet, poursuite sans fin`)
		else
			local untilAt = guard.intruderUntil
			if untilAt == nil then
				guard.intruderUntil = now + Balance.Guard.IntruderChaseTime
			elseif now >= untilAt then
				giveUp(guard, `intrus sans objet, {Balance.Guard.IntruderChaseTime} s de poursuite`)
				return
			end
		end
	elseif not CarryService.IsCarrying(player) then
		giveUp(guard, "ne porte plus d'objet")
		return
	end
	if isInSafeZone(targetRoot.Position) then
		giveUp(guard, "zone safe")
		return
	end
	if isInSafeZone(guard.root.Position) then
		giveUp(guard, "vigile poussé en zone safe")
		return
	end
	-- Audit du 2026-11-14 (a146) : distance à l'horizontale avec un écart en hauteur toléré, et la ligne de
	-- vue, ou perché sur un meuble bas, ou dans un mur (shared/CatchReach) : voler ou traverser les murs
	-- ne protège plus.
	local catchDistance = if night then Night.CatchDistance else Balance.Guard.CatchDistance
	-- a193 (T-069) : portée mesurée jusqu'à la position estimée du voleur (Chase.LagCompensation), ou au contact
	-- de sa copie sur le serveur (Chase.LagContactReach : un vigile qui bute contre elle).
	local targetAt = estimatedPosition(player, targetRoot, targetHumanoid)
	local touch, how = false, ""
	-- a416 (Chase.ClientView) : voleur que les vigiles traversent : capture seulement quand ce joueur a VU le vigile le
	-- toucher, c.-à-d. entre la position reçue du voleur et la place du vigile un retard plus tôt (son relevé, tenu
	-- par le serveur : Guard/ClientView.Seen), sans mur entre ces deux points. Une position estimée ne déclenche plus
	-- de capture, et plus de capture au contact de la copie. Sinon la règle d'a193, ci-dessous.
	local seenAt: Vector3? = if GuardService._ClientView and GuardService._ClientView.Active(targetRoot)
		then GuardService._ClientView.Seen(guard.root, player, now)
		else nil
	-- Cantin 07/12 (Features.ChaseIntercept, Guard/Intercept) : vigile de magasin en poursuite V3, voleur qui revient vers
	-- lui : la place jugée par les règles ci-dessous devient la place vue + le pas de côté vers la course du voleur (le
	-- même que fait son image chez ce joueur, GuardViewController) ; demi-tour confirmé : nouveau point visé dans cette
	-- image. Coupé : seenAt inchangé (avec le relevé [ChaseLog] : le demi-tour est seulement écrit).
	local intercept: any = if seenAt then GuardService._InterceptOn(guard) else nil
	if intercept and seenAt then
		local judged: Vector3, event: string? = intercept.Seen(guard, player, targetRoot, targetHumanoid, seenAt, now, rayParams)
		seenAt = judged
		if event == "Confirmed" then
			guard.nextSteerAt = now
			guard.nextAimAt = now
		end
	end
	-- 28/11 (Chase.ClientView.ContactReach ; Cantin : capture seulement au contact) : voleur que les vigiles traversent,
	-- portée de contact (au plus catchDistance) pour la capture « vue », le croisement V3 et l'arrêt Imminent ; la capture
	-- « coincé » et la règle d'avant gardent catchDistance (un vigile bloqué par un mur ou par le corps du voleur).
	-- ContactReach nil (Features.ChaseContactReach éteint, règle C2) : catchDistance partout, comme avant.
	local contactCfg = Chase.ClientView.ContactReach
	local contactReach = if seenAt and isPositiveNumber(contactCfg) then math.min(contactCfg :: number, catchDistance) else catchDistance
	-- Cantin 07/12 (Features.ChaseStopCatch, Guard/StopCatch) : vigile de magasin en poursuite V3 : sa vitesse horizontale
	-- relevée à chaque pas, avant tout arrêt net (l'élan avant le freinage), et l'arrêt du voleur suivi.
	local stopCatch: any = if seenAt then GuardService._StopCatchOn(guard) else nil
	if stopCatch and seenAt then
		stopCatch.Sample(guard, player, targetRoot, seenAt, contactReach, now)
	end
	if seenAt then
		-- Cantin 07/12 (Features.ChaseIntercept) : pendant une interception, un voleur arrêté contre l'épaule du vigile (retenu
		-- par son client au contact de son image, Chase.V3.ContactHold) compte lui aussi (Guard/Intercept.Held) ; sinon la
		-- portée de contact seule, comme avant.
		if CatchReach.InRange(seenAt, targetRoot.Position, contactReach) or (intercept and intercept.Held(guard, targetRoot, seenAt, contactReach)) then
			touch, how = CatchReach.CanTouch(seenAt, targetRoot, rayParams)
		end
	elseif CatchReach.InRange(guard.root.Position, targetAt, catchDistance)
		or (targetAt ~= targetRoot.Position and CatchReach.InRange(guard.root.Position, targetRoot.Position, Chase.LagContactReach))
	then
		touch, how = CatchReach.CanTouch(guard.root.Position, targetRoot, rayParams)
	end
	-- a249 (Chase.StuckCatch) : un voleur qui pousse contre un obstacle sans avancer est attrapé comme un voleur
	-- arrêté, même sans ligne de vue (le vigile de nuit garde la règle d'avant) ; a249b : seulement le vigile bloqué
	-- lui aussi, au même étage, derrière un panneau mince (jamais à travers un mur ni un plancher).
	-- a420 (Chase.ClientView.Contact) : voleur que les vigiles traversent : seulement si ce joueur a vu le vigile à portée.
	if Chase.StuckCatch == true and not night and stuckCatchable(guard, targetRoot, catchDistance, now) and not touch
		and (seenAt == nil or GuardService._ClientView.StuckSeen(seenAt, targetRoot, catchDistance))
	then
		touch, how = true, "coincé, il n'avance plus"
	end
	-- a420 (Chase.ClientView.Contact) : et quand la capture lui arrivera, ce joueur verra encore le vigile à AnnounceMax
	-- studs au plus (pas de capture au passage d'un vigile qui le traverse vite).
	-- a443 (Cantin, 24/11 : « quand tu fais un demi-tour vers le vigile, t'es censé être attrapé ») : en poursuite V3, capture
	-- aussi quand ils se sont croisés à portée depuis le pas d'avant (test balayé, GuardService._LawCross), quelle que soit
	-- leur vitesse ; et la règle Announced d'a420 (pas de capture au passage) ne s'applique plus : un voleur qui croise le
	-- vigile est attrapé. Chez lui, le client retient sa marche dès le contact (Chase.V3.ContactHold).
	local law = guard.chasePhase == "Law"
	-- Cantin 07/12 (Features.ChaseIntercept) : pendant une interception, le croisement se mesure sur le corps du vigile
	-- (portée d'épaule `side`, d'après sa taille réelle) ; hors interception ou coupé : nil, le cercle d'avant.
	local side: number? = if intercept and intercept.Active(guard) then intercept.SideReach(guard, contactReach) else nil
	if law and seenAt and GuardService._LawCross(guard, seenAt, targetRoot, contactReach, now, side) and not touch then
		touch, how = true, "croisé"
	end
	-- Cantin 07/12 (Features.ChaseStopCatch) : voleur à l'arrêt : capture dès qu'elle arrivera chez lui au moment où il
	-- verra le vigile au contact (sa place d'il y a ClientView.DisplaySeconds s à portée, sans mur), sans attendre tout le
	-- retard compensé de la règle « vue » (le vigile restait collé à lui 0,22 s + 2 × ping sans l'attraper).
	-- Cantin 07/12 soir (Features.ChaseCloseIntercept, Guard/Close) : fantôme engagé (`charging`) : c'est lui que le joueur
	-- voit, la capture à l'arrêt se décide sur lui (à un retard du contact : elle arrive au contact visible), plus sur la
	-- place du vrai vigile (qui a dépassé la position reçue quand le serveur apprend l'arrêt, et revient).
	local charging: boolean = (GuardService :: any)._Charging(intercept, guard)
	if charging then
		if not touch and intercept.StopTouch(guard, player, targetRoot, contactReach, now, rayParams) then
			touch, how = true, "à l'arrêt"
		end
	elseif stopCatch and not touch and stopCatch.Touch(guard, targetRoot, contactReach, now, rayParams) then
		touch, how = true, "à l'arrêt"
	end
	-- Relevé [ChaseLog] minimal (Cantin 07/12 soir) : une ligne par contact ou quasi-contact, écrite par Guard/ChaseLog.
	if seenAt and law then
		local chaseLog: any = GuardService._ChaseLog
		if chaseLog and chaseLog.On() then
			chaseLog.Watch(guard, player, targetRoot, seenAt, contactReach, side, (GuardService :: any)._CloseDetail(intercept, guard), rayParams, now)
		end
	end
	local announced = 0
	if touch and seenAt and not law then
		local near: boolean
		near, announced = GuardService._ClientView.Announced(guard.root, player, targetRoot, targetHumanoid, now, rayParams)
		touch = near
	end
	-- Cantin 14/12 (Features.TutorialGuardNoCatch) : joueur en tuto : distance tenue, jamais attrapé.
	if GuardService._TutoHoldStep(guard, player, targetRoot, targetHumanoid) then
		touch = false
	end
	if touch then
		if how ~= "vue" then
			log(`{guard.label} : {player.Name} attrapé ({how})`)
		end
		if intercept then
			intercept.Crossed(guard, player, how, now) -- Cantin 07/12 : relevé de l'interception en cours
		end
		if stopCatch then
			stopCatch.Caught(guard, player, how, now) -- Cantin 07/12 : relevé de l'arrêt en cours
		end
		local chaseLog: any = GuardService._ChaseLog
		if chaseLog and chaseLog.On() then
			chaseLog.Capture(guard, player, how, if seenAt then flat(targetRoot.Position - seenAt).Magnitude else -1,
				flat(targetRoot.Position - guard.root.Position).Magnitude, if stopCatch then (stopCatch.Charge(guard, now)) else nil, now)
		end
		if seenAt and chaseDebugOn() then
			-- a416 : ce que le serveur croit que le joueur voyait, à comparer à la mesure du client (recette T-1560).
			print(string.format("[ChaseDebug] %s : %s attrapé, vigile vu à %.1f studs par le joueur (retard compensé %.0f ms), à %.1f à l'annonce prévue (%s)",
				guard.model.Name, player.Name, flat(targetRoot.Position - seenAt).Magnitude, GuardService._ClientView.Lag(player) * 1000,
				announced, how)) -- a420 : distance prévue à l'annonce et règle (« vue », « coincé… »)
		end
		-- a443 (Chase.V3.Eject) : en poursuite V3, le joueur est éjecté à la capture, à l'opposé de là où il voyait le
		-- vigile ; le vigile reste où il est (il ne rejoint pas le joueur qui s'envole).
		local eject = guard.chasePhase == "Law" and Chase.V3.Eject.Enabled == true
		local from = seenAt or guard.root.Position
		if eject and flat(targetRoot.Position - from).Magnitude < 1 then
			-- Croisé de face, le vigile vu est sur lui : éjecté vers l'arrière (il regardait le vigile).
			local look = flat(targetRoot.CFrame.LookVector)
			from = targetRoot.Position + (if look.Magnitude > 1e-3 then look.Unit else Vector3.new(0, 0, 1))
		end
		guard.ejectFrom = if eject then from else nil
		if seenAt and not eject then
			GuardService._ClientView.Caught(guard.root, targetRoot, now) -- a416 : il rejoindra le joueur qui glisse (update)
		end
		if night then
			nightCatch(guard, player)
		else
			guard.catchSeen, guard.catchHow = seenAt, how -- T-677 (CatchThrowForward) : lu par catch pour la projection
			catch(guard, player)
		end
		return
	end
	-- a443 (Chase.V3) : en poursuite V3, sur un voleur qui avance encore (vigile plus rapide, voleur qui ralentit), le
	-- vigile ne s'arrête ni avant la capture ni à StandOff studs : il piétinait à 4,4 à 4,7 studs à l'écran, hors de
	-- portée, 16 s durant (banc a443, « rapide »). Il garde sa vitesse jusqu'au contact ; la capture puis
	-- l'éjection viennent avant qu'il passe le joueur. Voleur arrêté : rien ne change (arrêt à StandOff studs).
	local lawMoving = GuardService._LawMoving(guard, targetRoot)
	-- Cantin 07/12 soir (Features.ChaseCloseIntercept, Guard/Close) : fantôme engagé : ni arrêt net anticipé ni tenue à
	-- StandOff studs de la position estimée (il s'arrêtait net loin du voleur, puis finissait lentement) : le vrai vigile
	-- charge vers la place où le fantôme sera, et ne s'arrête net que là, quand le fantôme est au contact (Arrive).
	if charging and intercept.Arrive(guard) then
		stop(guard)
		return
	end
	if charging then
		lawMoving = true -- pas d'Imminent ni de Brake ci-dessous
	end
	if seenAt and not lawMoving and GuardService._ClientView.Imminent(guard.root, player, targetRoot, targetHumanoid, targetAt, now, contactReach, rayParams) then
		-- a416 : capture attendue dans un instant si le voleur continue tout droit : le vigile s'arrête déjà (élan coupé
		-- par Guard/ClientView), pour que ce joueur le voie s'arrêter quand il est immobilisé, pas le dépasser.
		stop(guard)
		return
	end
	if seenAt and not lawMoving and GuardService._ClientView.Brake(guard.root, targetRoot, targetAt, rayParams) then
		-- a420 (Chase.ClientView.Contact) : à StandOff studs de là où ce joueur le verra, ou il a dépassé un voleur arrêté :
		-- il s'arrête net (élan coupé par Guard/ClientView), son image ne vient pas plus près du joueur.
		stop(guard)
		return
	end
	-- Nouvelle poursuite (vague 45) : la fin de la ruée se teste à chaque image, pas au rythme du pilotage.
	local distanceRule = guard.chasePhase ~= nil
	if distanceRule then
		distanceRuleStep(guard, player, targetAt, targetRoot, targetHumanoid, now)
	end
	-- Poursuite sans fin (Cantin, 2026-11-11) : ni temps de poursuite ni avance ne la font abandonner.
	if now < guard.nextSteerAt then
		return
	end
	guard.nextSteerAt = now + CHASE_STEER_INTERVAL
	if driver and not distanceRule then
		-- Toujours un peu plus vite que sa cible, même si elle accélère en route.
		local speed = driverSpeed(driver, targetHumanoid)
		if math.abs(speed - guard.speed) > 0.05 then
			guard.speed = speed
			setWalkSpeed(guard, speed)
		end
	end
	-- Ligne de vue à chaque pas : en vue, droit sur le point d'interception (chaseInSight) ; sinon un
	-- chemin vers ce point (vu de la cible : jamais derrière un mur ni en zone safe).
	local velocity = sampleVelocity(guard, targetRoot, targetHumanoid, now)
	if guard.chasePhase == "Rush" or guard.chasePhase == "Law" then
		-- Ruée : droit sur le voleur (vitesse visée nulle), pas sur un point devant lui, pour arriver
		-- derrière lui et non lui couper la route à 3 fois sa vitesse. a443 (Chase.V3) : toute la poursuite V3, le
		-- vigile reste derrière le voleur et coupe les virages.
		velocity = Vector3.zero
	end
	local sees = canSee(guard, targetRoot, targetHumanoid)
	if chaseDebugOn() then
		-- Diagnostic Studio (retard du vigile, 2026-11-11) : une ligne par seconde et par vigile.
		local found: ChaseTrace? = guardDebug[guard]
		if found == nil then
			local fresh: ChaseTrace = { sight = 0, path = 0, last = now, hits = {} }
			guardDebug[guard] = fresh
			found = fresh
		end
		local trace = found :: ChaseTrace
		if sees then
			trace.sight += 1
		else
			trace.path += 1
			local hit = Workspace:Raycast(guard.root.Position, targetRoot.Position - guard.root.Position, rayParams)
			if hit then
				local name = hit.Instance:GetFullName()
				trace.hits[name] = (trace.hits[name] or 0) + 1
			end
		end
		if now - trace.last >= 1 then
			trace.last = now
			local hits = {}
			for name, count in trace.hits do
				table.insert(hits, `{name} ×{count}`)
			end
			print(string.format("[ChaseDebug] %s : distance %.1f, joueur %.1f studs/s (WalkSpeed %.0f), vigile WalkSpeed %.0f, estimée à %.1f (retard %.0f ms), en vue %d, au chemin %d%s",
				guard.model.Name, (targetRoot.Position - guard.root.Position).Magnitude, flat(targetRoot.AssemblyLinearVelocity).Magnitude,
				targetHumanoid.WalkSpeed, guard.humanoid.WalkSpeed, flat(targetAt - guard.root.Position).Magnitude,
				(if seenAt then GuardService._ClientView.Lag(player) else lagSeconds(player)) * 1000, -- a416 : le retard de la règle suivie
				trace.sight, trace.path,
				if #hits > 0 then " ; vue bloquée par " .. table.concat(hits, ", ") else ""))
			if guard.chasePhase ~= nil then
				-- a249 : phase, distance prévue et parts de la vitesse (règle de distance).
				print(string.format("[ChaseDebug] %s : phase %s%s, prévue %.1f, marche %.1f, rapprochement %.2f, depuis l'apparition %.1f s",
					guard.model.Name, guard.chasePhase, if springReturn(guard) then " (retour doux)" else "",
					guard.holdTarget or Chase.HoldDistance, targetHumanoid.WalkSpeed, closingSpeed(guard, player), now - guard.spawnedAt))
			end
			trace.sight, trace.path, trace.hits = 0, 0, {}
		end
	end
	if sees then
		-- Cantin 06/12 (GuardNavV2, Guard/Nav) : le voir ne suffit plus, son corps doit passer jusqu'au voleur (sa largeur) ;
		-- après un détour, ligne droite seulement si le passage reste dégagé Nav.ClearHold s ; pas juste après une marche
		-- sur place (Forced). Sinon le détour continue. Coupé : en vue = droit sur lui, comme avant.
		local nav: any = GuardService._NavOn()
		-- Cantin 07/12 soir (Guard/Close.Goal) : fantôme engagé, le passage du corps se teste vers la position reçue du
		-- voleur, pas vers sa position estimée en ligne droite (dehors de sa courbe quand il tourne).
		local passTo = if charging then intercept.Goal(guard, targetAt, targetRoot) else targetAt
		if nav == nil or nav.Gate(guard, not nav.Forced(guard, now) and nav.Clear(guard, passTo), now) then
			chaseInSight(guard, targetRoot, targetHumanoid, velocity, now, targetAt)
			return
		end
		-- Cantin 07/12 (Features.ChaseStopCatch) : voleur à l'arrêt du même côté que lui (il le voit), tout près : il finit
		-- son approche tout droit, même si toute sa largeur ne passe pas (il attendait un chemin, arrêté trop loin pour la
		-- capture) ; pas juste après une marche sur place (Nav.Forced : le chemin d'abord). Séparés par un meuble (il ne
		-- le voit pas) : le contournement de GuardNavV2, plus bas, inchangé.
		if stopCatch and not nav.Forced(guard, now) and stopCatch.Direct(guard, targetAt, now) then
			chaseInSight(guard, targetRoot, targetHumanoid, velocity, now, targetAt)
			return
		end
		guard.lastSeen = targetRoot.Position
	end
	guard.chaseAim = nil
	chaseBehindObstacle(guard, interceptPoint(guard, targetRoot, velocity, nil, targetAt), now)
end

-- Colis tombé au sol (6.2) : le vigile court vers l'endroit du coup et attend à côté qu'on le
-- ramasse (retarget) ou qu'il reparte vers son rayon (giveUp). Aucune capture ici.
local function followStep(guard: Guard, now: number)
	if now >= guard.stateEndsAt then
		giveUp(guard, `{Bat.DroppedLifetime + FOLLOW_MARGIN} s sans nouvelles de l'objet au sol`)
		return
	end
	if isInSafeZone(guard.root.Position) then
		giveUp(guard, "vigile poussé en zone safe")
		return
	end
	if now < guard.nextSteerAt then
		return
	end
	guard.nextSteerAt = now + STEER_INTERVAL
	local goal = guard.followPosition
	if flat(goal - guard.root.Position).Magnitude <= FOLLOW_STOP_DISTANCE then
		stop(guard)
		guard.anims:Stop("Run") -- Idle joue toujours en fond
		guard.waypoints = nil
		return
	end
	playGait(guard, "Run")
	local nav: any = GuardService._NavOn() -- Cantin 06/12 (GuardNavV2) : même règle de passage du corps
	if (if nav then nav.Clear(guard, goal) else clearLine(guard.root.Position, goal)) then
		guard.waypoints = nil
		moveTo(guard, goal)
		return
	end
	if now >= guard.nextPathAt and not guard.computing then
		guard.nextPathAt = now + Balance.Guard.PathRecomputeInterval
		computePath(guard, goal)
	end
	followPath(guard, goal)
end

-- Ronde de nuit ----------------------------------------------------------------------------

local function startPatrol(guard: Guard, now: number)
	setState(guard, "Patrol")
	-- a518 (L-438) : la ronde de jour, dans le magasin, à DayPatrol.Speed.
	setWalkSpeed(guard, if guard.kind == "Day" and GuardService._DayPatrol then GuardService._DayPatrol.Speed() else Night.PatrolSpeed)
	guard.pauseUntil = 0
	guard.progressPos = guard.root.Position
	guard.progressAt = now
	guard.patrolStepAt = now
	guard.nextSteerAt = now
	guard.nextPathAt = now
	if GuardService._Nav then
		GuardService._Nav.Begin(guard, "Patrol", now) -- Cantin 06/12 : relevé [GuardNav] par tour de ronde
	end
	guard.anims:Stop("Run")
	guard.anims:Stop("Tired")
	-- Cantin 09/12 (Features.NightRoutes) : un poste loin de son point y marche aussi (Walk coupée à l'arrivée).
	if #guard.patrol > 1 or (guard.route ~= nil and #guard.patrol == 1 and flat(guard.patrol[1] - guard.root.Position).Magnitude > ARRIVE_DISTANCE) then
		playGait(guard, "Walk")
	else
		guard.anims:Stop("Walk")
	end
end

-- Point suivant de l'aller-retour ; le calcul de chemin en cours est périmé.
local function nextPatrolPoint(guard: Guard, now: number)
	local count = #guard.patrol
	-- Cantin 09/12 (Features.NightRoutes) : route « Loop » d'un vigile de nuit, en boucle aussi.
	if count > 1 and (guard.kind == "Day" or (guard.route ~= nil and guard.route.mode == "Loop")) then
		guard.patrolIndex = guard.patrolIndex % count + 1 -- a518 (L-438) : le tour du magasin, en boucle
	elseif count > 1 then
		local index = guard.patrolIndex + guard.patrolStep
		if index < 1 or index > count then
			guard.patrolStep = -guard.patrolStep
			index = guard.patrolIndex + guard.patrolStep
		end
		guard.patrolIndex = index
	end
	if GuardService._Nav and count > 1 and guard.patrolIndex == 1 then
		-- Cantin 06/12 : relevé [GuardNav] : un tour de ronde fini (jour : la boucle ; nuit : l'aller-retour), le suivant.
		GuardService._Nav.Finish(guard, "Patrol", now)
		GuardService._Nav.Begin(guard, "Patrol", now)
	end
	guard.pathToken += 1
	guard.waypoints = nil
	guard.progressPos = guard.root.Position
	guard.progressAt = now
	guard.nextPathAt = now
end

local function patrolStep(guard: Guard, now: number)
	local count = #guard.patrol
	if count == 0 then
		return
	end
	-- a173 (2026-11-15, Play de fusion48) : le serveur gèle 1 à 8 s à la tombée de la nuit ; ce temps sans
	-- image ne compte pas comme une ronde sans progrès (sinon les 12 vigiles se disent « bloqués » ensemble).
	local lastStep = guard.patrolStepAt
	guard.patrolStepAt = now
	if lastStep and now - lastStep > PATROL_LONG_FRAME then
		guard.progressAt += now - lastStep
	end
	-- Cantin (06/12, Features.GuardNoticeTrot, Guard/Notice) : il s'est tourné vers un joueur vu dans sa lampe et le suit
	-- au petit trot ; la ronde attend.
	local noticeStep: any = GuardService._NoticeStep
	if guard.kind == "Day" and noticeStep ~= nil then
		local okStep, handled = GuardService._Guarded("Guard/Notice (pas)", noticeStep, guard, now, if lastStep then math.clamp(now - lastStep, 0, STEER_INTERVAL) else 0)
		if not okStep then
			GuardService._Notices[guard.model] = nil -- erreur : repérage oublié, la ronde continue
		elseif handled == true then
			return
		end
	end
	-- Cantin (05/12, Features.GuardInspect) : il va voir le dernier endroit aperçu, ou regarde ; la ronde attend.
	local inspectStep: any = GuardService._InspectStep
	if guard.kind == "Day" and inspectStep ~= nil and (inspectStep :: any)(guard, now) == true then
		return
	end
	local position = guard.root.Position
	-- 06/12 (Features.GuardPatrolSmooth, Guard/PatrolSmooth) : vigile de jour seulement ; coupé : nil, la ronde d'avant.
	local smoothModule: any = GuardService._PatrolSmooth
	local smooth: any = if guard.kind == "Day" and smoothModule ~= nil and smoothModule.On() then smoothModule else nil
	if guard.pauseUntil > 0 then
		if now >= guard.pauseUntil then
			guard.pauseUntil = 0
			guard.patrolLook = nil
			nextPatrolPoint(guard, now)
			playGait(guard, "Walk")
		elseif smooth then
			-- Pivot sur place : vers la vitrine, puis, les ResumeTurn dernières secondes, vers le point suivant.
			local following = guard.patrol[guard.patrolIndex % count + 1]
			-- Cantin 17/12 tard (Features.GuardRoundPastGlass ; Guard/GlassMark.PastGlass) : vitrine cassée (avant ou pendant
			-- la pause), il ne pivote plus vers elle : il tourne le dos à la vitrine (vers l'intérieur), puis vers le point
			-- suivant comme avant ; aucun de ces deux pivots au plus court ne balaie la vitrine. Intacte ou refaite : la vitrine.
			local mark: any = GuardService._GlassMark
			local look = guard.patrolLook
			if look and guard.store and mark ~= nil and mark.PastGlass(guard.store) == true then
				look = -look
			end
			local toward = if following and now >= guard.pauseUntil - smooth.ResumeTurn() then flat(following - position) else look
			local dt = if lastStep then math.clamp(now - lastStep, 0, STEER_INTERVAL) else 0
			local frame = if toward then smooth.Turn(guard.root.CFrame, toward, dt) else nil
			if frame then
				guard.root.CFrame = frame
			end
		elseif guard.routeLook and GuardService._NightRoutes then
			-- Cantin 09/12 (Features.NightRoutes) : balayage de la lampe autour du cap du point ; le cône suit le LookVector.
			local dt = if lastStep then math.clamp(now - lastStep, 0, STEER_INTERVAL) else 0
			guard.root.CFrame = GuardService._NightRoutes.SweepFrame(guard.root.CFrame, guard.routeLook, now - (guard.routeSweepAt or now), dt)
		end
		return
	end
	local goal = guard.patrol[guard.patrolIndex]
	local day = if guard.kind == "Day" then GuardService._DayPatrol else nil
	-- a529 (L-494, Play du lot 3 : les 12 vigiles de jour « bloqués sur leur ronde » toutes les ~10 s) : le jour,
	-- arrivée à l'échelle du vigile (ARRIVE_DISTANCE × son échelle, 4,5 studs à 1,5 : collé au rayon, son centre
	-- restait à plus de 3 studs du point), et un vigile arrêté près du point (arrivée + son rayon d'agent) y est arrivé.
	local arriveDistance = if day then ARRIVE_DISTANCE * math.max(guard.scale, 1) else ARRIVE_DISTANCE
	local distance = flat(goal - position).Magnitude
	local stuck = (position - guard.progressPos).Magnitude < 1 and now - guard.progressAt >= RETURN_STUCK_TIME
	if distance <= arriveDistance or (day and stuck and distance <= arriveDistance + guard.agentRadius) then
		if smooth and count > 1 and not smooth.PauseHere(guard.patrolPassed or 0) then
			-- 06/12 (GuardPatrolSmooth) : point passé sans s'arrêter, le suivant visé tout de suite, Walk continue.
			guard.patrolPassed = (guard.patrolPassed or 0) + 1
			nextPatrolPoint(guard, now)
			guard.nextSteerAt = now
			return
		end
		guard.patrolPassed = 0
		stop(guard)
		local route: any = guard.route
		if count > 1 or route then
			-- Cantin 09/12 (Features.NightRoutes) : vigile de route, pause du point (2 à 3 s, poste : sans fin) et balayage.
			guard.pauseUntil = now + (if day then day.Pause() elseif route then GuardService._NightRoutes.Pause(route, guard.patrolIndex) else Night.PatrolPause)
			if route then
				local fixed = GuardService._NightRoutes.LookAt(route, guard.patrolIndex)
				local facing = flat(guard.root.CFrame.LookVector)
				guard.routeLook = fixed or (if facing.Magnitude > 1e-3 then facing.Unit else nil)
				guard.routeSweepAt = now
			end
			guard.anims:Stop("Walk")
			local store = guard.store
			local look = if day and store then day.LookPoint(store, position) else nil
			-- Cantin 17/12 tard (Features.GuardRoundPastGlass ; Guard/GlassMark.PastGlass) : vitrine cassée, plus de pas vers
			-- elle à la pause (ronde d'avant GuardPatrolSmooth) ; ronde fluide : le pivot de la pause s'en charge, plus haut.
			local mark: any = GuardService._GlassMark
			if look and not smooth and store and mark ~= nil and mark.PastGlass(store) == true then
				look = nil
			end
			if smooth then
				guard.patrolLook = if look then flat(look - position) else nil -- 06/12 : pivot sur place, sans pas glissé
			elseif look then
				moveTo(guard, look) -- a518 (L-438) : un petit pas vers la vitrine, pour s'y tourner pendant la pause
			end
		end
		return
	end
	if (position - guard.progressPos).Magnitude >= 1 then
		guard.progressPos = position
		guard.progressAt = now
	elseif stuck and day then
		-- a529 (L-494) : point injoignable, dit une seule fois par vigile et par point, et retiré de sa ronde (s'il
		-- en reste au moins 2 autres) ; l'index visé reste, nextPatrolPoint passe au point qui suivait.
		local key = `{math.round(goal.X)},{math.round(goal.Z)}`
		local blocked = guard.patrolBlocked or {}
		guard.patrolBlocked = blocked
		local removed = count > 2
		if not blocked[key] then
			blocked[key] = true
			log(`{guard.label} : point de ronde ({key}) injoignable{if removed then ", retiré de sa ronde" else ", point suivant"}`)
		end
		if removed then
			table.remove(guard.patrol, guard.patrolIndex)
			guard.patrolIndex -= 1
		end
		nextPatrolPoint(guard, now)
		return
	elseif stuck then
		log(`{guard.label} : bloqué sur sa ronde, point suivant`)
		nextPatrolPoint(guard, now)
		return
	end
	if now < guard.nextSteerAt then
		return
	end
	guard.nextSteerAt = now + STEER_INTERVAL
	-- Rue dégagée (presque toujours) : tout droit, sans calcul de chemin ; sinon PathfindingService.
	local from = guard.root.Position
	local to = goal + Vector3.new(0, guard.rootHeight, 0)
	local knee = Vector3.new(0, guard.rootHeight - KNEE_HEIGHT, 0)
	-- a529 (L-494) : le jour, ses flancs aussi (0,75 × son rayon d'agent, comme farthestReachable) : le vigile à
	-- l'échelle 1,5 ne coupe plus le coin d'un rayon en allant tout droit, il prend le chemin.
	local side = Vector3.zero
	local offset = flat(to - from)
	if day and offset.Magnitude > 1e-3 then
		side = Vector3.new(-offset.Z, 0, offset.X).Unit * (0.75 * guard.agentRadius)
	end
	-- Cantin 06/12 (GuardNavV2, Guard/Nav) : jour et nuit, tout droit seulement si son corps passe jusqu'au point (sa
	-- largeur réelle), et pas juste après une marche sur place (le chemin d'abord).
	local nav: any = GuardService._NavOn()
	local direct = if nav then not nav.Forced(guard, now) and nav.PatrolClear(guard, goal, now)
		else clearLine(from, to) and clearLine(from - knee, to - knee)
			and (side == Vector3.zero or (clearLine(from + side, to + side) and clearLine(from - side, to - side)
				and clearLine(from + side - knee, to + side - knee) and clearLine(from - side - knee, to - side - knee)))
	if direct and guard.route and GuardService._NightRoutes and GuardService._NightRoutes.Crosses(from, to) then
		direct = false -- Cantin 09/12 (Features.NightRoutes) : jamais tout droit à travers un magasin, le chemin le contourne
	end
	if direct then
		guard.waypoints = nil
		moveTo(guard, goal)
		return
	end
	-- 06/12 (GuardPatrolSmooth) : un seul chemin par tronçon (refait seulement s'il n'y en a plus) ; GuardNavV2 aussi, et
	-- refait depuis sa position réelle après une marche sur place (WantsRepath).
	local repath = nav ~= nil and nav.WantsRepath(guard)
	if (repath or (smooth == nil and nav == nil) or guard.waypoints == nil) and now >= guard.nextPathAt and not guard.computing then
		guard.nextPathAt = now + RETURN_PATH_INTERVAL
		computePath(guard, goal)
	end
	if smooth and nav == nil and guard.waypoints == nil and guard.computing then
		return -- 06/12 : le MoveTo en cours est gardé le temps du calcul (plus de crochet tout droit vers le point)
	end
	-- 06/12 : allumé, au plus loin qu'il voit sur le chemin (farthestReachable) ; GuardNavV2 sans chemin : MoveTo en cours
	-- gardé s'il passe, sinon arrêt (followPath → _NavMove).
	followPath(guard, goal, smooth ~= nil or nav ~= nil)
end

-- Le cône de la lampe torche, à l'horizontale (Night.DetectionConeAngle autour de l'avant).
local COS_CONE = math.cos(math.rad(math.clamp(Night.DetectionConeAngle, 0, 180)))

local function inCone(guard: Guard, offset: Vector3): boolean
	local look = flat(guard.root.CFrame.LookVector)
	local direction = flat(offset)
	if look.Magnitude < 1e-3 or direction.Magnitude < 1e-3 then
		return true -- juste au-dessus ou en dessous de lui
	end
	return look.Unit:Dot(direction.Unit) >= COS_CONE
end

-- Potion d'invisibilité (GuardService.IsHiddenFromNight, voir l'en-tête) : une erreur compte pour false.
local function hiddenFromNight(player: Player): boolean
	if GuardService._Invisible and GuardService._Invisible.Hidden(player) then
		return true -- L-832 (Guard/Invisible) : invisible sans objet, pas vu (repérage de nuit, jauge, lampe)
	end
	local ok, hidden = pcall(GuardService.IsHiddenFromNight, player)
	if not ok then
		warnOnce("hook:IsHiddenFromNight", `IsHiddenFromNight : {hidden} (joueur visible)`)
		return false
	end
	return hidden == true
end

-- Le joueur le plus proche que ce vigile de nuit repère (voir l'en-tête), ou nil.
local function scan(guard: Guard): Player?
	local best: Player? = nil
	local bestDistance = math.huge
	for _, player in Players:GetPlayers() do
		if nightChasedBy[player] == nil and not caughtAtNight[player] and not RevealState.IsProtected(player)
			and not (GuardService._FilmGraceOn() and GuardService._InGrace(player)) then -- Cantin 18/12 (GuardGraceAfterFilm)
			local root, humanoid = bodyOf(player)
			if root and humanoid then
				local offset = root.Position - guard.root.Position
				local distance = offset.Magnitude
				if
					distance <= Night.DetectionRange
					and distance < bestDistance
					and inCone(guard, offset)
					and nightRefusal(player, root.Position) == nil
					and not hiddenFromNight(player)
					and canSee(guard, root, humanoid)
				then
					best, bestDistance = player, distance
				end
			end
		end
	end
	return best
end

-- Repéré : délai de réaction, puis poursuite.
local function spot(guard: Guard, player: Player, now: number)
	setState(guard, "Wait")
	stop(guard)
	guard.anims:Stop("Walk")
	guard.pauseUntil = 0
	guard.target = player
	guard.stateEndsAt = now + REACTION_DELAY
	nightChasedBy[player] = guard
	guard.model:SetAttribute(TARGET_ATTRIBUTE, player.UserId)
	pcall(function()
		guard.model:AddPersistentPlayer(player)
	end)
	refreshChaseState(player)
	local root = bodyOf(player)
	local distance = if root then (root.Position - guard.root.Position).Magnitude else 0
	log(`{guard.label} : repère {player.Name} à {Format.short(distance)} studs, {chaseSpeedText(guard, player, `poursuite à {Format.short(guard.speed)}`)}`)
end

-- Vigile de nuit : retour au point de ronde le plus proche, puis la ronde reprend (inchangé par L-077).
local function nightReturnStep(guard: Guard, now: number)
	local position = guard.root.Position
	if flat(guard.home - position).Magnitude <= ARRIVE_DISTANCE then
		startPatrol(guard, now)
		return
	end
	if now - guard.returnedAt >= RETURN_MAX_DURATION then
		startPatrol(guard, now) -- reprend la ronde d'où il est
		return
	end
	if (position - guard.progressPos).Magnitude >= 1 then
		guard.progressPos = position
		guard.progressAt = now
	elseif now - guard.progressAt >= RETURN_STUCK_TIME then
		startPatrol(guard, now)
		return
	end
	if now < guard.nextSteerAt then
		return
	end
	guard.nextSteerAt = now + STEER_INTERVAL
	if now >= guard.nextPathAt and not guard.computing then
		guard.nextPathAt = now + RETURN_PATH_INTERVAL
		computePath(guard, guard.home)
	end
	followPath(guard, guard.home)
end

-- Le vigile qui rentre voit-il son but (au sol) ? Les deux rayons de canSee (HumanoidRootPart,
-- genoux), plus deux à ses flancs (son rayon d'agent moins RETURN_SIDE_INSET, de chaque côté) :
-- tout son corps passe, pas seulement son centre (montant de vitrine, bout de rayon).
local function seesGoal(guard: Guard, goal: Vector3): boolean
	local from = guard.root.Position
	local to = Vector3.new(goal.X, goal.Y + guard.rootHeight, goal.Z)
	local knee = Vector3.new(0, guard.rootHeight - KNEE_HEIGHT, 0)
	if not (clearLine(from, to) and clearLine(from - knee, to - knee)) then
		return false
	end
	local along = flat(to - from)
	if along.Magnitude < 1e-3 then
		return true
	end
	local side = Vector3.new(-along.Z, 0, along.X).Unit * math.max(guard.agentRadius - RETURN_SIDE_INSET, 0)
	return clearLine(from + side, to + side) and clearLine(from - side, to - side)
end

-- Cantin 08/12 (Features.GuardReturnSmooth, Config/Guards.ReturnSmooth : « quand un vigile revient après nous avoir
-- attrapés dehors, sa marche saccade ») : le relevé du retour de ce vigile (vue du but, dernier maintien), ou nil coupé.
-- Cause : walkHome efface le chemin dès que le but est vu (seesGoal : rayons au centre, aux genoux et sur ses flancs) ;
-- au bord d'une porte ou d'un mur, la vue clignote d'un pas à l'autre ; au pas sans vue, le calcul du chemin est retenu
-- PathRecomputeInterval s (ou en cours) : aucun point à suivre, stop() et dayReturnStep coupe Walk ; au pas suivant il
-- repart et Walk est relancée : marche, arrêt, marche.
GuardService._ReturnSmooth = function(guard: Guard): any
	local switch = GuardService._Switch
	local cfg = (GuardService._GuardsCfg or {}).ReturnSmooth
	if switch == nil or type(cfg) ~= "table" or not switch.On("GuardReturnSmooth") or guard.kind ~= "Day" then
		return nil
	end
	local holds = GuardService._ReturnHolds
	local rec = holds[guard]
	if rec == nil then
		rec = { cfg = cfg, keeps = 0 }
		holds[guard] = rec
	end
	rec.cfg = cfg
	return rec
end
-- Sans point à suivre : chemin en calcul, ou but vu il y a KeepSeconds s au plus : il garde le MoveTo en cours (true).
GuardService._ReturnKeep = function(guard: Guard, rec: any, now: number): boolean
	local seenAt = rec.seenAt
	if not (guard.computing or (seenAt ~= nil and now - seenAt <= rec.cfg.KeepSeconds)) then
		return false
	end
	rec.keeps += 1
	if rec.loggedAt == nil or now - rec.loggedAt >= 0.5 then
		rec.loggedAt = now
		GuardService._ReturnLog(string.format("%s : vue du but perdue (%s), il garde sa marche au lieu de s'arrêter (%d fois sur ce retour)",
			guard.label, if guard.computing then "chemin en calcul" else string.format("vu il y a %.2f s", now - (seenAt or now)), rec.keeps))
	end
	return true
end

-- Un pas du retour d'un vigile de jour vers `goal` (au sol), sans jamais marcher droit dans un
-- mur : tout droit s'il voit son but (seesGoal) ; sinon le dernier chemin calculé (recalculé
-- toutes les Balance.Guard.PathRecomputeInterval s) ; sans chemin, ou au bout du chemin sans voir
-- le but, il s'arrête et attend le calcul suivant. Renvoie true s'il avance.
local function walkHome(guard: Guard, goal: Vector3, now: number): boolean
	local from = guard.root.Position
	-- Cantin 08/12 (Features.GuardReturnSmooth, Config/Guards.ReturnSmooth) : la vue du but qui clignote ne l'arrête plus.
	local smooth: any = GuardService._ReturnSmooth(guard)
	local sees = seesGoal(guard, goal)
	if smooth then
		if sees then
			smooth.seenSince = smooth.seenSince or now
			smooth.seenAt = now
			-- En chemin : il ne repasse tout droit qu'après DirectSeconds s de vue continue (sinon chemin effacé à chaque éclair).
			if guard.waypoints ~= nil and now - smooth.seenSince < smooth.cfg.DirectSeconds then
				sees = false
			end
		else
			smooth.seenSince = nil
		end
	end
	if sees then
		guard.waypoints = nil
		moveTo(guard, goal)
		return true
	end
	if now >= guard.nextPathAt and not guard.computing then
		guard.nextPathAt = now + Balance.Guard.PathRecomputeInterval
		computePath(guard, goal)
	end
	local waypoints = guard.waypoints
	if waypoints == nil then
		if smooth and GuardService._ReturnKeep(guard, smooth, now) then
			return true -- il garde sa marche vers le dernier point visé
		end
		stop(guard)
		return false
	end
	local index = guard.waypointIndex
	while index <= #waypoints and flat(waypoints[index].Position - from).Magnitude <= WAYPOINT_REACHED do
		index += 1
	end
	guard.waypointIndex = index
	if index > #waypoints then
		if smooth and GuardService._ReturnKeep(guard, smooth, now) then
			return true
		end
		stop(guard)
		return false
	end
	local waypoint = waypoints[index]
	if waypoint.Action == Enum.PathWaypointAction.Jump and (GuardService._PathAvoid == nil
		or GuardService._PathAvoid.BeforeJump(guard.humanoid, waypoints, index, guard.root.Position.Y - guard.rootHeight)) -- f70c3, f70c3b
	then
		guard.humanoid.Jump = true
	end
	moveTo(guard, waypoint.Position) -- jamais par la zone safe
	return true
end

-- Retour d'un vigile de jour (voir l'en-tête, point 5) : il s'efface en fondu à l'arrivée, ou
-- plus tôt là où il est (retour trop long, aucun chemin, bloqué devant la porte).
-- a518 (L-438, Features.GuardDayPatrol) : le vigile de jour `guard` (rentré à son GuardSpawn, ou tout juste posé) devient
-- le vigile de ronde de son magasin, s'il n'en a pas déjà un : il ne s'efface plus. Son voleur est prévenu comme s'il
-- était parti (OnGuardGone : le magasin se rouvre pour lui) et le compte de la réouverture repart (lastGoneAt). false :
-- ronde coupée, pas de magasin, ou un autre vigile y fait déjà la ronde (celui-ci s'efface, comme avant).
GuardService._ResumePatrol = function(guard: Guard, now: number): boolean
	local day = GuardService._DayPatrol
	local store = guard.store
	if day == nil or store == nil or guard.kind ~= "Day" or guard.driver ~= nil or not day.On() then
		return false
	end
	for _, other in guards do
		if other ~= guard and other.alive and other.store == store and other.state == "Patrol" then
			return false
		end
	end
	endChase(guard)
	releaseFollow(guard)
	if #guard.patrol == 0 then
		-- a529 (L-494) : points gardés à l'écart des meubles, à la largeur du vigile (sans les vigiles ni les joueurs).
		local exclude: { Instance } = { getActiveFolder() }
		for _, player in Players:GetPlayers() do
			if player.Character then
				table.insert(exclude, player.Character)
			end
		end
		guard.patrol = day.Points(store, guard.home, {
			radius = 0.75 * guard.agentRadius,
			height = guard.rootHeight, -- jusqu'à son centre : rayons et comptoirs, jamais une lampe au plafond
			exclude = exclude,
			spacing = ARRIVE_DISTANCE * math.max(guard.scale, 1) + 1, -- son arrivée de jour (patrolStep), plus 1 stud
		})
	end
	guard.patrolIndex = 1
	guard.patrolStep = 1
	guard.intruder = false
	guard.intruderUntil = nil
	guard.thrown = nil
	local owner = guard.owner
	guard.owner = nil
	startPatrol(guard, now)
	if owner then
		lastGoneAt[store] = os.clock() -- comme à son départ (StoreReadyToReopen)
		for _, listener in table.clone(goneListeners) do
			task.spawn(listener, owner, store)
		end
	end
	log(`{guard.label} : fait sa ronde dans {store.Name} ({#guard.patrol} points)`)
	return true
end

-- Cantin 10/12 (Features.GuardReturnThroughShutter ; bug 3 : « s'efface en 0.6 s (retour trop long) » sous les yeux du
-- joueur) : un joueur voit-il ce vigile ? Une ligne libre (rayons du vigile : personnages, vigiles et décor sans collision
-- ignorés) depuis la tête d'un personnage vivant jusqu'au centre du vigile, à toute distance. Le serveur ne connaît pas la
-- caméra : c'est la règle prudente (vu tant qu'un mur ne le cache pas).
-- T-677 (Cantin 10/12 soir) : une pièce invisible (Transparency ≥ 0,99, le seuil de StoreLockController) ne cache rien :
-- murs invisibles des boutiques (PlotBarrier, solides sur le serveur), rideaux transparents des zones 2 et 3… Les rayons
-- la traversent (au plus 8 pièces). `_ReturnSeenWhy` rend aussi la première pièce qui cache (relevé [T677]).
GuardService._ReturnSeenWhy = function(guard: Guard): (boolean, string)
	local to = guard.root.Position
	local why = "aucun joueur"
	for _, player in Players:GetPlayers() do
		local root, humanoid = bodyOf(player)
		if root and humanoid and humanoid.Health > 0 then
			local from = root.Position + Vector3.new(0, 1.5, 0)
			local params = RaycastParams.new()
			params.FilterType = Enum.RaycastFilterType.Exclude
			params.RespectCanCollide = true
			params.IgnoreWater = true
			local skip: { Instance } = table.clone(rayParams.FilterDescendantsInstances)
			params.FilterDescendantsInstances = skip
			local blocked: Instance? = nil
			for _ = 1, 8 do
				local hit = if (to - from).Magnitude < 1e-3 then nil else Workspace:Raycast(from, to - from, params)
				if hit == nil then
					blocked = nil
					break
				end
				blocked = hit.Instance
				if not (hit.Instance:IsA("BasePart") and (hit.Instance :: BasePart).Transparency >= 0.99) then
					break
				end
				table.insert(skip, hit.Instance)
				params.FilterDescendantsInstances = skip
			end
			if blocked == nil then
				return true, `vu par {player.Name}`
			end
			why = string.format("%s à %.0f studs, caché par %s", player.Name, (to - from).Magnitude, (blocked :: Instance):GetFullName())
		end
	end
	return false, why
end
GuardService._ReturnSeen = function(guard: Guard): boolean
	return (GuardService._ReturnSeenWhy(guard))
end

-- Cantin 10/12 (Features.GuardReturnThroughShutter) : fondu du retour d'un vigile de jour, seulement hors de vue. Vu par un
-- joueur : il n'est pas effacé (false). `walking` (retour trop long, mais il avance : banc bugs1012, vigile à 200 studs de
-- sa réserve après une longue poursuite, effacé en pleine rue au bout de 20 s) : retenu tant qu'il est vu. Sinon (bloqué,
-- sans chemin, arrivé à la porte) : retenu au plus jusqu'à 2 × RETURN_MAX_DURATION s de retour (le délai d'avant, une
-- seconde fois : jamais un vigile bloqué à vie). Coupé : le fondu tout de suite, comme avant (true).
-- T-677 (Cantin 10/12 soir, « le vigile disparaît sous mes yeux » ; relevé de sa séance : « rentre en marchant », « vue du
-- but perdue (chemin en calcul), il garde sa marche », puis 20 s plus tard « s'efface en 0.6 s (retour trop long) » sans
-- ligne « pas de fondu … un joueur le voit ») : le vigile avançait encore et les rayons de _ReturnSeen ne le voyaient pas
-- (ils s'arrêtent sur toute pièce solide, même invisible) : il s'effaçait en pleine rue. Règle (allumé) : un vigile qui
-- rentre en avançant ne s'efface plus en route avant 2 × RETURN_MAX_DURATION s de retour, vu ou pas : il rentre à pied
-- (le rideau ne l'arrête plus) et s'efface à sa réserve. Au-delà, ou bloqué, ou sans chemin : seulement hors de vue,
-- comme le 10/12 (avec les pièces invisibles ignorées par _ReturnSeen).
GuardService._ReturnFade = function(guard: Guard, now: number, reason: string, stepTo: Vector3?, walking: boolean?): boolean
	local switch = GuardService._Switch
	if switch ~= nil and guard.kind == "Day" and walking == true and now - guard.returnedAt < 2 * RETURN_MAX_DURATION
		and switch.On("GuardReturnThroughShutter")
	then
		local last = guard.returnHeldAt
		if last == nil or now - last >= 2 then
			guard.returnHeldAt = now
			log(`{guard.label} : pas de fondu ({reason}), il avance encore ; il rentre à pied`)
		end
		return false
	end
	if switch ~= nil and guard.kind == "Day" and switch.On("GuardReturnThroughShutter")
		and (walking == true or now - guard.returnedAt < 2 * RETURN_MAX_DURATION)
		and ((guard.returnSeenAt ~= nil and now - guard.returnSeenAt < 0.25) or GuardService._ReturnSeen(guard))
	then
		if guard.returnSeenAt == nil or now - guard.returnSeenAt >= 0.25 then
			guard.returnSeenAt = now -- rayons refaits au plus 4 fois par seconde (le retour trop long est vu à chaque image)
		end
		local last = guard.returnHeldAt
		if last == nil or now - last >= 2 then
			guard.returnHeldAt = now
			log(`{guard.label} : pas de fondu ({reason}), un joueur le voit ; il attend d'être hors de vue`)
		end
		return false
	end
	if IS_STUDIO and guard.kind == "Day" then
		local _, why = GuardService._ReturnSeenWhy(guard)
		GuardService._T677Log(string.format("%s : fondu du retour (%s) après %.1f s de retour, %s, %.0f studs de sa réserve ; %s",
			guard.label, reason, now - guard.returnedAt, if walking == true then "il avançait" else "arrêté",
			if typeof((guard :: any).returnGoal) == "Vector3" then flat(guard.returnGoal - guard.root.Position).Magnitude else -1, why))
	end
	startFade(guard, now, reason, stepTo)
	return true
end

local function dayReturnStep(guard: Guard, now: number)
	if GuardService._SafeReturnStep(guard, now) then
		return -- Cantin 18/12 (GuardSafeReturnFade) : poursuite finie en zone safe, WalkTime s de marche puis fondu
	end
	local position = guard.root.Position
	local atDoor = guard.returnTo == "Door"
	local arrive = if atDoor then DOOR_ARRIVE_DISTANCE else ARRIVE_DISTANCE
	if flat(guard.returnGoal - position).Magnitude <= arrive then
		if not atDoor and GuardService._ResumePatrol(guard, now) then
			return -- a518 (L-438) : il reprend sa ronde
		end
		if not GuardService._ReturnFade(guard, now, "rentré", if atDoor then guard.doorStep else nil) then
			stop(guard) -- Cantin 10/12 : vu, il attend sur place (Idle) d'être hors de vue
			guard.anims:Stop("Walk")
		end
		return
	end
	if now - guard.returnedAt >= RETURN_MAX_DURATION
		and GuardService._ReturnFade(guard, now, "retour trop long", nil, now - guard.progressAt < RETURN_STUCK_TIME)
	then
		return -- Cantin 10/12 : vu, il continue de rentrer (pas de return)
	end
	if now < guard.nextSteerAt then
		return
	end
	guard.nextSteerAt = now + STEER_INTERVAL
	if walkHome(guard, guard.returnGoal, now) then
		guard.noPathSince = 0
		playGait(guard, "Walk")
		if (position - guard.progressPos).Magnitude >= 1 then
			guard.progressPos = position
			guard.progressAt = now
		elseif now - guard.progressAt >= RETURN_STUCK_TIME then
			if atDoor or not fallBackToDoor(guard, now, "bloqué en route vers la réserve") then
				GuardService._ReturnFade(guard, now, "bloqué sur le retour", nil) -- Cantin 10/12 : seulement hors de vue
			end
		end
		return
	end
	-- Ni ligne de vue ni chemin : il attend sur place (Idle), sans pousser contre un mur.
	guard.anims:Stop("Walk")
	guard.progressPos = position
	guard.progressAt = now
	if guard.noPathSince == 0 then
		guard.noPathSince = now
	end
	if not atDoor and guard.pathFailures > 0 and fallBackToDoor(guard, now, "pas de chemin jusqu'à la réserve (passage fermé)") then
		return
	end
	if now - guard.noPathSince >= RETURN_NO_PATH_TIMEOUT then
		GuardService._ReturnFade(guard, now, "aucun chemin pour rentrer", nil) -- Cantin 10/12 : seulement hors de vue
	end
end

local function update(guard: Guard, now: number)
	if not guard.root:IsDescendantOf(Workspace) or guard.humanoid.Health <= 0 then
		despawn(guard, "sorti du jeu")
		return
	end
	-- Cantin 13/12 (Guard/Sleep, boost Sleeping Guards) : endormi, il abandonne sa poursuite et ne fait plus rien ce tour.
	if GuardService._Sleep and GuardService._Sleep.Hold(guard, now) then
		return
	end
	-- L-832 (Guard/Invisible) : sa cible est devenue invisible sans objet : il la perd et abandonne.
	if GuardService._Invisible and GuardService._Invisible.Hold(guard, now) then
		return
	end
	-- L-602 (Features.GuardAlert) : jauge et lampe du vigile de jour ; jauge pleine, il vient de partir en poursuite.
	local alertTick: any = GuardService._AlertTick
	if guard.kind == "Day" and alertTick ~= nil and (alertTick :: any)(guard, now) == true then
		return
	end
	local state = guard.state
	local night = guard.kind == "Night"
	-- Vague 62 (Features.SingleBoxReveal) : cible protégée par sa cinématique d'ouverture (attribut RevealProtected) :
	-- figé pour elle avant le départ et en poursuite (ni départ, ni pas, ni capture) ; ensuite il reprend, le temps
	-- de la pause rendu (départ, fin de poursuite de l'intrus), sa poursuite relancée.
	local frozenFor = guard.target
	if (state == "Wait" or state == "Chase") and frozenFor and RevealState.IsProtected(frozenFor) then
		if guard.revealFrozenAt == nil then
			guard.revealFrozenAt = now
			-- a250 (Play de fusion68 : il glissait encore de 4 à 5 studs sur son élan, puis revenait au point du
			-- MoveTo) : son élan à l'horizontale est coupé avant l'arrêt, il s'arrête net.
			local velocity = guard.root.AssemblyLinearVelocity
			guard.root.AssemblyLinearVelocity = Vector3.new(0, velocity.Y, 0)
			stop(guard)
			guard.anims:Stop("Run")
			guard.anims:Stop("Walk")
			log(`{guard.label} : figé, {frozenFor.Name} est dans sa cinématique d'ouverture`)
		end
		return
	end
	local frozenAt = guard.revealFrozenAt
	if frozenAt then
		guard.revealFrozenAt = nil
		guard.stuckFrom = nil -- a249 : figé dans la cinématique, ce n'est pas « coincé »
		guard.standingStill = nil
		guard.seenStill = nil
		guard.stillCap = nil
		guard.blockedFrom = nil
		guard.blockedTrail = nil
		local paused = now - frozenAt
		guard.stateEndsAt += paused
		local until_ = guard.intruderUntil
		if until_ then
			guard.intruderUntil = until_ + paused
		end
		if Chase.WaitAfterReveal then
			-- a249 (Cantin, 2026-11-17, L-235 décision 2 ; Play du 17/11 : il repartait dans l'image où la
			-- cinématique finissait) : il repart Chase.StartDelay s plus tard, sans capture avant (Wait).
			if state == "Chase" then
				setState(guard, "Wait")
				guard.stateEndsAt = now + startDelay()
			else
				guard.stateEndsAt = math.max(guard.stateEndsAt, now + startDelay())
			end
		elseif state == "Chase" then
			startChase(guard, now)
		end
		log(`{guard.label} : reprend après {math.round(paused * 10) / 10} s de cinématique`)
		return
	end
	-- Vigile de nuit : il cherche une cible pendant sa ronde et sur le chemin du retour.
	if night and (state == "Patrol" or state == "Return") and now >= guard.nextScanAt then
		guard.nextScanAt = now + STEER_INTERVAL
		local found = scan(guard)
		if found then
			spot(guard, found, now)
			return
		end
	end
	if state == "Wait" then
		local player = guard.target
		local root = if player then bodyOf(player) else nil
		if root and isInSafeZone(root.Position) then
			giveUp(guard, "zone safe, avant le départ") -- a157 : tous les genres (jour, nuit, policier, conducteur)
		elseif night then
			local reason = if player == nil or root == nil then "plus de cible" else nightRefusal(player, root.Position)
			if reason then
				giveUp(guard, `{reason}, avant le départ`)
			elseif now >= guard.stateEndsAt then
				startChase(guard, now)
			end
		elseif guard.driver then
			local driver = guard.driver :: DriverChase
			if player == nil or root == nil or not driverKeeps(driver, player) then
				giveUp(guard, if driver.GiveUpReason then `{driver.GiveUpReason}, avant le départ` else "plus d'objet du camion avant le départ")
			elseif now >= guard.stateEndsAt then
				startChase(guard, now)
			end
		elseif player == nil or root == nil or (not guard.intruder and not CarryService.IsCarrying(player)) then
			giveUp(guard, "portage fini avant le départ")
		elseif now >= guard.stateEndsAt then
			startChase(guard, now)
		end
	elseif state == "Chase" then
		chaseStep(guard, now)
	elseif state == "Follow" then
		followStep(guard, now)
	elseif state == "Catch" or state == "Tired" then
		-- Cantin 07/12 soir (Guard/Close.Settle) : capture décidée sur le fantôme de l'interception : le vrai vigile rejoint
		-- la place où le joueur a vu son vigile l'attraper (son image n'a pas à revenir vers lui), voleur projeté ou non.
		local closeSpot: Vector3?, closeSpeed: number? = nil, nil
		if state == "Catch" and GuardService._Close then
			closeSpot, closeSpeed = GuardService._Close.Settle(guard, now)
		end
		if closeSpot and closeSpeed then
			if math.abs(closeSpeed - guard.humanoid.WalkSpeed) > 0.05 then
				setWalkSpeed(guard, closeSpeed)
			end
			moveTo(guard, closeSpot)
		elseif state == "Catch" and GuardService._ClientView and guard.thrown ~= true then -- a518 : voleur projeté, rien à rejoindre
			-- a416 (Chase.ClientView) : le joueur immobilisé glisse encore sur son élan : le vigile le rejoint à
			-- SettleSpeed jusqu'à StandOff studs, pendant SettleSeconds s au plus (jamais par la zone safe).
			local to, speed = GuardService._ClientView.Settle(guard.root, now)
			if to and speed then
				if math.abs(speed - guard.humanoid.WalkSpeed) > 0.05 then
					setWalkSpeed(guard, speed)
				end
				moveTo(guard, to)
			end
		end
		if now >= guard.stateEndsAt then
			-- a114 : son objet lié a été repris pendant Catch : il repart vers le porteur au lieu de rentrer.
			local carrier = if state == "Catch" then linkedCarrier(guard) else nil
			-- a518 (L-426, CatchRagdoll.GuardReturns) : il laisse l'objet tombé et rentre ; il reste lié à l'objet (demi-tour
			-- si quelqu'un le reprend, onLinkedPickup).
			local returns = state == "Catch" and guard.kind == "Day" and guard.driver == nil
				and GuardService._CatchRagdoll ~= nil and GuardService._CatchRagdoll.GuardReturns()
			guard.thrown = nil
			if carrier then
				retargetLinked(guard, carrier)
			elseif not (state == "Catch" and not returns and followAfterCatch(guard)) then
				-- Sinon (Cantin, 2026-11-13) : l'objet tombé à la capture est au sol, il va le garder (Follow).
				releaseFollow(guard)
				startReturn(guard, now)
			end
		end
	elseif state == "Return" then
		if night then
			nightReturnStep(guard, now)
		else
			dayReturnStep(guard, now)
		end
	elseif state == "Patrol" then
		patrolStep(guard, now)
	elseif state == "Fade" then
		fadeStep(guard, now)
	end
end

local function step()
	local patrolTick = GuardService._DayPatrolTick
	if patrolTick then
		patrolTick(os.clock()) -- a518 (L-438) : vigiles de ronde posés ou retirés
	end
	local exitTick = GuardService._ExitWatchTick
	if exitTick and next(GuardService._ExitWatch) ~= nil then
		local ok, err = pcall(exitTick) -- Cantin 10/12 soir (Features.ChaseOnStoreExit) : porteurs sortis du magasin
		if not ok then
			warnOnce("exitwatch", `[GuardService] _ExitWatchTick : {err}`)
		end
	end
	if #guards == 0 and #nightGuards == 0 and #driverGuards == 0 then
		return
	end
	refreshRayFilter()
	local now = os.clock()
	for _, list in { guards, nightGuards, driverGuards } do
		for _, guard in table.clone(list) do
			if guard.alive then
				local ok, err = pcall(update :: any, guard, now)
				if ok and guard.alive and guard.wantSpeed ~= nil then
					ok, err = pcall(GuardService._StoreCapRefresh, guard) -- Cantin 09/12 (Features.StoreSpeedCap)
				end
				if not ok then
					warn(`[GuardService] {guard.label} : {err}`)
					despawn(guard, "erreur")
				elseif GuardService._Nav and guard.alive and (GuardService._Nav.On() or GuardService._Nav.StatsOn()) then
					-- Cantin 06/12 (Guard/Nav) : marche sur place (relevé ; allumé : recalcul depuis sa position réelle).
					local tracked, failure = pcall(GuardService._Nav.Track, guard, now)
					if not tracked then
						warnOnce("nav", `[GuardService] Guard/Nav.Track : {failure}`)
					end
				end
				if ok and guard.alive and GuardService._Life and guard.kind == "Day" then
					-- L-987 (Guard/Life) : lecture seule de l'état du vigile ; une erreur ne touche pas à sa marche.
					local shown, why = pcall(GuardService._Life.Tick, guard, now, GuardService._Notices[guard.model], GuardService._Inspections[guard.model], GuardService._Sleep)
					if not shown then
						warnOnce("life", `[GuardService] Guard/Life.Tick : {why}`)
					end
				end
			end
		end
	end
end

-- Apparition ------------------------------------------------------------------------------

local function chaseSpeed(player: Player, zone: number): number
	local ok, value = pcall(GuardService.GetSpeedOverride, player, zone)
	if not ok then
		warn(`[GuardService] GetSpeedOverride({player.Name}) : {value}`)
	elseif value ~= nil then
		if isPositiveNumber(value) then
			return (value :: number) * REAL_SPEED_SCALE -- vague 61 : la vitesse imposée est à l'échelle 1
		end
		warn(`[GuardService] GetSpeedOverride({player.Name}) invalide ({value}) : vitesse de la zone`)
	end
	return Zones[zone].GuardSpeed -- déjà × RealSpeedScale (Config/Zones)
end

-- Vigiles qui poursuivent pour ce magasin, ou suivent un de ses colis tombé au sol (ceux qui
-- rentrent ne comptent pas).
local function countChasing(store: Model): number
	local count = 0
	for _, guard in guards do
		local state = guard.state
		if guard.store == store and (state == "Wait" or state == "Chase" or state == "Catch" or state == "Follow") then
			count += 1
		end
	end
	return count
end

-- Vigiles de jour en jeu pour le plafond du serveur (9.7) : ceux qui s'effacent ne comptent plus.
local function countActive(): number
	local count = 0
	for _, guard in guards do
		if guard.state ~= "Fade" and guard.state ~= "Patrol" then -- a518 (L-438) : la ronde de jour ne compte pas
			count += 1
		end
	end
	return count
end

-- Au plafond du serveur : le vigile qui rentre depuis le plus longtemps s'efface (fondu).
-- Renvoie false s'il n'y en a aucun.
local function freeSlot(): boolean
	local oldest: Guard? = nil
	for _, guard in guards do
		if guard.state == "Tired" or guard.state == "Return" then
			if oldest == nil or guard.spawnedAt < oldest.spawnedAt then
				oldest = guard
			end
		end
	end
	if oldest == nil then
		return false
	end
	startFade(oldest, os.clock(), "place libérée pour un nouveau vigile", nil)
	return true
end

-- Le point d'apparition : le GuardSpawn, ou la première place libre devant lui (vers la
-- vitrine), de SPAWN_SPACING en SPAWN_SPACING, si des vigiles y sont déjà.
local function spawnSpot(store: Model): CFrame
	local base = spawnFrame(store)
	local spot = base
	for slot = 0, Balance.Guard.MaxActivePerServer do
		spot = base + base.LookVector * (SPAWN_SPACING * slot)
		local taken = false
		for _, other in guards do
			if flat(other.root.Position - spot.Position).Magnitude < SPAWN_SPACING * 0.9 then
				taken = true
				break
			end
		end
		if not taken then
			break
		end
	end
	return spot
end

-- Crée le vigile du voleur `player` dans le magasin `store`. N'attend pas.
-- a518 (L-438) : `player` nil = le vigile de ronde du magasin (hors plafonds, comme les vigiles de nuit), posé au
-- GuardSpawn en état Patrol (GuardService._DayPatrolTick). Avec la ronde allumée, un vol réveille d'abord ce vigile-là
-- (GuardService._WakePatroller) au lieu d'en faire sortir un nouveau du GuardSpawn.
local function spawnGuard(player: Player?, store: Model, zone: number, template: Model, label: string, intruder: boolean?): Guard?
	if player then
		if GuardService._Sleep and GuardService._Sleep.Blocks() then
			log(`{store.Name} : vigiles endormis (Sleeping Guards), pas de vigile pour {player.Name}`)
			return nil -- Cantin 13/12 (Guard/Sleep) : personne ne sort, ni vigile de ronde réveillé
		end
		if GuardService._Invisible and GuardService._Invisible.Hidden(player) then
			log(`{store.Name} : {player.Name} invisible sans objet (boost Invisible), pas de vigile`)
			return nil -- L-832 (Guard/Invisible) : pas vu, personne ne sort pour lui
		end
		if chasedBy[player] ~= nil then
			return nil -- un vigile par voleur (Balance.Guard.PerThief)
		end
		-- a599 (Features.SingleChaser / …Dev) : un seul vigile par magasin, toujours le même (_SingleChaser, plus bas).
		local handled, reused = GuardService._SingleChaser(player, store, zone, intruder)
		if handled then
			return reused
		end
		if countChasing(store) >= Balance.Guard.MaxPerStore then
			log(`{store.Name} : déjà {Balance.Guard.MaxPerStore} vigiles en poursuite, pas de vigile pour {player.Name}`)
			return nil
		end
		if countActive() >= Balance.Guard.MaxActivePerServer and not freeSlot() then
			log(`déjà {Balance.Guard.MaxActivePerServer} vigiles en poursuite sur le serveur (9.7), pas de vigile pour {player.Name}`)
			return nil
		end
		local woken = GuardService._WakePatroller(player, store, zone, intruder)
		if woken then
			return woken
		end
	end

	local model = template:Clone()
	-- a518 (L-437, Guard/Scale) : à la taille voulue avant tout calcul (pose, agent, rythme des pas).
	local scaled = GuardService._Scale ~= nil and GuardService._Scale.Apply(model, false)
	local humanoid, root = prepare(model, label)
	if humanoid == nil or root == nil then
		warnOnce(`bad:{label}`, `{label} : Humanoid ou HumanoidRootPart manquant, vigile non créé`)
		model:Destroy()
		return nil
	end
	local scale = scaleOf(model)
	local agent = agentFor(model)
	if scaled then
		GuardService._Scale.Agent(agent)
	end

	-- Placement : pieds sur le point d'apparition.
	local frame = if player then spawnSpot(store) else spawnFrame(store)
	local rootHeight = humanoid.HipHeight + root.Size.Y / 2
	local offset = model:GetPivot():ToObjectSpace(root.CFrame)
	model:PivotTo(frame * CFrame.new(0, rootHeight, 0) * offset:Inverse())

	model:SetAttribute(TARGET_ATTRIBUTE, if player then player.UserId else 0)
	pcall(function()
		if player then
			model.ModelStreamingMode = Enum.ModelStreamingMode.PersistentPerPlayer
			model:AddPersistentPlayer(player)
		end
	end)
	humanoid.BreakJointsOnDeath = false
	humanoid.WalkSpeed = 0
	model.Parent = getActiveFolder()
	pcall(function()
		root:SetNetworkOwner(nil)
	end)
	for _, state in DISABLED_STATES do
		humanoid:SetStateEnabled(state, false)
	end

	local animator = humanoid:FindFirstChildOfClass("Animator")
	if animator == nil then
		local created = Instance.new("Animator")
		created.Parent = humanoid
		animator = created
	end
	local now = os.clock()
	local guard: Guard = {
		model = model,
		humanoid = humanoid,
		root = root,
		rootHeight = rootHeight,
		scale = scale,
		anims = AnimPlayer.new(animator :: Animator, AnimPlayer.modelFolder(model), Animations.Guard, ANIM_LABEL),
		kind = "Day",
		label = `vigile de {store.Name}`,
		store = store,
		home = frame.Position,
		zone = zone,
		speed = if player then chaseSpeed(player, zone) else Zones[zone].GuardSpeed,
		target = player,
		state = "Wait",
		spawnedAt = now,
		owner = player,
		intruder = intruder == true,
		nextAimAt = now,
		patrol = {},
		patrolIndex = 1,
		patrolStep = 1,
		pauseUntil = 0,
		onKnock = nil,
		nextScanAt = 0,
		stateEndsAt = now + startDelay(), -- a249 : Chase.StartDelay (vigile du magasin)
		returnedAt = now,
		nextSteerAt = now,
		nextPathAt = now,
		path = PathfindingService:CreatePath(agent),
		pathToken = 0,
		computing = false,
		waypoints = nil,
		waypointIndex = 2,
		progressPos = root.Position,
		progressAt = now,
		knockTarget = nil,
		followPayload = nil,
		followPosition = Vector3.zero,
		agentRadius = agent.AgentRadius,
		pathFailures = 0,
		returnTo = "Reserve",
		returnGoal = frame.Position,
		doorSpot = nil,
		doorStep = nil,
		noPathSince = 0,
		fadeStartedAt = 0,
		fadeReason = "",
		fadeParts = {},
		fadeDecals = {},
		connections = {},
		alive = true,
	}
	table.insert(guard.connections, humanoid.Died:Connect(function()
		despawn(guard, "mort")
	end))
	for _, entry in MarkerSounds.Guard do
		guard.anims:OnMarker(entry.Anim, entry.Marker, function()
			GuardService._MarkerSound(entry.Sound, guard.root)
		end)
	end
	guard.anims:OnMarker("Catch", CATCH_MARKER, function()
		releaseKnockback(guard)
	end)
	guard.anims:Play("Idle")

	table.insert(guards, guard)
	if player == nil then
		-- a518 (L-438) : le vigile de ronde, posé au GuardSpawn, part tout de suite sur sa ronde.
		if not GuardService._ResumePatrol(guard, now) then
			despawn(guard, "ronde de jour inutile")
			return nil
		end
		-- Cantin 06/12 (Guard/Nav) : la demi-largeur du corps des rayons de passage, à lire avec l'agent.
		log(`vigile de ronde ({label}) posé dans {store.Name}, zone {zone}, {sizeText(scale, agent)}{if GuardService._Nav then `, corps ±{Format.short((GuardService._Nav :: any).HalfWidth(guard))}` else ""}`)
		return guard
	end
	chasedBy[player] = guard
	refreshChaseState(player)
	log(
		`vigile ({label}) lancé sur {player.Name} depuis {store.Name}, zone {zone}, {chaseSpeedText(guard, player, `vitesse {Format.short(guard.speed)}`)}, {sizeText(scale, agent)} ({#guards} en jeu)`
	)
	return guard
end

-- a518 (L-438, Features.GuardDayPatrol) : le vigile de ronde de `store` part pour le voleur `player` (Wait, puis Chase,
-- comme un vigile qui vient d'apparaître au GuardSpawn ; mêmes plafonds, vérifiés avant par spawnGuard). nil : ronde
-- coupée ou aucun vigile en ronde dans ce magasin (un nouveau sort du GuardSpawn, comme avant).
GuardService._WakePatroller = function(player: Player, store: Model, zone: number, intruder: boolean?): Guard?
	local day = GuardService._DayPatrol
	if day == nil or not day.On() then
		return nil
	end
	local guard: Guard? = nil
	for _, other in guards do
		if other.alive and other.store == store and other.state == "Patrol" and other.kind == "Day" then
			guard = other
			break
		end
	end
	if guard == nil then
		return nil
	end
	local woken = guard :: Guard
	local now = os.clock()
	woken.target = player
	woken.owner = player
	woken.intruder = intruder == true
	woken.intruderUntil = nil
	woken.zone = zone
	woken.speed = chaseSpeed(player, zone)
	woken.spawnedAt = now
	woken.pauseUntil = 0
	chasedBy[player] = woken
	woken.model:SetAttribute(TARGET_ATTRIBUTE, player.UserId)
	pcall(function()
		woken.model.ModelStreamingMode = Enum.ModelStreamingMode.PersistentPerPlayer
		woken.model:AddPersistentPlayer(player)
	end)
	setState(woken, "Wait")
	stop(woken)
	woken.anims:Stop("Walk")
	woken.anims:Stop("Run")
	woken.anims:Stop("Tired")
	setWalkSpeed(woken, 0)
	woken.stateEndsAt = now + startDelay() -- a249 : Chase.StartDelay, comme à l'apparition
	refreshChaseState(player)
	log(`{woken.label} : quitte sa ronde, poursuit {player.Name} (vitesse {Format.short(woken.speed)})`)
	return woken
end

-- a518 (L-438) : un vigile de ronde dans chaque magasin PNJ de la map qui n'a aucun vigile de jour en jeu (ronde
-- allumée), toutes les DayPatrol.CheckInterval s ; ronde coupée : ceux qui font la ronde s'effacent. Appelé par step.
-- Bloc do : ses deux locales ne comptent pas dans la limite des 200 locales de ce fichier.
do
local patrolSpawning: { [Model]: boolean } = {}
local nextPatrolCheck = 0
GuardService._DayPatrolTick = function(now: number)
	local day = GuardService._DayPatrol
	if day == nil or now < nextPatrolCheck then
		return
	end
	nextPatrolCheck = now + day.CheckInterval()
	if not day.On() then
		for _, guard in table.clone(guards) do
			if guard.alive and guard.state == "Patrol" then
				startFade(guard, now, "ronde de jour coupée", nil)
			end
		end
		return
	end
	for _, inst in CollectionService:GetTagged(STORE_TAG) do
		if not inst:IsA("Model") or not inMap(inst) or patrolSpawning[inst :: Model] then
			continue
		end
		local store = inst :: Model
		local zone = store:GetAttribute(ZONE_ATTRIBUTE)
		if type(zone) ~= "number" or Zones[zone] == nil or Find.path(store, GUARD_SPAWN) == nil then
			continue
		end
		local present = false
		for _, guard in guards do
			if guard.alive and guard.store == store and guard.state ~= "Fade" then
				present = true
				break
			end
		end
		if present then
			continue
		end
		patrolSpawning[store] = true
		-- Hors de l'image : le rig de remplacement peut demander d'attendre.
		task.spawn(function()
			local ok, err = pcall(function()
				local template = GuardService._StoreTemplate(store, zone)
				if template and not isUsable(template) then
					template = nil
				end
				local label = if template then template:GetFullName() else FALLBACK_NAME
				template = template or getFallback()
				if template and day.On() then
					spawnGuard(nil, store, zone, template, label)
				end
			end)
			patrolSpawning[store] = nil
			if not ok then
				warn(`[GuardService] vigile de ronde de {store.Name} non créé : {err}`)
			end
		end)
	end
end
end

-- Vigiles de nuit : apparition ---------------------------------------------------------------

-- Position d'un point de ronde : une pièce, un Attachment ou un modèle.
local function pointPosition(instance: Instance): Vector3?
	if instance:IsA("BasePart") then
		return (instance :: BasePart).Position
	elseif instance:IsA("Attachment") then
		return (instance :: Attachment).WorldPosition
	elseif instance:IsA("PVInstance") then
		return (instance :: PVInstance):GetPivot().Position
	end
	return nil
end

-- Points de ronde de la map, par zone, triés par nom (puis le long de la rue, pour départager).
local function patrolPoints(): { [number]: { Vector3 } }
	type Entry = { name: string, position: Vector3 }
	local byZone: { [number]: { Entry } } = {}
	for _, instance in CollectionService:GetTagged(NIGHT_PATROL_TAG) do
		if inMap(instance) then
			local zone = instance:GetAttribute(ZONE_ATTRIBUTE)
			local position = pointPosition(instance)
			if type(zone) == "number" and Zones[zone] ~= nil and position then
				local list = byZone[zone] or {}
				byZone[zone] = list
				table.insert(list, { name = instance.Name, position = position })
			else
				warnOnce(
					`patrol:{instance:GetFullName()}`,
					`{instance:GetFullName()} : point de ronde sans attribut Zone de 1 à 6 (ou sans position), ignoré`
				)
			end
		end
	end
	local result: { [number]: { Vector3 } } = {}
	for zone, list in byZone do
		table.sort(list, function(a: Entry, b: Entry): boolean
			if a.name ~= b.name then
				return a.name < b.name
			end
			return a.position.X < b.position.X
		end)
		local points: { Vector3 } = {}
		for _, entry in list do
			table.insert(points, entry.position)
		end
		result[zone] = points
	end
	return result
end

-- Le modèle d'un vigile de nuit de cette zone, et s'il faut lui ajouter la lampe torche de
-- remplacement (rig du code seulement).
local function nightTemplate(zone: number): (Model?, string, boolean)
	local template: Model? = nil
	for _, name in { string.format(NIGHT_ZONE_NAME, zone), NIGHT_COMMON_NAME } do
		for _, service in { ReplicatedStorage, ServerStorage } :: { Instance } do
			local assets = service:FindFirstChild("Assets")
			local folder = if assets then assets:FindFirstChild(GUARD_FOLDER) else nil
			local model = if folder then folder:FindFirstChild(name) else nil
			if template == nil and model and model:IsA("Model") and model:FindFirstChildOfClass("Humanoid") then
				template = model :: Model
			end
		end
	end
	if template == nil then
		template = findTemplate(zone) -- look de jour de Clément, s'il est livré
	end
	if template and not isUsable(template) then
		warnOnce(
			`bad:{template:GetFullName()}`,
			`{template:GetFullName()} : Humanoid ou HumanoidRootPart manquant (10.4), rig de remplacement utilisé`
		)
		template = nil
	end
	if template then
		return template, template:GetFullName(), false
	end
	return getFallback(), FALLBACK_NAME, true
end

-- Lampe torche du rig de remplacement : une SpotLight vers l'avant, aux dimensions du cône.
-- Avec la lampe en main (Features.GuardFlashlight), dans l'Attachment du faisceau `beam` (à sa lentille, vers l'avant).
local function addFlashlight(model: Model, root: BasePart, beam: Attachment?)
	local head = model:FindFirstChild("Head")
	local holder: Instance = if beam then beam elseif head and head:IsA("BasePart") then head :: BasePart else root
	local light = Instance.new("SpotLight")
	light.Name = FLASHLIGHT_NAME
	light.Face = Enum.NormalId.Front
	light.Range = math.clamp(Night.DetectionRange, 0, 60)
	light.Angle = math.clamp(Night.DetectionConeAngle * 2, 0, 180)
	light.Brightness = FLASHLIGHT_BRIGHTNESS
	light.Color = FLASHLIGHT_COLOR
	light.Shadows = false
	light.Parent = holder
end

-- Pose le vigile de nuit n° `number` de la zone sur le point `startIndex` de sa ronde. N'attend pas.
-- Cantin 09/12 (Features.NightRoutes) : `route` (Guard/NightRoutes.Route) : vigile de cette route nommée ; nil : comme avant.
local function spawnNightGuard(zone: number, number: number, points: { Vector3 }, startIndex: number, template: Model, label: string, fallback: boolean, route: any?)
	local model = template:Clone()
	model.Name = string.format(NIGHT_CLONE_NAME, zone, number)
	local scaled = GuardService._Scale ~= nil and GuardService._Scale.Apply(model, true) -- a518 (L-437)
	local humanoid, root = prepare(model, label)
	if humanoid == nil or root == nil then
		warnOnce(`bad:{label}`, `{label} : Humanoid ou HumanoidRootPart manquant, vigile de nuit non créé`)
		model:Destroy()
		return
	end
	local scale = scaleOf(model)
	local agent = agentFor(model)
	if scaled then
		GuardService._Scale.Agent(agent)
	end

	-- Sur son point, tourné vers le suivant ; à côté si un autre vigile de nuit y est déjà.
	local start = points[startIndex]
	local direction = if startIndex < #points then 1 else -1
	local towards = points[startIndex + direction] or start
	local look = flat(towards - start)
	local frame = if look.Magnitude > 1e-3 then CFrame.lookAt(start, start + look.Unit) else CFrame.new(start)
	local postLook: Vector3? = if route and route.mode == "Post" then GuardService._NightRoutes.LookAt(route, 1) else nil
	if postLook then
		frame = CFrame.lookAt(start, start + postLook) -- Cantin 09/12 : poste fixe, tourné vers le mur de nuit (ou son Look)
	end
	for _, other in nightGuards do
		if flat(other.root.Position - frame.Position).Magnitude < SPAWN_SPACING * 0.9 then
			frame += frame.RightVector * SPAWN_SPACING
		end
	end
	local rootHeight = humanoid.HipHeight + root.Size.Y / 2
	local offset = model:GetPivot():ToObjectSpace(root.CFrame)
	model:PivotTo(frame * CFrame.new(0, rootHeight, 0) * offset:Inverse())

	model:SetAttribute(TARGET_ATTRIBUTE, 0)
	pcall(function()
		model.ModelStreamingMode = Enum.ModelStreamingMode.PersistentPerPlayer -- Atomic pour les autres
	end)
	humanoid.BreakJointsOnDeath = false
	humanoid.WalkSpeed = Night.PatrolSpeed
	-- Cantin (05/12, Features.GuardFlashlight ; Guard/Flashlight) : lampe torche en main, posée à la pose du vigile ; la
	-- lampe du rig de remplacement part de sa lentille (la détection de nuit ne change pas : HumanoidRootPart, à plat).
	local torch = GuardService._Flashlight
	local beam = if torch ~= nil and torch.On() then torch.Equip(model) else nil
	if fallback then
		addFlashlight(model, root, beam)
	end
	model.Parent = getActiveFolder()
	pcall(function()
		root:SetNetworkOwner(nil)
	end)
	for _, state in DISABLED_STATES do
		humanoid:SetStateEnabled(state, false)
	end

	local animator = humanoid:FindFirstChildOfClass("Animator")
	if animator == nil then
		local created = Instance.new("Animator")
		created.Parent = humanoid
		animator = created
	end
	local now = os.clock()
	local guard: Guard = {
		model = model,
		humanoid = humanoid,
		root = root,
		rootHeight = rootHeight,
		scale = scale,
		anims = AnimPlayer.new(animator :: Animator, AnimPlayer.modelFolder(model), Animations.NightGuard, ANIM_LABEL),
		kind = "Night",
		label = `vigile de nuit {model.Name}`,
		store = nil,
		home = start,
		zone = zone,
		speed = nightChaseSpeed(zone),
		target = nil,
		state = "Patrol",
		spawnedAt = now,
		owner = nil,
		nextAimAt = now,
		patrol = points,
		patrolIndex = startIndex,
		patrolStep = direction,
		pauseUntil = 0,
		onKnock = nil,
		nextScanAt = now,
		stateEndsAt = now,
		returnedAt = now,
		nextSteerAt = now,
		nextPathAt = now,
		path = PathfindingService:CreatePath(agent),
		pathToken = 0,
		computing = false,
		waypoints = nil,
		waypointIndex = 2,
		progressPos = root.Position,
		progressAt = now,
		knockTarget = nil,
		followPayload = nil,
		followPosition = Vector3.zero,
		agentRadius = agent.AgentRadius,
		pathFailures = 0,
		returnTo = "Reserve",
		returnGoal = start,
		doorSpot = nil,
		doorStep = nil,
		noPathSince = 0,
		fadeStartedAt = 0,
		fadeReason = "",
		fadeParts = {},
		fadeDecals = {},
		connections = {},
		alive = true,
	}
	if route then
		-- Cantin 09/12 (Features.NightRoutes) : sa route ; ronde et retour autour des magasins (Costs NightNoStore).
		guard.route = route
		guard.routePath = PathfindingService:CreatePath({
			AgentRadius = agent.AgentRadius,
			AgentHeight = agent.AgentHeight,
			AgentCanJump = agent.AgentCanJump,
			AgentCanClimb = agent.AgentCanClimb,
			WaypointSpacing = agent.WaypointSpacing,
			Costs = GuardService._NightRoutes.Costs(agent.Costs),
		})
	end
	table.insert(guard.connections, humanoid.Died:Connect(function()
		despawn(guard, "mort")
	end))
	for _, entry in MarkerSounds.Guard do
		guard.anims:OnMarker(entry.Anim, entry.Marker, function()
			GuardService._MarkerSound(entry.Sound, guard.root)
		end)
	end
	guard.anims:OnMarker("Catch", CATCH_MARKER, function()
		releaseKnockback(guard)
	end)
	guard.anims:Play("Idle")
	table.insert(nightGuards, guard)
	startPatrol(guard, now)
	local routeText = if route then `, route {route.name} ({route.mode})` else ""
	log(`{guard.label} ({label}) en ronde, zone {zone}{routeText}, {#points} point(s), {chaseSpeedText(guard, nil, `poursuite à {Format.short(guard.speed)}`)}, {sizeText(scale, agent)}`)
end

-- Conducteurs du camion (L-083 point 3) -----------------------------------------------------------

-- Pose un conducteur sur chase.Spawn et le lance sur chase.Target (Wait : REACTION_DELAY s, puis
-- Chase). N'attend pas. Renvoie sa copie, ou nil.
local function spawnDriver(chase: DriverChase): Model?
	local player = chase.Target
	if driverChasedBy[player] ~= nil then
		return nil -- un conducteur par porteur
	end
	local targetRoot, targetHumanoid = bodyOf(player)
	if targetRoot == nil or targetHumanoid == nil then
		return nil
	end
	local label = chase.Template:GetFullName()
	if not isUsable(chase.Template) then
		warnOnce(`bad:{label}`, `{label} : Humanoid ou HumanoidRootPart manquant (10.4), conducteur non créé`)
		return nil
	end
	local model = chase.Template:Clone() :: Model? -- nil si le modèle n'est pas Archivable
	if model == nil then
		warnOnce(`archivable:{label}`, `{label} n'est pas Archivable : conducteur non créé`)
		return nil
	end
	model.Name = chase.Name
	local humanoid, root = prepare(model, label)
	if humanoid == nil or root == nil then
		model:Destroy()
		return nil
	end
	local scale = scaleOf(model)
	local agent = agentFor(model)

	-- Pieds sur le point d'apparition, tourné vers sa cible.
	local base = chase.Spawn.Position
	local look = flat(targetRoot.Position - base)
	local frame = if look.Magnitude > 1e-3 then CFrame.lookAt(base, base + look.Unit) else chase.Spawn
	local rootHeight = humanoid.HipHeight + root.Size.Y / 2
	local offset = model:GetPivot():ToObjectSpace(root.CFrame)
	model:PivotTo(frame * CFrame.new(0, rootHeight, 0) * offset:Inverse())

	model:SetAttribute(TARGET_ATTRIBUTE, player.UserId)
	pcall(function()
		model.ModelStreamingMode = Enum.ModelStreamingMode.PersistentPerPlayer
		model:AddPersistentPlayer(player)
	end)
	humanoid.BreakJointsOnDeath = false
	humanoid.WalkSpeed = 0
	model.Parent = getActiveFolder()
	pcall(function()
		root:SetNetworkOwner(nil)
	end)
	for _, state in DISABLED_STATES do
		humanoid:SetStateEnabled(state, false)
	end

	local animator = humanoid:FindFirstChildOfClass("Animator")
	if animator == nil then
		local created = Instance.new("Animator")
		created.Parent = humanoid
		animator = created
	end
	local now = os.clock()
	local guard: Guard = {
		model = model,
		humanoid = humanoid,
		root = root,
		rootHeight = rootHeight,
		scale = scale,
		anims = AnimPlayer.new(
			animator :: Animator,
			AnimPlayer.modelFolder(model),
			if chase.Tired then Animations.Guard else Animations.Driver,
			if chase.Label then chase.Label else DRIVER_ANIM_LABEL
		),
		kind = "Driver",
		label = `{chase.Label or "conducteur"} {model.Name}`,
		store = nil,
		home = frame.Position,
		zone = chase.Zone,
		speed = driverSpeed(chase, targetHumanoid),
		target = player,
		state = "Wait",
		spawnedAt = now,
		owner = nil,
		nextAimAt = now,
		patrol = {},
		patrolIndex = 1,
		patrolStep = 1,
		pauseUntil = 0,
		onKnock = nil,
		nextScanAt = 0,
		stateEndsAt = now + REACTION_DELAY,
		returnedAt = now,
		nextSteerAt = now,
		nextPathAt = now,
		path = PathfindingService:CreatePath(agent),
		pathToken = 0,
		computing = false,
		waypoints = nil,
		waypointIndex = 2,
		progressPos = root.Position,
		progressAt = now,
		knockTarget = nil,
		followPayload = nil,
		followPosition = Vector3.zero,
		agentRadius = agent.AgentRadius,
		pathFailures = 0,
		returnTo = "Reserve",
		returnGoal = frame.Position,
		doorSpot = nil,
		doorStep = nil,
		noPathSince = 0,
		fadeStartedAt = 0,
		fadeReason = "",
		fadeParts = {},
		fadeDecals = {},
		connections = {},
		alive = true,
		driver = chase,
	}
	table.insert(guard.connections, humanoid.Died:Connect(function()
		despawn(guard, "mort")
	end))
	for _, entry in MarkerSounds.Guard do
		guard.anims:OnMarker(entry.Anim, entry.Marker, function()
			GuardService._MarkerSound(entry.Sound, guard.root)
		end)
	end
	guard.anims:OnMarker("Catch", CATCH_MARKER, function()
		releaseKnockback(guard)
	end)
	guard.anims:Play("Idle")

	table.insert(driverGuards, guard)
	driverChasedBy[player] = guard
	refreshChaseState(player)
	log(
		`{guard.label} lancé sur {player.Name}, zone {chase.Zone}, {chaseSpeedText(guard, player, `vitesse {Format.short(guard.speed)} ({if chase.SpeedMultiplier > 0 then `× {Format.short(chase.SpeedMultiplier)} la sienne` else "fixe"})`)}, {sizeText(scale, agent)}`
	)
	return model
end

-- Colis tombé au sol (6.2) ----------------------------------------------------------------------

-- L'objet de `owner` vient de tomber à `position` (coup de batte, ou capture : la cible est alors
-- déjà vide, d'où `owner`) : le vigile le suit.
local function followDrop(guard: Guard, payload: any, position: Vector3, owner: Player?)
	local player = owner or guard.target
	guard.followOwner = nil
	endChase(guard)
	local now = os.clock()
	setState(guard, "Follow")
	guard.followPayload = payload
	guard.followPosition = position
	following[payload] = guard
	local store = guard.store
	if store then
		bindLink(payload, store, guard) -- a114 : l'objet reste lié à ce vigile (même vigile à la reprise)
	end
	guard.stateEndsAt = now + Bat.DroppedLifetime + FOLLOW_MARGIN
	guard.nextSteerAt = now
	guard.nextPathAt = now
	guard.anims:Stop("Walk")
	setWalkSpeed(guard, guard.speed) -- encore à 0 s'il ne s'était pas élancé (Wait)
	log(`{guard.label} : l'objet de {if player then player.Name else "?"} est tombé au sol, il va vers lui`)
end

-- Le colis que suit le vigile vient d'être ramassé par `player` : nouvelle poursuite, comme un
-- vigile qui vient d'apparaître (Wait : REACTION_DELAY s sans capture, puis Chase).
local function retarget(guard: Guard, player: Player)
	if GuardService._Sleep and GuardService._Sleep.Blocks(guard) then
		log(`{guard.label} : endormi (Sleeping Guards), ne repart pas pour {player.Name}`)
		return -- Cantin 13/12 (Guard/Sleep) : pas de demi-tour pendant le sommeil
	end
	-- Vague 53 (point d'a157) : ramassé en zone safe, aucune poursuite ne repart ; le vigile qui suivait le
	-- colis au sol l'abandonne et rentre, celui qui rentrait continue.
	local body = bodyOf(player)
	if body and isInSafeZone(body.Position) then
		giveUp(guard, `{player.Name} est en zone safe`)
		return
	end
	local other = chasedBy[player]
	if other and other ~= guard then
		giveUp(other, "cible reprise par le vigile de l'objet ramassé")
	end
	releaseFollow(guard)
	local now = os.clock()
	guard.target = player
	chasedBy[player] = guard
	guard.model:SetAttribute(TARGET_ATTRIBUTE, player.UserId)
	pcall(function()
		guard.model:AddPersistentPlayer(player)
	end)
	setState(guard, "Wait")
	stop(guard)
	guard.anims:Stop("Run")
	guard.anims:Stop("Walk") -- a114 : demi-tour pendant son retour
	guard.anims:Stop("Tired")
	guard.speed = chaseSpeed(player, guard.zone)
	guard.stateEndsAt = now + startDelay() -- a249 : Chase.StartDelay, comme à l'apparition
	guard.resumePending = true -- Cantin 10/12 (Features.ChaseResumeCalm) : lu par startChase (reprise sans bond)
	refreshChaseState(player)
	log(`{guard.label} : change de cible, poursuit {player.Name} qui a ramassé l'objet (vitesse {Format.short(guard.speed)})`)
end

-- Un vigile de jour de `store` sort du GuardSpawn pour le porteur `player` de `payload` (colis de l'ancien
-- déroulé, ou objet NPCItem : lié à ce vigile). Peut attendre (rig de remplacement) : à appeler hors de
-- l'appel de CarryService. Revérifie après l'attente que `player` porte toujours `payload`.
local function spawnForCarrier(player: Player, payload: any, store: Model)
	local zone = payload.Zone
	if type(zone) ~= "number" or Zones[zone] == nil then
		zone = store:GetAttribute("Zone")
	end
	if type(zone) ~= "number" or Zones[zone] == nil then
		warn(`[GuardService] zone de l'objet de {player.Name} inconnue ({payload.Zone}) : pas de vigile`)
		return
	end
	local template = GuardService._StoreTemplate(store, zone)
	if template and not isUsable(template) then
		warnOnce(
			`bad:{template:GetFullName()}`,
			`{template:GetFullName()} : Humanoid ou HumanoidRootPart manquant (10.4), rig de remplacement utilisé`
		)
		template = nil
	end
	local label = if template then template:GetFullName() else FALLBACK_NAME
	if template == nil then
		template = getFallback()
	end
	-- Revérifié après une éventuelle attente.
	if template == nil or player.Parent ~= Players or CarryService.GetPayload(player) ~= payload then
		return
	end
	local ok, result = pcall(spawnGuard :: any, player, store, zone, template, label)
	if not ok then
		warn(`[GuardService] vigile de {player.Name} non créé : {result}`)
		return
	end
	local spawned: Guard? = result
	if spawned then
		bindLink(payload, store, spawned)
	end
end

-- a114 : l'objet lié `payload`, au sol, vient d'être repris par `player`. Le vigile lié fait demi-tour ;
-- parti ou occupé, un vigile du même magasin ressort pour lui (voir l'en-tête, « Objet lié »).
local function onLinkedPickup(player: Player, payload: any, link: Link)
	link.carrier = player
	local body = bodyOf(player)
	if body and isInSafeZone(body.Position) then
		log(`{player.Name} reprend un objet lié en zone safe : aucun vigile ne repart`)
		return -- vague 53 (point d'a157) : ni demi-tour, ni nouveau vigile
	end
	local guard = link.guard
	local other = chasedBy[player]
	if guard and guard.alive then
		local state = guard.state
		if state == "Catch" then
			log(`{guard.label} : {player.Name} reprend son objet, il part à la fin de Catch`)
			return -- update : retargetLinked à la fin de Catch
		elseif (state == "Wait" or state == "Chase") and guard.target == player then
			return
		elseif state == "Tired" or state == "Return" or (state == "Patrol" and guard.kind == "Day") then -- a518 : ou en ronde
			local store = guard.store
			if other == nil and store and countChasing(store) >= Balance.Guard.MaxPerStore then
				log(`{store.Name} : déjà {Balance.Guard.MaxPerStore} vigiles en poursuite, {guard.label} ne fait pas demi-tour pour {player.Name}`)
				return
			end
			log(`{guard.label} : fait demi-tour, {player.Name} a repris son objet`)
			retarget(guard, player)
			return
		end
	end
	if other then
		bindLink(payload, link.store, other) -- déjà poursuivi : pas de second vigile, c'est lui qui est lié
		log(`{player.Name} reprend un objet lié, déjà poursuivi par {other.label} : il devient lié`)
		return
	end
	-- L-602 : objet jamais vu par un vigile (pris hors de sa vue) : même règle à la reprise (personne s'il ne le voit pas).
	local stealth: any = GuardService._StealthTake
	if GuardService._StealthItems[payload] and stealth ~= nil and (stealth :: any)(player, payload, link.store) == true then
		return
	end
	-- Cantin 10/12 soir (Features.ChaseOnStoreExit) : repris au sol dans son magasin sans être vu : il attend la sortie.
	local deferPickup: any = GuardService._DeferPickup
	if deferPickup ~= nil and (deferPickup :: any)(player, payload, link.store) == true then
		return
	end
	log(`{player.Name} reprend un objet lié : un vigile de {link.store.Name} ressort`)
	task.spawn(spawnForCarrier, player, payload, link.store)
end

local function onCarryStarted(player: Player, payload: any)
	-- L-112 : un objet sorti d'un colis ouvert sur le rayon (NPCItem) fait partir le vigile du magasin à
	-- sa prise, comme un colis (Cantin, 2026-11-13, a114 : rétabli, lié à l'objet) ; tombé au sol (coup de
	-- batte, ou porteur attrapé : CarryService.Fail « Caught » le lâche, résultat « Dropped »), il
	-- suit les mêmes règles qu'un colis tombé, plus celles de l'objet lié.
	if type(payload) ~= "table" or payload.Kind ~= "NPCItem" then
		return -- seuls les objets sortis d'un colis PNJ ont un vigile (5.5 ; vague 50 : plus de colis porté fermé, NPCBox)
	end
	if droppedPayloads[payload] then
		-- Ramassé au sol (6.2) : le vigile qui suivait ce colis change de cible ; sinon le vigile lié à
		-- l'objet (a114) ; sans eux, aucun vigile (il n'apparaît qu'à la prise sur le rayon).
		droppedPayloads[payload] = nil
		local guard = following[payload]
		local link = links[payload]
		if guard and guard.alive and guard.state == "Follow" then
			if link then
				link.carrier = player
			end
			retarget(guard, player)
		elseif link then
			onLinkedPickup(player, payload, link)
		else
			log(`{player.Name} ramasse un objet tombé au sol : aucun vigile ne le suivait`)
		end
		return
	end
	if type(payload.StoreId) == "string" and string.sub(payload.StoreId, 1, 6) == "Truck_" then
		return -- colis du camion (TruckEventService, StoreId « Truck_<n> ») : pas de magasin, pas de vigile
	end
	local storeId = payload.StoreId
	local store = if type(storeId) == "string" then findStore(storeId) else nil
	if store == nil then
		warn(`[GuardService] magasin « {storeId} » de l'objet de {player.Name} introuvable : pas de vigile`)
		return
	end
	-- Cantin (05/12, Features.ChaseOnTake) : le vigile part toujours, vu ou pas, à la fin de la grâce (_ChaseOnTake).
	local chaseOnTake: any = GuardService._ChaseOnTake
	if chaseOnTake ~= nil and (chaseOnTake :: any)(player, payload, store) == true then
		return
	end
	-- L-602 (Features.GuardAlert, décision de Clément du 05/12) : pris hors du faisceau et de la vue du vigile de ronde,
	-- personne ne part ; il partira s'il voit le porteur dans le magasin (_AlertTick).
	local stealth: any = GuardService._StealthTake
	if stealth ~= nil and (stealth :: any)(player, payload, store) == true then
		return
	end
	if linkable(payload) then
		-- a114 : objet pris sur le rayon, lié dès sa prise ; déjà poursuivi par un vigile de jour (intrus) :
		-- lié à celui-là, pas de second vigile.
		bindLink(payload, store, chasedBy[player])
		links[payload].carrier = player
	end
	-- Hors de l'appel de CarryService : le rig de remplacement peut demander d'attendre.
	task.spawn(spawnForCarrier, player, payload, store)
end

local function onCarryEnded(player: Player, payload: any, result: string, reason: string)
	local dropped = result == "Dropped" and type(payload) == "table"
	if dropped then
		droppedPayloads[payload] = true -- au sol jusqu'à sa prise (onCarryStarted) ou sa fin
	end
	if not dropped and type(payload) == "table" then
		itemCatches[payload] = nil -- a174 : rangé en zone safe ou revenu au rayon, le compteur s'efface
	end
	-- a114 : objet lié au sol, il le reste ; rangé en base ou reparti vers son rayon, le lien finit.
	local link = if type(payload) == "table" then links[payload] else nil
	if link then
		link.carrier = nil
		if not dropped then
			links[payload] = nil
		end
	end
	local guard = chasedBy[player]
	if guard == nil then
		-- Cantin, 2026-11-13 : porteur attrapé (le vigile lié joue Catch, sa poursuite est déjà finie) : il
		-- retient l'endroit où l'objet tombe et ira le garder à la fin de Catch (followAfterCatch).
		local linked = if dropped and link then link.guard else nil
		if linked and linked.alive and linked.state == "Catch" then
			releaseFollow(linked)
			local root = bodyOf(player)
			linked.followPayload = payload
			linked.followPosition = if root then root.Position else linked.root.Position
			linked.followOwner = player -- a231 : pour « l'objet de X » à la fin de Catch
			following[payload] = linked
		end
		return
	end
	if dropped and (guard.state == "Wait" or guard.state == "Chase") then
		-- Appelé pendant CarryService.Drop : la cible est encore à l'endroit du coup.
		local root = bodyOf(player)
		followDrop(guard, payload, if root then root.Position else guard.root.Position)
		return
	end
	giveUp(guard, `portage fini : {result} ({reason})`)
end

-- Colis resté au sol sans preneur (6.2) : il revole vers son rayon, le vigile qui le suivait abandonne.
local function onDropExpired(_dropId: string, payload: any, _position: Vector3)
	if type(payload) ~= "table" then
		return
	end
	droppedPayloads[payload] = nil
	links[payload] = nil -- a114 : fin du lien
	itemCatches[payload] = nil -- a174 : reparti vers son rayon
	local guard = following[payload]
	if guard then
		giveUp(guard, "objet resté au sol, reparti vers son rayon")
	end
end

followAfterCatch = function(guard: Guard): boolean
	local payload = guard.followPayload
	if not guard.alive or payload == nil or not droppedPayloads[payload] or following[payload] ~= guard then
		return false
	end
	followDrop(guard, payload, guard.followPosition, guard.followOwner)
	return true
end

retargetLinked = function(guard: Guard, player: Player)
	if not guard.alive then
		return
	end
	log(`{guard.label} : {player.Name} a repris son objet pendant Catch, il repart`)
	retarget(guard, player)
end

-- API ---------------------------------------------------------------------------------------

-- Le magasin peut se rouvrir (vu en Play par Ironix le 2026-11-08 : la vitrine se reconstruisait et
-- le rideau remontait pendant que le vigile rentrait de loin ; un nouveau vol faisait apparaître un
-- 2e vigile) : aucun vigile de jour de ce magasin encore en jeu (poursuite, retour ou fondu), et le
-- dernier parti depuis au moins Balance.Guard.ReopenAfterReturn s.
function GuardService.StoreReadyToReopen(store: Model): boolean
	for _, guard in guards do
		if guard.alive and guard.store == store and guard.state ~= "Patrol" then -- a518 : la ronde de jour n'empêche rien
			return false
		end
	end
	local gone = lastGoneAt[store]
	local delay = Balance.Guard.ReopenAfterReturn
	if gone and type(delay) == "number" and os.clock() - gone < delay then
		return false
	end
	return true
end

function GuardService.IsChased(player: Player): boolean
	return chasedBy[player] ~= nil
end

-- a113, retiré par a415 avec DropService, remis au lot98 pour a411 : DisguiseService refuse le déguisement pendant cet
-- étourdissement (capture par un vigile, la police, un conducteur ou la nuit).
function GuardService.IsStunned(player: Player): boolean
	return stunTokens[player] ~= nil
end

function GuardService.GetGuard(player: Player): Model?
	local guard = chasedBy[player]
	return if guard then guard.model else nil
end

-- a114 : le vigile de jour lié à cet objet (NPCItem), s'il est en jeu ; nil sinon.
function GuardService.GetLinkedGuard(payload: any): Model?
	local link = links[payload]
	local guard = if link then link.guard else nil
	return if guard and guard.alive then guard.model else nil
end

-- a70 (vague 24) : les vigiles de jour de `store` qui rentrent vers sa réserve (GuardSpawn), donc à
-- travers le magasin : leur HumanoidRootPart. StoreHeistService lève le rideau local du voleur avant
-- leur arrivée (on ne doit jamais voir un vigile traverser ce rideau, Cantin 2026-11-11). Compte aussi
-- celui qui s'efface à la réserve (Fade) : arrivé, il ne traverse plus le rideau (sinon le rideau local
-- remontait 0,6 s pendant son effacement).
function GuardService.GetReturningGuards(store: Model): { BasePart }
	local roots: { BasePart } = {}
	for _, guard in guards do
		if guard.alive and guard.store == store and (guard.state == "Return" or guard.state == "Fade")
			and guard.returnTo == "Reserve" then
			table.insert(roots, guard.root)
		end
	end
	return roots
end

function GuardService.OnCatch(listener: CatchListener): () -> ()
	table.insert(catchListeners, listener)
	return function()
		local index = table.find(catchListeners, listener)
		if index then
			table.remove(catchListeners, index)
		end
	end
end

function GuardService.OnGuardGone(listener: GoneListener): () -> ()
	table.insert(goneListeners, listener)
	return function()
		local index = table.find(goneListeners, listener)
		if index then
			table.remove(goneListeners, index)
		end
	end
end

function GuardService.GetSpeedOverride(_player: Player, _zone: number): number?
	return nil
end

function GuardService.IsHiddenFromNight(_player: Player): boolean
	return false
end

-- L-982 : point d'accroche, « non » par défaut (rien ne change). CutsceneService le remplace : au coup d'un policier qui va renvoyer
-- `player` chez lui, true = la scène « police » part et s'occupe du renvoi ; `capture` = l'écran de capture d'aujourd'hui, qu'elle
-- montre si le client ne peut pas la jouer. Sans yield.
function GuardService.PoliceScene(_player: Player, _zone: number, _capture: () -> ()): boolean
	return false
end

function GuardService.IsNightChased(player: Player): boolean
	return nightChasedBy[player] ~= nil
end

function GuardService.ChaseIntruder(player: Player, store: Model): boolean
	local body = bodyOf(player)
	if player.Parent ~= Players or body == nil or isInSafeZone(body.Position) or chasedBy[player] ~= nil or RevealState.IsProtected(player) then
		return false
	end
	local zone = store:GetAttribute("Zone")
	if type(zone) ~= "number" or Zones[zone] == nil then
		warn(`[GuardService] {store:GetFullName()} : attribut Zone invalide ({zone}), pas de vigile pour {player.Name}`)
		return false
	end
	local template = GuardService._StoreTemplate(store, zone)
	if template and not isUsable(template) then
		template = nil
	end
	local label = if template then template:GetFullName() else FALLBACK_NAME
	if template == nil then
		template = getFallback() -- peut attendre
	end
	if template == nil or player.Parent ~= Players then
		return false
	end
	local ok, err = pcall(spawnGuard :: any, player, store, zone, template, label, true)
	if not ok then
		warn(`[GuardService] vigile de l'intrus {player.Name} non créé : {err}`)
		return false
	end
	return chasedBy[player] ~= nil
end

-- Cantin 13/12 (Guard/Sleep) : vigiles et policiers endormis par le boost Sleeping Guards (WitnessService : le témoin
-- garde son appel et la police part au réveil).
function GuardService.IsAsleep(): boolean
	return GuardService._Sleep ~= nil and GuardService._Sleep.Asleep()
end

function GuardService.StartDriverChase(chase: DriverChase): Model?
	if GuardService._Sleep and GuardService._Sleep.RefusesDriver(chase) then
		log(`policier pour {chase.Target.Name} pas envoyé : endormi (Sleeping Guards)`)
		return nil -- Cantin 13/12 (Guard/Sleep) : policiers endormis ; le conducteur du camion, lui, part
	end
	if GuardService._Invisible and GuardService._Invisible.Hidden(chase.Target) then
		log(`poursuite de {chase.Target.Name} pas lancée : invisible sans objet (boost Invisible)`)
		return nil -- L-832 (Guard/Invisible) : pas vu, ni policier ni conducteur pour lui
	end
	local ok, result = pcall(spawnDriver, chase)
	if not ok then
		warn(`[GuardService] conducteur non créé : {result}`)
		return nil
	end
	return result
end

-- `position` est-elle dans une zone safe (tag SafeZone) ? Pour WitnessService (L-111 : pas de policier
-- lancé sur un joueur déjà à l'abri).
function GuardService.IsInSafeZone(position: Vector3): boolean
	return isInSafeZone(position)
end

-- Le modèle `name` du dossier Guards de Clément (NPC_Police, L-111), ou nil s'il n'est pas livré.
function GuardService.FindGuardModel(name: string): Model?
	return findGuardModel(name)
end

-- a599 (Cantin, 02/12, Features.SingleChaser / SingleChaserDev) : un seul vigile de jour par magasin poursuit, et c'est
-- toujours le même. Appelé par spawnGuard pour un voleur pas encore poursuivi (prise sur le rayon, intrus de L-118, objet
-- lié repris alors que son vigile est parti ou occupé). Renvoie (traité, vigile) : traité = false, la règle d'avant
-- (réveil du vigile de ronde, ou un vigile sort du GuardSpawn dans les plafonds de 9.7).
--   - un vigile de jour de ce magasin poursuit, attend de partir, attrape ou garde un objet au sol (Wait, Chase, Catch,
--     Follow) : aucun second vigile (traité, nil) ;
--   - sinon un vigile de ce magasin rentre (Tired, Return) : il fait demi-tour pour ce voleur (retarget, comme un objet
--     lié repris : Chase.StartDelay puis poursuite), devient le sien (owner : son ancien voleur reçoit OnGuardGone,
--     le magasin se rouvre pour lui) ;
--   - sinon (ronde, fondu, aucun) : la règle d'avant.
-- Coupé : (false, nil), exactement comme avant.
GuardService._SingleChaser = function(player: Player, store: Model, zone: number, intruder: boolean?): (boolean, Guard?)
	local switch = GuardService._Switch
	if switch == nil or switch.On("SingleChaser") ~= true then
		return false, nil
	end
	local busy: Guard? = nil
	local back: Guard? = nil
	for _, other in guards do
		if other.alive and other.store == store and other.kind == "Day" and other.driver == nil then
			local state = other.state
			if state == "Wait" or state == "Chase" or state == "Catch" or state == "Follow" then
				busy = other
			elseif (state == "Tired" or state == "Return") and back == nil and other.safeReturn == nil then
				-- Cantin 18/12 (GuardSafeReturnFade) : celui qui rentre chez lui par fondu ne fait pas demi-tour depuis le
				-- couloir ; le vol fait partir le vigile du magasin (règle d'avant : ronde réveillée ou GuardSpawn).
				back = other
			end
		end
	end
	if busy then
		log(`{store.Name} : {busy.label} est déjà sorti (SingleChaser), pas de second vigile pour {player.Name}`)
		return true, nil
	end
	if back == nil then
		return false, nil
	end
	local guard = back :: Guard
	local body = bodyOf(player)
	if body and isInSafeZone(body.Position) then
		return true, nil
	end
	local previous = guard.owner
	guard.owner = player
	guard.intruder = intruder == true
	guard.intruderUntil = nil
	guard.zone = zone
	guard.spawnedAt = os.clock()
	if previous and previous ~= player then
		for _, listener in table.clone(goneListeners) do
			task.spawn(listener, previous, store)
		end
	end
	log(`{guard.label} : fait demi-tour pour {player.Name} (SingleChaser : le même vigile, pas un nouveau)`)
	retarget(guard, player)
	return true, if guard.target == player then guard else nil
end

-- a599 (Features.PvPChaseFeel, PvPChaseFeelService) : `model` (un poursuivant hors vigile : garde du corps, avatar du bot,
-- personnage du propriétaire volé) est annoncé à `player` par ChaseState(true, model) tant qu'aucun vigile ne le
-- poursuit ; nil : retiré (ChaseState(false) si aucun vigile non plus). Un vigile passe toujours avant.
function GuardService.SetFeelChaser(player: Player, model: Model?)
	if GuardService._FeelChasers[player] == model then
		return
	end
	GuardService._FeelChasers[player] = model
	refreshChaseState(player)
end

function GuardService.StopNightPatrol(): number
	nightToken += 1
	nightHooks = nil
	local count = #nightGuards
	for _, guard in table.clone(nightGuards) do
		despawn(guard, "aube")
	end
	return count
end

-- T-506 (Features.NightFreezeFix, passé par NightCycleService) : `window` s > 0 : vigile n° j à window × j / n s après
-- l'appel (les rayons de StoreHeistService.RefillAll sont à la demi-case), aucun dans l'image de l'appel ; nil : comme avant.
function GuardService.StartNightPatrol(hooks: NightHooks, window: number?): number
	GuardService.StopNightPatrol()
	nightHooks = hooks
	local token = nightToken
	local points = patrolPoints()
	type Plan = { zone: number, number: number, start: number, route: any? }
	local plans: { Plan } = {}
	local perZone = math.max(math.floor(Night.GuardsPerZone), 0)
	-- Cantin 09/12 (Features.NightRoutes / …Dev, Guard/NightRoutes) : rondes nommées ; coupé : nil, comme avant.
	local routesModule: any = GuardService._NightRoutes
	local routes: any = if routesModule ~= nil and routesModule.On() then routesModule.Collect(warnOnce, #Zones) else nil
	for zone = 1, #Zones do
		local list = points[zone]
		local zoneRoutes = if routes then routes[zone] else nil
		if zoneRoutes ~= nil and #zoneRoutes > 0 then
			for number, route in zoneRoutes do
				table.insert(plans, { zone = zone, number = number, start = 1, route = route }) -- un vigile par route
			end
		elseif list == nil or #list == 0 then
			warnOnce(`nopatrol:{zone}`, `zone {zone} : aucun point de ronde (tag {NIGHT_PATROL_TAG}, attribut Zone), pas de vigile de nuit`)
		else
			for number = 1, perZone do
				-- Le 1er au 1er point, les suivants répartis le long de la liste.
				table.insert(plans, { zone = zone, number = number, start = 1 + ((number - 1) * #list) // perZone })
			end
		end
	end
	-- Hors de l'appel : le rig de remplacement peut demander d'attendre. Vague 69 (a229) : un vigile par
	-- image, le premier tout de suite (les 12 d'un coup, avec le remplissage des rayons, gelaient le serveur).
	local fixWindow = if type(window) == "number" and window > 0 and window < math.huge and #plans > 0 then window else nil
	task.spawn(function()
		local startedAt = os.clock()
		local gap = if fixWindow then fixWindow / #plans else 0
		local volumesSet = false
		for index, plan in plans do
			if index > 1 then
				task.wait()
			end
			if fixWindow then
				-- T-506 : aucun vigile dans l'image de l'appel, puis le n° j à window × j / n s.
				if index == 1 then
					task.wait()
				end
				while gap > 0 and os.clock() - startedAt < gap * index do
					task.wait()
				end
			end
			if nightToken ~= token then
				return -- l'aube est passée entre-temps
			end
			local template, label, fallback = nightTemplate(plan.zone)
			if nightToken ~= token then
				return
			end
			if template == nil then
				warnOnce("nighttemplate", "aucun modèle de vigile de nuit ni rig de remplacement : pas de vigile de nuit")
				return
			end
			local list = points[plan.zone]
			local route = plan.route
			if route then
				-- Cantin 09/12 : sa route ; volumes NightNoStore des magasins posés (ou recalés) avant le premier vigile de route.
				list = route.points
				if not volumesSet then
					volumesSet = true
					local okVolumes, errVolumes = pcall(routesModule.Volumes)
					if not okVolumes then
						warnOnce("nightroutevolumes", `volumes NightNoStore non posés : {errVolumes}`)
					end
				end
			end
			local ok, err = pcall(spawnNightGuard :: any, plan.zone, plan.number, list, plan.start, template, label, fallback, route)
			if not ok then
				warn(`[GuardService] vigile de nuit {plan.number} de la zone {plan.zone} non créé : {err}`)
			end
		end
	end)
	return #plans
end

-- L-602 (05/12, Features.GuardAlert ; Guard/DayAlert, Config/Guards.Alert) : jauge et lampe d'un vigile de jour, à chaque
-- pas. En ronde : qui est dans le volume Bounds de son magasin (vivant, pas déjà poursuivi par un vigile de jour, ni en
-- cinématique d'ouverture, ni invisible, ni en tutoriel si Alert.IgnoreTutorial), qui est dans le cône de sa lampe et vu ;
-- jauge pleine : poursuite d'intrus (ChaseIntruder) sur le plus proche vu. En poursuite (Wait, Chase) : « ! ». Ailleurs :
-- repos. Renvoie true quand il vient de partir en poursuite (update s'arrête pour ce pas). Ses tables sont des champs
-- et non des locales : ce fichier est à la limite des 200 registres (même dans un bloc do, ici en fin de fichier).
GuardService._AlertGauges = setmetatable({}, { __mode = "k" }) :: any -- jauge (Guard/DayAlert) par vigile
GuardService._AlertBounds = setmetatable({}, { __mode = "k" }) :: any -- Bounds de chaque magasin, false sans
-- Le magasin PNJ de l'objet que `player` porte (NPCItem sorti d'un colis de ce magasin), ou nil.
GuardService._StoreItemOf = function(player: Player): Model?
	local payload = CarryService.GetPayload(player)
	if type(payload) ~= "table" or payload.Kind ~= "NPCItem" or type(payload.StoreId) ~= "string" then
		return nil
	end
	return findStore(payload.StoreId)
end
GuardService._AlertTick = function(guard: Guard, now: number): boolean
	local alertGauges = GuardService._AlertGauges
	local alertBounds = GuardService._AlertBounds
	local alert = GuardService._DayAlert
	local store = guard.store
	if alert == nil or guard.kind ~= "Day" or guard.driver ~= nil or store == nil then
		return false
	end
	local gauge = alertGauges[guard]
	if not alert.On() then
		if gauge then
			alertGauges[guard] = nil
			alert.Clear(gauge)
		end
		return false
	end
	if gauge == nil then
		gauge = alert.New(guard.model)
		alertGauges[guard] = gauge
	end
	local state = guard.state
	if type(alert.Sync) == "function" then
		-- Lampe en main (Features.GuardFlashlight) : allumée pendant toute la ronde. L-941 (Features.GuardZoneLight) : portée de
		-- la lampe selon la zone du magasin ; zone 1 : sans lampe.
		alert.Sync(gauge, state == "Patrol", guard.zone)
	end
	-- L-941 (Cantin 16/12) : sans lampe (zone 1), il patrouille seulement : personne n'est repéré, ni jauge, ni inspection,
	-- ni trot ; la poursuite (prise sur le rayon, ChaseOnTake) garde son « ! » plus bas. Coupé : nil, comme avant.
	local dark = type(alert.Dark) == "function" and alert.Dark(gauge)
	if dark and state == "Patrol" then
		GuardService._InspectReset(guard)
		GuardService._NoticeReset(guard)
		GuardService._SignsV2Clear(guard)
		if gauge.state ~= "Stroll" or next(gauge.players) ~= nil then
			alert.Set(gauge, "Stroll", alert.ServerNow())
		end
		return false
	end
	-- Cantin 06/12 : relevé temporaire [GuardNotice] (attribut GuardNoticeLog du Workspace) ; nil : rien de plus n'est calculé.
	local noticeLog: any = GuardService._NoticeLogOn()
	if state ~= "Patrol" then
		GuardService._InspectReset(guard) -- Guard/Inspect : poursuite, retour, capture : inspection oubliée
		GuardService._NoticeReset(guard) -- Guard/Notice (Cantin 06/12) : pareil
		GuardService._SignsV2Clear(guard) -- Cantin 08/12 (Features.GuardSignsV2) : plus de « ? » ni de « ! » de ronde
		if GuardService._Readable then -- Cantin 07/12 (Guard/Readable) : « Chase » pour le joueur poursuivi, rien pour les autres
			GuardService._Guarded("Guard/Readable", GuardService._Readable.Away, guard, state, now, noticeLog)
		end
		if noticeLog then
			GuardService._Guarded("Guard/NoticeLog", noticeLog.Quiet, guard.model, guard.label, GuardService._EyeOf(guard), guard.root.CFrame.LookVector,
				alert.Stealth(), now, if state == "Wait" then "Call" else state)
		end
	end
	if state == "Wait" or state == "Chase" then
		if gauge.state ~= "Call" then
			alert.Set(gauge, "Call", alert.ServerNow())
		end
		return false
	elseif state ~= "Patrol" then
		if gauge.state ~= "Stroll" then
			alert.Set(gauge, "Stroll", alert.ServerNow())
		end
		return false
	end
	local c = alert.Config()
	-- L-616 (StoreStealth) : une jauge par joueur (Guard/DayAlert.StepPlayers) ; la cible est un joueur dont SA jauge est pleine.
	local stealthOn = alert.Stealth()
	-- Cantin 06/12 (Features.GuardConeMatch, Guard/ConeMatch ; braquage sous surveillance) : le serveur voit ce que le
	-- joueur voit. Sa pose (lentille, avant) est relevée à chaque image : le cône testé est celui que l'écran du joueur
	-- montrait. Coupé : nil, un point par contrôle contre la pose du serveur, comme avant.
	local match: any = if stealthOn then GuardService._ConeMatchOn() else nil
	if match then
		GuardService._Guarded("Guard/ConeMatch", match.Track, guard.model, now, GuardService._EyeOf(guard), guard.root.CFrame.LookVector)
	end
	if now < gauge.nextScanAt then
		return false
	end
	gauge.nextScanAt = now + c.ScanInterval
	local eye = GuardService._EyeOf(guard) -- la lentille de sa lampe en main, sinon son HumanoidRootPart
	local look = guard.root.CFrame.LookVector
	local box: any = alertBounds[store]
	if box == nil then
		local found = Find.path(store, BOUNDS)
		box = if found and found:IsA("BasePart") then found else false
		alertBounds[store] = box
	end
	local inside, seen = false, false
	local nearest: Player? = nil
	local nearestDistance = math.huge
	local carrier: Player? = nil -- décision de Clément (05/12) : porteur d'un objet de ce magasin vu : poursuite tout de suite
	local carrierDistance = math.huge
	local present: { [Player]: boolean } = {}
	local seenBy: { [Player]: boolean } = {}
	local distanceOf: { [Player]: number } = {}
	local seenAt: { [Player]: Vector3 } = {} -- Guard/Inspect : où il l'a vu
	-- Relevé [GuardNotice] seulement : pourquoi un joueur n'est pas contrôlé, et le détail de chaque contrôle.
	local skip: { [Player]: string }? = if noticeLog then {} else nil
	local tested: { [Player]: any }? = if noticeLog then {} else nil
	if box then
		local zone = guard.zone
		for _, player in Players:GetPlayers() do
			if chasedBy[player] ~= nil or RevealState.IsProtected(player) then
				if skip then
					skip[player] = if chasedBy[player] ~= nil then "déjà poursuivi" else "cinématique d'ouverture"
				end
				continue
			end
			local root, humanoid = bodyOf(player)
			-- Cantin 07/12 (Features.GuardConeEdgeFix ; Guard/DayAlert.AtSill) : le seuil côté rue du magasin ouvert est surveillé comme le magasin.
			local sill = root ~= nil and not alert.InBox(box, root.Position) and alert.AtSill(store, box, root.Position)
			if root == nil or humanoid == nil or not (sill or alert.InBox(box, root.Position)) or hiddenFromNight(player) then
				if skip and root ~= nil and humanoid ~= nil then
					skip[player] = if sill or alert.InBox(box, root.Position) then "invisible" else "hors magasin"
				end
				continue
			end
			if c.IgnoreTutorial then
				local ok, override = pcall(GuardService.GetSpeedOverride, player, zone)
				if ok and override ~= nil then
					if skip then
						skip[player] = "tutoriel"
					end
					continue
				end
			end
			inside = true
			present[player] = true
			if stealthOn and GuardService._InGrace(player) then
				if skip then
					skip[player] = "grâce après la cinématique"
				end
				continue -- L-616, grâce B : ni jauge ni poursuite parce qu'il le voit
			end
			local offset = root.Position - eye
			local distance = offset.Magnitude
			local at = root.Position
			local visible: boolean
			if match then
				-- Trajet depuis le contrôle précédent, contre la pose que son écran montrait, marge du corps comprise.
				local body: BasePart, legs: Humanoid = root, humanoid
				local okTest, res = GuardService._Guarded("Guard/ConeMatch", match.Test, guard.model, player, at, now, eye, look, true, function(from: Vector3, to: Vector3): boolean
					return GuardService._StealthSeesAt(from, to, body, legs)
				end, legs.WalkSpeed, gauge.range) -- L-941 : portée de sa zone (nil : Alert.Range)
				if okTest then
					visible, distance, at = res.seen, res.distance, res.at
					if tested then
						tested[player] = res
					end
				else
					visible = alert.InCone(look, offset, gauge.range) and GuardService._StealthSees(guard, root, humanoid) -- erreur : le test d'avant
				end
			else
				visible = alert.InCone(look, offset, gauge.range)
					and (if stealthOn then GuardService._StealthSees(guard, root, humanoid) else canSee(guard, root, humanoid))
				if tested then
					tested[player] = { seen = visible }
				end
			end
			if sill and tested and tested[player] then
				tested[player].sill = true -- relevé [GuardNotice] : compté au seuil
			end
			if visible then
				seen = true
				seenBy[player] = true
				seenAt[player] = at
				distanceOf[player] = distance
				if distance < nearestDistance then
					nearest, nearestDistance = player, distance
				end
				if distance < carrierDistance and GuardService._StoreItemOf(player) == store then
					carrier, carrierDistance = player, distance
				end
			elseif stealthOn then
				GuardService._NoticeFollow(guard, player, root, humanoid, eye, look, now) -- Cantin 07/12 soir (Features.GuardNoticeTrot2x) : repéré, hors du cône : encore suivi ?
			end
		end
	end
	local full: boolean
	local target = nearest
	local targetDistance = nearestDistance
	if stealthOn then
		-- A presque plein, caché, puis B dans la lumière : la jauge d'A redescend, celle de B part de zéro ; A encore vu et
		-- plein : c'est A qu'il poursuit, même si B est plus près.
		local fulls = alert.StepPlayers(gauge, present, seenBy, alert.ServerNow())
		full = #fulls > 0
		-- Cantin (06/12, Guard/Notice) : dès ce premier contrôle vu, il se tourne vers le joueur et le suit au petit trot ;
		-- perdu de vue avant la jauge pleine : c'est lui qui lance l'inspection (true : Guard/Inspect ne décide plus seul).
		local okNotice, noticed = GuardService._Guarded("Guard/Notice", GuardService._NoticeObserve, guard, box, seenAt, distanceOf, now, present)
		if not okNotice then
			GuardService._Notices[guard.model] = nil -- erreur : repérage oublié, Guard/Inspect décide seul comme avant
			noticed = false
		end
		-- Cantin (05/12, Guard/Inspect) : joueur aperçu puis perdu derrière un rayon : il ira voir ; casse de la vitrine.
		GuardService._InspectObserve(guard, gauge, present, seenAt, now, noticed)
		if GuardService._SignsV2On() then -- Cantin 08/12 (Features.GuardSignsV2) : « ? » gris, « ! », « ? » rouge qui se vide
			GuardService._Guarded("Guard/StoreRun (signes)", GuardService._SignsV2, guard, box, present, now)
		elseif GuardService._Readable then -- Cantin 07/12 (Guard/Readable) : état par joueur (Seen, Searching, GaveUp), d'après ce contrôle
			GuardService._Guarded("Guard/Readable", GuardService._Readable.Control, guard, gauge, seenBy, GuardService._Notices[guard.model], GuardService._Inspections[guard.model], now, noticeLog)
		end
		target, targetDistance = nil, math.huge
		for _, player in fulls do
			local d = distanceOf[player]
			if d ~= nil and d < targetDistance then
				target, targetDistance = player, d
			end
		end
	else
		full = alert.Step(gauge, inside, seen, alert.ServerNow())
	end
	if noticeLog and skip and tested then
		local t = alert.ServerNow()
		GuardService._Guarded("Guard/NoticeLog", noticeLog.Controls, guard.model, guard.label, eye, look, stealthOn, now, {
			tested = tested,
			skip = skip,
			fill = function(player: Player): number
				return if stealthOn then alert.FillOf(gauge, player, t) else math.clamp(gauge.fill + gauge.rate * math.max(t - gauge.at, 0), 0, 1)
			end,
			state = function(player: Player): string
				return GuardService._NoticeStateOf(guard, gauge, player, t)
			end,
			blockers = function(player: Player, from: Vector3, to: Vector3): string
				local root, humanoid = bodyOf(player)
				return if root and humanoid then GuardService._StealthBlockers(from, to, root, humanoid) else ""
			end,
			sees = function(player: Player, from: Vector3, to: Vector3): boolean
				local root, humanoid = bodyOf(player)
				return root ~= nil and humanoid ~= nil and GuardService._StealthSeesAt(from, to, root, humanoid)
			end,
		})
	end
	local thief = carrier
	if thief and now >= gauge.retryAt then
		-- Objet sur la tête et vu : « ! » et poursuite sans attendre la jauge, comme une prise sous ses yeux (lié à l'objet).
		gauge.retryAt = now + c.RetryInterval
		log(`{guard.label} : voit {thief.Name} avec un objet du magasin à {Format.short(carrierDistance)} studs, il part (L-602)`)
		if noticeLog then
			GuardService._Guarded("Guard/NoticeLog", noticeLog.Event, thief, guard.label, `« ! » porteur d'un objet du magasin vu à {Format.short(carrierDistance)} studs : poursuite sans attendre la jauge`)
		end
		local payload = CarryService.GetPayload(thief)
		GuardService._StealthItems[payload] = nil
		local ok, err = pcall(function(): any
			spawnForCarrier(thief, payload, store)
			return nil
		end)
		if not ok then
			warn(`[GuardService] {guard.label} : poursuite du porteur vu refusée : {err}`)
		end
		if guard.state ~= "Patrol" then
			return true
		end
	end
	if not full or target == nil or now < gauge.retryAt then
		return false
	end
	-- Cantin 08/12 (Features.GuardStoreCatch, Guard/StoreRun) : il court déjà sur ce joueur sans objet pour l'attraper : la
	-- jauge pleine ne lance pas la poursuite d'intrus (qui l'arrêterait Chase.StartDelay s, puis le tiendrait à distance).
	if GuardService._StoreRunHolds(guard, target, now) then
		return false
	end
	gauge.retryAt = now + c.RetryInterval
	log(`{guard.label} : jauge d'alerte pleine, {target.Name} repéré à {Format.short(targetDistance)} studs (L-602)`)
	local ok, started = pcall(GuardService.ChaseIntruder, target, store)
	if noticeLog then
		GuardService._Guarded("Guard/NoticeLog", noticeLog.Event, target, guard.label, `« ! » jauge pleine à {Format.short(targetDistance)} studs : poursuite {if ok and started == true then "lancée" else "refusée (plafonds, vigile déjà sorti)"}`)
	end
	if not ok then
		warn(`[GuardService] {guard.label} : poursuite de l'alerte refusée : {started}`)
		return false
	end
	return started == true and guard.state ~= "Patrol"
end

-- Cantin (05/12, Features.GuardInspect, avec GuardAlert et StoreStealth ; Guard/Inspect, Config/Guards.Inspect) : premier
-- aperçu du vigile intelligent, le vigile de ronde d'un magasin de jour.
--   _InspectObserve (à chaque repérage de _AlertTick, braquage sous surveillance) : la dernière position vue de chaque
--     joueur du magasin et sa jauge ; un joueur assez aperçu (Inspect.MinFill) puis perdu avant l'alerte complète : une
--     seule destination, StandOff studs avant ce coin sur la ligne qu'il voyait ; casse de la vitrine (attribut Broken
--     de sa Window qui passe à true) : il se tourne vers elle sur place (bruit du lieu, pas du joueur).
--   _InspectStep (à chaque pas de ronde, patrolStep) : phase Go, il marche vers la destination (tout droit si la ligne
--     est libre, sinon un chemin, demandé seulement ici) ; phase Look, arrêté, tourné vers le coin, la lampe balayée ;
--     fini (ou interrupteur coupé) : la ronde reprend où elle en était.
--   _InspectReset : hors ronde (poursuite, retour, capture), tout est oublié.
-- Il reste en ronde (état Patrol) : _AlertTick garde la détection et les jauges (cachée, elle descend ; retrouvée, elle
-- remonte ; pleine : ChaseIntruder) ; aucune capture en ronde (ni StuckCatch ni autre). Interrupteur coupé : rien.
GuardService._InspectReset = function(guard: Guard)
	local rec = GuardService._Inspections[guard.model]
	if rec ~= nil and (rec.phase ~= "Idle" or next(rec.memory) ~= nil) then
		GuardService._Inspect.Reset(rec)
	end
	if GuardService._Nav then
		GuardService._Nav.Finish(guard, "Inspect", os.clock()) -- Cantin 06/12 : relevé [GuardNav] (rien sans inspection en cours)
	end
end
-- Cantin 06/12 (Guard/Notice) : `noticed` vrai = le vigile remarque les joueurs dès le premier contrôle (Features.GuardNoticeTrot)
-- et lance lui-même l'inspection quand il les perd (_NoticeObserve → _InspectBegin) : ici, seule la mémoire est tenue,
-- et le bruit de la vitrine ne le détourne pas d'un joueur qu'il suit.
GuardService._InspectObserve = function(guard: Guard, gauge: any, present: { [Player]: boolean }, seenAt: { [Player]: Vector3 }, now: number, noticed: boolean?)
	local inspect = GuardService._Inspect
	local alert = GuardService._DayAlert
	if inspect == nil or alert == nil or not inspect.On() or guard.state ~= "Patrol" then
		return
	end
	local rec = GuardService._Inspections[guard.model]
	if rec == nil then
		rec = inspect.New()
		GuardService._Inspections[guard.model] = rec
	end
	local t = alert.ServerNow()
	local corner: Vector3? = nil
	local candidates: { [Player]: boolean } = table.clone(present)
	for player in rec.memory do
		candidates[player] = true
	end
	for player in candidates do
		local position: Vector3? = seenAt[player]
		local found = inspect.Observe(rec, player, present[player] == true, position ~= nil, alert.FillOf(gauge, player, t), position, now)
		if found and corner == nil and noticed ~= true then
			corner = found
			log(`{guard.label} : a perdu {player.Name} de vue, il va voir le dernier endroit aperçu (GuardInspect)`)
		end
	end
	local store = guard.store
	local following: any = if noticed == true then GuardService._Notices[guard.model] else nil
	local busy = following ~= nil and following.phase ~= "Idle" -- il suit un joueur : la casse est notée, sans le détourner
	if corner == nil and store ~= nil then
		local window: any = GuardService._InspectWindows[store]
		if window == nil then
			local found = Find.path(store, "Window")
			window = if found and found:IsA("BasePart") then found else false
			GuardService._InspectWindows[store] = window
		end
		if window then
			local glass: BasePart = window :: any
			local broken = glass:GetAttribute("Broken") == true
			local before = GuardService._InspectBroken[store]
			GuardService._InspectBroken[store] = broken
			-- L-933 (Features.GuardNoTurnOnGlass ; Guard/GlassMark) : il ne se tourne plus vers la vitrine, au plus un « ? ».
			local mark: any = GuardService._GlassMark
			if broken and before == false and not busy and mark ~= nil and mark.On() then
				log(`{guard.label} : bruit de la vitrine cassée, il ne se retourne pas (GuardNoTurnOnGlass ; « ? » {if mark.Show(guard.model) then "posé" else "absent : BB_GuardSuspicious pas livré"})`)
			elseif broken and before == false and not busy and inspect.Noise(rec, guard.root.Position, glass.Position, now) then
				stop(guard)
				guard.anims:Stop("Walk")
				log(`{guard.label} : bruit de la vitrine cassée, il se tourne vers elle (GuardInspect)`)
			end
		end
	end
	if corner then
		GuardService._InspectBegin(guard, rec, corner, now)
	end
end
-- Départ d'une inspection vers `corner` (dernier endroit vu) : destination, chemin remis à neuf, marche.
-- Cantin 08/12 (Features.GuardLostSearch, Guard/StoreRun) : `search` donné (GuardService._SearchSpec) : recherche d'un
-- joueur repéré puis perdu : il court (search.speed, animation search.gait) jusqu'au coin (search.standOff studs avant),
-- puis regarde search.look s. Sans `search` : exactement comme avant.
GuardService._InspectBegin = function(guard: Guard, rec: any, corner: Vector3, now: number, search: any?)
	local destination = GuardService._Inspect.Begin(rec, corner, guard.root.Position, now,
		if search then { standOff = search.standOff, look = search.look } else nil)
	if GuardService._Nav then
		GuardService._Nav.Begin(guard, "Inspect", now) -- Cantin 06/12 : relevé [GuardNav] de l'inspection (marche vers le coin)
	end
	local foot = guard.patrol[1]
	if foot then
		destination = Vector3.new(destination.X, foot.Y, destination.Z) -- les points de ronde sont aux pieds
		rec.destination = destination
	end
	guard.pauseUntil = 0
	guard.pathToken += 1
	guard.waypoints = nil
	guard.progressPos = guard.root.Position
	guard.progressAt = now
	guard.nextPathAt = now
	guard.nextSteerAt = now
	if search then
		setWalkSpeed(guard, search.speed)
		guard.anims:Stop("Walk")
		playGait(guard, search.gait)
		return
	end
	playGait(guard, "Walk")
end
GuardService._InspectStep = function(guard: Guard, now: number): boolean
	local inspect = GuardService._Inspect
	local rec = GuardService._Inspections[guard.model]
	if inspect == nil or rec == nil or rec.phase == "Idle" then
		return false
	end
	-- Cantin 08/12 (Features.GuardLostSearch) : recherche en cours (il court) : sa course est rendue à la ronde en sortant.
	local searching = rec.search == true
	local function endRun()
		if searching then
			local day = GuardService._DayPatrol
			setWalkSpeed(guard, if day then day.Speed() else Night.PatrolSpeed)
			guard.anims:Stop("Run")
		end
	end
	local function resume()
		endRun()
		guard.pathToken += 1
		guard.waypoints = nil
		guard.progressPos = guard.root.Position
		guard.progressAt = now
		guard.nextPathAt = now
		guard.nextSteerAt = now
		if #guard.patrol > 1 then
			playGait(guard, "Walk")
		end
	end
	if not inspect.On() then
		inspect.Reset(rec)
		if GuardService._Nav then
			GuardService._Nav.Finish(guard, "Inspect", now)
		end
		resume()
		return false
	end
	-- Cantin 08/12 (Features.GuardSignsV2) : « ? » rouge vidé (Signs.LostSeconds s après la perte), il abandonne, en route
	-- ou sur place.
	local lostRec: any = if searching and GuardService._SignsV2On() then GuardService._StoreRunStates[guard.model] else nil
	local lost: any = if lostRec then lostRec.lost else nil
	if lost and now >= lost.deadline then
		lostRec.lost = nil
		stop(guard)
		guard.anims:Stop("Walk")
		inspect.Done(rec, now)
		if GuardService._Nav then
			GuardService._Nav.Finish(guard, "Inspect", now)
		end
		GuardService._SignLog(string.format("%s : « ? » rouge vidé : %s perdu, il reprend sa ronde (« ? » gris)", guard.label, tostring(if lost.player then lost.player.Name else "?")))
		resume()
		return false
	end
	local position = guard.root.Position
	if rec.phase == "Go" then
		local goal: Vector3 = rec.destination
		local c = inspect.Config()
		local stuck = (position - guard.progressPos).Magnitude < 1 and now - guard.progressAt >= RETURN_STUCK_TIME
		if flat(goal - position).Magnitude <= c.ArriveDistance or stuck or now >= rec.goUntil then
			stop(guard)
			guard.anims:Stop("Walk")
			endRun()
			inspect.Arrive(rec, now)
			if searching and GuardService._StoreRun then
				GuardService._StoreRun.Log("[VigieRecherche]", string.format("%s : %s au dernier endroit vu en %.2f s (à %.1f studs de lui) ; il cherche %.1f s sur place", guard.label,
					if stuck or now >= rec.goUntil then "PAS PU ALLER" else "ARRIVÉ", now - rec.startedAt, flat(goal - position).Magnitude, rec.lookUntil - now))
			end
			if GuardService._Nav then
				GuardService._Nav.Finish(guard, "Inspect", now)
			end
			log(`{guard.label} : regarde le coin{if stuck or now >= rec.goUntil then " (pas pu y aller : d'où il est)" else ""} (GuardInspect)`)
			return true
		end
		if (position - guard.progressPos).Magnitude >= 1 then
			guard.progressPos = position
			guard.progressAt = now
		end
		if now < guard.nextSteerAt then
			return true
		end
		guard.nextSteerAt = now + STEER_INTERVAL
		local to = goal + Vector3.new(0, guard.rootHeight, 0)
		local knee = Vector3.new(0, guard.rootHeight - KNEE_HEIGHT, 0)
		-- Cantin 06/12 (GuardNavV2, Guard/Nav) : tout droit seulement si son corps passe (sa largeur, pas seulement centre et
		-- genoux) ; un seul chemin, refait après une marche sur place ; sans chemin : MoveTo gardé s'il passe, sinon arrêt.
		local nav: any = GuardService._NavOn()
		local direct = if nav then not nav.Forced(guard, now) and nav.Clear(guard, goal)
			else clearLine(position, to) and clearLine(position - knee, to - knee)
		if direct then
			guard.waypoints = nil
			moveTo(guard, goal)
			return true
		end
		if (nav == nil or guard.waypoints == nil or nav.WantsRepath(guard)) and now >= guard.nextPathAt and not guard.computing then
			guard.nextPathAt = now + RETURN_PATH_INTERVAL
			computePath(guard, goal) -- seulement quand il y a un endroit à inspecter
		end
		followPath(guard, goal, nav ~= nil)
		return true
	end
	-- Look : arrêté, tourné vers le coin, la lampe (Attachment du HumanoidRootPart) balayée avec lui.
	if inspect.LookDone(rec, now) then
		inspect.Done(rec, now)
		if searching and GuardService._StoreRun then
			GuardService._StoreRun.Log("[VigieRecherche]", string.format("%s : ABANDON, pas revu en %.1f s sur place : il reprend sa ronde", guard.label, now - rec.lookAt))
		end
		log(`{guard.label} : rien trouvé, reprend sa ronde (GuardInspect)`)
		resume()
		return false
	end
	local yaw = inspect.Yaw(rec, now)
	guard.root.CFrame = CFrame.new(position) * CFrame.Angles(0, yaw, 0)
	return true
end

-- Cantin (06/12 : « dès que le vigile m'aperçoit dans sa lumière, il interrompt sa ronde, se tourne vers moi et commence à
-- me suivre au petit trot pendant que le ? se remplit » ; Features.GuardNoticeTrot, avec GuardAlert et StoreStealth ;
-- Guard/Notice, Config/Guards.Notice) : le vigile de ronde d'un magasin de jour.
--   _NoticeObserve (à chaque repérage de _AlertTick, braquage sous surveillance) : au premier contrôle où un joueur est
--     vu, la ronde (pause comprise) ou l'inspection en cours s'interrompt ; plus personne de vu Notice.LoseTime s : la
--     marche de ronde revient et il va inspecter le dernier endroit vu (_InspectBegin : Guard/Inspect, contournement par
--     Guard/Nav), sinon (inspection coupée, endroit hors du magasin) il reprend sa ronde. Rend true tant que
--     l'interrupteur est allumé : Guard/Inspect ne lance plus d'inspection seul.
--   _NoticeStep (à chaque pas de ronde, avant _InspectStep) : Notice, arrêté, tourné vers le joueur à TurnSpeed ; Trot,
--     droit vers sa dernière position vue à TrotSpeed tant que son corps passe, jusqu'à KeepDistance studs, sinon sur
--     place tourné vers lui (jamais de chemin : la lampe reste sur le joueur).
--   _NoticeReset : hors ronde (poursuite, retour, capture), tout est oublié.
-- Il reste en ronde (état Patrol) : _AlertTick garde la détection et les jauges ; jauge pleine : ChaseIntruder, la
-- poursuite habituelle. Aucune capture pendant le trot. Tutoriel (jamais vu par la lampe) et vigiles de nuit : inchangés.
-- Les modules du 06/12 (Guard/ConeMatch, Guard/Notice, Guard/NoticeLog) ne font jamais tomber un vigile (une erreur dans
-- update le retire du jeu) : appel protégé, une ligne par module à la première erreur. Rend (réussi, résultat).
GuardService._Guarded = function(key: string, fn: any, ...: any): (boolean, any)
	local ok, result = pcall(fn, ...)
	if not ok then
		warnOnce(key, `[GuardService] {key} : {result}`)
	end
	return ok, result
end
GuardService._NoticeReset = function(guard: Guard)
	local rec = GuardService._Notices[guard.model]
	if rec ~= nil and rec.phase ~= "Idle" then
		GuardService._Notice.Reset(rec)
	end
end
-- Fin du trot dans la ronde : marche de ronde, course arrêtée, chemin et mesure de progrès remis à neuf.
GuardService._NoticeEnd = function(guard: Guard, rec: any, now: number)
	local notice = GuardService._Notice
	notice.Reset(rec)
	local day = GuardService._DayPatrol
	setWalkSpeed(guard, if day then day.Speed() else Night.PatrolSpeed)
	guard.anims:Stop("Run")
	guard.pauseUntil = 0
	guard.pathToken += 1
	guard.waypoints = nil
	guard.progressPos = guard.root.Position
	guard.progressAt = now
	guard.nextPathAt = now
	guard.nextSteerAt = now
	if #guard.patrol > 1 then
		playGait(guard, "Walk")
	end
end
-- Cantin 07/12 soir (Features.GuardNoticeTrot2x ; Guard/Notice.Follow) : `player`, contrôlé par _AlertTick et pas vu dans le
-- cône, est le joueur que ce vigile a repéré : il reste suivi s'il est dans la zone de suivi (depuis la lentille `eye`) et
-- en ligne de vue (_StealthSees : les trois rayons de la détection). Lu par le _NoticeObserve du même contrôle. Coupé : rien.
GuardService._NoticeFollow = function(guard: Guard, player: Player, root: BasePart, humanoid: Humanoid, eye: Vector3, look: Vector3, now: number)
	local notice = GuardService._Notice
	local rec = GuardService._Notices[guard.model]
	if notice ~= nil and rec ~= nil and rec.target == player and type(notice.Follow) == "function" then
		GuardService._Guarded("Guard/Notice", notice.Follow, rec, look, root.Position - eye, root.Position, now, GuardService._StealthSees, guard, root, humanoid)
	end
end
GuardService._NoticeObserve = function(guard: Guard, box: any, seenAt: { [Player]: Vector3 }, distanceOf: { [Player]: number }, now: number, present: { [Player]: boolean }?): boolean
	local notice = GuardService._Notice
	local alert = GuardService._DayAlert
	if notice == nil or alert == nil or guard.state ~= "Patrol" then
		return false
	end
	local rec = GuardService._Notices[guard.model]
	if not notice.On() then
		if rec ~= nil and rec.phase ~= "Idle" then
			GuardService._NoticeEnd(guard, rec, now) -- coupé en route : la ronde reprend
		end
		return false
	end
	if rec == nil then
		rec = notice.New()
		GuardService._Notices[guard.model] = rec
	end
	-- Clément 12/12 (L-806, Features.GuardBlindDuringUnbox) : le joueur qu'il suivait ou cherchait ouvre un colis : lâché.
	if GuardService._UnboxBlindStop(guard, rec, now) then
		return true
	end
	-- Cantin 08/12 (Features.GuardStoreExitStop) : le joueur sans objet qu'il poursuivait a passé la porte : il s'arrête là.
	if present ~= nil and GuardService._ExitStop(guard, rec, box, present, now) then
		return true
	end
	local noticeLog: any = GuardService._NoticeLogOn()
	local followed: Player? = rec.target
	local event, corner = notice.Observe(rec, seenAt, distanceOf, now)
	if event == "Begin" then
		local target: Player = rec.target
		local inspect = GuardService._Inspect
		local inspection = GuardService._Inspections[guard.model]
		local resumed = false -- Cantin 08/12 (Features.GuardLostSearch) : revu pendant la recherche
		if inspect ~= nil and inspection ~= nil and inspection.phase ~= "Idle" then
			resumed = inspection.search == true and GuardService._SearchSpec(guard, target) ~= nil
			inspect.Cancel(inspection) -- revu pendant l'inspection : elle s'arrête là
			if GuardService._Nav then
				GuardService._Nav.Finish(guard, "Inspect", now)
			end
		end
		guard.pauseUntil = 0
		guard.patrolLook = nil
		guard.pathToken += 1
		guard.waypoints = nil
		stop(guard)
		guard.anims:Stop("Walk")
		local sound = notice.Config().Sound
		if type(sound) == "string" and sound ~= "" then
			GuardService._MarkerSound(sound, guard.root)
		end
		local distance = Format.short(distanceOf[target] or 0)
		log(`{guard.label} : remarque {target.Name} dans sa lampe à {distance} studs, il se tourne vers lui (GuardNoticeTrot)`)
		if noticeLog then
			GuardService._Guarded("Guard/NoticeLog", noticeLog.Event, target, guard.label, `REPÉRÉ au premier contrôle vu, à {distance} studs : il s'arrête et se tourne vers lui`)
		end
		-- Cantin 08/12 (Features.GuardSignsV2 : « le point d'exclamation apparaît une fois qu'il a vu le personnage dans le rayon
		-- de la lumière ; il commence directement à le poursuivre ») : joueur sans objet, course tout de suite (pas de Notice).
		local instant = not resumed and GuardService._SignsV2On() and GuardService._StoreRunSpeed(guard, target) ~= nil
		if instant then
			local runNow: any = GuardService._StoreRunFor(guard, rec, now)
			if runNow then
				notice.Resume(rec, now)
				setWalkSpeed(guard, runNow.speed)
				guard.nextSteerAt = now
				GuardService._StoreRunStart(guard, rec, runNow, now)
			end
		end
		if resumed then
			-- Cantin 08/12 (Features.GuardLostSearch, Guard/StoreRun) : revu pendant qu'il le cherchait : il reprend aussitôt sa
			-- course (trot, ou course pour l'attraper avec GuardStoreCatch), sans s'arrêter pour se tourner.
			local spec: any = GuardService._SearchSpec(guard, target)
			notice.Resume(rec, now)
			setWalkSpeed(guard, spec.speed)
			guard.nextSteerAt = now
			GuardService._StoreRun.Log("[VigieRecherche]", string.format("%s : REVU %s à %s studs pendant la recherche : il reprend aussitôt sa course (%.1f studs/s)", guard.label, target.Name, distance, spec.speed))
			if spec.run then
				local runNow: any = GuardService._StoreRunFor(guard, rec, now)
				if runNow then
					GuardService._StoreRunStart(guard, rec, runNow, now)
				end
			end
		end
	elseif event == "Lost" and corner ~= nil then
		GuardService._NoticeEnd(guard, rec, now)
		local inspect = GuardService._Inspect
		local inspects = inspect ~= nil and inspect.On() and box and alert.InBox(box, corner)
		-- Cantin 08/12 (Features.GuardLostSearch) : il court jusqu'au dernier endroit vu, cherche, puis abandonne (nil : comme avant).
		local search: any = if inspects then GuardService._SearchSpec(guard, followed) else nil
		if search then
			local st = GuardService._StoreRunStates[guard.model]
			if st == nil then
				st = {}
				GuardService._StoreRunStates[guard.model] = st
			end
			st.searchPlayer = followed -- Cantin 08/12 (GuardStoreExitStop) : le joueur que cette recherche concerne
		end
		if inspects then
			local inspection = GuardService._Inspections[guard.model]
			if inspection == nil then
				inspection = inspect.New()
				GuardService._Inspections[guard.model] = inspection
			end
			GuardService._InspectBegin(guard, inspection, corner, now, search)
			if search and GuardService._SignsV2On() then
				-- Cantin 08/12 (Features.GuardSignsV2) : le « ? » rouge se vide en Signs.LostSeconds s ; vide, il abandonne.
				local states = GuardService._StoreRunStates
				local st = states[guard.model]
				if st == nil then
					st = {}
					states[guard.model] = st
				end
				local seconds = GuardService._GuardsCfg.Signs.LostSeconds
				st.lost = { player = followed, serverAt = Workspace:GetServerTimeNow(), deadline = now + seconds }
			end
		end
		log(`{guard.label} : a perdu de vue le joueur qu'il suivait, {if inspects then "il va inspecter le dernier endroit vu" else "il reprend sa ronde"} (GuardNoticeTrot)`)
		local storeRun: any = GuardService._StoreRun
		if storeRun and storeRun.SearchOn() then
			local lost: Vector3 = corner
			local who: string = if followed then followed.Name else "?"
			local loseTime: number = notice.LoseTime()
			local plan: string = "hors du magasin, il reprend sa ronde"
			if search then
				local runSpeed: number, look: number = search.speed, search.look
				plan = string.format("il y COURT à %.1f studs/s, puis cherche %.1f s", runSpeed, look)
			end
			storeRun.Log("[VigieRecherche]", string.format("%s : PERDU DE VUE %s depuis %.2f s, dernier endroit vu (%.1f, %.1f) à %.1f studs : %s", guard.label,
				who, loseTime, lost.X, lost.Z, flat(lost - guard.root.Position).Magnitude, plan))
		end
		if noticeLog and followed then
			local lost: Vector3 = corner
			GuardService._Guarded("Guard/NoticeLog", noticeLog.Event, followed, guard.label, string.format("PERDU DE VUE depuis %s s : %s (%.1f,%.1f)", tostring(notice.Config().LoseTime),
				if inspects then "INSPECTION du dernier endroit vu" else "reprend sa ronde, dernier endroit vu", lost.X, lost.Z))
		end
	end
	return true
end
GuardService._NoticeStep = function(guard: Guard, now: number, dt: number): boolean
	local notice = GuardService._Notice
	local rec = GuardService._Notices[guard.model]
	if notice == nil or rec == nil or rec.phase == "Idle" then
		return false
	end
	if not notice.On() then
		GuardService._NoticeEnd(guard, rec, now)
		return false
	end
	local aim: Vector3? = rec.lastSeen
	if aim == nil then
		return true
	end
	-- Cantin 08/12 (Features.GuardStoreCatch, Guard/StoreRun) : joueur repéré sans objet : il court droit sur lui (sa place
	-- actuelle s'il vient d'être vu, sinon le dernier endroit vu) et l'attrape au contact. nil : le trot d'avant, exactement.
	local run: StoreRunStep? = GuardService._StoreRunFor(guard, rec, now)
	if run then
		aim = run.aim
	end
	local runAim: Vector3 = aim :: Vector3
	local c = notice.Config()
	local position = guard.root.Position
	local toward = flat(runAim - position)
	if GuardService._Readable then -- Cantin 07/12 (Guard/Readable.Aim) : la lentille de la lampe vise le joueur, pas seulement le corps
		local lampToward: Vector3, lampAim: Vector3 = GuardService._Readable.Aim(guard.root, toward, runAim)
		toward, aim = lampToward, lampAim
	end
	if run and GuardService._StoreRunCatch(guard, rec, run, now) then
		return true -- attrapé (capture de GuardService : il quitte la ronde)
	end
	if rec.phase == "Notice" or rec.holding == true then
		-- Sur place : il se tourne vers le joueur, TurnSpeed degrés par seconde au plus (la lampe suit son avant).
		local frame = notice.Turn(guard.root.CFrame, toward, dt)
		if frame then
			guard.root.CFrame = frame
		end
	end
	if rec.phase == "Notice" then
		if notice.Ready(rec, guard.root.CFrame.LookVector, toward, now) then
			setWalkSpeed(guard, if run then run.speed else c.TrotSpeed)
			guard.nextSteerAt = now
			if run then
				GuardService._StoreRunStart(guard, rec, run, now)
			else
				log(`{guard.label} : suit au petit trot ({Format.short(c.TrotSpeed)} studs/s) le joueur qu'il a remarqué (GuardNoticeTrot)`)
			end
			local noticeLog: any = GuardService._NoticeLogOn()
			local target: Player? = rec.target
			if noticeLog and target then
				GuardService._Guarded("Guard/NoticeLog", noticeLog.Event, target, guard.label, `TROT à {Format.short(if run then run.speed else c.TrotSpeed)} studs/s, {Format.short(now - rec.since)} s après l'avoir remarqué`)
			end
		end
		return true
	end
	if now < guard.nextSteerAt then
		return true
	end
	guard.nextSteerAt = now + (if run then run.steer else c.SteerInterval)
	if run and math.abs(guard.humanoid.WalkSpeed - run.speed) > 0.05 then
		setWalkSpeed(guard, run.speed) -- sa marche a changé (vitesse de course recalculée)
	end
	-- Trot : droit vers sa dernière position vue tant que son corps passe (Guard/Nav), jusqu'à KeepDistance studs.
	-- Course (GuardStoreCatch) : droit sur le joueur, sans distance gardée (ou jusqu'au dernier endroit vu) ; un meuble
	-- barre son corps : il le contourne (un chemin, refait au plus toutes les RETURN_PATH_INTERVAL s).
	local goal = if run then Vector3.new(runAim.X, position.Y - guard.rootHeight, runAim.Z) else Vector3.new(aim.X, position.Y - guard.rootHeight, aim.Z)
	local far = (if run then flat(runAim - position) else toward).Magnitude > (if run then run.keep else c.KeepDistance)
	local direct = far
	-- Cantin 08/12 (Features.GuardRunUnstick) : bloqué contre un meuble, la ligne droite est interdite un moment (chemin).
	local unstick: any = if far then GuardService._Unstick(guard, goal, now, run ~= nil) else nil
	if unstick and unstick.forced then
		direct = false
	end
	if direct then
		local nav: any = GuardService._NavOn()
		if nav then
			direct = not nav.Forced(guard, now) and nav.Clear(guard, goal)
		else
			local to = Vector3.new(goal.X, position.Y, goal.Z)
			local knee = Vector3.new(0, guard.rootHeight - KNEE_HEIGHT, 0)
			direct = clearLine(position, to) and clearLine(position - knee, to - knee)
		end
	end
	if direct then
		if rec.holding ~= false then
			rec.holding = false
			playGait(guard, c.Gait)
		end
		if run then
			guard.waypoints = nil
		end
		moveTo(guard, goal)
	elseif run and far then
		if rec.holding ~= false then
			rec.holding = false
			playGait(guard, c.Gait)
		end
		local nav: any = GuardService._NavOn()
		if (nav == nil or guard.waypoints == nil or nav.WantsRepath(guard)) and now >= guard.nextPathAt and not guard.computing then
			guard.nextPathAt = now + RETURN_PATH_INTERVAL
			computePath(guard, goal)
		end
		followPath(guard, goal, nav ~= nil)
	elseif unstick and far then
		-- Cantin 08/12 (Features.GuardRunUnstick) : trot (sans course) barré par un meuble : un chemin, plus d'attente sur place.
		if rec.holding ~= false then
			rec.holding = false
			playGait(guard, c.Gait)
		end
		local nav: any = GuardService._NavOn()
		if (nav == nil or guard.waypoints == nil or nav.WantsRepath(guard)) and now >= guard.nextPathAt and not guard.computing then
			guard.nextPathAt = now + RETURN_PATH_INTERVAL
			computePath(guard, goal)
		end
		followPath(guard, goal, nav ~= nil)
	elseif rec.holding ~= true then
		rec.holding = true
		stop(guard)
		guard.anims:Stop(c.Gait)
	end
	return true
end
-- Cantin 08/12 (Features.GuardStoreCatch, Guard/StoreRun) : vitesse de la course du vigile de ronde sur `player`, s'il
-- s'applique (interrupteur allumé, vigile de jour, joueur présent, ni poursuivi, ni attrapé, ni dans sa cinématique, sans
-- objet) : max(trot, base de la poursuite de sa zone, marche du joueur) + ExtraSpeed. Sinon nil.
GuardService._StoreRunSpeed = function(guard: Guard, player: Player): (number?, BasePart?, Humanoid?)
	local storeRun: any = GuardService._StoreRun
	if storeRun == nil or not storeRun.CatchOn() or guard.kind ~= "Day" or guard.driver ~= nil or GuardService._Notice == nil then
		return nil, nil, nil
	end
	if player.Parent ~= Players or chasedBy[player] ~= nil or stunTokens[player] ~= nil or RevealState.IsProtected(player) then
		return nil, nil, nil
	end
	if GuardService._TutoHoldOn(guard, player) then
		return nil, nil, nil -- Cantin 14/12 (TutorialGuardNoCatch) : joueur en tuto, pas de course pour l'attraper : le trot d'avant
	end
	local root, humanoid = bodyOf(player)
	if root == nil or humanoid == nil then
		return nil, nil, nil
	end
	local okCarry, carrying = pcall(CarryService.IsCarrying, player)
	if not okCarry or carrying == true then
		return nil, nil, nil -- porteur d'un objet : la poursuite d'aujourd'hui
	end
	local zone = Zones[guard.zone]
	local base = if isPositiveNumber(guard.speed) then guard.speed elseif zone then zone.GuardSpeed else 0
	if zone ~= nil and Chase.V3.PanelBase == true and GuardService._V3Kind(guard) and isPositiveNumber(zone.PanelCarrySpeed) then
		base = zone.PanelCarrySpeed -- option A (29/11) : la base de la poursuite V3
	end
	return storeRun.Speed(GuardService._Notice.Config().TrotSpeed, base, humanoid.WalkSpeed), root, humanoid
end
-- La course de ce pas (nil : pas de course) : cible, vitesse, point visé (sa place actuelle s'il a été vu au contrôle
-- d'il y a StoreCatch.SeenFresh s au plus, sinon le dernier endroit vu) et distance où il s'arrête (0 sur le joueur vu,
-- Inspect.ArriveDistance sur le dernier endroit vu).
GuardService._StoreRunFor = function(guard: Guard, rec: any, now: number): StoreRunStep?
	local target: Player? = rec.target
	if target == nil or rec.lastSeen == nil then
		return nil
	end
	local speed, root, humanoid = GuardService._StoreRunSpeed(guard, target)
	if speed == nil or root == nil or humanoid == nil then
		return nil
	end
	local cfg = GuardService._StoreRun.Catch()
	local fresh = rec.seen == true and now - rec.lastSeenAt <= cfg.SeenFresh
	local inspectCfg: any = if GuardService._Inspect then GuardService._Inspect.Config() else nil
	return {
		player = target,
		root = root,
		humanoid = humanoid,
		speed = speed,
		aim = if fresh then root.Position else rec.lastSeen,
		seen = fresh,
		keep = if fresh then 0 elseif inspectCfg and isPositiveNumber(inspectCfg.ArriveDistance) then inspectCfg.ArriveDistance else 1.5,
		steer = cfg.SteerInterval,
	}
end
-- Départ de la course (fin du Notice) : relevé du contact remis à neuf, ligne [VigieCourse].
GuardService._StoreRunStart = function(guard: Guard, rec: any, run: StoreRunStep, now: number)
	local states = GuardService._StoreRunStates
	local state = states[guard.model]
	if state == nil then
		state = {}
		states[guard.model] = state
	end
	GuardService._StoreRun.Forget(state)
	state.startedAt = now
	state.heldLogged = false
	local player: Player = run.player
	local zone = Zones[guard.zone]
	GuardService._StoreRun.Log("[VigieCourse]", string.format("%s : DÉPART, court droit sur %s à %.1f studs/s (trot %.1f, base %.1f, marche du joueur %.1f), à %.1f studs, %.2f s après l'avoir remarqué",
		guard.label, player.Name, run.speed, GuardService._Notice.Config().TrotSpeed, if zone then zone.GuardSpeed else -1, run.humanoid.WalkSpeed,
		flat(run.root.Position - guard.root.Position).Magnitude, now - rec.since))
end
-- Contact de la course (règle de la poursuite) : sur la place où le joueur voit le vigile (Guard/ClientView.Seen, quand
-- les vigiles le traversent ; sinon la vraie place et la portée du vigile), de face à la portée de contact, à l'épaule le
-- corps balayé, jamais à travers un mur (CatchReach.CanTouch). Touché : la capture d'un vigile de magasin (catch :
-- ragdoll, étourdissement, magasin fermé pour lui et sortie), rien à perdre. Rend true s'il est attrapé.
GuardService._StoreRunCatch = function(guard: Guard, rec: any, run: StoreRunStep, now: number): boolean
	local storeRun: any = GuardService._StoreRun
	local view: any = GuardService._ClientView
	local player: Player = run.player
	local targetRoot: BasePart = run.root
	local ghosted = view ~= nil and view.Active(targetRoot) == true
	local seenAt: Vector3 = if ghosted then view.Seen(guard.root, player, now) else guard.root.Position
	local catchDistance = Balance.Guard.CatchDistance
	local contactCfg = Chase.ClientView.ContactReach
	local front = if ghosted and isPositiveNumber(contactCfg) then math.min(contactCfg :: number, catchDistance) else catchDistance
	local states = GuardService._StoreRunStates
	local state = states[guard.model]
	if state == nil then
		state = { startedAt = now, heldLogged = false }
		states[guard.model] = state
	end
	local side: number = storeRun.SideReach(state, guard.model, front)
	local touch, how, distance = storeRun.Contact(state, seenAt, targetRoot.Position, front, side, now)
	if not touch then
		return false
	end
	local can = CatchReach.CanTouch(seenAt, targetRoot, rayParams)
	if not can then
		if state.wallLogAt == nil or now - state.wallLogAt >= 0.5 then
			state.wallLogAt = now
			storeRun.Log("[VigieCourse]", string.format("%s : contact de %s à %.1f studs refusé, un mur entre eux", guard.label, player.Name, distance))
		end
		return false
	end
	storeRun.Log("[VigieCourse]", string.format("%s : ATTRAPÉ (%s) %s à %.1f studs de la place où il voit le vigile (vrai vigile à %.1f, portée de face %.1f, épaule %.1f), course de %.2f s, sans objet : capture et sortie du magasin",
		guard.label, how, player.Name, distance, flat(targetRoot.Position - guard.root.Position).Magnitude, front, side, now - (state.startedAt or now)))
	log(`{guard.label} : {player.Name} attrapé sans objet ({how}, GuardStoreCatch)`)
	storeRun.Forget(state)
	GuardService._Notice.Reset(rec)
	GuardService._InspectReset(guard)
	guard.ejectFrom = nil
	guard.catchSeen, guard.catchHow = seenAt, how -- T-677 (CatchThrowForward) : lu par catch pour la projection
	catch(guard, player)
	return true
end
-- Jauge pleine de `target` pendant que le vigile court sur lui (GuardStoreCatch) : true, pas de poursuite d'intrus.
GuardService._StoreRunHolds = function(guard: Guard, target: Player, now: number): boolean
	local rec = GuardService._Notices[guard.model]
	if rec == nil or rec.phase == "Idle" or rec.target ~= target or GuardService._StoreRunFor(guard, rec, now) == nil then
		return false
	end
	local states = GuardService._StoreRunStates
	local state = states[guard.model]
	if state == nil then
		state = { startedAt = now, heldLogged = false }
		states[guard.model] = state
	end
	if state.heldLogged ~= true then
		state.heldLogged = true
		GuardService._StoreRun.Log("[VigieCourse]", `{guard.label} : jauge pleine de {target.Name} : il continue sa course pour l'attraper (pas de poursuite d'intrus)`)
	end
	return true
end
-- Cantin 08/12 (Features.GuardLostSearch, Guard/StoreRun) : la recherche d'un joueur repéré puis perdu (nil : coupée) :
-- vitesse (celle de la course sur ce joueur, sinon celle du trot), animation, distance au coin, durée du regard.
GuardService._SearchSpec = function(guard: Guard, player: Player?): any
	local storeRun: any = GuardService._StoreRun
	if storeRun == nil or GuardService._Notice == nil or not storeRun.SearchOn() then
		return nil
	end
	local s = storeRun.Search()
	local speed: number? = if player then (GuardService._StoreRunSpeed(guard, player)) else nil
	return {
		speed = speed or GuardService._Notice.Config().TrotSpeed,
		gait = s.Gait,
		standOff = s.StandOff,
		look = s.GiveUpTime,
		run = speed ~= nil,
	}
end
-- Cantin 08/12 (Features.GuardSignsV2, Config/Guards.Signs ; avec GuardStoreCatch et GuardLostSearch) : les signes du vigile
-- de ronde, par joueur du magasin, suivent exactement ce que fait le vigile (attribut GuardSign_<UserId>,
-- Shared/GuardService._WitnessGauge.SignAttributes ; WitnessController les montre à ce joueur seul) :
--   Calm     dans le magasin, pas vu : « ? » gris et vide ;
--   Spotted  vu dans la lumière : « ! » ; il court pour l'attraper (pas de jauge à remplir : Guard/Notice repris tout de
--            suite, _NoticeObserve) ;
--   Lost     perdu de vue : « ? » rouge plein qui se vide en Signs.LostSeconds s (GuardLostAt_<UserId>, heure du serveur ;
--            GuardLostFor sur le vigile) ; il court au dernier endroit vu puis cherche ; revu : Spotted ; vidé : Calm.
-- Remplace Guard/Readable.Control pour ce vigile (Seen, Searching, GaveUp) ; « ! » d'une poursuite (Wait, Chase) : inchangé.
GuardService._SignsV2On = function(): boolean
	local switch = GuardService._Switch
	local signs = (GuardService._GuardsCfg or {}).Signs
	return switch ~= nil and type(signs) == "table" and switch.On("GuardSignsV2") == true and switch.On("GuardStoreCatch") == true
		and switch.On("GuardLostSearch") == true
end
GuardService._SignLog = function(message: string)
	if IS_STUDIO then
		print(`[VigieSignes] {message}`)
	end
end
GuardService._SignsV2 = function(guard: Guard, _box: any, present: { [Player]: boolean }, now: number)
	local model = guard.model
	local states = GuardService._StoreRunStates
	local st = states[model]
	if st == nil then
		st = {}
		states[model] = st
	end
	local shown: { [Player]: string } = st.signs or {}
	st.signs = shown
	local rec = GuardService._Notices[model]
	local inspection = GuardService._Inspections[model]
	local lost: any = st.lost
	local seconds = GuardService._GuardsCfg.Signs.LostSeconds
	if model:GetAttribute("GuardLostFor") ~= seconds then
		model:SetAttribute("GuardLostFor", seconds)
	end
	local wanted: { [Player]: string } = {}
	for player in present do
		local sign = "Calm"
		if rec ~= nil and rec.phase ~= "Idle" and rec.target == player then
			sign = "Spotted"
		elseif lost ~= nil and lost.player == player and inspection ~= nil and inspection.phase ~= "Idle" and inspection.search == true then
			sign = "Lost"
		end
		wanted[player] = sign
	end
	for player, sign in wanted do
		if shown[player] ~= sign then
			local signName = GuardService._WitnessGauge.SignAttributes(player.UserId)
			model:SetAttribute(signName, sign)
			if sign == "Lost" then
				model:SetAttribute("GuardLostAt_" .. tostring(player.UserId), lost.serverAt)
			end
			GuardService._SignLog(string.format("%s : %s → %s (%s)", guard.label, player.Name, sign,
				if sign == "Spotted" then "« ! », il court pour l'attraper" elseif sign == "Lost" then string.format("« ? » rouge, %.1f s pour le retrouver", math.max(lost.deadline - now, 0)) else "« ? » gris"))
			shown[player] = sign
		end
	end
	for player in (table.clone(shown) :: { [Player]: string }) do
		if wanted[player] == nil then
			local signName = GuardService._WitnessGauge.SignAttributes(player.UserId)
			model:SetAttribute(signName, nil)
			model:SetAttribute("GuardLostAt_" .. tostring(player.UserId), nil)
			shown[player] = nil
		end
	end
end
GuardService._SignsV2Clear = function(guard: Guard)
	local st = GuardService._StoreRunStates[guard.model]
	local shown = if st then st.signs else nil
	if shown == nil or next(shown) == nil then
		return
	end
	for player in (table.clone(shown) :: { [Player]: string }) do
		local signName = GuardService._WitnessGauge.SignAttributes(player.UserId)
		guard.model:SetAttribute(signName, nil)
		guard.model:SetAttribute("GuardLostAt_" .. tostring(player.UserId), nil)
		shown[player] = nil
	end
	st.lost = nil
end

-- Cantin 08/12 (Features.GuardRunUnstick, Config/Guards.Unstick ; « il me voit, mais il reste bloqué contre une étagère,
-- il ne la contourne pas ») : course (ou trot) du vigile de ronde vers un joueur repéré, ligne droite barrée. Causes :
-- (1) le chemin n'était demandé que sans chemin en cours ou sur demande de Guard/Nav ; vers un joueur qui bouge, le
-- chemin vers son ancienne place était suivi jusqu'au bout, puis _NavMove gardait le vigile sur place (ligne barrée,
-- Hold) : arrêté, il n'avance plus, Guard/Nav ne le voit plus « bloqué » et ne demande rien ; (2) sans course, le trot
-- restait sur place devant le meuble. Allumé : chemin effacé (refait au prochain pas) quand la cible s'est éloignée de
-- RepathDistance studs du but du chemin, ou au bout du chemin ; immobile (moins de StuckDistance studs en StuckSeconds s)
-- alors qu'il court : chemin refait et ligne droite interdite ForceSeconds s. Rend nil coupé.
GuardService._Unstick = function(guard: Guard, goal: Vector3, now: number, running: boolean): any
	local switch = GuardService._Switch
	local cfg = (GuardService._GuardsCfg or {}).Unstick
	if switch == nil or type(cfg) ~= "table" or not switch.On("GuardRunUnstick") then
		return nil
	end
	local states = GuardService._StoreRunStates
	local st = states[guard.model]
	if st == nil then
		st = {}
		states[guard.model] = st
	end
	local u = st.unstick
	if u == nil or now - (u.at or 0) > 0.5 then
		u = { at = now, from = guard.root.Position, since = now, forcedUntil = 0, repaths = 0 }
		st.unstick = u
	end
	u.at = now
	-- (1) Chemin périmé : la cible a bougé, ou il est au bout.
	local waypoints = guard.waypoints
	local pathGoal = guard.pathGoal
	if waypoints ~= nil and ((pathGoal ~= nil and flat(goal - pathGoal).Magnitude > cfg.RepathDistance) or guard.waypointIndex > #waypoints) then
		guard.waypoints = nil
		guard.nextPathAt = math.min(guard.nextPathAt, now)
		u.repaths += 1
		GuardService._BlockLog(guard, now, string.format("chemin refait : la cible a bougé de %.1f studs (ou chemin fini)",
			if pathGoal then flat(goal - pathGoal).Magnitude else 0))
	end
	-- (2) Immobile alors qu'il court.
	local moving = guard.humanoid.WalkSpeed > 0.5
	if not moving or flat(guard.root.Position - u.from).Magnitude >= cfg.StuckDistance then
		u.from = guard.root.Position
		u.since = now
	elseif now - u.since >= cfg.StuckSeconds then
		u.from = guard.root.Position
		u.since = now
		u.forcedUntil = now + cfg.ForceSeconds
		guard.waypoints = nil
		guard.nextPathAt = math.min(guard.nextPathAt, now)
		local during: string = if running then " pendant sa course" else ""
		local stuckFor: number, forceFor: number = cfg.StuckSeconds, cfg.ForceSeconds
		GuardService._BlockLog(guard, now, string.format("BLOQUÉ %.1f s contre un obstacle%s : chemin refait, ligne droite interdite %.1f s", stuckFor, during, forceFor))
	end
	return { forced = now < u.forcedUntil }
end
-- Cantin 08/12 (Features.GuardStoreExitStop : « s'il t'a vu en train d'essayer de voler, mais que tu n'as rien volé […] il
-- te poursuit jusqu'à te faire sortir du magasin, seulement. Ensuite la porte grillagée se referme. Il te fait juste
-- sortir du magasin et ensuite il arrête, il rentre, il fait l'animation de base. Il ne faut pas qu'il lance son
-- animation d'épuisement […] c'est seulement pour les joueurs qui n'ont pas pris d'objet ») : le vigile de ronde court
-- (GuardStoreCatch) ou cherche (GuardLostSearch) un joueur ; à ce contrôle, ce joueur n'est plus compté dans le magasin
-- (`present`), son corps est hors du volume Bounds et de son seuil, et il ne porte rien : la course et la recherche
-- s'arrêtent tout de suite (aucune recherche dehors, aucune poursuite d'intrus, aucun « ! » dehors), il reprend sa ronde
-- à la marche, sans Tired ni Catch (_NoticeEnd : état Patrol). Le magasin se ferme pour ce joueur par la règle
-- d'aujourd'hui de StoreHeistService (entré puis sorti sans objet : rideau baissé pour lui jusqu'à la réouverture). Un
-- porteur : la poursuite d'aujourd'hui, inchangée (décidé sur « porte un objet » à ce contrôle). Rend true s'il s'arrête.
GuardService._ExitStop = function(guard: Guard, rec: any, box: any, present: { [Player]: boolean }, now: number): boolean
	local switch = GuardService._Switch
	local alert = GuardService._DayAlert
	if switch == nil or alert == nil or not switch.On("GuardStoreExitStop") or box == nil or box == false then
		return false
	end
	local st = GuardService._StoreRunStates[guard.model]
	local inspection = GuardService._Inspections[guard.model]
	local searching = inspection ~= nil and inspection.phase ~= "Idle" and inspection.search == true
	local player: Player? = if rec.phase ~= "Idle" then rec.target elseif searching and st ~= nil then st.searchPlayer else nil
	if player == nil or present[player] == true then
		return false
	end
	local root = bodyOf(player)
	if root == nil then
		return false
	end
	if alert.InBox(box, root.Position) or alert.AtSill(guard.store, box, root.Position) then
		return false -- pas compté pour une autre raison (cinématique, tutoriel) : rien ne change
	end
	local okCarry, carrying = pcall(CarryService.IsCarrying, player)
	if not okCarry or carrying == true then
		return false -- porteur : la poursuite d'aujourd'hui
	end
	GuardService._LetGo(guard, rec, inspection, st, searching, now)
	if IS_STUDIO then
		print(string.format("[VigieSortie] %s : %s est sorti du magasin sans objet : il s'arrête à la porte, rentre à la marche et reprend sa ronde (ni poursuite dehors ni épuisement)",
			guard.label, player.Name))
	end
	return true
end
-- Le vigile de ronde lâche le joueur qu'il suivait (Guard/Notice) et la recherche en cours (Guard/Inspect, `searching`) :
-- marche de ronde, chemin remis à neuf, signe « ? » rouge et joueur cherché oubliés (_ExitStop, _UnboxBlindStop).
GuardService._LetGo = function(guard: Guard, rec: any, inspection: any, st: any, searching: boolean, now: number)
	if rec.phase ~= "Idle" then
		GuardService._NoticeEnd(guard, rec, now)
	end
	if searching then
		GuardService._Inspect.Cancel(inspection)
		if GuardService._Nav then
			GuardService._Nav.Finish(guard, "Inspect", now)
		end
		local day = GuardService._DayPatrol
		setWalkSpeed(guard, if day then day.Speed() else Night.PatrolSpeed)
		guard.anims:Stop("Run")
		guard.pauseUntil = 0
		guard.pathToken += 1
		guard.waypoints = nil
		guard.progressPos = guard.root.Position
		guard.progressAt = now
		guard.nextPathAt = now
		guard.nextSteerAt = now
		if #guard.patrol > 1 then
			playGait(guard, "Walk")
		end
	end
	if st ~= nil then
		st.lost = nil
		st.searchPlayer = nil
	end
end
-- Clément 12/12 (L-806, Features.GuardBlindDuringUnbox ; Guard/UnboxBlind) : le joueur que le vigile de ronde suit, court
-- attraper ou cherche ouvre un colis (RevealProtected) : lâché tout de suite, la ronde reprend (_LetGo), comme s'il n'était
-- pas là ; il n'est déjà plus compté par le contrôle de _AlertTick. Rend true s'il le lâche. Coupé : false, comme avant.
GuardService._UnboxBlindStop = function(guard: Guard, rec: any, now: number): boolean
	local blind: any = GuardService._UnboxBlind
	if blind == nil then
		return false
	end
	local st = GuardService._StoreRunStates[guard.model]
	local inspection = GuardService._Inspections[guard.model]
	local player: Player? = blind.Target(rec, inspection, st)
	if player == nil then
		return false
	end
	local searching = inspection ~= nil and inspection.phase ~= "Idle" and inspection.search == true
	GuardService._LetGo(guard, rec, inspection, st, searching, now)
	log(`{guard.label} : {player.Name} ouvre un colis, il ne le voit plus et reprend sa ronde (GuardBlindDuringUnbox, L-806)`)
	return true
end

GuardService._BlockLog = function(guard: Guard, now: number, message: string)
	if not IS_STUDIO then
		return
	end
	local st = GuardService._StoreRunStates[guard.model]
	if st ~= nil and st.blockLogAt ~= nil and now - st.blockLogAt < 0.3 then
		return
	end
	if st ~= nil then
		st.blockLogAt = now
	end
	print(`[VigieBlocage] {guard.label} : {message}`)
end
-- Relevé [GuardNotice] : l'état du vigile pour ce joueur.
GuardService._NoticeStateOf = function(guard: Guard, gauge: any, player: Player, t: number): string
	if guard.state ~= "Patrol" then
		return if guard.state == "Wait" then "Call" else guard.state
	end
	local rec = GuardService._Notices[guard.model]
	if rec ~= nil and rec.phase ~= "Idle" then
		return rec.phase
	end
	local inspection = GuardService._Inspections[guard.model]
	if inspection ~= nil and inspection.phase ~= "Idle" then
		return "Inspect"
	end
	local alert = GuardService._DayAlert
	local fill = if alert ~= nil and alert.Stealth() then alert.FillOf(gauge, player, t) else gauge.fill
	return if fill > 0 then "Watch" else "Patrol"
end
-- `player` est-il dans la lumière de ce vigile (dans le cône et vu) ? Avec Guard/ConeMatch (Cantin 06/12) : le cône que son
-- écran montre (pose affichée, marge du corps) ; sinon la pose du serveur, comme avant.
GuardService._InLight = function(guard: Guard, player: Player, root: BasePart, humanoid: Humanoid): boolean
	local alert = GuardService._DayAlert
	-- L-941 (Features.GuardZoneLight) : la portée de la lampe de sa zone ; sans lampe (zone 1) : personne dans sa lumière.
	local gauge = GuardService._AlertGauges[guard]
	local range: number? = if gauge ~= nil then gauge.range else nil
	if range ~= nil and range <= 0 then
		return false
	end
	local eye = GuardService._EyeOf(guard)
	local look = guard.root.CFrame.LookVector
	local stealthOn = alert.Stealth()
	local match: any = if stealthOn then GuardService._ConeMatchOn() else nil
	if match then
		local inside, shownEye = match.Point(guard.model, player, root.Position, os.clock(), eye, look, true, range)
		return inside and GuardService._StealthSeesAt(shownEye, root.Position, root, humanoid)
	end
	return alert.InCone(look, root.Position - eye, range)
		and (if stealthOn then GuardService._StealthSees(guard, root, humanoid) else canSee(guard, root, humanoid))
end

-- L-602, discrétion (décision de Clément, 05/12 : « il nous braque à partir du moment où on a l'objet sur notre tête […]
-- ne pas être dans le radar du garde ») : appelé par onCarryStarted à la prise d'un objet sur le rayon. true = personne
-- ne part : alerte allumée, preneur ni poursuivi ni en tutoriel, magasin dont le seul vigile de jour en jeu fait sa ronde,
-- et ce vigile ne le voit pas (hors du cône de sa lampe, ou mur entre eux). L'objet est lié au magasin sans vigile ; le
-- vigile part s'il voit le porteur dans le magasin (_AlertTick) ; sorti sans être vu, aucun vigile de ce magasin ne le
-- poursuit. false (interrupteur coupé, aucun vigile de ronde, vigile déjà sorti, vu, tutoriel) : comme avant.
GuardService._StealthTake = function(player: Player, payload: any, store: Model): boolean
	local alert = GuardService._DayAlert
	if alert == nil or not alert.On() or chasedBy[player] ~= nil then
		return false
	end
	local patroller: Guard? = nil
	for _, other in guards do
		if other.alive and other.store == store and other.kind == "Day" and other.driver == nil and other.state ~= "Fade" then
			if other.state ~= "Patrol" or patroller ~= nil then
				return false -- un vigile déjà sorti (ou deux) : la règle d'avant
			end
			patroller = other
		end
	end
	local guard = patroller
	local root, humanoid = bodyOf(player)
	if guard == nil or root == nil or humanoid == nil then
		return false
	end
	local ok, override = pcall(GuardService.GetSpeedOverride, player, guard.zone)
	if ok and override ~= nil then
		return false -- tutoriel : inchangé
	end
	-- L-616 : vu = tout le corps pas masqué ; pendant la grâce B (fin de cinématique), il ne compte pas comme vu.
	-- Cantin 06/12 (Guard/ConeMatch) : dans la lumière = le même test que la jauge (_InLight).
	local visible = GuardService._InLight(guard, player, root, humanoid)
	if alert.Stealth() and GuardService._InGrace(player) then
		visible = false
	end
	if not hiddenFromNight(player) and visible then
		return false -- vu : il part tout de suite, comme avant
	end
	if linkable(payload) then
		bindLink(payload, store, nil)
		links[payload].carrier = player
	end
	GuardService._StealthItems[payload] = true
	log(`{player.Name} prend un objet de {store.Name} hors de la vue de {guard.label} : personne ne part (L-602)`)
	return true
end

-- Cantin (05/12, en jouant dans le DEV : « lorsque l'on choppe l'item, le vigile doit nous poursuivre, et là il continue
-- sa ronde » ; Features.ChaseOnTake / ChaseOnTakeDev, avec GuardAlert) : appelé par onCarryStarted à la prise d'un objet
-- sur le rayon, avant la discrétion (_StealthTake). true = traité : l'objet est lié au magasin et un vigile part pour
-- le porteur, vu ou pas (spawnForCarrier : réveil du vigile de ronde, SingleChaser et plafonds de 9.7 compris), à la fin
-- de la grâce de Guards.Stealth.CarryGrace posée par SetCarryGrace (fin de la cinématique) ; sans grâce en cours, tout
-- de suite. Au départ, revérifié : il porte toujours cet objet (spawnForCarrier) et aucun vigile de jour ne le poursuit
-- déjà (spawnGuard). false (coupé, alerte coupée, tutoriel) : la règle d'avant (discrétion de L-602).
GuardService._ChaseOnTake = function(player: Player, payload: any, store: Model): boolean
	local switch = GuardService._Switch
	local alert = GuardService._DayAlert
	if switch == nil or switch.On("ChaseOnTake") ~= true or alert == nil or not alert.On() then
		return false
	end
	local ok, override = pcall(GuardService.GetSpeedOverride, player, store:GetAttribute("Zone") :: any)
	if ok and override ~= nil then
		return false -- tutoriel : inchangé
	end
	-- Cantin 10/12 soir (Features.ChaseOnStoreExit) : pris sans être vu dans le magasin, il attend la sortie du porteur.
	if switch.On("ChaseOnStoreExit") == true and GuardService._DeferToExit(player, payload, store) then
		return true
	end
	if linkable(payload) then
		bindLink(payload, store, chasedBy[player]) -- déjà poursuivi par un vigile de jour : lié à celui-là
		links[payload].carrier = player
	end
	local delay = GuardService._GraceDelay(player) -- posé plus bas (grâce B)
	log(`{player.Name} prend un objet de {store.Name} : un vigile part dans {Format.short(delay)} s, vu ou pas (ChaseOnTake)`)
	if delay > 0 then
		task.delay(delay, spawnForCarrier, player, payload, store)
	else
		task.spawn(spawnForCarrier, player, payload, store)
	end
	return true
end

-- Cantin (10/12 au soir, Features.ChaseOnStoreExit, avec ChaseOnTake) : `position` est-elle dans le volume Bounds de
-- `store` ? Shared/StoreZone (Bounds cherché dans tout le magasin, comme la limite de vitesse) ; sans lui, sa pièce Bounds.
GuardService._InStoreBounds = function(store: Model, position: Vector3): boolean
	local zone = GuardService._StoreZone
	if zone ~= nil then
		return zone.Contains(position) == store
	end
	local box = Find.path(store, BOUNDS)
	return box ~= nil and box:IsA("BasePart") and insideBox((box :: BasePart).CFrame, (box :: BasePart).Size, position)
end
-- Appelé par _ChaseOnTake à la prise. true = le vigile attend : `player` est dans le volume Bounds de `store`, aucun
-- vigile de jour ne le poursuit déjà, et aucun vigile de ronde de ce magasin ne le voit (_InLight : lampe, cône, mur ;
-- pendant la grâce B, pas vu, comme _StealthTake). L'objet est lié au magasin sans vigile ; _AlertTick le fait partir
-- s'il voit le porteur dans le magasin (règle du porteur vu) ; _ExitWatchTick à la sortie. false : la règle de
-- ChaseOnTake (vu, déjà poursuivi, hors du magasin, sans corps).
GuardService._DeferToExit = function(player: Player, payload: any, store: Model): boolean
	if chasedBy[player] ~= nil then
		return false
	end
	local root, humanoid = bodyOf(player)
	if root == nil or humanoid == nil or not GuardService._InStoreBounds(store, root.Position) then
		return false
	end
	local alert = GuardService._DayAlert
	local graced = alert.Stealth() and GuardService._InGrace(player)
	if not graced and not hiddenFromNight(player) then
		for _, guard in guards do
			if guard.alive and guard.store == store and guard.kind == "Day" and guard.driver == nil and guard.state == "Patrol"
				and GuardService._InLight(guard, player, root, humanoid) then
				return false -- vu : il part tout de suite, comme avant
			end
		end
	end
	if linkable(payload) then
		bindLink(payload, store, nil)
		links[payload].carrier = player
	end
	GuardService._ExitWatch[payload] = { player = player, store = store }
	log(`{player.Name} prend un objet de {store.Name} sans être vu : le vigile partira à sa sortie du magasin (ChaseOnStoreExit)`)
	return true
end
-- onLinkedPickup (objet lié repris au sol, sans vigile lié ni poursuivant) : avec ChaseOnTake et ChaseOnStoreExit, la
-- même règle qu'à la prise (_DeferToExit) ; hors du magasin, vu, tutoriel, coupé : false, la reprise d'avant.
GuardService._DeferPickup = function(player: Player, payload: any, store: Model): boolean
	local switch = GuardService._Switch
	local alert = GuardService._DayAlert
	if switch == nil or switch.On("ChaseOnTake") ~= true or switch.On("ChaseOnStoreExit") ~= true or alert == nil or not alert.On() then
		return false
	end
	local ok, override = pcall(GuardService.GetSpeedOverride, player, store:GetAttribute("Zone") :: any)
	if ok and override ~= nil then
		return false -- tutoriel : inchangé
	end
	return GuardService._DeferToExit(player, payload, store)
end
-- À chaque pas (step), tant qu'un objet attend : l'entrée s'efface si le porteur est parti, ne porte plus cet objet
-- (posé, perdu, rangé, revenu au rayon) ou est déjà poursuivi par un vigile de jour (vu dans le magasin). Porteur sorti
-- du volume Bounds (porte ou vitre), ou interrupteur coupé entre-temps : le vigile part comme à la prise avec
-- ChaseOnTake (spawnForCarrier : vigile de ronde réveillé là où il est, SingleChaser et plafonds compris), après ce qui
-- reste de la grâce B.
GuardService._ExitWatchTick = function()
	local watch = GuardService._ExitWatch
	local switch = GuardService._Switch
	local on = switch ~= nil and switch.On("ChaseOnStoreExit") == true
	for payload, entry in watch do
		local player: Player, store: Model = entry.player, entry.store
		if player.Parent ~= Players or store.Parent == nil or CarryService.GetPayload(player) ~= payload or chasedBy[player] ~= nil then
			watch[payload] = nil
			continue
		end
		local root = bodyOf(player)
		if on and (root == nil or GuardService._InStoreBounds(store, root.Position)) then
			continue
		end
		watch[payload] = nil
		local delay = GuardService._GraceDelay(player)
		log(`{player.Name} sort de {store.Name} avec l'objet : un vigile part dans {Format.short(delay)} s (ChaseOnStoreExit)`)
		if delay > 0 then
			task.delay(delay, spawnForCarrier, player, payload, store)
		else
			task.spawn(spawnForCarrier, player, payload, store)
		end
	end
end

-- L-616 (Cantin, 05/12 : braquage sous surveillance ; Features.StoreStealth, avec GuardAlert ; vigile de magasin de jour
-- seulement, la nuit garde canSee). La lampe dit vrai : détection et faisceau partent du HumanoidRootPart, vers son
-- avant, à Alert.Range studs, dans le demi-angle Alert.ConeAngle en 3D (Guard/DayAlert.InCone et sa SpotLight).
-- Vu tant qu'un obstacle ne masque pas tout le corps : un des trois rayons (torse, genou, tête) libre suffit ; un
-- comptoir bas qui ne coupe que le rayon du genou ne cache plus le torse éclairé.
GuardService._StealthSees = function(guard: Guard, targetRoot: BasePart, targetHumanoid: Humanoid): boolean
	-- La lentille de sa lampe en main, sinon son HumanoidRootPart.
	return GuardService._StealthSeesAt(GuardService._EyeOf(guard), targetRoot.Position, targetRoot, targetHumanoid)
end
-- Le même test depuis `from` vers le corps du joueur posé en `to` (place de son HumanoidRootPart) : Guard/ConeMatch
-- (Cantin 06/12) le tire depuis la lentille de la pose affichée, vers chaque sous-contrôle du trajet.
GuardService._StealthSeesAt = function(from: Vector3, to: Vector3, targetRoot: BasePart, targetHumanoid: Humanoid): boolean
	if clearLine(from, to) then
		return true
	end
	local targetHeight = targetHumanoid.HipHeight + targetRoot.Size.Y / 2
	if clearLine(from, to - Vector3.new(0, targetHeight - KNEE_HEIGHT, 0)) then
		return true
	end
	local character = targetRoot.Parent
	local head = if character then character:FindFirstChild("Head") else nil
	local top = if head and head:IsA("BasePart") then to + (head.Position - targetRoot.Position) else to + Vector3.new(0, targetRoot.Size.Y, 0)
	return clearLine(from, top)
end
-- Relevé [GuardNotice] seulement : ce qui arrête chacun des trois rayons (« torse>Nom complet; genou>…; tête>… »).
GuardService._StealthBlockers = function(from: Vector3, to: Vector3, targetRoot: BasePart, targetHumanoid: Humanoid): string
	local targetHeight = targetHumanoid.HipHeight + targetRoot.Size.Y / 2
	local character = targetRoot.Parent
	local head = if character then character:FindFirstChild("Head") else nil
	local top = if head and head:IsA("BasePart") then to + (head.Position - targetRoot.Position) else to + Vector3.new(0, targetRoot.Size.Y, 0)
	local function stopped(name: string, at: Vector3): string
		local direction = at - from
		local hit = if direction.Magnitude < 1e-3 then nil else Workspace:Raycast(from, direction, rayParams)
		return name .. ">" .. (if hit then hit.Instance:GetFullName() else "libre")
	end
	return stopped("torse", to) .. "; " .. stopped("genou", to - Vector3.new(0, targetHeight - KNEE_HEIGHT, 0)) .. "; " .. stopped("tête", top)
end
-- Grâce B (Cantin, 05/12) : [Player] = os.clock de fin ; posée par StoreHeistService à la fin de la cinématique.
GuardService._Grace = setmetatable({}, { __mode = "k" }) :: any
GuardService._InGrace = function(player: Player): boolean
	local untilAt = GuardService._Grace[player]
	if untilAt == nil then
		return false
	end
	if os.clock() >= untilAt then
		GuardService._Grace[player] = nil
		return false
	end
	return true
end
-- Cantin 18/12 (Features.GuardGraceAfterFilm / …Dev, Guards.Stealth.FilmGrace ; « après qu'on est sorti de l'animation du
-- colis, environ 1,5 seconde d'invincibilité [...] si la personne arrive à sortir dans les 1,5 s, elle se fait quand même
-- poursuivre ») : allumé, la grâce B posée à la fin du film d'ouverture dure au moins FilmGrace s (ni jauge, ni « ? », ni
-- départ parce qu'un vigile de jour le voit ; pas repéré par un vigile de nuit) et ne retarde plus aucun départ : sorti du
-- magasin avec l'objet (ChaseOnStoreExit) ou pris hors de son magasin, le vigile part tout de suite, comme sans grâce.
-- Coupé : CarryGrace seule, comme avant.
GuardService._FilmGraceOn = function(): boolean
	local switch = GuardService._Switch
	return switch ~= nil and switch.On("GuardGraceAfterFilm") == true
end
-- Secondes avant le départ d'un vigile pour ce porteur (prise, sortie) : ce qui reste de la grâce B ; 0 avec GuardGraceAfterFilm.
GuardService._GraceDelay = function(player: Player): number
	local untilAt = GuardService._Grace[player]
	if type(untilAt) ~= "number" or GuardService._FilmGraceOn() then
		return 0
	end
	return math.max(untilAt - os.clock(), 0)
end
function GuardService.SetCarryGrace(player: Player)
	local alert = GuardService._DayAlert
	if alert == nil or not alert.Stealth() then
		return
	end
	local stealth = alert.StealthConfig()
	local seconds = if stealth and type(stealth.CarryGrace) == "number" then stealth.CarryGrace else 0
	if GuardService._FilmGraceOn() and stealth and type(stealth.FilmGrace) == "number" then
		seconds = math.max(seconds, stealth.FilmGrace)
	end
	if seconds > 0 then
		GuardService._Grace[player] = os.clock() + seconds
		log(`{player.Name} : grâce de {seconds} s après la cinématique (L-616)`)
	end
end
-- `player` est-il dans la lumière d'un vigile de jour de `store` (lampe allumée, dans le cône, vu) ? (L-616 : pas
-- d'ouverture de colis sous la lampe.)
function GuardService.IsInGuardLight(player: Player, store: Model): boolean
	local alert = GuardService._DayAlert
	if alert == nil or not alert.Stealth() or (GuardService._Sleep and GuardService._Sleep.Blocks()) then
		return false -- Cantin 13/12 (Guard/Sleep) : vigiles endormis, leur lampe n'éclaire personne
	end
	local root, humanoid = bodyOf(player)
	if root == nil or humanoid == nil or hiddenFromNight(player) then
		return false
	end
	for guard, gauge in GuardService._AlertGauges do
		if guard.alive and guard.store == store and gauge.lampOn and GuardService._InLight(guard, player, root, humanoid) then
			return true
		end
	end
	return false
end

function GuardService.Start()
	-- La reconstruction d'une vitrine de magasin attend le retour de ses vigiles (StoreReadyToReopen).
	-- require au démarrage et protégé : sans WindowService (bancs), le vigile marche comme avant.
	local okWindow, windowApi = pcall(function(): any
		return require(script.Parent.WindowService) :: any
	end)
	local WindowService: any = if okWindow then windowApi else nil
	if WindowService then
		pcall(WindowService.AddRebuildGate, function(_windowId: string, model: Model?): boolean
			if model == nil or not model:HasTag("NPCStore") then
				return true
			end
			return GuardService.StoreReadyToReopen(model)
		end)
	end
	if GuardService._PathAvoid then
		GuardService._PathAvoid.Start() -- f70c3 : modificateurs sur les présentoirs bas des magasins PNJ
	end
	if GuardService._ShutterPass then
		GuardService._ShutterPass.Start() -- a599 : rideau et porte traversés par les vigiles (GuardThroughShutter)
	end
	if GuardService._Sleep then
		-- Cantin 13/12 : abandon, arrêt, et fin d'une capture en cours (retour) des vigiles endormis.
		GuardService._Sleep.Bind(GuardService, giveUp, stop, releaseFollow, startReturn)
	end
	if GuardService._Invisible then
		GuardService._Invisible.Bind(giveUp) -- L-832 : abandon d'une cible devenue invisible sans objet
	end
	CarryService.OnCarryStarted(onCarryStarted)
	CarryService.OnCarryEnded(onCarryEnded)
	CarryService.OnDropExpired(onDropExpired)
	-- L-135 point 5 (Clément, 2026-11-14) : tombé dans le magasin d'où vient l'objet (coup de
	-- batte, capture…), il revole sur son rayon au lieu de tomber (même règle que la capture, inItsStore).
	local setCheck = CarryService.SetBackToShelfCheck
	if setCheck then
		setCheck(inItsStore)
	end
	RunService.Heartbeat:Connect(step)
	Players.PlayerRemoving:Connect(function(player: Player)
		local guard = chasedBy[player]
		if guard then
			giveUp(guard, "départ du joueur")
		end
		local nightGuard = nightChasedBy[player]
		if nightGuard then
			giveUp(nightGuard, "départ du joueur")
		end
		local driverGuard = driverChasedBy[player]
		if driverGuard then
			giveUp(driverGuard, "départ du joueur")
		end
		stunTokens[player] = nil
		chaseSent[player] = nil
		caughtAtNight[player] = nil
	end)
	-- Prépare le rig de remplacement dès le démarrage : le premier vigile apparaît sans attendre.
	task.spawn(getFallback)
end

return GuardService
