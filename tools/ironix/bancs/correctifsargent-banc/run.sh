#!/usr/bin/env bash
# Banc correctifs-argent (22/12, Features.MoneyFixes2212 / MoneyFixes2212Dev ; défauts de agents/essaim-2212/bugs-argent.md).
#   semaine  vrai WeeklyLeaderboardService sur plusieurs faux serveurs (horloges décalées, DataStore commune et lente) : A6, A7 ;
#   client   vrai PawnShopController (numéro de l'offre confirmée) ;
#   don      vrais QuestService, RewardService, PawnShopService, GiftService sur le faux Roblox d'a53 : A8, receleur, cadeaux.
# Passes (copie de src) : on = interrupteur allumé ; off = coupé (X et XDev à false) : le défaut d'avant est attendu, comme avant.
# Sur un arbre d'avant le lot, la passe on rougit sur chaque défaut (reproduction).
# CORRECTIFSARGENT_MUTANT=<nom> pose un défaut dans la copie (mutants.sh : chacun doit rougir).
#   bash run.sh [racine du dépôt]      PARTS="semaine client don" ; PASSES="on off" ; VERBOSE=1 : sortie complète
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
LABEL="banc correctifs-argent (Features.MoneyFixes2212)"
P584="$NOTES/a584-banc"
B53="$NOTES/a150-banc/autres-bancs/a53-banc"
H266="$NOTES/a266-banc"
CADEAU="$ME/../cadeau-banc"
for f in "$B53/stubs.luau" "$H266/setup266.luau" "$P584/pre.luau" "$CADEAU/pre.luau" "$LUAU"; do
	[ -e "$f" ] || { echo "$LABEL : introuvable : $f : 0 vérification(s), 1 échec(s)"; exit 1; }
done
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
	if [ "${VERBOSE:-}" = "1" ]; then printf '%s\n' "$out"; else printf '%s\n' "$out" | grep -E "ÉCHEC|ERREUR|attempt to|mesure :" | sed "s/^/[$label] /" | head -60 || true; fi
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
	if [ "$got" != "$n" ]; then echo "  mutant : motif « $from » trouvé $got fois (attendu $n) dans $(basename "$file")"; return 1; fi
	FROM="$from" TO="$to" perl -0pi -e 'my ($f, $t) = ($ENV{FROM}, $ENV{TO}); s/$f/$t/mg' "$file"
}
prepare() { # prepare <copie> <passe>
	local COPY="$1" PASS="$2" F V
	rm -rf "$COPY"
	cp -r "$SRC" "$COPY"
	F="$COPY/shared/Config/Features.luau"
	V=true; [ "$PASS" = "off" ] && V=false
	perl -pi -e "s/^(\\t)(MoneyFixes2212|MoneyFixes2212Dev) = (true|false),/\${1}\${2} = $V,/" "$F"
	if ! grep -q "MoneyFixes2212" "$F"; then
		echo "  arbre sans Features.MoneyFixes2212 : la passe on montre les défauts d'avant"
	elif [ "$(grep -cE "^	(MoneyFixes2212|MoneyFixes2212Dev) = $V,\r?$" "$F")" != "2" ]; then
		echo "  interrupteur MoneyFixes2212 pas posé"; return 1
	fi
	perl -pi -e "s/^(\\t)(RobuxShop|Quests|WeeklyLeaderboards|WeeklyNoPrivate) = (true|false),/\${1}\${2} = true,/" "$F"
	[ -z "${CORRECTIFSARGENT_MUTANT:-}" ] || . "$ME/mutant.sh" || return 1
	return 0
}

SFILES="shared/Config/DeepFreeze.luau shared/Config/Features.luau shared/Config/WeeklyLeaderboard.luau shared/SilentFailFix.luau server/Services/WeeklyLeaderboardService.luau"
DFILES="shared server/Services/QuestService.luau server/Services/WheelService.luau server/Services/Prize server/Services/RewardService.luau server/Services/InventoryService.luau server/Services/IndexService.luau server/Services/MonetizationService.luau server/Services/GiftService.luau server/Services/PawnShopService.luau server/Services/DataService.luau server/Services/DisplayService.luau server/Services/PlotService.luau server/Services/TrainingService.luau server/Services/UnboxService.luau server/Services/StatsService.luau server/Services/ToolService.luau server/Services/ShopService.luau server/Services/CosmeticService.luau client/Controllers/RewardsController.luau client/Controllers/QuestController.luau client/Controllers/WheelController.luau client/Controllers/UI client/Controllers/UnboxController.luau client/Controllers/InventoryController.luau client/Controllers/Unbox"
for PASS in ${PASSES:-on off}; do
	COPY="$TMP/src-$PASS"
	if ! prepare "$COPY" "$PASS"; then failed=$((failed + 1)); continue; fi
	for PART in ${PARTS:-semaine client don}; do
		OUT="$TMP/$PART.$PASS.luau"
		{
			printf -- '--!nocheck\nCA_PASS = "%s"\n' "$PASS"
			if [ "${VERBOSE:-}" = "1" ]; then echo "VERBOSE = true"; fi
			if [ "$PART" = "semaine" ]; then
				echo "SOURCES = {}"
				sources "$COPY" "$SFILES"
				tr -d '\r' < "$ME/semaine.luau"
			elif [ "$PART" = "client" ]; then
				echo "SOURCES = {}"
				sources "$COPY" "client/Controllers/PawnShopController.luau"
				tr -d '\r' < "$ME/client.luau"
			else
				cat "$P584/pre.luau"
				cat "$B53/stubs.luau" "$B53/ext29.luau" "$B53/ext38.luau" "$B53/ext46.luau" "$B53/stub-anticheat.luau" "$B53/ext51.luau" "$B53/ext53.luau" | sed -E 's/^(\t\tContentProvider = ContentProvider,)\r?$/\1 PolicyService = SERVER_POLICY,/'
				sources "$COPY" "$DFILES"
				cat "$B53/features.luau" "$B53/setup51.luau" "$B53/setup53.luau" "$H266/setup266.luau"
				tr -d '\r' < "$CADEAU/pre.luau"
				tr -d '\r' < "$ME/don.luau"
			fi
		} > "$OUT"
		run "$PART $PASS" "$OUT"
	done
done

echo "$LABEL : $total vérification(s), $failed échec(s)"
exit $((failed > 0))
