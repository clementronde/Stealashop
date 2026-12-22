# `Pushed` (L-983), coup reçu en zone safe : texte pour la liaison (sans numéro)

**Validé par Clément le 22/12** (« validé, nice », `Studio_leger_fort_v1_son3.mp4`) : version légère, avec le son 3.
**Pas encore publié, pas encore posé. Aucun Play.** Les ID iront au registre après la publication.

**Règle de Clément** : en zone safe, pas de poussée. **Les pieds et la place ne bougent pas** ; seul le haut du corps encaisse. S'il marche ou court, il garde sa vitesse.

## 1. Retirer la poussée en zone safe (le couloir ne change pas)
`BatService.applyHit`, branche `if push then` (origin/main) : retirer ces deux lignes, garder l'attribut et le journal.
```lua
AntiCheatService.Allow(player, Bat.SafePush.Duration, "BatService (coup léger)") -- à retirer
knockback(target.root, direction, Bat.SafePush)                                  -- à retirer
```
- Ensuite inutiles : `Bat.SafePush` et le 3e argument de `knockback`.
- Défense de sa boutique : pas touchée (`Defend` et `Intruder` étourdissent déjà sans recul).
- Banc `pvp2112-banc` à adapter : il attend une `LinearVelocity` ; ses cas « refusé » testent `pushOf(bob) == nil` (ils passeraient à vide : tester `BatPush` inchangé) ; son mutant `etourdi` vise la ligne retirée.
- L-983 disait « une petite poussée » : Clément la refuse maintenant.

## 2. Animations (R15, `ReplicatedStorage/Assets/Animations/Player`)
| Nom | Quand | Os animés |
| --- | --- | --- |
| `Pushed` | coup venu de la **gauche** du joueur ; cas face à face | tête, buste, bras |
| `Pushed_Mirror` | coup venu de sa **droite** | tête, buste, bras |
| `Pushed_Hands` | comme `Pushed`, avec un outil ou un objet porté | tête, buste |
| `Pushed_Hands_Mirror` | comme `Pushed_Mirror`, avec un outil ou un objet porté | tête, buste |

Toutes : **0,40 s**, sans boucle, priorité `Action`, `UpperBodyOnly = true`, marqueur **`Hit`** à 0,033 s. Aucune clé sur les jambes. 4 noms à ajouter dans `Contract/Animations.luau`.
- 0,40 s et non 0,3 : le coup est lu en 0,23 s ; la fin sert au seul dépassement amorti.
- `_Hands` évite le mélange avec `ToolIdle_*`, `CarryIdle`, `CarryRun`.

Serveur, dans la branche `Push`, avant `SetAttribute(PUSH_ATTRIBUTE, …)` :
```lua
local from = hitterRoot.Position + hitterRoot.CFrame.RightVector * 2 - target.root.Position -- d'où arrive la batte
player:SetAttribute("BatPushSide", if from:Dot(target.root.CFrame.RightVector) > 0 then "Right" else "Left")
```
Client de la victime, quand son `BatPush` change (l'animation se réplique) :
```lua
local name = "Pushed"
	.. (if character:FindFirstChildOfClass("Tool") or isCarrying() then "_Hands" else "")
	.. (if player:GetAttribute("BatPushSide") == "Right" then "_Mirror" else "")
AnimationController.PlayPlayer(name, 0) -- fondu 0 : avec 0,1 s le coup sec disparaît
```
En rafale, `AnimPlayer.Play` remet déjà `TimePosition = 0` ; arrêter un autre des 4 noms s'il joue (fondu 0).

## 3. Arrêt sur image : 0,04 s, avec `AdjustSpeed` (client seulement)
On gèle les pistes **en cours**, puis on leur rend **leur vitesse d'avant**. Le joueur continue d'avancer : seules les animations s'arrêtent.
```lua
local frozen: { [AnimationTrack]: boolean } = {}
local function hitStop(animator: Animator, duration: number) -- durée = attribut Arret de FX_PlayerHit (0,04)
	for _, track in animator:GetPlayingAnimationTracks() do
		if not frozen[track] then -- en rafale, ne jamais mémoriser une vitesse 0
			frozen[track] = true
			local speed = track.Speed
			track:AdjustSpeed(0)
			task.delay(duration, function()
				frozen[track] = nil
				if track.IsPlaying then
					track:AdjustSpeed(speed)
				end
			end)
		end
	end
end
```
- **Frappeur** (son client) : au marqueur `Impact` de `SwingBat`, s'il voit un joueur de la zone safe à portée : `hitStop` sur lui-même, effet et son tout de suite.
- **Victime** (son client) : au changement de `BatPush` : lancer `Pushed`, puis `hitStop` sur elle-même, effet et son.
- **Les autres** : effet et son au changement de `BatPush` ; pas d'arrêt.
- `predictHit` est aujourd'hui derrière `BatServerRewind`, éteint : sans déclenchement chez le frappeur, l'effet arrive après le passage de la batte.
- Pas de secousse de caméra, pas d'écran blanc.

## 4. Effet `ReplicatedStorage/Assets/FX/FX_PlayerHit` (nouveau nom, sans script)
Boule de lumière blanche douce, 5 petits grains qui retombent, un soupçon de la fumée de la ventouse. Aucune forme à pointes.
Un `Model` avec `Root` (invisible, ancrée) ; attributs `Arret = 0.04`, `Duration = 0.4` ; chaque émetteur éteint porte `EmitCount`.
```lua
local head = victimCharacter.Head
local side = if victim:GetAttribute("BatPushSide") == "Right" then 1 else -1
local contact = head.CFrame * Vector3.new(side * (head.Size.X / 2 + 0.12), 0.1, 0) -- côté de la tête, jamais le visage
local fx = FX_PlayerHit:Clone()
fx:PivotTo(victimRoot.CFrame.Rotation + contact) -- les directions sont dans le repère de la victime
fx.Parent = workspace
local suffix = if side == 1 then "Droite" else "Gauche"
for _, name in { "Lumiere", "Grains_" .. suffix, "Fumee_" .. suffix } do
	for _, e in fx.Root[name]:GetChildren() do
		e:Emit(e:GetAttribute("EmitCount"))
	end
end
Debris:AddItem(fx, fx:GetAttribute("Duration"))
```
Dans le film, la hauteur suit le bout de la batte (`TOOL_Batte/Handle/HitPoint`), bornée entre -0,25 et +0,4 demi-hauteur de tête. Les 0,1 stud ci-dessus suffisent.

## 5. Son : `ReplicatedStorage/Assets/Sounds/Batte_Coup`
- Le son 3 choisi par Clément (Freesound 478150, bspiller5, CC0), recoupé à 0,40 s.
- Le jouer en 3D sur la victime, au même moment que l'effet. Aujourd'hui `SwingBat_Hit` ne part que sur `BatStun` : en zone safe il n'y aurait aucun son.
- `SwingBat_Hit` n'est pas touché ; le son du couloir est un autre lot.

## 6. Coût par coup
17 particules au plus (1 halo, 1 cœur, 5 grains, 10 bouffées), toutes mortes en 0,36 s ; aucune lumière, aucune ombre, aucune physique. Un clone de 13 instances, détruit à 0,4 s. Chargés une fois : 2 textures (128 et 64 px), 1 son de 10 Ko, 4 animations. Réseau : un attribut texte de plus par coup.

## 7. Publication et pose (côté Clément)
1. Clément : `pwsh -File "C:\Users\Charment\Documents\Stealashop\tools\clement\publier_pushed_2026-12-22.ps1" -Publier` (7 assets au nom du groupe ; les ID sont écrits dans le script de pose).
2. Exécutant Studio : `tools/clement/pushed_pose_2026-12-22.luau`, `DRY_RUN = true` puis `false`.
3. Brouillons, facultatif : `tools/clement/pushed_zone_safe_2026-12-22.luau` (`KeyframeSequence` dans `ServerStorage/RBX_ANIMSAVES/Rig_Player`).

## Test (sans numéro)
Zone safe, deux joueurs : frapper de face, de la gauche, de la droite, de dos, en marchant, en courant, batte en main, objet porté, à deux en même temps. Attendu : la tête part à l'opposé du coup, **les pieds ne bougent pas** et le joueur ne saute pas, arrêt bref, boule de lumière au côté de la tête, le bruit de coup, personne n'est étourdi. Défense de boutique et couloir : comme avant.
