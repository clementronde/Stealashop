#!/usr/bin/env bash
# Mutants du banc correctifs-argent : chacun doit rougir. bash mutants.sh [racine du dépôt] [mutant…]
ME="$(cd "$(dirname "$0")" && pwd)"
ROOT="${1:-/c/StealAShop}"; shift || true
survivors=0; poses=0
for m in ${*:-finale lecture abandon depart cheval retard rien doubledon muet quetes quetesborne temps tempsborne receleur rafraichi claiming boucle coupe arrivee marge egalite empreinte invalide essais renonce efface nom accent borne uncadeau numero contenu numeroneuf client}; do
	poses=$((poses + 1)); part=don; pass=on
	case "$m" in finale|lecture|abandon|depart|cheval|retard|rien|doubledon|muet|arrivee|marge|egalite|empreinte|invalide|essais|renonce|efface|nom|accent|borne) part=semaine ;; client) part=client ;; coupe) part="semaine don"; pass=off ;; esac
	out=$(CORRECTIFSARGENT_MUTANT="$m" PARTS="$part" PASSES="$pass" bash "$ME/run.sh" "$ROOT" 2>&1)
	if printf '%s' "$out" | grep -qE "mutant :|mutant inconnu|arrêté avant la fin"; then echo "$m : PAS POSÉ ou banc arrêté"; printf '%s\n' "$out" | tail -8; survivors=$((survivors + 1))
	elif printf '%s' "$out" | grep -q "ÉCHEC"; then echo "$m : attrapé ($(printf '%s\n' "$out" | grep -c "ÉCHEC") échecs) :$(printf '%s\n' "$out" | grep -m1 "ÉCHEC" | sed 's/.*ÉCHEC//')"
	else echo "$m : SURVIT"; survivors=$((survivors + 1)); fi
done
echo "banc correctifsargent, mutants : $poses vérification(s), $survivors échec(s)" # échec = survivant ou mutant pas posé
exit $((survivors > 0))
