# Home run et police : ce qu'il faut pour brancher les deux scènes (L-982, 24/12)

Clément a validé les deux films le 24/12 à 14 h 30. Films : `home_run_roblox_2026-12-24.mp4` (deux vues) et `police_roblox_2026-12-24.mp4` ; quelques plans ont été corrigés depuis, à sa demande.
À lire par le code : `docs/claude/cutscenes/cutscenes_donnees.luau` (module de données : caméras, déplacements, cage, enseigne, traits, voile, visages, et une fonction `Read`). Les marques **V0** sont mes propositions : à toi de trancher.

## Quand, et qui voit quoi

| Scène | Quand | Qui la voit | Durée | Main rendue |
| --- | --- | --- | --- | --- |
| `HomeRunHitter` | L-982 : le propriétaire a verrouillé, il frappe à la batte le dernier intrus encore dans sa boutique | le frappeur | 8,52 s | 8,07 s |
| `HomeRunVictim` | le même coup, au même instant | la personne frappée | 10,53 s | 10,20 s |
| `Police` | un policier `NPC_Police` attrape un joueur, au moment où le code le renvoie déjà à sa base (`SendHome`) | le joueur attrapé | 7,65 s | 6,73 s |

- **Le frappeur** : il charge, frappe, la personne traverse la vitrine et disparaît dans le ciel ; il se retourne et attrape l'objet qui retombe.
- **La personne frappée** : le même coup, l'envol au-dessus de la rue, une enseigne percutée, l'espace, la chute, puis sa propre boutique.
- **La police** : attrapé, mis dans la cage, la cage arrive dans sa boutique, elle s'ouvre, il sort et rejoue.
- **Les autres joueurs (V0)** : ils voient le coup normal d'aujourd'hui. La scène est locale.
- **Le coup normal ne change pas** : ni l'arrêt au moment du coup, ni la réaction de la personne frappée (`Config/Bat`). Ces scènes ne servent qu'aux deux cas du tableau. Le vigile de nuit garde `Arrest` et `Arrested`.

## Le serveur (V0)
- Il décide, puis envoie la même heure de départ aux deux joueurs.
- Pendant la scène : personnages immobiles, impossibles à frapper ou à voler. L'objet rentre par le chemin d'aujourd'hui ; celui de la scène est une image.
- Il déplace la personne dans sa boutique sans coupure visible : home run, entre 5,62 et 7,93 s ; police, à 4,55 s.
- Il finit toujours seul, à la durée prévue, même si un client ne répond plus.

## Huit noms neufs à ajouter à `Contract/Animations`
**À faire en premier** : la pose dans le DEV refuse de démarrer tant que ces huit noms ne sont pas au contrat (le 24/12, posés avant, ils ont fait 8 lignes rouges au ContractChecker ; tout a été retiré).
Toutes : R15, `Loop = false`, `Priority = "Action"`, fin tenue 0,2 s. Les huit sont publiées ; la pose met les ID, le code n'en a pas besoin. `HomeRunHit` et `HomeRunFly`, proposés dans L-982, sont remplacés.

| Où | Nom | Début dans la scène | Marqueurs (secondes dans l'animation) |
| --- | --- | --- | --- |
| Player | `HomeRunHitter` | 0, dans les deux vues | Windup 1,100 · Swing 2,683 · Impact 2,850 · Release 3,317 · Glass 3,500 · Turn 5,817 · Step 6,117 et 6,383 · Look 6,583 · Grab 7,017 · Lift 7,417 · Control 8,067 |
| Player | `HomeRunThiefSeen` | 0, vue du frappeur | Step 0,017 · 0,217 · 0,417 · 0,617 · Brake 0,800 · Impact 2,850 · Release 3,317 · Glass 3,500 |
| Player | `HomeRunVictim` | 0 | les mêmes, puis Brush 4,517 · SignHit 4,833 |
| Player | `HomeRunSpace` | 5,617 | Space 1,100 · Fall 1,800 |
| Player | `HomeRunCrash` | 7,933 | Fall 0,050 · Land 0,333 · Legs 0,767 · Dazed 0,883 · GetUp 1,217 · Control 2,267 |
| Player | `PoliceCaught` | 0 | Step 0,067 · 0,383 · 0,683 · Grab 0,950 · Brake 1,167 · Limp 1,817 · CageDrop 2,783 · Windup 3,200 · Release 3,383 · Impact 3,617 · Clang 3,917 |
| NPC_Police | `PoliceCatchScene` | 0 | Grab 0,950 · Brake 1,167 · Windup 3,200 · Release 3,383 |
| Player | `PoliceHome` | 4,550 | ChainDown 0,083 · Land 0,567 · Open 0,950 · Control 2,183 |

- **`Catch` ne change pas** : le policier garde son animation et son marqueur `Impact` pour la capture normale. `PoliceCatchScene` ne se joue que sur la copie du policier, dans la scène.
- `Control` : le joueur reprend la main.
- L'arrêt de 0,46 s entre `Impact` et `Release` est **dans** l'animation et dans la caméra : ne pas en ajouter un.
- Le corps est une copie locale de l'avatar, racine ancrée. La racine suit `Roots` ; l'animation ne porte que le corps.

À coller avant `return Animations` (essayé hors de Studio sur le fichier de `main` du 24/12) :

```lua
-- L-982 : scènes « home run » et « police » (Clément, 24/12), jouées sur des copies locales pendant la cutscene.
for _, anim in {
	{ Name = "HomeRunHitter", Loop = false, Priority = "Action", Marker = "Impact" },
	{ Name = "HomeRunThiefSeen", Loop = false, Priority = "Action", Marker = "Impact" },
	{ Name = "HomeRunVictim", Loop = false, Priority = "Action", Marker = "Impact" },
	{ Name = "HomeRunSpace", Loop = false, Priority = "Action", Marker = "Space" },
	{ Name = "HomeRunCrash", Loop = false, Priority = "Action", Marker = "Land" },
	{ Name = "PoliceCaught", Loop = false, Priority = "Action", Marker = "Grab" },
	{ Name = "PoliceHome", Loop = false, Priority = "Action", Marker = "Land" },
} :: { Anim } do
	table.insert(Animations.Player, anim)
end
-- NPC_Police : celles des vigiles (Catch et son marqueur Impact ne changent pas), plus la capture de la scène.
Animations.Police = table.clone(Animations.Guard)
table.insert(Animations.Police, { Name = "PoliceCatchScene", Loop = false, Priority = "Action", Marker = "Grab" })
```

Et dans `ContractChecker`, aux deux endroits qui choisissent la liste (l. 1840 et 1876), avant le `else` : `elseif inst.Name == "NPC_Police" then Animations.Police`. Sans cette liste à part, si le nom allait dans `Animations.Guard`, tous les vigiles seraient signalés sans l'animation.

## Ce qui est dans l'interface, ce qui est dans le monde
- **Interface** : la carte et le badge WANTED (ceux du jeu, `WantedController`, rien à refaire) ; les traits de vitesse, aux temps `SpeedLines` ; le voile blanc `White` ; la vue de l'espace, un `ViewportFrame` plein écran devant l'image `Stars`. Le reste de l'interface est caché.
- **Traits** : 14 petits `Frame` (8 sur téléphone), penchés de 8°, blancs et quelques-uns bleu nuit, jamais sur un personnage. Ils s'arrêtent net avec le plan. **Aucun ruban ni traînée dans le monde** : Clément l'a refusé.
- **Monde, seulement chez ce joueur** : copies des personnages, batte `TOOL_Batte`, objet volé, éclats de la vitre, enseigne, cage, fumée, étincelle à 5,51 s.
- **Dans `ReplicatedStorage/Assets/Cutscenes`** (après la pose) : `FX_HomeRunPlanet`, `FX_HomeRunClouds`, `FX_HomeRunMiniMap` (déjà à l'échelle et à leur place dans la vue de l'espace), `FX_HomeRunSign` (`Post`, `Board`), `FX_CatchCage` (`Door`), `Images/Stars`, `FaceScared`, `FaceSad`. À cloner au début, à détruire à la fin.
- À cacher chez ce joueur pendant les plans dans une boutique : `PlotDoor/Window`. La caméra de la police traverse la porte. À cacher aussi pendant l'envol : `ENV_Hub_InviteNoob`, qui entre dans le champ.
- La vitre à casser au marqueur `Glass` est `Stage_1/Frame/Pane_FL`. Elle est en `CanQuery = false` : un rayon ne la voit pas.

## Comment ça s'arrête
Même principe que `Truck/Scene` : une seule sortie, qui rend tout (caméra, champ, interface, marche, copies, porte), appelée dans tous les cas.

| Cas | Ce qui se passe (V0) |
| --- | --- |
| Le joueur quitte | sa scène disparaît avec lui ; l'autre joueur finit la sienne avec les copies |
| Il meurt ou son personnage change | arrêt à cette image ; le serveur le remet dans sa boutique |
| La nuit tombe | arrêt et retour dans la boutique ; aucune scène ne démarre la nuit (jamais vue de nuit) |
| Une erreur, un modèle absent ou une autre scène qui prend la caméra | arrêt, puis le comportement d'aujourd'hui |
| Mode sans effets (`Settings.VfxReduced` ou `ReducedMotionEnabled`) | pas de scène : le coup ou l'arrestation d'aujourd'hui, puis la boutique |

## Téléphone
Le cadrage a été contrôlé hors de Studio à 844 × 390 ; rien n'a été joué sur un vrai téléphone. Si c'est lourd, réduire d'abord la petite map (420 pièces), puis la fumée. Mesuré sur le PC de Clément, sur une version proche : 5,1 ms de script par image au plus.

## À vérifier dans le DEV
1. **Les six boutiques** : tout est réglé sur la boutique 4. Les autres n'ont pas la même orientation ; à regarder une par une.
2. **La rue de la police** : Clément a décidé que l'arrestation se joue dans la zone où le joueur s'est fait attraper. `Data.PoliceSpot(zone)` donne une place dégagée pour chacune des 12 zones (X, Z, Yaw ; le sol par un rayon), et Mini Mart si la zone est inconnue, fermée ou pas chargée. Mesuré hors de Studio, à au moins 4 studs de tout, camion à l'arrêt compris ; à regarder une fois dans chaque zone ouverte. Ce qui bouge (vigiles, passants, joueurs, camion qui roule) n'est pas mesuré : le cacher chez ce joueur pendant la scène. Le repli (Z = 28) touche le camion quand il est garé à son repère de la zone 1 : prendre alors `PoliceSpots[1]`.
3. **Le chargement** : `StreamingEnabled` est allumé. Demander avant le départ la rue de l'envol, autour de (93, 0, -15), et la place de la police, dans la zone de la capture (`RequestStreamAroundAsync`).
4. **Les avatars très grands ou très petits** : la main gauche peut quitter le manche.
5. **Les sons** : aucun n'est choisi ; les marqueurs donnent les moments.

Tout derrière un interrupteur, éteint en PROD. Modèle de code complet, si utile : `StealAShop-Art/Marketing/Cutscenes_2026-12-23/_studio/v7e/code_complet.luau` et `_studio/police_v4/code_complet.luau`.
