#!/usr/bin/env bash
# sim-v1 : simulateur reproductible de l'économie candidate V1 (mode d'emploi : docs/claude/simulateur-v1.md).
#   bash tools/ironix/equilibrage/sim-v1/sim.sh                  temps de progression (101 parties)
#   MODE=cadeau bash tools/ironix/equilibrage/sim-v1/sim.sh      caisse « Épique ou mieux » reçue en zone 2
#   MODE=arme   bash tools/ironix/equilibrage/sim-v1/sim.sh      Shovel candidate contre la Crowbar
#   MODE=reperes bash tools/ironix/equilibrage/sim-v1/sim.sh     repères de la conversion des profils
#   MODE=tout   bash tools/ironix/equilibrage/sim-v1/sim.sh      tout
#   MODE=rythme bash ...                                         30 premières minutes, zones 2 à 6, braquages par zone (étude v2)
#   MODE=creux  bash ...                                         périodes creuses : ce qui les ouvre et les ferme (étude v3)
#   MODE=catalogue bash ...                                      prix du tapis, présentoirs, trails, armes, auras, arbre (étude v3)
# Variables : GRAINES (101), GRAINE (0 = graine médiane de la zone 6), ENV (v1 | dev | prod), PROFIL (moyen |
# chanceux | debutant), VITESSE (panneau | aucune), FORCE (panneau | chrono), CADEAU_ZONE (2), RACINE (autre dépôt).
# Comportement d'achat : ACHATS=indispensables (défaut : tapis, trails utiles, présentoirs, kits ; arbre et objet du tuto seulement
# dans les modes d'étude) ou ACHATS=armes (en plus, les armes intermédiaires dès qu'elles coûtent 5 min de revenu).
# Études (rythme, creux, catalogue) : VARIANTE (base | petite | ... | v5gb ; etudes/variantes-2026-12-12.luau). Tous les modes
# d'étude jouent en PROD (Env prod), avec l'arbre, l'objet du tuto et le profil de PROFIL.
# Étude v4 (12/12, L-810) : TUTO (tire | jeu), TUTO_ID (ItemId), TUTO_KG (kg), GUIDE (true : joueur guidé par l'objectif de
# la zone 2) ; variantes v6a, v6b, v6c. Note : docs/claude/notes/2026-12-12_equilibrage-debut-v4.md.
# Étude du 22/12 (L-977, L-979) : CADEAU_FIN (ItemId du cadeau de fin de tuto) exposé CADEAU_FIN_S s (200) après l'objet du
# tuto ; SEUIL_Z2 (Speed du panneau de la zone 2, 0 = celle du jeu).
# Étude du 22/12, seuils (L-995 ; agents-rapport/seuils-2212.md), MODE=rythme : SEUIL_Z3 et SEUIL_Z4 (Speed des panneaux, 0 = celles
# du jeu) ; KIT_Z3 (prix total de l'arme et de l'aura fusionnée de la zone 3, 0 = celui du jeu) ; DECOUVERTE ("150,1000,…" : Speed
# donnée à la première rareté rapportée de chaque zone, une fois par couple ; vide = rien) ;
# PART_VOL (0 = celle du profil, 0,25) : part du temps passée à voler plutôt qu'au tapis.
# HEURE=true : chaque partie commence à une heure différente du cycle jour / nuit (sinon toutes au lever du jour).
# Il ne modifie rien : il assemble les vraies sources (src/shared/Config/*, ItemWeight, OpenLuck, EconomyProfile,
# Format), le chargeur commun et les fichiers de ce dossier en un Luau temporaire, et l'exécute avec le luau de rokit.
set -eu
case "${ACHATS:-indispensables}" in indispensables | armes) ;; *) echo "ACHATS inconnu : ${ACHATS} (indispensables | armes)" >&2; exit 2 ;; esac
H="$(cd "$(dirname "$0")" && pwd)"
ROOT="${RACINE:-$(cd "$H/../../../.." && pwd)}"
LUAU="${LUAU:-$HOME/.rokit/bin/luau.exe}"
if [ ! -x "$LUAU" ]; then
  echo "luau introuvable ($LUAU) : installer rokit et luau, ou définir LUAU" >&2
  exit 2
fi
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
OUT="$TMP/sim.luau"
S="$ROOT/src/shared"
COMMIT="$(git -C "$ROOT" rev-parse --short HEAD 2>/dev/null || echo "?")"
SALE=""
if [ -n "$(git -C "$ROOT" status --porcelain -- src/shared 2>/dev/null)" ]; then SALE="src/shared modifié localement"; fi
emit() { # emit <clé> <fichier>
  awk -v key="$1" '{ sub(/\r$/, ""); lines = lines $0 "\n" } END { printf "SOURCES[\"%s\"] = [==========[\n%s]==========]\n", key, lines }' "$2"
}
{
  echo "--!nocheck"
  echo "SOURCES = {}"
  echo "OPTIONS = { Mode = \"${MODE:-temps}\", Graines = ${GRAINES:-101}, Graine = ${GRAINE:-0}, Env = \"${ENV:-v1}\", Profil = \"${PROFIL:-moyen}\", Vitesse = \"${VITESSE:-panneau}\", Force = \"${FORCE:-panneau}\", CadeauZone = ${CADEAU_ZONE:-2}, Achats = \"${ACHATS:-indispensables}\", Variante = \"${VARIANTE:-base}\", TutoMode = \"${TUTO:-tire}\", TutoId = \"${TUTO_ID:-}\", TutoKg = ${TUTO_KG:-0}, Guide = ${GUIDE:-false}, CadeauFin = \"${CADEAU_FIN:-}\", CadeauFinS = ${CADEAU_FIN_S:-200}, SeuilZ2 = ${SEUIL_Z2:-0}, SeuilZ3 = ${SEUIL_Z3:-0}, SeuilZ4 = ${SEUIL_Z4:-0}, PartVol = ${PART_VOL:-0}, Heure = ${HEURE:-false}, KitZ3 = ${KIT_Z3:-0}, Decouverte = { ${DECOUVERTE:-} }, Commit = \"$COMMIT\", Sale = \"$SALE\" }"
  for f in "$S"/Config/*.luau; do
    emit "Config/$(basename "$f" .luau)" "$f"
  done
  for m in ItemWeight OpenLuck EconomyProfile Format; do
    emit "$m" "$S/$m.luau"
  done
  for m in jeu joueur objectifs; do
    emit "Outil/$m" "$H/$m.luau"
  done
  tr -d '\r' < "$ROOT/tools/ironix/commun/charge.luau"
  case "${MODE:-temps}" in
    rythme) tr -d '\r' < "$H/etudes/variantes-2026-12-12.luau"; tr -d '\r' < "$H/rapport-rythme.luau" ;;
    creux | catalogue) tr -d '\r' < "$H/etudes/variantes-2026-12-12.luau"; tr -d '\r' < "$H/rapport-creux.luau" ;;
    *) tr -d '\r' < "${RAPPORT_LUAU:-$H/rapport.luau}" ;;
  esac
} > "$OUT"
winpath() { if command -v cygpath >/dev/null 2>&1; then cygpath -w "$1"; else echo "$1"; fi; }
"$LUAU" "$(winpath "$OUT")"
