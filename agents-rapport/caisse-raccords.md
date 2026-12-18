# Caisse du hub et pastilles de rareté (L-966, L-967)

Base 09528714. Statut : Codé, Vérifié auto (hors Studio) ; pas de Play ; rien poussé.

## Fait
- `ExclusiveShowcaseController` : sur chaque case `Root.Odds.Odd_n` du billboard, `MouseEnter` ouvre son `Tooltip`, `MouseLeave` le ferme, un toucher (`InputBegan` Touch) l'ouvre ; un seul `Tooltip` ouvert à la fois (`showcase.tip`) ; toucher ailleurs ferme (UserInputService.InputBegan, toucher d'une case noté dans `claimed`, tranché par `task.defer`). Au doigt, `MouseLeave` est ignoré (dernier appareil = Touch) pour ne pas refermer l'infobulle ouverte par le toucher. BuyButton et PromptPart intacts ; aucun achat. UserInputService lu à la demande (pcall) : faux Roblox de banc sans ce service restent chargeables.
- `RobuxShop/ChanceView` : `tintPill` pose, au clonage de chaque ligne de rareté (`Rarity_*`) et d'objet (`Item_*`, via `line.Rarity`), `BackgroundColor3` de l'objet `Pill` (et la couleur du `UIGradient`, désactivé aujourd'hui) à `Rarities.ById[rareté].Color`. Sans `Pill` ou rareté inconnue : rien. Lu dans `UI_ChanceDetails` du DEV (MCP, lecture seule) : seul le gabarit `Rarities.Template` a un `Pill` (fond ardoise, UIGradient coupé) ; le gabarit `Items.Template` n'en a pas, donc la caisse reste inchangée tant que Clément n'en pose pas.
- Interrupteurs en fin de `Config/Features` : `ShowcaseTooltip`/`Dev`, `OddsRarityTint`/`Dev`, tous `true`. Coupé = comme avant.

## Vérifié automatiquement
- Nouveau banc `tools/ironix/bancs/caisseraccords-banc` : on 19 / off 12, 0 échec. Mutants : 6/6 vus (plusieurs ouverts, leave sans fermeture, leave au doigt, toucher ailleurs, interrupteur ignoré, survol sans contrôle).
- `oddsfix` étendu (passe `notint`, section C2) : on 51, off 13, notint 49, 0 échec. Mutants : 7/7 vus (dont 3 de teinte).
- `vitrine1712` vert (41). Typecheck A/B : 27 / 0 des deux côtés, aucune différence.
- `vitrine1612` : 4 échecs, mais le même banc est déjà rouge sur la base 09528714 (5 échecs, arrêt d'un scénario) ; sans rapport avec ce changement.

## À jouer (rendu et ressenti, pas de fiche)
- PC : survol des 6 cases, bulle bien au-dessus des voisines (ordre d'affichage du billboard : à juger par Clément) ; téléphone : toucher d'une case, toucher dans le vide ferme.
- Non prouvé hors Studio : le vrai déclenchement `MouseEnter` sur un BillboardGui du PlayerGui et `GetLastInputType` sur appareil tactile.
- Pastilles : dépendent de l'objet `Pill` posé par Clément ; couleurs = `Config/Rarities`.
