#!/usr/bin/env bash
# Comme storespeed : la src testée est remise aux interrupteurs de main d'avant la sortie (sortie-lot1-banc/coupe.sh).
if [ -z "${SORTIE_LOT1_COUPE:-}" ]; then L1="$(cd "$(dirname "$0")" && pwd)"; while [ ! -f "$L1/sortie-lot1-banc/coupe.sh" ] && [ "$L1" != "/" ]; do L1="$(dirname "$L1")"; done; [ -f "$L1/sortie-lot1-banc/coupe.sh" ] || L1="${NOTES_BANCS:-/c/Users/ironi/AppData/Local/Claude-Data/claude_pzs8sxrjxfjjc/side-session-notes/local_8069c51a-7fa2-4234-b865-b99cadfc62e3}"; exec bash "$L1/sortie-lot1-banc/coupe.sh" "$0" "$@"; fi
# Banc l828 (14/12, L-828 point 2 : filet de chute ; Features.FallSafetyNet / FallSafetyNetDev, AntiCheatService, Config/AntiCheat.FallMinY et
# FallMargin) : vrais AntiCheatService, CarryService… sur le harnais du banc storespeed (chaîne de l795 : a36z, échelle 1, a172, a158, a153).
#   on   interrupteur allumé : sous la limite, remis au dernier point au sol, vivant, une ligne par chute ; rien pendant un Allow, mort, hauteurs voulues ;
#   off  coupé (PROD) : comme avant, le joueur reste sous la limite.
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
if ! grep -q "FallSafetyNet = " "$ROOT/src/shared/Config/Features.luau" 2>/dev/null; then
	echo "banc l828 : SAUTÉ, Features.FallSafetyNet absent (0 vérification(s), 0 échec(s))"
	exit 0
fi
export L828_SCENARIOS="${*:-${L828_SCENARIOS:-on off}}"
exec bash "$NOTES/a198-banc/echelle1.sh" "$H/etape1.sh" repo "$ROOT"
