#!/usr/bin/env bash
# sortie-lot1 (09/12) : comme vigile0812-banc, ce banc (comme vol-simple-banc, dont il prend le harnais) tourne sur une copie de src où les interrupteurs du relevé tools/ironix/sortie-v1-candidate.changements.tsv sont remis à main (sortie-lot1-banc/coupe.sh) ; arbre sans relevé : tel quel.
if [ -z "${SORTIE_LOT1_COUPE:-}" ]; then L1="$(cd "$(dirname "$0")" && pwd)"; while [ ! -f "$L1/sortie-lot1-banc/coupe.sh" ] && [ "$L1" != "/" ]; do L1="$(dirname "$L1")"; done; [ -f "$L1/sortie-lot1-banc/coupe.sh" ] || L1="${NOTES_BANCS:-/c/Users/ironi/AppData/Local/Claude-Data/claude_pzs8sxrjxfjjc/side-session-notes/local_8069c51a-7fa2-4234-b865-b99cadfc62e3}"; exec bash "$L1/sortie-lot1-banc/coupe.sh" "$0" "$@"; fi
# Banc vigile-vitre (Cantin 17/12 tard : « quand on casse la vitrine, le vigile ne doit plus regarder vers la vitrine qui est
# cassée, il doit continuer sa ronde comme d'habitude » ; Features.GuardRoundPastGlass, Guard/GlassMark.PastGlass, pause de la
# ronde dans GuardService.patrolStep). Harnais de vol-simple-banc (vrai GuardService ; assemble.sh), magasin en zone 2 :
#   pause        allumé, vitrine cassée : aucune pause tournée vers la vitrine, il regarde là où il repart
#   intacte      allumé, vitrine intacte : la pause regarde la vitrine (ronde d'avant)
#   pausecoupe   valeur du fichier (PROD false ; le jeu du banc n'est pas DEV), vitrine cassée : la pause regarde la
#                vitrine (le symptôme : ce scénario est l'ancien code)
# Puis : même trajet (points de pause) dans pause et intacte (la casse ne change pas la ronde).
#   bash run.sh [racine du dépôt] [scénarios…]   VERBOSE=1 : sortie complète
set -u
H="$(cd "$(dirname "$0")" && pwd)"
ROOT="${1:-/c/StealAShop}"
ROOT="${ROOT%/src}"
shift || true
SRC="$ROOT/src"
LUAU="$HOME/.rokit/bin/luau.exe"
NOTES="${NOTES_BANCS:-/c/Users/ironi/AppData/Local/Claude-Data/claude_pzs8sxrjxfjjc/side-session-notes/local_8069c51a-7fa2-4234-b865-b99cadfc62e3}"
SCENARIOS="${*:-pause intacte pausecoupe}"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
total_checks=0
total_fails=0
for name in $SCENARIOS; do
	OUT="$TMP/run.$name.luau"
	NOTES="$NOTES" bash "$H/assemble.sh" "$SRC" "$H/tests.vitre.luau" "$name" > "$OUT"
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
	printf '%s\n' "$out" | grep -E "^  mesure trajet" > "$TMP/trajet.$name" || true
	c=$(printf '%s' "$line" | grep -oE "[0-9]+ vérification" | grep -oE "[0-9]+")
	f=$(printf '%s' "$line" | grep -oE "[0-9]+ échec" | grep -oE "[0-9]+")
	echo "  $name : $c contrôles, $f raté(s)"
	total_checks=$((total_checks + c))
	total_fails=$((total_fails + f))
done
if [ -s "$TMP/trajet.pause" ] && [ -s "$TMP/trajet.intacte" ]; then
	total_checks=$((total_checks + 1))
	if cmp -s "$TMP/trajet.pause" "$TMP/trajet.intacte"; then
		echo "  ok   R1 même trajet de ronde, vitrine cassée ou intacte"
	else
		echo "  ÉCHEC R1 trajet de ronde changé par la casse"
		total_fails=$((total_fails + 1))
	fi
fi
echo "banc vigile-vitre (pause de la ronde, vitrine cassée) : $total_checks vérification(s), $total_fails échec(s)"
[ "$total_fails" -eq 0 ]
