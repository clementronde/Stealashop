#!/usr/bin/env bash
# Mutant du banc luckrecal : dans une copie temporaire de src, LuckRecal.DrawLuck rend la chance finale (recalage retiré) ;
# le banc doit ROUGIR. Sort 0 si le banc rougit bien, 1 sinon.
#   bash mutant.sh [racine du dépôt]
set -u
ME="$(cd "$(dirname "$0")" && pwd)"
ROOT="${1:-/c/StealAShop}"; ROOT="${ROOT%/src}"
T="$(mktemp -d)"
trap 'rm -rf "${T:?}"' EXIT
mkdir -p "$T/repo"
cp -r "$ROOT/src" "$T/repo/src"
F="$T/repo/src/shared/LuckRecal.luau"
grep -q "return base \* math.min(final, top) / top" "$F" || { echo "mutant luckrecal : ligne à muter introuvable"; exit 1; }
sed -i 's|return base \* math.min(final, top) / top|return final|' "$F"
out=$(bash "$ME/run.sh" "$T/repo" 2>&1); code=$?
printf '%s\n' "$out" | tail -12
if [ "$code" -ne 0 ] && printf '%s' "$out" | grep -q "ÉCHEC"; then echo "mutant luckrecal : ROUGE comme attendu"; exit 0; fi
echo "mutant luckrecal : le banc est resté vert (mutant non détecté)"; exit 1
