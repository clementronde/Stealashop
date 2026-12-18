#!/usr/bin/env bash
# Banc pillsf2r (16/12, lot G du chantier de fidélité, F-043 ; Features.EventPillsF2R / EventPillsF2RDev) : les pastilles, le ruban
# et la bulle sont des clones de UI_EventPills_F2R ; le code n'écrit que textes, image, visibilité et ordre (aucune écriture de
# Size, Position, couleur ni UIStroke sur un clone) ; repli sans écran ou écran incomplet ; coupé : l'écran construit par le code.
# Vrais Config/AdminAbuse, LiveEvents, DeepFreeze, Contract/Find, EventPillsController et EventBannerController (loadstring) ;
# faux Roblox (arbre d'instances avec Clone suivi, signaux, planificateur de task, horloge) dans tests.luau.
# Usage : bash run.sh <racine du dépôt>      VERBOSE=1 : lignes ok
set -u
H="$(cd "$(dirname "$0")" && pwd)"
ROOT="${1:-/c/StealAShop}"
ROOT="${ROOT%/src}"
SRC="$ROOT/src"
NAME="banc pillsf2r"
LUAU="$HOME/.rokit/bin/luau.exe"
if [ ! -f "$SRC/client/Controllers/EventPillsController.luau" ]; then
	echo "$NAME : SAUTÉ, pas d'EventPillsController : 0 vérification(s), 0 échec(s)"
	exit 0
fi
T="$(mktemp -d)"
trap 'rm -rf "${T:?}"' EXIT
OUT="$T/pillsf2r.luau"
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
chk "Features : EventPillsF2R allumé en PROD (alignement du 17/12 tard)" shared/Config/Features.luau 'EventPillsF2R = true,'
chk "Features : EventPillsF2RDev allumé" shared/Config/Features.luau 'EventPillsF2RDev = true,'
chk "Pastilles : cherche l'écran F2R complet" client/Controllers/EventPillsController.luau 'local function findF2R'
chk "Pastilles : clone la pastille de Clément" client/Controllers/EventPillsController.luau 'pillTemplate:Clone()'
chk "Features : EventPillsFix851 allumé (L-851, 18/12)" shared/Config/Features.luau 'EventPillsFix851 = true,'
chk "Features : EventPillsFix851Dev allumé" shared/Config/Features.luau 'EventPillsFix851Dev = true,'
chk "Pastilles : clone le ruban de Clément" client/Controllers/EventPillsController.luau 'ribbonTemplate:Clone()'
tests_ok=$(printf '%s\n' "$line" | sed -E "s/^$NAME : ([0-9]+) vérification\(s\), ([0-9]+) échec\(s\)$/\1 \2/")
c=${tests_ok% *}
f=${tests_ok#* }
echo "$NAME : $((c + k)) vérification(s), $((f + n)) échec(s)"
[ $((f + n)) -eq 0 ]
