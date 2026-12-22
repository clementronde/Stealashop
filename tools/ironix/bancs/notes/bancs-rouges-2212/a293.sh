#!/usr/bin/env bash
# Pièges de boutique d'avant (tout visiteur, 4 emplacements, trappe) : voleur seulement, 3 pièges, Cantin 22/12 (TrapsThiefOnly, 6096a74d ; allumé : banc defenses).
# Poids porté qui ralentit, Cantin 21/12 (CarryWeightPhysics) : le faux StatsService du banc n'a pas SetCarryLoad.
exec bash "$(cd "$(dirname "$0")" && pwd)/enveloppe.sh" a293 f105-bancs/a293/run.sh "TrapsThiefOnly CarryWeightPhysics" "$@"
