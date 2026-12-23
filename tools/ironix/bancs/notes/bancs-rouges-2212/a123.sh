#!/usr/bin/env bash
# Caisses de la Fortune Vault d'avant FortuneVaultLootMix (Cantin 14/12) ; camion à 12 colis au lieu des 4 meilleurs (EventBoxesTop4, Cantin 17/12). Allumés : bancs fvloot, eventloot.
exec bash "$(cd "$(dirname "$0")" && pwd)/enveloppe.sh" a123 a286-banc/autres-bancs/a123/run.sh "FortuneVaultLootMix EventBoxesTop4" "$@"
