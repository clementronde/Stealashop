#!/usr/bin/env bash
# L-795 point 2 (12/12) : mesure du ×3 Luck de l'admin abuse sur les caisses de rayon (aucun changement de code). Charge les
# vrais Config/DeepFreeze, Features, Rarities, ShelfOpen et ShelfBoxes du dépôt, tire N caisses de rayon par zone (rareté
# du colis dans ZoneOdds, ×N dans ShelfOpen.LuckTable, × AdminAbuseShelfLuck 1 ou 3, contenu par ShelfBoxes.ContentWeights
# limité à la zone, comme StoreHeistService.drawItemRarity), avec le calcul exact à côté, puis la V0 « A » (×3 aussi sur
# la rareté des colis mis en rayon, comme la Server Luck).
#   bash luck.sh [racine du dépôt] [N tirages par ligne, défaut 100000]
set -u
H="$(cd "$(dirname "$0")" && pwd)"
ROOT="${1:-/c/StealAShop}"
ROOT="${ROOT%/src}"
N="${2:-100000}"
TMP="$(mktemp -d)"; trap 'rm -rf "$TMP"' EXIT
{
	echo "--!nocheck"
	echo "N_DRAWS = $N"
	echo "SOURCES = {}"
	for f in shared/Config/DeepFreeze.luau shared/Config/Features.luau shared/Config/Rarities.luau shared/Config/ShelfOpen.luau shared/Config/ShelfBoxes.luau; do
		printf 'SOURCES["%s"] = [==========[\n' "$f"
		tr -d '\r' < "$ROOT/src/$f"
		printf '\n]==========]\n'
	done
	tr -d '\r' < "$H/luck.luau"
} > "$TMP/luck.luau"
"$HOME/.rokit/bin/luau.exe" "$(cygpath -w "$TMP/luck.luau")"
