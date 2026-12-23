#!/usr/bin/env bash
# Contour rouge cherché sur l'objet dans le personnage : il est dans Workspace/CarryVisuals (CarryVisualOutside, Cantin 18/12 ; allumé : banc perf3). Faux personnage sans saut (JumpHeight), lu à la prise par CarryWeightPhysics (Cantin 21/12, DEV seulement ; allumé : banc portes).
exec bash "$(cd "$(dirname "$0")" && pwd)/enveloppe.sh" a483 lot1-bancs/a483.sh "CarryVisualOutside CarryWeightPhysics" "$@"
