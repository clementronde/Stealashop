#!/usr/bin/env bash
# Banc fourgonannonce (Cantin, 13/12 : « un texte qui apparaît pour l'armored van […] sauf qu'il n'apparaît pas ») :
# le vrai ArmoredVanService sur un faux monde (horloge, cycle jour/nuit qui change de phase, camions), Start joué pas à
# pas. Symptôme : l'annonce « The armored van drives through the corridor in 60 s! » part 60 s avant chaque départ à
# l'horaire, même quand le départ ne pourra pas se faire à l'heure (fin du jour, nuit, alerte, camion) ; le fourgon
# attend alors le jour suivant (50 s à 5 min 20 de retard). Interrupteur Features.ArmoredVanSpawnFix /
# ArmoredVanSpawnFixDev : passe « on » (l'annonce ne part que pour un départ qui se fera à l'heure), passes « dev »,
# et passe « off » (comme avant : annonce toujours).
#   bash run.sh [racine du dépôt]
set -u
H="$(cd "$(dirname "$0")" && pwd)"
ROOT="${1:-/c/StealAShop}"
ROOT="${ROOT%/src}"
SRC="$ROOT/src"
LUAU="$HOME/.rokit/bin/luau.exe"
NAME="banc fourgonannonce (annonce du fourgon blindé sans départ)"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
src() { printf 'local %s = [==========[\n' "$1"; tr -d '\r' < "$SRC/$2"; printf '\n]==========]\n'; }
OUT="$TMP/fourgonannonce.luau"
{
	src AV_SOURCE server/Services/ArmoredVanService.luau
	src AVCFG_SOURCE shared/Config/ArmoredVan.luau
	src FREEZE_SOURCE shared/Config/DeepFreeze.luau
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
