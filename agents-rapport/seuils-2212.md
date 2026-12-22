# Lot O « seuils » (Cantin 22/12) : zone 2 à 3 000, seuil de la zone 3, Speed à la découverte

Base `d2b16e08`. A : `Codé` · `Vérifié auto` (aucun Play, rien poussé). B et C : études, rien dans `src/`.

## En une minute

| Sujet | Proposition | Effet pour un débutant |
| --- | --- | --- |
| Zone 2 | **3 000 (codé)** | 1er braquage de la zone 2 à 3,6 min au lieu de 4,3 (avec 5 000) |
| Zone 3 | **300 000** au lieu de 1,6 M (à valider) | zone 3 à 14 min au lieu de 17 ; sans suivre la barre, 15 au lieu de 21 |
| Zone 4 | rien d'obligé | elle arrive toujours vers 1 h 30 |
| Speed à la découverte | +150, 15K, 300K, 3M, 250M, 6B (zones 1 à 6), objets volés dans un magasin seulement | zone 3 encore 1 à 1,6 min plus tôt ; la suite ne bouge presque pas |

**À trancher : la zone 3 à 300 000 ? Les six montants de découverte ? La zone 4 à 60 M, en option (partie B) ?**

Les temps partent du moment où l'objet du tuto est exposé : ajouter 2 à 4 min depuis l'arrivée dans le jeu.

## A. Zone 2 à 3 000 (codé)

- `Config/Zones.ZONE2_SIGN_SPEED` = 3 000. Remplace les 5 000 du matin et les 15 000 du 17/12. Interrupteur existant `Zone2Sign`.
- Rampe du vigile : `Chase.V3.Ramp.Margin[2]` = AtPanel 18 (gardé), Slope **260** (avant 180) : plus sévère sous le panneau, rien ne change au panneau.
- Panneau, bandeau, tapis, tuto et message « Recommended speed » lisent ce seuil tout seuls.

Fuite au modèle, vrais `ChaseLaw` et `ChaseRamp`, départs mesurés en jeu le 21/12 (vigile à 66 à 99 studs, sorti en 1 à 3 s) :

| Speed | Vigile sorti en 1 s | Sorti en 2 s | Sorti en 3 s, à 99 studs |
| --- | --- | --- | --- |
| 420 | pris, 61 à 65 studs avant la zone safe | pris, 17 à 21 avant | s'échappe |
| 1 500 | pris, 48 à 51 avant | pris, 1 à 4 avant | s'échappe |
| 2 500 | pris, 34 à 36 avant | s'échappe de justesse (5) | s'échappe |
| **3 000** | **s'échappe, 22 à 23 d'avance** | s'échappe, 31 à 34 | s'échappe |

- Au panneau, 0,3 s d'arrêt ne coûte pas la fuite. Avec 20 à 200 ms de ping, le pire départ garde 22 studs ou plus.
- Limite : si le vigile sort tard (3 s), même un joueur lent s'échappe. Entre 2 000 et 2 700, l'issue dépend de sa sortie.

## B. Seuil de la zone 3 : je recommande 300 000

Simulateur sim-v1, débutant, 201 parties par ligne, zone 2 à 3 000, prix 6b, cadeau Hoverboard, avec les armes intermédiaires.
« Avec » : il suit la barre d'objectif ; « sans » : il ne la suit pas. Chaque partie commence à une heure différente du jour.

| Panneau zone 3 | Zone 3 (avec / sans) | Zone 4 (avec / sans) | Plus long creux, 30 min | Plus long creux, 60 min | Revenu à 20 min | Vols utiles sur 60 min |
| --- | --- | --- | --- | --- | --- | --- |
| 30 K | 11,8 / 12,0 min | 1 h 23 / 1 h 28 | 4,0 / 3,7 min | 20,5 / 20,4 min | 41K / 32K | 30 / 33 % |
| 100 K | 13,1 / 13,1 | 1 h 27 / 1 h 28 | 4,0 / 3,9 | 19,3 / 20,4 | 39K / 30K | 29 / 32 % |
| 200 K | 13,8 / 14,1 | 1 h 29 / 1 h 29 | 4,0 / 4,0 | 18,9 / 19,4 | 35K / 26K | 29 / 30 % |
| **300 K** | **14,3 / 15,2** | **1 h 30 / 1 h 31** | **4,0 / 4,3** | **18,1 / 17,7** | **29K / 21K** | **29 / 29 %** |
| 600 K | 15,6 / 18,0 | 1 h 31 / 1 h 32 | 4,2 / 4,9 | 17,4 / 15,4 | 25K / 17K | 28 / 27 % |
| 1,6 M (aujourd'hui) | 17,4 / 21,3 | 1 h 32 / 1 h 34 | 4,9 / 6,6 | 15,0 / 14,5 | 17K / 12K | 27 / 25 % |

« Vol utile » : il augmente le revenu de la boutique d'au moins 10 %. Un creux est un temps sans achat important, ni premier objet, ni revenu en hausse de 25 %.

**Pourquoi 300 000**
- **La vitesse et l'arme arrivent ensemble** : Speed atteinte à 11 min, arme payée (1 M $) à 12,2 min. À 30 K, la Speed est prête à 7,2 min mais l'arme seulement à 9,5 min : le panneau n'est plus le vrai verrou.
- **Le joueur qui ne suit pas la barre y gagne le plus** : creux de plus de 5 min dans 24 % des parties au lieu de 73 %. À 600 K, on remonte à 48 %.
- Écarts : ×100 de la zone 2 à la 3, ×567 de la 3 à la 4 (aujourd'hui ×533 puis ×106). En temps, la marche reste régulière : 4 min, puis 11 min, puis 1 h 14.
- Les ×4 à ×11 des autres jeux ne vont pas avec notre tapis : son gain est multiplié par 128 entre l'arrivée en zone 2 (niveau 3) et en zone 3 (niveau 10).

**Ce que ça oblige à changer**

| Élément | À changer ? |
| --- | --- |
| Vitrine et arme de la zone 3 | Non. 8 159 PV et Crowbar à 1 M $ : c'est l'arme qui garde la zone. À 300 K, un kit à 300K ou 500K $ ne ferait gagner que 0,2 à 0,6 min |
| Rampe du vigile de la zone 3 | Non. Elle dépend du rapport Speed / panneau. Au modèle : à 300 K, s'échappe avec 32 studs ou plus ; à la moitié, pris 4 fois sur 5 (comme à 1,6 M : 2 fois sur 5, donc un peu plus sévère) |
| Tapis et prix 6b | Non |
| Packs de Speed | Non. Ils suivent le tapis du joueur : 10 min = 14 400 à l'arrivée en zone 2, soit 5 % du panneau (1 % aujourd'hui) |
| Profils existants | Rien à convertir : le panneau baisse, personne ne perd |

**Zone 4 : rien d'obligé, mais un vrai creux.** Le plus long creux de la première heure passe de 15 à 18 min. Il commence vers 40 min : après le tapis
niveau 12, il ne reste que quelques armes et trails intermédiaires avant l'arme de la zone 4 (420 M $). Ce trou existe déjà. S'il gêne, un seul chiffre suffit :

| Panneau zone 4 (zone 3 à 300 K) | Zone 4 (avec) | Plus long creux, 60 min | Zone 5 | Zone 6 |
| --- | --- | --- | --- | --- |
| 170 M (aujourd'hui) | 1 h 30 | 18,1 min | 7 h 12 | 27 h |
| 100 M | 1 h 17 | 17,7 min | 7 h 04 | 27 h |
| 60 M | 1 h 10 | 14,5 min | 6 h 48 | 27 h |
| 30 M | 58 min | 12,2 min | 6 h 42 | 27 h |

60 M rendrait le creux d'aujourd'hui. Je ne le mets pas dans la recommandation : à regarder après un essai en jeu.

**Solidité** : joueur moyen, zone 3 à 9,6 min (11,5 à 1,6 M), mais creux de 30 min un peu plus long (5,0 au lieu de 4,2). Sans le cadeau Hoverboard, 22,8 min au lieu de 27,3 : le choix reste bon.

**Pour coder** : une ligne dans `Config/Zones`, à côté de `ZONE2_SIGN_SPEED`, avec son interrupteur. Ne pas toucher `Economy.SpeedRequired` (repère de conversion des profils).

## C. Speed à la première découverte : oui, mais pas en % du panneau

| Zone de l'objet | Speed par objet neuf (V0) | Zone complète (12 objets) |
| --- | --- | --- |
| 1 | **150** (Clément) | 1 800, soit 60 % du panneau de la zone 2 |
| 2 | **15 000** | 180 000, soit 60 % de 300 K |
| 3 | **300 000** | 3,6 M, soit 2 % de la zone 4 |
| 4 | **3 M** | 36 M |
| 5 | **250 M** | 3 B |
| 6 | **6 B** | 72 B |

Règle : à partir de la zone 2, environ 1 min du tapis qu'on a en milieu de zone.

| Essai (zone 2 à 3 000, zone 3 à 300 K ; avec / sans la barre) | Zone 2 | Zone 3 | Zone 4 | Zone 6 |
| --- | --- | --- | --- | --- |
| Sans bonus | 3,6 / 7,1 min | 14,3 / 15,2 min | 1 h 30 / 1 h 31 | 27 h |
| +150 en zone 1 seulement | 3,5 / 6,0 | 14,4 / 14,6 | 1 h 30 / 1 h 30 | 27 h |
| **Les six montants proposés** | **3,5 / 6,0** | **13,2 / 13,6** | **1 h 25 / 1 h 26** | **27 h** |
| Le double | 3,4 / 6,1 | 11,7 / 12,1 | 1 h 20 / 1 h 24 | 27 h |
| 5 % du panneau suivant | 3,5 / 6,0 | 13,2 / 13,6 | 47 min | **14 h** |

- +150 seul aide surtout le joueur qui ne suit pas la barre : un débutant ne découvre que 1 ou 2 objets de zone 1 avant de partir.
- Le pourcentage du panneau est à écarter : il divise par deux le temps jusqu'à la zone 6.
- Un joueur qui vole beaucoup (60 % de son temps) gagne 9 min sur la zone 4 (1 h 48 à 1 h 39) : voler fait bien progresser.

**Risques et réponses**
- **Objets reçus** : `IndexService.Discover` compte aussi les cadeaux, l'admin et le vol entre joueurs. Le Hoverboard du tuto (objet de zone 2) donnerait 15 000 dès le départ, cinq fois le panneau de la zone 2. Ne payer que l'objet volé dans un magasin PNJ et ramené en zone safe.
- **Objet d'une zone plus haute** (colis « zone suivante ») : payer au plus le montant de la zone du magasin. Un Secret sans zone : celui du magasin.
- **Objets rares** : même montant pour toutes les raretés ; un rare ne bloque rien.
- **Trail** : le bonus s'ajoute à la Speed de base ; le HUD monte de 150 × le trail.
- **Anciens joueurs** : pas de paiement rétroactif. L'Index garde déjà la date de chaque découverte, donc aucune donnée de sauvegarde en plus. Il leur manquera au plus environ 12 min de tapis par zone.
- **Tuto** : le premier objet volé paierait aussi 150 ; effet sur l'étape du tapis à vérifier au moment de coder.

**Où brancher** : `src/server/Services/UnboxService.luau:1407`, rangement de l'objet volé. `IndexService.Discover` y renvoie déjà vrai pour un objet neuf ; appeler alors `StatsService.AddSpeed` dans la même exécution, avant la sauvegarde immédiate `StowSaveNow` : objet, Index et Speed partent ensemble. Zone du magasin : `StoreHeistService.OriginOf`, comme `recordHeistZone` (l. 667). Montants dans `Config`, interrupteur neuf. Taille : petite. Il touche la progression : relecture et banc « une seule fois par objet ».

## Preuves

- Banc `debut2212` au lanceur : SUCCES, 424 vérifications, reçu valable pour l'arbre `src` de `f3862449`. Attentes écrites à la main ; passe coupée comprise (15K, sans rampe).
- Mutants : 13 sur 13 rouges, dont deux neufs (`seuil` remis à 5 000, `pente` adoucie).
- Voisins : `poseauto` vert ; `zone2easy`, `a443`, `a486`, `chaseexit`, `panneaux1612` rouges sur la base et sur le lot, avec le même nombre d'échecs. Dans `a486` et `panneaux1612`, seul le nombre reçu change (3K au lieu de 5K, ils attendent 15K).
- Typecheck : 28 / 1 des deux côtés, aucune différence.
- Simulateur : avec les réglages d'avant, il redonne les chiffres de `debut-2212.md` (3,5 et 17,6 min).

**Différence avec `debut-2212.md`** : ses parties commençaient toutes au lever du jour. La fermeture de nuit créait de fausses marches (sans la barre,
13,8 min à 300 K mais 21,6 à 500 K). Les tableaux ci-dessus étalent l'heure de départ (`HEURE=true`), d'où 17,4 et non 17,6 min.

**Non simulé** : virages, foule, téléphone, joueurs qui se volent, camion, quêtes, gamepasses. La fuite est une ligne droite ; en zone 3, les départs du vigile
sont ceux mesurés en zone 2.

## V0 à valider

- Slope 260 en zone 2 (réglé au modèle).
- 300 000 en zone 3 ; six montants de découverte ; pas de rétroactif ; objets volés dans un magasin seulement.

## Refaire les chiffres

```
MODE=rythme PROFIL=debutant TUTO=jeu ACHATS=armes CADEAU_FIN=Z3_Hoverboard CADEAU_FIN_S=180 GUIDE=true HEURE=true GRAINES=201 \
  SEUIL_Z3=300000 DECOUVERTE=150,15000,3e5,3e6,2.5e8,6e9 bash tools/ironix/equilibrage/sim-v1/sim.sh
bash tools/ironix/poursuite/rampe-zone2.sh ; ZONE=3 SEUIL=300000 bash tools/ironix/poursuite/rampe-zone2.sh
```

Fichiers changés : `Config/Zones.luau`, `Config/Chase.luau`, banc `debut2212`, `sim-v1` (options neuves, sans effet par défaut), `poursuite/rampe-zone2`.
Demande à Clément : rien. À regarder en jeu : le panneau « 3K », puis une fuite de zone 2 à 3 000 et une vers 1 500.
