# État actuel du jeu, côté visuel (25/12/2026, 22 h)

Tenu par le Chef de projet. Une ligne change quand un fait change ; le détail est dans la liaison (`L-`), les tâches (`docs/claude/taches/`) et le journal de Studio. L'état du jeu qui fait foi reste la section 0 du doc partagé ; les valeurs, `Config` sur origin/main.
Sources : journal de Studio jusqu'à **DEV v3042**, liaison sur origin/main (30b4de00), note de reprise. « Posé » = écrit au journal de Studio, pas forcément vu en Play. Les règles de livraison des 16 et 17/12 sont dans `passation-PM.md`.

`P/` = `StealAShop-Art/A_VOIR_AU_REVEIL_2026-12-22/_pas_encore/`

## Mise en ligne
- **PROD** : version du 20/12 (`47120c77`), rien publié depuis. **Aucun modèle ni écran à fabriquer ne bloque.**
- **Bloque** : essais T-902, T-904 et T-913, puis le « oui, publie » de Cantin ; les écrans neufs dont l'interrupteur PROD est éteint (L-1056 ; le plus grave : `ExclusiveCrateFive` avec la boutique v38) ; une ligne rouge à nous au ContractChecker, `UI_Index.ZonePanel` (L-930).
- **À faire de notre côté** : aucune pose dans le DEV pendant la copie, heure à convenir avec Cantin.
- ContractChecker du DEV : 13 / 247 / 31. Les 12 autres rouges sont les animations des ouvriers, côté code.

## Map
- **Fait et validé** : zones 1 à 6 dans la vraie map ; zone 6 Grèce refaite (v2913 et v2919, L-1031) ; zones 7 à 12 dans `ServerStorage/_ZonesAVenir`, ouvertes au DEV, éteintes en PROD (L-1028) ; aucune porte sur les 24 magasins (v3042). Décors des côtés posés : zone 8 (v3035), zone 11 (v3038).
- **Validé en 3D, pas encore posé** : décors des zones 2, 6, 7, 10 et 12, et dos réparé du château. Lots prêts, commande de publication pas encore lancée par Clément. La zone 2 se pose avec ou après Noël : le repaire dépasse sur un magasin de la zone 3.
- **Attend Clément** : décors des zones 3 (Noël) et 5 (Espace) ; zone 4, versions A et B demandées après le refus des arches ; panneau roux du mammouth ; affiches de Noël à 3 panneaux.
- **Règle du 25/12** : du relief seulement derrière les boutiques, là où c'est vide. Zone 1 : rien. Zone 9 : ne pas toucher.
- **Manque** : un passage à pied derrière les zones 5 et 6 (murs v2934 et v3019).

## Objets, armes, vigiles
- **Fait** : 208 objets livrés sur 215 (relevé du 24/12) ; vigiles des zones 7 à 12 (v2937) ; 14 armes des zones 7 à 12 (v3041, L-1034) ; BAT BAT (v3032) ; 8 derniers tapis (v2943).
- **Manque** : `Z9_LoupGeant` (3D finie, à publier) ; six créatures en dessin : sirène, princesse, cheval en armure, méduse, hippocampe, dragon de glace.
- **Attend Clément** : l'accord sur ces six dessins (aucune réponse trouvée), les passants des zones 7 à 12.

## Animations
- **Fait** : armes des zones 1 à 6 (v2838, v2839, v2990) ; 112 animations des 14 armes (v3041) ; home run court (v3016).
- **À voir en jeu** : les coups des 14 armes, le home run à deux.
- **Manque** : poings et ventouse en corps entier, `ClaimGift` (L-993, L-1034), à recompter au contrat.

## Ouverture des colis
- **En cours** : film entier envoyé à Clément le 25/12 (sans son). Règle : une ouverture se montre et se juge en entier.
- **Attend Clément** : son avis sur ce film.

## VFX
- **Fait** : 19 effets de coup `FX_Hit_*` (v2881) ; auras du grimoire et du Graal (v3007, L-1054) ; boule disco et volcan (v2956, L-1023) ; rayon de la vache (v3036).
- **En pause** : affichage « objet volé » (L-1007) ; ne rien reproposer sans référence de Clément.
- **Manque** : pétales du Japon, essai au LAB ; dôme du bouclier, validé, attend les produits Robux (L-981).

## Sons
- **Fait** : trois sons de l'écran de chargement (v3010).
- **Attend Clément** : « go sons » pour la séance d'écoute au LAB (32 sons prêts) ; accord pour télécharger 5 packs CC0 (1,2 Go).
- **Manque** : les sons de L-1057 ; les 4 sons du tuto. Rien sous 9/10 n'est envoyé ; aucun de ces sons n'a été jugé à l'oreille.

## UI
- **Posé au DEV** : boutique v38 (v2980), panneau du hub à 5 cases (v2947), barre de zone v9 (v2985), alarme en panne (v2996), boutiques Cash et Speed (v3010), boutique braquée (v3016), entrées de zone (v3024), événements (v3031, v3037), panneau admin v16 éteint (v3007).
- **Attend Clément** : écran du Hoverboard en fin de tuto (`P/hoverboard_fin_tuto/`) ; Index v20, choix 1 ou 2 (`P/index_v20/`) ; bouton E (`P/bouton_E/`) ; écran « avant de partir », A, B ou C (`P/avant_de_partir/`) ; BAT BAT frappe-t-elle les joueurs ?
- **Manque** : passe téléphone (L-964), `UI_TruckGuide` (L-1029), sections Mega et titres de la semaine de l'admin (L-1055), serrurier (L-1046), paliers 2, 4 et 5 des nuits (L-1043).

## Tests en jeu pour Clément
T-920 (zones 7 à 11), barre de zone, entrées de zone, disco et volcan, cartes Unlocked. T-904 et la boutique braquée se jouent à deux avec Cantin.
