#!/usr/bin/env bash
# Banc l873 (13/12, L-873 et L-892 point 3, Clément : « ×1,4 gardé, distances ramenées à la nouvelle longueur ») :
# Features.ShortCorridor / ShortCorridorDev (Balance.ShortCorridor ; Config/Zones, Chase, TruckEvent, Witness). Vrais modules
# de src/shared dans un faux arbre ; interrupteurs du fichier, puis texte du fichier changé dans le banc. Coupé : les valeurs
# d'avant ; allumé : les valeurs ramenées, cohérentes avec la map courte mesurée dans le DEV (13/12). Attendus écrits ici
# en dur (jamais recalculés avec la formule du jeu).
# Usage : bash run.sh <racine du dépôt>   VERBOSE=1 : sortie complète
set -u
H="$(cd "$(dirname "$0")" && pwd)"
ROOT="${1:-/c/StealAShop}"; ROOT="${ROOT%/src}"; SRC="$ROOT/src"
LUAU="$HOME/.rokit/bin/luau.exe"
OUT="$(mktemp -d)/l873.luau"
{
	if [ "${VERBOSE:-}" = "1" ]; then echo "VERBOSE = true"; else echo "VERBOSE = false"; fi
	echo "SOURCES = {}"
	(cd "$SRC" && find shared -name '*.luau' | sort) | while read -r f; do
		printf 'SOURCES["%s"] = [==========[\n' "$f"; tr -d '\r' < "$SRC/$f"; printf '\n]==========]\n'
	done
	tr -d '\r' < "$H/tests.luau"
} > "$OUT"
out=$("$LUAU" "$(cygpath -w "$OUT")" 2>&1)
if [ "${VERBOSE:-}" = "1" ]; then printf '%s\n' "$out"; else printf '%s\n' "$out" | grep -E "ÉCHEC|ERREUR|error|Error" || true; fi
line=$(printf '%s\n' "$out" | grep -E "^banc l873 : [0-9]+ vérification\(s\), [0-9]+ échec\(s\)$" | tail -1)
if [ -z "$line" ]; then printf '%s\n' "$out" | tail -25; echo "banc l873 : arrêté avant la fin : 0 vérification(s), 1 échec(s)"; exit 1; fi
echo "$line"
f=$(printf '%s' "$line" | sed -E 's/.*, ([0-9]+) échec.*/\1/')
exit $((f > 0))
