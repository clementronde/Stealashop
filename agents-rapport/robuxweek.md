# TOP ROBUX WEEK (WeeklyRobuxBoard, Cantin 18/12, L-975) — rapport

Statut : **Codé · Vérifié auto** (relecture profonde à faire par le chef avant fusion : touche aux achats Robux). Rien poussé.

- Base `2134e97c`, commit du code et du banc `0482cf42`, puis ce rapport (branche `worktree-agent-ac8b9b1e1796c001b`).
- Bancs : `/c/StealAShop/.lancements-bancs/20261218-161743-0482cf42` : 11 SUCCES (robuxweek, robuxweekmut, giftvan, giftzone, l6record, adminv6b, achats1312, achatsdecisions, l467offres, robuxcrate, cadeau) ; Validation OUI pour l'arbre `src` `ca0ec20e` = commit `0482cf42`.
- Typecheck A/B : A 28 / 1, B 28 / 1, aucune différence, require inconnus 0.
- Banc inscrit au lanceur des notes (fin du tableau BANCS) : `robuxweek`, `robuxweekmut` (`planifier` ne les trouve sur `/c/StealAShop` qu'après la fusion).

## Ce qui est codé

| Fichier | Changement |
| --- | --- |
| `Config/Features` | `WeeklyRobuxBoard = true`, `WeeklyRobuxBoardDev = true` (fin de table) |
| `Config/WeeklyLeaderboard` | stat `WeeklyRobux` (Title « TOP ROBUX WEEK », store `LeaderboardWeek_Robux`, entier, `WeeklyRobuxRank`, `NoReward = true`), ajoutée à `Order` et `BoardNames` |
| `WeeklyLeaderboardService` | `ROBUX_ON` (X, ou XDev dans le jeu DEV, lu au chargement) ; `ORDER` sans WeeklyRobux si coupé ; `WeeklyBoard.Robux` du profil (créé seulement par `AddRobux`, remis à 0 au changement de semaine, compte comme semaine jouée) ; `AddRobux(player, amount)` sans yield ; récompense et lecture des semaines finies sautées pour `NoReward` ; texte du panneau « 157 R$ » |
| `MonetizationService` | `MonetizationService.WeeklyRobux(player, source)` (prix de Config : lot de caisse, palier, produit, ou gamepass ; pub exclue ; pcall) appelé dans `processSale` juste après le don réussi d'un PurchaseId neuf, dans `retryPending` après un don refait (entrée retirée), et dans `verifyPurchase` quand Roblox confirme la possession d'un gamepass pas encore possédé |
| `Types/Profile` | `WeeklyBoard.Robux: number?` (facultatif, pas dans TEMPLATE : coupé = aucune écriture de profil) |

Aucune logique d'achat changée. TEST : reçus refusés avant (PurchasesDisabled), rien compté.

## V0 et hypothèses (à dire à Cantin)

1. Serveur privé : les Robux y sont comptés dans le profil (vrai paiement) et écrits au classement depuis un serveur public (les autres stats y restent gelées).
2. Don en erreur (PendingGrants) : compté seulement quand le don refait réussit ; plafond d'essais atteint : jamais compté.
3. **Cadeaux Robux (RobuxGift, en Réserve)** : pas comptés, `GiftService` hors du périmètre du brief. À brancher (une ligne après la notation du PurchaseId de l'acheteur) quand les cadeaux sortent.
4. Gamepass acheté hors du jeu (page web) : pas compté. Risque résiduel : une fin d'achat forgée pour un gamepass vraiment possédé, avant la réponse de Roblox à l'arrivée et sans cache, compte son prix une fois (Robux réellement dépensés, jamais deux fois).
5. Comptes développeurs cachés comme dans les autres classements ; affichage « N R$ ».
6. Panneau ou statue posés avec l'interrupteur coupé : une ligne « Stat inconnue, panneau ignoré » dans la sortie, rien d'autre.

## Banc `robuxweek` (100 vérifications, passes on / off / test) et `robuxweekmut` (5 mutants, tous rouges)

Reçu produit → +29 une fois ; rejoué → rien ; 2e achat → 58 ; gamepass confirmé → +99 ; fin rejouée → rien ; client menteur (pas possédé, gamepass inconnu, wasPurchased faux, produit inconnu) → rien ; store de la semaine écrit, rang 1, statue, lignes du panneau ; nouvelle semaine → 0, aucun objet donné, nouveau store ; compteur sauvegardé. Coupé : achat livré comme avant, aucun champ, aucun store, aucun attribut. Mutants : rejoue, passdouble, menteur, semaine, coupe.

## Ce que Cantin doit jouer

Règle C2 (achats) : un achat réel en DEV publié (un produit et un gamepass), puis voir sa ligne sur le panneau de Clément quand il sera posé (L-975, côté Clément).
