# Deux petites boutiques, Cash et Speed

L-1039 et L-977 point 7, validé par Clément le 25/12 : deux petites boutiques remplacent la carte « pas assez d'argent ». `UI_CashShop` et `UI_SpeedShop` n'ont que les packs qui suffisent. Image : [un, deux et trois packs](../captures/2026-12-25/boutiques_cash_speed.jpg).

**`UI_CashOffer` reste dans le DEV tant que ton code ne la lit plus.** Dis-le dans la liaison : nous la retirons après.

**Cash** (`CashShort`)
- `PickPack` renvoie un seul pack. Il faut la liste : les packs `Cash10`, `Cash60`, `Cash720` avec `Amount >= missing`, du moins cher au plus cher. `Plan` renvoie `Keys` au lieu de `Key`.
- Liste vide : rien ne s'ouvre, le message rouge reste (validé).
- `CashShort.Refuse` n'envoie que le nom de l'objet : ajoute la clé de son icône (`TOOL_Hammer`, etc.).

**Speed** (`HelpInviteController`, après une capture)
- Un gamepass ×2 à ×64 multiplie les gains du tapis, pas la Speed déjà acquise : le vigile rattraperait encore le joueur. L'offre devient les packs `Speed10`, `Speed60`, `Speed480`, donnés tout de suite.
- Manque = `Zones[zone].SpeedRequired - ShownSpeed`. Montant d'un pack = celui de sa carte dans la boutique (`SpeedPackAmount(SpeedPackGain, SpeedMinutes)` × trail). Il faut un `shop.SpeedPacks()`, jumeau de `CashPacks()`.
- Liste vide : rien ne s'ouvre, le conseil actuel (inviter un ami) reste. Même moment et même fréquence qu'aujourd'hui.

**Éléments, les mêmes dans les deux écrans** (`Enabled = false`, `Window` couvre tout l'écran)
- `Window.Packs1`, `Packs2`, `Packs3` : une disposition complète par nombre de packs, cachées. Montre `Packs<nombre de clés>`, cache les deux autres. Aucune taille à calculer.
- `Packs1` a le plus gros pack, `Packs2` les deux plus gros, `Packs3` les trois. Les packs suffisants sont toujours les plus gros, donc les clés tombent juste.
- Dans chaque `Packs<n>` :
  - `Header.TargetImage` : l'icône de l'objet, ou `UI_Icon_Zone<n>` pour la Speed. Vide au départ.
  - `Header.Need` : « You need $9M more » ou « You need 46M more Speed ».
  - `Header.TargetName` : « to buy Pickaxe » ou « to outrun Zone 4 guards ».
  - `<Clé>.Effect` : « +$61.6M » ou « +265M ».
  - `<Clé>.BuyButton.Content.Price` : le prix, avec ton centrage habituel (`RobuxIcon` est à côté).
  - `CloseButton`. `Enough` et le titre sont déjà écrits.
- `Need`, `TargetName`, `Effect` et `Price` ont une seule ombre `F2R_Shadow_<Nom>` : ton `setText` la suit déjà.
- `Header` est ancré au milieu. Après avoir écrit les textes, avant l'animation, recentre-le :
```lua
local w = math.max(need.TextBounds.X, target.TextBounds.X)
header.Position = UDim2.fromScale(0.5 + (need.AbsoluteSize.X - w) / 2 / pack.AbsoluteSize.X, header.Position.Y.Scale)
```
- Achat : `shop.BuyOffer(clé, bouton)`. `Motion.Open` sur l'écran, avec `SetCloser` pour la manette. Une seule des deux ouverte à la fois, jamais pendant une poursuite.
