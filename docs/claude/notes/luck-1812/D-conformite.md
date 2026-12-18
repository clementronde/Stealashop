# Étude Luck 18/12, partie D : conformité Roblox et affichage (points 9 et 10 de la demande de Cantin)

Base : `main` à `b2c0b70e`. Étude seulement : aucune valeur, aucun interrupteur, aucune offre changés.
Les chiffres de probabilité cités viennent du document `2026-12-18_chances-pour-autre-IA.md` (espérances exactes calculées avec les vrais modules, contrôlées par 100 000 tirages). Ils portent sur le commit `e1510c9c`. Aucun des fichiers qui décident d'un tirage ou d'un affichage de chances n'a changé entre `e1510c9c` et `b2c0b70e` : `git diff --stat` ne montre que `Features` (interrupteurs sans rapport), `PvP` et `Tutorial`.

## 0. À remonter tout de suite à Cantin : incohérences CRITIQUES sur des offres vendues

| # | Offre vendue | Ce que montre le jeu | Ce que fait le serveur | Pourquoi c'est critique |
| --- | --- | --- | --- | --- |
| C1 | **×2 Luck permanent** (gamepass `DoubleLuck`, 199 R$, en vente depuis le 17/12 : `RobuxCatalogL950 = true`) | **Aucun bouton « Odds »** : `ChanceDetails.OfferKind("DoubleLuck")` rend `nil`. La fonction ne connaît que `Luck3`, les produits à `Luck` et la caisse. `DoubleLuck` est un gamepass, absent de `ProductByKey`, donc `ChanceView.Concerns` est faux. La carte n'affiche que « ×2 luck on every box, forever ». | La chance personnelle est ×2 sur tous les colis de rayon, les camions, la roue et la caisse exclusive. Ce ×2 se multiplie avec la dose ×3 (`OpenLuck.PersonalFactorOf`). Il compte aussi deux fois sur la table du ×N. | C'est un « probability modifier » au sens de Roblox. Ses effets doivent être « numerically explained » **avant l'achat**. Aucune probabilité n'est montrée. Il faut le corriger ou retirer l'offre de la vente. |
| C2 | **×3 Luck**, **×2 Luck permanent** (par l'effet de C1), **Server Luck ×2 / ×4 / ×8** : tout joueur qui a la compétence de crochetage (tuile Box Luck niveau 1 ou plus) | Les colonnes **Now / After / Active** (`ChanceDetails.Box`) ne tiennent **aucun compte du crochetage** (`LuckRecal` n'y est pas lu). Elles montrent donc le cas 4/4. L'écran ne dit nulle part que la valeur dépend des réussites. | Toute ouverture de rayon par ce joueur passe par la série (`LockpickOnOpen = true`). Le tirage est recalé (`LuckRecalLockpick = true`, en PROD) : chance = base × (base + 1,5 k) ÷ (base + 6). Toute série en dessous de 4/4 tire donc **moins bien** que ce qui est affiché. | Pour ces joueurs, les chances affichées sont **plus belles** que les vraies, sans condition écrite. Exemple, colis Peu commun de la zone 3 (le plus courant), objet Rare : **Now affiché 0,94 %, vrai 0,26 % à 0/4** (0,60 % à 2/4). **After ×3 Luck affiché 3,19 %, vrai 1,79 % à 0/4** (2,49 % à 2/4). Poids moyen à 0/4 : 76 kg contre 183 kg (×0,42). Roblox exige des chances « accurately … disclosed », et pour des conditions variables « all possible rates and conditions ». |

**Ce que je recommande en attendant la refonte** (à arbitrer par Cantin, rien n'est fait) :
- **C1** : brancher `DoubleLuck` sur la vue des chances (même calcul que `Luck3`, avec Personal = dose × 2), **ou** retirer le gamepass de la vente.
- **C2** : la refonte demandée (0/4 = sans compétence, 4/4 = référence) règle le fond. D'ici là, deux sorties possibles :
  1. **Correctif d'affichage** : pour un joueur qui a la compétence, la vue montre les chances selon le résultat du crochetage (section 3.2). C'est la sortie conforme.
  2. **Retour à l'état d'avant le recalage** : couper `LuckRecalLockpick` à chaud. Le tirage reprend alors la chance finale (base + bonus), toujours ≥ la base, et la vue redevient un **minimum garanti** pour ces joueurs (0/4 = ce qui est affiché). Ce n'est pas exact (sous-estimé), mais ce n'est plus trompeur à la hausse. Inconvénient : c'est l'inflation de +6 que le recalage corrigeait.

## 1. Ce que demande Roblox (Creator Hub « Paid random items » et Community Standards, lus le 18/12)

1. **Ce qui est concerné.** Tout résultat aléatoire acheté directement ou indirectement en Robux. Les **modificateurs de probabilité** en font partie (« luck boosts », pity…), décrits comme des objets qui « change the odds of random outcomes ». Un lot qui contient un objet au hasard est entièrement concerné. Une récompense obtenue sans Robux n'est pas concernée : colis de rayon ouverts en jouant, événements gratuits, crochetage gagné en jouant.
2. **Ce qu'il faut publier.** Tous les résultats possibles et leurs **vraies probabilités chiffrées**, **avant l'achat**. Une liste derrière un bouton est permise si ce bouton porte un mot descriptif (un « (i) » seul ne suffit pas).
3. **Le format.** Des **pourcentages**, dont la somme fait 100 %. On peut arrondir à 4 chiffres après le premier chiffre non nul, avec une mention d'arrondi.
4. **Les modificateurs.** Leurs effets doivent être « numerically explained » avant l'achat. **Pendant qu'ils sont actifs**, les chances montrées doivent être mises à jour (« dynamically updated »). Des chances qui varient selon le moment ou les conditions sont permises si **tous les taux et toutes les conditions** sont donnés au moment de l'achat. Pour un système de pitié, il faut dire combien d'achats déclenchent le changement.
5. **Chaque achat doit apporter un bénéfice.** Un résultat qui ne donne rien au joueur est interdit (exemple de Roblox : un skin pour une arme qu'on n'a pas). Retirer à un acheteur une fonction payée sans prévenir est rangé parmi les fraudes.
6. **PolicyService.** `GetPolicyInfoForPlayerAsync().ArePaidRandomItemsRestricted` est **obligatoire**. Si la valeur est vraie, il faut l'un des traitements suivants : un chemin gratuit, un ordre fixe annoncé, la vente directe du résultat, cacher l'offre, bloquer l'achat avec un message, ou éloigner le joueur. Les échanges sont réglés à part par `IsPaidItemTradingAllowed`.
7. Aucune date de mise à jour n'est affichée. Aucune liste de pays n'est donnée : la décision se prend joueur par joueur.

## 2. Contrôle offre par offre : affiché contre réel (code au 18/12)

Légende : ✅ conforme · ⚠️ écart (non critique) · ❌ critique (section 0).

### 2.1 Ce qui est juste aujourd'hui (vérifié dans le code)

- **Une seule formule.** La vue (`ChanceDetails.luckOutcomes`) refait exactement `drawLuckV2` : table du ×N modifiée par la chance achetée (`OpenLuck.LuckTable`), puis `Combine(Table, Event, Server, Skill, Personal, Gift)` × méga tirage. Les colonnes sont la **moyenne exacte sur la table du ×N**. Le document d'hier en a contrôlé l'égalité : écart 0 avec la vue, environ 0,1 point par 100 000 tirages.
- **Événement** : `PartsOf.Event` lit le même attribut que `startReveal` (`LiveEventShelfLuck`, ou l'admin abuse quand `Reveal.EventLuck` est coupé). ✅
- **Cadeau du groupe, méga tirage, compétence** : présents dans la vue comme dans le tirage. La compétence vaut ×1 tant que le crochetage tourne. ✅
- **PolicyService, Server Luck d'un autre joueur** : `OpenLuck.ServerLuckFor` rend `nil` pour un compte restreint ou inconnu, à la fois au tirage, au rayon, aux mutations, à la roue et dans la vue (`PartsOf`). Ce que voit un joueur restreint est donc ses vraies chances gratuites. ✅
- **Achat par un compte restreint.**
  - Caisse, ×3 Luck et Server Luck : le reçu est bloqué côté serveur (`isPaidRandom` puis `paidRandomPolicy`, `NotProcessedYet` et trace `HeldReceipts`).
  - Server Luck : la fenêtre d'achat est aussi refusée côté serveur (`ServerLuckPolicyServer`).
  - Toutes ces cartes sont cachées ou grisées côté client.
  - Roue : les tours achetés sont contrôlés, mais il n'existe pas encore de produit (`ExtraSpin.ProductId = 0`).
  - Cadeaux Robux : coupés (`RobuxGift = false`). ✅
- **Arrondi** : `ChanceDetails.Texts` affiche 4 chiffres après le premier chiffre non nul, jamais « 0 % » pour une chance non nulle, une somme écrite exactement égale à 100 %, et la mention « Probabilities are rounded… ». ✅
- **Bouton « Odds »** : c'est un mot, pas un symbole seul. ✅ (Le texte final se vérifie sur l'écran de Clément.)

### 2.2 Tableau par offre

| Offre | Now / After / Active | Rareté et objet | Poids | Mutation | Crochetage | Plafonds | Bilan |
| --- | --- | --- | --- | --- | --- | --- | --- |
| **Server Luck ×2 / ×4 / ×8** (19 / 49 / 99 R$) | ✅ After = max(en cours, acheté), file Next / Queued, Active (`ServerLuckAfter`, `ServerLuckQueue`) | ✅ prochain colis du rayon (`ShelfStock`) et rareté de l'objet. ⚠️ **Aucune ligne d'objet** depuis `OddsViewFix` (raretés seules) | ⚠️ non montré, alors que la Server Luck agit sur le poids (Server ×8 : poids moyen ×5,4 en zone 3) | ⚠️ non montré, alors que la Server Luck est **la seule** à multiplier les mutations d'effet (`drawMutation`, `Mutations.Roll(random, serverLuck)`) | ❌ C2 | ✅ saturation du rayon montrée telle quelle (zone 3 : ×2 = ×4 = ×8). Les chiffres sont vrais, l'intérêt commercial de ×4 et ×8 sur le rayon est nul (traité par la partie Server Luck) | ⚠️ + ❌ C2 |
| **×3 Luck** (79 R$, 30 min, cumul du temps) | ✅ After = dose × gamepass (`OddsBoostFix`) ; rachat pendant une dose : After = Now (le temps s'ajoute, pas le facteur) | ✅ raretés. ⚠️ pas d'objets | ⚠️ non montré (×3 Luck : poids moyen ×2,3 ; c'est **le seul effet** sur le meilleur colis de chaque zone, où la vue affiche Now = After) | sans objet (la chance personnelle ne touche pas les mutations) | ❌ C2 | aucun plafond | ⚠️ + ❌ C2. Texte de la carte **« Rarer boxes for 30 min » faux** : la chance personnelle ne change pas la rareté des colis du rayon (seule la Server Luck le fait, `drawRarity`). Elle change ce qui sort des colis qui ne sont pas les meilleurs, et le poids partout |
| **×2 Luck permanent** (199 R$) | ❌ C1, aucune vue | ❌ C1 | ❌ C1 | sans objet | ❌ C1 + C2 | aucun plafond | ❌. Aussi : un joueur restreint peut acheter le gamepass **hors du jeu** (onglet Store de la page du jeu). Il paie alors un effet nul (`PassFactorOf` rend 1), ce qui contredit la règle 5. Recommandation : le dire dans la description du gamepass (« luck effects are unavailable in some regions ») ; on ne peut pas bloquer l'achat sur le site |
| **Caisse exclusive ×1 / ×3 / ×10** (99 / 249 / 799 R$) | ✅ cases `Odd_n` et vue « Now » à la chance actuelle (`CrateTexts(PartsOf)`) ; repeintes **chaque seconde** dans la boutique, à chaque changement sur le présentoir ; le reçu tire avec les mêmes fonctions (`grantCrate` : `CrateWeights(CrateLuck(PartsOf))`) | ✅ 6 objets, somme 100 % | ⚠️ **poids tiré et non montré** (`Weigh.Forgotten` à ×1 : de 1 kg à plus de 10 t, revenu de ×0,1 à ×1 000) ; la taille (Huge…) en découle | aucune mutation d'effet | sans objet (pas de série) | ✅ plafond ×2,5 montré tel quel (au-delà, Épique à 0 %) | ✅ pour les objets. ⚠️ poids. Petit écart : la chance est lue **au moment du reçu**, pas du clic ; une dose qui finit entre les deux change les chances (rare ; mettre « odds at the moment of delivery » sous la caisse) |
| Effet des boosts sur la **caisse** | ⚠️ les vues ×3 Luck, ×2 permanent et Server Luck **ne montrent pas** leur effet sur la caisse (pas de colonne After pour elle) ; la caisse ne montre que Now | | | | | | ⚠️ la règle 4 demande d'expliquer l'effet d'un modificateur sur **les autres** tirages payants |
| Effet des boosts sur les **camions, le fourgon et la Fortune Tower** | ⚠️ non montré : ces colis tirent avec la même chance (`startOpening`, `drawLuckV2`), plus `EventSofter` et `MinLuck` | | | | | | ⚠️ contenu gratuit, donc non exigé pour ces colis eux-mêmes ; mais l'effet du modificateur payé n'y est pas expliqué |
| **Roue** | ✅ `ChanceDetails.Wheel` = `WheelService` (`Bought(Server, Personal)`, `LuckyWeights`) | ✅ | contenu à chances fixes | — | — | — | ✅. Aucun tour payant en vente |

### 2.3 Le « 1 IN N » et le compteur « ×N LUCK »

- **« 1 IN N » à l'ouverture**
  - Calcul : `ItemOdds.Chance` donne la vraie chance moyenne de l'objet avec sa mutation et sa classe de taille, dans un colis de rayon de sa zone. Elle est **moyennée sur la table du ×N**, sans boost et sans crochetage.
  - Affichage : ce nombre est ensuite **ré-échelonné par zone** (`ZoneLuckScale.odds` : `bas × (haut ÷ bas)^v`). Le nombre écrit après « 1 IN » **n'est donc pas une probabilité** : en zone 3, il est volontairement gonflé dans la plage 10K à 1M.
  - Sens : la cote est celle de l'objet, pas celle du joueur. Elle ne bouge ni avec ses boosts ni avec son crochetage.
  - Conséquence : la tournure « 1 in N » se lit comme une probabilité exacte. C'est la seule formule du jeu qui ressemble à une probabilité sans en être une.
  - Statut : ce n'est pas l'écran de vente (les colis sont gratuits), donc ce n'est pas une infraction directe. C'est en revanche un risque de lecture trompeuse, que Cantin demande de lever (point 9).
- **Grand socle `BB_RarestDisplay`** : « 1 in 5,300,000,000 » vient de `ItemOdds.Format`, sans l'échelle de zone. C'est la vraie cote moyenne. ✅
- **« ×N LUCK » pendant l'ouverture** : (a) échelle de zone ; (b) sans crochetage, des gains de coups purement visuels jusqu'à ×4 la vraie chance (« SUPER LUCK ») ; (c) avec crochetage, « +1,5 × l'unité de la zone » par réussite, alors que le tirage est recalé. Ce n'est pas présenté comme une probabilité, mais (b) et (c) montrent une hausse que le tirage ne suit pas. Après la refonte, (c) deviendrait juste si chaque gain affiché correspond à une vraie hausse ; (b) reste à rendre honnête (section 3.1).

### 2.4 Ce que la refonte change pour la conformité

- **Suppression du ×N aléatoire** : la chance devient déterministe pour un profil donné. Les colonnes Now / After deviennent des valeurs exactes et non plus des moyennes. Il n'y a plus de « double prise en compte » à expliquer. ✅ C'est une simplification réelle.
- **Dépendances côté affichage à reprendre** (en plus du serveur) :
  - `ChanceDetails.luckOutcomes` : boucle sur `ShelfOpen.LuckTable` et `OpenLuck.LuckTable` ;
  - `ItemOdds.Chance` : moyenne sur `ShelfOpen.LuckTable` pour le « 1 IN N » ;
  - `ZoneLuckScale.luck(zone, s, bought)` : s = la chance tirée ;
  - les gains des coups `UnboxPlan.hitLuck` et `Unbox.New.HitLuck` : base × ×N ;
  - le banc `odds2`.
- **Valeur commerciale des boosts** (point 8 de Cantin : présenter avant toute baisse) :
  - Aujourd'hui, un boost acheté compte deux fois : il pèse sur la table du ×N, puis multiplie le ×N tiré.
  - Rapport de la chance moyenne à celle d'un joueur sans boost (×1,67) :
    - ×2 permanent : **×2,18** ;
    - ×3 Luck : **×3,54** ;
    - Server ×4 : **×5,08** ;
    - Server ×8 : **×13,0** ;
    - ×3 + ×2 : **×8,7**.
  - Une règle « un ×N vendu = ×N de chance » donnerait exactement ×2, ×3, ×4, ×8 et ×6.
  - Elle colle mieux à l'étiquette, mais c'est une **baisse de l'avantage réel** pour tout acheteur. Elle est forte sur Server ×8 (de ×13 à ×8) et faible sur le gamepass permanent déjà payé (de ×2,18 à ×2).
  - Cantin doit l'accepter explicitement, ou compenser par la courbe (partie qui calibre les boosts).

## 3. Proposition : garder la direction artistique, séparer valeur interne et représentation

### 3.1 Deux couches

| Couche | Ce qu'elle contient | Qui la lit | Règle |
| --- | --- | --- | --- |
| **Valeur interne** (serveur) | Pour une ouverture, la chance par caractéristique : `Lr` (rareté), `Lp` (poids), `Lm` (mutation). Chacune vaut `coef(k) × boosts × événement`, où `k` est le nombre de réussites au crochetage (0 sans compétence) | tirages, vue « Odds », journaux | Déterministe. Seuls les tirages de rareté, d'objet, de poids et de mutation sont aléatoires (décision de Cantin) |
| **Représentation** (client) | Le compteur « ×N LUCK » à l'échelle de la zone, les gains du crochetage, les animations et les sons v22b | l'ouverture seulement | Une **fonction croissante d'une seule valeur interne** (je propose `Lr`, ou un « score de chance » unique S = `coef(k)` × boosts × événement) : `affiché = ZoneLuckScale.luck(zone, S)` |

Règles de la représentation, qui gardent tout ce que Cantin veut conserver :

1. **Échelle par zone et grands nombres** : inchangés (`ZoneDisplay`, plages ×100 par zone, K / M / B / T).
2. **Chaque réussite au crochetage = une vraie hausse.** Le gain affiché pour la réussite k vaut `ZoneLuckScale.luck(zone, S_k) − ZoneLuckScale.luck(zone, S_{k-1})`, arrondi « rond » dans l'unité de la zone (Lockpick.Short : 15K, 1,5M…). Puisque `coef` est strictement croissant (60 → 70 → 80 → 90 → 100 % dans la variante moyenne), chaque gain affiché est positif et suit la vraie hausse. On ne voit plus « +1,5 » écrit nulle part : on voit « +15K » en zone 3, « +1,5M » en zone 4, comme aujourd'hui.
3. **Le compteur ne finit jamais au-dessus de la vraie valeur.** Les gains des coups (sans crochetage) gardent leur animation et leurs sons, mais servent de **montée** du bas de la zone jusqu'à `affiché(S)`, et non plus d'**excédent** au-delà (aujourd'hui jusqu'à ×4). « SUPER LUCK » peut rester comme effet de rythme. C'est la seule retouche visible ; elle se présente à Clément (règle de fidélité v22b) : même rythme, mêmes effets, seule la valeur finale change.
4. **Aucun « % » ni « chance » à côté du compteur.** Le compteur est un score de chance, pas une probabilité. Cela peut se dire une fois, dans la vue Odds : « The LUCK counter is a score, not a probability. Real chances: below. »
5. **« 1 IN N »** : trois options (décision de Cantin, avis de Clément pour le texte) :
   - **A (recommandée)** : afficher la **vraie** cote de l'objet sorti, pour le joueur au moment de l'ouverture (avec sa `Lr`, `Lp`, `Lm`). Elle reste spectaculaire sur les objets rares (rareté × objet × classe de poids × mutation donne vite « 1 in 10M » et plus) et devient exacte. L'échelle de zone ne sert plus que pour le compteur.
   - **B** : garder le nombre ré-échelonné, mais changer la tournure (« RARITY 1.2M », « ×1.2M RARE ») pour qu'elle ne se lise plus comme une probabilité.
   - **C** (minimum) : garder « 1 IN N » ré-échelonné et ajouter dans la vue Odds « Opening numbers are a collection scale, not odds ». Conforme à la lettre (colis gratuits), mais c'est la plus faible face au point 9.

### 3.2 Probabilités qui dépendent d'un crochetage à venir (vue « Odds »)

Exigence de Roblox : « all possible rates and conditions … at the point of purchase ». Proposition, à poser dans l'écran existant de Clément (un rang d'onglets de plus, même gabarit que `BoxTabs`, aucun nouvel écran) :

- **Joueur sans compétence** : une seule série de colonnes (Now / After / Active) ; c'est aussi exactement le cas 0/4 (nouvelle règle). Une ligne : « Unlock Lockpicking to raise these odds (up to …) ».
- **Joueur avec la compétence** : un rang **« Lockpick result: 0/4 · 1/4 · 2/4 · 3/4 · 4/4 »**, sélectionné sur **0/4** à l'ouverture (le minimum garanti : ce qu'on obtient sûrement). Chaque onglet recalcule Now / After / Active. Sous le rang : « Your odds depend on how many lockpick tests you pass during each opening. »
- Le mieux pour la lecture serait une petite table « Rareté × résultat » (5 colonnes 0/4…4/4), mais cela donnerait 15 colonnes avec Now, After et Active. Les onglets suffisent et respectent la règle.
- Côté code : `ChanceDetails.Box(zone, box, parts)` reçoit `parts.Picks` (0 à 4), applique `coef(Picks)` par caractéristique, et `ForOffer` le transmet. La vue n'est qu'un lecteur. Un banc vérifie que vue et tirage donnent les mêmes nombres pour chaque `Picks` (même montage qu'`odds2` aujourd'hui).
- Sans le taux de réussite réel du joueur, on n'affiche pas d'« attendu moyen » : ce serait une estimation, pas une règle.

### 3.3 Ce que la vue doit montrer en plus (pour les trois caractéristiques)

| Section | Lignes | Pour quelles offres |
| --- | --- | --- |
| Box (existant) | prochain colis du rayon | Server Luck |
| Item rarity (existant) | raretés de la caisse choisie | toutes les offres de chance |
| **Items** (à remettre) | chaque objet, toutes versions | toutes : « all possible outcomes ». `OddsViewFix` les a retirés pour la mise en page ; une liste qui défile dans la section existante suffit |
| **Weight** (nouveau) | 5 lignes : < 250 kg, Huge (250 kg – 2,5 t), Colossal (2,5 – 50 t), Titan (50 – 100 t), Cosmic (≥ 100 t), Now / After | toutes les offres de chance, **et la caisse exclusive** (poids aujourd'hui tiré sans être montré) |
| **Mutation** (nouveau) | aucune, Shiny 6 %, Gold 3 %, Neon 2 %, Diamond 1,5 %, Glitch 1 %, Hacked 0,5 %, Rainbow 0,2 % (valeurs à ×1), Now / After | Server Luck aujourd'hui ; toutes les offres si la refonte fait agir la Luck sur les mutations (point 5C) |
| **Crate** (nouveau, une ligne par objet) | chances de la caisse Now / After | ×3 Luck, ×2 permanent, Server Luck (ils changent un autre tirage payant) |

Le poids et la mutation se présentent par paliers et non par kilogramme : c'est une liste finie de résultats, qui suffit à la règle et reste lisible.

### 3.4 Textes des cartes (textes du code, pas de visuel)

- ×3 Luck : « Rarer boxes for 30 min » → par exemple « Better items & heavier for 30 min (you) ».
- ×2 Luck permanent : « ×2 luck on every box, forever » est vrai pour la valeur interne. On peut ajouter, dans la description du gamepass sur Roblox, une mention pour les comptes restreints.
- Server Luck : rien de faux ; c'est l'intérêt des paliers ×4 et ×8 sur le rayon qui est en cause (partie Server Luck).

## 4. Ce qui est vérifié, supposé, à jouer

- **Vérifié en lisant le code (b2c0b70e)** :
  - les chemins de calcul de la vue et des tirages : `ChanceDetails`, `OpenLuck`, `LuckRecal`, `StoreHeistService.startReveal`, `startOpening`, `drawMutation` et `drawLuckV2`, `MonetizationService` (`grantCrate`, `isPaidRandom`, `paidRandomPolicy`, ouverture de la fenêtre d'achat de la Server Luck), `RobuxShopController` (contrôle de la règle, cases `Odd_n` repeintes chaque seconde), `ExclusiveShowcaseController`, `ItemOdds`, `ZoneLuckScale` ;
  - l'absence d'Odds pour `DoubleLuck` : `OfferKind`, `ProductByKey`, `Passes` ;
  - les interrupteurs en vigueur (`Features.luau`) : `LockpickOnOpen`, `LuckRecalLockpick`, `CrateLuck`, `OddsBoostFix`, `OddsViewFix`, `RobuxCatalogL950`, `RobuxCrate` vrais ; `Luck3OnHold` et `RobuxGift` faux.
- **Chiffres** : repris du document d'hier (vrais modules au commit `e1510c9c`, inchangés depuis pour ce sujet). Je n'ai pas fait de nouvelle simulation.
- **Supposé** : le libellé exact du bouton « Odds » sur l'écran de Clément (contrat : « Odds ») ; la présence d'un `ChancesButton` sur le modèle `Template_DoubleLuck` (même s'il existait, `Concerns` le cache).
- **Rien à jouer pour cette partie.** C1 se prouve par lecture (aucune vue possible). C2 se prouve par calcul (banc `luckrecal` + `odds2`).
