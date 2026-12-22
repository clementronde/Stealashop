# Lot C « retour des joueurs » (Cantin 22/12) : L-977 points 4, 5, 7, 8 et L-979 point 3

Base a51521b2. Rien poussé, rien écrit dans Studio, rien activé chez Roblox. Aucun prix changé, aucun produit créé, aucun reçu modifié.

## Fait

| Point | Ce qui change | Interrupteur (X et XDev à true) |
| --- | --- | --- |
| 1 | « Claim your daily gift! Tomorrow: Zone 3 item! » dans un message, 1 à 2 s après la fin du tuto, une fois par profil. J1 déjà pris : « Tomorrow: Zone 3 item! ». Minuit UTC à moins de 6 h : « In 3h: Zone 3 item! ». | `TomorrowGift` |
| 1 | Accord des notifications demandé 5 s après la fin du tuto (une fois par profil) au lieu de 4 min. Profil qui a déjà fini le tuto : 1 min après l'arrivée. La fenêtre et son texte sont ceux de Roblox. | `NotificationAskAtGift` |
| 2 | Notifications `GiftUnlocked` et `DailyReady` planifiées au départ, retirées au retour. **Inertes : MessageId vides.** | `ReturnNotifications` |
| 3 | Starter Pack 45 s après le premier encaissement, jamais avant la fin du tuto, ni pendant un film, une fuite, un braquage, un objet porté. | `StarterPackAfterCash` |
| 4 | Attrapé de jour en zone 2, Speed affichée sous celle du panneau : offre ×2 Speed, une fois par séance, à la place du conseil. | `SpeedOfferOnCatch` |
| 5 | Une seule sollicitation à la fois, 20 s entre deux. Module `Controllers/UI/OfferGate`, règle dans `Shared/AutoOffer`. | `OneOfferAtATime` |
| 6 | Essais gratuits des gamepasses relus et jamais gardés. | `PassTrials` |
| 7 | Entonnoir `ZoneTwo` : tuto fini, **Speed de la zone 2 atteinte**, zone 2 atteinte (nouveaux profils). | `Analytics` (existant) |

**Ordre fixe (point 5)** : notifications, offre ×2 Speed, Starter Pack, Free Gift, conseil après capture, bandeau « Unlock », carte de la pub du tapis. La carte du tapis cède sa place aux autres puis revient. Une fenêtre ouverte par le joueur passe toujours : le bandeau et le conseil s'effacent.

## À trancher ou à savoir

- **3 min gardées entre deux grandes offres.** Le 15/12, Cantin a demandé « au moins 3 min » entre deux offres. Je ne l'ai pas renversé : 20 s partout, mais 3 min entre Starter Pack, Free Gift et ×2 Speed. Pour 20 s partout : vider `AutoOffer.Major`.
- **×2 Speed à 19 R$ : le gamepass à vie (`DoubleSpeed`), pas le ×2 de 30 min (`SpeedX2`).** Les deux sont au même prix ; proposer celui de 30 min serait une mauvaise affaire pour le joueur. Les deux cartes sont toujours en vente : à revoir par Cantin.
- Encaissé pendant le tuto depuis plus de 45 s : le Starter Pack est dû dès la fin du tuto, et passe 20 s après la fermeture de la fenêtre des notifications.
- Jamais encaissé (tuto passé) : 180 s après le tuto, comme avant.
- **Fichiers hors de la liste** : `Config/Features` (mon bloc), et dans `MonetizationService`, en plus de la relecture des passes, `StarterAuto` (moment du Starter Pack). Le client ne peut pas décider seul de cette heure. Nouveau fichier `Controllers/UI/OfferGate.luau`.
- Champs facultatifs ajoutés au profil : `TomorrowTold`, `NotificationAsked`. `Types/Profile` n'est pas touché (pas à ce lot).
- `TutorialService` n'est pas touché. L'objet offert se lit dans `Tutorial.V5.Gift`, le seuil dans `Zones[2].SpeedRequired` : les changements du lot A sont suivis tout seuls.

## Notifications : ce que Cantin crée (point 2)

1. create.roblox.com > Creations > Steal a Shop (**le jeu PROD**) > Engagement > Notifications.
2. « Create a Notification String ». Nom `GiftUnlocked`, texte exact :
   `Your {item} is unlocked! Come and put it in your shop.`
3. Une deuxième, nom `DailyReady`, texte exact :
   `Your daily gift is ready: {gift}!`
4. Pour chacune : menu « … » > « Copy Asset ID », et m'envoyer les deux identifiants. Ils vont dans `src/shared/Config/Notifications.luau`, champs `MessageId`.

Règles de Roblox : une notification par jour et par joueur, 99 caractères au plus, joueurs de 13 ans et plus qui ont accepté, jeu à 100 visites au moins. Vérifier aussi que le secret `OpenCloudNotifications` existe (Creator Hub > Secrets) : la clé d'API sert aux cinq notifications, et rien ne part sans elle (je n'ai pas pu le voir d'ici).
Une par jour, donc : objet déverrouillé d'abord, puis cadeau du jour un jour plein après, dans le bon jour UTC ; les gains hors ligne cèdent quand il n'y a pas la place. Le rappel du samedi reste planifié comme avant et peut tomber le même jour.

## Essais gratuits (point 6)

Doc Roblox (Passes > Free trials, lue le 22/12) : l'essai dure une séance, un par passe et par joueur. Pendant l'essai, Roblox répond « possédé » et envoie le signal d'achat ; à la fin, **aucun signal**.

Défauts trouvés dans notre code, corrigés :
- un essai fini en cours de séance gardait son effet jusqu'au départ ;
- il était noté possédé dans le profil ;
- il comptait 19 R$ ou plus au classement TOP ROBUX WEEK sans rien payer, et l'achat fait ensuite n'aurait pas compté ;
- ×2 Cash d'essai restait dans les gains hors ligne ;
- un joueur en essai ne pouvait pas recevoir le gamepass en cadeau (fonction en Réserve).

Maintenant : relu toutes les 60 s. Acheté pendant l'essai : gardé, compté une fois. Un essai est retiré après deux réponses « plus rien » de suite (75 s au plus).
**Dans le doute** (Roblox muet ou réponse vide) : effet donné, mais ni acheté, ni sauvegardé, ni compté au classement, et relu jusqu'à « Owned ». Un acheteur d'avant garde son effet et sa sauvegarde. Il compte en entier (packs, cadeaux du jour, gains hors ligne) : mieux vaut un essai trop généreux pendant une panne qu'un acheteur moins payé.
L'effet part dès que Roblox dit « possédé », sans attendre la réponse « achat ou essai » (elle pouvait le retarder de 4 s par gamepass pendant une panne).
**Notre boutique pendant un essai** : carte, palier et bouton comme s'il ne l'avait pas, donc achetable (attribut `PassTrial<Clé>`). Dans le doute, elle affiche « Owned » : on ne revend pas ce qui est peut-être déjà payé.
**Rien de durable** : ×2 Cash et les 15 % du VIP d'essai sont hors des gains hors ligne ; un pack de Speed, et le cadeau de Speed du calendrier (même calcul), ne sont pas doublés par un ×2 Speed d'essai.
Reste, normal : la Speed gagnée au tapis pendant l'essai est gardée. L'écran des cadeaux (Réserve) grise encore, chez le client, un gamepass en essai ; le serveur l'accepterait (`GiftController`, hors du lot).
Limite : achat fait pendant une panne et joueur parti avant la réponse de Roblox : gamepass gardé (relu à l'arrivée), mais pas compté à TOP ROBUX WEEK.

Gestes de Cantin, **après la publication de ce code seulement** : Creator Hub > le jeu > Monetization > Shop > Free Trials, allumer seulement ×2 Cash et ×2 Speed. **Pas les autres** : +4 Displays, VIP et les autres n'ont pas été vérifiés à la fin d'un essai.
À vérifier avec un vrai essai : `GetPassOwnershipAsync` est dans le guide Roblox, pas encore dans la page de référence. Le banc prouve notre code sur un faux Roblox, pas la réponse du vrai.

## Relecture du 22/12, corrigé

- Essais : les quatre paragraphes ci-dessus.
- File commune : place rendue si l'écran du bandeau « Unlock » est détruit, si la carte après capture est absente ou en erreur, si l'écran du Starter Pack ou de la pub du tapis manque. Durée maximale : 90 s (`AutoOffer.MaxHold`) ; une fenêtre encore ouverte fait toujours attendre les autres.
- `NotificationAsked` est noté juste avant la fenêtre de Roblox, par un nouveau remote `NotificationPrompted` (`Net/Definitions`, hors de la liste du lot). Fenêtre refusée d'avance ou joueur parti avant : redemandé à la séance suivante.
- Entonnoir RobuxShop : « Bought » seulement si Roblox dit « Owned » (un achat fait pendant une panne n'y est pas compté).
- Texte de l'offre après capture : « Not fast enough? ×2 Speed doubles your treadmill gains. »

## « Où partent-ils » (point 8 de L-977)

Déjà envoyés :
- `QuitAfter` : dernier moment fort dans les 5 min avant le départ ;
- `SessionEnd` : dernière action et phase au départ, durée de la séance ;
- `TutorialStepTime` : étape du tuto quittée (`Left`) et temps passé ;
- entonnoirs d'onboarding, `FirstSteps`, `TutoGift` et `Progression` (zones atteintes).

Manquait : entre le tuto et la zone 2. L'entonnoir `ZoneTwo` est à part, car insérer une étape dans `Progression` aurait décalé celles déjà notées dans les profils. Neuf entonnoirs sur dix permis.

## Valeurs V0

| Valeur | V0 | Pourquoi |
| --- | --- | --- |
| Écart entre deux sollicitations | 20 s | demandé, V0 du lot |
| Starter Pack après l'encaissement | 45 s | milieu de 30 à 60 s |
| Demande d'accord après le tuto | 5 s | le temps de lire « Tomorrow » |
| Demande d'accord, tuto déjà fini | 60 s | pas à la seconde de l'arrivée |
| Attente au plus d'une offre après capture | 20 s | au-delà, elle n'a plus de rapport |
| Relecture d'un essai | 60 s | comme la relecture des passes |
| 2e réponse vide avant de retirer un essai | 10 s après la 1re | un essai fini ne traîne pas |
| Durée maximale d'une sollicitation dans la file | 90 s | au-dessus des 60 s de la fenêtre d'accord |
| « ton cadeau est prêt » | même heure le lendemain | dans le bon jour UTC, heure où il joue |
| Textes | « Claim your daily gift! », « In 3h: … », les deux notifications, « Not fast enough? ×2 Speed doubles your treadmill gains. » | anglais, courts |

## Demande à Clément

1. `UI_HelpInvite` : dans `Card`, un bouton `SpeedButton` (TextButton ou ImageButton, invisible par défaut) avec `Price` puis `Amount` (TextLabel). Le code le montre à la place d'`InviteButton` pour l'offre, écrit le prix et le texte dans `Card.Message`. Sans lui, sa boutique Robux s'ouvre sur l'onglet Gamepasses.
2. `UI_StarterPack`, déjà demandé (L-467). Sans lui, la boutique Robux s'ouvre.

## Preuves

- Banc `retour2212` : 247 vérifications, 0 échec, 13 scénarios. Neufs à la relecture : panne (essai commencé pendant une panne, puis réponse vide ; acheteur pendant une panne), boutique (le vrai `RobuxShopController` pendant un essai), ecran (écran détruit, puis le Starter Pack s'ouvre), accord (fenêtre refusée, redemandée). 18 mutants, 18 rouges.
- Lanceur, commit f68d5061, « Validation : OUI » : retour2212, robuxweek, l804, l467offres, bandeaux, l911, a410, a414 (`.lancements-bancs/20261222-161731-f68d5061`).
- Lancés seuls sur le même code : l807 45, achatsdecisions 129, recompenses1412 123, cadeau 988, tous à 0 échec. catalogue950 : 3 rouges (texte « ×2 Luck »), les mêmes que sur la base.
- `robuxweek` : son faux Roblox répond maintenant à `GetPassOwnershipAsync`. Un banc dont le faux ne la connaît pas voit une panne : effet donné, mais ni cache ni classement.
- a256 et a598 n'ont pas été relancés à la relecture (a598 : 5 rouges anciens, les mêmes que sur la base).
- `l467offres` : une ligne ajoutée à son `run.sh`, qui coupe `StarterPackAfterCash` et `OneOfferAtATime`. Il prouve toujours la règle d'avant (3 min) ; sans elle, 4 attentes de 3 min sont fausses, comme voulu.
- Typecheck A/B dans un dossier propre au lot : 28 / 1 des deux côtés, aucune différence.
- Pas prouvé par un banc : les vraies fenêtres de Roblox, les écrans de Clément.

## Ce que Cantin regarde en jeu (DEV publié, compte neuf)

Finir le tuto et ne rien toucher : message « Tomorrow », fenêtre des notifications, puis Starter Pack, jamais deux ensemble. Se faire attraper en zone 2 sans assez de Speed : l'offre ×2 Speed, une seule fois.
