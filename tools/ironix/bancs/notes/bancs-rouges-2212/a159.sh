#!/usr/bin/env bash
# Le verrou d'avant : LockShopServerRange (audit 15/12, verrou à 20 studs de la porte au plus), LockPlusFive (Clément précisé par Cantin 14/12, +5 s), LockBrokenDoor (L-800 d, Clément 12/12). Allumés : bancs l800, l801.
exec bash "$(cd "$(dirname "$0")" && pwd)/enveloppe.sh" a159 pc3-lot98-bancs/a159/run.sh "LockShopServerRange LockPlusFive LockBrokenDoor" "$@"
