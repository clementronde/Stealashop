#!/usr/bin/env bash
# Mutants du banc camion2312 : un défaut par règle, sur une copie de src ; chacun doit rendre le banc rouge. Un à la fois.
#   bash mutants.sh [racine du dépôt] [n° du mutant…]
set -u
H="$(cd "$(dirname "$0")" && pwd)"
ROOT="${1:-$(cd "$H/../../../.." && pwd)}"
shift || true
ONLY=" $* "
S=client/Controllers/Truck/Scene.luau P=client/Controllers/Truck/Shots.luau G=client/Controllers/Truck/Guide.luau C=client/Controllers/TruckSceneController.luau
K=client/Controllers/Truck/Cargo.luau F=server/Services/Truck/SceneSafe.luau T=server/Services/TruckEventService.luau V=shared/Config/TruckEvent.luau M=client/Controllers/TruckController.luau
# nom | fichier | texte exact | remplacement
MUTANTS=(
	"caméra pas rendue|$S|live.CameraType = if|live.CameraType = if true then Enum.CameraType.Scriptable elseif"
	"champ pas rendu|$S|	camera.FieldOfView = current.Fov|	camera.FieldOfView = 53"
	"HUD pas rendu|$S|HudMask.Pop(KEY)|HudMask.Refresh()"
	"marche pas rendue|$S|RunService:UnbindFromRenderStep(WALK_STEP)|local _ = 0"
	"sujet de la caméra effacé|$S|	camera:SetAttribute(FOV_BASE, nil)|	camera.CameraSubject = nil camera:SetAttribute(FOV_BASE, nil)"
	"filet retiré|$S|+ event.Cut.EndMargin, stop(\"Timeout\")|+ 60, stop(\"Timeout\")"
	"objet porté ignoré|$S|localPlayer:GetAttribute(\"Carrying\") ~= nil or|false or"
	"poursuite ignorée|$S|says(\"ChaseController\", \"IsChased\")|false"
	"caisse ignorée au départ|$S|localPlayer:GetAttribute(\"RevealProtected\") == true then|false then"
	"tuto ignoré|$S|type(step) == \"number\" and step > 0|false"
	"fenêtre ignorée|$S|and HudMask.IsShown(child :: ScreenGui) then|and false then"
	"chargement ignoré|$S|not LoadingGate.IsDone(localPlayer)|false"
	"autre caméra ignorée|$S|camera.CameraType ~= Enum.CameraType.Custom then|false then"
	"autre masque ignoré|$S|return if HudMask.IsActive() then|return if false then"
	"caméra volée ignorée|$S|elseif stolen(current) then|elseif false then"
	"capture dépossédée|$S|if catching() then|if false then"
	"toucher ignoré|$S|if kind == Enum.UserInputType.Touch then|if kind == Enum.UserInputType.Touch then if true then return false end"
	"manette ignorée|$S| and input.KeyCode ~= Enum.KeyCode.ButtonA then| then"
	"passée avant le délai|$S| and current.SkipFrom ~= nil and t >= current.SkipFrom|"
	"passée par une marche|$S|input.KeyCode ~= Enum.KeyCode.Space and|kind ~= Enum.UserInputType.Keyboard and"
	"passée par une série de coups|$S|return fresh and|return"
	"passée par le stick du téléphone|$S|if onStick(input.Position) then|if false then"
	"délai plus long|$V|SkipAfter = 0.5|SkipAfter = 0.9"
	"impact en dur|$S|Impact = TruckEvent.ArriveDriveTime + TruckEvent.ArriveSkidTime + TruckEvent.ArriveTipTime|Impact = 2.205"
	"camion jamais là|$S|and not arrived(current.Event.Tag, truck.Spawn.Position)|and false"
	"sens du repère ignoré|$P|return if spawnLook:Dot(street:Cross(UP)) >= 0 then 1 else -1|return 1"
	"course sans saut|$P|Direct = ahead and far <= CUT.Course|Direct = ahead"
	"demi-tour par le plus long|$P|local turn = between(facing, forward)|local turn = between(facing, forward) + 2 * math.pi"
	"courbe de la course|$P|return u * u * u * (u * (6 * u - 15) + 10)|return u * u * (3 - 2 * u)"
	"champ du 3e plan|$V|Fov = 56 }|Fov = 60 }"
	"secousse plus longue|$V|Decay = 0.11|Decay = 0.2"
	"portes trop tard|$V|DoorsOpenAfter = 0.25|DoorsOpenAfter = 0.7"
	"batte décalée|$V|{ 1.34, 1.66 }|{ 1.5, 1.8 }"
	"portes du vrai camion|$M|return { Ghost = arrival.Ghost,|return { Ghost = watch.Model,"
	"copie du camion pas rendue|$M|	holdArrival = on|	holdArrival = true"
	"caisses oubliées|$K|			for _, model in crates do
				model:Destroy()
			end|"
	"rue pas chargée acceptée|$C|os.clock() - from < streamTime and|true and"
	"sol pas vérifié|$C|Vector3.new(0, -60, 0)) ~= nil|Vector3.new(0, -60, 0)) ~= 0"
	"serveur pas prévenu|$C|Net.Client.TruckSceneDone:Fire()|local _ = 0"
	"interrupteur du repère ignoré|$C|if LiveFeatures.On(\"TruckGuide\") then|if true then"
	"repère jamais caché|$G|if distance < CUT.HideNear then|if false then"
	"flèche du mauvais côté|$G|if right >= 0 then 1 else -1|if right >= 0 then -1 else 1"
	"fumée oubliée|$G|	Smoke.Release(KEY)|"
	"voleur protégé|$F|or intruding(player)|"
	"porteur protégé|$F|or player:GetAttribute(\"Carrying\") ~= nil|"
	"protection sans fin|$F|now - state.Since >= SceneSafe.Length()|false"
	"protection gardée en marchant|$F|.Magnitude > cut.SafeMove|.Magnitude > 1e9"
	"protection redonnée par le remote|$F|TruckSceneDone:Connect(SceneSafe.Drop)|TruckSceneDone:Connect(function(p) safe[p] = { Since = os.clock() } p:SetAttribute(ATTRIBUTE, true) end)"
	"attributs oubliés|$T|	Link.Safe.Clear()
	for _, name in|	for _, name in"
	"posé sans annonce|$T|At = os.clock() + TruckEvent.Cutscene.AnnounceTime|At = os.clock()"
	"PV à chaque pas|$T|now - Link.HPAt >= TruckEvent.Cutscene.HPEvery|true"
	"coupé mais publié|$T|if not (Link.On(\"TruckCutscene\") or Link.On(\"TruckGuide\")) then|if false then"
	"nuit pendant l'annonce|$T|if not waiting.Forced and (|if false and ("
)
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
cp -r "$ROOT/src" "$TMP/base"
find "$TMP/base" -name '*.luau' -exec sed -i 's/\r$//' {} +
one() {
	local n="$1" name file from to rest
	rest="${MUTANTS[$n]}"
	name="${rest%%|*}"; rest="${rest#*|}"
	file="${rest%%|*}"; rest="${rest#*|}"
	from="${rest%%|*}"; to="${rest#*|}"
	rm -rf "$TMP/r"; mkdir -p "$TMP/r"; cp -r "$TMP/base" "$TMP/r/src"
	FROM="$from" TO="$to" perl -0777 -i -pe 'BEGIN { $f = $ENV{FROM}; $t = $ENV{TO}; } $n = () = /\Q$f\E/g; s/\Q$f\E/$t/ if $n; END { exit($n ? 0 : 3) }' "$TMP/r/src/$file" || { echo "INAPPLICABLE $n $name"; return; }
	if VITE=1 bash "$H/run.sh" "$TMP/r" > "$TMP/log" 2>&1; then echo "SURVIVANT $n $name"; else echo "rouge $n $name : $(grep -m1 -E 'ÉCHEC|ERREUR|rror|arrêté' "$TMP/log" | cut -c1-120)"; fi
}
for n in "${!MUTANTS[@]}"; do
	[ "$ONLY" = "  " ] || case "$ONLY" in *" $n "*) ;; *) continue ;; esac
	one "$n"
done | tee "$TMP/tout"
echo "mutants camion2312 : $(grep -c '^rouge' "$TMP/tout") rouge(s), $(grep -cv '^rouge' "$TMP/tout") survivant(s) ou inapplicable(s)"
! grep -qv '^rouge' "$TMP/tout"
