#!/usr/bin/env bash
# Vigile de zone 1 avec une lampe de 35 studs : ni lampe ni repérage en zone 1 depuis GuardZoneLight (L-941, Cantin 16/12), 25 studs depuis GuardSightRadiusV2 (L-933, Clément 16/12). Allumé : banc zonelight.
exec bash "$(cd "$(dirname "$0")" && pwd)/enveloppe.sh" etats etats-banc/run.sh "GuardZoneLight GuardSightRadiusV2" "$@"
