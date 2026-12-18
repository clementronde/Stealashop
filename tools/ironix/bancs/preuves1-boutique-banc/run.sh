#!/usr/bin/env bash
# Banc preuves1-boutique (lot PREUVES-1, 17/12 ; suivi technique docs/claude/chantier-tests/suivi-technique.tsv) : preuves
# des critères critiques (P0) de la boutique du joueur, déjà en PROD, sans Play :
#   T-136  réserve : retrait du présentoir (main ou réserve), Display Best, pose depuis la réserve, « No free display »,
#          jamais de perte ni de doublon d'objet ;
#   T-283  achat d'un présentoir puis d'un niveau de résistance : construction lancée, panneau des présentoirs rétabli ;
#   T-318  niveau 6 : DisplayStand_31 construit, CollectPad_31 avec lui, places 32 à 38 cachées ;
#   T-384  une mutation augmente le $/s (facteur littéral de L-084), attributs de mutation et nom sur l'objet exposé ;
#   T-561  SignAtUpgrade : portée d'achat du serveur et invite de repli inchangées, panneau devant le présentoir suivant.
#   L-607  UpgradeSignFloorStep (18/12) : achat de l'étage, panneau et invite de repli sur StageUpgradePoint ; passe en plus
#          « coupee-l607off » (monde a53, interrupteurs coupés) : au 8e présentoir, comme avant.
# Deux mondes, chacun en deux passes (tools/ironix/bancs/preuves1-commun/passe.sh : vue PROD de l'arbre testé « coupee »,
# et la même avec les 106 interrupteurs de la candidate du 17/12 « candidate ») :
#   a53   vrais DataService, ShopService, DisplayService, InventoryService, HeldItemService, PlotService, UnboxService
#         (serveur) et UpgradeController, ShopBuildController (client) sur le faux Roblox d'a53 (comme l467level) ;
#   a280  vrais RayonService, ShopStageService, ShopWallsService sur la boutique à étage d'a280/a427 (comme a427).
# Attendus en littéraux (prix de Config/Economy relevés à la main, facteurs de mutation de L-084), jamais recalculés.
# Preuve du rouge : mutants.sh (sortie dans mutants.out).
#   bash run.sh [racine du dépôt]      VERBOSE=1 : sortie complète ; P1B_PASSES="coupee candidate" ; P1B_MONDES="a53 a280"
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
SRC="${P1B_SRC:-$ROOT/src}"
LUAU="$HOME/.rokit/bin/luau.exe"
LABEL="banc preuves1-boutique (T-136, T-283, T-318, T-384, T-561)"
PASSE="$ME/../preuves1-commun/passe.sh"
P584="$NOTES/a584-banc"
B53="$NOTES/a150-banc/autres-bancs/a53-banc"
H266="$NOTES/a266-banc"
for f in "$PASSE" "$P584/pre.luau" "$B53/stubs.luau" "$B53/setup51.luau" "$H266/setup266.luau" "$NOTES/a52-banc/stubs.luau" "$NOTES/a280-banc/part-harness.luau" "$NOTES/a127-banc/autres-bancs/a83-banc/ext-a83.luau"; do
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
	total=$((total + c))
	failed=$((failed + f))
}
sources() { # sources <racine src> <liste de chemins sous src>
	(cd "$1" && find $2 -name '*.luau' | sort) | awk -v root="$1" '{ f = $0; p = root "/" f; rs = RS; RS = "^$"; c = ""; getline c < p; close(p); RS = rs; gsub(/\r/, "", c); printf "SOURCES[\"%s\"] = [==========[\n%s\n]==========]\n", f, c }'
}

FILES53="shared server/Services/QuestService.luau server/Services/WheelService.luau server/Services/Prize server/Services/RewardService.luau server/Services/InventoryService.luau server/Services/IndexService.luau server/Services/MonetizationService.luau server/Services/DataService.luau server/Services/DisplayService.luau server/Services/PlotService.luau server/Services/TrainingService.luau server/Services/UnboxService.luau server/Services/StatsService.luau server/Services/ToolService.luau server/Services/ShopService.luau server/Services/CosmeticService.luau server/Services/HeldItemService.luau client/Controllers/RewardsController.luau client/Controllers/QuestController.luau client/Controllers/WheelController.luau client/Controllers/UI client/Controllers/UnboxController.luau client/Controllers/InventoryController.luau client/Controllers/Unbox client/Controllers/UpgradeController.luau client/Controllers/ShopBuildController.luau"
FILES280="shared server/Services/RayonService.luau server/Services/ShopStageService.luau server/Services/ShopWallsService.luau client/Controllers/UpgradeController.luau"
for PASS in ${P1B_PASSES:-coupee candidate coupee-l607off}; do
	L607=on
	case "$PASS" in *-l607off) L607=off; PASS="${PASS%-l607off}"; P1B_MONDES_PASS=a53 ;; *) P1B_MONDES_PASS="${P1B_MONDES:-a53 a280}" ;; esac
	COPY="$TMP/src-$PASS-$L607"
	if ! out=$(bash "$PASSE" "$SRC" "$COPY" "$PASS" 2>&1); then echo "  $PASS : copie impossible ($out)"; failed=$((failed + 1)); continue; fi
	for MONDE in $P1B_MONDES_PASS; do
		OUT="$TMP/p1b.$PASS.$L607.$MONDE.luau"
		if [ "$MONDE" = "a53" ]; then
			{
				printf -- '--!nocheck\nP1B_PASS = "%s"\nP1B_L607 = "%s"\n' "$PASS" "$L607"
				if [ "${VERBOSE:-}" = "1" ]; then echo "VERBOSE = true"; fi
				cat "$P584/pre.luau"
				cat "$B53/stubs.luau" "$B53/ext29.luau" "$B53/ext38.luau" "$B53/ext46.luau" "$B53/stub-anticheat.luau" "$B53/ext51.luau" "$B53/ext53.luau" | sed -E 's/^(\t\tContentProvider = ContentProvider,)\r?$/\1 PolicyService = SERVER_POLICY, GuiService = { ReducedMotionEnabled = false },/'
				sources "$COPY" "$FILES53"
				cat "$B53/features.luau" "$B53/setup51.luau" "$B53/setup53.luau" "$H266/setup266.luau"
				tr -d '\r' < "$ME/tests-a53.luau"
			} > "$OUT"
		else
			{
				printf -- '--!nocheck\nP1B_PASS = "%s"\n' "$PASS"
				cat "$NOTES/a52-banc/stubs.luau" "$NOTES/a127-banc/autres-bancs/a83-banc/ext-a83.luau"
				sources "$COPY" "$FILES280"
				cat "$NOTES/a280-banc/part-harness.luau"
				tr -d '\r' < "$ME/tests-a280.luau"
			} > "$OUT"
		fi
		run "$PASS-$MONDE$(if [ "$L607" = off ]; then echo -l607off; fi)" "$OUT"
	done
done

echo "$LABEL : $total vérification(s), $failed échec(s)"
[ "$total" -gt 0 ] || exit 1
exit $((failed > 0))
