#!/usr/bin/env bash
# Zone4Sign (Cantin 22/12, panneau à 60 M) coupé aussi. Économie B/T d'avant LuckP3 (Cantin 18/12), LockPlusFive, Zone1WindowHP5, Zone2Easy (14/12), WheelNoPotions et WheelMinOnePercent (17/12) ; table 1 comparée clé par clé (a486.pl). Allumés : bancs luckp3, zone2easy, wheelnopotions. Zone 7 ouverte au DEV le 23/12 (L-1019) : coupée ici, prouvée par zone7, zone7prep et zone7dev.
exec bash "$(cd "$(dirname "$0")" && pwd)/enveloppe.sh" a486 l941-bancs/a486.sh "LockpickSkill LuckP3 LockPlusFive Zone1WindowHP5 Zone2Easy WheelNoPotions WheelMinOnePercent Zone4Sign Zone7" "$@"
