#!/usr/bin/env bash
# F3a, F3b : réussite d'un achat au clic. Depuis le 23/12 (SuccessOnConfirm, L-532 et L-464, Clément), elle attend la réponse
# du serveur : ce banc garde l'ancienne règle, interrupteur coupé ; la nouvelle est prouvée par le banc petitssons.
exec bash "$(cd "$(dirname "$0")" && pwd)/enveloppe.sh" a60 pc3-lot98-bancs/a60/run.sh "SuccessOnConfirm" "$@"
