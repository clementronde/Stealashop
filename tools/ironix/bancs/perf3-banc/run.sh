#!/usr/bin/env bash
# Banc perf3 (Cantin 18/12, perf phase 3) :
#   portage  vrai CarryService sur le faux Roblox d'a202 (comme carrynotlost prise) : Features.CarryVisualOutside, visuel
#            porté hors du personnage (Workspace/CarryVisuals/<UserId>), soudé à la tête, boîte du perso inchangée,
#            nettoyage au dépôt, à la chute, à la mort et au départ ;
#   pluie    Features.ItemRainClientFall : ItemRainService.fall passe par ClientMotion.Start (QuadIn, de FallHeight au-dessus
#            au point d'arrivée, en FallTime s), seulement quand l'interrupteur est allumé ; la courbe QuadIn est celle de
#            l'ancienne boucle (hauteur × (1 − alpha²)), égalité écrite en tête de partPluie ; contrôle de forme sur la source (ItemRainService
#            ne tourne pas dans ce faux Roblox).
# Passes : on (les 4 interrupteurs à true dans une copie de src), off (à false : comme avant), mutant (on, mais la
# condition de CarryService et celle d'ItemRainService neutralisées dans la copie : le banc doit rougir).
# Entrée du lanceur :  "perf3:$REPO/tools/ironix/bancs/perf3-banc/run.sh:$REPO"
#   bash run.sh [racine du dépôt]   P3_PASSES="on off mutant" ; VERBOSE=1 : sortie complète
set -u
H="$(cd "$(dirname "$0")" && pwd)"
if [ -z "${NOTES:-}" ]; then
	BASE="${LOCALAPPDATA:-$HOME/AppData/Local}"
	command -v cygpath >/dev/null 2>&1 && BASE="$(cygpath -u "$BASE")"
	NOTES="$BASE/Claude-Data/claude_pzs8sxrjxfjjc/side-session-notes/local_8069c51a-7fa2-4234-b865-b99cadfc62e3"
	for d in "$BASE"/Claude-Data/*/side-session-notes/local_8069c51a-7fa2-4234-b865-b99cadfc62e3; do
		[ -d "$d" ] && { NOTES="$d"; break; }
	done
fi
N="$NOTES"
ROOT="${1:-/c/StealAShop}"
ROOT="${ROOT%/src}"
SRC="$ROOT/src"
LUAU="$HOME/.rokit/bin/luau.exe"
LABEL="banc perf3 (objet porté hors du personnage, chute de la pluie chez les clients)"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
total=0
failed=0
LAST_FAILS=0

check() { # check <condition 0/1> <texte>
	total=$((total + 1))
	if [ "$1" != "0" ]; then echo "  ÉCHEC $2"; failed=$((failed + 1)); LAST_FAILS=$((LAST_FAILS + 1)); fi
}
run() { # run <étiquette> <fichier assemblé>
	local label="$1" file="$2" out line c f
	out=$("$LUAU" "$(cygpath -w "$file")" 2>&1)
	line=$(printf '%s\n' "$out" | grep -oE "[0-9]+ vérification\(s\), [0-9]+ échec\(s\)$" | tail -1)
	if [ -z "$line" ]; then
		printf '%s\n' "$out" | tail -25 | sed "s/^/[$label] /"
		echo "  $label : arrêté avant la fin (erreur ci-dessus)"
		failed=$((failed + 1)); LAST_FAILS=$((LAST_FAILS + 1))
		return
	fi
	if [ "${VERBOSE:-}" = "1" ]; then printf '%s\n' "$out"; else printf '%s\n' "$out" | grep -E "ÉCHEC|ERREUR" | sed "s/^/[$label] /" | head -40 || true; fi
	c=$(printf '%s' "$line" | sed -E 's/^([0-9]+) vérif.*/\1/')
	f=$(printf '%s' "$line" | sed -E 's/.*, ([0-9]+) échec.*/\1/')
	echo "  $label : $c vérification(s), $f échec(s)"
	total=$((total + c))
	failed=$((failed + f)); LAST_FAILS=$((LAST_FAILS + f))
}
sources() {
	(cd "$1" && find $2 -name '*.luau' 2>/dev/null | sort) | awk -v root="$1" '{ f = $0; p = root "/" f; rs = RS; RS = "^$"; c = ""; getline c < p; close(p); RS = rs; gsub(/\r/, "", c); printf "SOURCES[\"%s\"] = [==========[\n%s\n]==========]\n", f, c }'
}

A202="$N/a202-banc"
BASE202="$N/a66-banc/autres-bancs/a30-banc"
HEAD202="$N/a114-banc/autres-bancs/a103-banc/head.luau"
A134="$N/a134-banc"
FILES="shared server/Services/BatService.luau server/Services/CarryService.luau server/Services/GuardService.luau server/Services/StoreHeistService.luau server/Services/WindowService.luau server/Services/ToolService.luau server/Services/StatsService.luau server/Services/TruckEventService.luau client/Controllers/BatController.luau client/Controllers/HitController.luau client/Controllers/TruckController.luau"
partPortage() { # partPortage <passe> <copie de src>
	local OUT="$TMP/portage.$1.luau"
	{
		if [ "${VERBOSE:-}" = "1" ]; then echo "VERBOSE = true"; fi
		echo "P3_PASS = \"$1\""
		cat "$BASE202/stubs.luau"
		cat "$BASE202/../stub-anticheat.luau"
		sources "$2" "$FILES"
		cat "$A134/levier-force.luau"
		cat "$A134/coups-en-rafale.luau"
		cat "$A202/pre.luau"
		cat "$BASE202/setup.luau"
		cat "$HEAD202"
		cat "$A202/head.luau"
		tr -d '\r' < "$H/tests.portage.luau"
	} > "$OUT"
	sed -E -i -f "$N/f56-banc/patches/a202.sed" "$OUT"
	run "portage $1" "$OUT"
}
partPluie() { # partPluie <passe> <copie de src>
	local F="$2/server/Services/ItemRainService.luau" M="$2/shared/ClientMotion.luau" body
	body="$(tr -d '\r' < "$F" | awk '/^local function fall\(/,/^end$/')"
	local before=$failed
	printf '%s\n' "$body" | grep -qF 'if LiveFeatures.On("ItemRainClientFall") then'; check $? "pluie $1 : fall lit ItemRainClientFall"
	printf '%s\n' "$body" | grep -qF 'ClientMotion.Start(model, landed + Vector3.new(0, height, 0), landed, duration, "QuadIn")'; check $? "pluie $1 : ClientMotion.Start de FallHeight au-dessus au sol, FallTime s, QuadIn"
	printf '%s\n' "$body" | grep -qF 'model:PivotTo(landed + Vector3.new(0, height * (1 - alpha * alpha), 0))'; check $? "pluie $1 : ancienne chute gardée (coupé = comme avant)"
	tr -d '\r' < "$M" | grep -qE 'if ease == "QuadIn" then' ; check $? "pluie $1 : ClientMotion connaît QuadIn"
	# Courbe : Quad In de Roblox = alpha² ; ancienne hauteur h × (1 − alpha²) = From:Lerp(To, alpha²) avec From = To + h.
	tr -d '\r' < "$2/shared/Config/Features.luau" | grep -qE "^	ItemRainClientFall(Dev)? = $([ "$1" = off ] && echo false || echo true),"; check $? "pluie $1 : interrupteur à la valeur de la passe"
	echo "  pluie $1 : $((failed - before)) échec(s)"
}

for PASS in ${P3_PASSES:-on off mutant}; do
	COPY="$TMP/src-$PASS"
	rm -rf "$COPY"
	cp -r "$SRC" "$COPY"
	F="$COPY/shared/Config/Features.luau"
	VALUE=$([ "$PASS" = "off" ] && echo false || echo true)
	perl -pi -e "s/^(\\t)(CarryVisualOutside|CarryVisualOutsideDev|ItemRainClientFall|ItemRainClientFallDev) = (true|false),/\${1}\${2} = $VALUE,/" "$F"
	if [ "$PASS" = "mutant" ]; then
		perl -pi -e 's/^\tif visualOutside\(\) then(\r?)$/\tif false then$1/' "$COPY/server/Services/CarryService.luau"
		perl -pi -e 's/^\tif LiveFeatures\.On\("ItemRainClientFall"\) then(\r?)$/\tif false then$1/' "$COPY/server/Services/ItemRainService.luau"
		f0=$failed; t0=$total; LAST_FAILS=0
		partPortage "on" "$COPY" >/dev/null 2>&1
		partPluie "on" "$COPY" >/dev/null 2>&1
		got=$LAST_FAILS
		failed=$f0; total=$t0
		[ "$got" -gt 0 ]; check $? "mutant : le banc rougit ($got échec(s) attendus > 0)"
		echo "  mutant : $got échec(s) sur la copie mutée (attendu > 0)"
		continue
	fi
	partPortage "$PASS" "$COPY"
	partPluie "$PASS" "$COPY"
done

echo "$LABEL : $total vérification(s), $failed échec(s)"
exit $((failed > 0))
