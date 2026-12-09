# Prix en Robux des armes et des trails, V0 (à valider par Clément)

**Méthode.** (1) Un prix par objet, qui monte avec le rang, pris dans l'échelle 19, 29, 49, 79, 99, 149, 199, 299 (deux objets voisins partagent parfois le même prix, l'échelle n'a que 8 marches pour 14 objets par famille). (2) Les 7 premiers rangs de chaque famille (zones 1 et 2, quelques minutes de jeu chacun) ne sont pas vendus en Robux. (3) Plafond 299, sous le gamepass le plus cher de L-401 (Hydraulic Gloves 499) ; les trails démarrent un cran plus haut que les armes, car ils donnent de la vitesse comme les gamepasses ×2 Speed (49) et ×4 Training (149).

Prix en argent du jeu : table 2 « poids V2 » (celle de l'économie V1 testée), lue dans `Config/Economy` ; la table 1 de `Tools.luau` est ancienne. Armes : 21 en tout (Fists gratuit, non listé), trails : 21 (5 d'avant + 16 de L-661).

## Armes (`Config/Tools`)

| Objet | Type | Ordre/rang | Prix en argent du jeu | Prix Robux V0 | Pourquoi | OK ? (Clément) |
|---|---|---|---|---|---|---|
| Plunger | Arme | 2 (zone 1) | 110 $ | non vendu | Zone 1, quelques minutes de jeu | |
| Frying Pan | Arme | 3 (zone 1) | 190 $ | non vendu | Zone 1, quelques minutes de jeu | |
| Wrench | Arme | 4 (zone 2) | 400 $ | non vendu | Zone 2, début de partie | |
| Machete | Arme | 5 (zone 2) | 2,7 K$ | non vendu | Zone 2, moins d'une demi-heure | |
| Tiki Club | Arme | 6 (zone 2) | 28 K$ | non vendu | Zone 2, se gagne vite | |
| Stone Axe | Arme | 7 (zone 2) | 210 K$ | non vendu | Dernière arme de la zone 2 | |
| Crowbar | Arme | 8 (zone 3) | 1,9 M$ | 19 | Première arme vendue : prix d'entrée, comme Open Now 19 | |
| Shovel | Arme | 9 (zone 3) | 2,2 M$ | 29 | Marche au-dessus | |
| Cactus Club | Arme | 10 (zone 3) | 7,6 M$ | 29 | Même palier que la Pelle, écart faible | |
| Pickaxe | Arme | 11 (zone 3) | 18 M$ | 49 | Arme lourde, en ligne avec ×2 Speed (49) | |
| Ship Oar | Arme | 12 (zone 3) | 62 M$ | 49 | Même palier | |
| Hammer | Arme | 13 (zone 4) | 210 M$ | 79 | Début de zone 4, un cran au-dessus (Starter Pack 99 le contient déjà) | |
| Anchor | Arme | 14 (zone 4) | 7,1 B$ | 79 | Même palier | |
| Ice Pick | Arme | 15 (zone 4) | 84 B$ | 99 | Fin de zone 4 | |
| Sledgehammer | Arme | 16 (zone 5) | 1,1 T$ | 99 | Kit de la zone 5 | |
| Fire Axe | Arme | 17 (zone 5) | 800 T$ | 149 | Palier de ×4 Training (149) | |
| Obsidian Axe | Arme | 18 (zone 5) | 2,2 Qa$ | 149 | Fin de zone 5 | |
| Angle Grinder | Arme | 19 (zone 6) | 6 Qa$ | 199 | Kit de la zone 6 | |
| Chainsaw | Arme | 20 (zone 6) | 23 Qa$ | 299 | Zone 6 solo, environ 4 h après la Grinder | |
| Magma Hammer | Arme | 21 (zone 6) | 90 Qa$ | 299 | Arme la plus forte, plafonnée à 299 (voir « Points douteux ») | |

## Trails (`Config/Cosmetics`)

| Objet | Type | Ordre/rang | Prix en argent du jeu | Prix Robux V0 | Pourquoi | OK ? (Clément) |
|---|---|---|---|---|---|---|
| Sweat (×1,5) | Trail | 1 (zone 1) | 40 $ | non vendu | Zone 1, quelques minutes | |
| Dust (×2) | Trail | 2 (zone 1-2) | 100 $ | non vendu | Premier trail, quelques minutes | |
| Confetti (×2,2) | Trail | 3 (zone 1) | 270 $ | non vendu | Zone 1 | |
| Foam (×2,3) | Trail | 4 (zone 2) | 720 $ | non vendu | Zone 2 | |
| Ink (×2,5) | Trail | 5 (zone 2) | 1,9 K$ | non vendu | Zone 2 | |
| Coins (×2,6) | Trail | 6 (zone 2) | 5,2 K$ | non vendu | Zone 2 | |
| Sand (×2,8) | Trail | 7 (zone 2) | 28 K$ | non vendu | Fin de zone 2 | |
| Wind (×3) | Trail | 8 (zone 3) | 74 K$ | 49 | Premier trail vendu ; ×3 vitesse, au niveau de ×2 Speed (49) | |
| Snow (×3,3) | Trail | 9 (zone 3) | 180 K$ | 49 | Même palier | |
| Footprints (×3,7) | Trail | 10 (zone 3) | 720 K$ | 79 | Marche au-dessus | |
| Candy Cane (×4) | Trail | 11 (zone 3) | 1,4 M$ | 79 | ×4, comme le gamepass ×4 Training (149) : voir points douteux | |
| Aurora (×4,5) | Trail | 12 (zone 3) | 1,8 M$ | 99 | Fin de zone 3 | |
| Turbo (×5) | Trail | 13 (zone 4) | 2,4 M$ | 99 | Début de zone 4 | |
| Lightning (×6) | Trail | 14 (zone 4) | 30 M$ | 149 | Palier de ×4 Training (149) | |
| Rainbow (×7) | Trail | 15 (zone 4) | 550 M$ | 149 | Fin de zone 4 | |
| Comet (×8) | Trail | 16 (zone 5) | 31 B$ | 199 | Zone 5 | |
| Lava (×10) | Trail | 17 (zone 5) | 1,5 T$ | 199 | Zone 5 | |
| Hyperspace (×12) | Trail | 18 (zone 6) | 110 T$ | 199 | Début de zone 6 | |
| Galaxy (×16) | Trail | 19 (zone 6) | 300 T$ | 299 | Zone 6 | |
| Phoenix (×20) | Trail | 20 (zone 6) | 1,1 Qa$ | 299 | Zone 6, plafond | |
| Black Hole (×25) | Trail | 21 (zone 6) | 4,4 Qa$ | 299 | Trail le plus fort, plafond | |

## Points douteux (à trancher par Clément)

- **Trop bas pour le temps gagné** : Magma Hammer (299 R$, environ 12 h de jeu sautées, alors que 12 Hours of Cash vaut 699) ; Chainsaw (environ 4 h pour 299, contre 3 h de cash à 249, acceptable). Proposition : Magma Hammer à 499, avec la raison écrite « la plus forte arme, 12 h de jeu » (dépasse alors Hydraulic Gloves, qui est dans la même zone).
- **Trails face aux gamepasses de vitesse** : les trails vont de ×3 à ×25 pour 49 à 299, quand ×2 Speed coûte 49 et ×4 Training 149 (les paliers ×8 à ×64 du code vont de 299 à 1 299). Un trail ×4 à 79 coûte moins qu'un ×4 Training. À vérifier : les trails se cumulent-ils avec les gamepasses ? Si oui, Candy Cane à 79 est trop bas.
- **Hydraulic Gloves (499, outil exclusif 1,5 × le meilleur outil)** : devient moins attractif que la Magma Hammer à 299. À revoir en même temps.
- Les prix sont des prix de secours ; le vrai prix est celui du Creator Hub. Aucune de ces offres n'existe encore, rien n'est branché.
