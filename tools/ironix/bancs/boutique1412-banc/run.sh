#!/usr/bin/env bash
# Banc boutique1412 (14/12, boutique Robux de Clément : L-886, L-888, L-890, L-901 ; réponses de L-892 points 4 à 6).
# Interrupteurs : Features.VipAndX2Boosts, ServerLuckLowPrices, RobuxTierCardsV86, LockOffersL901 (et leurs …Dev), plus
# LongLockFactor (verrou ×2 de FastOpen, autre agent ; ajouté à la copie s'il manque). Deux parties, chacune allumée et coupée :
#   serveur   vrais MonetizationService, DataService, DisplayService, TrainingService, UnboxService, PlotService sur le faux
#             Roblox d'a53 (comme l804) ; faux SkillTreeService (GetLockBonus, LockFor posé ou retiré par le banc) :
#             config (VIP, prix Server Luck, produits CashX2 / SpeedX2 / Lock10, carte FastOpen), effets VIP (revenus,
#             tapis, verrou), reçus ×2 Cash et ×2 Speed (attributs CashX2Until / SpeedX2Until, idempotence, rachat,
#             fin, effet gardé coupé), reçu Lock 10 min (sans LockFor, avec, refus), antivol de FastOpen avec Long Lock ;
#   boutique  vrai RobuxShopController (écran v2) sur le faux Roblox d'a39 (comme robuxbulles), cartes v8.6 (TitleMult…) :
#             textes des cartes Cash, Speed et Server Luck, MAX voilé, pop au passage au palier suivant ; nouvelles cartes.
# Attentes en littéraux (Ids de banc, prix, textes, secondes).
# Relecture du 14/12 : partie serveur aussi en passes mixtes (Long Lock : un seul des deux interrupteurs) : mixa =
# LongLockFactor coupé, mixb = LockOffersL901 coupé, tout le reste allumé : carte « Quick Lock » et antivol × 0,5.
#   bash run.sh [racine du dépôt]      PARTS="serveur boutique" ; VERBOSE=1 : sortie complète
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
LABEL="banc boutique1412 (VIP 15 %, ×2 Cash et ×2 Speed, Server Luck 19/49/99, cartes v8.6, Lock 10 min, Long Lock)"
P584="$NOTES/a584-banc"
B53="$NOTES/a150-banc/autres-bancs/a53-banc"
H266="$NOTES/a266-banc"
A39="$NOTES/a164-banc/autres-bancs/a39-banc"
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
# Copie de src, interrupteurs du banc posés à $2 (true ou false) ; échec si l'un manque.
prepare() { # prepare <copie> <valeur>
	local COPY="$1" V="$2" F M name
	rm -rf "$COPY"
	cp -r "$SRC" "$COPY"
	# L-984 (Cantin 22/12) : ce banc teste les offres de serveur, retirées de la boutique ; il les remet sur sa copie.
	perl -pi -e 's/^(\t(?:ServerOffersHidden|ServerOffersHiddenDev) = )true,/${1}false,/' "$COPY/shared/Config/Features.luau"
	F="$COPY/shared/Config/Features.luau"
	M="$COPY/shared/Config/Monetization.luau"
	if ! grep -q "^	LongLockFactor = " "$F"; then
		perl -0pi -e 's/\r?\n\}\r?\n\r?\nexport type Features/\n\tLongLockFactor = false,\n\tLongLockFactorDev = false,\n}\n\nexport type Features/' "$F"
	fi
	for name in VipAndX2Boosts ServerLuckLowPrices RobuxTierCardsV86 LockOffersL901 LongLockFactor; do
		perl -pi -e "s/^(\\t)($name|${name}Dev) = (true|false),/\${1}\${2} = $V,/" "$F"
		if [ "$(grep -cE "^	($name|${name}Dev) = $V," "$F")" != "2" ]; then echo "  interrupteur $name pas posé"; return 1; fi
	done
	if [ -n "${3:-}" ]; then # passe mixte : cet interrupteur (et son …Dev) coupé
		perl -pi -e "s/^(\t)($3|${3}Dev) = true,/\${1}\${2} = false,/" "$F"
		[ "$(grep -cE "^	($3|${3}Dev) = false," "$F")" = "2" ] || { echo "  passe mixte : $3 pas coupé"; return 1; }
	fi
	for name in RobuxShop VIPPass ShopLock ServerLuck; do
		perl -pi -e "s/^(\\t)$name = (true|false),/\${1}$name = true,/" "$F"
	done
	perl -pi -e 's/(\{ Key = "VIP", Id = )\d+,/${1}9100,/; s/(\{ Key = "FastOpen", Id = )\d+,/${1}9105,/; s/(\{ Key = "CashX2", Id = )\d+,/${1}9201,/; s/(\{ Key = "SpeedX2", Id = )\d+,/${1}9202,/; s/(\{ Key = "Lock10", Id = )\d+,/${1}9203,/' "$M"
	for id in 9100 9105 9201 9202 9203; do
		grep -q "Id = $id," "$M" || { echo "  Id de banc $id pas posé"; return 1; }
	done
	return 0
}

FILES="shared server/Services/QuestService.luau server/Services/WheelService.luau server/Services/Prize server/Services/RewardService.luau server/Services/InventoryService.luau server/Services/IndexService.luau server/Services/MonetizationService.luau server/Services/DataService.luau server/Services/DisplayService.luau server/Services/PlotService.luau server/Services/TrainingService.luau server/Services/UnboxService.luau server/Services/StatsService.luau server/Services/ToolService.luau server/Services/ShopService.luau server/Services/CosmeticService.luau client/Controllers/RewardsController.luau client/Controllers/QuestController.luau client/Controllers/WheelController.luau client/Controllers/UI client/Controllers/UnboxController.luau client/Controllers/InventoryController.luau client/Controllers/Unbox client/Controllers/VipChatTagController.luau"
CFILES="shared client/Controllers/UI client/Controllers/HudController.luau client/Controllers/RobuxShopController.luau"
for PART in ${PARTS:-serveur boutique}; do
	PASSES="on off"
	[ "$PART" = "serveur" ] && PASSES="on off mixa mixb"
	[ "$PART" = "boutique" ] && PASSES="on off v26 v86" # 15/12 (L-890 v26) : écran v26 de Clément, écran v8.6 inchangé
	for PASS in $PASSES; do
		COPY="$TMP/src-$PART-$PASS"
		if [ "$PASS" = "off" ]; then V=false; else V=true; fi
		MIX=""
		[ "$PASS" = "mixa" ] && MIX=LongLockFactor
		[ "$PASS" = "mixb" ] && MIX=LockOffersL901
		if ! prepare "$COPY" "$V" "$MIX"; then failed=$((failed + 1)); continue; fi
		if [ "$PASS" = "v26" ] || [ "$PASS" = "v86" ]; then # grilles en plus : Features.UiMatchMockups (L-900) allumé
			perl -pi -e 's/^(\t)(UiMatchMockups|UiMatchMockupsDev) = (true|false),/${1}${2} = true,/' "$COPY/shared/Config/Features.luau"
			[ "$(grep -cE "^	(UiMatchMockups|UiMatchMockupsDev) = true," "$COPY/shared/Config/Features.luau")" = "2" ] || { echo "  UiMatchMockups pas posé"; failed=$((failed + 1)); continue; }
		fi
		OUT="$TMP/b1412.$PART.$PASS.luau"
		if [ "$PART" = "serveur" ]; then
			{
				printf -- '--!nocheck\nB1412_PASS = "%s"\n' "$PASS"
				if [ "${VERBOSE:-}" = "1" ]; then echo "VERBOSE = true"; fi
				cat "$P584/pre.luau"
				cat "$B53/stubs.luau" "$B53/ext29.luau" "$B53/ext38.luau" "$B53/ext46.luau" "$B53/stub-anticheat.luau" "$B53/ext51.luau" "$B53/ext53.luau" | sed -E 's/^(\t\tContentProvider = ContentProvider,)\r?$/\1 PolicyService = SERVER_POLICY,/'
				sources "$COPY" "$FILES"
				cat "$B53/features.luau" "$B53/setup51.luau" "$B53/setup53.luau" "$H266/setup266.luau"
				tr -d '\r' < "$ME/tests.serveur.luau"
			} > "$OUT"
		else
			{
				printf -- '--!nocheck\nB1412_PASS = "%s"\n' "$PASS"
				if [ "${VERBOSE:-}" = "1" ]; then echo "VERBOSE = true"; fi
				cat "$A39/stubs.luau" "$A39/ext29.luau" "$A39/ext38.luau"
				sources "$COPY" "$CFILES"
				cat "$NOTES/a208-banc/common.luau"
				tr -d '\r' < "$ME/pre.boutique.luau"
				cat "$A39/setup.luau"
				if [ "$PASS" = "v26" ] || [ "$PASS" = "v86" ]; then tr -d '\r' < "$ME/tests.v26.boutique.luau"; else tr -d '\r' < "$ME/tests.boutique.luau"; fi
			} > "$OUT"
			perl "$NOTES/pc3-lot98-bancs/uis/uis.pl" "$OUT" || { echo "  $PART $PASS : uis.pl en échec"; failed=$((failed + 1)); continue; }
		fi
		run "$PART $PASS" "$OUT"
	done
done

echo "$LABEL : $total vérification(s), $failed échec(s)"
exit $((failed > 0))
