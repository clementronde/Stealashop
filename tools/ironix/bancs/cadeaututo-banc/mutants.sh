#!/usr/bin/env bash
# Mutants du banc cadeaututo (mutants.txt : nom|partie|fichier|perl) : chacun, posé sur une copie de src, doit faire rougir sa partie.
#   bash mutants.sh [racine du dépôt] [noms…]
set -u
ME="$(cd "$(dirname "$0")" && pwd)"
ROOT="${1:-$(git -C "$ME" rev-parse --show-toplevel)}"; shift || true
total=0; ko=0
while IFS='|' read -r nom partie _ _; do
	[ -z "$nom" ] && continue
	if [ $# -gt 0 ] && ! printf '%s\n' "$@" | grep -qx "$nom"; then continue; fi
	total=$((total + 1))
	sortie=$(MUTANT="$nom" bash "$ME/run.sh" "$ROOT" "$partie" 2>&1 < /dev/null)
	if printf '%s' "$sortie" | grep -q "ÉCHEC"; then echo "  mutant $nom ($partie) : vu, $(printf '%s' "$sortie" | grep -m1 ÉCHEC | sed 's/.*ÉCHEC[ :]*//' | cut -c1-140)"
	else echo "  ÉCHEC mutant $nom ($partie) : $(printf '%s' "$sortie" | tail -1 | cut -c1-160)"; ko=$((ko + 1)); fi
done < "$ME/mutants.txt"
echo "banc cadeaututo (mutants) : $total vérification(s), $ko échec(s)"
[ $ko -eq 0 ]
