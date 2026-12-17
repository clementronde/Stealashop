#!/usr/bin/env bash
# Mutants du banc ref1712-preroll (lot REF-1712, D5 publicité) : chaque défaut, injecté dans la copie de src (MUTANT, run.sh),
# doit rougir le banc. Sortie gardée dans mutants.out.
#   sansplafond   attente sans limite (PreRoll.WaitConnected ne rend jamais « Timeout ») → P4, P5 rouges
#   nilattend     Presence absente traitée comme « pub en cours »                      → P2 rouge
#   erreurattend  lecture de Presence en erreur traitée comme « pub en cours »         → P3 rouge
#   bash mutants.sh [racine du dépôt]
set -u
H="$(cd "$(dirname "$0")" && pwd)"
ROOT="${1:-/c/StealAShop}"
OUT="$H/mutants.out"
: > "$OUT"
rouges=0
for m in sansplafond nilattend erreurattend; do
	res=$(MUTANT="$m" bash "$H/run.sh" "$ROOT" 2>&1); code=$?
	{ echo "=== mutant $m : code $code"; printf '%s\n' "$res" | grep -E "ÉCHEC|vérification\(s\)" | head -20; } >> "$OUT"
	if [ "$code" -ne 0 ] && [ "$code" -ne 3 ] && printf '%s\n' "$res" | tail -1 | grep -qE ", [1-9][0-9]* échec\(s\)$"; then
		echo "  mutant $m : ROUGE (attendu)"; rouges=$((rouges + 1))
	else
		echo "  mutant $m : VERT ou pas posé (code $code)"
	fi
done
echo "banc ref1712-preroll mutants : $rouges rouge(s) sur 3"
[ "$rouges" -eq 3 ]
