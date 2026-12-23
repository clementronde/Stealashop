#!/usr/bin/env bash
# Les scénarios d'a105, avec les mêmes règles d'avant : AutoFloorPlace (Cantin 18/12), CarryNeverLost (Cantin 14/12), HugeGrabNearFoot et Long Lock (L-901, Clément 14/12). a520.pl : ceux d'a105.pl.
exec bash "$(cd "$(dirname "$0")" && pwd)/enveloppe.sh" a520 a520-banc/run.sh "AutoFloorPlace CarryNeverLost HugeGrabNearFoot LockOffersL901 LongLockFactor" "$@"
