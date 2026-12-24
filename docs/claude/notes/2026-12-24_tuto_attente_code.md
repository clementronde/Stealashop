# Barre d'attente du tuto, petite ligne et UI_Explain : ce que le code doit faire (validé par Clément, 24/12)

**1. Barre d'attente : il manque le remplissage.** `UI_TutorialObjective.Root.ProgressBar` est posée depuis le 13/12, mais `Shared/TutorialV4`, `v7Display`, indice `WaitUnlock`, ne donne plus de `Progress` (choix L-934 « plus de barre »). Clément la veut maintenant.
- Progression : `1 - (UnlockAt - heure serveur) / durée`, avec l'attribut `UnlockAt` de l'objet au sol. Pas avec `ctx.have` : il est arrondi à la seconde, la barre avancerait par bonds et s'arrêterait à 80 % sur 5 s. Durée : `Need`, ou le plus grand temps restant vu s'il est plus long.
- Remplissage continu, de gauche à droite (`setFill` à chaque image, ou un tween linéaire).
- `ProgressBar.LockIcon` visible seulement pendant `Unlocking`. La même barre sert au tapis et à `GET $110` : cadenas caché là.
- À la fin, environ 0,5 s : barre à 100 %, `LockOpenIcon` à la place de `LockIcon`, consigne « UNLOCKED! », puis TAKE YOUR ITEM. Aujourd'hui `V7S.HoldText` garderait « WAIT 1 SECOND ». Pas de coche verte à ce passage : elle recouvre la consigne, et le cadenas ouvert dit déjà que c'est réussi.
- Apparition : `Motion.Pop(ProgressBar, 0.6, …)` une fois, depuis le centre.
- Contrat, facultatifs : `ProgressBar.LockIcon`, `ProgressBar.LockOpenIcon`.
- Même chose pour le tuto à 8 consignes : barre sous DISPLAY YOUR ITEM, avec UNLOCKS IN {n}s dessous.

**2. Petite ligne** (`SubLabel` est maintenant en RichText) :
- SpeedHelps = `<font color="#E996FF">SPEED</font> HELPS YOU ESCAPE`
- ToolHelps = `BREAKS <font color="#FFB82E">WINDOWS</font> FASTER`
- Attention : `SubLabel` tient UNE ligne. Le message du cadeau (`GiftEnd`) en écrit deux, donc deux fois plus petites. Sans effet dans le DEV (`TutoRewardScreenDev`), mais en PROD `TutoRewardScreen` est éteint et `TutorialGiftMessage` allumé : publier les deux ensemble, ou écrire ce message sur une ligne.

**3. `UI_Explain`** (nouveau, facultatif) : `Card.Message` seulement. Ni titre ni icône : Clément veut « juste l'écrire ». Pas `Card.Text` : `Text` est un nom de propriété, interdit au contrat.
- Batte (`Hints.BatOutro`) : `BAT: ONLY FOR HITTING <font color="#FF786E">PLAYERS!</font>`
- Vitrine (`Bat.Messages.UseTool`) : `BREAK <font color="#FFB82E">WINDOWS</font> WITH YOUR TOOL!`
- Il remplace le petit message du bas, jamais les deux. `Motion.Pop(Card)`, environ 3 s, puis il part. Le masque du tuto ne doit pas le cacher.
- La règle « no hits in the safe zone » n'est plus dans la phrase courte : la garder dans la sous-ligne `BatTip`, qui la dit déjà.
