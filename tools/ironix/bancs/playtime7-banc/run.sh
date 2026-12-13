#!/usr/bin/env bash
# tri26 (13/12) : 4af4d394 (consigne de Cantin du 13/12, T-770) allume PlaytimeFixedItem en PROD (L-788 : case de 60 min = objet fixe, plus de colis de la zone suivante) ; ce banc joue le palier d avant : PlaytimeFixedItem coupé sur la copie de src (COUPE_EXTRA de sortie-lot1-banc/coupe.sh), cause vérifiée seule (lancement 20261213-142056-656bc312 ; PlaytimePolish seul : rouge, 20261213-142120). Nouvelle règle : banc l788. Copie d avant : <entrée>.avant-tri26
export COUPE_EXTRA="${COUPE_EXTRA:-} PlaytimeFixedItem=false"
# devprod (11/12, DEV = PROD, Cantin) : ce banc suppose les interrupteurs de main d'avant l'alignement ; il tourne sur une copie de src où le relevé tools/ironix/sortie-v1-candidate.changements.tsv est remis à main (sortie-lot1-banc/coupe.sh) ; arbre sans relevé : tel quel.
if [ -z "${SORTIE_LOT1_COUPE:-}" ]; then L1="$(cd "$(dirname "$0")" && pwd)"; while [ ! -f "$L1/sortie-lot1-banc/coupe.sh" ] && [ "$L1" != "/" ]; do L1="$(dirname "$L1")"; done; [ -f "$L1/sortie-lot1-banc/coupe.sh" ] || L1="${NOTES_BANCS:-/c/Users/ironi/AppData/Local/Claude-Data/claude_pzs8sxrjxfjjc/side-session-notes/local_8069c51a-7fa2-4234-b865-b99cadfc62e3}"; exec bash "$L1/sortie-lot1-banc/coupe.sh" "$0" "$@"; fi
# Banc hors Studio de L-732 / L-741 (11/12, Cantin ; Features.Playtime7 / Playtime7Dev) : sept paliers de temps de jeu
# (5, 10, 15, 20, 30, 45, 60 min) au lieu de quatre.
#   rewards-on    sept paliers : table, gains, un don par palier et par jour, trop tôt refusé, profil de l'ancienne table
#                 (4 paliers pris) sans doublon ni palier perdu, lendemain, écran UI_Rewards (cases d'exemple incomplètes ignorées,
#                 cases complètes posées à leur place) ;
#   rewards-off   interrupteur coupé : les 4 paliers d'avant exactement (5, 15, 30, 60), PlaytimeV2 sans effet ;
#   rewards-prod  interrupteurs du fichier (PROD) : idem coupé.
# Harnais des notes partagées, retrouvé comme j2j7-banc ; NOTES=<dossier> pour forcer.
#   bash run.sh [racine du dépôt]      VERBOSE=1 : sortie complète
set -u
H="$(cd "$(dirname "$0")" && pwd)"
if [ -z "${NOTES:-}" ]; then
	BASE="${LOCALAPPDATA:-$HOME/AppData/Local}"
	command -v cygpath >/dev/null 2>&1 && BASE="$(cygpath -u "$BASE")"
	NOTES="$BASE/Claude-Data/claude_pzs8sxrjxfjjc/side-session-notes/local_8069c51a-7fa2-4234-b865-b99cadfc62e3"
	for d in "$BASE"/Claude-Data/*/side-session-notes/local_8069c51a-7fa2-4234-b865-b99cadfc62e3; do
		[ -d "$d" ] && { NOTES="$d"; break; }
	done
fi
export NOTES
ROOT="${1:-/c/StealAShop}"
ROOT="${ROOT%/src}"
LABEL="banc playtime7 (L-732 : sept paliers de temps de jeu)"
if ! grep -q "Playtime7" "$ROOT/src/shared/Config/Features.luau" 2>/dev/null; then
	echo "$LABEL : SAUTÉ, pas encore fusionné : 0 vérification(s), 0 échec(s)"
	exit 0
fi
total_checks=0
total_fails=0
add() {
	local l
	l=$(printf '%s\n' "$1" | grep -E "^  [a-z0-9-]+ : [0-9]+ contrôles, [0-9]+ raté\(s\)$" | tail -1)
	if [ -z "$l" ]; then
		total_fails=$((total_fails + 1))
		return
	fi
	total_checks=$((total_checks + $(printf '%s' "$l" | sed -E 's/.*: ([0-9]+) contrôles.*/\1/')))
	total_fails=$((total_fails + $(printf '%s' "$l" | sed -E 's/.*, ([0-9]+) raté.*/\1/')))
}
for s in on onfull off prod; do
	out=$(bash "$H/rewards.sh" "$ROOT" "$s" 2>&1)
	printf '%s\n' "$out"
	add "$out"
done
echo "$LABEL : $total_checks vérification(s), $total_fails échec(s)"
exit $((total_fails > 0))
