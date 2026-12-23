#!/usr/bin/env bash
# Banc preuves1-divers (lot PREUVES-1, 17/12) : preuves des critères critiques (P0) sans preuve du suivi technique
# (docs/claude/chantier-tests/suivi-technique.tsv), une partie par critère, vrais modules du dépôt, attendus en littéraux.
#   chargement  T-474 : Skip du chargement visible à 5 s, entrée tout de suite (LoadingDone, contrôles rendus, aucune
#               erreur), et le tuto et les gains hors ligne ne sont plus retenus (vrai LoadingGate) ; faux Roblox d'a532 ;
#   armes       T-539 : 21 armes dans l'ordre (WeaponsV2), achat, équipement, vitrine de zone 1 en moins de coups qu'aux
#               poings ; vrais ShopService, ToolService, DataService sur le faux Roblox d'a53 ;
#   roue        T-797 : tour de roue en cours + sortie de la zone : écran fermé, lot donné et annoncé en notification, rien
#               perdu (WheelRewardsCloseOnLeave) ; vrais WheelService et WheelController (harnais de l843ferme) ;
#   boutique    T-858 : cartes « Soon » tant que les produits n'existent pas (Id 0), plus de « Soon » ensuite
#               (LockOffersL901, RobuxTierCardsV86, VipAndX2Boosts, ServerLuckLowPrices) ; vrai RobuxShopController (harnais
#               de boutique1412).
# Passes (preuves1-commun/passe.sh, vue PROD : chaque XDev prend la valeur de X) : « coupee » (interrupteurs de l'arbre
# testé) et « candidate » (plus les 106 X de la branche candidate/1712) ; la boutique ajoute « allumee » et « allumee-ids »
# (candidate + les 4 interrupteurs de T-858, éteints dans les deux, Ids des produits à 0 tels quels, puis Ids de banc).
# Pas de coupe.sh : l'arbre est joué tel quel. Mutants : mutants.sh (sortie dans mutants.out).
#   bash run.sh [racine du dépôt]      PARTS="chargement armes roue boutique" ; VERBOSE=1 : sortie complète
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
PASSE="$ME/../preuves1-commun/passe.sh"
LABEL="banc preuves1-divers (T-474, T-539, T-797, T-858)"
P584="$NOTES/a584-banc"
B53="$NOTES/a150-banc/autres-bancs/a53-banc"
H266="$NOTES/a266-banc"
A39="$NOTES/a164-banc/autres-bancs/a39-banc"
A532="$NOTES/a532-banc"
for f in "$PASSE" "$P584/pre.luau" "$B53/stubs.luau" "$H266/setup266.luau" "$A39/stubs.luau" "$NOTES/a208-banc/common.luau" "$A532/part-harness.luau" "$A532/tests.luau" "$NOTES/pc3-lot98-bancs/uis/uis.pl"; do
	[ -f "$f" ] || { echo "$LABEL : mise en place introuvable ($f) : 0 vérification(s), 1 échec(s)"; exit 1; }
done
TMP="$(mktemp -d)"; trap '[ -n "${KEEP:-}" ] || rm -rf "$TMP"' EXIT
[ -n "${KEEP:-}" ] && echo "dossier gardé : $TMP"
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
	[ "$c" -gt 0 ] || { echo "  $label : 0 vérification"; failed=$((failed + 1)); }
	total=$((total + c))
	failed=$((failed + f))
}
sources() { # sources <racine src> <liste de chemins sous src>
	(cd "$1" && find $2 -name '*.luau' | sort) | awk -v root="$1" '{ f = $0; p = root "/" f; rs = RS; RS = "^$"; c = ""; getline c < p; close(p); RS = rs; gsub(/\r/, "", c); printf "SOURCES[\"%s\"] = [==========[\n%s\n]==========]\n", f, c }'
}
# copie <passe> : copie de src de la passe (vue PROD), dans $TMP/src-<passe> ; code ≠ 0 si passe.sh échoue.
copie() {
	local p="$1" base="$1"
	case "$p" in allumee|allumee-ids) base=candidate ;; esac
	[ -d "$TMP/src-$p" ] && return 0
	bash "$PASSE" "$SRC" "$TMP/src-$p" "$base" || return 1
	# 23/12 : ces interrupteurs sont allumés dans le fichier depuis « plus aucune différence entre dev et prod » (Cantin 17/12, f0cd3ef2) :
	# les passes d'avant les coupent elles-mêmes.
	local coupe="" y
	case "$p" in coupee) coupe="WheelRewardsCloseOnLeave LockOffersL901 VipAndX2Boosts" ;; candidate) coupe="LockOffersL901 VipAndX2Boosts" ;; esac
	for y in $coupe; do
		perl -pi -e "s/^(\\t)($y|${y}Dev) = (true|false),/\${1}\${2} = false,/" "$TMP/src-$p/shared/Config/Features.luau"
		[ "$(grep -cE "^	($y|${y}Dev) = false," "$TMP/src-$p/shared/Config/Features.luau")" = "2" ] || { echo "  $p : $y pas coupé"; return 1; }
	done
	if [ "$base" != "$p" ]; then
		local F="$TMP/src-$p/shared/Config/Features.luau" name
		for name in LockOffersL901 RobuxTierCardsV86 VipAndX2Boosts ServerLuckLowPrices; do
			perl -pi -e "s/^(\\t)($name|${name}Dev) = (true|false),/\${1}\${2} = true,/" "$F"
			[ "$(grep -cE "^	($name|${name}Dev) = true," "$F")" = "2" ] || { echo "  $p : $name pas allumé"; return 1; }
		done
		if [ "$p" = "allumee" ]; then # produits créés depuis (L-886, L-901) : remis à 0 pour jouer « pas encore créé »
			perl -pi -e 's/(\{ Key = "(?:CashX2|SpeedX2|Lock10)", Id = )\d+,/${1}0,/' "$TMP/src-$p/shared/Config/Monetization.luau"
			[ "$(grep -cE 'Key = "(CashX2|SpeedX2|Lock10)", Id = 0,' "$TMP/src-$p/shared/Config/Monetization.luau")" = "3" ] || { echo "  $p : Ids pas remis à 0"; return 1; }
		fi
		if [ "$p" = "allumee-ids" ]; then
			local M="$TMP/src-$p/shared/Config/Monetization.luau" id
			perl -pi -e 's/(\{ Key = "CashX2", Id = )\d+,/${1}9201,/; s/(\{ Key = "SpeedX2", Id = )\d+,/${1}9202,/; s/(\{ Key = "Lock10", Id = )\d+,/${1}9203,/' "$M"
			for id in 9201 9202 9203; do grep -q "Id = $id," "$M" || { echo "  $p : Id de banc $id pas posé"; return 1; }; done
		fi
	fi
	return 0
}
# Assemblage du faux Roblox d'a53 (comme l843ferme et boutique1412, partie serveur).
FILES53="shared server/Services/QuestService.luau server/Services/WheelService.luau server/Services/Prize server/Services/RewardService.luau server/Services/InventoryService.luau server/Services/IndexService.luau server/Services/MonetizationService.luau server/Services/DataService.luau server/Services/DisplayService.luau server/Services/PlotService.luau server/Services/TrainingService.luau server/Services/UnboxService.luau server/Services/StatsService.luau server/Services/ToolService.luau server/Services/ShopService.luau server/Services/CosmeticService.luau client/Controllers/RewardsController.luau client/Controllers/QuestController.luau client/Controllers/WheelController.luau client/Controllers/UI client/Controllers/UnboxController.luau client/Controllers/InventoryController.luau client/Controllers/Unbox"
assemble53() { # assemble53 <copie> <passe> <tests> <sortie>
	{
		printf -- '--!nocheck\nP1_PASS = "%s"\n' "$2"
		if [ "${VERBOSE:-}" = "1" ]; then echo "VERBOSE = true"; fi
		cat "$P584/pre.luau"
		cat "$B53/stubs.luau" "$B53/ext29.luau" "$B53/ext38.luau" "$B53/ext46.luau" "$B53/stub-anticheat.luau" "$B53/ext51.luau" "$B53/ext53.luau" | sed -E 's/^(\t\tContentProvider = ContentProvider,)\r?$/\1 PolicyService = SERVER_POLICY,/'
		sources "$1" "$FILES53"
		cat "$B53/features.luau" "$B53/setup51.luau" "$B53/setup53.luau" "$H266/setup266.luau"
		tr -d '\r' < "$3"
	} > "$4"
}

for PART in ${PARTS:-chargement armes roue boutique}; do
	PASSES="coupee candidate"
	[ "$PART" = "boutique" ] && PASSES="coupee candidate allumee allumee-ids"
	for PASS in $PASSES; do
		if ! copie "$PASS"; then failed=$((failed + 1)); continue; fi
		COPY="$TMP/src-$PASS"
		OUT="$TMP/$PART.$PASS.luau"
		case "$PART" in
		roue | armes)
			assemble53 "$COPY" "$PASS" "$ME/$PART.luau" "$OUT"
			;;
		boutique)
			{
				printf -- '--!nocheck\nP1_PASS = "%s"\n' "$PASS"
				if [ "${VERBOSE:-}" = "1" ]; then echo "VERBOSE = true"; fi
				cat "$A39/stubs.luau" "$A39/ext29.luau" "$A39/ext38.luau"
				sources "$COPY" "shared client/Controllers/UI client/Controllers/HudController.luau client/Controllers/RobuxShopController.luau"
				cat "$NOTES/a208-banc/common.luau"
				tr -d '\r' < "$ME/pre.boutique.luau"
				cat "$A39/setup.luau"
				tr -d '\r' < "$ME/boutique.luau"
			} > "$OUT"
			perl "$NOTES/pc3-lot98-bancs/uis/uis.pl" "$OUT" || { echo "  $PART $PASS : uis.pl en échec"; failed=$((failed + 1)); continue; }
			;;
		chargement)
			F="$COPY/shared/Config/Features.luau"
			LR=$(grep -oE "^	LoadingReal = (true|false)," "$F" | sed -E 's/.*= (true|false),/\1/')
			LRD=$(grep -oE "^	LoadingRealDev = (true|false)," "$F" | sed -E 's/.*= (true|false),/\1/')
			[ -n "$LR" ] && [ -n "$LRD" ] || { echo "  $PART $PASS : LoadingReal introuvable"; failed=$((failed + 1)); continue; }
			{
				echo "--!nocheck"
				if [ "${VERBOSE:-}" = "1" ]; then echo "VERBOSE = true"; else echo "VERBOSE = false"; fi
				echo "SOURCES = {}"
				printf '%s\n' first/LoadingScreen.local.luau first/LoadingConfig.luau first/LoadingFlow.luau shared/LoadingGate.luau client/Controllers/TutorialController.luau client/Controllers/OfflineController.luau | awk -v root="$COPY" '{ f = $0; p = root "/" f; rs = RS; RS = "^$"; c = ""; getline c < p; close(p); RS = rs; gsub(/\r/, "", c); printf "SOURCES[\"%s\"] = [==========[\n%s\n]==========]\n", f, c }'
				tr -d '\r' < "$A532/part-harness.luau"
				tr -d '\r' < "$A532/part-screen.luau"
				# Les définitions du banc a532 (faux monde, launch, advance, reset, check, plan), sans ses tests.
				tr -d '\r' < "$A532/tests.luau" | awk '/^-- F1, F2 : LoadingFlow seul/ { exit } { print }'
				echo "P1_PASS = \"$PASS\""
				echo "PROD_FEATURES = { LoadingReal = $LR, LoadingRealDev = $LRD }"
				tr -d '\r' < "$ME/chargement.luau"
			} > "$OUT"
			;;
		esac
		run "$PART $PASS" "$OUT"
	done
done

echo "$LABEL : $total vérification(s), $failed échec(s)"
exit $((failed > 0))
