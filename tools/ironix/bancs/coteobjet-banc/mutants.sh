#!/usr/bin/env bash
# Mutants du banc coteobjet : chaque défaut, posé dans une copie de src, doit faire rougir la partie nommée.
#   bash mutants.sh [racine du dépôt]
set -u
H="$(cd "$(dirname "$0")" && pwd)"
ROOT="${1:-/c/StealAShop}"
T="$(mktemp -d)"
trap 'rm -rf "$T"' EXIT
bad=0
total=0
mutant() { # mutant <nom> <partie> <fichier sous src> <perl>
	rm -rf "$T/src"
	cp -r "$ROOT/src" "$T/src"
	perl -0pi -e "$4" "$T/src/$3"
	total=$((total + 1))
	if cmp -s "$ROOT/src/$3" "$T/src/$3"; then echo "  ÉCHEC $1 : mutation pas appliquée"; bad=$((bad + 1)); return; fi
	if CO_PASSES=on CO_PARTS="$2" bash "$H/run.sh" "$T" > "$T/sortie" 2>&1; then
		echo "  ÉCHEC $1 : le banc reste vert"; bad=$((bad + 1))
	else
		echo "  ok $1 : rouge ($(grep -m1 ÉCHEC "$T/sortie" | cut -c1-140))"
	fi
}
S=server/Services
mutant "échelle de zone oubliée" ouverture $S/StoreHeistService.luau 's/\.Shown\(parsed\.Odds, scaleZone\)/.Shown(parsed.Odds, nil)/'
mutant "cote pas mise dans le portage" ouverture $S/StoreHeistService.luau 's/\t\tOdds = content\.Odds,//'
mutant "cote perdue au rangement" rangement $S/UnboxService.luau 's/\t\tOdds = if payload\.Odds[^\n]*\n//'
mutant "colis offert sans cote" rangement $S/UnboxService.luau 's/, Odds = giftOdds\(drawn\.Chance, zone\)//'
mutant "cote perdue au vol" vol $S/PvPService.luau 's/\t\tOdds = if entry[^\n]*\n//'
mutant "attribut pas posé" presentoir $S/DisplayService.luau 's/then KeptOdds\.Sanitize\(entry\.Odds\) else nil/then nil else nil/'
mutant "socle garde la référence" socle client/Controllers/VfxController.luau 's/then kept or ItemOdds/then ItemOdds/'
mutant "borne haute retirée" pur shared/KeptOdds.luau 's/math\.clamp\(math\.round\(value\), MIN, KeptOdds\.Max\)/math.max(math.round(value), MIN)/'
mutant "l'événement remplace un meilleur effet" pur shared/Config/Mutations.luau 's/current\.IncomeMultiplier <= event\.IncomeMultiplier/true/'
mutant "vue sans l'événement" pur shared/ChanceDetails.luau 's/\.Lines\(lines\) else lines/.Lines({}) and lines else lines/'
mutant "chance du tirage doublée" pur shared/EventMutations.luau 's/rng:NextNumber\(\) \* 100/rng:NextNumber() * 50/'
echo "mutants coteobjet : $total vérification(s), $bad échec(s)"
exit $((bad > 0))
