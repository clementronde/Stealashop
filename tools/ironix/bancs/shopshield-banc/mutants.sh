#!/usr/bin/env bash
# Mutants du banc shopshield (liste dans pre.luau) : chacun doit rougir. bash mutants.sh [racine du dépôt]
set -u
ME="$(cd "$(dirname "$0")" && pwd)"
ok=0; bad=0
for spec in 1:partiel 2:v38 3:id0 4:v38 5:v38 6:v38 7:v26 8:v26 9:v26 10:v38 11:v38 12:v38; do
	IFS=: read -r n pass <<< "$spec"
	out="$(MUTANT="$n" PASSES="$pass" bash "$ME/run.sh" "${1:-/c/StealAShop}" 2>&1)"
	if printf '%s' "$out" | grep -q "introuvable" || ! printf '%s' "$out" | grep -q "ÉCHEC"; then
		echo "  ÉCHEC mutant $n ($pass) : resté vert ou pas posé"; bad=$((bad + 1))
	else
		echo "  ok mutant $n ($pass) : $(printf '%s\n' "$out" | grep -m1 'ÉCHEC')"; ok=$((ok + 1))
	fi
done
echo "mutants de shopshield : $((ok + bad)) vérification(s), $bad échec(s)"
exit $((bad > 0))
