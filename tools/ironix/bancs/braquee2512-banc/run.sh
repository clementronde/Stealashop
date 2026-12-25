#!/usr/bin/env bash
# Banc braquee2512 (L-1050 points 1, 3, 4 et 5 ; Clément et Cantin 25/12) : boutique braquée.
#   affichage(fondu, coupe)     points 1 et 5 (Features.RobbedOneDisplay) : vrais TheftAlertController, WantedController et
#                               LockTrapController, vrais services, faux Roblox d'a32
#   porte, portecoupe           point 4 (RepairWhenEmpty), serveur : vrais WindowService et PvPService
#   vitre, vitrecoupe           point 4, client : vrai WindowRepairController (monde du banc l953casse, comme ouvriers2212)
#   homerun                     point 3 (HomeRunLastThief) : les scénarios « reel… » du banc scenes2412, et ses mutants
#   m-<nom>                     une ligne du vrai code cassée, sur une copie : au moins un contrôle rouge
#   bash run.sh [racine du dépôt] [scénarios…]      VERBOSE=1 : lignes ok
# Vieux harnais : interrupteurs d'avant la sortie remis par sortie-lot1-banc/coupe.sh, puis ceux du scénario par le banc.
if [ -z "${SORTIE_LOT1_COUPE:-}" ]; then L1="$(cd "$(dirname "$0")" && pwd)"; while [ ! -f "$L1/sortie-lot1-banc/coupe.sh" ] && [ "$L1" != "/" ]; do L1="$(dirname "$L1")"; done; [ -f "$L1/sortie-lot1-banc/coupe.sh" ] || L1="${NOTES_BANCS:-/c/Users/ironi/AppData/Local/Claude-Data/claude_pzs8sxrjxfjjc/side-session-notes/local_8069c51a-7fa2-4234-b865-b99cadfc62e3}"; export BRAQUEE_VRAI="${1:-$(git rev-parse --show-toplevel)}"; exec bash "$L1/sortie-lot1-banc/coupe.sh" "$0" "$@"; fi
set -u
H="$(cd "$(dirname "$0")" && pwd)"
ROOT="${1:-$(git rev-parse --show-toplevel)}"; ROOT="${ROOT%/src}"; shift || true
NOTES="${NOTES_BANCS:-/c/Users/ironi/AppData/Local/Claude-Data/claude_pzs8sxrjxfjjc/side-session-notes/local_8069c51a-7fa2-4234-b865-b99cadfc62e3}"
O="$NOTES/a37-banc/autres-bancs/a32-banc"
LUAU="$HOME/.rokit/bin/luau.exe"
TMP="$(mktemp -d)"; trap 'rm -rf "${TMP:?}"' EXIT
total_checks=0; total_fails=0
sources() { # <src> <fichiers…>
	local s="$1"; shift
	(cd "$s" && find "$@" -name '*.luau' 2>/dev/null | grep -v SurfacesZ4 | sort) | awk -v root="$s" '{ f = $0; p = root "/" f; rs = RS; RS = "^$"; c = ""; getline c < p; close(p); RS = rs; gsub(/\r/, "", c); printf "SOURCES[\"%s\"] = [==========[\n%s\n]==========]\n", f, c }'
}
shopbench() { # <src> <scénario> <tests>
	[ "${VERBOSE:-}" = 1 ] && echo "VERBOSE = true"
	echo "SCENARIO = \"$2\""
	cat "$O/stubs.luau" "$O/ext29.luau" "$O/ext32.luau" "$O/../stub-anticheat.luau"
	sources "$1" shared client/Controllers/UI server/Services/{TheftAlert,Wanted,PvP,Bat,Stats,Display,Plot,Window,Carry,Tool}Service.luau server/Services/PvP client/Controllers/{TheftAlert,Wanted,LockTrap,Bat,ShelfBox}Controller.luau
	cat "$O/setup.luau"; tr -d '\r' < "$H/$3"
}
clientbench() { # <src> <scénario>
	local on=true; [ "$2" = vitrecoupe ] && on=false
	printf -- '--!nocheck\nSMASH_PASS = "%s"\nVERBOSE = %s\n' "$2" "$([ "${VERBOSE:-}" = 1 ] && echo true || echo false)"
	tr -d '\r' < "$NOTES/a150-banc/autres-bancs/a53-banc/stubs.luau"
	sources "$1" shared client/Controllers/StoreSmash client/Controllers/ShelfOpen/V29 client/Controllers/StoreSmashController.luau client/Controllers/WindowRepairController.luau server/Services/StoreSmashService.luau
	echo "do local k = 'shared/Config/Features.luau' for n, v in { WindowRepairWorkers = true, WindowRepairWorkersDev = true, NpcCatchWorkers = true, RepairWhenEmpty = $on, RepairWhenEmptyDev = $on } do local s, c = string.gsub(SOURCES[k], '\\n\\t' .. n .. ' = %a+,', '\\n\\t' .. n .. ' = ' .. tostring(v) .. ',') assert(c == 1, n) SOURCES[k] = s end end"
	tr -d '\r' < "$H/../l953casse-banc/tests.luau" | awk '/^-+ Volume : courbe et/ { exit } { print }'
	tr -d '\r' < "$H/vitre.luau"
}
play() { # <src> <scénario> : pose c, f, stopped et out
	case "$2" in
	affichage*) shopbench "$1" "$2" affichage.luau > "$TMP/run.luau" ;;
	porte*) shopbench "$1" "$2" porte.luau > "$TMP/run.luau" ;;
	vitre*) clientbench "$1" "$2" > "$TMP/run.luau" ;;
	*) echo "scénario $2 inconnu"; c=0; f=1; stopped=1; out=""; return ;;
	esac
	out=$(timeout 200 "$LUAU" "$(cygpath -w "$TMP/run.luau")" 2>&1)
	line=$(printf '%s\n' "$out" | grep -E "^(.* : )?[0-9]+ vérification\(s\), [0-9]+ échec\(s\)$" | tail -1)
	if [ -z "$line" ]; then printf '%s\n' "$out" | tail -12; echo "scénario $2 : arrêté avant la fin"; c=0; f=1; stopped=1; return; fi
	stopped=0; c=$(printf '%s' "$line" | grep -oE "[0-9]+ vérification" | grep -oE "[0-9]+"); f=$(printf '%s' "$line" | grep -oE "[0-9]+ échec" | grep -oE "[0-9]+")
}
W=client/Controllers/WantedController.luau A=client/Controllers/TheftAlertController.luau V=server/Services/WindowService.luau P=server/Services/PvPService.luau R=client/Controllers/WindowRepairController.luau
mutant() { # <nom> <scénario> <fichier> <expression sed>
	rm -rf "$TMP/m"; mkdir -p "$TMP/m"; cp -r "$ROOT/src" "$TMP/m/src"
	sed -i "$4" "$TMP/m/src/$3"
	total_checks=$((total_checks + 1))
	if cmp -s <(tr -d '\r' < "$TMP/m/src/$3") <(tr -d '\r' < "$ROOT/src/$3"); then echo "  $1 : ÉCHEC, ligne introuvable"; total_fails=$((total_fails + 1)); return; fi
	play "$TMP/m/src" "$2"
	if [ "$stopped" = 0 ] && [ "$f" -gt 0 ]; then echo "  $1 : rouge comme attendu ($(printf '%s\n' "$out" | grep "ÉCHEC" | head -1 | sed -E 's/.*ÉCHEC *//' | cut -c1-120))"; else echo "  $1 : ÉCHEC, vert ou arrêté"; total_fails=$((total_fails + 1)); fi
}
ALL="affichage affichagefondu affichagecoupe porte portecoupe vitre vitrecoupe homerun m-coup m-objet m-alerte m-noms m-verrou m-vide m-entre m-afk m-ouvriers m-vitre"
for name in ${*:-$ALL}; do
	case "$name" in
	m-coup) mutant "$name" affichage $W 's/if oneDisplay() and not entry\.Hit then/if false then/'; continue ;;
	m-objet) mutant "$name" affichage $W 's/if player:GetAttribute(STUN_ATTRIBUTE) ~= nil then/if false then/'; continue ;;
	m-alerte) mutant "$name" affichage $W 's/if oneDisplay() and alertCovers(bottom) then/if false then/'; continue ;;
	m-noms) mutant "$name" affichage $A 's/for index = #thefts, 1, -1 do\r*$/for index = 1, 0 do/'; continue ;;
	m-verrou) mutant "$name" affichage $A 's/^\tquietLockLine()/\tlocal _ = quietLockLine/'; continue ;;
	m-vide) mutant "$name" porte $P 's/WindowService\.ShopEmpty = noIntruder/local _ = noIntruder/'; continue ;;
	m-entre) mutant "$name" porte $V 's/while mine() and os\.clock() < ends and free() do/while mine() and os.clock() < ends do/'; continue ;;
	m-afk) mutant "$name" porte $V 's/^local EMPTY_MAX_WAIT = 60/local EMPTY_MAX_WAIT = math.huge/'; continue ;;
	m-ouvriers) mutant "$name" porte $V 's/if window\.Kind ~= "Plot" or not WindowService\.Workers\.EmptyFirst() or/if true or/'; continue ;;
	m-vitre) mutant "$name" vitre $R 's/shop:GetAttribute(STEAL_OPEN_ATTRIBUTE) == true/false/'; continue ;;
	homerun)
		# Le banc scenes2412 pose lui-même ses interrupteurs : il tourne sur le vrai dépôt, pas sur la copie de coupe.sh.
		out=$(env -u SORTIE_LOT1_COUPE bash "$H/../scenes2412-banc/run.sh" "${BRAQUEE_VRAI:-$ROOT}" $(grep -v '^#' "$H/../scenes2412-banc/run.sh" | grep -oE '\breel[a-z]+-[HVO](-[1-6])?\b' | sort -u) $(grep -oE 'mut-(reel|verrou|menteur)[a-z]+' "$H/../scenes2412-banc/mutants.luau" | sort -u) 2>&1)
		printf '%s\n' "$out" | grep -E "ÉCHEC|arrêté" || true
		line=$(printf '%s\n' "$out" | tail -1)
		c=$(printf '%s' "$line" | grep -oE "[0-9]+ vérification" | grep -oE "[0-9]+"); f=$(printf '%s' "$line" | grep -oE "[0-9]+ échec" | grep -oE "[0-9]+")
		echo "  homerun (scenes2412, reel…) : ${c:-0} contrôles, ${f:-1} raté(s)"
		total_checks=$((total_checks + ${c:-0})); total_fails=$((total_fails + ${f:-1})); continue ;;
	esac
	play "$ROOT/src" "$name"
	if [ "${VERBOSE:-}" = 1 ]; then printf '%s\n' "$out"; else printf '%s\n' "$out" | grep -E "ÉCHEC|ERREUR" || true; fi
	echo "  $name : $c contrôles, $f raté(s)"
	total_checks=$((total_checks + c)); total_fails=$((total_fails + f))
done
echo "banc braquee2512 (boutique braquée, L-1050 points 1, 3, 4, 5) : $total_checks vérification(s), $total_fails échec(s)"
exit $((total_fails > 0))
