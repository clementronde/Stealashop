#!/usr/bin/env bash
# Barre à un point fixe de la façade, d'avant WindowHPOnGlass (L-889, Clément 13/12). Allumé : banc vitres889.
exec bash "$(cd "$(dirname "$0")" && pwd)/enveloppe.sh" a300 a584-bancs/a300.sh "WindowHPOnGlass" "$@"
