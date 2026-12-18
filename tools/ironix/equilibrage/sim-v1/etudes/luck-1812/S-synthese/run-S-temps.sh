#!/usr/bin/env bash
# Étude Luck 18/12, synthèse : temps de progression (sim-v1) sous chaque modèle. Même assemblage que
# tools/ironix/equilibrage/sim-v1/sim.sh, plus Shared/LuckRecal et Shared/Lockpick ; rapport = S-temps.luau.
#   bash run-S-temps.sh [racine du dépôt]      GRAINES=101 par défaut
set -eu
ME="$(cd "$(dirname "$0")" && pwd)"
ROOT="${1:-$(cd "$ME/../../../../../../.." && pwd)}"
H="$ROOT/tools/ironix/equilibrage/sim-v1"
S="$ROOT/src/shared"
LUAU="$HOME/.rokit/bin/luau.exe"
OUTDIR="$ROOT/docs/claude/notes/luck-1812"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
OUT="$TMP/sim.luau"
emit() {
  awk -v key="$1" '{ sub(/\r$/, ""); lines = lines $0 "\n" } END { printf "SOURCES[\"%s\"] = [==========[\n%s]==========]\n", key, lines }' "$2"
}
{
  echo "--!nocheck"
  echo "SOURCES = {}"
  echo "OPTIONS = { Graines = ${GRAINES:-101} }"
  for f in "$S"/Config/*.luau; do emit "Config/$(basename "$f" .luau)" "$f"; done
  for m in ItemWeight OpenLuck EconomyProfile Format LuckRecal Lockpick; do emit "$m" "$S/$m.luau"; done
  for m in jeu joueur objectifs; do emit "Outil/$m" "$H/$m.luau"; done
  tr -d '\r' < "$ROOT/tools/ironix/commun/charge.luau"
  tr -d '\r' < "$ME/S-temps.luau"
} > "$OUT"
"$LUAU" "$(cygpath -w "$OUT")" > "$TMP/out.txt"
grep -v '^CSV|' "$TMP/out.txt" || true
grep '^CSV|S-temps.csv|' "$TMP/out.txt" | cut -d'|' -f3- > "$OUTDIR/S-temps.csv"
echo "écrit : docs/claude/notes/luck-1812/S-temps.csv"
