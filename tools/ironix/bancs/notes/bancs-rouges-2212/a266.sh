#!/usr/bin/env bash
# Roue avec potions, d'avant WheelNoPotions et WheelMinOnePercent (Cantin 17/12) ; pas de message « Tomorrow » (TomorrowGift, Cantin 22/12). Allumés : bancs wheelnopotions, retour2212.
# Interrupteurs coupés par leur nom exact (a266.pl).
exec bash "$(cd "$(dirname "$0")" && pwd)/enveloppe.sh" a266 a309-banc/autres-bancs/a266/run.sh "WheelNoPotions WheelMinOnePercent TomorrowGift" "$@"
