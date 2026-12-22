# Lot `gros-objets` (Cantin 21/12) : les gros objets du serveur et du monde, et l'onglet des mises à jour

Statut : `Codé` · `Vérifié auto`. Interrupteurs `TopItems` et `UpdateLogTab` à false / false. Aucun Play, rien poussé, rien créé chez Roblox. Base `fa2a3c9f`, code `c3a49bea`.

## Ce que le joueur verra (une fois les écrans de Clément posés)

- Un bouton du HUD ouvre une fenêtre à deux onglets :
  - **serveur** : le meilleur objet exposé de chaque joueur présent, son gain par seconde, et où le trouver (« Alex's shop », « Alex's shop, floor 2 ») ;
  - **monde** : les 20 plus beaux objets de tous les serveurs, un par joueur, sans dire où est le joueur.
- « Plus beau » = le plus gros $/s affiché sur l'étiquette. À égalité, le plus petit identifiant de joueur.
- Un objet vendu, rangé, tenu par un voleur ou volé quitte la liste en 5 s au plus ; le suivant le remplace.
- Jamais désigné sur le serveur : joueur dans ses 10 premières minutes, débutant protégé, joueur en tuto, boutique en chargement, joueur sous bouclier de base. Si une protection ne se lit pas, le joueur est tenu pour protégé.
- Un bouton « Updates » (HUD ou réglages) ouvre la liste des mises à jour, la plus récente en haut.

## Valeurs V0 (`src/shared/Config/TopItems.luau`)

| Valeur | V0 |
| --- | --- |
| Lignes de la liste du monde | 20 |
| Relevé des boutiques | 5 s |
| Écriture et lecture de la liste du monde | 300 s chacune, première lecture 20 s après le démarrage |
| Boutique vide crue après | 60 s de présence |
| Textes | `Messages` du même fichier |

Aucune valeur existante ne change.

## À décider par Cantin

1. **Titres et texte des mises à jour** (`src/shared/Config/UpdateLog.luau`) : les titres sont de moi (« Grand Opening », « Upgrade Time », « The Big Smash », « Lucky Night », « Smooth Night », « Fair Start »).
2. **L'entrée 6 est la prochaine publication** : à relire juste avant de publier. Elle ne cite que des fonctions à `true` (vérifié par le banc). Laissées de côté car il manque un visuel de Clément ou un Id : vigiles endormis, coups propres à chaque arme, meilleur défenseur, série de vols, notifications.
3. **La publication du 20/12 n'a pas d'entrée** : entre `21546370` et `47120c77`, le seul changement de code est le VIP offert au gagnant du concours.
4. **Les deux comptes développeurs** n'apparaissent pas dans la liste du monde (`LeaderboardHideDevs`), mais ils apparaissent sur leur serveur.

## Lignes à ajouter par le chef

1. `src/shared/Contract/UI.luau`, juste après le bloc qui ajoute `QuestsButton` et `WheelButton` à `UI_HUD` :

```lua
-- Cantin 21/12 (Features.TopItems, Features.UpdateLogTab) : gros objets (TopItemsController) et mises à jour (UpdateLogController).
table.insert(UI.Screens, {
	Name = "UI_TopItems",
	Class = "ScreenGui",
	Optional = true,
	Elements = {
		{ Path = "CloseButton", Class = BUTTON },
		{ Path = "Tabs.ServerTab", Class = BUTTON },
		{ Path = "Tabs.ServerTab.Selected" },
		{ Path = "Tabs.WorldTab", Class = BUTTON },
		{ Path = "Tabs.WorldTab.Selected" },
		{ Path = "List", Class = "ScrollingFrame" },
		{ Path = "List.Template", Template = true },
		{ Path = "List.Template.RankLabel", Class = "TextLabel" },
		{ Path = "List.Template.PlayerName", Class = "TextLabel" },
		{ Path = "List.Template.ItemName", Class = "TextLabel" },
		{ Path = "List.Template.ValueLabel", Class = "TextLabel" },
		{ Path = "List.Template.WhereLabel", Class = "TextLabel", Optional = true, Note = "on ne dit pas où est l'objet" },
		{ Path = "List.Template.RarityLabel", Class = "TextLabel", Optional = true, Note = "pas de rareté" },
		{ Path = "List.Template.WeightLabel", Class = "TextLabel", Optional = true, Note = "pas de poids" },
		{ Path = "List.Template.Avatar", Class = "ImageLabel", Optional = true, Note = "pas de portrait" },
		{ Path = "List.Template.Icon", Class = "ImageLabel", Optional = true, Note = "pas d'icône d'objet" },
		{ Path = "List.Template.You", Optional = true, Note = "sa propre ligne n'est pas marquée" },
		{ Path = "EmptyLabel", Class = "TextLabel", Optional = true, Note = "liste vide sans texte" },
	} :: { Element },
})
table.insert(UI.Screens, {
	Name = "UI_UpdateLog",
	Class = "ScreenGui",
	Optional = true,
	Elements = {
		{ Path = "CloseButton", Class = BUTTON },
		{ Path = "List", Class = "ScrollingFrame" },
		{ Path = "List.Template", Template = true },
		{ Path = "List.Template.UpdateTitle", Class = "TextLabel" },
		{ Path = "List.Template.LinesLabel", Class = "TextLabel" },
		{ Path = "List.Template.NumberLabel", Class = "TextLabel", Optional = true, Note = "pas de numéro" },
		{ Path = "List.Template.Latest", Optional = true, Note = "la plus récente n'est pas marquée" },
	} :: { Element },
})
table.insert(UI.Screens, {
	Name = "UI_HUD",
	Class = "ScreenGui",
	Optional = true,
	Elements = {
		{ Path = "TopItemsButton", Class = BUTTON, Optional = true, Note = "les gros objets ne s'ouvrent pas" },
		{ Path = "UpdatesButton", Class = BUTTON, Optional = true, Note = "les mises à jour ne s'ouvrent pas depuis le HUD" },
	} :: { Element },
})
```

2. Lanceur (`run-all-bancs.finale.sh`, hors dépôt, pas touché), fin du tableau `BANCS` :

```
"topitems2212:$REPO/tools/ironix/bancs/topitems2212-banc/run.sh:$REPO"
"topitems2212mut:$REPO/tools/ironix/bancs/topitems2212-banc/mutants.sh:$REPO"
```

3. `Net/Definitions`, `Types/Profile`, `HudController` : rien. Le serveur publie deux attributs du Workspace, aucun remote, aucun champ de profil.
4. **Bouclier de base** : le service lit `BaseShieldService.IsShielded(player)` (`TopItemsService.luau`, `PROTECTIONS`). Le nom vient du travail en cours de l'autre agent : à vérifier à la fusion. Module présent sans cette fonction : personne n'est désigné, et une ligne le dit dans la sortie.

## Avant d'allumer (Cantin ou Clément, dans Creator Hub)

Ajouter un modèle d'effacement des données (Data Stores Manager > RTBF Deletion) : magasin ordonné `TopItemsV1_E2` (et `TopItemsV1_E2_DEV` au DEV), portée `global`, clé `User_{UserId}`. Le jeu TEST ajoute son propre suffixe.

## Fiche des écrans pour Clément

Règles communes : boutons du HUD livrés `Visible = false` (le code les montre), `Template` invisible, écran avec l'attribut `ScreenGroup = "Menu"`. Le code n'écrit que textes, images et visibilité ; ni couleur, ni taille, ni position.

**`UI_TopItems`**

| Élément | Type | Contenu écrit par le code |
| --- | --- | --- |
| `CloseButton` | bouton | |
| `Tabs.ServerTab`, `Tabs.WorldTab` | boutons | textes de Clément, par exemple « THIS SERVER » et « ALL SERVERS » |
| `Selected` dans chaque onglet | cadre ou image | visible sur l'onglet choisi |
| `List` | ScrollingFrame avec un UIListLayout trié par `LayoutOrder` | 6 lignes sur le serveur, 20 pour le monde |
| `List.Template` | cadre | cloné en `Row_1`, `Row_2`… |
| `RankLabel`, `PlayerName`, `ItemName`, `ValueLabel` | TextLabel | « #1 », « Alex », « Big Gold Sigma Drink », « +$1.2M/s » |
| `WhereLabel` (facultatif) | TextLabel | « Alex's shop », « Alex's shop, floor 2 », « Your shop » ; vide pour le monde |
| `RarityLabel`, `WeightLabel` (facultatifs) | TextLabel | « LEGENDARY », « 200 kg » ; poids vide pour le monde |
| `Avatar`, `Icon` (facultatifs) | ImageLabel | portrait du joueur, icône de l'objet |
| `You` (facultatif) | cadre ou image | visible sur sa propre ligne |
| `EmptyLabel` (facultatif, hors de `List`) | TextLabel | « Nothing to steal right now », « No items yet » |

Bouton d'ouverture : `TopItemsButton` dans `UI_HUD` (LeftRail et LeftRailTouch).

**`UI_UpdateLog`**

| Élément | Type | Contenu écrit par le code |
| --- | --- | --- |
| `CloseButton` | bouton | |
| `List` | ScrollingFrame, UIListLayout trié par `LayoutOrder`, `AutomaticCanvasSize` Y | |
| `List.Template` | cadre, `AutomaticSize` Y | cloné en `Update_6`, `Update_5`… |
| `UpdateTitle` | TextLabel | « The Big Smash » |
| `LinesLabel` | TextLabel, `TextWrapped`, aligné à gauche, `AutomaticSize` Y | 3 à 6 lignes à puces dans un seul texte, 100 caractères au plus par ligne |
| `NumberLabel` (facultatif) | TextLabel | « UPDATE 3 » |
| `Latest` (facultatif) | cadre ou image | visible sur la plus récente seulement |

Bouton d'ouverture : `UpdatesButton` dans `UI_HUD`, dans `UI_Settings`, ou les deux.

## Requêtes et limites

Un joueur = une clé = un entier qui contient à la fois le revenu et l'objet : une lecture suffit pour toute la liste.

| Requête | Par serveur de 6 joueurs | Limite Roblox du serveur |
| --- | --- | --- |
| Écriture ou retrait | 72 par heure au pire (tous changent d'objet à chaque passage), plus 1 par départ | écriture 30 + 5 × joueurs par minute, soit 3 600 par heure |
| Lecture triée | 12 par heure | 5 + 2 × joueurs par minute, soit 1 020 par heure |
| Noms des absents | 12 par heure au plus, groupés | 250 résultats par minute |

- Objet inchangé : aucune écriture (banc : 0 en 20 minutes).
- **Limite de tout le jeu** : lectures triées, 300 + 2 × joueurs connectés par minute. Les classements actuels en font déjà 3 par minute et par serveur (calcul : 2 + 4 stats toutes les 120 s). Dans le pire cas, des serveurs à un seul joueur, la limite tombe vers 300 serveurs aujourd'hui et vers 250 avec cette liste. Avec 6 joueurs par serveur, elle n'est jamais atteinte. Dépassée, la liste d'avant reste. Si le jeu approche ce niveau, espacer d'abord les classements actuels.
- Limites relevées dans la documentation Roblox. Elle dit aussi que le budget des lectures triées répond toujours 0 : la lecture est donc seulement espacée.

## Preuves

- Banc `topitems2212` : `on` 91 vérifications, `off` 6, 0 échec, sur les vrais services et un faux magasin de données. Il joue tri, égalité, panne, budget à zéro, départ, arrivée, objet tenu, volé, rangé, chaque protection, les deux écrans et la passe coupée (aucun store, aucun attribut, aucun bouton).
- `mutants.sh` : 8 défauts posés exprès (ordre inversé, protégé désigné, objet volé gardé, réécriture inutile, panne oubliée, arrivée lue comme boutique vide, arrondi, interrupteur ignoré), 8 attrapés.
- Typecheck A/B : 28 / 1 des deux côtés, aucune différence, require inconnus 0.
- Le banc a trouvé un vrai défaut pendant l'écriture : deux objets du catalogue avaient la même empreinte. Corrigé ; il vérifie maintenant tout le catalogue actif. À relancer quand des objets sont ajoutés.
- Banc lancé directement, pas par le lanceur (il n'y est pas inscrit).

## Risque pour le joueur

- Aucun argent, aucun achat, aucun profil touché. Au pire, une ligne fausse ou absente dans une liste.
- La liste du serveur attire les voleurs vers les plus riches : c'est le but, mais c'est une pression de plus sur eux.
- Un joueur qui ne revient jamais garde sa ligne dans la liste du monde.

## Ce que seul un humain peut juger

- Le faux magasin de données ne prouve pas le vrai : après allumage au DEV, regarder une fois que la liste du monde se remplit (5 minutes).
- Si la liste donne vraiment envie d'aller voler, et si le nom de la boutique suffit pour la trouver.
