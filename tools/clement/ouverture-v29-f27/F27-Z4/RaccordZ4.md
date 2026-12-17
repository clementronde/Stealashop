# L-953 · Façades de Mammoth Mart et RexCo

Cette correction remplace la réserve Z4 de F27-R2, ab68663e. Le gain ouvre une brèche sur les faces qu'il touche. La boîte englobante du crâne et des peaux contient du vide, et une découpe CSG directe échoue sur ces surfaces ouvertes (erreur Roblox −33). Les cellules de contact proviennent donc des triangles réels de chaque maillage, découpés à un pas maximal de 10 studs. Les contacts fins emploient un test triangle contre boîte orientée avec une tolérance de 0,003 stud. Le reste de la boutique conserve les contacts R2.

## Raccord pour Ironix

1. Conserver les raccords [F27-R2](../F27-R2/Raccord.md), y compris Decor, forceFull et PoseV29. Dans le dossier client StoreSmash, remplacer le contenu de **Navire** par [NavireZ4.luau](NavireZ4.luau). Le nom consommé reste Navire. Ajouter à côté [FacadeZ4](FacadeZ4.luau) et [SurfaceZ4](SurfaceZ4.luau). Garder les références antérieures pour les modules inchangés. Déclarer les nouveaux fichiers et la nouvelle référence de Navire dans le banc de fidélité.
2. Ajouter [PanneauxZ4](PanneauxZ4.luau) et le dossier de données SurfacesZ4 ci-dessous dans Shared/StoreSmash, disponibles des deux côtés. Dans **Contacts** partagé, remplacer seulement le dernier retour de la fabrique R2 par le bloc suivant. La fonction renvoyée et les quatre premiers résultats restent compatibles. Préserver les six retours dans le relais client.

```luau
local bind = require(script.Parent.PanneauxZ4)
return bind(shop, script.Parent:FindFirstChild("SurfacesZ4"), scan, total, all, seen)
```

3. Laisser le serveur faire autorité. Une ou plusieurs cellules nouvelles d'une même pièce comptent pour un impact sur cette pièce. La même pièce peut être touchée à nouveau ailleurs. Les paquets existants transmettent déjà le volume, son orientation, l'instant et le drapeau full. Ne pas dédupliquer par pièce dans le contrôleur. Aucun nouveau Remote, aucune durée de film à changer. Si le magasin complet est absent au démarrage chez un témoin, conserver le démarrage et les impacts côté contrôleur jusqu'à disponibilité de Bounds et Window. Le nouveau rendu traite l'arrivée et le départ de Maillages une fois la session créée.
4. Si la préparation est absente ou incomplète, ne pas activer ce lot. Repli de livraison en restaurant les fichiers et références R2 ensemble. Les interrupteurs restent à la charge d'Ironix.

## SurfacesZ4

Le dossier local SurfacesZ4.rbxmx contient les 30 entrées dérivées de la carte. Pour éviter de diffuser la géométrie du jeu sur le dépôt public, [PreparerZ4](PreparerZ4.luau) permet de produire le même dossier en Édition depuis les actifs déjà dans le DEV. L'opérateur peut importer le dossier local ou le générer une fois dans son candidat isolé. Ne jamais embarquer PreparerZ4 ni le lancer pendant le film. Aucune publication d'asset et aucun changement de permission requis pour préparer cette carte en Edit.

```luau
-- preparer est le ModuleScript isolé PreparerZ4, cible le dossier Shared/StoreSmash du candidat.
local bag, cellules = require(preparer)(workspace.Map.Zone_4)
assert(#bag:GetChildren() == 30 and cellules == 1984, "Réexaminer les maillages de cette version")
assert(not cible:FindFirstChild("SurfacesZ4"), "Conserver la version précédente pour retour arrière")
bag.Parent = cible
```

Repréparer après un changement de maillage. Les données sont indexées par identifiant de maillage. Chaque client conserve la coque intacte tant que la surface de remplacement n'est pas prête. Si les API de maillage sont indisponibles, le calcul de contact est inchangé, avec rendu simplifié par plaques orientées et prismes. Dans les deux cas, la pièce d'origine est restaurée à la réparation, à l'effondrement complet avant son masquage R2 ou à l'annulation.

## Observations isolées du 17 décembre

DEV ouvert v2697, LAB v373, clones de zone hors place en Edit. 18 maillages Mammoth et 12 Rex, 1 254 et 730 cellules. Les mêmes identifiants sont présents dans les deux copies. Aucune modification de la carte. Valeurs compressées issues du DEV, sans import de fichier dans la place. Les modules ont été assemblés en mémoire avec les raccords de Contacts, les vraies pièces, la cadence et les ouvriers R2, sans audio. Volume simulé dans les essais ciblés.

- Passage central libre sur 13 positions par boutique, puis deux chocs distincts côté façade et un sur le linteau. Les volumes répétés ne retirent aucune cellule supplémentaire. Débris présents, restauration à cinq secondes, bascule vers effondrement et annulation vérifiées. Même essai de cycle en repli graphique forcé dans le LAB.
- Vérification des faces restantes dans EditableMesh par comptage après chaque impact dans le DEV et le LAB. Chaque nombre correspond aux faces non touchées, après exclusion des triangles dégénérés. Chacune des deux façades reste partiellement debout.

```text
2697
ENV_Z4_Mammoth_CoqueInterieur 694/700
ENV_Z4_Mammoth_CoquePeauB 946/982
ENV_Z4_Mammoth_CoquePeauB 930/982
ENV_Z4_Mammoth_CoquePeau 956/966
ENV_Z4_Mammoth_CoqueInterieur 672/700
ENV_Z4_Mammoth_CoquePeauB 920/982
STORE_Z4_MammothMart ok
ENV_Z4_Rex_CoqueInterieur 671/677
ENV_Z4_Rex_Bois 116/204
ENV_Z4_Rex_Crane 5238/5282
ENV_Z4_Rex_Crane 5215/5282
ENV_Z4_Rex_CoqueInterieur 661/677
ENV_Z4_Rex_Crane 5201/5282
STORE_Z4_RexCo ok
```

- Chargement tardif des maillages, retrait et retour sans redoubler les débris, effondrement et annulation immédiate sur pièce détachée testés sur les deux boutiques.
- Régression sur 12 copies du LAB, avec une vraie touche de façade en Z4 à la place du sondage de lanterne. En DEV, même trajet synthétique que [les mesures R2](../F27-R2/Mesures.md), pose V29 intégrée à la simulation. Les nombres entre crochets comptent les impacts cumulés, une même surface peut donc être touchée plusieurs fois.

```text
Z1_Canette67 1.6 lead=1.49 mark=1.79 size=4.0x3.3x2.4 clean=12 partial=0 full=0 [0,0,0,0,0,0,0,0,0,0,0,0]
Z1_Canette67 50.0 lead=2.64 mark=4.96 size=7.6x6.2x4.5 clean=10 partial=2 full=0 [0,0,3,3,0,0,0,0,0,0,0,0]
Z2_Kraken 500.0 lead=2.64 mark=7.12 size=52.8x29.3x54.7 clean=0 partial=12 full=0 [270,203,234,234,216,182,115,104,60,126,64,86]
Z2_Kraken 10000.0 lead=2.64 mark=12.65 size=704.0x390.6x729.6 clean=0 partial=0 full=12 [1529,1208,1136,1136,1182,1138,916,786,361,478,410,351]
```

Le contrôle commun 41ee2047 sur le DEV 2697 reste INCOMPLET faute de fiche L-953. Aucune validation en Play, sur téléphone ou à deux joueurs. Réutiliser la prise commune avec un témoin pour vérifier le raccord, l'apparition de la brèche et le rendu des plaquettes si le repli est utilisé. Aucun accord artistique déduit de ces mesures.
