#!/usr/bin/env bash
# Comme sleepguards : la src testée est remise aux interrupteurs de main d'avant la sortie (sortie-lot1-banc/coupe.sh) ; chaque
# passe pose ensuite elle-même Features.InvisibleBoost (et la boutique Robux).
if [ -z "${SORTIE_LOT1_COUPE:-}" ]; then L1="$(cd "$(dirname "$0")" && pwd)"; while [ ! -f "$L1/sortie-lot1-banc/coupe.sh" ] && [ "$L1" != "/" ]; do L1="$(dirname "$L1")"; done; [ -f "$L1/sortie-lot1-banc/coupe.sh" ] || L1="${NOTES_BANCS:-/c/Users/ironi/AppData/Local/Claude-Data/claude_pzs8sxrjxfjjc/side-session-notes/local_8069c51a-7fa2-4234-b865-b99cadfc62e3}"; exec bash "$L1/sortie-lot1-banc/coupe.sh" "$0" "$@"; fi
# Banc invisible (L-832, décision de Cantin du 13/12 : boost Robux « Invisible » ; Features.InvisibleBoost / InvisibleBoostDev,
# InvisibleService, MonetizationService.Invisible, InvisibleController).
#   on          interrupteur allumé, Id de PROD posé à 990832 (seule la ligne `local INVISIBLE_ID` change : Ready doit suivre) :
#               carte « Invisible 2min » dans l onglet Boosts, aucun bouton du HUD ; reçu livré (fin à +120 s posée par le serveur),
#               reçu rejoué sans rien redonner, rachat (fin remise à 120 s, sans cumul), fin ; chez un autre joueur : caché
#               (billboard du PlayerGui posé sur lui et sons compris), visible en tenant ou en portant un objet, recaché en le
#               lâchant, contour d attaquant, outil sorti, montré par un autre code, cinématique d ouverture ; textes
#   id0         interrupteur allumé, Id à 0 (état du fichier), boutique Robux coupée : Ready faux, ni carte ni vente ; crochet de
#               test Studio (MonetizationTest) quand même ; transparence pour soi (0,5, 1re personne, objet en main)
#   off         coupé (InvisibleBoost false ; ce jeu n est pas DEV, InvisibleBoostDev n y compte pas : les deux à false) : Ready
#               et Live faux, ni carte, reçu NotProcessedYet, Grant refusé, crochet refusé, client inerte
#   gardeinv    vigiles (vrai GuardService, harnais de sleepguards) : intrus invisible sans objet perdu, jamais attrapé, ni vigile
#               ni policier ; objet en main : repéré ; voleur qui porte : poursuite qui continue ; invisible qui braque : vigile
#   gardeinvoff même déroulé coupé : poursuite qui continue (mesure « avant »)
#   statique    lecteurs serveur de l invisibilité limités à InvisibleService, MonetizationService, GuardService, GearService (équipement du 21/12), StoreHazardService (pièges des magasins au repos pour un invisible) et
#               Guard/Invisible ; HudMenuController ne connaît que OnTreadmill et InCorridor (ShowWhen = "Never" : aucun bouton)
#   bash run.sh [racine du dépôt] [passes…]      VERBOSE=1 : sortie complète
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
shift || true
SRC="$ROOT/src"
LUAU="$HOME/.rokit/bin/luau.exe"
LABEL="banc invisible (boost Robux Invisible)"
PASSES="${*:-on id0 off gardeinv gardeinvoff statique}"
if ! [ -f "$SRC/server/Services/InvisibleService.luau" ] || ! grep -q "InvisibleBoost = " "$SRC/shared/Config/Features.luau" 2>/dev/null; then
	echo "$LABEL : SAUTÉ, pas d'InvisibleService : 0 vérification(s), 0 échec(s)"
	exit 0
fi
P584="$NOTES/a584-banc"
B53="$NOTES/a150-banc/autres-bancs/a53-banc"
H266="$NOTES/a266-banc"
TMP="$(mktemp -d)"; trap 'rm -rf "$TMP"' EXIT
total=0
failed=0
run() { # run <étiquette> <fichier assemblé> [corrige]
	local label="$1" file="$2" out line c f
	if [ "${3:-}" = "corrige" ]; then
		out=$(bash "$NOTES/a172-banc/corrige.sh" a168 bash -c '"$HOME/.rokit/bin/luau.exe" "$1"' _ "$(cygpath -w "$file")" 2>&1)
	else
		out=$("$LUAU" "$(cygpath -w "$file")" 2>&1)
	fi
	line=$(printf '%s\n' "$out" | grep -oE "[0-9]+ vérification\(s\), [0-9]+ échec\(s\)$" | tail -1)
	if [ -z "$line" ]; then
		printf '%s\n' "$out" | tail -25 | sed "s/^/[$label] /"
		echo "  $label : arrêté avant la fin (erreur ci-dessus)"
		failed=$((failed + 1))
		return
	fi
	if [ "${VERBOSE:-}" = "1" ]; then printf '%s\n' "$out"; else printf '%s\n' "$out" | grep -E "ÉCHEC|ERREUR|attempt to|^  mesure" | sed "s/^/[$label] /" | head -40 || true; fi
	c=$(printf '%s' "$line" | sed -E 's/^([0-9]+) vérif.*/\1/')
	f=$(printf '%s' "$line" | sed -E 's/.*, ([0-9]+) échec.*/\1/')
	echo "  $label : $c vérification(s), $f échec(s)"
	total=$((total + c))
	failed=$((failed + f))
}
sources() { # sources <racine src> <liste de chemins sous src>
	(cd "$1" && find $2 -name '*.luau' | sort) | awk -v root="$1" '{ f = $0; p = root "/" f; rs = RS; RS = "^$"; c = ""; getline c < p; close(p); RS = rs; gsub(/\r/, "", c); printf "SOURCES[\"%s\"] = [==========[\n%s\n]==========]\n", f, c }'
}
# Copie de src : InvisibleBoost (PROD) à la valeur voulue, boutique Robux allumée (sauf shop=false), Id de PROD d'Invisible
# posé à <id> sur la SEULE ligne `local INVISIBLE_ID = 0` (relecture du 14/12 : Ready doit suivre l'Id posé). La variante Dev
# reste celle du fichier.
copy() { # copy <nom> <true|false> <id> [shop true|false]
	local dir="$TMP/src-$1" b
	rm -rf "$dir"
	cp -r "$SRC" "$dir"
	perl -pi -e "s/^(\\t)InvisibleBoost = (true|false),/\${1}InvisibleBoost = $2,/" "$dir/shared/Config/Features.luau"
	if [ "${4:-true}" = "true" ]; then
		perl -pi -e 's/^(\t)RobuxShop = false,/${1}RobuxShop = true,/' "$dir/shared/Config/Features.luau"
	else
		perl -pi -e 's/^(\t)RobuxShop = true,/${1}RobuxShop = false,/' "$dir/shared/Config/Features.luau"
		grep -q "^	RobuxShop = false," "$dir/shared/Config/Features.luau" || { echo "  $1 : RobuxShop pas coupé" >&2; return 1; }
	fi
	b="$dir/shared/Config/Boosts.luau"
	grep -q "^local INVISIBLE_ID = 0$" <(tr -d '\r' < "$b") || { echo "  $1 : ligne « local INVISIBLE_ID = 0 » absente de Config/Boosts" >&2; return 1; }
	if [ "$3" != "0" ]; then
		perl -pi -e "s/^local INVISIBLE_ID = 0(\\r?)\$/local INVISIBLE_ID = $3\${1}/" "$b"
		if ! grep -q "^local INVISIBLE_ID = $3" "$b" || [ "$(diff <(tr -d '\r' < "$SRC/shared/Config/Boosts.luau") <(tr -d '\r' < "$b") | grep -c '^[<>]')" != "2" ]; then
			echo "  $1 : Id $3 pas posé (ou plus d'une ligne changée) dans Config/Boosts" >&2
			return 1
		fi
	fi
	if ! grep -q "^	InvisibleBoost = $2," "$dir/shared/Config/Features.luau"; then
		echo "  $1 : interrupteur pas posé" >&2
		return 1
	fi
	echo "$dir"
}

FILES="shared server/Services/QuestService.luau server/Services/WheelService.luau server/Services/Prize server/Services/RewardService.luau server/Services/InventoryService.luau server/Services/IndexService.luau server/Services/MonetizationService.luau server/Services/DataService.luau server/Services/DisplayService.luau server/Services/PlotService.luau server/Services/TrainingService.luau server/Services/UnboxService.luau server/Services/StatsService.luau server/Services/ToolService.luau server/Services/ShopService.luau server/Services/CosmeticService.luau server/Services/Guard/Sleep.luau server/Services/InvisibleService.luau client/Controllers/InvisibleController.luau client/Controllers/RewardsController.luau client/Controllers/QuestController.luau client/Controllers/WheelController.luau client/Controllers/UI client/Controllers/UnboxController.luau client/Controllers/InventoryController.luau client/Controllers/Unbox"
for PASS in $PASSES; do
	case "$PASS" in
	on | id0 | off)
		V=$([ "$PASS" = "off" ] && echo false || echo true)
		ID=$([ "$PASS" = "id0" ] && echo 0 || echo 990832)
		SHOP=$([ "$PASS" = "id0" ] && echo false || echo true)
		COPY="$(copy "$PASS" "$V" "$ID" "$SHOP")" || { failed=$((failed + 1)); continue; }
		OUT="$TMP/inv.$PASS.luau"
		{
			printf -- '--!nocheck\nINV_PASS = "%s"\n' "$PASS"
			if [ "${VERBOSE:-}" = "1" ]; then echo "VERBOSE = true"; fi
			cat "$P584/pre.luau"
			cat "$B53/stubs.luau" "$B53/ext29.luau" "$B53/ext38.luau" "$B53/ext46.luau" "$B53/stub-anticheat.luau" "$B53/ext51.luau" "$B53/ext53.luau" | sed -E 's/^(\t\tContentProvider = ContentProvider,)\r?$/\1 PolicyService = SERVER_POLICY,/'
			sources "$COPY" "$FILES"
			cat "$B53/features.luau" "$B53/setup51.luau" "$B53/setup53.luau" "$H266/setup266.luau"
			tr -d '\r' < "$ME/tests.luau"
		} > "$OUT"
		run "$PASS" "$OUT"
		;;
	gardeinv | gardeinvoff)
		V=$([ "$PASS" = "gardeinv" ] && echo true || echo false)
		COPY="$(copy "$PASS" "$V" 0)" || { failed=$((failed + 1)); continue; }
		OUT="$TMP/inv.$PASS.luau"
		bash "$ME/assemble.sh" "$NOTES" "$COPY" "$ME/tests.garde.luau" "$PASS" > "$OUT"
		if grep -q "ShelfOpen = true" "$COPY/shared/Config/Features.luau" 2>/dev/null; then
			run "$PASS" "$OUT"
		else
			run "$PASS" "$OUT" corrige
		fi
		;;
	statique)
		# Régressions attrapées : un service qui lirait l'invisibilité hors des points prévus ; un bouton Invisible dans le HUD
		# (une règle ShowWhen qui montrerait « Never »).
		c=0; f=0
		hits=$(grep -rlE "InvisibleEndsAt|InvisibleService|InvisibleBoost|\._Invisible" "$SRC/server" 2>/dev/null | sed "s#^$SRC/##" | sort | tr '\n' ' ')
		c=$((c + 1))
		if [ "$hits" != "server/Services/GearService.luau server/Services/Guard/Invisible.luau server/Services/GuardService.luau server/Services/InvisibleService.luau server/Services/MonetizationService.luau server/Services/StoreHazardService.luau " ]; then
			echo "[statique] ÉCHEC : fichiers serveur qui lisent l'invisibilité : $hits"; f=$((f + 1))
		fi
		h="$SRC/client/Controllers/HudMenuController.luau"
		rules=$(tr -d '\r' < "$h" | grep -oE 'boost\.ShowWhen == "[A-Za-z]+"' | sort -u | tr '\n' ' ')
		c=$((c + 1))
		if [ "$rules" != 'boost.ShowWhen == "InCorridor" boost.ShowWhen == "OnTreadmill" ' ]; then
			echo "[statique] ÉCHEC : règles du HUD inattendues : $rules"; f=$((f + 1))
		fi
		c=$((c + 1))
		if ! tr -d '\r' < "$SRC/shared/Config/Boosts.luau" | grep -q 'ShowWhen = "Never", -- Cantin 14/12'; then
			echo "[statique] ÉCHEC : Invisible n'a plus ShowWhen = \"Never\""; f=$((f + 1))
		fi
		echo "  statique : $c vérification(s), $f échec(s)"
		total=$((total + c)); failed=$((failed + f))
		;;
	*)
		echo "  passe inconnue : $PASS"
		failed=$((failed + 1))
		;;
	esac
done

echo "$LABEL : $total vérification(s), $failed échec(s)"
exit $((failed > 0))
