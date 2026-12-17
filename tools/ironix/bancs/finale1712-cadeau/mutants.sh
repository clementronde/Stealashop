#!/usr/bin/env bash
# Preuve du rouge du banc finale1712-cadeau : chaque mutant (défaut injecté dans le TutorialService du faux arbre, jamais
# dans le dépôt) doit faire rougir le banc. Sortie gardée dans mutants.out.
#   bash mutants.sh [racine du dépôt]
set -u
H="$(cd "$(dirname "$0")" && pwd)"
ROOT="${1:-/c/StealAShop}"
red=0
total=0
for m in garde gardeseule pending ficadeau firelance; do
	total=$((total + 1))
	out=$(MUTATION="$m" bash "$H/run.sh" "$ROOT" 2>&1)
	code=$?
	echo "== mutant $m (code $code)"
	printf '%s\n' "$out" | grep -E "ÉCHEC|vérification" | head -12
	if [ "$code" -ne 0 ] && printf '%s' "$out" | grep -qE ", [1-9][0-9]* échec\(s\) \(mutation"; then
		red=$((red + 1))
	else
		echo "   !! mutant $m resté vert ou non appliqué"
	fi
done
echo "mutants rouges : $red sur $total"
[ "$red" -eq "$total" ]
