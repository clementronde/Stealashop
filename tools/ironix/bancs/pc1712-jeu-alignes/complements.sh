#!/usr/bin/env bash
# pc1712-jeu-alignes, partie B, compléments (T-649 : sortie par le serveur d'une boutique verrouillée ; T-765 : journal admin sous
# la clé de l'admin) : verroupiege et rtbf sur la copie d'avant l'alignement. Voir run.sh.
PC_PARTIES="B" PC_BANCS="verroupiege rtbf" exec bash "$(cd "$(dirname "$0")" && pwd)/run.sh" "$@"
