#!/usr/bin/env bash
# Banc likes (Clément 14/12, Features.ShopLikes / ShopLikesDev) : like d'une boutique de joueur près de son socle BEST ITEM.
# Vrais DataService, PlotService, ShopLikeService, ShopLikeController, Net (Definitions, Validate) et Config/ShopLikes sur le
# faux ProfileStore du harnais a53 (notes partagées, NOTES=<dossier> pour forcer). Deux passes :
#   allumé (ShopLikes = true)                  : tests.luau, partie « allumé » ;
#   coupé  (ShopLikes = false, ShopLikesDev = false) : tests.luau, partie « coupé » (aucune donnée écrite, aucune invite).
#   bash run.sh [racine du dépôt]      VERBOSE=1 : sortie complète
set -u
ME="$(cd "$(dirname "$0")" && pwd)"
if [ -z "${NOTES:-}" ]; then
	BASE="${LOCALAPPDATA:-$HOME/AppData/Local}"
	command -v cygpath >/dev/null 2>&1 && BASE="$(cygpath -u "$BASE")"
	NOTES="$BASE/Claude-Data/claude_pzs8sxrjxfjjc/side-session-notes/local_8069c51a-7fa2-4234-b865-b99cadfc62e3"
	for d in "$BASE"/Claude-Data/*/side-session-notes/local_8069c51a-7fa2-4234-b865-b99cadfc62e3; do
		[ -d "$d" ] && { NOTES="$d"; break; }
	done
fi
ROOT="${1:-/c/StealAShop}"
ROOT="${ROOT%/src}"
SRC="$ROOT/src"
LUAU="$HOME/.rokit/bin/luau.exe"
LABEL="banc likes (like des boutiques)"
if [ ! -f "$SRC/server/Services/ShopLikeService.luau" ]; then
	echo "$LABEL : SAUTÉ, pas de ShopLikeService dans $ROOT : 0 vérification(s), 0 échec(s)"
	exit 0
fi
B="$NOTES/a150-banc/autres-bancs/a53-banc"
H266="$NOTES/a166-banc"
TMP="$(mktemp -d)"; trap 'rm -rf "$TMP"' EXIT
FILES="shared server/Services/DataService.luau server/Services/ShopLikeService.luau server/Services/DisplayService.luau server/Services/PlotService.luau server/Services/InventoryService.luau server/Services/IndexService.luau server/Services/MonetizationService.luau server/Services/RewardService.luau server/Services/TrainingService.luau server/Services/UnboxService.luau server/Services/StatsService.luau server/Services/ToolService.luau server/Services/ShopService.luau client/Controllers/ShopLikeController.luau client/Controllers/RewardsController.luau client/Controllers/UI client/Controllers/UnboxController.luau client/Controllers/InventoryController.luau client/Controllers/Unbox"
total=0; failed=0
for PASS in on off; do
	OUT="$TMP/run-$PASS.luau"
	{
		if [ "${VERBOSE:-}" = "1" ]; then echo "VERBOSE = true"; fi
		cat "$B/stubs.luau" "$B/ext29.luau" "$B/ext38.luau" "$B/ext46.luau" "$B/stub-anticheat.luau" "$B/ext51.luau" "$B/ext53.luau"
		(cd "$SRC" && find $FILES -name '*.luau' | sort) | awk -v root="$SRC" '{ f = $0; p = root "/" f; rs = RS; RS = "^$"; c = ""; getline c < p; close(p); RS = rs; gsub(/\r/, "", c); printf "SOURCES[\"%s\"] = [==========[\n%s\n]==========]\n", f, c }'
		cat "$B/features.luau"
		echo "PASS = \"$PASS\""
		if [ "$PASS" = "on" ]; then
			echo 'setFeature("ShopLikes", true)'
		else
			echo 'setFeature("ShopLikes", false)'
			echo 'setFeature("ShopLikesDev", false)'
		fi
		cat "$B/setup51.luau" "$B/setup53.luau" "$H266/setup166.luau"
		tr -d '\r' < "$ME/tests.luau"
	} > "$OUT"
	out=$("$LUAU" "$(cygpath -w "$OUT")" 2>&1)
	if [ "${VERBOSE:-}" = "1" ]; then printf '%s\n' "$out"; else printf '%s\n' "$out" | grep -E "ÉCHEC|ERREUR|error" | head -30; fi
	line=$(printf '%s\n' "$out" | grep -E "^scénario likes $PASS : [0-9]+ vérification\(s\), [0-9]+ échec\(s\)$" | tail -1)
	if [ -z "$line" ]; then
		printf '%s\n' "$out" | tail -25
		echo "$LABEL : passe $PASS arrêtée avant la fin : 0 vérification(s), 1 échec(s)"
		exit 1
	fi
	echo "$line"
	c=$(printf '%s' "$line" | sed -E 's/.* : ([0-9]+) vérification.*/\1/'); f=$(printf '%s' "$line" | sed -E 's/.*, ([0-9]+) échec.*/\1/')
	total=$((total + c)); failed=$((failed + f))
done
echo "$LABEL : $total vérification(s), $failed échec(s)"
exit $((failed > 0))
