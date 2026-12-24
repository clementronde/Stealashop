--!strict
-- StoreHeistService (DEV-015) : braquage des magasins PNJ, chrono HEIST (Balance.Heist.Duration, 10 s depuis le 2026-11-21), rideau, rayons et
-- tirage des colis (Partie 1, sections 5.3, 5.5, 5.6, 5.7, 5.11, 5.12, 7.3 et 9.4 ; question
-- « Vitrine PNJ partagée » de la section 15 ; règles des colis de Clément, liaison L-031 et L-033,
-- acceptées par Ironix le 2026-11-07).
--
-- Magasin PNJ = Model taggé `NPCStore` (attribut Zone), posé dans la map (Workspace, hors
-- _INBOX_CLEMENT, comme WindowService). Enfants lus, cherchés parmi les descendants (contrat
-- 10.4) : `ShelfSlot_01` à `_10` (Attachments ; leur attribut Tier n'est plus lu, L-033),
-- `Bounds` (volume intérieur), `Shutter` (rideau livré en position ouvert), `Window` (on sort
-- les joueurs devant elle).
--
-- Règles :
--   - Rayons : à chaque remplissage (démarrage, RefillAll à la tombée de la nuit), le
--     serveur pose un colis neuf sur chaque ShelfSlot du magasin. Vague 76 (Cantin et Clément, 19/11) : plus de
--     types de colis (Standard, Premium, Luxe) : la rareté de chaque colis est tirée dans celles de la zone
--     (ShelfBoxes.ZoneOdds) et donne son temps de prise (ShelfBoxes.GrabTime ; attribut BoxRarity du colis et de
--     l'objet sorti, lu par HeistController). Magasin à moins de 10 rayons (contrat
--     incomplet) : le Luxe est posé d'abord, puis les Premium, les Standard en trop manquent.
--     Les colis sont créés par le code dans un dossier `ShelfBoxes` du magasin (`ShelfBox_01`…,
--     numéro de l'emplacement, tag ShelfBox) : le modèle du magasin n'en contient pas. Aspect :
--     modèle `BOX_<Rareté>` de Clément (rareté de la caisse, tirée à la mise en rayon ; L-097 point 3)
--     s'il existe dans ReplicatedStorage/Assets (ou ServerStorage/Assets), sinon l'ancien `BOX_<Standard|Premium|Luxe>` de même temps de prise (vague 76), sinon
--     un bloc V0 (carton brun, carton bleu scellé, caisse en bois cerclée d'or, 7.3). Sur le rayon,
--     le colis n'est pas teint (BOX_<Rareté> est déjà à la couleur de sa rareté).
--     Vague 32 (règle de Cantin du 2026-11-13) : seule la rareté de la CAISSE
--     est tirée à la mise en rayon, comme la rareté ci-dessous (ZoneOdds, sinon Rarities.BoxOdds par
--     type) ; elle choisit BOX_<Rareté>, va dans l'attribut BoxRarity du colis et sur son BB_Box (rareté
--     seule). Le contenu (objet, rareté de l'objet, mutation, taille) n'est PAS tiré ici : il l'est à
--     l'ouverture (« Sortie », plus bas). (L'ancien tirage du contenu et de la mutation à la mise en
--     rayon, L-031, est parti avec Features.ShelfOpen, vague 53.)
--   - Étiquette : chaque colis du rayon porte BB_Box (CarryService.AttachBoxLabel : copie de
--     ReplicatedStorage/Assets/UI/BB_Box accrochée à son LabelPoint) : rareté de la caisse à sa couleur,
--     seule. ShelfBoxController (client) ne montre que celles des
--     colis en vue et ne garde que 25 contours.
--   - Casse (WindowService.OnBroken, vitrine d'un magasin PNJ) : le magasin ouvre pour
--     Balance.Heist.Duration (10 s depuis le 2026-11-21). Vitrine partagée (proposition de 5.3 point 8 et de la
--     section 15) : tout le monde peut entrer ; le casseur a Balance.Heist.BreakerHeadStart
--     (1 s) d'avance exclusive pour prendre un colis. HeistTimer(storeId, endsAt) part au
--     casseur et aux joueurs à TIMER_REACH studs ou moins du volume Bounds (a241), puis à ceux qui
--     s'approchent pendant le chrono ; HeistTimer(storeId, 0) le masque.
--   - Prise : GrabItem(slotId), en deux appels (voir « Maintien » plus bas). Le serveur vérifie :
--     magasin ouvert (et pas fermé pour lui), colis posé sur le rayon, avance du casseur, mains vides
--     (CarryService.IsCarrying), joueur vivant dans le volume Bounds et à GrabMaxDistance
--     (8 studs) au plus de l'emplacement (tolérance au début du maintien, voir « Portée »), maintien selon la rareté du colis (ShelfBoxes.GrabTime). Le
--     rayon se vide, CarryService.StartCarry reçoit le payload avec le contenu tiré à la mise en
--     rayon (ou celui de l'accroche du tuto, plus bas), et le chrono est masqué pour ce joueur
--     (« le chrono ne compte plus pour lui », 5.3 point 5).
--   - Accroche du tuto (5.11) : StoreHeistService.SetContentOverride(fn), appelée à chaque prise
--     avant StartCarry. fn peut remplacer, pour ce joueur, la rareté et l'objet du colis
--     qu'il soulève (1er colis, objet Rare garanti : Tutorial.
--     GuaranteedItemId, le Pot de nouilles, qu'aucun tirage ne donne) ;
--     le BB_Box du colis porté, construit par CarryService d'après le payload, montre alors le
--     contenu remplacé. Le colis du rayon, lui, garde le sien : s'il revient (porteur rattrapé),
--     c'est avec son contenu d'origine. TutorialService (pas encore écrit) posera cette accroche.
--   - Fermé pour le voleur seulement (Cantin, 2026-11-11 ; remplace l'interdiction de reprise après une
--     capture et son message) : dès qu'un joueur prend un colis sur un rayon, ce magasin
--     est fermé pour lui seul, jusqu'au départ du vigile apparu pour ce vol (GuardService.OnGuardGone :
--     rentré et effacé) ou, au plus tard, jusqu'à la réouverture du magasin (vitrine reconstruite). Sans
--     vigile (plafonds de 9.7, GuardService absent) : jusqu'à la réouverture (V0 proposé, absent du
--     doc). Pendant ce temps, côté serveur : plus aucune prise pour lui dans ce magasin, et plus de
--     chrono. D'abord « en sortie » (Leaving) tant qu'il est dans le volume Bounds avec le colis ; puis
--     « fermé » (Closed) dès qu'il en sort ou qu'il ne porte plus le colis (attrapé dedans, colis tombé) :
--     alors, s'il est (ou revient) dans Bounds, il est sorti devant la vitrine (moveOut, colis gardé).
--     L'attribut CLOSED_ATTRIBUTE du Player liste les StoreId fermés (Closed) pour lui : son client
--     (StoreLockController) y montre le rideau baissé et solide, chez lui seul. Les autres joueurs voient
--     le magasin normal et peuvent continuer à le braquer, chacun fermé pour lui-même s'il vole.
--   - Rideau local qui attend les vigiles (a70, Cantin 2026-11-11 : on ne doit jamais voir un vigile
--     traverser ce rideau) : un magasin n'est écrit dans CLOSED_ATTRIBUTE (rideau local baissé) que si
--     aucun vigile n'y est. Il est retenu (CurtainHeld) tant qu'un vigile (n'importe lequel, de
--     Workspace/ActiveGuards : celui du voleur, celui d'un autre voleur qui vient d'apparaître…) est
--     dans le volume Bounds ou à CURTAIN_GUARD_MARGIN studs de lui, ou qu'un vigile de ce magasin qui
--     rentre vers sa réserve (GuardService.GetReturningGuards) est à CURTAIN_RETURN_MARGIN studs ou
--     moins : le rideau local remonte alors avant qu'il l'atteigne, et retombe quand il est reparti.
--     Un vigile qui rentre et qui est déjà dans Bounds ne le retient pas : il est passé derrière (Cantin,
--     2026-11-11 : attrapé dans le magasin, le rideau restait levé jusqu'au départ du vigile).
--     Rien de tout ça quand le vrai rideau est baissé (personne ne passe, les deux rideaux sont au même
--     endroit). Seul le visuel attend : la règle du serveur (pas d'entrée, pas de prise) reste la même.
--     Choix d'a70 : lever le rideau plutôt qu'effacer le vigile chez le voleur ; une seule règle sert à
--     la sortie, au retour et au vigile d'un autre voleur, tout côté serveur, sans rien de nouveau au
--     client.
--   - Un seul braquage à la fois (a70, Cantin 2026-11-11, L-099 point 3 ; WindowService.AddHitGate) :
--     un joueur dont le braquage n'est pas fini ne fait aucun dégât à la vitrine d'un AUTRE magasin
--     PNJ, et reçoit Balance.Heist.OneAtATimeMessage, au plus une fois toutes les
--     Balance.Heist.OneAtATimeCooldown s. Braquage en cours (V0) : le chrono HEIST d'un magasin dont
--     il a cassé la vitrine (Breaker) tourne encore, ou il porte un colis PNJ (de n'importe quel
--     magasin). La poursuite du vigile de jour ne finit qu'avec le portage (capture, zone safe, colis
--     posé, tombé ou perdu) : « porte un colis » la couvre. Braquage fini = chrono fini et mains vides
--     de colis PNJ ; la fermeture du magasin pour lui (rideau local) ne compte pas. Taper la vitrine
--     d'un magasin de son braquage reste permis. Parcelles des joueurs et camion de l'événement : la
--     règle ne s'applique pas (ni comme cible, ni comme braquage en cours).
--   - Fermeture, à la fin du chrono : plus aucune prise ; les joueurs dedans sans colis sont
--     sortis devant la vitrine, avec un Notify. Tant que le magasin est fermé, un joueur sans
--     colis qui se retrouve dans le volume Bounds en est sorti de la même façon (pas de camping
--     dedans). Le rideau `Shutter` tombe (il descend de sa propre hauteur, comme dans la greybox)
--     dès que plus personne ne doit sortir : ni joueur qui porte un colis, ni vigile (les modèles
--     de Workspace/ActiveGuards, GuardService) dans le volume Bounds. Décision d'Ironix du
--     2026-11-08 : un rideau tombé à 10 s pile enfermait le vigile, qui ne pouvait plus poursuivre
--     le voleur sorti juste avant.
--   - Reconstruction : WindowService reconstruit la vitrine 20 s après la fermeture (30 s après
--     la casse). Le rideau remonte alors, et tout joueur encore dedans est sorti, colis gardé
--     (sinon il serait enfermé derrière la vitre).
--   - Les colis pris ne reviennent pas avant la nuit : RefillAll() est un nouveau tirage (5.12).
--     Pour chaque magasin, tous les colis encore posés (ou en vol de retour) sont retirés et un
--     jeu neuf est réparti au hasard, chacun avec son contenu tiré. NightCycleService (DEV-047)
--     l'appelle à chaque tombée de la nuit.
--   - Remplissage d'un magasin ouvert (choix V0, absent du doc) : il attend la fermeture du
--     magasin (fin du chrono, ou vitrine reconstruite avant). Aucun colis ne change donc sous les
--     mains d'un joueur pendant les 10 s, et la nouvelle répartition se fait rideau baissé, une fois
--     les joueurs sans colis sortis. Les autres magasins sont remplis tout de suite.
--   - Colis en vol de retour au moment d'un remplissage : retiré avec les autres (il était du
--     tirage précédent).
--   - Colis sortis du magasin (portés, ou tombés au sol après un coup de batte) : ils gardent leur
--     contenu. Échec du porteur (CarryService.OnCarryEnded, résultat « Failed », colis PNJ) : le
--     colis revole vers son emplacement (5.5), depuis la tête du porteur si elle existe encore, avec
--     son contenu d'origine (sinon mourir exprès relancerait le dé). Colis au sol (« Dropped ») :
--     rien tant qu'il est au sol (n'importe qui peut le ramasser, il reste sorti) ; resté
--     Bat.DroppedLifetime s sans preneur (CarryService.OnDropExpired, 6.2), il revole vers son
--     emplacement depuis sa place au sol. Si son magasin a été rempli depuis sa prise (nuit), il ne
--     revient pas : nouveau tirage, pas de doublon.
--
-- Maintien (temps de prise de 5.3, vérifié par le serveur) : le client envoie GrabItem(slotId)
-- au début du maintien de l'invite, puis une seconde fois quand elle se déclenche. Le premier
-- appel ouvre un maintien sur ce colis (heure serveur) ; le second n'est accepté que si
-- GrabTime − GRAB_TIME_TOLERANCE s se sont écoulées. Pendant le maintien, le serveur revérifie
-- tout 10 fois par seconde : s'il sort du volume, s'éloigne au-delà de la portée (voir « Portée »), meurt, porte
-- déjà un colis, si le colis du rayon change ou si le magasin ferme, le maintien est annulé. Un
-- maintien non conclu expire GrabTime + HOLD_EXPIRY s après son début. Un seul maintien par
-- joueur : un appel sur un autre rayon remplace le précédent. Le client ne peut donc pas prendre
-- plus vite que GrabTime − 0,1 s, ni sans rester à portée pendant ce temps.
-- a265 (vague 79, Cantin le 20/11) : étape du maintien en 2e argument, GrabItem(slotId, phase) et
-- OpenShelfBox(slotId, phase), phase = "Begin" | "End" | "Cancel" (HOLD_PHASES ; toute autre valeur est
-- refusée, comme un appel sans étape). "Begin" ouvre TOUJOURS un nouveau maintien (StartedAt = maintenant),
-- même si un maintien du même rayon est déjà ouvert : une fin ne compte qu'à partir du dernier début, quoi
-- que dise le client
-- (avant, un relâché trop tôt ne prévenait pas le serveur et un 2e appui 1 à 2 s après le 1er passait
-- pour une fin : objet donné au début de l'appui, sans maintien). "End" ne conclut qu'un maintien ouvert
-- sur ce rayon et cet objet (sinon refus, rien n'est ouvert). "Cancel" (le client l'envoie au relâché
-- avant la fin) vide le maintien de ce rayon, sans autre contrôle. L'étape n'est jamais déduite de l'état
-- du serveur : sans elle (nil), un client modifié retrouvait l'ancien défaut (relâché, puis 2e appel compté
-- comme une fin).
--
-- Portée (Cantin, 2026-11-14 ; GrabItem et OpenShelfBox) : le serveur voit le perso en retard d'environ
-- vitesse × latence (vu en Play : 12,6 studs au lieu de 7,5 en appuyant sur E en courant). Souple au début
-- et pendant le maintien, stricte à la fin. Au premier appel (début du maintien) et aux revérifications
-- (10 par seconde), la tolérance reachPad = min(WalkSpeed × (ping + Balance.Heist.ReachLatencyPad),
-- plafond) studs, plafond = max(ReachToleranceMin, WalkSpeed × ReachToleranceSeconds) (0,3 s, 8 studs et 0,5 s, V0 ; le
-- plafond suit la vitesse : 32,5 studs à 65 studs/s, Cantin le 14/11) s'ajoute à GrabMaxDistance, et le volume
-- Bounds est agrandi d'autant. WalkSpeed est celle du Humanoid côté serveur (réglée par le serveur),
-- ping = player:GetNetworkPing() : rien ne vient du client. Au second appel (fin du maintien, qui prend
-- ou lance l'ouverture), et pour un colis à GrabTime 0 (un seul appel) : contrôle strict (dans Bounds,
-- GrabMaxDistance au plus). Un tricheur qui envoie les deux appels de loin ne prend ni n'ouvre rien.
--
-- Ouverture des colis sur le rayon (liaison L-112, décisions de Cantin du 2026-11-12 ; valeurs :
-- Config/ShelfOpen ; attributs : Shared/ShelfOpenState). Le colis ne se porte plus fermé : on l'ouvre sur
-- son rayon, on voit l'objet, et c'est l'objet qu'on vole. Seul déroulé depuis la vague 53 (l'interrupteur
-- Features.ShelfOpen et l'ancien déroulé, gardé en secours, sont partis) : ce qui précède sur la prise
-- d'un colis fermé, son contenu tiré à la mise en rayon et son retour ne vaut plus.
--   - Règle du braquage (Clément, L-118 points 8 et 9, 2026-11-13 ; remplace le chrono de 10 s après la
--     casse) : (a) pendant la casse, vitrine pas cassée avant que le « ? » des témoins soit plein : la
--     police vient (WitnessService), et elle renvoie à la base. (b) Le chrono du vigile (« HEIST ») part à
--     la casse et dure Balance.Heist.Duration (Cantin, 2026-11-21 : 10 s, 6 s depuis le 14/11 ; avant, il reprenait la fin du chrono
--     lancé au premier coup, qui est maintenant le chrono de police de WindowService) ; il est montré à chaque intrus (entré dans Bounds pendant cette ouverture : Entered),
--     dedans ou dehors, objet ou non. Entre la casse et la fin du chrono, tout le monde peut entrer. À la
--     fin du chrono (chronoEnd) : GuardService.ChaseIntruder pour chaque intrus ENCORE DANS le magasin (a114,
--     Cantin 2026-11-13 : ceux qui en sont sortis avec un objet ont déjà le vigile de leur prise), même sans
--     objet, jamais un second vigile pour qui en a déjà un ; personne n'est sorti, ceux qui sont dedans
--     continuent d'ouvrir et de prendre ; celui qui n'y était pas n'entre plus (sorti devant la vitrine,
--     MESSAGES.Closed). Ouvrir un colis ne déclenche aucun vigile ; PRENDRE l'objet sorti, si (a114, Cantin
--     2026-11-13, revient en partie sur L-118) : un vigile sort tout de suite du GuardSpawn pour le preneur,
--     quel que soit le chrono, lié à cet objet (GuardService, « Objet lié »). (c) Dès qu'un intrus sort de Bounds, avec ou sans objet, le magasin est fermé pour lui (Closed :
--     rideau local baissé, sorti s'il revient) jusqu'à la réouverture (vitrine reconstruite), plus jusqu'au
--     départ de son vigile. Sorti SANS objet avant la fin du chrono (Cantin, 2026-11-13) : il n'a rien
--     volé, c'est fini pour lui ; il n'est plus intrus (retiré d'Entered : aucun vigile pour lui) et son
--     chrono disparaît tout de suite ; a241 (L-219 point 2, Chase.ChaseOnEmptyExit, V0 à true) : le vigile sort
--     tout de suite pour lui (GuardService.ChaseIntruder, poursuite d'intrus sans objet). Sorti en portant un objet, ou encore dedans à la fin du chrono : vigile
--     comme avant. Rideau local : la règle a70 reste (levé seulement pendant qu'un vigile, sorti pour un
--     AUTRE intrus, passe ; entrée toujours refusée) ; seul, plus aucun vigile ne le lève. Le magasin se ferme (closeStore, vrai rideau) quand le chrono est fini, que
--     plus personne n'est dans Bounds et qu'aucune ouverture ni réservation n'est en cours ; la vitrine est
--     reconstruite Balance.Window.RebuildDelay s après au plus tôt (point d'attente de WindowService, qui
--     reconstruit de toute façon au bout de son attente maximale, en sortant ceux qui y seraient encore).
--     Les témoins ne montent plus pendant l'ouverture (ils fuient à la casse, L-118 point 10).
--   - Lancement : OpenShelfBox(slotId), deux appels comme GrabItem (Cantin, 2026-11-13 : rester appuyé sur
--     E) : début puis fin du maintien, maintien = ShelfBoxes.GrabTime de la rareté du colis,
--     temps écoulé vérifié ici avec la même tolérance (GRAB_TIME_TOLERANCE) ; un seul appel ne lance rien.
--     Maintien d'ouverture à part (openHolds), revérifié 10 fois par seconde comme celui de la prise
--     (colis changé, refus d'ouverture, expiration GrabTime + HOLD_EXPIRY). Vérifié à chaque appel (9.4) : magasin
--     ouvert (fermé seulement quand plus personne n'y est, voir plus haut), colis posé, fermé et pas
--     déjà en cours d'ouverture, avance du casseur, magasin pas fermé pour lui, mains vides, joueur
--     vivant dans le volume Bounds et à GrabMaxDistance au plus (tolérance au début du maintien, « Portée »), anti-triche ; puis, au lancement seulement (fin du maintien),
--     si un témoin du magasin appelle la police (WitnessService.IsCalling) : refus avec le Notify « Witnesses are calling
--     the police! » (Warning, V0, au plus un par seconde et par joueur). Débit : celui du remote (5/s, V0).
--     Rien n'empêche un joueur d'ouvrir plusieurs colis à la suite (V0, à trancher par Cantin).
--   - Chance : tirée ici au hasard dans ShelfOpen.LuckTable (poids), jamais par le client. Le colis
--     reçoit ShelfOpenBy, ShelfOpenAt, ShelfLuck, ShelfRevealAt (= ShelfOpenAt +
--     ShelfOpenState.revealDelay(chance)) puis ShelfOpenState = "Opening" : chaque client calcule le
--     compteur « ×N LUCK » sans flux réseau. Une fois lancée, l'ouverture va au bout seule : le joueur
--     peut bouger, sortir, partir.
--   - Témoins : plus de WitnessService.Raise au lancement (L-118) ; WitnessService.Calm(magasin)
--     seulement quand la DERNIÈRE ouverture en cours dans ce magasin est finie (Calm vide le « ? » de
--     tous les témoins du magasin : un joueur qui finit ne vide pas la jauge d'un autre qui ouvre encore).
--     Police appelée pour ce magasin pendant la montée (WitnessService.OnCall) : ShelfRevealAt de chaque
--     ouverture en cours est avancé à maintenant et l'objet sort tout de suite, avec la chance atteinte à
--     cet instant (ShelfOpenState.luckAt). Sans WitnessService (bancs) : ni témoins ni police.
--   - Sortie, à ShelfRevealAt : le contenu est tiré à cet instant (vague 32, règle de Cantin du
--     2026-11-13, qui remplace les crans de rareté du 2026-11-12 ; valeurs de Config/ShelfOpen) :
--     (1) rareté de l'objet tirée dans ShelfOpen.BoxRarityOdds[rareté de la caisse] (poids relatifs),
--     les poids des raretés au-dessus d'un seuil multipliés par la chance (ShelfOpen.LuckBoost :
--     "AboveBox", au-dessus de la rareté de la caisse, proposé par l'équilibrage ; "AboveLowest",
--     au-dessus de la plus basse de la table), puis normalisés : rien n'est garanti, une caisse
--     Mythique peut donner un Commun ou un Secret ; (2) objet de cette rareté (Items.Pick, jamais
--     TutorialOnly) dans la zone du magasin, sinon dans la zone la plus proche qui en a un (zone + 1,
--     puis − 1, + 2…) ; un Secret (ou une Divine), toutes zones ; aucun objet de cette rareté nulle
--     part dans tout le catalogue (Divine aujourd'hui, Config incohérente) : la rareté la plus proche en
--     dessous qui en a, avec un avertissement. Un objet sorti peut donc être d'une autre zone que son magasin ; (3)
--     mutation et taille tirées à ce moment (Mutations.Roll). Table de la caisse absente : l'objet est
--     de la rareté de la caisse (avertissement). L'accroche du tuto (SetContentOverride) est appelée
--     ici, pour l'ouvreur, AVANT tout tirage : si elle impose un contenu, c'est l'objet sorti, sans
--     tirage ni mutation (V0 : l'objet garanti du tuto reste garanti). Le contenu ne quitte jamais le
--     serveur avant cet instant (5.7) ; il n'existe même pas avant : aucun attribut ItemId, Rarity ni
--     Mutation* n'est posé sur un colis. Log : « chance ×N, caisse <rareté> → objet <rareté> (<ItemId>) ».
--     Le colis disparaît (ShelfOpenState = "Revealed" juste avant) et l'objet sort à sa place : copie du
--     modèle ITM_<ItemId> de Clément (cherché comme les BOX_*), sinon un bloc V0 à la couleur de la
--     rareté ; à l'échelle de sa mutation de taille ; pivot posé sur le ShelfSlot et tourné comme lui ;
--     dans le dossier ShelfBoxes, nommé ShelfItem_NN, tag ShelfItem, attributs SlotId, Slot, BoxRarity (vague 76 ; le
--     type du colis d'origine : son temps de prise), Landed, ItemId, Rarity, MutationSize,
--     MutationEffect, Income, ShelfLuck, ShelfReservedBy, ShelfReservedUntil (= sortie +
--     ShelfOpen.ReserveTime). BB_Item, halo et effets de la révélation sont posés par le client
--     (ShelfOpenController) d'après ces attributs. Annonce : Notify (Unbox.AnnounceKind) aux autres
--     joueurs à partir de ShelfOpen.AnnounceMinRarity.
--   - Prise de l'objet : GrabItem(slotId), deux appels comme avant (maintien selon la rareté du colis d'origine, vague 76).
--     Avant ShelfReservedUntil, seul l'ouvreur ; ensuite tout joueur dans le magasin. Mêmes contrôles
--     que pour un colis (Bounds, distance, mains vides, magasin pas fermé pour lui). Le portage est un
--     NPCItemPayload (CarryService : l'objet visible sur la tête, halo, BB_Carry) ; le vigile part à la
--     prise (a114 : GuardService.OnCarryStarted, lié à l'objet), le magasin se ferme pour lui quand il sort.
--   - Rideau : tant qu'une ouverture est en cours dans ce magasin ou que la réservation d'un objet sorti
--     (ShelfReservedUntil) n'est pas passée, le magasin ne se ferme pas ; une fois fermé, le rideau tombe
--     comme avant (L-064 : porteurs et vigiles sortis).
--   - Objet sorti que personne n'a pris : il reste sur son rayon, libre pour tous, visible au prochain
--     braquage de ce magasin, jusqu'au prochain remplissage (nuit).
--   - Nuit (RefillAll) : comme un magasin ouvert, un magasin où une ouverture est en cours ou un objet
--     encore réservé est rempli dès que c'est fini (ouverture au bout, réservation passée). Le
--     remplissage retire tout : colis fermés, objets sortis non pris ; un objet porté ou au sol à ce
--     moment ne reviendra pas sur son rayon.
--   - Fin du portage d'un objet (CarryService.OnCarryEnded) : « Consumed », rangé en base (UnboxService) ;
--     attrapé (« Caught » : vigile, police, vigile de nuit), CarryService le lâche au sol (« Dropped »),
--     où il se reprend comme un colis tombé d'un coup de batte (GrabDropped, BatService) ; coup de
--     batte : pareil. Resté Bat.DroppedLifetime s au sol sans preneur, ou échec sans chute (mort,
--     départ, personnage retiré, anomalie de l'anti-triche, refus du rangement, attrapé par un vigile de
--     jour dans le magasin d'où vient l'objet, Cantin 2026-11-13 : « Failed ») : il revole
--     vers son rayon, objet déjà sorti, sa réservation n'est pas relancée (V0 : le plus simple, la règle
--     des colis), sauf si son magasin a été rempli depuis ou si son rayon est occupé : il disparaît
--     (attrapé, « Caught » : un autre rayon libre du magasin d'abord, a174). 3e capture d'un même objet
--     (GuardService, Chase.ReturnToShelfAfterCatches) : le même retour qu'une capture dans son magasin.
--
-- Posé par le serveur, lu par HeistController, ShelfBoxController et StoreLockController :
--   sur le magasin : StoreId (texte), HeistOpen (booléen), ShutterClosedPivot (CFrame : pivot du
--     rideau baissé, s'il a un rideau) ; pendant le chrono seulement,
--     HeistEndsAt et HeistExclusiveUntil (heures serveur, workspace:GetServerTimeNow()) et
--     HeistBreakerId (UserId du casseur) ;
--   sur le Player : ClosedStores (texte, StoreId séparés par des virgules, triés ; absent = aucun) ;
--   sur chaque colis du rayon : tag ShelfBox ; SlotId (à renvoyer dans GrabItem, « <StoreId>/03 »),
--     Slot (nom de l'Attachment, « ShelfSlot_03 »), BoxRarity (rareté du colis, vague 76 : plus de Tier), Landed (false tant
--     qu'un colis rendu vole) ; son étiquette BB_Box ; BoxRarity (rareté de la
--     caisse, vague 32 ; Shared/ShelfOpenState) et les attributs ShelfOpen* de l'ouverture.
--
-- API (serveur) :
--   StoreHeistService.RefillAll(spread: boolean?, window: number?) -> number   (window : T-506, NightFreezeFix)
--       Nouveau tirage de tous les magasins (voir plus haut). Renvoie le nombre de colis posés
--       tout de suite (les magasins ouverts sont remplis à leur fermeture, pas comptés). Pour
--       NightCycleService (la nuit, 5.12), avec `spread` : un magasin par image (a229), renvoie le
--       nombre de magasins.
--   StoreHeistService.ResetAll() -> number   (Cantin 23/12, NightStreetOpen : aux deux passages, jour et nuit)
--       Remise à neuf de tous les magasins PNJ : nouveau tirage des rayons et vitrine refaite, un magasin par pas ; un
--       magasin occupé l'est dès qu'il se libère, une seule fois (Heist/NightReset, _ResetBusy). Renvoie leur nombre.
--   StoreHeistService.IsOpen(store) -> boolean
--       store = le Model du magasin ou son StoreId. true pendant le chrono (Balance.Heist.Duration).
--   Vague 50 (a158, Cantin 2026-11-14 : le colis porté fermé n'existe plus) : OnBoxGrabbed et ReturnBox
--       retirés, comme la prise d'un colis fermé (payload NPCBox) ; vague 53 : Features.ShelfOpen et les
--       restes de l'ancien déroulé sont partis (GrabItem ne prend plus que l'objet sorti).
--   StoreHeistService.SetContentOverride(fn?)
--       Accroche du tuto (voir plus haut). fn(player, drawn) -> override?, appelée à chaque prise,
--       ne doit pas yield. drawn = { StoreId, SlotId, Zone, Rarity, ItemId } (contenu du
--       colis du rayon). Un contenu remplacé n'a jamais de mutation (DEV-131 : jamais pour le colis
--       du tuto). override = nil (rien ne change) ou { Rarity?, ItemId? } (vague 76 : plus de Tier) :
--       ItemId = objet (de la zone du
--       magasin, ou un Secret) ; Rarity seule = un objet de cette rareté est tiré dans la zone
--       (Items.Pick : jamais un objet TutorialOnly, sans le repli de la mise en rayon).
--       Un remplacement invalide est ignoré, avec un avertissement. nil retire l'accroche.
--       Vague 31 : appelée à la sortie de l'objet, pour l'ouvreur, avant tout tirage ;
--       drawn.Rarity = rareté de la caisse et drawn.ItemId = "" (contenu pas encore tiré, vague 32) ;
--       un override avec ItemId ou Rarity donne l'objet sorti tel quel, sans tirage ni mutation.
--   StoreHeistService.SetAdminContentOverride(fn?)  (a527, Cantin 28/11, pour une vidéo)
--       Accroche admin (AdminService, commande ForceNextUnbox), une seule ; même forme que SetContentOverride, appelée
--       AVANT elle (et avant SetLuckOverride) pour l'ouvreur, sur un rayon PNJ comme d'événement. override =
--       { ItemId, Weight, Mutation? } : objet de tout le catalogue (toute zone), poids ItemWeight.IsValidKg, mutation
--       d'effet (la taille suit le poids). L'objet est traité comme un objet tiré (coups, gains visuels, montée de la
--       caisse jusqu'à sa rareté, vraie cote) ; la caisse garde la rareté du rayon. nil retire l'accroche.
--   StoreHeistService.SetLuckOverride(fn?)  (vague 31, a107)
--       Accroche du tuto : fn(player, drawn) -> number?, appelée au lancement de chaque ouverture sur
--       le rayon, sans yield ; un nombre fini ≥ 1 remplace la chance tirée ; nil ou une valeur invalide
--       garde le tirage de LuckTable. nil retire l'accroche. drawn comme pour SetContentOverride
--       (Rarity = rareté de la caisse, ItemId = "").
--   StoreHeistService.AddEventShelf(options) -> Model? et RemoveEventShelf(id) -> boolean  (vague 42, a148)
--   StoreHeistService.RemoveEventShelvesWhere(where) -> number  (Cantin 18/12, NightClearsCorridor : chaque rayon
--       d'événement dont le point vérifie where(position) est retiré tout de suite, comme à la fin de sa durée de vie)
--       Rayon d'événement : colis du coffre de la Fortune Tower (et du camion) ouverts sur place comme sur
--       un rayon (voir « Rayons d'événement », plus bas dans ce fichier).
--   StoreHeistService.GetStoreId(model) -> string? et GetStoreModel(storeId) -> Model?
--       StoreId = l'id de vitrine de WindowService (le nom du modèle, « STORE_Z1_Superette »).
--   StoreHeistService.DrawForZone(zone) -> (Content?, chance)  (vague 58, a188 : pluie d'objets)
--       Un objet tiré comme sur un rayon d'un magasin de la zone, sans rayon ni caisse (voir la fonction).
--
-- Payload d'un objet sorti, transmis à CarryService : { Kind = "NPCItem", ItemId, Rarity, Mutation?, Zone,
-- StoreId, SlotId, Luck, Weight? } (Shared/Types/Carry ; Weight : vague 62).
--
-- Vague 62 (décision de Cantin et Clément, liaison L-198 ; valeurs V0 de
-- Config/ShelfOpen.Reveal) : un seul colis par braquage, la cinématique, l'objet porté d'office. Sur un magasin
-- PNJ (jamais un rayon d'événement, qui garde l'ouverture d'avant), à la fin du maintien d'OpenShelfBox :
--   - tirage complet tout de suite, sur le serveur : chance de la boîte = le tirage de ShelfOpen.LuckTable
--     (Reveal.TableLuck ; la montée avec le temps et sa coupure par la police n'existent pas ici, le bonus
--     LiveEventShelfLuck est coupé par Reveal.EventLuck), accroche du tuto d'abord ; rareté par la caisse et
--     cette chance (BoxRarityOdds, LuckBoost), objet, mutation d'effet (Mutations.Roll), poids
--     (ItemWeight.Roll avec la même chance), mutation de taille par le poids (ItemWeight.SizeMutationFor, à la
--     place de celle tirée), taille (ScaleFor) et classe (SizeClassFor : hauteur libre jusqu'au haut de Bounds,
--     hauteur de ITM_<ItemId> ou du bloc V0) ;
--   - cinématique : aucun attribut ShelfOpen* sur le colis (l'ouverture d'avant ne joue pas chez le client), seulement
--     RevealId (a421, L-316 : colis occupé, plus d'invite « Open » chez les clients), RevealStarted à tous les clients ;
--     l'ouvreur est protégé (attribut RevealProtected du Player, Shared/ShelfOpenState.ProtectedAttribute : GuardService fige ses
--     vigiles, BatService refuse la batte, ChaseIntruder et les vigiles de nuit l'ignorent) et immobile
--     (StatsService, modificateur « Reveal » à 0) ; son chrono est en pause (masqué, le vigile de fin de chrono
--     attend) ; ni prise ni autre ouverture pour lui (reachRefusal) ; Large ou Colossal : attribut CeilingBroken
--     du magasin à true, remis à false Reveal.CeilingRepairSeconds s après la fin de la dernière ;
--   - fin sur RevealDone de l'ouvreur ou au plafond Reveal.RevealMaxSeconds[classe], le premier des deux (sortie,
--     mort, colis retiré : fin propre) : protection levée, RevealEnded à tous, colis retiré, objet porté d'office
--     (CarryService.StartCarry, comme une prise : le vigile lié part, GuardService) ; sinon posé sur le rayon,
--     réservé à l'ouvreur comme avant ; sans objet, son chrono reprend où il était (pausedChronos).
--   - un seul colis par braquage : tant qu'il porte son objet, « mains pleines » ; il rouvre après dépôt, perte
--     ou retour au rayon. Ensuite tout est comme avant (capture, 3 captures, dépôt).
--   Le poids suit l'objet : Content.Weight, payload Weight, attribut Weight de l'objet posé sur un rayon ; avec
--   un poids, la taille et le revenu de l'objet posé viennent du poids (ItemWeight.ScaleFor, IncomeFactor).
--
-- L-604, suite (décision de Clément du 07/12, valeurs de Cantin du 07/12 ; Features.LockpickOnOpen / LockpickOnOpenDev) :
-- crochetage pendant l'ouverture d'un colis de rayon de magasin PNJ. Allumé, le « tirage complet tout de suite » de la
-- vague 62 se fait en deux temps : la chance (la base) au lancement, puis une série de tests de précision (Reveal/OpenPick,
-- remotes LockpickRound, LockpickPress, RevealPick), puis l'objet, tiré avec luck = base + 1,5 par test réussi (+ 6 au
-- plus). Voir StoreHeistService.Pick et StoreHeistService.Pick.Wait, plus bas. Coupé : rien ne change.

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local ServerStorage = game:GetService("ServerStorage")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage.Shared
local Balance = require(Shared.Config.Balance)
local Items = require(Shared.Config.Items)
local Rarities = require(Shared.Config.Rarities)
local ShelfBoxes = require(Shared.Config.ShelfBoxes)
local Mutations = require(Shared.Config.Mutations)
local Zones = require(Shared.Config.Zones)
local Formulas = require(Shared.Config.Formulas)
-- a286 : Shared.Format (montant de la prime au complice) est demandé dans payPartners, à la première prime (a291 :
-- les bancs à arbre partiel n'ont pas Shared/Format).
local ShelfOpen = require(Shared.Config.ShelfOpen)
local Unbox = require(Shared.Config.Unbox)
local Attributes = require(Shared.Contract.Attributes)
local Net = require(Shared.Net.Net)
local Announce = require(Shared.Announce) -- a254 (L-240 point 3)
local ShelfOpenState = require(Shared.ShelfOpenState)
local OpenLuck = require(Shared.OpenLuck) -- a476 (L-374) : formule de la chance d'une ouverture
-- a517 : étiquette « ZONE N » d'un colis d'une zone plus haute (Shared/BoxZoneTag) ; protégé : absent (faux arbre
-- d'un banc), aucune étiquette.
local BoxZoneTag: any = (function(): any
	local ok, module = pcall(function(): any
		return require(Shared.BoxZoneTag)
	end)
	return if ok then module else nil
end)()
local Features = require(Shared.Config.Features)
-- a241 : Chase.ChaseOnEmptyExit ; Config/Chase absent (bancs à arbre partiel) : la règle d'avant.
local Chase: any = if Shared.Config:FindFirstChild("Chase") then require(Shared.Config.Chase) :: any else {}
-- Vague 62 (a203) : poids de l'objet tiré. Absent (faux arbres de bancs plus anciens) : aucun poids tiré, les replis
-- de rollWeight, scaleFor, sizeClassFor (chaque appel passe par pcall).
local ItemWeight: any = if Shared:FindFirstChild("ItemWeight") then require(Shared.ItemWeight) else {}

local AntiCheatService = require(script.Parent.AntiCheatService)
local WindowService = require(script.Parent.WindowService)


-- Objet sorti d'un colis ouvert sur le rayon (L-112), porté : même forme que Shared/Types/Carry.
export type NPCItemPayload = {
	Kind: "NPCItem",
	ItemId: string,
	Rarity: string, -- rareté de l'objet, tirée à la sortie (table de la caisse et chance, vague 32)
	Mutation: Mutations.Mutation?,
	Zone: number,
	StoreId: string,
	SlotId: string,
	Luck: number, -- chance de l'ouverture (≥ 1)
	Weight: number?, -- vague 62 : poids tiré à l'ouverture (kg, Shared/ItemWeight) ; nil dans l'ancien déroulé
}

-- Contenu du colis du rayon, passé à l'accroche du tuto.
export type OverrideInfo = {
	StoreId: string,
	SlotId: string,
	Zone: number,
	Rarity: string, -- rareté du colis (vague 76 : plus de type de colis)
	ItemId: string,
}

-- Ce que l'accroche du tuto remplace (champs absents = inchangés). a527 : Weight et Mutation ne sont lus que pour
-- l'accroche admin (SetAdminContentOverride) ; l'accroche du tuto les ignore (jamais de poids tiré ni de mutation).
export type OverrideResult = {
	Rarity: string?,
	ItemId: string?,
	Weight: number?,
	Mutation: Mutations.Mutation?,
}

export type ContentOverride = (player: Player, drawn: OverrideInfo) -> OverrideResult?
-- Vague 31 (a107) : chance imposée par le tuto au lancement d'une ouverture (nil = tirage normal).
export type LuckOverride = (player: Player, drawn: OverrideInfo) -> number?

-- Ce que ce service utilise de CarryService (a11, DEV-017). Typé ici pour ne pas dépendre
-- des noms de types de son module.
type CarryApi = {
	StartCarry: (player: Player, payload: NPCItemPayload) -> boolean,
	IsCarrying: (player: Player) -> boolean,
	GetPayload: (player: Player) -> any,
	FailNoDrop: (player: Player, reason: string) -> boolean,
	OnCarryEnded: (listener: (player: Player, payload: any, result: string, reason: string) -> ()) -> any,
	OnDropExpired: (listener: (dropId: string, payload: any, position: Vector3) -> ()) -> any,
	AttachBoxLabel: (model: Model, rarityId: string, itemId: string?, mutation: Mutations.Mutation?) -> BillboardGui?,
}

local CarryService: CarryApi = require(script.Parent.CarryService) :: any

-- Ce que ce service utilise de WitnessService (L-111), s'il existe (require protégé dans Init).
type WitnessApi = {
	Raise: (store: Model, suspect: Player?, fillTime: number?) -> boolean,
	Calm: (store: Model) -> boolean,
	IsCalling: (store: Model) -> boolean,
	OnCall: (listener: (store: Model, suspect: Player?, police: Model?) -> ()) -> any,
}

-- Mutation (DEV-131) : nil = aucune ; jamais pour l'accroche du tuto.
-- Vague 62 : Weight = poids tiré à l'ouverture (kg) ; nil dans l'ouverture d'avant d'un rayon d'événement, sauf taille garantie
-- et, Cantin 06/12, sauf Features.WeightAllBoxes (BoxWeight.Fill : poids tiré aussi sur un rayon d'événement et pour la pluie).
-- Cantin 21/12 (Shared/KeptOdds) : Odds = N du « 1 IN N » montré par la cinématique ; nil : pas de cote montrée, ou coupé.
type Content = { Rarity: string, ItemId: string, Mutation: Mutations.Mutation?, Weight: number?, Odds: number? }

-- Ouverture en cours d'un colis sur son rayon (L-112).
type Opening = {
	ByUserId: number, -- l'ouvreur
	Luck: number, -- chance tirée (≥ 1)
	OpenAt: number, -- heure serveur du lancement
	Cinematic: boolean?, -- vague 62 : cinématique (Reveal), sans montée de chance ni sortie différée
	P3: any?, -- Luck P3 additive, rayon d'événement : { Rule = Shared/LuckP3, Sum = somme des ×N, Min = chance minimale } (startOpening)
}

-- Colis posé sur un rayon, ou en vol vers lui.
type ShelfBox = {
	Rarity: string, -- rareté de la caisse (BOX_<Rareté>, BB_Box) ; le contenu n'est tiré qu'à la sortie (reveal, vague 32)
	Model: Model,
	Landed: boolean, -- false tant que le colis rendu vole vers le rayon
	StopFlight: (() -> ())?,
	Opening: Opening?, -- L-112 : en cours d'ouverture ; nil = fermé
	-- a530 (Cantin, 28/11) : zone écrite « ZONE N » sur le colis (attribut BoxZone), où son objet est tiré ; nil : zone du rayon.
	Zone: number?,
}

-- Ce qui décrit un objet sorti d'un colis (L-112), sur son rayon comme une fois porté ou au sol.
type ItemInfo = {
	BoxRarity: string, -- vague 76 : rareté du colis d'origine : son temps de prise (ShelfBoxes.GrabTime)
	Content: Content, -- contenu tiré à la sortie (vague 32), ou imposé par l'accroche du tuto
	Luck: number, -- chance de l'ouverture
	OpenerId: number, -- UserId de l'ouvreur
	ReservedUntil: number, -- os.clock() : avant, seul l'ouvreur peut le prendre
	ReservedUntilServer: number, -- la même heure, à l'horloge du serveur (attribut ShelfReservedUntil)
	Zone: number?, -- a530 : zone de l'objet tiré dans un colis étiqueté (ShelfBox.Zone) ; nil : zone du magasin
}

-- Objet sorti, posé à la place de son colis (ou en vol de retour vers elle).
type ShelfItem = {
	Info: ItemInfo,
	Model: Model,
	Landed: boolean,
	StopFlight: (() -> ())?,
}

type Slot = {
	Store: Store,
	Number: number, -- 1 à 10
	Name: string, -- « ShelfSlot_03 »
	Id: string, -- « <StoreId>/03 », envoyé par le client dans GrabItem
	Attachment: Attachment,
	Box: ShelfBox?, -- colis posé (ou en vol vers le rayon) ; nil = rayon vide
	Item: ShelfItem?, -- L-112 : objet sorti du colis de ce rayon (jamais en même temps que Box)
}

-- Objet sorti du magasin (porté ou au sol) : ce qui revient sur le rayon s'il revient.
type OutItem = {
	Slot: Slot,
	Info: ItemInfo,
	-- a286 (Features.HeistPartnerBonus) : joueurs entrés dans le magasin pendant l'ouverture de la prise (store.Helpers).
	Partners: { Player }?,
}


type Store = {
	Id: string,
	Model: Model,
	Zone: number,
	Bounds: BasePart?,
	Window: PVInstance?,
	Shutter: PVInstance?,
	ShutterParts: { BasePart },
	ShutterCollide: { [BasePart]: boolean }, -- CanCollide d'origine, rideau ouvert
	ShutterOpen: CFrame,
	ShutterClosed: CFrame,
	ShutterDown: boolean,
	ShutterPending: boolean, -- fermé, vitrine cassée : le rideau attend que tout le monde soit sorti
	ShutterToken: number,
	StopShutter: (() -> ())?,
	ShutterSegment: any?, -- a595 (ShutterMotion) : dernier mouvement joué par les clients (ClientMotion.Segment)
	Slots: { Slot },
	Folder: Folder,
	Open: boolean,
	Token: number, -- change à chaque ouverture et fermeture : périme les délais en cours
	Breaker: Player?,
	ExclusiveUntil: number, -- os.clock() de fin de l'avance du casseur
	EndsAt: number, -- heure serveur de fin du chrono
	Viewers: { [Player]: boolean }, -- joueurs qui voient le chrono
	RefillPending: boolean, -- RefillAll pendant le chrono : nouveau tirage à la fermeture
	ResetPending: boolean?, -- Cantin 23/12 (ResetAll) : à remettre à neuf dès qu'il est libre
	Locked: { [Player]: LockState }, -- fermé pour ces voleurs seulement (voir l'en-tête)
	CurtainHeld: boolean, -- un vigile y est (ou va y entrer) : rideaux locaux levés (voir l'en-tête)
	-- Règle du braquage de Clément (L-118 points 8 et 9 ; voir l'en-tête) :
	Entered: { [Player]: boolean }, -- entrés dans Bounds pendant cette ouverture (les intrus)
	-- a286 (prime au complice) : tous les joueurs entrés pendant cette ouverture, même sortis depuis sans rien.
	Helpers: { [Player]: boolean },
	ChronoOver: boolean, -- chrono du vigile fini : les vigiles sont sortis
	ClosedAt: number, -- os.clock() de la dernière fermeture (reconstruction RebuildDelay s après au plus tôt)
	KickAfter: { [Player]: number }, -- attrapé dans Bounds : fermé pour lui, sorti à cet os.clock() (après le coup)
	-- Vague 42 (a148) : rayon d'événement (AddEventShelf) : ni Bounds, ni chrono, ni témoins, ni vigile,
	-- ni accroches du tuto ; ItemZones : zones des objets à la sortie (nil = celles du magasin).
	Event: boolean?,
	ItemZones: { number }?,
	SizeOdds: { [string]: number }?, -- tailles garanties de l'événement (nil : celles de Mutations.Roll)
	NextZoneChance: number?, -- vague 56 (a181, L-166 Q5) : voir EventShelfOptions
	MinLuck: number?, -- a516 : voir EventShelfOptions
	ExactRarity: boolean?, -- 14/12 : voir EventShelfOptions
	Closing: boolean?, -- 22/12 (HeistFixes2212) : l'heure est passée, le rayon attend la fin des ouvertures en cours
}

-- Vague 62 : cinématique d'ouverture en cours d'un joueur (voir l'en-tête).
type Reveal = {
	Id: string, -- RevealId des remotes RevealStarted, RevealEnded et RevealDone
	Player: Player,
	Slot: Slot,
	Box: ShelfBox,
	Opening: Opening,
	Info: ItemInfo, -- contenu tiré (poids compris), porté ou posé à la fin
	SizeClass: string,
	StartedAt: number, -- os.clock()
	ChronoLeft: number?, -- secondes de chrono du braquage restantes au début ; nil : chrono déjà fini
	Ceiling: boolean, -- a cassé le plafond (Large ou Colossal)
	Ended: boolean,
	-- L-604 (LockpickOnOpen ; StoreHeistService.Pick) : série de crochetage en cours, AVANT le tirage (luck de base,
	-- réussites, tâche de startReveal qui attend sa fin). Tant qu'elle est là, cette session n'est qu'une attente : aucun
	-- objet tiré (Info sans objet), cinématique pas commencée. nil : pas de série, ou série finie.
	Pick: any?,
}

-- Chrono personnel d'un ouvreur resté sans objet après sa cinématique (repli) : le temps de la pause en plus.
type PausedChrono = { Store: Store, EndsAt: number, Token: number }

-- Plafond cassé d'un magasin : cinématiques Large ou Colossal en cours, jeton de la réparation différée.
type Ceiling = { Count: number, Token: number }

-- Leaving : vient de prendre un colis, encore dans Bounds avec lui ; Closed : fermé pour lui, rideau
-- baissé chez lui et sorti s'il entre.
type LockState = "Leaving" | "Closed"

-- Target : le colis (ShelfBox) ou l'objet sorti (ShelfItem, L-112) visé par le maintien.
type Hold = { Slot: Slot, Target: any, BoxRarity: string, StartedAt: number }


type BoxLook = {
	Size: Vector3,
	Color: Color3,
	Material: Enum.Material,
	Trim: Color3?, -- bande de scellé (Premium) ou cerclage (Luxe)
	Bands: number, -- 1 = scellé sur le dessus, 2 = deux cercles autour de la caisse
}

local STORE_TAG = "NPCStore" -- contrat 2.1 (Contract/Tags)
local INBOX_NAME = "_INBOX_CLEMENT" -- livraisons pas encore posées : ignorées (comme WindowService)
local SLOT_FORMAT = "ShelfSlot_%02d" -- contrat 10.4
local BOUNDS_NAME = "Bounds"
local SHUTTER_NAME = "Shutter"
local GUARDS_FOLDER = "ActiveGuards" -- vigiles en jeu, posés par GuardService dans le Workspace
local WINDOW_NAME = "Window"
local ASSETS_NAME = "Assets" -- ReplicatedStorage/Assets et ServerStorage/Assets (Clément, 9.2)
local BOX_PREFIX = "BOX_" -- BOX_<Rareté> (L-097 point 3), sinon l'ancien BOX_<Standard|Premium|Luxe> (vague 76 : lookOf)

-- Noms posés par ce service, lus par HeistController et ShelfBoxController (mêmes noms là-bas).
local BOXES_FOLDER = "ShelfBoxes"
local BOX_NAME_FORMAT = "ShelfBox_%02d"
local SHELF_BOX_TAG = "ShelfBox" -- tag posé par le code, hors du contrat de la section 2.1
local STORE_ID_ATTRIBUTE = "StoreId"
local OPEN_ATTRIBUTE = "HeistOpen"
local ENDS_AT_ATTRIBUTE = "HeistEndsAt"
local EXCLUSIVE_ATTRIBUTE = "HeistExclusiveUntil"
local BREAKER_ATTRIBUTE = "HeistBreakerId"
local SLOT_ID_ATTRIBUTE = "SlotId"
local SLOT_ATTRIBUTE = "Slot"
local LANDED_ATTRIBUTE = "Landed"
-- Objet sorti d'un colis (L-112) : nom du modèle et attributs lus par le client (ShelfOpenController,
-- HeistController), en plus de ceux de Shared/ShelfOpenState.
local ITEM_NAME_FORMAT = "ShelfItem_%02d"
local ITEM_ID_ATTRIBUTE = "ItemId"
local RARITY_ATTRIBUTE = "Rarity"
local MUTATION_SIZE_ATTRIBUTE = "MutationSize"
local MUTATION_EFFECT_ATTRIBUTE = "MutationEffect"
local INCOME_ATTRIBUTE = "Income"
local WEIGHT_ATTRIBUTE = "Weight" -- vague 62 : poids de l'objet (kg), contrat a202, a203, a204
-- Fermeture pour le voleur seulement (même noms dans StoreLockController).
local CLOSED_ATTRIBUTE = "ClosedStores" -- sur le Player
local CLOSED_SEPARATOR = ","
local SHUTTER_PIVOT_ATTRIBUTE = "ShutterClosedPivot" -- sur le magasin

local MAX_ID_LENGTH = 64 -- longueur max d'un slotId accepté par Net (Definitions)

-- V0 proposé, absent du doc : services, joueurs et colis vérifiés 10 fois par seconde.
local TICK = 0.1
-- V0 proposé, absent du doc : après WindowService (100) pour lire les WindowId à l'Init.
local PRIORITY = 110
-- V0 proposé, absent du doc : le chrono est montré aux joueurs à 60 studs ou moins du centre
-- du magasin (le boulevard devant lui et le magasin d'en face). Sert seulement sans volume Bounds.
local TIMER_RADIUS = 60
-- a241 (L-226, magasins de 78 × 108) : avec Bounds, le chrono est montré à TIMER_REACH studs ou moins du volume
-- (à 0 dedans), quelle que soit la taille du magasin. 25 = la portée d'avant devant la vitrine (60 − 34,5, la
-- demi-profondeur de l'ancien Bounds de 57 × 69) ; mesurée du centre, elle tombait à 7,5 studs devant la vitrine
-- des grands magasins (centre de Bounds reculé de 18). V0 proposé, absent du doc.
local TIMER_REACH = 25
-- V0 proposé, absent du doc : écart du réseau toléré sur la durée de maintien.
local GRAB_TIME_TOLERANCE = 0.1
-- V0 proposé, absent du doc : un maintien non conclu expire 1 s après sa durée.
local HOLD_EXPIRY = 1
-- a265 (vague 79) : étapes du maintien acceptées en 2e argument de GrabItem et d'OpenShelfBox (voir « Maintien »).
local HOLD_PHASES = { Begin = true, End = true, Cancel = true }
-- V0 proposé, absent du doc : rideau. Il tombe en 0,4 s, remonte en 0,8 s, et devient solide dès
-- qu'il est en bas. Il ne tombe qu'une fois le magasin vide de porteurs et de vigiles (L-064) : plus
-- besoin des 3 s où il restait franchissable (Cantin, 2026-11-10 : on passait à travers puis on était
-- téléporté dehors). Un joueur sans colis resté dedans est sorti comme avant.
local SHUTTER_FALL_TIME = 0.4
local SHUTTER_RISE_TIME = 0.8
local SHUTTER_EXIT_GRACE = SHUTTER_FALL_TIME
-- 02/12 (L-588 : vitrines de la zone 1 « le marché », rideau de 34 studs au lieu de 13,7) : le rideau tombe à vitesse
-- constante, celle d'avant (13,7 studs en 0,4 s, soit 34 studs/s), jamais en moins de SHUTTER_FALL_TIME ; un grand
-- rideau met donc plus longtemps (1 s pour 34 studs) au lieu de tomber deux fois plus vite. Il devient solide en bas,
-- comme avant (même durée).
local SHUTTER_FALL_SPEED = 34 -- V0 proposé (02/12) : studs par seconde
local function shutterFallTime(from: CFrame, to: CFrame): number
	return math.max(SHUTTER_FALL_TIME, (from.Position - to.Position).Magnitude / SHUTTER_FALL_SPEED)
end
-- V0 proposé, absent du doc (a70) : rideau local du voleur. Un vigile à 1,5 stud ou moins du volume
-- Bounds le retient (son corps dépasse de son centre). Un vigile qui rentre vers la réserve le fait
-- remonter à 16 studs : à 10 studs/s (RETURN_WALK_SPEED de GuardService), il lui faut 1,6 s pour
-- arriver, le temps du tick (0,1 s), du réseau et de la remontée (0,8 s, StoreLockController).
local CURTAIN_GUARD_MARGIN = 1.5
local CURTAIN_RETURN_MARGIN = 16
-- V0 proposé, absent du doc : on sort les joueurs à 6 studs devant la vitrine (comme
-- l'apparition de PlotService), sol cherché de 4 studs au-dessus jusqu'à 8 en dessous.
local EJECT_DISTANCE = 6
local GROUND_RAY_UP = 4
local GROUND_RAY_DOWN = 8
local EJECT_LIFT = 0.1
-- V0 proposé, absent du doc : vol du colis rendu vers son rayon, à 150 studs/s, entre 0,4 et
-- 1,5 s, en arc (hauteur = 20 % de la distance, entre 2 et 12 studs).
local FLIGHT_SPEED = 150
local FLIGHT_MIN_TIME = 0.4
local FLIGHT_MAX_TIME = 1.5
local FLIGHT_ARC = 0.2
local FLIGHT_ARC_MIN = 2
local FLIGHT_ARC_MAX = 12
-- V0 proposé, absent du doc : un colis resté au sol (6.2) part 1 stud au-dessus de sa place au sol.
local DROP_RETURN_LIFT = 1

-- V0 proposé, absent du doc : blocs de remplacement tant que BOX_<Tier> n'est pas livré
-- (MOD-013). Aspect de 7.3 ; bois et or de la planche de style (10.6).
local V0_LOOKS: { [string]: BoxLook } = {
	Standard = {
		Size = Vector3.new(1.6, 1.2, 1.6),
		Color = Color3.fromRGB(176, 132, 84), -- carton brun
		Material = Enum.Material.SmoothPlastic,
		Bands = 0,
	},
	Premium = {
		Size = Vector3.new(1.8, 1.4, 1.8),
		Color = Color3.fromRGB(58, 104, 176), -- carton bleu
		Material = Enum.Material.SmoothPlastic,
		Trim = Color3.fromRGB(235, 235, 240), -- bande de scellé
		Bands = 1,
	},
	Luxe = {
		Size = Vector3.new(1.9, 1.6, 1.9),
		Color = Color3.fromHex("#9A5B2E"), -- bois (10.6)
		Material = Enum.Material.WoodPlanks,
		Trim = Color3.fromHex("#FFC52E"), -- or (10.6)
		Bands = 2,
	},
}

-- V0 proposé, absent du doc : bloc de remplacement d'un objet sorti tant que ITM_<ItemId> n'est pas
-- livré, à la couleur de sa rareté (la taille du bloc des présentoirs, DisplayService).
local V0_ITEM_SIZE = Vector3.new(1.2, 1.6, 1.2)
-- Vague 62, V0 proposé, absent du doc : hauteur libre au-dessus d'un rayon d'un magasin sans Bounds (classe de
-- taille, ItemWeight.SizeClassFor) ; clé du modificateur de vitesse qui immobilise l'ouvreur (StatsService).
local V0_FREE_HEIGHT = 10
local REVEAL_SPEED_KEY = "Reveal"
-- V0 proposé, absent du doc : au plus un Notify « les témoins appellent la police » par seconde et par joueur.
local CALL_NOTICE_INTERVAL = 1

-- Messages lus par le joueur (Notify), en anglais (L-036).
local MESSAGES = {
	Closed = "Too late: the shutter came down!",
	Closing = "Too late: this store is closing!", -- L-616 : refusé, rideau pas encore baissé (V0)
	WitnessCalling = "Witnesses are calling the police!", -- V0 (L-112) : ouverture refusée pendant l'appel
}


local IS_STUDIO = RunService:IsStudio()

local StoreHeistService = {}
StoreHeistService.Priority = PRIORITY
-- L-797 (Features.AdminTargetBoosts) : accroche du méga tirage d'un admin, posée par AdminTargetService : fn(player) ->
-- facteur de la chance de CETTE ouverture (le méga tirage est pris : une seule fois), lue au lancement d'une ouverture au
-- contenu tiré (ni tuto, ni ForceNextUnbox) ; un nombre fini > 1 multiplie la chance, autre chose ne change rien. nil :
-- aucune accroche, comme avant.
StoreHeistService.AdminLuckBoost = nil :: ((Player) -> any)?
-- L-953 (Features.StoreSmash / StoreSmashDev, casse F27) : accroche posée par StoreSmashService quand son interrupteur est
-- allumé ; nil (coupé) : rien n'est appelé, comme avant. Begin au début de la cinématique d'un colis de rayon de magasin
-- PNJ (jamais un rayon d'événement ni un contenu imposé par le tuto), Ended à sa fin.
StoreHeistService.Smash = nil :: any
-- Cantin 14/12 (Features.TutorialNightRescue, NightCycleService) : marque serveur du premier objet du tuto. Contents :
-- contenus imposés par l'accroche du tuto (contentFor : seul TutorialService pose SetContentOverride) ; Payloads : les
-- payloads faits de ces contenus (payloadFor). Clés faibles : rien n'est gardé après l'objet. Champ du module, pas de
-- local en plus (limite de 200 registres du fichier). Lu par IsTutorialPayload et HasTutorialReveal.
StoreHeistService.TutorialMark = {
	Contents = setmetatable({}, { __mode = "k" }) :: any,
	Payloads = setmetatable({}, { __mode = "k" }) :: any,
}
-- a595 (audit fps L-561, L-563) : deux interrupteurs, chacun partout ou en DEV seulement (Config/ProductIds.IsDev).
--   - Features.ShutterClientMotion / ShutterClientMotionDev : le rideau n'est plus déplacé à chaque image par le
--     serveur ; Shared/ClientMotion pose le mouvement (même durée, vitesse constante SHUTTER_FALL_SPEED à la chute, même
--     courbe) et met le rideau tout de suite à l'arrivée ; chaque client le joue chez lui (ClientMotionController). La
--     solidité ne change pas : coupée pendant la chute, posée une fois en bas après le même délai, rendue à la remontée.
-- Coupés, ou Shared/ClientMotion absent : comme avant.
-- Interne, sur la table du module et non en locale (ce fichier est au plafond de 200 registres de Luau) :
-- Motion (Shared/ClientMotion ou nil).
StoreHeistService.A595 = (function(): { Motion: any }
	local f = Features :: any
	local isDev = false
	pcall(function()
		isDev = (require(Shared.Config.ProductIds) :: any).IsDev == true
	end)
	local motion: any = nil
	if f.ShutterClientMotion == true or (f.ShutterClientMotionDev == true and isDev) then
		local ok, module = pcall(function(): any
			return require(Shared:FindFirstChild("ClientMotion") :: any) :: any
		end)
		motion = if ok and type(module) == "table" then module else nil
	end
	return {
		Motion = motion,
	}
end)()

-- L-616 (Cantin, 05/12 : braquage sous surveillance ; Features.StoreStealth / StoreStealthDev, avec GuardAlert) : sur la
-- table du module (plafond de 200 registres). Allumé :
--   - le chrono HEIST ne sert plus qu'à entrer : à sa fin, plus de vigile pour qui est dedans (chronoEnd, chrono repris
--     après une cinématique) ; sorti les mains vides sans avoir été repéré, personne ne le poursuit (ChaseOnEmptyExit) ;
--   - la vitrine ne se reconstruit pas tant qu'un intrus vivant est dans Bounds (Occupied, WindowService) ; une
--     déconnexion ou une réapparition libère sa place (Entered vidé) ;
--   - pas d'ouverture de colis sous la lampe d'un vigile de jour (Lit = GuardService.IsInGuardLight ; message
--     Guards.Stealth.OpenLitMessage, au plus un par NoticeInterval s) ;
--   - à la fin de la cinématique, Grace (GuardService.SetCarryGrace) juste avant la prise d'office ;
--   - attribut StealthStore (StoreId) sur le Player entré et dans Bounds, lu par StealthController (image assombrie).
-- Coupé : exactement comme avant (attribut retiré).
StoreHeistService.Stealth = (function(): any
	local f = Features :: any
	local isDev = false
	pcall(function()
		isDev = (require(Shared.Config.ProductIds) :: any).IsDev == true
	end)
	local cfg: any = nil
	pcall(function()
		cfg = (require(Shared.Config.Guards) :: any).Stealth
	end)
	local on = function(): boolean
		local alert = f.GuardAlert == true or (f.GuardAlertDev == true and isDev)
		local stealth = f.StoreStealth == true or (f.StoreStealthDev == true and isDev)
		return alert and stealth and cfg ~= nil
	end
	return {
		On = on,
		Config = cfg,
		Lit = nil :: any, -- GuardService.IsInGuardLight(player, storeModel) -> boolean (Init)
		Grace = nil :: any, -- GuardService.SetCarryGrace(player) (Init)
		Notice = setmetatable({}, { __mode = "k" }) :: any, -- [Player] = os.clock du dernier message
		Attribute = "StealthStore",
	}
end)()

-- L-635 (Clément 07/12, réponse C à L-618 ; Features.StoreNoLateEntry / StoreNoLateEntryDev) : sur la table du module
-- (plafond de 200 registres). Allumé : après le chrono, plus aucun nouveau joueur n'entre, même vitrine cassée et intrus
-- dedans (retire le point (3) de L-616) ; le refusé est fermé pour lui (Locked, rideau local) jusqu'à la réouverture.
-- Lu à chaque entrée (stepEntries ; LiveFeatures.Hot). Coupé : exactement comme avant.
StoreHeistService.NoLateEntry = (function(): () -> boolean
	local f = Features :: any
	local isDev = false
	pcall(function()
		isDev = (require(Shared.Config.ProductIds) :: any).IsDev == true
	end)
	return function(): boolean
		return f.StoreNoLateEntry == true or (f.StoreNoLateEntryDev == true and isDev)
	end
end)()

-- Cantin et Clément 14/12 (Features.NpcWindowRegen / …Dev ; Shared/NpcWindowRegen, Config/Shatter.NpcRegen) : sur la table
-- du module (plafond de 200 registres). Allumé (lu à chaque casse, reconstruction, fermeture et rideau local) :
--   - à la casse (RegenSchedule) : attribut WindowRegenAt du magasin (heure serveur de la fin du décompte, lu par
--     NpcGlassController), et la vitrine est refaite (WindowService.Rebuild, PV pleins) NpcRegen.Seconds s après, quel que
--     soit le chrono, l'état du magasin ou ses vigiles ; ceux qui étaient fermés pour ce magasin (Locked) y rentrent ;
--   - casse d'un magasin encore ouvert (intrus resté dedans après la vitrine refaite) : nouveau chrono (openStore) ;
--   - le vrai rideau ne tombe plus (closeStore, lowerWhenClear) et le rideau local du voleur n'est plus publié
--     (ClosedStores) : la règle du serveur (pas de retour pour celui qui est sorti tant que la vitrine est cassée) reste ;
--   - à la reconstruction (RegenRebuilt) : ni fermeture, ni sortie forcée, ni rideau ; rouvert pour tous (Locked vidé) ; un
--     joueur pris dans la vitre est posé du côté où il allait (NpcWindowRegen.Unstick). Le magasin se ferme ensuite comme
--     avant : chrono fini, plus personne dedans, aucune ouverture en cours.
-- Coupé, ou Shared/NpcWindowRegen absent (faux arbre d'un banc) : exactement comme avant (WindowRegenAt jamais posé).
StoreHeistService.Regen = (function(): any
	local ok, module = pcall(function(): any
		return require(Shared:FindFirstChild("NpcWindowRegen") :: any) :: any
	end)
	local found: any = if ok and type(module) == "table" then module else nil
	return {
		Module = found,
		Attribute = "WindowRegenAt",
		On = function(): boolean
			return found ~= nil and found.On() == true
		end,
	}
end)()

-- Cantin 16/12 (lot C, point 5 ; Features.StoreReentryFree / …Dev, avec NpcWindowRegen) : « on casse, on entre, on ressort,
-- et en rentrant on est téléporté dehors ». Allumé : sortir du magasin ne le ferme plus pour ce joueur (plus de Locked
-- "Closed" à la sortie, donc plus de sortie forcée par stepLocks) ; tant que la vitrine est cassée, il entre et ressort
-- librement, avec ou sans objet. Sorti, il n'est plus en braquage ici (comme fermé pour lui avant : otherHeist, chrono
-- caché) jusqu'à ce qu'il rentre : ReentryOut. Chrono, poursuite à la sortie sans objet (ChaseOnEmptyExit), entrée
-- refusée après le chrono (StoreNoLateEntry) et fermeture à la capture : inchangés. Une casse vide ReentryOut et Locked
-- (RegenSchedule). Sur la table du module (plafond de 200 registres). Lu à chaque appel. Coupé ou NpcWindowRegen coupé :
-- exactement comme avant.
StoreHeistService.ReentryFree = (function(): () -> boolean
	local ok, live = pcall(function(): any
		return require(Shared.LiveFeatures)
	end)
	return function(): boolean
		return ok and type(live) == "table" and live.On("StoreReentryFree") == true and StoreHeistService.Regen.On()
	end
end)()
-- Cantin 21/12 (Features.NpcCatchRepair / …Dev, avec NpcWindowRegen) : attrapé DANS le magasin, il en est sorti après le
-- coup (Balance.Guard.CatchStunDuration s) et la vitrine est refaite dans le même pas, si c'est encore la même casse
-- (recassée par un autre joueur entre-temps : laissée cassée). Avant : elle restait cassée jusqu'aux 10 s et stepLocks le
-- ressortait à chaque entrée. Personne d'autre n'est sorti (RegenRebuilt). Une capture est suivie à part de Locked :
-- une vitrine refaite pendant le coup (unlockAll) n'annule plus sa sortie. Sur la table du module (plafond de 200 registres).
-- Coupé : rien n'est noté, exactement comme avant.
StoreHeistService.CatchRepair = (function(): any
	local ok, live = pcall(function(): any
		return require(Shared.LiveFeatures)
	end)
	return {
		Attribute = "WindowRepairAt", -- sur le magasin : heure serveur de la réparation, lue par WindowRepairController (ouvriers)
		Pending = setmetatable({}, { __mode = "k" }) :: any, -- [store] = { [Player] = { At = os.clock(), RegenAt = casse } }
		On = function(): boolean
			return ok and type(live) == "table" and live.On("NpcCatchRepair") == true and StoreHeistService.Regen.On()
		end,
	}
end)()
-- Cantin 17/12 tard (Features.EventLootSofter) : réglage Config/ArmoredVan.V2.Softer s'il est allumé, sinon nil. Sur la table
-- du module (plafond de 200 registres). Lu à chaque ouverture d'un colis de rayon d'événement.
StoreHeistService.EventSofter = (function(): () -> any
	local ok, live = pcall(function(): any
		return require(Shared.LiveFeatures)
	end)
	local okCfg, cfg = pcall(function(): any
		return require(Shared.Config.ArmoredVan)
	end)
	return function(): any
		if not (ok and type(live) == "table" and live.On("EventLootSofter") == true) then
			return nil
		end
		return if okCfg and type(cfg) == "table" and type(cfg.V2) == "table" then cfg.V2.Softer else nil
	end
end)()
-- Luck P3 (Cantin 18/12 ; Features.LuckP3 / LuckP3Dev, éteints ; Shared/LuckP3, Config/LuckP3) : la règle de la Luck
-- déterministe des colis de rayon de magasin si elle est allumée, sinon nil (module absent d'un faux arbre : nil aussi). Sur
-- la table du module (plafond de 200 registres). Lu au début de chaque ouverture (startReveal).
StoreHeistService.LuckP3 = (function(): () -> any
	local ok, rule = pcall(function(): any
		return require(Shared.LuckP3)
	end)
	return function(): any
		return if ok and type(rule) == "table" and rule.On() == true then rule else nil
	end
end)()
-- 22/12 (Features.HeistFixes2212 / …Dev, lu à chaque appel) : corrections du vol (rayon d'événement retiré pendant une
-- ouverture : _EndEventStore ; objet doublé par un portage à moitié inscrit : UndoCarry). Sur la table du module (plafond de
-- 200 registres). Coupé : exactement comme avant.
StoreHeistService.FixesOn = (function(): () -> boolean
	local ok, live = pcall(function(): any
		return require(Shared.LiveFeatures)
	end)
	return function(): boolean
		return ok and type(live) == "table" and live.On("HeistFixes2212") == true
	end
end)()
-- CarryService.StartCarry a planté pour `player` : s'il a eu le temps d'inscrire le portage de `payload`, il est défait
-- avant que l'appelant repose l'objet sur le rayon (sinon deux exemplaires). À appeler une fois outItems[payload] vidé :
-- l'objet ne revole pas de lui-même.
StoreHeistService.UndoCarry = function(player: Player, payload: any)
	if StoreHeistService.FixesOn() and CarryService.GetPayload(player) == payload then
		local ok, err = pcall(function()
			CarryService.FailNoDrop(player, "StartCarryError")
		end)
		if not ok then
			warn(`[StoreHeistService] CarryService.FailNoDrop après une erreur de StartCarry : {err}`)
		end
	end
end
-- [store] = { [Player] = true } : sortis librement (StoreReentryFree), plus en braquage ici tant qu'ils ne rentrent pas.
StoreHeistService.ReentryOut = setmetatable({}, { __mode = "k" }) :: any
StoreHeistService.IsOut = function(store: any, player: Player): boolean
	local out = StoreHeistService.ReentryOut[store]
	return out ~= nil and out[player] == true
end

-- Audit 13/12 n° 10 (Features.UnboxFullInventoryGuard / …Dev) : sur la table du module (plafond de 200 registres).
-- Allumé : un colis (rayon PNJ, ou rayon d'événement : camion, fourgon, Fortune Tower) ne s'ouvre pas quand l'inventaire
-- d'objets du joueur est plein, au début comme à la fin du maintien d'OpenShelfBox : l'objet sorti n'y entrerait pas à
-- l'arrivée en zone safe (même contrôle qu'UnboxService.stowItem, DisplayService.HasInventoryRoom) et serait perdu.
-- Message Message (V0, au style des refus de PvPService), au plus un par NoticeInterval s. DisplayService chargé au premier
-- appel (pas de require croisé au chargement) ; absent (faux arbre d'un banc) ou contrôle en erreur : ouverture permise,
-- comme avant. Lu à chaque ouverture. Coupé : exactement comme avant.
StoreHeistService.FullGuard = (function(): any
	local okLive, live = pcall(function(): any
		return require(Shared.LiveFeatures)
	end)
	local display: any = nil
	local tried = false
	local guard = {
		Message = "Your inventory is full: make room before opening a box.",
		NoticeInterval = 3, -- V0, comme Balance.Heist.OneAtATimeCooldown : un seul message pour le début et la fin du maintien
		Notice = setmetatable({}, { __mode = "k" }) :: any, -- [Player] = os.clock du dernier message
	}
	-- true : ouverture refusée (inventaire plein ; message envoyé au plus un par NoticeInterval s). false : rien à dire.
	function guard.Refuse(player: Player): boolean
		if not (okLive and type(live) == "table" and live.On("UnboxFullInventoryGuard") == true) then
			return false
		end
		if not tried then
			tried = true
			local module = script.Parent:FindFirstChild("DisplayService")
			if module and module:IsA("ModuleScript") then
				local ok, result = pcall(require, module)
				if ok and type(result) == "table" and type(result.HasInventoryRoom) == "function" then
					display = result
				end
			end
		end
		if display == nil then
			return false
		end
		local ok, room = pcall(display.HasInventoryRoom, player)
		if not ok or room ~= false then
			return false
		end
		local t = os.clock()
		if t - (guard.Notice[player] or -math.huge) >= guard.NoticeInterval then
			guard.Notice[player] = t
			Net.Server.Notify:Fire(player, guard.Message, require(Shared.InventoryFullAlert).KindFor("Warning")) -- L-842
		end
		pcall(function() (require(Shared.Friction) :: any).Blocked(player, "BagFull") end) -- L-1048
		return true
	end
	return guard
end)()

-- 05/12 (Cantin : « les colis des camions doivent avoir un ui de luck pareil que selon leur zones comme tous les autres
-- colis, juste il n'y a pas l'anim » ; Features.TruckBoxZoneLuck / TruckBoxZoneLuckDev, avec ZoneLuckScale) : sur la table
-- du module (plafond de 200 registres). ZoneFor(store, box) : la zone de l'échelle d'affichage de la luck d'un colis de
-- rayon d'événement à une seule zone d'objets (camion, fourgon ; pas le coffre de la Fortune Tower, ItemZones), la même
-- règle que la cinématique d'un colis de rayon (startReveal) : zone « ZONE N » du colis, sinon celle du rayon. nil :
-- interrupteur coupé, ZoneLuckScale coupé ou absent, magasin PNJ, zone illisible. startOpening la pose sur le colis
-- (ShelfOpenState.LuckZoneAttribute) ; le client n'en fait qu'un affichage, la chance tirée ne change pas. Lu à chaque
-- ouverture (LiveFeatures.Hot).
StoreHeistService.TruckLuck = (function(): any
	local f = Features :: any
	local isDev = false
	pcall(function()
		isDev = (require(Shared.Config.ProductIds) :: any).IsDev == true
	end)
	local scale: any = nil
	local module = Shared:FindFirstChild("ZoneLuckScale")
	if module ~= nil then
		local ok, result = pcall(require, module :: any)
		scale = if ok and type(result) == "table" then result else nil
	end
	return {
		On = function(): boolean
			return f.TruckBoxZoneLuck == true or (f.TruckBoxZoneLuckDev == true and isDev)
		end,
		ZoneFor = function(self: any, store: any, box: any): number?
			if not self.On() or scale == nil or not store.Event or store.ItemZones ~= nil then
				return nil
			end
			local ok, zone = pcall(function(): any
				return if scale.on() then scale.zone(box.Zone or store.Zone) else nil
			end)
			return if ok and type(zone) == "number" then zone else nil
		end,
	}
end)()

-- Cantin 13/12 (audit, décision n° 5 ; Features.VehicleBoxZoneRarity / VehicleBoxZoneRarityDev) : un colis du camion ou du
-- fourgon (drawShelfContent avec zonesOnly) ne donne que les raretés de sa zone, comme un rayon de magasin. Sur la table
-- du module (plafond de 200 registres). Lu à chaque tirage. Coupé : un Secret sort de toute zone (zone 6), comme avant.
StoreHeistService.VehicleZoneRarity = (function(): () -> boolean
	local f = Features :: any
	local isDev = false
	pcall(function()
		isDev = (require(Shared.Config.ProductIds) :: any).IsDev == true
	end)
	return function(): boolean
		return f.VehicleBoxZoneRarity == true or (f.VehicleBoxZoneRarityDev == true and isDev)
	end
end)()

-- Cantin 05/12 (Features.ShelfSight / ShelfSightDev) : Shared/ShelfSight, lu par reachRefusal (ouverture et prise refusées
-- à travers une étagère) ; sur la table du module (plafond de 200 registres). Module absent : nil, la distance seule.
StoreHeistService.Sight = (function(): any
	local ok, module = pcall(function(): any
		return require(Shared:FindFirstChild("ShelfSight") :: any) :: any
	end)
	return if ok and type(module) == "table" then module else nil
end)()
-- Cantin 11/12 (Features.BigItemPrompt) : Shared/BigItemPrompt, lu par reachRefusal (objet sorti énorme pris à la
-- distance de sa boîte) ; sur la table du module (plafond de 200 registres). Absent : la distance à l'emplacement.
StoreHeistService.Big = (function(): any
	local ok, module = pcall(function(): any
		return require(Shared:FindFirstChild("BigItemPrompt") :: any) :: any
	end)
	return if ok and type(module) == "table" then module else nil
end)()

-- L-604, suite (décision de Clément du 07/12 : « Lock pick, ce sont lors de l'ouverture du colis pour avoir plus de chance
-- lors de l'ouverture, pas après avoir l'item » ; valeurs de Cantin du 07/12 ; Features.LockpickOnOpen /
-- LockpickOnOpenDev) : crochetage pendant l'ouverture d'un colis de rayon de magasin PNJ ; sur la table du module
-- (plafond de 200 registres). Allumé, startReveal ne tire plus l'objet au lancement : la chance tirée est la base, une
-- série de tests de précision commence (Reveal/OpenPick : tirés et jugés par le serveur), et l'objet est tiré à sa fin
-- avec luck = base + 1,5 par test réussi, + 6 au plus (Shared/Lockpick.OpenLuck, Config/Lockpick.OnOpen).
--   Module  Reveal/OpenPick (nil : absent du faux arbre d'un banc, pas de crochetage) ;
--   Rule    Shared/Lockpick (OpenLuck) ;
--   On()    interrupteur allumé et modules présents, lu à chaque ouverture (LiveFeatures.Hot) ;
--   Wait(session), Resolve(session, why) : posées plus bas, après startReveal (Wait y est appelée, elle rend la main
--           jusqu'à la fin de la série ; Resolve la fait reprendre).
-- Coupé : aucun de ces chemins n'est pris, l'ouverture est exactement celle d'avant.
StoreHeistService.Pick = (function(): any
	local okModule, module = pcall(function(): any
		return require(script.Parent.Reveal.OpenPick) :: any
	end)
	local okRule, rule = pcall(function(): any
		return require(Shared.Lockpick) :: any
	end)
	local series: any = if okModule and type(module) == "table" and type(module.Start) == "function" then module else nil
	local luckRule: any = if okRule and type(rule) == "table" and type(rule.OpenLuck) == "function" then rule else nil
	local okLive, liveFeatures = pcall(function(): any
		return require(Shared.LiveFeatures) :: any
	end)
	local okSettings, settings = pcall(function(): any
		return require(Shared.Config.Lockpick) :: any
	end)
	return {
		Module = series,
		Rule = luckRule,
		-- L-953 suite QTE (Clément 17/12, V29-QTE/Raccord.md : « le film commence à la sortie du crochetage », le dernier gain
		-- se lit pendant le retour de la roue ; Cantin 17/12 tard : « le crochetage du colis empiète sur l'animation […] les
		-- deux se lancent en même temps » ; Features.UnboxV29Qte / UnboxV29QteDev, lu à la fin de chaque série) : secondes
		-- entre la fin de la série (dernière réussite, raté ou tour sans appui) et le tirage suivi de RevealStarted : le
		-- temps où la roue de l'ouvreur montre encore son résultat (Config/Lockpick.OnOpen.ResultHold) puis s'efface
		-- (Skin.FadeTime). Le film part une fois la roue fermée, plus dessous. Repris de la branche OpenPickFilmAfter
		-- (cb46dfe0, non fusionnée), sous l'interrupteur du candidat. Coupé, ou réglage illisible : 0, tirage tout de suite.
		FilmHold = function(): number
			if not (okLive and type(liveFeatures) == "table" and liveFeatures.On("UnboxV29Qte") == true) then
				return 0
			end
			local onOpen: any = if okSettings and type(settings) == "table" then settings.OnOpen else nil
			local skin: any = if okSettings and type(settings) == "table" then settings.Skin else nil
			local hold = if type(onOpen) == "table" and type(onOpen.ResultHold) == "number" then onOpen.ResultHold else 0
			local fade = if type(skin) == "table" and type(skin.FadeTime) == "number" then skin.FadeTime else 0
			local total = hold + fade
			return if total == total and total > 0 and total < 10 then total else 0
		end,
		-- Cantin 18/12 (Features.LockpickSeriesEvent / …Dev ; étude luck-1812, ARBITRAGES.md point 7) : mesure d'une série de
		-- crochetage finie par ses tests (jamais une série coupée : joueur parti, colis retiré), pour régler les coefficients
		-- de la Luck sur de vraies données : événement LockpickSeries, valeur = réussites ; champs Level (tuile Box Luck, lue
		-- par le serveur), Device (annoncé par le client avec ses appuis, borné par le remote : Reveal/OpenPick.Device) et End
		-- (Picked, Miss ou Late, puis la zone). Mesure seule, aucun effet en jeu. Coupé, ou TelemetryService absent : rien.
		Measure = function(player: Player, hits: number, reason: string, zone: number)
			if not (okLive and type(liveFeatures) == "table" and liveFeatures.On("LockpickSeriesEvent") == true) then
				return
			end
			pcall(function()
				-- Cherché par son nom, à l'appel : pas de dépendance de chargement vers TelemetryService (qui dépend de ce service).
				local telemetry: any = (require :: any)(script.Parent:FindFirstChild("TelemetryService"))
				local module: any = StoreHeistService.Pick.Module
				local level = player:GetAttribute("Skill_BoxLuck")
				local device: string = "Unknown"
				if module ~= nil and type(module.Device) == "function" then
					device = (module.Device :: any)(player)
				end
				local ending = if reason == "Picked" or reason == "Miss" or reason == "Late" then reason else "Other"
				telemetry.LogEvent(player, "LockpickSeries", {
					`Level - {if type(level) == "number" and level == level then math.clamp(math.floor(level), 0, 10) else 0}`,
					`Device - {device}`,
					`End - {ending}_Z{zone}`,
				}, hits)
			end)
		end,
		On = function(): boolean
			local pick = StoreHeistService.Pick
			if pick.Module == nil or pick.Rule == nil then
				return false -- module absent, ou retiré par Init (remote LockpickPress inconnu)
			end
			local ok, on = pcall(pick.Module.On)
			return ok and on == true
		end,
		-- L-941 (Features.LockpickSkill) : ce joueur a le crochetage (niveau de la tuile Box Luck ≥ 1, lu par le serveur
		-- dans Reveal/OpenPick) ; coupé, ou module sans Allowed : toujours vrai, comme avant.
		Allowed = function(player: Player): boolean
			local pick = StoreHeistService.Pick
			if pick.Module == nil or type(pick.Module.Allowed) ~= "function" then
				return true
			end
			local ok, allowed = pcall(pick.Module.Allowed, player)
			return ok and allowed == true
		end,
	}
end)()

local stores: { [Instance]: Store } = {}
local eventStores: { [Instance]: Store } = {} -- vague 42 : rayons d'événement (AddEventShelf), hors des boucles des magasins
local storesById: { [string]: Store } = {}
local slotsById: { [string]: Slot } = {}
local holds: { [Player]: Hold } = {}
local openHolds: { [Player]: Hold } = {} -- maintiens d'ouverture d'un colis sur le rayon (L-112, Cantin 2026-11-13)
-- Objets sortis de leur magasin (L-112), par payload NPCItem (la table donnée à StartCarry, que CarryService
-- garde telle quelle). Vague 50 (a158) : plus de colis sorti fermé (outBoxes, payload NPCBox).
local outItems: { [any]: OutItem } = {}
local lastCallNotice: { [Player]: number } = {} -- dernier Notify « les témoins appellent la police »
local witnessApi: WitnessApi? = nil -- WitnessService, s'il existe (Init)

local contentOverride: ContentOverride? = nil
local adminOverride: ContentOverride? = nil -- a527 : accroche admin (AdminService, ForceNextUnbox), appelée avant celle du tuto
local luckOverride: LuckOverride? = nil -- accroche du tuto (a107), voir SetLuckOverride
local lastRefusal: { [Player]: number } = {}
local lastGreedy: { [Player]: number } = {} -- dernier message « un seul braquage à la fois »
-- GuardService.GetReturningGuards, s'il existe (require protégé dans Init, comme OnGuardGone).
local returningGuards: ((store: Model) -> { BasePart })? = nil
-- GuardService.ChaseIntruder, s'il existe (Init) : le vigile sort à la fin du chrono (L-118).
local chaseIntruder: ((player: Player, store: Model) -> boolean)? = nil
-- GuardService.IsInSafeZone, s'il existe (Init) ; sans lui, personne n'est en zone safe (a157).
local inSafeZone: ((position: Vector3) -> boolean)? = nil
local templates: { [string]: Instance } = {} -- BOX_<Rareté> ou BOX_<Tier> trouvé, par nom
local templateSearched: { [string]: boolean } = {} -- cherché une fois par nom, trouvé ou non
local noticed: { [string]: boolean } = {}
local random = Random.new()
-- Vague 62 : cinématiques en cours, par joueur et par RevealId ; chronos repris
-- d'un ouvreur sans objet ; plafonds cassés ; StatsService.SetSpeedModifier (require protégé dans Init).
local reveals: { [Player]: Reveal } = {}
local revealsById: { [string]: Reveal } = {}
local revealCount = 0
local pausedChronos: { [Player]: PausedChrono } = {}
local ceilings: { [Store]: Ceiling } = {}
local setSpeedModifier: ((player: Player, key: string, multiplier: number?) -> ())? = nil

-- Outils ----------------------------------------------------------------------------------

-- Le magasin (ou le rayon d'événement, vague 42) est encore en jeu.
local function live(store: Store): boolean
	return stores[store.Model] == store or eventStores[store.Model] == store
end


local function log(message: string)
	if IS_STUDIO then
		print(`[StoreHeistService] {message}`)
	end
end

-- Avertissement écrit une seule fois par serveur (Config ou modèle mal formé).
local function warnOnce(key: string, message: string)
	if noticed[key] then
		return
	end
	noticed[key] = true
	warn(`[StoreHeistService] {message}`)
end

-- Cantin 06/12 (« le poids pour tous les colis du jeu » ; Features.WeightAllBoxes / WeightAllBoxesDev) : Prize/Weigh, le
-- tirage du poids commun à tous les colis ; sur la table du module (plafond de 200 registres). Module = Prize/Weigh
-- (nil : absent du faux arbre d'un banc, rollWeight garde alors son tirage direct). Fill(content, luck) : le contenu
-- d'un colis de rayon d'événement (camion, fourgon blindé, coffre sans taille garantie) ou de la pluie d'objets, que
-- l'ouverture d'avant laissait sans poids, reçoit le poids tiré avec la chance de son ouverture et la taille de ce
-- poids, comme un colis de rayon de magasin (startReveal). Interrupteur coupé, poids déjà là (taille garantie, choix
-- de l'admin) ou objet du tuto : rien n'est tiré, rien ne change. Lu à chaque ouverture (LiveFeatures.Hot).
StoreHeistService.BoxWeight = (function(): any
	local ok, module = pcall(function(): any
		return require(script.Parent.Prize.Weigh) :: any
	end)
	local weigh: any = if ok and type(module) == "table" and type(module.Forgotten) == "function" then module else nil
	return {
		Module = weigh,
		Fill = function(content: any, luck: number)
			if weigh == nil or content.Weight ~= nil then
				return
			end
			local def = Items.ById[content.ItemId]
			local okRoll, kg, sized = pcall(weigh.Forgotten, random, luck, def ~= nil and def.TutorialOnly == true, content.Mutation)
			if not okRoll then
				warnOnce("weight.forgotten", `Prize/Weigh.Forgotten a échoué ({kg}) : objet sans poids`)
			elseif kg ~= nil then
				content.Weight = kg
				content.Mutation = sized
			end
		end,
	}
end)()

-- a496 (règle de Cantin, 26/11 ; DisplaySize.Everywhere) : à l'ouverture dans le magasin PNJ, l'objet prend la plus grande
-- de sa taille par rareté et de celle de son poids, sans plafond (DisplayService.SizeScale, la formule du présentoir sans
-- la place physique). DisplayService est chargé au premier appel (pas de require croisé au chargement) ; absent ou sans
-- ces fonctions (bancs plus anciens) : la taille du poids, comme avant.
local sizeApiCache: any = nil
local sizeApiTried = false
local function sizeApi(): any
	if not sizeApiTried then
		sizeApiTried = true
		local module = script.Parent:FindFirstChild("DisplayService")
		if module and module:IsA("ModuleScript") then
			local ok, result = pcall(require, module)
			if ok and type(result) == "table" and type(result.RaritySizeEverywhere) == "function" and type(result.SizeScale) == "function" then
				sizeApiCache = result
			end
		end
	end
	return sizeApiCache
end

-- a496 : échelle relative (× l'échelle propre de `model`, pas encore mis à l'échelle) d'un objet de rareté `rarityId` qui
-- pèse `kg`, dont l'échelle du poids est `scale` (relative aussi) : jamais sous `scale`. Coupé ou en échec : `scale`.
local function everywhereScale(model: Instance?, rarityId: string, kg: number, scale: number): number
	local api = sizeApi()
	if api == nil or model == nil or not model:IsA("Model") then
		return scale
	end
	local ok, value = pcall(function(): number
		if api.RaritySizeEverywhere() ~= true then
			return scale
		end
		local base = (model :: Model):GetScale()
		return api.SizeScale(model, rarityId, kg, base * scale) / base
	end)
	return if ok and type(value) == "number" and value >= scale and value < math.huge then value else scale
end

-- Prise (ou ouverture, `remote` = "OpenShelfBox") refusée : signalée en Studio seulement (aide au
-- test), une ligne par seconde et par joueur.
local function refuse(player: Player, slotId: string, reason: string, remote: string?)
	if not IS_STUDIO then
		return
	end
	local now = os.clock()
	if now - (lastRefusal[player] or -math.huge) < 1 then
		return
	end
	lastRefusal[player] = now
	warn(`[StoreHeistService] {remote or "GrabItem"} de {player.Name} sur « {slotId} » refusé : {reason}`)
end

local function flat(v: Vector3): Vector3
	return Vector3.new(v.X, 0, v.Z)
end

-- Boîte orientée d'une pièce ou d'un modèle.
local function boxOf(object: PVInstance): (CFrame, Vector3)
	if object:IsA("BasePart") then
		return object.CFrame, object.Size
	end
	return (object :: Model):GetBoundingBox()
end

-- Étendue de la boîte (cf, size) le long de la direction unitaire `axis`.
local function extentAlong(cf: CFrame, size: Vector3, axis: Vector3): number
	return math.abs(cf.RightVector:Dot(axis)) * size.X
		+ math.abs(cf.UpVector:Dot(axis)) * size.Y
		+ math.abs(cf.LookVector:Dot(axis)) * size.Z
end

local function inside(part: BasePart, point: Vector3): boolean
	local p = part.CFrame:PointToObjectSpace(point)
	local h = part.Size / 2
	return math.abs(p.X) <= h.X and math.abs(p.Y) <= h.Y and math.abs(p.Z) <= h.Z
end

-- Distance de `point` au volume `part` (0 dedans).
local function distanceTo(part: BasePart, point: Vector3): number
	local p = part.CFrame:PointToObjectSpace(point)
	local h = part.Size / 2
	return Vector3.new(
		math.max(math.abs(p.X) - h.X, 0),
		math.max(math.abs(p.Y) - h.Y, 0),
		math.max(math.abs(p.Z) - h.Z, 0)
	).Magnitude
end

local function inMap(instance: Instance): boolean
	if not instance:IsDescendantOf(Workspace) then
		return false
	end
	local inbox = Workspace:FindFirstChild(INBOX_NAME)
	return inbox == nil or not instance:IsDescendantOf(inbox)
end

-- HumanoidRootPart d'un joueur vivant, ou nil.
local function rootOf(player: Player): (BasePart?, Humanoid?)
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

-- Tolérance de portée pendant un maintien (Cantin, 2026-11-14) : min(WalkSpeed × (ping + ReachLatencyPad),
-- plafond) studs, plafond = max(ReachToleranceMin, WalkSpeed × ReachToleranceSeconds). WalkSpeed lue sur le serveur (il la règle), ping mesuré par Roblox : rien du client.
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
-- Vague 51 (a165) : la même tolérance pour StealItem (PvPService, require protégé), sans la recopier.
StoreHeistService.ReachPad = reachPad

local function isCarrying(player: Player): boolean
	local ok, carrying = pcall(CarryService.IsCarrying, player)
	return ok and carrying == true
end

-- Déplace `target` sur la trajectoire path(alpha), alpha de 0 à 1 en `duration` s, à chaque
-- Heartbeat. Renvoie une fonction qui arrête le mouvement. `done` est appelé à l'arrivée.
local function animate(target: PVInstance, path: (alpha: number) -> CFrame, duration: number, done: (() -> ())?): () -> ()
	local started = os.clock()
	local connection: RBXScriptConnection? = nil
	local function stop()
		if connection then
			connection:Disconnect()
			connection = nil
		end
	end
	connection = RunService.Heartbeat:Connect(function()
		if target.Parent == nil then
			stop()
			return
		end
		local alpha = if duration > 0 then math.min((os.clock() - started) / duration, 1) else 1
		target:PivotTo(path(alpha))
		if alpha >= 1 then
			stop()
			if done then
				done()
			end
		end
	end)
	return stop
end

-- Tirage (serveur seulement) -----------------------------------------------------------------

-- Vague 76 (Cantin et Clément, 19/11) : rareté du colis d'un emplacement de rayon de la zone `zone`, tirée dans
-- ShelfBoxes.ZoneOdds[zone] (pourcentages) : plus de type de colis (Standard, Premium, Luxe) sur les rayons.
local function drawRarity(zone: number): string?
	local odds = ShelfBoxes.ZoneOdds[zone]
	if odds == nil then
		return nil
	end
	-- a486 (chance « R2 », OpenLuck.V2) : avec la chance du serveur, les raretés au-dessus de la plus basse de la zone
	-- sont multipliées par elle, prises sur la plus basse (note d'a479, 5.0 point 4) ; sans V2 ni chance : rien ne change.
	-- 01/12 (L-583) : stock commun du serveur, sans ouvreur : la chance du serveur entière (OpenLuck.ServerLuckFor(nil)) ;
	-- le contenu tiré à l'ouverture, lui, suit la chance de l'ouvreur (rien pour un compte restreint).
	local serverLuck = if OpenLuck.V2 then OpenLuck.Bought({ Server = Workspace:GetAttribute("ServerLuck") }) else 1
	if serverLuck > 1 then
		odds = OpenLuck.ShelfOdds(odds, Rarities.List, serverLuck) -- Luck P3 (18/12) : règle par cran allumée ; coupé : StockOdds, comme avant
	end
	local total = 0
	for _, rarity in Rarities.List do
		total += odds[rarity.Id] or 0
	end
	if total <= 0 then
		return nil
	end
	local roll = random:NextNumber() * total
	local last: string? = nil
	for _, rarity in Rarities.List do
		local weight = odds[rarity.Id] or 0
		if weight > 0 then
			last = rarity.Id
			if roll < weight then
				return rarity.Id
			end
			roll -= weight
		end
	end
	return last -- arrondi des nombres à virgule : la dernière rareté possible
end

-- Un objet au hasard parmi ceux de la zone et de la rareté (Items.Pick : plusieurs objets par case
-- au catalogue v2, jamais un objet TutorialOnly) ; un Secret, toutes zones. nil si la case est vide.
local function drawItem(zone: number, rarityId: string): string?
	local item = Items.Pick(zone, rarityId :: Rarities.RarityId, random)
	return if item then item.Id else nil
end

-- Mutation d'un objet sorti (DEV-131, L-084 point 3), tirée à la sortie (vague 32), jamais pour un objet
-- TutorialOnly (qu'aucun tirage ne donne : garde-fou). L'ancien tirage du contenu à la mise en rayon
-- (drawContent) est parti avec Features.ShelfOpen (vague 53).
-- Luck P3 (18/12) : `p3` (colis de rayon de magasin, interrupteur allumé : { Rule = Shared/LuckP3, Rarity, Mutation,
-- MutationFloor } de startReveal) : l'effet est tiré par la règle P3 avec la Luck des mutations de l'ouverture ; absent : comme avant.
-- Cantin 21/12 (Features.EventMutations) : puis celle de l'événement DISCO ou METEOR SHOWER (Mutations.WithEvent) ; coupé ou
-- sans événement : la même, aucun tirage en plus.
local function drawMutation(itemId: string, opener: Player?, p3: any): Mutations.Mutation?
	local item = Items.ById[itemId]
	if item == nil or item.TutorialOnly then
		return nil
	end
	if p3 ~= nil then
		return Mutations.WithEvent(random, p3.Rule.RollEffect(random, p3.Mutation, p3.MutationFloor))
	end
	-- a486 (chance « R2 », OpenLuck.V2) : les mutations d'effet × la chance du serveur (Config/Mutations.Roll).
	if OpenLuck.V2 then
		-- 01/12 (L-583) : celle qui pèse sur l'ouvreur (OpenLuck.ServerLuckFor : rien pour un compte restreint).
		local serverLuck = OpenLuck.Bought({ Server = OpenLuck.ServerLuckFor(opener) })
		if serverLuck > 1 then
			return Mutations.WithEvent(random, Mutations.Roll(random, serverLuck))
		end
	end
	return Mutations.WithEvent(random, Mutations.Roll(random))
end

-- Vague 76 : apparence d'un colis de rareté `rarity` sans modèle BOX_<Rareté> : l'ancien type de même temps de prise
-- (0,3 s Standard, 0,6 s Premium, 1 s Luxe), pour le modèle BOX_<Type> de Clément ou le bloc V0. Apparence seule.
local function lookOf(rarity: string): string
	local grab = ShelfBoxes.GrabTime(rarity)
	return if grab >= 1 then "Luxe" elseif grab >= 0.6 then "Premium" else "Standard"
end

-- Colis des rayons -----------------------------------------------------------------------------

-- Modèle `name` de Clément (BOX_<Rareté> ou BOX_<Tier>), cherché une fois par nom, ou nil.
local function boxTemplate(name: string): Instance?
	if templateSearched[name] then
		return templates[name]
	end
	templateSearched[name] = true
	local found: Instance? = nil
	for _, service in { ReplicatedStorage, ServerStorage } :: { Instance } do
		local assets = service:FindFirstChild(ASSETS_NAME)
		local candidate = if assets then assets:FindFirstChild(name, true) else nil
		if candidate and (candidate:IsA("Model") or candidate:IsA("BasePart")) then
			found = candidate
			break
		end
	end
	if found then
		templates[name] = found
	end
	return found
end

-- Bloc V0 : pivot en bas au centre (10.1), comme un BOX_* livré.
local function makeV0Box(rarity: string): Model
	local look = V0_LOOKS[lookOf(rarity)] or V0_LOOKS.Standard
	local size = look.Size
	local model = Instance.new("Model")
	local body = Instance.new("Part")
	body.Name = "Body"
	body.Size = size
	body.CFrame = CFrame.new(0, size.Y / 2, 0)
	body.Color = look.Color
	body.Material = look.Material
	body.TopSurface = Enum.SurfaceType.Smooth
	body.BottomSurface = Enum.SurfaceType.Smooth
	body.PivotOffset = CFrame.new(0, -size.Y / 2, 0)
	body.Parent = model
	model.PrimaryPart = body
	local trim = look.Trim
	if trim then
		local bands: { CFrame } = {}
		local bandSize: Vector3
		if look.Bands == 1 then
			-- bande de scellé sur le dessus, d'un bord à l'autre
			bandSize = Vector3.new(size.X + 0.04, 0.06, size.Z * 0.25)
			table.insert(bands, CFrame.new(0, size.Y + 0.01, 0))
		else
			-- deux cercles dorés autour de la caisse
			bandSize = Vector3.new(size.X + 0.08, size.Y * 0.12, size.Z + 0.08)
			table.insert(bands, CFrame.new(0, size.Y * 0.25, 0))
			table.insert(bands, CFrame.new(0, size.Y * 0.75, 0))
		end
		for index, cf in bands do
			local band = Instance.new("Part")
			band.Name = `Trim_{index}`
			band.Size = bandSize
			band.CFrame = cf
			band.Color = trim
			band.Material = if look.Bands == 2 then Enum.Material.Metal else Enum.Material.SmoothPlastic
			band.TopSurface = Enum.SurfaceType.Smooth
			band.BottomSurface = Enum.SurfaceType.Smooth
			band.Parent = model
		end
	end
	return model
end

-- Modèle d'un colis pour l'emplacement `slot`, avec son étiquette BB_Box : celui de la rareté `rarity` de la caisse,
-- tirée à la mise en rayon (BOX_<Rareté>, L-097 point 3), sinon l'ancien BOX_<Type> de même temps de prise (lookOf,
-- vague 76), sinon le bloc V0. Seul le modèle change : la rareté est la règle de jeu (prise, contenu).
-- Vague 32 : étiquette à la rareté seule, attribut BoxRarity ; jamais d'ItemId, de Rarity d'objet ni de
-- mutation sur le colis.
-- L-758 : `zone` (zone du colis : celle du rayon, ou du rayon d'événement) choisit BOX_Z<zone>_<Rareté> s'il existe.
local function makeBoxModel(slot: Slot, rarity: string, zone: number?): Model
	-- ce fichier sont à la limite des 200 variables locales : Shared/BoxModel est chargé ici, protégé (absent :
	-- faux arbre d'un banc, BOX_<Rareté>).
	local BoxModel: any = nil
	local loaded, module = pcall(function(): any
		return require(Shared.BoxModel)
	end)
	if loaded then
		BoxModel = module
	end
	local model: Model? = nil
	local template: Instance? = nil
	local modelZone: number? = nil
	if BoxModel then
		local picked: Instance?, pickedZone: number? = BoxModel.Pick(boxTemplate, zone, rarity)
		template, modelZone = picked, pickedZone
	else
		template = boxTemplate(BOX_PREFIX .. rarity)
	end
	if template == nil then
		template = boxTemplate(BOX_PREFIX .. lookOf(rarity))
	end
	if template then
		local clone = template:Clone() -- nil si le modèle n'est pas Archivable
		if clone then
			for _, descendant in clone:GetDescendants() do
				if descendant:IsA("LuaSourceContainer") then
					descendant:Destroy() -- jamais de script dans un colis (contrat)
				end
			end
			if clone:IsA("Model") then
				model = clone
			elseif clone:IsA("BasePart") then
				local wrapper = Instance.new("Model")
				clone.Parent = wrapper
				wrapper.PrimaryPart = clone
				model = wrapper
			end
		end
	end
	local box = model or makeV0Box(rarity)
	for _, descendant in box:GetDescendants() do
		if descendant:IsA("BasePart") then
			-- petit décor posé sur un rayon : ni collision, ni contact, ni requête (les rayons
			-- de ShelfBoxController et des vigiles le traversent)
			descendant.Anchored = true
			descendant.CanCollide = false
			descendant.CanTouch = false
			descendant.CanQuery = false
		end
	end
	-- Jamais « BOX_… » dans la map : ce nom est celui de l'asset (ContractChecker).
	box.Name = string.format(BOX_NAME_FORMAT, slot.Number)
	box.ModelStreamingMode = Enum.ModelStreamingMode.Atomic -- le colis et son étiquette arrivent ensemble
	box:SetAttribute(SLOT_ID_ATTRIBUTE, slot.Id)
	box:SetAttribute(SLOT_ATTRIBUTE, slot.Name)
	box:SetAttribute(ShelfOpenState.BoxRarityAttribute, rarity)
	if BoxModel and modelZone then
		box:SetAttribute(BoxModel.ZoneAttribute, modelZone) -- le client prend le même modèle à l'ouverture
	end
	CollectionService:AddTag(box, SHELF_BOX_TAG)
	local ok, label = pcall(CarryService.AttachBoxLabel, box, rarity, nil, nil)
	if not ok then
		warnOnce("label.error", `CarryService.AttachBoxLabel : {label}`)
	elseif label == nil then
		warnOnce(`label.{rarity}`, `colis {rarity} de {slot.Id} : aucune étiquette BB_Box posée (colis sans pièce ?)`)
	end
	return box
end

local function setLanded(box: ShelfBox, landed: boolean)
	box.Landed = landed
	box.Model:SetAttribute(LANDED_ATTRIBUTE, landed)
end

-- Arrête le vol d'un colis et retire son modèle.
local function discard(box: ShelfBox)
	local stop = box.StopFlight
	if stop then
		box.StopFlight = nil
		stop()
	end
	box.Model:Destroy()
end

-- Pose un colis sur le rayon vide `slot`, en vol depuis `from` s'il est donné. `rarity` : rareté de la
-- caisse (le contenu est tiré à la sortie, vague 32). a517 : `boxZone`, zone du colis connue à l'apparition (rayon
-- d'événement, EventSpot.Zone) : attribut BoxZone si elle est plus haute que celle du rayon (Shared/BoxZoneTag) ; un
-- rayon PNJ n'a que des colis de sa zone (rien à passer).
-- a530 (Cantin, 28/11) : l'objet d'un colis étiqueté est tiré dans la zone de l'étiquette (ShelfBox.Zone, reveal) ;
-- étiquette éteinte ou zone pas plus haute : aucune, l'objet sort de la zone du rayon comme avant.
local function placeBox(slot: Slot, rarity: string, from: Vector3?, boxZone: number?)
	local model = makeBoxModel(slot, rarity, boxZone or slot.Store.Zone)
	local tagZone: number? = nil
	if BoxZoneTag then
		local shown = BoxZoneTag.Shown(boxZone, slot.Store.Zone)
		tagZone = if type(shown) == "number" and Zones[shown] ~= nil then shown else nil
		model:SetAttribute(BoxZoneTag.Attribute, tagZone)
	end
	local box: ShelfBox = { Rarity = rarity, Model = model, Landed = false, StopFlight = nil, Zone = tagZone }
	local target = slot.Attachment.WorldCFrame
	slot.Box = box
	if from == nil then
		setLanded(box, true)
		model:PivotTo(target)
		model.Parent = slot.Store.Folder
		return
	end
	setLanded(box, false)
	local start: Vector3 = from
	local rotation = target.Rotation
	local finish = target.Position
	local distance = (finish - start).Magnitude
	local height = math.clamp(distance * FLIGHT_ARC, FLIGHT_ARC_MIN, FLIGHT_ARC_MAX)
	local duration = math.clamp(distance / FLIGHT_SPEED, FLIGHT_MIN_TIME, FLIGHT_MAX_TIME)
	model:PivotTo(CFrame.new(start) * rotation)
	model.Parent = slot.Store.Folder
	box.StopFlight = animate(model, function(alpha: number): CFrame
		local position = start:Lerp(finish, alpha) + Vector3.new(0, 4 * height * alpha * (1 - alpha), 0)
		return CFrame.new(position) * rotation
	end, duration, function()
		box.StopFlight = nil
		if slot.Box == box then
			model:PivotTo(target)
			setLanded(box, true)
		end
	end)
end

local function removeBox(slot: Slot)
	local box = slot.Box
	slot.Box = nil
	if box then
		box.Opening = nil -- L-112 : une ouverture en cours s'arrête là (sa sortie différée ne fait plus rien)
		discard(box)
	end
end

-- Objets sortis des colis (L-112) --------------------------------------------------------------------

-- Trajectoire du vol de retour vers un rayon (la même que celle d'un colis rendu, placeBox) : de `start`
-- à `target` en arc, et sa durée.
local function flightPath(start: Vector3, target: CFrame): ((alpha: number) -> CFrame, number)
	local rotation = target.Rotation
	local finish = target.Position
	local distance = (finish - start).Magnitude
	local height = math.clamp(distance * FLIGHT_ARC, FLIGHT_ARC_MIN, FLIGHT_ARC_MAX)
	local duration = math.clamp(distance / FLIGHT_SPEED, FLIGHT_MIN_TIME, FLIGHT_MAX_TIME)
	return function(alpha: number): CFrame
		local position = start:Lerp(finish, alpha) + Vector3.new(0, 4 * height * alpha * (1 - alpha), 0)
		return CFrame.new(position) * rotation
	end,
		duration
end

-- $/s de l'objet (attribut Income, pour BB_Item), comme une fois exposé (DisplayService) : Formulas.ItemIncome
-- (vague 76 : rareté, zone et rang de l'objet), mutation comprise.
-- Vague 62 : avec un poids (Content.Weight), le poids remplace la mutation de taille dans le revenu
-- (ItemWeight.IncomeFactor ; seule la mutation d'effet compte en plus).
local function itemIncome(zone: number, content: Content): number
	local base = if Items.ById[content.ItemId] then Formulas.ItemIncome(content.ItemId) else 0 -- vague 76 : rareté, zone, rang
	local weight = content.Weight
	if weight == nil then
		return Formulas.RoundIncome(base * Mutations.IncomeMultiplier(content.Mutation)) -- a493 : sans décimales
	end
	local mutation = content.Mutation
	local effect = Mutations.IncomeMultiplier(if mutation and mutation.Effect then { Effect = mutation.Effect } else nil)
	local ok, factor = pcall(ItemWeight.IncomeFactor, weight)
	local safe = if ok and type(factor) == "number" and factor >= 0 and factor < math.huge then factor else 1
	return Formulas.RoundIncome(base * effect * safe) -- a493 : sans décimales, comme la boutique
end

-- a286 (L-216 point 10, Features.HeistPartnerBonus) : prime au complice ------------------------------------
-- Joueurs entrés dans `store` pendant cette ouverture, sauf le porteur (relevés à la prise de l'objet).
local function partnersOf(store: Store, carrier: Player): { Player }?
	local list: { Player } = {}
	for other in store.Helpers do
		if other ~= carrier then
			table.insert(list, other)
		end
	end
	return if #list > 0 then list else nil
end

-- HubService (amis) et DataService (argent), chargés à la demande : ce service ne les demande pas au
-- démarrage (bancs à arbre partiel, ordre de chargement) ; absent = pas de prime.
local function partnerApi(name: string): any
	local module = script.Parent:FindFirstChild(name)
	if module == nil or not module:IsA("ModuleScript") then
		return nil
	end
	local ok, api = pcall(require, module)
	return if ok then api else nil
end

-- Objet `out` rangé en base par `carrier` : chaque ami du porteur entré dans le magasin pendant la même
-- ouverture reçoit Balance.Heist.PartnerBonusSeconds s du revenu de l'objet (une seule fois par objet).
local function payPartners(carrier: Player, out: OutItem)
	local partners = out.Partners
	if Features.HeistPartnerBonus ~= true or partners == nil then
		return
	end
	local amount = math.floor(itemIncome(out.Slot.Store.Zone, out.Info.Content) * Balance.Heist.PartnerBonusSeconds)
	if amount <= 0 then
		return
	end
	local hub = partnerApi("HubService")
	local data = partnerApi("DataService")
	if hub == nil or data == nil or hub.AreFriends == nil then
		return
	end
	for _, partner in partners do
		if partner.Parent ~= Players or not (hub :: any).AreFriends(carrier, partner) then
			continue
		end
		if (data :: any).AddCash(partner, amount) ~= nil then
			local telemetry = if Features.Analytics then partnerApi("TelemetryService") else nil -- a414 : prime comptée
			if telemetry and telemetry.LogEconomy then
				pcall(telemetry.LogEconomy, partner, "HeistBonus", amount, "Partner")
			end
			local Format = require(Shared.Format) -- a291 : chargé ici, pas au démarrage
			Net.Server.Notify:Fire(partner, string.format(Balance.Heist.PartnerBonusMessage, Format.money(amount)), "Success")
			log(`prime au complice : {partner.Name} reçoit {amount} (objet {out.Info.Content.ItemId} de {carrier.Name}, {out.Slot.Store.Id})`)
		end
	end
end

-- Bloc V0 d'un objet : pivot en bas au centre (10.1), comme un ITM_* livré.
local function makeV0Item(color: Color3): Model
	local model = Instance.new("Model")
	local root = Instance.new("Part")
	root.Name = "Root"
	root.Size = V0_ITEM_SIZE
	root.CFrame = CFrame.new(0, V0_ITEM_SIZE.Y / 2, 0)
	root.Color = color
	root.Material = Enum.Material.SmoothPlastic
	root.TopSurface = Enum.SurfaceType.Smooth
	root.BottomSurface = Enum.SurfaceType.Smooth
	root.PivotOffset = CFrame.new(0, -V0_ITEM_SIZE.Y / 2, 0)
	root.Parent = model
	model.PrimaryPart = root
	return model
end

-- Modèle de l'objet sorti sur l'emplacement `slot` : copie de ITM_<ItemId> de Clément (cherchée comme
-- les BOX_*), sinon le bloc V0 à la couleur de sa rareté ; à l'échelle de sa mutation de taille (comme
-- sur un présentoir) ; tag et attributs du contrat (Shared/ShelfOpenState, voir l'en-tête). Ni BB_Item
-- ni halo ici : le client les pose d'après les attributs.
local function makeItemModel(slot: Slot, info: ItemInfo): Model
	local content = info.Content
	local def = Items.ById[content.ItemId]
	local rarity = Rarities.ById[content.Rarity]
	local model: Model? = nil
	local template = if def then boxTemplate(def.Asset) else nil
	if template then
		local clone = template:Clone() -- nil si le modèle n'est pas Archivable
		if clone then
			for _, descendant in clone:GetDescendants() do
				if descendant:IsA("LuaSourceContainer") then
					descendant:Destroy() -- jamais de script dans un objet (contrat 10.4)
				end
			end
			if clone:IsA("Model") then
				model = clone
			elseif clone:IsA("BasePart") then
				local wrapper = Instance.new("Model")
				clone.Parent = wrapper
				wrapper.PrimaryPart = clone
				model = wrapper
			end
		end
	end
	local object = model or makeV0Item(if rarity then rarity.Color else Color3.new(1, 1, 1))
	for _, descendant in object:GetDescendants() do
		if descendant:IsA("BasePart") then
			-- posé sur un rayon comme un colis : ni collision, ni contact, ni requête
			descendant.Anchored = true
			descendant.CanCollide = false
			descendant.CanTouch = false
			descendant.CanQuery = false
		end
	end
	-- Vague 62 : avec un poids, la taille vient du poids (ItemWeight.ScaleFor), plus de la mutation de taille.
	local scale = Mutations.Scale(content.Mutation)
	local weight = content.Weight
	if weight ~= nil then
		local ok, value = pcall(ItemWeight.ScaleFor, weight)
		scale = if ok and type(value) == "number" and value > 0 and value < math.huge then value else 1
		-- a496 (Cantin, 26/11) : au moins la taille par rareté, comme à la révélation (même échelle que RevealStarted)
		scale = everywhereScale(object, content.Rarity, weight, scale)
	end
	if scale ~= 1 then
		-- a491 (L-429 point 1, bug d'échelle) : à partir de l'échelle propre du modèle livré (3,57 pour 37 objets du lot
		-- Meshy) ; un modèle à l'échelle 1 : rien ne change. Échelle illisible (faux modèle) : 1.
		local okBase, base = pcall(function(): number
			return object:GetScale()
		end)
		if okBase and type(base) == "number" and base > 0 and base < math.huge then
			scale *= base
		end
		local ok, problem = pcall(object.ScaleTo, object, scale)
		if not ok then
			warnOnce(`scale.{content.ItemId}`, `{content.ItemId} : Model:ScaleTo({scale}) a échoué ({problem}), taille normale`)
		end
	end
	-- Jamais « ITM_… » dans la map : ce nom est celui de l'asset (ContractChecker).
	object.Name = string.format(ITEM_NAME_FORMAT, slot.Number)
	object.ModelStreamingMode = Enum.ModelStreamingMode.Atomic
	local mutation = content.Mutation
	object:SetAttribute(SLOT_ID_ATTRIBUTE, slot.Id)
	object:SetAttribute(SLOT_ATTRIBUTE, slot.Name)
	object:SetAttribute(ShelfOpenState.BoxRarityAttribute, info.BoxRarity) -- vague 76 : temps de prise (HeistController)
	object:SetAttribute(ITEM_ID_ATTRIBUTE, content.ItemId)
	object:SetAttribute(RARITY_ATTRIBUTE, content.Rarity)
	object:SetAttribute(MUTATION_SIZE_ATTRIBUTE, if mutation then mutation.Size else nil)
	object:SetAttribute(MUTATION_EFFECT_ATTRIBUTE, if mutation then mutation.Effect else nil)
	object:SetAttribute(INCOME_ATTRIBUTE, itemIncome(slot.Store.Zone, content))
	object:SetAttribute(WEIGHT_ATTRIBUTE, weight) -- vague 62 : absent dans l'ancien déroulé
	object:SetAttribute(ShelfOpenState.LuckAttribute, info.Luck)
	object:SetAttribute(ShelfOpenState.ReservedByAttribute, info.OpenerId)
	object:SetAttribute(ShelfOpenState.ReservedUntilAttribute, info.ReservedUntilServer)
	CollectionService:AddTag(object, ShelfOpenState.ItemTag)
	return object
end

local function setItemLanded(item: ShelfItem, landed: boolean)
	item.Landed = landed
	item.Model:SetAttribute(LANDED_ATTRIBUTE, landed)
end

-- Arrête le vol d'un objet et retire son modèle.
local function discardItem(item: ShelfItem)
	local stop = item.StopFlight
	if stop then
		item.StopFlight = nil
		stop()
	end
	item.Model:Destroy()
end

-- Pose l'objet `info` sur le rayon vide `slot`, à la place de son colis, tourné comme le ShelfSlot ; en
-- vol depuis `from` s'il est donné (objet qui revient).
local function placeItem(slot: Slot, info: ItemInfo, from: Vector3?)
	local model = makeItemModel(slot, info)
	local item: ShelfItem = { Info = info, Model = model, Landed = false, StopFlight = nil }
	local target = slot.Attachment.WorldCFrame
	slot.Item = item
	if from == nil then
		setItemLanded(item, true)
		model:PivotTo(target)
		model.Parent = slot.Store.Folder
		return
	end
	setItemLanded(item, false)
	local start: Vector3 = from
	local path, duration = flightPath(start, target)
	model:PivotTo(path(0))
	model.Parent = slot.Store.Folder
	item.StopFlight = animate(model, path, duration, function()
		item.StopFlight = nil
		if slot.Item == item then
			model:PivotTo(target)
			setItemLanded(item, true)
		end
	end)
end

local function removeItem(slot: Slot)
	local item = slot.Item
	slot.Item = nil
	if item then
		discardItem(item)
	end
end

-- Nombre d'ouvertures en cours dans le magasin.
local function openingCount(store: Store): number
	local count = 0
	for _, slot in store.Slots do
		local box = slot.Box
		if box ~= nil and box.Opening ~= nil then
			count += 1
		end
	end
	return count
end

-- Une ouverture est en cours dans le magasin, ou un objet sorti y est encore réservé à son ouvreur :
-- le rideau ne tombe pas et le remplissage attend (voir l'en-tête).
local function storeBusy(store: Store): boolean
	local now = os.clock()
	for _, slot in store.Slots do
		local box, item = slot.Box, slot.Item
		if box ~= nil and box.Opening ~= nil then
			return true
		end
		if item ~= nil and now < item.Info.ReservedUntil then
			return true
		end
	end
	return false
end

-- `player` attend ici la sortie d'un colis qu'il a ouvert, ou l'objet qu'il a sorti lui est encore
-- réservé : magasin fermé, il n'est pas sorti du magasin et peut encore prendre son objet.
local function hasClaim(store: Store, player: Player): boolean
	local now = os.clock()
	local userId = player.UserId
	for _, slot in store.Slots do
		local box, item = slot.Box, slot.Item
		local opening = if box then box.Opening else nil
		if opening ~= nil and opening.ByUserId == userId then
			return true
		end
		if item ~= nil and item.Info.OpenerId == userId and now < item.Info.ReservedUntil then
			return true
		end
	end
	return false
end

-- Le « ? » des témoins du magasin se vide (WitnessService.Calm : tous les témoins du magasin, donc
-- seulement quand plus aucune ouverture n'y est en cours).
local function calmWitnesses(store: Store)
	local api = witnessApi
	if api == nil or store.Event then
		return
	end
	local ok, err = pcall(api.Calm, store.Model)
	if not ok then
		warn(`[StoreHeistService] WitnessService.Calm({store.Id}) : {err}`)
	end
end

local function cancelHolds(store: Store)
	for player, hold in holds do
		if hold.Slot.Store == store then
			holds[player] = nil
		end
	end
	for player, hold in openHolds do
		if hold.Slot.Store == store then
			openHolds[player] = nil
		end
	end
end

-- Vague 71 (a239, L-216 point 4) : annonce à tout le serveur quand un colis de Unbox.NightBoxMinRarity ou plus
-- apparaît sur un rayon la nuit (attribut NightPhase = "Night" du Workspace, posé par NightCycleService avant
-- RefillAll ; aussi un magasin rempli à sa fermeture pendant la nuit). Les colis apparus en NightBoxGroupDelay s
-- partent en une seule annonce (Notify Unbox.AnnounceKind, à tous). Rayons d'événement exclus.
local NIGHT_PHASE_ATTRIBUTE = "NightPhase" -- NightCycleService (comme HudController et SkyController)
type NightBox = { Store: Store, Rarity: Rarities.Rarity }
local nightBoxes: { NightBox } = {}
local nightBatch = false -- a254 : le paquet en cours est-il de nuit

-- Nom anglais du magasin (Config/Zones.Stores, par son Id ou par le nom STORE_Z<n>_<Id> du modèle), sinon « Zone N ».
local function storeDisplayName(store: Store): string
	local zone = Zones[store.Zone]
	local rest = string.match(store.Model.Name, "^STORE_Z%d+_(.+)$")
	if zone then
		for index, id in zone.StoreIds do
			if store.Id == id or rest == id or (rest ~= nil and string.sub(rest, 1, #id + 1) == `{id}_`) then
				local name = zone.Stores[index]
				if name then
					return name
				end
			end
		end
	end
	return `Zone {store.Zone}`
end

local function flushNightBoxes()
	local list = nightBoxes
	nightBoxes = {}
	local night = nightBatch
	local best = list[1]
	if best == nil then
		return
	end
	for _, entry in list do
		if entry.Rarity.Order > best.Rarity.Order then
			best = entry
		end
	end
	Announce.boxes(best.Rarity, storeDisplayName(best.Store), best.Store.Zone, #list, night) -- a254 : UI_Announce (repli Notify)
	log(`annonce {if night then "de nuit" else "de jour"} : {#list} colis, {best.Rarity.Id} à {storeDisplayName(best.Store)}`)
end

local function noteNightBoxes(store: Store)
	-- a254 : de jour aussi, à partir de Config/Announce.DayBoxMinRarity (nil : coupée).
	local night = Workspace:GetAttribute(NIGHT_PHASE_ATTRIBUTE) == "Night"
	if (night or StoreHeistService._QuietFill) and Announce.dawnBoxes() then
		return -- a457 (L-335 point 2) : les colis de la nuit sont annoncés au lever du jour (announceDawnBoxes)
	end
	local minimumId = if not night then Announce.dayBoxMinRarity() elseif Unbox.NightBoxAnnounce == true then Unbox.NightBoxMinRarity else nil
	local minimum = if minimumId then Rarities.ById[minimumId] else nil
	if store.Event or minimum == nil then
		return
	end
	local first = #nightBoxes == 0
	if first then
		nightBatch = night
	end
	for _, slot in store.Slots do
		local box = slot.Box
		local rarity = if box then Rarities.ById[box.Rarity] else nil
		if rarity and rarity.Order >= minimum.Order then
			table.insert(nightBoxes, { Store = store, Rarity = rarity })
		end
	end
	if first and #nightBoxes > 0 and StoreHeistService._NightFlushHeld == nil then
		task.delay(math.max(Unbox.NightBoxGroupDelay, 0), flushNightBoxes)
	end
end

-- T-506 (NightFreezeFix ; RefillAll avec `window`) : jeton du remplissage réparti en cours, qui tient l'annonce des colis
-- de nuit (noteNightBoxes n'en lance pas) ; nil : aucun. Sur la table du module (plafond de 200 registres).
StoreHeistService._NightFlushHeld = nil :: number?
-- Fin (ou arrêt) du remplissage `token` parti à `startedAt` (os.clock) : l'annonce tenue part au même moment qu'avant
-- (Unbox.NightBoxGroupDelay s après le début), ou tout de suite si ce délai est passé. Sans effet pour un autre jeton.
StoreHeistService._ReleaseNightFlush = function(token: number, startedAt: number)
	if StoreHeistService._NightFlushHeld ~= token then
		return
	end
	StoreHeistService._NightFlushHeld = nil
	if #nightBoxes > 0 then
		task.delay(math.max(Unbox.NightBoxGroupDelay - (os.clock() - startedAt), 0), flushNightBoxes)
	end
end

-- a457 (L-335 point 2, Clément 24/11 ; Features.DawnBoxAnnounce / DawnBoxAnnounceDev) : au lever du jour (NightPhase
-- quitte "Night"), une seule annonce, Config/Announce.DawnBoxHold s (5) : la caisse la plus rare encore posée sur un rayon,
-- à partir de Unbox.NightBoxMinRarity (à égalité, la zone la plus loin), « A LEGENDARY box is in Zone 6! ». Aucune
-- caisse assez rare : rien. Rayons d'événement exclus.
local function announceDawnBoxes()
	local minimum = if Unbox.NightBoxAnnounce == true then Rarities.ById[Unbox.NightBoxMinRarity] else nil
	if minimum == nil or not Announce.dawnBoxes() then
		return
	end
	local bestRarity: Rarities.Rarity? = nil
	local bestStore: Store? = nil
	for _, store in stores do
		if not store.Event then
			for _, slot in store.Slots do
				local box = slot.Box
				local rarity = if box then Rarities.ById[box.Rarity] else nil
				if rarity and rarity.Order >= minimum.Order then
					local current = bestRarity
					if
						current == nil
						or rarity.Order > current.Order
						or (rarity.Order == current.Order and bestStore ~= nil and store.Zone > bestStore.Zone)
					then
						bestRarity, bestStore = rarity, store
					end
				end
			end
		end
	end
	if bestRarity and bestStore then
		Announce.dawnBox(bestRarity, bestStore.Zone)
		log(`annonce du lever du jour : {bestRarity.Id} en zone {bestStore.Zone}`)
	end
end

local lastNightPhase: any = Workspace:GetAttribute(NIGHT_PHASE_ATTRIBUTE)
local function onNightPhaseChanged()
	local phase = Workspace:GetAttribute(NIGHT_PHASE_ATTRIBUTE)
	local was = lastNightPhase
	lastNightPhase = phase
	if was == "Night" and phase ~= "Night" and not (StoreHeistService.NightReset and StoreHeistService.NightReset.Active()) then
		announceDawnBoxes()
	end
end
-- Cantin 23/12 (NightStreetOpen) : remise à neuf des magasins aux deux passages (Heist/NightReset, ResetAll plus bas). Sur la
-- table du module (plafond de 200 registres). _QuietFill : remplissage de la tournée, ses colis rares sont annoncés à sa fin.
StoreHeistService.NightReset = (function(): any
	local ok, module = pcall(function(): any
		return require(script.Parent.Heist.NightReset) :: any
	end)
	return if ok and type(module) == "table" then module else nil -- absent : faux arbre d'un banc, jamais de remise à neuf
end)()
StoreHeistService._QuietFill = false
StoreHeistService._AnnounceBest = announceDawnBoxes

-- Nouveau tirage du magasin (L-031, L-033, 5.12) : retire tous ses colis (posés ou en vol de
-- retour), oublie ceux qui en sont sortis, puis répartit au hasard un jeu neuf de colis sur ses
-- rayons, chacun avec son contenu tiré. Renvoie le nombre de colis posés.
local function fillStore(store: Store): number
	store.RefillPending = false
	cancelHolds(store)
	for payload, out in outItems do
		if out.Slot.Store == store then
			outItems[payload] = nil -- objet sorti d'un colis du tirage précédent : il ne reviendra pas
		end
	end
	for _, slot in store.Slots do
		removeBox(slot)
		removeItem(slot)
	end
	local count = 0
	for _, slot in store.Slots do
		-- Vague 32 : la rareté de la caisse seule ; le contenu est tiré à la sortie. Vague 76 : un colis par
		-- emplacement, sa rareté tirée dans celles de la zone (ShelfBoxes.ZoneOdds).
		local rarity = drawRarity(store.Zone)
		if rarity then
			placeBox(slot, rarity, nil)
			count += 1
		else
			warnOnce(
				`draw.{store.Zone}`,
				`aucun colis ne peut être tiré en zone {store.Zone} (Config : ShelfBoxes, Rarities, Items) : rayon laissé vide`
			)
		end
	end
	noteNightBoxes(store) -- vague 71 (a239) : annonce de nuit des colis rares
	return count
end

-- Rideau -------------------------------------------------------------------------------------

local function stopShutter(store: Store)
	local stop = store.StopShutter
	if stop then
		store.StopShutter = nil
		stop()
	end
end

local function setShutterSolid(store: Store, solid: boolean)
	for _, part in store.ShutterParts do
		part.CanCollide = solid
	end
end

local function restoreShutterCollide(store: Store)
	for part, canCollide in store.ShutterCollide do
		part.CanCollide = canCollide
	end
end

-- Baisse le rideau : il tombe de sa hauteur, et devient solide une fois en bas (SHUTTER_EXIT_GRACE s).
local function lowerShutter(store: Store)
	local shutter = store.Shutter
	if shutter == nil or store.ShutterDown then
		return
	end
	store.ShutterDown = true
	-- Vague 72 (a246, L-229 B) : Shutter_Close en 3D sur le rideau (son absent : muet).
	pcall(function()
		(require(Shared.Anim.MarkerSounds) :: any).play("Shutter_Close", if shutter:IsA("BasePart") then shutter else shutter:FindFirstChildWhichIsA("BasePart", true))
	end)
	store.ShutterToken += 1
	local token = store.ShutterToken
	stopShutter(store)
	setShutterSolid(store, false)
	local motion = StoreHeistService.A595.Motion
	-- a595 : avec ShutterMotion, le départ est la pose vue par les clients (le serveur est déjà à l'arrivée d'avant).
	local from: CFrame = if motion and store.ShutterSegment then motion.PoseAt(store.ShutterSegment, Workspace:GetServerTimeNow()) else shutter:GetPivot()
	local to = store.ShutterClosed
	local fallTime = shutterFallTime(from, to) -- 02/12 (L-588) : vitesse constante
	if motion then
		store.ShutterSegment = motion.Start(shutter, from, to, fallTime, "QuadIn")
	else
		store.StopShutter = animate(shutter, function(alpha: number): CFrame
			return from:Lerp(to, TweenService:GetValue(alpha, Enum.EasingStyle.Quad, Enum.EasingDirection.In))
		end, fallTime)
	end
	task.delay(math.max(SHUTTER_EXIT_GRACE, fallTime), function()
		if store.ShutterToken == token and store.ShutterDown and stores[store.Model] == store then
			setShutterSolid(store, true)
		end
	end)
end

-- Remonte le rideau en position ouverte (d'un coup si `instant`).
local function raiseShutter(store: Store, instant: boolean)
	local shutter = store.Shutter
	if shutter == nil or not store.ShutterDown then
		return
	end
	store.ShutterDown = false
	store.ShutterToken += 1
	stopShutter(store)
	restoreShutterCollide(store)
	local to = store.ShutterOpen
	local motion = StoreHeistService.A595.Motion
	if motion then
		-- a595 : une remontée d'un coup passe aussi par ClientMotion (durée 0), pour arrêter une chute que les clients
		-- jouaient encore.
		local from = if store.ShutterSegment then motion.PoseAt(store.ShutterSegment, Workspace:GetServerTimeNow()) else shutter:GetPivot()
		store.ShutterSegment = motion.Start(shutter, from, to, if instant then 0 else SHUTTER_RISE_TIME, "QuadOut")
		return
	end
	if instant then
		shutter:PivotTo(to)
		return
	end
	local from = shutter:GetPivot()
	store.StopShutter = animate(shutter, function(alpha: number): CFrame
		return from:Lerp(to, TweenService:GetValue(alpha, Enum.EasingStyle.Quad, Enum.EasingDirection.Out))
	end, SHUTTER_RISE_TIME)
end

-- Sortie devant la vitrine -----------------------------------------------------------------------

-- Hauteur du sol sous `position`, cherchée autour de `referenceY` ; personnages et pièces sans
-- collision ignorés.
local function groundY(position: Vector3, referenceY: number): number
	local characters: { Instance } = {}
	for _, player in Players:GetPlayers() do
		local character = player.Character
		if character then
			table.insert(characters, character)
		end
	end
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = characters
	params.RespectCanCollide = true
	params.IgnoreWater = true
	local origin = Vector3.new(position.X, referenceY + GROUND_RAY_UP, position.Z)
	local result = Workspace:Raycast(origin, Vector3.new(0, -(GROUND_RAY_UP + GROUND_RAY_DOWN), 0), params)
	return if result then result.Position.Y else referenceY
end

-- Point au sol devant la vitrine, au hasard sur sa largeur, et direction vers la rue.
local function ejectSpot(store: Store): (Vector3, Vector3)
	local pivot = store.Model:GetPivot()
	local center = if store.Bounds then store.Bounds.Position else pivot.Position
	local window = store.Window
	-- Vers la rue : du centre du magasin vers sa vitrine (à défaut, l'avant du pivot, 10.1).
	local front = pivot.Position
	local out = flat(pivot.LookVector)
	local windowCf: CFrame? = nil
	local windowSize = Vector3.zero
	if window then
		local cf, size = boxOf(window)
		windowCf, windowSize = cf, size
		front = cf.Position
		local toWindow = flat(cf.Position - center)
		if toWindow.Magnitude > 1e-3 then
			out = toWindow
		end
	end
	out = if out.Magnitude > 1e-3 then out.Unit else Vector3.zAxis
	local side = Vector3.yAxis:Cross(out).Unit
	local halfWidth = if windowCf then math.max(extentAlong(windowCf, windowSize, side) / 2 - 1, 0) else 0
	local spot = front + out * EJECT_DISTANCE + side * ((random:NextNumber() * 2 - 1) * halfWidth)
	return Vector3.new(spot.X, groundY(spot, pivot.Y), spot.Z), out
end

-- Sort `player` devant la vitrine de `store`, tourné vers la rue.
local function moveOut(store: Store, player: Player, root: BasePart, humanoid: Humanoid)
	local character = player.Character
	if character == nil then
		return
	end
	local ground, out = ejectSpot(store)
	-- R15 : HipHeight = du bas du HumanoidRootPart au sol ; R6 : jambes de 2 studs.
	local hip = if humanoid.RigType == Enum.HumanoidRigType.R15 then humanoid.HipHeight else 2
	local position = ground + Vector3.new(0, hip + root.Size.Y / 2 + EJECT_LIFT, 0)
	local target = CFrame.lookAt(position, position + out)
	AntiCheatService.Allow(player, 0, "StoreHeistService (sortie du magasin)") -- déplacement du code (DEV-060)
	character:PivotTo(target * root.CFrame:ToObjectSpace(character:GetPivot()))
	root.AssemblyLinearVelocity = Vector3.zero
	root.AssemblyAngularVelocity = Vector3.zero
end

-- Sort les joueurs qui sont dans le volume Bounds : ceux sans colis, ou tous si `everyone`.
-- Renvoie les joueurs sortis.
local function ejectInside(store: Store, everyone: boolean): { Player }
	local moved: { Player } = {}
	local bounds = store.Bounds
	if bounds == nil then
		return moved
	end
	for _, player in Players:GetPlayers() do
		local root, humanoid = rootOf(player)
		-- L-112 : celui qui attend la sortie de son colis, ou dont l'objet sorti est encore réservé, reste.
		if root and humanoid and inside(bounds, root.Position)
			and (everyone or not (isCarrying(player) or hasClaim(store, player))) then
			moveOut(store, player, root, humanoid)
			table.insert(moved, player)
		end
	end
	return moved
end

-- Ce qui retient le rideau (voir l'en-tête) : un joueur qui porte un colis ou un vigile dans le
-- volume Bounds, décrit pour la sortie ; nil si plus personne ne doit sortir.
local function shutterBlocker(store: Store): string?
	-- L-112 (V0, précision de l'équilibrage, même esprit que L-064) : le rideau ne tombe pas tant qu'une
	-- ouverture lancée dans ce magasin n'est pas finie et que la réservation de son objet sorti
	-- (ShelfReservedUntil) n'est pas passée ; sinon un gros tirage (6 à 8,4 s de montée) ne pourrait
	-- jamais être pris pendant le chrono.
	if storeBusy(store) then
		return "ouverture en cours ou objet sorti encore réservé"
	end
	local bounds = store.Bounds
	if bounds == nil then
		return nil
	end
	for _, player in Players:GetPlayers() do
		local root = rootOf(player)
		if root and isCarrying(player) and inside(bounds, root.Position) then
			return `{player.Name} porte un colis`
		end
	end
	local guards = Workspace:FindFirstChild(GUARDS_FOLDER)
	if guards then
		for _, guard in guards:GetChildren() do
			local root = if guard:IsA("Model") then guard:FindFirstChild("HumanoidRootPart") else nil
			-- a518 (L-438) : le vigile qui fait sa ronde dans le magasin (attribut GuardPatrol, GuardService) y reste.
			if root and root:IsA("BasePart") and inside(bounds, root.Position) and guard:GetAttribute("GuardPatrol") ~= true then
				return `vigile {guard.Name}`
			end
		end
	end
	return nil
end

-- Rideau en attente : il tombe dès que plus personne ne doit sortir. Renvoie true s'il vient de
-- tomber, sinon false et ce qui le retient encore (nil s'il n'y a plus rien à attendre).
local function lowerWhenClear(store: Store): (boolean, string?)
	if not store.ShutterPending then
		return false, nil
	end
	if store.Open or not WindowService.IsBroken(store.Id) or StoreHeistService.Regen.On() then -- 14/12 : NpcWindowRegen, jamais de rideau
		store.ShutterPending = false
		return false, nil
	end
	local blocker = shutterBlocker(store)
	if blocker then
		return false, blocker
	end
	store.ShutterPending = false
	lowerShutter(store)
	return true, nil
end

-- Fermé pour le voleur seulement (voir l'en-tête) ------------------------------------------------------

-- Écrit dans l'attribut CLOSED_ATTRIBUTE du joueur les magasins fermés (Closed) pour lui, triés ;
-- l'attribut est retiré quand il n'y en a plus.
local function publishClosed(player: Player)
	if player.Parent ~= Players then
		return
	end
	local ids: { string } = {}
	for _, store in stores do
		if store.Locked[player] == "Closed" and not store.CurtainHeld then
			table.insert(ids, store.Id)
		end
	end
	table.sort(ids)
	-- 14/12 (NpcWindowRegen) : plus de rideau local, la règle du serveur (Locked) reste.
	local value: string? = if #ids > 0 and not StoreHeistService.Regen.On() then table.concat(ids, CLOSED_SEPARATOR) else nil
	if player:GetAttribute(CLOSED_ATTRIBUTE) ~= value then
		player:SetAttribute(CLOSED_ATTRIBUTE, value)
	end
end


local function unlock(store: Store, player: Player, why: string)
	local state = store.Locked[player]
	if state == nil then
		return
	end
	store.Locked[player] = nil
	if state == "Closed" then
		publishClosed(player)
	end
	log(`{store.Id} rouvert pour {player.Name} ({why})`)
end

local function unlockAll(store: Store, why: string)
	for player in table.clone(store.Locked) do
		unlock(store, player, why)
	end
end

-- Ce qui retient les rideaux locaux de ce magasin (voir l'en-tête), décrit pour la sortie ; nil si
-- aucun vigile n'y est ni n'est sur le point d'y entrer.
local function curtainBlocker(store: Store): string?
	local bounds = store.Bounds
	if bounds == nil or store.ShutterDown then
		return nil
	end
	-- Vigiles qui rentrent vers la réserve de ce magasin (a70).
	local returning: { any } = {}
	local getReturning = returningGuards
	if getReturning then
		local ok, roots = pcall(getReturning, store.Model)
		if ok and type(roots) == "table" then
			returning = roots
		end
	end
	local guards = Workspace:FindFirstChild(GUARDS_FOLDER)
	if guards then
		for _, guard in guards:GetChildren() do
			local root = if guard:IsA("Model") then guard:FindFirstChild("HumanoidRootPart") else nil
			-- Un vigile qui rentre et qui est déjà dans le volume Bounds est passé derrière le rideau : il ne
			-- le traversera plus (celui qui vient d'attraper le voleur dans le magasin, Cantin 2026-11-11).
			if root and root:IsA("BasePart") and distanceTo(bounds, root.Position) <= CURTAIN_GUARD_MARGIN
				and not (table.find(returning, root) ~= nil and inside(bounds, root.Position))
				and guard:GetAttribute("GuardPatrol") ~= true then -- a518 (L-438) : la ronde du magasin ne retient rien
				return `vigile {guard.Name} dans le magasin`
			end
		end
	end
	-- Vigile qui rentre et qui va passer le rideau (encore dehors, tout près).
	for _, root in returning do
		if typeof(root) == "Instance" and root:IsA("BasePart") and not inside(bounds, root.Position)
			and distanceTo(bounds, root.Position) <= CURTAIN_RETURN_MARGIN then
			local name = if root.Parent then root.Parent.Name else "?"
			return `vigile {name} qui rentre vers la réserve`
		end
	end
	return nil
end

-- Tick : rideaux locaux retenus ou non par un vigile ; un voleur en sortie passe à Closed dès qu'il
-- quitte le volume Bounds ou ne porte plus le colis ; un voleur Closed qui est dans Bounds en est
-- sorti devant la vitrine (colis gardé).
local function stepLocks(store: Store)
	if next(store.Locked) == nil then
		store.CurtainHeld = false
		return
	end
	local blocker = curtainBlocker(store)
	local held = blocker ~= nil
	if held ~= store.CurtainHeld then
		store.CurtainHeld = held
		local any = false
		for player, state in store.Locked do
			if state == "Closed" then
				any = true
				publishClosed(player)
			end
		end
		if any then
			log(if blocker
				then `{store.Id} : rideau local levé chez ses voleurs ({blocker})`
				else `{store.Id} : rideau local baissé chez ses voleurs, plus de vigile dans le magasin`)
		end
	end
	local bounds = store.Bounds
	for player, state in table.clone(store.Locked) do
		if player.Parent ~= Players then
			store.Locked[player] = nil
			continue
		end
		local root, humanoid = rootOf(player)
		local isInside = root ~= nil and bounds ~= nil and inside(bounds, root.Position)
		if state == "Leaving" then
			if isInside and isCarrying(player) then
				continue -- il sort avec son colis, rideau encore levé pour lui
			end
			store.Locked[player] = "Closed"
			publishClosed(player)
			log(`{store.Id} fermé pour {player.Name} jusqu'au retour de son vigile`)
		end
		if isInside and root and humanoid then
			local kickAfter = store.KickAfter[player]
			if kickAfter ~= nil and os.clock() < kickAfter then
				continue -- attrapé : le coup du vigile et l'étourdissement d'abord, sur place
			end
			store.KickAfter[player] = nil
			moveOut(store, player, root, humanoid)
			log(`{player.Name} sorti de {store.Id} (fermé pour lui)`)
		end
	end
end

-- Chrono -----------------------------------------------------------------------------------------

local function hideTimer(store: Store, player: Player)
	if store.Viewers[player] then
		store.Viewers[player] = nil
		if player.Parent == Players then
			Net.Server.HeistTimer:Fire(player, store.Id, 0)
		end
	end
end

local function showTimer(store: Store, player: Player)
	if not store.Viewers[player] then
		store.Viewers[player] = true
		Net.Server.HeistTimer:Fire(player, store.Id, store.EndsAt)
	end
end

-- Chrono montré aux joueurs proches sans colis, masqué pour ceux qui en portent un et pour ceux
-- pour qui le magasin est fermé.
local function updateViewers(store: Store)
	local center = if store.Bounds then store.Bounds.Position else store.Model:GetPivot().Position
	for _, player in Players:GetPlayers() do
		local sheltered = rootOf(player)
		local safe = inSafeZone
		local paused = pausedChronos[player]
		if reveals[player] ~= nil then
			hideTimer(store, player) -- vague 62 : sa cinématique, chrono en pause pour lui
		elseif paused ~= nil and paused.Store == store then
			continue -- vague 62 : son chrono personnel, repris après sa cinématique (resumeChrono)
		elseif sheltered and safe and safe(sheltered.Position) then
			-- a157 (Cantin, 2026-11-14) : à l'abri, plus de chrono ni de vigile de fin de chrono pour lui ici.
			if store.Entered[player] then
				store.Entered[player] = nil
				log(`{player.Name} en zone safe : plus de chrono ni de vigile pour {store.Id}`)
			end
			hideTimer(store, player)
		elseif store.Entered[player] then
			showTimer(store, player) -- L-118 : le vigile viendra pour lui à la fin, dedans ou dehors, objet ou non
		elseif isCarrying(player) or store.Locked[player] ~= nil or StoreHeistService.IsOut(store, player) then -- 16/12 : sorti librement, comme fermé pour lui avant
			hideTimer(store, player)
		elseif not store.Viewers[player] then
			local root = rootOf(player)
			local bounds = store.Bounds
			if
				root
				and (
					if bounds
						then distanceTo(bounds, root.Position) <= TIMER_REACH
						else (root.Position - center).Magnitude <= TIMER_RADIUS
				)
			then
				showTimer(store, player)
			end
		end
	end
end

-- Ouverture et fermeture ---------------------------------------------------------------------------

local function setHeistAttributes(store: Store)
	local model = store.Model
	model:SetAttribute(OPEN_ATTRIBUTE, store.Open)
	if store.Open then
		local headStartLeft = math.max(store.ExclusiveUntil - os.clock(), 0)
		model:SetAttribute(ENDS_AT_ATTRIBUTE, store.EndsAt)
		model:SetAttribute(EXCLUSIVE_ATTRIBUTE, Workspace:GetServerTimeNow() + headStartLeft)
		model:SetAttribute(BREAKER_ATTRIBUTE, if store.Breaker then store.Breaker.UserId else nil)
	else
		model:SetAttribute(ENDS_AT_ATTRIBUTE, nil)
		model:SetAttribute(EXCLUSIVE_ATTRIBUTE, nil)
		model:SetAttribute(BREAKER_ATTRIBUTE, nil)
	end
end

-- Définie plus bas (Prise).
local grabRefusal: (player: Player, slot: Slot, lenient: boolean) -> string?

-- Ferme le magasin : plus de prise, chrono masqué, joueurs sans colis sortis, rideau baissé si la
-- vitrine est cassée (tout de suite, ou dès que porteurs et vigiles sont sortis), puis nouveau
-- tirage si RefillAll est passé pendant le chrono. L-112 : une ouverture lancée va au bout, son
-- ouvreur reste et garde le droit de prendre son objet tant qu'il lui est réservé (voir l'en-tête).
local function closeStore(store: Store)
	if not store.Open then
		return
	end
	store.Open = false
	store.Token += 1
	store.Breaker = nil
	store.ClosedAt = os.clock()
	setHeistAttributes(store)
	-- Maintiens annulés, sauf celui d'un ouvreur sur son objet encore réservé (L-112) ; dans l'ancien
	-- déroulé, tous (magasin fermé = prise refusée).
	for player, hold in holds do
		if hold.Slot.Store == store and grabRefusal(player, hold.Slot, true) ~= nil then
			holds[player] = nil
		end
	end
	for player, hold in openHolds do
		if hold.Slot.Store == store then
			openHolds[player] = nil -- magasin fermé : ouverture refusée
		end
	end
	for player in table.clone(store.Viewers) do
		hideTimer(store, player)
	end
	store.ShutterPending = WindowService.IsBroken(store.Id) and not StoreHeistService.Regen.On() -- 14/12 : NpcWindowRegen, pas de rideau
	local moved = ejectInside(store, false)
	for _, player in moved do
		Net.Server.Notify:Fire(player, MESSAGES.Closed, "Warning")
	end
	local _, blocker = lowerWhenClear(store)
	local shutterText = if store.ShutterDown
		then "rideau baissé"
		elseif blocker then `rideau baissé dès que plus personne n'est dedans (pour l'instant : {blocker})`
		else "vitrine intacte, rideau levé"
	log(`{store.Id} fermé, {shutterText} ; {#moved} joueur(s) sans colis sorti(s)`)
	-- L-112 : remplissage reporté tant qu'une ouverture est en cours ou qu'un objet est réservé (step).
	if store.RefillPending and not storeBusy(store) then
		log(`{store.Id} : remplissage reporté à la fermeture, {fillStore(store)} colis répartis au hasard`)
	end
end

-- Fin du chrono du vigile (L-118 points 8 et 9) : le vigile sort et poursuit chaque intrus encore dans le
-- magasin, même sans objet (plafonds de GuardService ; jamais un second vigile pour qui en a déjà un) ;
-- personne n'est sorti du magasin. a114 (Cantin, 2026-11-13) : un intrus déjà sorti l'a fait avec un objet,
-- et le vigile de sa prise s'en occupe (lié à l'objet, GuardService) : rien de plus pour lui ici.
local function chronoEnd(store: Store)
	store.ChronoOver = true
	-- Vague 62 : chrono en pause pendant la cinématique d'un ouvreur, puis repris pour lui (resumeChrono) ; le
	-- vigile de fin de chrono viendra pour lui à la fin de son chrono, pas maintenant.
	local function deferred(player: Player): boolean
		local paused = pausedChronos[player]
		local session = reveals[player]
		return (session ~= nil and session.Slot.Store == store) or (paused ~= nil and paused.Store == store)
	end
	for player in table.clone(store.Viewers) do
		if not deferred(player) then
			hideTimer(store, player)
		end
	end
	local inStore: { Player } = {}
	local outside = 0
	local bounds = store.Bounds
	for player in store.Entered do
		local root = rootOf(player)
		if deferred(player) then
			log(`{store.Id} : fin du chrono, {player.Name} en cinématique ou chrono repris : son vigile attend la fin de son chrono`)
		elseif player.Parent == Players and root then
			if bounds == nil or inside(bounds, root.Position) then
				table.insert(inStore, player)
			else
				outside += 1
			end
		end
	end
	local sent = 0
	local chase = chaseIntruder
	if StoreHeistService.Stealth.On() then
		-- L-616 : le chrono ne sert plus qu'à entrer ; dedans, on prend son temps (seul le « ? » de la lampe fait partir le vigile).
		log(`{store.Id} : fin du chrono, entrée fermée ; {#inStore} intrus dedans gardent leur liberté (L-616)`)
		return
	end
	if chase then
		for _, player in inStore do
			local ok, started = pcall(chase, player, store.Model)
			if ok and started == true then
				sent += 1
			elseif not ok then
				warn(`[StoreHeistService] GuardService.ChaseIntruder({player.Name}) : {started}`)
			end
		end
	end
	log(`{store.Id} : fin du chrono, {sent} vigile(s) sorti(s) pour {#inStore} intrus dans le magasin ({outside} déjà sorti(s) avec un objet)`)
end

-- Entrées et sorties (L-118 point 8 c) : entré pendant l'ouverture, un joueur reste libre dans le magasin,
-- même après le chrono ; dès qu'il en sort, le rideau tombe pour lui (Closed) jusqu'à la réouverture.
-- Après le chrono, celui qui n'y était pas n'entre plus : il est sorti devant la vitrine.
local function stepEntries(store: Store)
	local bounds = store.Bounds
	if bounds == nil then
		return
	end
	for _, player in Players:GetPlayers() do
		if store.Locked[player] ~= nil then
			continue -- stepLocks le sort s'il revient
		end
		local root, humanoid = rootOf(player)
		if root and inside(bounds, root.Position) then
			if store.Entered[player] then
				local back = StoreHeistService.ReentryOut[store] -- 16/12 (StoreReentryFree) : sorti avec son objet, revenu
				if back ~= nil then
					back[player] = nil
				end
				continue
			end
			-- L-616 (Cantin, 05/12) : après le chrono, on entre encore tant que la vitrine est cassée et qu'un intrus est dedans ;
			-- le magasin se ferme normalement au départ du dernier. Un joueur fermé pour lui (Locked) reste dehors.
			-- L-635 (Features.StoreNoLateEntry) : cette entrée tardive est retirée ; après le chrono, plus personne n'entre.
			local stealth = StoreHeistService.Stealth.On()
			local noLate = StoreHeistService.NoLateEntry()
			if not store.ChronoOver or (stealth and not noLate and StoreHeistService.StealthOccupied(store)) then
				store.Entered[player] = true
				store.Helpers[player] = true
				local out = StoreHeistService.ReentryOut[store] -- Cantin 16/12 (StoreReentryFree) : il rentre, de nouveau en braquage
				if out ~= nil then
					out[player] = nil
				end
				log(`{player.Name} entre dans {store.Id}`)
			elseif humanoid then
				moveOut(store, player, root, humanoid)
				-- L-616 : « le rideau est tombé » seulement quand il l'est vraiment.
				Net.Server.Notify:Fire(player, if stealth and not store.ShutterDown then MESSAGES.Closing else MESSAGES.Closed, "Warning")
				if noLate then
					-- L-635 : fermé pour lui (rideau local, ClosedStores) jusqu'à la réouverture ; stepLocks le ressort sans message.
					store.Locked[player] = "Closed"
					publishClosed(player)
					log(`{player.Name} arrivé après le chrono : {store.Id} fermé pour lui jusqu'à la réouverture (L-635)`)
				end
			end
		elseif store.Entered[player] then
			-- Cantin 16/12 (StoreReentryFree, avec NpcWindowRegen) : pas fermé pour lui, il pourra rentrer (ReentryOut).
			local free = StoreHeistService.ReentryFree()
			local before = StoreHeistService.IsOut(store, player) -- 23/12 : déjà sorti avec son objet, qu'il vient de lâcher dehors
			if free then
				local out = StoreHeistService.ReentryOut[store]
				if out == nil then
					out = {}
					StoreHeistService.ReentryOut[store] = out
				end
				if not out[player] then -- 24/12 : une fois par sortie (ce pas repasse ici tant que le porteur est dehors)
					log(`{player.Name} sorti de {store.Id} : entrée libre tant que la vitrine est cassée (StoreReentryFree)`)
				end
				out[player] = true
			else
				store.Locked[player] = "Closed"
				publishClosed(player)
			end
			if not store.ChronoOver and not isCarrying(player) then
				-- Cantin (2026-11-13) : entré puis sorti sans rien, il n'a rien volé, c'est fini pour lui : plus
				-- intrus (aucun vigile pour lui à la fin du chrono) et plus de chrono.
				store.Entered[player] = nil
				hideTimer(store, player)
				local chase = chaseIntruder
				if Chase.ChaseOnEmptyExit and chase and player.Parent == Players and not before and not StoreHeistService.Stealth.On() then
					-- a241 (L-219 point 2) : casser puis sortir suffit, le vigile sort tout de suite pour lui (hors du
					-- pas : ChaseIntruder peut attendre le rig de remplacement). Pas pour celui qui était déjà sorti (`before`) : un
					-- vigile s'occupe déjà de lui et de son objet.
					log(`{player.Name} sorti de {store.Id} sans objet : rideau baissé pour lui, le vigile sort pour lui (Chase.ChaseOnEmptyExit)`)
					local model = store.Model
					task.spawn(function()
						local ok, err = pcall(chase, player, model)
						if not ok then
							warn(`[StoreHeistService] GuardService.ChaseIntruder({player.Name}) : {err}`)
						end
					end)
				else
					log(`{player.Name} sorti de {store.Id} sans objet : rideau baissé pour lui, plus de chrono ni de vigile`)
				end
			elseif not free then
				log(`{player.Name} sorti de {store.Id} : rideau baissé pour lui jusqu'à la réouverture`)
			end
		end
	end
end

-- Un joueur vivant est-il dans le volume Bounds du magasin ?
local function anyoneInside(store: Store): boolean
	local bounds = store.Bounds
	if bounds == nil then
		return false
	end
	for _, player in Players:GetPlayers() do
		local root = rootOf(player)
		if root and inside(bounds, root.Position) then
			return true
		end
	end
	return false
end

-- Chrono « HEIST » : Balance.Heist.Duration s à partir de la casse (Cantin, 2026-11-14, rééquilibrage v2 :
-- 6 s ; remplace L-118 point 9, où il reprenait la fin du chrono lancé au premier coup, devenu le chrono de
-- police de WindowService).
local function openStore(store: Store, breaker: Player?)
	-- 14/12 (NpcWindowRegen) : vitrine refaite puis recassée, magasin resté ouvert pour un intrus : nouveau chrono.
	if store.Open and not StoreHeistService.Regen.On() then
		return
	end
	local now = Workspace:GetServerTimeNow()
	local duration = Balance.Heist.Duration
	store.Open = true
	store.Token += 1
	local token = store.Token
	store.Breaker = if breaker and breaker.Parent == Players then breaker else nil
	store.ExclusiveUntil = os.clock() + Balance.Heist.BreakerHeadStart
	store.EndsAt = now + duration
	store.Entered = {}
	store.Helpers = {}
	store.ChronoOver = false
	store.ShutterPending = false
	for player, paused in pausedChronos do
		if paused.Store == store then
			pausedChronos[player] = nil -- vague 62 : chrono repris d'une ouverture précédente, périmé
		end
	end
	raiseShutter(store, true) -- au cas où il serait resté baissé
	setHeistAttributes(store)
	local first = store.Breaker
	if first and not isCarrying(first) then
		showTimer(store, first)
	end
	updateViewers(store)
	task.delay(duration, function()
		if store.Token == token and stores[store.Model] == store then
			chronoEnd(store) -- L-118 : le magasin reste ouvert pour ceux qui y sont
		end
	end)
	log(
		`{store.Id} ouvert, chrono du vigile {math.round(duration * 10) / 10} s, par {if first then first.Name else "?"} ({Balance.Heist.BreakerHeadStart} s d'avance pour lui)`
	)
end

-- Prise ----------------------------------------------------------------------------------------------

-- Temps de prise d'un colis de rareté `rarity` (ou de l'objet sorti d'un tel colis, L-112). Vague 76 : selon la rareté
-- du colis (ShelfBoxes.GrabTime), plus selon son type.
local function grabTime(rarity: string): number
	return ShelfBoxes.GrabTime(rarity)
end

-- Raison pour laquelle `player` ne peut ni prendre ni ouvrir sur `slot`, quoi qui s'y trouve (magasin
-- fermé pour lui, mains pleines, pas de personnage vivant, hors du volume Bounds, trop loin), ou nil.
-- `lenient` (début du maintien et revérifications, voir « Portée » dans l'en-tête) : distance et volume
-- Bounds tolèrent reachPad(...) studs de plus ; sinon (fin du maintien, prise sans maintien) : strict.
local function reachRefusal(player: Player, slot: Slot, lenient: boolean): string?
	local store = slot.Store
	if reveals[player] ~= nil then
		return "cinématique d'ouverture en cours" -- vague 62 : un seul colis par braquage, ni prise ni ouverture
	end
	if player:GetAttribute("CutsceneSafe") == true then
		return "dans une scène" -- L-982 (CutsceneService) : attrapé par la police ou envolé, il n'ouvre et ne prend rien
	end
	if store.Locked[player] then
		return "magasin fermé pour lui : son vigile n'est pas encore rentré"
	end
	if isCarrying(player) then
		return "mains pleines" -- vague 62 : aussi « un seul colis par braquage », tant qu'il porte son objet
	end
	local root, humanoid = rootOf(player)
	if root == nil then
		return "pas de personnage vivant"
	end
	local bounds = store.Bounds
	if bounds == nil and not store.Event then -- vague 42 : un rayon d'événement n'a pas de volume, la distance suffit
		return "magasin sans volume Bounds"
	end
	local pad = if lenient then reachPad(player, humanoid) else 0
	if bounds and distanceTo(bounds, root.Position) > pad then
		return "hors du volume Bounds"
	end
	local distance = (root.Position - slot.Attachment.WorldPosition).Magnitude
	local big, item = StoreHeistService.Big, slot.Item -- Cantin 11/12 (BigItemPrompt) : objet énorme, à sa boîte
	if big and item then
		local ok, d = pcall(big.ReachModel, root.Position, slot.Attachment.WorldPosition, item.Model)
		distance = if ok and type(d) == "number" and d == d then d else distance
	end
	if distance > Balance.Heist.GrabMaxDistance + pad then
		return `trop loin ({math.round(distance * 10) / 10} studs)`
	end
	-- Cantin 05/12 (Features.ShelfSight) : pas à travers une étagère (Shared/ShelfSight ; rayons d'événement non concernés).
	local sight = StoreHeistService.Sight
	if sight and not store.Event and sight.On() then
		local character = player.Character
		if not sight.Clear(sight.Origins(character), slot.Attachment.WorldPosition, store.Model) then
			return "un décor solide le sépare du colis (ShelfSight)"
		end
	end
	return nil
end

-- Raison du refus d'une prise sur `slot`, ou nil si elle est permise maintenant.
function grabRefusal(player: Player, slot: Slot, lenient: boolean): string?
	local store = slot.Store
	-- L-112 : on ne prend plus un colis fermé, seulement l'objet sorti de son colis.
	local item = slot.Item
	if item == nil then
		return if slot.Box then "colis fermé : il s'ouvre d'abord sur son rayon (OpenShelfBox)" else "rayon vide"
	end
	if not item.Landed then
		return "objet en vol vers son rayon"
	end
	local reserved = os.clock() < item.Info.ReservedUntil
	if reserved and player.UserId ~= item.Info.OpenerId then
		return "objet encore réservé à celui qui a ouvert le colis"
	end
	-- L'ouvreur prend son objet réservé même après la fin du chrono (voir l'en-tête) ; sinon les
	-- règles du magasin : ouvert, avance du casseur.
	if not reserved then
		if not store.Open then
			return "magasin fermé"
		end
		if player ~= store.Breaker and os.clock() < store.ExclusiveUntil then
			return "avance du casseur"
		end
	end
	return reachRefusal(player, slot, lenient)
end

-- Contenu remis au porteur : `base` (celui du colis), ou celui de l'accroche du tuto
-- s'il est valide. Renvoie la table `base` elle-même quand rien ne change. Vague 32 :
-- appelée à la sortie avec base = { Rarity = rareté de la caisse, ItemId = "" } (contenu pas encore tiré) ;
-- une Rarity imposée seule tire alors un objet de cette rareté (itemId == "").
local function contentFor(player: Player, slot: Slot, base: Content): Content
	local override = contentOverride
	if override == nil then
		return base
	end
	local store = slot.Store
	local drawn: OverrideInfo = {
		StoreId = store.Id,
		SlotId = slot.Id,
		Zone = store.Zone,
		Rarity = base.Rarity,
		ItemId = base.ItemId,
	}
	local ok, result = pcall(override, player, drawn)
	if not ok then
		warn(`[StoreHeistService] accroche SetContentOverride : {result}`)
		return base
	end
	if result == nil then
		return base
	end
	local function invalid(reason: string): Content
		warn(`[StoreHeistService] accroche SetContentOverride pour {player.Name} ignorée : {reason}`)
		return base
	end
	if type(result) ~= "table" then
		return invalid(`elle renvoie un {type(result)}, pas une table`)
	end
	local rarity: string = base.Rarity
	local itemId: string = base.ItemId
	local wantedItem = result.ItemId
	local wantedRarity = result.Rarity
	if wantedRarity ~= nil and type(wantedRarity) ~= "string" then
		return invalid(`rareté invalide ({wantedRarity})`)
	end
	if wantedItem ~= nil then
		local item = if type(wantedItem) == "string" then Items.ById[wantedItem] else nil
		if item == nil then
			return invalid(`objet inconnu ({wantedItem})`)
		end
		if wantedRarity ~= nil and wantedRarity ~= item.Rarity then
			return invalid(`{item.Id} est {item.Rarity}, pas {wantedRarity}`)
		end
		if item.Zone ~= nil and item.Zone ~= store.Zone then
			return invalid(`{item.Id} est un objet de la zone {item.Zone}, pas de la zone {store.Zone}`)
		end
		rarity, itemId = item.Rarity, item.Id
	elseif wantedRarity ~= nil and (wantedRarity ~= rarity or itemId == "") then
		local drawnItem = drawItem(store.Zone, wantedRarity)
		if drawnItem == nil then
			return invalid(`aucun objet {wantedRarity} en zone {store.Zone}`)
		end
		rarity, itemId = wantedRarity, drawnItem
	end
	if itemId == base.ItemId then
		return base
	end
	log(`accroche du tuto : {player.Name} reçoit un objet {rarity} ({itemId}) au lieu d'un colis {base.Rarity}`)
	-- Jamais de mutation pour le colis du tuto (DEV-131) : un contenu remplacé n'en a aucune.
	local content: Content = { Rarity = rarity, ItemId = itemId, Mutation = nil }
	StoreHeistService.TutorialMark.Contents[content] = true -- Cantin 14/12 : objet imposé par l'accroche du tuto (TutorialNightRescue)
	return content
end

-- a527 (Cantin, 28/11, pour une vidéo) : contenu choisi par l'admin pour son prochain colis (AdminService, commande
-- ForceNextUnbox), ou nil. Appelée pour l'ouvreur avant l'accroche du tuto, sur un rayon PNJ comme sur un rayon
-- d'événement. L'accroche (une seule, posée par SetAdminContentOverride) rend le choix une fois puis l'efface ; elle
-- a déjà tout vérifié, revérifié ici : objet du catalogue (toute zone, Secrets compris), poids dans un palier
-- (ItemWeight.IsValidKg), mutation d'effet connue ; la taille vient du poids (ItemWeight.SizeMutationFor), comme un
-- tirage. Un choix invalide est ignoré (avertissement) : le tirage normal.
local function adminContentFor(player: Player, slot: Slot, boxRarity: string): Content?
	local override = adminOverride
	if override == nil then
		return nil
	end
	local store = slot.Store
	local drawn: OverrideInfo = { StoreId = store.Id, SlotId = slot.Id, Zone = store.Zone, Rarity = boxRarity, ItemId = "" }
	local ok, result = pcall(override, player, drawn)
	if not ok then
		warn(`[StoreHeistService] accroche SetAdminContentOverride : {result}`)
		return nil
	end
	if result == nil then
		return nil
	end
	local function invalid(reason: string): Content?
		warn(`[StoreHeistService] choix admin de {player.Name} ignoré : {reason}`)
		return nil
	end
	if type(result) ~= "table" then
		return invalid(`l'accroche renvoie un {type(result)}, pas une table`)
	end
	local item = if type(result.ItemId) == "string" then Items.ById[result.ItemId] else nil
	if item == nil then
		return invalid(`objet inconnu ({result.ItemId})`)
	end
	local kg = result.Weight
	local validKg = false
	pcall(function()
		validKg = ItemWeight.IsValidKg(kg) == true
	end)
	if not validKg or type(kg) ~= "number" then
		return invalid(`poids invalide ({kg})`)
	end
	local wanted = result.Mutation
	local effect = if type(wanted) == "table" then wanted.Effect else nil
	if effect ~= nil and Mutations.EffectById[effect] == nil then
		return invalid(`mutation inconnue ({effect})`)
	end
	local okSize, size = pcall(ItemWeight.SizeMutationFor, kg)
	local content: Content = {
		Rarity = item.Rarity,
		ItemId = item.Id,
		Mutation = Mutations.Sanitize({ Size = if okSize and type(size) == "string" then size else nil, Effect = effect }),
		Weight = kg,
	}
	return content
end

-- Ouverture sur le rayon (L-112 ; voir l'en-tête) -------------------------------------------------

-- Payload NPCItem de l'objet `info` sorti du colis de `slot` (prise sur le rayon, ou portage d'office à la fin de
-- la cinématique, vague 62 : Weight y est recopié).
local function payloadFor(slot: Slot, info: ItemInfo): NPCItemPayload
	local store = slot.Store
	local content = info.Content
	local payload: NPCItemPayload = {
		Kind = "NPCItem",
		ItemId = content.ItemId,
		Rarity = content.Rarity,
		Mutation = content.Mutation,
		Zone = info.Zone or store.Zone, -- a530 : zone de l'étiquette pour un colis étiqueté (revenu d'un Secret)
		StoreId = store.Id,
		SlotId = slot.Id,
		Luck = info.Luck,
		Weight = content.Weight,
		Odds = content.Odds, -- Cantin 21/12 (Shared/KeptOdds)
	}
	if StoreHeistService.TutorialMark.Contents[content] then
		StoreHeistService.TutorialMark.Payloads[payload] = true -- Cantin 14/12 : premier objet du tuto (TutorialNightRescue)
	end
	return payload
end

-- `player` prend l'objet sorti posé sur `slot` : portage NPCItem (CarryService), rayon vidé, magasin
-- fermé pour lui (le vigile part à la prise, GuardService).
local function grantItem(player: Player, slot: Slot)
	local store = slot.Store
	local item = slot.Item
	if item == nil then
		return
	end
	local info = item.Info
	local content = info.Content
	local payload = payloadFor(slot, info)
	-- Rayon réservé pendant l'appel : une autre prise ne peut pas passer si StartCarry attend.
	slot.Item = nil
	outItems[payload] = { Slot = slot, Info = info, Partners = partnersOf(slot.Store, player) }
	local ok, started = pcall(CarryService.StartCarry, player, payload)
	if not ok or started ~= true then
		outItems[payload] = nil
		if not ok then
			warn(`[StoreHeistService] CarryService.StartCarry : {started}`)
			StoreHeistService.UndoCarry(player, payload) -- 22/12
		end
		if slot.Item == nil and slot.Box == nil and live(store) then
			slot.Item = item -- rien n'a changé : l'objet reste sur le rayon
		else
			discardItem(item) -- rayon rempli entre-temps : pas de doublon
		end
		refuse(player, slot.Id, "CarryService a refusé le portage")
		return
	end
	discardItem(item)
	-- a114 : son vigile sort à cette prise (GuardService) ; il garde le chrono ; fermé pour lui quand il sort (stepEntries).
	local mutation = Mutations.Label(content.Mutation)
	log(`{player.Name} prend l'objet sorti {slot.Name} de {store.Id} : {content.Rarity} ({content.ItemId}){if mutation then ", " .. mutation else ""}, chance ×{info.Luck}`)
end

-- Chance d'une ouverture, tirée au hasard dans ShelfOpen.LuckTable (poids relatifs) ; jamais sous ×1.
local function drawLuck(): number
	local total = 0
	for _, entry in ShelfOpen.LuckTable do
		total += math.max(entry.Weight, 0)
	end
	if total <= 0 then
		return 1
	end
	local roll = random:NextNumber() * total
	local last = 1
	for _, entry in ShelfOpen.LuckTable do
		local weight = math.max(entry.Weight, 0)
		if weight > 0 then
			last = math.max(entry.Luck, 1)
			if roll < weight then
				return last
			end
			roll -= weight
		end
	end
	return last -- arrondi des nombres à virgule : la dernière chance possible
end

-- a486 : la dernière chance tirée par drawLuck (×N de la table), pour que drawLuckV2 la reprenne sans second tirage
-- quand rien n'est acheté (même table) : une ouverture ne consomme qu'un nombre au hasard, comme avant.
local lastTableLuck = 1
do
	local drawLuckV1 = drawLuck
	drawLuck = function(): number
		lastTableLuck = drawLuckV1()
		return lastTableLuck
	end
end

-- a486 (Cantin, 25/11 ; note d'a479, section 5 : règle « R2, sans plafond ») : la chance d'une ouverture avec
-- OpenLuck.V2. Chance achetée = personnelle (×3 Luck) × BoxLuck × serveur ; le ×N est tiré dans la table de la règle R2
-- (OpenLuck.LuckTable : ×8 et ×10 multipliés par la chance achetée, pris sur ×1), puis multiplié par la chance achetée
-- et par le bonus d'événement `event` (nil : ×1). `tableOn` = false : ×N = 1 (Config/ShelfOpen.Reveal.TableLuck).
local function drawLuckV2(player: Player, tableOn: boolean, event: any): number
	local personal = OpenLuck.PersonalFactorOf(player)
	local server = OpenLuck.ServerLuckFor(player) -- 01/12 (L-583) : rien pour un compte restreint ou inconnu
	local skill = OpenLuck.SkillFactorOf(player)
	local drawn = 1
	local bought = OpenLuck.Bought({ Server = server, Skill = skill, Personal = personal })
	local tableLuck = lastTableLuck
	lastTableLuck = 1
	if tableOn and not (type(bought) == "number" and bought > 1) then
		-- Rien d'acheté : la table de la règle R2 est celle d'avant ; on garde le ×N que drawLuck vient de tirer.
		drawn = tableLuck
	elseif tableOn then
		local entries = OpenLuck.LuckTable(ShelfOpen.LuckTable, bought)
		local total = 0
		for _, entry in entries do
			total += math.max(entry.Weight, 0)
		end
		if total > 0 then
			local roll = random:NextNumber() * total
			for _, entry in entries do
				local weight = math.max(entry.Weight, 0)
				if weight > 0 then
					drawn = math.max(entry.Luck, 1)
					if roll < weight then
						break
					end
					roll -= weight
				end
			end
		end
	end
	return OpenLuck.Combine({ Table = drawn, Event = event, Server = server, Skill = skill, Personal = personal, Gift = OpenLuck.GiftFactorOf(player) }) -- 12/12 : cadeau du groupe (GroupGiftClaim)
end

-- Un objet de la rareté `rarityId` pour un magasin de la zone `zone` : de sa zone, sinon de la zone la
-- plus proche qui en a un (zone + 1, puis zone − 1, zone + 2…) ; un Secret ou une Divine, toutes zones
-- (Items.Pick) ; jamais un objet TutorialOnly. nil si aucune zone n'en a.
local function drawItemNear(zone: number, rarityId: string): string?
	local itemId = drawItem(zone, rarityId)
	if itemId then
		return itemId
	end
	for distance = 1, #Zones do
		for _, other in { zone + distance, zone - distance } do
			if Zones[other] ~= nil then
				local found = drawItem(other, rarityId)
				if found then
					return found
				end
			end
		end
	end
	return nil
end

-- Vague 32 (règle de Cantin du 2026-11-13 ; valeurs de Config/ShelfOpen) : poids de la rareté de l'objet
-- pour une caisse de rareté `boxRarity` et la chance `luck` : ShelfOpen.BoxRarityOdds[boxRarity], dont les
-- poids des raretés au-dessus d'un seuil sont multipliés par la chance (ShelfOpen.LuckBoost) : "AboveBox",
-- au-dessus de la rareté de la caisse ; "AboveLowest", au-dessus de la plus basse de la table (plus basse
-- de poids > 0). Le tirage les ramène ensuite à 100 % (roll × total). nil si la caisse n'a pas de table ou
-- si sa table est vide. Vague 76 : règle déplacée dans ShelfBoxes.ContentWeights (lue aussi par Shared/ItemOdds) ;
-- `zone` (rayons des magasins) : seulement les raretés de cette zone (ShelfBoxes.ZoneOdds).
-- Luck P3 (18/12) : `p3` donné (voir drawMutation) : Shared/LuckP3.ContentWeights avec la Luck de rareté de l'ouverture
-- (référence × x au-dessus du colis, raretés sous le colis × x ^ -0,5) ; `luck` n'est alors pas lu.
local function itemRarityWeights(boxRarity: string, luck: number, zone: number?, p3: any): { [string]: number }?
	if p3 ~= nil then
		return p3.Rule.ContentWeights(boxRarity, p3.Rarity, zone)
	end
	local mode = ShelfOpen.LuckBoost
	if (mode ~= "AboveBox" and mode ~= "AboveLowest") or (mode == "AboveBox" and Rarities.ById[boxRarity] == nil) then
		warnOnce(`luckboost.{mode}`, `ShelfOpen.LuckBoost « {mode} » inconnu (ou caisse {boxRarity} inconnue) : la chance ne change pas la rareté de l'objet`)
	end
	return ShelfBoxes.ContentWeights(boxRarity, luck, zone)
end

-- Rareté de l'objet tirée selon itemRarityWeights ; table absente : la rareté de la caisse (avertissement).
-- Vague 42 (a148, L-145 (a)) : `floor` (rayon d'événement) : la rareté de la caisse est un minimum, les raretés
-- en dessous ne sortent jamais ; la chance ne peut que monter. Vague 76 : `zone` : seulement les raretés de cette zone.
local function drawItemRarity(boxRarity: string, luck: number, floor: boolean?, zone: number?, p3: any): string
	local weights = itemRarityWeights(boxRarity, luck, zone, p3)
	if weights == nil then
		warnOnce(`boxodds.{boxRarity}`, `aucune table ShelfOpen.BoxRarityOdds.{boxRarity} : l'objet est de la rareté de sa caisse`)
		return boxRarity
	end
	local box = Rarities.ById[boxRarity]
	if floor and box then
		local kept: { [string]: number } = {}
		local any = false
		for _, rarity in Rarities.List do
			local weight = weights[rarity.Id]
			if weight and rarity.Order >= box.Order then
				kept[rarity.Id] = weight
				any = true
			end
		end
		if not any then
			return boxRarity
		end
		weights = kept
	end
	local total = 0
	for _, rarity in Rarities.List do
		total += weights[rarity.Id] or 0
	end
	local roll = random:NextNumber() * total
	local last = boxRarity
	for _, rarity in Rarities.List do
		local weight = weights[rarity.Id] or 0
		if weight > 0 then
			last = rarity.Id
			if roll < weight then
				return rarity.Id
			end
			roll -= weight
		end
	end
	return last -- arrondi des nombres à virgule : la dernière rareté possible
end

-- Contenu tiré à la sortie d'une caisse `boxRarity` d'un magasin de la zone `zone`, avec la chance `luck`
-- (voir l'en-tête, « Sortie ») : rareté (drawItemRarity), objet (drawItemNear), mutation et taille
-- (drawMutation). Aucun objet de la rareté tirée nulle part (Config incohérente ; Divine sans catalogue) :
-- la rareté la plus proche en dessous qui en a un, avec un avertissement. nil si rien ne peut sortir.
-- Renvoie aussi la rareté tirée (avant ce garde-fou).
-- Vague 42 (a148) : `zones` (rayon d'événement, ItemZones) : un objet de la rareté pris parmi ceux de toutes
-- ces zones (Items.ByZone, lu dans le catalogue), sinon la règle des magasins (drawItemNear).
local function drawItemIn(zones: { number }, rarityId: string): string?
	if Items.AllZones[rarityId] then
		return nil -- Secret, Divine : toutes zones, drawItemNear s'en charge
	end
	local pool: { string } = {}
	for _, zone in zones do
		local byRarity = Items.ByZone[zone]
		local list: { Items.Item } = (if byRarity then byRarity[rarityId] else nil) or {}
		for _, item in list do
			table.insert(pool, item.Id)
		end
	end
	return if #pool > 0 then pool[random:NextInteger(1, #pool)] else nil
end

-- `floor` : la rareté de la caisse est un minimum (drawItemRarity) ; `sizeOdds` ({ [Id de taille] = poids }) :
-- la taille est tirée là, à la place de celle de Mutations.Roll (l'effet reste celui de Mutations.Roll).
local function drawShelfContent(
	boxRarity: string,
	zone: number,
	luck: number,
	zones: { number }?,
	floor: boolean?,
	sizeOdds: { [string]: number }?,
	zonesOnly: boolean?, -- vague 56 (a181) : rareté absente de `zones` (hors Secret, Divine ; 13/12 : VehicleZoneRarity) : la rareté en dessous
	opener: Player?, -- 01/12 (L-583) : l'ouvreur, pour la chance du serveur des mutations (nil : celle du serveur)
	exact: boolean?, -- 14/12 (EventShelfOptions.ExactRarity) : l'objet est de la rareté de la caisse, sans tirage
	p3: any -- Luck P3 (18/12) : rareté et mutation tirées par Shared/LuckP3 (voir drawMutation) ; nil : comme avant
): (Content?, string)
	-- Vague 76 (Cantin et Clément, 19/11) : sur un rayon de magasin (pas d'événement, `floor` absent), l'objet n'est
	-- jamais d'une rareté absente de la zone (ShelfBoxes.ContentWeights limitée à `zone`).
	local wanted = if exact then boxRarity else drawItemRarity(boxRarity, luck, floor, if floor then nil else zone, p3)
	local info = Rarities.ById[wanted]
	if info == nil then
		return nil, wanted
	end
	local zoneRarityOnly = zonesOnly == true and StoreHeistService.VehicleZoneRarity()
	for order = info.Order, 1, -1 do
		local rarityId: string = Rarities.List[order].Id
		-- Cantin 13/12 (VehicleZoneRarity) : un Secret ou une Divine que la zone n'a pas (Rarities.Allows) descend à la
		-- rareté en dessous, comme les autres raretés absentes ; coupé : toutes zones (drawItemNear), comme avant.
		if zoneRarityOnly and Items.AllZones[rarityId] ~= nil and not Rarities.Allows(zone, rarityId) then
			continue
		end
		local itemId = (if zones then drawItemIn(zones, rarityId) else nil)
			or (if zonesOnly and not Items.AllZones[rarityId] then nil else drawItemNear(zone, rarityId))
		if itemId then
			if order < info.Order and not zonesOnly then
				warnOnce(`nowhere.{wanted}`, `aucun objet {wanted} tirable dans aucune zone (Config/Items) : un objet {rarityId} sort à la place`)
			end
			local mutation = drawMutation(itemId, opener, p3)
			if sizeOdds then
				local total, size = 0, nil
				for _, entry in Mutations.Sizes do
					total += math.max(sizeOdds[entry.Id] or 0, 0)
				end
				local roll = random:NextNumber() * total
				for _, entry in Mutations.Sizes do
					local weight = math.max(sizeOdds[entry.Id] or 0, 0)
					if weight > 0 then
						size = entry.Id
						if roll < weight then
							break
						end
						roll -= weight
					end
				end
				mutation = Mutations.Sanitize({ Size = size, Effect = if mutation then mutation.Effect else nil })
			end
			local content: Content = { Rarity = rarityId, ItemId = itemId, Mutation = mutation }
			if sizeOdds then
				-- Vague 62 (a203) : la taille garantie devient un poids tiré dans son palier (ItemWeight.RollForSize ;
				-- sans taille, tout le poids). Absent ou en erreur : pas de poids, la taille d'avant.
				local roller = (ItemWeight :: any).RollForSize
				local ok, kg = pcall(function(): any
					-- Luck P3 additive (rayon d'événement à tailles imposées, Fortune Tower) : le poids dans son palier à la Luck
					-- de poids de l'ouverture (p3.WeightLuck = 1,584 × Luck utile, posé par reveal) ; sans p3 : `luck`, comme avant.
					return roller(random, if p3 ~= nil and p3.WeightLuck ~= nil then p3.WeightLuck else luck, if mutation then mutation.Size else nil)
				end)
				if ok and type(kg) == "number" and kg > 0 and kg < math.huge then
					content.Weight = kg
				elseif type(roller) == "function" then
					warnOnce("weight.rollForSize", `ItemWeight.RollForSize a échoué ou renvoyé {kg} : pas de poids`)
				end
			end
			return content, wanted
		end
	end
	return nil, wanted
end

-- Article anglais devant un mot en capitales : « a LEGENDARY », « an EPIC ».
local function article(word: string): string
	return if string.find(word, "^[AEIOU]") then "an" else "a"
end

-- Annonce aux autres joueurs du serveur, à partir de ShelfOpen.AnnounceMinRarity (le même Notify que
-- l'ancienne ouverture en base, Unbox.AnnounceKind) : « Alice unboxed a LEGENDARY Giant Plush! ».
local function announce(opener: Player?, content: Content)
	local rarity = Rarities.ById[content.Rarity]
	local item = Items.ById[content.ItemId]
	local minimum = Rarities.ById[ShelfOpen.AnnounceMinRarity]
	if opener == nil or rarity == nil or item == nil or minimum == nil or rarity.Order < minimum.Order then
		return
	end
	local name = rarity.DisplayNameUpper
	local message = `{opener.DisplayName} unboxed {article(name)} {name} {item.DisplayName}!`
	for _, other in Players:GetPlayers() do
		if other ~= opener then
			Net.Server.Notify:Fire(other, message, Unbox.AnnounceKind)
		end
	end
	log(`annonce aux autres joueurs : {message}`)
end

-- Sortie de l'objet du colis `box` de `slot`, avec la chance `luck` (celle tirée, ou celle atteinte si
-- la police a coupé la montée) : accroche du tuto, sinon contenu tiré selon la caisse et la chance (vague
-- 32), le colis disparaît, l'objet prend sa place, réservé ShelfOpen.ReserveTime s à l'ouvreur.
local function reveal(slot: Slot, box: ShelfBox, luck: number)
	local opening = box.Opening
	local store = slot.Store
	if opening == nil or slot.Box ~= box or not live(store) then
		return
	end
	box.Opening = nil
	slot.Box = nil
	local opener = Players:GetPlayerByUserId(opening.ByUserId)
	-- Accroche du tuto d'abord, sans tirage : un contenu imposé est l'objet sorti tel quel (voir l'en-tête).
	local pending: Content = { Rarity = box.Rarity, ItemId = "", Mutation = nil }
	local imposed: Content? = nil
	-- a527 : choix de l'admin (ForceNextUnbox) d'abord, sur un rayon d'événement aussi ; poids et mutation compris.
	local adminContent = if opener then adminContentFor(opener, slot, box.Rarity) else nil
	if adminContent then
		imposed = adminContent
	elseif opener and not store.Event then -- vague 42 : pas d'accroche du tuto sur un rayon d'événement
		local given = contentFor(opener, slot, pending)
		if given ~= pending then
			imposed = given
		end
	end
	local drawnRarity = box.Rarity
	local final: Content? = imposed
	if final == nil then
		-- Vague 56 (a181, L-166 Q5) : NextZoneChance : un objet de la zone suivante avec cette probabilité, sinon de la zone.
		local nextChance, zones = store.NextZoneChance, store.ItemZones
		if nextChance then
			zones = if random:NextNumber() < nextChance and Zones[store.Zone + 1] then { store.Zone + 1 } else { store.Zone }
		end
		-- a530 (Cantin, 28/11) : colis étiqueté « ZONE N » (camion, fourgon V2) : l'objet est tiré dans cette zone seule.
		local itemZone = box.Zone or store.Zone
		if box.Zone then
			zones = { box.Zone }
		end
		-- Luck P3 additive (Cantin 18/12 nuit : « toutes les sources s'additionnent, partout » ; opening.P3 posé par
		-- startOpening sur un rayon d'événement, interrupteur allumé) : rareté, mutation et poids par Shared/LuckP3.EventLucks
		-- (somme des ×N, sans crochetage ; plancher de chance du fourgon). `luck` = la chance montrée, ou celle atteinte si la
		-- montée a été coupée : la somme comptée ne la dépasse jamais. Absent : le tirage publié, juste en dessous.
		local p3: any = nil
		local held: any = opening.P3
		if held ~= nil then
			local x = held.Rule.EventLucks(math.min(held.Sum, math.max(luck, 1)), held.Min)
			p3 = { Rule = held.Rule, Rarity = x.Rarity, Mutation = x.Mutation, MutationFloor = x.MutationFloor, WeightLuck = held.Rule.WeightLuck(x.Weight) }
		end
		if p3 ~= nil then
			final, drawnRarity = drawShelfContent(box.Rarity, itemZone, luck, zones, store.Event, store.SizeOdds, nextChance ~= nil or box.Zone ~= nil, opener, store.ExactRarity, p3)
		else
			final, drawnRarity = drawShelfContent(box.Rarity, itemZone, luck, zones, store.Event, store.SizeOdds, nextChance ~= nil or box.Zone ~= nil, opener, store.ExactRarity)
		end
		-- Cantin 06/12 (Features.WeightAllBoxes) : l'objet d'un colis de rayon d'événement reçoit son poids, tiré après
		-- lui avec la chance de cette ouverture (BoxWeight.Fill, plus haut) ; coupé : sans poids, comme avant.
		if final ~= nil then
			StoreHeistService.BoxWeight.Fill(final, if p3 ~= nil then p3.WeightLuck else luck)
		end
	end
	box.Model:SetAttribute(ShelfOpenState.StateAttribute, "Revealed")
	discard(box)
	if final == nil then
		-- Garde-fou (Config incohérente) : rien ne peut sortir de cette caisse, le rayon reste vide.
		warnOnce(`reveal.{box.Rarity}.{store.Zone}`, `aucun objet ne peut sortir d'une caisse {box.Rarity} en zone {store.Zone} (Config : ShelfOpen.BoxRarityOdds, Items) : rayon laissé vide`)
		if openingCount(store) == 0 then
			calmWitnesses(store)
		end
		return
	end
	local info: ItemInfo = {
		BoxRarity = box.Rarity,
		Content = final,
		Luck = luck,
		OpenerId = opening.ByUserId,
		ReservedUntil = os.clock() + ShelfOpen.ReserveTime,
		ReservedUntilServer = Workspace:GetServerTimeNow() + ShelfOpen.ReserveTime,
		Zone = if imposed then nil else box.Zone, -- a530 : zone de l'objet d'un colis étiqueté
	}
	placeItem(slot, info, nil)
	if openingCount(store) == 0 then
		calmWitnesses(store) -- c'était la dernière ouverture en cours dans ce magasin
	end
	local mutation = Mutations.Label(final.Mutation)
	local how = if adminContent then " (choix de l'admin, ForceNextUnbox)"
		elseif imposed then " (contenu imposé par le tuto, sans tirage)"
		elseif drawnRarity ~= final.Rarity then ` (tirée : {drawnRarity}, aucun objet nulle part)`
		else ""
	log(`{slot.Id} : l'objet sort, chance ×{luck}, caisse {box.Rarity} → objet {final.Rarity} ({final.ItemId}){how}{if mutation then ", " .. mutation else ""}, réservé {ShelfOpen.ReserveTime} s à {if opener then opener.Name else opening.ByUserId}`)
	announce(opener, final)
end

-- Lance l'ouverture du colis `box` de `slot` par `player` : chance tirée, attributs du contrat, témoins,
-- sortie programmée.
local function startOpening(player: Player, slot: Slot, box: ShelfBox)
	local store = slot.Store
	-- a476 (L-374) : la formule commune (Shared/OpenLuck) : tirage × événement (a167) × chance du serveur (a247) × BoxLuck.
	local luck = OpenLuck.Combine({
		Table = drawLuck(),
		Event = Workspace:GetAttribute("LiveEventShelfLuck"),
		Server = OpenLuck.ServerLuckFor(player), -- 01/12 (L-583) : rien pour un compte restreint ou inconnu
		Skill = OpenLuck.SkillFactorOf(player),
		Gift = OpenLuck.GiftFactorOf(player), -- 12/12 : cadeau du groupe (GroupGiftClaim), multiplie tout
	})
	-- a486 : modèle de chance R2 (OpenLuck.V2) à la place, chance personnelle comprise ; coupé : la ligne d'au-dessus.
	if OpenLuck.V2 then
		luck = drawLuckV2(player, true, Workspace:GetAttribute("LiveEventShelfLuck"))
	end
	-- Luck P3 additive (Cantin 18/12 nuit : « toutes les sources de Luck s'additionnent, partout » ; StoreHeistService.LuckP3,
	-- éteint : nil, rien ne change) : rayon d'événement (camion, fourgon blindé, Fortune Tower) : plus de ×N tiré, la chance
	-- de l'ouverture est la SOMME des ×N actifs (OpenLuck.P3Parts : dose, gamepass, Server Luck, Luck Rush, boost d'admin,
	-- chacun à part ; ×1 sans aucun) ; le méga tirage d'un admin s'y ajoute plus bas. Pas de crochetage ici : le tirage
	-- (reveal) prend Shared/LuckP3.EventLucks, coefficient plein.
	local p3Rule: any = if store.Event then StoreHeistService.LuckP3() else nil
	local p3Parts: any = nil
	if p3Rule ~= nil then
		p3Parts = OpenLuck.P3Parts(player, true, true)
		luck = p3Rule.Boosts(p3Parts)
	end
	local forced = luckOverride
	if forced and not store.Event then -- vague 42 : pas d'accroche du tuto sur un rayon d'événement
		-- Accroche du tuto (a107, SetLuckOverride) : une chance finie ≥ 1, sinon le tirage normal.
		-- Vague 32 : le contenu n'est pas encore tiré ; Rarity = rareté de la caisse, ItemId = "".
		local drawn: OverrideInfo = { StoreId = store.Id, SlotId = slot.Id, Zone = store.Zone, Rarity = box.Rarity, ItemId = "" }
		local ok, value = pcall(forced, player, drawn)
		if ok and type(value) == "number" and value >= 1 and value < math.huge then
			luck = value
		elseif not ok then
			warn(`[StoreHeistService] accroche SetLuckOverride : {value}`)
		end
	end
	-- Cantin 17/12 tard (Features.EventLootSofter / …Dev, Config/ArmoredVan.V2.Softer ; « réduis légèrement ce qui drop
	-- dans les camions et fourgons, on a des items énormes à chaque fois ») : rayon d'événement (camion, fourgon) : chance
	-- × LuckFactor (jamais sous 1) et chance minimale du fourgon ramenée à MinLuck. Lu à chaque ouverture. Coupé : comme avant.
	local softer: any = if store.Event then StoreHeistService.EventSofter() else nil
	if softer ~= nil and type(softer.LuckFactor) == "number" then
		luck = math.max(1, luck * softer.LuckFactor)
	end
	-- a516 : rayon d'événement à chance minimale (fourgon blindé V2, EventShelfOptions.MinLuck).
	local minLuck = store.MinLuck
	if minLuck and softer ~= nil and type(softer.MinLuck) == "number" then
		minLuck = math.min(minLuck, softer.MinLuck)
	end
	local p3Sum = luck -- Luck P3 : la somme (adoucie) d'avant le plancher de chance du fourgon, qui n'est pas une source
	if p3Parts ~= nil then
		-- Luck P3 : la chance MONTRÉE est la vraie Luck utile de l'ouverture (Shared/LuckP3.EventLucks : la somme, au moins la
		-- chance minimale du fourgon ramenée en Luck utile, MinLuck ÷ 1,66) : deux joueurs qui lisent le même « ×N LUCK » ont
		-- le même tirage de rareté et de poids.
		luck = p3Rule.EventLucks(p3Sum, minLuck).Rarity
	elseif minLuck and minLuck > luck and minLuck < math.huge then
		luck = minLuck
	end
	-- L-797 : méga tirage d'un admin (accroche AdminLuckBoost), comme dans startReveal (ici : rayons d'événement).
	if not (forced and not store.Event) and StoreHeistService.AdminLuckBoost ~= nil then
		local okBoost, boost = pcall(StoreHeistService.AdminLuckBoost :: any, player)
		if okBoost and type(boost) == "number" and boost > 1 and boost < math.huge then
			if p3Parts ~= nil then
				-- Luck P3 additive (Cantin : « tous les boosts administrateurs additifs ») : un ×N de plus dans la somme.
				p3Parts.Mega = boost
				p3Sum = p3Rule.Boosts(p3Parts)
				if softer ~= nil and type(softer.LuckFactor) == "number" then
					p3Sum = math.max(1, p3Sum * softer.LuckFactor)
				end
				luck = p3Rule.EventLucks(p3Sum, minLuck).Rarity
			else
				luck *= boost
			end
		end
	end
	-- 14/12 (ExactRarity, Fortune Vault) : la chance ne change pas la rareté : ni montée ni « ×N LUCK » montrées (×1) ; elle
	-- sert encore au poids de l'objet (reveal).
	local shownLuck = if store.ExactRarity then 1 else luck
	local delay = ShelfOpenState.revealDelay(shownLuck)
	local openAt = Workspace:GetServerTimeNow()
	local opening: Opening = { ByUserId = player.UserId, Luck = luck, OpenAt = openAt }
	if p3Parts ~= nil then
		opening.P3 = { Rule = p3Rule, Sum = p3Sum, Min = if minLuck and minLuck < math.huge then minLuck else nil }
	end
	box.Opening = opening
	local model = box.Model
	model:SetAttribute(ShelfOpenState.ByAttribute, player.UserId)
	model:SetAttribute(ShelfOpenState.AtAttribute, openAt)
	model:SetAttribute(ShelfOpenState.LuckAttribute, shownLuck)
	model:SetAttribute(ShelfOpenState.RevealAtAttribute, openAt + delay)
	-- 05/12 (Features.TruckBoxZoneLuck) : zone de l'échelle d'affichage de la luck (colis du camion ou du fourgon) ;
	-- interrupteur coupé : aucun attribut, comme avant.
	local luckZone = StoreHeistService.TruckLuck:ZoneFor(store, box)
	if luckZone ~= nil then
		model:SetAttribute(ShelfOpenState.LuckZoneAttribute, luckZone)
	end
	model:SetAttribute(ShelfOpenState.StateAttribute, "Opening") -- en dernier : les autres sont déjà lisibles
	-- L-118 : plus de témoins pendant l'ouverture (ils ont fui à la casse) ; seul le vigile compte, à la fin du chrono.
	task.delay(delay, function()
		if box.Opening == opening then
			reveal(slot, box, luck)
		end
	end)
	log(`{player.Name} ouvre la caisse {box.Rarity} {slot.Name} de {store.Id} : chance ×{luck}, sortie dans {math.round(delay * 10) / 10} s`)
end

-- La police est appelée pour ce magasin (WitnessService.OnCall) : chaque ouverture en cours s'arrête là,
-- ShelfRevealAt avancé à maintenant, l'objet sort tout de suite avec la chance atteinte à cet instant.
local function onPoliceCalled(model: Model)
	local store = stores[model]
	if store == nil then
		return
	end
	local now = Workspace:GetServerTimeNow()
	for _, slot in store.Slots do
		local box = slot.Box
		local opening = if box then box.Opening else nil
		if box and opening and not opening.Cinematic then -- vague 62 : une cinématique n'a pas de montée à couper
			local reached = ShelfOpenState.luckAt(opening.OpenAt, opening.Luck, now)
			box.Model:SetAttribute(ShelfOpenState.RevealAtAttribute, now)
			log(`{slot.Id} : police appelée pendant la montée, la chance s'arrête à ×{reached} (tirée : ×{opening.Luck})`)
			reveal(slot, box, reached)
		end
	end
end

-- Raison du refus d'une ouverture du colis de `slot`, ou nil si elle est permise maintenant.
local function openRefusal(player: Player, slot: Slot, lenient: boolean): string?
	local store = slot.Store
	if not store.Open then
		return "magasin fermé"
	end
	local box = slot.Box
	if box == nil or not box.Landed then
		return if slot.Item then "colis déjà ouvert" else "rayon vide"
	end
	if box.Opening then
		return "ouverture déjà lancée"
	end
	if player ~= store.Breaker and os.clock() < store.ExclusiveUntil then
		return "avance du casseur"
	end
	if store.Event and (StoreHeistService :: any).EventGate and (StoreHeistService :: any).EventGate(player, store.Id) then return "caisse d'événement pas pour lui (EventActionsService)" end
	return reachRefusal(player, slot, lenient)
end

-- Cinématique d'ouverture (vague 62 ; voir l'en-tête) ------------------------------

-- Le nouveau déroulé s'applique-t-il à ce magasin ? Jamais sur un rayon d'événement (camion, Fortune Tower) :
-- ils gardent l'ouverture d'avant.
local function singleBoxReveal(store: Store): boolean
	return not store.Event
end

-- Appels protégés de Shared/ItemWeight (a203) : une valeur absurde ou une erreur donne le repli (10 kg, taille 1,
-- aucune mutation de taille, classe Small), avec un avertissement unique.
local function finiteOr(value: any, fallback: number, minimum: number): number
	if type(value) == "number" and value == value and value >= minimum and value < math.huge then
		return value
	end
	return fallback
end

local function rollWeight(luck: number): number
	-- Cantin 06/12 : la fonction commune à tous les colis (Prize/Weigh.Roll : le même tirage, le même repli, avec le
	-- Random de ce service) ; absente (faux arbre d'un banc) : le tirage direct d'avant, juste en dessous.
	local weigh = StoreHeistService.BoxWeight.Module
	if weigh ~= nil then
		local kg, problem = weigh.Roll(random, luck)
		if problem ~= nil then
			warnOnce("weight.roll", problem)
		end
		return kg
	end
	local ok, kg = pcall(ItemWeight.Roll, random, luck)
	if not ok or finiteOr(kg, -1, 0) < 0 then
		warnOnce("weight.roll", `ItemWeight.Roll a échoué ou renvoyé {kg} : poids de repli {ShelfOpen.Reveal.TutorialWeight} kg`)
		return ShelfOpen.Reveal.TutorialWeight
	end
	return kg
end

local function sizeMutationFor(kg: number): string?
	local ok, size = pcall(ItemWeight.SizeMutationFor, kg)
	return if ok and type(size) == "string" then size else nil
end

local function scaleFor(kg: number): number
	local ok, scale = pcall(ItemWeight.ScaleFor, kg)
	return finiteOr(if ok then scale else nil, 1, 1e-3)
end

local function sizeClassFor(kg: number, freeHeight: number, modelHeight: number): string
	local ok, class = pcall(ItemWeight.SizeClassFor, kg, freeHeight, modelHeight)
	if ok and (class == "Small" or class == "Large" or class == "Colossal") then
		return class
	end
	warnOnce("weight.class", `ItemWeight.SizeClassFor a échoué ou renvoyé {class} : classe Small`)
	return "Small"
end

-- Hauteur libre au-dessus du rayon `slot`, jusqu'au haut du volume Bounds (le plafond du magasin).
local function freeHeightAbove(slot: Slot): number
	local bounds = slot.Store.Bounds
	if bounds == nil then
		return V0_FREE_HEIGHT
	end
	local top = bounds.Position.Y + extentAlong(bounds.CFrame, bounds.Size, Vector3.yAxis) / 2
	return math.max(top - slot.Attachment.WorldPosition.Y, 0)
end

-- Hauteur du modèle de l'objet à la taille 1 : ITM_<ItemId> de Clément, sinon le bloc V0.
local function modelHeightOf(itemId: string): number
	local def = Items.ById[itemId]
	local template = if def then boxTemplate(def.Asset) else nil
	if template and template:IsA("BasePart") then
		return template.Size.Y
	elseif template and template:IsA("Model") then
		local ok, size = pcall(function(): Vector3
			return (template :: Model):GetExtentsSize()
		end)
		if ok and typeof(size) == "Vector3" and size.Y > 0 then
			return size.Y
		end
	end
	return V0_ITEM_SIZE.Y
end

-- Plafond du magasin cassé (attribut CeilingBroken, visuel côté client) tant qu'une cinématique Large ou
-- Colossal y joue, puis réparé Reveal.CeilingRepairSeconds s après la fin de la dernière.
local function breakCeiling(store: Store)
	local entry = ceilings[store]
	if entry == nil then
		entry = { Count = 0, Token = 0 }
		ceilings[store] = entry
	end
	local ceiling = entry :: Ceiling
	ceiling.Count += 1
	ceiling.Token += 1 -- une réparation déjà programmée ne fait plus rien
	store.Model:SetAttribute(ShelfOpenState.CeilingAttribute, true)
end

local function repairCeilingLater(store: Store)
	local entry = ceilings[store]
	if entry == nil then
		return
	end
	entry.Count = math.max(entry.Count - 1, 0)
	if entry.Count > 0 then
		return
	end
	entry.Token += 1
	local token = entry.Token
	task.delay(ShelfOpen.Reveal.CeilingRepairSeconds, function()
		if ceilings[store] == entry and entry.Token == token and entry.Count == 0 then
			ceilings[store] = nil
			store.Model:SetAttribute(ShelfOpenState.CeilingAttribute, false)
			log(`{store.Id} : plafond réparé`)
		end
	end)
end

local function setProtected(player: Player, on: boolean)
	pcall(function()
		player:SetAttribute(ShelfOpenState.ProtectedAttribute, if on then true else nil)
	end)
	local setter = setSpeedModifier
	if setter then
		local ok, err = pcall(function()
			setter(player, REVEAL_SPEED_KEY, if on then 0 else nil)
		end)
		if not ok then
			warn(`[StoreHeistService] StatsService.SetSpeedModifier({player.Name}, {REVEAL_SPEED_KEY}) : {err}`)
		end
	end
end

-- Remote de la cinématique (Net/Definitions) ; erreur avalée et signalée : jamais de cinématique bloquée.
local function fireReveal(name: string, ...: any)
	local ok, err = pcall(function(...: any)
		(Net.Server :: any)[name]:FireAll(...)
	end, ...)
	if not ok then
		warnOnce(`fire.{name}`, `Net.Server.{name}:FireAll : {err}`)
	end
end

-- a493 (Cantin, 26/11 : « +$X/s » de l'ouverture différent du $/s exposé) : revenu de l'objet `content` tel que la
-- boutique le comptera une fois rangé (UnboxService.stowItem : mutation et poids nettoyés, aucun pour un objet du tuto ;
-- DisplayService.itemIncome), envoyé avec RevealStarted ; le client le montre tel quel. nil si illisible.
local function revealIncome(content: Content): number?
	local ok, value = pcall(function(): any
		local def = Items.ById[content.ItemId]
		local tutorial = def ~= nil and def.TutorialOnly == true
		local mutation = if tutorial then nil else Mutations.Sanitize(content.Mutation)
		local weight = if tutorial then nil else ItemWeight.Sanitize(content.Weight)
		return Formulas.RoundIncome(Formulas.ItemIncome(content.ItemId) * Mutations.IncomeMultiplier(mutation, weight))
	end)
	if ok and type(value) == "number" and value == value and value >= 0 and value < math.huge then
		return value
	end
	return nil
end

-- Chrono du braquage repris pour l'ouvreur à la fin de sa cinématique, s'il n'a pas pu porter son objet
-- (repli) : celui qu'il lui restait au début, ou le vigile de fin de chrono tout de suite s'il était fini.
-- Avec son objet sur la tête, rien : le vigile lié à l'objet le poursuit déjà (GuardService, a114).
local function resumeChrono(session: Reveal, carried: boolean)
	local player = session.Player
	local store = session.Slot.Store
	if carried or player.Parent ~= Players or not live(store) or not store.Open or not store.Entered[player] then
		return
	end
	local function chaseIfInside()
		local root = rootOf(player)
		local bounds = store.Bounds
		local chase = chaseIntruder
		if StoreHeistService.Stealth.On() then
			return -- L-616 : plus de vigile de fin de chrono
		end
		if chase and root and (bounds == nil or inside(bounds, root.Position)) and not isCarrying(player) then
			local ok, err = pcall(chase, player, store.Model)
			if not ok then
				warn(`[StoreHeistService] GuardService.ChaseIntruder({player.Name}) : {err}`)
			end
		end
	end
	local left = session.ChronoLeft
	if left == nil or left <= 0 then
		if store.ChronoOver then
			chaseIfInside()
		end
		return
	end
	local endsAt = Workspace:GetServerTimeNow() + left
	local paused: PausedChrono = { Store = store, EndsAt = endsAt, Token = store.Token }
	pausedChronos[player] = paused
	store.Viewers[player] = true
	Net.Server.HeistTimer:Fire(player, store.Id, endsAt)
	task.delay(left, function()
		if pausedChronos[player] ~= paused then
			return
		end
		pausedChronos[player] = nil
		if store.Token ~= paused.Token or not live(store) then
			return
		end
		hideTimer(store, player)
		if store.ChronoOver and store.Entered[player] then
			chaseIfInside()
		end
	end)
end

-- Fin de la cinématique `session` (RevealDone de l'ouvreur, plafond de temps, sortie ou mort), une seule fois :
-- protection levée, RevealEnded à tous, colis retiré, objet porté d'office (CarryService, le vigile lié part
-- à cette prise comme à une prise sur le rayon) ; sinon (mort, parti, portage refusé) posé sur le rayon,
-- réservé ShelfOpen.ReserveTime s à l'ouvreur s'il est encore là. Le chrono reprend.
local function finishReveal(session: Reveal, why: string, gone: boolean?)
	if session.Ended then
		return
	end
	-- L-604 (LockpickOnOpen) : série de crochetage encore en cours (joueur parti ou mort, colis retiré) : elle s'arrête là
	-- et l'objet est tiré avec la luck gagnée jusque-là (StoreHeistService.Pick.Resolve : la cinématique tirée prend la
	-- place de l'attente, même RevealId), puis la fin habituelle ; colis retiré : aucun tirage, la fin de l'attente.
	if session.Pick ~= nil then
		session = StoreHeistService.Pick.Resolve(session, why)
		if session.Ended then
			return
		end
	end
	session.Ended = true
	local player = session.Player
	if reveals[player] == session then
		reveals[player] = nil
	end
	revealsById[session.Id] = nil
	setProtected(player, false)
	fireReveal("RevealEnded", session.Id)
	if StoreHeistService.Smash ~= nil then
		pcall(StoreHeistService.Smash.Ended, player, session.Id) -- L-953
	end
	local slot, box = session.Slot, session.Box
	if box.Model:GetAttribute(ShelfOpenState.RevealIdAttribute) == session.Id then
		box.Model:SetAttribute(ShelfOpenState.RevealIdAttribute, nil) -- a421 : jamais un colis marqué pour toujours
	end
	local store = slot.Store
	if session.Ceiling then
		repairCeilingLater(store)
	end
	local seconds = math.round((os.clock() - session.StartedAt) * 10) / 10
	if slot.Box ~= box or box.Opening ~= session.Opening or not live(store) then
		log(`cinématique {session.Id} de {player.Name} finie ({why}, {seconds} s) : colis retiré entre-temps, aucun objet`)
		if live(store) and openingCount(store) == 0 then
			calmWitnesses(store)
		end
		return
	end
	box.Opening = nil
	slot.Box = nil
	discard(box)
	local info = session.Info
	local present = not gone and player.Parent == Players -- PlayerRemoving : encore dans Players
	local carried = false
	if present and rootOf(player) ~= nil then
		local payload = payloadFor(slot, info)
		outItems[payload] = { Slot = slot, Info = info, Partners = partnersOf(slot.Store, player) }
		-- L-616, grâce B : il retrouve ses déplacements maintenant (setProtected plus haut) ; le vigile de jour ne part pas
		-- parce qu'il le voit pendant Guards.Stealth.CarryGrace s (GuardService.SetCarryGrace, avant la prise d'office).
		local stealth = StoreHeistService.Stealth
		if stealth.On() and stealth.Grace ~= nil and not store.Event then
			pcall(stealth.Grace, player)
		end
		local ok, started = pcall(CarryService.StartCarry, player, payload)
		if ok and started == true then
			carried = true
		else
			outItems[payload] = nil
			if not ok then
				warn(`[StoreHeistService] CarryService.StartCarry : {started}`)
				StoreHeistService.UndoCarry(player, payload) -- 22/12
			end
		end
	end
	if not carried then
		local reserve = if present then ShelfOpen.ReserveTime else 0
		info.ReservedUntil = os.clock() + reserve
		info.ReservedUntilServer = Workspace:GetServerTimeNow() + reserve
		placeItem(slot, info, nil)
	end
	if openingCount(store) == 0 then
		calmWitnesses(store)
	end
	local content = info.Content
	local mutation = Mutations.Label(content.Mutation)
	local where = if carried then "sur sa tête" elseif present then `posé sur {slot.Name}, réservé {ShelfOpen.ReserveTime} s` else `posé sur {slot.Name}`
	log(`cinématique {session.Id} de {player.Name} finie ({why}, {seconds} s) : {content.Rarity} ({content.ItemId}), {content.Weight} kg{if mutation then ", " .. mutation else ""}, {where}`)
	announce(if present then player else nil, content)
	resumeChrono(session, carried or not present) -- parti : rien à reprendre
end

-- Lance l'ouverture du colis `box` de `slot` par `player` dans le nouveau déroulé : chance de la boîte (seule
-- source, Config/ShelfOpen.Reveal), contenu tiré tout de suite (accroche du tuto, sinon rareté par la caisse et
-- la chance, objet, mutation d'effet, poids, mutation de taille par le poids), puis la cinématique.
-- L-604 (Features.LockpickOnOpen ; StoreHeistService.Pick) : allumé, la chance est tirée et les accroches lues comme
-- avant (cette chance est la base de l'ouverture), puis cette fonction ATTEND la fin de la série de crochetage
-- (StoreHeistService.Pick.Wait : elle rend la main, sa tâche reprend quand la série finit) avant de tirer l'objet avec
-- la luck finale, base + crochetage, et de lancer la cinématique. Interrupteur coupé : aucune attente, comme avant.
local function startReveal(player: Player, slot: Slot, box: ShelfBox)
	local store = slot.Store
	local config = ShelfOpen.Reveal
	-- La chance liée au temps (montée, police) n'existe pas ici ; le bonus des événements est coupé par V0.
	-- 11/12 (admin abuse) : bonus des événements coupé, la chance du boost Luck seule compte (AdminAbuseShelfLuck,
	-- AdminAbuseService) ; allumé, LiveEventShelfLuck la comprend déjà (EventService.SetOverlay).
	-- a476 (L-374) : la formule commune (Shared/OpenLuck) ; chance du serveur (a247) et BoxLuck toujours comptées.
	local luck = OpenLuck.Combine({
		Table = if config.TableLuck then drawLuck() else 1,
		Event = if config.EventLuck then Workspace:GetAttribute("LiveEventShelfLuck") else Workspace:GetAttribute("AdminAbuseShelfLuck"),
		Server = OpenLuck.ServerLuckFor(player), -- 01/12 (L-583) : rien pour un compte restreint ou inconnu
		Skill = OpenLuck.SkillFactorOf(player),
		Gift = OpenLuck.GiftFactorOf(player), -- 12/12 : cadeau du groupe (GroupGiftClaim), multiplie tout
	})
	-- a486 : modèle de chance R2 (OpenLuck.V2) à la place, chance personnelle comprise ; coupé : la ligne d'au-dessus.
	if OpenLuck.V2 then
		luck = drawLuckV2(player, config.TableLuck, if config.EventLuck then Workspace:GetAttribute("LiveEventShelfLuck") else Workspace:GetAttribute("AdminAbuseShelfLuck"))
	end
	-- Luck P3 additive (validation finale de Cantin, 18/12 nuit ; StoreHeistService.LuckP3, éteint : nil, rien ne change) :
	-- plus de ×N tiré. La chance de l'ouverture est la SOMME des ×N actifs (OpenLuck.P3Parts : dose, gamepass, Server Luck,
	-- Luck Rush, boost d'admin, chacun à part ; Shared/LuckP3.Boosts ; ×1 sans aucun), la même pour deux joueurs aux mêmes
	-- bonus ; le méga tirage d'un admin s'y ajoute plus bas. Elle est lue ICI, une fois : un bonus qui finit ou change
	-- pendant la série de crochetage ne change plus cette ouverture. Elle reste la base de la série et du compteur (mise en
	-- scène inchangée, +1 par réussite) ; le tirage, plus bas, y ajoute les coefficients du crochetage.
	local p3Rule: any = StoreHeistService.LuckP3()
	local p3Parts: any = nil
	if p3Rule ~= nil then
		p3Parts = OpenLuck.P3Parts(player)
		luck = p3Rule.Boosts(p3Parts)
	end
	-- a527 : choix de l'admin d'abord (ForceNextUnbox), avant les accroches du tuto (ni sa chance ni son objet ne passent
	-- par-dessus). L'objet choisi est traité comme un objet tiré : coups, gains visuels, montée de la caisse jusqu'à sa
	-- rareté, vraie cote, carte ITEM SECURED ; seule la chance de l'ouverture reste celle tirée ici.
	local adminContent = adminContentFor(player, slot, box.Rarity)
	local forced = luckOverride
	if adminContent then
		forced = nil -- a527 : pas de chance du tuto sur un choix de l'admin
	end
	local luckForced = false
	if forced then
		local drawn: OverrideInfo = { StoreId = store.Id, SlotId = slot.Id, Zone = store.Zone, Rarity = box.Rarity, ItemId = "" }
		local ok, value = pcall(forced, player, drawn)
		if ok and type(value) == "number" and value >= 1 and value < math.huge then
			luck = value
			luckForced = true -- a523 : chance imposée par le tuto, aucun gain des coups par-dessus
		elseif not ok then
			warn(`[StoreHeistService] accroche SetLuckOverride : {value}`)
		end
	end
	local pending: Content = { Rarity = box.Rarity, ItemId = "", Mutation = nil }
	local given = if adminContent then pending else contentFor(player, slot, pending)
	local imposed = given ~= pending
	-- L-797 : méga tirage d'un admin pour ce joueur (accroche AdminLuckBoost), sur un contenu tiré seulement.
	if not adminContent and not imposed and not luckForced and StoreHeistService.AdminLuckBoost ~= nil then
		local okBoost, boost = pcall(StoreHeistService.AdminLuckBoost :: any, player)
		if okBoost and type(boost) == "number" and boost > 1 and boost < math.huge then
			if p3Parts ~= nil then
				-- Luck P3 additive (Cantin : « tous les boosts administrateurs additifs ») : un ×N de plus dans la somme.
				p3Parts.Mega = boost
				luck = p3Rule.Boosts(p3Parts)
			else
				luck *= boost
			end
		end
	end
	-- L-604 (LockpickOnOpen ; StoreHeistService.Pick) : série de crochetage AVANT le tirage. La chance tirée ci-dessus est
	-- la base de cette ouverture ; l'objet n'est tiré, plus bas, qu'à la fin de la série, avec la luck finale. Jamais sur
	-- un contenu ou une chance imposés (tuto). Dès maintenant, comme pendant la cinématique : colis marqué (plus d'invite,
	-- aucune 2e ouverture), ouvreur protégé et immobile, son chrono en pause, ni prise ni autre ouverture pour lui.
	-- L'attente porte déjà le RevealId de la cinématique qui suivra. `picked` : ce que la série a rendu (nil : pas de série).
	local picked: any = nil
	-- L-941 (Features.LockpickSkill) : seulement si l'ouvreur a le crochetage (tuile Box Luck ≥ 1, Pick.Allowed) ; sinon
	-- l'ouverture se fait comme sans crochetage.
	if not imposed and not luckForced and StoreHeistService.Pick.On() and StoreHeistService.Pick.Allowed(player) then
		local startedAt = Workspace:GetServerTimeNow()
		local waitingFor: Opening = { ByUserId = player.UserId, Luck = luck, OpenAt = startedAt, Cinematic = true }
		box.Opening = waitingFor
		revealCount += 1
		local waitingId = `R{revealCount}`
		box.Model:SetAttribute(ShelfOpenState.RevealIdAttribute, waitingId)
		local waiting: Reveal = {
			Id = waitingId,
			Player = player,
			Slot = slot,
			Box = box,
			Opening = waitingFor,
			Info = {
				BoxRarity = box.Rarity,
				Content = pending, -- aucun objet tiré encore
				Luck = luck,
				OpenerId = player.UserId,
				ReservedUntil = 0,
				ReservedUntilServer = 0,
			},
			SizeClass = "Small",
			StartedAt = os.clock(),
			ChronoLeft = if store.Open and not store.ChronoOver then math.max(store.EndsAt - startedAt, 0) else nil,
			Ceiling = false,
			Ended = false,
			Pick = { Id = waitingId, Base = luck, Luck = luck },
		}
		reveals[player] = waiting
		revealsById[waitingId] = waiting
		holds[player] = nil
		openHolds[player] = nil
		setProtected(player, true)
		hideTimer(store, player)
		-- La série commence (RevealPick à tous, LockpickRound à l'ouvreur) et cette fonction rend la main jusqu'à sa fin
		-- (4 réussites, un test raté ou trop lent ; joueur parti ou mort : StoreHeistService.Pick.Resolve). nil : le colis
		-- a été retiré entre-temps, rien n'est tiré (l'attente est finie par finishReveal).
		picked = StoreHeistService.Pick.Wait(waiting)
		if picked == nil then
			return
		end
		luck = picked.Luck -- la luck finale de l'ouverture : base + crochetage (Shared/Lockpick.OpenLuck)
	end
	local content: Content? = nil
	local drawnRarity = box.Rarity
	if adminContent then
		content = adminContent
		drawnRarity = adminContent.Rarity
	elseif imposed then
		-- Contenu imposé par le tuto, sans tirage : ni mutation, ni poids tiré.
		content = { Rarity = given.Rarity, ItemId = given.ItemId, Mutation = nil, Weight = config.TutorialWeight }
		-- Cantin 14/12 (TutorialNightRescue) : la marque du tuto suit cette nouvelle table (contentFor a marqué `given`).
		if StoreHeistService.TutorialMark.Contents[given] then
			StoreHeistService.TutorialMark.Contents[content] = true
		end
	elseif p3Rule ~= nil and not luckForced then
		-- Luck P3 additive (Cantin 18/12) : Luck de rareté, de poids et de mutation = (somme des ×N − 1) + coefficient du
		-- crochetage (réussites de la série ; sans série, donc sans la compétence : aucune réussite, exactement comme 0/4). La
		-- somme est la base de l'ouverture, d'avant le crochetage. Aucun autre hasard que les tirages de rareté, d'objet, de
		-- poids et de mutation. Une chance imposée par le tuto (luckForced) garde le tirage d'avant, juste en dessous.
		local x = p3Rule.Lucks(if picked ~= nil then picked.Base else luck, if picked ~= nil then picked.Hits else 0)
		local drawn, wanted = drawShelfContent(box.Rarity, store.Zone, luck, nil, nil, nil, nil, player, nil, { Rule = p3Rule, Rarity = x.Rarity, Mutation = x.Mutation, MutationFloor = x.MutationFloor })
		drawnRarity = wanted
		if drawn then
			local weight = rollWeight(p3Rule.WeightLuck(x.Weight))
			content = {
				Rarity = drawn.Rarity,
				ItemId = drawn.ItemId,
				Mutation = Mutations.Sanitize({ Size = sizeMutationFor(weight), Effect = if drawn.Mutation then drawn.Mutation.Effect else nil }),
				Weight = weight,
			}
		end
	else
		-- Cantin 17/12 (Features.LuckRecalLockpick) : après une série de crochetage, la chance du TIRAGE (rareté, poids) est
		-- recalée sur l'avant-crochetage (Shared/LuckRecal : toutes les réussites = la base). Ce `luck` ne vaut que dans ce
		-- bloc (les deux tirages) ; celui d'au-dessus, affiché et gardé dans l'ouverture, ne change pas.
		local recal: any = if picked ~= nil then Shared:FindFirstChild("LuckRecal") else nil
		local luck: number = if recal ~= nil then (require(recal) :: any).DrawLuck(picked.Base, luck) else luck
		local drawn, wanted = drawShelfContent(box.Rarity, store.Zone, luck, nil, nil, nil, nil, player)
		drawnRarity = wanted
		if drawn then
			local weight = rollWeight(luck)
			local effect = if drawn.Mutation then drawn.Mutation.Effect else nil
			content = {
				Rarity = drawn.Rarity,
				ItemId = drawn.ItemId,
				-- Le poids remplace la mutation de taille tirée (Cantin) ; la mutation d'effet reste un tirage à part.
				Mutation = Mutations.Sanitize({ Size = sizeMutationFor(weight), Effect = effect }),
				Weight = weight,
			}
		end
	end
	-- a523 (L-462, Shared/UnboxPlan.hitLuck), a526 : gains des coups visuels, le tirage garde la chance de base (Cantin
	-- 28/11). Tirés ici par le serveur, APRÈS l'objet, sa rareté, son poids et ses mutations (tirés juste au-dessus avec
	-- `luck`, la chance de base, exactement comme interrupteur coupé : mêmes graines, même tirage). Ils ne servent qu'à
	-- l'affichage (« +0.2 LUCK », séries, SUPER LUCK!, compteur jusqu'à « ×F LUCK », F = UnboxPlan.hitsFinal) : `luck`
	-- n'est jamais remplacée, la cote (1 IN N), Info.Luck, Opening.Luck et les améliorations gardent la vraie chance.
	-- La base (2 décimales) va dans le plan avec les gains. Jamais sur un contenu ou une chance imposés (tuto).
	local baseLuck = luck
	local shownLuck = luck -- a526 : chance affichée à la fin des coups (visuel seulement : journal)
	local hits: { string }? = nil
	local hitModule: any = Shared:FindFirstChild("UnboxPlan")
	-- L-604 (LockpickOnOpen) : jamais après une série de crochetage (`picked`) : le compteur montre la vraie luck finale.
	if picked ~= nil then
		hitModule = nil
	end
	if content ~= nil and not imposed and not luckForced and hitModule and (Unbox :: any).New and (Unbox :: any).New.Enabled == true and luck < 1e6 then
		local ok, drawnHits, shown = pcall(function(): (any, any)
			local UnboxPlan = require(hitModule) :: any
			if not UnboxPlan.hitLuck() then
				return nil, nil
			end
			local list = UnboxPlan.hitsDraw(function(): number
				return random:NextNumber()
			end)
			baseLuck = UnboxPlan.planLuck(luck)
			return list, UnboxPlan.hitsFinal(baseLuck, list)
		end)
		if ok and type(drawnHits) == "table" and type(shown) == "number" and shown >= 1 and shown < math.huge then
			hits = drawnHits
			shownLuck = shown
		else
			baseLuck = luck
			if not ok then
				warnOnce("unbox.hits", `gains des coups impossibles ({drawnHits}) : chance tirée seule`)
			end
		end
	end
	if content == nil then
		-- Garde-fou (Config incohérente), comme reveal : rien ne peut sortir de cette caisse, le rayon reste vide.
		warnOnce(`reveal.{box.Rarity}.{store.Zone}`, `aucun objet ne peut sortir d'une caisse {box.Rarity} en zone {store.Zone} (Config : ShelfOpen.BoxRarityOdds, Items) : rayon laissé vide`)
		slot.Box = nil
		discard(box)
		if picked ~= nil then
			finishReveal(picked.Waiting, "aucun objet tiré") -- L-604 : l'attente de la série finit (ouvreur libéré)
		end
		return
	end
	local final = content :: Content
	local weight = final.Weight or config.TutorialWeight
	local weightScale = scaleFor(weight)
	-- a496 (Cantin, 26/11 ; DisplaySize.Everywhere) : au moins la taille par rareté, sans plafond ; la classe de taille suit
	-- la taille montrée (un objet remonté par sa rareté qui touche le plafond du magasin est Large et le casse, a220).
	local finalDef = Items.ById[final.ItemId]
	local scale = everywhereScale(if finalDef then boxTemplate(finalDef.Asset) else nil, final.Rarity, weight, weightScale)
	local sizeClass = sizeClassFor(weight, freeHeightAbove(slot), modelHeightOf(final.ItemId) * (scale / weightScale))
	local openAt = Workspace:GetServerTimeNow()
	local opening: Opening = { ByUserId = player.UserId, Luck = luck, OpenAt = openAt, Cinematic = true }
	box.Opening = opening
	-- Aucun attribut ShelfOpen* sur le colis (a204) : l'ouverture d'avant ne joue pas chez le client par-dessus la
	-- cinématique ; l'état est sur le serveur seul (box.Opening, Cinematic).
	revealCount += 1
	local id = `R{revealCount}`
	if picked ~= nil then
		-- L-604 : après une série de crochetage, la cinématique garde le RevealId de l'attente (les clients passent de la
		-- scène de crochetage à la cinématique sur ce même RevealId) ; aucun numéro neuf.
		revealCount -= 1
		id = picked.Id
	end
	-- a421 (L-316) : seule marque du colis pendant la cinématique (ShelfOpenState.RevealIdAttribute) : son invite s'éteint
	-- chez tous les clients, l'ouvreur compris. Le refus d'une 2e ouverture reste ici (box.Opening : openRefusal).
	box.Model:SetAttribute(ShelfOpenState.RevealIdAttribute, id)
	local session: Reveal = {
		Id = id,
		Player = player,
		Slot = slot,
		Box = box,
		Opening = opening,
		Info = {
			BoxRarity = box.Rarity,
			Content = final,
			Luck = luck,
			OpenerId = player.UserId,
			ReservedUntil = 0, -- posé à la fin s'il reste sur le rayon (finishReveal)
			ReservedUntilServer = 0,
		},
		SizeClass = sizeClass,
		StartedAt = os.clock(),
		ChronoLeft = if store.Open and not store.ChronoOver then math.max(store.EndsAt - openAt, 0) else nil,
		Ceiling = sizeClass == "Large" or sizeClass == "Colossal",
		Ended = false,
	}
	if picked ~= nil then
		-- L-604 : après une série de crochetage, l'ouverture a commencé avec elle : son début, et le chrono qu'il lui
		-- restait alors (en pause depuis). Cette cinématique prend la place de l'attente dans les deux tables ci-dessous
		-- (même RevealId) ; l'attente est finie.
		session.StartedAt = picked.StartedAt
		session.ChronoLeft = picked.ChronoLeft
		picked.Waiting.Ended = true
	end
	reveals[player] = session
	revealsById[id] = session
	holds[player] = nil
	openHolds[player] = nil
	setProtected(player, true)
	hideTimer(store, player)
	if session.Ceiling then
		breakCeiling(store)
	end
	local effect = if final.Mutation and final.Mutation.Effect then final.Mutation.Effect else ""
	-- Bornes du remote (Net/Definitions : poids 1 000 000 kg, taille 100 au plus).
	-- Vague 73 (a251, L-236 ; Config/Unbox.New) : plan de la nouvelle ouverture (actions du perso, rareté montrée après
	-- chacune, cote finale), tiré ici une fois l'objet tiré, envoyé à tous ; le plafond de la phase suit sa durée. Coupé,
	-- module absent ou plan impossible : la cinématique et le plafond d'avant.
	local plan: string? = nil
	local maxSeconds: number = config.RevealMaxSeconds[sizeClass] or config.DefaultMaxSeconds
	local newUnbox: any = (Unbox :: any).New
	local planModule: any = Shared:FindFirstChild("UnboxPlan")
	if newUnbox and newUnbox.Enabled == true and planModule then
		local ok, text, seconds = pcall(function(): (any, any)
			local UnboxPlan = require(planModule) :: any
			-- Vague 74 (a257, L-253) : améliorations du colis tirées à part de l'objet (aucune pour un contenu imposé),
			-- depuis la rareté du colis ; le nombre d'actions et le plafond suivent le plan tiré.
			local zoneRarities = ShelfBoxes.ZoneRarities[store.Zone]
			local upgrades = if imposed then 0 else UnboxPlan.upgrades(box.Rarity, luck, function(): number
				return random:NextNumber()
			end, if zoneRarities then zoneRarities[#zoneRarities] else nil) -- vague 76 : jamais au-dessus de la zone
			-- Vague 75 (a259, L-262 point 1), vague 76 : la cote finale est 1 / la vraie chance d'avoir cet objet, avec sa
			-- mutation et sa taille, sur un emplacement de rayon de sa zone (Shared/ItemOdds, arrondi Formulas.UnboxOdds),
			-- sans lien avec la caisse trouvée. Contenu imposé : la plage.
			local odds: number? = nil
			if not imposed and newUnbox.RealOdds ~= false then
				local ItemOdds = require(Shared.ItemOdds) :: any
				local chance = ItemOdds.Chance(final.ItemId, final.Mutation)
				odds = if chance then Formulas.UnboxOdds(chance) else nil
			end
			-- a462 (décision de Cantin, 25/11) : interrupteur allumé, le colis monte jusqu'à la rareté de l'objet, ni plus ni moins.
			local climb: boolean? = nil
			upgrades, climb = UnboxPlan.shelfClimb(box.Rarity, final.Rarity, upgrades)
			-- a462 (L-376) : la chance de l'ouvreur va dans le plan (« ×N LUCK » pendant les coups), interrupteur allumé.
			local planLuck: number? = if UnboxPlan.luckClimbs() == true then luck else nil
			-- a523 (L-462), a526 : avec les gains des coups (visuels, le tirage garde la chance de base, Cantin 28/11), la
			-- base et les gains (le client montre la base, puis chaque gain).
			if hits then
				planLuck = baseLuck
			end
			-- L-604 (LockpickOnOpen) : après une série de crochetage, la luck finale (base + crochetage, celle du tirage)
			-- va toujours dans le plan : le compteur « ×N LUCK » la montre telle quelle.
			if picked ~= nil then
				planLuck = luck
			end
			local drawn = UnboxPlan.draw(final.Rarity, function(n: number): number
				return 1 + math.floor(random:NextNumber() * n)
			end, box.Rarity, upgrades, odds, climb, planLuck, hits)
			local parsed = UnboxPlan.parse(drawn)
			return drawn, UnboxPlan.serverMaxSeconds(final.Rarity, sizeClass, if parsed then #parsed.Steps else nil)
		end)
		if ok and type(text) == "string" and type(seconds) == "number" and seconds > 0 and seconds < math.huge then
			plan = text
			maxSeconds = math.max(maxSeconds, seconds)
			-- L'outil de l'action va dans la main droite de l'ouvreur : son outil à lui est rangé (comme au portage,
			-- CarryService.StartCarry, qui suit de toute façon à la fin).
			pcall(function()
				local character = player.Character
				local humanoid = if character then character:FindFirstChildOfClass("Humanoid") else nil
				if humanoid then
					humanoid:UnequipTools()
				end
			end)
		elseif not ok then
			warnOnce("unbox.plan", `plan de la nouvelle ouverture impossible ({text}) : cinématique d'avant`)
		end
	end
	-- L-441, L-538 (Cantin 28/11, variante B ; Shared/ZoneLuckScale, Features.ZoneLuckScale) : la zone du magasin, pour que
	-- le client AFFICHE la luck et la cote à l'échelle de la zone. Seulement ici (colis de rayon de magasin PNJ, avec un
	-- plan) : caisse exclusive, roue et cadeaux n'en envoient pas. Rien d'autre : le tirage au-dessus est déjà fait, et ni
	-- `luck`, ni la cote du plan, ni les journaux ne changent.
	local scaleZone: number? = nil
	local scaleModule: any = Shared:FindFirstChild("ZoneLuckScale")
	if plan ~= nil and scaleModule then
		local ok, zone = pcall(function(): any
			local ZoneLuckScale = require(scaleModule) :: any
			-- 03/12 (Cantin : « regarder le colis, de quelle zone il est, et recopier la même zone ») : un colis étiqueté
			-- « ZONE N » (box.Zone : camion, fourgon, rayon) s'affiche à l'échelle de sa zone ; sinon celle du rayon.
			return if ZoneLuckScale.on() then ZoneLuckScale.zone(box.Zone or store.Zone) else nil
		end)
		scaleZone = if ok and type(zone) == "number" then zone else nil
	end
	-- Cantin 21/12 (Features.ItemKeepsOdds) : l'objet garde le N que la cinématique va montrer (cote du plan, échelle de la
	-- zone) ; jamais un contenu imposé par le tuto (sa cote est décorative). Coupé : nil, comme avant.
	local keptOdds = Shared:FindFirstChild("KeptOdds")
	if plan ~= nil and not imposed and keptOdds then
		local ok, value = pcall(function(): any
			local parsed = (require(planModule) :: any).parse(plan)
			return (require(keptOdds :: any) :: any).Shown(parsed.Odds, scaleZone)
		end)
		final.Odds = if ok then value else nil
	end
	if scaleZone ~= nil then
		-- boxZone (13e) : rien sur un colis de rayon (le client lit son attribut BoxZone, a517).
		fireReveal("RevealStarted", player, store.Id, slot.Name, final.ItemId, final.Rarity, effect, math.min(weight, 1_000_000), math.min(scale, 100), sizeClass, id, plan, revealIncome(final), nil, scaleZone)
	else
		-- Interrupteur coupé : l'envoi d'avant, à l'identique.
		fireReveal("RevealStarted", player, store.Id, slot.Name, final.ItemId, final.Rarity, effect, math.min(weight, 1_000_000), math.min(scale, 100), sizeClass, id, plan, revealIncome(final))
	end
	if StoreHeistService.Smash ~= nil and not store.Event and not imposed then
		-- L-953 : session de casse de cette ouverture (StoreSmashService), après RevealStarted.
		pcall(StoreHeistService.Smash.Begin, player, store.Model, { Id = id, ItemId = final.ItemId, Weight = weight, Mutation = final.Mutation, Slot = slot.Attachment.WorldPosition })
	end
	task.delay(maxSeconds, function()
		finishReveal(session, "plafond de temps")
	end)
	local how = if adminContent then " (choix de l'admin, ForceNextUnbox)"
		elseif imposed then " (contenu imposé par le tuto, sans tirage)"
		elseif drawnRarity ~= final.Rarity then ` (tirée : {drawnRarity}, aucun objet nulle part)`
		else ""
	local mutation = Mutations.Label(final.Mutation)
	log(`{player.Name} ouvre la caisse {box.Rarity} {slot.Name} de {store.Id} : cinématique {id}, {if hits then `chance de tirage ×{luck} (gains visuels {table.concat(hits)}, affiché ×{shownLuck})` else `chance ×{luck}`}, objet {final.Rarity} ({final.ItemId}){how}, {weight} kg, taille ×{scale}, classe {sizeClass}{if mutation then ", " .. mutation else ""}, {maxSeconds} s au plus{if plan then `, plan {plan}` else ""}`)
	if picked ~= nil then
		log(`cinématique {id} : crochetage, {picked.Hits} test(s) réussi(s), chance de base ×{picked.Base} → chance du tirage ×{luck}`)
	end
end

-- L-604 (LockpickOnOpen ; voir StoreHeistService.Pick plus haut et le milieu de startReveal) : la série de crochetage
-- d'une ouverture. Ordre des événements, interrupteur allumé :
--   1. fin du maintien d'OpenShelfBox (mêmes refus qu'avant : lampe du vigile, témoins, portée…) : startReveal tire la
--      chance (la base), lit les accroches, pose l'attente (colis marqué, ouvreur protégé, chrono en pause) ;
--   2. Wait(session) : plan des gestes de la série (Shared/UnboxPlan.pickPlan, décoratif : rien de l'objet), RevealPick
--      à tous (la scène commence : colis au sol de l'allée, perso qui s'acharne, compteur à la luck de base), puis la
--      série (Reveal/OpenPick) : LockpickRound à l'ouvreur, ses appuis par LockpickPress ; à chaque test réussi,
--      RevealPick avec la luck gagnée (affichage). startReveal rend la main ici (coroutine.yield) ;
--   3. fin de la série (4 réussites, un test raté ou trop lent) : Resolve calcule la luck finale et fait reprendre
--      startReveal, qui tire l'objet avec elle et lance la cinématique d'avant (RevealStarted, même RevealId, sans gain
--      visuel des coups) ;
--   4. RevealDone ou plafond de temps : finishReveal, inchangé (grâce, prise d'office, vigile, chrono repris).
-- Joueur parti ou mort pendant la série : finishReveal passe par Resolve (série arrêtée, ses réussites comptent ; l'objet
-- est tiré avec la luck gagnée jusque-là et posé sur le rayon comme avant). Colis retiré : aucun tirage.
StoreHeistService.Pick.Wait = function(session: Reveal): any
	local pick: any = session.Pick
	local player, slot, box = session.Player, session.Slot, session.Box
	local store = slot.Store
	pick.Waiting = session
	pick.StartedAt = session.StartedAt
	pick.ChronoLeft = session.ChronoLeft
	local plan = ""
	local newUnbox: any = (Unbox :: any).New
	local planModule: any = Shared:FindFirstChild("UnboxPlan")
	if newUnbox and newUnbox.Enabled == true and planModule then
		local ok, text = pcall(function(): any
			local UnboxPlan = require(planModule) :: any
			return UnboxPlan.pickPlan(box.Rarity, function(n: number): number
				return 1 + math.floor(random:NextNumber() * n)
			end, pick.Base)
		end)
		if ok and type(text) == "string" then
			plan = text
			-- Comme à la cinématique : l'outil du geste va dans la main droite de l'ouvreur, le sien est rangé.
			pcall(function()
				local character = player.Character
				local humanoid = if character then character:FindFirstChildOfClass("Humanoid") else nil
				if humanoid then
					humanoid:UnequipTools()
				end
			end)
		elseif not ok then
			warnOnce("pick.plan", `plan de la scène de crochetage impossible ({text}) : la roue seule`)
		end
	end
	-- Échelle d'affichage de la zone, comme RevealStarted (L-441, L-538) : celle du colis, sinon celle du rayon.
	local pickZone: number? = nil
	local scaleModule: any = Shared:FindFirstChild("ZoneLuckScale")
	if plan ~= "" and scaleModule then
		local ok, zone = pcall(function(): any
			local ZoneLuckScale = require(scaleModule) :: any
			return if ZoneLuckScale.on() then ZoneLuckScale.zone(box.Zone or store.Zone) else nil
		end)
		pickZone = if ok and type(zone) == "number" then zone else nil
	end
	local rule: any = StoreHeistService.Pick.Rule
	local function announce(hits: number)
		local ok, luck = pcall(rule.OpenLuck, pick.Base, hits)
		fireReveal("RevealPick", player, store.Id, slot.Name, session.Id, plan, if ok and type(luck) == "number" then luck else pick.Base, hits, pickZone)
	end
	announce(0)
	-- Fin de l'attente : startReveal reprend (Resolve) ; sans cinématique lancée (colis retiré, tirage en erreur),
	-- l'attente elle-même finit (ouvreur libéré).
	local function resume(why: string)
		if session.Pick ~= pick then
			return -- déjà reprise (joueur parti, colis retiré)
		end
		local after = StoreHeistService.Pick.Resolve(session, why)
		if after == session and not session.Ended then
			finishReveal(session, "aucun objet tiré")
		end
	end
	local ok, started = pcall(StoreHeistService.Pick.Module.Start, player, {
		Hit = function(hits: number)
			if session.Pick == pick then
				announce(hits)
			end
		end,
		Done = function(hits: number, reason: string)
			if session.Pick == pick then
				pick.Hits = hits
				StoreHeistService.Pick.Measure(player, hits, reason, store.Zone) -- 18/12 : mesure seule (LockpickSeriesEvent)
				-- L-953 suite QTE : le tirage et le film attendent que la roue ait montré son résultat (FilmHold). Pendant cette
				-- attente rien ne change (série finie, réussites gardées dans pick.Hits, ouvreur toujours protégé) ; joueur
				-- parti ou mort, colis retiré, plafond de la série : finishReveal et le filet passent par Resolve, comme avant.
				local hold = StoreHeistService.Pick.FilmHold()
				if hold > 0 then
					task.delay(hold, function()
						resume(`série finie, {reason}`)
					end)
				else
					resume(`série finie, {reason}`)
				end
			end
		end,
		-- L-912 : textes de la roue à l'échelle de la zone (« +1.5M LUCK »), juste visuels ; la vraie luck reste base + 1,5
		-- par réussite (OpenLuck, plus haut et dans Resolve).
		Zone = pickZone,
	})
	log(`{player.Name} ouvre la caisse {box.Rarity} {slot.Name} de {store.Id} : attente {session.Id}, série de crochetage, chance de base ×{pick.Base}{if plan ~= "" then `, plan {plan}` else ""}`)
	if not ok or started ~= true then
		-- Série impossible (une autre court déjà pour lui, erreur) : pas d'attente, l'objet est tiré tout de suite, sans bonus.
		warnOnce("pick.start", `série de crochetage impossible ({started}) : tirage sans bonus`)
		session.Pick = nil
		pick.Hits = 0
		return pick
	end
	-- Filet : la série finit seule à la limite de chaque test (Reveal/OpenPick.Step) ; si rien ne l'a finie au-delà de
	-- sa durée la plus longue (+ 2 s), elle est arrêtée ici (ses réussites comptent) et l'objet est tiré.
	local okCap, cap = pcall(rule.OpenMaxSeconds)
	task.delay((if okCap and type(cap) == "number" and cap > 0 and cap < 120 then cap else 30) + 2, function()
		resume("plafond de la série")
	end)
	pick.Thread = coroutine.running()
	return coroutine.yield()
end

-- Fin de la série de `session` (une seule fois) : arrêtée si elle court encore (ses réussites comptent), luck finale =
-- base + bonus (Shared/Lockpick.OpenLuck), puis startReveal reprend là où il attendait : avec la série (`pick`) si le
-- colis est toujours là (l'objet est tiré, la cinématique prend la place de l'attente sous le même RevealId), sinon avec
-- nil (rien n'est tiré). Rend la session à finir : la cinématique tirée, ou l'attente elle-même.
StoreHeistService.Pick.Resolve = function(session: Reveal, why: string): Reveal
	local pick: any = session.Pick
	if pick == nil then
		return session
	end
	session.Pick = nil
	local player, slot, box = session.Player, session.Slot, session.Box
	local hits = pick.Hits
	if type(hits) ~= "number" then
		local ok, stopped = pcall(StoreHeistService.Pick.Module.Stop, player)
		hits = if ok and type(stopped) == "number" then stopped else 0
	end
	local okLuck, luck = pcall(StoreHeistService.Pick.Rule.OpenLuck, pick.Base, hits)
	pick.Hits = hits
	pick.Luck = if okLuck and type(luck) == "number" and luck >= pick.Base and luck < math.huge then luck else pick.Base
	log(`attente {session.Id} de {player.Name} finie ({why}) : {hits} test(s) réussi(s), chance ×{pick.Base} → ×{pick.Luck}`)
	local thread: thread? = pick.Thread
	pick.Thread = nil
	if thread ~= nil and coroutine.status(thread) == "suspended" then
		local draw = slot.Box == box and box.Opening == session.Opening and live(slot.Store)
		local okDraw, drawErr = coroutine.resume(thread, if draw then pick else nil)
		if not okDraw then
			-- Jamais un ouvreur figé sur une erreur du tirage : sans cinématique lancée, l'ouverture est annulée, le colis
			-- reste fermé sur son rayon (plus d'ouverture en cours : l'attente finit sans objet, finishReveal).
			local trace: string = debug.traceback(thread :: thread)
			warn(`[StoreHeistService] tirage après la série de crochetage ({session.Id}) : {drawErr}\n{trace}`)
			if box.Opening == session.Opening then
				box.Opening = nil
			end
		end
	end
	local current = reveals[player]
	if current ~= nil and current ~= session and current.Id == session.Id then
		return current -- la cinématique tirée a pris la place de l'attente
	end
	return session
end

-- RevealDone(revealId) : l'ouvreur a fini de voir sa cinématique. Seule la sienne, en cours ; sinon ignoré.
local function onRevealDone(player: Player, revealId: string)
	local session = revealsById[revealId]
	if session == nil or session.Player ~= player or session.Ended then
		refuse(player, revealId, "cinématique inconnue, d'un autre joueur ou déjà finie", "RevealDone")
		return
	end
	if session.Pick ~= nil then
		-- L-604 (LockpickOnOpen) : la série de crochetage court encore, l'objet n'est pas tiré : rien à finir.
		refuse(player, revealId, "série de crochetage en cours, cinématique pas commencée", "RevealDone")
		return
	end
	finishReveal(session, "RevealDone")
end

-- Tick : cinématique d'un joueur parti ou mort, ou dont le colis a disparu (magasin retiré) : fin propre.
local function stepReveals()
	for player, session in table.clone(reveals) do
		local slot = session.Slot
		if player.Parent ~= Players then
			finishReveal(session, "joueur parti")
		elseif rootOf(player) == nil then
			finishReveal(session, "joueur mort")
		elseif slot.Box ~= session.Box or not live(slot.Store) then
			finishReveal(session, "colis retiré")
		end
	end
	-- L-604 (LockpickOnOpen) : test de crochetage resté sans appui au-delà de sa limite : la série s'arrête là
	-- (Reveal/OpenPick.Step), ce qui est gagné reste, l'objet est tiré (StoreHeistService.Pick.Resolve).
	local series = StoreHeistService.Pick.Module
	if series ~= nil then
		series.Step()
	end
end

-- OpenShelfBox(slotId, phase) : début, fin ou annulation du maintien ; sans phase : refusé (voir « Maintien »
-- dans l'en-tête).
local function onOpenShelfBox(player: Player, slotId: string, phase: string?)
	local slot = slotsById[slotId]
	if slot == nil then
		refuse(player, slotId, "emplacement inconnu", "OpenShelfBox")
		return
	end
	if phase == nil or not HOLD_PHASES[phase] then
		refuse(player, slotId, `étape de maintien absente ou inconnue « {phase or "aucune"} »`, "OpenShelfBox")
		return
	end
	local hold = openHolds[player]
	if phase == "Cancel" then -- a265 : relâché avant la fin, maintien vidé tout de suite
		if hold and hold.Slot == slot then
			openHolds[player] = nil
		end
		return
	end
	if not AntiCheatService.Verify(player) then
		refuse(player, slotId, "déplacement sanctionné par l'anti-triche (audit 9.8)", "OpenShelfBox")
		return
	end
	-- Début du maintien (pas de maintien en cours sur ce colis, colis à GrabTime > 0) : portée souple ;
	-- fin du maintien ou colis sans maintien : stricte (voir « Portée » dans l'en-tête).
	local current = slot.Box
	local starting = current ~= nil and phase == "Begin" and grabTime(current.Rarity) > 0
	local reason = openRefusal(player, slot, starting)
	if reason then
		if hold and hold.Slot == slot then
			openHolds[player] = nil
		end
		refuse(player, slotId, reason, "OpenShelfBox")
		return
	end
	-- L-616 (Cantin, 05/12) : pas d'ouverture sous la lampe d'un vigile, au début comme à la fin du maintien.
	local stealth = StoreHeistService.Stealth
	if stealth.On() and stealth.Lit ~= nil and not slot.Store.Event then
		local okLit, lit = pcall(stealth.Lit, player, slot.Store.Model)
		if okLit and lit == true then
			if hold and hold.Slot == slot then
				openHolds[player] = nil
			end
			local t = os.clock()
			if t - (stealth.Notice[player] or -math.huge) >= stealth.Config.NoticeInterval then
				stealth.Notice[player] = t
				Net.Server.Notify:Fire(player, stealth.Config.OpenLitMessage, "Warning")
			end
			refuse(player, slotId, "sous la lampe d'un vigile (L-616)", "OpenShelfBox")
			return
		end
	end
	-- Audit 13/12 n° 10 (UnboxFullInventoryGuard) : inventaire plein, pas d'ouverture, au début comme à la fin du maintien.
	if StoreHeistService.FullGuard.Refuse(player) then
		if hold and hold.Slot == slot then
			openHolds[player] = nil
		end
		refuse(player, slotId, "inventaire plein (audit 13/12 n° 10)", "OpenShelfBox")
		return
	end
	local box = slot.Box :: ShelfBox -- openRefusal a vérifié qu'il est posé et fermé
	local required = grabTime(box.Rarity)
	local now = os.clock()
	-- a265 : un "Begin" n'est jamais une fin, il rouvre le maintien à zéro.
	local finishing = phase ~= "Begin" and hold ~= nil and hold.Slot == slot and hold.Target == box
	if not finishing and required > 0 then
		if phase == "End" then
			-- a265 : fin sans début ouvert sur ce colis (relâché, puis maintien vidé ou expiré) : rien n'est lancé.
			refuse(player, slotId, "fin de maintien sans début ouvert sur ce colis", "OpenShelfBox")
			return
		end
		openHolds[player] = { Slot = slot, Target = box, BoxRarity = box.Rarity, StartedAt = now } -- début du maintien
		return
	end
	if finishing then
		local elapsed = now - (hold :: Hold).StartedAt
		if elapsed + GRAB_TIME_TOLERANCE < required then
			-- a263 (vague 77) : maintien vidé, sinon l'appui suivant passait pour une fin et lançait l'ouverture.
			openHolds[player] = nil
			refuse(
				player,
				slotId,
				`maintien trop court ({math.round(elapsed * 100) / 100} s sur {required} s)`,
				"OpenShelfBox"
			)
			return
		end
	end
	openHolds[player] = nil
	-- Témoins vérifiés au lancement seulement (fin du maintien) : un seul message par appui.
	local api = witnessApi
	local okCalling, calling = false, false
	if api and not slot.Store.Event then -- vague 42 : pas de témoins sur un rayon d'événement
		okCalling, calling = pcall(api.IsCalling, slot.Store.Model)
	end
	if okCalling and calling == true then
		if now - (lastCallNotice[player] or -math.huge) >= CALL_NOTICE_INTERVAL then
			lastCallNotice[player] = now
			Net.Server.Notify:Fire(player, MESSAGES.WitnessCalling, "Warning")
		end
		refuse(player, slotId, "un témoin du magasin appelle la police", "OpenShelfBox")
		return
	end
	if singleBoxReveal(slot.Store) then
		startReveal(player, slot, box) -- vague 62 : tout est tiré maintenant, puis la cinématique
	else
		startOpening(player, slot, box)
	end
end

-- GrabItem(slotId, phase) : début, fin ou annulation du maintien ; sans phase : refusé (voir « Maintien » dans
-- l'en-tête).
local function onGrabItem(player: Player, slotId: string, phase: string?)
	local slot = slotsById[slotId]
	if slot == nil then
		refuse(player, slotId, "emplacement inconnu")
		return
	end
	if phase == nil or not HOLD_PHASES[phase] then
		refuse(player, slotId, `étape de maintien absente ou inconnue « {phase or "aucune"} »`)
		return
	end
	local hold = holds[player]
	if phase == "Cancel" then -- a265 : relâché avant la fin, maintien vidé tout de suite
		if hold and hold.Slot == slot then
			holds[player] = nil
		end
		return
	end
	if not AntiCheatService.Verify(player) then
		refuse(player, slotId, "déplacement sanctionné par l'anti-triche (audit 9.8)")
		return
	end
	-- Début du maintien : portée souple ; fin du maintien ou prise sans maintien : stricte (« Portée »).
	-- Vague 50 (a158) : le colis fermé ne se porte plus ; seul l'objet sorti de son colis se prend (L-112).
	local current: any, currentRarity: string? = nil, nil
	local shown = slot.Item
	if shown then
		current, currentRarity = shown, shown.Info.BoxRarity
	end
	local starting = current ~= nil and currentRarity ~= nil and phase == "Begin" and grabTime(currentRarity) > 0
	local reason = grabRefusal(player, slot, starting)
	if reason then
		if hold and hold.Slot == slot then
			holds[player] = nil
		end
		refuse(player, slotId, reason)
		return
	end
	-- Décision du 14/12 (Features.CarryNeverLost, CarryService.NeverLost) : inventaire plein, l'objet ne se prend pas, au
	-- début comme à la fin du maintien ; il reste sur son rayon. Absent (faux CarryService d'un banc) : comme avant.
	local neverLost = (CarryService :: any).NeverLost
	if neverLost ~= nil and neverLost.Refuse(player) then
		if hold and hold.Slot == slot then
			holds[player] = nil
		end
		refuse(player, slotId, "inventaire plein (CarryNeverLost)")
		return
	end
	-- grabRefusal a vérifié qu'il est posé : l'objet sorti (L-112).
	local give = grantItem
	local item = slot.Item :: ShelfItem
	local target: any, boxRarity: string = item, item.Info.BoxRarity
	local required = grabTime(boxRarity)
	local now = os.clock()
	-- a265 : un "Begin" n'est jamais une fin, il rouvre le maintien à zéro (plus bas).
	if phase ~= "Begin" and hold and hold.Slot == slot and hold.Target == target then
		local elapsed = now - hold.StartedAt
		if elapsed + GRAB_TIME_TOLERANCE >= required then
			holds[player] = nil
			give(player, slot)
		else
			-- a263 (vague 77) : maintien vidé, sinon l'appui suivant passait pour une fin et donnait l'objet.
			holds[player] = nil
			refuse(player, slotId, `maintien trop court ({math.round(elapsed * 100) / 100} s sur {required} s)`)
		end
		return
	end
	if required <= 0 then
		holds[player] = nil
		give(player, slot)
		return
	end
	if phase == "End" then
		-- a265 : fin sans début ouvert sur cet objet (relâché, puis maintien vidé ou expiré) : rien n'est donné.
		refuse(player, slotId, "fin de maintien sans début ouvert sur cet objet")
		return
	end
	holds[player] = { Slot = slot, Target = target, BoxRarity = boxRarity, StartedAt = now }
end

-- Retour d'un colis ------------------------------------------------------------------------------

-- L-112 : remet sur son emplacement l'objet sorti de ce payload NPCItem, en vol depuis `from` s'il est
-- donné. Sa réservation n'est pas relancée. false s'il est inconnu, déjà revenu, d'avant un
-- remplissage de son magasin, ou si son emplacement est occupé (il disparaît alors).
-- a174 (Cantin, 2026-11-15) : `anySlot` (porteur attrapé, « Caught » : dans le magasin de l'objet ou à la 3e
-- capture de cet objet) : emplacement occupé, il va sur un autre rayon libre du même magasin (ni colis, ni
-- objet, ni objet sorti qui doit y revenir), sinon il disparaît. Magasin retiré (rayon d'événement fini) ou
-- rempli depuis (nuit) : il disparaît, comme avant (nouveau tirage, pas de doublon).
local function returnItem(payload: any, from: Vector3?, anySlot: boolean?): boolean
	local out = outItems[payload]
	if out == nil then
		return false
	end
	outItems[payload] = nil
	local slot = out.Slot
	if not live(slot.Store) then
		return false
	end
	if slot.Box ~= nil or slot.Item ~= nil then
		if not anySlot then
			return false
		end
		local awaited: { [Slot]: boolean } = {}
		for _, other in outItems do
			awaited[other.Slot] = true
		end
		local free: Slot? = nil
		for _, candidate in slot.Store.Slots do
			if candidate.Box == nil and candidate.Item == nil and not awaited[candidate] then
				free = candidate
				break
			end
		end
		if free == nil then
			return false
		end
		log(`objet {payload.ItemId} : {slot.Id} occupé, il revient sur {free.Id}`)
		slot = free
	end
	placeItem(slot, out.Info, from)
	return true
end

-- Tête (ou centre) du porteur, point de départ du vol de retour.
local function carrierPosition(player: Player): Vector3?
	local character = player.Character
	if character == nil or not character:IsDescendantOf(Workspace) then
		return nil
	end
	local head = character:FindFirstChild("Head")
	if head and head:IsA("BasePart") then
		return head.Position + Vector3.new(0, 2, 0)
	end
	local root = character:FindFirstChild("HumanoidRootPart")
	if root and root:IsA("BasePart") then
		return root.Position + Vector3.new(0, 3, 0)
	end
	return nil
end

local function onCarryEnded(player: Player, payload: any, result: string, reason: string)
	if type(payload) == "table" and payload.Kind == "NPCItem" then
		-- L-112 : objet sorti d'un colis. Rangé en base : il ne reviendra jamais. Au sol (attrapé, coup
		-- de batte) : rien, il revient par onDropExpired s'il n'est pas ramassé. Autre échec (mort,
		-- départ, anomalie…) : il revole vers son rayon.
		if result == "Consumed" then
			local out = outItems[payload]
			outItems[payload] = nil
			if out then
				payPartners(player, out) -- a286 : prime au complice (Features.HeistPartnerBonus)
			end
		elseif result == "Failed" then
			-- a252 (L-244) : l'objet passé par la main du vigile (Guard/CatchPickUp) revole depuis là (payload.ReturnFrom).
			local from = if typeof(payload.ReturnFrom) == "Vector3" then payload.ReturnFrom else carrierPosition(player)
			payload.ReturnFrom = nil
			local back = returnItem(payload, from, reason == "Caught") -- a174 : autre rayon libre si le sien est pris
			log(`objet {payload.ItemId} de {player.Name} ({reason}) : {if back then "revient" else "ne revient pas"} sur {payload.SlotId}`)
		end
	end
end

-- Objet tombé au sol (coup de batte, capture), jamais ramassé (6.2 : Bat.DroppedLifetime s) : il
-- revole vers son emplacement depuis l'endroit où il était.
local function onDropExpired(dropId: string, payload: any, position: Vector3?)
	if type(payload) == "table" and payload.Kind == "NPCItem" then
		-- L-112 : objet resté au sol sans preneur, il revole vers son rayon (ou disparaît, voir returnItem).
		local start = if typeof(position) == "Vector3" then position + Vector3.new(0, DROP_RETURN_LIFT, 0) else nil
		local back = returnItem(payload, start)
		log(`objet {payload.ItemId} {dropId} resté au sol : {if back then "revient" else "ne revient pas"} sur {payload.SlotId}`)
	end
end

-- Magasins --------------------------------------------------------------------------------------------

local function findShutter(store: Store, model: Model)
	local object = model:FindFirstChild(SHUTTER_NAME, true)
	if object == nil or not object:IsA("PVInstance") then
		warn(`[StoreHeistService] {model:GetFullName()} : pas de rideau « {SHUTTER_NAME} » (Part ou Model), il ne tombera pas`)
		return
	end
	local shutter = object :: PVInstance
	local parts: { BasePart } = {}
	if object:IsA("BasePart") then
		table.insert(parts, object)
	end
	for _, descendant in shutter:GetDescendants() do
		if descendant:IsA("BasePart") then
			table.insert(parts, descendant)
		end
	end
	local collide: { [BasePart]: boolean } = {}
	for _, part in parts do
		collide[part] = part.CanCollide
	end
	local cf, size = boxOf(shutter)
	local drop = extentAlong(cf, size, Vector3.yAxis)
	local open = shutter:GetPivot()
	store.Shutter = shutter
	store.ShutterParts = parts
	store.ShutterCollide = collide
	store.ShutterOpen = open
	store.ShutterClosed = open - Vector3.new(0, drop, 0)
end

local function register(instance: Instance)
	if not instance:IsA("Model") or stores[instance] ~= nil or not inMap(instance) then
		return
	end
	local model = instance :: Model
	local zone = model:GetAttribute(Attributes.Zone.Name)
	if type(zone) ~= "number" or Zones[zone] == nil then
		warn(`[StoreHeistService] {model:GetFullName()} : attribut {Attributes.Zone.Name} invalide ({zone}), magasin ignoré`)
		return
	end
	local id = WindowService.GetWindowId(model) or model.Name
	if storesById[id] ~= nil then
		warn(`[StoreHeistService] {model:GetFullName()} : StoreId « {id} » déjà pris, magasin ignoré`)
		return
	end
	local bounds = model:FindFirstChild(BOUNDS_NAME, true)
	local window = model:FindFirstChild(WINDOW_NAME, true)
	local folder = Instance.new("Folder")
	folder.Name = BOXES_FOLDER

	local store: Store = {
		Id = id,
		Model = model,
		Zone = zone,
		Bounds = if bounds and bounds:IsA("BasePart") then bounds else nil,
		Window = if window and window:IsA("PVInstance") then window else nil,
		Shutter = nil,
		ShutterParts = {},
		ShutterCollide = {},
		ShutterOpen = CFrame.identity,
		ShutterClosed = CFrame.identity,
		ShutterDown = false,
		ShutterPending = false,
		ShutterToken = 0,
		StopShutter = nil,
		Slots = {},
		Folder = folder,
		Open = false,
		Token = 0,
		Breaker = nil,
		ExclusiveUntil = 0,
		EndsAt = 0,
		Viewers = {},
		RefillPending = false,
		Locked = {},
		CurtainHeld = false,
		Entered = {},
		Helpers = {},
		ChronoOver = false,
		KickAfter = {},
		ClosedAt = 0,
	}
	if store.Bounds == nil then
		warn(`[StoreHeistService] {model:GetFullName()} : pas de volume « {BOUNDS_NAME} » (Part), aucune prise possible`)
	end
	findShutter(store, model)
	if store.Shutter then
		-- Le rideau baissé que le client du voleur montre chez lui seul (StoreLockController).
		model:SetAttribute(SHUTTER_PIVOT_ATTRIBUTE, store.ShutterClosed)
	end

	-- Le type des colis ne vient plus de l'emplacement (L-033) : l'attribut Tier des ShelfSlot
	-- n'est pas lu.
	for number = 1, Balance.Heist.ShelfSlots do
		local name = string.format(SLOT_FORMAT, number)
		local attachment = model:FindFirstChild(name, true)
		if attachment == nil or not attachment:IsA("Attachment") then
			warn(`[StoreHeistService] {model:GetFullName()} : {name} manquant (Attachment), rayon ignoré`)
			continue
		end
		local slotId = `{id}/{string.format("%02d", number)}`
		if #slotId > MAX_ID_LENGTH or slotsById[slotId] ~= nil then
			warn(`[StoreHeistService] {attachment:GetFullName()} : identifiant « {slotId} » trop long ou en double, rayon ignoré`)
			continue
		end
		local slot: Slot = {
			Store = store,
			Number = number,
			Name = name,
			Id = slotId,
			Attachment = attachment,
			Box = nil,
			Item = nil,
		}
		table.insert(store.Slots, slot)
	end
	local boxTotal = Balance.Heist.ShelfSlots -- vague 76 : un colis par emplacement
	if #store.Slots < boxTotal then
		warn(
			`[StoreHeistService] {model:GetFullName()} : {#store.Slots} rayon(s) pour {boxTotal} colis, {boxTotal - #store.Slots} colis en moins`
		)
	end

	for _, slot in store.Slots do
		slotsById[slot.Id] = slot
	end
	stores[model] = store
	storesById[id] = store
	model:SetAttribute(STORE_ID_ATTRIBUTE, id)
	setHeistAttributes(store)
	folder.Parent = model
	fillStore(store) -- rayons pleins au démarrage, répartis au hasard
end

local function unregister(instance: Instance)
	local store = stores[instance]
	if store == nil then
		return
	end
	stores[instance] = nil
	storesById[store.Id] = nil
	unlockAll(store, "magasin retiré de la map")
	if openingCount(store) > 0 then
		calmWitnesses(store) -- ouvertures interrompues
	end
	store.Open = false
	store.Token += 1
	store.ShutterToken += 1
	stopShutter(store)
	cancelHolds(store)
	for player in table.clone(store.Viewers) do
		hideTimer(store, player)
	end
	for payload, out in outItems do
		if out.Slot.Store == store then
			outItems[payload] = nil
		end
	end
	for _, slot in store.Slots do
		slotsById[slot.Id] = nil
		removeBox(slot)
		removeItem(slot)
	end
	store.Folder:Destroy()
end

-- Tick : maintiens, chrono des joueurs proches, sortie des magasins fermés.
-- L-616 : un intrus (Entered) vivant dans le volume Bounds du magasin ?
StoreHeistService.StealthOccupied = function(store: Store): boolean
	local bounds = store.Bounds
	if bounds == nil then
		return false
	end
	for player in store.Entered do
		local root = rootOf(player)
		if player.Parent == Players and root ~= nil and inside(bounds, root.Position) then
			return true
		end
	end
	return false
end

-- L-616, à chaque pas : attribut StealthStore (StoreId du magasin où il est entré et où il se trouve, vivant) ; une
-- réapparition libère sa place d'intrus (Entered), pour qu'un magasin vraiment vide se referme. Coupé : attribut retiré.
StoreHeistService._StealthChars = setmetatable({}, { __mode = "k" }) :: any
StoreHeistService.StealthStep = function()
	local stealth = StoreHeistService.Stealth
	local on = stealth.On()
	local chars = StoreHeistService._StealthChars
	for _, player in Players:GetPlayers() do
		local found: string? = nil
		if on then
			local character = player.Character
			if chars[player] ~= nil and chars[player] ~= character then
				for _, store in stores do
					if store.Entered[player] then
						store.Entered[player] = nil
						log(`{player.Name} est réapparu : plus intrus de {store.Id} (L-616)`)
					end
				end
			end
			chars[player] = character
			local root = rootOf(player)
			if root then
				for _, store in stores do
					local bounds = store.Bounds
					if store.Open and store.Entered[player] and bounds ~= nil and inside(bounds, root.Position) then
						found = store.Id
						break
					end
				end
			end
		end
		if player:GetAttribute(stealth.Attribute) ~= found then
			player:SetAttribute(stealth.Attribute, found)
		end
	end
end

-- Cantin 11/12 (coup refusé sans impact, Features.RefusedHitNoFx / …Dev) : Heist/HeistStores publie à chaque pas les
-- magasins du braquage en cours de chaque joueur (même règle qu'otherHeist), lus par son client. Absent (faux arbre d'un
-- banc) : rien.
StoreHeistService.HeistStores = (function(): any
	local ok, module = pcall(function(): any
		return require(script.Parent.Heist.HeistStores) :: any
	end)
	if ok and type(module) == "table" and type(module.Publish) == "function" then
		module.IsOut = StoreHeistService.IsOut -- 22/12 (HeistFixes2212)
		return module
	end
	return nil
end)()

-- Cantin 21/12 (NpcCatchRepair) : le coup est donné, il est sorti du magasin et la vitrine de cette casse est refaite.
StoreHeistService.StepCatchRepair = function(store: Store)
	local pending: { [Player]: { At: number, RegenAt: any } }? = StoreHeistService.CatchRepair.Pending[store]
	if pending == nil then
		return
	end
	for player, entry in table.clone(pending) do
		if os.clock() < entry.At then
			continue
		end
		pending[player] = nil
		local root, humanoid = rootOf(player)
		if root and humanoid and store.Bounds ~= nil and inside(store.Bounds, root.Position) then
			moveOut(store, player, root, humanoid)
			log(`{player.Name} sorti de {store.Id} (attrapé dedans)`)
		end
		-- 23/12 : son braquage ici est fini, comme quand il sort à pied (stepEntries ne le note pas : la capture l'a retiré
		-- d'Entered). Sans ça, plus aucun dégât sur un autre magasin jusqu'à la fin du chrono (otherHeist, HeistStores).
		if StoreHeistService.ReentryFree() then
			local out = StoreHeistService.ReentryOut[store] or {}
			out[player] = true
			StoreHeistService.ReentryOut[store] = out
		end
		local windowId = WindowService.GetWindowId(store.Model)
		if entry.RegenAt ~= nil and windowId ~= nil and store.Model:GetAttribute(StoreHeistService.Regen.Attribute) == entry.RegenAt
			and WindowService.Rebuild(windowId)
		then
			-- 22/12 (WindowRepairWorkers) : allumé, WindowService.Rebuild l'a déjà publiée.
			if not (WindowService.Workers and WindowService.Workers.On()) then
				store.Model:SetAttribute(StoreHeistService.CatchRepair.Attribute, Workspace:GetServerTimeNow())
			end
			log(`{store.Id} : vitrine refaite tout de suite, {player.Name} attrapé dedans (NpcCatchRepair)`)
		end
	end
	if next(pending) == nil then
		StoreHeistService.CatchRepair.Pending[store] = nil
	end
end

local function step()
	local now = os.clock()
	stepReveals() -- vague 62
	for player, hold in holds do
		local slot = hold.Slot
		local current: any = slot.Item
		if
			current ~= hold.Target
			or now - hold.StartedAt > grabTime(hold.BoxRarity) + HOLD_EXPIRY
			or grabRefusal(player, slot, true) ~= nil
		then
			holds[player] = nil
		end
	end
	for player, hold in openHolds do
		if
			hold.Slot.Box ~= hold.Target
			or now - hold.StartedAt > grabTime(hold.BoxRarity) + HOLD_EXPIRY
			or openRefusal(player, hold.Slot, true) ~= nil
		then
			openHolds[player] = nil
		end
	end
	for _, store in stores do
		StoreHeistService.StepCatchRepair(store) -- Cantin 21/12
		stepLocks(store)
		if store.Open then
			-- L-118 : fermé quand le chrono est fini et que plus personne n'est dedans (ouvertures finies).
			stepEntries(store)
			if not store.ChronoOver then
				updateViewers(store)
			elseif not anyoneInside(store) and not storeBusy(store) then
				closeStore(store)
			end
		else
			for _, player in ejectInside(store, false) do
				log(`{player.Name} sorti de {store.Id} (magasin fermé)`)
			end
			if store.ShutterPending and lowerWhenClear(store) then
				log(`{store.Id} : rideau baissé, porteurs et vigiles sortis`)
			end
			-- L-112 : remplissage qui attendait la fin d'une ouverture ou d'une réservation.
			if store.RefillPending and not storeBusy(store) then
				log(`{store.Id} : remplissage reporté à la fin des ouvertures, {fillStore(store)} colis répartis au hasard`)
			end
		end
	end
	StoreHeistService.StealthStep() -- L-616
	StoreHeistService._ResetStep() -- Cantin 23/12 (NightStreetOpen)
	local heistStores = StoreHeistService.HeistStores -- Cantin 11/12
	if heistStores then
		pcall(heistStores.Publish, stores, CarryService.GetPayload)
	end
end

-- 14/12 (NpcWindowRegen, voir StoreHeistService.Regen) : à la casse, décompte publié et vitrine refaite à sa fin. Sur la
-- table du module (plafond de 200 registres). Coupé : rien.
StoreHeistService.RegenSchedule = function(store: Store)
	local regen = StoreHeistService.Regen
	if not regen.On() then
		return
	end
	local model = store.Model
	local windowId = WindowService.GetWindowId(model)
	if windowId == nil then
		return
	end
	local seconds = regen.Module.Seconds()
	local at = Workspace:GetServerTimeNow() + seconds
	model:SetAttribute(regen.Attribute, at)
	-- Cantin 22/12 (WindowRepairWorkers) : les ouvriers commencent assez tôt pour finir quand la vitrine revient.
	local workers = WindowService.Workers
	if workers and workers.On() then
		model:SetAttribute(workers.Attribute, at - math.min(workers.Lead, seconds))
	end
	unlockAll(store, "vitrine cassée (NpcWindowRegen)")
	StoreHeistService.ReentryOut[store] = nil -- 16/12 (StoreReentryFree) : rien d'hérité d'une casse précédente
	log(`{store.Id} : vitrine refaite dans {seconds} s (NpcWindowRegen)`)
	task.delay(seconds, function()
		-- Même casse (une reconstruction de l'aube puis une autre casse ont posé une autre heure), toujours cassée.
		if stores[model] == store and model:GetAttribute(regen.Attribute) == at and WindowService.IsBroken(windowId) then
			WindowService.Rebuild(windowId)
		end
	end)
end

-- 14/12 (NpcWindowRegen) : vitrine refaite (décompte fini, aube, admin). Renvoie true si la règle allumée s'en est chargée ;
-- false : l'ancienne réouverture (onRebuilt). Le décompte est retiré dans les deux cas.
StoreHeistService.RegenRebuilt = function(store: Store): boolean
	local regen = StoreHeistService.Regen
	store.Model:SetAttribute(regen.Attribute, nil)
	if not regen.On() then
		return false
	end
	unlockAll(store, "vitrine refaite (NpcWindowRegen)")
	store.ShutterPending = false
	raiseShutter(store, false) -- baissé avant que l'interrupteur soit allumé : remonte
	-- Joueur pris dans la vitre qui revient : posé du côté où il allait (jamais coincé dedans).
	local window, bounds = store.Window, store.Bounds
	if window and bounds then
		local cf, size = boxOf(window)
		for _, player in Players:GetPlayers() do
			local root = rootOf(player)
			local character = player.Character
			if root and character then
				local to, out = regen.Module.Unstick(cf, size, bounds.Position, root.Position, root.AssemblyLinearVelocity)
				if to then
					AntiCheatService.Allow(player, 0, "StoreHeistService (vitrine refaite sur lui)") -- déplacement du code (DEV-060)
					character:PivotTo(character:GetPivot() + (to - root.Position))
					log(`{player.Name} pris dans la vitrine refaite de {store.Id} : posé {if out then "dehors" else "dedans"}`)
				end
			end
		end
	end
	log(`{store.Id} : vitrine refaite (NpcWindowRegen), magasin {if store.Open then "encore ouvert pour ceux qui y sont" else "fermé"}, sans rideau`)
	return true
end

local function onBroken(info: WindowService.BreakInfo)
	if info.Kind ~= "NPC" then
		return
	end
	local store = stores[info.Model]
	if store == nil then
		return
	end
	openStore(store, info.Breaker)
	StoreHeistService.RegenSchedule(store) -- 14/12 (NpcWindowRegen) ; coupé : rien
end

-- Audit 13/12 n° 9 (Features.HeistGreedyFix / …Dev) : sur la table du module (plafond de 200 registres). Allumé : le
-- magasin dont le chrono est fini (ChronoOver) ne compte plus comme braquage en cours de son casseur, même resté ouvert
-- pour un autre joueur dedans (L-118, StoreStealth) ; même règle dans Heist/HeistStores. Lu à chaque appel. Coupé : comme
-- avant (magasin ouvert = braquage en cours). Shared/LiveFeatures absent (faux arbre d'un banc) : coupé.
StoreHeistService.GreedyFix = (function(): () -> boolean
	local ok, live = pcall(function(): any
		return require(Shared.LiveFeatures)
	end)
	return function(): boolean
		return ok and type(live) == "table" and live.On("HeistGreedyFix") == true
	end
end)()

-- Un seul braquage à la fois (voir l'en-tête) : le magasin du braquage en cours de `player` qui
-- n'est pas `target`, ou nil (pas de braquage en cours, ou seulement dans `target`).
local function otherHeist(player: Player, target: Store): string?
	local chronoRule = StoreHeistService.GreedyFix() -- audit 13/12 n° 9
	for _, store in stores do
		-- L-118 : sorti du magasin (fermé pour lui), son braquage là-bas est fini, sauf l'objet qu'il porte.
		-- Audit 13/12 n° 9 (HeistGreedyFix) : chrono fini aussi, même magasin resté ouvert pour un autre joueur.
		-- 16/12 (StoreReentryFree) : sorti librement = fini pour lui ici, comme fermé pour lui (Locked) avant.
		if store ~= target and store.Open and store.Breaker == player and not store.Locked[player] and not StoreHeistService.IsOut(store, player)
			and not (chronoRule and store.ChronoOver)
		then
			return store.Id
		end
	end
	local payload = CarryService.GetPayload(player)
	if type(payload) == "table" and payload.Kind == "NPCItem" and payload.StoreId ~= target.Id then
		return if type(payload.StoreId) == "string" then payload.StoreId else "?"
	end
	return nil
end

-- WindowService.AddHitGate : false = coup sur la vitrine d'un autre magasin PNJ, ignoré, avec un
-- message drôle au plus toutes les OneAtATimeCooldown s.
local function hitGate(player: Player, _windowId: string, kind: WindowService.WindowKind, model: Model): boolean
	if kind ~= "NPC" then
		return true -- parcelles et camion : la règle ne s'applique pas
	end
	local target = stores[model]
	if target == nil then
		return true
	end
	local busy = otherHeist(player, target)
	if busy == nil then
		return true
	end
	local now = os.clock()
	local last = lastGreedy[player]
	if last == nil or now - last >= Balance.Heist.OneAtATimeCooldown then
		lastGreedy[player] = now
		Net.Server.Notify:Fire(player, Balance.Heist.OneAtATimeMessage, "Warning")
		log(`{player.Name} frappe {target.Id} pendant son braquage de {busy} : aucun dégât`)
	end
	return false
end

local function onRebuilt(_windowId: string, model: Model)
	local store = stores[model]
	if store == nil then
		return
	end
	if StoreHeistService.RegenRebuilt(store) then
		return -- 14/12 (NpcWindowRegen) : ni fermeture, ni sortie forcée, ni rideau
	end
	closeStore(store) -- vitrine reconstruite avant la fin du chrono (WindowService.Rebuild)
	unlockAll(store, "réouverture du magasin") -- au plus tard ici (sans vigile, ou vigile pas signalé)
	store.ShutterPending = false
	raiseShutter(store, false)
	for _, player in ejectInside(store, true) do
		log(`{player.Name} sorti de {store.Id} : la vitrine est reconstruite`)
	end
end

-- Rayons d'événement (vague 42, a148, demande de Cantin du 2026-11-14) -------------------------------------
-- Les colis du coffre de la Fortune Tower et du camion s'ouvrent sur place, exactement comme sur un rayon :
-- même code (OpenShelfBox, chance, sortie, GrabItem, portage NPCItem). Un rayon d'événement est un faux
-- magasin hors de stores (aucune boucle des magasins ne le voit : ni chrono, ni rideau, ni remplissage de
-- nuit, ni fermeture pour le voleur), toujours ouvert, sans Bounds (reachRefusal : la distance seule, souple
-- au début du maintien et stricte à la fin), sans témoins, sans accroches du tuto ; StoreId « Truck_… » :
-- GuardService n'envoie aucun vigile, TelemetryService le compte à part. Modèle posé dans le Workspace :
-- EventShelf_<Id> (tag EventShelf, attributs StoreId et HeistOpen, lus par HeistController), une pièce
-- invisible Anchor avec les ShelfSlot_NN, et le dossier ShelfBoxes. Retiré en entier au bout de Lifetime s
-- (colis fermés, ouvertures en cours et objets sortis non pris), ou par RemoveEventShelf.
-- 22/12 (HeistFixes2212) : à cette heure, ce qui n'est à personne part, et une ouverture commencée va au bout, prise de
-- l'objet comprise (_EndEventStore) ; la nuit (RemoveEventShelvesWhere) retire toujours tout, tout de suite.

local EVENT_TAG = "EventShelf" -- posé par le code, lu par HeistController
local EVENT_NAME_PREFIX = "EventShelf_"

export type EventSpot = {
	CFrame: CFrame, -- pivot du colis (en bas au centre), posé sur le sol
	Tier: string?, -- vague 76 : ignoré (le temps de maintien suit la rareté du colis, ShelfBoxes.GrabTime)
	Rarity: string, -- rareté de la caisse (BOX_<Rareté>), tirée par l'appelant
	From: Vector3?, -- départ d'un vol jusqu'au point (placeBox), sinon posé tout de suite
	Zone: number?, -- a517 : zone du colis (règle de colis de zone) : étiquette « ZONE N » si plus haute que Zone du rayon
}

export type EventShelfOptions = {
	Id: string, -- StoreId, préfixe « Truck_ » (voir plus haut)
	Zone: number, -- zone du faux magasin (objet tiré près d'elle, revenu)
	ItemZones: { number }?, -- zones des objets de rareté rangée par zone (nil : règle des magasins)
	SizeOdds: { [string]: number }?, -- tailles garanties ({ Huge = 80, Colossal = 20 }), nil : comme en magasin
	-- Vague 56 (a181, L-166 Q5, camion) : à chaque sortie, objet de Zone + 1 avec cette probabilité, sinon de Zone ;
	-- jamais d'une autre zone (rareté absente : la rareté en dessous ; Secret et Divine : toutes zones, sauf avec
	-- VehicleZoneRarity : seulement si la zone les a, Cantin 13/12). nil : ItemZones.
	NextZoneChance: number?,
	-- a516 (fourgon blindé V2) : chance de chaque ouverture au moins MinLuck (×3 : la chance tirée, sinon 3). nil : la chance tirée.
	MinLuck: number?,
	-- 14/12 (Fortune Vault, Features.FortuneVaultLootMix) : l'objet de chaque caisse est de la rareté de la caisse (ni
	-- montée par la chance, ni « ×N LUCK » montrée) ; la chance sert encore au poids. nil : la rareté monte, comme avant.
	ExactRarity: boolean?,
	Spots: { EventSpot },
	Lifetime: number, -- s, puis tout est retiré
}

local function removeEventStore(store: Store, why: string)
	if eventStores[store.Model] ~= store then
		return
	end
	eventStores[store.Model] = nil
	storesById[store.Id] = nil
	store.Open = false
	cancelHolds(store)
	for payload, out in outItems do
		if out.Slot.Store == store then
			outItems[payload] = nil -- un objet porté reste porté ; tombé puis oublié, il ne revient plus
		end
	end
	for _, slot in store.Slots do
		slotsById[slot.Id] = nil
		removeBox(slot)
		removeItem(slot)
	end
	store.Model:Destroy()
	log(`rayon d'événement {store.Id} retiré : {why}`)
end

-- 22/12 (HeistFixes2212) : fin d'un rayon d'événement à son heure. Tout de suite : colis fermés et objets libres retirés,
-- donc plus aucune ouverture neuve. Restent, chacun jusqu'à sa propre fin, le colis en cours d'ouverture puis l'objet
-- réservé à son ouvreur encore en jeu (maintien commencé pendant la réserve compris) ; ensuite le rayon entier part, au
-- plus tard après la plus longue ouverture, la réserve et le maintien le plus long. Sur la table du module (plafond de 200
-- registres). Coupé : removeEventStore, comme avant.
StoreHeistService._EndEventStore = function(store: Store, why: string)
	if eventStores[store.Model] ~= store or store.Closing then
		return
	end
	if not StoreHeistService.FixesOn() then
		removeEventStore(store, why)
		return
	end
	store.Closing = true
	local function awaited(slot: Slot): boolean
		local opening = if slot.Box then slot.Box.Opening else nil
		if opening ~= nil then
			return Players:GetPlayerByUserId(opening.ByUserId) ~= nil
		end
		local item = slot.Item
		local opener = if item then Players:GetPlayerByUserId(item.Info.OpenerId) else nil
		if item == nil or opener == nil then
			return false
		end
		local hold = holds[opener]
		return os.clock() < item.Info.ReservedUntil
			or (hold ~= nil and hold.Target == item and hold.StartedAt < item.Info.ReservedUntil)
	end
	-- Retire ce que personne n'attend ; true s'il reste quelque chose à attendre.
	local function sweep(): boolean
		local waiting = false
		for _, slot in store.Slots do
			if awaited(slot) then
				waiting = true
			else
				removeBox(slot)
				removeItem(slot)
			end
		end
		return waiting
	end
	if not sweep() then
		removeEventStore(store, why)
		return
	end
	local longest = 0
	for _, rarity in Rarities.List do
		longest = math.max(longest, grabTime(rarity.Id))
	end
	local limit = os.clock() + ShelfOpen.FlapsTime + ShelfOpen.RiseMax + ShelfOpen.ReserveTime + longest + HOLD_EXPIRY
	log(`rayon d'événement {store.Id} : {why}, il attend la fin d'une ouverture`)
	task.spawn(function()
		repeat
			task.wait(TICK)
		until eventStores[store.Model] ~= store or not (os.clock() < limit and sweep())
		removeEventStore(store, `{why}, ouvertures finies`)
	end)
end

local function addEventShelf(options: EventShelfOptions): Model?
	local id = options.Id
	if storesById[id] ~= nil or Zones[options.Zone] == nil or #options.Spots == 0 then
		warn(`[StoreHeistService] AddEventShelf({id}) refusé : StoreId déjà pris, zone inconnue ou aucun point`)
		return nil
	end
	local model = Instance.new("Model")
	model.Name = EVENT_NAME_PREFIX .. id
	model.ModelStreamingMode = Enum.ModelStreamingMode.Atomic
	local anchor = Instance.new("Part")
	anchor.Name = "Anchor"
	anchor.Size = Vector3.one
	anchor.Transparency = 1
	anchor.Anchored = true
	anchor.CanCollide = false
	anchor.CanTouch = false
	anchor.CanQuery = false
	anchor.CFrame = CFrame.new(options.Spots[1].CFrame.Position)
	anchor.Parent = model
	model.PrimaryPart = anchor
	local folder = Instance.new("Folder")
	folder.Name = BOXES_FOLDER
	folder.Parent = model
	local store: Store = {
		Id = id,
		Model = model,
		Zone = options.Zone,
		Bounds = nil,
		Window = nil,
		Shutter = nil,
		ShutterParts = {},
		ShutterCollide = {},
		ShutterOpen = CFrame.identity,
		ShutterClosed = CFrame.identity,
		ShutterDown = false,
		ShutterPending = false,
		ShutterToken = 0,
		StopShutter = nil,
		Slots = {},
		Folder = folder,
		Open = true,
		Token = 0,
		Breaker = nil,
		ExclusiveUntil = 0,
		EndsAt = 0,
		Viewers = {},
		RefillPending = false,
		Locked = {},
		CurtainHeld = false,
		Entered = {},
		Helpers = {},
		ChronoOver = false,
		KickAfter = {},
		ClosedAt = 0,
		Event = true,
		ItemZones = options.ItemZones,
		SizeOdds = options.SizeOdds,
		NextZoneChance = options.NextZoneChance,
		MinLuck = options.MinLuck,
		ExactRarity = options.ExactRarity,
	}
	for number, spot in options.Spots do
		local name = string.format(SLOT_FORMAT, number)
		local attachment = Instance.new("Attachment")
		attachment.Name = name
		attachment.CFrame = anchor.CFrame:ToObjectSpace(spot.CFrame)
		attachment.Parent = anchor
		local slot: Slot = {
			Store = store,
			Number = number,
			Name = name,
			Id = `{id}/{string.format("%02d", number)}`,
			Attachment = attachment,
			Box = nil,
			Item = nil,
		}
		table.insert(store.Slots, slot)
		slotsById[slot.Id] = slot
	end
	eventStores[model] = store
	storesById[id] = store
	model:SetAttribute(STORE_ID_ATTRIBUTE, id)
	model:SetAttribute(OPEN_ATTRIBUTE, true)
	CollectionService:AddTag(model, EVENT_TAG)
	model.Parent = Workspace
	for index, slot in store.Slots do
		local spot = options.Spots[index]
		placeBox(slot, spot.Rarity, spot.From, spot.Zone)
	end
	task.delay(options.Lifetime, function()
		StoreHeistService._EndEventStore(store, `fin de sa durée de vie ({options.Lifetime} s)`)
	end)
	log(`rayon d'événement {id} : {#store.Slots} colis à ouvrir sur place, zone {options.Zone}, retiré dans {options.Lifetime} s`)
	return model
end

-- API ----------------------------------------------------------------------------------------------

-- Vague 42 (a148) : rayon d'événement (voir plus haut). Renvoie son modèle, ou nil (StoreId déjà pris,
-- zone inconnue, aucun point).
function StoreHeistService.AddEventShelf(options: EventShelfOptions): Model?
	return addEventShelf(options)
end

-- Retire le rayon d'événement `id` (colis, objets non pris ; une ouverture commencée va au bout, _EndEventStore). false s'il
-- n'existe pas.
function StoreHeistService.RemoveEventShelf(id: string): boolean
	local store = storesById[id]
	if store == nil or not store.Event then
		return false
	end
	StoreHeistService._EndEventStore(store, "retiré par son événement")
	return true
end

-- Cantin 18/12 (NightClearsCorridor, NightCycleService à la tombée de la nuit) : retire chaque rayon d'événement (camion,
-- fourgon, Fortune Tower) dont l'ancre vérifie where(position) : colis fermés, ouvertures en cours, objets sortis non pris.
function StoreHeistService.RemoveEventShelvesWhere(where: (position: Vector3) -> boolean): number
	local list: { Store } = {}
	for _, store in eventStores do
		local model = store.Model
		local anchor = model.PrimaryPart
		local position = if anchor then anchor.Position else model:GetPivot().Position
		local ok, inside = pcall(where, position)
		if ok and inside == true then
			table.insert(list, store)
		end
	end
	for _, store in list do
		removeEventStore(store, "la nuit vide le couloir (NightClearsCorridor)")
	end
	return #list
end

-- Vague 69 (a229) : change à chaque RefillAll, pour arrêter un remplissage étalé encore en cours.
local refillToken = 0

-- Nouveau tirage d'un magasin, ou report : renvoie les colis posés et 1 s'il est reporté.
local function refillStore(store: Store): (number, number)
	if store.Open or storeBusy(store) then
		-- nouveau tirage à la fermeture, ou (L-112) à la fin des ouvertures et des réservations en cours
		store.RefillPending = true
		return 0, 1
	end
	return fillStore(store), 0
end

local function logRefill(count: number, deferred: number)
	local later = if deferred > 0 then `, {deferred} magasin(s) ouvert(s) rempli(s) à leur fermeture` else ""
	log(`rayons remplis (nouveau tirage) : {count} colis répartis au hasard{later}`)
end

-- `spread` (vague 69, a229 : la tombée de la nuit gelait le serveur) : un magasin par image, le premier
-- tout de suite ; renvoie alors le nombre de magasins à remplir.
-- T-506 (Features.NightFreezeFix, passé par NightCycleService) : `window` s > 0 avec `spread` : magasin n° i à
-- window × (i − ½) / n s après l'appel, aucun dans l'image de l'appel ; l'annonce des colis rares de la nuit attend la
-- fin du remplissage (une seule annonce, comme avant).
-- Lot dix-minutes (TutoFixes2212) : remplit un magasin (TutorialService, quand tous ceux de la zone du tuto sont vides).
function StoreHeistService.RefillStore(storeId: string): boolean
	for _, store in stores do
		if store.Id == storeId then
			refillStore(store)
			return true
		end
	end
	return false
end

function StoreHeistService.RefillAll(spread: boolean?, window: number?): number
	refillToken += 1
	local token = refillToken
	if not spread then
		local count, deferred = 0, 0
		for _, store in stores do
			local placed, later = refillStore(store)
			count += placed
			deferred += later
		end
		logRefill(count, deferred)
		return count
	end
	local list: { Store } = {}
	for _, store in stores do
		table.insert(list, store)
	end
	-- T-506 : durée de la répartition (NightFreezeFix), nil sans elle.
	local fixWindow = if type(window) == "number" and window > 0 and window < math.huge and #list > 0 then window else nil
	task.spawn(function()
		local count, deferred = 0, 0
		-- T-506 : n° i à (i − ½) cases de window / n ; l'annonce de nuit tenue jusqu'à la fin (noteNightBoxes).
		local gap, offset = 0, 0
		if fixWindow then
			gap = fixWindow / #list
			offset = gap / 2
			StoreHeistService._NightFlushHeld = token
		end
		local startedAt = os.clock()
		for index, store in list do
			if index > 1 or fixWindow then
				task.wait()
				while gap > 0 and os.clock() - startedAt < gap * (index - 1) + offset do
					task.wait()
				end
			end
			if refillToken ~= token then
				StoreHeistService._ReleaseNightFlush(token, startedAt)
				return -- un autre remplissage a pris la suite
			end
			if stores[store.Model] == store then
				local placed, later = refillStore(store)
				count += placed
				deferred += later
			end
		end
		logRefill(count, deferred)
		StoreHeistService._ReleaseNightFlush(token, startedAt)
	end)
	return #list
end

-- Cantin 23/12 (NightStreetOpen) : `store` est-il occupé (remise à neuf reportée) ? Quelqu'un casse sa vitrine, y est, y
-- crochète, y ouvre ou y prend, un objet sorti y est réservé, ou un joueur porte un objet qui en vient.
StoreHeistService._ResetBusy = function(store: Store): boolean
	if store.Open or storeBusy(store) or anyoneInside(store) or WindowService.IsUnderAttack(store.Model) then
		return true
	end
	for _, list in { holds :: any, openHolds :: any, reveals :: any } do
		for _, entry in list do
			if entry.Slot.Store == store then
				return true
			end
		end
	end
	for _, player in Players:GetPlayers() do
		local payload = CarryService.GetPayload(player)
		local out = if payload ~= nil then outItems[payload] else nil
		if out ~= nil and out.Slot.Store == store then
			return true
		end
	end
	return false
end

-- Remet `store` à neuf : nouveau tirage, puis vitrine refaite. `quiet` : l'annonce des colis rares attend la fin de la tournée.
StoreHeistService._ResetStore = function(store: Store, quiet: boolean)
	StoreHeistService._QuietFill = quiet
	local ok, count = pcall(fillStore, store)
	StoreHeistService._QuietFill = false
	if not ok then
		warn(`[StoreHeistService] remise à neuf de {store.Id} : {count}`)
	end
	local windowId = WindowService.GetWindowId(store.Model)
	local rebuilt = windowId ~= nil and WindowService.IsBroken(windowId) and WindowService.Rebuild(windowId)
	log(`{store.Id} remis à neuf : {count} colis{if rebuilt then ", vitrine refaite" else ""}{if quiet then "" else " (il était occupé)"}`)
end

StoreHeistService._ResetStep = function()
	if StoreHeistService.NightReset then
		StoreHeistService.NightReset.Step(stores, StoreHeistService._ResetBusy, StoreHeistService._ResetStore, StoreHeistService._AnnounceBest)
	end
end

function StoreHeistService.ResetAll(): number
	return StoreHeistService.NightReset.Begin(stores)
end

-- Magasin vedette (FeaturedStoreService, Features.FeaturedStore) : rayons des magasins PNJ, sans les rayons d'événement.
StoreHeistService._Shelves = {
	Stores = stores,
	IsBusy = storeBusy,
	NameOf = storeDisplayName,
	Remove = removeBox,
	Place = function(slot: Slot, rarity: string)
		placeBox(slot, rarity, nil)
	end,
}

-- L-905 (ContextOfferService) : un coup de `player` sur la vitrine du magasin `model` serait-il refusé par « un seul braquage à
-- la fois » (hitGate) ? Sans message.
function StoreHeistService.BusyElsewhere(player: Player, model: Instance): boolean
	local target = stores[model]
	return target ~= nil and otherHeist(player, target) ~= nil
end

function StoreHeistService.IsOpen(store: Instance | string): boolean
	local found = if type(store) == "string" then storesById[store] else stores[store]
	return found ~= nil and found.Open
end


function StoreHeistService.SetContentOverride(override: ContentOverride?)
	contentOverride = override
end

function StoreHeistService.SetLuckOverride(override: LuckOverride?)
	luckOverride = override
end

-- a527 : accroche admin (AdminService, ForceNextUnbox), voir adminContentFor.
function StoreHeistService.SetAdminContentOverride(override: ContentOverride?)
	adminOverride = override
end

function StoreHeistService.GetStoreId(model: Instance): string?
	local store = stores[model]
	return if store then store.Id else nil
end

function StoreHeistService.GetStoreModel(storeId: string): Model?
	local store = storesById[storeId]
	return if store then store.Model else nil
end

-- a598 (Cantin, 02/12 ; record BestHeistZone d'UnboxService) : origine d'un portage par son StoreId : (zone du magasin,
-- false) pour un magasin PNJ de la map (store.Zone, même si l'objet vient de la zone suivante ou d'un colis étiqueté) ;
-- (zone, true) pour un rayon d'événement (store.Event : camion, Fortune Tower…) ; (nil, true) pour un StoreId inconnu ou
-- déjà retiré (rayon d'événement parti, objet du fourgon « Truck_ArmoredVan_… », pluie) : jamais compté comme un magasin.
function StoreHeistService.OriginOf(storeId: string): (number?, boolean)
	local store = if type(storeId) == "string" then storesById[storeId] else nil
	if store == nil then
		return nil, true
	end
	return store.Zone, store.Event == true
end

-- Vague 58 (a188, pluie d'objets, ItemRainService) : un objet tiré comme sur un rayon d'un magasin de la zone `zone`,
-- sans rayon ni caisse : rareté de la caisse selon la zone (drawRarity, ShelfBoxes.ZoneOdds, vague 76), chance (drawLuck), puis la sortie (drawShelfContent : rareté, objet, mutation). Renvoie le
-- contenu (nil si rien ne peut sortir) et la chance tirée.
function StoreHeistService.DrawForZone(zone: number): (Content?, number)
	local boxRarity = drawRarity(zone)
	if boxRarity then
		-- Luck P3 additive (Cantin 18/12 nuit : « partout ») : plus de ×N tiré. Aucun joueur n'ouvre : rareté et poids au
		-- tirage de référence (×1 : aucun bonus ne pesait sur eux dans le tirage publié), mutations à la somme des ×N du
		-- serveur, donc la Server Luck seule (elle les multipliait ; maintenant la règle B : total naturel × Server Luck, au
		-- plus 100 %, qualité en plus). Rend la Server Luck comme chance de l'objet. Coupé : le tirage publié, en dessous.
		local p3Rule: any = StoreHeistService.LuckP3()
		if p3Rule ~= nil then
			local sum = p3Rule.Boosts({ Server = OpenLuck.ServerLuckFor(nil) })
			local base, boosted = p3Rule.EventLucks(1), p3Rule.EventLucks(sum)
			local drawn = drawShelfContent(boxRarity, zone, sum, nil, nil, nil, nil, nil, nil, { Rule = p3Rule, Rarity = base.Rarity, Mutation = boosted.Mutation, MutationFloor = boosted.MutationFloor })
			if drawn ~= nil then
				StoreHeistService.BoxWeight.Fill(drawn, p3Rule.WeightLuck(base.Weight))
			end
			return drawn, sum
		end
		local luck = drawLuck()
		local content = drawShelfContent(boxRarity, zone, luck)
		-- Cantin 06/12 (Features.WeightAllBoxes) : poids tiré après l'objet, avec la même chance (BoxWeight.Fill).
		if content ~= nil then
			StoreHeistService.BoxWeight.Fill(content, luck)
		end
		return content, luck
	end
	return nil, 1
end

-- Cantin 11/12 (Features.NightTeleportHome, NightCycleService, provisoire) : `player` va être téléporté loin du rayon.
-- Ses maintiens de prise et d'ouverture sont vidés ; son ouverture en cours (série de crochetage comprise) finit comme
-- pour un joueur parti : l'objet est tiré et posé sur le rayon, sans réservation, jamais sur sa tête (sinon il le
-- rangerait chez lui sans course). true s'il avait une ouverture en cours.
function StoreHeistService.CancelReveal(player: Player, why: string): boolean
	holds[player] = nil
	openHolds[player] = nil
	local session = reveals[player]
	if session == nil then
		return false
	end
	finishReveal(session, why, true)
	return true
end

-- Cantin 14/12 (Features.TutorialNightRescue, NightCycleService) : marque serveur du premier objet du tuto.
-- IsTutorialPayload : `payload` (objet porté ou au sol, même table) vient d'un contenu imposé par l'accroche du tuto.
-- HasTutorialReveal : l'ouverture en cours de `player` a déjà tiré un tel contenu (attribué au lancement) ; false sans
-- ouverture ou pendant une série de crochetage (rien de tiré).
function StoreHeistService.IsTutorialPayload(payload: any): boolean
	return StoreHeistService.TutorialMark.Payloads[payload] == true
end

function StoreHeistService.HasTutorialReveal(player: Player): boolean
	local session = reveals[player]
	if session == nil or session.Ended or session.Pick ~= nil then
		return false
	end
	return StoreHeistService.TutorialMark.Contents[session.Info.Content] == true
end

-- Cantin 14/12 (Features.TutorialNightRescue) : finit tout de suite l'ouverture en cours de `player`, comme sa fin normale
-- (remote RevealDone : objet sur sa tête, sinon posé sur le rayon et réservé) ; ses maintiens sont vidés comme par
-- CancelReveal. true si une ouverture a fini ; false sans ouverture ou pendant une série de crochetage (rien n'est tiré).
function StoreHeistService.FinishReveal(player: Player, why: string): boolean
	holds[player] = nil
	openHolds[player] = nil
	local session = reveals[player]
	if session == nil or session.Ended or session.Pick ~= nil then
		return false
	end
	finishReveal(session, why)
	return true
end

function StoreHeistService.Init()
	for _, instance in CollectionService:GetTagged(STORE_TAG) do
		register(instance)
	end
	CollectionService:GetInstanceAddedSignal(STORE_TAG):Connect(function(instance: Instance)
		-- Après WindowService, qui enregistre la vitrine sur le même signal.
		task.defer(register, instance)
	end)
	CollectionService:GetInstanceRemovedSignal(STORE_TAG):Connect(unregister)
	-- a457 (L-335 point 2) : annonce des caisses rares au lever du jour.
	lastNightPhase = Workspace:GetAttribute(NIGHT_PHASE_ATTRIBUTE)
	Workspace:GetAttributeChangedSignal(NIGHT_PHASE_ATTRIBUTE):Connect(onNightPhaseChanged)
	WindowService.OnBroken(onBroken)
	WindowService.OnRebuilt(onRebuilt)
	-- Accès protégé : les faux WindowService des bancs n'ont pas tous AddHitGate.
	local addHitGate: ((gate: typeof(hitGate)) -> ())? = (WindowService :: any).AddHitGate
	if addHitGate then
		addHitGate(hitGate)
	else
		log("WindowService.AddHitGate indisponible : pas de règle « un seul braquage à la fois »")
	end
	CarryService.OnCarryEnded(onCarryEnded)
	CarryService.OnDropExpired(onDropExpired)
	Net.Server.GrabItem:Connect(onGrabItem)
	Net.Server.OpenShelfBox:Connect(onOpenShelfBox)
	-- Vague 62 : accès protégé, les faux Net des bancs n'ont pas tous RevealDone.
	local okDone, doneErr = pcall(function()
		(Net.Server :: any).RevealDone:Connect(onRevealDone)
	end)
	if not okDone then
		log(`remote RevealDone indisponible ({doneErr}) : chaque cinématique finit à son plafond de temps`)
	end
	-- L-604 (LockpickOnOpen) : appuis de la série de crochetage (remote LockpickPress, Reveal/OpenPick). Accès protégé :
	-- module absent ou remote inconnu du faux Net d'un banc : pas de crochetage (Module retiré, On() rend false).
	if StoreHeistService.Pick.Module ~= nil then
		local okPick, pickErr = pcall(StoreHeistService.Pick.Module.Init)
		if not okPick then
			(StoreHeistService.Pick :: any).Module = nil
			log(`remote LockpickPress indisponible ({pickErr}) : pas de crochetage pendant l'ouverture`)
		end
	end
	-- Vague 62 : StatsService.SetSpeedModifier immobilise l'ouvreur pendant sa cinématique (require protégé :
	-- sans lui, bancs, il n'est pas immobilisé).
	local okStats, stats = pcall(function(): any
		return require(script.Parent.StatsService) :: any
	end)
	if okStats and type(stats) == "table" and type(stats.SetSpeedModifier) == "function" then
		setSpeedModifier = stats.SetSpeedModifier
	else
		log("StatsService.SetSpeedModifier indisponible : l'ouvreur n'est pas immobilisé pendant sa cinématique")
	end
	Players.PlayerRemoving:Connect(function(player: Player)
		local session = reveals[player]
		if session then
			finishReveal(session, "joueur parti", true) -- vague 62 : fin propre, l'objet reste sur le rayon
		end
		pausedChronos[player] = nil
		holds[player] = nil
		openHolds[player] = nil
		lastRefusal[player] = nil
		lastGreedy[player] = nil
		lastCallNotice[player] = nil
		for _, store in stores do
			store.Viewers[player] = nil
			store.Locked[player] = nil
			store.Entered[player] = nil
			store.KickAfter[player] = nil
			local caught = StoreHeistService.CatchRepair.Pending[store]
			if caught ~= nil then
				caught[player] = nil
			end
		end
	end)
	-- require protégé : sans GuardService (bancs), pas de vigile à la fin du chrono.
	local okGuard, guardApi = pcall(function(): any
		return require(script.Parent.GuardService) :: any
	end)
	-- L-118 : fermé pour le voleur jusqu'à la réouverture seulement (plus de réouverture au départ de son
	-- vigile, GuardService.OnGuardGone), et le vigile sort à la fin du chrono (ChaseIntruder), plus à la prise.
	local chase: any = if okGuard and type(guardApi) == "table" then guardApi.ChaseIntruder else nil
	local safe: any = if okGuard and type(guardApi) == "table" then guardApi.IsInSafeZone else nil
	if type(safe) == "function" then
		inSafeZone = safe -- a157 : Shared/SafeZone, par GuardService
	end
	if okGuard and type(guardApi) == "table" then -- L-616 : lampe et grâce, sans GuardService (bancs) : rien
		StoreHeistService.Stealth.Lit = if type(guardApi.IsInGuardLight) == "function" then guardApi.IsInGuardLight else nil
		StoreHeistService.Stealth.Grace = if type(guardApi.SetCarryGrace) == "function" then guardApi.SetCarryGrace else nil
	end
	if type(chase) == "function" then
		chaseIntruder = chase
	else
		log("GuardService.ChaseIntruder indisponible : aucun vigile à la fin du chrono")
	end
	-- Attrapé DANS le magasin par un vigile de jour (Cantin, 2026-11-13) : le magasin se
	-- ferme pour lui tout de suite (plus d'ouverture ni de prise, reachRefusal), puis il est sorti devant la
	-- vitrine par stepLocks une fois le coup donné (Balance.Guard.CatchStunDuration s, V0), comme un joueur
	-- qui sort : rideau baissé pour lui jusqu'à la réouverture. La nuit renvoie déjà à la base.
	local onCatch: any = if okGuard and type(guardApi) == "table" then guardApi.OnCatch else nil
	if type(onCatch) == "function" then
		(onCatch :: any)(function(player: Player, _zone: number, night: boolean, _carrying: boolean)
			-- a211 (bug vu en Play le 16/11) : attrapé, il n'est plus l'intrus d'aucun magasin (plus de chrono ni de
			-- vigile de fin de chrono pour lui) ; avant, chronoEnd lui envoyait un 2e vigile s'il était encore dedans,
			-- étourdi, à la fin du chrono : deux « Caught! » et deux scènes de capture.
			for _, store in stores do
				if store.Entered[player] then
					store.Entered[player] = nil
					local paused = pausedChronos[player]
					if paused ~= nil and paused.Store == store then
						pausedChronos[player] = nil
					end
					hideTimer(store, player)
					log(`{player.Name} attrapé : plus intrus de {store.Id}, plus de chrono ni de vigile de fin de chrono`)
				end
			end
			if night then
				return
			end
			local root = rootOf(player)
			if root == nil then
				return
			end
			for _, store in stores do
				local bounds = store.Bounds
				if bounds ~= nil and inside(bounds, root.Position) and StoreHeistService.CatchRepair.On() then
					local pending = StoreHeistService.CatchRepair.Pending
					pending[store] = pending[store] or {}
					pending[store][player] = {
						At = os.clock() + Balance.Guard.CatchStunDuration,
						RegenAt = store.Model:GetAttribute(StoreHeistService.Regen.Attribute),
					}
				end
				if bounds ~= nil and inside(bounds, root.Position) and store.Locked[player] ~= "Closed" then
					store.Locked[player] = "Closed"
					store.KickAfter[player] = os.clock() + Balance.Guard.CatchStunDuration
					publishClosed(player)
					log(`{player.Name} attrapé dans {store.Id} : fermé pour lui, sorti après le coup`)
				end
			end
		end)
	else
		log("GuardService.OnCatch indisponible : un joueur attrapé dans un magasin y reste")
	end
	-- L-616 : pas de reconstruction forcée sur un occupant (WindowService.AddOccupiedCheck, s'il existe).
	local addOccupied: any = (WindowService :: any).AddOccupiedCheck
	if addOccupied ~= nil then
		(addOccupied :: any)(function(_windowId: string, model: Model?): boolean
			local store = if model then stores[model] else nil
			return store ~= nil and StoreHeistService.Stealth.On() and StoreHeistService.StealthOccupied(store)
		end)
	end
	-- La vitrine n'est reconstruite qu'une fois le magasin fermé, et RebuildDelay s après au plus tôt.
	local addGate: any = (WindowService :: any).AddRebuildGate
	if addGate ~= nil then
		(addGate :: any)(function(_windowId: string, model: Model?): boolean
			local store = if model then stores[model] else nil
			return store == nil or (not store.Open and os.clock() >= store.ClosedAt + Balance.Window.RebuildDelay)
		end)
	end
	-- a70 : vigiles qui rentrent vers la réserve, pour lever le rideau local avant leur arrivée.
	local getReturning: any = if okGuard and type(guardApi) == "table" then guardApi.GetReturningGuards else nil
	if type(getReturning) == "function" then
		returningGuards = getReturning
	else
		log("GuardService.GetReturningGuards indisponible : le rideau local n'attend que les vigiles dans le magasin")
	end

	-- L-112 : témoins et police (WitnessService, L-111). require protégé : sans lui (bancs), les colis
	-- s'ouvrent sans témoins.
	local okWitness, witness = pcall(function(): any
		return require(script.Parent.WitnessService) :: any
	end)
	local usable = okWitness
		and type(witness) == "table"
		and type(witness.Raise) == "function"
		and type(witness.Calm) == "function"
		and type(witness.IsCalling) == "function"
		and type(witness.OnCall) == "function"
	if usable then
		witnessApi = witness
		local okCall, err = pcall(witness.OnCall, onPoliceCalled)
		if not okCall then
			warn(`[StoreHeistService] WitnessService.OnCall : {err}`)
		end
	else
		log("WitnessService indisponible : les colis s'ouvrent sur le rayon sans témoins ni police")
	end

	local storeCount, boxCount = 0, 0
	for _, store in stores do
		storeCount += 1
		for _, slot in store.Slots do
			if slot.Box then
				boxCount += 1
			end
		end
	end
	local delivered: { string } = {}
	for _, rarity in Rarities.List do
		if boxTemplate(BOX_PREFIX .. rarity.Id) then
			table.insert(delivered, BOX_PREFIX .. rarity.Id)
		end
	end
	for _, look in { "Standard", "Premium", "Luxe" } do -- vague 76 : anciens modèles, repli d'apparence (lookOf)
		if boxTemplate(BOX_PREFIX .. look) then
			table.insert(delivered, BOX_PREFIX .. look)
		end
	end
	local looks = if #delivered > 0 then `modèles {table.concat(delivered, ", ")}` else "blocs V0 (aucun BOX_* livré)"
	print(
		`[StoreHeistService] {storeCount} magasin(s) prêt(s), {boxCount} colis répartis au hasard sur les rayons, rareté de la caisse tirée à la mise en rayon, objet tiré à l'ouverture ({looks})`
	)
end

function StoreHeistService.Start()
	while true do
		task.wait(TICK)
		xpcall(step, function(err: any)
			warn(`[StoreHeistService] tick : {err}`)
		end)
	end
end

return StoreHeistService
