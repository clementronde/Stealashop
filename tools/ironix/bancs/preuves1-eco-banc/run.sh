#!/usr/bin/env bash
# Banc preuves1-eco (lot PREUVES-1, 17/12) : preuves des critères critiques (P0) du suivi technique
# (docs/claude/chantier-tests/suivi-technique.tsv) T-071, T-092, T-214, T-498, T-756. Attendus en littéraux.
#   serveur.luau  vrais DisplayService, HubService, EventService, MonetizationService, BubbleService, DataService…
#                 sur le faux Roblox d'a53 (comme achats1312, l821) :
#                   T-071 revenu des présentoirs ×1,15 par ami présent, plafond 4 amis (+60 %), départ d'un ami ;
#                   T-092 Config/LiveEvents (rendez-vous du samedi 16 h de Paris, 30 min, chaque semaine, heure d'été) et
#                         vrai EventService sur l'horloge du serveur : départ seul à 16:00, pas à 15:59:59, ×2 revenus,
#                         fin à 16:30, télémétrie « Source - Schedule », semaine suivante ;
#                   T-214 reçu ×2 Server Luck : ×2 pour tout le serveur, fin à 30 min, annonce reçue par l'autre joueur,
#                         chrono « 29:59 » de la bannière (LiveEvents.FormatTimer) ;
#                   T-756 bulle payante ×50 : prix envoyé, un clic = une fenêtre d'achat, 2e clic immédiat refusé.
#   tapis.luau    vrai TrainingService sur le harnais a65 (copie a134, comme bullerythme) :
#                   T-498 courir puis cliquer 6 fois par seconde ne change pas la Vitesse gagnée ; le client n'envoie
#                         pas TrainTap (TrainTapSkip, TapBonus 0).
# Deux passes, vue PROD (tools/ironix/bancs/preuves1-commun/passe.sh) : « coupee » (interrupteurs de l'arbre testé) et
# « candidate » (les 106 X de la candidate du 17/12 à true). Pas de coupe.sh.
# Mutants : mutants.sh (chaque critère doit rougir), sortie dans mutants.out.
#   bash run.sh [racine du dépôt]        VERBOSE=1 : lignes ok ; PASSES="coupee" pour une passe
set -u
ME="$(cd "$(dirname "$0")" && pwd)"
ROOT="${1:-/c/StealAShop}"
ROOT="${ROOT%/src}"
SRC="${PREUVES_SRC:-$ROOT/src}"
LUAU="$HOME/.rokit/bin/luau.exe"
LABEL="banc preuves1-eco (T-071, T-092, T-214, T-498, T-756)"
if [ -z "${NOTES:-}" ]; then
	BASE="${LOCALAPPDATA:-$HOME/AppData/Local}"
	command -v cygpath >/dev/null 2>&1 && BASE="$(cygpath -u "$BASE")"
	NOTES="$BASE/Claude-Data/claude_pzs8sxrjxfjjc/side-session-notes/local_8069c51a-7fa2-4234-b865-b99cadfc62e3"
	for d in "$BASE"/Claude-Data/*/side-session-notes/local_8069c51a-7fa2-4234-b865-b99cadfc62e3; do
		[ -d "$d" ] && { NOTES="$d"; break; }
	done
fi
COMMUN="$ME/../preuves1-commun"
P584="$NOTES/a584-banc"
B53="$NOTES/a150-banc/autres-bancs/a53-banc"
H266="$NOTES/a266-banc"
A65="$NOTES/a134-banc/autres-bancs/a65/harness.luau"
for f in "$COMMUN/passe.sh" "$P584/pre.luau" "$B53/stubs.luau" "$B53/setup51.luau" "$H266/setup266.luau" "$A65"; do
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
FILES="shared server/Services/QuestService.luau server/Services/WheelService.luau server/Services/Prize server/Services/RewardService.luau server/Services/InventoryService.luau server/Services/IndexService.luau server/Services/MonetizationService.luau server/Services/DataService.luau server/Services/DisplayService.luau server/Services/PlotService.luau server/Services/TrainingService.luau server/Services/UnboxService.luau server/Services/StatsService.luau server/Services/ToolService.luau server/Services/ShopService.luau server/Services/CosmeticService.luau server/Services/BubbleService.luau server/Services/HubService.luau server/Services/EventService.luau client/Controllers/RewardsController.luau client/Controllers/QuestController.luau client/Controllers/WheelController.luau client/Controllers/UI client/Controllers/UnboxController.luau client/Controllers/InventoryController.luau client/Controllers/Unbox"
TFILES="server/Services/TrainingService.luau shared/TrainingZone.luau server/Services/MachineVariantService.luau shared/Config/Training.luau shared/Config/Upgrades.luau shared/Config/DeepFreeze.luau shared/Net/RateLimiter.luau shared/Config/Bubbles.luau server/Services/BubbleService.luau shared/TreadmillRhythm.luau shared/Config/TreadmillFX.luau shared/Config/Features.luau client/Controllers/TrainingController.luau"
for PASS in ${PASSES:-coupee candidate}; do
	COPY="$TMP/src-$PASS"
	if ! bash "$COMMUN/passe.sh" "$SRC" "$COPY" "$PASS"; then
		echo "  $PASS : copie de src impossible"
		failed=$((failed + 1))
		continue
	fi
	# 1. Serveur (faux Roblox d'a53).
	OUT="$TMP/serveur.$PASS.luau"
	{
		printf -- '--!nocheck\nP1_PASS = "%s"\n' "$PASS"
		if [ "${VERBOSE:-}" = "1" ]; then echo "VERBOSE = true"; fi
		cat "$P584/pre.luau"
		cat "$B53/stubs.luau" "$B53/ext29.luau" "$B53/ext38.luau" "$B53/ext46.luau" "$B53/stub-anticheat.luau" "$B53/ext51.luau" "$B53/ext53.luau" | sed -E 's/^(\t\tContentProvider = ContentProvider,)\r?$/\1 PolicyService = SERVER_POLICY,/'
		sources "$COPY" "$FILES"
		cat "$B53/features.luau" "$B53/setup51.luau" "$B53/setup53.luau" "$H266/setup266.luau"
		tr -d '\r' < "$ME/serveur.luau"
	} > "$OUT"
	run "serveur-$PASS" "$OUT"
	# 2. Tapis (harnais a65, comme bullerythme ; marge d'a310 posée dans la copie comme marge-a310.sh).
	sed -i -E 's/SideEntryMargin = [0-9.]+/SideEntryMargin = 1.5/' "$COPY/shared/Config/Training.luau"
	OUT="$TMP/tapis.$PASS.luau"
	{
		if [ "${VERBOSE:-}" = "1" ]; then echo "VERBOSE = true"; else echo "VERBOSE = false"; fi
		echo "SOURCES = {}"
		perl -ne 'BEGIN { print "FEATURES = {\n" } print "\t$1 = $2,\n" if /^\s(\w+) = (true|false),/; END { print "}\n" }' "$COPY/shared/Config/Features.luau"
		echo 'SOURCES["LIVE_STUB"] = "return { On = function(name) return FEATURES[name] == true end }"'
		printf '%s\n' $TFILES | awk -v root="$COPY" '{ f = $0; p = root "/" f; rs = RS; RS = "^$"; c = ""; getline c < p; close(p); RS = rs; gsub(/\r/, "", c); printf "SOURCES[\"%s\"] = [==========[\n%s\n]==========]\n", f, c }'
		sed 's/^local trainingScript = module("TrainingService"/module("LiveFeatures", shared, "LIVE_STUB")\n&/' "$A65"
		tr -d '\r' < "$ME/tapis.luau"
	} > "$OUT"
	run "tapis-$PASS" "$OUT"
done
echo "$LABEL : $total vérification(s), $failed échec(s)"
exit $((failed > 0))
