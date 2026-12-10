#!/usr/bin/env bash
# L-717 a L-719 (10/12) : StoreIds des zones 4 a 6 de Config/Zones = les noms de modeles que posent les scripts de Clement
# (STORE_Z<n>_<Id>), 2 par zone, avec un nom affiche chacun ; plus aucun ancien nom dans src/.
#   bash run.sh [racine du depot]
set -u
R="${1:-$(cd "$(dirname "$0")/../../../../.." && pwd)}"
Z="$R/src/shared/Config/Zones.luau"
C="$R/tools/clement/zones"
fail=0; n=0
check() { n=$((n+1)); if [ "$1" = ok ]; then echo "  ok  $2"; else echo "  ECHEC $2"; fail=$((fail+1)); fi; }
zone_line() { # $1 = zone ; sort la ligne $2 (StoreIds ou Stores) du bloc de la zone
  awk -v z="$1" -v k="$2" '$0 ~ "Index = "z"," {on=1} on && $0 ~ "^\t\t"k" = " {print; exit}' "$Z"
}
declare -A ATTENDU=( [4]="MammothMart RexCo" [5]="UfoMart Lab51" [6]="Olympus Sparte" )
declare -A SCRIPT=( [4]="map024_porter_zone4.luau" [5]="zone5_01_construire.luau" [6]="zone6_01_construire.luau" )
for z in 4 5 6; do
  ids=$(zone_line $z StoreIds | grep -o '"[A-Za-z0-9]*"' | tr -d '"' | tr '\n' ' ' | sed 's/ $//')
  check "$([ "$ids" = "${ATTENDU[$z]}" ] && echo ok)" "zone $z : StoreIds = ${ATTENDU[$z]} (lu : $ids)"
  names=$(zone_line $z Stores | grep -o '"[^"]*"' | wc -l)
  check "$([ "$names" = 2 ] && echo ok)" "zone $z : 2 noms affiches dans Stores ($names)"
  for id in $ids; do
    check "$(grep -q "STORE_Z${z}_${id}" "$C/${SCRIPT[$z]}" && echo ok)" "zone $z : STORE_Z${z}_${id} pose par ${SCRIPT[$z]}"
  done
done
old=$(grep -rnE '"(Bijouterie|Horlogerie|Banque|SalleDesCoffres|GalerieDArt|Antiquaire)"' "$R/src" | grep -vE ':[0-9]+:\s*--' | wc -l)
check "$([ "$old" = 0 ] && echo ok)" "plus aucun ancien StoreId dans src/ ($old)"
echo "banc l717 (StoreIds des zones 4 a 6) : $n verification(s), $fail echec(s)"
[ "$fail" = 0 ]
