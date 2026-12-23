#!/usr/bin/env bash
# Faux Roblox d'avant la barre posée sur la vitre (WindowHPOnGlass, L-889 ; partout le 17/12, f0cd3ef2) et vitrine de zone 1 à 5 PV (Zone1WindowHP5, Clément 14/12). Allumés : bancs vitres889, zone2easy.
exec bash "$(cd "$(dirname "$0")" && pwd)/enveloppe.sh" a44 a198-banc/autres-bancs/a44/run.sh "WindowHPOnGlass Zone1WindowHP5" "$@"
