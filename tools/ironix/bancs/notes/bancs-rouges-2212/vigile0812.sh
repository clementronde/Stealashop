#!/usr/bin/env bash
# Vigile d'avant : distance de poursuite de 24 studs (map courte : 13, L-873, Clément 13/12, ShortCorridor) ; lampe en zone 1 (retirée, L-941, Cantin 16/12, GuardZoneLight).
exec bash "$(cd "$(dirname "$0")" && pwd)/enveloppe.sh" vigile0812 vigile0812-banc/run.sh "ShortCorridor GuardZoneLight" "$@"
