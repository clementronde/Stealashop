# Deux petites boutiques, Cash et Speed (validées par Clément le 25/12)

Les écrans ne sont pas encore posés dans le DEV : la version sera donnée dans L-1039.

L-1039 et L-977 point 7 : Clément abandonne `UI_CashOffer` (les deux versions). À la place, deux petites boutiques : `UI_CashShop` et `UI_SpeedShop`, avec seulement les packs qui suffisent. Image : [planche](../captures/2026-12-25/boutiques_cash_speed.jpg).

**Cash** (`CashShort`)
- `PickPack` renvoie aujourd'hui un seul pack. Il faut la liste : tous les packs de `shop.CashPacks()` avec `Amount >= missing`, du moins cher au plus cher, trois au plus. `Plan` renvoie `Keys` au lieu de `Key`.
- Liste vide : rien ne s'ouvre, le message rouge actuel reste, avec le montant qui manque. (Accord de Clément le 25/12.)
- L'image de l'objet : `CashShort.Refuse` n'envoie que le nom. Ajoute la clé de l'icône (`TOOL_Hammer`, etc.) ; sans elle, `TargetImage` est caché.

**Speed** (`HelpInviteController`)
- Un gamepass ×2 à ×64 multiplie les gains du tapis, pas la Speed déjà acquise : juste après l'achat, le vigile rattrape toujours le joueur. L'offre devient les packs `Speed10`, `Speed60`, `Speed480`, donnés tout de suite.
- Manque = `Zones[zone].SpeedRequired - ShownSpeed`. Montant d'un pack = `SpeedPackAmount(SpeedPackGain, SpeedMinutes) × trail`, comme sur sa carte. On garde ceux qui couvrent le manque, même tri. Il faut un `shop.SpeedPacks()`, jumeau de `CashPacks()`.
- Liste vide : pas d'offre, le conseil actuel (inviter un ami) reste. Même moment et même fréquence qu'aujourd'hui.

**Éléments, dans les deux écrans**
- `Window` : attributs `Size1`, `Size2`, `Size3` (UDim2), la taille selon le nombre de packs.
- `Window.TargetImage`, `Window.Need` (« You need $9M more » ou « You need 46M more Speed »), `Window.TargetName` (« to buy Pickaxe » ou « to outrun Zone 4 guards »), `Window.Enough` (« Every pack here is enough! », ou « This pack is enough! » s'il n'y en a qu'un).
- `Window.Cards.<Clé>` (`Cash10`, `Cash60`, `Cash720` ; `Speed10`, `Speed60`, `Speed480`) : cartes déjà faites, à montrer ou cacher. Dedans : `Effect` (montant) et `BuyButton.Content.Price`.
- `Window.Solo.<Clé>` : la carte large, quand un seul pack suffit.
- `CloseButton`. Textes à écrire aussi dans leur ombre `F2R_Shadow_<Nom>`.
- Achat : `shop.BuyOffer(key, button)`. Ouverture depuis le centre, comme les autres fenêtres. Une seule ouverte à la fois, jamais pendant une poursuite.
