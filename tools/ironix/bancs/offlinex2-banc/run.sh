#!/usr/bin/env bash
# Banc offlinex2 (Cantin 17/12 : « Fais le x2 à 49 Robux », d'abord « ×10 à 99 R$ » ; Features.OfflineX2) : DoubleButton de
# l'écran des gains hors ligne. Vrais OfflineService, MonetizationService, DataService, DisplayService et OfflineController
# (client) sur le faux Roblox d'a53 (comme l467level), écran UI_Offline de Clément refait ici (noms de la place : Root.Window,
# Amount, ClaimButton, DoubleButton.Content.PriceLabel « 99 », DoubleButton.TwoXTag « ×10 »). Produit de banc 9801 (Id PROD).
#   on    interrupteur allumé : prix 49 et « ×2 » écrits, clic = fenêtre d'achat, reçu = 2 × les gains en attente, une fois ;
#   off   interrupteur coupé : « Soon », textes de Clément, aucune fenêtre (un reçu payé reste livré) ;
#   prod  vrais interrupteurs du fichier (OfflineX2 coupé, …Dev allumé) dans un jeu non DEV : comme off ;
#   test  interrupteur allumé, achats coupés (PurchasesDisabled, jeu TEST) : « Soon », reçu NotProcessedYet.
# Sur la base (sans Features.OfflineX2) : ROUGE (interrupteurs pas posés).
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
LABEL="banc offlinex2 (×2 des gains hors ligne en Robux)"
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

# Produit DEV écrit à la main (créé le 17/12 par le chef, 49 R$) : jamais perdu ni changé sans décision.
if ! grep -qE "^	OfflineX2 = 3746924766, -- 49 R\\$" "$SRC/shared/Config/ProductIds.luau"; then
	echo "  ProductIds : OfflineX2 = 3746924766 (DEV, 49 R$) absent"; failed=$((failed + 1))
fi
FILES="shared server/Services/QuestService.luau server/Services/WheelService.luau server/Services/Prize server/Services/RewardService.luau server/Services/InventoryService.luau server/Services/IndexService.luau server/Services/MonetizationService.luau server/Services/DataService.luau server/Services/DisplayService.luau server/Services/PlotService.luau server/Services/TrainingService.luau server/Services/UnboxService.luau server/Services/StatsService.luau server/Services/ToolService.luau server/Services/ShopService.luau server/Services/CosmeticService.luau server/Services/OfflineService.luau client/Controllers/RewardsController.luau client/Controllers/QuestController.luau client/Controllers/WheelController.luau client/Controllers/UI client/Controllers/UnboxController.luau client/Controllers/InventoryController.luau client/Controllers/Unbox client/Controllers/OfflineController.luau"
for PASS in ${OFFLINEX2_PASSES:-on off prod test}; do
	COPY="$TMP/src-$PASS"
	rm -rf "$COPY"
	cp -r "$SRC" "$COPY"
	M="$COPY/shared/Config/Monetization.luau"
	F="$COPY/shared/Config/Features.luau"
	P="$COPY/shared/Config/ProductIds.luau"
	if [ "$PASS" = "off" ]; then V=false; VD=false; elif [ "$PASS" = "prod" ]; then V=false; VD=true; else V=true; VD=false; fi
	if [ "$PASS" != "prod" ]; then
		perl -pi -e "s/^(\\t)OfflineX2 = (true|false),/\${1}OfflineX2 = $V,/; s/^(\\t)OfflineX2Dev = (true|false),/\${1}OfflineX2Dev = false,/" "$F"
	else # alignement du 17/12 tard (copie d'avant : run.sh.avant-alignement) : la passe prod pose elle-même false / true (dépôt : true / true)
		perl -pi -e "s/^(\\t)OfflineX2 = (true|false),/\${1}OfflineX2 = false,/; s/^(\\t)OfflineX2Dev = (true|false),/\${1}OfflineX2Dev = true,/" "$F"
	fi
	if [ "$PASS" = "test" ]; then
		perl -pi -e 's/^local PURCHASES_OFF = IS_TEST or PURCHASES_CUT\r?$/local PURCHASES_OFF = true -- banc offlinex2 : jeu TEST/' "$P"
		if ! grep -q "^local PURCHASES_OFF = true" "$P"; then echo "  $PASS : achats coupés pas posés"; failed=$((failed + 1)); continue; fi
	fi
	perl -0pi -e 's/(\tOfflineDouble = \{\r?\n\t\tKey = "OfflineX2",\r?\n\t\tId = )\d+,[^\r\n]*/${1}9801,/' "$M"
	if ! grep -qE "^	OfflineX2 = $V," "$F" || ! grep -qE "^	OfflineX2Dev = $VD," "$F"; then echo "  $PASS : interrupteurs pas posés (pas de Features.OfflineX2)"; failed=$((failed + 1)); continue; fi
	if ! grep -qE "^		Id = 9801," "$M"; then echo "  $PASS : Id de banc pas posé (pas de Monetization.OfflineDouble)"; failed=$((failed + 1)); continue; fi
	OUT="$TMP/offlinex2.$PASS.luau"
	{
		printf -- '--!nocheck\nOFFLINEX2_PASS = "%s"\n' "$PASS"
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
