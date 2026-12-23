#!/usr/bin/env bash
# VehicleBoxZoneRarity (Cantin 13/12, décision n° 5) allumé en PROD aussi depuis le 17/12 (« plus aucune différence entre dev et prod »). Voir a517.pl.
# Zone 7 ouverte au DEV le 23/12 (L-1019) : deux passages, coupée (6 zones, la PROD) puis ouverte (a517z7.pl : la zone 6 a une zone suivante) ; zones 8 à 12 coupées dans les deux.
ICI="$(cd "$(dirname "$0")" && pwd)"
code=0
echo "zone 7 coupée"; bash "$ICI/enveloppe.sh" a517 a584-bancs/a517.sh "Zone7 Zone8 Zone9 Zone10 Zone11 Zone12" "$@" || code=1
echo "zone 7 ouverte"; bash "$ICI/enveloppe.sh" a517z7 a584-bancs/a517.sh "Zone8 Zone9 Zone10 Zone11 Zone12" "$@" || code=1
exit $code
