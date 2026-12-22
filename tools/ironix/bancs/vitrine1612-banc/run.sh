#!/usr/bin/env bash
# Banc vitrine1612 (Cantin, 16/12, lot K) : avec NpcWindowRegen, la vitrine refaite d'un magasin PNJ est invisible et traversable
# sur le seul client du joueur resté DEDANS, normale dehors (Features.WindowRegenHiddenInside / …Dev, NpcGlassController).
# Faux Roblox du banc a11 ; vrais Features, Shatter, NpcWindowRegen, ShopGlassExit, Contract/Find, NpcGlassController.
# Scénarios : allume (DEV allumé), coupe (interrupteur et …Dev coupés : comme avant), base (contrôleur d'avant, BASE_REV : doit ÉCHOUER).
#   bash run.sh [racine du dépôt]        BASE_REV=<commit d'avant> (défaut 067c7631)
set -u
H="$(cd "$(dirname "$0")" && pwd)"
ROOT="${1:-$(git rev-parse --show-toplevel)}"; ROOT="${ROOT%/src}"
SRC="$ROOT/src"
A11="$H/../notes/a11-carry-bench"
BASE_REV="${BASE_REV:-067c7631}"
LUAU="$HOME/.rokit/bin/luau.exe"
TMP="$(mktemp -d)"; trap 'rm -rf "${TMP:?}"' EXIT
total_checks=0; total_fails=0
build() { # mode controleur-fichier features-fichier
	local out="$TMP/run.$1.luau"
	{
		printf 'MODE = "%s"\n' "$1"
		cat "$A11/fake.luau"
		(cd "$SRC" && find shared client/Controllers/NpcGlassController.luau -name '*.luau' | sort) | while read -r f; do
			p="$SRC/$f"; [ "$f" = "client/Controllers/NpcGlassController.luau" ] && [ -n "${2:-}" ] && p="$2"
			[ "$f" = "shared/Config/Features.luau" ] && [ -n "${3:-}" ] && p="$3"
			printf 'SOURCES["%s"] = [==========[\n' "$f"; tr -d '\r' < "$p"; printf '\n]==========]\n'
		done
		cat "$H/tests.luau"
	} > "$out"
	echo "$out"
}
run() { # nom fichier -> imprime la ligne bilan
	local out; out=$("$LUAU" "$(cygpath -w "$2")" 2>&1)
	line=$(printf '%s\n' "$out" | grep -E "^[0-9]+ vérification\(s\), [0-9]+ échec\(s\)$" | tail -1)
	[ -z "$line" ] && { printf '%s\n' "$out" | tail -25; echo "scénario $1 : arrêté avant la fin"; c=0; f=99; return; }
	[ "${QUIET:-}" = "1" ] || { [ "${VERBOSE:-}" = "1" ] && printf '%s\n' "$out" || printf '%s\n' "$out" | grep -E "ÉCHEC|ERREUR" || true; }
	c=$(printf '%s' "$line" | grep -oE "^[0-9]+"); f=$(printf '%s' "$line" | grep -oE "[0-9]+ échec" | grep -oE "[0-9]+")
}
# allume
run allume "$(build allume)"; echo "  allume : $c contrôles, $f raté(s)"; total_checks=$((total_checks + c)); total_fails=$((total_fails + f))
# coupe : Features.WindowRegenHiddenInsideDev = false
sed -E 's/^(\s)WindowRegenHiddenInside(Dev)? = true/\1WindowRegenHiddenInside\2 = false/' "$SRC/shared/Config/Features.luau" > "$TMP/Features.off.luau"
[ "$(grep -cE '^\sWindowRegenHiddenInside(Dev)? = false' "$TMP/Features.off.luau")" = 2 ] || { echo "WindowRegenHiddenInside et …Dev introuvables"; total_fails=$((total_fails + 1)); }
run coupe "$(build coupe "" "$TMP/Features.off.luau")"; echo "  coupe : $c contrôles, $f raté(s)"; total_checks=$((total_checks + c)); total_fails=$((total_fails + f))
# base : contrôleur d'avant, interrupteur allumé : le banc doit être rouge
git -C "$ROOT" show "$BASE_REV:src/client/Controllers/NpcGlassController.luau" > "$TMP/Base.luau" 2>/dev/null || { echo "base $BASE_REV introuvable"; total_fails=$((total_fails + 1)); }
QUIET=1 run base "$(build allume "$TMP/Base.luau")"
if [ "$f" -gt 0 ]; then echo "  base : rouge comme attendu ($f raté(s) sur $c)"; total_checks=$((total_checks + 1)); else echo "  base : VERT (le banc ne prouve rien)"; total_fails=$((total_fails + 1)); fi
echo "banc vitrine1612 (vitrine refaite invisible et traversable dedans) : $total_checks vérification(s), $total_fails échec(s)"
exit $((total_fails > 0))
