#!/usr/bin/env bash
# Banc quest-retry (audit 13/12, E9 ; Features.QuestClaimRetry / QuestClaimRetryDev) : QuestService, réclamation dont le don
# lève une erreur. Harnais du banc a266 (notes/a266-banc : setup266) sur celui d'a53.
#   on   QuestClaimRetry allumé : profil inchangé = quête pas notée, joueur prévenu, 2e CLAIM donne ; don passé en partie : noté ;
#   off  coupé : noté réclamé quand même, comme avant.
#   bash run.sh [racine du dépôt]
set -u
ME="$(cd "$(dirname "$0")" && pwd)"
A="$ME/../notes/a266-banc"
B="$ME/../notes/a150-banc/autres-bancs/a53-banc"
ROOT="${1:-/c/StealAShop}"
ROOT="${ROOT%/src}"
LUAU="$HOME/.rokit/bin/luau.exe"
LABEL="banc quest-retry (réclamation de quête, don en erreur)"
if ! grep -q "QuestClaimRetry" "$ROOT/src/shared/Config/Features.luau" 2>/dev/null; then
	echo "$LABEL : SAUTÉ, QuestClaimRetry pas encore fusionné : 0 vérification(s), 0 échec(s)"
	exit 0
fi
FILES="shared server/Services/QuestService.luau server/Services/WheelService.luau server/Services/Prize server/Services/RewardService.luau server/Services/InventoryService.luau server/Services/IndexService.luau server/Services/MonetizationService.luau server/Services/DataService.luau server/Services/DisplayService.luau server/Services/PlotService.luau server/Services/TrainingService.luau server/Services/UnboxService.luau server/Services/StatsService.luau server/Services/ToolService.luau server/Services/ShopService.luau client/Controllers/RewardsController.luau client/Controllers/QuestController.luau client/Controllers/WheelController.luau client/Controllers/UI client/Controllers/UnboxController.luau client/Controllers/InventoryController.luau client/Controllers/Unbox"
total=0; fails=0
for SCEN in on off; do
	TMP="$(mktemp -d)"
	SRC="$ROOT/src"
	if grep -q "ShelfOpen = true" "$SRC/shared/Config/Features.luau"; then
		cp -r "$SRC" "$TMP/src"; sed -i 's/ShelfOpen = true,/ShelfOpen = false,/' "$TMP/src/shared/Config/Features.luau"; SRC="$TMP/src"
	fi
	OUT="$TMP/run.luau"
	{
		echo "SCENARIO = \"$SCEN\""; if [ "${VERBOSE:-}" = "1" ]; then echo "VERBOSE = true"; fi
		cat "$B/stubs.luau" "$B/ext29.luau" "$B/ext38.luau" "$B/ext46.luau" "$B/stub-anticheat.luau" "$B/ext51.luau" "$B/ext53.luau"
		(cd "$SRC" && find $FILES -name '*.luau' | sort) | awk -v root="$SRC" '{ f = $0; p = root "/" f; rs = RS; RS = "^$"; c = ""; getline c < p; close(p); RS = rs; gsub(/\r/, "", c); printf "SOURCES[\"%s\"] = [==========[\n%s\n]==========]\n", f, c }'
		cat "$B/features.luau" "$B/setup51.luau" "$B/setup53.luau" "$A/setup266.luau" "$ME/tests.luau"
	} > "$OUT"
	# Le fichier fait foi pour QuestClaimRetry (false en PROD) : le scénario fixe sa valeur.
	if [ "$SCEN" = on ]; then
		sed -i -E "s/^(\t)QuestClaimRetry = false,/\1QuestClaimRetry = true,/" "$OUT"
	else
		sed -i -E -e "s/^(\t)QuestClaimRetry = true,/\1QuestClaimRetry = false,/" -e "s/^(\t)QuestClaimRetryDev = true,/\1QuestClaimRetryDev = false,/" "$OUT"
	fi
	out=$("$LUAU" "$(cygpath -w "$OUT")" 2>&1)
	rm -rf "$TMP"
	if [ "${VERBOSE:-}" = "1" ]; then printf '%s\n' "$out"; else printf '%s\n' "$out" | grep -E "ÉCHEC|ERREUR|error" | head -30; fi
	line=$(printf '%s\n' "$out" | grep -E "^scénario .* : [0-9]+ vérification\(s\), [0-9]+ échec\(s\)$" | tail -1)
	if [ -z "$line" ]; then printf '%s\n' "$out" | tail -20; echo "  quest-retry-$SCEN : 0 contrôles, 1 raté(s)"; fails=$((fails + 1)); continue; fi
	c=$(printf '%s' "$line" | sed -E 's/.* : ([0-9]+) vérification.*/\1/'); f=$(printf '%s' "$line" | sed -E 's/.*, ([0-9]+) échec.*/\1/')
	echo "  quest-retry-$SCEN : $c contrôles, $f raté(s)"
	total=$((total + c)); fails=$((fails + f))
done
echo "$LABEL : $total vérification(s), $fails échec(s)"
exit $((fails > 0))
