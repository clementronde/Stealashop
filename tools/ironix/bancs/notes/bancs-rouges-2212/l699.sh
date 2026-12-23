#!/usr/bin/env bash
# Revenus Commun et Peu commun des zones 1 et 2 relevés par les prix du début (EarlyPrices, L-977 point 3, Cantin 22/12). Allumé : banc debut2212. Zones 8 à 12 éteintes : voir l699.pl.
exec bash "$(cd "$(dirname "$0")" && pwd)/enveloppe.sh" l699 l736-banc/l699.sh "EarlyPrices" "$@"
