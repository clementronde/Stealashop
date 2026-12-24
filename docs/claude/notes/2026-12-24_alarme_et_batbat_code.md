# Alarme en panne et BAT BAT : ce que le code doit savoir (24/12)

Mise à jour le 24/12 à 18 h 25 : noms définitifs, écrans construits, pas encore vus dans Studio ni posés au DEV. Image : ../captures/2026-12-24_vision/alarme_en_panne.jpg.

ALARME EN PANNE : CE QUE L'UI ATTEND DU CODE (pour Cantin ; complète L-1024 et L-1043)
Les six écrans sont validés par Clément (24/12). Les noms ci-dessous sont définitifs : ce sont ceux du script de pose. Pas encore dans le DEV : 8 images à publier.
Aucun nom existant ne change. Tout est posé éteint, sans script.

1. L'ÉTAT
- AlarmBroken (vrai ou faux) sur la parcelle, comme dans L-1043. L'heure de l'aube : Workspace.NightPhaseEndsAt.
- Nuits gagnées : NightsSurvived (0 à 5), le nom déjà employé pour les Night Quests, à confirmer par toi.
- Le serveur refuse LockShop pendant la panne, par la porte comme par la dalle.

2. LES ÉCRANS
StarterGui.UI_AlarmBands (propriétaire, plein écran). Pour montrer : Enabled = true, puis Visible = true sur UN moment.
   Broken     à la tombée de la nuit, 2,6 s
   DawnWon    à l'aube, nuit tenue, 2,4 s
   DawnLost   à l'aube, nuit perdue, 2 s
   La durée est dans l'attribut Seconds.
   Dans chacun : Dim (voile) ; Stage.Pop.PopScale (UIScale : grandit depuis le centre) ; Stage.Pop.Tilt (le contenu).
   Broken.…Tilt    TitleTop, TitleBottom, Goal, RewardText, Siren, Portrait, Reward
   DawnWon.…Tilt   TitleTop, TitleBottom, NightText, Nights, Portrait, Reward
   DawnLost.…Tilt  TitleTop, TitleBottom, KeepText, KeepCount, Nights, Siren
StarterGui.UI_AlarmTop (tout en haut)
   Reminder   rappel du propriétaire jusqu'à l'aube : Pop.PopScale, Pop.Tilt (DawnText, DawnTimer, GoalTop, GoalBottom, Siren, Reward)
   Announce   bandeau des autres joueurs, 2,4 s : Pop.PopScale, Pop.Tilt (OwnerLabel, BrokenText, Siren)
   Marker     repère vers la boutique : Siren, OwnerLabel, DistanceLabel, ArrowSide
OutOfOrder (Frame, éteint), à côté du Label, dans BB_ShopLock et dans LockButton.Timer de chaque parcelle : Plate, Siren, TitleTop, TitleBottom.

- Chaque texte a un jumeau noir, <nom>Shadow : écrire le même texte dans les deux (OwnerLabel et OwnerLabelShadow, DawnTimer et DawnTimerShadow…). Un nom long rétrécit tout seul.
- Reward : Night_1 à Night_5, une seule image visible. L'attribut RewardWord donne le mot : TITLE, AURA, WEAPON, SHOP, ITEM. Texte : « WIN THIS » + ce mot. Night_2, Night_4 et Night_5 ont Empty = true : dessin pas encore choisi, place vide.
- Nights : Cell_1 à Cell_5 ; montrer Won dans les nuits gagnées.
- Portrait : ViewportFrame vide. L'avatar se remplit comme dans l'écran de duel : tools/clement/alarme-v1/AlarmPortrait.luau, avec DuelBandes.luau.
- Marker : Position = le point de la boutique à l'écran (c'est le centre du gyrophare). Au bord de l'écran : ArrowSide visible, Rotation 0 à droite ; à gauche, Rotation 180 et Position.X = 1 moins sa valeur posée. Garder le centre du repère à 98 px au moins du bord : le nom fait 180 px de large au plus sur téléphone.

3. QUI VOIT QUOI
- Propriétaire, à la tombée : Broken une fois, puis Reminder jusqu'à l'aube. Reminder remplace « Dawn in » pour lui seul.
- Les autres : Announce, puis Marker, qui reste. Il s'efface près de la boutique (15 studs proposés). Deux pannes : un Marker par boutique (cloner), les annonces l'une après l'autre.
- Rien pendant un duel, une ouverture, une poursuite, un panneau ouvert ou le tuto : l'annonce attend ou saute, Reminder et Marker se cachent.
- Serveur privé : rien ne compte, donc ni récompense ni « NIGHT 3 OF 5 ».
- « MAXBUILDS' » : un nom qui finit par S prend une apostrophe seule, les autres « 'S ».

4. MOUVEMENT ET PLACE (mêmes règles que RUN! et l'entrée de zone, L-1045)
- Entrée : PopScale 0 vers 1,06 en 0,22 s, puis 1 en 0,12 s. Sortie : fondu 0,6 s. Reminder ne rejoue pas son entrée quand il revient.
- Un seul bandeau en haut à la fois. Ordre proposé : RUN!, annonce admin, entrée de zone, Announce (attend son tour, perdue après 20 s), Reminder (s'efface pour les autres, puis revient), fourgon, barre vers la zone suivante.
- Rangée des événements et boosts : cachée pendant Announce ; pendant Reminder (toute la nuit), elle descend dessous. À toi de voir.

5. LE VERROU
- Pendant la panne : OutOfOrder visible, Label caché, LockPrompt.Enabled = false, dalle rouge éteinte. L'inverse à l'aube.
- OutOfOrder.Siren clignote lentement : 1 s allumée, 1 s sombre (ImageColor3).
- BB_ShopLock n'est montré qu'au propriétaire aujourd'hui : pendant la panne, tous doivent le voir. S'il n'est pas dans le DEV, ton panneau de secours n'aura pas OutOfOrder : cloner celui d'un LockButton.Timer.

6. LA NUIT PERDUE : PROPOSITION, PAS UNE RÈGLE
Clément a validé les écrans ; il n'a pas répondu à part sur cette règle.
- Proposé : la nuit n'est perdue que si, à l'aube, un objet volé pendant la nuit n'a pas été repris.
- Proposé : le compte déjà gagné est gardé. 2 nuits gagnées restent 2. À zéro nuit gagnée, DawnLost sans KeepText, KeepCount ni Nights.
- DawnLost se montre à l'aube seulement ; au moment du vol, l'écran Revenge suffit.
- Question ouverte : un objet récupéré avec Revenge (Robux) compte-t-il comme repris ?

---

BAT BAT, arme de la nuit (palier 3 des Night Quests, validée par Clément le 24/12). À brancher une fois posée dans le DEV.

| DisplayName | Id | Asset (Assets/Tools) | Icône (Assets/Icons) | Tenue | Coups |
| Bat Bat | BatBat | TOOL_BatBat | ICON_TOOL_BatBat | celle de la batte, `ToolIdle_Shoulder` | `SwingBat` sur un joueur ; sur une vitre, `Hit_Crowbar_Overhead`, `Hit_Crowbar_Side`, `Hit_Crowbar_Thrust` |

- Aucune animation neuve : une main, même Grip que TOOL_Batte. Mesuré sur toutes les images de ces animations : elle ne traverse jamais le corps. Ne pas lui donner `Hit_Machete_Slice` (une oreille touche la tête).
- Contrat : Tool, `Handle` (MeshPart + SurfaceAppearance), Attachment `HitPoint` dans Handle, Grip réglée, CanBeDropped coupé, aucun script.
- **L'œil** : le MeshPart `OeilOuvert`, enfant direct du Tool, déjà soudé au Handle par un `Weld` (prepareParts le laisse tranquille). Livré avec `Transparency = 1`, il cache l'œil fermé quand il se montre. Au marqueur `Impact` de l'animation : `Transparency = 0`, puis `Transparency = 1` **0,4 s** plus tard. D'un coup, sans fondu. Un nouveau coup avant la fin relance les 0,4 s. Remettre à 1 quand l'arme est rangée. À faire chez chaque joueur qui voit le coup, visuel seulement.
- Puissance : **jamais plus forte que la meilleure arme du joueur** (le plus simple : la même puissance que sa meilleure arme). C'est une arme de prestige, elle ne s'achète pas, ne se vend pas et ne se vole pas. La valeur exacte est à toi.

Image dans Roblox : ../captures/2026-12-24_vision/batbat_roblox.jpg. Le modèle n'est pas encore publié ni posé.
