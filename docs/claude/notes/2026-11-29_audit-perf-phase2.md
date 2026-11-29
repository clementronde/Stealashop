# Audit réseau et fps — phase 2, mesure de référence (29/11/2026)

Mesure **avant corrections**, demandée par le Chef de projet avec l'accord de Clément. Elle sert de base au chef Map
(ombres, décor caché) et à Cantin. Phase 1 : `phase1_analyse.md` dans ce dossier.

## 0. Cadre

- 3 Play Solo dans le Studio DEV (`start_stop_play`), moins de 10 minutes chacun. Code de la place : celui de
  Script Sync au 29/11 (`origin/main` 6ec6e71c).
- Mesure seulement : deux petits scripts en lecture seule (Client et Server), qui écoutent les remotes et lisent
  `Stats`, puis se débranchent. Aucune instance créée. Pendant le Play seulement : téléportation du perso par le serveur
  (`PivotTo`), attributs de test (`TruckSpawnNow`, `ArmoredVanNow`, `NightSkipTo`), remotes du jeu envoyés comme le
  ferait le client (`HitWindow`, `OpenShelfBox`).
- Après chaque Play : retour en Edit, caméra en Fixed (elle était en Scriptable à chaque retour), `ShowDevelopmentGui`
  à true, Workspace vérifié (30 enfants, comme avant), attributs de test vides. Aucun `save_place`, rien de publié.
- **MicroProfiler** : pas fait (pas le temps dans les 3 × 10 min). **Multijoueur et 4G/3G** : pas faits, à proposer à
  Cantin dans le LAB.

### Le profil de Clément

- `DataService` lit la DataStore `PlayerData_DEV_BT_20261126`. La sortie dit : « Studio avec accès aux services
  d'API : les profils sont réellement sauvegardés ». **Le vrai profil DEV de Clément est sauvé.**
- Je n'ai rien acheté, rien vendu, pas de renaissance, aucune commande admin, aucune plaque encaissée.
- Ce que **mes** actions ont pu changer : 2 vitrines cassées et 1 colis ouvert en zone 1 (objet Z1_ChipsMystere
  repris par le vigile, revenu sur son rayon), donc peut-être des compteurs de quêtes ou d'analytique.
- **Pendant le Play 3, quelqu'un jouait aussi au clavier dans la fenêtre de Studio** (ce ne sont pas mes scripts). La
  sortie montre :
  - réclamation des gains hors ligne (+$641T versés dans l'argent) ;
  - coups sur le fourgon ;
  - casse de STORE_Z3_Electronique et ouverture d'un colis ;
  - objet Z3_ChatQuiTourne (Common, Shiny, 15,6 kg) ramené en zone safe, posé au sol de la boutique et débloqué ;
  - Index passé de 23 à 24 objets, une mutation nouvelle, « braquages réussis : 29 » ;
  - barre du bas rangée, inventaire ouvert.

  Ces changements sont sauvés dans le profil. Ils faussent aussi la mesure « plaques » (marquée plus bas).

### Comment lire les chiffres

- **Fps** : Studio sur PC, sans plafond (≈ 239 i/s au repos). Ce n'est pas un téléphone. Ce qui compte, c'est l'écart
  entre deux situations. « 1 % bas » = fps de la moyenne des 1 % d'images les plus lentes.
- **Réseau** : en Play Solo, le client ne remplit pas `DataReceiveKbps` ni les compteurs Physics (toujours 0). Le flux
  vers le joueur est donc lu côté serveur : `DataSendKbps` (Ko/s), un seul vrai joueur, plus le bot du DEV.
- **Attention, Heartbeat du serveur** : dans Studio, il tourne à 117 à 239 fois par seconde, au lieu de 60 sur un vrai
  serveur. Tout ce que le serveur fait « à chaque image » coûte donc 2 à 4 fois plus ici. Les chiffres « ramenés à
  60 Hz » sont des calculs.
- **Mémoire** : Studio met Edit, serveur et client dans le même processus (≈ 7,4 Go en tout). Les valeurs par
  catégorie ne sont donc pas celles d'un téléphone ; elles disent seulement ce qui pèse le plus.
- **Instances** : celles du client (`Stats.InstanceCount` du datamodel Client) et celles créées ou retirées pendant la
  mesure.
- **Draw calls et triangles** : `SceneDrawcallCount`, `SceneTriangleCount`, `ShadowsDrawcallCount`,
  `ShadowsTriangleCount` : vue de la caméra du perso.

---

## 1. Repos : le hub, puis le couloir zone par zone (Play 1)

Perso posé par le serveur, caméra derrière lui, regard vers le couloir (+x) ; 8 à 12 s par point.

| Lieu | Fps | 1 % bas | Pire image | Rendu CPU | Draw calls scène | Triangles scène | Draw calls ombres | **Triangles ombres** | Serveur → joueur | Heartbeat serveur | Instances client |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| Hub, arrivée | 239,2 | 134,6 | 8 ms | 5,4 ms | 130 | 122 000 | **410** | 288 000 | 2,41 Ko/s (max 2,90) | 0,29 ms | 196 337 |
| Hub, sa boutique | 238,7 | 138,3 | 8 ms | 5,3 ms | 104 | 121 000 | **365** | 281 000 | 2,41 Ko/s (max 3,26) | 0,28 ms | 196 345 |
| Zone 1 | 239,0 | 130,7 | 10 ms | 6,2 ms | 463 | 298 000 | 239 | **1 498 000** | 2,95 Ko/s | 0,27 ms | 196 544 |
| Zone 2 | 238,9 | 133,8 | 10 ms | 6,7 ms | 498 | 277 000 | 229 | **3 615 000** | 2,24 Ko/s | 0,33 ms | 196 550 |
| Zone 3 | 237,3 | 121,2 | 12 ms | 6,8 ms | 616 | 438 000 | 301 | **3 060 000** | 2,69 Ko/s | 0,30 ms | 196 550 |
| Zone 4 | 233,2 | 119,6 | 10 ms | 7,7 ms | 699 | 526 000 | 324 | **2 097 000** | 2,50 Ko/s | 0,33 ms | 196 550 |
| Zone 5 | 232,6 | 114,1 | 10 ms | 7,8 ms | 763 | 562 000 | 332 | **2 396 000** | 2,29 Ko/s | 0,33 ms | 198 072 |
| Zone 6 | 219,7 | **69,7** | **92 ms** | 8,3 ms | **843** | 522 000 | 320 | 1 150 000 | 2,54 Ko/s | 0,32 ms | **202 602** |

**Composition du rendu au centre du hub** (`SceneAnalysisService.GetTriangleCompositionAsync`) :

| Passe | Draw calls | Triangles |
| --- | --- | --- |
| Opaque | 204 | 219 000 |
| **Ombres** | **357** | **276 000** |
| UI (HUD, SurfaceGui, BillboardGui) | 133 | 3 800 |
| Non classé | 16 | 31 000 |
| Transparent | 17 | 112 |
| Particules | 1 | 92 |
| **Total** | **728** | **530 000** |

**Instances du client** (`GetInstanceCompositionAsync`, services scannés) : 137 763. Dont objets 3D 69 807, UI 29 627,
textures 13 032, physique (Attachments, soudures…) 11 888, valeurs 6 561, persos 1 893, particules 1 702,
animation 875, lumières 562, scripts 552. Avec le reste (PlayerGui, persos, objets du jeu) : ≈ 196 000 instances chez
le client, partout dans la map.

**Mémoire, catégories les plus lourdes** (processus Studio entier, pour comparer seulement) : BaseParts 1 394 Mo, Gui
1 083 Mo, LuaHeap ≈ 1 095 Mo, Instances 506 Mo, Signals 342 Mo, Script 297 Mo, GraphicsTexture 235 à 242 Mo, Sounds
203 Mo, Animation 114 Mo, GraphicsParts 54 Mo, GraphicsParticles 18 Mo, GraphicsMeshParts 12 Mo.

**Serveur au repos** : Heartbeat 0,27 à 0,33 ms, physique 0,7 à 0,85 ms, ≈ 1 006 pièces qui bougent : les 12 vigiles de
ronde du DEV (416 pièces non ancrées), les 12 témoins (448), les vendeurs (93). 1 023 318 instances côté serveur, dont
≈ 813 000 dans ServerStorage.

**Remotes reçus au repos** : aucun en 10 à 12 s (une `PotionSpawned` de temps en temps). Attributs du joueur :
3 482 octets en tout (dont `InventoryState`).

Ce que ça montre :
- **Les ombres coûtent plus que la scène.** Dans le hub : 357 à 410 draw calls d'ombres pour 104 à 204 de scène. Dans le
  couloir : 1,1 à 3,6 millions de triangles d'ombres pour 0,28 à 0,56 million de triangles de scène.
- **Le couloir dépasse le repère de 600 draw calls** à partir de la zone 3 (616), jusqu'à 843 en zone 6. Le rendu CPU
  passe de 5,3 ms (hub) à 8,3 ms (zone 6).
- **Zone 6** : en arrivant, le client charge environ 6 000 instances de plus, qui viennent sans doute de `_PROTO_ZONE1`
  (x ≈ 1 764). Il en résulte une image de 92 ms et un 1 % bas divisé par deux.
- **Réseau au repos : faible** (2,2 à 3 Ko/s vers le joueur), physique des 30 PNJ comprise.

---

## 2. Les actions, chacune à part

| Action | Durée | Fps (1 % bas, pire) | Serveur → joueur, moyenne (pic) | Heartbeat serveur, moyenne (pic) | Instances client créées / retirées | Messages reçus par le client | Client → serveur |
| --- | --- | --- | --- | --- | --- | --- | --- |
| **Vitre** (STORE_Z1_Superette, 2 coups suffisent avec ce profil) | 12 s | 237,6 (116,2, 34 ms) | 5,5 Ko/s (**56,9 Ko/s** à la casse) | 0,34 ms (0,52) | 116 / 97 | HeistTimer 2 (88 o), WindowHit 1 (63 o), WindowHP 1 (53 o), WindowBroken 1 (48 o) | HitWindow 12 |
| **Colis + portage + poursuite + capture** (STORE_Z1_Kiosque ; vigile V3 à 126 studs/s, capture dans le magasin, ragdoll, objet revenu au rayon) | 15 s | 220,5 (**74,9**, 29 ms) | 5,3 Ko/s (23,3) | 0,31 ms (0,45) | **7 193 / 7 064** | RevealStarted 1 (184 o), ChaseState 2, HeistTimer 1, Notify 1, RevealEnded 1 | OpenShelfBox 2, RevealDone 1 |
| **Camion** (`TruckSpawnNow` 1) | 20 s | 237,5 (118,0, 32 ms) | 2,9 Ko/s (15,6) | 0,29 ms (0,49) | 1 755 / 883 | Notify 1 | — |
| **Fourgon, départ** (`ArmoredVanNow`) | 11 s | **200,0** (72,6, 37 ms) | **1 107 Ko/s (1 237)** | 0,76 ms (1,00) | 9 / 0 | — | — |
| **Fourgon, en route** | 11 s | **129,7** (**51,3**, 43 ms) | **1 319 Ko/s (1 599)** | 0,80 ms (0,97) | 56 / 50 | — | — |
| **Plaques de sa boutique** (debout dans sa boutique, sans encaisser) | 10 s | 119,3 (53,0, 33 ms) * | 5,2 Ko/s (23,7) * | 0,37 ms (0,50) | 556 / 6 458 * | Notify 3, ItemSecured 1, ChaseState 2, Fireworks 1, RevealEnded 1 * | SetHotbar 2, PlaceBox 3, HoldItem 2, RevealDone 1 * |
| **Tombée de la nuit** (`NightSkipTo` « Warning 3 », montée du mur) | 14 s | 218,3 (**43,2**, **113 ms**) | **144 Ko/s (887)** | 0,57 ms (**4,93**) | **6 940 / 7 115** | Notify 2 | — |
| **Pleine nuit** | 10 s | 235,1 (130,6, 9 ms) | 2,3 Ko/s (3,0) | 0,28 ms (0,39) | 1 / 2 | — | — |

\* « Plaques » : la personne qui jouait au clavier a ramené un objet, l'a posé, a ouvert l'inventaire pendant ces
10 s. Seul le compte des textes est propre (voir 2.3).

### 2.1 Le fourgon blindé

- Le client voit changer le CFrame des 182 pièces du fourgon **36 528 fois par seconde au départ, 23 893 en route**.
- Le serveur envoie **1,1 à 1,3 Mo/s** au seul joueur. Au repos, c'est 2,4 Ko/s : environ 500 fois plus.
- Le Heartbeat du serveur passe de 0,29 à 0,8 ms.
- **Fps du client −46 %** (239 → 130), **1 % bas −62 %** (135 → 51).
- **Ramené à 60 Hz** : le serveur de Studio tournait alors entre 117 et 239 Heartbeat/s. Un pas de serveur envoie donc
  5,5 à 11 Ko, soit 30 à 60 octets par pièce. À 60 Hz, cela fait **≈ 0,3 à 0,7 Mo/s vers chaque joueur**, soit
  2,6 à 5,3 Mbit/s, et 2 à 4 Mo/s en sortie du serveur pour 6 joueurs.
- C'est plus que l'estimation de la phase 1 (0,25 à 0,3 Mo/s), pendant 150 s, toutes les 30 min. Un téléphone en 4G
  ne suivra pas : le fourgon saccadera, et les persos et les vigiles prendront du retard.

### 2.2 La nuit

- La montée du mur (162 pièces, 3 s) : 73 224 changements de CFrame vus par le client en 14 s, soit ≈ 24 000 par
  seconde pendant la montée. Le serveur envoie 887 Ko/s au pic.
- La même seconde, 7 000 instances sont retirées et 7 000 créées chez le client : témoins retirés, colis des rayons
  refaits, vigiles de nuit. Il en résulte l'image la plus lente de toute la mesure (113 ms) et un pic de Heartbeat
  serveur à 4,9 ms.
- Ramené à 60 Hz, le mur seul : ≈ 0,25 à 0,5 Mo/s pendant 3 s (et 2 s à l'aube, non mesurées).
- En pleine nuit, tout redevient calme : 2,3 Ko/s, 235 i/s.

### 2.3 Les plaques

- 40 `AmountGui` dans les 6 boutiques ; 16 allumés (16 objets exposés de Clément, plus le bot).
- **108 changements de texte en 10 s, soit 10,7 par seconde**, pour un seul joueur. C'est bien la réécriture serveur de
  chaque plaque, chaque seconde.
- Pour 6 boutiques pleines (24 plaques chacune) : ≈ 100 à 144 changements par seconde vers chaque joueur.
- Le coût réseau est faible (≈ 3 Ko/s, l'ordre de tout le trafic au repos). Le vrai coût est le redessin de 100 à 144
  SurfaceGui par seconde chez chaque client.

### 2.4 L'ouverture de colis

- Message très léger (RevealStarted : 184 octets) : bien.
- La cinématique **crée et détruit ≈ 7 000 instances chez le client en 15 s** (effets, éclats, foule, objet).
- Sa caméra large monte les ombres à 10 millions de triangles en moyenne.
- Le 1 % bas tombe à 75 i/s sur PC : c'est le moment le plus lourd du joueur, hors fourgon et nuit.

---

## 3. Les 10 problèmes de la phase 1, avec les vrais chiffres

| N° | Problème de la phase 1 | Verdict | Chiffres mesurés |
| --- | --- | --- | --- |
| 1 | Fourgon déplacé par le serveur à chaque image | **Confirmé, pire que prévu** | 1,1 à 1,3 Mo/s en Studio ; ≈ 0,3 à 0,7 Mo/s par joueur à 60 Hz ; fps −46 %, 1 % bas −62 % |
| 2 | Mur de nuit (et rideaux) | **Confirmé** | Pic de 887 Ko/s, ≈ 24 000 CFrame/s pendant 3 s ; avec le reste de la tombée de la nuit : image de 113 ms, 1 % bas 43 |
| 3 | Rayon de streaming de 1 024 studs | **Confirmé** | ≈ 196 000 instances chez le client partout ; +6 000 en zone 6 (`_PROTO_ZONE1`), image de 92 ms |
| 4 | Ombres | **Confirmé, premier poste du rendu** | Ombres 357 à 410 draw calls dans le hub (plus que la scène) ; 1,1 à 3,6 millions de triangles d'ombres dans le couloir, contre 0,3 à 0,56 million pour la scène |
| 5 | Hub/Garden, 12 600 pièces | **Revu à la baisse pour les draw calls** | Le hub ne coûte que 104 à 204 draw calls et 120 000 à 220 000 triangles (Roblox regroupe les pièces identiques) ; son poids est surtout dans les ombres et la mémoire (BaseParts : 1,4 Go dans Studio) |
| 6 | Textes des plaques réécrits par le serveur | **Confirmé** | 10,7 textes/s pour 16 plaques ; ≈ 100 à 144/s avec 6 boutiques pleines |
| 7 | Particules des auras | **Pas mesurable en solo** | Une seule aura (Chained) ; passe Particules : 1 draw call ; GraphicsParticles 18 Mo. À mesurer à 6 joueurs dans le LAB |
| 8 | 411 SurfaceGui sans distance max | **Probable** | Passe UI au centre du hub : 133 draw calls, dont 27 pour l'UI 2D ; donc ≈ 100 pour les SurfaceGui et billboards |
| 9 | Vitesse des vigiles réécrite à chaque image | **Non isolé** | Poursuite V3 vue (126 studs/s) ; pic de 23 Ko/s pendant colis + poursuite, cinématique comprise. À isoler dans le LAB (rue, 6 poursuites) |
| 10 | InventoryState envoyé à tous | **Taille confirmée** | Attributs du joueur : 3,5 Ko (16 objets exposés + inventaire) ; envoyés aux 5 autres pour rien à chaque changement |
| — | Physique des PNJ toute la journée (R6) | **Revu à la baisse** | Tout le trafic au repos, 30 PNJ compris : 2,2 à 3 Ko/s |
| — | Nouveau : instances créées en masse | **Trouvé** | Ouverture d'un colis : ≈ 7 000 créées et retirées en 15 s ; tombée de la nuit : ≈ 7 000 |
| — | Serveur | **Sain** | Heartbeat 0,28 à 0,34 ms au repos ; seuls le fourgon (0,8 ms) et la tombée de la nuit (pic 4,9 ms) le chargent |

---

## 4. Ce qui gagnerait le plus

1. **Fourgon animé chez chaque client** (Code, Cantin). Le gain est énorme :
   - ≈ 0,3 à 0,7 Mo/s par joueur supprimés pendant 150 s, toutes les 30 min ;
   - fps et 1 % bas du client rendus, et Heartbeat serveur ÷ 2,5.

   Modèle à suivre : le camion, dont l'arrivée est jouée en local (pic de 15,6 Ko/s seulement).
2. **Couper les ombres du petit décor** (Map). Ce sont environ 19 200 petites pièces qui projettent une ombre. Gain :
   la plus grosse passe du rendu, partout. Dans le hub, plus de la moitié des draw calls ; dans le couloir,
   1,1 à 3,6 millions de triangles. À mesurer après : `ShadowsDrawcallCount` et `ShadowsTriangleCount`, aux mêmes
   points que le tableau 1.
3. **Mur de nuit animé chez chaque client, et tombée de la nuit étalée** (Code). Gain : la pire image du jeu
   (113 ms) et le pic de 887 Ko/s. Étaler aussi le retrait des témoins et la création des vigiles sur plusieurs
   images.
4. **Ranger le décor caché et les dossiers de travail proches du jeu, puis baisser le rayon de streaming** (Map, puis
   Code et Map). Gain : moins de 196 000 instances chez chaque joueur ; plus d'image de 92 ms en zone 6.
5. **Textes des plaques calculés par le client** (Code). Gain : 100 à 144 redessins de SurfaceGui par seconde en
   moins quand le serveur est plein.
6. **Alléger la cinématique d'ouverture** (Code et VFX) : réutiliser ses effets au lieu de créer et détruire
   ≈ 7 000 instances ; caméra moins large ou ombres coupées pendant la cinématique.
7. Le reste de la phase 1 (auras, SurfaceGui, InventoryState, vitesse des vigiles) : à mesurer à plusieurs joueurs
   dans le LAB avant de choisir.

## 5. À faire ensuite (proposé à Cantin, dans le LAB)

- Les mêmes points à 4 à 6 joueurs (Test > Local Server) : auras, plaques pleines, 6 poursuites, FireAll.
- Réseau en 4G, puis en 3G (skill rbx-network-simulator) : fourgon, poursuite, tombée de la nuit.
- MicroProfiler (LibMP, en capture) au hub, en zone 6, pendant le fourgon et à la tombée de la nuit.
- Un vrai téléphone (test humain de Clément) : fps du hub, du couloir et pendant le fourgon.
- Après chaque correction : refaire le point du tableau concerné, mêmes conditions, et comparer à ces chiffres.
