#!/usr/bin/env bash
# Banc fourgon2612 (L-1029, Clément 26/12 : « oui montre aussi » ; Features.VanCutscene / …Dev) : la caméra montre le départ du fourgon
# blindé et le suit. Vrais ArmoredVanService, ClientMotionController, WindowService, TruckEventService, FortuneTowerService,
# Truck/SceneSafe, TruckSceneController, Controllers/Truck, UI/HudMask, Net et Config, sur le faux Roblox et la rue du banc camion2312,
# avec le coffre du banc vault2512 (lus à côté, pas modifiés).
#   scene     annonce, départ, caméra qui suit, textes, refus, arrêts, passer, protection, camion et coffre
#   horaire   le fourgon qui part tout seul : annoncé à son heure, parti une seconde après ; nuit pendant l'annonce ; coupé : à son heure
#   coupe     interrupteur coupé : parti d'un coup, comme avant
# Ne démontre pas : le rendu, l'icône et les textes à l'écran, le chargement réel de la rue.
#   bash run.sh [racine du dépôt] [scénarios…]      VERBOSE=1 : sortie complète ; mutants : mutants.sh
set -u
H="$(cd "$(dirname "$0")" && pwd)"
ROOT="${1:-$(cd "$H/../../../.." && pwd)}"
shift || true
ROOT="${ROOT%/src}"
SRC="$ROOT/src"
LUAU="${LUAU:-$HOME/.rokit/bin/luau.exe}"
NAME="banc fourgon2612"
if ! grep -q "VanCutscene" "$SRC/shared/Config/Features.luau"; then
	echo "$NAME : SAUTÉ (arbre d'avant la scène du fourgon), 0 vérification(s), 0 échec(s)"
	exit 0
fi
C="$H/../camion2312-banc" F="$H/../vault2512-banc"
SCENARIOS="${*:-scene horaire coupe}"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
SV=server/Services CL=client/Controllers
(cd "$SRC" && find shared $SV/{WindowService,CarryService,TruckEventService,UnboxService,ContractChecker,BatService,GuardService,FortuneTowerService,EventTopService,ArmoredVanService}.luau $SV/Truck \
	$CL/{HitController,TruckController,TruckSceneController,FortuneTowerController,ClientMotionController}.luau $CL/Truck $CL/UI/HudMask.luau -name '*.luau' | sort) |
	awk -v root="$SRC" '{ f = $0; p = root "/" f; rs = RS; RS = "^$"; c = ""; getline c < p; close(p); RS = rs; gsub(/\r/, "", c); printf "SOURCES[\"%s\"] = [==========[\n%s\n]==========]\n", f, c }' > "$TMP/sources.luau"
checks=0 fails=0
play() { # <nom> <réglages> <tests>
	local out line c f
	{
		[ "${VERBOSE:-}" = "1" ] && echo "VERBOSE = true"
		[ "${VITE:-}" = "1" ] && echo "VITE = true"
		tr -d '\r' < "$C/stubs.luau"
		tr -d '\r' < "$C/stub-anticheat.luau"
		cat "$TMP/sources.luau"
		echo "$2"
		tr -d '\r' < "$C/monde.luau"
		tr -d '\r' < "$F/avant.luau"
		tr -d '\r' < "$C/setup.luau"
		tr -d '\r' < "$F/coffre.luau"
		tr -d '\r' < "$H/fourgon.luau"
		tr -d '\r' < "$C/rue.luau"
		tr -d '\r' < "$F/outils.luau"
		tr -d '\r' < "$H/outils.luau"
		echo "do"
		tr -d '\r' < "$H/tests.$3.luau"
		echo "end"
		echo "summary(\"scénario $1\")"
	} > "$TMP/run.luau"
	out=$("$LUAU" "$(cygpath -w "$TMP/run.luau")" 2>&1)
	line=$(printf '%s\n' "$out" | grep -E "^scénario $1 : [0-9]+ vérification\(s\), [0-9]+ échec\(s\)$" | tail -1)
	if [ -z "$line" ]; then
		printf '%s\n' "$out" | grep -vE "^    \[|^  ok " | tail -25
		echo "scénario $1 : arrêté avant la fin (erreur ci-dessus)"
		fails=$((fails + 1))
		return
	fi
	if [ "${VERBOSE:-}" = "1" ]; then printf '%s\n' "$out"; else printf '%s\n' "$out" | grep -E "ÉCHEC|ERREUR" || true; fi
	c=$(printf '%s' "$line" | sed -E 's/.* : ([0-9]+) vérif.*/\1/') f=$(printf '%s' "$line" | sed -E 's/.*, ([0-9]+) échec.*/\1/')
	echo "  $1 : $c contrôles, $f raté(s)"
	checks=$((checks + c)) fails=$((fails + f))
}
for name in $SCENARIOS; do
	[ "${VITE:-}" = "1" ] && [ $fails -gt 0 ] && break # mutants : le premier rouge suffit
	case $name in
		horaire) play horaire "" horaire; play horaire "VAN = false" horaire ;;
		coupe) play coupe "VAN = false" coupe ;;
		*) play "$name" "" "$name" ;;
	esac
done
echo "$NAME : $checks vérification(s), $fails échec(s)"
exit $((fails > 0))
