# Pour Cantin : ce que la pose des écrans du 25/12 ne règle pas (suite de L-1050)

**État au 25/12 : les écrans sont prêts mais PAS encore posés dans le DEV** (accord de Clément attendu ; la version sera écrite dans L-1050). Les points 1, 2, 4 et 6 peuvent se coder sans attendre.

1. **Traps à retirer** : aucun écran n'en contient, la ligne vient du code. `Features.TrapsDev` à `false` (déjà `false` en PROD).
2. **Trails, défilement** : `AuraShopController` n'a pas le `fitCanvas` de `WeaponShopController` (écart de 48 px mesuré le 03/12 sur 21 cartes ; il y en a 27 maintenant). Y mettre la même fonction. Attention si l'écran est déjà posé (attribut de sauvegarde `2026-12-25_UI_defile_revenus`) : largeur de base d'une carte = `CellSize.X.Scale × CanvasSize.X.Scale` quand `CanvasSize.X.Scale > 0` (1/27 × 9 = 1/3), sinon les cartes deviennent minuscules.
3. **Upgrades, défilement** : `UI_Upgrades.Root.Window.List` avait un canevas nul. L'écran a maintenant un canevas fixe de 1,10 fenêtre (4 lignes). Ne pas mettre `AutomaticCanvasSize`. Si une 5e ligne arrive : canevas à recalculer.
4. **ODDS** : `UI_ChanceDetails.Blocker` (`Active`) couvre l'écran. À ajouter par sécurité : `ScrollingEnabled = false` sur `UI_RobuxShop_v2.Root.Window.List` tant qu'ODDS est ouvert, remis à la fermeture. `Modal` ne sert à rien ici (il libère la souris).
5. **Caisse exclusive** : rien à coder. `Odd_n.Income` existe maintenant, `RobuxShopController` l'écrit déjà ; `Hover = Grow` sur chaque case.
6. **Carte PURCHASED (L-999)** : l'écran `UI_Obtained` est complet. On ne la voit pas parce que `PurchaseShown` ne part que de `CashPackShown` ; les autres achats n'ont qu'un message. À envoyer pour chaque reçu payé par le joueur (pas pour un cadeau reçu), et à élargir dans `PurchasedCardController` :

| Achat | Tag | ItemName | Icon | Gain (GainIcon) |
| --- | --- | --- | --- | --- |
| Pack d'argent (déjà fait) | CASH PACK | 1 HOUR OF CASH | icône du pack | +$108K (visible) |
| Passe | GAME PASS | nom de la passe | icône de sa carte en boutique | son effet, 22 lettres au plus (caché) |
| Boost et Server Luck, Cash, Speed | BOOST ou SERVER BOOST | nom du boost | icône de sa carte | durée (caché) |
| Arme | WEAPON | nom | ICON_ de l'arme | son bonus (caché) |
| Trail | TRAIL | nom | ICON_Trail_ | son multiplicateur de vitesse (caché) |
| Pack de vitesse | SPEED PACK | nom du pack | icône du pack | vitesse gagnée (caché) |
| Starter Pack | STARTER PACK | STARTER PACK | icône de sa carte | argent donné (visible) |
| Shop Shield, Lock | SHOP SHIELD | durée | icône de sa carte | fin de la protection (caché) |
| Exclusive Crate ×1, ×3, ×10 | EXCLUSIVE CRATE | objet reçu ; le plus rare si plusieurs | ICON_Exclusive_ | son gain par seconde (visible) |

   Exclusive Crate : proposé APRÈS l'ouverture, pour ne pas dévoiler l'objet. Hors zone safe, pas d'ouverture : la carte s'affiche seule. Open Now : pas de carte, l'ouverture suffit. En PROD, `PurchasedCard` est encore à `false`.
7. **Trails zones 8 à 12** : il manque `ICON_Trail_Paws`, `_Runes`, `_Scarabees`, `_FeuDeDragon`, `_Maree`, dessinées, à publier par Clément. Les noms sont ceux de `Texture` dans `Config/Cosmetics`.
