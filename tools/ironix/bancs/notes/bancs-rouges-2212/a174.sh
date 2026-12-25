#!/usr/bin/env bash
# 25/12 (Cantin : « à chaque fois il tombe par terre ») : Chase.ReturnToShelfAfterCatches = 0. Deux passes : jeu (le fichier : la 3e
# capture fait tomber l'objet, jamais de retour au rayon) ; regle3 (remis à 3 : le mécanisme d'avant marche toujours).
ICI="$(cd "$(dirname "$0")" && pwd)"; c=0; f=0
for mode in jeu regle3; do
	out=$(A174_MODE=$mode bash "$ICI/enveloppe.sh" a174 a453-banc/s/a174.sh "" "$@" 2>&1); printf '%s\n' "$out" | grep -E 'ÉCHEC|ERREUR|erreur' | sed "s/^/[$mode] /"
	l=$(printf '%s\n' "$out" | grep -oE '[0-9]+ vérification\(s\), [0-9]+ échec\(s\)' | tail -1)
	n=${l%% *}; e=$(printf '%s' "$l" | sed -E 's/.*, ([0-9]+) .*/\1/'); [ "${n:-0}" -gt 5 ] || e=1
	echo "  $mode : ${n:-0} contrôles, ${e:-1} raté(s)"; c=$((c + ${n:-0})); f=$((f + ${e:-1}))
done
echo "banc a174 (captures d'un même objet) : $c vérification(s), $f échec(s)"
exit $((f > 0))
