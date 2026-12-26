# Pour Cantin : inventaire B « objet géant »

Clément a validé le 26/12 un nouvel inventaire : à gauche les cartes, à droite une grande fiche de la carte choisie. Pour les armes, notre voleur tient l'arme choisie. L'onglet Potions est retiré.
L'écran sera posé éteint dans le DEV, `StarterGui.UI_Inventory_B`, à côté de `UI_Inventory`. Quand ton code est dans le DEV, on le renomme `UI_Inventory`. Tous les noms lus aujourd'hui par `InventoryController` y sont encore. Aucun remote nouveau. Tu peux reconnaître B à la présence de `Detail`.

**1. Toucher une carte la choisit, sans rien poser ni équiper.** C'est le vrai changement : aujourd'hui `view.handlers.Card` pose, retire ou équipe.
- `Choisi` (contour vert, dans chaque Template) visible sur la seule carte choisie.
- À l'ouverture et au changement d'onglet : la première carte ; pour les armes et les titres, celle qui est équipée. Si l'objet choisi disparaît (vendu, volé) : la suivante.
- Les boutons des cartes sont rangés dans un `Reserve` caché : ils restent trouvables, on ne les voit plus. Les actions passent par la fiche.

**2. Remplir la fiche `Detail`** : une seule partie visible à la fois. `Detail.Glow` et `Detail.Rays` prennent la couleur indiquée.

| Partie | À remplir | Boutons (actions existantes) | Couleur |
| --- | --- | --- | --- |
| `ItemDetail` | `Icon`, `ItemName`, `Income` (« +$1.9K/s »), `MutationTag` + `MutationLabel` si mutation | `PlaceButton` si pas exposé (`place()` de paintItem, antivol compris) ; `UnequipButton`, texte REMOVE, si exposé ; `SellButton` → `openConfirm(uid)` | rareté |
| `ToolDetail` | `ToolIcon`, `ToolName`, `Compare` : `Avant` (arme équipée), `Fleche`, `Force` (arme choisie) | `EquipButton` → `useToolCard`, sinon `EquippedPill` | bleu `#3E8BE8`, vert `#37C81E` si équipée |
| `TitleDetail` | `TitleName` (même style que la carte), `TitleDesc` | `EquipButton` → `equipTitle(id)`, sinon `EquippedPill` | bleu, vert si équipé |
| `EmptyDetail` | rien, textes déjà écrits | aucun | `#3F4A78` |

- Arme choisie déjà équipée : cacher `Avant` et `Fleche`. Batte : cacher `Compare`, montrer `ToolStat` (« Stun 2s », la durée lue dans Config). Arme sans image (Fists) : cacher `ToolIcon` et `Poing`.
- `Avant`, `Force` et le `ToolStat` des cartes d'armes : largeur = `TextBounds.X + 4`, pour que le muscle et la flèche restent collés au nombre.

**3. Les cartes**
- L’écart entre les cartes est compris dans la case de la grille (`CellPadding` = 0) : la carte dessinée est `Clip`, plus petite que le Template. Ne pas remettre d’écart dans `UIGridLayout`, ni donner à un enfant de carte une taille « 1,0,1,0 ». Les enfants restent directs, donc le survol (`Icon`, `HoverOutline`) marche comme avant.
- Objet : `Income` court, sans « + » ni « /s » (« $1.9K »).
- Arme : `ToolStat` = la force seule (« 330 », `Format.short`), au lieu de « Strength 330 ». Batte : « STUN », `Muscle` caché.
- Carte équipée : `Glow` en vert `#37C81E`, sinon `#3E8BE8`.
- `Vides` (cases vides, à côté de `List`) : visible sur Items avec 12 objets ou moins, et sur tout onglet sans carte.

**4. Autour**
- `Counter` « 12 / 30 », `Displays` « 4 / 6 displays » ; `CounterPill` et `DisplayPill` visibles sur Items seulement.
- `HoldButton` n'est plus montré dans l'inventaire : l'objet se prend en main depuis la barre du bas. Dis-nous si ça te gêne.
- `Tabs.PotionsTab` est rangé dans un `Reserve` caché : ne plus ouvrir cet onglet. `PotionsSection` reste, cachée.
- `UiMotion` : l'ouverture reste celle de `UI_Inventory`. Au changement de carte, un petit pop de `Icon` ou `ToolIcon` par UIScale, depuis le centre.
- Défilement : si possible, s'arrêter sur un rang entier. Au repos, aucun rang n'est coupé ; pendant le défilement, si.
- `Contract/UI.luau` : ajouter en `Optional` `Detail`, ses quatre parties, `Vides` et `Choisi`.

**À vérifier en Play** : poser, retirer, vendre et équiper depuis la fiche ; objet sous antivol ; objet vendu ou volé pendant que sa fiche est ouverte ; armes des zones 7 à 12 dans la main du voleur (sens de l'image pas contrôlé).
Rien ne change dans le panneau SELL du prêteur sur gages.
