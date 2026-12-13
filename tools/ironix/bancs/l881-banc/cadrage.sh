#!/usr/bin/env bash
# Banc l881, partie cadrage et billboards (L-881 points 2 et 3) : Reveal/CrateFit et syncOdds de RevealController, hors
# Roblox (faux minimes dans tests-cadrage.luau).
#   bash cadrage.sh <racine du dépôt>
set -u
H="$(cd "$(dirname "$0")" && pwd)"
ROOT="${1:-/c/StealAShop}"; ROOT="${ROOT%/src}"; SRC="$ROOT/src"
TMP="$(mktemp -d)"; trap 'rm -rf "$TMP"' EXIT
OUT="$TMP/run.luau"
{
	if [ "${VERBOSE:-}" = "1" ]; then echo "VERBOSE = true"; else echo "VERBOSE = false"; fi
	echo "SOURCES = {}"
	for f in shared/Config/Features.luau client/Controllers/Reveal/CrateFit.luau client/Controllers/RevealController.luau; do
		printf 'SOURCES["%s"] = [==========[\n' "$f"
		[ -f "$SRC/$f" ] && tr -d '\r' < "$SRC/$f"
		printf '\n]==========]\n'
	done
	tr -d '\r' < "$H/tests-cadrage.luau"
} > "$OUT"
out=$("$HOME/.rokit/bin/luau.exe" "$(cygpath -w "$OUT")" 2>&1)
if [ "${VERBOSE:-}" = "1" ]; then printf '%s\n' "$out"; else printf '%s\n' "$out" | grep -E "ÉCHEC|ERREUR|error" | head -20; fi
line=$(printf '%s\n' "$out" | grep -E "^banc l881-cadrage : [0-9]+ vérification\(s\), [0-9]+ échec\(s\)$" | tail -1)
if [ -z "$line" ]; then printf '%s\n' "$out" | tail -15; echo "  cadrage : 0 vérification(s), 1 échec(s)"; exit 1; fi
c=$(printf '%s' "$line" | sed -E 's/.* : ([0-9]+) vérif.*/\1/'); f=$(printf '%s' "$line" | sed -E 's/.*, ([0-9]+) échec.*/\1/')
echo "  cadrage : $c vérification(s), $f échec(s)"
exit $((f > 0))
