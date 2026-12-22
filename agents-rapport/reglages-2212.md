# Lot E, réglages (Cantin 22/12)

Base a51521b2, branche `worktree-agent-ae90c33edda0768d0`. Rien poussé, aucun Play, Studio lu seulement (Edit, place DEV).

| Tâche | Statut |
| --- | --- |
| Prix des équipements | Codé · Vérifié auto (toujours éteint : `Gear`, `GearDev`) |
| Poids porté | Codé · Vérifié auto (allumé en DEV seulement, à juger par Cantin) |
| PNJ figés au-delà de 300 studs | Codé · Vérifié auto (`NpcFarFreeze` et `…Dev` à true) |
| OTHERS' TRAILS gardé | Codé · Vérifié auto |

## 1. Équipements (toutes les valeurs : V0)
Moments mesurés avec le simulateur sim-v1 (jeu DEV, 51 parties, joueur moyen, argent en main au moins égal au prix).

| Équipement | Avant | Maintenant | Payable vers | Prix en minutes de revenu |
| --- | --- | --- | --- | --- |
| Ressorts | $10K | $50K | 11 min | 0,7 |
| Piège | $50K | $1M | 24 min | 3,5 |
| Main qui gifle | $100K | $50M | 46 min | 4 |
| Vitesse × 1,5 | $25K | $5B | 1 h 38 | 17 |
| Lasso | $1M | $500B | 3 h | 59 |
| Menottes | $5M | $50T | 7 h | 29 |
| Taser | $25M | $2Qa | 14 h | 143 |
| Invisibilité | $100M | $50Qa | après l'entrée en zone 6 (21 h) | 86, au revenu de la zone 6 |

L'ordre du moins au plus puissant est un choix V0. L'Invisibilité reste sous le MagmaHammer (90Qa) et la première renaissance (250Qa). Affichage (« $2Qa », « $50Qa ») vérifié au banc ; débit exact vérifié pour la Vitesse. 50Qa dépasse 2^53, mais ce prix est représenté exactement ; le débit à cette taille passe par la protection de `DataService.SpendCash`, que le banc ne joue pas (faux DataService).

## 2. Poids porté (V0)

| Poids | Vitesse, objet de PNJ | Vitesse, objet volé à un joueur | Saut |
| --- | --- | --- | --- |
| 5 kg et moins | × 1 | × 1 (34 studs/s) | 7,2 studs |
| 100 kg | × 0,925 | × 0,95 (32,3) | 6,7 |
| 500 kg | × 0,85 | × 0,90 (30,6) | 6,1 |
| 5 000 kg | × 0,75 | × 0,83 (28,3) | 5,4 |
| 50 000 kg et plus | × 0,70 | × 0,80 (27,2) | 5,0 |

- Objet de PNJ : plancher gardé (la base du vigile de la zone) ; au panneau de chaque zone, 50 000 kg court comme 5 kg (banc).
- Saut : le plus haut obstacle relevé entre les boutiques fait 4,6 studs (relevé en Edit sur les trajets directs), marches et bordures 2 au plus.
- Tuto : aucun effet. Antitriche : il lit la vitesse posée par le serveur, rien à changer (lu dans le code, pas joué).

Fuite d'une boutique à l'autre (calcul : distance entre portes + 40 studs dans les boutiques, ligne droite). Entre parenthèses, l'avance qu'il faut au voleur sur une victime partie du même point, à 40 studs/s, puis à 50 (Adrenaline) ; contact à 7 studs.

| Poids | Voisine (80 studs) | 166 studs | 248 studs | La plus loin (355) |
| --- | --- | --- | --- | --- |
| 5 kg | 3,5 s (0,7 / 1,3) | 6,1 s (1,1 / 2,1) | 8,5 s (1,4 / 2,9) | 11,6 s (1,9 / 3,9) |
| 100 kg | 3,7 s (0,9 / 1,5) | 6,4 s (1,4 / 2,4) | 8,9 s (1,9 / 3,3) | 12,2 s (2,5 / 4,5) |
| 500 kg | 3,9 s (1,1 / 1,7) | 6,7 s (1,8 / 2,8) | 9,4 s (2,4 / 3,8) | 12,9 s (3,2 / 5,1) |
| 5 000 kg | 4,2 s (1,4 / 2,0) | 7,3 s (2,3 / 3,3) | 10,2 s (3,2 / 4,6) | 14,0 s (4,3 / 6,2) |
| 50 000 kg | 4,4 s (1,6 / 2,2) | 7,6 s (2,6 / 3,6) | 10,6 s (3,6 / 5,0) | 14,5 s (4,8 / 6,8) |

Aucun vigile ne poursuit dans le hub (gardes du corps coupés) : seule la victime compte. Avec l'ancienne valeur (0,6), 50 000 kg demandait 9,7 s d'avance sur le plus long trajet au lieu de 4,8.

Défaut trouvé et corrigé : ressorts et charge gardaient chacun « le saut d'avant » de l'autre ; selon l'ordre de fin, le joueur gardait un saut faux. Un seul endroit s'en occupe : `StatsService.SetJumpFactor`.

## 3. PNJ figés (`Services/Npc/FarFreeze`)
- Passants et témoins en marche de balade seulement : ancrés, Humanoid arrêté, animations arrêtées, plus aucun pas de code. Vigiles, police et camion n'y passent pas.
- Réveil au pas suivant dès qu'un joueur est à 300 studs, et à l'instant pour un coup, une casse ou la nuit : même place, même but, animation reprise où elle était.
- V0 : 2 s d'attente avant de figer ; jamais à moins de 20 studs d'une vitrine (24 % du circuit : il continue et se fige plus loin).
- Économie, par calcul sur les circuits réels (18 PNJ : 12 témoins, 6 passants), hors devant des vitrines :

| Joueurs | PNJ figés |
| --- | --- |
| Tous au hub | environ 12 sur 18 |
| Un en zone 1 | 8 |
| Un en zone 3 | 9 |
| Un en zone 6 | 14 |
| Un au hub, un en zone 1, un en zone 3 | 4 |

Le temps serveur gagné n'est PAS mesuré : il demande un Play avec le MicroProfiler. L'arrêt de la physique est établi par la documentation et par la place (tout le corps est un seul assemblage avec la racine ancrée), pas par une mesure en jeu.

## 4. OTHERS' TRAILS
`SettingsOthersRemoved` et `…Dev` retirés avec leur code ; la rangée est montrée et sa valeur suivie.

## Preuves
- Bancs verts : npcfige (65, 12 mutants rouges), portes (204, 9 mutants), equipements (154, 12 mutants), reseau2112, perf3, a426, storespeed, reglages, f70c2, a269, a203.
- a590 : 14 échecs, sortie identique sur la base.
- Typecheck A/B (dossier `tc-E`, propre au lot) : 28 / 1 des deux côtés, aucune différence.

## À savoir pour la fusion
- Hors « Possède » : `Config/Settings.luau` (retrait du code de l'interrupteur) ; banc `reseau2112/run.sh` (une extraction, `farStroll` appelle maintenant `strolling`).
- `Features.luau` : la première modification est passée par un script Python au lieu de l'outil Edit demandé. Contrôlé après coup : tout en CRLF, seuls les trois blocs du lot diffèrent.
- `npcfige` est inscrit dans le lanceur commun ; son script n'existe dans le dépôt principal qu'après la fusion.
- Le dossier temporaire est commun aux lots : un script de travail du lot (`edit.py`) y a été écrasé par un autre fichier, sans effet sur `src` ; le lot est passé dans ses propres sous-dossiers.

## Reste
- Équipements : relecture profonde et test humain (achat, règle C2) avant d'allumer `Gear`.
- Réserve à mettre à jour par le chef : OTHERS' TRAILS gardé, prix des équipements, poids allumé en DEV.
- Clément : rien de neuf ; les modèles `TOOL_*` des équipements restent attendus.
- Cantin, en DEV : porter un objet léger puis un très lourd (course et saut), voler un objet lourd à un joueur et fuir, regarder si les passants repartent naturellement en arrivant de loin dans une zone.
