# Boutique Robux : boutons cadeau et cartes Shop Shield (L-981), v23, validés par Clément le 23/12

Posé dans le DEV : boutons cadeau v2900, Shop Shield v2916. Tout va dans `UI_RobuxShop_v2_F2R` (boutique v38, écran éteint) ; `UI_RobuxShop_v2` ne bouge pas.

**1. Boutons cadeau, 10 offres.** Cadeau 36 pour un achat de 44, paquet 28, bas des deux boutons alignés, zone à toucher de 44. Les prix longs (249, 349, 399, 699, et X3 / X10 de la caisse) sont un peu réduits pour garder 6 px de chaque côté. Positions et tailles seulement : aucun nom ne change, rien à recoder. Garder les tailles de l'écran, ne pas recentrer `BuyButton` quand `GiftButton` est caché. Les cadeaux restent cachés tant que `RobuxGift` est éteint (DEV et PROD aujourd'hui).

**2. Shop Shield.** Nouvelle section cachée `Content.ShieldSection`, après `BoostsSection` : `SectionTitle`, `Subtitle`, `Grid`, avec `Template_BaseShield1h`, `Template_BaseShield24h`, `Template_BaseShield72h`. Dans une carte : `Backdrop`, `Duration`, `BuyButton.Price`, `GiftButton`, `BestValue` (72 h).
À brancher :
- `BaseShield1h / 24h / 72h` ont `Tab = "Boosts"` : les envoyer dans `ShieldSection.Grid` et montrer la section quand elles sont en vente (`fitContent` reprend la hauteur).
- La durée est dans `Duration` : ne pas la réécrire. Pas d'`Icon`, d'`ItemName` ni d'`Effect`.
- Survol et appui des autres boutons (`Motion.Button`, depuis le centre).
- `BaseShieldShop` reste éteint tant que les produits ne sont pas créés (Ids à 0). Prix déjà bons dans `Config/BaseShield` : 19, 59, 119.

Rappel : la v38 s'allume en même temps que `ExclusiveCrateFive` et le panneau du hub à 5 cases. Le bouton du HUD et la plaque « SHIELDED » ne sont pas dans ce lot.

**À recentrer par le code (cartes ×2 Speed et ×2 Cash)** : la maquette affiche 19, puis le code écrit le prix du palier suivant (199, 399, 799) et le chiffre déborde de 1 à 2 px à droite du bouton. Une position fixe ne peut pas convenir aux deux : après avoir écrit le prix, centrer l'icône Robux et le chiffre ensemble dans le bouton, avec 6 px libres au moins de chaque côté.

**Précision pour le branchement de `ShieldSection`** (lecture de `RobuxShopController`, 23/12, 18 h 40) : le contrôleur ne la connaît pas encore. Dans `buildV2`, envoyer `BaseShield1h`, `BaseShield24h` et `BaseShield72h` dans `ShieldSection.Grid` (modèles `Template_<clé>`), les retirer de `BoostsSection`, supprimer les `Preview_*` et mettre la section visible **avant** l'appel à `fitContent(current)` : la hauteur de la liste suit alors toute seule. Si elle est montrée ou cachée plus tard, rappeler `fitContent`. Ne pas ajouter simplement une 2e ligne `Tab = "Boosts"` dans `SECTIONS` : toutes les offres Boosts y seraient copiées aussi.
