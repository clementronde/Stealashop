#!/usr/bin/env bash
# Comme promesses : la src testée est remise aux interrupteurs de main d'avant la sortie (sortie-lot1-banc/coupe.sh, relevé
# tools/ironix/sortie-v1-candidate.changements.tsv) ; chaque passe pose ensuite elle-même BubblesPaid.
if [ -z "${SORTIE_LOT1_COUPE:-}" ]; then L1="$(cd "$(dirname "$0")" && pwd)"; while [ ! -f "$L1/sortie-lot1-banc/coupe.sh" ] && [ "$L1" != "/" ]; do L1="$(dirname "$L1")"; done; [ -f "$L1/sortie-lot1-banc/coupe.sh" ] || L1="${NOTES_BANCS:-/c/Users/ironi/AppData/Local/Claude-Data/claude_pzs8sxrjxfjjc/side-session-notes/local_8069c51a-7fa2-4234-b865-b99cadfc62e3}"; exec bash "$L1/sortie-lot1-banc/coupe.sh" "$0" "$@"; fi
# Banc bullespayantes (12/12, décision de Cantin, demande de Clément ; Features.BubblesPaid / BubblesPaidDev) : bulles du
# tapis payantes dès ×10 (Config/Bubbles.Paid, Config/Monetization.BubblesPaid, BubbleService, MonetizationService).
#   on    allumé, Ids de banc (Bubble10 8010, Bubble20 8020, Bubble50 8050, Bubble100 0) : tirage, bulle payante sans achat
#         (rien), achat (boost une fois, reçu rejoué : rien de plus, sauvegardé avec le reçu), attente pendant un bonus,
#         joueur descendu ou parti (gardé, appliqué au retour), rythme coupé (gain d'un coup), crochet de Studio ;
#   id0   allumé, Ids à 0 : aucune bulle payante, jamais de ×10 ni plus, reçus refusés ;
#   off   coupé : tirage d'avant exactement, ×10 gratuite, aucune fenêtre d'achat ; reçus payés quand même livrés.
# Harnais des notes partagées (comme promesses : faux Roblox d'a53, setup51, setup53, setup266, faux PolicyService
# d'a584) ; NOTES=<dossier> pour forcer.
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
LABEL="banc l821 (aucune offre payante pendant le tuto)"
if ! grep -q "Paid = {" "$SRC/shared/Config/Bubbles.luau" 2>/dev/null; then
	echo "$LABEL : SAUTÉ, pas de Config/Bubbles.Paid : 0 vérification(s), 0 échec(s)"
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

FILES="shared server/Services/QuestService.luau server/Services/WheelService.luau server/Services/Prize server/Services/RewardService.luau server/Services/InventoryService.luau server/Services/IndexService.luau server/Services/MonetizationService.luau server/Services/DataService.luau server/Services/DisplayService.luau server/Services/PlotService.luau server/Services/TrainingService.luau server/Services/UnboxService.luau server/Services/StatsService.luau server/Services/ToolService.luau server/Services/ShopService.luau server/Services/CosmeticService.luau server/Services/BubbleService.luau client/Controllers/RewardsController.luau client/Controllers/QuestController.luau client/Controllers/WheelController.luau client/Controllers/UI client/Controllers/UnboxController.luau client/Controllers/InventoryController.luau client/Controllers/Unbox"
for PASS in on avant7 off; do
	COPY="$TMP/src-$PASS"
	rm -rf "$COPY"
	cp -r "$SRC" "$COPY"
	M="$COPY/shared/Config/Monetization.luau"
	F="$COPY/shared/Config/Features.luau"
	if [ "$PASS" = "off" ]; then V=false; else V=true; fi
	# avant7 : « on » avec la bulle ×7 encore gratuite (avant BubbleSevenPaid, 14/12, allumé partout le 17/12).
	if [ "$PASS" = "avant7" ]; then
		perl -pi -e 's/^(\tBubbleSevenPaid(Dev)?) = true,/$1 = false,/' "$F"
		[ "$(grep -cE "^	BubbleSevenPaid(Dev)? = false," "$F")" = "2" ] || { echo "  $PASS : BubbleSevenPaid pas coupé"; failed=$((failed + 1)); continue; }
	fi
	perl -pi -e "s/^(\\t)BubblesPaid = (true|false),/\${1}BubblesPaid = true,/; s/^(\\t)BubblesPaidDev = (true|false),/\${1}BubblesPaidDev = true,/; s/^(\\t)TutorialNoPaidOffers = (true|false),/\${1}TutorialNoPaidOffers = $V,/; s/^(\\t)TutorialNoPaidOffersDev = (true|false),/\${1}TutorialNoPaidOffersDev = $V,/" "$F"
	if [ "$PASS" != "id0" ]; then
		perl -pi -e 's/(\{ Key = "Bubble10", Id = )\d+,/${1}8010,/; s/(\{ Key = "Bubble20", Id = )\d+,/${1}8020,/; s/(\{ Key = "Bubble50", Id = )\d+,/${1}8050,/; s/(\{ Key = "Bubble100", Id = )\d+,/${1}0,/' "$M"
	else
		perl -pi -e 's/(\{ Key = "Bubble\d+", Id = )\d+,/${1}0,/' "$M"
	fi
	if ! grep -q "^	TutorialNoPaidOffers = $V," "$F" || ! grep -q "^	TutorialNoPaidOffersDev = $V," "$F"; then echo "  $PASS : TutorialNoPaidOffers pas posé"; failed=$((failed + 1)); continue; fi
	if ! grep -q '{ Key = "Bubble50", Id = 8050,' "$M"; then echo "  $PASS : Ids de banc pas posés"; failed=$((failed + 1)); continue; fi
	OUT="$TMP/bp.$PASS.luau"
	{
		printf -- '--!nocheck\nBP_PASS = "%s"\n' "$PASS"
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
