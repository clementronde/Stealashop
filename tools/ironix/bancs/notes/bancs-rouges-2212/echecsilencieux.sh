#!/usr/bin/env bash
# La roue d'avant WheelNoPotions (Cantin 17/12) : son secteur 4 donne une potion, que le banc fait tomber en panne. Allumé : banc wheelnopotions.
exec bash "$(cd "$(dirname "$0")" && pwd)/enveloppe.sh" echecsilencieux echecsilencieux-banc/run.sh "WheelNoPotions" "$@"
