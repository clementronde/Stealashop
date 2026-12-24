#!/usr/bin/env bash
# Banc hudappareil (L-1005, Cantin 22/12 ; Features.HudPerDevice / …Dev, HidePlayerList / …Dev) : places du HUD par appareil.
# Vrais UI/HudDevice, HudController, HotbarController et Shared, sur une copie de l'arbre du HUD de Clément (arbre.luau, relevé
# de la place DEV du 22/12), où tourne le vrai script de pose (tools/clement/hud_v2_pose_2026-12-22.luau). La mise en page du
# banc est d'abord comparée aux mesures de Studio. Le rendu réel (polices, contours) reste à voir en jeu.
#   1. mise en page = Studio ; 2. sans la pose ou coupé = comme avant ; 3. aucun recouvrement aux cinq tailles, valeurs de la
#   note, marges télé (L-980) ; 4. la pose sans le code recouvre ; 5. clavier branché ou retiré ; 6. liste des joueurs ; 7. barre de zone v8.
#   24/12 : la pose jouée deux fois, compteurs à 31 px puis à 5 px du bas (la dernière validée), CashRow.Content posé ou non ;
#   à 5 px, « +$/s » à droite des bonus et DROP au-dessus ; « +$/s » grossit depuis son centre (vrai Motion, L-1025).
#   bash run.sh [racine du dépôt]      VERBOSE=1 : tout ; DETAIL=1 : rectangles ; MUTANTS=1 (ou un nom) : chaque mutant doit être rouge
set -u
H="$(cd "$(dirname "$0")" && pwd)"
ROOT="${1:-/c/StealAShop}"; ROOT="${ROOT%/src}"; SRC="$ROOT/src"
LUAU="${LUAU:-$HOME/.rokit/bin/luau.exe}"
LABEL="banc hudappareil (places du HUD par appareil)"
TMP="$(mktemp -d)"; trap 'rm -rf "$TMP"' EXIT
C=client/Controllers
POSE="$ROOT/tools/clement/hud_v2_pose_2026-12-22.luau"
bloc() { printf '%s = [==========[\n' "$1"; tr -d '\r' < "$2"; printf '\n]==========]\n'; }
jouer() { # <src> <nom>
	{
		printf -- '--!nocheck\nVERBOSE = %s\nDETAIL = %s\nSOURCES = {}\n' "$([ "${VERBOSE:-}" = 1 ] && echo true || echo false)" "$([ "${DETAIL:-}" = 1 ] && echo true || echo false)"
		bloc POSE "$POSE"
		tr -d '\r' < "$H/arbre.luau"
		(cd "$1" && { find shared -name '*.luau'; echo $C/HudController.luau; echo $C/HotbarController.luau; echo $C/TreadmillGoalController.luau; echo $C/UI/HudDevice.luau; echo $C/UI/Motion.luau; echo $C/TvPositionController.luau; } | sort) | while read -r f; do
			[ -f "$1/$f" ] && bloc "SOURCES[\"$f\"]" "$1/$f"
		done
		tr -d '\r' < "$H/tests.luau"
	} > "$TMP/$2.luau"
	"$LUAU" "$(cygpath -w "$TMP/$2.luau")" > "$TMP/$2.out" 2>&1
}
jouer "$SRC" vrai
line=$(grep -oE "[0-9]+ vérification\(s\), [0-9]+ échec\(s\)$" "$TMP/vrai.out" | tail -1)
if [ -z "$line" ]; then
	tail -25 "$TMP/vrai.out"
	echo "$LABEL : arrêté avant la fin (erreur ci-dessus) : 0 vérification(s), 1 échec(s)"
	exit 1
fi
if [ "${VERBOSE:-}" = 1 ]; then cat "$TMP/vrai.out"; else grep -E "ÉCHEC|^  " "$TMP/vrai.out"; fi
total=${line%% *}; failed="${line#*, }"; failed=${failed%% *}
if [ -n "${MUTANTS:-}" ]; then
	mutant() { # <nom> <fichier> <perl>
		[ "$MUTANTS" = 1 ] || [ "$MUTANTS" = "$1" ] || return 0
		local d="$TMP/src-$1"; mkdir -p "$d"; cp -r "$SRC/shared" "$d/"; mkdir -p "$d/$C/UI"
		cp "$SRC/$C/HudController.luau" "$SRC/$C/HotbarController.luau" "$SRC/$C/TreadmillGoalController.luau" "$SRC/$C/TvPositionController.luau" "$d/$C/"; cp "$SRC/$C/UI/HudDevice.luau" "$SRC/$C/UI/Motion.luau" "$d/$C/UI/"
		perl -0pi -e "$3" "$d/$2"
		total=$((total + 1))
		if cmp -s "$SRC/$2" "$d/$2"; then echo "mutant $1 : ÉCHEC, rien changé"; failed=$((failed + 1)); return; fi
		jouer "$d" "$1"
		if grep -q "ÉCHEC" "$TMP/$1.out"; then echo "mutant $1 : rouge ($(grep -c ÉCHEC "$TMP/$1.out")) ; $(grep -m1 ÉCHEC "$TMP/$1.out" | cut -c1-170)"
		else echo "mutant $1 : ÉCHEC, reste vert ou arrêté"; tail -3 "$TMP/$1.out"; failed=$((failed + 1)); fi
		rm -rf "$d"
	}
	U=$C/UI/HudDevice.luau
	mutant 1-compteurs $U 's/placeForTouch\(counters\)//'
	mutant 1-drop $U 's/placeForTouch\(drop\)//'
	mutant 2-revenu $U 's/\t\tplaceIncome\(guiObject[^\n]*//'
	mutant 5px-ancienne-place $U 's/< PER\.LowCounters/< -1/'
	mutant 5px-revenu $U 's/if low then PER\.IncomeLow\[kind\] else nil/nil/'
	mutant 5px-drop $U 's/raiseDrop\(hud, drop, counters[^\n]*//'
	mutant 5px-drop-toujours $U 's/if fromTop\(gui, drop\.Position\.Y\) > fromTop\(gui, y\) then/if true then/'
	mutant 5px-31-aussi shared/Config/Hud.luau 's/LowCounters = 20/LowCounters = 40/'
	mutant 5px-taille shared/Config/Hud.luau 's/Phone = UDim2\.fromScale\(0\.2, 0\.482\)/Phone = UDim2.fromScale(0.2, 1)/'
	mutant 5px-tablette shared/Config/Hud.luau 's/Tablet = UDim\.new\(0\.2438, 6\)/Tablet = UDim.new(0.0141, 102)/'
	mutant 5px-dans-la-liste $U 's/\tincome\.Parent = slot\r?\n/\tincome.Parent = slot; local l = Instance.new("UIListLayout"); l.FillDirection, l.Padding, l.HorizontalAlignment, l.VerticalAlignment = "Horizontal", UDim.new(), Enum.HorizontalAlignment.Left, Enum.VerticalAlignment.Top; l.Parent = slot\n/'
	mutant 5px-ecran-detruit $U 's/if income\.Parent == slot then[^\n]*/if true then/'
	mutant 5px-reste-la $U 's/\t\tslot:Destroy\(\)//'
	mutant 3-cases $U 's/shrinkHotbar\(bar\)\s*\n/\n/'
	mutant 3-copies $U 's/for _, cell in bar:GetChildren\(\) do/for _, cell in { bar:FindFirstChild("Template") :: any } do/'
	mutant 4-nuit $U 's/\t\t\tshrinkNight\(night\)//'
	mutant 4-lune $U 's/moon\.Position = beside\(\)//'
	mutant 7-un-essai $U 's/task\.wait\(RETRY\)/break/'
	mutant 7-coupe $U 's/if not LiveFeatures\.On\("HidePlayerList"\) then/if false then/'
	mutant console $U 's/insideTv\(hud, night\)//'
	mutant sans-pose $U 's/return counters ~= nil and [^\n]*/return counters ~= nil/'
	mutant sans-interrupteur $U 's/if LiveFeatures\.On\("HudPerDevice"\) then guiObject/if true then guiObject/'
	mutant ecran-pas-dessine $U 's/watch\(gui, "AbsoluteSize"\)//'
	mutant 7-barre-trop-large $C/TreadmillGoalController.luau 's/PC_SCALE_V8 = 1\.57/PC_SCALE_V8 = 2.6/'
	V=$C/TvPositionController.luau
	mutant 9-partout $V 's/if HudDevice\.TvMargin\(\)\.Y <= 0 then/if false then/'
	mutant 9-deux-regles $V 's/if owned and owned\[object\.Name\] then/if false then/'
	mutant 9-deux-fois $V 's/object:SetAttribute\(ATTRIBUTE, nil\)//'
	mutant 9-mal-forme $V 's/typeof\(tv\) ~= "UDim2" or //'
	mutant 9-ecran-neuf $V 's/playerGui\.DescendantAdded:Connect\(function\(object: Instance\)\s*TvPositionController\.Place\(object\)/playerGui.DescendantAdded:Connect(function()/'
	mutant ancienne-place $C/HudController.luau 's/ and not \(HudDevice and HudDevice\.Ready\(\)\)//'
fi
echo "$LABEL : $total vérification(s), $failed échec(s)"
[ "$failed" = 0 ]
