# Bancs rouges jamais jugés, liste b : vol, poursuite, vigiles, vitres (lot `rouges-b`, 23/12)

Base `a9ae3f26`. Statut : `Vérifié auto`. Rien dans `src/`, aucun Play, rien poussé, rien écrit dans le dossier des notes.

**27 bancs jugés : 27 attentes dépassées, aucun vert d'office. Aucun P0 ni P1 ; argent, achats et sauvegardes : rien.**
Deux défauts P2, tous deux derrière une fonction ou un réglage inactif, et une remarque de ressenti (plus bas).

- **Ce que le joueur verra** : rien. **V0** : aucune. **Chez Clément** : rien. **À juger par un humain** : rien.

## À poser par le chef

**Lanceur** (`run-all-bancs.finale.sh`) : le chemin de 15 entrées change, après la fusion. Sans cela, elles restent rouges.

```bash
cd "<dossier des notes>" && cp run-all-bancs.finale.sh run-all-bancs.finale.sh.avant-rougesb
for id in a112 a154 a157 a177 a290 a293 a296 a31 a319 a32 a38 chaseexit nav unevitrine vigile0812; do
  id="$id" perl -pi -e 's{^(\s*")\Q$ENV{id}\E:[^"]*"}{$1$ENV{id}:\$REPO/tools/ironix/bancs/notes/bancs-rouges-2212/$ENV{id}.sh:\$REPO"}' run-all-bancs.finale.sh
done
diff run-all-bancs.finale.sh.avant-rougesb run-all-bancs.finale.sh | grep -c '^>'   # attendu : 15
```

## Verdicts

`PROD = DEV` : Cantin 17/12, `f0cd3ef2`. Toutes les lignes : **attente dépassée**, banc corrigé (vérifications / échecs).

### Bancs du dépôt, corrigés sur place

| Banc | Ce qui criait | Décision | Aujourd'hui |
| --- | --- | --- | --- |
| volsimple, vitrepnj, vitrine1612, fidelitechase | la passe coupée comptait sur « éteint en PROD » | PROD = DEV | 148/0, 103/0, 29/0, 45/0 |
| fullguard, greedyfix | même cause | PROD = DEV | 45/0, 77/0 |
| fidelitemonde | même cause ; `PerfLite` et `SizeOffset` absents du faux Roblox | PROD = DEV ; MobilePerfLite, Cantin 18/12 ; barre sur la vitre, L-889, 13/12 | 72/0 |
| fvloot | chance ×30 d'un événement sans effet | Luck additive, Cantin 18/12, `34f1fea9` : le tirage lit `LiveEventOwnShelfLuck`, que le vrai `EventService` pose et que le banc oubliait | 57/0 |
| evdecisions | la vue des chances introuvable dans le texte | même décision ; la règle d'avant reste testée, 3 contrôles de plus sur celle d'aujourd'hui (×3 et ×2 à part, pas ×6) | 72/0 |
| l953casse | tailles d'avant | gros objets / 1,5, Cantin 21/12, `ec4c1021` | 610/0 |
| l953film | tailles d'avant ; « éteint en PROD » ; film posé même sans côté dégagé | `ec4c1021` ; PROD = DEV ; UnboxV29Everywhere, Cantin 18/12 (allumé : v29selection) | 434/0 |
| a294 | caisse exclusive allumée partout | RobuxCrate, Cantin 18/12, `ded7b422` : le banc la recoupe hors DEV | 212/0 |

### Bancs hors du dépôt, corrigés par une enveloppe

| Banc | Ce qui criait | Décision | Aujourd'hui |
| --- | --- | --- | --- |
| a112, a157, unevitrine | vitrine de zone 1 à 15 PV | 5 PV, Clément 14/12 (Zone1WindowHP5) | 31/0, 35/0, 114/0 |
| chaseexit | vigile qui voit le voleur à la prise, en zone 1 | pas de lampe en zone 1, L-941, Cantin 16/12 ; 1,5 s de répit après le film, Cantin 18/12 | 101/0 |
| vigile0812 | mêmes prises de vue ; vigile à 24 studs | L-941 ; map courte, 13 studs, L-873, Clément 13/12 | 537/0 |
| nav | vigile à 24 studs | L-873 | 152/0 |
| a293, a296 | pièges qui arrêtent tout visiteur, trappe ; `SetCarryLoad` absent du faux StatsService | voleur seulement, Cantin 22/12 (TrapsThiefOnly) ; CarryWeightPhysics, Cantin 21/12 | 144/0, 119/0 |
| a32 | ancienne alerte de vol ; objet porté cherché dans le personnage | UI-021 v4, L-898, Clément 13/12 ; CarryVisualOutside, Cantin 18/12 | 251/0 |
| a177 | `SizeOffset` absent du faux billboard | L-889, Clément 13/12 | 51/0 |
| a38, a319 | possession d'un gamepass pas gardée en cache | essais de gamepasses, Cantin 22/12, `e99d73f3` : le faux Roblox n'a pas `GetPassOwnershipAsync`. Complété, le cache est bien écrit | 118/0, 65/0 |
| a38 (2) | 13 produits enregistrés, lu 37 | +5 « +1 LEVEL », +1 ×2 hors ligne (17/12), +18 cadeaux (18/12) | |
| a319 (2) | bouton x2 SPEED toujours montré | seulement au tapis, L-835, Clément 12/12 | |
| a154 | 11 remotes plus récents en fin de liste | admis un par un, commits du 17 au 22/12 | 42/0 |
| a31 | `PreRoll` absent du faux arbre ; icône `Z9_Inconnu` acceptée | PreRollWait, Cantin 17/12 ; zones 7 à 12 préparées, `38f54596`, 22/12 (le banc prend `Z13_`) | 78/0 |
| a290 | 4 écrans sur `button.Activated` | voir P2 n° 1 | 64/0 |

## Défauts et remarques (les deux P2 sont corrigés dans la suite, en bas)

**P2 n° 1, cadeau Robux (`RobuxGift`, coupé partout) : à corriger avant de le rallumer.**
- Scénario : sur téléphone, le joueur appuie au bord de GIFT ; le bouton rétrécit sous le doigt (`UiFeelController`), il relâche hors du
  bouton rétréci, et rien ne se passe. C'est le défaut de L-270, réglé ailleurs par `Motion.Activated`.
- Où : `RobuxShopController.luau:644` et `GiftController.luau:219` (tous les boutons de `UI_GiftPicker`).
- Trouvé par le banc `a290` et la lecture du code, pas reproduit sur un écran.
- Correctif : `Motion.Activated(bouton):Connect(...)`. Le banc `a290` rougit si `RobuxGift` est rallumé sans lui.

**P2 n° 2, sans effet aujourd'hui : contour rouge en double chez la victime.** `TheftAlertController.luau:691` cherche `StolenOutline` dans le
personnage, alors que l'objet porté est rangé dehors depuis le 18/12. Inerte tant que `StolenOutlineVictimOnly` est allumé (il l'est
partout) : le serveur ne pose plus ce contour. Correctif : `CarryVisualFind.Find(character)`. Banc qui rougit : `a32` sans son enveloppe.

**Remarque de ressenti, poursuite sur la map courte.** À 13 studs, les seuils d'essai du 08/12 sont dépassés de peu sur de petits zigzags :
le point visé saute de 6,7 studs (6 au plus), la vitesse baisse de 5,9 studs/s (5 au plus) ; en magasin, 1 ordre de marche sur 49 passe
sans la place du corps (meuble effleuré 0,08 s). Aucun blocage. À regarder seulement si la poursuite est reprise.

## Preuves

- **Lancement final** par le lanceur (copie où seuls les 15 chemins changent), `src/` identique à la base : **27 SUCCES sur 27**, reçus dans
  `C:\StealAShop\.lancements-bancs\20261222-235935-d03381d6`. Avant : `20261222-224413-a9ae3f26`.
- **Portée** : une passe coupée ne prouve pas la règle du jour. Bancs de la règle allumée relancés sur le même arbre : verts
  `gracefilm`, `defenses`, `l898`, `vitres889`, `hudoffres`, `clement1412`, `robuxcrate`, `perf3`, `luckp3`, `v29selection`, `retour2212`
  (`20261223-002755-d03381d6`).
  Rouges : `zonelight` et `l873`, **hors de ma liste et de celle des 81**, dans leurs passes coupées (« fichier à false »,
  PROD = DEV) ; les passes allumées de `zonelight` sont vertes, `l873` s'arrête avant la fin et reste à juger. Laissés : un autre agent a `zonelight` ouvert dans son arbre.
- **Attentes assouplies : une**, a290 : quatre fichiers admis, ligne par ligne ; toute autre ligne y rougit encore.
- **Changement de scénario : un**, l953casse : l'objet de la session pèse 380 kg et non plus 237, pour toucher encore deux pièces.
- **Pas fait** : la suite complète, ni le typecheck (aucune ligne de `src/`).

Mutants (faute mise exprès dans une copie du jeu) :

| Banc | Faute | Échecs |
| --- | --- | --- |
| greedyfix | magasin au chrono fini compte encore comme braquage | 4 |
| fullguard | inventaire plein : l'ouverture part | 14 |
| evdecisions | le boost d'admin compté deux fois | 1 |
| fvloot | chance de l'événement ignorée | 6 |
| volsimple | repérage à 30 studs | 4 |
| fidelitechase | musique de poursuite en 1,2 s | 3 |
| vitrepnj | vitrine refaite en 14 s | 8 |
| fidelitemonde | `RunRate` du tapis plus lu | 1 |
| l953casse, l953film | gros objets / 1,4 | 27, 6 |
| a294 | caisse exclusive ouverte hors DEV par `RobuxCrateDev` | 8 |
| a38, a319 | gamepass acheté pris pour un essai | 4, 1 |
| a296 | banane : arrêt de 0,5 s | 4 |
| a112 | plus de chrono au premier coup | 2 |
| unevitrine | règle « une vitrine à la fois » coupée | 5 |
| chaseexit | le vigile ne part plus à la sortie | 8 |
| vigile0812 | recherche de 9 s, « ? » de 30 s | 5 |
| nav | contrôle de la place du corps coupé | 10 |
| a32 | contour en double chez la victime | 9 |
| a31 | toute zone tolérée au contrat | 2 |
| a154 | un remote inconnu en fin de liste | 1 |
| a290 | cadeau Robux rallumé sans correctif | 1 |

Sans mutant propre : `a157`, `a177`, `a293`, `vitrine1612` (qui joue déjà le contrôleur d'avant et exige qu'il échoue).

## Suite (23/12, sur `integration-2212`)

- **P2 n° 1 corrigé** : `RobuxShopController` (`Gift.bind`) et `GiftController` (`connectClick`) passent par `Motion.Activated`. `a290` n'admet
  plus ces deux fichiers : remettre `button.Activated` dans l'un ou l'autre le rougit (deux mutants).
- **P2 n° 2 corrigé** : `TheftAlertController.keepGlow` cherche le contour dans `Workspace/CarryVisuals/<UserId>` (`CarryVisualFind.SlotOf`, le
  joueur est déjà connu), puis dans le personnage. `a32` ne coupe plus `CarryVisualOutside` : 251/0, mutant attrapé (9 échecs).
- **Sans interrupteur**, comme demandé : aucun effet visible aujourd'hui. Typecheck A/B : 28 / 1 des deux côtés, aucune différence.
- **`l873`** (398/0) et **`zonelight`** (167/0) : attentes dépassées, corrigées sur place. PROD = DEV (Cantin 17/12) ; et pour `zonelight` le répit
  de 1,5 s après le film (Cantin 18/12), coupé dans le banc pour que seule la lampe décide. Mutants attrapés (8 et 3 échecs).
- **Couverture de ce que les enveloppes coupent** :
  - `a599` (`NpcWindowRegen`) : couvert par `vitrepnj` (A2 à A19 : vitrine refaite, rideau jamais baissé, vitrines dans GuardShutter).
  - `l616` : `vitrepnj` et `volsimple` (R2 à R9) couvrent la fermeture et la ré-entrée, `volsimple` (V1 à V8) la portée de 25 studs,
    `zonelight` la lampe par zone, `gracefilm` le répit.
  - **Trou** : se cacher derrière un mur ou un comptoir, l'ouverture refusée sous la lampe et l'inspection ne sont joués qu'avec les
    anciennes portées ; la cachette au-delà du chrono, qu'avec l'ancienne fermeture. Aucun banc ne les joue avec les règles d'aujourd'hui.
- **Bancs voisins** : reçus `20261223-004800-99d4f220`. Un rouge, `a124` (tuto du bot), avec les mêmes 3 échecs avant ce changement
  (`20261222-205027-c01f00b7`) : hors liste, à juger.
