# Surveillance de la PROD au lancement (11/12/2026, lecture du code seulement)

Demande de Cantin : point ciblé sur la télémétrie de la PROD avant l'ouverture publique. Base : `origin/sortie/v1-1112` pour `Config/Features` (valeurs PROD), `main` pour le reste. Aucun fichier de `src/` modifié.

## 0. En bref

- **Tout ce qui mesure est allumé en PROD** : `Features.Analytics = true`, `Telemetry.Enabled = true`, `RetryAfterCatch = true`, `HeistSecuredEvent = true`, `SilentFailFix = true`, `ShutdownCashSafe = true`, `RobuxShop = true`, `ServerLuck = true`, `ServerLuckKeep = true`, `OpenNowOnLocked = true`, `Playtime7 = true`, `Wheel = true` (les variantes `…Dev` ne comptent pas en PROD). Éteints en PROD et donc muets : renaissance (étape 7 de Progression jamais envoyée), caisse exclusive, potions, vigiles de nuit.
- **Deux vitesses de lecture** : l'**Error Report** (avertissements et erreurs, serveur et client) est « à la minute » et sait filtrer par version publiée ; tout le reste (funnels, événements custom, économie) se lit **le lendemain** (événements custom : « jusqu'à 24 h », doc Roblox ; funnels et économie : délai non écrit par Roblox, compter aussi 24 h, **à vérifier**).
- **Principal manque** : une livraison Robux réussie ne laisse aucune trace, sauf pour les packs d'argent et le Starter Pack. On ne peut donc pas comparer « payé » à « livré ». Plusieurs échecs après une promesse ne laissent qu'un `warn` ou rien du tout (voir section 3).

## 1. Ce qui part réellement en PROD, par thème

Noms exacts tels que Roblox les reçoit. Où : Creator Hub > Creations > Steal a Shop (PROD) > …

| Thème | Mesure (nom exact) | Type | Où la lire | Délai |
|---|---|---|---|---|
| Premier braquage → premier objet exposé | `FirstSteps` 1 Arrivée en jeu, 2 Chargement fini, 3 Premier tapis, 4 Première vitrine cassée, 5 Premier objet volé, 6 Premier objet exposé, 7 Premier encaissement, 8 Première amélioration achetée (profils neufs seulement, une fois par profil) | Funnel (`LogFunnelStepEvent`) | Analytics > Funnels, onglet `FirstSteps` (onglet à ajouter à la main si absent, 10 au plus) | lendemain (à vérifier) |
| idem, pendant le tuto | Onboarding 1 Arrivée sur sa parcelle, 2 Premier coup sur une vitrine, 3 Première vitrine cassée, 4 Premier colis volé, **5 Arrivée en zone safe avec le colis**, 6 « Colis posé sur un établi » (= objet posé au sol), 7 Premier objet révélé (= antivol fini), **8 Premier objet exposé**, 9 Premier encaissement, 10 Premier outil acheté (11 à 14 jamais : boutique du bot éteinte) | Onboarding (`LogOnboardingFunnelStepEvent`) | Analytics > Funnels, onglet Onboarding | lendemain (à vérifier) |
| idem | `WindowBroken` (Zone, Phase), `HeistSecured` (Day, Zone, Gift ; objet de magasin PNJ rangé en zone safe ; Day 0 = compte neuf), `HighRarityOpened` (Légendaire et plus), `LoadingTime` | Événements custom | Analytics > Explore (événements custom) | ≤ 24 h |
| Capture et nouvelle tentative | `GuardCatch` (Zone, Phase, Rarity ; « None » = attrapé la nuit sans objet), `RetryAfterCatch` (valeur = secondes avant le coup suivant sur une vitrine ; Zone, CaughtZone) | Événements custom | Analytics > Explore | ≤ 24 h |
| Sauvegardes | **aucun événement**. Seulement des `warn` : `[DataService] … erreur au chargement`, `session impossible à ouvrir`, `échec de la migration`, `sauvegarde immédiate impossible`, `sauvegarde demandée impossible`, `OnProfileReleasing`, `[ProfileStore]: DataStore API error`, `Entered critical state` ; `DuplicateItem` (événement) | Error Report + 1 événement | Monitoring > Error Report | à la minute |
| Récompenses | `RewardClaimed` (Source Daily, Playtime, Weekly ; Sku ; Gift), `WheelSpin` (Sector, Gift, Spin), économie `DailyReward`, `PlaytimeReward`, `WheelReward`, `Code`, `WeeklyReward` | Custom + Économie | Analytics > Explore ; Analytics > Economy | ≤ 24 h |
| Achats en attente | `PurchasePending` (Product, Stage Failed / Delivered / Capped ; dons ratés gardés dans `PendingGrants`), `PurchaseHeld` (Stage PolicyUnreadable / Restricted ; Server Luck et chance personnelle en pays où l'aléatoire payant est restreint) ; économie `Robux` (packs d'argent et Starter Pack seulement) ; funnel `RobuxShop` (Open, View, Buy, Bought = fenêtre Roblox finie « payé », pas « livré ») | Custom + Économie + Funnel | Analytics > Explore / Economy / Funnels | ≤ 24 h |
| Achats, source Roblox | ventes des produits développeur et gamepasses | Données Roblox, indépendantes du code | Monetization (produits développeur), ventes du groupe (Revenue > Sales) : **chemin exact à vérifier** | à vérifier |
| Erreur nouvelle depuis la publication | tout `warn` / `error` serveur et client | Error Report | Monitoring > Error Report, filtre « New errors since » + « Show version » ; colonne « First seen version » (place choisie) | à la minute |

Ce que l'Error Report sait (doc Roblox lue aujourd'hui) : erreurs **et avertissements**, serveur et client, compteurs remis à zéro toutes les 6 h, regroupement par règles nommées. **À vérifier** : s'il montre le nombre de joueurs touchés (sinon on n'a que le nombre d'occurrences).

Attention aux lignes de l'Error Report : la plupart de nos `warn` contiennent le nom du joueur ou le PurchaseId, donc **une ligne par joueur** au lieu d'une ligne par défaut. Créer tout de suite des règles de regroupement par texte (sans code) : « à compenser à la main », « PAYÉ », « PERDUE », « PAS RENDUE », « erreur au chargement », « session impossible », « échec de la migration », « DataStore API error », « critical state », « objet perdu », « rangement de l'objet ».

## 2. Résultat attendu ou défaut technique : ce qu'on distingue aujourd'hui

| Situation | Attendu ? | Trace aujourd'hui | Distinguable ? |
|---|---|---|---|
| Attrapé par le vigile (objet lâché ou revenu au rayon) | attendu | `GuardCatch` | oui |
| Inventaire plein en arrivant en zone safe (objet perdu, message « inventory full ») | attendu | **rien** (pas d'événement) | non |
| Contrôle d'inventaire en erreur (`pcall` raté) | défaut | traité **comme un inventaire plein**, même message, rien d'écrit | non : se confond avec le cas attendu |
| Anti-triche refuse le rangement (objet revole au rayon) | attendu (ou faux positif) | `warn` d'AntiCheatService | à moitié (Error Report seulement) |
| Erreur pendant le rangement après le retrait de l'objet | défaut | `warn` « rangement de l'objet de … » ou « profil perdu … objet perdu » | Error Report seulement |
| Récompense refusée pour inventaire plein (rien noté, à réclamer plus tard) | attendu | `Notify` au joueur, rien d'écrit | non |
| Récompense en erreur (réclamation notée quand même) | défaut | `warn` seulement ; le joueur n'est pas prévenu | Error Report seulement |
| Achat Robux d'une arme ou d'un trail déjà possédé | règle (reçu laissé à Roblox) | `warn` « pas donné (… déjà possédé …) » ; joueur non prévenu | Error Report seulement |
| Achat Robux dont le don plante | défaut | `PurchasePending` Failed, puis Delivered ou Capped | oui |
| Reçu reçu avant le chargement du profil | attendu (Roblox rappelle le reçu) | rien en PROD (`log` = Studio seulement) | inutile |

## 3. Échecs silencieux après une promesse (par ordre de risque)

### (a) Objet volé ramené en zone safe — `UnboxService.stowItem` (l. 1215) et `stowArrivals` (l. 1292)

1. **Erreur du contrôle d'inventaire prise pour un inventaire plein** (l. 1225-1231) : `pcall(DisplayService.HasInventoryRoom)` raté → même chemin que l'inventaire plein, objet perdu, aucune ligne. Correction : si `not roomOk`, `warn` + `CarryService.Fail(player, "RoomCheckError")`.
2. **Objet retiré puis perdu** : après `CarryService.Consume` (l. 1241), une erreur avant l'écriture dans `Items`, ou le cas « profil perdu pendant le rangement » (l. 1245), fait disparaître l'objet. Trace : un `warn` sans le nom de l'objet ni sa rareté dans le cas du `pcall` (l. 1297). Correction : dans le `catch` de `stowArrivals`, si le joueur ne porte plus rien, un événement `StowError` (Rarity, Zone) en plus du `warn`.
3. **Fin d'un braquage sans capture** : `TelemetryService.onCarryEnded` (l. 541) ne compte que « Caught ». InventoryFull, Anomaly, Invalid, Died, Bat, Left ne laissent rien. Correction : un événement `HeistEnded` avec le champ Reason, pour tout portage NPCItem fini en Failed ou Dropped. C'est lui qui sépare « capture normale / inventaire plein / anti-triche / erreur ».
4. La carte « objet en sécurité » (`ItemSecured`) part **après** l'écriture dans le profil : bien. Le profil n'est pas sauvegardé à ce moment-là (sauvegarde automatique de ProfileStore) : un plantage serveur juste après peut faire perdre l'objet. C'est une limite connue, pas à corriger avant le lancement.

### (b) Achat Robux payé — `MonetizationService`

Bon socle : `ProcessReceipt` toujours branché, `PurchaseId` noté d'un seul tenant avec le don, `PendingGrants` avec nouvel essai (5 au plus), `PurchaseGranted` seulement après sauvegarde, `PurchasePending` et `PurchaseHeld` envoyés.

Manques :
1. **Aucune trace d'une livraison réussie** (`processSale`, l. 1955-1958 : `log` = Studio seulement) sauf l'économie `Robux` des packs d'argent et du Starter Pack. Server Luck, Open Now, armes et trails en Robux, chance personnelle : impossible de comparer avec les ventes Roblox. Correction : un événement `RobuxDelivered` (Product) au don réussi, et dans `retryPending` quand un don à refaire passe.
2. **Objet déjà possédé ou don impossible** (l. 1948) : `NotProcessedYet` à chaque retour du joueur, sans message ni événement ; le joueur a payé et ne voit rien. Ce que Roblox fait des Robux d'un reçu jamais accepté (remboursement au bout de quelques jours ?) : **à vérifier**. Correction : `notify` + `PurchaseHeld` Stage `CannotGrant` (Product).
3. **Don à refaire devenu impossible** (`retryPending`, l. 2055 : `log` Studio seulement) : par exemple une arme payée en attente, que le joueur achète ensuite avec l'argent du jeu. L'entrée reste à vie, sans trace en PROD. Correction : `warn` + `PurchasePending` Stage `Blocked`.
4. **Starter Pack livré en partie** (`grantStarterPack`, l. 1702) : `giveTool` rend un texte sans erreur quand `ToolService.Grant` refuse, et le boost refusé n'apparaît que dans le détail. Le pack est donc noté livré sans l'arme. Correction : `warn` + `PurchasePending` Stage `Partial` si `not ToolService.Owns(player, pack.Tool)`, sans relancer le don (l'argent est déjà versé).
5. Server Luck gardée à l'arrêt : `warn` « PERDUE », « PAS RENDUE », « à compenser à la main ». Ces lignes se voient dans l'Error Report, et la règle de regroupement suffit.
6. **Compensation à la main impossible en PROD pour l'argent, les armes et la chance** : le panneau admin n'y permet que `GiveItem`, `GiveBox`, `GiveTrail`, `StartEvent` et `Teleport` (`Config/Admin.ProdSafety`). C'est à décider avant d'ouvrir (V0 : on garde tel quel et on rembourse par Roblox ; à confirmer).

### (c) Récompenses

1. **`RewardService.claim` (l. 648-653)** : une erreur pendant le don → réclamation notée quand même, `warn` seulement, joueur pas prévenu, aucun `RewardClaimed`. Cela vaut pour les jours, les 7 paliers de temps de jeu et le coffre. Correction : `RewardClaimed` avec `Gift - Error` + `notify` (« contact support »).
2. **Refus propre** (inventaire plein, colis indisponible) : rien n'est noté, le joueur peut réclamer plus tard : c'est correct. On ne le mesure pas, c'est facultatif : un événement `RewardRefused` (Reason).
3. **Roue** (`WheelService`, l. 357) : avec `SilentFailFix` allumé, un don en erreur sans changement du profil rend le tour (bien). En revanche, un don passé en partie garde le tour pris et envoie quand même `WheelSpin` avec le Gift normal. Correction : `Gift - Error` dans ce cas.
4. **Codes** (`CodeService`, l. 148) : même chose, « noté quand même » ne laisse qu'un `warn`. Basse priorité (aucun code annoncé au lancement ? à confirmer).

### (d) Sauvegardes

Le chargement raté expulse le joueur avec un `warn` (`DataService.loadProfile`, l. 1027-1065). Le joueur n'entre alors dans aucun funnel : un problème de DataStore ne se voit que dans l'Error Report. C'est suffisant pour le jour J si les règles de regroupement existent. Petite correction utile : un événement `ProfileLoadFailed` (Reason : Error, NoSession, Migration, TooNew) juste avant l'expulsion, pour compter les **joueurs** touchés.

## 4. Un seul parcours court à jouer sur la PROD publiée

Avec un **compte neuf** (jamais venu sur la PROD), un jour où personne d'autre ne joue la PROD (elle est privée : les compteurs du lendemain ne compteront alors que ce compte). Environ 25 min.

| # | Faire | Attendu (une seule fois, dans cet ordre) |
|---|---|---|
| 1 | Rejoindre, attendre la fin du chargement | FirstSteps 1, 2 ; Onboarding 1 ; `LoadingTime` ×1 |
| 2 | Suivre le tuto : tapis, casser la vitrine, ouvrir le colis, prendre l'objet | FirstSteps 3, 4, 5 ; Onboarding 2, 3, 4 ; `WindowBroken` ×1 |
| 3 | Rentrer en zone safe | Onboarding 5 ; `HeistSecured` ×1 (Day 0, Zone 1, Gift NotClaimed) |
| 4 | Poser l'objet au sol, attendre l'antivol, l'exposer | Onboarding 6, 7, 8 ; FirstSteps 6 |
| 5 | Encaisser, acheter une arme | Onboarding 9, 10 ; FirstSteps 7 ; économie `Income`, `Tool` |
| 6 | Après le tuto : braquer en zone 1 et **se laisser attraper**, puis frapper une vitrine | `GuardCatch` ×1, puis `RetryAfterCatch` ×1 |
| 7 | Réussir ce braquage | `HeistSecured` ×2 au total |
| 8 | Réclamer le jour 1, rester 5 min, réclamer le palier 5 min, tourner la roue gratuite | `RewardClaimed` ×2 (Daily Day1, Playtime Playtime5) ; `WheelSpin` ×1 |
| 9 | Quitter, revenir | objet toujours exposé ; **aucun** nouveau FirstSteps ni Onboarding ; Error Report sans nouvelle ligne |
| 10 (facultatif, coûte des Robux : accord de Cantin) | Acheter le produit le moins cher | funnel RobuxShop Open → Bought ; **aucun** `PurchasePending` ni `PurchaseHeld` ; la vente apparaît côté Roblox |

Lecture : **pendant** la partie, Error Report filtré « New errors since » la version publiée (aucune ligne nouvelle attendue) ; **le lendemain**, Funnels (`FirstSteps`, Onboarding : 1 joueur à chaque étape jusqu'à 8), Explore (les compteurs ci-dessus), Economy. Sans la correction n° 5 (trace en direct), on ne voit pas l'ordre des événements custom en direct. Les funnels montrent l'ordre des étapes, et les compteurs du lendemain montrent qu'il n'y a pas de doublon.

## 5. Les trois questions du lancement

| Question | Mesure | Où | Ce qui manque |
|---|---|---|---|
| Les nouveaux joueurs exposent-ils leur premier objet ? | FirstSteps étape 6 / étape 1 ; le détail des pertes est dans l'Onboarding 4 → 5 (fuite) → 6 → 7 (antivol) → 8 | Analytics > Funnels, le lendemain | FirstSteps n'a pas d'étape « objet en zone safe » : sans le tuto, on ne sait pas si la perte vient de la fuite ou de l'attente. L'événement `HeistEnded` (Reason) dirait pourquoi une fuite échoue |
| Quelque chose leur est-il dû sans avoir été livré ? | `PurchasePending` (Stage Failed sans Delivered, ou Capped), `PurchaseHeld` Restricted ; Error Report « à compenser à la main », « PAYÉ », « PERDUE », « PAS RENDUE » | Explore (lendemain) ; Error Report (à la minute) | `RobuxDelivered` à comparer aux ventes Roblox ; traces des cas 3b-2, 3b-3, 3b-4 et 3c-1, aujourd'hui en `warn` seul ou sans rien |
| Une nouvelle erreur touche-t-elle plusieurs joueurs depuis la dernière publication ? | Error Report, « New errors since » + « Show version », colonne « First seen version » | Monitoring > Error Report, à la minute | les noms de joueurs dans les messages éclatent les lignes : poser les règles de regroupement ; nombre de joueurs par ligne **à vérifier** ; `ProfileLoadFailed` pour les sauvegardes |

## 6. Corrections proposées, par urgence (aucune appliquée)

Toutes sont petites : un événement ou un `warn` de plus, aucun changement de jeu. Elles passent derrière un interrupteur selon la règle du projet. 26 noms d'événements custom sont pris sur les 100 autorisés.

**Avant l'ouverture publique**
1. Creator Hub, sans code : règles de regroupement de l'Error Report (liste section 1), et onglets `FirstSteps` et `Progression` dans Funnels.
2. `MonetizationService.processSale` et `retryPending` : événement `RobuxDelivered` (Product) à chaque don réussi.
3. `MonetizationService.processSale` (l. 1948) : `notify` + `PurchaseHeld` Stage `CannotGrant` quand `cannotGrant` refuse un reçu neuf.
4. `RewardService.claim` (l. 650-653) : `RewardClaimed` avec `Gift - Error` + `notify` quand le don plante.
5. `UnboxService.stowItem` (l. 1225-1231) : séparer le `pcall` raté de l'inventaire plein (`warn` + raison `RoomCheckError`).
6. `TelemetryService.onCarryEnded` (l. 541) : événement `HeistEnded` (Reason, Zone, Rarity) pour tout NPCItem fini sans être rangé, capture exceptée (déjà `GuardCatch`).

**Première semaine**
7. `MonetizationService.grantStarterPack` (l. 1702) : `warn` + `PurchasePending` Stage `Partial` si l'arme n'est pas possédée après le don.
8. `MonetizationService.retryPending` (l. 2055) : `warn` + `PurchasePending` Stage `Blocked` quand un don à refaire est impossible.
9. `UnboxService.stowArrivals` (l. 1297) : événement `StowError` quand l'objet a été retiré mais pas rangé.
10. `DataService.loadProfile` (l. 1027-1065) : événement `ProfileLoadFailed` (Reason) avant l'expulsion.
11. `TelemetryService` (envoi) : une ligne `print` par envoi pour les comptes admin seulement, en PROD, pour suivre le parcours en direct (console F9 > Server).

**Plus tard**
12. `WheelService` (l. 357) et `CodeService` (l. 148) : `Gift - Error` / événement quand le don passé en partie plante.
13. `Config/Funnels` FirstSteps : étape « Objet en zone safe » entre Steal et Display (changer les numéros casse la série déjà commencée : à faire seulement si la PROD n'a encore aucun joueur public).
14. Décider comment compenser en PROD l'argent, les armes et la chance (panneau admin limité aux objets, colis et trails).
