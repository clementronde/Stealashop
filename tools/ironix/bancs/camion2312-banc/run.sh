#!/usr/bin/env bash
# Banc camion2312 (L-1029, Clément et Cantin 23/12 ; Features.TruckCutscene et TruckGuide) : la mise en scène A à l'arrivée du
# camion, puis le repère. Vrais TruckEventService, Truck/SceneSafe, TruckController, TruckSceneController, Controllers/Truck,
# UI/HudMask, Net, Contract et Config, sur le faux Roblox d'a27 (stubs.luau, setup.luau). La caméra est aussi comparée au code
# de Clément lui-même (cameraAt, lu dans tools/clement/video/camion_scene_A_LAB.luau). Attentes : tests.<scénario>.luau.
#   regles   caméra (note et code du LAB), contrat, interrupteurs du fichier, protection lue par BatService et GuardService
#   scene    déroulé, chaque refus, chaque arrêt, passer, rue pas chargée, protection, attributs, repère
#   long     map longue : l'impact suit la Config ; nuit = la vraie règle de départ
#   nu       UI_TruckGuide absent ; premier : réglage OnlyFirst
#   guide    le repère sans la scène ; seule : la scène sans le repère ; coupe : les deux coupés
# Ne démontre pas : le rendu, la vraie caméra, les vraies particules, le chargement réel d'une rue sur téléphone.
#   bash run.sh [racine du dépôt] [scénarios…]      VERBOSE=1 : sortie complète ; mutants : mutants.sh
set -u
H="$(cd "$(dirname "$0")" && pwd)"
ROOT="${1:-$(cd "$H/../../../.." && pwd)}"
shift || true
ROOT="${ROOT%/src}"
SRC="$ROOT/src"
LUAU="${LUAU:-$HOME/.rokit/bin/luau.exe}"
NAME="banc camion2312"
if [ ! -f "$SRC/client/Controllers/TruckSceneController.luau" ]; then
	echo "$NAME : SAUTÉ (arbre d'avant L-1029), 0 vérification(s), 0 échec(s)"
	exit 0
fi
LAB="$ROOT/tools/clement/video/camion_scene_A_LAB.luau"
[ -f "$LAB" ] || LAB="$H/../../../clement/video/camion_scene_A_LAB.luau"
SCENARIOS="${*:-regles scene long nu guide seule premier coupe}"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
SV=server/Services CL=client/Controllers
(cd "$SRC" && find shared $SV/WindowService.luau $SV/CarryService.luau $SV/TruckEventService.luau $SV/UnboxService.luau $SV/ContractChecker.luau $SV/Truck \
	$SV/BatService.luau $SV/GuardService.luau $CL/HitController.luau $CL/TruckController.luau $CL/TruckSceneController.luau $CL/Truck $CL/UI/HudMask.luau -name '*.luau' | sort) |
	awk -v root="$SRC" '{ f = $0; p = root "/" f; rs = RS; RS = "^$"; c = ""; getline c < p; close(p); RS = rs; gsub(/\r/, "", c); printf "SOURCES[\"%s\"] = [==========[\n%s\n]==========]\n", f, c }' > "$TMP/sources.luau"
{ printf 'LAB_SOURCE = [==========[\n'; tr -d '\r' < "$LAB"; printf '\n]==========]\n'; } > "$TMP/lab.luau"
checks=0 fails=0
for name in $SCENARIOS; do
	[ "${VITE:-}" = "1" ] && [ $fails -gt 0 ] && break # mutants : le premier rouge suffit
	OUT="$TMP/run.$name.luau"
	{
		[ "${VERBOSE:-}" = "1" ] && echo "VERBOSE = true"
		tr -d '\r' < "$H/stubs.luau"
		tr -d '\r' < "$H/stub-anticheat.luau"
		cat "$TMP/sources.luau" "$TMP/lab.luau"
		case $name in
			long) echo "LONG = true" ;;
			premier) echo "FIRST = true" ;;
			nu) echo "SCREEN = false" ;;
			guide) echo "CUTSCENE = false" ;;
			seule) echo "GUIDE = false" ;;
			coupe) echo "CUTSCENE = false GUIDE = false" ;;
		esac
		tr -d '\r' < "$H/monde.luau"
		tr -d '\r' < "$H/setup.luau"
		tr -d '\r' < "$H/rue.luau"
		tr -d '\r' < "$H/tests.$name.luau"
		echo "summary(\"scénario $name\")"
	} > "$OUT"
	out=$("$LUAU" "$(cygpath -w "$OUT")" 2>&1)
	line=$(printf '%s\n' "$out" | grep -E "^scénario $name : [0-9]+ vérification\(s\), [0-9]+ échec\(s\)$" | tail -1)
	if [ -z "$line" ]; then
		printf '%s\n' "$out" | grep -vE "^    \[|^  ok " | tail -25
		echo "scénario $name : arrêté avant la fin (erreur ci-dessus)"
		fails=$((fails + 1))
		continue
	fi
	if [ "${VERBOSE:-}" = "1" ]; then printf '%s\n' "$out"; else printf '%s\n' "$out" | grep -E "ÉCHEC|ERREUR" || true; fi
	c=$(printf '%s' "$line" | sed -E 's/.* : ([0-9]+) vérif.*/\1/') f=$(printf '%s' "$line" | sed -E 's/.*, ([0-9]+) échec.*/\1/')
	echo "  $name : $c contrôles, $f raté(s)"
	checks=$((checks + c)) fails=$((fails + f))
done
echo "$NAME : $checks vérification(s), $fails échec(s)"
exit $((fails > 0))
