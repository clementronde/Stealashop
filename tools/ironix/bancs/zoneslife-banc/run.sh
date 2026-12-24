#!/usr/bin/env bash
# Banc zoneslife (L-1038, Clément 24/12 ; Features.ZoneCalmMoments, ZoneAmbience) : le petit objet qui passe quand il ne se passe rien,
# la petite pluie du Château et sa lumière, la commande « /moment ». Vrai module de Clément et vrai contrôleur, du démarrage à la
# fin ; EventThemeController, SkyController, ZoneGateController, HudMask et toute la Config vrais (monde.luau). Attentes en littéraux.
#   bash run.sh [racine du dépôt] [mutants]    « mutants » : chacun posé sur une copie de src doit rougir. VERBOSE=1 : lignes ok
# Entrées du lanceur :
#   "zoneslife:$REPO/tools/ironix/bancs/zoneslife-banc/run.sh:$REPO"
#   "zoneslifemut:$REPO/tools/ironix/bancs/zoneslife-banc/mutants.sh:$REPO"
set -u
ME="$(cd "$(dirname "$0")" && pwd)"
ROOT="${1:-$(git -C "$ME" rev-parse --show-toplevel)}"; ROOT="${ROOT%/src}"
LUAU="$HOME/.rokit/bin/luau.exe"
LABEL="banc zoneslife"
if [ ! -f "$ROOT/src/client/Controllers/ZoneLifeController.luau" ]; then
	echo "$LABEL : SAUTÉ, pas de ZoneLifeController : 0 vérification(s), 0 échec(s)"; exit 0
fi
if [ -z "${NOTES:-}" ]; then
	BASE="${LOCALAPPDATA:-$HOME/AppData/Local}"
	command -v cygpath >/dev/null 2>&1 && BASE="$(cygpath -u "$BASE")"
	for d in "$BASE"/Claude-Data/*/side-session-notes/local_8069c51a-7fa2-4234-b865-b99cadfc62e3; do [ -d "$d" ] && { NOTES="$d"; break; }; done
fi
STUBS="${NOTES:-}/a30-banc/stubs.luau"
[ -f "$STUBS" ] || { echo "$LABEL : faux Roblox introuvable ($STUBS) : 0 vérification(s), 1 échec(s)"; exit 1; }
TMP="$(mktemp -d)"; trap 'rm -rf "${TMP:?}"' EXIT
FILES="shared client/Controllers/UI/HudMask.luau client/Controllers/ZoneLifeController.luau client/Controllers/EventThemeController.luau client/Controllers/SkyController.luau client/Controllers/ZoneGateController.luau server/Services/ZoneMomentTriggerService.luau"
# Le programme : faux Roblox et sources (une fois), une source cassée à la place de la vraie (mutants), monde et vérifications.
{
	tr -d '\r' < "$STUBS"
	echo "VERBOSE = $([ "${VERBOSE:-}" = 1 ] && echo true || echo false)"
	(cd "$ROOT/src" && find $FILES -name '*.luau' | sort) | awk -v root="$ROOT/src" '{ f = $0; p = root "/" f; rs = RS; RS = "^$"; c = ""; getline c < p; close(p); RS = rs; gsub(/\r/, "", c); printf "SOURCES[\"%s\"] = [==========[\n%s\n]==========]\n", f, c }'
} > "$TMP/debut.luau"
lancer() { # <sortie> [fichier de src, sa version cassée]
	local module="$ROOT/src/shared/ZoneLife.luau"
	{
		cat "$TMP/debut.luau"
		if [ $# -gt 1 ]; then
			echo "PREMIER = true" # arrêt au premier échec
			printf 'SOURCES["%s"] = [==========[\n' "$2"; cat "$3"; printf '\n]==========]\n'
			[ "$2" = shared/ZoneLife.luau ] && module="$3"
		fi
		tr -d '\r' < "$ME/monde.luau"; tr -d '\r' < "$ME/tests.luau"
	} > "$1.luau"
	local w="$1.luau"; command -v cygpath >/dev/null 2>&1 && w="$(cygpath -w "$w")"
	"$LUAU" "$w" > "$1.txt" 2>&1
	# Le module de Clément, tel quel (aux fins de ligne près) : une vérification de plus.
	if cmp -s <(tr -d '\r' < "$ROOT/tools/clement/ZoneLife.luau") <(tr -d '\r' < "$module"); then
		echo "  module de Clément identique, empreinte $(tr -d '\r' < "$module" | sha256sum | cut -c1-16)" >> "$1.txt"
	else
		echo "  ÉCHEC src/shared/ZoneLife.luau diffère de tools/clement/ZoneLife.luau" >> "$1.txt"
	fi
	grep -E "^$LABEL : [0-9]+ vérification\(s\), [0-9]+ échec\(s\)$" "$1.txt" | tail -1
}
if [ "${2:-}" != "mutants" ]; then
	line="$(lancer "$TMP/on")"
	if [ -z "$line" ]; then tail -25 "$TMP/on.txt"; echo "$LABEL : arrêté avant la fin : 0 vérification(s), 1 échec(s)"; exit 1; fi
	if [ "${VERBOSE:-}" = 1 ]; then cat "$TMP/on.txt"; else grep -E "ÉCHEC|ERREUR|module de Clément" "$TMP/on.txt"; fi
	n="$(printf '%s' "$line" | sed -E 's/.* : ([0-9]+) vérif.*/\1/')"; ko="$(printf '%s' "$line" | sed -E 's/.*, ([0-9]+) échec.*/\1/')"
	n=$((n + 1)); grep -q "module de Clément identique" "$TMP/on.txt" || ko=$((ko + 1))
	echo "$LABEL : $n vérification(s), $ko échec(s)"
	[ "$ko" -eq 0 ]; exit
fi
# Mutants : nom | fichier | s/// perl ; un par règle.
un() { # <nom> <fichier> <substitution>
	local m="$TMP/$1" line
	SUB="$3" perl -0pe 's/\r\n/\n/g; my $n = eval $ENV{SUB}; die "mutant sans effet" unless $n' "$ROOT/src/$2" > "$m.src" 2> /dev/null || { echo "ÉCHEC mutant $1 : pas posé"; return; }
	line="$(lancer "$m" "$2" "$m.src")"
	if grep -qE "^ *ÉCHEC " "$m.txt"; then
		echo "  mutant $1 : attrapé, $(grep -m1 -oE "ÉCHEC.*" "$m.txt" | cut -c1-120)"
	else
		echo "ÉCHEC mutant $1 : pas attrapé (${line:-arrêté avant la fin : $(tail -2 "$m.txt" | head -1 | cut -c1-160)})"
	fi
	rm -f "$m.luau" "$m.src"
}
while IFS='|' read -r nom fichier sub; do
	[ -z "$nom" ] && continue
	un "$nom" "$fichier" "$sub" > "$TMP/$nom.out" &
	while [ "$(jobs -rp | wc -l)" -ge "${MUT_JOBS:-4}" ]; do wait -n || true; done
done < <(tr -d '\r' < "$ME/mutants.txt")
wait
cat "$TMP"/*.out
n=$(cat "$TMP"/*.out | grep -c "mutant "); ko=$(cat "$TMP"/*.out | grep -c "^ÉCHEC")
echo "$LABEL (mutants) : $n vérification(s), $ko échec(s)"
[ "$ko" -eq 0 ]
