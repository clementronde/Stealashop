# Lot perf-serveur : les vigiles décident pareil avec moins de travail serveur (22/12)

Base fa2a3c9f. Statut : Codé, Vérifié auto (faux Roblox). Rien poussé, aucune écriture dans Studio, aucun Play.

## En tête

- **Ce que le joueur verra : rien de différent.** Mêmes places, mêmes vitesses, mêmes captures, image par image, dans les scénarios joués.
- **Honnêteté : ce lot n'explique pas le « bug réseau » de Cantin.** Le serveur était déjà mesuré sain le 29/11 (0,27 à 0,34 ms par image au repos, 2,2 à 3 Ko/s par joueur, `docs/claude/notes/2026-11-29_audit-perf-phase2.md:61-68`). Ce lot retire surtout des rayons ; il ne réduit presque pas les données envoyées. Le gain en ms n'est pas mesuré : le banc compte des requêtes, pas du temps.
- **V0** (constantes de `src/server/Services/Guard/Nav.luau:77-79`, `Config/Guards` n'étant pas à moi) : `FAR_NEAR` 300 studs, `FAR_RECHECK` 0,5 s, `FAR_DRIFT` 0,05 stud. Aucune valeur existante ne change.
- **Lignes à poser par le chef** : dans `run-all-bancs.finale.sh`, `"perfserveur:$REPO/tools/ironix/bancs/perfserveur-banc/run.sh:$REPO"`. Pour couper en PROD sans republier : `GuardRayThrift`, `GuardFarSweep`, `GuardGaitThrift` en fin de `LiveFeatures.Hot` (pas ajoutés).
- **Clément** : rien à fournir.
- **Risque** : un passage droit bouché pendant que personne n'est à moins de 300 studs est vu jusqu'à 0,5 s plus tard, hors de vue. Trois interrupteurs, à couper séparément.
- **Seul un humain peut juger** : rien d'obligatoire, aucune fiche T-. Pour chiffrer en ms, il faut une capture MicroProfiler du serveur DEV avant et après.

## 1. Le travail par seconde

Calculs tirés du code (cadences : 10 pas/s en ronde, 20 pas/s en poursuite) ; « mesuré » = compteurs du banc.

| Poste | Avant | Après |
| --- | --- | --- |
| Vérifier si le corps passe (`Nav.Clear`) | 10 rayons + 1 boîte | pareil, une seule fois par pas pour le même but |
| Un point visé derrière un obstacle | 17 requêtes | 11 (−35 %) |
| Poursuivant caché, pire cas (7 points + le but par pas, 20 pas/s) | environ 2 600/s | environ 1 760/s |
| Ronde en ligne droite, par vigile, loin de tous | 110/s | 22/s |
| Liste d'exclusions des rayons | réécrite à chaque image (2 × 60/s) | quand elle change (3 fois en 7 733 images, mesuré) |
| Contrôle « voit-il un joueur ? » | 10 Hz × vigile éclairé × joueur | inchangé : c'est une décision |
| Chemins (`ComputeAsync`) | 0 à 0,7/s (mesuré, 1 ou 2 vigiles) | inchangé, aucun calcul inutile trouvé |

- **Passants (6) et témoins (12)** : une boucle à 10 Hz, déjà ralentie ou figée loin des joueurs (`NpcFarPace`, `NpcFarFreeze`). Walk y est redemandée toutes les 2 s (`PasserbyService.luau:371`, `WitnessService.luau:648`), soit environ 9/s en tout au plus (18 PNJ / 2 s) : laissé.
- **Pour l'agent des passants (L-1008)** : `PasserbyService` et `Config/Passerby` lui reviennent, je n'y ai rien changé et rien mesuré au banc. Une seule idée : ne redemander Walk que si elle ne joue pas ou si sa vitesse change (le test de `GuardService._GaitSame`). Gain au plus 3/s pour 6 passants : négligeable, à faire seulement s'il passe déjà par là.
- **Vigiles de rue, de nuit** : même code que les vigiles de magasin, donc mêmes gains.
- **Répliqué** : positions des PNJ (physique, le gros du volume), WalkSpeed en poursuite (écrite si elle bouge de plus de 0,05), attributs déjà écrits au changement seulement. Aucun attribut réécrit pour rien trouvé.

## 2. Les trois correctifs

| Interrupteur (X et XDev = true) | Ce qu'il fait |
| --- | --- |
| `GuardRayThrift` | Jamais deux fois le même rayon dans un pas ; liste d'exclusions posée quand elle change |
| `GuardFarSweep` | Ronde sans joueur à moins de 300 studs : passage libre revérifié 2 fois/s au lieu de 10. Autre but ou écart de la ligne : tout de suite. Passage bouché : jamais retenu |
| `GuardGaitThrift` | Marche ou course déjà jouée à la bonne vitesse : rien n'est renvoyé |

Mesuré par le banc (rayons + boîtes par seconde, tous vigiles du scénario) :

| Scénario | Images / décisions / captures | Rayons + boîtes par s | Vitesses d'animation envoyées par s |
| --- | --- | --- | --- |
| Ronde et vol, tout le scénario | 7746 / 1664 / 0 | 117 → 77 (−34 %) | 1,7 → 0,1 |
| dont ronde, joueur à plus de 300 studs |  | 112 → 42 (−62 %) | 0,0 → 0,0 |
| dont ronde, joueur à 200 studs |  | 97 → 76 (−22 %) | 0,0 → 0,0 |
| dont retour après un vol |  | 108 → 107 (−1 %) | 6,6 → 0,0 |
| Poursuite, parcours d'obstacles | 1157 / 119 / 0 | 107 → 94 (−12 %) | 1,0 → 1,0 |
| Poursuite derrière une étagère | 1262 / 138 / 1 | 64 → 53 (−17 %) | 1,3 → 0,8 |
| Poursuite, rideau | 3203 / 424 / 2 | 33 → 29 (−12 %) | 0,6 → 0,2 |
| Course après un vol vu | 825 / 175 / 1 | 103 → 82 (−20 %) | 1,0 → 0,0 |
| Recherche du voleur | 956 / 198 / 0 | 106 → 86 (−19 %) | 0,4 → 0,3 |
| Retour à la ronde | 757 / 162 / 1 | 101 → 77 (−24 %) | 1,2 → 0,0 |
| Voleur derrière une étagère | 764 / 166 / 0 | 98 → 74 (−24 %) | 0,0 → 0,0 |
| Voleur qui sort | 723 / 160 / 0 | 112 → 87 (−22 %) | 0,1 → 0,1 |
| Poursuite de près, avec retard réseau | 4716 / 2341 / 4 | 395 → 388 (−2 %) | 22,3 → 1,1 |

Dans ces scénarios il y a un ou deux vigiles, pas les 12 magasins du jeu : les pourcentages valent, pas les totaux. Que Roblox réplique ou non une vitesse d'animation identique n'est pas prouvé : le gain réseau de `GuardGaitThrift` est donc « au mieux ».

## 3. Preuves

- **Banc neuf `perfserveur`** (`tools/ironix/bancs/perfserveur-banc/`). Le vrai code joue 10 scénarios trois fois : base fa2a3c9f, interrupteurs coupés, interrupteurs allumés. À chaque image il compare place, direction, WalkSpeed, saut, attributs, animations et leur vitesse, plus chaque ordre de déplacement et chaque chemin demandé. **Coupé = base et allumé = base dans les 10.** Plus 36 vérifications sur `Guard/Nav` seul, 0 échec.
- **Six mutants, tous rouges.** Celui de la vitesse d'animation ne l'était pas d'abord : le scénario choisi ne changeait jamais de pas. Il est maintenant joué sur un parcours où le pas change.
- **Types** : 28 / 1, comme la base.
- **18 bancs voisins** (vigile, poursuite, vol) : 11 verts (vigiles2212, sleepguards, captureretard, vigileretour, npcfige, rondefluide, a68, a249, a277, a416, bugs1012). Les 7 autres sont déjà rouges sur la base, comparés ligne d'échec par ligne d'échec :

| Banc | Échecs sur la base | Échecs avec ce lot |
| --- | --- | --- |
| nav | 1 | 1, le même |
| l602 | 17 | 17, les mêmes |
| l616 | 30 | 30, les mêmes |
| vigile0812 | 39 | 39, les mêmes |
| a443 | 14 | 14, les mêmes |
| close | 23 | 23, les mêmes |
| intercept (2 passes) | 25 | 25, les mêmes |

  `close` (sur la base) et `intercept` (des deux côtés) dépassaient d'abord le délai de 600 s, machine chargée : rejoués en entier avec `F104_DELAI=2400`. Les échecs répétés `0 Chase.V3 : HoldDistance 24…` de `a443`, `close` et `intercept` sont un attendu resté à 24 studs, alors que la map courte pose 13 (L-873, `Config/Chase.luau:329-332`) : bancs à mettre à jour, hors de ce lot.

- **Limites** : faux Roblox, donc ni vraie physique ni vrai réseau. Le magasin du banc est en zone 1 sans lampe : `GuardZoneLight` y est coupé dans les copies des trois passes. Lampe et angles morts ne sont pas touchés par ce lot. Le banc par défaut (`run.sh` sans argument) joue 3 scénarios, les 36 vérifications et les mutants ; `run.sh <dépôt> tout` les joue tous (13 min).

## 4. Chemins dormants et doublons de `GuardService` (liste, rien retiré)

Numéros de ligne après ce lot. « Dormant » = inatteignable avec les réglages actuels ; le code reste le repli si l'on coupe l'interrupteur.

| Chemin | Preuve |
| --- | --- |
| « Retour doux » : `springReturn` (2650), `springSpeed` (2742), branche de `distanceRuleStep` (3192), de `startChase` (3311) | Réservé aux vigiles de magasin, que `_V3Kind` (2423) envoie dans la loi V3 : `Chase.V3.Apply` tout à true (`Config/Chase.luau:409-412`), `ChaseV3` true/true (`Features.luau:49-51`). Seule exception vue : un voleur avec Humanoid mais sans HumanoidRootPart au départ de la poursuite |
| `holdRecall` (2774) | Appelé seulement hors camion (3237-3238), donc même raison |
| Phases Rush et Hold | Ne servent plus qu'au conducteur du camion |
| Rondes de nuit par routes (4874, 4885, 4962-4992, 5061, 6174, 6269-6276) | `NightRoutes` false/false (`Features.luau:2196-2198`) |
| Replis sans `GuardNavV2` : `clearLine` en 4844, 5058, 7511, 7813 | `GuardNavV2` true/true (`Features.luau:1743-1745`) |
| `alert.Step` (7252) ; `_Readable.Control` (7242) | `StoreStealth` et `GuardSignsV2` true/true (`Features.luau:1649`, `198`) |
| `GetLinkedGuard` (6752), `OnGuardGone` (6784), `IsNightChased` (6802) | Aucun appel dans `src`, seulement des commentaires et des bancs : les retirer casse des bancs |

Doublons de règles :
- `walkHome` (5242) refait sa propre boucle de points de passage à côté de `followPath` (1813) : deux endroits à corriger pour un bug de chemin.
- `farthestReachable` et `Nav.Reach` tiraient les mêmes rayons : réglé ici.
- La capture se décide dans plusieurs règles de `chaseStep` (4493) : vue, coincé, croisement, `StopCatch`, `Close`. Aucune n'est morte ; à revoir seulement dans une vraie revue de complexité.
- Aucune variable locale de premier niveau inutile trouvée.

## 5. À décider par Cantin (pas codé)

**Figer les vigiles de ronde loin de tout joueur**, comme les passants. C'est le seul levier de ce lot qui réduirait les données envoyées. Mais leur ronde serait décalée, et la note du 22/12 dans `Features` dit « Jamais vigiles, police ni camion ». Recommandation : ne pas le faire sans mesure réseau qui le justifie.
