# Lot N3, réseau et téléphone (21/12) — base 6cbd7d10

## Fait (Codé · Vérifié auto ; rien poussé, aucun Play)
Cinq corrections, un interrupteur chacune (`X = true` / `XDev = true` ; coupé = chemin d'avant) :

| Interrupteur | Correction | Mesure au banc (avant → après) |
| --- | --- | --- |
| `HudIdleLite` | `HudController.update` : plus d'attribut lu à chaque image, chrono parcouru seulement s'il y en a un | attributs lus 2 913 → 13 sur 2 900 images |
| `VanBarsLite` | jauge du fourgon : texte recalculé quand il change (`VanCountdown.NextChange`), taille plus réécrite au-delà de 280 studs (elle n'est dessinée qu'à 250) | textes calculés 6 777 → 124 ; tailles écrites 409 → 290 |
| `PlotDoorLite` | `PlotDoorController` : porte fermée et joueur loin, distance relue après 0,1 s au plus | lectures 538 → environ 200 en courant (70 studs/s et plus) |
| `NpcFarPace` | passants et témoins en balade à plus de 200 studs de tout joueur : pas serveur à 0,5 s au lieu de 0,1 s (`Services/Npc/FarPace.luau`) ; virages, « ? », appels, photos, fuites : cadence d'avant | 847 pas sur 1 197 épargnés |
| `RegisterAttributeOff` | attribut `CashRegister` des parcelles (1 écriture par seconde et par boutique, envoyée à tous) : lu par aucun écran, plus écrit | jusqu'à 6 écritures/s de moins (calcul, pas mesuré) |

- `PerfLite.Watch(nom)` (neuf) : lecture d'un interrupteur gardée en mémoire, tenue à jour à chaud.
- Accroche dans un fichier d'un autre lot : `DisplayService` (N4), une condition dans `publish` et la petite fonction `registerAttributeOff`.
- Ce sont des coûts petits un par un : aucun gain d'images par seconde n'a été mesuré, et rien ici ne prouve que le lag ressenti vient de là.

## Rien à corriger
- **Textes de panneaux** : `StoreReqSignController`, `NextZoneController`, `DisplayService.showPads`, `PadTextController` n'écrivent qu'un texte changé, ou réécrivent la même valeur au plus une fois par seconde (Roblox ne réplique ni ne redessine une valeur égale : connaissance du moteur, pas mesuré).
- **Attributs** : les autres écritures répétées (jauges des témoins et des vigiles, tapis) ne partent qu'aux changements d'état ou sont lues par un écran.

## Reste
- **Physique des PNJ loin des joueurs** : toujours répliquée. Le lot n'autorisait que la cadence. V0 à décider par Cantin : figer (ancrer) un PNJ sans joueur à moins de 300 studs ; visible seulement si on le regarde de très loin.
- Mesure en vrai serveur à 6 joueurs, téléphone : toujours à faire (`perf-1812.md`, section 4).

## Tri des assets (place DEV lue en Edit, aucune écriture)
« Poids » = instances et pièces envoyées à chaque joueur à l'arrivée ; pas des Mo (non lisibles par script). `ReplicatedStorage/Assets` : 22 216 instances, 7 848 pièces, 1 545 maillages ou images. `ServerStorage` (570 801 instances) n'est pas envoyé aux joueurs.

| Dossier d'`Assets` | Instances / pièces | Qui le lit | Proposition |
| --- | --- | --- | --- |
| `Events/ENV_Event_*` (9 camions, fourgon, coffre) | 4 690 / 2 957 | serveur seul (le client copie le camion déjà posé dans la rue) | **À déplacer** dans `ServerStorage/Assets/Events` : le code y cherche déjà, rien à coder. **Laisser** `FX_BoxTrail` (lu par le client) |
| `Guards` (10 vigiles) | 3 183 / 496 | serveur seul | **À déplacer** dans `ServerStorage/Assets/Guards` : même repli déjà codé (GuardService, ShopDefenseService, BotService) |
| `Plots` (boutique, rayons, tapis) | 2 691 / 1 756 | serveur seul | Seulement après une adaptation du code (RayonService, ShopStageService, MachineVariantService ne cherchent que dans ReplicatedStorage) |
| `Passersby` | 628 / 109 | serveur seul | Pareil (PasserbyService) ; petit gain |
| `Crowd`, `Items`, `FX`, `Boxes`, `Icons`, `UI`, `Tools`, `Unbox`, `Traps`, `Windows`, sons | le reste | client | Laisser |
| `Workers`, `Construction` | 904 / 189 | aucun nom trouvé dans `src` | À confirmer par Clément, puis ranger dans ServerStorage |
| `ReplicatedStorage/GuiAnimatorPlugin` | 34, dont 3 scripts | aucun nom trouvé dans `src` ; reste d'un plugin | À confirmer par Clément, puis retirer |

- Les deux premiers déplacements font **7 873 instances (35 %) et 3 453 pièces (44 %)** de moins à charger au départ, sans code. À tester ensuite : un camion, un fourgon, un vigile, un policier.
- `StarterGui` : 16 233 instances, 50 écrans. `UI_Admin` (2 570) est copié chez tous les joueurs ; `UI_Index` (379) et `UI_Index_F2R` (368) à côté de `UI_Index_v3` : à vérifier avec Clément.

## Preuves (vérifié auto, rien joué)
- Banc neuf `reseau2112` : 117 vérifications, 0 échec. Vrais contrôleurs joués image par image contre le chemin d'avant (mêmes textes, mêmes positions de porte, même taille de jauge au pas de 1 % près), passe coupée, 7 mutants tous rouges. `farStroll` (témoins) et `registerAttributeOff` : fonctions extraites et testées seules, pas dans le service complet.
- 25 bancs voisins : 23 verts ; `a590` et `foule1612` rouges, mêmes échecs ligne à ligne sur la base.
- Typecheck A/B : 30 / 2 des deux côtés, aucune erreur ajoutée.
- Écart connu : après une téléportation juste devant sa porte, elle s'ouvre avec 0,1 s de retard au plus.

## V0
Porte : 400 studs/s, 0,1 s au plus. Fourgon : marge de 30 studs. PNJ : 200 studs, 10 studs du point visé, 0,5 s.
