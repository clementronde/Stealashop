#!/usr/bin/env bash
# Archive du simulateur d'a513 v2 (27/11), celui qui a donné les temps 9 min, 41 min, 1 h 51, 6 h 34, 22 h 31 du
# joueur moyen (101 parties, médianes). Retrouvé le 01/12 dans le dossier de travail de la session a513 ; fichiers
# recopiés tels quels (seul ajout : la ligne DISPERSION de rapport_a497.luau). rapport_bt.luau est celui du dossier
# parent (identique). Comment il a été lancé (run1.sh d'a513) : REGLE=1 KITAPRES=1 COURT=1 ACHATS=1 ADD=1, A513_W = true,
# sur une copie de src/shared où catalogue v3 et poids V2 sont forcés, Offline.Rate = 0,5 et MaxHours = 2.
#
#   bash tools/ironix/equilibrage/sim-v1/historique/a513.sh 9d1c4fde     les sources d'a513 v2 : 22 h 31
#   bash tools/ironix/equilibrage/sim-v1/historique/a513.sh HEAD         les sources d'aujourd'hui
#   TAPBONUS=0.5 bash …/a513.sh HEAD                                     diagnostic : TapBonus d'avant le 28/11
#   GRAINES=303 bash …/a513.sh HEAD                                      plus de parties (défaut 101, graines 1 à N)
# Il ne modifie rien : src/shared du commit est extrait dans un dossier temporaire.
set -eu
H="$(cd "$(dirname "$0")" && pwd)"
ROOT="$(cd "$H/../../../../.." && pwd)"
REV="${1:?commit (ex. 9d1c4fde ou HEAD)}"
LUAU="${LUAU:-$HOME/.rokit/bin/luau.exe}"
TMP="$(mktemp -d)"
trap 'rm -rf "${TMP:?}"' EXIT
git -C "$ROOT" archive "$REV" src/shared | tar -x -C "$TMP"
C="$TMP/src/shared/Config"
# Les mêmes changements que racine.sh d'a513 (catalogue v3, poids V2, hors ligne de la table 2).
sed -i 's/\r$//' "$C"/*.luau
sed -i 's/^local V3: boolean = Features.ItemsV3 == true or.*$/local V3: boolean = true -- simulation/' "$C/Items.luau"
sed -i 's/^local CATALOG_V3: boolean = (function(): boolean$/local CATALOG_V3: boolean = true or (function(): boolean/' "$C/Rarities.luau"
sed -i 's/^\tRate = 1,$/\tRate = 0.5, -- simulation (table 2)/' "$C/Offline.luau"
sed -i 's/^local WEIGHT_V2: boolean = (function(): boolean/local WEIGHT_V2: boolean = true or (function(): boolean/' "$C/Weight.luau"
sed -i '/^\telse 4$/a MAX_HOURS = 2 -- simulation' "$C/Offline.luau"
if [ -n "${TAPBONUS:-}" ]; then sed -i "s/^\t\tTapBonus = [0-9.]*,/\t\tTapBonus = $TAPBONUS,/" "$C/Training.luau"; fi
for check in "local V3: boolean = true -- simulation:Items" "CATALOG_V3: boolean = true or:Rarities" "Rate = 0.5, -- simulation:Offline" "WEIGHT_V2: boolean = true or:Weight" "MAX_HOURS = 2 -- simulation:Offline"; do
  grep -q "${check%%:*}" "$C/${check##*:}.luau" || { echo "changement non appliqué : $check" >&2; exit 3; }
done
X="$TMP/extra.luau"
{ cat "$H/fin.luau" "$H/a513.luau"; echo "A513_W = true"; echo "A513_ADD = true"; } > "$X"
OUT="$TMP/equilibrage.luau"
{
  echo "--!nocheck"
  echo "SOURCES = {}"
  echo "OPTIONS = { Graines = ${GRAINES:-101}, Heures = 40, Rapport = \"a497\", Court = true, Essai = \"\", Rapport2 = \"1\", Speed6 = 0, Passes = 10, Absence = 0, Libre = 9, Niveaux = 20, Fixe5 = 0, Ancien = false, Regle = 1, Mode = \"temps\", Achats = true, ForceCash = false, KitApres = true }"
  awk '
    function flush() { if (key != "") printf "SOURCES[\"%s\"] = [==========[\n%s]==========]\n", key, lines; lines = "" }
    FNR == 1 {
      flush()
      n = split(FILENAME, parts, "/"); name = parts[n]; sub(/\.luau$/, "", name)
      if (parts[n - 1] == "Config") key = "Config/" name
      else if (parts[n - 1] == "historique" || parts[n - 1] == "equilibrage") key = "Outil/" name
      else key = name
    }
    { sub(/\r$/, ""); lines = lines $0 "\n" }
    END { flush() }
  ' "$C"/*.luau "$TMP/src/shared/Format.luau" "$TMP/src/shared/ItemWeight.luau" \
    "$H/valeurs_bt.luau" "$H/economie_bt.luau" "$H/simulateur_bt.luau" "$(cd "$H/../.." && pwd)/rapport_bt.luau" "$H/rapport_a497.luau"
  tr -d '\r' < "$X"
  tr -d '\r' < "$H/chargeur.luau"
} > "$OUT"
echo "a513 v2 (archive) sur src/shared de $(git -C "$ROOT" rev-parse --short "$REV")${TAPBONUS:+, TapBonus = $TAPBONUS}, ${GRAINES:-101} parties"
winpath() { if command -v cygpath >/dev/null 2>&1; then cygpath -w "$1"; else echo "$1"; fi; }
"$LUAU" "$(winpath "$OUT")" | grep -E '^(TEMPS|DISPERSION|  médiane)'
