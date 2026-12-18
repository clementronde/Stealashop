#!/usr/bin/env bash
# Banc poseauto (Cantin 18/12 : « quand une personne va cliquer, l'objet va automatiquement se mettre sur le sol, à l'étage
# du bas, et il y aura toujours de la place pour un item » ; Features.AutoFloorPlace / AutoFloorPlaceDev) : le vrai
# src/shared/AutoFloorSpot.luau et le vrai src/shared/Config/Unbox.luau, chargés tels quels (loadstring), sur le gabarit
# relevé dans la place (fixture.luau : les 6 parcelles réelles et la boutique complète). Attentes en littéraux (tests.luau).
# Passe « dedans » (correctif du 18/12 : seulement dans sa boutique) : dedans.sh, jouée à la suite (vrais InventoryController
# et UnboxService) ; MUTANT=garde ne joue qu'elle (garde retirée, doit rougir). Copie d'avant : run.sh.avant-dedans.
# Passe coupée : poseauto-banc/coupe.sh (clicpose et etagepose sur une copie où AutoFloorPlace est coupé).
# Mutants : MUTANT=occupe (objets déjà posés ignorés) ou MUTANT=presentoir (places des présentoirs ignorées) bash run.sh
# <dépôt> joue le banc sur une copie du module ainsi cassée (il doit rougir).
# Entrée du lanceur :  "poseauto:$REPO/tools/ironix/bancs/poseauto-banc/run.sh:$REPO"
#   bash run.sh [racine du dépôt]   VERBOSE=1 : chaque vérification
set -u
H="$(cd "$(dirname "$0")" && pwd)"
ROOT="${1:-/c/StealAShop}"
ROOT="${ROOT%/src}"
SRC="$ROOT/src"
LUAU="$HOME/.rokit/bin/luau.exe"
LABEL="banc poseauto (pose automatique au rez-de-chaussée, AutoFloorPlace)"
if [ ! -f "$SRC/shared/AutoFloorSpot.luau" ]; then
	echo "$LABEL : SAUTÉ, Shared/AutoFloorSpot pas encore fusionné : 0 vérification(s), 0 échec(s)"
	exit 0
fi
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
MODULE="$TMP/AutoFloorSpot.luau"
tr -d '\r' < "$SRC/shared/AutoFloorSpot.luau" > "$MODULE"
case "${MUTANT:-}" in
	"") ;;
	garde) exec bash "$H/dedans.sh" "$ROOT" ;;
	occupe)
		perl -0pi -e 's/occ\[\(j - 1\) \* cols \+ i\] = 1/occ[(j - 1) * cols + i] = 0/' "$MODULE"
		grep -qF "occ[(j - 1) * cols + i] = 0" "$MODULE" || { echo "$LABEL : mutant non appliqué : 0 vérification(s), 1 échec(s)"; exit 1; }
		LABEL="$LABEL [MUTANT : objets posés ignorés]" ;;
	presentoir)
		perl -0pi -e 's/if sy < params\.ClearHeight then/if false then/' "$MODULE"
		grep -qF "if false then" "$MODULE" || { echo "$LABEL : mutant non appliqué : 0 vérification(s), 1 échec(s)"; exit 1; }
		LABEL="$LABEL [MUTANT : présentoirs ignorés]" ;;
	*) echo "$LABEL : MUTANT inconnu (occupe, presentoir, garde) : 0 vérification(s), 1 échec(s)"; exit 1 ;;
esac
OUT="$TMP/poseauto.luau"
{
	echo "--!nocheck"
	if [ "${VERBOSE:-}" = "1" ]; then echo "VERBOSE = true"; fi
	cat <<'EOF'
-- Faux Roblox minimal : Vector3.new, require des deux modules par leurs faux chemins.
Vector3 = { new = function(x, y, z) return { X = x, Y = y, Z = z } end }
local DEEPFREEZE, UNBOX = {}, {}
script = { Parent = { DeepFreeze = DEEPFREEZE, Config = { Unbox = UNBOX } } }
local loaded = {}
local SOURCES = {}
EOF
	printf 'SOURCES.Unbox = [==========[\n'; tr -d '\r' < "$SRC/shared/Config/Unbox.luau"; printf '\n]==========]\n'
	printf 'SOURCES.Auto = [==========[\n'; cat "$MODULE"; printf '\n]==========]\n'
	cat <<'EOF'
local realRequire = require
require = function(target)
	if target == DEEPFREEZE then
		return function(t) return t end
	elseif target == UNBOX then
		if loaded.Unbox == nil then
			loaded.Unbox = assert(loadstring(SOURCES.Unbox, "Config/Unbox"))()
		end
		return loaded.Unbox
	end
	return realRequire(target)
end
AutoFloorSpot = assert(loadstring(SOURCES.Auto, "Shared/AutoFloorSpot"))()
EOF
	tr -d '\r' < "$H/fixture.luau"
	tr -d '\r' < "$H/tests.luau"
} > "$OUT"
out=$("$LUAU" "$(cygpath -w "$OUT" 2>/dev/null || echo "$OUT")" 2>&1)
line=$(printf '%s\n' "$out" | grep -oE "[0-9]+ vérification\(s\), [0-9]+ échec\(s\)$" | tail -1)
if [ -z "$line" ]; then
	printf '%s\n' "$out" | tail -25
	echo "$LABEL : arrêté avant la fin (erreur ci-dessus) : 0 vérification(s), 1 échec(s)"
	exit 1
fi
if [ "${VERBOSE:-}" = "1" ]; then printf '%s\n' "$out"; else printf '%s\n' "$out" | grep -E "ÉCHEC|ERREUR" | head -40 || true; fi
c=$(printf '%s' "$line" | sed -E 's/^([0-9]+) vérif.*/\1/')
f=$(printf '%s' "$line" | sed -E 's/.*, ([0-9]+) échec.*/\1/')
echo "  module : $line"
if [ -z "${MUTANT:-}" ]; then
	d=$(bash "$H/dedans.sh" "$ROOT" 2>&1)
	printf '%s\n' "$d" | grep -E "ÉCHEC|ERREUR|arrêté" | head -40 || true
	dl=$(printf '%s\n' "$d" | grep -oE "[0-9]+ vérification\(s\), [0-9]+ échec\(s\)$" | tail -1)
	if [ -z "$dl" ]; then dl="0 vérification(s), 1 échec(s)"; fi
	echo "  dedans : $dl"
	c=$((c + $(printf '%s' "$dl" | sed -E 's/^([0-9]+) vérif.*/\1/')))
	f=$((f + $(printf '%s' "$dl" | sed -E 's/.*, ([0-9]+) échec.*/\1/')))
fi
echo "$LABEL : $c vérification(s), $f échec(s)"
exit $((f > 0))
