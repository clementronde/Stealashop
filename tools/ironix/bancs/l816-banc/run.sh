#!/usr/bin/env bash
# Banc l816 (L-816, plus de gros « +$X » à l encaissement d une plaque). Même faux Roblox et mêmes sources que le
# banc a422 (contact), deux passes :
#   on    Features.CashPadPitchRamp et LeaderboardTop100 allumés : cran + 1 par plaque d'affilée jusqu'à MaxSteps, reste au
#         plafond, retombe à 0 après ResetAfter s, PlaybackSpeed = (1 + Step)^cran sans hasard, PitchStep dans
#         GetPredictState, Cash_Collect (secours) à 1, Config/Leaderboard.Rows = 100 ;
#   off   les deux coupés : hauteur 1 ± PitchJitter comme avant, PitchStep reste 0, Rows = 10.
#   bash run.sh [racine du dépôt]      VERBOSE=1 : sortie complète
set -u
H="$(cd "$(dirname "$0")" && pwd)"
N="$H/../notes"
A422="$N/a422-banc"
B60="$N/a62-banc/autres-bancs/a60-banc"
A75="$N/a75-banc"
A80="$N/a80-banc"
ROOT="${1:-/c/StealAShop}"
ROOT="${ROOT%/src}"
SRC="$ROOT/src"
LUAU="$HOME/.rokit/bin/luau.exe"
sources() {
	(cd "$SRC" && find "$@" -name '*.luau' | sort) | awk -v root="$SRC" '{ f = $0; p = root "/" f; rs = RS; RS = "^$"; c = ""; getline c < p; close(p); RS = rs; gsub(/\r/, "", c); printf "SOURCES[\"%s\"] = [==========[\n%s\n]==========]\n", f, c }'
}
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
total=0; failed=0
for PASS in on off; do
	COPY="$TMP/src-$PASS"
	cp -r "$SRC" "$COPY"
	F="$COPY/shared/Config/Features.luau"
	if [ "$PASS" = "on" ]; then V=true; else V=false; fi
	perl -pi -e "s/^(\\t)(CollectCashFlyOff|CollectCashFlyOffDev) = (true|false),/\${1}\${2} = $V,/" "$F"
	if [ "$(grep -cE "^	(CollectCashFlyOff|CollectCashFlyOffDev) = $V," "$F")" != "2" ]; then echo "  $PASS : interrupteurs pas posés"; failed=$((failed + 1)); continue; fi
	# 22/12 : HudFixes1612 coupé : depuis (Clément 16/12, L-935 point 15) un petit « +$X » voulu monte de la plaque ; son banc : hud1612.
	perl -pi -e 's/^(\t)(HudFixes1612|HudFixes1612Dev) = true,/${1}${2} = false,/' "$F"
	if [ "$(grep -cE "^	(HudFixes1612|HudFixes1612Dev) = false," "$F")" != "2" ]; then echo "  $PASS : HudFixes1612 pas coupé"; failed=$((failed + 1)); continue; fi
	SRC="$COPY"
	OUT="$TMP/l816.$PASS.luau"
	{
		printf 'L816_PASS = "%s"\n' "$PASS"
		cat "$B60/stubs.luau" "$B60/ext-motion.luau" "$B60/ext-a60.luau" "$A75/ext-a75.luau" "$A80/ext-a80.luau" "$A422/ext-a401.luau"
		sources shared client/Controllers/UI client/Controllers/HudController.luau client/Controllers/GainController.luau client/Controllers/UiFeelController.luau client/Controllers/NotifyController.luau client/Controllers/VfxController.luau client/Controllers/CollectFeelController.luau
		cat "$A422/pre-a401.luau" "$B60/setup.luau" "$B60/setup-a60.luau" "$A75/setup-a75.luau"
		sed -n '/^SOURCES\["stub\/ShelfBoxController"\]/,/^local cash = el/p' "$A422/tests.contact.luau"
		tr -d '\r' < "$H/tests.luau"
	} > "$OUT"
	perl -pi -e 's/speed = self\.PlaybackSpeed \}/speed = self.PlaybackSpeed, sound = self }/' "$OUT" # la vitesse finale se lit sur le Sound (posée après Play)
	out=$("$LUAU" "$(cygpath -w "$OUT")" 2>&1)
	if [ "${VERBOSE:-}" = "1" ]; then printf '%s\n' "$out"; else printf '%s\n' "$out" | grep -E "ÉCHEC|ERREUR" | sed "s/^/[$PASS] /" || true; fi
	line=$(printf '%s\n' "$out" | grep -E "^[0-9]+ vérification\(s\), [0-9]+ échec\(s\)$" | tail -1)
	if [ -z "$line" ]; then printf '%s\n' "$out" | tail -25; echo "  $PASS : arrêté avant la fin"; failed=$((failed + 1)); continue; fi
	c=${line%% *}; f=$(printf '%s' "$line" | sed -E 's/.*, ([0-9]+) échec.*/\1/')
	echo "  $PASS : $c vérification(s), $f échec(s)"
	total=$((total + c)); failed=$((failed + f))
done
echo "banc l816 (plus de gros plus-dollar a l encaissement) : $total vérification(s), $failed échec(s)"
exit $((failed > 0))
