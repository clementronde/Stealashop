#!/usr/bin/env bash
# pc1712-jeu-alignes, partie B, groupe tuto (T-857) : bancs d'avant l'alignement sur la copie. Voir run.sh.
PC_PARTIES="B" PC_BANCS="tutonight tutov4 tutoguard tutov5 tutov7 t2tuto tutogift p1tuto" exec bash "$(cd "$(dirname "$0")" && pwd)/run.sh" "$@"
