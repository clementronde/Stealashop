#!/usr/bin/env bash
# Mutants du banc zone7prep : chacun doit être ROUGE. bash mutants.sh [racine du dépôt]
H="$(cd "$(dirname "$0")" && pwd)"; ROOT="${1:-$(cd "$H/../../../.." && pwd)}"; faux=0
for m in secret cotes bonus eteint pack index equipe annonce tapis prime vieux fermee bandeau faux; do
	out=$(MUTATION=$m bash "$H/run.sh" "$ROOT" 2>&1); code=$?
	if [ $code -ne 0 ] && printf '%s' "$out" | grep -q "ÉCHEC"; then echo "ok : $m rouge ($(printf '%s\n' "$out" | tail -1))"; else echo "ÉCHEC : $m pas rouge : $(printf '%s\n' "$out" | tail -1)"; faux=$((faux + 1)); fi
done
echo "mutants zone7prep : $faux pas rouge(s)"; exit $((faux > 0))
