#!/usr/bin/env bash
# sortie-lot1 (09/12) : comme vigile0812-banc, ce banc tourne sur une copie de src où les interrupteurs du relevé tools/ironix/sortie-v1-candidate.changements.tsv sont remis à main (sortie-lot1-banc/coupe.sh) ; arbre sans relevé : tel quel.
if [ -z "${SORTIE_LOT1_COUPE:-}" ]; then L1="$(cd "$(dirname "$0")" && pwd)"; while [ ! -f "$L1/sortie-lot1-banc/coupe.sh" ] && [ "$L1" != "/" ]; do L1="$(dirname "$L1")"; done; [ -f "$L1/sortie-lot1-banc/coupe.sh" ] || L1="${NOTES_BANCS:-/c/Users/ironi/AppData/Local/Claude-Data/claude_pzs8sxrjxfjjc/side-session-notes/local_8069c51a-7fa2-4234-b865-b99cadfc62e3}"; exec bash "$L1/sortie-lot1-banc/coupe.sh" "$0" "$@"; fi
# Banc l806 (Clément 12/12, L-806 ; Features.GuardBlindDuringUnbox, Guard/UnboxBlind) : pendant l'ouverture d'un colis
# (attribut RevealProtected du Player), le vigile de ronde ne repère pas le joueur, le lâche s'il le suivait, courait vers lui
# ou le cherchait, et reprend sa ronde ; après l'ouverture, il le repère et l'attrape. Harnais du banc vigile0812 (vrai
# GuardService, ronde, alerte, braquage sous surveillance, trot, course, recherche, signes V2) : assemble.sh.
#   calcul               Config du fichier (PROD et DEV allumés depuis 4af4d394, 13/12), Guard/UnboxBlind allumé (bancs : jeu PROD)
#   course / coursecoupe       repéré, il court vers lui ; l'ouverture commence : allumé, lâché tout de suite, ronde, ni
#                              recherche ni capture ; après l'ouverture : repéré et attrapé. Coupé : il va à sa place (le
#                              comportement d'aujourd'hui, celui de Clément)
#   recherche / recherchecoupe recherche en cours (perdu derrière une étagère), l'ouverture commence : allumé, recherche
#                              arrêtée ; coupé : il arrive à sa place et y cherche
#   poursuite / poursuitecoupe poursuite déjà lancée (ChaseIntruder) : figé pendant l'ouverture, puis reprise (inchangé)
# « …coupe » : GuardBlindDuringUnbox (PROD) remis à false par le banc dans sa copie des sources (pre806.luau ; le code d avant). « SAUTÉ » sans Guard/UnboxBlind (arbre d'avant).
#   bash run.sh [racine du dépôt] [scénarios…]   VERBOSE=1 : sortie complète
set -u
H="$(cd "$(dirname "$0")" && pwd)"
ROOT="${1:-/c/StealAShop}"
ROOT="${ROOT%/src}"
shift || true
SRC="$ROOT/src"
LUAU="$HOME/.rokit/bin/luau.exe"
NOTES="${NOTES_BANCS:-/c/Users/ironi/AppData/Local/Claude-Data/claude_pzs8sxrjxfjjc/side-session-notes/local_8069c51a-7fa2-4234-b865-b99cadfc62e3}"
SCENARIOS="${*:-calcul course coursecoupe recherche recherchecoupe poursuite poursuitecoupe}"
if [ ! -f "$SRC/server/Services/Guard/UnboxBlind.luau" ]; then
	echo "banc l806 : SAUTÉ, arbre d avant Guard/UnboxBlind (0 vérification(s), 0 échec(s))"
	exit 0
fi
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
total_checks=0
total_fails=0
for name in $SCENARIOS; do
	OUT="$TMP/run.$name.luau"
	NOTES="$NOTES" bash "$H/assemble.sh" "$SRC" "$H/tests.l806.luau" "$name" > "$OUT"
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
echo "banc l806 (vigile aveugle pendant l'ouverture d'un colis) : $total_checks vérification(s), $total_fails échec(s)"
exit $((total_fails > 0))
