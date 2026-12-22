#!/usr/bin/env bash
# Textes de gain d'avant L-904 point 1 (Clément 14/12 : RewardCashSpeed, DailyDragonEgg). Allumés : banc recompenses1412.
exec bash "$(cd "$(dirname "$0")" && pwd)/enveloppe.sh" a303 a309-banc/autres-bancs/a303/run.sh "DailyDragonEgg RewardCashSpeed" "$@"
