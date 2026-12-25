# Haut de l'écran : entrées de zone et annonces neuves, petite icône en bas à droite (L-1053, 25/12)

Base c0f0f2d6d. Statut : **Codé · Vérifié auto · jamais joué · pas en PROD**. Rien poussé.

Interrupteur : `TopAnnounceV4 = true`, `TopAnnounceV4Dev = true` (affichage seul). Coupé, ou avec les écrans d'aujourd'hui : exactement comme cette nuit.

## Comment chaque écran est reconnu
| Écran | Neuf si | Il faut aussi |
| --- | --- | --- |
| `UI_ZoneBanner` | `Banner.ZoneName.Look` (UIGradient) **et** l'attribut `Name_Zone1` de `Banner` | `TopBannerOrder` |
| `UI_EventTop` | un dossier `Looks.<Id>` au moins porte `AnnounceTitle` | `EventTop` |

**Avant de poser ces écrans en PROD** : `TopBannerOrder` et `EventTop` y sont à `false`. Sans `TopBannerOrder`, le code d'avant montrerait l'écran de zone neuf avec tous les noms de la même couleur, sans emblème.

## Ce que voit le joueur, écrans neufs
- **Zone** : 0,25 s après l'arche, l'entrée descend (0,36 s, dépassement 1,2), reste 3 s, remonte (0,28 s). Zone suivante : une copie de l'ancienne monte, la nouvelle descend 0,12 s après. La même zone pas deux fois en 10 s. Retour au hub : elle remonte. Chiffres verts ou rouges ; « Easy » jamais à côté d'un rouge.
- **Événement** : annonce de 6 s, textes effacés en 0,16 s, emblème en arc en 0,55 s jusqu'à sa pastille, rebond de 0,18 s, puis le temps. Une seule pastille par événement : les boosts d'un thème sont dans la sienne. Le haut est vide ensuite.
- **Camion** : annonce à la fin de sa scène (`Truck/Scene.IsPlaying`, lu seulement), passée ou non. **Fourgon** : au départ, plus dans `UI_EventBanner`. **Coffre** : dès `VaultZone` ; avec `VaultCutscene` allumé, 2,95 s après son arrivée (`VaultSpawnedAt`, plus `VaultEndsAt`, qui pouvait être celui du coffre d'avant pendant une demi-seconde) ; sans ces attributs, `FortuneTower.Zone`.
- **Arrivé en cours de route** : la pastille seule. **Vol, poursuite, alerte** : pas d'annonce, la pastille tout de suite ; déjà là, l'annonce remonte.
- **Mouvements réduits, ULTRA PERFORMANCE** : fondu de 0,15 s, aucun vol.

Places mesurées dans le banc (px de l'écran entier) :

| Écran | Icône | Temps | « Night in » | Cases |
| --- | --- | --- | --- | --- |
| 844 × 390 | 704,5 à 741, y 313,8 à 350,3 | y 352 à 364 | finit à x 741, y 311 | 3 |
| 667 × 375 | 527,5 à 564 | dessous | au-dessus | 2 (l'événement et « +N ») |
| 844 × 390 à encoche | 657,5 à 694 | dessous | au-dessus | 3 |
| 1920 × 1080 | 1805 à 1862,6, y 903 à 961 | y 965 à 987 | pas bougé (y 1016) | toutes |

Le bouton de saut est lu en direct (`TouchGui … JumpButton`), même s'il arrive après nos écrans ou change de place : 8 px gardés par l'icône et par « Night in ». Barre d'outils : 8 px gardés, mesurés sur ses cases visibles.

## V0 prises
1. **La dernière gagne, dans les deux sens** : une entrée de zone coupe l'annonce d'un événement même après une seconde ; sa pastille arrive aussitôt. Deux événements : chacun ses 6 s, à la suite.
2. **Plus de bilan (« DISCO IS OVER! YOU GOT ») ni de dernières secondes en grand** : « plus aucune carte en haut ensuite ». Voir la question.
3. Trois cases seulement au téléphone ; ailleurs, tout ce qui tient.
4. Un boost lancé par un admin et un événement live comptent comme des événements : temps dessous, à droite. Les boosts et bonus du joueur sont à leur gauche, sans temps (il est dans la bulle).
5. Plusieurs boosts d'admin ensemble (`StartBoosts2` à `5`) : 6 s, puis le panneau remonte, sans vol.
6. « +N » : copie d'une pastille sans image, sa bulle donne les noms. Clément peut vouloir un vrai dessin.
7. RUN!, l'alerte de vol, l'annonce d'un admin et ITEM SECURED éteignent l'entrée de zone dans l'image, comme aujourd'hui : la faire monter la mettrait sur eux.
8. Une offre d'achat (« Unlocked ») laisse la place à l'annonce et attend sa fin. Avec l'écran d'aujourd'hui elle reste dessous 3 s (défaut mesuré, gardé tel quel).
9. « 1h » à partir d'une heure, arrondi en dessous (1 h 30 : « 1h »). Forme de l'arc et hauteur du rebond : `Config/EventTop.V4`.
10. Annonce bloquée plus de 15 s derrière des messages : la pastille se montre sans l'attendre.

## Question
Le bilan de fin d'événement (argent gagné, objets sortis) disparaît du haut avec les écrans neufs. C'est bien voulu, ou on le garde 3 s à la fin ?

## Ce que Clément peut poser, dans quel ordre
N'importe lequel d'abord, ils sont jugés à part ; le code doit seulement être dans le jeu avant.
1. **`UI_ZoneBanner`** : `ZoneName.Look`, `ZoneShadow`, `Name_Zone1` à `Name_Zone12` (ColorSequence). **Garder `Icon_Zone<n>`**, et `Advice`, `Difficulty`, `ZoneIcon` dans `Banner` : c'est `Banner` qui monte et descend.
2. **`UI_EventTop`** : `StartEvent.Pop.TitleShadow`, `ActionText` ; par `Looks.<Id>` : `AnnounceTitle`, `Action`, `BoostLeft`, `AnnounceWidth`, dégradé `Announce`. **Garder tous les autres éléments du contrat**, même les cartes qui ne se montrent plus ; seul `StartEvent.Pop.Face` peut partir. `Looks` à prévoir aussi pour les boosts (`Boost_<Id>`) ; sans `AnnounceTitle`, le titre d'avant sert.
3. Le code écrit dans ces écrans : la largeur du titre et de son ombre (`TitleWidth`, bord gauche à 112), la place et la largeur de `BoostList`, la largeur du panneau. La hauteur de chaque élément est à lui.
ContractChecker : quatre lignes facultatives en plus tant que les écrans ne sont pas posés.

## Pour les autres équipes
- **Coffre** : `EventTopService` ne touche plus à `VaultZone` tant que `VaultPosition` est posé. Interrupteur lu : `VaultCutscene`. Si la chute passe par `Truck/Scene`, l'annonce attend aussi sa fin.
- **REVENGE** : `TopSpace` compte `Panel.Others` quand il est visible, pour ce qui se range dessous et pour la carte elle-même.
- **Messages en double, pas touchés** : `ArmoredVanService` envoie toujours « HEIST OF THE CENTURY! The armored van is in the corridor! » dans `UI_Announce` au départ (`Messages.Started`) : le joueur lit ce message, puis l'annonce de 6 s. À couper avec `TopAnnounceV4` et l'écran neuf posé. Les lignes `Notify` du camion et du coffre disent aussi la même chose, ailleurs qu'en haut.

## Fichiers
Neufs : `Controllers/UI/TopMotion` (monter, descendre, fondre), `Controllers/EventTop/Announce` (l'annonce neuve) ; chargés seulement avec un écran neuf. Changés : `ZoneBannerController`, `EventTopController`, `EventTop/Model`, `Under`, `View`, `EventPillsController`, `EventBannerController`, `UI/TopSlot`, `TopSpace`, `HudDevice`, `Config/EventTop`, `Hud`, `Features`, `Contract/UI`, `EventTopService`. `ArmoredVanController` n'a pas eu besoin de changer.
Coût : une connexion par image, seulement pendant un mouvement.

## Risque
P2 au pire (affichage) : une pastille ou une annonce qui manque. Aucune donnée, aucun remote, aucun achat. Pas de fiche de test.
**À regarder en jeu une fois posés** : panneau admin, onglet ABUSE, THIS SERVER, DISCO, puis courir d'une zone à l'autre ; au téléphone, « Night in », l'icône et le bouton de saut. Un ressenti à demander dans la conversation : le croisement des deux annonces (0,16 s demandées) et l'arc de l'emblème.

## Preuves
- **Banc neuf `annonces2512`** : 784 vérifications, 0 échec. Vrais contrôleurs, écrans neufs reconstruits d'après la note (noms et attributs ; places inventées), aux quatre formats du tableau, plus tablette et télé.
  - **Écrans d'aujourd'hui, interrupteur allumé** : 2 415 images, ordinateur et téléphone, toutes les propriétés de douze écrans identiques à c0f0f2d6d. **Écrans neufs, interrupteur coupé** : pareil.
  - Un seul écran posé, l'un puis l'autre ; chaque carte du haut avant et après une zone ou un événement (38 suites) : jamais l'une sur l'autre, sauf le croisement demandé zone et événement (0,24 s au plus) et ITEM SECURED qui arrive sur une annonce (0,2 s, pareil avec l'écran d'aujourd'hui).
  - `annonces2512mut` : 59 mutants, tous rouges. Inscrits au lanceur commun.
- **Voisins** : lancement `20261225-115613-24b617dc`, arbre `src` ee55cc29, 59 verts sur 61 ; `eventtopmut` et `braquee2512` y dépassaient le délai (machine chargée), relancés seuls avec `evenements2512mut` : `20261225-121745-24b617dc`, trois verts, même arbre. Dans la liste demandée : `hautecran` 2 012, `hautlibre` 76, `eventtop` 203, `evenements2512` 441, `pastilles` 68, `hud1612` 93, `barrezone9` 2 371, `bandeaux` 99, `finitions2412` 354, `ecransvol` 180, `l851` 64, `hudappareil` 917, tous à 0 échec. Aucune attente changée dans un banc existant.
- **Typecheck** : 28 / 1 avant et après, aucune différence.
- **Pas vu** : Studio, le rendu, la place réelle du bouton de saut sur un téléphone, les écrans de Clément eux-mêmes.
- Le typecheck effacé vers 10 h 55 dans `scratchpad/A` et `B` n'était pas le mien.

## Réunion avec le lot du Fortune Vault (`integration-2212`, 25/12)
- **Vrai défaut corrigé** : un coffre relancé aussitôt après un autre pouvait s'annoncer pendant sa chute, parce que l'heure d'arrivée était déduite de `VaultEndsAt`. Elle est lue dans `VaultSpawnedAt`. **Second défaut** : annonce retirée avant l'arrivée (camion, nuit) puis refaite, le joueur pouvait la voir deux fois. Sur un coffre ordinaire, l'ancien calcul tombait juste.
- `annonces2512` dit `VaultCutscene` dans chaque cas, et rejoue (partie « coffre ») les attributs relevés chez les vrais `FortuneTowerService` et `EventTopService` (`vault2512-banc`, partie « releve »).
- **`vault2512mut`, mutant 24** : la règle tient (« zone jamais absente »), mais c'est `EventTopService` qui la porte. `Arrival.Refresh` reposait `VaultZone` à chaque tour pour rien : ligne retirée ; le mutant vise maintenant `EventTopService`.
