#!/usr/bin/env bash
# Luck additive (règle B, 18/12 nuit) : progression des joueurs payants, PROD contre ADD-B. Assemblage de
# S-synthese/run-S-temps.sh ; joueur.luau retouché EN MÉMOIRE (sed) : J.Colis reçoit s.t, et la partie continue après la
# zone 6 tant que o.Suite le demande (fin de l'arbre). Rien de src/ n'est modifié.
#   bash run-PROG.sh [racine du dépôt]      GRAINES=51 par défaut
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
tr -d '\r' < "$H/joueur.luau" \
  | sed 's/J\.Colis(zone, colis, p\.Chance)/J.Colis(zone, colis, p.Chance, s.t)/' \
  | sed 's/while s\.t < maxSeconds and out\.Z\[zoneCount\]\.PremierBraquage == nil do/while s.t < maxSeconds and (out.Z[zoneCount].PremierBraquage == nil or (o.Suite ~= nil and s.t < out.Z[zoneCount].PremierBraquage.T + (o.SuiteMax or 0) and o.Suite(out, s))) do/' > "$TMP/joueur.luau"
[ "$(grep -c 'p.Chance, s.t)' "$TMP/joueur.luau")" = 1 ] || { echo "retouche J.Colis non appliquée" >&2; exit 2; }
[ "$(grep -c 'o.Suite(out, s)' "$TMP/joueur.luau")" = 1 ] || { echo "retouche de la boucle non appliquée" >&2; exit 2; }
{
  echo "--!nocheck"
  echo "SOURCES = {}"
  echo "OPTIONS = { Graines = ${GRAINES:-51} }"
  for f in "$S"/Config/*.luau; do emit "Config/$(basename "$f" .luau)" "$f"; done
  for m in ItemWeight OpenLuck EconomyProfile Format LuckRecal Lockpick; do emit "$m" "$S/$m.luau"; done
  emit "Outil/jeu" "$H/jeu.luau"
  emit "Outil/joueur" "$TMP/joueur.luau"
  emit "Outil/objectifs" "$H/objectifs.luau"
  tr -d '\r' < "$ROOT/tools/ironix/commun/charge.luau"
  tr -d '\r' < "$ME/PROG.luau"
} > "$OUT"
"$LUAU" "$(cygpath -w "$OUT")" > "$TMP/out.txt"
grep -v '^CSV|' "$TMP/out.txt" || true
for name in PROGRESSION-PAYANTS.csv PROGRESSION-PAYANTS-arbre.csv; do
  grep "^CSV|$name|" "$TMP/out.txt" | cut -d'|' -f3- > "$OUTDIR/$name"
  echo "écrit : docs/claude/notes/luck-1812/$name"
done
