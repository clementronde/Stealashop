# Finitions d'interface du 24/12 : carte « NOT ENOUGH CASH! », manette et télé, onglets (L-1039, L-980, L-1042)

Base `2471646c`. Statut : **Codé · Vérifié auto**, pas joué. Rien poussé, liaison pas touchée, place seulement lue (Edit).
Interrupteurs : `PadFixes2412` et `PressedTabText`, DEV seul ; la carte suit `CashShortOffer` (DEV seul). Coupés, tout est comme avant.

## 1. Carte « NOT ENOUGH CASH! » (L-1039)
- `Card.PackAmount` : « +$60K », le montant du pack proposé (`Monetization.CashPackAmount`, celui de sa carte dans la boutique).
- `Card.PackImages` : l'image du nom du pack (`Cash10`, `Cash60`, `Cash720`…) seule montrée. Pack sans image : aucune.
- `Card.Message` : plus jamais écrit. `Card.BuyButton.Price` : le chiffre lu chez Roblox, « Buy » tant qu'il n'est pas lu.
- Ouverture depuis le centre, 0,9 à 1 en 0,15 s (courbe V0 : Quad Out). Fermeture : celle des autres fenêtres.
- En plus de la demande : chaque texte est aussi écrit dans son ombre `F2R_Shadow_<Nom>` si elle existe. Sans ça, l'ombre garderait l'exemple.
- Le plus gros pack ne couvre pas : pas de carte, la boutique s'ouvre. Prouvé au dollar près (4 320 000 $ et 4 320 001 $).

## 2. Manette et télé (L-980, `PadFixes2412`)
| Point | Ce qui change |
|---|---|
| (1) `UI_Feedback` | Ouverte par l'invite : BUG est choisi, jamais la croix. A choisit et envoie, B ferme |
| (2) `UI_CashOffer` | BuyButton est choisi, même par-dessus une autre fenêtre. B ferme la carte seule, la fenêtre dessous reprend la main |
| (3) Pastilles de boost | La bulle s'ouvre quand la pastille est choisie, se ferme quand elle ne l'est plus ou au retour à la souris |
| (4) Aides des touches | L1 et R1 à la manette, B tant qu'une fenêtre que B ferme est ouverte. Image de la manette branchée. **Rien à l'écran tant que Clément n'a pas posé ses éléments** |
| (6) `UI_EventTop` | Déjà à 54 px à 1080 (`TopTv`). Sur un écran plus grand, la marge suit : 108 px à 2160 |
| (6) `UI_Announce` | `Banner` et `BigAnnounce` descendent sous la marge. La barre de Roblox compte : si elle suffit, rien ne bouge. `BoxCard` prend la place de `Banner` |
| Cinq `TvPosition` | Le code les lisait déjà : la règle vaut pour tout élément qui porte l'attribut. Prouvé sur les cinq, avec leurs valeurs de la place |

`UI_ZoneBanner.Banner` descend sous la rangée des événements puis revient à sa `TvPosition`.

**Avis sur (5), textes plus gros à la télé** : pas de `UIScale` général. Les fenêtres remplissent déjà presque la zone sûre (`UI_Feedback` fait 80 % de la hauteur) : on gagnerait 10 %, il en faut 60 pour un texte de 16 px.
Mieux : Clément agrandit les textes de Réglages et de Daily, ou donne une taille télé par texte dans un attribut, sur le modèle de `TvPosition`.

## 3. Onglets (L-1042, point 10)
- `PressedState.Group` : sans un onglet posé enfoncé et un posé en relief, l'écart est celui des « Rectangle 2 » de `Pressed` et `Relief`.
- **Un interrupteur quand même** (`PressedTabText`) : les onglets de la vue des chances changent, c'est le but. Relevé dans la place : 0,113636, exactement l'écart entre ses exemples (0,1682 et 0,2818).
- Feedback, Upgrades : rien ne change, prouvé. Index a son propre code.

## Lignes de contrat (`Contract/UI.luau`)
Dans `UI_CashOffer`, remplacer la ligne de `Card.Message` et en ajouter deux :
```lua
{ Path = "Card.Message", Class = "TextLabel", Optional = true, Note = "texte de Clément, jamais écrit par le code (L-1039)" },
{ Path = "Card.PackAmount", Class = "TextLabel", Optional = true, Note = "le montant du pack proposé n'est pas écrit" },
{ Path = "Card.PackImages", Class = "GuiObject", Optional = true, Note = "pas d'image du pack (un enfant par clé : Cash10, Cash30, Cash60, Cash180, Cash300, Cash720)" },
```
Dans `hotbarElements`, puis un écran neuf :
```lua
{ Path = "Bar.PadPrev", Class = "GuiObject", Optional = true, Note = "L1 n'est pas montré à la manette (L-980)" },
{ Path = "Bar.PadNext", Class = "GuiObject", Optional = true, Note = "R1 n'est pas montré à la manette (L-980)" },
```
```lua
table.insert(UI.Screens, {
	Name = "UI_PadHints",
	Class = "ScreenGui",
	Optional = true,
	Elements = {
		{ Path = "PadBack", Class = "GuiObject", Optional = true, Note = "« B : fermer » n'est pas montré à la manette (L-980)" },
		{ Path = "PadBack.KeyIcon", Class = "ImageLabel", Optional = true, Note = "l'image de la touche B n'est pas écrite" },
	} :: { Element },
})
```

## Pour Clément (facultatif)
| Nom | Où | Quoi |
|---|---|---|
| `PadPrev`, `PadNext` | `UI_Hotbar.Bar`, `LayoutOrder` 0 et 100 (aux deux bouts, ils suivent la barre) | Un ImageLabel, ou un cadre avec un ImageLabel `KeyIcon` : le code y met l'image de la touche. `Visible = false` |
| `UI_PadHints.PadBack` | Écran neuf, **allumé**, `DisplayOrder` au-dessus des fenêtres | Un cadre « CLOSE » avec `KeyIcon`, `Visible = false`. Un seul pour toutes les fenêtres |
| `UI_CashOffer.Card` | Déjà dessinée | Ni attribut `Appear` ni UIScale à lui, sinon 0,9 à 1 ne joue pas. `DisplayOrder` au-dessus des autres fenêtres |

## Fichiers pris en plus de la liste
`Shared/Gamepad` (`FixesOn`, `KeyImage`), `UI/Motion` (`SetOpening` : l'ouverture d'un écran, 4 lignes), `Config/UiMotion` (`UI_PadHints` reste visible sous une fenêtre). `Shared/CashShort`, `FeedbackController` et `AnnounceController` : rien à changer.

## Vérifié
- Banc neuf **`finitions2412`** : 240 contrôles, vrais contrôleurs, écrans et valeurs de la place, souris, doigt et manette, allumé et coupé.
- **`finitions2412mut`** : 39 mutants, un par règle, tous rouges.
- `argentmanque` : **une attente changée exprès** (`Card.Message` garde le texte de Clément), copie d'avant gardée (`client.luau.avant-finitions2412`).
- Typecheck : 28 et 1, comme la base.
- **Validation : OUI pour l'arbre src d482ebc5 = commit 96691273**, 36 bancs, 36 SUCCES, dossiers `/c/StealAShop/.lancements-bancs/` :
  - `20261224-202317-96691273` : `finitions2412 finitions2412mut argentmanque argentmanquemut hautlibre hautecran eventtop eventtopmut manette1812 hudappareil lotd1612 oddsfix` ;
  - `20261224-202742-96691273` : `l851 pastilles pastillescoupe hud1612 pillsf2r fileannonces adminannonce rubanachats feedback correctifsecrans bandeau2212 tutov4` ;
  - `20261224-202908-96691273` : `l805 lotl1612 rtbf grandeannonce boxcard centreui a492 a508 quetesnuit offresmoment boutiquev38 l885`.

## Bancs à jouer sur l'ensemble fusionné
Ils chargent un de mes fichiers, pas joués ici :
`hautecranmut quetesnuitmut offresmomentmut l772 petitsmonde camion2312 p1tuto adminannoncecoupe catalogue950 offres984 a450 centreuimut boutiquev38mut rtbfcoupe`
`UI/Motion` et `Config/UiMotion` (quelques lignes ajoutées) sont chargés par environ 240 bancs : la série complète les couvre.

## Supposé, pas vérifié
- `A` sur la case du message ouvre le clavier : la doc de Roblox dit qu'une TextBox prend le focus « par la sélection à la manette ». À voir avec une vraie manette.
- Les images des touches (`GetImageForKeyCode`), déjà utilisées par le bouton E dynamique.
- La hauteur de la barre de Roblox sur une vraie console : le code la lit, il marche avec ou sans.

## Risque
P1 à la manette (fenêtres sans issue avant ce lot), P2 pour le reste. Rien n'est envoyé au serveur ; aucun achat sans clic sur BuyButton.

## Fiche d'essai (3 min, DEV, manette branchée au PC)
- **Préparer** : hors tuto, devant la boîte aux lettres du hub ; toucher la manette une fois.
- **Faire** : ouvrir la boîte par l'invite, choisir IDEA, écrire, SEND ; la rouvrir, B. Puis Select, aller sur une pastille de boost en bas à droite.
- **Observer** : un bouton encadré dès l'ouverture, B ferme et le perso remarche, la bulle s'ouvre sur la pastille choisie.
- **Problème si** : aucun bouton encadré, B sans effet, bulle qui reste, ou quoi que ce soit de changé à la souris ou au téléphone.
