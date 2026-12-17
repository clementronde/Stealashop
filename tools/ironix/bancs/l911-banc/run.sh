#!/usr/bin/env bash
# Banc l911 (15/12, L-911 : pub récompensée du tapis, Features.TreadmillAd ; attente de la pub de chargement,
# Features.PreRollWait) : vrais MonetizationService, DataService, TrainingService, AdRewardService et TreadmillAdController
# sur le faux Roblox d'a53 (comme l807), faux AdService et UserInputService dans tests.luau.
#   on       TreadmillAd et PreRollWait allumés, produit de la pub 9911, boutique Robux allumée ;
#   shopoff  la même chose, boutique Robux coupée ;
#   noid     les deux allumés, produit à 0 ;
#   off      les deux coupés (passe « comme avant »), produit 9911.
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
LABEL="banc l911 (pub du tapis, pub de chargement)"
if ! grep -q "TreadmillAd = " "$SRC/shared/Config/Features.luau" 2>/dev/null; then
	echo "$LABEL : SAUTÉ, pas de Features.TreadmillAd : 0 vérification(s), 0 échec(s)"
	exit 0
fi
P584="$NOTES/a584-banc"
B53="$NOTES/a150-banc/autres-bancs/a53-banc"
H266="$NOTES/a266-banc"
TMP="$(mktemp -d)"; trap 'rm -rf "$TMP"' EXIT
total=0
failed=0
run() { # run <étiquette> <fichier assemblé>
	local label="$1" file="$2" out line c f
	out=$("$LUAU" "$(cygpath -w "$file")" 2>&1)
	line=$(printf '%s\n' "$out" | grep -oE "[0-9]+ vérification\(s\), [0-9]+ échec\(s\)$" | tail -1)
	if [ -z "$line" ]; then
		printf '%s\n' "$out" | tail -25 | sed "s/^/[$label] /"
		echo "  $label : arrêté avant la fin (erreur ci-dessus)"
		failed=$((failed + 1))
		return
	fi
	if [ "${VERBOSE:-}" = "1" ]; then printf '%s\n' "$out"; else printf '%s\n' "$out" | grep -E "ÉCHEC|ERREUR|attempt to" | sed "s/^/[$label] /" | head -40 || true; fi
	c=$(printf '%s' "$line" | sed -E 's/^([0-9]+) vérif.*/\1/')
	f=$(printf '%s' "$line" | sed -E 's/.*, ([0-9]+) échec.*/\1/')
	echo "  $label : $c vérification(s), $f échec(s)"
	total=$((total + c))
	failed=$((failed + f))
}
sources() { # sources <racine src> <liste de chemins sous src>
	(cd "$1" && find $2 -name '*.luau' | sort) | awk -v root="$1" '{ f = $0; p = root "/" f; rs = RS; RS = "^$"; c = ""; getline c < p; close(p); RS = rs; gsub(/\r/, "", c); printf "SOURCES[\"%s\"] = [==========[\n%s\n]==========]\n", f, c }'
}

FILES="shared server/Services/QuestService.luau server/Services/WheelService.luau server/Services/Prize server/Services/RewardService.luau server/Services/InventoryService.luau server/Services/IndexService.luau server/Services/MonetizationService.luau server/Services/DataService.luau server/Services/DisplayService.luau server/Services/PlotService.luau server/Services/TrainingService.luau server/Services/UnboxService.luau server/Services/StatsService.luau server/Services/ToolService.luau server/Services/ShopService.luau server/Services/CosmeticService.luau server/Services/AdRewardService.luau client/Controllers/RewardsController.luau client/Controllers/QuestController.luau client/Controllers/WheelController.luau client/Controllers/UI client/Controllers/UnboxController.luau client/Controllers/InventoryController.luau client/Controllers/Unbox client/Controllers/TreadmillAdController.luau"
for PASS in on shopoff noid off; do
	COPY="$TMP/src-$PASS"
	rm -rf "$COPY"
	cp -r "$SRC" "$COPY"
	M="$COPY/shared/Config/Monetization.luau"
	F="$COPY/shared/Config/Features.luau"
	if [ "$PASS" = "off" ]; then V=false; else V=true; fi
	if [ "$PASS" = "noid" ]; then ID=0; else ID=9911; fi
	if [ "$PASS" = "shopoff" ]; then SHOP=false; else SHOP=true; fi
	perl -pi -e "s/^(\\t)(TreadmillAd|PreRollWait) = (true|false),/\${1}\${2} = $V,/; s/^(\\t)RobuxShop = (true|false),/\${1}RobuxShop = $SHOP,/" "$F"
	perl -pi -e "s/^(\\t\\tId = )ProductIds\\.Pick\\(\"AdSpeedX2\", \\d+\\),[^\\r\\n]*/\${1}$ID,/" "$M"
	if [ "$(grep -cE "^	(TreadmillAd|PreRollWait) = $V," "$F")" != "2" ] || ! grep -qE "^	RobuxShop = $SHOP," "$F"; then echo "  $PASS : interrupteurs pas posés"; failed=$((failed + 1)); continue; fi
	if ! grep -qE "^		Id = $ID,$" "$M"; then echo "  $PASS : Id de banc pas posé"; failed=$((failed + 1)); continue; fi
	OUT="$TMP/l911.$PASS.luau"
	{
		printf -- '--!nocheck\nL911_PASS = "%s"\n' "$PASS"
		if [ "${VERBOSE:-}" = "1" ]; then echo "VERBOSE = true"; fi
		cat "$P584/pre.luau"
		cat "$B53/stubs.luau" "$B53/ext29.luau" "$B53/ext38.luau" "$B53/ext46.luau" "$B53/stub-anticheat.luau" "$B53/ext51.luau" "$B53/ext53.luau" | sed -E 's/^(\t\tContentProvider = ContentProvider,)\r?$/\1 PolicyService = SERVER_POLICY,/'
		sources "$COPY" "$FILES"
		cat "$B53/features.luau" "$B53/setup51.luau" "$B53/setup53.luau" "$H266/setup266.luau"
		tr -d '\r' < "$ME/tests.luau"
	} > "$OUT"
	run "$PASS" "$OUT"
done

echo "$LABEL : $total vérification(s), $failed échec(s)"
exit $((failed > 0))
