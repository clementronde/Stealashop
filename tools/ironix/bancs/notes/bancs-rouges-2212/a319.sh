#!/usr/bin/env bash
# GetPassOwnershipAsync absent du faux Roblox (essais des gamepasses, PassTrials, Cantin 22/12) (a319.pl) ; bouton x2 SPEED du HUD toujours montré : offre du tapis seulement, L-835, Clément 12/12 (OffersUnderDisplay).
exec bash "$(cd "$(dirname "$0")" && pwd)/enveloppe.sh" a319 a485-bancs/a319/run.sh "OffersUnderDisplay" "$@"
