#!/usr/bin/env bash
# Passe dev : le faux personnage n'a pas de saut (JumpHeight), lu à la prise depuis CarryWeightPhysics (Cantin 21/12, DEV seulement) ; la prise plantait, et HeistFixes2212 (22/12) la défait depuis au lieu de la laisser à moitié inscrite.
exec bash "$(cd "$(dirname "$0")" && pwd)/enveloppe.sh" poids poids-banc/run.sh "CarryWeightPhysics" "$@"
