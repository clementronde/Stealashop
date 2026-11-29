#!/usr/bin/env bash
# Essai de la poursuite (29/11, critère de Cantin) : modèle hors Studio de la loi V3 du vigile de magasin de jour.
#   bash tools/ironix/poursuite/modele.sh                 zones 3, 1 et 6 ; CSV et résumé dans docs/claude/poursuite/
#   ZONES="3 5" bash tools/ironix/poursuite/modele.sh     d'autres zones
#   DEPART=40 bash tools/ironix/poursuite/modele.sh       écart au départ (studs ; défaut 30, voir modele.luau)
#   DUREE=25 bash tools/ironix/poursuite/modele.sh        durée de chaque course (s ; défaut 20)
#   RACINE=/chemin/du/depot bash tools/ironix/poursuite/modele.sh   un autre dépôt ou worktree
# Il ne modifie rien : il assemble les vraies sources (src/shared/Config/*, src/server/Services/Guard/ChaseLaw) avec le
# chargeur commun (tools/ironix/commun/charge.luau, faux `script` et `require`) et modele.luau en un fichier Luau
# temporaire, et l'exécute avec le luau de rokit (comme tableaux.sh et les bancs). Puis graphique.py dessine les SVG.
set -eu
H="$(cd "$(dirname "$0")" && pwd)"
ROOT="${RACINE:-$(cd "$H/../../.." && pwd)}"
LUAU="${LUAU:-$HOME/.rokit/bin/luau.exe}"
if [ ! -x "$LUAU" ]; then
  echo "luau introuvable ($LUAU) : installer rokit et luau, ou définir LUAU" >&2
  exit 2
fi
OUTDIR="${SORTIE:-$ROOT/docs/claude/poursuite}"
mkdir -p "$OUTDIR"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
OUT="$TMP/modele.luau"
S="$ROOT/src/shared"
BASE="$(git -C "$ROOT" rev-parse --short HEAD 2>/dev/null || echo "?")"
emit() { # emit <clé> <fichier> : SOURCES[clé] = contenu du fichier
  awk -v key="$1" '{ sub(/\r$/, ""); lines = lines $0 "\n" } END { printf "SOURCES[\"%s\"] = [==========[\n%s]==========]\n", key, lines }' "$2"
}
{
  echo "--!nocheck"
  echo "SOURCES = {}"
  echo "OPTIONS = { Zones = \"${ZONES:-3 1 6}\", Depart = ${DEPART:-30}, Duree = ${DUREE:-20}, Base = \"$BASE\" }"
  for f in "$S"/Config/*.luau; do
    emit "Config/$(basename "$f" .luau)" "$f"
  done
  emit "Guard/ChaseLaw" "$ROOT/src/server/Services/Guard/ChaseLaw.luau"
  tr -d '\r' < "$ROOT/tools/ironix/commun/charge.luau"
  tr -d '\r' < "$H/modele.luau"
} > "$OUT"
winpath() { if command -v cygpath >/dev/null 2>&1; then cygpath -w "$1"; else echo "$1"; fi; }
"$LUAU" "$(winpath "$OUT")" > "$TMP/sortie.txt"
grep -v '^RESUME;' "$TMP/sortie.txt" > "$OUTDIR/modele-courses.csv"
grep '^RESUME;' "$TMP/sortie.txt" | sed 's/^RESUME;//' > "$OUTDIR/modele-resume.txt"
cat "$OUTDIR/modele-resume.txt"
if command -v py >/dev/null 2>&1; then PY=py; elif command -v python3 >/dev/null 2>&1; then PY=python3; else PY=""; fi
if [ -n "$PY" ]; then
  "$PY" -I "$(winpath "$H/graphique.py")" "$(winpath "$OUTDIR/modele-courses.csv")" "$(winpath "$OUTDIR")"
else
  echo "Python absent : pas de graphique (le CSV est écrit)" >&2
fi
