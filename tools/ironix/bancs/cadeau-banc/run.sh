#!/usr/bin/env bash
# Banc cadeau (Cantin 18/12 : « le petit bouton cadeau […] pour permettre d'offrir cette chose-là à un autre joueur » ;
# Features.RobuxGift / RobuxGiftDev). Vrais GiftService, MonetizationService, DataService, DisplayService, Net et
# Config/Monetization sur le faux Roblox d'a53 (comme catalogue950), fausse DataStore des cadeaux (pre.luau). Sur des copies de
# src où les Ids de banc des produits cadeau sont posés (le dépôt les garde à 0) :
#   on    cadeau allumé (RobuxGift et RobuxGiftPasses ; le dépôt les garde coupés, Réserve du 18/12 tard : passe off),
#         RobuxGiftTiers coupé : une carte d'échelle ×N Cash ou
#         ×N Speed n'offre rien, VIP, Auto Collect, Long Lock et +4 Displays offrables ; un cadeau d'échelle déjà payé reste
#         livré) ; passe « paliers » : la même avec RobuxGiftTiers allumé (Réserve), échelles comprises. Les deux : produit et
#         gamepass offerts au bon joueur une seule
#         fois (reçu rappelé, DataStore rejouée), gamepass offert vu par toutes les lectures de possession (Roblox « pas
#         possédé » compris, départ et retour) et effet par effet (VIP, Auto Collect, +4 Displays, ×8 Speed), refus avant la
#         fenêtre d'achat (déjà possédé, palier plus haut, cadeau du même gamepass en route ou gardé dans la DataStore,
#         soi-même, offre interdite, joueur absent, arguments faux), une fenêtre à la fois, destinataire parti puis revenu,
#         DataStore en panne, don en erreur refait une fois ;
#   sanspass  comme on, RobuxGiftPasses coupé : aucun gamepass proposé ; un cadeau de gamepass déjà payé (reçu, DataStore)
#         reste livré (retour arrière sans perte) ;
#   off   interrupteur coupé, produits créés : aucune fenêtre ; un cadeau déjà payé (reçu, DataStore) est livré ;
#   id0   Ids cadeau à 0 (posés par la passe sur sa copie, comme avant la création des produits) : rien vendu, aucune DataStore ouverte ni lue, aucune écriture de profil ;
#   test  achats coupés (jeu TEST) : comme id0.
# Attentes en littéraux. CADEAU_MUTANT=<nom> : pose un défaut dans la copie (mutants.sh : chaque mutant doit rougir).
# Partie boutique (vrais RobuxShopController et GiftController sur le faux Roblox d'a39, écran v26 de catalogue950) : boutons
# cadeau montrés seulement sur une offre offrable, écran de choix UI_GiftPicker de Clément, demande GiftPrompt ; sansecran et
# incomplet (Cantin 23/12 : écran pas livré ou sans PlayerName) : aucun bouton, aucun écran du code ; passes on,
# sanspass (bouton caché sur un gamepass), off (réglage du dépôt, Réserve : aucun bouton cadeau visible, ceux de la maquette
# compris), id0.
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
LABEL="banc cadeau (cadeaux Robux, Features.RobuxGift)"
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
# Remplace dans un fichier de la copie ; échoue si le motif n'y est pas exactement `n` fois.
subst() { # subst <fichier> <n> <motif perl> <remplacement perl>
	local file="$1" n="$2" from="$3" to="$4" got
	got=$(FROM="$from" perl -0ne 'my $f = $ENV{FROM}; my $c = () = /$f/mg; print $c' "$file")
	if [ "$got" != "$n" ]; then echo "  mutant ou réglage : motif « $from » trouvé $got fois (attendu $n) dans $(basename "$file")"; return 1; fi
	FROM="$from" TO="$to" perl -0pi -e 'my ($f, $t) = ($ENV{FROM}, $ENV{TO}); s/$f/$t/mg' "$file"
}
prepare() { # prepare <copie> <passe>
	local COPY="$1" PASS="$2" F M P G S V name pair key id
	rm -rf "$COPY"
	cp -r "$SRC" "$COPY"
	# L-984 (Cantin 22/12) : ce banc teste les offres de serveur, retirées de la boutique ; il les remet sur sa copie.
	perl -pi -e 's/^(\t(?:ServerOffersHidden|ServerOffersHiddenDev) = )true,/${1}false,/' "$COPY/shared/Config/Features.luau"
	F="$COPY/shared/Config/Features.luau"
	M="$COPY/shared/Config/Monetization.luau"
	P="$COPY/shared/Config/ProductIds.luau"
	G="$COPY/server/Services/GiftService.luau"
	S="$COPY/server/Services/MonetizationService.luau"
	[ -f "$G" ] || { echo "  GiftService absent (arbre d'avant les cadeaux)"; return 1; }
	V=true; [ "$PASS" = "off" ] && V=false
	perl -pi -e "s/^(\\t)(RobuxGift|RobuxGiftDev) = (true|false),/\${1}\${2} = $V,/" "$F"
	if [ "$(grep -cE "^	(RobuxGift|RobuxGiftDev) = $V," "$F")" != "2" ]; then echo "  interrupteur RobuxGift pas posé"; return 1; fi
	V=true; [ "$PASS" = "sanspass" ] && V=false
	perl -pi -e "s/^(\\t)(RobuxGiftPasses|RobuxGiftPassesDev) = (true|false),/\${1}\${2} = $V,/" "$F"
	if [ "$(grep -cE "^	(RobuxGiftPasses|RobuxGiftPassesDev) = $V," "$F")" != "2" ]; then echo "  interrupteur RobuxGiftPasses pas posé"; return 1; fi
	V=false; [ "$PASS" = "paliers" ] && V=true
	perl -pi -e "s/^(\\t)(RobuxGiftTiers|RobuxGiftTiersDev) = (true|false),/\${1}\${2} = $V,/" "$F"
	if [ "$(grep -cE "^	(RobuxGiftTiers|RobuxGiftTiersDev) = $V," "$F")" != "2" ]; then echo "  interrupteur RobuxGiftTiers pas posé"; return 1; fi
	# Le reste du jeu comme la prochaine sortie : boutique, échelles, ×2 de 30 min, dons en dernier.
	for name in RobuxShop CashTiers TrainingTiers VIPPass VipAndX2Boosts RobuxCatalogL950 GrantEffectLast; do
		perl -pi -e "s/^(\\t)$name = (true|false),/\${1}$name = true,/" "$F"
		grep -qE "^	$name = true," "$F" || { echo "  interrupteur $name pas posé"; return 1; }
	done
	# 18/12 (produits cadeau créés, vrais Ids dans le dépôt ; run.sh d'avant : run.sh.avant-ids) : chaque passe repart d'Ids
	# cadeau à 0 sur sa copie (table GIFT_PROD_IDS), puis pose ses Ids de banc ; la passe id0 les laisse à 0.
	perl -0pi -e 's{(local GIFT_PROD_IDS: \{ \[string\]: number \} = \{\r?\n)(.*?)(\n\})}{my ($h, $b, $t) = ($1, $2, $3); $b =~ s/^(\t[A-Za-z0-9]+ = )\d+,/${1}0,/mg; "$h$b$t"}se' "$M"
	if ! perl -0ne 'my $ok = (/local GIFT_PROD_IDS: \{ \[string\]: number \} = \{\r?\n(.*?)\n\}/s && $1 !~ /^\t[A-Za-z0-9]+ = [1-9]/m && $1 =~ /^\tCash10 = 0,/m); print $ok ? "ok" : "non"' "$M" | grep -q "^ok$"; then echo "  Ids cadeau du dépôt pas remis à 0 (GIFT_PROD_IDS)"; return 1; fi
	if [ "$PASS" != "id0" ]; then
		for pair in DoubleCash:9701 CashTier4:9704 AutoCollect:9705 FastOpen:9706 TrainingTier8:9708 ExtraStands:9734 VIP:9749 Cash10:9710 Cash30:9730 CashX2:9719; do
			key="${pair%%:*}"; id="${pair##*:}"
			perl -pi -e "s/^(\\t)$key = 0,/\${1}$key = $id,/" "$M"
			grep -qE "^	$key = $id," "$M" || { echo "  Id de banc $id pas posé (GIFT_PROD_IDS.$key)"; return 1; }
		done
	fi
	if [ "$PASS" = "test" ]; then
		perl -pi -e 's/^local PURCHASES_OFF = IS_TEST or PURCHASES_CUT\r?$/local PURCHASES_OFF = true -- banc cadeau : jeu TEST/' "$P"
		grep -q "^local PURCHASES_OFF = true" "$P" || { echo "  achats coupés pas posés"; return 1; }
	fi
	# memoire : Studio sans accès aux services d'API ; sansacces : vrai serveur dans le même état (la DataStore en panne).
	if [ "$PASS" = "memoire" ] || [ "$PASS" = "sansacces" ]; then
		subst "$COPY/server/Services/DataService.luau" 1 'return ProfileStore\.DataStoreState == "Access"' 'return false' || return 1
	fi
	if [ "$PASS" = "sansacces" ]; then
		subst "$G" 1 'local IS_STUDIO = RunService:IsStudio\(\)' 'local IS_STUDIO = false' || return 1
	fi
	case "${CADEAU_MUTANT:-}" in
		"") ;;
		memoirepartout) subst "$G" 1 'if IS_STUDIO and not DataService' 'if not DataService' || return 1 ;;
		acheteur) subst "$G" 1 'local to: number = bound\.To' 'local to: number = buyer.UserId' || return 1 ;;
		deuxfois) subst "$G" 1 'if done\[id\] ~= nil then' 'if false then' && subst "$G" 1 'if done\[entry\.Id\] == nil and inbox\[entry\.Id\] == nil then' 'if inbox[entry.Id] == nil then' || return 1 ;;
		sansgarde) subst "$G" 1 'if not pushed then' 'if false then' || return 1 ;;
		roblox) subst "$S" 1 'if type\(gifted\) == "table" and gifted\[key\] == true then' 'if false then' || return 1 ;;
		soimeme) subst "$G" 1 'if userId == buyer\.UserId then' 'if false then' || return 1 ;;
		possede) subst "$G" 1 'local coveredBy: string\? = Gift\.coveredBy\(recipient, offer\.Key\)' 'local coveredBy: string? = nil' || return 1 ;;
		relecture) subst "$G" 1 'local recipient, buyerMonetization = checkPrompt\(buyer, offer, userId\)' 'local recipient, buyerMonetization = firstRecipient, firstMonetization' || return 1 ;;
		lecturepanne) subst "$G" 1 'if not ok or waiting then' 'if waiting then' || return 1 ;;
		envolgarde) subst "$G" 1 'fly\(to, offer\.Key, -1\)' 'fly(to, offer.Key, 0)' || return 1 ;;
		envol) subst "$G" 1 'if flying and flying\[key\] then' 'if false then' || return 1 ;;
		autocollect) subst "$S" 1 'return hasPass\(player, "AutoCollect"\) or baseAuto\(player\)' 'return baseAuto(player)' || return 1 ;;
		echelle) subst "$M" 1 'return not offer\.Ladder or Monetization\.GiftTiersOn\(\)' 'return true' || return 1 ;;
		recoupe) subst "$M" 1 '^\t\tif pass\.Ready then(\r?)$' $'\t\tif pass.Ready and switchOn("RobuxGiftPasses") then' || return 1 ;;
		interdit) subst "$M" 1 '^\tLock10 = 0,' $'\tLock10 = 0, ServerCash2 = 9799,' || return 1 ;;
		coupe) subst "$G" 1 'if not Monetization\.GiftsOn\(\) or not MonetizationService\.IsEnabled\(\) or Monetization\.PurchasesDisabled then' 'if not MonetizationService.IsEnabled() or Monetization.PurchasesDisabled then' || return 1 ;;
		intention) subst "$G" 1 'intents\[offer\.GiftKey\] = nil\r?\n\t\t\tprune\(sent' "prune(sent" || return 1 ;;
		hebdo) subst "$G" 1 'MonetizationService\.WeeklyRobux\(buyer, offer\)' 'local _ = offer' || return 1 ;;
		doublecompte) subst "$G" 1 'if purchases\[purchaseId\] == nil then -- relu' 'if true then -- relu' || return 1 ;;
		sansecran) subst "$COPY/client/Controllers/GiftController.luau" 1 'return resolveView\(\) ~= nil' 'return true' || return 1 ;;
		ecrancache) subst "$COPY/shared/Config/UiMotion.luau" 1 '^\t\t\t"UI_GiftPicker",' '' || return 1 ;;
		milieu) subst "$COPY/client/Controllers/RobuxShopController.luau" 1 'if shift > self\.Far - self\.Gap then' 'if false then' || return 1 ;;
		*) echo "  mutant inconnu : $CADEAU_MUTANT"; return 1 ;;
	esac
	return 0
}

FILES="shared server/Services/QuestService.luau server/Services/WheelService.luau server/Services/Prize server/Services/RewardService.luau server/Services/InventoryService.luau server/Services/IndexService.luau server/Services/MonetizationService.luau server/Services/GiftService.luau server/Services/DataService.luau server/Services/DisplayService.luau server/Services/PlotService.luau server/Services/TrainingService.luau server/Services/UnboxService.luau server/Services/StatsService.luau server/Services/ToolService.luau server/Services/ShopService.luau server/Services/CosmeticService.luau client/Controllers/RewardsController.luau client/Controllers/QuestController.luau client/Controllers/WheelController.luau client/Controllers/UI client/Controllers/UnboxController.luau client/Controllers/InventoryController.luau client/Controllers/Unbox client/Controllers/VipChatTagController.luau"
CFILES="shared client/Controllers/UI client/Controllers/HudController.luau client/Controllers/RobuxShopController.luau client/Controllers/GiftController.luau"
for PART in ${PARTS:-serveur boutique}; do
	LIST="on paliers sanspass off id0 test memoire sansacces"
	[ "$PART" = "boutique" ] && LIST="on sanspass off id0 sansecran incomplet sanscroix"
	for PASS in ${PASSES:-$LIST}; do
		if [ "$PART" = "boutique" ]; then
			case "$PASS" in on | sanspass | off | id0 | sansecran | incomplet | sanscroix) ;; *) continue ;; esac
			COPY="$TMP/src-b-$PASS"
			if ! prepare "$COPY" "$PASS"; then failed=$((failed + 1)); continue; fi
			for name in RobuxTierCards UiMatchMockups RobuxShopFixes1612 RobuxShopV26Fixes1612; do
				perl -pi -e "s/^(\\t)$name = (true|false),/\${1}$name = true,/" "$COPY/shared/Config/Features.luau"
			done
			OUT="$TMP/cadeau.b.$PASS.luau"
			{
				printf -- '--!nocheck\nB1412_PASS = "v26"\nCADEAU_PASS = "%s"\n' "$PASS"
				if [ "${VERBOSE:-}" = "1" ]; then echo "VERBOSE = true"; fi
				cat "$A39/stubs.luau" "$A39/ext29.luau" "$A39/ext38.luau"
				sources "$COPY" "$CFILES"
				cat "$NOTES/a208-banc/common.luau"
				tr -d '\r' < "$B1412/pre.boutique.luau"
				cat "$A39/setup.luau"
				tr -d '\r' < "$ME/tests.boutique.luau"
			} > "$OUT"
			perl "$NOTES/pc3-lot98-bancs/uis/uis.pl" "$OUT" || { echo "  $PART $PASS : uis.pl en échec"; failed=$((failed + 1)); continue; }
			run "$PART $PASS" "$OUT"
			continue
		fi
		COPY="$TMP/src-$PASS"
		if ! prepare "$COPY" "$PASS"; then failed=$((failed + 1)); continue; fi
		OUT="$TMP/cadeau.$PASS.luau"
		{
			printf -- '--!nocheck\nCADEAU_PASS = "%s"\n' "$PASS"
			if [ "$PASS" = "off" ]; then
				echo 'CADEAU_QUEUE = { GiftInbox = { Player_6105 = { { Id = "Q-1", Key = "Cash30", From = 7000, FromName = "Zed", At = 3 }, { Id = "Q-2", Key = "CashTier4", From = 7000, FromName = "Zed", At = 4 } } } }'
			fi
			if [ "$PASS" = "sanspass" ] || [ "$PASS" = "on" ]; then
				echo 'CADEAU_QUEUE = { GiftInbox = { Player_6105 = { { Id = "Q-3", Key = "CashTier4", From = 7000, FromName = "Zed", At = 4 } } } }'
			fi
			if [ "${VERBOSE:-}" = "1" ]; then echo "VERBOSE = true"; fi
			cat "$P584/pre.luau"
			cat "$B53/stubs.luau" "$B53/ext29.luau" "$B53/ext38.luau" "$B53/ext46.luau" "$B53/stub-anticheat.luau" "$B53/ext51.luau" "$B53/ext53.luau" | sed -E 's/^(\t\tContentProvider = ContentProvider,)\r?$/\1 PolicyService = SERVER_POLICY,/'
			sources "$COPY" "$FILES"
			cat "$B53/features.luau" "$B53/setup51.luau" "$B53/setup53.luau" "$H266/setup266.luau"
			tr -d '\r' < "$ME/pre.luau"
			tr -d '\r' < "$ME/tests.luau"
		} > "$OUT"
		run "$PART $PASS" "$OUT"
	done
done

echo "$LABEL : $total vérification(s), $failed échec(s)"
exit $((failed > 0))
