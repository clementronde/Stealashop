#!/usr/bin/env bash
# Mutants du banc robuxweek (L-975) : chaque défaut posé dans une copie de src doit faire rougir le banc (passe indiquée).
#   rejoue      compte à chaque reçu, reçu rejoué compris                    (passe on)
#   passdouble  gamepass déjà possédé recompté à chaque fin d'achat          (passe on)
#   menteur     fin d'achat de gamepass crue sans vérification de Roblox      (passe on)
#   semaine     compteur pas remis à zéro au changement de semaine           (passe on)
#   coupe       interrupteur ignoré                                          (passe off)
#   bash mutants.sh [racine du dépôt]
set -u
ME="$(cd "$(dirname "$0")" && pwd)"
ROOT="${1:-/c/StealAShop}"
checks=0
fails=0
for pair in rejoue:on passdouble:on menteur:on semaine:on coupe:off; do
	m="${pair%%:*}"; p="${pair##*:}"
	out=$(ROBUXWEEK_MUTANT="$m" PASSES="$p" bash "$ME/run.sh" "$ROOT" 2>&1)
	line=$(printf '%s\n' "$out" | grep -E "^  $p : [0-9]+ vérification\(s\), [0-9]+ échec\(s\)$" | tail -1)
	c=$(printf '%s' "$line" | sed -nE 's/.* ([0-9]+) vérification.*/\1/p')
	f=$(printf '%s' "$line" | sed -nE 's/.*, ([0-9]+) échec.*/\1/p')
	checks=$((checks + 1))
	if [ -n "$c" ] && [ "${c:-0}" -gt 0 ] && [ "${f:-0}" -gt 0 ]; then
		echo "  mutant $m ($p) : rouge comme attendu ($f échec(s) sur $c)"
	else
		echo "  ÉCHEC mutant $m ($p) : pas rouge (${line:-pas de résumé})"
		fails=$((fails + 1))
	fi
done
echo "banc robuxweek, mutants : $checks vérification(s), $fails échec(s)"
exit $((fails > 0))
