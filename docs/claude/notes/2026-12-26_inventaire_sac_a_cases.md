# Pour Cantin : inventaire « le sac à cases »

Clément a choisi le 26/12 le nouvel inventaire. Items : une grille de cases sombres sur toute la largeur, avec une barre en bas pour l'objet choisi. Weapons : la vraie carte de la boutique d'armes, clonée de `UI_WeaponShop`, sur toute la largeur. Titles : cartes à gauche, notre voleur à droite. L'onglet Potions est retiré.
L'écran sera posé dans le DEV sous le nom `StarterGui.UI_Inventory_B`, éteint, à côté de `UI_Inventory`. Quand ton code est dans le DEV, on le renomme `UI_Inventory`. Les noms lus aujourd'hui par `InventoryController` y sont encore. Aucun remote nouveau. Tu reconnais le nouvel écran à la présence de `Sac`.

**1. Items et Titles : toucher une carte la choisit, sans rien poser ni équiper.** C'est le vrai changement : aujourd'hui `view.handlers.Card` pose, retire ou équipe. Weapons ne change pas : toucher la carte ou son bouton équipe l'arme, toucher l'arme tenue la range.
- `Choisi` (contour vert, dans chaque Template) visible sur la seule carte choisie.
- À l'ouverture et au changement d'onglet : la première carte ; pour les titres, celui qui est équipé. Si l'objet choisi disparaît (vendu, volé) : la suivante.
- Les anciens boutons des cartes d'objets et de titres sont dans un `Reserve` caché : trouvables, mais on ne les voit plus. Les actions passent par la barre ou la fiche.

**2. Changer d'onglet**
- Un seul visible à la fois : `Sac` pour Items, `ArmesBox` pour Weapons, `Body` pour Titles.
- `List` et `ScrollTrack` sont uniques : les mettre dans `Sac.SacBox` pour Items, dans `ArmesBox` pour Weapons, dans `Body.ListBox` pour Titles (changer seulement `Parent`, leurs tailles relatives conviennent aux trois). Remettre `CanvasPosition` à zéro.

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
La 3e valeur est la taille de texte : le `size` de `writeName` (point 5) pour les cartes d'Items. Résultat : 5 colonnes à 844 × 390, 4 à 667 × 375, 7 à 1920 × 1080.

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
	local texts = { `{name}\n{money}` }
	for i = #name - 1, 2, -1 do -- la coupe est écrite : Roblox seul coupait « Hermes' Winged » trop tôt à 667 px
		if string.sub(name, i, i) == " " then
			table.insert(texts, `{string.sub(name, 1, i - 1)}\n{string.sub(name, i + 1)} {money}`)
		end
	end
	for textSize = size, 11, -1 do
		for _, text in texts do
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

**7. Weapons : la carte de la boutique**
Chaque `ToolsSection.Cards.Template` contient `ShopCard`, copie de `UI_WeaponShop.Root.List.Template`. Dedans, `ItemName` et `Power` s'appellent `ToolName` et `ToolStat`, et `EquippedPill` est à la place du bouton : `paintTool` les trouve sans changement, et montre `EquipButton` ou `EquippedPill` comme aujourd'hui. « Equip » et « Equipped » sont déjà écrits, ne pas toucher au `Text` du bouton.

À coder :
- **La rareté** : `ShopCardTier.Apply` tel quel, une seule fois par carte créée (sinon ses animations se cumulent), après avoir mis l'image et rangé la carte dans l'écran, comme `WeaponShopController` :
```lua
-- tool = Tools.ById[card.toolId] ; nil pour la batte
if tool ~= nil and tool.Order > 0 then
	(view.frame :: any).ShopCard.Card.Content.RarityLabel.Visible = true -- livrée cachée
	ShopCardTier.Apply((view.frame :: any).ShopCard, tool.Order, { count = #Tools.List })
end
```
- **Les textes** : `ToolName` = `DisplayName` tel quel, plus en majuscules ; `TOOL_STAT` = « Power: %s » comme la boutique, au lieu de « Strength %s ».
- **L'ordre** (Clément : « le meilleur doit être en haut et le plus faible en bas ») : `LayoutOrder = -tool.Order`. `BatBat` puis la batte à la fin. À l'ouverture, faire défiler jusqu'à l'arme équipée si elle n'est pas visible.
- **La batte et `BatBat`** (absentes de `Tools.List`) : ne pas appeler `Apply` et ne rien montrer d'autre, la carte est déjà neutre et sans rareté. Copier seulement l'image de `Icon` dans `IconShadow`. Batte : « Stun 2s », le `BAT_STAT` actuel, lu dans `Bat.StunDuration`.
- **`BatBat`, à confirmer** : la demande est « Stun 2s », comme la batte. Or `Config/Tools` lui donne la force de la meilleure arme (`PowerSource`) et nous ne lui voyons aucun étourdissement. Garde ce que `toolCards` écrit aujourd'hui (sa force) jusqu’à la réponse de Clément.
- **La grille**, à l'ouverture et quand `ArmesBox.AbsoluteSize` change pendant que Weapons est affiché :
```lua
local function weaponLayout(box: GuiObject, cards: Instance)
	local size = box.AbsoluteSize
	local rows = math.max(1, math.floor(size.Y / 245))
	local y = math.ceil((size.Y + 18) / rows - 18)
	local columns = math.max(3, math.floor((size.X + 10) / (y * 0.8) + 0.55))
	local x = math.floor((size.X + 18) / columns - 18)
	local grid = (cards :: any).UIGridLayout -- CellPadding est déjà à 18 px
	grid.CellSize = UDim2.fromOffset(x, y)
	grid.UIAspectRatioConstraint.AspectRatio = x / y
end
```
  Résultat : 3 cartes à 844 × 390 et à 667 × 375, 8 à 1024 × 768, 12 à 1920 × 1080.

**Plus à coder** (retiré de la version précédente de ce texte) : `ToolDetail` et le voleur qui tient l'arme, `Compare`, `Arc`, `Reflet`, `Muscle`, `paintRarity`, la teinte de `Glow` et `Rays` des armes, la taille de `ToolName`, `Choisi` sur les armes. Aucun de ces objets n'est plus dans l'écran.

**À savoir** : les raretés sont celles de la boutique, par la même fonction. Avec 21 armes en vente : Chainsaw est Divine, Shovel Epic. Avec les 39 armes du DEV, elles baissent dans les deux écrans (Shovel devient Uncommon, Chainsaw Epic). Clément en a été prévenu le 26/12. Si une rareté est un jour fixée arme par arme, le faire dans `ShopCardTier`.
`UI_Inventory` est en `ZIndexBehavior.Sibling`, la boutique en `Global` : le texte du bouton est donc dans un enfant `Mot`. Ne pas changer ce réglage de l'écran.

**7 bis. Titles : la fiche `Body.Detail`**, une seule partie visible.

| Partie | À remplir | Boutons (actions existantes) | `Detail.Glow` |
| --- | --- | --- | --- |
| `TitleDetail` | `TitleName` (même style que la carte), `TitleDesc` | `EquipButton` → `equipTitle(id)`, sinon `EquippedPill` | bleu `#3E8BE8` |
| `EmptyDetail` | rien, textes déjà écrits | aucun | `#3F4A78` |

- Carte : `Clip.Glow` bleu `#3E8BE8`, vert `#37C81E` si le titre est équipé.
- `ListBox.Vides` : visible seulement sans aucun titre.

**8. Autour**
- `CounterPill` et `DisplayPill` visibles sur Items seulement.
- `HoldButton` n'est plus montré : l'objet se prend en main depuis la barre du HUD. Dis-nous si ça te gêne.
- `Tabs.PotionsTab` est dans un `Reserve` caché : ne plus ouvrir cet onglet.
- L'ouverture reste celle d'`UI_Inventory`. Au changement de carte, un petit pop de l'icône de la barre, par UIScale, depuis le centre.
- Défilement : si possible, s'arrêter sur une ligne entière.
- `Contract/UI.luau` : ajouter en `Optional` `Sac`, `SacBox`, `ItemDetail`, `Vide`, `Quantite`, `Choisi`, `ArmesBox`, `ShopCard`, `Detail` et ses parties.

**À vérifier en Play** : chaque arme a la même carte dans la boutique et dans l'inventaire (rareté, rayons, étincelles animées) ; les animations s'arrêtent quand l'inventaire est fermé ; équiper une arme depuis sa carte ; poser, retirer et vendre depuis la barre ; équiper un titre depuis la fiche ; vendre un objet d'un groupe x2 ; objet sous antivol ; un nom long avec un gros revenu ; objet volé pendant qu'il est choisi ; passer d'un onglet à l'autre plusieurs fois (liste et curseur) ; tourner le téléphone.
Rien ne change dans le panneau SELL du prêteur sur gages.
