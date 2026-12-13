#!/usr/bin/env bash
# Banc l823 (L-823, Clément 12/12, accepté par Cantin le 14/12 ; Features.ShopLockNoReentry / …Dev) : un non-propriétaire
# ne doit plus se retrouver dans une boutique verrouillée (« sorti, puis verrou, puis rentré à travers la grille »).
# Deux passes sur le faux Roblox du banc a11 (vrais Features, ShopInside, ShopGlassExit, ShopGlassExitController,
# AdminTargetService) :
#   - « coupé » : copie de src, ShopLockNoReentry et ShopLockNoReentryDev à false : le défaut se constate (droit de
#     traverser gardé en revenant vers la vitre, rendu à la fin du verrou ; méga lock sur une porte cassée) ;
#   - « allumé » : l'arbre tel quel : le défaut a disparu, la sortie à pied marche toujours.
# Attentes en dur dans tests.luau, pour chaque passe.
#   bash run.sh [racine du dépôt]          VERBOSE=1 : sortie complète
set -u
H="$(cd "$(dirname "$0")" && pwd)"
ROOT="${1:-/c/StealAShop}"; ROOT="${ROOT%/src}"
A11="$H/../notes/a11-carry-bench"
LUAU="$HOME/.rokit/bin/luau.exe"
NAME="banc l823"
[ -f "$A11/fake.luau" ] || { echo "$NAME : faux Roblox d'a11 introuvable ($A11) : 0 vérification(s), 1 échec(s)"; exit 1; }
F="$ROOT/src/shared/Config/Features.luau"
grep -q "ShopLockNoReentryDev = " "$F" 2>/dev/null || { echo "$NAME : SAUTÉ, pas de ShopLockNoReentry dans Features : 0 vérification(s), 0 échec(s)"; exit 0; }

T="$(mktemp -d)"
trap 'rm -rf "${T:?}"' EXIT
mkdir -p "$T/coupe"
cp -r "$ROOT/src" "$T/coupe/src"
perl -0pi -e 's/^(\s)ShopLockNoReentry = true,/$1ShopLockNoReentry = false,/m; s/^(\s)ShopLockNoReentryDev = true,/$1ShopLockNoReentryDev = false,/m' "$T/coupe/src/shared/Config/Features.luau"
grep -qE "^\sShopLockNoReentry(Dev)? = true," "$T/coupe/src/shared/Config/Features.luau" \
	&& { echo "$NAME : ShopLockNoReentry pas coupé dans la copie : 0 vérification(s), 1 échec(s)"; exit 1; }

total_checks=0
total_fails=0
run_pass() {
	local passe="$1" src="$2" out="$T/run.$1.luau"
	{
		echo "PASSE = \"$passe\""
		cat "$A11/fake.luau"
		(cd "$src" && find shared server/Services client -name '*.luau' | sort) | awk -v root="$src" '{ f = $0; p = root "/" f; rs = RS; RS = "^$"; c = ""; getline c < p; close(p); RS = rs; gsub(/\r/, "", c); printf "SOURCES[\"%s\"] = [==========[\n%s\n]==========]\n", f, c }'
		tr -d '\r' < "$H/tests.luau"
	} > "$out"
	local w="$out"
	if command -v cygpath >/dev/null 2>&1; then w="$(cygpath -w "$out")"; fi
	local res
	res=$("$LUAU" "$w" 2>&1)
	local line
	line=$(printf '%s\n' "$res" | grep -E "^[0-9]+ vérification\(s\), [0-9]+ échec\(s\)$" | tail -1)
	if [ -z "$line" ]; then
		printf '%s\n' "$res" | tail -25
		echo "  $passe : arrêté avant la fin (erreur ci-dessus)"
		total_fails=$((total_fails + 1))
		return
	fi
	if [ "${VERBOSE:-}" = "1" ]; then printf '%s\n' "$res"; else printf '%s\n' "$res" | grep -E "ÉCHEC|ERREUR|FAIL" || true; fi
	local c f
	c=$(printf '%s' "$line" | sed -E 's/^([0-9]+) vérification.*/\1/')
	f=$(printf '%s' "$line" | sed -E 's/.*, ([0-9]+) échec.*/\1/')
	echo "  $passe : $c contrôles, $f raté(s)"
	total_checks=$((total_checks + c))
	total_fails=$((total_fails + f))
}
run_pass coupe "$T/coupe/src"
run_pass allume "$ROOT/src"
echo "$NAME (pas de retour dans une boutique verrouillée) : $total_checks vérification(s), $total_fails échec(s)"
exit $((total_fails > 0))
