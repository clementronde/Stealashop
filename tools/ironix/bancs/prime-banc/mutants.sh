#!/usr/bin/env bash
# Mutants du banc prime : une règle cassée à la fois (run.sh, prepare) dans une copie de src ; la partie nommée doit rougir
# (<mutant>:<partie>[:<passe>] ; passe « on » par défaut).
#   bash mutants.sh [racine du dépôt] [mutants…]
set -u
ME="$(cd "$(dirname "$0")" && pwd)"
ROOT="${1:-/c/StealAShop}"; shift || true
checks=0
fails=0
for pair in ${*:-seuil:profil repete:vol pas:profil borne:profil chasseursafe:vol voleursafe:vol debutant:vol debutantouvre:vol bouclier:vol mains:profil deuxfois:profil couple:profil sens:profil notechasseur:profil notevoleur:profil jour:profil plafond:profil abime:profil ordre:vol annonce:vol avance:profil preneur:vol refus:profil refuspaye:profil temporaire:profil:sanstemp coupe:profil:off}; do
	IFS=: read -r m part pass <<< "$pair"
	pass="${pass:-on}"
	out=$(PRIME_MUTANT="$m" PARTS="$part" PASSES="$pass" bash "$ME/run.sh" "$ROOT" 2>&1)
	line=$(printf '%s\n' "$out" | grep -E "^  $part-$pass : [0-9]+ vérification\(s\), [0-9]+ échec\(s\)$" | tail -1)
	f=$(printf '%s' "$line" | sed -nE 's/.*, ([0-9]+) échec.*/\1/p')
	checks=$((checks + 1))
	if [ "${f:-0}" -gt 0 ]; then
		echo "  mutant $m ($part) : rouge comme attendu ($(printf '%s\n' "$out" | grep -m1 "ÉCHEC" | sed 's/.*ÉCHEC //'))"
	else
		echo "  ÉCHEC mutant $m ($part) : pas rouge (${line:-pas de résumé : $(printf '%s\n' "$out" | tail -2 | tr '\n' ' ')})"
		fails=$((fails + 1))
	fi
done
echo "banc prime, mutants : $checks vérification(s), $fails échec(s)"
exit $((fails > 0))
