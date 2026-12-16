#!/usr/bin/env bash
# sortie-lot1 (09/12) : comme vigile0812-banc, ce banc tourne sur une copie de src où les interrupteurs du relevé tools/ironix/sortie-v1-candidate.changements.tsv sont remis à main (sortie-lot1-banc/coupe.sh) ; arbre sans relevé : tel quel.
if [ -z "${SORTIE_LOT1_COUPE:-}" ]; then L1="$(cd "$(dirname "$0")" && pwd)"; while [ ! -f "$L1/sortie-lot1-banc/coupe.sh" ] && [ "$L1" != "/" ]; do L1="$(dirname "$L1")"; done; [ -f "$L1/sortie-lot1-banc/coupe.sh" ] || L1="${NOTES_BANCS:-/c/Users/ironi/AppData/Local/Claude-Data/claude_pzs8sxrjxfjjc/side-session-notes/local_8069c51a-7fa2-4234-b865-b99cadfc62e3}"; exec bash "$L1/sortie-lot1-banc/coupe.sh" "$0" "$@"; fi
# Banc zonelight (L-941, lot G du 16/12, décision de Cantin : la lampe des vigiles de jour selon la zone ;
# Features.GuardZoneLight / …Dev, Config/Guards.ZoneLight ; Guard/DayAlert, Guard/ConeMatch, GuardService, Shared/
# GuardLightCone, GuardLightConeController). Harnais du banc vol-simple (vrai GuardService ; assemble.sh), portée commune 25 :
#   calcul / calculcoupe   portées par zone 0, 5, 10, 15, 20, 25 (serveur, attribut GuardLightRange, client) ; coupé : 25 partout
#   zone1 / zone1coupe     zone 1 : jauge jamais remplie, IsInGuardLight faux, lumières éteintes, pas de cône chez le client ;
#                          coupé : repéré à 7 studs, cône dessiné (comme avant)
#   prise / prisecoupe     objet pris en zone 1 : allumé, le vigile part à la sortie du porteur (ChaseOnStoreExit) ;
#                          coupé : vu dans sa lampe, il part tout de suite
#   prisedirect            allumé, ChaseOnStoreExit coupé : il part dès la prise (ChaseOnTake)
#   zone3                  zone 3 : portée 10 (pas vu à 13 studs, vu à 7 ; faisceau et tache dans les 10 studs)
# « …coupe » : GuardZoneLight à sa valeur du fichier (PROD : false ; le jeu du banc n'est pas DEV), le code d'avant ; les
# autres : allumé dans la copie des sources (prezone.luau). Pas de « SAUTÉ » : sur un arbre d'avant le lot, le banc rougit (U0).
#   bash run.sh [racine du dépôt] [scénarios…]   VERBOSE=1 : sortie complète
set -u
H="$(cd "$(dirname "$0")" && pwd)"
ROOT="${1:-/c/StealAShop}"
ROOT="${ROOT%/src}"
shift || true
SRC="$ROOT/src"
LUAU="$HOME/.rokit/bin/luau.exe"
NOTES="${NOTES_BANCS:-/c/Users/ironi/AppData/Local/Claude-Data/claude_pzs8sxrjxfjjc/side-session-notes/local_8069c51a-7fa2-4234-b865-b99cadfc62e3}"
SCENARIOS="${*:-calcul calculcoupe zone1 zone1coupe prise prisecoupe prisedirect zone3}"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
total_checks=0
total_fails=0
for name in $SCENARIOS; do
	OUT="$TMP/run.$name.luau"
	NOTES="$NOTES" bash "$H/assemble.sh" "$SRC" "$H/tests.zone.luau" "$name" > "$OUT"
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
echo "banc zonelight (lampe des vigiles de jour selon la zone) : $total_checks vérification(s), $total_fails échec(s)"
exit $((total_fails > 0))
