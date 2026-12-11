#!/usr/bin/env bash
# Banc displaybestfloor, mode « off » (DisplayBestFloor et DisplayBestFloorDev coupés) : voir run.sh. Entrée à part pour tenir dans le délai du lanceur.
#   bash off.sh [racine du dépôt]
DBF_MODES=off exec bash "$(cd "$(dirname "$0")" && pwd)/run.sh" "$@"
