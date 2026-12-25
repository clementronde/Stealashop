# Pour Cantin : disco, contour des météorites, glissement (retours de Clément du 25/12)
Lu sur origin/main et dans le DEV en Edit. Rien n'a été joué ni posé.

## 1. Disco : « plein d'éléments super saturés pendant 2-3 s »
**Prouvé par le code : la scène arrive à pleine force en plein jour, la soirée ne tombe qu'en 2 s.**
- `EventDecorController` construit `DiscoScene` et change le ciel dès le premier relevé (`setSky`, puis `part("DiscoScene").new`). La soirée, elle, monte en `Config.Decor.FadeTime` = 2 s (`step`, `setEvening`).
- `DiscoScene` l. 62 : `FORCE = Disco.Force(true)` = 1,15, réglée pour le soir. Nappes, éclats, rayons et projecteurs (LightEmission 1) et lampe du joueur (l. 245, 1,15 x 4,5) l'ont dès la première image.

| Temps | Soirée | Soleil (x) | Exposition (x) | Faisceaux de la disco |
|---|---|---|---|---|
| 0 s | 0 | 1,00 | 1,00 | 1,15 (pleins) |
| 0,5 s | 0,16 | 0,91 | 0,97 | 1,15 |
| 1 s | 0,50 | 0,73 | 0,92 | 1,15 |
| 1,5 s | 0,84 | 0,54 | 0,86 | 1,15 |
| 2 s | 1 | 0,45 | 0,84 | 1,15 (le dosage validé) |

Au départ, les faisceaux s'ajoutent donc à un sol environ 2,6 fois plus éclairé par le soleil que prévu (1 / (0,45 x 0,84)).

**Prouvé aussi, second effet : un saut de couleur vers 1 s.** `EventThemeController.refresh` ne tourne qu'aux changements d'attributs et chaque seconde. Le serveur publie le décor jusqu'à 0,5 s après le thème (`TICK`). Jusqu'au relevé suivant, le thème joue l'ancien `FX_Event_Disco` : saturation -0,45, teinte rose (255, 178, 230). Puis il passe d'un coup à `ThemeLight` : saturation +0,06, teinte (232, 222, 255). À 1 s, la saturation de l'image saute d'environ 0,00 à 0,25 (base de la place : 0,22).

**Supposé** : que c'est bien ce que Clément a vu (aucune image du lancement). **Non vérifié** : des textures pas encore chargées ; aucun `PreloadAsync` ne vise celles des événements.

**Correction la plus simple (code, rien à changer dans nos modèles) :**
1. `EventDecorController`, branche Disco : ne construire la scène que la soirée tombée : `elseif key ~= sceneKey and evening >= 1 then`. La boule arrive 2 s plus tard ; la première vague est à 10 s (`FirstDelay`), rien n'est perdu.
2. `setSky(DiscoSky)` quand `evening >= 0.5`, pas à 0.
3. `EventThemeController` : appeler `refresh()` aussi quand la scène publiée (`EventDecor.SceneName`) arrive dans ReplicatedStorage ou en part.

À juger ensuite en Play, sur le même lancement.

## 2. Contour noir des météorites
**Aujourd'hui, le contour est un `Highlight`.**
- Vitres, portes et colis : réserve d'`OutlineController`, aspect de `Assets/FX/FX_Outline` (#040435, remplissage invisible, caché par les murs).
- Camion, coffre, fourgon : un `OutlineHighlight` dans leur modèle, allumé par `ShelfBoxController` (20 au plus, à moins de 100 studs). Votre code note 255 `Highlight` par client et non 31 : une météorite par rue ne pose pas de souci.

| Cassable | Contour aujourd'hui |
|---|---|
| Vitres, portes, colis, caisses des événements | oui, le bon |
| **Météorite** | **aucun** |
| Coffre Fortune Vault | noir pur, visible à travers les murs ; script déjà prêt : `coffre_contour_noir_2026-12-25.luau` |
| Fourgon | noir pur, caché par les murs : bon |
| Camions par rareté | contour présent, mais **pas noir** sur les 3 lus (Common gris, Rare bleu, Legendary or) ; choix de Clément à demander |

**De notre côté** : `tools/clement/meteorite_contour_noir_2026-12-25.luau` met une copie de `FX_Outline`, nommée `OutlineHighlight`, dans `ENV_Event_Meteor`. `ShelfBoxController` la prend par son nom, en vol comme au sol. Essayé sur le faux Studio, pas posé.

**De ton côté, une ligne** dans `breakMeteor` (`EventActionsService`), après `MeteorOpen` : détruire l'`OutlineHighlight` du modèle, sinon les éclats gardent le contour. L'éteindre ne suffit pas : `ShelfBoxController` rallume côté client ceux qui sont proches. Même risque à regarder sur le camion, le coffre et le fourgon, qui font `Enabled = false` (**non vérifié en jeu**).

## 3. Le glissement
1. L'annonce s'affiche en haut environ **6 s** (`EventTop.AnnounceTime` vaut 3 aujourd'hui).
2. Elle **glisse** ensuite en bas à droite en rapetissant depuis son centre et devient la petite icône de l'événement, avec son temps. Durée proposée : 0,4 s (à nous, pas de Clément).
3. Le haut est alors **vide** : plus de carte de l'événement en haut pendant qu'il tourne. L'annonce suivante peut entrer pendant que la première descend.
4. Téléphone : icône **sous** « Night in ». Ordinateur : **au-dessus**.
5. **Une seule icône par événement** : `EventPillsController` en montre déjà une en bas à droite (L-1050, point 10). L'annonce doit arriver sur cette pastille, qui n'apparaît qu'à l'arrivée. Il lui manque le temps écrit dessous (aujourd'hui dans la bulle seulement).
6. Joueur arrivé en cours d'événement : l'icône seule, sans annonce.

Places mesurées et conflits (Night in collé au bas du téléphone, pastilles sur le bouton de saut) : `evenements_bas_droite_mesures.md`.

Le dessin des annonces, dont le fond de « Stolen items can turn disco » à retirer, est chez a750. Ma pose `admin_abuse_ecrans` est suspendue : ne pas l'attendre.


---

# Événements en bas à droite : places mesurées (pour a750, 25/12)
Source : export du DEV du 24/12 (StarterGui, Edit) et code qui déplace en jeu (HudDevice, EventPillsController, Config/Hud). **Pas vérifié en Play.** Format : x, y, largeur, hauteur en px d'écran.

## Ce qui est déjà là
| Élément | Téléphone 844 x 390 | Ordinateur 1920 x 1080 |
|---|---|---|
| Night in | boîte 718, 372, 120 x 24 ; bande visible y 377 à 391 (**collée au bas**) | 1480, 1016, 432 x 60 |
| Pastilles (événement, boosts, bonus) | 782, 311, 36,5 de côté ; les autres vers la gauche, pas 42,5 | 1805, 903,5, 57,7 de côté ; pas 63,7 |
| Display | 782, 233, 46 x 50 (finit à 283) | 1734, 520, 90 x 97 |
| Barre d'objets | finit à x 595, dès y 342 | finit à x 1345 |
| Bouton de saut de Roblox | 749, 300, 70 x 70 (valeur connue du script Roblox par défaut, **non mesurée**) | aucun |

Deux constats :
1. Sur téléphone, il n'y a **aucune place sous Night in** : il touche le bas de l'écran. Il doit monter pour que l'icône passe dessous (sa place a été validée en L-1005 : à faire voir à Clément).
2. Les pastilles actuelles tombent **sur le bouton de saut** (x 782 à 818, y 311 à 347), si sa place est bien celle ci-dessus.

## Places proposées
**Téléphone**, zone libre x 603 à 741, y 285 à 370, à gauche du saut :
- Night in : bande 621, 292, 120 x 13,5 (bord droit à 741) ;
- icône de l'événement : 704,5, 313,5, 36,5 de côté ; temps dessous : y 352 à 364 ;
- boosts à sa gauche : x 662 puis 619,5, même y. **3 cases en tout**, au-delà « +N » dans la 3e.
- Si Clément ne veut pas bouger Night in : même rangée, icône au-dessus de lui, rien d'autre ne change.

**Ordinateur**, au-dessus de Night in, là où sont déjà les pastilles :
- icône de l'événement : 1805, 903,5, 57,7 de côté ; temps dessous : y 965 à 987 (29 px avant Night in) ;
- boosts à sa gauche : x 1741,3, 1677,6, 1613,9…

Ordre : l'événement toujours le plus à droite. La bulle d'une pastille s'ouvre vers le haut ; à 844 elle fait 187 x 87 (y 220 à 306 avec ces places) et passerait sur Night in tant qu'elle est ouverte.
