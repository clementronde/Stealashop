#!/usr/bin/env bash
# Banc hudoffres (L-835, Clément 12/12 : l'offre ×N SPEED sous Display, sur le tapis seulement, plus de billboard ;
# Features.OffersUnderDisplay / OffersUnderDisplayDev). Vrais HudMenuController et TreadmillTierButtonController, vrais
# modules de src/shared, dans un faux arbre script/require (faux HUD, faux Roblox).
# Usage : bash run.sh <racine du dépôt>   VERBOSE=1 : sortie complète
set -u
H="$(cd "$(dirname "$0")" && pwd)"
ROOT="${1:-/c/StealAShop}"; ROOT="${ROOT%/src}"; SRC="$ROOT/src"
LUAU="$HOME/.rokit/bin/luau.exe"
NAME="banc hudoffres"
if ! grep -q "OffersUnderDisplay" "$SRC/shared/Config/Features.luau" 2>/dev/null; then
	echo "$NAME : SAUTÉ, pas de Features.OffersUnderDisplay dans $ROOT : 0 vérification(s), 0 échec(s)"
	exit 0
fi
OUT="$(mktemp -d)/hudoffres.luau"
{
	if [ "${VERBOSE:-}" = "1" ]; then echo "VERBOSE = true"; else echo "VERBOSE = false"; fi
	echo "SOURCES = {}"
	(cd "$SRC" && { find shared -name '*.luau'; echo client/Controllers/HudMenuController.luau; echo client/Controllers/TreadmillTierButtonController.luau; } | sort) | while read -r f; do
		printf 'SOURCES["%s"] = [==========[\n' "$f"; tr -d '\r' < "$SRC/$f"; printf '\n]==========]\n'
	done
	tr -d '\r' < "$H/tests.luau"
} > "$OUT"
out=$("$LUAU" "$(cygpath -w "$OUT")" 2>&1)
if [ "${VERBOSE:-}" = "1" ]; then printf '%s\n' "$out"; else printf '%s\n' "$out" | grep -E "ÉCHEC|ERREUR|error|Error" || true; fi
line=$(printf '%s\n' "$out" | grep -E "^banc hudoffres : [0-9]+ vérification\(s\), [0-9]+ échec\(s\)$" | tail -1)
if [ -z "$line" ]; then printf '%s\n' "$out" | tail -25; echo "banc hudoffres : arrêté avant la fin : 0 vérification(s), 1 échec(s)"; exit 1; fi
echo "$line"
f=$(printf '%s' "$line" | sed -E 's/.*, ([0-9]+) échec.*/\1/')
exit $((f > 0))
