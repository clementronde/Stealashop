# Écrans de L-1050 : points 6, 7, 8, 9, 18 et 19 (Clément et Cantin, 25/12)

Base `8b0dda89`. Statut : **Codé · Vérifié auto**, pas joué. Rien poussé, liaison pas touchée, place DEV seulement lue (Edit).
Interrupteurs (fin de `Config/Features`), coupé = exactement comme avant :
- `Screens2512` / `Screens2512Dev` = true : points 6, 7, 8, 9. La carte d'achat demande aussi `PurchasedCard` (DEV seul ; PROD encore à false).
- `StoreInfoNear` / `StoreInfoNearDev` = true : point 19.

## 6. Carte PURCHASED : pourquoi elle ne s'est pas montrée
Deux causes qui s'ajoutent :
1. En Team Test, le serveur se croyait dans le DEV publié et refusait tous les achats : rien n'était donné, donc rien à montrer. Corrigé par `1f714a80`.
2. Même achats rouverts, `PurchaseShown` ne partait que pour les packs d'argent (`CashPackShown`). Un gamepass, un boost ou la caisse n'avaient qu'un message de 2,4 s en bas (`UI_Toast`).

Correctif : `MonetizationService.Card` envoie `PurchaseShown` après chaque don Robux réussi et noté ; `PurchasedCardController.offerOf` écrit la carte d'après le tableau de Clément. Seul l'affichage s'ajoute : ni reçu, ni possession, ni ordre du don et de la sauvegarde ne changent, et une erreur d'envoi n'est qu'un avertissement.

| Achat | Où la carte part |
| --- | --- |
| Produit (boost, Server Luck / Cash / Speed, arme, trail, pack de Speed, Starter Pack, bouclier, verrou, bulle, +1 LEVEL, ×2 hors ligne, copie, offres selon l'endroit) | `processSale` et `retryPending`, juste après `WeeklyRobux` |
| Gamepass | `verifyPurchase` seulement : acheté et confirmé par Roblox, ou achat de test au DEV (`TestPurchases`) |
| Caisse ×1, ×3, ×10 | `grantCrate`, une fois l'ouverture lancée ou sautée ; le client attend la fin de toutes les ouvertures |

Jamais de carte : reçu déjà donné, cadeau reçu, essai gratuit, gamepass relu à l'arrivée, pub, Open Now (demande de Clément), cadeau acheté pour un autre (pas décidé).

Achats en argent du jeu : les cinq chemins (arme, trail, tapis et présentoirs, compétences, équipements) ont tous déjà leur message du serveur (« … bought! », « … upgraded … »), que rien ne cache pendant qu'une fenêtre est ouverte. Rien ne manque.

## 7. Upgrades
Cause : `UI_Upgrades.Root.Window.List` livré avec `ScrollingEnabled = false`, `CanvasSize` nul et `AutomaticCanvasSize = None` ; la 4e ligne passait sous le bord. Au DEV il y a 4 défenses : Lock, Reinforced Door, Door Repair et Traps (Display Glass est éteint partout). Sans Traps, il en reste 3 et tout tient, sur l'ancien écran aussi.
Le code laisse le canevas livré par Clément tel quel tant que les lignes y tiennent (son écran neuf, 4 lignes). Il ne l'agrandit que s'il manque de la place : ancien écran, ou 5e ligne un jour (Display Glass). Pas d'`AutomaticCanvasSize`. Traps pas touché.

## 8. Trails
Cause : celle de la boutique d'armes le 03/12. L'`AutomaticCanvasSize` d'une liste horizontale en grille s'arrête avant la fin (48 px pour 21 cartes ; 27 trails au DEV). Même remède (`fitCanvas`), avec la largeur de carte juste sur l'ancien écran et sur le nouveau (`CanvasSize.X.Scale > 0`).
Icônes : `ICON_Trail_Paws`, `_Runes`, `_Scarabees`, `_FeuDeDragon`, `_Maree` absentes de la place (lu en Edit) : à publier par Clément.
`fitCanvas` existe maintenant dans les deux contrôleurs (WeaponShopController n'était pas dans mes fichiers) : à réunir un jour.

## 9. ODDS
Cause : `UI_ChanceDetails` est un écran à part, posé au-dessus ; rien dans sa fenêtre n'arrêtait la molette ni le doigt, la liste d'en dessous les recevait. `ChanceView` coupe `ScrollingEnabled` de la liste à l'ouverture et rend la valeur d'avant : croix, boutique fermée, écran éteint par un autre code, réapparition.

## 18. $/s
`RobuxShopController` écrit déjà `Odd_<n>.Income` (et son ombre `F2R_Shadow_Income`) dans la section Crate : rien à coder. L'écran lu dans la place n'a pas encore cet élément ; il s'affichera dès que Clément pose le nouvel écran. Caisse du hub (`BB_ExclusiveShowcase`) : le revenu n'existe que dans le `Tooltip` au survol. Pour le voir sans survol, il faut un `Income` (TextLabel) directement dans chaque `Odd_<n>` et retirer celui du `Tooltip` : le code écrit le premier trouvé.

## 19. Panneaux des magasins
`BB_StoreInfo` n'est plus montré de loin. À 20 studs de la vitre au plus (là où sa barre de PV se montre), le panneau de ce magasin seul apparaît 8 px au-dessus de la barre et la suit. Une force ou une vitesse qui manque est rouge (plus d'orange). Vitrine cassée ou cachée au joueur : rien. Pendant le tuto (`TutorialStep` > 0) : le panneau d'avant, de loin.
Remplace la décision de Cantin du 14/12 (« on les voit de trop proche », `StoreInfoFar`, distance × 2) : à lui dire. Les panneaux plantés au sol (`StoreReqSign`) ne sont pas au-dessus des magasins : pas touchés.

## V0
Textes de la carte pour les offres hors du tableau (BOOST ×50 TREADMILL, TREADMILL +1 LEVEL, OFFLINE CASH, REVENGE) et leurs images (Decals déjà livrés) ; effets courts des gamepasses (22 lettres au plus) ; arme = « POWER: … » comme en boutique ; caisse : 1,5 s de calme avant la carte ; panneaux : 20 studs, 8 px.

## Preuves
- Banc neuf `ecrans2512` : vrai code, allumé et coupé, un scénario par point ; 37 mutants, tous rouges.
- `bandeau2212` et `l772` gardent leur règle : l'interrupteur neuf y est coupé.
- Typecheck : 28 / 1, comme la base.
- Voisins, code final (`c6dd6870`) : ecrans2512, bandeau2212, l772, l1001, achats1312, caisse5, robuxweek, cadeau, 8 SUCCÈS. Avant la dernière retouche de la carte (`fa5ce587`) : upgclic, l801, oddsfix, oddsconform, boutiquev38, finitions2412, fidelitechase, petitssons, auras, hudmaskintent, retour2212, luckpaliers, publicationpaires, bandeaux, tous SUCCÈS.
- `MonetizationService` touché : relecture profonde à faire avant la fusion (règle des achats Robux).

## Reste
- Jouer : un achat de chaque sorte, défilement au téléphone et à la manette (la mise en page est calculée d'après des mesures de la place, pas vue).
- `ScrollBarThickness = 0` sur la liste d'Upgrades : elle défile sans barre visible ; à Clément s'il en veut une (8, comme ses autres listes).
- Même défaut de livraison sur `UI_Rewards.Root.Window.PlaytimePage.List` (`ScrollingEnabled = false`, canevas nul) : sans effet si toutes ses lignes tiennent ; pas vérifié.
