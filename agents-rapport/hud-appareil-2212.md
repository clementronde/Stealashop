# HUD par appareil (lot `hud-appareil-2212`, L-1005, 22/12)

**Statut : points 1, 2, 3, 4 et 7 codés, vérifiés auto. Points 5 et 6 : bloc prêt, non posé (`TreadmillGoalController` est à un autre agent).** Base 0510a801. Aucun Play, rien écrit dans Studio, rien poussé.

## Ce que le joueur verra

**Dès la fusion, avant la pose de Clément** : une seule chose, la liste des joueurs de Roblox n'est plus en haut à droite (point 7). Le reste du HUD ne bouge pas d'un pixel.

**Après la pose** (le code la reconnaît à l'attribut `PhonePosition` de `UI_HUD.BottomLeft`, absent aujourd'hui) :

| Appareil | Changement dû au code |
| --- | --- |
| Téléphone (petit côté sous 500 px) | force, vitesse et argent à droite du joystick ; « +$/s » sur la ligne de la vitesse ; DROP au-dessus de la barre ; cases de 44 px, 2 px entre elles ; « Night in » en 120 × 24, texte de 13 px, lune de 12 px à sa gauche |
| Tablette | force, vitesse, argent, « +$/s », DROP et « Night in » à leur place tactile ; tailles inchangées |
| PC | rien de plus que la pose |
| Console | « Night in » et la barre rentrent dans les marges télé de L-980 (96 px sur les côtés, 54 px en haut et en bas) ; DROP monte avec la barre |

Clavier branché ou retiré, fenêtre redimensionnée : les valeurs de Clément reviennent, puis celles du nouvel appareil.

## Preuves

- **Banc neuf `hudappareil`** : vrais `UI/HudDevice`, `HudController`, `HotbarController`, sur une copie de l'arbre du HUD relevée dans le DEV, où tourne le **vrai script de pose** de Clément. 186 vérifications, 0 échec.
  1. La mise en page du banc retombe sur les mesures de Studio (1,6 px près), donc ses rectangles sont fiables.
  2. Sans la pose, ou `HudPerDevice` coupé : positions, tailles et textes identiques au code d'avant, aux cinq tailles.
  3. Avec la pose, à 667 × 375, 844 × 390, 1180 × 820, 1920 × 1080 et console : aucun recouvrement de plus de 1 px, offre ×2 Speed, pub, quatre bonus et DROP affichés ensemble.
  4. Sans ce code, la pose recouvre bien au téléphone : le banc voit le défaut.
- **Mutants** : 14, tous rouges, au moins un par point (1 : compteurs, DROP ; 2 ; 3 : cases, copies ; 4 : texte, lune ; 7 : un seul essai, interrupteur ignoré), plus console, « sans la pose », « sans l'interrupteur », écran pas encore dessiné et ancienne place de « Night in ». Ce dernier restait vert au premier passage : j'ai ajouté le cas qui le fait rougir et rejoué ce mutant seul, avec tout le banc ; les 13 autres datent du passage complet juste avant.
- **Typecheck A/B** : 28 / 1 des deux côtés, aucune différence, « require inconnus : 0 ».
- **Bancs voisins** (12, ceux qui lisent ces fichiers) : 9 verts (telephone, alertclic, a205, a190, reseau2112, hud2212, hud1612, protocole1612, l898). 3 rouges, a59, a230 et a312, avec **exactement les mêmes lignes d'échec sur la base 0510a801** : aucun nouvel échec.

**Liste des joueurs** : rien dans `src` ne s'en sert (ni `leaderstats`, ni touche Tab, ni invitation, ni signalement). Si Roblox refuse au démarrage, nouvel essai chaque seconde pendant une minute, puis un avertissement dans les logs. Inviter et signaler passent par le menu Échap de Roblox, que cet appel ne touche pas ; **à constater une fois sur le DEV, console comprise**, le banc ne peut pas le montrer.

**Non vérifié** : le rendu réel (polices, contours, encoche d'un vrai téléphone). Les bords non sûrs du 844 × 390 et la place du joystick et du saut sont ceux de l'image validée, pas une mesure sur appareil.

## À savoir avant de fusionner

1. **`TouchEnabled` au lieu de `PreferredInput`, écart voulu à `.claude/rules/interfaces.md`.** Les colonnes du HUD et la barre suivent déjà cette règle. J'ai mesuré l'autre choix : un téléphone relié à une manette prendrait la disposition PC, et la pub recouvrirait les boutons du haut, la lune les cases.
   **Limite restante** : `TreadmillAdController` suit, lui, `PreferredInput`. Téléphone + manette : la carte de pub se met donc à sa place de PC. De même, un clavier branché sur un téléphone donne la disposition PC et ces recouvrements. C'est rare et déjà le cas aujourd'hui ; je n'y ai pas touché.
2. **Tablette** : avec un argent très large (« $999.9B »), le chiffre touche la première case de 1,4 px. Le banc l'admet, borné à 1,5 px, et le nomme.
3. **Trois valeurs lues sur l'image validée, absentes de la note**, à confirmer par Clément : « Night in » aligné à droite, 3 px entre la lune et le texte, bandeau de 13,5 px de haut.
4. Le « +$X/s » qui s'envole à un gain vise encore la case de « +$/s », un peu sous le texte remonté.
5. La marge de -100 px sur `F2R_RailPC` n'existe que dans la copie de Clément : rien à faire dans le code.
6. **Un fichier hors de la liste du brief** : `src/client/Controllers/UI/HudDevice.luau`, neuf. `TopSlot.luau` n'est pas modifié (voir point 6).

## À poser par le chef

**Lanceur** (`run-all-bancs.finale.sh`, fin de `BANCS=(`) :
```
"hudappareil:$REPO/tools/ironix/bancs/hudappareil-banc/run.sh:$REPO"
```

**Points 5 et 6, dans `src/client/Controllers/TreadmillGoalController.luau`.** Essayé sur une copie de `src` : typecheck 28 / 1 sans différence, `hud2212` 190 vérifications, 0 échec. Ce banc ne charge pas `HudDevice` : il prouve que rien ne change sans la pose, **pas** les tailles et la place après la pose. Sans la pose, le panneau garde sa taille et sa place d'aujourd'hui.

Point 6, ligne 94 : le panneau se cache déjà quand l'alerte de vol ou d'intrus est affichée ; il ne manque que WANTED.
```lua
local TOP_SCREENS = { "UI_Wanted", "UI_Poll", "UI_Poll_F2R", "UI_AnnounceChat", "UI_AnnounceChat_Code" }
```
Point 5, à la place de `local HUD_REST = …` (ligne 312) :
```lua
-- L-1005 point 5 (note du 22/12) : une fois la pose de Clément faite, taille par appareil et place dans la barre de Roblox.
local DEVICE_SCALE = { Phone = 1, Tablet = 1.2, Pc = 1.27, Console = 1.27 }
local function device(): string?
	local api = helper(script.Parent:FindFirstChild("UI"), "HudDevice")
	return if api and api.Ready() == true then api.Kind() else nil
end

local function hudTop(): number
	local kind = device()
	if kind == nil or kind == "Console" then
		return HUD_TOP -- 4 px, la valeur de la note sur console
	end
	return game:GetService("GuiService"):GetInsetArea(Enum.ScreenInsets.None).Min.Y + 8
end
```
- `hudAway` : `return UDim2.new(0.5, 0, 0, math.min(hudTop(), 0) - (frame.Size.Y.Offset * hudScale(frame) + HUD_TOP + 8))`
- `fitHud`, début : `local kind = device()`, puis `local k: number? = if kind then DEVICE_SCALE[kind] else nil`, puis `if k == nil and fixOn() and frame.Size.X.Offset > 0 then`
- `fitHud`, réduction hors du tapis : `if factor ~= 1 and kind == nil then`
- `showHud` : `slideHud(frame, UDim2.new(0.5, 0, 0, hudTop()), HUD_ENTER, Enum.EasingDirection.Out, nil)`

La note ne donne pas de taille pour la console : 1,27 comme sur PC est ma lecture. Le dessin du panneau change encore : revoir ces tailles quand Clément aura choisi.

## Réponse courte à écrire à Clément (L-1005), une fois le DEV publié

> Le code du HUD par appareil est dans le DEV [version]. Tu peux lancer `tools/clement/hud_v2_pose_2026-12-22.luau` : dès la pose, les places du téléphone, de la tablette et de la console s'appliquent toutes seules. Garde l'attribut `PhonePosition` sur `BottomLeft`, c'est lui qui les allume. La liste des joueurs de Roblox est déjà cachée.
> Dis-nous si ces trois valeurs, lues sur ton image, te vont : « Night in » aligné à droite, 3 px entre la lune et le texte, bandeau de 13,5 px de haut. Sur tablette, « $999.9B » touche la première case de 1,4 px.
> Le panneau de zone suivra quand tu auras choisi son dessin.
