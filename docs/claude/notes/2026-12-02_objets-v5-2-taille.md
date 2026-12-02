> **Validée par Clément le 02/12/2026** (« ok pour règle proposée ») : facteur ×2,5, minimum 2 studs, maximum 7. Liaison L-591. Copie du paquet du chef 3D du 01/12 ; les tailles réelles sont ses estimations.

# Paquet chef 3D, 01/12 : objets v5.2, une règle de taille unique (suite au retour de Clément sur les piles)

Retour de Clément : « Il faut garder un ratio quand même de taille, les piles ne sont pas aussi grandes d'habitude. » Je n'ai rien changé dans `Config` ni dans le DEV. J'ai seulement lu le présentoir de la boutique dans le DEV. Aucun crédit dépensé.

## La règle proposée
**Taille affichée (plus grande dimension, en studs) = taille réelle (m) × 3,06 × 2,5, bornée entre 2 et 7.**
- **3,06 studs par mètre** : le R15 fait 5,5 studs du pied au haut de la tête (mesuré dans le LAB), soit un humain de 1,80 m.
- **× 2,5** : le même facteur d'exagération pour tous, pour que les objets se lisent depuis la caméra du jeu.
- **Minimum de 2 studs** : c'est les 2/3 du présentoir de la boutique (`DisplayStand`, un bloc de 3 × 1 × 3 lu dans le DEV, avec un présentoir tous les 10 studs). En dessous, l'objet se perd sur le présentoir. 18 objets sur 54 y sont remontés : bagues, écouteurs, smartphone, piles, cartes… Tous des objets qui tiennent dans la main.
- **Maximum de 7 studs** : le plus grand minimum d'aujourd'hui (Mythique et Secret), un peu plus haut qu'un R15. 8 objets y sont ramenés : télé, horloge de parquet, armure, tableau de maître, palette, pile de sacs, chariot de lingots, montagne de pièces.
- Les proportions de chaque objet sont gardées : les trois dimensions sont réduites ou agrandies ensemble.
- **Les 3 objets de l'essai** : piles 0,10 m → 0,8 stud, remontées à **2,0** ; console 0,40 m → **3,1** ; chandelier 0,50 m → **3,8**. Les piles restent petites à côté de la console. Le chandelier arrive un peu au-dessus de la console, parce qu'il est plus grand en vrai.

## Planche
`StealAShop-Art/Items/V5_Meshy_Essai/planche_regle_taille_v52.jpg`.
- Deux rangées : en haut, les tailles de la fiche v5.2 (4, 5 et 5 studs) ; en bas, la règle proposée (2,0, 3,1 et 3,8).
- Les objets sont posés sur des présentoirs de 3 × 1 × 3, à côté d'un R15.
- Ce sont les modèles de l'essai, seulement remis à l'échelle. Rendu Blender.

## Ce que ça change pour Cantin (si Clément valide), avec L-559
- Aujourd'hui, `Config/DisplaySize` grossit tout objet jusqu'au **minimum de sa rareté** : 4 studs pour Commun à Rare, 5 pour Épique et Légendaire, 7 pour Mythique, Secret et Divin (fourchettes de Clément, L-354). Puis il ajoute un grossissement par le poids, de ×1,25 à ×2. Même un pack de piles modélisé petit sortirait donc à 4 studs, voire plus.
- **Ma proposition** :
  - nous livrons chaque `ITM_` à sa taille de règle : pivot en bas, plus grande dimension du tableau ci-dessous ;
  - côté code, le minimum par rareté passe à 2 studs pour tous, sans facteur de rareté qui agrandit (×1) ;
  - le grossissement par le poids est à revoir par Cantin : il casse le ratio s'il reste à ×1,5 ou ×2 ;
  - la limite de place sous le plafond du présentoir (`FitSize`) reste la même.
- La valeur de la rareté se lit déjà par le halo de rareté et par l'effet de l'objet, plus par la taille.
- Valeurs à trancher par Clément : le facteur ×2,5, le minimum de 2 et le maximum de 7.

## Les 54 nouveaux objets : taille de la fiche v5.2 et taille proposée
Les tailles réelles sont mes estimations : la plus grande dimension d'un objet courant, ou ce que l'objet montre sur le présentoir. Une colonne vide = entre les deux bornes.
| Zone | Rareté | ItemId | Nom | Taille fiche v5.2 | Taille réelle (plus grande dimension) | Proposée (plus grande dimension) | Taille proposée | |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| 1 | Commun | `Z1_BocalBonbons` | Candy Jar | 2,5 × 2,5 × 4,0 (max 4,0) | 0,30 m, bocal de comptoir | **2,3** | 1,4 × 1,4 × 2,3 |  |
| 1 | Commun | `Z1_PackPiles` | Battery Pack | 4,0 × 2,0 × 3,0 (max 4,0) | 0,10 m, 9 piles D | **2,0** | 2,0 × 1,0 × 1,5 | au minimum |
| 1 | Commun | `Z1_RouleauTickets` | Lottery Ticket Roll | 4,0 × 2,0 × 3,0 (max 4,0) | 0,25 m, rouleau en distributeur | **2,0** | 2,0 × 1,0 × 1,5 | au minimum |
| 1 | Commun | `Z1_CartesCadeaux` | Gift Card Stack | 4,0 × 1,0 × 3,0 (max 4,0) | 0,15 m, paquet de cartes | **2,0** | 2,0 × 0,5 × 1,5 | au minimum |
| 1 | Commun | `Z1_PotAPourboires` | Tip Jar | 2,5 × 2,5 × 4,0 (max 4,0) | 0,20 m, pot en verre | **2,0** | 1,2 × 1,2 × 2,0 | au minimum |
| 1 | Commun | `Z1_RouleauxPieces` | Coin Rolls | 4,0 × 2,0 × 2,5 (max 4,0) | 0,15 m, fagot de rouleaux | **2,0** | 2,0 × 1,0 × 1,2 | au minimum |
| 1 | Commun | `Z1_MontreDigitale` | Digital Watch | 3,0 × 1,5 × 4,0 (max 4,0) | 0,10 m, montre, bracelet fermé | **2,0** | 1,5 × 0,8 × 2,0 | au minimum |
| 1 | Commun | `Z1_BatterieExterne` | Power Bank | 4,0 × 2,0 × 2,5 (max 4,0) | 0,15 m, batterie de poche | **2,0** | 2,0 × 1,0 × 1,2 | au minimum |
| 1 | Peu commun | `Z1_SacDeMonnaie` | Coin Bag | 3,0 × 3,0 × 4,0 (max 4,0) | 0,35 m, sac de banque | **2,7** | 2,0 × 2,0 × 2,7 |  |
| 1 | Peu commun | `Z1_CaisseMetal` | Cash Box | 4,0 × 3,0 × 2,0 (max 4,0) | 0,30 m, caisse en métal | **2,3** | 2,3 × 1,7 × 1,1 |  |
| 1 | Peu commun | `Z1_TiroirCaisse` | Cash Drawer (objet du tuto) | 4,0 × 3,0 × 2,0 (max 4,0) | 0,41 m, tiroir de caisse | **3,1** | 3,1 × 2,3 × 1,6 |  |
| 2 | Peu commun | `Z2_BoiteChocolats` | Luxury Chocolate Box | 4,0 × 3,0 × 1,5 (max 4,0) | 0,35 m, grande boîte | **2,7** | 2,7 × 2,0 × 1,0 |  |
| 2 | Peu commun | `Z2_OursGardeRoyale` | Limited Royal Guard Teddy | 3,0 × 2,5 × 4,0 (max 4,0) | 0,45 m, ours en peluche | **3,4** | 2,6 × 2,1 × 3,4 |  |
| 2 | Peu commun | `Z2_VoitureTelecommandee` | Limited RC Car | 4,0 × 3,0 × 2,5 (max 4,0) | 0,45 m, voiture en coffret | **3,4** | 3,4 × 2,6 × 2,1 |  |
| 2 | Peu commun | `Z2_TrainMiniature` | Collector Model Train | 4,0 × 2,0 × 3,0 (max 4,0) | 0,50 m, locomotive en coffret | **3,8** | 3,8 × 1,9 × 2,9 |  |
| 2 | Peu commun | `Z2_RobotJouet` | Vintage Tin Robot | 3,0 × 2,0 × 4,0 (max 4,0) | 0,30 m, robot en fer-blanc | **2,3** | 1,7 × 1,1 × 2,3 |  |
| 2 | Peu commun | `Z2_FigurineCollection` | Sealed Collector Figure | 3,0 × 2,0 × 4,0 (max 4,0) | 0,30 m, figurine en boîte | **2,3** | 1,7 × 1,1 × 2,3 |  |
| 2 | Peu commun | `Z2_CarteHolo` | Graded Holo Card | 3,0 × 0,6 × 4,0 (max 4,0) | 0,14 m, carte en boîtier gradé | **2,0** | 1,5 × 0,3 × 2,0 | au minimum |
| 2 | Rare | `Z2_OeufChocolatOr` | Gold Chocolate Egg | 3,0 × 3,0 × 4,0 (max 4,0) | 0,30 m, gros œuf | **2,3** | 1,7 × 1,7 × 2,3 |  |
| 2 | Rare | `Z2_BoiteAMusiqueOr` | Golden Music Box | 4,0 × 3,0 × 3,0 (max 4,0) | 0,20 m, boîte à musique | **2,0** | 2,0 × 1,5 × 1,5 | au minimum |
| 2 | Rare | `Z2_ChateauBriques` | Sealed Brick Castle | 4,0 × 4,0 × 4,0 (max 4,0) | 0,55 m, grand coffret | **4,2** | 4,2 × 4,2 × 4,2 |  |
| 2 | Rare | `Z2_FigurineEditionOr` | Gold Edition Figure | 3,0 × 2,0 × 4,0 (max 4,0) | 0,30 m, figurine | **2,3** | 1,7 × 1,1 × 2,3 |  |
| 3 | Rare | `Z3_EcouteursSansFil` | Wireless Earbuds | 4,0 × 3,0 × 3,0 (max 4,0) | 0,06 m, boîtier d'écouteurs | **2,0** | 2,0 × 1,5 × 1,5 | au minimum |
| 3 | Rare | `Z3_ManettePro` | Pro Controller | 4,0 × 2,0 × 2,5 (max 4,0) | 0,16 m, manette | **2,0** | 2,0 × 1,0 × 1,2 | au minimum |
| 3 | Rare | `Z3_CasqueAudio` | Noise-Cancel Headphones | 4,0 × 2,0 × 4,0 (max 4,0) | 0,20 m, casque | **2,0** | 2,0 × 1,0 × 2,0 | au minimum |
| 3 | Rare | `Z3_ConsolePortable` | Handheld Console | 4,0 × 1,0 × 2,0 (max 4,0) | 0,30 m, console portable | **2,3** | 2,3 × 0,6 × 1,1 |  |
| 3 | Rare | `Z3_Smartphone` | Smartphone (pilote de style) | 2,2 × 0,6 × 4,0 (max 4,0) | 0,16 m, téléphone | **2,0** | 1,1 × 0,3 × 2,0 | au minimum |
| 3 | Épique | `Z3_Tablette` | Tablet | 5,0 × 0,7 × 3,8 (max 5,0) | 0,28 m, tablette | **2,1** | 2,1 × 0,3 × 1,6 |  |
| 3 | Épique | `Z3_CasqueVR` | VR Headset | 5,0 × 3,5 × 3,0 (max 5,0) | 0,20 m, casque VR | **2,0** | 2,0 × 1,4 × 1,2 | au minimum |
| 3 | Épique | `Z3_ConsoleNextGen` | Next-Gen Console | 3,3 × 2,2 × 5,0 (max 5,0) | 0,40 m, console de salon | **3,1** | 2,0 × 1,3 × 3,1 |  |
| 3 | Épique | `Z3_TeleEcranPlat` | Flat-Screen TV | 5,0 × 1,0 × 3,5 (max 5,0) | 1,20 m, télé 55 pouces | **7,0** | 7,0 × 1,4 × 4,9 | au maximum |
| 4 | Épique | `Z4_MontreGousset` | Gold Pocket Watch | 3,8 × 1,2 × 5,0 (max 5,0) | 0,12 m, montre et sa chaîne | **2,0** | 1,5 × 0,5 × 2,0 | au minimum |
| 4 | Épique | `Z4_CollierPerles` | Pearl Necklace | 5,0 × 2,0 × 4,0 (max 5,0) | 0,35 m, collier sur un buste | **2,7** | 2,7 × 1,1 × 2,1 |  |
| 4 | Épique | `Z4_BraceletDiamants` | Diamond Tennis Bracelet | 5,0 × 2,0 × 3,0 (max 5,0) | 0,08 m, bracelet | **2,0** | 2,0 × 0,8 × 1,2 | au minimum |
| 4 | Épique | `Z4_BagueDiamant` | Diamond Ring | 3,8 × 1,2 × 5,0 (max 5,0) | 0,03 m, bague | **2,0** | 1,5 × 0,5 × 2,0 | au minimum |
| 4 | Épique | `Z4_BagueEmeraude` | Emerald Ring | 3,8 × 1,9 × 5,0 (max 5,0) | 0,03 m, bague | **2,0** | 1,5 × 0,8 × 2,0 | au minimum |
| 4 | Légendaire | `Z4_HorlogeComtoise` | Golden Grandfather Clock | 2,5 × 1,5 × 5,0 (max 5,0) | 2,00 m, horloge de parquet | **7,0** | 3,5 × 2,1 × 7,0 | au maximum |
| 4 | Légendaire | `Z4_HorlogeAstronomique` | Golden Astronomical Clock | 3,0 × 2,0 × 5,0 (max 5,0) | 0,60 m, horloge de cheminée | **4,6** | 2,7 × 1,8 × 4,6 |  |
| 4 | Légendaire | `Z4_CollierDiamants` | Diamond Necklace | 4,0 × 2,0 × 5,0 (max 5,0) | 0,35 m, collier sur un buste | **2,7** | 2,1 × 1,1 × 2,7 |  |
| 5 | Légendaire | `Z5_ChandelierOr` | Gold Candelabra | 3,8 × 1,9 × 5,0 (max 5,0) | 0,50 m, chandelier à 5 branches | **3,8** | 2,9 × 1,5 × 3,8 |  |
| 5 | Légendaire | `Z5_VasePorcelaine` | Imperial Porcelain Vase | 3,1 × 3,1 × 5,0 (max 5,0) | 0,60 m, grand vase | **4,6** | 2,8 × 2,8 × 4,6 |  |
| 5 | Légendaire | `Z5_TableauCadreOr` | Gold-Framed Painting | 5,0 × 0,6 × 4,4 (max 5,0) | 0,90 m, tableau encadré | **6,9** | 6,9 × 0,8 × 6,1 |  |
| 5 | Légendaire | `Z5_GlobeOr` | Antique Gold Globe | 4,0 × 4,0 × 5,0 (max 5,0) | 0,50 m, globe sur pied | **3,8** | 3,1 × 3,1 × 3,8 |  |
| 5 | Légendaire | `Z5_BusteMarbre` | Marble Bust (laurier doré) | 3,8 × 2,5 × 5,0 (max 5,0) | 0,70 m, buste | **5,3** | 4,1 × 2,7 × 5,3 |  |
| 5 | Légendaire | `Z5_PenduleOr` | Antique Gold Clock | 4,0 × 2,0 × 5,0 (max 5,0) | 0,45 m, pendule de cheminée | **3,4** | 2,8 × 1,4 × 3,4 |  |
| 5 | Légendaire | `Z5_CoffretPieces` | Antique Coin Chest | 5,0 × 3,0 × 3,0 (max 5,0) | 0,45 m, coffret | **3,4** | 3,4 × 2,1 × 2,1 |  |
| 5 | Mythique | `Z5_AmphoreOr` | Golden Amphora | 4,0 × 4,0 × 7,0 (max 7,0) | 0,75 m, amphore | **5,7** | 3,3 × 3,3 × 5,7 |  |
| 5 | Mythique | `Z5_TableauDeMaitre` | Old Master Painting | 7,0 × 0,8 × 6,3 (max 7,0) | 1,50 m, grand tableau de maître | **7,0** | 7,0 × 0,8 × 6,3 | au maximum |
| 5 | Mythique | `Z5_ArmureDoree` | Gilded Armor | 3,8 × 2,5 × 7,0 (max 7,0) | 1,80 m, armure complète | **7,0** | 3,8 × 2,5 × 7,0 | au maximum |
| 6 | Mythique | `Z6_PileSacsDeBillets` | Money Bag Pile | 7,0 × 5,0 × 5,0 (max 7,0) | 1,20 m, pile de sacs | **7,0** | 7,0 × 5,0 × 5,0 | au maximum |
| 6 | Mythique | `Z6_CoffretDeDepot` | Safe Deposit Box | 7,0 × 4,2 × 4,2 (max 7,0) | 0,50 m, coffre de dépôt | **3,8** | 3,8 × 2,3 × 2,3 |  |
| 6 | Mythique | `Z6_MontagnePiecesOr` | Gold Coin Mountain | 7,0 × 7,0 × 4,0 (max 7,0) | 1,00 m, tas de pièces | **7,0** | 7,0 × 7,0 × 4,0 | au maximum |
| 6 | Mythique | `Z6_PaletteBillets` | Cash Pallet | 7,0 × 7,0 × 5,6 (max 7,0) | 1,20 m, palette de billets | **7,0** | 7,0 × 7,0 × 5,6 | au maximum |
| 6 | Secret | `Z6_ChariotLingots` | Gold Bullion Cart | 7,0 × 4,0 × 5,0 (max 7,0) | 1,50 m, chariot de lingots | **7,0** | 7,0 × 4,0 × 5,0 | au maximum |

Fichiers : `StealAShop-Art/Items/V5_Meshy_Essai/tailles_v52_regle.md` et `.csv`. Script : `_scripts/tailles_regle.py`. Pour changer le facteur, le minimum ou le maximum : `EXAG`, `MIN_S`, `MAX_S` en tête du script ; il refait le tableau.
