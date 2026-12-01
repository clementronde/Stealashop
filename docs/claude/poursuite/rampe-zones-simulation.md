# Rampe sous le panneau, 15 × (1 − r) : simulation des zones 2 à 6 (01/12/2026, proposition)

Référence gardée : 15 en zone 3 sur le DEV (décision de Cantin, 01/12). Script : `py -I -X utf8 tools/ironix/poursuite/rampe-zones.py` (loi V3 de Guard/ChaseLaw, déclenchement et rampe de Guard/ChaseRamp, capture à 3 studs d'écart vu ; valeurs de zone lues dans `Config/Zones` du DEV, table 2).

**Calage sur les vols de zone 3** (trajet réel ≈ 300 studs parcourus pour 264 à vol d'oiseau : +36 studs de détour, ajoutés partout) : 0,75 × refait, simulé safe avec 13,9 studs d'avance (mesuré 17,2) ; 0,5 × sans rampe, 19,4 (mesuré 21,3) ; 0,5 × avec rampe, capture à 6,50 s (mesurée à 6,01 s). La simulation est un peu plus dure à 0,75 × (~3 studs) et un peu plus tardive pour la capture (~0,5 s).

**Longueurs de trajet V1** (L-576, décision de Clément du 29/11) : zones de 200, 255, 314, 368, 427, 500 studs, magasin au milieu de sa zone, soit 364, 648, 989, 1 386 et 1 850 studs parcourus pour les zones 2 à 6 (avec les +36). **Toutes provisoires** : « à confirmer après le pilote » ; seul le pilote de la zone 1 existe (200 et 240 studs, choix ouvert), rien n'est construit pour les zones 2 à 6 ; le détour de +36 n'est mesuré qu'en zone 3 ; L-576 pose aussi la question de relever les vitesses par zone, ce qui changerait tout.

Vigile parti à 30 ou 60 studs (les vols du 01/12 : 28 à 65).

| Zone | Trajet | 0,75 × | 0,5 × |
| --- | --- | --- | --- |
| 2 V1 | 364 | attrapé à 54 / 28 studs de la safe | attrapé à 180 / 154 |
| 3 V1 | 648 | attrapé à 238 / 208 | attrapé à 405 / 375 |
| 4 V1 | 989 | attrapé à 410 / 368 | attrapé à 657 / 616 |
| 5 V1 | 1 386 | attrapé à 611 / 553 | attrapé à 953 / 896 |
| 6 V1 | 1 850 | attrapé à 718 / 623 | attrapé à 1 240 / 1 147 |
| 2 actuel | 181 | safe, avance 15,3 / 17,9 studs | safe, avance 3,5 / 8,5 |
| 3 actuel | 300 | safe, avance 11,3 / 13,6 | attrapé à 57 / 27 |
| 4 actuel | 455 | safe, avance 10,7 / 13,3 | attrapé à 123 / 82 |
| 5 actuel | 631 | safe, avance 10,6 / 13,6 | attrapé à 197 / 141 |
| 6 actuel | 831 | safe, avance 15,8 / 19,8 | attrapé à 221 / 128 |

**Lecture** : le rapprochement est un nombre de studs par seconde ; plus le trajet est long, plus le vigile gagne de terrain. Sur la carte actuelle, le coefficient 15 donne à peu près la sensation visée partout (0,75 × arrive avec 10 à 20 studs d'avance ; 0,5 × attrapé), sauf la zone 2, trop courte (0,5 × arrive en safe) et les zones 5 et 6, où 0,5 × est attrapé loin de la safe. Avec les longueurs V1, 0,75 × est attrapé dans toutes les zones, et de plus en plus loin de la safe (zone 6 : à environ un tiers du trajet restant). Écart le plus fort à la sensation visée : zone 6 en V1.

## Play ciblé, zone 6 de la carte actuelle, 0,5 × (01/12, soir)

Rampe activée en zones 3 et 6 sur le DEV (e21ceea2, Gain 15). Vitrines de la zone 6 ramenées à 1 PV pour ce seul Play (attribut `LiveEventWindowHealth`, retiré après), Speed posée à 0,5 × par le relevé puis rendue. Relevés : `mesure-2026-12-01-DEV-zone6-rampe.csv` (un relevé sur trois, et les derniers).

- **Départ du vigile** : à **15,5 studs** du porteur (plus près que les 30 et 60 simulés), parti à 1,08 s.
- **Rampe** : à 1,13 s, écart estimé 41,0 (D = 43,7), après 33,6 studs de course, 789 studs de la safe à vol d'oiseau ; vigile à 94,87 = marche 87,37 + 7,5 (exact).
- **Capture** : à 7,83 s, après 612,5 studs de course, à **229,5 studs de la safe** à vol d'oiseau (~73 % du trajet fait).
- **Modèle** : 221 studs (vigile à 30) et 128 (à 60) annoncés. Avec le départ réel (15,5), il donne 146 ou 401 studs selon l'instant où le porteur démarre (0,8 ou 1,1 s) : très sensible quand le vigile part dans D. Rapprochement réel : l'écart estimé baisse de 41,0 à 1,7 en 6,6 s, **≈ 6 studs/s pour 7,5 visés** (même écart en zone 3 : ≈ 6) ; le porteur court un peu plus vite que sa marche (vitesse reçue 86 à 92 pour 87,4), le modèle surestime donc le rapprochement d'environ 20 %.
- Écart à la sensation visée (0,5 × attrapé près de la safe) : capture à ~230 studs de la safe, environ 2,6 s avant l'arrivée.

## Zone 6 : le panneau = minimum d'une fuite propre (décision de Cantin, 01/12, soir ; sans nouveau Play)

Décision : à 1 ×, une bonne fuite atteint la safe pendant que le vigile revient progressivement, tout près de capturer ; à 0,75 ×, capture avant la safe ; à 0,5 ×, capture nettement plus tôt que le vol de référence (229,5 studs). Zone 3 inchangée (rampe fixe 15 × (1 − r)).

**Pourquoi pas un rapprochement fixe** : calé à 1 × sur le vol de référence, il dépend presque entièrement de l'endroit où le vigile apparaît (vigile à 15,5 : capture ; à 30 : +8 à +15 studs ; à 60 : +13 à +19). **Réglage d'essai retenu : marge visée** (`Chase.V3.Ramp.Margin[6] = { AtPanel = 3.8, Slope = 120 }`, Guard/ChaseRamp, `SafeZone.Distance`) : après le déclenchement, le vigile règle son rapprochement pour arriver à 3,8 − 120 × (1 − r) studs d'écart au bord de la safe, recalculé à chaque pas.

**Simulation** (`py -I -X utf8 tools/ironix/poursuite/rampe-zone6.py` ; trajet du vol de référence, 842 studs ; vigile parti à 15,5 (le vol), 30 ou 60 studs ; porteur parti à 0,8 ou 1,1 s ; rapprochement réel = 0,8 × visé, mesuré en zones 3 et 6). Équipement de zone 6 pour le tapis : niveau 25 (6 × 2^24 = 100,7 M de Speed par seconde, table 2) et trail Hyperspace × 12, sans potion ni bulles.

| Cas | Départ du vol de référence (vigile à 15,5) | Tous les départs simulés |
| --- | --- | --- |
| 0,5 × | attrapé à 463 studs de la safe | attrapé à 297 à 463 |
| 0,75 × | attrapé à 313 studs | attrapé à 185 à 313 |
| 1 × | safe, écart 5,2 (2,2 au-delà de la portée 3) | safe, 5,2 à 6,2 |
| 1 × + 30 s de tapis (r = 1,0012) | safe, 5,3 | safe, 5,3 à 6,4 |
| 1 × + 60 s de tapis (r = 1,0024) | safe, 5,5 | safe, 5,5 à 6,5 |

**À signaler avant de toucher à l'économie** : une minute de tapis au niveau 25 avec Hyperspace ne donne que +0,24 % de Speed au panneau de zone 6 (3×10^13), soit +0,006 stud/s de marche ; la marge à 1 × ne bouge que de ~0,3 stud (par la pente au-dessus du panneau), pas par la marche.

### Play de Cantin, zone 6, réglage gardé (01/12, soir) — ressenti « nickel »

Vrais vols (vitrines à 1 PV pour ce Play, Speed posée par le relevé, rendue après chaque vol ; lignes `LABM` de la sortie de Studio).

| Vol | Départ du vigile | Rampe | Fin | Simulé |
| --- | --- | --- | --- | --- |
| 1 × | à 24,1 studs, parti à 1,06 s | 1,19 s, écart estimé 30,5, 799 studs de la safe | **safe à 10,55 s**, écart estimé mini 5,4 (2,4 au-delà de la portée) | 5,2 à 6,2 |
| 0,75 × | à 38,4 studs, parti à 1,07 s | 1,87 s, écart 35,7, 797 studs | **attrapé à 346 studs de la safe** (7,56 s) | 185 à 313 |
| 0,5 × | à 53,1 studs, parti à 1,12 s | 4,40 s (approche longue), écart 45,6, 521 studs | **attrapé à 244 studs de la safe** (7,61 s) | 297 à 463 |

À noter : à 0,5 ×, la rampe n'a démarré qu'à 4,40 s (vigile parti loin, 310 studs déjà courus) ; capture à 244 studs, à peine plus tôt que le vol de référence (229,5). Le reste colle à la simulation (1 × de justesse, 0,75 × attrapé avant).
