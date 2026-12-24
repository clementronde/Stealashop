#!/usr/bin/env bash
# Mutants du banc zones8a12 : chaque faute posée sur la copie assemblée doit faire échouer le banc.
H="$(cd "$(dirname "$0")" && pwd)"; ROOT="${1:-$(cd "$H/../../../.." && pwd)}"; faux=0
for m in trou dev divin colis secret etiquette scotch suivante fourgon tapis gain ordre tolere ouvert absents rangs report monte ferme vide enedit recompense prime echelle panneau; do
	out=$(MUTATION=$m bash "$H/run.sh" "$ROOT" 2>&1); code=$?
	if [ $code -ne 0 ] && ! printf '%s' "$out" | grep -q "non appliquée\|inconnue"; then echo "ok : $m rouge ($(printf '%s\n' "$out" | tail -1))"
	else echo "ÉCHEC : $m pas rouge : $(printf '%s\n' "$out" | tail -1)"; faux=$((faux + 1)); fi
done
echo "mutants zones8a12 : $faux pas rouge(s)"; exit $((faux > 0))
