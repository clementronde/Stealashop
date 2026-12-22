# Lot perf-client, téléphone (22/12) — base fa2a3c9f

**Statut** : Codé · Vérifié auto. Rien poussé, aucun Play, rien écrit dans Studio (mesures en lecture seule sur le DEV en Edit).

## En tête

- **Ce que le joueur verra** : rien de changé pour l'optimisation. Deux changements voulus, demandés en route par le chef :
  - traverser la zone du noob un objet porté ou pendant le tuto n'ouvre plus la fenêtre d'invitation de Roblox (`HubInviteGuard`) ;
  - ×2 hors ligne : CLAIM attend le reçu même si la fenêtre d'achat est restée ouverte longtemps (`OfflineDoubleFix`, DEV seul).
- **Ce que ça vaut** : des petits coûts. **Aucun gain d'images par seconde n'est mesuré**, et rien ne prouve que le lag ressenti vient de là. Les deux gains nets : moins de blocage au démarrage, et l'inventaire qui n'est plus relu plusieurs fois par seconde un objet en main.
- **V0** : `LUCK_MARGIN = 60` studs (`ExclusiveShowcaseController`) ; `BUY_OPEN_MAX = 180` s (`OfflineController`), au lieu de 60 s quand `OfflineDoubleFix` est allumé. Aucune autre valeur changée.
- **À poser par le chef** :
  1. `python tools/ironix/bancs/perfclient2212-banc/poser-autres.py` à la racine : corrections dans 7 fichiers d'autres lots (tableau plus bas). N'écrit rien si un des textes attendus a changé depuis.
  2. Lanceur des bancs, fin de `BANCS=(` : `"perfclient2212:$REPO/tools/ironix/bancs/perfclient2212-banc/run.sh:$REPO"`
  3. Réserve, section E, ligne « Performances et réseau », liste des interrupteurs allumés : ajouter `ClientScanQuery`, `ClientRepeatLite`.
- **Ce qui manque chez Clément** : rien pour ce lot. Ses avis attendus sont dans « Réglages par appareil ».
- **Risque pour le joueur** : faible. Le pire cas : un trail, l'étiquette du hub ou la caisse exclusive pas trouvés au démarrage si `QueryDescendants` répondait autrement en jeu qu'en Edit. Retour arrière : `ClientScanQuery` à false. Si la méthode manque ou lève une erreur, l'ancien parcours reprend seul.
- **Seul un humain peut juger** : la fluidité sur un vrai téléphone ; et, avant la PROD, un achat réel du ×2 avec la fenêtre laissée ouverte plus de 60 s (C2).

## Fait dans mes fichiers

| Interrupteur | Où | Correction | Avant → après |
| --- | --- | --- | --- |
| `ClientScanQuery` true / true | `HubController:339`, `ExclusiveShowcaseController:659`, `CosmeticController:739, 763, 865` | recherche dans toute la map faite par le moteur (`QueryDescendants`) au lieu d'une lecture en Luau ; l'appelant refait son test | DEV en Edit, 45 380 instances : par nom 32,6 → 5,0 ms ; émetteurs 20,8 → 4,2 ms ; VISUAL EFFECTS sur OFF 66 → 17 ms |
| `ClientRepeatLite` true / true | `DisplayController:904` | antivol de l'objet en main : inventaire relu seulement si son texte ou l'objet change | 231 → 6 décodages en 60 s ; un décodage de 30 objets = 170 µs dans Studio |
| `ClientRepeatLite` | `ExclusiveShowcaseController:544` | chances de la caisse du hub plus recalculées quand elle est trop loin pour être lue ; refaites dans l'image où la caméra revient | 454 → 115 calculs en 95 s |
| `ClientRepeatLite` | `CosmeticController:419` | trail à l'arrêt : le porteur est cherché une fois par pièce, pas par effet | 11 625 → 738 recherches de Humanoid en 20 s, 6 joueurs |
| `HubInviteGuard` true / true | `HubController:104` | audit des écrans, B1 | voir ci-dessous |
| `OfflineDoubleFix` false / true | `OfflineController` | audit argent, A5 | voir ci-dessous |

`ClientRepeatLite` est aussi dans `Config/LiveFeatures.Hot` (essai à chaud) ; `ClientScanQuery` agit surtout au démarrage, donc pas à chaud.

**Audit B1, confirmé** : ni `HubController` (`onEnter`) ni `InviteController.invite` ne regardaient `Carrying` ou `TutorialStep`. Maintenant rien ne s'ouvre si un objet est porté ou si `TutorialStep > 0`. L'entrée est comptée : il faut ressortir et revenir, rien ne surgit quand on lâche l'objet dans la zone. Le bouton d'invitation du HUD ne change pas. Je n'ai pas vérifié si la zone est vraiment sur un trajet de fuite.

**Audit A5, confirmé et reproduit au banc avant de corriger** : achat signalé à 70 s, CLAIM à 71 s, `ClaimOffline` partait. Maintenant :
- CLAIM et ×2 attendent la fin signalée de l'achat, 180 s au plus, puis le reçu, 15 s au plus (inchangé) ;
- un achat réussi signalé même après 180 s bloque aussi CLAIM le temps du reçu ;
- achat annulé (5 s ou 70 s) : CLAIM repart tout de suite ; fin jamais signalée : CLAIM refusé à 179 s, accepté à 181 s ;
- **trou restant** : CLAIM touché après 180 s, fenêtre toujours ouverte, puis achat validé. Le ×2 passe alors à une absence suivante, comme avant. Le fermer vraiment demande une réservation côté serveur ;
- pendant l'attente, CLAIM ne répond pas et ne dit rien, comme avant (60 s au plus alors, 180 s maintenant si Roblox ne signale jamais la fin).

## Vérifications

- **Banc `perfclient2212`** : 102 vérifications, 0 échec (passe allumée 45, passe coupée 43, mutants et contrôle des interrupteurs 14). Vrais contrôleurs, `PerfLite`, `InventoryState`, `HubZone`, `Config/Hub`, `Config/Offline` sur un faux Roblox qui compte les appels.
  - Même scénario allumé puis coupé : présentoirs proposés et état de chaque effet identiques à **chaque image**.
  - Caisse : textes identiques, sauf 14 images au plus où la version allumée est à jour **plus tôt** ; jamais une chance périmée à l'écran.
  - Passe coupée : exactement les mêmes compteurs et les mêmes gestes qu'avant.
  - 13 mutants, tous attrapés. Attendus écrits à la main pour les présentoirs, l'état final de la caisse, l'invitation et les 10 scénarios du ×2.
- **Parité `QueryDescendants` / parcours, sur le vrai DEV** : 0 manquant, 0 en trop pour l'étiquette, la caisse, les émetteurs et les 4 classes d'effets. `Trail` : aucun dans la map en Edit (0 et 0), donc jamais éprouvé sur un vrai trail.
- **Typecheck** : 28 / 1, « require inconnus : 0 », aucune différence entre la base et le lot, ni avec `poser-autres.py` appliqué.
- **Bancs voisins** : 16 lancés sur le commit `551804b3`, 14 SUCCÈS (dont `offlinex2`, `caisse5`, `caisseraccords`, `mobileperf`, `reseau2112`, `coteobjet`, `vitrine1712`, `clicpose`). Deux rouges, **déjà rouges sur la base** avec les mêmes échecs, rejoués pour le vérifier :
  - `a129` (« CashRegister = 0 au départ ») : il s'arrête à cet endroit, donc sa partie halos et invites **ne couvre plus rien**, avant comme après ce lot ;
  - `a266` (quêtes et roue) : sans lien avec ces fichiers.
  - Pas lancés : les bancs `preuves1-*`, `perf2`, `perf3`, `a181`, `a283`, `a401`, `a661`, `b2-animsjoueur`. Les corrections de `poser-autres.py` n'ont pas été passées aux bancs voisins : à faire après la pose.

## Relevé du travail répété

Coûts sur PC. Les chiffres du tableau ci-dessus sont mesurés ; le reste est une **estimation à la lecture**. Un téléphone est 3 à 4 fois plus lent (hypothèse de `perf-telephone.md`).

### Démarrage (blocage unique)

| Quoi | Coût | État |
| --- | --- | --- |
| Parcours de toute la map (`Workspace:GetDescendants`) : Hub, Exclusive, Cosmetic (3, dont 2 sur réglage), Ambience, Outline, PromptDynamic, ShelfBox | 20 à 66 ms chacun sur la map entière ; moins en jeu, où la map arrive en streaming | mes 5 faits ; les 4 autres dans le script |

### Écran inactif

| Rang | Quoi | Fréquence | Coût | État |
| --- | --- | --- | --- | --- |
| 1 | `RailAlertController` : `inventoryPending` relit tout l'inventaire | 2 fois/s, **plus une fois à l'image après chaque changement d'attribut du joueur** (vitesse, argent…) | 170 µs par lecture : 0,3 ms/s au repos, 10 ms/s au pire (60 images/s) | script |
| 2 | `CameraWallController` : filtre recopié puis `Spherecast` | chaque image, 1 à 4 rayons | sans doute le plus cher par image ; le rayon reste nécessaire | script (filtre seul) |
| 3 | Chances de la caisse du hub, partout dans la map | 5 fois/s | non mesuré dans Studio | fait |
| 4 | `DisplayController` : invites, un objet en main | environ 4 fois/s | 0,7 ms/s | fait |
| 5 | Porteur de chaque effet de trail | plusieurs fois/s | proportionnel aux trails | fait |
| 6 | `GearController:139` : `Text` et couleur écrits sans comparer | 4 fois/s | négligeable, fonction coupée partout | rien |
| 7 | `CodeController:86` : `Visible` et `Text` sans comparer | 1 fois/s | négligeable | rien |

### Fuite (portage, poursuite)

| Quoi | Fréquence | Remarque |
| --- | --- | --- |
| 7 écoutes `Workspace.DescendantAdded` (Ambience, Cosmetic, Exclusive, Hub, Outline, PromptDynamic, ShelfBox) | 7 appels Luau **par instance** qui arrive en streaming | le coût qui grandit avec la vitesse. Piste : un répartiteur commun, ou des tags posés par Clément. À décider après mesure |
| `GuardLightConeController` : rayons par vigile proche | cadence de sa Config, placement à chaque image | déjà borné par la distance ; la nuit surtout |
| `CarryZoomController` : `GetExtentsSize` de l'objet porté | 5 fois/s | plus cher pour un géant ; mémoriser par modèle et par échelle |
| `NpcGlassController`, `ShopGlassExitController` | 10 fois/s par magasin ou parcelle | nécessaire pour traverser sans accroc |
| `ChaseController` : `stepCalm`, `update` | chaque image | quelques µs, laissé |

### Ouverture d'un colis

- Ce qui tourne à chaque image est de l'animation (`RevealController`, `CinemaV29Scene`, `FilmEaseWalls`, `HideShelves`, `RarityVeil`) : **à ne pas espacer**.
- Créations et copies (`Instance.new`, `Clone`) : à la mise en place, pas à chaque image. Un accroc à l'ouverture viendrait plutôt de là, à confirmer au MicroProfiler. Je n'ai pas vérifié ligne par ligne que chaque boucle se débranche à chaque sortie.

### Regardé et laissé tel quel, gain trop petit

`HudController` (`DamageIcon` : 7 µs pour une recherche dans le HUD, seulement au changement), `ChaseController.applyScreen` (1 µs, 5 fois/s), `HubController.considerGift` (113 descendants), plaques d'encaissement (2 µs), `OfflineController.check` (2 fois/s). Un correctif y ajouterait du code sans effet sensible.

## Corrections dans les fichiers des autres lots

Script `poser-autres.py` (texte exact à l'intérieur), mêmes interrupteurs que les miens :

| Fichier | Correction | Vérifié |
| --- | --- | --- |
| `Shared/PerfLite` | nouvelle fonction `PerfLite.Scan(selector)` | typecheck |
| `AmbienceController`, `PromptDynamicController`, `ShelfBoxController` | parcours de démarrage par `Scan` (`Sound`, `ProximityPrompt`, `Highlight`) | typecheck |
| `OutlineController` | pareil, `Model, Highlight, #Window, #PlotDoor` | typecheck ; DEV : 1 727 attendus, 0 manquant, 12 doublons sans effet (`register` ignore un élément déjà connu) |
| `RailAlertController` | inventaire relu seulement quand son texte change | 20 000 tirages comparés à l'ancienne fonction : 0 écart, 20 000 → 6 106 décodages |
| `CameraWallController` | filtre du premier rayon écrit seulement quand le personnage change | typecheck ; **pas de banc**, à relire avant de poser |

## Réglages par appareil : propositions, avis de Clément

Rien n'est codé : tout se voit.

1. **Ombres du petit décor** : `CastShadow` coupé sur les petites pièces (10 435 sur 38 133 d'après `perf-1812.md`). Sans doute le plus gros gain au téléphone.
2. **Particules** : sur appareil faible (`ShatterController.IsLowEnd` existe), moitié moins de débit pour les auras et halos des autres joueurs.
3. **Distance** : `MaxDistance` sur les 26 `SurfaceGui` qui n'en ont pas (`perf-1812.md:21`) ; halos exposés coupés plus près sur appareil faible.

## À mesurer sur un vrai téléphone, 2 minutes

Dans le DEV publié, avec un compte admin qui a une vingtaine d'objets.

1. Console développeur (menu Roblox, Réglages), onglet **ScriptProfiler**, enregistrer.
2. 30 s immobile dans sa boutique, un objet en main. Arrêter, noter le temps de `DisplayController` et de `RailAlertController`.
3. `/feature ClientRepeatLite off` **et** `/feature ClientRepeatLiteDev off` (dans le DEV, un seul des deux ne coupe rien) ; refaire 30 s, comparer ; puis `reset` sur les deux.
4. Une course magasin → boutique avec les statistiques de performance affichées : noter le plus bas nombre d'images par seconde.
5. Démarrage, facultatif : deux connexions, `Feature_ClientScanQuery` et `Feature_ClientScanQueryDev` à true puis à false dans les Configs du DEV (nouveau serveur à chaque fois).
