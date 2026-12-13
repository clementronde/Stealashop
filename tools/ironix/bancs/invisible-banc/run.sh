#!/usr/bin/env bash
# Comme sleepguards : la src testée est remise aux interrupteurs de main d'avant la sortie (sortie-lot1-banc/coupe.sh) ; chaque
# passe pose ensuite elle-même Features.InvisibleBoost (et la boutique Robux).
if [ -z "${SORTIE_LOT1_COUPE:-}" ]; then L1="$(cd "$(dirname "$0")" && pwd)"; while [ ! -f "$L1/sortie-lot1-banc/coupe.sh" ] && [ "$L1" != "/" ]; do L1="$(dirname "$L1")"; done; [ -f "$L1/sortie-lot1-banc/coupe.sh" ] || L1="${NOTES_BANCS:-/c/Users/ironi/AppData/Local/Claude-Data/claude_pzs8sxrjxfjjc/side-session-notes/local_8069c51a-7fa2-4234-b865-b99cadfc62e3}"; exec bash "$L1/sortie-lot1-banc/coupe.sh" "$0" "$@"; fi
# Banc invisible (L-832, décision de Cantin du 13/12 : boost Robux « Invisible » ; Features.InvisibleBoost / InvisibleBoostDev,
# InvisibleService, MonetizationService.Invisible, InvisibleController).
#   on        interrupteur allumé, produit fictif 990832 : reçu livré (fin à +120 s posée par le serveur), reçu rejoué sans rien
#             redonner, rachat (fin remise à 120 s, sans cumul), fin ; chez un autre joueur : caché, visible en tenant ou en
#             portant un objet, recaché en le lâchant, contour d'attaquant, outil sorti, montré par un autre code ; textes
#   id0       interrupteur allumé, Id à 0 (état du fichier) : Ready faux, rien vendu ; crochet de test Studio (MonetizationTest)
#   off       coupé : Ready et Live faux, reçu NotProcessedYet, Grant refusé, crochet refusé, client inerte
#   statique  les vigiles ne lisent rien de l'invisibilité (grep de src/server) : « les vigiles le voient toujours »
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
PASSES="${*:-on id0 off statique}"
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
# Copie de src : InvisibleBoost (PROD) à la valeur voulue, boutique Robux allumée, Id de PROD d'Invisible posé à 990832
# (produit fictif) sauf pour id0. La variante Dev reste celle du fichier.
copy() { # copy <nom> <true|false> <id>
	local dir="$TMP/src-$1" b
	rm -rf "$dir"
	cp -r "$SRC" "$dir"
	perl -pi -e "s/^(\\t)InvisibleBoost = (true|false),/\${1}InvisibleBoost = $2,/" "$dir/shared/Config/Features.luau"
	perl -pi -e 's/^(\t)RobuxShop = false,/${1}RobuxShop = true,/' "$dir/shared/Config/Features.luau"
	b="$dir/shared/Config/Boosts.luau"
	if [ "$3" != "0" ]; then
		perl -pi -e "s/^(\\t\\t\\tId = )0(, -- L-832)/\${1}$3\${2}/; s/ProductIds\\.Pick\\(\"Invisible\", 0\\)/ProductIds.Pick(\"Invisible\", $3)/" "$b"
		if ! grep -q "Id = $3, -- L-832" "$b" || ! grep -q "Pick(\"Invisible\", $3)" "$b"; then
			echo "  $1 : Id $3 pas posé dans Config/Boosts" >&2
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
		COPY="$(copy "$PASS" "$V" "$ID")" || { failed=$((failed + 1)); continue; }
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
	statique)
		# Régression attrapée : un vigile, un policier ou un coup qui lirait l'invisibilité (« les vigiles le voient toujours »).
		c=0; f=0
		hits=$(grep -rlE "InvisibleEndsAt|InvisibleService|InvisibleBoost" "$SRC/server" 2>/dev/null | sed "s#^$SRC/##" | sort | tr '\n' ' ')
		c=$((c + 1))
		if [ "$hits" != "server/Services/InvisibleService.luau server/Services/MonetizationService.luau " ]; then
			echo "[statique] ÉCHEC : fichiers serveur qui lisent l'invisibilité : $hits"; f=$((f + 1))
		fi
		c=$((c + 1))
		if grep -rqE "Invisible" "$SRC/server/Services/Guard" "$SRC/server/Services/GuardService.luau" 2>/dev/null; then
			echo "[statique] ÉCHEC : Guard ou GuardService parle d'Invisible"; f=$((f + 1))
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
