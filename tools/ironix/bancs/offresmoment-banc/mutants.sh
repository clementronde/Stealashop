#!/usr/bin/env bash
# Mutants du banc offresmoment : chaque règle cassée dans une copie de src doit faire rougir sa partie (assertion fausse, pas une panne).
#   bash mutants.sh [racine du dépôt] [mutants…]   MUTANTS_JOBS=4
set -u
ME="$(cd "$(dirname "$0")" && pwd)"; ROOT="${1:-$(git -C "$ME" rev-parse --show-toplevel)}"; shift || true
LISTE="${*:-$(perl "$ME/mutant.pl" liste)}"; J="${MUTANTS_JOBS:-4}"; OUT="$(mktemp -d)"; trap 'rm -rf "${OUT:?}"' EXIT
for m in $LISTE; do
	while [ "$(jobs -rp | wc -l)" -ge "$J" ]; do wait -n; done
	(MUTANT="$m" bash "$ME/run.sh" "$ROOT" "$(perl "$ME/mutant.pl" "$m")" > "$OUT/$m" 2>&1) &
done
wait
vus=0; manques=0
for m in $LISTE; do
	if grep -q "ÉCHEC" "$OUT/$m" && ! grep -qE "pas posé|arrêté avant la fin|ERREUR" "$OUT/$m"; then vus=$((vus + 1)); echo "  $m : ROUGE $(grep -m1 ÉCHEC "$OUT/$m" | sed 's/ *ÉCHEC *//' | cut -c1-120)"
	else manques=$((manques + 1)); echo "  $m : PAS VU $(tail -2 "$OUT/$m" | tr '\n' ' ' | cut -c1-200)"; fi
done
echo "mutants d'offresmoment : $((vus + manques)) vérification(s), $manques échec(s)"
exit $((manques > 0))
