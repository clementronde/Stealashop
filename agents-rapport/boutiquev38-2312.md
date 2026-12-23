# Lot boutiquev38 (23/12) : le code lit la boutique v38 de Clément (L-1008)

Suite de `agents-rapport/shopshield-2312.md`, points 1 et 2 de « Ce qui manque ». Statut : Codé, bancs ci-dessous. Rien vu en jeu. La v38 reste éteinte, rien n'est renommé dans la place, aucun interrupteur nouveau.

## Comment le code choisit

- Il lit toujours `UI_RobuxShop_v2`, et regarde ce qu'il contient : au moins un `Template_<Clé d'offre>` et pas de `Template_Cash` (propre à la v26) = écran v38. L'écran d'aujourd'hui garde son chemin.
- **Modèle d'une carte, dans l'ordre** :
  1. `Template_<Clé>` de la section : image et textes de Clément. Le code n'écrit que le prix et, pour un pack, le vrai montant (« +$432K »).
  2. Palier ×4 à ×64 : la carte ×2 de son échelle, avec « ×4 », « ×8 »… écrit à la place de « ×2 ».
  3. `Template` : nom et effet de la Config, icône de `Config/Monetization`. « BEST VALUE » et le titre de l'autre offre sont cachés. Icône absente de la place : carte sans image, jamais celle d'une autre offre. `Template` sans `Icon` : l'offre n'est pas montrée.
- **`DealsSection`** : une carte ×N Cash et une carte ×N Speed, au palier suivant de chaque joueur. Exemples `Preview_*` retirés, section cachée si vide.
- Prix lu chez Roblox (« Buy » avant), clic = le produit de la carte, par le même chemin qu'avant. Sur `Template` et les paliers, prix centré avec l'icône Robux.

## Écart avec la demande, à confirmer

La demande citait « les ×2 de 30 min » pour `DealsSection`. J'y ai mis les **×2 permanents** (gamepasses `DoubleCash`, `DoubleSpeed`) : les cartes de Clément s'appellent `Template_DoubleCash` et `Template_DoubleSpeed`, elles disent « FOREVER », et sa note parle du palier suivant (199, 399, 799). Un ×2 de 30 min sous « FOREVER » tromperait l'acheteur. Les ×2 de 30 min (`CashX2`, `SpeedX2`) sont dans Boosts, avec leur icône.

## Offres sans modèle dans la v38 (elles passent par `Template`)

Cash 30 min, 3 h, 5 h ; Speed 30 min, 3 h ; ×2 Cash et ×2 Speed de 30 min ; Lock 10 min. À Clément de dire : modèle à faire, ou offre à retirer.

## Pour allumer la v38

1. **Ironix** : fusionner ce lot.
2. **Clément**, dans la place DEV : ranger l'actuelle `UI_RobuxShop_v2` dans `ServerStorage/MapBackups`, puis renommer `UI_RobuxShop_v2_F2R` en `UI_RobuxShop_v2`. Laisser `Enabled` à false : le code l'ouvre.
3. **Ironix**, dans la même publication : `ExclusiveCrateFiveDev = true` dans `Config/Features` (pas par Configs). Sans lui, 5 cases pour 6 objets : la caisse sort de la vente, le reste vend.
4. **Cantin** : publier le DEV, fermer les anciens serveurs (ils tirent encore 6 objets).
5. **Panneau du hub à 5 cases** : pas nécessaire ce jour-là. Tant qu'il a 6 cases, la caisse du hub n'est pas vendue ; celle de la boutique l'est. Elle revient quand Clément pose le panneau et que la place est publiée.
6. **PROD** : mêmes gestes avec `ExclusiveCrateFive = true`, après l'oui de Cantin et un achat essayé.

Retour arrière : remettre l'ancien écran sous le nom `UI_RobuxShop_v2`, `ExclusiveCrateFiveDev = false`, republier.

## Pas vérifié

- Un Play tournait : la v38 n'a pas été relue ce soir. Les noms et les textes viennent du relevé d'avant ; les images de fond (`Backdrop`) n'ont pas été regardées. Si celle de `Template` montre un objet précis (+4 Displays, 12 HOURS…), les 8 offres ci-dessus l'auraient derrière leur icône : à demander à Clément, ou à regarder avant l'étape 2.
- Ordre des cartes : celui de la Config (10 min, 30 min, 1 h…), pas forcément celui de la maquette.

## Preuves

- Banc neuf `boutiquev38` : un cas par offre en vente (section, modèle, textes, image, prix Roblox volontairement différent de la Config, produit acheté), les 10 passages de palier, MAX, bouclier en vente, `DealsSection` absente, `Template` sans `Icon`. 12 mutants, tous rouges.
- **Boutique actuelle inchangée** : 1 240 lignes relevées (chaque pièce de l'écran v26 du banc catalogue950, en 3 états, et 19 clics d'achat), identiques à celles du code d'avant (fa223840).
- Lancement `20261223-194927-2eb38ff6`, 12 bancs sur 12 en SUCCES, validation OUI pour l'arbre du commit : boutiquev38 et ses mutants, shopshield et ses mutants, boutique1412, boutique1612, boutiquev26, p1boutique, catalogue950, cadeau, offres984, bouclierachat. Typecheck 28 / 1, aucune nouvelle erreur.
- Inscrits au lanceur : `boutiquev38`, `boutiquev38mut`.
