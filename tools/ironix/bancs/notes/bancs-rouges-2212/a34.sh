#!/usr/bin/env bash
# Barre au-dessus de la vitre, d'avant WindowHPOnGlass (L-889, Clément 13/12) ; 15 PV en zone 1 (Zone1WindowHP5, Clément 14/12) ; coup trop loin refusé tout de suite (WindowHitSmooth, Cantin 21/12). Allumés : bancs vitres889, zone2easy, vitrecoups.
exec bash "$(cd "$(dirname "$0")" && pwd)/enveloppe.sh" a34 pc3-lot98-bancs/doorhits/a34/run.sh "WindowHPOnGlass Zone1WindowHP5 WindowHitSmooth" "$@"
