#!/usr/bin/env bash
# Mutants du banc streakdef (lot N7) : chaque défaut (décrit dans run.sh, prepare) posé dans une copie de src doit faire
# rougir la passe indiquée.
#   bash mutants.sh [racine du dépôt]
set -u
ME="$(cd "$(dirname "$0")" && pwd)"
ROOT="${1:-/c/StealAShop}"
checks=0
fails=0
for pair in coup:on capture:on mort:on rate:on tour:on amis:on usage:on semaine:on prive:on coupe:off; do
	m="${pair%%:*}"; p="${pair##*:}"
	out=$(STREAKDEF_MUTANT="$m" PASSES="$p" bash "$ME/run.sh" "$ROOT" 2>&1)
	line=$(printf '%s\n' "$out" | grep -E "^  $p : [0-9]+ vérification\(s\), [0-9]+ échec\(s\)$" | tail -1)
	c=$(printf '%s' "$line" | sed -nE 's/.* ([0-9]+) vérification.*/\1/p')
	f=$(printf '%s' "$line" | sed -nE 's/.*, ([0-9]+) échec.*/\1/p')
	checks=$((checks + 1))
	if [ "${c:-0}" -gt 0 ] && [ "${f:-0}" -gt 0 ]; then
		echo "  mutant $m ($p) : rouge comme attendu ($f échec(s) sur $c)"
	else
		echo "  ÉCHEC mutant $m ($p) : pas rouge (${line:-pas de résumé})"
		fails=$((fails + 1))
	fi
done
echo "banc streakdef, mutants : $checks vérification(s), $fails échec(s)"
exit $((fails > 0))
