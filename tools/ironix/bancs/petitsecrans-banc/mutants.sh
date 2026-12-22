#!/usr/bin/env bash
# Mutants du banc petitsecrans : chaque correctif défait, un par un, sur une copie de src ; « on » (ou « taille ») doit rougir.
#   bash mutants.sh [racine du dépôt]
set -u
H="$(cd "$(dirname "$0")" && pwd)"
ROOT="${1:-/c/StealAShop}"
T="$(mktemp -d)"
trap 'rm -rf "${T:?}"' EXIT
mkdir -p "$T/r/tools/ironix"
cp "$ROOT/tools/ironix/sortie-v1-candidate.changements.tsv" "$T/r/tools/ironix/" 2>/dev/null
C=client/Controllers
bad=0
mutant() { # $1 nom, $2 partie, $3 fichier, $4 texte exact, $5 remplacement
	rm -rf "$T/r/src"; cp -r "$ROOT/src" "$T/r/src"
	if ! A="$4" B="$5" perl -0pi -e 's/\r//g; $n = s/\Q$ENV{A}\E/$ENV{B}/; END { exit($n == 1 ? 0 : 1) }' "$T/r/src/$3"; then
		echo "$1 : mutation pas appliquée"; bad=$((bad + 1)); return
	fi
	local out; out=$(bash "$H/run.sh" "$T/r" "$2" 2>&1)
	local red; red=$(printf '%s\n' "$out" | grep -E "ÉCHEC" | head -1)
	if [ -n "$red" ]; then echo "$1 : attrapé, $red"; else echo "$1 : SURVIT"; printf '%s\n' "$out" | tail -3; bad=$((bad + 1)); fi
}
mutant "L-801 voile" ecrans $C/UpgradesListController.luau 'state == "Need" and not neverGrey()' 'state == "Need"'
mutant "L-930 canevas" index $C/IndexController.luau 'local height = math.ceil(layout.AbsoluteContentSize.Y)' 'local height = math.ceil(layout.AbsoluteContentSize.Y / 7 * 6)'
mutant "L-337 saut" ecrans $C/UI/CrateLoop.luau '(SPEC.RaysTurn * time / period) % 360' 'SPEC.RaysTurn * t / period'
mutant "L-337 deux écrivains" ecrans $C/UI/CrateLoop.luau 'raysFound = nil -- L-337' 'local _ = nil -- L-337'
mutant "L-456 taille" ecrans $C/BubbleController.luau 'gui.Size = UDim2.fromOffset(math.ceil(size * 1.5), math.ceil(size * 1.5)) -- L-456' 'gui.Size = UDim2.fromOffset(size, size) -- L-456'
mutant "L-456 dégradé" ecrans $C/BubbleController.luau 'if shine then shineGradient(button)' 'if shine then firstGradient(button)'
mutant "L-607 contour" ecrans $C/UpgradeController.luau 'if smallScreens() and floorStepPoint(plotModel, level) ~= nil then' 'if false then'
mutant "L-489 ombre" ecrans server/Services/ArmoredVanService.luau 'titleShadow.Text = string.format(V2CFG.ZoneText, zone)' 'titleShadow.Text = ""'
mutant "L-927 noms" ecrans $C/AdminController.luau 'local height = bottom - top' 'local height = size.Y.Scale'
mutant "L-350 clignotement" ecrans $C/WheelController.luau 'local WIN_BLINKS = 3' 'local WIN_BLINKS = 1'
mutant "L-350 fermeture" ecrans $C/WheelController.luau 'isOpen = false
	stopWinGlow()' 'isOpen = false'
mutant "L-898 vidé à la fermeture" alerte $C/TheftAlertController.luau 'if item3D and not (screen' 'if false and not (screen'
mutant "L-898 copie refaite" alerte $C/TheftAlertController.luau 'if current and current.viewport == viewport and current.itemId == itemId then' 'if false then'
mutant "L-898 icône" alerte $C/TheftAlertController.luau 'texture ~= nil and not in3D' 'texture ~= nil'
echo "mutants : $bad survivant(s) ou raté(s)"
exit $((bad > 0))
