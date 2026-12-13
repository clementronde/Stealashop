#!/usr/bin/env bash
# Banc l881 (L-881, retours de Clément du 13/12 après son Play du DEV ; Features.RewardsUnboxTidy / RewardsUnboxTidyDev) :
# récompenses et ouverture du colis propres sur téléphone et PC. Chaque partie passe allumée (le correctif) et coupée (le
# défaut d'avant, constaté) ; sur une base d'avant le correctif, les passes allumées rougissent.
#   rewards-on/off  point 1 : 2e branchement du même UI_Rewards (vrai RewardsController, harnais de playtime7-banc)
#   cadrage         points 2 et 3 : Reveal/CrateFit (recul de la caméra), syncOdds de RevealController, câblage
#   poids-on/off    point 4 : Carry/WeightLabel, poids de repli de BB_Carry dans le cadre (faux Roblox d'a11)
#   ecrans-on/off   points 5 et 6 : NotifyController et OfflineController pendant un masque de scène (harnais d'a50)
# Harnais des notes partagées, retrouvé comme veilmask-banc ; NOTES=<dossier> pour forcer.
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
ROOT="${1:-/c/StealAShop}"; ROOT="${ROOT%/src}"
LABEL="banc l881 (récompenses et ouverture du colis, RewardsUnboxTidy)"
total=0
failed=0
add() {
	local l
	l=$(printf '%s\n' "$1" | grep -E "^  [a-z0-9-]+ : [0-9]+ vérification\(s\), [0-9]+ échec\(s\)$" | tail -1)
	if [ -z "$l" ]; then
		failed=$((failed + 1))
		return
	fi
	total=$((total + $(printf '%s' "$l" | sed -E 's/.*: ([0-9]+) vérification.*/\1/')))
	failed=$((failed + $(printf '%s' "$l" | sed -E 's/.*, ([0-9]+) échec.*/\1/')))
}
for p in on off; do
	out=$(bash "$H/rewards.sh" "$ROOT" "$p" 2>&1); printf '%s\n' "$out"; add "$out"
done
out=$(bash "$H/cadrage.sh" "$ROOT" 2>&1); printf '%s\n' "$out"; add "$out"
for p in on off; do
	out=$(bash "$H/poids.sh" "$ROOT" "$p" 2>&1); printf '%s\n' "$out"; add "$out"
	out=$(bash "$H/ecrans.sh" "$ROOT" "$p" 2>&1); printf '%s\n' "$out"; add "$out"
done
echo "$LABEL : $total vérification(s), $failed échec(s)"
exit $((failed > 0))
