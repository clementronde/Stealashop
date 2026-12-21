#!/usr/bin/env bash
# Banc carryzoom (Cantin 21/12 ; Features.CarryZoom / CarryZoomDev) : dézoom selon l'objet porté. Vrais fichiers
# Shared/CarryZoom, Config/Camera et CarryZoomController (faux Roblox minimal). Attentes en littéraux.
#   bash run.sh [racine du dépôt]      KEEP=1 : garder le fichier assemblé
set -u
H="$(cd "$(dirname "$0")" && pwd)"
ROOT="${1:-/c/StealAShop}"
ROOT="${ROOT%/src}"
SRC="$ROOT/src"
LUAU="$HOME/.rokit/bin/luau.exe"
NAME="banc carryzoom"
if [ ! -f "$SRC/shared/CarryZoom.luau" ]; then
	echo "$NAME : SAUTÉ (arbre sans CarryZoom), 0 vérification(s), 0 échec(s)"
	exit 0
fi
T="$(mktemp -d)"
trap '[ -n "${KEEP:-}" ] || rm -rf "$T"' EXIT
[ -n "${KEEP:-}" ] && echo "dossier gardé : $T"
body() { tr -d '\r' < "$1" | sed '1{/^--!strict/d}' | sed -E 's/^export type/type/'; }
{
	printf 'local LOGIC = (function()\n'; body "$SRC/shared/CarryZoom.luau"; printf '\nend)()\n'
	printf 'local CAMERA = (function()\nlocal script = { Parent = { DeepFreeze = "DeepFreeze" } }\nlocal require = function() return function(t) return t end end\n'
	body "$SRC/shared/Config/Camera.luau"; printf '\nend)()\n'
	printf 'local function CONTROLLER(game, require, script, Enum, workspace_)\nlocal Workspace = workspace_\n'
	body "$SRC/client/Controllers/CarryZoomController.luau" | sed '/^local Workspace = game:GetService/d'
	printf '\nend\n'
	tr -d '\r' < "$H/tests.luau"
} > "$T/carryzoom.luau"
out=$("$LUAU" "$(cygpath -w "$T/carryzoom.luau")" 2>&1)
line=$(printf '%s\n' "$out" | grep -E "^banc carryzoom : [0-9]+ vérification\(s\), [0-9]+ échec\(s\)$" | tail -1)
if [ -z "$line" ]; then
	printf '%s\n' "$out" | tail -25
	echo "$NAME : arrêté avant la fin (erreur ci-dessus), 0 vérification(s), 1 échec(s)"
	exit 1
fi
printf '%s\n' "$out" | grep -E "ÉCHEC|ERREUR" || true
echo "$line"
f=$(printf '%s' "$line" | sed -E 's/.*, ([0-9]+) échec.*/\1/')
[ "$f" = "0" ]
