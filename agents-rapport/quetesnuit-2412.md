# Quêtes de nuit et alarme en panne (L-1043, L-1024 point 1 ; Clément et Cantin, 24/12)

Base `32952f16`, commits `abdca5c2` (règles), `2c0d20e4` (écrans de Clément, nuit jugée à l'aube), `ad9d8b0a` (panneau du verrou) et `750306b0` (corrections de la relecture). Statut : **Codé · Vérifié auto**, pas joué. Rien poussé, liaison pas touchée, place pas ouverte.
Interrupteur : `NightQuests = false`, `NightQuestsDev = true` (sauvegarde et objets volés : DEV seul jusqu'à l'essai de Cantin). Lu au démarrage du serveur. Coupé : la nuit d'avant, verrou compris.

## Ce que le joueur voit au DEV
- **La nuit tombe, 3 joueurs au moins** : l'alarme d'une boutique tombe en panne (deux boutiques dès 5 joueurs). Son verrou gratuit s'arrête et se refuse : « Your alarm is broken: no lock until dawn! ».
- **Avec les écrans de Clément** : `Broken` puis `Reminder` pour le propriétaire ; `Announce` puis un `Marker` par boutique pour les autres ; le panneau OUT OF ORDER sur la dalle et sur la porte, vu par tous ; `DawnWon` ou `DawnLost` à l'aube.
- **Sans eux (aujourd'hui)** : les mêmes moments par l'annonce ordinaire, « BOB'S ALARM IS BROKEN! », « YOU SURVIVED THE NIGHT! », « ROBBED BEFORE DAWN! ». Le serveur regarde si l'écran est dans StarterGui : jamais les deux.
- **À l'aube, s'il a tenu**, les autres lisent « Bob survived the night! » (annonce ordinaire dans tous les cas : aucun écran de Clément ne la remplace).

## La nuit perdue (règle du 24/12 au soir)
Jugée à l'aube : perdue si un objet pris dans sa boutique pendant la nuit n'est pas repris, qu'il soit chez un voleur, dans ses bras ou tombé dehors. Repris : revenu en route ; revolé au voleur et rapporté chez soi, même vendu ou donné à la renaissance ensuite ; racheté avec Revenge avant l'aube, pour ce vol-là (la copie d'un vol du jour n'efface pas celui de la nuit). Les nuits gagnées restent gagnées.

## Objets rangés une fois choisi
Plus de la moitié du revenu exposé au moment de la panne retiré par le propriétaire lui-même : il en est prévenu une fois, tout de suite (« Too many items put away: put them back, or this night won't count! »). Au bout de 20 s en tout dans la nuit, elle ne compte plus, ni gagnée ni perdue, même s'il remet tout juste avant l'aube. Ces 20 s laissent déplacer un objet. Un objet volé n'est jamais « rangé », quoi qu'il devienne ; un objet remis, ou un autre exposé à sa place, compte. Valeurs : `StashShare`, `StashSeconds`.

## Règles prises en plus de celles du chef (V0)
1. **Objets rangés** : les 20 s de battement ci-dessus sont une V0 ajoutée par moi.
2. **Objet pris avant la nuit** et déposé pendant : ne compte pas, même lâché dehors puis ramassé par un autre. Pris la nuit et déposé par un second voleur : compte.
3. **Absent** : moins de 3 studs en 2 min (L-439). Le serveur ne voit pas les touches : resté 2 min sur son tapis, un joueur compte comme absent, donc jamais choisi.
4. **Débutant** : moins de 10 min de jeu, ou encore protégé des vols (15 min). Un joueur sur l'écran de chargement n'est pas choisi non plus.
5. **Verrou payé** : tout verrou en cours qui n'est pas le verrou gratuit (acheté, offre de 30 min, posé par un admin). Il passe aussi devant le panneau OUT OF ORDER : le temps du verrou s'affiche.
6. **Long Lock** et VIP rallongent le verrou gratuit : en panne, plus de verrou à rallonger, pour eux aussi. À trancher par Cantin ; pour l'inverser au banc : `LONG_LOCK_KEPT` dans `tests.luau`.
7. « Choisi la nuit d'avant » se retient par compte : partir et revenir ne l'efface pas.
8. Le titre se met tout seul à la première nuit gagnée, et seulement à qui n'en montre aucun. Il est exclu de GIVE TITLE (note de Clément).
9. **Récompense pas encore livrée** : ni image, ni « WIN THIS AURA » sur les écrans. Rien n'est promis avant d'exister.
10. Le compte continue après 5 : « NIGHT 6 », cinq cases pleines, sans récompense.
11. Un bandeau ou une annonce qui n'a pas pu se montrer en 20 s est perdu ; le rappel et le repère se cachent, puis reviennent sans rejouer l'entrée.
12. Haut de l'écran : l'annonce passe par la file existante et attend sa place ; la rangée des événements se cache pour elle. Le rappel s'efface devant toute autre carte et se tient sous la rangée des événements.
13. Dalle du verrou « éteinte » : couleur assombrie de 60 %, sans néon, le temps de la panne. Rendue telle quelle ensuite.
14. `NightCycleService.SkipTo` marche aussi au jeu DEV quand `NightQuests` est allumé (avant : Studio seulement), pour l'essai ; TEST, LAB et PROD le refusent toujours.

## Pas fait, à mettre en lot
- **Titre animé** (reflet, cinq étoiles, `TitleStyles/NightSurvivor/Layout`) : pas court. La fonction à copier, `tools/clement/titre_night_survivor_dev.luau`, n'est pas dans le dépôt (cherchée jusqu'à `07557d87`), et il faut toucher `PlayerTitleController` et l'onglet TITLES. En attendant : le style simple de Clément.
- **Avatar dans `Portrait`** : `tools/clement/alarme-v1/AlarmPortrait.luau` n'est pas dans le dépôt non plus. Le cadre reste vide.
- **Aura, Bat Bat, design, objet** : `Live = false` dans `Config/NightQuests`. Le contenu arrivé : `Live = true`, plus son branchement là où il se porte. Bat Bat : la puissance de la meilleure arme du joueur, jamais plus.

## Pour Clément
Ses noms sont branchés tels quels : `UI_AlarmBands` (`Broken`, `DawnWon`, `DawnLost`, attribut `Seconds`), `UI_AlarmTop` (`Reminder`, `Announce`, `Marker`), `LockButton.OutOfOrder` et `BB_OutOfOrder` avec leur `Siren` (note du 24/12, 18 h 53), les jumeaux `…Shadow`, `Night_1` à `Night_5` et `RewardWord`, `Cell_1` à `Cell_5` et `Won`. Tout est facultatif et sert dès qu'il est posé.
Pendant la panne, chez chaque joueur et pour chaque boutique : `LockButton.OutOfOrder` allumé, `Timer` éteint, dalle éteinte ; une copie de `BB_OutOfOrder` sur `PlotDoor/ShutterButton` ; chez le propriétaire, l'étiquette LOCK et l'invite coupées. L'inverse à l'aube. `Label` n'est pas touché par le panneau, et la taille des deux BillboardGui n'est pas changée.

**Décor 3D, noms proposés** (un modèle dans `ReplicatedStorage/Assets`, copié chez chaque joueur sur les points de la boutique en panne, retiré à l'aube) :

| Modèle | Points (Attachment) dans chaque boutique |
| --- | --- |
| `ENV_Night_AlarmLight` (gyrophare) | `AlarmLight_01` à `_06` |
| `ENV_Night_RepairWorker_01` (le grand maigre) | `RepairWorker_01` |
| `ENV_Night_RepairWorker_02` (le petit rouge) | `RepairWorker_02` |

Ouvriers : un `Animator` et `Animations/Repair`, jouée en boucle. Pièces ancrées ou soudées à la PrimaryPart, pivot en bas au centre, aucun script.

## Attributs répliqués (aucun remote neuf)
| Attribut | Où | Valeur |
| --- | --- | --- |
| `AlarmBroken` | parcelle | `true` pendant la panne, sinon absent |
| `NightsSurvived` | Player, et champ du profil | nuits gagnées |
| `NightQuest` | Player | `Holding` pendant sa panne (`Void` : objets rangés, elle ne compte plus), puis `Won` ou `Lost` jusqu'à la nuit suivante ; sinon absent |
| `NightQuestSpot` | Player en panne | haut de sa porte (Vector3), pour le repère quand la boutique n'est pas chargée |
| `NightPhaseEndsAt` | Workspace | existait : heure serveur de l'aube |

Le profil ne garde que `NightsSurvived` : facultatif, absent du gabarit, écrit seulement à une nuit gagnée. `DataService` n'est pas touché.

## Lignes à ajouter dans les fichiers interdits (essayées dans une copie : aucune erreur de type)
`Contract/Attributes.luau`, avec les attributs « posés par le code, lus par le client » :
```lua
		{ Name = "AlarmBroken", On = "parcelle PlayerPlot dont l'alarme est en panne cette nuit (true) ; absent sinon (L-1043)", By = "NightQuestService, SkillTreeService, ShopLockController, NightQuest/Decor" },
		{ Name = "NightsSurvived", On = "Player : nuits gagnées avec une alarme en panne (L-1043)", By = "NightQuestService, NightQuestController" },
		{ Name = "NightQuest", On = "Player : Holding pendant sa panne (Void : elle ne compte plus), puis Won ou Lost jusqu'à la nuit suivante ; absent sinon (L-1043)", By = "NightQuestService, NightQuestController" },
		{ Name = "NightQuestSpot", On = "Player en panne : haut de la porte de sa boutique (Vector3, L-1043)", By = "NightQuestService, NightQuestController" },
```
`Contract/Models.luau`, dans `Parts` de `PlayerPlot` :
```lua
		{ Name = "AlarmLight_%02d", From = 1, To = 6, Class = "Attachment", Silent = true }, -- L-1043 : gyrophares
		{ Name = "RepairWorker_%02d", From = 1, To = 2, Class = "Attachment", Silent = true }, -- L-1043 : ouvriers
```
et dans `Inside` de son `LockButton`, à côté de `Timer` : `{ Name = "OutOfOrder", Class = "LayerCollector", Optional = true, Note = "facultatif : panneau du verrou en panne, L-1043" },`

`Contract/UI.luau`, en fin de fichier avant le retour :
```lua
-- L-1043 (Features.NightQuests) : alarme en panne, NightQuestController ; tout est facultatif.
do
	local function screen(name: string, moments: { [string]: { string } })
		local elements: { Element } = {}
		for moment, texts in moments do
			table.insert(elements, { Path = moment, Class = "GuiObject", Optional = true, Note = `{moment} ne se montre pas` })
			for _, text in texts do
				table.insert(elements, { Path = `{moment}.{text}`, Class = "TextLabel", Optional = true, Note = `{moment} : {text} pas écrit` })
			end
		end
		table.insert(UI.Screens, { Name = name, Class = "ScreenGui", Optional = true, Elements = elements })
	end
	screen("UI_AlarmBands", { Broken = { "RewardText" }, DawnWon = { "NightText" }, DawnLost = { "KeepText", "KeepCount" } })
	screen("UI_AlarmTop", { Reminder = { "DawnTimer" }, Announce = { "OwnerLabel" }, Marker = { "OwnerLabel", "DistanceLabel" } })
	table.insert(UI.Billboards, { Name = "BB_OutOfOrder", Class = "BillboardGui", Optional = true, Elements = { { Path = "Panel.Siren", Class = "ImageLabel", Optional = true, Note = "la sirène ne clignote pas" } } })
end
```
`AdminService.luau`, avec les autres `handlers` :
```lua
handlers.NightQuest = function(call: Call): (boolean, string)
	return (require :: any)(script.Parent.NightQuestService).Test(call.admin, call.text or "break")
end

```
`Config/Admin.luau`, dans `Commands` :
```lua
	{ Id = "NightQuest", Section = "Events", Target = false, StudioOnly = true, DevOnline = true, Args = "text = break or dawn" },
```
`Test` se refuse tout seul hors du DEV et de Studio (place DEV ou pas publiée).

## Fichiers
- Neufs : `Config/NightQuests`, `NightQuestService`, `NightQuestController` et `NightQuest/Show`, `Marker`, `Decor`, `tools/ironix/bancs/quetesnuit-banc/`.
- Touchés : `NightCycleService` (`WasNightForced`, `SkipTo` au DEV), `SkillTreeService` (le verrou : refus, `HasPaidLock`, `StopFreeLock`), `PlayerTitleService` et `Config/Titles`, `Types/Profile`, `Config/Features` (bloc de fin), Réserve (section B).
- Pris hors de ta liste, aucun agent ne les déclarait : `ShopLockController` (verrou en panne), `UI/TopSpace` (deux cartes ajoutées), `RevengeService` (`OnDelivered` : prévient qu'une copie payée est livrée, après le don ; rien d'autre n'y change).
- `Config/Night` : pas eu besoin d'y toucher.

## Vérifié automatiquement
- **Validation : OUI pour l'arbre src 0d637d6b = commit `750306b0` (12 SUCCES)**, dossier `/c/StealAShop/.lancements-bancs/20261224-192610-750306b0` : `quetesnuit`, `quetesnuitmut`, `revenge2212`, `nuitouverte`, `nuitouvertemut`, `murnuit`, `nuitnettoie`, `nuitmaison`, `bouclierbase`, `lockbutton`, `l741`, `ancienprofil`.
- Banc `quetesnuit`, 319 contrôles, attentes en littéraux, vrais services : nuits entières au rythme du vrai cycle, chaque règle de choix une par une, verrou gratuit refusé et verrou payé gardé, chaque sorte de vol, reprise chez le voleur puis vente ou vraie renaissance, rachat par le vrai RevengeService (vol du jour et de la nuit), objets rangés, erreur au moment de créditer, départ, trop peu de joueurs, serveur privé, rue fermée, nuit forcée, récompense livrée après coup, Long Lock, coupé, PROD, écrans et panneau d'abord absents puis posés.
- Sauvegarde : vrais ProfileStore et DataService, serveur coupé net 10 s après l'aube, départ, retour, interrupteur coupé puis rallumé : rien de perdu.
- `quetesnuitmut` : 87 mutants, un par règle, tous rouges.
- Typecheck A/B : 28 / 1 avant et après.
- **À rejouer sur l'ensemble fusionné.** Verts sur un commit précédent de ce lot : `tutonight`, `vedette`, `equipements`, `bouclierachat`, `lockfor`, `lockchase`, `lockplus5`, `lockshoprange`, `longlock`, `verroupiege`, `l786`, `l800`, `a159`, `decompte`, `adminv6b`, `l797`, `l804`, `a61`, `a84`, `a442`, `prodreset`, `publicationpaires`, `ecransvol`, `hautlibre`, `bandeau2212`. Jamais joués ici, ils lisent un fichier touché : `colline`, `adminf2r`, `adminv5`, `argentmanque`, `defenses`, `l1001`, `offresuncoup`, `petitsecrans`, `pvp2112`, `trouexpulsion`, `upgclic`, `vitrepresentoir`, `wanted2212`, `ecransvolmut`.
- Les deux bancs neufs sont inscrits au lanceur, en fin de tableau.

## Supposé, pas vérifié
- Le rendu et le ressenti d'une nuit à plusieurs. Les écrans ont été essayés avec de faux éléments aux noms de Clément, pas avec les siens.
- La place exacte des cartes du haut : le faux écran n'a pas de tailles, la règle `TopSpace` est couverte par son banc `hautlibre`.
- `StarterGui` lu par le serveur : vrai dans Roblox, simulé ici.

## Risque pour le joueur
P0 si le verrou refuse alors que l'alarme n'est pas en panne, ou si un verrou ou un bouclier acheté saute : gardé par les scénarios `verrou`, `choix` et `off`, avec leurs mutants. Perte d'objets : normale dans cette quête, limitée aux joueurs que `Refusal` laisse choisir.

## Fiche d'essai (sauvegarde et objets volés : catégorie obligatoire)
- **Préparer** : DEV publié avec ces commits, 3 joueurs (ou seul avec la commande `NightQuest`, une fois branchée), ta boutique garnie, ton verrou lancé.
- **Faire** : attendre la nuit (ou `break`) ; essayer de verrouiller ; laisser un ami rapporter un objet chez lui jusqu'à l'aube ; une autre nuit, tenir (ou `dawn`) ; quitter et revenir.
- **Observer** : le verrou s'arrête et se refuse chez toi seul ; volé, « ROBBED BEFORE DAWN! » à l'aube ; tenu, NIGHT SURVIVOR sur ta tête, encore là au retour.
- **Problème si** : un verrou acheté ou un bouclier saute, le verrou reste cassé après l'aube, un débutant ou un absent est choisi, le titre disparaît au retour.
- **Durée** : 10 min à trois (deux nuits), 3 min seul avec la commande.
