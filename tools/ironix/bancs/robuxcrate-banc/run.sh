#!/usr/bin/env bash
# Banc robuxcrate (13/12, Cantin : « pour la caisse exclusive, tu peux faire les tests et mettre les produits en prod ») :
# la caisse exclusive (Config/Monetization.Crate, Features.RobuxCrate) telle que la PROD la verrait une fois allumée.
# Vrais MonetizationService, DataService, InventoryService, DisplayService ; interrupteurs du fichier tels quels (pas de
# coupe.sh : c'est l'arbre qui part en PROD), seul RobuxCrate est posé par passe ; Ids de banc Crate1 8301, Crate3 8302,
# Crate10 8303 (les vrais sont à 0 tant que les produits ne sont pas créés).
#   on    RobuxCrate = true : contenu, chances et prix en littéraux ; ×1, ×3, ×10 (nombre d'objets, profil écrit, reçus
#         rejoués, retour du joueur) ; compte restreint et règle illisible (PolicyService) ; don en erreur (PendingGrants,
#         redonné une seule fois, joueur resté ou revenu) ; tirages ;
#   off   RobuxCrate = false (comme aujourd'hui) : rien vendu ni donné.
# Harnais des notes partagées (comme promesses et bullespayantes : faux Roblox d'a53, setup51, setup53, setup266, faux
# PolicyService d'a584) ; NOTES=<dossier> pour forcer.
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
LABEL="banc robuxcrate (caisse exclusive prête pour la PROD)"
if ! grep -q "KeyPrefix = \"Crate\"" "$SRC/shared/Config/Monetization.luau" 2>/dev/null; then
	echo "$LABEL : SAUTÉ, pas de Monetization.Crate : 0 vérification(s), 0 échec(s)"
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
FILES="shared server/Services/QuestService.luau server/Services/WheelService.luau server/Services/Prize server/Services/RewardService.luau server/Services/InventoryService.luau server/Services/IndexService.luau server/Services/MonetizationService.luau server/Services/DataService.luau server/Services/DisplayService.luau server/Services/PlotService.luau server/Services/TrainingService.luau server/Services/UnboxService.luau server/Services/StatsService.luau server/Services/ToolService.luau server/Services/ShopService.luau client/Controllers/RewardsController.luau client/Controllers/QuestController.luau client/Controllers/WheelController.luau client/Controllers/UI client/Controllers/UnboxController.luau client/Controllers/InventoryController.luau client/Controllers/Unbox"
for PASS in on off; do
	COPY="$TMP/src-$PASS"
	rm -rf "$COPY"
	cp -r "$SRC" "$COPY"
	M="$COPY/shared/Config/Monetization.luau"
	F="$COPY/shared/Config/Features.luau"
	if [ "$PASS" = "on" ]; then V=true; else V=false; fi
	perl -pi -e "s/^(\\t)RobuxCrate = (true|false),/\${1}RobuxCrate = $V,/; s/^(\\t)RobuxCrateDev = (true|false),/\${1}RobuxCrateDev = false,/" "$F"
	perl -pi -e 's/(\{ Count = 1, Price = \d+, Id = )\d+ \}/${1}8301 }/; s/(\{ Count = 3, Price = \d+, Id = )\d+ \}/${1}8302 }/; s/(\{ Count = 10, Price = \d+, Id = )\d+ \}/${1}8303 }/' "$M"
	if ! grep -q "^	RobuxCrate = $V," "$F" || ! grep -q "^	RobuxCrateDev = false," "$F"; then echo "  $PASS : RobuxCrate pas posé"; failed=$((failed + 1)); continue; fi
	if ! grep -q "Count = 10, Price = [0-9]*, Id = 8303 }" "$M" || ! grep -q "Count = 1, Price = [0-9]*, Id = 8301 }" "$M"; then echo "  $PASS : Ids de banc pas posés"; failed=$((failed + 1)); continue; fi
	OUT="$TMP/rc.$PASS.luau"
	{
		printf -- '--!nocheck\nRC_PASS = "%s"\n' "$PASS"
		if [ "${VERBOSE:-}" = "1" ]; then echo "VERBOSE = true"; fi
		cat "$P584/pre.luau"
		cat "$B53/stubs.luau" "$B53/ext29.luau" "$B53/ext38.luau" "$B53/ext46.luau" "$B53/stub-anticheat.luau" "$B53/ext51.luau" "$B53/ext53.luau" | sed -E 's/^(\t\tContentProvider = ContentProvider,)\r?$/\1 PolicyService = SERVER_POLICY,/'
		sources "$COPY" "$FILES"
		cat "$B53/features.luau" "$B53/setup51.luau" "$B53/setup53.luau" "$H266/setup266.luau"
		tr -d '\r' < "$ME/tests.luau"
	} > "$OUT"
	if ! grep -q "PolicyService = SERVER_POLICY" "$OUT"; then echo "  $PASS : faux PolicyService pas posé"; failed=$((failed + 1)); continue; fi
	run "$PASS" "$OUT"
done

echo "$LABEL : $total vérification(s), $failed échec(s)"
exit $((failed > 0))
