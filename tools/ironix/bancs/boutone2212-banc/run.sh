#!/usr/bin/env bash
# Banc boutone2212 (Clément et Cantin 22/12 : « que le bouton E soit dynamique comme les PV des magasins » ;
# Features.PromptDynamic). Vrais PromptDynamicController, PromptDynamic/Look et shared/ sur le faux Roblox du banc a300 (lu en
# place dans les notes des bancs), complété ici : ProximityPrompt, ProximityPromptService, TextBounds, px.
#   on : allumé ; coupe : fichiers tels quels, hors DEV (la PROD). Attentes en littéraux. Mutants sur une copie de src.
#   bash run.sh [racine du dépôt] [scénarios…]   VERBOSE=1 : lignes ok
set -u
H="$(cd "$(dirname "$0")" && pwd)"
ROOT="${1:-$(git rev-parse --show-toplevel)}"; ROOT="${ROOT%/src}"; shift || true
NOTES="${NOTES_BANCS:-/c/Users/ironi/AppData/Local/Claude-Data/claude_pzs8sxrjxfjjc/side-session-notes/local_8069c51a-7fa2-4234-b865-b99cadfc62e3}"
LUAU="$HOME/.rokit/bin/luau.exe"
STUBS="$NOTES/a300-banc/stubs.luau"
LABEL="banc boutone2212 (invites E dynamiques)"
[ -f "$STUBS" ] || { echo "$LABEL : fichier absent $STUBS : 0 vérification(s), 1 échec(s)"; exit 1; }
TMP="$(mktemp -d)"; trap 'rm -rf "${TMP:?}"' EXIT
total_checks=0; total_fails=0
sources() { # <src>
	(cd "$1" && find shared client/Controllers/PromptDynamic client/Controllers/PromptDynamicController.luau -name '*.luau' | sort) | awk -v root="$1" '{ f = $0; p = root "/" f; rs = RS; RS = "^$"; c = ""; getline c < p; close(p); RS = rs; gsub(/\r/, "", c); printf "SOURCES[\"%s\"] = [==========[\n%s\n]==========]\n", f, c }'
}
play() { # <src> <mode> : pose c, f, stopped, out
	{
		echo "MODE = \"$2\""
		tr -d '\r' < "$STUBS" | awk -v ext="$H/ext.luau" '
			/^local EVENTS = \{/ { while ((getline line < ext) > 0) print line; print; print "\tInputBegan = true, InputEnded = true, PromptButtonHoldBegan = true, PromptButtonHoldEnded = true, Triggered = true, TriggerEnded = true, Changed = true,"; next }
			/^local function makeRunService/ { print "PPS = { PromptShown = newSignal(), PromptHidden = newSignal(), PromptButtonHoldBegan = newSignal(), PromptButtonHoldEnded = newSignal(), PromptTriggered = newSignal() }" }
			/^\t\tHeartbeat = HEARTBEAT,/ { print "\t\tRenderStepped = HEARTBEAT," }
			/^\t\tGuiService = GuiServiceStub,/ { print "\t\tProximityPromptService = PPS,\n\t\tUserInputService = UIS," }
			{ print }'
		sources "$1"
		tr -d '\r' < "$H/bouton.luau"
	} > "$TMP/run.luau"
	out=$(timeout 200 "$LUAU" "$(cygpath -w "$TMP/run.luau")" 2>&1)
	line=$(printf '%s\n' "$out" | grep -E "^[0-9]+ vérification\(s\), [0-9]+ échec\(s\)$" | tail -1)
	if [ -z "$line" ]; then printf '%s\n' "$out" | tail -20; echo "  $2 : arrêté avant la fin"; c=0; f=1; stopped=1; return; fi
	stopped=0; c=${line%% *}; f=$(printf '%s' "$line" | sed -E 's/.*, ([0-9]+) échec.*/\1/')
}
mutant() { # <nom> <fichier> <expression sed>
	rm -rf "$TMP/m"; mkdir -p "$TMP/m"; cp -r "$ROOT/src" "$TMP/m/src"
	sed -i "$3" "$TMP/m/src/$2"
	total_checks=$((total_checks + 1))
	if cmp -s <(tr -d '\r' < "$TMP/m/src/$2") <(tr -d '\r' < "$ROOT/src/$2"); then echo "  $1 : ÉCHEC, ligne introuvable"; total_fails=$((total_fails + 1)); return; fi
	play "$TMP/m/src" on
	if [ "$stopped" = 0 ] && [ "$f" -gt 0 ]; then echo "  $1 : rouge comme attendu ($f raté(s) sur $c)"; else echo "  $1 : ÉCHEC, vert ou arrêté"; total_fails=$((total_fails + 1)); fi
}
CTRL=client/Controllers/PromptDynamicController.luau
for name in ${*:-on coupe mutantportee mutantmin mutantanneau mutantappui mutantstyle mutantpoint mutantentree mutantbloque mutantsursaut mutantzone mutantlargeur}; do
	case "$name" in
	mutantportee) mutant "$name" $CTRL 's/distance \* OnGlass\.DistFar \/ math\.max(range, 1e-3)/distance/' ;;
	mutantmin) mutant "$name" $CTRL 's/math\.max(group\.Scale, Settings\.MinHeightPx \/ view\.BaseHeight)/group.Scale/' ;;
	mutantanneau) mutant "$name" $CTRL 's/if touch then nil else tutorialRing(inset)/nil/' ;;
	mutantappui) mutant "$name" $CTRL 's/^\t\tentry\.Prompt:InputHoldEnd()/\t\tlocal _ = nil/' ;;
	mutantstyle) mutant "$name" $CTRL 's/Workspace\.DescendantAdded:Connect(adopt)/local _ = nil/' ;;
	mutantpoint) mutant "$name" $CTRL 's/target = BigItemPrompt\.ClosestPoint(root, cf, size)/local _ = size/' ;;
	# Gestes (L-996, 23/12)
	mutantentree) mutant "$name" $CTRL 's/^\t\tScale = Gestures\.Enter\.From,/\t\tScale = 1,/; s/GestureFrom = Gestures\.Enter\.From,/GestureFrom = 1,/' ;;
	mutantbloque) mutant "$name" $CTRL '/^local function close(/,/^end/s/^\tunpress(entry)/\tlocal _ = nil/' ;;
	mutantsursaut) mutant "$name" $CTRL 's/if entry\.Gesture == Gestures\.Press then/if true then/' ;;
	mutantzone) mutant "$name" client/Controllers/PromptDynamic/Look.luau 's/^\t\thit\.Parent = gui/\t\thit.Parent = stage/' ;;
	mutantlargeur) mutant "$name" client/Controllers/PromptDynamic/Look.luau 's/view\.Zoom\.Scale = 1 --/local _ = 1 --/' ;;
	*)
		play "$ROOT/src" "$name"
		if [ "${VERBOSE:-}" = 1 ]; then printf '%s\n' "$out"; else printf '%s\n' "$out" | grep -E "ÉCHEC|ERREUR" || true; fi
		echo "  $name : $c contrôles, $f raté(s)"
		total_checks=$((total_checks + c)); total_fails=$((total_fails + f)) ;;
	esac
done
echo "$LABEL : $total_checks vérification(s), $total_fails échec(s)"
exit $((total_fails > 0))
