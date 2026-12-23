#!/usr/bin/env bash
# Étude du 23/12 (L-1023, Features.EventActions) : ce que rapportent les caisses de DISCO et de METEOR SHOWER à un débutant, un joueur
# de zone 3 et un joueur de zone 6. Vraies valeurs de src/ (jeu DEV, zone 7 ouverte), tirage d'une caisse de rayon d'événement
# (StoreHeistService : rareté de la caisse au moins, Luck P3). Rien de src/ n'est modifié.
#   bash tools/ironix/equilibrage/sim-v1/etudes/abuseaction-2312/lance.sh
# EXACTE (true | false ; défaut : ExactRarity de Config/EventActions) ; CAISSES (défaut : le nombre de vagues de Config/EventActions) ; GRAINES (101) ; TIRAGES (20000).
set -eu
H="$(cd "$(dirname "$0")" && pwd)"; SIM="$(cd "$H/../.." && pwd)"; ROOT="$(cd "$SIM/../../../.." && pwd)"
LUAU="${LUAU:-$HOME/.rokit/bin/luau.exe}"
TMP="$(mktemp -d)"; trap 'rm -rf "$TMP"' EXIT
S="$ROOT/src/shared"; OUT="$TMP/z.luau"
emit() { awk -v key="$1" '{ sub(/\r$/, ""); lines = lines $0 "\n" } END { printf "SOURCES[\"%s\"] = [==========[\n%s]==========]\n", key, lines }' "$2"; }
{
	echo "--!nocheck"; echo "SOURCES = {}"
	echo "OPTIONS = { Graines = ${GRAINES:-101}, Caisses = ${CAISSES:-0}, Tirages = ${TIRAGES:-20000}, Exacte = ${EXACTE:-nil} }"
	for f in "$S"/Config/*.luau; do emit "Config/$(basename "$f" .luau)" "$f"; done
	for m in ItemWeight OpenLuck EconomyProfile Format LuckP3 ItemOdds ZoneBoxOdds; do emit "$m" "$S/$m.luau"; done
	for m in jeu joueur; do emit "Outil/$m" "$SIM/$m.luau"; done
	emit "Outil/monde" "$H/../zones712-2212/monde.luau"
	tr -d '\r' < "$ROOT/tools/ironix/commun/charge.luau"
	tr -d '\r' < "$H/rapport.luau"
} > "$OUT"
"$LUAU" "$(cygpath -w "$OUT")"
