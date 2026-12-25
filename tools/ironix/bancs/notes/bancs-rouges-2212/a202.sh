#!/usr/bin/env bash
# Chance de la boîte passée telle quelle au poids et seule montrée : Luck additive, Cantin 18/12 (LuckP3 ; allumé : luckp3, coteobjet) ; événement LUCK ×3 compté dans les magasins, Cantin 13/12 (LuckRushEffect ; allumé : evdecisions). Objet au sol à la 3e capture aussi, Cantin 25/12 : a202.pl.
exec bash "$(cd "$(dirname "$0")" && pwd)/enveloppe.sh" a202 a438-bancs/m/a202.sh "LuckP3 LuckRushEffect" "$@"
