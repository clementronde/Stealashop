#!/usr/bin/env bash
# G4b : le « +$1.2K » du ramassage, retiré par CollectCashFlyOff (L-816, Clément 12/12, Cantin 14/12). Allumé : banc l816.
# F3a, F3b : réussite d'un achat au clic. Depuis le 23/12 (SuccessOnConfirm, L-532 et L-464, Clément), elle attend la réponse
# du serveur : ce banc garde l'ancienne règle, interrupteur coupé ; la nouvelle est prouvée par le banc petitssons.
exec bash "$(cd "$(dirname "$0")" && pwd)/enveloppe.sh" a60 pc3-lot98-bancs/a60/run.sh "SuccessOnConfirm CollectCashFlyOff" "$@"
