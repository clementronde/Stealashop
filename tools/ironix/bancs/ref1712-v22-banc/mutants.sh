#!/usr/bin/env bash
# Mutants du banc ref1712-v22 (lot REF-1712) : chaque défaut, injecté dans les copies de src du banc (MUTANT, run.sh), doit
# rougir la partie qui le vise. Sortie gardée dans mutants.out.
#   camera  la v22b dépendrait d'UnboxCamera (CinemaV22Scene.Enabled)        → lecture et zones rouges
#   ordre   la mise en scène L-768 consultée avant le film (RevealController)  → lecture rouge
#   perte   objet pas reposé sur le rayon quand il n'est pas porté            → interruptions rouges
#   double  objet porté ET reposé sur le rayon                                → interruptions rouges
#   reserve objet d'un joueur parti réservé pour toujours à son compte         → interruptions rouges (départ)
# (Essai du 17/12 : retirer finishReveal de PlayerRemoving reste vert : la sortie du personnage finit déjà l'ouverture, comme une
# mort ; ce double chemin n'est pas un défaut, ce mutant n'est donc pas gardé.)
#   bash mutants.sh [racine du dépôt]
set -u
H="$(cd "$(dirname "$0")" && pwd)"
ROOT="${1:-/c/StealAShop}"
OUT="$H/mutants.out"
: > "$OUT"
rouges=0
run() { # $1 mutant, $2… parties
	local m="$1"; shift
	local res code
	res=$(MUTANT="$m" bash "$H/run.sh" "$ROOT" "$@" 2>&1); code=$?
	{ echo "=== mutant $m (parties : $*) : code $code"; printf '%s\n' "$res" | grep -E "ÉCHEC|vérification\(s\)" | head -40; } >> "$OUT"
	if [ "$code" -ne 0 ] && printf '%s\n' "$res" | tail -1 | grep -qE ", [1-9][0-9]* échec\(s\)$"; then
		echo "  mutant $m : ROUGE (attendu)"; rouges=$((rouges + 1))
	else
		echo "  mutant $m : VERT ou mutant pas posé (code $code) : le banc ne le voit pas"
	fi
}
run camera lecture zones
run ordre lecture
run perte interruptions
run double interruptions
run reserve interruptions
echo "banc ref1712-v22 mutants : $rouges rouge(s) sur 5"
[ "$rouges" -eq 5 ]
