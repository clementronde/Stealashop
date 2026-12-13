#!/usr/bin/env bash
# Comme storespeed : la src testée est remise aux interrupteurs de main d'avant la sortie (sortie-lot1-banc/coupe.sh).
if [ -z "${SORTIE_LOT1_COUPE:-}" ]; then L1="$(cd "$(dirname "$0")" && pwd)"; while [ ! -f "$L1/sortie-lot1-banc/coupe.sh" ] && [ "$L1" != "/" ]; do L1="$(dirname "$L1")"; done; [ -f "$L1/sortie-lot1-banc/coupe.sh" ] || L1="${NOTES_BANCS:-/c/Users/ironi/AppData/Local/Claude-Data/claude_pzs8sxrjxfjjc/side-session-notes/local_8069c51a-7fa2-4234-b865-b99cadfc62e3}"; exec bash "$L1/sortie-lot1-banc/coupe.sh" "$0" "$@"; fi
# Banc sprintdepart (14/12, Cantin, Play DEV : « les vigiles ne courent pas hyper vite vers nous dès qu'ils commencent à
# nous poursuivre ») : Features.ChaseSprintRestore / ChaseSprintRestoreDev (GuardService._LawSpeed) : le plafond de
# ChaseResumeCalm (Chase.Resume) seulement pendant une reprise. Vrai GuardService._LawSpeed sur un vigile de jour simulé
# (zone 2), voleur qui fuit tout droit à 68,84 studs/s, écart de départ 80 (cas de Cantin, rapport bug-sprint-vigile) ;
# le banc prouve la loi, pas le ressenti (ligne T- pour Cantin).
#   sprint     allumé : ruée au-dessus de la marche + 20, écart ramené à D + 3 avant 4 s ;
#   sprintoff  coupé (PROD) : la loi d'aujourd'hui, plafonnée à la marche, écart jamais réduit (le défaut reproduit) ;
#   reprise    allumé, reprise après capture (resumeCalm) : pas de bond au-dessus de max(base, marche).
#   bash run.sh [racine du dépôt] [scénarios…]   VERBOSE=1 : lignes ok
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
shift || true
if ! grep -q "ChaseSprintRestore = " "$ROOT/src/shared/Config/Features.luau" 2>/dev/null; then
	echo "banc sprintdepart : SAUTÉ, Features.ChaseSprintRestore absent (0 vérification(s), 0 échec(s))"
	exit 0
fi
export SPRINT_SCENARIOS="${*:-${SPRINT_SCENARIOS:-sprint sprintoff reprise}}"
exec bash "$NOTES/a198-banc/echelle1.sh" "$H/etape1.sh" repo "$ROOT"
