#!/usr/bin/env bash
# Comme bullespayantes : la src testée est remise aux interrupteurs de main d'avant la sortie (sortie-lot1-banc/coupe.sh) ;
# chaque passe pose ensuite elle-même CashTiers et SpeedPacks.
if [ -z "${SORTIE_LOT1_COUPE:-}" ]; then L1="$(cd "$(dirname "$0")" && pwd)"; while [ ! -f "$L1/sortie-lot1-banc/coupe.sh" ] && [ "$L1" != "/" ]; do L1="$(dirname "$L1")"; done; [ -f "$L1/sortie-lot1-banc/coupe.sh" ] || L1="${NOTES_BANCS:-/c/Users/ironi/AppData/Local/Claude-Data/claude_pzs8sxrjxfjjc/side-session-notes/local_8069c51a-7fa2-4234-b865-b99cadfc62e3}"; exec bash "$L1/sortie-lot1-banc/coupe.sh" "$0" "$@"; fi
# Banc l807 (12/12, L-807 : prix Robux à la baisse, échelle ×N Cash, packs de Speed ; Features.CashTiers / CashTiersDev,
# Features.SpeedPacks / SpeedPacksDev) : vrais MonetizationService, DataService, DisplayService, StatsService sur le faux
# Roblox d'a53 (comme bullespayantes).
#   on    les deux interrupteurs allumés, Ids de banc (CashTier4 9004, CashTier8 9008, CashTier16 9016 ; Speed10 8110,
#         Speed30 8130, Speed60 8160, Speed180 8180, Speed480 0) : prix, palier Cash le plus haut seul, reçu d'un pack de
#         Speed idempotent, gain des gamepasses Speed compris, attribut SpeedPackGain, crochet de Studio ;
#   off   les deux coupés, mêmes Ids : ×2 Cash seul (paliers possédés ignorés), reçus des packs refusés, aucun attribut.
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
LABEL="banc l807 (prix Robux, échelle ×N Cash, packs de Speed)"
if ! grep -q "CashTiers = " "$SRC/shared/Config/Features.luau" 2>/dev/null; then
	echo "$LABEL : SAUTÉ, pas de Features.CashTiers : 0 vérification(s), 0 échec(s)"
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

FILES="shared server/Services/QuestService.luau server/Services/WheelService.luau server/Services/Prize server/Services/RewardService.luau server/Services/InventoryService.luau server/Services/IndexService.luau server/Services/MonetizationService.luau server/Services/DataService.luau server/Services/DisplayService.luau server/Services/PlotService.luau server/Services/TrainingService.luau server/Services/UnboxService.luau server/Services/StatsService.luau server/Services/ToolService.luau server/Services/ShopService.luau server/Services/CosmeticService.luau client/Controllers/RewardsController.luau client/Controllers/QuestController.luau client/Controllers/WheelController.luau client/Controllers/UI client/Controllers/UnboxController.luau client/Controllers/InventoryController.luau client/Controllers/Unbox"
for PASS in on off; do
	COPY="$TMP/src-$PASS"
	rm -rf "$COPY"
	cp -r "$SRC" "$COPY"
	M="$COPY/shared/Config/Monetization.luau"
	F="$COPY/shared/Config/Features.luau"
	if [ "$PASS" = "off" ]; then V=false; else V=true; fi
	perl -pi -e "s/^(\\t)(CashTiers|CashTiersDev|SpeedPacks|SpeedPacksDev) = (true|false),/\${1}\${2} = $V,/" "$F"
	# Boutique Robux allumée dans les deux passes (coupe.sh la remet à false, l'état de main d'avant la sortie).
	perl -pi -e 's/^(\t)RobuxShop = false,/${1}RobuxShop = true,/' "$F"
	# Alignement du 17/12 tard (copie d'avant : run.sh.avant-alignement) : PaidEffectKept (décision n° 13, postérieure à L-807 :
	# un palier payé garde son effet échelle coupée ; banc achatsdecisions) est allumé partout ; ce banc garde la coupe de L-807
	# telle quelle (paliers ignorés), sur une copie où PaidEffectKept et PaidEffectKeptDev sont remis à false. De même
	# RobuxCatalogL950 (L-950 : l'échelle Cash continue à ×32 et ×64 ; banc catalogue950) : ici l'échelle de L-807 finit à ×16.
	for x in PaidEffectKept PaidEffectKeptDev RobuxCatalogL950 RobuxCatalogL950Dev; do perl -pi -e "s/^(\\t)$x = (true|false),/\${1}$x = false,/" "$F"; done
	if [ "$(grep -cE "^	(PaidEffectKept|RobuxCatalogL950)(Dev)? = false," "$F")" != "4" ]; then echo "  $PASS : PaidEffectKept ou RobuxCatalogL950 pas coupé"; failed=$((failed + 1)); continue; fi
	perl -pi -e 's/(\{ Key = "CashTier4", Id = )\d+,/${1}9004,/; s/(\{ Key = "CashTier8", Id = )\d+,/${1}9008,/; s/(\{ Key = "CashTier16", Id = )\d+,/${1}9016,/; s/(\{ Key = "Speed10", Id = )\d+,/${1}8110,/; s/(\{ Key = "Speed30", Id = )\d+,/${1}8130,/; s/(\{ Key = "Speed60", Id = )\d+,/${1}8160,/; s/(\{ Key = "Speed180", Id = )\d+,/${1}8180,/; s/(\{ Key = "Speed480", Id = )\d+,/${1}0,/' "$M"
	if [ "$(grep -cE "^	(CashTiers|CashTiersDev|SpeedPacks|SpeedPacksDev) = $V," "$F")" != "4" ]; then echo "  $PASS : interrupteurs pas posés"; failed=$((failed + 1)); continue; fi
	if ! grep -q '{ Key = "CashTier16", Id = 9016,' "$M" || ! grep -q '{ Key = "Speed10", Id = 8110,' "$M"; then echo "  $PASS : Ids de banc pas posés"; failed=$((failed + 1)); continue; fi
	OUT="$TMP/l807.$PASS.luau"
	{
		printf -- '--!nocheck\nL807_PASS = "%s"\n' "$PASS"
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
