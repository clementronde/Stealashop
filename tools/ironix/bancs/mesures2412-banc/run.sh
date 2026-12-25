#!/usr/bin/env bash
# Banc mesures2412 (L-1048, 24/12 ; Features.FrictionMeasures) : ce qui bloque un joueur, ce qu'il abandonne, d'où il part. Attentes
# en littéraux ; Config/Features lu tel quel (jeu DEV : allumé ; jeu PROD : coupé).
#   boutique  vrais ShopService, WindowService, InventoryService, TrainingService, DataService, FunnelService (faux Roblox d'a53) ;
#   sansoffre la même partie, les trois offres du 24/12 coupées (CashShortOffer, WeaponOfferOnFail, DisplayOfferOnFull) : les refus se
#             comptent pareil ;
#   couloir   vrais StoreHeistService, CarryService, GuardService, BatService (faux Roblox d'a202) ;
#   verrou    vrais SkillTreeService, PvPService, WindowService (faux Roblox d'a32) ;
#   regles    ce que ces services ne rejouent pas simplement : nuit, tuto, première partie, serveur qui ferme (signaux lancés à la main) ;
#   client    vrai FrictionController ;
#   heure     une heure de jeu à 6 joueurs, et la pire minute, contre les limites de Roblox (vrais TelemetryService, Telemetry/*,
#             FunnelService, TutorialTelemetry).
# Pour les trois premières, en plus de « allumé » : la même partie rejouée sans la mesure (arbre de BASE, sinon ce src sans ses deux
# modules et sans son remote), au DEV puis en PROD : mêmes envois d'avant, à la seconde près ; en PROD, aucun neuf.
#   bash run.sh [racine] [parties…]   VERBOSE=1 ; MUTANT=<nom> (mutants.sh) ; BASE=<racine d'un autre arbre>
set -u
ME="$(cd "$(dirname "$0")" && pwd)"
if [ -z "${NOTES:-}" ]; then
	BASEDIR="${LOCALAPPDATA:-$HOME/AppData/Local}"
	command -v cygpath >/dev/null 2>&1 && BASEDIR="$(cygpath -u "$BASEDIR")"
	for d in "$BASEDIR"/Claude-Data/*/side-session-notes/local_8069c51a-7fa2-4234-b865-b99cadfc62e3; do [ -d "$d" ] && { NOTES="$d"; break; }; done
fi
ROOT="${1:-$(git -C "$ME" rev-parse --show-toplevel)}"; ROOT="${ROOT%/src}"; shift || true
PARTS="${*:-boutique sansoffre couloir verrou regles client heure}"
LUAU="$HOME/.rokit/bin/luau.exe"
LABEL="banc mesures2412 (blocages, abandons, départs)"
B53="${NOTES:-}/a150-banc/autres-bancs/a53-banc"; A30="${NOTES:-}/a66-banc/autres-bancs/a30-banc"; A32="${NOTES:-}/a37-banc/autres-bancs/a32-banc"
for f in "$B53/stubs.luau" "$A30/stubs.luau" "$A32/stubs.luau"; do [ -f "$f" ] || { echo "$LABEL : faux Roblox introuvable : 0 vérification(s), 1 échec(s)"; exit 1; }; done
[ -f "$ROOT/src/server/Services/Telemetry/Friction.luau" ] || { echo "$LABEL : SAUTÉ (arbre sans Telemetry/Friction), 0 vérification(s), 0 échec(s)"; exit 0; }
TMP="$(mktemp -d)"; trap 'rm -rf "${TMP:?}"' EXIT
total=0; failed=0
S=server/Services
sources() { # <src> <chemins>
	(cd "$1" && find $2 -name '*.luau' 2>/dev/null | sort) | awk -v root="$1" '{ f = $0; p = root "/" f; rs = RS; RS = "^$"; c = ""; getline c < p; close(p); RS = rs; gsub(/\r/, "", c); printf "SOURCES[\"%s\"] = [==========[\n%s\n]==========]\n", f, c }'
}
OFFRES='s/^(\t(CashShortOffer|WeaponOfferOnFail|DisplayOfferOnFull)Dev = )true,/${1}false,/'
copie() { # <arbre> <Dev|Prod> <avec|sans|reel> <dossier> ; Prod avec : interrupteur coupé ; reel : le fichier tel quel
	cp -r "$1" "$4"
	perl -pi -e "s/^local ENVIRONMENT: Environment = \"Auto\"/local ENVIRONMENT: Environment = \"$2\"/" "$4/shared/Config/ProductIds.luau"
	grep -q "^local ENVIRONMENT: Environment = \"$2\"" "$4/shared/Config/ProductIds.luau" || return 1
	if [ "$2$3" = Prodavec ]; then # 25/12 (Cantin) : allumé en PROD aussi ; la passe « coupé » le coupe ici
		perl -pi -e 's/^(\t)FrictionMeasures = true,/${1}FrictionMeasures = false,/' "$4/shared/Config/Features.luau"
		grep -qE "^	FrictionMeasures = false," "$4/shared/Config/Features.luau" || return 1
	fi
	if [ "$3" = sans ]; then
		rm -f "$4/$S/Telemetry/Friction.luau" "$4/shared/Friction.luau"
		perl -0777 -pi -e 's/\r//g; s/\t\tName = "Friction",\n/\t\tName = "FrictionAbsent",\n/' "$4/shared/Net/Definitions.luau"
	elif [ -n "${MUTANT:-}" ]; then
		perl "$ME/mutant.pl" "$MUTANT" "$4" || return 1
	fi
}
ANA='s/^(\t\tContentProvider = ContentProvider,)\r?$/\1 AnalyticsService = ANALYTICS, PolicyService = SERVER_POLICY, GuiService = GUISERVICE, Stats = STATS, MarketplaceService = MARCHE,/'
entete() { # <ALLUME>
	printf -- '--!nocheck\nALLUME = %s\n' "$1"; [ "${VERBOSE:-}" = 1 ] && echo "VERBOSE = true"
	[ "${DIAG:-}" = 1 ] && echo "DIAG = true"
}
assemble() { # <partie> <src> <ALLUME>
	entete "$3"
	case "$1" in
	boutique | sansoffre)
		cat "$NOTES/a584-banc/pre.luau"
		{ tr -d '\r' < "$ME/commun.luau"; cat "$B53/stubs.luau"; tr -d '\r' < "$ME/apres.luau"; cat "$B53/ext29.luau" "$B53/ext38.luau" "$B53/ext46.luau" "$B53/stub-anticheat.luau" "$B53/ext51.luau" "$B53/ext53.luau"; } | sed -E "$ANA"
		local f="shared client/Controllers/UI client/Controllers/Unbox $S/Prize $S/Telemetry" x
		for x in QuestService WheelService RewardService InventoryService IndexService MonetizationService DataService DisplayService PlotService TrainingService UnboxService StatsService ToolService ShopService CosmeticService WindowService TelemetryService FunnelService; do f="$f $S/$x.luau"; done
		for x in RewardsController QuestController WheelController UnboxController InventoryController; do f="$f client/Controllers/$x.luau"; done
		sources "$2" "$f"
		cat "$B53/features.luau" "$B53/setup51.luau" "$B53/setup53.luau" "$NOTES/a266-banc/setup266.luau"
		;;
	couloir)
		{ tr -d '\r' < "$ME/commun.luau"; cat "$A30/stubs.luau"; tr -d '\r' < "$ME/apres.luau"; } | sed -E "$ANA"
		cat "$A30/../stub-anticheat.luau"
		local f="shared $S/Heist $S/Guard $S/Bat $S/Carry $S/Telemetry client/Controllers/BatController.luau client/Controllers/HitController.luau client/Controllers/TruckController.luau" x
		for x in BatService CarryService GuardService StoreHeistService WindowService ToolService StatsService TruckEventService TelemetryService; do f="$f $S/$x.luau"; done
		sources "$2" "$f"
		cat "$NOTES/a134-banc/levier-force.luau" "$NOTES/a134-banc/coups-en-rafale.luau" "$NOTES/a202-banc/pre.luau"
		cat "$A30/setup.luau" "$NOTES/a114-banc/autres-bancs/a103-banc/head.luau" "$NOTES/a202-banc/head.luau" "$NOTES/a453-banc/harnais/head453.luau"
		;;
	verrou)
		{ tr -d '\r' < "$ME/commun.luau"; cat "$A32/stubs.luau"; tr -d '\r' < "$ME/apres.luau"; cat "$A32/ext29.luau" "$A32/ext32.luau"; } | sed -E "$ANA"
		cat "$A32/../stub-anticheat.luau"
		local f="shared client/Controllers/UI $S/PvP $S/Telemetry client/Controllers/TheftAlertController.luau client/Controllers/BatController.luau client/Controllers/ShelfBoxController.luau" x
		for x in TheftAlertService PvPService BatService StatsService DisplayService PlotService WindowService CarryService SkillTreeService TelemetryService; do f="$f $S/$x.luau"; done
		sources "$2" "$f"
		cat "$A32/setup.luau"
		;;
	client | regles | heure)
		local f="shared $S/TelemetryService.luau $S/Telemetry $S/FunnelService.luau $S/TutorialTelemetry.luau client/Controllers/FrictionController.luau"
		{ tr -d '\r' < "$ME/commun.luau"; cat "$A30/stubs.luau"; tr -d '\r' < "$ME/apres.luau"; } | sed -E "$ANA"
		sources "$2" "$f"
		[ "$1" = client ] || tr -d '\r' < "$ME/monde.luau"
		;;
	*) return 1 ;;
	esac
	tr -d '\r' < "$ME/$([ "$1" = sansoffre ] && echo boutique || echo "$1").luau"
}
jouer() { # <partie> <src> <ALLUME> <étiquette> : sortie dans $TMP/<étiquette>.out
	local F="$TMP/$4.luau" out line c f
	assemble "$1" "$2" "$3" > "$F" || { echo "  $4 : partie inconnue"; failed=$((failed + 1)); return 1; }
	[ "$1" = couloir ] && sed -E -i -f "$NOTES/f56-banc/patches/a202.sed" "$F"
	timeout 550 "$LUAU" "$(cygpath -w "$F")" > "$TMP/$4.out" 2>&1
	out="$TMP/$4.out"
	line=$(grep -oE "[0-9]+ vérification\(s\), [0-9]+ échec\(s\)$" "$out" | tail -1)
	if [ -z "$line" ]; then grep -vE '^\[[EN]\]' "$out" | tail -20; echo "  $4 : arrêté avant la fin"; failed=$((failed + 1)); return 1; fi
	if [ "${VERBOSE:-}${DIAG:-}" != "" ]; then cat "$out"; else { grep -E "ÉCHEC|^BUDGET" "$out" | head -30; grep -E "ERREUR|attempt to" "$out" | head -10; } | sed "s/^/[$4] /"; fi
	c=${line%% *}; f=$(printf '%s' "$line" | sed -E 's/.*, ([0-9]+) échec.*/\1/')
	echo "  $4 : $c contrôles, $f raté(s)"; total=$((total + c)); failed=$((failed + f))
}
pareil() { # <quoi> <sortie de référence> <sortie>
	local n; n=$(grep -c '^\[E\]' "$2")
	total=$((total + 1))
	if [ "$n" -gt 3 ] && cmp -s <(grep '^\[E\]' "$2" | sort) <(grep '^\[E\]' "$3" | sort); then echo "  $1 : $n envois d'avant identiques"
	else failed=$((failed + 1)); echo "  ÉCHEC $1 : envois d'avant différents ($n)"; diff <(grep '^\[E\]' "$2") <(grep '^\[E\]' "$3") | head -10; fi
}
REF="${BASE:-$ROOT}"; REF="${REF%/src}"
SANS="sans"; [ -n "${BASE:-}" ] && SANS="avec"
for part in $PARTS; do
	case "$part" in
	boutique | couloir | verrou)
		copie "$ROOT/src" Dev avec "$TMP/$part-dev" || { echo "  $part : copie ou mutant pas posé"; failed=$((failed + 1)); continue; }
		jouer "$part" "$TMP/$part-dev" true "$part-dev" || continue
		[ -n "${MUTANT:-}" ] && [ "${COMPARER:-}" != 1 ] && continue
		copie "$ROOT/src" Prod avec "$TMP/$part-prod" && jouer "$part" "$TMP/$part-prod" false "$part-prod" || continue
		[ "$part" = boutique ] && copie "$ROOT/src" Prod reel "$TMP/$part-prodreel" && jouer "$part" "$TMP/$part-prodreel" true "$part-prodreel" # PROD, fichier tel quel
		for E in Dev Prod; do
			(MUTANT=; copie "$REF/src" $E $SANS "$TMP/$part-ref$E") && jouer "$part" "$TMP/$part-ref$E" false "$part-ref$E"
		done
		pareil "$part, allumé" "$TMP/$part-refDev.out" "$TMP/$part-dev.out"
		pareil "$part, coupé" "$TMP/$part-refProd.out" "$TMP/$part-prod.out"
		total=$((total + 1)); grep -q '^\[N\]' "$TMP/$part-prod.out" && { failed=$((failed + 1)); echo "  ÉCHEC $part, coupé : un événement neuf est parti"; }
		;;
	client | sansoffre | regles | heure)
		copie "$ROOT/src" Dev avec "$TMP/$part-dev" || { echo "  $part : copie ou mutant pas posé"; failed=$((failed + 1)); continue; }
		if [ "$part" = sansoffre ]; then
			perl -pi -e "$OFFRES" "$TMP/$part-dev/shared/Config/Features.luau"
			[ "$(grep -cE '^\s(CashShortOffer|WeaponOfferOnFail|DisplayOfferOnFull)Dev = false,' "$TMP/$part-dev/shared/Config/Features.luau")" = 3 ] || { echo "  $part : offres pas coupées"; failed=$((failed + 1)); }
		fi
		jouer "$part" "$TMP/$part-dev" true "$part-dev" || continue
		[ "$part" = sansoffre ] && continue
		[ -n "${MUTANT:-}" ] && [ "${COMPARER:-}" != 1 ] && continue
		copie "$ROOT/src" Prod avec "$TMP/$part-prod" && jouer "$part" "$TMP/$part-prod" false "$part-prod"
		;;
	*) echo "  partie inconnue : $part"; failed=$((failed + 1)) ;;
	esac
	rm -rf "${TMP:?}/$part"-*/
done
echo "$LABEL : $total vérification(s), $failed échec(s)"
exit $((failed > 0))
