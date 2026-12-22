# Magasin vedette de l'aube (idée 1 du 22/12)

**Statut : Codé, Vérifié auto.** Éteint partout : `FeaturedStore` et `FeaturedStoreDev` = false. Il attend le choix de Cantin. Base 20759540 ; aucun Play, rien écrit dans Studio, rien poussé.

## Ce que le joueur verrait

Au lever du jour, une annonce à tous : « Kiosk has 2 guaranteed UNCOMMON boxes! », avec « Featured store · Zone 1 · until nightfall » dessous, 5 s à l'écran. Dans ce magasin, deux colis (un seul en zone 3) ont été remplacés par des colis de cette rareté. La nuit suivante, le tirage normal des rayons les remplace.

## Règles

- **Zone** : tirée à égalité entre la zone 1 et la dernière zone où le joueur le moins avancé atteint les deux chiffres du panneau (Strength et Speed). 
- **Joueurs très écartés** : si la zone médiane des présents dépasse d'au moins 2 zones celle du moins avancé, une aube sur deux va dans cette zone médiane. La moitié des présents au moins peut la braquer. Exemple, un débutant et un joueur de zone 6 : zone 1, puis zone 6. Avec quatre débutants sur six, la médiane reste la zone 1 : pas d'alternance.
- **Colis** : deux au plus, un en zone 3 (`BoxesByZone`), pris parmi ceux qui valent moins que la rareté garantie. Aucun colis n'est baissé ni ajouté, et la Luck ne change pas : le colis s'ouvre comme tout colis de sa rareté.
- **Rareté garantie** : celle juste au-dessus du colis typique de la zone (la médiane des chances des rayons). Zones 1 et 2 : Uncommon ; 3 et 4 : Rare ; 5 : Epic ; 6 : Legendary.
- **Jamais choisi** : le magasin de l'aube d'avant ; un magasin ouvert, en cours d'ouverture, au rideau en attente ou au remplissage reporté.
- **Rien** si le serveur est vide ou si aucun magasin ne convient. Rien non plus le premier jour d'un serveur neuf : il faut une aube.
- **Camion, fourgon, Fortune Tower, pluie** : pas touchés, ils ne sont pas dans la liste des magasins.

## Revenu ajouté

Calculé avec le vrai Config (`vedette-banc/revenu.luau`, table PROD) : 7,27 aubes par heure (jour de 8 min et nuit de 15 s), toutes les réussites au crochetage, aucun boost.

Chaque ligne suppose que toutes les aubes tombent dans cette zone, que tous les colis garantis sont pris et que chaque objet trouve une place exposée. C'est donc un **plafond**.

| Zone | Colis garanti, en colis moyens de la zone | Revenu ajouté au stock de la zone | $/s gagnés par heure de jeu, joueur moyen d'un serveur de 6 | Même chose, objet typique | Joueur seul sur le serveur |
| --- | --- | --- | --- | --- | --- |
| 1 | × 4,9 | +41 % | +1K | +80 | +6,3K |
| 2 | × 2,0 | +17 % | +14,7K | +1,1K | +88K |
| **3** (un colis) | **× 15,1** | **+72 %** | **+1,1M** | **+92K** | **+7M** |
| 4 | × 1,4 | +13 % | +29,4M | +2,3M | +176M |
| 5 | × 1,4 | +14 % | +7,4B | +580M | +44,6B |
| 6 | × 1,9 | +19 % | +1,9T | +153B | +11,8T |

- La moyenne est tirée par quelques objets très lourds (facteur poids × mutation : 21 en moyenne, 1,64 pour l'objet médian). « Objet typique » prend la médiane.
- **Zone 3** : un Rare n'y fait que 2 % des colis, donc environ 0,4 par nuit dans la zone. Avec un colis garanti, elle reste la zone la plus augmentée : +72 %, contre +144 % avec deux.

## À décider par Cantin

1. Garde-t-on l'idée ? Si oui : DEV seul d'abord, car elle touche l'argent.
2. Zone 3 : un colis garanti (réglé ainsi) lui convient-il, à +72 % ? À 0, le magasin serait annoncé sans colis : pour exclure la zone, il faudrait une règle de plus.

V0 du code : 2 colis (1 en zone 3), écart de 2 zones pour l'alternance, 5 s d'annonce, les textes, la médiane comme colis typique, le tirage égal entre zones.

## Code

- `src/server/Services/FeaturedStoreService.luau` et `src/shared/Config/FeaturedStore.luau` : neufs.
- `Config/Features` : bloc en fin de table, lu à chaque aube.
- `StoreHeistService` : 11 lignes avant `IsOpen`, une table `_Shelves` (`Stores`, `IsBusy`, `NameOf`, `Remove`, `Place`) qui donne accès aux fonctions existantes. Aucune ligne existante changée.

**Visuel** : aucun construit par le code. Marqueur facultatif proposé à Clément, si l'idée est retenue : `FX_FeaturedStore`, un Model dans `ReplicatedStorage/Assets`, pivot en bas au centre, à poser devant la vitrine du magasin choisi. Le code ne le lit pas encore.

## Preuves

- **Banc `vedette`** : 316 vérifications, 0 échec (allumé 303, coupé 13 ; le total bouge un peu selon les tirages). Vrais services de nuit et de braquage sur un faux Roblox. **23 mutants sur 23 rouges.** Lancé directement, donc sans reçu du lanceur.
- **Rayons et nuit** (12 bancs, par le lanceur, au commit d225e720 ; depuis, seuls `FeaturedStoreService` et `Config/FeaturedStore` ont changé, qu'aucun de ces bancs ne joue) : 9 verts (nuitnettoie, nuitmaison, nuitgel, murnuit, a229, a262, a36, a188, luckp3). 3 rouges, déjà rouges avant ce lot :
  - a239 (M1c) : cherche un texte de `StoreHeistService` absent aussi de la base ; mêmes échecs sur les deux arbres, lancé directement ;
  - a254 (A4c) et a517 (V1, V3) : dans la liste des rouges anciens de `bancs-rouges-2212.md`, mêmes motifs sur d'autres commits. Pas relancés sur la base.
- **Typecheck A/B** : 28 / 1 des deux côtés, aucune différence.
- **Pas prouvé** : le bandeau à l'écran, l'intérêt du rendez-vous. Aucune mesure de fréquentation n'est codée ; il n'y a qu'une ligne au journal du serveur à chaque aube.

## À faire à la fusion

- Lanceur, à ajouter au tableau (je n'ai pas touché ce fichier partagé) : `"vedette:$REPO/tools/ironix/bancs/vedette-banc/run.sh:$REPO"`
- Réserve, section B : « Magasin vedette de l'aube · `FeaturedStore` : éteint · choix de Cantin · banc `vedette` ».
