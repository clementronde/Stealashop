#!/usr/bin/env bash
# Point 15 de L-1050 (appelé par run.sh) : vrais MusicController et EventThemeController sur le faux Roblox d'a42 (comme fidelitechase).
#   on  Features.EventDisplay ;  off  coupé : comme avant ;  mut-<nom>  une ligne du vrai code cassée.
#   bash musique.sh <src> <notes> [scénarios…]     VERBOSE=1 : lignes ok
set -u
H="$(cd "$(dirname "$0")" && pwd)"
SRC="$1"; N="$2"; shift 2
A="$N/a71-banc/autres-bancs/a42-banc"
LUAU="$HOME/.rokit/bin/luau.exe"
TMP="$(mktemp -d)"; trap 'rm -rf "${TMP:?}"' EXIT
FILES="shared client/Controllers/UI client/Controllers/ChaseController.luau client/Controllers/MusicController.luau client/Controllers/EventThemeController.luau client/Controllers/HeistController.luau client/Controllers/TheftAlertController.luau client/Controllers/NotifyController.luau client/Controllers/ZoneGateController.luau client/Controllers/StoreInfoController.luau client/Controllers/TruckController.luau server/Services/WindowService.luau server/Services/CarryService.luau server/Services/TruckEventService.luau server/Services/PvPService.luau server/Services/ContractChecker.luau"
(cd "$SRC" && find $FILES -name '*.luau' 2>/dev/null | sort) | awk -v root="$SRC" '{ f = $0; p = root "/" f; rs = RS; RS = "^$"; c = ""; getline c < p; close(p); RS = rs; gsub(/\r/, "", c); printf "SOURCES[\"%s\"] = [==========[\n%s\n]==========]\n", f, c }' > "$TMP/sources"
total=0; failed=0
for name in ${*:-on off mut-rang mut-doublon mut-retour mut-attente}; do
	{ cat "$A/stubs.luau" "$TMP/sources"; echo "SCENARIO = \"$name\""; tr -d '\r' < "$H/musique-pre.luau"; cat "$A/setup.luau"; tr -d '\r' < "$H/musique-tests.luau"; } > "$TMP/$name.luau"
	out=$("$LUAU" "$(cygpath -w "$TMP/$name.luau")" 2>&1)
	line=$(printf '%s\n' "$out" | grep -oE "[0-9]+ vérification\(s\), [0-9]+ échec\(s\)$" | tail -1)
	if [ "${name#mut-}" != "$name" ]; then
		total=$((total + 1))
		if printf '%s\n' "$out" | grep -q "ÉCHEC"; then echo "  mutant $name : attrapé ($(printf '%s\n' "$out" | grep -m1 -oE "ÉCHEC.*" | cut -c1-110))"
		else echo "  mutant $name : ÉCHEC, pas attrapé (${line:-arrêté avant la fin})"; failed=$((failed + 1)); fi
		continue
	fi
	if [ -z "$line" ]; then printf '%s\n' "$out" | tail -20; echo "  musique $name : arrêté avant la fin"; total=$((total + 1)); failed=$((failed + 1)); continue; fi
	if [ "${VERBOSE:-}" = 1 ]; then printf '%s\n' "$out"; else printf '%s\n' "$out" | grep -E "ÉCHEC|ERREUR"; fi
	c=${line%% *}; f=$(printf '%s' "$line" | sed -E 's/.*, ([0-9]+) échec.*/\1/')
	echo "  musique $name : $c vérification(s), $f échec(s)"
	total=$((total + c)); failed=$((failed + f))
done
echo "PARTIE musique $total $failed"
[ "$failed" -eq 0 ]
