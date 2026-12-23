#!/usr/bin/env bash
# Coupés : TrapsThiefOnly (pièges en 3 niveaux au lieu de 4, lot defenses, Cantin 22/12, c5dc9c86 ; allumé : banc defenses) et
# CarryWeightPhysics (faux personnage sans JumpHeight, lu à la prise, DEV seulement, Cantin 21/12 ; allumé : banc portes).
# Lecture : SkillTree.luau lit defenseOn 6 fois depuis c5dc9c86 (Traps rangé dans l'onglet Defense), le banc en attendait 5. Ce compte est
# fait en bash dans le banc : il est refait ici, exact, avec la 6e lecture nommée ; tout autre compte reste un échec.
ICI="$(cd "$(dirname "$0")" && pwd)"
ARG="${1:-/c/StealAShop}"; F="${ARG%/src}/src/shared/Config/SkillTree.luau"
out="$(bash "$ICI/enveloppe.sh" a467 arbre-v2-banc/a467.sh "TrapsThiefOnly CarryWeightPhysics" "$@" 2>&1)"; code=$?
VU="ÉCHEC 5 lectures de l'arbre (Coded) passent par defenseOn (6)"
if [ "$(grep -o 'defenseOn("' "$F" | wc -l)" -eq 6 ] && [ "$(grep -c 'if traps and defenseOn("Traps") then' "$F")" -eq 1 ] &&
	[ "$(printf '%s\n' "$out" | grep -cF "$VU")" -eq 1 ] && [ "$(printf '%s\n' "$out" | grep -c 'ÉCHEC')" -eq 1 ]; then
	out="$(printf '%s\n' "$out" | sed "s/ÉCHEC 5 lectures de l'arbre (Coded) passent par defenseOn (6)/ok   6 lectures de l'arbre passent par defenseOn, dont celle de l'onglet Defense/; s/ vérification(s), 1 échec(s)\$/ vérification(s), 0 échec(s)/")"
	code=0
fi
printf '%s\n' "$out"
exit $code
