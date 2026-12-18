# Luck additive, règle B : implémentation dans le DEV (18/12, nuit)

Base `b4e4b567`. Branche `worktree-agent-a5de388cb553f2854`, 3 commits `Code : Luck additive, règle B (LuckP3 ; Cantin 18/12)` (`34f1fea9` code, `866544c1` banc, `e23e98b5` attentes de deux bancs voisins). Rien poussé. Statut : **Codé · Vérifié auto** ; Validé T- : à jouer (achats) ; En PROD : non (`LuckP3 = false`).

## 0. Incohérences et points à connaître (à lire d'abord)

1. **Très petit boost d'admin (saisie libre sous ×1,5) et mutations.** La formule de l'étude (total = 14,2 % × Luck utile) donnerait, pour un bonus de ×1,05 à ×1,4 seul et peu de réussites, MOINS de mutations qu'un joueur sans bonus (×1,1 à 0/4 : 6,5 % au lieu de 10,8 %). V0 posée : chaque effet d'un joueur boosté vaut au moins sa chance du même joueur sans bonus (`Shared/LuckP3.EffectChances`, plancher). Conséquence : sous ×1,5 environ, un boost d'admin améliore rareté et poids mais pas les mutations. Aucun effet sur les ×N vendus ni sur les thèmes (×1,5 et ×2 : vraie hausse partout, vérifiée). Les littéraux de l'étude passent tous.
2. **Méga tirage d'un admin : additif** (décision « tous les boosts administrateurs additifs » ; l'étude proposait de le laisser multiplier). ×1 000 sur un joueur à ×13 = ×1 013. Aucun outil de tournage multiplicatif n'existe : aucun créé.
3. **Boost d'admin sous ×1 (malus, saisie 0,1 à 1)** : sans effet sous P3 (seuls les ×N au-dessus de ×1 entrent dans la somme). Avant, il divisait la chance.
4. **Annonce admin ×2 sur un joueur sans rien = ×2** (pas ×3) : V0 de l'étude, déjà signalée.
5. **Tuile Box Luck** : n'entre plus dans la somme. Sans effet dans le jeu réel (elle vaut ×1 tant que le crochetage est allumé) ; dans la configuration « crochetage coupé + P3 allumé » elle ne donnerait plus rien (banc crochetarbre N4, déjà rouge sur la base, lit ×1 au lieu de ×1,5).
6. **Bonus lus une fois, au début de l'ouverture** (avant la série de crochetage) : une dose ou une Server Luck qui finit pendant la série compte encore pour cette ouverture ; une Server Luck achetée pendant la série ne compte qu'à la suivante. C'était déjà le cas.
7. **Hors périmètre, inchangés (tirage publié)** : rayons d'événement, camions, fourgon, Fortune Tower (`startOpening`) : Luck Rush et boost d'admin y multiplient encore, le méga tirage aussi. À trancher si « tous les boosts admin additifs » doit s'y étendre (il n'y a pas de règle P3 pour ces colis).
8. **Textes plus longs sur des éléments de Clément** (carte ×2 Luck, carte ×3 Luck, bannière Server Luck, ligne de Luck Rush, note de la vue Odds avec une ligne de plus) : risque de débordement visuel (P2), à regarder en jouant. La carte ×3 Luck écrit la somme au moment où la carte est rafraîchie, pas chaque seconde.
9. **Textes du cadeau du groupe « ×2 LUCK » de `Config/Rewards.GroupGift.Claim`** : laissés (repli jamais montré tant que `GroupGiftItem` est allumé ; les retirer casserait la branche coupée). Pastille `Boost_GiftLuck` : ne s'affiche plus, l'attribut n'étant plus posé.
10. **Banc hors dépôt `crochetage`** (notes, déjà rouge sur la base : 24 échecs) : 26 échecs, les 2 nouveaux sont l'attente « +1,5M LUCK » (lu « +1M LUCK »). Je ne peux pas le modifier d'ici : attente à passer à +1 par réussite.
11. Le brief demandait `Co-Authored-By: Claude Opus 5.5` ; les commits portent la ligne d'attribution de la session (`Claude Fable 5.2`).

## 1. Ce qui est fait (tout derrière `LuckP3` / `LuckP3Dev`)

| Point | Fichiers | Changement |
| --- | --- | --- |
| Règle | `src/shared/Config/LuckP3.luau`, `src/shared/LuckP3.luau` | `CombineBoosts` = somme des ×N actifs (Dose, Pass, Server, Event, Admin, Mega), ×1 sans aucun, aucun plafond ; `Lucks(S, réussites)` = (S − 1) + coefficient ; mutations : sans bonus formule P3, avec bonus total naturel × Luck utile (au plus 100 %), partage ∝ naturel × x^(0,5 × rang) ; rayons 1,1 et 2 crans |
| Lectures | `src/shared/OpenLuck.luau` | `DoseFactorOf`, `P3Event` (Luck Rush seul, boost d'admin à part), `P3Parts`, `P3Rule`, `WheelLuck` ; plus de Skill ni de Gift dans P3 ; `PersonalFactorOf` (publié) inchangé |
| Événement | `src/server/Services/EventService.luau`, `Config/LiveEvents.luau` | attribut `LiveEventOwnShelfLuck` (chance de l'événement sans la surcouche admin) ; `AdminAbuseService` inchangé (son attribut suffit) |
| Tirage | `src/server/Services/StoreHeistService.luau` | `startReveal` : somme lue par `P3Parts`, méga tirage ajouté à la somme, `drawMutation` avec le plancher |
| Vue | `src/shared/ChanceDetails.luau` | `P3Sum`, `P3Lucks`, `PartsOf` (Dose, Pass, Event, Admin), caisse et roue à la somme, `ForOffer` : After par ×N, `view.Sums` ; `ItemOdds` inchangé (cote à la référence) |
| Client | `RobuxShop/ChanceView.luau`, `RobuxShopController.luau`, `WheelController.luau` | ligne « Luck bonuses add up: ×N now → ×M after » ; carte ×3 Luck « Nx → Mx » = vraie somme ; roue par `OpenLuck.WheelLuck` |
| Roue, caisse | `WheelService.luau` ; `MonetizationService` (inchangé, passe par `ChanceDetails.CrateLuck`) | somme dose + gamepass + Server Luck |
| Cadeau | `GroupGiftService.luau` | reste de l'ancien ×2 plus relancé, `GroupGiftLuckLeft` remis à 0 au chargement, aucun attribut posé ; rien d'autre du profil n'est touché |
| Crochetage | `Config/Lockpick.luau` (`OnOpen.P3`), `src/shared/Lockpick.luau` | +1 par réussite, +4 au plus, « +1 LUCK » … « +4 LUCK MAX! » ; même série, même mise en scène |
| Textes | `Config/Monetization`, `LiveEvents`, `AdminAbuse`, `MonetizationService` | « shelf boxes », « better items », « adds up » (allumés avec P3 seulement) |
| Doc de l'interrupteur | `Config/Features.luau` | commentaire de `LuckP3` |

Coupé (PROD) : tirage, vue, textes, crochetage (+1,5), dose × gamepass, méga tirage multiplié, cadeau relancé : comme publié (variante `off` et `depot` du banc, bancs voisins). Seule trace en PROD : l'attribut `LiveEventOwnShelfLuck`, que rien ne lit quand P3 est coupé.

## 2. Vérifié automatiquement

Banc `luckp3` (`tools/ironix/bancs/luckp3-banc`, littéraux recopiés des CSV `ADD-*.csv` dans `donnees.luau`) : **332 vérifications, 0 échec** (on 278, off 43, depot 11) ; reçu SUCCES sur l'arbre `src` 383c2b61 (lancements `20261218-162828-866544c1` et `20261218-163045-e23e98b5`).

- **420 situations** « ×3 Luck contre sans » (4 situations de départ × 21 colis des 6 zones × 0/4 à 4/4) : gains de rareté, de poids, d'objets mutés et de Rainbow égaux à l'étude, et propriété sans nombre de l'étude : vraie hausse partout, aucune baisse.
- 252 profils (14 cumuls × 0/4, 2/4, 4/4 × 6 zones) : 7 raretés, meilleure rareté, poids (250 kg et plus, 1 t et plus), mutés, Rainbow, compteur ; 42 lignes de mutations ; 18 rayons ; Server ×2 ≥ règle publiée dans les 6 zones.
- Exemples de Cantin : ×5, ×13, ×16, ×20 au compteur, admin ×2 sur ×13 = ×15 ; 28,4 / 56,8 / 100 % ; qualité qui monte à 100 % ; aucun plafond (×50 < ×100 < ×144 < ×1 000).
- **Achats cumulés** : 56 états, chaque achat ajoute exactement son ×N et améliore rareté, poids, mutations (et le rayon).
- **Expirations** : dose (une seconde avant, à la fin, après), rachat (pas d'empilement), Server Luck finie, file ×8 → ×2 → ×4, Luck Rush et admin finis : la chance retombe exactement.
- **Changements de Server Luck** : entre deux ouvertures (état du moment) ; pendant une ouverture (somme lue une fois avant la série, rien relu après : lecture du code de `startReveal`).
- **Anciennes sauvegardes** : `GroupGiftLuckLeft` = 900, absent, NaN, négatif, texte : chargées sans erreur, purgées, aucune chance fantôme (colis, caisse, roue) ; ancienne dose en cours : +3 ; seul `GroupGiftLuckLeft` change dans le profil.
- **Sans crochetage débloqué = 0/4** : 308 comparaisons à l'octet (chaque colis des 6 zones, poids, mutations, 14 cumuls) + vue d'achat.
- Vue = tirage : 5 séries de 200 000 ouvertures et 2 de rayons tirées par le vrai code, plus de 2 000 bornes exactes ; probabilités valides jusqu'à ×1 116.
- **Mutants** : 47 sur 47 rouges (`mutants.sh` ; somme redevenue produit, base ajoutée, plafond remis, méga multiplié, cadeau compté ou relancé, dose jamais finie, événement × admin, +1,5 par réussite, plancher retiré…).
- Typecheck A/B : 28 / 1 des deux côtés, aucune différence.
- Bancs voisins (base contre commit) : chancesvraies, oddsconform, odds2, oddsfix, robuxcrate, luckrecal, chancesvue, adminabuse, admineventguards, finale1712groupgift, pc1712donneesgroupgift, freegift, wheelnopotions, eventloot, v29qte, v29selection, l604, a513, serverluckstairs : verts des deux côtés. a476, a486, serverluckkeep : rouges à l'identique. lockpicktiming, lockpicktimingcoupe : script introuvable des deux côtés. crochetfilm et crochetarbre : attentes passées à +1 par réussite (copies `.avant-additif`) ; crochetfilm vert, crochetarbre rouge comme la base (N4 : point 5). crochetage : point 10.

Non vérifié par banc : rendu des textes dans l'UI, compteur en jeu, publication de `LiveEventOwnShelfLuck` par un vrai Luck Rush (lecture du code seulement). Pas de relecture profonde indépendante faite ici (achats : à lancer par le chef). La simulation de progression des joueurs payants n'est pas dans ce lot.

## 3. À jouer par un humain (achats, C2)

Dans le DEV publié : acheter ×3 Luck puis une Server Luck ; regarder le compteur (×3, puis ×11, +1 par réussite), la carte ×3 Luck, la vue Odds (ligne « Luck bonuses add up », colonnes Now / After) et la caisse exclusive.

## 4. Descriptions à changer chez Roblox (je ne les ai pas lues : textes proposés)

- Gamepass « ×2 Luck » : « ×2 Luck on shelf boxes, forever. Luck bonuses add up: ×2 + ×3 = ×5. Does not apply to the wheel's boxes or gift boxes. »
- Produit « ×3 Luck » : « ×3 Luck on shelf boxes for 30 min: better items, heavier items, more mutations. Adds up with your other Luck (×2 + ×3 = ×5). Buying again adds 30 min. »
- Produits « ×2 / ×4 / ×8 Server Luck » : « ×N Luck for the whole server for 30 min: rarer boxes on shelves, better items and more mutations. Adds up with each player's own Luck. Only the strongest Server Luck runs; others wait in line. »
- Retirer toute mention « ×6 », « multiplies », « every box » et, pour le cadeau du groupe, « ×2 Luck ».
