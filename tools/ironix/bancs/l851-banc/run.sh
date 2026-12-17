#!/usr/bin/env bash
# Banc l851 (13/12, L-851, Clément : UI-016 v4 ; Features.EventPillsV4 / EventPillsV4Dev) : un boost = un ruban de 10 s puis une
# pastille (icône, ×N, bulle) ; deux boosts = deux pastilles ; le carré « SPEED WEEKEND » (UI_EventBanner) et
# UI_AdminAbuseBanner restent éteints, seul le fourgon passe par la bannière ; interrupteur coupé (ou PROD sans EventPillsV4) :
# la bannière d'aujourd'hui.
# Vrais Config/AdminAbuse, LiveEvents, DeepFreeze, Contract/Find, EventPillsController et EventBannerController (loadstring) ;
# faux Roblox minimal (arbre d'instances, signaux, planificateur de task, horloge) dans tests.luau.
# Usage : bash run.sh <racine du dépôt>      VERBOSE=1 : lignes ok
set -u
H="$(cd "$(dirname "$0")" && pwd)"
ROOT="${1:-/c/StealAShop}"
ROOT="${ROOT%/src}"
SRC="$ROOT/src"
NAME="banc l851"
LUAU="$HOME/.rokit/bin/luau.exe"
if [ ! -f "$SRC/client/Controllers/EventPillsController.luau" ]; then
	echo "$NAME : SAUTÉ, pas d'EventPillsController : 0 vérification(s), 0 échec(s)"
	exit 0
fi
T="$(mktemp -d)"
trap 'rm -rf "${T:?}"' EXIT
OUT="$T/l851.luau"
{
	if [ "${VERBOSE:-}" = "1" ]; then echo "VERBOSE = true"; else echo "VERBOSE = false"; fi
	echo "SOURCES = {}"
	for f in shared/Config/AdminAbuse.luau shared/Config/LiveEvents.luau shared/Config/DeepFreeze.luau shared/Contract/Find.luau client/Controllers/EventPillsController.luau client/Controllers/EventBannerController.luau; do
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
chk "Features : EventPillsV4 allumé en PROD (alignement du 17/12 tard)" shared/Config/Features.luau 'EventPillsV4 = true,'
chk "Features : EventPillsV4Dev allumé" shared/Config/Features.luau 'EventPillsV4Dev = true,'
chk "Pastilles : police Montserrat Heavy" client/Controllers/EventPillsController.luau 'Montserrat.json", Enum.FontWeight.Heavy'
chk "Pastilles : PreferredInput, pas TouchEnabled" client/Controllers/EventPillsController.luau 'PreferredInput'
chk "Bannière : fourgon seul quand les pastilles sont allumées" client/Controllers/EventBannerController.luau 'if format and not pills then'
tests_ok=$(printf '%s\n' "$line" | sed -E "s/^$NAME : ([0-9]+) vérification\(s\), ([0-9]+) échec\(s\)$/\1 \2/")
c=${tests_ok% *}
f=${tests_ok#* }
echo "$NAME : $((c + k)) vérification(s), $((f + n)) échec(s)"
[ $((f + n)) -eq 0 ]
