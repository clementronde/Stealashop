#!/usr/bin/env bash
# Banc lot I (chantier de fidélité, 16/12) : F-030 (phase de la boucle des objets exposés, ItemLoopController) et F-037
# (Walk du robot copiée depuis Guard_Z1, BotService). Partie 1 : vrai contrôleur dans un faux Roblox minimal (tests.itemloop.luau),
# passes off, on, dev, devprod, sanscache (on, AnimTrackCache coupé). Partie 2 : vrai BotService par la chaîne du banc a96 (comme botshop-banc/run.sh, scénario
# « presence » remplacé à la volée par tests.botwalk.luau), passes off, on, onmissing, onnowalk, walkoff.
#   bash run.sh [racine du dépôt]
#   VERBOSE=1 bash run.sh            écrit aussi les lignes ok
set -u
H="$(cd "$(dirname "$0")" && pwd)"
ROOT="${1:-/c/StealAShop}"
ROOT="${ROOT%/src}"
SRC="$ROOT/src"
LUAU="$HOME/.rokit/bin/luau.exe"
A96RUN="$H/../a262-banc/autres-bancs/a96/run.sh"
[ -f "$A96RUN" ] || A96RUN="${NOTES_BANCS:-$(ls -d "${LOCALAPPDATA:-$HOME/AppData/Local}"/Claude-Data/*/side-session-notes/local_8069c51a-7fa2-4234-b865-b99cadfc62e3 | head -1)}/a262-banc/autres-bancs/a96/run.sh"
NAME="banc lot I (phase des boucles d'objets, Walk du robot)"
if ! grep -q "ItemLoopPhase = " "$SRC/shared/Config/Features.luau" 2>/dev/null; then
	echo "$NAME : arbre sans Features.ItemLoopPhase : 0 vérification(s), 1 échec(s)"
	exit 1
fi
total_c=0
total_f=0
count() { # count <passe> <sortie>
	local line c f
	line=$(printf '%s\n' "$2" | grep -E "[0-9]+ vérification\(s\), [0-9]+ échec\(s\)$" | tail -1)
	if [ -z "$line" ]; then
		printf '%s\n' "$2" | tail -25
		echo "[$1] arrêtée avant la fin (erreur ci-dessus)"
		total_f=$((total_f + 1))
		return
	fi
	if [ "${VERBOSE:-}" = "1" ]; then printf '%s\n' "$2"; else printf '%s\n' "$2" | grep -E "ÉCHEC|ERREUR" | sed "s/^/[$1] /" || true; fi
	c=$(printf '%s' "$line" | grep -oE "[0-9]+ vérification" | grep -oE "[0-9]+")
	f=$(printf '%s' "$line" | grep -oE "[0-9]+ échec" | grep -oE "[0-9]+")
	total_c=$((total_c + c))
	total_f=$((total_f + f))
}
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

# 1. ItemLoopController
CTRL="$SRC/client/Controllers/ItemLoopController.luau"
for pass in off on dev devprod sanscache; do
	OUT="$TMP/loop.$pass.luau"
	{
		[ "${VERBOSE:-}" = "1" ] && echo "VERBOSE = true" || echo "VERBOSE = false"
		echo "PASS = \"$pass\""
		printf 'SOURCE = [==========[\n'
		tr -d '\r' < "$CTRL"
		printf '\n]==========]\nTRACKCACHE = [==========[\n' # vrai Shared/Anim/TrackCache, requis par le contrôleur depuis 0ee7e8ad (18/12)
		tr -d '\r' < "$SRC/shared/Anim/TrackCache.luau"
		printf '\n]==========]\n'
		cat "$H/tests.itemloop.luau"
	} > "$OUT"
	count "boucle-$pass" "$("$LUAU" "$(cygpath -w "$OUT")" 2>&1)"
done

# 2. BotService (chaîne a96)
setv() { # setv <interrupteur> <valeur> : pose la valeur quelle que soit celle d'avant (le coupe.sh du lanceur en change)
	echo "if ! grep -q '^	$1 = \\(true\\|false\\),\$' \"\$f\"; then echo 'ERREUR : $1 introuvable : 0 vérification(s), 1 échec(s)'; exit 1; fi"
	echo "sed -i 's/^\\t$1 = \\(true\\|false\\),\$/\\t$1 = $2,/' \"\$f\""
}
for pass in off on onmissing onnowalk walkoff; do
	T="$(mktemp -d)"
	mkdir -p "$T/.rokit/bin"
	{
		echo '#!/usr/bin/env bash'
		echo 'f="$(cygpath -u "$1")"'
		echo "perl -0pi -e 's/^--!nocheck\\n-- Scénario « presence ».*\\z//ms' \"\$f\""
		echo "printf 'BOT_PASS = \"%s\"\\n' \"$pass\" >> \"\$f\""
		echo "cat \"$H/tests.botwalk.luau\" >> \"\$f\""
		setv BotShop true # le robot doit arriver (éteint en PROD : interrupteur sans rapport avec ce banc)
		setv BotWalk true
		setv BotWalkDev true
		setv BotWalkFromGuard true
		setv BotWalkFromGuardDev false
		case "$pass" in
			off)
				setv BotWalkFromGuard false
				;;
			walkoff)
				setv BotWalk false
				setv BotWalkDev false
				;;
		esac
		echo "exec \"$LUAU\" \"\$@\""
	} > "$T/.rokit/bin/luau.exe"
	chmod +x "$T/.rokit/bin/luau.exe"
	out=$(HOME="$T" bash "$A96RUN" "$ROOT" presence 2>&1)
	rm -rf "$T"
	count "robot-$pass" "$out"
done
echo "$NAME : $total_c vérification(s), $total_f échec(s)"
exit $((total_f > 0))
