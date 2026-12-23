# Lot animaux (L-1018), 23/12

## Ce qui change pour le joueur
- Un objet articulé (`Root` et des `Motor6D`, premier modèle `ITM_Z10_Chameau`) joue sa `Boucle` exposé, porté sur la tête, tenu en main, tombé au sol, volé puis réexposé.
- Aucun objet actuel ne change : mesuré dans la place DEV le 23/12, 243 modèles `ITM_`, 0 `Motor6D`, 0 autre joint. Donc pas d'interrupteur.
- Le chameau n'est pas dans la place : rien n'a été vu en jeu.

## Comment
- `src/shared/ItemJoints.luau` (neuf) : les pièces que `Root` porte à travers les articulations, avec leur place de repos. Sans `Motor6D` : nil, et chaque appelant fait comme avant.
- `DisplayService`, `CarryService`, `HeldItemService` : ces pièces ne sont ni ancrées ni soudées (sans masse, collision, contact ni requête). Une pièce reliée à rien est traitée comme avant (ancrée ou soudée), sinon elle tomberait.
- `CarryService` : l'objet se tient par `Root` même si `CarryAttachment` est dans le corps.
- `ItemIdleController` : seul `Root` est déplacé ; la hauteur de flottement se mesure à la pose de repos.
- `ItemLoopController` jouait déjà `Boucle` (L-339) : seule la limite des animaux est ajoutée.

## V0
- `Config/ItemIdle.JointedMaxDistance` = 50 studs, `JointedMaxPlaying` = 12 animaux, les plus proches de la caméra, contrôle toutes les 0,5 s. Les autres objets gardent 100 studs sans nombre maximal.

## Autres endroits regardés
| Endroit | Résultat |
| --- | --- |
| Objet sorti d'un colis sur le rayon (`StoreHeistService`), objet sous antivol au sol (`UnboxService`) | Toutes les pièces ancrées : pose de repos, immobile. Ces deux états ne jouent aucune `Boucle` aujourd'hui, rien changé |
| Films d'ouverture (V22, V29, Reveal), socle « BEST ITEM », copie de pose à deux mains (`HandPath`), doubles de mutation, casse d'un magasin | Copies entièrement ancrées : l'objet suit `PivotTo` et `ScaleTo`, immobile. Rien à changer |
| Images 3D (carte de l'objet sauvé, alerte de vol) | Pose de repos (un Animator n'y joue pas). L'Index et l'inventaire montrent des icônes |
| Taille selon le poids, gros objets, plafond | `Model:ScaleTo` avant la pose ; la documentation Roblox dit que l'échelle du modèle s'applique aussi aux articulations animées |
| Halo, étiquette, vitre | Halo : pièce à part, ancrée, inchangée. Étiquette dans `Root`. Vitre : boîte lue sur le serveur, au repos |
| Vol, copie rachetée, boutique du bot, pluie d'objets | Passent par `DisplayService` ou `CarryService`. `PvPService` et `UnboxController` : aucune accroche nécessaire |
| Camion, fourgon, receleur, Hoverboard | Ne manipulent pas de modèle `ITM_` |

## Coût
- **Physique** : `Root` ancré, toutes les pièces reliées sont « implicitement ancrées » (documentation Roblox, Assemblies) : aucune simulation, aucun propriétaire réseau, aucun réveil, même pour 48 présentoirs. Ancrer chaque pièce coûte plus cher (un assemblage par pièce). Porté ou tenu : l'objet fait partie de l'assemblage du personnage, sans masse.
- **Serveur** : aucune animation jouée, aucune pose envoyée.
- **Flottement** : par animal et par image, le script écrit 2 places au plus (`Root` et halo) au lieu d'une par pièce. Pour 48 animaux de 12 pièces (nombre supposé) avec halo : 96 au lieu de 672.
- **Boucle** : au plus 12 animaux. Avec 12 articulations chacun (nombre supposé) : 144 par image, contre 576 pour 48.
- **À mesurer avec le vrai chameau, sur téléphone** : le temps d'image, et le nombre d'objets dessinés. Un animal en 12 maillages en compte 12, un objet actuel à os en compte 1. C'est sans doute le vrai coût, et le nombre maximal d'animaux n'y change rien.

## Ce que Clément doit savoir
- `Root` = `PrimaryPart`, et chaque pièce reliée à `Root` par une chaîne de `Motor6D` (ou collée à une pièce qui l'est). Une pièce oubliée reste figée pendant que le reste bouge.
- Ne pas donner aux pièces un nom de perso R15 (`Head`, `UpperTorso`, `LeftFoot`…) : tenu en main, l'animal est dans le personnage, et une animation du joueur pourrait bouger la pièce de même nom. Précaution, non vérifiée en jeu. Exemple : `Camel_Head`.
- Le moins de pièces possible, et le même maillage pour les pattes identiques.

## Preuves
- Banc neuf `animaux` (inscrit au lanceur) : 91 vérifications et 13 mutants, tous rouges sur la vérification nommée. Vrais services et vrais contrôleurs, faux Roblox. Objet ordinaire comparé propriété par propriété (exposé, tenu, porté, lâché, volé, réexposé) au même code sans `ItemJoints`, puis à la vraie révision c9476eb3 (`BASE=c9476eb3`) : identique.
- Commit 61f36692, arbre src 43d692ba : `animaux loti a317 perf2 convoite portes tenuinfos tailleminimum grosobjets`, 9 SUCCES, Validation OUI (`.lancements-bancs/20261223-124717-61f36692`).
- `loti` et `perf2` : `FindFirstChildWhichIsA` ajouté à leurs faux modèles, aucune vérification changée. `a429` (boucle des objets v3) se saute seul, il ne prouve donc rien.
- Typecheck : 28 / 1, aucune différence avec c9476eb3.
- Un faux Roblox ne prouve pas le moteur : que l'Animator bouge les pièces, que `BulkMoveTo` sur `Root` entraîne le reste et que l'arrêt de la boucle rende la pose de repos se voit seulement en jeu.

## À regarder en jeu, quand le chameau est posé
Exposé, porté, tenu : il bouge, pieds au bon endroit, sans pièce qui traîne ; à plus de 50 studs, il revient à sa pose de repos sans à-coup.
