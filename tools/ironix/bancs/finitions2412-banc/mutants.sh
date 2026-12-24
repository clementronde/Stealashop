#!/usr/bin/env bash
# Mutants du banc finitions2412 (mutant.pl, posés sur une copie de src) : un par règle, chacun doit rougir par une assertion de la
# partie qui porte sa règle.
#   bash mutants.sh [racine du dépôt] [mutants…]
set -u
ME="$(cd "$(dirname "$0")" && pwd)"
ROOT="${1:-$(git -C "$ME" rev-parse --show-toplevel)}"; shift || true
ok=0; bad=0
for nom in ${*:-$(perl "$ME/mutant.pl" liste)}; do
	part="$(perl "$ME/mutant.pl" "$nom")"
	out="$(MUTANT="$nom" VERBOSE= bash "$ME/run.sh" "$ROOT" "$part" 2>&1)"
	if printf '%s' "$out" | grep -q "pas posé\|arrêté avant la fin" || ! printf '%s' "$out" | grep -q "ÉCHEC"; then
		echo "  ÉCHEC mutant $nom ($part) : vert, arrêté ou pas posé"; bad=$((bad + 1))
	else
		echo "  ok mutant $nom ($part) : $(printf '%s\n' "$out" | grep -m1 'ÉCHEC' | sed 's/ *ÉCHEC */rouge : /' | cut -c1-150)"; ok=$((ok + 1))
	fi
done
echo "mutants de finitions2412 : $((ok + bad)) vérification(s), $bad échec(s)"
exit $((bad > 0))
