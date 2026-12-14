#!/usr/bin/env bash
# Banc l880 (14/12, L-880 : points 1, 3 et 4 de « À toi » ; Features.AdminL880 / AdminL880Dev) : annonces en pile
# (UI_AnnounceChat : 5 lignes au plus, 7 s) avec fondu de AvatarRing et des UIStroke interrupteur allumé, comme avant coupé ;
# décor CLOVERFALL pour un admin abuse Luck de ×2 ou plus (EventThemeController.BoostTheme, Config/AdminAbuse.BoostThemes) ;
# bouton Potion de GIVE caché potions éteintes (lu). Vrais Config/AdminAnnounce, Config/AdminAbuse, DeepFreeze, Contract/Find,
# AdminAnnouncementController, EventThemeController ; faux Roblox minimal (tests.luau). Attendus écrits en dur.
# Usage : bash run.sh <racine du dépôt>      VERBOSE=1 : lignes ok
set -u
H="$(cd "$(dirname "$0")" && pwd)"
ROOT="${1:-/c/StealAShop}"
ROOT="${ROOT%/src}"
SRC="$ROOT/src"
NAME="banc l880"
LUAU="$HOME/.rokit/bin/luau.exe"
if [ ! -f "$SRC/client/Controllers/AdminAnnouncementController.luau" ]; then
	echo "$NAME : SAUTÉ, pas d'AdminAnnouncementController : 0 vérification(s), 0 échec(s)"
	exit 0
fi
T="$(mktemp -d)"
trap 'rm -rf "${T:?}"' EXIT
OUT="$T/l880.luau"
{
	if [ "${VERBOSE:-}" = "1" ]; then echo "VERBOSE = true"; else echo "VERBOSE = false"; fi
	echo "SOURCES = {}"
	for f in shared/Config/AdminAnnounce.luau shared/Config/AdminAbuse.luau shared/Config/DeepFreeze.luau shared/Contract/Find.luau client/Controllers/AdminAnnouncementController.luau client/Controllers/EventThemeController.luau; do
		printf 'SOURCES["src/%s"] = [==========[\n' "$f"
		tr -d '\r' < "$SRC/$f"
		printf '\n]==========]\n'
	done
	tr -d '\r' < "$H/tests.luau"
} > "$OUT"
W="$OUT"
if command -v cygpath >/dev/null 2>&1; then W="$(cygpath -w "$OUT")"; fi
out=$("$LUAU" "$W" 2>&1)
line=$(printf '%s\n' "$out" | grep -E "^$NAME : [0-9]+ vérification\(s\), [0-9]+ échec\(s\)$" | tail -1)
if [ -z "$line" ]; then
	printf '%s\n' "$out" | tail -25
	echo "$NAME : arrêté avant la fin (erreur ci-dessus) : 0 vérification(s), 1 échec(s)"
	exit 1
fi
if [ "${VERBOSE:-}" = "1" ]; then printf '%s\n' "$out"; else printf '%s\n' "$out" | grep -E "ÉCHEC|ERREUR" || true; fi

# Branchement (lu) : chaque contrôle compte pour une vérification.
n=0
k=0
chk() { k=$((k+1)); if grep -q -- "$3" "$SRC/$2"; then [ "${VERBOSE:-}" = "1" ] && echo "ok    lu : $1"; else echo "ÉCHEC lu : $1"; n=$((n+1)); fi; }
chk "Features : AdminL880 = true (PROD, décision de Cantin du 14/12)" shared/Config/Features.luau '^	AdminL880 = true,'
chk "Features : AdminL880Dev = true (DEV)" shared/Config/Features.luau '^	AdminL880Dev = true,'
chk "AdminController : Potion caché interrupteur allumé et potions éteintes" client/Controllers/AdminController.luau 'if potionButton and l880On() and potionsOff() then'
chk "AdminController : potions éteintes = Features.Potions == false" client/Controllers/AdminController.luau 'return ok and value == false'
chk "EventThemeController : thème du boost seulement interrupteur allumé et sans thème d'admin" client/Controllers/EventThemeController.luau 'if adminId == nil and l880On() then'
chk "EventThemeController : liste des boosts suivie" client/Controllers/EventThemeController.luau 'names\[AdminAbuse.ListAttribute\] = true'
total=$(printf '%s' "$line" | sed -E 's/.* : ([0-9]+) vérification.*/\1/')
fails=$(printf '%s' "$line" | sed -E 's/.*, ([0-9]+) échec.*/\1/')
total=$((total + k)); fails=$((fails + n))
echo "$NAME : $total vérification(s), $fails échec(s)"
[ "$fails" -eq 0 ]
