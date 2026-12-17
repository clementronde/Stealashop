#!/usr/bin/env bash
# pc1712-jeu-alignes, partie B, groupe film, admin, nuit (T-901, T-765, T-506) : bancs d'avant l'alignement sur la copie. Voir run.sh.
PC_PARTIES="B" PC_BANCS="l806 cinemav22 l953film murnuit adminjournal admin1612 l860" exec bash "$(cd "$(dirname "$0")" && pwd)/run.sh" "$@"
