#!/usr/bin/env bash
# VIP à +10 % au lieu de +15 % (VipAndX2Boosts, L-886, Clément 14/12) ; bonus dans BottomRow et pas dans les pastilles (HudFixes1612, L-929 point 2, Clément 16/12). Allumés : bancs boutique1412, hud1612.
exec bash "$(cd "$(dirname "$0")" && pwd)/enveloppe.sh" a230 a471-banc/autres-bancs/a230/run.sh "VipAndX2Boosts HudFixes1612" "$@"
