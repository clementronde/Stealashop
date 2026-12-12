# Plan de rattrapage d'après les 2 jeux d'œufs (BENCH-OEUFS, 12/12)

Fusion de deux analyses :
- celle de l'analyste vidéo : `Analyse_video_1.md`, `Analyse_video_2.md` et `Comparaison_avec_Steal_a_Shop.md` ;
- celle de ChatGPT 6.3 « moyen » : `ChatGPT_analyse_complete.md`, avec la note critique de l'agent DA en tête.

Demande de Clément : les deux jeux sont « bien meilleurs que nous », sur les SFX, les VFX, les animations et l'envie d'ouvrir des œufs. On reprend leurs idées sans hésiter, mais **jamais leurs fichiers** : les sons sont pris dans la bibliothèque Roblox (le même s'il y est, sinon le plus proche), les VFX sont refaits chez nous en 3D natif.

## Notre note

| Domaine | Analyste | ChatGPT | Retenu |
| --- | --- | --- | --- |
| Sons | 3 | 5 (sans avoir entendu le jeu) | **3**, notre plus gros retard |
| Récompenses du jour | 4 | 5,5 | 4 |
| Cadeaux gratuits | 4 | 7 | 5 |
| Tuto | 5 | 5 | 5 |
| Index | 5 | 5,5 | 5 |
| Améliorations et tapis | 5 | 5,5 | 5 |
| VFX | 5 | 6,5 | 5 |
| Poursuite et vigile | 6 | 5,5 | 6 |
| Ouverture | 6 | 7 | 6 (l'essai 4 n'est pas dans le jeu) |
| Armes | 6 | 5,5 | 6 |
| Objets et présentoirs | 6 | 6 | 6 |
| HUD | 6 | 6,5 | 6 |
| Animations d'UI | 6 | — | 6 |
| Boutique | 7 | 7,5 | 7 |

Note globale : environ **5,5 à 6 sur 10**, contre 7,5 à 8,5 pour les deux jeux. ChatGPT vise 8,5, une cible qu'il juge atteignable. Ses notes sont généreuses : elles servent à repérer les écarts, pas à décider.

## Le plan, par effet attendu

### A. La première minute (code de Cantin + nos visuels)
Repère : le jeu 1, qui enchaîne en 60 s le vol, le danger, le retour, le dépôt, l'éclosion, le présentoir et le tapis. Objectifs mesurés (analytique, L-811) :

| Étape | Délai visé |
| --- | --- |
| Première action réussie | < 10 s |
| Premier colis ouvert | < 25 s |
| Objet mis en sécurité | < 40 s |
| Objet exposé | < 60 s |
| Deuxième vol commencé | < 90 s |

1. Dès l'apparition, la vitrine du Mini Mart est visible, la caméra est tournée vers elle, une seule consigne s'affiche, et aucune offre Robux.
2. Des chevrons au sol épais et animés, avec la distance qui baisse en continu (consignes écrites en haut, sans bouton « Next »).
3. Chaque coup sur la vitre a une réaction visible et un son. La vitre se fissure de plus en plus, puis casse avec un effet court (L-827, repère « SMASH! »).
4. Le premier colis se voit dès l'entrée, bien contrasté sur le rayon.
5. L'ouverture : voir le point C.
6. Le danger : un « ! » rouge au-dessus du vigile, une vignette rouge sur les bords qui suit la distance, le HUD réduit au strict nécessaire, et « RUN BACK TO SAFETY! » qui claque.
7. La fuite : une seule destination visible, la limite de la zone sûre écrite au sol (« SAFE ZONE »), une musique de poursuite courte, et une première fuite réussissable sans rien acheter.
8. La récompense : le danger disparaît, **un seul kaching** à la ligne de sécurité, « ITEM SECURED! » avec le nom et le revenu, et le présentoir où le poser.
9. Le dépôt : le socle vide est montré (repère au sol, L-826), l'objet s'y pose, le revenu apparaît et le compteur monte.
10. Le deuxième objectif : un deuxième vol tout proche, avec une amélioration à viser.

### B. Les sons, notre plus gros retard (nous : agent son ; Cantin : déclencheurs)
- **Un son pour chaque changement visible à l'écran** : ouverture et fermeture de fenêtre, onglet, achat, refus, palier, réclamer, nouveau dans l'index, verrou, alerte, sécurité…
- Une seule famille de clics, à hauteur fixe. On garde quand même la montée d'un cran par plaque de billets demandée par Clément (L-794).
- **Des états sonores** : hub, poursuite, zone sûre, révélation exceptionnelle. La musique est coupée ou baissée aux grands moments (ouverture rare, poursuite).
- Le tic du tapis est plafonné : on garde seulement le tic faible (L-809).
- Liste des sons et mots-clés de la bibliothèque Roblox : section son de `Analyse_video_*.md`, et 70 sons décrits par ChatGPT. Tout est à écouter dans Studio (Edit, AudioAnalyzer), puis à faire choisir par Clément à l'aveugle, sur des candidats numérotés.

### C. L'ouverture de l'essai 4 dans le jeu (Cantin, L-768, L-781, L-789)
- Les barres noires (8 % de l'écran, en 0,43 s) et le « 1 IN N » qui monte par rafales, en s'arrêtant à chaque palier.
- Les textes qui claquent (échelle 1,6 à 2,5 qui revient à 1 en 0,15 s), le flash, le roulis de la caméra.
- **C'est la caisse qui grandit**, en proportion de l'objet (L-789). La musique se coupe.
- Durées selon la rareté : environ 0,65 s pour un Commun, jusqu'à 3 s pour un Secret.

### D. Des récompenses qui se dévoilent (nous : UI-015 ; Cantin : le branchement)
- La carte tremble 0,3 s, grandit jusqu'à 2×, avec un soleil derrière, puis se retourne, et l'écran de butin s'affiche en plein écran.
- Le cadeau gratuit a son propre écran : un anneau qui tourne, deux étapes avec des flèches.

### E. L'Index (IDX-001, L-818)
- Des silhouettes pour les objets pas encore trouvés, et plus jamais de « 0/0 ».
- Une jauge par zone vers la prochaine récompense, et **un cadeau par zone terminée**.
- Un CLAIM par objet découvert, ou un « CLAIM ALL (N) ».

### F. Le HUD
- Des pastilles et des minuteurs sur les boutons validés : récompense prête, cadeau gratuit, événement.

### G. Les améliorations et les présentoirs
- Chaque amélioration s'écrit « avant ▷ après », et elle se voit dans le monde (le tapis qui change).
- Le panneau des présentoirs montre le revenu de chaque objet. Pas d'étiquette sur chaque objet exposé sans mesurer d'abord le coût en performances.

### H. Les animations d'UI
- Leurs fenêtres s'ouvrent en 0,1 à 0,2 s, les nôtres en 0,33 s, une valeur que Clément a validée. On essaie plus court seulement s'il le demande.

## Ce qu'on ne suit pas sans l'avis de Clément
- « Aura » : les auras sont retirées depuis le 07/12. Partout, lire « trail ».
- Les éclairages et le post-traitement globaux (ColorCorrection, Bloom, FOV) : `Lighting` est à Clément, et la DA validée ne bouge pas.
- Les paris de hasard payant (le gros jour 7 en jackpot, une mutation garantie payante).
- Aucune forme de leurs personnages : bras en tentacules, œufs, bonbons.

## Ce qui manque pour juger le son et le ressenti
ChatGPT et l'analyste n'ont vu que des images fixes de notre jeu, sans le son. Il faut :
1. trois minutes d'une partie neuve sur téléphone, avec le son ;
2. les ouvertures de colis du jeu publié ;
3. une fuite réussie et une fuite ratée ;
4. le dépôt puis le premier revenu.

Clément peut les filmer en PROD, comme ses vidéos de référence.
