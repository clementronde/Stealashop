#!/usr/bin/env bash
# Banc poses2417 (14/12, L-895 : FitScale, 3 lignes, voile Band ; Features.AdminAnnounceBig / AdminAnnounceBigDev) : Root.FitScale
# écrit à 667 x 317, 1920 x 1022 et un téléphone étroit (bornes 0,8 et 2,8), trois lignes au plus, coupé = comme avant.
# Vrais Config/AdminAnnounce, DeepFreeze, Contract/Find, AdminAnnouncementController ; faux Roblox minimal (tests.luau).
# Attendus écrits en dur.
# Usage : bash run.sh <racine du dépôt>      VERBOSE=1 : lignes ok
set -u
H="$(cd "$(dirname "$0")" && pwd)"
ROOT="${1:-/c/StealAShop}"
ROOT="${ROOT%/src}"
SRC="$ROOT/src"
NAME="banc poses2417"
LUAU="$HOME/.rokit/bin/luau.exe"
if [ ! -f "$SRC/client/Controllers/AdminAnnouncementController.luau" ]; then
	echo "$NAME : SAUTÉ, pas d'AdminAnnouncementController : 0 vérification(s), 0 échec(s)"
	exit 0
fi
T="$(mktemp -d)"
trap 'rm -rf "${T:?}"' EXIT
OUT="$T/poses2417.luau"
{
	if [ "${VERBOSE:-}" = "1" ]; then echo "VERBOSE = true"; else echo "VERBOSE = false"; fi
	echo "SOURCES = {}"
	for f in shared/Config/AdminAnnounce.luau shared/Config/DeepFreeze.luau shared/Contract/Find.luau client/Controllers/AdminAnnouncementController.luau; do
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
chk "Features : AdminAnnounceBig = true (PROD, alignement du 17/12 tard ; avant : false)" shared/Config/Features.luau '^	AdminAnnounceBig = true,'
chk "Features : AdminAnnounceBigDev = true (DEV)" shared/Config/Features.luau '^	AdminAnnounceBigDev = true,'
total=$(printf '%s' "$line" | sed -E 's/.* : ([0-9]+) vérification.*/\1/')
fails=$(printf '%s' "$line" | sed -E 's/.*, ([0-9]+) échec.*/\1/')
total=$((total + k)); fails=$((fails + n))
echo "$NAME : $total vérification(s), $fails échec(s)"
[ "$fails" -eq 0 ]
