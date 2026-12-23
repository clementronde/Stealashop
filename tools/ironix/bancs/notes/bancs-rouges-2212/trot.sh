#!/usr/bin/env bash
# Comme cone, plus le ping compté deux fois (ChasePingRoundTrip, T-116, partout le 17/12) et la vitrine cassée jusqu'à la nuit : refaite 10 s après, elle coupe la vue du vigile posé dans la rue (NpcWindowRegen, 14/12). Allumés : bancs zonelight, cone (deux passes), vitrepnj.
exec bash "$(cd "$(dirname "$0")" && pwd)/enveloppe.sh" trot trot-banc/run.sh "GuardZoneLight GuardSightRadiusV2 ChasePingRoundTrip NpcWindowRegen" "$@"
