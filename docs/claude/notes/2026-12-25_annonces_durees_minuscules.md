# Pour Cantin : annonces du haut, durées et minuscules (écrans UI_EventTop v2 et UI_ZoneBanner v2)

**1. La durée sous chaque boost.** Clément veut la voir même quand elles sont toutes égales. Dans `EventTop/View.luau`, `Fill` (StartBoosts2 à 5), traite `same` comme faux : cadre `OwnTime` (ou `OwnTimeLong`) avec `line.Time` sous chaque boost, `EventTitle` visible, `EventTitleSide` et `EventTimer` du panneau cachés. `line.Time` est déjà fourni.

**2. Moins de majuscules.** Seuls les grands titres restent en majuscules. Trois textes viennent de ton code :

| Où | Aujourd'hui | À écrire |
| --- | --- | --- |
| `Config/EventTop.Texts.Mutation` (et le nom qui le complète, à mettre en minuscules) | STOLEN ITEMS CAN TURN DISCO | Stolen items can turn disco |
| `EventTopController`, `durationText` | 6 MIN, 45 S, 1 H, 1 H 30 | 6 min, 45 s, 1 h, 1 h 30 |
| `View.Fill`, `frame.BoostName` (StartBoosts2 à 5) | SPEED, WEAK GLASS | Speed, Weak glass : première lettre majuscule, le reste en minuscules |

- Pour `BoostName`, change le texte à l'affichage seulement : l'attribut `Title` de `Looks` sert aussi à la liste et aux cartes, qui ne changent pas.
- Déjà dans les écrans, rien à coder : les titres, « SERVER BOOST ! », les phrases d'action (attribut `Action`, « Go to zone %d! »), les couleurs. Easy, Medium, Hard, Speed et Strength sont déjà bien écrits.

**Ordre** : ton code avant ou en même temps que la pose de `UI_EventTop` v2. Sans le point 1, des durées égales s'affichent encore à droite du titre, ce que Clément a refusé. `UI_ZoneBanner` v2 n'attend rien.

Lu dans le code d'origin/main (888957ac), pas essayé en jeu.
