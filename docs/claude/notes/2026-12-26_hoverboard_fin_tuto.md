# Hoverboard de fin de tuto (Clément, validé le 26/12)

Le joueur ne comprend pas pourquoi il a un hoverboard. L'écran `UI_TutoReward` ne dit pas que c'est une récompense, l'objet se pose pendant que l'écran le cache, puis rien ne rappelle le temps à plus de 40 studs.
Les écrans peuvent être posés avant ce code : sans lui, `UI_TutoReward` est déjà juste pour le Hoverboard, le reste ne se voit pas. Aucun nom existant ne change. Tout derrière un interrupteur, DEV d'abord.

**1. Écran `UI_TutoReward`**
- `Stage.RewardLabel` (« Your reward ») : fixe, rien à écrire.
- `Stage.UnlockHint` : « Unlocks in 3 minutes! », à écrire d'après `V5.Gift.LockSeconds` (15 minutes avec le Galaxy Projector) ; caché si 0.
- `V5.Gift.PlaceDelay` : 3 → 9 s (`Reward.Seconds` + 1), pour que l'objet arrive après la fermeture. Valeur proposée.
- Même écran quand l'objet est donné au retour d'un joueur parti pendant le second vol : aujourd'hui, il n'a rien.

**2. Case du HUD, en bas à droite**
- À la fermeture, l'image de l'objet vole vers la case, même geste que les annonces L-1053.
- Case : `UI_EventTop.Looks.Gift_<ItemId>.Icon`, une copie de `Lock` telle quelle (sa place est en parts de la case), le temps dessous. Aucun fond.
- Seulement pour ce cadeau, tant qu'il est bloqué, retour en jeu compris. Relire `UnlockAt` : Open Now l'avance.
- Un événement en cours garde la case de droite, le cadeau se met à sa gauche.
- Au toucher, la bulle existante : « Your reward », le nom de l'objet, le temps.

**3. Au-dessus de l'objet**
- `BB_AntiTheft.RewardLabel` (doré, posé caché) : `Visible = true` pour ce cadeau, chez son propriétaire ; caché à « UNLOCKED! ».

**4. Au déblocage**
- La case disparaît. Annonce du haut avec `Looks.Gift_<ItemId>`, comme les événements : titre `AnnounceTitle`, phrase `Action`, puis le billet (`Looks.Boost_Cash.Icon`) et le gain (`Format.income`, « +$6.2K/s »).
- Le gain est plus long que « ×1.5 » : largeur de sa copie = attribut `LineWidth` (104), au lieu de 54.
- 6 s, puis elle remonte : aucune case où voler.
- Joueur poursuivi, qui porte un objet, ou fenêtre ouverte : attendre. Objet déjà exposé ou vendu : rien.
- « UNLOCKED! » et le son ne changent pas.

Toute animation part du centre.

**À décider par Cantin**
- Rallumer seulement `TakeGift` et `DisplayGift` de `TutoAfterGuide`, sans le conseil de la zone 2 ?
- En PROD, `TutoHoverboardEnd` et `TutoRewardScreen` sont éteints : on les allume à la prochaine sortie ? Sinon le joueur y garde le Galaxy Projector (15 min) et une ligne de texte.

Contrat : quatre éléments facultatifs à ajouter, `UI_TutoReward.Stage.RewardLabel`, `Stage.UnlockHint`, `BB_AntiTheft.RewardLabel`, `UI_EventTop.Looks.Gift_<ItemId>`.
