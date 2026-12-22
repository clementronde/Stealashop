#!/usr/bin/env bash
# devprod (11/12, DEV = PROD, Cantin) : ce banc suppose les interrupteurs de main d'avant l'alignement ; il tourne sur une copie de src où le relevé tools/ironix/sortie-v1-candidate.changements.tsv est remis à main (sortie-lot1-banc/coupe.sh) ; arbre sans relevé : tel quel.
if [ -z "${SORTIE_LOT1_COUPE:-}" ]; then L1="$(cd "$(dirname "$0")" && pwd)"; while [ ! -f "$L1/sortie-lot1-banc/coupe.sh" ] && [ "$L1" != "/" ]; do L1="$(dirname "$L1")"; done; [ -f "$L1/sortie-lot1-banc/coupe.sh" ] || L1="${NOTES_BANCS:-/c/Users/ironi/AppData/Local/Claude-Data/claude_pzs8sxrjxfjjc/side-session-notes/local_8069c51a-7fa2-4234-b865-b99cadfc62e3}"; exec bash "$L1/sortie-lot1-banc/coupe.sh" "$0" "$@"; fi
# Banc promesses (11/12, audit de la surveillance de la PROD ; Features.PromiseFixes / PromiseFixesDev, Shared/PromiseFixes) :
# promesses faites au joueur tenues ou tracées, résultat attendu séparé du défaut technique.
#   serveur on   PromiseFixes allumé : achat Robux pas livrable (arme déjà possédée) prévenu, PurchaseHeld CannotGrant,
#                reçu jamais accepté ; RobuxDelivered une fois par don réussi (reçu neuf et don à refaire) ; récompense
#                dont le don plante pas notée puis réclamée une seule fois ; don à moitié fait noté (jamais deux fois) ;
#                contrôle d'inventaire en erreur sans perte (objet gardé, un seul avertissement, rangé ensuite) ;
#                inventaire vraiment plein inchangé ; avertissements sans nom de joueur ; Mark, Price, table de vérité On ;
#   serveur off  le fichier (PROD) : le comportement d'avant, exactement ;
#   telem        vrai TelemetryService : HeistEnded (Secured, InventoryFull, Caught…) une fois par fin de portage, DEV
#                allumé, PROD coupé, PROD forcé.
# Harnais des notes partagées (comme l440 serveur : faux Roblox d'a53, setup51, setup53, setup266, faux PolicyService
# d'a584 ; telem : faux Roblox minimal d'a598-banc/telem.luau) ; NOTES=<dossier> pour forcer.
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
LABEL="banc promesses (achats Robux, récompenses, rangement, fin de braquage)"
if [ ! -f "$SRC/shared/PromiseFixes.luau" ]; then
	echo "$LABEL : SAUTÉ, pas de Shared/PromiseFixes : 0 vérification(s), 0 échec(s)"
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

# Serveur : vrais MonetizationService, RewardService, UnboxService, CosmeticService, ToolService, DataService…
FILES="shared server/Services/QuestService.luau server/Services/WheelService.luau server/Services/Prize server/Services/RewardService.luau server/Services/InventoryService.luau server/Services/IndexService.luau server/Services/MonetizationService.luau server/Services/DataService.luau server/Services/DisplayService.luau server/Services/PlotService.luau server/Services/TrainingService.luau server/Services/UnboxService.luau server/Services/StatsService.luau server/Services/ToolService.luau server/Services/ShopService.luau server/Services/CosmeticService.luau client/Controllers/RewardsController.luau client/Controllers/QuestController.luau client/Controllers/WheelController.luau client/Controllers/UI client/Controllers/UnboxController.luau client/Controllers/InventoryController.luau client/Controllers/Unbox"
for PASS in on off; do
	COPY="$TMP/src-$PASS"
	rm -rf "$COPY"
	cp -r "$SRC" "$COPY"
	M="$COPY/shared/Config/Monetization.luau"
	F="$COPY/shared/Config/Features.luau"
	# Comme l440 : Ids PROD remis à 0, puis Ids de banc (Crowbar 7001, Wind 7003, Turbo 7005) ; armes et trails en Robux allumés.
	sed -i -E 's/(Kind = "[A-Za-z]+", ItemId = "[A-Za-z]+", Id = )[0-9]+,/\10,/' "$M"
	sed -i -E 's/(ItemId = "Crowbar", Id = )0,/\17001,/; s/(ItemId = "Wind", Id = )0,/\17003,/; s/(ItemId = "Turbo", Id = )0,/\17005,/' "$M"
	sed -i -e "s/ShelfOpen = true,/ShelfOpen = false,/" -e "s/^	CosmeticRobuxBuy = false,/	CosmeticRobuxBuy = true,/" "$F"
	if [ "$PASS" = "on" ]; then sed -i "s/^	PromiseFixes = false,/	PromiseFixes = true,/" "$F"; fi
	# 22/12 : CarryNeverLost (décision de Cantin du 14/12 : un objet porté n'est jamais perdu, allumé partout) : passe on, le
	# fichier tel quel (5b : objet rangé au-delà du plafond) ; passe off, coupé (5b : le refus d'avant, « InventoryFull »).
	if [ "$PASS" = "off" ]; then
		sed -i -E "s/^	(CarryNeverLost(Dev)?) = true,/	\1 = false,/" "$F"
		if grep -qE "^	CarryNeverLost(Dev)? = true," "$F"; then echo "  serveur $PASS : CarryNeverLost pas coupé"; failed=$((failed + 1)); continue; fi
	elif ! grep -q "^	CarryNeverLost = true," "$F"; then echo "  serveur $PASS : CarryNeverLost pas allumé en PROD"; failed=$((failed + 1)); continue; fi
	if ! grep -q 'ItemId = "Crowbar", Id = 7001,' "$M" || ! grep -q 'ItemId = "Turbo", Id = 7005,' "$M"; then echo "  serveur $PASS : Ids de banc pas posés"; failed=$((failed + 1)); continue; fi
	if ! grep -q "^	CosmeticRobuxBuy = true," "$F"; then echo "  serveur $PASS : CosmeticRobuxBuy pas trouvé"; failed=$((failed + 1)); continue; fi
	if [ "$PASS" = "on" ] && ! grep -q "^	PromiseFixes = true," "$F"; then echo "  serveur $PASS : PromiseFixes pas trouvé"; failed=$((failed + 1)); continue; fi
	OUT="$TMP/serveur.$PASS.luau"
	{
		printf -- '--!nocheck\nPF_PASS = "%s"\n' "$PASS"
		if [ "${VERBOSE:-}" = "1" ]; then echo "VERBOSE = true"; fi
		cat "$P584/pre.luau"
		cat "$B53/stubs.luau" "$B53/ext29.luau" "$B53/ext38.luau" "$B53/ext46.luau" "$B53/stub-anticheat.luau" "$B53/ext51.luau" "$B53/ext53.luau" | sed -E 's/^(\t\tContentProvider = ContentProvider,)\r?$/\1 PolicyService = SERVER_POLICY,/'
		sources "$COPY" "$FILES"
		cat "$B53/features.luau" "$B53/setup51.luau" "$B53/setup53.luau" "$H266/setup266.luau"
		tr -d '\r' < "$ME/tests.serveur.luau"
	} > "$OUT"
	run "serveur $PASS" "$OUT"
done

# Telem : vrai TelemetryService sur le faux Roblox minimal (HeistEnded).
OUT="$TMP/telem.luau"
{
	if [ "${VERBOSE:-}" = "1" ]; then echo "VERBOSE = true"; else echo "VERBOSE = false"; fi
	echo "SOURCES = {}"
	sources "$SRC" "shared/Config/DeepFreeze.luau shared/Config/Features.luau shared/Config/Telemetry.luau shared/PromiseFixes.luau server/Services/TelemetryService.luau"
	tr -d '\r' < "$ME/telem.luau"
} > "$OUT"
run "telem" "$OUT"

echo "$LABEL : $total vérification(s), $failed échec(s)"
exit $((failed > 0))
