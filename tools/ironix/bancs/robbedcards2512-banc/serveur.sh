#!/usr/bin/env bash
# Partie « serveur » du banc robbedcards2512 : vrais PvPService, WantedService, BatService, CarryService… et vrais contrôleurs, sur le
# faux Roblox d'a32, comme braquee2512 (interrupteurs d'avant la sortie remis par sortie-lot1-banc/coupe.sh, puis ceux du scénario).
#   bash serveur.sh <racine d'un dépôt> <fichier de sortie>     VERBOSE=1
if [ -z "${SORTIE_LOT1_COUPE:-}" ]; then L1="$(cd "$(dirname "$0")" && pwd)"; while [ ! -f "$L1/sortie-lot1-banc/coupe.sh" ] && [ "$L1" != "/" ]; do L1="$(dirname "$L1")"; done; [ -f "$L1/sortie-lot1-banc/coupe.sh" ] || L1="$NOTES"; exec bash "$L1/sortie-lot1-banc/coupe.sh" "$0" "$@"; fi
set -u
ME="$(cd "$(dirname "$0")" && pwd)"; S="${1%/src}/src"; OUT="$2"
O="$NOTES/a37-banc/autres-bancs/a32-banc"; C=client/Controllers
{
	echo 'SCENARIO = "serveur"'; [ "${VERBOSE:-}" = 1 ] && echo "VERBOSE = true"
	cat "$O/stubs.luau" "$O/ext29.luau" "$O/ext32.luau" "$O/../stub-anticheat.luau"
	awk '/^do/ { on = 1 } on { print } /^end/ { if (on) exit }' "$ME/pre.luau" | tr -d '\r'
	(cd "$S" && find shared $C/UI server/Services/PvP server/Services/{TheftAlert,Wanted,PvP,Bat,Stats,Display,Plot,Window,Carry,Tool}Service.luau $C/{TheftAlert,Wanted,LockTrap,Bat,ShelfBox}Controller.luau -name '*.luau' 2>/dev/null | sort) | awk -v root="$S" '{ f = $0; p = root "/" f; rs = RS; RS = "^$"; c = ""; getline c < p; close(p); RS = rs; gsub(/\r/, "", c); printf "SOURCES[\"%s\"] = [==========[\n%s\n]==========]\n", f, c }'
	cat "$O/setup.luau"; tr -d '\r' < "$ME/serveur.luau"
} > "$OUT.luau"
timeout 300 "$HOME/.rokit/bin/luau.exe" "$(cygpath -w "$OUT.luau")" > "$OUT.txt" 2>&1
