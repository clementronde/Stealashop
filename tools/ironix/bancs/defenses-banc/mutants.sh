#!/usr/bin/env bash
# Mutants du banc defenses : chaque défaut (posé par tests.luau dans les sources assemblées) doit faire rougir sa passe.
#   bash mutants.sh [racine du dépôt]
set -u
ME="$(cd "$(dirname "$0")" && pwd)"
ROOT="${1:-/c/StealAShop}"
checks=0
fails=0
for pair in visiteur:on pieds:on deuxfois:on batte:on repit:on verrou:on ralenti:on ancien:ancien coupe:off; do
	m="${pair%%:*}"; p="${pair##*:}"
	out=$(DEFENSES_MUTANT="$m" bash "$ME/run.sh" "$ROOT" "$p" 2>&1)
	line=$(printf '%s\n' "$out" | grep -E "^  $p : [0-9]+ contrôles, [0-9]+ raté\(s\)$" | tail -1)
	f=$(printf '%s' "$line" | sed -nE 's/.*, ([0-9]+) raté.*/\1/p')
	checks=$((checks + 1))
	if [ "${f:-0}" -gt 0 ]; then
		echo "  mutant $m ($p) : rouge comme attendu ($line)"
	else
		echo "  ÉCHEC mutant $m ($p) : pas rouge (${line:-pas de résumé})"
		fails=$((fails + 1))
	fi
done
echo "banc defenses, mutants : $checks vérification(s), $fails échec(s)"
exit $((fails > 0))
