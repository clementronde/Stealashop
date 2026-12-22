#!/usr/bin/env bash
# L-979 (22/12) : le panneau de la zone 2 dit-il vrai ? Fuite d'un porteur, magasin de zone 2 -> zone safe, avec les vrais
# Config/*, Guard/ChaseLaw et Guard/ChaseRamp (rampe-zone2.luau). Ne modifie rien.
#   bash tools/ironix/poursuite/rampe-zone2.sh            tableau (seuil du jeu)
#   SEUIL=3000 … | RAMPE=false … | AVANCE=8 PENTE=220 … | ZONE=3 SEUIL=300000 … | PING=150 … | VITESSES="{ 2900, 3000 }" … | RACINE=<autre dépôt> …
set -eu
H="$(cd "$(dirname "$0")" && pwd)"
ROOT="${RACINE:-$(cd "$H/../../.." && pwd)}"
LUAU="${LUAU:-$HOME/.rokit/bin/luau.exe}"
TMP="$(mktemp -d)"; trap 'rm -rf "$TMP"' EXIT
emit() { awk -v key="$1" '{ sub(/\r$/, ""); lines = lines $0 "\n" } END { printf "SOURCES[\"%s\"] = [==========[\n%s]==========]\n", key, lines }' "$2"; }
{
  echo "--!nocheck"; echo "SOURCES = {}"
  echo "OPTIONS = { Seuil = ${SEUIL:-0}, Rampe = ${RAMPE:-true}, Avance = ${AVANCE:-0}, Pente = ${PENTE:-0}, Zone = ${ZONE:-2}, Ping = ${PING:-50}, Vitesses = ${VITESSES:-nil} }"
  for f in "$ROOT"/src/shared/Config/*.luau; do emit "Config/$(basename "$f" .luau)" "$f"; done
  for m in ChaseLaw ChaseRamp; do emit "Guard/$m" "$ROOT/src/server/Services/Guard/$m.luau"; done
  tr -d '\r' < "$ROOT/tools/ironix/commun/charge.luau"
  tr -d '\r' < "$H/rampe-zone2.luau"
} > "$TMP/r.luau"
if command -v cygpath >/dev/null 2>&1; then "$LUAU" "$(cygpath -w "$TMP/r.luau")"; else "$LUAU" "$TMP/r.luau"; fi
