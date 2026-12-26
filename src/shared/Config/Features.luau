--!strict
-- À LIRE D'ABORD (audit du 13/12, K3) : la valeur écrite dans ce fichier (X = true ou X = false) est celle de la PROD et fait
-- foi. Un ancien commentaire « éteint en PROD (décision C2) » ou « false (règle C2) » sur une ligne X = true est dépassé : la
-- fonction est allumée (la règle C2 ne vaut que pour un interrupteur neuf, false tant que son test humain n'est pas passé).
-- La variante XDev n'allume dans le DEV (et TEST, LAB) que ce qui est false en PROD ; avec X = true, XDev = true n'ajoute rien.
-- Interrupteurs des fonctions pas encore livrées (DEV-021 ; décision d'Ironix du 2026-11-07,
-- liaison L-026). false = la fonction n'existe pas encore : ses éléments d'UI sont cachés
-- (HudController). Repasser un interrupteur à true suffit à les réafficher, tels que Clément
-- les a posés (le code ne force jamais Visible = true). NightCycle coupe aussi son service serveur (NightCycleService)
-- et le ciel animé (SkyController). Le retour base (DEV-045, ReturnToBase) est retiré du code (a438, 24/11).
-- TruckEvent n'a pas d'UI : false coupe TruckEventService (aucun camion) et TruckController.
-- RobuxShop coupe aussi toute la boutique Robux (DEV-100) : MonetizationService (ni gamepass, ni bonus de
-- revenus, ni effet ; a485 : ProcessReceipt reste branché et garde chaque reçu pour plus tard, NotProcessedYet) et
-- RobuxShopController (écran UI_RobuxShop, comptoir).
-- Aperçus (L-071, décision de Clément du 2026-11-08 : les boutons Shop, Index et Rebirth du HUD sont
-- visibles dès maintenant) : RobuxShopPreview montre le bouton Shop et ouvre UI_RobuxShop en vitrine
-- tant que RobuxShop est false (RobuxShopController : aucun achat, aucun appel à MarketplaceService ;
-- le serveur reste coupé). Index passe à true (L-071) : l'index est codé par IndexController.
-- a438 (24/11, lot 5 du check-up a417, R1 et R9) : retirés avec leur ancien chemin, car toujours dans le même état
-- depuis longtemps : RebirthPreview (inutile depuis Rebirth = true), SingleBoxReveal (l'ouverture et les mutations de
-- taille d'avant la vague 62), NewAuras (la boutique des 6 anciennes auras ; leur migration reste), RebirthTools
-- (outils de renaissance d'a407, coupés en fusion98 : L-173, plus d'outil à la renaissance) et ReturnToBase.

local DeepFreeze = require(script.Parent.DeepFreeze)

local Features = {
	RobuxShop = true, -- MAJ 1, boutique Robux (5.9) : UI_HUD.RobuxShopButton, MonetizationService, RobuxShopController
	RobuxShopPreview = true, -- L-071 : avec RobuxShop à false, UI_HUD.RobuxShopButton visible et UI_RobuxShop en vitrine (aucun achat)
	RobuxCrate = true, -- 18/12 : rallumée (Cantin : « tu réactives dans le dev et je teste l'achat réel »), DEV et PROD (plus de différence) -- vague 63 (L-200, L-204) : caisse exclusive de UI_RobuxShop_v2 (Monetization.Crate) ; false = section Crate cachée (contenu et chances pas décidés)
	RobuxCrateDev = true, -- a294 (validé par Cantin, 21/11) : la caisse exclusive allumée dans le jeu DEV seulement (Config/ProductIds.IsDev, Monetization.Crate.Live), même boutique coupée ; PROD : RobuxCrate seul (false = cachée, invendue)
	-- Cantin (06/12 : « les boutons de catégories du shop sont parfois cliquables sans que l'action ne se passe ») : un
	-- bouton rangé par un layout (onglets Tabs.*Tab de UI_RobuxShop_v2 : UIListLayout centré) est recentré par le layout
	-- quand Press = Squash le réduit à 0,75 ; Motion prenait ce déplacement pour une liste qui défile et refusait le clic
	-- relâché dans le bord écrasé (ClickZone). Allumé : pour un bouton rangé par un layout, Motion juge le défilement sur
	-- son parent (et la CanvasPosition de la liste), plus sur le bouton (UI/Motion, lu à chaque relâché : LiveFeatures.Hot).
	-- Aucun visuel ne change. Allumé en PROD (true fait foi) ; false = comme avant (bord de l'onglet sans effet).
	ShopTabHitFix = true,
	ShopTabHitFixDev = true, -- la même chose dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev)
	Index = true, -- MAJ 2, index des objets : UI_HUD.IndexButton (L-071 : visible dès maintenant, IndexController)
	Rebirth = false, -- MAJ 3, renaissance (DEV-120, codée en V0 vague 51 : RebirthService, remote Rebirth) : UI_HUD.RebirthButton ; true depuis la vague 72 (a244 ; L-216 point 5, L-231 : au lancement, décision de Cantin)
	NightCycle = true, -- DEV-047, cycle jour/nuit (5.12) : UI_HUD.NightCountdown, NightCycleService, SkyController
	AntiCheat = true, -- DEV-060, contrôle des déplacements (9.6, Config/AntiCheat) : false coupe AntiCheatService (Allow et Verify ne font rien), aucune UI
	TruckEvent = true, -- L-049, événement camion (Config/TruckEvent) : TruckEventService, TruckController
	Settings = true, -- L-095 point 2, réglages : UI_HUD.SettingsButton (montré par SettingsController) et écran UI_Settings ; à false, les réglages sauvegardés s'appliquent quand même (sons, effets)
	-- a443 (Cantin, 24/11 : refonte de la poursuite, fiche docs/references/Poursuite.md) : poursuite « V3 » (Config/Chase.V3,
	-- server/Services/Guard/ChaseLaw, Shared/ChaseV3) : distance de croisière, retour en une seule loi, vigile plus rapide
	-- à vitesse constante, éjection à la capture, image du vigile toujours derrière le joueur. Interrupteur PROD (partout) : true ; false = la poursuite d'avant, intacte.
	-- GuardChaseV2 (vague 45) est retiré : toujours à true depuis le 14/11, son chemin est la règle (check-up, R9).
	ChaseV3 = true,
	-- a443 : la même chose allumée dans le jeu DEV seulement (Config/ProductIds.IsDev), comme les autres nouveautés.
	ChaseV3Dev = true,
	-- 28/11 (Cantin : « le vigile court sur le joueur environ 1 seconde puis l'attrape, même s'il n'est pas encore tout
	-- près » ; capture seulement au contact) : portée de contact de la capture vue par le joueur (Chase.ClientView.
	-- ContactReach, 3 au lieu de 4 ; GuardService) et écarts resserrés (StandOff, AnnounceMax, Display.MinGap,
	-- V3.ContactHold.Reach), lus au chargement de Config/Chase. Interrupteur PROD (partout) : true ; false = la capture d'avant (portée du vigile, 4 studs).
	ChaseContactReach = true,
	-- La même chose allumée dans le jeu DEV seulement (Config/ProductIds.IsDev).
	ChaseContactReachDev = true,
	-- 01/12 (Cantin et le conseiller : essai DEV en zone 3 ; Chase.V3.Ramp, Guard/ChaseRamp) : sous le panneau, rampe de
	-- rapprochement du vigile de magasin de jour en V3, après le début de la croisière stable (Gain × (1 − r) à pleine
	-- course, r = Speed affichée ÷ panneau ; 0,5 × : 7,5 studs/s). Au panneau et au-dessus, rien ne change (option A).
	-- Proposition à trancher par Cantin après l'essai : allumé en PROD (true fait foi).
	ChaseRamp = true,
	-- La même chose allumée dans le jeu DEV seulement (Config/ProductIds.IsDev).
	ChaseRampDev = true,
	-- 03/12 (Cantin : « à même différence de speed, le vigile doit nous attraper environ 2 fois plus tôt ») : sous le
	-- panneau seulement (Speed affichée < panneau de la zone), le rapprochement du vigile de magasin de jour en V3 (loi
	-- et rampe) est multiplié par Chase.V3.CloseFactor (2). Au panneau et au-dessus, rien ne change. PROD : true.
	ChaseCloseFactor = true,
	-- La même chose allumée dans le jeu DEV seulement (Config/ProductIds.IsDev).
	ChaseCloseFactorDev = true,
	-- Cantin (07/12 : « quand je fais demi-tour, je veux qu'il vienne à ma rencontre […] si je reviens légèrement sur sa
	-- gauche, je veux le voir faire les quelques pas de côté qui me ferment le passage ») : poursuite V3 du vigile de
	-- magasin de jour, voleur qui revient vers lui (Shared/ChaseIntercept, Guard/Intercept, Config/Chase.Intercept). Le
	-- changement de direction est reconnu après Intercept.ConfirmSeconds s ; le vigile vise alors un point de rendez-vous
	-- devant lui (plus la position estimée, qui passait derrière lui avant le croisement) et garde sa vitesse ; son image
	-- chez le joueur poursuivi (GuardViewController) et la place que le serveur juge font le même pas de côté vers la
	-- course du voleur (SideStepMax studs au plus) ; au croisement, la capture se mesure sur le corps du vigile (de face :
	-- la portée de contact, inchangée ; à l'épaule : sa demi-largeur réelle, bras compris, plus celle du joueur). La
	-- portée de capture hors croisement ne change pas. Lu à chaque pas (Shared/LiveFeatures). Allumé en PROD (true fait foi) ; false = la poursuite d'avant, exactement.
	ChaseIntercept = true,
	-- La même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	ChaseInterceptDev = true,
	-- Cantin (07/12 : « quand je m'arrête, je veux qu'il termine sa charge. En terrain dégagé, il doit arriver sur moi et
	-- m'attraper au contact visible ») : poursuite V3 du vigile de magasin de jour, voleur à l'arrêt (Guard/StopCatch,
	-- Config/Chase.StopCatch). La capture est décidée quand elle arrivera chez le joueur au moment où il verra le vigile au
	-- contact (place du vigile ClientView.DisplaySeconds s plus tôt), au lieu d'attendre tout le retard compensé (0,22 s
	-- + 2 × ping de moins) ; près d'un rayon, du même côté que lui, le vigile finit son approche tout droit ; sa vitesse
	-- horizontale juste avant le freinage est relevée (journal, et projection du ragdoll si StopCatch.ThrowWithCharge).
	-- Lu à chaque pas (Shared/LiveFeatures). Allumé en PROD (true fait foi) ; false = la capture d'avant, exactement.
	ChaseStopCatch = true,
	-- La même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	ChaseStopCatchDev = true,
	-- Cantin (07/12 soir : « je veux qu'il cherche systématiquement à me couper la route dès que je tourne, quelle que
	-- soit la largeur de mon virage […] Aucun type de crochet ne doit garantir l'esquive ») : poursuite d'interception à
	-- courte distance du vigile de magasin de jour en V3, pour un voleur qui porte un objet (l'intrus sans objet garde la
	-- poursuite d'aujourd'hui) (Shared/ChaseClose, Guard/Close, Config/Chase.Close). Dès que le
	-- voleur tourne, revient ou s'arrête à portée (Close.RangeFactor × la distance de croisière), le vigile qu'il voit
	-- (un « fantôme » calculé de la même façon chez lui et sur le serveur) poursuit le point d'interception de sa course,
	-- avec la vitesse du duel et une accélération bornée, sans plafond de largeur ; le vrai vigile court vers la place où
	-- ce fantôme sera ; la capture se juge au contact du corps du fantôme, jamais à travers un mur ni un rayon ; plus de
	-- distance de croisière ni d'arrêt net anticipé devant un voleur arrêté ou qui tourne (charge jusqu'au contact). La
	-- fuite en ligne droite garde la loi V3, inchangée. Allumé, il REMPLACE ChaseIntercept (le pas de côté plafonné du
	-- 07/12 après-midi, qui reste la base de repli quand celui-ci est coupé). Lu à chaque pas (Shared/LiveFeatures).
	-- Allumé en PROD (true fait foi).
	ChaseCloseIntercept = true,
	-- La même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	ChaseCloseInterceptDev = true,
	-- Cantin (08/12, après T-619 : « quand je commence un crochet par la droite, son corps va être à 90° vers la droite et
	-- il court vers moi à 90°. Il faut juste qu'il me regarde tout le temps. Ne change rien à comment il bouge : c'est
	-- vraiment le visuel qui est buggé ») : pendant la poursuite V3 (attribut ChaseLaw du vigile), chez le joueur
	-- poursuivi, le corps affiché du vigile regarde toujours ce joueur, en lacet seulement, tourné d'au plus
	-- Chase.Close.TurnRate degrés par seconde (GuardViewController). Avant, le corps du fantôme regardait sa course (vers
	-- le point d'interception, sur le côté) et, sans fantôme ni écart, le corps gardait l'avant du vrai vigile (sa marche
	-- vers le point visé devant le joueur). Visuel seulement : place affichée, place jugée, trajectoire, vitesse et
	-- capture inchangées au bit près. Lu à chaque image (Shared/LiveFeatures). Allumé en PROD (true fait foi) ; false =
	-- l'orientation d'avant, exactement.
	ChaseFaceThief = true,
	-- La même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	ChaseFaceThiefDev = true,
	-- Cantin (08/12, vidéo du DEV, poursuite de 0:38 à 0:43 : « sur la route dégagée, de petits changements gauche-droite
	-- font pivoter le vigile et donnent l'impression qu'il freine puis repart […] je veux qu'un petit écart entraîne une
	-- correction fluide, qu'un vrai crochet lui fasse prendre l'intérieur du virage quelle que soit sa largeur, et que si je
	-- reviens droit sur lui à portée, il me coupe la route et m'attrape naturellement ») : avec ChaseCloseIntercept, un écart
	-- de cap n'engage le fantôme d'interception que s'il tient Chase.Close.Smooth.HoldSeconds s du même côté, et le cap de
	-- référence ne suit la course qu'après StraightSeconds s sans tourner (Shared/ChaseClose, même calcul chez le client et
	-- sur le serveur) : un zigzag bref ne fait plus basculer le point visé ni la vitesse du duel d'un côté à l'autre ; le
	-- retour droit sur lui et le demi-tour engagent tout de suite, comme avant. Au lâcher du fantôme, la vitesse du vrai
	-- vigile ne retombe plus d'un coup à celle de la loi V3 (au plus Smooth.Decel studs/s², DecelSeconds s ;
	-- GuardService._SmoothLaw). Lu à chaque pas (Shared/LiveFeatures). Allumé en PROD (true fait foi) ; false = la poursuite
	-- d'aujourd'hui, exactement.
	ChaseCloseSmooth = true,
	-- La même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	ChaseCloseSmoothDev = true,
	-- Cantin (08/12 : « quand un vigile revient après nous avoir attrapés dehors, sa marche saccade ») : retour d'un vigile de
	-- jour vers sa réserve (GuardService.walkHome) : sa vue du but qui clignote (rayons au bord d'une porte ou d'un mur) ne
	-- l'arrête plus. Avant, chaque passage de « je vois le but » (tout droit, chemin effacé) à « je ne le vois plus » (chemin
	-- en calcul, aucun point à suivre) le stoppait une image et coupait sa marche (Walk arrêtée puis relancée). Allumé : il
	-- garde le dernier point visé tant qu'un chemin est en calcul ou que le but a été vu il y a moins de
	-- Guards.ReturnSmooth.KeepSeconds s, et il ne repasse tout droit qu'après DirectSeconds s de vue continue.
	-- Lu à chaque pas (Shared/LiveFeatures). Allumé en PROD (true fait foi) ; false = le retour d'aujourd'hui, exactement.
	GuardReturnSmooth = true,
	-- La même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	GuardReturnSmoothDev = true,
	-- Cantin 10/12 (bug 2 de docs/claude/notes/2026-12-10_poursuite-bugs.md : après une capture, l'objet repris, le même
	-- vigile repartait à 92 puis 139 studs/s et traversait l'écran) : poursuite V3 du vigile de magasin de jour (Guard/ChaseResume,
	-- Config/Chase.Resume) : à la reprise, l'écart créé par la projection n'est plus rattrapé d'un bond (pas de surplus du
	-- retour de la loi avant la distance de croisière ; même attente de départ, Chase.StartDelay) ; toute la poursuite, sa
	-- vitesse est plafonnée à Resume.ZoneCapFactor × la vitesse de zone (jamais sous la marche du voleur), fantôme
	-- d'interception excepté. Lu à chaque pas (Shared/LiveFeatures). Allumé en PROD (true fait foi) ; false = la poursuite
	-- d'aujourd'hui, exactement.
	ChaseResumeCalm = true,
	-- La même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	ChaseResumeCalmDev = true,
	-- Cantin 10/12 (bug 3 : « pas de chemin jusqu'à la réserve (passage fermé) », puis « s'efface (retour trop long) » sous
	-- les yeux du joueur et réapparaît dans le magasin) : avec GuardThroughShutter, le rideau et la porte de chaque magasin
	-- PNJ reçoivent un PathfindingModifier PassThrough (Guard/ShutterPass) : le chemin du retour passe le rideau baissé ; et
	-- un vigile de jour qui rentre ne s'efface plus (rentré à la porte, retour trop long, bloqué, sans chemin) tant qu'un
	-- joueur le voit (GuardService._ReturnFade), au plus 2 × le délai du retour. Lu toutes les 2 s et à chaque pas du retour
	-- (Shared/LiveFeatures). Allumé en PROD (true fait foi) ; false = le retour d'aujourd'hui, exactement.
	-- T-677 (Cantin 10/12 soir, « il disparaît sous mes yeux ») : un vigile qui rentre en avançant ne s'efface plus en route
	-- avant 2 × le délai du retour, vu ou pas (il rentre à pied) ; une pièce invisible ne cache plus le vigile.
	GuardReturnThroughShutter = true,
	-- La même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	GuardReturnThroughShutterDev = true,
	-- Cantin 10/12 (bug 4 : « direction = élan du porteur, écart de 162° avec du vigile vers le joueur ») : avec CatchThrowV2,
	-- la projection d'un porteur attrapé en revenant vers le vigile ne part plus vers le vigile ni derrière lui : la part de
	-- son élan tournée vers le vigile est retournée (Guard/CatchRagdoll.Forward), la part de côté gardée ; jamais plus de 90°
	-- de « du vigile vers le joueur ». Lu à chaque capture (Shared/LiveFeatures). Allumé en PROD (true fait foi) ; false = la
	-- projection d'aujourd'hui, exactement.
	-- T-677 (Cantin 10/12 soir, demi-tour vers le vigile : « projeté vers lui ou derrière lui ») : « du vigile vers le
	-- joueur » se mesure depuis la place jugée au contact (au même instant que la position reçue du porteur), plus depuis le
	-- vrai vigile au présent ni le fantôme prévu ; capture « croisé » : la course du vigile sur le porteur (GuardService._ThrowFrom).
	CatchThrowForward = true,
	-- La même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	CatchThrowForwardDev = true,
	-- Cantin 11/12 (« le vigile se téléporte quand il m'attrape ») : chez le joueur attrapé, avec ChaseCloseIntercept, le
	-- fantôme tenu Chase.Close.HoldSeconds s après la capture vise la place du joueur AU MOMENT de la capture (figée), plus
	-- sa place actuelle (il est projeté en ragdoll à 45-100 studs : le fantôme partait à sa suite, puis revenait d'un coup
	-- sur le vrai vigile) ; après la capture, l'image rejoint le vrai vigile à Close.CatchReturnSpeed studs/s au plus (plus
	-- de retour à écart × 6 studs/s), sans suivre le joueur projeté (Shared/GuardView), et le corps affiché revient à l'avant
	-- du vrai vigile à Close.TurnRate degrés/s au plus (plus de rotation sèche à la fin de ChaseFaceThief). Client seulement
	-- (GuardViewController, affichage) : place jugée et capture du serveur inchangées. Lu à chaque image
	-- (Shared/LiveFeatures). Allumé en PROD (true fait foi) ; false = l'image d'aujourd'hui, exactement.
	ChaseCatchHoldFix = true,
	-- La même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	ChaseCatchHoldFixDev = true,
	-- Cantin (08/12 : « le point d'interrogation un peu gris apparaît lorsqu'il n'a rien vu. Le point d'exclamation apparaît une
	-- fois qu'il a vu le personnage dans le rayon de la lumière ; il commence directement à le poursuivre. Puis […] une fois
	-- qu'il ne t'a plus en vue, c'est le point d'interrogation qui reprend, rempli de rouge à fond, et qui baisse petit à
	-- petit […] pendant le temps où il ne te voit plus. Il continue à courir dans ta direction tant qu'il ne t'a pas perdu » ;
	-- avec GuardStoreCatch, GuardLostSearch et StoreStealth) : signes du vigile de ronde par joueur du magasin (Guard/StoreRun
	-- côté serveur, GuardService._SignsV2 ; WitnessController chez le joueur ; Config/Guards.Signs) : loupe au-dessus de sa
	-- tête tant qu'il ne l'a pas vu (Cantin 08/12 : « une petite icône de loupe […] pour comprendre qu'il cherche ») ; vu dans la lumière : « ! » et course tout de suite (sans jauge de soupçon ni temps pour se tourner) ;
	-- perdu de vue : « ? » rouge plein qui se vide en Signs.LostSeconds s pendant qu'il court au dernier endroit vu puis
	-- cherche ; revu : « ! » et course ; vidé : perdu, ronde, « ? » gris. Remplace GuardStateReadable (Seen, Searching,
	-- GaveUp) et Search.GiveUpTime pour ce vigile. Lu à chaque contrôle et à chaque image (Shared/LiveFeatures). Allumé en PROD (true fait foi) ; false = les signes et la jauge d'aujourd'hui, exactement.
	GuardSignsV2 = true,
	-- La même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	GuardSignsV2Dev = true,
	-- Cantin (08/12 : « il me voit, mais il reste bloqué contre une étagère, il ne la contourne pas ; à toi de décider
	-- comment ») : course (GuardStoreCatch) ou trot du vigile de ronde vers un joueur repéré, ligne droite barrée : un chemin
	-- (Guard/Nav), refait quand la cible s'est éloignée de Guards.Unstick.RepathDistance studs du but du chemin ou au bout
	-- du chemin ; immobile StuckSeconds s alors qu'il court : chemin refait, ligne droite interdite ForceSeconds s
	-- (GuardService._Unstick). Lu à chaque pas (Shared/LiveFeatures). Allumé en PROD (true fait foi) ; false = comme avant.
	GuardRunUnstick = true,
	-- La même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	GuardRunUnstickDev = true,
	-- Cantin (08/12 : « si un vigile te chope dans le magasin alors que tu as commencé à voler, mais que tu ne ressors pas
	-- avec un objet […] il te poursuit jusqu'à te faire sortir du magasin, seulement. Ensuite la porte grillagée se referme.
	-- Il te fait juste sortir du magasin et ensuite il arrête, il rentre, il fait l'animation de base. Il ne faut pas qu'il
	-- lance son animation d'épuisement […] c'est seulement pour les joueurs qui n'ont pas pris d'objet ») : avec
	-- GuardStoreCatch et GuardLostSearch, dès que le joueur sans objet que le vigile de ronde court attraper (ou cherche) a
	-- passé la porte (hors du volume Bounds et de son seuil), il s'arrête : ni recherche ni poursuite dehors, ni « ! »,
	-- ni épuisement ; il reprend sa ronde à la marche (GuardService._ExitStop). Le magasin se ferme pour ce joueur par la
	-- règle d'aujourd'hui (StoreHeistService : entré puis sorti sans objet). Porteur : la poursuite d'aujourd'hui. Lu à
	-- chaque contrôle (Shared/LiveFeatures). Allumé en PROD (true fait foi) ; false = comme avant (recherche au dernier
	-- endroit vu dans le magasin).
	GuardStoreExitStop = true,
	-- La même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	GuardStoreExitStopDev = true,
	-- Cantin (10/12 : « quand on court et qu'on se rapproche de la zone safe, peut-être une seconde juste avant, le vigile
	-- fait tout d'un coup un demi-tour, alors qu'il devrait suivre jusqu'à la fin ») : un vigile en poursuite dont le point
	-- visé tombe dans la zone safe (il part de la position estimée du voleur, en avance du retard compensé) ne s'arrête
	-- plus sur place : il court jusqu'au dernier point hors de la zone safe sur la course du voleur, et abandonne quand le
	-- joueur y entre vraiment, comme avant (GuardService._SafeLine, même test que l'abandon : Shared/SafeZone). Lu à chaque
	-- pas (Shared/LiveFeatures). Allumé en PROD (true fait foi) ; false = comme avant (arrêt sur place).
	ChaseToSafeLine = true,
	-- La même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	ChaseToSafeLineDev = true,
	-- 01/12 (Cantin : « enlève la collision des bots qui se baladent dans la map ») : les joueurs traversent les témoins
	-- (PNJ qui se promènent dans le couloir ; Npc/NpcAvoid, groupe Witness.Avoid.Group). Allumé en PROD (true fait foi).
	WitnessGhost = true,
	-- La même chose allumée dans le jeu DEV seulement (Config/ProductIds.IsDev).
	WitnessGhostDev = true,
	-- 02/12 (L-585, L-587, Clément) : passants du marché qui poussent un caddie sur les trottoirs de la zone 1, sur le
	-- circuit des témoins ; regardent au bruit d'un coup, s'enfuient à la casse (PasserbyService, Config/Passerby).
	-- Coupé : rien n'est créé. Allumé en PROD (true fait foi).
	Passersby = true,
	-- La même chose allumée dans le jeu DEV (et TEST) seulement (Config/ProductIds.IsDev).
	PassersbyDev = true,
	-- 10/12 (L-705, Clément) : le passant pirate de la zone 2 (NPC_Passerby_Z2_01, sans caddie), en plus de ceux de la zone 1.
	-- Il faut aussi Passersby ou PassersbyDev. Coupé : seule la zone 1 a ses passants, comme avant. Allumé en PROD (true fait foi).
	PassersbyZ2 = true,
	-- La même chose allumée dans le jeu DEV (et TEST) seulement (Config/ProductIds.IsDev).
	PassersbyZ2Dev = true,
	-- 11/12 (décision de Cantin : « le shout du pirate va se déclencher à la casse », suite de L-705) : à la casse d'une vitrine
	-- de magasin PNJ, le passant pirate de la zone 2 s'arrête, se tourne vers elle et crie (animation Shout) au lieu de
	-- s'enfuir. Coupé : il s'enfuit comme avant. Allumé en PROD (true fait foi).
	PasserbyShoutOnBreak = true,
	-- La même chose allumée dans le jeu DEV (et TEST) seulement (Config/ProductIds.IsDev).
	PasserbyShoutOnBreakDev = true,
	-- a443 (Cantin, 24/11 : « qu'on ne puisse pas être ralenti ») : dès que le stick (manette, stick virtuel du téléphone)
	-- sort de la zone morte, le personnage marche à sa pleine vitesse, comme au clavier (Shared/FullStick,
	-- FullStickController, Config/Gamepad.FullStick). Interrupteur PROD (partout) : true ; false = la marche de Roblox (stick à moitié = moitié de la vitesse).
	FullSpeedStick = true,
	-- a443 : la même chose allumée dans le jeu DEV seulement (Config/ProductIds.IsDev).
	FullSpeedStickDev = true,
	-- 02/12 (audit fps L-561 point 4, L-563 point 4 : trafic réseau répétitif) : le serveur ne réécrit plus chaque seconde
	-- le montant des plaques CollectPad_xx (jusqu'à 144 textes par seconde envoyés à tous, redessinés chez chacun). Il
	-- pose sur chaque plaque PadCash, PadRate et PadAt ($ au relevé, $/s, heure du serveur) quand le débit change ou
	-- après un ramassage ; chaque client calcule le texte et allume AmountGui lui-même (PadTextController), le texte
	-- seulement près de sa caméra (Config/PerfClient.PadTextRadius). L'argent ramassé reste décidé par le serveur.
	-- Allumé en PROD (true fait foi) ; false = le serveur écrit les textes, exactement comme avant.
	PadClientText = true,
	-- La même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	PadClientTextDev = true,
	-- 02/12 (L-561 point 5, L-563) : AnimationTrack:AdjustSpeed et le choix Run ou Sprint d'un vigile ne sont refaits
	-- que si sa WalkSpeed a changé de plus de Chase.GaitResync (5 %) depuis la dernière fois (avant : à chaque
	-- écriture, presque à chaque image en poursuite, répliqué à tous). La WalkSpeed elle-même, donc la poursuite, ne
	-- change pas. Allumé en PROD (true fait foi) ; false = pas de la course recalé à chaque écriture, comme avant.
	GuardGaitThrottle = true,
	-- La même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	GuardGaitThrottleDev = true,
	-- 02/12 (L-561 point 6, L-563 point 6) : l'état de l'inventaire (Shared/InventoryState, 3,5 à 5 Ko) n'est plus un
	-- attribut du Player, répliqué aux 6 joueurs, mais le remote InventoryStateText envoyé à son seul propriétaire ;
	-- son client le repose en attribut sur son LocalPlayer (InventoryStateController), là où ses écrans le lisent
	-- déjà. Le serveur le lit dans InventoryService (GetState, OnStateChanged). Allumé en PROD (true fait foi) ; false =
	-- l'attribut du Player, exactement comme avant.
	OwnerInventoryState = true,
	-- La même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	OwnerInventoryStateDev = true,
	-- 02/12 (L-561 point 8) : WindowHP (PV d'une vitrine ou d'une porte) n'est plus envoyé à tous, mais aux joueurs à
	-- moins de Shatter.HitBroadcastRadius studs de la vitre (le rayon de WindowHit) et à ceux qui la frappent ; un
	-- joueur qui entre dans ce rayon reçoit tout de suite les derniers PV qu'il a manqués. Allumé en PROD (true fait foi) ; false = WindowHP à tous, comme avant.
	WindowHPNear = true,
	-- La même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	WindowHPNearDev = true,
	-- 02/12 (L-561 point 8) : le client n'envoie plus TrainTap au tapis tant que Training.Treadmill.TapBonus vaut 0 (le
	-- serveur n'en fait rien d'autre que ce bonus) ; remettre un bonus le renvoie de lui-même. Allumé en PROD (true fait foi) ; false = TrainTap envoyé à chaque clic, comme avant.
	TrainTapSkip = true,
	-- La même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	TrainTapSkipDev = true,
	FortuneTower = true, -- L-108 point 8 (vague 37, a123), événement de la Fortune Tower (Config/FortuneTower) : FortuneTowerService, FortuneTowerController ; true depuis la validation de Clément (L-145 réponse (a), vague 42) ; sans ENV_Event_FortuneVault, rien en jeu publié (bloc V0 en Studio seulement) ; en Studio, workspace:SetAttribute("FortuneTest", true) la fait apparaître tout de suite
	-- Vague 80 (a267, Cantin 20/11 « Pièges et coffre ») : true en DEV ; sans UI_Rewards.WeeklyChest de Clément, les jours
	-- se comptent mais rien ne se montre (ni cadre ni pastille : RewardsController).
	WeeklyChest = true, -- MAJ 1, coffre hebdomadaire (DEV-101, Partie 2 3.3 ; Config/Rewards.Weekly) : RewardService (remote ClaimWeekly), RewardsController (UI_Rewards.WeeklyChest, facultatif) ; false = rien ne change en jeu ; en Studio, workspace:SetAttribute("WeeklyChestTest", true) l'allume
	-- Vague 66 (a221, L-210 point 4) : la foule de PNJ qui filme et photographie le voleur à sa sortie d'un magasin PNJ
	-- (Config/Witness.Crowd, WitnessCrowdController, client seul, aucun remote) ; false = rien ne change.
	WitnessCrowd = true,
	-- Vague 72 (a243, L-218, L-216 point 11) : pièges de la boutique (Config/Traps, TrapService, TrapController ; tuile
	-- Traps de Config/SkillTree achetable) ; false = aucun piège posé, tuile « Soon » ; en Studio,
	-- workspace:SetAttribute("TrapsTest", true) les allume sans toucher à cette ligne.
	-- Vague 80 (a267, Cantin 20/11 « Pièges et coffre ») : true en DEV ; les 3 modèles de Clément (L-218) sont
	-- branchés, un modèle absent est remplacé par le repli de TrapService, un TrapSlot absent = pas de piège.
	-- a467 (L-163, A2 ; décision C2 de Cantin, 24/11 : T-247 pas encore passé) : interrupteur PROD (partout), false ;
	-- allumé en DEV par TrapsDev. Lu par SkillTree.DefenseOn (Config/SkillTree), comme les 3 défenses plus bas.
	-- NewTraps / NewTrapsDev (disposition) ne comptent que si les pièges sont allumés.
	-- Retiré du DEV aussi (Clément puis Cantin, 25/12) : plus de ligne Traps dans Upgrades. Réserve, partie C.
	Traps = false,
	TrapsDev = false,
	-- Vague 80 (a266, DEV-132, UI-130) : quêtes quotidiennes (Config/Quests, QuestService, QuestController ; écran UI_Quests et
	-- bouton UI_HUD.QuestsButton de Clément, facultatifs) ; false = rien n'est compté, aucun attribut, bouton caché.
	Quests = true,
	-- Vague 80 (a266, DEV-141) : roue de la fortune du hub, un tour gratuit par jour (Config/Wheel, WheelService,
	-- WheelController ; écran UI_Wheel, zone WheelZone de ENV_Hub_Wheel) ; false = rien ne s'ouvre, SpinWheel ignoré.
	Wheel = true,
	-- a286 (L-218, L-231, L-268) : les deux pièges de plus de Clément, peau de banane (TRAP_BananaPeel) et trappe
	-- (TRAP_TrapDoor) ; true = disposition Traps.SlotLayoutNew (a293 : colle, banane, portique, trappe, la colle
	-- gardée) ; false = l'ancienne disposition Traps.SlotLayout (colle, filet, portique, colle).
	-- a296 : interrupteur PROD (partout) ; false, validé par Cantin, 21/11 : coupé en PROD, allumé en DEV par NewTrapsDev.
	NewTraps = false,
	-- a296 (validé par Cantin, 21/11) : la disposition Traps.SlotLayoutNew allumée dans le jeu DEV seulement
	-- (Config/ProductIds.IsDev, TrapService) ; PROD (ou ProductIds absent) : NewTraps seul (false = l'ancienne).
	NewTrapsDev = false,
	-- a286 (L-216 point 10, L-235 « 60 s du revenu de l'objet pour chaque ami entré dans le magasin ») : prime au
	-- complice d'un braquage à deux (Config/Balance.Heist.PartnerBonusSeconds, StoreHeistService) ; false = rien ne
	-- change. a293 : true, validé par Cantin, 21/11 (en DEV comme en PROD).
	HeistPartnerBonus = true,
	-- a285 (21/11, retour de Cantin en jeu : « les glims, les effets de texte, les effets des over ») : les effets d'UI que
	-- Clément pose en attribut et qu'aucun code ne jouait (Gleam, IconHover, Idle = Wiggle ou Fall ; Controllers/UI/
	-- UiAttrFx, valeurs V0 dans Config/UiMotion.AttrFx) ; false = rien ne change en jeu.
	UiAttrFx = true,
	-- a298 (21/11, demande de Cantin : « Tous », validé par Cantin, 21/11) : les effets des boutons de Clément faits avec le
	-- plugin Figma Framewisp (reflet, soleil qui tourne, balancement, bascule au survol, éclats au clic, assombrissement,
	-- contour animé), rejoués par Controllers/UI/FramewispFx depuis les attributs Figma* du plugin, à la place de ses 6
	-- LocalScripts, et le reflet du bouton entier (Config/UiMotion.AttrFx.ButtonSheen). Sous Features.UiAttrFx (éteint :
	-- rien). V0 proposé (2026-11-21) : true ; false = rien de cela en jeu.
	FramewispFx = true,
	-- a301 (21/11, demande de Cantin) : près de la boutique d'un autre joueur, dehors, les étiquettes BB_Item de ses objets exposés se voient à travers la façade (ShopSpyController, Config/ShopSpy) ; V0 proposé (2026-11-21) : true ; false = comme avant.
	ShopSpy = true,
	-- a400 (vague GC3, décision de Cantin du 23/11 ; audit a272, faille M1, option (a)) : contre le « fling », les
	-- personnages des joueurs sont dans le groupe de collision « Players », qui ne se touche pas lui-même
	-- (PlayerCollisionService) ; ils touchent toujours le décor, les vigiles, le bot, les PNJ, le mur de nuit, les
	-- vitrines et les portes. false = les joueurs se traversent ; true = le contact entre joueurs d'avant.
	PlayerCollision = false,
	-- a539 (L-506) : le robot de la boutique (BotService) joue Walk en revenant à sa place, au lieu de Run ; T-453 pas encore
	-- passé (C2) : BotWalk = true fait foi en PROD, BotWalkDev l'allume aussi dans le DEV (Config/ProductIds.IsDev). false = Run au retour, comme avant.
	BotWalk = true,
	BotWalkDev = true,
	-- Cantin (10/12 au soir) : « Le bot, dans le bot shop, tu vas le dégager en V1 candidate ainsi qu'en prod. Et du coup,
	-- dans le tuto, tu vas adapter le tuto pour, entre guillemets, sauter la partie du bot. […] Mais juste tu le gardes de
	-- ton côté, mais refais le tuto comme s'il n'existait plus. » Pas de variante Dev : BotShop = false partout, DEV compris.
	-- false = aucun bot sur aucun serveur (BotService ne
	-- prend aucune parcelle : elle reste libre comme une parcelle sans joueur) et le tuto sans ses étapes 11 à 14 (vol sur
	-- le bot) : il finit après l'aura (ou l'outil, auras retirées), et la liste des tâches perd « Rob another shop » et
	-- « Bring the stolen item home » (numéros resserrés, Shared/TutorialTasks). Lu au démarrage d'un serveur (BotService.Init),
	-- pas à chaud : un changement par ConfigService est pris au prochain serveur. true = le bot et le tuto d'avant.
	BotShop = false,
	-- a413 (vague GC7, 23/11) : badges du jeu (BadgeService, Config/Badges ; Id à 0 = badge sauté) ; V0 proposé (Cantin, 23/11) : true ; false = aucun badge donné.
	Badges = true,
	-- Vague GC6 (a410, MAJ 7) : notifications Roblox hors du jeu (Config/Notifications, NotificationService, demande de
	-- consentement de NotificationController) ; rien ne part tant que les MessageId et le secret ne sont pas posés dans le
	-- Creator Hub. V0 proposé (Cantin, 23/11) : true ; false = ni demande de consentement ni envoi.
	ExperienceNotifications = true,
	-- Vague GC6 (a410, MAJ 7, Partie 2 section 3.4) : mutations déjà obtenues de chaque objet dans l'index (catégorie
	-- MUTATIONS d'UI_Index_v3, IndexController ; notées par IndexService même à false). V0 proposé (Cantin, 23/11) : true.
	IndexMutations = true,
	-- a542 (L-512, Clément 28/11 : « l'effet diamant, tout est bleu ») : sur les objets texturés, une mutation dont
	-- FX_Mutation_<Id> porte TextureMode = "Tint" teint aussi la texture (MutationFxController : SurfaceAppearance.Color à
	-- la couleur de la pièce, TextureID d'une MeshPart vidé pendant la mutation, tout remis ensuite). Interrupteur PROD (partout) : true ; false = seule la couleur des pièces, comme avant.
	MutationTextureTint = true,
	-- a542 : la même chose allumée dans le jeu DEV seulement (Config/ProductIds.IsDev).
	MutationTextureTintDev = true,
	-- a280 (vague GC2, lot C de l'audit a270 ; L-217, L-231, L-277) : 2e étage de la boutique, Model `Floor_2` de Clément
	-- (Config/ShopGrowth.Floor2, Shared/ShopFloor, ShopStageService ; règle de L-294 : 8 présentoirs en bas, puis l'étage
	-- acheté et ses 8 places) ; true : sans Floor_2 livré, rien ne change ; false = pas d'étage, l'amélioration Display Stands
	-- s'arrête aux 20 présentoirs du bas comme avant. V0 proposé (Cantin, 23/11).
	ShopFloor2 = true,
	-- GC6 (a409, MAJ 6, DEV-133 ; Cantin, 23/11 : « tu fais tout maintenant ») : casse du siècle, un fourgon blindé toutes
	-- les 30 min à heure fixe dans le couloir, PV partagés, un colis de zone selon ses dégâts (Config/ArmoredVan,
	-- ArmoredVanService) ; modèle ENV_Event_ArmoredVan de Clément facultatif (repli en blocs). true en DEV ; false = aucun fourgon.
	ArmoredVan = true,
	-- Cantin (08/12 : « il faudrait un son lorsque l'on tape le fourgon blindé ; le même son que lorsque l'on tape le
	-- camion ») : chaque coup sur le fourgon blindé joue SFX_TruckHit au point de frappe, hauteur selon ses PV, comme le
	-- camion (TruckController, Config/HitFeedback.Truck) ; ses propres coups au départ, ceux des autres à moins de FxRadius.
	-- Interrupteur PROD (partout) : true ; false = fourgon muet aux coups, comme avant.
	VanHitSound = true,
	-- La même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	VanHitSoundDev = true,
	-- a509 (L-457, Clément 26/11) : à la casse du fourgon, le colis de chaque casseur récompensé jaillit derrière lui et
	-- s'ouvre sur place comme ceux du camion (n'importe qui peut l'ouvrir ; Config/ArmoredVan.BurstBoxes, ArmoredVanService).
	-- Interrupteur PROD (partout) : true ; false = l'objet va tout droit dans
	-- l'inventaire, comme avant (colis au sol seulement si l'inventaire est plein).
	ArmoredVanBurst = true,
	-- a509 : la même chose allumée dans le jeu DEV seulement (Config/ProductIds.IsDev), comme les autres nouveautés.
	ArmoredVanBurstDev = true,
	-- a516 (décision de Cantin, 27/11) : fourgon V2, jauge en 6 paliers de 25 s (zone 6 au départ, zone 1 à la fin), seuils
	-- de dégâts fixes, 12 colis de la zone du palier au sol pour tous à la casse (Config/ArmoredVan.V2, ArmoredVanService).
	-- Allumé, il l'emporte sur ArmoredVanBurst. Interrupteur PROD (partout) : true ; false = le fourgon d'avant.
	ArmoredVanV2 = true,
	-- a516 : la même chose allumée dans le jeu DEV (et TEST) seulement (Config/ProductIds.IsDev).
	ArmoredVanV2Dev = true,
	-- L-598 (Clément, 02/12) : le fourgon dans la bannière d'événement UI_EventBanner (« HEIST OF THE CENTURY », Soon et
	-- Road, EventBannerController). Éteint partout : la bannière ne le montre plus ; true = comme avant (sans republier).
	ArmoredVanBanner = false,
	ArmoredVanBannerDev = false,
	-- a595 (audit réseau et fps L-561, L-563) : gros mouvements joués chez chaque client au lieu d'être répliqués image par
	-- image (Shared/ClientMotion, ClientMotionController ; le serveur garde la solidité, les coups et la casse). Chacun :
	-- interrupteur PROD (partout) à true, variante …Dev allumée aussi dans le jeu DEV (Config/ProductIds.IsDev). false = exactement comme avant.
	VanClientMotion = true, -- fourgon blindé : chemin et heure posés par le serveur (ArmoredVanService)
	VanClientMotionDev = true,
	-- Cantin (06/12 : « il faut que l'UI du camion blindé ne soit pas visible dans toute la map et que la grosseur de l'UI
	-- varie selon la distance ») : billboard du fourgon blindé (barre de vie ou jauge « VanHP ») dessiné seulement à moins
	-- de MaxDistance studs, et taille en studs qui suit la distance comme un objet du monde, entre un plancher et un plafond
	-- en pixels (Shared/VanBillboard, ArmoredVanController ; valeurs : Config/ArmoredVan.BillboardDistance). Réglé chez
	-- chaque client sur la copie posée par le serveur ; les modèles BB_ de Clément ne changent pas. Lu en direct (Hot).
	-- Interrupteur PROD (partout) : true ; false = le billboard d'avant.
	VanBillboardDistance = true,
	-- La même chose allumée dans le jeu DEV (et TEST) seulement (Config/ProductIds.IsDev).
	VanBillboardDistanceDev = true,
	NightWallClientMotion = true, -- mur de nuit : montée et descente (NightCycleService)
	NightWallClientMotionDev = true,
	ShutterClientMotion = true, -- rideaux des magasins PNJ : chute et remontée (StoreHeistService)
	ShutterClientMotionDev = true,
	-- GC6 (a409, MAJ 6, DEV-140) : classements hebdomadaires, top 100 en $/s et en vols, remis à zéro le lundi 00:00 UTC,
	-- récompense la semaine suivante (Config/WeeklyLeaderboard, WeeklyLeaderboardService ; panneaux de Clément
	-- facultatifs). true en DEV ; false = rien n'est compté ni écrit.
	WeeklyLeaderboards = true,
	-- a414 (vague GC7, 23/11, demande de Cantin) : mesures du lancement dans le tableau de bord Roblox (AnalyticsService) :
	-- entonnoirs de Config/Funnels (FunnelService, FunnelController ; le tutoriel garde l'onboarding), événements
	-- WindowBroken, HighRarityOpened, ItemSold, LoadingTime, gains pas encore comptés (receleur, codes, dons du tuto,
	-- prime au complice). Sous Config/Telemetry.Enabled. false = rien de cela.
	Analytics = true,
	-- a532 (Cantin, 28/11) : vrai écran de chargement (ReplicatedFirst/First/LoadingScreen et LoadingFlow) : on entre
	-- dans le jeu quand le jeu, le profil, le personnage, les écrans principaux, la zone streamée et les assets clés sont
	-- prêts (Skip, ou au plus tard LoadingConfig.MaxWait s) ; barre et pourcentage suivent ces étapes ; le tuto et les
	-- gains hors ligne attendent l'attribut LoadingDone (Shared/LoadingGate). false = le déroulé d'a187. Lu par le
	-- client au chargement (pris au prochain serveur). LoadingRealDev : jeu DEV et TEST (Config/ProductIds.IsDev).
	LoadingReal = true,
	LoadingRealDev = true,
	-- a408 (vague GC6, MAJ 5 « Défense de la boutique », Cantin 23/11 : tout maintenant ; V0 à valider par Clément) :
	-- tuiles de l'arbre devenues achetables (Config/SkillTree, Config/ShopDefense, ShopDefenseService) ; false = la
	-- tuile reste « Soon » et rien n'est posé.
	-- a467 (L-163, A2 ; décision C2 de Cantin, 24/11 : T-285 pas encore passé) : interrupteurs PROD (partout), false ;
	-- chacun allumé en DEV par sa variante …Dev (Config/ProductIds.IsDev). Lus par SkillTree.DefenseOn (Config/SkillTree).
	Bodyguards = false, -- agent de sécurité qui poursuit le voleur (Partie 2, section 2)
	-- a515 (Cantin, 27/11) : garde du corps et garde de porte retirés du jeu pour la V1 : coupés partout, DEV et TEST compris
	-- (tuiles « Soon », achat refusé par SkillTreeService, aucun agent posé) ; le code reste. Niveaux déjà achetés en DEV
	-- ou TEST : retirés des profils au chargement, une fois, sans remboursement (DataService, removeRetiredDefenses).
	BodyguardsDev = false,
	DoorGuard = false, -- garde à la porte qui repousse le voleur (L-163)
	DoorGuardDev = false, -- a515 : voir BodyguardsDev
	CameraRadar = false, -- Cameras niveau 3 : voleur en rouge vif et son de radar, sans flèche (L-163, L-175)
	CameraRadarDev = false,
	-- a467 (L-373, Clément 25/11 : défenses reportées, « Coming soon » ; C2) : tuile Cameras de l'arbre,
	-- niveaux 1 et 2 (alerte au 1er coup, voleur surligné : SkillTreeService) ; interrupteur PROD (partout),
	-- false = tuile « Soon », rien ne s'achète, aucun effet ; allumée en DEV par CamerasDev. Lu par SkillTree.DefenseOn.
	Cameras = false,
	CamerasDev = false,
	-- a411 (vague GC6, L-113, feuille de route MAJ 4) : cabine d'essayage (Config/Disguise, DisguiseService, DisguiseController ;
	-- tuile FittingRoom de Config/SkillTree achetable) : se déguiser en passant d'une zone, dénoncer un magasin, être démasqué
	-- d'un coup de batte. V0 proposé (Cantin, 23/11) : true en DEV ; false = tuile « Soon », remotes Disguise et Denounce ignorés.
	-- Cantin (10/12) : « enlever en V1 candidate et en prod [...] le fitting room qui est présent dans les magasins » :
	-- éteinte en PROD, allumée dans le jeu DEV seulement (FittingRoomDev, Config/ProductIds.IsDev). Éteinte pour un
	-- serveur (valeur en vigueur) : retrait complet comme dans le jeu TEST (Disguise.RemovedHere :
	-- cabines retirées des boutiques, tuile cachée, remotes ignorés). Niveau déjà acheté : gardé au profil, sans effet.
	FittingRoom = false,
	FittingRoomDev = false,
	-- Cantin (05/12) : « enlever le disguise dans la version test, en physique et dans l'arbre de compétences » : dans le jeu
	-- TEST seulement (GameEnv.TestGameId), cabines retirées des boutiques, tuile cachée, remotes ignorés (Disguise.RemovedHere).
	FittingRoomOffInTest = true,
	-- a419 (23/11, demande de Cantin : jouable à la manette Xbox, PlayStation ou sur PC ; Config/Gamepad) : sélection du
	-- premier bouton d'un menu, ButtonB pour fermer, L1 / R1 pour la barre du bas, aides au bon bouton ; V0 proposé
	-- (Cantin, 23/11) : true ; false = rien ne change (clavier, souris et tactile ne changent jamais).
	Gamepad = true,
	-- a315 (L-291, règle de Cantin du 23/11) : l'intrus frappé par le propriétaire dans sa boutique part en ragdoll à
	-- travers la vitre la plus proche dans le sens du coup, la troue (givre, éclats), atterrit dehors et se relève ;
	-- le trou se répare (GlassThrowService, GlassThrowController, Config/GlassThrow, remote GlassThrow). Interrupteur
	-- PROD (partout) : true (V0 proposé le 2026-11-23) ; false = le coup pose l'intrus devant la porte, comme avant.
	ShopGlassThrow = true,
	-- a315 : la même chose allumée dans le jeu DEV seulement (Config/ProductIds.IsDev), comme les autres nouveautés.
	ShopGlassThrowDev = true,
	-- a468 (Cantin, 25/11 : « c'est un truc qui a été fait au tout début du jeu parce qu'avant il n'y avait pas les
	-- vitres ») : plus de sortie forcée « Only the owner can be inside this shop. » d'une boutique à la porte intacte
	-- (PvPService, ejectStep) ; on se faisait sortir en passant derrière une boutique du niveau 1 (son volume Bounds
	-- dépasse de 32 studs derrière son mur du fond). Restent : la sortie d'un joueur interdit de voler cette boutique
	-- (RobCooldown) et celle de la reconstruction de la porte (DoorBack). Interrupteur PROD (partout) : true ; false = la sortie d'avant, intacte.
	NoIntactDoorEject = true,
	-- a468 : la même chose allumée dans le jeu DEV seulement (Config/ProductIds.IsDev), comme les autres nouveautés.
	NoIntactDoorEjectDev = true,
	-- a468 (correctif du 25/11, petit chef et grand chef) : « dans la boutique » = dans son volume Bounds ET devant son
	-- mur du fond posé (niveau 1 : ShopGrowth.MinBack ; sinon StageDepth ; boutique entière : Bounds seul), pour tous les
	-- lecteurs de Bounds qui jugent « dedans » (Shared/ShopInside) : plus de vol à travers le mur du fond, ni de passant
	-- frappé, interdit ou sorti derrière une boutique. Avec NoIntactDoorEject, la sortie « porte intacte » ne vise plus
	-- que qui est vraiment dans les murs (boutique qui a grandi autour de lui). Interrupteur PROD (partout) : true ; false = Bounds seul, la règle d'avant.
	ShopInsideBackWall = true,
	-- a468 : la même chose allumée dans le jeu DEV seulement (Config/ProductIds.IsDev), comme les autres nouveautés.
	ShopInsideBackWallDev = true,
	-- Cantin 11/12 (jeu public, gros bug : un voleur derrière sa boutique y déposait l'objet volé sans y entrer) : le
	-- dépôt d'un objet volé à un joueur (PvPService, PvP/DepositInside) exige en plus d'être devant le mur du fond posé
	-- de sa boutique (le même que ShopInsideBackWall, lu même quand celui-ci est coupé) ; l'étage reste permis. Lu à
	-- chaque contrôle (Config/LiveFeatures.Hot). Interrupteur PROD (partout) : true ; false = emprise de la DepositZone et Bounds seuls, la règle d'avant.
	DepositInsideOnly = true,
	-- La même chose allumée dans le jeu DEV seulement (Config/ProductIds.IsDev), comme les autres nouveautés.
	DepositInsideOnlyDev = true,
	-- a540 (L-509, Clément 27/11) : boutique coupée, les pièces fines du fond (ShopStageService) sont posées
	-- ShopGrowth.BackPieceOffset derrière le nouveau fond : plus de scintillement du fond vu de derrière.
	-- Interrupteur PROD (partout) : true ; false = posées pile sur le fond, comme avant.
	ShopBackPieceOffset = true,
	-- a540 : la même chose allumée dans le jeu DEV seulement (Config/ProductIds.IsDev).
	ShopBackPieceOffsetDev = true,
	-- a426 (L-319, décision de Clément du 23/11) : dans une zone `SafeZone`, la même vitesse pour tous et un léger
	-- ralenti pour qui porte un objet pris chez un joueur (Balance.SafeZoneSpeed, StatsService). V0 proposé (Cantin,
	-- 24/11) : true ; false = vitesse de la formule partout et vitesse fixe Carry.StolenItemWalkSpeed, comme avant.
	SafeZoneSpeed = true,
	-- a428 (L-328 point 7, Clément 24/11) : le voleur attrapé par la police d'une dénonciation donne son objet au
	-- dénonciateur (Config/Disguise.RecoverCatchRange, DisguiseService, CarryService.Transfer). V0 proposé (Cantin, 24/11) :
	-- true ; false = l'objet tombe au sol, ou revole sur son rayon si le voleur est attrapé dans le magasin (comme avant).
	DenounceRecover = true,
	-- a429 (L-327, L-339, Clément 24/11 ; décision C2 de Cantin, 24/11 : en PROD, seul ce qu'un humain a testé est
	-- allumé) : catalogue d'objets v3 (Config/Items : objets drôles, modèles de L-339, boucles Animations/Boucle jouées
	-- par ItemLoopController) ; les objets des profils sont renommés au chargement (DataService, Items.V2ToV3), et
	-- remis en v2 si l'interrupteur est recoupé. Interrupteur PROD (partout) : true ; false = catalogue v2, comme avant.
	ItemsV3 = true,
	-- a429 : la même chose allumée dans le jeu DEV seulement (Config/ProductIds.IsDev), comme les autres nouveautés.
	ItemsV3Dev = true,
	-- L-699 et L-701 (Clément, 10/12 ; Cantin, 10/12 : « comme la zone 2 ») : avec le catalogue v3, la zone 3 tire les 12
	-- objets de Noël et la zone 5 les 12 objets de l'Espace (Config/Items), aux raretés de la zone d'aujourd'hui ; les
	-- anciens objets de ces deux zones passent en réserve (hors tirage, même revenu dans les profils). Interrupteur PROD (partout) : true ; false = zones 3 et 5 comme avant.
	ItemsChristmasSpace = true,
	-- L-699 et L-701 : la même chose allumée dans le jeu DEV seulement (Config/ProductIds.IsDev).
	ItemsChristmasSpaceDev = true,
	-- L-736 (Clément, 10/12 ; Cantin, 10/12 : « Oui, lance », raretés calées sur les zones comme en zone 2) : avec le
	-- catalogue v3, la zone 4 tire les 12 objets de la Préhistoire et la zone 6 les 12 objets de la Grèce antique
	-- (Config/Items), aux raretés de la zone d'aujourd'hui ; les anciens objets de ces deux zones passent en réserve (hors
	-- tirage, même revenu dans les profils). Interrupteur PROD (partout) : true ;
	-- false = zones 4 et 6 comme avant.
	ItemsPrehistoGreece = true,
	-- L-736 : la même chose allumée dans le jeu DEV seulement (Config/ProductIds.IsDev).
	ItemsPrehistoGreeceDev = true,
	-- a481 (Cantin, 25/11) : nœuds OfflineTime1 et OfflineTime2 de l'arbre de compétences achetables, +30 min de gains
	-- hors ligne chacun (Config/Offline.CapHours, 5 h au plus, 3 h avec la table 2 de l'économie, a515 ; plafond appliqué par OfflineService). Interrupteur PROD (partout) : true ; false = tuiles « Soon », plafond de base pour tous (Config/Offline.MaxHours).
	SkillOfflineTime = true,
	-- a481 : la même chose allumée dans le jeu DEV seulement (Config/ProductIds.IsDev), comme les autres nouveautés.
	SkillOfflineTimeDev = true,
	-- a446 (L-305, L-344, Clément 23/11 et 24/11) : contours « façon BD » sur ce qui est interactif (Config/Outlines,
	-- OutlineController) : FX_Outline de Clément sur les éléments proches, FX_OutlineFocus (blanc) sur celui dont l'invite
	-- est affichée ; les colis y entrent (leur OutlineHighlight est retiré côté client). Interrupteur PROD (partout) : true ; false = contours des colis de ShelfBoxController, comme avant.
	BdOutlines = true,
	-- a446 : la même chose allumée dans le jeu DEV seulement (Config/ProductIds.IsDev), comme les autres nouveautés.
	BdOutlinesDev = true,
	-- a473 (L-369, Clément 25/11) : contours « façon BD » toujours visibles (Config/Outlines.MaxPinned, en plus des
	-- MaxOutlines de près) : dans la zone safe, les 6 stands du hub et les éléments de la boutique du joueur local ;
	-- partout, son outil en main et l'objet porté au-dessus de sa tête. Demande aussi BdOutlines ou BdOutlinesDev.
	-- Interrupteur PROD (partout) : true ; false = règle de L-305 seule (de près), comme avant.
	BdOutlinesHub = true,
	-- a473 : la même chose allumée dans le jeu DEV seulement (Config/ProductIds.IsDev).
	BdOutlinesHubDev = true,
	-- L-609 (Clément, 03/12 : « le best item devant notre shop doit avoir le contour noir ») : l'objet du grand socle
	-- « BEST ITEM » (copie RarestItem posée par VfxController sur RarestDisplay/ItemPoint) de la boutique du joueur local
	-- est un contour « toujours » (Config/Outlines.PinRarest), dans la zone safe, avec ceux de BdOutlinesHub. Demande
	-- aussi BdOutlinesHub ou BdOutlinesHubDev. Interrupteur PROD (partout) : true ; false = comme avant.
	BdOutlinesRarest = true,
	-- L-609 : la même chose allumée dans le jeu DEV seulement (Config/ProductIds.IsDev).
	BdOutlinesRarestDev = true,
	-- a483 (décision de Cantin du 25/11, remplace la règle 6.1) : le contour rouge d'un objet volé à un joueur n'est vu
	-- que par la victime (Shared/StolenOutline : plus posé par CarryService, posé par le client de la victime seule,
	-- TheftAlertController) ; vol chez le bot : personne. Interrupteur PROD (partout) : true ; false = vu de
	-- tous, comme avant.
	StolenOutlineVictimOnly = true,
	-- a483 : la même chose allumée dans le jeu DEV seulement (Config/ProductIds.IsDev).
	StolenOutlineVictimOnlyDev = true,
	-- a465 (L-340, Clément 24/11 : « un peu d'UI de tension ») : tension pendant un braquage (Config/HeistTension,
	-- Shared/HeistTension, TensionController) : chevrons FX_ChaseChevron au sol jusqu'à sa boutique tant qu'on porte un
	-- objet volé, vigile en HL_ChaseGuard, DropButton gardé dans le HUD vidé de la poursuite, chrono HeistTimer gardé
	-- pendant la phase discrète (même sous l'écran de révélation), flash jaune d'arrivée 0 → 0,6 → 1. Tout est côté
	-- client. Interrupteur PROD (partout) : true ; false = comme avant.
	HeistTension = true,
	-- a465 : la même chose allumée dans le jeu DEV seulement (Config/ProductIds.IsDev), comme les autres nouveautés.
	HeistTensionDev = true,
	-- a477 (L-377, L-385, Clément 25/11) : musique du vol (Config/Music.Steal, MusicController) : MUS_Steal tant qu'on
	-- porte un objet volé (magasin PNJ ou boutique de joueur), MUS_Victim chez le joueur volé, MUS_Heist dès le 1er coup
	-- sur la porte d'une boutique de joueur, bascules rapides. Interrupteur PROD (partout) : true ; false = musiques comme avant (MUS_Chase, MUS_Heist au chrono PNJ, MUS_Truck, fond).
	StealMusic = true,
	-- a477 : la même chose allumée dans le jeu DEV seulement (Config/ProductIds.IsDev), comme les autres nouveautés.
	StealMusicDev = true,
	-- a480 (Clément via Cantin, 25/11) : le gain du tapis sort autour du joueur dans le monde 3D (copies de BB_Gain),
	-- nombre final sans « ×N », 6 fois plus d'apparitions et un son à chacune (Config/TreadmillFX.GainPops, Shared/GainPops,
	-- GainController). Interrupteur PROD (partout) : true ; false = le « +X » 2D qui vole au compteur, comme avant.
	TreadmillGainPops = true,
	-- a480 : la même chose allumée dans le jeu DEV seulement (Config/ProductIds.IsDev), comme les autres nouveautés.
	TreadmillGainPopsDev = true,
	-- Cantin (08/12 : « sur le tapis de course, je veux que les multiplicateurs se voient dans la fréquence des gains et
	-- dans les foulées du personnage » ; revu le 09/12 : « le seul truc qui accélère, c'est quand on appuie sur une
	-- bulle » ; « une bulle ×2 doit rapporter ×2 ») : une bulle ×N prise multiplie par N les Config/Bubbles.BoostCredits
	-- crédits suivants du tapis (2 ; 3 à partir de ×10), entiers, une fois par seconde (TrainingService.BubbleBoost) au
	-- lieu du gain d'un coup ; le serveur publie le multiplicateur de chaque crédit (attribut TreadmillMultiplier du
	-- Player) ; le client découpe chaque crédit en apparitions entières, N fois plus nombreuses pour un crédit ×N (même
	-- valeur chacune ; plafond PC et téléphone, regroupées au-delà, même total), accélère les foulées, fait virer le
	-- perso à la couleur Speed et montre « ×N » pendant le bonus (Config/TreadmillFX.Rhythm, Shared/TreadmillRhythm, TreadmillRhythmController,
	-- GainController). Pass et paliers : gain plus gros, cadence inchangée. Lu à chaque usage (Shared/LiveFeatures).
	-- Allumé en PROD (true fait foi) ; false = comme avant, exactement (bulle = gain d'un coup).
	TreadmillRhythm = true,
	-- La même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	TreadmillRhythmDev = true,
	-- L-703 (Clément, 10/12 : sons gardés à l'écoute) : les sons des bulles du tapis, Bubble_Pop (±4 % au hasard) ou Bubble_PopBig
	-- (bulle ×10 et plus) à la prise, et Treadmill_BoostTick (au plus 12 par seconde) à chaque pop du rythme pendant la bulle
	-- (Config/Bubbles.Sounds, Shared/BubbleSounds, BubbleController, TreadmillRhythmController). Allumé en PROD (true fait foi) ;
	-- false = comme avant, exactement (un seul son Bubble_Pop à la prise, aucun tic).
	BubbleSounds = true,
	BubbleSoundsDev = true,
	-- L-743 (Clément, 10/12 : l'ancien son du tapis était « un enfer sur Terre ») : le son des gains du tapis (Train_Gain, aux deux
	-- usages : Config/TreadmillFX.GainPops et Rhythm.Sound) devient calme : une seule voix (un seul Sound relancé), un tic au plus
	-- toutes les 0,3 s (les gains plus rapprochés restent affichés, sans son), hauteur fixe (Config/…Calm, Shared/TreadmillSoundCalm,
	-- GainController). Lu à chaque son (Shared/LiveFeatures). Allumé en PROD (true fait foi) ; false = comme avant, exactement
	-- (jusqu'à MaxVoices copies, MinGap du rythme seul, hauteur au hasard).
	TreadmillSoundCalm = true,
	-- La même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	TreadmillSoundCalmDev = true,
	-- Cantin (11/12 : « il faut que les pops du tapis de course soient un peu de partout sur l'écran, pas que au-dessus du
	-- joueur. Comme avant ») : les apparitions du rythme du tapis (TreadmillRhythm) sortent éparpillées autour du joueur, à la
	-- place d'a480 (25/11, Config/TreadmillFX.GainPops, Shared/GainPops.Pick), au lieu d'au-dessus et à gauche de la tête en
	-- colonnes (08/12). Cadence, bulles et son inchangés (GainController.RhythmPop). Lu à chaque apparition (Shared/LiveFeatures).
	-- Allumé en PROD (true fait foi) ; false = comme avant, exactement (au-dessus de la tête, en colonnes).
	TreadmillPopsScatter = true,
	-- La même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	TreadmillPopsScatterDev = true,
	-- Cantin (11/12 : « il ne faut plus que le son de poursuite se déclenche une fois qu'on a l'item pris dans le magasin ») :
	-- avec le braquage discret (StoreStealth, GuardAlert), prendre l'objet ne veut plus dire être poursuivi. MusicController ne joue plus
	-- MUS_Steal (la musique du vol, lancée à la prise : Features.StealMusic) tant qu'aucun vigile ne poursuit le joueur local
	-- (ChaseController.IsChased) : le fond continue, comme avant la prise ; MUS_Chase part à la poursuite et le fond revient à sa fin.
	-- Lu à chaque revue (Shared/LiveFeatures). Allumé en PROD (true fait foi) ; false = comme avant (MUS_Steal dès la prise).
	ChaseMusicOnSpotted = true,
	-- La même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	ChaseMusicOnSpottedDev = true,
	-- L-704 (Clément, 10/12) : Trap_Slip joué par TrapController en 3D sur le joueur qui glisse sur la peau de banane (et
	-- non plus sur le piège). Allumé en PROD (true fait foi) ; false = comme avant (son posé sur la Base du piège).
	TrapSlipSound = true,
	TrapSlipSoundDev = true,
	-- a472 (L-365 point 5, Clément 25/11) : le client prévoit le ramassage d'une de ses plaques (Shared/PadZone, la même
	-- règle que le serveur) et joue le son Cash_Pad et le voile UI_CashFlash sans attendre le remote CashCollect
	-- (Config/CashFlash.Predict, GainController) ; l'argent, le compteur et « +$X » restent ceux du serveur. Interrupteur PROD (partout) : true ; false = son et voile au remote, comme avant (a422).
	PadPredict = true,
	-- a472 : la même chose allumée dans le jeu DEV seulement (Config/ProductIds.IsDev), comme les autres nouveautés.
	PadPredictDev = true,
	-- a484 (Cantin, 25/11) : Equip Best pose les objets du meilleur au moins bon dans l'ordre des présentoirs vu depuis
	-- l'entrée (rez-de-chaussée puis étage ; mur gauche puis mur droit, puis ceux du milieu (Config/Displayed.EquipBestOrder) ; du plus près de l'entrée au fond ; Shared/
	-- DisplayOrder) et réordonne aussi les objets déjà exposés (DisplayService.EquipBest). Interrupteur PROD (partout) : true ; false = Equip Best d'avant (un exposé parmi les meilleurs reste en
	-- place, les autres remplissent les trous du plus petit numéro au plus grand).
	EquipBestOrder = true,
	-- a484 : la même chose allumée dans le jeu DEV seulement (Config/ProductIds.IsDev), comme les autres nouveautés.
	EquipBestOrderDev = true,
	-- a478 (L-380, Clément 25/11 : « le bouton inventaire n'ouvre pas le display ») : UI_Hotbar.Bar.InventoryButton ouvre
	-- l'écran d'inventaire UI_Inventory (InventoryController : tenir en main, exposer, vendre) au lieu des objets exposés
	-- (UI_Displayed garde son propre bouton, RightRail.DisplayedButton, L-364). Écran absent de PlayerGui : le bouton
	-- ouvre encore les objets exposés. Calculé dans Config/Displayed.InventoryScreen. Interrupteur PROD (partout) : true ; false = le bouton ouvre les objets exposés, comme avant.
	InventoryScreen = true,
	-- a478 : la même chose allumée dans le jeu DEV seulement (Config/ProductIds.IsDev), comme les autres nouveautés.
	InventoryScreenDev = true,
	-- a475 (L-371, Clément 25/11) : à chaque objet ramené en zone safe (rangé par UnboxService ou déposé par PvPService),
	-- feux d'artifice aux points FireworksPoint de la map, vus par tous (CelebrationService, remote Fireworks,
	-- VfxController.Fireworks, Config/Vfx.Fireworks). Interrupteur PROD (partout) : true ; false = comme avant
	-- (seul FX_Escape aux pieds du joueur).
	SecuredFireworks = true,
	-- a475 : la même chose allumée dans le jeu DEV seulement (Config/ProductIds.IsDev), comme les autres nouveautés.
	SecuredFireworksDev = true,
	-- a541 (L-511, piste A, Clément 28/11) : pendant qu'un joueur porte (attribut Carrying du Player, CarryService), chez
	-- tous les joueurs, chaque Attachment de son aura (CosmeticFx) marqué CarryMode par Clément : « Off » = émetteurs,
	-- lumières et Beams éteints ; « Dim » = débit × Cosmetics.CarryAura.DimRate et Brightness × DimLight ; tout revient à
	-- la fin du port (CosmeticController). Interrupteur PROD (partout) : true ; false = aura entière pendant le port, comme avant (seule la piste B de Clément, sans code).
	AuraCarryMode = true,
	-- a541 : la même chose allumée dans le jeu DEV seulement (Config/ProductIds.IsDev), comme les autres nouveautés.
	AuraCarryModeDev = true,
	-- a521 (L-405, Clément 25 et 26/11) : carte ITEM SECURED spectaculaire (Controllers/Escape/SecuredCard, réglages
	-- Config/SecuredCard) : l'objet en 3D dans Card.Preview, le sunburst (Rays, RaysBack, Burst, Rain) teint à la couleur
	-- de la rareté et réglé par palier (Normal, Légendaire, Grand : Mythique et plus, gros objet, coup de chance),
	-- Card.TierScale et Card.RarityTag aux gros paliers ; le serveur dit le coup de chance (ItemSecured, 4e argument).
	-- Interrupteur PROD (partout) : true ; false = la carte d'avant (icône).
	SecuredCardV2 = true,
	-- a521 : la même chose allumée dans le jeu DEV seulement (Config/ProductIds.IsDev), comme les autres nouveautés.
	SecuredCardV2Dev = true,
	-- a521 (L-465, Clément 26/11) : à l'arrivée en zone safe, UI_Escape.Flash plein sur 2 images puis effacé en 0,15 s, à
	-- la couleur de la rareté de l'objet ; Card 0,1 s après, le son 65 ms après (Config/SecuredCard.LineFlash).
	-- Interrupteur PROD (partout) : true ; false = le flash d'avant (UiMotion.SafeFlash ou HeistTension.Flash).
	SafeLineFlash = true,
	-- a521 : la même chose allumée dans le jeu DEV seulement (Config/ProductIds.IsDev).
	SafeLineFlashDev = true,
	-- a521 (L-405, Clément 25/11 : « oui les plus grosses ») : un objet ramené de très grande valeur (ou un Secret) est
	-- annoncé sur les autres serveurs (MessagingService, Services/CrossServerAnnounce, Config/SecuredCard.Cross).
	-- Interrupteur PROD (partout) : true ; false = annonces sur le serveur actuel seulement, comme avant.
	CrossServerAnnounce = true,
	-- a521 : la même chose allumée dans le jeu DEV seulement (Config/ProductIds.IsDev).
	CrossServerAnnounceDev = true,
	-- a475 (L-372, Clément 25/11) : annonces de valeur à tout le serveur (UI_Announce, Shared/Announce, CelebrationService) :
	-- objet de grande valeur ramené en zone safe, objet de grande valeur en fuite, valeur dans le texte du vol chez un
	-- joueur (Config/Announce.Value*). Interrupteur PROD (partout) : true ; false = annonces d'avant.
	ValueAnnounce = true,
	-- a475 : la même chose allumée dans le jeu DEV seulement (Config/ProductIds.IsDev), comme les autres nouveautés.
	ValueAnnounceDev = true,
	-- a476 (L-374, Clément 25/11) : tuile BoxLuck de l'arbre de compétences achetable, chance des colis ouverts par le
	-- joueur × Effects[niveau] (Config/SkillTree, Shared/OpenLuck). Interrupteur PROD (partout) : true ; false = tuile « Soon », aucun effet (un niveau acheté en DEV ne compte pas).
	SkillBoxLuck = true,
	-- a476 : la même chose allumée dans le jeu DEV seulement (Config/ProductIds.IsDev), comme les autres nouveautés.
	SkillBoxLuckDev = true,
	-- a476 (L-375) : chance du serveur en Robux, produits ServerLuck2, 4 et 8 (Config/Monetization.ServerLuck, codée par
	-- a247) vendue avec la boutique Robux (Features.RobuxShop). Interrupteur PROD (partout) : true ; false =
	-- cartes cachées et reçus refusés (NotProcessedYet), comme avant (SERVER_LUCK = false).
	ServerLuck = true,
	-- a476 : la même chose allumée dans le jeu DEV seulement (Config/ProductIds.IsDev), comme les autres nouveautés.
	ServerLuckDev = true,
	-- 09/12 (Cantin : un serveur qui s'arrête ne doit plus perdre la Server Luck payée) : à l'arrêt du serveur, le temps
	-- pas encore joué de chaque tranche (reste de celle qui tourne et tranches en file) est rendu à son acheteur, présent
	-- ou parti, dans la DataStore Monetization.ServerLuck.Keep.StoreName ; à son prochain chargement de profil, dans
	-- n'importe quel serveur, il est remis en file une seule fois (annonce « … LUCK resumed »). Shared/ServerLuckKeep,
	-- MonetizationService. Lu à chaque arrêt et à chaque chargement. Allumé en PROD (true fait foi) ; false = comme avant (file perdue à l'arrêt, aucune DataStore lue ni écrite).
	ServerLuckKeep = true,
	-- La même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	ServerLuckKeepDev = true,
	-- L-731 (Clément et Cantin, 10/12) : Server Luck en escalier : le ×4 ne s'achète que si un ×2 au moins tourne sur ce
	-- serveur (attribut ServerLuck ≥ 2), le ×8 que si un ×4 au moins tourne (≥ 4) ; carte grisée « Needs ×N » et demande
	-- refusée par le serveur avant toute fenêtre d'achat (remote PromptServerLuck) ; un reçu déjà payé est toujours livré.
	-- Shared/ServerLuckStairs, Config/Monetization.ServerLuck.Stairs, MonetizationService, RobuxShopController. Lu à chaque
	-- clic, demande et mise à jour des cartes. Allumé en PROD (true fait foi) ; false = comme
	-- avant (×4 et ×8 libres, fenêtre d'achat ouverte par le client).
	ServerLuckStairs = true,
	-- La même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	ServerLuckStairsDev = true,
	-- Cantin 11/12 (jeu public) : « ×4 et ×8 pas dispo tant que le ×2 pas acheté, donc pas visibles » : la carte ×4 n'est pas
	-- montrée tant qu'aucun ×2 ne tourne sur le serveur, la carte ×8 tant qu'aucun ×4 ne tourne (même règle que
	-- ServerLuckStairs, qui doit être allumé aussi ; RobuxShopController). Allumé en PROD (true fait foi) ; false = carte grisée « Needs ×N » comme avant.
	ServerLuckHideNext = true,
	-- La même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	ServerLuckHideNextDev = true,
	-- a462 (L-356 Q4, réponse de Clément du 24/11 à L-281) : pendant les coups de l'ouverture de la caisse exclusive, le
	-- colis monte d'une rareté à chaque action jusqu'à celle tirée par le serveur (MonetizationService, UnboxPlan.draw), et
	-- le colis montré (caisse, colis de rayon amélioré) prend le modèle BOX_<Rareté> de Clément de sa rareté
	-- (Controllers/Reveal/Unbox). Interrupteur PROD (partout) : true ; false = le
	-- colis de la caisse reste Épique et seules les silhouettes montent, scotch recoloré, comme avant.
	UnboxBoxClimb = true,
	-- a462 : la même chose allumée dans le jeu DEV seulement (Config/ProductIds.IsDev), comme les autres nouveautés.
	UnboxBoxClimbDev = true,
	-- a462 (L-376, Clément 25/11) : pendant les coups sur le colis, c'est la chance (luck) de l'ouvreur qui monte et
	-- s'affiche (« ×N LUCK » sur BB_UnboxOdds.Odds, de ×1 à la chance tirée par le serveur, StoreHeistService) ; le
	-- « 1 IN N » n'apparaît qu'à l'éclatement et monte sur les silhouettes jusqu'à la vraie cote (Shared/UnboxPlan,
	-- Controllers/Reveal/Unbox). Interrupteur PROD (partout) : true ; false = la cote monte pendant les coups
	-- (a287), comme avant.
	UnboxLuckClimb = true,
	-- a462 : la même chose allumée dans le jeu DEV seulement (Config/ProductIds.IsDev), comme les autres nouveautés.
	UnboxLuckClimbDev = true,
	-- a462 (décision de Cantin, 25/11) : la montée de rareté d'un colis de rayon pendant les coups suit l'objet tiré : un
	-- objet plus rare que le colis le fait monter d'une rareté par action, juste avant le coup final, jusqu'à la sienne
	-- exactement ; même rareté ou en dessous : aucune montée (comme la caisse exclusive, UnboxBoxClimb). Le tirage de
	-- l'objet et de la chance ne change pas (Shared/UnboxPlan.shelfClimb, StoreHeistService.startReveal). Interrupteur PROD (partout) : true ; false = améliorations tirées à part de l'objet (UnboxPlan.upgrades), comme avant.
	UnboxClimbMatchesItem = true,
	-- a462 : la même chose allumée dans le jeu DEV seulement (Config/ProductIds.IsDev), comme les autres nouveautés.
	UnboxClimbMatchesItemDev = true,
	-- a523 (L-462, Clément 26/11 : « chaque coup de l'animation fait monter la luck ») : pendant l'ouverture d'un colis de
	-- rayon, la chance tirée est la base, puis des coups font monter la chance (« +0.2 LUCK », séries « x2 STREAK »,
	-- rarement « SUPER LUCK! ») ; a526 : visuel, le tirage garde la chance de base (Cantin 28/11) : les gains sont tirés
	-- par le serveur après l'objet, qui est tiré avec la chance de base comme interrupteur coupé ; les chances affichées
	-- (1 IN N, odds) restent la vraie chance. Config/Unbox.New.HitLuck, Shared/UnboxPlan (hitsDraw, hitsBonus),
	-- StoreHeistService.startReveal, Controllers/Reveal/Unbox (BB_UnboxLuckGain). Interrupteur PROD (partout) : true ; false = la chance d'avant (L-376 : ×1 qui monte jusqu'à la chance tirée).
	UnboxHitLuck = true,
	-- a523 : la même chose allumée dans le jeu DEV seulement (Config/ProductIds.IsDev), comme les autres nouveautés.
	UnboxHitLuckDev = true,
	-- a523 (L-442, Clément 27/11 : « plein de versions en fonction des paliers de luck ») : le compteur « ×N LUCK »
	-- (BB_ShelfOpen.Row.Luck, BB_UnboxOdds.Odds) prend le style du palier de Clément (Assets/UI/LuckTiers/Tier_NN : dernier
	-- MinLuck ≤ la chance affichée), au format ×9.99, ×99.9, ×999, ×1.5K, ×250M, ×3.2T ; au passage d'un palier en montée,
	-- rebond Pop et FX_LuckTier_<BurstLevel>. Shared/LuckTiers, Controllers/ShelfOpen/LuckTierStyle. Interrupteur PROD (partout) : true ; false = « ×%.2f LUCK » blanc, comme avant.
	LuckTiers = true,
	-- a523 : la même chose allumée dans le jeu DEV seulement (Config/ProductIds.IsDev), comme les autres nouveautés.
	LuckTiersDev = true,
	-- L-567 point 1 (chef UI 29/11, « l'effet premium de Break and Steal an Egg ») : voile de rareté UI_RarityVeil.Veil chez
	-- l'ouvreur à l'éclatement du colis, à la couleur de sa rareté, à partir de Config/Unbox.New.RarityVeil.From (ou de
	-- l'attribut VeilFrom de l'écran, posé par Clément). Controllers/Reveal/RarityVeil. Interrupteur PROD (partout) : true ; false = aucun voile, UI_Unbox.EdgeGlow comme avant.
	RarityVeil = true,
	-- L-567 : la même chose allumée dans le jeu DEV seulement (Config/ProductIds.IsDev).
	RarityVeilDev = true,
	-- L-567 point 2 : compteur BB_UnboxOdds v2 pendant les coups : trèfle Odds.LuckIcon collé au texte, montée continue (un
	-- chiffre par image, jusqu'à la même luck finale), bulle LuckPop au passage d'un palier seulement, grossit avec la caisse
	-- (Config/Unbox.New.CounterGrow), disparaît à l'éclatement (la cote revient à la révélation). Interrupteur PROD (partout) : true ; false = le compteur d'avant (paliers par coup), exactement.
	UnboxCounterV2 = true,
	-- L-567 : la même chose allumée dans le jeu DEV seulement (Config/ProductIds.IsDev).
	UnboxCounterV2Dev = true,
	-- a593 (Cantin 02/12 ; L-553, L-573 point 2 ; Config/Unbox.New.V5, Shared/UnboxPlan, Controllers/Reveal/Unbox) :
	-- ouverture v5, aperçu. Plus de bond sur le couvercle (ni Unbox_Stomp, ni Unbox_Slam, ni téléportation sur le colis) ;
	-- le dernier coup est un seul coup de masse (Unbox_Hammer) joué en entier, effets au repère Impact ; puis une charge
	-- dont la durée suit la rareté (Unbox_ChargeBrace, Unbox_ChargeHold en boucle qui accélère), l'éclatement
	-- (Unbox_Burst) et un recul de 0,8 stud. Le compteur « ×N LUCK » finit sa montée à la fin de la charge (même valeur
	-- finale). Le serveur borne la scène avec la charge la plus longue. Interrupteur PROD (partout) : true ;
	-- false = l'ouverture d'avant, exactement.
	UnboxV5 = true,
	-- a593 : la même chose allumée dans le jeu DEV seulement (Config/ProductIds.IsDev).
	UnboxV5Dev = true,
	-- L-599 (Clément 02/12 : « pas continu, mais à des moments cruciaux ») : avec le compteur v2 (UnboxCounterV2), le
	-- « ×N LUCK » monte par paliers : il monte, s'arrête un temps à chaque arrêt (seuils MinLuck des Tier_NN franchis,
	-- complétés ou réduits à Config/Unbox.New.CounterSteps.Min à Max arrêts), puis reprend ; même durée totale, même valeur
	-- finale (Shared/UnboxPlan.counterStops et counterStepped, Controllers/Reveal/Unbox.stepCounter). Interrupteur PROD (partout) : true ; false = la montée continue du compteur v2, exactement.
	UnboxCounterSteps = true,
	-- L-599 : la même chose allumée dans le jeu DEV seulement (Config/ProductIds.IsDev).
	UnboxCounterStepsDev = true,
	-- L-600 (Clément 02/12, décisions de Cantin du 05/12) : à l'ouverture d'un colis en zone N ≥ 2, les silhouettes noires
	-- sont tous les objets de la zone N − 1, du plus courant au plus rare, puis l'objet gagné ; le « 1 IN » se voit, monte
	-- vers la cote de chaque objet (ItemOdds.OneIn sans mutation, à l'échelle de sa zone), s'y arrête et reprend ; l'objet
	-- gagné garde sa vraie cote (mutation comprise). Pas raccourci pour tenir en Config/Unbox.New.PrevZone.MaxSpan (6 s).
	-- Zone 1, colis sans zone : les silhouettes d'avant (une par rareté). Shared/UnboxPlan.prevZone, Reveal/Unbox.
	-- Interrupteur PROD (partout) : false (règle C2) ; false = les silhouettes d'avant, exactement.
	UnboxSilhouettesPrevZone = false,
	-- L-600 : la même chose allumée dans le jeu DEV seulement (Config/ProductIds.IsDev).
	UnboxSilhouettesPrevZoneDev = false, -- Cantin (05/12) : « je ne l'aime pas comme ça », éteint ; ancienne animation
	-- Cantin (06/12, suite de L-600, aperçu) : à l'ouverture d'un colis de rayon de magasin PNJ, à la place du passage des
	-- silhouettes, un défilement d'objets des zones d'avant (zone 1 : de la zone 1), en couleurs, à leur place et avec leur
	-- présentation, lents puis de plus en plus vite, qui finit sur l'objet gagné (celui du serveur) ; parfois une feinte (un
	-- objet se pose, les sons se coupent, il sursaute, deux ou trois objets encore). Même durée, même instant de révélation ;
	-- carte, cote, NEW! et son de récompense seulement avec l'objet gagné ; luck finale et grâce face au vigile inchangées.
	-- Décoratif et local (Config/Unbox.New.ItemRoll, Shared/UnboxPlan.roll, Reveal/Unbox ; panneau admin : RollSection).
	-- Lu à chaque ouverture (Config/LiveFeatures.Hot). Interrupteur PROD (partout) : true ; false = les
	-- silhouettes d'avant, exactement.
	UnboxItemRoll = true,
	-- Cantin (06/12) : la même chose allumée dans le jeu DEV seulement (Config/ProductIds.IsDev).
	UnboxItemRollDev = true,
	-- Décision de Cantin (09/12, V0 validée), avec le défilement d'objets (UnboxItemRoll) : chaque objet qui défile montre
	-- son « 1 IN N », calculé comme sur la carte de révélation (sa vraie chance dans sa zone, à l'échelle de la zone) ;
	-- ils défilent du N le plus petit au plus grand, tous au plus celui de l'objet gagné, sauf l'objet de la feinte, plus
	-- rare, qui s'arrête avec son « 1 IN N » en vue avant les objets rapides. Jamais le nom de la rareté avant la
	-- révélation. Texte : BB_UnboxOdds.RollOdds (Contract/UI, facultatif ; absent : un texte V0 du code). Décoratif et
	-- local (Shared/UnboxPlan.rollRise, Reveal/Unbox, Config/Unbox.RollOdds). Lu à chaque ouverture
	-- (Config/LiveFeatures.Hot). Interrupteur PROD (partout) : true ; false = le défilement d'avant, exactement.
	UnboxRollOdds = true,
	-- Cantin (09/12) : la même chose allumée dans le jeu DEV seulement (Config/ProductIds.IsDev).
	UnboxRollOddsDev = true,
	-- L-755 point 1 (retour de Clément du 11/12, validé par Cantin le 11/12) : avec les cotes du défilement (UnboxRollOdds),
	-- le « 1 IN N » n'est plus la cote de chaque objet (des cotes répétées, « 1 IN 3 », « 1 IN 3 », puis des sauts) : un
	-- compteur qui monte en continu, à chaque image, du plus courant à la cote exacte de l'objet gagné (celle de la carte,
	-- du serveur), toujours croissant, qui ralentit à la fin ; deux objets à la suite ne montrent jamais la même cote. Les
	-- objets gardent leur image, seule l'étiquette change ; l'objet de la feinte montre le compteur, plus sa propre cote.
	-- Décoratif et local (Shared/UnboxPlan.countAnchors et countAt, Reveal/Unbox, Config/Unbox.RollOdds.CountUp). Lu à
	-- chaque ouverture (Config/LiveFeatures.Hot). Interrupteur PROD (partout) : true ; false = les cotes par
	-- objet d'avant, exactement.
	UnboxOddsCountUp = true,
	-- L-755 : la même chose allumée dans le jeu DEV seulement (Config/ProductIds.IsDev).
	UnboxOddsCountUpDev = true,
	-- Retour de Cantin (08/12) : avec le défilement d'objets, la fumée de l'éclatement garde son impact puis dégage le
	-- centre dès le premier objet ; la fumée posée sur les objets part sur les côtés, basse (Reveal/SmokeClear,
	-- Config/Unbox.New.ItemRoll.SmokeClear). Décoratif et local. Lu à chaque ouverture (Config/LiveFeatures.Hot).
	-- Interrupteur PROD (partout) : true ; false = la fumée d'avant, exactement.
	UnboxSmokeClear = true,
	-- Cantin (08/12) : la même chose allumée dans le jeu DEV seulement (Config/ProductIds.IsDev).
	UnboxSmokeClearDev = true,
	-- L-706 (VFX-005, validée par Clément le 10/12) : la révélation « façon œuf » après l'ouverture du colis : les 9 effets
	-- FX_Unbox_* (colonnes de couleur à chaque montée de rareté, ambiance, halo or), le poids de BB_Reveal qui monte par
	-- étapes entre Grow et Top (ressort de l'objet et de la ligne, paliers 99 → 100 et 999 → 1 000, couleurs de la ligne),
	-- la classe de taille au marqueur Top (BB_Reveal.SizeClass, LEGENDARY! qui se réduit). Décoratif et local : poids et
	-- rareté du serveur (Reveal/RevealGrow, Reveal/GrowPlan, Config/Unbox.RevealVfx). Lu au début de chaque cinématique
	-- (Config/LiveFeatures.Hot). Interrupteur PROD (partout) : true ; false = la révélation d'avant.
	UnboxRevealGrow = true,
	-- L-706 : la même chose allumée dans le jeu DEV seulement (Config/ProductIds.IsDev).
	UnboxRevealGrowDev = true,
	-- L-725 (Clément 10/12 : « tu gardes les animations de scie, etc. Tu les mets de côté. Juste, il nous faut une
	-- animation où le mec ouvre le colis. Et ensuite, on a l'animation du colis […] où le colis s'excite, grandit, etc.
	-- jusqu'à la taille annoncée. Et après ça, donc le colis s'ouvre. Et après, il y a les index qui défilent. Donc en noir,
	-- les items sont en noir […] jusqu'à arriver au bon objet où il est tombé. Donc au début c'est juste la luck qui
	-- augmente et après quand le colis est ouvert et qu'il y a les objets, là c'est une chance sur nanana qui monte. » ;
	-- V0 validée par Cantin le 10/12 au soir) : à l'ouverture d'un colis, plus d'actions d'outils (Unbox_Hammer, Unbox_Saw…
	-- gardées, pas jouées) : une seule animation Unbox_Open (ANIM-003) ; à son marqueur Impact, le colis grandit par étapes
	-- jusqu'à sa taille annoncée (une rareté du plan par étape) pendant que seule la luck monte ; puis il s'ouvre et les
	-- objets défilent en noir jusqu'à l'objet gagné, avec le « 1 IN N » qui monte ; l'objet gagné se révèle en couleur.
	-- Décoratif et local : plan, rareté, luck et cote du serveur (Config/Unbox.New.OpenSequence, Shared/UnboxPlan,
	-- Controllers/Reveal/Unbox). Unbox_Open absente : l'ouverture d'aujourd'hui (une ligne d'avertissement). La scène de
	-- crochetage (LockpickOnOpen) garde ses gestes. Lu à chaque ouverture (Config/LiveFeatures.Hot). Interrupteur PROD (partout) : true ; false = l'ouverture d'aujourd'hui, exactement.
	UnboxOpenSequence = true,
	-- L-725 : la même chose allumée dans le jeu DEV seulement (Config/ProductIds.IsDev).
	UnboxOpenSequenceDev = true,
	-- Cantin (08/12, « cacher le vigile, et éventuellement les autres joueurs, en local pour la personne qui a
	-- l'animation d'ouverture ») : pendant sa cinématique d'ouverture (HUD masqué, jusqu'à Land), l'ouvreur ne voit plus
	-- les vigiles (lampe et cône compris), les autres joueurs ni les témoins proches ; tout est rendu à la fin ; un vigile
	-- qui le repère réapparaît aussitôt (HideOthersController, Config/Reveal.HideOthers). Local, rien côté serveur. Lu à
	-- chaque ouverture (Config/LiveFeatures.Hot). Interrupteur PROD (partout) : true ; false = comme avant.
	UnboxHideOthers = true,
	-- Cantin (08/12) : la même chose allumée dans le jeu DEV seulement (Config/ProductIds.IsDev).
	UnboxHideOthersDev = true,
	-- Cantin (10/12, Supérette : « il y a une étagère juste derrière nous », l'ouverture vue de trop près) : quand le rayon
	-- d'en face bouche la caméra de l'ouverture ou de la révélation chez l'ouvreur, elle prend un angle dégagé (plus haut,
	-- puis le long de l'allée), sans rien rendre transparent (Reveal/AisleCamera, Config/Reveal.AisleCamera). Local. Lu au
	-- début de chaque cinématique. Interrupteur PROD (partout) : false (règle C2) ; false = la caméra d'avant, exactement.
	UnboxAisleCamera = false,
	-- Cantin (10/12) : la même chose allumée dans le jeu DEV seulement (Config/ProductIds.IsDev).
	UnboxAisleCameraDev = false, -- Cantin 10/12 : coupé (la caméra changée met le perso contre une étagère) ; remplacé par le masquage des étagères
	-- Cantin (10/12, Supérette : « reviens comme avant […] l'écran recule comme il était à la base, mais tu caches
	-- l'étagère qui bloque le visuel de l'animation ») : chez l'ouvreur, la caméra de l'ouverture et de la révélation garde
	-- sa place d'avant (plus collée devant le rayon d'en face) et les meubles du magasin qui coupent la vue, du côté de la
	-- caméra, sont cachés en entier, en local, avec un fondu, puis rendus exactement à la fin (Reveal/HideShelves,
	-- Config/Reveal.HideShelves). Lu au début de chaque ouverture (Reveal/Unbox.Begin). Interrupteur PROD (partout) : true ; false = la caméra d'avant, exactement (rapprochée devant le meuble, ou 12 pièces cachées au plus).
	UnboxHideShelves = true,
	-- Cantin (10/12) : la même chose allumée dans le jeu DEV seulement (Config/ProductIds.IsDev).
	UnboxHideShelvesDev = true,
	-- L-601 (Clément 02/12 : « la boîte doit être proportionnelle à l'item ») : avec l'espacement v2 (UnboxSpacingV2), le
	-- colis grossi de l'ouverture vise la taille de l'objet qui en sort (plus grand côté à sa taille de révélation ×
	-- Config/Unbox.New.BoxFit.Ratio), jamais plus gros qu'avant ni plus petit que le colis du rayon (Reveal/Unbox.growTarget).
	-- Interrupteur PROD (partout) : true ; false = le colis grossit comme avant, exactement.
	BoxFitsItem = true,
	-- L-601 : la même chose allumée dans le jeu DEV seulement (Config/ProductIds.IsDev).
	BoxFitsItemDev = true,
	-- a486 (Cantin, 25/11 ; note d'a479 « économie B/T ») : table 2 de l'économie (Config/Economy : raretés × 60, zone 6 à
	-- Speed 30T, tapis à 6 crédits par seconde et 25 niveaux, prix refaits, classements à part, profils convertis au
	-- chargement dans les deux sens). Lu par Config/Economy seul, au chargement : chaque module de Config prend ses
	-- nombres dans la table active, aucun service ne lit cet interrupteur. Interrupteur PROD (partout) : true ; false = la table 1, l'économie d'avant, intacte. Pas dans LiveFeatures.Hot :
	-- une clé Feature_EconomyBT du Creator Hub est prise au prochain serveur.
	EconomyBT = true,
	-- a486 : la même chose allumée dans le jeu DEV seulement (game.GameId = DevGameId, Config/Economy.IsDev) ; le jeu
	-- DEV lit alors un store de profils neuf (Economy, DevStoreName de la table 2 : profils DEV remis à zéro).
	EconomyBTDev = true,
	-- a486 (Cantin, 25/11) : la renaissance avec la table 2 de l'économie. false partout, DEV compris : avec la table 2
	-- la renaissance est coupée (montants à resimuler), quel que soit Features.Rebirth (Config/Rebirths.Enabled). Avec
	-- la table 1, Features.Rebirth garde seul son effet.
	RebirthBT = false,
	-- Cantin (06/12) : la renaissance avec la table 2, allumée dans le jeu DEV (et TEST, Config/Economy.IsDev) seulement,
	-- avec les montants recalculés pour la règle « seul l'argent part » (L-545 ; Config/Economy, RebirthCash de la table 2
	-- du poids V2 : variante A, 250Qa à 300Qi). Lu par Config/Economy seul (Economy.RebirthAllowed), au chargement, comme
	-- RebirthBT. false = la renaissance coupée avec la table 2, comme avant.
	RebirthBTDev = false,
	-- a486 (Cantin, 25/11 ; note d'a479, section 5) : modèle de chance « R2, sans plafond » (Config/ShelfOpen.LuckV2,
	-- Shared/OpenLuck) : chance achetée = personnelle (×3, 30 min) × arbre (BoxLuck) × serveur ; à l'ouverture d'un
	-- colis les taux du ×8 et du ×10 sont multipliés par elle (pris sur le ×1) et le ×N tiré aussi ; la chance du
	-- serveur augmente en plus la rareté des colis mis en rayon, les mutations d'effet et, avec la chance personnelle,
	-- la roue. Indépendant de EconomyBT. Interrupteur PROD (partout) : true ; false = la chance d'a476.
	LuckModelV2 = true,
	-- a486 : la même chose allumée dans le jeu DEV seulement (Config/ProductIds.IsDev), comme les autres nouveautés.
	LuckModelV2Dev = true,
	-- Cantin (07/12 : « laisse le ×3 Luck en attente de décision explicite ») : avec la boutique Robux ET LuckModelV2
	-- allumés, la dose « ×3 Luck » (produit Luck3, créé en DEV et en PROD) devient vendable (Config/Monetization,
	-- Ready = LUCK_V2) : un objet payant au hasard, règle de Roblox et questionnaire de maturité à revoir d'abord (plan
	-- de sortie, 3.2). true = sa carte reste visible avec « Soon » et rien n'est vendu (Id lu 0 : ni fenêtre d'achat ni
	-- reçu accepté, comme la caisse exclusive et la Server Luck sans produit). false partout = comme avant, rien ne
	-- change (le DEV habituel compris). Un seul
	-- interrupteur, sans variante Dev. Lu par Config/Monetization au chargement : pris au prochain serveur.
	Luck3OnHold = false, -- Cantin 13/12 : « oui » au déblocage (même contrôle PolicyService que la Server Luck)
	-- Chef code (07/12) ; Cantin (11/12 : « dans le dev publié, on s'en fout, tu peux couper ») : achats Robux dans le jeu
	-- DEV PUBLIÉ. Ce n'est pas une fonction du jeu mais une soupape : true = achats permis ; false (ici) = achats COUPÉS sur
	-- ce serveur, exactement comme sur le jeu TEST (Config/ProductIds : PurchasesDisabled vrai, Pick rend 0 pour toute
	-- offre) : la boutique s'ouvre avec ses cartes, chacune dit « Not available in test », aucune fenêtre d'achat ne
	-- s'ouvre, aucun reçu n'est accordé. N'a d'effet que dans le jeu DEV PUBLIÉ (jamais en PROD, même avec une clé posée
	-- par erreur ; jamais dans Studio, où un achat Robux est un achat de test qui ne prend aucun Robux : Cantin, 07/12).
	-- Lu par Config/ProductIds au chargement : pris au prochain serveur. Côté client, voir aussi
	-- Config/ProductIds.PurchasesBlocked (client sans l'état du serveur). Cantin (14/12) : s'appelait V1CandidatePurchases
	-- jusqu'à la suppression du profil « V1 candidate » (clé de ConfigService : Feature_DevPublishedPurchases).
	-- 25/12 (Cantin : « aucun achat ne marche dans le dev ») : true. En Team Test, le serveur tourne chez Roblox (IsStudio faux) et se
	-- croyait dans le DEV publié : il refusait tout. Le DEV est privé (l'équipe seule) ; Studio et Team Test : achats de test, gratuits ;
	-- entrer dans le DEV publié depuis l'appli Roblox : vrais Robux.
	DevPublishedPurchases = true,
	-- a513 (Cantin, 27/11 ; liaison L-444 b) : poids → revenu proportionnel (10 kg ×1, 100 kg ×10, 10 000 kg ×1 000 :
	-- Config/Weight.IncomeExponentV2), paliers de poids V2 (10 000 kg à 1 sur 500 : Weight.TiersV2) et prix de la table 2
	-- remis à l'échelle (Config/Economy, TABLE_2_WEIGHT_V2). Lu par Config/Economy seul (Economy.WeightIncomeV2), au
	-- chargement, et seulement avec la table 2 : avec la table 1 (PROD), rien ne change. Interrupteur PROD (partout) : true ; false = le poids d'aujourd'hui (racine cubique) et les prix de la table 2 d'aujourd'hui.
	WeightIncomeV2 = true,
	-- a513 : la même chose allumée dans le jeu DEV et le jeu TEST seulement (Config/Economy.IsDev).
	WeightIncomeV2Dev = true,
	-- a528 (Cantin, 28/11 ; rappelé le 07/12 : « les 10 000 kg, ce n'est plus un cap, c'est infini ») : le TIRAGE du poids
	-- va au-delà de 10 000 kg. a528b : le dernier palier (10 000 kg pile, 0,2 % à ×1 avec les paliers V2) devient
	-- « 10 000 kg et plus » ; le poids y est tiré à part, sans la chance (Config/Weight.TailAlpha : un quart à 20 000 kg
	-- ou plus, 1 % à 100 000 kg ou plus), d'où les étiquettes Titan (Weight.TitanFrom) et Cosmic (Weight.CosmicFrom) ; le
	-- panneau admin accepte un poids au-delà de 10 000 kg (prochain colis) et tire dans le palier Titan ou Cosmic
	-- demandé ; 10 000 kg pile s'écrit « 10K kg ». Le revenu suit le poids entier : avec le poids V2 (revenu
	-- proportionnel), le revenu moyen d'un tirage monte d'environ 17 % à chance ×1, porté par ces gros lots rares.
	-- Depuis le 07/12, la LECTURE d'un poids ne dépend plus de cet interrupteur : un objet de plus de 10 000 kg déjà
	-- dans un profil est gardé tel quel au chargement, compte en entier (revenu, revente), garde son étiquette Titan ou
	-- Cosmic et s'écrit en K, M, B, partout (Shared/ItemWeight) ; la taille du modèle reste plafonnée
	-- (Weight.MaxVisualScale). Lu par Config/Weight (Weight.Tail).
	-- Interrupteur PROD (partout) : true ; false = le tirage et l'admin donnent 10 000 kg au plus, comme avant.
	WeightTail = true,
	-- a528 : la même chose allumée dans le jeu DEV et le jeu TEST seulement (Config/GameEnv.IsDevLike).
	WeightTailDev = true,
	-- Cantin 28/11, variante A : la courbe de la taille Config/Weight.ScaleCurve passe à ×5 à 100 kg, ×12 à 500 kg, ×20 à
	-- 1 000 kg, ×40 à 2 500 kg, ×80 à 5 000 kg, ×160 à 10 000 kg (environ 400 studs ; MaxVisualScale ×160), et ce qui
	-- suit la grande taille hors de l'ouverture. L'objet porté et le même objet tombé au sol gardent leur taille de l'ouverture
	-- (Weight.CarryMaxScale ×160 au lieu de ×16, CarryService) ; l'invite « Grab » d'un objet tombé est posée au sol, à
	-- son pivot (BatController), et plus au centre de sa pièce principale (à 200 studs de haut pour 10 000 kg) ; la place
	-- de fin de l'ouverture est bornée (Config/Unbox.New.EndStandMax, Reveal/Unbox) pour que le perso ne soit pas
	-- envoyé hors du magasin ni pris pour une téléportation (AntiCheat.TeleportDistance). Plafonds inchangés : présentoir
	-- (×16 et FitSize ; grossissement DisplaySize sur la courbe d'avant), au sol de la boutique (×16), en main
	-- (HeldMaxScale, ×16 avec RaritySizeEverywhere) ; sous ces plafonds, la taille suit la nouvelle courbe. Revenu
	-- inchangé (IncomeExponent). Lu par Config/Weight (Weight.HugeSize), CarryService, BatController et Reveal/Unbox.
	-- Cantin 29/11 (4 bugs, Shared/HugeItems ; valeurs dans Config/Weight) : (1) en main, l'objet garde sa taille du porté
	-- (au plus ×160 : ni HeldMaxScale, ni ×16, même sans RaritySizeEverywhere) ; (2) la pose au sol de sa boutique se
	-- décide par l'emplacement cliqué : dans sa boutique, plus de portée ; pris = un présentoir proche, un objet déjà posé
	-- (son pied ou l'emprise au sol de sa boîte), le décor solide, mais plus un objet exposé qui déborde ; (3) un objet
	-- posé au sol (et un objet exposé sur un présentoir sans FitSize) garde son haut sous le plafond direct au-dessus de
	-- lui, ×16 gardé s'il est plus petit ; (4) un gros objet (un côté ≥ Weight.GrabBoxFrom) se prend à la distance de sa
	-- boîte (tombé au sol, posé au sol : reprise et vol), invite au point de la boîte le plus proche du perso.
	-- Interrupteur PROD (partout) : true ; false = tout comme avant (courbe ×16, porté au plus ×16, invite au centre,
	-- place de fin d'avant).
	HugeWeightSize = true,
	-- Cantin 28/11 : la même chose allumée dans le jeu DEV et le jeu TEST seulement (Config/GameEnv.IsDevLike).
	HugeWeightSizeDev = true,
	-- Cantin (06/12 : « il faut mettre en place le poids pour tous les colis du jeu, ils sont oubliés dans certains
	-- colis ») : l'objet de chaque colis reçoit un poids tiré comme celui d'un colis de rayon de magasin PNJ (la même
	-- fonction, Prize/Weigh.Roll : Shared/ItemWeight.Roll, paliers de Config/Weight ; la taille Huge, Colossal… suit le
	-- poids), enregistré dans le profil (Items[uid].Weight) au moment où l'objet est créé. Sources qui l'oubliaient :
	-- rayons d'événement (camion, fourgon blindé, coffre de la Fortune Tower sans taille garantie) et pluie d'objets,
	-- avec la chance de l'ouverture (StoreHeistService) ; objets offerts (récompenses du jour, de la semaine et du temps
	-- de jeu, roue, quêtes, codes, classement de la semaine, fourgon dans l'inventaire : UnboxService.GiveItem,
	-- GiveBoxRarityItem, GiveZoneBoxItem) et caisse exclusive (MonetizationService), à chance ×1 (V0) ; la carte de
	-- l'ouverture d'un colis offert ou de la caisse montre ce poids et sa taille (avant : 10 kg). Le poids fait le
	-- revenu : le revenu et le prix de revente de ces objets suivent leur poids, comme ceux d'un objet de rayon. Rareté,
	-- objet et mutation d'effet tirés comme avant (le poids est tiré après eux). Lu à chaque don (LiveFeatures.Hot).
	-- Allumé en PROD (true fait foi) ; false = ces objets sans poids, exactement comme avant (10 kg affichés, puis écrits
	-- au chargement suivant par ItemWeight.Migrate).
	WeightAllBoxes = true,
	-- La même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	WeightAllBoxesDev = true,
	-- a513 (Cantin, 27/11, « tout V0 ») : les bonus de chance s'additionnent comme le joueur les lit (×3 et ×2 donnent
	-- ×5 : la somme des bonus actifs, ×1 sans aucun) au lieu de se multiplier : arbre (BoxLuck), chance du serveur (×2, ×4, ×8),
	-- chance personnelle (×3 Luck) ; la chance tirée à l'ouverture (×1 à ×10) multiplie ensuite ce total (×4 tiré avec
	-- ×5 de bonus = ×20). Shared/OpenLuck (Combine, Bought). Indépendant de WeightIncomeV2. Interrupteur PROD (partout) : true ; false = les bonus multipliés, comme avant.
	LuckAdditive = true,
	-- a513 : la même chose allumée dans le jeu DEV et le jeu TEST seulement (Config/ProductIds.IsDev).
	LuckAdditiveDev = true,
	-- a440 (lot 6 du check-up a417, R13 ; décision C1 de Cantin, 24/11 : « colis de zone partout ») : plus de types de
	-- colis Standard / Premium / Luxe hors des rayons. Le camion, les cadeaux du jour J2 et J4 et les codes « Item »
	-- donnent un colis de zone (Shared/ZoneBoxOdds ; ancien type → règle : Config/Rewards.TierZoneBox), la Fortune Tower
	-- tire ses caisses dans Config/FortuneTower.ZoneBox (Shared/ZoneBoxEverywhere). J7 est un colis Épique ou mieux,
	-- allumé comme coupé ; aucune migration de profil (aucun colis typé n'y reste). Interrupteur PROD (partout) : true ; false = les types et leurs tables (Balance.Heist.BoxTiers,
	-- Rarities.BoxOdds), comme avant.
	ZoneBoxEverywhere = true,
	-- a440 : la même chose allumée dans le jeu DEV seulement (Config/ProductIds.IsDev), comme les autres nouveautés.
	ZoneBoxEverywhereDev = true,
	-- a459 (L-354, Clément 24/11) ; a459b, a459c (L-367, règle finale de Cantin 25/11) : sur un présentoir, la vraie taille
	-- du modèle × le facteur de sa rareté (minimum / modèle médian de la rareté, au moins ×1, Config/DisplaySize : 4, 5 ou 7 studs),
	-- remontée au minimum si elle reste en dessous, puis grossie par le poids (×1 à ×1,25 / ×1,5 / ×2), réduite seulement
	-- par la place physique (plafond du présentoir, voisins), au lieu de la taille de son poids.
	-- Interrupteur PROD (partout) : true ; false = taille du poids et FitSize, comme avant.
	DisplayRaritySize = true,
	-- a459 : la même chose allumée dans le jeu DEV seulement (Config/ProductIds.IsDev), comme les autres nouveautés.
	DisplayRaritySizeDev = true,
	-- a491 (L-429, idée 10 de « pousser un œuf », validée par Clément le 26/11 ; Config/DisplaySize.Trophies) : trophées
	-- plus gros. Sur un présentoir, un objet a au moins 2,5 studs de haut à ×1 (5 studs à 10 kg, la hauteur du perso) ; un
	-- objet plat est compté par la moitié de son plus grand côté. Avec la taille par rareté (DisplayRaritySize) : la plus
	-- grande des deux tailles. Puis la place physique réduit, comme avant. Le colis de l'ouverture a 3 studs de haut au
	-- départ (0,6 fois le perso), puis grossit de UpgradeGrow par amélioration, comme avant ; les colis des rayons ne
	-- changent pas. Interrupteur PROD (partout) : true ; false = comme avant.
	BiggerTrophies = true,
	-- a491 : la même chose allumée dans le jeu DEV seulement (Config/ProductIds.IsDev), comme les autres nouveautés.
	BiggerTrophiesDev = true,
	-- a536 (L-502 et L-504, recette du chef animation du 28/11 ; Config/Unbox.New StandFaceGap à EndStandMinGap,
	-- Controllers/Reveal/Unbox) : espacement v2 de l'ouverture. Le colis garde la taille de son BOX_ pendant les coups,
	-- le perso se tient à la demi-largeur du colis + 2 studs, et le colis grossit (OpenBoxHeight × UpgradeGrow) dans le
	-- nuage de la téléportation qui précède Unbox_Slam ; à l'éclatement, le perso va au sol à 4,5 studs au moins de
	-- l'objet, tourné vers lui (au lieu du recul). Interrupteur PROD (partout) : true ; false = colis grossi dès le départ, StandSide, recul, comme avant.
	UnboxSpacingV2 = true,
	-- a536 : la même chose allumée dans le jeu DEV seulement (Config/ProductIds.IsDev).
	UnboxSpacingV2Dev = true,
	-- Bug de Cantin du 28/11 (server/Services/Reveal/Spot, Config/Unbox.RevealSpot) : l'ouverture d'un colis offert
	-- (récompenses, roue) ou de la caisse exclusive ne se joue plus dans le gros cadeau (RewardsZone) ni dans un mur :
	-- avant l'ouverture, le serveur pose le perso sur un sol libre hors du modèle, tourné vers l'extérieur. Lu à chaque
	-- ouverture (Config/LiveFeatures.Hot). Interrupteur PROD (partout) : true ;
	-- false = l'ouverture part de là où est le perso, comme avant.
	RevealSpotOutside = true,
	-- La même chose allumée dans le jeu DEV seulement (Config/ProductIds.IsDev).
	RevealSpotOutsideDev = true,
	-- a536 (L-508, Controllers/Reveal/Unbox.takeTool et poseTool) : un TOOL_Unbox_* livré en Tool est posé dans la main
	-- avec son Grip (Handle = RightGripAttachment × Grip⁻¹, comme Roblox pour un Tool en main). Interrupteur PROD (partout) : true ; false = un Tool n'est pas posé (seuls les Model et les pièces le sont), comme avant.
	UnboxToolGrip = true,
	-- a536 : la même chose allumée dans le jeu DEV seulement (Config/ProductIds.IsDev).
	UnboxToolGripDev = true,
	-- a496 (règle de Cantin, 26/11 ; Config/DisplaySize, étapes 1 à 3) : le minimum de taille par rareté (facteur du modèle
	-- médian, minimum 4, 5 ou 7 studs, grossissement par le poids) vaut partout : en main (HeldItemService), porté
	-- (CarryService), au sol (DisplayService.BuildFloorItem) et à l'ouverture dans le magasin PNJ (StoreHeistService :
	-- l'objet du rayon et la taille envoyée à RevealController). Hors présentoir, l'objet prend la plus grande des deux
	-- tailles (rareté, poids), sans plafond (ni Weight.HeldMaxScale ni Weight.CarryMaxScale) ; le présentoir et le socle
	-- « BEST ITEM » ne changent pas. Interrupteur PROD (partout) : true ;
	-- false = la taille du poids et ses plafonds, comme avant.
	RaritySizeEverywhere = true,
	-- a496 : la même chose allumée dans le jeu DEV seulement (Config/ProductIds.IsDev), comme les autres nouveautés.
	RaritySizeEverywhereDev = true,
	-- a459 (L-306, Cantin 25/11) : l'objet du socle du plus rare (RarestDisplay, copie RarestItem de VfxController) flotte
	-- exactement comme sur les présentoirs (ItemIdleController, Config/DisplayMotion). Interrupteur PROD (partout) : true ; false = l'objet du socle reste immobile, comme avant.
	RarestFloat = true,
	-- a459 : la même chose allumée dans le jeu DEV seulement (Config/ProductIds.IsDev), comme les autres nouveautés.
	RarestFloatDev = true,
	-- a485 (L-351 question 2, réponse de Clément du 25/11 : V0 gardés) : le gamepass ×2 Training devient « ×4 Training »
	-- (×4, nom et effet de Config/Monetization) et ne se cumule plus avec ×2 Speed : le plus fort des deux compte
	-- (Monetization.TrainingMultiplier, lu par MonetizationService et HudMenuController). Interrupteur PROD (partout) : true ; false = « ×2 Training » et ×2 Speed font chacun ×2 et se multiplient (×4 avec les deux), comme avant.
	TrainingX4 = true,
	-- a485 : la même chose allumée dans le jeu DEV seulement (Config/ProductIds.IsDev), comme les autres nouveautés.
	TrainingX4Dev = true,
	-- a485 (L-351, brief point 5) : la carte « +4 Displays » de la boutique Robux ne se montre que si la boutique du joueur a
	-- ses présentoirs bonus DisplaySlot_21 à _24 (Floor_2 compris ; attribut ExtraStandsReady posé par MonetizationService,
	-- lu par RobuxShopController ; gamepass déjà possédé : carte « Owned » montrée). Interrupteur PROD (partout) : true ; false = la carte se montre toujours, comme avant.
	ExtraStandsGate = true,
	-- a485 : la même chose allumée dans le jeu DEV seulement (Config/ProductIds.IsDev), comme les autres nouveautés.
	ExtraStandsGateDev = true,
	-- a485 (L-351 question 6) : dans un serveur privé payant (game.PrivateServerOwnerId ≠ 0), les classements de la semaine
	-- ne comptent rien : aucune écriture, ni revenu ni vol de la semaine qui monte (WeeklyLeaderboardService). Interrupteur PROD (partout) : true ; false = un serveur privé compte comme les autres, comme avant.
	WeeklyNoPrivate = true,
	-- a485 : la même chose allumée dans le jeu DEV seulement (Config/ProductIds.IsDev), comme les autres nouveautés.
	WeeklyNoPrivateDev = true,
	-- a492 (L-430, Clément 26/11 : « Quand un panneau est ouvert, tous les autres UI doivent disparaître. ») : tant qu'une
	-- fenêtre est ouverte (Config/UiMotion.Windows, PanelFocus.Extra, ou un ScreenGui avec l'attribut Focus ou HideHud =
	-- true), tous les autres écrans UI_* sont cachés (Controllers/UI/PanelFocus, HudMask) sauf PanelFocus.Keep et
	-- HeistFeel.NeverMask, puis remis tels qu'ils étaient ; en ouvrir une ferme l'autre (UI/Motion). Client seul.
	-- Interrupteur PROD (partout) : true ; false = HudHide d'avant (seuls UI_HUD et UI_Hotbar cachés), intact.
	PanelFocus = true,
	-- a492 : la même chose allumée dans le jeu DEV seulement (Config/ProductIds.IsDev), comme les autres nouveautés.
	PanelFocusDev = true,
	-- a503 (décision de Cantin du 26/11) : PvP libre à la batte dans le couloir. Hors zone safe, n'importe qui frappe
	-- n'importe qui à tout moment ; en zone safe, seule la défense de sa boutique (propriétaire ou bot) ; plus
	-- d'immunité après un coup ; un coup dans le couloir éjecte la cible en ragdoll puis l'assomme (BatService,
	-- Config/Bat, Shared/Ragdoll). Interrupteur PROD (partout) : true ; false = la batte d'avant, intacte
	-- (porteurs seulement, immunité de 3 s, recul sans ragdoll). Lu à chaque coup (Config/LiveFeatures.Hot).
	BatFreePvP = true,
	-- a503 : la même chose allumée dans le jeu DEV seulement (Config/ProductIds.IsDev), comme les autres nouveautés.
	BatFreePvPDev = true,
	-- Cantin (05/12, « la batte rate trop ») : portée du coup + marge = vitesse réelle de la cible × (ping du frappeur +
	-- Bat.ReachV2.PadLatency), au plus Bat.ReachV2.PadMax studs ; cône devant le frappeur de 2 × Bat.ReachV2.FrontHalfAngle.
	-- Interrupteur PROD (partout) : true ; false = la portée d'avant (7 studs nets, cône de 120°). Lu à chaque coup.
	BatReachV2 = true,
	BatReachV2Dev = true,
	-- Retours des testeurs du 05/12 (Cantin : « corrige tout ce qui est à toi »). PROD allumé comme le DEV.
	-- n°16 : sur téléphone, colonnes tactiles de UI_HUD (LeftRailTouch, RightRailTouch) au lieu de celles du PC (HudController).
	HudTouchRails = true,
	HudTouchRailsDev = true,
	-- Cantin (05/12) : les deux développeurs (Config/Leaderboard.HiddenUserIds) n'apparaissent dans aucun classement, dans
	-- tous les jeux : allumé en PROD aussi, à sa demande (LeaderboardService.IsHidden). false = montrés comme tout le monde.
	LeaderboardHideDevs = true,
	-- n°3 : la bannière d'événement rallumée par HudMask à la fin d'une poursuite sans rien à montrer se recoupe
	-- (EventBannerController).
	EventBannerResync = true,
	EventBannerResyncDev = true,
	-- n°15 : le panneau d'amélioration du tapis donne le gain par seconde dans l'unité du HUD et des bulles (× trail,
	-- × boost d'entraînement) au lieu du gain brut (UpgradeController).
	TreadmillSignShown = true,
	TreadmillSignShownDev = true,
	-- a456 (L-334, Clément 24/11 : « tes vitres te bloquent aussi, tu sors par la porte ») : dans sa boutique, le
	-- propriétaire ne traverse plus que sa porte (PlotDoor/Window) ; les murs invisibles PlotBarrier et Stage_j/Barriers
	-- restent solides pour lui comme pour les autres (PlotDoorController, client seul). Interrupteur PROD (partout) : true ; false = le propriétaire traverse ses murs, comme avant (L-050).
	OwnerSolidWalls = true,
	-- a456 : la même chose allumée dans le jeu DEV seulement (Config/ProductIds.IsDev), comme les autres nouveautés.
	OwnerSolidWallsDev = true,
	-- a508 (L-474 point 1, chef UI 26/11) : récompense réclamée, DailyClaimButton et WeeklyClaimButton de UI_Rewards prennent
	-- le dégradé gris ClaimedGradient de Clément (UIGradient caché dans le bouton, par exemple Face.ClaimedGradient) à la
	-- place de leurs autres UIGradient voisins, rendus tels quels ensuite (RewardsController). Sans ClaimedGradient : rien ne
	-- change. Interrupteur PROD (partout) : true ; false = le bouton d'avant, intact.
	RewardsClaimedGrey = true,
	-- a508 : la même chose allumée dans le jeu DEV seulement (Config/ProductIds.IsDev), comme les autres nouveautés.
	RewardsClaimedGreyDev = true,
	-- a508 (L-475 point 2, Clément 26/11 : textes des tuiles de 5 à 8 px sur téléphone) : sur téléphone (tactile sans
	-- clavier), l'arbre de compétences s'ouvre zoomé à UiMotion.SkillTree.PhoneZoom, centré sur la dernière tuile achetée ;
	-- le glisser déplace, le pincement va jusqu'à PhoneZoomMax (SkillTreeController, SkillTree/Nav). Interrupteur PROD (partout) : true ; false = l'ouverture d'avant (zoom StartTilePx, centre de l'arbre), intacte.
	SkillTreePhoneZoom = true,
	-- a508 : la même chose allumée dans le jeu DEV seulement (Config/ProductIds.IsDev), comme les autres nouveautés.
	SkillTreePhoneZoomDev = true,
	-- Cantin (08/12, retour sur l'arbre : « on voit un +0% de partout ») : chaque tuile écrit dans Info.Gain (texte de
	-- Clément, L-412) le bonus actuel de ce que le joueur a acheté, dans l'unité du nœud (Config/SkillTree.Bonus : « +8 hits »,
	-- « +30 min », « ×1.1 luck », « +0 hits » au niveau 0). Lu à chaque rafraîchissement de l'écran (SkillTreeController).
	-- Interrupteur PROD (partout) : true ; false = le texte posé par Clément, intact (« +0% »), comme aujourd'hui.
	SkillTreeBonusText = true,
	-- La même chose allumée dans le jeu DEV seulement (Config/ProductIds.IsDev), comme les autres nouveautés.
	SkillTreeBonusTextDev = true,
	-- Cantin (09/12, « pour l'arbre de compétences, on retire, ok » ; audit docs/claude/notes/2026-12-08_arbre-competences-audit.md,
	-- V0 en entier) : arbre révisé (Config/SkillTree, SkillTreeService). Walls et Cameras retirés, leurs acheteurs remboursés
	-- une fois en argent du jeu au chargement du profil (somme des prix payés, table active) ; OfflineTime1 et OfflineTime2
	-- fusionnés en OfflineTime à 2 niveaux (niveau = OT1 + OT2, plafond hors ligne inchangé) ; Traps s'ouvre après
	-- Reinforced Door 2 (un Traps acheté est gardé) ; Guards et Door Guard retirés (tuiles cachées) ; décor des caméras et
	-- Stage_3/Walls toujours visibles. Lu au chargement des modules. Interrupteur PROD (partout) : true ;
	-- false = l'arbre d'aujourd'hui, aucune migration ni remboursement.
	SkillTreeV2 = true,
	-- La même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	SkillTreeV2Dev = true,
	-- Cantin (09/12, « qu'un joueur comprenne d'un coup d'œil ce qu'il possède, puis ce que son prochain achat lui
	-- apporte ») : arbre lisible (SkillTreeController, Shared/SkillTreeReadable). Tuile : Info.TileName = le nom seul,
	-- Info.Gain = la valeur actuelle totale et son unité (« 80 hits », « 6%/s », « ×1 », « 3h max », « Off » / « On ») ;
	-- InfoPanel : Base, Upgrade bonus, Total, et « Current → Next » tant qu'un niveau reste achetable (dans NodeStat et
	-- NodeEffect, ou dans les lignes facultatives InfoPanel.Breakdown de Clément) ; HelpLabel selon
	-- UserInputService.PreferredInput (souris, tactile, manette). Valeurs lues aux mêmes sources que le serveur
	-- (PvP.DoorHits + Effects, Balance, Lock, Offline.CapHours). Lu à chaque rafraîchissement. Interrupteur PROD (partout) : true ; false = les textes d'aujourd'hui, exactement.
	SkillTreeReadable = true,
	-- La même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	SkillTreeReadableDev = true,
	-- Cantin (09/12, arbre de compétences : une tuile d'attaque contre la porte des boutiques des autres joueurs, et Reinforced
	-- Door revue) : la porte d'une boutique (joueur et bot) a Config/PvP.DoorHits = 30 PV au lieu de 40 ; Reinforced Door
	-- (GlassThickness) +4 par niveau (34 à 50) au lieu de +8, en « HP » ; nouvelle tuile Door Breaker (Config/SkillTree, Tile_DoorBreaker,
	-- 5 niveaux aux prix de Reinforced Door, ouverte dès le début) : chaque coup compté sur la porte d'une autre boutique
	-- retire 1, puis 1,2 / 1,4 / 1,6 / 1,8 / 2 (WindowService.GetDoorDamage, posé par SkillTreeService), quelle que soit
	-- l'arme ; à plusieurs, les dégâts s'additionnent ; plafond de coups par seconde inchangé. PV décimaux au serveur (la porte
	-- casse à ≤ 0), écrits à l'entier supérieur (Format.hp). Lu au chargement des modules. Interrupteur PROD (partout) : true ; false = 40 coups, +8 par niveau, « hits », pas de tuile, exactement comme avant (un niveau de Door Breaker acheté
	-- sur le DEV reste dans le profil, sans effet).
	DoorBreaker = true,
	-- La même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	DoorBreakerDev = true,
	-- a518 (L-437, Clément 27/11 : « les vigiles doivent être 1,5 fois plus gros que les joueurs ») : chaque vigile de
	-- magasin et de nuit en jeu est mis à Config/Guards.Scale.Size (Model:ScaleTo du clone, jamais le modèle de Clément),
	-- agent du chemin plafonné (Guard/Scale). Interrupteur PROD (partout) : true ; false = la taille des modèles.
	GuardScale = true,
	-- a518 : la même chose allumée dans le jeu DEV (et TEST) seulement (Config/ProductIds.IsDev).
	GuardScaleDev = true,
	-- a518 (L-438, Clément 27/11 : « les vigiles doivent tourner dans le magasin au lieu qu'ils apparaissent de nulle
	-- part ») : un vigile par magasin PNJ fait sa ronde dedans (Guard/DayPatrol, Config/Guards.DayPatrol) ; c'est lui qui
	-- part au vol, et il reprend sa ronde en rentrant. PROD : true ; false = le vigile qui sort du GuardSpawn au vol.
	GuardDayPatrol = true,
	-- a518 : la même chose allumée dans le jeu DEV (et TEST) seulement (Config/ProductIds.IsDev).
	GuardDayPatrolDev = true,
	-- a518 (L-426, Clément 25/11 et 26/11) : attrapé par un vigile de magasin, le voleur part en ragdoll assez loin
	-- (Guard/CatchRagdoll, Config/Guards.CatchRagdoll), l'objet reste au sol et le vigile rentre au GuardSpawn ; il
	-- revient si quelqu'un reprend l'objet. PROD : true ; false = la poussée d'avant, le vigile garde l'objet.
	GuardCatchRagdoll = true,
	-- a518 : la même chose allumée dans le jeu DEV (et TEST) seulement (Config/ProductIds.IsDev).
	GuardCatchRagdollDev = true,
	-- a537 (L-501, Clément 28/11 : « Ragdoll seul ») : à la capture de jour en ragdoll (GuardCatchRagdoll ci-dessus), seul
	-- le ragdoll se joue : plus de Knockdown pendant le ragdoll (ChaseController), GetUp gardé une fois relevé, ni plan de
	-- capture ni écran « CAUGHT! » (remote CatchScene pas envoyé, CatchSceneController). Nuit, batte, policier : inchangés.
	-- PROD : true ; false = Knockdown et la mise en scène de capture pendant le ragdoll, comme avant.
	GuardCatchRagdollOnly = true,
	-- a537 : la même chose allumée dans le jeu DEV (et TEST) seulement (Config/ProductIds.IsDev).
	GuardCatchRagdollOnlyDev = true,
	-- a600 (02/12, premier aperçu, à juger avec Clément) : à la capture de jour en ragdoll (GuardCatchRagdoll ci-dessus),
	-- projection qui croît avec la vitesse réelle du vigile au choc, bornée (Config/Guards.CatchRagdoll.V2), torse qui
	-- bascule dès le choc, collisions limitées aux 15 pièces du corps R15 (ni HumanoidRootPart, ni accessoires, ni aura,
	-- ni outil), rendues telles quelles au relevé. PROD : true ; false = la projection d'avant (Speed et AirTime
	-- fixes, toutes les pièces sauf la racine heurtent le décor, aucune bascule).
	CatchThrowV2 = true,
	-- a600 : la même chose allumée dans le jeu DEV (et TEST) seulement (Config/ProductIds.IsDev).
	CatchThrowV2Dev = true,
	-- Cantin (09/12, « le ragdoll est hyper puissant […] mettre une limite max ») : plafond commun des projections en
	-- ragdoll simulées par le serveur (capture de jour Guard/CatchRagdoll, coup de batte libre BatService ; Shared/RagdollCap,
	-- valeurs Config/GlassThrow.RagdollCap) : vitesses horizontale et verticale bornées, corps arrêté à MaxDistance studs
	-- du départ (la glissade après le vol). PROD : true ; false = comme avant (glissade libre).
	RagdollCap = true,
	-- La même chose allumée dans le jeu DEV (et TEST) seulement (Config/ProductIds.IsDev).
	RagdollCapDev = true,
	-- a519 (L-448, Clément 26/11, repasse animation point 12) : coups plus secs et course portée calée, sur le joueur local
	-- (Shared/Anim/StrikeFeel, valeurs Config/AnimFeel) : fondu court au lancement des coups (animations au marqueur Impact),
	-- arrêt sur image de la seule piste du coup à son marqueur Impact, CarryRun jouée à la vitesse au sol. Les animations de
	-- Clément ne sont pas retouchées. Interrupteur PROD (partout) : true ; false = fondu de 0,1 s, aucun arrêt au
	-- marqueur Impact, CarryRun à sa vitesse d'origine, comme avant.
	StrikeFeel = true,
	-- a519 : la même chose allumée dans le jeu DEV seulement (Config/ProductIds.IsDev), comme les autres nouveautés.
	StrikeFeelDev = true,
	-- a538 (L-505, Clément 27/11) : coups variés, une série de Hit_* par arme (Config/Tools.HitAnimations), tirée au hasard
	-- à chaque frappe de vitrine, jamais le même deux fois de suite (HitController, lu à chaque coup ; StrikeFeel et son au
	-- marqueur Impact comme avant). Interrupteur PROD (partout) : true ; false = HitWindow ou HitWindowHeavy.
	HitVariants = true,
	-- a538 : la même chose allumée dans le jeu DEV seulement (Config/ProductIds.IsDev).
	HitVariantsDev = true,
	-- L-562 (suite de L-510 ; Clément 29/11 : « mettez-les sur l'épaule plutôt que de les laisser là brimbalant ») : outil
	-- ou petit objet en main, hors coups : ToolIdle_<Famille> (Config/Tools.Idle, BatIdle, HeldItemIdle) jouée par le script
	-- Animate de Roblox à la place de sa pose toolnone (AnimationController, Shared/Anim/ToolIdle) ; les coups passent
	-- par-dessus et la tenue revient après. Interrupteur PROD (partout) : true ; false = toolnone, comme avant.
	ToolIdle = true,
	-- L-562 : la même chose allumée dans le jeu DEV seulement (Config/ProductIds.IsDev).
	ToolIdleDev = true,
	-- L-698 (Clément 10/12) : la rame, la machette et la massue tiki ont leur propre tenue sur l'épaule (ToolIdle_ShipOar,
	-- ToolIdle_Machete, ToolIdle_TikiClub). Sans effet si ToolIdle est coupé. PROD : true ; false, ou animation pas
	-- encore posée = la famille d'avant (Config/Tools.IdleFallback).
	ToolIdleOwnPoses = true,
	ToolIdleOwnPosesDev = true,
	-- L-562 (Clément 29/11) : Hit_Fists_Kick anime les jambes ; quand le perso bouge (Humanoid.MoveDirection.Magnitude au-
	-- dessus de Config/AnimFeel.MovingKick.MoveThreshold), le coup tiré est Hit_Fists_Jab ou Hit_Fists_Hook à sa place
	-- (Shared/Anim/HitVariants.forMotion, HitController). Seulement avec les coups variés. PROD : true ; false = le
	-- coup de pied aussi en courant, comme avant.
	MovingKickSwap = true,
	-- L-562 : la même chose allumée dans le jeu DEV seulement (Config/ProductIds.IsDev).
	MovingKickSwapDev = true,
	-- 01/12 (L-578, L-579, L-581, Clément : 21 armes au lieu de 7) : les 12 armes intermédiaires de Config/Tools (New) dans
	-- la boutique d'armes. Éteint : les 7 armes d'avant. Allumé en PROD (true fait foi).
	WeaponsV2 = true,
	-- La même chose allumée dans le jeu DEV et TEST seulement (Config/GameEnv.IsDevLike).
	WeaponsV2Dev = true,
	-- Règle de Cantin (29/11) : une fois la capture confirmée par le serveur (vigile de jour ou de nuit, policier, conducteur :
	-- GuardService.IsStunned, posé dans la même image que la capture et tenu jusqu'à la fin de l'étourdissement), les coups
	-- HitWindow suivants ne font plus de dégâts (vitrines, portes de boutique, cibles d'événement : refus de WindowService à
	-- la réception, lu à chaque coup). Interrupteur PROD (partout) : true ; false = un joueur attrapé frappe
	-- encore, comme avant.
	NoHitWhenCaught = true,
	-- La même chose allumée dans le jeu DEV (et TEST) seulement (Config/ProductIds.IsDev).
	NoHitWhenCaughtDev = true,
	-- Règle de Cantin (06/12) : une vitrine à la fois. Dès son premier coup compté sur la vitrine d'un magasin PNJ, un
	-- joueur ne fait plus aucun dégât à la vitrine d'un AUTRE magasin PNJ (refus de WindowService, lu à chaque coup, avec
	-- un message et le temps restant) tant que la première n'est pas cassée et que Balance.Window.OneAtATimeDuration (20) s
	-- ne sont pas passées depuis son dernier coup compté sur elle. Cassée : la règle « un seul braquage à la fois »
	-- (StoreHeistService, Balance.Heist.OneAtATimeMessage) prend le relais, inchangée. Portes des boutiques des joueurs,
	-- camion et fourgon : pas concernés. Interrupteur PROD (partout) : true ; false = comme avant.
	OneWindowAtATime = true,
	-- La même chose allumée dans le jeu DEV (et TEST) seulement (Config/ProductIds.IsDev).
	OneWindowAtATimeDev = true,
	-- a520 (L-410, Clément 25/11 : « skip le temps en cliquant sur E ») : E sur son objet posé encore sous antivol ouvre
	-- la fenêtre d'achat d'Open Now (palier choisi par le serveur selon l'attente de CET objet, qui reçoit le temps
	-- payé) au lieu de ne rien proposer (UnboxController, UnboxService.OfferSkip, MonetizationService). Seulement avec la
	-- boutique Robux allumée (Features.RobuxShop). Interrupteur PROD (partout) : true ; false = « Take »
	-- caché tant que l'antivol tourne, comme avant. Lu au moment de l'appui, client et serveur
	-- (Monetization.OpenNowOnLocked) : pourrait entrer dans Config/LiveFeatures.Hot (pas fait).
	OpenNowOnLocked = true,
	-- a520 : la même chose allumée dans le jeu DEV (et TEST) seulement (Config/ProductIds.IsDev).
	OpenNowOnLockedDev = true,
	-- Cantin, 11/12 : plus de carte « Open Now » dans la boutique Robux (onglet Boosts) ; Open Now ne se propose plus que sur
	-- l'objet verrouillé (E pendant l'antivol, OpenNowOnLocked), même produit, mêmes paliers, reçus livrés. Lu à l'ouverture de
	-- la boutique (Monetization.OpenNowShopHidden). false = carte montrée, comme avant. Allumé en PROD (true fait foi).
	OpenNowShopHidden = true,
	OpenNowShopHiddenDev = true, -- la même chose dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev)
	-- a457 (L-335 point 2, Clément 24/11) : l'annonce des caisses rares part au lever du jour (fin de la nuit), une seule
	-- phrase « A LEGENDARY box is in Zone 6! » (Config/Announce.DawnBoxText, la plus rare encore sur un rayon), plus quand
	-- les colis apparaissent la nuit ; l'annonce de jour (Mythique et plus) prend la même phrase. Interrupteur PROD (partout) : true ; false = annonce de nuit groupée, comme avant.
	DawnBoxAnnounce = true,
	-- a457 : la même chose allumée dans le jeu DEV seulement (Config/ProductIds.IsDev), comme les autres nouveautés.
	DawnBoxAnnounceDev = true,
	-- a457 (L-335 point 3, Clément 24/11) : les panneaux BB_ShopInfo des boutiques des autres s'allument dès que le joueur
	-- local est dans une zone `SafeZone` (Shared/SafeZone), et plus seulement à PvP.ScoutDistance de la boutique
	-- (PvPController) ; dans le couloir, la règle d'avant. Interrupteur PROD (partout) : true ;
	-- false = panneau à PvP.ScoutDistance seulement, comme avant.
	ShopInfoSafeZone = true,
	-- a457 : la même chose allumée dans le jeu DEV seulement (Config/ProductIds.IsDev).
	ShopInfoSafeZoneDev = true,
	-- a522 (L-455, Clément 26/11) : un objet ramené en zone safe fait entendre aux autres joueurs le son de victoire du
	-- serveur Heist_ServerWin, en 3D à l'endroit où le porteur passe la ligne safe (Config/Announce.ServerWin : au plus un
	-- toutes les 2 s ; CelebrationService, ServerWinController). Interrupteur PROD (partout) : true ; false = comme avant (seul le porteur entend Heist_Escape).
	ServerWinSound = true,
	-- a522 : la même chose allumée dans le jeu DEV seulement (Config/ProductIds.IsDev).
	ServerWinSoundDev = true,
	-- a469 (Cantin, 25/11) : le revenu de l'objet tenu en main (BB_HeldIncome, « $300/s ») vu par tous les joueurs, pas
	-- seulement le porteur (Config/HeldItem.IncomeForAll : HeldItemService pose le $/s sur le Tool, HeldIncomeController
	-- le montre au-dessus de l'objet de chacun). Interrupteur PROD (partout) : true ; false = le porteur seul voit son revenu, comme avant.
	HeldIncomeAll = true,
	-- a469 : la même chose allumée dans le jeu DEV seulement (Config/ProductIds.IsDev), comme les autres nouveautés.
	HeldIncomeAllDev = true,
	-- L-755 point 3b (Clément 11/12, validé par Cantin) : le poids de l'objet porté (« 12.5 kg ») s'affiche sur son étiquette
	-- BB_Carry même quand Clément n'a pas livré l'élément Weight (repli construit par le code, Carry/WeightLabel). Interrupteur PROD (partout) : true ; false = comme avant.
	CarryWeightLabel = true,
	-- L-755 : la même chose allumée dans le jeu DEV seulement (Config/ProductIds.IsDev).
	CarryWeightLabelDev = true,
	-- a531 (L-500, Cantin 28/11) : objet de l'inventaire tenu en main redressé (Config/HeldItem.Pitch et Roll : il tourne
	-- sur lui-même, à la même place devant la main, pour rester droit malgré la pose « outil en main » de Roblox ;
	-- HeldItemService.gripOf). Les outils TOOL_* ne changent pas. Interrupteur PROD (partout) : true ; false = Tool.Grip exactement comme avant (objet penché avec la main).
	HeldItemLevel = true,
	-- a531 : la même chose allumée dans le jeu DEV seulement (Config/ProductIds.IsDev).
	HeldItemLevelDev = true,
	-- Cantin 28/11 (objets tenus qui flottent devant la main : glace arc-en-ciel, axolotl) : la main prend un petit objet
	-- de l'inventaire par le bas (Config/HeldItem.GripHeight et GripDepth) au lieu de le poser devant elle (Forward), et
	-- la boîte de l'objet ignore ses pièces invisibles (Transparency = 1) ; HeldItemService.measure et gripOf. Gros objets,
	-- outils TOOL_* et armes inchangés. Interrupteur PROD (partout) : true ;
	-- false = Tool.Grip et poignée exactement comme avant.
	HeldItemHandGrip = true,
	-- La même chose allumée dans le jeu DEV seulement (Config/ProductIds.IsDev).
	HeldItemHandGripDev = true,
	-- a524 (L-447, Clément 26/11, repasse point 11) : les billets d'un gain ponctuel (récompense, prime de l'index) et
	-- des gains hors ligne réclamés s'écartent d'abord (Config/HeistFeel.BillFly.SpreadTime, Quad Out) puis volent au
	-- compteur ; à l'arrivée du premier, CashRow.CashIcon rebondit (BillFly.IconPop) avec le sursaut du nombre
	-- (GainController.billFly). Interrupteur PROD (partout) : true ;
	-- false = billets qui volent tout de suite, sans rebond de l'icône, gains hors ligne sans billets, comme avant.
	GainFlyToCounter = true,
	-- a524 : la même chose allumée dans le jeu DEV seulement (Config/ProductIds.IsDev), comme les autres nouveautés.
	GainFlyToCounterDev = true,
	-- a524 (L-466, Clément 26/11) : objet posé sur un présentoir chez le joueur local (GainController.incomeFly) : l'objet
	-- blanc puis ses couleurs (Highlight), « +$X/s » tenu plus longtemps au-dessus de lui, étoiles FX_DisplayPlace de
	-- Clément, puis UI_HUD Income qui saute à l'arrivée (Config/Displayed.PlaceMoment). Interrupteur PROD (partout) : true ; false = « +$X/s » qui vole après 0,35 s, comme avant.
	DisplayPlaceMoment = true,
	-- a524 : la même chose allumée dans le jeu DEV seulement (Config/ProductIds.IsDev), comme les autres nouveautés.
	DisplayPlaceMomentDev = true,
	-- a517 (demande de Cantin, 27/11) : étiquette « ZONE N » sur un colis d'une zone plus haute que celle de l'endroit
	-- (rayon d'événement du camion ou du fourgon) ou, pour un colis offert hors du couloir (roue, cadeaux de temps de jeu),
	-- que la meilleure zone du joueur (Shared/BoxZoneTag : attribut BoxZone du colis, élément ZoneTag de BB_Box et de
	-- BB_UnboxOdds, repli du code sans lui). Interrupteur PROD (partout) : true ; false = aucune étiquette.
	BoxZoneTag = true,
	-- a517 : la même chose allumée dans le jeu DEV (et TEST) seulement (Config/ProductIds.IsDev).
	BoxZoneTagDev = true, -- a530 (Cantin, 28/11) : rallumé, l'objet est tiré dans la zone de l'étiquette
	-- L-758 (BOX-001, Cantin 11/12) : colis propres à chaque zone : BOX_Z<n>_<Rareté> pris en premier (sur le rayon et à
	-- l'ouverture), sinon BOX_<Rareté> (Shared/BoxModel). Interrupteur PROD (partout) : true ; false = BOX_<Rareté> comme avant.
	BoxPerZone = true,
	-- L-758 : la même chose allumée dans le jeu DEV (et TEST) seulement (Config/ProductIds.IsDev).
	BoxPerZoneDev = true,
	-- a527 (Cantin, 28/11, pour une vidéo) : commande d'admin ForceNextUnbox (Config/Admin, AdminService) : l'admin choisit
	-- l'objet, le poids et la mutation de SON prochain colis de rayon (StoreHeistService.SetAdminContentOverride, avant
	-- l'accroche du tuto) ; toute l'ouverture normale se joue. Interrupteur PROD (partout) : false ; false = commande refusée.
	AdminForceUnbox = false,
	-- a527 : la même chose allumée dans le jeu DEV (et TEST) seulement (Config/ProductIds.IsDev). Rallumé le 17/12 (mission
	-- de Cantin « tests prioritaires » : préparer les ouvertures rares avec l'existant, admins seulement).
	AdminForceUnboxDev = true,
	-- Cantin (10/12, avant la sortie V1) : panneau admin sûr en PROD (Config/Admin.ProdSafety, AdminService,
	-- AdminController) : bandeau de contexte dans UI_Admin (environnement dit par le serveur, portée, cible) ; sur un
	-- serveur PROD (ou simulé : attribut AdminSimulateEnv = "PROD" de ServerScriptService), commandes de test refusées
	-- par le serveur et cachées à l'écran ; journal durable des commandes en PROD réelle (DataStore AdminLog_v1, groupé
	-- et borné). Lu à chaque commande. Interrupteur PROD (partout) : true ;
	-- false = le panneau exactement comme avant (aucun bandeau, aucun refus de plus, aucune écriture).
	AdminProdSafety = true,
	-- La même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev) : bandeau visible ; règles
	-- de la PROD seulement en simulation (DEV, TEST et Studio : rien ne change sinon).
	AdminProdSafetyDev = true,
	-- Cantin (11/12 : « il faut que le panneau admin nous permette de mettre éventuellement des événements en prod ») :
	-- les événements du monde de Config/Admin.OnlineEvents (camion, fourgon, nuit, jour) se lancent aussi hors de Studio
	-- (avant : Studio seulement), et en PROD avec AdminProdSafety (journal compris). Les cadeaux d argent restent refusés.
	-- PROD false (C2), allumé dans le jeu DEV (et TEST, LAB) par AdminWorldEventsOnlineDev.
	AdminWorldEventsOnline = true,
	AdminWorldEventsOnlineDev = true,
	-- L-539 (Clément, 28/11 : « Oui, validé ») : tapis Casino, PLOT_Treadmill_Casino, ajouté à la fin de
	-- Config/Upgrades.TreadmillVariants (MachineVariantService), avec ses rouleaux, son levier et sa lueur en course
	-- (Config/TreadmillFX.Casino, TreadmillFxController). Lu au chargement de Config/Upgrades : pris au prochain serveur.
	-- Interrupteur PROD (partout) : true ; false = la liste des 11 tapis
	-- d'avant, exactement.
	TreadmillCasino = true,
	-- L-539 : la même chose allumée dans le jeu DEV (et TEST) seulement (Config/ProductIds.IsDev).
	TreadmillCasinoDev = true,
	-- L-441, L-538 (Cantin 28/11, variante B) : à l'ouverture d'un colis de rayon de magasin PNJ, la luck (« ×N LUCK ») et
	-- la cote (« 1 IN N », BB_UnboxOdds puis BB_Reveal.Odds) sont AFFICHÉES à l'échelle de la zone (Z1 1–100 … Z6 10B–1T ;
	-- cotes Z1 2–50 … Z6 5B–500B ; Config/ShelfOpen.ZoneDisplay, Shared/ZoneLuckScale) : purement visuel, le tirage ne
	-- change pas. Le serveur envoie la zone (RevealStarted.scaleZone, StoreHeistService.startReveal ; colis de la roue
	-- avec WheelStoreReveal, plus bas) ; caisse
	-- exclusive, roue, cadeaux et socle de l'objet le plus rare gardent les vraies valeurs. Interrupteur PROD (partout) : true ; false = l'affichage d'avant, exactement.
	ZoneLuckScale = true,
	-- La même chose allumée dans le jeu DEV seulement (Config/ProductIds.IsDev), comme les autres nouveautés.
	ZoneLuckScaleDev = true,
	-- L-546 (Clément, 28/11 : « Antivol c'est top ») : sur un objet sous antivol posé au sol, le badge de magasin
	-- ReplicatedStorage/Assets/FX/FX_AntiTheft/Tag à la place des chaînes (Unbox/AntiTheftChains : pose, clignotement de
	-- Light d'après UnlockAt, saut de 0,65 s à « UNLOCKED! »). Interrupteur PROD (partout) : true ; false, ou Tag absent du kit = les chaînes et le cadenas d'avant, exactement.
	AntiTheftTag = true,
	-- L-546 : la même chose allumée dans le jeu DEV (et TEST) seulement (Config/ProductIds.IsDev).
	AntiTheftTagDev = true,
	-- L-550 (Clément, 29/11 : « on ne voit que nos panneaux d'amélioration, pas les autres ») : UpgradeController ne pose
	-- les panneaux UpgradeSign que sur la parcelle du joueur local (OwnerUserId) ; aucun sur les parcelles des autres ni
	-- les libres (l'achat reste réservé au propriétaire côté serveur, inchangé). Interrupteur PROD (partout) : true ; false = les panneaux de toutes les parcelles occupées, comme avant.
	OwnSignsOnly = true,
	-- L-550 : la même chose allumée dans le jeu DEV (et TEST) seulement (Config/ProductIds.IsDev).
	OwnSignsOnlyDev = true,
	-- L-607 (relance de L-411, Clément 03/12 : « le panneau d'amélioration doit être à l'endroit de l'amélioration ») :
	-- UpgradeController pose le panneau des présentoirs sur le DisplayUpgradePoint du prochain présentoir verrouillé
	-- (attribut ForSlot, sinon le plus proche) quand ce présentoir est dans la boutique actuelle (devant StageDepth) ; le
	-- point du fond (StageUpgradePoint_n) seulement quand il est derrière le fond. Interrupteur PROD (partout) : true ; false = StageUpgradePoint_n d'abord, comme avant.
	SignAtUpgrade = true,
	-- L-607 : la même chose allumée dans le jeu DEV (et TEST) seulement (Config/ProductIds.IsDev).
	SignAtUpgradeDev = true,
	-- L-607 (Clément 18/12, DEV v2791) : à l'achat de l'étage (ShopFloor.IsFloorStep), UpgradeController pose le panneau des
	-- présentoirs et l'invite de repli sur StageUpgradePoint (PlotFloor, près de la future échelle) au lieu du 8e présentoir du bas
	-- déjà occupé ; point absent : comme avant. Interrupteur PROD (partout) : true ; false = panneau au 8e présentoir, comme avant.
	UpgradeSignFloorStep = true,
	-- L-607 : la même chose allumée dans le jeu DEV (et TEST) seulement (Config/ProductIds.IsDev).
	UpgradeSignFloorStepDev = true,
	-- L-548 (Clément, 28/11) : caisse exclusive du hub (ENV_Hub_ExclusiveShowcase, ExclusiveShowcaseController) : billboard
	-- BB_ExclusiveShowcase (prix du lot de 3 et chances de Config/Monetization.Crate), achat du lot de 3 en marchant sur
	-- PromptPart (même fenêtre d'achat et même reçu que la boutique Robux), ExclusiveCrate qui tourne et flotte (client).
	-- Interrupteur PROD (partout) : true ; false = la caisse posée par Clément,
	-- immobile, sans billboard ni achat, exactement comme avant.
	ExclusiveShowcase = true,
	-- L-548 : la même chose allumée dans le jeu DEV (et TEST) seulement (Config/ProductIds.IsDev).
	ExclusiveShowcaseDev = true,
	-- L-549 (Clément, 28/11) : UI_Rewards, DailyPage : le vrai gain dans DayN.RewardName (jour d'argent : montant calculé par
	-- RewardService, attribut RewardDayCash<N> ; boost : « ×2 Cash 15m » ; une boîte garde son nom) et StreakLine
	-- (« Day 7 in N days! », cachée le jour 7). Interrupteur PROD (partout) : true ;
	-- false = aucun attribut RewardDayCash, textes et StreakLine de Clément, exactement comme avant.
	RewardsRealGain = true,
	-- L-549 : la même chose allumée dans le jeu DEV (et TEST) seulement (Config/ProductIds.IsDev).
	RewardsRealGainDev = true,
	-- 29/11 (Cantin : Grab part au Triggered, avant la réponse du serveur) : prise d'un objet du rayon refusée par le
	-- serveur (pas d'attribut Carrying après l'attente de HeistController, ≈ 0,35 s + l'aller-retour réseau, 1,2 s au
	-- plus) : le geste Grab s'arrête en fondu court (HeistController) ; aucune boucle de portage ni colis en main, comme
	-- avant. Interrupteur PROD (partout) : true ; false = Grab joue jusqu'au bout.
	GrabRefusedStop = true,
	-- La même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	GrabRefusedStopDev = true,
	-- Cantin 29/11 (« la luck manque sur le colis de la roue ») : l'ouverture du colis gagné à la roue (BOX, RARE BOX ;
	-- WheelService, MonetizationService.StartWheelReveal) montre le compteur « ×N LUCK » comme un colis de rayon (base = ×1 :
	-- 01/12, son contenu est tiré à chances fixes, la luck achetée n'y joue pas ; gains des coups visuels : UnboxLuckClimb,
	-- UnboxHitLuck) et, avec
	-- ZoneLuckScale, luck et cote « 1 IN N » à l'échelle de la zone de l'objet tiré (RevealStarted.scaleZone). Purement
	-- visuel : le tirage du lot et celui de l'objet ne changent pas ; l'écran des chances de la roue (WheelController,
	-- Config/Wheel.LuckyWeights) garde les vraies probabilités. Interrupteur PROD (partout) : true ; false = l'ouverture d'avant, sans luck ni échelle, exactement.
	WheelStoreReveal = true,
	-- La même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	WheelStoreRevealDev = true,
	-- 01/12 (Cantin : « les colis [offerts], ça soit exactement comme dans la zone où est le colis ») : l'ouverture d'un colis
	-- de zone offert (récompenses du jour, de la semaine et du temps de jeu, RewardService) montre le compteur « ×N LUCK » et
	-- la cote « 1 IN N » à l'échelle de la zone du colis (celle de son tirage, Shared/ZoneLuckScale), comme un colis de rayon
	-- de cette zone ; luck de départ ×1 (contenu à chances fixes, la luck achetée n'y joue pas), comme le colis de la roue.
	-- Purement visuel. Éteint : l'ouverture d'avant, sans échelle. Allumé en PROD (true fait foi).
	GiftStoreReveal = true,
	-- La même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	GiftStoreRevealDev = true,
	-- L-568 (Cantin 02/12, validé en DEV) : la carte de révélation BB_Reveal (RevealController, Controllers/Reveal/Card,
	-- Config/Reveal.Card) : lignes montrées une par une selon RevealOrder (fondu et petit pop ; animations réduites : d'un
	-- coup), NEW! seulement à la première obtention (Index de l'ouvreur), HUD caché chez l'ouvreur au moment fort à partir
	-- de Rare (jamais pendant une poursuite), carte posée sur le haut de l'objet. Purement visuel, client seul. Allumé en PROD (true fait foi) ; false = la carte d'avant, exactement.
	RevealCardV2 = true,
	-- La même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	RevealCardV2Dev = true,
	-- L-545 (Clément, 28/11 : « Seul l'argent part ») : à la renaissance, le joueur ne perd que son argent (Cash) ; il
	-- garde objets, colis, présentoirs, Speed, améliorations, outils, auras, trails et gains hors ligne. Coût, objet
	-- demandé (toujours remis), bonus permanent et compteur inchangés (RebirthService ;
	-- RebirthController laisse alors la ligne KeepList.Row1 de Clément). Avec la table 2 de l'économie, la renaissance
	-- reste coupée tant que RebirthBT est false. Éteint en PROD (décision C2) ; false = la renaissance d'avant (3 objets
	-- gardés, le reste remis à zéro), exactement.
	RebirthKeepAll = false,
	-- L-545 : la même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	RebirthKeepAllDev = false,
	-- Cantin (08/12) : à la renaissance tout le solde d'argent part (RebirthService, SpendCash(data.Cash)), pas seulement le
	-- prix. L'écran UI_Rebirth le dit avant le 2e appui (« All your cash will be reset ($X) », X = le solde réel) et dit ce
	-- qui est gardé selon la règle active (RebirthKeepAll ou non), dans Hint (RebirthController). Éteint en PROD (décision
	-- C2) ; false = l'écran d'avant, exactement.
	RebirthCashWarning = false,
	-- La même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	RebirthCashWarningDev = false,
	-- L-547 (Clément, 28/11) : entraînement en paliers ×2 → ×4 → ×8 → ×16 → ×32 → ×64 (Config/Monetization.TrainingTiers :
	-- ×2 Speed (DoubleSpeed) est la 1re marche, DoubleTraining le ×4, les gamepasses TrainingTier8 à TrainingTier64 la
	-- suite ; le plus haut palier possédé compte seul, rien ne se multiplie entre les marches, Monetization.TrainingMultiplier).
	-- Boutique Robux : une seule carte, celle du palier suivant, « Owned » au dernier (RobuxShopController).
	-- L-644 (Clément, 07/12 : « il n'y a plus de training, c'est seulement speed ») : tout ce que le joueur voit dit Speed
	-- (« ×N Speed », « ×N speed on the treadmill », vue des paliers, événement SPEED WEEKEND de Config/LiveEvents) ; le
	-- bouton x2 SPEED du HUD se cache quand un palier plus haut est possédé (il n'apporterait rien, HudMenuController).
	-- Clés, Ids, attributs Pass<Clé> et noms du contrat inchangés. Allumé en PROD (true fait foi) ; false = les cartes, les
	-- noms et l'effet d'avant (×2 Training et ×2 Speed qui se multiplient, ou le plus fort des deux avec TrainingX4).
	-- L-644 : TrainingTiersNoX2 (L-634, ×2 Speed hors de l'échelle) est retiré avec son effet (mauvaise lecture de L-634).
	TrainingTiers = true,
	-- L-547 : la même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	TrainingTiersDev = true,
	-- L-617 (Cantin, 05/12) : avec TrainingTiers, la carte de l'échelle dans la boutique Robux écrit « ×A → ×B speed on
	-- the treadmill » (L-644 ; avant : « Treadmill gains: ×A → ×B ») (gain actuel → gain du palier de la carte ; « ×64
	-- speed on the treadmill » au dernier possédé) et porte un bouton
	-- « View all tiers » (TiersButton de Clément, sinon un bouton gris du code) qui ouvre la vue de tous les paliers
	-- (Controllers/RobuxShop/TrainingTiers, écran UI_TrainingTiers) : paliers possédés, achat direct de n'importe quel
	-- palier au-dessus du plus haut. Monetization.TrainingPicker. Éteint en PROD (décision C2) ; false = comme avant.
	TrainingTierPicker = false,
	-- L-617 : la même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	TrainingTierPickerDev = false,
	-- Clément via Cantin (11/12, jeu public) : avec TrainingTiers, pendant une séance au tapis, un bouton sous le panneau
	-- du tapis (UpgradeSign) propose le palier Speed suivant le plus haut possédé (×2, puis ×4… ×64 ; rien après ×64 ni
	-- hors du tapis), prix et achat de la vue des paliers (TreadmillTierButtonController, RobuxShopController.TiersApi).
	-- Allumé en PROD (true fait foi) ; false = comme avant (aucun bouton).
	TreadmillTierButton = true,
	-- La même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	TreadmillTierButtonDev = true,
	-- L-617 (Cantin, 05/12) : boutique Robux ouverte, une offre en vente dont le prix n'est pas (encore) lu chez Roblox
	-- écrit « Buy » dans Price, jamais le prix de la Config (RobuxShopController.refreshCard ; Monetization.PriceStrict).
	-- La vitrine (RobuxShop à false) ne change pas. Allumé en PROD (true fait foi) ; false = comme avant (prix de la Config).
	RobuxPriceStrict = true,
	-- L-617 : la même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	RobuxPriceStrictDev = true,
	-- L-583 (plan de sortie, section 6 : objets payants au hasard ; Roblox demande les chances avant l'achat) : un bouton
	-- « Chances » (ChancesButton de Clément, sinon un bouton gris du code) sur chaque offre Robux qui change ou donne
	-- quelque chose au hasard (×2, ×4, ×8 Server Luck, ×3 Luck, caisse exclusive) ouvre la vue « Détails des chances »
	-- (Controllers/RobuxShop/ChanceView, écran UI_ChanceDetails) : les vraies chances en %, maintenant → après l'achat →
	-- quand le boost tournera, toutes lues dans Shared/ChanceDetails. Monetization.ChanceView. Allumé en PROD (true fait foi) ; false = comme avant (aucun bouton ni écran).
	ChanceDetailsView = true,
	-- L-583 : la même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	ChanceDetailsViewDev = true,
	-- Cantin, 11/12 : plus de bouton « Odds » sur les offres de Luck (×3 Luck, Server Luck ×2, ×4, ×8) de la boutique Robux ;
	-- celui de la caisse exclusive reste (obligation de Roblox pour un achat au hasard). Éteint en PROD ; false = comme avant.
	-- Cantin, 13/12 (décision n° 2, audit colis P1) : coupé partout, le bouton « Odds » revient sur les offres de Luck. La
	-- règle Roblox des objets payants au hasard compte les boosts de luck : leurs chances se montrent avant l'achat, tenues
	-- à jour pendant le boost. La vue compte maintenant l'admin abuse et le méga tirage (Shared/ChanceDetails.PartsOf).
	-- true = de nouveau caché (pas dans LiveFeatures.Hot : republier).
	LuckOddsHidden = false,
	-- La même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev). Cantin, 13/12 : coupé aussi.
	LuckOddsHiddenDev = false,
	-- L-577 (Clément, 01/12) : récompenses du jour v2 (Config/Rewards.DailyV2) : J2 = le colis Épique, J7 = colis de zone NextZone (a598), J5 = une
	-- arme (Kind « Tool », V0 Sledgehammer ; déjà possédée : son prix en argent, Rewards.ToolOwnedCash). RewardService et
	-- RewardsController lisent Rewards.Daily. Allumé en PROD (true fait foi) ; false = le calendrier d'avant, exactement.
	RewardsV2 = true,
	-- L-577 : la même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	RewardsV2Dev = true,
	-- a599 (Cantin, 02/12 : « les vigiles restent parfois bloqués ») : le rideau (`Shutter`) et la porte (`Door`) de chaque
	-- magasin PNJ passent dans le groupe de collision GuardShutter (Guard/ShutterPass), qui touche tout comme « Default »
	-- sauf le groupe « Guards » : vigiles de jour, de nuit, policiers et conducteurs les traversent, rideau baissé ou non ;
	-- les joueurs restent bloqués comme avant. Revu toutes les 2 s (rallumable sans republier). Allumé en PROD (true fait foi) ; false = pièces rendues à « Default », exactement comme avant.
	GuardThroughShutter = true,
	-- a599 : la même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	GuardThroughShutterDev = true,
	-- a599 (Cantin, 02/12 : « un seul vigile qui poursuit, toujours le même ») : un seul vigile de jour par magasin PNJ en
	-- poursuite (au lieu de Balance.Guard.MaxPerStore) ; un vol, un intrus (L-118) ou un objet lié repris pendant qu'il
	-- rentre (Tired, Return) le fait repartir lui (demi-tour) au lieu d'en sortir un neuf ; occupé (poursuite, capture,
	-- garde d'un objet au sol) : personne d'autre ne sort. Seul un magasin sans aucun vigile de jour en jeu en fait sortir
	-- un (ou réveille celui de la ronde, GuardDayPatrol). Allumé en PROD (true fait foi) ; false = comme avant.
	SingleChaser = true,
	-- a599 : la même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	SingleChaserDev = true,
	-- a599 (Cantin, 02/12 : « même ressenti quand on vole chez un joueur ») : pendant le portage d'un objet volé dans une
	-- boutique (joueur ou bot, payload PlayerItem), le voleur reçoit ChaseState(true, poursuivant) comme pour un vigile
	-- (PvPChaseFeelService) : UI_Chase, MUS_Chase, sons du départ, bulle, contour rouge, HUD masqué, jauge et battements
	-- de cœur. Poursuivant montré : le garde du corps (Bodyguards) qui le poursuit, sinon l'avatar du bot volé, sinon le
	-- personnage du propriétaire volé. Aucune règle de jeu ne change. Allumé en PROD (true fait foi) ; false = comme avant.
	PvPChaseFeel = true,
	-- a599 : la même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	PvPChaseFeelDev = true,
	-- a598 (Cantin, 02/12) : aperçu du cadeau du jour (RewardService, Config/Rewards.Preview) : UNE fois par profil, un
	-- message Notify juste après le premier objet exposé, quand l'étape « exposer » du tuto est passée : le prochain cadeau
	-- du calendrier pour ce joueur et quand il est disponible (« now », après le tuto, « tomorrow »). L'écran UI_Rewards
	-- reste fermé. Profil : champ facultatif GiftPreview. Allumé en PROD (true fait foi) ; false = rien, exactement comme avant.
	GiftPreview = true,
	-- a598 : la même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	GiftPreviewDev = true,
	-- a598 (Cantin, 02/12) : événement custom RetryAfterCatch (TelemetryService) : après une capture déjà comptée
	-- (GuardCatch), le premier coup accepté par le serveur sur une vitrine de magasin PNJ (WindowService.OnHit), une seule
	-- fois par capture. Mesure seulement. Allumé en PROD (true fait foi) ; false = rien envoyé, exactement comme avant.
	RetryAfterCatch = true,
	-- a598 : la même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	RetryAfterCatchDev = true,
	-- a598 (Cantin, 02/12) : événement custom HeistSecured (RewardService) : un objet volé dans un magasin PNJ rangé sous
	-- antivol à l'entrée de la zone safe (UnboxService.OnItemStowed), avec le jour depuis la première visite, la zone et le
	-- cadeau du jour réclamé ou non dans cette session. Profil : champ facultatif FirstSeenAt. Mesure seulement. Allumé en PROD (true fait foi) ; false = rien envoyé ni écrit, exactement comme avant.
	HeistSecuredEvent = true,
	-- a598 : la même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	HeistSecuredEventDev = true,
	-- a598 (Cantin, 02/12) : zone de référence des cadeaux de RewardService (J2, J4, J7, paliers de 15 et 60 min, coffre de
	-- la semaine) = la zone la plus haute d'où le joueur a lui-même rapporté un objet de magasin PNJ (champ BestHeistZone,
	-- noté par UnboxService au rangement sous antivol ; aucun braquage : zone 1), au lieu de la plus haute zone des objets
	-- possédés. Profil sans le champ : initialisé une fois au chargement (objets AntiTheft, sinon ZonesReached, sinon zone
	-- 1 ; transition validée par Cantin le 02/12). Avec RewardsV2, J7 = colis de zone NextZone. Allumé en PROD (true fait foi) ; false =
	-- rien d'écrit, l'ancienne référence pour tous, exactement comme avant.
	HeistZoneReference = true,
	-- a598 : la même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	HeistZoneReferenceDev = true,
	-- L-738 (Clément, réponse à L-733, validée par Cantin le 10/12 au soir) : « Jour 2 mettre une boîte de zone 3, Jour 7
	-- mettre une boîte légendaire qui donne un item légendaire de n'importe quelle zone. » Récompenses du jour
	-- (Config/Rewards.DailyJ2J7, par-dessus le calendrier en service, v1 ou v2) : J2 = un colis de la zone 3 aux chances
	-- des rayons de la zone 3 (règle Rewards.ZoneBox.Zone3) ; J7 = un objet Légendaire, zone tirée au hasard (chaque zone à
	-- chance égale) parmi celles qui ont un Légendaire tirable au catalogue (règle LegendaryAnyZone, RewardService). Les
	-- deux s'ouvrent avec la scène des colis offerts. Les autres jours ne changent pas. Lu au chargement de Config/Rewards
	-- (comme RewardsV2). Allumé en PROD (true fait foi) ; false = J2 et J7 d'avant, exactement.
	DailyJ2J7 = true,
	-- L-738 : la même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	DailyJ2J7Dev = true,
	-- L-732 / L-741 (Cantin, 11/12 : les 7 cases de la page Playtime) : sept paliers de temps de jeu au lieu de quatre
	-- (Config/Rewards.PlaytimeV2 : 1 min 2 min de revenus, 10 min 5 min de revenus, 15 min colis de la meilleure zone, 20 min boost ×2 argent 10 min, 30 min 25 min de revenus, 45 min colis Rare de la zone de référence ou, sinon, de la première zone qui a des Rares (RareBestZone), 60 min colis Épique de la même façon (EpicBestZone)). Rewards.Playtime prend PlaytimeV2 au chargement. Un palier déjà réclamé aujourd'hui garde sa
	-- clé (les minutes) : rien n'est donné deux fois, aucun palier n'est perdu. Allumé en PROD (true fait foi) ; false = les 4
	-- paliers d'avant (5, 15, 30, 60), exactement.
	Playtime7 = true,
	-- L-732 : la même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	Playtime7Dev = true,
	-- L-608 (Clément, 03/12 : « une zone en cercle autour du treadmill […] pour sortir, il faut sauter ») : zone de montée
	-- du tapis = un cercle de Training.Treadmill.LockRadius studs autour du centre de sa bande, entré par n'importe quel
	-- côté (Shared/TrainingZone) ; au tapis, flèches, ZQSD/WASD et joystick ne font plus descendre (le joueur reste figé
	-- sur la bande) ; seul un saut fait descendre (TrainingController). Lu à chaque contrôle (Shared/LiveFeatures), mêmes
	-- calculs au serveur et au client. Allumé en PROD (true fait foi) ; false = la zone rectangulaire et la descente au
	-- premier mouvement d'avant (a115, a180, a310, a454), exactement comme avant.
	TreadmillLock = true,
	-- L-608 : la même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	TreadmillLockDev = true,
	-- L-602 (Clément 03/12) : le vigile de ronde (GuardDayPatrol) passe en alerte quand un joueur entre dans son magasin :
	-- lampe allumée, jauge « ? » au-dessus de lui (BB_GuardAlert, sinon BB_Witness) qui monte tant qu'un joueur est dans
	-- le cône de sa lampe et qu'il le voit ; pleine, « ! » et poursuite d'intrus (ChaseIntruder) ; « ! » aussi pendant toute
	-- poursuite d'un vigile de jour. Discrétion (Clément, 05/12) : un objet pris hors de sa vue ne le fait plus partir ;
	-- il part dès qu'il voit le porteur dans le magasin (sans attendre la jauge) ; sorti sans être vu, personne. Guard/DayAlert,
	-- Config/Guards.Alert. Allumé en PROD (true fait foi) ; false = ni lampe, ni jauge, ni « ! », exactement comme avant.
	GuardAlert = true,
	-- L-602 : la même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	GuardAlertDev = true,
	-- L-616 (Cantin, 05/12, décision durable : braquage sous surveillance ; demande GuardAlert pour la jauge) : le chrono du
	-- braquage ne sert plus qu'à entrer ; à l'intérieur, on prend son temps : plus de vigile à la fin du chrono ni à la
	-- sortie les mains vides sans avoir été repéré, la vitrine ne se reconstruit pas sur un occupant ; seul le « ? » de la
	-- lampe fait partir le vigile. La lampe dit vrai (même origine, direction, portée et ouverture que la détection, cône
	-- en 3D, ombres) et on est vu tant qu'un rayon ne masque pas tout le corps (vigile de jour seulement) ; pas
	-- d'ouverture de colis sous la lampe (message) ; grâce de Guards.Stealth.CarryGrace s après la cinématique ; image
	-- assombrie pour le seul joueur entré (attribut StealthStore, StealthController). Allumé en PROD (true fait foi) ;
	-- false = comme avant.
	StoreStealth = true,
	-- L-616 : la même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	StoreStealthDev = true,
	-- L-635 (Clément 07/12, réponse C à L-618 ; accord de Cantin le 07/12) : après les Balance.Heist.Duration s du chrono,
	-- un magasin PNJ n'accepte plus de nouveau joueur, même vitrine cassée et intrus dedans (retire le point (3) de L-616 :
	-- avec un seul vigile par magasin, un joueur faible entrait derrière un joueur fort et repartait sans poursuite). Le
	-- joueur refusé est sorti devant la vitrine avec le message existant et le magasin est fermé pour lui (rideau local,
	-- attribut ClosedStores) jusqu'à la réouverture ; ceux qui sont dedans à la fin du chrono gardent leur liberté. Le
	-- reste du braquage sous surveillance (StoreStealth) ne change pas. Lu à chaque entrée (Shared/LiveFeatures,
	-- StoreHeistService.NoLateEntry). Allumé en PROD (true fait foi) ; false = l'entrée d'aujourd'hui, exactement.
	StoreNoLateEntry = true,
	-- L-635 : la même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	StoreNoLateEntryDev = true,
	-- Cantin (06/12 : « quand on a récupéré l'item après un colis, il ne faut plus que le magasin soit noir à
	-- l'intérieur ») : avec StoreStealth, dès que le joueur porte un objet (attribut Carrying de CarryService), son image
	-- assombrie revient au neutre en fondu (Guards.Stealth.Darkness.FadeOut) et ne se rassombrit pas tant qu'il porte,
	-- même s'il reste dans le magasin. Client seulement (StealthController) : l'attribut StealthStore, la détection, la
	-- poursuite, la grâce, le cône de lumière, la musique et le tuto ne changent pas. Lu à chaque changement
	-- (Shared/LiveFeatures). Allumé en PROD (true fait foi) ; false = image sombre tant qu'il est dans le magasin, comme avant.
	StealthLightOnCarry = true,
	-- La même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	StealthLightOnCarryDev = true,
	-- Cantin (10/12 : « dans la zone pirate, réduis l'assombrissement quand on rentre dans le magasin d'environ 20 % ») :
	-- l'image assombrie du joueur entré (StealthController) est multipliée par Config/Guards.Stealth.DarknessByZone[zone du
	-- magasin] (zone 2 : 0,8) ; les autres zones ne changent pas. Client seulement, lu à l'entrée (Shared/LiveFeatures).
	-- Allumé en PROD (true fait foi) ; false = même image dans toutes les zones, comme avant.
	StealthZoneDim = true,
	-- La même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	StealthZoneDimDev = true,
	-- Cantin (06/12, audit L-566) : les effets d'aura et de trail (copies des FX_Aura_* / FX_Trail_* de Clément, pièces
	-- WeldTo, aura et trail V0) ne sont plus clonés par le serveur sur le personnage (ils passaient par le réseau pour
	-- tous les joueurs, même lointains) : chaque client les construit lui-même (CosmeticFxController, Shared/CosmeticFx,
	-- même rendu), pour son perso tout de suite et pour ceux des autres à moins de Cosmetics.ClientFx.Distance studs.
	-- Le serveur garde toute la décision (possession, équipement, attributs EquippedAura / EquippedTrail,
	-- multiplicateurs). Lu une fois au démarrage (serveur : CosmeticService.Init ; client : Start), pas à chaud.
	-- Allumé en PROD (true fait foi) ; false = le serveur clone les effets, exactement comme avant.
	ClientCosmetics = true,
	-- La même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	ClientCosmeticsDev = true,
	-- L-645 (proposition de Clément, décision de Cantin du 07/12 : « ok, retirer ») : les auras sont retirées du jeu
	-- (règles et compensation : Config/AuraMerge). Plus d'aura achetable ni équipable (refus du serveur), plus d'effet
	-- d'aura visible ni de multiplicateur d'aura dans les dégâts ; boutique d'auras sur l'onglet Trails seulement (onglet
	-- Auras masqué à l'ouverture ; écran, bâtiment et enseigne inchangés) ; chaque arme de la zone z prend le
	-- multiplicateur de l'aura du kit de z et l'arme du kit coûte en plus le prix de cette aura (AdvisedDamage et PV des
	-- vitrines inchangés) ; récompense d'aura remplacée par son prix en argent ; étape 8 du tuto sautée. Sauvegarde gardée
	-- (auras possédées et équipée), sans effet. Lu au moment de l'action (Config/LiveFeatures.Hot). Allumé en PROD (true fait foi) ; false = les auras comme avant, exactement.
	AurasRemoved = true,
	-- La même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	AurasRemovedDev = true,
	-- Cantin (05/12 : « il faut que le vigile ait une vraie lampe torche lorsqu'il patrouille ») : une lampe torche en
	-- main droite des vigiles de magasin et de nuit (TOOL_Guard_Flashlight de Clément, sinon une version grise du code) ;
	-- le vigile de jour (avec GuardAlert) la garde allumée pendant toute sa ronde, plus seulement en alerte ; son
	-- faisceau et sa détection partent de la lentille (bras au repos), vers son avant. Guard/Flashlight, Config/Guards.
	-- Flashlight. Allumé en PROD (true fait foi) ; false = pas de lampe en main, lampe éteinte pendant la ronde sans
	-- personne dans le magasin, exactement comme avant.
	GuardFlashlight = true,
	-- La même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	GuardFlashlightDev = true,
	-- Cantin (05/12 : « il faut que la lumière du vigile qui patrouille soit vraiment visible, limite que ça fasse un cône
	-- de lumière […], rend l'ambiance plus sombre ») : chez chaque client, le vigile de jour en ronde, lampe allumée, a un
	-- faisceau doux (Beams) et une tache au sol en éventail qui montre la zone où sa jauge « ? » monte (même origine,
	-- portée et angle que Guard/DayAlert, coupée par les meubles), orange puis rouge quand la jauge du joueur monte ;
	-- image du joueur entré plus sombre et lampe du code plus forte. Visuel seulement, le serveur décide.
	-- GuardLightConeController, Shared/GuardLightCone, Config/Guards.LightCone. Lu à chaque pas (Shared/LiveFeatures).
	-- Allumé en PROD (true fait foi) ; false = aucun cône, image et lampe d'avant, exactement comme avant.
	GuardLightCone = true,
	-- La même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	GuardLightConeDev = true,
	-- Cantin (06/12, audit L-566) : les 7 sons ponctuels des PNJ (Catch_Impact des vigiles de jour, de nuit et des
	-- conducteurs ; appel, flash et arrivée de la police du témoin ; souffle de la batte du bot) ne sont plus créés par le
	-- serveur dans le Workspace : il relaie le remote MarkerSound aux seuls joueurs à moins de
	-- Config/AnimFeel.MarkerSoundRadius studs de la source, et MarkerSoundController joue chez eux la même copie, sur la
	-- même pièce (Npc/NearSound). Lu à chaque son (Shared/LiveFeatures). Allumé en PROD (true fait foi) ; false = sons
	-- créés par le serveur, exactement comme avant.
	ClientMarkerSounds = true,
	-- La même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	ClientMarkerSoundsDev = true,
	-- Cantin (06/12 : « le garde ne marche pas fluidement dans le magasin quand il patrouille ») : le vigile de jour en ronde
	-- passe ses points sans s'arrêter, sauf un sur Guards.PatrolSmooth.PauseEvery ; à la pause, il pivote sur place vers la
	-- vitrine puis vers le point suivant (TurnSpeed, ResumeTurn) au lieu d'un pas glissé ; tronçon barré par un rayon : un
	-- seul chemin, suivi au plus loin qu'il voit. Détection, distances, vitesses et poursuite inchangées. Guard/PatrolSmooth,
	-- lu à chaque pas de ronde (Shared/LiveFeatures). Allumé en PROD (true fait foi) ; false = la ronde d'avant, exactement.
	GuardPatrolSmooth = true,
	-- La même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	GuardPatrolSmoothDev = true,
	-- Cantin (06/12 : « reprends le déplacement des vigiles en DEV […] je veux que le vigile contourne proprement les
	-- étagères et les murs en ronde, en inspection et en poursuite ») : avant tout déplacement direct, le corps du vigile
	-- doit avoir la place de passer jusqu'au point visé (rayons sur sa largeur réelle) ; un détour garde son tronçon sûr
	-- quand le calcul tarde ou rate, sinon il s'arrête (plus jamais tout droit dans un meuble) ; revenu en vue au coin
	-- d'un rayon, ligne droite seulement si le passage reste dégagé ; marche sur place mesurée : chemin recalculé depuis
	-- sa position réelle, avec un délai entre tentatives. Ronde et retour de nuit, vigiles de nuit, conducteurs et
	-- policiers en poursuite passent par le même code. Loi de vitesse, portée de capture, zone safe et détection
	-- inchangées. Guard/Nav, Config/Guards.Nav, lu à chaque pas (Shared/LiveFeatures). Allumé en PROD (true fait foi) ;
	-- false = le déplacement d'avant, exactement (seul le relevé [GuardNav] tourne, en Studio).
	GuardNavV2 = true,
	-- La même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	GuardNavV2Dev = true,
	-- Cantin (06/12 : « dans réglages, des boutons ne fonctionnent pas ») : les 6 rangées de la maquette du 22/11 (L-432),
	-- montrées dans UI_Settings depuis le 26/11 mais jamais branchées, marchent : PERFORMANCE MODE, OTHERS' AURAS,
	-- CAMERA SHAKE, FOV EFFECTS, FLASHING LIGHTS (bascules) et HUD SIZE (choix), Config/Settings.Toggles et HudSizes ;
	-- réglages sauvegardés (arguments facultatifs de SaveSettings, champs facultatifs de Settings du profil) ; la liste
	-- ne défile plus pendant qu'on glisse un curseur au doigt. SettingsController, SettingsService, lu à chaque clic et à
	-- chaque sauvegarde (Shared/LiveFeatures). Allumé en PROD (true fait foi) ; false = l'écran d'avant, exactement (ces
	-- rangées ne font que le son de clic, rien n'est posé ni sauvegardé).
	SettingsFix = true,
	-- La même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	SettingsFixDev = true,
	-- Cantin (05/12 : « lorsque l'on choppe l'item, le vigile doit nous poursuivre ») : avec GuardAlert, l'objet sorti
	-- d'un colis d'un magasin PNJ fait partir le vigile de jour de ce magasin, vu ou pas, à la fin de la grâce de
	-- Guards.Stealth.CarryGrace s (GuardService._ChaseOnTake) ; plafonds inchangés. Allumé en PROD (true fait foi) ;
	-- false = la discrétion de L-602 (pris hors de sa vue : personne ne part), exactement comme avant.
	ChaseOnTake = true,
	-- La même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	ChaseOnTakeDev = true,
	-- Cantin (10/12 au soir : « lorsque on chope le colis et qu'on est encore dans le magasin, le vigile ne va pas encore
	-- nous choper […] C'est seulement lorsqu'on va sortir du magasin qu'il va commencer à nous courir dessus ») : avec
	-- ChaseOnTake, l'objet pris sans être vu, dans le volume Bounds de son magasin (Shared/StoreZone), ne fait partir
	-- personne tant que le porteur y reste ; le vigile part de là où il est, avec la poursuite d'aujourd'hui, au moment où
	-- le porteur en sort (porte ou vitre) avec l'objet (GuardService._ExitWatchTick). Vu dans le magasin (lampe, règles de
	-- vue actuelles) : poursuite tout de suite, comme avant. Tutoriel, vigiles de nuit, reprise au sol : inchangés. Lu à
	-- chaque prise et à chaque pas (rallumable sans republier). Allumé en PROD (true fait foi) ; false = ChaseOnTake comme
	-- avant, exactement.
	ChaseOnStoreExit = true,
	-- La même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	ChaseOnStoreExitDev = true,
	-- Cantin (05/12 : « retirer le chrono heist vu que y a plus de temps pendant un braquage, et mettre une musique
	-- tension lors du braquage ») : avec le braquage sous surveillance (StoreStealth et GuardAlert allumés), le chrono
	-- « HEIST » n'est plus montré au joueur (HeistController le garde pour lui seul : ni HUD, ni tic, ni masque) ; le
	-- chrono de police de la casse (« POLICE IN ») reste, il dit toujours vrai. Règles du serveur inchangées (entrée de
	-- Balance.Heist.Duration s, fermeture, vigiles). MUS_Heist (Config/Music) joue du 1er coup sur la vitrine jusqu'à la
	-- sortie du magasin : chrono de police, puis chrono HEIST caché (entre la casse et l'entrée), puis tant que le
	-- joueur est entré (attribut StealthStore), hors cinématique d'ouverture ; MUS_Steal, MUS_Victim et MUS_Chase passent
	-- toujours avant. Lu à chaque appel (Shared/LiveFeatures). Allumé en PROD (true fait foi) ; false = chrono HEIST
	-- affiché et musique sur le seul chrono, exactement comme avant.
	HeistNoTimer = true,
	-- La même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	HeistNoTimerDev = true,
	-- Cantin (05/12 : « on peut prendre un colis à travers une étagère ») : ouverture d'un colis et prise de l'objet
	-- sorti refusées par le serveur quand un décor solide coupe les deux lignes du joueur (HumanoidRootPart et tête) vers
	-- le colis (Shared/ShelfSight : personnages, colis, objets portés ou sortis, pièces non solides et contacts à 1,5 stud
	-- du colis ne comptent pas) ; l'invite se cache chez le joueur dans le même cas (HeistController). Rayons d'événement
	-- (coffre, camion) non concernés. Lu à chaque appel (Shared/LiveFeatures). Allumé en PROD (true fait foi) ; false = la
	-- distance seule, exactement comme avant.
	ShelfSight = true,
	-- La même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	ShelfSightDev = true,
	-- Cantin (05/12, premier aperçu du vigile intelligent ; avec GuardAlert et StoreStealth) : le vigile de ronde qui a
	-- assez aperçu un joueur (Guards.Inspect.MinFill) puis le perd derrière un rayon avant l'alerte complète va voir sa
	-- dernière position vue, tourne et balaie sa lampe vers l'allée, puis reprend sa ronde (repos Guards.Inspect.Rest) ;
	-- la casse de la vitrine le tourne vers elle sur place. Détection inchangée pendant l'inspection, aucune capture en
	-- ronde. Guard/Inspect. Allumé en PROD (true fait foi) ; false = la ronde d'avant, exactement.
	GuardInspect = true,
	-- La même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	GuardInspectDev = true,
	-- Cantin (06/12 : « parfois, je traverse le faisceau de sa lampe sans réaction visible. Vérifie si le cône que je vois
	-- à l'écran correspond à celui que le serveur utilise […] quand je frôle le bord, quand je traverse en sprint ou
	-- quand le vigile tourne » ; avec GuardAlert et StoreStealth) : le serveur voit ce que le joueur voit. Détection du
	-- vigile de ronde : le trajet du joueur entre deux contrôles est balayé (plus un seul point toutes les 0,1 s), le cône
	-- est celui que l'écran du joueur montre (pose du vigile d'il y a son retard d'affichage), avec la marge de son corps
	-- au bord (Guard/ConeMatch, Config/Guards.ConeMatch) ; cône dessiné : faisceau doux gardé dans la zone éclairée (plus
	-- à travers les rayons ni au-delà de la portée dans les coins), tache au sol coupée avec le rayon du genou aussi
	-- (GuardLightConeController). Lu à chaque contrôle (Shared/LiveFeatures). Allumé en PROD (true fait foi) ; false = un
	-- point par contrôle, pose du serveur, centre du HumanoidRootPart et dessin d'avant, exactement.
	GuardConeMatch = true,
	-- La même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	GuardConeMatchDev = true,
	-- Cantin (07/12, après avoir joué le relevé [GuardNotice] : « oui les 2 » ; avec GuardAlert) : deux écarts de la
	-- détection du vigile de ronde corrigés. 1. Bout du cône : le serveur garde Guards.ConeMatch.RangeMargin studs de
	-- plus au bout de la portée (avec GuardConeMatch : Guard/ConeMatch, point reçu et balayage du trajet), sans changer
	-- le cône dessiné ni la portée affichée : un joueur au bout de la tache dessinée n'est plus manqué pour un petit
	-- décalage de position. 2. Seuil du magasin : un joueur hors du volume Bounds mais à
	-- Guards.ConeMatch.ThresholdDepth studs au plus devant sa face côté rue (vitrine), magasin ouvert au braquage
	-- (attribut HeistOpen), est surveillé comme dans le magasin (jauge, repérage, trot, porteur vu ;
	-- Guard/DayAlert.AtSill, GuardService._AlertTick) ; rien d'autre ne le compte « entré » (chrono, StealthStore,
	-- sortie, musique, tutoriel, colis). Lu à chaque contrôle (Shared/LiveFeatures). Allumé en PROD (true fait foi) ;
	-- false = portée et volume Bounds d'avant, exactement.
	GuardConeEdgeFix = true,
	-- La même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	GuardConeEdgeFixDev = true,
	-- Cantin (06/12 : « dès que le vigile m'aperçoit dans sa lumière, il interrompt sa ronde, se tourne vers moi et commence
	-- à me suivre au petit trot pendant que le ? se remplit. Je dois sentir tout de suite qu'il m'a remarqué » ; avec
	-- GuardAlert et StoreStealth) : au premier contrôle où un joueur est vu dans la lampe, le vigile de ronde s'arrête, se
	-- tourne vers lui (Guards.Notice.TurnSpeed) puis le suit au petit trot (Guards.Notice.TrotSpeed), lampe sur lui, pendant
	-- que son « ? » monte ; le « ? » n'apparaît chez un joueur qu'à ce moment (WitnessController) ; jauge pleine : la
	-- poursuite habituelle, inchangée ; perdu de vue avant : inspection du dernier endroit vu (Guard/Inspect, contournement
	-- par Guard/Nav), puis la ronde. Guard/Notice. Tutoriel et vigiles de nuit inchangés. Allumé en PROD (true fait foi) ;
	-- false = la ronde continue pendant que le « ? » monte, exactement comme avant.
	GuardNoticeTrot = true,
	-- La même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	GuardNoticeTrotDev = true,
	-- Cantin (07/12 soir : « le vigile qui fait la ronde doit courir 2 fois plus vite quand on est repéré et doit tenir la
	-- course 2 fois plus longtemps ; […] tu te fais courser jusqu'à ce que tu sortes de 2× la zone du cône, en prenant
	-- toujours en compte que si tu es derrière une ligne de vue, ça coupe », puis « mets un temps de 1,5 s quand tu es caché
	-- avant qu'il s'enlève du mode poursuite, pareil quand tu sors de 70 studs de portée » ; avec GuardNoticeTrot) : le trot
	-- passe à Guards.Notice.Trot2xSpeed ; le joueur repéré reste suivi hors du cône tant qu'il est dans la zone de suivi
	-- (Trot2xRange studs, demi-angle Trot2xAngle depuis la lampe), dans le magasin ou sur son seuil, et en ligne de vue (les
	-- rayons de la détection) ; il n'est lâché (inspection du dernier endroit vu) qu'après Trot2xLoseTime s continues caché
	-- ou hors de cette zone. Le repérage, la jauge (cône d'origine), la poursuite au « ! », le tutoriel et les vigiles de
	-- nuit ne changent pas. Guard/Notice (Follow), lu à chaque contrôle (Shared/LiveFeatures). Allumé en PROD (true fait foi) ; false = le trot du 06/12 (TrotSpeed, cône seul, LoseTime), exactement.
	GuardNoticeTrot2x = true,
	-- La même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	GuardNoticeTrot2xDev = true,
	-- Cantin (08/12 : « quand je me fais repérer et que tout de suite après je me cache derrière une étagère, il arrête de
	-- me suivre. Il faudrait qu'il me suive encore un petit peu, et qu'au bout d'un moment il arrête si vraiment il ne me
	-- trouve plus […] Il faudrait qu'il coure jusqu'à me voir finalement » ; avec GuardNoticeTrot) : le vigile de ronde
	-- qui a repéré un joueur et le perd de vue Guards.Search.LoseTime s court (à la vitesse de son trot, ou de sa course
	-- avec GuardStoreCatch) jusqu'au dernier endroit où il l'a vu, une seule destination (contournement par Guard/Nav) ;
	-- revu en route ou sur place : il reprend aussitôt, sans s'arrêter pour se tourner ; sinon, arrivé, il cherche sur
	-- place (Guard/Inspect, balayage de la lampe) et abandonne après Guards.Search.GiveUpTime s sans le voir, puis
	-- reprend sa ronde. Guard/StoreRun, Guard/Notice, Guard/Inspect. Lu à chaque contrôle et à chaque pas
	-- (Shared/LiveFeatures). Allumé en PROD (true fait foi) ; false = la recherche d'avant (perdu après LoseTime ou
	-- Trot2xLoseTime, inspection à la marche, StandOff studs avant le coin), exactement.
	GuardLostSearch = true,
	-- La même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	GuardLostSearchDev = true,
	-- Cantin (08/12 : « dans le magasin, s'il nous voit et qu'on n'est pas loin, il attend. Il doit courir direct et
	-- essayer de nous choper. S'il t'attrape, ça te fait sortir du magasin, comme s'il t'attrapait avec l'objet, le même
	-- concept » ; avec GuardNoticeTrot) : au moment où le vigile de ronde partait au trot vers un joueur repéré qui ne
	-- porte pas d'objet, il court droit sur lui à sa vitesse de poursuite (Guard/StoreRun.Speed : max(trot, base de la
	-- poursuite de sa zone, marche du joueur) + Guards.StoreCatch.ExtraSpeed), sans s'arrêter à KeepDistance studs, en
	-- contournant un meuble qui barre son corps ; le contact se juge comme en poursuite (place où le joueur voit le
	-- vigile, portée de contact de face, corps balayé à l'épaule, jamais à travers un mur) ; attrapé : la capture d'un
	-- vigile de magasin (ragdoll, étourdissement, magasin fermé pour lui et sortie, mêmes règles ensuite), sans rien à
	-- perdre ni dégâts. Pendant cette course, sa jauge pleine ne lance pas la poursuite d'intrus (ni attente de départ ni
	-- croisière). Porteur d'un objet : la poursuite d'aujourd'hui, inchangée. Guard/StoreRun, GuardService._NoticeStep.
	-- Lu à chaque pas (Shared/LiveFeatures). Allumé en PROD (true fait foi) ; false = le trot d'avant, exactement.
	GuardStoreCatch = true,
	-- La même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	GuardStoreCatchDev = true,
	-- Cantin (07/12, après sa vidéo : « je veux pouvoir comprendre trois choses en jouant : il vient de me voir, j'ai cassé
	-- sa ligne de vue mais il me cherche encore, puis il a abandonné la recherche » ; avec GuardAlert et StoreStealth) :
	-- l'état du vigile de ronde se lit, par joueur. Le serveur pose sur le vigile un état par joueur (Guard/Readable :
	-- Seen, Searching, GaveUp, Chase ; attributs de Shared/WitnessGauge.SignAttributes). Chez ce joueur
	-- (WitnessController) : vu, le « ? » sursaute et se remplit, avec un son discret (réarmé après Guards.Readable.SoundRearm
	-- s, par vigile et par joueur) ; ligne de vue cassée, le « ? » passe en contour et bat lentement pendant que le vigile
	-- va voir le dernier endroit vu ; ronde reprise, le « ? » s'efface ; « ! » inchangé. La lampe (sa lentille) vise le
	-- joueur remarqué, plus seulement le corps du vigile ; la tache au sol du cône est coupée au bord des meubles
	-- (Shared/GuardLightCone, GuardLightConeController) ; parcours « SALE puis BREAKFAST » et relevé des états et de la
	-- lumière dans [GuardNotice]. Portée, angle, jauge et vitesses inchangés. Lu à chaque contrôle et à chaque pas
	-- (Shared/LiveFeatures). Allumé en PROD (true fait foi) ; false = le « ? », la lampe et la tache d'avant, exactement.
	GuardStateReadable = true,
	-- La même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	GuardStateReadableDev = true,
	-- Cantin (09/12 : « le cône du vigile doit être rouge d'un coup dès qu'il nous a vus, sans dégradé ») : dès que la jauge « ? »
	-- du joueur est au-dessus de 0 (ou « ! »), le cône (faisceau et tache) prend AlertColor tout de suite, sans orange
	-- (GuardLightConeController.colorFor). Lu à chaque pas (Shared/LiveFeatures). Allumé en PROD (true fait foi) ; false = le dégradé d'avant.
	GuardConeInstantRed = true,
	GuardConeInstantRedDev = true,
	-- Cantin (07/12 : « pour le signal au bord de mon écran, prépare une version activable pour l'essai […] je veux essayer
	-- d'abord avec le vigile et sa lampe seuls, puis activer le signal ») : avec GuardStateReadable, un liseré au bord de
	-- l'écran du joueur tant que le serveur le voit, lui (état Seen de Guard/Readable), même si un autre joueur est dans
	-- le magasin ; créé par le code, version grise (GuardSeenEdgeController, Guards.Readable.Edge). Allumé dans le jeu DEV
	-- le 23/12 (Cantin : « tu allumes tout en dev ») ; « /feature SeenEdgeSignalDev off » le coupe tout de suite. false =
	-- rien n'est créé.
	SeenEdgeSignal = false,
	-- La même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	SeenEdgeSignalDev = true,
	-- L-605 (Clément, 03/12) : défense de la boutique. Chaque coup compté sur la porte d'un vrai joueur marque le frappeur
	-- sur cette boutique (PvP.DefenseMarkDuration s après son dernier coup, prolongé tant qu'il est dedans) : contour
	-- rouge à travers les murs chez le propriétaire (ShopMarkController), batte du propriétaire partout (usage « Intruder »)
	-- ; l'interdiction de voler la boutique après un coup du défenseur dure PvP.DefenseKickCooldown (30) s au lieu de
	-- PvP.KickRobCooldown (60) (PvPService). Éteint en PROD (décision C2) ; false = aucune marque, 60 s, comme avant.
	ShopDefenseMark = false,
	-- L-605 : la même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	ShopDefenseMarkDev = false,
	-- L-606 (Clément, 03/12 : « la vitre est juste pareil, juste il y a un texte ») : une grille de fer tombe devant la
	-- porte d'une boutique de joueur verrouillée (verrou du propriétaire, attribut LockedUntil de la parcelle) et, chez le
	-- seul voleur interdit de cette boutique (RobCooldown_<PlotIndex>, « ROB AGAIN IN »), pendant son interdiction.
	-- Visuel local seulement (ShopLockGateController) : copie de WIN_Plot_LockGate de Clément, sinon une grille V0 en
	-- barres. Allumé en PROD (true fait foi) ; false = aucune grille, exactement comme avant (le texte seul).
	ShopLockGate = true,
	-- L-606 : la même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	ShopLockGateDev = true,
	-- Cantin, 09/12 : l'invite « Lock » (E) passe de la porte coulissante au bouton rouge PlotDoor/ShutterButton (repli sur
	-- la porte s'il manque), avec une petite étiquette « LOCK » au-dessus, vue du propriétaire seul (ShopLockController,
	-- client). Allumé en PROD (true fait foi) ; false = l'invite sur la porte, sans étiquette, exactement comme avant.
	ShopLockButton = true,
	-- Cantin, 09/12 : la même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	ShopLockButtonDev = true,
	-- Cantin, 11/12 (« il faut désactiver en prod et en V1 candidate le lock ») : tout le verrou de la boutique du joueur
	-- (SkillTree.LockOn). true = comme avant. false = aucune invite « Lock » (E) ni étiquette « LOCK » (ShopLockController),
	-- remote LockShop refusé et aucun coup ignoré sur la porte (SkillTreeService), tuile « Lock » (Curtain) cachée et pas
	-- achetable, ni promise par la renaissance 1 (un niveau acheté est gardé, sans effet), indice ProtectShop du tuto sans
	-- « Lock » (Config/Tutorial). Invite, remote et coups : lus à chaque fois ; tuile et texte du tuto : au chargement.
	-- Valeur du fichier : true.
	ShopLock = true,
	-- Cantin, 09/12 : un rideau de magasin PNJ sans aucune pièce visible (zones 2 et 3 : Part Transparency = 1) fait un mur
	-- invisible chez le voleur ; sa copie locale reçoit alors un rideau métallique V0 (StoreLockController, client, copie
	-- seulement). Allumé en PROD (true fait foi) ; false = comme avant.
	ShutterFallbackLook = true,
	-- Cantin, 09/12 : la même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	ShutterFallbackLookDev = true,
	-- L-610 (Clément, 03/12 ; apparence seulement) : barre de vie BB_GlassHealth de Clément au-dessus de la porte des
	-- boutiques de joueurs (WindowController : Bar.Fill jusqu'à FillWidth, Bar.Label « 7/40 HP », part perdue en blanc
	-- Bar.Flash puis vidée en 0,2 s avec un tremblement de 3 px, visible à 25 studs ; Config/Shatter.GlassHealth).
	-- Éteint en PROD (décision C2) ; false, ou BB_GlassHealth pas livrée = BB_WindowHP, exactement comme avant.
	GlassHealthBar = false,
	-- L-610 : la même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	GlassHealthBarDev = false,
	-- L-678 (Clément, 09/12 ; apparence seulement) : la barre BB_WindowHP, livrée en studs (38 × 6 pour une vitre de 77),
	-- est mise à l'échelle de la vitre à la création de chaque copie (Shared/HPBarScale : largeur de la vitre / 77, entre 0,2
	-- et 1,3 ; Size, StudsOffset et MaxDistance, qui ne descend pas sous 80). Les barres de repli du camion et de la Fortune
	-- Tower ne sont plus agrandies. Allumé en PROD (true fait foi) ; false = BB_WindowHP à la taille du modèle, comme avant.
	WindowHPScale = true,
	-- L-678 : la même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	WindowHPScaleDev = true,
	-- Cantin 11/12 (apparence seulement ; Shared/HPBarScale.plotBig, Config/Shatter.HPBar.PlotBigFactor) : la barre de PV des
	-- boutiques des joueurs (BB_WindowHP mise à l'échelle par L-678, tant que GlassHealthBar est exclu) est affichée 2 fois
	-- plus grande ; les magasins PNJ ne changent pas. Allumé en PROD (true fait foi) ; false = taille d'avant.
	PlotHPBarBig = true,
	-- Cantin 11/12 : la même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	PlotHPBarBigDev = true,
	-- L-603 (Clément, 03/12 : tuto « horrible, incompréhensible » ; paquet du chef UI du 30/11) : tutoriel plus lisible,
	-- côté client seulement (TutorialController, Config/Tutorial.V2) : voile d'UI_TutorialFocus allumé autour de la cible
	-- (remplace L-262 point 2), cibles du monde encadrées (colis, objet, présentoir, plaque verte, tapis, arche de la zone
	-- 2 : cadre qui suit la cible à l'écran et respire), objectif en une seule ligne dans UI_Tutorial.Bubble.Label (plus de
	-- liste Tasks) et « Done! » en vert à chaque étape passée. Étapes, serveur et textes inchangés. Allumé en PROD (true fait foi) ; false = le tuto d'avant, intact.
	TutorialV2 = true,
	-- L-603 : la même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	TutorialV2Dev = true,
	-- L-746, L-454 (Clément : flèche au sol « B » aux chevrons jaunes détourés ; contour jaune de la cible) : le tuto lit
	-- le Beam FX_Tutorial_Arrow tel que livré (sa Color blanche, l'image porte ses couleurs) et entoure l'objet de l'étape
	-- d'un FX_Tutorial_Highlight facultatif (cible trouvée par TutorialV2). Allumé en PROD (true fait foi) ; false = le tuto
	-- d'avant, sans contour.
	TutorialArrowModel = true,
	-- L-746, L-454 : la même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	TutorialArrowModelDev = true,
	-- Clément via Cantin (11/12 : « Retirer les flèches après le tuto quand on braque ») : une fois le tuto fini (attribut
	-- TutorialStep à 0 ou absent), plus aucune flèche du tuto (FX_Tutorial_Arrow, FX_Tutorial_Marker, FX_Tutorial_Highlight)
	-- ni chevrons de braquage (TensionController, FX_ChaseChevron) ; pendant le tuto, comme avant (Shared/TutorialArrows).
	-- Allumé en PROD (true fait foi) ; false = comme avant.
	TutorialArrowsCleanup = true,
	-- La même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	TutorialArrowsCleanupDev = true,
	-- Cantin (11/12) : plus de bouton REMOVE (RemoveButton) sur les lignes des objets exposés du panneau UI_Displayed ;
	-- un objet se retire de sa boutique dans le jeu, plus depuis le panneau (DisplayedController.showButtons). false = comme avant.
	DisplayedRemoveHidden = true,
	-- La même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	DisplayedRemoveHiddenDev = true,
	-- Cantin (11/12, jeu public) : le bouton « Display best » (remote EquipBest, DisplayService.EquipBest) prend aussi les
	-- objets posés au sol de la boutique, seulement antivol fini (« UNLOCKED! ») : même classement (revenu de l'objet) ;
	-- un objet au sol choisi est repris comme par OpenBox (UnboxService), puis exposé. Un objet encore sous antivol n'est
	-- jamais pris. false = comme avant (sol ignoré).
	DisplayBestFloor = true,
	-- La même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	DisplayBestFloorDev = true,
	-- Décision de Cantin (05/12 : « on ne va plus donner d'argent pour aider à acheter l'arme car il va devoir acheter
	-- "plunger" et tu retires l'étape 9 et refaire l'étape 3 en conséquence ») : tuto v3 (Config/Tutorial.V3,
	-- TutorialService, TutorialController, Shared/TutorialTasks). Étape 7 : la ventouse (Plunger) à acheter avec l'argent
	-- de son objet exposé, plus de don pour l'arme (ToolGift) ; étape 9 (zone 2) plus jouée (8 → 10 → bot ou fin) ; étape
	-- 3 guidée selon le braquage sous surveillance (L-616, avec StoreStealth) : entrer, rester hors de la lampe du vigile,
	-- ouvrir un colis, prendre l'objet. Sans le Plunger en vente (WeaponsV2 éteint) : la clé à molette et son don, comme
	-- avant. Allumé en PROD (true fait foi) ; false = le tuto d'aujourd'hui, intact (Wrench, ToolGift, étape 9).
	TutorialV3 = true,
	-- La même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	TutorialV3Dev = true,
	-- Cantin (06/12 : « enlève le fait que lorsque l'on lance Studio Play on a le tuto ») : dans Studio seulement
	-- (RunService:IsStudio()), un joueur au profil neuf n'entre pas dans le tuto : TutorialService le marque fini comme un
	-- ancien joueur (Tutorial.Done = true, rien d'autre : ni argent ni objet), à son arrivée sur la parcelle. Lu à chaque
	-- arrivée (LiveFeatures.Hot). Aucun effet dans les jeux publiés (DEV, TEST, LAB, PROD). false (ou
	-- /feature TutorialSkipInStudio off puis nouveau Play) : le tuto comme avant ; le crochet TutorialReset du Workspace
	-- (Studio) le relance quand même.
	TutorialSkipInStudio = false,
	-- L-604(Clément, 03/12 ; effet décidé par Clément, Cantin 05/12) : crochetage du cadenas d'un objet posé sous antivol
	-- (Config/Lockpick, Shared/Lockpick, LockpickService, LockpickController, remotes LockpickStart, LockpickPress,
	-- LockpickRound, écran facultatif UI_Lockpick) : invite « Pick Lock », roue, E ou bouton au bon moment, jugé par le
	-- serveur ; réussi : l'antivol est levé tout de suite (Config/Lockpick.Effect = "Unlock"). Éteint en PROD (décision C2) ;
	-- false = aucune invite, les remotes ne font rien, l'antivol exactement comme avant.
	Lockpick = false,
	-- La même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	LockpickDev = false,
	-- L-604, suite (décision de Clément du 07/12 : « Lock pick, ce sont lors de l'ouverture du colis pour avoir plus de
	-- chance lors de l'ouverture, pas après avoir l'item » ; valeurs de Cantin du 07/12 : « +1,5 à chaque réussite »,
	-- « jusqu'à +6x, additionné pas multiplié », « plus les tests de précision passent, plus c'est dur ») : crochetage
	-- PENDANT l'ouverture d'un colis de rayon de magasin PNJ (Config/Lockpick.OnOpen, Shared/Lockpick, Reveal/OpenPick,
	-- StoreHeistService.Pick, remotes LockpickRound, LockpickPress et RevealPick, LockpickController, RevealController,
	-- Reveal/Unbox). Au lancement de l'ouverture, la chance est tirée comme avant (la base) mais l'objet ne l'est pas
	-- encore : la scène commence (colis au sol, perso qui s'acharne), la roue s'affiche et le joueur passe jusqu'à 4
	-- tests de précision, tirés et jugés par le serveur ; chaque test réussi ajoute +1,5 à la luck de CETTE ouverture
	-- (+6 au plus) et rend le suivant plus dur ; un test raté arrête la série, ce qui est gagné reste. L'objet est tiré à
	-- la fin de la série avec la luck finale, puis la cinématique continue comme avant ; les gains visuels des coups
	-- (UnboxHitLuck) ne jouent pas sur ces ouvertures, le compteur « ×N LUCK » montre la vraie luck. Allumé, il remplace le
	-- crochetage de l'objet sous antivol (Lockpick, au-dessus), coupé. Jamais sur un contenu ou une chance imposés (tuto),
	-- ni sur un rayon d'événement. Lu à chaque ouverture (Shared/LiveFeatures). Éteint en PROD (décision C2 ; tableau de
	-- lancement : Lockpick non) ; false = l'ouverture d'aujourd'hui, exactement, et aucun remote RevealPick envoyé.
	LockpickOnOpen = true,
	-- La même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev). L-912 (Cantin 15/12) :
	-- rallumé dans le DEV pour ses essais (sens qui s'inverse, zone qui rétrécit, un tour sans appui = échec, gain AFFICHÉ
	-- à l'échelle de la zone, la vraie luck restant +1,5 par réussite ; ouverture qui attend la fin de la série) ; la PROD
	-- reste éteinte (LockpickOnOpen = false).
	LockpickOnOpenDev = true,
	-- L-745 / L-749 (Clément, 10/12 : crochetage habillé, « l'écran doit trembler quand il rate ») : habillage de la roue
	-- (UI_Lockpick) et du pop de la chance (BB_UnboxLuckGain) de Clément (Controllers/UI/LockpickSkin, Config/Lockpick.Skin) :
	-- chaque texte recopié dans son ombre <Nom>Shadow ; ResultLabel allume GradientGood ou GradientBad au lieu de changer
	-- TextColor3 ; PressButton.Label dit « PRESS E », ou « TAP! » au tactile ; Dial.Track et Dial.Zone.Fill rouges au raté,
	-- dorés en série ; textes animés (entrée ×2,4, compte, ressort, fondu ; jamais « MAX! ») ; l'écran tremble au raté ;
	-- BB_UnboxLuckGain rebranché au-dessus du compteur « ×N LUCK » à chaque test réussi de l'ouverture (Reveal/Unbox.
	-- SetPickLuck). Client seul, purement visuel. Lu à chaque test (Shared/LiveFeatures, interrupteur chaud). Allumé en PROD (true fait foi) ; false = la roue d'aujourd'hui, exactement.
	LockpickSkin = true,
	-- La même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	LockpickSkinDev = true,
	-- Cantin (05/12) : « enlever les écrans devant les magasins pour les prérequis de force et speed ». Panneaux plantés
	-- StoreReqSign de L-108 point 5 (StoreReqSignController) : false (PROD et DEV) = plus aucun panneau posé ; les aperçus
	-- de Clément (_PREVIEW_StoreReqSigns) restent retirés en jeu. true = les panneaux reviennent tels qu'avant. 11/12 : Cantin
	-- les REMET (« les panneaux de vitesse et de force pour casser la vitrine ») : true en PROD et en DEV. Le panneau
	-- de stats BB_StoreInfo n'est pas touché.
	StoreReqSigns = true,
	-- La même chose dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	StoreReqSignsDev = true,
	-- 05/12 (Cantin : « les colis des camions doivent avoir un ui de luck pareil que selon leur zones comme tous les autres
	-- colis, juste il n'y a pas l'anim ») : à l'ouverture d'un colis du camion ou du fourgon blindé (rayon d'événement,
	-- ouverture sans cinématique), le compteur « ×N LUCK » de BB_ShelfOpen est AFFICHÉ à l'échelle de la zone du colis
	-- (sa zone « ZONE N », sinon celle du camion ; Shared/ZoneLuckScale, la même valeur finale qu'un colis de rayon de cette
	-- zone avec la même vraie chance), palier LuckTiers compris ; la montée suit les tics d'avant, sans animation ajoutée.
	-- Le serveur pose la zone (attribut ShelfLuckZone, StoreHeistService.TruckLuck) ; il faut aussi ZoneLuckScale. Coffre
	-- de la Fortune Tower (objets de plusieurs zones) : inchangé. Purement visuel : tirage, chance et journaux ne changent
	-- pas. Allumé en PROD (true fait foi) ; false = la vraie chance affichée, comme avant.
	TruckBoxZoneLuck = true,
	-- La même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	TruckBoxZoneLuckDev = true,
	-- Cantin 08/12 (fiche son du clip de référence, docs/references/SoundDesign-Clip-2026-12-08.md ; réglages
	-- Config/Music.SoundPass, aide Controllers/UI/SoundPass) : passe son avec les sons déjà livrés. Chez le joueur local :
	-- la musique baisse et s'étouffe pendant l'ouverture d'un colis (retour à la révélation), coupure de la musique avant
	-- l'éclatement du colis et à la casse de la vitrine, Unlock au nœud de l'arbre acheté, UI_Success aux notifications
	-- « Success » et à chaque étape du tuto validée, limite de répétition de UI_Success et Unlock. Lu à chaque geste
	-- (Shared/LiveFeatures, interrupteur chaud). Allumé en PROD (true fait foi) ; false = le son
	-- d'aujourd'hui, exactement.
	SoundPass = true,
	-- La même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	SoundPassDev = true,
	-- Revue des remotes (08/12, plan de sortie section 6, docs/claude/inventaire-remotes.md) : un gain instantané pris « à
	-- portée » d'un point de la map passe d'abord par le contrôle immédiat de l'anti-triche (AntiCheatService.Verify,
	-- comme le dépôt d'un objet volé ou la fin d'un maintien), au lieu d'attendre sa boucle (0,25 s), qui arrive après le
	-- gain : PickPotion (potion du couloir mise en stock) et receleur (PawnAsk, PawnSellHeld, PawnSellAll). Un client qui
	-- s'est téléporté (ou a couru trop vite) jusqu'à la potion ou au receleur est ramené en arrière et n'obtient rien. Lu à
	-- chaque appel (Shared/LiveFeatures, interrupteur chaud). Allumé en PROD (true fait foi) ;
	-- false = la portée seule, comme avant.
	RemoteGuards = true,
	-- La même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	RemoteGuardsDev = true,
	-- T-506 (gel du serveur de 5 à 7 s à la tombée de la nuit, risque de sortie, plan-de-sortie section 6) : à la tombée
	-- de la nuit, plus rien de lourd dans l'image de la tombée elle-même ; les rayons des magasins (≈ 4 800 instances
	-- retirées et autant de créées) et les vigiles de nuit (un clone de rig, son chemin) sont répartis sur
	-- Config/Night.FreezeFixWindow s (2,4 s, moins que la montée du mur), décalés d'une demi-case : au plus un magasin et
	-- un vigile par image (12 et 12 : jamais dans la même image). L'annonce des colis rares de la nuit reste une
	-- seule annonce. Lu à chaque tombée de la nuit (NightCycleService ; Config/LiveFeatures.Hot). Le mur garde son
	-- propre interrupteur (NightWallClientMotion, a595).
	-- Interrupteur PROD (partout) : true ; false = la tombée de la nuit
	-- d'aujourd'hui, exactement (un magasin et un vigile par image, dès l'image de la tombée).
	NightFreezeFix = true,
	-- La même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	NightFreezeFixDev = true,
	-- 08/12 (risque de sortie V1, docs/claude/plan-de-sortie.md section 6 : argent au-delà de 2^53, environ 9Qa ; la
	-- renaissance de la table 2 coûte de 250Qa à 300Qi) : DataService.AddCash et SpendCash gardent en mémoire la part
	-- qu'un double ne peut plus écrire dans Cash (gain de 1 000 $ sur 3e20 : perdu avant) et la reversent à l'opération
	-- suivante ; un ajout qui mènerait Cash à l'infini est refusé (profil plus sauvegardable). Sous 2^53 : rien ne change.
	-- Lu à chaque opération. Allumé en PROD (true fait foi) ; false = comme avant.
	BigMoneySafe = true,
	-- La même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	BigMoneySafeDev = true,
	-- 08/12 (relecture des échecs silencieux) : à l'arrêt du serveur (mise à jour du samedi) ou à la reprise du profil
	-- par un autre serveur, ProfileStore fait la dernière sauvegarde sans passer par le départ du joueur : les écouteurs
	-- de DataService.OnProfileReleasing (plaques encaissées, tapis, boost, heure de départ) ne tournaient pas et l'argent
	-- des plaques était perdu. Allumé : ils tournent à Profile.OnLastSave, avant l'écriture finale, une seule fois (un
	-- départ normal les a déjà faits). Lu à la dernière sauvegarde. Allumé en PROD (true fait foi) ; false = comme avant.
	ShutdownCashSafe = true,
	-- La même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	ShutdownCashSafeDev = true,
	-- Relecture du 08/12 (échecs silencieux ; Shared/SilentFailFix, lu à chaque appel) : code promo dont le don est en
	-- erreur → « Unavailable », code pas noté ; gamepass « pas possédé » juste après l'achat → nouveaux essais espacés ;
	-- tour de roue dont le don est en erreur → tour rendu, joueur prévenu. Allumé en PROD (true fait foi) ; false = le code d'avant, exactement. (Caisse refusée pour inventaire plein : rien à corriger,
	-- Monetization.Crate.IgnoreInventoryMax = true la donne toujours.)
	SilentFailFix = true,
	-- La même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	SilentFailFixDev = true,
	-- L-661 (Clément 09/12, validé par Cantin ; VFX-002) : 21 trails, un par rang d'arme (Config/Cosmetics : les 16 nouveaux,
	-- Order = rang, Dust en zone 1 ; prix des deux tables dans Config/Cosmetics et Config/Economy) et coupure des particules
	-- du trail à l'arrêt (CosmeticController, client, visuel seulement : Cosmetics.TrailStop). Lu au chargement des
	-- modules (pas dans LiveFeatures.Hot : une clé Feature_Trails21 du Creator Hub vaut au prochain serveur). Interrupteur PROD (partout) : true ; false = les 5 trails d'aujourd'hui, mêmes Order, zones et prix, aucune coupure.
	Trails21 = true,
	-- La même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	Trails21Dev = true,
	-- Cantin 09/12 (magasins agrandis) : « quand on rentre dans un magasin, on a une limite de vitesse pareille que dans la
	-- safe zone ; le vigile, quand il court dans le magasin, environ 5 à 10 % moins vite que le joueur ». Dans le volume
	-- Bounds d'un magasin PNJ (Shared/StoreZone, regardé toutes les Balance.SafeZoneSpeed.CheckInterval s), le joueur a
	-- Balance.SafeZoneSpeed.WalkSpeed au lieu de sa formule et de son trail (modificateurs ensuite, comme dans la zone
	-- safe ; StatsService) ; un vigile de jour qui court après un joueur dans un magasin : au plus
	-- Balance.StoreSpeedCap.GuardFactor × la WalkSpeed de ce joueur (Guard/StoreSpeed). Lu à chaque contrôle (rallumable
	-- sans republier). Allumé en PROD (true fait foi) ; false = comme avant, exactement.
	StoreSpeedCap = true,
	-- La même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	StoreSpeedCapDev = true,
	-- L-755 point 2 (Clément 11/12 : « ça ressemble à une latence », V0 de Cantin) : la règle ci-dessus est gardée, mais la
	-- vitesse du joueur passe de celle du couloir à celle du magasin (et inversement à la sortie) en
	-- Balance.StoreSpeedCap.EaseSeconds (0,3 s) au lieu de tomber d'un coup (StatsService). Lu à chaque contrôle. Allumé en PROD (true fait foi) ; false = saut net, comme avant, exactement.
	StoreSpeedEase = true,
	-- La même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	StoreSpeedEaseDev = true,
	-- L-656 (Clément 08/12, V0 de Cantin du 09/12 ; T-634) : un témoin NPC_Witness_* dont le dossier Animations n'a pas
	-- d'objet CallPolice (le pingouin de Noël de la zone 3, rig non R15 avec Idle et Walk seulement) est un « passant
	-- seulement » : WitnessService le fait se balader sur les WitnessPaths de sa zone (Idle, Walk), sans « ? », sans
	-- regard, sans appel ni photo ni fuite, même avec un WatchedStore ; il n'est ni une apparence du déguisement ni le
	-- point d'arrivée d'une dénonciation (GetZone, Denounce). Le ContractChecker l'écrit en une ligne orange au lieu de
	-- « pas encore livrées ». Sans dossier Animations : témoin complet, comme avant. Lu au démarrage de WitnessService
	-- (pas dans LiveFeatures.Hot : une clé Feature_WitnessPasserby du Creator Hub vaut au prochain serveur). Allumé en PROD (true fait foi) ; false = comme avant, exactement (témoin complet sans CallPolice).
	WitnessPasserby = true,
	-- La même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	WitnessPasserbyDev = true,
	-- Cantin 10/12 au soir : « Dans les nouvelles maps, quand on tape une vitre et que ça met police arrive dans 8, 7, 6…
	-- il y a personne qui vient pour prendre une photo et appeler la police. Donc la police n'arrive jamais. » (seule la
	-- zone 1 a des témoins de Clément). Témoins de secours, en attendant les vrais : au démarrage de WitnessService (et
	-- quand un magasin PNJ apparaît plus tard), chaque magasin PNJ du couloir (StoreId posé par StoreHeistService) qu'aucun
	-- témoin ne regarde reçoit une copie d'un témoin de Clément (un NPC_Witness_* avec CallPolice de la map, sinon de
	-- ReplicatedStorage/Assets), nommée NPC_Witness_Z<n>_0<k> (numéro libre), WatchedStore = ce magasin, posée sur le point
	-- du WitnessPaths de sa zone le plus proche de la vitrine ; ensuite c'est un témoin comme les autres. Un vrai témoin de
	-- Clément qui regarde ce magasin (au démarrage, ou posé plus tard) : pas de copie, ou la copie est retirée. Aucun témoin
	-- modèle nulle part : rien (une ligne d'avertissement). Lu au démarrage (pas dans LiveFeatures.Hot). Allumé en PROD (true fait foi) ; false = comme avant, exactement.
	WitnessFallback = true,
	-- La même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	WitnessFallbackDev = true,
	-- Cantin 09/12 (« victime d'abord », enquête sur le vol entre joueurs) : après un dépôt d'objet volé, la sauvegarde de
	-- la victime est écrite et confirmée (Profile.LastSavedData sans l'objet) avant celle du voleur ; écriture ratée :
	-- nouveaux essais espacés ; victime partie : le voleur tout de suite ; vols proches : un joueur n'est écrit qu'une fois
	-- toutes ses victimes confirmées (Services/PvP/VictimFirst, tâche à part, sans yield au dépôt). Pire cas d'un arrêt
	-- brutal : une perte pour le voleur, jamais un doublon (sauf sauvegarde automatique du voleur pendant l'attente).
	-- Lu à chaque dépôt (rallumable sans republier). Allumé en PROD (true fait foi) ;
	-- false = les deux sauvegardes lancées ensemble, comme avant, exactement.
	StealSaveVictimFirst = true,
	-- La même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	StealSaveVictimFirstDev = true,
	-- Cantin 11/12 : un voleur qui porte l'objet d'un joueur et qui est sorti de la boutique volée se frappe par n'importe
	-- qui, zone safe comprise ; frappé par un autre que le propriétaire, l'objet tombe au sol (CarryDrops,
	-- ramassable par tous, zone safe comprise : le propriétaire qui le ramasse le renvoie sur son présentoir, un autre
	-- devient le voleur) ; pas ramassé en Bat.DroppedLifetime s : il revient chez son propriétaire. Frappé par le
	-- propriétaire : comme avant (retour à sa boutique). Vol au bot : comme avant. BatService, CarryService.DropStolen,
	-- PvPService, Services/PvP/RobRules. Lu à chaque coup et à chaque ramassage. Allumé en PROD (true fait foi) ;
	-- false = comme avant, exactement.
	ThiefHitByAnyone = true,
	-- La même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	ThiefHitByAnyoneDev = true,
	-- Cantin 09/12 (vigiles de nuit, Guard/NightRoutes, Config/Night.RoutePause*, Sweep*, RouteStoreCost) : rondes nommées.
	-- Un point NightPatrol peut porter l'attribut Route (texte) : un vigile par route de la zone, en boucle (Loop), en
	-- aller-retour (PingPong) ou posté (Post, regard vers le mur de nuit), pause de 2 à 3 s à chaque point avec balayage
	-- de la lampe (cône de repérage compris), ronde et retour jamais à travers un magasin, retour à SA route après une
	-- poursuite. Zone sans Route : comme avant. Lu à chaque tombée de la nuit (rallumable sans republier). Éteint en PROD
	-- (décision C2 : pas encore de test humain) ; false = Night.GuardsPerZone vigiles sur les points partagés, en
	-- aller-retour, exactement comme avant.
	NightRoutes = false,
	-- La même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	NightRoutesDev = false,
	-- Cantin 11/12 (V1 candidate : vigiles de nuit retirés) : les vigiles de nuit de base (GuardService.StartNightPatrol,
	-- lancé par NightCycleService à chaque tombée de la nuit ; rondes, détection, poursuite et capture de nuit, NightRoutes
	-- compris). Lu à chaque tombée de la nuit (rallumable sans republier). Coupé : aucun vigile de nuit n'apparaît, sans
	-- erreur ; le reste de la nuit ne change pas (mur du couloir, passage, rayons remplis, gel étalé, renvoi d'un joueur
	-- entré la nuit, aube). Éteint dans le fichier depuis le 11/12 (DEV = PROD).
	NightGuards = false,
	-- ======================================================================================================================
	-- Cantin 11/12 : solution provisoire, valable seulement en attendant de refaire les vigiles de nuit ; à retirer quand
	-- ils sont refaits.
	-- ======================================================================================================================
	-- À chaque tombée de la nuit (NightCycleService), tout joueur qui n'est pas côté safe (couloir, magasin PNJ, au mur) est
	-- téléporté dans sa boutique (PlotService.TeleportHome ; sans boutique : juste derrière le mur, côté safe), avec le
	-- message « Night has fallen: back to your shop! ». Avant : ouverture de colis en cours annulée (StoreHeistService.CancelReveal : l'objet
	-- reste sur le rayon), siège quitté ; ce qu'il porte est perdu comme pour tout renvoi de nuit (CarryService.Fail
	-- « NightClosed » : l'objet PNJ retourne à son magasin, l'objet volé à son présentoir), sinon la téléportation le
	-- rangerait chez lui sans course. Déplacement déclaré à l'anti-triche (PlotService). Lu à chaque tombée de la nuit
	-- (rallumable sans republier). sans variante Dev ;
	-- false = exactement comme avant.
	NightTeleportHome = true,
	-- Cantin 18/12 (« si un item est seul dans le couloir et que la nuit passe, il faut que la nuit réinitialise tout ce
	-- qu'il y a dans le couloir ») : à chaque tombée de la nuit (NightCycleService), tout objet au sol non porté côté couloir
	-- (lâché, tombé à une capture même sans limite de temps, pluie d'objets, objet volé lâché) disparaît comme à la fin de sa
	-- durée de vie (CarryService.ExpireDropsWhere), et les rayons d'événement côté couloir (caisses du camion, du fourgon,
	-- de la Fortune Tower, objets sortis non pris) sont retirés (StoreHeistService.RemoveEventShelvesWhere). Objets portés,
	-- zone safe et boutiques : rien ne change. Lu à chaque tombée de la nuit (rallumable sans republier). false = comme avant.
	NightClearsCorridor = true,
	-- Cantin 18/12 : la même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	NightClearsCorridorDev = true,
	-- Cantin 09/12 (« au départ la roue est à l'endroit, mais une fois qu'on tourne, il y a des choses à l'endroit et
	-- d'autres à l'envers ») : la Rotation de Wheel fait tourner aussi ses descendants, et les segments de Clément sont
	-- inclinés (±22,5° ou ±67,5°) pour être lisibles roue à 0 seulement. Allumé : WheelController contre-tourne chaque
	-- Segment_NN posé autour du centre (sa position suit toujours la roue, son contenu garde l'allure du départ ; un
	-- segment centré, cadre plein : ses enfants) et Wheel.Hub, à chaque changement de Wheel.Rotation, pendant le tour et
	-- à l'arrêt ; le secteur gagnant s'arrête toujours sous Pointer. Visuel seulement, lu à chaque image du tour
	-- (rallumable sans republier). Allumé en PROD (true fait foi) ; false = comme avant, exactement.
	WheelUpright = true,
	-- La même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	WheelUprightDev = true,
	-- Cantin 10/12 (« Les textes sont penchés. Il faut que les textes soient tout droits. […] Ce qui est en bas, ça,
	-- c'est à l'envers parce que c'est en bas, mais ce qui est en haut, c'est à l'endroit. […] Comme une vraie roue. ») :
	-- prioritaire sur WheelUpright (les deux allumés : celle-ci). Allumé : WheelController ne contre-tourne plus rien ; à
	-- l'ouverture et au départ du tour, il oriente chaque Segment_NN selon son angle autour du centre (le haut du
	-- contenu vers le bord de la roue, par rapport à Pointer) : le secteur sous Pointer se lit droit, celui d'en face à
	-- l'envers, aucun penché de travers ; les parts retournées de Clément sont remises dans le sens des autres, leurs
	-- textes et icônes gardant leur place (Position en miroir). Le contenu tourne ensuite avec la roue ; Wheel.Hub aussi.
	-- Le secteur gagnant s'arrête toujours sous Pointer. Visuel seulement, client ; lu à chaque ouverture et à chaque
	-- tour (rallumable sans republier). Allumé en PROD (true fait foi) ; false = comme avant
	-- (WheelUpright ou rien), exactement.
	WheelRealSpin = true,
	-- La même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	WheelRealSpinDev = true,
	-- L-440 (Clément 27/11 ; Cantin 09/12 : avant la V1) : bouton violet RobuxBuyButton des cartes de UI_WeaponShop et de
	-- UI_AuraShop (trails) : prix en Robux (« Soon » tant que le produit n'est pas créé), achat par un produit développeur,
	-- l'arme ou le trail donné par MonetizationService comme un achat en argent du jeu, sans débit (Config/Monetization
	-- .ItemRobux, reçu idempotent). Lu au chargement des modules (une clé Feature_CosmeticRobuxBuy du Creator Hub vaut au
	-- prochain serveur). Allumé en PROD (true fait foi) ; false = bouton
	-- caché, aucun reçu de ces produits accepté, comme avant le 27/11.
	CosmeticRobuxBuy = true,
	-- La même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	CosmeticRobuxBuyDev = true,
	-- Cantin (10/12, gamepass Auto Collect) : « Le pop, tu peux le mettre plutôt à côté de l'argent en bas à gauche pour pas
	-- que ça gêne le joueur. Juste au-dessus de l'argent, tu le fais pop en bas à gauche. » Allumé : pour un encaissement
	-- automatique (DisplayService, source "Auto"), le serveur pose l'attribut CashCollectedAuto du Player avant CashCollected,
	-- et GainController montre le « +$X » juste au-dessus du nombre Cash de UI_HUD (copie de CashFly.CounterPop, animation
	-- UiMotion.CounterPop, un seul à la fois) au lieu du BB_Gain au-dessus du joueur. Plaque, compteur, son et argent versé
	-- inchangés. Lu à chaque encaissement par le serveur (rallumable sans republier). Allumé en PROD (true fait foi) ; false = attribut jamais posé, « +$X » au-dessus du joueur comme avant, exactement.
	AutoCollectPopHud = true,
	-- La même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	AutoCollectPopHudDev = true,
	-- Cantin (11/12) : encaissement automatique (gamepass Auto Collect) toutes les 10 s au lieu de chaque seconde
	-- (DisplayService.autoCollectDue, AUTO_COLLECT_SECONDS). PROD false (C2), allumé dans le jeu DEV par AutoCollectEveryDev.
	AutoCollectEvery = true,
	AutoCollectEveryDev = true,
	-- L-721 (Clément et Cantin, 10/12) : compte à rebours de la prochaine zone sur le mur NextZoneWall de la zone 6
	-- (SG_NextZone, Title et Countdown ; Config/NextZone, NextZoneService, NextZoneController). Cantin : « NEW ZONE SOON
	-- pour l'instant », aucune date tant qu'il n'en a pas confirmé une (clé NextZone_UnixTime de ConfigService). Lu à chaque
	-- passage (LiveFeatures.Hot). Allumé en PROD (true fait foi) ; false = les textes de Clément
	-- ne sont jamais touchés.
	NextZoneCountdown = true,
	-- La même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	NextZoneCountdownDev = true,
	-- Cantin (10/12 au soir) : « Lorsque l'on pose un item qui est lock à l'étage du haut, lorsqu'on le pose par terre, ça le
	-- met à l'étage du bas, alors que ça devrait le mettre à l'étage du haut. » Un objet sous antivol posé par un joueur qui
	-- est à l'étage (Floor_2 montré : étage acheté) et vise le sol de l'étage se pose sur l'étage, au point visé, avec les
	-- mêmes contrôles qu'en bas (Shared/UpperFloorPlace, UnboxService.findFloor, aperçu d'InventoryController) ; au
	-- rez-de-chaussée, rien ne change. L'étage disparu (niveau de boutique rendu, ou interrupteur coupé) : l'objet retombe au
	-- rez-de-chaussée, à l'aplomb, jamais dans le vide (sur un présentoir : dans l'inventaire, sous antivol). Lu à chaque
	-- pose et à chaque tour de la boucle d'UnboxService. Allumé en PROD (true fait foi) ;
	-- false = la pose cherche le sol du bas seulement, comme avant.
	PlaceOnUpperFloor = true,
	-- La même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	PlaceOnUpperFloorDev = true,
	-- Cantin (11/12, L-755 point 4, V0 validée) : « Caméra éloignée, le clic pour poser un objet ne marche pas : le jeu considère
	-- que la souris est hors de la boutique, le rayon touche sûrement le toit ou les murs. » Le rayon de visée de la pose
	-- (InventoryController.aim, Shared/PlaceRay) ignore le toit et les murs de la boutique (tout ce qui, dans la parcelle,
	-- n'est pas un sol valide, bas ou étage) ; rien ne change à l'écran, le serveur reste seul juge. Allumé en PROD (true fait foi) ; false = un seul rayon, comme avant.
	PlaceRayIgnoreShell = true,
	-- La même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	PlaceRayIgnoreShellDev = true,
	-- Cantin (10/12) : « Regarde l'ancienne taille de la map entière, seulement la zone des magasins, et la nouvelle taille de
	-- la zone actuelle ; la différence entre les deux, tu la réadaptes pour la vitesse réelle dans le jeu. Pas la vitesse en
	-- bas à gauche, la vitesse réelle. » Choix : « ×2,67, couloir seulement ». Couloir des 6 zones mesuré dans le Studio DEV :
	-- ancien de x 20 à x 938 = 918 studs, nouveau de x 22 à x 2 474 = 2 452 studs, facteur 2 452 / 918 = 2,671
	-- (Config/Balance, CORRIDOR_SPEED_SCALE). Allumé : Balance.Stats.RealSpeedScale passe de 2 à 2 × 1,4 (Cantin 11/12 : « tu mets fois 1,4 et on reste sur ça » ; 2,671 le 10/12), donc la marche
	-- hors zone safe et hors magasin PNJ (Formulas.WalkSpeed, plafond compris ; porteur d'un objet volé) et tout ce qui court
	-- contre le joueur dans le couloir (vigiles de jour, vigiles de nuit, policier, conducteur du camion ; Zones, Chase,
	-- Night, TruckEvent, vitesse imposée du tuto) : même équilibre de poursuite. La zone safe et le hub (SafeZoneSpeed),
	-- l'intérieur des magasins PNJ (avec StoreSpeedCap, allumé avec lui en DEV), le garde du corps de la boutique et le
	-- plancher de l'anti-triche gardent leur vitesse. Speed affichée, distances et durées inchangées. Lu au chargement des
	-- modules (une clé Feature_CorridorSpeedScale du Creator Hub vaut au prochain serveur). Allumé en PROD (true fait foi) ; false = facteur 1, tout comme avant, exactement.
	CorridorSpeedScale = true,
	-- La même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/GameEnv.IsDevLike, comme ProductIds.IsDev).
	CorridorSpeedScaleDev = true,
	-- L-739 (Clément, 10/12 au soir : « retirer l'UI quand on amène un colis dans la safe zone ») : le joueur qui entre
	-- dans la zone safe (Shared/SafeZone, le même test que le reste du jeu) avec un objet porté depuis le couloir
	-- (il est passé hors de la zone safe pendant ce portage) ne voit plus l'UI du vol ni de la poursuite, avant même de
	-- poser l'objet : UI_Chase (« RUN! », bords rouges), HUD rendu, battements de cœur, bulle et contour rouge du vigile,
	-- MUS_Chase et MUS_Steal (fondu d'arrivée). Elle revient s'il ressort avec l'objet et qu'un vigile le poursuit. Gardés :
	-- l'objet sur la tête (BB_Carry, halo), les chevrons vers sa boutique. Client seul (ChaseController.StealCalm,
	-- MusicController) ; le serveur ne change pas. Allumé en PROD (true fait foi) ; false = exactement comme avant.
	HeistUiSafeHide = true,
	-- La même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	HeistUiSafeHideDev = true,
	-- L-729 / L-738 (Clément « Potion retiré du v1 », validé par Cantin le 10/12 au soir) : potions du couloir, inventaire des
	-- potions et tuiles PotionLuck / PotionTime de l'arbre. Valeur en vigueur pour CE serveur
	-- (Shared/LiveFeatures), lue une fois au chargement de Config/Potions (Potions.On : pris au prochain serveur). true = le jeu
	-- d'avant, exactement (pas de variante Dev).
	-- false : aucune potion dans le couloir (PotionService), PickPotion et UsePotion ignorés,
	-- aucun effet, aucun stock montré (onglet Potions de UI_Inventory caché, PotionController coupé), tuiles PotionLuck et
	-- PotionTime cachées et pas achetables (Config/SkillTree : Box Luck s'ouvre alors sans Potion Luck, ni la renaissance 2
	-- ni rien d'autre ne les cite), récompense « Money potion » de la quête BreakWindow remplacée par le même effet en boost
	-- (×2 argent 2 min, Config/Quests). Profil qui a déjà des potions ou ces tuiles : gardés tels quels, sans effet.
	Potions = false,
	-- L-394 / L-741 (Clément : « Titre pour V1, design déjà fait ») : nom et titre au-dessus de la tête de chaque joueur
	-- (BB_PlayerTag de Clément, PlayerTitleController ; le nom de Roblox est caché) et choix du titre dans l'onglet TITLES
	-- de UI_Inventory (InventoryController). Le serveur décide qui possède quel titre (Config/Titles : Owner = les deux
	-- comptes de OwnerUserIds, Tester = rôle « Beta Tester », OG = champ TitleOG du profil, gagné par DailyJ2OGTitle, ou listé dans OGUserIds ; plus de fenêtre OG_EndUnix / OG_StartUnix), valide le choix (remote EquipTitle :
	-- seulement un titre possédé, ou aucun), le sauvegarde (champ Title du profil) et le montre à tous (attributs
	-- PlayerTitle et TitlesOwned du Player ; PlayerTitleService). Lu au démarrage des services et des contrôleurs : pris au
	-- prochain serveur. Interrupteur PROD (partout) : true ; false = exactement
	-- comme avant (nom de Roblox, aucun attribut, onglet TITLES caché, EquipTitle ignoré, champ Title jamais lu).
	PlayerTitles = true,
	-- La même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	PlayerTitlesDev = true,
	-- 11/12 (audit de la surveillance de la PROD, Shared/PromiseFixes, lu à chaque appel) : promesses faites au joueur tenues
	-- ou tracées. Reçu Robux pas livrable (arme ou trail déjà possédé…) : joueur prévenu, PurchaseHeld Stage CannotGrant,
	-- reçu toujours NotProcessedYet ; événement RobuxDelivered à chaque don Robux réussi ; récompense dont le don plante sans
	-- rien changer : pas notée (à réclamer de nouveau), joueur prévenu, RewardClaimed Gift - Error ; contrôle d'inventaire
	-- en erreur à l'arrivée en zone safe : objet gardé sur la tête (plus perdu comme un inventaire plein) ; événement
	-- HeistEnded (Reason) à chaque fin de portage d'un objet de magasin PNJ ; avertissements de ces chemins sans nom de
	-- joueur. Allumé en PROD (true fait foi) ; false = le code d'avant, exactement.
	PromiseFixes = true,
	-- La même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	PromiseFixesDev = true,
	-- Cantin 11/12 (PROD publique : « quand les objets sont énormes, on ne peut pas appuyer sur E parce que le bouton E se
	-- trouve en haut ») : la règle des objets posés au sol de la boutique (Shared/HugeItems, bug 4 du 29/11) pour toute
	-- prise, même sans HugeWeightSize (Shared/BigItemPrompt) : sur un objet dont la boîte a un côté d'au moins
	-- Weight.GrabBoxFrom studs, l'invite « Grab » suit le point de sa boîte le plus proche du perso (à sa hauteur, plus en
	-- haut ni au centre) et le serveur accepte la distance à cette boîte ; même maintien. Où : objet sorti d'un colis de
	-- rayon (magasin PNJ, camion, fourgon blindé, Fortune Tower : HeistController, StoreHeistService), objet tombé au sol
	-- (lâché, pluie d'objets : BatController, BatService), objet posé au sol de la boutique (UnboxController, UnboxService,
	-- PvPService). Relu à chaque prise et à chaque invite (LiveFeatures.Hot). Interrupteur PROD (partout) : true ; false =
	-- exactement comme avant (invite sur la pièce principale ou au pied, distance au pied ou à l'emplacement).
	BigItemPrompt = true,
	-- La même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	BigItemPromptDev = true,
	-- Cantin 11/12 : dézoomer plus loin (Player.CameraMaxZoomDistance = Config/Camera.MaxZoomDistance, CameraZoomController).
	-- Interrupteur PROD (partout) : true ; false = valeur de StarterPlayer comme avant.
	CameraZoomOut = true,
	-- La même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	CameraZoomOutDev = true,
	-- Clément (11/12, validé par Cantin) : boîte aux lettres du hub (objet de Clément taggé FeedbackBox, ProximityPrompt « Send
	-- feedback », écran UI_Feedback ; FeedbackService, FeedbackController, Config/Feedback). Le serveur filtre le texte
	-- (TextService), borne la longueur, limite à 3 messages par jour et un par minute, et range tout dans la DataStore
	-- Feedback_v1 (une clé par jour UTC) ; commande d'admin « /feedback ». Lu au démarrage des services et des contrôleurs :
	-- pris au prochain serveur. Interrupteur PROD (partout) : true ; false =
	-- exactement comme avant (aucun prompt, aucun remote traité, aucune écriture).
	FeedbackBox = true,
	-- La même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev) ; sans objet taggé dans la
	-- map, une petite pièce de repli est posée près du point d'apparition (DEV seulement).
	FeedbackBoxDev = true,
	-- Clément (11/12, validé par Cantin ; jeu public) : cadeau pour avoir rejoint la communauté. Roblox ne permet pas de
	-- vérifier un « like » : le serveur vérifie seulement l'appartenance au groupe du studio (Config/Admin.GroupId ; 0 = le
	-- groupe propriétaire du jeu) par GroupService:GetGroupsAsync, relu toutes les Rewards.GroupGift.RecheckSeconds s
	-- (GroupGiftService). Membre, tuto fini : un colis de sa meilleure zone (Rewards.GroupGift.Reward, règle BestZone, ouvert
	-- avec la scène des colis offerts), donné UNE fois par profil (champ GroupGift, gardé même s'il quitte et rejoint le
	-- groupe). Pas membre : une fois par session, « Like the game and join the group for a free gift! ». Lu au démarrage
	-- des services (pris au prochain serveur) et à chaque vérification. Allumé en PROD (true fait foi) ; false = rien de lu,
	-- rien d'envoyé, champ GroupGift jamais écrit.
	GroupJoinGift = true,
	-- La même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	GroupJoinGiftDev = true,
	-- Clément (11/12, validé par Cantin) : le jour 2 des récompenses du jour (Rewards.Daily[2], quel que soit le calendrier
	-- en service) donne EN PLUS le titre OG (champ TitleOG du profil, gardé pour toujours ; Config/Titles,
	-- PlayerTitleService), noté avec le jour (RewardService.onClaimDaily) : jour refusé (inventaire plein), titre pas donné ;
	-- titre déjà possédé, rien de plus. La règle d'OG par date de création du compte (OG_EndUnix) est retirée : seuls ce don et OGUserIds donnent le titre. Allumé en PROD (true fait foi) ; false = J2 exactement comme avant.
	DailyJ2OGTitle = true,
	-- La même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	DailyJ2OGTitleDev = true,
	-- Clément (11/12, validé par Cantin, jeu public) : admin abuse, onglet ADMIN ABUSE du panneau admin (AdminController) :
	-- un boost (Luck, Cash, Speed, Weak glass, Trucks, Potions ; ×N, durée en minutes) lancé sur TOUS les serveurs
	-- (AdminAbuseService : MessagingService et MemoryStore ; Config/AdminAbuse), bannière « ADMIN ABUSE » pour tous,
	-- « STOP ALL ». Lu à chaque appel. Interrupteur PROD (partout) : true ; false =
	-- commande refusée, onglet caché, aucun message appliqué, aucune bannière.
	AdminAbuse = true,
	-- La même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	AdminAbuseDev = true,
	-- Cantin (11/12, jeu public) : annonces des admins, onglet ANNOUNCE du panneau admin (AdminController) : un message
	-- (150 caractères, filtré par Roblox) montré à tous les joueurs de TOUS les serveurs, en haut de l'écran, au-dessus de
	-- toutes les UI, pendant 3 à 30 s (AdminAnnounceService : MessagingService ; Config/AdminAnnounce ;
	-- AdminAnnouncementController). Lu à chaque appel. Allumé partout (règle DEV = PROD de Cantin, 11/12) ; false =
	-- commande refusée, onglet caché, aucun message montré.
	AdminAnnounce = true,
	-- La même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	AdminAnnounceDev = true,
	-- Cantin (11/12, jeu public) : un coup de l'outil de casse que le serveur va refuser avec un message (« greedy » : un
	-- seul braquage à la fois, une vitrine à la fois, zone safe, interdiction de voler une boutique « rob again in 60s »,
	-- boutique verrouillée) ne joue pas d'impact : le geste reste, ni son du marqueur Impact, ni arrêt sur image, ni retour
	-- de verre local. Le client le sait d'avance (Shared/RefusedHit, attributs HeistStores et StartedWindow publiés par le
	-- serveur) ; le message du serveur reste. Lu à chaque coup. Interrupteur PROD (partout) : true ; false = comme avant.
	RefusedHitNoFx = true,
	RefusedHitNoFxDev = true,
	-- Cantin, 11/12 (jeu public) : la vitre revenue (porte PlotDoor/Window intacte) d'une boutique de joueur se traverse
	-- de l'intérieur vers l'extérieur seulement (Shared/ShopGlassExit). Un non-propriétaire dans la boutique (Shared/ShopInside,
	-- derrière le plan de la vitre) la traverse en sortant (collision coupée sur son seul client, ShopGlassExitController,
	-- comme le passage du propriétaire) ; une fois sorti (ShopGlassExit.ExitMargin studs devant la vitre), elle redevient
	-- solide pour lui ; de dehors, rien ne change. Le serveur ne le téléporte plus devant la porte (PvPService : sortie
	-- « porte intacte » et sortie à la reconstruction). Restent : le joueur interdit de cette boutique (RobCooldown) et la
	-- boutique verrouillée (grille du verrou) : sortie par le serveur comme avant, aucune traversée. Vitre cassée : rien ne
	-- change. Interrupteur PROD (partout) : true ; false = exactement comme avant.
	ShopGlassExitThrough = true,
	-- La même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	ShopGlassExitThroughDev = true,
	-- L-770 g (12/12) : dans le couloir, « GUARDS SLEEP 60s » (SleepButton, Config/Boosts, Ready = false) s'affichait sous « x2 SPEED »
	-- au même endroit. true : un bouton en situation (HudMenuController) dont le boost n'est pas prêt (Ready faux ou Id ≤ 0) reste
	-- caché même quand sa règle est vraie ; false : exactement comme avant. Interrupteur PROD (partout) : true (DEV = PROD).
	BoostButtonReadyOnly = true,
	-- La même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	BoostButtonReadyOnlyDev = true,
	-- Cantin, 12/12 (jeu public : « elle doit se refermer même s'il y a quelqu'un à l'intérieur […] il va pouvoir sortir à
	-- partir de l'intérieur […] les autres gens ne puissent pas re-rentrer à l'intérieur : ils vont devoir casser la
	-- vitrine ») : la porte cassée d'une boutique de joueur se reconstruit à son heure normale même si un non-propriétaire
	-- est dedans (PvPService : le point d'attente de la reconstruction ne compte plus les intrus). Ceux qui sont dedans ne
	-- sont pas téléportés : ils sortent à pied à travers la vitre (ShopGlassExitThrough), un voleur chargé garde son objet ;
	-- celui qui est encore dedans à ce moment garde le droit de voler (présentoir, sol, sortie à travers la vitre, dépôt) tant
	-- qu'il n'en est pas sorti ; un intrus sorti, ou venu après, doit recasser la vitre (PvPService : Shop.Sealed et Inside). N'agit que si la traversée de la vitre vaut pour
	-- cette boutique (ShopGlassExit.LetsWalkOut : ShopGlassExitThrough allumé et boutique pas verrouillée), sinon l'ancienne
	-- attente. La réparation après l'éjection d'un intrus (coup du propriétaire) attend toujours que la boutique soit vide.
	-- Lu à chaque contrôle du point d'attente (4 fois par seconde). Allumé partout (DEV = PROD, Cantin 11/12) ; false =
	-- exactement comme avant.
	ShopGlassRebuildWithInside = true,
	-- La même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	ShopGlassRebuildWithInsideDev = true,
	-- L-770 3a (UI-013, Clément via Cantin, 12/12) : TreadmillGoalController pose BB_TreadmillGoal (vitesse de la zone suivante,
	-- barre ; « NEW ZONE » et compte à rebours quand tout est ouvert) au-dessus du panneau du tapis. Allumé partout (DEV = PROD) ;
	-- false = rien n'est posé. Modèle absent : rien.
	TreadmillGoalBoard = true,
	-- La même chose dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	TreadmillGoalBoardDev = true,
	-- L-772 (12/12, Clément, feu vert de Cantin) : panneau de zone « Strength … / Speed … » COUCHÉ au sol devant la vitre, au
	-- lieu du billboard BB_StoreInfo en hauteur, pour les magasins dont le ReqSignPoint porte Flat = true (Contract/Attributes.Flat ;
	-- StoreReqSignController, SignPose.placeFlat ; StoreInfoController se tait pour ces magasins). Demande aussi StoreReqSigns.
	-- Allumé partout (DEV = PROD) ; false = les panneaux comme avant (debout, BB_StoreInfo en hauteur).
	StoreReqSignFlat = true,
	-- La même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	StoreReqSignFlatDev = true,
	-- L-771 (Clément, feu vert de Cantin le 12/12) : zone 7 « Japan » (SHOGUN'S ARMORY, NINE TAILS SHRINE), pour la mise à
	-- jour du 18/12. Allumé (avec le catalogue v3) : Config/Rarities.ZoneOdds[7] (Épique, Légendaire, Mythique, Secret),
	-- Config/Zones[7] (vitesse, kit, PV, vigile, retour), les 12 objets Z7_ de Config/Items, le Renard à neuf queues compris
	-- (Secret de la zone 7), les colis BOX_Z7_<Rareté> (Shared/BoxModel), et la fin de map de la zone 7 (tag MapEnd, NextZoneService).
	-- Lu au chargement des modules (pas dans LiveFeatures.Hot) : pris au prochain serveur. L-1019 (Clément, oui de Cantin le
	-- 23/12) : ALLUMÉE AU DEV SEULEMENT, pour s'y promener et braquer ses deux magasins ; éteinte en PROD. La rue de Clément
	-- (ServerStorage/_ZonesAVenir/Zone_7) est posée dans la map au démarrage du serveur par ZoneMapService, qui ouvre aussi la
	-- fin de la zone 6. false = exactement le jeu d'avant (6 zones).
	-- Cantin 22/12 (docs/claude/notes/2026-12-22_calage_zones_7_a_12.md) : tout le reste de la zone 7 suit cet interrupteur, rien
	-- d'autre à coder le jour de l'allumage : tapis niveau 26 (Config/Upgrades), trail × 40 (Config/Cosmetics), vitrine
	-- cassable seul, seuil des annonces (Config/Announce). Plus de bonus × 3 par zone braquée (Cantin, 22/12 au soir).
	Zone7 = false,
	-- La même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	Zone7Dev = true,
	-- L-768 (VFX-005, essai 4 validé par Clément le 10/12 ; feu vert de Cantin le 12/12) : la mise en scène de l'ouverture
	-- du colis chez l'ouvreur (Reveal/UnboxCinema, Config/Unbox.Cinema) : rapprochement sous un halo blanc, orbite autour de
	-- l'objet, taille à l'écran qui pulse à chaque étape du poids, barres noires (UI_Unbox.BarTop / BarBottom), flashs
	-- teintés (UI_Unbox.Flash), secousses, assombrissement ; le texte de BB_Reveal vibre avec l'objet aux paliers. Client
	-- seul, décoratif. Lu au début de chaque ouverture et relu pendant (Config/LiveFeatures.Hot : coupé à chaud, tout est
	-- retiré). Allumé partout (DEV = PROD, Cantin 11/12, test T- à écrire) ; false = exactement l'ouverture d'avant.
	UnboxCamera = false,
	-- L-768 : la même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	UnboxCameraDev = false,
	-- Cantin (12/12) : Free Gift par CLAIM (avec GroupJoinGift allumé ; GroupGiftService, page GiftPage de UI_Rewards de
	-- Clément, RewardsController). Plus de don automatique : le joueur touche CLAIM, le serveur relit le groupe du studio
	-- tout de suite (membre seulement ; un like ne se vérifie pas, la carte LIKE n'est qu'une invitation côté client) et
	-- donne, une fois par profil (champ GroupGift ; l'ancien don automatique déjà reçu compte comme pris), ×2 de chance
	-- personnelle pendant 30 min de jeu (Rewards.GroupGift.Claim ; temps gardé dans le profil, décompté en ligne seulement),
	-- multipliée avec toutes les autres chances des ouvertures (Shared/OpenLuck, part Gift). GiftPage absente : bouton gris
	-- du code dans UI_Rewards. Lu au démarrage des services (pas dans LiveFeatures.Hot) : pris au prochain serveur. Allumé
	-- partout (DEV = PROD, Cantin 11/12) ; false = exactement le don automatique d'avant (un colis de la meilleure zone).
	GroupGiftClaim = true,
	-- La même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	GroupGiftClaimDev = true,
	-- 12/12 (décision de Cantin, demande de Clément) : bulles du tapis payantes dès ×10 (Config/Bubbles.Paid : ×10, ×20,
	-- ×50, ×100 en V0 ; un produit développeur par bulle, Config/Monetization.BubblesPaid, prix V0 19, 29, 49, 79). Un clic
	-- ouvre la fenêtre d'achat (BubbleService) ; le boost n'est donné qu'au reçu (MonetizationService, idempotent) et
	-- gardé dans le profil jusqu'à la prochaine seconde de tapis. Produit pas créé (Id 0) : la bulle n'apparaît pas (le
	-- tirage se fait sur les autres). Les ×2 à ×7 restent gratuites. Lu au chargement de Config/Monetization : pris au
	-- prochain serveur. Allumé partout (DEV = PROD, Cantin 11/12) ; false = exactement comme avant (×10 et ×20 gratuits).
	BubblesPaid = true,
	-- La même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	BubblesPaidDev = true,
	-- Cantin (12/12) : événement custom FirstHeistZone (RewardService) : temps de jeu cumulé au PREMIER objet volé dans un
	-- magasin PNJ de chaque zone et rangé sous antivol (ni cadeau, ni camion, fourgon, Fortune Tower, pluie, ni objet donné
	-- par l'admin), une fois par profil et par zone, renaissance comprise ; champs Zone, Rebirths, Origin (New / Old : profil
	-- qui avait déjà braqué avant le suivi). Profil : champ facultatif FirstHeists. Mesure seulement. Allumé partout (DEV =
	-- PROD, Cantin 11/12) ; false = rien envoyé ni écrit, exactement comme avant.
	FirstHeistEvent = true,
	-- La même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	FirstHeistEventDev = true,
	-- Cantin (12/12) : événement custom ToolBought (TelemetryService) : à chaque outil acheté à la boutique d'armes, le temps
	-- de jeu cumulé, l'outil, la plus haute zone atteinte et les renaissances (le prix reste dans la dépense d'économie Tool).
	-- Mesure seulement. Allumé partout (DEV = PROD, Cantin 11/12) ; false = rien envoyé, exactement comme avant.
	ToolBoughtEvent = true,
	-- La même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	ToolBoughtEventDev = true,
	-- Clément (12/12, L-806 : « quand on ouvre une boîte, le pirate ne doit pas nous attendre pour nous attraper. Il doit
	-- passer comme s'il ne nous voyait pas quand on est en ouverture de boîte. Mais après l'ouverture de boîte, il peut nous
	-- attraper ») : pendant l'ouverture d'un colis de rayon (attribut RevealProtected du Player, crochetage et cinématique,
	-- jusqu'à l'objet en main), le vigile de ronde de jour qui le suivait, courait vers lui ou le cherchait le lâche sur-le-
	-- champ et reprend sa ronde (ni trot ni course vers lui, ni recherche à sa place, ni « ! ») ; il ne le repère déjà plus
	-- pendant l'ouverture (vague 62). Fin de l'ouverture : tout reprend (grâce, repérage, poursuite, capture). Poursuite
	-- déjà en cours (états Wait et Chase) : inchangée, le vigile reste figé (Chase.WaitAfterReveal). Guard/UnboxBlind, lu à
	-- chaque contrôle (rallumable sans republier). Éteint en PROD (décision C2) ; false = exactement comme avant.
	GuardBlindDuringUnbox = true,
	-- La même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	GuardBlindDuringUnboxDev = true,
	-- L-807 (Clément et Cantin, 12/12) : échelle ×N Cash comme l'échelle Speed (Config/Monetization.CashTiers) : ×2 Cash
	-- (DoubleCash, 19 R$), puis les gamepasses CashTier4, CashTier8, CashTier16 (49, 99, 199 R$) ; le plus haut palier
	-- possédé compte seul (Monetization.CashMultiplier, revenus et pastille du HUD), une seule carte dans la boutique, celle
	-- du palier suivant. Allumé en PROD (true fait foi) ; false = ×2 Cash seul, exactement comme avant (paliers ni montrés ni
	-- comptés, même possédés).
	CashTiers = true, -- Cantin 13/12 : allumé en PROD à la prochaine publication (offres mises en vente juste après)
	-- L-807 : la même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	CashTiersDev = true,
	-- L-807 (ECO-001 section 4) : 5 packs de Speed en Robux (produits Speed10, Speed30, Speed60, Speed180, Speed480 : 19, 49,
	-- 79, 179, 399 R$), section BUY SPEED sous BUY CASH de la boutique Robux ; montant = minutes du tapis du joueur
	-- (Monetization.SpeedPackAmount), calculé par le serveur au reçu. Allumé en PROD (true fait foi) ; false = ni cartes ni
	-- section, reçus de ces produits gardés par Roblox (NotProcessedYet), exactement comme avant.
	SpeedPacks = true, -- Cantin 13/12 : allumé en PROD à la prochaine publication (offres mises en vente juste après)
	-- L-807 : la même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	SpeedPacksDev = true,
	-- L-804 (Clément, accord de Cantin, 12/12) : offre VIP (gamepass VIP, 249 R$) : +10 % de revenus (additionné à Premium),
	-- titre « VIP » au-dessus de la tête (Config/Titles, mis à l'achat s'il n'en montre aucun), tag [VIP] dans le chat
	-- (VipChatTagController), +10 s au verrou de la boutique (CurtainBonus, SkillTreeService.GetLockBonus). Allumé en PROD (true fait foi) ; false = carte VIP cachée, rien de tout ça, exactement comme avant.
	VIPPass = true, -- Cantin 13/12 : allumé en PROD à la prochaine publication (offres mises en vente juste après)
	-- L-804 : la même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	VIPPassDev = true,
	-- L-796 (Clément, 12/12) : l'invite E du propriétaire sur un objet sous antivol écrit « <Objet> - Unlocks in m:ss »
	-- (ObjectText, relu chaque dixième de seconde d'après UnlockAt, heure serveur). false = le nom seul, comme avant.
	LockTimeLeft = true,
	LockTimeLeftDev = true,
	-- L-786 point 2 (Clément) : l'onglet Tabs.TrailsTab de la boutique de trails est masqué à l'exécution quand les auras
	-- sont retirées (un seul onglet, Visible seulement, StarterGui inchangé). false = onglet visible, comme avant.
	TrailShopOneTab = true,
	TrailShopOneTabDev = true,
	-- L-793 (Clément, 12/12) : classements de vitesse et d'argent jusqu'au top 100 (Config/Leaderboard.Rows 10 -> 100) ; les
	-- panneaux dont List est une ScrollingFrame montrent les 100, les autres gardent 10 lignes. Éteint en PROD (décision C2) ;
	-- false = 10 lignes, comme avant.
	LeaderboardTop100 = true,
	LeaderboardTop100Dev = true,
	-- L-794 (Clément, 12/12) : le son des billets monte d'un cran à chaque plaque prise d'affilée (Config/CashFlash.PitchRamp),
	-- plafond, retour au ton de base après une pause. Éteint en PROD tant que Clément n'a pas testé ; false = son de plaque
	-- comme avant (hauteur 1 ± PitchJitter).
	CashPadPitchRamp = true,
	CashPadPitchRampDev = true,
	-- L-809 (Clément, 12/12 : « retirer le tic fort du tapis de course et laisser seulement le tic faible du ×4 / ×2 ») :
	-- le son Train_Gain des gains du tapis (Config/TreadmillFX GainPops.Sound et Rhythm.Sound), mis à Volume 0 par Clément
	-- dans le DEV v2256, n'est plus joué (GainController._gainSoundOff). Éteint en PROD (décision C2) ; false = comme avant.
	TreadmillGainSoundOff = true,
	-- La même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	TreadmillGainSoundOffDev = true,
	-- L-788 point 1 (Clément, 12/12) : la case de 1 h du temps de jeu donne un objet précis à environ 140M/s (Config/Rewards.
	-- PlaytimeFixedItem : Flying Saucer, zone 5, Épique, 156.25M/s, V0) au lieu du colis Épique de la meilleure zone ; sa ligne
	-- dit son nom et son revenu. Éteint en PROD (décision C2) ; false = comme avant.
	PlaytimeFixedItem = true,
	-- L-788 : la même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	PlaytimeFixedItemDev = true,
	-- L-792 points 1, 3 et 5 (Clément, 12/12) : page du temps de jeu polie : plus de « CLAIMED » écrit dans Timer d'une case prise
	-- (la coche de Claimed suffit), 15 min « Zone box », barre PlaytimePage.Progress (« NEXT GIFT IN m:ss », « GIFT READY! »,
	-- « ALL GIFTS UNLOCKED! »). Éteint en PROD (décision C2) ; false = comme avant.
	PlaytimePolish = true,
	-- L-792 : la même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	PlaytimePolishDev = true,
	-- L-795 point 1 (Clément 12/12, vu en PROD : « le vigile court à sa vitesse max dans le magasin, on ne peut pas lui
	-- échapper ») : un vigile de jour qui court après un joueur et qui est lui-même dans le volume Bounds d'un magasin PNJ
	-- (Shared/StoreZone) court au plus à la vitesse que le magasin impose au joueur (Balance.SafeZoneSpeed.WalkSpeed, lue
	-- comme StatsService), joueur encore dedans ou déjà sorti ; dehors, rien ne change (Guard/StoreSpeed.Match,
	-- GuardService._StoreCap). Lu à chaque pas (rallumable sans republier). Éteint en PROD (décision C2) ; false = comme
	-- avant, exactement.
	GuardStoreSpeedMatch = true,
	-- L-795 : la même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	GuardStoreSpeedMatchDev = true,
	-- L-789 (retour de Clément du 12/12 sur L-781, accord de Cantin) : à l'ouverture d'un colis, c'est la caisse qui
	-- grandit, pas l'objet. Avec la séquence (UnboxOpenSequence) et la révélation façon œuf (UnboxRevealGrow) : pendant la
	-- croissance du colis, la montée du poids par étapes (ressort, paliers, éclairs, halo, flashs et secousses de
	-- UnboxCamera) se joue sur le colis, qui blanchit et grandit en proportion de l'objet qu'il contient ; poids, classe de
	-- taille et « 1 IN X » sur BB_RevealCrate posé sur le colis ; un tout petit objet coupe la montée ; durée selon le
	-- poids, la taille et la rareté (Config/Unbox.Crate). L'objet révélé passe ensuite à sa taille sans étapes. Client seul,
	-- décoratif (Shared/UnboxPlan.crate*, Reveal/Unbox, RevealController, Reveal/RevealGrow) ; plafonds de la scène
	-- allongés d'autant (UnboxPlan.longest). Lu au début de chaque ouverture (Config/LiveFeatures.Hot). Éteint en PROD
	-- (décision C2) ; false = exactement l'ouverture de L-781.
	RevealOnCrate = false,
	-- L-789 : la même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	RevealOnCrateDev = false,
	-- L-797 (Clément, 12/12, pour ses vidéos) : boosts d'un admin pour UN joueur ciblé du panneau (section TargetBoostSection
	-- de UI_Admin ; AdminTargetService, Config/AdminTarget) : méga tirage (chance de sa prochaine ouverture × N), méga lock
	-- (porte de sa boutique verrouillée N s, même verrou du jeu éteint), méga force (vitrine PNJ cassée d'un coup pendant N s),
	-- titre donné pour la session. Admins de Config/Admin.UserIds seulement. Éteint en PROD (décision C2) ; false = commandes
	-- refusées, section cachée, aucune accroche n'agit, exactement comme avant.
	AdminTargetBoosts = true, -- Cantin 14/12 : « met en prod seulement le dernier panel admin »
	-- L-797 : la même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	AdminTargetBoostsDev = true,
	-- L-791 (Clément, 12/12 ; EVT-001, EVT-002) : admin abuse À THÈME, en plus de Features.AdminAbuse : un bouton par thème
	-- dans l'onglet ADMIN ABUSE (Config/AdminAbuse.Themes : CLOVERFALL, ×2 Luck), qui lance ses boosts et son décor chez
	-- chaque client (EventThemeController : fondu de l'Atmosphere, du ColorCorrection et de ColorShift_Top locaux, pluie
	-- d'icônes FX_Event_<Id> autour de la caméra, musique facultative ; jamais ClockTime, ni le mur de nuit, ni les vigiles),
	-- nom du thème dans la bannière ; messages MessagingService de format 3. Éteint en PROD (décision C2) ; false = ni
	-- bouton, ni décor, format 3 ignoré, exactement comme avant.
	AdminAbuseThemes = true, -- Cantin 14/12 : « met en prod seulement le dernier panel admin »
	-- L-791 : la même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	AdminAbuseThemesDev = true,
	-- L-786 point 1 (Clément 12/12 : « retirer le temps de recharge du verrou ») : plus de recharge de Lock.Cooldown (120) s
	-- après le verrou de la boutique ; seulement un trou de LOCK_GAP (30, V0 à confirmer par Cantin) s après sa fin, sans
	-- quoi un verrou relancé aussitôt rendrait la boutique imprenable (SkillTree.LockCooldown, lu à chaque verrou par
	-- SkillTreeService) ; « Recharges in 120s » retiré de la fiche Lock (au chargement). Éteint en PROD (décision C2) ;
	-- false = 120 s de recharge, exactement comme avant.
	LockNoCooldown = true,
	-- L-786 : la même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	LockNoCooldownDev = true,
	-- L-800 a (Clément 12/12, vu en PROD : « dès qu'un joueur commence à taper la vitre de ta boutique, il passe en rouge et
	-- le propriétaire peut le frapper ») : le marquage de L-605 (contour rouge chez le propriétaire seul, ShopMarkController ;
	-- batte du propriétaire partout tant que la marque dure, PvPService), sans le reste de L-605 (l'interdiction garde ses
	-- 60 s) ; marque de PvP.AttackerMarkDuration (20, V0) s après le dernier coup sur la porte (Services/PvP/ShopAttack).
	-- Éteint en PROD (décision C2) ; false = comme avant (ShopDefenseMark seul décide).
	ShopAttackerMark = true,
	-- L-800 a : la même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	ShopAttackerMarkDev = true,
	-- L-800 b (Clément 12/12 : « il est projeté très loin dans la map ») : le coup de batte du propriétaire sur un intrus, un
	-- casseur de sa porte ou un marqué (usage « Intruder ») le projette en ragdoll à PvP.DefenseFling.Distance (60, V0)
	-- studs environ, vers l'extérieur de la parcelle (BatService.Fling), au lieu de le laisser tomber sur place ; pas s'il
	-- porte un objet, ni s'il passe déjà à travers une vitre (GlassThrowService). Éteint en PROD (décision C2) ; false = comme avant.
	ShopDefenseFling = true,
	-- L-800 b : la même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	ShopDefenseFlingDev = true,
	-- L-800 d (Clément 12/12 : « on doit pouvoir verrouiller même quand la vitre est cassée ») : le verrou (LockShop) est
	-- accepté porte cassée ; il referme alors la porte (WindowService.Rebuild, PV max) : la fenêtre de vol se ferme et les
	-- non-propriétaires sont sortis, comme à toute reconstruction d'une boutique verrouillée (PvPService). Éteint en PROD
	-- (décision C2) ; false = « Your door is broken: you can't lock it now! », comme avant.
	LockBrokenDoor = true,
	-- L-800 d : la même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	LockBrokenDoorDev = true,
	-- L-801 (Clément 12/12, UPG-001 : « une liste en 3 onglets remplace l'arbre ») : le bouton Upgrades du HUD ouvre la liste
	-- UI_Upgrades (onglets Defense, Attack, Money ; UpgradesListController, repli gris du code tant que l'écran de Clément
	-- manque) au lieu de l'arbre UI_SkillTree ; Config/SkillTree : Category par nœud, Lock à 4 niveaux (60 à 150 s) sans
	-- renaissance, Offline Time à 4 niveaux (Config/Offline), premières marches adoucies (niveau 2 ÷ 4, niveau 3 ÷ 2) de
	-- Reinforced Door, Door Breaker, Door Repair et Box Luck. Lu au chargement (Config/SkillTree, Config/Offline). Le Lock
	-- reste soumis à Features.ShopLock. Éteint en PROD (décision C2) ; false = l'arbre et ses prix, exactement comme avant.
	UpgradesList = true,
	-- L-801 : la même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	UpgradesListDev = true,
	-- L-811 (Clément, 12/12, fiche ANA-001) : savoir quand et pourquoi le joueur quitte. TelemetryService (Telemetry/Quit)
	-- envoie SessionEnd, QuitAfter, TutorialStepTime, FirstUnbox, ReturnVisit et un battement SessionPulse toutes les
	-- Config/Telemetry.Quit.PulseInterval s, et écrit au départ les champs LastLeaveAt, LastMoment, LastPhase et FirstUnboxAt
	-- du profil. Rien ne change dans le jeu. Lu à chaque usage (rallumable sans republier). Éteint en PROD (V0 de la décision
	-- C2) ; false = rien d'envoyé ni d'écrit, comme avant.
	QuitAnalytics = true,
	-- L-811 : la même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	QuitAnalyticsDev = true,
	-- L-812 (Clément, 12/12) : un arbre et un buisson du décor du jardin du hub (tag WindSway, ENV_Nature_*) avaient un contour
	-- noir en Play. OutlineController refuse le décor (tag WindSway, nom ENV_Nature_*) et éteint puis vide tout Highlight de
	-- sa réserve qui vise autre chose qu'un élément suivi. false = comme avant.
	OutlineDecorFix = true,
	-- L-812 : la même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	OutlineDecorFixDev = true,
	-- L-824 (Clément, 12/12) : la première minute sans risque. Pendant son tuto (attribut TutorialStep > 0), le joueur n'a
	-- pas de batte (ToolService ne la donne pas, attribut BatHidden ; barre du bas et inventaire sans elle) : elle arrive
	-- à la fin du tuto. Et personne ne braque sa boutique (TutorialService.IsActive de la victime) : coups sur sa porte,
	-- prises au présentoir et au sol refusés, avec « This player is still in the tutorial! » (PvPService). Lu à chaque
	-- coup, prise ou changement d'étape. false = comme avant.
	TutorialSafe = true,
	-- L-824 : la même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	TutorialSafeDev = true,
	-- L-824 point 3 (Clément, 12/12 : les joueurs croient que la batte casse les vitres) : un coup de batte dans le vide
	-- devant la vitrine intacte d'un magasin PNJ affiche « Use your tool to break windows! » (Bat.Messages.UseTool), au
	-- plus une fois toutes les Bat.GlassHintInterval s (BatService). Ni dégâts ni arme changés. false = comme avant.
	BatGlassHint = true,
	-- L-824 : la même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	BatGlassHintDev = true,
	-- L-821 (Clément, 12/12 ; V0 du chef 13/12) : un nouveau joueur quitte au tuto, sur le tapis (étape 6), devant des offres
	-- payantes. Allumé : aucune offre payante tant que le tuto est en cours (attribut TutorialStep différent de 0) : plus de
	-- bulle payante du tapis (BubbleService), boutons ×2 Speed et ×N Speed du tapis et boosts du HUD cachés (HudMenuController,
	-- TreadmillTierButtonController), plus de fenêtre d'achat qui s'ouvre en entrant dans la zone de la caisse exclusive du
	-- hub (ExclusiveShowcaseController). Elles reviennent à la fin du tuto ; le bouton de la boutique Robux du menu reste, et
	-- le serveur ne change rien pour un achat demandé par le joueur. Lu à chaque usage (Monetization.TutorialNoPaidOffers).
	-- Éteint en PROD (décision C2) ; false = comme avant.
	TutorialNoPaidOffers = true,
	-- L-821 : la même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	TutorialNoPaidOffersDev = true,
	-- L-821 : à la fin de l'étape 6 du tuto (le tapis), une petite fête « +X Speed! » avec la Speed gagnée pendant l'étape
	-- (GainController, BB_Gain et pulsation du compteur existants, aucun visuel neuf). Lu à chaque fin d'étape. Éteint en PROD
	-- (décision C2) ; false = rien, comme avant.
	TutorialTrainCheer = true,
	-- L-821 : la même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	TutorialTrainCheerDev = true,
	-- L-827 (Clément, 12/12) : aux étapes 1 et 2 du tuto, un repère « SMASH! » rebondit sur la vitrine visée par la flèche
	-- (BB_SmashHint de Clément, sinon un repli ; TutorialGuideController, Config/Tutorial.SmashHint). Lu à chaque image
	-- (rallumable sans republier). Éteint en PROD (décision C2) ; false = rien, comme avant.
	TutorialSmashHint = true,
	-- L-827 : la même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	TutorialSmashHintDev = true,
	-- L-826 (décision de Clément, 12/12 : garder le geste et le montrer) : indice PlaceFloorItem du tuto (objet sous antivol à
	-- poser au sol de sa boutique), anneau qui pulse à l'endroit où le poser et, dans sa boutique, grosse invite « Put it down
	-- to unlock it! » avec le vrai geste (TutorialGuideController, Config/Tutorial.PlaceGuide). Lu à chaque passe. Éteint en
	-- PROD (décision C2) ; false = rien, comme avant.
	TutorialPlaceGuide = true,
	-- L-826 : la même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	TutorialPlaceGuideDev = true,
	-- Cantin, 13/12 (« la carte zZz Sleeping Guards, il faudrait que ça soit disponible ») : boost Robux « Sleeping Guards
	-- 60s » (Config/Boosts, clé SleepGuards : Ready = cet interrupteur, lu au chargement de Config/Boosts ; pris au prochain
	-- serveur). À l'achat, vigiles de jour, de nuit et policiers du serveur dorment 60 s (Guard/Sleep, GuardService), annonce
	-- à tous (MonetizationService.SleepGuards) ; sans recharge, un rachat remet les 60 s depuis l'achat (Cantin, 13/12).
	-- Éteint en PROD (décision C2) ;
	-- false = rien, comme avant (bouton caché, carte « Soon », reçu refusé).
	SleepGuardsBoost = true,
	-- La même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	SleepGuardsBoostDev = true,
	-- Cantin 13/12 (portail de nuit parfois vu ouvert ou entrouvert chez un joueur, renvoyé au spawn s'il passe) : chez
	-- chaque client, les pièces du mur de nuit (tag NightWall) posées en absolu à chaque image de la montée et de la
	-- descente (ClientMotionController.place), au lieu de Model:PivotTo qui décale une pièce arrivée en route (streaming,
	-- NightTeleportHome). Seulement avec NightWallClientMotion. Lu au démarrage du client. Éteint en PROD (décision C2) ;
	-- false = rien, comme avant.
	NightWallClientSync = true,
	-- Cantin 13/12 : la même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	NightWallClientSyncDev = true,
	-- Cantin (13/12 : « un texte qui apparaît pour l'armored van […] sauf qu'il n'apparaît pas ») : l'annonce « The armored
	-- van drives through the corridor in 60 s! » (et la bannière « Soon ») ne part que pour un départ qui se fera à l'heure
	-- (ArmoredVanService.LeavesOnTime) ; avant, elle partait aussi quand le fourgon devait attendre le jour suivant (fin du
	-- jour, nuit, alerte, camion), soit environ un départ sur deux. Départs et règles inchangés. Lu au démarrage du serveur.
	-- Éteint en PROD (décision C2) ; false = annonce à chaque départ, comme avant.
	ArmoredVanSpawnFix = true,
	-- Cantin 13/12 : la même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	ArmoredVanSpawnFixDev = true,
	-- Audit 13/12 (EV2, effet de bord de f3db0ddf) : le camion et le fourgon lancés par l'admin en ligne suivent les règles des
	-- départs automatiques : pas de camion pendant le fourgon, pas de fourgon pendant un camion, aucun véhicule la nuit ni
	-- pendant l'alerte ; le refus donne un message clair à l'admin. Éteint en PROD (décision C2) ; false = l'admin passe
	-- outre, comme avant.
	AdminEventGuards = true, -- Cantin 14/12 : « met en prod seulement le dernier panel admin »
	-- Audit 13/12 : la même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	AdminEventGuardsDev = true,
	-- Cantin 13/12 (audit, inventaire P2) : une arme gagnée par l'Index (Wrench zone 1, Sledgehammer zone 4) n'apparaissait dans
	-- l'inventaire et la boutique d'armes qu'au prochain achat ou à la reconnexion (IndexService.grantItem n'appelait pas
	-- ShopService.RefreshPlayer, comme le font RewardService et MonetizationService). Allumé : l'attribut OwnedTools est
	-- republié tout de suite après le don. Éteint en PROD (décision C2) ; false = comme avant.
	IndexToolRefresh = true,
	-- Cantin 13/12 : la même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	IndexToolRefreshDev = true,
	-- Audit 13/12 n° 8 (Cantin « fais tout ») : frappé à la batte puis attrapé par un vigile, ou l'inverse, le joueur ne
	-- reste plus figé (PlatformStand vrai jusqu'au Reset) : Guard/CatchRagdoll.Throw ne lance pas son ragdoll sur un joueur
	-- déjà au sol dans celui de la batte ou de la vitre (la capture garde étourdissement, objet, scène et poussée de secours),
	-- et BatService.busyReason refuse une cible encore au sol après une capture (CatchRagdoll.IsDown). Lu à chaque capture
	-- et à chaque coup de batte. Éteint en PROD (décision C2) ; false = les deux ragdolls l'un sur l'autre, comme avant.
	RagdollStateFix = true,
	-- Audit 13/12 n° 8 : la même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	RagdollStateFixDev = true,
	-- Cantin 13/12 (audit, inventaire I2x ; L-770 1a « écran vide ») : l'état de l'inventaire n'est envoyé au propriétaire que
	-- s'il change (InventoryService) et, si le client avait manqué le premier envoi, rien ne le lui renvoyait. Allumé : le
	-- client demande une fois, au démarrage, l'état courant (remote InventoryStateAsk) et le serveur le lui renvoie une
	-- fois par session. N'agit qu'avec OwnerInventoryState. Éteint en PROD (décision C2) ; false = comme avant.
	InventoryStateResend = true,
	-- La même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	InventoryStateResendDev = true,
	-- Audit 13/12 n° 7 (décision de Cantin) : le propriétaire d'une boutique peut frapper à la batte un joueur encore dans son
	-- tuto quand il se défend (BatService : usages Defend, son voleur, et Intruder, intrus de sa boutique). Thief et Box : la
	-- cible en tuto reste protégée. Lu à chaque coup. Éteint en PROD (décision C2) ; false = toute cible en tuto refusée, comme avant.
	TutorialDefendAllowed = true,
	-- Audit 13/12 n° 7 : la même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	TutorialDefendAllowedDev = true,
	-- Cantin 13/12 (audit, récompenses E9) : une erreur pendant le don d'une récompense de quête notait la quête réclamée sans
	-- rien donner. Allumé : si le profil n'a pas changé (Shared/SilentFailFix.Mark), la quête n'est pas notée, le joueur est
	-- prévenu et peut réclamer de nouveau ; don passé en partie : noté comme avant. Éteint en PROD (décision C2) ; false = comme avant.
	QuestClaimRetry = true,
	-- Cantin 13/12 : la même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	QuestClaimRetryDev = true,
	-- Cantin 13/12 (audit, sécurité X2) : ClaimGroupGift relisait le groupe à chaque clic (jusqu'à 360 lectures par minute).
	-- Allumé : un CLAIM refusé (pas membre) garde sa réponse 10 s, les clics suivants reçoivent le même message sans lecture
	-- (un joueur qui rejoint le groupe attend au plus 10 s). Éteint en PROD (décision C2) ; false = une lecture par clic.
	GroupGiftClaimCache = true,
	-- Cantin 13/12 : la même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	GroupGiftClaimCacheDev = true,
	-- Cantin 13/12 (audit, événements EV7) : si l'abonnement MessagingService échoue au démarrage (AdminAnnounceService,
	-- CrossServerAnnounce), le serveur ne recevait plus d'annonce jusqu'à sa fermeture. Allumé : l'abonnement est relancé toutes
	-- les 60 s jusqu'à ce qu'il passe. Éteint en PROD (décision C2) ; false = comme avant.
	AnnounceResubscribe = true,
	-- Cantin 13/12 : la même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	AnnounceResubscribeDev = true,
	-- Audit 13/12 (X1, sécurité) : un non-admin qui envoie des commandes d'admin en rafale remplissait le journal AdminLog_v1
	-- (une ligne par tentative, clé du jour coupée à LogMaxPerKey) et en chassait les lignes des vrais admins sur tous les
	-- serveurs. Allumé : au plus une ligne (et un warn) par joueur et par minute et par serveur (Admin.ProdSafety.DenyLogSeconds,
	-- avec le nombre de tentatives passées sous silence), et quand la file ou la clé du jour est pleine, les lignes de non-admins
	-- partent avant celles des admins. Éteint en PROD (décision C2) ; false = une ligne par tentative, comme avant.
	AdminDenyLogThrottle = true, -- Cantin 14/12 : « met en prod seulement le dernier panel admin »
	-- Audit 13/12 : la même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	AdminDenyLogThrottleDev = true,
	-- Audit 13/12 (K4, config) : un interrupteur changé par la commande /feature (LiveFeaturesService) ne laissait qu'un print.
	-- Allumé : une ligne « Feature » (qui, quel interrupteur, quelle valeur) va aussi dans le journal durable AdminLog_v1
	-- (PROD réelle seulement, comme les autres commandes) ; la commande n'est jamais bloquée. Éteint en PROD (décision C2) ;
	-- false = print seulement, comme avant.
	AdminFeatureLog = true, -- Cantin 14/12 : « met en prod seulement le dernier panel admin »
	-- Audit 13/12 : la même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	AdminFeatureLogDev = true,
	-- Audit 13/12 (X3, sécurité) : en PROD, toute commande de la section TargetBoost passait sans figurer dans la liste blanche
	-- (Admin.ProdSafety.Allowed). Allumé : plus d'exception par section, seuls les Id listés passent (les 4 d'aujourd'hui y
	-- sont). Comportement identique aujourd'hui ; AdminAbuse et Announce gardent leur exception (L-856 : AdminAbuseHere aussi ;
	-- GiveCash et GiveSpeed, panneau v5 allumé, passent pour les seuls admins de Admin.UserIds, Admin.PanelV5.ProdGive). Éteint
	-- en PROD (décision C2) ; false = l'exception de section, comme avant.
	AdminAllowedExact = false,
	-- Cantin 13/12 (audit tuto, T2) : tuto v3, un joueur qui a cliqué « Passer » à l'étape 5 arrivait à l'étape 7 sans rien
	-- d'exposé : « Step on the green pad to collect! » sans flèche ni plaque, l'objet resté au sol oublié. Allumé : quand
	-- l'argent manque et que rien n'est exposé, l'étape 7 reprend le guidage de l'étape 5 (TakeUnlocked, DisplayUnlocked,
	-- PlaceItem). Éteint en PROD (décision C2) ; false = comme avant.
	TutorialStep7Guide = true,
	-- Cantin 13/12 : la même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	TutorialStep7GuideDev = true,
	-- Cantin 13/12 (audit tuto, T5) : « Sneak into the store! » visait un magasin ouvert par un autre joueur dont le chrono
	-- était fini : StoreNoLateEntry refoule le joueur en tuto. Allumé (avec StoreNoLateEntry) : un tel magasin, où le joueur
	-- n'est pas, n'est plus une cible du tuto (HeistEndsAt passé, attribut StealthStore autre). Éteint en PROD (décision C2) ;
	-- false = comme avant.
	TutorialStoreClosedSkip = true,
	-- Cantin 13/12 : la même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	TutorialStoreClosedSkipDev = true,
	-- Audit du 13/12 (tapis, P1 ; « fais tout » de Cantin) : bulle payée (×10 à ×100) dont le joueur quitte le tapis avant
	-- la fin de ses crédits (saut, mort, sortie par un service ou une renaissance, départ du jeu) : les crédits pas versés
	-- reviennent en tête de PaidBubbleBoosts du profil ({ Multiplier, At, Credits }) et sont versés à la prochaine séance,
	-- une seule fois (BubbleService, à la fin de séance de TrainingService). Bulles gratuites inchangées (rien de rendu).
	-- Lu à chaque fin de séance. Éteint en PROD (décision C2) ; false = le reste est perdu, comme avant.
	PaidBubbleKeep = true,
	-- Audit du 13/12 : la même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	PaidBubbleKeepDev = true,
	-- Cantin 13/12 (audit, décision n° 5) : les colis du camion et du fourgon d'une zone ne donnent que les raretés que
	-- cette zone peut donner, comme les rayons des magasins PNJ (avant : un Secret de la zone 6 sortait en zones 1 à 5,
	-- 3 % d'une caisse Légendaire du camion de zone 5). Lu par StoreHeistService.drawShelfContent (VehicleZoneRarity)
	-- à chaque tirage : un Secret ou une Divine que la zone n'a pas (Rarities.Allows) descend à la rareté en dessous.
	-- Éteint en PROD (décision C2) ; false = comme avant.
	VehicleBoxZoneRarity = true,
	-- Cantin 13/12 : la même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	VehicleBoxZoneRarityDev = true,
	-- Audit du 13/12 (achats, I2 ; « fais tout » de Cantin) : la fenêtre d'achat ×2, ×4 ou ×8 Server Luck ouverte par le
	-- serveur (remote PromptServerLuck, MonetizationService onPromptServerLuck) ne l'est que si la règle Roblox des objets
	-- payants au hasard, lue par le serveur (PolicyService, PaidRandomPolicy), dit « allowed » : jamais pour un compte
	-- restreint ou dont la règle est encore illisible (même règle que les reçus, les tours de roue et la carte du client).
	-- L'escalier L-731 passe d'abord (son message est inchangé). Lu à chaque demande (pris au prochain serveur). Éteint en
	-- PROD (décision C2) ; false = fenêtre ouverte sans lire la règle, comme avant.
	ServerLuckPolicyServer = true,
	-- Audit du 13/12 : la même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	ServerLuckPolicyServerDev = true,
	-- Audit du 13/12 (achats, I1 ; « fais tout » de Cantin) : dans le don d'un pack d'argent, du pack de départ et d'une
	-- Server Luck (MonetizationService grantCashPack, grantStarterPack, grantServerLuck), l'effet qui ne se refait pas
	-- (argent, tranche de chance) est le dernier pas qui peut lever une erreur : l'outil du pack de départ (sans double) avant,
	-- boost, télémétrie, publication et annonce après, protégés. Une erreur là n'est qu'un avertissement : le don ne passe
	-- plus en PendingGrants pour être redonné en entier (argent ou chance en double). Lu à chaque don (pris au prochain
	-- serveur). Éteint en PROD (décision C2) ; false = l'ordre d'avant, comme avant.
	GrantEffectLast = true,
	-- Audit du 13/12 : la même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	GrantEffectLastDev = true,
	-- Audit du 13/12 (achats, M1 ; « fais tout » de Cantin) : le message « +X Speed added! » d'un pack de Speed
	-- (MonetizationService.SpeedPacks.grant) montre la Speed affichée, × le trail équipé (StatsService.GetTrailMultiplier),
	-- comme la carte de la boutique (RobuxShopController : SpeedPackGain × TrailMultiplier) ; la Speed donnée ne change pas.
	-- Lu à chaque don (pris au prochain serveur). Éteint en PROD (décision C2) ; false = montant brut, comme avant.
	SpeedPackMessageFix = true,
	-- Audit du 13/12 : la même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	SpeedPackMessageFixDev = true,
	-- Audit 13/12 n° 9 (casseur bloqué « greedy ») : « un seul braquage à la fois » suit la règle écrite en tête de
	-- StoreHeistService : le magasin d'un casseur ne compte plus comme braquage en cours une fois son chrono HEIST fini
	-- (ChronoOver), même encore ouvert parce qu'un autre joueur est dedans (StoreStealth). Avant : le casseur jamais entré
	-- était refusé (« Easy there, greedy! ») sur toutes les autres vitrines PNJ tant que l'autre restait dedans. Lu à chaque
	-- coup sur une vitrine PNJ (StoreHeistService.otherHeist) et à chaque pas (Heist/HeistStores.Ids, ce que sait le client).
	-- Éteint en PROD (décision C2) ; false = comme avant.
	HeistGreedyFix = true,
	-- Audit 13/12 n° 9 : la même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	HeistGreedyFixDev = true,
	-- Audit 13/12 n° 10 (inventaire plein) : un colis (rayon PNJ, ou rayon d'événement : camion, fourgon, Fortune Tower) ne
	-- s'ouvre plus quand l'inventaire d'objets est plein (DisplayService.HasInventoryRoom, le contrôle d'UnboxService.stowItem
	-- à l'arrivée en zone safe) : « Your inventory is full: make room before opening a box. », au début comme à la fin du
	-- maintien (StoreHeistService.FullGuard). Avant : l'ouverture se faisait, puis l'objet était perdu en zone safe. Lu à
	-- chaque ouverture. Éteint en PROD (décision C2) ; false = comme avant.
	UnboxFullInventoryGuard = true,
	-- Audit 13/12 n° 10 : la même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	UnboxFullInventoryGuardDev = true,
	-- Audit 13/12 (n° 5, lot L6a) : le record « Most money/s » et le classement de la semaine gardaient un boost qui venait
	-- de finir (×2 argent, événement, admin abuse) ou le bonus d'un ami qui venait de partir : LeaderboardService divisait
	-- l'attribut Income, remis au plus une fois par seconde, par le facteur du moment lu en direct. Allumé : le revenu affiché
	-- est recalculé au même instant que ce facteur (LeaderboardService.recordIncome, lu à chaque calcul du record). Les
	-- records déjà gonflés restent (décision de Cantin). Éteint en PROD (décision C2) ; false = l'attribut, comme avant.
	LeaderboardIncomeNow = true,
	-- Audit 13/12 : la même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	LeaderboardIncomeNowDev = true,
	-- Cantin 13/12 (décision n° 1 de l'audit, sa règle du 02/12 « un cadeau ne fait jamais monter ») : la roue et les quêtes
	-- (Prize/Grant, lots Box et ZoneBox) et les codes « Item » (CodeService) prennent la zone de leurs cadeaux d'après la plus
	-- haute zone braquée (BestHeistZone), comme RewardService (HeistZoneReference), et plus d'après la meilleure zone des
	-- objets possédés (cadeaux compris). Lu à chaque don. Les objets déjà donnés restent. Éteint en PROD (décision C2) ;
	-- false = comme avant.
	GiftZoneFromHeist = true,
	-- Cantin 13/12 : la même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	GiftZoneFromHeistDev = true,
	-- Cantin 13/12 (décision n° 9 de l'audit) : Night et Day retirés des événements du monde permis en ligne
	-- (Config/Admin.OnlineEvents : Truck, Van) ; hors de Studio, NightCycleService.SkipTo les refusait toujours, avec le faux
	-- message « Day/night cycle is off. ». En PROD, leurs boutons sont cachés ; Studio garde son raccourci. Lu au chargement
	-- de Config/Admin. Décision n° 11 : le départ du fourgon blindé qui attend ne dit plus « The armored van waits for
	-- daylight. » de jour : « The armored van comes back after the night. » s'il ne partira qu'après la nuit, sinon « The
	-- armored van leaves in a few seconds. » (juste après l'aube) ; lu à chaque départ en attente (ArmoredVanService.step).
	-- Éteint en PROD (décision C2) ; false = Night et Day dans la liste en ligne et « waits for daylight », comme avant.
	AdminEventCleanup = true, -- Cantin 14/12 : « met en prod seulement le dernier panel admin »
	-- Cantin 13/12 : la même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	AdminEventCleanupDev = true,
	-- Cantin 13/12 (décision n° 10 : l'événement Luck Rush n'est pas retiré, il retrouve son effet) : l'événement live LUCK ×3
	-- (Config/LiveEvents, LuckRush, ShelfLuck = 3) multiplie de nouveau par 3 la chance des ouvertures de colis des magasins
	-- PNJ (perdu à la vague 62 ; camion et fourgon l'avaient gardé). Config/ShelfOpen.Reveal.EventLuck = true : StoreHeistService
	-- (startReveal) et la vue des chances (ChanceDetails) lisent LiveEventShelfLuck, qui comprend le boost Luck de l'admin abuse,
	-- à la place d'AdminAbuseShelfLuck. Lu au chargement de Config/ShelfOpen. Éteint en PROD (décision C2) ; false = comme avant.
	LuckRushEffect = true,
	-- Cantin 13/12 : la même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	LuckRushEffectDev = true,
	-- Audit du 13/12 (tapis P3, décision de Cantin n° 8) : une bulle GRATUITE prise pendant un boost payé (×10 à ×100) ne le
	-- relance plus (5 crédits au lieu de 3) : elle est prise, annoncée, puis attend la fin du boost payé et s'applique alors
	-- normalement (BubbleService). Le boost payé donne exactement ce qui est vendu. Lu à chaque prise. Éteint en PROD
	-- (décision C2) ; false = la plus forte garde la place et le compte repart, comme avant.
	FreeBubbleWaitsPaid = true,
	-- Audit du 13/12 : la même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	FreeBubbleWaitsPaidDev = true,
	-- Audit 13/12 (sauvegardes S1 cause 2, lot L6c) : un objet rapporté d'un braquage (magasin PNJ, camion, fourgon, Fortune
	-- Tower, pluie d'objets) est sauvegardé tout de suite à son arrivée en zone safe (UnboxService.stowItem,
	-- DataService.Save : une écriture en tâche de fond, avec le braquage compté et ce qu'écrivent l'Index, les quêtes et les
	-- récompenses du rangement), au lieu d'attendre la sauvegarde automatique (5 min) : un serveur qui plante ou une session
	-- reprise ailleurs ne le perd plus. Lu à chaque rangement. Éteint en PROD (décision C2) ; false = comme avant.
	StowSaveNow = true,
	-- Audit 13/12 (lot L6c) : la même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	StowSaveNowDev = true,
	-- Décision n° 3 de Cantin (13/12, audit achats I4) : un rachat de ×3 Luck (Luck3) pendant une dose AJOUTE 30 min au temps
	-- qui reste (MonetizationService grantPersonalLuck : fin = la plus tardive de maintenant et de la fin en cours, + 30 min ;
	-- facteur toujours ×3, sans plafond) ; avant, la dose repartait de 30 min et le reste payé était perdu. Lu à chaque don.
	-- Éteint en PROD (décision C2) ; false = comme avant.
	Luck3Stack = true,
	-- Décision n° 3 : la même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	Luck3StackDev = true,
	-- Décision n° 13 de Cantin (13/12, audit achats I3) : un gamepass déjà payé garde son effet quand sa vente est coupée.
	-- CashTiers, TrainingTiers et VIPPass ne décident plus que de la vente : un palier ×4 à ×16 Cash ou ×8 à ×64 Speed possédé
	-- compte toujours (Config/Monetization CashMultiplier, TrainingMultiplier), le VIP possédé garde revenu, titre, tag et
	-- verrou (Monetization.VIP.Live) ; RobuxShop coupé : rien n'est vendu, mais la possession est lue à l'arrivée et les
	-- accroches des gamepasses sont branchées (MonetizationService.Init, hasPass). Lu au chargement (pris au prochain
	-- serveur), comme ces interrupteurs. Éteint en PROD (décision C2) ; false = couper la vente retire l'effet, comme avant.
	PaidEffectKept = true,
	-- Décision n° 13 : la même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	PaidEffectKeptDev = true,
	-- Décision n° 4 de Cantin (13/12, audit économie E3) : les gains en « minutes de revenus » (récompenses de RewardService,
	-- packs d'argent Robux ; roue et quêtes par Prize/Grant.CashAmount) ne comptent plus les multiplicateurs temporaires
	-- (boost ×2 argent, potion Money, événement live dont le ×2 du samedi, admin abuse), comme le hors ligne et le classement :
	-- revenu ÷ MonetizationService.GetRewardTemporary ; les permanents (×N Cash, VIP, Premium, amis) restent. Les écrans
	-- (boutique Robux, récompenses) lisent le même revenu (attribut RewardIncome). Lu à chaque gain et chaque seconde
	-- (attribut). Éteint en PROD (décision C2) ; false = temporaires comptés, comme avant.
	RewardIncomeNoTemp = true,
	-- Décision n° 4 : la même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	RewardIncomeNoTempDev = true,
	-- Cantin 14/12 (« pas censé avoir 2 bulles en même temps, c'est une bulle par écran à chaque fois ») : aucune bulle du tapis
	-- n'apparaît pendant le bonus d'une bulle, gratuite ou payée, ni quand un boost payé attend d'être appliqué ; la suivante
	-- vient Bubbles.SpawnMin à SpawnMax s après la fin du bonus (BubbleService.stepPlayer). Lu à chaque passage. Éteint en
	-- PROD (décision C2) ; false = une bulle peut apparaître pendant un bonus, comme avant.
	BubbleNoneDuringBoost = true,
	-- Cantin 14/12 : la même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	BubbleNoneDuringBoostDev = true,
	-- Décision de Cantin du 14/12 (« la 4, oui, tu corriges » ; audit 13/12 n° 10, suite) : un objet porté n'est plus jamais
	-- perdu à cause d'un inventaire plein. (1) Prise refusée, inventaire plein (DisplayService.HasInventoryRoom), au début
	-- comme à la fin du maintien : objet sorti sur un rayon PNJ ou d'événement (GrabItem : camion, fourgon, Fortune Tower) et
	-- objet au sol (GrabDropped : coup de batte, capture, voleur frappé, pluie d'objets ; sauf le propriétaire qui reprend
	-- son objet volé) ; « Your inventory is full: display or sell an item first. », au plus un par 3 s ; l'objet reste où il
	-- était (le vol chez un joueur refusait déjà). (2) Inventaire rempli pendant le portage : l'objet est rangé quand même à
	-- l'arrivée (UnboxService.stowItem) ou au dépôt chez soi (PvPService), au-delà de Balance.Display.InventoryMax ; le
	-- plafond bloque toujours les prises suivantes. Lu à chaque prise et chaque arrivée. Éteint en PROD (décision C2) ;
	-- false = comme avant (objet rendu à son rayon ou à sa victime à l'arrivée).
	CarryNeverLost = true,
	-- Décision du 14/12 : la même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	CarryNeverLostDev = true,
	-- L-823 (Clément 12/12, accepté par Cantin le 14/12 : un joueur sorti rentrait dans une boutique verrouillée) : le
	-- droit de traverser la vitre d'une boutique (Shared/ShopGlassExit, ShopGlassExitController) ne vaut plus que dans le sens
	-- de la sortie : un joueur sorti qui revient vers la vitre le perd (ShopGlassExit.LatchOut, ReturnSlack), et un verrou
	-- ou une interdiction le lui retire ; pendant la sortie, la vitre est suivie à chaque image. Le méga lock d'un admin
	-- (AdminTargetService) referme aussi une porte cassée, comme le verrou porte cassée (L-800 d). Lu à chaque tour. Éteint
	-- en PROD (décision C2) ; false = exactement comme avant.
	ShopLockNoReentry = true,
	-- L-823 : la même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	ShopLockNoReentryDev = true,
	-- L-828 point 2 (Cantin, 14/12) : un joueur qui passe sous le sol de la map (Config/AntiCheat.FallMinY - FallMargin) est
	-- remis à son dernier point au sol, vivant, avec ce qu'il porte, une ligne du journal serveur par chute (AntiCheatService ;
	-- suppose Features.AntiCheat). false = exactement comme avant. Éteint en PROD (règle C2) ; allumé dans le DEV.
	FallSafetyNet = true,
	FallSafetyNetDev = true,
	-- Clément 12/12, accepté par Cantin le 14/12 (L-816 : « ça sert à rien, ça gâche ») : à l'encaissement d'une plaque de sa
	-- boutique, le gros « +$X » (BB_Gain) qui s'accumule au milieu de l'écran n'est plus créé (GainController.cashGain). Le
	-- compteur qui défile et son sursaut, les billets et le son de la plaque (L-794) restent. Lu à chaque encaissement. Éteint
	-- en PROD (décision C2) ; false = le « +$X » comme avant.
	CollectCashFlyOff = true,
	-- Clément 12/12 : la même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	CollectCashFlyOffDev = true,
	-- L-843 point 2 (Clément, accepté par Cantin le 14/12) : la roue (UI_Wheel) et les récompenses (UI_Rewards), ouvertes
	-- quand le joueur est dans leur zone du hub (WheelZone, RewardsZone), se ferment toutes seules quand il en sort (au-delà de
	-- Config/Hub.ExitMargin), comme le pawn shop et la boutique de trails (WheelController, RewardsController). Ouvertes
	-- ailleurs (bouton du HUD loin de la zone) : rien ne change. Lu à l'ouverture. Éteint en PROD (décision C2) ; false = les
	-- écrans restent ouverts quand on sort de la zone, comme avant.
	WheelRewardsCloseOnLeave = true,
	-- L-843 point 2 : la même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	WheelRewardsCloseOnLeaveDev = true,
	-- L-860 (Clément 13/12, accepté par Cantin le 14/12 ; avec GroupJoinGift et GroupGiftClaim allumés) : le CLAIM du cadeau du
	-- groupe donne l'objet fixe Config/Rewards.GroupGiftItem (Golden Reindeer, Z3_RenneDore) à la place du ×2 LUCK, par le
	-- même chemin que l'objet fixe du temps de jeu (RewardService.Grant, Kind « Item », L-788) : inventaire plein, rien de
	-- noté, CLAIM encore possible. Textes de la page : Config/Rewards. Lu au démarrage (pris au prochain serveur). Touche une
	-- récompense : éteint en PROD jusqu'au test humain (décision C2) ; false = ×2 LUCK pendant 30 min, comme avant.
	GroupGiftItem = true,
	-- L-860 : la même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	GroupGiftItemDev = true,
	-- L-858 (13/12, demande de Clément acceptée par Cantin) : catégorie bug ou idée sur l'écran de la boîte aux lettres
	-- (BugButton, IdeaButton de UI_Feedback). Le client met un préfixe exact (« [BUG] », « [IDEA] ») devant le texte, le
	-- serveur le valide (faux ou inconnu : refusé), l'enlève et range « kind » dans l'entrée de Feedback_v1 ; « /feedback »
	-- l'affiche. Lu au démarrage (FeedbackService, FeedbackController) : pris au prochain serveur. Sans effet si FeedbackBox est
	-- éteint. Éteint en PROD (décision C2) ; false = texte brut sans préfixe et entrées sans « kind », comme avant.
	FeedbackKind = true,
	-- L-858 : la même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	FeedbackKindDev = true,
	-- L-851 (Clément 13/12, UI-016 v4 validée) : chaque boost (admin abuse, événement live, chance du serveur) = un ruban sans
	-- fond de 10 s en haut, puis une pastille (icône + ×N) en bas à droite avec sa bulle (EventPillsController) ; le carré
	-- « SPEED WEEKEND » et la bannière de Clément ne montrent plus que le fourgon. Éteint = la bannière d'aujourd'hui.
	EventPillsV4 = true,
	-- L-851 : la même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	EventPillsV4Dev = true,
	-- L-835 (Clément, 12/12, PROD) : l'offre « ×N SPEED » du tapis est dans la colonne de droite du HUD, sous DisplayedButton
	-- (SpeedBoostButton), seulement pendant une séance au tapis ; plus de billboard vert sous le panneau du tapis, et aucun
	-- bouton de gamepass ailleurs (HudMenuController, TreadmillTierButtonController). Allume ce qui touche les achats : test
	-- humain d'abord (décision C2). Éteint en PROD ; false = comme avant (billboard et bouton partout où le pass est en vente).
	OffersUnderDisplay = true,
	-- L-835 : la même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	OffersUnderDisplayDev = true,
	-- L-825 (Clément, 12/12, en PROD : des joueurs sautent par-dessus le tapis et retombent sur la console sans monter) : la zone
	-- d'un tapis est sa UseZone (anneau au sol TreadmillRing, L-844) ; y entrer par n'importe quel côté, console comprise, en
	-- retombant d'un saut ou par le haut, fait monter et courir tout de suite, sans condition de bord ni de hauteur de la bande
	-- (Shared/TrainingZone.zoneEnter). Seul le propriétaire monte ; la descente volontaire bloque comme avant. Lu à chaque
	-- contrôle. Éteint en PROD (décision C2) ; false = EntryEdges (côtés et arrière) et le cercle d'L-608, exactement comme avant.
	TreadmillZoneEnter = true,
	-- L-825 : la même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	TreadmillZoneEnterDev = true,
	-- L-843 point 1 (retours PROD de Clément du 12/12, accord de Cantin du 14/12 ; Reveal/UnboxCinema, RevealController,
	-- Config/Unbox.Cinema.V2) : mise en scène de l'ouverture v2, avec UnboxCamera : la caisse cadrée de près tant qu'elle
	-- vit, puis l'objet (distance au plus Cinema.V2.Distance.Max) ; orbite d'un seul sens bornée, aucune en magasin
	-- étroit ; secousses verticales seules, plus courtes ; l'objet ne tourne plus ; plus de halo à disques (un flash plein
	-- écran) ; Grow et Top de la montée sur la caisse (L-789) ne prennent plus la place de ceux de l'objet. Client seul,
	-- décoratif ; lu au début de chaque ouverture (Config/LiveFeatures.Hot). Première minute (décision C2) : éteint en PROD
	-- jusqu'au test de Clément ; false = exactement la mise en scène de L-768.
	UnboxCinemaV2 = false,
	-- L-843 : la même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	UnboxCinemaV2Dev = false,
	-- Cantin 14/12 (« oui pour règle cadeau ») : le colis du fourgon blindé et celui du classement de la semaine prennent la
	-- zone de la règle des cadeaux (la plus haute zone braquée, BestHeistZone ; HeistZoneReference allumé) au lieu de la
	-- meilleure zone des objets possédés (ArmoredVanService.bestZone, WeeklyLeaderboardService.bestZone). Lu à chaque don.
	-- Éteint en PROD (décision C2) ; false = meilleure zone des objets, comme avant.
	GiftZoneVanWeekly = true,
	-- Cantin 14/12 : la même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	GiftZoneVanWeeklyDev = true,
	-- L-832 (décisions de Cantin, 13 et 14/12) : boost Robux « Invisible » (Config/Boosts, clé Invisible ; gardé en plus de
	-- Sleeping Guards), acheté par la carte « Invisible 2min » de l'onglet Boosts de la boutique Robux, aucun bouton à l'écran.
	-- À l'achat, le joueur est invisible 120 s pour les autres joueurs (avatar, nom et titre cachés chez eux,
	-- InvisibleController) ET pour les vigiles, policiers et conducteurs (Guard/Invisible) tant qu'il ne tient ni ne porte
	-- d'objet ; le contour rouge d'attaquant le montre ; sans recharge, un rachat remet les 120 s (InvisibleService,
	-- MonetizationService.Invisible). Lu au chargement de Config/Boosts (pris au prochain serveur) ; vendu seulement avec un
	-- produit créé (Id ≠ 0). Éteint en PROD (décision C2) ; false = rien, comme avant (ni carte, ni effet, reçu refusé).
	InvisibleBoost = false,
	-- L-832 : la même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	InvisibleBoostDev = false,
	-- L-856 et L-843 point 5 (Clément, accord de Cantin 14/12 ; UI-019 v5) : panneau admin v5. Allumé : onglet THEMES à part, lignes
	-- de l'admin abuse (multiplicateur et durée par boost, un seul LAUNCH, THIS SERVER ou ALL SERVERS : commande AdminAbuseHere),
	-- STATS avec les niveaux de base en − / +, GIVE en un appui, EVENTS avec leur état, RESET par poste (commande ResetStat,
	-- confirmation en tapant RESET), annonces façon chat (UI_AnnounceChat) et portée de l'annonce, un seul onglet entouré ; Cantin
	-- 14/12 : dons d'argent et de vitesse permis en PROD aux admins de Config/Admin.UserIds, au journal (Admin.PanelV5.ProdGive).
	-- Éteint en PROD (décision C2 : argent, test humain d'abord) ; false = le panneau d'avant (AdminAbuseHere et ResetStat refusées,
	-- dons d'argent et de vitesse refusés en PROD).
	AdminPanelV5 = true, -- Cantin 14/12 : « met en prod seulement le dernier panel admin »
	-- La même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	AdminPanelV5Dev = true,
	-- L-858 (Clément, 13/12) : plaque des boutiques des joueurs retirée (PlotDoor.NameSign, Header, LabelGui_Front) ; lu à l'Init
	-- de PlotService (setupSign) : allumé, il ne cherche, ne crée et n'écrit plus rien sur la plaque, avec ou sans elle (le nom, le
	-- revenu et la vie de la porte restent dans BB_ShopInfo). Éteint en PROD tant que les plaques ne sont pas retirées des places ;
	-- false = comme avant (OwnerSign créé, avertissement si la plaque manque).
	-- L-969 (Cantin et Clément, 18/12) : Clément a remis l'enseigne d'origine (PlotDoor.NameSign.LabelGui_Front.OwnerName, DEV v2780) : on réécrit le nom.
	PlotSignRemoved = false,
	-- La même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	PlotSignRemovedDev = false,
	-- L-842 (Clément, 12/12) : refus « inventaire plein » au moment où le joueur essaie de prendre ou de recevoir un objet
	-- (colis ouvert, objet au sol ou de rayon d'événement, vol, rangement en zone safe, récompense, quête, roue, cadeau,
	-- reprise d'un présentoir) : le serveur envoie son Notify avec le genre « InventoryFull » au lieu de « Warning »
	-- (Shared/InventoryFullAlert.KindFor, lu à chaque refus) ; le client montre « INVENTORY FULL! » en rouge au centre de
	-- l'écran avec « Display or sell an item » dessous et un son d'erreur, une fois par tentative (NotifyController,
	-- Controllers/UI/InventoryFullAlert). Éteint en PROD (décision C2) ; false = le message « Warning » d'avant, exactement.
	InventoryFullAlert = true,
	-- L-842 : la même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	InventoryFullAlertDev = true,
	-- Cantin 14/12 (tuto) : le message de fin du tuto explique la batte (Tutorial.Hints.BatOutro : sert seulement à taper les
	-- joueurs, pas dans la zone safe sauf pour défendre sa boutique) au lieu de ProtectShop (améliorations, Reinforced Door),
	-- et la batte est donnée dès ce message (attribut TutorialOutro du Player, posé par TutorialService, lu par ToolService).
	-- Éteint en PROD (décision C2, première minute) ; false = comme avant.
	TutorialBatOutro = true,
	-- Cantin 14/12 : la même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	TutorialBatOutroDev = true,
	-- Cantin 14/12 (« un tuto ne doit pas être skip ») : plus de bouton Skip dans le tuto (TutorialController le cache) et le
	-- remote TutorialSkip est refusé (TutorialService). TutorialSkipInStudio (outil de Studio) ne change pas.
	-- Éteint en PROD (décision C2, première minute) ; false = comme avant.
	TutorialNoSkip = true,
	-- Cantin 14/12 : la même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	TutorialNoSkipDev = true,
	-- Cantin 14/12 (« on les voit de trop proche, les gens ne voient même pas la chose ») : le panneau au-dessus de la
	-- vitrine des magasins PNJ (BB_StoreInfo, StoreInfoController) se voit de 2 fois plus loin (MaxDistance du modèle × 2).
	-- Lu à la création de chaque panneau. Éteint en PROD (décision C2) ; false = la distance du modèle, comme avant.
	StoreInfoFar = true,
	-- Cantin 14/12 : la même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	StoreInfoFarDev = true,
	-- Cantin (14/12) : « stand de fruits, stand de t-shirts, stand fresh veg, les bancs, tout ça, même les poteaux […] ça
	-- nous arrête net et on se fait attraper » : DecorCollideService met le seul petit décor cosmétique de Workspace/Map
	-- (règle de Config/DecorCollide : noms, exceptions, tags du contrat jamais touchés) dans un groupe de collision que
	-- les joueurs et les vigiles traversent ; CanCollide reste vrai (le décor cache toujours le voleur au vigile). Au Start
	-- puis pour chaque pièce ajoutée sous la map ; lu une fois au Start (pris au prochain serveur). Éteint en PROD
	-- (décision C2) ; false = rien, ni groupe ni pièce touchée, comme avant.
	DecorNoCollide = true,
	-- La même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	DecorNoCollideDev = true,
	-- Cantin 14/12 (« tu fais tout ce qu'il a dit », doc de l'autre IA sur le tuto, sections 01, 12, 13) : mesures du tuto (Services/
	-- TutorialTelemetry : événements TutoAction et TutoDelay, jalons directs, délais en tranches ; rien d'autre ne change). Appelé
	-- par le tuto ; coupé = rien envoyé, rien suivi. Lu à chaque appel. Éteint en PROD (décision C2 : allumé après un test et
	-- l'accord de Cantin) ; false = comme avant.
	TutorialTelemetry = true,
	-- Cantin 14/12 : la même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	TutorialTelemetryDev = true,
	-- Cantin 14/12 (« tu fais tout ce qu'il a dit », retour de l'autre IA sur le tuto, section 11 « 1 · Nuit », décision 12) :
	-- la nuit reste commune à tout le serveur ; un joueur en tuto (attribut TutorialStep > 0) que la nuit rattrape dans le
	-- couloir avec son premier objet (marque serveur StoreHeistService.TutorialMark) le garde : rangé par la transaction
	-- normale (UnboxService.StowRescued), puis téléporté chez lui, une seule fois par joueur et par serveur ; son ouverture
	-- de colis en cours sur cet objet finit (StoreHeistService.FinishReveal) au lieu d'être annulée. N'existe qu'avec
	-- NightTeleportHome (téléportation de la tombée de la nuit) ; sans elle, rien à rapatrier. NightCycleService, lu à
	-- chaque tombée de la nuit, joueur par joueur (Config/LiveFeatures.Hot). Éteint en PROD (décision C2) ; false = renvoi
	-- de nuit d'avant (objet perdu).
	TutorialNightRescue = true,
	-- Cantin 14/12 : la même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	TutorialNightRescueDev = true,
	-- Cantin 14/12 (« tu fais tout ce qu'il te dit » : refonte du guidage du tuto, docs/claude/notes/2026-12-14_tuto-retour-
	-- autre-ia.md) : tuto v4, une seule consigne calculée depuis l'état réel (Shared/TutorialV4, Config/Tutorial.V4) : ligne
	-- d'objectif au-dessus de la barre (UI_TutorialObjective), geste selon l'entrée (UI_TutorialGesture), coins dorés sur la
	-- cible (BB_TutorialTarget), cadenas de l'antivol, coche au lieu de « Done! », cibles serveur stables (magasin ouvert ou
	-- attaquable, brèche, sortie puis ligne SAFE), fin « BREAK WINDOWS FASTER » puis « STEAL ANOTHER ITEM ». Lu à chaque contrôle
	-- (TutorialService) et à chaque image (TutorialController, TutorialGuideController, TutorialV4Controller). Mêmes étapes,
	-- mêmes événements. Éteint en PROD (décision C2, première minute) ; false = le tuto d'avant, exactement.
	TutorialV4 = true,
	-- Cantin 14/12 : la même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	TutorialV4Dev = true,
	-- Cantin 14/12 (décision 10 du document : « tester 5 s au lieu de 10 ») : étape 6, Config/Tutorial.V4.TrainDuration (5 s
	-- cumulées, progression gardée en descendant) au lieu de TrainDuration (10). Lu à chaque contrôle (TutorialService).
	-- Variante à arbitrer, indépendante de TutorialV4. Éteint en PROD (décision C2) ; false = 10 s, comme avant.
	TutorialTrain5 = true,
	-- Cantin 14/12 : la même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	TutorialTrain5Dev = true,
	-- Cantin 14/12 (décision 11.3 : « Reporter la batte au premier équipement ») : avec TutorialV4, la fin du tuto ne parle
	-- plus de la batte (ni BatOutro ni ProtectShop : BREAK WINDOWS FASTER puis STEAL ANOTHER ITEM) ; la batte arrive à la fin
	-- du tuto (TutorialSafe) et son explication courte la première fois qu'il la prend en main dans la session (attribut
	-- TutorialBatTip du Player, TutorialV4Controller). Prime sur TutorialBatOutro, qui ne change pas. Lu à la fin du tuto.
	-- Éteint en PROD (décision C2, première minute) ; false = la fin d'avant (BatOutro ou ProtectShop).
	TutorialBatLater = true,
	-- Cantin 14/12 : la même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	TutorialBatLaterDev = true,
	-- Cantin 14/12 (décision 11.2 : réapparition) : aux étapes 1 à 3, sans objet sécurisé, le nouveau apparaît du côté sûr de
	-- la ligne SAFE, devant l'arche de la zone 1, tourné vers la vitrine visée (PlotService.GetSpawnOverride, remplacé par
	-- TutorialService), poings en main. Ensuite : chez lui, comme avant. Lu à chaque apparition. Éteint en PROD (décision C2,
	-- première minute) ; false = apparition dans sa boutique, comme avant.
	TutorialSpawnSafe = true,
	-- Cantin 14/12 : la même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	TutorialSpawnSafeDev = true,
	-- Cantin 14/12 (« tu réduis la difficulté de la zone 2, juste la zone 2 […] après le tuto, elle peut direct aller à la zone
	-- 2 ») : panneaux de la zone 2 à ce qu'a le nouveau en sortant du tuto (Speed 30, Strength 2 de la ventouse, vitrine 54 PV),
	-- vigile de jour et marche au panneau recalculés sur cette Speed ; zones 1, 3 à 7, revenus et prix inchangés (Config/Zones,
	-- ZONE2_EASY). Lu au chargement de Config/Zones (pris au prochain serveur). Éteint en PROD (décision C2 : première minute
	-- du joueur, allumé après un test humain) ; false = la zone 2 d'avant, exactement.
	Zone2Easy = true,
	-- Cantin 14/12 : la même chose allumée dans le jeu DEV (et TEST) seulement (Config/GameEnv.IsDevLike, comme Config/Tools).
	Zone2EasyDev = true,
	-- Cantin 14/12 (« pour le tuto, il faudrait que le vigile n'attrape jamais le joueur […] il lui reste tout le temps à la
	-- même distance […] seulement pour le tuto et pas pour la zone 1 ») : joueur en tuto (TutorialStep > 0) poursuivi par un
	-- vigile de jour ou de nuit : jamais attrapé, le vigile court jusqu'à Config/Guards.TutorialHold.Distance studs de lui puis
	-- tient cette distance (GuardService, Guard/TutoHold). Tout autre joueur, zone 1 comprise : rien ne change. Lu à chaque
	-- image de la poursuite et à chaque capture. Éteint en PROD (décision C2 : allumé après un test et l'accord de Cantin) ;
	-- false = comme avant.
	TutorialGuardNoCatch = true,
	-- Cantin 14/12 : la même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	TutorialGuardNoCatchDev = true,
	-- Bug de Cantin (14/12) : après l'ouverture d'un colis depuis les récompenses (daily, temps de jeu), le voile noir de
	-- Clément (UI_Veil) restait à l'écran et bloquait tous les clics : HudMask l'avait gardé « allumé » pendant
	-- l'ouverture et le rallumait à sa fin, alors que UiMotionController l'avait éteint entre-temps. Allumé : l'extinction
	-- du voile passe aussi par HudMask.SetShown (UiMotionController). Éteint en PROD (C2) ; false = comme avant.
	VeilMaskFix = true,
	-- Bug de Cantin (14/12) : la même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	VeilMaskFixDev = true,
	-- L-881 (Clément 13/12, Play du DEV ; « Oui, lance L-881 » de Cantin) : récompenses et ouverture du colis propres sur
	-- téléphone et PC. Allumé : (1) RewardsController ne reclone pas les cases du temps de jeu d'un écran déjà branché (il
	-- reprend ses Tier_*) ; (2) RevealController recule la caméra de l'ouvreur tant que la caisse dépasse 60 % de la largeur
	-- de l'image (Reveal/CrateFit) ; (3) BB_UnboxOdds caché tant que le texte du colis (RevealCrateBoard) ou la carte de
	-- l'objet (RevealBoard) est là ; (4) le poids de repli de BB_Carry (Carry/WeightLabel, serveur) tient dans la place libre
	-- du cadre ; (5) NotifyController garde les messages du bas pendant l'ouverture (masque Reveal) et les montre après ;
	-- (6) OfflineController n'ouvre pas UI_Offline tant qu'un masque le cache ou qu'une scène tient la caméra. Lu à chaque
	-- usage (début de scène pour 2 et 3). Éteint en PROD (C2) ; false = comme avant.
	RewardsUnboxTidy = true, -- T-817 passé (Cantin 14/12)
	-- L-881 : la même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	RewardsUnboxTidyDev = true,
	-- L-880 (Clément, UI-019 ; points 1, 3 et 4 de « À toi ») : (1) au fondu d'une ligne d'annonce (UI_AnnounceChat), le cercle
	-- AvatarRing et les UIStroke s'effacent aussi (AdminAnnouncementController) ; (3) un admin abuse Luck de ×2 ou plus lance le
	-- décor du thème de Config/AdminAbuse.BoostThemes (CLOVERFALL : pluie de trèfles, ciel vert), comme LUCK ×3
	-- (EventThemeController ; seulement thèmes allumés, AdminAbuseThemes) ; (4) bouton Potion de GIVE caché quand
	-- Features.Potions est éteint (AdminController). Lu à chaque annonce, à chaque relevé du thème et à chaque construction du
	-- panneau. Éteint en PROD (C2) ; false = comme avant.
	AdminL880 = true, -- Cantin 14/12 : « met en prod seulement le dernier panel admin »
	-- L-880 : la même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	AdminL880Dev = true,
	-- L-885 (Clément, 13/12 ; écran des chances UI_ChanceDetails, L-583, UI-025) : (1) titre « DROP CHANCES (%) » ; (2) l'écran
	-- s'ouvre sur la meilleure zone du joueur (la plus haute zone de ses objets ou où il se trouve), les flèches gardent les
	-- autres zones ; (3) des pourcentages vrais, jamais « <0.01% » : arrondis à 4 décimales après le premier chiffre non nul,
	-- somme 100 % par colonne, avec la mention « Probabilities are rounded… » (règle Roblox des objets payants au hasard) ;
	-- (4) le bouton Odds de repli du code est une pastille, zone de tap de 44 px. Lu à chaque ouverture (RobuxShop/ChanceView,
	-- RobuxShopController). Éteint en PROD (décision C2) ; false = comme avant (Shared/ChanceDetails.Text, titre « Real chances »).
	ChanceDropScreen = true, -- T-819 passé (Cantin 14/12)
	-- L-885 : la même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	ChanceDropScreenDev = true,
	-- L-884 (Clément 13/12) : sur la page Free Gift (GiftPage de UI_Rewards, RewardsController), chaque étape ouvre une
	-- fenêtre : LIKE notre fenêtre LikePopup (« I LIKED IT », puis « CHECKING... » Rewards.GroupGift.Steps.CheckSeconds s,
	-- puis l'étape est faite) ; FAVORITE la fenêtre de favori de Roblox (AvatarEditorService:PromptSetFavorite sur la place) ;
	-- JOIN l'invitation au groupe, comme avant. Client seulement : LIKE et FAVORITE ne débloquent rien, le serveur ne donne
	-- le cadeau qu'aux membres du groupe (GroupGiftService, inchangé). Lu à chaque toucher d'un bouton de la page. Éteint en
	-- PROD (C2) ; false = comme avant (LIKE coché au toucher, FAVORITE sans effet).
	FreeGiftSteps = true,
	-- L-884 : la même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	FreeGiftStepsDev = true,
	-- L-862 (Clément, 13/12) : récompenses, images et repères pris. Client seulement, lu à chaque peinture (RewardsController) :
	-- PlaytimePage.Progress.Marker_<i>.ClaimedBadge visible quand la case i est prise (jamais sinon ; élément absent = rien ; la
	-- barre Progress demande PlaytimePolish) ; image de la case d'un objet fixe (1 h) et de GiftPage.GiftIcon (objet du cadeau du
	-- groupe) = Decal OBJ3D_<ItemId> d'Assets/Icons s'il existe, sinon ICON_<ItemId>, sinon l'image posée par Clément. Éteint en
	-- PROD (C2) ; false = comme avant.
	RewardsIcons = true,
	-- L-862 : la même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	RewardsIconsDev = true,
	-- L-890 et L-861 (Clément 13/12, lot ROBUX-BULLES) : affichage seulement. Boutique Robux (RobuxShopController) : une seule
	-- carte par échelle de paliers, celle du prochain palier à acheter : Server Luck (×2, puis ×4 quand un ×2 tourne, ×8
	-- quand un ×4 tourne ; ×8 en cours : ×8, qui prolonge), Cash et Speed (TrainingTiers, CashTiers) ; plus de carte grisée
	-- « Needs ×N » ; dernier palier possédé : « MAX » à la place de « Owned ». Bulles payantes du tapis (BubbleController) : le
	-- prix n'est plus affiché (ni PriceLabel et son cadre, ni le prix du repli doré), le ×N reste. Prix, produits et achats
	-- inchangés (règle serveur de L-731 comprise). Lu à chaque rafraîchissement de la boutique et à chaque bulle.
	-- Éteint en PROD (décision C2) ; false = boutique et bulles comme avant.
	RobuxTierCards = true, -- T-822 passé (Cantin 14/12)
	-- L-890 et L-861 : la même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	RobuxTierCardsDev = true,
	-- L-889 (Clément 13/12, UI-022 v4) : une seule barre de PV de vitre à la fois (BB_WindowHP des magasins PNJ, BB_GlassHealth
	-- des boutiques), celle de la vitre la plus proche du joueur local, posée SUR la vitre au point visé puis au point d'impact
	-- de ses coups, en pixels écran, plus petite et plus effacée avec la distance, cachée au-delà (fondu) ; première vitre du
	-- tuto visible de plus loin ; fissures Cracks_FirstHit, Cracks_75, Cracks_50, Cracks_25 de Clément montrées aux seuils,
	-- seulement si elles existent (WindowController ; réglages : attributs du billboard, défauts Config/Shatter.OnGlass). Lu
	-- à chaque tour de WindowController (0,2 s). Éteint en PROD (C2) ; false = comme avant (une barre par vitre entamée ou
	-- proche, au-dessus de la vitre, taille du modèle).
	WindowHPOnGlass = true,
	-- L-889 : la même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	WindowHPOnGlassDev = true,
	-- L-869 (Clément 13/12, VFX-010) : les Decal FX_WindowGlints (reflets, enfants de la pièce Window des magasins PNJ) sont
	-- cachés avec la vitre : à la casse côté serveur (WindowService, Transparency d'avant remise à la reconstruction) et
	-- pendant que la vitre est creusée côté client (ShatterController, LocalTransparencyModifier d'avant remis). Lu à chaque
	-- casse et à chaque premier coup. Éteint en PROD (C2) ; false = comme avant (les reflets restent sur une vitre cassée).
	WindowGlintsHide = true,
	-- L-869 : la même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	WindowGlintsHideDev = true,
	-- Cantin 14/12 (Play DEV) : les panneaux StoreReqSign (« MINI MART · Speed · Strength ») flottaient ~2 studs au-dessus de la
	-- chaussée depuis la map courte (L-873) : le pied du panneau debout descend sur le sol sous le ReqSignPoint
	-- (StoreReqSignController, SignPose.groundEnabled). Coupé : posé à la hauteur du point, comme avant.
	StoreReqSignGround = true,
	StoreReqSignGroundDev = true,
	-- Cantin 14/12 (Play DEV) : le bouton ×10 de la caisse exclusive montait beaucoup trop haut au survol : CrateLoop
	-- (pulsation de BuyRow.BuyButton3) réécrivait sa Position d'origine alors que Motion l'avait recentré. Allumé : la
	-- Position passe par Motion.Placed. Coupé : comme avant.
	CrateHoverPlaced = true, -- 18/12 : rallumée (Cantin : « tu réactives dans le dev et je teste l'achat réel »), DEV et PROD (plus de différence)
	CrateHoverPlacedDev = true,
	-- Cantin (14/12 : « NEXT ZONE IN 14 seconds, il faut que le 14 secondes soit réactif : 14, 13, 12 ») : le Timer de la jauge du
	-- fourgon blindé (BB_VanGauge) décompte chaque seconde jusqu'au palier suivant, d'après EndsAt (Shared/VanCountdown, écrit par
	-- ArmoredVanController chez chaque client). Règles du fourgon inchangées. Éteint en PROD (C2) ; false = texte fixe d'avant.
	VanCountdown = true,
	-- Cantin (14/12) : la même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	VanCountdownDev = true,
	-- Correctifs du 14/12 (relectures profondes du 13/12, point 5 de la passation) : le Starter Pack n'est livré que si
	-- l'outil est bien dans le profil avant l'argent (MonetizationService grantStarterPack, chemin GrantEffectLast) : un
	-- outil refusé fait passer tout le pack en don à refaire (PendingGrants), jamais livré sans son Hammer. Lu à chaque don.
	-- Éteint en PROD (décision C2) ; false = comme avant (outil refusé : pack livré sans l'outil).
	StarterPackToolCheck = true,
	-- Correctifs du 14/12 : la même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	StarterPackToolCheckDev = true,
	-- Correctifs du 14/12 : StatsService.AddSpeed garde la Speed ajoutée même si le rafraîchissement qui suit lève une erreur
	-- (Refresh protégé : un pack de Speed n'est jamais redonné en entier par les dons à refaire), et au-delà de 2^53 la part
	-- que Stats.Speed ne peut plus écrire est gardée en mémoire et rejoint la Speed à l'ajout suivant (comme BigMoneySafe
	-- pour l'argent ; aucun champ de profil) ; un ajout qui la rendrait infinie est refusé (nil). Lu à chaque ajout.
	-- Éteint en PROD (décision C2) ; false = comme avant.
	SpeedAddSafe = true,
	-- Correctifs du 14/12 : la même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	SpeedAddSafeDev = true,
	-- L-873 (Clément 13/12, L-892 point 3 : « ×1,4 gardé, distances ramenées à la nouvelle longueur ») : la map courte du
	-- DEV (couloir de 1 320,8 au lieu de 2 437,6, vitrines à |z| 64 au lieu de 120). Les distances qui dépendent de la longueur
	-- ou de la largeur du couloir prennent leur valeur ramenée (Balance.ShortCorridor ; lues au chargement de Config/Zones,
	-- Chase, TruckEvent, Witness : pris au prochain serveur) ; vitesses, temps de zone et économie inchangés. Éteint en PROD
	-- (C2 ; la PROD garde l'ancienne map) ; false = les valeurs d'avant, exactement.
	ShortCorridor = true,
	-- L-873 : la même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/GameEnv.IsDevLike).
	ShortCorridorDev = true,
	-- Cantin 14/12 (Play DEV : « les vigiles ne courent pas hyper vite vers nous dès qu'ils commencent à nous poursuivre ») :
	-- le plafond de ChaseResumeCalm (Chase.Resume, ZoneCapFactor × vitesse de zone, relevé à la marche du voleur) ne bride
	-- plus que la reprise après une capture (guard.resumeCalm) ; une poursuite neuve retrouve sa ruée, puis l'écart tenu.
	-- Lu par GuardService._LawSpeed à chaque pas de poursuite (Hot). Éteint en PROD (C2) ; false = le plafond sur toute la
	-- poursuite, comme avant.
	ChaseSprintRestore = true,
	-- Cantin 14/12 : la même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	ChaseSprintRestoreDev = true,
	-- L-893 (Clément 13/12 au soir, tuto du DEV « une catastrophe » : « une seule flèche », « un seul rectangle ») : avec le tuto
	-- v4 (TutorialV4), les marques EN PLUS de la flèche de bord (EdgeArrow, seulement tant que la cible n'est pas à l'écran) :
	-- coins dorés BB_TutorialTarget, chevrons au sol FX_Tutorial_Chevrons (ou flèche FX_Tutorial_Arrow) et repère en l'air
	-- FX_Tutorial_Marker de TutorialController, flèche Pointer du Focus, Steps (repli des chevrons à l'écran), marque grise du
	-- futur présentoir. Éteint (le DEV d'aujourd'hui) : aucune de ces marques, une seule flèche ; true = le guidage de L-883 tel
	-- qu'il est (rallumable sans republier). Sans le tuto v4 : sans effet (le tuto d'avant garde ses flèches).
	TutorialV4Marks = false,
	-- L-893 : la même chose dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	TutorialV4MarksDev = false,
	-- L-880 point 2 / L-892 point 2 (Clément 13/12) : boutons THIS SERVER / ALL SERVERS des onglets ABUSE et THEMES posés dans la
	-- ligne vide ScopeRow de la maquette (copies des boutons de l'onglet ANNOUNCE ; sans eux, repli gris dans ScopeRow), au lieu
	-- d'une ligne grise ajoutée en bas de la section. Lu par Admin/PanelV5.Scope à chaque ouverture du panneau (panneau v5 allumé).
	-- Éteint en PROD (décision C2) ; false = comme avant (ligne grise en bas).
	AdminScopeRows = true, -- Cantin 14/12 : « met en prod seulement le dernier panel admin »
	-- L-892 point 2 : la même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	AdminScopeRowsDev = true,
	-- L-892 point 7 / L-857, onglet 9 (Clément 13/12) : onglet LOG du panneau Admin (historique des actions admin : qui, quoi,
	-- quand, sur quel serveur). AdminService garde en mémoire les commandes de ce serveur ; AdminPanelService les envoie, avec en
	-- PROD réelle les clés de jour du journal durable AdminLog_v1 (lecture seule). Lu à chaque commande et à chaque demande ;
	-- panneau v5 allumé. Éteint en PROD (décision C2) ; false = comme avant (aucun onglet LOG, rien gardé en mémoire).
	AdminLogTab = true, -- Cantin 14/12 : « met en prod seulement le dernier panel admin »
	-- L-857 : la même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	AdminLogTabDev = true,
	-- L-892 point 7 / L-857, onglet 6 (Clément 13/12) : onglet MAIL du panneau Admin (messages des boîtes aux lettres, DataStore
	-- Feedback_v1, un jour UTC à la fois, lecture seule ; jamais en Studio). AdminPanelService, lu à chaque demande ; panneau v5
	-- allumé. Éteint en PROD (décision C2) ; false = comme avant (aucun onglet MAIL ; « /feedback » reste).
	AdminMailTab = true, -- Cantin 14/12 : « met en prod seulement le dernier panel admin »
	-- L-857 : la même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	AdminMailTabDev = true,
	-- L-892 point 7 / L-857, onglet 5 (Clément 13/12) : préréglages de l'onglet ABUSE du panneau Admin (Config/AdminAbuse.BoostPresets :
	-- WEEKEND, CLOVERFALL, SPEED HOUR). Un appui remplit les lignes ; LAUNCH EVENT les lance comme à la main (aucune commande neuve).
	-- Lu par Admin/PanelV6 à chaque ouverture du panneau (panneau v5 allumé). Éteint en PROD (décision C2) ; false = comme avant.
	AdminAbusePresets = true, -- Cantin 14/12 : « met en prod seulement le dernier panel admin »
	-- L-857 : la même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	AdminAbusePresetsDev = true,
	-- L-892 point 7 / L-857, onglet 4 (Clément 13/12 ; règle acceptée : noms de Config/LiveFeatures.Hot seulement, 24 h) : onglet
	-- SWITCHES du panneau Admin, interrupteurs en direct sur ce serveur ou sur tous (AdminSwitchesService : surcharge d'admin de
	-- LiveFeatures, MessagingService et MemoryStore, retirée au bout de 24 h ; Config/Admin.PanelV6.Switches). Lu à chaque demande ;
	-- au démarrage du serveur pour l'abonnement. Éteint en PROD (décision C2) ; false = comme avant (« /feature » seul, ce serveur).
	AdminSwitchesTab = true, -- Cantin 14/12 : « met en prod seulement le dernier panel admin »
	-- L-857 : la même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	AdminSwitchesTabDev = true,
	-- Cantin 14/12 (Play DEV, map courte : « l'armored van ne va pas jusqu'au bout de la zone 6, il s'arrête au bout de la
	-- zone 5 ») : le trajet du fourgon blindé continue après l'arche de la zone 6 (son début) jusqu'au mur de fin du couloir
	-- (NextZoneWall), et part l'arrière sur l'arche de la zone 1 (Shared/VanRoute, ArmoredVanService, lu à chaque départ) ;
	-- même TravelTime (150 s) et mêmes paliers de 25 s. Éteint en PROD (C2 ; la PROD garde l'ancienne map) ; false = le
	-- trajet d'arche à arche, comme avant.
	VanRouteEnd = true,
	-- Cantin 14/12 : la même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	VanRouteEndDev = true,
	-- Cantin 14/12 (« la jauge ne bouge pas, il croit que ses coups ne comptent pas ») : le pourcentage de la jauge du fourgon
	-- V2 avec deux décimales (« 42.37 % », Config/ArmoredVan.V2.ProgressDecimals ; ArmoredVanService, lu à chaque coup).
	-- Affichage seulement. Éteint en PROD (C2) ; false = « 42 % », comme avant.
	VanGaugeDecimals = true,
	-- Cantin 14/12 : la même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	VanGaugeDecimalsDev = true,
	-- Cantin 14/12 : chez le frappeur seulement, un coup qui ajoute moins de 0,3 % de la progression du palier montre
	-- « TOO WEAK FOR ZONE 6! EASIER IN 14s » au-dessus du fourgon (Config/ArmoredVan.V2.TooWeak ; ArmoredVanService pose
	-- StepZone et StepThreshold sur le fourgon, ArmoredVanController affiche ; aucun remote de plus). Affichage seulement.
	-- Éteint en PROD (C2) ; false = aucun attribut, aucun message, comme avant.
	VanTooWeak = true,
	-- Cantin 14/12 : la même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	VanTooWeakDev = true,
	-- L-805 (Clément 13/12 au soir : « l'écran de feedback ne fonctionne pas » à la boîte aux lettres) : avec StreamingEnabled,
	-- le Model ENV_Hub_Mailbox taggé FeedbackBox arrive chez le client avant ses pièces ; FeedbackController ne posait
	-- l'invite « Send feedback » qu'une fois, sans pièce : aucune invite, écran jamais ouvert. Allumé : l'invite se pose à
	-- l'arrivée des pièces, va sur PromptAnchor (PrimaryPart) et revient après un aller-retour du streaming. Lu au démarrage
	-- de FeedbackController (pris au prochain Play ou serveur). Éteint en PROD (C2) ; false = une seule tentative, comme avant.
	FeedbackPromptStreaming = true,
	-- L-805 : la même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	FeedbackPromptStreamingDev = true,
	-- L-801 v4 (Clément 13/12 soir, écran UI_Upgrades v4 validé) : UpgradesListController montre BestTag (« BEST », et son contour
	-- doré BestOutline s'il existe) sur UNE seule ligne par onglet, la moins chère que le joueur peut payer maintenant (aucune
	-- si rien n'est payable), et ComingSoon (« MORE UPGRADES COMING SOON ») quand l'onglet a moins de 4 lignes. Prix et effets
	-- des améliorations inchangés. Lu à chaque rafraîchissement (rallumable sans republier). Éteint en PROD (C2) ; false =
	-- BestTag et ComingSoon restent cachés, comme avant.
	-- L-1001 (Clément, 22/12 : « y a pas de best ») : éteint des deux côtés, Clément a retiré BestTag de son écran.
	-- ComingSoon ne dépend plus de cet interrupteur : il reste montré sous 4 lignes.
	UpgradesBestTag = false,
	-- L-801 v4 : la même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	UpgradesBestTagDev = false,
	-- L-884 (décision de Clément 13/12 soir : « FAVORITE et JOIN : uniquement les fenêtres natives de Roblox ») : FavoritePopup est
	-- abandonnée ; RewardsController ne l'ouvre plus (erreur ou réponse Failed de la fenêtre de favori de Roblox : l'étape est
	-- faite tout de suite, comme sans fenêtre posée). LikePopup inchangée. Lu au branchement de la page. Éteint en PROD (C2) ;
	-- false = le repli FavoritePopup comme avant.
	FavoriteNativeOnly = true,
	-- L-884 : la même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	FavoriteNativeOnlyDev = true,
	-- L-796 v3 (Clément 13/12 soir, OBJ-019) : la Fortune Vault se casse en entier. Serveur (FortuneTowerService.openVault) :
	-- le dossier BreaksAway du coffre est caché avec la porte Window. Client (ShatterController, à l'attribut OpenedAt du
	-- coffre) : les Shard_NN de son WindowFractured (UseDir = true) partent vers l'extérieur selon Dir et Lift, en 4 temps
	-- (Wave, Config/Shatter.Vault), tombent, se couchent et s'effacent ; BrokenTransparency d'un éclat lu à la place du repli.
	-- Lu à chaque ouverture et à chaque casse. Éteint en PROD (C2) ; false = comme avant (la porte seule disparaît).
	FortuneVaultBreak = true,
	-- L-796 v3 : la même chose dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	FortuneVaultBreakDev = true,
	-- L-894 (Clément, 13/12 : ouverture du colis v5 d'Astra, VFX-011, validée dans le DEV) : l'ouverture d'un colis avec plan
	-- (rayon, caisse exclusive, colis offert ; jamais la scène de crochetage ni celle qui la suit) joue la partition de la
	-- démo tools/clement/colis_ouverture_v11_demo.luau : capot qui saute à chaque coup (5, 8, 11, 14°) avec la luck « ×N »
	-- et le trèfle unique, capot entier ouvert (108, 101, 104°), une silhouette noire de la zone à la fois et « 1 IN N » qui
	-- tient 99 puis 999 (appâts visuels), rupture 0,38 s avant la couleur, puis l'objet qui grandit, tourne et se pose avec
	-- les textes du LAB (Reveal/Chest, Reveal/ChestPlan, Config/RevealChest ; RevealController.beginChest). Décoratif et
	-- local : rareté, objet, luck, cote finale, poids et revenu du serveur. Lu au début de chaque ouverture.
	-- Éteint en PROD (décision C2) ; false = l'ouverture d'aujourd'hui (Reveal/Unbox et la révélation qui suit), exactement.
	UnboxChestV5 = false,
	-- L-894 : la même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	UnboxChestV5Dev = false,
	-- Cantin (14/12, caisse exclusive, lots ×3 et ×10 : « il faut qu'il voie les 3 animations de caisse à la suite […] Non, il
	-- faut toutes les animations ») : un lot de N caisses joue N ouvertures complètes l'une après l'autre, chacune avec son
	-- objet (dans l'ordre du don), sans message « You got … » des autres objets ; la suivante part au RevealDone de la
	-- précédente (ou à son plafond de temps). MonetizationService (startCrateReveal, finishCrateReveal). Ouverture
	-- impossible ou interrompue (mort, nouvelle caisse) : les objets restants reçoivent leur message, comme avant ; joueur
	-- parti : aucun message (objets déjà sauvegardés, comme a297).
	-- Rien ne change au tirage, aux prix ni aux produits. Lu à chaque don de la caisse.
	-- Éteint en PROD (décision C2) ; false = une ouverture (l'objet le plus rare) et les messages des autres, comme avant.
	CrateEachReveal = true, -- 18/12 : rallumée (Cantin : « tu réactives dans le dev et je teste l'achat réel »), DEV et PROD (plus de différence)
	-- Cantin (14/12) : la même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	CrateEachRevealDev = true,
	-- L-898 (UI-021 v4, validée par Clément 13/12 soir ; DEV v2406) : l'alerte de vol et le bloc POLICE de la nouvelle UI. TheftAlertController
	-- écrit « HIT THEM! » dans Banner.Hint.HintLabel, l'icône (Icons, ICON_<ItemId>) dans ItemIcon et le revenu par seconde de l'objet volé
	-- dans ItemRate (Format.money/s, comme l'Index) ; ItemChip caché pour une intrusion sans objet ; aucun chrono sur le bandeau ; quand le
	-- bloc POLICE est visible, le bandeau se pose à l'attribut Banner@PoliceStackY (Y, échelle). HudController écrit le chrono de police
	-- « POLICE » puis « 9s » sur deux lignes (au lieu de « POLICE IN 9s »). Lu à chaque affichage (Shared/LiveFeatures). Éteint en PROD
	-- (C2) ; false = comme avant (rien écrit dans les éléments ajoutés, « POLICE IN 9s »).
	TheftAlertV4 = true,
	-- L-898 : la même chose dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	TheftAlertV4Dev = true,
	-- L-895 (Clément, 13/12 ; UI_AnnounceChat en grand, posé en DEV v2417) : annonces de l'admin : Root.FitScale écrit selon
	-- l'écran (Config/AdminAnnounce.FitMin à FitMax), au plus ChatMaxLinesBig (3) lignes, voile Band effacé avec sa ligne même
	-- sans AdminL880 (AdminAnnouncementController). Lu à chaque annonce et à chaque changement d'écran. Éteint en PROD (C2) ;
	-- false = comme avant.
	AdminAnnounceBig = true,
	-- L-895 : la même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	AdminAnnounceBigDev = true,
	-- L-884 (LikePopup v18c de Clément, UI_Rewards) : un clic sur n'importe quel GuiButton descendant de ConfirmButton ou
	-- CancelButton (Pill, CrossArt) fait la même action que le bouton, une seule fois par clic (RewardsController, lu au
	-- branchement de la page). Éteint en PROD (C2) ; false = le bouton seul, comme avant.
	LikePopupButtons = true,
	-- L-884 : la même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	LikePopupButtonsDev = true,
	-- L-583 (UI-025 v2, UI_ChanceDetails de Clément) : les Heading de Shelf, Rarities et Items restent fixes (« ITEM RARITY »,
	-- « BOX ON SHELF ») ; le code écrit ou cache Heading.NowTitle, AfterTitle et WhenActiveTitle selon l'offre
	-- (RobuxShop/ChanceView, lu à chaque rafraîchissement ; la version grise du code garde ses Heading). Éteint en PROD (C2) ;
	-- false = Heading réécrits, comme avant.
	ChanceHeadingTitles = true,
	-- L-583 : la même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	ChanceHeadingTitlesDev = true,
	-- L-882 (Clément 13/12 soir, réponse 1 de L-892) : le 2e colis ouvert du tuto (après l'objet garanti, celui de « STEAL
	-- ANOTHER ITEM ») est un tirage boosté : chance Tutorial.SecondBoxLuck imposée par l'accroche du tuto
	-- (StoreHeistService.SetLuckOverride), une seule fois par profil (Tutorial.Gifts.SecondBox), objet tiré, pas garanti
	-- (TutorialService). Éteint en PROD (C2 : première minute du joueur) ; false = la chance normale, comme avant.
	TutorialSecondBoxLuck = true,
	-- L-882 : la même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	TutorialSecondBoxLuckDev = true,
	-- 14/12 (Cantin : « On va mettre 2 secrets […] Légendaire et épique. ») : les 6 caisses de la Fortune Vault sont
	-- Config/FortuneTower.LootMix (2 Secrets, 2 Légendaires, 2 Épiques) et l'objet est de la rareté de sa caisse, sans montée
	-- par la chance ni « ×N LUCK » (FortuneTowerService.openVault, StoreHeistService ExactRarity). Lu à chaque casse.
	-- Éteint en PROD (C2) ; false = caisses Mythique 90 / Secret 10 et montée par la chance, comme avant.
	FortuneVaultLootMix = true,
	-- 14/12 : la même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	FortuneVaultLootMixDev = true,
	-- Clément (14/12, « Lock la boutique, bouton au sol comme steal a brainrot ») : le propriétaire qui marche sur la pièce
	-- LockButton de sa parcelle (facultative, Contract/Models) verrouille sa boutique, exactement comme l'invite « Lock » (même
	-- fonction serveur que le remote LockShop : durée, recharge, améliorations, VIP, Features.ShopLock) ; chaque client écrit
	-- « Locked 23s » / « Ready in 1:42 » dans LockButton.Timer.Label s'il existe (ShopLockController). Lu à chaque contact
	-- (SkillTreeService) et à chaque rafraîchissement (client). Éteint en PROD (C2) ; false = rien, comme avant.
	ShopLockFloorButton = true,
	-- La même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	ShopLockFloorButtonDev = true,
	-- Clément, précisé par Cantin (14/12) : « chaque amélioration Lock donne plus 5 » secondes (Config/SkillTree, nœud Curtain :
	-- 30, 35, 40 s au lieu de 30, 45, 60 s ; prix, recharge, VIP et bouton au sol inchangés). Lu au chargement. Éteint en PROD
	-- (C2) ; false = +15 s par niveau, comme avant.
	LockPlusFive = true,
	-- La même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	LockPlusFiveDev = true,
	-- Clément, précisé par Cantin (14/12 : « ×5 reste gratuit et les autres deviennent payants ») : la bulle ×7 du tapis devient
	-- payante, un produit développeur Bubble7 à 2 R$ (V0), même chance (3,5 %) ; ×2 à ×5 restent gratuites (Config/Bubbles :
	-- Paid, PaidFrom ; Config/Monetization.BubblesPaid). Sans effet quand BubblesPaid est coupé. Produit pas créé (Id 0) : comme ×10
	-- sans Id, la bulle ×7 n'apparaît pas et le tirage se fait sur les autres. Lu au chargement de Config : pris au prochain
	-- serveur. Éteint en PROD (C2) ; false = ×7 gratuite, exactement comme avant.
	BubbleSevenPaid = true,
	-- La même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	BubbleSevenPaidDev = true, -- Cantin 17/12 tard : mise à jour monétisation faite maintenant, sortie de la Réserve
	-- Clément, Cantin (14/12 : « appui plus long, ×2 ») : voler un objet dans la boutique d'un autre joueur demande un appui
	-- deux fois plus long (Config/PvP.StealGrabTime, 1 s → 2 s ; le serveur le contrôle déjà, PvPService, avec la même valeur).
	-- Ni les colis des magasins PNJ ni le ramassage au sol ne changent. Lu au chargement de Config/PvP : pris au prochain
	-- serveur. Éteint en PROD (C2) ; false = 1 s, comme avant.
	-- Cantin 21/12 : coupé, retour à 1 s.
	StealHoldLonger = false,
	-- La même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	StealHoldLongerDev = false,
	-- Clément (14/12 : « Laisser objet infiniment au sol quand attraper par guard ») : l'objet NPCItem qui tombe quand un
	-- vigile (de jour, de nuit, policier) attrape son porteur reste au sol sans limite de temps, jusqu'à ce que quelqu'un le
	-- ramasse (mêmes règles de ramassage) ou que le serveur s'arrête (CarryService.Fail, CarryService._DropForever, lu à chaque
	-- capture). Les cas sans chute (dans son magasin, 3e capture) et la batte ne changent pas. Éteint en PROD (C2) ; false =
	-- Bat.DroppedLifetime s au sol, puis retour au rayon, comme avant.
	-- Cantin 18/12 : coupé ; l'objet lâché à une capture reste Bat.DroppedLifetime (90 s) au sol puis retourne à sa source.
	GuardDropForever = false,
	-- Clément (14/12) : la même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	GuardDropForeverDev = false,
	-- Clément (14/12 : « Trop de pv fenetre zone 1 mettre 5 ») : la vitrine des magasins de la zone 1 a 5 PV au lieu de 15
	-- (vague 61, a198) : Config/Zones, lu au chargement (pris au prochain serveur). Zones 2 à 7 inchangées (toujours plus de
	-- PV que la zone 1). Éteint en PROD (C2) ; false = 15 PV, comme avant.
	Zone1WindowHP5 = true,
	-- Clément (14/12) : la même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/GameEnv.IsDevLike).
	Zone1WindowHP5Dev = true,
	-- Clément (14/12 : « Apres 10 min de jeu montrer la fentre free gift ») : après Config/Rewards.GroupGift.AutoOpenSeconds
	-- (600) s de jeu dans la séance, la page Free Gift de UI_Rewards s'ouvre seule, une fois par séance ; jamais pendant le
	-- tuto, ni par-dessus une autre fenêtre ou une ouverture de colis (elle attend qu'elles se ferment), ni si le cadeau du
	-- groupe est déjà pris (RewardsController, Shared/FreeGiftAutoOpen ; lu à chaque vérification). Éteint en PROD (C2) ;
	-- false = rien ne s'ouvre seul, comme avant.
	-- Cantin 18/12 : les offres qui s'ouvrent seules sortent de la Réserve (FreeGiftAutoOpen, StarterPackAuto, AutoOfferQueue).
	FreeGiftAutoOpen = true,
	-- Clément (14/12) : la même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	FreeGiftAutoOpenDev = true,
	-- Clément 14/12, précisé par Cantin (« on like le magasin de manière générale ») : like d'une boutique de joueur près de son
	-- socle BEST ITEM (RarestDisplay). Invite « Like » côté client (ShopLikeController, sur LikePrompt du socle, sinon le socle),
	-- remote LikeShop vérifié par ShopLikeService (un like par joueur et par boutique pour toujours, pas le sien, de près) ;
	-- compte sauvegardé chez le propriétaire (ShopLikes), mémoire chez celui qui like (LikedShops), écrit dans LikeCount du
	-- socle. Aucun gain. Lu au démarrage (pris au prochain serveur ; coupé en jeu : plus aucun like accepté). Éteint en PROD
	-- (C2 : test humain à deux joueurs) ; false = comme avant (aucune invite, aucune donnée écrite).
	ShopLikes = true,
	-- Clément 14/12 : la même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	ShopLikesDev = true,
	-- Clément, précisé par Cantin (14/12 : « poser au sol objet pour délock […] cliquer n'importe où ») : dans SA boutique, un
	-- clic ou un toucher n'importe où (hors bouton d'UI) pose l'objet tenu : sous antivol (mode pose), au sol à ses pieds
	-- (PlaceBox, UnboxService juge comme avant) ; libre en main, sur le présentoir libre le plus proche (PlaceItemAuto,
	-- DisplayService.PlaceAuto ; aucun libre : le message habituel). Hors de sa boutique, ou pendant une étape du tuto qui
	-- attend autre chose : comme avant (InventoryController, lu à chaque clic). Éteint en PROD (C2) ; false = la pose au point
	-- visé et l'invite « Display », exactement comme avant.
	ClickToPlace = true,
	-- Clément (14/12) : la même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	ClickToPlaceDev = true,
	-- Cantin et Clément (14/12 : « on va faire le même système que dans les magasins PVP ») : la vitrine cassée d'un magasin
	-- PNJ se refait seule, PV pleins, Config/Shatter.NpcRegen.Seconds (10) s après la casse, avec un décompte au-dessus d'elle
	-- (copie de BB_WindowHP : texte et barre qui se remplit, NpcGlassController), puis se recasse comme avant. Plus de rideau
	-- `Shutter` qui tombe (ni le vrai, ni celui du voleur, ClosedStores), plus d'attente de fermeture ni de réouverture :
	-- le magasin reste ouvert tant qu'un intrus y est, et une nouvelle casse relance son chrono. Vitrine entière : un joueur
	-- dans le magasin la traverse pour sortir (sur son seul client, Shared/NpcWindowRegen), un joueur dehors ne passe pas ;
	-- les vigiles la traversent (Guard/ShutterPass, avec GuardThroughShutter) ; un joueur pris dans la vitre quand elle
	-- revient est posé du côté où il allait. Lu à chaque casse, reconstruction et pas. Éteint en PROD (C2) ; false = la
	-- vitrine, le rideau et la réouverture d'avant, exactement.
	NpcWindowRegen = true,
	-- La même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	NpcWindowRegenDev = true,
	-- L-905 (Clément a joué le tuto du DEV le 14/12 : « nette amélioration, presque fini » ; Cantin : « fais juste le tuto ») :
	-- tuto v5, par-dessus le tuto v4 (TutorialV4 allumé aussi ; Config/Tutorial.V5). (1) après la casse, plus de « GO INSIDE » :
	-- la cible va droit au colis (GO TO THE BOX) ; (2) objet sur la tête : « RUN TO YOUR SHOP! », flèche vers sa boutique (la
	-- sortie du magasin d'abord) ; (3) GO TO YOUR SHOP : le rectangle prend toute la boutique, voile plus sombre autour ; (4) le
	-- rectangle d'un élément d'écran posé d'après le décalage réel des deux écrans (barre de Roblox, ScreenInsets) ; (5) DISPLAY
	-- YOUR ITEM : le rectangle reste près du présentoir ; (6) BUY : flèche Pointer vers le bouton d'achat ; BREAK WINDOWS FASTER :
	-- la case de l'arme achetée ; (7) après l'achat, un second vol guidé (STEAL ANOTHER ITEM, colis, objet, retour), son colis
	-- boosté par TutorialSecondBoxLuck ; (8) fin : « TUTORIAL COMPLETE! » et un objet offert, sous antivol V5.Gift.LockSeconds s
	-- (une fois par profil). TutorialService, TutorialController, TutorialV4Controller, Shared/TutorialV4 ; lu à chaque contrôle
	-- et à chaque image. Éteint en PROD (décision C2 : première minute du joueur, argent) ; false = le tuto v4 d'aujourd'hui,
	-- exactement.
	TutorialV5 = true,
	-- L-905 : la même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	TutorialV5Dev = true,
	-- L-905 point 9 (Clément 14/12, même demande que L-816) : quand un objet arrive sur un présentoir, le gros « +$X/s » qui
	-- vole vers le compteur Cash (GainController, vague 63, a206) n'est plus créé. Les particules de la pose et tout le reste
	-- ne changent pas. Lu à chaque pose. Hors du tuto aussi. Éteint en PROD (décision C2) ; false = le vol comme avant.
	PlaceIncomeFlyOff = true,
	-- L-905 : la même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	PlaceIncomeFlyOffDev = true,
	-- L-887 règle 2 (Clément 13/12, SON-009) : le $/s qui rentre tout seul (encaissement automatique de la boutique, hausse de
	-- CashCollected avec CashCollectedAuto, sans plaque touchée) est silencieux : GainController ne joue plus Cash_Collect
	-- pour lui (ni billets qui volent avec leur son). Le son des plaques, des gains hors ligne et des récompenses ne change
	-- pas. Lu à chaque encaissement. Éteint en PROD (décision C2) ; false = Cash_Collect comme avant.
	PassiveIncomeSilent = true,
	-- L-887 : la même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	PassiveIncomeSilentDev = true,
	-- L-901 point 1 (Clément 14/12, Long Lock) : le gamepass FastOpen (même clé, même Id) double la durée du verrou de la
	-- boutique : (Curtain ou Lock.BaseDuration, + bonus VIP) × SkillTree.LongLockFactor (2) ; la recharge après la fin n'est
	-- pas doublée. Seulement là où Features.ShopLock est allumé. Lu à chaque verrou (SkillTreeService) et à chaque
	-- rafraîchissement de l'invite (ShopLockController, attribut PassFastOpen). DelayFactor (antivol) n'est pas touché.
	-- Éteint en PROD (C2 : achat Robux) ; false = durée du verrou comme avant.
	LongLockFactor = true,
	-- L-901 : la même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	LongLockFactorDev = true, -- Cantin 17/12 tard : mise à jour monétisation faite maintenant, sortie de la Réserve
	-- L-901 point 2 (Clément 14/12 : « il doit pas être AFK pour pouvoir tout le temps reset ») : avec LockNoCooldown, plus
	-- de trou après le verrou (LOCK_GAP 30 → 0 s) : le verrou se relance dès sa fin, toujours à la main (invite ou bouton au
	-- sol ; au bouton au sol, seulement un personnage qui bouge : un joueur AFK posé dessus ne relance rien). Lu à chaque
	-- verrou (SkillTree.LockCooldown) et à chaque contact. Éteint en PROD (C2) ; false = trou de 30 s, comme avant.
	LockNoGap = true,
	-- L-901 : la même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	LockNoGapDev = true,
	-- L-875 (Cantin 14/12) : chaque boost acheté qui dure (Sleeping Guards, ×3 Luck, ×2 Luck du cadeau, ×2 Cash et ×2 Speed
	-- de 30 min) a sa pastille en bas à droite (icône, ×N, bulle) tant qu'il dure, et un ruban de 10 s quand il part ou est
	-- prolongé (EventPillsController, Config/LiveEvents.BoostPills). Indépendant d'EventPillsV4. Lu à chaque seconde.
	-- Éteint en PROD (décision C2) ; false = comme avant (aucune pastille de boost).
	BoostPillsAll = true,
	-- L-875 : la même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	BoostPillsAllDev = true,
	-- L-851, fin (Clément 14/12, L-871) : icônes de Clément sur les pastilles qui n'avaient qu'un signe de repli (SPEED,
	-- WEAK GLASS, TRUCKS, ITEM RAIN ; Config/LiveEvents.PillSources) et, sur PC, pastilles, ruban et bulle aux tailles du
	-- téléphone (« ne pas agrandir »), pastilles de boost comprises. Éteint en PROD (décision C2) ; false = comme avant.
	EventPillsV4Finish = true,
	-- L-851 : la même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	EventPillsV4FinishDev = true,
	-- L-901 point 1 (Clément 13/12, 23 h) : onglet unique du panneau Admin à la place d'ABUSE, EVENTS et THEMES, lu dans l'écran
	-- neuf de Clément (UI_Admin.BoostEventsSection, noms facultatifs de Contract/UI) : une ligne par boost (× et durée) qui lance
	-- son décor, une ligne par décor seul (DISCO, METEOR SHOWER), les événements de la carte et live, portée THIS / ALL SERVERS
	-- (Admin/PanelV7, AdminController). Côté client seulement : les commandes restent celles d'aujourd'hui, revalidées par le
	-- serveur. Lu à chaque construction de l'écran. Sans l'écran de Clément : les onglets d'aujourd'hui. Éteint en PROD (C2) ;
	-- false = les onglets ABUSE, EVENTS et THEMES, exactement comme avant.
	AdminEventsTab = true,
	-- L-901 point 1 : la même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	AdminEventsTabDev = true,
	-- L-901 point 2 (Clément 13/12, 23 h) : préréglages WEEKEND, CLOVERFALL et SPEED HOUR retirés de l'onglet ABUSE (Admin/PanelV6 :
	-- PresetRow et SAVE cachés, plus de bouton). Lu à chaque construction de l'écran. Éteint en PROD (C2) ; false = les
	-- préréglages comme avant (AdminAbusePresets).
	AdminPresetsOff = true,
	-- L-901 point 2 : la même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	AdminPresetsOffDev = true,
	-- L-901 point 3 (Clément 13/12, 23 h) : un événement de la carte (camion, fourgon ; Admin.OnlineEvents) ou live (Config/LiveEvents,
	-- arrêt StopLive) lancé sur TOUS les serveurs, comme ALL SERVERS d'ANNOUNCE : commande StartEventAll d'AdminService (admins de
	-- Admin.UserIds seulement, une par Admin.EventsAll.Cooldown s, toujours au journal), MessagingService (Admin.EventsAll.Topic),
	-- chaque message revalidé par le serveur qui le reçoit ; portée THIS / ALL SERVERS dans EVENTS. Lu à chaque commande, message et
	-- construction de l'écran ; l'abonnement se prend au démarrage du serveur (rallumé par ConfigService : les serveurs suivants
	-- reçoivent, pas encore Hot). Éteint en PROD (C2) ; false = StartEventAll refusée, aucun abonnement, EVENTS comme avant.
	AdminEventsAllServers = true,
	-- L-901 point 3 : la même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	AdminEventsAllServersDev = true,
	-- L-871 (Clément 13/12 et 14/12) : les 5 décors validés (EVT-002) branchés : thèmes MONEY RAIN, SPEED STORM, DISCO, METEOR SHOWER
	-- ajoutés à Config/AdminAbuse.Themes (lançables, onglet THEMES), et un boost lancé seul prend le décor de son thème
	-- (BoostThemes : Luck → CLOVERFALL, Cash → MONEY RAIN, Speed → SPEED STORM, pour sa durée, EventThemeController) ; icône de la
	-- pastille de Speed = la basket rouge. Lu au chargement de Config/AdminAbuse (serveur et client : prochain serveur). Éteint en
	-- PROD (C2) ; false = CLOVERFALL seul, Luck seul porte son décor, exactement comme avant.
	AdminBoostDecors = true,
	-- L-871 : la même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	AdminBoostDecorsDev = true,
	-- L-904 point 1 (Clément 14/12 : « dès que tu donnes des billets, tu donnes aussi de la speed ») : chaque argent du calendrier
	-- (Daily) et du temps de jeu (Playtime) donne en plus de la Vitesse : autant de minutes de tapis que de minutes d'argent, au
	-- gain par seconde du tapis du joueur (calcul des packs de Speed, L-807 : sans bulle, événement ni admin abuse), décidé et
	-- versé par RewardService dans la même réclamation (StatsService.AddSpeed). Cases d'argent : RewardName « N min cash »,
	-- RewardSpeed « +N min speed » et SpeedIcon visibles ; ailleurs RewardSpeed et SpeedIcon cachés (RewardsController). Lu à
	-- chaque réclamation et peinture. Éteint en PROD (décision C2 : argent) ; false = l'argent seul et les textes d'avant.
	RewardCashSpeed = true,
	-- L-904 : la même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	RewardCashSpeedDev = true,
	-- L-904 (Clément 14/12, choix final : Dragon Egg) : le 7e jour du calendrier donne l'objet Z5_OeufDeDragon (Config/Rewards.
	-- DailyDragonEgg, comme l'objet fixe du temps de jeu : sans mutation ni poids tirés ; inventaire plein, refusé sans rien noter) ;
	-- case Day7 : son icône (ICON_Z5_OeufDeDragon), son nom (RewardName) et son $/s (RewardValue, Formulas.ItemIncome). Lu au
	-- chargement de Config/Rewards. Éteint en PROD (décision C2) ; false = le 7e jour d'avant.
	DailyDragonEgg = true,
	-- L-904 : la même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	DailyDragonEggDev = true,
	-- L-904 point 3 : les petites étoiles de Clément (attribut UIAnim = "Twinkle", période UIAnimPeriod) scintillent : taille,
	-- transparence et rotation (Controllers/UI/UiAttrFx, sous Features.UiAttrFx ; valeurs Config/UiMotion.AttrFx.Twinkle), rien
	-- écran fermé ni avec « animations réduites ». Lu au branchement de chaque élément. Éteint en PROD (C2) ; false = immobiles.
	UiTwinkle = true,
	-- L-904 : la même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	UiTwinkleDev = true,
	-- L-904 points 4 (Daily v22, Temps de jeu v23 de Clément) : contour du jour courant Streak.Today_DayN (frère de DayN) au lieu
	-- de DayN.Today s'il existe ; cases du temps de jeu : contour Today_Preview_<i> sur la case prête, « READY! » dans RewardName,
	-- la case se touche pour la prendre, objet fixe : nom dans RewardDesc et $/s dans RewardValue (RewardsController). Lu à chaque
	-- branchement et peinture. Éteint en PROD (C2) ; false = comme avant.
	RewardsCardsV23 = true,
	-- L-904 : la même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	RewardsCardsV23Dev = true,
	-- L-905, Next Zone (Clément 14/12, UI-018) : l'objectif de vitesse BB_TreadmillGoal n'est plus posé au-dessus du panneau
	-- d'amélioration du tapis ; son contenu est accroché au HUD (UI_HUD), en haut au centre : il descend du haut de l'écran
	-- quand le joueur monte sur le tapis (attribut TrainingMachine = "Treadmill"), reste tant qu'il y est, remonte quand il en
	-- descend. TreadmillGoalController, lu à chaque passage (0,25 s) ; TreadmillGoalBoard doit être allumé aussi. Éteint en
	-- PROD (décision C2) ; false = le billboard au-dessus du panneau, exactement comme avant.
	NextZoneTreadmillOnly = true,
	-- L-905 : la même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	NextZoneTreadmillOnlyDev = true,
	-- L-905, bandeaux Unlock (Clément 14/12, UI-018 v7.4) : quand l'argent paie la prochaine amélioration du tapis, la
	-- prochaine arme ou le prochain trail, UI_NextPurchase descend du haut de l'écran 7 s (un seul à la fois, 30 s entre
	-- deux, une fois par article et par séance, jamais sur le tapis, en poursuite, en portage ni pendant le tuto). BUY :
	-- tapis = achat tout de suite par BuyItem (le serveur décide), animation du niveau obtenu ; arme ou trail = la boutique
	-- s'ouvre sur la carte de l'objet (tout de suite près du comptoir, sinon à l'arrivée). UnlockBannerController,
	-- WeaponShopController.OpenOn, AuraShopController.OpenOn ; lu à chaque contrôle (1 s) et à chaque clic. Éteint en PROD
	-- (décision C2 : achats, argent) ; false = aucun bandeau, exactement comme avant.
	UnlockBannerAction = true,
	-- L-905 : la même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	UnlockBannerActionDev = true,
	-- Boutique Robux du 14/12 (Clément, L-886, L-888, L-890, L-901 ; réponses de L-892 points 4 à 6). Lus au chargement de
	-- Config/Monetization (pris au prochain serveur), sauf RobuxTierCardsV86 (à chaque rafraîchissement de la boutique).
	-- L-886 : VIP à +15 % de revenus et +15 % de gains du tapis, plus de +10 s de verrou (CurtainBonus) ; deux produits
	-- « ×2 Cash » et « ×2 Speed » (CashX2, SpeedX2 : 30 min, joueur seul, 19 R$ ; un rachat ajoute 30 min), attributs du
	-- Player CashX2Until et SpeedX2Until (os.time() de fin). Un boost déjà payé garde son effet coupé. Éteint en PROD
	-- (décision C2 : argent, achats) ; false = VIP à +10 % et +10 s, aucun produit ×2, exactement comme avant.
	VipAndX2Boosts = true,
	-- L-886 : la même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	VipAndX2BoostsDev = true, -- Cantin 17/12 tard : sorti de la Réserve (« tu peux les mettre en place maintenant ») ; PROD : produits CashX2 / SpeedX2 à créer, achats réels avant d'allumer (C2)
	-- L-888 : prix de secours de Server Luck ×2 / ×4 / ×8 à 19 / 49 / 99 R$ (avant 149 / 399 / 999). Règle « ×4 seulement
	-- si ×2 tourne » inchangée (ServerLuckStairs). Les prix du Creator Hub se changent à part. Éteint en PROD (C2 : achats) ;
	-- false = 149 / 399 / 999, comme avant.
	ServerLuckLowPrices = true,
	-- L-888 : la même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	ServerLuckLowPricesDev = true, -- Cantin 17/12 tard : mise à jour monétisation faite maintenant, sortie de la Réserve
	-- L-890 (boutique v8.6, Clément 13/12) : avec RobuxTierCards, la carte unique de chaque échelle (Cash, Speed, Server
	-- Luck) écrit aussi les éléments v8.6 qu'elle porte (TitleMult, Title, GainFrom, Gain ; au dernier palier « MAX » dans
	-- Price, RobuxIcon, GainFrom et GainArrow cachés, voile DisabledVeil, achat sans effet) et fait un petit pop (1,06 → 1 en
	-- 0,2 s) quand elle passe au palier suivant. Carte sans ces éléments : comme avant. Éteint en PROD (C2) ; false = comme
	-- avant.
	RobuxTierCardsV86 = false,
	-- L-890 : la même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	RobuxTierCardsV86Dev = false,
	-- L-901 : produit « Lock 10 min » (Lock10, 30 R$, verrouille sa boutique 10 min ; vendu seulement où Features.ShopLock
	-- n'est pas coupé ; livré par SkillTreeService.LockFor, à ajouter) et carte du gamepass FastOpen renommée « Long Lock »
	-- (nom et texte seulement ; l'effet ×2 du verrou est à part). Éteint en PROD (C2 : achats) ; false = ni Lock 10 min, ni
	-- Long Lock : Quick Lock, exactement comme avant.
	LockOffersL901 = true,
	-- L-901 : la même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	LockOffersL901Dev = true, -- Cantin 17/12 tard : mise à jour monétisation faite maintenant, sortie de la Réserve
	-- L-853 (Clément 13/12, UI-022) : les barres que le CODE crée lui-même (repli du tuto : ProgressBar, Goal.GoalBar,
	-- remplissage du maintien HoldRing.Fill) prennent le style « barre de PV » validé (Config/BarStyle, Controllers/UI/
	-- BarStyle : coins droits, piste bleu nuit, bord fin, remplissage lime et reflet). Les barres de Clément sont stylées par
	-- son script. Lu à la création de la barre. Visuel seulement ; false = barres grises et or, exactement comme avant.
	BarsHpStyle = true,
	-- L-853 : la même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	BarsHpStyleDev = true,
	-- L-900 (audit du DEV en Play, 13/12 ; docs/claude/taches/AUD-002.md) : ce que le code écrivait à tort par-dessus les
	-- écrans validés de Clément. (1) boutique Robux : les cartes d'exemple Preview_* de GridLarge et GridWide sont retirées
	-- comme celles de Grid, une offre va dans la grille dont une carte d'exemple porte son icône (IconAsset), sinon Grid ;
	-- (2) UI_Offline ne se rouvre pas tant qu'une autre fenêtre (PanelFocus) est allumée ; (3) FramewispFx : aucun reflet
	-- FW_GleamShine sur un bouton grisé (DisabledShade ou DisabledVeil visible) ni sur LabelShadow ; (4) temps de jeu :
	-- Timer visible sur la case prête (« READY! ») ; (5) images de la page Free Gift préchargées à la liaison de UI_Rewards ;
	-- (6) améliorations : Header.BalanceBox.BalanceLabel = solde ; (7) UI_Upgrades est une fenêtre (une fenêtre ouverte cache
	-- le reste de l'UI, L-430). Lu à chaque appel, sauf (1) et (7) à la liaison de l'écran. false = exactement comme avant.
	UiMatchMockups = true,
	-- L-900 : la même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	UiMatchMockupsDev = true,
	-- L-905, 14/12 soir (Clément a rejoué le tuto du DEV au format téléphone : « toujours pas bon ») : correctifs du tuto v5,
	-- par-dessus TutorialV5 (allumé aussi). (1) chevrons jaunes au sol (FX_Tuto_GroundArrows) et flèche rouge du monde
	-- (FX_Tuto_Arrow3D) de Clément, clonés dans la caméra, à la place de la ligne d'écran et de la flèche sur la cible
	-- (modèles absents : comme avant) ; (2) rectangle et main posés sur un élément d'écran d'après l'AbsolutePosition des deux
	-- écrans (plus de 58 px trop haut) ; (3) GO TO YOUR SHOP : le rectangle prend la hauteur réelle de la boutique (plus de
	-- plafond Config/Tutorial.V5.WholeHeight) ; (4) pendant le tuto, ADMIN et les colonnes de boutons du HUD masqués
	-- (Controllers/UI/HudMask, Tutorial.V5.Mask), rendus à la fin. TutorialController, TutorialV4Controller ; lu à chaque
	-- image. Éteint en PROD (décision C2 : première minute du joueur) ; false = le tuto v5 d'avant ce correctif, exactement.
	TutorialV5Fix = true,
	-- L-905 : la même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	TutorialV5FixDev = true,
	-- L-856 (Clément, L-892 point 8 « OK V0 » ; panneau Admin v7, onglet POLLS et écran joueur UI_Poll) : un admin de
	-- Config/Admin.UserIds lance un sondage sur ce serveur (question, 2 à 4 réponses, 30 s à 2 min ; texte filtré par Roblox),
	-- chaque joueur vote une fois, résultat à la fin (AdminPollService, Config/Admin.PanelV6.Polls ; remotes AdminPoll, PollVote,
	-- PollState). Lu à chaque appel. Allumé (Cantin, 22/12 : « oui, tu peux allumer ») ; false = aucun sondage, remotes ignorés, exactement comme avant.
	AdminPollsTab = true,
	-- L-856 : la même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	AdminPollsTabDev = true,
	-- L-856 (Clément, onglet TITLES de l'admin v7 ; ajout du 14/12) : titres de la semaine FASTEST, RICHEST, BEST THIEF (AWARD au
	-- n° 1, jusqu'au lundi 00:00 UTC ; DataStore AdminWeeklyTitles_v1 à l'UserId) et GIVE TITLE pour toujours (champ TitlesGranted
	-- du profil) ; AdminTitlesService, PlayerTitleService, Config/Titles. Sauvegardes : éteint en PROD jusqu'au test humain (C2) ;
	-- false = aucun titre de la semaine, GIVE TITLE pour la session seulement, TitlesGranted jamais lu ni écrit, comme avant.
	AdminTitlesTab = true,
	-- L-856 : la même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	AdminTitlesTabDev = true,
	-- L-911 (Clément, 15/12) : pub récompensée du tapis. Sur son tapis, la carte AdCard de UI_TreadmillAd_F2R propose une pub
	-- (AdService, seulement si une pub est disponible et le produit AdSpeedX2 créé) ; après la pub vue en entier, le reçu
	-- (ProductPurchaseChannel.AdReward, idempotent par PurchaseId comme un achat) donne ×2 sur les gains du tapis pendant 30 s
	-- (Config/Monetization.TreadmillAd ; AdRewardService, TreadmillAdController, MonetizationService). Lu au démarrage du
	-- serveur et du client. Achat et première minute : éteint en PROD (C2) ; false = ni carte, ni remote, ni produit vendu,
	-- exactement comme avant.
	TreadmillAd = true,
	-- L-911 : la même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	TreadmillAdDev = true, -- Cantin 17/12 tard : mise à jour monétisation faite maintenant, sortie de la Réserve
	-- L-911 (pre-roll, 15/12 ; PREROLL-1712, Cantin 17/12) : un joueur encore devant la pub de chargement (Player.Presence pas
	-- Connected) a son profil chargé pendant la pub, mais DataService ne le donne au jeu qu'à Connected (au plus
	-- Shared/PreRoll.MaxWait = 30 s depuis l'arrivée, secours si la fin de pub ne vient jamais), donc ni parcelle (rien à lui
	-- voler), ni revenus, ni tapis, ni tuto, ni minuteurs de récompenses, de potions ou du pack de départ. Lu à chaque
	-- arrivée. Première minute du joueur : éteint en PROD (C2) ; false = profil chargé à l'arrivée, exactement comme avant.
	PreRollWait = true,
	-- L-911 : la même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	PreRollWaitDev = true,
	-- L-914 (Clément 15/12, Cantin : « teinte unique ») : chaque bulle payante du tapis prend la couleur de son icône validée
	-- (Config/Bubbles.Client.PaidTints : ×10 violet, ×20 rouge, ×50 et ×100 arc-en-ciel qui tourne en TintSpinSeconds s) sur
	-- le seul modèle BB_TrainBubblePaid (BubbleController, lu à chaque bulle). Visuel seulement. Éteint en PROD (C2) ;
	-- false = bulle payante exactement comme avant.
	BubblePaidTints = true,
	-- L-914 : la même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	BubblePaidTintsDev = true,
	-- L-910 point 8 (Cantin 15/12 : le code s'adapte aux écrans F2R validés de Clément) : IndexController lit l'Index validé
	-- UI_Index_F2R (ou ce même écran renommé UI_Index) dans sa structure (onglets WORLD, onglet de zone, Cards.Template,
	-- ItemPanel, ZonePanel, UnlockedBar, ClaimAllButton) ; lu à chaque ouverture et à chaque écran ajouté. Visuel et lecture
	-- seulement (même remote ClaimIndexReward). Éteint en PROD (C2) ; false, ou écran absent = UI_Index_v3 exactement comme avant.
	IndexF2R = true,
	-- L-910 : la même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	IndexF2RDev = true,
	-- L-910 point 8 (décision de Cantin du 15/12 : le code s'adapte aux écrans F2R validés de Clément) : le panneau admin lit
	-- l'écran F2R de Clément (UI_Admin_F2R, ou UI_Admin dont le Root porte l'attribut F2R) dans sa nouvelle structure
	-- (AdminController, Admin/PanelF2R) : onglets sans attribut Page, cinq onglets Frame, thèmes et événements dans ABUSE,
	-- titres fixes, MutationButton, PassKindButton, LaunchEventButton, EnvChip. Rien n'est construit dans cet écran. Lu à chaque
	-- branchement de l'écran. Éteint en PROD (C2) ; false = ancien écran UI_Admin exactement comme avant.
	AdminF2R = true,
	-- L-910 : la même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	AdminF2RDev = true,
	-- Audit copie conforme 15/12 (décision de Cantin : corriger les écarts prouvés entre feel2_proto de Clément et le jeu ;
	-- docs/claude/notes/2026-12-15_audit-copie-conforme.md, partie A1 § 2) : ressenti de la poursuite repris du prototype.
	-- MusicController (lu à chaque revue) : MUS_Heist monte en Music.ProtoChase.HeistFadeIn s et descend en HeistFadeOut s ;
	-- ChaseFeelController (lu à chaque phrase) : phrases du vigile ChaseFeel.ProtoLines (« COME HERE! »), répétitions
	-- possibles. Éteint en PROD (C2) ; false = musique et phrases exactement comme avant.
	ProtoFidelityChase = true,
	-- Audit copie conforme 15/12 : la même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	ProtoFidelityChaseDev = true,
	-- Audit copie conforme 15/12 (docs/claude/notes/2026-12-15_audit-copie-conforme.md, parties A1, A2, D ; décision de Cantin :
	-- corriger les écarts prouvés entre les prototypes validés de Clément et le jeu) : valeurs de Config/UiMotion.ProtoFidelity,
	-- lues par Controllers/UI/Motion.ProtoFidelity à chaque usage. Onglets qui sortent puis rentrent (Motion.Swap : inventaire,
	-- récompenses, améliorations) ; réglages (rond tenu ×1,35, Knob.Halo, clic au lâcher du curseur, pop de ChoiceLabel) ;
	-- CounterPop effacé 1,6 s après son apparition ; choix du receleur un par un ; Idle = Wiggle amorti (3 allers-retours) ;
	-- UI_Offline (5 éléments en cascade, CashIcon qui se balance) ; survol de l'Icon des cartes de UI_Inventory (×1,1, −5°) ;
	-- « RUN! » : retour 1,18 → 1 en Quad Out et inclinaison à sin(t × 14) (feel2_proto).
	-- Visuel seulement, aucun remote. Éteint en PROD (C2) ; false = exactement comme avant.
	ProtoFidelityUi = true,
	-- Audit copie conforme 15/12 : la même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	ProtoFidelityUiDev = true,
	-- L-912 (décision de Cantin du 15/12 : « copie conforme » de la démo v22b validée par Clément le 15/12,
	-- tools/clement/colis_ouverture_v22_demo.luau) : chez l'ouvreur d'un colis de rayon de magasin PNJ, la cinématique v22b
	-- jouée telle quelle (ShelfOpen/CinemaV22, branchée par ShelfOpen/CinemaV22Scene et RevealController.beginV22) : caisse
	-- qui tombe au sol de l'allée, sans le joueur, réussites du crochetage rejouées avec PERFECT sous la LUCK, caisse qui
	-- blanchit et s'ouvre, index en silhouettes, « 1 IN » qui roule, poids, mutation. Décoratif et local : objet, rareté,
	-- poids, mutation, luck et cote viennent du serveur. Lu au début de chaque ouverture. Éteint en PROD (décision C2) ;
	-- false = l'ouverture d'aujourd'hui, exactement.
	UnboxCinemaV22 = true,
	-- L-912 : la même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	UnboxCinemaV22Dev = true,
	-- Audit copie conforme 15/12 (Cantin : corriger les écarts prouvés entre les prototypes validés de Clément et le jeu,
	-- docs/claude/notes/2026-12-15_audit-copie-conforme.md parties B et C) : effets du monde. (1) badge de l'antivol collé à
	-- l'objet posé (rayon de pose qui touche ses pièces, tools/clement/antivol_tag_proto.luau ; AntiTheftChains) ; (2) paillettes
	-- de chaque coup sur une vitrine aux valeurs de tools/clement/vitre_creuse_prototype.luau (Config/Shatter.Particles.HitSparkle,
	-- ShatterController) ; (3) tapis Gold : RunOnly, RunRate et StepEmit de Clément lus (éclat et pièce d'or à chaque apparition
	-- du gain, tools/clement/tapis_gold_proto.luau, L-460 point 2 ; TreadmillFxController). Visuel seulement, lu à chaque usage.
	-- Éteint en PROD (C2) ; false = badge, paillettes et tapis exactement comme avant.
	ProtoFidelityWorld = true,
	-- Audit copie conforme 15/12 : la même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	ProtoFidelityWorldDev = true,
	-- Audit du 15/12 (anomalie du verrou relancé à distance) : le serveur n'arme le verrou de la boutique (remote LockShop et
	-- bouton au sol) que pour le propriétaire vivant à au plus SkillTree.LockServerRange (20) studs de sa porte ou de son
	-- LockButton ; sinon demande ignorée, sans message (SkillTreeService). Le produit « Lock 10 min » (LockFor) n'est pas
	-- concerné. Lu à chaque demande. Éteint en PROD (C2) ; false = aucun contrôle de position, exactement comme avant.
	LockShopServerRange = true,
	-- La même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	LockShopServerRangeDev = true,
	-- Audit du 15/12 (droit à l'effacement, RTBF ; agents/fix-1512/rtbf-rapport.md) : plus aucune clé de DataStore partagée ne
	-- garde l'UserId ou le nom d'un joueur. (1) Feedback_v1 (FeedbackService) : les messages écrits dans la clé du jour n'ont plus
	-- de champ uid (texte filtré, zone, version, job, kind seulement ; la file en mémoire et « /feedback » de ce serveur le gardent).
	-- (2) AdminLog_v1 (AdminService) : la ligne d'un admin va dans SA clé « User_<UserId> » (Config/Admin.ProdSafety.LogUserKey,
	-- UserIds posés sur la clé), sans la cible (target, tuid retirés, son nom remplacé dans msg et args) ; une tentative de
	-- non-admin va dans la clé du jour, anonyme (ni by, ni uid, ni args). L'onglet LOG (AdminPanelService) lit aussi les clés
	-- « User_<UserId> » des admins de Config/Admin.UserIds. Lu à chaque vidage et à chaque lecture. Éteint en PROD (C2) ; false =
	-- clés de jour et champs exactement comme avant. Anciennes clés de jour : gardées et lues telles quelles (voir le rapport).
	RtbfKeysFix = true,
	-- Audit du 15/12 : la même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	RtbfKeysFixDev = true,
	-- L-467 partie 4 (Cantin, 15/12) : sur son tapis, SpeedBoostButton (HUD, l'offre de vitesse) bat comme une pastille « ! » (UIScale
	-- Pulse 1 → 1,15 → 1 en 0,8 s, Shared/AlertBadge) tant qu'il est montré ; jamais ailleurs. Visuel seulement (HudMenuController).
	-- Lu à chaque rafraîchissement. Éteint en PROD (décision C2) ; false = bouton fixe, exactement comme avant.
	TreadmillSpeedOffer = false,
	-- L-467 partie 4 : la même chose dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev). Cantin (16/12) : plus
	-- de zoom sur le bouton x2 SPEED du tapis, éteint aussi dans le DEV.
	TreadmillSpeedOfferDev = false,
	-- L-467 partie 3 (Cantin, 15/12, en argent seulement) : quand tous les présentoirs débloqués sont pris, « +1 DISPLAY » dans
	-- UI_Displayed.Dock.Panel.MoreSlots (Title, CashButton.Price.Amount : prix en $ du présentoir suivant, Shared/ShopFloor.StandCost) ;
	-- le clic envoie BuyItem("DisplaySlots"), le serveur décide (ShopService). Sans MoreSlots dans l'écran : rien (DisplayedController).
	-- Lu à chaque rafraîchissement. Éteint en PROD (décision C2, achat) ; false = pas de MoreSlots, exactement comme avant.
	DisplaySlotOffer = true,
	-- L-467 partie 3 : la même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	DisplaySlotOfferDev = true,
	-- L-467 partie 2 (Cantin, 15/12) : le prix Open Now du palier (19 ou 39 R$, Monetization.LockedSkipTier, le palier que le
	-- serveur proposerait) s'écrit dans BB_AntiTheft.OpenNowPrice (TextLabel facultatif de Clément) chez le propriétaire, pendant
	-- l'antivol, quand Open Now est proposé (OpenNowOnLocked). Élément absent : rien n'est créé. Lu à chaque rafraîchissement
	-- (UnboxController). Éteint en PROD (C2) ; false = l'étiquette exactement comme avant.
	OpenNowPriceTag = true,
	-- L-467 partie 2 : la même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	OpenNowPriceTagDev = true,
	-- L-467 (6, 7 ; Cantin 15/12 tard) : le Starter Pack s'ouvre seul, une seule fois par profil (Monetization.StarterAutoShown,
	-- sauvegardé), Shared/AutoOffer.StarterDelay (180) s après la fin du tuto (attribut TutorialStep à 0), ou après l'arrivée
	-- d'un joueur qui l'a passé ou déjà fini ; seulement si son offre d'1 h court encore (StarterPackEndsAt) et qu'il ne l'a pas
	-- acheté. Le serveur décide (MonetizationService pose l'attribut StarterPackAutoOpen) ; le client ouvre UI_StarterPack
	-- (NoThanksButton ferme) ou, sans lui, la boutique Robux (StarterPackOfferController), jamais pendant le tuto, une
	-- poursuite, une ouverture de colis ou une autre fenêtre. Lu à chaque tour. Éteint en PROD (C2 : achat et sauvegarde, test
	-- humain) ; false = rien ne s'ouvre seul, rien n'est écrit dans le profil, exactement comme avant.
	StarterPackAuto = true,
	-- L-467 : la même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	StarterPackAutoDev = true,
	-- L-467 (8 ; Cantin 15/12 tard) : une offre ouverte seule à la fois (Shared/AutoOffer) : au moins AutoOffer.Gap (180) s entre
	-- deux ouvertures automatiques, et le Starter Pack avant le Free Gift quand les deux attendent (FreeGiftAutoOpen,
	-- RewardsController ; StarterPackOfferController). Client seulement, lu à chaque tour. Éteint en PROD (C2) ; false = chaque
	-- offre suit sa seule garde, exactement comme avant.
	AutoOfferQueue = true,
	-- L-467 : la même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	AutoOfferQueueDev = true,
	-- L-467 partie 1 (Cantin 15/12 tard : « 5 produits +1 LEVEL, 19 à 299 R$ ») : bouton Robux « +1 LEVEL » sur le panneau du
	-- tapis (RobuxButton, UpgradeController), chez le propriétaire, hors tuto, sous le niveau max et quand le produit du palier
	-- existe ; le clic demande la fenêtre d'achat au serveur (remote PromptLevelSkip), qui choisit le palier selon le niveau
	-- (Config/Monetization.LevelSkip) ; le reçu monte le tapis d'un niveau comme l'achat en $ (ShopService.GrantTreadmillLevel).
	-- Lu à chaque appel. Éteint en PROD (C2 : achat, test humain) ; false = bouton caché, remote inerte, aucune fenêtre
	-- d'achat, exactement comme avant (un reçu déjà payé reste livré).
	TreadmillLevelRobux = true,
	-- L-467 partie 1 : la même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	TreadmillLevelRobuxDev = true, -- Cantin 17/12 tard : mise à jour monétisation faite maintenant, sortie de la Réserve
	-- Clément (16/12, L-933) : on voit à travers les murs de certains magasins quand on est collé au mur et qu'on tourne la
	-- caméra. Controllers/CameraWallController ramène la caméra devant le mur (lancer de sphère, Config/Camera.Wall*,
	-- Shared/CameraWall). Lu au démarrage du client. Interrupteur PROD : false ; false = exactement comme avant (rien ne
	-- touche la caméra). Allumé en DEV (et TEST, LAB) par la variante Dev.
	CameraWallFix = true,
	CameraWallFixDev = true,
	-- Clément (16/12, L-935 point 21) : « les passants sont trop linéaires » : PasserbyService varie leur balade (allure par
	-- passant et par tronçon, demi-tours, arrêts plus fréquents et plus longs, léger zigzag ; Config/Passerby.
	-- Variety). Lu à chaque pas du passant (table vivante de LiveFeatures). PROD : false ; false = la balade d'avant, au pas près.
	CrowdVariety = true,
	CrowdVarietyDev = true,
	-- Lot G du 16/12 (Clément, L-929 point 2, L-935 points 10, 11, 15, 17 et 18 ; Config/HudFixes1612) : (a) les bonus de
	-- BottomRow (+0 %, ×2 Cash, ×2 Speed, VIP) passent en pastilles d'événement en bas à droite, bulle au survol (EventPills
	-- et HudMenu) ; (b) plus de gros « +$X » qui vole à l'encaissement des gains hors ligne (GainController) ; (c) plus de
	-- liseré jaune sur les bulles payantes (BubbleController) ; (d) un petit « +$X » monte de la plaque ramassée (GainController) ;
	-- (e) un tic pendant le glissement des curseurs MUSIC et SOUND EFFECTS (SettingsController) ; (f) le tic du tapis à
	-- chaque gain affiché, aussi sans bulle (TreadmillRhythmController). Lu à chaque usage. Éteint en PROD (C2 : visuel et
	-- confort, banc vert puis accord de Cantin) ; false = exactement comme avant.
	HudFixes1612 = true,
	-- Lot G : la même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	HudFixes1612Dev = true,
	-- L-934 (Clément 16/12, tuto v7 validé ; TUT-002 section v7) et constats du Play de L-932 : par-dessus TutorialV5 et
	-- TutorialV5Fix (Config/Tutorial.V7). Une action par consigne, aucune sous-ligne (sauf « $X / $110 » et le cadeau), rien
	-- pendant l'ouverture sauf le crochetage ; tout le HUD, les annonces, bandeaux, offres et pubs cachés (HudMask, clé
	-- Tutorial), barre d'objets seulement quand une case est éclairée ; coche et tic à chaque consigne réussie ; objet du tuto
	-- mis en main et mode pose lancé dans sa boutique ; antivol « WAIT {n} SECONDS » ; « +$X » sur la plaque ; plus de
	-- BreakFaster ; la nuit d'un vol : le tapis ; rectangle gardé dans l'écran, flèche de bord jamais en bas, pas de chevron
	-- sous les pieds ; plus de reprise à l'étape 4 pour un ancien objet sous antivol. TutorialService, TutorialController,
	-- TutorialV4Controller, Shared/TutorialV4 ; lu à chaque contrôle et à chaque passe. Éteint en PROD (décision C2 : première
	-- minute du joueur) ; false = le tuto v5 d'aujourd'hui, exactement.
	TutorialV7 = true,
	-- L-934 : la même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	TutorialV7Dev = true,
	-- L-929 point 3 et L-935 points 14 et 20 (Clément, 16/12 ; RobuxShopController, lu à chaque appel) : boutique Robux v26.
	-- La carte VIP du haut (GamepassesSection.VipFeatured) s'achète par son BuyButton (même chemin que les autres cartes : prix
	-- lu chez Roblox, fenêtre d'achat au clic seulement) et la carte VIP n'est plus clonée dans la grille ; les boutons « + » du
	-- HUD (CashPlusButton, SpeedPlusButton) ouvrent la boutique sur CashSection ou SpeedSection ; l'ombre F2R_Shadow_<Nom> d'un
	-- texte écrit par la boutique reçoit le même texte (L-927 point 1). Éteint en PROD (C2 : achat, test humain) ; false =
	-- VipFeatured inerte, VIP dans la grille, « + » sans effet, ombres non écrites, exactement comme avant.
	RobuxShopFixes1612 = true,
	-- L-929 / L-935 : la même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	RobuxShopFixes1612Dev = true,
	-- Lot K du 16/12 (Cantin) : avec NpcWindowRegen, un joueur resté DANS le magasin voit la vitrine se refaire et croit ne
	-- plus pouvoir sortir. Pour lui seul (sur son client, NpcGlassController), la vitrine refaite est invisible tant qu'il a
	-- le droit de la traverser (dans le magasin ou en train d'en sortir) ; sorti, elle redevient normale. Les autres joueurs
	-- la voient comme avant. Sans effet si NpcWindowRegen est coupé. Lu à chaque tour. Éteint en PROD (C2 : visuel et confort,
	-- banc vert puis accord de Cantin) ; false = exactement comme avant.
	WindowRegenHiddenInside = true,
	-- Lot K : la même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	WindowRegenHiddenInsideDev = true,
	-- L-933 / L-931 (Clément 16/12 : « simplifier en gros le vol ») : lot des vigiles, quatre interrupteurs.
	-- (1) GuardNoTurnOnGlass : à la casse de la vitrine, le vigile de ronde ne se tourne plus vers elle (plus d'arrêt ni de
	-- regard GuardInspect sur le bruit) ; au plus un « ? » au-dessus de sa tête, copie du billboard facultatif BB_GuardSuspicious
	-- de Clément (ReplicatedStorage/Assets/UI ; absent : rien), Guards.Inspect.NoiseMarkTime s (Guard/GlassMark). Lu à chaque
	-- casse. Éteint en PROD (C2) ; false = il se tourne vers la vitrine comme avant.
	GuardNoTurnOnGlass = true,
	-- L-933 : la même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	GuardNoTurnOnGlassDev = true,
	-- (2) GuardSightRadiusV2 : portée de repérage du vigile de jour réduite (Guards.Alert.Range 35 → Guards.SightRadiusV2.Range,
	-- zone de suivi Notice.Trot2xRange 70 → 2 × cette portée) ; cône dessiné, lampe et détection du serveur la suivent (lue au
	-- chargement de Config/Guards : pris au prochain serveur). Éteint en PROD (C2) ; false = 35 et 70 comme avant.
	GuardSightRadiusV2 = true,
	-- L-933 : la même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	GuardSightRadiusV2Dev = true,
	-- (3) SingleGuideArrow : une seule flèche en courant avec l'objet : pendant le tuto, les chevrons du braquage
	-- (TensionController, FX_ChaseChevron) se taisent et laissent la flèche du tuto. Lu par TensionController (hors du lot C :
	-- branchement à faire, voir le rapport du lot). Éteint en PROD (C2) ; false = comme avant.
	SingleGuideArrow = true,
	-- L-933 : la même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	SingleGuideArrowDev = true,
	-- (4) ChasePingRoundTrip (T-116) : GetNetworkPing donne l'aller-retour (doc Roblox) : retard compensé du vigile calculé avec
	-- ping × Chase.LagPingFactorRoundTrip (1) au lieu de × Chase.LagPingFactor (2), et Guards.ConeMatch de même (lus au
	-- chargement de Config/Chase et Config/Guards : pris au prochain serveur). Éteint en PROD (C2) ; false = × 2 comme avant.
	ChasePingRoundTrip = true,
	-- T-116 : la même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	ChasePingRoundTripDev = true,
	-- (5) StoreReentryFree (Cantin 16/12 : « on casse, on entre, on ressort, et en rentrant on est téléporté dehors ») : avec
	-- NpcWindowRegen, sortir d'un magasin PNJ ne le ferme plus pour ce joueur (plus de Locked à la sortie, plus de sortie
	-- forcée) ; tant que la vitrine est cassée, il entre et ressort librement (StoreHeistService.ReentryFree, lu à chaque
	-- sortie). Éteint en PROD (C2) ; false, ou NpcWindowRegen coupé = fermé pour lui à la sortie, comme avant.
	StoreReentryFree = true,
	-- Lot C : la même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	StoreReentryFreeDev = true,
	-- Lot D du 16/12 (retours de Clément sur l'admin : L-929 point 1, L-935 points 3, 13 et 19, L-930 point 5 ; AdminService,
	-- Admin/PanelV5, PanelV6b, AdminController, PollController, EventThemeController, Config/Admin) : GIVE MONEY sans borne de
	-- faute de frappe hors PROD (« 2Qa » lu), GIVE WEAPON (commande GiveWeapon), icônes des cartes de GIVE, STOP du camion, du
	-- fourgon et de la Fortune Vault (StartEvent StopTruck, StopVan, StopFortune) et un rang STOP par événement en cours, camion
	-- et fourgon lancés par l'admin l'un pendant l'autre, champs de boost vidés après LAUNCH, STOP d'un thème qui arrête aussi
	-- ses boosts (pastille comprise), sondage en cours toujours visible dans POLLS, écran UI_Poll_F2R lu, ciels de plusieurs
	-- boosts ensemble. Lu à chaque appel (Config/Admin : au chargement). false = exactement comme avant.
	AdminFixes1612 = true,
	-- La même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	AdminFixes1612Dev = true,
	-- Lot H du 16/12 (Clément, L-935 point 12, L-929 point 6, L-932 point 3) : panneaux d'achat et Next Zone, partie visuelle.
	-- Bandeau Unlock (UI_NextPurchase, UnlockBannerController) : un clic sur le bouton vert posé DANS BuyButton / CloseButton
	-- (Pill) compte comme un clic sur le bouton. Next Zone (TreadmillGoalController) : avec le panneau validé v7.4
	-- (Panel.Progress.Label présent), Title « ZONE n », Panel.Hint « SPEED REQUIRED » de Clément visible, Panel.Progress.Label
	-- « vitesse / requise » ; sur le HUD, le cadre a la largeur du bandeau UI_NextPurchase. Lu à chaque clic et passage.
	-- Éteint en PROD (C2) ; false = exactement comme avant.
	SignsFix1612 = true,
	-- Lot H : la même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	SignsFix1612Dev = true,
	-- Lot H (L-932 rappel a, décision de Cantin du 16/12) : BUY d'une arme ou d'un trail du bandeau Unlock l'achète tout de
	-- suite par BuyItem (UnlockBannerController), partout où le bandeau s'affiche, couloir compris. ShopService l'accepte loin
	-- du comptoir seulement avec UnlockBannerAction allumé aussi, pour la prochaine arme ou le prochain trail non possédés
	-- (même règle que le bandeau), jamais en poursuite, en portage, pendant le tuto (TutorialStep > 0) ni sans personnage
	-- vivant ; prix, argent et droits relus par le serveur. Lu à chaque clic et à chaque achat. Éteint en PROD (C2 : argent,
	-- achats) ; false = BUY ouvre la boutique sur l'objet et le serveur exige le comptoir, exactement comme avant.
	BannerRemoteBuy = true,
	-- Lot H : la même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	BannerRemoteBuyDev = true,
	-- Lot A du chantier de fidélité (16/12), passe A0 (F-006 ; L-932 et L-935 point 1, Clément ; valeurs :
	-- Config/Lockpick.OnOpen.V22Fixes) : corrections fonctionnelles de l'ouverture des colis de rayon avec crochetage, reprises
	-- seules de la branche UnboxV22Fixes (décision de Cantin : ni taps retirés du film, ni film Grosse tronqué). (a) zone du
	-- crochetage posée entière entre 30 et 60 % du tour de l'aiguille ; (d) aiguille partie 0,35 s après l'ouverture au lieu
	-- de 0,8 s ; (e) un test raté ou trop lent ne coupe plus la série : test suivant (« Retry »), puis l'ouverture avec les
	-- réussites gagnées ; (h) plafond du serveur porté à la durée du film v22b le plus long + attente des sons + marge quand
	-- la v22b est allumée (UnboxPlan.serverMaxSeconds). Serveur (Shared/Lockpick, Reveal/OpenPick, UnboxPlan) et client
	-- (LockpickController), lu à chaque série et à chaque ouverture. Éteint en PROD (C2) ; false = exactement comme avant.
	UnboxV22Fixes = true,
	-- A0 : la même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	UnboxV22FixesDev = true,
	-- Lot A, passe A1 (F-002 ; Clément 16/12, L-922 réponse 6 et L-929 point 7) : film v22b dans n'importe quel magasin. Au
	-- lieu de l'assert « Obstacle dans l'allée » de la démo (film arrêté, simple clignement), les meubles qui coupent la vue
	-- entre la caméra du film et la scène sont cachés en local par Reveal/HideShelves (sa règle : sol, murs et plafond
	-- jamais), puis rendus après le film (bloc ADAPT déclaré, ShelfOpen/CinemaV22Scene). Lu à chaque ouverture. Éteint en
	-- PROD (C2) ; false = l'assert de la démo, exactement comme avant.
	CinemaV22AisleFix = true,
	-- A1 : la même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	CinemaV22AisleFixDev = true,
	-- Lot A, passe A1 (F-013 et F-011) : (F-013) les pièces cachées en local par une scène d'ouverture (perso pendant le film
	-- v22b, colis du rayon…) passent par UI/LocalHide, un seul arbitre à compteur : cachées tant qu'une scène les tient,
	-- recachées si un autre code les change, valeur d'avant remise par la dernière ; (F-011) fin du film v22b : le film ne
	-- rend que le champ de vision, RevealController rend la place, le type et le sujet de la caméra dans la même image (coupe
	-- sèche d'aujourd'hui). RevealController, ShelfOpen/CinemaV22Scene ; lu au début de chaque scène. Éteint en PROD (C2) ;
	-- false = exactement comme avant.
	RevealHostFix1612 = true,
	-- A1 : la même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	RevealHostFix1612Dev = true,
	-- Lot A, passe A2 (F-023 ; L-896, BOX-001 v2 validé par Clément le 13/12 : « la taille vient des modèles, pas du
	-- code ») : à l'ouverture d'aujourd'hui (Reveal/Unbox), un colis mis à l'échelle de sa rareté (attribut BoxScale sur le
	-- colis du rayon ou son modèle BOX_) garde sa taille : plus de plancher OPEN_BOX_HEIGHT de 3 studs, même sans
	-- UnboxChestV5. Lu au début de chaque ouverture. Éteint en PROD (C2) ; false (ou colis sans BoxScale) = exactement
	-- comme avant.
	UnboxBoxScaleFloor = true,
	-- A2 : la même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	UnboxBoxScaleFloorDev = true,
	-- Lot A, passe A2 (F-018, première partie) : le niveau « appareil faible » (ShatterController.IsLowEnd : réglage du
	-- joueur, images/s en direct, qualité) est lu UNE fois au début de chaque ouverture et passé tel quel à tous ses modules
	-- (Reveal/Unbox, RevealGrow, Chest, Ceiling, Shelf, UnboxCinema) au lieu d'être relu en pleine scène ; trace DEV
	-- « [Reveal] ouverture … : appareil faible = … (images/s ≈ …) ». La présence des effets validés sur appareil faible et
	-- leur variante allégée attendent Clément (question 9). RevealController ; éteint en PROD (C2) ; false = relu en direct,
	-- exactement comme avant.
	RevealDeviceLevel = true,
	-- A2 : la même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	RevealDeviceLevelDev = true,
	-- Lot A, passe A2 (réponses de Clément du 16/12 sur la v22b, L-922 réponse 3) : (F-007) le colis montré dans le film est
	-- le modèle de la zone du colis du rayon (Shared/BoxModel, attribut BoxModelZone ; repli BOX_<Rareté>), à la largeur
	-- visée de sa rareté ; (F-004, première partie) le flash blanc et le son de la mutation du film ne se jouent que si le
	-- serveur a tiré une mutation d'effet. Blocs ADAPT déclarés (ShelfOpen/CinemaV22), options posées par
	-- ShelfOpen/CinemaV22Scene, lu à chaque ouverture. Éteint en PROD (C2) ; false = BOX_<Rareté>, flash et son de la
	-- mutation du film comme avant.
	UnboxV22Answers1612 = true,
	-- A2 : la même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	UnboxV22Answers1612Dev = true,
	-- Lot A, passe A3 (F-010, première partie) : le film v22b (Audio API, hors du groupe SFX) suit le réglage SOUND EFFECTS
	-- du joueur (attribut SfxVolume, de 0 à 1) sur son bus final (bloc ADAPT déclaré ; ShelfOpen/CinemaV22Scene, lu à chaque
	-- ouverture). La version réduite (« Réduire les mouvements ») attend Clément (question 7). Éteint en PROD (C2) ; false =
	-- volume 1, exactement comme avant.
	CinemaV22PlayerSettings = true,
	-- A3 : la même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	CinemaV22PlayerSettingsDev = true,
	-- Lot A, passe A3 (F-019 ; L-386) : à l'ouverture d'aujourd'hui (Reveal/Unbox), la hauteur d'un son de la scène
	-- (silhouettes, objets jetés, tremblement) est multipliée par celle posée par Clément sur le son, au lieu de la
	-- remplacer. Lu à chaque son. Éteint en PROD (C2) ; false = hauteur réécrite, exactement comme avant.
	UnboxSoundScale = true,
	-- A3 : la même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	UnboxSoundScaleDev = true,

	-- Chantier de fidélité, lot B2 (F-029, L-439 et L-526) : les animations du joueur oubliées, Collect et Sleep (Contract/Animations).
	-- Collect : jouée une fois quand le joueur encaisse sur sa plaque CollectPad (DisplayController, après CashCollect de sa
	-- boutique), sans rien changer au son, au voile ni au compteur d'aujourd'hui. Sleep : AfkController la joue en boucle après 2 min
	-- sans bouger ni toucher aux commandes, hors tapis, et l'arrête au premier mouvement ou à la première touche. Lu à chaque
	-- encaissement et à chaque tic. Éteint en PROD (C2 : visuel et première minute) ; false = ni Collect ni Sleep, exactement comme avant.
	PlayerAnimsL526 = true,
	-- Lot B2 : la même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	PlayerAnimsL526Dev = true,
	-- Chantier de fidélité, lot B1 (16/12, F-026) : un seul calque de secousse de caméra (Controllers/UI/CameraShake) pour la
	-- casse, le verre lancé, la construction et le crochetage : ajouté à Last, retiré avant la caméra de Roblox (plus de
	-- dérive), muet quand une cinématique a la caméra (sauf le crochetage), réglage CAMERA SHAKE lu par le module (portée
	-- d'aujourd'hui : casse et crochetage) ; CameraWall à Camera + 2, après le retour de l'ouverture. Lu à chaque secousse
	-- (CameraWall : au démarrage). Éteint en PROD (C2) ; false = les quatre copies d'avant, exactement comme avant.
	CameraShakeOwner = true,
	-- Lot B1 : la même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	CameraShakeOwnerDev = true,
	-- Lot B1 (F-027) : l'arrêt sur image de la casse passe par AnimationController.FreezePlayer (arrêt partagé StrikeFeel) ;
	-- une vitesse décidée pendant l'arrêt (rythme du tapis, course portée) est celle rendue à la fin. Lu à chaque arrêt.
	-- Éteint en PROD (C2) ; false = vitesse notée au départ rendue, exactement comme avant.
	AnimFreezeFactor = true,
	-- Lot B1 : la même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	AnimFreezeFactorDev = true,
	-- Lot B1 (F-028) : éclats et petits cubes de la casse en sous-pas de 1/30 s au plus (4 au plus) sous 30 images/s, au lieu
	-- d'un pas tronqué (ralenti). Lu à chaque image. Éteint en PROD (C2) ; false = exactement comme avant.
	ShatterSubstep = true,
	-- Lot B1 : la même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	ShatterSubstepDev = true,
	-- Lot B1 (F-087, L-384) : clic Shop_BuildClick de Clément à chaque pièce de la construction « Lego » (ShopBuild.BuildClickSound ;
	-- absent : UI_Click). Lu à chaque pièce. Éteint en PROD (C2) ; false = UI_Click, exactement comme avant.
	ShopBuildClickSound = true,
	-- Lot B1 : la même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	ShopBuildClickSoundDev = true,
	-- Chantier de fidélité, lot C (F-074, Cantin 16/12) : un écran que son code éteint pendant un masque du HUD (poursuite,
	-- fenêtre ouverte, ouverture d'un colis) revenait allumé à la fin du masque. Allumé : UI_ZoneBanner, UI_EventBanner et
	-- UI_AdminAbuseBanner s'écrivent par HudMask.Write (l'intention de leur code est gardée pendant le masque et rendue telle
	-- quelle), et les anciens correctifs locaux (ZoneBannerController a237, EventBannerController EventBannerResync) ne jouent
	-- plus. Aucun visuel neuf. Lu à chaque écriture. Éteint en PROD (C2) ; false = exactement comme avant.
	HudMaskIntent = true,
	-- Lot C : la même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	HudMaskIntentDev = true,
	-- Lot E (F-050) : si l'Index v18c et la v19 (ZonePanel) sont là ensemble, la v19 gagne, quel que soit l'ordre d'arrivée
	-- et le nom (UI_Index_F2R ou UI_Index). Interface seule ; false = le premier écran trouvé, exactement comme avant.
	IndexPreferV19 = true,
	IndexPreferV19Dev = true,
	-- Lot F, F-067 (chantier de fidélité 16/12) : SpeedBoostButton bat par Controllers/UI/Motion (Motion.Pulse, valeurs de
	-- Shared/AlertBadge inchangées) au lieu d'un second UIScale dans le bouton : survol et appui rendus pendant le battement.
	-- Visuel seulement. Lu à chaque rafraîchissement du HUD. Éteint en PROD (C2) ; false = battement par un UIScale Pulse dans le
	-- bouton, exactement comme avant.
	SpeedBoostPulseOwner = true,
	-- Lot F : la même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	SpeedBoostPulseOwnerDev = true,
	-- Lot F, F-052 : Motion.fitLimit mesure un bouton de carte sans la marge du UIPadding TouchPad (zones de toucher de 44 px de
	-- Clément), donc le survol grossit jusqu'au bord de la carte à partir du bouton dessiné. Lu à chaque mesure. Éteint en PROD (C2) ;
	-- false = mesure du bouton avec sa marge, exactement comme avant.
	FitLimitTouchPad = true,
	-- Lot F : la même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	FitLimitTouchPadDev = true,
	-- Lot G du chantier de fidélité (F-043, 16/12) : les pastilles, le ruban et la bulle d'événements sont des clones de l'écran
	-- de Clément UI_EventPills_F2R (EventPillsController) ; le code n'écrit que textes, image, visibilité et ordre. Écran absent
	-- ou incomplet : l'écran construit par le code (repli). Lu à chaque création de l'écran. Éteint en PROD (C2 : test T-861,
	-- avec EventPillsV4, EventPillsV4Finish et BoostPillsAll) ; false = exactement comme avant.
	EventPillsF2R = true,
	-- Lot G : la même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	EventPillsF2RDev = true,
	-- Lot H (chantier de fidélité, 16/12, F-084) : l'explosion du camion et du fourgon blindé est le FX_TruckExplosion de Clément posé
	-- à BlastPoint, sans son (SFX_TruckExplosion reste seul), au lieu de l'Explosion native de Roblox, qui ne reste que si
	-- l'effet manque (TruckController, ArmoredVanController, VfxController.Explosion ; lu à chaque explosion). Éteint en PROD
	-- (C2 : première minute des rayons d'événement non testée) ; false = exactement comme avant.
	TruckExplosionFx = true,
	TruckExplosionFxDev = true,
	-- Lot H (F-088) : le remote Fireworks porte la rareté de l'objet ramené (CelebrationService, lue dans Config/Items) ;
	-- VfxController teinte les émetteurs RarityTint et saute ceux sous leur MinRarity (réglages de Clément, L-371). false =
	-- remote sans argument, feux dorés partout, comme avant.
	FireworksRarity = true,
	FireworksRarityDev = true,
	-- Lot H (F-020) : colis des rayons d'événement (camion, fourgon, Fortune Tower ; ShelfOpenController) : Unbox_OddsTick
	-- sans montée de hauteur à la place d'UI_Click qui monte, et Unbox_TierNote au passage d'un palier de chance (L-386).
	-- Lu à chaque tic. false = comme avant.
	EventShelfSounds = true,
	EventShelfSoundsDev = true,
	-- Chantier de fidélité, lot I (F-030, 16/12) : la boucle Animations/Boucle des objets exposés et portés démarre à une
	-- phase tirée de la position de l'objet (ItemLoopController) au lieu de 0 : deux copies du même objet ne bougent plus
	-- ensemble. Lu à chaque reprise de la boucle. Éteint en PROD (C2) ; false = départ à 0, exactement comme avant.
	ItemLoopPhase = true,
	-- Lot I : la même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	ItemLoopPhaseDev = true,
	-- Lot I (F-037) : le robot de la boutique (BotService) copie l'objet Walk de Assets/Guards/Guard_Z1/Animations au lieu
	-- de l'ID en dur (une republication de Clément suit) ; repli sur l'ID si le vigile ou sa Walk manque. Seulement quand la
	-- Walk du robot est allumée (BotWalk). Éteint en PROD (C2) ; false = l'ID en dur, exactement comme avant.
	BotWalkFromGuard = true,
	-- Lot I : la même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	BotWalkFromGuardDev = true,
	-- Chantier de fidélité, lot D (16/12, F-040) : un seul propriétaire des rayons de la boutique Robux. Un Rays qui porte
	-- FigmaSpin (posé par l'outil F2R de Clément) est tourné par UI/FramewispFx seul (sa vitesse SpinSpeed), plus par
	-- RobuxShopController (collectSpins le saute, Features.FramewispFx et UiAttrFx allumés). Lu à chaque ouverture de la
	-- boutique. Éteint en PROD (C2) ; false = les deux boucles écrivent les mêmes rayons, exactement comme avant.
	RobuxShopRaysOwner = true,
	-- Lot D : la même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	RobuxShopRaysOwnerDev = true, -- Cantin 17/12 soir : la boutique v26 de Clément sort avec le DEV de référence (L-960)
	-- Lot D (F-047) : FeedbackController attend l'écran UI_Feedback de Clément : le repli gris construit au démarrage est
	-- détruit et l'écran de Clément branché dès qu'il arrive dans le PlayerGui (ChildAdded ; aussi un écran recopié à la
	-- réapparition). Lu au démarrage. Éteint en PROD (C2) ; false = le repli reste branché pour la session, comme avant.
	FeedbackWaitScreen = true,
	-- Lot D : la même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	FeedbackWaitScreenDev = true,
	-- Lot D (F-063, L-338 de Clément, V0 du 24/11) : gerbe d'achat (Controllers/UI/SpendFx) : quand un achat est confirmé
	-- (arme, amélioration de la boutique, compétence, BUY du bandeau Unlock : argent du jeu ; boutique Robux : fenêtre de
	-- Roblox fermée sur un achat fait), des copies de UI_HUD.CashFly.SpendBit (RobuxBit pour les Robux) jaillissent du
	-- bouton cliqué. Jamais au clic, jamais sur un refus, aucune fenêtre d'achat ouverte. Lu à chaque achat. Éteint en PROD
	-- (C2 : achats) ; false = rien ne part, exactement comme avant.
	SpendFxL338 = true,
	-- Lot D : la même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	SpendFxL338Dev = true,
	-- Lot D (F-042, convention L-900 de Clément) : états Relief / Pressed des écrans F2R (Controllers/UI/PressedState) :
	-- l'onglet ou le choix montre Pressed et cache Relief, les autres l'inverse (UI_Upgrades, onglets de UI_ChanceDetails,
	-- BUG / IDEA de UI_Feedback, KindRow de l'admin F2R) ; l'anneau SelectRing du code n'est plus créé sur un bouton qui a
	-- Relief ou Pressed. Lu à chaque changement. Éteint en PROD (C2) ; false = Relief et Pressed figés, comme avant.
	F2RPressedStates = true,
	-- Lot D : la même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	F2RPressedStatesDev = true,
	-- Lot T (L-941 a, décision de Cantin du 16/12 ; avec le tuto v5) : après « TUTORIAL COMPLETE! » (V5.CompleteTime s, alors sans
	-- sous-ligne), TutorialService envoie l'indice TutorialGift V5.GiftTime s de plus quand l'objet offert est dans le profil
	-- (Gifts.EndGift), puis la fin ; TutorialV4Controller l'écrit avec un pop : « YOU GOT A GALAXY PROJECTOR! », dessous
	-- « +$91,506/s » en vert (couleur d'ObjectiveBonus), puis « UNLOCKS IN 15 MIN ». Relu à chaque contrôle et à chaque image.
	-- Éteint en PROD (C2 : première minute du joueur) ; false = la fin d'avant, exactement (sous-ligne GIFT: … UNLOCKS IN … MIN).
	TutorialGiftMessage = true,
	-- Lot T : la même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	TutorialGiftMessageDev = true,
	-- Lot G (L-941, décision de Cantin du 16/12) : la lampe des vigiles de jour selon la zone (Config/Guards.ZoneLight ;
	-- Guard/DayAlert, Guard/ConeMatch, GuardService, Shared/GuardLightCone, GuardLightConeController). Zone 1 : pas de lampe
	-- (ni faisceau, ni tache au sol, ni repérage, pas d'ouverture refusée sous la lampe ; lampe en main rangée) ; la portée
	-- grandit ensuite jusqu'à la zone 6, où elle vaut Guards.Alert.Range. Prise sur le rayon : poursuite, zone 1 comprise
	-- (ChaseOnTake). Lu à chaque pas du serveur. Éteint en PROD (C2) ; false = une seule portée partout, exactement comme avant.
	GuardZoneLight = true,
	-- Lot G : la même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	GuardZoneLightDev = true,
	-- L-941 (Cantin 16/12, lot T2) : pendant le tuto (attribut TutorialStep > 0 de l'ouvreur, posé par TutorialService),
	-- l'ouverture d'un colis passe tout de suite au défilement des objets : ni film v22b (UnboxCinemaV22), ni ouverture v5
	-- (UnboxChestV5), ni colis montré, ni coups, ni croissance, ni éclatement (Reveal/Unbox, ctx.Direct). RevealController,
	-- lu au début de chaque ouverture. Éteint en PROD (C2) ; false (ou hors tuto) = exactement comme avant.
	TutorialDirectRoll = true,
	-- L-941 : la même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	TutorialDirectRollDev = true,
	-- L-941 (Cantin 16/12, lot L : « il faut vraiment que réussir à toucher toutes les zones vertes jusqu'à la fin, ce soit
	-- vraiment quelque chose de dur … que les gens veulent améliorer pour que ce soit plus facile ») : le crochetage de
	-- l'ouverture (LockpickOnOpen) se débloque et s'améliore dans l'arbre, à la place de la tuile Box Luck (même tuile, même
	-- Id BoxLuck, mêmes prix, même niveau sauvegardé, aucune écriture de profil). Niveau 0 : aucune série, l'ouverture comme
	-- sans crochetage ; niveaux 1 à 5 : zones vertes de Config/Lockpick.OnOpen.SkillWindows (niveau 1 : 46°, 39°, 32°, 25°).
	-- Le bonus de chance de Box Luck (OpenLuck.SkillFactor) ne s'applique plus. Lu au chargement (Config/SkillTree), pris au
	-- prochain serveur. Éteint en PROD (C2) ; false = Box Luck et crochetage exactement comme avant.
	LockpickSkill = true,
	-- L-941 : la même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	LockpickSkillDev = true,
	-- Cantin 16/12 (« dans les récompenses du jour et de playtime, parfois c'est marqué ready alors qu'on ne peut pas récupérer ») :
	-- RewardsController ne reprend jamais un texte « READY! » / « Ready! » de l'écran comme titre d'une case du temps de jeu (la case
	-- de 15 min de l'écran v16 de Clément s'appelait « READY! » : elle le restait avant d'être prête et après avoir été prise) ; titre
	-- d'origine gardé par case au 2e branchement du même écran ; l'ombre F2R_Shadow_RewardName suit RewardName. Client seulement, le
	-- serveur décide toujours. Éteint en PROD (C2) ; false = exactement comme avant.
	RewardsReadyLabel = true,
	-- Cantin 16/12 : la même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	RewardsReadyLabelDev = true,
	-- Cantin et Clément 16/12 (« le shop n'est pas pareil que ce que Clément a sorti ») : boutique Robux v26 (RobuxShopController,
	-- lu à chaque rafraîchissement). (1) Un texte que le code cache (GainFrom, Gain, TitleMult de Lock 10 min et Sleeping Guards…)
	-- cache aussi son ombre F2R_Shadow_<Nom> de l'outil de Clément : avant, l'ombre noire « 1x » / « 2x » / « DOUBLE » restait
	-- seule. (2) Dernier palier possédé d'une échelle (×16 Cash, ×64 Speed) sur une carte sans TitleMult (Template des
	-- gamepasses de la v26, sans Owned) : la règle MAX de Clément (L-890 : Price « MAX », RobuxIcon caché, BuyButton montré et
	-- sans achat) ; avant, le bouton disparaissait. Client seulement, le serveur décide toujours. Éteint en PROD (C2) ;
	-- false = exactement comme avant.
	RobuxShopV26Fixes1612 = true,
	-- Cantin 16/12 : la même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	RobuxShopV26Fixes1612Dev = true, -- Cantin 17/12 soir : la boutique v26 de Clément sort avec le DEV de référence (L-960)
	-- Cantin 16/12 (« l'animation de Clément, il faut qu'elle soit la même dans toutes les ouvertures de boîte […] sauf les
	-- camions qui drop, les vans blindés et le Fortune Vault ») : le film v22b de Clément (UnboxCinemaV22, ShelfOpen/CinemaV22
	-- jamais modifié) joue aussi pour les ouvertures sans magasin : caisse exclusive et ses lots, colis offerts des récompenses
	-- (jour, semaine, temps de jeu) et de la roue. RevealController.beginV22 et Reveal/Everywhere : scène posée devant
	-- l'ouvreur, du côté où la caméra du film voit la caisse ; aucun côté dégagé, ou résultat que le film ne sait pas jouer
	-- (objet exclusif de la caisse, plus de 5 000 kg…) : l'ouverture d'aujourd'hui. Camions, fourgon, Fortune Vault (aucun
	-- RevealStarted) et tuto (TutorialDirectRoll) inchangés. Il faut aussi UnboxCinemaV22 et UnboxV22Fixes (plafond du serveur
	-- qui laisse finir le film). Décoratif et local. Lu au début de chaque ouverture. Éteint en PROD (C2) ; false = exactement
	-- comme avant (le film seulement chez l'ouvreur d'un colis de rayon).
	UnboxCinemaEverywhere = true,
	-- Cantin 16/12 : la même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	UnboxCinemaEverywhereDev = true,
	-- Cantin 16/12 (~23 h 45, « le sledgehammer en rewards, le texte il est en noir ») : chaque texte que RewardsController écrit
	-- (setText) est aussi écrit dans son ombre F2R_Shadow_<Nom> (sœur du texte, faite par le convertisseur de Clément, écran v16),
	-- et suit sa visibilité (setVisible) : plus d'ombre sombre qui garde l'ancien texte (« Sledge / hammer » sous « Sledgehammer »,
	-- « Day 7 in 5 days! » sous « … 6 days! », « ×2 Cash\n10 min » sous « ×2 Cash for 10 min »). Un jour (RewardName) ou une case
	-- du temps de jeu (RewardDesc) dont le texte a déjà les mêmes mots que celui du code (casse et retours à la ligne mis à part)
	-- garde la mise en page de Clément (« Sledge\nhammer », « Zone 3\nbox », « Zone\nbox »). Free Gift : CLAIM et
	-- ClaimedPill cachés tant que le serveur n'a pas dit si le cadeau est pris (attribut GroupGiftClaimed absent : profil en
	-- chargement, protocole « Du visuel au jeu », section 3). Lu au chargement du contrôleur (client seulement, le serveur
	-- décide toujours). Éteint en PROD (C2) ; false = exactement comme avant.
	RewardsTextShadow = true,
	-- Cantin 16/12 : la même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	RewardsTextShadowDev = true,
	-- Cantin 16/12 (Play DEV : « dans upgrade, je vois juste Lock, Doorbreaker et Offline Time », « je clique dans le vide, ça
	-- achète des trucs ») : l'écran UI_Upgrades F2R de Clément (DEV depuis le 15/12) n'a pas de UIListLayout dans List, ses
	-- lignes d'exemple sont posées à la main. Allumé : UpgradesListController pose chaque ligne clonée à la place de la ligne
	-- de même rang de la maquette (pas lu dans les Preview_*), avec son ombre F2R_Shadow_ ; ombres des exemples cachées ;
	-- ComingSoon juste après les lignes ; ombre du prix et ValueLabel au texte riche de la maquette ; un achat ne part que du
	-- BuyButton visible d'une ligne de l'écran ouvert. Avec un layout dans List : places laissées au layout. Client seulement,
	-- le serveur décide toujours (BuySkill). Éteint en PROD (C2, achats) ; false = exactement comme avant.
	UpgradesListSlots = true,
	-- Cantin 16/12 : la même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	UpgradesListSlotsDev = true,
	-- F-048 (chantier de fidélité du 16/12, lot L ; Shared/FallbackSignal) : un repli du code qui remplace un écran, un billboard,
	-- un modèle ou un élément de Clément absent ou incomplet se dit UNE fois dans la sortie (« [Contrat] Replis · », cause et
	-- chemin), rien à l'écran ; le ContractChecker annonce au début du Play les écrans et billboards de la liste absents ou
	-- incomplets ; un écran de Clément arrivé après son repli le remplace (repli détruit, un seul branchement : Lockpick,
	-- UI_Announcement, cabine d'essayage, améliorations). Jamais en PROD. false = exactement comme avant.
	FallbackSignal = false,
	-- F-048 : la même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	FallbackSignalDev = true,
	-- Cantin 16/12 (« le trou noir, quand il est vraiment très gros, j'ai pu le prendre de hyper loin, limite à côté de la
	-- zone safe alors qu'il est situé zone 3 ou zone 4 ») : un gros objet se prend à la distance de sa boîte (bug 4 du 29/11,
	-- BigItemPrompt), mais cette boîte de prise fait au plus Weight.GrabBoxMaxSide (48, V0) studs de côté autour de son pied
	-- (Shared/BigItemPrompt.GrabPoint) : serveur (BatService, PvPService, UnboxService par HugeItems.GrabDistance ;
	-- StoreHeistService par BigItemPrompt.ReachModel) et invite du client (BigItemPrompt.Attach, HugeItems.FollowPoint)
	-- mesurent la même chose. Un objet de 48 studs ou moins : inchangé. Lu à chaque prise (serveur) et à chaque invite
	-- (client, relu toutes les BigItemPrompt.BoxRefresh s). Éteint en PROD (décision C2) ; false = exactement comme avant
	-- (la boîte entière, de 880 studs pour un trou noir de 10 000 kg).
	HugeGrabNearFoot = true,
	-- Cantin 16/12 : la même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	HugeGrabNearFootDev = true,
	-- Cantin 17/12, L-935 points 30-31 (Clément) : bandeau Unlock (UI_NextPurchase, UnlockBannerController). Cause de « plus
	-- aucun Unlocked alors que j'ai l'argent » : un article montré une fois (croix, 7 s écoulées) était marqué « vu » pour
	-- toute la séance et ne revenait jamais tant qu'il n'était pas acheté. Allumé : plus de « vu » ; tant que l'argent paie
	-- un article, le meilleur (arme, puis tapis dans sa boutique, puis trail : point 24) redescend GAP s (30) après la fin
	-- du précédent, avec les mêmes blocages (tapis, poursuite, portage, tuto). Lu à chaque contrôle (1 s). Éteint en PROD
	-- (C2 : achats) ; false = une fois par article et par séance, exactement comme avant.
	UnlockBannerAlways = true,
	-- Cantin 17/12 : la même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	UnlockBannerAlwaysDev = true,
	-- Cantin 17/12 : bandeau Unlock (UnlockBannerController, Shared/UnlockBannerRules.BestAffordable) : il propose la
	-- meilleure arme (puis le meilleur trail) que l'argent paie, plus la suivante ; BUY l'achète d'un coup. ShopService
	-- accepte loin du comptoir toute arme ou tout trail ni possédé, ni retiré, ni gratuit (avec BannerRemoteBuy et
	-- UnlockBannerAction, mêmes blocages, prix et argent relus par le serveur). Le tapis reste un niveau à la fois. Lu à
	-- chaque contrôle et à chaque achat. Éteint en PROD (C2 : achats) ; false = la prochaine non possédée, comme avant.
	BannerBestPick = true,
	-- Cantin 17/12 : la même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	BannerBestPickDev = true,
	-- Cantin 17/12 (Play DEV, couloir) : « Sleeping Guards » (UI_HUD.RightRail.SleepButton, Appear = SlideRight) restait
	-- trop haut, sur Display et à moitié hors de l'écran après un survol pendant son glissement. Allumé : Motion ne recentre
	-- pas un élément pendant une apparition d'Appear, et une sortie de survol pendant une apparition la finit d'abord
	-- (Controllers/UI/Motion, centerOn / centerOff). Lu à chaque survol. Éteint en PROD (visuel, accord de Cantin) ;
	-- false = exactement comme avant.
	HoverSlideFix = true,
	-- Cantin 17/12 : la même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	HoverSlideFixDev = true,
	-- Cantin 17/12 : roue de la fortune (Config/Wheel) sans potions : « 30 MIN CASH » à la place de MONEY POTION et de
	-- STRENGTH POTION (même poids 5, multiplié par la chance comme avant). Lu une fois, au chargement de Config/Wheel.
	-- Éteint en PROD (C2 : argent, test humain) ; false = les deux potions, comme avant.
	WheelNoPotions = true,
	-- Cantin 17/12 : la même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	WheelNoPotionsDev = true,
	-- Cantin 17/12 : à la fin du sommeil des vigiles (boost Sleeping Guards), une annonce à tous « The guards woke up! »
	-- (Config/Boosts.WakeAnnounce, MonetizationService.SleepGuards.grant), une seule fois, par le dernier achat (un rachat
	-- repousse le réveil). Lu à l'achat. Éteint en PROD (accord de Cantin) ; false = rien au réveil, comme avant.
	SleepWakeAnnounce = true,
	-- Cantin 17/12 : la même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	SleepWakeAnnounceDev = true,
	-- Cantin 17/12 : roue avec chance (Config/Wheel.LuckyWeights, tirage et chances affichées) : aucun secteur sous 1 %
	-- (Wheel.MinShare), le manque pris sur le plus lourd ; la règle de chance du 25/11 est gardée. Lu au chargement de
	-- Config/Wheel. Éteint en PROD (argent, accord de Cantin) ; false = un secteur peut tomber à 0 %, comme avant.
	WheelMinOnePercent = true,
	-- Cantin 17/12 : la même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	WheelMinOnePercentDev = true,
	-- Cantin 17/12 tard : camions et fourgon blindé lâchent au plus 4 colis, les 4 meilleurs de leur liste (camion : 2 Luxe
	-- NextZone + 2 Premium BestZone ; fourgon : 3 NextZone + 1 BestZone par palier). Config/TruckEvent et Config/ArmoredVan,
	-- lus au chargement. Économie ; PROD avec l'accord de Cantin ; false = 12 colis, comme avant.
	EventBoxesTop4 = true,
	-- Cantin 17/12 tard : la même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	EventBoxesTop4Dev = true,
	-- Cantin 17/12 tard : à l'ouverture d'un colis du fourgon, chance minimale ×2 au lieu de ×3 (Config/ArmoredVan.V2.Softer,
	-- StoreHeistService) ; plus de facteur ×0,75 (retiré à sa demande). Lu à chaque ouverture. Économie ; PROD avec l'accord
	-- de Cantin ; false = comme avant (minimum ×3).
	EventLootSofter = true,
	-- Cantin 17/12 tard : la même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	EventLootSofterDev = true,
	-- Cantin 17/12, L-929 point 10 (Clément : « liker les meilleurs objets toujours impossible ») : seul en jeu, un joueur n'a
	-- autour de lui que des parcelles libres et la boutique du bot, où l'invite « Like » restait coupée. Allumé (avec ShopLikes
	-- ou ShopLikesDev), la boutique du bot se like aussi : ShopLikeController ouvre l'invite, ShopLikeService compte un like
	-- par joueur tant que ce bot reste, en mémoire du serveur seulement (aucun profil écrit), dans le LikeCount de son socle.
	-- Lu au démarrage. Éteint en PROD (décision C2) ; false = exactement comme avant (boutique du bot refusée).
	ShopLikesBot = true,
	-- Cantin 17/12 : la même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	ShopLikesBotDev = true,
	-- Cantin 17/12, L-935 point 33 (Clément, 16/12 ; ExclusiveShowcaseController, lu à chaque usage) : marcher sur la
	-- caisse exclusive du hub (PromptPart) ou cliquer le BuyButton de son billboard ouvre la boutique Robux sur la section
	-- de la caisse (RobuxShopController.OpenOn, chemin des « + » du HUD), au lieu de la fenêtre d'achat de Roblox ; boutique
	-- pas branchée : la fenêtre d'achat, comme avant. Éteint en PROD (C2 : achats, test humain) ; false = la fenêtre
	-- d'achat directe du lot de 3, exactement comme avant.
	ShowcaseOpensShop = true,
	-- L-935 point 33 : la même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	ShowcaseOpensShopDev = true,
	-- Cantin 17/12, L-935 point 27 (demande de Clément), le plus rapide : le trail possédé au plus grand multiplicateur de
	-- vitesse (Config/Cosmetics) s'équipe tout seul (CosmeticService) au chargement du profil et dès qu'un trail plus rapide
	-- que celui porté est obtenu (achat, bandeau, Robux, cadeau, admin, récompense : CosmeticService.Grant). Un trail moins
	-- rapide choisi à la main reste porté jusqu'au prochain trail plus rapide obtenu (ou la prochaine connexion) ; égalité
	-- de vitesse : celui porté reste. Lu à chaque don et à chaque chargement. Éteint en PROD (décision C2) ; false =
	-- exactement comme avant (rien ne s'équipe tout seul, sauf le trail du bandeau, L-941).
	AutoEquipFastestTrail = true,
	-- Cantin 17/12 : la même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	AutoEquipFastestTrailDev = true,
	-- Cantin 17/12, L-935 point 28 (Clément 16/12 : « cliquer sur un ! ouvre directement l'écran concerné » ; au clic sur le
	-- « ! », jamais d'ouverture seule) : un appui sur une pastille « ! » (UI/AlertBadge, à cheval sur le coin de son bouton) est
	-- un clic de ce bouton, même hors de son rectangle (Controllers/UI/AlertClick, par Motion.Activated et la barre d'objets) ;
	-- le bouton à pastille ouvre son écran à l'endroit concerné : Rewards sur l'onglet à réclamer, Upgrades sur l'onglet qui a
	-- un achat possible, Index sur WORLD et la première zone à réclamer. Lu à chaque appui et à chaque ouverture. Éteint en
	-- PROD (C2) ; false = exactement comme avant (un appui hors du bouton n'ouvre rien, écrans ouverts sur leur dernier onglet).
	AlertBadgeOpens = true,
	-- L-935 point 28 : la même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	AlertBadgeOpensDev = true,
	-- Cantin 17/12 : ×2 à 49 R$ (d'abord « ×10 à 99 R$ », remplacé le même jour) : DoubleButton de l'écran des gains hors ligne
	-- (UI_Offline, OfflineController) ouvre la fenêtre d'achat du produit OfflineX2 (Config/Monetization.OfflineDouble), prix
	-- affiché par le code ; le reçu verse Config/Offline.PaidMultiplier × les gains en attente, une fois par reçu
	-- (OfflineService.ClaimPaid, chemin idempotent de MonetizationService). Lu à chaque clic et à chaque ouverture. Éteint en
	-- PROD (C2 : achat, test humain) ; false = exactement comme avant (« Soon », PriceLabel et TwoXTag de Clément ; un reçu
	-- déjà payé reste livré).
	OfflineX2 = true,
	-- Cantin 17/12 : la même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev). Sorti de la
	-- Réserve le 17/12 soir (Cantin : « pour le x2 des gains, on peut regarder ça maintenant ») : il sort avec le DEV de
	-- référence ; en PROD, le produit est à créer et l'achat réel joué avant d'allumer (T-896, C2).
	OfflineX2Dev = true,
	-- L-956 (Clément 17/12) : à l'apparition du tuto (TutorialSpawnSafe, côté sûr de l'arche de la zone 1), la caméra regarde
	-- vers la vitrine visée, dans le couloir, dos à la zone sûre (attribut TutorialSpawnLook du personnage posé par
	-- TutorialService, SpawnCameraController), une seule fois par session ; ni le point d'apparition ni la caméra ensuite ne
	-- changent. Lu au démarrage du client et à chaque apparition du tuto. Éteint en PROD (décision C2, première minute) ;
	-- false = caméra laissée à Roblox, comme avant.
	TutorialSpawnCamera = true,
	-- Clément 17/12 : la même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	TutorialSpawnCameraDev = true,
	-- Lot BULLE-1 (Cantin 17/12, mission « tests prioritaires », circonstances rares) : commande de chat « /bubble <N> » (admin,
	-- BubbleTriggerService) : la prochaine bulle du tapis de l'admin est ×N, le reste est le vrai code ; « /bubble » seul efface.
	-- Studio ou jeu DEV seulement (GameEnv.IsDev : ni TEST, ni LAB, ni PROD). BubbleTrigger est IGNORÉ (aucun chemin PROD) ;
	-- coupé : aucune commande, comme avant.
	BubbleTrigger = false,
	BubbleTriggerDev = true,
	-- L-953 (Clément 17/12, casse F27 ; décisions de Cantin du 17/12 soir) : casse des magasins PNJ par l'objet ouvert puis
	-- porté. Allumé : à chaque ouverture d'un colis de rayon de magasin PNJ (jamais tuto, camions, fourgons, Fortune Vault),
	-- StoreSmashService ouvre une session (heure du serveur), balaie le volume de l'objet pendant sa croissance (Shared/
	-- StoreSmash/Volume) puis son portage (modèle porté), et envoie à tous les clients des impacts ordonnés ; à la sortie de
	-- Bounds avec des dégâts, les ouvriers réparent Config/StoreSmash.RepairSeconds s puis la façade est restaurée
	-- (StoreSmashController, modules de rendu de Clément importés tels quels). Visuel seulement : vitre jouable, collisions,
	-- butin, tirage, argent et profils inchangés. Lu au démarrage du serveur et du client. Coupé : aucune session, aucun
	-- remote envoyé, aucune boucle, StoreHeistService comme avant.
	StoreSmash = true,
	-- Cantin 17/12 soir : coupé aussi dans le jeu DEV (version candidate) jusqu'après la publication du DEV de référence.
	StoreSmashDev = true, -- Cantin 17/12 tard : « oui, la casse aussi » (allumée au DEV avec le film V29)
	-- Lot TENU-INFOS (Cantin 17/12 soir : « pour les objets tenus en main, il faudrait qu'on voie leur nom, leur poids, leur
	-- mutation et leur prix, comme quand ils sont posés ») : l'objet tenu porte le BB_Item de Clément d'un objet exposé (nom,
	-- rareté, $/s, ligne Mutation, poids ; DisplayService.BuildFloorItem), vu par tous ; BB_HeldIncome se cache pour lui (pas
	-- deux « $/s »), sauf tant que l'objet est sous antivol (BB_AntiTheft le remplace, comme au sol). Visuel seulement ;
	-- PROD après banc vert et accord de Cantin. false = comme avant (BB_HeldIncome seul).
	HeldItemInfo = true,
	-- La même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	HeldItemInfoDev = true,
	-- Cantin 17/12 (Play DEV : « je suis à 15 minutes alors que j'ai tout récupéré ») : la barre du temps de jeu de l'écran
	-- F2R de Clément (UI_Rewards : Progress.Fill et FillGloss, hors de Track) n'était jamais remplie par le code et gardait la
	-- longueur de la maquette. Allumé : remplie jusqu'au repère du dernier palier atteint (RewardsController). Visuel ;
	-- PROD après banc vert et accord de Cantin ; false = comme avant.
	RewardsFillF2R = true,
	-- Cantin 17/12 : la même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	RewardsFillF2RDev = true,
	-- Cantin 17/12 (« il faut que ça soit à la suite, il ne faut pas que ça se superpose […] on préfère ça ») : une seule file
	-- pour le haut de l'écran (Controllers/UI/TopSlot, client) : annonces à tout le serveur (UI_Announce : Banner et
	-- BigAnnounce, AnnounceController), ruban d'un boost (EventPillsController) et annonces des admins
	-- (AdminAnnouncementController) passent une par une, dans l'ordre d'arrivée, chacune avec sa durée et sa sortie de Clément,
	-- jusqu'à Config/Announce.TopQueueMax en attente (30) ; l'entrée de zone (ZoneBannerController) ne s'affiche que si
	-- l'emplacement est libre. Aucun visuel changé, rien côté serveur. Visuel et confort : PROD après banc vert et accord de
	-- Cantin ; false = comme avant (chaque écran pour lui, MaxQueue = 4 pour les annonces).
	TopAnnounceQueue = true,
	TopAnnounceQueueDev = true,
	-- L-953, lot D (Clément 17/12, film d'ouverture V29 ; ShelfOpen/CinemaV29Scene, ShelfOpen/V29/Rendu importé tel quel) :
	-- chez l'ouvreur d'un colis de rayon de magasin, le film V29 de Clément à la place du film v22b, avec le résultat du
	-- serveur (objet, poids, mutation, cote, Index de la zone, colis de la zone, échelle de portage) et les 25 sons du kit
	-- arcade. S'appuie sur UnboxCinemaV22 (mêmes entrées, mêmes exceptions : tuto, sans magasin, sans plan) ; film
	-- impossible (objet hors de l'Index de sa zone, modèle ou son absent…) : la v22b. Visuel seulement : tirage, taille de
	-- portage, argent et profils inchangés. Lu au début de chaque ouverture. Coupé : la v22b d'aujourd'hui, exactement.
	-- L-953 suite (Cantin 17/12 tard) : partout où la v22b joue (sans magasin aussi : caisse exclusive, colis offerts des
	-- récompenses et de la roue, avec UnboxCinemaEverywhere ; jamais tuto, camions, fourgons, Fortune Vault) ; la mutation
	-- d'effet habille l'objet du film (MutationFxController) ; allumé avec StoreSmash, la casse F27 suit la chronologie du
	-- film (Shared/StoreSmash/Film) au lieu de la courbe F27.
	UnboxV29 = true,
	-- Cantin 17/12 soir : coupé aussi dans le jeu DEV (version candidate) jusqu'après la publication du DEV de référence.
	UnboxV29Dev = true, -- Cantin 17/12 tard : « mets le film V29 en DEV pour qu'on puisse voir » (la casse StoreSmash reste coupée)
	-- Cantin 17/12 tard (« il y a un temps de 5 secondes […] il faut que tu le retires ») : plus de délai entre deux annonces
	-- écrites d'un admin (AdminAnnounceService : Config/AdminAnnounce.Cooldown ignoré, plus de « Wait N s ») ; seul garde-fou,
	-- invisible : le débit du remote AdminAnnounce (1 par seconde). Outil admin : PROD après banc vert et accord de Cantin.
	-- false = comme avant (Cooldown = 10 s).
	AdminAnnounceNoCooldown = true,
	AdminAnnounceNoCooldownDev = true,
	-- Cantin 17/12 tard (« un bouton suppression de l'annonce actuelle ») : bouton ClearAnnounceButton de la section ANNOUNCE
	-- (AdminController ; repli du code signalé tant que Clément ne l'a pas posé), remote AdminAnnounceClear : AdminAnnounceService
	-- retire tout de suite les annonces écrites de cet admin (montrées ou en attente dans la file du haut, AdminAnnouncementController
	-- et TopSlot), sur ce serveur et sur tous les serveurs si sa dernière annonce y est partie. Jamais les annonces automatiques.
	-- Outil admin : PROD après banc vert et accord de Cantin. false = comme avant (pas de bouton, remote ignoré).
	AdminAnnounceClear = true,
	AdminAnnounceClearDev = true,
	-- Cantin 17/12 tard (« ce petit bouton vert ×8 server luck 30 minutes ne doit plus être là ») : plus de ruban du haut
	-- (EventPillsController) pour un boost acheté (chance du serveur, Sleeping Guards, ×2 Cash, ×2 Speed, ×3 Luck, Invisible) ;
	-- l'annonce d'achat suffit, les pastilles restent ; les événements d'admin (Live, Admin Abuse) gardent leur ruban.
	-- false = comme avant.
	PurchaseRibbonOff = true,
	PurchaseRibbonOffDev = true,
	-- Cantin 17/12 tard (« des items hyper petits en display, la taille minimale n'est pas respectée », Galaxy Projector) :
	-- avec l'étage, les places DisplaySlot_09 à _20 de l'ancien gabarit (rayons 3 à 5, jamais montrés) ne comptent plus
	-- comme voisins d'un présentoir (DisplayService, neighborSlots) ; _09 et _10, à 1 stud de _07 et _08, y réduisaient tout
	-- objet à 1 stud de large. Visuel : PROD après banc vert et accord de Cantin. false = comme avant.
	DisplayMinSizeFix = true,
	DisplayMinSizeFixDev = true,

	-- Cantin 17/12 tard (mini-jeu du verrou ; LockTrapService, LockTrapController, Config/LockTrap) : le propriétaire qui
	-- verrouille sa boutique avec des joueurs dedans les enferme 30 s (compteur en haut chez lui et chez eux, plus de sortie
	-- devant la porte par le serveur) ; ensuite ils s'échappent en fonçant dans une vitre (murs traversés de l'intérieur
	-- seulement, vitre qui éclate), même si le verrou est relancé. Personne dedans : le verrou d'avant. Gameplay : PROD après
	-- banc vert et accord de Cantin. false = exactement comme avant (sortie par le serveur d'une boutique verrouillée).
	LockTrapGame = true,
	LockTrapGameDev = true,
	-- Cantin 17/12 tard (« le poids, le nom, la mutation : il faut que ça suive le poids, que ça soit proportionnel ; 10 kilos,
	-- la taille de l'UI actuelle ») : l'étiquette au-dessus d'un objet (BB_Item exposé ou en main, BB_Carry porté ou au sol,
	-- BB_HeldIncome en main) grandit comme le modèle avec son poids, ×1 à 10 kg, jamais plus petite qu'aujourd'hui
	-- (ItemLabelScaleController, Shared/ItemLabelScale, Config/ItemLabelScale ; côté client, attributs répliqués seulement).
	-- false = comme avant.
	ItemLabelScale = true,
	ItemLabelScaleDev = true,
	-- Cantin 17/12 tard (« ça ne propose pas pour les trails, pas tout le temps ; si en même temps le trail et le weapon
	-- font pop, il faut que ce soit chacun son tour ») : le bandeau Unlock propose à tour de rôle les articles payables
	-- (arme, puis trail, puis amélioration du tapis dans sa boutique, puis arme…) au lieu de toujours l'arme d'abord
	-- (Rules.PickTurn, UnlockBannerController). false = comme avant (arme, tapis, trail, dans cet ordre).
	BannerTakeTurns = true,
	BannerTakeTurnsDev = true,
	-- L-1014 (Clément 23/12, cartes Unlocked v5 ; UnlockBannerController) : le bandeau Unlock montre la valeur portée et la
	-- nouvelle (ValueRow), le fond et le texte à la couleur du trail, « OWNED! » à l'achat. Visuel seul : ni prix, ni achat ne
	-- changent. Lu à chaque bandeau. Élément ou attribut absent : comme avant. false = comme avant.
	UnlockCardsV5 = true,
	UnlockCardsV5Dev = true,
	-- L-953 suite (Cantin 17/12 tard : « tu vas remplacer l'ancienne ouverture par la nouvelle dans le tuto, mais seulement dans
	-- le tuto ») : chez l'ouvreur dont le tuto est en cours (attribut TutorialStep > 0), le film V29 de Clément à la place de
	-- l'ancienne ouverture du tuto (défilement direct TutorialDirectRoll, ou v22b), avec le résultat du serveur (l'objet du tuto,
	-- son poids, la cote du plan). RevealController (tutorialFilmOn, beginV22) et ShelfOpen/CinemaV29Scene.TutorialEnabled.
	-- Lu avec UnboxV29 (les deux allumés), au début de chaque ouverture. Spectateurs, crochetage, camions, fourgons, Fortune
	-- Vault : inchangés ; film impossible : l'ancienne ouverture du tuto. Première minute du joueur : PROD seulement après un
	-- test humain (C2). false = comme avant.
	UnboxV29Tutorial = true,
	UnboxV29TutorialDev = true,
	-- Cantin 17/12 tard (« sur le téléphone, dès qu'on clique sur un item dans la barre du bas, elle passe de 7 items à 5 pour
	-- aucune raison ») : la barre du bas (HotbarController) relit toutes les 0,25 s si l'appareil est un téléphone (même règle
	-- qu'avant : tactile sans clavier) et prend aussitôt son nombre de cases (TouchSlotCount de Clément sur téléphone, SlotCount
	-- sur PC) au lieu d'attendre le prochain changement d'inventaire. false = comme avant (nombre revu au seul changement
	-- d'inventaire).
	HotbarPhoneFix = true,
	HotbarPhoneFixDev = true,
	-- Cantin 17/12 tard (« dans les nouvelles zones, le dézoom permet de voir en dehors du magasin, on ne voit plus notre
	-- personnage ; il faut que ce soit comme le Mini Mart ») : dans les magasins des zones 2, 4, 5 et 6, les murs et le
	-- plafond visibles n'ont pas de collision et la coque solide est invisible, la caméra les traverse. Quand la tête du
	-- joueur est dans le volume Bounds d'un magasin PNJ, CameraWallController garde aussi la caméra dans ce volume, sauf
	-- par la vitrine (Shared/CameraWall.BoxExit). Lu au démarrage du client, avec CameraWallFix. false = comme avant.
	CameraStoreWalls = true, -- 17/12 tard : allumé aussi pour la PROD (Cantin : plus aucune différence DEV / PROD ; la PROD ne change qu'à la publication)
	CameraStoreWallsDev = true,
	-- L-950 (Cantin 17/12 tard, catalogue de la boutique Robux ; Config/Monetization, MonetizationService, RobuxShopController,
	-- Shared/OpenLuck, EventPillsController, Shared/Announce) : gamepasses ×32 et ×64 Cash (399 et 799 R$, suite de l'échelle
	-- Cash), gamepass ×2 Luck permanent (199 R$, chance personnelle ×2, carte Template_DoubleLuck de Clément), Server Cash et
	-- Server Speed ×2 / ×4 / ×8 pour tout le serveur pendant 30 min (19 / 49 / 99 R$, même file que Server Luck, cartes
	-- Template_ServerCash, Template_ServerSpeed et Template_ServerLuck). Pas de pass Sleeping Guards permanent. Achats Robux :
	-- en PROD seulement après un test humain passé (C2) ; Ids à 0 tant que les produits ne sont pas créés (« Soon », rien vendu).
	-- Un effet payé reste (gamepass possédé, tranche en file). false = comme avant.
	RobuxCatalogL950 = true, -- 17/12 tard : offres créées chez Roblox (PROD et DEV), allumé partout (plus de différence DEV / PROD)
	RobuxCatalogL950Dev = true,
	-- Cantin 17/12 tard (« quand on casse la vitrine, le vigile ne doit plus regarder vers la vitrine qui est cassée, il doit
	-- continuer sa ronde comme d'habitude ») : la casse ne le fait déjà plus réagir (GuardNoTurnOnGlass), mais sa ronde de jour
	-- le tourne vers la vitrine à chaque pause, donc vers le voleur posté devant. Vitrine cassée (Broken) : à la pause, il
	-- tourne le dos à la vitrine, puis vers le point suivant (Guard/GlassMark.PastGlass, GuardService) ; intacte ou
	-- refaite : comme avant. Le repérage dans le cône et la poursuite ne changent pas. Lu à chaque pas de pause. false = il se
	-- tourne vers la vitrine à la pause.
	GuardRoundPastGlass = true, -- 17/12 tard : allumé aussi pour la PROD (plus de différence DEV / PROD ; la PROD ne change qu'à la publication)
	-- La même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	GuardRoundPastGlassDev = true,
	-- L-953, raccord Z4 de Clément (tools/clement/ouverture-v29-f27/F27-Z4/RaccordZ4.md) : la casse F27 (StoreSmash) ouvre aussi
	-- des brèches locales dans les façades de Mammoth Mart et RexCo (zone 4 : crâne, peaux, coques), par les cellules de
	-- contact des vrais maillages (Shared/StoreSmash/PanneauxZ4, données générées Shared/StoreSmash/SurfacesZ4, hors dépôt :
	-- tools/ironix/casse-z4). Données absentes ou incomplètes, ou false : la casse R2 (ces coques restent entières jusqu'à
	-- l'effondrement). Ne joue que si StoreSmash est allumé.
	StoreSmashZ4 = true, -- 17/12 tard : allumé aussi pour la PROD (plus de différence DEV / PROD ; données SurfacesZ4 hors dépôt, sans elles : rendu R2)
	StoreSmashZ4Dev = true,

	-- Cantin 17/12 tard : chance des colis de rayon recalée sur l'avant-crochetage (Shared/LuckRecal). Le crochetage garde
	-- ses règles et ses textes (+1,5 par réussite, +6 au plus) et la chance affichée ne change pas ; seule la chance du TIRAGE
	-- (rareté et poids de l'objet) d'un colis de rayon ouvert après une série de crochetage devient base × finale ÷ maximale :
	-- toutes les réussites = le tirage d'avant le crochetage (pour tout le monde), moins de réussites = en dessous. Table du
	-- ×N, Server Luck, chance perso, cadeau du groupe, camions, fourgon, roue, colis offerts : inchangés. false = comme avant.
	LuckRecalLockpick = true, -- 17/12 nuit : allumé aussi pour la PROD (plus de différence DEV / PROD ; décision de Cantin)
	LuckRecalLockpickDev = true,
	-- L-953 suite QTE (Clément 17/12, tools/clement/ouverture-v29-f27/V29-QTE/Raccord.md ; Cantin 17/12 tard : « le crochetage du
	-- colis empiète sur l'animation […] les deux se lancent en même temps ») : le candidat V29-QTE, lu avec UnboxV29 au début
	-- de chaque ouverture : chez l'ouvreur d'un colis de rayon, une seule série de crochetage peinte par le film (cumul de
	-- chance et colis qui grossit de 8 % par réussite confirmée, jusqu'à +32 % ; ShelfOpen/CinemaV29Scene.PickStart), roue
	-- plus petite et à droite au clavier (CadranPC, LockpickController), film qui part à la sortie du crochetage : le serveur
	-- attend que la roue ait montré son résultat et se soit effacée (1,4 s, StoreHeistService.Pick.FilmHold) avant le tirage
	-- et RevealStarted ; le colis tombe au sol, puis le film de Clément (ShelfOpen/V29 : 4 s au moins, tuto compris,
	-- durée de Rendu.timeline). Le crochetage n'est jamais rejoué. Tirage, luck et mutations inchangés. false = le V29 d'avant
	-- (dossier ShelfOpen/V29Avant), exactement.
	UnboxV29Qte = true, -- 17/12 nuit : allumé aussi pour la PROD (plus de différence DEV / PROD ; le film V29 sort avec la prochaine publication)
	UnboxV29QteDev = true,
	-- L-953, casse F27 (StoreSmash, Cantin 18/12 : « les trucs qu'il ne faut pas qui se cassent, c'est tout ce qui est colis dans le
	-- magasin, et […] la petite étagère ») : les colis du rayon (dossier ShelfBoxes, prompts compris) et le présentoir de
	-- chaque ShelfSlot (Config/StoreSmash.Keep…) ne sont jamais découpés, cachés ni comptés par la casse, chez personne
	-- (Shared/StoreSmash/Shelves, raccord de Contacts côté serveur et client). Le reste de la casse ne change pas. false = comme avant.
	SmashKeepShelves = true, -- 18/12 : plus de différence DEV / PROD
	SmashKeepShelvesDev = true,
	-- Film V29, transitions et murs (Cantin 18/12, retour de Clément : « il faut ease in and ease out l'animation […] il faut
	-- faire attention qu'entre l'item et la caméra il n'y ait pas de mur […] il faudra le cacher pour l'animation ») ;
	-- ShelfOpen/FilmEaseWalls, lu au départ de chaque crochetage V29 et de chaque film V29 (ShelfOpen/CinemaV29Scene) :
	-- caméra du joueur → caméra du film (crochetage V29, ou film sans crochetage) et caméra du film → caméra du joueur (fin
	-- normale du film) en fondu Sine InOut de 0,35 s au lieu d'une coupe ; ce qui cache le colis ou l'objet à la caméra (murs,
	-- plafond, pièces de la map) caché chez ce client (UI/LocalHide) pendant le crochetage, le film et le retour, puis remis
	-- exactement (fin, annulation, mort, départ). Joueur, objet, colis, ouvriers et débris de la casse jamais cachés ; meubles :
	-- toujours Reveal/HideShelves. Durées, instants et sons du film inchangés. false = coupes sèches et murs visibles, comme avant.
	FilmEaseWalls = true,
	FilmEaseWallsDev = true,
	-- Cantin 18/12 (L-966) : la caisse exclusive du hub (ExclusiveShowcaseController) écrit dans chaque case de son billboard
	-- le nom et le revenu de base de l'objet (10 kg, sans mutation), comme la boutique Robux. false = textes de Clément.
	ShowcaseItemInfo = true,
	ShowcaseItemInfoDev = true,
	-- Cantin 18/12 (« les odds […] ne sont pas du tout bonnes ») : vue des chances (RobuxShop/ChanceView) sur l'écran
	-- UI_ChanceDetails de Clément : ses lignes d'exemple Preview_* (objets de démonstration) retirées de la copie du joueur,
	-- lignes clonées posées l'une sous l'autre à l'écart de ses exemples (resserrées si elles ne tiennent pas) ; caisse
	-- exclusive = ses objets seulement (pas de section des raretés) ; Server Luck et ×3 Luck = raretés seulement (pas de
	-- section des objets) ; titre de colonne ColAfter / ColWhenActive caché sans sa colonne. false = comme avant.
	OddsViewFix = true,
	OddsViewFixDev = true,
	-- Cantin 18/12 (« à peine sorti de l'animation, le vigile m'a déjà attrapé ») : pendant Guards.Stealth.FilmGrace s (1,5)
	-- après la fin de son film d'ouverture, l'ouvreur n'est repéré par aucun vigile (jour : ni jauge, ni « ? », ni départ
	-- parce qu'il le voit ; nuit : pas repéré) ; sortir du magasin avec l'objet pendant ce temps fait partir le vigile tout
	-- de suite, comme d'habitude ; ensuite tout redevient normal. Autres joueurs inchangés. GuardService.SetCarryGrace
	-- (grâce B), lu à chaque appel. false = comme avant.
	GuardGraceAfterFilm = true,
	GuardGraceAfterFilmDev = true,
	-- Clément (18/12, L-966) : caisse exclusive du hub : survol (souris) ou toucher (téléphone) d'une case de son billboard
	-- ouvre le Tooltip de la case (nom et revenu de l'objet), un seul à la fois ; sortie du survol ou toucher ailleurs le
	-- ferme ; jamais d'achat (BuyButton et PromptPart inchangés). false = comme avant (Tooltip toujours caché).
	ShowcaseTooltip = true,
	ShowcaseTooltipDev = true,
	-- Clément (18/12, L-967) : vue des chances (RobuxShop/ChanceView) : la pastille (Pill) de chaque ligne clonée prend la
	-- couleur de sa rareté (Config/Rarities) ; sans pastille dans la ligne, rien. false = fond neutre de Clément.
	OddsRarityTint = true,
	OddsRarityTintDev = true,
	-- Cantin 18/12 (« comme il était encore dans le couloir, il venait me pourchasser du couloir, je me faisais attraper tout
	-- le temps ») : poursuite d'un vigile de jour finie parce que le voleur est en zone safe : après son essoufflement, il marche
	-- Guards.SafeReturn.WalkTime s (3) vers son magasin, s'efface, réapparaît à son GuardSpawn (fondus FadeOut / FadeIn) et
	-- reprend sa ronde (sans ronde de jour : il disparaît, comme à son arrivée) ; pendant ce retour, SingleChaser ne le fait
	-- plus faire demi-tour (un nouveau vol : le vigile part du magasin). Autres fins de poursuite inchangées (retour à pied).
	-- Guard/SafeReturn, GuardService._SafeReturnMark / _SafeReturnStep / _SafeReturnFade. false = comme avant.
	GuardSafeReturnFade = true,
	GuardSafeReturnFadeDev = true,
	-- L-953 (Clément 18/12, tools/clement/ouverture-v29-f27/V29-Selection/Raccord.md, remplace V29-Chute) : le candidat
	-- V29-Selection, lu avec UnboxV29 et UnboxV29Qte au début de chaque ouverture (ShelfOpen/V29 : Rendu et PartitionArcade
	-- de Clément importés tels quels). Une seule chute dès la sélection du colis : la caisse part du vrai colis du rayon
	-- (Rendu.capture), se dégage, tombe et reste au sol pendant le crochetage (QTE) ; le film qui suit part de la caisse au
	-- sol (Grounded, même à zéro réussite) ; sans crochetage (tuto) la chute directe de 0,32 s depuis le rayon ; clone du
	-- colis préparé hors champ dès que l'invite du rayon s'affiche (Rendu.prime) ; couvercle à 0,414 s. Tirage, QTE, sons,
	-- casse et grâce du vigile inchangés. false = le V29-QTE d'avant (dossier ShelfOpen/V29Qte), exactement.
	UnboxV29Selection = true,
	UnboxV29SelectionDev = true,
	-- Cantin 18/12 (« pour l'exclusive crate, l'animation n'est toujours pas la bonne ») : le film V29 sur toutes les
	-- ouvertures chez l'ouvreur sauf camions, fourgon et Fortune Vault (qui n'en ont pas) : la caisse exclusive (lots ×1, ×3,
	-- ×10) prend le film avec l'Index de ses objets (Monetization.Crate, cote de chaque case) ; une ouverture sans magasin
	-- (caisse, colis offerts, roue) sans côté dégagé pour la caméra de la v22b prend quand même le film V29, posé devant
	-- l'ouvreur (Unbox.Place). Lu à chaque ouverture, avec UnboxV29. false = comme avant (caisse : l'ouverture d'avant).
	UnboxV29Everywhere = true,
	UnboxV29EverywhereDev = true,
	-- L-953 Audio61 (Clément 18/12, tools/clement/ouverture-v29-f27/V29-Audio61/Raccord.md, « audio DEV uniquement ») : dans
	-- le film V29-Selection, roulement I26 sur chaque cran (Roll0 à Roll8) et révélation R21 à R27 sur Prize selon la rareté
	-- de l'objet gagné (ShelfOpen/V29/Audio61 de Clément, importé tel quel). Les identifiants viennent de la configuration
	-- privée ReplicatedStorage.SAS61AudioDev posée par Clément dans la place DEV (jamais dans Git) ; le module ne route que
	-- dans le jeu DEV (GameId 10774974820). Sans configuration complète, hors DEV, son pas chargé ou coupé : les 25 sons du
	-- kit (Sons.luau), comme avant. P29 (attribut P29 du même dossier) : contact du colis, une fois (0,54 s au crochetage
	-- V29-Selection, 0,32 s en chute directe, rien après un crochetage) ; absent ou pas chargé : silence pour ce geste. Les 17
	-- sons sont préchargés dès l'arrivée de la configuration. Exception assumée à « DEV = PROD » (Clément : DEV seulement) :
	-- X reste false.
	UnboxAudio61 = false,
	UnboxAudio61Dev = true,
	-- Cantin 18/12 (« le petit bouton cadeau […] pour permettre d'offrir cette chose-là à un autre joueur ») : cadeaux Robux
	-- (Config/Monetization.Gifts, GiftService, GiftController). Le bouton GiftButton d'une carte offrable de la boutique Robux
	-- ouvre le choix d'un joueur du serveur (UI_GiftPicker), puis la fenêtre d'achat du produit « cadeau » de l'offre ; le reçu
	-- donne l'effet au destinataire, une seule fois, même parti (gardé et donné à son retour). Pas offrables : boosts du serveur,
	-- caisse exclusive, offres de chance, Open Now, pack de départ. Sans produit créé (Ids à 0), rien n'est vendable et les
	-- boutons restent cachés. Un cadeau déjà payé est toujours livré, interrupteur coupé compris. false = aucun bouton cadeau
	-- visible dans la boutique (ceux de la maquette compris), aucune fenêtre d'achat de cadeau.
	-- Réserve (Cantin 18/12 tard : « on le met en réserve finalement […] il ne faut plus que le bouton cadeau pour offrir sur le
	-- shop soit visible »). Cantin 23/12 (L-972) : « Oui, au DEV » ; sans l'écran UI_GiftPicker de Clément dans la place, les
	-- boutons restent cachés. PROD : achats, après son essai.
	RobuxGift = false,
	RobuxGiftDev = true,
	-- Cantin 18/12 (d'abord « tu le mets dans la réserve », puis « tu peux ajouter les offres permanentes […] qu'on puisse aussi
	-- offrir le VIP ») : avec RobuxGift, les gamepasses (VIP, ×N Cash, ×N Speed, Auto Collect, Quick Lock, +4 Displays) sont
	-- offrables : un produit cadeau par gamepass, au même prix, qui le donne au destinataire pour toujours dans son profil
	-- (Monetization.GiftedPasses, lu par MonetizationService.hasPass) ; refusé avant la fenêtre d'achat s'il le possède déjà ou
	-- si ce cadeau est déjà en route pour lui. Lu à chaque demande (Monetization.GiftPassesOn). false = aucun gamepass
	-- proposé en cadeau (bouton de leurs cartes caché, demande refusée) ; un cadeau de gamepass déjà payé reste livré.
	RobuxGiftPasses = false, -- avec RobuxGift
	RobuxGiftPassesDev = true, -- Cantin 23/12, avec RobuxGiftDev
	-- Réserve (Cantin 18/12 : « pour les cartes à paliers ×2 ×4 ×8 Cash et Speed […] ça on met en réserve » ; « je veux seulement
	-- mettre les paliers de côté et garder le reste du cadeau ») : avec RobuxGift et RobuxGiftPasses, les gamepasses des échelles
	-- (×2 à ×64 Cash : DoubleCash, CashTier4 à CashTier64 ; ×2 à ×64 Speed : DoubleSpeed, DoubleTraining, TrainingTier8 à
	-- TrainingTier64) deviennent offrables. À décider avant de rallumer : la carte d'une échelle ne montre que le palier suivant
	-- de l'acheteur, pas celui du destinataire. Lu à chaque demande (Monetization.GiftTiersOn). false = bouton cadeau caché sur
	-- ces cartes et demande refusée ; VIP, Auto Collect, Long Lock et +4 Displays restent offrables ; un cadeau d'échelle déjà
	-- payé reste reçu et livré. Aucun produit cadeau d'échelle à créer tant que c'est coupé.
	RobuxGiftTiers = false,
	RobuxGiftTiersDev = false,
	-- Cantin 18/12 (Play : « pour le ×3 chance personnel, il y a le même pourcentage pour maintenant et après ») : vue des
	-- chances de l'offre ×3 Luck (Shared/ChanceDetails.ForOffer) : la colonne After compte la dose ×3 multipliée par le gamepass
	-- ×2 Luck permanent du joueur (OpenLuck.PersonalFactorOf), comme le tirage après l'achat ; avant, la dose seule (×3 au lieu
	-- de ×6 pour un possesseur du gamepass). (Avant LuckP3, 18/12 au soir :) la meilleure caisse d'une zone garde Now = After : c'est la règle du tirage
	-- (ShelfOpen.LuckBoost = "AboveBox", aucune rareté de la zone au-dessus d'elle), prouvée par le banc odds2. false = avant.
	OddsBoostFix = true,
	OddsBoostFixDev = true,
	-- Cantin 18/12 (« les odds de l'exclusive crate doivent être en relation avec la chance actuelle du joueur : plus de chance,
	-- les pourcentages changent ») : la caisse exclusive tire avec la chance actuelle de l'acheteur (Server Luck, ×3 Luck, ×2 Luck
	-- permanent, cadeau du groupe : OpenLuck.Combine sans ×N tiré, sans crochetage, sans événement) par la règle des colis mis en
	-- rayon (OpenLuck.StockOdds sur les raretés de la caisse ; Shared/ChanceDetails.CrateWeights) : à ×1, exactement
	-- Monetization.Crate.Odds (30 / 30 / 25 / 10 / 4 / 1) ; ×2 : 10 / 10 / 50 / 20 / 8 / 2 ; à partir de ×2,5 : 0 / 0 / 62,5 / 25 /
	-- 10 / 2,5. Les cases Odd_n.Chance (boutique Robux, caisse du hub) et la vue des chances écrivent ces mêmes nombres, suivis
	-- chaque seconde. La cote « 1 IN N » de l'ouverture reste celle de l'objet (Crate.Odds). false = chances fixes, comme avant. Depuis LuckP3 : sans plafond.
	CrateLuck = true,
	CrateLuckDev = true,
	-- Cantin 18/12 (règle Roblox des objets payants au hasard ; étude luck-1812, partie D, C1 et C2 ; on corrige au DEV puis
	-- republication) : la vue des chances égale le tirage. (1) Le gamepass ×2 Luck permanent a sa vue « Odds » (After = dose
	-- × gamepass, OpenLuck.PersonalFactorOf). (2) Pour un joueur qui a le crochetage, les vues ×3 Luck, Server Luck ×2 / ×4 /
	-- ×8 et ×2 Luck montrent les chances selon le résultat de la série (onglets « Lockpick 0/4 » à « 4/4 », 0/4 d'abord :
	-- LuckRecal.DrawLuck(base, Lockpick.OpenLuck(base, réussites)), comme startReveal) ; sans la compétence, une mention
	-- « no lockpick ». (3) Carte ×3 Luck : « Better items for 30 min » (au lieu de « Rarer boxes », faux : la chance perso ne
	-- change pas la rareté des colis du rayon). Aucune règle de tirage changée (Shared/ChanceDetails, RobuxShop/ChanceView,
	-- Config/Monetization). Banc : tools/ironix/bancs/oddsconform-banc. false = comme avant.
	OddsConform = true,
	OddsConformDev = true,
	-- Cantin 18/12 (Play DEV : « dans les odds, avant et après, c'est toujours la même chose… il faut que tu mettes réellement
	-- les stats, avant la luck et après la luck ») : la vue des chances d'une offre de chance (×3 Luck, ×2 Luck permanent,
	-- Server Luck) montre SANS ce boost puis AVEC ce boost (Shared/ChanceDetails.ForOffer, en-têtes « WITHOUT » / « WITH » de
	-- RobuxShop/ChanceView), même quand le joueur l'a déjà : tout le reste identique (Server Luck, crochetage, événements) ;
	-- Server Luck : sans aucune Server Luck, puis avec ce facteur. Chaque colonne = le tirage du serveur pour ces bonus. Aucune
	-- règle de tirage changée. Banc : tools/ironix/bancs/oddsconform-banc. false = maintenant / après l'achat, comme avant.
	OddsWithoutWith = true,
	OddsWithoutWithDev = true,
	-- Cantin 18/12 (refonte de la Luck, proposition P3 ; étude docs/claude/notes/luck-1812/SYNTHESE.md ; Shared/LuckP3,
	-- Config/LuckP3) : Luck déterministe des colis de rayon de magasin PNJ, sans ×N tiré au hasard. Luck d'une ouverture =
	-- coefficient du crochetage (rareté 60 à 100 %, poids 80 à 100 %, mutations 36 à 100 % selon les réussites ; sans la
	-- compétence : aucune réussite) × total des boosts (Config/LuckP3.CombineBoosts) ; toutes les réussites sans boost =
	-- l'équilibrage d'avant le crochetage. La Luck réduit aussi les raretés sous le colis, fait monter les mutations d'effet
	-- par exposants (Config/LuckP3.ServerMutationRule) et les rayons sous Server Luck suivent la règle par cran
	-- (OpenLuck.ShelfOdds). Vue des chances (Shared/ChanceDetails) et cote « 1 IN N » (Shared/ItemOdds) par les mêmes
	-- fonctions.
	-- VALIDATION FINALE de Cantin (18/12, nuit ; docs/claude/notes/luck-1812/DECISION-CANTIN-ADDITIF.md, étude ADDITIF.md,
	-- règle B ; REMPLACE la multiplication décrite ci-dessus) : Luck ADDITIVE. Somme des ×N actifs (dose ×3, gamepass ×2,
	-- Server Luck, Luck Rush ×3, boost d'admin, méga tirage d'un admin), ×1 sans aucun : ×2 + ×3 = ×5, + Server ×8 = ×13,
	-- + Luck Rush = ×16, ×20 au compteur à 4/4 (+1 par réussite, Config/Lockpick.OnOpen.P3). Luck utile = (somme − 1) +
	-- coefficient du crochetage. Mutations d'un joueur boosté : total naturel × Luck utile, au plus 100 % (Server ×2 / ×4 /
	-- ×8 à 4/4 : 28,4 / 56,8 / 100 %), qualité qui monte encore au-delà. Rayons : chaque cran × Server Luck ^ 1,1, 2 crans.
	-- Aucun plafond. La caisse exclusive et la roue prennent la somme dose + gamepass + Server Luck (plus de saturation de la
	-- caisse à ×2,5 : ChanceDetails.CrateLuck et CrateWeights). Le reste d'un ancien ×2 du cadeau du groupe n'est plus relancé
	-- (GroupGiftService). Textes de Luck exacts (Config/Monetization, LiveEvents, AdminAbuse : LUCK_P3_TEXTS). Camions,
	-- fourgon, Fortune Tower, rayons d'événement, colis offerts, tuto : inchangés. Change la valeur d'offres vendues (×3 Luck, ×2 Luck, Server Luck, caisse exclusive) : ALLUMÉ DANS LE JEU
	-- DEV seulement (Cantin : « terminer l'implémentation dans le DEV ») ; la PROD attend son accord final et un test humain
	-- (C2). Banc : tools/ironix/bancs/luckp3-banc. false = le tirage publié, exactement.
	-- Cantin 18/12 soir (publication « dev to prod ») : « Oui, l'allumer en PROD ».
	LuckP3 = true,
	LuckP3Dev = true,
	-- Cantin 18/12 (« la télémétrie du crochetage », validée) : événement LockpickSeries à la fin de chaque série de
	-- crochetage d'un colis de rayon (réussites, niveau de la compétence, appareil annoncé par le client, fin et zone ;
	-- StoreHeistService.Pick.Measure, Config/Telemetry). Mesure seule : ni argent, ni sauvegarde, ni tirage. Lu à la fin de
	-- chaque série. false = rien d'envoyé.
	LockpickSeriesEvent = true,
	LockpickSeriesEventDev = true,
	-- Cantin 18/12 : un joueur qui porte un objet qu'il est en train de voler ne monte pas sur le tapis en passant à côté
	-- (TrainingService.start). false = comme avant.
	NoTreadmillWhileStealing = true,
	NoTreadmillWhileStealingDev = true,
	-- Cantin 18/12 : une alerte de vol active sort la victime du tapis, comme un saut (PvPService, Shared/TheftAlertLeave), puis la batte
	-- arrive comme avant. false = comme avant.
	TheftAlertLeavesTreadmill = true,
	TheftAlertLeavesTreadmillDev = true,
	-- Cantin (18/12) : tuto v7, la barre du bas (UI_Hotbar) montrée dès que le joueur arrive en zone safe avec l'objet de son
	-- premier braquage, puis jusqu'à la fin du tuto, la case de la batte (Slot_Bat) cachée (Config/Tutorial.V7.SafeBar) ; dans
	-- sa boutique, plus de mise en main automatique de l'objet sous antivol : CLICK / TAP YOUR ITEM BELOW (flèche sur sa case),
	-- puis PLACE IT ON THE FLOOR, la suite inchangée (TutorialV4Controller, Shared/TutorialV4). false = comme avant (barre
	-- cachée sauf case éclairée, objet mis en main tout seul).
	TutoHotbarOnSafe = true,
	TutoHotbarOnSafeDev = true,
	-- Cantin (18/12, des joueurs restent coincés sur le tapis) : tuto v7, sous RUN ON THE TREADMILL « THEN JUMP TO GET OFF », puis,
	-- l'étape du tapis finie et le joueur encore dessus, la consigne « JUMP TO GET OFF THE TREADMILL » jusqu'à ce qu'il en sorte
	-- (Config/Tutorial.V7, Shared/TutorialV4, TutorialV4Controller ; textes seulement, UI de Clément inchangée). false = comme avant.
	TutoJumpHint = true,
	TutoJumpHintDev = true,
	-- Cantin 18/12 (« tant que la personne n'a pas passé l'étape de chargement, n'est pas arrivée à 100 %, on ne peut pas la
	-- voler […] à partir du moment où c'est à 100 %, tout apparaît pour tout le monde ») : à l'arrivée d'un joueur, sa boutique
	-- se charge côté serveur comme avant (profil, objets exposés, revenus) mais reste cachée et intouchable pour les autres :
	-- objets exposés et leurs étiquettes hors de la map (DisplayService.SetHidden), porte non cassable, aucune prise (PvPService,
	-- message « This player is still loading! »). Tout apparaît en même temps pour tout le monde au signal de fin de l'écran de
	-- chargement (remote LoadingFinished : une seule fois, pas avant PvP.LoadingShield.MinSeconds s, Player.Presence Connected),
	-- puis PvP.LoadingShield.AfterSeconds s ; sans signal, délais de Config/PvP.LoadingShield ; ou tout de suite à une action de jeu du joueur (coup
	-- sur une vitre, prise d'un objet, sortie de sa boutique). Revenus et reste du jeu du propriétaire inchangés. Lu à chaque
	-- appel (Services/PvP/LoadingShield). false = comme avant.
	ShopHiddenWhileLoading = true,
	ShopHiddenWhileLoadingDev = true,
	-- Cantin 18/12 (bug vu en PROD : « il ne faut pas que la personne expulsée ni toute autre personne puisse re-rentrer
	-- par le trou ») : mini-jeu du verrou (LockTrapService), le passage à travers les murs de celui qui s'échappe ne va que
	-- vers dehors. Dès qu'il est passé hors des murs (Bounds et mur du fond posé), il le perd s'il revient vers la boutique
	-- (plus de Shared/ShopGlassExit.ReturnSlack studs) ; revenu dedans entre deux relevés, il n'est plus retenu et le
	-- serveur le sort devant la porte, comme tout joueur de dehors. Le trou visuel reste jusqu'à sa réparation. Les autres
	-- joueurs : murs toujours solides, sortis par le serveur comme avant. false = comme avant (passage gardé tant qu'il
	-- est à moins de LockTrap.ExitMargin studs de Bounds, retour compris).
	LockExitNoReentry = true,
	LockExitNoReentryDev = true,
	-- Cantin 18/12 (PROD : étiquette « ⏣ 19 », fenêtre à 39 R$) : le prix affiché est celui que la fenêtre ouvre. Le serveur
	-- (MonetizationService.offerLockedSkip) prend le palier le moins cher de son temps restant et de ce temps moins
	-- Monetization.OpenNow.SyncMargin (le client peut compter l'heure serveur un peu en avance) : jamais plus cher que l'étiquette.
	-- L'étiquette d'un objet porté et celle d'un BB_AntiTheft sans palier calculé ne montrent jamais le texte posé par Clément.
	-- false = exactement comme avant.
	OpenNowPriceSync = true,
	-- Cantin 18/12 : la même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	OpenNowPriceSyncDev = true,
	-- Cantin 18/12 (« des nouveaux joueurs ont du mal à poser l'item par terre […] quand une personne va cliquer, l'objet va
	-- automatiquement se mettre sur le sol, à l'étage du bas, et il y aura toujours de la place pour un item ») : dans SA
	-- boutique, un objet sous antivol (mode pose, ou en main) se pose au premier clic ou appui n'importe où, et dès son
	-- bouton PlaceButton : le serveur (UnboxService, Shared/AutoFloorSpot, Config/Unbox.Auto) choisit la place libre du sol du
	-- rez-de-chaussée la plus proche du point visé (sinon de l'entrée), loin des présentoirs, murs, vitres et porte, sans
	-- chevaucher les objets déjà posés ; repli garanti si tout est plein. Lu à chaque pose. false = comme avant (pose sous
	-- les pieds avec ClickToPlace, ou au point visé avec ses refus « pas de place »).
	AutoFloorPlace = true,
	-- Cantin 18/12 : la même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	AutoFloorPlaceDev = true,
	-- Cantin (18/12 : « faire en priorité l'adaptation du jeu à la console, pour manette » ; check-up agents-rapport/console.md ;
	-- Shared/Gamepad.SupportOn, avec Gamepad) : à la manette, toute fenêtre de Motion (fermeture de son contrôleur) et les
	-- vues posées sur la boutique Robux (Config/Gamepad.Popups) reçoivent la sélection et se ferment par ButtonB ; onglets
	-- cadres des récompenses choisis et validés par ButtonA ; crochetage « PRESS X » au lieu de « PRESS E ». false : comme
	-- avant (clavier, souris et tactile ne changent jamais).
	GamepadSupport = true,
	-- Cantin 18/12 : la même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	GamepadSupportDev = true,
	-- Cantin 18/12 (L-975) : classement de la semaine « TOP ROBUX WEEK » (stat WeeklyRobux de Config/WeeklyLeaderboard) :
	-- Robux dépensés dans la semaine, comptés par MonetizationService au reçu livré (une fois par PurchaseId) et à l'achat d'un
	-- gamepass confirmé par Roblox, au prix de Config/Monetization ; panneau du hub (tag Leaderboard, Stat = WeeklyRobux) et
	-- statue facultatifs, aucune récompense de rang. false : comme avant (rien compté, aucun panneau rempli).
	WeeklyRobuxBoard = true,
	-- Cantin 18/12 : la même chose allumée dans le jeu DEV seulement (Config/ProductIds.IsDev).
	WeeklyRobuxBoardDev = true,
	-- L-851 (Clément 18/12, jeu publié) : 1) bulle du repli (écran construit par le code) en largeur fixe 224 ou 280 px, trois
	-- lignes pour l'effet, une pour le titre et une pour le temps (plus de « LUC », « ×3 ») ; 2) l'écran de Clément
	-- UI_EventPills_F2R remplace le repli dès qu'il arrive dans PlayerGui (au premier boost, souvent avant la copie de
	-- StarterGui, le repli restait jusqu'au bout). EventPillsController ; false : comme avant.
	EventPillsFix851 = true,
	-- L-851 : la même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	EventPillsFix851Dev = true,
	-- L-959 (Clément 18/12, remplace le choix (a) du 17/12) : après un vol identifié (objet pris dans un magasin PNJ ou dans
	-- la boutique d'un autre joueur), chevrons FX_ChaseChevron au sol jusqu'à SA boutique, hors tuto (pendant le tuto : la
	-- flèche du tuto seule, TutorialArrowsCleanup et SingleGuideArrow inchangés) ; vol PNJ mis à l'abri en zone safe : guidage
	-- prolongé jusqu'au seuil de sa boutique ; vol PvP : entrée puis DepositZone, arrêt au dépôt (TensionController,
	-- Controllers/Tension/Trip, Config/HeistTension.Return). Lu à chaque image. false = comme avant (aucun chevron hors tuto).
	StealReturnChevrons = true,
	-- L-959 : la même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	StealReturnChevronsDev = true,
	-- Perf phase 2 (Cantin, 18/12) : chaque animation est chargée une seule fois par Animator puis rejouée (Shared/Anim/
	-- TrackCache) dans ItemLoopController, Reveal/Chest et RewardsController ; pistes libérées quand l'Animator quitte le
	-- jeu (objet détruit ou remplacé, réapparition). false = comme avant (un LoadAnimation à chaque lecture).
	AnimTrackCache = true,
	-- La même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	AnimTrackCacheDev = true,
	-- Perf phase 2 (Cantin, 18/12) : diagnostic temporaire des pauses de streaming (Player.GameplayPaused), temps d'image,
	-- objet porté, poursuite, corrections de l'antitriche et Heartbeat serveur (PerfDiagController + PerfDiagService) ;
	-- résumé agrégé envoyé au plus toutes les 10 s, une ligne [PerfDiag] dans la sortie du serveur. Jamais en PROD.
	PerfDiag = false,
	-- Allumé dans le jeu DEV (et TEST, LAB) et dans Studio seulement.
	PerfDiagDev = true,
	-- Cantin 18/12 (perf phase 3, ralentissements avérés) : le modèle porté sur la tête (CarryService, CarryVisual) n'est
	-- plus rangé dans le personnage mais dans Workspace/CarryVisuals/<UserId> (attribut CarrierUserId), toujours soudé à la
	-- tête : la boîte englobante du personnage reste celle d'un R15 (streaming, PauseOutsideLoadedArea), même pour un objet
	-- géant. Rendu, taille, mutation, halo, étiquette et contour identiques ; les lecteurs passent par Shared/CarryVisualFind.
	-- Lu à chaque prise. false = exactement comme avant (modèle dans le personnage).
	CarryVisualOutside = true,
	CarryVisualOutsideDev = true,
	-- Cantin 18/12 (perf phase 3) : la chute d'un objet de la pluie (ItemRainService.fall) est jouée par chaque client
	-- (Shared/ClientMotion, comme le fourgon) au lieu d'un PivotTo serveur à chaque image ; même hauteur, durée et courbe.
	-- Tirage, récompense et ramassage restent au serveur. Lu à chaque objet. false = exactement comme avant.
	ItemRainClientFall = true,
	ItemRainClientFallDev = true,
	-- Cantin 18/12 (mobile, traitements permanents inutiles ; Shared/PerfLite) : potions qui flottent, tapis au repos et colis
	-- de la vitrine exclusive ne sont plus animés hors du champ de la caméra (reprise à l'image où ils y reviennent) ; le
	-- bord « vu » des vigiles (GuardSeenEdgeController) ne relit plus la liste des vigiles à chaque image (liste tenue par
	-- les signaux du tag). Dans le champ, rendu identique. false = exactement comme avant.
	MobilePerfLite = true,
	MobilePerfLiteDev = true,
	-- Cantin 20/12 : gamepasses offerts par le studio (Config/GrantedPasses : VIP de Thepogo17, concours) ; lu par
	-- MonetizationService (checkPasses, hasPass) à chaque arrivée. false = rien d'offert, comme avant.
	GrantedPasses = true,
	GrantedPassesDev = true,
	-- Cantin 21/12 (« on appuie sur E et l'aiguille continue de partir » ; crochetage pendant l'ouverture d'un colis) : l'aiguille
	-- se fige à l'image de l'appui, le serveur juge l'angle que le joueur voyait (heure de cette image, bornée à Config/
	-- Lockpick.OnOpen.Snap.MaxLag), le test suivant repart de cet angle, au doigt et à la souris l'appui compte dès qu'on touche
	-- (LockpickController, Shared/Lockpick.SnapOn, Reveal/OpenPick). false = exactement comme avant.
	LockpickSnap = true,
	LockpickSnapDev = true,
	-- Cantin 21/12 (« quand on est repéré et attrapé, la vitrine se répare tout de suite […] au lieu de nous TP dehors en
	-- boucle quand on veut rentrer ») : avec NpcWindowRegen, un joueur attrapé DANS un magasin PNJ est sorti après le coup,
	-- et la vitrine de cette casse est refaite à ce moment-là (PV pleins, plus fermé pour lui) : il la recasse pour rentrer.
	-- Les autres joueurs dedans y restent et sortent à travers la vitre, comme après les 10 s (StoreHeistService.CatchRepair,
	-- lu à chaque capture). false = vitrine cassée jusqu'aux 10 s et joueur ressorti à chaque entrée, comme avant.
	NpcCatchRepair = true,
	NpcCatchRepairDev = true,
	-- Cantin 21/12 (« la vitrine se répare tout de suite avec les ouvriers ») : à cette réparation, les ouvriers et le nuage
	-- de la casse F27 de Clément (tels quels, 5 s, sans son) jouent devant la vitrine (WindowRepairController). Visuel
	-- seulement, la vitre est déjà refaite. Lu à chaque réparation. false = vitrine refaite sans ouvriers.
	NpcCatchWorkers = true,
	NpcCatchWorkersDev = true,
	-- Cantin 21/12 (« parfois la vitrine reste cassée longtemps ») : chez un joueur, une vitrine creusée par un coup pendant
	-- qu'un autre effet la cachait en local (film d'ouverture, plan de capture) gardait « cachée » comme valeur à remettre :
	-- refaite par le serveur, elle restait invisible chez lui. Allumé : la vitre creusée rend toujours une vraie vitre
	-- visible, et une vitrine refaite est montrée si plus aucun effet ne la tient (ShatterController). false = comme avant.
	WindowGlassUnstick = true,
	WindowGlassUnstickDev = true,
	-- Cantin 21/12 : plus l'objet porté ou tenu est gros, plus le joueur peut dézoomer, et la caméra recule un peu toute
	-- seule, puis revient au dépôt (CarryZoomController, Config/Camera.Carry). Rien pendant une ouverture ou le tuto.
	-- false = exactement comme avant.
	CarryZoom = true,
	CarryZoomDev = true,
	-- Cantin 21/12 (réserve du 18/12, « protection débutant ») : tant qu'un joueur n'a pas cassé la porte d'un autre joueur et
	-- que ses PvP.BeginnerRobShieldDuration premières s de jeu ne sont pas passées, sa porte refuse les coups et ses objets ne
	-- se volent pas (PvPService) ; texte sur le panneau de sa boutique (PvPController). false = comme avant, aucune écriture.
	BeginnerRobShield = true,
	BeginnerRobShieldDev = true,
	-- Cantin 21/12 (« verrou vu différemment selon les joueurs ») : l'interdiction de revoler une boutique (RobCooldown, un seul
	-- joueur) ne fait plus tomber la grille du verrou chez lui (ShopLockGateController) ; son panneau dit « You can't rob this
	-- shop: 0:23 », et le vrai verrou s'affiche pareil pour tous (PvPController). false = comme avant.
	RobBanDistinct = true,
	RobBanDistinctDev = true,
	-- Cantin 21/12 (réserve du 18/12, « coups permis partout en zone safe, sauf sur le tapis ») : entre deux joueurs en zone
	-- safe, un coup de batte pousse légèrement (Bat.SafePush), sans étourdir ni rien faire tomber ; jamais si l'un des deux est
	-- sur le tapis ou dans le tuto (BatService, usage « Push »). false = coup refusé en zone safe, comme avant.
	SafeZoneBat = true,
	SafeZoneBatDev = true,
	-- Cantin 21/12 (« transparence obligatoire quand quelqu'un tient un objet, en main ou pendant un vol ») : un gros objet
	-- (échelle Weight.CarryFadeFromScale ou plus) porté sur la tête OU tenu en main est translucide (Weight.CarryFade) chez
	-- TOUS les joueurs (CarryController) ; un petit objet reste plein, un objet au sol ou exposé aussi. false = comme avant
	-- (seul le porteur voit son objet porté translucide, l'objet en main reste plein).
	CarryFadeForAll = true,
	CarryFadeForAllDev = true,
	-- Cantin 21/12 (« un objet de 50 000 kg ne doit pas donner la même vitesse ni la même hauteur de saut qu'un objet de
	-- 5 kg ») : vitesse et saut du porteur réduits selon le poids (Config/Weight.CarryPhysics, ItemWeight.CarryFactors ;
	-- CarryService, StatsService.SetCarryLoad). Lu à chaque prise, jamais pendant le tuto ; s'applique aussi à un objet volé à un
	-- joueur (Cantin 22/12). Allumé dans le jeu DEV seulement : Cantin y juge les valeurs (V0). false = comme avant.
	CarryWeightPhysics = false,
	CarryWeightPhysicsDev = true,
	-- Cantin 21/12 : équipements « à la Brainrot » (Config/Gear, GearService, GearController). Coupés PARTOUT, jeu DEV compris
	-- (exception demandée) : rien ne s'allume avant les modèles de Clément (prix refaits le 22/12). false = aucun outil, aucun
	-- panneau, remotes UseGear et BuyGear sans écouteur. Lu au démarrage du serveur et du client.
	Gear = false,
	GearDev = false,
	-- N3, réseau et téléphone (Cantin 21/12 ; suite de perf-1812) : cinq corrections de coût, rendu identique, un interrupteur
	-- chacune. false = exactement comme avant.
	-- HudController.update (chaque image) : ni attribut lu ni chrono parcouru tant qu'il n'y a rien à changer.
	HudIdleLite = true,
	HudIdleLiteDev = true,
	-- Jauge du fourgon blindé (ArmoredVanController) : texte du Timer recalculé seulement quand il change, taille plus
	-- réécrite tant qu'elle est trop loin pour être dessinée.
	VanBarsLite = true,
	VanBarsLiteDev = true,
	-- PlotDoorController : porte fermée et joueur loin, distance relue moins souvent (0,1 s au plus).
	PlotDoorLite = true,
	PlotDoorLiteDev = true,
	-- Passants et témoins en balade à plus de 200 studs de tout joueur : boucle serveur à 0,5 s au lieu de 0,1 s
	-- (Services/Npc/FarPace). Virages, pauses, fuites, « ? » et appels : cadence d'avant.
	NpcFarPace = true,
	NpcFarPaceDev = true,
	-- DisplayService : attribut CashRegister des parcelles (1 écriture par seconde et par boutique, envoyée à tous), lu par
	-- aucun écran, plus écrit.
	RegisterAttributeOff = true,
	RegisterAttributeOffDev = true,
	-- Cantin 21/12 (« une aura pour les séries de vols sans se faire choper ni taper ») : vols réussis d'affilée, comptés par le
	-- serveur (StealStreakService, Config/StealStreak), remis à zéro au premier coup reçu, à la capture et à la mort ; attributs
	-- StealStreak et StealStreakTier du Player. Lu au démarrage du serveur. false = rien compté, aucun attribut, comme avant.
	StealStreak = true,
	StealStreakDev = true,
	-- Cantin 21/12 : aura du palier de la série, vue par tous (StealStreakAuraController ; repli provisoire du code tant que les
	-- modèles FX_StealStreak_1 à _3 de Clément manquent). DEV seul depuis le 23/12. false = aucune aura.
	StealStreakAura = false,
	StealStreakAuraDev = true,
	-- Cantin 21/12 (« classement du meilleur défenseur ») : classement de la semaine « TOP DEFENDER WEEK » (stat WeeklyDefense) :
	-- 1 point par défense réussie, au plus 1 par voleur toutes les 5 min (WeeklyLeaderboardService, Config/WeeklyLeaderboard.
	-- Defense) ; panneau du hub (tag Leaderboard, Stat = WeeklyDefense) et statue facultatifs. false = comme avant.
	WeeklyDefenseBoard = true,
	WeeklyDefenseBoardDev = true,
	-- Cantin 21/12 (« la chance sur N du présentoir ne correspond pas à celle qu'on a eue dans le colis ») : l'objet garde le
	-- « 1 IN N » montré à son ouverture (Items[uid].Odds, Shared/KeptOdds), il le suit au vol, et le grand socle l'affiche ;
	-- objet d'avant : la cote de Shared/ItemOdds. Lu à chaque ouverture. false = rien d'écrit, cote d'avant partout.
	ItemKeepsOdds = true,
	ItemKeepsOddsDev = true,
	-- Cantin 21/12 (mutations Disco et Meteor pendant ces événements ; Shared/EventMutations, Config/Mutations.EventEffects) :
	-- ÉTEINT, il manque les visuels de Clément (FX_Mutation_Disco et _Meteor, MutationStyles/Disco et Meteor). false =
	-- aucun tirage ni ligne en plus ; un objet qui porte déjà une de ces mutations la garde.
	EventMutations = false,
	EventMutationsDev = false,
	-- Cantin 21/12 (« quand on tape sur la vitrine, bugs de réseau ») : un coup vu compte. Serveur : HitWindow supporte la gigue
	-- du réseau (Net, SmoothDebt ; débit de 5 coups/s inchangé), la portée se juge aussi sur les places que le
	-- joueur vient d'avoir ou atteint juste après (Balance.Hit.Smooth). Client : vitrine atteinte en courant pendant le geste
	-- frappée à l'impact, barre de PV qui baisse à l'impact et rejoint les PV du serveur. false = exactement comme avant.
	WindowHitSmooth = true,
	WindowHitSmoothDev = true,
	-- Cantin 21/12 (« l'éclat de la vitre aussi à l'étage ») : les vitres de l'étage (Floor_2, « Pane_* » sans tag ShopGlass)
	-- comptent comme celles du bas : elles éclatent quand un joueur les traverse (évadé du verrou, intrus projeté), à la hauteur
	-- où il est (GlassThrowService, Shared/ShopGlass) ; et une vitre passée entre deux relevés du serveur (joueur rapide) éclate
	-- aussi, en haut comme en bas (LockTrapService). Relu à chaque appel. false = seules les vitres taguées, comme avant.
	UpperGlassBurst = true,
	UpperGlassBurstDev = true,
	-- Cantin 21/12 (« le propriétaire aussi peut sortir par la vitre pour pourchasser les voleurs ») : mini-jeu du verrou, à la fin
	-- du décompte, le propriétaire dans sa boutique traverse aussi ses vitres, vers dehors seulement, tant qu'un intrus s'échappe
	-- et LockTrap.OwnerExitTime s après (LockTrapService). false = seuls les intrus sortent par les vitres, comme avant.
	OwnerWindowExit = true,
	OwnerWindowExitDev = true,
	-- Cantin 21/12 (« vrai mini-jeu : compteur, texte, UI inutiles masquées pendant ce mini-jeu seulement ») : textes de fuite,
	-- grand compteur de repli et HUD allégé (LockTrapController, Config/LockTrap.Chase). DEV seul depuis le 23/12, avec
	-- le repli du code tant que l'écran UI_LockTrap de Clément manque. L-1036 (26/12) : avec sa carte à droite (UI_LockTrap.Counter),
	-- le propriétaire la voit aussi, à la place de l'alerte de vol, le temps du décompte. false = la ligne de texte d'avant, aucun écran masqué.
	LockChase = false,
	LockChaseDev = true,
	-- Cantin 21/12 (« coups de batte entre joueurs imprécis (réseau) ») : le serveur juge le coup de batte sur ce que le
	-- frappeur voyait (places relevées par le serveur, retour en arrière borné ; Services/PvP/BatRewind, Config/Bat.Rewind), et
	-- le son du coup part tout de suite chez lui (BatController). false = portée et marge d'avant, aucun relevé.
	-- DEV seul depuis le 23/12, essai à deux attendu : banc batrewind (réseau simulé, joueurs en course), coups vus touchés refusés 85 % → 23 %,
	-- mais coups vus ratés comptés 6,5 % → 23 %, et la victime voit son frappeur à 50 studs en moyenne au lieu de 13.
	BatServerRewind = false,
	BatServerRewindDev = true,
	-- N9, Cantin 21/12 (RESET d'un profil en PROD, sauvegardes réelles) : la commande admin ResetProfile devient sûre et permise en
	-- PROD : admins de Admin.UserIds seulement, mot tapé, copie datée du profil AVANT l'effacement (copie ratée = refus, rien
	-- n'est effacé), tout ce qui vient d'un achat Robux gardé, journal, et retour à la dernière copie (mot RESTORE).
	-- AdminService (safeReset), DataService (BackupAsync, ReadBackupAsync), lu à chaque commande. Éteint en PROD jusqu'à
	-- l'accord de Cantin après son test ; false = PROD refusée et RESET d'avant ailleurs, exactement.
	ProdProfileReset = false,
	-- La même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	ProdProfileResetDev = true,
	-- « WANTED » (Cantin 21/12, lancé le 22/12) : les intrus présents dans ma boutique, avec une croix rouge quand ils en sortent
	-- (server/Services/WantedService, client/Controllers/WantedController). DEV seul depuis le 23/12 : l'écran UI_Wanted de Clément
	-- est posé ; lu à chaque passage côté serveur, au démarrage côté client. false = ni liste, ni message, comme avant.
	WantedList = false,
	-- La même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	WantedListDev = true,
	-- L-977 point 2, Cantin 22/12 (« but toujours visible ») : l'objectif « ZONE n, vitesse / requise » reste sur le HUD hors du
	-- tapis aussi, en plus petit ; caché pendant tuto, ouverture, braquage, portage, fuite, mini-jeu, fenêtre ou annonce ; zone
	-- atteinte : « ZONE n OPEN », puis la suivante (TreadmillGoalController). Remplace la limite au tapis demandée par Clément le
	-- 14/12 (L-905). Sans effet si NextZoneTreadmillOnly est coupé. false = seulement sur le tapis, comme avant.
	NextZoneAlways = true,
	NextZoneAlwaysDev = true,
	-- L-979 point 4, Cantin 22/12 (« GET $110 » du tuto) : la flèche du tuto montre la dalle dès qu'elle porte de l'argent
	-- (TutorialV4Controller), et le joueur resté debout dessus pendant le tuto est payé sans sortir ni revenir (DisplayService).
	-- Lu à chaque passage. false = ni flèche ni paiement sur place, un seul ramassage par arrivée, comme avant.
	TutoPadCash = true,
	TutoPadCashDev = true,
	-- Cantin 22/12 (« à chaque réparation de vitrine, les ouvriers », boutiques des joueurs comprises) : les ouvriers et le
	-- nuage de Clément à toute réparation. WindowService.Workers (serveur : heure publiée), StoreHeistService.RegenSchedule,
	-- WindowRepairController (client). Visuel seul : l'heure où la vitre revient ne change pas. Lu à chaque casse, à chaque
	-- réparation et à chaque trou de vitre. false = magasin PNJ après une capture seulement (NpcCatchWorkers), comme avant.
	WindowRepairWorkers = true,
	-- La même chose dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	WindowRepairWorkersDev = true,
	-- Cantin 22/12 (« fige les PNJ à plus de 300 studs, vas-y ») : passants et témoins en simple balade, sans aucun joueur à
	-- moins de 300 studs : ancrés, Humanoid et animations arrêtés (Services/Npc/FarFreeze), réveillés dès qu'un joueur approche
	-- ou qu'il se passe quelque chose. Jamais vigiles, police ni camion. Relu à chaque pas ; false = comme avant.
	NpcFarFreeze = true,
	NpcFarFreezeDev = true,
	-- L-989 (Clément 22/12, accepté par Cantin le 22/12) : prendre et poser, l'objet reste dans les mains. Chez le joueur qui
	-- prend : l'objet reste visible à sa place jusqu'à Lift, suit les mains jusqu'à Grab ; à la pose, trajet inverse jusqu'à
	-- Release (CarryController, Carry/HandPath, lu à chaque geste). Chez tous : l'objet porté garde sa face vers l'arrière du
	-- porteur (CarryService.weldToHead, lu à chaque prise). false = objet caché jusqu'à Grab et sens d'avant, exactement.
	CarryInHands = true,
	CarryInHandsDev = true,
	-- L-977 point 1 (Cantin, 22/12) : cadeau de fin de tuto donné dès le premier vol fini (premier encaissement), sans attendre le
	-- second vol ni ses 300 s ; Hoverboard au lieu du Galaxy Projector, antivol de 180 s au lieu de 900, posé tout seul au
	-- sol de sa boutique avec le compte à rebours de l'antivol (Config/Tutorial.V5.Gift, TutorialService, UnboxService.PlaceLocked).
	-- Avec le tuto v5. Lu au chargement : pris au prochain serveur. false = le cadeau d'avant, à la fin, exactement.
	-- ÉTEINT PARTOUT le 24/12 après son essai (Cantin : « le Hoverboard, c'est tout à la fin du tuto, pas en plein milieu »).
	TutorialGiftEarly = false,
	TutorialGiftEarlyDev = false,
	-- Cantin (24/12) : le Hoverboard, son antivol de 180 s et sa pose toute seule dans la boutique, mais donnés à la vraie fin du tuto
	-- (après le second vol), avec « TUTORIAL COMPLETE! » au même moment (Config/Tutorial.V5.Gift). Lu au chargement. Première minute :
	-- PROD après son essai, avec EarlyPrices (prix réglés pour ce cadeau). false = le Galaxy Projector, 900 s, dans l'inventaire.
	TutoHoverboardEnd = false,
	TutoHoverboardEndDev = true,
	-- L-977 point 3, L-802 (Cantin, 22/12 ; accord de Clément) : prix du début, variante 6b (Config/Economy.EARLY_PRICES : tapis 4
	-- à 10, présentoirs 3 et 4, étage, kit de la zone 3, arbre, revenus Commun et Peu commun, poids volés). Lu au
	-- chargement : pris au prochain serveur ; aucun profil converti. false = les prix d'avant, exactement.
	EarlyPrices = true,
	EarlyPricesDev = true,
	-- L-979 points 1 (Cantin, 22/12) : le panneau de la zone 2 dit vrai : seuil baissé (Config/Zones.ZONE2_SIGN_SPEED) et rampe du
	-- vigile en zone 2 (Config/Chase.V3.Ramp). Lu au chargement : pris au prochain serveur. false = 15K, sans rampe.
	Zone2Sign = true,
	Zone2SignDev = true,
	-- L-984 (Clément 22/12 : « on retire la luck du serveur pour le moment », « tout ce qui est double server, retire » ; accepté
	-- par Cantin) : Server Luck, Server Cash et Server Speed (×2, ×4, ×8) ni montrés ni proposés : cartes et achat
	-- (RobuxShopController), vue des chances (RobuxShop/ChanceView), fenêtre d'achat refusée par le serveur (MonetizationService,
	-- PromptServerLuck) ; règle : Monetization.ServerOfferHidden, lue à chaque appel (à chaud). Un reçu payé est livré, une
	-- tranche achetée ou gardée d'un serveur à l'autre tourne et s'affiche jusqu'au bout. false = les offres comme avant.
	ServerOffersHidden = true,
	ServerOffersHiddenDev = true,

	-- L-987 (Clément, 22/12, accepté par Cantin ; Guard/Life, GuardLifeController, Config/Guards.Life) : vigile de magasin
	-- vivant : il sifflote pendant ses pauses de ronde, sursaute quand il remarque quelqu'un, siffle au départ de la poursuite
	-- et dort sur une chaise pendant Sleeping Guards. Apparence seulement : détection, poursuite, vitesses et chronos
	-- inchangés. Rien tant que les animations de Clément ne sont pas dans les modèles. false = comme avant.
	GuardLife = true,
	-- La même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	GuardLifeDev = true,
	-- Son du sifflotement (Audio API, étouffé derrière la vitre), avec GuardLife. Éteint partout : Clément n'a pas encore
	-- donné son oui à l'écoute des trois phrases. false = il sifflote sans bruit (animation et notes).
	GuardWhistleSound = false,
	GuardWhistleSoundDev = false,
	-- L-988, Cantin 22/12 (coups et joie validés par Clément) : poings et ventouse frappent de tout le corps à l'arrêt, du haut du
	-- corps en mouvement ; le joueur dont le coup casse la vitre, lui seul, lève les bras (Shared/Anim/BodyHits, HitController ;
	-- Config/Tools.HitAnimationsFull et FinishAnimation, Config/AnimFeel.BodyHits) ; course portée jouée au plus à 2 fois sa
	-- vitesse (AnimFeel.BodyHits.RunMaxRate). Sans effet tant que les *_Full d'une arme ne sont pas posées. false = comme avant.
	FullBodyHits = true,
	FullBodyHitsDev = true,
	-- L-986, Cantin 22/12 (« aucune poussée à la batte en zone safe ») : le coup léger de SafeZoneBat ne déplace plus la cible ;
	-- son corps encaisse sur place (Pushed*), effet, son et arrêt de 0,04 s (BatService, BatController, Config/Bat.SafeHit).
	-- Couloir et défense de sa boutique : inchangés. false = la petite poussée d'avant (Bat.SafePush).
	SafeHitInPlace = true,
	SafeHitInPlaceDev = true,
	-- Clément et Cantin 22/12 (« que le bouton E soit dynamique comme les PV des magasins ») : toutes les invites E au point de
	-- l'objet le plus proche du joueur, taille et opacité selon la distance, comme la barre de PV des vitres (L-889). Client
	-- seul : PromptDynamicController (Config/PromptDynamic ; modèle facultatif BB_Prompt). Lu au démarrage. Éteint en PROD :
	-- Cantin et Clément jugent d'abord dans le DEV. false = les invites de Roblox, exactement comme avant.
	PromptDynamic = false,
	PromptDynamicDev = true,
	-- L-995 point 1, Cantin 22/12 : panneau de la zone 3 à 300 000 de Speed au lieu de 1,6 M (Config/Zones.ZONE3_SIGN_SPEED, table 2
	-- de l'économie). Lu au chargement : pris au prochain serveur. false = 1,6 M.
	Zone3Sign = true,
	Zone3SignDev = true,
	-- Cantin 22/12 au soir (étude d'économie, « Oui, change ») : panneau de la zone 4 à 60 M de Speed au lieu de 170 M
	-- (Config/Zones.ZONE4_SIGN_SPEED, table 2). Lu au chargement : pris au prochain serveur. false = 170 M. Le Hammer à 250 M $
	-- au lieu de 420 M, décidé avec, suit EarlyPrices (Config/Economy.EARLY_PRICES).
	Zone4Sign = true,
	Zone4SignDev = true,
	-- L-995 point 4, Cantin 22/12 (« à chaque fois qu'on découvre une rareté dans la zone, on gagne ce montant-là ») : la première
	-- fois qu'un joueur rapporte d'un magasin un objet d'une rareté donnée d'une zone donnée, il gagne la Speed de la zone
	-- (Config/Index.RarityFinds), une fois à vie par couple (UnboxService, IndexService ; profil : RarityFinds). Lu à chaque
	-- rangement. false = rien n'est versé, lu ni écrit.
	RarityDiscoverySpeed = true,
	RarityDiscoverySpeedDev = true,

	-- Lot « retour » (Cantin 22/12 ; L-977 points 4, 5 et 7, L-979 point 3) --------------------------------------------------
	-- Après le tuto, une seule sollicitation du jeu à la fois, ordre fixe, 20 s entre deux et 3 min entre deux offres
	-- (Shared/AutoOffer, Controllers/UI/OfferGate). Coupé : AutoOfferQueue seul, comme avant.
	OneOfferAtATime = true,
	OneOfferAtATimeDev = true,
	-- « Tomorrow: Zone 3 item! » dès que le J1 est réclamable, une fois par profil (RewardService, Rewards.Preview).
	TomorrowGift = true,
	TomorrowGiftDev = true,
	-- Accord des notifications demandé au cadeau de fin de tuto, une fois par profil ; coupé : 4 min après l'arrivée.
	NotificationAskAtGift = true,
	NotificationAskAtGiftDev = true,
	-- Notifications GiftUnlocked et DailyReady (Config/Notifications). Inertes tant que leurs MessageId sont vides.
	ReturnNotifications = true,
	ReturnNotificationsDev = true,
	-- Starter Pack 45 s après le premier encaissement, tuto fini ; coupé : 3 min après le tuto (StarterPackAuto l'ouvre toujours).
	StarterPackAfterCash = true,
	StarterPackAfterCashDev = true,
	-- Attrapé en zone 2 faute de Speed : offre du gamepass ×2 Speed, une fois par séance (Config/HelpInvite.SpeedOffer).
	SpeedOfferOnCatch = true,
	SpeedOfferOnCatchDev = true,
	-- Essais gratuits des gamepasses (Creator Hub) : un essai n'est ni gardé après sa fin, ni sauvegardé, ni compté comme un achat
	-- (MonetizationService.Trials). Roblox muet : le doute est gardé au profil jusqu'à sa réponse (C43, 23/12). N'active aucun essai chez Roblox. Coupé : un essai compte comme un achat, comme avant.
	PassTrials = true,
	PassTrialsDev = true,
	-- L-995 point 5, L-997 (Clément et Cantin, 22/12 ; « Oui, fusionne ») : tuto à 8 consignes, par-dessus le tuto v7 : les textes
	-- fusionnés de Config/Tutorial.Short sur les mêmes étapes, clés, flèches et conditions (Shared/TutorialV4, TutorialV4Controller) ;
	-- main tout de suite sur la case, JUMP TO GET OFF THE TREADMILL en secours, une coche par consigne, mesures « V4Short ». Lu à
	-- chaque passe. Éteint aussi dans le DEV : sort dans la mise à jour suivante, après l'accord de Clément sur les textes.
	-- false = les textes d'aujourd'hui, exactement.
	TutorialShort = false,
	TutorialShortDev = false,
	-- L-985 (Clément 22/12 ; Cantin 22/12 : « on passe à 5 objets comme Clément le propose ») : caisse exclusive à 5 objets, Disco
	-- Ball 60 %, Golden Gramophone 25 % (devient Légendaire, ×25 de revenu pour ceux qui en ont), Crystal Skull 10 %, Neon Jukebox
	-- 4 %, Golden Planet 1 % ; plus de Golden Rocket (celles déjà possédées restent entières). Config/Items (rareté) et
	-- Config/Monetization.Crate (Odds, Items), donc le tirage, la boutique, la caisse du hub, la vue des chances et
	-- l'ouverture. Lu au chargement : pris au prochain serveur. DEV allumé le 24/12 : panneau du hub à 5 cases posé (place v2947),
	-- la caisse de la boutique revient avec l'écran v38. PROD : à allumer dans la même
	-- publication que l'écran v38 et BB_ExclusiveShowcase à 5 cases de Clément ; avec les anciens écrans, les icônes
	-- des cases 3 à 5 ne seraient pas celles des objets : tant que l'écran n'a pas une case par objet, la caisse n'est pas vendue.
	-- PAR CE FICHIER SEULEMENT, jamais par la clé Configs Feature_ExclusiveCrateFive (refusée : Config/LiveFeatures.FileOnly) :
	-- elle changerait la caisse sans l'écran. Retour arrière sans republier : Feature_RobuxCrate = false (caisse retirée au
	-- prochain serveur ; dans le jeu DEV, Feature_RobuxCrateDev = false aussi) ; à garder court : une caisse déjà payée n'est livrée
	-- qu'une fois la caisse rallumée. Le jour de l'allumage, fermer les anciens serveurs (ils tirent encore 6 objets).
	-- false = la caisse à 6 objets, exactement.
	ExclusiveCrateFive = false,
	ExclusiveCrateFiveDev = true,
	-- L-998 (Clément, validées ; accord de Cantin 22/12) : poêle, masse, tronçonneuse, machette, clé, massue tiki, hache de pierre,
	-- pied-de-biche, pioche et rame ont leurs propres coups et leur propre attente, la ventouse sa propre attente : corps entier à
	-- l'arrêt (`_Full`), haut du corps en marche (Config/Tools : Idle, HitAnimations, FullHits, Before ; Shared/Anim/HitVariants,
	-- BodyHits, ToolIdle ; HitController, AnimationController). Lu à chaque coup et à chaque prise en main. Les coups
	-- corps entier demandent aussi FullBodyHits ; les attentes, ToolIdle et ToolIdleOwnPoses. Animation pas posée : celle d'avant.
	-- L-1008 (Cantin 22/12 : « Oui, tout ») : le même pour les neuf dernières armes (pelle, massue cactus, piolet, marteau de lave,
	-- meuleuse, ancre, hache d'incendie, hache d'obsidienne ; marteau : son attente, ses coups restent en haut du corps).
	-- false = comme avant, exactement.
	WeaponOwnAnims = true,
	WeaponOwnAnimsDev = true,
	-- L-981 (Cantin 22/12) : bouclier de base (BaseShieldService, Config/BaseShield) : tant qu'il est actif, personne ne casse la
	-- porte ni ne prend d'objet dans la boutique ; fin en heures réelles, sauvegardée ; 10 min offertes une seule fois après le
	-- premier vol subi ; son propriétaire le garde quand il braque (Cantin 26/12). Éteint en PROD jusqu'à son test joué
	-- (sauvegardes, C2). false = ni attribut, ni refus, ni écriture de profil, exactement comme avant.
	BaseShield = false,
	BaseShieldDev = true,
	-- L-981 : vente du bouclier en Robux (3 durées, Config/BaseShield.Offers). DEV depuis le 26/12 (Cantin : « on fait aussi le bouclier
	-- de base ») ; PROD : après la création des trois produits et son essai. Prix de Clément (23/12). En vente, Lock 10 min sort de la boutique. Demande aussi BaseShield. false = ni offre ni achat.
	BaseShieldShop = false,
	BaseShieldShopDev = true,
	-- L-817, L-905 (Réserve, Cantin 14/12 : « ce sera pour le prochain ») : offres Robux selon l'endroit (ContextOfferService,
	-- Config/ContextOffers). ContextOffers : l'effet de ce qui est payé et la proposition ; false = rien de proposé, un reçu reste
	-- à Roblox, ce qui est déjà payé attend au profil, exactement comme avant pour tous. Éteint partout le 26/12 (Cantin) : Quick Grab annulé, porte et vitrine d'un coup en Réserve.
	ContextOffers = false,
	ContextOffersDev = false,
	-- La vente de chaque offre, seule (demande aussi ContextOffers) : Lock 30 min, porte d'un coup, vitrine d'un coup, Quick
	-- Grab. false = plus proposée ; ce qui est payé est livré et sert quand même. Lus à chaque usage.
	ContextShopLock30 = false,
	ContextShopLock30Dev = false,
	ContextDoorSmash = false,
	ContextDoorSmashDev = false,
	ContextWindowSmash = false,
	ContextWindowSmashDev = false,
	ContextQuickGrab = false,
	ContextQuickGrabDev = false,
	-- L-999 (Clément et Cantin, 22/12) : objet ramené d'un magasin PNJ (remote ItemSecured, from = "Store"), le bandeau
	-- UI_Escape.SecuredBanner tombe du haut 2 s à la place de Card, Banner, Veil et SecuredFx (UiFeelController,
	-- Escape/SecuredBanner). Lu à chaque arrivée. Un objet volé à un joueur garde la carte. false = la carte, comme avant.
	SecuredBanner = true,
	SecuredBannerDev = true,
	-- L-999 (Clément et Cantin, 22/12) : achat Robux d'un pack d'argent donné par le serveur, la carte UI_Obtained montre le
	-- montant à la place du message (MonetizationService.CashPackShown, remote PurchaseShown, PurchasedCardController). Lu par le
	-- serveur à chaque don. false = le message, comme avant. Écran d'achat : DEV seul jusqu'au test joué (Cantin, 22/12).
	PurchasedCard = false,
	PurchasedCardDev = true,
	-- L-1001 (accord de Cantin, 22/12) : l'écran Upgrades (UI_Upgrades) suit la planche de Clément : noms en capitales
	-- (« DOOR HP », « LOCK TIME »), prix sans « $ », textes courts de Luck Pick, lignes d'ATTACK et de MONEY à la couleur
	-- de ses lignes d'exemple (UpgradesListController, lu à chaque construction des lignes et à chaque rafraîchissement).
	-- Cet écran seulement ; prix, effets et achats inchangés. false = comme avant, exactement.
	UpgradesBoardLook = true,
	UpgradesBoardLookDev = true,
	-- Roi de la colline (Cantin 21/12) : événement live, un drapeau dans le couloir, celui qui y tient seul le plus longtemps gagne
	-- un objet (HillService, HillController, Config/Hill ; format HillKing de Config/LiveEvents, lancé au panel admin). DEV
	-- seul depuis le 23/12 ; zone provisoire du code tant que celle (tag HillZone) de Clément manque. Lu au démarrage : pris au prochain serveur.
	-- false = ni format, ni service, comme avant.
	HillEvent = false,
	HillEventDev = true,
	-- Cantin 18/12 (« dans les prochaines zones […] caméras, éventuellement lasers […] des pièges ») : pièges des magasins PNJ des
	-- zones 7 à 12, serveur (StoreHazardService) et image (StoreHazardController) ; réglages et répartition :
	-- Config/StoreHazards. Lu à chaque contrôle. Éteint partout : attend les zones et les pièces de Clément (dossier
	-- `Hazards` d'un magasin). Demande StoreStealth et GuardAlert. false = comme avant, exactement ; zones 1 à 6 jamais touchées.
	StoreHazards = false,
	StoreHazardsDev = false,
	-- L-1003 (Clément, écran validé ; accord de Cantin 22/12) : quand le tuto offre son objet, l'écran UI_TutoReward (OK, ou 8 s) à la
	-- place du message en ligne de TutorialGiftMessage, qui doit être allumé (TutorialV4Controller, Controllers/UI/TutoReward,
	-- Config/Tutorial.V5.Reward). Lu à chaque passe du tuto. Écran absent : le message en ligne. Première minute du joueur :
	-- DEV seul jusqu'au test joué. false = le message en ligne, exactement.
	TutoRewardScreen = false,
	TutoRewardScreenDev = true,
	-- L-1002 (Cantin, 22/12) : après un vol réussi entre joueurs, la victime peut acheter en Robux une copie exacte de l'objet
	-- (RevengeService ; Config/Monetization.Revenge). Valeur fixée au démarrage du serveur (ce fichier, ou la clé Configs
	-- Feature_Revenge) : un changement ne vaut que pour les serveurs suivants. false = rien, comme avant (un reçu payé reste
	-- livré). Achat : éteint en PROD jusqu'à son test par Cantin. Produits pas créés : au DEV, UI_Revenge se voit (Cantin 23/12)
	-- avec son vrai prix, « COMING SOON », rien ne se vend (TheftScreensController, Shared/TheftScreens).
	Revenge = false,
	RevengeDev = true,
	-- L-1002 : le voleur reçoit qui il a volé (remote StealWin, RevengeService), pour l'écran UI_StealWin, qui prend la place de
	-- la carte ITEM SECURED d'un vol entre joueurs (TheftScreensController). Lu au vol côté serveur, au démarrage côté client.
	-- false = la carte, comme avant.
	StealWin = false,
	StealWinDev = true,
	-- Cantin (21/12, réserve) : vitre à casser sur les objets exposés qui rapportent le plus, achetée dans Upgrades (DisplayGlass). Lu
	-- par DisplayGlassService, DisplayGlassController et Config/SkillTree (au chargement). V0 : Config/DisplayGlass.
	-- false = ni vitre, ni amélioration en vente, comme avant.
	DisplayGlass = false,
	DisplayGlassDev = false,
	-- Cantin 21/12 (« les joueurs qui ont un gros objet, sur le serveur et sur tous les serveurs ») : TopItemsService relève le
	-- meilleur objet exposé de chacun, publie deux listes en attributs du Workspace et range un entier par joueur dans un
	-- OrderedDataStore (Config/TopItems) ; TopItemsController remplit UI_TopItems. Écran de Clément pas encore livré : coupé
	-- partout. Lu au démarrage : pris au prochain serveur. false = aucun store ouvert, aucun attribut, rien de branché.
	TopItems = false,
	TopItemsDev = false,
	-- Cantin 21/12 (« onglet Mises à jour, anciennes comprises ») : UpdateLogController remplit UI_UpdateLog avec
	-- Config/UpdateLog. Écran de Clément pas encore livré : coupé partout. Lu au démarrage. false = rien de branché.
	UpdateLogTab = false,
	UpdateLogTabDev = false,
	-- Lot defenses (22/12, « on peut commencer à faire les défenses » ; TrapService, Config/Traps.SlotLayoutThief) : les pièges de
	-- boutique ne prennent qu'un voleur chargé d'un objet de cette boutique, une fois par vol, jamais juste après un autre arrêt ;
	-- colle, banane, portique, arrêt de 1 à 1,5 s, rien d'autre. À allumer toujours avec Traps (TrapsDev en DEV) : Traps seul
	-- arrête aussi les visiteurs. DEV seulement (Cantin 22/12) jusqu'à ce qu'il l'ait joué ; agents-rapport/defenses-2212.md.
	-- Lu au démarrage et à chaque contrôle. false = comme avant, exactement.
	-- Éteint au DEV avec Traps (Cantin 25/12).
	TrapsThiefOnly = false,
	TrapsThiefOnlyDev = false,
	-- Mobile (Cantin 22/12, lot perf-client ; rendu identique). false = exactement comme avant.
	-- Recherches dans toute la map (démarrage du client ; VISUAL EFFECTS ou OTHERS' AURAS passés sur OFF) faites par le moteur
	-- (QueryDescendants) au lieu d'un parcours en Luau : HubController, ExclusiveShowcaseController, CosmeticController.
	ClientScanQuery = true,
	ClientScanQueryDev = true,
	-- Calculs refaits plusieurs fois par seconde pour la même réponse : antivol de l'objet tenu (DisplayController), chances de
	-- la caisse du hub quand elle est trop loin pour être lue (ExclusiveShowcaseController), porteur de chaque effet de trail
	-- (CosmeticController).
	ClientRepeatLite = true,
	ClientRepeatLiteDev = true,
	-- Audit des écrans B1 (22/12) : traverser la zone du noob (InviteZone) un objet porté ou pendant le tuto n'ouvre plus la
	-- fenêtre d'invitation de Roblox (HubController.inviteBlocked, lu à chaque entrée). false = comme avant.
	HubInviteGuard = true,
	HubInviteGuardDev = true,
	-- Audit argent A5 (22/12) : ×2 des gains hors ligne, fenêtre d'achat ouverte plus de 60 s : CLAIM attend la fin de l'achat
	-- puis le reçu, 180 s au plus (OfflineController, lu à chaque clic). Achat Robux : DEV seul jusqu'à l'essai de Cantin (C2).
	-- false = comme avant.
	OfflineDoubleFix = false,
	OfflineDoubleFixDev = true,
	-- L-1004 (Clément, validé sur film ; Cantin 22/12 : « Oui, au DEV ») : arrivée dans le jeu. À chaque visite (Clément 26/12), l'avatar du joueur
	-- casse l'écran de chargement à 90 % (ReplicatedFirst/First/LoadingBreak, Root/Shards de Clément, animation LoadingBreak),
	-- puis demi-tour de caméra ; avatar pas prêt, le demi-tour seul. ArrivalService tient « déjà vue » dans le profil. Lu à
	-- l'arrivée du joueur ; demande LoadingReal. Première minute du joueur : DEV seul jusqu'au test joué.
	-- false = l'écran de chargement d'aujourd'hui, à l'identique, et aucun champ de profil écrit.
	LoadingBreak = false,
	LoadingBreakDev = true,
	-- 22/12 (lot correctifs-vol, corrections de bugs) : quatre défauts du trajet d'un objet volé. Rayon d'événement (camion,
	-- fourgon, Fortune Tower) : à son heure, une ouverture commencée va au bout et l'objet se prend, plus d'ouverture neuve
	-- (StoreHeistService._EndEventStore). Capture : l'objet repris par le vigile ne se range plus chez le joueur projeté en
	-- zone safe (UnboxService). Magasin quitté librement (StoreReentryFree) : plus de coups muets sur la vitrine suivante
	-- (Heist/HeistStores). Portage planté à mi-chemin : un seul exemplaire (StoreHeistService.UndoCarry). Lu à chaque appel.
	-- false = comme avant, exactement.
	HeistFixes2212 = true,
	HeistFixes2212Dev = true,
	-- L-186 (Cantin 22/12) : la pluie d'objets tombe dans toutes les zones : une zone sans pièce « Street » prend le sol entre ses
	-- magasins (ItemRainService, Config/ItemRain) ; sans aucun sol libre, l'événement est refusé au lancement avec sa raison.
	-- Lu à chaque objet et à chaque lancement. false = comme avant (pièces « Street » seulement, annoncé même sans rue).
	ItemRainGround = true,
	ItemRainGroundDev = true,
	-- L-443 (Clément 27/11) : dans sa boutique, plus de contour sur les portes de boutique (vitre comprise), les comptoirs,
	-- stands et vendeurs du hub ; ils reviennent en sortant (OutlineController). Lu à chaque tri. false = comme avant.
	OutlineOwnShopOff = true,
	OutlineOwnShopOffDev = true,
	-- L-322 (b) (Clément 24/11) : arbres, buissons et fleurs du hub (tag WindSway, parties Sway_*) balancent au vent, près de la
	-- caméra seulement, jamais sur téléphone ni en qualité basse (WindSwayController). Coût sur appareil pas encore vu en jeu :
	-- DEV seul. Lu au démarrage. false = rien ne bouge, comme avant.
	WindSway = false,
	WindSwayDev = true,
	-- Lot petits-ecrans du 22/12 (demandes de Clément jamais finies) : L-801 (Upgrades : prix jamais grisé, le serveur prévient),
	-- L-930 (Index : hauteur de défilement calculée), L-337 (caisse exclusive : rayons sans saut), L-456 point 3 (bulle : le dégradé
	-- de Shine tourne), L-607 (pas de contour sur le présentoir 08 à l'achat de l'étage), L-489 point 1 (TitleShadow du fourgon),
	-- L-927 (GIVE : noms entiers), L-350 c (WinGlow clignote), L-898 (objet volé en 3D). Lu à chaque usage. false = comme avant.
	SmallScreens2212 = true,
	SmallScreens2212Dev = true,
	-- L-456 point 2 : la copie de BB_TrainBubble prend la taille de Config/Bubbles (disque de 11,8 % de la hauteur de l'écran,
	-- 48 px au moins) au lieu des 150 px du modèle. Sur téléphone la bulle devient PLUS PETITE (disque de 100 à 48 px), plus grande
	-- sur PC : éteint partout, Cantin garde la taille du modèle (22/12). Lu à chaque bulle. false = la taille du modèle.
	BubbleScreenSize = false,
	BubbleScreenSizeDev = false,
	-- Audit de sécurité du 22/12 (points S1, S2 et S5 ; AntiCheatService, Config/AntiCheat) : un déplacement fait par le serveur
	-- n'excuse plus que sa propre distance dans le trajet d'un objet volé (magasin PNJ ou joueur) ; pendant un Allow, seules les
	-- positions atteignables depuis le départ ou l'arrivée comptent ; une position qui n'est pas un nombre fini est ignorée et ne
	-- fait plus taire le contrôle. Lu à chaque contrôle. false = comme avant, exactement. Un objet porté peut être rendu en cas
	-- d'erreur : DEV seul jusqu'à l'essai de Cantin (22/12).
	AntiCheat2212 = false,
	AntiCheat2212Dev = true,
	-- 22/12 (lecture des écrans, défauts B2 à B4) : un écran fermé par son code pendant qu'un masque du HUD le cache (fenêtre,
	-- poursuite, ouverture) ne revient plus à la fin du masque : UI_HelpInvite, UI_Feedback, UI_StarterPack, UI_Poll,
	-- UI_TutorialFocus ; une offre cachée garde sa place dans la file (OfferGate.HideWhenClosed) ; le bouton SEND du feedback se
	-- rend sans réponse du serveur. Lu à chaque appel (Controllers/UI/HudMask.FixesOn). false = comme avant, exactement.
	ScreenFixes2212 = true,
	ScreenFixes2212Dev = true,
	-- L-1008 point 4 (b), accord de Cantin (22/12) : grande annonce (UI_Announce.BigAnnounce de Clément) : « <joueur> GOT », et
	-- son fond (RarityBack) à la couleur de la rareté de l'objet au lieu du doré (AnnounceController). Sans RarityBack (ancienne
	-- carte) : comme avant. false = comme avant.
	BigAnnounceRarity = true,
	BigAnnounceRarityDev = true,
	-- L-1013 (Clément 23/12) : annonce d'un colis Légendaire, Mythique ou Secret dans la carte UI_Announce.BoxCard (image,
	-- « LEGENDARY BOX », « ZONE 6 ») au lieu du bandeau (AnnounceController) ; même file, mêmes seuils et durées. Divin, carte
	-- ou image absente : le bandeau. false = comme avant.
	BoxAnnounceCard = true,
	BoxAnnounceCardDev = true,
	-- L-1005 (Clément ; Cantin 22/12 : « si c'est une disposition de Clément, oui ») : places et tailles du HUD selon l'appareil
	-- (UI/HudDevice, Config/Hud.PerDevice) : compteurs, DROP et « Night in » au doigt, barre d'objets au téléphone, marges télé
	-- sur console. Rien ne bouge avant la pose de Clément (tools/clement/hud_v2_pose_2026-12-22.luau). Lu quand l'écran est
	-- branché. false = comme avant.
	HudPerDevice = true,
	HudPerDeviceDev = true,
	-- L-1005 point 7 (Cantin 22/12) : la liste des joueurs de Roblox, qui s'ouvre en haut à droite, est cachée (HudController ;
	-- le jeu n'a pas de leaderstats ; menu de Roblox, invitation et signalement inchangés). Lu au démarrage. false = comme avant.
	HidePlayerList = true,
	HidePlayerListDev = true,
	-- L-1008 point 2 (Cantin 22/12) : les passants prennent les virages en arrondi, marchent à la vitesse de leur modèle (attributs
	-- WalkSpeed et WalkAnimSpeed), font un geste à l'arrêt (Pause_*), tournés vers la vitrine la plus proche ou saluant un joueur
	-- proche (PasserbyService, Config/Passerby.Life). Lu à chaque pas de la boucle. false = la balade d'avant, au pas près.
	PasserbyLife2212 = true,
	PasserbyLife2212Dev = true,
	-- 22/12 (lot perf-serveur ; Guard/Nav, GuardService) : mêmes décisions des vigiles, moins de travail serveur. Lus à chaque pas.
	-- GuardRayThrift : aucun rayon tiré deux fois pour la même ligne, liste d'exclusions réécrite seulement si elle change.
	-- GuardFarSweep : ronde sans aucun joueur à moins de 300 studs, passage droit déjà libre revérifié 2 fois par seconde (10 avant).
	-- GuardGaitThrift : Walk ou Run déjà jouée à la bonne vitesse, rien n'est renvoyé (retour à pied : 10 fois par seconde avant).
	-- false = comme avant, exactement.
	GuardRayThrift = true,
	GuardRayThriftDev = true,
	GuardFarSweep = true,
	GuardFarSweepDev = true,
	GuardGaitThrift = true,
	GuardGaitThriftDev = true,
	-- L-1007 (Clément 22/12, accord de Cantin) : objet convoité : chaque objet compte les vols réussis entre joueurs, un par voleur
	-- et par jour (CovetedService, Config/Coveted) ; nombre et palier (3, 5, 10) en attributs du modèle, effet FX_Coveted_<n> de Clément
	-- (CovetedFxController). Sauvegardes : DEV seul jusqu'au test joué. Lu à chaque vol. false = comme avant, champs existants gardés.
	CovetedItems = false,
	CovetedItemsDev = true,
	-- L-953 (Clément 18/12) : la musique de braquage (MUS_Heist) tient chez l'ouvreur pendant l'ouverture d'un colis, crochetage
	-- compris, et ne repart pas du début à la fuite (MusicController.OpeningHeist, RevealController). Lu au début de chaque scène.
	-- false = le fond revient pendant l'ouverture, comme avant.
	OpeningHeistMusic = true,
	OpeningHeistMusicDev = true,
	-- L-532, L-464 point 4 (Clément) : la réussite d'un achat ou d'une récompense (saut du bouton, son) se joue à la réponse du
	-- serveur ; au clic, le seul son de clic ; annulé ou refusé, rien (Config/UiMotion.SuccessOnConfirm, Motion.SuccessMode,
	-- UiFeelController). Lu à chaque clic. Ni prix, ni achat, ni reçu ne changent. false = réussite au clic, comme avant.
	SuccessOnConfirm = true,
	SuccessOnConfirmDev = true,
	-- L-404 (Clément 25/11, L-430) : la barre du bas se cache aussi sous la fenêtre Display (Config/UiMotion.HudHide.Keep). Demande
	-- InventoryScreen (le bouton de la barre n'ouvre plus Display). Lu au chargement. false = la barre reste, comme avant.
	DisplayHidesHotbar = true,
	DisplayHidesHotbarDev = true,
	-- L-432 (Clément 26/11) : tic doux quand la liste des réglages défile (SettingsController, Config/UiMotion.ScrollTick). Lu à
	-- chaque tic. false = aucun son, comme avant.
	SettingsScrollTick = true,
	SettingsScrollTickDev = true,
	-- Lot dix-minutes (22/12, docs dans agents-rapport/dix-minutes-2212.md ; valeurs et textes : Config/Tutorial.After et Fixes) :
	-- trois interrupteurs séparés, pour comparer leurs effets. Première minute du joueur : DEV seul jusqu'au test joué.
	-- 1. Après le tuto, une seule consigne et sa flèche : reprendre et exposer l'objet offert (aussi pendant le second vol),
	-- gains hors ligne et cadeau du lendemain dits une fois, puis le tapis et l'arche de la zone 2. Seulement un joueur qui
	-- finit le tuto allumé (Tutorial.Gifts.AfterGuide). TutorialService, TutorialV4Controller, TreadmillGoalController. Relu à
	-- chaque contrôle. false = rien après le tuto, comme avant.
	-- DEV éteint le 24/12 après son essai (Cantin : ne plus conseiller la zone 2, « tu leur laisses faire leur vie »).
	TutoAfterGuide = false,
	TutoAfterGuideDev = false,
	-- 2. Corrections du tuto : alerte avant la nuit (la consigne ne change qu'à Fixes.NightSoon s de la nuit), magasin sans
	-- colis jamais visé, « UNLOCKS IN 3 MIN » écrit sans SubLabel, argent et Speed visibles pendant le second vol, second vol
	-- de Fixes.SecondSteal s au plus. Relu à chaque contrôle. false = comme avant, exactement.
	TutoFixes2212 = false,
	TutoFixes2212Dev = true,
	-- 3. Mesures : l'objet offert repris puis exposé (TutoAction GiftTaken et GiftDisplayed ; entonnoir TutoGift, étapes Taken
	-- et Displayed si Config/Funnels les a). Rien ne change pour le joueur. false = pas de ces deux mesures.
	TutoGiftMeasures = true,
	TutoGiftMeasuresDev = true,
	-- 4. Cantin 22/12 au soir : le Starter Pack ne s'ouvre seul qu'une fois le Hoverboard du tuto exposé (acquis ensuite), en plus
	-- des conditions d'avant ; qui ne l'a pas ou plus : la règle d'avant. MonetizationService.StarterAuto. La carte de la boutique
	-- Robux ne change pas. Relu à chaque seconde. false = comme avant, exactement.
	StarterPackAfterGift = false,
	StarterPackAfterGiftDev = true,
	-- Zones 8 à 12 (Cantin 22/12 ; notes 2026-12-21_plan_zones_7_a_12.md et 2026-12-22_calage_zones_7_a_12.md) : Animalerie,
	-- Viking, Égypte, Chevalier, Atlantide, prêtes comme Zone7 : 12 objets, chances, Speed du panneau, niveau de tapis, trail,
	-- récompense d'Index. Lus au chargement par Config/Rarities (prochain serveur) ; une zone ne s'ouvre que si la précédente
	-- est ouverte. Éteinte : le jeu d'avant, exactement. À allumer une par une, quand la map et les modèles sont livrés. Zone 8 au
	-- DEV depuis le 23/12 (Cantin : « tu allumes tout en dev » ; objets de Clément posés, L-1026) ; zones 9 à 11 aussi (L-1028),
	-- sans attendre tous leurs objets : seuls ceux qui ont leur modèle se tirent (Config/NewZoneItems). Zone 12 au DEV le 24/12
	-- (L-1028, Clément : « même s'il manque des objets ») : 3 objets sur 12, donc que du Légendaire et du Mythique.
	Zone8 = false,
	Zone8Dev = true, -- …Dev : jeu DEV (et TEST, LAB) seulement
	Zone9 = false,
	Zone9Dev = true,
	Zone10 = false,
	Zone10Dev = true,
	Zone11 = false,
	Zone11Dev = true,
	Zone12 = false,
	Zone12Dev = true,
	-- Chasse aux bugs du 22/12 (A6, A7, A8, receleur, cadeaux), lu à chaque usage : fin de semaine écrite puis lue une fois pour
	-- toutes (WeeklyLeaderboardService) ; récompense de semaine « rien donné » gardée, erreur dite au joueur ; quêtes et temps de
	-- jeu pas relancés par une horloge en retard (QuestService, RewardService) ; « tout vendre » du receleur : mêmes objets que
	-- l'offre (PawnShopService) ; erreur de livraison d'un cadeau sans blocage (GiftService). Argent et sauvegardes : PROD après
	-- l'essai de Cantin. false = comme avant.
	MoneyFixes2212 = false,
	MoneyFixes2212Dev = true,
	-- Décors animés de Clément (23/12, note petit_dragon.md) : un Model ENV_* de la map avec AnimationController et
	-- Animations/Boucle joue sa boucle chez le joueur à 250 studs ou moins, et ses effets au marqueur Souffle
	-- (ZoneMapService pose le tag DecorLoop au démarrage, DecorLoopController joue). Visuel seul. false = décors immobiles.
	DecorLoops = true,
	DecorLoopsDev = true,
	-- L-1016 (Clément 23/12), barre de zone v8 (TreadmillGoalController ; BB_TreadmillGoal qui a Panel.Current) : vitesse actuelle,
	-- tête du joueur qui avance, monument de la zone visée, « OPEN! » à l'arrivée, échelle 1,57 sur PC. Lu à chaque passage
	-- (0,25 s). Ancien modèle ou false = comme avant.
	NextZoneBarV8 = true,
	NextZoneBarV8Dev = true,
	-- L-1016 (Clément 23/12) : la barre de zone seulement sur le tapis ; ailleurs, seule l'arrivée dans une zone se montre. Change
	-- NextZoneAlways (L-977, barre partout), sans effet s'il est coupé. false = la barre reste hors du tapis, comme avant.
	-- 24/12 (Cantin : « tu enlèves le fait qu'ils conseillent d'aller en zone 2 ») : ne dépend plus de TutoAfterGuide.
	NextZoneOffMatHidden = true,
	NextZoneOffMatHiddenDev = true,
	-- L-1025 (Clément 23/12 : « tout ce qui grossit part du centre ») : Motion garde le centre fixe pendant une animation de
	-- taille. Lu à chaque animation (Hot). false = grossit depuis l'ancre de l'élément, comme avant.
	UiCenterScale = true,
	UiCenterScaleDev = true,
	-- Effet de coup propre à chaque arme sur les vitres (23/12, L-993, L-1016 ; ShatterController, WeaponFx/WeaponHitFx) : le
	-- modèle Assets/FX/FX_Hit_<ToolId> de Clément joué à l'impact, à la place des paillettes et du petit nuage communs (L-1016). Lu à chaque coup. Visuel seul.
	-- false = comme avant, exactement.
	WeaponHitFx = true,
	WeaponHitFxDev = true,
	-- Tapis de Clément du 23/12 (L-1016, notes/2026-12-23_valide_matin/effets_tapis.md) : treize modèles dans les niveaux qui
	-- gardaient le tapis d'avant (Config/Upgrades.TreadmillNewVariants ; MachineVariantService, image de UnlockBannerController)
	-- et leurs effets de course lus sur le modèle, Japan compris (TreadmillFxController). Visuel seulement : ni prix, ni Speed.
	-- Modèle pas livré : le tapis d'avant. Lu à chaque usage. false = comme avant.
	TreadmillNewModels = true,
	TreadmillNewModelsDev = true,
	-- Idée 1 du 22/12 (allumée au DEV seul par Cantin le 23/12) : à l'aube, une annonce désigne un magasin PNJ dont un ou deux colis sont
	-- garantis d'une rareté au-dessus du colis typique de sa zone, jusqu'à la nuit (FeaturedStoreService, Config/FeaturedStore).
	-- Lu à chaque aube. false = rien, comme avant.
	FeaturedStore = false,
	FeaturedStoreDev = true,
	-- Idée 8 du 22/12 (allumée au DEV seul par Cantin le 23/12) : compte à rebours de fête, puis feux d'artifice, pluie d'objets et un titre gardé
	-- par les joueurs présents à zéro (CountdownService, Config/Countdown ; format Countdown de Config/LiveEvents, titre de Config/Titles).
	-- Lancé au panneau admin ou aux heures de la clé Countdown_UnixTimes (Creator Hub > Configs). Lu au démarrage. Après la fête, le
	-- laisser allumé : éteint, le titre gagné n'est plus montré (le profil le garde). false = ni format, ni titre, ni service, comme avant.
	CelebrationCountdown = false,
	CelebrationCountdownDev = true,
	-- 23/12, idée 2 de agents/essaim-2212/idees.md (allumée au DEV seul par Cantin le 23/12 ; invisible sans l'écran UI_Quests) : quêtes du jour tirées parmi 16 selon le
	-- joueur et le serveur, un genre une seule fois par jour, bonus quand les 3 sont réclamées (Config/Quests.PlusList,
	-- QuestService). Lu à chaque tirage ; sans effet si MoneyFixes2212 est coupé. Argent et sauvegarde : PROD après un essai. false = le tirage parmi 6, sans bonus ; une
	-- quête en plus déjà tirée reste valable jusqu'à minuit UTC.
	QuestsPlus = false,
	QuestsPlusDev = true,
	-- Idée 3 du 22/12 (allumée au DEV seul par Cantin le 23/12) : prime sur le voleur en série (BountyService,
	-- Config/Bounty). À 5 vols réels d'affilée (demande StealStreak), son nom et sa prime sont annoncés ; celui qui le frappe
	-- pendant qu'il porte un objet, hors zone safe, la touche ; chaque vol de plus la fait monter. Une prime par couple de
	-- joueurs et par jour (champ facultatif BountyDay du profil). Argent : test joué avant la PROD. Lu au démarrage.
	-- false = aucun écouteur, rien d'écrit.
	ThiefBounty = false,
	ThiefBountyDev = true,
	-- L-1021 (Clément, oui de Cantin, 23/12) : un nouveau joueur a plus de chance sur les colis des rayons de magasin pendant ses 10
	-- premières minutes de jeu, une seule fois, sans rien à l'écran (NewPlayerLuckService, Config/NewPlayerLuck ; une source de plus
	-- dans la somme de LuckP3 : sans effet si LuckP3 est coupé). Lu à chaque ouverture et à l'arrivée d'un profil neuf. Première
	-- minute : PROD après un essai. false = rien, comme avant.
	NewPlayerLuck = false,
	NewPlayerLuckDev = true,
	-- L-1023 (Clément, oui de Cantin, 23/12) : une action pendant deux admin abuse à thème (EventActionsService, Config/EventActions).
	-- DISCO : une boule au-dessus de la rue lâche une caisse par joueur, par vagues ; METEOR SHOWER : des météores à casser à
	-- plusieurs, une caisse pour chacun de ceux qui les ont cassés. Une clé Configs n'agit qu'au prochain serveur. Argent
	-- (objets donnés) : PROD après un test joué. false = le décor et les boosts seulement, comme avant.
	EventActions = false,
	EventActionsDev = true,
	-- Cantin 23/12 (L-1024) : « Durant la nuit, maintenant, il n'y a plus de barrière et il n'y a plus de téléportation. » La rue
	-- reste ouverte la nuit, on y braque comme le jour ; aux deux passages (tombée de la nuit, aube), tous les magasins PNJ sont
	-- remis à neuf, rayons et vitrine, un magasin occupé dès qu'il se libère. Lu une fois au démarrage par NightCycleService
	-- (attribut NightStreetOpen du Workspace, lu par les autres) et par l'écran de chargement. Première partie et argent : PROD
	-- après un test joué. false = mur, retour à la boutique, rue vidée, un seul remplissage, exactement comme avant.
	NightStreetOpen = false,
	NightStreetOpenDev = true,
	-- L-981 (Clément 23/12) : sur une carte à paliers de la boutique Robux (×N Cash, ×N Speed…), l'icône Robux et le prix du palier
	-- sont centrés ensemble dans le bouton, 6 px libres au moins de chaque côté ; le bouton ne bouge pas (RobuxShopController,
	-- PriceFit). Visuel seulement, lu à chaque rafraîchissement. false = les places de la maquette, comme avant.
	RobuxPriceCenter = true,
	RobuxPriceCenterDev = true,
	-- L-1032 (Cantin 23/12 : « expliquer à quoi servent les armes et à quoi sert la speed ») : petite ligne sous la consigne du
	-- tuto v7 : SPEED HELPS YOU ESCAPE au tapis, BREAKS WINDOWS FASTER en allant à la boutique d'armes, en attendant les
	-- visuels de Clément. Aucune étape ni durée changée. Première minute : PROD après un essai. false = comme avant.
	TutoWhy = false,
	TutoWhyDev = true,
	-- L-1029 (Clément, oui de Cantin, 23/12) : le camion. TruckCutscene : à son arrivée, une scène de 4,6 s (la caméra court
	-- jusqu'à lui, il se renverse, ses portes montrent les caisses), passable d'un toucher, jamais pour un joueur occupé ;
	-- TruckEventService prévient 1 s avant de le poser et protège le spectateur le temps de la scène. TruckGuide : la fumée
	-- orange et l'icône qui le montrent ensuite. Indépendants ; réglages Config/TruckEvent.Cutscene, attributs Truck… du
	-- Workspace publiés si l'un des deux est allumé. PROD après l'essai de Cantin. false = le camion comme avant.
	TruckCutscene = false,
	TruckCutsceneDev = true,
	TruckGuide = false,
	TruckGuideDev = true,

	-- L-1030 (Clément, accord de Cantin, 23/12) : événements, boosts, camion et coffre dans UI_EventTop, une rangée en haut au centre
	-- (EventTopController, Config/EventTop), à la place des pastilles et de leur ruban (EventPillsController). Affichage seul. Écran absent ou
	-- incomplet : l'affichage d'avant. À true au feu vert de Cantin après un essai. false = exactement comme avant.
	EventTop = false,
	EventTopDev = true,

	-- Cantin 24/12 : « des UI qui apparaissent en haut se chevauchent » (item ramené et proposition d'achat). Le haut de l'écran ne
	-- montre jamais deux cartes l'une sur l'autre (Controllers/UI/TopSpace) : le bandeau d'achat attend, ITEM SECURED et les écrans
	-- de vol se mettent dessous. La carte des caisses rares (UI_Announce.BoxCard) passe du milieu au haut de l'écran. Affichage
	-- seul, partout. false = exactement comme avant.
	TopNoOverlap = true,

	-- L-1037 (Clément 24/12 : « ne pas mettre jump off treadmill, mettre la prochaine étape » ; accord de Cantin) : l'étape du tapis
	-- finie, la consigne suivante s'affiche tout de suite avec sa flèche ; plus aucun texte « JUMP », pendant le tuto (malgré
	-- TutoJumpHint) ni après (TutorialService). Tant que la consigne envoie ailleurs, avancer suffit pour descendre du tapis, le saut
	-- marche aussi (TutorialV4Controller.V7S.WalkOff, Config/Tutorial.WalkOff). Lu à chaque passe. Première minute : PROD après un
	-- essai. false = les textes « JUMP » et le saut seul, comme avant.
	-- DEV éteint le 24/12 au soir avec TreadmillMoveExit (Cantin : le tapis « exactement comme il était avant ») : sans l'un, pas l'autre.
	TutoNoJump = false,
	TutoNoJumpDev = false,
	-- Cantin (24/12) : un achat en argent du jeu refusé faute d'argent (armes, trails, améliorations, compétences, équipements)
	-- ouvre, après le message d'avant, la petite boutique UI_CashShop de Clément avec les seuls packs qui suffisent, et rien si aucun ne
	-- suffit (L-1039, Clément et Cantin 25/12 ; Controllers/UI/PackShop) ; sans cet écran, la boutique Robux sur les packs d'argent
	-- (Shared/CashShort.Refuse dans ShopService, SkillTreeService et GearService ; CashShortController). Lu à chaque refus.
	-- Achat Robux proposé : DEV seul jusqu'à l'essai de Cantin. false = le message seul, comme avant.
	CashShortOffer = false,
	CashShortOfferDev = true,
	-- L-977 point 7 (Clément 24/12, accord de Cantin) : l'offre de SpeedOfferOnCatch propose le palier suivant de l'échelle Speed, à son
	-- prix (rien → ×2, ×2 → ×4… ×64 ; ×64 possédé : rien), au lieu de toujours ×2 (HelpInviteController.SpeedPass, Config/HelpInvite).
	-- Achat Robux : PROD après l'essai de Cantin (C2). Lu à chaque capture. false = l'offre ×2, comme avant.
	SpeedOfferNextTier = false,
	SpeedOfferNextTierDev = true,
	-- L-977 point 7 (Clément et Cantin 25/12), avec SpeedOfferOnCatch : à la place du gamepass, la petite boutique UI_SpeedShop avec les
	-- seuls packs de Speed qui suffisent pour semer les vigiles de cette zone ; aucun ne suffit : le conseil d'inviter un ami
	-- (HelpInviteController, Controllers/UI/PackShop). Achat Robux : PROD après l'essai de Cantin. Lu à chaque capture. false, ou
	-- écran absent = l'offre du gamepass, comme avant.
	SpeedPackOffer = false,
	SpeedPackOfferDev = true,
	-- L-1023 (Clément 24/12, accord de Cantin) : le décor de DISCO et de METEOR SHOWER sur la map (Shared/EventDecor, EventDecorController,
	-- EventActionsService ; réglages Config/EventActions.Decor). Rien ne joue tant que ses modèles ne sont pas dans
	-- ReplicatedStorage/Assets/FX/Evenements. EventDiscoReflections : la soirée disco (boule au milieu de la rue de chaque joueur, ciel
	-- du soir, taches, rayons, lampes, façades ; la boule s'ouvre et lâche les caisses dans la rue où chacun se trouve ; la teinte qui
	-- défile de FX_Event_Disco est coupée). EventDiscoReflectionsPhone : pareil sur téléphone, à ses réglages téléphone ; coupé, le
	-- téléphone garde la boule et le ciel sans taches ni lampes. EventVolcano : le volcan derrière le lobby, son ciel, sa lave, ses
	-- fumées. EventMeteorDrops (avec EventVolcano) : les météores partent du cratère en arc et tombent dans les rues occupées, se
	-- fendent sous les coups et s'ouvrent. PROD après l'essai de Cantin et le regard de Clément. false = exactement comme avant.
	EventDiscoReflections = false,
	EventDiscoReflectionsDev = true,
	EventDiscoReflectionsPhone = false,
	EventDiscoReflectionsPhoneDev = true,
	EventVolcano = false,
	EventVolcanoDev = true,
	EventMeteorDrops = false,
	EventMeteorDropsDev = true,
	-- Cantin (24/12 : « quand on saute ou quand on bouge, ça va nous faire sortir complètement du tapis ») : sur le tapis, joystick,
	-- clavier, manette ou saut font descendre tout de suite, et le joueur se retrouve à côté, hors de la zone de montée, du côté où il
	-- pousse si la place est libre (TrainingController, TrainingService, Shared/TrainingZone, Training.Treadmill.MoveExit). Remplace le
	-- « seul un saut » de TreadmillLock (L-608), dont la zone reste. Lu à chaque contrôle, mêmes valeurs au serveur et au client.
	-- Première minute : PROD après l'essai de Cantin. false = exactement comme avant.
	-- DEV éteint le 24/12 au soir après son essai (Cantin : « c'est buggé, ça marche pas, tu remets exactement comme avant »).
	TreadmillMoveExit = false,
	TreadmillMoveExitDev = false,
	-- L-1038 (Clément 24/12) : quand il ne se passe rien dans la zone du joueur (ZoneLifeController, Shared/ZoneLife, Config/ZoneMoments).
	-- ZoneCalmMoments : un petit objet passe (un par zone, zone 4 pas encore validée). ZoneAmbience : la petite
	-- pluie calme du Château (zone 11), sa lumière par EventThemeController. Visuel seulement, chez chaque joueur ; modèle absent :
	-- rien. Commande « /moment » : DEV et Studio seulement. Lus au démarrage. PROD après l'accord de Clément et de Cantin.
	-- false = rien, comme avant.
	ZoneCalmMoments = false,
	ZoneCalmMomentsDev = true,
	ZoneAmbience = false,
	ZoneAmbienceDev = true,
	-- L-1040 (Cantin et Clément, 24/12) : l'attente de l'antivol se voit dans le tuto v7 (barre qui se remplit, cadenas, « UNLOCKED! »,
	-- sans coche), un mot en couleur dans la petite ligne, et les explications de la batte en grand (UI_Explain) à la place du petit
	-- message du bas. TutorialV4Controller et Controllers/UI/Explain, relu à chaque passe et à chaque message. Première minute du
	-- joueur : PROD après l'essai de Cantin (C2). Écrans d'avant : textes nus, message du bas. false = comme avant.
	TutoWaitBar = false,
	TutoWaitBarDev = true,
	-- Cantin 24/12 (« tu mets ça en place et on regarde ça en dev ») : trois propositions d'achat au moment où le joueur bloque. Jamais
	-- pendant le tuto, un portage, une poursuite, un braquage, une ouverture ou une cinématique ; aucune fenêtre d'achat Robux sans un
	-- clic sur une offre dont le prix est visible. PROD après l'essai de Cantin (C2). Lus à chaque fois. false = comme avant.
	-- SpeedOfferAllZones : l'offre de SpeedOfferOnCatch dans toutes les zones, pas seulement la 2 ; toujours une par partie
	-- (HelpInviteController). WeaponOfferOnFail : vitrine pas cassée à temps, force sous celle du panneau : l'arme suivante dans
	-- UI_NextPurchase. DisplayOfferOnFull : « All your displays are full! » : +1 présentoir en argent dans UI_NextPurchase ; tout
	-- acheté : la carte +4 Displays de la boutique Robux (les deux : Shared/MomentOffer, MomentOfferController).
	SpeedOfferAllZones = false,
	SpeedOfferAllZonesDev = true,
	WeaponOfferOnFail = false,
	WeaponOfferOnFailDev = true,
	DisplayOfferOnFull = false,
	DisplayOfferOnFullDev = true,
	-- L-1036 (Clément et Cantin, 24/12) : verrou posé avec des voleurs dedans, l'écran de duel de Clément (UI_LockDuel, 1,3 s)
	-- s'ouvre chez le propriétaire et chez eux ; aucun coup ne compte pendant l'écran pour ceux qui le voient, et les 15 s du
	-- piège commencent à sa fin (LockTrapService, PvPService, BatService, LockDuelController ; réglages Config/LockTrap.Duel).
	-- Lu à chaque piège. PROD après un essai à deux joueurs et le regard de Clément. false = le piège d'avant, chrono compris.
	LockDuelIntro = false,
	LockDuelIntroDev = true,
	-- L-1034 (Clément 24/12, accord de Cantin) : trois armes par zone de 7 à 12 (Config/Tools.ZoneWeapons, NeedsModel), chacune en
	-- vente dès que son modèle, ses trois coups et son attente sont dans la place, au prochain serveur, et seulement si sa zone est
	-- ouverte. Bearded Axe livrée : elle remplace Sail Axe, et qui avait Sail Axe la reçoit à la connexion (DataService.replaceWeapons ;
	-- Sail Axe reste dans la sauvegarde, sans effet). Lu au chargement. Argent et sauvegarde : PROD après un essai. false = les armes d'avant,
	-- aucune lecture de la place, aucune écriture de profil.
	ZoneWeapons3 = false,
	ZoneWeapons3Dev = true,
	-- L-1034 (24/12) : les animations d'arme du joueur (coups et attentes) se chargent à l'équipement (Shared/Anim/WeaponAnims), au lieu de
	-- toutes à chaque apparition : le contrat en compte plus que les 256 pistes qu'un Animator accepte, et au-delà d'autres ne se jouent
	-- plus (Grab…). Lu à chaque apparition. Rien ne change à l'écran. PROD : après l'essai de Cantin, et
	-- avant que les animations des armes 7 à 12 partent dans la place publique. false = tout le contrat chargé à l'apparition, comme avant.
	WeaponAnimsOnDemand = false,
	WeaponAnimsOnDemandDev = true,
	-- L-1035 (Clément ; décidé par Cantin le 24/12 : jusqu'à ×64, sans plafond, caisse exclusive comprise) : la Luck permanente par
	-- paliers ×2, ×4, ×8, ×16, ×32, ×64 (19, 49, 99, 199, 399, 799 R$), comme Cash et Speed : une seule carte, celle du palier suivant,
	-- puis MAX ; le plus haut palier possédé compte seul (Config/Monetization.LuckTiers, OpenLuck.PassFactorOf, ChanceDetails, ODDS). Il
	-- faut RobuxCatalogL950 et LuckModelV2. Lu au démarrage. Le jour où il passe à true, en PROD (Cantin, 25/12 : qui
	-- a payé la ×2 199 R$ reçoit la ×8) : le pass à 199 R$ devient LuckTier8 (son Id, ×8 Luck, 99 R$), et on crée une ×2 neuve à 19 R$
	-- (nouvel Id de DoubleLuck) et les paliers 4, 16, 32, 64. Jamais baisser le prix de l'ancien pass en le laissant à DoubleLuck. Achat Robux : PROD après l'essai de Cantin. false = la ×2 Luck à 199 R$ seule, comme avant ; un palier
	-- déjà payé garde son effet (PaidEffectKept).
	LuckLadder = false,
	LuckLadderDev = true,
	-- L-1043 et L-1024 point 1 (Clément et Cantin, 24/12) : la nuit, rue ouverte (NightStreetOpen), l'alarme d'une boutique tombe en
	-- panne (deux dès 5 joueurs) : pas de verrou gratuit jusqu'à l'aube. Rien ne lui manque à l'aube : une nuit gagnée,
	-- titre NIGHT SURVIVOR à la première (NightQuestService, NightQuestController, Config/NightQuests, Config/Titles). Lu au
	-- démarrage du serveur. Sauvegarde et objets perdus : PROD après l'essai de Cantin (C2). false = la nuit d'avant, verrou compris.
	NightQuests = false,
	NightQuestsDev = true,
	-- L-1045 (Clément 24/12, docs/claude/notes/2026-12-24_run_zone_fourgon_code.md) : tout en haut de l'écran, un seul bandeau à la
	-- fois (UI/TopSpace.Banner) : RUN!, annonce d'un admin, entrée de zone, fourgon, barre vers la zone suivante ; la rangée des
	-- événements se cache pour les trois premiers. Entrée de zone à la place de Clément, avec l'emblème et la couleur de la zone
	-- (attributs Icon_Zone<n> et Back_Zone<n>) ; RUN! part en fondu ; annonce d'un admin : une ligne, « Alex: » ; grande annonce en
	-- capitales (L-1042). Lu au démarrage et à chaque affichage. Visuel seulement : PROD après l'accord de Clément et de Cantin, avec
	-- ses écrans posés. false = comme avant, exactement.
	TopBannerOrder = false,
	TopBannerOrderDev = true,
	-- L-1045 (Clément 24/12) : une carte WANTED barrée reste 1,2 s, descend en devenant transparente, puis les autres glissent à leur
	-- place et celles du « +N » arrivent (WantedController). Lu quand l'écran arrive. Visuel seulement. false = la carte disparaît d'un
	-- coup 2,5 s après la croix, comme avant.
	WantedFade = false,
	WantedFadeDev = true,
	-- L-982 (Clément 24/12) : la scène « home run » : le propriétaire a verrouillé et frappe à la batte le dernier intrus, qui s'envole
	-- (CutsceneService, CutsceneController). Chez les deux joueurs seulement, 8,5 et 10,5 s immobiles et protégés ; l'intrus finit dans
	-- sa boutique. Lu à chaque coup ; il faut LockTrapGame. Rien tant que Clément n'a pas posé ses modèles et animations. PROD : après
	-- l'essai de Cantin. false = le coup d'aujourd'hui, exactement.
	HomeRunScene = false,
	HomeRunSceneDev = true,
	-- L-982 (Clément 24/12) : la scène « police » : un policier attrape un joueur, cage, puis retour dans sa boutique (7,7 s), à la place
	-- de l'écran de capture et du renvoi. Lu à chaque capture ; mêmes conditions. false = l'arrestation d'aujourd'hui, exactement.
	PoliceScene = false,
	PoliceSceneDev = true,
	-- L-1044 (Clément 24/12 : « taper les joueurs quand on est dans notre magasin et qu'ils sont en train de taper notre vitre ») :
	-- resté dans sa boutique, le propriétaire frappe à la batte, à travers sa propre vitre (porte, façade, côtés, étage), le joueur
	-- qui la casse ou qui y est marqué ; elle ne prend rien, et le voleur part vers l'extérieur. Personne d'autre, aucune autre
	-- vitre, aucun mur (BatService.GlassPass, Services/PvP/OwnGlass). Lu à chaque coup. PROD après un essai à deux et l'accord de
	-- Cantin. false = la vitre bloque le coup, comme avant.
	HitThroughOwnGlass = false,
	HitThroughOwnGlassDev = true,
	-- L-980 (Clément 24/12, docs/claude/notes/2026-12-24_console_manette_tactile.md), avec GamepadSupport : UI_Feedback
	-- choisis à la manette et fermés par B (Config/Gamepad.Popups) ; la bulle d'une pastille de boost choisie à la manette s'ouvre ;
	-- aides des touches L1, R1 et B montrées à la manette seulement (Config/Gamepad.Hints, éléments facultatifs de Clément) ; sur console,
	-- UI_EventTop et UI_Announce jamais au-dessus de la marge télé. Lu à chaque usage, sauf la place d'UI_Announce (à son arrivée).
	-- false = comme avant ; souris et téléphone : jamais touchés.
	PadFixes2412 = false,
	PadFixes2412Dev = true,
	-- L-1042 point 10 (Clément 24/12) : onglets à deux états tous posés pareil (vue des chances : caisses, crochetage) : le texte de
	-- l'onglet choisi descend avec son bouton, de l'écart des « Rectangle 2 » de Pressed et Relief (UI/PressedState). Lu quand les
	-- onglets sont faits. Visuel seulement. false = ce texte ne bouge pas, comme avant.
	PressedTabText = false,
	PressedTabTextDev = true,
	-- L-1005 (Clément 24/12, docs/claude/notes/2026-12-24_barre_zone_code.md) : barre vers la zone suivante, version 2, avec le modèle
	-- BB_TreadmillGoal qui porte l'attribut Design = "v9" (sans lui, la barre d'avant). Sur le tapis, les « + » de Speed volent vers elle
	-- (5 par seconde au plus, même somme), elle monte à leur arrivée avec le compteur Speed, puis « ZONE n UNLOCKED! » ; couleurs de
	-- chaque zone ; « NEW ZONE: … » quand tout est ouvert (TreadmillGoalController, Controllers/UI/ZoneGoalFx, TreadmillRhythmController ;
	-- réglages Config/TreadmillFX.ZoneGoal). Il faut NextZoneTreadmillOnly, NextZoneAlways et NextZoneBarV8. Affichage seul, lu à chaque
	-- passage. PROD après l'essai de Cantin et l'accord de Clément. false = comme avant, exactement.
	ZoneGoalV9 = false,
	ZoneGoalV9Dev = true,
	-- L-1048 (Clément et Cantin, 24/12) : savoir ce qui bloque un nouveau joueur, ce qu'il abandonne et d'où il part : événements Blocked,
	-- GaveUp, Lost, EscMenu, LeaveSpot, SessionTech, FirstSession (TelemetryService/Telemetry/Friction, FrictionController ; réglages
	-- Config/Telemetry.Friction). Mesures seules : rien ne change en jeu, rien n'est écrit dans le profil. Lu à chaque envoi au serveur,
	-- au démarrage chez le joueur. PROD : oui de Cantin (25/12), avec la prochaine publication. false = les envois d'avant, exactement.
	FrictionMeasures = true,
	FrictionMeasuresDev = true,
	-- L-1050 points 1 et 5 (Clément 25/12) : boutique braquée, un seul affichage chez le propriétaire. L'alerte « YOUR SHOP IS BEING
	-- ROBBED! » porte les noms de tous les voleurs (ThiefName) ; tant qu'elle est là, ni cartes WANTED, ni ligne du verrou (« You
	-- have 3 s… »). Une carte WANTED n'est barrée que si son voleur a été frappé à la batte ; sorti sans coup, avec ou sans
	-- objet, il disparaît sans croix (WantedController, TheftAlertController). Affichage seul, lu à chaque fois. false = comme avant.
	RobbedOneDisplay = true,
	RobbedOneDisplayDev = true,
	-- L-1050 point 3 (Clément 25/12), avec HomeRunScene : la scène « home run » se joue là où le coup est donné, dans la boutique ou
	-- dehors, sans que le voleur traverse la vitre avant, et seulement pour le dernier voleur : plus aucun autre dedans, ni en fuite
	-- avec un objet ; le verrou n'est plus demandé (CutsceneService, Shared/Cutscene/Stage, Controllers/Cutscene/Scene). Lu à chaque
	-- coup. PROD : après l'essai de Cantin. false = la scène d'avant : boutique verrouillée, devant la vitre Pane_FL.
	HomeRunLastThief = false,
	HomeRunLastThiefDev = true,
	-- L-1050 point 4 (Clément 25/12) : la porte cassée d'une boutique ne se répare, ouvriers compris, qu'une fois plus aucun voleur
	-- dedans (WindowService.repairOnceEmpty) ; 60 s après l'heure prévue, elle se répare quand même, et qui est dedans sort par la vitre
	-- comme avant. Remplace la réparation à l'heure de ShopGlassRebuildWithInside. Lu à chaque casse. Éteint partout (Cantin 25/12 :
	-- « ouvrier, on laisse comme avant »). false = la réparation 30 s après la casse, même avec un voleur dedans.
	RepairWhenEmpty = false,
	RepairWhenEmptyDev = false,
	-- Cantin 25/12 (« un mode ultra performance où vraiment on réduit à fond […] pour vraiment les téléphones horribles ») : réglage
	-- ULTRA PERFORMANCE à côté de PERFORMANCE MODE, soit l'un, soit l'autre ; sauvegardé, éteint par défaut (SettingsController,
	-- SettingsService, UltraPerfController ; Config/Settings.Ultra). Visuel seulement, chez ce joueur. Il faut SettingsFix. Lu au
	-- démarrage, à chaque clic et à chaque sauvegarde. false = ni rangée, ni attribut, ni proposition : comme avant, exactement.
	UltraPerf = false, -- écrit un réglage dans la sauvegarde : PROD après l'essai de Cantin
	UltraPerfDev = true,
	-- 25/12 (Cantin : « quand on court hyper vite, on a le son comme si on l'avait tapé, sauf que ça le tape pas » ; Clément : « un temps
	-- de latence énorme » entre le clic et le coup de batte). Il faut BatServerRewind. Client (BatController) : souffle au clic, coup
	-- envoyé dès le clic si quelqu'un est à portée à l'écran (sinon à l'Impact), son de choc seulement si la touche est sûre ou
	-- confirmée, rien d'envoyé pour un coup vu manqué de peu. Serveur (BatService, BatRewind) : un coup refusé pour sa place est gardé
	-- 0,34 s au plus, le temps que la vraie place du frappeur arrive ; tolérance plafonnée (Config/Bat.SeenHit). Lu à chaque coup. Coups entre joueurs : PROD après l'essai de Cantin. false = comme avant, exactement.
	BatSeenHit = false,
	BatSeenHitDev = true,
	-- L-1050 (retours de Clément, partie dans le DEV du 25/12), points 6, 7, 8 et 9 : écrans. La carte PURCHASED pour tout achat Robux,
	-- plus seulement les packs d'argent (PurchasedCardController ; il faut aussi PurchasedCard, éteint en PROD) ; la liste d'Upgrades
	-- défile jusqu'à la dernière défense (UpgradesListController) ; celle des trails va jusqu'à la dernière carte (AuraShopController) ;
	-- la boutique Robux ne défile plus derrière le panneau ODDS (RobuxShop/ChanceView). Lu à chaque ouverture, à chaque achat ;
	-- la liste des trails, au branchement de l'écran. false = comme avant, exactement.
	Screens2512 = true,
	Screens2512Dev = true,
	-- L-1050 point 19 (Clément, 25/12 : les panneaux « cachent les façades » ; remplace la distance ×2 de StoreInfoFar, 14/12) :
	-- BB_StoreInfo se montre seulement près de la vitrine (là où sa barre de PV se montre, Shatter.OnGlass.DistHide), juste au-dessus
	-- de cette barre, force ou vitesse qui manque en rouge ; vitrine cassée : rien. Pendant le tuto (TutorialStep > 0) : comme avant,
	-- de loin (StoreInfoController ; lu au démarrage et au début ou à la fin du tuto). false = comme avant, exactement.
	StoreInfoNear = true,
	StoreInfoNearDev = true,
	-- L-1050 points 11 et 12 (Clément 25/12) : DISCO, la boule va d'une rue à l'autre et lâche ses caisses au hasard, plus rarement loin ;
	-- METEOR SHOWER, un météore dans trois rues, ses PV suivent la force conseillée de sa zone (Config/EventActions.Zones,
	-- EventActionsService, EventDecorController). Même nombre de caisses, même contenu. Lu au début de chaque événement ; il faut
	-- EventActions. Donne des objets : PROD après l'essai de Cantin. false = les caisses et les météores où sont les joueurs, comme avant.
	EventZones = false,
	EventZonesDev = true,
	-- L-1050 points 10, 14 et 15 (Clément 25/12), pendant un événement : les pastilles de boost en bas à droite restent, sans ruban
	-- (EventPillsController) ; pendant l'entrée de zone, la rangée du haut se met dessous au lieu de se cacher (EventTopController) ;
	-- musique MUS_Event_<Id> de l'événement en fondu avec celle du fond (MusicController ; absente : le fond continue). Affichage et son
	-- seuls, lus à chaque usage. false = comme avant, exactement.
	EventDisplay = true,
	EventDisplayDev = true,
	-- L-1050 point 17 (Clément 25/12) : les nouveaux modèles de tapis (TreadmillNewModels) seulement après le dernier tapis de la PROD,
	-- Casino (niveau 22) : 23 à 25 ; plus aucun entre les niveaux 3 et 21 (Config/Upgrades). Ni prix, ni gain, ni niveau. Visuel seul, lu au
	-- chargement : pris au prochain serveur. false = les treize entre les anciens, un par niveau, comme avant.
	TreadmillNewLast = true,
	TreadmillNewLastDev = true,
	-- L-1050 points 1 et 5, note de Clément du 25/12 (« boutique braquée », écran accepté) : avec son nouvel écran UI_TheftAlert, reconnu
	-- à sa plaque Banner.TimerPlate, un seul bloc chez le propriétaire : le bandeau, le décompte du verrou dans la plaque, une petite
	-- carte UI_Wanted par voleur juste dessous (TheftAlertController, WantedController, LockTrapController). Il faut RobbedOneDisplay, et
	-- WantedList pour les cartes. Affichage seul, relu à chaque fois. false, ou écran sans TimerPlate = comme avant, exactement.
	RobbedCards = true,
	RobbedCardsDev = true,
	-- L-1052 (Clément 25/12) : UI_Revenge montre jusqu'à trois voleurs à la fois, un bouton par vol (TheftScreensController ; il faut
	-- Revenge et la bande Panel/Others). Lu au démarrage du client. Achats Robux : PROD après l'essai de Cantin. false, ou bande
	-- absente = une offre après l'autre, comme avant, exactement.
	RevengeList = false,
	RevengeListDev = true,
	-- L-1050 point 16 (Clément 25/12) : l'arrivée du coffre de la Fortune Tower, 2,95 s : il tombe du ciel, la porte s'ouvre, l'or déborde,
	-- elle claque ; la caméra du camion y emmène qui est libre (Truck/CoffreArrivee, Truck/Scene, FortuneTowerService). Pendant ce temps, sa
	-- porte ne prend aucun coup et ceux qui regardent sont protégés. Ni butin, ni PV, ni durée. Lu à chaque coffre. false = il apparaît
	-- posé, sans caméra, comme avant.
	VaultCutscene = false,
	VaultCutsceneDev = true,
	-- L-1050 point 3 (Clément 25/12, film court accepté et lancé par Cantin), avec HomeRunScene et HomeRunLastThief : le home run dure
	-- 4,75 s au lieu de 8,5 (7,85 s chez l'éjecté) et part au clic : le coup touche 0,17 s après, à la vraie place des deux joueurs, sans
	-- jamais les déplacer ; il part tout droit, par l'ouverture ou la vitre la plus proche, sinon à travers le mur (Shared/Cutscene/Plan,
	-- CutsceneService, Controllers/Cutscene). Lu à chaque coup. PROD : après l'essai de Cantin. false = le film long, exactement.
	HomeRunShort = false,
	HomeRunShortDev = true,
	-- L-1051 (Clément 25/12) : une prise commencée avant que le propriétaire verrouille va au bout, le voleur part avec l'objet
	-- (enfermé par le mini-jeu du verrou, il peut encore en commencer une, comme avant). Plusieurs voleurs sur le même objet : il va
	-- au premier qui a commencé et tient toujours, Quick Grab compris (PvPService, « Premier commencé, premier servi » ; PvPController
	-- et UnboxController : Quick Grab relâché). Lu à chaque prise. Vol entre joueurs : PROD après l'essai à deux de Cantin. false = le premier qui finit, comme avant, exactement.
	StealFirstCome = false,
	StealFirstComeDev = true,
	-- L-1053 (Clément 25/12, docs/claude/notes/2026-12-25_annonces_haut_ecran_v4.md ; accord de Cantin) : haut de l'écran, juste des
	-- lettres et une icône. Entrée de zone et annonces : l'ancienne monte, la nouvelle descend ; l'annonce d'un événement reste 6 s,
	-- puis son icône file en bas à droite avec le temps restant ; camion, fourgon et coffre s'annoncent aussi (ZoneBannerController,
	-- EventTopController, EventTop/Announce, EventPillsController, UI/TopMotion, UI/HudDevice ; Config/EventTop.V4). Chaque écran à
	-- part, et seulement s'il est neuf : UI_ZoneBanner avec Name_Zone<n> et ZoneName.Look, UI_EventTop avec Looks.<Id>.AnnounceTitle ;
	-- il faut aussi TopBannerOrder pour les zones et EventTop pour les événements. Lu à chaque passage d'arche, et à l'arrivée de
	-- UI_EventTop. Affichage seul. false, ou écran d'avant = exactement comme avant.
	TopAnnounceV4 = true,
	TopAnnounceV4Dev = true,
	-- L-1054 (Clément 25/12, accord de Cantin) : l'aura propre à un objet exposé (grimoire : pierres, pages et œil ; Graal : feu), si son
	-- modèle Assets/FX/AurasObjets/FX_AuraObjet_<ItemId> est dans la place ; elle remplace les étincelles du halo (ObjectAuraController,
	-- DisplayService ; réglages Config/ObjectAuras). Affichage seul. Lu toutes les 0,25 s, et à la pose de l'objet pour les
	-- étincelles. Aujourd'hui, deux objets de la zone 11, qui n'est pas ouverte en PROD. false = le halo seul, comme avant.
	ObjectAuras = true,
	ObjectAurasDev = true,
	-- L-1043, palier 3 des quêtes de nuit (Clément 24/12), avec NightQuests : 3 nuits gagnées, l'arme BAT BAT pour toujours, à équiper dans
	-- l'inventaire dès que son modèle TOOL_BatBat est dans la place ; même puissance que la meilleure arme du joueur, jamais vendue, jamais
	-- écrite dans la liste d'armes de la sauvegarde (Config/Tools.NightWeapon, ToolService, NightWeaponEyeController). Lu au chargement.
	-- Récompense et sauvegarde : PROD après l'essai de Cantin (C2). false = comme avant ; qui l'avait en main reprend sa meilleure arme.
	NightBatBat = false,
	NightBatBatDev = true,
	-- L-1055 (Clément 22/12, accord de Cantin 25/12) : panneau admin v16, ordinateur (UI_Admin_V16) et téléphone (UI_Admin_V16_Phone) :
	-- événements choisis à plusieurs, recherche d'un joueur, confirmation avant une annonce et avant « tous les serveurs »
	-- (Admin/PanelV16). Mêmes commandes et mêmes droits : le serveur ne change pas. Il faut aussi AdminPanelV5. Lu à chaque ouverture
	-- du panneau. false, ou écran de l'appareil absent ou incomplet (Contract/UI.AdminV16Needed) = le panneau d'aujourd'hui.
	AdminV16 = false,
	AdminV16Dev = true,
	-- L-1057 (Clément 25/12, « il nous faut absolument des sound design » ; accord de Cantin) : les moments muets jouent leur son dès que
	-- Clément l'a posé dans Assets/Sounds, sinon rien, sans avertissement (Shared/MomentSounds, noms dans la liaison) ; le coup de chaque
	-- arme lit Weapons/<Id>_Hit avant le son commun ; à l'arrivée en zone safe Heist_Escape seul, et attrapé Catch_Slam seul. Lu à chaque
	-- son. Affichage et son seulement. false = comme avant, exactement.
	MomentSounds = true,
	MomentSoundsDev = true,
	-- L-1043, palier 2 des quêtes de nuit (Clément 26/12, docs/claude/notes/2026-12-26_ailes_nuit.md), avec NightQuests :
	-- 2 nuits gagnées, les ailes de chauve-souris au dos, portées d'office et vues de tous, dès que le modèle Assets/FX/FX_AilesNuit est
	-- dans la place ; accessoires de dos cachés tant qu'elles y sont (Config/NightQuests.Wings, NightWingsController). Affichage seul, chez
	-- chaque joueur : ni sauvegarde, ni serveur. Lu au chargement. Récompense : PROD après l'essai de Cantin. false = pas d'ailes, et la
	-- 2e nuit ne promet rien, comme avant.
	NightWings = false,
	NightWingsDev = true,
	-- Nouveau coup de batte (Clément 26/12, liaison « nouveau coup de batte validé ») : à l'arrêt, le joueur frappe avec tout le corps
	-- (SwingBat_Full, dès qu'elle est posée dans Assets/Animations/Player) ; en mouvement, SwingBat, haut du corps ; s'il se met à
	-- marcher pendant le coup, SwingBat finit le geste (BatController, Shared/Anim/BodyHits). Lu à chaque coup. Affichage seul : même
	-- heure du coup, même portée, même recharge. false = SwingBat toujours, comme avant.
	BatFullSwing = true,
	BatFullSwingDev = true,
	-- L-981 (Clément 26/12, docs/claude/notes/2026-12-26_dome_bouclier.md), avec BaseShield : le dôme de Clément (Assets/FX/FX_Shield_1 à
	-- _3) autour d'une boutique tant que son bouclier dure, chez tous les joueurs, à la couleur de sa durée ; ses tuiles montent quand il
	-- s'allume et tombent quand il finit (BaseShieldDomeController, Config/BaseShield.Dome). Affichage seul : ni protection, ni collision, ni
	-- clic. Lu toutes les 0,25 s. false, ou modèle absent de la place = pas de dôme, comme avant.
	BaseShieldDome = true,
	BaseShieldDomeDev = true,
	-- Hoverboard de la fin du tuto (Clément 26/12, docs/claude/notes/2026-12-26_hoverboard_fin_tuto.md), avec TutoHoverboardEnd et
	-- TutoRewardScreen : l'écran dit que c'est une récompense et quand elle s'ouvre, aussi au retour d'un joueur parti pendant le second
	-- vol ; l'objet se pose après sa fermeture (9 s au lieu de 3) ; puis une case en bas à droite avec son temps, « Your reward »
	-- au-dessus de l'objet, et une annonce au déblocage (Config/Tutorial.V5.Gift, TutorialService, UI/TutoReward, EventTop/Gift ; case et
	-- annonce : il faut aussi TopAnnounceV4 et UI_EventTop.Looks.Gift_<ItemId>). Le don ne change pas. Lu au chargement : pris au prochain
	-- serveur. Première minute : PROD après l'essai de Cantin. false = comme avant, exactement.
	TutoGiftShown = false,
	TutoGiftShownDev = true,
	-- L-1063 (Clément 26/12, accord de Cantin le 26/12) : le 2e jour du calendrier donne l'objet Z3_SushiNinja (Config/Rewards.DailyDay2Item) à
	-- la place du colis de la zone 3 : même don et même case que le Dragon Egg du 7e jour ; inventaire plein, refusé sans rien noter, il
	-- reste à réclamer. L'annonce du premier jour devient « Tomorrow: Ninja Sushi (…/s)! ». À allumer en PROD avec TutoHoverboardEnd : la fin
	-- du tuto d'avant donne un objet plus fort. Lu au chargement de Config/Rewards. Argent : PROD après l'essai de Cantin (C2). false = comme avant.
	DailyDay2Item = false,
	DailyDay2ItemDev = true,
	-- L-1064 (Clément 26/12) : l'Index v20 (écran UI_Index_v20, ou renommé UI_Index, reconnu à son attribut UiLot), une zone par page, fonds en
	-- images, noms coupés et icônes cadrées (Config/IndexVisual, Controllers/UI/IndexV20). Mêmes données et même demande au serveur que
	-- l'Index d'avant. Coupé ou écran absent : l'Index d'avant. Ne pas renommer l'écran dans une place où il est coupé : l'Index d'avant
	-- l'ouvrirait sans ses fonds ni ses places. Lu en direct (Shared/LiveFeatures) au prochain écran branché.
	IndexV20 = false,
	IndexV20Dev = true,
	-- L-580 (film validé par Clément le 26/12, docs/claude/notes/2026-12-26_coup_de_batte.md ; Config/Bat.ImpactFeel) : dans la rue, un coup
	-- de batte qui touche plie la cible sur la batte (arrêt de 0,12 s chez les deux), puis elle s'envole avec BatLaunchShort au lieu du
	-- ragdoll ; secousse chez le frappeur. Tous les coups de batte : départ plus franc et traînée SwingTrail. Même vitesse d'envol, même
	-- étourdissement, même objet lâché. Il faut BatFreePvP ; l'arrêt de 0,12 s et la pose d'avance chez le frappeur demandent aussi
	-- BatSeenHit et BatServerRewind. Lu à chaque coup ; allumé en cours de partie, une cible déjà là garde le ragdoll jusqu'à sa prochaine
	-- apparition. false = comme avant, exactement.
	BatImpactFeel = false,
	BatImpactFeelDev = true,
	-- Cantin 26/12 (« quand on se fait braquer, il faut que ça soit prioritaire ») : l'alerte de vol passe devant le reste du haut de
	-- l'écran. Un casseur qui s'éloigne aussitôt : l'alerte et sa sirène restent PvP.AlertMinTime s depuis leur début (PvPService,
	-- alertStays ; frappé dehors, mort ou parti du jeu : fin tout de suite, comme avant). Les annonces attendent la fin de l'alerte, celle
	-- qui est à l'écran s'en va (UI/TopSlot, AnnounceController). Relu à chaque fois. Affichage seul : ni vol, ni porte, ni sauvegarde.
	-- false = l'alerte s'arrête dès que le casseur est à plus de ScoutDistance studs, et une annonce peut la couvrir, comme avant.
	RobberyAlertFirst = true,
	RobberyAlertFirstDev = true,
	-- L-1029 (Clément, 26/12 : « oui montre aussi ») : au départ du fourgon blindé, la caméra va le montrer, le suit, puis revient au
	-- joueur : la scène du camion, mêmes plans, mêmes durées, mêmes refus (vol, poursuite, ouverture, tuto), même protection. Le serveur
	-- prévient 1 s avant, le fourgon part donc 1 s plus tard. Réglages Config/ArmoredVan.Cutscene, attributs VanPosition et VanSpawnedAt
	-- du Workspace. Sans effet si ArmoredVan est coupé. Lu à chaque départ. false = le fourgon part comme avant, sans caméra.
	VanCutscene = true,
	VanCutsceneDev = true,
	-- Cantin 26/12 (« mets en place les achats dans le team test ») : dans Studio, place du DEV seulement (Play seul, à deux, essai
	-- d'équipe), un achat de la boutique Robux ne passe plus par la fenêtre de Roblox (qui ne donne rien en essai d'équipe) : le serveur
	-- le livre tout de suite, sans Robux, par le chemin du vrai reçu (MonetizationService.TestBuy). Gamepass : pour la séance. Le serveur
	-- vérifie Studio et la place : jamais en PROD, au TEST, au LAB ni dans le DEV publié, même allumé. false = la fenêtre de Roblox, comme
	-- avant.
	TeamTestPurchases = false,
	TeamTestPurchasesDev = true,
}

export type Features = typeof(Features)

local frozen = DeepFreeze(Features)

-- a442 (25/11, check-up a417 P5, décision C2 de Cantin) : dans un vrai jeu Roblox, la table vivante de Shared/LiveFeatures
-- (surcharges sans republier : ConfigService, commande d'admin ; voir son en-tête) ; ailleurs (bancs hors Studio, outils,
-- Edit) ou sans ce module : la table gelée du fichier, comme avant. Les lignes ci-dessus restent la valeur par défaut.
if type(game) == "userdata" then
	local module = script.Parent.Parent:FindFirstChild("LiveFeatures")
	if module ~= nil and module:IsA("ModuleScript") then
		local ok, wrapped = pcall(function(): any
			return (require(module :: any) :: any).Wrap(frozen, script)
		end)
		if ok and type(wrapped) == "table" then
			return wrapped :: Features
		end
		warn(`[Features] Shared/LiveFeatures en erreur, le fichier seul : {wrapped}`)
	end
end

return frozen
