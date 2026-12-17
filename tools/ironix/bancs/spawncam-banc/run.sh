#!/usr/bin/env bash
# Banc spawncam (L-956, Clément 17/12 ; Features.TutorialSpawnCamera et TutorialSpawnCameraDev) : à l'apparition du tuto,
# la caméra regarde vers la vitrine visée. Partie pure : SpawnCameraController.Aim (vrai fichier, faux Roblox minimal) et
# branchements lus dans les sources (attribut TutorialSpawnLook posé par TutorialService, interrupteurs, contrat).
# Attentes en littéraux. Arbre sans TutorialSpawnCamera : « SAUTÉ ».
#   bash run.sh [racine du dépôt]      VERBOSE=1 : sortie complète ; KEEP=1 : garder le fichier assemblé
set -u
H="$(cd "$(dirname "$0")" && pwd)"
ROOT="${1:-/c/StealAShop}"
ROOT="${ROOT%/src}"
SRC="$ROOT/src"
LUAU="$HOME/.rokit/bin/luau.exe"
NAME="banc spawncam"
if ! grep -q "TutorialSpawnCamera = " "$SRC/shared/Config/Features.luau" 2>/dev/null; then
	echo "$NAME : SAUTÉ (arbre d'avant L-956), 0 vérification(s), 0 échec(s)"
	exit 0
fi
T="$(mktemp -d)"
trap '[ -n "${KEEP:-}" ] || rm -rf "$T"' EXIT
[ -n "${KEEP:-}" ] && echo "dossier gardé : $T"
{
	if [ "${VERBOSE:-}" = "1" ]; then echo "VERBOSE = true"; else echo "VERBOSE = false"; fi
	echo "SOURCES = {}"
	for f in shared/Config/Features.luau shared/Contract/Attributes.luau server/Services/TutorialService.luau client/Controllers/SpawnCameraController.luau; do
		printf 'SOURCES["%s"] = [==========[\n' "$f"
		tr -d '\r' < "$SRC/$f"
		printf '\n]==========]\n'
	done
	cat <<'EOF'
-- Faux Roblox minimal : Vector3 (opérations utilisées par Aim), services jamais appelés au chargement.
local V3 = {}
V3.__index = V3
local function vec(x: number, y: number, z: number): any
	return setmetatable({ X = x, Y = y, Z = z }, V3)
end
V3.__add = function(a, b) return vec(a.X + b.X, a.Y + b.Y, a.Z + b.Z) end
V3.__sub = function(a, b) return vec(a.X - b.X, a.Y - b.Y, a.Z - b.Z) end
V3.__mul = function(a, b)
	if type(a) == "number" then return vec(b.X * a, b.Y * a, b.Z * a) end
	return vec(a.X * b, a.Y * b, a.Z * b)
end
V3.__index = function(v, key)
	if key == "Magnitude" then return math.sqrt(v.X * v.X + v.Y * v.Y + v.Z * v.Z) end
	if key == "Unit" then
		local m = math.sqrt(v.X * v.X + v.Y * v.Y + v.Z * v.Z)
		return vec(v.X / m, v.Y / m, v.Z / m)
	end
	return nil
end
Vector3 = { new = vec }
local fakeChild = setmetatable({}, { __index = function(self, key)
	if key == "WaitForChild" then return function() return self end end
	return nil
end })
game = { GetService = function() return fakeChild end }
EOF
	printf 'CONTROLLER = function()\n'
	tr -d '\r' < "$SRC/client/Controllers/SpawnCameraController.luau" | sed '1d'
	printf '\nend\n'
	tr -d '\r' < "$H/tests.luau"
} > "$T/spawncam.luau"
out=$("$LUAU" "$(cygpath -w "$T/spawncam.luau")" 2>&1)
line=$(printf '%s\n' "$out" | grep -E "^banc spawncam : [0-9]+ vérification\(s\), [0-9]+ échec\(s\)$" | tail -1)
if [ -z "$line" ]; then
	printf '%s\n' "$out" | tail -25
	echo "$NAME : arrêté avant la fin (erreur ci-dessus), 0 vérification(s), 1 échec(s)"
	exit 1
fi
if [ "${VERBOSE:-}" = "1" ]; then printf '%s\n' "$out"; else printf '%s\n' "$out" | grep -E "ÉCHEC|ERREUR" || true; fi
echo "$line"
f=$(printf '%s' "$line" | sed -E 's/.*, ([0-9]+) échec.*/\1/')
[ "$f" = "0" ]
