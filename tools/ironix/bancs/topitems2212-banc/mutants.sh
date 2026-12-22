#!/usr/bin/env bash
# Mutants du banc topitems2212 : chaque défaut posé dans une copie de src doit faire rougir le banc (passe indiquée).
#   tri      ordre inversé                                              (on)
#   protege  débutant, tuto ou bouclier désigné comme cible             (on)
#   vole     au départ, objet vendu ou volé gardé dans la liste du monde (on)
#   quota    réécrit même sans changement                               (on)
#   panne    écriture ratée notée comme faite, jamais rejouée            (on)
#   arrivee  boutique pas encore installée lue comme vide                (on)
#   arrondi  « $1.19K » au lieu de « $1.2K »                             (on)
#   coupe    interrupteur ignoré                                        (off)
#   bash mutants.sh [racine du dépôt]
set -u
ME="$(cd "$(dirname "$0")" && pwd)"
ROOT="${1:-/c/StealAShop}"
checks=0
fails=0
for pair in tri:on protege:on vole:on quota:on panne:on arrivee:on arrondi:on coupe:off; do
	m="${pair%%:*}"; p="${pair##*:}"
	out=$(TOPITEMS_MUTANT="$m" PASSES="$p" bash "$ME/run.sh" "$ROOT" 2>&1)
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
echo "banc topitems2212, mutants : $checks vérification(s), $fails échec(s)"
exit $((fails > 0))
