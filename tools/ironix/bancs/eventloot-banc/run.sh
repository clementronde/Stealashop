#!/usr/bin/env bash
# Banc eventloot (Cantin 17/12 tard, Features.EventBoxesTop4 et EventLootSofter) : vrais Config/TruckEvent et Config/ArmoredVan
# dans un faux Roblox minimal. on : EventBoxesTop4 forcé à true : camion 2 Premium + 2 Luxe, fourgon 3 NextZone + 1 BestZone,
# réglage Softer (chance × 0,75, minimum ×2) ; StoreHeistService lit EventSofter avant la chance minimale. off : 12 colis, comme avant.
#   bash run.sh [racine du dépôt]
set -u
H="$(cd "$(dirname "$0")" && pwd)"
ROOT="${1:-/c/StealAShop}"; ROOT="${ROOT%/src}"; SRC="$ROOT/src"
LUAU="${LUAU:-$HOME/.rokit/bin/luau.exe}"
LABEL="banc eventloot (colis des camions et du fourgon)"
TMP="$(mktemp -d)"; trap 'rm -rf "$TMP"' EXIT
if ! grep -qE "^	EventBoxesTop4 = true," "$SRC/shared/Config/Features.luau" || ! grep -qE "^	EventLootSofterDev = true," "$SRC/shared/Config/Features.luau"; then
	echo "ÉCHEC : interrupteurs EventBoxesTop4 = true (alignement du 17/12 tard ; avant : false) / EventLootSofterDev = true absents"; echo "$LABEL : 1 vérification(s), 1 échec(s)"; exit 1
fi
total=0; failed=0
for PASS in on off; do
	OUT="$TMP/w.$PASS.luau"
	{
		printf -- '--!nocheck\nPASS = "%s"\nSOURCES = {}\n' "$PASS"
		for f in TruckEvent ArmoredVan Balance Features ProductIds DeepFreeze; do
			[ -f "$SRC/shared/Config/$f.luau" ] || continue
			printf 'SOURCES["%s"] = [==========[\n' "$f"
			if [ "$PASS" = "on" ] && [ "$f" = "Features" ]; then
				tr -d '\r' < "$SRC/shared/Config/$f.luau" | sed 's/^\tEventBoxesTop4 = false,/\tEventBoxesTop4 = true,/'
			elif [ "$PASS" = "off" ] && [ "$f" = "Features" ]; then # alignement du 17/12 tard : true dans le dépôt, la passe off le remet à false (jeu non DEV : …Dev ne compte pas)
				tr -d '\r' < "$SRC/shared/Config/$f.luau" | sed 's/^\tEventBoxesTop4 = true,/\tEventBoxesTop4 = false,/'
			else
				tr -d '\r' < "$SRC/shared/Config/$f.luau"
			fi
			printf '\n]==========]\n'
		done
		tr -d '\r' < "$H/tests.luau"
	} > "$OUT"
	w="$OUT"; command -v cygpath >/dev/null 2>&1 && w="$(cygpath -w "$OUT")"
	out=$("$LUAU" "$w" 2>&1)
	line=$(printf '%s\n' "$out" | grep -oE "[0-9]+ vérification\(s\), [0-9]+ échec\(s\)$" | tail -1)
	if [ -z "$line" ]; then printf '%s\n' "$out" | tail -15 | sed "s/^/[$PASS] /"; echo "  $PASS : arrêté avant la fin"; failed=$((failed + 1)); continue; fi
	printf '%s\n' "$out" | grep -E "ÉCHEC" | sed "s/^/[$PASS] /" || true
	c=$(printf '%s' "$line" | sed -E 's/^([0-9]+) vérif.*/\1/'); f=$(printf '%s' "$line" | sed -E 's/.*, ([0-9]+) échec.*/\1/')
	echo "  $PASS : $c vérification(s), $f échec(s)"; total=$((total + c)); failed=$((failed + f))
done
echo "$LABEL : $total vérification(s), $failed échec(s)"
