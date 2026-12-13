#!/usr/bin/env bash
# Banc fourgon1412 (Cantin, Play DEV du 14/12, map courte L-873) : le vrai ArmoredVanService (faux arbre : fonctions
# RoutePoints, ProgressText, StepAttributes), le vrai Shared/VanRoute et le vrai ArmoredVanController (faux Roblox : un
# fourgon, sa jauge, WindowHit capté, horloge simulée). Attentes en littéraux : positions mesurées dans le DEV par MCP
# (lecture seule, 13/12 : ZoneGate_1 à _6 à x 30,4 / 138,2 / 328,2 / 553,2 / 783,2 / 1 033,2 ; NextZoneWall x 1 292,79 ;
# ENV_Event_ArmoredVan : boîte de 32,245 de long, centre à z -0,3725 du pivot). Interrupteurs VanRouteEnd,
# VanGaugeDecimals, VanTooWeak : passes « on », « dev » (jeu DEV ou non) et « off » (coupé = comme avant).
#   bash run.sh [racine du dépôt]
set -u
H="$(cd "$(dirname "$0")" && pwd)"
ROOT="${1:-/c/StealAShop}"
ROOT="${ROOT%/src}"
SRC="$ROOT/src"
LUAU="$HOME/.rokit/bin/luau.exe"
NAME="banc fourgon1412 (trajet jusqu au bout de la zone 6, jauge à décimales, message TOO WEAK)"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
src() { printf 'local %s = [==========[\n' "$1"; tr -d '\r' < "$SRC/$2"; printf '\n]==========]\n'; }
OUT="$TMP/fourgon1412.luau"
{
	src AV_SOURCE server/Services/ArmoredVanService.luau
	src ROUTE_SOURCE shared/VanRoute.luau
	src CTRL_SOURCE client/Controllers/ArmoredVanController.luau
	src CD_SOURCE shared/VanCountdown.luau
	src AVCFG_SOURCE shared/Config/ArmoredVan.luau
	src FREEZE_SOURCE shared/Config/DeepFreeze.luau
	src FEATURES_SOURCE shared/Config/Features.luau
	cat "$H/tests.luau"
} > "$OUT"
out="$("$LUAU" "$(cygpath -w "$OUT")" 2>&1)"
printf '%s\n' "$out" | grep -E "ÉCHEC|ERREUR|rror" || true
[ "${VERBOSE:-}" = "1" ] && printf '%s\n' "$out"
line=$(printf '%s\n' "$out" | grep -E "^[0-9]+ vérification\(s\), [0-9]+ échec\(s\)$" | tail -1)
if [ -z "$line" ]; then
	printf '%s\n' "$out" | tail -20
	echo "$NAME : arrêté avant la fin, 0 vérification(s), 1 échec(s)"; exit 1
fi
echo "$NAME : $line"
case "$line" in *", 0 échec(s)") exit 0 ;; *) exit 1 ;; esac
