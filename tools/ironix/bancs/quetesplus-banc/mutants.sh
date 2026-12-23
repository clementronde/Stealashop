#!/usr/bin/env bash
# Mutants du banc quetesplus : chacun doit rougir. bash mutants.sh [racine du dépôt] [mutant…]
ME="$(cd "$(dirname "$0")" && pwd)"
ROOT="${1:-/c/StealAShop}"; shift || true
survivors=0; n=0
for m in ${*:-ami vitesse force figee argent bloquee avancee souvent repris plaques zone magasins seul compte protege bouclier tuto expose bot eteinte auto genre porteur porteurdouble parjoueur magasincle attrape defait camion meilleure vitrine ancien cassee tour rarete source bonustot bonusdouble bonusjour bonuserreur bonusperdu bonusretour bonusancien minuit attribut lot coupe}; do
	n=$((n + 1)); part=main
	case "$m" in coupe) part="off trace" ;; esac
	out=$(QUETESPLUS_MUTANT="$m" PARTS="$part" bash "$ME/run.sh" "$ROOT" 2>&1)
	if printf '%s' "$out" | grep -qE "mutant :|mutant inconnu|arrêté avant la fin"; then echo "$m : PAS POSÉ ou banc arrêté"; printf '%s\n' "$out" | tail -8; survivors=$((survivors + 1))
	elif printf '%s' "$out" | grep -q "ÉCHEC"; then echo "$m : attrapé ($(printf '%s\n' "$out" | grep -c "ÉCHEC") échecs) :$(printf '%s\n' "$out" | grep -m1 "ÉCHEC" | sed 's/.*ÉCHEC//')"
	else echo "$m : SURVIT"; survivors=$((survivors + 1)); fi
done
echo "mutants quetesplus : $n vérification(s), $survivors échec(s)"
exit $((survivors > 0))
