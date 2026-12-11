#!/usr/bin/env bash
# devprod (11/12, DEV = PROD, Cantin) : ce banc suppose les interrupteurs de main d'avant l'alignement ; il tourne sur une copie de src où le relevé tools/ironix/sortie-v1-candidate.changements.tsv est remis à main (sortie-lot1-banc/coupe.sh) ; arbre sans relevé : tel quel.
if [ -z "${SORTIE_LOT1_COUPE:-}" ]; then L1="$(cd "$(dirname "$0")" && pwd)"; while [ ! -f "$L1/sortie-lot1-banc/coupe.sh" ] && [ "$L1" != "/" ]; do L1="$(dirname "$L1")"; done; [ -f "$L1/sortie-lot1-banc/coupe.sh" ] || L1="${NOTES_BANCS:-/c/Users/ironi/AppData/Local/Claude-Data/claude_pzs8sxrjxfjjc/side-session-notes/local_8069c51a-7fa2-4234-b865-b99cadfc62e3}"; exec bash "$L1/sortie-lot1-banc/coupe.sh" "$0" "$@"; fi
# Banc displaybestfloor (Cantin, 11/12, jeu public : « Display best » prend aussi les objets posés au sol déverrouillés ;
# Features.DisplayBestFloor / DisplayBestFloorDev, DisplayService.EquipBest, UnboxService.TakeUnlockedFloorItem) :
# scénario « place » du banc a105 (même chaîne qu'etagepose : f102-bancs/corrige.sh + patches/a105.pl), puis ajoute.pl
# (ce dossier) par un faux luau.exe de plus : interrupteur posé avant le démarrage du serveur, tests.luau collé avant
# summary("scénario place"). Modes : on (DisplayBestFloor allumé) et off (les deux coupés) ; off.sh : mode off (entrée à part, pour tenir dans le délai du lanceur).
#   - on  : au sol verrouillé jamais pris (même si la liste d'UnboxService le donnait) ; au sol déverrouillé meilleur :
#           repris (antivol, heure et place au sol retirés, modèle parti) puis exposé une seule fois, le moins bon des
#           exposés va dans la réserve, rien de perdu (présentoirs pleins) ; au sol déverrouillé moins bon : reste au sol ;
#           reprise refusée : reste au sol, rien ne bouge ; profil relu : exposé, jamais revenu au sol.
#   - off : comme avant : le sol est ignoré.
#   bash run.sh [racine du dépôt]
set -u
D="$(cd "$(dirname "$0")" && pwd)"
NOTES="${NOTES_BANCS:-/c/Users/ironi/AppData/Local/Claude-Data/claude_pzs8sxrjxfjjc/side-session-notes/local_8069c51a-7fa2-4234-b865-b99cadfc62e3}"
ROOT="${1:-/c/StealAShop}"
ROOT="${ROOT%/src}"
REAL_HOME="$HOME"
T="$(mktemp -d)"
trap 'rm -rf "${T:?}"' EXIT
mkdir -p "$T/.rokit/bin"
# Faux luau.exe : ajoute.pl sur le fichier assemblé (déjà corrigé par f102), puis le luau.exe d'avant.
{
	echo '#!/usr/bin/env bash'
	echo 'f="$(cygpath -u "$1")"'
	echo "NOTES_BANCS=\"$NOTES\" perl \"$D/ajoute.pl\" \"\$f\" > \"\$f.dbf\" && mv \"\$f.dbf\" \"\$f\" || { echo \"ÉCHEC displaybestfloor : ajoute.pl pas appliqué : 0 vérification(s), 1 échec(s)\"; exit 1; }"
	echo "exec \"$REAL_HOME/.rokit/bin/luau.exe\" \"\$@\""
} > "$T/.rokit/bin/luau.exe"
chmod +x "$T/.rokit/bin/luau.exe"
tc=0; tf=0
for mode in ${DBF_MODES:-on}; do
	out=$(DBF_MODE=$mode HOME="$T" bash "$NOTES/f102-bancs/corrige.sh" "$ROOT" "f102-bancs/patches/a105.pl" bash "$NOTES/f101-bancs/a105/run.sh" "$ROOT" place 2>&1)
	printf '%s\n' "$out" | grep -E "ÉCHEC|ERREUR|error|Error" | sed "s/^/[$mode] /" || true
	if [ "${VERBOSE:-}" = "1" ]; then printf '%s\n' "$out" | sed "s/^/[$mode] /"; fi
	line=$(printf '%s\n' "$out" | grep -oE "^banc a105 .*: [0-9]+ vérification\(s\), [0-9]+ échec\(s\)$" | tail -1)
	if [ -z "$line" ]; then
		printf '%s\n' "$out" | tail -20 | sed "s/^/[$mode] /"
		echo "[$mode] arrêté avant la fin"
		tf=$((tf + 1))
		continue
	fi
	c=$(printf '%s' "$line" | sed -E 's/.*: ([0-9]+) vérification.*/\1/')
	f=$(printf '%s' "$line" | sed -E 's/.*, ([0-9]+) échec.*/\1/')
	echo "[$mode] $c vérification(s), $f échec(s)"
	tc=$((tc + c)); tf=$((tf + f))
done
echo "banc displaybestfloor (Display best et objets au sol déverrouillés, ${DBF_MODES:-on}) : $tc vérification(s), $tf échec(s)"
exit $((tf > 0))
