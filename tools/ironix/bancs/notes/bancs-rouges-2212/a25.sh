#!/usr/bin/env bash
# Vitrine de zone 1 à 15 PV (5 depuis Zone1WindowHP5, Clément 14/12) ; panneau vu deux fois plus loin (StoreInfoFar, Cantin 14/12). Allumés : bancs zone2easy, l772. Panneaux de près seulement (StoreInfoNear, Clément 25/12) : coupé ici, joué par ecrans2512. Retours de la map courte : a25.pl.
exec bash "$(cd "$(dirname "$0")" && pwd)/enveloppe.sh" a25 pc3-lot98-bancs/cantin/a25/run.sh "Zone1WindowHP5 StoreInfoFar StoreInfoNear" "$@"
