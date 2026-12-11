#!/usr/bin/env bash
# Banc hors Studio (Cantin 11/12) : vitre revenue d'une boutique de joueur traversable en sortant (Features.ShopGlassExitThrough,
# Shared/ShopGlassExit, ShopGlassExitController, sorties de PvPService), sur le faux Roblox du banc a11.
#   bash run.sh [racine du depot]
set -eu
H="$(cd "$(dirname "$0")" && pwd)"
ROOT="${1:-/c/StealAShop}"; ROOT="${ROOT%/src}"
SRC="$ROOT/src"
A11="$H/../notes/a11-carry-bench"
: "${R1_D:=$(d="${R1_RUN:-${TMPDIR:-/tmp}/r1-bancs}"; mkdir -p "$d" && mktemp -d "$d/b.XXXXXX")}"; OUT="$R1_D/run.luau"
{
  cat "$A11/fake.luau"
  (cd "$SRC" && find shared server/Services client -name '*.luau' | sort) | awk -v root="$SRC" '{ f = $0; p = root "/" f; rs = RS; RS = "^$"; c = ""; getline c < p; close(p); RS = rs; gsub(/\r/, "", c); printf "SOURCES[\"%s\"] = [==========[\n%s\n]==========]\n", f, c }'
  cat "$H/tests.luau"
} > "$OUT"
"$HOME/.rokit/bin/luau.exe" "$(cygpath -w "$OUT")"
