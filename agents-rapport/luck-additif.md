# Luck additive, règle B : implémentation dans le DEV (18/12, nuit)

Base `b4e4b567`. Branche `worktree-agent-a5de388cb553f2854`, 3 commits `Code : Luck additive, règle B (LuckP3 ; Cantin 18/12)` (`34f1fea9` code, `866544c1` banc, `e23e98b5` attentes de deux bancs voisins). Rien poussé. Statut : **Codé · Vérifié auto** ; Validé T- : à jouer (achats) ; En PROD : non (`LuckP3 = false`).

## 0. Incohérences et points à connaître (à lire d'abord)

1. **Très petit boost d'admin (saisie libre sous ×1,5) et mutations.** La formule de l'étude (total = 14,2 % × Luck utile) donnerait, pour un bonus de ×1,05 à ×1,4 seul et peu de réussites, MOINS de mutations qu'un joueur sans bonus (×1,1 à 0/4 : 6,5 % au lieu de 10,8 %). V0 posée : chaque effet d'un joueur boosté vaut au moins sa chance du même joueur sans bonus (`Shared/LuckP3.EffectChances`, plancher). Conséquence : sous ×1,5 environ, un boost d'admin améliore rareté et poids mais pas les mutations. Aucun effet sur les ×N vendus ni sur les thèmes (×1,5 et ×2 : vraie hausse partout, vérifiée). Les littéraux de l'étude passent tous.
2. **Méga tirage d'un admin : additif** (décision « tous les boosts administrateurs additifs » ; l'étude proposait de le laisser multiplier). ×1 000 sur un joueur à ×13 = ×1 013. Aucun outil de tournage multiplicatif n'existe : aucun créé.
3. **Boost d'admin sous ×1 (malus, saisie 0,1 à 1)** : sans effet sous P3 (seuls les ×N au-dessus de ×1 entrent dans la somme). Avant, il divisait la chance.
4. **Annonce admin ×2 sur un joueur sans rien = ×2** (pas ×3) : V0 de l'étude, déjà signalée.
5. **Tuile Box Luck** : n'entre plus dans la somme. Sans effet dans le jeu réel (elle vaut ×1 tant que le crochetage est allumé) ; dans la configuration « crochetage coupé + P3 allumé » elle ne donnerait plus rien (banc crochetarbre N4, déjà rouge sur la base, lit ×1 au lieu de ×1,5).
6. **Bonus lus une fois, au début de l'ouverture** (avant la série de crochetage) : une dose ou une Server Luck qui finit pendant la série compte encore pour cette ouverture ; une Server Luck achetée pendant la série ne compte qu'à la suivante. C'était déjà le cas.
7. **Rayons d'événement et pluie d'objets : faits dans la suite** (section 5, décision « partout » de Cantin).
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

## 5. Suite (18/12, nuit) : toutes les sources s'additionnent PARTOUT

Commits `8c3e5dba` (code), `f0b5535e` (banc), puis l'appel publié de `reveal` gardé tel quel (tête de branche). Même interrupteur `LuckP3`.

- **Rayons d'événement (camion, fourgon blindé, Fortune Tower)** : `StoreHeistService.startOpening` et `reveal`. Plus de ×N tiré ; chance = somme des ×N (dose, gamepass, Server Luck, Luck Rush, boost d'admin, méga tirage), tous additifs ; tirage par `Shared/LuckP3.EventLucks`.
- **Le crochetage ne s'y applique pas** (aucune série sur ces colis). V0 : coefficient plein, Luck utile = somme ; ×1 sans bonus = le tirage de référence (l'ancien ×N tiré, fixé à 1,66 pour la rareté et 1,584 pour le poids). Prendre les coefficients de 0/4 aurait baissé le butin gratuit des camions de 40 % en Luck de rareté sans décision.
- **Fourgon, « au moins ×2 de chance »** : gardé comme plancher (jamais additionné), sur la chance passée aux tables de rareté et de poids, pas sur les mutations. Un joueur sans bonus a donc exactement ×2 dans les tables (publié : ×2 au moins, ×2,32 en moyenne avec les ×N tirés au-dessus) : fourgon gratuit un peu moins généreux, dans le sens de la demande du 17/12. « ×2 LUCK » toujours montré.
- **Pluie d'objets** (`DrawForZone`) : aucun joueur n'ouvre. V0 : rareté et poids à la référence (aucun bonus ne pesait sur eux dans le tirage publié), mutations à la Server Luck seule par la règle B (28,4 / 56,8 / 100 %, qualité en plus à 100 %) ; la chance rendue est la Server Luck. Variante à trancher : faire profiter aussi la rareté et le poids de la pluie de la Server Luck.
- **Vue = tirage** : `ChanceDetails.EventBox(caisse, parts, plancher)`, `EventPartsOf(joueur)` et `Rain(zone, serverLuck)`, par les fonctions du tirage. Aucun écran ne les montre aujourd'hui (aucune vue des chances n'existait pour ces colis) : elles servent au banc et à un futur affichage.
- **Conséquence visible** : sur un camion, un joueur sans bonus voit toujours « ×1 LUCK » (plus de montée ×2 à ×10 tirée au hasard) ; la montée ne joue que pour un joueur boosté. Même chose que sur les rayons de magasin, à regarder en jouant.
- **Plancher V0 des boosts d'admin entre ×1 et ×1,5** : gardé tel quel, il vaut aussi pour ces sources (mêmes fonctions).
- **Vérifié** : banc `luckp3` 406 vérifications, 0 échec (on 350, off 45, depot 11) : rareté d'un colis Légendaire calculée à la main (camion, fourgon, cumul ×13), mutations et poids = lignes 4/4 de l'étude, somme ×18 (publié : ×84 fois le ×N), méga additif, 600 000 ouvertures et 400 000 objets de pluie tirés par le vrai code contre la vue, propriétés (112 cas), coupé = publié. Mutants : 62 sur 62 rouges. Typecheck 28 / 1, aucune différence.
- **Bancs voisins** (commit précédent contre celui-ci) : a188, a516, a167, a158, a513, a521, fourgonbb, fourgonannonce, vandecompte, fourgon1412, giftvan, eventloot, fvloot, chancesvraies, oddsconform, odds2, robuxcrate, adminabuse, wheelnopotions : verts des deux côtés ; a247, a476, a486, a504, a517, a520, evdecisions : rouges à l'identique. Aucun banc `truck*`, `fortune*`, `rain*` ni `liveevent*` n'existe sous ces noms au lanceur. **`poids` (hors dépôt) passe de vert à rouge** dans sa passe `dev`, par la règle elle-même (le poids est tiré à 1,584 × Luck utile, plus à la chance montrée).

### Lignes à changer dans les bancs hors dépôt (dossier des notes)

- `crochetage-banc/tests.rayon.luau` : ligne 560 `"+1.5M LUCK"` → `"+1M LUCK"` ; ligne 562 `"Missed! +1.5M LUCK kept."` → `"Missed! +1M LUCK kept."`. Lignes 559 et 565, déjà rouges sur la base (elles lisaient ×2,5) : `3.5` → `2` (base ×1 + 1 par réussite).
- `poids-banc/tests.rayons.luau`, passe `dev` seulement : ligne 121 `e.lastLuck == e.luck` → `e.lastLuck == 1.584 * e.luck` ; ligne 152 `IW.lucks[#IW.lucks] == luck` → `IW.lucks[#IW.lucks] == 1.584` (pluie : poids à la référence).

## 6. Corrections de la relecture profonde (commit `25aa9060`)

- **Fortune Tower** : le poids (tailles imposées, `RollForSize`) est tiré à la Luck de poids 1,584 × Luck utile, plus à la somme brute.
- **Fourgon, règle choisie** : le plancher « ×2 » d'avant (unités de l'ancien ×N tiré) est ramené en Luck utile, MinLuck ÷ 1,66 = 1,2, le même pour la rareté et le poids ; le compteur montre cette vraie Luck. Sans bonus : « ×1.2 LUCK » (table de rareté à ×2 exactement, comme le plancher publié) ; avec ×2 Luck : « ×2 LUCK » et un tirage vraiment meilleur. Remplace, dans la section 5, « ×2 LUCK toujours montré » et le plancher de poids à part. Si Cantin préfère garder « ×2 » à l'écran, il faut monter le plancher à Luck utile 2 (fourgon gratuit environ 43 % plus généreux en Luck de rareté que le publié).
- **Textes** : gamepass « ×2 Luck: shelf boxes, wheel & crate, forever · adds up » ; dose « Better items for 30 min · wheel & crate too · adds up » ; annonce d'achat de la Server Luck « Rarer boxes, more mutations for everyone · {length} » ; commentaires corrigés (Luck Rush et boosts d'admin : colis de rayon seulement ; dose, gamepass, Server Luck : aussi roue et caisse). Descriptions Roblox de la section 4 : retirer « Does not apply to the wheel's boxes » et dire « shelf boxes, the wheel and the Exclusive Crate ».
- **Cadeau du groupe** : avec la règle allumée, la purge joue aussi quand `GroupGiftItem` est coupé, et le CLAIM sans objet note le cadeau pris sans lancer de chance (message « Gift claimed. Thanks for joining! »).
- **Vérifié** : banc `luckp3` 416 vérifications, 0 échec (on 360, off 45, depot 11) ; 68 mutants, les 10 nouveaux ou modifiés relancés rouges ; typecheck 28 / 1 sans différence ; bancs voisins inchangés (a476, a517 rouges comme la base, `poids` hors dépôt rouge en passe `dev` comme à la section 5).
