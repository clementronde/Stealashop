#!/usr/bin/env bash
# sortie-lot1 (09/12) : comme vigile0812-banc, ce banc tourne sur une copie de src où les interrupteurs du relevé tools/ironix/sortie-v1-candidate.changements.tsv sont remis à main (sortie-lot1-banc/coupe.sh) ; arbre sans relevé : tel quel.
if [ -z "${SORTIE_LOT1_COUPE:-}" ]; then L1="$(cd "$(dirname "$0")" && pwd)"; while [ ! -f "$L1/sortie-lot1-banc/coupe.sh" ] && [ "$L1" != "/" ]; do L1="$(dirname "$L1")"; done; [ -f "$L1/sortie-lot1-banc/coupe.sh" ] || L1="${NOTES_BANCS:-/c/Users/ironi/AppData/Local/Claude-Data/claude_pzs8sxrjxfjjc/side-session-notes/local_8069c51a-7fa2-4234-b865-b99cadfc62e3}"; exec bash "$L1/sortie-lot1-banc/coupe.sh" "$0" "$@"; fi
# Banc vol-simple (Clément 16/12 : « simplifier en gros le vol » ; L-933, L-931 point 1, L-935 point 2 ; T-116). Harnais du
# banc l806 (vrai GuardService, ronde, alerte, inspection ; assemble.sh) :
#   config / configcoupe        (2) portée de repérage du vigile de jour 35 → 25 studs (GuardSightRadiusV2) : cône du
#                               serveur, cône dessiné, zone de suivi 70 → 50 ; (4) retard compensé avec GetNetworkPing × 1
#                               (ChasePingRoundTrip) : Guard/ClientView, Shared/ChaseIntercept, Guard/ConeMatch
#   vitre / vitresans / vitrecoupe  (1) casse de la vitrine (GuardNoTurnOnGlass) : il ne se tourne pas ; « ? »
#                               BB_GuardSuspicious 1,5 s s'il est posé, rien sinon ; coupé : il se tourne (le code d'avant)
#   reentree / reentreecoupe     (5) StoreReentryFree, avec NpcWindowRegen (harnais de vitrepnj, assemble-reentree.sh) : casse,
#                               entre, sort, rentre sans être sorti de force ; recassée après le décompte : entrée libre ;
#                               coupé : sorti de force à la ré-entrée (le code d avant)
# « …coupe » : valeurs du fichier (PROD : false ; le jeu du banc n'est pas DEV) ; les autres : allumés dans la copie des
# sources (prevol.luau). Pas de « SAUTÉ » : sur un arbre d'avant le lot, le banc rougit (U0, U0b, V1…).
# (3) SingleGuideArrow : lu par TensionController (hors du lot C), pas encore vérifié ici.
#   bash run.sh [racine du dépôt] [scénarios…]   VERBOSE=1 : sortie complète
set -u
H="$(cd "$(dirname "$0")" && pwd)"
ROOT="${1:-/c/StealAShop}"
ROOT="${ROOT%/src}"
shift || true
SRC="$ROOT/src"
LUAU="$HOME/.rokit/bin/luau.exe"
NOTES="${NOTES_BANCS:-/c/Users/ironi/AppData/Local/Claude-Data/claude_pzs8sxrjxfjjc/side-session-notes/local_8069c51a-7fa2-4234-b865-b99cadfc62e3}"
SCENARIOS="${*:-config configcoupe vitre vitresans vitrecoupe reentree reentreecoupe}"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
total_checks=0
total_fails=0
for name in $SCENARIOS; do
	OUT="$TMP/run.$name.luau"
	case "$name" in
	reentree*) bash "$H/assemble-reentree.sh" "$SRC" "$H/tests.reentree.luau" "$name" "$NOTES" > "$OUT" ;;
	*) NOTES="$NOTES" bash "$H/assemble.sh" "$SRC" "$H/tests.vol.luau" "$name" > "$OUT" ;;
	esac
	if grep -q "ShelfOpen = true" "$SRC/shared/Config/Features.luau" 2>/dev/null; then
		out=$(timeout 300 "$LUAU" "$(cygpath -w "$OUT")" 2>&1)
	else
		out=$(timeout 300 bash "$NOTES/a172-banc/corrige.sh" a168 bash -c '"$HOME/.rokit/bin/luau.exe" "$1"' _ "$(cygpath -w "$OUT")" 2>&1)
	fi
	pattern="^(scénario .* : )?[0-9]+ vérification\(s\), [0-9]+ échec\(s\)$"
	line=$(printf '%s\n' "$out" | grep -E "$pattern" | tail -1)
	if [ -z "$line" ]; then
		printf '%s\n' "$out" | tail -25
		echo "scénario $name : arrêté avant la fin (erreur ci-dessus)"
		total_fails=$((total_fails + 1))
		continue
	fi
	if [ "${VERBOSE:-}" = "1" ]; then
		printf '%s\n' "$out"
	else
		printf '%s\n' "$out" | grep -E "ÉCHEC|ERREUR|échoue|ÉCHOUÉ|^  mesure" || true
	fi
	c=$(printf '%s' "$line" | grep -oE "[0-9]+ vérification" | grep -oE "[0-9]+")
	f=$(printf '%s' "$line" | grep -oE "[0-9]+ échec" | grep -oE "[0-9]+")
	echo "  $name : $c contrôles, $f raté(s)"
	total_checks=$((total_checks + c))
	total_fails=$((total_fails + f))
done
echo "banc vol-simple (vigile à la casse, portée de repérage, ping aller-retour) : $total_checks vérification(s), $total_fails échec(s)"
exit $((total_fails > 0))
