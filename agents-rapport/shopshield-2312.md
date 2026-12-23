# Lot shopshield (23/12) : cartes Shop Shield, prix des paliers centré, état de la boutique v38

Demandes : L-981 et `docs/claude/notes/2026-12-23_poses_soir/boutique_cadeaux_shop_shield.md` (avec la précision de 18 h 40). Statut : Codé, bancs ci-dessous. Rien vu en jeu.

## Ce qui change pour le joueur

- **Boutique d'aujourd'hui (`UI_RobuxShop_v2`)** : sur les cartes ×N Cash et ×N Speed, l'icône Robux et le prix du palier sont centrés ensemble dans le bouton, 6 px libres au moins de chaque côté. Le bouton ne bouge pas. Rien d'autre.
- **Boutique v38, une fois en place et le bouclier en vente** : section Shop Shield, trois cartes de Clément (1 h, 24 h, 72 h). Aujourd'hui : rien de visible, `BaseShieldShop` éteint, Ids à 0, aucun produit créé.

## Noms lus

- `ShieldSection.Grid.Template_BaseShield1h / 24h / 72h`, `BuyButton`, `Price`, `GiftButton`. `Duration` n'est ni lue ni écrite. `Template` (copie de la 1 h) n'est jamais utilisé.
- `BuyButton.Content` : `RobuxIcon`, `Price`, `F2R_Shadow_Price` ; contour de `Price` et contours de l'icône pris en compte.
- Contrat : 7 entrées facultatives (`Contract/UI`). Sur l'écran d'aujourd'hui, le ContractChecker les dit en orange (« absent, facultatif »), jamais en rouge.

## Règles et V0

- Précision de Clément suivie : les trois durées sortent de Boosts, les `Preview_*` sont supprimées, la section est visible avant `fitContent`, la hauteur de la liste suit. Pas de 2e ligne `Tab = "Boosts"`. Le bouclier est en vente ou non dès le chargement : la section ne change pas en cours de route.
- Aucune taille de Clément n'est figée dans le code : places, tailles et contours sont lus sur l'écran. Sa retouche d'espacement passe sans rien changer ici.
- Une durée sans son propre `Template_<Clé>` n'est montrée nulle part (une ligne en Studio) : comme `Duration` n'est pas réécrite, une autre carte vendrait la mauvaise durée.
- Sans `ShieldSection` (écran d'aujourd'hui), un bouclier en vente irait dans Boosts, comme avant ce lot.
- Prix : lu chez Roblox, « Buy » tant qu'il ne l'est pas (`RobuxPriceStrict`) ; chemin d'achat inchangé.
- Centrage : interrupteur `RobuxPriceCenter` (visuel, allumé partout) ; coupé = places de la maquette. Seulement les cartes à paliers. « Buy », « Soon », « MAX » : places de Clément.
- Marge V0 : 7,6 % du bouton, soit 6 px sur le plus petit (79 px, boutique d'aujourd'hui à 667 de large). Icône et chiffre d'un prix long sont réduits du même facteur, comme Clément l'a fait à la main sur le 349.
- Tout est en Scale : rien à refaire quand l'écran change de taille ou au survol. Coût : une mesure de texte par prix, une fois ; rien par image.

## Boutique v38 : où en est l'allumage

**Posé dans la place DEV (lu en Edit le 23/12)** : `UI_RobuxShop_v2_F2R`, éteinte ; caisse à 5 cases (`Odd_1` à `Odd_5`, 60, 25, 10, 4, 1 %) ; `ShieldSection` cachée ; `DealsSection`, `Featured`, `VipFeatured`.

**Ce qui manque**

1. **Côté code (bloquant, pas dans ce lot)** : la v38 a un modèle par offre (`Template_<Clé>` : `Template_Cash60`, `Template_FastOpen`…), chacun avec son image. Le code ne lit ces noms que dans `ShieldSection` ; ailleurs il cherche ceux de la v26 (`Template_Cash`…), absents de la v38, et copie `Template` pour toutes les offres. Allumée aujourd'hui : tous les gamepasses de la grille porteraient l'image de +4 Displays, tous les packs de Cash celle de 12 HOURS avec « BEST VALUE », tous les packs de Speed celle de 8 HOURS, tous les boosts celle de Luck ×3.
2. **`DealsSection` n'est pas lue** : ses cartes d'exemple ×2 SPEED et ×2 CASH resteraient affichées, à 19, sans rien vendre.
3. **À demander à Clément** : aucun modèle pour Cash 30 min, 3 h, 5 h ; Speed 30 min, 3 h ; ×2 Cash et ×2 Speed de 30 min ; Lock 10 min. Offres retirées, ou modèles à faire ? Et l'image des paliers ×4 à ×64 dans `DealsSection` (seul ×2 existe).
4. **`ExclusiveCrateFive`** : codé, éteint partout. À allumer dans la même publication que la v38 : 5 cases contre 6 objets, sinon la caisse sort de la vente (le reste de la boutique vend).
5. **Panneau du hub** (`BB_ExclusiveShowcase`) : encore 6 cases (`Odd_6` présente). Script prêt chez Clément.
6. Renommer la v38 en `UI_RobuxShop_v2` (l'ancienne en sauvegarde) : le code ne lit que ce nom.

**Sans le panneau du hub ?** Côté panneau, oui : avec `ExclusiveCrateFive` allumé et un panneau à 6 cases, seule la caisse du hub n'est plus vendue ; celle de la boutique l'est, sans erreur. Mais la v38 ne doit pas s'allumer avant les points 1 et 2. (Lu dans le code et la place, pas essayé en jeu.)

## Preuves

- Banc neuf `shopshield` : passes v38, v26, eteint, id0, partiel, coupe ; Ids de banc 9101 à 9103 posés sur la copie seulement ; les prix de la Config de 19 à 799, plus 899, 999 et 1299 ; boutons à 667, 844 et 1920 de large (calculés depuis les tailles lues dans la place, pas vus à l'écran) ; largeurs des chiffres mesurées dans Studio.
- 12 mutants, tous rouges (dont : mauvaise durée vendue, produit pas créé montré, carte aussi dans Boosts, section hors du défilement, moins de 6 px, prix pas réduit).
- Lancement `20261223-191936-bbd21fc4`, 10 bancs sur 10 en SUCCES, validation OUI pour l'arbre du commit : shopshield, shopshieldmut, boutique1412, boutique1612, boutiquev26, p1boutique, catalogue950, cadeau, offres984, bouclierachat. Typecheck 28 / 1, aucune nouvelle erreur.
- Inscrits au lanceur : `shopshield`, `shopshieldmut`.

## À regarder en jeu

Au passage dans la boutique d'aujourd'hui : le prix des cartes ×N Cash et ×N Speed, bien au milieu du bouton. Aucune fiche de test.
