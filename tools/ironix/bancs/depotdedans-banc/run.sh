#!/usr/bin/env bash
# devprod (11/12, DEV = PROD, Cantin) : ce banc suppose les interrupteurs de main d'avant l'alignement ; il tourne sur une copie de src où le relevé tools/ironix/sortie-v1-candidate.changements.tsv est remis à main (sortie-lot1-banc/coupe.sh) ; arbre sans relevé : tel quel.
if [ -z "${SORTIE_LOT1_COUPE:-}" ]; then L1="$(cd "$(dirname "$0")" && pwd)"; while [ ! -f "$L1/sortie-lot1-banc/coupe.sh" ] && [ "$L1" != "/" ]; do L1="$(dirname "$L1")"; done; [ -f "$L1/sortie-lot1-banc/coupe.sh" ] || L1="${NOTES_BANCS:-/c/Users/ironi/AppData/Local/Claude-Data/claude_pzs8sxrjxfjjc/side-session-notes/local_8069c51a-7fa2-4234-b865-b99cadfc62e3}"; exec bash "$L1/sortie-lot1-banc/coupe.sh" "$0" "$@"; fi
# Banc depotdedans (11/12, Cantin, jeu public : un voleur derrière sa boutique y déposait l'objet volé sans y entrer).
# Vrais Config/DeepFreeze, Config/ShopGrowth, Config/Features, Config/LiveFeatures, Shared/ShopInside, PvP/DepositInside
# et la fonction depositAllowed de PvPService (extraite du fichier) ; géométrie relevée dans la place DEV (Bounds,
# DepositZone, mur du fond, étage). Derrière la boutique : pas de dépôt ; dedans et à l'étage : dépôt ; interrupteur
# coupé : la règle d'avant. Échoue avant le correctif (PvP/DepositInside absent).
# Usage : bash run.sh <racine du dépôt>
set -u
H="$(cd "$(dirname "$0")" && pwd)"
ROOT="${1:-/c/StealAShop}"
ROOT="${ROOT%/src}"
LUAU="$HOME/.rokit/bin/luau.exe"
D="$(mktemp -d)"
trap 'rm -rf "${D:?}"' EXIT
OUT="$D/depotdedans.luau"
{
	if [ "${VERBOSE:-}" = "1" ]; then echo "VERBOSE = true"; else echo "VERBOSE = false"; fi
	echo "SOURCES = {}"
	for f in shared/Config/DeepFreeze.luau shared/Config/ShopGrowth.luau shared/Config/Features.luau shared/Config/LiveFeatures.luau shared/ShopInside.luau server/Services/PvP/DepositInside.luau server/Services/PvPService.luau; do
		printf 'SOURCES["%s"] = [==========[\n' "$f"
		if [ -f "$ROOT/src/$f" ]; then tr -d '\r' < "$ROOT/src/$f"; fi
		printf '\n]==========]\n'
	done
	tr -d '\r' < "$H/tests.luau"
} > "$OUT"
out=$("$LUAU" "$(cygpath -w "$OUT")" 2>&1)
if [ "${VERBOSE:-}" = "1" ]; then printf '%s\n' "$out"; else printf '%s\n' "$out" | grep -E "ÉCHEC|ERREUR|INFO|error|Error" || true; fi
line=$(printf '%s\n' "$out" | grep -E "^banc depotdedans : [0-9]+ vérification\(s\), [0-9]+ échec\(s\)$" | tail -1)
if [ -z "$line" ]; then printf '%s\n' "$out" | tail -25; echo "banc depotdedans : arrêté avant la fin : 0 vérification(s), 1 échec(s)"; exit 1; fi
echo "$line"
f=$(printf '%s' "$line" | sed -E 's/.*, ([0-9]+) échec.*/\1/')
exit $((f > 0))
