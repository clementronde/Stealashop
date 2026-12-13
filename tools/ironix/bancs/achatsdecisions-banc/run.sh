#!/usr/bin/env bash
# Comme achats1312 : la src testée est remise aux interrupteurs de main d'avant la sortie (sortie-lot1-banc/coupe.sh) ;
# chaque passe pose ensuite elle-même la boutique, les ventes coupées et les trois interrupteurs des décisions.
if [ -z "${SORTIE_LOT1_COUPE:-}" ]; then L1="$(cd "$(dirname "$0")" && pwd)"; while [ ! -f "$L1/sortie-lot1-banc/coupe.sh" ] && [ "$L1" != "/" ]; do L1="$(dirname "$L1")"; done; [ -f "$L1/sortie-lot1-banc/coupe.sh" ] || L1="${NOTES_BANCS:-/c/Users/ironi/AppData/Local/Claude-Data/claude_pzs8sxrjxfjjc/side-session-notes/local_8069c51a-7fa2-4234-b865-b99cadfc62e3}"; exec bash "$L1/sortie-lot1-banc/coupe.sh" "$0" "$@"; fi
# Banc achatsdecisions (13/12, décisions de Cantin n° 3, 4 et 13, docs/claude/notes/2026-12-13_decisions-cantin.md ;
# Features.Luck3Stack, RewardIncomeNoTemp, PaidEffectKept et leurs variantes …Dev). Vrais MonetizationService, RewardService,
# DisplayService, TrainingService, WheelService, Prize/Grant, RewardsController sur le faux Roblox d'a53 (comme achats1312).
# Dans toutes les passes, ventes coupées : CashTiers, VIPPass et TrainingTiers à false (la situation de la décision n° 13).
#   on             boutique allumée, les trois allumés : rachat de ×3 Luck cumulé (+30 min, une fois même après un don
#                  refait) ; gains en minutes (jour 1, palier de 5 min, pack Cash10, ligne de l'écran des récompenses,
#                  attribut RewardIncome ; roue et quêtes si Prize/Grant est branché) sans boost ni événement, permanents
#                  gardés ; paliers ×16 Cash, ×64 Speed et VIP possédés gardés, ventes toujours coupées ;
#   off            boutique allumée, les trois coupés (PROD d'aujourd'hui) : le comportement d'avant, défauts compris ;
#   coupee-on      boutique coupée (RobuxShop = false), PaidEffectKept allumé : effets des gamepasses possédés, rien vendu ;
#   coupee-off     boutique coupée, coupé : aucun gamepass, comme avant ;
#   preuve, coupee-preuve   coupés, attentes allumées : doivent échouer (preuve du rouge ; pas dans les passes par défaut).
# Roue et quêtes (Prize/Grant.CashAmount, fichier d'un autre lot au 13/12) : contrôlées si Prize/Grant lit
# MonetizationService.GetRewardTemporary ; sinon « EN ATTENTE » (ATTENTE_GRANT=1, sans échec) ; ATTENTE_GRANT=0 : échec.
#   bash run.sh [racine du dépôt] [passes…]      VERBOSE=1 : sortie complète
set -u
ATTENTE_GRANT="${ATTENTE_GRANT:-0}" # Prize/Grant branché (patch du lot achats-decisions posé) : roue et quêtes contrôlées, absentes = échec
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
LABEL="banc achatsdecisions (décisions n° 3, 4, 13 : ×3 Luck cumulé, gains en minutes sans temporaires, effet payé gardé)"
PASSES="${*:-on off coupee-on coupee-off}"
SWITCHES="Luck3Stack RewardIncomeNoTemp PaidEffectKept"
F0="$SRC/shared/Config/Features.luau"
for x in $SWITCHES; do
	if ! grep -q "^	$x = " "$F0" 2>/dev/null; then
		case " $PASSES " in
		*"preuve "*) ;;
		*)
			echo "$LABEL : SAUTÉ, pas de Features.$x : 0 vérification(s), 0 échec(s)"
			exit 0
			;;
		esac
	fi
done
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
	if [ "${VERBOSE:-}" = "1" ]; then printf '%s\n' "$out"; else printf '%s\n' "$out" | grep -E "ÉCHEC|ERREUR|attempt to|EN ATTENTE" | sed "s/^/[$label] /" | head -60 || true; fi
	c=$(printf '%s' "$line" | sed -E 's/^([0-9]+) vérif.*/\1/')
	f=$(printf '%s' "$line" | sed -E 's/.*, ([0-9]+) échec.*/\1/')
	echo "  $label : $c vérification(s), $f échec(s)"
	total=$((total + c))
	failed=$((failed + f))
}
sources() { # sources <racine src> <liste de chemins sous src>
	(cd "$1" && find $2 -name '*.luau' | sort) | awk -v root="$1" '{ f = $0; p = root "/" f; rs = RS; RS = "^$"; c = ""; getline c < p; close(p); RS = rs; gsub(/\r/, "", c); printf "SOURCES[\"%s\"] = [==========[\n%s\n]==========]\n", f, c }'
}
# Copie de src : boutique comme demandé ; modèle de chance R2 et ×3 Luck vendu, vrai gain des récompenses (L-549),
# TrainingX4 (valeurs PROD d'aujourd'hui que coupe.sh remet à celles d'avant la sortie) ; ventes CashTiers, VIPPass et
# TrainingTiers coupées ; les trois interrupteurs PROD des décisions à la valeur voulue (…Dev tels quels : pas le jeu DEV).
copy() { # copy <nom> <true|false : décisions> <true|false : boutique>
	local dir="$TMP/src-$1" f x
	rm -rf "$dir"
	cp -r "$SRC" "$dir"
	f="$dir/shared/Config/Features.luau"
	perl -pi -e "s/^(\\t)RobuxShop = (true|false),/\${1}RobuxShop = $3,/" "$f"
	perl -pi -e 's/^(\t)(LuckModelV2|RewardsRealGain|TrainingX4) = false,/${1}${2} = true,/; s/^(\t)(Luck3OnHold|CashTiers|VIPPass|TrainingTiers) = true,/${1}${2} = false,/' "$f"
	grep -q "^	RobuxShop = $3," "$f" || { echo "  $1 : RobuxShop pas posé" >&2; return 1; }
	for x in LuckModelV2 RewardsRealGain TrainingX4; do
		grep -q "^	$x = true," "$f" || { echo "  $1 : $x pas allumé" >&2; return 1; }
	done
	for x in Luck3OnHold CashTiers VIPPass TrainingTiers; do
		grep -q "^	$x = false," "$f" || { echo "  $1 : $x pas coupé" >&2; return 1; }
	done
	for x in $SWITCHES; do
		perl -pi -e "s/^(\\t)$x = (true|false),/\${1}$x = $2,/" "$f"
		case "$1" in
		*preuve) ;;
		*) grep -q "^	$x = $2," "$f" || { echo "  $1 : $x pas posé" >&2; return 1; } ;;
		esac
	done
	echo "$dir"
}

FILES="shared server/Services/QuestService.luau server/Services/WheelService.luau server/Services/Prize server/Services/RewardService.luau server/Services/InventoryService.luau server/Services/IndexService.luau server/Services/MonetizationService.luau server/Services/DataService.luau server/Services/DisplayService.luau server/Services/PlotService.luau server/Services/TrainingService.luau server/Services/UnboxService.luau server/Services/StatsService.luau server/Services/ToolService.luau server/Services/ShopService.luau server/Services/CosmeticService.luau client/Controllers/RewardsController.luau client/Controllers/QuestController.luau client/Controllers/WheelController.luau client/Controllers/UI client/Controllers/UnboxController.luau client/Controllers/InventoryController.luau client/Controllers/Unbox"
for PASS in $PASSES; do
	case "$PASS" in
	on | off | preuve) SHOP=true ;;
	coupee-on | coupee-off | coupee-preuve) SHOP=false ;;
	*)
		echo "  passe inconnue : $PASS"
		failed=$((failed + 1))
		continue
		;;
	esac
	case "$PASS" in *on) V=true ;; *) V=false ;; esac
	COPY="$(copy "$PASS" "$V" "$SHOP")" || { failed=$((failed + 1)); continue; }
	GRANT=0
	grep -q "GetRewardTemporary" "$COPY/server/Services/Prize/Grant.luau" 2>/dev/null && GRANT=1
	OUT="$TMP/ad.$PASS.luau"
	{
		printf -- '--!nocheck\nAD_PASS = "%s"\nAD_SHOP = %s\nAD_GRANT = %s\nAD_ATTENTE_GRANT = %s\n' "$PASS" "$SHOP" "$([ $GRANT = 1 ] && echo true || echo false)" "$([ "$ATTENTE_GRANT" = 1 ] && echo true || echo false)"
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
