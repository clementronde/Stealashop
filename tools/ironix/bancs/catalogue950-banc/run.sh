#!/usr/bin/env bash
# Banc catalogue950 (L-950, Cantin 17/12 tard : nouveau catalogue de la boutique Robux). Interrupteur Features.RobuxCatalogL950
# (et …Dev). Deux parties, sur des copies de src où les Ids de banc sont posés (le dépôt les garde à 0) :
#   serveur   vrais MonetizationService, DataService, DisplayService, TrainingService, Config/Monetization, Shared/OpenLuck,
#             ServerLuckStairs, ServerLuckKeep sur le faux Roblox d'a53 (comme boutique1412) : ×32 puis ×64 Cash (effet, signal
#             sans possession refusé, signal rejoué, retour), ×2 Luck permanent (chance personnelle ×2, ×6 avec la dose ×3,
#             compte restreint, retour), Server Cash et Server Speed (reçu, pour tous, 30 min, reçu rejoué, escalier, file et
#             « en attente », annonce une fois, fin), arrêt du serveur (crédits rendus) ; passes on, off (coupé : comme avant),
#             id0 (Ids du dépôt : aucun achat possible), reprise (crédits repris une fois par un serveur neuf) ;
#   boutique  vrai RobuxShopController sur le faux Roblox d'a39 (écran v26 de boutique1412, modèles de Clément hors de l'écran
#             posés par le banc) et vrai EventPillsController.Collect : cartes, textes, Owned, MAX, « Soon » avec un Id 0,
#             fenêtres d'achat, pastilles ; passes on, off, id0, max (on avec les cartes v8.6 : « MAX »).
# Attentes en littéraux (Ids de banc, prix, textes, secondes).
#   bash run.sh [racine du dépôt]      PARTS="serveur boutique" ; PASSES="on off …" ; VERBOSE=1 : sortie complète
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
LABEL="banc catalogue950 (L-950 : ×32 et ×64 Cash, ×2 Luck permanent, Server Cash et Server Speed)"
P584="$NOTES/a584-banc"
B53="$NOTES/a150-banc/autres-bancs/a53-banc"
H266="$NOTES/a266-banc"
A39="$NOTES/a164-banc/autres-bancs/a39-banc"
B1412="$ME/../boutique1412-banc"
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
# Copie de src : RobuxCatalogL950 (et …Dev) posé à $2 ; $3 = « ids » : Ids de banc posés dans Config/Monetization.
prepare() { # prepare <copie> <true|false> <ids|zero>
	local COPY="$1" V="$2" IDS="$3" F M name pair key id
	rm -rf "$COPY"
	cp -r "$SRC" "$COPY"
	# L-984 (Cantin 22/12) : ce banc teste les offres de serveur, retirées de la boutique ; il les remet sur sa copie.
	perl -pi -e 's/^(\t(?:ServerOffersHidden|ServerOffersHiddenDev) = )true,/${1}false,/' "$COPY/shared/Config/Features.luau"
	F="$COPY/shared/Config/Features.luau"
	M="$COPY/shared/Config/Monetization.luau"
	perl -pi -e "s/^(\\t)(RobuxCatalogL950|RobuxCatalogL950Dev) = (true|false),/\${1}\${2} = $V,/" "$F"
	if [ "$(grep -cE "^	(RobuxCatalogL950|RobuxCatalogL950Dev) = $V," "$F")" != "2" ]; then echo "  interrupteur RobuxCatalogL950 pas posé"; return 1; fi
	# Le reste du jeu comme la prochaine sortie : boutique, échelles, chance, escalier, reprise à l'arrêt, cartes v26.
	for name in RobuxShop CashTiers TrainingTiers ServerLuck ServerLuckStairs ServerLuckHideNext ServerLuckKeep LuckModelV2 RobuxTierCards UiMatchMockups RobuxShopFixes1612 RobuxShopV26Fixes1612 GrantEffectLast; do
		perl -pi -e "s/^(\\t)$name = (true|false),/\${1}$name = true,/" "$F"
		grep -qE "^	$name = true," "$F" || { echo "  interrupteur $name pas posé"; return 1; }
	done
	perl -pi -e "s/^(\\t)Luck3OnHold = (true|false),/\${1}Luck3OnHold = false,/" "$F"
	for pair in DoubleCash:9402 CashTier4:9404 CashTier8:9408 CashTier16:9416; do
		key="${pair%%:*}"; id="${pair##*:}"
		perl -pi -e "s/(\\{ Key = \"$key\", Id = )[^,]+,/\${1}$id,/" "$M"
		grep -q "Key = \"$key\", Id = $id," "$M" || { echo "  Id de banc $id pas posé"; return 1; }
	done
	if [ "$IDS" = "ids" ]; then
		for pair in CashTier32:9432 CashTier64:9464 DoubleLuck:9500 ServerCash2:9612 ServerCash4:9614 ServerCash8:9618 ServerSpeed2:9622 ServerSpeed4:9624 ServerSpeed8:9628; do
			key="${pair%%:*}"; id="${pair##*:}"
			perl -pi -e "s/(\\{ Key = \"$key\", Id = )[^,]+,/\${1}$id,/" "$M"
			grep -q "Key = \"$key\", Id = $id," "$M" || { echo "  Id de banc $id pas posé"; return 1; }
		done
	else
		# Passe id0 (17/12 tard : les vrais Ids sont dans le dépôt) : elle pose elle-même Id 0 sur sa copie.
		for key in CashTier32 CashTier64 DoubleLuck ServerCash2 ServerCash4 ServerCash8 ServerSpeed2 ServerSpeed4 ServerSpeed8; do
			perl -pi -e "s/(\\{ Key = \"$key\", Id = )[^,]+,/\${1}0,/" "$M"
			grep -q "Key = \"$key\", Id = 0," "$M" || { echo "  $key : Id 0 pas posé"; return 1; }
		done
	fi
	return 0
}

FILES="shared server/Services/QuestService.luau server/Services/WheelService.luau server/Services/Prize server/Services/RewardService.luau server/Services/InventoryService.luau server/Services/IndexService.luau server/Services/MonetizationService.luau server/Services/DataService.luau server/Services/DisplayService.luau server/Services/PlotService.luau server/Services/TrainingService.luau server/Services/UnboxService.luau server/Services/StatsService.luau server/Services/ToolService.luau server/Services/ShopService.luau server/Services/CosmeticService.luau client/Controllers/RewardsController.luau client/Controllers/QuestController.luau client/Controllers/WheelController.luau client/Controllers/UI client/Controllers/UnboxController.luau client/Controllers/InventoryController.luau client/Controllers/Unbox client/Controllers/VipChatTagController.luau"
CFILES="shared client/Controllers/UI client/Controllers/HudController.luau client/Controllers/RobuxShopController.luau client/Controllers/EventPillsController.luau"
for PART in ${PARTS:-serveur boutique}; do
	LIST="on off id0 max"
	[ "$PART" = "serveur" ] && LIST="on off id0 reprise"
	for PASS in ${PASSES:-$LIST}; do
		COPY="$TMP/src-$PART-$PASS"
		V=true; IDS=ids
		[ "$PASS" = "off" ] && V=false
		[ "$PASS" = "id0" ] && IDS=zero
		if ! prepare "$COPY" "$V" "$IDS"; then failed=$((failed + 1)); continue; fi
		if [ "$PASS" = "max" ]; then # cartes v8.6 (RobuxTierCardsV86) : « MAX » écrit sur la carte du dernier palier
			perl -pi -e 's/^(\t)RobuxTierCardsV86 = (true|false),/${1}RobuxTierCardsV86 = true,/' "$COPY/shared/Config/Features.luau"
			grep -qE "^	RobuxTierCardsV86 = true," "$COPY/shared/Config/Features.luau" || { echo "  RobuxTierCardsV86 pas posé"; failed=$((failed + 1)); continue; }
		fi
		OUT="$TMP/c950.$PART.$PASS.luau"
		if [ "$PART" = "serveur" ]; then
			{
				printf -- '--!nocheck\nC950_PASS = "%s"\n' "$PASS"
				if [ "$PASS" = "reprise" ]; then
					echo 'C950_CREDITS = { ServerCashCredit = { Player_251 = { { F = 8, S = 1200 } } }, ServerSpeedCredit = { Player_251 = { { F = 2, S = 600 } } } }'
				fi
				if [ "${VERBOSE:-}" = "1" ]; then echo "VERBOSE = true"; fi
				cat "$P584/pre.luau"
				cat "$B53/stubs.luau" "$B53/ext29.luau" "$B53/ext38.luau" "$B53/ext46.luau" "$B53/stub-anticheat.luau" "$B53/ext51.luau" "$B53/ext53.luau" | sed -E 's/^(\t\tContentProvider = ContentProvider,)\r?$/\1 PolicyService = SERVER_POLICY,/'
				sources "$COPY" "$FILES"
				cat "$B53/features.luau" "$B53/setup51.luau" "$B53/setup53.luau" "$H266/setup266.luau"
				tr -d '\r' < "$ME/pre.serveur.luau"
				if [ "$PASS" = "reprise" ]; then tr -d '\r' < "$ME/tests.reprise.luau"; else tr -d '\r' < "$ME/tests.serveur.luau"; fi
			} > "$OUT"
		else
			{
				printf -- '--!nocheck\nB1412_PASS = "v26"\nC950_PASS = "%s"\n' "$PASS"
				if [ "${VERBOSE:-}" = "1" ]; then echo "VERBOSE = true"; fi
				cat "$A39/stubs.luau" "$A39/ext29.luau" "$A39/ext38.luau"
				sources "$COPY" "$CFILES"
				cat "$NOTES/a208-banc/common.luau"
				tr -d '\r' < "$B1412/pre.boutique.luau"
				cat "$A39/setup.luau"
				tr -d '\r' < "$ME/tests.boutique.luau"
			} > "$OUT"
			perl "$NOTES/pc3-lot98-bancs/uis/uis.pl" "$OUT" || { echo "  $PART $PASS : uis.pl en échec"; failed=$((failed + 1)); continue; }
		fi
		run "$PART $PASS" "$OUT"
	done
done

echo "$LABEL : $total vérification(s), $failed échec(s)"
exit $((failed > 0))
