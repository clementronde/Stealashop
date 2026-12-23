#!/usr/bin/env bash
# Banc centreui (L-1025, Clément 23/12) : tout ce qui grossit à l'écran part de son centre, jamais d'un coin. Vrais Motion, Appear,
# HudController, UiFeelController, SecuredBanner, GainController, et placeBanner de TheftAlertController, sur les places relevées
# dans le DEV : à chaque image, milieu de l'élément = milieu de sa place de repos ; à la fin, AnchorPoint et Position de Clément.
#   bash run.sh [racine du dépôt] [mutants]    « mutants » : chacun posé sur une copie de src doit rougir. VERBOSE=1 : lignes ok
set -u
ME="$(cd "$(dirname "$0")" && pwd)"
if [ -z "${NOTES:-}" ]; then
	BASEDIR="${LOCALAPPDATA:-$HOME/AppData/Local}"
	command -v cygpath >/dev/null 2>&1 && BASEDIR="$(cygpath -u "$BASEDIR")"
	NOTES=""
	for d in "$BASEDIR"/Claude-Data/*/side-session-notes/local_8069c51a-7fa2-4234-b865-b99cadfc62e3; do
		[ -d "$d" ] && { NOTES="$d"; break; }
	done
fi
ROOT="${1:-$(git -C "$ME" rev-parse --show-toplevel)}"; ROOT="${ROOT%/src}"
LUAU="$HOME/.rokit/bin/luau.exe"
LABEL="banc centreui (tout grossit depuis le centre)"
B60="$NOTES/a62-banc/autres-bancs/a60-banc"; A75="$NOTES/a85-banc/autres-bancs/a75-banc"
if [ ! -f "$B60/stubs.luau" ]; then echo "$LABEL : faux Roblox introuvable ($NOTES) : 0 vérification(s), 1 échec(s)"; exit 1; fi
TMP="$(mktemp -d)"; trap 'rm -rf "${TMP:?}"' EXIT
CLIENT="shared client/Controllers/UI client/Controllers/Escape client/Controllers/HudController.luau client/Controllers/GainController.luau client/Controllers/UiFeelController.luau client/Controllers/NotifyController.luau"
sources() { # <src>
	(cd "$1" && find $CLIENT -name '*.luau' | sort) | awk -v root="$1" '{ f = $0; p = root "/" f; rs = RS; RS = "^$"; c = ""; getline c < p; close(p); RS = rs; gsub(/\r/, "", c); printf "SOURCES[\"%s\"] = [==========[\n%s\n]==========]\n", f, c }'
}
programme() { # <src>
	cat "$B60/stubs.luau" "$B60/ext-motion.luau" "$B60/ext-a60.luau" "$A75/ext-a75.luau"; tr -d '\r' < "$ME/pre.luau"
	sources "$1"
	printf 'SOURCES["fake/PlaceBanner.luau"] = [==========[\nlocal api = { police = true }\nlocal localPlayer = { GetAttribute = function() return nil end } -- L-1030 : aucune rangée d événements\nlocal Motion = require(script.Parent.UI.Motion)\nlocal POLICE_STACK_ATTRIBUTE = "Stack"\nlocal function v4On() return true end\nlocal script = { Parent = { FindFirstChild = function() return "hud" end } }\nlocal function require() return { IsPoliceTimerShown = function() return api.police end } end\n'
	tr -d '\r' < "$1/client/Controllers/TheftAlertController.luau" | awk '/^local bannerBase: / { on = 1 } on { gsub(/target: View/, "target: any"); print } on && /^end$/ { exit }'
	printf 'api.run = placeBanner\nreturn api\n]==========]\n'
	# L-1025, suite : GainController.iconPop, seul, sur une ligne avec ou sans Content.
	printf 'SOURCES["fake/IconPop.luau"] = [==========[\nlocal api = {}\nlocal Motion = require(script.Parent.UI.Motion)\nlocal Find = require(game:GetService("ReplicatedStorage").Shared.Contract.Find)\nlocal BILL = { IconPop = { Name = "CashIcon", From = 1.25 } }\nlocal BILL_ICON_INFO = TweenInfo.new(0.15)\nlocal function hudRefs() return { row = Motion.Inner(api.row) } end\n'
	tr -d '\r' < "$1/client/Controllers/GainController.luau" | awk '/^local function iconPop\(/ { on = 1 } on { print } on && /^end$/ { exit }'
	printf 'api.run = iconPop\nreturn api\n]==========]\n'
	cat "$B60/setup.luau" "$B60/setup-a60.luau" "$A75/setup-a75.luau"; tr -d '\r' < "$ME/tests.luau"
}
joue() { # <src> : sortie complète
	programme "$1" > "$TMP/run.luau"; timeout 300 "$LUAU" "$(cygpath -w "$TMP/run.luau")" 2>&1
}
if [ "${2:-}" = mutants ]; then
	n=0; bad=0
	for nom in $(perl "$ME/mutant.pl" liste_des_noms -); do
		n=$((n + 1)); rm -rf "$TMP/src"; cp -r "$ROOT/src" "$TMP/src"
		if ! perl "$ME/mutant.pl" "$nom" "$TMP/src"; then echo "  ÉCHEC mutant $nom : pas posé"; bad=$((bad + 1)); continue; fi
		out="$(joue "$TMP/src")"
		if printf '%s' "$out" | grep -qE "[0-9]+ vérification\(s\), [1-9][0-9]* échec"; then echo "  ok mutant $nom : $(printf '%s\n' "$out" | grep -m1 'ÉCHEC' | sed 's/ *ÉCHEC */rouge : /')"; else
			echo "  ÉCHEC mutant $nom : vert ou arrêté"; bad=$((bad + 1)); fi
	done
	echo "$LABEL, mutants : $n vérification(s), $bad échec(s)"; exit $((bad > 0))
fi
out="$(joue "$ROOT/src")"
line=$(printf '%s\n' "$out" | grep -E "^[0-9]+ vérification\(s\), [0-9]+ échec\(s\)$" | tail -1)
if [ -z "$line" ]; then printf '%s\n' "$out" | tail -25; echo "$LABEL : arrêté avant la fin (erreur ci-dessus)"; exit 1; fi
if [ "${VERBOSE:-}" = 1 ]; then printf '%s\n' "$out"; else printf '%s\n' "$out" | grep -E "ÉCHEC|ERREUR" || true; fi
# 23/12 : interrupteur UiCenterScale (Motion.centerAllowed, vrai code) : allumé, coupé, module absent ; et centerScale le lit en premier.
{
	echo 'local V, ABSENT = true, false; local ReplicatedStorage = { Shared = {} }; setmetatable(ReplicatedStorage.Shared, { __index = function() if ABSENT then error("absent") end; return "LF" end }); local function require() return { On = function(n) assert(n == "UiCenterScale"); return V end } end'
	tr -d '\r' < "$ROOT/src/client/Controllers/UI/Motion.luau" | sed -n '/^local function centerAllowed()/,/^end/p'
	echo 'local a = centerAllowed(); V = false; local b = centerAllowed(); ABSENT = true; print(a, b, centerAllowed())'
} > "$TMP/porte.luau"
n=${line%% *}; k=$(printf '%s' "$line" | sed -E 's/.*, ([0-9]+) échec.*/\1/')
[ "$("$LUAU" "$(cygpath -w "$TMP/porte.luau")" 2>&1 | tr -d '\r' | tr '\t' ' ')" = "true false true" ] || { echo "  ÉCHEC UiCenterScale : allumé, coupé, module absent"; k=$((k + 1)); }
tr -d '\r' < "$ROOT/src/client/Controllers/UI/Motion.luau" | grep -A1 '^local function centerScale(' | grep -q 'if not centerAllowed() then' || { echo "  ÉCHEC centerScale ne commence pas par l'interrupteur"; k=$((k + 1)); }
line="$((n + 2)) vérification(s), $k échec(s)"
echo "$LABEL : $line"
[ "$(printf '%s' "$line" | sed -E 's/.*, ([0-9]+) échec.*/\1/')" = 0 ]
