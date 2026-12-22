#!/usr/bin/env bash
# La boutique Robux v2 d'avant : caisse éteinte (rallumée par Cantin 18/12), VipAndX2Boosts et LockOffersL901 (Clément 14/12), RobuxShopFixes1612 (Clément 16/12),
# RobuxCatalogL950 et ShowcaseOpensShop (Cantin 17/12), MobilePerfLite (faux Roblox sans ViewportSize). a208.pl : ligne des chances de la caisse. Allumés : bancs caisse5, boutique1612, boutiquev26, catalogue950.
exec bash "$(cd "$(dirname "$0")" && pwd)/enveloppe.sh" a208 a485-bancs/a208/run.sh "RobuxCrate VipAndX2Boosts LockOffersL901 RobuxCatalogL950 RobuxShopFixes1612 ShowcaseOpensShop MobilePerfLite" "$@"
