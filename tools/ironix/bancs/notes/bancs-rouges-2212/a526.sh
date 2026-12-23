#!/usr/bin/env bash
# Grands nombres jusqu'à Sp, zones 7 à 12 et cote gardée : attentes à jour dans a526.pl. Chance ×N tirée au hasard, d'avant LuckP3 (Cantin 18/12). Allumé : banc luckp3.
exec bash "$(cd "$(dirname "$0")" && pwd)/enveloppe.sh" a526 a584-bancs/a526.sh "LuckP3" "$@"
