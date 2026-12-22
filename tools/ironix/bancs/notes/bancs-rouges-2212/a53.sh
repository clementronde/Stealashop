#!/usr/bin/env bash
# Récompenses d'avant L-904 (Clément 14/12) : J7 colis (DailyDragonEgg), argent sans Vitesse (RewardCashSpeed). Onglets lus dans l'instant du clic (ProtoFidelityUi, Cantin 15/12). Allumés : bancs recompenses1412 et fideliteui.
exec bash "$(cd "$(dirname "$0")" && pwd)/enveloppe.sh" a53 a309-banc/autres-bancs/a53/run.sh "DailyDragonEgg RewardCashSpeed ProtoFidelityUi" "$@"
