#!/usr/bin/env bash
# Étude du 22/12 au soir : heures d'arrivée dans les zones 7 à 12 sans le bonus × 3 par zone braquée (retiré par Cantin), selon les
# gains des tapis 26 à 31. Vraies valeurs de src/ (Features.Zone7 à Zone12 allumés en mémoire) ; seules les armes des zones 8 à 12,
# pas encore dans Config, sont ajoutées en mémoire (note 2026-12-22_calage_zones_7_a_12.md). Même joueur que zones712-2212.
#   bash tools/ironix/equilibrage/sim-v1/etudes/tapis-2212/lance.sh
# GAINS : src (défaut, Config/Upgrades) | double (× 2 par niveau) | "600e6, 3.6e9, …" (6 nombres) ; BONUS (1 ; 3 = l'ancien bonus) ;
# GRAINES (101) ; PROFIL (moyen | debutant).
set -eu
H="$(cd "$(dirname "$0")" && pwd)"; SIM="$(cd "$H/../.." && pwd)"; ROOT="$(cd "$SIM/../../../.." && pwd)"
LUAU="${LUAU:-$HOME/.rokit/bin/luau.exe}"
TMP="$(mktemp -d)"; trap 'rm -rf "$TMP"' EXIT
S="$ROOT/src/shared"; OUT="$TMP/z.luau"
emit() { awk -v key="$1" '{ sub(/\r$/, ""); lines = lines $0 "\n" } END { printf "SOURCES[\"%s\"] = [==========[\n%s]==========]\n", key, lines }' "$2"; }
{
	echo "--!nocheck"; echo "SOURCES = {}"
	echo "OPTIONS = { Graines = ${GRAINES:-101}, Profil = \"${PROFIL:-moyen}\", Bonus = ${BONUS:-1}, Gains = \"${GAINS:-src}\" }"
	for f in "$S"/Config/*.luau; do emit "Config/$(basename "$f" .luau)" "$f"; done
	for m in ItemWeight OpenLuck EconomyProfile Format LuckP3 ItemOdds ZoneBoxOdds; do emit "$m" "$S/$m.luau"; done
	for m in jeu joueur; do emit "Outil/$m" "$SIM/$m.luau"; done
	emit "Outil/monde" "$H/../zones712-2212/monde.luau"
	tr -d '\r' < "$ROOT/tools/ironix/commun/charge.luau"
	tr -d '\r' < "$H/rapport.luau"
} > "$OUT"
"$LUAU" "$(cygpath -w "$OUT")"
