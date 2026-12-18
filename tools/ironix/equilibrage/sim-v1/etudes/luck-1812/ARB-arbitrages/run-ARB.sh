#!/usr/bin/env bash
# Étude Luck 18/12, arbitrages finaux (cumuls à rendement décroissant, mutations serveur renforcées, rayons déjà remplis).
# Assemble le harnais et les briques exactes de la partie A, la tête de S.luau (jusqu'à « profils ») puis ARB.luau, avec
# les VRAIS modules de src/. Écrit les CSV ARB-*.csv dans docs/claude/notes/luck-1812/ et les tableaux sur la sortie.
# Aucune valeur de jeu modifiée.   bash run-ARB.sh [racine du dépôt]
set -u
ME="$(cd "$(dirname "$0")" && pwd)"
ROOT="${1:-$(cd "$ME/../../../../../../.." && pwd)}"
SRC="$ROOT/src"
A="$ME/../A-reference"
S="$ME/../S-synthese"
OUTDIR="$ROOT/docs/claude/notes/luck-1812"
LUAU="$HOME/.rokit/bin/luau.exe"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
OUT="$TMP/run.luau"
{
	echo 'SOURCES = {}'
	for path in shared/Config/*.luau shared/ItemWeight.luau shared/ZoneBoxOdds.luau shared/OpenLuck.luau shared/ItemOdds.luau shared/Format.luau shared/BoxZoneTag.luau shared/ChanceDetails.luau shared/ZoneBoxEverywhere.luau shared/LuckRecal.luau shared/Lockpick.luau; do
		for file in $(cd "$SRC" && ls $path 2>/dev/null); do
			printf 'SOURCES["%s"] = [==========[\n' "$file"; tr -d '\r' < "$SRC/$file"; printf '\n]==========]\n'
		done
	done
	tr -d '\r' < "$A/harnais.luau"
	tr -d '\r' < "$A/ref.luau" | sed -n '1,/ 4\. sorties$/p'
	tr -d '\r' < "$S/S.luau" | sed -n '1,/^-\{10,\} profils$/p'
	tr -d '\r' < "$ME/ARB.luau"
} > "$OUT"
"$LUAU" "$(cygpath -w "$OUT")" > "$TMP/out.txt" 2> "$TMP/err.txt"
status=$?
cat "$TMP/err.txt"
rm -f "$TMP"/csv-*
awk -F'|' -v dir="$TMP" '/^CSV\|/ { f = dir "/csv-" $2; sub(/^CSV\|[^|]*\|/, ""); print > f; next } { print }' "$TMP/out.txt"
for f in "$TMP"/csv-*; do
	[ -f "$f" ] || continue
	name="${f##*/csv-}"
	cp "$f" "$OUTDIR/$name"
	echo "écrit : docs/claude/notes/luck-1812/$name ($(wc -l < "$f") lignes)"
done
exit $status
