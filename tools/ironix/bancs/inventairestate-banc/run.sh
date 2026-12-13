#!/usr/bin/env bash
# Banc hors Studio du renvoi de l'état d'inventaire (Cantin, 13/12, audit I2x, L-770 1a « écran vide » ;
# Features.InventoryStateResend / InventoryStateResendDev, avec OwnerInventoryState). Harnais du banc a142 (faux Roblox d'a51,
# vrais InventoryService, InventoryStateController, InventoryController, HotbarController…), lu sur place dans les notes.
#   lost  interrupteur allumé : premier InventoryStateText perdu (client pas encore à l'écoute) ; au démarrage du client
#         il le redemande, reçoit le texte courant, une seule fois par session ; client déjà prêt : aucun envoi en plus ;
#         un changement ultérieur part normalement
#   off   interrupteur coupé : le premier envoi perdu reste perdu (comme avant), aucun renvoi
#   bash run.sh [racine du dépôt]      VERBOSE=1 : aussi les lignes ok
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
H="$NOTES/a142-banc"
A118="$NOTES/a118-banc"
A76="$NOTES/a76-banc"
A74="$A76/autres-bancs/a74-banc"
A61="$NOTES/a62-banc/autres-bancs/a61-banc"
B51="$A61/autres-bancs/a51-banc"
B53="$A61/autres-bancs/a53-banc"
A105="$NOTES/a105-banc"
FILES="shared client/Controllers/UI server/Services/InventoryService.luau server/Services/IndexService.luau server/Services/MonetizationService.luau server/Services/DataService.luau server/Services/DisplayService.luau server/Services/PlotService.luau server/Services/TrainingService.luau server/Services/UnboxService.luau server/Services/StatsService.luau server/Services/ToolService.luau server/Services/ShopService.luau server/Services/HotbarService.luau server/Services/PvPService.luau server/Services/HeldItemService.luau client/Controllers/UnboxController.luau client/Controllers/InventoryController.luau client/Controllers/HotbarController.luau client/Controllers/InventoryStateController.luau client/Controllers/Unbox"
sources() {
	(cd "$SRC" && find $FILES -name '*.luau' | sort) | awk -v root="$SRC" '{ f = $0; p = root "/" f; rs = RS; RS = "^$"; c = ""; getline c < p; close(p); RS = rs; gsub(/\r/, "", c); printf "SOURCES[\"%s\"] = [==========[\n%s\n]==========]\n", f, c }'
}
total_checks=0
total_fails=0
for name in lost off; do
	D="$(mktemp -d)"
	OUT="$D/run.$name.luau"
	{
		echo "SCENARIO = \"$name\""
		if [ "${VERBOSE:-}" = "1" ]; then echo "VERBOSE = true"; fi
		cat "$B51/stubs.luau" "$B51/ext29.luau" "$B51/ext38.luau" "$B51/ext46.luau" "$B51/stub-anticheat.luau" "$B51/ext51.luau" "$B53/ext53.luau" "$A61/ext61.luau" "$A74/ext74.luau" "$A76/ext76.luau" "$A118/ext118.luau"
		sources
		cat "$B51/features.luau" "$ME/pre.luau" "$B51/setup.luau" "$A61/setup61.luau" "$A74/setup74.luau" "$A76/setup76.luau" "$A105/ext105.luau" "$H/setup142.luau" "$ME/tests.luau"
	} > "$OUT"
	out=$("$LUAU" "$(cygpath -w "$OUT")" 2>&1)
	rm -rf "$D"
	line=$(printf '%s\n' "$out" | grep -E "^scénario .* : [0-9]+ vérification\(s\), [0-9]+ échec\(s\)$" | tail -1)
	if [ "${VERBOSE:-}" = "1" ]; then printf '%s\n' "$out"; else printf '%s\n' "$out" | grep -E "ÉCHEC|ERREUR" | head -30; fi
	if [ -z "$line" ]; then
		printf '%s\n' "$out" | tail -20
		echo "  inventairestate-$name : arrêté avant la fin"
		total_fails=$((total_fails + 1))
		continue
	fi
	c=$(printf '%s' "$line" | sed -E 's/.* : ([0-9]+) vérification.*/\1/')
	f=$(printf '%s' "$line" | sed -E 's/.*, ([0-9]+) échec.*/\1/')
	echo "  inventairestate-$name : $c contrôles, $f raté(s)"
	total_checks=$((total_checks + c))
	total_fails=$((total_fails + f))
done
echo "banc inventairestate (renvoi de l'état d'inventaire) : $total_checks vérification(s), $total_fails échec(s)"
exit $((total_fails > 0))
