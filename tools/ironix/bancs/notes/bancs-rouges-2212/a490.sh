#!/usr/bin/env bash
# Prix du tapis et temps hors ligne, 24 achats. Zone 7 ouverte au DEV le 23/12 (L-1019), 8 à 12 ensuite : coupées ici, prouvées par zone7, zone7prep et zone7dev.
exec bash "$(cd "$(dirname "$0")" && pwd)/enveloppe.sh" a490 a513v2-bancs/a490.sh "Zone7 Zone8 Zone9 Zone10 Zone11 Zone12" "$@"
