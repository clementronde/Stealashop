#!/usr/bin/env bash
# Banc offres984 (L-984, Clément 22/12, accepté par Cantin) : Server Luck, Server Cash et Server Speed ni montrés ni proposés
# (Features.ServerOffersHidden / …Dev, Monetization.ServerOfferHidden). Mondes du banc catalogue950 (vrais MonetizationService,
# RobuxShopController, RobuxShop/ChanceView, EventPillsController sur les faux Roblox d'a53 et d'a39), Ids de banc.
#   serveur   demandes d'achat des 9 offres refusées sans fenêtre (client modifié), reçu payé livré, effet, fin, tranche
#             gardée d'un serveur arrêté reprise ; passes retire, coupe (comme avant) ;
#   boutique  aucune carte, aucun modèle Server, rangées restantes, aucune fenêtre ni demande, vue des chances fermée,
#             pastilles d'une tranche en cours gardées, bascule à chaud dans les deux sens ; passes retire, coupe.
#   bouclier  L-981 (Clément 23/12) : bouclier de base en vente, Lock 10 min sort de la boutique ; pas en vente (coupé, ou
#             produits pas créés) : la boutique d'avant ; passes vente, eteint, id0.
#   MUTANT=<n> (mutants.sh) : défaut posé sur la copie de src, le banc doit rougir. Attentes en littéraux.
#   bash run.sh [racine du dépôt]      PARTS="serveur boutique bouclier" ; PASSES="retire coupe" (bouclier : "vente eteint id0") ; VERBOSE=1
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
LABEL="banc offres984 (L-984 : offres de serveur retirées de la boutique)"
P584="$NOTES/a584-banc"
B53="$NOTES/a150-banc/autres-bancs/a53-banc"
H266="$NOTES/a266-banc"
A39="$NOTES/a164-banc/autres-bancs/a39-banc"
B1412="$ME/../boutique1412-banc"
C950="$ME/../catalogue950-banc"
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
		perl -pi -e "s/(\\{ Key = \"$key\", Id = )(?:if LUCK_TIERS then \\d+ else )?\\d+,/\${1}$id,/" "$M"
		grep -q "Key = \"$key\", Id = $id," "$M" || { echo "  Id de banc $id pas posé"; return 1; }
	done
	if [ "$IDS" = "ids" ]; then
		for pair in CashTier32:9432 CashTier64:9464 DoubleLuck:9500 ServerCash2:9612 ServerCash4:9614 ServerCash8:9618 ServerSpeed2:9622 ServerSpeed4:9624 ServerSpeed8:9628; do
			key="${pair%%:*}"; id="${pair##*:}"
			perl -pi -e "s/(\\{ Key = \"$key\", Id = )(?:if LUCK_TIERS then \\d+ else )?\\d+,/\${1}$id,/" "$M"
			grep -q "Key = \"$key\", Id = $id," "$M" || { echo "  Id de banc $id pas posé"; return 1; }
		done
	else
		# Passe id0 (17/12 tard : les vrais Ids sont dans le dépôt) : elle pose elle-même Id 0 sur sa copie.
		for key in CashTier32 CashTier64 DoubleLuck ServerCash2 ServerCash4 ServerCash8 ServerSpeed2 ServerSpeed4 ServerSpeed8; do
			perl -pi -e "s/(\\{ Key = \"$key\", Id = )(?:if LUCK_TIERS then \\d+ else )?\\d+,/\${1}0,/" "$M"
			grep -q "Key = \"$key\", Id = 0," "$M" || { echo "  $key : Id 0 pas posé"; return 1; }
		done
	fi
	return 0
}

FILES="shared server/Services/QuestService.luau server/Services/WheelService.luau server/Services/Prize server/Services/RewardService.luau server/Services/InventoryService.luau server/Services/IndexService.luau server/Services/MonetizationService.luau server/Services/DataService.luau server/Services/DisplayService.luau server/Services/PlotService.luau server/Services/TrainingService.luau server/Services/UnboxService.luau server/Services/StatsService.luau server/Services/ToolService.luau server/Services/ShopService.luau server/Services/CosmeticService.luau client/Controllers/RewardsController.luau client/Controllers/QuestController.luau client/Controllers/WheelController.luau client/Controllers/UI client/Controllers/UnboxController.luau client/Controllers/InventoryController.luau client/Controllers/Unbox client/Controllers/VipChatTagController.luau"
CFILES="shared client/Controllers/UI client/Controllers/HudController.luau client/Controllers/RobuxShop client/Controllers/RobuxShopController.luau client/Controllers/EventPillsController.luau"
# Interrupteur posé à $2, table de Features lisible à chaud par le banc (BANC_FEATURES), mutant $MUTANT.
poser() { # poser <copie> <true|false>
	local F="$1/shared/Config/Features.luau"
	perl -pi -e "s/^(\\t)(ServerOffersHidden|ServerOffersHiddenDev) = (true|false),/\${1}\${2} = $2,/" "$F"
	[ "$(grep -cE "^	(ServerOffersHidden|ServerOffersHiddenDev) = $2," "$F")" = "2" ] || { echo "  interrupteur ServerOffersHidden pas posé"; return 1; }
	perl -0pi -e 's/\nreturn frozen\s*$/\nreturn (setmetatable({}, { __index = function(_, k) local o = (BANC_FEATURES or {})[k] if o ~= nil then return o end return (frozen :: any)[k] end }) :: any) :: Features\n/' "$F"
	grep -q "BANC_FEATURES" "$F" || { echo "  lecture à chaud pas posée"; return 1; }
	[ -z "${MUTANT:-}" ] || perl "$ME/mutant.pl" "$MUTANT" "$1" || { echo "  mutant $MUTANT pas posé"; return 1; }
}
# Bouclier de base allumé ; vente allumée sauf passe eteint ; Ids de banc sauf passe id0.
bouclier() { # bouclier <copie> <passe>
	local F="$1/shared/Config/Features.luau" M="$1/shared/Config/Monetization.luau" SELL=true
	[ "$2" = "eteint" ] && SELL=false
	perl -pi -e "s/^(\\t)BaseShield = (true|false),/\${1}BaseShield = true,/; s/^(\\t)(BaseShieldShop|BaseShieldShopDev) = (true|false),/\${1}\${2} = $SELL,/" "$F"
	[ "$(grep -cE "^	(BaseShield = true|BaseShieldShop = $SELL|BaseShieldShopDev = $SELL)," "$F")" = "3" ] || { echo "  interrupteurs du bouclier pas posés"; return 1; }
	local IDS=(9101 9102 9103); [ "$2" = "id0" ] && IDS=(0 0 0) # 26/12 : produits créés, la passe id0 remet 0 elle-même
	perl -pi -e "s/BaseShield1h = \\d+, BaseShield24h = \\d+, BaseShield72h = \\d+/BaseShield1h = ${IDS[0]}, BaseShield24h = ${IDS[1]}, BaseShield72h = ${IDS[2]}/" "$M"
	grep -q "BaseShield72h = ${IDS[2]} }" "$M" || { echo "  Ids du bouclier pas posés"; return 1; }
}
for PART in ${PARTS:-serveur boutique bouclier}; do
	DEF="retire coupe"; [ "$PART" = "bouclier" ] && DEF="vente eteint id0"
	for PASS in ${PASSES:-$DEF}; do
		COPY="$TMP/src-$PART-$PASS"
		HIDE=true; [ "$PASS" = "coupe" ] && HIDE=false
		if ! prepare "$COPY" true ids || ! poser "$COPY" "$HIDE"; then failed=$((failed + 1)); continue; fi
		if [ "$PART" = "bouclier" ] && ! bouclier "$COPY" "$PASS"; then failed=$((failed + 1)); continue; fi
		OUT="$TMP/o984.$PART.$PASS.luau"
		if [ "$PART" = "serveur" ]; then
			{
				printf -- '--!nocheck\nC950_PASS = "on"\nO984_PASS = "%s"\n' "$PASS"
				echo 'C950_CREDITS = { ServerLuckCredit = { Player_351 = { { F = 4, S = 900 } } }, ServerCashCredit = { Player_351 = { { F = 8, S = 1200 } } } }'
				if [ "${VERBOSE:-}" = "1" ]; then echo "VERBOSE = true"; fi
				cat "$P584/pre.luau"
				cat "$B53/stubs.luau" "$B53/ext29.luau" "$B53/ext38.luau" "$B53/ext46.luau" "$B53/stub-anticheat.luau" "$B53/ext51.luau" "$B53/ext53.luau" | sed -E 's/^(\t\tContentProvider = ContentProvider,)\r?$/\1 PolicyService = SERVER_POLICY,/'
				sources "$COPY" "$FILES"
				cat "$B53/features.luau" "$B53/setup51.luau" "$B53/setup53.luau" "$H266/setup266.luau"
				tr -d '\r' < "$C950/pre.serveur.luau"
				tr -d '\r' < "$ME/tests.serveur.luau"
			} > "$OUT"
		else
			{
				printf -- '--!nocheck\nB1412_PASS = "v26"\nC950_PASS = "on"\nO984_PASS = "%s"\n' "$PASS"
				if [ "${VERBOSE:-}" = "1" ]; then echo "VERBOSE = true"; fi
				cat "$A39/stubs.luau" "$A39/ext29.luau" "$A39/ext38.luau"
				sources "$COPY" "$CFILES"
				cat "$NOTES/a208-banc/common.luau"
				tr -d '\r' < "$B1412/pre.boutique.luau"
				cat "$A39/setup.luau"
				# écran v26, modèles de Clément et aides du banc catalogue950 (tout ce qui précède sa section B1)
				tr -d '\r' < "$C950/tests.boutique.luau" | sed '/^-* B1 gamepass/,$d' | sed 's/^startClient()$/O984_AVANT()\nstartClient()/'
				tr -d '\r' < "$ME/tests.$PART.luau"
			} > "$OUT"
			perl "$NOTES/pc3-lot98-bancs/uis/uis.pl" "$OUT" || { echo "  $PART $PASS : uis.pl en échec"; failed=$((failed + 1)); continue; }
			perl -0pi -e 's/(\nlocal PASS = C950_PASS\n)/\nlocal function O984_AVANT()\n\tlocal f = folder(CONTROLLERS, "RobuxShop")\n\tmoduleScript(f, "ChanceView", "client\/Controllers\/RobuxShop\/ChanceView.luau")\n\tmoduleScript(f, "TrainingTiers", "client\/Controllers\/RobuxShop\/TrainingTiers.luau")\nend$1/' "$OUT"
		fi
		run "$PART $PASS" "$OUT"
	done
done

echo "$LABEL : $total vérification(s), $failed échec(s)"
exit $((failed > 0))
