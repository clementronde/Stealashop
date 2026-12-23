# Zone 7 (Japon) ouverte dans le DEV (L-1019, 23/12)

Base `01b94714`, `integration-2212` fusionnée (`06401f98`). Statut : **Codé · Vérifié auto**, pas joué. Rien poussé ; la place n'a été que lue. `Zone7 = false` (PROD), `Zone7Dev = true` (DEV, et aussi TEST et LAB, voir plus bas).

## Ce qui change au DEV
- On marche de la zone 6 à la zone 7, sur toute la largeur de la rue, et on braque SHOGUN'S ARMORY et NINE TAILS SHRINE.
- Au démarrage du serveur, avant tous les autres services, `ZoneMapService` déplace `ServerStorage/_ZonesAVenir/Zone_7` dans `Workspace/Map` et pose les tags écrits dans `TagsAPoser`. Écrit pour les zones 7 à 12 ; les zones 8 à 12 restent éteintes et ne bougent pas.
- **Fin de la zone 6** : `NextZoneWall`, `Collision_Fin` et `Bnd_Fin` n'ont pas de tag `MapEnd` ; le code les retrouve par leur nom. Le mur bleu part, les deux blocs invisibles gardent leurs côtés : seule la rue s'ouvre, on ne sort pas de la map par la jonction.
- **Fins du milieu** (L-1015) : zone 8 ouverte = `MapEnd_Z7` rangé ; seule la dernière zone vraiment posée garde sa fin.
- **Mur « NEW ZONE IN »** : celui de la zone 6 est rangé, il n'annonce donc plus la zone 7. Celui de Clément au fond de la zone 7 (`MapEnd_Z7/NextZoneWall`, mêmes textes) prend le relais : même compte à rebours, pour la mise à jour suivante. Rien à écrire de plus.
- **Aperçu** : `Workspace/_PREVIEW_ZONES/Zone_7` (décor, `Apercu_STORE_Z7_*`, sol, collisions : 100 pièces solides) est au même endroit que la vraie rue. En jeu, le code range ce dossier-là seulement ; les aperçus des zones 8 à 12 restent, comme Clément le veut. Dossier absent (PROD) : rien.
- Zone éteinte : le code ne touche à rien. Tout se refait à chaque serveur, donc couper `Zone7Dev` ramène le mur de la zone 6 au serveur suivant.
- **Décors animés** : tout Model `ENV_*` de la map avec `AnimationController` et `Animations/Boucle` joue sa boucle à 250 studs ou moins, et ses effets au marqueur `Souffle` (attributs `Delai`, `EmitCount`, `Duree`, `Eclat`). Interrupteur `DecorLoops`. Coût : une distance par décor, 4 fois par seconde ; rien par image.

## Ce qui manque à Clément, exactement
1. **`Assets/Guards/Guard_Z7`** (le vigile samouraï) : absent. Sans lui, ce n'est pas le vigile d'une autre zone qui sort, mais le **rig de remplacement du code** : un personnage Roblox R15 nu, sans tenue, qui poursuit normalement. Pour l'éviter dès maintenant, sans modèle neuf : attribut texte `GuardModel` = `Guard_Z6` sur les deux magasins de `_ZonesAVenir/Zone_7` (L-1017). Aucun des deux ne le porte aujourd'hui.
2. **Le samouraï animé de la zone 7** : aucun modèle animé trouvé, ni dans `Zone_7`, ni ailleurs dans la place. Sur le toit de l'armurerie, `Z7R_z7_sam_*` sont des pièces fixes. À poser comme le petit dragon : un Model `ENV_Z7_<Nom>` avec `AnimationController` (`Animator` dedans) et `Animations/Boucle`. Rien d'autre à coder.
3. Facultatif : 3 couleurs d'en-tête de la zone 7 dans l'Index ; passants (`NPC_Passerby_Z7_*`) ; témoins (`Witnesses`).

Rien de tout cela n'empêche de se promener ni de braquer.

**Présent sous les bons noms** (relu après la pose de la v2888) : les 12 `ITM_Z7_*` dans `Assets/Items/Zone_7` (`ItemId` juste, `Boucle` sur la carpe, le dragon et le renard), les 12 `ICON_Z7_*`, les 2 magasins (vitre, 40 éclats, rideau, porte, 10 emplacements, point du vigile, enseigne), arche, fin de rue, camion, 2 points de ronde, circuit des témoins, `BOX_Z7_Epic`, `_Legendary`, `_Mythic`, `PLOT_Treadmill_Japan` (`UsePoint`, `Belt`, `UpgradePoint`), `FX_Trail_Sakura`, `ICON_Trail_Sakura`, `UI_Icon_Zone7`. Un colis Secret prend `BOX_Secret` : rien à faire.

**Avant les zones suivantes** : `Zone_9` et `Zone_12` n'ont pas de `MapEnd` (rue ouverte sur le vide si elles sont les dernières ; le code l'écrit dans la sortie) ni de points `NightPatrol`. Les zones 8 à 12 portent `FortuneVaultSpawn` : la Fortune Tower tirerait sa place au hasard entre la zone 6 et elles, à trancher avant la zone 8.

## Un objet de la zone 7, si la zone est éteinte ensuite
Rien n'est effacé :
- L'objet reste au profil, mais invisible, ni exposable ni vendable. S'il était exposé, son présentoir se libère ; il revient dans l'inventaire quand la zone se rallume, à reposer à la main.
- Le tapis 26 est lu 25, le trail Sakura n'est plus porté ; les deux restent enregistrés et reviennent.

**Irréversible** : l'argent et la Speed gagnés grâce à la zone 7 (d’environ 16 milliards par seconde pour un Épique à 244 T pour le Renard) restent au profil et dans les classements du DEV ; une renaissance faite entre-temps aussi. Au DEV seulement, la PROD a ses propres sauvegardes.

## Vérifié dans le code
| Sujet | Résultat |
| --- | --- |
| Mur de nuit | un seul, à l'entrée du couloir : ferme aussi la zone 7 |
| Rondes de nuit | 2 points sans `Route` : la ronde d'avant, entre eux |
| Poursuite | valeurs de zone par `#Zones` ; aucune rampe réglée pour la zone 7, comme les 4 et 5 : à juger en jeu |
| Camion | point `TruckSpawn` de la zone 7 |
| Fourgon | va jusqu'au mur de fin resté dans la map, donc au bout de la 7 ; même durée, il roule plus vite |
| Passants | zones 1 et 2 seulement |
| Streaming | mêmes réglages que les zones 1 à 6 (`Default`) ; déplacé avant l'arrivée des joueurs |
| x ≈ 1238 en dur | aucun dans `src` |
| « 6 zones » en dur | reste `FunnelService.MAX_ZONE = 6` : la zone 7 n'entre pas dans l'entonnoir de mesures, sans effet en jeu |
| ContractChecker | lancé en Edit, la zone 7 encore rangée est comptée comme posée (14 magasins, 7 arches), avec une note |

## Preuves
- **Banc neuf `zone7dev`** : 156 vérifications, 0 échec, sur une place simulée aux noms, positions et tailles relevés dans le DEV. Éteint au DEV et en PROD : pas un objet ne bouge. Allumé : tags, rue libre de x 1190 à 1503 sur toute la largeur, côtés fermés, un seul mur de fin, aperçu rangé. Zone 8 aussi : `MapEnd_Z7` rangé. Zone absente de la place, tag faux, contrôle en Edit, petit dragon. 12 mutants sur 12 rouges.
- **41 bancs** au commit `976df952` (après la fusion), un à la fois : 40 succès (reçu `20261223-125401-976df952`). Le 41e, `unlockv5`, comptait 25 niveaux de tapis au DEV ; attente passée à 26, relancé vert sur le même code.
- **Attentes changées exprès** : `l758` et `zone2easy` (6 zones), `unlockv5` (dernier tapis vendu au DEV : 26, avant 25).
- **Typecheck** : 28 / 1 avant et après, aucune différence.
- **Reste possible** : un ancien banc du dossier des notes (hors dépôt) peut encore compter « 6 zones » au DEV. Je n'ai pas lancé la suite complète.
- **Pas prouvé par banc** : tout ce qui se voit (raccord, lumière, chargement chez le joueur), le trajet réel des vigiles, et le poids sur téléphone.

## V0
- Passage de la largeur de l'arche (129 studs).
- `Lueur` s'allume d'un coup à `Eclat` puis redescend tout droit à 0 en `Duree` : la note dit « monter » sans durée, et le script d'exemple `oeuf_dragon_anime_z11_LAB.luau` n'est pas dans le dépôt.
- Un tag de `TagsAPoser` absent du contrat n'est pas posé, et la sortie le dit.

## À savoir
- `Zone7Dev` vaut aussi pour TEST et LAB. Place sans `_ZonesAVenir/Zone_7` : la rue reste fermée en zone 6 et la sortie le dit, mais les objets et les chances de la zone 7 existent.
- Les 6 aperçus de `_PREVIEW_ZONES` (3 448 instances, avec collisions) sont chargés chez les joueurs du DEV ; à enlever avant toute copie vers la PROD.

## Fichiers touchés hors de ma liste (accroches)
`NextZoneService` (1 ligne : la dernière zone posée) · `Contract/Tags` (1 ligne : `DecorLoop`) · bancs `zone7`, `zone7prep`, `zones8a12` (partent maintenant de `Zone7Dev = true` dans le fichier) · bancs `l758`, `zone2easy` (comptaient 6 zones au DEV : restent sur 6, zone 7 coupée dans le banc) · une ligne `zone7dev` dans le lanceur des bancs (hors dépôt).

## Fiche d'essai (Cantin puis Clément, environ 6 min)
- **Préparer** : DEV publié avec ce code. Panneau admin : `GiveSpeed` 120T, `GiveWeapon` MagmaHammer, aura Royal, puis `Teleport` Zone 6.
- **Faire** : 1. marcher de la zone 6 à la zone 7, au milieu puis le long des deux trottoirs. 2. Aller jusqu'au mur du fond. 3. Casser une vitrine, ouvrir un colis, rentrer avec l'objet. 4. Faire l'autre magasin.
- **Observer** : aucun mur invisible à la jonction, une seule rue (rien qui scintille ni en double), bandeau « Japan », compte à rebours sur le mur du fond, vigile qui poursuit.
- **Problème si** : on reste bloqué vers x 1196 à 1245, on sort de la map par un côté, ou une façade reste entière derrière la vitre cassée.
- **Clément regarde d'abord** : le raccord du sol entre les zones 6 et 7, l'intérieur des deux salles, la taille des objets dans la salle, le vigile de remplacement.
- **Déjà vérifié auto** : tags, passage, côtés fermés, fin de rue, retour à l'état d'avant.
