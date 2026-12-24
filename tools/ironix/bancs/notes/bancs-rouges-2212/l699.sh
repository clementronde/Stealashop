#!/usr/bin/env bash
# Caisse payante à cinq objets au DEV (ExclusiveCrateFive, 23/12 ; banc à part) : coupée ici. Revenus Commun et Peu commun des zones 1 et 2 relevés par les prix du début (EarlyPrices, L-977 point 3, Cantin 22/12). Allumé : banc debut2212. Zones 8 à 12 éteintes : voir l699.pl. Zone 7 ouverte au DEV le 23/12 (L-1019), 8 à 12 ensuite : coupées ici, prouvées par zone7dev et zone7prep.
exec bash "$(cd "$(dirname "$0")" && pwd)/enveloppe.sh" l699 l736-banc/l699.sh "ExclusiveCrateFive EarlyPrices Zone7 Zone8 Zone9 Zone10 Zone11 Zone12" "$@"
