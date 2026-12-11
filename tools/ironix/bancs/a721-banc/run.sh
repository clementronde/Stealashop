#!/usr/bin/env bash
# Banc a721 (10/12, L-721 : compte à rebours de la prochaine zone ; 11/12 : date par défaut = prochaine MAJ). Vrais Shared/NextZoneCountdown, Config/NextZone, Config/Codes, Config/LiveEvents,
# NextZoneController, NextZoneService (via loadstring) et lecture du contrat ; faux Roblox minimal (tests.luau).
# Usage : bash run.sh <racine du dépôt>
set -u
H="$(cd "$(dirname "$0")" && pwd)"
ROOT="${1:-/c/StealAShop}"
ROOT="${ROOT%/src}"
LUAU="$HOME/.rokit/bin/luau.exe"
OUT="$(mktemp -d)/a721.luau"
{
	echo "SOURCES = {}"
	for f in shared/Config/NextZone.luau shared/NextZoneCountdown.luau client/Controllers/NextZoneController.luau server/Services/NextZoneService.luau shared/Contract/Models.luau shared/Config/Features.luau shared/Config/Codes.luau shared/Config/LiveEvents.luau; do
		printf 'SOURCES["src/%s"] = [==========[\n' "$f"
		tr -d '\r' < "$ROOT/src/$f"
		printf '\n]==========]\n'
	done
	tr -d '\r' < "$H/tests.luau"
} > "$OUT"
out=$("$LUAU" "$(cygpath -w "$OUT")" 2>&1)
printf '%s\n' "$out" | grep -E "ÉCHEC|ERREUR|error|Error" || true
line=$(printf '%s\n' "$out" | grep -E "^banc a721 : [0-9]+ vérification\(s\), [0-9]+ échec\(s\)$" | tail -1)
if [ -z "$line" ]; then printf '%s\n' "$out" | tail -25; echo "banc a721 : arrêté avant la fin"; exit 1; fi
echo "$line"
f=$(printf '%s' "$line" | sed -E 's/.*, ([0-9]+) échec.*/\1/')
exit $((f > 0))
