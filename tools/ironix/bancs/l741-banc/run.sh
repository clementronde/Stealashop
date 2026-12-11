#!/usr/bin/env bash
# Banc l741 (11/12, L-741 / L-394 : titres au-dessus de la tête). Vrais Config/Titles et PlayerTitleService (via
# loadstring), lecture de Net/Definitions, Features, DataService et Contract/UI ; faux Roblox minimal (tests.luau).
# Usage : bash run.sh <racine du dépôt>
set -u
H="$(cd "$(dirname "$0")" && pwd)"
ROOT="${1:-/c/StealAShop}"
ROOT="${ROOT%/src}"
LUAU="$HOME/.rokit/bin/luau.exe"
OUT="$(mktemp -d)/l741.luau"
{
	echo "SOURCES = {}"
	for f in shared/Config/Titles.luau server/Services/PlayerTitleService.luau shared/Net/Definitions.luau shared/Config/Features.luau server/Services/DataService.luau shared/Contract/UI.luau client/Controllers/InventoryController.luau client/Controllers/PlayerTitleController.luau; do
		printf 'SOURCES["src/%s"] = [==========[\n' "$f"
		tr -d '\r' < "$ROOT/src/$f"
		printf '\n]==========]\n'
	done
	tr -d '\r' < "$H/tests.luau"
} > "$OUT"
out=$("$LUAU" "$(cygpath -w "$OUT")" 2>&1)
printf '%s\n' "$out" | grep -E "ÉCHEC|ERREUR|error|Error" || true
line=$(printf '%s\n' "$out" | grep -E "^banc l741 : [0-9]+ vérification\(s\), [0-9]+ échec\(s\)$" | tail -1)
if [ -z "$line" ]; then printf '%s\n' "$out" | tail -25; echo "banc l741 : arrêté avant la fin"; exit 1; fi
echo "$line"
f=$(printf '%s' "$line" | sed -E 's/.*, ([0-9]+) échec.*/\1/')
exit $((f > 0))
