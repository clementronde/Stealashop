#!/usr/bin/env bash
# Mutants du banc robbedcards2512 (mutant.pl) : chacun, posé sur une copie de src, doit faire rougir sa partie.
#   bash mutants.sh [racine du dépôt] [noms…]     EN_PARALLELE=6
set -u
ME="$(cd "$(dirname "$0")" && pwd)"
ROOT="${1:-$(git -C "$ME" rev-parse --show-toplevel)}"; ROOT="${ROOT%/src}"; shift || true
LABEL="banc robbedcards2512 (mutants)"
if ! grep -q "RobbedCards = " "$ROOT/src/shared/Config/Features.luau"; then echo "$LABEL : SAUTÉ (arbre d'avant RobbedCards), 0 vérification(s), 0 échec(s)"; exit 0; fi
TMP="$(mktemp -d)"; trap 'rm -rf "${TMP:?}"' EXIT
n=0
for item in $(perl "$ME/mutant.pl" liste); do
	nom="${item%%:*}"; partie="${item#*:}"
	if [ $# -gt 0 ] && ! printf '%s\n' "$@" | grep -qx "$nom"; then continue; fi
	(MUTANT="$nom" bash "$ME/run.sh" "$ROOT" "$partie" > "$TMP/$nom.txt" 2>&1; echo "$partie" > "$TMP/$nom.partie") &
	n=$((n + 1)); [ $((n % ${EN_PARALLELE:-6})) = 0 ] && wait
done
wait
total=0; ko=0
for f in "$TMP"/*.partie; do
	nom="$(basename "$f" .partie)"; total=$((total + 1))
	if grep -q "mutant pas posé" "$TMP/$nom.txt"; then echo "  ÉCHEC mutant $nom : pas posé"; ko=$((ko + 1))
	elif grep -q "arrêté avant la fin" "$TMP/$nom.txt"; then echo "  ÉCHEC mutant $nom : banc arrêté : $(grep -m1 -E "luau:[0-9]+" "$TMP/$nom.txt" | cut -c1-160)"; ko=$((ko + 1))
	elif grep -q "ÉCHEC" "$TMP/$nom.txt"; then echo "  mutant $nom ($(cat "$f")) : vu, $(grep -m1 ÉCHEC "$TMP/$nom.txt" | sed 's/ *ÉCHEC *//' | cut -c1-150)"
	else echo "  ÉCHEC mutant $nom : pas vu : $(grep -m1 "contrôles" "$TMP/$nom.txt" | cut -c1-160)"; ko=$((ko + 1)); fi
done
echo "$LABEL : $total vérification(s), $ko échec(s)"
[ $ko -eq 0 ]
