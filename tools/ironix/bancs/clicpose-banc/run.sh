#!/usr/bin/env bash
# Banc clicpose (Clément 14/12, précisé par Cantin : « poser au sol objet pour délock […] cliquer n'importe où » ;
# Features.ClickToPlace / ClickToPlaceDev) : vrais InventoryController (client), InventoryService, DisplayService,
# UnboxService, HeldItemService (serveur) sur le harnais du banc a432 (faux Roblox d'a51 et ses extensions, lus en place
# dans les notes de bancs, sous les enveloppes sortie-lot1/coupe.sh et f101-bancs/corrige.sh comme a432).
#   on   ClickToPlace = true (Dev à false : le harnais n'est pas le jeu DEV) : objet sous antivol posé à ses pieds au clic
#        (mode pose, ou en main sans lui ; visée n'importe où, même dans le vide) ; objet libre en main posé sur le
#        présentoir libre le plus proche ; aucun présentoir libre : refus (« All your displays are full! ») ; hors de sa
#        boutique : comme avant ; étape du tuto qui attend autre chose : comme avant ; toucher (TouchTap) comme le clic ;
#        clic sur un bouton d'UI (processed) : rien ;
#   off  ClickToPlace = false, Dev à false : exactement comme avant (pose au point visé, rien au clic avec un objet libre).
# Attentes en littéraux (présentoirs, décalage de standNear 1,5 stud, textes des Notify).
# Entrée du lanceur :  "clicpose:$REPO/tools/ironix/bancs/clicpose-banc/run.sh:$REPO"
#   bash run.sh [racine du dépôt]   CLICPOSE_PASSES="on off" ; VERBOSE=1 : sortie complète
set -u
H="$(cd "$(dirname "$0")" && pwd)"
if [ -z "${NOTES:-}" ]; then
	BASE="${LOCALAPPDATA:-$HOME/AppData/Local}"
	command -v cygpath >/dev/null 2>&1 && BASE="$(cygpath -u "$BASE")"
	NOTES="$BASE/Claude-Data/claude_pzs8sxrjxfjjc/side-session-notes/local_8069c51a-7fa2-4234-b865-b99cadfc62e3"
	for d in "$BASE"/Claude-Data/*/side-session-notes/local_8069c51a-7fa2-4234-b865-b99cadfc62e3; do
		[ -d "$d" ] && { NOTES="$d"; break; }
	done
	export NOTES
fi
N="$NOTES"
# Enveloppes d'a432 : lot 1 remis comme avant (sortie-lot1/coupe.sh), Ids du Creator Hub (f101-bancs/corrige.sh).
if [ -z "${SORTIE_LOT1_COUPE:-}" ]; then
	exec bash "$N/sortie-lot1-banc/coupe.sh" "$0" "$@"
fi
if [ -z "${CLICPOSE_IDS:-}" ]; then
	export CLICPOSE_IDS=1
	exec bash "$N/f101-bancs/corrige.sh" clicpose bash "$0" "$@"
fi
ROOT="${1:-/c/StealAShop}"
ROOT="${ROOT%/src}"
SRC="$ROOT/src"
LUAU="$HOME/.rokit/bin/luau.exe"
LABEL="banc clicpose (clic n'importe où dans sa boutique : au sol sous antivol, sur un présentoir libre sinon)"
if ! grep -q "ClickToPlace = " "$SRC/shared/Config/Features.luau" 2>/dev/null; then
	echo "$LABEL : SAUTÉ, ClickToPlace pas encore fusionné : 0 vérification(s), 0 échec(s)"
	exit 0
fi
A432="$N/a432-banc"
A142="$N/a142-banc"
A118="$N/a118-banc"
A76="$N/a76-banc"
A74="$A76/autres-bancs/a74-banc"
A61="$N/a62-banc/autres-bancs/a61-banc"
B51="$A61/autres-bancs/a51-banc"
B53="$A61/autres-bancs/a53-banc"
A105="$N/a105-banc"
A152="$N/a152-banc"
FILES="shared client/Controllers/UI server/Services/InventoryService.luau server/Services/IndexService.luau server/Services/MonetizationService.luau server/Services/DataService.luau server/Services/DisplayService.luau server/Services/PlotService.luau server/Services/TrainingService.luau server/Services/UnboxService.luau server/Services/StatsService.luau server/Services/ToolService.luau server/Services/ShopService.luau server/Services/HotbarService.luau server/Services/PvPService.luau server/Services/HeldItemService.luau client/Controllers/UnboxController.luau client/Controllers/InventoryController.luau client/Controllers/HotbarController.luau client/Controllers/DisplayController.luau client/Controllers/Unbox"
sources() {
	(cd "$SRC" && find $FILES -name '*.luau' | sort) | awk -v root="$SRC" '{ f = $0; p = root "/" f; rs = RS; RS = "^$"; c = ""; getline c < p; close(p); RS = rs; gsub(/\r/, "", c); printf "SOURCES[\"%s\"] = [==========[\n%s\n]==========]\n", f, c }'
}
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
total=0
failed=0
for PASS in ${CLICPOSE_PASSES:-on off}; do
	OUT="$TMP/clicpose.$PASS.luau"
	{
		if [ "${VERBOSE:-}" = "1" ]; then echo "VERBOSE = true"; fi
		echo "CLICPOSE_PASS = \"$PASS\""
		cat "$B51/stubs.luau" "$B51/ext29.luau" "$B51/ext38.luau" "$B51/ext46.luau" "$B51/stub-anticheat.luau" "$B51/ext51.luau" "$B53/ext53.luau" "$A61/ext61.luau" "$A74/ext74.luau" "$A76/ext76.luau" "$A118/ext118.luau"
		sources
		cat "$B51/features.luau"
		tr -d '\r' < "$H/pre.luau"
		cat "$B51/pre.on.luau" "$B51/setup.luau" "$A61/setup61.luau" "$A74/setup74.luau" "$A76/setup76.luau" "$A105/ext105.luau" "$A142/setup142.luau" "$A152/setup152.luau" "$A152/steal152.luau" "$A432/aides.luau"
		tr -d '\r' < "$H/tests.luau"
	} > "$OUT"
	out=$("$LUAU" "$(cygpath -w "$OUT")" 2>&1)
	line=$(printf '%s\n' "$out" | grep -oE "[0-9]+ vérification\(s\), [0-9]+ échec\(s\)$" | tail -1)
	if [ -z "$line" ]; then
		printf '%s\n' "$out" | tail -25 | sed "s/^/[$PASS] /"
		echo "  $PASS : arrêté avant la fin (erreur ci-dessus)"
		failed=$((failed + 1))
		continue
	fi
	if [ "${VERBOSE:-}" = "1" ]; then printf '%s\n' "$out"; else printf '%s\n' "$out" | grep -E "ÉCHEC|ERREUR" | sed "s/^/[$PASS] /" | head -40 || true; fi
	c=$(printf '%s' "$line" | sed -E 's/^([0-9]+) vérif.*/\1/')
	f=$(printf '%s' "$line" | sed -E 's/.*, ([0-9]+) échec.*/\1/')
	echo "  $PASS : $c vérification(s), $f échec(s)"
	total=$((total + c))
	failed=$((failed + f))
done
echo "$LABEL : $total vérification(s), $failed échec(s)"
exit $((failed > 0))
