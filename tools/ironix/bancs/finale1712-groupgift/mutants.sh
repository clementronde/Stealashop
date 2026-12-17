#!/usr/bin/env bash
# Preuve du rouge du banc finale1712-groupgift (défaut injecté dans une copie temporaire de src, jamais dans le dépôt).
#   bash mutants.sh [racine du dépôt]
set -u
H="$(cd "$(dirname "$0")" && pwd)"
ROOT="${1:-/c/StealAShop}"
red=0
total=0
for m in garde-perpetuelle deja-ignore cache-inerte; do
	total=$((total + 1))
	out=$(MUTATION="$m" bash "$H/run.sh" "$ROOT" 2>&1)
	code=$?
	echo "== mutant $m (code $code)"
	printf '%s\n' "$out" | grep -E "ÉCHEC|vérification" | head -8
	if [ "$code" -ne 0 ] && printf '%s' "$out" | grep -qE ", [1-9][0-9]* échec\(s\) \(mutation"; then red=$((red + 1)); else echo "   !! mutant $m resté vert ou non appliqué"; fi
done
echo "mutants rouges : $red sur $total"
[ "$red" -eq "$total" ]
