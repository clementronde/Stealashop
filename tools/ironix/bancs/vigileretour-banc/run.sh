#!/usr/bin/env bash
# sortie-lot1 (09/12) : comme vigile0812-banc, ce banc tourne sur une copie de src où les interrupteurs du relevé tools/ironix/sortie-v1-candidate.changements.tsv sont remis à main (sortie-lot1-banc/coupe.sh) ; arbre sans relevé : tel quel.
if [ -z "${SORTIE_LOT1_COUPE:-}" ]; then L1="$(cd "$(dirname "$0")" && pwd)"; while [ ! -f "$L1/sortie-lot1-banc/coupe.sh" ] && [ "$L1" != "/" ]; do L1="$(dirname "$L1")"; done; [ -f "$L1/sortie-lot1-banc/coupe.sh" ] || L1="${NOTES_BANCS:-/c/Users/ironi/AppData/Local/Claude-Data/claude_pzs8sxrjxfjjc/side-session-notes/local_8069c51a-7fa2-4234-b865-b99cadfc62e3}"; exec bash "$L1/sortie-lot1-banc/coupe.sh" "$0" "$@"; fi
# Banc vigileretour (Cantin 18/12, Features.GuardSafeReturnFade / …Dev, Config/Guards.SafeReturn ; Guard/SafeReturn,
# GuardService._SafeReturnMark / _SafeReturnStep / _SafeReturnFade, exclusion dans _SingleChaser) : poursuite finie parce que
# le voleur est en zone safe → le vigile marche 3 s vers son magasin, s'efface (0,4 s), réapparaît à son GuardSpawn (0,4 s)
# et reprend sa ronde. Harnais du banc gracefilm (vrai GuardService, vrai CarryService, ronde de jour ; assemble.sh).
#   safe / safecoupe       le voleur file dans le couloir, puis entre en zone safe : allumé, 3 s de marche, fondu, chez lui,
#                          ronde ; coupé : retour à pied d'avant (pas de fondu à 3 s)
#   retour / retourcoupe   le voleur revient aussitôt voler dans le même magasin : allumé, le vigile qui part pour lui part
#                          du magasin (pas de demi-tour depuis le couloir) ; coupé : demi-tour depuis le couloir (le bug)
#   pousse                 Play de Cantin 18/12 : « vigile poussé en zone safe » (voleur encore dans le couloir pour le
#                          serveur, qui voit le vigile) : marqué, 3 s de marche, fondu sans attendre, chez lui
#   autre                  fin de poursuite hors zone safe (objet perdu dans le couloir) : retour à pied, sans fondu
# Mécanisme seulement (faux Roblox : ni rendu ni réseau) ; le ressenti se juge en Play. Pas de « SAUTÉ » : sur un arbre
# d'avant, le banc rougit (U0).
#   bash run.sh [racine du dépôt] [scénarios…]   VERBOSE=1 : sortie complète
set -u
H="$(cd "$(dirname "$0")" && pwd)"
ROOT="${1:-/c/StealAShop}"
ROOT="${ROOT%/src}"
shift || true
SRC="$ROOT/src"
LUAU="$HOME/.rokit/bin/luau.exe"
NOTES="${NOTES_BANCS:-/c/Users/ironi/AppData/Local/Claude-Data/claude_pzs8sxrjxfjjc/side-session-notes/local_8069c51a-7fa2-4234-b865-b99cadfc62e3}"
SCENARIOS="${*:-safe safecoupe retour retourcoupe pousse autre}"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
total_checks=0
total_fails=0
for name in $SCENARIOS; do
	OUT="$TMP/run.$name.luau"
	NOTES="$NOTES" bash "$H/assemble.sh" "$SRC" "$H/tests.retour.luau" "$name" > "$OUT"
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
echo "banc vigileretour (vigile qui rentre par fondu après la zone safe) : $total_checks vérification(s), $total_fails échec(s)"
exit $((total_fails > 0))
