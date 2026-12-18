#!/usr/bin/env bash
# Étude Luck 18/12, partie A (référence). Charge les VRAIS modules du jeu hors Studio (même montage que les bancs
# chancesvraies / odds2 / luckrecal : faux arbre de modules, fonctions du serveur extraites de StoreHeistService) et
# écrit les CSV de docs/claude/notes/luck-1812/ (préfixe A-). Aucune valeur de jeu modifiée.
#   bash run.sh [racine du dépôt] [script.luau]
set -u
ME="$(cd "$(dirname "$0")" && pwd)"
ROOT="${1:-$(cd "$ME/../../../../../../.." && pwd)}"
SCRIPT="${2:-$ME/ref.luau}"
SRC="$ROOT/src"
OUTDIR="$ROOT/docs/claude/notes/luck-1812"
LUAU="$HOME/.rokit/bin/luau.exe"
mkdir -p "$OUTDIR"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
OUT="$TMP/run.luau"
{
	echo 'SOURCES = {}'
	for path in shared/Config/*.luau shared/ItemWeight.luau shared/ZoneBoxOdds.luau shared/OpenLuck.luau shared/ItemOdds.luau shared/Format.luau shared/BoxZoneTag.luau shared/ChanceDetails.luau shared/ZoneBoxEverywhere.luau shared/LuckRecal.luau shared/Lockpick.luau server/Services/StoreHeistService.luau; do
		for file in $(cd "$SRC" && ls $path 2>/dev/null); do
			printf 'SOURCES["%s"] = [==========[\n' "$file"; tr -d '\r' < "$SRC/$file"; printf '\n]==========]\n'
		done
	done
	tr -d '\r' < "$ME/harnais.luau"
	tr -d '\r' < "$SCRIPT"
} > "$OUT"
"$LUAU" "$(cygpath -w "$OUT")" > "$TMP/out.txt" 2> "$TMP/err.txt"
status=$?
cat "$TMP/err.txt"
# Lignes « CSV|fichier|contenu » : rangées dans leurs fichiers ; le reste : sortie lisible.
rm -f "$TMP"/csv-*
awk -F'|' -v dir="$TMP" '/^CSV\|/ { f = dir "/csv-" $2; sub(/^CSV\|[^|]*\|/, ""); print > f; next } { print }' "$TMP/out.txt"
for f in "$TMP"/csv-*; do
	[ -f "$f" ] || continue
	name="${f##*/csv-}"
	cp "$f" "$OUTDIR/$name"
	echo "écrit : docs/claude/notes/luck-1812/$name ($(wc -l < "$f") lignes)"
done
exit $status
