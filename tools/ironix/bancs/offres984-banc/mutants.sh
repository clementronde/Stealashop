#!/usr/bin/env bash
# Mutants du banc offres984 (mutant.pl) : chacun doit rougir. bash mutants.sh [racine du dépôt]
set -u
ME="$(cd "$(dirname "$0")" && pwd)"
ok=0; bad=0
for spec in 1:boutique 2:boutique 3:serveur 4:boutique 5:boutique 5:serveur 6:serveur 7:boutique 8:bouclier:vente 9:bouclier:eteint 9:bouclier:id0; do
	IFS=: read -r n part pass <<< "$spec"
	out="$(MUTANT="$n" PARTS="$part" PASSES="${pass:-retire}" bash "$ME/run.sh" "${1:-/c/StealAShop}" 2>&1)"
	if printf '%s' "$out" | grep -q "pas posé" || ! printf '%s' "$out" | grep -q "ÉCHEC"; then
		echo "  ÉCHEC mutant $n ($part) : resté vert ou pas posé"; bad=$((bad + 1))
	else
		echo "  ok mutant $n ($part) : $(printf '%s\n' "$out" | grep -m1 'ÉCHEC')"; ok=$((ok + 1))
	fi
done
echo "mutants d'offres984 : $((ok + bad)) vérification(s), $bad échec(s)"
exit $((bad > 0))
