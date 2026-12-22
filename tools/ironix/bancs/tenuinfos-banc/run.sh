#!/usr/bin/env bash
# Banc tenuinfos (Cantin 17/12 soir : « pour les objets tenus en main, il faudrait qu'on voie leur nom, leur poids, leur
# mutation et leur prix, comme quand ils sont posés » ; Features.HeldItemInfo / HeldItemInfoDev).
#   serveur  vrais HeldItemService, DisplayService, InventoryService… sur le harnais du banc a142 (faux Roblox d'a51 et ses
#            extensions, setup142, lus en place dans les notes de bancs, sous sortie-lot1/coupe.sh et f101-bancs/corrige.sh) :
#            on  : l'objet tenu porte le BB_Item d'un objet exposé (nom, rareté, $/s, mutation, poids), mêmes textes que le
#                  même objet sur un présentoir, accroché à une pièce soudée à la poignée, un seul, sur l'objet de chaque
#                  joueur, aussi sous antivol ; profil inchangé ;
#            off : aucun BB_Item en main, HeldIncome posé (comme avant).
#   client   vrai HeldIncomeController sur le harnais d'a469 (a60, a190, a230) :
#            on  : BB_HeldIncome éteint quand BB_Item est là (un seul « $/s »), sauf sous antivol (BB_Item éteint, comme au
#                  sol) jusqu'à UnlockAt ; BB_Item arrivé en retard ; nettoyage ;
#            off : BB_HeldIncome comme avant, BB_Item jamais touché.
#   source   aucune boucle par image ajoutée dans HeldIncomeController.
# Attentes en littéraux (noms du catalogue, « UNCOMMON », « COLOSSAL », « 237 KG ») ; le « $/s » comparé au même objet exposé.
# Entrée du lanceur :  "tenuinfos:$REPO/tools/ironix/bancs/tenuinfos-banc/run.sh:$REPO"
#   bash run.sh [racine du dépôt]   TENUINFOS_PASSES="on off" ; VERBOSE=1 : sortie complète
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
if [ -z "${SORTIE_LOT1_COUPE:-}" ]; then
	exec bash "$N/sortie-lot1-banc/coupe.sh" "$0" "$@"
fi
if [ -z "${TENUINFOS_IDS:-}" ]; then
	export TENUINFOS_IDS=1
	exec bash "$N/f101-bancs/corrige.sh" tenuinfos bash "$0" "$@"
fi
ROOT="${1:-/c/StealAShop}"
ROOT="${ROOT%/src}"
SRC="$ROOT/src"
LUAU="$HOME/.rokit/bin/luau.exe"
LABEL="banc tenuinfos (nom, rareté, prix, mutation et poids de l'objet tenu, comme posé)"
if ! grep -q "HeldItemInfo = " "$SRC/shared/Config/Features.luau" 2>/dev/null; then
	echo "$LABEL : SAUTÉ, HeldItemInfo pas encore fusionné : 0 vérification(s), 0 échec(s)"
	exit 0
fi
A142="$N/a142-banc"
A118="$N/a118-banc"
A76="$N/a76-banc"
A74="$A76/autres-bancs/a74-banc"
A61="$N/a62-banc/autres-bancs/a61-banc"
B51="$A61/autres-bancs/a51-banc"
B53="$A61/autres-bancs/a53-banc"
A105="$N/a105-banc"
A60="$N/a134-banc/autres-bancs/a60"
A190="$N/a205-banc/autres-bancs/a190"
A230="$N/a230-banc"
SFILES="shared client/Controllers/UI server/Services/InventoryService.luau server/Services/IndexService.luau server/Services/MonetizationService.luau server/Services/DataService.luau server/Services/DisplayService.luau server/Services/PlotService.luau server/Services/TrainingService.luau server/Services/UnboxService.luau server/Services/StatsService.luau server/Services/ToolService.luau server/Services/ShopService.luau server/Services/HotbarService.luau server/Services/PvPService.luau server/Services/HeldItemService.luau client/Controllers/UnboxController.luau client/Controllers/InventoryController.luau client/Controllers/HotbarController.luau client/Controllers/Unbox"
CFILES="shared client/Controllers/HeldIncomeController.luau"
# sources <fichiers> <passe client> : client (on ou off) : HeldIncomeAll = true (allumé en PROD, coupé par coupe.sh : objets
# des autres joueurs suivis) ; HeldItemInfo posé selon la passe (23/12 : allumé partout depuis le 17/12, f0cd3ef2, Cantin : plus
# aucune différence entre DEV et PROD) ; vide (serveur) : tel quel (setFeature dans srv-pre)
sources() {
	(cd "$SRC" && find $1 -name '*.luau' | sort) | awk -v root="$SRC" -v on="$2" '{ f = $0; p = root "/" f; rs = RS; RS = "^$"; c = ""; getline c < p; close(p); RS = rs; gsub(/\r/, "", c); if (on != "" && f == "shared/Config/Features.luau") { sub(/HeldIncomeAll = false/, "HeldIncomeAll = true", c) } if (on != "" && f == "shared/Config/Features.luau") { n = sub(/\n\tHeldItemInfo = (true|false),/, "\n\tHeldItemInfo = " (on == "on" ? "true" : "false") ",", c); if (n != 1) { print "error(\"tenuinfos : HeldItemInfo introuvable\")" } } printf "SOURCES[\"%s\"] = [==========[\n%s\n]==========]\n", f, c }'
}
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
total=0
failed=0
# compte <partie> <sortie> : ajoute « N vérification(s), M échec(s) » de la dernière ligne au total
compte() {
	local line c f
	line=$(printf '%s\n' "$2" | grep -oE "[0-9]+ vérification\(s\), [0-9]+ échec\(s\)$" | tail -1)
	if [ -z "$line" ]; then
		printf '%s\n' "$2" | tail -25 | sed "s/^/[$1] /"
		echo "  $1 : arrêté avant la fin (erreur ci-dessus)"
		failed=$((failed + 1))
		return
	fi
	if [ "${VERBOSE:-}" = "1" ]; then printf '%s\n' "$2"; else printf '%s\n' "$2" | grep -E "ÉCHEC|ERREUR" | sed "s/^/[$1] /" | head -40 || true; fi
	c=$(printf '%s' "$line" | sed -E 's/^([0-9]+) vérif.*/\1/')
	f=$(printf '%s' "$line" | sed -E 's/.*, ([0-9]+) échec.*/\1/')
	echo "  $1 : $c vérification(s), $f échec(s)"
	total=$((total + c))
	failed=$((failed + f))
}
for PASS in ${TENUINFOS_PASSES:-on off}; do
	OUT="$TMP/srv.$PASS.luau"
	{
		if [ "${VERBOSE:-}" = "1" ]; then echo "VERBOSE = true"; fi
		echo "TENUINFOS_PASS = \"$PASS\""
		cat "$B51/stubs.luau" "$B51/ext29.luau" "$B51/ext38.luau" "$B51/ext46.luau" "$B51/stub-anticheat.luau" "$B51/ext51.luau" "$B53/ext53.luau" "$A61/ext61.luau" "$A74/ext74.luau" "$A76/ext76.luau" "$A118/ext118.luau"
		sources "$SFILES" ""
		cat "$B51/features.luau"
		tr -d '\r' < "$H/srv-pre.luau"
		cat "$B51/pre.on.luau" "$B51/setup.luau" "$A61/setup61.luau" "$A74/setup74.luau" "$A76/setup76.luau" "$A105/ext105.luau" "$A142/setup142.luau"
		tr -d '\r' < "$H/srv-tests.luau"
	} > "$OUT"
	compte "serveur $PASS" "$("$LUAU" "$(cygpath -w "$OUT")" 2>&1)"
	OUT="$TMP/client.$PASS.luau"
	{
		if [ "${VERBOSE:-}" = "1" ]; then echo "VERBOSE = true"; fi
		echo "MODE_TENU = \"$PASS\""
		cat "$A60/stubs.luau"
		sed -E -f "$A190/patches/quint.sed" "$A60/ext-motion.luau"
		cat "$A60/ext-a60.luau" "$N/a155-banc/ext-tohex.luau"
		sources "$CFILES" "$PASS"
		cat "$A60/setup.luau" "$A60/setup-a60.luau" "$A190/setup190.luau" "$A230/setup230.luau"
		tr -d '\r' < "$H/client-tests.luau"
	} > "$OUT"
	compte "client $PASS" "$("$LUAU" "$(cygpath -w "$OUT")" 2>&1)"
done
if grep -qE "RenderStepped|Heartbeat|\.Stepped|BindToRenderStep" "$SRC/client/Controllers/HeldIncomeController.luau"; then
	echo "  ÉCHEC source : boucle par image dans HeldIncomeController"
	failed=$((failed + 1))
fi
total=$((total + 1))
echo "$LABEL : $total vérification(s), $failed échec(s)"
exit $((failed > 0))
