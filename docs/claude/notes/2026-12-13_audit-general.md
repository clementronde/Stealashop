# Audit général de Steal a Shop : rapport consolidé (13/12)

Pour Cantin. Base : `main` à `15956884` (le correctif du camion `f3db0ddf` est dedans). Lecture seule : rien n'a été modifié dans `src/`, dans Studio ni sur Roblox.

Sources :
- les 17 rapports de `agents/audit-1312/` (16 secteurs, le secteur achats en a deux) ;
- `apres-audit.md` (corrections déjà prêtes sur des branches) ;
- deux enquêtes ciblées : `portail-nuit-rapport.md` et `fourgon-rapport.md` (scratchpad du chef).

Vérification faite pour ce rapport :
- chaque P1, chaque P1 déclassé et chaque P2 qui touche l'argent, les objets ou les achats ont été relus dans le code (lignes citées, appelant, interrupteur PROD `X`) ;
- 5 reproductions relancées sur `15956884` : tapis (bulle payante), récompenses (zone des cadeaux), colis (Secrets du camion), économie (record), PvP (voleur en tuto). Toutes donnent le même résultat que le secteur ;
- le décompte des fonctions allumées seulement en DEV a été refait (25).

---

## 1. Synthèse

**16 secteurs analysés** : sauvegardes, économie, achats (code et Roblox), récompenses, tapis, vigiles, braquages, colis et luck, PvP, inventaire, tuto, événements, interfaces, performances, configuration, sécurité. Environ 125 constats bruts, **103 après fusion des doublons**.

**Aucun P0.** Aucune perte de sauvegarde, aucune duplication d'objet ni aucun remote exploitable n'a été trouvé. Les points durs tiennent : verrou de session, reçus Robux idempotents, vol « victime d'abord », remotes validés côté serveur.

### Par priorité et par catégorie

| Catégorie | P1 | P2 | P3 | P4 | Total |
| --- | --- | --- | --- | --- | --- |
| Bug confirmé et reproduit | 2 | 8 | 2 | 0 | 12 |
| Défaut démontré par la lecture du code | 1 | 6 | 16 | 3 | 26 |
| Bug probable nécessitant un test | 0 | 1 | 5 | 2 | 8 |
| Manque de couverture des tests | 0 | 2 | 4 | 2 | 8 |
| Problème de performance mesuré | 0 | 0 | 0 | 0 | 0 |
| Risque d'architecture | 0 | 0 | 11 | 20 | 31 |
| Amélioration d'expérience | 0 | 1 | 9 | 2 | 12 |
| Déjà connu | 0 | 2 | 3 | 1 | 6 |
| **Total** | **3** | **20** | **50** | **30** | **103** |

Aucun problème de performance n'a été **mesuré en jeu** : aucun Play. Les coûts de perf restent théoriques (section 3, perf).

### Verdicts sur les points demandés

| Point | Verdict | Preuve |
| --- | --- | --- |
| Bulle payante perdue à l'arrêt de la séance | **Confirmé, P1** (lecture et repro relancée : « ÉCHEC A4 ») | `BubbleService.luau:236` retire l'entrée payée au départ du boost ; `TrainingService.luau:369` met `session.boost = nil` à la fin de séance, sans rien rendre |
| Les cadeaux font monter la zone (roue, quêtes, codes) | **Confirmé, P1** (lecture et repro relancée : 4 Secrets sur 12 profils avec `BestHeistZone = 1`) | `Prize/Grant.luau:65-80` et `CodeService.luau:64-77` prennent la plus haute zone des objets possédés ; `RewardService.luau:472-482` prend `BestHeistZone` |
| ×3 Luck et Server Luck vendus sans chances affichées | **Confirmé, P1** (lecture). Portée vérifiée sur la page Roblox des objets payants au hasard : un objet payant qui change les chances d'autres tirages doit être « explained before purchase », et son effet « numerically explained ». Doute : les colis eux-mêmes se gagnent en jouant | `Features.luau:1592` (`LuckOddsHidden = true`), `RobuxShopController.luau:1359-1362` |
| Joueur figé après coup de batte puis capture | **Confirmé, déclassé en P2** : rare et rattrapable par le Reset du menu Roblox (aucun `ResetButtonCallback` dans `src`) | `CatchRagdoll.luau:338, 352, 275` et `BatService.luau:799, 809, 765` gardent puis remettent chacun `PlatformStand` ; `GuardService` ne lit jamais `BatService` |
| Joueur en tuto protégé contre la défense | **Confirmé, déclassé en P2** (lecture et repro relancée). L'« impunité permanente » est **réfutée** : le tuto se termine au premier vol réussi, car `staleTutorial` ferme le tuto dès `Lifetime.Steals > 0` (`TutorialService.luau:937-938`, vérifié à chaque pas, `:1643`). Il reste un vol indéfendable par compte neuf | `BatService.luau:497` (`busyReason`, « dans le tuto ») appliqué avant le choix de l'usage (`:586-592`) |
| Secrets de la zone 6 dans les colis du camion et du fourgon | **Confirmé, P2** (lecture et repro relancée : 3,02 % de Secrets pour une caisse Légendaire du camion de zone 5) | `StoreHeistService.luau:3017` et `:3025` (exception `AllZones`), puis `drawItemNear` (`:2904-2920`) |
| Objet perdu à inventaire plein | **Confirmé, P2** (lecture) : aucun contrôle avant l'ouverture, ni côté serveur ni côté client (grep). L'objet repart au rayon ; aucune donnée perdue, mais tout le braquage est perdu | `UnboxService.luau:1252-1256`, `StoreHeistService.luau:4323-4328` |
| Record « Most money/s » gonflé | **Confirmé, P2** (lecture et repro relancée : 3 contrôles sur 5 rouges). Précision : `TrackBest` est aussi appelé à chaque changement de l'attribut `Income`, mais alors l'attribut est déjà à jour. Seuls l'écriture toutes les 120 s et le départ du joueur tombent dans la fenêtre | `LeaderboardService.luau:122-124`, `:254`, `:460` |
| La nuit bloque le début du tuto | **Confirmé, déclassé en P2** (déjà connu, L-820 point 5). En PROD, la nuit dure environ 15 s, pas 2 min : `NightTeleportHome` renvoie tout le couloir chez soi, puis la nuit est raccourcie quand le couloir est vide. Le blocage à l'étape 1 dure donc 15 s au plus. Reste la perte de l'objet porté quand la nuit tombe pendant le premier braquage | `NightCycleService.luau:861-870`, `:951-966`, `Config/Night.luau:24` ; `TutorialService.luau:1477-1478` |
| Casseur bloqué « greedy » | **Confirmé, P2** (lecture ; repro du secteur) | `StoreHeistService.luau:4641-4653` et `Heist/HeistStores.luau:29-33` testent `store.Open` ; le magasin reste ouvert tant qu'un intrus est dedans (`:4605`) |
| Effet de bord de `f3db0ddf` (camion du soir) | **Confirmé, P3. À corriger, sans urgence.** Voir le détail juste après | `TruckEventService.luau:1673-1711, 1769` ; `ArmoredVanService.luau:1337-1354` ; `AdminService.luau:976-996` |

**Effet de bord de `f3db0ddf` : faut-il le corriger ? Oui, en P3 (admins seulement, rien ne bloque).**
- **Le banc d'abord.** Le scénario « prod » d'a27 attend encore « G1 TruckSpawnNow pas écouté » (`a27-banc/tests.prod.luau:11`). Il ne passe au vert que parce que `coupe.sh` remet `AdminWorldEventsOnline` à `false`. Un retour en arrière de `f3db0ddf` resterait donc vert. Il faut réécrire G1 et G2 : crochet écouté quand `AdminWorldEventsOnline` est vrai, pas écouté sinon.
- **Ensuite, le jeu.** Dans `AdminService.StartEvent`, refuser :
  - « Truck » si `ArmoredVanService.IsActive()` ou si ce n'est pas le jour ;
  - « Van » si un camion est en jeu ou si ce n'est pas le jour.

  Environ 10 lignes, avec un message clair. Sinon, écrire dans `Config/Admin` que c'est un passe-droit voulu.
- Le correctif du fourgon (`79187980`, `LeavesOnTime`) couvre déjà « annonce sans départ quand le fourgon de l'admin roule encore ».
- Les boutons Night et Day restent toujours refusés en ligne (EV1).

---

## 2. Les 10 problèmes les plus importants

L'ordre fait passer en premier l'argent, les achats et l'économie.

### 1. [P1] [Bug confirmé et reproduit] Les cadeaux font monter la zone des cadeaux suivants : Secret garanti sans braquage
- **Système** : `Prize/Grant` (roue, quêtes), `CodeService`.
- **Fichiers** :
  - `src/server/Services/Prize/Grant.luau:65-80` (`bestZone`), `:108` (lot `Box` des quêtes), `:138` (lot `ZoneBox` de la roue) ;
  - `CodeService.luau:64-77, 90` ;
  - la référence juste : `RewardService.luau:472-482` (`referenceZone`).
- **Attendu** : règle durable de Cantin du 02/12 (`passation-chef-code-2026-11-28.md`, l. 367). La référence des cadeaux est `BestHeistZone`, et « un cadeau ne le fait JAMAIS monter ». `HeistZoneReference = true` en PROD (`Features.luau:1651`).
- **Observé** :
  - seul `RewardService` suit la règle ;
  - `Grant` et `CodeService` prennent la plus haute zone de **tous** les objets, cadeaux compris ;
  - J2 donne un colis de zone 3 et J7 un Légendaire de zone 5 ou 6 (`DailyJ2J7 = true`, `Features.luau:1661`) ;
  - le palier de 60 min donne un Épique, au besoin d'une zone au-dessus (règle `EpicBestZone`) ;
  - chacun de ces cadeaux fait monter la zone de la roue et des quêtes ; la quête StealPlayer (« Best box » = plus haute rareté de la zone) donne alors un Secret en zone 6.
- **Conditions** : tout joueur qui a réclamé J2 ou J7. En DEV, et en PROD si `PlaytimeFixedItem` y est allumé (une des 25 fonctions DEV seules), le palier de 60 min donne en plus chaque jour un objet de zone 5 (`Config/Rewards.luau:190`) : le défaut touche alors quiconque joue une heure.
- **Conséquences** : dès le 2e jour, la roue et les quêtes donnent des objets 1 à 3 zones au-dessus de la progression réelle. Après J7, environ un profil sur trois reçoit un Secret garanti à chaque quête StealPlayer. Les codes ne sont pas touchés aujourd'hui (`GiftCodes` vide).
- **Preuves** : repro relancée (`agents/audit-1312/repro-recompenses/run.sh`) :
  - roue BOX après J2 : zone 3 (attendu : 1) ;
  - RARE BOX : zone 4 ;
  - quête : zone 4, Épique ;
  - 4 Secrets sur 12 profils après J7, toujours avec `BestHeistZone = 1` ;
  - avec le correctif d'essai (`FIX=1`) : 0 Secret.

  Le banc a266 reste vert : il ne contrôle jamais la zone choisie.
- **Correction** : `Grant` (aux deux appels de `bestZone`) et `CodeService` appellent la même `referenceZone` que `RewardService`, par exemple exposée en `RewardService.ReferenceZone(data)`. Environ 10 lignes, derrière un interrupteur.
- **Difficulté et risque** : faibles côté code. Risque de jeu : la roue et les quêtes rendront moins à ceux dont les cadeaux avaient monté la zone. **Décision de Cantin.** À faire avant d'allumer `PlaytimeFixedItem` en PROD.
- **Statut** : confirmé (lecture et repro relancée). Pas connu : la liaison, la passation et les notes n'en parlent pas. L-269 ne visait que les vrais joueurs de zone 6.

### 2. [P1] [Bug confirmé et reproduit] Bulle payante : le reste du boost est perdu si le joueur quitte le tapis
- **Système** : bulles payantes (`BubblesPaid`) et rythme du tapis (`TreadmillRhythm`), tous deux allumés en PROD.
- **Fichiers** :
  - `BubbleService.luau:236` (`table.remove(list, 1)` : l'entrée payée sort du profil quand le boost **commence**) ;
  - `TrainingService.luau:369` (`stop` : `session.boost = nil`).
- **Attendu** : la règle écrite en tête de `BubbleService.luau:32-34` : « rien n'est jamais perdu après un paiement ».
- **Observé** : le boost payé (×10 à ×100, 3 crédits d'une seconde) ne vit plus que dans la séance. Toute fin de séance pendant ces 3 s le jette : saut (avec `TreadmillLock`, sauter fait descendre), mort, départ du jeu, arrêt du serveur.
- **Conditions** : le reçu arrive presque toujours pendant que le joueur est sur le tapis, et le boost démarre aussitôt. Un saut dans les 3 secondes fait perdre tout ou partie de l'achat.
- **Conséquences** : achat Robux (3 à 19 R$) perdu sans trace pour le support.
- **Preuves** : repro relancée (`repro-tapis/run.sh`) : « ÉCHEC A4 ». Boost ×100 lancé, un crédit versé (800), puis saut : `PaidBubbleBoosts` vaut 0, et après la remontée les crédits valent 8, 8, 8. Les 2 crédits ×100 payés ne reviennent jamais. Les bancs bullespayantes et bullerythme sont verts : le premier remplace `BubbleBoost` par un faux, le second fige « rien rendu à la descente ».
- **Correction** : marquer le boost payé (`session.boost.paid`). Dans `stop`, s'il reste des crédits, remettre `{ Multiplier, Credits = left }` en tête de `PaidBubbleBoosts` ; `applyOwed` lit `Credits`. Environ 20 lignes, derrière un interrupteur. Le plantage du serveur resterait perdant : il faudrait décompter l'entrée du profil à chaque crédit.
- **Difficulté et risque** : faibles. Banc à ajouter : la repro A.
- **Pourquoi P1 et pas P0** : perte partielle et petite somme, dans une fenêtre de 3 s. Au sens strict du brief (« achat perdu »), Cantin peut la monter en P0.
- **Statut** : confirmé (lecture et repro relancée). Pas connu. Vu par les secteurs tapis (P1), achats (M2) et sauvegardes.

### 3. [P1] [Défaut démontré par la lecture du code] Boosts de chance payants vendus sans les chances affichées
- **Système** : boutique Robux. Offres concernées : ×3 Luck (en vente depuis le 13/12, `Luck3OnHold = false`), Server Luck ×2, ×4 et ×8.
- **Fichiers** :
  - `Features.luau:1590-1594` (`LuckOddsHidden = true`, et `…Dev`) ;
  - `RobuxShopController.luau:1355-1362` (`bindChancesButton` cache le bouton « Odds » de toute offre de chance).
- **Attendu** : la page Roblox des objets payants au hasard, relue le 13/12. Un objet payant qui modifie les chances d'autres tirages doit être « explained before purchase », avec un effet « numerically explained ». Les chances doivent être mises à jour quand il est actif. Le code traite déjà ces 4 produits comme des objets payants au hasard (PolicyService au reçu, `MonetizationService.luau:2016-2026`).
- **Observé** : en PROD, ces cartes n'affichent que « Rarer boxes for 30 min » et « Whole server · 30 min ». La vue des chances existe (`ChanceDetailsView = true`) mais elle est cachée.
- **Conditions** : toujours, en PROD comme en DEV.
- **Conséquences** : risque de modération (produits retirés, jeu signalé), plus fort depuis que ×3 Luck est en vente.
- **Preuves** : lecture du code et de la page Roblox. Point discutable : les colis des magasins se gagnent en jouant, et Roblox ne dit pas si un boost payé sur un tirage gratuit est concerné. La lecture prudente est de montrer les chances.
- **Correction** : `LuckOddsHidden = false`. Il faut republier, car l'interrupteur n'est pas dans `LiveFeatures.Hot`. Corriger d'abord C3 (l'admin abuse oublié dans la vue des chances), sinon la colonne « Now » est fausse pendant un admin abuse.
- **Difficulté et risque** : faibles. La vue a son banc (chancesvue) et son test T-637.
- **Statut** : confirmé (lecture). C'est une décision de Cantin du 11/12, prise avant la mise en vente de ×3 Luck. **À trancher par Cantin.**

### 4. [P2] [Défaut démontré par la lecture du code] ×3 Luck : un 2e achat repart de 30 min, et rien n'affiche la dose en cours
- **Fichiers** :
  - `MonetizationService.luau:1794-1806` (`grantPersonalLuck` : `endsAt = now + 30 min`, le temps restant est jeté) ;
  - côté client, aucun lecteur de `PersonalLuck` ni de `PersonalLuckEndsAt` hors de la vue des chances (grep de `src/client`).
- **Attendu** : un 2e achat prolonge la dose, comme le ×2 Cash (`addBoost`, `:627-628`), ou bien la carte n'est plus en vente pendant la dose.
- **Observé** : rachat à 25 min restantes = 79 R$ pour 5 min. Le joueur ne voit ni la dose ni le temps restant. La Server Luck et le cadeau du groupe ont, eux, leur affichage.
- **Conséquences** : plaintes et demandes de remboursement probables.
- **Correction** : `max(now, fin) + 30 min` (une ligne) ou griser la carte pendant la dose ; minuteur au HUD (UI de Clément).
- **Difficulté et risque** : faibles.
- **Statut** : confirmé (lecture). C'est la V0 d'a489 (26/11), écrite quand le produit n'était pas en vente : à reconfirmer. Vu par les secteurs achats (I4) et colis.

### 5. [P2] [Bug confirmé et reproduit] Record « Most money/s » et classement de la semaine gonflés à la fin d'un boost, d'un événement ou d'un admin abuse
- **Fichiers** :
  - `LeaderboardService.luau:104-125` (`recordIncome` divise l'attribut `Income` par un facteur lu en direct) ;
  - `:251-257` (écriture toutes les 120 s), `:458-460` (départ) ;
  - `WeeklyLeaderboardService.luau:212-216` ;
  - l'attribut n'est remis qu'au prochain passage de `DisplayService` (au plus une fois par seconde, `DisplayService.luau:2625-2636`).
- **Attendu** : le record vaut le revenu permanent, sans boosts ni amis (L-168 Q6).
- **Observé** :
  - quand un temporaire finit, le facteur retombe tout de suite ; l'attribut, lui, garde le boost jusqu'à 1 s ;
  - si l'écriture de 120 s tombe dans cette fenêtre, `BestIncome` garde le multiplicateur pour toujours (c'est un maximum) ;
  - **probable** : même effet au départ si le `PlayerRemoving` de `HubService` (`:104-107`) passe avant celui de DataService (bonus d'amis, jusqu'à +60 %).
- **Conditions** : environ une fin de temporaire sur 120. Le ×2 du samedi et l'admin abuse finissent à la même seconde sur tous les serveurs : chaque semaine, quelques serveurs gonflent le record de tous leurs joueurs.
- **Conséquences** : classement de tous les temps faussé pour toujours (×2, jusqu'à ×100 avec l'admin abuse). Le top 100 de la semaine reçoit des colis : ils peuvent aller au mauvais joueur. Le badge `Millionaire` peut tomber trop tôt.
- **Preuves** : repro relancée (`repro-economie/run.luau`, vrai `LeaderboardService`) : 2000 au lieu de 1000 (boost fini), 1150 (ami parti), 100 000 (admin abuse ×100 fini). Les bancs a161, l804 et l807 sont verts.
- **Correction** : dans `recordIncome`, calculer au même instant `DisplayService.GetIncome × GetGlobalMultiplier / momentaryFactor`, comme `OfflineService.GetIncome` (`:230-236`), au lieu de lire l'attribut en retard. Une ligne, plus un banc avec les 3 cas.
- **Difficulté et risque** : faibles. Les records déjà gonflés restent : décision de Cantin (remise à zéro ou non).
- **Statut** : confirmé (lecture et repro relancée). Pas connu.

### 6. [P2] [Bug confirmé et reproduit] Des Secrets de la zone 6 sortent des colis du camion et du fourgon des zones 1 à 5
- **Fichiers** :
  - `StoreHeistService.luau:3017` (sur un rayon d'événement, la rareté est tirée sans limite de zone) ;
  - `:3024-3025` (exception `Items.AllZones` pour le Secret) ;
  - `drawItemNear` (`:2904-2920`) va alors chercher en zone 6.
- **Attendu** : a530 (« un colis ZONE N donne un objet de la zone N ») et la vague 76 (un Secret ne sort que des zones qui en ont).
- **Observé** (repro relancée, 200 000 tirages par ligne) :

  | Colis | Secrets |
  | --- | --- |
  | Camion zone 5, caisse Légendaire | 3,02 % |
  | Camion zone 5, caisse Épique | 0,42 % |
  | Fourgon palier 4, caisse Épique | 0,98 % |
  | Camion zone 3, caisse Rare, chance ×10 | 0,29 % |
  | Magasin zone 6, caisse Légendaire | 0,005 % |

- **Conséquences** : en zone 5, le camion donne bien plus de Secrets que les magasins de la zone 6. Incohérence d'économie sur la rareté la plus chère.
- **Correction** : avec `zonesOnly`, ne garder un Secret que si `Rarities.Allows(zone, "Secret")`, sinon descendre d'une rareté. Une condition à la ligne 3025.
- **Difficulté et risque** : faibles, mais le camion devient moins généreux : **décision de Cantin**.
- **Statut** : confirmé (lecture et repro relancée). Le commentaire « Secret et Divine : toutes zones » (`:4721`) date de la vague 56, d'avant la vague 76. Le banc a530 est vert : `allFrom` saute les raretés `AllZones`.

### 7. [P2, déclassé de P1] [Bug confirmé et reproduit] Le propriétaire ne peut pas frapper un voleur ou un intrus encore dans son tuto
- **Système** : batte, défense de boutique, PvP libre (`BatFreePvP = true` en PROD).
- **Fichiers** :
  - `BatService.luau:483-501` (`busyReason`, ligne 497 : « dans le tuto »), appelé dans `candidateFor` (`:586-592`) **avant** le choix de l'usage (`:610-652`) ;
  - `TutorialService.IsActive` = session de tuto ouverte (`:2136`) ;
  - rien ne refuse un vol par un joueur en tuto : `PvPService.stealRefusal` (`:1784-1811`) ne regarde pas le tuto du voleur.
- **Attendu** : le propriétaire frappe toujours son voleur (« Defend ») et l'intrus de sa boutique (« Intruder »), même en zone safe (en-tête de `BatService`, l. 22-31).
- **Observé** : avec le PvP libre, une cible en tuto est refusée pour tous les usages. Le voleur en tuto rentre et dépose ; l'intrus en tuto ne peut pas être sorti.
- **Pourquoi déclassé** : le tuto se ferme au premier vol réussi (`staleTutorial`, `TutorialService.luau:937-938`, `Lifetime.Steals > 0`, vérifié à chaque pas). Un joueur ne « garde » donc pas son tuto pour voler sans fin, comme le disait le rapport PvP. Il reste **un vol indéfendable par compte neuf** (joueur curieux, ou compte secondaire d'un troll).
- **Conséquences** : la victime perd un objet sans défense possible. En PROD, les agents de sécurité et la garde de porte sont coupés.
- **Preuves** : repro relancée (`repro-pvp/tuto-batte/run.sh /c/StealAShop`) : témoin « Defend » ; voleur en tuto : aucun coup, objet encore porté ; intrus en tuto : aucun coup. Le banc a503 ne teste le tuto qu'avec les usages Free et Box.
- **Correction** : dans `candidateFor`, ne pas appliquer la clause « tuto » de `busyReason` aux usages Defend et Intruder (calculer l'usage d'abord). Une condition. **À trancher par Cantin** : garder la protection Thief et Box pour un joueur en tuto ?
- **Difficulté et risque** : faibles. Ajouter les deux cas au banc a503.
- **Statut** : confirmé (lecture et repro relancée), portée réduite. Pas connu (L-824 parle du tuto de la victime).

### 8. [P2, déclassé de P1] [Bug confirmé et reproduit] Coup de batte puis capture : le joueur reste figé jusqu'au Reset
- **Système** : ragdoll de capture (`Guard/CatchRagdoll`, `GuardCatchRagdoll = true`) et ragdoll de la batte (`BatService`), tous deux sur `Shared/Ragdoll`.
- **Fichiers** :
  - `CatchRagdoll.luau:312` (`Throw` ne refuse que son propre `down[player]`), `:338` (garde `PlatformStand`), `:352` (le met à vrai), `:275` (le relevé remet la valeur gardée) ;
  - `BatService.luau:799`, `:809`, `:765` : même mécanique ;
  - `BatService.luau:483-503` : `busyReason` ne regarde pas `CatchRagdoll` ;
  - `GuardService.luau:3541, 3705` : la capture ne regarde pas la batte (aucune référence à `BatService` dans GuardService).
- **Attendu** : après la capture, le joueur se relève.
- **Observé** :
  1. la batte met `PlatformStand` à vrai ;
  2. la capture garde ce « vrai » ;
  3. la batte relève (faux) ;
  4. puis le relevé de la capture remet « vrai » : le joueur ne bouge plus.

  L'ordre inverse existe aussi : glissade V2 de la capture (jusqu'à 8 s), puis coup de batte dès la fin de l'étourdissement.
- **Conditions** : une cible sans objet poursuivie par un vigile de jour (ronde, intrus) et frappée par un autre joueur dans les 2 s avant la capture. Ou bien un porteur attrapé qui glisse, puis frappé.
- **Pourquoi déclassé** : rare, et le Reset du menu Roblox débloque (il n'est pas coupé dans `src`). Aucune donnée perdue. Mais un joueur sur téléphone peut ne pas le savoir.
- **Preuves** : repro du secteur (`repro-vigiles/`, vrais `GuardService`, `CatchRagdoll` et `BatService`) : 12 s après la capture, `PlatformStand` est encore vrai ; sans batte, le relevé est normal. Relu ici. Le banc a518 ne fait pas se chevaucher deux ragdolls.
- **Correction** : `CatchRagdoll.Throw` refuse quand `PlatformStand` est déjà vrai, et `BatService.busyReason` refuse une cible `CatchRagdoll.IsDown`. Deux lignes, derrière un interrupteur.
- **Difficulté et risque** : faibles.
- **Statut** : confirmé (lecture ; repro du secteur non relancée). Chemin réel à jouer (scénario 6). Pas connu.

### 9. [P2] [Bug confirmé et reproduit] Le casseur reste bloqué « greedy » tant qu'un autre joueur est dans le magasin
- **Fichiers** :
  - `StoreHeistService.luau:4641-4653` (`otherHeist` : `store.Open and store.Breaker == player and not store.Locked[player]`) ;
  - même règle dans `Heist/HeistStores.luau:29-33` ;
  - le magasin reste ouvert après le chrono tant qu'un intrus est dedans (`:4605`) ;
  - sous `StoreStealth` (PROD), aucun vigile de fin de chrono ne vient vider le magasin.
- **Attendu** : en-tête, l. 85-89 : le braquage est « en cours » tant que le chrono tourne.
- **Observé** : un casseur qui n'est jamais entré (frappé, vigile, changement d'avis) n'est jamais « fermé pour lui ». Tant qu'un autre joueur reste dans le magasin, il est refusé sur toutes les autres vitrines, avec « Easy there, greedy! Finish your heist first. ». Cela peut durer jusqu'à la nuit.
- **Conséquences** : il ne peut plus braquer et ne sait pas pourquoi.
- **Preuves** : repro du secteur (`repro-braquages/camp/`, vrais `WindowService` et `StoreHeistService`) : refus encore 60 s après le chrono. Relu ici. Le banc unevitrine ne met pas de second joueur dans le magasin.
- **Correction** : `store.Open and not store.ChronoOver` dans `otherHeist` et dans `HeistStores.Ids`. Deux lignes, plus un scénario dans unevitrine.
- **Difficulté et risque** : faibles.
- **Statut** : confirmé (lecture). Même cause que B2 et T5 : un magasin reste ouvert tant qu'un occupant y est.

### 10. [P2] [Amélioration d'expérience] Inventaire plein : on ouvre le colis, puis l'objet est perdu en arrivant en zone safe
- **Fichiers** :
  - `openRefusal` et `reachRefusal` (`StoreHeistService.luau:3256-3272`, `:2581-2622`) ne contrôlent pas la place ;
  - `UnboxService.stowItem` (`:1252-1256`) fait `Fail("InventoryFull")`, puis l'objet repart vers son rayon (`StoreHeistService.luau:4323-4328`) ;
  - aucun contrôle côté client (grep).
- **Attendu** : un refus avant l'ouverture, comme pour le vol d'un joueur (« make room before stealing », `PvPService.luau:1806-1808`).
- **Conséquences** : tout le braquage est fait pour rien, après une cinématique qui a montré l'objet. Le seul message arrive à la fin.
- **Correction** : refuser `OpenShelfBox` au début du maintien si `not DisplayService.HasInventoryRoom` (message `ItemsFull`), y compris sur les rayons d'événement. Petit changement, derrière un interrupteur.
- **Difficulté et risque** : faibles.
- **Statut** : confirmé (lecture). Classé « attendu » dans `notes/2026-12-11_surveillance-prod.md:36`, sans contrôle avant l'ouverture.

---

## 3. Toutes les autres découvertes, par secteur

Une ligne par découverte. La colonne « Source » donne le ou les secteurs qui l'ont vue. Le détail est dans leurs rapports.

### Achats et boutique Robux

| ID | P | Catégorie | Découverte | Source |
| --- | --- | --- | --- | --- |
| A3 | P3 (déclassé de P2) | Lecture du code | Pack de Speed : le message « +X Speed added! » donne la Speed sans le trail, jusqu'à 25 fois moins que la carte. Le don et le HUD sont justes (`MonetizationService.luau:1465-1470` ; carte : `RobuxShopController.luau:979-987`). Une ligne | tapis, achats (M1) |
| A4 | P3 | Lecture du code | Server Luck ×4 et ×8 : la fenêtre d'achat est ouverte par le serveur sans PolicyService (`onPromptServerLuck`, `:1625-1645`). Seul le client vérifie. Avec un client modifié, un compte restreint paie et son reçu reste retenu. Une ligne (`paidRandomPolicy`) | achats (I2) |
| A5 | P3 | Risque d'architecture | Double don si un appel plante après le premier effet. Exemples : `AddCash` puis `LogEconomy` ; Starter Pack ; tranche Server Luck puis annonce. `pcall(grant)` envoie tout dans `PendingGrants`, qui refait tout (`:2198-2221`). Aucun déclencheur connu | achats (I1) |
| A6 | P3 | Risque d'architecture | Couper `CashTiers`, `TrainingTiers`, `VIPPass` ou `RobuxShop` retire l'effet de gamepasses payés (`Config/Monetization.luau:982-993`). Le banc l807 fige ce comportement | achats (I3), économie |
| A7 | P3 | Déjà connu | Server Luck reçue pendant l'arrêt du serveur (30 s au plus) : la tranche est perdue (`grantServerLuck` ne lit pas `luckKeep.closed`). Limite écrite dans le code | achats (I5) |
| A10 | P3 | Bug confirmé et reproduit | Une bulle gratuite prise pendant un ×100 payé relance le compte : 5 crédits ×100 au lieu de 3 (`TrainingService.luau:837-839`). Favorable au joueur. À arbitrer | tapis |
| A12 | P3 | Amélioration d'expérience | Icônes par défaut sur Roblox pour des offres en vente : gamepasses VIP, ×4, ×8 et ×16 Cash (visibles sur la page Store), packs de Speed, bulles, Open Now (`GP_VIP.png` et `DP_OpenNow.png` existent, L-754) | achats-roblox |
| A15 | P3 | Lecture du code | Le bouton Robux du HUD (« x2 SPEED », boosts) affiche le prix de la Config, pas celui de Roblox (`HudMenuController.luau:490, 513`). La boutique lit le prix Roblox (`RobuxPriceStrict`). Prix justes aujourd'hui | ui |
| A8 | P4 | Lecture du code | La remise à zéro admin efface `PendingGrants`, `HeldReceipts`, `PaidBubbleBoosts`, `Boosts` et les armes et trails Robux (`AdminService.luau:1187-1197`). Refusée en PROD : touche DEV et TEST | sauvegardes, achats (M4) |
| A9 | P4 | Risque d'architecture | La valeur d'une bulle payante dépend de `TreadmillRhythm` (live). Couper le rythme divise par 3 ce qui a été payé (`BubbleService.luau:246-258`) | tapis |
| A13 | P4 | Amélioration d'expérience | Open Now 8 et 15 min encore en vente sur Roblox. Sans risque : le jeu ne les propose plus, et leurs reçus sont encore livrés | achats-roblox |
| A14 | P4 | Amélioration d'expérience | La description Roblox de +4 Displays n'a pas « Unlocks with Floor 1 » | achats-roblox |
| A16 | P4 | Risque d'architecture | `WheelService.AddSpins` plafonne à 99 en silence et renvoie `true`. À traiter avant de vendre des tours | récompenses |

Vérifiés sans écart (achats-roblox, Open Cloud et place PROD lue dans Studio) :
- les 62 offres ont les mêmes prix sur Roblox et dans le code ;
- aucune tarification régionale ;
- tous les Ids non nuls du code PROD existent sur Roblox ;
- la place PROD ouverte dans Studio a les mêmes modules que `main`.

### Économie et classements

| ID | P | Catégorie | Découverte | Source |
| --- | --- | --- | --- | --- |
| E3 | P2 | Lecture du code | Les récompenses en « minutes de revenus » (roue, quêtes, calendrier) et les packs d'argent Robux comptent les temporaires : boost ×2, ×2 du samedi, admin abuse jusqu'à ×100, soit jusqu'à ×400 au total (`Prize/Grant.luau:83-86`, `RewardService.luau:386-389`, `MonetizationService.luau:1856-1858`). Les packs le font exprès (« comme le HUD »), l'admin abuse sans doute pas. **À trancher par Cantin** | économie |
| E4 | P3 | Lecture du code | Le revenu hors ligne garde le bonus d'amis que le classement retire (`OfflineService.luau:230-236`) : +15 à +60 % pendant toute l'absence | économie |
| E5 | P3 | Couverture | Aucun banc ne suit la chaîne réelle des revenus. l804 et l807 testent `MonetizationService.GetIncomeMultiplier`, que le jeu n'appelle jamais. a161 tourne sans Monetization ni Hub | économie |
| E6 | P4 | Risque d'architecture | Trois chaînes d'accroches tenues à la main. Deux définitions du « temporaire » (Offline, Leaderboard). Une API morte | économie |
| TP1 | P3 | Amélioration d'expérience | La barre « NEXT ZONE » du tapis est linéaire : environ 1 % à l'arrivée dans une zone, puis elle se remplit d'un coup à la fin (`TreadmillGoalController.luau:59`). Proposition : échelle log | tapis |
| TP2 | P4 | Risque d'architecture | Le « gain du tapis par seconde » est calculé à 4 endroits, et `GetGainMultiplier` est remplacé à la suite par deux services. Aucun banc ne les charge ensemble | tapis |

### Récompenses

| ID | P | Catégorie | Découverte | Source |
| --- | --- | --- | --- | --- |
| E8 | P3 | Amélioration d'expérience | Une récompense atteinte mais pas réclamée avant minuit UTC est perdue sans avertissement. Un jour refusé pour inventaire plein fait reculer le calendrier (`RewardService.luau:279-295`) | récompenses |
| E9 | P3 | Lecture du code | Une erreur pendant le don d'une quête la note quand même comme réclamée (`QuestService.luau:322-327`). La roue, les codes et le calendrier rendent la réclamation | récompenses |
| E10 | P3 | Lecture du code | La quête EarnCash compte l'argent des récompenses du jour et des packs Robux (`QuestService.luau:285-295`) | récompenses |
| E12 | P3 | Bug probable | La quête « Steal an item from a player » (poids 1 sur 11) peut être inachevable sur un serveur calme : `BotShop = false` en PROD, et aucun filtrage n'existe (`Config/Quests.luau:88-98`) | config |
| E11 | P4 | Lecture du code | Code « Item » refusé pour inventaire plein : mauvais message. Aucun code actif aujourd'hui | récompenses |
| E13 | P4 | Lecture du code | Badge « Reborn » impossible à obtenir en PROD (`Rebirth = false`) | config |

### Colis et luck

| ID | P | Catégorie | Découverte | Source |
| --- | --- | --- | --- | --- |
| C3 | P3 | Bug confirmé et reproduit | Les « Détails des chances » ignorent l'admin abuse : Épique affiché 6,96 % pour 12,49 % tiré (`ChanceDetails.luau:158-187, 226-234`). À corriger avant de montrer les chances (n° 3) | colis |
| C4 | P3 (déclassé de P2) | Lecture du code | Les événements « LUCK ×3 » et « POTION RAIN » annoncent un effet qu'ils ne donnent pas. LuckRush n'agit plus sur les magasins depuis la vague 62 (`ShelfOpen.EventLuck = false`) ; les potions sont retirées. Lancés seulement par un admin, d'où P3 | colis, événements |
| C5 | P3 | Amélioration d'expérience | À la tombée de la nuit, la cinématique en cours est annulée après que l'objet a été montré (`NightCycleService.luau:813-820`, `CancelReveal`). Rien ne refuse une ouverture juste avant la nuit | colis, braquages |
| C6 | P4 | Risque d'architecture | Quatre multiplicateurs passent hors de `OpenLuck.Combine` (méga tirage, MinLuck, admin abuse, événement). `drawLuckV2` dépend d'un effet de bord (`lastTableLuck`) | colis |

### Braquages

| ID | P | Catégorie | Découverte | Source |
| --- | --- | --- | --- | --- |
| B2 | P3 | Bug probable | Un intrus qui reste dans un magasin après le chrono le garde ouvert et le ferme pour tous les autres (`StoreNoLateEntry`), jusqu'à la nuit, sauf si la ronde le trouve | braquages |
| B3 | P4 | Risque d'architecture | La règle « braquage en cours » est écrite deux fois. L'état `Leaving` n'est jamais posé. `onPoliceCalled` ne sert plus pour les magasins. `itemIncome(zone)` a un paramètre inutilisé | braquages |

### Vigiles

| ID | P | Catégorie | Découverte | Source |
| --- | --- | --- | --- | --- |
| V2 | P3 | Risque d'architecture | Huit couches règlent la vitesse du vigile (`GuardService.luau:2672-2814`). Le plafond `ChaseResumeCalm` s'applique à toute la poursuite, alors que sa cause a été déclarée « non prouvée » (`f57e9c77`) | vigiles |
| V3 | P4 | Risque d'architecture | L'ancienne loi V2 (environ 300 lignes) ne sert plus qu'au conducteur du camion | vigiles |
| V4 | P4 | Risque d'architecture | `GuardService.OnGuardGone` n'a plus d'abonné | vigiles |
| V5 | P4 | Risque d'architecture | Des relevés temporaires sont livrés en PROD (`ChaseLog`, `NoticeLog`, `LightDiag` : 1 450 lignes inertes), et 3 à 4 `print` `[CatchThrowV2]` partent à chaque capture | vigiles |
| V6 | P4 | Déjà connu | 30 `pcall(require(Guard/…))` retombent sans avertissement sur l'ancienne règle | vigiles (passation) |

### PvP et boutiques des joueurs

| ID | P | Catégorie | Découverte | Source |
| --- | --- | --- | --- | --- |
| P2x | P3 | Lecture du code | DEV seulement (`ShopAttackerMarkDev`) : le coup du propriétaire sur un attaquant marqué qui porte un objet ne le fait pas tomber, car l'usage Intruder est testé avant Box et Thief (`BatService.luau:622-652`) | pvp |
| P3x | P3 | Amélioration d'expérience | Un objet volé ramené avec un inventaire devenu plein repart chez la victime (`PvPService.luau:1586-1592`) | pvp |
| P4x | P3 | Lecture du code | La prise au sol n'a pas la marge de latence de la prise au présentoir (`PvPService.luau:1819-1851`) | pvp |
| P5x | P3 | Amélioration d'expérience | Une boutique « scellée » (porte refaite, intrus dedans) est affichée OPEN pour tout le monde | pvp |
| P6x | P4 | Risque d'architecture | Six interrupteurs décident qui sort d'une boutique. Le verrou posé sur une boutique scellée n'a aucun banc | pvp |
| P7x | P4 | Risque d'architecture | `PvPService` lit ses interrupteurs de cinq façons ; `safeZoneSpeedOn` n'est lu qu'au chargement | pvp |

### Inventaire et progression

| ID | P | Catégorie | Découverte | Source |
| --- | --- | --- | --- | --- |
| I1x | P2 | Lecture du code | L'arme gagnée par l'Index (zone 1 Wrench, zone 4 Sledgehammer) n'est pas publiée dans `OwnedTools` : `IndexService.grantItem` (`:223-235`) n'appelle pas `ShopService.RefreshPlayer`, contrairement aux autres dons. La carte manque jusqu'à la reconnexion et la boutique propose de l'acheter (achat refusé, sans débit). Trois lignes | inventaire |
| I2x | P3 | Bug probable | L'état d'inventaire n'est envoyé qu'au changement (`InventoryService.luau:344-355`), sans renvoi si le client l'a manqué. Piste pour L-770 | inventaire, sauvegardes |
| I3x | P3 | Lecture du code | Un objet dont l'ItemId sort du catalogue devient invisible et invendable, sans migration (`DisplayService.luau:2171-2175`). À régler avant tout retrait d'objet | inventaire, sauvegardes |
| I4x | P3 | Amélioration d'expérience | Au-delà de 4 actions par seconde (pose, retrait), les clics sont ignorés sans message | inventaire |
| I6x | P3 | Amélioration d'expérience | L'ordre de la réserve change à chaque prise en main (`DisplayService.luau:833-860`) | inventaire |
| I5x | P4 (déclassé de P3) | Risque d'architecture | `IndexDiscovered` (5 à 25 Ko en fin de jeu) est répliqué à tous les joueurs. Rare (une fois par nouvel objet), non mesuré | inventaire |
| I7x | P4 | Risque d'architecture | `Vault` est mort mais encore testé partout. Le revenu est calculé à 4 endroits. Les crochets dépendent de l'ordre d'`Init` | inventaire |

### Tuto et première expérience

| ID | P | Catégorie | Découverte | Source |
| --- | --- | --- | --- | --- |
| T1 | P2 (déclassé de P1) | Déjà connu | La nuit et le tuto (L-820 point 5). En PROD, le blocage à l'étape 1 dure 15 s au plus (nuit raccourcie, voir § 1). L'objet porté est perdu si la nuit tombe pendant le premier braquage : retour à l'étape 2 | tuto, événements |
| T2 | P2 | Bug confirmé et reproduit | Passer à l'étape 5 mène à une impasse à l'étape 7 : « Step on the green pad » sans flèche ni argent, et l'objet resté au sol n'est plus montré (`TutorialService.luau:1539-1547`, tuto v3 sans don) | tuto |
| T3 | P2 | Bug confirmé et reproduit | L'objet du tuto volé à l'étape 5 laisse le joueur sans guidage, avec une flèche vers un présentoir vide (`:1510-1531` ; `TutorialSafe = false` en PROD) | tuto |
| T4 | P2 | Bug confirmé et reproduit | Un objet offert (roue gratuite, code) exposé avant le braquage termine le tuto sans un mot (`staleTutorial`, `:931-943`, « objet déjà exposé »). Le braquage n'est jamais appris | tuto |
| T5 | P2 | Lecture du code | Un magasin ouvert par un autre joueur envoie le joueur du tuto vers une entrée fermée pour lui : `openStoreNear` ne lit que `IsOpen` (`:653-669`). Même cause que n° 9 | tuto |
| T6 | P3 | Risque d'architecture | `TutorialSafe` (DEV) protège sans limite un tuto qui ne finit pas. À borner avant de l'allumer en PROD | tuto |
| T7 | P3 | Déjà connu | Le message de fin du bouclier s'affiche pendant le tuto (L-824) | tuto |
| T8 | P4 | Risque d'architecture | Le tuto porte plus de code mort que de code joué (étapes 8, 9, 11 à 14). Le commentaire « le DEV garde le bot » de `BotShop` est faux | tuto |

### Nuit, événements, véhicules

| ID | P | Catégorie | Découverte | Source |
| --- | --- | --- | --- | --- |
| EV1 | P3 | Lecture du code | Les boutons Night et Day du panneau admin en ligne sont toujours refusés, avec « Day/night cycle is off. » : `SkipTo` sort hors de Studio (`NightCycleService.luau:1035-1038`). Les retirer d'`OnlineEvents`, ou décider : forcer la nuit en PROD renvoie tout le couloir chez soi | événements |
| EV2 | P3 | Lecture du code | L'effet de bord de `f3db0ddf` : camion et fourgon de l'admin ensemble, ou de nuit (voir § 1) | événements |
| EV3 | P3 | Lecture du code | Quand `TruckDelay < 1` (« ADMIN ABUSE » du samedi), le camion suivant écrase le chrono du camion cassé : ses conducteurs ne viennent jamais (`TruckEventService.luau:1331, 1626-1645`) | événements |
| EV4 | P3 | Bug probable | Quand l'arche de la zone 7 sera posée alors que la zone est éteinte, le trajet du fourgon s'allongera : `pathPoints` ne filtre pas les zones éteintes (`ArmoredVanService.luau:421-438`). Une ligne | événements |
| EV5 | P3 | Amélioration d'expérience | En PROD, la nuit dure environ 15 s, pas 2 min. Confirmé par lecture : `NightTeleportHome` vide le couloir, puis `shortenIfCorridorEmpty` raccourcit. Est-ce voulu ? | événements |
| EV6 | P4 | Risque d'architecture | L'exclusivité des grands événements se règle couple par couple ; le couple fourgon et Fortune manque | événements |
| EV7 | P4 | Risque d'architecture | Les abonnements `MessagingService` (annonces admin, annonces entre serveurs) ne réessaient pas après un échec au démarrage | événements |

### Interfaces

| ID | P | Catégorie | Découverte | Source |
| --- | --- | --- | --- | --- |
| U1 | P2 | Lecture du code (mesure Studio) | Inventaire au téléphone : Hold et Sell font environ 17×18 px, et les onglets environ 25 px de haut. Un raté sur Hold déclenche `place()` : l'objet est exposé (`InventoryController.luau:1412-1444`) | ui |
| U2 | P3 | Lecture du code (mesure) | Boutiques d'armes et de trails, Index : boutons sous 44 px. Buy et Robux Buy sont côte à côte | ui |
| U3 | P3 | Lecture du code (mesure) | Onglets de la boutique Robux : 32 px. Leur MinSize 44 est annulée par l'AspectRatio (piège à retenir) | ui |
| U5 | P3 | Risque d'architecture | « Téléphone » est décidé par `TouchEnabled and not KeyboardEnabled` à 9 endroits, au lieu de `PreferredInput`. Effet probable sur les appareils hybrides | ui |

Le prix du HUD est en A15. Les points déjà connus (L-614) ne sont pas recomptés.

### Performances (aucun Play : coûts théoriques, comptages Studio)

| ID | P | Catégorie | Découverte | Source |
| --- | --- | --- | --- | --- |
| F1 | P2 | Déjà connu | La map se décharge et se recharge (L-839) ; 6 écouteurs `DescendantAdded` du client repassent à chaque retour | perf |
| F2 | P3 | Risque d'architecture | 42 % de ReplicatedStorage (environ 9 360 instances) sont des gabarits que seul le serveur clone, envoyés à chaque téléphone. `Workers` et `Construction` ne sont lus par aucun code | perf |
| F3 | P3 | Couverture | Les correctifs de perf du 29/11 sont allumés mais jamais remesurés (T-547, T-548). Aucun banc ne mesure un coût | perf |
| F4 | P3 | Risque d'architecture | Les 12 lampes de ronde ont des ombres (`LampShadows = true`). Sans coût aujourd'hui (non rendues, L-642), mais coûteuses si l'éclairage change | perf |
| F5 | P3 | Déjà connu | L'ouverture d'un colis crée environ 7 000 instances en 15 s chez les spectateurs. Jamais remesuré | perf |
| F6 | P4 | Risque d'architecture | `RBX_ANIMSAVES`, `Previews` et `AnimRigs` (51 % de ServerStorage) et `Workspace/Greybox` sont publiés en PROD. Choix de Clément | perf |
| F7 | P4 | Bug probable | Joueurs partis gardés en mémoire par 6 contrôleurs si `PlayerCharacterDestroyBehavior` n'est pas sur `Enabled`. Propriété à vérifier dans Studio | perf |
| F8 | P4 | Risque d'architecture | `UI_Admin` (954 instances) est copié dans l'écran de chaque joueur | perf |

### Configuration et interrupteurs

| ID | P | Catégorie | Découverte | Source |
| --- | --- | --- | --- | --- |
| K1 | P2 | Lecture du code | 25 fonctions allumées seulement en DEV (décompte refait) : le banc sortiecand est rouge, alors que la règle est « DEV = PROD ». Parmi elles : `TutorialNoPaidOffers`, `TutorialSafe`, `ShopAttackerMark`, `UpgradesList`, `PlaytimeFixedItem`. À trancher une par une avant la prochaine publication | config |
| K2 | P3 (déclassé de P2) | Risque d'architecture | La règle C2 (« en PROD, seulement ce qui a un test humain passé ») n'est plus appliquée : 296 fonctions sont allumées et beaucoup de T- sont ouverts. CLAUDE.md et le skill la citent encore. Aucun effet sur les joueurs | config |
| K3 | P3 | Risque d'architecture | Commentaires faux : 115 blocs `X = true` disent « Éteint en PROD » ; `Monetization` et `ProductIds` disent « à créer » ; `Economy.luau:10` ; Playtime7 et DailyJ2OGTitle. Un agent peut mal conclure | config, vigiles, sauvegardes, économie, récompenses, achats-roblox |
| K4 | P3 | Risque d'architecture | `/feature` contourne `AdminProdSafety` et le journal durable (`LiveFeaturesService.luau:66-99`) | config |
| K6 | P3 | Risque d'architecture | Les interrupteurs qui changent la forme du profil (`ItemsV3`, `EconomyBT`, `Zone7`…) se règlent aussi par ConfigService. Deux serveurs peuvent alors convertir un joueur dans un sens puis dans l'autre | sauvegardes, config |
| K5 | P4 | Risque d'architecture | `PlayerCollision` a un sens inversé : `false` veut dire que le service agit | config |

### Sauvegardes

| ID | P | Catégorie | Découverte | Source |
| --- | --- | --- | --- | --- |
| S1 | P2 | Bug probable | L-770 (1a), « inventaire disparu » : aucune cause dans le code de sauvegarde. Causes possibles, par ordre : écran vide (I2x) ; progrès d'avant la dernière sauvegarde automatique, car un objet braqué n'est jamais sauvegardé tout de suite (`UnboxService.stowItem`) ; objet porté au départ ; objet au sol volé. Pour trancher : lecture PROD des versions du profil (scénario S1, accord de Cantin) | sauvegardes |
| S2 | P3 | Bug probable | Après 45 s, on joue sans profil chargé (`LoadingConfig.MaxWait = 45`) : les gains du tapis sont refusés sans message | sauvegardes |
| S6 | P3 | Couverture | Aucun banc pour la reprise par un autre serveur (« External »), un écouteur de départ qui yield, ou un départ pendant le chargement | sauvegardes |

### Sécurité

| ID | P | Catégorie | Découverte | Source |
| --- | --- | --- | --- | --- |
| X1 | P3 | Lecture du code | Un non-admin peut vider le journal admin du jour en environ 3 min : 6 lignes « Not an admin. » par seconde, et la clé du jour est coupée à 1 000 lignes (`AdminService.luau:1258-1264, 419-435`) | sécurité |
| X2 | P4 | Bug probable | `ClaimGroupGift` relit le groupe à chaque clic (jusqu'à 360 lectures par minute) | sécurité |
| X3 | P4 | Risque d'architecture | `prodAllows` laisse passer en PROD toute commande de la section TargetBoost | sécurité |
| X4 | P4 | Couverture | Le refus de l'anti-triche à la prise (6 remotes) n'a aucun banc | sécurité |

### Couverture des bancs (transverse)

| ID | P | Catégorie | Découverte | Source |
| --- | --- | --- | --- | --- |
| M1 | P2 | Couverture | La configuration PROD n'est pas testée. La plupart des bancs passent par `sortie-lot1-banc/coupe.sh`, qui remet environ 286 interrupteurs à leur valeur d'avant la sortie (dont `StoreStealth`, `NightTeleportHome`, `TutorialV3`, `AdminWorldEventsOnline`). Preuve : a27 « prod » rougit sans `coupe.sh` | braquages, tuto, événements, pvp |
| M2 | P2 | Couverture | Le seul banc de `NightTeleportHome` (`nuitmaison`) est cassé (« Features.NightGuards introuvable », 24 échecs sur 31) et n'est pas au lanceur. Réparé à la main, il passe. `CancelReveal` n'a aucun vrai banc | braquages, événements, portail de nuit |
| M3 | P3 | Couverture | Bancs rouges, périmés ou sautés : a485 (C2g), a476 (H6 contre le méga tirage), autopop (désactivé), a263 (simulateur : `Vector2.new`), a123 (2 arguments attendus), a527 (rouge depuis le 07/12), a17-heist, a103 et a110 sautés, a70 réduit à `window`, a48 qui attend encore « +5 % d'index » | achats, colis, braquages, événements, économie |
| M4 | P4 | Couverture | `vitresortie` est lancé depuis un dossier d'agent (`.claude/worktrees/agent-a4aa…`), pas depuis le dépôt | braquages, pvp |

---

## 4. Corrections recommandées en premier

Toutes passent derrière un interrupteur (règle du code). Les coûts sont estimés.

| Ordre | Quoi | Coût | Risque | Décision de Cantin ? |
| --- | --- | --- | --- | --- |
| 1 | **Bulle payante** (n° 2) : rendre les crédits restants à la fin de séance | ~20 lignes + banc | faible | non |
| 2 | **×3 Luck** (n° 4) : cumuler la durée ou griser la carte pendant la dose ; minuteur HUD (Clément) | 1 ligne + UI | faible | oui (V0 a489) |
| 3 | **Chances des boosts** (n° 3, C3) : corriger `ChanceDetails` pour l'admin abuse, puis `LuckOddsHidden = false` et publier | ~10 lignes + publication | faible | oui |
| 4 | **Message du pack de Speed** (A3) : × trail dans le texte | 1 ligne | nul | non |
| 5 | **PolicyService côté serveur** pour la Server Luck ×4 et ×8 (A4) | 1 ligne | nul | non |
| 6 | **Double don** (A5) : effet définitif en dernier, `pcall` autour de l'annonce, de la télémétrie et du rafraîchissement ; banc qui injecte une erreur après l'effet | ~15 lignes + banc | faible | non |
| 7 | **Zone des cadeaux** (n° 1) : `Grant` et `CodeService` sur `referenceZone` | ~10 lignes + banc | jeu : cadeaux moins généreux | oui |
| 8 | **Record « Most money/s »** (n° 5) : revenu permanent calculé au même instant | 1 ligne + banc | faible | oui, pour les records déjà gonflés |
| 9 | **Secrets du camion et du fourgon** (n° 6) | 1 condition + banc a530 | jeu | oui |
| 10 | **Temporaires dans les récompenses** (E3) : décider d'abord | moyen | argent, affichage | oui |
| 11 | **Inventaire plein avant l'ouverture** (n° 10) | ~5 lignes | faible | non |
| 12 | **Arme de l'Index** (I1x) : `ShopService.RefreshPlayer` | 3 lignes | nul | non |
| 13 | **Tuto et défense** (n° 7) : Defend et Intruder permis sur une cible en tuto | 1 condition + a503 | faible | oui, pour Thief et Box |
| 14 | **Batte et capture** (n° 8) | 2 lignes + banc | faible | non |
| 15 | **Casseur « greedy »** (n° 9) | 2 lignes + unevitrine | faible | non |
| 16 | **Tuto** : T2 (branche étape 7), T4 (« vétéran » = signes réels), T5 (`openStoreNear`), puis K1 (`TutorialNoPaidOffers`, `TutorialSafe` borné, T6) | petits | faible | oui pour K1 |
| 17 | **Admin et événements** : EV2 (garde-fous et banc a27), EV1 (retirer Night et Day en ligne), C4 (retirer LuckRush et PotionRain) | ~15 lignes | nul | oui pour EV1 |
| 18 | **Hygiène des bancs** : a27, a485, a476, autopop, nuitmaison (réparé et inscrit), vitresortie, a263, a123, a527 ; puis un passage « config PROD » sans `coupe.sh` pour les bancs du braquage, de la nuit et du tuto | moyen | nul | non |
| 19 | **Commentaires faux** (K3) : une ligne d'en-tête « `X = true` fait foi » ou un nettoyage en lot | faible | nul | non |

Les fusions déjà prêtes (portail de nuit, fourgon, caisse, Sleeping Guards) sont en section 10.

---

## 5. Scénarios de Play pour Cantin

Sur DEV, ProfileStore en mock sauf mention. Les tests d'UI au téléphone vont aussi à Clément (règle des tests visuels).

1. **Bulle payante perdue** (n° 2), Studio, seul. Sur ton tapis, barre de commande serveur : `workspace:SetAttribute("MonetizationTest","<toi> Bubble100")`. Au message « ×100 Speed bubble », saute. Remonte.
   - À voir : les pops ×100 ne reviennent pas ; un seul crédit ×100, ou aucun.
2. **Zone des cadeaux** (n° 1), Studio, profil de test.
   1. `RewardTest "reset <toi>"`, finis le tuto, réclame J1.
   2. `RewardTest "days 1"`, réclame J2 (colis de zone 3).
   3. `WheelTest "reset <toi>"`, `WheelTest "force 2"`, tourne.
   - À voir : un objet de zone 3 (attendu : zone 1). Avec `force 6` : zone 4.
   - Puis jusqu'à J7, `QuestTest "reroll <toi>"` jusqu'à StealPlayer, `QuestTest "done <toi>"`, réclame. Si J7 était en zone 6 : un Secret.
3. **×3 Luck racheté** (n° 4) : `MonetizationTest "<toi> Luck3"` deux fois, à 1 min d'écart.
   - À voir : `PersonalLuckEndsAt` repart à 30 min au lieu de s'allonger ; rien au HUD.
4. **Record gonflé** (n° 5) : boutique avec objets ; note `Lifetime.BestIncome` ; admin abuse Cash ×10 ; attends 3 s. Puis, en **une seule** commande serveur : `EventService.SetOverlay(nil)`, `LeaderboardService.TrackBest(joueur)`, puis affiche `BestIncome`.
   - À voir : environ ×10 le revenu normal.
5. **Voleur en tuto** (n° 7), Start Server à 2 joueurs. Joueur 1 a fini le tuto et expose un objet. Joueur 2 a un profil neuf. Joueur 2 casse la porte de 1, entre, prend l'objet. Joueur 1 le frappe à la batte, dedans puis dehors.
   - À voir : aucun coup ne compte et 2 dépose. Ensuite, le tuto de 2 doit se fermer (« tuto périmé » dans la sortie).
6. **Batte puis capture** (n° 8), 2 joueurs. A, sans objet, entre dans un magasin à vitrine cassée et se fait repérer. B frappe A pendant que le vigile arrive. Le vigile attrape A au sol. Trois essais.
   - À voir : A reste immobile jusqu'au Reset.
   - Variante : A porteur, attrapé ; B le frappe environ 3 s après la capture.
7. **Magasin occupé** (n° 9, B2, T5), 2 joueurs.
   1. Joueur 1 casse la Supérette sans entrer ; joueur 2 entre pendant les 10 s et reste caché.
   2. Après le chrono, joueur 1 frappe le Kiosque.
   - À voir : « greedy » et aucun dégât tant que 2 est dedans.
   - Puis 3 min immobile pour 2 : la ronde le trouve-t-elle ?
   - Variante tuto : 2 sur un compte neuf arrive plus de 10 s après : il lit « Sneak into the store! » et il est refoulé.
8. **Inventaire plein** (n° 10, P3x, I4x). Inventaire à 30.
   - Braque et ouvre un colis : rien ne refuse ; en zone safe, « inventory full » et l'objet repart.
   - Retire un objet exposé : message « Your inventory is full ».
9. **La nuit pendant une action** (T1, C5, EV5).
   - Ouvre un colis rare environ 5 s avant la nuit (panneau admin, Events, Night) : l'objet apparaît, puis tu es téléporté et il est perdu.
   - Chronomètre la nuit, de « Night has fallen » à « Dawn » : environ 15 s attendues.
   - Compte neuf : connexion pendant la nuit, durée sans flèche.
10. **Tuto** (T2, T4), compte neuf.
    - Vole, pose l'objet au sol, clique Skip dès qu'il apparaît, fais 10 s de tapis. À l'étape 7 : pas de flèche, objet oublié.
    - Autre compte : tour de roue gratuit avant le braquage ; si BOX, expose l'objet. La bulle disparaît sans message.
11. **Pack de Speed** (A3) : équipe un trail, note la carte « 10 Minutes of Speed », achète en test.
    - À voir : le message vaut la carte divisée par le trail ; le HUD monte du bon montant.
12. **Arme de l'Index** (I1x) : profil neuf sans Wrench, complète la zone 1 de l'Index, « Claim ».
    - À voir : la carte Wrench manque dans l'inventaire et la boutique propose « Buy ».
13. **Événements admin** (C4, EV1, EV2, EV3), DEV publié (pas Studio).
    - LuckRush, puis 5 colis de magasin et 5 du camion : le « ×N LUCK » ne monte que sur le camion.
    - Bouton Night : « Day/night cycle is off. ».
    - Van puis Truck : les deux en jeu.
    - Admin abuse Trucks ×10 : casse un camion en moins d'une minute, garde un objet ; aucun conducteur à la fin des 3 min.
14. **Récompenses pendant l'admin abuse** (E3) : note un « 5 min of cash », lance un admin abuse Cash ×10, réclame. Dis si ×10 est voulu.
15. **Téléphone** (U1 à U3, A15 ; aussi pour Clément), simulateur iPhone puis petit Android, en paysage.
    - Inventaire : 5 appuis sur Hold ; combien exposent l'objet à la place ?
    - Onglets ITEMS, TOOLS, POTIONS, TITLES ; Sell, puis Yes et No.
    - Boutique d'armes : Buy au pouce ; une fenêtre Robux s'ouvre-t-elle ?
    - Onglets de la boutique Robux.
    - Prix « x2 SPEED » : HUD, carte et fenêtre Roblox égaux ?
16. **Sauvegardes** (S1).
    - S2 : ramène un objet, attends 60 s sans encaisser, quitte et rejoins aussitôt un autre serveur DEV. L'objet et l'argent sont-ils là ?
    - S1 (lecture seule de la PROD, **ton accord et le pseudo du joueur de L-770 sont nécessaires**) : comparer `Items` d'une version du profil à l'autre.
17. **Performances** (F1 à F5).
    - Longue session : 3 joueurs, 45 min, mémoire relevée chaque minute (relevé préparé à la demande).
    - T-547 et T-548 avec chiffres : Ko/s pendant le fourgon, pire image à la tombée de la nuit.
    - Téléphone : mémoire à l'arrivée et au hub (L-839).
18. **Boutique Robux en PROD** : chaque carte (VIP, ×4/×8/×16 Cash, packs de Speed, bulles, Server Luck, ×3 Luck). Le prix affiché doit être celui de Roblox et la fenêtre doit s'ouvrir.
19. **Quête sans bot** (E12) : seul sur le serveur, `QuestTest "reroll <toi>"` jusqu'à StealPlayer. Peut-on la finir ?

---

## 6. Fonctionnalités insuffisamment testées, et bancs verts malgré un défaut

### Bancs verts alors que le défaut existe

| Banc | Défaut qu'il laisse passer | Pourquoi |
| --- | --- | --- |
| bullespayantes, bullerythme | bulle payante perdue (n° 2), relance ×100 (A10) | faux `BubbleBoost` ; bullerythme fige « rien rendu à la descente » |
| a266 | zone des cadeaux (n° 1) | ne contrôle que la rareté par rapport à l'objet donné, jamais la zone choisie |
| a517 (a530) | Secrets hors zone (n° 6) | `allFrom` saute les raretés `AllZones` |
| chancesvue | admin abuse oublié (C3) | compare la vue à `ChanceDetails` lui-même, pas au tirage |
| a161, l804, l807 | record gonflé (n° 5), API morte (E5) | facteur toujours 1 ; `GetIncomeMultiplier` jamais appelé par le jeu ; montant recalculé avec la formule du code |
| l807 | message du pack (A3), effet payé retiré (A6) | aucun trail ; fige « coupé : paliers ignorés » |
| a503 | défense contre un joueur en tuto (n° 7) | état « tuto » testé seulement avec Free et Box |
| a518 | batte puis capture (n° 8) | une seule capture, aucun chevauchement |
| unevitrine | casseur « greedy » (n° 9) | aucun second joueur dans le magasin |
| a167 | LuckRush sans effet (C4) | vérifie que l'attribut est posé, pas qu'il est lu |
| harnais a28 (tutov3, botshop) | T2, T3 | le faux `GetCollectTarget` rend toujours la plaque 1 |
| a169 | T4 | `staleTutorial` testé seulement sur des vétérans |
| adminprod | journal admin vidé (X1) | une ligne par tentative est l'attendu du banc |
| a27 « prod » | retour en arrière de `f3db0ddf` | vert seulement grâce à `coupe.sh` |
| argent253 | reprise « External » perdue | le faux ProfileStore ne connaît que « Manual » et « Shutdown » |
| a38 | double don (A5) | injecte un refus avant l'effet, jamais après |
| a48 | (à relire) | attend encore « +5 % d'index », bonus retiré : peut-être un contrôle sauté |

### Fonctions sans banc, ou avec un banc partiel

- `CancelReveal` et la téléportation de nuit (`nuitmaison` cassé, hors lanceur) ; `resumeChrono` ; `payPartners`.
- Configuration PROD réelle des braquages, de la nuit, du tuto et des événements (`coupe.sh`, M1).
- La chaîne réelle des revenus de bout en bout (E5) ; le bonus d'amis hors ligne.
- `HotbarService` ; `OwnerInventoryState` (envoi unique) ; `IndexService.grantItem` côté arme.
- `HudTouchRails` ; tailles réelles des boutons (le faux Roblox ne calcule aucune mise en page).
- Refus de l'anti-triche à la prise (X4) ; écouteur de départ qui yield ; départ pendant le chargement.
- Deux `ProcessReceipt` du même reçu pendant PolicyService ; reçu Server Luck pendant l'arrêt.
- Les Ids PROD n'ont aucun contrôle automatique contre Roblox (seulement le relevé Open Cloud du 13/12).
- Aucun banc de coût : travail par image, réseau, instances, mémoire.
- Inventaire : aucun banc n'a pu tourner pendant l'audit (lancements interrompus) ; les absences listées par ce secteur restent à confirmer.

---

## 7. Problèmes propres à la PROD

| Sujet | Interrupteur ou réglage PROD | Effet |
| --- | --- | --- |
| Chances cachées sur les boosts payants | `LuckOddsHidden = true` | conformité Roblox (n° 3) |
| 25 fonctions DEV seules | `X = false`, `XDev = true` | la PROD n'a pas `TutorialNoPaidOffers`, `TutorialSafe`, la marque de l'attaquant, `UpgradesList`… ; sortiecand rouge (K1) |
| Bulles payantes et rythme | `BubblesPaid`, `TreadmillRhythm` (live) | n° 2 ; couper le rythme divise la valeur payée par 3 (A9) |
| Gamepasses par paliers | `CashTiers`, `TrainingTiers`, `VIPPass`, `RobuxShop` | les couper retire un effet payé (A6) |
| Nuit | `NightTeleportHome = true`, `NightGuards = false` | nuit d'environ 15 s ; cinématique annulée (C5) ; objet du tuto perdu (T1) ; seul banc cassé (M2) |
| Discrétion des magasins | `StoreStealth`, `StoreNoLateEntry` | casseur « greedy » (n° 9), magasin bloqué (B2), tuto refoulé (T5) |
| PvP libre | `BatFreePvP = true` | joueur en tuto indéfendable (n° 7) |
| Capture en ragdoll | `GuardCatchRagdoll = true` | figé après batte puis capture (n° 8) |
| Admin en ligne | `AdminWorldEventsOnline = true` | camion et fourgon ensemble ou de nuit (EV2) ; Night et Day refusés (EV1) ; LuckRush et PotionRain permis (C4) |
| Journal admin | `AdminProdSafety = true` | vidable par un non-admin (X1) ; `/feature` non journalisé (K4) |
| Bot absent | `BotShop = false` | quête StealPlayer parfois inachevable (E12) ; code mort du tuto (T8) |
| Renaissance coupée | `Rebirth = false` | badge Reborn inatteignable (E13) |
| Calendrier | `DailyJ2J7 = true` (et `PlaytimeFixedItem` s'il est allumé) | nourrit la zone des cadeaux (n° 1) |
| Page Roblox | icônes par défaut ; Open Now 8 et 15 min en vente | A12, A13, A14 |
| ConfigService | clés `Feature_*` non versionnées | catalogue ou économie différents entre serveurs (K6) |
| Place PROD | `RBX_ANIMSAVES`, `Previews`, `Greybox` publiés ; streaming 512/64 Opportunistic | F6, F1 |
| Commentaires | 115 « Éteint en PROD » faux | K3 |

Version publiée : la place PROD ouverte dans Studio a les mêmes modules que `main` (achats-roblox). Il n'est pas prouvé que ce soit la version publiée. Le secteur config supposait une PROD plus ancienne ; le relevé Open Cloud (VIP et ×N Cash en vente depuis le 12/12 à 21 h 38 UTC) va dans le sens de `main`.

---

## 8. Compétences et agents réellement utilisés

Chaque secteur était un agent à contexte neuf (17 rapports), plus deux enquêtes (portail de nuit, fourgon) et cette consolidation. D'après chaque rapport :

| Secteur | Skills et outils réellement utilisés | Ce qui a mené à une vraie découverte |
| --- | --- | --- |
| sauvegardes | debugging, bancs (3), pr-test-analyzer à la main | debugging a classé les causes de L-770 sans en trouver une nouvelle ; méthode des couvertures : trou « External » |
| économie | bancs (6), pr-test-analyzer à la main | lecture et repro du vrai service : record gonflé ; pr-test-analyzer : API morte testée par l804 et l807 |
| achats (code) | bancs (32) | lecture : double don latent, PolicyService ; bancs : 3 attentes périmées |
| achats (Roblox) | Open Cloud en lecture, MCP Studio en lecture (place PROD) | icônes par défaut ; place PROD identique à `main` |
| récompenses | bancs (9), debugging (repro, puis correctif d'essai sur une copie), pr-test-analyzer | **P1 zone des cadeaux** (repro) |
| tapis | debugging, bancs (4), pr-test-analyzer | **P1 bulle payante** (repro) ; relance ×100 |
| vigiles | debugging, bancs (12), interrupteurs-publication (lecture), Ponytail (fiche), pr-test-analyzer | batte puis capture (repro sur les vrais services) |
| braquages | debugging, bancs (41), pr-test-analyzer | casseur « greedy » (repro) ; découverte de l'effet de `coupe.sh` |
| colis | debugging, bancs (13), pr-test-analyzer, page Roblox lue directement (MCP Studio refusé) | Secrets du camion (Monte-Carlo) ; règle des chances (page Roblox) ; vue des chances fausse |
| PvP | bancs (7), security-and-hardening (STRIDE) | lecture et repro : tuto indéfendable ; STRIDE n'a rien trouvé |
| inventaire | bancs (`planifier` seulement ; lancements interrompus) | lecture seule : arme de l'Index |
| tuto | interrupteurs-publication, bancs (10), debugging, pr-test-analyzer | R1 à R5 (repro sur le harnais du tuto) |
| événements | debugging, bancs (17), pr-test-analyzer | a27 joué sans `coupe.sh` : trou de couverture M1 ; effet de bord de `f3db0ddf` |
| interfaces | fiche `roblox-ui`, `rbx-device-simulator-lua`, `get_best_practices`, bancs (1) | mesures des boutons ; MinSize annulée par l'AspectRatio ; `PreferredInput` |
| perf | performance-optimization, `rbx-scene-analysis` et `rbx-perf-profiling` (lus, inutilisables sans Play), bancs (2) | comptages Studio (gabarits 42 %) ; aucun coût mesuré |
| config | interrupteurs-publication (`xdev-sans-prod.sh`, `profil-lancement.pl`), bancs (3), `orphelins.sh` | 25 fonctions DEV seules, sortiecand rouge |
| sécurité | `get_best_practices`, bancs (5) | lecture : journal admin vidable ; rien d'exploitable dans les remotes |
| consolidation | lecture du code, 5 repros relancées, page Roblox des objets payants au hasard | deux affirmations corrigées : nuit de 15 s en PROD (tuto) ; fin du tuto au premier vol (PvP) |

Environ 165 lancements de bancs ciblés au total.

**Ce qui a vraiment payé :**
- la méthode `debugging` (repro sur le vrai service avant de conclure) : elle est derrière les 2 P1 reproduits et 10 des 12 bugs reproduits ;
- `bancs`, surtout quand un banc a été joué **sans** `coupe.sh` ;
- la question pr-test-analyzer « quelle régression passerait au vert ? » : elle a révélé la plupart des trous de couverture ;
- `interrupteurs-publication` (25 écarts) ;
- `rbx-device-simulator-lua` et `roblox-ui` (mesures au téléphone).

**Ce qui n'a rien apporté ici :**
- `security-and-hardening` : grille web, rien trouvé ;
- `performance-optimization` : méthode seulement, aucun coût mesurable sans Play ;
- `rbx-scene-analysis` et `rbx-perf-profiling` : ils exigent un Play.

---

## 9. Ce qui aurait probablement échappé à notre méthode d'avant (bancs seuls)

Tous les points ci-dessous avaient leurs bancs **verts**. Ils sont sortis en cherchant des scénarios hors du parcours et des transitions entre systèmes :
- **Interruptions** : bulle payante et saut du tapis (n° 2) ; nuit pendant une ouverture ou pendant le tuto (C5, T1).
- **Deux systèmes sur le même état** : batte et capture sur `PlatformStand` (n° 8) ; tuto et défense de boutique (n° 7).
- **Un système qui en nourrit un autre** : les cadeaux font monter la zone des cadeaux (n° 1).
- **Fenêtres de temps** : attribut en retard d'une seconde sur le facteur (n° 5) ; deux camions qui se chevauchent (EV3).
- **Deux joueurs** : casseur et occupant (n° 9, B2, T5) ; voleur en tuto (n° 7).
- **Une exception d'une vague oubliée par une vague suivante** : Secrets `AllZones` (n° 6) ; LuckRush (C4).
- **Ce que la PROD a et pas les bancs** : `coupe.sh` (M1) ; `f3db0ddf` contredit par a27 ; nuit de 15 s.
- **Règles extérieures au code** : page Roblox des chances (n° 3) ; règle durable du 02/12 (n° 1).
- **Mesures hors du faux Roblox** : boutons au téléphone, MinSize annulée par l'AspectRatio (U1 à U3) ; gabarits répliqués (F2).

---

## 10. Corrections déjà prêtes sur des branches (hors décompte)

| Correction | Branche, commit | État |
| --- | --- | --- |
| Portail de nuit vu ouvert chez un joueur | `worktree-agent-ae940b8f01092b18c`, `c0ddfc9d` (`NightWallClientSync`, banc murnuit) | cause confirmée (pièces arrivées par streaming pendant le `PivotTo` relatif). Inscrire murnuit au lanceur et régénérer `LaunchProfile` à la fusion. Les rideaux (`ShutterClientMotion`) ont le même mécanisme, non mesuré |
| Fourgon annoncé mais absent | `worktree-agent-ae59a2df45a2fc2ab`, `79187980` (`ArmoredVanSpawnFix`, banc fourgonannonce) | environ un départ sur deux était annoncé sans partir à l'heure. Question ouverte : « waits for daylight » s'affiche de jour |
| Caisse exclusive | `worktree-agent-a49df4712c3d32620`, `81dcd198` (banc robuxcrate) | avant de l'allumer : icônes Odd_1 à 6, questionnaire de maturité, T-255 |
| Sleeping Guards | `worktree-agent-a0b688ebb3420a22b` | banc hors dépôt `boostready` à mettre à jour |

---

## 11. Limites de l'audit

- **Aucun Play** : ni ressenti, ni réseau réel, ni réplication de `PlatformStand`, ni fps, ni mémoire. Les P2 « probables » et tous les coûts de perf restent à jouer.
- **Faux Roblox** : les repros tournent sur les harnais des bancs, sans physique ni réseau. Les repros des vigiles, des braquages et du tuto n'ont pas été relancées ici, seulement relues.
- **Studio en lecture** seulement pour 4 secteurs (achats-roblox, interfaces, perf, fourgon). Tailles des écrans éteints estimées à ±15 %. Les clés ConfigService de la PROD n'ont pas été lues. Il n'est pas prouvé que la place ouverte dans Studio soit la version publiée.
- **Lecture partielle** des gros fichiers : `GuardService` (8 247 lignes), `StoreHeistService`, les gros contrôleurs clients. Une boucle chère à plus d'un appel d'un `Heartbeat` a pu échapper.
- **Inventaire** : aucun banc n'a tourné ; ses absences de couverture sont à confirmer.
- **Priorités** : P1 et P2 suivent les définitions du brief. Trois P1 ont été déclassés, sur une preuve écrite (§ 1). Aucune découverte n'a été réfutée en entier ; deux affirmations ont été corrigées (durée de la nuit, impunité du tuto).
- **Fréquences** (nuit, Secrets par camion, fenêtre du record) : calculées depuis la Config, pas mesurées en jeu.
