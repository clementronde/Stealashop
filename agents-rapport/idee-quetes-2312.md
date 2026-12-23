# Quêtes du jour élargies (idée 2), 23/12

Base `integration-2212` (`6fc735ac`, fusionnée), branche `worktree-agent-a536ba7220a3c08a1`, rien poussé, ni Studio ni Play. **Pas choisie par Cantin** : `QuestsPlus`
false / false, la branche reste à part. Coupé, le jeu est celui d'avant (même scénario joué avec l'ancien et le nouveau code :
300 relevés identiques).

## Ce que le joueur verrait

Trois quêtes par jour tirées parmi 16 au lieu de 6, jamais deux du même genre, jamais une qu'il ne peut pas finir. Quand il a réclamé
les trois : « All quests done! +$500 cash! », 10 minutes de ses revenus. L'écran `UI_Quests` ne change pas ; les 10 quêtes neuves
gardent l'image du modèle.

## Les quêtes (Config/Quests)

| Genre | Quête | Texte | Lot | Poids | Tirée seulement si |
| --- | --- | --- | --- | --- | --- |
| Braquage | Heist | Rob 3 stores | 10 min d'argent | 3 | toujours |
| Braquage | **BestZone** | Rob 2 stores in your best zone | 10 min d'argent | 2 | meilleure zone 2 ou plus |
| Braquage | **NewStore** | Rob 3 different stores | caisse, 2e rareté de la zone | 2 | 3 magasins jusqu'à sa meilleure zone |
| Braquage | **CleanHeist** | Rob 2 stores without getting caught | ×2 argent 10 min | 2 | toujours ; attrapé, elle repart de 0 et l'objet porté ne compte plus |
| Caisse | OpenBoxes | Open 3 boxes | caisse, 2e rareté | 3 | toujours |
| Caisse | **RareItem** | Find 2 Uncommon or better items | caisse, 2e rareté | 2 | meilleure zone 3 ou plus (67 % des caisses) |
| Argent | EarnCash | Earn 15 min de revenus | ×2 argent 10 min | 3 | toujours |
| Argent | **Collect** | Collect your shop cash 5 times | 5 min d'argent | 2 | un objet exposé, pas d'encaissement automatique ; un ramassage compté par minute |
| Tapis | Treadmill | Run 3:00 on the treadmill | 5 min d'argent | 2 | toujours |
| Tapis | **TreadmillLong** | Run 5:00 on the treadmill | 10 min d'argent | 1 | toujours |
| Vitrine | BreakWindow | Break 3 store windows | ×2 argent 2 min | 2 | toujours |
| Vitrine | **BreakBest** | Break 2 windows in your best zone | ×2 argent 2 min | 2 | meilleure zone 2 ou plus |
| Joueur | StealPlayer | Steal an item from a player | meilleure caisse | 1 | un autre joueur volable (ou la boutique du bot) |
| Joueur | **HitPlayer** | Hit 2 different players with your bat | 10 min d'argent | 2 | 2 autres joueurs, PvP libre allumé |
| Joueur | **TeamBreak** | Break a store window with another player | ×2 argent 10 min | 2 | un autre joueur |
| Camion | **HitTruck** | Hit the event truck | 5 min d'argent | 1 | camion allumé |

En gras : neuves. « Meilleure zone » : la plus haute zone braquée dont le joueur a la Speed du panneau et les dégâts pour casser la
vitrine seul, figée au tirage. En zone 6, il faut donc l'arme de fin de jeu ; sinon la zone 5 sert de repère. « Autre joueur » : présent, hors tuto, plus protégé débutant ; pour le vol, avec un objet exposé. Aucune quête ne
dépend de la nuit. Objectifs entre joueurs : une fois par joueur et par jour, `StealPlayer` compris.

## Gains par jour, avant et après

Moyenne de 6 000 tirages réels par case, vrai `Config`, les 3 quêtes réclamées. Une minute = une minute de revenus du joueur.

| Niveau (1 min de revenus) | Avant : argent | Après : 3 quêtes + bonus | Boost ×2, avant → après | Caisse 2e rareté | Meilleure caisse |
| --- | --- | --- | --- | --- | --- |
| Zone 1, 2 objets (360 $) | 8,3 min = 3 000 $ | 10,5 + 10 = 20,5 min = 7 390 $ | 7,0 → 8,6 min | 0,62 → 0,41 | 0,25 → 0,12 |
| Zone 3, 4 objets (83 520 $) | 8,3 min = 697 000 $ | 9,7 + 10 = 19,7 min = 1,64 M$ | 7,0 → 7,1 min | 0,61 → 0,63 | 0,25 → 0,10 |
| Zone 6, 4 objets (17,4 Md$) | 8,4 min = 146 Md$ | 9,5 + 10 = 19,5 min = 339 Md$ | 6,9 → 7,3 min | 0,63 → 0,64 | 0,25 → 0,10 |

- Avec 3 autres joueurs. Seul : 18,9 à 20,0 min d'argent, boost 6,2 à 7,7 min, 0,53 à 0,78 caisse, aucune meilleure caisse (le vol
  n'est plus tiré ; avant, il l'était même seul, donc infaisable).
- **Les trois quêtes donnent presque autant qu'avant ; la hausse d'argent vient du bonus.** Bonus à 5 min : environ 15 min au lieu de 20.
- Plus gros jour possible : 40 min d'argent, contre 15 avant.
- Passer le bonus de 10 à 5 min : une valeur, `BONUS_MINUTES` en tête de `Config/Quests.luau`. Le banc joue les deux.
- Revoir le tableau : `MESURE=1 bash tools/ironix/bancs/quetesplus-banc/run.sh <dépôt>`.

## Comment ça marche

- **Ancien serveur** : une quête neuve est sauvegardée sous l'Id d'une ancienne au même objectif (`Id = "Heist", Plus = "NewStore"`).
  Un serveur d'avant montre, compte et paie « Rob 3 stores » ; au retour sur un nouveau, la vraie quête revient, toujours réclamée.
- **Ancien profil** : ses quêtes du jour restent valables ; le bonus commence au tirage suivant.
- **Bonus** : donné et noté dans la même exécution que la 3e réclamation (`Quests.Plus.Bonus`). Dû mais pas donné (3e réclamation sur un
  ancien serveur, don en erreur) : un essai 10 s après l'arrivée suivante, le même jour. À minuit UTC il est perdu, comme une quête
  pas réclamée.
- **`MoneyFixes2212` obligatoire** : coupé, `QuestsPlus` est sans effet. Sans sa règle `sameDay`, passer d'un serveur en avance à un serveur
  en retard autour de minuit relançait le tirage et le bonus.
- **Quête « joueur » bloquée** : encore à 0 et devenue impossible, elle est remplacée à sa place, contrôle toutes les 3 min
  (`SwapSeconds`). Commencée, ou tirée par l'ancien code : jamais.
- **Aucun autre service modifié** : `QuestService` écoute des annonces qui existent déjà (`WindowService.OnHit`, `GuardService.OnCatch`,
  `BatService.OnHit`, `DisplayService.OnCashOut`).
- Couper en route : plus de bonus ; une quête neuve déjà tirée va jusqu'à minuit.

## V0 à confirmer

Bonus de 10 min ; objectifs, poids et lots des 10 quêtes ; 60 s pour « avec un autre joueur » ; attrapé = retour à 0 ; 60 s entre deux
ramassages comptés (la quête prend donc 4 min au moins) ; 3 min entre deux contrôles d'une quête bloquée.

## Relecture profonde du 23/12 : les cinq points étaient justes, tous corrigés

1. **Échange entre amis.** L'objet frappé tombe et garde la même table dans `CarryService` : le ramasseur comptait. BestZone, NewStore et
   CleanHeist demandent maintenant d'être son premier porteur. **Reste vrai pour la quête d'origine « Rob 3 stores »**, laissée telle
   quelle : un ami sort l'objet, le joueur le frappe, ramasse, rentre, et sa quête avance, allumé ou coupé, en PROD aujourd'hui. Gain :
   10 min de revenus par jour au plus. La même règle s'y appliquerait en une ligne, si Cantin le veut.
2. **Meilleure zone** figée au tirage, bornée par la Speed et les dégâts du joueur : un objet ramassé ne la monte plus au-dessus de ses moyens.
3. **Quête « joueur » impossible** : remplacée (voir plus haut).
4. **`MoneyFixes2212`** exigé.
5. **Camion** : un coup suffit (100 PV en zone 1, un joueur avancé le casse en un coup). **Capture** : l'objet porté pendant une capture ne compte
   plus pour CleanHeist, même repris au sol. **Collect** : un ramassage compté par minute.

## Limites

- Une quête « joueur » n'est pas proposée au joueur arrivé seul, même si d'autres viennent ensuite.
- RESET d'un profil : les quêtes repartent à neuf, bonus compris, comme les quêtes d'avant. RESTORE rend la copie : quêtes, bonus et argent
  d'alors ; ce qui a été gagné entre les deux est perdu, donc rien ne se cumule (sauf un boost ×2, gardé par le RESET aujourd'hui déjà).
- Le camion passe toutes les 8 à 12 min : une session courte peut le manquer. D'où le poids de 1.
- Deux amis peuvent se frapper ou casser une vitrine ensemble exprès : une fois par ami et par jour.
- Le bonus n'est écrit nulle part avant d'être gagné. Une ligne « Finish all 3 » dans l'écran serait à Clément.

## Preuves (vérifié auto, rien joué)

- **Banc neuf `quetesplus`** : 351 vérifications, 0 échec. Allumé 158, le même avec un bonus de 5 min 158, coupé 6, trace d'avant et
  d'après identique 2, aller-retour nouveau, ancien, nouveau serveur 11, vrais services et RESET 16. Un cas par point de la relecture,
  dont l'échange entre amis, la zone qui monte après le tirage, J+1 / J / J+1 avec `MoneyFixes2212` coupé, RESET puis RESTORE.
- **47 mutants, tous rouges** (dont `ami`, `vitesse`, `force`, `figee`, `argent` pour les points 1, 2 et 4).
- **16 bancs des quêtes, récompenses et profils : 16 verts**, a266 compris (corrigé dans `integration-2212`), sur l'arbre `src`
  `1f876a32`, celui du commit (`.lancements-bancs/20261223-035405-eade77d6`).
- **Typecheck A/B** contre `integration-2212` : 28 / 1 des deux côtés, aucune différence.
- Pas prouvé : les vrais services voisins en jeu (le banc les remplace par des faux qui annoncent les mêmes événements), le rendu.
- RESET et RESTORE sont simulés (profil remplacé entre deux sessions), pas passés par le vrai `AdminService`.
- Pas fait : suite complète.

## Avant la PROD, si l'idée est choisie

Argent et sauvegarde : essai de Cantin, `MoneyFixes2212` allumé avec elle ou avant. Seul parcours utile : finir et réclamer 3 quêtes
(`workspace:SetAttribute("QuestTest", "done <joueur>")` en Studio), voir le bonus une fois, se reconnecter, ne pas le revoir. Ligne à
ajouter au lanceur après la fusion :
`"quetesplus:$REPO/tools/ironix/bancs/quetesplus-banc/run.sh:$REPO"` et `"quetesplusmut:$REPO/tools/ironix/bancs/quetesplus-banc/mutants.sh:$REPO"`
(les mutants prennent environ 25 min : `F104_DELAI=3000`).
