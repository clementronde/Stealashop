#!/usr/bin/env bash
# Avant L-904 (Clément 14/12 : DailyDragonEgg, RewardCashSpeed) et la roue sans potions (Cantin 17/12 : WheelNoPotions, WheelMinOnePercent). Allumés : bancs recompenses1412 et wheelnopotions.
exec bash "$(cd "$(dirname "$0")" && pwd)/enveloppe.sh" a309 a440-bancs/a309/run.sh "DailyDragonEgg RewardCashSpeed WheelNoPotions WheelMinOnePercent" "$@"
