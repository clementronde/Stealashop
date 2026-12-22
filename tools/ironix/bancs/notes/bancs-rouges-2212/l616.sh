#!/usr/bin/env bash
# Comme l602 : le banc joue en zone 1, sans lampe ni repérage depuis GuardZoneLight (L-941, Cantin 16/12) ; portée 25 au lieu de 35 depuis GuardSightRadiusV2 (L-933, Clément 16/12). Allumé : banc zonelight. Fermeture d'avant NpcWindowRegen (Cantin et Clément 14/12) et StoreReentryFree (Cantin 16/12) ; pas de 1,5 s de répit après le film (GuardGraceAfterFilm, Cantin 18/12) : bancs vitrepnj, gracefilm.
exec bash "$(cd "$(dirname "$0")" && pwd)/enveloppe.sh" l616 l616-banc/run.sh "GuardZoneLight GuardSightRadiusV2 NpcWindowRegen StoreReentryFree GuardGraceAfterFilm" "$@"
