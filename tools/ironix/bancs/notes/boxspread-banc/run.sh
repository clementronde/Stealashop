#!/usr/bin/env bash
# Banc boxspread (Cantin 11/12) : colis au sol du camion et du fourgon blindé espacés au moins 3 fois plus qu'avant.
#   bash run.sh [racine du dépôt]
set -u
H="$(cd "$(dirname "$0")" && pwd)"
ROOT="${1:-/c/StealAShop}"; ROOT="${ROOT%/src}"; SRC="$ROOT/src"
LUAU="$HOME/.rokit/bin/luau.exe"
NAME="banc boxspread (colis espacés x3)"
TMP="$(mktemp -d)"; trap 'rm -rf "$TMP"' EXIT
src() { printf 'local %s = [==========[\n' "$1"; tr -d '\r' < "$SRC/$2"; printf '\n]==========]\n'; }
{ src AVCFG_SOURCE shared/Config/ArmoredVan.luau; src TRUCK_SOURCE shared/Config/TruckEvent.luau
  src FREEZE_SOURCE shared/Config/DeepFreeze.luau; cat "$H/tests.luau"; } > "$TMP/b.luau"
out="$("$LUAU" "$(cygpath -w "$TMP/b.luau")" 2>&1)"
printf '%s\n' "$out" | grep -E "ÉCHEC|rror" || true
line=$(printf '%s\n' "$out" | grep -E "^[0-9]+ vérification\(s\), [0-9]+ échec\(s\)$" | tail -1)
[ -z "$line" ] && { printf '%s\n' "$out" | tail -20; echo "$NAME : arrêté, 0 vérification(s), 1 échec(s)"; exit 1; }
echo "$NAME : $line"
case "$line" in *", 0 échec(s)") exit 0 ;; *) exit 1 ;; esac
