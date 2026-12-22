#!/usr/bin/env bash
# Vigile de zone 1 avec une lampe de 35 studs : sans lampe ni repérage en zone 1 depuis GuardZoneLight (L-941, Cantin 16/12) ; portée 25 au lieu de 35 depuis GuardSightRadiusV2 (L-933, Clément 16/12). Allumé : banc zonelight.
exec bash "$(cd "$(dirname "$0")" && pwd)/enveloppe.sh" l602 l602-banc/run.sh "GuardZoneLight GuardSightRadiusV2" "$@"
