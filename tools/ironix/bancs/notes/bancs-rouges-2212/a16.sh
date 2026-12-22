#!/usr/bin/env bash
# Une barre par vitre avant L-889 (Clément 13/12) ; vitre de zone 1 à 5 PV (Clément 14/12) ; coup local d'avant WindowHitSmooth (Cantin 21/12). Allumés : bancs vitres889, zone2easy, vitrecoups.
exec bash "$(cd "$(dirname "$0")" && pwd)/enveloppe.sh" a16 a198-banc/autres-bancs/a16/run.sh "WindowHPOnGlass Zone1WindowHP5 WindowHitSmooth" "$@"
