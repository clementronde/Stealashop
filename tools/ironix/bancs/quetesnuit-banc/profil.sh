#!/usr/bin/env bash
# Banc quetesnuit, scénario « profil » (appelé par run.sh) : vrais ProfileStore, DataService, PlayerTitleService, NightCycleService et
# NightQuestService sur le monde à plusieurs serveurs du banc ancienprofil. mut-profil<nom> : une règle cassée.
#   bash profil.sh <racine du dépôt> <scénario>
set -u
H="$(cd "$(dirname "$0")" && pwd)"
SRC="${1%/src}/src"; NAME="$2"
LUAU="${LUAU:-$HOME/.rokit/bin/luau.exe}"
T="$(mktemp -d)"; trap 'rm -rf "${T:?}"' EXIT
w() { if command -v cygpath >/dev/null 2>&1; then cygpath -w "$1"; else echo "$1"; fi; }
{
	echo "VERBOSE = $([ "${VERBOSE:-}" = 1 ] && echo true || echo false); BAVARD = false; SCENARIO = \"$NAME\"; SOURCES = { actuel = {} }"
	( cd "$SRC" && find shared server -name '*.luau' | grep -v legacy | sort ) | awk -v root="$SRC" '{ f = $0; k = f; sub(/^server\//, "", k); p = root "/" f; rs = RS; RS = "^$"; c = ""; getline c < p; close(p); RS = rs; gsub(/\r/, "", c); printf "SOURCES[\"actuel\"][\"%s\"] = [==========[\n%s\n]==========]\n", k, c }'
	cat "$H/../ancienprofil-banc/monde.luau" "$H/profil.luau" | tr -d '\r'
} > "$T/run.luau"
timeout 300 "$LUAU" "$(w "$T/run.luau")" 2>&1
