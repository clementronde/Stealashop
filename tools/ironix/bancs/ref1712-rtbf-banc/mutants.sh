#!/usr/bin/env bash
# Mutants du banc ref1712-rtbf (lot REF-1712, D5 clés de sauvegarde) : chaque défaut, injecté dans les copies de src
# (MUTANT, run.sh), doit rougir la partie qui le vise. Sortie gardée dans mutants.out.
#   profilcle  la clé du profil changerait avec RtbfKeysFix (User_ au lieu de Player_) → profils rouge (anciens profils
#              introuvables, objets et achats perdus)
#   ecrase     le message du jour remplacerait les entrées d'avant de la clé partagée   → anciennes rouge
#   lecteur    l'onglet LOG ne lirait plus les clés de jour d'avant                       → rtbf rouge (L)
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
	{ echo "=== mutant $m (parties : $*) : code $code"; printf '%s\n' "$res" | grep -E "ÉCHEC|vérification\(s\)" | head -30; } >> "$OUT"
	if [ "$code" -ne 0 ] && [ "$code" -ne 3 ] && printf '%s\n' "$res" | tail -1 | grep -qE ", [1-9][0-9]* échec\(s\)$"; then
		echo "  mutant $m : ROUGE (attendu)"; rouges=$((rouges + 1))
	else
		echo "  mutant $m : VERT ou pas posé (code $code)"
	fi
}
run profilcle profils
run ecrase anciennes
run lecteur rtbf
echo "banc ref1712-rtbf mutants : $rouges rouge(s) sur 3"
[ "$rouges" -eq 3 ]
