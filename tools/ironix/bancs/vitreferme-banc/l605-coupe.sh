#!/usr/bin/env bash
# 22/12 : L-800 a (Clément 12/12, Features.ShopAttackerMark, partout depuis le 17/12) allume aussi ShopMarkController ; la
# passe « off » de l605 (règle d'avant L-605, aucune marque) se rejoue donc avec ShopAttackerMark coupé. Allumé : banc l800.
export COUPE_PLUS="ShopAttackerMark"
exec bash "$(cd "$(dirname "$0")" && pwd)/coupe.sh" l605-banc/run.sh "$@"
