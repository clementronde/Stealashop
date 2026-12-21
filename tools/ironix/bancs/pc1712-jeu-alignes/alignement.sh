#!/usr/bin/env bash
# pc1712-jeu-alignes, partie A seule (alignement de Config/Features, appui de vol de 1 s lu sur le vrai PvPService). Voir run.sh.
PC_PARTIES="A" exec bash "$(cd "$(dirname "$0")" && pwd)/run.sh" "$@"
