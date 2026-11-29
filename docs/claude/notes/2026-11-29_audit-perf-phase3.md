# Audit perf, phase 3 : remesure après les ombres coupées (29/11/2026)

## Cadre

- Un seul Play Solo dans le DEV (« Voler un magasin [DEV] », a74f790f…), environ 5 min. Le LAB n'a pas été touché.
- Les scripts et les points sont ceux du Play 1 de la phase 2 :
  - hub à l'arrivée (12 s) et dans sa boutique (10 s) ;
  - zones 1 à 6, perso posé en (x, 4, 0), regard vers +x, 2 s d'attente puis 8 s de mesure ;
  - composition du rendu au centre du hub.
- Vérifié avant le Play : 14 385 pièces qui projettent une ombre dans la map (26 365 avant).
- Après le Play : retour en Edit, caméra en Fixed (trouvée en Scriptable), `ShowDevelopmentGui` à true, 30 enfants
  dans le Workspace comme avant, attributs de test vides, aucun `save_place`. Pas de vitre, de colis, de fourgon ni
  d'achat.

**Attention.** Pendant cette mesure, le PC était plus chargé qu'au Play 1 : le LAB était ouvert et Astra lisait le DEV.
Le rendu CPU est plus haut de 1,5 à 3,5 ms partout, même là où les draw calls n'ont pas bougé. **Les fps de ce
tableau ne se comparent donc pas d'un Play à l'autre.** Ce qui se compare : draw calls et triangles, qui ne dépendent
que de la scène et de la vue. Le temps GPU n'est pas lisible dans Studio (toujours 0).

## Avant / après, par point

Avant = Play 1 de la phase 2. Après = ce Play. Écart en %.

| Point | Fps | 1 % bas | Rendu CPU | Draw calls scène | Triangles scène | **Draw calls ombres** | **Triangles ombres** | Serveur → joueur |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| Hub, arrivée | 239,2 → 233,3 (−2 %) | 134,6 → 112,6 (−16 %) | 5,4 → 5,6 ms | 130 → 148 (+14 %) | 122 k → 128 k (+5 %) | **410 → 147 (−64 %)** | **288 k → 118 k (−59 %)** | 2,41 → 2,42 Ko/s |
| Hub, sa boutique | 238,7 → 235,3 (−1 %) | 138,3 → 129,6 (−6 %) | 5,3 → 5,9 ms | 104 → 107 (+3 %) | 121 k → 129 k (+6 %) | 365 → 348 (−5 %) | 281 k → 385 k (+37 %) | 2,41 → 2,56 Ko/s |
| Zone 1 | 239,0 → 200,5 (−16 %) | 130,7 → 81,3 (−38 %) | 6,2 → 9,7 ms | 463 → 432 (−7 %) | 298 k → 291 k (−2 %) | 239 → 233 (−3 %) | **1 498 k → 239 k (−84 %)** | 2,95 → 2,22 Ko/s |
| Zone 2 | 238,9 → 216,6 (−9 %) | 133,8 → 98,2 (−27 %) | 6,7 → 8,3 ms | 498 → 509 (+2 %) | 277 k → 288 k (+4 %) | 229 → 168 (−27 %) | **3 615 k → 273 k (−92 %)** | 2,24 → 2,67 Ko/s |
| Zone 3 | 237,3 → 206,8 (−13 %) | 121,2 → 91,7 (−24 %) | 6,8 → 8,7 ms | 616 → 624 (+1 %) | 438 k → 447 k (+2 %) | 301 → 198 (−34 %) | **3 060 k → 323 k (−89 %)** | 2,69 → 2,29 Ko/s |
| Zone 4 | 233,2 → 198,5 (−15 %) | 119,6 → 88,7 (−26 %) | 7,7 → 9,6 ms | 699 → 711 (+2 %) | 526 k → 546 k (+4 %) | 324 → 226 (−30 %) | **2 097 k → 346 k (−83 %)** | 2,50 → 2,78 Ko/s |
| Zone 5 | 232,6 → 204,0 (−12 %) | 114,1 → 95,4 (−16 %) | 7,8 → 9,3 ms | 763 → 777 (+2 %) | 562 k → 588 k (+5 %) | 332 → 223 (−33 %) | **2 396 k → 344 k (−86 %)** | 2,29 → 2,73 Ko/s |
| Zone 6 | 219,7 → 195,5 (−11 %) | 69,7 → 78,1 (+12 %) | 8,3 → 9,9 ms | 843 → 831 (−1 %) | 522 k → 514 k (−1 %) | 320 → 174 (−46 %) | **1 150 k → 242 k (−79 %)** | 2,54 → 2,54 Ko/s |

- La scène elle-même ne bouge pas (±5 % : vue et animations).
- La pire image de la zone 6 (92 ms au Play 1, arrivée de ≈ 6 000 instances) n'est pas revenue (16 ms). Les instances
  du client sont les mêmes (≈ 203 000) : cette fois, elles étaient sans doute déjà chargées.

## Composition du rendu au centre du hub

| Passe | Avant (draw calls / triangles) | Après | Écart |
| --- | --- | --- | --- |
| Opaque | 204 / 219 k | 207 / 225 k | +1 % / +3 % |
| **Ombres** | 357 / 276 k | **361 / 285 k** | +1 % / +3 % |
| UI | 133 / 3,8 k | 133 / 3,8 k | 0 |
| Non classé | 16 / 31 k | 16 / 31 k | 0 |
| Transparent | 17 / 0,1 k | 17 / 0,1 k | 0 |
| Particules | 1 / 0,1 k | 1 / 0,1 k | 0 |
| **Total** | 728 / 530 k | 735 / 545 k | +1 % / +3 % |

Au centre du hub, rien n'a changé. Les ombres qui restent dans le hub : `Garden` 3 863 pièces, `Walls` 1 717, `Shops`
(les 6 boutiques) 1 380, `Stalls` 362, `Zones` 116. Vu depuis l'arrivée, les draw calls d'ombres baissent bien de
64 % ; depuis le centre et dans sa boutique, la vue est surtout faite de ces pièces-là.

## Ce que ça change pour un téléphone

- **Dans le couloir, la passe d'ombres a 79 à 92 % de triangles en moins** (de 1,5 à 3,6 millions à 0,24 à 0,35
  million) et 27 à 46 % de draw calls d'ombres en moins. C'est un vrai gain de GPU sur un téléphone qui affiche les
  ombres.
- Sur ce PC, il ne se voit pas en fps : la machine bute sur le CPU, et le GPU n'est pas mesuré par Studio.
- Sur un téléphone faible, Roblox coupe ou réduit souvent déjà les ombres selon le niveau graphique : là, le gain sera
  petit. Seul un essai sur un vrai téléphone (fps affichés par Roblox, couloir zones 2 à 5) donnera le chiffre.
- **Dans le hub, presque rien ne change** : 361 draw calls d'ombres au centre, comme avant.

## Ce qui reste le premier poste du rendu

- **Le couloir : la scène elle-même.**
  - 624 à 831 draw calls en zones 3 à 6, au-dessus du repère d'environ 600 ; 0,45 à 0,59 million de triangles.
  - Les ombres n'y font plus que 174 à 233 draw calls.
  - Pistes : les ≈ 5 600 unions des produits de rayons, et un rayon de streaming plus petit avec silhouettes au loin
    (`StreamingMesh`).
- **Le hub : encore les ombres.**
  - 361 draw calls d'ombres, contre 207 pour la scène.
  - Prochaine étape : couper `CastShadow` sur `Garden` (3 863), `Walls` (1 717) et le petit décor des boutiques.
- **Hors rendu**, le fourgon blindé reste le premier problème du jeu (phase 2 : ≈ 0,3 à 0,7 Mo/s par joueur à 60 Hz,
  fps −46 %). Les ombres n'y changent rien.
