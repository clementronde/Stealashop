# Texte pour Cantin : l'écran des quêtes (UI_Quests)

Statut : écran posé éteint dans le DEV (**v3095**), bouton du HUD posé invisible (**v3091**). Validé par Clément le 26/12 : « Quêtes de nuit B, les cartes ».

**Quêtes du jour** : l'écran suit ton contrat actuel (`CloseButton`, `List.Template`, `Timer`…) et `QuestsButton` est dans `UI_HUD.TopLeftRow`, à gauche du cadeau, avec `QuestsAlert`. Il est posé invisible : à montrer quand l'écran est là et que `Quests` est allumé. Ton `QuestController` devrait marcher sans changement. Trois ajouts :
- `List.Template.Ready` : fond doré, à montrer en même temps que `ClaimButton`.
- `QuestName` et `RewardLabel` tiennent sur deux lignes, avec un `UITextSizeConstraint` réglé pour le téléphone. À l'ouverture et quand l'écran change de taille : `MaxTextSize = math.floor(Window.AbsoluteSize.X * constraint:GetAttribute("WidthShare"))`. Sans cela, ces textes restent petits sur ordinateur.
- `DailyPage.Bonus` (`ProgressLabel`, `Bar.Fill`, `RewardLabel`, `Claimed`) : le bonus des trois quêtes. À remplir, ou à cacher s'il est éteint. Le texte posé, « +5 min cash », est un exemple : la valeur vient de Config.

**Onglets** : `Window.Tabs` est caché à la pose, pour ne pas montrer un onglet mort. Le montrer quand `NightQuests` est allumé, jamais sur un serveur privé. `Tabs.Daily` et `Tabs.Night` sont des boutons ; `Off` est le voile de l'onglet pas choisi. On montre `DailyPage` ou `NightPage`, jamais les deux.

**Page de nuit** (`NightPage`), avec `n` = `NightsSurvived` et l'attribut `NightQuest` du joueur :

| Moment | À montrer |
| --- | --- |
| `Holding`, `n` < 5 | `StepsLabel` = « YOUR SHOP! NIGHT {n + 1} OF 5 » et `Steps` ; `StateLabel` caché |
| `Holding`, `n` ≥ 5 | `StateLabel` = « YOUR SHOP! SURVIVE UNTIL DAWN » |
| Pas choisi, assez de joueurs | `StateLabel` = « WAIT FOR YOUR ALARM TO BREAK » |
| Moins de `MinPlayers` joueurs | `StateLabel` = « NEED 3 PLAYERS » (nombre lu dans Config) |
| `Void`, `Won`, `Lost` | `StateLabel`, avec un texte court, sur une seule ligne |

- `Steps` : cloner `Steps.Template` cinq fois ; `Fill` visible pour les `n` premières.
- `Track` : cloner `Track.Template` cinq fois, `LayoutOrder` = nuit.
  - `NightLabel` : « 1 NIGHT », « 2 NIGHTS »…
  - `Icon.Image` = attribut `Icon<nuit>` de `Track` ; `RewardName` et `ClaimedName` = attribut `Name<nuit>`.
  - `Tiers[nuit].Live` faux : `Soon` à la place de `RewardName`, jamais de coche.
  - Gagnée (`n` ≥ nuit et `Live`) : `Claimed`, `ClaimedCheck` et `ClaimedName` visibles, `RewardName` caché.
  - Prochaine (`n + 1`) : `Next` visible, `Size` = attribut `NextSize` de `Track`.
  - `Mystery` (« ??? ») : visible sur la carte de l'attribut `MysteryNight` (4) tant qu'elle n'est pas `Live`.

**Les cadeaux aujourd'hui**
1. Titre NIGHT SURVIVOR : en jeu.
2. Ailes de chauve-souris : validées, pas en jeu, donc SOON.
3. BAT BAT : en jeu.
4. Thème de boutique : les six thèmes sont refusés, donc cadeau fermé, « ??? » et SOON.
5. Le videur n° 1 : pas en jeu, donc SOON.

Côté écran, quand un cadeau arrive, passer son `Live` à true suffit. Pour le 4, il faudra aussi la nouvelle image dans `Icon4`.

**Noms à ajouter au contrat**, tous facultatifs : `Tabs`, `Tabs.Daily`, `Tabs.Night`, `Off`, `DailyPage`, `NightPage`, `Bonus`, `Ready`, `StateLabel`, `StepsLabel`, `Steps`, `Track`, et ceux des Template ci-dessus.

**Icônes** : six `ICON_QUEST_*` sont publiées, **pas encore posées** : le ContractChecker les prend pour des objets. Ajoute les six noms à `OTHER_ICON_IDS`, dis-le nous, on les pose (Heist, OpenBoxes, EarnCash, Treadmill, StealPlayer, BreakWindow). Les autres quêtes montrent le parchemin.
