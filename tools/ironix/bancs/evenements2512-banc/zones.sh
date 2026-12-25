#!/usr/bin/env bash
# Points 11 et 12 de L-1050 (appelé par run.sh) : vrais EventActionsService, ItemRainService, StoreHeistService, WindowService, EventDecorController,
# DiscoScene sur le faux Roblox d'a202 ; client et faux modèles de discovolcan-banc.
#   on  décor de Clément ;  sans  modèles absents ;  off  Features.EventZones coupé : comme avant ;  mut-<nom>  une ligne du vrai code cassée.
#   bash zones.sh <src> <notes> [scénarios…]      VERBOSE=1 : sortie complète
set -u
H="$(cd "$(dirname "$0")" && pwd)"
SRC="$1"; N="$2"; shift 2
LUAU="$HOME/.rokit/bin/luau.exe"
SCENARIOS="${*:-on sans off mut-poids mut-repete mut-portee mut-tous mut-coffre mut-vide mut-force mut-plafond mut-faible mut-rues mut-suit mut-reflets mut-ballons}"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
BASE202="$N/a66-banc/autres-bancs/a30-banc"
D="$H/../discovolcan-banc"
FILES="shared server/Services/BatService.luau server/Services/CarryService.luau server/Services/GuardService.luau server/Services/StoreHeistService.luau server/Services/WindowService.luau server/Services/ToolService.luau server/Services/StatsService.luau server/Services/TruckEventService.luau server/Services/Heist server/Services/ItemRainService.luau server/Services/EventActionsService.luau client/Controllers/BatController.luau client/Controllers/HitController.luau client/Controllers/TruckController.luau client/Controllers/SkyController.luau client/Controllers/EventDecorController.luau client/Controllers/EventDecor"
(cd "$SRC" && find $FILES -name '*.luau' | sort) | awk -v root="$SRC" '{ f = $0; p = root "/" f; rs = RS; RS = "^$"; c = ""; getline c < p; close(p); RS = rs; gsub(/\r/, "", c); printf "SOURCES[\"%s\"] = [==========[\n%s\n]==========]\n", f, c }' > "$TMP/sources"
assemble() {
	{
		printf -- '--!nocheck\nSCENARIO = "%s"\n' "$1"
		if [ "${VERBOSE:-}" = "1" ]; then echo "VERBOSE = true"; fi
		cat "$BASE202/stubs.luau" "$BASE202/../stub-anticheat.luau" "$TMP/sources"
		tr -d '\r' < "$H/zones-pre.luau"
		cat "$N/a134-banc/levier-force.luau" "$N/a134-banc/coups-en-rafale.luau" "$N/a202-banc/pre.luau" "$BASE202/setup.luau"
		cat "$N/a114-banc/autres-bancs/a103-banc/head.luau" "$N/a202-banc/head.luau" "$N/a453-banc/harnais/head453.luau"
		tr -d '\r' < "$D/client.luau"
		echo "function fauxModeles(PLACE)"
		tr -d '\r' < "$D/tests.luau" | sed -n '/^	local assets = ReplicatedStorage/,/^end$/p'
		tr -d '\r' < "$H/zones-tests.luau"
	} > "$2"
	sed -E -i -f "$N/f56-banc/patches/a202.sed" "$2"
}
total=0; failed=0; n=0
for name in $SCENARIOS; do # quatre à la fois
	(assemble "$name" "$TMP/$name.luau"; "$LUAU" "$(cygpath -w "$TMP/$name.luau")" > "$TMP/$name.txt" 2>&1) &
	n=$((n + 1)); [ $((n % 4)) = 0 ] && wait
done
wait
for name in $SCENARIOS; do
	out=$(cat "$TMP/$name.txt")
	line=$(printf '%s\n' "$out" | grep -oE "[0-9]+ vérification\(s\), [0-9]+ échec\(s\)$" | tail -1)
	c=$(printf '%s' "$line" | sed -E 's/^([0-9]+) vérif.*/\1/')
	f=$(printf '%s' "$line" | sed -E 's/.*, ([0-9]+) échec.*/\1/')
	if [ "${name#mut-}" != "$name" ]; then
		total=$((total + 1))
		if printf '%s\n' "$out" | grep -qE "^ *ÉCHEC "; then
			echo "  mutant $name : attrapé ($(printf '%s\n' "$out" | grep -m1 -oE "ÉCHEC.*" | cut -c1-110))"
		else
			echo "  mutant $name : ÉCHEC, pas attrapé (${line:-arrêté avant la fin})"; failed=$((failed + 1))
			[ -z "$line" ] && printf '%s\n' "$out" | tail -8
		fi
		continue
	fi
	if [ -z "$line" ]; then
		printf '%s\n' "$out" | grep -v PRINT | tail -25
		echo "  zones $name : arrêté avant la fin (erreur ci-dessus)"; failed=$((failed + 1)); total=$((total + 1))
		continue
	fi
	if [ "${VERBOSE:-}" = "1" ]; then printf '%s\n' "$out"; else printf '%s\n' "$out" | grep -E "ÉCHEC|ERREUR" | head -40 || true; [ -n "${MESURE:-}" ] && printf '%s\n' "$out" | grep MESURE; fi
	echo "  zones $name : $c vérification(s), $f échec(s)"
	total=$((total + c)); failed=$((failed + f))
done
echo "PARTIE zones $total $failed"
[ "$failed" -eq 0 ]
