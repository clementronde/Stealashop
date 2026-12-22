# Passants : virages, vitesse par modèle, gestes (L-1008 point 2, 22/12)

Statut : Codé · Vérifié auto. Rien poussé, aucun Play lancé. Base 5539d340.
Interrupteur : `PasserbyLife2212` true / true. Valeurs V0 : `Config/Passerby.Life`.

## Ce qui change
1. **Virages** : à 6 studs d'un coin, le passant suit une courbe de 4 points et retrouve le tronçon 6 studs après. Les courbes sont calculées une fois au démarrage du serveur, pour toute la zone. Elles restent à l'intérieur du coin. S'il y a quelque chose de solide et de fixe à moins de 2 studs de la courbe, le coin reste sec, comme avant. Un demi-tour tiré au sort se fait toujours sur place.
2. **Vitesse du modèle** : attributs `WalkSpeed` et `WalkAnimSpeed`, bornés entre 1,5 et 10 studs/s. Absents ou illisibles : 5, comme avant. L'allure variée (de -36 % à +44 %) s'applique par-dessus, et la vitesse de lecture suit.
3. **Gestes** : à chaque arrêt, une des `Pause_*` publiées du modèle, au hasard ; aucune : `Idle`. Un arrêt avec geste dure au moins 2,5 s. Un coup, une casse, la nuit ou la coupure de l'interrupteur arrêtent le geste et cachent `Phone`.
4. **Regard** : `Pause_Window` se tourne vers la vitrine la plus proche de la zone. `Pause_Wave` n'est possible qu'avec un joueur à 15 studs au plus, vers qui il se tourne.

**À savoir** : les virages arrondis valent pour tous les passants, modèles actuels compris (sinon rien ne changerait avant les prochains modèles). Pour un modèle sans rien de neuf, vitesses, arrêts et animations ne changent pas ; sur un circuit sans coin, sa balade est la même au pas près.

## Map, lue dans le DEV en Edit (aucune écriture)
- Circuits des zones 1 à 6 : rectangles à |z| 52, vitrines à |z| 63,6 à 64,5, eau de la zone 2 à partir de |z| 64. Les courbes vont vers la rue, donc à l'opposé des façades et de l'eau.
- Le contrôle du code, rejoué sur la vraie map : 23 coins sur 24 (zones 1 à 6) sont libres. Le 24e, en zone 1 (124 / 52), a un panneau solide dans la courbe (`Chaussee_Marquage/Panneau_Chantier`, 118,8 / 52) : il reste sec.
- Déjà vrai avant ce lot : ce panneau est posé sur le tronçon droit du circuit. Les passants (et les témoins, même circuit) peuvent buter dessus ; un passant bloqué 3 s vise le point suivant. Pas observé en jeu.
- Déjà vrai avant ce lot : en zone 2, le circuit passe dans la tour de sauvetage (`08_K2_N_x2894`, coin 280 / 52) et le ballon (`03_K8_N_x2717`, coin 196 / 52), sans collision. Les passants les traversent.

## Zones 3 à 12 (rien ajouté)
- **Zones 3 à 6** : leurs `WitnessPaths` existent dans le DEV (6 points chacune), contrairement au brief. Il manque les modèles `NPC_Passerby_Z<n>_<NN>` et une ligne par zone dans `Config/Passerby.Zones` (avec son interrupteur).
- **Zones 7 à 12** : aucun `WitnessPaths` dans la map. Il faut le circuit, les modèles et la ligne.

## Preuves
- Typecheck A/B : 28 / 1 des deux côtés, aucune différence.
- Coupé contre l'ancien code (5539d340) : même balade au pas près sur 700 s, 3 passants, mêmes tirages. Comparaison faite une fois à la main ; le banc compare ensuite coupé / neuf, coupé / ancien et circuit sans coin.
- Banc neuf `tools/ironix/bancs/passants2212-banc` : 116 vérifications, 0 échec. 6 passes (allumée, coupée, modèle ancien allumé et coupé, circuit sans coin allumé et coupé), 2 comparaisons de balade et 21 mutants, tous rouges. Lancé directement, faute de ligne au lanceur commun.
- Mesures : angle maximal d'un coup 40° dans les coins arrondis (99° avant) ; jamais plus de 1,94 stud du circuit (1,95 avant), 0,8 stud au plus du côté des façades.
- 16 bancs voisins sur le commit 71d41bde (`.lancements-bancs/20261222-225343-71d41bde`) : 13 verts (a705, npcfige, reseau2112, petitsmonde, a100, a269, witfb, nuitgel, a236, a240, a182, a442, a436). 3 rouges, avec les mêmes échecs que sur la base 5539d340 : a590 (8), foule1612 (15), a312 (15, contrat d'interface).
- Cause d'a590 et de 14 des 15 de foule1612, avant ce lot : ils coupent `CrowdVarietyDev` seul, or `CrowdVariety` vaut true depuis l'alignement DEV et PROD. Bancs à corriger, pas le jeu.

### Coût, par passant et par seconde (700 s simulées, un joueur à 52 studs)
| | Avant | Après, modèle ancien | Après, modèle neuf |
| --- | --- | --- | --- |
| Calculs de distance | 15,59 | 15,43 | 14,96 |
| Ordres de marche | 0,48 | 0,56 | 0,61 |
| Ordres d'animation | 0,48 | 0,48 | 0,58 |
| Rotations écrites | 0 | 0 | 0,19 |

Les rotations sont la seule écriture par image ajoutée : 0,4 s au début d'un `Pause_Window` ou d'un `Pause_Wave`, par le mécanisme qui sert déjà à regarder une vitrine frappée. Aucune boucle nouvelle. L'interrupteur est lu une fois par pas pour tous. Au démarrage du serveur seulement : environ 6 lectures de la map par coin et par sens.

## Reste à voir en jeu
Le rendu du virage (rayon, rythme) et la rotation avec le caddie : pas prouvables hors Studio. Pas de fiche de test, c'est du visuel.

## À poser par le chef
`src/shared/Contract/Attributes.luau`, dans la table `Attributes` :
```lua
	-- Passants (L-1008 point 2, 22/12) : facultatifs, posés sur le modèle NPC_Passerby_Z<n>_<NN>. WalkSpeed : sa vitesse de balade ;
	-- WalkAnimSpeed : la vitesse au sol pour laquelle sa Walk est faite. Studs/s ; hors bornes : ramenés aux bornes (Config/Passerby.Life).
	WalkSpeed = { Name = "WalkSpeed", Min = 1.5, Max = 10 },
	WalkAnimSpeed = { Name = "WalkAnimSpeed", Min = 1.5, Max = 10 },
```
Lanceur commun (fichier hors dépôt, pas touché), à la fin de `BANCS` :
```
	"passants2212:$REPO/tools/ironix/bancs/passants2212-banc/run.sh:$REPO" # 22/12 (L-1008 point 2) : virages, vitesses et gestes des passants
```

## Pour Clément (prêt à coller)
> **L-1008 point 2, passants : codé, pas encore publié.** Les passants prennent leurs virages en arrondi, y compris ceux déjà en place. À poser de ton côté, dans `Assets/Passersby/Models/NPC_Passerby_Z<n>_<NN>` : (1) sur le modèle, les attributs nombre `WalkSpeed` et `WalkAnimSpeed`, toujours les deux ensemble (3 et 3 pour le flâneur, 8 et 8 pour le pressé, 3,75 et 3,75 pour l'enfant à 0,75) ; le code fait varier l'allure autour et adapte la lecture de `Walk`. (2) Dans `Animations`, `Pause_Window`, `Pause_Phone`, `Pause_Wave`, celles que tu veux pour ce modèle : une est tirée à chaque arrêt, sinon `Idle`. Un arrêt dure de 2,5 à 8 s, donc une boucle de 5 s peut être coupée en route. (3) `Phone` : une seule pièce soudée à la main droite, livrée avec `Transparency = 1`, sans Decal ni SurfaceGui (ils resteraient visibles) ; le code la montre seulement pendant `Pause_Phone`. (4) Pour un passant à caddie, les gestes doivent garder les mains sur la poignée ou laisser le caddie devant lui : il tourne avec le corps. (5) Le pas de côté du pirate (1 stud) et le zigzag tiennent : l'eau est à 12 studs du circuit. En revanche, en zone 2, le circuit passe dans la tour de sauvetage (coin 280 / 52) et dans le ballon (coin 196 / 52), et en zone 1 dans le panneau de chantier (`Chaussee_Marquage/Panneau_Chantier`, 118,8 / 52), solide, sur lequel les passants peuvent buter et qui empêche l'arrondi de ce coin : décale ces objets, ou les points du circuit. (6) Zones 3 à 6 : les circuits existent déjà, il ne manque que les modèles. Zones 7 à 12 : il faut aussi leurs `WitnessPaths`.
