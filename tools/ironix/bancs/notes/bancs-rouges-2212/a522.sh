#!/usr/bin/env bash
# Le faux personnage n'a pas de saut (JumpHeight), lu à la prise depuis CarryWeightPhysics (Cantin 21/12, DEV seulement).
exec bash "$(cd "$(dirname "$0")" && pwd)/enveloppe.sh" a522 a522-banc/run.sh "CarryWeightPhysics" "$@"
