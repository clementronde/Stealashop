#!/usr/bin/env bash
# Étude Luck 18/12, partie C (rayons et meilleur colis). Charge les VRAIS modules de src/ (Config/*, ItemWeight, OpenLuck,
# Items, Formulas…) dans un faux arbre (montage du banc chancesvraies), plus les fonctions de tirage extraites de
# StoreHeistService pour le contrôle par 100 000 tirages. Ne modifie rien dans src/ : les variantes de ShelfStepUp sont
# des copies en mémoire du texte de Config/ShelfOpen.
#   bash run-C.sh [racine du dépôt] [dossier de sortie des CSV]
set -u
ME="$(cd "$(dirname "$0")" && pwd)"
ROOT="${1:-$(cd "$ME/../../../../../.." && pwd)}"
OUTDIR="${2:-$ROOT/docs/claude/notes/luck-1812}"
SRC="$ROOT/src"
LUAU="$HOME/.rokit/bin/luau.exe"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
OUT="$TMP/run.luau"
{
	echo 'SOURCES = {}'
	for path in shared/Config/*.luau shared/ItemWeight.luau shared/OpenLuck.luau server/Services/StoreHeistService.luau; do
		for file in $(cd "$SRC" && ls $path 2>/dev/null); do
			printf 'SOURCES["%s"] = [==========[\n' "$file"; tr -d '\r' < "$SRC/$file"; printf '\n]==========]\n'
		done
	done
	tr -d '\r' < "$ME/C.luau"
} > "$OUT"
"$LUAU" "$(cygpath -w "$OUT")" > "$TMP/out.txt" 2>&1 || { tail -30 "$TMP/out.txt"; exit 1; }
mkdir -p "$OUTDIR"
# Lignes « @fichier.csv;… » : CSV ; le reste : texte.
awk -v dir="$OUTDIR" -F'@' '/^@/ { split($2, a, "\\|"); f = dir "/" a[1]; sub(/^[^|]*\|/, "", $2); print $2 > f; next } { print }' "$TMP/out.txt"
