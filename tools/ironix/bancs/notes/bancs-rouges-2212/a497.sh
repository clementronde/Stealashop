#!/usr/bin/env bash
# Catalogue v3 et seuil des annonces, 6 zones. Zone 7 ouverte au DEV le 23/12 (L-1019), 8 à 12 ensuite : coupées ici, prouvées par zone7, zone7prep et zone7dev.
exec bash "$(cd "$(dirname "$0")" && pwd)/enveloppe.sh" a497 l736-banc/a497.sh "Zone7 Zone8 Zone9 Zone10 Zone11 Zone12" "$@"
