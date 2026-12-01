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
