#!/usr/bin/env bash
# Mutants du banc preroll1712 (lot PREROLL-1712) : chaque défaut, injecté dans les copies de src (MUTANT, run.sh), doit
# rougir le banc. Sortie gardée dans mutants.out.
#   sequentiel  profil chargé seulement après la pub (ordre de L-911 remis)       → Q1 rouge
#   sansgarde   profil donné au jeu même si le joueur est parti pendant la pub     → Q6 rouge
#   delai120    secours remis à 120 s                                             → Q0, Q5 rouges
#   logpc       « pub de chargement finie » pour une attente sous PreRoll.Step     → Q3 rouge
#   sansplancher délai restant négatif passé tel quel (math.max retiré)           → Q10 rouge
#   bash mutants.sh [racine du dépôt]
set -u
H="$(cd "$(dirname "$0")" && pwd)"
ROOT="${1:-/c/StealAShop}"
OUT="$H/mutants.out"
: > "$OUT"
rouges=0
for m in sequentiel sansgarde delai120 logpc sansplancher; do
	res=$(MUTANT="$m" bash "$H/run.sh" "$ROOT" 2>&1); code=$?
	{ echo "=== mutant $m : code $code"; printf '%s\n' "$res" | grep -E "ÉCHEC|vérification\(s\)" | head -20; } >> "$OUT"
	if [ "$code" -ne 0 ] && [ "$code" -ne 3 ] && printf '%s\n' "$res" | tail -1 | grep -qE ", [1-9][0-9]* échec\(s\)$"; then
		echo "  mutant $m : ROUGE (attendu)"; rouges=$((rouges + 1))
	else
		echo "  mutant $m : VERT ou pas posé (code $code)"
	fi
done
echo "banc preroll1712 mutants : $rouges rouge(s) sur 5"
[ "$rouges" -eq 5 ]
