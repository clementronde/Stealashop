#!/usr/bin/env bash
# Étude Luck 18/12, partie B (mutations). Charge les VRAIS modules (Config/*, ItemWeight, LuckRecal, Lockpick, OpenLuck,
# extraits de StoreHeistService : drawLuck, drawLuckV2, drawShelfContent) comme le banc chancesvraies, puis lance
# B-mutations.luau. Sorties CSV dans docs/claude/notes/luck-1812/.
#   bash B-mutations.sh [racine du dépôt]     N=100000 par défaut (tirages par cas)
set -u
ME="$(cd "$(dirname "$0")" && pwd)"
ROOT="${1:-$(cd "$ME/../../../../../.." && pwd)}"
SRC="$ROOT/src"
OUTDIR="$ROOT/docs/claude/notes/luck-1812"
LUAU="$HOME/.rokit/bin/luau.exe"
TMP="$(mktemp -d)"; trap 'rm -rf "$TMP"' EXIT
OUT="$TMP/run.luau"
{
	echo "N = ${N:-100000}"
	echo "OUTDIR = [[$(cygpath -m "$OUTDIR")]]"
	echo 'SOURCES = {}'
	for path in shared/Config/*.luau shared/ItemWeight.luau shared/LuckRecal.luau shared/Lockpick.luau shared/OpenLuck.luau server/Services/StoreHeistService.luau; do
		for file in $(cd "$SRC" && ls $path 2>/dev/null); do
			printf 'SOURCES["%s"] = [==========[\n' "$file"; tr -d '\r' < "$SRC/$file"; printf '\n]==========]\n'
		done
	done
	tr -d '\r' < "$ME/B-mutations.luau"
} > "$OUT"
"$LUAU" "$(cygpath -w "$OUT")" > "$TMP/out.txt" 2>&1
status=$?
grep -v '^CSV|' "$TMP/out.txt"
for name in $(grep '^CSV|' "$TMP/out.txt" | cut -d'|' -f2 | sort -u); do
	grep "^CSV|$name|" "$TMP/out.txt" | cut -d'|' -f3- > "$OUTDIR/$name.csv"
	echo "écrit : $OUTDIR/$name.csv"
done
exit $status
