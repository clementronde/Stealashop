#!/usr/bin/env bash
# Banc l467tapis (L-467 parties 3 et 4, Cantin 15/12) : pulsation de SpeedBoostButton sur le tapis (Features.TreadmillSpeedOffer /
# ...Dev) et « +1 DISPLAY » de UI_Displayed.Dock.Panel.MoreSlots (Features.DisplaySlotOffer / ...Dev, BuyItem("DisplaySlots")).
# Vrais HudMenuController, TreadmillTierButtonController, DisplayedController, vrais modules de src/shared, dans un faux arbre
# script/require (faux HUD, faux écran, faux Roblox).
# Usage : bash run.sh <racine du dépôt>   VERBOSE=1 : sortie complète
set -u
H="$(cd "$(dirname "$0")" && pwd)"
ROOT="${1:-/c/StealAShop}"; ROOT="${ROOT%/src}"; SRC="$ROOT/src"
LUAU="$HOME/.rokit/bin/luau.exe"
NAME="banc l467tapis"
OUT="$(mktemp -d)/l467tapis.luau"
{
	if [ "${VERBOSE:-}" = "1" ]; then echo "VERBOSE = true"; else echo "VERBOSE = false"; fi
	echo "SOURCES = {}"
	(cd "$SRC" && { find shared -name '*.luau'; echo client/Controllers/HudMenuController.luau; echo client/Controllers/TreadmillTierButtonController.luau; echo client/Controllers/DisplayedController.luau; } | sort) | while read -r f; do
		printf 'SOURCES["%s"] = [==========[\n' "$f"; tr -d '\r' < "$SRC/$f"; printf '\n]==========]\n'
	done
	tr -d '\r' < "$H/tests.luau"
} > "$OUT"
out=$("$LUAU" "$(cygpath -w "$OUT")" 2>&1)
if [ "${VERBOSE:-}" = "1" ]; then printf '%s\n' "$out"; else printf '%s\n' "$out" | grep -E "ÉCHEC|ERREUR|error|Error" || true; fi
line=$(printf '%s\n' "$out" | grep -E "^banc l467tapis : [0-9]+ vérification\(s\), [0-9]+ échec\(s\)$" | tail -1)
if [ -z "$line" ]; then printf '%s\n' "$out" | tail -25; echo "banc l467tapis : arrêté avant la fin : 0 vérification(s), 1 échec(s)"; exit 1; fi
echo "$line"
f=$(printf '%s' "$line" | sed -E 's/.*, ([0-9]+) échec.*/\1/')
exit $((f > 0))
