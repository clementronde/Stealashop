# Luck additive (règle B) : progression des joueurs payants (Cantin, 18/12 nuit)

Simulation légère, lecture seule (rien dans `src/`). Base `main` `b4e4b567`. Script : `tools/ironix/equilibrage/sim-v1/etudes/luck-1812/PROG-payants/` (`GRAINES=101 bash run-PROG.sh`) : simulateur sim-v1 (joueur moyen, deux sessions de 45 min par jour, hors ligne payé), vrais modules ; seul le tirage d'un colis volé est remplacé : **PROD** = modules publiés (comme le modèle PUB de `S-temps`), **ADD-B** = règle B d'`ADDITIF.md` section 3 (rareté, poids, mutations, rayons ×Server^1,1 sur 2 crans). CSV : `PROGRESSION-PAYANTS.csv` (zone par zone), `PROGRESSION-PAYANTS-arbre.csv` (fin de l'arbre).

Contrôle : ADD-B gratuit retrouve les temps déjà publiés de P3 (zone 6 : 21 h 41 à 0/4, 21 h 46 réussite moyenne, 18 h 23 à 4/4 ; `S-temps.csv` : 21 h 46 / 21 h 02 / 18 h 21).

## Résultat (médianes sur 101 parties, temps de jeu)

| Profil (réussite moyenne au crochetage) | Zone 6 atteinte PROD → ADD-B | Arbre fini PROD → ADD-B | Durée de la zone 2 | Durées zones 4 / 5 / 6 (ADD-B) |
| --- | --- | --- | --- | --- |
| Gratuit 0/4 | 27 h 01 → 21 h 41 | 262 h → 152 h | 38 → 37 min | 1 h 05 / 4 h 33 / 15 h 00 |
| Gratuit, réussite moyenne | 22 h 32 → 21 h 46 | 145 h → 118 h | 36 → 35 min | 1 h 10 / 4 h 16 / 15 h 29 |
| Gratuit 4/4 | 19 h 11 → 18 h 23 | 95 h → 105 h | 30 → 32 min | 1 h 02 / 4 h 22 / 12 h 45 |
| Gamepass ×2 | 18 h 53 → 15 h 37 | 71 h → 53 h | 33 → 27 min | 1 h 01 / 3 h 42 / 10 h 21 |
| ×3 Luck en continu | 16 h 21 → 13 h 31 | 46 h → 36 h | 26 → 23 min | 56 min / 3 h 32 / 8 h 25 |
| Server ×8 30 min à l'entrée de la zone 2 | 22 h 41 → 21 h 21 | 144 h → 117 h | **10 → 10 min** | 1 h 11 / 4 h 42 / 15 h 11 |
| Server ×8 30 min à l'entrée des zones 4, 5, 6 | 14 h 31 → **10 h 42** | 119 h → **72 h** | 36 → 35 min | 1 h 10 / **1 h 50 / 6 h 49** (PROD 1 h 06 / 2 h 15 / 9 h 44) |
| Server ×8 en continu (racheté) | 8 h 31 → 7 h 16 | 11 h 00 → 8 h 45 | 11 → 7 min | 32 min / 1 h 44 / 4 h 40 |
| Tout-achat (×2 + ×3 + Server ×8 continu) | 7 h 16 → 6 h 54 | 8 h 12 → 7 h 48 | 6 → 6 min | 30 min / 1 h 26 / 4 h 33 |
| Tout-achat + Luck Rush continu | 6 h 06 → 6 h 38 | 6 h 25 → 7 h 18 | 6 → 6 min | 30 min / 1 h 24 / 4 h 24 |

## Lecture

- **Pas de raccourcissement problématique.** Aucun profil payant ne va plus vite que ce que la PROD permet déjà : le plancher (tout-achat, ×8 en continu) reste à 6 h 30 – 7 h de jeu jusqu'à la zone 6, comme en PROD, et les gros cumuls (Luck Rush) vont même un peu moins vite (addition).
- **Zone 2 sous ×8** : franchie en 10 min au lieu de 35, mais **exactement comme en PROD** (le temps de la zone 2 est surtout la vitesse et le prix du kit ; les rayons généreux de la zone 2 ne changent rien au-delà). Le temps total n'en est pas changé (21 h 21).
- **Zones 4 à 6 sous ×8 (30 min à chaque entrée)** : c'est le plus gros écart : zone 6 atteinte en 10 h 42 au lieu de 14 h 31 (−26 %), arbre fini en 72 h au lieu de 119 h (−39 %). Trois achats de 99 R$ font gagner environ 4 h sur le chemin de la zone 6 : un vrai effet d'achat, sans rendre la suite triviale (la zone 6 dure encore 6 h 49). À surveiller avec les données réelles, pas bloquant.
- **Achats personnels** : ×3 Luck et gamepass ×2 gagnent 15 à 20 % sur la PROD (×3 continu : 13 h 31 au lieu de 16 h 21) : conséquence validée (mutations des achats personnels).
- Le joueur gratuit à 0/4 / sans compétence va plus vite qu'en PROD à 0/4 (le recalage PROD pénalisait), comme P3 validée.

## Hypothèses et limites

- Crochetage « réussite moyenne » = hypothèse niveau 1 des études (85 / 70 / 50 / 30 %), pas une mesure. Joueur moyen de sim-v1 ; débutant non simulé.
- Server Luck appliquée aux rayons au moment du braquage (dans le jeu, les rayons se regarnissent à la nuit : léger avantage donné ici au ×8). Fenêtres de 30 min en temps de jeu, ouvertes au premier colis de la zone.
- « Arbre fini » : les 28 niveaux codés hors renaissance, achetés dès qu'un niveau coûte au plus 300 s de revenu (règle des études du 12/12) ; renaissance et armes intermédiaires non simulées ; les effets de l'arbre sur le revenu ne sont pas simulés.
- Règle B simulée d'après l'étude (exposants V0 1,1 et 0,5), pas le code en cours d'implémentation.
