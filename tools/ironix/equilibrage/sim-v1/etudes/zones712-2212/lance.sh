#!/usr/bin/env bash
# Étude du 22/12 : zones 7 à 12 au simulateur sim-v1 (note : docs/claude/notes/2026-12-22_calage_zones_7_a_12.md).
#   bash tools/ironix/equilibrage/sim-v1/etudes/zones712-2212/lance.sh
# MODE : temps (défaut : zone par zone), revenu (revenu en fin de zone 6), secret (prototype « Secret de zone », vrais
#        modules), limites (2^53, formats, marche, classements).
# VALEURS : cale (défaut, valeurs calées) | plan (valeurs du plan de Clément du 21/12) | code (zone 7 telle que codée, seule).
# GRAINES (101) ; PROFIL (moyen | debutant) ; LUCK (table = ×N tiré, comme sim-v1 | p3 = Luck P3 du jeu) ; REUSSITES (3, sur 4) ;
# TRAJETS (mesures = distances réelles des zones 7 à 12 | toutes = des 12 zones | jeu = ReturnDistance) ;
# ORDRE (sim | armedabord : l'arme avant le tapis et le trail de l'étape) ; BONUS (3 = bonus de zone braquée ; 1 = aucun) ;
# EQUIPE (solo = zones 7 à 12 cassables seul | duo = règle de la zone 6) ; HEBDO (1 = une zone par semaine) ; DETAIL (1).
# DERNIERE (12) : dernière zone jouée. VALEURS_FICHIER : autre fichier de valeurs (calage.py).
# Ne modifie rien dans src/ : les zones 8 à 12 sont ajoutées en mémoire au texte des vrais modules (monde.luau).
set -eu
H="$(cd "$(dirname "$0")" && pwd)"
SIM="$(cd "$H/../.." && pwd)"
ROOT="$(cd "$SIM/../../../.." && pwd)"
LUAU="${LUAU:-$HOME/.rokit/bin/luau.exe}"
[ -x "$LUAU" ] || { echo "luau introuvable ($LUAU)" >&2; exit 2; }
TMP="$(mktemp -d)"; trap 'rm -rf "$TMP"' EXIT
S="$ROOT/src/shared"; OUT="$TMP/z.luau"
emit() { awk -v key="$1" '{ sub(/\r$/, ""); lines = lines $0 "\n" } END { printf "SOURCES[\"%s\"] = [==========[\n%s]==========]\n", key, lines }' "$2"; }
{
  echo "--!nocheck"; echo "SOURCES = {}"
  echo "OPTIONS = { Mode = \"${MODE:-temps}\", Valeurs = \"${VALEURS:-cale}\", Graines = ${GRAINES:-101}, Profil = \"${PROFIL:-moyen}\", Luck = \"${LUCK:-p3}\", Reussites = ${REUSSITES:-3}, Trajets = \"${TRAJETS:-mesures}\", Ordre = \"${ORDRE:-sim}\", Bonus = ${BONUS:-3}, Equipe = \"${EQUIPE:-solo}\", Hebdo = ${HEBDO:-0}, Detail = ${DETAIL:-0}, Derniere = ${DERNIERE:-12} }"
  for f in "$S"/Config/*.luau; do emit "Config/$(basename "$f" .luau)" "$f"; done
  for m in ItemWeight OpenLuck EconomyProfile Format LuckP3 ItemOdds ZoneBoxOdds; do emit "$m" "$S/$m.luau"; done
  for m in jeu joueur; do emit "Outil/$m" "$SIM/$m.luau"; done
  emit "Outil/valeurs" "${VALEURS_FICHIER:-$H/valeurs.luau}"; emit "Outil/monde" "$H/monde.luau"
  tr -d '\r' < "$ROOT/tools/ironix/commun/charge.luau"
  tr -d '\r' < "$H/rapport.luau"
} > "$OUT"
if [ -n "${ASSEMBLE:-}" ]; then cp "$OUT" "$ASSEMBLE"; exit 0; fi # calage.py : le texte assemblé, joué plusieurs fois
"$LUAU" "$(cygpath -w "$OUT")"
