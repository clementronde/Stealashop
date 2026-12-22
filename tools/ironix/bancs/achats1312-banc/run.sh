#!/usr/bin/env bash
# Comme l807 et sleepguards : la src testée est remise aux interrupteurs de main d'avant la sortie (sortie-lot1-banc/coupe.sh) ;
# chaque passe pose ensuite elle-même la boutique Robux, la Server Luck et les trois interrupteurs de l'audit.
if [ -z "${SORTIE_LOT1_COUPE:-}" ]; then L1="$(cd "$(dirname "$0")" && pwd)"; while [ ! -f "$L1/sortie-lot1-banc/coupe.sh" ] && [ "$L1" != "/" ]; do L1="$(dirname "$L1")"; done; [ -f "$L1/sortie-lot1-banc/coupe.sh" ] || L1="${NOTES_BANCS:-/c/Users/ironi/AppData/Local/Claude-Data/claude_pzs8sxrjxfjjc/side-session-notes/local_8069c51a-7fa2-4234-b865-b99cadfc62e3}"; exec bash "$L1/sortie-lot1-banc/coupe.sh" "$0" "$@"; fi
# Banc achats1312 (13/12, audit des achats Robux, agents/audit-1312/achats-rapport.md : I1, I2, M1 ;
# Features.ServerLuckPolicyServer, GrantEffectLast, SpeedPackMessageFix et leurs variantes …Dev).
#   on      les trois allumés : fenêtre ×2, ×4, ×8 Server Luck jamais ouverte par le serveur pour un compte restreint ou
#           dont la règle est illisible ; erreur injectée après l'effet d'un don (télémétrie, annonce, rafraîchissement)
#           sans double don, même après les nouveaux essais ; message d'un pack de Speed au montant de la carte (trail
#           compris), Speed donnée inchangée ; dons sans erreur inchangés ;
#   off     les trois coupés (PROD d'aujourd'hui) : le comportement d'avant, exactement (défauts compris : mesure « avant ») ;
#   preuve  les trois coupés, attentes de « on » : doit échouer (preuve du rouge ; pas dans les passes par défaut).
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
LABEL="banc achats1312 (audit des achats : PolicyService de la Server Luck, effet du don en dernier, message des packs de Speed)"
PASSES="${*:-on off}"
SWITCHES="ServerLuckPolicyServer GrantEffectLast SpeedPackMessageFix"
F0="$SRC/shared/Config/Features.luau"
for x in $SWITCHES; do
	if ! grep -q "^	$x = " "$F0" 2>/dev/null; then
		case " $PASSES " in
		*" preuve "*) ;;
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
	if [ "${VERBOSE:-}" = "1" ]; then printf '%s\n' "$out"; else printf '%s\n' "$out" | grep -E "ÉCHEC|ERREUR|attempt to|^  mesure" | sed "s/^/[$label] /" | head -60 || true; fi
	c=$(printf '%s' "$line" | sed -E 's/^([0-9]+) vérif.*/\1/')
	f=$(printf '%s' "$line" | sed -E 's/.*, ([0-9]+) échec.*/\1/')
	echo "  $label : $c vérification(s), $f échec(s)"
	total=$((total + c))
	failed=$((failed + f))
}
sources() { # sources <racine src> <liste de chemins sous src>
	(cd "$1" && find $2 -name '*.luau' | sort) | awk -v root="$1" '{ f = $0; p = root "/" f; rs = RS; RS = "^$"; c = ""; getline c < p; close(p); RS = rs; gsub(/\r/, "", c); printf "SOURCES[\"%s\"] = [==========[\n%s\n]==========]\n", f, c }'
}
# Copie de src : boutique Robux et Server Luck allumées (coupe.sh les remet à false, l'état de main d'avant la sortie), les
# trois interrupteurs PROD de l'audit à la valeur voulue (variantes …Dev telles quelles : le jeu du banc n'est pas DEV).
copy() { # copy <nom> <true|false>
	local dir="$TMP/src-$1" f x
	rm -rf "$dir"
	cp -r "$SRC" "$dir"
	# L-984 (Cantin 22/12) : ce banc teste les offres de serveur, retirées de la boutique ; il les remet sur sa copie.
	perl -pi -e 's/^(\t(?:ServerOffersHidden|ServerOffersHiddenDev) = )true,/${1}false,/' "$dir/shared/Config/Features.luau"
	f="$dir/shared/Config/Features.luau"
	perl -pi -e 's/^(\t)(RobuxShop|ServerLuck|ServerLuckStairs) = false,/${1}${2} = true,/' "$f"
	for x in RobuxShop ServerLuck ServerLuckStairs SpeedPacks; do
		grep -q "^	$x = true," "$f" || { echo "  $1 : $x pas allumé" >&2; return 1; }
	done
	for x in $SWITCHES; do
		perl -pi -e "s/^(\\t)$x = (true|false),/\${1}$x = $2,/" "$f"
		if [ "$1" != "preuve" ] && ! grep -q "^	$x = $2," "$f"; then
			echo "  $1 : $x pas posé" >&2
			return 1
		fi
	done
	echo "$dir"
}

FILES="shared server/Services/QuestService.luau server/Services/WheelService.luau server/Services/Prize server/Services/RewardService.luau server/Services/InventoryService.luau server/Services/IndexService.luau server/Services/MonetizationService.luau server/Services/DataService.luau server/Services/DisplayService.luau server/Services/PlotService.luau server/Services/TrainingService.luau server/Services/UnboxService.luau server/Services/StatsService.luau server/Services/ToolService.luau server/Services/ShopService.luau server/Services/CosmeticService.luau client/Controllers/RewardsController.luau client/Controllers/QuestController.luau client/Controllers/WheelController.luau client/Controllers/UI client/Controllers/UnboxController.luau client/Controllers/InventoryController.luau client/Controllers/Unbox"
for PASS in $PASSES; do
	case "$PASS" in
	on | off | preuve)
		V=$([ "$PASS" = "on" ] && echo true || echo false)
		COPY="$(copy "$PASS" "$V")" || { failed=$((failed + 1)); continue; }
		OUT="$TMP/a1312.$PASS.luau"
		{
			printf -- '--!nocheck\nA1312_PASS = "%s"\n' "$PASS"
			if [ "${VERBOSE:-}" = "1" ]; then echo "VERBOSE = true"; fi
			cat "$P584/pre.luau"
			cat "$B53/stubs.luau" "$B53/ext29.luau" "$B53/ext38.luau" "$B53/ext46.luau" "$B53/stub-anticheat.luau" "$B53/ext51.luau" "$B53/ext53.luau" | sed -E 's/^(\t\tContentProvider = ContentProvider,)\r?$/\1 PolicyService = SERVER_POLICY,/'
			sources "$COPY" "$FILES"
			cat "$B53/features.luau" "$B53/setup51.luau" "$B53/setup53.luau" "$H266/setup266.luau"
			tr -d '\r' < "$ME/tests.luau"
		} > "$OUT"
		run "$PASS" "$OUT"
		;;
	*)
		echo "  passe inconnue : $PASS"
		failed=$((failed + 1))
		;;
	esac
done

echo "$LABEL : $total vérification(s), $failed échec(s)"
exit $((failed > 0))
