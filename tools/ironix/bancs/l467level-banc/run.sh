#!/usr/bin/env bash
# Banc l467level (L-467 partie 1, Cantin 15/12 tard : « 5 produits +1 LEVEL, 19 à 299 R$ » ; Features.TreadmillLevelRobux) :
# vrais MonetizationService, ShopService, DataService et UpgradeController (client) sur le faux Roblox d'a53 (comme l911),
# panneau UpgradeSign de Clément refait ici (noms de la place DEV : Board, SignGui, BuyButton.Price, RobuxButton.Price).
#   on    interrupteur allumé, produits 9701 à 9705 (Ids de banc), tuto sans offre payante (TutorialNoPaidOffers) allumé ;
#   noid  interrupteur allumé, Ids à 0 (produits pas créés) : bouton caché, aucune fenêtre, reçu inconnu ;
#   off   interrupteur coupé, Ids 9701 à 9705 : bouton caché, remote inerte, aucune fenêtre (un reçu payé reste livré) ;
#   prod  retour arrière en PROD (TreadmillLevelRobux coupé, …Dev allumé) dans un jeu non DEV, Ids 9701 à 9705 : comme off ;
#   shopoff  interrupteur allumé, boutique Robux coupée (RobuxShop) : bouton caché, aucune fenêtre, reçu gardé pour plus tard ;
#   test  interrupteur allumé, achats coupés (PurchasesDisabled, jeu TEST : Ids lus 0) : bouton caché, reçu NotProcessedYet.
# Sur la base (sans Features.TreadmillLevelRobux) : ROUGE (interrupteurs pas posés).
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
LABEL="banc l467level (+1 LEVEL du tapis en Robux)"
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

FILES="shared server/Services/QuestService.luau server/Services/WheelService.luau server/Services/Prize server/Services/RewardService.luau server/Services/InventoryService.luau server/Services/IndexService.luau server/Services/MonetizationService.luau server/Services/DataService.luau server/Services/DisplayService.luau server/Services/PlotService.luau server/Services/TrainingService.luau server/Services/UnboxService.luau server/Services/StatsService.luau server/Services/ToolService.luau server/Services/ShopService.luau server/Services/CosmeticService.luau client/Controllers/RewardsController.luau client/Controllers/QuestController.luau client/Controllers/WheelController.luau client/Controllers/UI client/Controllers/UnboxController.luau client/Controllers/InventoryController.luau client/Controllers/Unbox client/Controllers/UpgradeController.luau"
for PASS in ${L467_PASSES:-on noid off prod shopoff test}; do
	COPY="$TMP/src-$PASS"
	rm -rf "$COPY"
	cp -r "$SRC" "$COPY"
	M="$COPY/shared/Config/Monetization.luau"
	F="$COPY/shared/Config/Features.luau"
	P="$COPY/shared/Config/ProductIds.luau"
	if [ "$PASS" = "off" ]; then V=false; VD=false; elif [ "$PASS" = "prod" ]; then V=false; VD=true; else V=true; VD=false; fi
	if [ "$PASS" = "shopoff" ]; then SHOP=false; else SHOP=true; fi
	# 23/12 : allumé partout depuis le 17/12 (f0cd3ef2, Cantin : plus aucune différence entre DEV et PROD) : la passe prod pose
	# elle-même X coupé et XDev allumé (retour arrière), la passe on est le jeu d'aujourd'hui.
	perl -pi -e "s/^(\\t)TreadmillLevelRobux = (true|false),/\${1}TreadmillLevelRobux = $V,/; s/^(\\t)TreadmillLevelRobuxDev = (true|false),/\${1}TreadmillLevelRobuxDev = $VD,/" "$F"
	perl -pi -e "s/^(\\t)TutorialNoPaidOffers = (true|false),/\${1}TutorialNoPaidOffers = true,/; s/^(\\t)RobuxShop = (true|false),/\${1}RobuxShop = $SHOP,/" "$F"
	if [ "$PASS" = "test" ]; then
		perl -pi -e 's/^local PURCHASES_OFF = IS_TEST or PURCHASES_CUT\r?$/local PURCHASES_OFF = true -- banc l467level : jeu TEST/' "$P"
		if ! grep -q "^local PURCHASES_OFF = true" "$P"; then echo "  $PASS : achats coupés pas posés"; failed=$((failed + 1)); continue; fi
	fi
	if ! grep -qE "^	RobuxShop = $SHOP," "$F"; then echo "  $PASS : RobuxShop pas posé"; failed=$((failed + 1)); continue; fi
	# 23/12 : les vrais produits existent depuis le 17/12 (d6d8c02d) : Ids de banc à leur place, 0 pour la passe noid.
	if [ "$PASS" = "noid" ]; then
		perl -pi -e 's/^(\t\t\t\{ Id = )\d+(, Price = (?:19|39|79|149|299), UpTo = \d+ \},)/${1}0$2/' "$M"
		if [ "$(grep -cE "^			\{ Id = 0, Price = (19|39|79|149|299), UpTo" "$M")" != "5" ]; then echo "  $PASS : Ids pas remis à 0"; failed=$((failed + 1)); continue; fi
	else
		perl -pi -e 's/^(\t\t\t\{ Id = )\d+(, Price = )(19|39|79|149|299)(, UpTo = \d+ \},)/$1 . {19=>9701,39=>9702,79=>9703,149=>9704,299=>9705}->{$3} . $2 . $3 . $4/e' "$M"
	fi
	if ! grep -qE "^	TreadmillLevelRobux = $V," "$F" || ! grep -qE "^	TreadmillLevelRobuxDev = $VD," "$F"; then echo "  $PASS : interrupteurs pas posés (pas de Features.TreadmillLevelRobux)"; failed=$((failed + 1)); continue; fi
	if [ "$PASS" != "noid" ] && [ "$(grep -cE "^			\{ Id = 970[1-5], Price = " "$M")" != "5" ]; then echo "  $PASS : Ids de banc pas posés (pas de Monetization.LevelSkip)"; failed=$((failed + 1)); continue; fi
	OUT="$TMP/l467level.$PASS.luau"
	{
		printf -- '--!nocheck\nL467_PASS = "%s"\n' "$PASS"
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
