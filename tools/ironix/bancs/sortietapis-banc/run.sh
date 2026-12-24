#!/usr/bin/env bash
# Banc sortietapis (Cantin, 24/12 : « quand on saute ou quand on bouge, ça va nous faire sortir complètement du tapis » ;
# Features.TreadmillMoveExit). Vrais TrainingController (client), TrainingService et AntiCheatService (serveur), Shared/TrainingZone,
# Config/Training, dans deux mondes reliés par un réseau à latence réglable (roblox.luau, scene.luau) ; le tapis, sa zone et ce
# qui l'entoure aux tailles relevées dans la place DEV.
#   allume   chaque entrée, chaque côté, obstacles, latence, demandes en double, tuto, tailles (allume.luau) ;
#   coupe    TreadmillMoveExit coupé : seul un saut fait descendre, sur place (L-608), et la règle d'avant L-608 (coupe.luau).
# mutants.sh : un mutant par règle, sur une copie : le banc doit rougir.
#   bash run.sh [racine] [passes…]   VERBOSE=1 ; allume:135 : ces parties d'allume.luau seulement ; MUTANTS=1 : les mutants ;
#   BASE=<commit> : coupé, chaque image comparée à celle du même parcours joué avec les fichiers de ce commit.
set -u
H="$(cd "$(dirname "$0")" && pwd)"
ROOT="${1:-/c/StealAShop}"; ROOT="${ROOT%/src}"; shift || true
PASSES="${*:-allume:1 allume:2 allume:3 allume:456789 coupe}"
LUAU="${LUAU:-$HOME/.rokit/bin/luau.exe}"
NAME="banc sortietapis"; [ "${MUTANTS:-}" = 1 ] && NAME="$NAME, mutants" && PASSES=""
rate() { echo "$NAME : $1 : 0 vérification(s), 1 échec(s)"; exit 1; }
grep -q "TreadmillMoveExit = " "$ROOT/src/shared/Config/Features.luau" 2>/dev/null || rate "arbre sans TreadmillMoveExit"
T="$(mktemp -d)"; trap 'rm -rf "${T:?}"' EXIT
FICHIERS="shared/Config/Features.luau shared/Config/DeepFreeze.luau shared/Config/Training.luau shared/Config/Balance.luau shared/Config/AntiCheat.luau shared/TrainingZone.luau shared/FullStick.luau server/Services/TrainingService.luau server/Services/AntiCheatService.luau client/Controllers/TrainingController.luau client/Controllers/TutorialV4Controller.luau"
sources() { # <src> <table>
	echo "$2 = {}"
	for f in $FICHIERS; do printf '%s["%s"] = [==========[\n' "$2" "$f"; tr -d '\r' < "$1/$f"; printf '\n]==========]\n'; done
}
jouer() { # <src> <passe> <sortie> <parties d'allume.luau> [mutant]
	{
		printf -- '--!nocheck\nVERBOSE = %s\nSECTIONS = %s\nMUTANT = %s\n' "$([ "${VERBOSE:-}" = 1 ] && echo true || echo false)" "$([ -n "$4" ] && echo "\"$4\"" || echo nil)" "${5:-false}"
		sources "$1" SOURCES
		if [ -n "${BASE:-}" ] && [ "$2" = coupe ]; then
			mkdir -p "$T/base"; git -C "$ROOT" archive "$BASE" src | tar -x -C "$T/base"; sources "$T/base/src" SOURCES_BASE
		fi
		tr -d '\r' < "$H/roblox.luau"; tr -d '\r' < "$H/scene.luau"; tr -d '\r' < "$H/$2.luau"
		echo 'print(`{checks} vérification(s), {fails} échec(s)`)'
	} > "$3.luau"
	"$LUAU" "$(cygpath -w "$3.luau")" > "$3" 2>&1
}
total=0; failed=0
for p in $PASSES; do # quatre à la fois au plus, comme les mutants
	( f="$T/p-${p/:/-}"; parties=""; case "$p" in *:*) parties="${p#*:}" ;; esac; jouer "$ROOT/src" "${p%%:*}" "$f.out" "$parties"; rm -f "$f.out.luau" ) &
	[ "$(jobs -rp | wc -l)" -ge 4 ] && wait -n
done
wait
for p in $PASSES; do
	f="$T/p-${p/:/-}.out"
	line=$(grep -oE "^[0-9]+ vérification\(s\), [0-9]+ échec\(s\)" "$f" | tail -1)
	if [ -z "$line" ]; then grep "^ÉCHEC" "$f" | head -30; tail -15 "$f" | cut -c1-400 | sed "s/^/[$p] /"; echo "[$p] arrêté avant la fin"; failed=$((failed + 1)); continue; fi
	if [ "${VERBOSE:-}" = 1 ]; then cat "$f"; else grep -E "^ÉCHEC|^INFO" "$f" | head -80; fi
	echo "  $p : $line"
	total=$((total + ${line%% *})); line="${line#*, }"; failed=$((failed + ${line%% *}))
done
C=client/Controllers/TrainingController.luau
S=server/Services/TrainingService.luau
Z=shared/TrainingZone.luau
K=shared/Config/Training.luau
n=0
mutant() { # <règle cassée> <passe> <parties> <fichier> <perl>
	n=$((n + 1)); local d="$T/m$n"
	{
		cp -r "$ROOT/src" "$d"; perl -0777 -pi -e "$5" "$d/$4"
		if cmp -s "$ROOT/src/$4" "$d/$4"; then echo "ÉCHEC mutant sans effet : $1" > "$d.res"; exit; fi
		jouer "$d" "$2" "$d.out" "$3" true
		if grep -q "^ÉCHEC" "$d.out" && grep -qE "^[0-9]+ vérification" "$d.out"; then echo "  mutant rouge : $1: $(grep -m1 '^ÉCHEC' "$d.out" | cut -c10-200)"; else echo "ÉCHEC mutant resté vert ou arrêté : $1 : $(tail -2 "$d.out" | cut -c1-300)"; fi > "$d.res"
		rm -rf "$d" "$d.out.luau"
	} &
	[ "$(jobs -rp | wc -l)" -ge 4 ] && wait -n
}
if [ "${MUTANTS:-}" = 1 ]; then
	mutant "bouger ne fait plus descendre" allume 5 $C 's/or \(moving and \(moveReleased/or (false and (moveReleased/'
	mutant "sauter ne fait plus descendre" allume 2 $C 's/jumpedAt > mountedAt \+ jumpSettle\(\)\r?\n\t\t\tor/false or/'
	mutant "descendu sur place, sans pas de côté" allume 2 $C 's/\tif spot then/\tif false then/'
	mutant "posé encore dans la zone" allume 5 $K 's/Margin = 1,/Margin = -1,/'
	mutant "le cercle oublié" allume 3 $Z 's/if left > 0 then/if false then/'
	mutant "le côté poussé ne compte pas" allume 1 $C 's/if isMoving\(humanoid\) then humanoid\.MoveDirection else point/if false then humanoid.MoveDirection else point/'
	mutant "à travers un mur" allume 3 $C 's/and workspace:Blockcast\(.*?\) == nil/and true/s'
	mutant "dans un meuble" allume 3 $C 's/#workspace:GetPartBoundsInBox\(body, BODY_SIZE, overlap\) == 0/true/'
	mutant "sur l autre tapis" allume 3 $C 's/TrainingZone\.overZone\(other\.zone, spot\)/false/'
	mutant "dans la boutique d un autre" allume 3 $C 's/if bounds and bounds:IsA/if false and bounds:IsA/'
	mutant "debout sur un présentoir" allume 3 $C 's/FLOOR_UP = 0\.1/FLOOR_UP = 1.5/'
	mutant "au fond d un trou" allume 3 $C 's/FLOOR_DOWN = 4/FLOOR_DOWN = 40/'
	mutant "dans l eau" allume 3 $C 's/floor\.Material ~= Enum\.Material\.Water/true/'
	mutant "téléporté d un coup" allume 1 $K 's/Time = 0\.25,/Time = 0.001,/'
	mutant "repris en poussant toujours" allume 3 $C 's/if push and m\.model\.Parent ~= nil then/if false then/'
	mutant "le serveur le reprend sans son client" allume 3 $S 's/if block\.left and position ~= nil/if false and position ~= nil/'
	mutant "jamais repris au retour" allume 6 $S 's/if block and block\.left then/if false then/'
	mutant "redescendu aussitôt monté en marchant" allume 4 $K 's/HeldTime = 1,/HeldTime = 0,/'
	mutant "joystick jamais lâché ignoré" allume 4 $K 's/HeldTime = 1,/HeldTime = 999,/'
	mutant "ramené par le serveur en retard" allume 4 $S 's/if not TrainingZone\.moveExit\(\) or \(root/if true or (root/'
	mutant "descente du tuto sur place" allume 7 $C 's/stepAside\(current\) -- descente demandée/local _ = 0 -- descente demandée/'
	mutant "Stop le déplace aussi" allume 8 $C 's/if leaves ~= seenLeaves then/if true then/'
	mutant "TrainLeave ignoré par le serveur" allume 7 $S 's/\t\t\tstop\(player, "a bougé"\)\r?\n\t\tend/\t\tend/'
	mutant "déplacé par le jeu, il revient au tapis" allume 9 $C 's/SLIDE_LOST = 15/SLIDE_LOST = 1e9/'
	mutant "allumé quoi qu il arrive" coupe "" $Z 's/On, "TreadmillMoveExit"\)\r?\n\treturn ok and on == true/On, "TreadmillMoveExit")\n\treturn true/'
	wait
	cat "$T"/m*.res
	total=$((total + n)); failed=$((failed + $(cat "$T"/m*.res | grep -c "^ÉCHEC")))
fi
echo "$NAME : $total vérification(s), $failed échec(s)"
exit $((failed > 0 || total == 0))
