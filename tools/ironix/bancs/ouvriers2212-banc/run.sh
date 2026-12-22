#!/usr/bin/env bash
# Banc ouvriers2212 (Cantin 22/12 : « à chaque réparation de vitrine, les ouvriers », boutiques des joueurs comprises ;
# Features.WindowRepairWorkers). pnj, boutique : l'heure publiée par le serveur et l'heure de la vitre, inchangée. client :
# scènes jouées par le vrai WindowRepairController avec les modules de Clément. « …coupe » : interrupteur coupé. Mutants, sur
# une copie : mutantheure (scène sans avance), mutantrecasse (heure gardée à la casse), mutantmax (pas de limite de scènes).
#   bash run.sh [racine du dépôt] [scénarios…]   VERBOSE=1 : lignes ok
# Vieux harnais : interrupteurs d'avant la sortie remis par sortie-lot1-banc/coupe.sh, puis ceux du scénario par le banc.
if [ -z "${SORTIE_LOT1_COUPE:-}" ]; then L1="$(cd "$(dirname "$0")" && pwd)"; while [ ! -f "$L1/sortie-lot1-banc/coupe.sh" ] && [ "$L1" != "/" ]; do L1="$(dirname "$L1")"; done; [ -f "$L1/sortie-lot1-banc/coupe.sh" ] || L1="${NOTES_BANCS:-/c/Users/ironi/AppData/Local/Claude-Data/claude_pzs8sxrjxfjjc/side-session-notes/local_8069c51a-7fa2-4234-b865-b99cadfc62e3}"; exec bash "$L1/sortie-lot1-banc/coupe.sh" "$0" "$@"; fi
set -u
H="$(cd "$(dirname "$0")" && pwd)"
ROOT="${1:-$(git rev-parse --show-toplevel)}"; ROOT="${ROOT%/src}"; shift || true
NOTES="${NOTES_BANCS:-/c/Users/ironi/AppData/Local/Claude-Data/claude_pzs8sxrjxfjjc/side-session-notes/local_8069c51a-7fa2-4234-b865-b99cadfc62e3}"
LUAU="$HOME/.rokit/bin/luau.exe"
TMP="$(mktemp -d)"; trap 'rm -rf "${TMP:?}"' EXIT
total_checks=0; total_fails=0
cp "$H/../vitrepnj-banc/assemble.sh" "$TMP/assemble.sh"; cp "$H/pre.luau" "$TMP/pre.luau"
sources() { # <src> <fichiers…>
	local s="$1"; shift
	(cd "$s" && find "$@" -name '*.luau' 2>/dev/null | grep -v SurfacesZ4 | sort) | awk -v root="$s" '{ f = $0; p = root "/" f; rs = RS; RS = "^$"; c = ""; getline c < p; close(p); RS = rs; gsub(/\r/, "", c); printf "SOURCES[\"%s\"] = [==========[\n%s\n]==========]\n", f, c }'
}
shopbench() { # <src> <scénario>
	local O="$NOTES/a37-banc/autres-bancs/a32-banc"
	[ "${VERBOSE:-}" = 1 ] && echo "VERBOSE = true"
	echo "SCENARIO = \"$2\""
	cat "$O/stubs.luau" "$O/ext29.luau" "$O/ext32.luau" "$O/../stub-anticheat.luau"
	sources "$1" shared client/Controllers/UI server/Services/{TheftAlert,PvP,Bat,Stats,Display,Plot,Window,Carry}Service.luau client/Controllers/{TheftAlert,Bat,ShelfBox}Controller.luau
	cat "$O/setup.luau"; tr -d '\r' < "$H/boutique.luau"
}
clientbench() { # <src> <scénario>
	printf -- '--!nocheck\nSMASH_PASS = "%s"\nVERBOSE = %s\n' "$2" "$([ "${VERBOSE:-}" = 1 ] && echo true || echo false)"
	tr -d '\r' < "$NOTES/a150-banc/autres-bancs/a53-banc/stubs.luau"
	sources "$1" shared client/Controllers/StoreSmash client/Controllers/ShelfOpen/V29 client/Controllers/StoreSmashController.luau client/Controllers/WindowRepairController.luau server/Services/StoreSmashService.luau
	local on=true; [ "$2" = clientcoupe ] && on=false
	echo "do local k = 'shared/Config/Features.luau' for n, v in { WindowRepairWorkers = $on, WindowRepairWorkersDev = $on, NpcCatchWorkers = true } do local s, c = string.gsub(SOURCES[k], '\\n\\t' .. n .. ' = %a+,', '\\n\\t' .. n .. ' = ' .. tostring(v) .. ',') assert(c == 1, n) SOURCES[k] = s end end"
	tr -d '\r' < "$H/../l953casse-banc/tests.luau" | awk '/^-+ Volume : courbe et/ { exit } { print }'
	tr -d '\r' < "$H/client.luau"
}
play() { # <src> <scénario> : pose c, f, stopped et out
	case "$2" in
	boutique*) shopbench "$1" "$2" > "$TMP/run.luau" ;;
	client*) clientbench "$1" "$2" > "$TMP/run.luau" ;;
	*) bash "$TMP/assemble.sh" "$1" "$H/pnj.luau" "$2" "$NOTES" > "$TMP/run.luau" ;;
	esac
	out=$(timeout 200 "$LUAU" "$(cygpath -w "$TMP/run.luau")" 2>&1)
	line=$(printf '%s\n' "$out" | grep -E "^(.* : )?[0-9]+ vérification\(s\), [0-9]+ échec\(s\)$" | tail -1)
	if [ -z "$line" ]; then printf '%s\n' "$out" | tail -20; echo "scénario $2 : arrêté avant la fin"; c=0; f=1; stopped=1; return; fi
	stopped=0; c=$(printf '%s' "$line" | grep -oE "[0-9]+ vérification" | grep -oE "[0-9]+"); f=$(printf '%s' "$line" | grep -oE "[0-9]+ échec" | grep -oE "[0-9]+")
}
mutant() { # <nom> <scénario> <fichier> <expression sed>
	rm -rf "$TMP/m"; mkdir -p "$TMP/m"; cp -r "$ROOT/src" "$TMP/m/src"
	sed -i "$4" "$TMP/m/src/$3"
	total_checks=$((total_checks + 1))
	if cmp -s <(tr -d '\r' < "$TMP/m/src/$3") <(tr -d '\r' < "$ROOT/src/$3"); then echo "  $1 : ÉCHEC, ligne introuvable"; total_fails=$((total_fails + 1)); return; fi
	play "$TMP/m/src" "$2"
	if [ "$stopped" = 0 ] && [ "$f" -gt 0 ]; then echo "  $1 : rouge comme attendu ($f raté(s) sur $c)"; else echo "  $1 : ÉCHEC, vert ou arrêté"; total_fails=$((total_fails + 1)); fi
}
for name in ${*:-pnj pnjcoupe boutique boutiquecoupe client clientcoupe mutantheure mutantrecasse mutantmax}; do
	case "$name" in
	mutantheure) mutant "$name" boutique server/Services/WindowService.luau 's/rebuildDelay(window) - workers\.Lead/rebuildDelay(window)/'; continue ;;
	mutantrecasse) mutant "$name" boutique server/Services/WindowService.luau 's/window\.Model:SetAttribute(workers\.Attribute, nil)/local _ = nil/'; continue ;;
	mutantmax) mutant "$name" client client/Controllers/WindowRepairController.luau 's/if count < max then/if true then/'; continue ;;
	esac
	play "$ROOT/src" "$name"
	if [ "${VERBOSE:-}" = 1 ]; then printf '%s\n' "$out"; else printf '%s\n' "$out" | grep -E "ÉCHEC|ERREUR|^  mesure" || true; fi
	echo "  $name : $c contrôles, $f raté(s)"
	total_checks=$((total_checks + c)); total_fails=$((total_fails + f))
done
echo "banc ouvriers2212 (ouvriers à chaque réparation de vitrine) : $total_checks vérification(s), $total_fails échec(s)"
exit $((total_fails > 0))
