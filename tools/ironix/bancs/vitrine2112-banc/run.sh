#!/usr/bin/env bash
# Banc vitrine2112 (Cantin 21/12) : vitrine PNJ refaite 10 s après la casse dans tous les cas, et tout de suite quand un
# joueur est attrapé dans le magasin (Features.NpcCatchRepair, StoreHeistService.CatchRepair). Harnais de vitrepnj-banc
# (assemble.sh), interrupteurs de la PROD posés par pre.luau. « mutant » : le code sans la réparation, sur une copie, doit
# rougir. « vitre », « vitrecoupe » : côté client (vitre.luau, Features.WindowGlassUnstick), vitrine refaite mais invisible.
# « ouvriers », « ouvrierscoupe » : WindowRepairController avec les vrais modules de Clément (monde du banc l953casse).
#   bash run.sh [racine du dépôt] [scénarios…]   VERBOSE=1 : lignes ok
# Vieux harnais : interrupteurs d'avant la sortie remis par sortie-lot1-banc/coupe.sh, puis ceux du scénario par pre.luau.
if [ -z "${SORTIE_LOT1_COUPE:-}" ]; then L1="$(cd "$(dirname "$0")" && pwd)"; while [ ! -f "$L1/sortie-lot1-banc/coupe.sh" ] && [ "$L1" != "/" ]; do L1="$(dirname "$L1")"; done; [ -f "$L1/sortie-lot1-banc/coupe.sh" ] || L1="${NOTES_BANCS:-/c/Users/ironi/AppData/Local/Claude-Data/claude_pzs8sxrjxfjjc/side-session-notes/local_8069c51a-7fa2-4234-b865-b99cadfc62e3}"; exec bash "$L1/sortie-lot1-banc/coupe.sh" "$0" "$@"; fi
set -u
H="$(cd "$(dirname "$0")" && pwd)"
ROOT="${1:-$(git rev-parse --show-toplevel)}"; ROOT="${ROOT%/src}"; shift || true
SRC="$ROOT/src"
NOTES="${NOTES_BANCS:-/c/Users/ironi/AppData/Local/Claude-Data/claude_pzs8sxrjxfjjc/side-session-notes/local_8069c51a-7fa2-4234-b865-b99cadfc62e3}"
LUAU="$HOME/.rokit/bin/luau.exe"
TMP="$(mktemp -d)"; trap 'rm -rf "${TMP:?}"' EXIT
total_checks=0; total_fails=0
# Le pre.luau de ce banc remplace celui de vitrepnj : copie de son dossier.
cp "$H/../vitrepnj-banc/assemble.sh" "$TMP/assemble.sh"; cp "$H/pre.luau" "$TMP/pre.luau"
A16="$H/../notes/a44-banc/autres-bancs/a16-banc"
client() { # <scénario> : fichier assemblé dans $TMP/run.luau
	local on=true; [ "$1" = vitrecoupe ] && on=false
	{
		echo "VITRE_MODE = \"$1\""
		tr -d '\r' < "$A16/stubs.luau" | sed '0,/StudsOffset = /s/StudsOffset = /SizeOffset = Vector2.new(0, 0), StudsOffset = /; 0,/FieldOfView = /s/FieldOfView = /ViewportSize = Vector2.new(1280, 720), FieldOfView = /'; tr -d '\r' < "$A16/../../ext-carve.luau"
		(cd "$SRC" && find shared server/Services/WindowService.luau client/Controllers/WindowController.luau client/Controllers/ShatterController.luau client/Controllers/UI/LocalHide.luau -name '*.luau' | sort) | awk -v root="$SRC" -v on="$on" '{ f = $0; p = root "/" f; rs = RS; RS = "^$"; c = ""; getline c < p; close(p); RS = rs; gsub(/\r/, "", c); sub(/\n\tWindowGlassUnstick = [a-z]+,/, "\n\tWindowGlassUnstick = " on ",", c); printf "SOURCES[\"%s\"] = [==========[\n%s\n]==========]\n", f, c }'
		tr -d '\r' < "$A16/tests.luau" | awk '/^-+ démarrage$/ { exit } { print }'
		tr -d '\r' < "$H/vitre.luau"
	} > "$TMP/run.luau"
}
workers() { # <scénario>
	local on=true; [ "$1" = ouvrierscoupe ] && on=false
	{
		printf -- '--!nocheck\nSMASH_PASS = "%s"\nVERBOSE = %s\n' "$1" "$([ "${VERBOSE:-}" = 1 ] && echo true || echo false)"
		tr -d '\r' < "$NOTES/a150-banc/autres-bancs/a53-banc/stubs.luau"
		(cd "$SRC" && find shared client/Controllers/StoreSmash client/Controllers/ShelfOpen/V29 client/Controllers/StoreSmashController.luau client/Controllers/WindowRepairController.luau server/Services/StoreSmashService.luau -name '*.luau' | grep -v SurfacesZ4 | sort) | awk -v root="$SRC" -v on="$on" '{ f = $0; p = root "/" f; rs = RS; RS = "^$"; c = ""; getline c < p; close(p); RS = rs; gsub(/\r/, "", c); sub(/\n\tNpcCatchWorkers = [a-z]+,/, "\n\tNpcCatchWorkers = " on ",", c); sub(/\n\tNpcCatchWorkersDev = [a-z]+,/, "\n\tNpcCatchWorkersDev = " on ",", c); sub(/\n\tWindowRepairWorkers = [a-z]+,/, "\n\tWindowRepairWorkers = false,", c); sub(/\n\tWindowRepairWorkersDev = [a-z]+,/, "\n\tWindowRepairWorkersDev = false,", c); printf "SOURCES[\"%s\"] = [==========[\n%s\n]==========]\n", f, c }'
		tr -d '\r' < "$H/../l953casse-banc/tests.luau" | awk '/^-+ Volume : courbe et/ { exit } { print }'
		tr -d '\r' < "$H/ouvriers.luau"
	} > "$TMP/run.luau"
}
play() { # <src> <scénario> : pose c, f et out
	case "$2" in
	vitre*) client "$2" ;;
	ouvriers*) workers "$2" ;;
	*) bash "$TMP/assemble.sh" "$1" "$H/tests.luau" "$2" "$NOTES" > "$TMP/run.luau" ;;
	esac
	out=$(timeout 150 "$LUAU" "$(cygpath -w "$TMP/run.luau")" 2>&1)
	line=$(printf '%s\n' "$out" | grep -E "^(.* : )?[0-9]+ vérification\(s\), [0-9]+ échec\(s\)$" | tail -1)
	if [ -z "$line" ]; then printf '%s\n' "$out" | tail -20; echo "scénario $2 : arrêté avant la fin"; c=0; f=1; stopped=1; return; fi
	stopped=0; c=$(printf '%s' "$line" | grep -oE "[0-9]+ vérification" | grep -oE "[0-9]+"); f=$(printf '%s' "$line" | grep -oE "[0-9]+ échec" | grep -oE "[0-9]+")
}
for name in ${*:-chemins capture capturecoupe vitre vitrecoupe ouvriers ouvrierscoupe mutant}; do
	if [ "$name" = mutant ]; then
		mkdir -p "$TMP/m"; cp -r "$SRC" "$TMP/m/src"
		M="$TMP/m/src/server/Services/StoreHeistService.luau"
		sed -i 's/^\t\t\tand WindowService\.Rebuild(windowId)/\t\t\tand false/' "$M"
		cmp -s "$M" "$SRC/server/Services/StoreHeistService.luau" && { echo "  mutant : ligne introuvable"; total_fails=$((total_fails + 1)); continue; }
		play "$TMP/m/src" capture
		total_checks=$((total_checks + 1))
		if [ "$stopped" = 0 ] && [ "$f" -gt 0 ]; then echo "  mutant (sans réparation) : rouge comme attendu ($f raté(s) sur $c)"; else echo "  mutant : VERT ou arrêté, le banc ne prouve rien"; total_fails=$((total_fails + 1)); fi
		continue
	fi
	play "$SRC" "$name"
	if [ "${VERBOSE:-}" = 1 ]; then printf '%s\n' "$out"; else printf '%s\n' "$out" | grep -E "ÉCHEC|ERREUR|^  mesure" || true; fi
	echo "  $name : $c contrôles, $f raté(s)"
	total_checks=$((total_checks + c)); total_fails=$((total_fails + f))
done
echo "banc vitrine2112 (vitrine PNJ toujours refaite, et tout de suite à la capture) : $total_checks vérification(s), $total_fails échec(s)"
exit $((total_fails > 0))
