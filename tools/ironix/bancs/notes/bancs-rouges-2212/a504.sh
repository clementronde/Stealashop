#!/usr/bin/env bash
# La barre de chaque vitrine d'avant L-889 (Clément 13/12) : une seule barre, posée sur la vitre. Allumé : banc vitres889.
exec bash "$(cd "$(dirname "$0")" && pwd)/enveloppe.sh" a504 a584-bancs/a504.sh "WindowHPOnGlass" "$@"
