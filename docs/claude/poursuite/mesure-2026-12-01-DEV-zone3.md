# Mesure de la poursuite, option A, zone 3 (DEV, 01/12/2026)

**Comment** : Cantin a joué 4 vrais vols en zone 3 sur le DEV (vitrine cassée, entrée, colis ouvert, sortie, course vers la zone safe). Le script `tools/ironix/lab/poursuite-mesure.luau`, posé pendant son Play, n'a rien déplacé : il a seulement posé sa Speed à 0,5 / 0,9 / 1 / 1,1 × le panneau le temps de chaque portage (rendue à la fin de chacun, vérifié) et relevé 10 fois par seconde côté serveur.

**Configuration lue sur le serveur** : place 131580149465482 (DEV, main 687fd688 pour le code), poursuite V3 allumée, `Chase.V3.PanelBase` vrai (option A) ; zone 3 : panneau 1 600 000 de Speed, base du vigile = marche d'un porteur au panneau = **50,348 studs/s** ; D = max(24 ; 0,5 s × marche) ; départ du vigile 1 s après la prise ; capture à 4 studs ; retard estimé (ClientView.Lag) 0,34 s.

| Vol | Multiple | Marche du porteur (objet en main) | Marche − base | Fin d'approche | Écart estimé ensuite | Fin |
| --- | --- | --- | --- | --- | --- | --- |
| n1 | 0,5 × | 48,750 | −1,598 | 4,40 s (25,2) | baisse de 25,2 à 21,3 en 2,6 s (≈ 1,5 stud/s) | zone safe à 7,37 s |
| n2 | 0,9 × | 50,105 | −0,243 | 1,11 s (le vigile est parti tout près) | 25,9 → 24,7, quasi stable | zone safe à 6,95 s |
| n3 | 1 × | 50,348 | 0 | 3,11 s (26,1) | reste à D (25,2) | zone safe atteinte (3,3 studs : portage fini « inventaire plein ») à 7,27 s |
| n4 | 1,1 × | 50,568 | +0,220 | 1,45 s (25,3) | reste à D (25,3 à 25,7), le vigile accélère juste assez | zone safe à 6,98 s |

**Ce que ça montre**
1. **L'option A fait ce qui était prévu** : sous le panneau, l'écart baisse de (base − marche) studs par seconde ; au panneau et au-dessus, il reste à D.
2. **Mais la différence entre 0,5 × et 1 × le panneau est minuscule** : avec l'économie du DEV (table 2), la marche suit le logarithme de la Speed. Diviser la Speed par deux n'enlève que 1,6 stud/s (3 %). Sur le trajet réel de la zone 3 (~265 studs, ~7 s), un joueur à 0,5 × le panneau ne perd qu'environ 4 studs d'écart : il arrive en zone safe sans être attrapé.
3. Côté serveur, le vigile se tient à ~8 studs de la copie du porteur (écart reçu), soit ~25 studs (D) de la position estimée chez le joueur (copie + vitesse × 0,34 s).

**Fichiers** : relevés `mesure-2026-12-01-DEV-zone3.csv` (n1 en entier à 10 Hz, n2 à n4 allégés, un relevé sur 2 à 4 en croisière ; colonnes : t depuis la prise, phase, écart reçu, écart estimé, D, marche demandée au vigile, vitesse réelle du vigile, marche du porteur, vitesse reçue du porteur, retard, distance à plat jusqu'à la zone safe).

## Analyse et simulation (01/12, proposition, rien dans le jeu)

Script : `py -I -X utf8 tools/ironix/poursuite/traces-zone3.py` (lit ce CSV ; relevés complets des 4 vols depuis cette version).

- **Capture (code)** : en V3 avec ClientView (DEV), capture quand la place du vigile **vue par le joueur** (sa position 0,34 s plus tôt, `ClientView.Seen`) est à **3 studs** au plus (`Chase.ClientView.ContactReach`, DEV ; 4 en PROD) de la copie reçue du porteur, avec ligne de vue (`CatchReach.CanTouch`) ; ou quand ils se croisent à portée (`_LawCross`) ; ou porteur coincé (`StuckCatch`). En ligne droite, cet écart vu ≈ l'**écart estimé** (≈ 25 studs en croisière), pas l'écart reçu côté serveur (≈ 8).
- **Vol 2 à 1,45 s** : écart reçu 2,7, estimé 19,3. Le vigile est parti à 11,6 studs d'un porteur encore presque arrêté ; le porteur accélère (52 studs/s reçus), sa copie sur le serveur a 0,34 s de retard, donc sur son écran il est ~17,7 studs devant elle. Le vigile vu (0,34 s plus tôt) est à ~19 studs : pas de capture, c'est voulu (a416).
- **1re arrivée à D et croisière stable** : vol 1 : croisière stable (vigile à sa base) dès 3,64 s, écart 26,4, puis l'écart passe sous D+1 à 4,40 s sans changement de régime ; vol 2 : vigile parti dans D, croisière à 2,01 s ; vol 3 : les deux à 3,11 s ; vol 4 : D atteinte à 1,45 s, puis le vigile ralentit en sortant du magasin (4,7 studs/s à 1,80 s), l'écart rouvre à 39,7, croisière stable seulement à 3,76 s.
- **Simulation** (après le début de la croisière stable, rapprochement monté en 1 s, capture à 3 studs d'écart vu) : actuel, personne n'est attrapé, même à 0,25 ×. Variante linéaire 15 × (1 − r) ou quadratique 30 × (1 − r)², r = Speed affichée / panneau, sous 1 × et hors zone 1 : 0,9 × arrive en safe (écart restant 19,5 à 25,5) ; 0,5 × attrapé à 6 studs de la safe (croisière tardive) ou 72 studs avant (croisière tôt). Valeur à arbitrer après essai.
