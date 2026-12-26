# Pour Cantin : inventaire « le sac à cases »

Clément a choisi le 26/12 le nouvel inventaire. Items : une grille de cases sombres sur toute la largeur, avec une barre en bas pour l'objet choisi. Weapons : cartes sombres à gauche, notre voleur tient l'arme choisie à droite. Titles : même disposition que Weapons. L'onglet Potions est retiré.
L'écran sera posé dans le DEV sous le nom `StarterGui.UI_Inventory_B`, éteint, à côté de `UI_Inventory`. Quand ton code est dans le DEV, on le renomme `UI_Inventory`. Les noms lus aujourd'hui par `InventoryController` y sont encore. Aucun remote nouveau. Tu reconnais le nouvel écran à la présence de `Sac`.

**1. Toucher une carte la choisit, sans rien poser ni équiper.** C'est le vrai changement : aujourd'hui `view.handlers.Card` pose, retire ou équipe.
- `Choisi` (contour vert, dans chaque Template) visible sur la seule carte choisie.
- À l'ouverture et au changement d'onglet : la première carte ; pour les armes et les titres, celle qui est équipée. Si l'objet choisi disparaît (vendu, volé) : la suivante.
- Les anciens boutons des cartes sont dans un `Reserve` caché : trouvables, mais on ne les voit plus. Les actions passent par la barre ou la fiche.

**2. Changer d'onglet**
- Items : `Sac` visible, `Body` caché. Weapons et Titles : l'inverse.
- `List` et `ScrollTrack` sont uniques : les mettre dans `Sac.SacBox` pour Items, dans `Body.ListBox` pour Weapons et Titles (changer seulement `Parent`, leurs tailles relatives conviennent aux deux).

**3. La grille d'Items : des cases entières à tout écran**
À l'ouverture, et quand `SacBox.AbsoluteSize` change pendant qu'Items est affiché :
```lua
local function sacLayout(box: GuiObject, cards: Instance): (number, number, number)
	local size = box.AbsoluteSize
	local columns = math.clamp(math.floor(size.X / 130 + 0.5), 4, 7)
	local rows = math.max(2, math.floor(size.Y / (size.X / columns * 0.8)))
	local x, y = math.floor((size.X + 8) / (columns - 0.05)), math.ceil((size.Y + 8) / (rows - 0.06)) -- un UDim2 ne garde que des pixels entiers
	local grid = (cards :: any).UIGridLayout
	grid.CellSize = UDim2.fromOffset(x, y)
	grid.UIAspectRatioConstraint.AspectRatio = x / y
	return columns, rows, math.max(11, math.floor(y * 0.11 + 0.5))
end
```
La 3e valeur est la taille de texte : le `size` de `writeName` (point 5) pour les cartes d'Items, le `MaxTextSize` du `UITextSizeConstraint` de `ToolName` pour les cartes d'armes. Résultat : 5 colonnes à 844 × 390, 4 à 667 × 375, 7 à 1920 × 1080.

L'écart entre les cartes est compris dans la case (`CellPadding` = 0) : la carte dessinée est `Clip`. `List.ScrollBarThickness` passe à 0 : la barre native prenait 10 px à la grille ; le curseur visible est `ScrollTrack`, que tu pilotes déjà. Ne pas la rallumer. Ne pas remettre d'écart dans `UIGridLayout`.

**4. Cases vides**
- `ItemsSection.Cards.Vide` est un modèle invisible, à cloner avec `LayoutOrder = 1000 + i`.
- Nombre : le plus grand de `columns * rows - cartes` et `InventoryMax - InventoryState.Stored(state)`, puis compléter la dernière ligne. Sans objet, la grille est donc toute en cases vides.

**5. Cartes d'objets**
- Le nom et le revenu sont dans le même texte, `ItemName` (RichText, sans TextScaled), sur deux lignes au plus. Le revenu passe sous le nom ; si le nom prend deux lignes, il se met au bout de la deuxième. Le nom est le `DisplayName` tel quel, plus en majuscules ; le revenu est court, sans « + » ni « /s » : « $1.9K ». `Income` reste dans le `Reserve` caché.
```lua
-- faux : le revenu ne tient pas, on ne garde que le nom
local function writeName(label: TextLabel, name: string, income: string, size: number): boolean
	local money = `<font color="#7DFF3C">{income}</font>`
	for textSize = size, 11, -1 do
		for _, text in { `{name}\n{money}`, `{name} {money}` } do
			label.Text, label.TextSize = text, textSize
			if label.TextFits and label.TextBounds.Y < 2.5 * textSize then
				return true
			end
		end
	end
	label.Text = name
	return false
end
```
  À appeler quand la carte est dans la grille et que `sacLayout` est passé, puis à chaque changement de taille. Au téléphone, 4 à 11 noms sur 298 selon le revenu (par exemple « Mask of Tutankhamun ») gardent leur revenu seulement dans la barre du bas ; jusqu'à 18 à 667 × 375, aucun sur ordinateur.
  Si un nom contient un jour « & » ou « < », l'échapper (`&amp;`, `&lt;`).
- `Glow` et `Rays` à la couleur de la rareté, comme aujourd'hui.
- **Quantité** : les objets de même `ItemId`, `Size` et `Effect` font une seule carte, `Quantite` = « x2 » (cachée à 1). Jamais regroupés : un objet exposé, tenu en main ou sous antivol. La carte garde le nom et l'uid du premier objet du groupe ; PLACE et SELL agissent sur lui. Le revenu affiché est celui d'un seul objet. Le compteur « 21 / 30 » compte toujours chaque objet.
- Une seule marque, en haut à droite : `DisplayedBadge`, `HeldPill` ou `Quantite`.
- **Tri** : rareté (`Order`, la plus haute d'abord), puis revenu, puis uid. Le serveur trie aujourd'hui par revenu seul. À faire côté écran : la barre du bas du HUD garde son ordre.

**6. La barre du bas d'Items suit la carte choisie** (`Sac.ItemDetail`)
- `Fiche` : `Icon`, `ItemName` en majuscules, `Income` complet (« +$1.9K/s »), `Glow` à la couleur de la rareté. Sans mutation : `Rarity` (nom et couleur). Avec mutation : `MutationTag` et `MutationLabel`, et `Rarity` cachée (même place).
- `PlaceButton` si l'objet n'est pas exposé (le `place()` de `paintItem`, antivol compris) ; `UnequipButton`, texte REMOVE, s'il est exposé ; `SellButton` → `openConfirm(uid)`.
- Sans objet : `Fiche` et les trois boutons cachés, `EmptyItems` visible avec `Size = UDim2.fromScale(1, 1)`.

**7. Armes et titres : la fiche `Body.Detail`**, une seule partie visible. `Detail.Glow` et `Detail.Rays` prennent la couleur.

| Partie | À remplir | Boutons (actions existantes) | Couleur |
| --- | --- | --- | --- |
| `ToolDetail` | `ToolIcon`, `ToolName`, `Rarity`, `Compare` : `Avant` (arme équipée), `Fleche`, `Force` (arme choisie) | `EquipButton` → `useToolCard`, sinon `EquippedPill` | rareté de l'arme (point 7 bis), équipée ou non |
| `TitleDetail` | `TitleName` (même style que la carte), `TitleDesc` | `EquipButton` → `equipTitle(id)`, sinon `EquippedPill` | bleu `#3E8BE8`, vert `#37C81E` si équipé |
| `EmptyDetail` | rien, textes déjà écrits | aucun | `#3F4A78` |

- Cartes d'armes : `ToolName` = `DisplayName` tel quel ; `ToolStat` = la force seule (« 330 », `Format.short`) au lieu de « Strength 330 ». Batte : « STUN », `Muscle` caché. Couleur : la rareté (point 7 bis). L'arme équipée se reconnaît à sa coche (`EquippedPill`), plus à un fond vert.
- **Tri des armes** (Clément, 26/12 : « le meilleur doit être en haut et le plus faible en bas ») : la plus forte d'abord, la plus faible en dernier, soit `LayoutOrder = -tool.Order`. La batte et `BatBat` (`Order` 0) ferment la liste. À l'ouverture, faire défiler jusqu'à l'arme équipée si elle n'est pas visible.
- Arme choisie déjà équipée : cacher `Avant` et `Fleche`. Batte : cacher `Compare`, montrer `ToolStat` (la durée lue dans Config). Arme sans image : cacher `ToolIcon` et `Poing`.
- `Avant`, `Force` et le `ToolStat` des cartes : largeur = `TextBounds.X + 4`, pour que le muscle reste collé au nombre.
- `ListBox.Vides` : visible seulement sans aucune carte.

**7 bis. La rareté des armes** (Clément, 26/12 : « il faut mettre les bonnes raretés des armes »)
Une seule source, celle de la boutique d'armes : `ShopCardTier.RarityAt(tool.Order, #Tools.List)`, le même calcul que `ShopCardTier.Apply` dans `WeaponShopController`. Aucune liste d'armes à part. `Apply` lui-même ne va pas ici : il cherche `Card`, `RarityLabel` et `IconArea`.
```lua
-- carte : root = Template.Clip ; fiche : root = Body.Detail, label = ToolDetail.Rarity
local NO_RARITY = Color3.fromHex("#3F4A78")
local function paintRarity(root: Instance, tool: Tools.Tool?, label: TextLabel?)
	local id = if tool ~= nil and tool.Order > 0 then ShopCardTier.RarityAt(tool.Order, #Tools.List) else nil
	local rarity = if id ~= nil then Rarities.ById[id] else nil
	local secret, divine = id == "Secret", id == "Divine"
	local color = if secret then Color3.new(1, 1, 1) elseif rarity ~= nil then rarity.Color else NO_RARITY
	local view = root :: any
	view.Glow.ImageColor3, view.Rays.ImageColor3 = color, color
	view.Arc.Visible, view.Reflet.Visible = secret, divine
	if label ~= nil then
		label.Visible = rarity ~= nil
		label.Text = if rarity ~= nil then rarity.DisplayNameUpper else ""
		label.TextColor3 = color;
		(label :: any).TextGradient.Enabled = secret
	end
end
```
- `Arc` (Secret) : l'arc-en-ciel de la boutique, bord des cartes et fond de la fiche. `Reflet` (Divine) : le reflet qui passe. Les deux sont livrés cachés. À animer comme dans la boutique, seulement quand l'inventaire est ouvert : `Arc.UIGradient.Rotation` à 90°/s sur les cartes, `Reflet.UIGradient.Offset.X` de -1,1 à 1,1 en 3 s. Le Heartbeat de `ShopCardTier` peut s'en charger.
- La batte et `BatBat` (`Order` 0) ne sont pas dans `Tools.List` : pas de rareté, fond neutre, `Rarity` cachée.
- **À savoir** : le calcul dépend du nombre d'armes en vente. Avec 21 armes : Chainsaw est Divine, Shovel Epic. Dans le DEV, `Zone7Dev` à `Zone12Dev` et `ZoneWeapons3Dev` sont allumés : 39 armes si tous leurs modèles sont reconnus, et les raretés baissent (Shovel devient Uncommon, Chainsaw Epic), dans la boutique comme dans l'inventaire. Clément en a été prévenu le 26/12 et n'a pas demandé de changement : on garde la règle de la boutique. Si une rareté est un jour fixée arme par arme, le faire dans `ShopCardTier`, pour que les deux écrans suivent.

**8. Autour**
- `CounterPill` et `DisplayPill` visibles sur Items seulement.
- `HoldButton` n'est plus montré : l'objet se prend en main depuis la barre du HUD. Dis-nous si ça te gêne.
- `Tabs.PotionsTab` est dans un `Reserve` caché : ne plus ouvrir cet onglet.
- L'ouverture reste celle d'`UI_Inventory`. Au changement de carte, un petit pop de l'icône de la barre ou de la fiche, par UIScale, depuis le centre.
- Défilement : si possible, s'arrêter sur une ligne entière.
- `Contract/UI.luau` : ajouter en `Optional` `Sac`, `SacBox`, `ItemDetail`, `Vide`, `Quantite`, `Choisi`, `Detail` et ses parties, `Arc`, `Reflet`.

**À vérifier en Play** : chaque arme a la même rareté dans la boutique et dans l'inventaire ; poser, retirer, vendre et équiper depuis la barre et la fiche ; vendre un objet d'un groupe x2 ; objet sous antivol ; un nom long avec un gros revenu ; objet volé pendant qu'il est choisi ; passer d'un onglet à l'autre plusieurs fois (liste et curseur) ; tourner le téléphone.
Rien ne change dans le panneau SELL du prêteur sur gages.
