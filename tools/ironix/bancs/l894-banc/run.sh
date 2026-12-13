#!/usr/bin/env bash
# Banc l894 (L-894, Clément 13/12 : ouverture du colis v5 d'Astra, VFX-011 ; Features.UnboxChestV5 / UnboxChestV5Dev ;
# Cantin 14/12 : lots de la caisse exclusive ouverts un par un, Features.CrateEachReveal / CrateEachRevealDev).
#   partition  Reveal/ChestPlan sur les vrais Config et UnboxPlan (prélude : faux arbre de modules), horloge simulée : les
#              sept lectures du DEV de la doc v5 en littéraux, capot 5/8/11/14° et 108/101/104°, paliers 99 et 999, rupture,
#              cote et poids du serveur, un son à la fois, plafonds ; interrupteur (Chest.Enabled) et branchement de
#              RevealController (coupé : l'ouverture d'aujourd'hui) ;
#   scene      Reveal/Chest image par image sur le faux Roblox d'a53 : capot mesuré sur la copie (5/8/11/14°, 108/101/104°),
#              une silhouette à la fois, colis et fragments partis à temps, blanc puis couleur, textes de l'ouvreur (luck,
#              cote bloquée à 99, poids, revenu du serveur), un son à la fois, perso placé puis rendu, coût par image ;
#   caisse-on  lots ×3 et ×10 : 3 et 10 ouvertures complètes, dans l'ordre du don, sans résumé (vrai MonetizationService) ;
#   caisse-off coupé : une ouverture et les messages des autres objets, comme avant.
# Rouge sur la base 7ffdb210 (Reveal/ChestPlan absent, CrateEachReveal absent).
#   bash run.sh [racine du dépôt]      VERBOSE=1 : sortie complète
set -u
H="$(cd "$(dirname "$0")" && pwd)"
ROOT="${1:-/c/StealAShop}"; ROOT="${ROOT%/src}"
LUAU="$HOME/.rokit/bin/luau.exe"
LABEL="banc l894 (ouverture v5 et lots de la caisse)"
total=0
failed=0
add() {
	local l
	l=$(printf '%s\n' "$1" | grep -oE "[0-9]+ vérification\(s\), [0-9]+ échec\(s\)$" | tail -1)
	if [ -z "$l" ]; then
		failed=$((failed + 1))
		return
	fi
	total=$((total + $(printf '%s' "$l" | sed -E 's/^([0-9]+) vérif.*/\1/')))
	failed=$((failed + $(printf '%s' "$l" | sed -E 's/.*, ([0-9]+) échec.*/\1/')))
}
TMP="$(mktemp -d)"; trap 'rm -rf "$TMP"' EXIT
OUT="$TMP/l894.luau"
{
	if [ "${VERBOSE:-}" = "1" ]; then echo "VERBOSE = true"; else echo "VERBOSE = false"; fi
	echo "SOURCES = {}"
	(cd "$ROOT/src" && find shared client/Controllers/Reveal client/Controllers/RevealController.luau -name '*.luau' | sort) | while read -r f; do
		printf 'SOURCES["%s"] = [==========[\n' "$f"
		tr -d '\r' < "$ROOT/src/$f"
		printf '\n]==========]\n'
	done
	tr -d '\r' < "$H/prelude.luau"
	tr -d '\r' < "$H/tests-plan.luau"
} > "$OUT"
out=$("$LUAU" "$(cygpath -w "$OUT")" 2>&1)
if [ "${VERBOSE:-}" = "1" ]; then printf '%s\n' "$out"; else printf '%s\n' "$out" | grep -E "ÉCHEC|ERREUR|error|Error" | head -40 || true; fi
line=$(printf '%s\n' "$out" | grep -E "^l894 partition : [0-9]+ vérification\(s\), [0-9]+ échec\(s\)$" | tail -1)
if [ -z "$line" ]; then
	printf '%s\n' "$out" | tail -15
	line="l894 partition : arrêté avant la fin : 0 vérification(s), 1 échec(s)"
fi
echo "  $line"
add "$line"
for p in scene on off; do
	out=$(bash "$H/caisse.sh" "$ROOT" "$p" 2>&1); printf '%s\n' "$out"; add "$out"
done
echo "$LABEL : $total vérification(s), $failed échec(s)"
exit $((failed > 0))
