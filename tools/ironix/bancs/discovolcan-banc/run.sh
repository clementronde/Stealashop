#!/usr/bin/env bash
# Banc discovolcan (L-1023, Clément 24/12 ; Features.EventDiscoReflections, EventDiscoReflectionsPhone, EventVolcano, EventMeteorDrops) :
# décor de DISCO et de METEOR SHOWER. Vrais EventActionsService, ItemRainService, StoreHeistService, WindowService, Shared/EventDecor,
# SkyController, EventThemeController sur le faux Roblox d'a202 ; faux modèles aux noms et attributs de la note de Clément.
#   on  modèles là, interrupteurs allumés ;  absent  interrupteurs allumés, modèles absents ;  off  modèles là, interrupteurs coupés ;
#   mut-<nom>    « on » avec une ligne du vrai code cassée : au moins un échec attendu.
# Entrée du lanceur :  "discovolcan:$REPO/tools/ironix/bancs/discovolcan-banc/run.sh:$REPO"
#   bash run.sh [racine du dépôt] [scénarios…]      VERBOSE=1 : sortie complète
set -u
H="$(cd "$(dirname "$0")" && pwd)"
if [ -z "${NOTES:-}" ]; then
	BASE="${LOCALAPPDATA:-$HOME/AppData/Local}"
	command -v cygpath >/dev/null 2>&1 && BASE="$(cygpath -u "$BASE")"
	for d in "$BASE"/Claude-Data/*/side-session-notes/local_8069c51a-7fa2-4234-b865-b99cadfc62e3; do
		[ -d "$d" ] && { NOTES="$d"; break; }
	done
fi
N="$NOTES"
ROOT="${1:-/c/StealAShop}"
ROOT="${ROOT%/src}"
shift || true
SRC="$ROOT/src"
LUAU="$HOME/.rokit/bin/luau.exe"
LABEL="banc discovolcan (décor de DISCO et de METEOR SHOWER)"
SCENARIOS="${*:-on absent off mut-ouverture mut-vitesse mut-traj mut-vol mut-rue mut-joueur mut-nuit mut-remise mut-teinte mut-coupe mut-absent mut-piege mut-menage mut-ciel mut-boucle mut-manque mut-vfx mut-telephone}"
if [ ! -f "$SRC/server/Services/EventActionsService.luau" ]; then
	echo "$LABEL : SAUTÉ, pas d'EventActionsService : 0 vérification(s), 0 échec(s)"
	exit 0
fi
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
BASE202="$N/a66-banc/autres-bancs/a30-banc"
FILES="shared server/Services/BatService.luau server/Services/CarryService.luau server/Services/GuardService.luau server/Services/StoreHeistService.luau server/Services/WindowService.luau server/Services/ToolService.luau server/Services/StatsService.luau server/Services/TruckEventService.luau server/Services/Heist server/Services/ItemRainService.luau server/Services/EventActionsService.luau client/Controllers/BatController.luau client/Controllers/HitController.luau client/Controllers/TruckController.luau client/Controllers/SkyController.luau client/Controllers/EventThemeController.luau client/Controllers/EventDecorController.luau client/Controllers/EventDecor"
assemble() { # assemble <scénario> <sortie>
	{
		printf -- '--!nocheck\nSCENARIO = "%s"\n' "$1"
		if [ "${VERBOSE:-}" = "1" ]; then echo "VERBOSE = true"; fi
		cat "$BASE202/stubs.luau" "$BASE202/../stub-anticheat.luau"
		(cd "$SRC" && find $FILES -name '*.luau' | sort) | awk -v root="$SRC" '{ f = $0; p = root "/" f; rs = RS; RS = "^$"; c = ""; getline c < p; close(p); RS = rs; gsub(/\r/, "", c); printf "SOURCES[\"%s\"] = [==========[\n%s\n]==========]\n", f, c }'
		tr -d '\r' < "$H/pre.luau"
		cat "$N/a134-banc/levier-force.luau" "$N/a134-banc/coups-en-rafale.luau" "$N/a202-banc/pre.luau" "$BASE202/setup.luau"
		cat "$N/a114-banc/autres-bancs/a103-banc/head.luau" "$N/a202-banc/head.luau" "$N/a453-banc/harnais/head453.luau"
		tr -d '\r' < "$H/client.luau"
		tr -d '\r' < "$H/tests.luau"
	} > "$2"
	sed -E -i -f "$N/f56-banc/patches/a202.sed" "$2"
}
total=0
failed=0
for name in $SCENARIOS; do
	assemble "$name" "$TMP/$name.luau"
	out=$("$LUAU" "$(cygpath -w "$TMP/$name.luau")" 2>&1)
	line=$(printf '%s\n' "$out" | grep -oE "[0-9]+ vérification\(s\), [0-9]+ échec\(s\)$" | tail -1)
	c=$(printf '%s' "$line" | sed -E 's/^([0-9]+) vérif.*/\1/')
	f=$(printf '%s' "$line" | sed -E 's/.*, ([0-9]+) échec.*/\1/')
	if [ "${name#mut-}" != "$name" ]; then
		total=$((total + 1))
		if printf '%s\n' "$out" | grep -qE "^ *ÉCHEC "; then # une assertion rougit, même si la suite s'arrête après
			echo "  mutant $name : attrapé ($(printf '%s\n' "$out" | grep -m1 -oE "ÉCHEC.*" | cut -c1-110))"
		else
			echo "  mutant $name : ÉCHEC, pas attrapé (${line:-arrêté avant la fin})"
			failed=$((failed + 1))
			[ -z "$line" ] && printf '%s\n' "$out" | tail -8
		fi
		continue
	fi
	if [ -z "$line" ]; then
		printf '%s\n' "$out" | grep -v PRINT | tail -25
		echo "  $name : arrêté avant la fin (erreur ci-dessus)"
		failed=$((failed + 1))
		continue
	fi
	if [ "${VERBOSE:-}" = "1" ]; then printf '%s\n' "$out"; else printf '%s\n' "$out" | grep -E "ÉCHEC|ERREUR|MESURE" | head -40 || true; fi
	echo "  $name : $c vérification(s), $f échec(s)"
	total=$((total + c))
	failed=$((failed + f))
done
echo "$LABEL : $total vérification(s), $failed échec(s)"
exit $((failed > 0))
