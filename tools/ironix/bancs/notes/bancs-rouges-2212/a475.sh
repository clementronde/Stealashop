#!/usr/bin/env bash
# Faux Humanoid sans JumpHeight : le poids porté réduit le saut depuis CarryWeightPhysics (Cantin 21/12, jeu DEV seulement).
exec bash "$(cd "$(dirname "$0")" && pwd)/enveloppe.sh" a475 a493-bancs/a475/run.sh "CarryWeightPhysics" "$@"
