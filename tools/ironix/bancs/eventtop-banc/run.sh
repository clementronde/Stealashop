#!/usr/bin/env bash
# Banc eventtop (L-1030, 23/12 ; Features.EventTop) : événements, boosts, camion et coffre dans UI_EventTop. Vrais EventTopController,
# EventTop/Model, View, Under, EventPillsController, HudMask, TopSlot, HudDevice, EventTopService et toute la Config ; faux Roblox,
# écran de Clément relevé dans le DEV le 23/12 (ecran.luau) et contrôleurs voisins de façade (monde.luau) ; attentes en littéraux.
#   bash run.sh [racine du dépôt] [mutants]    « mutants » : chacun posé sur une copie de src doit rougir. VERBOSE=1 : lignes ok
# Entrées du lanceur :
#   "eventtop:$REPO/tools/ironix/bancs/eventtop-banc/run.sh:$REPO"
#   "eventtopmut:$REPO/tools/ironix/bancs/eventtop-banc/mutants.sh:$REPO"
set -u
ME="$(cd "$(dirname "$0")" && pwd)"
ROOT="${1:-$(git -C "$ME" rev-parse --show-toplevel)}"; ROOT="${ROOT%/src}"
LUAU="$HOME/.rokit/bin/luau.exe"
LABEL="banc eventtop"
if [ ! -f "$ROOT/src/client/Controllers/EventTopController.luau" ]; then
	echo "$LABEL : SAUTÉ, pas d'EventTopController : 0 vérification(s), 0 échec(s)"; exit 0
fi
TMP="$(mktemp -d)"; trap 'rm -rf "${TMP:?}"' EXIT
FILES="shared client/Controllers/UI/HudMask.luau client/Controllers/UI/TopSlot.luau client/Controllers/UI/TopSpace.luau client/Controllers/UI/HudDevice.luau client/Controllers/EventTop client/Controllers/EventTopController.luau client/Controllers/EventPillsController.luau client/Controllers/HudMenuController.luau server/Services/EventTopService.luau"
programme() { # <src>
	echo "VERBOSE = $([ "${VERBOSE:-}" = 1 ] && echo true || echo false)"; echo "SOURCES = {}"
	(cd "$1" && find $FILES -name '*.luau' | sort) | awk -v root="$1" '{ f = $0; p = root "/" f; rs = RS; RS = "^$"; c = ""; getline c < p; close(p); RS = rs; gsub(/\r/, "", c); printf "SOURCES[\"%s\"] = [==========[\n%s\n]==========]\n", f, c }'
	tr -d '\r' < "$ME/monde.luau"; tr -d '\r' < "$ME/ecran.luau"; tr -d '\r' < "$ME/tests.luau"
}
lancer() { # <src> <sortie>
	programme "$1" > "$2.luau"
	local w="$2.luau"; command -v cygpath >/dev/null 2>&1 && w="$(cygpath -w "$w")"
	"$LUAU" "$w" > "$2.txt" 2>&1
	grep -E "^$LABEL : [0-9]+ vérification\(s\), [0-9]+ échec\(s\)$" "$2.txt" | tail -1
}
if [ "${2:-}" != "mutants" ]; then
	line="$(lancer "$ROOT/src" "$TMP/on")"
	if [ -z "$line" ]; then tail -25 "$TMP/on.txt"; sed -n "$(grep -oE "on.luau:[0-9]+" "$TMP/on.txt" | head -1 | cut -d: -f2)p" "$TMP/on.luau"; echo "$LABEL : arrêté avant la fin : 0 vérification(s), 1 échec(s)"; exit 1; fi
	if [ "${VERBOSE:-}" = 1 ]; then cat "$TMP/on.txt"; else grep -E "ÉCHEC|ERREUR" "$TMP/on.txt"; echo "$line"; fi
	case "$line" in *", 0 échec(s)") exit 0 ;; *) exit 1 ;; esac
fi
# Mutants : nom | fichier | s/// perl
n=0; ko=0
while IFS='|' read -r nom fichier sub; do
	[ -z "$nom" ] && continue
	n=$((n + 1)); rm -rf "$TMP/src"; cp -r "$ROOT/src" "$TMP/src"
	SUB="$sub" perl -0pi -e 's/\r\n/\n/g; my $n = eval $ENV{SUB}; die "mutant sans effet" unless $n' "$TMP/src/$fichier" || { echo "ÉCHEC mutant $nom : pas posé"; ko=$((ko + 1)); continue; }
	line="$(lancer "$TMP/src" "$TMP/mut")"
	case "$line" in
		"" ) echo "ÉCHEC mutant $nom : banc arrêté avant la fin"; tail -3 "$TMP/mut.txt"; ko=$((ko + 1)) ;;
		*", 0 échec(s)" ) echo "ÉCHEC mutant $nom : pas attrapé"; ko=$((ko + 1)) ;;
		* ) echo "  mutant $nom : attrapé, $(grep -m1 ÉCHEC "$TMP/mut.txt" | cut -c1-150)" ;;
	esac
done < <(tr -d '\r' < "$ME/mutants.txt")
echo "$LABEL (mutants) : $n vérification(s), $ko échec(s)"
[ $ko -eq 0 ]
