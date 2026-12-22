#!/usr/bin/env bash
# L'antivol en base d'avant AutoFloorPlace (Cantin 18/12), CarryNeverLost (Cantin 14/12), HugeGrabNearFoot et Long Lock (L-901, Clément 14/12). a105.pl : temps d'antivol du banc et tailles divisées par 1,5 (Cantin 21/12).
exec bash "$(cd "$(dirname "$0")" && pwd)/enveloppe.sh" a105 f102-bancs/a105/run.sh "AutoFloorPlace CarryNeverLost HugeGrabNearFoot LockOffersL901 LongLockFactor" "$@"
