#!/usr/bin/env bash
# Étude du 23/12 (L-1021, Features.NewPlayerLuck) : chance cachée des nouveaux joueurs. Vrais modules de src/ (Config, LuckP3, ItemWeight),
# joueur de sim-v1 ; seul J.Colis (tirage d'un colis volé) est remplacé en mémoire par le tirage d'aujourd'hui, Luck P3.
#   bash tools/ironix/equilibrage/sim-v1/etudes/chancenouveau-2312/lance.sh     GRAINES (401)
set -eu
H="$(cd "$(dirname "$0")" && pwd)"; SIM="$(cd "$H/../.." && pwd)"; ROOT="$(cd "$SIM/../../../.." && pwd)"
LUAU="${LUAU:-$HOME/.rokit/bin/luau.exe}"
TMP="$(mktemp -d)"; trap 'rm -rf "$TMP"' EXIT
S="$ROOT/src/shared"; OUT="$TMP/z.luau"
emit() { awk -v key="$1" '{ sub(/\r$/, ""); lines = lines $0 "\n" } END { printf "SOURCES[\"%s\"] = [==========[\n%s]==========]\n", key, lines }' "$2"; }
# J.Colis reçoit l'heure où le colis s'ouvre : départ + la moitié du trajet.
tr -d '\r' < "$SIM/joueur.luau" | sed 's/J\.Colis(zone, colis, p\.Chance)/J.Colis(zone, colis, p.Chance, s.t + 0.5 * p.Flanerie * (p.Trip or 1) * tripSeconds(zone, 1))/' > "$TMP/joueur.luau"
[ "$(grep -c '0.5 \* p.Flanerie' "$TMP/joueur.luau")" = 1 ] || { echo "retouche J.Colis non appliquée" >&2; exit 2; }
{
	echo "--!nocheck"; echo "SOURCES = {}"; echo "OPTIONS = { Graines = ${GRAINES:-401} }"
	for f in "$S"/Config/*.luau; do emit "Config/$(basename "$f" .luau)" "$f"; done
	for m in ItemWeight OpenLuck EconomyProfile Format LuckP3; do emit "$m" "$S/$m.luau"; done
	emit "Outil/jeu" "$SIM/jeu.luau"; emit "Outil/joueur" "$TMP/joueur.luau"
	tr -d '\r' < "$ROOT/tools/ironix/commun/charge.luau"
	tr -d '\r' < "$H/rapport.luau"
} > "$OUT"
"$LUAU" "$(cygpath -w "$OUT")"
