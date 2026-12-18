#!/usr/bin/env bash
# Étude Luck 18/12, Luck ADDITIVE (Cantin, 18/12 soir) : PROD / P3 multiplicatif / P3 additif proposé.
# Assemble le harnais et les briques exactes de la partie A, la tête de S.luau (jusqu'à « profils ») puis le script donné
# (ADD.luau par défaut), avec les VRAIS modules de src/. Écrit les CSV ADD-*.csv dans docs/claude/notes/luck-1812/.
# Aucune valeur de jeu modifiée.   bash run-ADD.sh [racine du dépôt] [script]
set -u
ME="$(cd "$(dirname "$0")" && pwd)"
ROOT="${1:-$(cd "$ME/../../../../../../.." && pwd)}"
SCRIPT="${2:-ADD.luau}"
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
	tr -d '\r' < "$ME/$SCRIPT"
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
