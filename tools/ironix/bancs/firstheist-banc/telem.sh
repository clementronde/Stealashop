#!/usr/bin/env bash
# Banc firstheist, partie TelemetryService (ToolBought, GetPlaySeconds) : faux Roblox minimal de telem.luau, vrais
# TelemetryService, Config/Telemetry, Config/Features, Config/DeepFreeze.
#   bash telem.sh <racine du dépôt>      VERBOSE=1 : lignes ok
set -u
ME="$(cd "$(dirname "$0")" && pwd)"
ROOT="${1:-/c/StealAShop}"
ROOT="${ROOT%/src}"
SRC="$ROOT/src"
LUAU="$HOME/.rokit/bin/luau.exe"
TMP="$(mktemp -d)"; trap 'rm -rf "$TMP"' EXIT
FILES="shared/Config/DeepFreeze.luau shared/Config/Features.luau shared/Config/Telemetry.luau server/Services/TelemetryService.luau"
OUT="$TMP/run.telem.luau"
{
	if [ "${VERBOSE:-}" = "1" ]; then echo "VERBOSE = true"; else echo "VERBOSE = false"; fi
	echo "SOURCES = {}"
	(cd "$SRC" && ls $FILES) | awk -v root="$SRC" '{ f = $0; p = root "/" f; rs = RS; RS = "^$"; c = ""; getline c < p; close(p); RS = rs; gsub(/\r/, "", c); printf "SOURCES[\"%s\"] = [==========[\n%s\n]==========]\n", f, c }'
	cat "$ME/telem.luau"
} > "$OUT"
out=$("$LUAU" "$(cygpath -w "$OUT")" 2>&1)
if [ "${VERBOSE:-}" = "1" ]; then printf '%s\n' "$out"; else printf '%s\n' "$out" | grep -E "ÉCHEC|ERREUR|error" | head -20; fi
line=$(printf '%s\n' "$out" | grep -E "^scénario firstheist-telem : [0-9]+ vérification\(s\), [0-9]+ échec\(s\)$" | tail -1)
if [ -z "$line" ]; then printf '%s\n' "$out" | tail -20; echo "  telem : 0 contrôles, 1 raté(s)"; exit 1; fi
c=$(printf '%s' "$line" | sed -E 's/.* : ([0-9]+) vérification.*/\1/'); f=$(printf '%s' "$line" | sed -E 's/.*, ([0-9]+) échec.*/\1/')
echo "  telem : $c contrôles, $f raté(s)"
exit $((f > 0))
