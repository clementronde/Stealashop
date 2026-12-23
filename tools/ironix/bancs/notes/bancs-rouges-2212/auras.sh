#!/usr/bin/env bash
# PV des vitrines et dégâts conseillés d'avant Zone1WindowHP5 (Clément 14/12) et Zone2Easy (Cantin 14/12) ; bouton Passer du tuto d'avant TutorialNoSkip (Cantin 14/12) ; prix de la première aura d'avant EarlyPrices (Cantin 22/12 : le prix baisse, la récompense de l'Index non). Allumés : bancs zone2easy, tutov4, debut2212. Zone 7 ouverte au DEV le 23/12 (L-1019) : coupée ici, prouvée par zone7, zone7prep et zone7dev.
exec bash "$(cd "$(dirname "$0")" && pwd)/enveloppe.sh" auras auras-banc/run.sh "Zone1WindowHP5 Zone2Easy TutorialNoSkip EarlyPrices Zone7" "$@"
