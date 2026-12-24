#!/usr/bin/env bash
# 24/12 (badf2df1) : le refus du tapis d'un autre lit Humanoid.PlatformStand ; faux Humanoid complété, cas « joueur projeté » ajouté (a41-main.pl).
exec bash "$(cd "$(dirname "$0")" && pwd)/enveloppe.sh" a41-main a180-banc/autres-bancs/a41-main/run.sh "" "$@"
