#!/usr/bin/env bash
# Banc a432 sur une copie de src où AutoFloorPlace et AutoFloorPlaceDev sont coupés (poseauto-banc/coupe.sh) : il suppose la
# pose d'avant (mode pose, point visé ou pieds). Entrée d'avant du lanceur : f101-bancs/a432/run.sh.
exec bash "$(cd "$(dirname "$0")" && pwd)/coupe.sh" "f101-bancs/a432/run.sh" "${1:-/c/StealAShop}"
