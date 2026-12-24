#!/usr/bin/env bash
# Mutants du banc offrespeed2412 (L-977 point 7) : une règle cassée dans une copie de src, chacun doit rougir (liste : run.sh).
#   bash mutants.sh [racine du dépôt]
H="$(cd "$(dirname "$0")" && pwd)"
out=$(OS_MUTANTS=1 bash "$H/run.sh" "${1:-/c/StealAShop}" 2>&1)
printf '%s\n' "$out"
n=$(printf '%s\n' "$out" | grep -c "^mutant ")
bad=$(printf '%s\n' "$out" | grep "^mutant " | grep -vc ": ROUGE")
echo "banc offrespeed2412 (mutants) : $n vérification(s), $bad échec(s)"
exit $((bad > 0 || n == 0))
