#!/usr/bin/env bash
# Preuve du rouge de rarete2212 : chaque défaut, injecté dans une copie, doit faire rougir sa passe.   bash mutants.sh [dépôt]
set -u
H="$(cd "$(dirname "$0")" && pwd)"; R="${1:-/c/StealAShop}"; c=0; f=0
while read -r m p; do
	out=$(MUTATION=$m PASSES="$p" bash "$H/run.sh" "$R" 2>&1); code=$?; c=$((c + 1))
	n=$(printf '%s\n' "$out" | grep -c "ÉCHEC")
	if [ $code -ne 0 ] && [ "$n" -gt 0 ]; then echo "rouge : $m ($n)"; printf '%s\n' "$out" | grep -m1 "ÉCHEC" | cut -c1-200; else f=$((f + 1)); echo "ÉCHEC : $m reste vert ou s'arrête"; printf '%s\n' "$out" | tail -5; fi
done <<'L'
objet on
zone on
montant on
provenance on
camion on
cadeau on
retroactif on
chargement on
apres on
refus on
trail on
sauvegarde on
coupe off
pluie prise
provenance prise
vole prise
preneur prise
tous prise
exclusif on
horstirage on
chaud on
L
echo "banc rarete2212 (mutants) : $c vérification(s), $f échec(s)"
exit $((f > 0))
