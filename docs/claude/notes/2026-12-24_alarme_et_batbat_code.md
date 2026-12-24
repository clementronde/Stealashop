# Alarme en panne et BAT BAT : ce que le code doit savoir (24/12)

ALARME EN PANNE : CE QUE L'UI ATTEND DU CODE (pour Cantin ; complète L-1024 et L-1043)
Les six écrans sont validés par Clément le 24/12 vers 18 h (image : ../captures/2026-12-24_vision/alarme_en_panne.jpg). Ils sont en construction chez nous, pas encore dans le DEV.
Ton attribut `AlarmBroken` (L-1043) reste le nom à utiliser : `AlarmBrokenUntil` plus bas n'est qu'une idée pour connaître aussi l'heure de l'aube.
La règle de la nuit perdue (point 4) est une proposition de notre côté : Clément a validé les écrans, il n'a pas confirmé cette règle à part.

Aucun nom existant ne change. Les nouveaux noms ci-dessous sont des propositions, à toi de trancher.

1. L'ÉTAT QUI MANQUE (lu dans le code d'origin/main)
- Le verrou ne connaît que deux états : LockedUntil sur la parcelle, LockReadyAt sur le joueur. Rien ne dit « alarme en panne ».
- Proposé : un attribut AlarmBrokenUntil sur la parcelle (heure serveur de l'aube), posé à la tombée de la nuit, retiré à l'aube ou au départ du joueur. Tous les clients le lisent : annonces, repère, panneau, gyrophares et ouvriers.
- Proposé sur le joueur : NightsWon (0 à 5), pour la récompense visée et pour l'aube.
- Le temps restant existe déjà : Workspace.NightPhaseEndsAt.
- Le serveur refuse LockShop tant que l'alarme est en panne, par la porte comme par la dalle.

2. QUI VOIT QUOI
- Propriétaire, à la tombée : les deux bandes « YOUR ALARM IS BROKEN! / SURVIVE UNTIL DAWN », une fois, 2,6 s, au milieu de l'écran. Ensuite le rappel (temps et récompense) jusqu'à l'aube. Il remplace « Dawn in » pour lui seul : jamais deux fois le même temps.
- Les autres : le bandeau « MAXBUILDS' ALARM IS BROKEN! » 2,4 s, et le repère sur la boutique (nom et distance), qui reste. Hors de l'écran, le repère va au bord avec la flèche. Même principe que Marker de UI_TruckGuide. Il s'efface près de la boutique (15 studs proposés).
- L'image et le mot de la récompense suivent la nuit en cours : THIS TITLE, THIS AURA, THIS WEAPON (BAT BAT), THIS SHOP, et la 5e nuit comme dans l'écran Night Quests.
- Rien pendant un duel, une ouverture, une poursuite, un panneau ouvert ou le tuto : l'annonce attend ou saute, le rappel et le repère se cachent.

2 bis. PLACE : TOUT EN HAUT (mêmes règles que RUN! et l'entrée de zone, L-1045)
- Rappel et bandeau des autres : IgnoreGuiInset, 5 px du bord réel, centrés, penchés de 2 degrés, sans fond derrière, entre les boutons de Roblox et cadeau / invitation / réglages.
- Entrée : la même que l'entrée de zone, depuis le centre. Sortie : fondu 0,6 s. Le rappel ne rejoue jamais son entrée quand il revient.
- Un seul bandeau en haut à la fois. Ordre proposé, avec nos deux places :
   1  RUN!
   2  Annonce admin
   3  Entrée de zone
   4  Alarme d'un autre joueur     2,4 s ; attend la fin de 1, 2 et 3, puis passe ; perdue après 20 s d'attente (le repère suffit)
   5  Rappel du propriétaire       long ; s'efface pour 1 à 4, puis revient
   6  Fourgon                      (éteint)
   7  Barre vers la zone suivante
- Les cartes des intrus et l'alerte « on vole ta boutique » gardent tes règles ; elles passent devant le rappel.
- Rangée des événements et boosts : cachée pendant le bandeau de 2,4 s. Pendant le rappel (4 min), elle descend dessous, pour ne pas disparaître toute la nuit : à toi de voir.

3. LE VERROU
- LockPrompt de la porte : Enabled = false pendant la panne.
- Le texte du Timer.Label de la dalle et du Label de BB_ShopLock ne suffit pas : le panneau a des bandes et un voyant. Proposé : un cadre OutOfOrder, éteint, posé par nous dans LockButton.Timer et dans BB_ShopLock ; le code montre OutOfOrder et cache Label, puis l'inverse à l'aube.
- La dalle rouge s'éteint pendant la panne. L'alarme rouge du panneau clignote lentement : 1 s allumée, 1 s éteinte.
- BB_ShopLock n'est montré qu'au propriétaire aujourd'hui : pendant la panne, tous doivent le voir.

4. L'AUBE ET LA NUIT PERDUE (proposition, à confirmer avec Clément)
- La nuit n'est perdue que si, à l'aube, un objet volé pendant la nuit n'a pas été repris. Repris avant l'aube : la nuit est gagnée. Le joueur se bat jusqu'au bout.
- Le compte déjà gagné est gardé : une nuit perdue ne fait jamais reculer. 2 nuits gagnées restent 2.
- Gagné : « YOU SURVIVED THE NIGHT! », « NIGHT 3 OF 5 », cinq cases, récompense obtenue, 2,4 s.
- Perdu : « ROBBED BEFORE DAWN! », « YOU KEEP 2 OF 5 », 2 s, à l'aube seulement : au moment du vol, l'écran Revenge suffit. À zéro nuit gagnée : sans « YOU KEEP ».
- Reste à dire par toi : objet récupéré avec Revenge (Robux), est-ce « repris » ? Et si le propriétaire part avant l'aube ?

5. AUTRES RÈGLES
- Serveur privé : rien ne compte, donc ni récompense ni « NIGHT 3 OF 5 » à l'écran.
- « MAXBUILDS' » : un nom qui finit par S prend une apostrophe seule, les autres « 'S ».

---

BAT BAT, arme de la nuit (palier 3 des Night Quests, validée par Clément le 24/12). À brancher une fois posée dans le DEV.

| DisplayName | Id | Asset (Assets/Tools) | Icône (Assets/Icons) | Tenue | Coups |
| Bat Bat | BatBat | TOOL_BatBat | ICON_TOOL_BatBat | celle de la batte, `ToolIdle_Shoulder` | `SwingBat` sur un joueur ; sur une vitre, `Hit_Crowbar_Overhead`, `Hit_Crowbar_Side`, `Hit_Crowbar_Thrust` |

- Aucune animation neuve : une main, même Grip que TOOL_Batte. Mesuré sur toutes les images de ces animations : elle ne traverse jamais le corps. Ne pas lui donner `Hit_Machete_Slice` (une oreille touche la tête).
- Contrat : Tool, `Handle` (MeshPart + SurfaceAppearance), Attachment `HitPoint` dans Handle, Grip réglée, CanBeDropped coupé, aucun script.
- **L'œil** : le MeshPart `OeilOuvert`, enfant direct du Tool, déjà soudé au Handle par un `Weld` (prepareParts le laisse tranquille). Livré avec `Transparency = 1`, il cache l'œil fermé quand il se montre. Au marqueur `Impact` de l'animation : `Transparency = 0`, puis `Transparency = 1` **0,4 s** plus tard. D'un coup, sans fondu. Un nouveau coup avant la fin relance les 0,4 s. Remettre à 1 quand l'arme est rangée. À faire chez chaque joueur qui voit le coup, visuel seulement.
- Puissance : **jamais plus forte que la meilleure arme du joueur** (le plus simple : la même puissance que sa meilleure arme). C'est une arme de prestige, elle ne s'achète pas, ne se vend pas et ne se vole pas. La valeur exacte est à toi.

Image dans Roblox : ../captures/2026-12-24_vision/batbat_roblox.jpg. Le modèle n'est pas encore publié ni posé.
