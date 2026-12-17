#!/usr/bin/env bash
# pc1712-jeu-alignes, partie B, groupe vol (T-649, T-794) : bancs d'avant l'alignement sur la copie. Voir run.sh.
PC_PARTIES="B" PC_BANCS="volsave robrules l824 l823 carrynotlost stowsave greedyfix fullguard volsimple eventloot" exec bash "$(cd "$(dirname "$0")" && pwd)/run.sh" "$@"
