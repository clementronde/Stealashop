# Ce qui manque pour la sortie de la V1 (audit en lecture seule du 09/12/2026)

Pour Cantin. Base : main `75b3d3d7` (+ `Config/Zones.luau` modifié, en cours, non lu pour les décisions).
Sources lues : CLAUDE.md, section 0 de la passation (sortie fixée au **vendredi 11/12**, l. 21), sommaire de la liaison
(487 tests ouverts : 127 Cantin, 209 Clément, 147 « Ironix » ancienne colonne), `Config/Features`, `LaunchProfile`,
`LaunchMode`, `ProductIds`, `Monetization`, `Badges`, `GameEnv`, `docs/claude/plan-de-sortie.md` (07/12),
`tri-tests-2026-12-08.md`, mémoire du chef (fonctionnement, audit externe, dettes, « plus tard »), `git log -60`.
Rien n'a été modifié dans `src/`, aucun Studio, aucun banc.

Colonne « Parallèle » : **oui** = tâche de code lançable maintenant, sans Clément, sans toucher au tapis, aux bulles
(TrainingService, BubbleService, TreadmillRhythm*) ni à `Config/Zones.luau`.

---

## A. Bloquant : sans ça, pas de publication en PROD

| # | Quoi | Preuve | Qui | Parallèle |
| --- | --- | --- | --- | --- |
| A1 | **Zones 4 à 6 du couloir pas construites** : thèmes pas tous choisis (seule la zone 4 Préhistoire a des scripts), 6 `NPCStore` sur 12 dans le DEV, pas de `FortuneVaultSpawn` | L-662, L-669 (« 6 magasins sur 12 »), L-663, L-665 ; `Config/Zones.luau:133-158` encore Jewelry / Gallery / Bank | Clément, puis code (`Theme`, `City`, `StoreIds` des zones 4 à 6) | non (Clément + `Zones.luau`) |
| A2 | **Corrections bloquantes des zones 1 à 3** : zone 3, `GuardSpawn` enfermé derrière `Int_Paroi` et `ShelfSlot_06` à `_10` hors de portée ; Kiosque, `GuardSpawn` dans une gondole et allées sous 5 studs | L-671 points 1 et 2 ; `docs/claude/notes/2026-12-09_audit-nouvelles-zones.md` | Clément | non |
| A3 | **Le cœur de la V1 est éteint en PROD et n'a aucun test humain passé** : `EconomyBT` (`Features.luau:728`), `ItemsV3` (:450), `WeaponsV2` (:1072), `TutorialV3` (:1674), `StoreStealth` (:1399), `GuardAlert` (:1388), `ChaseV3` (:46), `RebirthBT` / `HeistZoneReference` / `RebirthKeepAll` (:735, :1370, :1267). La plupart de leurs tests demandent un magasin, donc attendent A1 et A2 | T-589, T-580, T-605, T-549, T-551, T-645, T-647 ouverts ; règle C2 | Cantin (tests) | non |
| A4 | **Répétition dans la configuration de sortie jamais jouée** : le DEV allume 17 fonctions « non » ; le profil `V1Candidate` existe mais la séance n'a pas eu lieu | T-615 ; plan 3.3 ; `Config/LaunchMode.luau` | Cantin | non |
| A5 | **« Rallumer sans republier » jamais prouvé sur un jeu publié**, alors que la sortie repose sur environ 127 clés `Feature_X` tapées à la main | T-350 ouvert ; plan 5.2 | Ironix (humain, Creator Hub) ou Cantin | non |
| A6 | **Commit de sortie pas écrit** : lot 1 (`RobuxShop`, `EconomyBT`, catalogue, économie) à `true` dans le fichier, décidé par Cantin ; liste des clés des lots 2 à 9 pas générée | passation l. 25 ; plan 5.2 et 5.3 | code | **oui** (préparé sur une branche, fusionné après les tests) |
| A7 | **Aucun achat Robux réel testé**, boutique éteinte partout (`Features.luau:23`) ; le banc client de la boutique (a38 « client » dans a171) bloque ou fait 0 contrôle (faux vert possible) | T-448, T-360, T-618 ; plan 6 ; passation « a171 bloque » | Cantin (achat) ; code (banc) | **oui** pour le banc |
| A8 | **Démarches de publication PROD** : compte vérifié et double authentification du propriétaire du groupe, questionnaire de maturité, page du jeu, icône et miniatures ; la fiche `publication-prod.md` date du 14 au 24/11 | L-613 (« À vérifier ») ; plan 5.3 | Clément et Cantin ; code pour remettre la fiche à jour | **oui** pour la fiche |
| A9 | **Conversion des profils PROD déjà existants** au premier chargement avec `EconomyBT` + `ItemsV3` (dans les deux sens, irréversible en pratique) : pas de preuve sur des profils synthétiques de l'ancienne version (vieux tuto, reçu déjà appliqué, `PendingGrants`). **09/12, banc `profils` (notes des bancs, `prodmode-banc/profils.sh`)** : 5 profils synthétiques (v1 vide et moyen du 06-07/11, v8 gros à 3 × 2^53 avec renaissances et 20 présentoirs, v8 acheteur avec reçus et dons à refaire, v8 tuto arrêté à l'étape 9) chargés par le jeu en mode PROD, lot 1 allumé (profil `V1Candidate`) puis éteint : aucun objet perdu ni dupliqué, ItemId, argent et Speed selon les règles écrites, reçus et gamepasses gardés, reçu rejoué jamais redonné, JSON valide, rechargés identiques (vert, 5 mutations tuées). **Reste rouge : le retour** (lot 1 rééteint après la sortie) : `Economy = 2` ne dit pas si la table 2 était celle de `WeightIncomeV2` (`Config/Economy.luau:466-468`), l'argent revient faux (+4 à +8 %, ×5 au-delà de la dernière arme) | plan 3.1 (`DataService.luau:699`, `:812`) ; audit externe « Sauvegardes » ; L-613 (testeurs bêta sur la PROD) | code | **oui** |
| A10 | **Ventes Robux à mettre en place avant la V1 (vendredi, Cantin 09/12 : « il faut absolument que ce soit fait »)** : (1) bouton Robux des armes et des trails (L-440) : code en cours (`CosmeticRobuxBuy`), prix V0 à faire valider par Clément (`docs/claude/gamepasses/prix-robux-armes-trails-v0.md`), produits à créer sur le Creator Hub du groupe ; (2) offres de la boutique Robux encore sans Id (VIP, Hydraulic Gloves, Revenge, Instant Shutter, Server Luck ×2/×4/×8, caisses 1/3/10, Sleep Guards) : choisir celles de la V1, créer leurs produits au nom du groupe, poser les Ids PROD et DEV, `Ready = true` ; (3) `RobuxShop` allumé au lot 1 ; (4) prod-check vert sur les Ids | `RobuxShopController.luau:648-663`, `ProductIds.luau:90-125`, L-440, L-401 | code, Clément (prix), Cantin (Creator Hub du groupe) | oui (code) |

---

## B. Important mais contournable

| # | Quoi | Preuve | Qui | Parallèle |
| --- | --- | --- | --- | --- |
| B1 | Témoins absents des zones 2 et 3 (`WitnessCrowd` allumé en PROD) | L-669 point 2 ; `Features.luau:240` | Clément | non |
| B2 | Fortune Tower allumée en PROD mais New York en stock : l'événement ne paraît plus | `Features.luau:234` ; L-662 | Clément (place) ; Cantin (l'éteindre par clé en attendant ?) | non |
| B0 | **Revoir les funnels d'analytics juste avant la sortie V1** (Cantin, 09/12 : à faire tout à la fin, quand le jeu est figé ; audit rapide fait le 09/12 : `docs/claude/notes/2026-12-09_audit-funnels.md`) | systèmes retirés depuis la pose des funnels (banc, Force, auras, anciennes zones) | code, puis Cantin | non, à la fin |
| B3 | Aucun objet de Noël au catalogue (zone 3 garde des objets d'un ancien thème) ; zones 4 à 6 idem | L-641 ; aucune ligne Noël dans `Config/Items.luau` | Clément, puis code | non |
| B4 | `RobuxCrate` et `ServerLuck` dans le profil de sortie, mais leurs Ids sont à 0 partout | `LaunchProfile.luau:34`, `:79` ; `Monetization.luau:332-334`, `:436-438` ; `ProductIds.luau` | Cantin (créer les produits ou les laisser éteints) | non |
| B5 | ×10 des gains hors ligne : UI livrée, pas branchée (attend le prix et le produit) | L-650, T-639 | Cantin, puis code | non |
| B6 | ×3 Luck montré « Soon » (`Luck3OnHold`) : décision explicite attendue | `Monetization.luau:636-638` ; `LaunchProfile.luau:274` | Cantin | non |
| B7 | UI à habiller : `CashWarning`, `UI_ChanceDetails`, tuiles de l'arbre (L-658, L-666, L-667), « View all tiers » (L-668), loupe (L-654), lampe et cône du vigile (L-623, L-624, L-628 : sinon `GuardFlashlight` et `GuardLightCone` restent éteints) | liaison | Clément | non |
| B8 | 6 vrais sons manquants | L-651 | Clément | non |
| B9 | Vol entre joueurs : les deux profils (victime, voleur) sont sauvés séparément (duplication ou perte possible si le serveur tombe entre les deux) | passation l. 217 « Reste ouvert » ; aucun commit depuis | code | **oui** |
| B10 | Correctifs des risques codés mais pas joués : gel à la nuit (T-506), argent des plaques à l'arrêt (T-636), Server Luck gardée (T-644), vieux tuto (T-501, T-507) | liaison | Cantin | non |
| B11 | Première boucle sur téléphone et à plusieurs pas jouée | T-195, T-191 | Cantin | non |
| B12 | Fonctions ajoutées depuis le relevé des inertes du 08/12 pas vérifiées éteintes en PROD (`Trails21`, `SkillTreeV2`, `SkillTreeReadable`, `StoreSpeedCap`, `ServerLuckKeep`) | `docs/claude/fonctions-inertes-2026-12-08.md` ; `git log` 09/12 | code | **oui** |
| B13 | Achat Robux d'un testeur sur TEST après la version restaurée : jamais vérifié | plan 6 ; mémoire `fonctionnement-chef-code` | Cantin | non |
| B14 | Liste de tests ingérable (487 ouverts) : le tri du 08/12 n'est pas appliqué (dépassés, doublons T-517, T-534, T-540, T-541) | `tri-tests-2026-12-08.md` sections 1 et 2 | chef code (docs) | oui (docs) |

---

## C. Plus tard

| # | Quoi | Preuve | Qui |
| --- | --- | --- | --- |
| C1 | `GuardService.luau` à 0 locale de marge : découper en modules de `Guard/` | mémoire `code-followups` | code |
| C2 | Crochetage pendant l'ouverture (`LockpickOnOpen`, « non » au lancement) et son écran | L-637, L-621, T-612 | code, Clément |
| C3 | Lots de la roue à revoir ; Rare Box de la roue | L-640 ; mémoire `project-plus-tard` | Cantin, code |
| C4 | Passants de Noël ; 21 trails (codés derrière `Trails21Dev`) à présenter à Cantin | L-656, L-661 ; passation l. 15 | Cantin |
| C5 | Titres du classement en capitales ; rapport complet du simulateur v2 (plante en section 11) | `code-followups` | Clément, code |
| C6 | Zones 7 et suivantes, effet des armes à la frappe, jeu d'adresse de la chance | L-641 ; `project-plus-tard` | tous |
| C7 | `WeeklyNoPrivate` : testable seulement en PROD | T-361 | Cantin |
| C8 | Essai des Issues GitHub | L-556 | Clément |

---

## Tâches de code à lancer en parallèle tout de suite

1. **Commit de sortie et clés PROD (A6)** : faire écrire par `tools/ironix/profil-lancement.pl`, à partir de
   `Config/LaunchProfile`, (a) une branche non fusionnée où le lot 1 est à `true` dans `Config/Features.luau`
   (sans toucher aux lignes du tapis), (b) la liste exacte des clés `Feature_X` par lot, (c) le banc `prodmode`
   rejoué avec ce lot. Fichiers : `tools/ironix/profil-lancement.pl`, `src/shared/Config/Features.luau` (branche),
   une note `docs/claude/notes/` pour le jour J.
2. **Profils PROD de l'ancienne version (A9)** : banc de profils synthétiques chargés avec le lot 1 allumé, puis
   rechargés (idempotence), avec pr-test-analyzer. Fichiers : bancs `tools/ironix/bancs/`, lecture de
   `src/server/Services/DataService.luau` (correctif seulement si un défaut sort, derrière un interrupteur).
3. **Banc client de la boutique Robux (A7)** : réparer a38 « client » pour qu'il compte de vrais contrôles et que
   a171 finisse. Fichiers : `tools/ironix/bancs/notes/a134-banc/autres-bancs/a38/`, `…/a171-banc/`.
4. **Vol entre joueurs sauvé d'un seul tenant (B9)** : trouver où l'objet passe d'un profil à l'autre
   (`PvPService.luau` ou `CarryService.luau`, à confirmer) et fermer la fenêtre de duplication ou de perte, derrière
   un interrupteur `…Dev`, avec pr-test-analyzer. Fichiers : ces services et `DataService.luau`.
5. **Fiche de publication et fonctions inertes (A8, B12)** : remettre à jour `docs/claude/notes/publication-prod.md`
   et `tools/prod-check.luau` (attribut `LaunchProfile` de ServerScriptService, `Greybox`, `_ANCIENNES_ZONES`),
   et vérifier inertes en PROD les fonctions du 09/12. Fichiers : ces deux-là et
   `docs/claude/fonctions-inertes-2026-12-08.md`.

Les tâches 2 et 4 touchent toutes deux `DataService.luau` : un seul agent dessus à la fois.

---

## Ce qui n'a pas pu être vérifié

- La section 0 « Le jeu aujourd'hui » du doc partagé (pas ouverte) : les points ci-dessus suivent le dépôt.
- L'état réel de la PROD : version publiée, profils déjà présents, clés de Configs, produits et badges sur le
  Creator Hub, double authentification, questionnaire.
- L'avancement réel de la zone 4 Préhistoire et des zones 5 et 6 dans Studio (seulement les scripts et la liaison).
- `docs/claude/liste-lancement.md` et chaque ligne T- n'ont pas été relus en entier.
- Aucun banc lancé : l'état « vert » vient de la passation (suite 434/434 du 09/12).
- La conversion des profils existe peut-être déjà dans un banc non retrouvé : à confirmer avant la tâche 2.
