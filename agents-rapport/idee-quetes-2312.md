# Quêtes du jour élargies (idée 2), 23/12

Base `8d263751`, branche `worktree-agent-a536ba7220a3c08a1`, rien poussé, ni Studio ni Play. **Pas choisie par Cantin** : `QuestsPlus`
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
| Braquage | **BestZone** | Rob 2 stores in your best zone | 10 min d'argent | 2 | zone 2 atteinte |
| Braquage | **NewStore** | Rob 3 different stores | caisse, 2e rareté de la zone | 2 | 3 magasins dans ses zones |
| Braquage | **CleanHeist** | Rob 2 stores without getting caught | ×2 argent 10 min | 2 | toujours ; attrapé, elle repart de 0 |
| Caisse | OpenBoxes | Open 3 boxes | caisse, 2e rareté | 3 | toujours |
| Caisse | **RareItem** | Find 2 Uncommon or better items | caisse, 2e rareté | 2 | zone 3 atteinte (67 % des caisses) |
| Argent | EarnCash | Earn 15 min de revenus | ×2 argent 10 min | 3 | toujours |
| Argent | **Collect** | Collect your shop cash 5 times | 5 min d'argent | 2 | un objet exposé, pas d'encaissement automatique |
| Tapis | Treadmill | Run 3:00 on the treadmill | 5 min d'argent | 2 | toujours |
| Tapis | **TreadmillLong** | Run 5:00 on the treadmill | 10 min d'argent | 1 | toujours |
| Vitrine | BreakWindow | Break 3 store windows | ×2 argent 2 min | 2 | toujours |
| Vitrine | **BreakBest** | Break 2 windows in your best zone | ×2 argent 2 min | 2 | zone 2 atteinte |
| Joueur | StealPlayer | Steal an item from a player | meilleure caisse | 1 | un autre joueur volable (ou la boutique du bot) |
| Joueur | **HitPlayer** | Hit 2 different players with your bat | 10 min d'argent | 2 | 2 autres joueurs, PvP libre allumé |
| Joueur | **TeamBreak** | Break a store window with another player | ×2 argent 10 min | 2 | un autre joueur |
| Camion | **HitTruck** | Hit the event truck 5 times | 5 min d'argent | 1 | camion allumé |

En gras : neuves. « Autre joueur » : présent, hors tuto, plus protégé débutant ; pour le vol, avec un objet exposé. Aucune quête ne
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
- Revoir le tableau : `MESURE=1 bash tools/ironix/bancs/quetesplus-banc/run.sh <dépôt>`.

## Comment ça marche

- **Ancien serveur** : une quête neuve est sauvegardée sous l'Id d'une ancienne au même objectif (`Id = "Heist", Plus = "NewStore"`).
  Un serveur d'avant montre, compte et paie « Rob 3 stores » ; au retour sur un nouveau, la vraie quête revient, toujours réclamée.
- **Ancien profil** : ses quêtes du jour restent valables ; le bonus commence au tirage suivant.
- **Bonus** : donné et noté dans la même exécution que la 3e réclamation (`Quests.Plus.Bonus`). Dû mais pas donné (3e réclamation sur un
  ancien serveur, don en erreur) : un essai 10 s après l'arrivée suivante, le même jour. À minuit UTC il est perdu, comme une quête
  pas réclamée.
- `sameDay` (`MoneyFixes2212`) gardé : sur un serveur en retard, bonus et joueurs comptés restent aussi.
- **Aucun autre service modifié** : `QuestService` écoute des annonces qui existent déjà (`WindowService.OnHit`, `GuardService.OnCatch`,
  `BatService.OnHit`, `DisplayService.OnCashOut`).
- Couper en route : plus de bonus ; une quête neuve déjà tirée va jusqu'à minuit.

## V0 à confirmer

Bonus de 10 min ; objectifs, poids et lots des 10 quêtes ; 60 s pour « avec un autre joueur » ; attrapé = retour à 0.

## Limites

- Le tirage regarde le serveur à l'arrivée du joueur (ou à minuit). Si les autres partent ensuite, une quête « joueur » peut attendre :
  une au plus par jour, jamais les trois. À l'inverse, arrivé seul, il n'en a pas de la journée.
- Le camion passe toutes les 8 à 12 min : une session courte peut le manquer. D'où le poids de 1.
- Deux amis peuvent se frapper ou casser une vitrine ensemble exprès : une fois par ami et par jour.
- Le bonus n'est écrit nulle part avant d'être gagné. Une ligne « Finish all 3 » dans l'écran serait à Clément.

## Preuves (vérifié auto, rien joué)

- **Banc neuf `quetesplus`** : 162 vérifications, 0 échec. Allumé 132 (tirage par conditions, un genre par jour, chaque progression, une
  fois par joueur, bonus, don en erreur, minuit, serveur en retard, serveur seul, ancien profil, écran), coupé 6, trace d'avant et
  d'après 2, aller-retour nouveau, ancien, nouveau serveur 11, méthodes écoutées présentes dans les vrais services 11.
- **37 mutants, tous rouges.** `attrape` n'était pas posé au premier passage (motif du banc) : corrigé, relancé, rouge.
- **16 bancs des quêtes, récompenses et profils** sur le commit `c90084b0` (`.lancements-bancs/20261223-012210-c90084b0`) : 15 verts.
  **a266 rouge, 2 échecs identiques sur la base** (roue sans potions, quêtes coupées) : aucun nouvel échec.
- **Typecheck A/B** : 28 / 1 des deux côtés, aucune différence.
- Pas prouvé : les vrais services voisins en jeu (le banc les remplace par des faux qui annoncent les mêmes événements), le rendu.
- Pas faits : suite complète, relecture par un autre agent.

## Avant la PROD, si l'idée est choisie

Argent et sauvegarde : relecture indépendante, puis essai de Cantin. Seul parcours utile : finir et réclamer 3 quêtes
(`workspace:SetAttribute("QuestTest", "done <joueur>")` en Studio), voir le bonus une fois, se reconnecter, ne pas le revoir. Ligne à
ajouter au lanceur après la fusion :
`"quetesplus:$REPO/tools/ironix/bancs/quetesplus-banc/run.sh:$REPO"` et `"quetesplusmut:$REPO/tools/ironix/bancs/quetesplus-banc/mutants.sh:$REPO"`
(les mutants prennent plus de 10 min : `F104_DELAI=1800`).
