#!/usr/bin/env bash
# Banc tierbtn (11/12, Clément via Cantin : bouton du palier Speed suivant sous le panneau du tapis ;
# Features.TreadmillTierButton / TreadmillTierButtonDev). Vrais modules de src/shared et vrai
# Controllers/TreadmillTierButtonController dans un faux arbre script/require : palier proposé selon les passes possédés,
# rien hors du tapis, rien à ×64, rien tant que la possession n'est pas connue, interrupteur ou échelle coupés = rien ;
# API voisines présentes (RobuxShopController.TiersApi, UpgradeController.GetTreadmillBoard).
# Usage : bash run.sh <racine du dépôt>   VERBOSE=1 : sortie complète
set -u
H="$(cd "$(dirname "$0")" && pwd)"
ROOT="${1:-/c/StealAShop}"; ROOT="${ROOT%/src}"; SRC="$ROOT/src"
LUAU="$HOME/.rokit/bin/luau.exe"
NAME="banc tierbtn"
if [ ! -f "$SRC/client/Controllers/TreadmillTierButtonController.luau" ]; then
	echo "$NAME : SAUTÉ, pas de TreadmillTierButtonController dans $ROOT : 0 vérification(s), 0 échec(s)"
	exit 0
fi
OUT="$(mktemp -d)/tierbtn.luau"
{
	if [ "${VERBOSE:-}" = "1" ]; then echo "VERBOSE = true"; else echo "VERBOSE = false"; fi
	echo "SOURCES = {}"
	(cd "$SRC" && { find shared -name '*.luau'; echo client/Controllers/TreadmillTierButtonController.luau; echo client/Controllers/RobuxShopController.luau; echo client/Controllers/UpgradeController.luau; } | sort) | while read -r f; do
		printf 'SOURCES["%s"] = [==========[\n' "$f"; tr -d '\r' < "$SRC/$f"; printf '\n]==========]\n'
	done
	tr -d '\r' < "$H/tests.luau"
} > "$OUT"
out=$("$LUAU" "$(cygpath -w "$OUT")" 2>&1)
if [ "${VERBOSE:-}" = "1" ]; then printf '%s\n' "$out"; else printf '%s\n' "$out" | grep -E "ÉCHEC|ERREUR|error|Error" || true; fi
line=$(printf '%s\n' "$out" | grep -E "^banc tierbtn : [0-9]+ vérification\(s\), [0-9]+ échec\(s\)$" | tail -1)
if [ -z "$line" ]; then printf '%s\n' "$out" | tail -25; echo "banc tierbtn : arrêté avant la fin : 0 vérification(s), 1 échec(s)"; exit 1; fi
echo "$line"
f=$(printf '%s' "$line" | sed -E 's/.*, ([0-9]+) échec.*/\1/')
exit $((f > 0))
