#!/usr/bin/env bash
# Banc grosobjets (Cantin 16/12 : « le trou noir, quand il est vraiment très gros, j'ai pu le prendre de hyper loin,
# limite à côté de la zone safe alors qu'il est situé zone 3 ou zone 4 ») : Features.HugeGrabNearFoot / …Dev,
# Shared/BigItemPrompt.GrabPoint, Weight.GrabBoxMaxSide. Trou noir mesuré dans la place DEV (ITM_Z5_TrouNoir, boîte
# 5,5 × 2,05 × 3,41 studs, ×160 à 10 000 kg : 880 × 328 × 545), tombé au sol en zone 3 (x = 430) : pris depuis le bord de
# la zone safe (x = 30) sur la base (rouge attendu), refusé avec l'interrupteur ; objets normaux et moyens (48 studs au
# plus) inchangés ; invite du client (BigItemPrompt.Attach, HugeItems.FollowPoint) ; passe coupée (DEV avec
# HugeGrabNearFootDev = false, PROD) = comme avant ; branchements des services et contrôleurs.
# Vrais modules de src/shared dans un faux arbre script/require (même faux monde que bigprompt-banc).
# Usage : bash run.sh <racine du dépôt>   VERBOSE=1 : sortie complète
set -u
H="$(cd "$(dirname "$0")" && pwd)"
ROOT="${1:-/c/StealAShop}"; ROOT="${ROOT%/src}"; SRC="$ROOT/src"
LUAU="$HOME/.rokit/bin/luau.exe"
T="$(mktemp -d)"
trap 'rm -rf "${T:?}"' EXIT
OUT="$T/grosobjets.luau"
{
	if [ "${VERBOSE:-}" = "1" ]; then echo "VERBOSE = true"; else echo "VERBOSE = false"; fi
	echo "SOURCES = {}"
	(cd "$SRC" && find shared -name '*.luau' | sort; printf '%s\n' client/Controllers/HeistController.luau client/Controllers/BatController.luau \
		client/Controllers/UnboxController.luau server/Services/StoreHeistService.luau server/Services/UnboxService.luau \
		server/Services/BatService.luau server/Services/PvPService.luau server/Services/CarryService.luau) | while read -r f; do
		printf 'SOURCES["%s"] = [==========[\n' "$f"; tr -d '\r' < "$SRC/$f"; printf '\n]==========]\n'
	done
	tr -d '\r' < "$H/tests.luau"
} > "$OUT"
out=$("$LUAU" "$(cygpath -w "$OUT")" 2>&1)
if [ "${VERBOSE:-}" = "1" ]; then printf '%s\n' "$out"; else printf '%s\n' "$out" | grep -E "ÉCHEC|ERREUR|error|Error" || true; fi
line=$(printf '%s\n' "$out" | grep -E "^banc grosobjets : [0-9]+ vérification\(s\), [0-9]+ échec\(s\)$" | tail -1)
if [ -z "$line" ]; then printf '%s\n' "$out" | tail -25; echo "banc grosobjets : arrêté avant la fin : 0 vérification(s), 1 échec(s)"; exit 1; fi
echo "$line"
f=$(printf '%s' "$line" | sed -E 's/.*, ([0-9]+) échec.*/\1/')
exit $((f > 0))
