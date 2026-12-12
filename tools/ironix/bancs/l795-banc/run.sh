#!/usr/bin/env bash
# Comme storespeed : la src testée est remise aux interrupteurs de main d'avant la sortie (sortie-lot1-banc/coupe.sh).
if [ -z "${SORTIE_LOT1_COUPE:-}" ]; then L1="$(cd "$(dirname "$0")" && pwd)"; while [ ! -f "$L1/sortie-lot1-banc/coupe.sh" ] && [ "$L1" != "/" ]; do L1="$(dirname "$L1")"; done; [ -f "$L1/sortie-lot1-banc/coupe.sh" ] || L1="${NOTES_BANCS:-/c/Users/ironi/AppData/Local/Claude-Data/claude_pzs8sxrjxfjjc/side-session-notes/local_8069c51a-7fa2-4234-b865-b99cadfc62e3}"; exec bash "$L1/sortie-lot1-banc/coupe.sh" "$0" "$@"; fi
# Banc l795 (12/12, L-795 point 1 : vigile qui court dans un magasin PNJ à la vitesse que le magasin impose au joueur ;
# Features.GuardStoreSpeedMatch / GuardStoreSpeedMatchDev, Guard/StoreSpeed.Match, GuardService._StoreCap) : vrais
# StatsService, GuardService… sur le harnais du banc storespeed (a426-banc/autres-bancs/a36z, même chaîne : échelle 1
# d'a198, tapis d'a180, correctifs a172 et a158, GuardChaseV2 coupé d'a153).
#   match     interrupteur allumé : vigile lui-même dans le magasin, joueur dehors : au plus SafeZoneSpeed.WalkSpeed ;
#             sorti : sa vitesse du code ; calcul pur, vigile simulé (nuit, sans cible, dehors : rien) ;
#   matchoff  coupé (PROD) : comme avant, le vigile dépasse la vitesse du magasin dans le magasin.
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
if ! grep -q "GuardStoreSpeedMatch = " "$ROOT/src/shared/Config/Features.luau" 2>/dev/null; then
	echo "banc l795 : SAUTÉ, Features.GuardStoreSpeedMatch absent (0 vérification(s), 0 échec(s))"
	exit 0
fi
export L795_SCENARIOS="${*:-${L795_SCENARIOS:-match matchoff}}"
exec bash "$NOTES/a198-banc/echelle1.sh" "$H/etape1.sh" repo "$ROOT"
