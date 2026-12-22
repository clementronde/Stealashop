#!/usr/bin/env bash
# Mutants du banc caisse5 (mutant.pl, copies de src) : chacun doit rougir. bash mutants.sh [racine du dépôt]
set -u
ME="$(cd "$(dirname "$0")" && pwd)"
ok=0; bad=0
# <mutant>:<partie>:<passe>[:<cases de l'écran>]
for spec in 1:serveur:cinq 2:serveur:cinq 3:serveur:cinq 4:serveur:cinq 5:serveur:cinq 6:ecrans:coupee:5 6:ecrans:cinq:6 7:ecrans:coupee:5 7:ecrans:cinq:6 \
	8:serveur:coupee 9:serveur:devseul 10:serveur:devseul 11:serveur:coupee 12:serveur:cinq 13:serveur:cinq 14:ecrans:cinq:6 15:ecrans:coupee:5 \
	16:ecrans:coupee:5 17:serveur:cinq 18:serveur:cinq 19:serveur:devjeu 20:serveur:devjeu 21:serveur:coupee; do
	IFS=: read -r n part pass cells <<< "$spec"
	out="$(MUTANT="$n" PARTS="$part" PASSES="$pass" CELLS="${cells:-6}" VERBOSE= bash "$ME/run.sh" "${1:-/c/StealAShop}" 2>&1)"
	if printf '%s' "$out" | grep -q "pas posé" || ! printf '%s' "$out" | grep -qE "ÉCHEC|arrêté avant la fin"; then
		echo "  ÉCHEC mutant $n ($part $pass${cells:+ $cells cases}) : resté vert ou pas posé"; bad=$((bad + 1))
	else
		echo "  ok mutant $n ($part $pass${cells:+ $cells cases}) : $(printf '%s\n' "$out" | grep -m1 -E 'ÉCHEC|arrêté avant' | sed 's/ÉCHEC/rouge :/' | cut -c1-200)"; ok=$((ok + 1))
	fi
done
echo "mutants de caisse5 : $((ok + bad)) vérification(s), $bad échec(s)"
exit $((bad > 0))
