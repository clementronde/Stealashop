#!/usr/bin/env bash
# Banc bouclierachat (L-981, Cantin 22/12 ; Features.BaseShield, BaseShieldShop) : achat du bouclier de base en Robux. Vrais
# MonetizationService (ProcessReceipt), DataService, BaseShieldService, PlotService et Config sur le faux Roblox d'a53 (comme
# cadeau) ; porte (WindowService) et vol (PvPService) en bouchons. Sur des copies de src où les Ids de banc 9101, 9102 et 9103
# sont posés (le dépôt garde les Ids à 0) :
#   on      bouclier et vente allumés : reçu rejoué, deux achats à la suite, erreur avant et après l'écriture du temps, départ
#           avant la confirmation, serveur perdu, autre serveur, bouclier coupé en route ;
#   id0     vente allumée, Ids à 0 : ni carte ni achat ;
#   off     vente coupée, produits créés : ni carte ni fenêtre d'achat, mais un reçu payé et une dette sont livrés, une fois ;
#   coupe   bouclier coupé, vente allumée, produits créés : reçu laissé à Roblox, dette gardée, rien d'écrit ;
#   depot   le dépôt tel quel, jeu PROD : ni carte ni achat, rien d'écrit ;
#   Toutes les passes : Lock 10 min retiré de la boutique seulement en passe on, ses reçus et cadeaux payés toujours livrés.
#   mut-*   la passe visée avec une ligne du vrai code cassée : au moins un échec attendu.
#   bash run.sh [racine du dépôt] [passes…]      VERBOSE=1 : sortie complète
set -u
ME="$(cd "$(dirname "$0")" && pwd)"
if [ -z "${NOTES:-}" ]; then
	BASE="${LOCALAPPDATA:-$HOME/AppData/Local}"
	command -v cygpath >/dev/null 2>&1 && BASE="$(cygpath -u "$BASE")"
	for d in "$BASE"/Claude-Data/*/side-session-notes/local_8069c51a-7fa2-4234-b865-b99cadfc62e3; do
		[ -d "$d" ] && { NOTES="$d"; break; }
	done
fi
ROOT="${1:-/c/StealAShop}"
ROOT="${ROOT%/src}"
shift || true
SRC="$ROOT/src"
LUAU="$HOME/.rokit/bin/luau.exe"
LABEL="banc bouclierachat (achat du bouclier de base, L-981)"
if ! grep -q "BaseShieldShop = " "$SRC/shared/Config/Features.luau" 2>/dev/null; then
	echo "$LABEL : SAUTÉ, pas de Features.BaseShieldShop : 0 vérification(s), 0 échec(s)"
	exit 0
fi
P584="$NOTES/a584-banc"
B53="$NOTES/a150-banc/autres-bancs/a53-banc"
H266="$NOTES/a266-banc"
TMP="$(mktemp -d)"; trap 'rm -rf "$TMP"' EXIT
total=0
failed=0
sources() { # sources <racine src> <liste de chemins sous src>
	(cd "$1" && find $2 -name '*.luau' | sort) | awk -v root="$1" '{ f = $0; p = root "/" f; rs = RS; RS = "^$"; c = ""; getline c < p; close(p); RS = rs; gsub(/\r/, "", c); printf "SOURCES[\"%s\"] = [==========[\n%s\n]==========]\n", f, c }'
}
subst() { # subst <fichier> <motif perl> <remplacement> : le motif doit y être exactement une fois
	local got
	got=$(FROM="$2" perl -0ne 'my $f = $ENV{FROM}; my $c = () = /$f/mg; print $c' "$1")
	if [ "$got" != "1" ]; then echo "  réglage ou mutant : motif « $2 » trouvé $got fois dans $(basename "$1")"; return 1; fi
	FROM="$2" TO="$3" perl -0pi -e 'my ($f, $t) = ($ENV{FROM}, $ENV{TO}); s/$f/$t/mg' "$1"
}
flag() { # flag <Features.luau> <nom> <valeur>
	perl -pi -e "s/^(\\t)$2 = (true|false),/\${1}$2 = $3,/" "$1"
	grep -qE "^	$2 = $3," "$1" || { echo "  interrupteur $2 pas posé"; return 1; }
}
prepare() { # prepare <copie> <passe> <mutant>
	local COPY="$1" PASS="$2" F M B S
	cp -r "$SRC" "$COPY"
	F="$COPY/shared/Config/Features.luau"
	M="$COPY/shared/Config/Monetization.luau"
	B="$COPY/server/Services/BaseShieldService.luau"
	S="$COPY/server/Services/MonetizationService.luau"
	flag "$F" RobuxShop true && flag "$F" GrantEffectLast true || return 1
	if [ "$PASS" != "depot" ]; then
		flag "$F" BaseShieldDev false && flag "$F" BaseShieldShopDev false || return 1
		flag "$F" BaseShield "$([ "$PASS" = coupe ] && echo false || echo true)" || return 1
		flag "$F" BaseShieldShop "$([ "$PASS" = off ] && echo false || echo true)" || return 1
		# 26/12 : les trois produits PROD sont créés ; la passe id0 remet 0 elle-même.
		if [ "$PASS" = "id0" ]; then IDS='BaseShield1h = 0, BaseShield24h = 0, BaseShield72h = 0'; else IDS='BaseShield1h = 9101, BaseShield24h = 9102, BaseShield72h = 9103'; fi
		subst "$M" 'BaseShield1h = 3752449877, BaseShield24h = 3752449881, BaseShield72h = 3752449890' "$IDS" || return 1
	fi
	case "$3" in
		"") ;;
		deuxfois) subst "$B" '\tif not ok then\r?\n\t\twarn\(`\[BaseShieldService\] \{player\.Name\} : bouclier écrit' $'\tif not ok then\n\t\terror(err)\n\t\twarn(`[BaseShieldService] {player.Name} : bouclier écrit' ;;
		sauvetot) subst "$B" '\textend\(player, data, duration, MESSAGES\.Added\)' $'\textend(player, data, duration, MESSAGES.Added)\n\tDataService.Save(player)' ;;
		perdu) subst "$S" 'if ok ~= true then\r?\n\t\terror\(`BaseShieldService' $'if false then\n\t\terror(`BaseShieldService' ;;
		recu) subst "$S" 'if not MonetizationService\.BaseShield\.deliverable\(sale\.product\) then' 'if not sale.product.Ready then' ;;
		dette) subst "$S" 'or not MonetizationService\.BaseShield\.deliverable\(sale\.product\) then' 'or not sale.product.Ready then' ;;
		coupure) subst "$S" 'return if shield\.IsOn\(\) then nil else' 'return if true then nil else' && subst "$B" 'if not BaseShieldService\.IsOn\(\) then\r?\n\t\treturn false, "shield disabled"' $'if false then\n\t\treturn false, "shield disabled"' ;;
		essais) subst "$S" 'return if shield\.IsOn\(\) then nil else' 'return if true then nil else' ;;
		duree) subst "$S" 'GrantFor\(player, product\.ShieldSeconds :: number\)' 'GrantFor(player, 3600)' ;;
		ecrase) subst "$B" 'math\.max\(serverNow\(\), before\) \+ seconds' 'serverNow() + seconds' ;;
		soon) subst "$M" 'if product\.ShieldSeconds ~= nil and product\.Id == 0 then' 'if false then' ;;
		vente) subst "$M" 'switchOn\("BaseShield"\) and switchOn\("BaseShieldShop"\)' 'switchOn("BaseShield")' ;;
		lockreste) subst "$M" 'or \(key == "Lock10" and shieldOnSale\)' '' ;;
		lockperdu) subst "$S" 'return product\.Ready or' 'return (product.Ready and not Monetization.OfferHidden(product.Key)) or' ;;
		lockcadeau) subst "$M" 'if Monetization\.OfferHidden\(offer\.Key\) or \(offer\.Kind == "Pass" and not Monetization\.GiftPassesOn\(\)\) then' 'if offer.Kind == "Pass" and not Monetization.GiftPassesOn() then' ;;
		locktot | lockid0) subst "$M" 'shieldOnSale = shieldOnSale or \(product\.ShieldSeconds ~= nil and product\.Ready\)' "shieldOnSale = shieldOnSale or $([ "$3" = locktot ] && echo product.ShieldSeconds ~= nil || echo 'switchOn("BaseShieldShop")')" ;;
		prix) subst "$COPY/shared/Config/BaseShield.luau" 'Price = 19, Tier' 'Price = 49, Tier' ;;
		sanslui) subst "$M" 'switchOn\("BaseShield"\) and switchOn\("BaseShieldShop"\)' 'switchOn("BaseShieldShop")' ;;
		*) echo "  mutant inconnu : $3"; return 1 ;;
	esac
}
FILES="shared server/Services/QuestService.luau server/Services/WheelService.luau server/Services/Prize server/Services/RewardService.luau server/Services/InventoryService.luau server/Services/IndexService.luau server/Services/MonetizationService.luau server/Services/BaseShieldService.luau server/Services/DataService.luau server/Services/DisplayService.luau server/Services/PlotService.luau server/Services/TrainingService.luau server/Services/UnboxService.luau server/Services/StatsService.luau server/Services/ToolService.luau server/Services/ShopService.luau server/Services/CosmeticService.luau client/Controllers/RewardsController.luau client/Controllers/QuestController.luau client/Controllers/WheelController.luau client/Controllers/UI client/Controllers/UnboxController.luau client/Controllers/InventoryController.luau client/Controllers/Unbox"
for NAME in ${*:-on id0 off coupe depot mut-deuxfois mut-sauvetot mut-perdu mut-recu mut-dette mut-coupure mut-essais mut-duree mut-ecrase mut-soon mut-vente mut-sanslui mut-lockreste mut-lockperdu mut-lockcadeau mut-locktot mut-lockid0 mut-prix}; do
	MUT=""
	PASS="$NAME"
	case "$NAME" in
		mut-soon | mut-lockid0) MUT="${NAME#mut-}"; PASS=id0 ;;
		mut-locktot) MUT=locktot; PASS=off ;;
		mut-vente) MUT=vente; PASS=off ;;
		mut-sanslui) MUT=sanslui; PASS=coupe ;;
		mut-recu | mut-dette) MUT="${NAME#mut-}"; PASS=off ;;
		mut-essais) MUT=essais; PASS=coupe ;;
		mut-*) MUT="${NAME#mut-}"; PASS=on ;;
	esac
	COPY="$TMP/src-$NAME"
	if ! prepare "$COPY" "$PASS" "$MUT"; then failed=$((failed + 1)); continue; fi
	OUT="$TMP/$NAME.luau"
	{
		printf -- '--!nocheck\nSHIELD_PASS = "%s"\n' "$PASS"
		if [ "${VERBOSE:-}" = "1" ]; then echo "VERBOSE = true"; fi
		cat "$P584/pre.luau"
		cat "$B53/stubs.luau" "$B53/ext29.luau" "$B53/ext38.luau" "$B53/ext46.luau" "$B53/stub-anticheat.luau" "$B53/ext51.luau" "$B53/ext53.luau" | sed -E 's/^(\t\tContentProvider = ContentProvider,)\r?$/\1 PolicyService = SERVER_POLICY,/'
		sources "$COPY" "$FILES"
		cat "$B53/features.luau" "$B53/setup51.luau" "$B53/setup53.luau" "$H266/setup266.luau"
		tr -d '\r' < "$ME/tests.luau"
	} > "$OUT"
	out=$("$LUAU" "$(cygpath -w "$OUT")" 2>&1)
	line=$(printf '%s\n' "$out" | grep -oE "[0-9]+ vérification\(s\), [0-9]+ échec\(s\)$" | tail -1)
	if [ -z "$line" ]; then
		printf '%s\n' "$out" | tail -25 | sed "s/^/[$NAME] /"
		echo "  $NAME : arrêté avant la fin (erreur ci-dessus)"
		failed=$((failed + 1))
		continue
	fi
	c="${line%% *}"
	f=$(printf '%s' "$line" | sed -E 's/.*, ([0-9]+) échec.*/\1/')
	if [ -n "$MUT" ]; then
		total=$((total + 1))
		if [ "$f" = "0" ]; then echo "  ÉCHEC $NAME : resté vert"; failed=$((failed + 1)); else echo "  $NAME : rouge comme attendu ($(printf '%s\n' "$out" | grep "ÉCHEC" | head -1 | sed -E 's/^ *//' | cut -c1-150))"; fi
		continue
	fi
	if [ "${VERBOSE:-}" = "1" ]; then printf '%s\n' "$out"; else printf '%s\n' "$out" | grep -E "ÉCHEC|ERREUR|attempt to" | sed "s/^/[$NAME] /" | head -40 || true; fi
	echo "  $NAME : $c vérification(s), $f échec(s)"
	total=$((total + c))
	failed=$((failed + f))
done
echo "$LABEL : $total vérification(s), $failed échec(s)"
exit $((failed > 0))
