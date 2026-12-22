#!/usr/bin/env bash
# Barre à un point fixe au-dessus de la vitre, d'avant WindowHPOnGlass (L-889 ; partout le 17/12, f0cd3ef2) ; vitrine de zone 1 à 5 PV (Zone1WindowHP5, Clément 14/12). Allumés : bancs vitres889, zone2easy.
exec bash "$(cd "$(dirname "$0")" && pwd)/enveloppe.sh" l610 l610-banc/run.sh "WindowHPOnGlass Zone1WindowHP5" "$@"
